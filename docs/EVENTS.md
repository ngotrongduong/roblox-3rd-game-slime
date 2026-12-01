# Events that bring players back (design, 2026-12-01; the owner picks which to build)

What the game already has for coming back (docs/GAMEPLAY.md §13): the 7-day check-in, three daily and the weekly quests,
online gifts, Goals, the Lucky Wheel, the Index gifts and the Arena season. They reward a visit. What is missing is a
**reason to come back at a given time** and **something that is only there for a while**. The events below add that,
cheapest first. Every event is run by the server clock (UTC), needs no code change to start or stop once built (dates and
numbers live in `Config.Events`), shows one banner chip in the top strip with its countdown, and pays in what the game
already has: coins, luck minutes, materials, gear, dishes and the two new egg potions (Mutation Potion, Stat Potion).

| # | Event | When | What the player does | Why it brings them back | Cost to build |
|---|---|---|---|---|---|
| 1 | Rainbow Hour | twice a day, 1 hour (e.g. 12:00 and 20:00 local time of the main audience) | eggs **laid** in the hour get x2 Secret / Dual chance; a big rainbow appears in the sky over the village for the hour (the owner, 2026-12-01) | an appointment twice a day; breeding on time | small: `Config.Luck.ServerBonus` is already the hook |
| 2 | Weekend Hatch Festival | Fri 00:00 to Sun 24:00 UTC | incubators hatch 2x faster, luck x1.5, a festival quest line of 5 steps (lay 10 eggs, hatch 10, find a new kind...) whose last step pays a Mutation Potion | the weekend peak; a full line to finish | small to medium: quests reuse `shared/Rewards` |
| 3 | Welcome Back gift | on the first visit after 3+ days away | a gift box: coins, 30 min luck, one Stat Potion; after 7+ days also a Mutation Potion | wins back players who drifted off | small: one check at join, one sheet |
| 4 | Boss Rush weekend | one weekend in four | the Raid / World Boss drops potions (25% each, as the original game's serums) and double materials | gives the fighting side a goal tied to breeding | medium: drop table + banner |
| 5 | Slime Show (weekly) | Monday to Sunday | each week one theme ("fastest slime", "a Blue Dual", "highest HP"); the player enters one slime; reaching Bronze / Silver / Gold thresholds pays potions and coins (thresholds, not a ranking, so everyone can win) | a weekly breeding goal that uses genetics and the new potions | medium: one sheet, one rule per theme |
| 6 | Season Festival (monthly, 2 weeks) | e.g. a Winter, a Spring, a Summer festival | festival tokens from quests, fights and hatches; a token shop (potions, a festival helm, dishes); **one festival-only Secret slime** that can only be bred while the festival runs, with its own page in the Index | the strongest pull: something that will not come back for a year | large: shop, art for the Secret and the helm, the recipe gate |

## How they fit together

- The two egg potions are the shared prize: rare from the Wheel, sure from finishing an event. A player who saves potions for
  Rainbow Hour stacks x5 on x2: events and potions sell each other.
- The full-screen debut of a first find (Config.HatchDebut) is the payoff of every breeding event: Rainbow Hour and the
  festival Secret are made to produce first finds.
- Nothing is pay-to-win and nothing needs Robux (docs/DESIGN.md §2). A Robux "Festival Pass" could come later, with the
  owner's prices.

## Suggested order

1. Rainbow Hour + Welcome Back gift (small, a few days of work together, visible at once).
2. Weekend Hatch Festival (reuses the quest code).
3. Slime Show, then Boss Rush weekend.
4. Season Festival last: it needs art (the festival Secret's model and look, a helm, the shop's icons).

## Rules for every event

- The server decides who qualifies and pays once (a claim is saved at once, like the daily check-in); the client only draws.
- Times come from the server clock, never the device's.
- A Studio play test never touches real saves; a debug switch in the Studio menu starts any event at once for testing.
- Every word on screen is English. Rewards show as their picture and a short number.
