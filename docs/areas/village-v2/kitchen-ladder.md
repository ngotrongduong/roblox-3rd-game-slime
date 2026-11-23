# The Kitchen as a landmark: plan and upgrade ladder

Skill `landmark-build`, steps 2 and 3. Reference: `kitchen-ref-sheet.jpg` and `kitchen-ref-era1.jpg` ... `era5.jpg` in
this folder (ChatGPT chat `/c/6afae216-2974-83ec-a85c-e5b5281ae5b3`, 2026-11-16). The owner approved the sheet the
same day ("Duyệt"); it is built as `src/server/Kitchen.luau`.

## The building

A cookhouse that grows into a grand restaurant. The same three things at every era, so it reads as one building:
- **The hall**, front always wide open (posts, then arches, then columns) so the cooking line is seen from outside:
  the cooking line and the whole inside are `KitchenStages.luau`'s (section "The inside" below).
- **The great chimney** on the left as one walks in (+x), always the tallest thing, always smoking.
- **The terrace** on the right (-x): where the slimes' food is eaten; its cover is the part that changes most.

| Era | Levels | Look |
|-----|--------|------|
| 1 hamlet | 1-10 | thatch on brown timber posts, cream plaster gable, fieldstone chimney, a cauldron over the fire |
| 2 painted | 11-20 | cream plaster on teal beams, red clay tiles, red brick chimney with a cream cap |
| 3 town | 21-30 | stone ground storey with open arches under a jettied half-timbered storey, stone chimney |
| 4 slime tech | 31-40 | red brick foot, black steel frame, glass vault roof, copper hoods over the stoves |
| 5 capital | 41-50 | white marble and gold, columns and a pediment, blue slate and domes |

The pad today is x -14.3..14.3, z -11.7..11.7. The terrace needs room on the right: the area grows once to -x when the
lean-to arrives (an area may grow, never shrink); the size is measured at the build.

## The ladder

