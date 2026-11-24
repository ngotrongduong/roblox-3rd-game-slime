# The Breeding House remodelled against its four-side sheet (the owner, 2026-11-19)

Same order and method as the Garden's (`garden-remodel.md`): measured on `views/breeding_views_era1.webp` with a pixel
grid (`tools/map/sheet_grid.py`, every 10 px), then laid half over the Blender elevations at the same studs
(`tools/map/sheet_compare.py`). Heights are over the floor (model y 0.4).

## Inside and yard redesigned for every era, at real size (the owner, 2026-11-24)

The owner: "Ổ trứng có thể sắp xếp trong nhà, máy ấp trứng ở bên ngoài ... thiết kế lại cho phù hợp với từng giai
đoạn, Các công trình phụ trợ, đồ trang trí, cây cối cũng cần được thiết kế thêm để nó đỡ trống ... nâng cấp dần theo
từng level nhỏ".

- 50 Blender pieces, one look an era (`tools/blender/breeding_interior.py`, rows in `Config.LibraryKit`):
  - BreedNest, Incubator, FeedStation, EggCare, SlimeBed, WarmLamp;
  - WaterTrough, EggShelf, NurseryBed, BroodShelter.
- The code-drawn bits are gone: the scoop, broom, bucket, loose hay, nest markers, trail mark, pebbles, the cloud bed
  and the warm field. So are the map's own BirdNest and WaterTrough.
- **In the hall**: the nests in two rows either side of the middle walk (`HALL_NESTS`, z 31 and 39), with the area's
  two nest markers moved with them. Also the egg shelf on the back wall (era 5 before the stone steps, z 41), the warm
  lamp beside the nests, and a nursery bed each side of the door at levels 4 and 8 of an era (era 5: out at the sides).
