# The Garden remodelled against its four-side sheets (the owner, 2026-11-19)

The owner's order: a house not yet rebuilt to its reference sheet is rebuilt first ("Nếu toà nhà chưa được chỉnh sửa lại
theo đúng hình tham chiếu thì đừng có kiểm tra cửa sổ hay gì cả, xây lại cho đúng đi đã"); windows, pipes and joints
come after. His marks for every house are the Granary's (`granary-remodel.md`).

Measured on `views/garden_views_era<N>.webp` with a pixel grid, never by eye ("sao trước đó đo kỹ lắm mà, còn chia ô
các thứ để đo cho chính xác"): each quarter cropped, enlarged and lined every 10 px (`tools/map/sheet_grid.py`), then
laid half over the Blender elevation at the same studs, ground and middle (`tools/map/sheet_compare.py`, landmark-build
3c item 18), and fitted until the outlines met.
Heights are over the floor (model y 0.2).

## Era 1 (level 10)

Scale: the walls' 467 px are `hw * 2` (10.8), 0.0231 stud a pixel. The body keeps the owner's depth (10, the pier's
rule): the sheet's side view is 7.75 deep.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| corners | stone pads 0.97 tall (x 3.67-5.54), a heavy post 3.77-4.79 proud of the side's corner post 4.47-5.4, gold studs low, a gold plate high at the back | pad 0.5, one post 0.8 | as drawn |
| walls | the tie beam's top 6.41 (`wallH`); tie 5.66-6.41 over the open front | 6.2 | as drawn |
| front | open over a plank half wall (rails 0-0.35 and 1.85-2.22), knee braces 4.44 to the beam at 2.67, a gold plate on the beam | open between two posts | as drawn, with the walk-in gap (posts at +-1.5): the open door stays |
| sides | a sill rail, planks to 2.06, a rail, plaster to the plate, a head rail 4.78-5.13, two braces rising inward to it, a window in the middle | half walls, one window | as drawn; our `Window_Lashed` (0.8) both walls, middle 3.74 |
| back | a plank door 2.52 x 4.58 with two gold-studded straps and a ring, jambs, a lintel 4.58-5.15, planks and plaster, great braces from 3.21 | plaster | as drawn |
| gables | rafters seated on the tie beam at 42.6 degrees, studs each side of the window, a strut pair each side, a king post on the window's head; the window square, 1.7 wide, middle 7.52 | a rail and a round window | as drawn; `Window_Square` (0.55) front from feature 2, back always |
| roof | four tiers of straw like a beehive: feet 5.05 / 7.35 / 8.83 / 10.21, half widths 6.45 / 5.06 / 3.69 / 2.45 front, overhangs 1.05 / 0.51 / 0.1 / -0.84 at the sides, a crown at 11.58; the lower two stop at the gables' rafters | one gable roof, rolls | `straw_tier`: each tier swells and turns in (an exponent fitted to its outline), the next one's fringe 0.2-0.4 proud |
| lanterns | on the front posts' faces, glass at 3.5 | on the corner posts | `WallLantern_Iron` at x +-4.3 |
| lean-to (feature 3) | (not drawn) | slab and roll | its head tucked under the first tier's fringe at 5.5, clear of the right wall's window |

The code: `garden_set` era 1 in `tools/blender/landmark_bodies.py`; `LOOKS[1]` and the `era == 1` branch of
`src/server/Garden.luau`. The shell under the model (its ghosts are seen parts a little smaller than the model's, so each
must stay inside it): front post and pad, the half walls, the side walls, a back wall as thin as the door, the tie beam,
the gable walls at a low rise (2.6) so their tips stay under the straw; the truss's king post and collar have no ghost.
The open truss (`GardenTruss1`) is never cut by the gable's window (`window_cut.py`).

Walked in Play: from the yard through the gap to z -5731.3, the house's middle.

Seen: the four sides in the Edit preview beside the sheet (`review/garden-era1-sides.jpg`); levels 1 and 2 (open truss),
7 (gable, window, lanterns) and 10 (lean-to over the right window) in one play test, daylight. Not seen: a phone.

### Corners and rivets (the owner's notes, 2026-11-19; landmark-build item 24)

- ONE post a corner (x 4.3 to 5.6, 1.1 deep from the front or back face, `PIN`, `POUT`, `PDEEP`) on one stone pad; the
  front and the side run into it, every timber's face flush at 0.2 out of its wall (`G1F`). The part shell's corner is
  the same post (`Post` 1.3 x 1.3 at x 4.95, `PostPad` 1.6), the knee brace from (4.3, 4.64) to (3.2, the tie), the tie
  beam 8.6 when bodied.
- Rivets only in the gables, six a gable: the studs on the tie beam (x 1.165), and on each rafter where the stud's
  and the strut's middle lines cross the rafter's; the open truss adds the king post on the tie. The walls under the tie
  beam carry none: the owner marked every one on the corner posts, the half wall's posts and the tie beam's ends to come
  out ("nhà vườn đang gắn quá nhiều đinh", "những đinh ở vị trí này có thể bỏ đi"); the lean-to none either.
- Their heads are the Granary's era-1 small ones at the Garden's scale ("có chung kiểu đinh tán"): `G.stud`, five sides,
  dark iron (60, 60, 66) in Metal, r 0.12 here (the Granary's 0.14 times 2.2 / 2.6).
- The porch lanterns hang on the corner posts at FLOOR + 3.24, scale 0.9.
- Seen in Play at levels 1 and 10, front and back, daylight (`review/garden-era1-rivets-l1-play.jpg`, `-l10-play.jpg`,
  `-l10-back-play.jpg`); no Garden errors. Not seen: a phone; the sides from the yard (only the Edit preview, before the
  marks).

## Era 2 (levels 11 to 20), remodelled 2026-11-19 to `views/garden_views_era2.webp`

Measured on a pixel grid, every view with its own scale (the AI-drawn sheet is a little in perspective, so the views
disagree by about 0.3 stud): front 38.5 px a stud (the wall's 64-565 px = `hw * 2` = 13 studs), back 36.5, the sides
35.5 (10 studs deep: the owner's depth rule from era 1). Heights are over the floor; the module's y is +0.2.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| walls | plate top 6.7-7.0 over the floor, plaster on teal timber, a plinth sill 0-0.8 | `wallH` 6.8 | `wallH` 6.55 (the roof's lower underside must clear the plate), `G_LOOK[2]` and `LOOKS[2]` together |
| roof | a steep verge (pitch about 1.0) to a kink at x 4.2-4.4, then a flared shallow slope (0.4) to the eave at 7.35, its tips at 6.5-7.5; the ridge's surface about 12.1, a block 1.8 x 1.15 on each gable's apex up to 13.1 | ridge 11.8, ClayRoofTiles, one gold roll | ridge 12.3 (module), kink x 4.4 / pitch 0.94 / 0.42, `tile_roof` + `verge_tiles` + `ridge_rolls` on the shared `TILE`, the blocks to 13.3; `mats.roof` SmoothPlastic, colour (198, 70, 58) |
| front arch | open, a teal ring 0.6 thick, half width 3.63, spring 4.45, crown 5.82, a keystone, posts 135-166 px wide on pads 0.78 tall | half width 3.4, spring 3.9, R 1.9 | `AW` 3.64, spring 4.45, rise 1.4 (module and body); posts 0.73 on 0.96 pads |
| front gable | a tie band 6.67-7.35 over the arch, studs at +-2.09 each side of a square window (casing about 2.0, glass 1.17 x 1.3, middle 8.9 high, 0.07 off centre), a head rail, a king post; a box 2.9 wide under it (middle 7.4) | `Window_Round`, a flower box 2.6 | `Window_Square` 0.7 at 9.1, the box 2.9 at 7.6; the rafters flush under the slab from the apex to the eave's end, the studs and the king post cut on their underside |
| lanterns | on the front posts at x 4.5-4.8, 4.1 high | at x 5.0 | x 4.7 (the kit's, not modelled) |
| sides | posts at the thirds of the depth (about 0.7 wide), a rail 4.7-5.2, two braces from the corner posts to the plate, plaster panels with NO window | one window in the left wall | no window; posts at +-1.67; the main timbers FM 0.40, rail 0.32, post 0.25, brace 0.13 (item 25) |
| back | a closed gable, a plank door (4 panes, gold knob) between two square windows with broad teal frames; mid posts at +-2.2, the plate 0.4 wider than the posts, a mid rail 4.7-5.3, two braces to the tie | as before | as drawn; the windows are the game's `Window_Painted` 0.6 at x +-4.1; rivets only in the gable, iron |
| dormer | on the +x slope, about 2.0 toward the front of the middle, 1.2 wide on its face, 2.0 tall, its own small tiled gable | a front-facing window | the body piece `GardenDormer2` (never built before: now in `BODIES`), its roof cut on the main slope's plane, a rafter flush under its slab, the window facing +x |
| cold frame | glass lean-to on a plank base (to 1.05) at the front corner of the -x wall, covering about 65% of the depth; a sloped glass roof, a lantern on the corner post | foot, glass, bars | the base, posts and bars are the body's (`ColdFrameFoot` and `ColdFrameBar` joined the part shell); the module's glass and foot follow them |
| rivets | not drawn as heads | gold, 60 of them | dark iron (60, 60, 66), only in the gable framing: the apex, the studs' heads on the rafters, their feet on the tie, the king post's foot (6 front, 4 back, 1 a dormer) |

## Era 3 remodel (2026-11-22)

Measured on `views/garden_views_era3.webp` (2x2: front, left, back, right): front 45.8 px a stud (ground row 481, centre
column 422), back 43.6, sides 39.3 across; 45.8 px up. Walls 4.5 high (`wallH`), roof rise 4.7, arch 2.35 a side with
its crown at 4.75 under a stone wall raised to 5.6 and a timbered gablet; hipped roof of the shared TILE (cut valleys,
rolls, plates under every eave), two front dormers (gabled +x, hipped -x), one gabled dormer per side slope, the same
on the back (the front half is built once and turned). Back: arched plank door in a ring of voussoirs. Left: a stone
bay with a tiled lean-to. Level 30: the jettied storey under the same roof.
Silhouette IoU against the sheet, final round: front 0.62, left 0.76, back 0.77, right 0.76. Triangles: body 3702,
roof 5610, storey 7190.
Still differs: the sheet's side views disagree with its own front and back (an asymmetric side roof), so the roof is
symmetric; the front's sheet roof dips between dormers more than the hipped roof does; the roof is over the 4000
budget (tile courses). Module: `LOOKS[3]` wallH 4.5, rise 4.7, roof `SmoothPlastic`; windows, lanterns, dormer and gablet
windows moved in `Garden.luau` (re-run the openings for the body's cuts).

In the game (2026-11-22, StudioTest, levels 21 and 30): uploaded; the windows at level 21 (the roof on the stone walls)
and level 30 (the roof on the storey) stand at different heights, so `openings.json` holds `GardenRoof3` (23, level 21)
and `GardenStorey3` (26, level 30) beside `Garden3` (both, for the body), and `window_cut` takes a piece's own key
first: one key for both cut the level-30 windows into the level-21 dormers' tiles and the level-21 back round window
into the storey's back wall. Open glass in Play: 23 of 26 at 21, 26 of 29 at 30, as recorded. The back's gablet stood
on air (the front's is on the raised arch wall): the same raised stone and coping now stand under it at the back. A
player inside walked out through the side window (its sill 2 studs over the floor): `Architecture`'s `b.finish` now
makes every opened pane solid, and the side and both front windows stop him; the arch lets him in. Body 5302, roof
9901, storey 11609 triangles after the cuts (the exact boolean re-triangulates every tile island a cutter's box
touches). Shots: `review/garden-era3-std-l21-front.jpg`, `-l21-back.jpg`, `-l30-front.jpg`, `-l30-back.jpg`.

### The owner's notes on era 3 (2026-11-22): built as a building, not as the sheet

His words: the sheet "có nhiều điểm vô lý trong thiết kế", so weigh architecture and structure; windows too big for
their walls; horizontals and braces that meet nothing, a timber lying on a stone wall; patches of different stones;
tiles missing in front. What changed:
- **One masonry storey.** Front, sides and back are limestone ashlar on every face: the side walls' plaster and
  timber framing are gone, and the plinth, quoins, voussoirs and backing are one stone (`mats` era 3: `lower` and
  `stone` both `Limestone`; was brick and cobblestone). No timber touches the stone: the long-eave plates over the
  stone walls became a stone cornice (`GardenRoof3_Frame`, painted as the frame stone); only the storey (30) keeps
  its plates. Block courses and quoins stop 0.2 under the eave (`QT`): they poked through the tiles as white flecks.
- **Windows inside their panels.** Ground floor 0.8 (the back's middle pair 0.5, the bay 0.5), each between a quoin
  and the arch's ring with a margin; storey windows 0.48 between the studs, centred between the sill rail and the
  lintel; dormer windows 0.33 x 0.42 inside their cheeks; side dormers 0.28 x 0.34; the gablet's round window 0.5.
  The back's dormers are the front's turned half way round, so their windows are at -x (at +x they hung 0.7 off
  their faces, already wrong in the first remodel).
- **The storey frame lands on itself.** A sole beam all round on the stone wall's top, a sill rail, posts at the
  corners and under the gablet's cheeks from sill to plate, studs at 3.36 and 5.34 from sill to lintel, one lintel
  line across, the plates under the eave line (`hfb`, `hsb` measured from the roof's own pitch). No member floats.
- **The roof closed in front.** The hip's tile courses run to the gablet's cheeks (`xv_`): the hole up to its eave
  is shut; the eave rows stop at the raised arch wall (`CR`) instead of crossing in front of it.
- **The arch's ivy** (13): the top blooms stood on the storey's wall above its sole beam. Then the owner, on the
  shots: "phần vòm cửa màu xanh và mấy quả cầu màu trắng có thể bỏ đi": the green band over the arch and all its
  white blooms are gone; the Meshy ivy up the two front corners stays as level 28's step.
- **The front hips' tiles were inside out** (his next note, on a close shot of level 30: "tại sao phần này không có
  mái ngói và nó phẳng lỳ như thế"; most likely what "phần mái ngói phía trước mặt bị thiếu" meant too). The
  elevations showed tiles, but 31 of the 39 open tiles on the front hip (`GardenRoof3`; 36 of 47 on `GardenStorey3`)
  were wound inward. Roblox draws one side only, so the slope showed its bare slab. An open tile (`tile_solid`, no
  bottom) gives `recalc_face_normals` no inside to find. Now `granary_pieces.build` turns every open island of a
  `_Roof` object to face up after the window cut (`tiles_up`, printed as `tiles turned up: <object> <n>`: 38 and
  48 here). Checked in the exported FBX files, every region of both roofs up, then in Play at 21 and 30.
Openings: `Garden3` 37 (levels 21 and 30), `GardenRoof3` 23, `GardenStorey3` 29. Triangles: body 5678, roof 8074,
storey 9583. Proved in Play (StudioTest, levels 21 and 30, front and back, a close look at the jetty): one stone,
no flecks, every window in its panel and open, no error in the console. Also seen: the windmill tower wears the
same limestone (its colour field is the body's `lower`). The shots above were replaced by this round's, plus
`review/garden-era3-std-l30-roof.jpg` (the front roof close).
