---
name: landmark-build
description: Use when a village building of Goo Lineage V2 that upgrades through its 50 levels is built or rebuilt as a landmark (Granary, Kitchen, Garden, Breeding House, Training Hall and Dock all wear Blender bodies), when one of them is refined (proportions, small details: section 3c, one building a session), when the owner sends a note on a finished landmark, when its upgrade ladder is planned or judged, when a shape is too hard for Roblox parts and must go to Blender or the owner's Meshy, or before changing src/server/Architecture.luau or a landmark module such as Granary.luau.
---

# Landmark build: one village building, from reference to locked

The owner's goal (2026-11-16): the village's buildings taller, with more fine detail, better finished and sensibly
built, about 90% like their reference, in real materials, hollow where a player can walk in. The Granary
(`src/server/Granary.luau`) went this road first, from 60-74 to 80-86 of 100 in ChatGPT's eyes; every later building
follows it so nothing is found out twice. Replies to the owner are in Vietnamese; every word in the game is English.

Read first, and only these: the two Granary sections of `.claude/skills/studio-build/LESSONS.md` ("Landmark buildings
from parts", "The Granary, a landmark built from parts against a reference sheet" with the notes under it),
`docs/areas/village-v2/hard-pieces.md`, and the header of `Granary.luau` as the worked example. Props that stand
round the building are skill `area-review` and `prop-craft`; sending pictures is skill `chatgpt-review`.

## 1. The road, in order

Each step has its gate. Do not start a step before the gate of the one before it.

1. **Reference.** One ChatGPT concept sheet of the ONE building at its five eras (skill `chatgpt-art`, the village's
   earlier sheets as the style lock), saved as `docs/areas/village-v2/<name>-ref-era<N>.jpg`. *Gate: the owner says
   the sheet is the model.* This is the only thing he must approve before building; nothing is built without it.
   What gave a usable sheet at the first try (the Kitchen): a new chat, the Granary's sheet and the village concept
   attached, "ONE new sheet in exactly the same style, layout and camera as picture 1" (three on top, two below, the
   same farmer figure for scale, grey studded ground, no text), then each era in one clause, then the rules that
   make it ONE building (what stays on which side at every era, what is always open, each era taller and richer).
   The owner's rule (2026-11-17, the Garden: "cho nó thêm cả các hình của những tòa nhà khác nữa"): the request
   always carries the village's concept paintings (`concept-era1-hamlet`, `era3-town`, `era5-capital`: the district
   is in them) AND the earlier landmarks' sheets, five pictures a message; one sheet alone as the style lock gave a
   garden lower and plainer than its village, and a second request.
   With the pane hidden, carry the pictures by script (skill `meshy-multiview`, "With the pane hidden"). Cut the
   sheet into the five era files with a small PIL script; send the whole sheet to the owner.
2. **Ladder.** Write the building's 50 steps as a table in `docs/areas/village-v2/<name>-ladder.md` BEFORE any code
   (section 2). *Gate: every row passes the step test.*
3. **Sort the shapes** (section 3) into parts, Blender and Meshy, and fill `hard-pieces.md`; look first at what the
   earlier landmarks' pieces already give (domes, cone roofs, columns, balustrades, pipes, gears are shared) and at
   the owner's sheet kit (`src/shared/ConfigMeshyKit.luau`: ovens, parasol tables, banners, flower boxes, lanterns,
   finials, stalls; a piece is worn with `painted(name, cf, scale)` over its part stand-in). Steps 2
   and 3 are paper and are done while the owner looks at the sheet. Once he has approved it, send ONE request to
   ChatGPT for the Meshy pieces' reference pictures (two 2 x 2 sheets hold eight pieces; the request text of the
   Granary is in `hard-pieces.md`), cut them into `art/models/<name>/refs/` and send them to the owner, so he builds
   while the rest goes on.
4. **Build from parts.** One module a landmark on `Architecture.new(...)`: a palette and sizes per era,
   `features(level)`, a part stand-in for every hard piece. Hollow hall, tower on tie beams, roofs as two thin slabs.
5. **Blender pieces.** Added to the village's one script (`tools/blender/granary_pieces.py`), every object its own
   `Config.LibraryKit.Props` entry `<Piece>_<Slot>` with `mesh = 0`; the module asks by name and keeps the stand-in
   when it gets nil. So the code ships before any upload and the ladder never changes.
6. **Look, in Edit, without a play test.** The preview tool (`tools/map/landmark_preview.luau`, the module passed as
   `Landmark=src/server/<Name>.luau`; its header has the command) builds the levels in its `LEVELS` list side by
   side with the Blender AND Meshy pieces on; `screen_capture` with a camera position shoots them. Self-review
   against the reference (section 5) and fix. Destroy the preview folders at the close.
7. **One play test** (StudioTest only): `tools\map\sync_all.ps1 -StudioId <id>` (the whole game, so Config and every
   module of the chain are fresh), `_G.AreaShow` at the last level of each era (`task.wait(1.5)` in the same call,
   then the shot), read the console. When the owner's cloud place is already open (`list_roblox_studios` shows
   "Slime"), do step 11's upload of the new Blender pieces FIRST, so this one play test shows the real meshes;
   otherwise it shows the stand-ins (`mesh = 0`). Play follows the server's clock and is often night: the shots
   are taken in daylight through a client `BindToRenderStep` that writes the day's Lighting values (LESSONS, "The
   Garden"), unbound again before the owner gets Studio back. One camera for all five eras, set once.
   *Gate: no error, the look holds in the game's light.*
