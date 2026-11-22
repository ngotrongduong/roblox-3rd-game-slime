# Monster system V2: more monsters and the boss ladder (design, 2026-11-22)

The owner, 2026-11-22: "tôi muốn tăng số lượng quái vật cho lần nâng cấp tiếp theo, và local boss, mini boss, world
boss" and "lên kế hoạch chi tiết rồi kết nối với chatgpt để cùng nhau thiết kế hệ thống quái vật mới và các cấp quái vật
boss". Claude wrote draft 1, ChatGPT (thinking High, conversation "Design Monster Expansion" in the owner's account)
challenged it and proposed a roster; this file is the merged design, **locked 2026-11-22**. What was taken from whom is in
section 10. `docs/MONSTER-SLIMES.md` stays the look-and-art bible of every monster slime; this file adds the tiers, the 16 new
monsters and the Heart Raid.

## 1. What there is today (read 2026-11-22)

- **Dungeon** (`Config.Dungeon`, `docs/GAMEPLAY.md` §14): 4 maps, each with 7 monster slimes: 5 regulars (swarmer, raider,
  spitter, shaman, armoured), a mini-boss alone on wave 5, a boss alone on wave 10. 28 monsters.
- **Open world** (`Config.World.Zones`, `docs/WORLD.md` §3): packs on the roads; 10 `mini` zones whose guard is often a
  REGULAR made stronger (`power = 4`); 3 `boss` zones (Thrones) that open the Heart's gates; the `mega` Heart, where King
  Goo should live but the four region bosses stand in.
- **World Boss**: King Goo and Queen Nyx are designed (`docs/reference/02-battle.md` §12) and not built.

## 2. The ladder: five tiers, three of them bosses

The player must know the rank before reading the name. Never by colour alone: each tier has a SHAPE on its name plate,
health bar and map marker.

| Tier | Vietnamese | Where | Size | Name plate and bar | Intro | Coins x |
|---|---|---|---|---|---|---|
| Regular | quái thường | Dungeon waves, world packs | 3 (heavy 4) | grey, thin bar; name hidden on phones until tapped | none | 1 |
| Elite | tinh anh | Dungeon waves 3/7/9 from level 11; 1 world pack in 10 from pack level 20 | regular x 1.25 | amber, two spikes, double-edged bar, affix icon | 0.2 s cue | 2 |
| Mini Boss | mini boss | Dungeon wave 5; the 10 world `mini` zones | 7 | purple, diamond, bar in 2 sections | 0.6 s banner and sting | 5 |
| Local Boss | boss vùng | Dungeon wave 10; the 4 Thrones | 10 | crimson, three-point crown, bar in 3 sections | 1.1 s banner and sting | 10 |
| World Boss | boss thế giới | the Heart Raid, a server event | 22-26 | black and gold, floating crown, full-width bar marked at the phases | 2 s intro, own music | fixed raid package |

The "boss" of today becomes the **Local Boss** tier (Bramblehorn, Hollowheart, Calderos, Frostmaw); the "mini-boss" of
today the **Mini Boss** tier. No monster is renamed or removed.

## 3. Roster: 16 new monsters (28 -> 44 region monsters, + 2 world bosses = 46)

Per region: 2 new regulars, 1 new Mini Boss, 1 new Local Boss, so a region has 7 regulars, 2 Mini Bosses, 2 Local Bosses.
Three new regular roles exist across the game, but each region has its own two of them, so a mechanic learnt in one region
comes back harder in another:

| Role | Behaviour |
|---|---|
| `splitter` | at 25% HP a marked 1.2 s split, then 2 small copies with 25% of its max HP each; copies never split; enough damage during the wind-up kills it first |
| `bomber` | marks a target, rushes it and bursts in a 4-5 stud circle |
| `binder` | ranged; a marked circle under a target, slimes inside slowed 40% for 3 s; at most 2 puddles alive |

Every new design keeps the `MONSTER-SLIMES.md` rules: one continuous jelly body, no legs, menacing face, own silhouette,
region colours, buildable at the triangle budgets (regulars 3000, Mini Boss 6000, Local Boss 8000). A splitter's copies are
the same model scaled down.

### Meadow (greens, browns)

