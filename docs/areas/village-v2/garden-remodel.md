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

## Era 4 (level 40)

Built as a building from `views/garden_views_era4.webp` (`garden4()` in `tools/blender/landmark_bodies.py`, called from
`garden_set(4)`; the Kitchen's era 4 is its worked example). Measured on the front with a pixel grid: the 600 px of the
hall are 18 studs (33.5 px a stud); the plinth 30 px (1.0), the glass to 285 (5.5 over the floor), the head beam to 258
(6.4), the vault's crown 150 (9.6, so rise 3.2), the great arch 215 px wide (half 3.2, springing 3.9, its top meeting the
beam at 5.5), the gable ring 300 px (half 4.4, crown about 9.9), the clerestory 200 px (half 3.0, crown 11.4), the
finial's top 13.6, the pipes level at 11.0 and out to x 5.2, the lanterns at x 4.2 (a gold plate over each). A glass
barrel vault over glass walls in a steel grid (cells about 1.1), ONE great open arch in the front, a double door in the
back, the sides in four bays (end bays braced, the middle two arched). Footprint kept: 18 wide (the old aisles' outer
walls) and 10 deep (`HZ` to `zb`); the nave (hw 5.4) and its aisles are one hall now, `hw` 9. The sheet's side views are
about 16 deep, so the sides read shorter: INFERRED, the plot ends at the fence behind (`zb` 28.5, the tower beside it).

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | glass walls in a grid, a head beam all round with gold plates, posts at the corners and every 2.5 on the sides | a nave (hw 5.4, wall 9.4) between two aisles, part walls, a glass nave clerestory | one hall: `Wall` glass 1.0 to 5.5, `Beam` posts (corners 0.9, bays 0.5), the head beam 5.5 to 6.4, sill and middle rails in front of the posts, rivets one a joint |
| plinth | dark steel blocks, a proud block under each corner post | brick `Lower` slabs and a `Frame` cap | `Stone` (the module's slate; `Lower` is the gate piers' brick) in `pblock`s 1.0 high |
| front | one great open arch ringed in steel under the raised gable ring, lanterns beside it | open nave, a fan of bars, a tie beam | `arch_core` glass piers round the open arch, a steel ring 0.5 wide and jamb posts, the gable ring (half 4.4) with its mullions and a gold boss, the vault's end glass and rib; the lanterns hang on arms at x 4.2 (the module's) |
| back | double door under the same gable | a glass wall | `Board` leaves in a steel arch (half 1.7, top 4.2), two glass panes, a seam, gold handles and a gold keystone; the plinth stops under it |
| vault | barrel in ribs and purlins | tiled/glass vault of parts | `Wall` shell (24 sections), seven ribs, nine purlins, a rivet where the crown's purlin crosses each rib |
| clerestory | glass box on the crown, arched ends, gold finial | a lantern vault of parts | `Wall` glass between mullions (the lit panes are the glass, no neon), arched ends in a ring, a glass barrel with three ribs and a gold ridge, the gold finial (a lathe, top 14.0) |
| pipes | two copper pipes bending over the roof | none (a pipe from the tower at 18) | `Copper` (new field): out of the clerestory roof at 11.0 to x +-5.2, an elbow, plumb into the vault, a flange at each end, at z 24.3 (the side views put them in the back third) |
| side lanterns | one at each side's front corner | module | the same two front lanterns seen from the side (they hang in front of the face); nothing added |

Module (`Garden.luau`): `LOOKS[4]` hw 9, wallH 6.4, rise 3.2; `GlassWall` joins `SHELL` (the ghost colliders: the back,
the sides, the front piers and the lintel over the arch; nothing else of the old nave, aisles, vault or fans is built);
`bodied` also reads `_Beam` (the greenhouse has no roof field); `Copper` is a slot (`L.accent`, Metal); the lanterns
moved from x 2.6 to 4.2 on arms from the head beam; the ivy trellis (13) stands on each front pier (x 6.3) and the two
pots by each side wall inside the hall (they were outside the old nave); the tower's pipe (18) ends on the plinth's
face (x 9.3); the shelves keep clear of the back door (2.05); the old `fan` helper went with its only user. No windows:
the era's walls are glass, none of its `ours(` or `b.window` calls were in this branch (so no `openings.json` key).

