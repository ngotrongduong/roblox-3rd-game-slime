# The Dock remodelled against its four-side sheet (the owner, 2026-11-19)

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
