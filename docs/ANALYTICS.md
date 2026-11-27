# Analytics and player feedback

What Goo Lineage V2 learns about how it is played, so the owner can tune it (2026-11-27). Two parts: Roblox's analytics
(numbers, on the Creator Hub) and the feedback card (players' own words, in a DataStore). Nothing here stores a name or a
user id.

## 1. Roblox analytics (server/Analytics)

Sent only from the published game's server; a Studio play test prints them (`[GooLineage] analytics: ...`) instead.
Charts fill about a day after the first events. Where: Creator Hub > Creations > the experience > Analytics.

Roblox already counts, with nothing from us: players a day, new players, session length, retention (D1/D7/D30), Robux
earned, each pass and product's sales, devices, where players came from, crashes and frame rate.

| Page | What we send | When |
|---|---|---|
| Economy | `Coins` in (Source) and out (Sink), by kind (Shop, Upgrade, Smithy, TimedReward, Gameplay, IAP, Onboarding, ContextualPurchase, Other) and by item = the reason (the village action such as `Sell` or `UpgradeArea`, `Robux:<product>`, or the server module such as `ZombieFights`) | summed per player and reason, every `Config.Analytics.FlushSeconds` (60 s) and when the player leaves |
| Funnels > Onboarding | the tutorial's steps in order (`01 book` ... `16 social`, `17 done`): where new players stop | when a player reaches a step |
| Custom `TutorialSkipped` | the step they skipped at | Skip in the tutorial |
| Custom `SlimeHatched` | value = how many; rarity (base, dual, secret, material), in game or while away | counted, sent with the minute's flush |
| Custom `PackFight` | value = how many; won/lost, the pack's band | counted, sent with the minute's flush |
| Custom `DungeonRun` | value = the wave reached; VICTORY/DEFEAT, level, map or zone | a Dungeon or zone run ends |
| Custom `Feedback` | value = the stars; stars, topic | a feedback message is sent |
| Custom `LeftGame` | value = the village level; tutorial step, hours played (band), slimes owned (band) | the player leaves |

How coin flows are caught: every save change goes through `PlayerData.update`, which compares the coins before and after
and names the flow by its `why` argument, or by the name of the module that asked. A new coin source therefore shows up on
its own, under its module's name; a kind of `Other` there means `AnalyticsMap.kind` needs a line for it.

Roblox's limits (per place): 10 currencies, 10 funnels, 100 custom event names, 3 fields an event, about 120 + 20 x players
events a minute. We use 1 currency, the onboarding funnel and 7 event names.

## 2. The feedback card (server/Feedback, client/UiFeedback)

- A round speech-bubble button left of the trophy (shown once the tutorial is over) opens a card: five stars (required), a
  topic (Fun, Too hard, Too slow, Bug, Idea; optional) and a line of up to 300 characters (optional).
- It opens by itself once, after 30 minutes of play with the tutorial done, unless the player already sent one.
- One message a player every 10 minutes. The line is filtered by Roblox before it is kept (a line the filter could not
  check is dropped; the stars stay).
- Kept in the DataStore `Feedback1`, one key a day (UTC date, `2026-11-27`), at most 2000 a day. Each record: time, stars,
  topic, line, device (Phone/Tablet/PC/Console), place version, village level, hours played, slimes owned, whether the
  tutorial is done. No name, no user id.
- Numbers: `Config.Feedback`.

### Reading it

Open the published place in Studio (with Game Settings > Security > Enable Studio Access to API Services on) and run
`tools/read_feedback.luau` through the Studio MCP (`execute_luau`, Edit). It returns the last 14 days, newest first, with
the average stars. The stars' average and the topics also show on the Creator Hub under Custom events > `Feedback`.
