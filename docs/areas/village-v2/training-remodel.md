# The Training Hall remodelled against its four-side sheet (the owner, 2026-11-19)

Same method as the Breeding House's (`breeding-remodel.md`): measured on `views/training_views_era1.webp` with a pixel
grid (`tools/map/sheet_grid.py`, every 10 px), then laid half over Blender elevations of the body, gable, lookout and
cabin rendered together at 30 px a stud (`tools/map/sheet_compare.py`). Heights are over the floor (model y 0.4).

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