8. **ONE ChatGPT review, at the end** (the owner's requirement; my own way first): the five era shots, sent in the
   chat that drew the reference sheet, with scores per era and the 5-8 best fixes asked for. Once the meshes are
   uploaded, step 7's play-test shots ARE the review shots (daylight, the real floor and stations: the Training
   Hall); otherwise the Edit preview's (the pieces on; closer than the self-review shots, the building filling half
   the frame), with one paragraph saying what must not be judged (the preview's empty hall and lawn). Check
   every point against the code and the reference, then ONE last edit. No second round. When that edit changes
   colours or glass, shoot the five levels once more in Play (the camera and `_G.AreaShow` are already known:
   about ten calls) so the pictures the owner gets are the final state.
9. **Close.** `tools\check.ps1` (CHECK OK), `tools\types.ps1 src/server` (TYPES OK), the final shots in
   `docs/areas/village-v2/review/`, `docs/STATUS.md`, new lessons into `LESSONS.md` and INTO THIS SKILL in the same
   commit, commit only the job's own paths.
10. **The owner's part**, asked in the closing box and never waited for: his Meshy pieces (Smart topology), any
    ChatGPT sign-in, and opening his cloud place ("Slime") in Studio for the mesh upload.
11. **Upload and wear the real meshes** (once that place is open; done for the Granary and the Kitchen, 2026-11-17):
    `node tools/kit/upload_village_pieces.js <the cloud place's studio id>` uploads every new file under
    `art/models` and writes the ids into both configs. An uploaded file comes in half a turn round and
    `server/LibraryKit` turns it back: look at ONE piece with a front, alone, from both sides, first. Then
    `tools/map/real_kit_preview.luau` + the preview tool, one shot an era (ONE `screen_capture` a message), one
    play test, the checks. Never save the cloud place. A NEW piece has no row for the script to fill ("NOT IN
    CONFIG"): write its `Config.LibraryKit` rows from `pieces.json` (`size_studs_xyz`, `centre_studs_xyz` as `at`)
    and the ids in `village_ids.json`. Cloth on a worn mesh (a sunshade, rope, a sack) is SmoothPlastic: Fabric reads
    as a dark knit on our meshes.
12. **The owner's notes after the lock** (he plays it and sends a picture with one line): do exactly what the note
    says, at every level it touches, the same turn. A piece he takes out leaves its ladder row empty: give that row
    its next-best step at once (the Garden's rose arch became two clipped bushes in pots, a piece of his own
    sheets) and say so; fix the ladder file, `hard-pieces.md` and STATUS in the same commit. Show it in the game:
    if Studio is in Play (he is in it), stop it, `sync_all.ps1`, start it, `_G.AreaShow` at the levels the note
    touches, one shot each, then give the camera back (`CameraType = Custom`, the RenderStep unbound) and leave
    Play running. Types and check before the commit, as always. No ChatGPT round for a note of his.

## 2. The upgrade ladder (the owner's rules, 2026-11-16)

"Sau mỗi nâng cấp nhỏ sẽ có một chút thay đổi cho công trình ... Những thay đổi này tuy nhỏ nhưng phải nhìn thấy
được dễ dàng và thực sự là thấy có sự nâng cấp hơn cấp trước chứ không phải kiểu trước có 2 bông hoa bây giờ thì có
3 bông. Nói chung là phải có sự thay đổi về hình thái, màu sắc, chất liệu rõ ràng." And earlier the same day: one
small part a level, the biggest change at the last level.

A step is ONE of these four kinds, his own list:

| Kind | What changes | Granary examples |
|------|--------------|------------------|
| A new ornament | something that was not there | a bell, banners, a weathervane, a second silo |
| An ornament upgraded | the same thing in its next form | a plain lamp to a lantern, a cone cap to a dome |
| A material moved on | a surface takes the next material | thatch to clay tiles, wooden silo to stone |
| A part swapped | one part becomes the next era's part | the tower cap, the door, the lean-to roof |

The step test, every row of the ladder:
- **Seen at once**: from the plot's play camera, with level N and N+1 side by side, a person told nothing points at
  the change. It is a change of SHAPE, COLOUR or MATERIAL on something at least about 2 studs big or a whole surface.
- **Never a count alone**: a third flower, a fourth crate, one more window box is not a step. More of the same only
  counts when it changes the outline (a second silo does; a third sack does not).
- **Never hidden**: not inside the hall, not behind the building, not under a roof.
- **Better, not just different**: richer material, finer form, more light. Nothing is taken away at a later level.
- **The grandest step is level 50**, and each era's last level carries that era's biggest step (my reading).
- A step is its own piece: a Blender or Meshy model is never one fused building, so each piece can arrive, change
  material or colour on its own level.

To judge a ladder cheaply: put an era's ten levels in the preview tool's `LEVELS`, shoot the row once, walk the pairs.

## 3. Which shapes go where

Hard shapes are never faked from parts (the owner's rule). Decide at step 3, not after three rounds of trying.

| Goes to | Shapes | How |
|---------|--------|-----|
| Parts (`Architecture`) | only what must be hollow or flat: the shell of a hall a player walks into, floors, slab roofs over it, the pieces a level switches on one by one | the builder `b`; materials carry the texture |
| Blender, by me (the default for what is SEEN) | every regular shape, whole small buildings included (sheds, stores, kiosks, gate houses nobody enters): chamfered blocks, arches with mouldings, columns, tile courses, rivets, mullions, cone roofs, ribbed domes, balustrades, pipes, gears | one script, one mesh object a MATERIAL, lowest triangle count, a kit prop; the game paints colour and material |
| Meshy, by the owner | organic or sculpted: statues, crests and cartouches, shaggy thatch, ivy, sacks, lanterns with fine iron, animals | a row in `hard-pieces.md` and a ChatGPT reference picture of the piece alone; Smart topology |

Blender first (the owner, 2026-11-17: "blender dựng hình tốt hơn là dùng roblox tại sao bạn không dùng cách đó?",
after part-built yards looked poor beside ChatGPT's pictures). Parts were my convenience, not the better look. The
garden's tool stores of eras 4 and 5 are the worked example (`tool_store_tech`, `tool_store_royal` in
`tools/blender/granary_pieces.py`, `Garden.toolStore`; how in `studio-build/LESSONS.md`, "Whole small buildings from
Blender"). When a landmark's own visible face is next reworked, its facade pieces (door surrounds, window frames,
cornices, roofs) go the same way, over the part shell.

Before modelling a Blender building: measure the picture at the footprint's width (plinth, eave, roof cap, door,
each opening's share of the front), and look through the kit for every small fixture on it. What the kit has is
worn, not modelled again (the owner, 2026-11-17: "chúng ta có sẵn một số props cho cây đèn rồi, hãy dùng nó để bớt
công việc bạn phải dựng hình đi"): lamps and lanterns (`WallLantern_Iron`, `LampPost_*`, `Pillar_Lantern`), flower
boxes, banners, finials, barrels (`src/shared/ConfigMeshyKit.luau`, `docs/kit/README.md`). The game hangs it on the
Blender building at a point the script names.

A slime statue is neither: it is the game's own slime (`ClientKit.SlimeBody` in a Model, `ScaleTo`).
`hard-pieces.md` is the ledger: piece, era, what it replaces, reference file, model. A piece nobody has built yet
keeps its stand-in and is named in the review brief as "not to be judged".

## 3a. The house's body from Blender (the owner, 2026-11-17)

"dựng lại tất cả các công trình bằng blender ... với mỗi tòa nhà bạn hãy yêu cầu chatgpt cho xem hình tham chiếu ở
các mặt khác nhau"; "cánh cửa chính mở nhé, và có thể đi vào bên trong nhà"; "chủ yếu là dựng phần khung và kết cấu
của căn nhà thôi, những phụ kiện kiểu như đèn, hoa, chậu hoa, các thứ khác đều có sẵn rồi". The Granary's era 1 is
the worked example (`tools/blender/landmark_bodies.py` `granary1`, `Granary.luau` `SHELL`); its eras 2-5 are the
worked example of one builder for several eras (`granary(era)`, `SHELL_LATER`, `SHELL_GLASS`).

- **Four sides first.** One ChatGPT request an era: the era's cut of the concept sheet attached, "ONE sheet, 2 x 2,
  the same building seen straight on from the front, the left, the back and the right, same scale, flat light, the
  main door open". Rows in `tools/chatgpt/views.py`, sheets in `docs/areas/village-v2/views/`. Look at the sheet of
  the era being modelled, not all five at once.
- **What the body is**: frame and structure only: plinth, walls with their timber or stone, door frame and open
  leaves, window frames and panes, roof with its ridge and verges, tower, lean-to or wing. One mesh object a
  MATERIAL (`<Name>Body<era>_Stone`, `_Plaster`, `_Timber`, `_Thatch`, `_Planks`, `_Iron`, `_Pane`), held at
  `b.at(0, 0, 0)` (the middle of the front wall's foot), built on the module's own `LOOKS[era]` numbers so every
  feature of the ladder still lands on it. Lamps, flowers, boxes, banners, clocks, flags, sacks, ivy and every other
  fixture stay the kit's and the module's, switched on by level as before.
- **The part shell stays as the collider** (`b.ghost(names)` in `Architecture`): a named part that is not solid is
  not made; a solid one stays opaque, 0.12 smaller, no shadow, hidden inside the model. Players stand, are stopped
  and walk in exactly as before, and the camera still stops at the walls. A shut door lies on the wall; the great
  door is a real opening. Ghost is switched off round the parts that reuse the shell's helpers but must show
  (dormers, the store inside, a part-built wing).
- **The owner's windows are seen through** (his notes, 2026-11-19: "từ bên ngoài hay bên trong đều có thể nhìn xuyên
  qua"). A house that wears `Window_Log`/`_Green`/`_StoneArch`/`_Iron`/`_Marble` gets clear glass in each and its
  walls opened behind them, in this order once its body is built: (1) the preview of the house
  (`real_kit_preview.luau`, then `landmark_preview.luau`) at each era's FIRST level that has all its windows (the
  Granary's era 5: 41), then `tools/map/window_openings.luau` lists the windows `b.finish()` opened (where they are,
  their scale), keyed by the body's first word and era (`Breeding1` for `BreedingBody1`; the `Boathouse` module's
  bodies are `DockBody*`, so it is keyed `Dock1`), and
  `tools/map/merge_openings.py <result> Breeding1` puts ONLY the remodelled eras into
  `art/models/windows/openings.json` (the preview returns all five; an era not remodelled yet must not be cut);
  an era whose roof is two pieces a level switches, at two heights (the Garden's 3: `GardenRoof3` on the walls at 21,
  `GardenStorey3` on the storey at 30), gets the preview at BOTH levels and a key per piece beside the era's (the
  body's: both lists), since `window_cut` takes a piece's own key first; one key for both cut each level's windows into
  the other piece's tiles and wall (2026-11-22). Opened panes are solid (`b.finish`), so a low sill is no doorway;
  (2) `landmark_bodies.py` rebuilds the bodies: `window_cut.py`
  pushes each pane's outline from 0.3 in front of the glass through the wall, and its `STILL SHUT` line names a
  window something still covers (a roof crossing a gable window is a clash of the design, not of the cut); every
  window must show as cut in one piece or the other ("8 of 12 ... through 1 objects" in the body, the other 4 in the
  lean-to); (3) take
  the re-cut bodies out of `village_ids.json`, upload, and count open against dark glass per era in Play: the counts
  must equal `openings.json`'s. A module that places its windows only under `bodied` (the Dock's era 5) shows none
  while the body's rows are `mesh = 0`: upload the uncut body first, then read the openings, then cut and upload again
  (a read of 0 openings means this). A preview that counts every window dark ("12 dark") means the module never calls
  `b.finish()`: the Breeding House had none until 2026-11-19, and the Training Hall and the Dock still have none (add
  it before their windows). `b.finish()` (the last line of the module's `raise`) cuts thin walls of parts round
  each opening and leaves a window dark only on a mass that covers its middle (a dormer's, a turret's); a loft floor
  or a crate that reaches the edge of an opening is seen through the glass. New windows' frames go through
  `tools/blender/window_glass.py` first (the opened frame, the `<name>_Glass` piece, `meshy/panes.json`); a frame
  uploaded again is copied into its `Window_*` row by hand (the upload script's regex does not reach those rows).
  Ours replace every old window of a bodied era, the game's part `b.window`s and the body's own frames too (the body's
  wall left whole for `window_cut`); grep `b.window` in the module for the ones a remodel missed (the Kitchen's eras 4
  and 5 still had them at the back, the piers, the side bays, the wing and the dormers). Size each to its wall in Play,
  not to the old one's place: at scale 1 ours stood lost on a 28 by 19 back wall (1.5 then); over a flower box the sill
  stands over the flowers; between columns or pilasters the frame is narrower than the gap.
- **The great door stands open** at every era, leaves swung about 100 degrees against the wall outside, and the
  floor inside is clear enough to walk in. Prove it in Play: `Humanoid:MoveTo` from 26 studs out to 14 inside, then
  at a side wall from inside and from outside; print the positions in the area's frame.
- Rows go into `src/shared/ConfigMeshyKit.luau` (the script prints them as `ROW` lines); upload with
  `upload_village_pieces.js`; a body changed after its upload is taken out of `art/models/village_ids.json` first.
- `sync_all.ps1` BEFORE the Edit preview when Config changed (the preview failed on an old Config in the test
  place). When the open test place holds an older map than `Layout`, `_G.AreaShow` builds on wild lawn: clear the
  terrain there in Play (never saved) and say so.
- **Eras that share one shape get ONE builder** (the Granary's eras 2-5, `granary(era)`: all four built, uploaded,
  wired and proved in one sitting). Copy the module's `LOOKS[era]` into a `LOOK` dict (sizes) and a `PAINT` dict
  (each colour field); the builder reads only those. What made it work at the first try:
  - A mesh is one of the Look's colour FIELDS (`Stone`, `Wall`, `Lower`, `Beam`, `Board`, `Surround`, `Frame`,
    `Roof`, `Door`, `Band`, `Glass`, `TowerWall`, `TowerCap`, `Gold`), not a material name: the module then paints
    it `L.<field>` and the skin gives the material. Two fields of ONE colour at an era share one mesh under the
    first field's name (skins are keyed by colour), an empty field has no mesh; `piece` returns nil for a mesh the
    kit has not, so the module lists every field once and nothing else changes per era.
  - The ghost set differs by era: era 1's own (no wing, a part pyramid cap), the later eras' (plus jetty, quoins,
    pilasters, entablature, arch, oculus, wing, vault ribs), and the glasshouse's, which KEEPS the game's glass
    "Wall", "Gable", "Tower", "WingWall" (its body is frame, roof, stone and door only).
  - Luau's `math.round` rounds a half away from zero, Python's `round` to even: use `floor(x + 0.5)` wherever the
    module rounds (tile rows, bays), or a course count differs by one.
  - A part of the module that reuses shell names but must show (the wing's store) sits between `shell(false)` and
    `shell(true)`; a stand-in made only for era 1 (`LeanRailStop`) is under that era's condition.
  - `LANDMARK_BODIES=GranaryBody2,GranaryBody3` in the environment (set in a scratchpad `.ps1`) builds only those.
- **The roof-line rule** (the Kitchen): `b.gable` puts the roof's TOP on the line through (half width, wall
  height), so a timber whose end reaches that x near the wall height stands out of the roof (tie beams past the
  corner posts, rafters' eave ends, wall plates, jetty beams, eave bands). In the body every timber's eave end
  stays half a stud under that line; a ghosted SOLID beam of the module is shortened when `bodied` (a ghost is only
  0.06 a face smaller than the old part). Shoot each era's roof from above the eave in the Edit preview.
  The other way round, a plate under a tiled eave has its TOP at the foot of the eave's tiles (`tile_slope`'s first
  course starts 0.2 down the slope and is the roof's thickness deep), not under the slab's line at the plate's own
  face: on a steep slope with a short overhang that foot stands behind the plate's face, and the owner saw the plaster
  between them at once (the Granary's era 3 front, 2026-11-20).
- **Each window in the middle of its own stretch of wall** (the owner, 2026-11-20: "các cửa sổ bị lệch, phải căn
  chỉnh lại"): between the timbers of its bay, or between a door's ring and the quoins or a turret; a lantern over a
  window hangs over its middle, never on its shoulder. Shoot every face once square-on and look at each window
  against its neighbours before a house is called done; a window kept off the middle (a silo frame before it) says
  why in a comment.
- **A part a level switches inside one era is its own small model** (`KitchenTruss1`, `KitchenGable1`,
  `KitchenStack1`), placed under the module's own `features(level)` test; a hole the model has and the old part
  had not gets a new invisible stop (`BayStop`). An arch's ring starts inside the arch line.
- **Era clusters are shared moulds** (the owner asked, 2026-11-18, whether each building is drawn afresh or put
  together from pieces already made: put together). `landmark_bodies.py` holds them after the Kitchen: `arch_at`,
  `ring_band` (a voussoir or steel ring), `arch_wall` (a wall over an arch, the module's `archWall` in prisms),
  `rafter_pair`, `cross_roof` (a main gabled roof with a cross gable over the front, valleys clipped by `tiled`'s
  `a_from` and `cut`), `barrel` (a vault of courses, ribs and purlins). A new house calls them with its own
  numbers; a cluster two houses share is moved into a mould before the second house uses it, never copied.
  The Kitchen's era 2 added the tile moulds: `tile_slope` (a slope of separate domed tiles in staggered courses,
  each course's foot lipped, trimmed at valleys by `cut0` / `cut`), `verge_tiles` (the verge as a band of tiles
  two thick, not a thin board), `ridge_rolls` (a ridge of short rolls).
- **Measure the eave on a SIDE view and the verge on the FRONT** (the Kitchen's era 2): the front view shows only
  the verge; an eave taken from it hung 3.2 low and made the roof look taller than its walls in the side views (the
  drawing's eave was 1.2). A kit piece is never stretched to a drawn width: two `FlowerBox_Yellow` at scale 1, not
  one at the drawn 7.4 wide (it stood 5.4 tall).
- **Walk tests in the module's frame**: a house the area grows (`Config.Village.HouseScale`, round the module's
  `PIVOT_X`, `PIVOT_Z`) stands at `pivot + (x - pivot) * k`; the walk script converts its targets and prints back,
  or a target meant to be inside lands on a wall.
- **A roof that moves with a level is its own model** (`GardenRoof3` low over the stone storey, `GardenStorey3`
  the timber storey under the same roof): the body holds only what stays for the whole era.
- **`b.gable` under a ghost**: its two roof slabs, barge boards and ridge are trim (left out); only its "Gable"
  wedges stay as ghosts, so the model needs a gable prism 0..T deep at each end and no special roof case. On an
  EAVE-side face, cornices and rails stay under `top - pitch * n`.
- **A level that changes the house inside one era is looked at in the Edit preview** by putting it in the
  preview's `LEVELS` (the Garden: 1, 8, 25), then the list is put back.
- **Four-side sheets back from ChatGPT**: `main img` with `naturalWidth > 500` AND `alt` starting "Generated
  image" (a chat holds the attached references too). Sending: the composer is `div.ProseMirror`; clear a leftover
  draft, paste once with a ClipboardEvent (not `insertText`), send by `form button[aria-label="Send"]`. Fetching:
  one `browser_batch` a chat (wait, navigate, canvas to `receive.html`).
- **Proof on a cell the old test map covers with forest** (the Garden, plot 1 cell 1 1): server
  `Terrain:FillBlock` to Air from 4 under the stage frame up, a test pad 2 thick with its top at the frame's y 0,
  and on the CLIENT every `workspace.World` part over the cell made transparent (the scenery is drawn by the
  client: hiding it on the server changes nothing on screen). All of it in Play only.
- **Proof in Play, one call a level**: `_G.AreaShow(...)`, the character pivoted 18 studs before the door,
  `MoveTo` 20 studs inside repeated every half second, the position printed in the area's frame (door at z 0);
  "level 50: stands at x 0.0 y 8.7 z 19.2 after 3.1 s" is the proof line. Then one daylight shot of the whole house.
- **More moulds after the Breeding House** (built almost wholly from them): `planks`, `plank_door`, `gable_roof`
  (returns pitch, drop, ridge), `gable_wall`, `stone_stack`, `box_room`. Round towers, turrets and stacks are a
  `G.lat` lathe 0.04 wider than the module's solid cylinder, 12-16 sides.
- **Solid or not decides what a ghost does**: `b.trim`, `b.beam`, `b.rod`, `b.ball`, `b.disc` and `b.cyl(..., false)`
  vanish; `b.box`, `b.wedge`, slabs and solid `b.cyl` stay as colliders 0.06 a side smaller, so the model must wrap
  each of them. Read the helper in `Architecture.luau` before naming a part in `SHELL`.
- **`Architecture.grow` takes a piece by its PIVOT** against the module's `SPLIT_Z`: anything the hall carries on
  its face in front of that line keeps its drawn size under a grown hall (the Breeding House's storey windows and
  flower boxes hung small inside the arch, its marble columns, pediment ornaments and roof pipes stood small under
  a grown entablature, since the houses were grown). The split lies in front of the frontmost face piece's pivot
  and behind the yard's own things; list the level's parts in front of the hall with position and size in the Edit
  preview and look for drawn sizes (the preview IS grown, so its cameras stand about 30 out and 18 up).
  The Training Hall had it too (16.5, now 13.5): an emblem's raised parts stand 1 proud of its disc and are the
  frontmost pivots, so list by NAME and compare one model's pieces with each other (the shield's swords hung in the
  doorway while its disc sat on the pediment).
- **`bodied` asks for a field EVERY era's body has** (`<body>_Stone`): asked for `_Roof`, two eras whose roof is
  its own switched model silently kept the old part build. The preview's mesh count per level names it: a level
  whose count did not rise by the body's fields is not wearing its body.
- **A helper name the module already uses is not reused in `SHELL`** (the tower crown's "Merlon" also named the
  yard wall's): rename the shell's own (`TowerMerlon`). A solid plinth under a back door is made only when not
  bodied.
- **A pediment and a roof are measured, never raised to fit an emblem** (the owner's two notes on era 5, 2026-11-23:
  the Dock's "chóp tam giác ... dựng sai", the Training Hall's "phần mái ... sai"). Both pediments had been lifted 0.5
  to 1 over the drawn apex so the fish and the shield fit, which made them steep and hid the vault behind. Measure on
  the sheet the pitch (rise over half width), every step (the Dock's attic block and its small capping gable), and the
  vault's crest over the deck; build those, then shrink the emblem to the tympanum's largest circle. Raking cornices
  run up to the next member (a cap's ledge) or their ends show.
- **Walk proof from the server, one call a level**: a `_G.Walk(x, level)` that pivots the player's character 9
  before the door, `MoveTo` 14 inside ten times half a second apart, logs x/y/z in the area's frame and parks the
  character; then `_G.AreaShow` at the next level in the same call, and one shot.
- **The Dock is not an "AreaStage"** (its folder is `FishingPondL1.PondStage`): `_G.AreaShow` leaves the builds
  before it standing, three houses in one another. Destroy every "PondStage" child first (`_G.DockShow(level)`),
  and count one part by name (`HouseFloor`) to see there is ONE copy.
- **Where a grown house really stands is read, not worked out**: list its floor, landing and front posts in the
  area's frame (the Dock: floor z 68.7 to 94.2, not the drawn 34.7 to 60.2) before a walk or a camera is aimed.
  A character the client anchored does not walk: the server's walk helper unanchors the root first.
- An upload that stops with `HttpError: Unknown` is run again as it is: it skips what `village_ids.json` has.
- **A plain box that reads as a prop is a kit piece** (a hay bale by the warm room was a 4-stud box once grown):
  `painted(<kit name>, ...)` first, the box only as the stand-in.
- **ChatGPT by script, sync steps only**: page timers are throttled and an awaited script hangs the tool 45 s, so
  every step is its own plain call with a `wait` between (navigate, store, attach, clear, paste, check and send);
  a chat page still loading hangs ANY script: wait 10 + 10 + 8 s after `navigate` before the first one.

## 3c. Refining a locked building (the owner's next step, 2026-11-18)

"Bước tiếp theo là tinh chỉnh từng tòa nhà một, điều chỉnh tỉ lệ và các chi tiết nhỏ cho đẹp mắt và hoàn thiện
hơn." All six landmarks wear Blender bodies; now ONE building a session, in the order he names, is made finer.

1. **Look before touching**, one era at a time: the era's four-side sheet (`docs/areas/village-v2/views/
   <name>_views_era<N>.webp`), its concept cut (`<name>-ref-era<N>.jpg`), the body's four elevations
   (`art/models/granary/blender/<Model>_front.png`, `_left`, `_back`, `_right`) and the last play shot
   (`review/<name>-body-l<level>.jpg`). Measure the sheet at the footprint's width (plinth, eave, ridge, door,
   each opening's share) against the model's `*_LOOK` numbers, and write the list of what differs: proportion
   first, then joints and depth, then small detail. His notes, when he sends any, go first and exactly as said.
2. **Where a fix lives**:
   - shape, depth, joints, mouldings, tile courses: the builder in `tools/blender/landmark_bodies.py`
     (`granary1`, `granary`, `kitchen_set`, `garden_set`, `breeding_set`, `training_set`, `dock_set`); a cluster
     two houses share is fixed in its mould, and then every model that calls it is rebuilt and looked at;
   - a size the ladder stands on (half width, wall height, rise): the module's `LOOKS[era]` AND the script's
     `*_LOOK`, together, then the Edit preview at every level of that era's ladder rows that hang on it;
   - a stretch only: `piece(..., sx, sy, sz)` in the module, no new upload;
   - colour and material: the module's palette, tuned live in Play and then written into code;
   - a fixture (lamp, flower box, banner, finial): a kit piece moved, swapped or added, never modelled again.
3. **Rebuild only what changed**: `& "C:\Roblox 3rd game\tools\blender\landmark_bodies.ps1" <Model> <Model>`,
   look at the four elevations, take those models' rows OUT of `art/models/village_ids.json`, replace their `ROW`
   lines in `ConfigMeshyKit.luau` (size and `at` change with the shape), then `upload_village_pieces.js` with the
   cloud place open (never saved). A model's fields may not change name without the module's `slots`.
4. **Proof as before**: `types.ps1`, `sync_all.ps1`, the Edit preview at the era's last level, ONE play test for
   the building (walk in through the open door at each changed era, one daylight shot each, the console), the new
   shots over the old `review/<name>-body-l*.jpg`, `check.ps1`. The play recipe of each house is in
   `studio-build/LESSONS.md` (cameras, the Dock's `PondStage`, where the grown floor lies).
5. **What must not move**: the open great door and a clear floor; the ghost shell as collider (a body wall made
   thinner or moved leaves the old part showing: change the module's part with it); one roof an era; the
   upgrade ladder (a refined piece still arrives at its own level); the grown size (`HouseScale`, the split).
6. Close as section 1 step 9: lessons into this skill and LESSONS, STATUS, commit the job's own paths, the
   before and after shots to the owner, and say what was not seen (phone, the real plot).
7. **What the Granary's round taught** (2026-11-18, details in LESSONS "Refining the Granary"): measure the sheet's
   colours with `tools/map/sheet_colours.py` and take the LIT tone of each surface; most gaps were colour (frames,
   arch, hoops, glass, lit windows) and only three were shape (thatch thickness, door head, gable window); a field
   whose colour stops matching another gets its own mesh and a new config row by hand; in Play, clear the game's
   own level stage before `_G.AreaShow` (Granary: `PantryStages`, `PantryL1`).
8. **What the Kitchen's round taught** (2026-11-18, details in LESSONS "Refining the Kitchen"): a palette field
   the six landmarks share (each era's roof, the thatch) moves in all six modules and every `*_PAINT` together, or
   the one-roof-an-era rule breaks; chimneys are broad stacks 3 to 4 over the ridge, not pipes; a part that must
   look sculpted (a straw lean-to) becomes its own small model over its slab, the slab invisible and kept as the
   collider; glass over a dark hall reads navy at 0.4 see-through, 0.15 on the facade glass only; copy every `ROW`
   the rebuild prints, the uploader fills only the ids.
9. **What the Garden's round taught** (2026-11-18, LESSONS "Refining the Garden"): a colour change that keeps which
   fields share a colour needs no rebuild or upload; iron in Metal reads navy under the sky, so it is tuned LIVE in
   Play (recolour the stage's parts of the old colour, one call a try) and lands lighter and a little warm; barge
   boards go under a thatch's end, never in front of its tiers.
10. **What the Breeding House's round taught** (2026-11-18, LESSONS "Refining the Breeding House"): the thatched
    `gable_roof` is a mould three houses share (Breeding, Training, Dock); its new straw reaches the other two at
    their own rebuild. The yards wear the owner's fences and gates (`YardKit`, LESSONS "The owner's fences and
    gates"): a run of post-cut sections ends with the bare one at a gate, whose model carries its own end posts; a
    banner on a gate pier hangs above the gate's flower boxes. A round that touches a yard keeps `YardKit.fence`
    and `YardKit.gate` and moves only the run's ends.
11. **What the Training Hall's round taught** (2026-11-18): with the shared moulds already fixed, a round is colour
    plus one rebuild (era 1's body for the straw): measure, set `LOOKS` and `*_PAINT` together, rebuild, take the
    model out of `village_ids.json`, paste its new `ROW` sizes with `mesh = 0`, upload, one play test with the
    house's camera (`f * lookAt((52, 36, -44), (-6, 15, 34))` on cell (-1, -1)), five shots. The uploader's "NOT IN
    CONFIG" list names rows stylua split over several lines; their ids are already in place: check by Grep, not
    by that list.
12. **What the Dock's round taught** (2026-11-18, LESSONS "Refining the Dock"): the same round as the Training
    Hall's. The Dock's stage is `DockStages` on cell (-1, 1), its model `PondStage`, which `_G.AreaShow` does not
    clear: a small server `_G.DockShow(level)` destroys it and builds again. That shot skips `PondStages.grow`, so
    the ground under the pier is flat lawn; grow the pond first when the ground is judged. With the Dock, all six
    landmarks have had their §3c round.
13. **Not colour alone (the owner, 2026-11-18, after the six rounds)**: "công việc chủ yếu của bạn là mới chỉ dừng ở
    mức độ thay đổi màu sắc chất liệu, còn chưa có chú ý gì khác đến các chi tiết nhỏ khác, các chi tiết đặt sai vị
    trí, cấu trúc sai tỷ lệ." A round's list (point 1) is written in this order and every line names a place on
    the sheet: proportion (how high the walls are to the roof, the tower to the hall, the door to the wall), then
    what stands in the wrong place (a window, a chimney, a lean-to, a lamp on the wrong side), then the small
    pieces the sheet has and the house has not, and colour LAST. A round that changed only colours is not done.
    To see it, set the house out as the sheet does: `tools/map/landmark_sides.luau` (header has the command; run
    `real_kit_preview.luau` first) builds each era's last level four times, turned front / left / back / right in
    the sheet's 2 x 2, fences and gates out, a grey wall behind, the light flat; one `screen_capture` an era from
    the camera it prints. Then one PIL sheet a building, each era's ChatGPT four-side sheet beside the game's
    (`docs/areas/village-v2/review/sides-<name>.jpg`), sent to the owner; he marks what to fix and his marks are
    the next round's list. Clean up as its header says (Lighting back, FOV 70).
14. **A remodel era by era (the owner, 2026-11-18, after scoring the refined Granary 40, not ChatGPT's 80-90)**:
    rebuild the era's body from its four-side sheet with every structural detail it draws (posts and beams as
    thick as drawn, the house's length to width, the silo's staves, hoops, straps and rivets, the thatch's edge),
    and his Meshy windows in place of the drawn ones (`Window_Log` for era 1; `ConfigMeshyKit`, one row a window).
    A window whose wood is off from the house gets a toned copy of his picture (`tools/map/tone_wood.py`), never a
    redraw. Before changing a piece he has already seen, read it on EVERY view of the sheet, zoomed: a view where
    another part hides it lies (LESSONS "Remodelling the Granary's era 1"). Small bright parts (rivets) are their
    own mesh. The Granary's era 1 is the worked example (`granary1`, `granary_silo1`, `LEAN_1`, `SILOS_1`).
15. **What the Granary's era 2 taught** (2026-11-18, LESSONS "Remodelling the Granary's era 2"): an era that leaves
    a shared builder gets its own (`granary2`), and the shared one keeps building the others. Where the four views
    disagree on a mass (the wing's gables), build what two agree on and the third's too when they fit together (a
    cross roof). A slope that would run through a wing is cut inside it (`tiled`'s `a_from`). `G.bar(m, p1, p2, w,
    t)`: `w` is the depth out of the plane the bar lies in, `t` its width in it. Walk the body in Play once: a wall
    the model closes may be open in the part shell (and the reverse); the uploader needs a Studio whose place is
    saved to Roblox (`list_roblox_studios` shows `persistedToCloud: true`), opened with the running exe's
    `-task EditPlace -placeId <id> -universeId <id>`, never an empty Studio. Judge a material in Play, not in the
    flat sides light: WoodPlanks greys a pale tan, Wood keeps it.
16. **What the Granary's era 3 taught** (2026-11-19, LESSONS "Remodelling the Granary's era 3"): a stone drum (silo,
    turret) reads as a tube from course grooves alone; it needs vertical joints too, staggered a course
    (`block_joints` in `landmark_bodies.py`). A ridge roll that stops where a gablet meets a hip stands out as a
    dark fin: run it on into the hip. `landmark_sides.luau` cuts what hangs more than 2.5 studs outside
    `footprint` (banners, flower boxes, lantern panes, the jib): judge those in Play, not as missing. A new mesh
    field (the silo's `Gold`) needs its `ConfigMeshyKit` row BEFORE the upload, or its id lands nowhere. A Luau
    list of mixed pairs (`{ {LEFT, 4.6} }`) is read by the type checker as Vector3s: use records (`{ n = , y = }`).
17. **What the Granary's era 4 taught** (2026-11-19, LESSONS "Remodelling the Granary's era 4"): the house GROWS
    with its level (2.14 times at level 40): a walk test's points are the grown ones, so read a wall part's place in
    the area's frame first, and teleport at y 6 to 8 (at y 2 the character lands under the paving). Pipes that bend
    are ONE mesh in the hall's own coordinates (`pipe3`: filleted corners, rings carried along the path), not part
    rods and elbows. When a remodel puts the owner's piece where an earlier level's fixture stands (the boiler's stack
    across his window), move the fixture a few studs, never drop it. A wing whose walls change material at the
    remodel (the glasshouse's conservatory, all glass) gets its own storey list, and any frame drawn from the hall's
    storey heights (`b.timber` from `lowerH`) is skipped there, or its height comes out below zero.
18. **What the Granary's era 5 taught** (2026-11-19, LESSONS "Remodelling the Granary's era 5"): before wiring, walk
    every level feature of the era against the new body (turrets, dormers, banners, lanterns, the boiler, the crest,
    the ridge crest): a new tower place, a deeper house or a column where a turret stood makes two features collide
    (two dormers merged into one, a turret over a window). Move each clear and say where in the docs; nothing is
    dropped. A feature on a new spot that faces the wrong way gets a direction (`turret(..., looks)`). Columns, an
    arcade and a balustrade are small local moulds in the era's builder (`pilaster`, `column`, `entablature`,
    `balustrade`, `pediment`), on the same face coordinates as `lbox`; an empty `rows` list needs every `L.rows[1]`
    guarded. Classical eras give big ladders of moulding in few triangles: era 5's body was 30000 triangles.
19. **What the Kitchen's era 1 taught** (2026-11-19, LESSONS "Remodelling the Kitchen's era 1"): when the sheet's
    plan is not the module's (a hall 27 deep where the parts were 17, the chimney further back), the plan becomes
    the era's (`Look.back`, `cx`, `cz`, read as locals at the top of `raise`), and the era's part house is skipped
    by one flag (`hamlet`) with a collision of its own: only what a player meets (corner and bay posts, half walls,
    walls to the plate, the floor, the chimney's foot as ghosts; lean-to posts as invisible boxes). Skip the old
    roof's ghosts too (a ghost truss of the old plan floats in the hall): `era <= 3 and not hamlet`, the last `else`
    an explicit `elseif era == 5`. What a stage places by the house at drawn numbers (the dining table) is grown
    with it (`Architecture.grown`), or it stands in the grown hall's wall. A piece seen through the open front takes
    a slot whose colour reads there (the hearth in the floor's cobble read dark green; in the chimney's fieldstone,
    warm). The footprint covers the body and a tree's crown behind it.
20. **What the Kitchen's era 3 taught** (2026-11-19, LESSONS "Remodelling the Kitchen's era 3"): a stone storey of
    `lbox` blocks (44 triangles each) blew the body to 69480 triangles; `pblock` (only the face's edges chamfered,
    20) and longer blocks brought it to 36546. Ghosts are SOLID visible parts: a ghost back wall across a door shows
    as pale stone over the body's planks, so split it round the doorway and shut the door with an invisible box. A
    ghost wall in the stone's colour is the blind recess before a window comes (no extra part). Place a piece where
    the sheet's views AGREE (the turret on the tower's outer front corner, as all three views draw it), not where one
    view alone puts it. In Play, `require` from the MCP gets a fresh module copy (PlayerData says "not ready"): set a
    level with a short Script in ServerScriptService that updates the farm and fires `AreaLevelChanged`; and a walk
    test's frame comes from two parts of known module place (the scale falls out of their distance).
21. **Tight joints, a rivet on each (the owner's standing rule, 2026-11-19)**: braces, beams, posts and rafters
    meet tight, nothing pokes past a joint or out of a roof, and a rivet sits on every joint ("tại những điểm giao
    nhau thường có 1 cái đinh tán ... tăng sự hoàn thiện"). Square `G.bar`/`lbox` ends crossing at an angle leave
    notches and overhangs: draw timbers in a face with `member(m, p, q, w, n0, n1, cuts)` (`cut_u` plumb, `cut_v`
    level, `cut_line` a rafter's underside), rafters mitred at the apex (`cut_u(0, s)`), posts cut to the rafters'
    undersides, braces cut into their corners; in module axes `mbar_cut`. Where tiles stop short of a joint, grow the
    timber up to them (`plate`). Then LOOK at close-ups of every joint in the sides preview (about 50 studs off,
    straight on) before calling a body done: a coincident pair of rivets shows as one bitten head.
22. **Beams and diagonals: the owner's standard from now on** (2026-11-19, after four notes on the Kitchen's era 3,
    approved together: "những lưu ý về xà ngang xà chéo nói chung là ổn rồi ... lần sau cứ theo như thế này mà xử lý").
    Check every gable and storey for these before the sides preview, on every building and era:
    - **At a corner** the horizontal beam runs on until it touches the corner post; the diagonal over it (a
      catslide's rafter, a brace) runs on until it meets that beam, seated on the beam's top and thinning out along
      it, a rivet where it still stands deep on the beam (`cat_rafter`: its end on the post, its foot cut level on
      the beam). No gap of plaster between beam, post and diagonal.
    - **Every corner of a timbered storey has its post**, the corner of a side room or wing too (the Kitchen's left
      room had none at its front-left corner). Cut its top to the rafter's underside, a rivet where it meets the beam.
    - **A beam meeting an arch runs on to the arch**, never stopping short on the plaster, its end cut ALONG the
      voussoirs' outer curve: a pointed end that follows the curve. The owner chose this over a square end laid over
      the arch's shoulder ("tôi thích cách giải quyết thế này hơn"). A bolt by that joint. Draw the end as one `plate`
      outline with the curve sampled (6 steps over the beam's depth).
    - **Roblox fans every n-gon face from its first vertex** (`G.prism`'s back face from its LAST): a concave outline
      (a curve-cut end) starts AND ends at far corners from which every edge is seen, or the face throws a spike past
      the outline. Order it `[far top] + curve + [far bottom]`.
    - **Where an arched window reads wrong** (inside a square timber frame: a gable panel between posts, a dormer),
      use the plain timber windows `Window_Square` and `Window_Round` (`tools/blender/window_framed.py`, see-through
      like the owner's; `framed(name, x, y, z, out, sx, sy)` in `Kitchen.luau` puts one on both faces of a wall). The
      owner, 2026-11-19: "ở những vị trí như thế này thì làm cửa sổ hình vuông hoặc tròn sẽ đẹp hơn".
    - **Every window is ours, built in Blender** (the owner, 2026-11-19: "thay cho toàn bộ những khung cửa sổ cũ tôi
      đưa cho bạn bằng khung bạn dựng đi"): his five Meshy windows are replaced by `Window_Lashed`, `_Painted`,
      `_Arch`, `_Riveted`, `_Palace` (`window_framed.py`, `ours_pieces.glb`): window, `_Frame` (surround) and `_Trim`
      painted the era's colours by `painted()` at his window's place and scale. A new window keeps the old opening or
      the walls must be cut again. **One ring of stones a window**: the window brings its own; a body never adds a
      ring round it ("1 khung cửa sổ thì chỉ có 1 khung vòm đá thôi"). Our pieces in Play are named `<piece>Part`.
      He approved them as the standard ("khung cửa sổ rất đẹp, cứ như vậy mà làm"): a new house's windows are ours
      from the start, each layer a real bevelled piece, colours from the era, checked close in Play.
    - **No roof across a gable's face**: a hip's or a pent's eave stops at a gable's verges (the Granary's era 3 ran
      across its gablet's window); behind the gable the slope starts a little up from the wall (`tiled`'s `a_from`),
      not at its face, or the first course's lip shows through the plaster as a line.
    - **What the audit of older bodies keeps finding** (the Granary's eras 1 and 2, 2026-11-19): an X panel's
      diagonals drawn as bars ending short of the bay's corners (a plaster notch in each: clip each diagonal to the
      bay with `cut_u`/`cut_v`, lap one under the other, a rivet near each end and on the crossing); studs and king
      posts as boxes ending square under a sloped verge (a wedge of plaster: `member` cut on the roof's underside);
      a king post standing on a window (give it a head rail between the window's posts); a module window wider than
      its bay lying over the posts (scale it to the bay); a diagonal ending in the plaster past another (run it on
      to a member or the roof). Where a gable has no rafters, the roof's underside is what the studs are cut on, and
      no rivet goes there.
    - **A gable over walls of arches or squares gets a round window** (the owner, 2026-11-19, era 2's cross gable and
      era 3's back: "cho cái cửa sổ hình tròn để nó đỡ nhàm", "bỏ 2 cái cửa sổ nhỏ bên trên và thay cái ở giữa bằng
      cửa sổ tròn"): one `Window_Round` sized to its bay (its ring is 3.0 at scale 1; leave about 0.5 each side), and a
      timbered storey's small side windows go when the middle one is the feature. Change its `openings.json` entry
      (window, place, scale) with it and rebuild the body, or the old hole's corners show round the ring.
    - **A pipe joins two things and its route makes sense** (the owner, 2026-11-19, the Granary's era-4 copper: "suy
      nghĩ nên kết nối thế nào cho đẹp và hợp lý chứ không phải cứ có ống đồng là được"): from a source (a silo's
      outlet) into one main pipe and into the house at one point, never roof to roof or out of nothing; level runs and
      plumb drops with square bends, no slant across the plan; a flange where it leaves and enters, a band on each tee,
      a clamp along a long run. A sheet's decorative arcs of pipe are redrawn this way, not copied. Find each pipe's
      purpose first: a kitchen's copper is its hoods' smoke (the duct turns under the roof, rises through it in a boot
      between ribs and purlins, runs level into the chimney between its bands) and its kettles' stills (risers into
      one main, one flange on the chimney); a pipe with no purpose is removed, its upgrade step given to one that has
      one. The houses' part-built `pipe()` helpers end in a gold ball: end them in a flange (`PipeFlange`), balls only
      at the bends and tees.
    - **A steel fan's spokes reach the rim** (the Kitchen's era 4): bars a few studs behind the end rib float there
      however tight they look head on; make them deep enough to meet the rib from behind and run on under it, a rivet
      on the rib over each, the ring flush with their faces and riveted at each crossing. On a ribbed vault the purlins
      get a rivet over every rib and at both end ribs.
    - **Two traps the era-3 audit hit**: a rivet on a member that stands proud of the plaster (a sill 0.1 out) is put
      at that member's face, not the plaster's, or it is buried; a Python lambda helper `lambda u, v, s=s, n=k` called
      `f(u, v, x)` binds `x` to `s`, not `n` (rivets flew off the clock tower): put the defaulted parameter you pass
      positionally first, and trace stray studs by wrapping `G.stud` and printing the high ones.
23. **A remodel comes before windows, pipes and joints, and it is MEASURED** (the owner, 2026-11-19: "Nếu toà nhà
    chưa được chỉnh sửa lại theo đúng hình tham chiếu thì đừng có kiểm tra cửa sổ hay gì cả, xây lại cho đúng đi
    đã"; "sao trước đó đo kỹ lắm mà, còn chia ô các thứ để đo cho chính xác"; LESSONS "Remodelling the Garden's era
    1"). Each quarter of the sheet is cropped and lined every 10 px (`tools/map/sheet_grid.py`, labels in the sheet's
    own pixels); every number goes into a table in `docs/areas/village-v2/<house>-remodel.md` (drawn / before / new);
    then the quarter is laid half over the Blender elevation at the same studs, ground and middle
    (`tools/map/sheet_compare.py`) and the builder fitted until the outlines meet. A tiered thatch is tiers fitted
    one by one with an exponent (`straw_tier`), each fringe standing proud of the next; a sheet of fat rolls of straw
    (the Breeding House) takes `bulge` 2 to 2.2, which swells each tier's face and fringe out of its line (at 1 the
    tiers read as thin slabs beside the drawing). Every ghost of the part shell
    is a SEEN part: keep each inside the new body (no king post or collar ghost under straw, gable ghosts at a low
    rise, a back wall ghost as thin as its door) and walk in to look back at each wall. `window_cut.py` never cuts an
    open truss (its king post stands before the gable's window comes). An add-on's roof (a lean-to) is read against
    every wall window on the side overlay.
24. **Where a rivet goes, and one post a corner** (the owner, 2026-11-19, the Garden's era 1, after three tries:
    "đinh gắn ở vị trí giao nhau ở giữa chứ không phải ở chỗ 2 thanh chạm vào nhau", then "ok, đúng thế"; LESSONS
    "The Garden's era 1: rivets and corners"). Items 21 and 22 say a rivet on every joint; this is WHERE:
    - Each joint has a timber that runs on (post, beam, rail, tie) and one that stops on it. The rivet sits on the
      running timber's middle line, straight across from where the stopping timber's middle line meets it. Timbers
      crossing square: where the middle lines cross. NOT on the seam where the two touch, NOT on the diagonal's
      middle line run on to the running timber (a shallow brace's lands far off).
    - One rivet a spot: two joints at one place (a knee brace's head and a rafter's foot on the tie; a rail and a
      brace's foot on a corner post) share one. Dark iron, the era's `Iron` slot, as on the Granary; never gold on
      timber. **On a steel frame (era 4's glasshouses) the rivets are GOLD** (the owner, 2026-11-23: "với khung sắt thép
      kiểu này ta có thể chọn đinh tán màu vàng hoặc màu đồng"; gold chosen for all, the sheets draw gold): the same
      rivet slot (`Iron`, the Granary's `Band`) painted the era's `gold` in `M.Metal`. The same note again: "nên nhớ ghi
      chú về kích thước khác nhau của các thanh dầm và việc chúng phải giao với nhau, đồng thời chú ý về vị trí đinh tán
      ở những chỗ giao nhau": steel is ranked as timber is (25: eave and head beams, arch rings and end ribs the main;
      posts set back; vault ribs the middle; purlins and glazing bars thinner; braces thinnest), every member lands on
      the one it meets (22), and each rivet sits at the crossing's middle by this item, now that gold shows it.
      **A glass end's grid is ONE lattice in its frame** (the owner, 2026-11-23, on the Kitchen's vault end: "những
      thanh này nó đâu có giao nhau?"; the mullions stopped 0.3 under the curve, the rails 0.2 short of it, the end rib
      sat 0.35 BEHIND the bars' faces, so every bar ended in the air): every mullion stands on a sill or beam and runs
      up INTO the end rib's or ring's band (its top measured at the mullion's INNER edge, + 0.15), every rail runs from
      band to band (its end at the curve at its LOWER edge, + 0.15 to 0.3, inside the band's outer line), and the frame
      is the proudest: ring or end rib > rails > mullions, so the bars' ends hide behind it. Never `curve - 0.x` for a
      bar's end. A rivet on the running bar at each crossing in sight, none hidden behind an emblem or on no crossing.
    - **An emblem is measured on the sheet, against what is over it** (the owner, 2026-11-23, the Training Hall:
      "emblem ... có chỗ bị lệch, kích thước cũng to quá cỡ so với phần mái trên"): its width as a share of the front
      AND against the crown, gable or fanlight above (that one shows whole where the sheet shows it whole), its centre
      and foot on what the sheet hangs it from. Its layers (steel ring, glow, shield) lie ON one another at one depth,
      near the face: a shield floating 0.2 in front of a glow disc showed the disc's face as a wide green band from
      aside; a glow 0.1 of the shield wide read as a thick neon ring (0.05 is a line). Look at it straight AND from a
      3/4 view in Play.
    - **Copper pipes join like a plumber's run** (the owner, 2026-11-23: "vị trí kích thước các ống đồng liên kết giữa
      các kiến trúc của toàn bộ hệ thống mỗi căn nhà cần phải sắp xếp hợp lý và khoa học. ví dụ các ống đồng phải kết
      nối trực tiếp vào đỉnh hoặc thân của silo thay vì chỉ chạm vào đỉnh nhọn của silo. các vị trí kết nối khác với
      nhà hoặc mái nhà hoặc các công trình phụ trợ khác cũng vậy"). Each pipe runs from one real port to another: a
      flange on a silo's or tank's body or flat crown, a boiler's or chimney's body, a dome's base ring, a wall or a roof
      through a collar. Never to a pointed finial, a cap's tip, the edge of a curve or a pane. It ends INTO the body with
      a collar ring, never touching or floating; runs straight with square elbows, on brackets or saddles along a roof;
      the main run thickest, a branch thinner, one size through a run's elbows; and has a reason (tank to dome, boiler
      to hall, flue up the chimney), no decorative arcs. Each pipe's two ends and run are written in the remodel file.
    - ONE post at each wall corner, both walls' timbers running into it (plate, ties, rails, braces), its faces flush
      with theirs; one stone pad under it. Never a post per wall.
    - Nothing hangs over a rivet: a lantern or a sign goes between a post's rivets.
    - Before building, list each face's rivets as (u, v) with the joint each serves; check doubles and covers; then
      build once. The Granary's era 1 is the model to look at first.
    - **Few, and the Granary's kind** (the owner, 2026-11-19, the Garden's era 1: "nhà vườn đang gắn quá nhiều đinh",
      "có chung kiểu đinh tán", then his marks: "những đinh ở vị trí này có thể bỏ đi"). A rivet on every joint was too
      many: the Garden's front had 18 on a face a third of the Granary's. He kept only the gable's six (the studs on the
      tie beam, the studs and struts on the rafters) and took out every one on the corner posts, the half wall's posts,
      the tie beam's ends and the sills. So: the gable's framing first, none on a lantern's post or a small post of a
      half wall, none on a sill. The head is the Granary's: `G.stud` (five sides), the `Iron` slot (60, 60, 66, Metal),
      and the same size in the game: r = the Granary's 0.14 to 0.17 times 2.2 / the house's `HouseScale` (the Garden's
      0.12). Compare the two houses in Play at the same 30 studs before showing it.
    - **The audit, before and after every build** (the owner: "dựng tool nếu có thể để những lần sau ta chỉ cần gọi
      chúng ra"): `& "C:\Roblox 3rd game\tools\blender\landmark_bodies.ps1" -Audit <models>` builds nothing and prints a
      `RIVETS` line a face of each model (a build prints them too): heads, radius in the game, slot, square studs of
      face a head, every head's (x or z, y), and the flags SIZE, NOT-IRON, DOUBLE, DENSE. The standard is the
      Granary's era 1, measured by it: 104 to 216 square studs of a body's face a head, heads 0.31 to 0.37 in the game,
      iron. A gable or truss piece's heads stand on its body's face: add them to the body's. A line with a flag is
      fixed before the upload; GranarySilo1's SIZE (its hoop bolts) is the one kept.
    - **The order of the round** (the owner, 2026-11-19: "làm một lượt các nhà khác ở cùng cấp 1 trước để chúng ta có
      một hệ thống nhất về kiểu dáng và quy cách", "sau khi xong era 1 ta chuyển tiếp sang era 2"): era by era across
      every house, not house by house. Era 1 of the Granary, Garden, Kitchen, Breeding House, Training Hall and Dock to
      one standard (corners, rivets, joints, windows), then era 2 of all six, and so on.
25. **Timbers by rank, never one thickness** (the owner, 2026-11-19, on the Breeding House's open truss: "những thanh
    xà ngang, dọc hay chéo đều có cùng một độ dày giống nhau là sai, xà ngang thường dày và to nhất, các thanh xà chéo
    thường nhỏ hơn, các thanh xà dọc cũng thế. nên cho chúng độ dày mỏng khác nhau để tạo độ sâu cho hình ảnh ... trông
    nó quá phẳng"; then "lưu nó vào bài học nhé để lần sau không mắc phải nữa"). Item 22's "flush" is about tight
    JOINTS (no gap, no end poking past), never about faces: every timber's face flush at one depth made the frame read
    as a flat painting. The ranks, `RANK_FACE` in `tools/blender/landmark_bodies.py`, as a share of the main
    timbers' face out of their wall:
    - **main** 1.0: tie beams, wall plates, sills, principal rafters. The proudest AND the widest (Breeding era 1: face
      0.32 out, tie 0.75 tall, rafters 0.8).
    - **rail** 0.8: mid rails, a door's head.
    - **post** 0.62: corner and jamb posts, studs, king posts (`B1F`); studs and king posts about 0.75 of the main's
      width (0.55 to 0.7 against 0.75 to 0.95); a corner post keeps the width a corner needs.
    - **brace** 0.32: braces, struts, knee braces; about 0.55 of the main's width (0.34 to 0.4).
    A free-standing truss or gable frame steps on both faces (each member centred on its plane, the main deepest:
    the Training Hall's 0.95 / 0.8 / 0.7 / 0.5 deep about n -0.125). A rivet sits on the face of the timber it is in
    (`nail(t, u, v, n)`: a tie's or a rafter's FM, a king post's B1F). Judge it from three quarters in Play, never
    straight on: from the front the steps hide; at an angle each timber shows its side and its shadow on the next.
    On a house already built (the Granary, Kitchen and Garden's era 1, 2026-11-19): when its corner posts already
    stand at what will be the post depth, set the main to that face / 0.62 and let the plates, ties and sills grow
    OUT past the posts (Granary main 0.48, Kitchen 0.56, Garden 0.32): no outline moves, no post needs a new joint,
    the rivets keep their (u, v) and only move onto their timber's new face. Era 1 of all six houses has them.
26. **One straw for every thatch of an era** (the owner, 2026-11-19: "kết cấu mái rạ cho tất cả các nhà era 1 không
    hoàn toàn giống nhau": the Granary and Kitchen had `thatch()` courses, the Garden thin tiers, the others fat
    tiers of three bulges). Every era-1 straw roof and lean-to is `straw_tier` / `straw_lean` in
    `landmark_bodies.py` with the shared `STRAW` (bulge 2.0, `tuft` 2.0 GAME studs, thick 0.6) and `STRAW_FACE`;
    a house differs only in what its sheet draws (tier count, heights, widths, gable cut). The tuft is in game studs:
    the module step is `tuft / HouseScale` (set per body by `audited`), or the same number gives a 2.6-stud tuft on
    the Garden and a 1.45 on the Kitchen. A steep roof needs p of at least 1.3, or its tiers read as one plane. Budget:
    about 12 triangles a tuft at a tier's foot; straw at most about 3,500 a house (the Granary's 3,346 is the biggest);
    widen `tuft` for all rather than thin one house. `thatch()` stays for the later eras that use it.
27. **One tile for every tiled roof of an era 2** (the same rule as 26, for the tiles): every era-2 roof, ridge roll
    and verge tile is `tile_roof` / `ridge_rolls` / `verge_tiles` in `landmark_bodies.py` with the shared `TILE`
    (w 3.2, course 3.0, lip 0.6, dome 0.55, ridge 0.75, verge 1.1 x 1.4, in GAME studs; the module step is
    `size / HouseScale`, set per body by `audited`). One mould (`tile_slope` with a 7-triangle open-bottom tile, 6-sided
    rolls): a house differs only in its run, pitch and cuts. The tile is the SHEET's size (about 2.9 x 3.0 game
    studs), never widened for the budget: widened to 5.6 x 5.0 the owner saw it at once (2026-11-20, "mỗi viên ngói
    vừa thô vừa to"). At the sheet's size the Granary's tiles are 7,600 triangles, the Kitchen's 3,500, the Garden's
    1,900. Tower caps and silo caps are not tiles. Era 2 also wears timbers by rank (25) and rivets by 24: one a spot,
    none on corner posts, tie-beam ends or sills. The Granary's era 3 holds to it too (2026-11-20: its roofs, rafters,
    timbers, rivets and the silo frames), and the other houses' era 3 follow it one at a time (the Kitchen's next, the
    same day: a slope whose valley cut bends is split on a course line, a straight cut each, or the slab's chord shows
    the floor through; rivets in their own dark `Iron` slot, never the stone's).
    Era 4's blue slate is the same road with its own mould (2026-11-23, the Granary): `SLATE` next to `TILE` (w 3.0,
    course 3.2, lip 0.35, dome 0.1 game studs, flat lapped slates) through `tile_roof(..., mould=SLATE)`, `verge_tiles`
    and `ridge_rolls` with `mould=SLATE`; every era-4 slate roof, porch and hood uses it (a house differs only in run,
    pitch and cuts, valleys cut as above), the module's era-4 `mats.roof` is `M.SmoothPlastic`, iron barge boards and
    ridges are not slates, and its rivets are in their own `Band` slot (gold on the steel frame since 2026-11-23, 24).
    The owner, 2026-11-19: "textture và cấu trúc của mái nhà cần phải đồng bộ". The same roof means three things:
    - **The material**: the module's era-2 `mats.roof` is `M.SmoothPlastic` (Granary, Kitchen; Garden, BreedingHouse,
      TrainingHall and Boathouse at their remodel). The tiles are modelled; ClayRoofTiles painted a second, smaller
      tile over them and made the Granary's roof darker than the Kitchen's. Colour C(198,70,58) on every house.
    - **The tile's shape**: round clay tiles, not plates: dome 1.1 over a lip of 1.2, and the crown kept (half its
      height) up to the tile's top end. At dome 0.4 with a flat top end they read as slate in Play.
    - **The valleys**: where one roof meets another (a cross roof over a hall's slope, two gables crossing over a
      wing), each slope's tiles stop at the line where the two planes meet: `cut` (the far side) or `cut0` (the near
      side) as a function of the slope's own coordinate, from the two roofs' plane equations (the Granary's hall,
      cross roof and wing roof in `granary2` are the worked example). No slope runs on under another. A tile the cut
      crosses within its course is shortened to where it still has its width (`tile_slope`, `light`), never dropped:
      dropping left a strip of bare slab along every valley. Look at a junction from above in Play, not only from the
      front: the jumble showed only from above.
28. **Every gable has its two rafters, flush under the roof, from the apex to the roof's end** (the owner,
    2026-11-19, the Kitchen's right and the Granary's wrong: "cái thanh xà gỗ chéo nằm bên dưới các mái chéo phải làm
    giống như của cái nhà bếp", "nó phải nằm sát vào bên dưới mái nhà", "kéo dài từ đỉnh nhọn tam giác cho tới hết
    phần mái"). A main timber each side, its top on the slab's underside, mitred at the apex with a rivet on the mitre,
    cut plumb where the roof ends (past the wall corner to the eave; where another roof meets the gable's end, as the
    Granary's porch, at the wall's corner); a cross gable's rafters stop where the other roof takes over and sit on
    the plate. Struts set lower with a strip of plaster between them and the roof are wrong. Everything under the
    rafters stops on their underside: studs, king post, tie beam, corner posts, an X panel's top, a plate; a rivet
    where each ends, on the rafter's middle line. `granary2`'s `rafters()` / `under_line()` / `meet()` are the worked
    example (the Kitchen's `gable()` and the Garden's in `garden_set` the same rule). A window in a gable fits under
    the rafters' underside, not the roof's: check the small side ones (the Granary's back moved in to 4.3, 0.62).
29. **Built as a building, not as the sheet** (the owner, 2026-11-22, the Garden's era 3: the sheet "có nhiều điểm
    vô lý"; LESSONS "The Garden's era 3: the owner's notes"). The ChatGPT sheet is a picture and can be wrong, so check
    it like an architect before and after building:
    - A masonry storey is masonry on all four sides: no timber rails or plates on stone, a stone cornice under its
      eaves, one stone (the backing the blocks' own, one dressing tone, one plinth tone).
    - Timber only where the frame is timber, each member landing on another: posts on a sill, studs from sill to
      lintel, plates as the frame's head under the eave line.
    - Each window inside its panel with a margin (between quoins and rings, between studs, under the eave line).
    - Block courses and quoins stop 0.2 under the roof's line (they poked through the tiles as white flecks).
    - Eave rows stop at a raised wall. A hip's tiles run in to a gablet's cheeks.
    - A back twin's dormers are the front's turned half way round, so their windows go at -x.
    - Nothing garlanded over an arch: he took out a code-drawn ivy band with white balls, as he did the rose arch.
    - (The Breeding House's era 3, 2026-11-23, found in its first Play round.) Every stone surface shows its blocks
      as geometry: a smooth stone field (turret, portal spandrels, a back panel) reads as plaster in the game's light.
      A timber frame stands on a real plinth (two block courses, proud, a weathered cap, the sill ON it), its height
      under the lowest window frame. A wide smooth panel is not a wall: a back door gets its own voussoir ring
      between two posts under a rail. A round turret's foot is battered with a string course, its windows on the
      batter's faces (`ours` at the face radius of that height). No code-drawn oven mouth or hood on a stone foot,
      and no finial where a chimney comes out of a cone.
    **Look at every slope in Play, not only on the elevations:** an open tile (`tile_solid`, no bottom) can come out
    of `recalc_face_normals` wound inward. Blender draws both sides; Roblox draws one, so the slope shows its bare
    slab ("phẳng lỳ"). `granary_pieces.build` now turns every open island of a `_Roof` object to face up
    (`tiles_up`, printed `tiles turned up: <object> <n>`). The scratchpad check over every exported roof found it on
    the Garden's era-3 hips (31 of 39) and on four others: GardenDormer2 (7 of 14), GranaryBody2 (7), GranaryBody3
    (3) and KitchenBody3 (4). All four were rebuilt and uploaded with identical triangle counts.
30. **Every fixture fitted and sized, not only placed** (the owner, 2026-11-23, on the Dock: "khi bạn gắn cửa sổ và
    các phụ kiện bạn chỉ chú ý vào việc gắn vào đúng vị trí nhưng lại thiếu bước cân nhắc và kiểm tra lại xem chúng
    có thật sự gắn khớp hay không và kích thước như vậy đã là hợp lý hay không"). A window, sill, emblem, net, rack,
    tank, lamp or roof edge is done only after three checks, each by number AND by one close shot from the side
    at an angle (a gap shows only from the side), at every era it appears:
    - **Fit: it touches what it hangs on, all along.** A flat frame on a round shaft is set into the curve so both
      back edges touch (`sag = r - sqrt(r^2 - half^2)`, the face `r - sag - 0.05` out); on block courses it sits on
      the blocks' faces (0.1 out of the core) with no hole cut round it: a hole bigger than the frame shows the core
      either side. Posts reach the ground (raycast their feet: gap 0); a bar's ends sit in its posts. Thatch laps
      onto a gable rafter (`straw_seat`: 0.3 plumb down from its top edge, short of the rivets on its middle line):
      a tier cut 0.55 off the rafter's outer edge left a strip of air along every era-1 gable. Timbers that end under
      straw end INSIDE it: the top tier's face stays out of the rafters' faces all the way up (the Dock's rafters
      stood out of a crown drawn in to e - 0.5).
    - **Size: measured against its host, not alone.** A window's whole height, sill to head (`b.window` with an
      arch: `h + w/2 + 0.675`, the head `w/2 + 0.25` over the glass, the sill `0.425` under it), fits inside its
      drum or panel with wall above and below and 0.15 clear of every ring or hoop; its middle is where that span
      centres, not the glass's middle. The lighthouse's 0.8 by 1.2 crossed the course over it: 0.6 by 0.55 now. A
      piece by a house is sized to the house: a fish rack at half its first size (it stood as tall as the walls), a
      net frame about a third of the wall's height.
    - **Place: nothing in front of an opening, a window or an emblem, and nothing standing before it.** The drying
      net stood across the Dock's open front: it went to the grass beside the house, abreast of the side wall's
      middle, where the crane's mast does not hide it. A goo tank jammed against a wall goes where it has room on
      all sides (3 clear of the tool store and the fence). Measure in the area's Layout frame
      (`Layout.plotAreaFacing(1, col, row) * CFrame.new(0, 2, 0)`), never a model's pivot (off by up to 7).
31. **The inside, designed per era and grown a part at a time** (the owner, 2026-11-24, the Kitchen: "thiết kế lại
    nội thất ... cho từng thời kỳ ... chú ý tới số lượng working station", then "mỗi cấp nhỏ hoặc vài cấp nhỏ sẽ nâng
    cấp một phần nội thất. và sẽ có một lần nâng cấp lớn ở những cấp chính chuyển era"). Done for the Kitchen
    (`docs/areas/village-v2/kitchen-ladder.md`, "The inside"); the same road for any building with workers:
    - **Stations = workers at that level** (`Config.Work.SlotLevels`): one station each, side by side where the open
      front shows them, the worker's marker 1.6 in front, an Attachment `WorkFaceN` on the station that `Spots` turns
      the worker to. Count them at every era's first level: the old ladder had 3 spots for 4 cooks.
    - **Zones by job**, front to back: the work line, the prep table, stores along one wall, water and dishes along
      the other, the big piece (oven) at the back, shelves on the back wall. Fill the hall's back half: it was empty.
    - **The schedule**: the era's first level is the big change (line, big pieces, everything at its new place);
      then one part a level (or two); before its level a piece shows the era before's version AT ITS NEW PLACE, so
      nothing jumps twice.
    - **Measure the hall at floor height, not at 1.5**: era bodies with a stone base slope a kerb in from the walls
      (the Kitchen's eras 2 and 5 reach 12.4 and 8.4 from the middle at the floor). `prop_overlaps.luau` at the 1st,
      5th, 9th and 10th level of every era, until each is clean; a collider block inside a Blender piece starts 0.5
      up (it hit the kerb). Area pieces moved by a stage keep their built place as an attribute (`BuiltAt`) and are
      stood again from it each level, their foot set on the floor (the map's firewood stood on the lawn, sunk 0.8).
    - **Work mats stay invisible markers** (the owner had them taken out, 2026-10-27).
    - **The yard and motion too** (the Granary, 2026-11-24, `granary-remodel.md` "The inside and the yard"): a store
      gets a yard shelter an era, and a few things that move (a hoist sack, a swinging sack, a slewing arm) through
      `StoreMove.client.luau` (tag + `Move`/`Swing`/`Period` attributes; client only, near the camera, 30 Hz). With
      streaming a tagged model's children can arrive after its tag: take them on `ChildAdded`, and find a child's
      resting place from the model's current pivot. Before putting a load on a kit machine, look at it close: the
      conveyor's mesh has its own box baked on the belt.
    - **Know the stage's frame**: `PantryStages` builds 2 in z behind the floor frame that `prop_overlaps.luau` reports
      in; read a position from the stage's own `at()` before writing a table of spots. Find how far a kerb reaches by
      stepping the piece inward 0.25 at a time with `GetPartsInPart` (era 2 bins needed 1.25).
    - **A cutaway shot in Play**: set the client's `LocalTransparencyModifier` on parts above 5.5 in the hall, then
      `screen_capture` with `camera_position` and `look_at_position` in world numbers (a Scriptable camera set from the
      client is not what the capture uses).

Left open for this step (STATUS, "Not verified"): side and back walls not walked against; face pieces in front
of the grow split at the Granary, Kitchen and Garden. (The Garden's flower box over its gable window: fixed at era 2,
2026-11-20, a smaller box on the tie, the window 0.6 under the head rail.) A part shell of a different roof shape than
its body (a side-gabled shell under a front-gabled body) shows its gable walls through the slopes as spikes: under a
body keep only the shell pieces that fit inside it (the Garden's `tiledRoof`). The same for a side room's collider block:
it is flat on top, so under a lean roof it stays under the roof's LOW end (the Breeding House's stove room, 5.2 to 4.3).

## 4. Least time, least tokens

- Look in Edit (step 6) as often as needed; enter Play once (step 7). A play session costs ten times a preview.
- Shoot the last level of each era and nothing between, plus ONE close-up of every ornament.
- `tools\types.ps1 src/server` BEFORE syncing to Studio; it catches what a sync would only show as a runtime error.
- ChatGPT twice a building at most: the reference pictures (step 3) and the final review (step 8). While it thinks,
  write the docs; poll with javascript loops of 35 s at most (the tool stops at 45 s); read the answer as text.
- Grep for a section of `Granary.luau` or `LESSONS.md`; never read those files whole.
- I build it myself with no subagent unless a piece is truly separate work (then one agent, Sonnet medium).
- The owner's numbers and notes go in as he says them, with no extra round first.

## 5. Self-review before anyone else sees it

- **Real size first (CLAUDE.md "Real size, checked every time", the owner's hard rule 2026-11-24).** Every piece's
  real height in metres is written beside its spot before it is placed (1 m = 2.86 studs, a player 1.75 m); after,
  `tools/map/prop_scale.luau` at the 1st and 9th level of every era, and the `scale-checker` agent with the shots,
  until `SCALE OK`. A Blender piece is drawn at its real size, or worn at the scale that makes it real (the Granary's
  yard shelters were drawn 7 wide and worn at 1x: a 2.5 m box beside an 18 m house; now `SHELTER = 2`).
- Every fixture fitted, sized and placed by item 30 of section 3a: touching its host all along, measured against
  it, nothing in front of an opening; a number and a side shot each, at every era it appears.
- Every sloped slab: both ends measured in the area frame, high at the wall and low at the posts.
- Every ornament once from close: nothing stands in front of it, it reads against what is behind it (a dark plate
  behind brass on glass).
- Structure shows on the player's side: a brace hidden under a roof does nothing.
- A big glowing volume is plain material with a thin Neon slice; big gold is Metal, Foil only for thin trims.
- A dark era has one warm wall colour; compare colours with the reference picture, not from memory.
- Nothing timber stands out of a roof slope; pipes run beside dormers, not through them.
- Count the mesh pieces a level (the preview prints it): a wrong count names the missing piece at once.
- Depth before decoration (the Kitchen's review): an arch with a real rise and proud, two-tone voussoirs; glass set
  0.9 behind its steel; a portal with a lining deeper than the wall; covers at least 0.3 thick with a valance or a
  roll. Cloth is SmoothPlastic, never Fabric. A plate behind an emblem is dark on glass, the era's cloth on marble.
- Shoot the flank the review camera hides once, and send it with the five: the reviewer asks for what stands there.
- Colour in the game's daylight (the Garden's review): lit Neon panes wash out to white, so window gold is deep
  (about 250, 200, 105); copper under Metal darkens to brown wood, so it starts bright (226, 132, 78); at the marble
  era every metal ornament is gold, copper beside marble reads rustic.
- Width before the play test (the Training Hall): measure the building against its yard as the sheet draws it; a
  hall half the yard wide read as a shed. Size by parameters (`hw`, `rise`) so a wider hall moves nothing else.
- Glass (the Training Hall): `Architecture.new`'s see-through at 0.4 vanishes in the game's daylight, 0.08 reads
  as coloured glass, in a colour darker than the sky; a glass front needs bars at least 0.25 thick to read as
  panes. Lit panes are a deep amber (238, 158, 60) so the window's bars still show.
- Masts, lamp standards and pipes never stand in front of a banner or an emblem; an ornament that does not suit a
  later era's material is swapped there (pipes on steel, hanging lanterns on marble), the ladder row written as built.
- A gate's roof never outweighs the house behind it (3 deep was enough); thatch gets a darker course half way up
  each slope or it reads as a lid; a vine canopy is a few light clumps with the rafters showing, not a hedge.
- The roof's big ornament (the Breeding House's egg): measure its width against its height on the sheet before
  modelling, it is drawn broader than one thinks; a wrong proportion is mended by a non-uniform scale, with no new
  upload. On a drum it sits sunk to its widest; on a low house it stands in a collar cone of the roof's own cover.
- A cone on a gabled roof is never wider than the hall is deep (its rim comes out through the gable), and the cone
  mesh is 1.19 times its nominal height: read a hidden tip's top from the preview.
- Nothing stands in front of the emblem (a flower box hid the heart); an emblem is wider than tall.
- Stand-in previews of the new Blender pieces settle size and place BEFORE the upload; then one upload.
- Pink and violet in the game's light: a warm light rose under Wood (a cool pink turns purple); lit spots a
  blue-violet Neon (violet glows magenta); marble a shade off white (242, 239, 232).
- The carry holds five pictures: say the hidden flank in one clause of the brief when a sixth does not fit.

## 5a. Size and roofs (the owner, 2026-11-17, after the Dock)

- **Size first, from above.** Before a module is written, stand the planned house beside the fishing pier (6 x
  24.7, the standard, never resized) and a 5-stud player in `tools/map/lineup_preview.luau` (all landmarks in one
  row, a `<Module> <level> <K> <splitZ> <pivotX> <pivotZ>` line each) and shoot it straight down (camera field of
  view 14 from 1800 up) and from the front. A house BODY, without silos, chimneys or towers, is at least 1.5 pier
  lengths wide (37) and one pier length deep (25); the lakeside house is the reference, the Granary is the central
  building and larger. The Dock was built 16 wide into its old cell and had to be redone: "tôi đã nói từ trước là
  phải tăng kích thước lên nhưng mà bạn vẫn cứ cố nhét nó vào không gian chật hẹp cũ".
- **The plot grows with the house**, never the house squeezed into the plot (`docs/VILLAGE_SCALE.md` §6 has the
  numbers and the K of every house).
- **One roof an era, the Granary's**, on every landmark: 1 thatch (232, 190, 84) Sand; 2 clay tiles (198, 70, 58);
  3 clay tiles (190, 62, 50); 4 roof shingles (62, 96, 160); 5 clay tiles (44, 84, 170). A dome or a vault that
  roofs a hall or a tower wears `L.roof` with no material of its own; glass is for windows, end fans and goo
  lanterns. A new roof colour must not equal another field's colour of that era (skins are keyed by colour).
- The lighthouse has ONE window.
- **How a house is K times bigger**: the module builds at its drawn size (`raise`), then `Architecture.grow` scales
  what stands at or behind the split (`Config.Village.HouseScale`). The fence is NOT scaled: it is built at its
  own size round the grown lot (`Architecture.grown` for its half width and back, `Architecture.keep` to leave it
  out of `grow`), `X.fence()` returns the box. A piece joining a grown part to an unscaled one (a pipe to the
  yard's machines) is laid at grown coordinates and kept the same way.
- **The yard fills the fence** (his notes on the level-50 top-down, 2026-11-17): ONE ground from fence to fence at
  every level, beside and behind the house too ("tại sao nửa đằng sau ... lại để màu xanh? hãy cho cả khu này thành
  màu đất": never lawn inside a landmark's fence); the working things spread with it (more beds by era, stations
  along the side fences with the middle open, tables on behind, machines inside the fence, not outside it). Look
  at each yard from straight above at level 1 and at level 50 before showing it.
- **The yard takes in the whole build** (his note of 2026-11-23: "khoảnh sân phải bao trọn cả khu nhà và silo"):
  the yard's ground and fence run round everything the house builds at every level, measured from the built parts
  that stand on the ground (lowest corner under 1.5) with 2 to spare, not from a footprint box written by hand (one
  missed a picnic bench). The Kitchen and the Granary have no fence or gate ("không cần cổng vào hoặc hàng rào"):
  their paving and kerb are laid last round what was built (`PantryStages.yardAround`). A fence never crosses the
  plot's wall (a square of `Config.Map.PlotSize`): a yard that needs more room moves the area in (`AreaPull`, then
  `tools/map/regrid_plot.luau` on MapWork), it is never cut short. How it went for the Garden and the Training Hall
  (2026-11-23): measure every part with no size cap (the Blender bodies are about 63 wide: a `< 60` filter hid the
  hall's foot); the plot wall's pillars and planters stand about 3 inside the wall, so a corner keeps 2.5 from the wall;
  one side of a fence may stand nearer than the other (`Garden` FXL) when a neighbour's yard or a planter is close.
  Planting, the sign and the flag along the OUTSIDE of the front fence stay: they are the fence's street face. Judge
  from straight above with a narrow lens (`FieldOfView` 8, camera 1600 up): at 70 a tall roof or tower looks out of
  its fence when it is not. Do not preview a new `AreaPull` in a running Play by moving the saved parts: kerbs that
  keep their home on first build (`TrainingStages` FloorEdge) record it wrong; regrid MapWork and play there.
- **A big yard is not filled** (his notes on the garden, 2026-11-17: "đúng với chức năng chứ không phải cứ đặt cho
  đầy khu đất. nếu không có hoặc chưa có hãy đề xuất chứ không bắt buộc phải cố đặt chúng vào"): the working
  things stay modest (about four beds, not six) and each free wing gets ONE place with a job (a work yard, a
  seat), against the fence, facing what it serves, at the village's own sizes; open ground is left open. Measure
  every kit model on the viewer stand first, and look at it beside the house of EVERY era: a piece that fits two
  eras and clashes with the others stands only where it fits (the timber shed: eras 2-3), and what is missing is
  written as a proposal with its place and size in the ladder file and told to the owner in one list.
- **Yard props are measured, never judged by eye** (his note of 2026-11-23, "kiểm tra để chúng không bị chèn hoặc đè
  lên nhau"): `tools/map/prop_overlaps.luau` in a running Play applies each level through the real upgrade event and
  prints `OVERLAPS 0` or each prop that crosses another prop or the house, fence and paths (box first, then part
  against part by the engine's geometry, so a leaning rod or a hanging load is not a false hit). Run it at levels 10 11
  13 15 20 21 23 30 31 33 40 41 43 50 after any change to a house or its props. A loose group of parts gets a `Prop`
  attribute so it counts as one prop. What touches by design is named, never silenced in bulk: `FITS` (a house piece
  that stands in a prop: the Garden's arch feet in the beds), `PAIR_OK` (two props one on the other), `LOW_GROUND`.
- **A prop against a wall is placed from the wall of THAT era**: the Blender bodies differ in size by era, so props
  take a per-era wall inset (`KitchenStages` `WALL_L`/`WALL_R`) read off a top-down footprint map of the built
  parts, not one number for all eras. A crude code-built prop is rebuilt as a Blender piece worn through
  `YardKit.prop` (the stand-in keeps showing until the mesh is uploaded to the "Slime" place).

## 6. Do not

- No model, however small, before its reference picture. No whole building from Meshy or Tripo.
- No bigger footprint, taller tower or extra volume to chase a review score; size comes from the owner's rule in
  section 5a, and the plot grows with it.
- No second ChatGPT round on a finished building, and no fix built from its answer without checking the code:
  nine of its 25 last points asked for what the Granary already had.
- No upload worked round: the test place refuses mesh uploads ("asset:read"); they go through the owner's cloud
  place, which he opens (step 11).
- No Meshy straw laid over a slab roof (the owner, 2026-11-17: "xấu lắm", it shows in patches): slab roofs keep the
  part-built thatch with rolls; a whole Meshy cap on a round tower or silo is fine.
- No ornament across a building's best face, and no big cartoon piece in front of a finished entrance (the owner
  took the Meshy rose arch out of the Garden, 2026-11-17: "trông nó không hợp với khu vườn này"; it also hid the
  arch stones and pilasters the reviewer then asked for). A sheet piece is worn only where it suits the building's
  own style; ornaments stand beside a door, never over it. The same for a garland drawn in code: the Garden's era-3
  ivy band and white balls over its arch went too (2026-11-22, "có thể bỏ đi"); an arch stays clear stone.
- No review point taken against a standing rule of his (a new floor an era against the stud look): drop it and
  name it in the report.
- No text, numbers or signs on a building unasked; no baked highlights; nothing copied from another game.
- No new building (a cottage, a tower, a shed) on a structure of its own: it imports this skill's builders
  (`landmark_bodies.py`) like the six houses (the owner, 2026-11-24, on the first cottages). And no model goes into the
  game before the owner has seen its previews and said yes (2026-11-24, on the fruit trees).

## 7. Ledger

| Building | Module | Reference | Ladder | State |
|----------|--------|-----------|--------|-------|
| Pantry -> Granary | `Granary.luau` | `granary-ref-era*.jpg` | in the module's `build` (25 features + 4 store props an era; not yet walked against section 2's step test) | locked 2026-11-16; every piece uploaded and worn 2026-11-17 |
| Kitchen (cookhouse to grand restaurant) | `Kitchen.luau` | `kitchen-ref-sheet.jpg`, `kitchen-ref-era*.jpg` | `kitchen-ladder.md` (walked on paper; seen at each era's last level, not pair by pair) | locked 2026-11-17 (ChatGPT: likeness 78-88, finish 74-83, before the last edit); every piece uploaded and worn 2026-11-17 |
| Garden (potting shed to royal palm house, with its windmill) | `Garden.luau` | `garden-ref-sheet.jpg`, `garden-ref-era*.jpg` | `garden-ladder.md` (walked on paper; seen at each era's last level, not pair by pair) | locked 2026-11-17 (ChatGPT: 78-84 an era, 81 overall, before the last edit; the last edit seen in the Edit preview only); B10 and B11 uploaded and worn; the rose arch taken out at the owner's word, step 19 is two bush pots (seen in Play at 30 and 50) |
| Breeding pen -> Breeding House (nest hall to royal hatchery, the spotted egg on its roof) | `BreedingHouse.luau` | `breeding-ref-sheet.jpg`, `breeding-ref-era*.jpg` | `breeding-ladder.md` (walked on paper; seen at each era's last level, not pair by pair) | locked 2026-11-17 (ChatGPT: likeness 83-87, finish 77-85 an era, before the last edit; the last edit seen in the Edit preview only); B12 and B13 uploaded and worn |
| Training ground -> Training Hall (drill shed to marble arena, the banner tower at its right end) | `TrainingHall.luau` | `training-ref-sheet.jpg`, `training-ref-era*.jpg` | `training-ladder.md` (walked on paper; seen at each era's last level, not pair by pair) | locked 2026-11-17 (ChatGPT: likeness 73-86, finish 72-80 an era, before the last edit; the last edit seen in Play at all five eras, the capital's flank in the Edit preview only); B14 uploaded and worn |
| Fishing pond -> Dock (fishing shack to marble boathouse, the lighthouse at its left end; the pond stays big: the owner's note) | `Boathouse.luau` | `dock-ref-sheet.jpg`, `dock-ref-era*.jpg` | `dock-ladder.md` (walked on paper) | locked 2026-11-17 at K 2.45 on the 390 plot: pond 3 times its water, the pier restyled per era at its size (seen in the MapWork play test at 50; the bait stall and tubs do not change with the era) |
| Village site plan: roads, pasture, orchard, field | `VillageFarm.luau`, `ConfigVillagePlan` | the owner's site plan | levels 6-10 of era 1, then every era | built 2026-11-24 (SCALE OK) |
| Keepers' cottages (three round the campfire) | `VillageFarm.luau`, `tools/blender/hamlet_cottage.py` | `cottage-ref-sheet.jpg` | levels 1, 3, 5 of era 1 | built 2026-11-24 with the landmarks' builders (SCALE OK) |
| Water tower (the village's landmark) | `VillageFarm.luau`, `tools/blender/village_watertower.py` | `watertower-ref-sheet.jpg` | level 2 on, one look an era | built 2026-11-24, 13 m (SCALE OK) |
