# Changelog

## v1.4.3 (2026-12-22)

- Answers now always go straight to the player who asked. With many players
  online on Forever, the asker often didn't get them.
- Answers given while you were offline now arrive after your next login. This
  works as soon as the other players have this version too.
- "Withdraw" now always withdraws the question it was clicked on. It could
  hit another one when both "Questions" and "My questions" had one open.
- Players in the same group or guild now find each other reliably. Until now
  the addon took another player's greeting for its own when both had the same
  role (player or mentor).

## v1.4.2 (2026-11-22)

- New Discord invite link on the About page and in the README.

## v1.4.1 (2026-11-13)

- Sync fixed: the addon now also finds other AskAzeroth users in your group,
  raid and guild, and learns about everyone your contacts know to be online.
  The sync no longer gives up when nobody is known right after login; it
  starts as soon as the first other user is found.
- Debug output (`/aa channels debug`) rewritten: every line now says in a
  plain sentence what the addon does and why – which users it found or lost,
  whom it asks for missing questions, what a sync brought (new questions and
  answers) and why a message was ignored. `/aa channels` also shows how many
  users are known per language and when the last sync data arrived.

## v1.4.0 (2026-11-10)

- New "About" page: who made the addon (Phenom), version, and links to Discord, CurseForge, Wago, GitHub and bug reports, ready to copy.
- The window header now shows how many players and mentors are online with
  AskAzeroth (hover for the numbers per language). It is an estimate: the
  addons tell each other who is online, so the numbers settle a few seconds
  after login. Players with an older version count as players.

## v1.3.1 (2026-11-08)

- Glossary: terms are now found in any spelling, in texts and in normal chat
  ("Dps", "dpS", "DPS", also Ä/É/Я). Short forms whose other spellings are
  everyday words ("IF", "Add", "OP" and a few more) stay as written.
- Glossary: new entry Hall of Thanes (WoW: Forever dungeon beneath Ironforge,
  levels 13 to 18), also found by searching "HoT". The HoT tooltip (heal over
  time) now says that HoT often means this dungeon in group searches.

## v1.3.0 (2026-11-08)

- FAQ: shift-click an entry to copy it into the chat as "AskAzeroth: question
  answer". Long entries are split into numbered messages (1/3, 2/3 …): after
  each Enter the next part is waiting in the chat input, Escape stops. Players with
  AskAzeroth see "AskAzeroth" as a link: hover shows the whole entry in their
  language, a click opens it in the FAQ. Works for FAQ links in answers too.
- FAQ: "Send to chat" under an open entry sends it right away to the chat you
  last wrote in (say, party, guild, whisper, channel …), split into several
  messages when it is long.
- Minimap button: now a standard LibDBIcon button, so minimap addons
  (SexyMap, Leatrix Plus, button collectors …) hide it until you hover the
  minimap, like other addons' buttons. Position, the show/hide setting and the
  notification badge are kept.

## v1.2.0 (2026-11-06)

- FAQ: where to learn weapon skills. Which weapon master in which capital
  teaches which weapon types (Alliance and Horde) and which weapon types
  each class can learn.
- Forever: no more "AskAzeroth tried to call the protected function
  ListChannelByName()" errors. Other AskAzeroth users are now found when they
  join a language channel, and players from earlier sessions are
  remembered.

## v1.1.4 (2026-11-05)

- Forever: your own name is right from the start even when the game reports
  first name and surname separately, so other players see your questions as
  yours and "solved"/"withdraw" reach them.

## v1.1.3 (2026-11-05)

- The close button (X) of the AskAzeroth window is visible again; v1.1.2
  hid it while fixing its click.

## v1.1.2 (2026-11-05)

- `/chatlist AskAzerothEN` (or DE, FR …) shows the channel members again;
  only the addon's own background lists stay hidden.
- Forever: the close button (X) of the AskAzeroth window works again; before,
  only Escape closed it.

## v1.1.1 (2026-11-05)

- Forever: the addon now recognizes its own messages even when your name
  ("First Surname") is reported differently than the game's own name
  functions say. Before, it could send messages to yourself, which then
  showed up as "collision" drops and cost one of the players a message goes
  to. Your own questions now carry the same author name on every client.
- `/aa channels` also shows your own name as the addon sees it.

## v1.1.0 (2026-11-05)

- New command `/aa channels`: shows whether the addon's chat channels are
  joined (with their number), what was sent and received on them, and all
  channels of your client. `/aa channels debug` prints channel events to chat
  as they happen (joins, notices, messages), also after a reload, until
  `/aa channels debug off`. Helpful when questions don't arrive.
