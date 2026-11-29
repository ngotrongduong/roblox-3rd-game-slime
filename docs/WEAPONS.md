# Weapons, classes and skills

The owner (2026-11-12): slimes hold and swing real weapons, in many forms and rarities; the weapon gives the slime its
class, the class's skills and the class's own way of fighting (AI); a lower rarity has fewer skills; bows and staffs fight
from range; the tank gathers the monsters and taunts them onto itself, the healer heals, archers and mages dodge and keep
their distance while they move and attack, warriors close in; and a few support and counter classes so the whole is "as
balanced an ecosystem as possible". He asked for it to be argued out with ChatGPT until it is complete and balanced: three
rounds in the chat "Combat System Review" (§12 keeps what each side said and what was taken).

The starting point is his own web game: its six weapon families, their AI and his art at every tier
(`docs/reference/02-battle.md` §9, §14 and "Weapon moves"; `reference/goo-lineage-web/assets/equip-*.png`).

Every number here is a starting value for `Config.Classes` (a new block file, `src/shared/ConfigClasses.luau`); the
headless simulator (§10) settles them before they ship, and the owner tunes by playing.

## 1. Decisions

| Question | Decision |
|---|---|
| Classes | Six, one a weapon family: **Guardian** (Shield), **Warrior** (Sword), **Ranger** (Bow), **Mage** (Arcane Focus), **Healer** (Healing Staff), **Alchemist** (Alchemy Kit). A slime with no weapon stays a **Brawler** (today's role from its strongest stat, with today's four skills). |
| Rogue, Bard | Not at launch. Rogue comes only if the protected-backline test (§10) fails; Bard's job (team buff) is the Alchemist's Tonic. |
| Rarity and skills | Common: the full class AI + its signature skill. Uncommon: + a 2nd skill. Epic: + a 3rd skill. Mythic: + the ultimate. Legendary: + its trait (§3.7). The skill that IS the class's job is always the signature, so a Common weapon is simple, never broken. |
| Legendary (the owner, 2026-11-12) | A fifth rarity above Mythic, weapons only (Head and Charm stop at Mythic), from the owner's own 3D set: one weapon of each family (§4). |
| Rarity and power | A tier up is a stronger team, as a higher level is: at the same slime stats it wins nearly always. What is held is the edge at the same Arena power (the matching counts gear points): measured in §13, about 55-62% a tier up from Common, 75-85% for Mythic, 80-90% for Legendary, since the owner's weapon points sit in the stat the class uses. A well-built Common team still beats a badly built Mythic or Legendary one. (Was "Mythic over Common 60-65% at the same stats": the sim's fights between equal slimes are too even for any stat gap to give that.) |
| Getting weapons | Crafted on purpose at the Smithy from dungeon and camp drops (the tiers wood, iron, core, bramble, legend = Common, Uncommon, Epic, Mythic, Legendary). Never Robux, never a lottery, no mastery system on top. |
| Skills | On cooldowns in seconds. A skill takes the place of the next plain blow: more skills give more choices, not free extra hits. |
| Ultimate | No energy bar. First ready 12 s into a fight or wave, then every 24 s; two ultimates of one team start at least 1.5 s apart. Its build-up shows as a charge effect on the slime (art), never a bar. |
| Team settings | The formation comes from the weapons (rings, §6), with a front / middle / back choice per slime; one of three tactics: Balanced, Focus Fire, Protect Backline. |
| Dungeon | One team a run (the owner, 2026-11-10: `Config.Dungeon.RunTeams = 1`). Support skills touch their own team only. |
| Visuals | One weapon at the hand anchor on one side, the tail item on the other, both swapping with facing; the sword swings in a big arc, the staff rises on a cast; every weapon its own projectile and hit art. The owner (2026-11-12): the higher the rarity, the more and finer effects a weapon carries and the better it moves (§9); this lifts the original's "no glow in the world" for weapons, but the effects are crafted from art, never a plain glow or aura (what that veto was against). |

## 2. Shared rules (every class)

- **Time.** The fight keeps its fixed 0.1 s step (`Config.Zombies.FightStepSeconds`, one step for dungeon, camps and arena).
  A slime decides every 0.3 s and at once on an urgent event. Blows landing on the same step are all dealt before anyone
  falls. HP stays fractional. Cosmetic randomness uses its own stream, never the fight's. A beat keeps its fraction from
  step to step (a 0.25 s beat lands 0.2, 0.3, 0.2, ... apart, not always 0.3), and reach is checked along the whole move
  of a step (a monster at 32 studs/s crosses 3.2 a step).
- **Beat.** Today's beat, `Combat.cooldown(speed)` (1 / (1 + 0.04 x SPD) s, floor 0.25 s), times the class's ratio (§3).
- **Damage.** Physical as today: `ATK x factor x 0.3 x (1 - min(0.75, DEF / (DEF + 50)))`. Magic counts the target's DEF
  as 65% of it. Heals and barriers weigh what the healer's own blow would take off a slime as strong as itself: the same
  formula with its ATK as the DEF (`ATK x factor x 0.3 x (1 - min(0.75, ATK / (ATK + 50)))`), so heals keep pace with blows
  at every level (with no armour at all, a heal at level 60 was a third stronger than the blows it answered, at level 200
  twice; balance pass, 2026-11-12).
- **Speed.** It keeps the beat and the walk. Crit no longer grows with it: a flat 10% crit at x1.6 on plain damaging blows
  only (a big hit is fun to see; never a skill, never a heal). Dodge stays only against plain basic blows (never a skill, a
  monster's special, an area, a telegraphed blow or poison): 0.5% per SPD, cap 20%. (SPD 20 dodges 10% of plain blows,
  about 6% of all damage; the beat is then 1.73x as fast, while ATK 20 hits 20x as hard: speed stays useful, not best.)
- **Skills.** A skill's cooldown starts when it is cast. It is used only when it is worth it (a heal that would mostly be
  wasted, a Tonic with no one to buff, an area with no one in it: never).
- **Skill power** (the owner, 2026-11-13). An attack skill weighs its class's plain blow times the weapon's rarity:
  Common 1.1, Uncommon 1.2, Rare 1.3, Epic 1.4, Legendary 1.5 (`Config.Classes.SkillPower`), on every foe it strikes; its
  own effect (the dash, the armour it ignores or melts) comes on top. So a better weapon's skill still counts at later
  levels. Heals keep their own weights.
- **Targets** (the owner, 2026-11-13). A single-target skill strikes its target and nobody else. An area skill strikes
  every foe within its radius of the target, all at the same weight. Piercing Shot strikes every foe on its arrow's
  flight (§3.3). Every fight of the game is fought by places, the Dungeon, the camps and the Arena alike (one equipment
  system everywhere, the owner, 2026-11-13); only the tools' quick fights have none, and there a skill strikes its cap.
- **Effects.** Slows: the strongest only, at most 35% (a boss 15%). Damage taken lowered: at most 40% in all. Damage dealt
  raised: at most +25% in all. Armour melt, anti-heal, Tonic and barriers: the strongest of a kind only, never added up.
  Every fighter under an effect wears its look for as long as it lasts (the owner, 2026-11-13; `SKILL-VFX.md` §6).
