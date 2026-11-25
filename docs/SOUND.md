# Sound and music (2026-11-25)

The owner's brief: "tôi muốn chất lượng âm thanh chân thực nhất có thể" (the most realistic sound possible), music of
its own for every place, sound for the many skills and attacks, every area and map. He left every choice to Claude.

## 1. Where sounds come from

- **Effects**: Roblox's licensed **Pro Sound Effects** library (creator ProSoundEffects, 7462895450): real field and
  foley recordings, free in any experience. **Music**: Roblox's licensed **APM Music** (APMOfficial, 7462718749) and
  **DistroKid** (DistrokidOfficial, 7135127272) catalogues. Found with `node tools/sound/search.js "<words>" 30 sfx|apm|distrokid`
  (music rows show genre, instruments and the album's mood).
- Never the open store's audio: it is full of sounds ripped from other games.
- What the licensed libraries lack: free sources on the internet (the owner, 2026-11-25), CC0 first (Kenney, Freesound
  CC0, OpenGameArt CC0), uploaded to Roblox; the licence of each file goes in `art/library/INDEX.md`.

## 2. What makes it sound real

1. **Real recordings**, never synth beeps: a sword is a blade recording, a bear a bear.
2. **In the world**: every effect plays from the thing that makes it (a Sound in a part or attachment), so it pans and
   fades with distance (InverseTapered roll-off, heard from `MinDistance` full to `MaxDistance` silent).
3. **The place's acoustics**: `SoundService.AmbientReverb` follows the place (cave echo in a cave, open air on the
   meadows, a stone hall in the Arena).
4. **Never the same twice**: each cue has several takes, played at a random pitch (about ±4 %) and volume (±10 %),
   never the same take twice running.
5. **Layers**: a hit is the swing, then the impact on what it struck; a big skill is charge, release, impact, tail.
6. **A living world**: an ambience bed for every place by day and by night, crossfaded so a loop's seam is never heard,
   with single calls now and then (a bird, an owl, a crow, wind gusts) from a random side; water, fire, mills and crowds
   heard where they are.
