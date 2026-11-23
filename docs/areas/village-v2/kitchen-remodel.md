# The Kitchen remodelled against its four-side sheets (the owner's marks, 2026-11-18)

The owner's marks are the Granary's (`granary-remodel.md`, 40 of 100 for every house): frame members missing and far
too thin, the hall's proportions not the drawing's, thatch rolls, his five Meshy windows to replace every window, the
emblems (a round of their own after the six houses).

Measured on `views/kitchen_views_era<N>.webp` with a pixel grid (one quarter is 627 px; era 1: the hall's front
between its corner posts' outer faces, 320 px = 28.6 studs, 0.089 stud a pixel). Where two views disagree, the one
that agrees with a third wins.

## Era 1 (level 10)

The hall keeps the pad's width (28.6, the village's smallest house); everything else is the drawing's at that scale.
The right view draws the lean-to at the back and the hall shallower: the front and back views both have it along the
right wall's front half, so that is where it is.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall width / depth | 28.6 / 27.3 (the left view 310 px deep) | 28.6 / 17.3 | 28.6 / 27.3 (`Look.back` 22.3) |
| walls | the wall plate 16.5-17.5, the tie beam 17.5-19.3 | 8.2 | as drawn (`wallH` 20 is the roof's line) |
| roof | pitch 0.9, straw top 32.9, eave over 3, verge 3; six hanging courses, ragged verges, a saddle | 9.6 rise, rolls | as drawn, 1.9 thick, no rolls |
| front | corner posts 2.2 square, posts at +-6 either side of the walk-in bay, a plank half wall and a rail (to 5.3) in each side bay, a mid rail 9.8-10.8, the lintel 14.4-15.8 on seven studs, great braces from the corner posts, knee braces inward | thin posts on pads | as drawn |
| gable | open truss (king post, collar, struts) before feature 2, then plaster with a louvred vent 4.5 wide between queen posts | | `KitchenTruss1`, `KitchenGable1` |
| sides | a sill, planks to 5, a rail 5-5.8, plaster to the plate, a post in the middle, four braces under the plate | half walls, open | as drawn |
| back | a plank door 6.4 x 11.6 with a Z brace and a ring, jamb posts, rails 5-5.8 and 13-13.7, the closed gable | windows only | as drawn; the hearth inside in the chimney's fieldstone |
| chimney | outside the left wall's back half, 9.4 x 10 at the foot tapering to 7.4, through the eave; a shoulder of two courses and a pot 4.5 square to 39.4 from feature 3 | 5.3 square, by the wall's middle | `KitchenBody1_Chimney`, `KitchenStack1` (`cx` 19.45, `cz` 14) |
| lean-to | along the right wall's front half (z -4.6 to 9.4), 13 out, 15.3 high at the wall, slope 0.5, three courses, two rows of two posts on pads with knee braces both ways | slab and rolls | `KitchenLean1` (feature 5) |
| lanterns | on the corner posts' fronts, 0.66 up the wall | on the bay posts | `WallLantern_Iron` at 2.2, middle 11.6 |
| windows | one each side of the back door, one in the left wall's front bay, one in the right wall's back bay | parts | `Window_Log` (his): back x +-8.5 at 9.4 (x 1.35), sides at 10 (x 1.8) |
| flag | gold finial and pennant on the ridge's front end | | on the body's ridge block, z -6.4 |

The code: `kitchen1()` in `tools/blender/landmark_bodies.py`; `LOOKS[1]` (`back`, `cx`, `cz`) and the `hamlet` branches
of `src/server/Kitchen.luau`. The hamlet's collision is its own (ghosts in the body: corner and bay posts, the half
walls, the walls to the plate, the floor, the chimney's foot; four invisible lean-to posts). The dining table now
stands where the house is drawn, grown with it (`Kitchen.terrace`: it was placed at drawn numbers on an ungrown stage
and stood in the grown hall's wall); the footprint is the body's (x -28.5 to 24.7, back 28 drawn).

Walked in Play: in at the front to z 13.3; stopped by the left wall from inside (x 19.3), the right wall from behind the
lean-to (-21.2), a lean-to post (z -5.0), the chimney's foot (z 15.2).

Seen: the four sides in the Edit preview; levels 6 (open truss), 8 (gable and stack) and 10 in one play test, daylight.
Not seen: a phone; the plaster reads whiter than the sheet's cream in the preview's light (the measured colour kept).

Joints (the owner's rule and his approved standard, 2026-11-19, landmark-build items 21 and 22): the gable rafters
mitred at the apex and seated on the tie beam; the queen and king posts cut to the rafters' undersides; the front's
great braces and knee braces, the sides' and the back's braces cut into their corners (they were square bars running
into the posts and the plate); the open truss (`KitchenTruss1`) with its king post, collar and struts cut to the
rafters; the two inner trusses with rafters mitred at the apex and seated on the tie, the king post's head cut to
their undersides, the struts from its sides up to them. A rivet on every joint (both faces of the inner trusses; the
new `KitchenTruss1_Cap` and `KitchenGable1_Cap` carry the gables' rivets). Seen in Play at level 1 (the open truss)
and 10, front, inside and back (`review/kitchen-era1-joints-play.jpg`). The lean-to's frame was not part of this pass.

Rivets to the Garden's standard (the owner's era-1 round, 2026-11-19: "làm một lượt các nhà khác ở cùng cấp 1 trước để
chúng ta có một hệ thống nhất về kiểu dáng và quy cách"; landmark-build item 24). The rivet audit found 61 heads on the
front (nine spots doubled), pink (the chimney cap's `Cap`, 140 124 120) and 0.13 to 0.25 in the game. Now: only the
gables and the trusses carry them, in a new `Iron` slot (60 60 66, Metal) at 0.215 (0.31 in the game, the Garden's and
the Granary's small head), on the running timber's middle line: the closed gable's four (each queen post on the tie,
each queen post's head where its middle line crosses the rafter's), the open truss's seven (the king post on the tie,
the collar across it, the collar's ends and the struts' heads on the rafters, ONE for both struts' feet), each inner
truss's four a face (the king post on the tie, the struts' feet, the struts' heads). None under the tie beams: the
lintel's studs, the posts, rails, braces and sills lost theirs, and the sills' iron plates went. The back door's straps
and ring moved to `Iron`. `KitchenBody1`, `KitchenTruss1`, `KitchenGable1` rebuilt and re-uploaded
(`KitchenBody1_Cap` is gone). Seen in Play at levels 1 and 10, daylight (`review/kitchen-era1-rivets-*-play.jpg`); no
Kitchen errors. Not seen: a phone; the back and inside from the floor.

## Era 2 (level 20)

The cottage: the hall widened to 28.6 by 33 (`back` 28), walls to 17.2 under a red tile roof (pitch 0.9, ridge 32.3).
The views disagree on the wing and the lean-to (the back view draws the lean-to at the back under the wing, the right
view no wing): the front view's small gable at the back right is the wing, the lean-to stays on the right wall's front
half where era 1 had it, as the front and right views both draw it.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | 28.6 wide, the walk-in front, 1.2 eave, 3 verge | part walls, 3.2 eave | as drawn (`kitchen2()`), the eave measured on the side views, the verge on the front |
| front | corner posts 2.3 square on stone pads, the tie beam with iron bolts, a curved brace band from the posts to the beam, the gable with queen studs, diagonals, a head rail, the window with a flower box | thin posts, plain gable | as drawn; two `FlowerBox_Yellow` at scale 1 under the gable window (one stretched to the drawn 7.4 stood 5.4 tall) |
| sides | stone plinth, a mid rail, posts in bays, long braces from the plate, an X under the right window | half-timber parts | as drawn; the owner's `Window_Green` at x 1.6 on both faces |
| back | a brown five-plank door with two iron straps and a ring, jamb posts, a window each side with a V brace below and a Λ above, the closed gable with its window | windows only | as drawn; the hall's back wall inside in the brown frame (a boarded dado, rails, posts) seen through the front |
| roof | six courses of rounded tiles, staggered, a ridge of rolls, a 2-tile verge band | slabs | `tile_slope` (courses of domed tiles), `verge_tiles`, `ridge_rolls` in `landmark_bodies.py` |
| chimney | brick, proud bricks, a plaster breast on the wall, two cream courses, a pot to 37.3 | part box | in the body (`KitchenBody2_Chimney`, `_Cap`) |
| lean-to | brown posts on pads, rafters, red tiles (feature 5), the striped awning in their place (feature 8) | slab | `KitchenLean2`, `KitchenAwning2` |
| wing | two storeys of teal frame at the back right, its own tile roof (feature 7) | part wing | `KitchenWing2`, `Window_Green` in its front and right wall, a box of collision |
| dormers | one each slope over the front half, a tile roof, a window (feature 9) | part dormers | `KitchenDormer2` with `Window_Green` at x 0.85 |

Walked in Play (in the module's frame; the area grows the house 1.45 times round (0, -5)): in at the front to z 7.4;
stopped by the left wall from inside (x 13.4), the wing from outside (-23.7), under the lean-to at the wing's front
(z 10.0), the chimney's foot (z 3.3), the shut back door (z 28.4).

Seen: the four sides in the Edit preview (`review/kitchen-era2-sides.jpg`); level 20 in a play test in daylight
(`review/kitchen-era2-play.jpg`), no error. Not seen: levels 11 to 19 one by one, a phone.

## Era 3 (level 30)

The town house: a stone storey to 13.4 under a half-timbered upper floor jettied to 14.5, the nave 28.6 wide and 35
deep (`back` 30), a red tile roof (pitch 1) to a ridge at 33.3. A left room to x 20.3, a square stone tower at its
front (20.3 to 27 by 2.7 to 12.1) carrying the chimney up past the ridge and a lit timber turret on its outer front
corner; a lower stone wing at the back right (from z 13), a loggia arch in the right wall; the terrace on the right.
The sheet's ridge is lower (about 30): kept at 33.3 so the house still grows from era 2 (32.3). The views disagree
on the dormers: they stay facing the sides, as era 2's. The back windows sit at x +-11 (the sheet 13.5), clear of the
nave's side walls inside.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| front | the great stone arch (9.5 wide, 9 high) with voussoirs, the oval chef emblem in the gable, a window each side with a flower box, wall lanterns | part stone house, roof slabs | as drawn (`kitchen3()`); `Window_StoneArch` at x 16.9 and -18 from feature 13 (level 28), a blind recess (the ghost wall in stone colour) before |
| stone storey | ashlar rows with chamfered faces, a plinth | part slabs | `pblock` rows (a chamfer on the face only, 20 triangles a block): 69480 triangles came down to 36546 |
| upper floor | half-timbering with braces and a head rail, white plaster | part frame | in the body (`KitchenBody3_Frame`, `_Beam`, `_Wall`) |
| sides and back | stone below, timber above; a plank back door with iron straps between two windows, a gable window | windows only | as drawn; `Window_StoneArch` in the left room (z 16, 24.5), the nave's right wall (z 1.6, 9.0), the wing's gable (z 21.5), the back (x +-11) and the back gable |
| tower | square stone, set back courses, the chimney's crown above the ridge | part chimney with a band | in the body (`KitchenBody3_Chimney`, `_Cap`), its foot a ghost box |
| turret | a timber lantern on corbels at the tower's outer front corner, glazed all round, a red cone | none at this era | `KitchenTurret3` (feature 15, level 30): board, beam, glass (neon), roof, gold finial |
| terrace | paved, balustraded, on the right, with parasol tables | none | from feature 11 (level 26), the back part and four `ParasolTable` from 12 |
| roof | red tile courses, verge bands, ridge rolls, two side dormers | slabs | `tile_slope`, `verge_tiles`, `ridge_rolls`; `Window_Square` in the dormers (the owner's note: square or round in a square timber frame) |

Windows: 24 open, 0 dark at level 30, in the preview and in Play (`art/models/windows/openings.json`, "Kitchen3"):
`Window_StoneArch` 18, `Window_Square` 4 (the dormers, both faces), `Window_Round` 2 (the back gable, both faces). The
square and round ones are Claude's, in the era's timber (`tools/blender/window_framed.py`), see-through like the
owner's; the dormers' inner faces stay `STILL SHUT` in the cut's ray test because the hall's roof crosses the dormer
cheek inside (from outside they are clear).

Walked in Play (in the module's frame, grown 1.45): in through the yard gate's opening and round the stove into the
hall (z 11.6); stopped by the front wall at x +-12 (z -5.4), the tower's foot (z 2.3), the nave's walls from inside
(x +-13.3), the back wall (z 29.0) and the shut back door (z 29.4).

Seen: the four sides in the Edit preview beside the sheet (`review/kitchen-era3-sides.jpg`); level 30 in a play test
in daylight from the front and the back (`review/kitchen-era3-play.jpg`), no error in the console. Not seen: levels 21
to 29 one by one (the blind recess, the terrace's first level), a phone.

Joints (the owner, 2026-11-19: "chú ý đến những chi tiết như điểm giao nhau giữa các thanh giằng, xà cột ... chưa giao
khít với nhau hoặc thừa"; "tại những điểm giao nhau thường có 1 cái đinh tán"): every gable timber is a `member` cut on
the face it meets. The barge rafters are mitred at the apex and end on the corner post, their end grown up to the
catslide's underside where the last nave tiles stop short; the corner post is one piece up to the catslide's
underside run on inwards (two halves left a notch of plaster); posts are cut to the rafters' undersides, braces into
their corners; the catslide rafters seat on the jetty beam's end. The dormers' rafters are mitred and cut plumb at the
tiles' edge, their posts, collar and king post cut to the rafters. An iron rivet sits on every joint, brass ones on
the turret's frame and its struts' feet; one rivet where a post's top and a rail's crossing coincide. Before and after
in the preview (`review/kitchen-era3-joints.jpg`) and in Play at level 30 (`review/kitchen-era3-joints-play.jpg`).

Beams and diagonals, the owner's second round (2026-11-19, approved as the standard: landmark-build item 22):
- the corner's beam runs to the post and the catslide's rafter runs on until it meets the beam (front right at
  `XR + 0.25`, the back wing's corner): the jetty beam ends at `XR + 0.7`, the rafter's foot cut level on the beam's
  top with its rivet where it still stands deep;
- a post at the left room's front corner (`XL - 0.45`), cut to the catslide rafter's underside, a rivet on the beam;
- the jetty beam each side runs on to the great arch, its end cut along the voussoirs' outer curve (`ring_u`), a bolt
  by the joint. A square end over the arch's shoulder was tried and shown; the owner chose the pointed end along the
  curve ("tôi thích cách giải quyết thế này hơn"). Its outline starts and ends at the far corners (Roblox fans a face
  from its first vertex; one starting on the curve threw a spike).
Seen in Play at level 30 in daylight, front, back and both arch joints close (`review/kitchen-era3-beams-play.jpg`).

### To the standard (2026-11-20)

Masses, measurements and windows kept; only the roof, timbers and rivets changed (build: `rebuild_e2.ps1 build KitchenBody3`).
- One tile: `tile_roof`, `verge_tiles`, `ridge_rolls` on the nave, catslides, wing and dormers; valleys cut, crossed
  tiles shortened. The wing slope is split on a course line so both valleys close (the old model showed slivers).
  Rolls sit at the apex + 0.2 and run into the slopes. Roof colour C(198,70,58), SmoothPlastic (module and body agree).
- Gable rafters flush under the slab (`under - 0.55 * slant`), mitred at the apex with a rivet; everything under
  them stops on their underside. Timbers by rank (`RANK_FACE`), one post a corner.
- Rivets: new `Iron` slot (dark, module r 0.235), placed by item 24. Audit: front 30 heads, back 30, right 8 and 8,
  left 8, every face `ok` (139 sq studs a head on the big faces). Before: DENSE, SIZE and NOT-IRON on every face.
- Triangles: body 33,734 before, 32,290 after (Roof 6,558 to 6,154; Cap 3,072 to 352; new Iron 1,680). Turret
  unchanged (1,672).
- Still differs from the sheet: its roof is lower; the dormers face the sides; windows, lanterns and the emblem are the
  module's, not in the body render; the turret keeps its brass rivets (audit flags SIZE, NOT-IRON) and its cone.
- In the game (2026-11-20): `KitchenBody3` uploaded (`window_cut` 24 of 24 open, the windows unchanged so no new
  openings run); its new `KitchenBody3_Iron` row added by hand (`rows_to_config` said MISSING), no stale row. Seen in
  Play at levels 21 and 30, front, back, the terrace side and from above: every roof tiled, the valleys closed, the
  ridges seated, the rivets dark on the timbers. Walked in through the great arch from 45 out to the hall's middle;
  the side walls stop the player at 19.4 either side from inside and 29.9 from outside. No Kitchen errors in the
  console. Shots: `review/kitchen-era3-std-l30-front.jpg`, `-l30-back.jpg`, `-l30-side.jpg`, `-l30-top.jpg`,
  `-l21.jpg`. Not seen: a phone. Until level 28 the front's two windows are the blind recesses of the ladder (the
  window is that level's step).

## Era 4 (level 40)

Built as a building from `views/kitchen_views_era4.webp` (`kitchen4()` in `tools/blender/landmark_bodies.py`; one
sheet scale of about 13.2 px a stud, the front hall 380 px for 28.6). The slime-tech glasshouse: a red brick hall 28.6
wide and 36 deep (`back` 31), its head 13.4, in a steel frame; ONE great front arch (9.5 half, springing 8, rising 4.2)
ringed in steel; a glass barrel vault over the hall (spring 13.4, rise 6.8) in ribs and purlins, its two ends glass in
a grid of steel; a raised clerestory on the crown (half 4.3, warm lamp panes in mullions, arched end glass) under a
faceted roof of blue slate (the shared `SLATE`, three-and-a-bit facets a side) to a crest of 26.7; the grey stone tower
outside the left wall (7.5 by 6.4 at the foot, tapering to 5.5 by 4.7, gold band, top 29.3); the back's plank door in
a ring of pale stones between two windows. Depth 36, head 13.4, the vault's rise and the clerestory's size are
inferred from the sheet's scale (the four views do not share one).

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| frame | corner posts, a heavy beam at the head, a rail at 10.3, an inverted V in each bay, a steel ring on the arch | part posts, a few trims | in the body (`Beam`), by rank (25): head beam and arch ring main, rail, posts, V braces thinnest and deepest |
| brick | red courses, pale plinth blocks, arched windows | `Lower` part slabs | `Lower`: one flat core with a proud band every 1.2 (not a block each: 33k triangles of masonry at era 3), `Frame` plinth blocks; the windows are the module's `Window_Iron` |
| vault | glass vault with ribs; the front end a glass wall under the steel arch | part panes and a fan of spokes | `Wall` (mint glass, 0.4 transparency in the game), five ribs, seven purlins a side; both ends a grid (mullions every 3.6, two rails, a rivet on each crossing). The old fan of spokes is gone: the sheet's ends are grids |
| clerestory | lamp panes in a dark frame, an arched end glass, a slate roof | none (the dormers) | `Glass` (neon) between mullions, `Wall` ends in a steel ring, `Roof` slates by `tile_roof(..., mould=SLATE)`, verge tiles, ridge rolls |
| tower | grey stone, tapering, a gold band, smoking | part tiers | `Chimney` (one tapered core in courses, a `pblock` foot), `Cap`, `Gold`; the module's flue and smoke stand on its pot (3 over the ridge as the other eras) |
| back | a shut plank door in a pale stone ring between two windows | part wall | brick round the door's arch, voussoirs, brown boards (`Shutters`, recoloured from the old frame field) with two straps and nails |
| kettles, flue, gear, banners, lanterns, canopy | on the sheet | module | module; kettles moved to the left wall between the front and the tower (the sheet's left view; `KETTLES_GLASS`), the flue rises through the glass at x 9.5 and runs over it into the tower |

Module (`Kitchen.luau`, `hall = era == 4 and bodied`): `LOOKS[4]` is now back 31, wallH 13.4, rise 6.8 plus a new
`crest` 6.5 (ridge 26.7), spring 8, archR 4.2, stack 2.6, centre of the tower (16.5, 16), brown `shutters`, slates and
the tower's stone as materials. The old vault, tympanum, tie beam and fan are not built under the body; the side walls
are ghost colliders; the wing and the dormers are not built under it (the sheet has neither: the clerestory is the
dormers' step, from the first level). Windows: left wall z 26.35, right wall z 17.45 and 26.35, back x +-9.1 at y 6.4,
scale 1.7, the front piers' two as before.

Absurd points of the sheet (item 29) and what a builder does: the back view is drawn about 1.3 times as wide as the
front, so the front's width wins; the rivets are gold on the sheet, dark iron by rule (24); the glass arcs over the
vault and the pipes' decorative arcs are a drawing's habit, only the module's one flue is kept; the porch's back wall
is not drawn, none built; the kettles stand at the front corner in the front view and mid-side in the left view, the
left view wins (it is the longer wall); the vault's rounded corner in the side view is the barrel's end, built as the
barrel.

Triangles: body 13,292 (Beam 5,400, Iron 2,020, Roof 1,504, Lower 1,444, Chimney 960, Frame 892, Wall 624, Cap 208).
Audit: every face `ok`, the smallest area a head 113 sq studs (back); `tiles turned up: 32` is the slate's.

Still differs: the brick has courses as bands, not bricks; the sheet's pipes over the roof are only the module's one
flue; the clerestory's ends (-3 and 29) and its roof's facets are read from small views; the porch is 17.5 long (the
sheet's about 22) because the canopy is the module's.

- In the game (2026-11-23): `KitchenBody4` uploaded, its windows read once the body was on (14, `openings.json`
  `Kitchen4`), the body cut and uploaded again; seen in Play at level 40, front, close and the terrace side
  (`review/kitchen-era4-l40-*.jpg`). The clerestory's twenty lamp panes were C(255,226,150) and glared white under
  Neon: now amber C(232,180,76). Not seen: a phone; levels 31-39 one by one.

## Our windows in place of his five (the owner, 2026-11-19)

"tôi thích cái khung cửa sổ bạn dựng đấy, rất đẹp. thay cho toàn bộ những khung cửa sổ cũ tôi đưa cho bạn bằng khung
bạn dựng đi. rà soát lại từ những công trình trước đó nữa", and "1 khung cửa sổ thì chỉ có 1 khung vòm đá thôi".
`tools/blender/window_framed.py` builds five windows (`ours_pieces.glb`, `ours_check.png`), each a window in the era's
boards, a surround (`_Frame`) and its trim (`_Trim`), with glass, at his window's place, scale and opening (a hair
inside his outline, so the walls already cut still fit):

| His | Ours | Surround, trim |
|-----|------|----------------|
| `Window_Log` | `Window_Lashed`: logs crossed at the corners, rope lashings | the era's beam, rope |
| `Window_Green` | `Window_Painted`: a board frame, moulding, raised side panels, a sill | the era's frame, gold studs |
| `Window_StoneArch` | `Window_Arch`: a timber arched window in dressed stones, a gold boss | stone (the Kitchen's frame colour), gold |
| `Window_Iron` | `Window_Riveted`: an iron plate with rims and rivets, a sill, a gear | the era's beam, gold |
| `Window_Marble` | `Window_Palace`: an archivolt on columns, entablature blocks, a medallion | stone, gold |

`painted(name, ...)` in `Kitchen.luau` and `Granary.luau` puts ours wherever his was named (his only while ours is not
uploaded). Era 3's body lost its own ring of stones round each window (`win_ring`): one ring a window, the window's.
Seen in Play: the Kitchen at 10, 20, 30 and the Granary at 10 to 50, close and whole (`review/windows-ours-*.jpg`). The
rope reads as rope only in SmoothPlastic (Fabric drew it near black).

Era 2's joints (the same rules, item 22): the front's teal frame, the wing's side and the back's V and Λ braces cut to
the members they meet, a rivet on each; seen in Play at level 20.

2026-11-19 (items 24, 25, 27): era 2's roofs are the shared `TILE` (about 2,300 triangles of tiles over body, lean-to,
wing and dormers), its timbers stand by rank, and rivets are one a spot (gable framing, the V meetings, one a lean-to
post), none on corner posts, tie ends or sills; audit clean, no STILL SHUT.

Era 4's joints (item 22): the front fan's spokes floated 0.48 behind the vault's end rib and stopped at its inner line,
unriveted. They are deep bars now (`n` -0.32 to 0.4) that meet the rib from behind and run on under it, a rivet on the
rib over each spoke; the half ring is flush with their faces, a rivet at each crossing. On the vault, a rivet on each
purlin over every rib it crosses and on both end ribs over each purlin's end; on the side walls, one where each glazing
bar crosses the mid rail. `KitchenBody4` rebuilt and re-uploaded (only `_Beam` changed). Era 5 is masonry (pilasters,
cornice, pediment, domes): checked in Play at level 50, nothing to change.

The copper pipes of eras 4 and 5 (the owner's rule from the Granary, 2026-11-19: a pipe joins two things, level runs,
plumb drops, a flange where it ends). Before: at 17 an arc of pipe hugged the vault from the chimney and stopped on its
far slope, a second ran along the crown and down to just over the badge (the capital's two ran from the chimney up the
pediment roof and stopped on it); at 20 the two kettles each had a pipe into the chimney. Now:
- **17, the cooking line's flue**: the hoods' duct (which ran inside to the chimney's wall) turns under the roof at
  `x` 9 (the capital's 12.5), rises through it in a brass boot (the vault's between two ribs and two purlins, the
  capital's through the flat aisle roof clear of the nave's eaves) and runs level into the chimney's face between its
  bands, a flange where it enters;
- **20, the kettles**: a riser out of each dome's top (a brass collar where the finial was) into ONE main that runs
  level over the second kettle (its riser tees in) and into the chimney's outer face at one point, a flange there.
  The main runs 11.5 high: the sheet's runs, measured on its grid against the kettles, are 10.6 to 13.2 (the turret's
  corbel above 13.3 caps it); its pipes are 0.2 to 0.26 of a kettle's glass wide, so `r` 0.3 stays.
`pipe()` in `Kitchen.luau` ends in a flange (`PipeFlange`), balls only at the bends. Seen in Play at 40 and 50
(`review/kitchen-era4-*.jpg`, `review/kitchen-era5-*.jpg`).

The windows of eras 4 and 5 (the owner, 2026-11-19: ours in place of every old window): their old part windows (the
game's `b.window`, white arched glass, and the body's own arched frames behind them) are ours now, the glasshouse's
riveted one (his `Window_Iron`) and the capital's palace one (his `Window_Marble`), on both faces of each wall
(`ownBoth`): two either side of the back door (era 4 at 1.5 and era 5 at 1.2, 6 high: at 1 they stood lost on 28 by 19
of brick), the front piers' lit windows (era 4 at 1.2, era 5 at 0.75 to stand clear between its columns; both 0.8
higher than the old ones, over the flower box), the capital's four side bays (0.64: the frame between pilasters 2.14
apart), the wing's front and the dormers (one face). The body's arched windows are gone; `window_cut` opens its walls
behind ours. 11 open, 0 dark at era 4; 17 open, 2 dark (the capital's dormers) at era 5, the same in Play as in
`openings.json`. Seen in Play at 40 and 50 (`review/kitchen-era4-windows-*.jpg`, `review/kitchen-era5-windows-*.jpg`).

## Steel and pipes (2026-11-23)

Ranks: head and eave beams and end ribs thickest (FM 0.726, head 1.2 tall; end ribs 0.3), rail FR 0.58, posts P1 0.45 set back, middle vault ribs 0.2, purlins thinner than the ribs, braces FB 0.23 deepest-set. Ribs land on the eave beam, purlins stop between ribs. Rivets (r 0.21-0.235) on the middle line: 3 purlin rivets (k 2, 4, 6) on every rib; 19 on the front face, 17 and 10 on each side's upper and lower bands; audit ok.

Pipes: the chimney flue runs inside the hall at y+3.5 from the stove to the tower, ending in a flange collar sunk into the tower wall (before: a stub on the glass vault). The kettle main ends in a collar on the tower face at x 20.6 on a rack and saddle; the branch (0.24) tees into it. Rebuilt and need upload: `KitchenBody4_*` (13 slots, `mesh = 0` until then).

The owner's note on the vault end's grid (2026-11-23, "những thanh này nó đâu có giao nhau?"): its bars stopped short in the air (mullions 0.3 under the curve, rails 0.2 short, the end rib 0.35 behind their faces). Now one lattice: a sill at the glass's foot, the seven mullions from it up into the end rib's band, both rails rib to rib in front of them, the end ribs (0.8 wide) standing 0.75 proud of the end glass, a gold rivet on the rail at each crossing the gear leaves in sight (10 a face). The clerestory ends' mullions run into their ring the same way, a rivet on the ring's middle line. The Garden's ring grid, the Breeding House's and the Training Hall's vault ends had the same short bars and were fixed the same day; the Granary's tie rivets moved under the glazing bars' feet.

## Era 5 (levels 41 to 50), 2026-11-23

Sheet `views/kitchen_views_era5.webp` (2 x 2: front, left / back, right), gridded every 10 px
(`tools/map/sheet_grid.py`). Scale: the front pediment's 360 px are the hall's 28.6 and its overhangs, **12.2 px a
stud**; heights from each view's ground line (front and left y 479, back and right y 975). Builder `kitchen5()` in
`tools/blender/landmark_bodies.py`, called from `kitchen_set(5)`; the capital's moulds (`cl_pilaster`,
`cl_entablature`, `cl_column`, `cl_balustrade`) were lifted out of `granary5` so both houses share them (the
Granary's output is unchanged: its defaults are the old numbers).

### Measured (drawn / before / new)

| What | Drawn | Before (parts) | New |
| --- | --- | --- | --- |
| Hall width | 28.6 + overhangs | 28.6 | 28.6 (the stage's `HW`) |
| Hall depth | about 45 (left view 555 px) | 17.3 (back 12.3) | 40 (back 35): INFERRED, kept inside the plot |
| Entablature top (wallH) | 15.7 (left), 14.3 (front) | 12 | 15.6 (entablature 14.25 to 15.6) |
| Pediment apex | about 23 (front overlay) | 18.5 | 22.9 (rise 7.3) |
| Great arch spring / rise | 7.4 / 4.4 at 15.4 wide | 6.2 / 4 | 7.4 / 5 at the module's 19 wide |
| Roof skirt top / deck | 18.4 | none (aisle roofs) | 17.8 deck, 10 each side of the middle |
| Tower diameter | 7.1 to 7.7 | 4.5 | 7.2 (r 3.6), engaged in the left wall |
| Tower middle | x 16.4, 17 back from the front | 16.5, 6.2 | 17.6, z 10 |
| Tower cap (crown's foot) | 29.2 | ridge + 11 | 29.9 (stack 6.3 over the pediment) |
| Tower gold bands | 3.1, 14, 18.9, 26.5 | 3 parts | 3.1, 14.7, 18.9, 26.4 |
| Loggia width / depth | 18.7 / 22 | terrace 18.7 / 22.5 | columns x -15.4 to -32.65, z -4.85 to 14 |
| Loggia capitals / crown / deck | 8.3 / 12 / 13.8 | none | 8.6 / 12.3 / 13.95 |
| Side windows | 3.6 x 5.6 opening, 4 left | 2 a side | `Window_Palace` 1.7, 4 a side |

### The sheet's absurd points, and what is built instead (item 29)

- The front opening is 15.4 wide on the sheet; the module's walk-in opening is 19 (`BAY` 9.5, the stage's cooking line
  behind it), so the piers are 4.8, not 7.7: each pier carries two free columns with a small window and the banner
  between them.
- The sheet's pediment stands narrower than the hall with tiles beside it; built over the whole front, the skirt of
  tiles running on at its pitch, so no tile meets a wall at a valley.
- The sheet hangs the tower half over the front pier; built engaged in the left wall 10 back, as the left view draws it.
- The domes, the gear on the gable and the chimney's crown are the ladder's features (24, 18, 22, 25), not the body.
- The loggia replaces the wing (7) and the glass canopy (19): its arches carry the canopy's lamps.
- No rivets: marble and gold have none.

### Ranks (marble)

Entablature (1.35 deep at the front over the columns) > pilasters (1.2 wide, 0.35 proud) > plinth cap (0.4) >
course lines (0.04 proud, every 1.9). Columns: front 0.6 round on pedestals 1.9 square; loggia 0.5 on 1.6.

### What the module does (`Kitchen.luau`, `capital = era == 5 and bodied`)

- `LOOKS[5]`: back 35, cx 17.6, cz 10, wallH 15.6, rise 7.3, stack 6.3, spring 7.4, archR 5, emblemY 2.4; `shutters`
  brown (150, 96, 56, Wood) for the back door. `half` is now `HW` for every era.
- Ghosts: the generic front (piers, arch walls, portal jambs), the side walls and back wall as before; the old pediment
  roof, aisle roofs, columns and entablature are skipped; a `ChimneyFoot` cylinder 3.6 round to the cap; a
  `HallFloor`; invisible `ColumnStop`s at the 4 front and 9 loggia columns.
- Kettles (20) at `KETTLES_CAPITAL` (24.2, -0.5) and (23, 4.4); the oven (10) at the tower's front foot as before;
  the turret (15) on the tower's outer front, 5.5 out of its middle, at 20.3; the crown (22) 3.3.
- The loggia: lanterns in its six arches (19, two lit); the small dome (24) on a drum of lit windows on its deck
  (x -24, z 4.6, r 5.2); the terrace's back part runs in to the hall wall, no wing (7).
- The deck's balustrade with urns (21) on the roof deck at x 9.6 each side, z 8.2 to 30.6; the great dome (25) on
  the deck at z 19, r 7.4, its drum 17.7 to 23.4.
- The hoods' flue (17) inside, into the tower behind the left wall, as the glasshouse's.
- Inside lanterns and the pot rack hang from 15.2.

### Windows (ours, `Window_Palace`, both faces)

Front piers x 11.9 and -11.9, y 4.8, scale 0.55; back x 9.15 and -9.15, y 7.8, scale 1.7, over the door x 0, y 10.6,
scale 0.9; sides x 14.3 and -14.3 at z 0.6, 17.73, 24.4, 31.07, y 8.1, scale 1.7. 26 openings (13 windows); written into
`openings.json` as `Kitchen5` by hand for the build (26 of 26 cut), to be replaced by the preview's list.

### Pipes, port to port

- The kettle main: kettle 1's dome collar (24.2, 6.9, -0.5) up to 11.5, level to x 23, to the tower's middle line z 10,
  level into its face at x 21.2 behind a gold collar; a rack post and saddle under the elbow; kettle 2's riser (0.24)
  tees into the main.
- The flue: the hood stems at 10.9 along the hoods, across to x 9.5, to z 10, into the left wall behind a collar (the
  tower behind it).

### Numbers

KitchenBody5: 18,234 triangles (Stone 2,140, Wall 4,586, Beam 5,452, Roof 636, Shutters 72, Chimney 64, Cap 112,
Gold 5,172), 8 meshes. RIVETS: none. Heavier than era 4's (5.7k to 11k) and lighter than the Granary's era 5 (30k).

### Rounds

1. First build: 27,749 triangles; the shape right, the roof's skirt, deck and hip clean, 26 of 26 windows cut once
   their openings were written.
2. Columns 12 and 10 sides, unchamfered pedestals and pilasters, cheaper balusters, arches in 10 steps, tower rings
   every 2.4 on 16 sides: 18,650. The front overlay (`sheet_compare.py`) showed the pediment 2.5 over the sheet's
   apex: rise 9.8 to 7.3, the module's stack to 6.3; course lines every 1.9: 18,234.
