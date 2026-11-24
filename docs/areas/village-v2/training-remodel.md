# The Training Hall remodelled against its four-side sheet (the owner, 2026-11-19)

Same method as the Breeding House's (`breeding-remodel.md`): measured on `views/training_views_era1.webp` with a pixel
grid (`tools/map/sheet_grid.py`, every 10 px), then laid half over Blender elevations of the body, gable, lookout and
cabin rendered together at 30 px a stud (`tools/map/sheet_compare.py`). Heights are over the floor (model y 0.4).

## The yard and the inside, redesigned at real size (the owner, 2026-11-24)

Ten Blender kinds in five eras (`tools/blender/training_interior.py`, rows `art/models/granary/blender/training_rows.txt`),
worn by `TrainingStages` through `BreedingStages.wear`. Each era wears its own materials: rustic timber and straw,
painted cottage, brick and iron, slime-tech steel with goo, then marble and gold.

| Piece | Real size (m) | Where (ground frame, studs) | From |
|---|---|---|---|
| TrainDummy | 1.9 tall, arms 1.6 | (0, 7.8), target to the gate | every level |
| ArcheryButt | 1.9 tall, face 1.2 | (13, 6.5) turned 30° to the third spot | every level |
| PunchBag | 2.4 frame, bag 1.0 | (-9.1, 7.15), over the second spot | every level |
| Bleacher | 4.0 wide, top seat 1.3 | in the hall, left, before the back wall (`HALL_IN`) | every level |
| HallRack ×2 | 2.1 tall, 1.8 wide | in the hall, one on each side wall, facing in | every level |
| StrengthRig / AgilityRig / RestStation / GearStand | 1.0-2.6 tall | the four side stations (`SLOT_AT`), on pads sized to them | levels 2-5 of the era |
| FruitTree ×2 | 3.9-4.7 | front corners (±32, -6) | level 3 |
| GearShed | 3.2 ridge, door 2.1 | beside the hall (40, 30) | level 5 |
| bench and lamp | 0.9 / 3.1 | beside the shed | level 7 |
| planters ×2 | 0.6 | along the front fence (±25, -13.5) | level 9 |

The positions inside the hall were found by probing its Blender body for the free floor, which stands further in than
its ghost walls. The kit's ArcheryTarget and WeaponRack, and the code-drawn dummy and equipment, are gone. Checked:
prop_overlaps 0 and prop_scale ok at 15 levels in Edit, plus the scale-checker.

## Era 1 (levels 1 to 10)

