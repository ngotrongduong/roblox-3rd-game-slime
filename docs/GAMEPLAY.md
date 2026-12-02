# Gameplay: the living slime village (approved by the owner, 2026-10-29)

The owner's direction for Phase 2 (`docs/DESIGN.md` §6): the game starts with 4 slimes living in the player's
village. They eat, rest, work, pair, lay eggs, carry eggs to the incubators, raise babies and train, as a lively
Sims-style ecosystem. Where this file differs from `docs/reference/01-core-farm.md` or `docs/MAP.md`, this file wins.
Every number is a first value in `Config`; the owner tunes them by playing.

## 1. Colours

### 1.1 The rule
1. Every slime carries its **base colours**: a plain slime of colour A carries {A}; a Dual of A+B carries {A, B}; a
   Secret of the A+B recipe carries {A, B}; a same-colour Secret (Snow Rabbit, white+white) carries {white}. A
   Material slime carries its base colour. What you see is what you breed: there is no dominance and no hidden
   allele any more, and the old pattern gene (solid / duochrome) is gone.
2. The **pair's colour set** is the union of both parents' base colours (n distinct colours, 1..4).
3. One categorical roll picks the baby's kind (table 1.2); then a uniform pick inside that kind's pool:
   - **Dual**: every unordered pair of two DIFFERENT colours of the set → n(n-1)/2 designs (`DualDesigns`, one per pair).
   - **Secret**: every unordered pair of the set, same colour included → n(n+1)/2 recipes (`SecretRecipes`, 66).
   - **Plain**: one base colour of the set.
   - **Random**: one BASE colour (plain only, never Dual or Secret) that neither parent carries.

| Colour set | Dual pool | Secret pool |
|---|---|---|
| 1 colour (navy × navy) | 0 | 1 |
| 2 colours (navy × red; Tartan × Tartan) | 1 | 3 |
| 3 colours (Tartan navy+red × yellow) | 3 | 6 |
| 4 colours (Tartan × Daisy yellow+white) | 6 | 10 |

### 1.2 The kind roll (luck 1)

The pairing kind comes from the parents' rarity (plain, dual, secret; a Material parent counts as plain) and, for two
rare parents, whether their appearance is the same definition.

| Pairing | Secret | Dual | Plain | Random |
|---|---|---|---|---|
| plain A × plain A | 1% | – | 89% | 10% |
| plain A × plain B | 1% | 4% | 85% | 10% |
| dual × plain | 2% | 25% | 63% | 10% |
| dual × same dual | 3% | 50% | 37% | 10% |
| dual × other dual | 4% | 40% | 46% | 10% |
| secret × plain | 3% | 20% | 67% | 10% |
| secret × dual | 5% | 40% | 45% | 10% |
| secret × same secret | 10% | 60% | 20% | 10% |
| secret × other secret | 7% | 45% | 38% | 10% |

- When the dual pool is empty (a one-colour set), the Dual share goes to Plain.
- **Luck** multiplies Secret and Dual (each capped at `Config.Mutation.ChanceCap`); what they gain is taken from Plain.
  Random stays 10%.
- **Material**: a Plain baby comes out in a material with `MaterialChance` (2%, × luck), weighted by tier as in
  `docs/MATERIALS.md`. Never inherited.
- **Pity**: the `PityThreshold`-th plain egg in a row (materials do not count as plain) becomes a Dual from the pool,
  or a Secret with `PitySecretShare` (always a Secret when the dual pool is empty).
- Examples: navy × red → navy 42.5%, red 42.5%, Tartan 4%, Secret 1% split evenly over navy-navy, red-red, navy-red,
  another base colour 10%. Tartan × Tartan → Tartan 50%, navy 18.5%, red 18.5%, Secret 3% (1% each of the three
  recipes), another base colour 10%.
- A slime's saved genes are its base colours: `colourGenotype.alleles` = {A, A} for plain A (or a material on A),
  {A, B} for a Dual or Secret of A+B. `visibleColour` = the plain colour, or the Dual's `bodyColour`, or for a Secret
  its first colour.

## 2. Luck

`Luck.multiplier(farm, now, serverBonus?)` = new-player luck (×5 for 30 min after the tutorial, ×3 for 30 more, as
now) × server bonus (`Config.Luck.ServerBonus`, 1; a live server event may pass more) × potion (farm field
`luckPotionUntil` + `Config.Luck.Potion`, not sold yet) × VIP (`Config.Luck.Vip`, a Robux pass at Launch, the owner
approves it; 1 for now). It multiplies the Secret and Dual chances, the Material chance and every stat-gain chance
(on hatching and at the training ground).

## 3. Stats

- Start 1 STR (attack) · 1 DEF · 1 SPD · 10 HP, level 4.
- On hatching: as before (`Breeding.inheritStats`): each stat between the parents; one stat beats both with
  `ImproveChance` × luck.
- **SPD** is movement speed (hauling, walking to work) and dodge in fights; walking speed =
  `Config.Village.WalkSpeed × (1 + (SPD - 1) × Config.Village.WalkPerSpeed)`. Work speed comes from the area level,
  not from stats.