- **Stuns.** Each target counts the stuns that land on it in the last 10 s: full, half, a quarter, then none. Bosses
  cannot be stunned; a mini-boss at most 0.3 s, then 6 s free. Slimes obey the same count (the bosses' all-slime stuns).
- **Taunt.** A taunted monster must target the Guardian; it is never pulled or moved, it walks there itself (that walk is
  the gathering), and a ranged one shoots from where it stands. At most 3 a taunt; a monster freed from a taunt cannot be
  taunted again for 2 s, so two Guardians cannot chain it.
- **Threat.** A monster that picks freely weighs its threat on each slime: damage x1 (a Guardian's x2), healing x0.6,
  6% decay a second, +25 for one near and reachable. Its own kind still decides (a raider hunts the weakest).
- **Keeping a target.** The current target gets +12 (of 100) and is kept at least 1 s, unless it falls, can no longer be
  reached, or something urgent happens.
- **Ranged movement.** A ranged slime shoots while it moves at 80% of its walk (monsters already walk twice as fast, so
  this is a small trade, not the brake); it stops backing away after 2.5 s for 0.6 s; a telegraphed blow overrides both.
  A melee monster's blow commits it for 0.3-0.5 s (wind-up and recovery) in which it cannot chase at full speed: that is
  the window a hop buys.
- **Order of what matters** (a score, not a fixed list): escape a deadly telegraph if escape is possible; save a team-mate
  about to fall; the class's own job (intercept, heal, protect, keep distance); a strong skill; a plain blow or a step.

## 3. The classes

Distances in studs: slimes are about 3 wide and keep 3.5 apart; melee reach is 6 (`Config.Dungeon.Move.MeleeStuds`),
a weapon's own in `Config.Classes.Kinds` (the ranged ones 1.5 times the first 16, 16, 15, 14: the owner, 2026-11-13;
a ranged monster keeps `RangedStuds`, 16). Monsters walk twice as fast as a slime of the same SPD, so a slime never
out-walks one: a ranged slime keeps its distance by its hop.

| Class | Weapon | Plain blow | Beat ratio | Reach | Stays at | Ring |
|---|---|---|---|---|---|---|
| Guardian | Shield | 0.8 physical | 1.1 | 6 | in melee, near the one it protects | front |
| Warrior | Sword | 1.05 physical | 1.0 | 6 | in melee | front or middle |
| Ranger | Bow | 1.05 physical | 1.0 | 24 | 11-14 | middle |
| Mage | Arcane Focus | 0.9 magic | 1.0 | 24 | 10-13 | middle |
| Healer | Healing Staff | a heal of 0.9 on the most hurt below 90%; else a 0.65 magic bolt | 1.15 | 22.5 | 9-12 | back |
| Alchemist | Alchemy Kit | 0.9 magic flask | 1.0 | 21 | 10-12 | back |
| Brawler | none | today's | 1.0 | 6 | in melee | front |

(The balance pass of 2026-11-12 set these: with the first numbers a slime with a weapon fought worse than one without,
since a Brawler's skill comes every 4-5 blows and a class's only every 8-10 s. §13.)

### 3.1 Guardian (Shield): gather, protect, last

Passive **Shield** (every tier): it always takes 20% less damage; its Taunt raises that to 35% while it lasts (the
strongest only, §2). Passive **Intercept** (every tier): once every 8 s, a direct blow at a protected team-mate within 9
studs is 70% taken by the Guardian instead. Areas are not intercepted.

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Taunt** | Up to 3 foes attacking within 18 must attack the Guardian for 4 s; it takes 35% less damage meanwhile. | 8 s |
| Uncommon | **Shield Bash** | 1.15 physical, stun 0.5 s. | 11 s |
| Epic | **Shield Wall** | Up to 2 team-mates within 16 take 15% less damage for 3.5 s. | 17 s |
| Mythic | **Bulwark** (ultimate) | The whole team takes 18% less damage for 4 s; new stuns on it last 25% less. | 12 s, then 24 s |

AI: keeps its target until it falls; then a foe going for a squishy team-mate (bow, focus, staff, kit), else the
nearest. Stays within 16 of the team-mate it protects (the original's leash). Taunts when 2+ foes hit team-mates or a
raider reaches a back-row slime; Bash on a foe hurting a team-mate; Wall before a big hit lands on two of them.

### 3.2 Warrior (Sword): close in, hit hard

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Dash Strike** | Rushes up to 18 at a foe 7-18 away along a free path, one physical blow at skill power. | 6 s |
| Uncommon | **Area Slash** | 1.2 on the target, 0.55 on up to 2 others within 7 (cap 3). | 8 s |
| Epic | **Breaker Strike** | 1.45 physical, ignores 20% of its DEF. | 12 s |
| Mythic | **Whirlwind** (ultimate) | 0.8 s wind-up, 1.6 on the target, 0.7 on up to 3 others within 9 (cap 4). | 12 s, then 24 s |

AI: walks into reach of the most dangerous foe it can reach; dashes at a valuable foe 7-18 away (a spitter, a shaman);
Area Slash when 3 are near (2 if the second hit is worth it); Breaker on a high-DEF foe; never dashes through a
telegraphed area.

### 3.3 Ranger (Bow): steady damage from range, pierce armour

Passive **Hop**: when a foe would reach it within 0.3 s, it hops up to 7 toward a safer free spot (a 0.2-0.3 s move);
every 6 s; no invulnerability, and its beat runs on (the hop resets nothing).

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Piercing Shot** | The arrow flies through: every foe on its flight, 36 studs long and 2.5 either side, takes a physical blow at skill power that ignores 25% of its DEF (the owner, 2026-11-13). | 6 s |
| Uncommon | **Arrow Volley** | 0.85 on the target, 0.6 on up to 4 others within 9 of it (cap 5). | 12 s |
| Epic | **Snare Arrow** | 0.9 physical and a 25% slow for 2.5 s (a boss 15% for 1.5 s). | 13 s |
| Mythic | **Arrow Rain** (ultimate) | 1.2 s warning on the ground, then 1.3 on the target, 0.7 on up to 4 others within 9 (cap 5). | 12 s, then 24 s |

AI: a foe within its danger range first (the original), else the most valuable one it can hit; Piercing Shot on a
high-DEF foe or two lined up; Volley on a group; Snare a melee foe chasing it, then hop.

### 3.4 Mage (Arcane Focus): areas and magic

Passive **Hop**, as the Ranger's but every 9 s (the owner: archers and mages both dodge and keep their distance).

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Arcane Barrage** | Magic at skill power on the target and every foe within 7 of it (no places: cap 3). | 6 s |
| Uncommon | **Frost Burst** | Within 8 of a foe: 0.9 on it, 0.45 on up to 3 others (cap 4), all slowed 25% for 2.5 s. | 13 s |
| Epic | **Arcane Lance** | 1.55 magic on one foe; 35% more against a barrier. | 12 s |
| Mythic | **Meteor** (ultimate) | 1.5 s warning on the ground, then 1.65 on the target, 0.85 on up to 3 others within 9 (cap 4). | 12 s, then 24 s |

AI: the group where its area does the most good (not simply the biggest); Frost Burst on a group coming for the back
row; Lance on a shielded or high-DEF foe; never a Meteor where the foes are about to leave.

### 3.5 Healer (Healing Staff): keep them standing

Its plain action IS healing (the owner: the healer focuses on healing): while a team-mate is below 90%, every beat heals
the one with the least predicted health; only with everyone well does it throw a weak bolt. No passive regeneration.

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Mend** | A heal of 4.0 on a team-mate whose predicted health falls below 60%, within 22.5. | 8 s |
| Uncommon | **Healing Ring** | 0.7 on each of up to 4 hurt team-mates within 11 of one of them. | 16 s |
| Epic | **Ward** | A barrier of 2.5 on a team-mate within 15, at most 20% of its max HP, for 5 s. | 14 s |
| Mythic | **Sanctuary** (ultimate) | 1.1 on each of up to 4 team-mates; new stuns on them last 25% less for 3 s. | 12 s, then 24 s |

Aim: one Healer gives back about 30% of what an equal team deals. Worked through at ATK 1, DEF 1, SPD 1: four Warriors
deal about 1.22 HP/s; the Healer's plain heals give 0.27 HP/s and Mend (1.2 HP every 8 s, in place of a 0.3 plain heal)
0.11 more: 0.38 HP/s, 31%. The higher tiers may lift it to 35-40% at their best; §10 measures the real share. AI: stays
in the back ring near the team; heals by predicted health (blows on their way count), not by the current bar; Ring when
2+ would gain; Ward before a telegraphed hit or on a back-row slime under attack. No cleanse at launch (a weakness on
purpose). Healer and Alchemist have no hop: they fall back toward the Guardian.

### 3.6 Alchemist (Alchemy Kit): break armour, stop heals, lift the team

Its flasks are thrown in an arc, so it can hit a foe behind the front row (an area is never intercepted). One clear
effect a skill.

| Tier | Skill | What it does | Cooldown |
|---|---|---|---|
| Common | **Acid Rain** | Magic at skill power on a foe and every foe within 8 of it (no places: cap 3); their armour melts 20% for 4 s. | 8 s |
| Uncommon | **Squad Tonic** | Its team deals 20% more damage for 4 s. | 18 s |
| Epic | **Cursed Flask** | One foe: heals on it are 35% weaker for 5 s (no damage). | 12 s |
| Mythic | **Catalyst Cloud** (ultimate) | Within 10 of a foe: 1.15 on it, 0.55 on up to 3 others (cap 4); armour melts 25% for 4 s. | 12 s, then 24 s |

AI: stays back, 10-12 from the foes; Acid Rain on the armoured and on tight groups; Cursed Flask on a shaman or the one
being healed; Tonic when two or more team-mates will hit during it. Watch: it must not become a member of every winning
team (§10).

### 3.7 Legendary traits (the owner's fifth rarity, 2026-11-12)

A Legendary weapon has the Mythic kit and one trait: a passive, one clear effect, that makes the class's job grander
rather than adding a fifth button. Built with the ultimates (step 5); until then a Legendary weapon fights with its
Common skill and its stats.

| Class | Trait | What it does |
|---|---|---|
| Guardian | **Last Stand** | Once a fight, a blow that would make it fall leaves it at 1 HP, and it taunts at once if a foe is in range. |
| Warrior | **Momentum** | A foe it finishes makes its Dash Strike ready again. |
| Ranger | **Hawkeye** | Every 4th plain arrow also strikes one foe lined up behind (0.55). |
| Mage | **Echo** | Arcane Barrage strikes again 0.6 s later at half its weight. |
| Healer | **Overflow** | What a plain heal would waste becomes a barrier on the same slime, up to 10% of its max HP, for 4 s. |
| Alchemist | **Lingering Brew** | Its armour melts last 2 s longer. |

### 3.8 Every weapon its own skills (the owner, 2026-11-27)

The owner: "mỗi một item sẽ có một bộ skill riêng, item có rarity cao hơn thì có nhiều skills hơn". Until now every weapon
of a family showed the same four class skills, unlocked by rarity. Then (same day): "skills cũng không cần phải hoàn toàn
khác nhau, chúng có thể chung basic skills nhưng những cấp sau thì sẽ có những skill hoành tráng và đẹp hơn". So every
weapon of a family shares its basic skill (slot 1: Dash Strike, Taunt, Piercing Shot, Arcane Barrage, Mend, Acid Rain,
drawn grander as the tier rises), and every skill above it is the weapon's OWN, shared with no other weapon, grander and
finer the rarer it is: Common 1, Uncommon 2, Epic 3, Mythic 4 (the 4th its ultimate), Legendary 4 and its trait (§3.7).
A tempered "+" twin has its plain weapon's skills.

How: each skill is a row of `Config.Classes.Skills` with its own key, name, numbers, text (`line`) and look, and a
`does` naming one of the 24 behaviours of §3.1-3.6 (how the fight uses it: when it is worth it, whom it strikes); a row
with no `does` is its own behaviour (the six Common skills keep their keys, so tier-one fights do not change). Each
weapon lists its skills in `Config.Smithy.Gear[id].skills`. The slots keep their roles (slot 1 is the class's job, the
last of a Mythic or Legendary its ultimate), so the class brains and the measured balance hold; what makes a skill its
weapon's own is its name, its look and its twist, a weapon's theme carried by every skill it has: an added stun, slow
or armour melt, a wider area, more targets, a stronger effect. Numbers start from the behaviour's row with the twist on
top; the owner tunes by playing.

| Weapon | Shared basic, then its own skills (behaviour: twist) |
|---|---|
| Wooden Sword | Dash Strike |
| Iron Sword (steel) | Dash Strike; Iron Breaker (breaker) |
| Runeblade (runes slow) | Dash Strike; Rune Cleave (area slash: slows 20% 2 s); Rune Sever (breaker: ignores 25%) |
| Dawnbreaker (light stuns) | Dash Strike; Daylight Arc (area slash: up to 4); Daybreak (breaker: stuns 0.5 s); Dawn Tempest (whirlwind) |
| Sunfire Blade (fire melts) | Dash Strike; Flare Sweep (area slash: melts 20% 4 s); Sunsplitter (breaker: ignores 30%); Solar Storm (whirlwind: melts 25% 4 s) |
| Wooden Shield | Taunt |
| Iron Shield | Taunt; Iron Bash (bash) |
| Warden Shield (frost) | Taunt; Frost Bash (bash: slows 20% 2 s); Warden Wall (wall) |
| Aegis of Goo (sticky) | Taunt; Sticky Slam (bash: slows 25% 2 s); Goo Wall (wall: 3 allies); Goo Fortress (bulwark) |
| Royal Bastion (royal) | Taunt; Crown Bash (bash: stuns 0.6 s); Royal Guard (wall: 18% less); Bastion of Kings (bulwark: 20% less) |
| Wooden Bow | Piercing Shot |
| Iron Bow | Piercing Shot; Iron Volley (volley) |
| Windwhisper Bow (wind) | Piercing Shot; Whirling Volley (volley: radius 10); Whisper Snare (snare) |
| Starfall Bow (stars stun) | Piercing Shot; Shooting Stars (volley); Star Pin (snare: stuns 0.3 s); Starfall (arrow rain) |
| Moonsong Bow (moon) | Piercing Shot; Lunar Volley (volley); Moon Snare (snare: slows 30%); Moonfall (arrow rain: radius 10) |
| Arcane Focus | Arcane Barrage |
| Iron-bound Focus | Arcane Barrage; Chill Burst (frost burst) |
| Prism Focus (light) | Arcane Barrage; Prism Frost (frost burst); Prism Lance (lance) |
| Mythic Focus (void) | Arcane Barrage; Void Frost (frost burst: slows 30%); Void Lance (lance: ignores 20%); Comet (meteor) |
| Astral Scepter (stars) | Arcane Barrage; Astral Frost (frost burst); Astral Lance (lance: stuns 0.3 s); Astral Meteor (meteor: radius 10) |
| Healing Staff | Mend |
| Iron-shod Staff | Mend; Healing Circle (ring) |
| Enchanted Staff (moon) | Mend; Moonlit Ring (ring: 5 allies); Enchanted Ward (ward) |
| Lifebloom Staff (flowers) | Mend; Petal Ring (ring); Petal Ward (ward); Lifebloom Sanctuary (sanctuary) |
| Everbloom Staff (tree) | Mend; Spring Ring (ring); Bark Ward (ward: up to 25%); Everbloom Grove (sanctuary: 5 allies) |
| Alchemy Kit | Acid Rain |
| Iron Kit | Acid Rain; Iron Tonic (tonic) |
| Alchemist's Satchel | Acid Rain; Fizz Tonic (tonic); Hex Flask (curse) |
| Philosopher's Kit (gold) | Acid Rain; Philosopher's Draught (tonic); Gilded Curse (curse: 40%); Transmutation (catalyst cloud) |
| Grand Elixir Pack | Acid Rain; Grand Tonic (tonic: 22%); Grand Hex (curse); Grand Catalyst (catalyst cloud: radius 11) |

The traits keep naming the shared basic skills (Momentum's Dash Strike, Echo's Arcane Barrage, ...).

Looks: step 1 draws a new skill with its behaviour's look; step 2 gives each its own from the VFX library (its theme:
runes, light, fire, frost, goo, gold, wind, stars, moon, void, flowers), higher rarity the grander.

## 4. Weapons

Six families x five tiers = 30 weapons in the Weapon slot (saved as `hand`, as today). The class is the family of the
weapon worn; nothing else is saved for it. Today's swords keep their ids and become the Warrior's. Names are the owner's
own from the original where it had one. Stats are flat points, as all gear today (`docs/SMITHY.md` §3), each family
leaning on its own stat as in the original.

| Family | Common (wood) | Uncommon (iron) | Epic (core) | Mythic (bramble) | Legendary (legend) |
|---|---|---|---|---|---|
| Sword | Wooden Sword `sword-wood` ATK 1 | Iron Sword `sword-iron` ATK 2 | Runeblade `sword-core` ATK 4 SPD 1 | Dawnbreaker `sword-bramble` ATK 5 SPD 1 HP 20 | Sunfire Blade `sword-legend` ATK 7 SPD 2 HP 30 |
| Shield | Wooden Shield `shield-wood` DEF 1 | Iron Shield `shield-iron` DEF 2 HP 10 | Warden Shield `shield-core` DEF 4 HP 20 | Aegis of Goo `shield-bramble` DEF 5 HP 40 | Royal Bastion `shield-legend` DEF 7 HP 50 |
| Bow | Wooden Bow `bow-wood` ATK 1 | Iron Bow `bow-iron` ATK 2 SPD 1 | Windwhisper Bow `bow-core` ATK 3 SPD 2 | Starfall Bow `bow-bramble` ATK 5 SPD 2 HP 20 | Moonsong Bow `bow-legend` ATK 6 SPD 3 HP 30 |
| Arcane Focus | Arcane Focus `focus-wood` ATK 1 | Iron-bound Focus `focus-iron` ATK 2 SPD 1 | Prism Focus `focus-core` ATK 3 SPD 2 | Mythic Focus `focus-bramble` ATK 5 SPD 2 HP 20 | Astral Scepter `focus-legend` ATK 6 SPD 3 HP 30 |
| Healing Staff | Healing Staff `staff-wood` HP 10 | Iron-shod Staff `staff-iron` DEF 1 HP 20 | Enchanted Staff `staff-core` ATK 1 DEF 1 HP 40 | Lifebloom Staff `staff-bramble` ATK 2 DEF 1 HP 50 | Everbloom Staff `staff-legend` ATK 3 DEF 2 HP 70 |
| Alchemy Kit | Alchemy Kit `kit-wood` SPD 1 | Iron Kit `kit-iron` SPD 2 HP 10 | Alchemist's Satchel `kit-core` ATK 1 SPD 3 | Philosopher's Kit `kit-bramble` ATK 2 SPD 4 HP 20 | Grand Elixir Pack `kit-legend` ATK 3 SPD 6 HP 30 |

The Legendary names are ours, from the look of the owner's set; each is about 12 level points (Mythic 8-9). Its pictures
are renders of his models with a dark line like the painted ones (`tools/blender/weapon_icons.ps1`), not drawings.

Recipes (rewritten 2026-11-15, the full tables in `docs/SMITHY.md` §4, numbers in `Config.Smithy.Pairs` and `Cost`): one recipe a
tier for every family, built from two groups of basics, the family's fixed pair, in a larger and a smaller share (`a` and `b`): sword
Iron Ore + Hardwood, shield Iron Ore + Frost Crystal, bow Hardwood + Mushroom Silk, focus Frost Crystal + Mushroom Silk, staff
Hardwood + Frost Crystal, kit Mushroom Silk + Iron Ore. By tier: wood 3 + 2; iron 6 + 4 and 500 coins; core 12 + 8, 2 Core Fragment
and 3000 coins; bramble 20 + 12, 3 Monster Core and 12000 coins; legend 30 + 20, 5 Monster Core, 2 Boss Essence and 30000 coins.
No recipe asks for a trophy: the trophies temper (a plain piece of Iron and up becomes a twin one point better in its main stat,
named with " +", `Config.Smithy.Temper`; a tempered piece of a tier stays below the plain piece of the next). Head and Charm cost
half of every amount, rounded up (`Config.Smithy.Half`), stay small stats with no skills and no Legendary; they can be tempered
too. A tempered weapon has the plain weapon's class, skills and model.

Watch: flat points weigh far more at low levels (a Dawnbreaker's +5 ATK on a slime of ATK 1). The simulator measures
Mythic against Common at levels 4, 10, 20 and late; if the gap is far past 65% at low levels, the stat points shrink, the
skill ladder stays.

## 4b. Extra sets, Common to Epic (the owner, 2026-11-30)

"phát triển thêm vài bộ vũ khí từ common - epic với recipe khác nhau để người chơi có nhiều lựa chọn hơn". Three more
lines, each a family's other choice: same class and basic skill as its family, its own recipe, its own stat leaning and
its own skills (§3.8). They stop at Epic. The models are from the owner's low-poly library, cut by
`tools/blender/weapon_sets.ps1` (orient, weld, decimate to 1600 tris, 2800 for the two detailed ones), and each wears
its own picture (`Config.Weapons.Models[id].texture`). The icons are renders of the models, made the same way.

| Line (family) | Recipe pair | Common (wood) | Uncommon (iron) | Epic (core) |
|---|---|---|---|---|
| Axe (Sword: tanky fighter) | Hardwood + Iron Ore | Stone Axe `axe-wood` HP 10 | Iron Battle Axe `axe-iron` ATK 1 HP 10 | Frostbite Axe `axe-core` ATK 3 HP 20 |
| Ember (Bow: all-in damage) | Mushroom Silk + Hardwood | Recurve Bow `ember-wood` SPD 1 | Antler Bow `ember-iron` ATK 3 | Ember Bow `ember-core` ATK 5 |
| Crystal (Staff: guard over heal) | Frost Crystal + Iron Ore | Quartz Staff `crystal-wood` DEF 1 | Sapphire Staff `crystal-iron` DEF 2 HP 10 | Rose Crystal Staff `crystal-core` DEF 3 SPD 1 HP 20 |

Each piece is worth the same level points as its family's piece of that tier. The recipes swap the shares of the
family's pair (axe, ember) or use another pair (crystal), so a player short of one basic still has a weapon to make.
Coins and the extra materials per tier are the same as §4. Their own skills (`Config.Classes`, looks in
`Config.Zombies.View.Skill.Looks`): splitting_chop, frost_cleave, glacier_split; hunters_volley, blaze_volley, cinder_pin;
quartz_ward, rose_ring, crystal_stasis. The 6 new effects came from the VFX library (explosive_bolt,
cghow_fireball_ribbons, phoenix_flare, storm_ascend, cghow_heart_attack, time_stop). Check: `tests/spec/weapon_sets.luau`.

## 5. How the classes meet the monsters

| Class | Swarmer | Raider | Spitter | Shaman | Armoured | Mini-boss | Boss |
|---|---|---|---|---|---|---|---|
| Guardian | taunts several | peels it off the back row | draws its shots (it does not walk in) | cannot stop its heals | holds it | takes the specials | taunts its plain blows; Bulwark for the specials |
| Warrior | Area Slash | meets it if in reach | dashes to it | chases it down | Breaker Strike | steady damage | hits between telegraphs, dashes back in |
| Ranger | Volley | Snare, then hop | ranged duel | focused fire if in range | Piercing Shot | pierce | keeps away from the marked ground |
| Mage | Barrage, Frost Burst | slows it | magic duel | area pressure | magic counts DEF at 65% | magic and slow | slow capped at 15% |
| Healer | mends chip damage | Ward on its prey | heals ranged damage | a healing race | keeps the front up | heals the specials | Ward and Ring around the specials |
| Alchemist | Acid Rain | weakens it | lobs over the front | Cursed Flask | armour melt | melt and Tonic | melt and Tonic |

No monster may need a given class: a counter makes it easier, never possible at all.

### 5b. Where each class stands (class brains, step 1, the owner 2026-11-26)

Before, every slime walked straight to its own target and stood still in reach; the rows only set where it started.
Now a classed slime moves by its class first (`Combat` `stand`, numbers in `Config.Classes.Stand`), in every fight
(Dungeon, camps, Arena), both sides alike when both are slimes:

- **Guardian**: with squishy team-mates (Ranger, Mage, Healer, Alchemist) it stands on their side of its target, between
  the two, instead of the nearest side. It never falls back: it holds the line.
- **Ranger and Mage**: at their reach, on the line from their target through their shield (the nearest Guardian, else
  the nearest front-row Warrior or Brawler). Their hop leans toward the shield, so the chaser runs into the Guardian. A
  Ranger steps back a little at a time from a melee foe after it within 11 studs, as long as its target stays in reach.
- **Healer and Alchemist**: 6 studs behind their shield on that line (never past their reach), not walking at the
  foes. A melee foe after one of them within 9 studs: it runs to the far side of its shield (the Guardian's Intercept
  reaches 9 studs).
- **Falling back**: a classed slime other than a Guardian or Healer under 30% health, with a living Healer, goes to
  stand 4 studs from the Healer on its far side from the foes, and comes back once healed past 55%. It strikes whatever
  comes into its reach meanwhile. With no Healer it fights on.

Measured (`lune run tools/balance/class_sim.luau 20 dungeon`, level 20, best dungeon level reached in half the runs):
GWRH wood 22 -> 24, GMMH 22 -> 24, GGHA 20 -> 22, WRMA 16 -> 17, RRRR 17 -> 18, GWRH bramble 36 -> 40; teams of one
class without a Guardian unchanged. Healing done a run +40% (the Healer stays alive and in reach). Monsters unchanged.
Next: step 2 (whom to strike by score) and step 3 (the team acting together, keeping off marked ground).

### 5c. Whom each class strikes (class brains, step 2, the owner 2026-11-26)

Before, a classed slime picked a foe by a weighted roll (a Guardian's `Pull` drawing more) and kept it until it fell.
Now, in positional fights, it scores every foe and goes for the best (`Combat` `aimScore`, `bestFoe`; weights in
`Config.Classes.Aim`): 1, less 0.05 for each stud past its reach, plus by class:

| Class | What raises a foe's score |
|---|---|
| Guardian | after a squishy team-mate (3), health gone (0.3) |
| Warrior | health gone (1.5), heals its side (1), after a squishy team-mate (1), strikes from afar (0.5); less 0.15 a stud past 14 from its team's middle |
| Ranger | after a squishy team-mate (1.5), health gone, heals, strikes from afar, after the Ranger itself (1 each) |
| Mage | each other foe within 8 studs (0.6), after a squishy team-mate or itself (1), health gone (0.5) |
| Healer | after the Healer itself (1), after a squishy team-mate and health gone (0.5) |
| Alchemist | armour (1 x DEF/(DEF+20)), heals, after itself (1), each foe within 8 (0.4), health gone and after a squishy team-mate (0.5) |

It looks again every second (not during a wind-up) and changes only for a foe that scores 25% more (of its present
score, at least 0.25), so it does not hop between foes. Taunts, Protect Backline's peel, a Guardian's peel of a foe
after a squishy team-mate and Focus Fire's leader still come first. A Warrior has no "after itself" weight: it hunts;
falling back (§5b) keeps it alive. The non-positional quick fights (tools, tests, `ArenaFight.simulate`) keep the roll.

Measured as §5b, step 1 -> step 2: WWWW 15 -> 16, GGGG 12 -> 13, MMMM 16 -> 17, HHHH 0 -> 9, AAAA 5 -> 7, GMMH 24 -> 25,
GGHA 22 -> 23, RRRR 18, WRMA 17 unchanged, GWRH wood 24 -> 23, GWRH bramble 40 -> 37 (the Warrior's share of the damage
37% -> 34%). Tried and dropped: a walk cost of 0.1 a stud (HHHH 0, AAAA 3), a Warrior weight for foes after itself
(it let go of its target), heavier Warrior weights for healers and ranged foes (WRMA 16).

### 5d. The team together (class brains, step 3, the owner 2026-11-26)

- **Off marked ground.** When a foe announces a special with a `windup` (a boss's or a mini-boss's: an "all" round
  itself, a splash or a bomb round its target), every classed slime inside it but the target and the Guardians steps
  `Config.Classes.Stand.DodgeMargin` (1.5) studs past its edge, if its walk gets it there before the blow lands, and
  waits there until it has (`Combat` `markedOf`, the first move of `stand`). A blow it cannot get out of in time is not
  run from; the target is struck wherever it goes; a Guardian holds its line. A slime winding up its own blow stands
  still as before. A binder's puddle only slows, so it is not run from. Not too sharp (the owner, 2026-11-26: the
  slimes dodged too well): a slime sees a mark only `DodgeReact` (0.5) s after it is laid, and an area special's part
  at all `DodgeChance` (0.7) of the time, rolled once a slime a part.
- **Help for a team-mate** (`Config.Classes.Aim`): a foe after a team-mate under half health (`HurtBelow`) or after a
  team-mate that 2 foes or more are on (`MobCount`) scores more: Guardian hurt 1 and mobbed 1.5, Warrior mobbed 0.5,
  Ranger hurt 1, Mage and Alchemist hurt 0.5. A fighter's own trouble counts as `me`, not here.

Measured as §5b, step 2 -> step 3: RRRR 18 -> 20, GWRH bramble 37 -> 40, GGGG 13 -> 11 (Guardians alone gain nothing
from dodging and now split to help each other); GWRH wood 23, GMMH 25, GGHA 23, WRMA 17, WWWW 16, MMMM 17, HHHH 9,
AAAA 7 unchanged.

### 5e. Bosses' area specials in three phases (boss skills, step 1, the owner 2026-11-26)

The owner's plan (every boss skill has a charge, a release and an impact on the slimes; approved 2026-11-26 as written in
Vietnamese in `docs/BOSS-SKILLS-PLAN.md`, each boss's skill set there) starts with this engine. A special of kind `area` (`Config.Dungeon.Skills`, its fields in
the comment there; `Combat` `zoneOf`, `letGo`, `strikeStep`):

- **Charge** (`windup` s): as it is announced, its ground is fixed (`Combat.Zone`, sent on the "aim" event): a circle,
  a ring (safe inside `inner`), a cone or a line from the caster toward the foe it points at, or a spot under each of
  `count` foes. It does not follow anyone, so even its target can step off.
- **Release**: a "release" event with the ground and `seconds` of flight (`travel`).
- **Impact**: after the flight (a spot `stagger` after the one before), every foe standing on that ground then is
  struck at `factor` (with `stun`, `slow`). A ground nobody stands on strikes nobody.
- **Picked by the fight**: a monster whose specials carry a `cooldown` (`Unit.picks`) takes the first of its list that
  is ready, `Config.Dungeon.BossSkillGap` (3 s) after its last began, and whose ground fixed now would catch `least`
  (1) foes; otherwise a plain blow. The others still take their specials in turn.
- **Off the ground**: `markedOf` reads every shape, charging or on its way; a classed slime (not a Guardian) walks the
  nearest way off (out of a circle, out of or into a ring, sideways off a cone or a line), and one just beside the edge
  now waits there to the end instead of walking back in when the time left is short (this also holds for the old
  circles).

A charge, a throw and a toss (step 3): an area special's `rush` moves the caster that many studs along its line in the
flight, `tip` is the factor on the foe struck farthest along, `throw` throws each foe struck that many studs off the
ground; a `single` special's `toss` throws its target over the caster to land that many studs behind it. Each is a
"move" event with its `arc` (`Config.Dungeon.Throw`); the client flies it in that arc in exactly its seconds, and a
walk the server sends meanwhile waits till it lands.

**The Bramblehorn** (the pilot, step 3, `Config.Dungeon.Skills`): Thorn Charge (a lane through its target, it rushes
down it, the end one hardest, all struck thrown aside), Bramble Burst (a circle round itself when two crowd it, a short
stun) and Horn Toss (its target tossed over its back). The other bosses get their sets region by region (step 4).

**The Sunny Meadow (step 4).** Rotbloom: Pollen Shockwave (a circle round itself, `Config.Combat.Skills.bloomshell`)
and Root Snare (a spot under the farthest slime). Two new ones from the owner's designs: the Mossgorge (Mini Boss) with
Root Lash (a cone, knocked back and slowed) and Pollen Volley (two pods lobbed onto the farthest), and the Thornmaw (boss)
with Briar Arc (a wide cone, knocked back), Spine Ring (a ring round itself, close in or far off safe, when two stand on
it) and Buried Seed (two seeds onto the farthest that burst 0.8 s later). A map's two mini-bosses and two bosses take
turns by dungeon level, odd levels the first (`Dungeon.plan`, only those whose look has a mesh). Their areas are wide
(the owner, 2026-11-26: "tăng diện tích cho những đòn AOE", so the slimes at the edge are caught): Pollen Shockwave 15,
Bramble Burst 14, Spine Ring 4 to 16, cones 90° x 15 and 130° x 16, Thorn Charge 24 x 9, spots 5.5 to 6. Their attack
is x12.5 a mini-boss, x3.8 a boss (`RoleAttack`): a mini-boss beaten about 90%, a boss about 53%. Measure: `lune run
tools/balance/class_sim.luau 40 bosses [level] [map]`.

**The Mushroom Grove (step 4).** Sporegorge: Spore Burst (a circle round itself, `Config.Combat.Skills.sporeburst`) and
Gorge Bite (its target bitten and spat 10 studs behind it). Hollowheart: Den Slam (a circle on the ground its target
stood on, thrown out, `bearslam`), Root Grasp (spots under the three nearest, slowed 50% 3 s) and Heart Pulse (a circle
round itself, thrown back and stunned, when two stand in it). New: the Duskglob (Mini Boss) with Murk Ring (a ring
round itself, slowed) and Gloom Flare (a spot under the farthest), and the Veilgullet (boss) with Spore Lance (a thin
line to the farthest), Veil Spill (two spots under the farthest that stay as pools 3 s, biting `pool` every `tick`:
`fight.pools`, and the slimes walk out of a pool they noticed) and Mold Drain (its target struck, half the health taken
back into itself: `drain`). A boss's `strength` multiplies its attack (Sporegorge 1.1, Duskglob 1.2, Veilgullet 1.2):
mini-bosses beaten about 84-93%, bosses about 50-55%.

**Ember Lava and Frozen Ice (step 4).** Magmaw: Magma Stomp (a circle round itself, thrown, `lavastomp`) and Molten
Chomp (two bites). Calderos: Eruption (a spot under each of up to five slimes, stunned, `eruption`), Mane Lash (a short
wide cone, thrown) and Meteor Rain (three spots under the nearest, 0.3 s apart). New: the Emberclot (Mini Boss) with
Heat Ring (a ring round itself, thrown) and Spark Lob (spots under the two farthest), and the Cruciblob (boss) with
Molten Fan (a long narrow cone, slowed), Vent Core (spots under the two nearest) and Backflash (a cone behind it,
`back`, thrown). Rimetusk: Tusk Charge (a lane rushed, thrown, `tuskcharge`) and Rime Stomp (a circle round itself,
slowed; it replaces Frost Breath). Frostmaw: Blizzard (a big circle round itself, stunned, `blizzard`), Glacier Gore
(its target gored and tossed behind it) and Frost Gale (a wide lane, thrown and slowed). New: the Glazeglut (Mini
Boss) with Frost Gasp (a cone, slowed) and Ice Bite, and the Glaciergut (boss) with Hail Rails (three lanes side by
side: `lanes`, `gap`), Frozen Shell (kind `shell`: a barrier of 15% of its health for 6 s) and Sleet Crash (a circle
on the farthest, slowed). Strength: Magmaw 0.8, Calderos 0.92, Emberclot 1.07, Glazeglut 1.04, Frostmaw 1.4,
Glaciergut 1.35 (Rimetusk and Cruciblob 1): mini-bosses beaten about 85-91%, bosses about 47-56%.

**Phases (step 5).** A boss def's `phases` (in order, `at` a share of its health): `harder` multiplies its attack,
`swap` trades a special for a stronger one of `Config.Dungeon.Stronger` (a copy of the special with numbers changed,
wearing its art: `look`), `summon` calls a monster of its map beside it (`Dungeon.summoned`: it drops nothing; the
server and `class_sim` add it on the "phase" event). A region boss still standing 120 s after it came is enraged
(`Config.Dungeon.Enrage`: x1.5 attack, a beat x1.5 quicker). The client swells the boss and floats "Stronger!" or
"Enraged!". Rotbloom, Mossgorge, Duskglob, Glazeglut at 50%: Pollen Shockwave, Root Lash, Murk Ring wider, Frost Gasp
longer; Bramblehorn 60% a quicker charge, 30% harder; Thornmaw 60% a wider Briar Arc, 30% a Bristlegoop and harder;
Veilgullet 30% a Sporepop; Cruciblob 60% a Cindergob; Glaciergut 60% a Sleetgrip. The plan's Vineclot, Mucogrip,
Slagspawn and Hailburst wait for their models. Strengths after: Rotbloom 1.05, Thornmaw 0.9, Hollowheart 1.1,
Duskglob 1.16, Veilgullet 1.25, Cruciblob 0.92, Frostmaw 1.55: every map's mini-bosses beaten about 80-93%, bosses
about 46-56%.
Tests: `tests/spec/boss_area.luau`. A special picked by the fight needs no `every` (a Studio run crashed on one
without it).

**Drawn (step 2, `client/ZombieFight.luau`, numbers in `Config.Dungeon.Fx.Area`).** An area special's art in
`Fx.Monsters[id].skills[key]` is `{ windup, release, variant, fly?, hit?, mark? }`:

- **Charge**: its `windup` art rides the body, the body glows its element (as a burst's), and every part of the ground
  is marked till the release: `skill.monster_mark` (its `mark` variant or the element) on a circle, a spot, and a
  ring's outer and inner edges, played again every 1.2 s however long the charge; `skill.monster_lane` (new, the
  element, `<element>_cone` for a cone) on a line or a cone, from the caster to the end of its reach, as wide as the
  server's shape. The caster does not dash: it lets go from where it stands.
- **Release** (the "release" event): the marks fade, the body flashes, the caster's cast move; its `fly` art, when it
  has one, flies from the caster to each part to land as the part does.
- **Impact**: as each part lands, its `release` art there as wide as the part (a lane's at up to `LaneSpots` spots along
  it, `LaneGap` s apart from the caster out) with `skill.monster_impact` under it; every slime struck gets its `hit` art,
  the monster's blow, the hit-stop and white flash of a burst, the knock-back and the number at once (no lunge). The
  release sound plays once, on the release.

Seen in a Studio run (2026-11-26, a Meadow monster given a test cone, ring and spots, never committed): the spots'
thorned marks under the slimes, the cone's lane, the impact under the slimes struck. `skill.monster_lane` first used
pictures on black, which vanished on the bright Meadow floor; its Meadow and Ice lanes now use pictures drawn over the
ground (dust band, bramble edges; ice-blue shards).

**The World Boss (step 6a, 2026-11-27; `Config.Raid`, `src/shared/ConfigRaid.luau`).** King Goo guards the Heart
(`Config.World.Zones.heart`). His defs are kept out of the dungeon maps (`Dungeon.defOf` finds them beside any map's),
so no dungeon run can pick them. What his role `worldboss` adds to the engine:

- **He stands still** (`stand`, studs from the fight's middle): he never walks and his plain blow is a bolt that
  reaches the whole field. **`girth`** (9 studs: his skin from his middle as drawn, 24 studs tall): `Combat` measures
  every distance to his skin, so slimes stand and strike outside his body, and his court comes outside it
  (`Dungeon.summoned`). Every other fighter has girth 0.
- **Specials**: Royal Slam (cone, throws and slows), Prism Ray (a line `at = "healthiest"`: through the slime with the
  most health), then taught by his phases Goo Tide (circle round him, slows), Crown Nova (the whole field; a slime within
  `near` 21 studs of his middle takes `nearFactor` half, and slimes that can run in do), Crown Barrage (spots under the
  farthest), Prismatic Ward (a shell that `needs` a living Ring Keeper and breaks when it falls).
- **Phases** at 70 / 40 / 15% of his health: `teach` adds specials, `gap` shortens the wait between two specials,
  `harder` his attack, `summon` + `court` calls the Royal Lancer (Crystal Lance), the Ring Keeper (Shard Halo) and the
  Gemstone Golem (Facet Quake). At most `MaxCourt` 2 stand at once (a call waits for room); the court falls with him.
- **Frenzy** instead of a region boss's Enrage: after 150 s his attack x1.2 and his cooldowns x0.85.
- **Numbers**: `RoleHp.worldboss` 18, `RoleAttack.worldboss` 6.2, `RoleFactor.worldboss` 0.85; fitted with
  `lune run tools/balance/zone_sim.luau 20 plain 0.5 heart` (53% at team level 150, a won fight 143 s).

**His looks (step 6b, 2026-11-27).** Element `royal` (royal blue goo, gold, prism colours; `Burst.Glow.royal`) on him
and his court, each of the nine specials its own wind-up and release (`skill.monster_windup` / `monster_special`
variants named as the skill; the Crown Barrage's shards and the Shard Halo's rings fly, `monster_lob` / `monster_bolt`),
hits `hit.king_goo` (a goo orb flown; `death`, `skill`, `arrive`), `hit.royal_lancer`, `hit.gemstone_golem`,
`hit.ring_keeper`, a goo slow (`buff.slowed` `goo`). The Crown Nova marks the whole field (`royal_field`) and the safe
ring at its `near` (`royal_safe`). **Entrance**: for `Config.Raid.Intro` (2 s) he strikes and casts nothing
(`Combat`), roars and wears his `arrive` look while the World Boss plate (black and gold, a floating crown, a bar in
four parts) and his name come up; the Heart's own music plays (`mega`).

## 6. Team sheet: formation and fight mode

The team sheet (a team chip opens it, 2026-11-12) shows the four slimes where they will stand: front, middle and back
rows, each slime with its weapon's picture. The rings come from the weapons (Guardian front; Warrior front or middle;
Ranger and Mage middle; Healer and Alchemist back; Brawler front); tapping a slime's row moves it (where it starts and
falls back to; its class brain stays). The fight mode is one of three pictures:

- **Balanced**: every class by its own rules.
- **Focus Fire**: the team's leader (Warrior, else Guardian, else the highest ATK) picks; the others give its target +25
  when they can reach it safely. The Healer never stops healing for it; the Alchemist may still pick a better flask target.
- **Protect Backline**: Guardian and Warrior give +25 to foes threatening the middle and back rows; those rows step back
  earlier.

Saved on the team (`formation` per slot, `tactic`); a team that has none is Balanced with the rings.

## 7. Arena (async PvP)

Same brains for attacker and defender. The defence is snapshotted when a fight is made. Heals and new barriers fade as a
fight drags: full to 30 s, 80% at 45 s, 60% at 60 s, 40% from 75 s; the limit drops from 120 s to 90 s and a timeout is
no longer a free defence win: most slimes standing, then the most health in percent, then the most damage dealt; an exact
tie is a successful defence (the Arena's results have no draws). Duplicate classes are allowed. Built 2026-11-12
(`Config.Classes.HealFade`, `ArenaFight.simulate`). Since 2026-11-13 an Arena fight is positional like the Dungeon's
(the owner: one fight everywhere): both teams stand in two rows facing each other (`ArenaFight.spot`), walk, keep their
range and hop inside the field (`Config.Arena.View.Replay.FieldRadius` less `EdgeMargin`); both sides walk at slime
speed. The replay walks the bodies by the fight's moves and each slime holds its weapon.

The Arena's bots hold weapons too (the owner, 2026-11-13; `ArenaBots.team`): four different classes a team, shuffled
by a stream of their own, all at the tier their level reaches (`Config.Arena.BotTierLevels`: Common from the bottom,
Uncommon from level 30, Epic 60, Mythic 100, Legendary 160, so the top bot is Mythic and the Champions Legendary). The
weapon's stats are not added (a bot's level already counts its gear), so its power is unchanged. `arena_sim` (40
samples, 2 seasons) before and after: the static ranks of every stage moved by at most a dozen places (month 3: 19 to
10), only the bare starter team now wins nobody (946 to 1001), as the calibration meant.

## 8. Bosses

Boss telegraphs stay as the owner approved them (1.2 s). The all-slime stuns (0.5-0.7 s) stay but count in the slimes'
stun count (§2). A special still comes every 4-5 blows, but at least 8 s after the last one began and never while a
warning is still open (a fast boss would otherwise warn every second: about three specials in a 25 s boss fight). A
boss's plain blows can be taunted; its specials cannot be stopped. Later bosses mix in ground rings a
slime can step out of and targeted heavy hits the Guardian and the Healer can answer.

## 9. Looks

- **Models**: the owner's own (2026-11-12, `art/models/weapons/source/`): six Meshy files, one a family with its four
  tiers in a row from wood to Mythic (`sword`, `shield`, `bow`, `crystal_staves` = Arcane Focus, `druid_stave` = Healing
  Staff, `kit`), about 5000 triangles a file, and the Legendary set (`legendary.glb`, all six in a 3 x 2 grid, about 16500
  triangles). Step 3 cuts each weapon out (as `tools/blender/weapon_icons.py` does), sizes it to a slime's hand and
  lightens it for phones. Each tier is its own model: no recolours.
- **Rarity** (the owner, 2026-11-12): the higher the tier, the more and finer the weapon's effects and the better its
  motion. Common moves cleanly with its plain swing and hit; each tier up adds its own designed layer (a swing trail, then
  sparkles or motes in the weapon's colours, then a signature burst on its skill), and the Legendary set the grandest: its
  own idle shimmer of the weapon's gems and a richer motion. Every layer from art in the VFX library, its own design per
  family and tier, never a plain glow or aura, and within the phone budgets.
- **Holding** (the owner, 2026-11-12, one rule for every slime): at rest, in the village and between fights, the sword,
  shield, bow, focus and staff are slung across the back; the Alchemy Kit is always at the slime's left, at rest and in a
  fight. In a fight the shield and the bow are in front, the sword, the focus and the staff at the right. Every blow and
  cast has its own weapon move (the sword swings, the staff and focus swing or twirl to cast) with its motion or spell
  effect. The body's squash and lean carry the weapon.
- **Moves** (the original's timings): sword swing 0.34 s, a big arc, and cleave 0.5; bow draw 0.42 and volley 0.62;
  staff raise 0.6 and channel 0.85; focus orbit 0.55 and surge 0.75; kit shake 0.45 and fling 0.58; shield brace 0.4 and
  bastion 0.55; a gentle idle sway each.
- **Effects**: every skill its own design in the VFX library (`C:\roblox-vfx-library`, through its session): six
  projectiles (arrow, arcane bolt, flask, heal mote, and the sword's and shield's swing trails), six hit effects, 24 skill
  effects with their warnings on the ground, the ultimates' charge, and the rarity layers above.
- Taunt reads as monsters turning to the Guardian, a Ward as a bubble, armour melt as the monster's own drip; no camera
  effects in fights (the owner's rule).

## 10. Checking the balance

A headless simulator (`tools/sim`, Lune, no Roblox) runs the real `Combat` and class brains: at least 1000 seed-paired
fights a match-up, sides swapped, at levels 4, 10, 20 and late. It records damage dealt and prevented, healing and
overheal, time out of reach, target switches, casts, stun and taunt uptime, fight length.

- Each class against each monster role, the mini-boss and the boss (the table of §5 must hold).
- Six hard match-ups: Guardian, Mage, Mage, Healer against ranged and raiders (does the tank-and-mages clump win
  everything?); Guardian, Healer, Healer, Ranger against a balanced team (can healing stall?); Ranger, Ranger, Mage,
  Healer against Warrior, Warrior, Guardian, Alchemist (can melee reach range?); Warrior, Ranger, Mage, Alchemist against
  Guardian, Guardian, Healer, Alchemist (can a protected back row be broken without a Rogue? if the defence wins more
  than 65-70%, fix interception, taunt, flask reach and heals first; Rogue last), at all four tiers, since anti-heal
  only comes at Epic: two Common Healers must not stall four Common hitters on Focus Fire; Guardian, Guardian, Mage, Healer
  against stunning monsters and a mini-boss (can stuns lock it?); Guardian, Warrior, Ranger, Healer against Guardian,
  Mage, Alchemist, Healer (do both have a way to win?).
- Rarity: each tier against Common at the same Arena power (§1), and a well-built Common team against badly built Mythic
  and Legendary ones; four of one class never the best; a speed-bred slime is not the best build nor a dead one; the
  Alchemist is not in every winning team.
- Team fights are measured as the Arena fights them (`ArenaFight.simulate`: positional since 2026-11-13, heals fading,
  the timeout rule); the dungeon part measures range, hops and the monsters.
- Ranged against fast monsters (the biggest risk ChatGPT names): how long Rangers and Mages really spend at their range;
  if too little, the monsters' blow commitment and the hop are tuned before anything else.
- Targets: a fight of four against four lasts about 25 s (today's tuning) and never past 90 s in the arena; overheal under
  a third; the same seed gives the same fight.

## 11. Build order

Each step is a commit that passes `tools/check.ps1` and `tools/types.ps1`; the steps the owner can see are shown to him in
a Studio play test.

1. **Rules core** (shared, tested): magic damage, heal weight, the speed change, skills on cooldowns that take a blow's
   place, the effects (slow, stun count, taunt, melt, anti-heal, Tonic, barrier, damage taken), threat and target keeping.
   The Brawler keeps fighting as today.
2. **Common classes**: the six brains (range bands, hop, intercept, leash, targets) and the six signature skills; the 24
   weapons and their recipes at the Smithy; the class from the weapon worn; the simulator and its first sweep.
3. **Weapons in hand**: the owner's 30 models (§9), held and swung, the projectiles and the signature skills' effects,
   more and finer effects and motion the higher the rarity; seen by the owner in a dungeon run.
4. **Uncommon and Epic skills** with their effects.
5. **Mythic ultimates** with the stagger and their charge effects; the Legendary traits (§3.7).
6. **Team sheet**: rows and the three fight modes (saved per team).
7. **Arena** rules (§7) and the full balance sweep (§10); numbers into `Config.Classes`. (The owner chose to balance before
   step 3: the Arena rules and a first tuning of the Common classes are in, §13; the sweep is run again after steps 4-6.)

## 12. The debate with ChatGPT (2026-11-12)

| ChatGPT proposed | Taken? | Why |
|---|---|---|
| Six classes, Bard later, Rogue as a dedicated diver | Six, but the owner's six (Alchemist, not Rogue) | His art, names and AI exist for them; one weapon at one hand anchor rules out twin daggers; the Alchemist covers anti-heal and team buff. ChatGPT agreed, with the protected-backline test as the condition. |
| Rarity must not unlock skills (all tiers one kit, a mastery system for the rest) | No | The owner asked that lower rarity has fewer skills. Reconciled: every tier has the full AI and the class's signature skill; ChatGPT accepted. |
| Mythic should win ~63%, not the 70% I proposed | Yes | A Mythic team should feel stronger without beating a Common counter-team. |
| Energy meter for ultimates | No | No player control means no decision to make; the owner's screens have no bars that only repeat numbers. ChatGPT agreed: cooldowns with an opening delay. |
| Several teams in a dungeon, capped at 3 with scaling | No | The owner had already set one team a run. |
| Taunt only changes targets, never pulls; cap 3 | Yes | Monsters walking to the tank is the gathering the owner wants. Uptime raised to the owner's original (4 s every 8 s, re-taunt shield). |
| Areas with caps and smaller shares | Yes | Stops the tank-and-two-mages farm. |
| Stun count, bosses immune, mini-boss 0.3 s | Yes | Stops stun-locks. |
| Speed loses crit and dodge | Partly | In our numbers speed is already the weakest stat per point (attack is linear, the beat hyperbolic): crit becomes flat, dodge only against plain blows. |
| Heals without the 0.3 damage weight | No | One heal would undo five blows; heals use the damage weight, and the Healer's plain action heals (the owner's wish). ChatGPT agreed and worked the numbers to 31%. |
| Shooting while moving at 60% | 80% | Monsters walk twice as fast, so a slime is caught anyway; the brake is the monsters' blow commitment and the hop. |
| Boss specials at least 8 s apart | Yes | At high speed a special every 4 blows would warn every second. |
| A fixed 10 Hz tick; then "event-driven is fine" | Already so | Our fight already steps every 0.1 s. Kept: same-step damage before deaths, a separate random stream for looks. |
| Utility AI with five priorities and target keeping | Yes | §2. |
| Tactics Balanced / Focus Fire / Protect Backline (not Focus Weak) | Yes | Focus Weak overlaps the Ranger's and Alchemist's own aims and drags the Guardian out of line. |
| Arena: heal fade, neutral timeout, 90 s | Yes | Healing stalemates were a free defence win. |
| Rework the all-slime boss stuns | Partly | The owner just approved them; they stay short and now count in the stun count. |
| Floating wand, twin daggers | No | The owner's one-hand-anchor rule. |
| Alchemist with two or three effects a skill | No | Young players: one clear effect a skill; it also keeps the Alchemist from being needed everywhere. |

## 13. As built (steps 1-2, 2026-11-12)

Built: the rules core and the six Common classes in `Combat`, their numbers in `Config.Classes`
(`src/shared/ConfigClasses.luau`), the class from the weapon worn (`Classes.ofSlime`), the 24 weapons at the Smithy (one
family a time on its Weapon tab; icons cut from the owner's `equip-*.png`), tests in `tests/spec/classes.luau`. Seen in a
Studio dungeon run with both debug teams: every class casts its skill, no errors. Every tier uses the Common skill until
steps 4-5.

**Step 4 (2026-11-14):** the twelve Uncommon and Epic skills are built (`Kinds.<class>.skills`, one a tier, each on its
own clock; numbers in `Config.Classes.Skills`; the contract in `docs/briefs/class-skills-4.md`; effects in
`docs/STATUS.md`). The numbers follow the owner's skill-power rule (§3's table is the design, Config is what runs).

**Step 5 (2026-11-14):** the six ultimates (`Kinds.<class>.skills[4]`, known from a Mythic weapon: `first = 12`,
`cooldown = 24`, `Config.Classes.UltimateGap = 1.5` between two of a team; Whirlwind, Arrow Rain and Meteor wind up
0.8, 1.2 and 1.5 s) and the six Legendary traits (`Config.Classes.Traits`) are built; the contract is in
`docs/briefs/class-skills-5.md`, the effects in `docs/STATUS.md`. Every tier now casts its own skill.

**Step 6 (2026-11-14):** the team sheet of §6 is built for camp and pack fights and the Dungeon (the Arena keeps each
class's own row); the contract is `docs/briefs/team-sheet.md`. A team saves `formation` (slime id -> row, only the rows
that differ from the weapon's own, `Config.Classes.Rows.Default`) and `tactic` (absent = Balanced); no schema change.
Rows stand `Rows.Depth` (5) studs apart, each row centred by itself (`Zombies.rowSpots`, `Dungeon.squadSpots`).
Simpler than §6's "+25": under **Focus Fire** a slime that needs a new target takes the leader's (the first Warrior,
else the first Guardian, else the highest ATK); under **Protect Backline** a Guardian or Warrior goes at once for the
nearest foe that is after a middle- or back-row slime, and those rows hop away from `Tactics.protect.danger` (1.5)
times their danger range. Balanced draws the same random numbers as before (tested). On the Teams sheet each slime has
a row pill under its frame (tap: Front -> Mid -> Back) and the team one tactic button (tap: Balanced -> Focus Fire ->
Protect), both only while the team is home.

Measured (`tools/balance/class_sim.luau 20 tactics`, meadow, slimes level 20, 20 seeds): no tactic dominates.

| team | tier | Balanced | Focus Fire | Protect |
|---|---|---|---|---|
| GWRH | wood | best 1, 5.8 waves | best 1, 6.2 | best 0, 8.4 |
| GMMH | wood | best 1, 6.0 | best 0, 7.7 | best 1, 6.1 |
| WRMA | wood | best 0, 7.1 | best 0, 7.2 | best 0, 7.4 |
| GWRH | bramble | best 2, 6.5 | best 2, 6.8 | best 2, 6.8 |

("best" = the highest level cleared; "waves" = waves cleared of the level above it.)

Simpler than §2-§3 for now (each is a later fix, none changes a rule the owner sees):
- No threat table: a monster's target is still today's pick by its kind; a Guardian draws foes by Taunt and Pull (Pull 3).
- Ranged slimes do not shoot while walking (80%) and the Healer and Alchemist do not back away; Rangers and Mages hop.
- A dash does not check that its landing spot is free; a hop with no free spot of its three tries is skipped.
- Heals look at health now, not at blows on their way; a Mend with nobody below 60% still spends its cooldown.
- A boss special that was cancelled still counts for the 8 s gap. The Ranger does not prefer foes in its danger range.

### First sweep (`tools/balance/class_sim.luau`, positional, Common unless named)

Its team table fought team against team positionally, which the Arena never does; the balance pass below measures them
as the Arena fights.

Dungeon, meadow, slimes level 60, 30 runs a probe: every team of four clears level 2 or 3 (four of one class, Brawlers,
mixed: no class breaks the dungeon); GWRH with Mythic weapons clears 4. Rangers and Mages stand out of the danger range
56-68% of the time. Mend is cast about once a run (the plain heal does the work).

Team against team, slimes level 20 and 60, 1000 fights each, sides swapped (first team's wins, draws in brackets):

| Match-up | Level 20 | Level 60 | Reading |
|---|---|---|---|
| GHHR against WRMA | 83% (12%) | 98% (1%) | healing wins and stalls: too strong |
| RRMH against WWGA | 90% | 86% | melee does not reach range |
| GGHA against WRMA (wood, iron, core, bramble) | 7, 5, 16, 0% | 62, 54, 61, 43% | inside 65-70% at 60, broken easily at 20: no Rogue needed |
| HHGW against WWRM | 59% (19%) | 93% (4%) | two Healers stall four hitters: fails |
| GWRH against GMAH | 98% (2%) | 88% (11%) | GMAH has hardly a way to win: fails |
| GMMH against GWRH | 5% (8%) | 13% (17%) | the tank-and-mages clump is no farm |
| GWRH Mythic against GWRH Common | 100% | 100% | far over 60-65% (the weapons' stat gap, §4's watch) |
| WWWW, GGGG, RRRR, MMMM, AAAA against GWRH | 50, 0, 55, 5, 0% | 27, 0, 32, 5, 0% | no four of one class beats the mixed team at 60 |
| HHHH against GWRH | 0% (100%) | 0% (100%) | four Healers can neither win nor lose: a stall |
| BBBB (no weapons) against GWRH | 26% | 46% | at 60 a class adds little over today's Brawler |

What to tune first (step 7, before the arena uses classes): heals (the Healer's plain heal and Mend at the 0.3 weight;
the arena's heal fade of §7 is not built yet), melee reach against ranged (the walk, the dash, the hop's cooldown), the
weapons' stat gap between tiers, and what a class adds over a Brawler at high levels.

### Balance pass (2026-11-12, the owner chose to balance before step 3)

The sim's team and tier parts now run the Arena's own fight (`ArenaFight.simulate`); the dungeon part stays positional.
What changed:
- **Heals**: `Combat.healAmount(attack, factor) = Combat.damage(attack, attack) x factor`, what the healer's blow would
  take off a slime as strong as itself. The old weight (attack x 0.3) grew with attack while blows shrink by defence, so
  heals outran damage at high levels. The plain heal is 0.9 of that.
- **The Arena's rules (§7)**: heals fade from 30 s (80% at 45 s, 60% at 60, 40% at 75; `Config.Classes.HealFade`, Arena
  only), the limit is 90 s, and a fight at the limit goes to more slimes standing, then more health in percent, then more
  damage dealt; only an exact tie lets the defender hold (the limit was a free defence win).
- **The classes** (`ConfigClasses`): a weapon made a slime weaker than a Brawler, whose skills come every 4-5 blows while
  the class skills waited 6-10 s. Warrior and Ranger now beat at 1.0 with factor 1.05, Mage and Alchemist 1.0 / 0.9,
  Guardian 1.1 / 0.8 and always takes 20% less (Shield; 35% while taunting), Healer 1.15 / 0.65. Dash Strike 1.5 every
  6 s, Piercing Shot every 6 s, Arcane Barrage 1.2 (splash 0.4) every 6 s, Acid Rain every 8 s.
- **Legendary** (§1, §4): the fifth weapon tier, about 12 level points a weapon.

Team against team, 1000 seeded fights each, sides swapped (the first team's wins; Common weapons):

| Match-up | Level 20 | Level 60 | Level 120 | Reading |
|---|---|---|---|---|
| GWRH mirror | 52% | 50% | 51% | fair |
| GHHR against WRMA | 66% | 66% | 60% | healing helps, no stall (at most 2% reach the limit) |
| RRMH against WWGA | 61% | 47% | 41% | melee reaches range |
| GGHA against WRMA | 32% | 64% | 73% | inside 65-70% up to 60, a little over at 120 |
| HHGW against WWRM | 51% | 65% | 76% | two Healers grow strong late |
| GWRH against GMAH | 88% | 63% | 42% | GMAH weak early, fine later |
| GMMH against GWRH | 27% | 42% | 57% | the tank-and-mages clump is no farm |
| GWRH against WRMA (one Healer against none) | 85% | 71% | 62% | |
| WWWW, GGGG, RRRR, MMMM, AAAA against GWRH | 42, 0, 34, 15, 0% | 32, 3, 29, 20, 18% | 25, 5, 25, 35, 55% | no four of one class the best, but AAAA at 120 |
| HHHH against GWRH | 0% | 0% | 0% | 98-99% reach the limit and lose on the rule: no stall win |
| GWRH against BBBB (no weapons) | 97% | 71% | 52% | a class adds little at 120 |

One Healer heals 27-34% of the damage its team takes; two, 46-60%. Fights last 42-66 s (Healer teams the longest).

Tiers against Common, slimes level 60, GWRH and WRMA (first team's wins):

| Tier | Same stats | Same Arena power (the Common team gets the weapons' level points) |
|---|---|---|
| Uncommon | 84%, 76% | 59%, 52% |
| Epic | 100%, 94% | 77%, 52% |
| Mythic | 100%, 100% | 86%, 75% |
| Legendary | 100%, 100% | 90%, 78% |

A good Common GWRH against badly built Mythic and Legendary teams of four of one class: 0-6%, except HHHH, which it
beats at the limit every time. GWRH against BBBB at the same Arena power: 54%.

The same table after steps 4-5, every tier with its own skills (2026-11-14, `class_sim.luau 40 tiers 60`):

| Tier | Same stats | Same Arena power |
|---|---|---|
| Uncommon | 95%, 95% | 75%, 85% |
| Epic | 100%, 100% | 88%, 90% |
| Mythic | 100%, 100% | 100%, 98% |
| Legendary | 100%, 100% | 100%, 100% |

The skills widened the gap the first known miss below names (target about 63% at the same Arena power): the Arena's
power does not count what a tier's skills are worth. Common GWRH against four of one class in Mythic or Legendary:
0-10%, HHHH still loses at the limit every time; GWRH against BBBB 70%.

**The owner's decision (2026-11-14): keep it.** Asked whether to pull the higher tiers back towards 63% or to keep
them dominant in the Arena, he chose to keep them as they are ("Giữ nguyên"). The 63% of §9 is no longer a target: a
rarer weapon is meant to win. No sweep changes weapon points or the Arena's power for this unless he asks.

Dungeon (meadow, level 60, 30 runs a probe): every team of four clears level 2 or 3, GWRH with Mythic weapons clears 4;
Rangers and Mages stand out of danger 54-63% of the time; one Healer heals about 430 a run.

Known misses, kept for the sweep after steps 4-6:
- **Rarity outweighs the build.** With the owner's own stat points a Mythic or Legendary team beats a well-built Common
  one whatever its classes, and at the same Arena power the higher tier still wins 75-90% (target about 63%): a weapon's
  points, all in a few stats, are worth more than the same points spread over levels. The levers: smaller weapon points,
  or an Arena power that counts a weapon's points more. The owner's numbers are kept until he says otherwise.
  **Closed 2026-11-14: the owner keeps it, see his decision above.**
- At level 20 GMAH has little way against GWRH (88%); at 120 a class adds little over a Brawler and AAAA beats GWRH 55%:
  the late game rests on the skills of steps 4-5.
- Fights run 42-66 s, not the 25 s §10 hoped for (the Guardian's Shield and the heal weight); only four Healers reach
  90 s.

## 14. As built (step 3, 2026-11-12): weapons in hand

- **Models**: `tools/blender/weapon_kit.py` (run by `weapon_kit.ps1`) cuts the owner's seven files into 30 weapons (each
  family's four tiers by their gaps, the Legendary grid by its 3 x 2 cells), centres each and writes one FBX and one
  1024 texture a file to `art/models/weapons/` (its renders, `review/kit_*.png`, stay out of git); 480-2850 triangles a weapon, Legendary
  up to 4255. Uploaded on the owner's account; the mesh ids and sizes are `Config.Weapons.Models` (`ConfigWeapons`).
- **Wearing** (`client/SlimeWeapon`): a slime whose hand gear is a weapon carries its model (the village from the
  slime's `Gear` attribute, the Dungeon squad from its node's). It rides the skin like a worn piece (SlimeActor's loop),
  sways gently, and goes from the back to the hand in 0.35 s. Places and turns per family in `Config.Weapons.Families`
  (body units: one body height, +X the slime's right, -Z its front); every slung piece leans its head up at the right.
  Size: the family's Common piece is `length` bodies tall, the other tiers keep their size against it, Legendary 1.12
  times. A slime that falls puts its weapon away.
- **Moves** (`shared/WeaponMoves`, the original's timings): each family's attack and cast move, started so its strike
  (`WeaponMoves.Strike`) meets the blow the server announced (the "aim" event, ZombieFight). The sword's swing and cleave
  stop just above the ground (the original's flat arc drove the blade into it).
- **Shots and marks** (the owner's battle art, `View.Fx.Styles`): the Ranger shoots an arrow from its bow and marks a
  pierce along the shot, the Mage an orb from its focus and a magic hit, the Healer a bolt of light from its staff and
  sends a heal mote to the one it mends, the Alchemist throws a flask and splashes acid, the Warrior's mark is the slash,
  the Guardian's the impact. Ranged marks at half size.
- **Skills** (`View.Skill.Looks`): the library's own skills where it has one, at the level of the weapon's tier: Dash
  Strike is its Flash Step (the cuts open as the blow lands), Piercing Shot its Piercing Arrow, Mend its Blessing Light,
  and Arcane Barrage's orbs burst in its Ether Burst. Taunt (rings from the shield, a ring on every foe pulled) and Acid
  Rain (flasks from the sky) stand in with the owner's battle art. Every one of the 24 skills against the library, the
  fourteen missing pieces with a look proposed for each, and the redo of the weapon effects: `weapons/SKILL-VFX.md`.
- **Rarity layers** come from the VFX library (`trail.weapon_<family>`, `burst.weapon_cast_<family>`,
  `aura.weapon_<family>` with the tier as the variant, the aura from Epic up): SlimeWeapon plays each as soon as the
  library has it and leaves it out until then. The six trails are in (library cdf384f): each move draws its family's
  ribbon and what it sheds, one rung a tier (Common a pale streak, Legendary a crimson and gold arc with starlight and
  embers), attached `weld = true` because the weapon is anchored and moved every frame (without it the ribbon stayed
  where it was put and drew nothing). The cast bursts (library 80de5f4) go off at the weapon's head as a cast lands
(the library's frame: up along the weapon, the bow's shot along its +X, the kit's head its handle end); the auras ride
Epic, Mythic and Legendary weapons while they are in hand. Seen in Studio (`review/trail-*.jpg`, `cast-*.jpg`,
`dungeon-auras.jpg`: on the Frozen Ice snow).
- Seen in a Studio play test (`docs/weapons/review/`): the back, the left and the hand places from behind and in front,
  and a real Dungeon run (arrows, orbs, pierce and magic marks drawn). Not yet built: weapons on the Arena's replay bodies
  and on the zombie march.