- **In the yard**: the incubators in the right wing (the era's piece; the part-built one only while meshes load), the
  care props at their slots, and the trough where the map's stood.
- **A level at a time** (`lv`, 1-10 within the era):
  - lv 3: two shade trees (FruitTree{era});
  - lv 5: the brood shelter (grown with the house in eras 3-5, `SHELTER_K`);
  - lv 7: a bench and a 3 m lamp post by the left fence;
  - lv 9: two flower beds.
- **Real size**: every piece has its band in `prop_scale.luau`. LanternPost got a band of its own (2.4-3.5 m). The
  era-5 door statues are now 1.1 m on their pedestals (they were 0.6 m). The era-5 cushion is royal pink (the blue read
  as navy in the hall's shade).
- **Scale-checker**: round 1 raised the lamp post (1.9 m to 2.8 m) and the brood shelter in eras 3-5 (3.6 m to
  4.6 / 4.1 / 3.9 m). Round 2 answered `SCALE OK`.
- **Measured in Edit, not in Play**: the Play datamodels' Studio MCP plugin would not load on 2026-11-24. The
  `prop_scale` / `prop_overlaps` copies built each level on a clone of the area (scratchpad harness), leaving MapWork
  untouched. Result: OVERLAPS 0 and 0 TOO / UNRATED at the 15 levels.
- **Not verified**: slimes walking into the hall to the moved nests (the village brain in Play), a phone view, and the
  owner's eye.

## Era 1 (levels 1 to 10)

Scale: the front's 360 px between the corner posts' outer faces are `hw * 2 + 0.4` (14.4), 0.04 stud a pixel. The
body keeps the owner's depth (11); the sheet's side view is 340 px (13.6) deep. The views disagree a little (the back
is drawn 385 px wide, its gable flatter): the front wins where they differ.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| front | open between two jamb posts (inner face 4.68) on pads 0.8 tall, a corner post beside each (6.0 to 7.2) on a pad 1.05 tall, knee braces from the jamb at 5.36 to the tie at x 2.4 | open between two posts, pads 0.5 | as drawn |
| tie beam | 7.5 to 8.25 on the jambs, its ends on the rafters | 6.6 | as drawn |
| walls | plate 6.6 to 7.0 (`wallH` 7); planks to a rail 1.95 to 2.3, plaster, a middle rail 4.45 to 5.0, braces from the corner posts to the plate | 6.6, plank half walls, plaster | as drawn; `hw` 7.0 (timbers flush 0.2 out) |
| right side | a middle post on a pad, two arched windows at 0.30 and 0.75 of its length | two body windows | our `Window_Lashed` 0.8 at z zc - 2.3 and zc + 2.6, y 3.4 |
| back | a plank door 1.96 x 3.7 with a gold knob between two studs (x 2.5) that run up to the rafters, two windows (x 4.4), tie 6.3 to 7.0, a king post, two struts from its foot to the studs' heads | plaster, door, two body windows | as drawn; `Window_Lashed` 0.8 at x 4.3 |
| gables | rafters at 37 degrees (pitch 0.76), seated on the corner posts; front studs at x 2.75 on the tie | a gable_wall with a rail and struts | as drawn; the apex under the third tier's straw (members cut at 11.3) |
| roof | four tiers of straw like a beehive and the nest: feet 7.2 / 9.1 / 10.9 / 12.0, half widths 8.8 / 7.28 / 5.6 / ~4.6 (front), overhangs 0.9 / 0.4 / -0.6 / -1.45 at the sides | one thatched gable roof | `straw_tier` each; the lower two stop at the rafters, the third runs on across the gables, the fourth closes in a crown at 13.05 (`rise` 6) where the game's nest and egg sit |
| lean-to (feature 3) | on the left wall (+x), 7.3 wide in front, 5.6 at the back; straw in two courses from 4.6 up under the hall's first tier at about 7.2; one window front, two side, one back | 4.6 wide, a part window | 6.4 wide, one post a corner, planks, rail, plaster, plate 4.0 to 4.4; our four windows (0.8) |
| chimney (feature 4) | fieldstone, x hw + 3.9, z the hall's middle, 3.8 wide at the roof stepping to 3.3, a cap stone 11.8 to 12.64, an iron pot to 13.2 | 1.8 wide, at the back | as drawn |
| lanterns | on the jamb posts, glass about 5.6 | on the posts at 3.9 | `WallLantern_Iron` at x 5.34, y 5.2 |
| heart | middle 9.44 | top + rise / 2 | 9.4 |

The code: the `era == 1` branch of `breeding_set` in `tools/blender/landmark_bodies.py`; `LOOKS[1]`, the `era == 1`
hall branch and the lean-to block of `src/server/BreedingHouse.luau`. Ghosts kept inside the model: the corner post and
pad, the jamb post (0.8 wide, its top under the rafter), the side and back walls, the front tie (9 wide), the back
gable at a low rise (2.6, the front one is not made under the model), the lean-to block to 4.0 and its wedge to 6.5,
the chimney (3.2 wide, to 11.8).

### Rivets (landmark-build item 24)

Only in the gables, dark iron (60, 60, 66, Metal), `G.stud` r 0.135 (0.31 in the game at HouseScale 2.3):

- front (truss and closed gable): the studs on the tie beam (x 2.75, y 8.27), the studs' heads on the rafters
  (x 2.75, y 10.37); the open truss adds its king post on the tie (0, 8.27);
- back: the studs on the tie (x 2.5, y 7.05), their heads on the rafters (x 2.5, y 10.56), the king post on the tie
  (0, 7.05), the struts' feet on the king post, one for both (0, 8.25).

None on the corner, jamb or lean-to posts, rails, braces, sills or the lean-to.

### In the game (2026-11-19)

- The straw: at the Garden's fringe the four tiers read as thin slabs beside the sheet's fat rolls; `straw_tier` took
  a `bulge` (2.2 on the lower three, 2.0 on the crown) that swells each tier's face and fringe out of its line.
- The windows: the module never called `b.finish()`, so the preview counted all 12 dark; with it, `Breeding1` in
  `openings.json` holds 12 (the hall's two side and two back windows on both faces, the lean-to's four), cut 8 in
  the body and 4 in the lean-to, none still shut. Play: 12 open, 0 dark at level 10; 8 open at level 1 (no lean-to).
- Uploaded (bodies, truss, gable, lean-to, chimney). Play at levels 1 and 10 in daylight, no error: the open truss at
  level 1; the heart, lanterns, lean-to, chimney and the nest with its egg on the crown at 10
  (`review/breeding-era1-l1-play.jpg`, `-l10-play.jpg`, `-l10-back-play.jpg`). Walked in through the great door;
  the side walls stop a player from inside (14.3 out of the middle) and from outside (16.5).

Still different from the sheet: its front braces are curved, ours straight; its straw is strands, ours a smooth face
with a sawtooth fringe (low poly); the house is 11 deep against the sheet's 13.6 (the owner's depth).

## Era 2 (levels 11 to 20), 2026-11-20

Measured on `views/breeding_views_era2.webp` (2x2: front, left / back, right) and fitted by laying the sheet's quarter
over the Blender elevation at the same studs (`tools/map/sheet_compare.py`; front 26.4 px a stud, back 24.1). The four
views disagree in scale (the stove room 5 to 9.5 wide, the wing 3.4 to 6, the hall's wall 7 to 9.4 high): the overlay
decided, the depth stays the owner's 11. Build: the `era == 2` branch of `breeding_set`; `BreedingBody2`, `BreedingWing2`.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | plaster and coral timber, ONE big front gable, wall plate 7.6, roof pitch 0.75, eaves kicked 1.3 (flare 0.15 to 0.9) | open timber hall, rise 5.4, tiles of the module | `hw` 8.2, `wallH` 7.6, `rise` 6.75; `tile_roof` / `verge_tiles` / `ridge_rolls` (TILE) |
| front | one wide arch (inner half 5.3, spring 4.4, rise 2.0) between coral piers on pads, a ring 0.8 under a tie beam (0.85) cut on the rafters; brown corner posts | open between two posts | as drawn; `FrontWall` colliders for the piers |
| gable | plaster, a main rafter flush under the slab, two studs at x 3.0, the heart on it (centre plate + 1.8) | rail and struts | studs and rafters cut on the underside; iron heads 0.135 at the apex, the studs' feet and heads |
| back | plaster, coral plate, two studs at 2.5, an arched plank door (half 1.25) in a brick ring, a window and sill either side (x 4.8, scale 0.75), two gable windows over flower boxes | plaster, plank door | as drawn, windows are `Window_Square` |
| stove room (+x) | brick base to 2.7 under plaster, pink corner posts, a lean roof of tiles (high end 7.0, falling 0.25), a brick chimney 2.4 wide at hw + 2.5 to 11.8 with a pale cap; the oven in its front, a window in its end | 5.6 wide, front gable, chimney in its corner | 7.2 wide, no gable under the body, the game's oven stays, our window in the end |
| wing (-x, feature 8) | plaster, brown posts, a lean roof (falling 0.3), a square window and sill | round window and flower box | 4.6 wide, `Window_Square`, no flower box |
| lanterns | on the arch's piers, 4.5 up | on the old posts | x 6.0, y 4.5 |

Triangles: body 8,259 (roof 2,263, brick 3,344), wing 802. Rivets: 5 front, 2 back, r 0.135, dark iron, no flag.

Still different from the sheet: the stove roof is lower and gentler than the sheet's (it meets the hall's eave, the
sheet's climbs over it); the sheet's pink diagonal knee braces at the arch are not modelled; the brick is 3,300
triangles (courses of chamfered blocks), the first thing to cut if a phone budget asks.
Then in Studio (2026-11-20): the `Breeding2` openings (8 open, 0 dark; `window_cut` 7 in the body, 1 in the wing, none
shut), both bodies uploaded, seen in Play at levels 11 and 20 (`review/breeding-era2-*.jpg`). Fixed in Play: the back
gable's windows stood under the rafters and behind their flowers (moved in to `hw * 0.28`, the boxes 2 wide at the tie);
the stove room's collider block (flat at 5.2) stood through its lean roof's low end as a brick stripe (4.3 under the
body). Walked in through the arch 13 studs and stopped by both side walls from inside. The level-19 dormers (the owner's
`Dormer_RedRoof`, ladder row 9) stay: from the front and the back they show edge-on as small red shapes.

## Era 3 (levels 21 to 30), 2026-11-22

Measured on `views/breeding_views_era3.webp` (2x2: front, left / back, right; `tools/map/sheet_grid.py`, about 26-28 px
a stud in the front). The owner's note: the sheet "has many nonsense points", so it is built as a building, the way the
Garden's era 3 was (masonry all round, one stone a wall, timber only where the frame is timber and every member
lands on another, windows inside their panels). Build: the `era == 3` branch of `breeding_set`; pieces
`BreedingBody3`, `BreedingRoof3` (levels 21-28), `BreedingStorey3` (29-30). Depth stays the owner's 20..31.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | stone plinth, half-timbered wall, big tiled hip roof, one front gablet, one back twin | era 2 hall | `hw` 8.2 on a Limestone plinth, timber frame above, rise 4.2 (`B_LOOK[3]`), TILE roof (`tile_roof`/`verge_tiles`/`ridge_rolls`) |
| front | wide stone portal, timber frame butts against it | era 2 arch | masonry portal from the ground: inner half 3.8 (sheet 4.1, taken 0.3 narrower so each bay keeps a window panel), spring 4.4, rise 2.5, outer 5.7; block courses stop 0.2 under the roof line |
| great door | leaves | open at every era | open; leaves not built (the sheet has none, open leaves would cover the front windows); floor inside clear |
| turret (+x) | round tower, cone apex level with the hall ridge, chimney | none | eave 10.1 over the floor (first draft was 40 percent too high), cone `tr + 0.8` by 3.2, band, chimney 1.4 moved INSIDE the turret and out through the cone, arched window, banner at 6.4 |
| wing (-x) | gabled lean room, steeper than the hall | lean-to | 5.6 wide, wall 6.0, pitch 1.1, own gable with `Window_Round`, outer wall windows |
| front gablet | heart in the gable | | heart scale 1.1 (the sheet's is larger and crowds the frame) |
| dormers | generic dormers | generic | the body's own hip dormers (`Window_Square` 0.33 on the hip faces); the generic ones are off at era 3 |
| ivy | over the arch (sheet) | balls and flowers on the arch | none over the arch (the owner's veto): `Ivy_Corner` 0.42 on the hall's two front corners beside it; ladder row 27 fixed |

Window positions (module units, scale): front `oursBoth(+-6.5, FLOOR+2.8, front, 0.65)`; back `(+-3.6, ..., 0.7)` and
`(+-6.4, ..., 0.7)`; hall side `(hw, FLOOR+2.8, zc+3.225, 0.75)`; turret arched windows at FLOOR+8 (front and +x);
wing ends `FLOOR+2.6` scale 0.8 and `FLOOR+6.9` round 0.4, outer wall `dz +-2.2` scale 0.8; storey Window_Square 0.5 at
top+2.3 (front x +-2.4 and +-6.45, back x +-5.25 and 0); back gablet `Window_Round` 0.4. Frame Limestone, roof
SmoothPlastic (the era-3 fence shares the colour fields, so it turns Limestone too).

Triangles: body 6,028, roof 3,750, storey 5,248. Rivets (dark iron r 0.135, gable and dormer framing only): every
RIVETS line "ok", no SIZE, DOUBLE or DENSE flag; foot rivets are dropped where they would double the head ones.

Fit (silhouette IoU after the best scale and shift, building mass under the ridge): front 0.900, left 0.805, back 0.904,
right 0.816, mean 0.856. The sheet's left and right views are about 18 px a stud against the front's 22, so those two
are limited by the sheet itself.

Rounds: (1) first draft 0.894 / 0.805 / 0.895 / 0.816; turret too tall, portal too narrow, wing too low, rivets
flagged SIZE and DOUBLE. (2) turret to the sheet scale, AW 3.8, wing pitch and wall, chimney inside the turret, rivets
0.135 and no duplicates: 0.900 / 0.805 / 0.904 / 0.816, renders seen (no gap or poke-through at the wing, turret or
portal). Judge: a fresh subagent could not be started (no Agent tool), so both rounds were self-judged.

Still different from the sheet: the sheet's arch sits off-centre toward the wing and its right bay is 1.4 wide, ours is
symmetric (inferred); no door leaves; heart smaller; the hall is a half-timbered hall on a stone plinth with a stone
portal (ladder row 21 said "the hall in stone").

### In the game (2026-11-23)

First Play round (levels 21 and 30, daylight) showed five faults, all fixed in the body and the module:

- the turret, the portal's surround and the back panel read as smooth plaster: every stone surface now shows its
  blocks as geometry (portal piers and spandrels in 7 courses over the crown, the turret, the chimney);
- no real plinth under the timber: a plinth of two block courses, 1.6 high on the hall and 1.3 on the wing (the side
  window frames start at 1.8), 0.25 proud with a sloped weathered cap, the 0.2 timber sill standing on it;
- a wide smooth panel from the ground to the back gablet: gone; the back door is an arched plank door in a 7-stone
  voussoir ring on two stone jambs, between two posts under a rail; the back gablet narrowed to 2.05 half-width and the
  mid rail raised to FLOOR+4.85 on every wall to clear the keystone;
- an oven mouth (pink hood) at the turret's foot: removed; the turret now has a battered foot (face radius 3.56 at the
  floor, 3.40 under a string course at FLOOR+3.8 to 4.18, 3.04 above) with a lower arched window in it
  (`ours(b.face(tx, FLOOR + 2.6, tz - 3.45, FRONT), 0.7)`);
- a finial on the cone clashing with the chimney: no finial, the chimney is the cone's top.

One stone for the whole house: plinth, portal, turret and chimney share the `Lower` field (Limestone); `Frame` dresses
voussoirs, string courses and bands; the old mauve `Stone` field is not built at era 3 (its row taken out of
`ConfigMeshyKit`).

Openings re-read at levels 28 and 30 (`openings.json` `Breeding3` 36, `BreedingRoof3` 26, `BreedingStorey3` 33); the
bodies re-cut (no `STILL SHUT`) and uploaded: `BreedingBody3` 11,354 triangles, `BreedingRoof3` 6,154, `BreedingStorey3`
7,991. Play at 21 and 30: every piece present, no Breeding error in the console. Walked in from 28 out (front wall at
13) to 1.2 inside; the side wall stops the player from inside at 18.3 across, the back wall from outside at 13.1 deep.
Shots: `review/breeding-era3-l21-front.jpg`, `-l21-back.jpg`, `-l30-front.jpg`. Not seen: a phone; the egg drum on the
roof at level 30 is the shared part-built one of every era (not remodelled here).

### The owner's note: windows and the heart balanced (2026-11-23)

"nhà ấp trứng phải căn chỉnh lại vị trí các cửa sổ và emblem cho cân đối". Measured on straight shots in Play (FOV 22
from 150 out, 9 for the gable) against the body's own numbers:

- Every arched window of the ground storey stood low, its frame on the sill (y FLOOR+2.8 in a panel from the sill's
  top, FLOOR+1.8, to the mid rail, FLOOR+4.85), and the front two leaned on their corner posts (x 6.5 in a bay from the
  portal's masonry, 5.3, to the corner post, 7.3). Now each is in the middle of its panel, all one size (0.62): front
  x 6.3, back 3.375 and 6.25 (bays 2.05 to 4.7 and 5.2 to 7.3), the right wall's at zc + 3.225, all at FLOOR+3.3; the
  wing's at FLOOR+3.0 (its panel 1.5 to 4.55 over the floor) and its outer wall's at dz 2.1 (bays 0.25 to 3.95).
- The storey's front had two bays of 4.8 and two of 2.2 (its posts stand under the gablet's at 5.2), and its windows
  at top+2.3 ran into the lintel (top+2.9). A stud each side at 2.6 now makes three equal bays of 2.2 a side, a window
  in the middle of each (x 1.3, 3.9, 6.5, y top+1.85); the back's at 0 and 4.8 (its outer bays 2.0 to 7.6).
- The heart (scale 1.1, centre 1.9 over the gablet's tie) was wider than the gablet at its own top: its lobes lay over
  the rafters. Now scale 0.9, centre 1.6 over the wall's top: its tip 0.35 over the tie, its lobes 0.26 inside the
  rafters.
- The back gablet's round window sat under its apex; now at the middle of the circle its tie and rafters hold (y2 +
  1.35).

Openings read again (`Breeding3` 38, `BreedingStorey3` 35), the bodies re-cut (no `STILL SHUT`; storey 8,117
triangles) and uploaded. Seen in Play at 21 (front, back) and 30 (front, the gable close): every window in the middle
of its panel, the heart inside the gablet. No Breeding error in the console. Shots: `review/breeding-era3-l21-front.jpg`,
`-l21-back.jpg`, `-l30-front.jpg`, `-l30-gable.jpg`.

## Era 4 (levels 31 to 40), 2026-11-23

Built as a building from `views/breeding_views_era4.webp` (front top-left, left top-right, back bottom-left, right
bottom-right; `breeding4()` in `tools/blender/landmark_bodies.py`). The steel and glass hatchery: a hall 16 wide and 11
deep (z 20 to 31) of mint glass between steel posts on a red brick plinth (top h 1.0), head beam at h 5.4, a glass
barrel vault to a crest of 8.2 (the egg's dome is the module's); ONE great front arch (half 3.8, spring 2.5, rise 2.6)
under a steel ring with two gold bells; a plank door in a ring on the back; three arched bay windows a side; the stone
room outside the left wall (x 8 to 11.2, z 25 to 29.7, top h 3.8) under a straw hood, a stone chimney behind it (top
9.4); the goo tank's brick foot (4.2 square) with a riveted steel drum round the game's glass, top 8.0. Sizes are the
front view's scale (hall 16 for 380 px); the vault's rise and the room's depth are inferred (the views share no scale).

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| frame | posts at every corner, head beam, ring, rails | part posts, wings | `Beam` by rank (25): beam and ring main, rails, posts, braces thinnest; members meet (22), rivets on the running timber's middle line (24) |
| rivets | gold on the sheet | iron | `Iron` slot painted gold (236,186,84), not merged into `Gold`; the audit's NOT-IRON flag fires on every face by design |
| glass | mint walls and vault | part panes | `Wall`, 0.15 transparency in the game; side walls are glass-coloured ghost colliders |
| brick plinth, room, chimney | red brick, cream room, grey stone chimney | part slabs, a wing | `Lower`, `Frame`, `Stone`; straw hood `Roof`; brown planks `Shutters` (door, arch liner) |
| wings, stack, oven mouth | none | built | not built (the sheet has none); dormers dropped |
| pipes, tanks | copper from tank to dome | an arc over the vault to the incubators | see below |

Module (`BreedingHouse.luau`): `LOOKS[4]` wallH 5.4, rise 2.8, straw roof, cream frame, brown shutters; slot `Iron`
is gold; lamps on the ring's legs (x +-4.15); heart at top + 1.7 on the front glass (scale 1.55 kept); egg drum 1.6
over the crest with six lit windows (the +-x ones left out, the pipes enter there). Windows to open: the stone room's
three (`Window_Arch`, scale 0.75): front (9.6, 2.9, z 25), outer side (x 11.2, z 26.15), back (9.6, z 29.7); key
`Breeding4` in `openings.json` must be regenerated. The hall's glass walls have none (the steel frames are the sheet's
windows, in the body).

Copper pipes (the owner's rules, 2026-11-23): each runs between two real ports, ends in a collar, straight, square
elbows.
- Run A, main (r 0.3, from level 37): starts inside the first tank's top flange (13.4, 7.9, 23.0) with a gold collar,
  straight up to y crest + 0.95, level in z to the egg's axis (z 25.5), level in -x on a rack post at x 8.2 (on the
  head beam, gold saddle) into the egg drum's +x side, collar at the drum's radius.
- Run B, branch (r 0.24, from level 39): the second, smaller tank (x -13.4, z 23.0, brick foot, steel cap, neck and
  flange) top flange (-13.4, 6.95, 23.0), up, level in z to z 25.5, level in +x on a rack post at x -8.2 into the
  drum's -x side, collar.
The old run over the vault and down to the incubators' pad is dropped for this era (its wing no longer exists).

Absurd points: the sheet's pipes arc over the glass (kept straight on racks); the vault is a stack of domes (built as
one barrel, the egg dome on top); gold rivets drawn everywhere (placed where timbers cross, at most about 6 a side).