- **Training ground**: the player assigns a slime and a stat. A session lasts `SessionSeconds` (90); at the end,
  `+1` (HP `+10`) with chance `Base × Soft / (Soft + value - 1)` × luck × area factor, where Base 0.60, Soft 10 and
  for HP value = hp / 10. Area factor `1 + (level - 1) × ChancePerLevel` (×2 at level 50); session time shrinks by
  level too.

## 4. Needs, personality, friends

| Need | Falls | Rises | Thresholds |
|---|---|---|---|
| Fullness 0-100 | 2 / min idle, 3 / min working or training | eating | ≤50 goes to eat · ≥60 may pair · ≤25 **hungry: no breeding, works at 50%** |
| Energy 0-100 | 2 / min working or training, 0.5 / min idle | sleeping +5 / min | ≤20 stops work and sleeps, wakes at ≥90 |
| Fun 0-100 | slowly | playing, chatting, babies | emotions only, no penalty |

Each slime has one personality trait (Hardworking, Lazy, Playful, Shy, Chatty, Glutton), fixed at hatching from its
seed, which weights what it likes to do and its faces; and up to 3 best friends (friendship grows by chatting and
playing). Nothing dies of hunger and no stat is ever lost to hunger.

## 5. Food: collection boxes → storehouse → kitchen → fridge

- Raw: Fish (pond) +20 fullness; Carrot and Cabbage (garden) +15.
- **Collection boxes** at the pond and the garden: the worker puts its catch or harvest there; a full box pauses the
  work.
- **Idle slimes carry** box → storehouse (pantry), and storehouse → kitchen counter when the cook needs ingredients;
  cooked dishes go into the **fridge** in the kitchen. With nobody idle, the worker itself carries when its box is
  full, so the village never jams. Offline (and in the abstract sim) every carry happens at once.
- **Dishes** (2026-11-03, grown 2026-11-15; every number in `Config.Food`, why they are what they are in `docs/ECONOMY.md`):
  22 recipes (`Config.Food.DishOrder`): 16 in 4 rarities x 4 stats, two Lasting Stews and four Legendary dishes. The player picks a
  recipe for each kitchen position (default Grilled Fish); a cook with an ingredient missing waits, takes nothing, and the models
  of what it lacks float over it, crossed out.

  | Rarity (`Food.DishRarities`) | Kitchen level | Buff | Lasts | Cook, level 1 | Sells for |
  |---|---|---|---|---|---|
  | Common | 1 | +4% | 10 min | 120 s | 1000 |
  | Uncommon | 8 | +6% | 11 min | 150 s | 1100 |
  | Rare | 20 | +9% | 13 min | 200 s | 1300 |
  | Epic | 35 | +12% | 15 min | 300 s | 2000 |
  | Legendary | 45 | +20% | 25 min | 360 s | cannot be sold (price 0) |

- **Spices** (2026-11-15; `Config.Food.Spices`, `SpiceOrder`): a spice is bought at the Market's **Grocer** tab for coins and
  kept in `farm.spices` (schema 17), never eaten raw, never used to revive, not counted in the storehouse. Wild Honey (uncommon)
  500 coins, Moon Truffle (epic) 8000, Golden Saffron (legendary) 40000 (`price`); at most `SpiceCap` 99 of each, and a buy is
  1 to `SpiceBuyMax` 10 at once, checked on the server at the Market (`BuySpice { spice, count }`, refused with `TOO_FAR`,
  `UNKNOWN_SPICE`, `INVALID_COUNT`, `FULL` or `NO_COINS`; coins and spice change in one step).
- **Spice dishes** (the owner, 2026-11-15): a recipe that holds a spice among its ingredients.
  - **Lasting Stew** (kitchen level 10; Wild Honey + trout + carrot) gives +3% to all four stats for 60 min, **Grand Lasting Stew**
    (level 25; Moon Truffle + salmon + pumpkin) +5% for 90 min. Both cook in 240 s, fullness 90; their own numbers sit on the
    dish (`Food.dishValue(dish, key)` reads the dish before its rarity row), and the stat is `"all"` (`Stats.applyBuff` raises
    each of the four stats by the percent; the same code for fights and the slime sheet).
  - **Legendary dishes** (kitchen level 45, +20% for 25 min, cook 360 s, fullness 100): Golden Carp Royale (attack), Saffron
    Puffer Crown (defence), Saffron Star Tart (speed), Saffron Banquet (health), each with a Golden Saffron.
  - **Batch rule** (`Config.Food.SpiceBatch` 4, `Food.cookYield`): one cook with a spice makes up to 4 dishes from one set of
    ingredients and one spice, as far as the fridge (and the box) has room; other dishes make `Config.Work.KitchenYield`.
  - **They cannot be sold** (`Food.sellable` false; `Shop.sellDish` refuses `NOT_SELLABLE`): the Dishes tab lists only sellable
    dishes and the client says "Spice dishes cannot be sold."
- **The "all" buff and re-buffing**: when a slime's auto dish ("When hungry") is a dish whose live buff still has more than
  `Config.Food.RebuffShare` (10%) of that dish's `buffSeconds` left, the slime eats the cheapest raw food instead and keeps the buff
  (`Food.chooseMeal`); a buff from before dishes were recorded counts as not fresh.