Absurd points of the sheet (item 29) and what a builder does: the rivets are gold on the sheet, dark iron by rule
(24), and fewer (the audit's density); the sheet's depth (16) against the 10 the plot gives, kept at 10; the vault's
front end shows concentric arcs of bars, built as one end rib and the gable ring; the front and back are two views of
the same two pipes, so they are one pair; the side views' lantern at the front corner is the front's own.

Glass seen from outside (2026-11-23, in Play): the vault's near slope looked empty. A script count found no face wound inward (every island of the Wall has a positive signed volume, the Kitchen's too), and the shell is closed (0.12 thick), so both sides already show. A second look: the slope is tinted but see-through, as a glasshouse is; nothing changed.

Triangles: body 10,072 (Beam 6,360, Wall 1,224, Gold 844, Stone 560, Iron 540, Copper 488, Board 56). Audit: every face
`ok`, the smallest area 192 sq studs a head (sides).

Still differs: the glass is one thin pane a wall (the game's transparency), not panes in cells; the sheet's gold rivets
along the head beam and ribs are four or six dark ones a face; the vault's end shows no concentric bars; the sheet's
plinth blocks are taller and chunkier; the building is 10 deep (sheet about 16); the interior is the module's (shelves,
bench). Not seen: Studio or a phone (the four elevations and the iso only: `GardenBody4_*.png`). Slots to upload:
`GardenBody4_Stone`, `_Wall`, `_Beam`, `_Gold`, `_Board`, `_Iron`, `_Copper` (`mesh = 0` until then, the old five are
gone from `village_ids.json`).

## Steel and pipes (2026-11-23)

Ranks: end rib, eave and rail thickest (FM 0.726), vault ribs 0.46 wide, posts 0.45 set back, purlins and glazing bars 0.14 wide / 0.1 deep, braces 0.23. Ribs land on the eave beam; purlins stop between ribs. Rivets (r 0.13) on the middle line: 4 on each long face at the post rails, 6 on each side's lower band, 2 on each side's upper band, 7 along the ridge; audit ok.

Pipes: the two roof pipes now start in a vent box on the clerestory wall (collar at its face), run straight 6.4 out with a ball elbow, drop to a saddle on a vault rib with a boot collar (before: ends on curved glass). The water tower pipe now ends in a collar sunk into the plinth wall at FLOOR+0.55 (before: touching the face); its riser has a collar at the base. Rebuilt and need upload: `GardenBody4_*` (7 slots, `mesh = 0` until then).

## Era 5 (levels 41 to 50), 2026-11-23

Sheet `views/garden_views_era5.webp` (2 x 2: front, left / back, right), the front gridded every 10 px
(`tools/map/sheet_grid.py`). Scale: the front's 640 px are the house's 20 studs, **32 px a stud**; heights from each
view's ground line (the lawn: front and left y 470, back and right y 945). Builder `garden5()` in
`tools/blender/landmark_bodies.py`, called from `garden_set(5)` as `garden4()` is for era 4 (the old inline palm house
is gone); it uses the capital's moulds (`cl_pilaster`, `cl_entablature`, `cl_column`) and `arch_core`, `ring_band`.

### Measured (drawn / before / new)

