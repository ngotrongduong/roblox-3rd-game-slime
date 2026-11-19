# Breeding House era 2, rounds (2026-11-20)

Reference: `views/breeding_views_era2.webp`. Each round: build `BreedingBody2` + `BreedingWing2`, render the four
elevations, lay the sheet's quarter over them (`sheet_compare.py`), list what differs, fix.

## Round 1
Heights from the sheet's pixel counts: wall 8.4, pitch 0.9, arch spring 4.8 / rise 2.2. Overlay (front): the sheet's
hall plate stood at 7.7 and its rafters met the egg collar at 11.9 near x 3: the body was 1.4 too tall and too steep;
stove chimney 1.5 too high and too far out; the stove roof too flat; the wing too wide. Also: a blob under the stove
(courses on a back face with u0 > u1), rivets r 0.12 flagged SIZE (0.28 in game, the standard is 0.31 to 0.37).

## Round 2
Wall 7.6, pitch 0.75, rise 6.75, arch spring 4.4 / rise 2.0 / ring 0.8, stove roof high end 7.0 falling 0.25, chimney
at hw + 2.5, 2.4 wide, cap at 11.8; wing 4.6; rivets 0.135. Overlay front and back: the hall's outline, eaves, arch,
corner posts, door and windows' places meet the sheet within about 0.5 stud. Left:  stove roof and chimney in the
middle of the depth as drawn. Remaining: the sheet's stove roof climbs higher at the hall; no knee braces; 8,259 triangles.

Judge: no fresh subagent could be started from this thread, so the rounds were judged by the overlay and by looking at
all four elevations and the iso (`art/models/granary/blender/BreedingBody2_*.png`); the orchestrator should run the
ROBLOX.md judge on the Play shots.
