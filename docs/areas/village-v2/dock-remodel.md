# The Dock remodelled against its four-side sheet (the owner, 2026-11-19)

## The yard and the boathouse's inside, every era (the owner, 2026-11-24)

"tiếp tục đến phần thiết kế cho bến tàu": the same job as the Garden, Breeding House and Training Hall. Ten Blender
kinds in five eras (`tools/blender/dock_interior.py`, `art/models/granary/blender/dock_rows.txt`), worn by
`src/server/DockStages.luau` at real size (1 m = 2.86 studs). One more piece each level of an era:

| Level | Piece | Real size |
|---|---|---|
| 1 | two oar racks, a workbench, two crate stacks in the hall; a bollard at the pier's foot | racks 2.8 m, bench 0.9 m |
| 2 | net drying rack on the near bank | ~2 m |
| 3 | two shade trees | |
| 4 | lobster-trap stack by the pier | ~1 m |
| 5 | bait shed and fish counter at the way in | shed 4-6.5 m (grows with the house), counter 1.1 m |
| 6 | a boat on repair trestles | |
| 7 | bench and quay lamp | |
| 8 | a second bollard | |
| 9 | flower beds either side of the way in | |

Gone: the code-drawn bait shed and counter (PondStages), the interior fish racks and barrels and the landing net
(Boathouse). `Boathouse.inside(level)` gives the hall's inner walls and floor so the pieces stand inside every era.
Proof: 0 new overlaps and 0 TOO / UNRATED at 15 levels; scale-checker `SCALE OK` in round 2.

Same method as the Training Hall's (`training-remodel.md`): measured on `views/dock_views_era1.webp` with a pixel grid
(`tools/map/sheet_grid.py`, every 10 px and zoomed every 5), then laid half over elevations of the body and gable at
30 px a stud (`tools/map/sheet_compare.py`; the elevations are painted from the built meshes by a scratch script).
Heights are over the floor (model y 0.4), which is the deck beams' top on the sheet.

## Era 1 (levels 1 to 10)

Scale: the front's 411 px between the corner posts' outer faces (x 215 to 626, middle 420.5) are `hw * 2 + 2 * 0.207`
(15.41), 0.0375 stud a pixel, used for every height on all four views. The body keeps the module's depth (10.4); the
side views are drawn 435 px (16.3 studs) long, so lengths along a side are fractions of it. The back is drawn narrower
(437 px): its widths are fractions of its half width (0.0357).

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| deck | rim beams 0.7 tall under the walls, end blocks 1.45 square at each corner, a hair taller than the beam | stone footing, no rim | rim beams between four corner blocks, all round |
| piles | 4 across the front and back, 4 along each side, 1.2 across, mid ones with a collar under the deck | 4 front logs 0.72 across | 12 piles, 1.2 across, 10 sided, to -3.0; collars on the middle ones |
| front | open between two corner posts (inner face 6.75, outer 7.81), no jambs | four front posts | corner posts only; the two middle front logs are piles now |
| knee braces | from the post at 3.4 up to the tie at x 4.7, 0.6 wide | one brace a post | as drawn |
| tie beam | 5.25 to 6.2 (front and back alike), ends on the rafters | header 0.55 | as drawn |
| walls | plate top 5.06, 0.65 deep; planks from the deck to the plate; a brace at each end from the post (2.1) to the plate | 5.6 high, plank walls, sill band | `wallH` 5.1, plate 4.4 to 5.1, planks; braces 1.3 along |
| side window | one a side, centred, frame 3.2 x 3.1, centre 2.45 | none in era 1 | our `Window_Lashed` scale 1.0 at z middle, y 2.5, both faces |
| back | plank door in a frame (jambs 1.05 to 1.75, head 3.4 to 4.0), ball knob; two windows at +-4.2, centre 2.66, 2.7 across; a brace from each post (3.3) to the tie (x 4.8) | door, two body windows | as drawn; `Window_Lashed` 0.8 at x +-4.2 |
| gables | rafters 43 degrees (pitch 0.93) seated on the corner posts; front struts from the tie at 2.4 to the rafters at 3.9; back king post (0.7 wide) with struts from 0.55 to 3.0 | steep gable_wall | as drawn |
| emblem | fish disc middle 8.0, radius 2.5 | top + 2.3, radius 2 | top + 2.9, radius 2.3 (fits between the rafters) |
| roof | four tiers of fat straw: feet 4.9 / 6.9 / 8.9 / 11.05, half widths 9.2 / 7.3 / 5.25 / 3.1, crown 13.0; ridge in the side view about 11.9 | one thatched gable | four `straw_tier`, `bulge` 2; the lower three stop at the rafters, the fourth closes in a crown |

### Timber ranks (landmark-build item 25)