As the Granary's: an era's first level changes the architecture; levels 2-5 bring the four kitchen props, each slot
taking its next, different model (the kit's own, already in `KitchenStages.PROPS`); levels 6-10 add one feature each
(`f`), and a feature once added stays in every later era in that era's materials. Kind: N a new ornament or part,
U an ornament upgraded, M a material moved on, S a part swapped for the next one.

| Level | f | Kind | What changes, as a player sees it |
|-------|---|------|-----------------------------------|
| 1 | | | The cook shed: thatch on posts, the fieldstone chimney, a fire with a hanging cauldron |
| 2 | | N | Veggie crates |
| 3 | | N | Camp grill in the front yard |
| 4 | | N | Rain barrel |
| 5 | | N | Dish rack |
| 6 | 1 | N | Big lanterns hung on the two front posts: warm light on the front |
| 7 | 2 | S | The open gable truss is closed with cream plaster and a shuttered window |
| 8 | 3 | U | The chimney grows a third taller, gets a capstone and starts to smoke |
| 9 | 4 | N | A gold finial with the blue pennant on the ridge |
| 10 | 5 | N | **A straw lean-to on the right over a plank table and benches: the first terrace** |
| 11 | | M S | Era 2: teal beams, red clay tiles for thatch (the lean-to too), the chimney in red brick |
| 12 | | U | Pickle barrels |
| 13 | | U | Stone grill |
| 14 | | U | Hand pump |
| 15 | | U | Plate shelf |
| 16 | 6 | N | Flower boxes under the gable window and at the front corners |
| 17 | 7 | N | A small gabled wing at the right back with its own lit window |
| 18 | 8 | S | The lean-to's roof becomes a red-and-white striped awning |
| 19 | 9 | N | A dormer on the main roof |
| 20 | 10 | N | **A domed brick bread oven at the chimney's foot, its mouth glowing** |
| 21 | | M S | Era 3: a stone storey with three open arches, a jettied half-timbered storey over it, a stone chimney |
| 22 | | U | Spice cabinet |
| 23 | | U | Brick barbecue |
| 24 | | U | Stone sink |
| 25 | | U | Serving cart |
| 26 | 11 | S | The terrace is raised on stone with a balustrade wall |
| 27 | 12 | N | Striped parasols over new tables: the terrace reaches further out and, since the owner's note of 2026-11-17 ("mở rộng ra phía sau"), back past the wing to z 17.5 with four parasol tables there |
| 28 | 13 | S | The blank side bays of the stone storey become lit arched windows |
| 29 | 14 | N | The chef-hat emblem with wheat ears on the gable |
| 30 | 15 | N | **A smokehouse turret on the chimney: a timber lantern room under a red cone roof** |
| 31 | | M S | Era 4: brick foot, black steel frame, a glass vault roof, copper hoods; the chimney banded in iron and brass |
| 32 | | U | Ice box |
| 33 | | U | Steel grill |
| 34 | | U | Steel sink |
| 35 | | U | Buffet warmer |
| 36 | 16 | N | Blue banners on the front piers |
| 37 | 17 | N | Copper pipes from the chimney over the glass roof |
| 38 | 18 | U | A brass gear wheel round the emblem on the gable |
| 39 | 19 | S | A glass canopy with hanging lamps over the terrace, in the awning's place |
| 40 | 20 | N | **Two kettles of glowing green goo beside the chimney, piped into it** |
| 41 | | M S | Era 5: white marble and gold, columns across the front, a pediment, blue slate; a marble chimney |
| 42 | | U | Goo fridge |
| 43 | | U | Plasma grill |
| 44 | | U | Goo tap |
| 45 | | U | Food dispenser |
| 46 | 21 | N | A balustrade with gold urns along the roof's edge |
| 47 | 22 | U | A gold crown on the chimney's top |
| 48 | 23 | U | The emblem's hat becomes a golden chef slime between gold laurels |
| 49 | 24 | S | The terrace becomes a round colonnade under its own small blue dome |
| 50 | 25 | N | **The great blue dome with gold ribs and a gold lantern over the hall** |

Walked against the step test (section 2 of the skill): no row is a count alone (one dormer, one wing, two parasols
that arrive together, two kettles together); every row is outside or in the open front; nothing is taken away (the
awning becomes the canopy, then the colonnade: the same part in its next form). The weakest rows, to be made big
enough at the build: 6 (lanterns of 1.6 studs with real light), 9 (finial and a 2.6-stud flag), 16 (boxes 3 studs
wide, bright flowers). Seen at the last level of each era in the preview and in a play test (2026-11-16); the ten
levels of an era have not been walked pair by pair yet. ChatGPT's one review (2026-11-17) changed no row: its fixes
gave depth to parts the rows already name (the lean-to's straw, the awning, the stone arch, the glass vault's
face, the capital's portal).

## The inside (the owner, 2026-11-24: redesigned for every era, one station a cook)

`src/server/KitchenStages.luau` (table `ERA`), the line in `Kitchen.line` (`Kitchen.luau`, table `LINE`), the furniture
from `tools/blender/kitchen_interior.py` (KitchenHob2-5, KitchenTable1-5, KitchenShelf1-5). Zones, front to back: the
cooking line across the hall (one station for every cook: 1, 2, 3, 4 from levels 1 / 11 / 21 / 31, each cook facing
their own, `WorkFaceN` read by `Spots`), the prep table behind it, stores along the right wall (counter, ingredients),
water and dishes along the left, the bread oven at the back left from era 3, shelves on the back wall.

| Era | Line (x across) | Behind it |
|-----|-----------------|-----------|
| 1 | the stove (0), the cauldron at -7 | trestle table, two plank shelves |
| 2 | stove -3.6, brick hob 3.6 | painted table, dresser on the back wall and one on the right |
| 3 | iron hob 6.8, stove 0, iron hob -6.8 | butcher block, bread oven, two timber shelves |
| 4 | four steel hobs under the copper hoods (stove gone) | double steel island, a second island at level 39, steel racks |
| 5 | four marble-and-gold hobs | marble island, a second at level 49, marble cabinets |

An era's first level is the big change (the line, the oven, the counter and firewood at their places); after it one
part at a time: 2 ingredients, 3 grill, 4 water, 5 dishes, 6 half the shelves, 7 the prep table, 8 the other shelves,
9 the second table (eras 4-5). Until its level a piece is the era before's at its new place. The work mats stay
invisible markers. Measured clean with `tools/map/prop_overlaps.luau` at the 1st, 5th, 9th and 10th level of every era
(2026-11-24); eras 2 and 5 have a sloped stone kerb inside their walls, everything stands before it.

## Which shapes go where

| Goes to | Pieces |
|---------|--------|
| Parts (`Architecture`) | hall walls, posts, arches' piers, slab roofs, the chimney's shafts and bands, the oven's base, the wing, the dormer, awning slabs in stripes, tables and benches, banners, flower boxes, the terrace floor, the glass vault as flat panes between the ribs |
| Blender, reused from the Granary | cone roof with tile rows (the smokehouse turret), royal dome (both domes), column capital and base, balustrade run with urn (terrace wall, roof edge), copper pipe elbow, brass gear wheel, glass-and-iron dome (the kettles' caps) |
| Blender, new (in `tools/blender/granary_pieces.py`) | chimney crown, copper vent hood. The vault ribs stayed straight beams (a curved model stands off flat panes); oven, parasols and cauldron came from the owner's sheets instead |
| Meshy, the owner | chef-hat emblem with wheat ears (carved plaque, eras 3-4); a chef's hat alone (worn by the game's own slime, gold, at era 5); a pair of gold laurel branches (era 5 pediment); a pot rack; and from his sheet models: brick and stone ovens, the cauldron on its frame, parasol tables, flower boxes, the slime banner, the ridge finial |
| Meshy, already asked for the Granary | the thatched gable roof (era 1 roof), the wall lantern: the same models fit here |

The golden chef slime is the game's own slime body in gold with the owner's chef hat on it, as the Granary's statue.
The kit names of every piece are in `hard-pieces.md`.
