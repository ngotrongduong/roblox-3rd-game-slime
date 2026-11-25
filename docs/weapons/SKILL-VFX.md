# Skill and weapon effects: what the library has, what it lacks, how to build the rest

Written 2026-11-12 at the owner's request: "find the matching skills in our library; where none fits, list them and
propose how they should look; redo the weapon effects so each tier stands out more and each kind has its own".
The library is `C:\roblox-vfx-library` (`CATALOG.md`); the game plays its effects through `View.Skill.Looks`
(`src/shared/ConfigZombies.luau`) and `client/ZombieFight`.

## 1. In the game now (2026-11-12)

| Skill | Library effect | How it plays |
|---|---|---|
| Dash Strike (Warrior) | `skill.flash_step` | From the aim: a white streak along the dash, the cuts hang on the foe and open as the blow lands (its `impact` marker, 0.56 s). |
| Piercing Shot (Ranger) | `skill.piercing_arrow` | The arrow leaves the bow and flies through every foe on its line to the farthest (the owner, 2026-11-13): each takes its blow as the arrow passes (the landing time by its distance, not before `PierceEarliest` of it) and wears the hit mark. |
| Mend (Healer) | `skill.blessing_light` | A ray of light falls from the sky on the one mended; the number shows as it reaches them (0.25 s). |
| Arcane Barrage (Mage) | `burst.ether_burst` on each foe | The focus still fires the owner's orbs; each bursts in the library's Ether Burst where it lands. |

The level follows the caster's weapon tier (`View.Skill.Levels`: Common and Uncommon `lv1`, Epic `lv2`, Mythic and
Legendary `lv3`) and so does the size (`TierScale`, 1 to 1.35). Flash Step: lv1 one cut, lv2 an X, lv3 an X and a level
cut; Piercing Arrow: lv1 the arrow, lv2 it flies on, lv3 speed lines and a cone of air.

Seen in Studio (`review/skill-*.jpg`, Frozen Ice): every one plays in a real run with no error. **On the snow the
library's white additive light nearly vanishes** (Flash Step's steel crescents above all). The four other maps are
darker; the snow needs a bright-map look in the library (`blend = "normal+bloom"` or a dark rim), see §4.

## 2. The 24 class skills against the library

Taken by a dungeon monster (one design a creature, never shared): `skill.ice_spear` and `skill.frost_charge` (Tusk
Mammoth), `skill.meteor_charge` (Lavastomp Bull), `skill.renewal_charge` (Bloomshell), `skill.leap_slam`,
`skill.blizzard`, `skill.phoenix_charge`, `skill.void_charge`.

