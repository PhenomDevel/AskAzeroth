local _, ns = ...

-- Login sync (PLAN.md, section 8). Public questions live in memory only, so
-- after joining a language channel a client asks the others for what it
-- missed:
--   * C.SYNC_REQUEST_DELAY_MIN..MAX s after the channel is ready: SR with
--     the ids already known and how many answers each has.
--   * On an SR: wait C.SYNC_ANSWER_DELAY_MIN..MAX s. If someone else sent an
--     SP on that channel meanwhile, do nothing. Otherwise send an SP with the
--     questions the asker doesn't know or has fewer answers for (at most
--     C.SYNC_MAX_QUESTIONS and C.SYNC_MAX_BYTES).
--   * Each channel answers at most once per C.SYNC_ANSWER_INTERVAL, so many
--     logins at once don't set off a flood.
-- The store only adds what is missing from an SP (Store.lua, handlers.SP).
--
-- Whisper mode (Forever, see Comm.lua): the SR goes to C.SYNC_WHISPER_PEERS
-- random peers, each of them answers the requester directly. While no peer
-- is known the request waits and goes out as soon as the first one is
-- found (Peers.lua), however long that takes. The answer interval then
-- counts per requester, plus C.SYNC_WHISPER_ANSWER_GAP between any two
-- answers.
--
-- Messages for the debug output (Modules/ChannelDebug.lua):
--   AA_SYNC_SENT (lang, targets, knownCount, why)  why: "login", "retry",
--                                                  "welcome", "peer"
--   AA_SYNC_WAITING (lang)                         nobody to ask yet
--   AA_SYNC_NO_ANSWER (lang, targets, seconds)
--   AA_SYNC_INCOMING (lang, sender, knownCount, outcome, delay)
--       outcome: "later" (answers after delay s), "pending", "recent", "gap"
--   AA_SYNC_ANSWERED (lang, target, count)         target nil: the channel
--   AA_SYNC_NOT_ANSWERED (lang, target, reason)    "faster", "nothing", "left"
local Sync = {}
ns.Sync = Sync

local C = ns.C
local Store = ns.Store
local Protocol = ns.Protocol

-- lang → timer of the own pending request
local requestTimers = {}
-- key → { timer, known, since, lang, target } of a pending answer; key is
-- the language, in whisper mode language + requester
local pending = {}
-- key → time of the last own answer
local lastAnswer = {}
-- lang → time of the last own answer to anyone (whisper mode)
local lastAnyAnswer = {}
-- lang → time the last SP from someone else arrived
local lastSeenAnswer = {}
-- lang → true while the request waits for the first peer (whisper mode)
local waiting = {}

Sync.stats = { requests = 0, answers = 0, skipped = 0 }

-- For /aa channels: whether the request waits for a peer, and GetTime() of
-- the last sync data from someone else (nil: none yet).
function Sync.GetState(lang)
	return waiting[lang] ~= nil, lastSeenAnswer[lang]
end

local function RandomDelay(min, max)
	return min + math.random() * (max - min)
end

