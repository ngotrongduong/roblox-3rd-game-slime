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