- **Reserve**: the kitchen takes nothing while the storehouse holds fewer than one food per slime.
- **Eating**: a hungry slime eats raw food from the storehouse, lowest rarity first, so rare food stays for recipes. From
  the Food list the player taps a dish, then a slime: **Feed** (now, at any fullness) or **When hungry** (it eats this dish
  by itself; with none left, raw food). Nothing else eats dishes.
- **Buffs**: one per slime, a new one replaces the old, they count in fights only. A live buff shows the stat's icon and
  "+N%" over the slime, with particles made of the owner's icon of that stat (stars, shields, bolts, hearts), each with its own
  motion and start burst; rarer is denser, nearest few slimes only, off at low graphics quality.
- **Selling**: the Dishes tab at the Market buyer (sellable dishes only); spices are bought on the Grocer tab beside it.
- **Levels**: kitchen = faster cooking and higher rarities; pond and garden = rarer catches, moving from `weight` at level 1 to
  `topWeight` at level 50; pantry = storehouse room and the coin vault, the larger of 2000 and 3 x the upgrade price at its
  level. Fight income stops at the vault ("Vault full"); selling always pays in full, even above it; coins held never fall.
- Storehouse and fridge capacities grow with their area's level. Start: 10 fish + 10 carrots in the storehouse.
- Offline: the village runs up to 8 h (the original's cap), everything made goes straight to the storehouse.
- Buffs are kept on the slime (`buff = { stat, percent, untilTime, dish }`).

### Food economy rebalance (2026-10-30)

- Idle hunger falls at **1.5 fullness/minute**, working at **2.25/minute** (baby factor unchanged).
  Common Koi and Blue Fish replenish 25 and 22; carrot and cabbage replenish 20. Recipes
  remain optional bonuses, not a source of free fish or vegetables.
- The baseline assumes one fisherman and one gardener with **SPD 1** at level 1; no speed bonus
  is assumed. Each harvested garden plot yields ONE vegetable, after hoe, plant, three waterings
  and harvest. Water boosts growth; crops still need real time to ripen.
- Measured with the real simulation, `lune run tools/balance/food_sim.luau 24 0.55` (a full village, 24 hours, 45% of
  work time taken away for walking and hauling, every fishing and garden slot staffed with a worker and a reserve):
  no slime goes hungry at the 13 levels tried from 1 to 50 and the storehouse ends full, with lowest fullness about 50. The 45% is
  an assumption; a Studio play test at the 72-slime cap is still to do. `tests/spec/food_balance.luau` keeps this checked.
- A kitchen takes raw food only with a cook, room in the fridge and the reserve above (changed 2026-11-03).
- Starter inventory (10 Koi + 10 carrots) covers garden establishment; players must still assign
  slimes to fishing, gardening and hauling. No idle farm can feed a full village without workers.

## 6. Work areas

| Area | Work | Level 1 output |
|---|---|---|
| Fishing pond | fish → its box | 1 fish / 60 s |
| Garden | hoe → plant → water each growing stage → harvest → its box | 1 vegetable per six tending actions (stages also grow over time) |
| Kitchen | cooks from the counter | 1 dish / 120 s |
| Training ground | trains one stat | 1 session / 90 s |

- Each area starts with **1 work slot**; more at levels 11, 21, 31 (max 4). Each slot may also have one **reserve**
  slime who takes the shift when the worker is tired or hungry.
- A hungry worker works at 50%. Work time shrinks a little with the area level.
- **Population limit (refined 2026-10-31)**: increases gradually with each village level, rather
  than jumping by 15 when a new workforce tier opens. Checkpoints: level 1 → **12**; level 7 → 13;
  level 10 → 13; level 20 → 27; level 30 → 42; level 40 → 57; level 50 → **72 maximum**.
  Between checkpoints, capacity is linearly interpolated and rounded down, so each level adds
  **0, 1 or 2 slimes** (never 15 at once). Before the second fish/garden work slots unlock at 11,
  capacity rises slowly to keep starter-SPD food production sustainable. The village level is the
  floored average of all six area levels (`VillageStages`); eggs reserve spaces. Existing saves
  above the limit retain all slimes, but cannot breed until space opens. Max assignments: 4 fishers,
  4 gardeners, 4 cooks, 4 trainees and 4 breeding pairs (8 slimes).
- Area levels (1..50) are saved; upgrading costs coins (§8).

## 7. Breeding: nests, pairs, incubators

1. The breeding area starts with **2 nests, 2 incubators and 2 pair places**; levels add more.
2. The player sets the pairs at the breeding area (two adults a pair). A pair stays until the player changes it.
3. When both slimes of a pair are rested (`breedReadyAt` passed), fullness ≥ 60, not hungry, energy above the tired
   line, not working, and a nest is free and the village has room: they **walk in by themselves**, play and court in
   the room (hearts) for `CourtshipSeconds` (60), then go to a nest together and **lay one egg**. The baby is decided
   at that moment (§1, §3).
4. The egg **looks like a plain egg** until it hatches (the client is never told the embryo).
5. Incubation takes `IncubationSeconds + (babyLevel - 4) × IncubationPerLevel` (60 s + 1 s a level), shortened by
   the breeding area's level. The owner's rule (2026-10-29): right after laying, **one of the two parents carries the
   egg to a free incubator** (before resting). If none is free, the egg **stays in the nest and hatches there too,
   `NestSlowFactor` (2) times slower**; an idle slime moves it as soon as an incubator frees up. The clock runs from
   the moment the egg is laid: moved into an incubator, it keeps the progress made and runs the rest at full speed.
   (A nest egg saved before this rule starts its nest clock when the save is loaded.)
6. Parents rest after laying (the original's cooldown formula) and lose energy; then come back by themselves.
7. Hatching (the reveal by rarity comes later) → the baby lives in the **nursery inside the breeding area** and grows
   up (the existing growth formula, ~5 min). Adults bring it food, play with it, and sometimes take it for a walk
   round the plaza and back. Grown up, it leaves for the village.

## 8. Money, selling, death (rules now; fights come in the fights phase)

- Slimes earn coins by fighting zombie slimes outside the village; coins pay for upgrades. SPD gives dodge; dish buffs
  help. The owner's design of 2026-11-02 is in `docs/ECONOMY.md` (three camps by level, 4 squads of 4, coins for every death).
- A slime killed in a fight **dies** and becomes a **ghost** waiting at the village gate; the player has **15 minutes
  of play** to revive it with food, else it is **lost for good** (`Config.Village.GhostSeconds`; the owner, 2026-11-02).
  A ghost does not eat, work, breed or train. The save has the field (`ghostUntil`). A revived slime stays in the
  village, **out of its team**: the team goes on with the members it has left, and the player puts it back if they
  want (`Zombies.revive`; the owner, 2026-11-16).
- Spare slimes are **sold at the shop** in the Market; the higher the level, the more coins (`Mutations.sellValue`).
- In this build: selling at the shop and paying coins for area upgrades; fights and ghosts later.

### Teams (the owner, 2026-11-03)

- Line-ups are set at the **team banner**, a waving flag just inside the village gate (`Layout.plotMuster`,
  `server/WavingFlag`); the Teams prompt works only within `GateRangeStuds` (10) of it, and an attack only within
  `SendRangeStuds` (16) of the zombie group. Both used to work from far away.
- Teams open as the village grows: team n from village level `TeamOpensAt[n]` (1, 10, 20, 30), 4 at most. A closed team
  cannot be filled, sent or set to repeat (`LOCKED`); a line-up left in one by an old save can still be emptied.

### The fight (the owner, 2026-11-03: "each slime is its own individual, so is each zombie")

- The server runs the fight (`shared/Combat`, `server/ZombieFights`); the client only draws its events
  (`client/ZombieFight`, `client/FightFx`). **No camera effects**: the player watches from outside.
- Every fighter opens at its own moment and keeps its own beat (a little off each time). A blow is announced
  `WindupSeconds` before it lands, so the attacker winds up; it lunges to the skin of its target and holds there a beat,
  and the blow leaves the mark of its way of fighting (the owner's battle art), goo and a knock-back. A dodge leaves
  after-images. A zombie that falls bursts on a ring with its coins; a slime that falls sees stars and fades. A team
  that wins cheers (`Config.Zombies.CheerSeconds`) before it marches home.
- **Way of fighting**: a slime fights by its strongest stat (a tie settled by its seed): **attack** goes for the foe that
  hits hardest, **speed** for the one with least health and circles to a new flank each time, **defence** draws more of
  the blows and steps in front of its most hurt team-mate, **hp** takes anyone. A zombie fights by its kind (rotten,
  toxic spits from a distance and goes for the weakest, plague). Fighters move about the field and never stand on one
  another.
- **Skills** every few blows (`Config.Combat.Skills`), each fighter counting from its own start so a team never strikes
  them all at once; the name is called out once over the caster: Goo Slam (attack: leaps onto its target, cracks the
  ground, splashes the foes beside it), Dash Strike (speed: three quick blows with after-images), Jelly Guard (defence:
  for a few seconds takes every blow aimed at a team-mate, harder to hurt), Belly Bounce (hp: leaps and hits every foe,
  knocking them off their beat); zombies Chomp (rotten), Acid Rain (toxic: acid falls on every foe) and Plague Burst
  (plague). Balance (`tools/balance/fight_sim.luau`): income within a few percent of before skills; the hardest camp
  (+5 levels) is won about 6 times in 10.

## 9. Village life (the slime brain, server)

Slimes that are not working or breeding choose what to do from their needs, personality and what the village needs
(Sims-style smart objects that advertise actions):
- Errands: box → storehouse, storehouse → kitchen, nest → incubator, food to babies.
- Daily life: eat at the storehouse (or the fridge if allowed), nap (campfire seats, benches, tree shade), watch the
  fish, smell flowers, splash at the fountain, warm up at the campfire.
- Social: greet, chat (icon bubbles), argue and make up, play tag, sleep beside a best friend, play with babies and
  walk them.
- With the player: look at them, hop closer, cheer when they arrive.
- Each action has its own face and motion (`Expressions`, `SlimeMotion`, `SlimeActor`).

## 10. The owner's notes after the first play (2026-10-29)

- **UI**: the first screens were too plain. A professional UI kit made by the UI agent from the owner's own button and
  frame art (`reference/goo-lineage-web/` art, `docs/reference/03-shell-ui-world.md`): one screen button that opens
  the slime info (every slime, its look, stats, needs, job). Every slime list suggests the best slime for the place.
- **Upgrade pads** replace the E prompts: a small round pad on the ground at every upgradable place, beside the path
  (never in the middle of it), easy to see. It shows the price of the next level ($0 while prices are 0), green when
  the owner can pay, red when not. Stepping on it upgrades one level. Only the plot's owner can use it.
- **SPD also sets work speed** (the original's job speed bonus: `1 + (SPD − 1) × 0.05`, capped), besides walking and
  dodging; the picker suggests the free slime with the highest SPD for a work place.
- **Fishing**: up to 4 fishing places, each with its rod: 1 at the dock's end near the water, 2 in the middle of the
  dock, 3 on the side pier once an upgrade builds it, 4 on the blue rock beside the pond. Press F near a place → the
  slime list with the suggestion. The fisher casts, waits, reels in and drops each fish into the **fish bin** outside
  the pond (holds 10). Fish models from the Studio assets (the pond's koi and blue fish).
- **Garden**: 4 work places around the two garden beds. The gardener hoes empty soil, plants, waters (the watering can
  held over its head) as the crop grows through its 4 stage models, then pulls the ripe crop and carries it to the
  **vegetable bin** outside the garden (holds 10 of any vegetables).
- **Breeding program**: press F at the breeding area → the slime list to put slimes into the program: 4 slimes
  (2 pairs) at the start, up to 8 (4 pairs) at the top level with 4 nests. Slimes rest after breeding.
- **The player helps**: when no slime is free, the player can pick up and carry eggs, vegetables, fish and dishes to
  where they belong (the same places the slimes use).
- **Carrying**: what a slime carries rides on its head and moves up and down with every hop.
- **Movement**: slimes have a collision box and do not walk through things, people or each other; they find their way
  around obstacles (pathfinding). The hop-walk is slower and natural, a slime's pace, not a dash.

### 10.1 Gaits (the owner chose in the movement lab, 2026-10-29; numbers in `tools/slime/hop_lab_lanes.luau`)

| Gait | Lab lane | Used when |
|---|---|---|
| walk | E Big leaps | normal moving: going to work, errands, carrying |
| stroll | F Slow and soft | only inside the breeding area, while a pair courts (the owner corrected it the same day: outside the breeding area every slime moves at the normal walk, sightseeing included) |
| baby | A Gentle | babies walking |
| babyQuick | D Quick hops | babies hurrying: following an adult on a walk, playing |
| glide | G Glide (no hops) | tired or hungry slimes, and sad feelings that fit it (sad, sulking, crying, bored) |
| (kept, unused) | C Heavy jelly | the owner does not like it much; kept for later |
| (kept, unused) | B Bouncy | not chosen; kept for later |

## 11. Build order

1. Rules in `src/shared` with Lune tests (inheritance, luck, needs, food, stations, training, breeding flow, village
   sim, save schema 3).
2. Server: a village per player, the slime brain, remotes.
3. Client: slimes drawn with `SlimeActor`, work motions, carried items, boxes and fridge, pickers, a small HUD.
4. The hatch reveal by rarity and the nursery.
5. The shop in the Market; area upgrades cost coins.

## 12. Tutorial and intros (2026-11-03)

A new player starts with eight navy adults (`Config.Farm.StarterCount`, the owner, 2026-11-04): a full team of four can go and fight
from the start while the others fish, garden and breed. A new player is walked through the game one step at a time (rules `shared/Guide`, server `server/Guide`, drawing `client/UiGuide`, ids
and numbers in `Config.Guide`). Each step is one short line in a card at the top centre (Next only where the step is a tip, Skip always),
an arrow on the real thing (a bobbing arrow over a place in the world with a trail of arrows from the player's feet, or an arrow beside a
HUD button that pulses) and it moves on only when the server sees the farm really change, checked once a second:

| Step | Line points at | Done when |
| --- | --- | --- |
| book | the slime book button | the book was opened |
| fish | a free fishing spot | a fisher works |
| garden | a free garden spot | a gardener works |
| food | the Food chip | the food sheet was opened |
| pair | the breeding house | a pair is full |
| egg | the breeding house | an egg was laid |
| hatch | the breeding house | the egg hatched |
| market | the Market button | the player stands at the Market |
| sell | the buyer | Next |
| smithy | the Blacksmith | Next; its opening pays the starter kit once (`Config.Guide.StarterKit`: 3 each of Hardwood, Silk, Ore, Crystal), "The Blacksmith gave you a starter kit! Craft your first weapon here." |
| home | the Home button | the player is home |
| pads | the cheapest upgrade pad | Next |
| team | the team banner | a team has a member (while there is no free adult: "Your baby grows up soon...") |
| attack | the nearest waiting zombie group | a team set out, or coins came from a fight |
| win | that group | coins came from a fight |

The tutorial's first egg is the boosted one (§7). While the tutorial runs, breeding is quick (the owner, 2026-11-03): a pair
goes courting before a nap or a meal, a courtship takes `TutorialCourtshipSeconds` (10 s), an egg hatches in `TutorialHatchSeconds`
(10 s in an incubator) and a baby grows up in `Config.Growth.TutorialGrowUpSeconds` (30 s; its birth time is set back, and it is still
drawn small at its hatch). The trail is a row of the gold arrows, each turned on the screen to point along the way.
Finishing or skipping sets `tutorialDone`, which starts the new-player luck.
After the tutorial, short intros open once each when they become true, one at a time, with a close button: a slime fell (the skull), the
vault is full (the pantry pad), the village is full (Market), enough coins for an upgrade (a pad), Repeat at the banner, teams 2-4 open, the
kitchen needs a cook, a dish is ready, the training ground, new recipes. An intro whose reason goes away closes unseen and may come back.

Saved in the farm as `guide` (schema 7: `step`, `mark`, `intro`, `introMark`, `seen`); saves from before it count the tutorial as done.
Two more intros (2026-11-04): a gift waits (the trophy button) and a second kind of slime was found (the slime book, which then opens on the
Index).

## 13. Rewards for coming back and the Index (2026-11-04)

One trophy button at the right edge (the owner's trophy art) opens a sheet with three tabs; a red badge counts the gifts waiting. It shows
only after the tutorial. Rules in `shared/Rewards` (Lune tests `tests/spec/rewards.luau`), server `server/Rewards`, drawing
`client/UiRewards`, every number in `Config.Rewards`. Days are UTC days of the server clock; the foot of each tab counts down to midnight.

- **Coins scale with the farm**: a reward is a share of the cheapest next area upgrade (`Village.upgradeCost`), rounded to two figures,
  never under `CoinFloor` (100). Coins bypass the vault limit. **Luck** is minutes of the luck potion (x2, `Config.Luck`), added to any
  potion still running, never more than `LuckMaxMinutes` (120) ahead; a chip in the top strip shows "x2 m:ss" while it runs.
- **Daily check-in**: seven days, one claim a day: 0.5, 0.75, 1, 0.5 + 15 min luck, 1.5, 2, 3 + 30 min luck. Missing a whole day starts
  again at day 1; after day 7 it starts again too.
- **Daily quests**: three a day, different kinds, the same three for the whole day (seeded by the player and the day), made only after the
  tutorial: lay eggs, hatch eggs, sell slimes (only with 6 slimes or more), slimes eat meals, beat zombies, upgrade an area (only while one
  can be upgraded). Progress is the lifetime count now minus the count when the quest was made (`lifetime.breeds`, hatched, `slimesSold`,
  `meals`, `mobsKilled`, the sum of area levels). Rewards 0.4 / 0.7 / 1 of the base; all three claimed gives 20 min of luck.
- **Online gifts**: nine gifts for minutes played today (1, 3, 5, 10, 15, 20, 30, 45, 60), coins and luck. Play is counted by the server
  (written into the save every minute and when the player leaves); a claim counts the unsaved seconds first.
- **Index**: the slime book has two pages, the player's slimes and the Index of every kind: 11 colours, 55 Duals, 66 Secrets, 18
  materials (the found ones from `discoveries`). A found kind is its 3D look with its name; a kind not found is a dark brown shadow
  ("???" except the colours). Secrets have no art yet: a found one is a golden shadow.

Saved in the farm as `rewards` (schema 8: `daily {streak, day}`, `quests {day, list, bonus}`, `online {day, secs, claimed}`,
`indexSeen`) and `lifetime.slimesSold`, `lifetime.meals`; old saves start fresh. Claims go through the Village remote (`ClaimDaily`,
`ClaimQuest`, `ClaimQuestBonus`, `ClaimOnline`, `IndexSeen`), each checked on the server and saved at once.

## 14. The Slime Dungeon (2026-11-04)

A private arena where the player's teams fight monsters that come in waves (the owner: more monsters each wave, their level and
strength rising). Numbers from the original (`docs/reference/02-battle.md` §5-7, §13), all in `Config.Dungeon`. Rules in
`shared/Dungeon` (Lune tests `tests/spec/dungeon.luau`, `dungeon_arena.luau`), the run in `server/Dungeon`, the portal in
`server/DungeonPortal`, screens in `client/UiDungeon`, the fight drawn by `client/DungeonFight` with the zombie fight's code.

- **The portal**: Egg Heist's portal (the owner, 2026-11-04: use the portal we have), rebuilt by the server from its kit meshes.
  ONE portal for everyone, in the Market across the square from the Blacksmith, its opening toward the fountain
  (`Layout.marketPortal`, `Config.Dungeon.Portal.Market`); whoever goes in fights in their own private arena.
- **Who may go** (the owner, 2026-11-04: not for new players): a farm with at least 20 slimes and a village of level 15
  (`EnterMinSlimes`, `EnterMinVillageLevel`). Until then a golden lock hangs in the ring for that player (drawn by their own
  client) and the prompt says what is missing in one line; the server checks the same.
- **Four dungeons, one depth** (the owner, 2026-11-15): Sunny Meadow, Mushroom Grove, Ember Lava and Frozen Ice
  (`Config.Dungeon.MapOrder`; maps in `docs/DUNGEON_MAPS.md`). The player picks one on the gate sheet (a tab each, `Maps.<id>.short`,
  with its "Best N"); a run, Next and Replay stay on the dungeon picked. The depth is one ladder of levels 1 to `MaxLevel` 200
  (`FirstLevel` 1) shared by all four. A level L is open while L is at most `Dungeon.maxOpen(best)` = min(200, 5 x (floor(best / 5)
  + 1)) where `best` is the deepest level cleared anywhere: levels 1-5 at first, 1-10 once 5 is cleared. Every `CheckpointEvery` (5)
  levels is a checkpoint. After a win the sheet offers Next Level (while a level above is open), Checkpoint (`DungeonJump`: the
  next multiple of 5 that is open), Replay or Leave.
- **The sheet**: the four tabs, the picked map's drops at the chosen level as a plain two-column list (picture, name, how many;
  `Dungeon.dropTable(mapId, level)`), the teams that are home and have members (several can go), the level, Enter.
- **A run**: 10 waves (`Waves`). A wave's crowd has a budget (`BudgetBase` 6 plus `BudgetPerWave` 3 a wave, so 6, 9, 12, 15, then
  x`BudgetLateFactor` 1.3 from wave `BudgetLateFrom` 6, at most `BudgetMax` 40) filled from the map's monsters by cost; wave 5
  (`MiniBossWave`) is the mini-boss alone, wave 10 (`BossWave`) the boss alone. One monster comes in every `SpawnSeconds` 0.8 s while fewer
  than `MaxAlive` 8 stand, at the arena's rim.
- **Monster levels** (by band): the run's level L has a main level (levels 1-10 rise evenly through 4 to 10; above that the main
  level is L itself) and a band of `BandSize` 10 levels (`FirstBandLow` 4 to `FirstBandHigh` 10 for levels 1-10; for L above 10, from
  10 x floor((L-1)/10) to that plus 10). `NearShare` 0.85 of a crowd stands within `NearSpread` 1 level of the main level; the rest are
  drawn anywhere in the band, never on wave 1, and at most one above the near levels per wave. The mini-boss is `MiniBossAbove` 1
  levels over the main level, the boss `BossAbove` 3.
- **Monster strength** (`Dungeon.stats`): a monster of level N has the stats of an even slime of that level (each stat N / 4, HP x
  `Config.Stats.HpPerLevel`), times its role factor (`RoleFactor`: swarmer, raider, spitter and shaman 0.55, armoured 0.65, mini-boss
  0.75, boss 0.85) and `PowerCurve(L)` (a line through 0.31 at level 4, 0.40 at 8-22, 0.45 at 30-67, 0.505 at 68 and 0.55 from 110), and
  its HP x`RoleHp` (mini-boss 3, boss 5); attack and HP grow x`WaveGrowth` 1.03 a wave. The curve was fitted with
  `tools/balance/dungeon_sim.luau` so that a team of the tier that level asks for (Common to 7, Uncommon 8-22, Epic 23-67, Mythic
  68-109, Legendary from 110) clears about `FitShare` 0.87. No luck: the old luck multiplier is gone.
- **Monsters**: each map has its own seven (Sunny Meadow: Sproutling, Honey Bee, Puffdandy, Glowmoth, Clover Snail, Bloomshell,
  Bramblehorn; the others in `docs/DUNGEON_MAPS.md`).
- **New roles and elites** (`docs/MONSTER-SYSTEM-V2.md`, milestone 1): from level 6 a map may also draw its new regular, once its
  model exists (no `Looks[id].mesh`, never planned): a *splitter* (at 25% HP a 1.2 s marked wind-up, then 2 copies of 25% max
  HP that never re-split and drop nothing), a *bomber* (marks a target, rushes it, bursts in 4-5 studs, dies, drops normally), a
  *binder* (ranged; a marked puddle slows 40% for 3 s, at most 2 per binder). From level 11 waves 3, 7, 9 hold one elite (from
  51, waves 7 and 9 two): a regular with Swift, Warded or Volatile, HP x2, attack x1.2, size x1.25, cost and coins x2, only if
  it fits the wave's budget. Never more than `MaxAlive` (8) living enemies, copies counted; a split that would pass it does not
  happen. Every monster carries a tier (regular, elite, mini, local) to the client.
- **Drops**: a monster's own `drops` (`Config.Dungeon.Maps.<id>.monsters[].drops`) are coins and food only. Every material comes from
  `Config.Dungeon.Loot`, rolled by role and level L with plain chances: the map's basic, Core Fragments, Monster Cores, Boss Essence
  and the map's trophy; the table is `docs/SMITHY.md` §2. `Loot.ClearBonus` 0.35: wave 10 pays 35% more basics, rounded. Coins go to
  the purse (the vault limit holds), "food" is carrots in the storehouse, the rest to `farm.materials`. Cloth and Residue no longer
  drop (saves still hold them). A wave's drops are paid when it clears; the wave in play is lost on a defeat or a leave.
- **Slimes**: a slime that falls is a ghost (the village's rule, revived with food); wounds carry from wave to wave and home. A run
  costs every slime that went energy 8 and fullness 2, once.
- **End**: Victory raises the best level and offers Next Level, Replay or Leave; Defeat offers Replay or Leave. Leave puts the player in
  front of their portal; the slimes walk home.

Saved in the farm as `dungeon = { best, maps }` (schema 9 had `best` only; schema 16: `best` is the deepest level cleared in any
dungeon and `maps[id]` each dungeon's own record, `Dungeon.recordClear(farm, mapId, level)`). The migration `ProfileLogic.migrateDepth`
turns an old best (a level of the old 1.6-a-level ladder) into min(round(40 x 1.6^(old - 1)), cap) where cap is the level of the fourth
strongest slime (`Config.Zombies.TeamSize`) rounded down to a checkpoint, clamped to 0..`MaxLevel`, and sets every map record to 0.
Requests through the Village remote (`DungeonEnter`, `DungeonNext`, `DungeonJump`, `DungeonReplay`, `DungeonLeave`), each checked on
the server (who, where, which teams, the level, the rate).

**Packs and zone guards in the open world** (`Config.World`, `docs/SMITHY.md` §2): a won pack pays one basic of its region (and sometimes
a second unit, a Core Fragment or a Monster Core by its level, `Config.World.Packs`), never a trophy or Boss Essence; a zone's guard
pays coins and catalysts by its kind (`Config.World.Reward`), no trophy. The Dungeon stays the better source of materials.

## Gear and the Smithy

Three slots on every slime (Weapon, Head, Charm; ids `hand`, `head`, `tail`), five tiers (wood, iron, core, bramble, and legend for
weapons only), pieces crafted from dungeon and world materials and coins at the Blacksmith: every recipe is two groups of basics (a
family's fixed pair) plus catalysts from Epic up, and an Iron-and-up piece can be **tempered** with dungeon trophies into a twin
that is one point better (`<id>-t`). A new player gets a starter kit at the tutorial's Smithy step. All numbers and the reasoning are
in `docs/SMITHY.md`, the numbers in `Config.Smithy`. Worn gear adds
flat points to a slime's stats in every fight (`Zombies.fighter`, so the dungeon and the zombie fights both) and never changes the
slime's own stats, level or price. Rules in `shared/Gear` (`bonus`, `canCraft`, `craft`, `equip`, `unequip`, `returnAll`; tests
`tests/spec/gear.luau`). A crafted piece waits in the bag (`farm.gear = { [gearId] = count }`); a worn one is on the slime
(`slime.gear = { hand?, head?, tail? }`); a slime that is sold or lost gives its gear back to the bag. Saved as schema 10.
Requests through the Village remote: `SmithyCraft { recipeId }` and `SmithyTemper { gearId }` (each refused with `FAR` unless the character
stands within `SmithyRangeStuds + SmithyRangeSlackStuds` of the Blacksmith's spot, horizontal distance; `env.atSmithy`),
`GearEquip { slimeId, gearId }`, `GearUnequip { slimeId, slot }`. The client reads the root's `Materials` and `GearBag`
attributes (JSON `{ id = count }`) and each slime's `Gear` attribute (JSON `{ hand?, head?, tail? }`).

Screens (`client/UiSmithy`, `client/UiGearSlots`): the Blacksmith's prompt (F, "Blacksmith") stands at `Config.Market.Smithy` with or
without the stall's model and opens the **Smithy** sheet: tabs Weapon / Head / Charm (the Weapon tab with a row of the six families), a
card per piece with its picture on the rarity colour, its name, the points it adds as tags ("+2 ATK"), the count in the bag ("x2"),
each material as picture and have/need (red when short), the coins and a Craft button that reads "Missing materials" or "Not enough
coins" when greyed, and on a piece of Iron and up a Temper row (the trophies it takes, a Temper button). After a craft or a temper the
forge scene plays at the anvil (`docs/SMITHY.md` §7). In the slime book, a slime's page has three slots under its card: tap one
to list the pieces of that slot in the bag (tap a piece to wear it) or "Take off"; the points all its gear adds show as green tags
under the slots, and the card's own numbers stay the slime's own.

## 15. The Inn's wanderers (2026-12-02/03, the owner: the Inn takes in wandering slimes, no more paid bed)

Each hour, from village level 7 (the Inn), 2 / 3 / 4 / 5 / 6 wandering slimes (by the Inn's era) sit at the bar terrace
before the Inn for 45 minutes, then the bar stays empty for 15. Their odds are breeding's own, their level 0.95-1.10 of
the village's best; the player invites one (F, own plot only) and pays its price in **Recruit Tokens**, a bag material
(the PvP shop, zone guards, chests, the wheel, check-in days 5 and 7, the weekly chest, the 60-minute gift). Rules in
`shared/Wanderers` (save `farm.inn`, schema 20), the server in `server/Inn`, the screen in `client/UiInn`, the numbers
in `Config.Inn`; each era's seats are `Config.Inn.Seats` (real sizes: stools 0.75 m at a 1.1 m counter, chairs at round tables; the
whole bar is built `Config.Inn.Scale` = 1.5 times that, the owner's size for the slimes).
Token numbers and their reasoning: `docs/ECONOMY.md`.