7. **Mixing**: music sits under the world; big moments (a Secret hatch, a boss's signature, a crit) duck the music for
   a breath; a light compressor on the master keeps peaks even on phone speakers.

## 3. The mix (SoundGroups under SoundService)

`Master` (compressor) holds `Music`, `Ambience`, `World` (things in the world), `Combat`, `Ui`. Volumes in
`Config.Sound.Groups`.

## 4. Music by place and moment

Highest wins: a **stinger** (one-shot over a ducked track) > **fight** (mega boss > boss > arena > dungeon > camp) >
**place**. Tracks crossfade over `Config.Sound.Music.Fade`; a place plays 2-3 tracks shuffled with a quiet rest between
them (the ambience carries the rest); a fight track loops without rests.

Places: the home village by day / by night, the Goo Market, the Rolling Meadows, the Mushroom Grove, the Ember Terraces,
the Frost Reach, the Heart, each Dungeon map's own theme, the Arena. Picks with their ids: `Config.Sound.Music`.

## 5. Ambience

Per place, a day bed and a night bed (crossfaded with the clock), single calls now and then, and the place's reverb.
Positional loops near the player only: rivers, the Crownfall falls, the sea at the quay, ponds, fountains and wells,
mill wheels, torches and campfires, the forge, the Market's crowd.

## 6. Effects

- **Fights**: a swing by weapon family; a hit by kind (slash, squish, pierce, magic, acid, ice, holy, crit) and a clang
  on a shield; each skill's charge, release and impact by its element; heals, buffs and curses; dodges, knockdowns and
  heavy landings (once a move, never a hop); monster voices by body (beast, shell, stone, bird, wyrm, plant, slime) on
  their roars, windups and signatures; a fight's start, a boss's arrival, victory and defeat.
- **Farm and village**: egg cracks growing with the rarity, the reveal; breeding; feeding; the work stations; selling;
  a building's upgrade (one short reward jingle, the same every time: the owner, 2026-11-26); level ups; the collection book; shop buys; rewards.
- **Screens**: press (kept), a sheet opening and closing, tabs, a refusal, a toast.

## 7. Budgets (cheap phones)

At most `Config.Sound.MaxVoices` one-shots at once (the oldest quiet ones give way); a fight's effects not played past
`Config.Sound.HearRange` studs from the camera; positional loops only within their range, a few at once; every cue a
cooldown so a crowd of slimes never stacks one sound into noise; Sounds made once and reused.

## 8. The cue list (keys of `Config.Sound`)

Takes = how many different recordings a cue gets. Lengths are what to look for.

**Music** (`Music.<key>`, 2-3 full tracks of 90 s or more, never a "30"/"60" edit; real instruments: orchestra,
folk, harp, flute, strings; cozy and magical, never pop, rock, dubstep or vocals):
`village_day` (warm pastoral, light), `village_night` (soft, harp/piano lullaby), `market` (lively folk, a bustling
town), `meadow` (open adventure, hopeful), `mushroom` (mysterious enchanted forest), `ember` (tense, low drums, heat),
`frost` (cold, airy, sparse), `heart` (wonder, majestic, ancient), `dungeon_meadow`, `dungeon_mushroom`,
`dungeon_lava`, `dungeon_ice` (each its map's mood, with more drive), `fight` (light action, a camp or a wave), `boss`
(epic orchestral battle), `mega` (the biggest, choir or full orchestra), `arena` (heroic, competitive).
**Stingers** (`Stingers.<key>`, 1-2 takes, 3-12 s, orchestral): `victory`, `defeat`, `boss_arrive`, `secret`, `dual`,
`level_up`, `jackpot`, `new_slime`.

**Ambience beds** (`Beds.<key>`, 2 takes of 40 s or more, one steady recording, no voices, no music):
`village_day` (birds, light breeze), `village_night` (crickets, frogs), `meadow_day` (open field, birds, wind in grass),
`meadow_night`, `mushroom_day` (deep forest, drips), `mushroom_night` (forest night insects), `ember` (lava bubbling,
low rumble, hot wind), `frost_day` (cold mountain wind), `frost_night` (howling wind), `heart` (wind over a lake),
`market_day` (outdoor market crowd), `market_night` (quiet town at night), `arena` (stadium crowd).
**Calls** (`Calls.<key>`, 4-6 single sounds, 1-5 s): `birds` (one bird call), `owl`, `crow` (raven), `gust` (a wind
gust), `frog`, `forest` (an odd forest creature or creak).
**Places** (`Loops.<key>`, positional loops, 1-2 takes of 20 s or more): `river` (stream), `waterfall`, `sea` (waves on a
shore), `fountain`, `pond` (water lapping), `mill` (wooden wheel creak), `fire` (campfire crackle), `torch` (torch
flame), `forge` (forge fire, bellows), `crowd` (a small crowd cheering on a fight), `flag` (cloth flapping), `portal`
(a magical hum).

**Fights** (`Fx.<key>`, 3-5 takes unless said, short and dry, under 2 s):
- Swings: `swing.sword`, `swing.heavy` (big blade, axe), `swing.shield` (heavy body swing), `bow.draw` (string creak),
  `bow.release` (twang, arrow whiz), `swing.staff` (wooden staff), `cast.focus` (magic whoosh), `throw.kit` (a bottle
  thrown), `swing.body` (a jelly body lunge, no weapon).
- Hits: `hit.slash` (blade into flesh), `hit.squish` (wet jelly slap), `hit.pierce` (arrow thunk), `hit.blunt` (wood or
  body thud), `hit.magic`, `hit.fire`, `hit.ice`, `hit.acid` (sizzle), `hit.holy`, `hit.crit` (a heavy layered punch),
  `hit.guard` (metal shield clang), `hit.stone` (a blow on rock).
- Skills: charges (2-3 s) `charge.arcane`, `charge.fire`, `charge.ice`, `charge.holy`, `charge.acid`, `charge.nature`,
  `charge.dark`, `charge.war` (steel scrape), `charge.guard` (metal clank); releases `release.arcane`, `release.fire`
  (fireball), `release.ice`, `release.holy`, `release.acid` (liquid splash), `release.nature` (roots, wood crack),
  `release.dark`, `release.wind` (whirlwind), `release.volley` (many arrows); impacts `impact.explosion`,
  `impact.ground` (a slam, rocks), `impact.shatter` (ice), `impact.splash`, `impact.meteor` (incoming roar and boom).
- Effects of a skill: `heal` (soft shimmer), `buff` (power up), `curse`, `shield` (a barrier rising), `taunt` (a shield
  banged), `stun` (a daze ring), `slow` (ice creak).
- Motion: `dodge` (cloth whoosh), `fall` (a body falling on earth), `land.heavy` (a heavy landing, rocks).
- Voices (2-4 s): `voice.beast` (boar, bear, bull growls and roars), `voice.big` (mammoth, yeti: huge), `voice.small`
  (fox, hare snarl), `voice.insect` (buzz), `voice.bird` (screech), `voice.stone` (rock grinding), `voice.ice` (ice
  cracking groan), `voice.fire` (flame roar), `voice.plant` (wood creak, leaves), `voice.slime` (wet gurgle),
  `voice.boss` (an enormous roar).
- Flow: `fight.start` (a war drum), `fight.wave` (a horn), `fight.boss` (a deep gong), `fight.squad_fall` (a soft thud),
  `fight.loot` (coins on the ground).

**Farm, village and screens** (`Fx.<key>`, 3-5 takes): `egg.crack` (eggshell cracking), `egg.burst` (a shell bursting),
`hatch.sparkle` (soft magic), `breed` (a soft twinkle), `eat` (munching), `fish.cast` (a rod whipped, line out),
`fish.plop` (a bobber), `fish.reel` (reel clicks), `fish.catch` (a fish splashing out), `dig` (a hoe in soil), `plant`
(soil patted), `water` (a watering can), `harvest` (a vegetable plucked), `chop` (a knife on a board), `sizzle` (a
pan), `train.hit` (a punching bag), `upgrade` (ONE short reward jingle, 1 take, `Steady`: no pitch or volume change, never
music or a work sound with it), `book.open`, `page`,
`buy` (coins and a purse), `chest` (a wooden chest opening), `wheel.tick` (a ratchet click, 1 take), `travel` (a
whoosh), `ui.open` (paper or cloth swish), `ui.close`, `ui.tab`, `ui.denied` (a dull wooden knock), `toast` (a soft pop);
`click` and `coins` are kept.

## 9. The owner's vetoes, carried

- No sound per slime hop, walk or landing (too noisy with many slimes; the original's 12259).
- No death pop: kills are seen, not heard (12288). A fallen squad member keeps its sound (the original's `squadFall`).
- No ambient particle layers is a visual rule; sound beds are not particles.