| Monster | Tier / role | Silhouette, colours | Specials (counter) |
|---|---|---|---|
| Bristlegoop | Regular / splitter | low olive glob, two swollen lobes, black thorn spikes; dark green, soil brown | Bristle Divide (focus fire in the wind-up) |
| Vineclot | Regular / binder | tall pear shape, tangled root collar, one drooping vine crest; mud green, dark brown | Sap Snare: slow circle under one target (spread the ranged line, Shield in front) |
| Mossgorge | Mini Boss | wide arched mouth under a heavy moss hump, two root hooks; forest green, ochre | Root Lash: front cone, 2 s slow (Shield in front); Pollen Volley: two marked backline circles (spread the ranged slots). At 50%: Root Lash 15% wider |
| Thornmaw | Local Boss | huge crouched jelly dome, three upright thorn horns, deep serrated mouth; bark brown, poison green | Briar Arc: wide front strike (Shield); Buried Seed: two rear blasts (spacing); Spine Ring: a ring with a safe middle (melee close or ranged far). 60%: calls a Vineclot, Briar Arc wider; 30%: calls a Bristlegoop, attack x 1.15 |

### Mushroom Grove (teal, violet)

| Monster | Tier / role | Silhouette, colours | Specials (counter) |
|---|---|---|---|
| Sporepop | Regular / bomber | inflated jelly ball, three swollen spore sacs, cracked skin; pale teal, bruised violet | Spore Burst: rushes the marked front target, bursts 5 studs (Shield in front, backline apart) |
| Mucogrip | Regular / binder | lean hunched jelly cone, curved fungal tendrils round its rim; deep violet, cyan | Mire Stitch: two small slow patches under two apart targets (ranged slots on both sides) |
| Duskglob | Mini Boss | tall bell of gelatin, dangling spore bulbs, one black central eye; purple-black, teal | Murk Ring: a donut on the ground (stand inside or outside); Gloom Flare: marked ranged burst (supports apart). At 50%: the ring 1 stud wider |
| Veilgullet | Local Boss | broad drooping fungal veil over a huge jagged mouth; midnight purple, toxic teal | Veil Spill: two 3 s damaging puddles (spread); Spore Lance: thin backline beam (offset ranged slots); Mold Drain: front hit that heals it (Shield). 60%: calls a Mucogrip; 30%: calls a Sporepop, attack x 1.15 |

### Ember Lava (basalt, orange)

| Monster | Tier / role | Silhouette, colours | Specials (counter) |
|---|---|---|---|
| Cindergob | Regular / bomber | compressed charcoal slime, cracked orange core, pointed back crest; black, magma orange | Cinder Rush: goes for the front slime holding the most threat, bursts 4 studs (a Shield holds threat) |
| Slagspawn | Regular / splitter | flat two-lobed black blob, a glowing seam down the middle; basalt grey, amber | Slag Fission (focus fire in the wind-up) |
| Emberclot | Mini Boss | upside-down molten teardrop, dark crust shell, molten jaw; black, red-orange | Heat Ring: a marked ring round itself (inner spot or far ranged); Spark Lob: two marked rear circles (spacing). At 50%: the ring 1 stud wider |
| Cruciblob | Local Boss | massive furnace-shaped jelly, lava-filled hollow crown, cracked black shoulders; basalt, gold-orange | Molten Fan: front flame cone (Shield); Vent Core: two delayed floor eruptions (split formation); Backflash: rear arc (melee in front, do not surround). 60%: calls a Cindergob; 30%: calls a Slagspawn, attack x 1.15. Eruptions vanish after the hit (no lasting fire) |

### Frozen Ice (white, ice blue, slate)