Triangles: body 9,186 (Beam 4,172, Stone 1,588, Iron 980, Wall 732, Lower 564, Frame 496, Gold 356, Shutters 204,
Roof 94). Audit: no DENSE, DOUBLE or SIZE; NOT-IRON on every face (expected, gold).

Still differs: the straw hood is a thin slab, no smoke on the chimney, one window on the room's outer side (the sheet
two), the vault is one barrel not tiered domes, masonry is courses not single bricks.

In the game (2026-11-23): `BreedingBody4` uploaded, the windows read with the body on (`openings.json` `Breeding4`, 3),
cut and uploaded again: 2 of 3 open, the room's outer side window (x 11.2, z 26.15) stays shut, `window_cut` found a
solid mass behind it. Seen in Play at level 40, front and both sides (`review/breeding-era4-l40-*.jpg`): the two pipes
rise from the tanks' tops, cross on their posts and end in collars on the egg dome's drum. Not seen: a phone, 31-39.

## Era 5 (levels 41 to 50), 2026-11-23

Sheet `views/breeding_views_era5.webp` (2 x 2: front, left / back, right), each quarter gridded every 10 px
(`tools/map/sheet_grid.py`). Scale: the back's 684 px between its corner pilasters are the hall's 24.4 studs, **28 px a
stud** (the left view's 302 px give 10.8 deep, the module's 11 kept); heights from each view's ground line (front and
left y 455, back and right y 955). Builder `breeding5()` in `tools/blender/landmark_bodies.py`, called from
`breeding_set(5)` as `breeding4()` is for era 4 (the old inline marble hall, its wings and round tower are gone); it uses
the capital's moulds (`cl_pilaster`, `cl_entablature`) and `arch_core`, `ring_band`, `courses`.

