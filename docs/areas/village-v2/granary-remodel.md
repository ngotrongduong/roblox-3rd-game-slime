# The Granary remodelled against its four-side sheets (the owner's marks, 2026-11-18)

The owner on `review/sides-granary.jpg`, 40 of 100 ("chỉ được cái vỏ bên ngoài hơi giống thôi"):
1. The timber frame of every side lacks the drawing's members; posts and beams far too thin.
2. The hall's length and width are not the drawing's proportions.
3. The silos lack the detail on their bodies.
4. The thatch is wrong; its edges must not bulge as a round tube (the `roll` along the verges and the ridge).
5. Era 4 lacks its copper pipes; its steel frames are wrong in size and shape.
6. Most window frames are not the design: his five Meshy windows replace every window (`art/models/windows/meshy`,
   one an era: log frame lashed with rope, green-painted timber with gold studs, stone arch with a keystone, riveted
   iron with a gear, marble with columns and a crown).
7. Every emblem of every house is poor: wrong proportion, size and place.

Measured on `views/granary_views_era<N>.webp` with a pixel grid (one quarter is 627 px; the hall's width is the
scale: era 1, 330 px = 17 studs, 0.0515 stud a pixel). The sheets' four views do not always agree (ChatGPT): where
two disagree, the one that agrees with a third wins.

## Era 1 (level 10)

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall width / depth | 17 / 17.8 (left view 387 px, right 305, back 322 for the width) | 17 / 12 | 17 / 18 |
| walls (top of the plate on the eave sides) | 7.5 | 9 | 7.6 |
| roof pitch (rafters) | 0.86 | 0.88 | 0.86, rafter apex 14.9, thatch top 16.1 |
| eave overhang / verge overhang | 1.85 / 1.3 | 1.5 / 1.5 | 1.85 / 1.3 |
| thatch | 6 courses a long slope, each a hanging fringe; the verge a ragged fringe; a flat saddle on the ridge | 5 courses, round rolls on verges and ridge | 6 courses, no rolls |
| posts / plates and rails / rafters | 0.95 / 0.75 / 0.8, about 0.3 proud | 0.42 / 0.45 / 0.5 | as drawn |
| front frame | corner posts, door posts at +-4..5, a sill rail 1.9-2.7 in the side bays, the tie beam 7.6-8.4 past the corners, the door's timber arch springing at 5.8, crown 7.3 | thin | as drawn |
| gable | louvred vent 4.9 x 3.9 on the tie beam, a king post from its top to the apex, two struts | small hatch | as drawn |
| stone foot | 1.75 high, blocks | 1.2 | 1.75 outside (the floor stays 1.2) |
| side walls | 4 posts, 3 bays of 6, a window in each bay (sill 3.2, head 6.3) | 3 windows, thin frame | his era-1 window, 3 a side |
| back | a plank door with a Z brace, a window either side, the gable as the front | | his window |
| tower | 5.3 wide; band at the roof line 15.7-16.4; clock 3.2 across at 18.4; body top 20.2; cap 7.8 wide, 3.6 high; knob and flag to 27 | taller body | as drawn |
| silos | 2, 5.3 across, on a stone ring of two courses (1.45 to 2.2 in the views), drum top 14.4, 6 iron hoops with rivets, an upright strap seen a little off the middle of each face (zoomed on every view: the back view's lean-to hides half), a rivet where each strap crosses a hoop, staves light and dark; straw cap 6.4 across with a rolled knob | 4.6 across, 8.5 high, plain | `GranarySilo1` from Blender (ring 1.75, as the hall's foot): 6 hoops over 4 straps 15 degrees off the axes, rivets their own bright mesh (`_Rivet`, 0.3 on the crossings, 0.2 every 30 degrees); two diagonal at the hall's back-right corner (-7.4, 21.8) and (-13.2, 25.8), clear of the back verge |
| lean-to | along the right wall, out 7.6, from the wall at 7.3 down to 4.4, z 3.5 to 18, 3 posts with knee braces, a two-rail fence | out 6.2, z 1.6-10.2 | z 4.4 to 18.2 (a window before it at z 2.4), 7.6 high at the wall, slope 0.42 |
| lanterns | high in each front side bay (x 6.2, middle 6.0) | parts, low | the owner's `WallLantern_Iron`; a planter (`FlowerBox_Pink`) under each from level 9, where the front windows' flower boxes were (the front has no windows) |
| windows | sides and back as above; none on the front | parts | `Window_Log` (his), middle 4.75: z 3, 9, 15 on the left, z 2.4 on the right, x +-4.9 at the back |

The code: `granary1()` and `granary_silo1()` in `tools/blender/landmark_bodies.py`; `LOOKS[1]`, `LEAN_1`, `SILOS_1` and
the era-1 branches in `src/server/Granary.luau` (the clock 0.3 of the tower's width, its cap just over the dial).
The footprint grows behind with the silos: z 29.9 drawn (65.7 at the house scale), x -17.5.

Colours, measured on the sheet and tuned in Play: the thatch a golden straw 238 172 60 (all six houses' era 1 with
it), the door and the dark staves 178 100 48, the light staves 222 134 62, the iron a warm grey 146 130 122 in Metal,
the rivets 222 216 208. The owner's `Window_Log` wears a toned copy of his picture (`Window_Log_toned.png`, texture
`MeshyWindowLog`, made by `tools/map/tone_wood.py` at 0.8 0.8 -7): its logs now match the posts.