- Forever: questions and answers reach other players again. Forever blocks
  addon messages in chat channels, so AskAzeroth now finds the other users
  through the channel's member list and sends to them by (hidden) whisper;
  they pass new questions and answers on.
- Forever: names without a realm ("First Surname") are recognized, so your
  own questions, answers and whispers to other players work again.

## v1.0.2 (2026-11-03)

- Search: searches by words instead of the exact phrase. "how does aggro" or
  "wie funktioniert Aggro" now find the Aggro glossary term and the FAQ
  entries about threat; question words are ignored, and other names from
  the glossary count too (aggro = threat = Bedrohung).
- FAQ: a search in "All topics" also shows matching glossary terms (marked
  "Glossary"). Terms whose name matches come first, then the FAQ entries.
- FAQ: the glossary now sits right below "All topics" in the topic list.
- Search: plurals find the singular too. "HoTs" finds HoT in the glossary,
  "bosses" finds the FAQ entries about bosses. The glossary search now also
  ignores accents and the case of Russian letters.

## v1.0.1 (2026-11-03)

- Glossary: new term "Enrage" in all languages.
- Glossary: plurals are marked too ("DoTs", "HoTs", "Tanks", "bosses",
  Russian "ДоТы"), in texts and in chat.

## v1.0.0 (2026-11-03)

First release. AskAzeroth is community driven: questions only reach players
running the addon, so the more players and mentors use it, the faster
answers come. Tell your guild and friends!

### Ask and answer
- Ask a question with a category (quest, class, dungeon, profession,
  interface, other), a short summary, optional details and its language.
  Questions go from player to player over hidden addon channels, one per
  language; there's no website and no external tool.
- Threads: any number of answers per question. Mark your question as
  solved or withdraw it. Questions stay in the list for 3 days (1 day once
  solved), the thread shows the time left.
- Questions and answers show who wrote them with level, race and class.
  Solved questions are marked green, your own questions blue.
- Limits against spam: one question per minute (the buttons count down the
  seconds), up to 5 open questions at once.
- Questions asked while you were offline are fetched from other players
  after login.
- Questions page filter dropdown: "Hide solved", "Hide answered" (shows
  only questions that still wait for help) and "Keep the ones I answered"
  (on by default).
- FAQ suggestions while you ask: matching FAQ entries show up as you type,
  so you often have the answer before anyone has to reply.

### For mentors
- Mentor mode with notifications per category ("Silent" or "With sound"),
  optionally only for certain classes or up to a level. Questions from
  favourites and answers to your own questions always notify you.
- Notifications never pop up in combat, optionally wait in instances, can
  be limited to one every 1 to 15 minutes and moved in Edit Mode. Choose
  the sound and whether a counter shows on the minimap button and the
  Questions tab.
- Attach up to 3 FAQ entries or glossary terms to an answer; readers open
  them with one click, FAQ entries in their own FAQ language.

### FAQ and glossary
- Built-in FAQ with hundreds of beginner questions in topics such as first
  steps, quests, each class, combat, travel, gold, professions, groups,
  chat, interface and AskAzeroth itself. Search by word (also other word
  forms and without accents). The FAQ can be shown in every addon
  language; entries not translated yet appear in English.
- A hint points to Wowhead for looking up quests, items and NPCs.
- Glossary with over 160 game terms and chat abbreviations (Aggro, DoT,
  BoP, LFG, roles, raid words, stats, spec short forms, chat slang, dungeon
  short names …), in all seven addon languages. Terms in FAQ answers,
  threads and the normal chat show their explanation on hover and open the
  glossary on click (the chat part can be switched off). In the chat, the
  AskAzeroth logo in front of a marked term shows where the marking comes
  from.
- Abilities named in FAQ answers, the glossary and threads are real spell
  links with icon and tooltip; shift-click posts them in chat.
- FAQ answers show keys, buttons, menu entries and chat commands in their
  own colours.

### Your own lists
- My questions: your questions with their answers, kept as long as you
  like.
- Pinned: pin any helpful answer, also on other players' questions; it's
  kept with the question and never expires.
- Players: favourites (their questions first), ignored players (folded
  away), notes and a "helped me" counter, all kept on your computer only.

### Window and setup
- Main window (`/aa`) with the pages Questions, My questions, Pinned,
  Players, FAQ and Settings, in the look of the game's own windows.
- First-run setup on the first login: languages, new player or mentor,
  which questions should notify you. `/aa setup` starts it again.
- Minimap button and addon compartment entry; the tooltip shows how many
  questions are waiting for an answer.
- 7 languages: English, Deutsch, Français, Español, Italiano, Русский,
  Português.