### Measured (drawn / before / new)

| What | Drawn | Before (body + parts) | New |
| --- | --- | --- | --- |
| Hall | 24.4 x 10.8, one block with wings in its face | hall 19.2 + two wings 5.4 + portico 2 | 24.4 x 11 (`hw` 12.2), one block |
| Plinth | 0.9 | 0.95 | 0.9, cap to 1.05 |
| Entablature | 6.0 to 6.4, attic to 7.2, cap 7.7 | 9.2 to 10.5 | 5.7 to 7.05 all round, attic parapet to 7.55, cap 7.7 (the deck: `wallH` 7.3, `rise` 0) |
| Great arch | half 3.86, crown 5.5 | portico of four columns | half 3.85, spring 3.85, crown 5.35, archivolt (gold edge) to 5.68 |
| Pilasters | frontispiece pair x 5.35, wings 10.0, corners 11.75 | wing pilasters | front 4.2 (imposts), 5.35 (1.2 wide), 10.0, 11.75; back 5.6, 11.75; sides z 20.45, 26.9, 30.55 |
| Pediment | base 7.0, apex 10.2, half 5.65 | tiled gable to 14.1 | marble, base 7.05, apex 10.9, half 6.4, roof 0.6 deep, gold rakes and balls |
| Front windows | 2.7 x 4.0 at x 7.7 to 8.3, y 1.3 to 5.3 | 2 a wing, parts | ours 1.0 x 1.4 at x +-7.78, y 3.3 |
| Side windows | big in the front bay, small in the back | none | big 1.0 x 1.4 at z 23.68; small 0.62 x 1.0 at z 28.7 (-x only: the tower stands at +x) |
| Back | door 2.6 x 3.7, six windows 1.3 x 2.5 | plank door, 2 windows | brown plank door (half 1.3, head to 3.7) in a marble surround, gold keystone; ours 0.56 x 0.95 at x +-3.5, 7.35, 10.0, y 2.85 |
| Tower | square base to 5.6, round shaft to 12.6, at the +x back | round tower 15.5 beside a wing | base 4.2 x 4.0 (x 12.2 to 16.4, z 27.5 to 31.5) to 5.6, shaft r 1.55 to 1.4 to 11.3, two gold bands, cap and pot to 13.15 |
| Drum | 7.7 to 9.8 on the deck | 3.6 to 6 over a gable | the module's, crest 7.7 to 9.9, 25 adds gold half columns |
| Wing domes | r 2.4 at x 7.9 | r 2.15 on the wings | r 2.2 at x +-7.9, z 23, 0.75 of the kit's height, blue glass |
| Heart | 3.8 wide, 5.75 to 8.8 | 1.2 on a pediment | 1.2 (2.7 wide) at y 8.4 inside the tympanum; laurels (22) 0.6 at 8.25 |

