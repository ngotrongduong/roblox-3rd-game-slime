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