| Monster | Tier / role | Silhouette, colours | Specials (counter) |
|---|---|---|---|
| Sleetgrip | Regular / binder | wide jelly base tapering into a hook-shaped frozen crest; slate blue, frost white | Ice Slick: ranged slow circle (ranged slimes outside the front cluster) |
| Hailburst | Regular / bomber | heavy rounded ice jelly, three frozen wedges pointing out; white-blue, dark slate | Hail Crash: marks a far backline target, charges, bursts 5 studs (Shield at the back, backline apart) |
| Glazeglut | Mini Boss | tall frozen droplet, jagged lower jaw, two swept-back ice horns; see-through ice blue, navy | Frost Gasp: front cone, 30% slow 2 s (Shield); Ice Bite: marked heavy strike on the nearest (a sturdy tank). At 50%: Frost Gasp 1 stud longer |
| Glaciergut | Local Boss | huge broad jelly slab, two ice ridges, cracked chest core, oversized jaw; pale blue, dark slate | Hail Rails: three parallel marked lanes (staggered positions); Frozen Shell: a 15% HP shield (burst it); Sleet Crash: marks the support zone (healers and ranged apart). 60%: calls a Sleetgrip; 30%: calls a Hailburst, attack speed x 1.15 |

The four present Mini Bosses get the same 50% phase and the four present Local Bosses the same 60/30% phases (a timing or
stat change, no new model).

## 4. Elites: an affix on a regular (no new model)

HP x 2, attack x 1.2, size x 1.25, wave cost x 2, the affix icon on the plate and a light affix look from VfxLib (no
continuous particle aura: a tint and one small attachment). Three affixes at launch:

| Affix | Effect |
|---|---|
| Swift | moves x 1.2, attacks 20% faster |
| Warded | a shield of 20% max HP; comes back after 8 s without taking damage |
| Volatile | bursts on death, 4 studs, 70% of its attack |

Later affixes (only after these three are proved): Thorned, Vampiric.

## 5. Rules for every fight

- **Auto-battle fairness.** The player cannot steer slimes during a wind-up. Every special has a counter through what the
  player DOES choose: positions before the fight, class picks (a Shield against a bomber), the targeting rules, spacing, the
  avatar. The 1.2 s ground mark tells the danger; it is never the only way to survive it.
- **Telegraph shapes say the area**: circle, cone, line, ring, puddle. The same shared templates everywhere; region colours
  and art make each monster's own (project rule: every creature has its own effects design, never a recolour of another's).
- **The cap.** Never more than `MaxAlive` 8 living enemies in a private arena, counting split copies and summons. A split or a
  summon that would pass the cap does not happen (no delayed reinforcements). Copies and summons drop nothing.
- **Bosses never stack.** Wave 5 is one Mini Boss, wave 10 is one Local Boss. A Local Boss calls at most 1 add per phase and
  keeps at most 2 alive. Boss specials keep a shared gap of 3 s so two never land together.
