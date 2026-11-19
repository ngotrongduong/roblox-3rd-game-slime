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