Every timber centred at n -0.125 so the steps show on both faces of a truss. Main (tie, plates, rafters) 0.8 wide, 0.95
deep; posts and king post 0.7 deep; the door's head 0.8; braces and struts 0.6 wide, 0.5 deep. Deck beams, piles and
blocks are plain `Beam`.

### Rivets (item 24)

Only in the gables, dark iron (`Iron` slot, 60 60 66), `G.stud` r 0.127 (0.31 in the game at HouseScale 2.45), on the
main timbers' face: front truss (levels 1 to 6): the king post on the tie (0, 5.73), the struts' heads on the rafters;
front closed gable: the struts' heads; back: the king post on the tie and the struts' heads. None on posts, deck, door.
The audit prints all four lines `ok`.

### In the game

`Boathouse.luau`: `bodied` accepts `_Beam` (the hamlet's body has no stone); era 1 under a body builds a Post box per
corner, the ghost walls, a low back gable ghost and no front post logs; our windows both faces (`oursBoth`); the lamp
plate sits on the post's face; `b.finish()` is the last line of `raise`. The front stays open to the water: there is no
leafed door at the Dock, the whole front is the way in. Triangles: DockBody1 10,784 (the straw is 8,024, as the Training
Hall's); the budget of 4,000 is passed by the thatch only.

Played (2026-11-19): `openings.json` holds `Dock1`, 8 windows (the module is `Boathouse`, its bodies `DockBody*`:
`window_openings.luau` now keys it `Dock`); `window_cut` opened 8 of 8 through the body's wall and timber; `DockBody1`,
`DockTruss1`, `DockGable1` uploaded. Play in daylight: 8 open, 0 dark at levels 1 and 10; walked in from the deck to
the middle; the side wall stops the player from inside (16.7 across) and from outside (19.0). No Dock errors. Shots:
`review/dock-era1-l10-play.jpg`, `-l10-back-play.jpg`, `-l1-play.jpg`. Not seen: a phone.

Still different from the sheet: the side views are 16.3 long on the sheet against 10.4 here (the module's depth), so the
side straw overhang and braces are steeper; the sheet's left view has its window off centre and a second brace hidden
by the lighthouse, the right view is symmetric and is used for both sides; the lighthouse stands 3 studs further from
the house than drawn (module); the sheet's gold bolts on posts and deck are not our standard.

## Era 2 (levels 11 to 20), 2026-11-20

Sheet `docs/areas/village-v2/views/dock_views_era2.webp` (front, left / back, right). Builder `dock_set(2)` in
`tools/blender/landmark_bodies.py`; models DockBody2, DockLight2, DockTall2 (the lighthouse is unchanged and module-owned).

Measured (studs, over the floor; each view its own scale: front 0.0374 a pixel, back 0.039, sides about 0.043):
- Front: corner posts' outer faces 16.9 apart (hw 8 + 0.45); tie beam top 7.39, lower edge 5.95; eave tips u +-9.6 at
  about 7.15; ridge roll centre 14.06, top 14.8; fish ring centre 9.22, gold outer radius about 2.4; gable studs at
  +-3.4 and +-5.4 and a king stub; pads 1.3 tall; jambs u 6.3 to 7.2; pitch about 0.72.
- Back: tie 6.63 to 7.53; plank door half-width 1.58 in a ring, knob at u 1.04, v 2.2; arched windows at u +-5.0, outer
  2.34 x 2.7, v 3.18 to 5.9; gable window 2.4 x 2.9, v 8.55 to 11.4; door posts +-2.36; lower rails v 1.7 to 2.3.
- Sides: no window; middle post 0.42 of the way back; sill 0.2 to 1.1; mid rail about 4.4.

| What | Drawing | Game before | New |
|---|---|---|---|
| wall height | tie at 7.4 | 6.0 | 7.4 (`LOOKS[2].wallH`), rise 5.9 |
| roof | tiled gable, rolls | clay tiles part | `tile_roof` / `verge_tiles` / `ridge_rolls`, valley cut, `roof = SmoothPlastic` |
| gable | two rafters, tie, studs, king stub, rivets | king post and braces parts | rafters flush under the slab, studs cut on them, iron rivets (item 24, 28) |
| front | open between corner post and jamb on a pad, lintel, haunch and gold knee braces | four posts and a header | ONE post a corner, jambs, lintel, braces |
| sides | plaster, plate, sill, rail, middle post | timber face and a window | same as drawn, no window |
| back | arched plank door, two arched windows, gable window | plain wall and side windows | door in the body; windows are kit `Window_Arch` pieces (2 low at x +-5.0, 1 in the gable), both faces |

Module (`src/server/Boathouse.luau`, era 2 only): `LOOKS[2]` wallH 7.4, rise 5.9, roof SmoothPlastic; new
`elseif era == 2 and bodied` branch (ghost walls, `Post` colliders for corner posts and jambs, the three arched
windows, a low front gable ghost, fish centre 9.22 over the floor at radius 2.2, lamps on the posts); `archWin` /
`archBoth` helpers. The old branch stays for an unbodied build.

Triangles: DockBody2 4510 (Roof 1930, Beam 1580, Gold 332, Stone 264, Iron 200, Wall 116, Board 88), over the 4,000
budget because the shared tile mould is the sheet's size; DockLight2 500, DockTall2 540. Rivets: front 5 and back 5
heads, r 0.127 (game 0.31), audit `ok`.

Rounds (overlay with `tools/map/sheet_compare.py`):
1. Silhouette matched on front and back; the ridge roll stood about 1 stud under the sheet's. Fixed by lifting the roll.
2. Front and back ridge, eave tips, tie and posts line up within about 0.3 stud; the side overlay differs in depth only.

Still different from the sheet: the sides are 17 long on the sheet against 10.4 here (the module's depth); the ridge roll
is the shared mould's size; the fish's ring and its f13 riveted ring are the module's; the lighthouse stands 3 studs
further out and has one arched window where the sheet has two, and its shaft is white rather than peach cream (module).

### In the game (2026-11-20)

The three bodies uploaded first, then the openings read at level 20 (`openings.json` `Dock2`: the three windows, both
faces, 6 open, 0 dark), `window_cut` opened 6 of 6 and the bodies went up again (`DockBody2` 4,738 triangles after the
cut). The old body's `Frame`, `Glass` and `Shutters` rows were taken out of `ConfigMeshyKit` (the new body has none, and
they would have worn the old pieces), the new `Iron` row put in by hand (`rows_to_config` only sets rows that exist).
Fixed in Play: the net on the back wall hung right behind the back window at x +5 and filled it with its floats; at era
2 it hangs on the windowless side wall inside, past the barrels (`Boathouse.luau`). Seen at levels 11 and 20 (front,
back, side, top: the roof whole, no shell through it, both back windows seen through); walked in from the landing to 11
inside, the side walls stop the player at 17.7 across from inside and at 20.0 from outside, the back wall at 23.6 deep.
No Dock errors in the console. Shots: `review/dock-era2-l20-front.jpg`, `-l20-back.jpg`, `-l20-side.jpg`,
`-l20-top.jpg`, `-l11.jpg`. Not seen: a phone; era 1's net still hangs behind its back window at x +4.2 (left as it was).

The owner's notes (2026-11-20): "hàng ngói trên cùng sao nó lại lơ lửng thế kia?": round 1's lift of the ridge roll
(RID + 0.45) is undone, the roll sits at RID + 0.2 as on every house, on the top course; "bỏ 2 thanh màu vàng ở 2 bên
nhà cá đi": the sheet's two gold knee braces and their balls on the front are gone (the blue haunch braces stay; the
`Gold` mesh is the back door's knob only). `DockBody2` re-uploaded, seen in Play at level 20 from the side at the
ridge's height and from the front: `review/dock-era2-ridge-seated.jpg`, `review/dock-era2-front-no-gold.jpg`.

## Era 3 (levels 21 to 30), 2026-11-23

Sheet `views/dock_views_era3.webp` (2x2: front, left / back, right), lined every 10 px with `tools/map/sheet_grid.py`.
Front: ground y 462, centre x 480.5, 0.0339 stud a pixel (the piers' outer faces, 230 and 731, are 2 x 8.5); heights over
the floor. Builder: the `era == 3` branch of `dock_set` (and an era-3 path in its `lighthouse`) in
`tools/blender/landmark_bodies.py`; pieces `DockBody3` (stone storey, 21-30), `DockRoof3` (21-28), `DockStorey3`
(29-30), `DockLight3` / `DockTall3`. Built as a building, not as the sheet (landmark-build item 29), as the Training
Hall's era 3.

Absurd points of the sheet and what is built instead:
- (a) merlons stand on the roof slopes and the ridge: none there. Merlons only on the front piers' upper stage, which
  stands in front of the roof's verge (z HZ-1.9 to HZ-0.5) on its own cap (module, level 26).
- (b) the arch's ring rises over the eave line into the timber gable (timber standing on the ring): the ground storey is
  masonry to a cornice (6.3 to 6.7) that holds the whole ring (outer crown 6.1); the gable stands on its tie on the cornice.
- (c) timber posts and braces run down over the side and back stone (and a plate lies on it): the storey is stone on all
  four sides at 21-28; at 29-30 the timber is a real half-timbered storey on a sill on the cornice.
- (d) the fish disc overlaps the rafters and the arch: it hangs on the king post, its riveted ring (outer 1.9) clear of
  the rafters and the tie (centre top + 2.5, radius 1.25).
- (e) blue tiles: red, the era's one roof colour (the Granary's).
- (f) the lighthouse's two windows: one, the owner's rule; its smooth drums are now block courses.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| plinth | big blocks 0 to ~1 | a course at the front only | one course 1.0 high, 0.25 proud, `Stone`, all round and round the piers |
| walls | blocks to the eave ~5.5, timber band over | smooth `Lower`, string course | block courses (`Lower`) 1.0 to 6.3 in 6 rows, cornice (`Frame`) 6.3 to 6.7, back quoins |
| arch | inner half ~5.1, spring ~3.3, inner crown ~5.2 | half 4.9, spring 2.6, rise 3.2 | half 5.0, spring 3.5, rise 1.7, 13 voussoirs 0.9 deep, keystone to the cornice, dressed jambs |
| front piers | x 6.6 to 8.5, top ~5.5 with a cap | shoulders 2.2, cap | x 6.3 to 8.6, 1.9 deep; blocks to the cornice, upper stage one course more (7.65) and a cap to 7.95 |
| side windows | arched, 3 drawn on a long side | body windows | `Window_Arch` 0.95 x 1.15 at z HZ+2.4 and HZ+7.2 (middles of the two panels), y 3.85, both faces |
| back | arched plank door, windows at +-3.8 | plank door, body windows | door half 1.15 in a voussoir ring; `Window_Arch` 0.95 x 1.15 at x +-4.6 (panel middles), y 3.85 |
| roof | blue tiles, pitch ~0.51 | `gable_roof` slabs | TILE (`tile_roof`, `verge_tiles`, `ridge_rolls`), rise 5.4, verge 0.45 out, red |
| gables | posts, rail, studs, fish disc | `gable_wall` | tie on the cornice, two rafters flush, king post, posts +-2.8, knee braces 45 degrees; iron rivets at the post and king post joints and the apex (6 a gable, audit ok) |
| storey (29-30) | (the timber band) | plaster with `timbers()` | 3.0 high: sill, corner posts, posts at 0, +-2.0, +-5.4 (sides +-1.8), braces in the bays without windows; `Window_Square` 0.6 at x +-3.7 front and back, side middles, y = base + 1.45 |
| lighthouse | stone courses, 2 windows | stone drums, hoops | foot in 2 rings of blocks, shaft in courses (each a step of the taper) leaving the door and window clear, cornice under the gallery |

Triangles: DockBody3 5,516, DockRoof3 2,298, DockStorey3 3,642, DockLight3 2,956, DockTall3 3,472. Eras 1, 2, 4, 5
unchanged in code.

Rounds: 1 first build, elevations read: the gable's braces lay along the rafters (now 45-degree knee braces to the
posts); the lighthouse's door and window holes left a tall smooth strip (tightened). 2 overlay on the sheet's front
(`sheet_compare.py`): piers, plinth and arch line up within ~0.5 in width; our wall and piers stand ~1.5 higher than the
sheet's eave, because the masonry here holds the whole arch ring under its cornice (point b). 3 the rebuilt gable and
storey read sound from front and corner. Not seen in Studio.

Module (`Boathouse.luau`, era 3): new `elseif era == 3 and bodied` branch: ghost walls and front piers (`FrontPier`,
`Shoulder` colliders, the upper stage its own), the arch ghost, the windows above, `squareBoth` for the storey, the
lamps on the piers' fronts, fish at top + 2.4 (r 1.1, z HZ - 0.45), merlons from f11 on the piers' upper stage only;
the net moves to the right side wall between its windows (the back's would hide a window). `archWin`'s frame is the
stone dressing at era 3. The old branch stays for an unbodied build. Openings to read: level 28 (Body3 + Roof3: 4 side
+ 2 back arched windows, both faces) and level 30 (Body3 + Storey3: those plus 6 square storey windows, both faces).

### In the game (2026-11-23)

Openings read at levels 28 (`DockRoof3`: 12) and 30 (`DockStorey3`: 24), 24 in the union under `Dock3`; `window_cut`
opened Body3 12 and Storey3 12, none STILL SHUT. The five bodies uploaded; the config rows follow the build (Body3
gained `Board` and `Iron`, lost `Glass` and `Shutters`; Roof3 and Storey3 lost `Board` and gained `Iron`; Light3 and
Tall3 gained `Lower`). Fixed in Play:
- the stone wore `Cobblestone` over the modelled blocks and read pink and busy: `lower` and `stone` are `Limestone` in
  the sheet's light grey (206 202 208, 172 168 176), and the roof `SmoothPlastic` (its tiles are modelled), as every
  other era-3 house;
- the f6 striped awning hung across the boat arch's ring and the right pier's face (nothing over an arch): at era 3 it
  hangs on the right side wall over its front window (z HZ + 2.4, top FLOOR + 5.75), where an awning shades something;
- the f13 riveted ring stood 0.2 under the rafters: the fish is r 1.1 at top + 2.4.
Seen at level 21 (front, back) and 30 (front, back, the front corner on the awning's side): the arch open stone, merlons
only on the piers, the fish inside its gable, every window in the middle of its panel or bay. Walked in from the deck
(19 out) to the hall's middle, then stopped by the awning side's wall at 18.1 and the back wall at 13.1 from the
middle. No Dock errors in the console. The storey's square windows at the back stand at x +-3.7 over the stone's arched
ones at +-4.6 (each in the middle of its own bay or panel; not lined up). Shots `review/dock-era3-*.jpg`. Not seen: a
phone.

### The owner's note (2026-11-23): no front piers

"2 cột vuông ở phía trước của nhà cá có thể bỏ đi". The two square piers in front of the arch are gone, with their
upper stage, cap and the level-26 merlons (point a above and the "front piers" row no longer hold). The front wall's
courses now run to the corners between quoins (front corners as the back ones, the sides' courses stop short of both),
its plinth and cornice to +-(hw + 0.25 / 0.35); only `DockBody3` was rebuilt (the gables' ties still end at hw + 0.4, as
the back's). Module: no `Shoulder` colliders, the lanterns on the wall at x +-6.4 (between the ring and the quoins), and
level 26's step is now the village's blue banner (`Banner_SlimeBlue`, 1.1 x 1.8) over each lantern, under the cornice.
Seen in Play at 26 and 30 (`review/dock-era3-l26-front.jpg`, `-l26-close.jpg`, `-l30-front.jpg`); the 21, 30-back and
30-corner shots are from before the note.

## Era 4 (levels 31 to 40), 2026-11-23

Sheet `views/dock_views_era4.webp` (2x2: front, left / back, right), 31 px a stud in the front (the pylons' outer faces, 225
and 750, are hw * 2 + 0.5). Measured over the floor: head beam top about 5.7 to 6.2, vault crest about 10.3, fish ring
centre 7.1 and about 4 across, open front about 12.4 wide between the pylons, pylon block to about 3 then a tube stage, back
door about 2.6 wide to 5.2, back windows about 2.6 square at x +-4.8, y about 2.1 to 4.4. Builder: `dock4()` (called from the
`era == 4` branch of `dock_set`) in `tools/blender/landmark_bodies.py`; the piece is `DockBody4` (the house, 31-40);
`DockLight4` / `DockTall4` unchanged. Footprint kept (hw 8.4, z 28.6 to 39.0: the sheet's sides draw a house about twice as
deep, which the plot cannot take); `LOOKS[4]` now wallH 6.4 (was 7.0) and rise 4.6 (was 8.4): the sheet's vault is low and wide.

Built as a building, not as the sheet (landmark-build item 29). The sheet's absurd points and what is built instead:

- (a) the copper pipes arc roof to roof over the glass and one ends in the air at the tank's foot: two straight pipes, each
  from a real port to a real port (below); the little skylight dome with its handle pipe on the crest is not built.
- (b) the glass vault is tiered domes with a ring of glass behind the fish: one glass barrel on the head beams, its end a
  half-ellipse of glass in an end rib; the fish ring is the module's, in front of it.
- (c) gold rivets cover every edge and every bar: placed at crossings only, on the running member's middle line (item 24):
  10 on the front, 8 on the back, 3 on each side, 8 on the vault; the audit's NOT-IRON is the point (the `Iron` slot is gold).
- (d) beams stand on a flat panel with no depth: a head beam 1.3 deep over two pylons, posts on a plinth band, X braces
  between posts and under the rib's band, all with their own faces by rank.
- (e) the lighthouse overlaps the house's corner on the front view and stands clear on the others: it stays the module's,
  with a gap of 2.9 to the right head beam, bridged by the main pipe.
- (f) the back door's round porthole is left out (a ring with no glass behind it would be a code-drawn ornament).

Steel by rank (item 25, `RANK_FACE`): head beams, plinth bands and the vault's end ribs proudest (0.42 out), the front's rails
(0.34), corner posts, mid posts and mullions behind them (0.26), the vault's ribs between, purlins and glazing bars thinner,
X braces and knee braces thinnest (0.13). Every member lands on the one it meets: the mid posts stand on the plinth band and
run into the head beam, the X braces are cut to their bay, the knee braces stand on the pylon's inner face and run up into the
head beam's underside, every mullion stands on the head beam and runs up into the end rib's band (top at its inner edge +
0.15), every rail runs band to band, the vault's ribs stand on the head beams.

| What | Drawing | Game before | New |
|------|---------|-------------|-----|
| plinth | slate stone steps | pylon feet only | a 0.9 course of slate blocks all round, a steel band on it to 1.25 |
| front | open between two pylons under a head beam, knee braces, fish ring on the glass end | pylons 2.2 square to top + 2, ring of lunette bars | pylons 2.46 x 2.18 (block to 3.0, band, a tube stage to the beam); head beam 5.9 to 6.8 across (1.3 deep); a 45-degree knee brace each side; the glass end with two rails and two mullions a side; the great door stays open and walkable (12.4 wide) |
| sides | X-braced steel panels between posts, goo tubes on the posts | glass over a slate foot, posts, a rail | dark core, plinth band, head beam, two mid posts (a tube each), three bays with an X each, no window |
| back | plank door in a steel ring, two square windows, tubes between | slab wall, lunette bars | door half 1.3, spring 3.6, rise 1.3, ring 0.4, two boards and a gold ring handle; posts at x +-2.65 and +-6.8; a plank liner inside (cut round the windows) |
| vault | glass barrel in riveted ribs | shingled vault under ribs | 24-segment glass shell, 4 ribs between the end ribs, 7 purlins, a glazing bar mid-bay |
| colours | dark steel, mint glass, gold rivets | as the Look | `Lower` / `Stone` / `Beam` / `Frame` / `Board` the Look's greys; `Iron` gold in `Metal`; the old `Roof` slot (blue shingles) is gone |

### What the module does (`Boathouse.luau`, era 4, with the body worn)

A new `era == 4 and bodied` branch (the old one stays for an unbodied build): ghost colliders under the body (`HouseBack`,
`HouseSide`, a `Pylon` each side, `FrontTie` over the opening, all in the SHELL list), the goo tubes (`gooTube`, as the
Training Hall's) one in each pylon's tube stage (x BX +-7.43, y 3.5 to 5.7), two on each side's mid posts (z HZ + 4.3 and
HZ + 6.9) and two a side on the back's posts (x BX +-2.65 and +-6.8), the battlement (f11) on the body's pylon caps, the lamps
on the pylon blocks at y 2.3, the fish at top + 2.2 (r 1.4, z HZ - 0.05) in its glass end, the net on the right wall. The
`Iron` slot wears the era's gold in `Metal`. Old parts (glass walls, posts, rails, fan, the lunette's bars, valve) are gone.

Windows (the module's, `Window_Square`, scale 0.8, frame about 2.5 wide; the body's walls are whole behind them for
`window_cut`): the back wall at x BX +-4.8 (module -6.8 and 2.8), y FLOOR + 3.3, z 39.0, on both faces: 4 openings. No window
in the front (open) or the sides (X-braced panels, as the sheet).

Pipes (each pipe's two ends and run; brass collars where it meets a body):

- MAIN, r 0.3, copper, f16 on: from the lighthouse shaft's wall at z 32.5, y top - 0.45 (6.35), straight in -x across the
  gap to the boss on the house's right head beam (the body's, a 1.2 x 0.86 plate 0.12 proud of the beam's face, x 6.94): shaft
  port to head-beam port. It feeds the glasshouse.
- BRANCH, r 0.2, copper, f17 on: from the goo tank's wall (the tank now stands square to the shaft, at x LX + 5.0, z LZ) at y
  2.6 straight in -x into the shaft's wall between its ribs and under its first hoop: tank port to shaft port. It feeds the
  tower's goo lamp.

Neither touches a dome's tip, a finial, a curve's edge or a glass pane; no elbows are needed.

### Numbers

Triangles: DockBody4 5,708 (was about 2,900), per slot Stone 408, Wall 480, Lower 388, Beam 3,192, Gold 120, Board 136, Frame
176, Shutters 168, Iron 640. Rivet audit: only NOT-IRON (gold on purpose); front 122 square studs a head, back 153, sides 265,
no SIZE, DOUBLE or DENSE flag. The rows in `ConfigMeshyKit.luau` are `mesh = 0` until the owner imports the nine slots
(Stone, Wall, Lower, Beam, Gold, Board, Frame, Shutters, Iron; `Roof` is gone); the old `DockBody4` entry is gone from
`village_ids.json`, so the module's part build shows until then.

Rounds (renders `art/models/granary/blender/DockBody4_front/_left/_back/_right.png`, self-judged, no fresh judge agent
available): 1 the first build read as the sheet from all four sides but carried 14 heads on the front (DENSE) at the
Training Hall's r 0.17 (SIZE at this house's scale 2.45): the pylon band's four were taken out (the item 24 "few" rule) and the
head is r 0.127 (0.31 in the game). 2 the corner view and the four elevations read: open front with the liner seen through it,
glass end with its lattice, X panels, the back door in its ring. What still differs from the sheet: the density of rivets and
bars (the audit caps it), the round porthole in the door, the crest dome and its pipe, the green of the glass and tubes (the
game's light), the side views' depth (10.4 here), the lighthouse overlapping the front corner. Not seen: in Studio.

Checks (2026-11-23): `check.ps1` CHECK OK (855 tests); `types.ps1 src/server` 8 findings, the known ones in Dungeon,
ArenaFight and ArenaBots.

## Era 5 (levels 41 to 50), 2026-11-23

Sheet `views/dock_views_era5.webp` (2 x 2: front, left / back, right), gridded every 10 px (`tools/map/sheet_grid.py`).
Scale: the front's 579 px and the back's 575 px between the cornice's ends are hw * 2 + 0.6, **33 px a stud**; heights from
each view's ground line (front and left y 465, back y 967), the lawn y 0. Builder `dock5()` (body) in
`tools/blender/landmark_bodies.py`, called from `dock_set(5)` as `dock4()` is for era 4 (the old generic marble box, its
tiled gable and short-gable vault are gone); the vault is `training5_vault()` shared with new keyword arguments (`hv`,
`inset`, `ve`, `across`, `crest`, `finials`; their defaults keep the Training Hall's output: TrainingRoof5 2,272 and
TrainingVault5 3,088 rebuilt identical). It uses the capital's moulds (`cl_pilaster`, `cl_entablature` with blocks 2
apart, `cl_column`) and `arch_core`, `ring_band`, `courses`.

### Measured (drawn / before / new)

| What | Drawn | Before | New |
| --- | --- | --- | --- |
| Hall | 17.4 over the cornice, side about 10.9 deep | hw 8.4, 10.4 deep | hw 8.4, 10.4 deep (kept) |
| Plinth | 0.75 | 0.95 | 0.75, cap to 0.9 |
| Entablature | 4.85 to 5.6 | ph 8.4 to 11.4 | 4.55 to 5.9 (`wallH` 5.5) |
| Great arch | half 3.3, spring 3.2, crown 4.35 | open between corner piers | half 3.0, spring 3.15, crown 4.2, archivolt (gold edge) to 4.5, imposts |
| Portico | pairs at x +-4.0, +-5.25, r 0.6 | four columns r 0.55 at 1.9, 4.5 | x +-3.95, +-5.3, r 0.55, line 1.2 before the wall, on two plinth blocks; entablature +-6.25 back to the wall |
| Front pediment | base 5.65, apex 10.5, half 6.5 | tiled gable | base 5.9, apex 11.2, half 6.5, face 1.95 before the wall, gold rakes, ball and eave finials |
| Front windows | x +-6.6, 1.2 x 2.5 glass at 2.8 | none | ours at x +-6.65 |
| Sides | 3 arched windows between 4 pilasters | panels, pilasters | pilasters z +0.4, 3.6, 6.8, 9.9 from the front; windows at +2.0, 5.2, 8.4 |
| Back | pediment apex 10.3, half 6.0; pilasters +-2.5, +-7.7; door half 0.76 to 3.7; windows +-5.1 | plank door, 4 windows | pediment half 6.0 (apex 10.8, same pitch as the front) in course lines; pilasters +-2.5, +-7.95; plank door half 0.85, round head to 3.6, surround, gold keystone, ring and straps; windows +-5.2 |
| Vault | crest 8.5 to 9.0, half about 8.3, gold ribs and finials | gold-ribbed barrel 16.4 high | half 8.15, spring 5.9, rise 3.0 (crest 8.9), ends half-ellipsoids 2.0 long under the pediments' roofs; DockVault5: 5 ribs across with a finial each, 3 over each end, foot rims |
| Fish | ring about 1.6 round at 7.3, laurels 6.5 wide | r 1.5 at top + 2.3 | r 0.95 (ring 1.51) at y 7.6, laurels 3.17 x 2.65, clear inside the tympanum (cornice 5.9, rakes' underside about 10.2) |

### The sheet's absurd points, and what is built instead (item 29)

- The lighthouse stands against the hall's front corner in the front view but at the back end in both side views: kept at
  the module's spot (`D_LX, D_LZ`, 3.1 clear of the +x wall), on the front view's side.
- The lighthouse is drawn hardly taller than the vault (gallery about 8.7, dome top 13.5): kept at the module's two grown
  heights (shaft 18.9 / 21.5), the village's tallest thing as the ladder says.
- The great arch cuts up into the portico's entablature and the medallion and laurels run from the frieze to the apex:
  the arch's crown stays under the entablature, the fish and laurels are scaled to sit clear inside the tympanum (the
  pediment raised 0.7 over the drawn apex to hold them).
- A pediment front and back with a barrel between, which neither closes: each pediment's marble roof runs 1.6 into the
  hall with a gable on its inner end, and the vault's rounded ends tuck under them (as the Training Hall's).
- The front pediment's doubled upper step and the gold finials floating on the vault's flanks: one pediment; the
  finials stand on the ribs' tops.
- The entablature mould (1.35) is taller than the drawn 0.75: the cornice stands 0.3 over the drawn.
- No rivets (marble and gold).

### What the module does (`Boathouse.luau`, era 5)

- `LOOKS[5]`: wallH 5.5, rise 3 (was 11 and 5). A new `era == 5 and bodied` branch; the unbodied build stays.
- Ghosts: `HouseBack`, `HouseSide`, `FrontWall` beside and over the great arch, `PierFoot` (the plinth blocks), `Post` (the
  columns), `Architrave` (the portico). The arch is open between the blocks to the floor and the landing.
- `DockRoof5` (plain tiles) at levels 41-47, `DockVault5` (gold ribs, finials) at 48-50 (f23), as before.
- The fish at (BX, 7.6) on the pediment's face (z HZ - 1.97), r 0.95; the f22 laurels are now `(r * 1.3 + 0.35) * 2`
  wide (era 5 is the only era with f22).
- f1 lanterns on the front corner pilasters (x +-7.95, y 3); f16 three gold lanterns under the portico at x 0, +-1.9,
  z HZ - 0.6, foot at 3.15; the net on the back wall between the door and the +x window.
- The lighthouse, its gallery, lantern room, columns (f24) and dome (f25) are unchanged.

### Windows (ours, `Window_Palace`, both faces)

Front x BX +-6.65, y 2.85, z HZ (0.5 x 1.05: the bay between the portico and the corner pilaster); sides x BX +-hw, z HZ +
2.0, 5.2, 8.4, y 2.85 (0.65 x 1.05); back x BX +-5.2, y 2.85, z zb (0.75 x 1.05). 14 openings. No openings written: the
Studio read writes `openings.json` `Dock5`.

### Numbers

DockBody5 6,308 triangles before the window cuts (Stone 976, Wall 392, Beam 2,536, Gold 2,356, Shutters 48); DockRoof5
2,272 (Roof); DockVault5 3,558 (Roof 1,924, Gold 1,634); RIVETS none. Config rows: `DockBody5_Stone`, `_Wall`, `_Beam`,
`_Gold`, `_Shutters`, `DockRoof5_Roof`, `DockVault5_Gold`, `_Roof` (`mesh = 0` until the upload); `DockBody5_Glass`,
`DockRoof5_Wall`, `_Gold`, `DockVault5_Wall` removed. DockLight5 / DockTall5 unchanged.

### Rounds

1. First build: composite elevations (body, vault, the tall shaft and stand-ins for the module's gallery, lantern, dome,
   fish and windows, 31.25 px a stud) laid over the sheet with `sheet_compare.py`: the hall's ends, the cornice, the vault's
   outline and crest, both pediments, the columns, the arch, the back door and windows meet the sheet within about 0.3;
   the pediments stand 0.5 to 0.7 over the drawn apexes.
2. Back and front checked again after the fish and laurel sizes were fitted to the tympanum: no change to the body.

Still differs: the lighthouse's place and height (above); the pediments a little higher; the stepped upper pediment and
the arched mouldings round the windows (the windows' own surround stands for them).
3. Uploaded, then the Studio read (the windows exist only once the body is uploaded: `bodied`, so the first read gave
   0): 20 open, 0 dark, the body re-cut (20 of 20), 7,186 triangles. Seen in Play at level 50 front and back
   (`review/dock-era5-l50-front.jpg`, `-back.jpg`): the fish medallion clear inside the tympanum, the vault with gold
   ribs, walked in from the landing through the arch. The lighthouse stands far taller than drawn (the module's grown
   heights, kept); the crane, awning and net stand before the arch as before. Not seen: level 47's plain vault, a phone.

### The owner's note: the pediment rebuilt (2026-11-23)

"chóp tam giác của nhà cá bị dựng sai rồi": the first pediment was one steep triangle raised over the drawn apex. The
sheet draws a low pediment (front pitch about 0.66, back about 0.5) with a stepped cap on top: an attic block half 2.0
whose own small gable has its eave at +3.4 and apex at +4.6 over the main eave. `dock5()` now builds
`pediment(F, zf, zr, back, pe, rise, bh)` with front `PE, RISE, BH = 6.4, 4.2, 1.7` and back `6.3, 3.2, 1.45`, cap
`CH, CE, CA = 2.0, 3.4, 4.6`: the main field a pentagon up to the attic block, the cap's gable field, raking bars and a
ledge 1.2 deep; the main gold rakes run up until they meet the cap's ledge (they stopped short and showed their ends at
first); slabs, finials, the ridge roll and the ball on the cap. The fish fitted to the lower tympanum: r 0.85 at y 7.45
(`Boathouse.luau`; was 0.95 at 7.6). DockBody5 7,690 triangles, uploaded; seen in Play at 50 front and back
(`review/dock-era5-l50-front.jpg`, `-back.jpg`). The lighthouse is left as it is.