| What | Drawn | Before (parts) | New |
| --- | --- | --- | --- |
| Front width | 20 (640 px) | hall 11 + wings to 20 | 20 (`hw` 10), one block |
| Depth | about 14 (side views 440 px) | 10 | 10: INFERRED, the plot |
| Plinth | 0.62 | 0.5 stylobate | 0.6, cap to 0.72; the front's 1.8 deep under the columns |
| Columns | 4 free, x 4.6 and 9.3, capitals to 5.7 | 4 at 3.5 and 5.3 | 4 at 4.6 and 9.3, r 0.45, 0.72 to 5.6 |
| Entablature | 5.7 to 6.9 | a slab 8.8 to 9.8 | 5.6 to 6.95 all round, 1.2 out over the columns |
| Great arch | half 3.16, spring 4.06, crown 5.56 | half 2.6, spring 5.2, R 2.4 | half 3.2, spring 4.0, crown 5.3, archivolt to 5.6 |
| Pediment | base 6.9, apex 9.5, half 5.3 | tiled gable 9.8 to 13 | marble, 6.95 to 9.5, eaves x 5.3, roof 1.6 deep |
| Hall attic | top 7.97 (back, sides) | none | x 5, 6.95 to 8.0, cornice and gold band |
| Wing windows | 2.5 x 3.9 at x 6.85 | 3 per wing at 0.85 | `Window_Palace` 1.0 at x 6.95 (front), 7.05 (back) |
| Side windows | one big, two small | one | big 0.95 at z +2.7; small 0.42 at +6.3, +8.1 |
| Back | door 2 x 3.1, three small windows over it | plank door | plank door (Shutters, brown) 2 x 3.6, three 0.42 windows at 5.1 |
| Wing domes | r 2.27 at x 6.9, top 10.6 | r 1.85 on wings | r 2.1 at x 7.4, z +3.4, on the deck at 6.95 |
| Great dome | r 4.85, base 8.6, top 14.2 | r 3.6 on a drum to 15.6 | r 4.4 on the attic deck (drum 8.0 to 8.5), z +5.7 |
| Emblem | wreath 3.3 x 2.1, smiley 1.1 | laurel 0.5, slime 0.75 on a shelf | laurel 0.34 (1.8 x 1.5), slime 0.45, inside the tympanum |

### The sheet's absurd points, and what is built instead (item 29)

- The wreath runs below the pediment's base onto the arch's crown, over the entrance: built clear inside the tympanum
  (6.95 to 8.7 at its middle), its width measured against the pediment, not the front.
- Its lanterns hang over the arch's shoulders, inside the opening: hung beside it (x 3.75, under the entablature), so
  nothing stands over the entrance.
- The pediment's horizontal cornice is broken by the arch: built whole, the archivolt's gold edge meeting the
  entablature's foot.
- The domes are glass with gold ribs, drawn as part of the house: they stay the ladder's features 24 and 25 (the kit's
  `RoyalDome` at 0.75 of its height, its shell in Glass), so levels 41 to 49 show the flat decks.
- The sheet is about 14 deep; the plot gives 10, so the side views' two bays are compressed into one big and one
  two-window bay.
- No rivets: marble and gold have none. No pipes: the sheet has none, and the tower's era-4 pipe was never this era's.

### Ranks (marble)

Entablature (1.2 out at the front over the columns) > pilasters (0.8 wide, 0.3 proud) > plinth cap > attic cornice >
course lines (0.04 proud, every 1.15, broken round windows, arch and door).

### What the module does (`Garden.luau`, era 5)

- `LOOKS[5]`: hw 10, wallH 6.95, rise 2.55; `shutters` brown (176, 112, 58, Wood) for the back door.
- Ghosts: `FrontWall` piers and the wall over the arch (`archWall`, half 3.2), `SideWall`, `BackWall` (to 8.0 in the
  middle), `WingRoof` (the decks), `Stylobate` (0.72, a step beside the arch); invisible `ColumnStop`s at the four
  columns; a visible `HouseFloor`. The old wings, balustrades, columns, entablature, gable roof and its ridge rod went.
- Lanterns (wall lamps 0.6) at x 3.75, y 4.9; the ivy (13) at x 9.3 behind the outer columns.
- 23 the laurel and slime on the tympanum, foot 7.25; before 23 a gold boss there.
- 24 drums 1.9 round on the wings' decks at x 7.4, z 21.9, domes 2.1; 25 a drum 4.2 on the attic at z 24.2, the dome
  4.4. The palm under the old dome went (it was hidden inside it).
- The shelves inside the hall's middle bay (half 4.4), the back door 1.2 clear. The unused `column` helper went.

### Windows (ours, `Window_Palace`, both faces)

Front x 6.95 and -6.95, y 3.1, scale 1.0; back x 7.05 and -7.05, y 3.1, 1.0, and x -1.7, 0, 1.7, y 5.1, 0.42; sides
x 10 and -10 at z 21.2 (y 3.1, 0.95), 24.8 and 26.6 (y 2.4, 0.42). 26 openings (13 windows), written into
`openings.json` as `Garden5` for the build (26 of 26 cut), to be replaced by the preview's list.

### Numbers