- Hit-stop stays client-only (today's 0.18 on a burst, 0.12 on a pop); the server's clock never pauses.

## 6. Where each tier fights

### Dungeon

- Waves keep today's budget formula and costs. New roles cost 2 (splitter, bomber, binder); an elite costs twice its role.
  The wave generator fits both the budget and the cap; an elite that does not fit is not forced in.
- Unlocks by dungeon level: new regulars from 6; elites from 11 (1 on waves 3, 7, 9; 2 on waves 7 and 9 from 51); the second
  Mini Boss from 21 (wave 5 picks one of the two by the run's seed); Mini Boss phase from 31; the second Local Boss from 41;
  Local Boss phases from 61.
- Local Boss enrage at 120 s: attack x 1.2.

### Open world

- The 10 `mini` zones get real Mini Bosses instead of stronger regulars (3 Meadow, 3 Mushroom, 2 Ember, 2 Frozen; where a
  region has more zones than Mini Bosses, a daily seeded rotation picks).
- One Throne per region: the Meadow gets a new one, so four Thrones open the four sides of the Heart; each Throne's Local
  Boss rotates daily between the region's two. Rest after a win stays 300 s (mini) and 900 s (Throne).
- One roaming pack in 10 has an elite leader from pack level 20.

### Heart Raid (world bosses)

| Rule | Value |
|---|---|
| Schedule | every 30 minutes on the clock (UTC :00 King Goo, :30 Queen Nyx) |
| Call | 90 s before: a banner with a GO button for every eligible player on the server |
| Unlock | King Goo: a first win at all four Thrones. Queen Nyx: that, and one King Goo win. Per player, permanent |
| Squad | **Raid Vanguard**: 4 slimes picked from the player's team (8 players x 4 = 32 allied slimes at most) |
| Enemies | the boss + at most 2 court summons or 2 Mirror Echoes |
| Time | 240 s at most; frenzy at 150 s (attack x 1.2, cooldowns x 0.85, red edge, FRENZY label); wind-ups stay 1.2 s |
| Late entry | none once the fight starts; a disconnect keeps its record and has 60 s to come back |
| HP | Base x (1 + 0.6 x (players - 1)), fixed at the start (King 15,000, Queen 22,000 for one player); fit so 3-8 equipped players clear in 180-210 s |
| Fail | time out or every deployed slime down: 15% of the coins and 4 food to qualified players, nothing rare |

**King Goo, the Prismatic Tyrant** (the immovable ruler; royal blue, turquoise, gold, prism crystal, a big three-point
crown). Phases: I 100-70% Royal Slam (front cone) and Prism Ray (marked line); II 70-40% adds Crown Nova, Goo Tide and calls a
Royal Lancer; III 40-15% adds Crown Barrage and Prismatic Ward (an 8% HP shield for 6 s, gone at once when the Ring Keeper
dies) and calls a Ring Keeper; IV under 15% faster rotation, attack x 1.15, may call a Gemstone Golem in place of a fallen
court member. The court are summons made from existing monster rigs, not new bestiary entries.

**Queen Nyx, the Umbral Empress** (the mirror hunter; black-violet, indigo, silver, mirror shards, a tall forked crown).
Phases: I Umbral Rift and Rift Lash (marked teleport landings: both the spot she leaves and the spot she lands show); II one
Mirror Echo of a player's strongest deployed slime; III up to two Echoes, adds Night Spiral and Umbral Cage; IV teleports
every 8 s instead of 12. An Echo: the slime's class and shape (no copied wear), 60% of its HP, 50% of its damage, a simple
class skill (never an ultimate), lasts 18 s, drops nothing; a copied healer heals her at most 2% of her max HP a cast.

**Rewards** (per player, not split; first numbers, checked against the farm economy in the balance pass):

| | King Goo | Queen Nyx |
|---|---|---|
| Coins | 3,000 | 4,200 |
| Food | 20 | 25 |
| Shards | 3 `crown_shard` | 4 `umbral_shard` |
| `boss_essence` | 2 | 3 |
| Serum roll | 25% | 25% |
| First win ever | +5 shards | +6 shards |

Full rewards 3 times a UTC day across both bosses; after that 20% of the coins and food only.

**Contribution (anti-leech that does not punish supports).** Score = boss damage + avatar damage + 0.5 x damage to adds +
0.8 x real healing (missing HP only) + 0.6 x damage really blocked. Full reward at 3% of the raid's score and deployed at
least min(45 s, 35% of the fight); 1-3%: 25% of the coins and food; under 1%: nothing. An auto squad that stays deployed counts:
no button pressing is needed.

**Leaderboard.** Weekly, one per boss, fastest server-verified clear, in groups of 1-2, 3-5 and 6-8 players; a board in the
Market. Prizes are a title or name-plate frame only, never power.

**Later season.** Abyssglob, the Drowned Sovereign: the sea and flooded ruins, timed tide lanes across the arena (flat moving
water planes, no water physics), 19,000 base HP, four phases, two drowned minions at most, a new `tide_shard`.

**Later regions, models made ahead (2026-11-23, the last Tripo MegaJam credits).** Three more regions have their whole
roster as concept pictures (`art/concepts/monster_slimes/v2/<name>.png`) and Tripo models
(`art/models/monster_slimes/v2/tripo/<Name>.glb`); their rules, numbers and maps are not designed yet. Each has 4 regulars,
2 Mini Bosses, 2 Local Bosses, a World Boss and its court of 3 summons (Crystal Hollows: 1).

| Region | Regulars | Mini Bosses | Local Bosses | World Boss | Court |
|---|---|---|---|---|---|
| Drowned Reef | Barnaclump (tank), Inkspurt (ranged), Driftglow (caster), Coralcrag (bruiser) | Kelpgorge, Pearlmaw | Wreckhulk, Whirlgut | Abyssglob, the Drowned Sovereign | Drownling, Bubblewarden, Tidecaller |
| Storm Peaks | Gustling (skirmisher), Voltblot (ranged), Cragmote (tank), Hailnip (bomber) | Thunderhorn, Galeshroud | Spirebrute, Cyclongut | Tempestglob, the Storm Tyrant | Sparkguard, Rodbearer, Cloudherald |
| Crystal Hollows | Shardling (biter), Lanternmite (caster), Geodebulk (tank), Glintgrub (splitter) | Prismjaw, Minecrusher | Veinmaw, Lumenhusk | Prismglob, the Crystal Emperor | Gemwarden |

The Heart Raid court (Royal Lancer, Gemstone Golem, Ring Keeper) also got its own Tripo models from the owner's paintings.

## 7. Numbers for Config (first values; `tools/balance` fits them before release)

`Config.Dungeon` keeps its present `RoleFactor`, `RoleHp`, `PowerCurve`, `WaveGrowth`, budget and costs. New keys:

```lua
-- Config.Dungeon
RoleFactor = { ..., splitter = 0.55, bomber = 0.55, binder = 0.55 }, -- new roles (the rest as today)
Cost = { splitter = 2, bomber = 2, binder = 2 }, -- added to each new monster's own `cost`
Elite = { Hp = 2, Attack = 1.2, Size = 1.25, CostFactor = 2, Coins = 2,
	Swift = { move = 1.2, attackSpeed = 1.2 }, Warded = { shield = 0.2, back = 8 }, Volatile = { radius = 4, factor = 0.7 } },
Unlock = { NewRegulars = 6, Elites = 11, SecondMini = 21, MiniPhase = 31, SecondBoss = 41, TwoElites = 51, BossPhases = 61 },
EliteWaves = { 3, 7, 9 }, TwoEliteWaves = { 7, 9 },
Split = { at = 0.25, copies = 2, hp = 0.25 }, Binder = { slow = 0.4, seconds = 3, maxPuddles = 2 },
MiniPhaseAt = 0.5, BossPhasesAt = { 0.6, 0.3 }, BossPhaseAttack = 1.15,
BossEnrageSeconds = 120, BossEnrageAttack = 1.2, BossAddsPerPhase = 1, BossMaxAdds = 2, BossSkillGap = 3,
-- Config.World
ElitePackChance = 0.1, ElitePackFrom = 20, ThroneRotation = "daily", MiniRotation = "daily",
-- Config.Raid (new)
Raid = { Minutes = { 0, 30 }, CallSeconds = 90, MaxPlayers = 8, SlimesEach = 4, MaxSeconds = 240,
	FrenzyAt = 150, FrenzyAttack = 1.2, FrenzyCooldown = 0.85, HpPerPlayer = 0.6,
	Hp = { king = 15000, queen = 22000 }, Phases = { 0.7, 0.4, 0.15 }, MaxCourt = 2, MaxEchoes = 2,
	Echo = { seconds = 18, hp = 0.6, damage = 0.5, healCap = 0.02 }, Teleport = { 12, 8 },
	Score = { boss = 1, avatar = 1, adds = 0.5, heal = 0.8, blocked = 0.6, full = 0.03, partial = 0.01, minSeconds = 45, minShare = 0.35 },
	Reconnect = 60, FullClaimsPerDay = 3, AfterCap = 0.2, Partial = 0.25, Fail = { coins = 0.15, food = 4 },
	Rewards = { king = { coins = 3000, food = 20, shards = 3, essence = 2, first = 5 },
		queen = { coins = 4200, food = 25, shards = 4, essence = 3, first = 6 }, serum = 0.25 } },
```

## 8. Build order: four milestones (each proved before the next)

| # | Milestone | New models | What it brings | Done when |
|---|---|---|---|---|
| 1 | Ranks and first wave | 4 regulars (Bristlegoop, Sporepop, Cindergob, Sleetgrip) | the tier plates, bars, banners and markers; today's bosses shown as Mini and Local Bosses; elites Swift, Warded, Volatile; new regulars from level 6 | each map shows a new monster; a player tells the four tiers apart without help; the cap holds under splits; Lune tests and CHECK OK; Studio play test and phone view |
| 2 | Variety and Mini Bosses | 4 regulars + 4 Mini Bosses | the rest of the regulars; Mossgorge, Duskglob, Emberclot, Glazeglut; the 50% phase for all eight Mini Bosses; real Mini Bosses in the 10 world zones | every mini zone has a Mini Boss fight; splitter, bomber and binder each have a counter that works in a sim |
| 3 | Local Bosses and the Heart gates | 4 Local Bosses | Thornmaw, Veilgullet, Cruciblob, Glaciergut; 60/30% phases and the 120 s enrage for all eight; the Meadow Throne; four first wins open the four gates | two Local Bosses a region; Throne wins save; the four gates open |
| 4 | Heart Raid | King Goo, Queen Nyx (court from existing rigs) | the event clock, the GO call, Raid Vanguard pick, HP scaling, contribution, rewards, the weekly board | 8 players in one raid at 30 fps on a cheap phone; no double reward after a reconnect; first a 4-slime vs 10-slime prototype of King Goo decides the squad size |

**Milestone 1, server: done (2026-11-22).** Rules and server only, in `Config.Dungeon` (`Unlock`, `Elite`, `EliteWaves`,
`TwoEliteWaves`, `Split`, `Binder`, the four defs with `unlock = "NewRegulars"`), `shared/Dungeon.plan`, `shared/Combat`
(splitter, bomber, binder, the three affixes) and `server/Dungeon` (split copies, tier/affix/size on the spawn event and the
stand-in Part). A monster whose `Config.Dungeon.Looks[id]` has no `mesh` is never planned: the four are in no wave until
their model is uploaded and its mesh set. Open world (`world = true`), the Mini Boss 50% phase, Local Bosses and the Raid are
not touched. Tests: `tests/spec/monster_v2.luau`. Client plates, bars, banners and the four new models are still to do.

Every milestone, every monster: concept picture first (ChatGPT image generator, thinking High, the style lock of
`MONSTER-SLIMES.md`, magenta background, `tools/chatgpt/prepare_icons.py`), then the model (the owner's 3D route or
`meshy-multiview`), rig and clips (`src/shared/MonsterClips`), its own effects from the VFX library, then the balance sim:
Mini Boss clear rate 80-90% and Local Boss 65-75% for a team of the tier the level asks for.

## 9. Open questions the build answers (not the owner's)

- The Raid Vanguard size (4 or more slimes a player): decided by the milestone-4 prototype on a phone.
- Raid HP and reward numbers: fitted with `tools/balance` against the real squad damage and the farm's coin income.
- Rotation of the Throne bosses: daily by date seed, so every player on a server meets the same boss that day.

## 10. The ChatGPT round: what was kept and why

Taken from ChatGPT (better than draft 1):
- 16 new models, not 20: 2 regulars a region instead of 3, so each region mixes two of the three new roles (less repetition,
  less art and effect work: 16 models and 28 specials instead of 20 and 32).
- Never two bosses in one wave (draft 1 added a Mini Boss to wave 10 from level 61): difficulty comes from mechanics.
- The cap counts split copies and summons; a split that would pass it does not happen.
- Counters through positions and class picks, because the squad is not steered during a wind-up.
- Raid Vanguard (4 slimes a player): 8 full squads would be 80 allied units on one phone.
- Equal rewards for every real contributor, a score that counts healing and blocking, prestige-only leaderboard prizes
  (draft 1's "top three get more essence" punished Shields and healers).
- Three elite affixes at launch, HP x 2 (not 2.5), Local Boss enrage at 120 s (not 90), 1 add per phase (not 2), the raid
  every 30 minutes (not 45), the tier shapes (spikes, diamond, crown, floating crown), unlocks by dungeon level, a cheap
  first milestone that already shows new monsters.

Kept from the game (ChatGPT's own versions dropped):
- Today's costs (swarmer 1, raider/spitter/shaman 2, armoured 3), budget formula, `RoleFactor` per role and `PowerCurve`:
  they are fitted by `tools/balance/dungeon_sim.luau`; ChatGPT did not have them.
- Hit-stop 0.18 / 0.12 (the owner's feel, client only) instead of its 0.05.
- Its coin formula: the game pays by `Config.Economy.SellLevelStep` and the loot rows; tier multipliers apply on top.
- 28 present monsters (ChatGPT counted 30).