Seen: the four sides in the Edit preview and the front and the silos in one play test at level 10, daylight.
Not seen: a phone, the village layout round the deeper footprint, eras 2 to 5 (next, one by one).

The joint audit (SKILL item 22, 2026-11-19): every member already ran to what it meets (the tie beam and the wall
plates flush with the corner posts' faces, the queen and king posts into the rafters, the arch's ends on the door
posts), so only rivets were missing: the queen posts' heads on the rafters, the king post's foot and head, the vent's
sill under its stiles, the arch's feet and crown, the back door's head over its posts, the sill rails at the corner
posts and either side of the back door, the lean-to's beam on each post, its rails through them and each brace's head,
and the clock tower's string course and top beam over each corner post on all four faces. A rivet on a sill rail sits
at its own face (`RAIL`), not the posts'. One rivet where the lean-to's upper rail and the braces' feet meet the post
(two side by side read as a cluster). Seen in Play at 10 (`review/granary-era1-joints-*.jpg`).

## Era 2 (level 20)

Scale: the hall's front between its corner posts is 20 studs (274 px, 0.073 stud a pixel); the back view is drawn
wider and lower (its heights x 1.3). The views disagree on the wing: the front and the back draw it with gables to the
front and the back, the left one with one great gable to the left; the model has all three (a cross roof). The silos
stand side by side along x in three views, along z in the right one: along x.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall width / depth | 20 / 21.8 (right view 298 px, left 300) | 20 / 14 | 20 / 21 |
| walls, ridge, pitch | 11.5, 21.6, 0.94-1.05 | 9.4, 18.9 | 11.2, 21.6, 1.04 |
| front frame | red posts at the corners and by the door, a red X panel under and over each lantern, a green tie beam | thin green bands | as drawn, posts 0.8 |
| great door | 9.9 wide, crown 9.9 over the ground, a ring of red brick 1.1 thick down to the ground | 8.6, 7.2, thin ring | 9.6, 8.6 over the floor, voussoirs |
| gables | studs beside the window, struts and a counter brace (an X), a king post over it, red tile verges | thin, green boards | as drawn |
| wing | two storeys, a pent roof over the ground storey, its own gable to the front (apex 22.8), the back the same, a great gable to the left; X braces in its bays | one low storey, 6 + 3.6 | 9.5 out, 19 long, walls 16.8, ridges 21.6, the cross ridge into the hall's |
| porch | z 4.8-29 on six posts with knee braces, 10.2 to 6.6 | lean-to of 3 posts, z 1.6-10.2 | z 4-21.4, six posts, 9.2 to 5.6 (under the hall's eave) |
| tower | 7.3 wide, 7.2 from the front, clock 4.4 across at 25.5, cap 9.1 wide, eave 28, apex 33 | 6.5, at 7.7, spire 6.5 | 7.3, at 7.2, a flared cap 4.6 high |
| catwalk | a railed deck along the ridge from the tower to the first silo, in all four views | none | deck at the ridge, x -3.65..-7.6, z 8.6-22.6 |
| silos | two, 6.9 across, drum 12.8-22.6 on a timber stilt frame (legs, ring beams, X braces, a deck), two iron hoops with rivets, four straps; a squat teal cap to 25.9, a gold knob | 5 across, 10.5 high on the ground, tall cones | `GranarySilo2`, at (-8.6, 26) and (-15.6, 26) (their decks clear the back verge), caps 3.3 high |
| back | a door 3.4 by 5 under a red tile hood, windows each side, red X panels outside them, three windows over the tie beam | small door | as drawn |
| windows | green frames | parts | the owner's `Window_Green` everywhere (dormers too) |
| dormers | two alike on the right slope, mid-roof | small + a big wall gable | both big, z 8.5 and 16.3 |
| colours | wood of the door, porch, stilts and catwalk 165-185, 99-114, 47-49 | door 146 96 56 | one wood 172 104 48 |

The code: `granary2()` and `granary_silo2()` in `tools/blender/landmark_bodies.py` (era 2 left the shared
`granary(era)`, which still builds eras 3 to 5; its `PAINT[2]` stays); `LOOKS[2]`, `LEAN_2`, `SILOS_2`, `SILO_2_TOP`,
`ZT_2` and the era-2 branches in `src/server/Granary.luau` (six porch posts, the silos on their stilts with invisible
stops for the drum and the four legs, the owner's `Window_Green` in every window and both dormers, the lanterns and
banners where the sheet hangs them, no part gable or wing eye over the body's own). The hall's left slope is cut where
the wing's cross roof meets it (`a_from`), so no eave runs through the wing.

Colours: the walls cream 242 226 196, the timber green 70 140 104 and 52 112 84 (deeper than the sheet's sage 108 138
100, kept so it matches the owner's `Window_Green` frames), the brick red 184 72 56, the silos' staves 240 186 108 in
Wood (in WoodPlanks the sheet's pale tan read grey-brown in Play), the iron 146 130 122.

Seen: the four sides in the Edit preview beside the sheet (`review/granary-era2-sides.jpg`, the silos there still in
their first, greyer colour) and the front in one play test at level 20, daylight (`review/granary-era2-play.jpg`); in
Play the great door walks in, the right wall stops from inside and out, and the wing opens into the hall as before.
Not seen: a phone, the other levels of era 2, the porch and the back in Play.

2026-11-20 (item 28, the owner's note on the gables): every era-2 gable has two rafters flush under the roof from the
apex to its end, the Kitchen's way; the struts set lower and the plaster strip under the roof are gone, the back gable's
small windows moved in under the rafters (4.3, 0.62). The tile is the sheet's size (item 27, "vừa thô vừa to").

2026-11-19 (items 24, 25, 27): era 2's roofs are the shared `TILE`, its timbers stand by rank, and its rivets are gable
framing, X crossings, one a porch post and the tower's (audit clean, bar the silo's hoop bolts). The owner's note on the
roofs ("textture và cấu trúc của mái nhà cần phải đồng bộ"): the roof is SmoothPlastic as the Kitchen's, and the
valleys are cut (the hall's left slope, the cross roof and the wing's own roof stop where their planes meet; 3,407
triangles of roof).

The joint audit (SKILL item 22, 2026-11-19). Faults found: every X panel's diagonals ended square 0.12 short of the
bay's corners (a plaster notch in each); the hall gables' studs and king posts ended square under the slope (a wedge
of plaster over each), and both king posts stood on nothing over the window; the front gable's counter brace ended in
the plaster past the strut; the back gable's struts ended square; the wing gables' king posts stopped short of the
apex; the cross gable's king post floated on its window and its collar ran into the tiles; the red X before the porch
stopped 0.3 short of the corner post; no rivets but on the tie beams and the wing's plates. Now: `xpanel` cuts each
diagonal on the posts and rails, laps one under the other, a rivet near each end and on the crossing; studs, king
posts and the cross gable's posts and collar cut along the roof's underside (`roof_cut`, `wcut`, `ccut`); a head rail
over each gable window that has a king post on it (the front's at 16.2, the back's at 15.15, the cross gable's at
19.26, its window lowered to 18.4 and 0.62 to fit under it); the counter brace runs to the roof; a rivet where every
post meets a rail or a plate, on every stud's foot and every head rail's end, on the porch's beam, braces' feet and
heads, the tower's string course and top band. The module's back windows (0.94) and the wing's upper ones (15, 0.74)
now fit their bays instead of lying over the posts and rails. Seen in Play at 20 (`review/granary-era2-joints-*.jpg`).
The owner's note the same day ("cho cái cửa sổ hình tròn để nó đỡ nhàm", the wall under it all square windows): the
cross gable's window is the round `Window_Round` in the era's timber (0.55 at 18.4), its opening in `openings.json`
re-cut round in GranaryBody2 (`review/granary-era2-round-window*.jpg`).

## Era 3 (level 30)

The sheet: a stone ground storey under a half-timbered one, a steep front gable with a smaller gable over it, a clock
tower behind the ridge, a crenellated stone corner tower at the back left (+x), three stone silos on timber stilt
frames behind with gold bands, a porch along the right and a jib with a hook.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | 22 wide, 23 deep, stone storey 9.6, eaves 13.8, a hipped roof with a gablet in front | the shared `granary(3)`, a plain gable | `granary3()`: hw 11, d 23, rise 6.6, the hips cut where the gablet and the wall gable meet them |
| front gable | a gablet 11.4 wide up to 20.1 over the timber storey, studs, a collar, braces, a king post | none | gw 5.7, studs at ±2.6 to 15.1, collar ±2.9, braces, king post |
| great door | 7.4 wide, crown 6.2 over the floor, a stone ring of voussoirs, leaves open | thin ring, keystone | ring 1.8 deep, 11 voussoirs and a keystone, the module's keystone off |
| stone | ashlar blocks, quoins at the corners | flat Limestone | ashlar pillows, quoins |
| corner tower | a round stone tower 3.5 across at the back left (x 13.8, z 22), a corbelled crenellated top, a red cone | a square part turret | `GranaryTurret3`: drum with staggered joints, 16 corbels, 12 merlons, the owner's `Window_StoneArch` five times, a red cone and a flag |
| clock tower | behind the ridge (z 10), 6.2 wide, a flared red cap | at the old spot | zt 10, the clock 0.27 of its width |
| silos | three, 5.7 across, stone blocks, a timber stilt frame with X braces, a gold band, an iron hoop with rivets, a pipe, red cones | wood on the ground | `GranarySilo3` at (-9, 26.4), (-15, 26.4), (-21, 26.4); the third from level 26 |
| right side | a wall gable over the middle bays (to 18.7), a dormer | big part dormer | the wall gable in the body, one dormer at z 19.5 |
| sides | a two-storey wing with its own gable on the left, the porch on posts on the right | part wing | the wing in the body (6.5 out), the porch 1.0..22 at 8.0 to 9.6 |
| windows | stone-arched, warm glass | parts | the owner's `Window_StoneArch` everywhere, the gable's at 1.25 |
| fixtures | banners each side of the door, lanterns, ivy, flags on the tower and the turret | other spots | banners at ±8.8, lanterns at ±6.7 6.6, ivy on the wing, flags on the clock tower and the turret |

The code: `granary3()`, `granary_silo3()`, `granary_turret3()` and the helper `block_joints` in
`tools/blender/landmark_bodies.py`; `LEAN_3`, `SILOS_3`, `SILO_3_TOP`, `ZT_3`, `GABLE_3_TOP`, `TURRET_3` and the
era-3 branches in `src/server/Granary.luau`. Kept though the sheet has none: the small corbelled turret at the front
right corner (level 28), as nothing seen is taken away.

Seen: the four sides in the Edit preview beside the sheet (`review/granary-era3-sides.jpg`; the banners, flower boxes,
lantern panes and the jib hang more than 2.5 studs outside the footprint, which the preview cuts) and the front in one
play test at level 30, daylight (`review/granary-era3-play.jpg`, all of them there). In Play the great door walks in
and the right wall stops from inside and out. Left for the owner's marks: the sheet's ridge reads lower, its back
eaves lower, and its front shows the corner tower among the silos.
Not seen: a phone, the other levels of era 3, the back in Play.

The front's timbered storey, the owner's marks (2026-11-19: the hip's tiles ran across the gablet's window, "2 cái cửa
sổ nhỏ có thể bỏ đi, ô cửa giữa nhà thì có thể chọn khung cửa sổ vuông, sửa các thanh xà ngang xà dọc lại cho đúng
theo nguyên tắc"): the hip's eave stops at the gablet's verges and behind them starts 0.6 up the slope from the wall
(begun at the face, its first course's lip showed through the plaster as a red line); the two small windows went, their
bays a post (7.6) and a brace each; the middle bay between the studs holds `Window_Square` (1.1, in the era's beam
colour). Every timber meets what it runs to (item 22): plates from the corners to the studs, braces cut into their
corners, the gablet's rafters from the plates to the king post, the collar's ends cut on the rafters, a rivet on each
joint. 22 open, 2 dark (`openings.json`, "Granary3"). Seen in Play at level 30, close and whole
(`review/granary-era3-front-timbers.jpg`, `review/granary-era3-front-whole.jpg`).

The back, the sides and the towers, item 22 (2026-11-19). The back gable: the corner posts rise from the sill to the
roof, cut on it; the tie runs from the stud to the corner post, its end cut along the roof; a rafter each side from the
tie to the king post; the king post on the head rail, cut on the roof; a brace from each corner post to the sill. The
owner's mark there ("bỏ 2 cái cửa sổ nhỏ bên trên và thay cái ở giữa bằng cửa sổ tròn"): the timbered storey's two
small windows went and the middle bay (4.2 square between the studs, 10.4 to 14.6) holds `Window_Round` at 1.05. The
left: the plate cut on the wing's roof, braces cut into the posts. The right: plates and tie meet the wall gable's posts,
three braces cut on posts, the gable's rafters mitred at the apex. The wing: braces cut on the posts and the plate, the
end gable's plate cut on its rafters (the king post went: it stood in the window). The two gables' windows are round
ones (the owner's round one in era 2's cross gable, "để nó đỡ nhàm"): `Window_Round` at 0.65 in the right's wall
gable, 0.6 in the wing's. The clock tower's X bars run post to post, cut on the posts, the string course and the roof,
rivets near their ends and the crossing; the porch's knee braces cut under the beam, its rafters lined up with the
posts. A rivet on every joint; the sill's stand 0.1 proud (at the plaster's line they were buried in the sill). 15 open,
5 dark (the turret's, which is its own piece). Seen in Play at level 30: the back close and whole, the right, the left
and wing, the tower (`review/granary-era3-back-round-window.jpg`, `review/granary-era3-back.jpg`,
`review/granary-era3-joints-right.jpg`, `review/granary-era3-joints-left.jpg`, `review/granary-era3-joints-tower.jpg`).
Not seen: a phone; the silos' frames and the corner turret, their own pieces, are not audited yet.

### To the standard (2026-11-20)

Era 3 brought to the village's standard, as era 2 of the six houses was (landmark-build items 22, 24, 25, 27, 28);
masses and measurements unchanged.
- One tile: every tiled roof (hall hips and slopes, the wall gable's, the wing's, the porch's) is `tile_roof`,
  `verge_tiles`, `ridge_rolls` of the shared `TILE`; the hall's -x slope and the front hip are cut along their valleys
  (`cut`, `cut0`, `a_from`, split on a course line, error under 0.3 studs); the ridge rolls sit at the slab's apex + 0.2.
  The module: `roof = M.SmoothPlastic`, colour (198, 70, 58) for the roofs, the tower cap and the silo cap colour.
- Gable rafters (28): the gablet, the back hall gable, the wall gable and the wing gable each have two rafters flush under
  the slab mitred at the apex with a rivet; plates, studs and braces stop on their underside.
- Timbers by rank (25): plates thickest, posts 0.30 deep (0.62), rails 0.8 of the plate's, braces 0.32; the silos' stilt
  frames wear rails 0.8 over 0.62 posts.
- Rivets (24): gable framing, tower crossings, the porch beam over each post and the silo frames' X crossings; none on
  sills, corner posts, tie ends or brace feet; all r 0.15 (0.33 in game), iron. Audit: `ok` on all nine faces of
  `GranaryBody3` and the four of `GranarySilo3` (was SIZE on six faces).
- Windows unchanged: the owner's `Window_StoneArch` set, `Window_Round`, `Window_Square`; no old part window or drawn
  frame remained. `window_cut`: 15 of 20 open, the same 5 dark as before (the turret's own piece).
- Triangles: `GranaryBody3` 24,095 (was 22,488: Roof 3,178 -> 6,797 at the sheet's tile size; Beam 3,504 -> 3,372, Band
  3,968 -> 2,088); `GranarySilo3` 5,752 (unchanged). Far over the 1,500-4,000 of a building, as the body was; the
  tile is held to the sheet (item 27), so any cut is the owner's choice.
- Still differs from the sheet: the corner tower among the silos is a separate piece and not in this body; the
  wing's ridge roll still pierces the hall's eave slab near x 11-12 (existing geometry, hidden under the roll); the
  clock face and flags are the module's. Seen: the four elevations, the iso and a top plan of every roof junction
  (no bare slab, no tile running through another roof).
- In the game: `GranaryBody3` and `GranarySilo3` uploaded (the windows unchanged, so no new openings run). Seen in Play
  at levels 21 and 30, front, back, right side and from above: every roof tiled, the valleys clean, the ridges seated,
  no shell through a roof. Walked in through the great door from 45 out to the hall's middle; the side walls stop the
  player at 29.5 across from inside and 31.8 from outside, the back wall at 23.5 deep. No Granary errors in the
  console. Shots: `review/granary-era3-std-l30-front.jpg`, `-l30-back.jpg`, `-l30-side.jpg`, `-l30-top.jpg`,
  `-l21.jpg`. Not seen: a phone. Left as they were: the module's two part dormers (a small red-roofed box with a
  window on each side slope) and the clock tower's smooth pyramid cap (a tower cap is not a tile, item 27).
- The owner's notes, 2026-11-20, on the front at level 30: "thanh xà ngang ở 2 bên mái cần phải nâng lên cho sát với
  phần chân mái ngói", "2 lá cờ che khuất cửa sổ thì bỏ đi" and "các cửa sổ bị lệch, phải căn chỉnh lại". The plates either side of the gablet sat under the
  slab's line at their own face, 0.4 under the foot of the hip's eave tiles (on the hip's steep 1.2 pitch and 0.5
  overhang that foot stands behind the plate's face), plaster showing between: their top is now 0.02 under that foot
  (`h_foot`, the first course 0.2 down the slope and `t_roof` deep); the posts and braces under them run up to them,
  the gablet's rafters sit on them. The front's two long banners over the ground floor's windows are gone from era 3
  (era 2's at level 16 and the later eras' stay; the wing's two at level 29 hang beside its window and stay). Every
  window was checked against the stretch of wall it stands in: the front's two (x 8.8, pushed against the corner and
  the front's right turret) are now in the middle between the door's ring of stone and the quoins (x 7.6, under the
  timbered storey's posts), each lantern over its window's middle (it hung on the window's shoulder) and its flower
  box under it; the right's two under the wall gable (z 7.7 and 12.3, crowded on the middle post) in the middle of
  their bays (z 7, 13, y 11.8). The back's two stay at 5.8 (further out the first silo's frame stands before the
  left one); the left's, the wing's, the round ones and the dormers' were already centred. Openings run again
  (`Granary3`: 20 open, 2 dark), the body re-cut (15 of 20, the same five in the turret's own piece). Seen in Play at
  levels 21 and 30: `review/granary-era3-plate-flush.jpg`, `-windows-front.jpg`, `-std-l30-front.jpg`,
  `-std-l30-side.jpg`, `-std-l21.jpg`; no Granary errors in the console.

## Era 4 (level 40)

The sheet: a glasshouse hall, a tall brick storey under a band of glass in a riveted iron frame, a low slate roof with
a glass gable and the neon slime in it; a square glass clock tower with a ribbed dome; a glass conservatory with a
barrel vault on a stone balustrade on the left; a porch on iron posts along the right with a jib and a hook; three
glass silos of goo on iron frames behind; copper pipes from the silos' domes over the roof.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | 24 wide, 22 deep, brick to 10.4, eaves 13.6, ridge 21 (pitch about 0.6) | 23 by 17, brick to 5.8, a steep roof | `granary4()`: hw 12, d 22, wallH 13.6, rise 7.4, the shell's brick and glass kept as the game's |
| frame | heavy iron posts and beams, rivets on every member, X braces in the glass band | thin part posts | corner and door posts, a beam over the brick with rivets, glazing bars, X braces, foot courses |
| gables | iron verges with rivets, a tie, struts, glazing bars, the slime free in the middle | part truss through the slime | verges 0.9 wide, 8 rivets each, struts beside the slime, a short king post above it |
| great door | 10.8 wide, an iron ring with rivets, wooden leaves open | brick piers, a gold keystone | the ring and jambs in the body, the piers left out; the gear over the ring from level 36 |
| roof | blue slate courses, iron verge bars, an iron ridge with gold studs | flat slab | slate courses, riveted verges and ridge |
| clock tower | glass in an iron cage, 9 wide, a ribbed dome | 8 wide | the cage in the body (posts, legs, two ties, four bands, mullions) |
| conservatory | a barrel vault of glass on iron ribs on a stone balustrade, arched heads between its posts | a brick wing under a glass vault | out 9.5, 15 long, walls 8.8, rise 4.6: balusters, arched posts, 7 riveted ribs, purlins, a fan at each end; its walls all glass |
| porch | slates on five iron posts with knee braces, a jib, a pulley, a chain and a hook | three posts | `LEAN_4`: 1..20, 7 out, 9.8 at the wall; five posts as the body's |
| silos | three glass drums of goo on iron stilts with X braces, iron rings, straps, rivets, ribbed domes | on the ground | `GranarySilo4` at (-10, 26.8), (-16.6, 26.8), (-23.2, 26.8): deck 8, drum to 16; glass and goo are the game's |
| copper pipes | big copper pipes from each dome over to the roof and down to the porch | thin part rods | `GranaryPipes4`: one mesh, filleted bends, brass flanges; the old rods off when it is there; re-routed as one system 2026-11-19 (below) |
| windows | lit windows in the brick storey | part rows | the owner's `Window_Iron` four times at the back, once in the left wall behind the conservatory |

The code: `granary4()`, `granary_silo4()`, `granary_pipes4()` and the helpers `pipe3`, `collar` in
`tools/blender/landmark_bodies.py`; `LEAN_4`, `SILOS_4`, `SILO_4_DECK`, `SILO_4_TOP`, `ZT_4` and the era-4 branches in
`src/server/Granary.luau`. The boiler (level 37) moved behind the hall's back left corner, clear of the owner's window
in the left wall. Kept though the sheet has none: the turrets at the wing's back corner and the hall's front right
(on from level 31).

Seen: the four sides in the Edit preview beside the sheet (`review/granary-era4-sides.jpg`) and the front in one play
test at level 40, daylight (`review/granary-era4-play.jpg`). In Play (the house grown 2.14 times at that level, so the
walk's points are the grown ones) the great door walks in, the right wall and the left wall behind the conservatory
stop from inside and out, the conservatory's outer glass stops from both sides, and the hall opens into it.
Not seen: a phone, the other levels of era 4, the back in Play.

The joints, item 22 (2026-11-19). The gables: the struts stood 0.1 off the tie and ended square under the verges, and
the short king post over the slime stood on nothing. Now each strut is cut on the tie's top and the verge's underside,
the king post stands on a collar (17.94 to 18.3) cut on both verges and is cut on them at its head, rivets on every
joint. The sides' X braces stopped short of the posts, the rail and the plate: now each diagonal runs corner to corner
of its bay, cut on all four, one lapped behind the other, a rivet near each end and on the crossing. The porch as era
3's: knee braces cut under the beam with a rivet on each head, the wall braces cut on the rafters, the rafters (8 bays)
over the posts.

The copper pipes, the owner's mark ("điều chỉnh vị trí và hướng đi của các ống đồng nối giữa các silo và căn nhà ...
suy nghĩ nên kết nối thế nào cho đẹp và hợp lý chứ không phải cứ có ống đồng là được"). Before: a pipe slantwise from
the first silo to the roof, each silo's arched onto the next, two arched out of the roof and back into it by the tower,
one from the eave onto the porch's roof; none of them joined two things. Now one system: a short riser from each
dome's finial (a brass flange on it) into ONE main pipe level with the ridge (21.8) over the row; brass bands on the
two tees; past the first dome (x -6) it turns square to the hall, runs over the back eave and drops into the right
slope at z 21 through a brass boot; clamps half way along each run. Seen in Play at level 40: the silos' side, the
front right and the porch (`review/granary-era4-pipes.jpg`, `review/granary-era4-pipes-front.jpg`,
`review/granary-era4-joints-porch.jpg`, `review/granary-era4-joints-side.jpg`, `review/granary-era4-joints-gable.jpg`).
Not seen: a phone; the silos' stilt frames and the boiler behind the left corner not audited.

### To the standard (2026-11-23)

Era 4 brought to the village's standard, as eras 2 and 3 were (landmark-build items 22, 24, 25, 27, 28, 29); masses,
measurements, windows and pipes unchanged.
- One slate: the new shared `SLATE` mould next to `TILE` (`tools/blender/landmark_bodies.py`): w 3.0, course 3.2, lip 0.35,
  crown 0.1, ridge 0.7, verge 1.0 x 1.0 game studs (module step = size / 2.2). Measured on the sheet's right slope
  (slates about 3.1 across, 3.4 down once the slope's foreshortening is undone). Flat slates in lapped courses, 7
  triangles each, through the same `tile_slope` as TILE (`tile_roof(..., mould=SLATE)`; `verge_tiles` and `ridge_rolls`
  take `mould` too). Used on the hall's two slopes, the porch's slope and the back door's hood. The iron barge boards and
  the iron ridge are not slates and stay. No valley in this era's roofs (the glass gables, the cage and the vault are not
  slopes meeting a slope). Module: `roof = M.SmoothPlastic` (was RoofShingles, which painted a second slate over them).
- Gable rafters (28): each gable (front and back) has a rafter each side, 0.9 across, its top on the slab's underside,
  mitred at the apex with a rivet, running to the eave and cut plumb there; the corner posts are cut on the rafter's lower
  edge, the tie (cut on the roof's underside) and the collar, the king post and the struts stop on it.
- Ranks (25): the posts stay at 0.4 (0.62), so the main timbers grow out to 0.65 (tie, rafters, the beam on the brick, the
  side plates), the collar 0.52, braces 0.21 (the side X braces 0.21 and 0.15).
- Rivets (24): dark iron in the `Band` slot (38, 40, 46; the gold studs are gone), r 0.15 (0.33 in game), one a spot on the
  running timber's middle line: the gable's apex, strut heads and feet, collar ends, king post foot, a few on the tie and
  the barge boards; the beam on the brick at the posts between the corners; the door ring's arch; one on each X crossing;
  the porch beam over each post; the cage's bands; the vault's ribs. None on corner posts, door or half-wall posts, plates,
  sills or tie ends. Audit `ok` on all 15 faces (was SIZE, NOT-IRON and DENSE on the walls: 111 heads on the front, now 31).
  The kit row `GranaryBody4_Gold` is now `GranaryBody4_Band` (`mesh = 0` until uploaded).
- Built as a building (29): corner posts of the gables land on the rafters; ties no longer poke up through the slab at the
  corners; no iron on brick except the frame on its plinth; the gable's tails reach the eave under the barge board.
- Windows unchanged: `window_cut` reports the same five openings as before (the four `Window_Iron` of the back and the left
  one, "none of this piece behind it" as before), no `STILL SHUT`. No `tiles turned up` line (none needed turning).
- Triangles: `GranaryBody4` 29,591 (was 32,936): Roof 524 -> 3,595 (the slates, at the sheet's size), Band (was Gold)
  10,900 -> 4,660, Beam 11,456 -> 11,280, Stone 9,712, Door 344. Far over a building's 1,500-4,000, as it was; the foot
  courses and the iron are what weigh, the slate is held to the sheet.
- Still differs from the sheet: the gable's rafter plus barge board read as one heavy band two studs deep (the sheet's
  verge is about half that); the stilt frames of the silos (`GranarySilo4`, gold rivets) and the boiler were not touched;
  the gold of the sheet's rivets is dark iron by the village's rule.
- In the game: `GranaryBody4` uploaded (the windows unchanged, so no openings run). Seen in Play at level 40, front,
  the left slope over the conservatory, the back with the silos and the right slope from above: every slope slated,
  the colour the sheet's royal blue, the porch slated, no slab showing. No Granary errors in the console. Shots:
  `review/granary-era4-std-l40-front.jpg`, `-roof.jpg`, `-back.jpg`, `-top.jpg`. Not seen: a phone, the other levels
  of era 4. Left as they were: the module's two small part dormers on the right slope.

## Era 5 (level 50)

The sheet: a white marble palace; four giant columns before the front under a deep entablature and a pediment with
blue raking cornices, gold edges and the crowned slime crest; the great door's round arch in a moulded ring with a gold
keystone, blue leaves; banners between each pair of columns; pilasters round the sides and the back; a square clock
tower with columns at its corners under a big ribbed dome; a second dome on its drum on the right slope; a pavilion
on the left with its own pediment; an arcade along the right; three golden silos in rings of columns behind.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| hall | 24 wide, 22 deep, eaves 12.8, ridge 19.3 | 24 by 18, plain marble, few details | `granary5()`: hw 12, d 22, wallH 12.8, rise 6.5; a moulded foot of two courses under a cap |
| front | four giant round columns on pedestals, a deep entablature, a pediment, acroteria | flat wall, a part pediment | columns at x 7.4 and 10.9, z -0.85, r 0.6; entablature 11.05..12.4 out 2 over them; the tympanum, blue raking bands on gold strips, gold balls at the apex and the feet |
| great door | a round arch, a moulded ring, a gold keystone, leaves open in | a low arch in three cuts, a gold block | round arch R 5 (the module's cuts inside it), the ring 0.85 marble and 0.2 gold, a tapered gold keystone, jamb pilasters, arched leaves with gold panels swung into the hall; the module's keystone off |
| sides and back | pilasters in every bay, an entablature with blocks under the cornice | gold bands | paired with the owner's windows: 7 pilasters a side, the entablature's cornice in the roof's slab (the roof-line rule); the back's small door under a gold hood |
| roof | blue tiles, a gold ridge, a balustrade along it behind the tower | flat slab | tiles past the pediments, gold fascias, a gold ridge roll, a balustrade on a marble plinth from z 11.7 to 21.7; the module's ridge crest off |
| clock tower | marble, columns at the corners, a cornice, the dome | a box | `ZT_5` 6.5, 9 wide: the shaft, a string course over the ridge, four columns, a gold band and cornice; the dial r 0.27 of the tower as era 3 |
| second dome | a drum with pilasters and lit panes on the right slope, a ribbed dome | none | `DOME_5`: the drum at (-5.5, 15), r 3.9, top 20.8 in the body (8 pilasters, gold-framed lit panes, a cornice); the game's RoyalDome r 3.7 on it |
| wing | a pavilion with pilasters and a pediment, a small pediment over its outer wall | 10 long, a part gable | out 9, 16 long, walls 9.4, rise 3.2: pilasters at the ends, an entablature, pediments front and back, tiles, a gold ridge; the module's wing roof, windows and eye off |
| porch | an arcade of round arches on columns along the right | three round posts | `LEAN_5`: 1..21, 6.6 out, 9.4 at the wall; five columns on pads, four arches with rings and gold keystones under an entablature, tiles, rafters |
| silos | three golden drums in rings of eight columns, gold hoops, a marble ring beam, blue domes | parts | `GranarySilo5` at (-10, 27), (-17, 27), (-24, 27): the drum to 16, the cap `SILO_5_CAP` 3.7 as wide as the ring |
| windows | lit arched windows in every bay | part rows | the owner's `Window_Marble`: six along the right, one in the left behind the wing, four at the back and three in its pediment, one each in the wing's front and back, three along its outer wall, one in the tower's back, and in the dormers and the turrets (`Window_Iron` in era 4's) |

The code: `granary5()`, `granary_silo5()` in `tools/blender/landmark_bodies.py`; `LEAN_5`, `SILOS_5`, `SILO_5_TOP`,
`SILO_5_CAP`, `ZT_5`, `DOME_5` and the era-5 branches in `src/server/Granary.luau`. Moved, not taken out: the turret of
the hall's front right corner (on from level 28) to the back right corner, its window looking right (the front corner
is the pediment's, over a giant column); the wing's turret (from level 27) to the wing's back corner, as era 4's; the
small dormers (from level 8) to the tower's front, clear of the wall gable; the door's banners and lanterns between
the columns; the wing's banners either side of its window; the boiler (from level 37) behind the hall's back left
corner. The portico (level 46) stands before the door as it did, its balustrade a balcony over the entrance; the Edit
preview cuts it (it is outside the house's footprint), the play shot shows it.

Seen: the four sides in the Edit preview beside the sheet (`review/granary-era5-sides.jpg`) and the front in one play
test at level 50, daylight (`review/granary-era5-play.jpg`). In Play (grown 2.2 times) the great door walks in, the
right wall stops from inside and from outside through the arcade, the hall opens into the wing and the wing's outer
wall stops, the left wall behind the wing stops; walking to the back the store's loft stops first.
Not seen: a phone, the other levels of era 5, the back in Play.

The joints, item 22 (2026-11-19): era 5 is masonry, no timber or iron frame. Checked in Play at level 50, the front
portico and the arcade close: the columns' capitals carry the entablature, the arcade's arches spring from the
capitals with a keystone each, the pilasters run up to the entablature. Nothing to change
(`review/granary-era5-joints-portico.jpg`, `review/granary-era5-joints-arcade.jpg`).

## Steel and pipes (2026-11-23)

Era 4 ranks (section): eave and head beams MAIN 0.65, conservatory eave beam and end ribs thickest (0.8 face, end ribs 0.5 wide), RAIL 0.52, posts 0.4 set back, middle ribs 0.35, purlins 0.22 x 0.26 stopping between the ribs, braces 0.21. Rivets on the running member's middle line: one per conservatory rib on the eave beam, four per rib, the fan hub on the spokes; audit ok on every face (31 heads on the hall front, 27 on each gable band).

Copper pipes (`GranaryPipes4`), port to port: silo 1 (R 0.36) leaves a ring-body port facing the hall at z 15.7, rises to the main at y 19.0, runs straight with square gold-ball elbows to x -7.5, then drops to a boot collar on the flat roof. Silos 2 and 3 (branch 0.28) each leave a ring-body port, rise and tee into the main with a gold band. Every port is a gold flange sunk into the silo body, never the pointed tip; clamps on the runs. Rebuilt and need upload: `GranaryBody4_*`, `GranaryPipes4_Copper`, `_Gold` (`mesh = 0` until then).

## The inside and the yard (the owner, 2026-11-24: an era each, with things that move)

`src/server/PantryStages.luau` (tables `INSIDE`, `PAINT`, `JIB`), the furniture from `tools/blender/granary_interior.py`
(GranaryBin1-5, GranaryRack1-5, GranaryScale1-5, HoistJib, HoistSack, StoreTote, YardShelter1-4, uploaded, rows in
`Config.LibraryKit`). `Granary.luau` keeps only the trusses, lamp, loft and ladder (and era 4's goo vats by the door).
Zones: grain bins in the wing, two racks along the right wall, the scale near the door, goods on the back wall, the
hoist at the back left (eras 2-4).

| Era | Bins (wing) | Racks | Scale | Goods | Moves | Yard shelter |
|-----|-------------|-------|-------|-------|-------|--------------|
| 1 | plank bins | plank shelves | tripod beam balance | sack pallet, oak barrel | a sack swinging under the shelter | thatched hay shelter |
| 2 | painted bins, open lid | painted cupboards | platform scale, dial | sacks, crates | hoist sack up and down | painted cart shed |
| 3 | timber bins on stone, chute | pigeonhole racks | cast-iron steelyard | barrel rack, sacks | hoist sack | brick weigh house |
| 4 | steel hoppers, ladder | steel pallet racks | digital floor scale | plastic crates | hoist sack, robot arm | steel loading canopy |
| 5 | marble urns, gold bands | marble cabinets, goo jars | golden balance | crates, sacks | two hovering marble totes, robot arm | (the royal store hut) |

Real size (the owner's rule, 2026-11-24; `prop_scale.luau` and the `scale-checker` agent): the shelters are drawn 7
wide and worn at `SHELTER = { 2, 2.1, 2.2, 2.6, 1.65 }` an era (the royal hut too), at least a quarter of the house's
height, an arch a player walks under; at 1x the owner asked "sao nó bé thế?". They stand at `HUT` (-38, -5), era 4's
canopy 1.5 in from the body's beam. The hall furniture is worn by `GROW` (bins 1.3-1.4, racks 1.3, the scale 1-1.6 by
era, the hoist jib 1.7) so a bin is 2 m and a rack 2.4 m against a 1.75 m player. Era 5's big hall gets two more sack
pallets; a third rack found no wall clear of the beams and the loft ladder.

An era's first level is the big change (bins, hoist, shelter); then one part every other level: goods at 3, the first
rack at 5, the scale at 7, the second rack at 9. Until its level a piece is the era before's at its new place.
Motion is drawn by the client (`StoreMove.client.luau`, models tagged `StoreMove`: `Move`, `Swing`, `Period`; a child
`Rope` keeps its top at the pulley), only within 150 studs, 30 updates a second; the totes use `HoverBob`.
Measured: `prop_overlaps.luau` OVERLAPS 0 at levels 1 5 9 10 11 15 19 20 21 25 29 30 31 35 39 40 41 45 49 50;
cutaway shots at 9, 19, 29, 39, 49. The conveyor's kit mesh has its own box baked on the belt, so nothing rides it.