Scale: the front's 470 px between the corner pads' outer faces (x 52 to 522, middle 287) are `hw * 2 + 0.4` (20.4),
0.0434 stud a pixel, used for every height on all four views (the tie, plate and apex agree within 0.3 on them). The
body keeps the owner's depth (13.2); the side views are drawn 490 px (21.3 studs) long, so lengths along a side are
taken as fractions of it. The back is drawn narrower (437.5 px): its widths are fractions of its half width.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| front | open between two jamb posts (inner face 7.3 to 7.7) on pads 1.0 tall, a corner post beside each to the outer face 10.2 | open between two posts on pads 0.5 | jambs 7.5 to 9.0, corner posts 9.0 to 10.2, all pads 1.0 |
| knee braces | from the jamb at 4.4 to the tie at x 4.6 to 5.8 | one brace a post | jamb at 4.4 to the tie at 5.2 |
| tie beam | 6.8 to 7.6 (front and back alike), its ends on the rafters | 6.2 | as drawn |
| walls | side plate top 6.4; sill 0.17 to 1.0; vertical planks; a middle post on its pad; braces from the corner posts (at 4.3) and the middle post up to the plate, heads 0.155 and 0.37 of the length from the ends | 6.2, plank half wall, ten bays | `wallH` 6.4, plate 5.6 to 6.4, sill to 0.9, planks; braces from 4.0 (under the deeper plate), heads 1.25 and 1.74 in |
| side windows | two a side at 0.27 and 0.73 of the length, middle 4.15 high, frame 2.0 x 2.9 | body windows in the middle bays | our `Window_Lashed` 0.75 at zc -3.14 and +3.14, y 4.15, both side walls, both faces |
| back | plank door in a frame (jambs 1.33 to 2.25, head 4.35 to 5.1), ring knocker; two windows at x -5.5 / 5.1, middle 3.8; a brace from each corner post (5.1) to the tie (x 6.3) | door, two body windows, plank gable | as drawn; `Window_Lashed` 0.8 at x 5.3, y 3.8 |
| gables | rafters 34 degrees (pitch 0.67) seated on the corner posts, apex top 13.2 to 13.6; front struts from the tie at 2.3 to the rafters at 3.8; back struts 2.4 to 4.7, the vent's studs at 1.55, vent 8.57 to 11.4 with four louvres | steep gable_wall | as drawn; members cut at 12.8 under the third tier |
| emblem | disc middle 10.0, 5.3 across | top + rise * 0.46 | shield face at 10.0 (the module's shield, radius unchanged) |
| roof | three tiers of fat straw: feet 6.3 / 10.4 / 12.6, half widths 11.0 / 9.0 / 6.9, crown 15.3; at the sides overhang 1.2 / 0.5 / about 0 | one thatched gable | `straw_tier` each, `bulge` 2; the lower two stop at the rafters, the third runs across the gables and closes in a crown |
| lookout (level 9) | beside the right wall, legs 6.2 apart at the foot and 5.0 under the deck, bands 3.8-4.7 and 8.8-9.7, an X in every bay, deck 13.3 to 14.3, 6.1 wide | 3.8-wide braced stand at the eaves, a ladder | as drawn at x -14.6, z 20.7 (clear of the straw); no ladder (the sheet has none) |
| lantern room (level 10) | four posts on the deck, a glowing lantern 2 wide, cap 7.9 wide from 16.0 to 19.5 in two tiers, a turned finial to 21.8 | a plank cabin with two windows under the kit's thatch cap | `TrainingCabin1`: posts, a lit lantern with its cross bars, a ring beam, two straw tiers, the finial; the game's flag mast stands up through its knob (capTop 21.6) |
| lanterns | on the jamb posts, glass about 4.9 | on the posts at 3.9 | `WallLantern_Iron` at x 8.25, y 4.6 |

### Timber ranks (the owner, 2026-11-19: "trông nó quá phẳng")

Every timber centred at n -0.125 so the steps show on both faces of a truss; depth out of the wall / through a truss:

- main (tie beams, plates, sills, rafters): 0.8 wide, n -0.6 to 0.35 (0.95 deep), the proudest face;
- posts, studs, king posts: n -0.458 to 0.207 (0.7); studs and king post 0.6 wide (0.75), corner and jamb posts their own;
- mid rails (the door's head, the vent's rails): n -0.505 to 0.255 (0.8);
- braces, struts, knee braces: 0.48 wide (0.6), n -0.36 to 0.11 (0.5).

### Rivets (landmark-build item 24)

Only in the gables, dark iron (60, 60, 66, Metal), `G.stud` r 0.163 (0.31 in the game at HouseScale 1.9), on the main
timbers' face:

- front truss (levels 1 to 6): the king post on the tie (0, 7.6), the struts' heads on the rafters (+-4.02, 10.62);
- front closed gable: the struts' heads on the rafters (+-4.02, 10.62);
- back: the studs on the tie (+-1.55, 7.6), the studs' heads on the rafters (+-1.77, 12.12), the struts' heads on the
  rafters (+-4.92, 10.01).

None on the corner, jamb or middle posts, sills, plates, braces, the door frame or the tower.

### In the game (2026-11-19)

`TrainingBody1`, `TrainingTruss1`, `TrainingGable1`, `TrainingLookout1`, `TrainingCabin1` uploaded, their rows set by
`tools/kit/rows_to_config.py`. Play in daylight: level 10 counts 12 windows open and 1 dark (the lantern room's own
glass, which is a lamp, not a window); level 1 counts 12 open, 0 dark. Walked in from 34 out to the hall's middle, and
the side wall stops the player from inside (17.4 across) and from outside (19.5 across). No Training errors in the
console. Shots: `review/training-era1-l1-play.jpg`, `-l10-play.jpg`, `-l10-back-play.jpg`. Not seen: a phone.

Still different from the sheet: the tower stands 5.5 further out than drawn (the sheet puts it over the hall's right
corner, which its other views contradict; out here its legs clear the straw); the straw is a smooth face with a
sawtooth fringe, not strands; the house is 13.2 deep against the side view's 21.3 (the owner's depth); the sheet's gold
bolts everywhere are not our standard.

## Era 2 (levels 11 to 20), 2026-11-20

Sheet `docs/areas/village-v2/views/training_views_era2.webp` (2x2: front, left / back, right). Measured with
`tools/map/sheet_compare.py` overlays and pixel grids (front 0.0417 stud a pixel, ground 568, centre x 297; the back's
own centre is 1.7 studs off the front's: the door's and the windows' mean; the side is drawn longer than the owner's
13.2 depth, so side positions are fractions of its length). Builder: `training_set(2)` in
`tools/blender/landmark_bodies.py` (`TrainingBody2`, `TrainingTower2`, `TrainingTall2`).

Measured: wall top 7.5 (wallH 7.1, was 6.8), ridge roll 14.7, eave tip 7.6 at x 11.5, tie 7.1 to 7.95, rails 5.4 to
6.1, side posts at +-2.3 and corners, side windows 1.65 wide and 3.2 high from y 2.0, three a side at +-4.4; back door
2.8 wide and 4.4 high, windows at +-5.8 (1.7 wide, 2.8 high), gable window at y 9.9, posts at +-3.3; tower band 13.2 to
14.1, lantern storey to 16.2, eave 16.4, apex 19, finial 21.2.

