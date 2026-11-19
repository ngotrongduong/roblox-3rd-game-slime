# The Breeding House remodelled against its four-side sheet (the owner, 2026-11-19)

Same order and method as the Garden's (`garden-remodel.md`): measured on `views/breeding_views_era1.webp` with a pixel
grid (`tools/map/sheet_grid.py`, every 10 px), then laid half over the Blender elevations at the same studs
(`tools/map/sheet_compare.py`). Heights are over the floor (model y 0.4).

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
