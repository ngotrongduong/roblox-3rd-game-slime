# HonorHatched v2 (built in Blender from scratch) - rounds

Reference: art/concepts/honor_boards/hatched.webp, front crop tripo_hatched_front.png (1536 px). Measured there: foot row
1450, egg top row 88, centre column 780, k = 17.16 / 1362 studs per px. Plinth 278..1282, pillars 318..445 (shaft),
panel (dark) 535..1025 x 538..1097, frame outer 470..1085 x 487..1145, eave 322..1238 at rows 420..472, roof top row 300,
gable apex row 238, top egg 625..935, slime centre row 262 r 112 px. Depths inferred from the three-quarter view.
Script: tools/blender/honor_hatched_build.py (runner .ps1 <round>); pictures review/<round>_{front,threeq}_cmp.png.

## r1 - first draft (19044 tris, IoU front 0.868)
All pieces placed. Wrong: 2.4x over budget (two-segment bevels, 4 rows of bevelled tiles = 4588); colours grey under
Workbench; finials read as balls; laurel leaves twig-thin; slime eyes too small; lid too small.

## r2 - budget (8496 tris)
One-segment chamfers, 3 tile rows without bevel, no tiles on the hidden back. Colours still grey (exposure had no effect).

## r3 - light and shapes (8456)
EEVEE with a soft sun and grey sky: colours now read like the picture. Finial eggs taller with a zigzag crack step.
Lower shell rim raised, flat painted spots, deeper crest cusps. Lid tipped the wrong way.

## r4/r5 - details (8232)
Lid tipped right-side up, stone darker, leaves bigger (semi-axis 0.5), eyes/mouth/cheeks bigger. Slime poked through the
shell's front.

## r6/r7 - egg (8008, IoU front 0.869)
Slime flatter in depth and set back inside the shell; rim lowered so the face shows. Final.

## r8-r11 - orchestrator's list (final r11: 8972 tris, IoU front 0.869)
r8: bigger rounder slime set in the shell, big oval eyes with glints, D-shaped open smile with a tongue, red cheeks; lid
tipped back and left on the head; hipped roof with 5 staggered rows of wedge shingles (each row steps over the next),
lower front pitch; thick gold rim along every crest scallop; frame bars bevel 0.11 x2, corner blocks 100 px and 0.28
proud; swept ribbon dipping under the egg with forked tails, knot and two loops; raised zigzag band on the finials.
10028 tris; ellipsoid laurel leaves read as beads. r9: leaves as pointed lens slabs (bevel on them cost 1800 tris: off);
ring closed at the top and leaves thin. r10: leaves wider, arcs stop short of the top, knot moved up onto the band; tails
lifted like horns. r11: tails lowered, roof sides 3 tiles a row.

Still differs: board is 12.6 studs wide (picture proportions; brief's 11.46 would squeeze it 10%); no zigzag line drawn on
the gold finials (one colour: a step instead); ribbon is a flat band with forked tails, not the picture's curled bow;
slime face has no open-mouth shape detail; picture's gold is shinier (Metal in game will help).
No fresh judge subagent was run (no agent tool in this session): the comparison is my own.