-- Returns false if there is no one to ask yet (whisper mode). targets:
-- whom to ask in whisper mode (default: C.SYNC_WHISPER_PEERS random peers).
-- why: what started it, for the debug output.
function Sync.Request(lang, targets, why)
	if ns.Comm.IsWhisperMode() then
		targets = targets or ns.Peers.Pick(lang, C.SYNC_WHISPER_PEERS)
		if #targets == 0 then
			return false
		end
	else
		targets = nil
	end
	local known, counts = Store.GetKnownIds(lang)
	ns.Net.SendRaw("SR", lang, Protocol.EncodeSyncRequest(known, counts), targets)
	Sync.stats.requests = Sync.stats.requests + 1
	ns:Fire("AA_SYNC_SENT", lang, targets, #known, why or "login")
	return true
end

-- retries: further requests to other peers when no answer comes; delay:
-- seconds until the request (default: random, after login).
local function ScheduleRequest(lang, retries, delay, why)
	if requestTimers[lang] then
		requestTimers[lang]:Cancel()
	end
	waiting[lang] = nil
	retries = retries or C.SYNC_REQUEST_RETRIES
	delay = delay or RandomDelay(C.SYNC_REQUEST_DELAY_MIN, C.SYNC_REQUEST_DELAY_MAX)
	requestTimers[lang] = C_Timer.NewTimer(delay, function()
		requestTimers[lang] = nil
		if not ns.Channel.IsReady(lang) then
			return
		end
		local sentAt = GetTime()
		local targets = ns.Comm.IsWhisperMode() and ns.Peers.Pick(lang, C.SYNC_WHISPER_PEERS) or nil
		if not Sync.Request(lang, targets, why) then
			-- Nobody known yet: AA_PEERS_CHANGED below sends it.
			waiting[lang] = { retries = retries }
			ns:Fire("AA_SYNC_WAITING", lang)
			return
		end
		-- Whisper mode: the peers asked may have gone offline (remembered
		-- ones especially) or had nothing new; ask others if no answer came.
		if ns.Comm.IsWhisperMode() and retries > 0 then
			requestTimers[lang] = C_Timer.NewTimer(C.SYNC_WHISPER_TIMEOUT, function()
				requestTimers[lang] = nil
				if (lastSeenAnswer[lang] or -math.huge) < sentAt then
					ns:Fire("AA_SYNC_NO_ANSWER", lang, targets, C.SYNC_WHISPER_TIMEOUT)
					ScheduleRequest(lang, retries - 1, C.SYNC_REQUEST_DELAY_MIN, "retry")
				end
			end)
		end
	end)
end

local function Answer(key)
	local entry = pending[key]
	pending[key] = nil
	local lang = entry.lang
	local now = GetTime()
	-- Someone else was faster (on the channel only; whispers aren't seen).
	if not entry.target and (lastSeenAnswer[lang] or -math.huge) >= entry.since then
		Sync.stats.skipped = Sync.stats.skipped + 1
		ns:Fire("AA_SYNC_NOT_ANSWERED", lang, entry.target, "faster")
		return
	end
	if not ns.Channel.IsReady(lang) then
		ns:Fire("AA_SYNC_NOT_ANSWERED", lang, entry.target, "left")
		return
	end
	local list = Store.GetForSync(lang, entry.known)
	local wire = #list > 0 and Protocol.EncodeSyncAnswer(list, C.SYNC_MAX_BYTES)
	if not wire then
		ns:Fire("AA_SYNC_NOT_ANSWERED", lang, entry.target, "nothing")
		return
	end
	lastAnswer[key] = now
	lastAnyAnswer[lang] = now
	ns.Net.SendRaw("SP", lang, wire, entry.target and { entry.target } or nil)
	Sync.stats.answers = Sync.stats.answers + 1
	ns:Fire("AA_SYNC_ANSWERED", lang, entry.target, #list)
end

local function CountKnown(known)
	local count = 0
	for _ in pairs(known or {}) do
		count = count + 1
	end
	return count
end

-- m: decoded SR (sender, lang, known).
function Sync.OnRequest(m)
	local lang = m.lang
	if not lang or not ns.Channel.IsSelected(lang) then
		return
	end
	local now = GetTime()
	local whisper = ns.Comm.IsWhisperMode()
	local key = whisper and (lang .. "|" .. m.sender) or lang
	local knownCount = CountKnown(m.known)
	local outcome
	if pending[key] then
		outcome = "pending"
	elseif now - (lastAnswer[key] or -math.huge) < C.SYNC_ANSWER_INTERVAL then
		outcome = "recent"
	elseif whisper and now - (lastAnyAnswer[lang] or -math.huge) < C.SYNC_WHISPER_ANSWER_GAP then
		outcome = "gap"
	end
	if outcome then
		Sync.stats.skipped = Sync.stats.skipped + 1
		ns:Fire("AA_SYNC_INCOMING", lang, m.sender, knownCount, outcome, 0)
		return
	end
	local delay = RandomDelay(C.SYNC_ANSWER_DELAY_MIN, C.SYNC_ANSWER_DELAY_MAX)
	pending[key] = {
		lang = lang,
		target = whisper and m.sender or nil,
		known = m.known,
		since = now,
		timer = C_Timer.NewTimer(delay, function()
			Answer(key)
		end),
	}
	ns:Fire("AA_SYNC_INCOMING", lang, m.sender, knownCount, "later", delay)
end

ns.RegisterCallback(Sync, "AA_SYNC_REQUEST", function(_, m)
	Sync.OnRequest(m)
end)

ns.RegisterCallback(Sync, "AA_NET_RECEIVED", function(_, kind, _, lang)
	if kind == "SP" and lang then
		lastSeenAnswer[lang] = GetTime()
	end
end)

ns.RegisterCallback(Sync, "AA_CHANNEL_READY", function(_, lang)
	ScheduleRequest(lang)
end)

-- The first peer was found while the request was waiting for one.
ns.RegisterCallback(Sync, "AA_PEERS_CHANGED", function(_, lang)
	local wait = waiting[lang]
	if wait and ns.Channel.IsReady(lang) and ns.Peers.Count(lang) > 0 then
		-- A short delay, so a batch of new peers (member list, a reported
		-- online list) is complete before picking.
		ScheduleRequest(lang, wait.retries, C.SYNC_ANSWER_DELAY_MIN, "peer")
	end
end)

-- A left channel needs a new sync when joined again.
ns.RegisterCallback(Sync, "AA_CHANNEL_LEFT", function(_, lang)
	waiting[lang] = nil
	if requestTimers[lang] then
		requestTimers[lang]:Cancel()
		requestTimers[lang] = nil
	end
	for key, entry in pairs(pending) do
		if entry.lang == lang then
			entry.timer:Cancel()
			pending[key] = nil
		end
	end
end)

-- Switched to whisper mode: the sync request on the channel went nowhere.
ns.RegisterCallback(Sync, "AA_COMM_MODE", function()
	for _, lang in ipairs(ns.Channel.GetReadyLanguages()) do
		ScheduleRequest(lang)
	end
end)
