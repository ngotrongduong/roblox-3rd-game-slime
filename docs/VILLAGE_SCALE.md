# The village scale (owner, 2026-10-30)

"Double the total area of the player's village, double each activity area, rearrange the buildings so
they have airier space that fits the slimes' size." Slimes got stuck between nests, a trough and a fence
(`docs/play/owner-2026-10-29/stuck-breeding-*`). This file is the standard; the numbers live in
`Config.Map`, the geometry in `src/shared/Layout.luau`, the checks in `tests/spec/layout.luau`.

## 1. The standard slime

| | studs | source |
|---|---|---|
| height at scale 1 | 3 (`Map.SlimeHeight`) | `Config.VillageClient.BodyHeight` |
| width at scale 1 | 3.5 (`Map.SlimeWidth`) | measured body bulge (orchestrator's figure; re-measure in MapWork in phase E) |
| baby | x0.62 (`Farm.BabyScale`) | |
| path agent radius | 1 + 0.8 x scale | `Village.PathMinRadius`, `PathRadiusPerScale` |

Design for an adult at scale 1.3 (about 4.5 wide) so big slimes still fit.

## 2. Clearances (all from the slime width S = 3.5)

(The village props are spread over the bigger plot: path lamps and flowers at fixed fractions of each path,
the tree ring every half cell along the fence, the campfire corner's seats and trees on a wider ring.)

| rule | studs | why |
|---|---|---|
| `PathWidth` (inner plot paths) | 6 | the owner's own width (2026-10-30: 14 and 8 were too wide); slimes pass on the lawn beside it (design note, not a rule) |
| `MainPathWidth` (gate road) | 6 | the same |
| `PlazaRadius` | 16 | the round plaza paving (was 15) |
| `RingRoadWidth` | 24 (was 18) | valley traffic |
| `WorkFront` | 7 | free ground (2 S) in front of every work place, nest, incubator, trough, bin, seat, door, upgrade pad |
| `PropGap` | 7 | least gap between two props, or a prop and the fence: two slimes pass |
| `TurnRadius` | 7 | open corner where a path turns / meets a fence |
| `PlotLane` | 40 | least open lane between neighbouring rim footprints |
| nest / incubator ring | 5 all round | a parent walks round it to lay / carry |

## 3. The new numbers

| | old | new | factor |
|---|---|---|---|
| `PlotSize` | 160 | 228 | x1.425 side, x2.03 area |
| cell (one area) | 53.3 | 76 | x2.03 area |
| `RimRadius` | 360 | 500 | neighbour centres 342 apart, open lane >= 50 (test) |
| gate radius | 280 | 386 | |
| `RingRoadRadius` / width | 258 / 18 | 356 / 24 | 18 to the gates, 10 to the Wild Garden |
| `WildRadius` | 240 | 334 | x1.39, same proportion as the rim |
| `HeartRadius` | 46 | 64 | |
| `DuelRingDistance` / radius | 78 / 14 | 108 / 14 | ring size is an arena, kept |
| `FloorRadius` | 490 | 690 | plot corners at 661 |
| `HillOuterRadius` / height | 600 / 70 | 830 / 80 | hill band 140 wide |
| Market | 200 x 160 | unchanged | it is not the player's village; lane to plots 1 and 8 checked |

The whole valley grows by about x1.39, so its look and proportions stay; walking gate to Heart grows from
234 to 322 studs (quick travel covers it).

### The plot's 3x3 grid (cell 76)

Same arrangement as now (`Layout.PlotAreas`): back row fishing, pantry, garden; middle kitchen, meadow
(plaza), breeding; front training, gate, hatchery; all areas face the plaza. Inside every cell the usable
square is about 62 x 62 (was ~40 x 40). Paths run from the plaza to each area's entrance (6 wide), the
gate road too. The plaza (meadow cell) is a round paving of radius 16 with the fountain in the middle.

## 4. Inventory of what changes

Rule: **models keep their present size**; only their positions spread. Each stage module places props in
its area's own frame with hand-typed offsets; those offsets are re-laid for a 62-stud usable square,
following §2 (every interactive object gets `WorkFront` free, `PropGap` between props). A plain x1.425
multiply is the starting point, then hand fixes where props must stay grouped (a bench at its table, a rod
rack at the dock).

Runtime (`src/server`):
- `VillageStages.luau`: `HALF = 80` typed by hand -> `Config.Map.PlotSize / 2`; plaza, paths, fence posts.
- `VillageWalls.luau`, `VillageFountain.luau`, `GateArch.luau`: fence line and gate at the new half size;
  the fence gets more post/segment clones (shared meshes), not longer meshes.
- `AreaStages`, `PondStages`, `GardenStages` (shared with the food agent's `GardenPlots`: coordinate),
  `PantryStages`, `KitchenStages`, `TrainingStages`, `BreedingStages`: every hand-placed offset per level
  1..10, the remodels at 4, 7, 10.
- `WorkProps.luau`, `UpgradePads.luau`, `Spots.luau`: work spots, pads, seat spots re-placed with the props.
- `src/client/Village.client.luau` reads only `Layout`; no change.

Saved place (MapWork, `tools/map/*.luau`), re-run in this order after the code change:
1. `build_terrain` (valley floor, hills, ring road, Wild Garden at the new radii; all terrain is lost and rebuilt).
2. `build_greybox` (plot ground, Market, Duel Rings), `build_village`.
3. `stud_floor` (stud texture floor per plot), `pond_water_l1`.
4. `build_*_l1` per area (fishing, pantry, garden, kitchen, breeding, training).
5. `replace_fences`, `replace_props`, `replace_greybox_trees`, `dress_plot_kit`, `dress_plot_nature`,
   `polish_plot`, `tidy_plot` (dressing and the owner kit trees are re-placed: positions lost, models kept).
6. `fix_rocks`, `fix_zfight`, `lighting_storybook` (unchanged), then the scans.
7. Kit export of any re-spaced prop group; owner Ctrl+S.

Risks: the owner must Ctrl+S MapWork after each phase; StreamingEnabled with a 1660-stud valley (check
the stream radius covers a whole plot: plot diagonal 322); terrain rebuild time; the food agent edits the
garden at the same time. The play-test save is in memory, so no player data is at stake.

**Between phase A and B the code and the saved place disagree** (plots, gates and Spots move to the new
radii while the saved terrain and plot sit at the old ones): do not publish phase A alone.

## 5. Build plan

- **A** (done): `Config.Map` numbers, `Layout.cellSize`, layout tests (rim lanes by separating axis,
  doubled area, paths sized to the slime).
- **B** MapWork ground: terrain, stud floor, paths at `PathWidth`/`MainPathWidth`, fence, gate, pond water,
  dressing; screenshots from the plaza and from above; Ctrl+S.
- **C** one area at a time (breeding first: the owner's complaint, then garden, hatchery, kitchen, pantry,
  fishing, training): re-space stages and props, screenshots at levels 1/21/41, `probe_pads`,
  `probe_seats`, `scan_zfight`, `scan_rocks` green.
- **D** valley: Market on the new rim, ring road, Wild Garden quarters, Heart, Duel Rings, hills.
- **E** `probe_paths` all green, play test with 20 slimes per plot: nobody stuck for 2 minutes in
  breeding and garden; re-measure the slime width.

## 6. The second scale-up: houses sized from the fishing pier (owner, 2026-11-17)

His rules, in his order: the fishing pier (6 x 24.7) is the standard and keeps its size; a house BODY (not its
silos, chimneys, towers) is at least 1.5 pier lengths wide (37) and one pier length deep (25); the lakeside house
is the reference, the other houses about its size, the Granary is the central building and larger; the pond's
water grows to 3 times its AREA (x1.73 across); every plot grows with its house ("do not cram it into the old
space"); judge sizes from above with all six side by side. Rule 4's "models keep their present size" no longer
holds for the six landmark houses.

How the houses grow (the owner approved these sizes from the line-up, 2026-11-17: "Được, làm tiếp"; in the
code since, seen in the Edit line-up `tools/map/lineup_preview.luau` with `tools/map/lineup_spec.txt`):

1. Deeper halls in the modules' own `LOOKS.depth` (done, in the code): Boathouse 10.4, Training Hall 13.2,
   Breeding House 11, Garden 10.
2. The house group scaled K times round its front-centre foot (`Model:ScaleTo`); yards, fences, gates and the
   pier are not scaled:

| Landmark | K | split z / pivot (x, z) | house group at L50, K applied (wide x deep) | body (wide x deep) |
|---|---|---|---|---|
| Granary | 2.2 | all / (0, 0) | 115 x 66 with wing and silos | about 53 x 40 |
| Kitchen | 1.45 | all / (0, -5) | 83 x 29 | about 41 x 25 |
| Garden | 2.6 | 17 / (0, 18.5) | 99 x 35 | about 37 x 26 |
| Breeding House | 2.3 | 19 / (4, 20) | 111 x 33 | about 44 x 25 |
| Training Hall | 1.9 | 16.5 / (0, 17.4) | 74 x 30 | about 43 x 25 |
| Boathouse | 2.45 | 21 / (-2, 24.4) | 81 x 44 with the lighthouse | about 41 x 25 |

**One K a era (the owner, 2026-11-23: "những toà nhà cùng cấp có kích thước tương đối đồng đều với nhau, những toà
nhà cấp cao hơn thì to hơn một chút").** The table above was one K for all five eras; the line-up of all six at levels
10 to 50 (`tools/map/lineup_preview.luau`, one row an era) showed the Granary at L50 2.3 times the Training Hall, and
some houses smaller at a later era. Measured on the Blender bodies (width x depth x the height of the house over its
footprint), `Config.Village.HouseScale` is now five Ks a house, so the cube root of w x d x h is about 38, 40.5, 43,
45.5 and 48 studs at eras 1 to 5 for every house, the Granary 1.15 times that, every body still 37 wide and 25 deep:

| Landmark | K, eras 1-5 | body at L50 (w x d x h) |
|---|---|---|
| Granary | 1.69 1.38 1.51 1.44 1.57 | 64 x 44 x 58 |
| Kitchen | 0.99 1.06 1.01 1.32 1.07 | 59 x 46 x 40 |
| Garden | 2.94 2.9 3.1 3.02 3.02 | 64 x 38 x 45 |
| Breeding House | 2.36 2.23 2.13 2.74 2.55 | 76 x 34 x 45 |
| Training Hall | 2.12 2.32 2.29 2.67 2.54 | 64 x 43 x 39 |
| Boathouse | 2.47 2.64 2.93 3.38 3.36 | 61 x 50 x 38 |

`Architecture.houseScale(name, era)` reads it; without an era it gives the largest, which the fences, yards and
footprints are laid round. Grown so, the Boathouse's back, its lighthouse and goo tank stood up to 9 studs through
the plot's fence at eras 4 and 5. The owner chose a bigger plot, but the plot cannot grow without the world's roads:
the Village Lane passes 1.5 studs from Reedbank's fence (v4) and 5 from Westmeadow's (v2), measured on
`WorldPlan.Roads`, so a bigger plot means building the valley's terrain and roads again. Instead the Boathouse's back
stays where it stands at K 2.45 (`Config.Village.Pond.BoathouseHold`) and a bigger era grows forward, towards the pond
and the plot's middle: its area stands in the plot's corner with its back to the fences' corner, so that keeps it off
both fences. Measured in Play, the outermost piece stands 3 to 13 studs inside the fence at levels 30, 40 and 50.
Shots: `docs/areas/village-v2/review/sizes-*.jpg`.

In the code (2026-11-17):

- K is `Config.Village.HouseScale`. Each landmark module builds at its drawn size (`raise`), then
  `Architecture.grow` takes its new children at or behind the split into a temporary Model, `ScaleTo(K)` round
  the pivot, and puts them back (an area's model stays flat). `Architecture.grown` maps a drawn point to where it
  ends up; each `footprint` is the grown box (`Architecture.grownBox`). Studs keep their size (surface studs and
  materials tile in world space).
- The plot: `Config.Map.PlotSize` 390 (a cell of 130), `WorldPlan.Village.PadRadius` 290, `GateOut` 232.
  `Layout.PlotAreas` is unchanged: the Granary stays in the back-centre cell, at the head of the gate-plaza axis
  (that is its "central" place; the middle cell stays the plaza and meadow).
- The villages moved: 390-stud plots need 600 between two villages and the Home Vale is some 900 deep, so they
  stand in two tiers round the hub (`WorldPlan.Villages`); the lane runs through two new junctions, West Cross
  and East Cross, and Bramble Way bends north of Hillfoot. Tests: no road through a plot, every pad dry land.
  `Config.World.Packs.FarStuds` 2420 to 2394 (read from the play test's "zombies: ... the farthest F studs" line).
- A corner cell closes to the fence's corner behind it, so a grown house there is pulled toward the plot's middle:
  `Config.Map.AreaPull` (fishing 60, garden 12; `Layout.plotAreaFacing`).
- The pond: `Config.Village.Pond` (`Lobes`, `Grow`: circles in the fishing area's own x, z, radius), read by
  `PondStages` and by `tools/map` (`stud_floor`, `pond_water_l1`, `prepare_plots`). Level 1 is 3.04 times the old
  water area (measured); the old three lobes keep the front bank the pier and the fishing places stand on, the new
  water lies behind them. The pier keeps 6 x 24.7 and is restyled per era (`PondStages` `DOCK`, `dockParts`).
- The saved place followed without being built again: `tools/map/regrid_plot.luau` moves the hand-built village to
  the new frames (its header has the order: then `stud_floor`, `pond_water_l1`, `tidy_plot`, `prepare_plots`).

The yards (the owner's four notes on the level-50 top-down, 2026-11-17: garden soil bigger with more beds by
upgrade, the training ground out to both sides of the hall, the picnic tables on behind, the breeding yard out to
both sides with the incubators inside the fence):

- **A fenced landmark builds its fence at its OWN size round the GROWN lot.** `WX, ZB = Architecture.grown(name,
  pivotX, pivotZ, halfWidth, backZ)` are the fence's half width and back; the runs and corner posts are parented
  after `local from = #m:GetChildren()` and kept out of `grow` with `Architecture.keep(m, from, had)`. `X.fence()`
  returns that box and the `*Stages` module lays the yard's floor to it. A piece that joins a grown part to an
  unscaled one (the breeding pipe's run to the incubators' pad) is laid at grown coordinates and kept the same way.

| Yard | Fence (area's x, z) | What fills it |
|---|---|---|
| Garden | x -46.8..46.8, z -12..44.5 | soil over the whole fenced box at every level (the owner: "cho cả khu này thành màu đất"), 2 beds, then 4 from era 2, 12 apart (`Config.Village.GardenYard`; his word: "khoảng 4 garden bed thôi"), 20 / 40 crop plots; from era 2 the work yard (tool shed, machines) on the tower's side and the seat (bench, lamp, two flower beds) on the other, the rest of the soil open (`garden-ladder.md`) |
| Training | x -35.72..35.72, z -16.4..38.3 | floor and kerbs to the fence, also beside the hall; the stations along the side fences (16.92 further out), the middle open |
| Kitchen | (no fence) terrace back to z 17.5 from level 27 | four parasol tables past the wing (`TERRACE_BACK`) |
| Breeding | x -44.3..52.3, z -19..43 | floor to the fence both sides; four incubators in two rows inside, on the -x side; the +x wing is open play space |

Seen in the MapWork play test at level 50 from above and from the side (garden also at 10 and 20, kitchen at 30,
breeding at 40). Not seen on a phone; part counts and the food balance of 60 crop plots not measured.

Still open: `VillageStages` / `VillageWalls` hand-typed offsets, `Config.Pads.Spots` and `Guide.HomeShare` were not
re-checked against the 390 plot (the log warns "village path failed: flowers > player - using plaza route");
`AreaStages`' generic BreedingL1 entry still has the old pen box (unused: `AreaUpgrade` sends BreedingL1 to
`BreedingStages`).

**A fenced yard has ONE ground, edge to edge** (the owner on the garden, 2026-11-17: "tại sao nửa đằng sau ... lại
để màu xanh?"): no lawn inside a landmark's fence, at any level; the floor follows `X.fence()`, not the house.

## 7. The village's own ground plan: roads and farm land (owner, 2026-11-24)

The owner approved the site plan ("Làm theo đề xuất", "Ok, dựng đi"). Numbers in `Config.VillagePlan`
(`src/shared/ConfigVillagePlan.luau`), geometry in `shared/VillagePlan` (tested in `tests/spec/village_plan.luau`).

- **Roads** (`tools/map/lay_roads.luau`, run once in MapWork, 2766 tiles): an avenue 4.2 m wide from the gate to the
  plaza, a ring road 3.5 m wide round the square (radius 58), a 2.8 m lane from the ring (or the plaza) to each
  landmark's front, and the hamlet's lane to the campfire. The plaza grows 2.5 studs an era. Lamps and planters line
  the lanes (`VillageStages.besidePath`).
- **Farm land** (`src/server/VillageFarm.luau`), one new thing a level in era 1, all of it from each later era's first
  level in that era's look: L6 the pasture's three paddocks (9.8 x 26 m) and gates, L7 troughs, hay and the brook, L8
  a slime shelter in each, L9 the orchard (two rows of fruit trees), L10 the field.
- **The field** is growing vegetables, not fruit on the ground (the owner, 2026-11-24: "nó phải là cây rau trồng chứ
  sao lại có quả cà chua nằm trên đất"): five raised soil beds over dark furrows, two lines of plants on each, carrots
  (root in the bed, 0.35 m of leaves) and cabbages (0.4 m). The kit's Tomato4, Corn4 and Pumpkin4 are lying fruit and
  are not used.
- Real sizes (the scale-checker's round 1 grew the hay, the shelter and the low troughs): trough 0.6-0.8 m, hay stack
  1.9 m, shelter about 4.7 m wide and high, fruit tree 4.7-5.7 m. Props in a zone are kept out (`VillageFarm.zones`).
- **The keepers' cottages** (phase 2, the owner approved `docs/areas/village-v2/cottage-ref-sheet.jpg`): three round
  the campfire, facing it, at levels 1, 3 and 5 of era 1 and all three from each later era (`Config.VillagePlan
  .Cottages`). Walls 8 x 10 m, ridge 9 m, door 2.4 m, chimney 10.5 m: about half a landmark's height. Built in
  Blender from the landmarks' own builders (`tools/blender/hamlet_cottage.py` imports `landmark_bodies.py`: thatch,
  tiles, windows, timber ranks, era-4 pipes, era-5 pilasters), after the owner asked why the first version did not
  follow the old buildings' structure. Triangles 3.8k-8.8k a body (era 5 the most).
- **The water tower**, the village's landmark (the owner: "Làm tháp nước đi", then approved
  `docs/areas/village-v2/watertower-ref-sheet.jpg`): behind the pasture's shelters at plot (-56, -58), facing the gate,
  from level 2 (`Config.VillagePlan.WaterTower`). 13.0 m high, a 4.3 x 4.0 m tank on an 8 m frame, a 5 m footing, a
  ladder on its left and a copper pipe to a tap over a stone basin on its right; era 3 a stone tower with a 2.4 m door.
  WaterTower1-5 built with the landmarks' builders (`tools/blender/village_watertower.py`), 3.9k-7.1k triangles.
- **The civic buildings** (the owner approved `docs/areas/village-v2/{townhall,inn,bandstand,forge}-ref-sheet.jpg`,
  then their Blender bodies `tools/blender/village_*.py`; `src/server/VillageCivic.luau`): each just outside the ring
  road in a gap between two landmarks' L50 yards, its front turned to the plaza (`Config.VillagePlan`: plot x, z, yaw,
  level). Town Hall 17 m (beside the gate avenue, the orchard and field moved back a row), Inn 12 m, Forge 8.5 m,
  Bandstand 7.5 m (floor 0.8 m, four 0.2 m steps). They wear the landmarks' era looks (`Granary.look`), matte;
  chimneys are masonry of their own (dark stone or red brick). An invisible solid keeps players and slimes out; door
  pots 0.9 m, a bench, a lamp 3 m, a shade tree half the house's height (6 m at least).