| What | Drawing | Game before | New |
|---|---|---|---|
| Roof | red barrel tiles, pitch 0.62 | clay tiles part roof | `tile_roof` / `verge_tiles` / `ridge_rolls` (TILE), ridge 14.7 |
| Front | wide arch, jamb posts, ring, tie | two posts under a tie | arch 7.2 half wide to 6.8, blue ring, jambs on pads, tie |
| Gables | rafters, studs, crest | closed boards | two main rafters flush, studs cut on them, 5 front and 7 back iron rivets |
| Sides | three arched windows, rail, posts | boards, 2 windows | plaster, plate, sill, rail, posts at +-2.3, three `Window_Arch` (0.61 x 1.2) |
| Back | arched plank door, two windows, gable window | plank door | plank door in a blue ring (4.4 high), `Window_Arch` at +-5.8 and in the gable |
| Tower | tapering square tower, lit windows, tiled pyramid | cone / pyramid, H 11.2 / 14.2 | frustum shaft, legs, rail, band, lantern storey, tiled pyramid; H 13.7 / 16.7 |

Module (`src/server/TrainingHall.luau`): era 2 `wallH` 7.1, `rise` 7.0, roof SmoothPlastic; under the body the ghost
gable is 2.6 high (over 0.5), `FrontWall` colliders at the piers (7.2 to hw), lanterns at x +-8.5, crest centre at
top + 2.3; `archWin` / `archBoth` (`Window_Arch`, sash `L.board`, frame `L.beam`, trim gold): sides 0.61 x 1.2 x 0.61
at y 3.6 and z +-4.4 (not the right wall's first bay: the tower stands there), back 0.65 x 1.05 at +-5.8, gable 0.63 x
0.85 at y 9.86; tower: a set of one 0.6 x 0.78 and two slits 0.25 x 0.72 at H - 1.6 on the front, and from level 19
(with the gallery) on the outer side, the hall side and the back too; a lower one 0.55 x 0.8 at y 5.4 on the outer face;
`ConeRoof_Finial` at the apex; the body wears the tiles, so no cone or pyramid is built.

Triangles: body 4,9xx, tower 1,268, tall tower 1,268 (the Breeding House's body is 8,347). Rivets (audit `ok`): front
(0, 13.88) (+-3.8, 11.52) (+-3.8, 7.53); back (0, 13.88) (0, 13.28) (0, 11.10) (+-3.3, 11.83) (+-3.3, 7.30).

Rounds: 1 front and tower overlays (outline of the roof, tie and arch meet the sheet; tower band and eave within 0.3);
2 back overlay (the door, windows and posts re-fitted after finding the back's centre). Not measured: a numeric IoU.

Still different from the sheet: the tower stands 2 studs further out than drawn (the sheet puts it over the hall's
right corner); the great door is open, the sheet draws two closed wooden leaves; the sheet's tile courses are rounder;
the pyramid's hips are plain rolls; the side's length against the owner's 13.2 depth.

### In the game (2026-11-20)

The three bodies uploaded FIRST (their rows were `mesh = 0`, so `bodied` was false and the openings run placed no
window), then the openings read at level 20 (`openings.json` `Training2`: 29 windows), the bodies re-cut and uploaded
again. Fixed in Play: the sash was Neon glass (now `L.board`, the glass is `Window_Arch_Glass`); the frames in the
stone colour read as masonry (now the era's blue timber, as the sheet); the tower's lit windows faced the hall and
were hidden behind it (now the front set, and at level 19 every face, plus the lower one on the outer face). The
hall's side, back and gable windows are seen through; the tower's stand on its solid mass and stay dark by design.
Seen at levels 11 and 20 (front, side, back, top: the roof whole, no shell through it) and walked in from 26 out to 12
inside; the walls stop the player at 18.5 across from inside, at 20.6 from outside, the back wall at 23.5 deep. Shots:
`review/training-era2-l20-front.jpg`, `-l20-side.jpg`, `-l20-back.jpg`, `-l20-top.jpg`, `-l11.jpg`. Not seen: a phone.

## Era 3 (levels 21 to 30), 2026-11-23

Sheet `docs/areas/village-v2/views/training_views_era3.webp` (2x2: front, left / back, right), lined every 10 px with
`tools/map/sheet_grid.py`. Front: ground y 465, centre x 408, 27.5 px a stud (the corner blocks' outer faces, 87 and 725,
are the hall's 2 x 11.6); the back's ground is 979 and its centre 468; the sides are drawn at the front's scale (plinth
28 px). Heights below are over the floor (module y = 0.4 + h). Builder: the `era == 3` branch of `training_set` in
`tools/blender/landmark_bodies.py`; pieces `TrainingBody3` (the stone storey, levels 21-30), `TrainingRoof3` (the roof
on it, 21-28), `TrainingStorey3` (a timber storey under the same roof, 29-30), `TrainingTower3` / `TrainingTall3`.

Built as a building, not as the sheet (landmark-build item 29). The sheet's absurd points and what is built instead:

- (a) timber posts run down through the side and back stone to the plinth, rails lie across stone: the ground storey is
  masonry on all four sides (block courses as geometry over one plinth course, a stone cornice at its top); at levels
  21-28 the timber is only in the two gables, each standing on its tie on the cornice; at 29-30 (the ladder's "a floor
  taller") the sheet's timber band becomes a real half-timbered storey on a sill on the cornice: posts on the sill,
  rails and braces between posts, the plate as its head. Chosen because the ladder already lifts the roof by a storey at
  29, and the stone-to-the-eaves storey of 21-28 reads as the sheet's mass from every side.
- (b) merlons stand on and behind the roof slopes and ridge: none there. Crenellations only on the two corner towers
  (the module's level-26 battlements, on a real parapet over corbels) and on the round turret's parapet (level 30).
- (c) the shield overlaps the arch's crown: it stays in the gable, centred 2.6 over the tie, clear of the ring.
- (d) the round turret: block courses from its plinth course up, corbels, a parapet; its windows in their own surrounds
  on its own front, outer and back faces (the old ones faced the hall wall). It stands against the right side wall (gap
  0, was 0.6), engaged as the sheet's right view draws it; the sheet's front puts it over the hall's corner, which its
  other views contradict (as at eras 1 and 2).
- (e) one plinth course of the same stone all round, the corner towers and the turret too.
- the sheet's timber posts inside the arch and on its piers: none (the arch stays open stone).

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| plinth | one course of big blocks, 0 to 1.0 | a course at the back only | one course 1.0 high, 0.25 proud, `Stone` (the plinth tone) all round |
| walls | coursed blocks to 5.4 (sides), timber band to 7.2 | smooth wall, quoins, string course | block courses (`Lower`) 1.0 to 6.9 in 6 rows, cornice (`Frame`) 6.9 to 7.3, back quoins |
| arch | inner half 5.5, spring 4.3, inner crown 5.9, ring to 7.1 | half 8.1, spring 3.4, rise 3.2 | half 5.4, spring 4.0, rise 1.9, a ring of 13 voussoirs 1.0 deep (outer crown 6.9), keystone; piers of big blocks to the towers |
| corner towers | x 7.3 to 11.6, 2.4 deep, corbels 5.4-5.9, parapet 6.0-6.9, merlons to 7.7 | shoulders 2 wide, cap at wallH + 0.5 | x 7.3 to 11.6, z HZ - 1.8 to HZ, blocks to 5.4, corbels 5.4-5.9, parapet 5.9-6.85; merlons 6.85-7.7 from 26 (module) |
| corner tower windows | arched, x 9.0, 2.1 to 4.4 | none | `Window_Arch` 0.8 x 0.95 at x 9.45, y 3.3, front face only (solid mass: dark) |
| side windows | arched, 1.7 wide, sill 2.0, top 4.3, stone surround | the body's own | `Window_Arch` 0.95 x 1.15 at zc +-3.3, y 3.4, both faces (the right wall's front one is behind the turret) |
| back | arched plank door 2.4 wide to 4.0, ring to 4.8; windows at +-4.9 | plank door, four body windows | door half 1.15, spring 2.9, ring 0.5; `Window_Arch` 0.95 x 1.15 at x +-5.6, y 3.4 |
| roof | red tiles, ridge 12.9, eave 7.6, pitch about 0.53 | `gable_roof` slabs | TILE (`tile_roof`, `verge_tiles`, `ridge_rolls`), rise 4.95 / 11 (round 3: 5.6 stood 0.9 over the sheet), eave 0.5 out; the front slope stops at the corner towers' backs; shield radius 1.8 (was 2) to fit under the rafters |
| gables | tie 7.0-7.3, posts +-3.4, king post, rail, braces, shield | `gable_wall` | tie on the cornice, two rafters flush under the slab, king post, posts at +-3.8, a rail 2.2 up, a brace each side from the tie to the post; rivets at the gable joints only |
| storey (29-30) | (the timber band of the sides) | plaster storey, `timbers()` | 3.4 high: sill on the cornice, plate, a post every bay, `Window_Square` 0.6 in the window bays, braces in the others |
| turret | r 2.45, corbels 11.0-11.7, parapet 11.9-13.2, cone to 15.7 | courses, gallery | r 2.7, blocks, corbels H - 1.5 to H - 0.9, parapet to H + 0.45 (H 12.6, tall 16.2), merlons at 30, the module's cone standing on the core inside the parapet (base H + 0.45, 3.0 up, tall 4.2; no neck) |
| colours | stone 205 185 188, dressing, plinth darker | Cobblestone | the Look's colours; `lower`, `stone`, `frame` Limestone (the blocks are modelled) |

Triangles: TrainingBody3 6,468 (was 5,168), TrainingRoof3 2,060 (916), TrainingStorey3 3,404 (2,528), TrainingTower3
2,328 (352), TrainingTall3 3,028 (1,512). Eras 1, 2, 4, 5 unchanged.

Rounds (orthographic renders at 30 px a stud over the sheet, silhouette IoU after the best shift of up to 30 px; set L =
Body3 + Roof3 + Tower3, set H = Body3 + Storey3 + Tall3; self-judged, no fresh judge agent was available):
1 first draft, body 8,276 and tower 3,272 triangles: chamfers off corbels and quoins, blocks 2.3 long. 2 window holes
and ring gaps fitted. 3 L mean 0.658: roof 0.9 too high, rise 5.6 to 4.95. 4 cone on the parapet: L front 0.655, left
0.747, back 0.640, right 0.638, mean 0.670; H mean 0.598 (the extra storey and the tall turret are not drawn). What
still differs: the turret stands against the right wall (the sheet's front draws it over the corner, its side views
against the wall); the sheet's back and sides are drawn at other widths, which caps the IoU there.

### In the game (2026-11-23)

Openings read at levels 28 (`TrainingRoof3`, `TrainingTower3`: 16) and 30 (`TrainingStorey3`, `TrainingTall3`: 31),
35 in the union under `Training3`; the bodies cut through them (Body3 14, Storey3 12; the corner towers and the turret
are solid masses, their windows dark), no window STILL SHUT. The five bodies uploaded; the config rows follow the
build (Body3 gained `Board` and `Iron`, lost `Glass` and `Shutters`; Roof3 and Storey3 are `Wall`, `Beam`, `Roof`,
`Iron`). Seen in Play at level 21 (front, back) and 30 (front, back, the side, the front corner): the arch open stone,
the shield in the gable clear of the arch and the rafters, merlons only on the towers and the turret, the storey's
square windows in the middle of their bays. Walked in from 40 out to the hall's middle, then stopped at the turret
wall's inner face (19.3 from the middle). From straight at the right side the storey's middle window stands half
behind the turret (the sheet's turret against that wall), hidden from the front corner where players stand. Shots
`review/training-era3-*.jpg`.

## Era 4 (levels 31 to 40), 2026-11-23

Sheet `docs/areas/village-v2/views/training_views_era4.webp` (2x2: front, left / back, right), lined with
`tools/map/sheet_grid.py`: 26.9 px a stud, ground y 462, the hall 22.8 wide. Measured over the floor (module y = 0.4 + h):
wall top 6.6, plinth 1.0, vault crest 10.9-11.2, the front fan's ring centre 8.7 (radius about 3.0), the arch's inner
half 7.9 / spring 4.2 / crown 6.2, lanterns at x +-9.3 h 3.8, side windows glass h 2.1-4.6, back door about 3.2 wide to
h 5.2. Builder: `training4()` (called from the `era == 4` branch of `training_set`) in `tools/blender/landmark_bodies.py`;
the pieces are `TrainingBody4` (the hall, 31-40), `TrainingTower4` / `TrainingTall4` (unchanged). Footprint kept: half
width 11.4, depth 13.2 (the sheet's side views draw a hall about 20 deep, which the village's plot cannot take); wallH 6.0
to 6.7 and rise 8.4 to 4.6 (the sheet's vault is low and wide).

Built as a building, not as the sheet (landmark-build item 29). The sheet's absurd points and what is built instead:

- (a) the round tower overlaps the hall's corner on the front view and stands clear on the others: it stays the module's,
  0.5 off the left wall, with a pipe across the gap.
- (b) the copper pipes arc roof to roof over the glass, and one ends in the air at the tower's foot: two pipes, each from
  a real port to a real port (below).
- (c) the vault is tiered domes: one glass barrel on the head beams, ribs and purlins over it.
- (d) gold rivets cover every edge: placed at crossings only, on the running member's middle line (item 24), 8 on the
  front, 8 on the back, 2 on each side, 8 on the vault; the audit's NOT-IRON is the point (the `Iron` slot is gold).
- (e) beams stand on stone blocks drawn as a flat panel: stone courses of single blocks as geometry on one plinth course.

Steel by rank (item 25, `RANK_FACE`): the head beam, the arch ring and the end ribs proudest (0.42 out), the plinth band
next (0.34), pilasters and corner posts behind (0.26), the vault's ribs between, purlins and glazing bars thinner,
the fan's spokes thinnest. Every member lands on the one it meets: the pilasters end under the head beam and on the
plinth band, the corner post is one a corner and both walls run into it, the arch ring's legs stand on the plinth band, the
head beam is cut to the ring.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| plinth | one course, 0 to 1.0 | slate foot walls to 2.4 | one stone course 1.0 high all round, a steel band on it to 1.35 |
| walls | dark blocks, iron bands, pilasters | glass above 2.4 | block courses 1.35 to 5.8, a head beam 5.8 to 6.7, two pilasters a side, one pilaster between each pair of back windows and either side of the door |
| front | one great open arch, ring about 0.7, timber inside | ring on piers, lunette struts | arch half 7.7, spring 4.4, rise 1.9, ring 0.7 (`Frame`) on legs, a timber liner (`Shutters`) in it; front walls beside it in courses; arch stays open and walkable |
| fan | half-round fanlight over a shield in a round ring | lunette bars | a ring (radius 2.8, 0.5 wide) at h 8.3 on two posts landing on the head beam, the lower half only in front (the shield is the module's, radius 2.1); spokes in the back's |
| vault | glass barrel in riveted ribs | glass slab, 4 ribs | 24-segment glass shell, 4 ribs between the end ribs, 7 purlins, glazing bars mid-bay |
| back | plank door in a steel arch, arched windows either side | slab wall | door half 1.4, spring 3.8, rise 1.4, ring 0.4, two boards, a gold ring handle; four windows at x +-4.3 and +-8.2 |
| colours | dark stone, grey steel, mint glass, gold rivets | as the Look | `Lower` / `Stone` / `Beam` / `Frame` the Look's greys; `Iron` gold (236, 186, 84) in `Metal` |

### What the module does (`TrainingHall.luau`)

`LOOKS[4]` wallH 6.7, rise 4.6. The hall branch is the Training Hall's era-3 way: a plain slab for each wall (the walls a
player walks against, ghost colliders under the body), the front walls beside the arch (x 8.4 to 11.4), the lamps at
x +-9.4, y 3.8 on the front, the battlement on the body's pier caps (from 11), the shield in the fan ring at y 8.7 over the
floor (radius 2.1). Our windows (`Window_Arch`, 1.05 x 1.4, centre h 3.5): the right side at z 19.97, 24 and 28.03, the left
side at 24 and 28.03 (its front bay stands behind the tower: none), on both faces, the back at x +-4.3 and +-8.2 on both faces. The
back wall is whole: `window_cut` opens them. The `Iron` slot wears the era's gold. Old parts (side glass, posts, rivets,
fan) are gone.

Pipes (each pipe's two ends and run; collars where it enters a wall):

- MAIN, r 0.4, copper: from the tower's solid wall at z 20.04 (below its tank, y 9.4) straight in +x across the 0.5 gap
  to the steel boss on the vault's second rib (x -10.9, y 8.8 to 10, z 20.04): tower wall port to roof-rib boss. It feeds
  the hall's glasshouse.
- BRANCH, r 0.28, copper: from the tower's wall at z 21.0, y 3.8, straight into the hall's left wall (x -11.5) in its
  blank front bay: tower port to hall wall port. It brings the tank's goo to the hall.

Neither touches a dome's tip, a finial, a curve's edge or a glass pane.

### Numbers

Triangles: TrainingBody4 8,196 (was 3,200 about), per slot Stone 2,172, Wall 480, Lower 1,232, Beam 2,496, Gold 120,
Board 88, Frame 652, Shutters 396, Iron 560. Rivet audit: only NOT-IRON (gold on purpose), no SIZE, DOUBLE or DENSE
flag on any face. The rows in `ConfigMeshyKit.luau` are `mesh = 0` until the owner imports the nine slots; the old
`TrainingBody4` entry is gone from `village_ids.json`, so the shell parts show until then.

Round 1 (renders, self-judged, no fresh judge agent available): front, back, left and the corner view read as the sheet:
the great arch open, the fan ring, the glass barrel in steel ribs, the back door in its arch. Round 2 found no change
worth a second build. What still differs: the sheet's pilaster and rivet density (the audit caps it), the green tint of
the glass (the game's), the side views' depth (13.2 here), the tower overlapping the hall's corner, the tiered domes.

Checks (2026-11-23): `check.ps1` CHECK OK (855 tests); `types.ps1 src/server` 8 findings, the known ones in Dungeon,
ArenaFight and ArenaBots.

In the game (2026-11-23, the orchestrator): the end grids' rail now runs from inside the fan's post or ring into the end
rib's band and the mullions up into it (they stopped 0.3 and 0.1 short: the owner's note on the Kitchen, "những thanh này
nó đâu có giao nhau?"); `openings.json` `Training4` 18 openings (9 windows, both faces), the body re-cut (18 of 18
opened, 9,006 triangles), uploaded, seen in Play at level 40 (`review/training-era4-l40-front.jpg`, `-back.jpg`). Not
seen: a phone, levels 31-39.

### The owner's note: closer to the sheet, the emblem (2026-11-23)

"training hall chưa đúng với bản vẽ cho lắm, hãy kiểm tra lại và hiệu chỉnh cho đúng, emblem cũng chưa được tinh chỉnh, có
chỗ bị lêch, kích thước cũng to quá cỡ so với phần mái trên". Measured on the front sheet against the game:
- **The crown.** The sheet's raised fanlight over each end was missing: now a steel ring (`crown`, centre about 11.3 over
  the floor) with a glazed half, a sill bar and five radial bars; full ring at the front, upper half at the back. The
  end grids' posts run up into it.
- **The emblem.** Era 4's shield 2.8, then 2, now 1.7: its wide riveted steel ring (1.28) a little narrower than the
  crown ring, its top at the crown's sill so the glazed half shows whole, its foot just over the great arch's ring
  (centre 9.3). The glow is a thin line (1.05, was 1.1/1.22, read as a thick neon ring). The shield sits ON its glow
  disc (it stood 0.2 out and the disc's face showed behind it as a green band from aside), the stack 0.5 in front of
  the face (0.7 left a gap), the shield half as deep.
- **No battlements** (not on the sheet); **riveted steel windows** (`Window_Riveted`, scale 1.15 x 1.6, middle 3.9 over
  the floor) in place of stone voussoirs; the vault in **seven bays** (6 ribs between the end ribs, was 4) as the side
  view draws; the steel darker (lower 92, beam 108, frame 98 grey; it read beige).

Openings re-read (18, Window_Riveted), the body re-cut (18 of 18, 9,774 triangles, the rivet audit clean), uploaded,
seen in Play at level 40: `review/training-era4-l40-front.jpg`, `-quarter.jpg`, `-back.jpg`. Checks: CHECK OK (855),
types 8 known findings. Still differs: the tower overlapping the hall's corner, the hall's depth, rivet density.

The owner's next note (2026-11-23, a picture of the two crowns): "Nối 2 phần vòm cong bên trên mái thành một mái vòm
nhỏ". The crowns are now joined by a small glass barrel along the crest (the lantern, `training4`): a steel curb each
side at the crowns' feet (CY) along the main ribs, six lantern ribs standing over the six main ribs, a ridge and two
purlins running into the crown rings (the crowns stay the proudest), a gold rivet on each rib's back at the ridge.
Body 11,026 triangles, the rivet audit clean, uploaded, seen in Play at level 40 (`review/training-era4-l40-quarter.jpg`,
`-side.jpg`).

## Era 5 (levels 41 to 50), 2026-11-23

Sheet `views/training_views_era5.webp` (2 x 2: front, left / back, right), gridded every 10 px (`tools/map/sheet_grid.py`).
Scale: the front's and the back's 676 px between the hall's ends are its 21.8 studs, **31 px a stud**; heights from each
view's ground line (front and left y 460, back and right y 960). Builder `training5()` (body) and `training5_vault()`
(the two roof pieces) in `tools/blender/landmark_bodies.py`, called from `training_set(5)` as `training4()` is for era 4
(the old inline marble hall, its arcade wings, tiled gable roof and 17-stud tower are gone); it uses the capital's
moulds (`cl_pilaster`, `cl_entablature` with its blocks 2 apart, `cl_column`, `cl_balustrade`) and `arch_core`,
`ring_band`, `courses`.

### Measured (drawn / before / new)

| What | Drawn | Before (body + parts) | New |
| --- | --- | --- | --- |
| Hall | 21.8 wide, side 15.3 deep | hall 18.4 + two wings 3.2 | 21.8 x 13.2 (`hw` 10.9; the module's depth kept) |
| Plinth | 0.8 | 0.95 | 0.8, cap to 0.95 |
| Entablature | 5.0 to 5.6, balustrade to 5.9 | 8.6 to 9.9 | 4.9 to 6.25, balustrade to 7.25 (`wallH` 5.85) |
| Great arch | half 2.8, crown 4.5 | none (columns before a wall) | half 2.6, spring 3.3, crown 4.5, archivolt (gold edge) to 4.85 |
| Portico | four columns r 0.6 at 1.9, 3.65, -5.0, -6.8 (off centre) | four columns r 0.75 across the hall | x +-3.2, +-4.75, r 0.55, 1.15 before the wall, on two plinth blocks; entablature to the wall |
| Pediment | base 6.1, apex 10.25, half 6.6 | tiled gable over the hall | marble, base 6.25, apex 11.0, half 5.85, face 1.9 before the wall, gold rakes and balls |
| Front arcades | 2 arches + 1 (the tower hides the second) | one arch a wing | arches half 0.8, spring 3.55, at x 6.7, 8.75 and -6.7 (-8.75 solid behind the tower), 0.8 deep |
| Side arcades | 3 arches, a window bay at the back | panels | half 1.058 at z +2.36, +4.92, +7.49 from the front (-x: the first solid), window bay at +11.1 |
| Back | door 2.1 x 3.1, four windows 1.2 x 2.1, pilasters | plank door, 4 windows | double door (half 1.05, head to 3.35) in a marble surround, gold keystone and plates; pilasters +-2.4, +-6.0, +-10.45 |
| Vault | low barrel, rounded ends, top 8.9 | glass barrel on wings | blue tiles, half 9.9, spring 6.25, rise 2.9 (top 9.15), half-ellipsoid ends 2.6 long |
| Tower | r 2.1 at the -x front corner, shaft to 7.8, belvedere to 10.3, dome to 13.6 | r 2.8 beside a wing, to 17.4 | r 2.25 at (-10.9, z +1.0), shaft to 7.75; belvedere (24) 2.5 tall, dome (25) r 2.35 |
| Shield | 2.75 wide, 5.8 to 9.0, laurels 7.9 wide | 3.4 over the old gable | sr 1.28 (ring r 1.46) at y 7.95 inside the tympanum; laurels (22) 0.6 = 3.2 x 2.6 |

### The sheet's absurd points, and what is built instead (item 29)

- The portico stands 1.5 studs off the hall's middle (two arches left, one right): built on the middle, the -x wing's
  second arch made solid where the tower stands before it, so the front still reads as drawn.
- The shield and its laurels run from the frieze to the apex: built clear inside the tympanum, the pediment raised to
  11.0 (0.75 over the drawn apex) so it holds a shield ring of 2.9.
- The views draw different depths (the side 15.3): the module's 13.2 is kept, the side's bays laid by their fractions.
- The entablature mould (1.35) is taller than the drawn 0.6, so the cornice and balustrade stand about 0.7 high.
- No rivets (marble and gold).

### What the module does (`TrainingHall.luau`, era 5)

- `LOOKS[5]`: hw 10.9, wallH 5.85, rise 2.9. The body as before; `TrainingRoof5` (plain blue tiles) at levels 41-47,
  `TrainingVault5` (the same with gold ribs: foot rims, three across, the crest, two over each end) at 48-50.
- Ghosts: `SideWall` (1.4 deep, the arcades), `FrontWall` beside the great arch and the arcades, `archWall` over the
  arch, `PostPad` and `Post` (the plinth blocks and columns), `Entablature` (the portico's), `BackWall`, `RoofDeck`,
  `Tower` and `TowerFoot`; a visible floor. The wings, frontGable, glass fans, vault parts, wall lamps and acroteria went.
- The great arch is open between the two plinth blocks (the way in stays at the floor).
- Three lanterns (16) hang under the portico at x 0, +-3.95 between the columns and the wall.
- Tower (`tr` 2.25 at -hw, HZ + 1): its gallery went (the body's cornice), belvedere and dome lowered to the sheet's; the
  banner (6) hangs on its outer side (-x), the windows on its front.

### Windows (ours, `Window_Palace`)

Both faces: front arcades x 6.7, 8.75, -6.7 at y 2.95, z HZ + 0.8 (0.65 x 1.2); side arcades x +-(hw - 0.8) at z HZ +
2.358 (+x only), 4.924, 7.49, y 3.1 (0.75 x 1.25) (both raised after the Play look: at 0.45 and 0.55 wide they stood
lost in their arches); side back bays x +-hw, z HZ + 11.1, y 3.0 (0.6 x 1.05); back x +-4.2,
+-8.2, y 2.9 (0.75 x 1.15). One face: the tower's front (y 2.2, 0.4 x 0.75; y 5.3, 0.4 x 0.8). No openings written: the
Studio read writes `openings.json` `Training5`.

### Numbers

TrainingBody5 12,998 triangles (Stone 1,216, Wall 3,288, Beam 4,408, Gold 4,014, Shutters 72); TrainingRoof5 2,272
(Roof); TrainingVault5 3,088 (Roof 2,040, Gold 1,048); RIVETS none. Config rows: `TrainingBody5_Stone`, `_Wall`, `_Beam`,
`_Gold`, `_Shutters`, `TrainingRoof5_Roof`, `TrainingVault5_Roof`, `_Gold` (`mesh = 0` until the upload); `TrainingBody5_Glass`,
`TrainingRoof5_Wall`, `_Gold`, `TrainingVault5_Stone`, `_Wall` removed.

### Rounds

1. First build, 15,902: the front overlay (`sheet_compare.py`, 31 / 25.9 px a stud) matched the hall's ends, the tower,
   the columns and the great arch; the entablature 0.7 and the pediment 0.75 over the drawn.
2. Budget: blocks 2 apart, cheaper arcade balustrades (no posts), one impost a pier, fewer lathe sides: 12,998; the
   vault's strips lifted off its ends (they sank in).

Still differs: the cornice, balustrade and pediment stand higher than drawn; the portico centred; the hall 2 shallower
than the side view.
3. Studio read: 30 open, 0 dark (the tower's two now open too); the arcade windows enlarged; the body re-cut, 16,530
   triangles after the cuts (the Kitchen's era 5 is 18,234). Uploaded and seen in Play at 47 (plain tiled vault, the
   tower's tiered cap) and 50 (gold-ribbed vault, belvedere and dome): the shield clear inside the tympanum, walked in
   through the great arch (`review/training-era5-l50-front.jpg`, `-l50-back.jpg`, `-l47-quarter.jpg`). Two side back
   bay windows (z 28.5) have no body wall behind them to cut (they sit on the pilaster panel); they read fine from
   outside. Not seen: a phone.

### The owner's note: the roof as the sheet draws it (2026-11-23)

"phần mái của nhà training cũng sai rồi, phải sửa lại cho đúng với hình bản vẽ". Measured again on the front: the
pediment is low and wide (half about 6.1, apex about 10.15 over the deck), the vault tall behind it (crest about 3.5 over
the parapet's deck). Built: `training5()` `PE, AP = 6.1, 10.15` (was 5.85, 11.0), the urns out to +-6.75; the vault
`training5_vault(..., 3.5, ..., inset=0.4, ve=2.4)` for both `TrainingRoof5` and `TrainingVault5` (it was low under a
tall pediment). The shield shrinks to fit the new tympanum (largest circle r 1.39 at y 7.64): r 1.13 at y 7.65
(`TrainingHall.luau`; was 1.28 at 7.95), never the apex raised to fit it. TrainingBody5 16,530, TrainingRoof5 2,388,
TrainingVault5 3,320 triangles, uploaded; seen in Play at 50 front and back (`review/training-era5-l50-front.jpg`,
`-l50-back.jpg`): low pediment, the shield clear inside it, the tall blue vault behind the balustrade.