GardenBody5: 7,628 triangles (Stone 1,024, Wall 1,540, Beam 2,804, Gold 2,188, Shutters 72), 5 meshes; RIVETS none.
Config rows: `GardenBody5_Stone`, `_Wall`, `_Beam`, `_Gold`, `_Shutters` (`mesh = 0` until the upload); `_Roof` and
`_Glass` removed.

### Rounds

1. First build, 7,624: the front overlay (`sheet_compare.py`, ground 470 / 560, 32 / 31.3 px a stud) matched the width,
   columns, entablature and pediment; the arch's crown stood 0.5 under the sheet's.
2. The arch to spring 4.0, rise 1.3, its archivolt thinner (crown 5.3): 7,624.
3. The back's three small windows were half under the middle's entablature in the cut: down to 5.1: 7,628.

Still differs: the sheet's windows are taller (ours are the standard frame), the wreath smaller, the plan 10 deep not 14,
the domes are the kit's dome, not the sheet's riveted glass. Not seen: Studio, Play or a phone.

## Plants, the inside and the yard, every era (2026-11-24)

The owner: "thiết kế lại nội thất và ngoại thất của khu nhà vườn ... cây ăn quả, chậu hoa, chậu trồng cây ... dụng cụ
làm vườn ... phù hợp với từng giai đoạn", then "một số cây và chậu trang trí, dây leo được thiết kế rất sơ sài ... sửa lại
chúng toàn bộ". Every code-drawn ball plant in `Garden.luau` is gone (pergola ivy, leaf balls and grapes, bush pots,
lean-to and cold-frame pots, corner ivies, topiaries); the house keeps only its light.

New Blender pieces (`tools/blender/garden_interior.py` / `.ps1`, uploaded, rows in `Config.LibraryKit`;
`GARDEN_ONLY=Name,Name` rebuilds only the named ones):

| Piece | Where | Real size |
|---|---|---|
| FruitTree1-5 (apple, pear, plum, orange, lemon; straw ring to marble tub) | orchard by the seat-side fence; from era 3 two young ones in tubs in the hall (`PottedTree`) | 4.5 / 4.5 / 5.5 / 4.6 / 5.8 m; tubs 2.8 m |
| PotGroup1-5 (clay, glazed, stone, iron and glass, marble) | by the house front, the lean-to, the cold frame, the hall | 0.8 m |
| BushPot1-5 | flanking the path at the door (9), cones by the gate (21) | 1.6 m, 2.1 m from era 3 |
| VineTrellis1-5, VineCanopy, GrapeBunch | the pergola (11), the house's front corners (13) | 1.8-2.6 m; bunch 0.6 m |
| PottingBench1-5 | the hall, one by the back wall, a second facing it from era 3 | 1.9 m, 2.3 m from era 3 |
| GardenTools1-5 | before the work yard's shed | 2.0 m, 2.3 m from era 3 |
| HerbRack, GardenShed1 | era 1's lean-to; the hamlet's own shed | 0.5 m; 4.1 m |

The owner's placement notes (2026-11-24): the side works (shed, bench, lamp, flower beds) stand against the side fence
and the middle stays open (`WINGS`); "nobody sets pots in the middle of the way in", so the bush pots flank the path
(`BUSH_X`). Resized to real as well: tool rack, shrubs, storage shed, benches, robot scarecrow (1.7 m), tool store.

Proof: `prop_overlaps` OVERLAPS 0 and `prop_scale` all ok at levels 1 5 10 11 15 20 21 25 30 31 35 40 41 45 50 (only
the era-5 pediment's slime relief, not a yard statue). `scale-checker` rounds: 1 grew the later eras' trees, bush pots,
bench and tools; 2 asked for a filled hall (second bench, potted trees, pots: more real-size things, not bigger ones).
The glasshouse trees stay 4.6 m: wider crowns meet at the orchard's 12-stud spacing.

The water tower's spout and chute (the owner: "trông quá là thô kệch"): Blender `WaterChute3-5` (stone and iron;
riveted steel, brass and a copper spout with its valve wheel; marble and a gold scallop spout), worn by `basin()` in
`Garden.luau` at the wall's foot at `1 / houseScale`, so they are real after the house grows: spout 4.1 m up, a 1 m
flume on a pier standing on the basin's near wall (the basin moved in to 2 units out to catch the pour). The old parts
remain only if the meshes are missing. Round 3 of `scale-checker`: `SCALE OK`.