| Class | Tier | Skill | Library | Wind-up |
|---|---|---|---|---|
| Guardian | Common | Taunt | **none** (stand-in: the owner's shockwave and rings) | - |
| Guardian | Uncommon | Shield Bash | **none** | - |
| Guardian | Epic | Shield Wall | **none** (`burst.shield_up` is only an icon bubble) | - |
| Guardian | Mythic | Bulwark | `skill.spirit_guardian` (a knight of light rises behind and raises his shield; lv2 a wall of runes) | `skill.summon_call` |
| Warrior | Common | Dash Strike | `skill.flash_step` (in) | `skill.battle_focus` |
| Warrior | Uncommon | Area Slash | `skill.great_cleave` | `skill.battle_focus` |
| Warrior | Epic | Breaker Strike | `skill.cross_cut` + `hit.shield_shatter` on the foe (its armour breaks) | `skill.battle_focus` |
| Warrior | Mythic | Whirlwind | `skill.whirlwind_slash` (lv3: three turns and a ring cut) | `skill.battle_focus` |
| Ranger | Common | Piercing Shot | `skill.piercing_arrow` (in) | `skill.draw_aim` |
| Ranger | Uncommon | Arrow Volley | `skill.fan_shot` (a fan of arrows at the group) | `skill.draw_aim` |
| Ranger | Epic | Snare Arrow | `skill.arrow_ring` (a fence of arrows closes on the foe) | `skill.draw_aim` |
| Ranger | Mythic | Arrow Rain | `skill.arrow_volley` (a rain of 15 arrows); its 1.2 s ground warning is **missing** | `skill.draw_aim` |
| Mage | Common | Arcane Barrage | **partly**: `burst.ether_burst` hits; the barrage itself (a volley of arcane missiles) is **missing** | - |
| Mage | Uncommon | Frost Burst | **none** (Ice Spear and Blizzard belong to the Mammoth and the Yeti) | - |
| Mage | Epic | Arcane Lance | `skill.arcane_ray` (a magic circle and a big pink-violet beam) | `skill.arcane_charge` |
| Mage | Mythic | Meteor | `skill.meteor_fall` (red warning circle, a burning rock from the sky) | **missing** (Meteor Charge is the Bull's) |
| Healer | Common | Mend | `skill.blessing_light` (in) | `skill.blessing_charge` |
| Healer | Uncommon | Healing Ring | `skill.renewal_rain` (a rain of light heals the group) | **missing** (Renewal Charge is Bloomshell's) |
| Healer | Epic | Ward | **none** (the owner: a Ward reads as a bubble) | - |
| Healer | Mythic | Sanctuary | `skill.healing_sanctuary` (the leaf-and-flower circle) | `skill.sanctuary_charge` |
| Alchemist | Common | Acid Rain | **none** (stand-in: the owner's flasks and acid rings) | - |
| Alchemist | Uncommon | Squad Tonic | **none** | - |
| Alchemist | Epic | Cursed Flask | **none** | - |
| Alchemist | Mythic | Catalyst Cloud | **none** | - |

Class skills wind up for only 0.3 s today (the server's aim); the library's wind-ups hold about 1.1 s, so they wait for
the skills of steps 4-5 that have long wind-ups (Whirlwind 0.8 s, Arrow Rain 1.2 s, Meteor 1.5 s).

**As built (2026-11-14):** the table above is the plan of 2026-11-12; what each skill plays now is
`Config.Zombies.View.Skill.Looks` (and `Traits`), listed in `docs/STATUS.md` waves 3 and 4. The Mythic row of each
class: Bulwark `skill.guardian_bulwark` then `skill.spirit_guardian`; Whirlwind `skill.whirlwind_slash`; Arrow Rain
`skill.ranger_rain_warning` then `skill.arrow_volley`; Meteor `skill.mage_meteor_windup` then `skill.meteor_fall`;
Sanctuary `skill.healing_sanctuary`; Catalyst Cloud `skill.alchemist_catalyst`. Legendary: `burst.last_stand`,
`burst.momentum`.

## 3. Missing: what to build, and how it should look

Fourteen pieces. Each is its own design (no recolour of another), from art (ChatGPT or EffectCraft pictures, the
owner's battle art where it fits), within the phone budgets, and it must read from 25-45 studs behind the squad on
every map, the snow too. Colours follow the class's own weapons (§5).

**Guardian (all four tiers lack a look: the most urgent set).** One motif for the class: a golden shield emblem
(the crest on the Warden Shield) and blue-white light.
1. **Taunt**: the Guardian slams its shield on the ground; a golden shield emblem flashes over it and a ring of blue
   and gold light pulses out over the ground (thick, slow, seen from far). Every foe pulled gets a red-orange "!"
   flash over its head and a thin gold chain of light that snaps from the foe to the Guardian and fades: the turn of
   the head says who it now fights. While Taunt lasts, a faint gold rim turns under the Guardian's feet.
2. **Shield Bash**: a short shield-shaped shockwave (a flat crest of light) bursts from the shield into the foe, stone
   chips and a ring of dust; the stun shows as three small gold stars circling the foe's head for 0.5 s.
3. **Shield Wall**: translucent blue hexagon panels of light rise like a wall in front of each protected team-mate
   (two or three panels, gold edges), shimmering while the 3.5 s last, cracking into shards at the end.
4. **Bulwark** (wind-up for the library's Spirit Guardian): a gold circle with the shield emblem opens under the
   Guardian before the knight rises.

**Mage.**
5. **Arcane Barrage**: three to five small arcane missiles (violet-blue bolts with a white core and a short ribbon
   tail) leave the focus one after another on curving paths, each hitting a foe in a small rune burst; at lv3 a rune
   circle stands before the focus while it fires.
6. **Frost Burst**: a frost rune flashes on the ground under the foe, then ice shards burst up and outward in a star,
   frost mist rolls over the area and every slowed foe keeps a light coat of rime (white-blue frost on its skin) for the
   2.5 s. Not a spear and not a blizzard: those are the Mammoth's and the Yeti's.
7. **Meteor's wind-up**: the focus is raised and a small swirl of stars opens over the Mage (violet, not the Bull's
   orange sky window), stars streaming up into it.

**Healer.**
8. **Ward**: a round bubble of soft green-gold light closes over the team-mate (a leaf pattern faintly on its skin),
   with a slow shimmer while it holds; when it breaks or ends it pops into petals.
9. **Healing Ring's wind-up**: leaves and petals swirl up round the Healer and the staff's flower glows (its own, not
   Bloomshell's rain run backwards).

**Alchemist (all four tiers lack a look).** One motif: glass flasks, bubbling liquid and alchemy circles, in the
kit's purple, teal and gold.
10. **Acid Rain**: the Alchemist flings two or three green flasks up; they spin through the air, shatter over the
    foes with glass shards, and a green acid splash spreads on the ground with bubbles; each foe hit drips green and
    its armour fizzes (small smoke puffs) for the 4 s of melt.
11. **Squad Tonic**: a gold-orange potion bottle pops its cork over the Alchemist; a spray of orange sparkles falls on
    each team-mate, who glows with a rising orange "power" swirl and a small sword icon (the owner's attack buff art,
    `buff.stat_set`) for the 4 s.
12. **Cursed Flask**: a dark purple flask with a skull label hits the foe and bursts into purple smoke; a broken purple
    heart sign hangs over the foe and its heals show purple and smaller while the 5 s last.
13. **Catalyst Cloud**: an alchemy circle (gold runes, a triangle in a circle) draws itself on the ground under the
    foes, then a big swirling cloud of green-purple gas rises from it with bubbles and sparks; the armour melt shows
    as the foes dripping and fizzing, as Acid Rain's.

**Ranger.** 14. **Arrow Rain's warning**: a wide ring of arrow marks on the ground, red-orange, filling in for 1.2 s
before the library's rain falls (the volley's own art stays).

## 4. Weapon effects: redone so every tier stands out and every weapon has its own

What the owner saw: the trails, cast bursts and auras of step 3 (`trail.weapon_<family>`, `burst.weapon_cast_<family>`,
`aura.weapon_<family>`, the tier as the variant) are too faint and too alike. The new rule:

- **Every one of the 30 weapons has its own look**, read from its model (§5): its own colours, its own material (wood
  chips, steel sparks, runes, petals, stars, bubbles...), its own shapes. Two weapons never share a design recoloured.
- **The ladder is obvious from across the fight.** Each tier up adds a whole layer, not a brighter copy:
  - Common (wood): a clean short swing streak in the weapon's own colour and a little dust or chips on the hit.
  - Uncommon (iron): a longer, sharper streak with a hard white edge; sparks on the hit.
  - Epic: a coloured ribbon of the weapon's element and its particles (runes, frost, prism glints...); a soft idle
    glow of its gem while in hand; a cast burst with a small ground ring.
  - Mythic: a double ribbon, larger element particles that linger, a point light on the head, an idle aura with its
    element orbiting the weapon; a big cast burst with a ground ring and a flash.
  - Legendary: the grandest: a wide ribbon with a bright core, a burst of its element on every swing, the idle aura
    (its gems shimmering, a halo or crown of its motif over the weapon), a light, and a cast burst that marks the
    ground under the slime; seen and recognised from the far side of the fight.
- **Seen from the gameplay camera**: 25-45 studs behind the squad, the weapon about 2 studs long. Effects are sized for
  that distance (a ribbon wider than the blade, particles of at least half a stud), held long enough to be seen (a
  trail 0.3-0.5 s, a burst 0.6-1 s).
- **Every map, the snow too**: solid art (keyed, `normal` blend with bloom) for the main shapes, additive light only as
  a highlight on top; a dark or coloured rim so white steel reads on white snow.
- **Phone budget**: a squad of four Legendary weapons at once stays within the library's budgets; the idle aura is
  the cheapest layer (it is on all the time).

The 18 held auras (6 families x Epic, Mythic, Legendary) are ChatGPT clips fixed ON the weapon in 3D since the
library's b25782a (7c09514 first): the clip is a SurfaceGui card on one thin part through the weapon's middle, so it
turns and tilts with the weapon and never faces the camera, with two small mote emitters round it (and a small light
at bramble and legend). The host is the weapon's MeshPart, its thin side on local Z (all six meshes are). Sunfire
(`sword-legend`) has no card: its three gems glow, two flame strands wind up the blade (20 Beams), sparks hang in the
air and faint rainbow rays sit behind it. Seen in Play: an Arena fight with the late team, and a Sunfire sword up close,
whose gem glows sit on our mesh's gems (guard -0.37, pommel -1.34, blade 0.34 studs on the weapon's Y); no error.

## 5. The 30 weapons, their looks and a theme each

| Family | Common (wood) | Uncommon (iron) | Epic | Mythic | Legendary |
|---|---|---|---|---|---|
| Sword | Wooden Sword: brown wood | Iron Sword: grey steel | Runeblade: purple blade, lilac diamond runes, gold guard: **arcane runes** | Dawnbreaker: white and gold blade, pink-red gem, winged guard: **dawn light, sun rays and feathers** | Sunfire Blade: red and white blade, gold sun guard, red gems: **sunfire, crimson flame and gold embers** |
| Shield | Wooden Shield: planks | Iron Shield: wood and steel rim | Warden Shield: blue, steel, gold winged crest: **blue-gold crest of light** | Aegis of Goo: stone, gold, green vines, a green goo face: **goo drops and vines** | Royal Bastion: castle towers, blue banners, green goo gem, laurels: **royal gold, banners, a crown** |
| Bow | Wooden Bow | Iron Bow: steel caps | Windwhisper Bow: white with blue feathered tips: **wind and feathers** | Starfall Bow: violet and gold, star gems: **falling stars** | Moonsong Bow: white, blue, gold crescent moon and star: **moonlight, crescents and silver notes** |
| Arcane Focus | Arcane Focus: wood, blue orb | Iron-bound Focus: steel bands, blue orb | Prism Focus: gold spikes, pink-blue orb: **prism glints, rainbow shards** | Mythic Focus: vines and a violet orb: **violet arcane with leaves** | Astral Scepter: gold and white horns, a pink-blue gem: **galaxy, nebula and stars** |
| Healing Staff | Healing Staff: wood, white crystal, leaves | Iron-shod Staff: steel, blue crystal | Enchanted Staff: gold, purple crystal, ribbons: **purple sparkles and ribbons** | Lifebloom Staff: gold, white flowers, teal crystal, vines: **blossoms and petals** | Everbloom Staff: a white lily, a green gem, vines: **golden leaves and a blooming lily** |
| Alchemy Kit | Alchemy Kit: brown satchel, red and blue flasks | Iron Kit: steel straps | Alchemist's Satchel: purple, a scroll: **purple fizz and bubbles** | Philosopher's Kit: teal and gold, a green gem, books: **transmutation circle and green glow** | Grand Elixir Pack: purple and gold, violet potions: **rainbow elixir bubbles** |

The pictures: `art/models/weapons/review/<family>_front.png` and `legendary_front.png` in the game folder (renders of
the owner's models; on disk, not in git).

## 6. Effects that last: every fighter under one shows it (2026-11-13)

The owner: a buff or a debuff shows its own look on EVERY fighter it is on, for as long as it lasts (a heal over time, a
poison). The fight sends a `status` event each time one is put on or renewed (`Combat.luau`: who, on whom, what, how
long, which skill); `client/ZombieFight` puts the look on the fighter's body (welded, so it follows every hop), keeps it
while renewed, and takes it off when it runs out, when the fighter falls or when the fight ends. The looks are
`View.Status.Looks` (`ConfigZombies.luau`).

| Status | From | Look | Seen |
|---|---|---|---|
| taunted | Taunt, on every foe pulled (off when the Guardian falls) | `buff.emote` "angry": a red anger mark over the head | yes, Frozen Ice |
| shielded | Taunt, on the Guardian | `buff.stat_set` "defence": shields circling it, finer with its shield's tier | yes |
| guarded | Bark Wall and other guards | `buff.stat_set` "defence" | yes |
| stunned | stuns (Bramble Burst, Shield Bash, bosses), as long as the stun really lasts | `buff.emote` "confused" over the head | placement only |
| melted | Acid Rain, on every foe struck | `buff.acid_melt`: acid runs and popping bubbles on the body | yes, on the real slime mesh |
| slowed | stings and the monsters' slowing specials (acid, roots, frost) | `buff.slowed`, variants `sting`, `acid`, `roots`, `frost` by skill: round the foot | yes, on the real slime mesh |

Both came from the library on 2026-11-13. The first cut (e2037cf) hid the slime under `sting`'s honey cage and
`frost`'s flat wall: its ring was emitted round the slime's head. The library's 1da91f8 lays every slow on a flat ring
on the ground just outside the body, all six pictures ChatGPT clips: honey strands to a puddle, a low crust of frost
shards, sludge heaps, roots to 2.2 studs. Seen again on the game's slime mesh from close by: the slime stays clear.

## 7. The slimes' side raised to the monsters' level (2026-11-14, wave 1)

From the audit of 2026-11-14 (`docs/STATUS.md`). All of it is data in `Config.Zombies.View`; `client/ZombieFight` plays it.

| Moment | Look | Where |
|---|---|---|
| A slime aims a skill | its body glows in its way's colour, rising through the aim | `Skill.Power.Glow`, `GlowMost` |
| The skill lets go | the glow flashes white and fades | `letGo` |
| A crit or a heavy skill blow lands | hit-stop 0.13 s, a white flash on the one struck | `View.Hard` |
| A crit, by class | Warrior `hit.blade_cross`, Guardian `hit.comic_punch`, Ranger `hit.side_gust`, Mage `hit.shard_nova`, Healer `hit.holy` crit, Alchemist `burst.stylized_blast`, sized by the weapon's tier | `Fx.CritLooks` |
| Goo Slam lands | `burst.cghow_dust_shockwave` on the floor | `Skill.Looks.attack.lib` |
| Belly Bounce lands | `burst.prism_pop` on the floor | `Skill.Looks.hp.lib` |
| Taunt | `skill.guardian_taunt`: three crimson rings roll out, a gold shield emblem, a floor ring (wave 2b) | `Skill.Looks.taunt.lib` |
| A slime aims a skill, by class | its class's own charge rides it through the aim and fades as the skill fires: Guardian `skill.guardian_charge`, Ranger `skill.draw_aim`, Mage `skill.arcane_charge`, Healer `skill.blessing_charge`, Alchemist `skill.alchemist_charge` (the Warrior's Dash Strike draws its own); wave 2b | `Skill.Power.Charge` |
| A plain blow of a held weapon lands | `hit.weapon_<family>` at the weapon's tier (wood, iron, core, bramble, legend), over the owner's mark (wave 2a) | `Config.Weapons.Fx.Hit`, `HitHeight` |
| Acid Rain, each foe struck | `hit.acid_splat` | `Skill.Looks.acid_rain.hitVfx` |
| A slime falls | `burst.smoke_poof` | `FallVfx` |
| The winners cheer | `burst.reward_glitter` | `CheerVfx` |
| A big monster falls | `skill.monster_impact` in its element | `Dungeon.Fx.FallImpactSize` |

A floor effect is played at the body's middle with a `size` box, so its ground pieces lie on the floor (`onFloor`).
Taunt and Acid Rain are still stand-ins from the library's general shelf: their own designs stay on the list of §3.
Seen on a test row and in a real run on Frozen Ice; white hits read pale on the snow (§1), the weapon impact ladder
of wave 2 is drawn with colour and dark edges for that.

## 8. Three stages a skill: charge, cast, hit (audit of 2026-11-25)

The owner (2026-11-25): every skill has a **charge** (precast, on the caster through the aim), a **cast** (the effect
let go) and a **hit** (on each foe or ally it reaches), each fitting that skill. Data: `Config.Zombies.View.Skill.Looks`
(`charge`, `vfx`, `hitVfx` on the main target, `eachHit` on every foe struck, `ownHit` when the cast draws its own).
"Shared" = the class's one charge (`Skill.Power.Charge`) or a stand-in from another skill: it works but is not the
skill's own design. "Own" = made for it. Changed in this audit: Frost Burst now charges with `skill.frost_charge`,
Healing Ring with `skill.renewal_charge`, Dash Strike with `skill.battle_focus` (it had none), Arrow Volley and Arrow
Rain land `hit.weapon_bow` on every foe struck (they had only the owner's 2D mark).

| Skill | Charge | Cast | Hit |
|---|---|---|---|
| Taunt | shared guardian_charge | own guardian_taunt | 2D ring + angry emote (stand-in) |
| Shield Bash | shared guardian_charge | own guardian_bash | own |
| Shield Wall | shared guardian_charge | own guardian_wall | defence buff on allies |
| Bulwark | shared guardian_charge | own guardian_bulwark + spirit_guardian | defence buff on the team |
| Dash Strike | shared battle_focus | own flash_step | own |
| Area Slash | shared battle_focus | own great_cleave | own |
| Breaker Strike | shared battle_focus | own cross_cut | own shield_shatter |
| Whirlwind | shared battle_focus | own whirlwind_slash | own |
| Piercing Shot | shared draw_aim | own piercing_arrow | own (last foe), 2D mark on the rest |
| Arrow Volley | shared draw_aim | own fan_shot | hit.weapon_bow on each (stand-in) |
| Snare Arrow | shared draw_aim | own arrow_ring | own + slowed |
| Arrow Rain | shared draw_aim + own rain_warning | own arrow_volley | hit.weapon_bow on each (stand-in) |
| Arcane Barrage | shared arcane_charge | 2D magic orbs (stand-in) | ether_burst (shared) |
| Frost Burst | frost_charge (made for Ice Spear) | own mage_frost_burst | own + slowed frost |
| Arcane Lance | shared arcane_charge | own arcane_ray | own |
| Meteor | own mage_meteor_windup | own meteor_fall | own |
| Mend | shared blessing_charge | own blessing_light | heal |
| Healing Ring | own renewal_charge | own renewal_rain | heal |
| Ward | shared blessing_charge | own healer_ward | warded bubble |
| Sanctuary | shared blessing_charge | own healing_sanctuary | heal |
| Acid Rain | shared alchemist_charge | 2D falling flasks (stand-in) | acid_splat (shared) |
| Squad Tonic | shared alchemist_charge | own alchemist_tonic | attack buff on allies |
| Cursed Flask | shared alchemist_charge | own alchemist_cursed | 2D mark (stand-in) |
| Catalyst Cloud | shared alchemist_charge | own alchemist_catalyst | own |

### 8.1 Effects to build in the VFX library (for the owner; each with lv1-lv3 by weapon tier)

**Built and wired 2026-11-25** (library aa3fd95, ids `skill.<class>_<skill>_charge`, `skill.mage_barrage`,
`skill.alchemist_acid_rain`, `hit.arrow`, `hit.arcane_orb`, `hit.curse`, `hit.taunt_mark`, `burst.hard_hat`,
`burst.second_wind`, `hit.spiked_guard`, `buff.bramble_ward`, `hit.executioner`, `aura.lucky_twig`, `aura.swift_hands`,
`hit.life_siphon`): every skill now charges with its own, at the caster's weapon level (`Skill.Levels`); the table above
is the state before. Lucky Twig and Swift Hands are worn the whole fight (Combat sends a "status" as the wearer joins);
Bramble Ward's thorns are the barrier's status look; Life Siphon flies from the foe struck back into the slime with
its heal; Spiked Guard's thorns are thrown at the attacker; Executioner cuts on the foe.

Charges (on the caster, follow it, about 0.5-1.2 s, cancelled softly as the skill fires; read at the fight camera):
1. `skill.taunt_charge`: the Guardian beats its shield, red pulses swell from it, a crimson ring tightens at its feet.
2. `skill.bash_charge`: the shield pulled back, gold sparks gather on its face, the ground cracks under the back foot.
3. `skill.wall_charge`: hexagon plates of blue light assemble one by one in front of the Guardian.
4. `skill.bulwark_charge` (ultimate, 1.2 s): a gold seal turns under the Guardian, a column of light rises behind it,
   motes fall upward into the shield.
5. `skill.dash_charge`: a crouch, wind lines streaming backward, dust kicked at the feet, the blade's edge glints.
6. `skill.cleave_charge`: the blade raised high, an orange arc of energy traces where it will cut.
7. `skill.breaker_charge`: the blade gathers a heavy dark-red glow, small rocks lift off the ground round it.
8. `skill.whirlwind_charge` (ultimate): wind spirals round the Warrior, faster and faster, dust and leaves caught in it.
9. `skill.pierce_charge`: the bow drawn, a thin white-gold line of light from the arrow's tip to the target.
10. `skill.volley_charge`: three to five ghost arrows of light fan out over the bow.
11. `skill.snare_charge`: green vines curl round the arrow and the bow's limbs.
12. `skill.rain_charge` (ultimate): the Ranger aims at the sky, a circle of arrows of light forms overhead.
13. `skill.barrage_charge`: violet orbs (as many as it strikes) orbit the focus, brightening.
14. `skill.lance_charge`: light drawn into one point before the focus, rays narrowing in, deep violet.
15. `skill.mend_charge`: a small warm sun over the staff, petals of light drifting up.
16. `skill.ward_charge`: a pale blue bubble pattern swirls round the staff's head.
17. `skill.sanctuary_charge` (ultimate): a holy gold-white flower opens slowly on the ground under the Healer.
18. `skill.acid_charge`: the kit shaken, green bubbles boil out of a flask, drops splash on the ground.
19. `skill.tonic_charge`: an orange-red potion glows, warm steam curls up.
20. `skill.curse_charge`: a purple flask, skull-shaped smoke and dark wisps round the hand.
21. `skill.catalyst_charge` (ultimate): several flasks float up and orbit, each glowing a different colour.

Casts and hits:
22. `skill.arcane_barrage`: the orbs of 13 thrown one after another on curving paths (today a 2D orb).
23. `skill.acid_rain`: flasks of glass falling and breaking (today a 2D flask).
24. `hit.arrow`: an arrow stuck in the target, a spray of splinters and a dust puff (Arrow Volley, Arrow Rain, the
    foes Piercing Shot passes through).
25. `hit.arcane_orb`: a violet orb bursting into stars and rings (Arcane Barrage; today ether_burst).
26. `hit.curse`: purple smoke wrapping the foe, a broken-heart rune flickering over it (Cursed Flask).
27. `hit.taunt_mark`: a red exclamation rune pops over each foe pulled, a red ring snaps at its feet (Taunt).

The Head's and Charm's passives (`Config.Classes.Passives`; stand-ins today in `Skill.Traits`):
28. `burst.hard_hat`: a clang, a ring of steel sparks off the slime's top (today forge_strike).
29. `burst.second_wind`: a green whirl of wind climbing the body, a breath of leaves (today deer_mend).
30. `hit.spiked_guard`: thorns spring out toward the attacker, a red spike flash on it (today shard_nova).
31. `buff.bramble_ward`: a shield of woven brambles worn while the barrier holds (today the warded bubble, moth_mend).
32. `hit.executioner`: a dark red slash with a skull glint over a foe under 30% health (today blade_cross).
33. `aura.lucky_twig`, `aura.swift_hands`, `aura.life_siphon`: a faint always-on touch for the three quiet passives
    (four-leaf sparkles, quick white streaks, red drops drawn back to the slime on each blow).