### The sheet's absurd points, and what is built instead (item 29)

- The heart and its laurels hang below the pediment over the frieze, onto the arch: built clear inside the tympanum,
  the pediment raised to 10.9 so it holds a heart of 2.7 (the sheet's 3.8 would not fit clear).
- The views disagree on the tower: front at the +x corner, left view behind the back wall, back view at the corner. It
  stands outside the +x side at the back (the plot's footprint ends at z 31.5), so it hides that side's small window.
- The side views draw different depths (302 and 392 px): the left one and the module's 11 are kept.
- No rivets (marble and gold). The smoke is not built (no smoke in the module).

### What the module does (`BreedingHouse.luau`, era 5)

- `LOOKS[5]`: hw 12.2, wallH 7.3, rise 0; shutters brown (176, 112, 58, Wood); roof (the domes) Glass. `bodied` asks for
  `BreedingBody5_Wall` (era 5 has no roof field).
- Ghosts: `FrontWall` piers and `archWall`, `SideWall`, `BackWall`, `Tower` (base box, shaft cylinder); a visible floor.
  The portico, columns, entablature, gable, wings, balustrades, cone, oven mouth and banner went. No dormers (era 4's
  vault had none either).
- Lanterns on the frontispiece pilasters (x +-5.35, y 4.3). Statues (23) at x +-5.35, urns (21) at x +-10.9.
- Pipes (17, 19): a goo tank on a marble foot each side (x +-14, z 23), gold cap, neck, flange; a gold pipe (r 0.26) up
  from the flange to y 8.8, level in z to the egg's axis (25.5), level over the side's parapet on a saddle (x +-10.9,
  on the deck) into the drum's side through a gold collar, where its lit window is left out. The old run over the
  front and down to the incubators is dropped.

### Windows (ours, `Window_Palace`)

Both faces: front x +-7.78 y 3.3 (1.0 x 1.4); sides x +-12.2 z 23.68 y 3.3 (1.0 x 1.4); -x side z 28.7 y 2.9 (0.62 x
1.0); back x +-3.5, +-7.35, +-10 y 2.85 (0.56 x 0.95). One face: the tower's front (14.3, 2.9, z 27.5) and outer side
(x 16.4, z 29.5), 0.55 x 0.95, on its solid base (dark). 22 openings written to `openings.json` as `Breeding5` for the
build (22 of 22 cut), to be replaced by the Studio read.

### Numbers

BreedingBody5: 9,168 triangles (Stone 1,404, Wall 1,484, Beam 3,872, Gold 2,336, Shutters 72); RIVETS none. Config rows:
`BreedingBody5_Stone`, `_Wall`, `_Beam`, `_Gold`, `_Shutters` (`mesh = 0` until the upload); `_Roof` and `_Glass`
removed.

### Rounds

1. First build, 8,192: the front overlay (`sheet_compare.py`, 28 / 24.2 px a stud) matched the hall's width, the arch,
   the entablature and the pilasters; the pediment stands 0.7 over the drawn apex (on purpose, for the heart); the tower
   2 studs further out than drawn.
2. Openings written, walls cut: 9,168.

Still differs: the tower further out than drawn and behind the side not the back; the heart smaller; no smoke; the
egg dome is the module's egg, taller than the sheet's flat dome. Seen in Play at level 50, front and back
(`review/breeding-era5-l50-*.jpg`), walked in through the arch; not seen on a phone.
