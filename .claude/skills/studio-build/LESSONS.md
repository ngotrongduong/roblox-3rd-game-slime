# Lessons from building in Studio

Read this before every build job; add to it at the end of every job (the owner's rule, 2026-10-21: "after building,
compare with the reference, list what is not met, fix, check again, a few rounds; then draw the lessons and keep them
for the next builds"). One lesson a line: what happened, what to do instead. Newest at the bottom of its section.

The lessons dated before 2026-10-27 were learnt in the owner's previous game, Egg Heist (its "realm" map: a valley,
lakes, a waterfall, a portal, caves), copied from `C:\roblox 2nd game\.claude\skills\studio-build\LESSONS.md`. The
scripts they name (`tools/realm/...`) live in that project: read them there, never edit them. The section on caves
was left there (this game has none); read it there if a cave is ever wanted.

## Generating models (generate_mesh)

- 2026-10-21. A label at the front of the prompt ("kit tree_oak_big: ...") and a long style tail after it gave odd
  shapes (a dead tree like coral, vines as flat tiles). Prompt only `stylized low poly cartoon <thing>, <what it looks
  like>, flat matte colours, game asset`.
- 2026-10-21. More than 3 jobs at a time: "Too Many Requests" and failures. 3 at a time.
- 2026-10-21. "Model generation should only be called from the server" = Studio was in Play mode (the owner testing).
  Check `get_studio_state`, wait, retry.
- 2026-10-21. Very small boxes (a bush of 6 studs) gave poor, tiny models: generate in a box whose longest side is about
  20, then scale to the real size.
- 2026-10-21. Say "trunk clearly visible" for trees; name the parts that must show.
- 2026-10-21. Vines were the weakest (a wall patch of ivy became a box, a garland a flat ring): describe a vine as a
  standalone object hanging from or lying on something ("thin green vines hanging straight down from a short brown
  branch", "a low flat mat of ivy leaves lying on the ground").
- 2026-10-21. Generated models come out paler than the reference: bring the whole scene up with a ColorCorrection
  (saturation) rather than regenerating for colour.
- 2026-10-21. Trees in the reference have trunks that BRANCH and hold separate clusters of leaves: "a branching brown
  trunk holding several round clusters of ..." gives that look; "a crown of ..." gives one blob.
- 2026-10-21. Scale a model to the spec by its LONGEST side, not its height: a flat ivy patch scaled by height grew
  enormous.
- 2026-10-21. A garland and a hanging liana (thin curves in the air) never came out as one mesh; the generator does
  well with things that sit on something (vines over a rock, a log wrapped in vines). Ask for those.
- 2026-10-21. The kit took 4 rounds; after round 3 only colour was left, and colour stubbornly stays (an "autumn yellow"
  bush comes out orange every time): stop there and correct colour in the scene.
- 2026-10-21. Shoot each category on its own floor, far apart, close enough that a model fills a fair part of the
  picture (a row of small flowers from 50 studs, trees in two halves): from far away every model looks fine.
- 2026-10-21. Count the REAL triangles (EditableMesh): most models sit at their ceiling, but some broke it (a hedge box
  4,728, a fallen log with vines 2,485). Never place those in a budgeted scene.
- 2026-10-27. Goo Lineage's first building (the level-1 breeding house): a generate_mesh prompt that lists what the
  ChatGPT picture shows, part by part (roof shape and shingles, ornament on top, wall frame, door, window, stone base,
  steps), gave a model close to the picture at the first try; two prompts in parallel, keep the better. The model's
  door faced its own -Z, so a plot area's frame (whose -Z faces the gate) places it right with PivotTo(areaFrame).
- 2026-10-27. generate_procedural_model with the reference image attached gave only a red error box in Edit mode:
  do not count on it for buildings.
- 2026-10-27. Every generation failed with "should only be called from the server" while the owner had pressed Play:
  check get_studio_state before starting jobs.
- 2026-10-27. A bare model on flat grass reads far weaker than the painting, which is a little diorama (bushes, pots,
  stepping stones, flowers around it): budget the dressing kit with every building, not after.
- 2026-10-27. Flat terrain filled up to y = 0 shows its surface at y = 2 (4-stud voxels, centres on multiples of 4):
  everything placed from y = 0 was buried 2 studs and looked "missing". Place from `Config.Map.GroundY` (2), and
  measure with a raycast against the terrain when in doubt.
- 2026-10-27. Terrain Grass grows decoration blades about 1.5 studs tall that hide low props (bed planks, fence
  rails, stepping stones): put bare earth (Sandstone here) under low built things, or raise them.
- 2026-10-27. Creator Store models: `InsertService:LoadAsset` from execute_luau fails ("not authorized") for other
  creators' assets; the MCP `insert_asset` tool works (it sandboxes their scripts; delete every LuaSourceContainer
  anyway). The Egg Heist kit (our own asset ids) loads with LoadAsset.
- 2026-10-27. The Egg Heist kit (very low poly, made to be scattered far away) reads badly up close (cattails as red
  shards, daisies as white slivers). For plots seen close, the free "Nature stylized Pack" (109637424937405, no
  scripts; library in ServerStorage.NatureKit of the work place) fits the owner's soft clay-like style: Bush,
  FloweringBush, BerryBush, Fern, GrassTuft, FlowerPatch, Sunflower, WaterLily, rocks, Stump, Log, OakTree,
  SteppingStones. Very small pieces (FlowerPatch, GrassTuft) break up when the camera is within a few studs.
- 2026-10-27. The storybook lighting preset (tools/map/lighting_storybook.luau) was the biggest single lift: real
  side shadows, lilac shade, no plastic shine.
- 2026-10-27. Cartoon pond = flat opaque water parts in 3 tones (shallow rim, mid, deep) over the terrain water
  (tools/map/pond_water_l1.luau). Terrain water waves rise ~0.8 studs above its raycast level: the paint must sit
  0.9 above it or the glints poke through.
- 2026-10-27. Grass MaterialVariant from generate_material ("cartoon hand-drawn grass ... grayscale") rendered as
  busy, dark brush strokes; the same variant with its maps cleared rendered neon green whatever the terrain colour.
  Dropped: no override, Grass colour 112,182,66.
- 2026-10-27. Blob shadow discs must be DARKER than the lit grass around them (70,128,46 under 112,182,66) and only
  under bushes, rocks, trees; under small flowers and tufts they read as pads.
- 2026-10-27. A Highlight outline on a group of plain parts (the dock) barely shows from the plot camera; it pays off
  only on meshes with clear silhouettes.
- 2026-10-27. THE OWNER CHOSE THE CLASSIC STUD LOOK ("players seem to prefer Roblox's stud texture"). Recipe that
  works (tools/map/stud_floor.luau): floors of Plastic tiles with TopSurface = Studs (the legacy surface still
  renders); an image Texture with a stud DECAL id renders nothing (decal id is not an image id). Terrain cannot carry
  studs: flatten it under the plot by whole voxels (air from -2 up, ground below) or its grass blades and bumpy
  surface come through. A pond becomes a sunken pool: 2x2 tiles stepping round the water, sand-coloured near it.
- 2026-10-27. GetBoundingBox of a model follows its pivot's rotation: for cylinders lying on their side its "height"
  is their width. Use absolute heights for flat water parts.
- 2026-10-21. `maxTriangles` 64 still gives good faceted trees (a tiny pine, a tiny round tree); the round one shrunk to
  a third and sunk is a good round bush. Cheap trees are what make dense woods fit a budget; a 5-pine cluster in one
  mesh (600) is no cheaper per tree.
- 2026-10-21. Snowy peaks came out right at the first try ("tall snowy mountain peak, steep faceted grey purple rock
  sides and a big white snow cap on the top, wide base"). A generated waterfall (a box with a blue strip) and a "flat
  topped plateau" (a small puck) did not: build waterfalls from beams on a carved terrain cliff, plateaus in terrain.
- 2026-10-21. A kit key can lie (a "round green" bush was the pale three-ball one): choose a model by its picture, not
  its name.

## Colour and tint

- 2026-10-21. A generated MeshPart carries its colour in its own SurfaceAppearance: tint THAT (`sa.Color`); adding a
  second SurfaceAppearance with `ColorMap = TextureID` turns it white. One tint per variant keeps every copy drawing
  together; a tint can only darken or shift a colour.
- 2026-10-21. On some generated textures a tint does NOT take (amber stayed blue): to recolour, PAINT (remove the
  SurfaceAppearance, TextureID "", SmoothPlastic + Color: still shaded by the lights, unlike Neon, which turns a mesh
  into a flat cut-out). Paint generated stones flat when their colour is wrong.

## Placing and showing

- 2026-10-21. A Model with a PrimaryPart pivots by `PrimaryPart.PivotOffset`; setting `WorldPivot` did nothing and every
  model stood half sunk into the floor: the trees looked like bushes and were wrongly judged as bad models. Set the
  pivot through `PivotOffset`, and PROBE positions before judging a model by its picture.
- 2026-10-21. Judge a model from a close camera at its own height, not from a wide shot where it is a few pixels.
- 2026-10-21. Lay a landmark on the PROBED ground (a raycast), never at the level of the plan: the paths' flattening
  lifted a clearing 2 studs and buried a landmark's slabs for two rounds.
- 2026-10-21. A mesh can be turned inside its kit model: size it non-uniformly on the MeshPart in its own axes, not
  through the model.
- 2026-10-21. Place bare MeshParts (a tree = MeshPart + its tint + an invisible trunk), not Model copies: about half the
  instances. Trunks (collision) only where players can reach.
- 2026-10-21. Keep a landmark's sightline free by rule: a corridor without trees from the spawn to the landmark (a single
  round tree hid it at eye level).
- 2026-10-21. Random caps thin everything alike: what makes the composition is kept outside the cap, and the budget is
  spent where the reference's eye goes.

## Terrain and the look of a map

- 2026-10-21. Noise of small amplitude on a 1600-stud map reads as flat: the main swell needs 25+ studs over 500 studs.
- 2026-10-21. LeafyGrass in noise blobs on open ground looks like camouflage stains: only under forests.
- 2026-10-21. Default Atmosphere is a thick haze: density about 0.2 for a bright day.
- 2026-10-21. Terrain grass blades (Decoration) are not scriptable: turn them off in the Properties panel; they are
  heavy on phones.
- 2026-10-21. The reference had what the first draft lacked (a waterfall, dirt paths, rocky outcrops, denser woods at
  the edges, a stone circle). Ask for the reference BEFORE the first draft.
- 2026-10-21. A MaterialVariant with NO texture at all, put over a terrain material with
  `MaterialService:SetBaseMaterialOverride`, draws it as flat colour: clean-edged tan paths (the textured Ground blurred
  4 studs wide and read greyish pink from afar) and the flat vivid grass of an illustration. Keep Rock textured: a flat
  cliff loses its read. A `generate_material` dirt came out orange with pebbles: the flat one was better.
- 2026-10-21. Distant peaks are kit meshes, not terrain (terrain peaks read as lumpy camouflage), in layers beyond the
  playable edge; invisible walls close the world. A first layer too close stood as a wall and hid the edge woods.
- 2026-10-21. Check the camera by the relative size of two landmarks in the reference and the shot: moving the camera
  (not the world) fixed the perspective.
- 2026-10-21. Atmosphere Density 0.28, Offset 0.38, Haze 0.85 lays far peaks back in layers; 0.32 / 1.3 washed the
  whole valley grey. Flat colours need less ColorCorrection saturation (0.2).
- 2026-10-21 (falls). A waterfall is CARVED, not placed: a straight line along which the terrain is drawn by hand (a
  channel as wide as the fall, a vertical wall across the axis, a basin, a lip, a plunge pool), with rock cheeks standing
  out past each wall. Sheets placed against a slanting generated cliff always stand apart from it (the owner saw it from
  above at once).
- 2026-10-21 (falls). Read the water levels for the sheets off the carved terrain (a raycast that hits Water), never from
  the plan; a vertical terrain wall between two 4-stud columns is drawn about 2 studs past the grid line.
- 2026-10-21 (falls). Falling water from beams only (a deep-blue plain beam behind, scrolling streak beams in front, a
  short lip beam): a beam has no top, so nothing reads as a box from above. Shoot every hero piece from above too.
- 2026-10-21. The whole 1920-stud map: the height field computed first into an array (480 x 480), paths and streams
  stamped into it as distance fields from Catmull-Rom samples, then WriteVoxels in 144 chunks: about 5 s.
- 2026-10-26 (ways up). The owner: "high places nobody can walk to need paths or stairs". A ramp per raised shape along
  its own rim, wide enough for everyone, starting only on open ground or on a shape already climbed. Smooth terrain draws
  its surface ~2 studs over the level its voxels are filled to: start a ramp 2 under the drawn ground, or every junction
  is a step. Proof is a WALK (a play test with `Humanoid:MoveTo` along the saved centre lines), not a picture.
- 2026-10-26. Studio MINIMISED gives white `screen_capture`s: bring its window up first. When the owner is using the
  screen (a game, Alt+Tab), do not take it: saves and shots wait.

- 2026-11-02 (the valley's middle, `tools/map/build_wild_slices.luau`). Painted ground that matches a picture: a MaterialVariant
  with NO map draws lime whatever the terrain colour (seen again), but one whose `ColorMap` is a soft mottled near-white tile
  (256 px, made by a script, `upload_image`, `StudsPerTile` 90) takes `SetMaterialColor` exactly and reads as paint. The
  biggest single lift of the job; a variant can only be built into the place, so it travels with the owner's save.
- 2026-11-02. Not every terrain material is flat at the same voxels. Brick (and Cobblestone) drew their surface 2 studs LOWER
  (0 for 2: only the ground check caught it, as a list of "0.00 Brick"); Slate, Ice and Sandstone have bumps that stand over a
  thin part, cutting a path into dashes; a variant does not remove them. Flat ones here: LeafyGrass, Mud, Ground, Concrete,
  Glacier, Asphalt, Snow, Salt, Pavement, Limestone. Probe a new material with a raycast before using it.
- 2026-11-02. Terrain Grass stands over thin parts too. A 6-stud path cannot be terrain at 4-stud voxels (it blurs or vanishes):
  use flat non-colliding, non-query slabs 0.2 over a material without blades; where it must cross grass or sand, sand under it
  and 0.6 over the ground. Round clearings as terrain come out as blurred diamonds: a thin cylinder part reads clean.
- 2026-11-02. `ReadVoxels` results hold a `.Size` key: loop with `Size.X/Y/Z` or `ipairs`, never `for k, v in mats`.
- 2026-11-02. Terrain takes a few seconds to mesh after a big write and the first shot shows old stripes: shoot twice before
  judging. Kit stands (`viewer.luau`, y 300) show as a bar in the sky from low cameras: destroy `KitViewer` when done.
- 2026-11-02. Keeping march lines free: a tree's crown may reach over a line (it does not collide and clears a slime's head),
  so test a trunk share of the spread against lines, the whole spread against homes and paths; with the full spread on lines
  almost no tree found room. Write the check as its own script from the same numbers; it caught what pictures did not.
- 2026-11-02 (the valley's middle, second try, after the owner rejected flat colour, cream slabs, discs and simple trees). This overturns
  the first try's lessons above on painted ground and slab paths for anything outdoors: real terrain textures blended by noise, and
  dirt paths painted in the terrain, are what the owner calls natural.
- 2026-11-02. A shot from a camera that moves only for the shot shows terrain's coarse far level, where 4-stud trails fall into dashes,
  and I lost three rounds "fixing" dashes that were not in the voxels (an ASCII dump of the top voxels showed them whole). Set the
  camera, wait about 7 s, then shoot; dump voxels before changing a trail.
- 2026-11-02. A terrain path is about 7 studs drawn to read as 6; cells within 3.9 of the centre line are always path, the noise only
  frays the rest. One material along a trail: two in turns read as sewn patches. Trails must ride the swells with the ground beside
  them, or a lower cell is buried by its neighbours.
- 2026-11-02. Occupancy of the voxel above the solid top raises terrain smoothly: surface = 2 + 4 x occupancy (measured). Swells need a mask
  of the distance to march lines and homes, or a checker finds steps.
- 2026-11-02. Terrain materials per zone: a material has one colour in the whole place, so give each zone its own material, and scan
  which materials the rest of the valley uses first (here only Grass, Rock, Sand). Materials are not what their names say: Sandstone looks
  like cracked dry earth, Ground like wood chips, Salt stays pale, Mud with an olive colour makes good moss; lay out swatches and look.
  A `SetMaterialColor` under the texture can make it read pink under the lilac ambient: (176,102,66) did; (158,98,50) did not.
- 2026-11-02. Look at every kit model at real size BEFORE writing the recipes. I went by names twice: FlatBoulder is a lamp post on a
  beam, rock_boulder_mossy a pancake, SnowyBush lime under its snow, MossyBoulder a tan stone with green goo on it.
- 2026-11-02. Measure triangles in the scene (`Stats.SceneTriangleCount` with one clone in an empty view): the owner's trees are 4,400-5,200,
  his rocks 1,700-2,900, NatureKit's small rocks 1,174. A pebble of 1,174 is a waste nobody sees; use the 140 ones for what is small.
- 2026-11-02. Free tree packs: the description names the real pack; search lists a dozen re-uploads of one pack under other names. Take
  the original creator's. A colourless canopy takes `SurfaceAppearance.Color`, which gives every mood from one set of trees, but one flat tint
  loses the crown's light and dark: seen from under it is a flat sheet. A root flare placed at the foot hides a thin stake-like trunk.
- 2026-11-02. `task.wait` is what lets a long `execute_luau` finish; 600 s is plenty for 2,800 parts and the whole terrain.
- 2026-11-02. Leaves cut out of a card: a MeshPart's `TextureID` ignores the picture's alpha (cards draw as dark opaque sheets); the same
  picture as a `SurfaceAppearance` ColorMap with `AlphaMode = Transparency` cuts them out and still takes `Color`. Look at every imported
  model in a showroom (stand at y = 3,300, rows, camera in front) before writing recipes: three of four Qt tree trunks were shredded.
- 2026-11-02. Decimating a mesh in Blender (`Decimate` collapse) tears it at hard UV seams: scattered triangles. Trunks and other solid
  parts need Planar/UV-delimited decimation, or no decimation. Always view the shrunk model in Studio before the owner's import is trusted.
- 2026-11-02. A tint (`SurfaceAppearance.Color`, `MeshPart.Color`) multiplies: it darkens and warms, never changes hue. A red crown cannot
  become purple or orange, a green one not red; choose which model by its own colour (red bush, golden wisp grass) and tint only for shade.
- 2026-11-02. Triangles: `AssetService:CreateEditableMeshAsync(part.MeshContent)` counts the owner's and imported meshes; for free packs of
  other creators it fails, then one clone alone in an empty sky view with `Stats.SceneTriangleCount` (minus the empty view) gives it.
  `SceneTriangleCount` in a camera view includes everything: take the view with and without the folder to know its share.
- 2026-11-02. Count cheap and dear pieces apart: the owner's hand-made pieces are 1,500-5,200 triangles, so a drift of three is 10,000.
  Sprinkle them by count (a `SPRINKLES` list with a cap), use the 100-500 triangle pieces for everything scattered.
- 2026-11-02. A camera sitting on a trail finds a mushroom in its face: shoot from a point a few studs off the trail's centre.
- 2026-11-02 (second round). A tint multiplies, so crowns of other colours need real recoloured textures: PIL with the leaf picture's alpha
  kept, a target colour at mid brightness times the original's light and dark with a soft blotch noise (so a crown is not one flat sheet);
  served on the local file server, uploaded with `upload_image`, set as the crown's SurfaceAppearance ColorMap in a kit variant. Result:
  purple, orange, gold and teal crowns read right.
- 2026-11-02. A terrain material can be given its own painted texture only if no Part uses it (`MaterialService` overrides every Part too):
  count Part materials first (here Asphalt was free), use that material for the earth, leave the common one (Ground) alone. Re-run the
  scrap list so old voxels of the material are cleared, and give the material colour white when the texture carries the colour.
- 2026-11-02. Flat painted-earth textures read orange-pink when saturated: make two ramps (a tan road, a dark brown earth) from the picture's
  light and dark, blend only 10-18 % of its own colour back. A large brown plaza still reads as a car park: break it with moss and grass.
- 2026-11-02. Budget: a recipe edit that changes one random draw changes every later tree (a 1,790-triangle twisted tree or a 5,000 one
  swings the total by 10 %). Count after every edit, cut the cheap lever (a tree fewer per cluster, spacing) rather than tune plants.
  The Quaternius trees cost 1,500-3,300 each against 400-2,000 for the first picks: spacing x1.3 and one tree fewer per cluster paid for it.
- 2026-11-02. A "zip" in a downloads folder can be a saved web page (18 KB, starts with <!DOCTYPE html>): look at the first bytes before
  unpacking, and say so in the report instead of searching for models.

## The village's trees and bushes against its upgrades (2026-11-02, tools/map/dress_village_trees.luau, check_village_trees.luau)

- Before dressing a place that upgrades, find out HOW it changes: here every area and the village are rebuilt from code (`*Stages.build(area,
  frame, level)`, levels 1-50) and the code itself removes (`PantryStages` service yard, `PondStages.grow`) or moves (`VillageStages`,
  `GardenStages`) scenery by name and position. The reliable footprint of "everything that ever appears" is to RUN those builders level by
  level on `template:Clone()` (unparented, in Edit mode: 350 builds take about 8 s) and rasterise every part; reading the code for
  coordinates would have missed the ivy, towers, lighthouse and the pond's grown lobes.
- A stage build mutates its area (skins it, takes scenery away): never run it on the template, only on a clone. Terrain-writing calls
  (`PondStages.grow`) must not run on a clone at all: pull their rule out as a pure function (`PondStages.clears`) and call that.
- Module state hides in load order: `PondStages.kitPlace` is handed over when `PantryStages` loads, so a build run before it lacks the
  shore's benches and racks, and a check that "passed" in the first call failed in the next. Require every stage module up front.
- Rasterising a polygon by "inside" needs its turn: a rectangle from `RightVector`/`LookVector` is clockwise, and the test accepted only
  its thin rim; large floors and yards were holes in the grid and the first "OK" was false. Always make a deliberate offender test: five
  trees and bushes put on a yard, a path, a pond, the market street and a pavilion must each come back as a clash.
- A height-band occupancy from the mesh's real vertices (`EditableMesh:GetVertices`, mapped through the part's size) tells a pine's low skirt
  and a trunk apart; fill the empty bands between a trunk's foot and its fork with the thinner neighbour.
- The upgrade code can take a small plant by a circle round a placed model (not by its parts) and slides pieces round trees and bushes
  (so they lie differently once the scenery stands): plant trees and bushes first, then run the village layer again with them in place
  and keep the small plants off THAT. Keep the old model names of what the code finds by name (FlowerPatch, GrassTuft, Fern).
- A kit model's colour can sit in a picture shared with another model: `QtBush_Common` wears the twisted tree's red leaves. Read the .glb's
  own image (`tools/map/extract_glb_image.py`: the GLB's JSON chunk, bufferViews) and recolour THAT with `recolour_leaves.py`; a green bush then came from one
  upload. Pick the target at mid brightness, yellower than first thought (the mint one read blue under the lilac ambient).
- Counting triangles of other creators' meshes: `Stats.SceneTriangleCount` needs a fixed camera, one clone, a 1.1 s wait before each reading
  and the mean of the empty view before and after (it drifts by 4 a second); moving the camera between readings gave negative numbers.
  The old Nature pack's bushes cost 790-2,730 triangles each, `QtBush_Common` 316: the village's template fell from 1.44 M to 0.90 M.
- `studio_mcp.js run <file> <id> Edit NAME=file` hands a file over as the string NAME: a library file shared by two tools is turned into
  a ModuleScript (`Source = LIB`, parented to ServerStorage, required, destroyed) so rules exist once. Port 8765 of `serve_dir.js` was
  taken by someone else: pick another.

## The Market square (2026-11-02, tools/map/build_market.luau, check_market.luau, market_raypreview.luau)

- A MINIMISED Studio shoots white. Check first with `IsIconic` on the Studio window (user32), not after a job of guessing. The orchestrator may take Studio (the owner, 2026-11-02, `CLAUDE.md`); a subagent still may not. Two things still work without it: the
  public thumbnails (`thumbnails.roblox.com/v1/assets`, a generated model's `publishedAssetId`, a minute or two after the job) judge a kit model from one side with its texture, and a picture by raycasts
  (`market_raypreview.luau`: a ray per pixel, the part's Color, kit meshes coloured by name; CanQuery on for the picture, then back) judges layout, shape, orientation, slits and framing, and caught all of
  the first draft's real faults. It says nothing on texture, light or water: those wait for a real shot, and a report says so.
- A real thumbnail of grey planes means the generator gave no colour or the mesh failed: throw it away. A lower `maxTriangles` is not a cheaper same model: wall at 280 became one painted slab, baskets at 180 shredded.
- Fixed spots may not suit the picture's camera. Things 55 studs apart seen from 48 studs away fall outside FOV 50: place foreground dressing where the camera sees it (test `atan(x / distance)` under 39 degrees) instead of along the square's edge, where it was never in view.
- Count by kit model, not by folder: a tally by name found 6,000 triangles of fences, 4,000 of two benches and 1,500 of one crate stack that nobody would miss. Generated meshes sit in a `body` model: walk up past it for the name.
- Two slopes of an awning that only meet leave a slit on the outside of the bend, seen as dark strokes: run each a little past the crease.
- A walk check with a body-sized box along the way points caught a lantern post put on the line from the Landing to a stall, which no picture showed.
- A thin road painted in noise falls into dashes: keep the core always earth and let noise fray only the edge (again). Rewrites of terrain re-run the same paint safely (0 cells changed proves it).
- Material Fabric turned cream to grey and blue to navy under this light: the raycast picture showed the right colours and the real shot did not. SmoothPlastic gave the painting's colours at once, but darken a saturated colour for it (purple went neon).
- Wide overlapping water beams read as a solid blue dome; separate streams, narrow (0.42 of the share of the ring), show the stone behind and cost fewer beams.
- Flowers spread over a radius of 9 read as lonely stalks on the grass, and scaling them up read as giant flat flowers. Same count, radius 5-6: clumps. Thin grass blades tinted pale read as white spikes: left out.
- SurfaceAppearance.Color barely moved the pebble flagstones (a much warmer tint looked the same): the stones stay grey.
- After a quick-travel move the camera keeps its old angle, so the player opens looking sideways: turn it behind the character on arrival.
- The builder's triangle tally is rough both ways: primitives count high, and the Doki flowers count 0 (their mesh cannot be read), so more of them does not show in the total.
- Shoot from the player's side: the frame's world z is -500 - local z, so the way in is at world z -425 and the board's back is at -584. A real pass that passes every check can still look wrong; see the Fabric line above.
- 2026-11-05 (the square made tidy: five places on one circle, ring paving). An MCP `run` could not require ANY shared module (Config,
  Layout: "Capabilities property: Network"), and a fresh ModuleScript made from their Source gets the same block (it cannot even be
  parented to ServerStorage). Keep the numbers in each tool, marked "EQUAL to src/shared/Config.luau", and `slotFrame` by hand.
- A tidy plaza from the valley's own pebble mesh: rings of equal stones (ring 4.2 wide, stones about 4.8 along, 0.4 joints, every other
  ring turned half a stone), stones squared to their ring (`Angles(0, -a, 0)` with X radial), a half-turn at random for variety, a kerb
  ring of Slate blocks open where each path leaves, paths as rows of 2-3 stones with a kerb along each side. It read as neat at once,
  where the scattered stones of the first build read as a mess; 412 meshes cost 24k triangles.
- Painting a round yard in 4-stud terrain: paint the plaza and the way in WITHOUT noise (only the pads round each place fray), and
  let the paving's kerb sit on the circle's edge so the blurred voxel rim is hidden.
- Places that face the fountain show their SIDES to the way in: accept it for stalls (the awning still reads), and dress for that view
  (a stall's sign on its end toward the way in, goods mirrored by a per-stall `entry` sign so the pair stays a mirror).
- Lamps at path mouths put on the side TOWARD the way in made a row of posts in the entrance view: put them on the far side.
- Bunting strung down to a lamp beside a building hung its pennants across that building's front at head height (seen only in a close
  ray picture from the side): string it high, from the banner post to the building's BACK post (16 up), and a matching mast for the
  mirror place that has no post of its own.
- A forge reads as a forge, not as a third stall, with a one-slope shingled roof in rust red (rows of Slate tiles over a dark deck), a
  stone back wall, low stone side walls and a square chimney stack behind the wall; the owner's crest board and banner stay.
- The game's portal is built at run time: `tools/map/preview_portal.luau` builds the same thing in the work place for pictures
  (`REMOVE=<any file>` takes it away); its platform reaches about 14 studs in front of its spot, so a walk check ends 16 short.
- Studio stayed minimised for the whole job: every round was judged by `market_raypreview.luau` pictures (layout, facing, clutter,
  the bunting fault), and the report names the real shots still owed. A ray picture of 480 x 270 runs out of time and comes back with
  its lower part black: 400 x 225 is the limit.

## Water and moving things

- 2026-10-21. The owner: a waterfall of parts (a blue block, white rectangles, white balls) "is not water". Falling
  water = a deep blue body with BEAMS in front whose tileable streak texture (from ChatGPT) scrolls by itself
  (`TextureSpeed` ~1.1-1.5, `TextureMode` Wrap, `TextureLength` ~15), a mist of particles where it lands, flat foam
  discs, no box over the edge. Cheap and no script.
- 2026-10-21. A beam spreads its width along its attachments' SECONDARY (Y) axis: turn the attachments so Y runs across
  the sheet, or the beam is seen edge-on as a thin line.
- 2026-10-21. Terrain water can spill down a cliff face beside parts-water: clear it with `ReplaceMaterial(Water ->
  Air)` in a box over the face.
- 2026-10-21. A picture for a texture must keep its alpha: a screenshot of ChatGPT loses it. Download the file, size it,
  then upload through Studio (`node tools/serve_dir.js <folder>` + MCP `upload_image` with the localhost URL).
- 2026-10-21. A blue frame showed behind the falls' streaks: make each strip ONE curved beam (Attachment0 Axis out over
  the edge, Attachment1 Axis down, `CurveSize0` 12, `CurveSize1` ~0.55 x the drop, 16 segments), the deep body the same
  curve a bit narrower just behind, and land the foot ~3 studs past the face so the pool's front face stays hidden. Find
  such a line by switching beams off one kind at a time, never by guessing.
- 2026-10-21. A stream bed 3.5 studs under the water level held NO water ("a dry channel"): terrain water sits in 4-stud
  voxels, so a bed must be at least ~6 studs under the level. Run a stream's line INTO the lake it feeds (past the
  shore), or a strip of grass is left between them. Shoot every water body from above.
- 2026-10-21. After many full terrain rewrites in a row, Studio drew flat GREY SQUARES over parts of the water; the voxels
  were fine and one more terrain rewrite re-meshed it. Before telling the owner a map is done, shoot it once more after
  the LAST rewrite.
- 2026-10-26. After the owner reshaped lakes by hand in Studio, a flood-fill script refilled them cell by cell from each
  body's seed. The owner's hand edits are lost if the place is closed unsaved: remind him to save.
- 2026-10-28. The village fountain (`VillageFountain.luau`): water curtains as Beams from a bowl's rim to the pool
  (Axis out from the rim so `CurveSize0` bows them outward, SecondaryAxis along the rim so the width lies along it);
  drop jets as ParticleEmitters held in a tiny invisible part (`EmissionDirection` Front, the part's front turned along
  the jet; an Attachment's emission is awkward to aim); ripples `VelocityPerpendicular` on a Disc emitter in a cylinder
  part; a pale ForceField film over the pool reads WHITE: use a mid blue. Rims built as rings of short blocks, never
  full discs (they hid the water). Count emitters, total Rate and beams after building; scale the rates down (60%).
- 2026-10-28. Free Creator Store decals give the texture through `game:GetObjects("rbxassetid://<decal>")[1].Texture`
  (the image id differs from the decal id); look at the thumbnails first (thumbnails.roblox.com in the browser pane).

## One tile for era 2 (2026-11-19, tools/blender/landmark_bodies.py)

- Wrong way: every roof its own tile numbers (the Granary's tiles went to 8,300 triangles when sized from one
  sheet crop, the Kitchen's looked different). Right way: ONE `TILE` dict, one mould, sizes in GAME studs divided by the
  house's HouseScale, tuned on the biggest roof against the budget (open-bottom 7-triangle tile, 6-sided ridge
  rolls, wider tile), then every house reads the same.
- Wrong way: the same tile on every house, but one house's roof painted ClayRoofTiles and the other's smooth (the
  owner: "textture và cấu trúc của mái nhà cần phải đồng bộ"). Right way: modelled tiles wear SmoothPlastic on every
  house of the era; the light on the domes gives the texture.
- Wrong way: dome 0.4 with a flat top end: the tiles read as slate plates in Play. Right way: dome 1.1 over a lip of
  1.2, half the crown kept up to the top end.
- Wrong way: crossing roofs each tiled whole, so their tiles ran through each other in the valleys (the Granary's
  cross roof over its hall and its wing). Right way: each slope cut at the line where the two roof planes meet
  (`cut` / `cut0`), and a tile the cut crosses shortened, not dropped (dropping left bare slab along the valley).
  Seen only from above: shoot every roof junction from over the roof once.
- Wrong way: the tile widened to 5.6 x 5.0 to keep the Granary's roof under 4,000 triangles; the owner saw it at once
  ("mỗi viên ngói vừa thô vừa to", 2026-11-20). Right way: the sheet's size (3.2 x 3.0, lip 0.6, dome 0.55, verges
  and ridge rolls scaled with it): the Granary's roof 7,600 triangles, and it reads as a clay roof. A size the budget
  forces past the reference is shown to the owner as a choice, not shipped.
- Wrong way: the Granary's gables framed with struts set below the roof, a strip of plaster between them and the slab.
  Right way: the Kitchen's: two rafters flush under the slab from the apex (mitred, a rivet) to the roof's end, the
  studs, king post, tie and corner posts all stopping on their underside (landmark-build item 28).
- Wrong way: a part shell left with the old era's roof shape (side gables) under a body remodelled to one front gable:
  the shell's gable walls stood through the new slopes as white spikes. Right way: under the body, only the shell's
  pieces that fit inside it.
- Granary era 3 (2026-11-20): wrong way: tiling the two slopes that meet at a valley whole. Right way: the -x slope
  is split on a course line (`a_v`, `top_v`) into a low piece cut by the valley and an upper one, since the slab has
  two sections only; the front hip is cut against the gablet the same way. Wrong way: the rafter-foot rivet at the
  plate-top height (it floats beyond the cut foot); right way: on the rafter, one rise above the plate. Wrong way:
  rivet radius 0.12 to 0.14 (the audit says SIZE): r 0.15 only, and drop every rivet item 24 forbids. Top plan: a
  scratch script that loads the built FBX, one colour a slot, a sun at 15 degrees, ortho from above.
- Kitchen era 3 (2026-11-20): wrong way: one slab for the wing's slope whose valley cut is a kinked curve (the slab
  has two sections, it drew a chord: floor and stone showed through as slivers, in the old model too). Right way: split
  on a course line (`a_v`, `a_from`), a linear cut each, the lower piece against the catslide valley, the upper
  against the nave's. Wrong way: rafters 0.07 under the slab (`under - 0.6 * slant`); right way `- 0.55 * slant`, flush.
  Wrong way: rivets in the stone `Cap` slot, r 0.1 to 0.2, with a bolt row (audit: DENSE, SIZE, NOT-IRON, 44 and 63
  heads); right way: the `Iron` slot, r 0.235 in module units, one a spot by item 24, none on corner posts (30 a
  face, ok). Wrong way: a roll ending on the valley point; right way: the valley point plus 0.45, tucked into the
  slope. Top plan camera: x = tx + d sin(t) sin(yaw), y = ty - d sin(t) cos(yaw), else the render is blank.
- Breeding House era 2 (2026-11-20): wrong way: heights worked out from pixel counts on a four-view sheet whose views
  disagree in scale (the hall's wall 9.4 high in the front, 7.1 in the back): the first body stood 1.4 studs too
  tall and its pitch 0.9, the egg's crown would have sat 4 over the sheet's. Right way: build, lay the sheet over the
  render (`sheet_compare.py`: ortho scale = (bbox diagonal * 0.95 + 0.2) over 800 px; ground = the bbox's low y) and
  read heights off the overlay: wall 7.6, pitch 0.75 (the rafters' lower edges, read at the collar), eave kick 1.3.
- Wrong way: `courses(...)` on a back face with u0 > u1 (a room's back wall in the back face's axes): negative widths
  make pblock a mirrored blob that hangs under the floor. Right way: sort the span before `courses` (plates take
  either order, courses and pblock do not).
- A lean roof tucked under the hall's eave: its high end 0.6 under the hall slab's underside at that x, walls cut on its
  underside (`yu(x)`), a plate along it; the sloping walls are `plate` outlines, not boxes.
- Wrong way: the side room's collider block left at the module's flat 5.2 under the body's lean roof (4.9 under the
  tiles at the outer wall): seen from above, its outer edge stood through as a brick stripe. Right way: the block under
  the lean roof's LOW end (4.3). And gable windows set by the old wall's share (`hw * 0.56`) stood under the rafters,
  their flowers over the glass: near the middle stud (`hw * 0.28`), the box low on the tie.
- Training Hall era 2 (2026-11-20). Wrong way: a builder branch edited out in chunks left its first lines behind
  (`elif era <= 2:` with posts and a tie), which caught era 2 before the new `elif era == 2:` and built a bare frame; the
  rivet audit said "none" and the file was 24 KB. Right way: Grep the branch headers after a deletion and read the
  first render before judging anything.
- Wrong way: a part's mesh written straight into `body["Shutters"]` inside a face block (a back door) landed at the
  origin, not on the back face. Right way: draw into the face's own dict `t[...]` and `F.put` it.
- Wrong way: placing the back's windows and door from the sheet's centre guessed from the hall's front. Right way: find
  each view's own centre from its symmetric features (door centre, the two windows' mean) and set it in
  `sheet_compare` before reading any offsets; the back view was 1.7 studs off the front's centre, and its windows and
  door were then fitted in one round.
- Wrong way: dropping `Stone` from a body (every field a pad used) turned the module's `bodied` test (`_Stone` row)
  off, so the whole body fell back to parts. Right way: keep a real stone plinth under the corner pads.
- A body's windows are the module's `Window_Arch` set (glass, frame, trim) at a non-uniform scale (width and height
  fitted to the sheet's windows; depth the width); the body's wall stays whole behind them.
- Wrong way: the openings run while the new bodies' rows were still `mesh = 0`: `bodied` (`_Stone` row with a mesh) was
  false, the module built the old era's parts and `openings.json` got 0 windows. Right way: upload the bodies first,
  then the openings run, then `window_cut`, forget and upload again.
- Wrong way: `Window_Arch` painted the glass colour (Neon) as its sash, and its frame the stone colour: in Play it read
  as a glowing blob in masonry. Right way: the sash `L.board`, the frame the era's timber (`L.beam`), the glass the
  automatic `_Glass` piece.
- Wrong way: the tower's lit windows on the face toward the hall, where the hall's roof hid them. Right way: windows on
  the faces a player sees (the front, the outer side, the back, and all four once the tower clears the roof); shoot the
  tower from each side once.
- Dock (era 2). Wrong way: one scale for the whole 2x2 sheet; the front, back and side views were drawn at different
  scales (0.0374, 0.039, about 0.043 stud a pixel) and the roof landed a stud off on one of them. Right way: derive each
  view's scale from a feature of known size (the corner posts' outer faces, 16.9 studs) and its own centre from
  symmetric features; trust front and back for heights, judge a side by outline only.
- Wrong way: a side feature (the middle post) placed at the sheet's stud distance although the module's house is 10.4
  deep and the sheet's about 17. Right way: place it as a fraction of the length (0.42 of the way back).
- Wrong way: the ridge roll lifted alone to the sheet's height (RID + 0.45, its radius 0.34): its underside stood over
  the top course and the sky showed under it from the side; the owner saw it at once ("hàng ngói trên cùng sao nó lại
  lơ lửng thế kia?", 2026-11-20). Right way: the roll seated as every house's (RID + 0.2, its underside under the
  apex); a ridge the sheet draws higher is a steeper pitch, not a lifted roll. Shoot every ridge once from the side at
  its own height.
- Wrong way: a corner post and the front's jamb sharing one pad drawn as two thin boxes in the shell. Right way: one
  `Post` ghost each in the module (corner and jamb), under the new body, so the front stays walkable.
- Wrong way: a remodelled body uploaded over its old rows: `rows_to_config` sets only rows that exist (`MISSING` for a
  new field, `STALE` for a dropped one), so the new `Iron` had no row and the old `Frame`, `Glass`, `Shutters` kept
  their meshes and would have hung the old window frames on the new house. Right way: read its MISSING and STALE lines
  after every upload; add the missing rows with the ids from `village_ids.json` and delete the stale ones.
- Wrong way: the hall's inside dressing kept at its old spot when the remodel put a window in that wall (the Dock's net
  behind the back window, its floats filling the glass). Right way: look through every new window from outside in
  Play, and move what stands behind it to a wall without one.
- Granary era 3, the owner's notes (2026-11-20). Wrong way: the front's plates set under the slab's line at their own
  face; on the hip's 1.2 pitch and 0.5 overhang the eave tiles' foot stands behind that face, and 0.4 of plaster
  showed between plate and tiles. Right way: the plate's top at the tiles' foot (the first course 0.2 down the slope,
  `t_roof` deep). Wrong way: windows placed where the sheet seemed to put them (the front's pushed to the corners, the
  right's crowded on the middle post) and a banner hung over a window. Right way: each window in the middle of its
  stretch of wall, the lantern over its middle, nothing hung in front of glass; look at every face square-on once.
- Garden era 3 (2026-11-22). Wrong way: one stretched image overlaid per view with a guessed background, so the first
  IoU read 0.12 for a sound build. Right way: the sheet quarter's corner pixel and the render's corner pixel as the two
  backgrounds, the quarter scaled to the render's studs. Wrong way: a hipped roof built whole twice; Right way: build the
  front half once (hips, gablet, dormers, plates) and put it on turned 180 degrees about the house centre. After
  replacing a branch of a long if-chain, Grep its `elif era ==` headers.
  In Play (the orchestrator): wrong way, one openings key for an era whose roof is two pieces at two heights (21: on
  the walls, 30: on a storey): each level's windows cut the other piece's tiles and wall. Right way: the preview at
  both levels, a key per piece (`GardenRoof3`, `GardenStorey3`), `window_cut` takes it first. Wrong way: a front half
  turned round for the back took the gablet's foot with it, which the front stands on a raised arch wall: at the back
  it stood on air and the hall showed through; whatever a mirrored half stands on goes to the back too. Wrong way: an
  opened pane with no collision and a sill 2 studs over the floor: the walk test went out through the window; opened
  panes are solid now (`b.finish`). Walk sideways inside, at the depth of each side window, not only in at the door.
- The Garden's era 3: the owner's notes (2026-11-22; landmark-build item 29). Wrong way: the sheet copied as drawn.
  It had plaster-and-timber side walls on a stone storey, a timber plate lying on stone, rails and braces meeting
  nothing, windows filling their walls, and brick, cobble and limestone patches. Right way: masonry on all four
  sides in one stone, a stone cornice under the eaves, timber only in the gablet, dormers and jettied storey, every
  member landing on another, each window inside its panel with a margin. Wrong way: block courses and quoins up to
  the wall top: they poked through the eave's tiles as white flecks; stop them 0.2 under. Wrong way: the back
  twin's dormer windows at the front's +x: the half is turned, so they hung off their faces; mirror them.
  Wrong way: tiles judged on the elevations. Blender draws back faces, so a slope of inward-wound open tiles looked
  right there, and in Roblox it was a flat slab ("phẳng lỳ"). Right way: `tiles_up` in `granary_pieces.build`, a
  look at every slope in Play, and a scan of every exported `_Roof` for open islands facing down. The scan found four
  more roofs; rebuilt with the same triangle counts.
  Wrong way: a garland of code leaves and white balls over the arch; he took it out.
- The Breeding House's era 3 (2026-11-23; landmark-build item 29). Wrong way: stone drawn as smooth fields (turret,
  portal spandrels, a back panel) and timber walls straight on the ground: in Play they read as plaster and as a shed.
  Right way: blocks as geometry on every stone surface, one stone, a two-course plinth with the sill on it, a back door
  in its own voussoir ring, a battered turret foot with a string course. Wrong way: an oven mouth with a pink hood at
  the turret foot and a finial beside the chimney; both gone. Tool notes: a crashed Studio shows as a window titled
  "Error" and the MCP lists its id with no mode; stop that process by its command line (`StudioTest.rbxl`) and open
  it again, the id changes. A Blender render that "cannot save" a png was a passing file lock; the same build again
  went through.
  The owner's note after it ("căn chỉnh lại vị trí các cửa sổ và emblem cho cân đối"). Wrong way: windows placed by
  eye on the old ones' spots (off their panels by up to a stud, three sizes on one front), storey studs leaving bays
  of 2.2 and 3.4, a heart wider than the gablet's triangle. Right way: read every bay's two edges off the body's
  numbers, put each window on the middle of its bay at its panel's half height, one scale a storey, a stud more where
  a bay is wider than its neighbours, and an emblem that fits its triangle with a hand's clearance under the rafters;
  then one straight shot a face at FOV 22 and a close one at FOV 9 to check.
- The Training Hall's era 3 (2026-11-23). Right way: the same road as the Breeding House's (openings at 28 and 30,
  `union_openings2.py` once for the roof pair and once more for the tower pair, build, upload, the rows by hand from
  the MISSING/STALE lines). Tool notes: StudioTest died twice more at about 7 GB with three Studios open (the game
  in Play alone holds 6.9 GB); it is the machine's memory, not the house. In a walk-in test `MoveToFinished:Wait()`
  held the MCP call past its timeout: move, then `task.wait(6)`, then read the position. The camera's front is the
  area model's look vector (`TrainingL1`), not the side the body's door board stands on (that is the back door).
- The Dock's era 3 (2026-11-23). Wrong way: the module's old era-3 materials kept on the new body (`Cobblestone` over
  modelled blocks read pink and busy; `ClayRoofTiles` over modelled tiles), and a ladder step placed for the old front
  (the f6 awning) left across the new arch's ring. Right way: when a body is remodelled, its era's `mats` go with it
  (stone `Limestone`, roof `SmoothPlastic`), and every feature that hangs on the old faces is looked at once in Play
  and moved to where it makes sense on the new ones.
- Fit and size, not only place (the owner's note on the Dock, 2026-11-23; landmark-build item 30). Wrong way: a
  fixture judged done once it stood at the right spot: the lighthouse window's flat frame stood off the round shaft
  and its head crossed the course over it; the era-1 thatch was cut 0.55 off the rafters' outer edge (a strip of air
  along every era-1 gable, the Dock's, the Breeding House's and the Training Hall's); the Dock's top tier drew in
  behind its rafters, whose cut tips stood out of the crown; a drying net 4.2 wide on 3.5 posts stood across the open
  front; two goo tanks touched a wall. Right way: for each piece, (1) fit: the gap between its back and its host
  measured (a chord on a curve: `sag`), its feet raycast to the ground, a roof edge lapped onto the timber
  (`straw_seat`); (2) size: its whole span (sill to head) against the panel or drum it sits in, clear of rings by
  0.15, and its size against the house's wall height; (3) place: nothing before an opening, nothing hiding it (a
  crane's mast). Each by number and by one close shot from the side, in daylight (`Lighting.ClockTime = 13` set each
  frame on the client, or the shot comes out at night), at every era. A grown area's numbers are read in its Layout
  frame, never the model's pivot. `landmark_bodies.py` reads `HouseScale` by era now (a model's era is its name's last
  digit): the script had stopped at a KeyError since the houses were sized by era.

## References

- 2026-10-21. THE OWNER CAUGHT ME SKIPPING THE REFERENCE: asked for "a huge, huge ancient tree", I generated two
  candidates from a text prompt alone; both came out as small trees scaled up ("you forgot the workflow"). EVERY new
  model, above all a hero piece, starts with a ChatGPT reference picture of exactly that thing, then the prompt is
  written from the picture and the result judged against it. No exception for "small" requests.
- 2026-10-21. generate_mesh takes TEXT only: for a complex HERO piece it cannot follow a reference (3 text candidates
  all gave a compact blob crown). Generated kit pieces are fine for scenery; a hero piece goes image-to-3D FROM THE
  REFERENCE (the owner's Meshy route, or Blender with the `model-artist` agent), then through the kit. Judge every model
  from 4 sides + above, never one.
- 2026-10-21. The hero tree done right: ChatGPT reference -> the owner's image-to-3D (9,929 triangles) -> reduced to
  4,000 -> the owner's File > Import 3D into the work place -> into the kit -> placed, shot from 4 sides: it matched at
  once. A hero piece needs a clear ring round it or the scenery hides it.
- 2026-10-21. A REGULAR shape (a ring of stones) assembles well from small generated pieces placed by rule; irregular
  organic heroes still go through image-to-3D. Build a ring of the SAME kind of stone as what looks right next to it:
  natural boulders of 2-3 shapes, each its own span and twist, never square blocks.
- 2026-10-21. Glowing marks = a ChatGPT glyph sheet on SurfaceGuis (LightInfluence 0, Brightness ~2.5) placed ON the
  stone's real surface (ray against a precise-collision copy). A part's Front face looks along -z:
  `CFrame.lookAt(at, at + outward)`. Uploaded images take seconds to appear: wait before the judging shots.
- 2026-10-21. A spinning surface with NO script: ParticleEmitters on an ATTACHMENT (on a part, particles are born
  anywhere in its box), `Orientation` VelocityPerpendicular, Speed ~0, Lifetime 4, Rate 0.75 with fade in/out, `RotSpeed`
  -55 and +35 on two layers, `Emit(2)` at start. Keep PointLights soft (Brightness 0.5, Range 10-14): strong ones dyed
  every stone their colour.
- 2026-10-21. Several references can be asked of ChatGPT in ONE message (it made three in one reply). They can be kept
  without the owner: in Claude in Chrome (signed in to ChatGPT) open the chat, click the picture, and `computer zoom` its
  region with `save_to_disk` (scale 1); copy the saved file into `docs/references/<job>/`. (In the Claude app's own
  browser pane downloads fail; the owner downloads.)

## Working with Studio

- 2026-10-21. Ctrl+S on a new place opens "Save Experience", which would create an experience on Roblox: cancel; use
  File > Save to File As. In the file dialog, clear the name field with Ctrl+A, Delete before typing the path.
- 2026-10-21. The MCP proxy answers "no Studio connected" for the first second or two of each connection: the client
  retries (`tools/studio_mcp_client.js`).
- 2026-10-21. One plan file read by every step, and one runner that sends the steps in one session: a whole rebuild is
  one command and takes about 15 s.
- 2026-11-17. White captures in Play: the MapWork window was minimised (two other Studios were open). `ShowWindow 9`
  or `3` followed by `SetForegroundWindow` left it minimised again two seconds later, three times; `ShowWindow(h, 4)`
  alone, with no foreground call, kept it up and the next capture was real. `tools\studio_front.ps1` does this now.

## Buildings that upgrade (the pantry's detail review with ChatGPT, 2026-10-28)

- Each level must read from its SILHOUETTE alone, from a distance: give each era its own roof shape (gable shed >
  gambrel barn > brick gable > low seamed steel > corniced marble), not the same house with better materials.
- A building's function leads its front: for a store, the loading door is the biggest, darkest-framed thing (wider each
  level, a dark recess behind it, thick jambs and header); windows are small and say what the floor is for (a top
  storey of a store is a vent, not another row of rooms). Bright windows and lamps turn any building into a home.
- Contrast beats ornament: dark wood doors in pale trim; sandstone against ivory (#C4AE88 on marble), not white on
  white; gold on a few edges only, never outlining every part; glowing cyan only on the slime-tech tier.
- Depth beats colour: a pilaster, cornice or frame that stands 0.2-0.5 proud of the wall reads; a flat strip does not.
  Doors sit back inside their frame.
- Check function: a hoist must not lower its crate through a canopy (from steel on: a sealed cargo hatch); canopy
  clearance above a player; a sliding-door rail needs room for the door to slide, else leave hinged doors.
- Two parts whose faces lie in one plane flicker as a streak (a gable fill under the roof): sink one 0.2.
- Spend the part budget on shapes that change the silhouette or cast deep shadows; a dozen roof parts beat 60 rivets.
  Few broad roof seams (4 a side), not many thin ones that shimmer on phones. Stop detailing when the level reads.
- Shoot every era from one fixed camera (`tools/chatgpt/shoot_setup.luau` + `shoot_camera.luau`) so rounds compare.
- ChatGPT's review (skill `chatgpt-review`) is worth it: round 1 found the silhouettes, round 2 the contrast and
  function. Weigh each point (it does not know the doors are props); 3 rounds were enough.

- 2026-10-28 (garden, then the owner corrected it). Props squeezed into a pad's paths shrank to toys, but
  moving EVERY prop out to the lawn was wrong too. Judge each prop on its own: does it belong here for
  what it does, is it at its real size against a 5-stud block, what would stand beside it. A prop that
  fits stays inside; only when the area is cramped, either the area grows or that prop moves out to a
  fitting spot. Keep a ring of life on all four sides that grows with the eras.
- An area may grow with an upgrade but NEVER shrinks at a later level (the owner, 2026-10-28). Pads
  that come and go with one era's prop break this: grow the yard once (the pantry's 14 x 20 service yard
  from L21, its old edge hidden, the scenery bushes inside it removed) and let later eras use it.
- Big lawn things (crane, silo, container, tank) stand on paving, never on grass, and show how they
  connect (a container's doors with room before them, a tank piped to the house). Keep a clear lane from
  the gate to the door at every level. Waiting goods stand on a pallet.
- The area's frame is the lawn's top; its own floor is 0.4 above it, so anything on the paving needs
  that 0.4 as lift or it sinks (a pallet disappears).
- 2026-10-28 (the owner's play test of the pantry). A generated kit model can carry parts glued in the wrong
  place (the jib hoist's crate floated beside its post, tied to nothing). If a prop has to DO something (a hook
  holding a load), build it from parts so rope, hook and load line up, and the load can change per level.
- Kit models come small: the owner asked for twice the size on a hoist, a small forklift and a robot arm. Size a
  working machine by its job against the 5-stud player (a forklift's guard above head height).
- When the owner names a level ("the forklift at L22-23"), map it to the slot and era in `SPOT` before editing;
  I enlarged the wrong forklift once (L32 instead of the L22 pallet-jack slot).
- Loads and hooks need clearance on every level they share: a crate 0.5+ above the cart's load, an empty hook a
  stud above the next era's forklift roof; a crane's boom swung in so its load hangs over the paving.
- A doorway needs room before it: keep 5-6 x 6-7 studs clear before a container's doors; a new hut goes along an
  edge with its door to the yard, never across another door. A walk-in door is 5.5 high.
- A thing with no weight should look it: a hover cart lifted 1.3 with a soft glow under it, tagged "Hover" so
  the client script `HoverBob` bobs it near the camera only.
- `GetBoundingBox` answers in the model's own axes; after turning a model, measure in the area's axes (the
  `extents` helper in PantryStages) before placing things against it.
- A kit model in another style (a red-roofed cabin in the slime-tech yard) breaks the era; build a small hut in
  the main building's own tiers instead.
- A landmark must win its silhouette against the building beside it (a windmill below a greenhouse
  ridge reads as an ornament); if the kit model's proportions are wrong (a barrel on scaffolding),
  generate a better one rather than scaling.
- Foliage from parts: flat thin leaves lying nearly level (tilt under 15 degrees) in three greens,
  on thin stems; round balls read as pom-poms, steep leaves as flying chips.
- A greenhouse reads when its ridge runs toward the camera (a glass gable at the front), with few
  slim bars and matte transparent glass (Reflectance 0).

### Landmark buildings from parts (village v2, the granary, 2026-11-16, src/server/Architecture.luau, Granary.luau)

- A landmark is a list of features, not a set of whole models: an era gives the body (size, colours, roof), and
  each level past the era's fifth adds one feature (silo, bell, dormer, banners, turret, portico...), kept in every
  later era. So every level shows a change and nothing is ever taken away.
- A gable roof is two thin slabs with their top on the roof's line, never two solid wedges: a solid roof that hangs
  over the gable hides the gable wall and everything on it (timber, round window). The slabs do not collide, so
  the camera is not pushed in by a roof.
- Height reads from a tower behind the ridge, not from taller walls: a 7-stud wall with a 26-stud clock tower looks
  bigger and friendlier than a 3-floor box.
- A dark era needs one warm wall colour: steel-blue walls in a steel-blue frame read as one navy block; brick in
  the dark frame (as the reference had it) reads at once. Compare with the reference picture before judging colours.
- Goo behind glass: Neon goo inside a Glass drum at Transparency 0.65; at 0.45 the goo washes out to pale mint.
- The play test's day and night clock is a client script (`PlayerScripts.DayNight`): for shots by day, disable it on
  the client and set the day's own Lighting values there (the server still holds them).
- In the StudioTest play test the player's plot is not always Plot5: look for the plot that has `PantryL1` before
  building a stage by hand.

### A landmark's body from Blender over its part shell (2026-11-17, the Granary's era 1, tools/blender/landmark_bodies.py)

The owner: rebuild all six landmarks in Blender, four-side references from ChatGPT for each, the main door open and
the house walk-in, only frame and structure modelled (lamps, flowers, pots and the rest are the kit's).

- **The parts stay, hidden, as the collider.** `b.ghost(names)`: non-solid named parts are not made, solid ones stay
  opaque and 0.12 smaller inside the model. A see-through collider would have let the default camera pass through
  the walls (it only stops at opaque solid parts) and an unshrunk one z-fights the model.
- **No hole in the model where a kept wall stands behind it.** Windows are panes and frames ON the wall (both faces),
  the back door lies on it; only the great door, which the part shell also leaves open, is cut.
- **Build on the module's numbers** (`LOOKS[era]`: half width, depth, wall height, rise, door width) in the module's
  axes (x, y up, z front to back = Blender x, -z, y), origin at the middle of the front wall's foot. Then the body
  is one `b.at(0, 0, 0)` and every level feature still lands where it did; `Architecture.grow` scales it with the rest.
- **Thatch**: a core slab plus stepped courses with one continuous ragged fringe a course (a seeded random), a
  ridge roll and verge rolls; 3000 triangles read as thatch, flat slabs read as a lid.
- **Importing `granary_pieces.py` as a module** works once its build loop is a function under `__main__`; the body
  script reuses its mesh helpers, colours, shots and FBX export, and prints the kit rows.
- 14088 triangles for era 1 (7 meshes). Seen in Play at levels 1 and 10: walked in through the door (frame z -26
  to 13), stopped by the side wall from inside (x 16.9) and outside (x -19.2), console clean.
- The open StudioTest held a map older than `Layout`: `_G.AreaShow` built the stage on wild lawn 4 studs too high;
  cleared with `Terrain:FillBlock` in Play. Reopen the test place after it is rebuilt from MapWork.

Eras 2-5 of the Granary, one builder for four eras (`granary(era)`, 2026-11-17):

- **What worked**: the module's `LOOKS` copied into `LOOK` (sizes) and `PAINT` (colours), one function reading
  only those; meshes named by the Look's colour FIELD so the module paints each with `L.<field>` and no per-era
  code; two fields of one colour merged into one mesh (the skin is keyed by colour, so they would take one
  material anyway). Built (6 s for all five), uploaded, previewed and walked into at the first try: 17988, 21416,
  19016 and 22932 triangles, 6 to 10 meshes an era.
- **A glass era keeps the game's glass**: the glasshouse's walls, gables, tower and wing wall stay parts (their
  see-through and glow are the game's); its body is the steel frame with rivets, the roof, the stone foot, the door.
- **Round as Luau does** (`floor(x + 0.5)`): Python's `round` goes to even, so a count the module rounds (tile
  rows, bays) could differ by one.
- **Tile roofs**: stepped courses about 1.15 a row with a 0.13 lip, a ridge roll and barge boards: reads as tiles
  from the play camera.
- **Seen, left as is**: the module's gold "Keystone" part reads as a small square over the arch at era 2; the
  four-side sheets draw richer shapes (dormers, cross gables) than the module's fixed sizes hold: the dormers are
  the ladder's own steps, so they are not in the body.
- **Walk-in proof**: door at z 0 in the area's frame; levels 20, 30, 40, 50 stood at z 19.3, 18.0, 19.1, 19.2
  after 2.5-3.1 s; console clean.

The Kitchen, the second landmark as bodies (`kitchen_set(era)`, 2026-11-18): five bodies and three switched pieces.

- **A part a level switches inside one era is its own small model**, not a second body: era 1's open truss
  (`KitchenTruss1`, levels 1-6), the plaster gable that closes it (`KitchenGable1`) and the chimney's upper stack
  (`KitchenStack1`, from level 8). The module places them under the same `features(level)` test it used for the parts.
- **The roof-line rule.** `b.gable` puts the slab's TOP on the line through (half width, wall height). Any timber
  whose end reaches that x with its top near the wall height stands out of the roof: tie beams past the corner
  posts, rafters' eave ends, a wall plate, a jetty beam, an eave band. The part module had the same flaw (its
  `TieBeam` was `HW * 2 + 1.2`); under a body it showed as strokes and dots on the roof. Every timber's eave end
  stays about half a stud under that line, and a ghosted SOLID beam is shortened in the module when `bodied`
  (`HW * 2 - 0.6`): a ghost is only 0.06 a face smaller, so it pokes out exactly where the old part did.
- **A ghosted solid stays visible**: the model must cover it everywhere. Where the model has a hole the old part
  had not (the plank panels of era 1's side bays), the stop is a new invisible box, not the old part.
- **An arch's ring starts inside the arch line**, or the ghosted wall behind it shows as a sliver along the curve.
- **A changed model is uploaded again by taking its entry out of `art/models/village_ids.json`**; unchanged ones
  are skipped, the config rows' ids are rewritten in place. Five models went up again in under a minute.
- **Bringing the four-side sheets back**: one chat can hold several pictures; take `main img` with
  `naturalWidth > 500` AND `alt` starting "Generated image", or an attached reference comes back as the sheet.
- **Play proof** (plot 1, cell -1 0, front wall at z -5, K 1.45): levels 1, 10, 20, 30, 40, 50 each walked from
  z -23 to z 7.2 in 2.6 s; the side wall stopped the character at x 19.1-19.4 (eras 1-2; a stove stood in the way
  at eras 3-5), the back wall from outside at z 20.6; console clean. The client's own clock stood at 17.1 while the
  server held 14.6: the day's values written in a `BindToRenderStep` at `Last + 5`, as for the Garden.
- 12724, 7564, 13108, 13804 and 7396 triangles for the five bodies; 136, 188 and 1024 for the three pieces.

The Garden's house, the third landmark as bodies (`garden_set(era)`, 2026-11-18): five bodies, five switched pieces.

- **The era clusters became shared moulds** (the owner's question: is each building drawn afresh, or put together
  from pieces already made?): `arch_at`, `ring_band`, `arch_wall`, `rafter_pair`, `cross_roof`, `barrel` sit
  above the Garden in `landmark_bodies.py` and take numbers only. The Garden's ten models were written, built and
  right in the game at the first upload but one (the glasshouse's aisle fronts had no glazing bars).
- **A cross gable over a main roof**: the main slope's courses are laid in three strips (two outer, one behind the
  cross gable starting higher: `tiled(..., a_from=...)`), the cross slopes are cut where they meet the main slope
  (`cut=lambda x: ...`); tiny triangles at the cross gable's eave feet and a small jag in the valley stay.
- **A roof a level raises is two models** (`GardenRoof3`, `GardenStorey3`), not one body an era: the body would
  have needed the roof at two heights.
- **`b.gable` needs no special case under a ghost**: its slabs, barge boards and ridge are trim; only the gable
  wedges stay, and a prism in the model covers them. A solid tie beam or collar longer than the model's is
  shortened `if bodied` (`hw * 2 - 0.2`, `hw - 1.6`).
- **The preview's `LEVELS`** set to 1, 8, 25, 40, 50 showed the open truss, the lean-to and the low roof in three
  shots; put back to 10, 20, 30, 40, 50 after.
- **Play proof on a forest cell** (plot 1, cell 1 1, K 2.6, front at z 18.5, back wall at z 44.5): the old test
  map's terrain stood 2 studs over the stage frame and rocks lay in the house. `Terrain:FillBlock` to Air, a test
  pad as the yard's ground, and the scenery hidden on the CLIENT (`workspace.World`: it is drawn there, a server
  change does not show). Then levels 10, 20, 30, 40, 50 each walked from z 6 to z 37.2, 1.04 up onto the floor;
  console clean. `GetPartBoundsInBox` did not find the scenery (it does not answer queries): walk the folder.
- 4188, 3332, 4288, 4528 and 3960 triangles for the five bodies; 112, 120, 484, 1048 and 2404 for the pieces.

**The Breeding House (2026-11-18)**, twelve models built from the shared moulds in one run with no build error:
- What worked: reading each helper of `Architecture.luau` first (solid parts stay as colliders and must be
  wrapped, the others vanish), lathes 0.04 wider than the module's solid cylinders, one model a switched part
  (truss, gable, lean-to, chimney, wing, low roof, storey).
- **What the Edit preview caught**: era 3's two storey windows with their flower boxes hung small in front of the
  arch, and era 5's columns, pediment ornaments and roof pipes stood small under a grown entablature.
  `Architecture.grow` takes a piece by its pivot against `SPLIT_Z` (19): those pivots stood at 17.6 to 19.0. The
  fault was older than the bodies. A list of the level's parts in front of the hall (name, position, size, in the
  level's frame) showed the drawn sizes at once; the split went to 17.4, behind the urns and statues at 17.1.
- A box hay bale grown 2.3 times read as a yellow block in the play shot: the kit's `HayBales_Stack` at 0.5.
- Play camera for a house 41 wide and up to 50 tall: `f * lookAt((56, 34, -46), (-2, 17, 28))`, field of view 50.
- `execute_luau` puts the camera type back after each call: unbind the shot's RenderStep and stop Play; the type
  set in the call does not stay.

**The Training Hall (2026-11-18)**, nineteen models (five bodies, fourteen switched pieces) from the shared moulds:
- **Two eras wore no body and nothing said so**: `bodied` asked the kit for `<body>_Roof`; bodies 3 and 5 have no
  roof field (their roof is its own switched model), so the module quietly built the old parts. Seen only because
  the preview's mesh count for those levels (16, 221) had not risen. Ask for a field every body has (`_Stone`).
- **The grow split again** (16.5, the hall's front at 17.4): the capital's whole portico, the lamp standards, urns,
  steel masts and shoulder lamps kept their drawn size. At 14 everything read right but the shield's swords, whose
  pivots stand at 13.9, 1 proud of the disc: they hung in the doorway at era 5 in the play shot. 13.5. A listing by
  name of one model's pieces (disc 21.7 up, blades 11.8 up) shows such a split at once.
- A tower at two heights is two models an era (`TrainingTower2`, `TrainingTall2`), the module picks by `f`.
- Play cameras for a hall 36 wide grown 1.9 times: eras 1-2 `f * lookAt((50, 32, -40), (-4, 16, 26))`, eras 3-5
  `f * lookAt((58, 38, -54), (-4, 19, 26))`, field of view 50.
- The walk proof ran on the server in the same call as the level switch (`_G.Walk`): five levels, five calls.

**The Dock (2026-11-18)**, twenty models (five bodies, six switched pieces, the lighthouse at its nine heights):
- **Three houses stood in one another in Play**: the Dock's stage folder is `PondStage`, and `_G.AreaShow` clears
  only `AreaStage`. A `_G.DockShow(level)` that destroys every `PondStage` child first; one `HouseFloor` counted.
- **The first walk went over grass at y -3.8**: I had worked the grown house's place out (z 34.7 to 60.2); listed
  in the area's frame its floor lies at z 68.7 to 94.2, the landing at 58.4 to 68.7, the front posts at x -19.8,
  -8.2, 4.2, 15.8. Read the floor part's position before walking or aiming; it costs one call.
- The client had anchored the character's root (the shot helper parks it): the server unanchors before `MoveTo`.
- The lighthouse is its own model at each height (`DockLight<era>`, `DockTall<era>` once grown), worn only when
  `grown >= 1`; its drum's ghost is 0.12 thinner in radius so the collider stays inside the mesh.
- A solid header longer than the body's roof is shortened when bodied (`hw * 2 - 0.2`), as on the other halls.
- The upload stopped once with `HttpError: Unknown` after six models; the same command again did the other fourteen.
- Play camera for the Dock with its lighthouse: `f * lookAt((-52, 30, -20), (8, 26, 82))`, field of view 50.
- ChatGPT pages: about 50 s of waits after `navigate` before any script; `browser_batch` holds 25 actions at
  most; a script call that times out at 45 s is tried again after 20 s.

**Refining the Granary against its four-side sheets (2026-11-18)**, the first building of section 3c:
- **Colours are measured, not guessed**: `python tools/map/sheet_colours.py <sheet> 16` lists the front view's
  colours. Each surface comes twice, lit and shaded; era 3's timber taken at its shaded tone (104, 58, 30) read
  almost black in the game, the middle of the two (140, 82, 42) reads as the sheet's.
- What the sheets drew and the bodies had not: era 1 thatch about twice as thick with a fat verge roll and a round
  door head; era 2 cream plaster, sage timber, GREEN window frames, a red brick door arch, pale plank silos with
  iron hoops; eras 2-3 an arched gable window, not a round one; era 4 grey iron (not navy), mint glass, a light
  stone foot; eras 4-5 windows lit warm (cold blue panes read as holes in marble and brick).
- **A field that stops sharing a colour splits its mesh** (era 2's surround left the beam's green): rebuild, add
  the new `<Body>_<Field>` row by hand with `mesh = 0` (the uploader only fills rows that exist), then upload. The
  uploader keeps the old ids of meshes whose content did not change.
- When a gable opening grows, look at what hangs in front of it from the play camera: the hoist's sack hung across
  the new arched window; the jib went up under the ridge with a short rope.
- **Play shots of the Granary**: stage module `PantryStages`, area `PantryL1`, cell (0, 1). The game's own level-1
  house is built loose in the area and `_G.AreaShow` does not clear it (two houses stood in one another at L20):
  destroy every child but `Floor`, `FloorEdge`, `Nature`, `SignPantry`, `UpgradePoint`, `AreaStage` once, in Play
  only. Camera `f * lookAt((-22, 40, -100), (0, 21, 12))`, field of view 50, frames every era; the day's Lighting
  values read in Edit and written on the client at `Last + 5`.

**Refining the Kitchen against its four-side sheets (2026-11-18)**, the second building of section 3c:
- Colours measured the same way (`sheet_colours.py`, the lit tone): eras 1 and 3 warm mid-brown timber, era 1 a
  pinkish cream plaster and a mauve-grey fieldstone chimney, era 2 a grey-green TEAL timber and frames (not sage),
  era 3 a pale warm grey stone storey, era 4 mint glass and a neutral grey iron lighter than black.
- **One roof an era is the whole village's**: the Granary's round had moved era 4's slate to (66, 108, 186) in its
  own module only, so the Granary stood alone. Every landmark module's era 4 `roof` and every `*_PAINT` in
  `landmark_bodies.py` changed together. A palette field the six share is grepped across all six before it moves.
- Shapes the sheets drew: a BROAD chimney stack standing 3 to 4 over the ridge (it stood 6.5 as a thin pipe: tiers
  1.2 times wider, `stack = 4`), the hamlet's thatch thick and shaggy (`thick + 0.25`, lip 0.62, a fat verge roll),
  and the lean-to over the table in the same straw: its own model `KitchenLean1` over the module's `LeanRoof` slab,
  which turns invisible and stays the collider (`piece(...)` returns nil before the upload, so the old rolls stay).
- **Glass over a dark hall**: Architecture's seeThrough 0.4 read NAVY in Play against the sheet's mint; 0.15 on the
  front glass only (`Tympanum` and `CanopyGlass` in Glass) reads mint. Changed for the whole model it hid the goo
  kettles' green, which keep 0.4.
- The uploader fills mesh ids but not sizes: every `ROW` the rebuild printed (roofs, chimneys and caps whose shape
  did not change too, their `at` moves with the stack) is copied by hand BEFORE the upload; a new row
  (`KitchenLean1_Roof`) is added with `mesh = 0`.
- **Edit preview of the Kitchen**: the tool builds it at x = 100 * i, z about 300 (front about 295), grown 1.45, not
  at the origin; found with a bounding-box query. Camera (120, 536, 236) to (96, 513, 305), 100 more in x a level.
- **Play shots of the Kitchen**: stage `KitchenStages`, area `KitchenL1`, cell (-1, 0); no loose house to clear.
  Camera `f * lookAt((-22, 35, -72), (-4, 14, 10))` with `f = plotAreaFacing(plot, -1, 0) * (0, 2, 0)`, field of
  view 50, the day's Lighting at `Last + 5`.
- **The Kitchen's era 2 against its sheet (2026-11-19)**: tiles as separate domed pieces in staggered courses read
  as the sheet's roof where a slab with grooves did not (`tile_slope`); the verge a band two tiles thick. The eave
  measured on the front view hung 3.2 (the side views draw 1.2): eave from a side view, verge from the front. The
  bigger cottage's play camera `f * lookAt((-36, 40, -98), (-6, 17, 12))`. Walk targets go through the area's growth
  (1.45 round (0, -5)): area = pivot + (x - pivot) * 1.45.

**Refining the Garden against its four-side sheets (2026-11-18)**, the third building of section 3c:
- Mostly colour again, and a colour change that keeps which fields share a colour needs NO rebuild and no upload
  (eras 2 to 5 here): only `LOOKS` and the mirrored `G_PAINT` move. Only era 1's thatch was a shape.
- **Iron in Metal under the sky**: (78, 78, 84) still read navy black in Play, (122, 122, 128) slate blue; a warm
  grey (128, 124, 120) with (104, 101, 98) for the darker pieces reads as the sheet's grey iron. Tuned LIVE in Play
  by recolouring the stage's parts that carry the old colour (one server call a try), then written into code. The
  Granary's (66, 72, 80) and the Kitchen's (72, 74, 78) era 4 iron are darker than this.
- **Barge boards in front of a thatch's end hide its tiers**: they went UNDER the straw (inside its end, below the
  slab), short enough not to poke out at the eaves. `thatch()`'s `thick` grows the slab DOWN from the roof line, so
  a thicker slab swallows whatever sits just under it (the lean-to kept 0.5, only its lip and roll grew).
- Glass walls and fans of era 4 at 0.15 see-through as the Kitchen's front glass (`GlassWall`, `Fan`), the goo
  tank kept at 0.4.
- **Edit preview of the Garden**: x = 100 * i, z about 308 (the area box 94 by 90), camera (x - 10, 532, 262) to
  (x + 18, 512, 326).
- **Play shots of the Garden**: stage `GardenStages`, area `GardenL1`, cell (1, 1). In the test place the cell is
  wild forest: on the server `Terrain:FillBlock(f * (0, 42, 0), (134, 80, 134), Air)`, on the client every part of
  `workspace.World.Scenery` and the area's `Nature` within 72 studs of the cell's centre hidden (Play only, never
  saved). The yard's ground then shows as grass, not the old shots' stud floor. Camera
  `f * lookAt((-34, 40, -46), (2, 17, 32))`, field of view 50, frames era 5's dome.

**Refining the Breeding House against its four-side sheets (2026-11-18)**, the fourth building of section 3c:
- Colour again first (`BreedingHouse.luau` `LOOKS`, mirrored in `B_PAINT`): era 1 orange-brown timber, a pink-cream
  plaster, a mauve fieldstone; era 2 coral beams and boards on pink-cream (the rose-pink read pale); era 3 a pink-grey
  stone storey and warm brown timber; era 4 mint glass and the Garden's warm grey iron (128, 124, 120) and (104, 101,
  98); era 5 a warm, faintly pink marble.
- **The thatched `gable_roof` is a mould** (`landmark_bodies.py`): its thatch is now 0.9 thick with each course 0.7
  proud, a fat ridge roll, the barge boards UNDER the straw's ends, as the Garden's round found. Three builders call
  it with `thatched=era == 1` (Breeding, and two more further down: the Training Hall's and the Dock's): those two
  take the new straw at their own next rebuild, which their rounds do anyway.
- The lean-to's straw: thicker and shaggier (0.6, 0.55 proud, roll 0.32), as the sheet draws it.

**Refining the Training Hall against its four-side sheets (2026-11-18)**, the fifth building of section 3c:
- Colour, and era 1's straw from the shared mould (only `TrainingBody1` rebuilt). Era 1 orange-brown planks (204,
  120, 62) and beams (150, 78, 34); era 2 a deep royal blue (66, 88, 206) under Wood reads as the sheet's (69, 79,
  175) (the old (70, 118, 224) read sky blue); era 3 the pink-grey stone (206, 186, 190) in Cobblestone; era 4 the
  Garden's warm grey iron reads dark slate there too, as the sheet's iron; era 5 the Breeding's warm marble.
- **Play shots of the Training Hall**: stage `TrainingStages`, area `TrainingL1`, cell (-1, -1); the test place's
  cell holds the stud yard (no terrain to clear for the house); camera `f * lookAt((52, 36, -44), (-6, 15, 34))`,
  field of view 50, frames the tower's flag at era 5.
- The uploader's "NOT IN CONFIG" list also names rows that stylua split over several lines: their ids are in place.

**Refining the Dock against its four-side sheets (2026-11-18)**, the sixth and last building of section 3c:
- The Training Hall's palette, field for field (`D_PAINT` beside `T_PAINT`), and era 1's straw from the shared mould
  (only `DockBody1` rebuilt). The lighthouse's white and red (`D_SAME`) are its own and did not move.
- **Play shots of the Dock**: area `FishingPondL1`, cell (-1, 1), stage module `DockStages` (its model is named
  `PondStage`, which `_G.AreaShow` does not clear): a server `_G.DockShow(level)` destroys `PondStage` and
  `AreaStage`, then `DockStages.build(area, L.plotAreaFacing(plot, -1, 1) * CFrame.new(0, 2, 0), level)`; camera
  `f * lookAt((-52, 30, -20), (8, 26, 82))`, field of view 50, frames the era-5 lighthouse's finial.
- **That shot skips the pond's growth**: `PondStages.grow(area, frame, level)` (run by the upgrade path) lowers the
  lawn round the pier and fills the water; without it the stilts and the plinth stand buried in flat lawn. For a
  shot that judges the ground, call `PondStages.grow` at the highest level first (its lobes stay once grown).

**Each landmark beside its four-side sheets (2026-11-18, `tools/map/landmark_sides.luau`)**, for the owner to mark
what is wrong in shape and place, not only colour (skill `landmark-build` §3c point 13):
- **A kit clone keeps the mesh's own name** ("MeshPart"), so a cut by name missed the Garden's fences: the preview
  kit's `find` tags the part with a `Piece` attribute and the cut reads `GetAttribute("Piece") or Name`.
- **The Dock spills past its house** (bank, boat, mooring posts, stilts under the lawn): a module that gives
  `footprint(level)` has every part outside it (+2 studs) cut, and the house's foot is the lowest corner of what is
  seen, wide flat floors left out, or the rows overlap.
- **One camera an era**: the four copies pivoted at their bottom centre, a slot as wide as the widest side + 8, the
  distance from the field of view 20 and the viewport's aspect; the grey wall behind must be big (1200 x 800) or
  the sky shows round it.
- **The crop of the shot** keeps the columns that are MOSTLY the wall's flat grey (within 14 of the top-centre
  pixel on more than 30% of the column) and hold something else; a lighter rule kept strips of sky. The sheet
  script fits the reference and the crop to one row height, five rows a building.

**Remodelling the Granary's era 1 from its four-side sheet (2026-11-18, `granary1`, `granary_silo1`)**: the owner
scored the refined Granary 40 of 100 where ChatGPT had said 80-90 ("chỉ được cái vỏ bên ngoài hơi giống thôi"):
the frame too thin, proportions off, the silo bare, the thatch rolled, his windows not used. What the remodel taught:
- **Read a piece on EVERY view of the sheet before changing it**, zoomed (`zoom.py` on each quarter): I cut the
  silo from six hoops and straps to four bare hoops from one view where the lean-to roof hid half of it, and the
  owner asked at once where the upright straps had gone and pointed at the rivet on every crossing. A detail he has
  seen built is never taken away without his note.
- **Small bright parts are their own mesh** (`GranarySilo1_Rivet`, painted 222 216 208 in Metal): rivets in the
  hoops' own mesh and colour vanished at play distance; 0.3 heads on the crossings and 0.2 round the hoops read.
- **Metal takes the sky's blue**: grey iron 96 96 104 read navy in the preview and lavender in Play; the sheet's
  warm grey needs 146 130 122.
- **His Meshy windows toned to the house** (`tools/map/tone_wood.py`): the logs were orange (98 39 6) beside
  timber posts (84 44 19); saturation and value x 0.8 and the hue 7 degrees redder put them at 91 45 20. His file
  stays as it is; the toned picture is a texture of its own (`MeshyWindowLog`), worn only by that window.
- **The preview's footprint cut ate the wall lanterns**: they hang 2.1 out of the grown front, the cut was 2; it is
  2.5 now. A piece that is made (a print proves it) but not in the preview is being cut, not missing.
- **One straw for the hamlet**: the golden thatch 238 172 60 went into all six modules' era 1 and every `*_PAINT`.
- After a Studio crash the test place came back as `StudioTest_AutoRecovery_0.rbxl`: used for the preview and the
  play test, never saved. White captures again meant a minimized window (`tools/studio_front.ps1 <title>`).

**Remodelling the Granary's era 2 from its four-side sheet (2026-11-18, `granary2`, `granary_silo2`)**:
- **An era that outgrows a shared builder gets its own**: era 2 (a two-storey wing with a pent roof and a cross roof,
  a porch on six posts, silos on a stilt frame, a catwalk on the ridge) left `granary(era)`, which still builds
  eras 3 to 5 unchanged; its `PAINT[2]` stays, `LOOK[2]` went.
- **Views that disagree**: the front and back drew the wing with gables to the front and back, the left view one
  great gable to the left. All three fit as a cross roof, so the model has them all; the silos stand along x as
  three views have them, not along z as the right one.
- **A slope through a wing**: the hall's left eave would have run through the wing's upper store; the slope is built
  in three z parts and the middle one starts inside the wing (`tiled`'s `a_from`).
- **`G.bar(m, p1, p2, w, t)`**: `w` is the depth OUT of the plane the bar lies in, `t` its width in it; swapped,
  the X braces stood out of the wall like fins.
- **Uploads need a Studio whose place is saved to Roblox**: in a local or empty place the uploader stops at
  "Scope 'asset:read' has not been granted". The running Studio's exe opens the owner's "Slime" with
  `-task EditPlace -placeId 118370379105805 -universeId 10775623623` and the test place with its file path, each in
  a window of its own (never `open_application`, which gives an empty Studio). Never saved.
- **Judge materials in Play**: in the flat sides light the silos' pale staves (251 212 145, WoodPlanks) looked
  right; in Play's daylight they read grey-brown beside the cream walls. Wood at 240 186 108 gave the sheet's golden
  tan. Sampled colours shift between two Play shots of the same frame (the place's own colour correction): compare
  the colour against its neighbours in ONE shot, not across shots.
- **Walk it**: the porch side's wall is solid in the part shell, the wing side's open into the hall, as the body
  draws them; a `WalkSpeed` of 0 (the shot setup) makes `MoveTo` stand still, so set it to 16 for the walk and back.

**Remodelling the Granary's era 3 from its four-side sheet (2026-11-19, `granary3`, `granary_silo3`, `granary_turret3`)**:
- **Stone drums need joints both ways**: the silos and the corner tower with course grooves only read as plain
  tubes beside the sheet's blocks. `block_joints(m, r, z0, h, rows, k)` lays a thin bead on every vertical joint,
  staggered half a block a course; with them the drums read as laid stone at the play camera.
- **A ridge roll's end over a hip**: the front gablet's ridge roll stopped where its slopes met the hip and its cap
  stood out of the hip as a dark fin. Run the roll on into the hip (to `(gtop + 0.55 - wall_h) / ph`, held under the
  hip's own end) so the cap is buried.
- **Measure the gablet against the hall**: the first one (gw 4.8, top 19) read low and narrow beside the sheet; at gw
  5.7 and top 20.1 its studs, collar and braces sit where drawn. Shoot the front alone, zoomed, beside the sheet's
  front before the other sides.
- **The sides preview cuts the far fixtures**: `landmark_sides.luau` drops every part more than 2.5 grown studs
  outside `Granary.footprint`, so the banners, flower boxes, lantern panes and the jib were missing there and in
  place in Play. Not a bug; judge them in the play shot.
- **A new field is a row first**: the silo's `Gold` band is a mesh of its own; its `ConfigMeshyKit` row went in
  before the upload, as the uploader fills only rows that exist.
- **Mixed lists and the type checker**: `{ {LEFT, 4.6}, {back, 5.5} }` was read as a list of Vector3s (66
  findings); records `{ n = LEFT, y = 4.6 }` pass.

**Remodelling the Granary's era 4 from its four-side sheet (2026-11-19, `granary4`, `granary_silo4`, `granary_pipes4`)**:
- **The walk test walks the GROWN house**: at level 40 the house stands 2.14 times its module size, so a wall at hw 12
  is at x 25.7 in the area's frame. The first walk "went through" the right wall: it had stopped inside it, at -24.5.
  Read the `Wall` parts' positions in the area's frame before choosing the walk's points.
- **Teleport above the paving**: at y 2 in `plotAreaFacing`'s frame the character starts under the yard's paving
  (about 3.4 up) and the first MoveTo goes nowhere; y 6 outside, y 8 inside on the plinth.
- **Pipes are one mesh**: the copper pipes from the silos' domes over the roof and down to the porch, ten part rods
  and elbows before, are one mesh of 2304 triangles (`pipe3`: each corner filleted by a short Bezier, rings carried
  along the path so they never twist; `collar` for the brass flanges), placed at `b.at(0, 0, 0)` like the body.
- **Rivets cost**: about 375 gold studs at 5 sides were 9380 triangles, the biggest share after the frame; one mesh
  each stays under the 20000 limit. Space them 1.2 apart, not closer.
- **A fixture in the way of the owner's piece moves**: the boiler's stack (level 37) stood across his `Window_Iron`
  in the left wall; it went behind the hall's back left corner instead of losing either.
- **A wing that changes material**: the glasshouse's wing becomes an all-glass conservatory, while the hall's brick
  reaches 10.4 and the wing is 8.8 tall: the wing gets its own storey list (glass from the floor), and its
  `b.timber` from `lowerH` is skipped (a negative height otherwise).
- **A detail the sheet has not stays**: the small corbelled turret at the front right corner (level 28) is not on
  the era-3 sheet; it is kept, as nothing the owner has seen is taken away without his note.

**Remodelling the Granary's era 5 from its four-side sheet (2026-11-19, `granary5`, `granary_silo5`)**:
- **Walk the ladder's features against the new body before wiring**: the tower moved to the front (z 6.5) and the
  house deepened to 22, so the small right dormer (at d x 0.22) and the wall dormer (at the tower) merged into one;
  the corner turret stood over a giant column, the pediment's corner and the wing's window. Each was moved (the
  dormers to the tower's front, the turrets to the back corners, the turret's window given a direction), none
  dropped. A first look at the Edit preview's right side found the merged dormers at once.
- **The Edit preview cuts the portico**: everything more than 2.5 studs before the front's footprint (z 0) goes,
  so the portico, the dock and the pedestals are not in `landmark_sides.luau`'s pictures; judge them in Play. I
  looked for missing parts first: list the names in the preview's model before suspecting the code.
- **Classical detail is cheap in triangles and quick from local moulds**: pilasters, round columns (lathed foot,
  tapered shaft, capital), entablatures with blocks under the cornice, pediments with raking bands, balustrades with
  lathed balusters, an arcade of round arches with rings and keystones: 30000 triangles for the whole hall, 2500 for a
  silo. Written once inside the era's builder, on the face coordinates `lbox` uses.
- **A round arch over the module's three straight cuts**: the module's opening (rise 0.36 of the width) lies outside
  a round arch of radius w/2 everywhere but the crown, so the body's arch hides the ghost wall's cut edges.
- **An empty `rows` list** (the owner's windows placed by hand) needs every `L.rows[1]` guarded, or the part
  fallback (no body) errors.

**Remodelling the Kitchen's era 1 from its four-side sheet (2026-11-19, `kitchen1`)**:
- **A plan the module never had**: the sheet's hall is 27.3 deep (the parts were 17.3) and its chimney stands up the
  left wall's back half. The era got its own plan fields (`Look.back`, `cx`, `cz`, the module-level `Z1`, `CX`, `CZ`
  gone) and its own collision under one flag (`hamlet`): the old part house's front, side walls and roof were
  skipped for it, as a ghost of the old plan stands where the new body has no wall (a ghost truss would have floated
  in the hall). Collision only where a player meets it; nothing up in the roof.
- **A stage's props at drawn numbers by a grown house**: KitchenStages put the dining table at `Kitchen.terrace`'s
  drawn x, unscaled, while the house grows 1.45: the table stood in the hall's right wall at every era. Grown now
  (`Architecture.grown`, the terrace's floor height times the scale).
- **A piece seen through the open front** reads in the light inside: the hearth in the floor's cobble (`Stone`)
  came out dark green, in the chimney's fieldstone (`Chimney`) warm. One word in the builder, a rebuild and an
  upload of the body alone.
- **The walk test found nothing wrong at once** because the collision was written from the builder's own numbers
  (corner posts 2.2 at hw-0.75, the half walls' 5.8 between the bay post and the corner post, the chimney's foot
  8.8 by 9.4 inside its 9.4 by 10): read them off the builder, never off the picture.
- **The footprint behind a deep straw roof**: a tree's pivot 2 studs past the verge put its crown in the straw; the
  footprint's back is the verge plus a crown.

**Remodelling the Kitchen's era 3 from its four-side sheet (2026-11-19, `kitchen3`, `KitchenTurret3`)**:
- **The triangle budget of a stone storey**: rows of `lbox` blocks (a chamfered box, 44 triangles) made the body 69480
  triangles (the lower walls 35116, the tower 18448). `pblock` chamfers only the face (a closed solid of 20) and the
  blocks grew a little (3.0 long, the plinth 3.2, the tower's 2.3 by 1.4): 36546 in all, under the mesh limit.
- **A ghost wall across a door**: the ghosts are solid, visible parts 0.12 inside the body; the back wall's ghost
  showed as pale stone in the plank doorway. Split the ghost round the door and shut it with a transparent box.
- **The blind recess for free**: before the front windows come (feature 13), the ghost front wall in the stone's
  colour reads as a recess behind the body's empty openings; a separate recess box sat hidden behind it.
- **A turret where the views agree**: first put on the middle of the tower's front face (one view); the front, left
  and back views all draw it on the outer front corner, so it went there, on corbels with a capped top (an open lat
  gave a negative volume).
- **Setting a level in Play**: `require` from `execute_luau` is a fresh copy of the module (`PlayerData.isReady`
  false, update refused). A Script parented to ServerScriptService for a few seconds runs in the game's own VM: it
  updates `areas.kitchen.level` and fires `VillageEvents.AreaLevelChanged`.
- **The walk test's frame**: one part's CFrame times its drawn offset is wrong when the area grows the house (1.45
  at the Kitchen); two parts of known drawn place (the back door box, the chimney's foot) give both the frame and the
  scale. The yard gate's `GateStop` boxes leave a 2-unit opening at x 0 and the stove stands behind it: walk in at
  the middle, then round the stove.
- **Tight joints (the owner's note, the same day)**: he sent three close-ups of the gable: posts running past the
  rafters, braces stopping short, square ends overhanging; and asked for a rivet on every joint. `member` (a strip
  in a face clipped by lines) fixes the ends; the first close-up after it still showed two things a full-house
  shot hides: a corner post split in halves cut to two different roof lines left a notch of plaster, and the nave's
  last tiles stop short of the wall line so a gap showed over the barge's end (grown up with `plate`). Two rivets on
  the same spot (a post's top rivet and a rail's crossing rivet) read as one bitten head. The dormers' rafters were
  square `G.bar`s meeting at the apex (a notch on top) with square tails poking out under the eave: mitred and cut
  plumb now. Look at each joint at about 50 studs straight on in the sides preview, the four sides in turn.
- **Beams and diagonals, his second round (approved as the standard: landmark-build item 22)**: four more close-ups:
  a corner's beam stopping short of the post and the diagonal stopping short of the beam (front right, back wing
  side), a missing post at the left room's front corner, and the jetty beam stopping on the plaster short of the great
  arch. The beam to the arch went through three tries: cut to the voussoirs' curve it threw a spike (Roblox fans a
  face from its FIRST vertex and `G.prism`'s back face from its LAST; the outline began on the curve), then a square
  end laid over the arch's shoulder; shown both, he chose the pointed end along the curve. The spike went once the
  outline started and ended at the far corners. Ask with a picture when two honest answers exist; it cost one upload.
- **Plain windows where an arch reads wrong**: inside a square timber frame (the back gable's panel, the dormers) he
  wanted square or round windows. `tools/blender/window_framed.py` makes `Window_Square` and `Window_Round` in the
  era's timber, with glass and outlines merged into `meshy/panes.json`, so they open like the owner's Meshy windows.
  A window in a dormer whose cheek the hall's roof crosses stays `STILL SHUT` from inside (the roof at 0.01 depth):
  a design clash, not a bad cut; from outside it is see-through.
- **Daylight in Play**: `Lighting.ClockTime` set once is overwritten by the game's day cycle; set it every frame
  in the client's camera binding (`BindToRenderStep`) for the shot.

**Remodelling the Garden's era 1 from its four-side sheet (2026-11-19, `garden_set` era 1, `docs/areas/village-v2/garden-remodel.md`)**:
- **Measured, then laid over**: every height and width was read on `tools/map/sheet_grid.py` crops (labels in the
  sheet's own pixels), then the quarter was laid half over the Blender elevation at the same studs, ground and
  middle (`tools/map/sheet_compare.py`; the `_front/_back/_left/_right.png` renders), and fitted until the outlines
  met in the blend. Compare the RIGHT render: the first front overlay used `_back.png`.
- **A beehive roof is tiers, each swelling**: four straw tiers (feet 5.05 / 7.35 / 8.83 / 10.21) fitted by `straw_tier`
  with an exponent to each tier's drawn outline, so each one bellies out and turns in, the next tier's fringe 0.2-0.4
  proud of the one below.
- **Ghosts are seen**: `b.ghost` keeps SHELL boxes as visible parts 0.12 smaller (no shadow). A king post and collar
  ghost poked through the straw, the gable ghost's full rise stood out of the thatch, a back wall ghost as thick as the
  frame covered the plank door from inside, and a "HalfWall" outside SHELL showed whole. Every ghost now sits inside
  the body (front post and pad, half walls, side walls, a back wall as thin as the door, the tie beam, gable walls at a
  rise of 2.6); the truss's king post and collar have none. Walk in once and look back at each wall.
- **The open truss is never cut**: `window_cut.py` holed the truss king post with the front gable window's cutter (the
  window comes at the gable's level, the truss stands before it). `cut()` skips every "Truss" piece.
- **A lean-to under a tier, clear of a window**: its head first ran across the right wall's window; it sits under the
  first tier's fringe at 5.5 now. Read every wall window against every add-on's roof on the side overlay.
- **The interior keeps a door clear**: `interior(half, zBack, y, lightY, door)` lays shelves, bench, pots and the tool
  board in the walls' length less a door gap (the back's plank door, 1.5); other eras pass nothing.
- **The play test**: the house sits at world (-412.7, base 2.0, -5732.6), scale 2.6, its front to +z and the lean-to on
  +x; truss for levels 1-6, the gable from 7, the lean-to from 8. Set a level from the Server with
  `ServerStorage.VillageEvents.AreaLevelChanged:Fire(player, "garden", level)`; shoot with a scriptable camera on
  RenderStepped (`_G.ShotCF`).

**The Garden's era 1: rivets and corners, three tries (2026-11-19, `garden_set` era 1; landmark-build item 24)**:
- **Wrong 1, gold studs where they looked nice**: gold rivets off the joints, two posts at a corner (one a wall),
  several rivets at one spot. The owner: dark iron as on the Granary, a rivet only where timbers meet, one at a spot,
  braces truly meeting their posts and beams, ONE post a corner shared by both walls.
- **Wrong 2, the rivet on the seam**: I put each rivet on the line where the two timbers touch (the brace's end on the
  post's edge). He: "đinh gắn ở vị trí giao nhau ở giữa chứ không phải ở chỗ 2 thanh chạm vào nhau". A rivet on a seam
  sits half on each timber and reads as loose.
- **Wrong 3 (caught before building), the diagonal's axis run on**: extending a shallow diagonal's middle line to the
  running timber's middle line lands far along it (a strut foot under a stud). Project straight across instead.
- **Right (he: "ok, đúng thế")**: each joint has a timber that RUNS ON (post, beam, rail, tie) and one that STOPS on
  it. The rivet sits on the running timber's middle line, straight across from where the stopping timber's middle line
  meets it: the middle of the crossing. Two timbers crossing square: where their middle lines cross. Two joints at one
  spot (a knee brace's head and a rafter's foot on the tie; a rail and a brace foot on a corner post) share ONE rivet
  between them. Rivets in the era's `Iron` slot (`IRON`, the Granary's colour), at the timber's face (G1F 0.2).
- **Fittings off the rivets**: the porch lantern hid the post's two rivets; it hangs between them now (FLOOR + 3.24,
  scale 0.9). Before a build, list every rivet of a face with its (u, v) and look for coincident pairs and anything
  that covers one.
- **Work by the joint's logic, the Granary's era 1 as the model**: I lost two rounds placing rivets by eye. Reason
  per joint (which timber runs, which stops, where the middle lines are), write the numbers, then build once.
- **Wrong 4, right places but too many and too small**: a rivet on every joint gave 18 on a front a third of the
  Granary's, and the heads (r 0.09 at the Garden's 2.6) read as dots beside the Granary's. He: "nhà vườn đang gắn quá
  nhiều đinh", "có chung kiểu đinh tán", then he circled what to take out (every one on the corner posts, the half
  wall's posts and the tie beam's ends). Kept: the gables' six. The fix that stays: the rivet audit
  (`landmark_bodies.ps1 -Audit`, landmark-build item 24) measures every face against the Granary's era 1 (104 to 216
  square studs a head, 0.31 to 0.37 in the game, iron) before a build; its first run found the Kitchen's era 1 with
  pink heads of 0.13 to 0.25, nine doubled spots and a front twice as dense, and no rivets at all on the Breeding
  House, the Training Hall and the Dock.

**The owner's fences and gates round the yards (2026-11-18, `src/server/YardKit.luau`)**:
- **Where a section's posts stand**: a fence GLB with the half turn has its +x end at the section's START in the
  game. A section with its start post cut (`tools/blender/fence_open.py`, `<key>_open.glb`) keeps one post at its
  end, so a run of open sections has no post at its start and every corner gets one from the run that ENDS there.
- **A gate carries its own end posts**: the gate models have short wings with a post at about +-(half - 0.45); the
  run that ends at a gate ends with the section without posts (`<key>_bare.glb`, both cut), and the run that starts
  there needs nothing. Meeting the fence at the pier's middle (`YardKit.pier`) gave a double post: undone.
- **Looking +z, screen right is world -x**: I put the bare section FIRST once because I read the shot as world +x.
  Before "fixing a side" from a picture, print which end of the run is where.
- **A cut GLB's bounds shrink**: a bare section has no posts, so its box is shorter and LOWER than the full one; its
  config size and `at` come from its own GLB bounds times the full section's (size Y / mesh Y), or it is stretched
  to post height.
- A mottled, patchy texture on a fresh piece in the Edit preview is a texture still loading: shoot again.
- **The test place's old map buries a yard's fence**: its terrain stands at y about 4.1 over the yard floors (top
  2.4). In Play only: `Terrain:FillBlock(CFrame.new(x, 6, z), (88, 12, 88), Air)` and a temporary 96 x 1 x 96 Grass
  part "ShotLawn" with its top at 2.0. FillBlock from 2.1 and `WriteVoxels` at occupancy 0.55 did NOT lower it.
- Banners hung on a gate's piers stand ABOVE the gate model's flower boxes (Breeding 4.2 over the floor, Garden 3.3
  for the Meshy banner, Training 4.3).
- `upload_village_pieces.js` now walks `art/models/village_props/<sheet>/<piece>.glb` too: one prop a file, named
  `Prop<Piece>` (fence_rail_bare -> `PropFenceRailBare`), its picture `MeshyProp<Piece>`; a key already in
  `village_ids.json` is skipped, so a changed file is taken out of it first.
- The Kitchen's `GateArch` asks `tiers[5]` = era + 1 at an era's last level, so level 30 already wears the
  slime-tech gate: the ladder's rule (the era's last level shows the next step), kept.

### Windows seen through (2026-11-19, the owner's Meshy windows on the Granary and the Kitchen)

- A body cut in Blender and a wall of parts cut in the game must agree on every window: the game decides
  (`b.finish()`), writes what it opened (`window_openings.luau` -> `openings.json`), Blender cuts exactly those. A count
  of open against dark glass per era in Play, equal to the file's, proves the two agree.
- An exact boolean leaves a face that lies on the cutter's own face: the era-3 stone storey's blocks stand proud of
  the wall by the glass's depth, so two windows kept their stone until the cut started 0.3 in front of the glass. Prove
  every cut with a ray through the opened window (`STILL SHUT`), not by the boolean's report.
- What shuts a window is a mass over the middle of its opening, not anything that touches it: a loft floor reaching
  0.07 over the top of five wing windows left them dark (and their cut wall showing through dark glass).
- Meshy's own texture lights the pane's rim and the sill: faces round the opening take the UV of the nearest
  frame face; the sill's top is the frame's wood lit by the sun and stays.
- Studio's play camera: a glass part's LookVector points INTO the house (the kit's half turn), so the outside camera is
  `glass.Position - LookVector * d`.
- A module with no `b.finish()` opens nothing: the preview counts every window dark ("Breeding1: 0 open, 12 dark",
  2026-11-19). The Breeding House, the Training Hall and the Dock were written before it; each needs it as the last line
  of `raise` before its windows are read. `window_openings.luau` keys by the body's first word (`Breeding1`, as
  `window_cut` reads `BreedingBody1`), and `merge_openings.py` takes only the remodelled era into `openings.json`.

### One straw for the era (2026-11-19, all six houses' era 1; landmark-build item 26)

- Wrong: three kinds of thatch in one era (sawtooth `thatch()` courses on the Granary and Kitchen, thin tiers on the
  Garden, fat tiers of 2.0 and 2.2 bulge elsewhere); the owner saw it at once. Also wrong, the first try at one
  kind: a 6-point section and a step in MODULE units (the Breeding's tiers became flat folded slabs, and the tufts
  still differed by HouseScale between houses).
- Right: `STRAW` with the tuft in game studs (module step = tuft / scale), an 8-point section, p >= 1.3 on steep
  roofs. The straw fell from 5.5-9.6k triangles a house to 1.8-3.4k (`review/straw-era1-*-play.jpg`).

### Timbers by rank (2026-11-19, the Breeding House's era 1; landmark-build item 25)

- Wrong: every timber's face flush at one depth (the era-1 "flush" standard read too far). The owner, on the open
  truss: "những thanh xà ngang, dọc hay chéo đều có cùng một độ dày giống nhau là sai ... trông nó quá phẳng". Flush is
  for joints (no gap, no end past), never for faces.
- Right: `RANK_FACE` in `landmark_bodies.py`, main 1.0 (ties, plates, sills, rafters: proudest and widest), rail 0.8,
  post 0.62 (posts, studs, king posts; about 0.75 of the main's width), brace 0.32 (braces, struts; about 0.55 wide).
  The Breeding House's era 1: faces 0.32 / 0.26 / 0.2 / 0.1 out of the wall, studs 0.55 to 0.7 wide, braces 0.34 to
  0.4, against a tie 0.75 tall and rafters 0.8; a rivet on the face of its own timber (the king post's lower). Seen
  in Play from three quarters (`review/breeding-era1-ranks-*-play.jpg`): straight on the steps hide.
- Adding the ranks to a finished house (the Granary, Kitchen, Garden era 1): keep the posts where they are, take the
  main as the posts' face / 0.62 and let the horizontals grow outward. Nothing in the outline or the joints moves;
  the rivet audit stayed ok and no window shut (`review/*-era1-ranks-*-play.jpg`).

### Whole small buildings from Blender (2026-11-17, the garden's tool stores, tools/blender/granary_pieces.py)

The owner, looking at a part-built yard beside ChatGPT's picture: "why is what you build not as beautiful as the
picture?", then "Blender models better than Roblox parts, why don't you use it?". He is right; parts had been my
convenience (no upload, hollow shells, pieces a level). What the two stores showed:

- A building nobody walks into is ONE Blender piece: every edge chamfered (`cbox`), real arches (`arch_band`,
  `arch_slab`), lathe-turned columns and finials (`lat`), rivets, mullions, tile courses. 3300-4000 triangles for a
  10 x 8 x 9 store, against the flat boxes parts give.
- One mesh object a MATERIAL, not a part of the building (`ToolStoreTech_Frame`, `_Glass`, `_Roof`, `_Gold`...):
  the game paints each with the era's colour and a real material (Metal, Glass, Brick, Marble, the era's roof), so
  light does the shading and the store matches the houses beside it with no texture. Nine objects were not too many.
- Blender +Y is the front; a lantern "left of the door as one faces it" is at +X. Check left and right against the
  reference before the upload: the first build had lantern and pipe mirrored.
- `PIECES_ONLY=Name,Name` builds only those pieces (the others' files and rows in `pieces.json` stay); the render of
  a building is taken from its door's side (`FRONT`).
- The rows go into `Config.LibraryKit.Props` with `mesh = 0` BEFORE the upload; `upload_village_pieces.js` then
  fills the ids. The game side is twenty lines: `Garden.toolStore` (a table of mesh, colour, material; `b.mesh` at
  one CFrame; one invisible box to collide).
- Glass at 0.2 see-through showed an empty room: 0.05. Roof tile courses with a lip under 0.25 do not read.
- Scripted Blender suits regular shapes. Sculpted ones (statues, vines, laurels with real leaves) are still the
  owner's Meshy; my laurel of flat diamonds is the weakest part of the marble store.

The second round (the owner: "not much like it yet, improve once more"; after it: "dựng hình tốt đấy", so this
list is the standard for every Blender building), what closed the gap:

- MEASURE the picture before modelling: at the footprint's width read off the plinth, the brick foot, the eave, the
  roof's cap, the finial, the door's top and each opening's share of the front. The first stores were a third too
  low and had a symmetric front the picture does not have.
- Joints are geometry: stone blocks and plinth blocks are bevelled pillows (`pillow`, `tiles`, `block_run`), roof
  tiles are stepped courses of separate big tiles clipped at the hips (`tile_roof`). A flat wall with a material
  never reads as blocks. About 6000-7000 triangles a store.
- What stands on a roof (a lunette, a pediment) stands at the EAVE'S edge or in front of it: a stud further back
  the slope hides its foot, and from the player's height its ornament too. Blender's render from above hid this
  twice; it showed at once in the play test. A hip roof that stops inside its cornice leaves the edge to the gold.
- Doors go down to the ground through a gap in the plinth.
- Small fixtures are the kit's, not modelled again (the owner: "we already have lamp props, use them"): the steel
  store's lantern is `WallLantern_Iron`, hung by the game at a point the Blender script names in a comment.
- Colour is tuned LIVE in the play test, then written into code: Metal takes the sky's blue and darkens in shade
  (a charcoal frame needs a warm mid grey, 132 124 118); Marble greys a pale colour (pink-cream needs 255 220 200);
  Glass shifts toward cyan (emerald needs 40 205 125).

### The village's farm, cottages, water tower and fruit trees (2026-11-24, VillageFarm.luau)

- A new small building (the keepers' cottages, the water tower) is built with the landmarks' OWN Blender builders,
  imported from `landmark_bodies.py`, never a new structure of its own: the owner asked "tại sao không xây với cấu trúc
  giống như những công trình cũ" after the first cottages. `hamlet_cottage.py` and `village_watertower.py` are the
  pattern (a MAP of landmark slots to PAINT names per era, the front-centre pivot, rows to a `*_rows.txt`).
- A field is growing plants (carrot tops sunk half in the bed, cabbage heads), never fruit lying on soil ("sao lại có
  quả cà chua nằm trên đất").
- Tree crowns: a ball of ~100 spiky faceted leaf lumps reads as a hedgehog from the game camera ("tán lá hơi xấu").
  What he approved: 13 smooth puffy clumps (a 10 x 4 lathed blob each, squashed, jittered, smoothing angle 68), the
  lower ones Leaf2, each era's layout seeded differently; ONE trunk for every era (the era-1 gnarled one with its root
  flare, "đẹp nhất"), scaled to its pot; fruit spread EVENLY over the crown surface (a Fibonacci spread snapped onto
  the nearest clump, about 16), not only at the lower edges. A prop pole under a branch reads as a stray stick: none.
  Reference sheet first (`fruittree-ref-sheet.jpg`), two to three rounds of previews, then the owner's yes.
- The owner approves a new or rebuilt model from its previews BEFORE it goes into the game ("dựng xong thì để tôi
  duyệt trước khi cho vào game nhé"); his reference sheets the same, before building.
- A Blender piece's ids are re-uploaded by taking its entries out of `art/models/village_ids.json`; the upload script
  sometimes fails to open that file ("unknown error, open"): run it again, it carries on.
- ChatGPT pictures: the built-in pane was signed out; the owner's Chrome (claude-in-chrome) works, images back
  through a canvas to `receive.html`.

### The fair's props redrawn in Blender (2026-11-24, village_fair.py, fair_carts.py, fair_veg.py)

- Redrawing old Meshy props "like the old model": import the old GLB itself (`art/models/village_props/...`) next to
  the new one and render both from front, side, the game's 3/4 and top (`fair_carts_vs.py`); measure the old mesh, do
  not judge from a picture of it. The owner pointed this out after a round built from his screenshot alone.
- Copy what the old model got right, never its faults: the old carts' shafts were skewed, so they were rebuilt straight.
- Vegetables and fruit: each kind its own small model at real size (pumpkin 29 cm, cabbage 22, tomato 8, apple 7.6),
  then laid in a REAL box with sides on the cart (never loose on a flat deck), packed by kind like a greengrocer's,
  full-detail pieces on top and cheap copies under them. At real size a cart needs 40-80 pieces to look full.
- The old Meshy loads were 2-3 times real size; real size reads lower but fuller, and the owner accepted it.
- Many-material Blender pieces with their own colours: rows with a `colour` in `ConfigFairKit.luau`; `LibraryKit`
  builds the whole `<Key>` model from its `<Key>_<Slot>` meshes, so `place()` takes it by name like any kit model.
  ConfigLibraryKit is near Studio's 200k script limit: new row sets go in a file of their own.
- The uploader's row pattern must allow stylua's wrapped rows (`{` and `mesh =` on their own lines); 19 ids were lost
  the first time.
- A slot taken over by a later era's stall can hide an era's own piece: the goo vending machine hid the royal cart.
  Check every era's special piece actually shows at its era.

### The village's decoration re-arranged (2026-11-25, VillageGreenery.luau, the owner: 3 rounds, no plastic)

- Plants from the big world's own family (WildKit: Yasu trees with their leaf maps, Quaternius bushes and flower
  clumps, warm rocks), never LibraryKit's untextured trees: one family reads as one place, and they carry their own
  SurfaceAppearance, so they are never shiny plastic.
- Set by purpose, not scattered: shade trees along the ring road's outside, little beds (a bush, a flower clump either
  side) inside it, "islands" (a small tree, 3 bushes, 4 clumps) on the lawns, groves (3 trees, bushes, flowers, a rock)
  on open land. Single plants one by one read as weeds; a lone purple spike was dropped.
- Fixed-angle spots (an island midway in each gap between paths) all fell on the nooks and garden pieces already set
  in those gaps: sample a fine grid in a shuffled order and keep what `free()` allows.
- The ring road's outside is mostly taken by the civic houses' zones (one square each, 57 studs) and the fair: the
  boulevard grew 3 trees; groves allowed from 70 out on a 6-stud grid filled the gaps instead.
- Size flower clumps by HEIGHT (0.5-0.8 m): sized by width they stood 1-1.5 m. A stretched tree (YasuTree03) spread
  17 m over 9 m: dropped.
- Untextured village parts on Plastic take a material from their colour (`Matte.byColour`: pale plaster, grey concrete,
  brown wood, green grass); the stud-look floors keep theirs.
- Seats face what they serve in straight rows (two rows of two benches square to the stage); a cream "worn clearing"
  of flat discs read as cut card and went.
- The lamp models' arm is their local -X: turn them so -X points at the path, then check one from the side.

## Bringing a built map into the game

- 2026-10-23. A map went into the game as files, no Studio at build time: in Studio, `CopyRegion` in 128-cell blocks
  full height into a folder, a `Base` CFrame, save; then Lune writes TerrainRegions (with a `Corner` attribute) and
  models into `assets/`. Rojo keeps a TerrainRegion's `SmoothGrid`; the server pastes it with `PasteRegion` (corner in
  CELLS). 16 regions + 7,650 instances = 1.4 MB. Lune can set `Model.WorldPivot`.
- A map that goes under its own ground must be LIFTED in the game: parts below `FallenPartsDestroyHeight` (-120 in the
  previous game) are destroyed.
- In Lune, `folder.Terrain` on an instance named like a service member fails: use `FindFirstChild`.
- Measure a kit model before trusting its name: the kit LanternPost is a 4-stud wall lantern, so placed as a street
  lamp it read as a garden stake. Street lamps stand 8-9 studs with a head 1.5-2 across; build them from parts.
- Flat green slabs on a wall read as holes or paint, not ivy: build vines as chains of leaf clumps climbing from the
  ground, thinning as they rise. Flowers on bare soil read as candy: sit each in a round leafy clump.
- A flat disc on the lawn looks unfinished: give a gathering spot an uneven worn edge, a few stones, something at its
  open side (a notice board, a stage) and its own edge each era, so the upgrade shows in its shape, not only colour.
- A prop the owner will look at closely is a generated model, not parts: parts read as plain boxes beside the
  greenhouse vegetables. Generate 2-3 at a time, lay them out on a stand away from the map and shoot each from the
  front and the side before using it; about a third come out wrong (a closed gazebo, a tilted lamp, a lamp like a
  table) and are generated again with plainer words ("straight vertical", "open on all sides", "no walls").
- A lamp that looks tilted in one shot may only be seen at an angle: check from a second side before turning it.
- Every bench needs a reason: facing a view (the fountain), a stage or a table, with its lamp and a pot beside it.
  A row of benches along every path reads as random. One of each garden piece, never two of a kind side by side.
- A level step's additions must stay in later eras (has(step) = era > 1 or s >= step), or a new era's first level
  loses the market and the benches the level before had.
- generate_mesh cannot make flat things (an ivy panel, a vine on a wall, stepping stones): it returns a lump, a bush or
  a tiny tree. Generate the small piece it does well (one ivy leaf) and compose the flat thing in code from clones of
  that one mesh (a wandering stem, leaves in pairs, smaller as it climbs).
- A shelter (gazebo) is a place of its own: the table goes on open lawn beside it, not inside (the owner).
- Spread props through the whole village, not in rows at the entrance; small plants on paving move to free lawn.
- Before placing a street of stalls, measure how far the green runs before the next area's box: the pantry yard cut
  the market short at the last era.
- generate_mesh failed every incubator base (a cone, a tilted barrel, a plain bowl): a round machine that must hold a
  glass dome over an egg is better built from parts with care (feet, ribbed body, a front panel with porthole, dial
  and buttons, a dome held by curved ribs, a lamp cap and handle), styled per tier; small icons (emblems) are what
  the generator does well.
- 2026-10-28. The owner's quality bar for props is the greenhouse vegetables; how to meet it, and where each prop may
  stand, is the skill `prop-craft`. In short: generated models for solid objects (a third fail: check two sides),
  flat things composed from one generated piece, machines and wall fixtures built from parts with care; every prop with
  a reason, spread over the area, one of a kind, mounted things centred and even; export the kit after his Ctrl+S.
- 2026-10-28. The owner often plays in the same Studio: generate_mesh fails in Play ("only from the server"), so stop
  Play only after watching his character stand still 20-40 s, and write code while he plays.
- 2026-11-05 (the Arena, `tools/map/build_arena.luau`, `check_arena.luau`). An MCP `run` script cannot always `require` the
  shared Config/Layout ("Capabilities property: Network"): wrap it in `pcall` and keep the few numbers (GroundY, the market
  frame) as fallbacks. `run` prints only what the script returns, never `print`. `shot` works on a Studio you open yourself
  with `Start-Process` on the .rbxlx.
- 2026-11-05. `generate_mesh` for a gold crown came back peach and jagged (two tries, one failed outright). A flat symbol
  that must be a clean gold is quicker and truer from parts: a block band, three wedge-pair points with ball tips, a ball
  gem. Take a bad generated model OUT of the kit again, and do not index it.
- 2026-11-05. The kit's `CrownCrest` is the VIP's purple shield: never reuse it as "a crown".
- 2026-11-05. A white sticker plaque round a transparent emblem decal looks pasted on: make the plaque the colour of what it
  hangs on (blue on a blue banner, cream on the cream lintel). `Config.Ui.Icons.arena` (shield, crown, swords) works as a
  Decal id for the Arena's emblem until the slime-face crest exists.
- 2026-11-05. Neon over-brightens: a (96,178,255) glow read cyan and (255,150,112) read yellow from far. Pick the glow
  colour 40-60 darker and more saturated than the painting ((36,96,255) blue, (255,84,60) orange).
- 2026-11-05. Lilac ambient greys cream: use a warmer cream ((255,238,196) / (244,224,178)) and a more saturated sand
  ((230,188,118)) than the painting's own values, and judge from a shot, not from the numbers.
- 2026-11-05. A round pit from studs: a stack of 2-stud-thick rows of one block each, clipped to the circle, keeps the
  Roblox stud look (a cylinder cannot take studs). Ring pieces (stands, rim) as blocks laid tangent with their length from
  `2*r*tan(dA/2)`.
- 2026-11-05. A check that walks a 3-wide body needs a margin: the free circle of a 30-stud pit is radius 28 for the body's
  centre, else it reports the rim. Measure "how far out" from the 8 corners of each part (a long fence rail's half-length
  added to its centre overshoots by tens of studs).
- 2026-11-05. The flat floor behind the Market is only 690 studs across and hills rise at once: a 110 x 130 stud site fits
  only in the lane between the Market and plot 1, and plot 1's edge (a rotated square) must be kept 25 studs from every item.
- 2026-11-05. The Edit tool fails on multi-line `old_string` in the .luau builders (CRLF line ends): replace one line at a time.
- 2026-11-05 (the Arena SCENE, `tools/map/build_arena_stage.luau` -> `assets/ArenaStage.rbxm`, 6 rounds). One Luau file that
  runs in BOTH Studio (`run ... Edit`: model into ReplicatedStorage + a preview at the game's Origin) and Lune (`lune run`
  from the repo root: writes the .rbxm with `roblox.serializeModel`) keeps the scene in git and the Rojo build; detect Lune
  with `pcall(require, "@lune/roblox")`, shadow the Studio globals, avoid `Random` (use an LCG) and `PivotTo`.
- The camera is composed FIRST, then the set: a gate that the camera looks over must be LOWER than the ray from the camera
  to the near edge of what is behind it (camera y 26, 22 studs behind a gate: gate + shield top <= about 13 to show the
  near team circle). Round 1 had a tall pedestal and shield (18 high) that hid the crest; round 4 cut it to 13.
- A foreground that is not in frame is wasted: at 22 degrees down and FOV 70 the bottom edge is 57 degrees down, so with the
  camera 26 up everything nearer than 17 studs is off screen. Put the front-row spectators and the player's stand-in at
  13-18 studs from the camera, not under it, and drop a raised deck that only hides the gate's tunnel.
- A Decal on a Top face reads with its top toward -Z of the part; turn the part half a turn (Angles(0, PI, 0)) when the
  picture must read from the +Z side. Check the plan shot for crest and circle direction (crown toward the far gate).
- A Decal draws on a part with Transparency 1, and `Decal.Color3` multiplies: it can darken or cool a picture, not turn
  orange into tan. Darken with a bluish tint (170,190,255) plus alpha 0.15 so the sand shows through.
- Spectators from two Balls (body, tip) and a face Decal beat a 2400-triangle skinned slime: 344 of them are about 1,000
  parts. Give each Model a PrimaryPart (the body) so the client can hop it.
- Plain cream walls with arch openings look empty without a trim: blue pilasters with caps at each bay, a blue band and a
  45-degree chamfer diamond (2.4 stud) at each opening corner read as an arch from the camera for 5 parts a bay.
- Flames (`ParticleEmitter`) do not show in an Edit-mode `shot`; judge them in Play or trust the village's known recipe, and
  keep a Neon disc in the bowl so the brazier still reads lit.
- The ground under a floating stage must be built into the stage (a big cylinder 46 below plus low Ball hills): at the
  game's Origin (y 500) there is nothing below. A saturated lime ground overexposes under Brightness 2.6: use (92,154,68).
- (rounds 7-8) The owner wants the game's REAL slimes as spectators, never a two-ball stand-in: the scene holds invisible
  `Spot` parts and the client clones SlimeLook bodies onto them a few a frame (139 seats -> 127 with bay posts). Fire
  (`fire_main`) against a bright sky: LightEmission 1 washes white, 0.35 reads as grey smoke, 0.55 with deep orange/red reads
  as flame. A client copy of a scene must `PreloadAsync` its Decals when it is made, or the pictures pop in after the fade.
  Gold caps on a foreground block at the frame's edge read as bare yellow boxes: give them the gate's own colour.
- 2026-11-05 (the Arena DETAIL pass, 5 rounds, 1,426 -> 3,743 parts). Stone that reads as built, cheaply: a core block in a dark
  mortar colour and, 0.15 proud of it, offset course blocks in three creams with a 0.14 gap between them, so the core shows
  as mortar lines (one `courses(F, x0, x1, y0, y1, rowH, blockW)` helper on a face frame whose -Z points at the viewer).
- A round arch from parts without unions: n voussoirs (blocks tangent at the middle radius, every other one 0.05 prouder so
  their overlapping ends do not flicker, the middle one a gold keystone) plus 4 stepped spandrel slices kept outside the
  ring's MIDDLE circle (outside the inner circle leaves slivers; inside it cuts the opening). Two rings (gold in orange) make
  the gate's layered frame; a portcullis follows the arch with bar tops at ys + sqrt(R^2 - x^2).
- An X lattice is one crossed pair of thin bars a cell (the pair 0.04 apart in depth); about 2.5-3.4 studs a cell reads
  from 100 studs. Light-blue panel + blue bars for rails, bare cream bars for a balustrade over a red back.
- Roblox Ball parts are ALWAYS spheres of the smallest size: a "6 x 1.9 x 0.7 swag ball" is a 0.7 dot. Swags = a disc (a
  Cylinder turned to face the viewer) behind the valance with only its lower curve showing; handles = discs; tassels = a
  thin cylinder and a ball.
- Under this game's bright sun creams read white: the sandstone that matched the paintings was (234,200,146) /
  (222,184,128) / (242,214,164) with mortar (168,126,82). Lantern Neon (255,150,50) read yellow; (232,92,22) reads lamp.
- Spend parts where the fixed camera looks: ring pieces within 50 degrees of the seat's side are never in frame and are
  built plain (`DETAIL_FROM`); towers lose their courses there too. Decide what is in frame from the FOV, not by eye.
- Seats lost to aisles, planters and banners: plan them (each aisle ~2 seats a tier, a planter 1-2, a riser banner 1)
  and recover the count with the cull angle, not by squeezing the spacing.
- A tall front (royal box) must fit under the camera's top edge: top y <= camY + dist * tan(FOV/2 - pitch); here the
  pediment and crown were lowered (floor 15.5, crown top ~33) instead of moving the camera.
- (Arena round 7, ChatGPT art-director review) A PointLight at a gate's mouth plus full lights on small torches washed a
  solid orange gate to fluorescent yellow: put the glow deep in the tunnel (0.9, range 11) and scale torch lights with
  the flame. Openings that show the land read as flat bright panels in full grass green or saturated blue: a hazy green
  (136,178,112) and a blue-grey back (112,128,172) set at the arch's far face read as depth. One unbroken lattice band
  reads as a busy zigzag: alternate lattice and stone courses. A gold bowl against the sky reads as a yellow disc:
  bronze bowl, gold rim. Anything poking into the frame's corners from under the camera reads as a stray block: cut it.

## Dungeon Sunny Meadow rebuild (2026-11-08, Goo Lineage V2)

- A flat-colour FBX pack (Quaternius Ultimate Nature) goes to the painting's palette by MATERIAL NAME: Blender script writes a
  vertex colour per corner from a name -> hex table (`tools/library/fbx_to_glb.py`), then a Decimate (collapse) to 500 triangles
  keeps blob-leaf trees and bushes chunky. Rocks need no more than ~130. Pines with thin spikes break under decimation
  (black spot): leave that file out. Flowers at 400 triangles each were too heavy: 200 is plenty.
- glTF COLOR_0 from Blender is a NORMALIZED integer accessor: dividing by 255 only when `normalized` is set, or the colours
  come out blue and magenta.
- `require` in the Edit VM keeps the first run's module and its cached template whatever `.Source` is set to afterwards:
  a preview script must clone fresh copies of the modules (renamed) each run, or every round looks identical.
- Without an upload, an imported mesh can be previewed with `AssetService:CreateEditableMesh` + `CreateMeshPartAsync`; it
  does not draw vertex colours, so the preview part wears the dominant colour (the greenest one for trees and bushes).
  Judge shape, density and silhouette from it, not final colour.
- Open Cloud asset upload refuses any file outside a directory the creator approved for uploads, and a local place (not
  saved to Roblox) cannot approve one: do not look for a way round it. What works: `tools/library/combine_glb.py` packs a
  set's GLBs into ONE file (each prop its own object), the owner does a single File > Import 3D, and the MeshParts'
  MeshIds and sizes are read back by script into `Config.LibraryKit.Props`. The vertex colours survive the import.
- The imported Quaternius leaves are much brighter than the grass in game light: tints of about #a8b49c on round trees and
  #7ca89c on pines make the woods read apart from the clearing (ChatGPT review r8 -> r9).
- A camera at the rim sees scenery 90-130 studs away: it must be drawn about 1.4 times the painting's scale, and a
  top-down shot misleads (it hides the gaps that the player's view shows). Judge from the player's camera first.
- Backdrop trees need a small trunk footprint so their crowns overlap into one wall of woods; two rows (tall behind low)
  plus a bush row at the foot closed every gap. Far trees get `CastShadow = false`.
- A ring of hills = Ball parts, flattened, sunk 40 percent, Material Plastic (matte): SmoothPlastic made them glossy balls.
- Place the items with a fixed claim order (pairs of rocks, logs, stumps, singles, bushes, then flower clumps); the last
  kind in line is the one that finds no room, so put the least important last.
- Count the whole arena before calling it done: 273 models and about 70-75 thousand triangles is the Meadow's top; a
  first draft of flowers alone was 22 thousand.

## Dungeon Mushroom Grove, phase A (2026-11-08)

- A second map is a second config block, not a copy of the code: `Config.Dungeon.Arenas.<id>`, the plan and the builder take
  the map id, and the tests loop over `MapOrder`. Keep the first map's numbers and output untouched (the plan test proves
  it: "no map named is the Meadow").
- The packs have no mushrooms, roots or flat stones: make them procedurally in Blender (`tools/library/make_grove.py`:
  bevelled cylinders and cones, vertex colours, 130-200 triangles each) and pack them with the recoloured pack props into the
  one GLB. Ruin pieces are the Ruins pack recoloured (mossy grey-green) and decimated to 450.
- Things that are only flat colour need no upload at all: flagstones are stud-look slab Parts (a little pitch and roll, grey
  by share, mossy ones, fading to the grass), rune circles a ring of stone blocks plus Neon marks (about 40 parts each),
  glow is a PointLight in a hidden Part. Cheaper and sharper than a texture, and it needs no import.
- A kind with an empty model list is left out; a kind whose library props are not imported falls back to the owner's own
  models (`Fallback`), so the arena is complete before the import. A plan test that drops a kind must not assert the count
  falls: freed room lets the other kinds grow.
- Studio refuses a `Source` over 200000 characters: to sync a big module into the test place, strip whole-line comments and
  indentation first (`make_sync2.py` in the scratchpad did it; Config was 202k with them, 120k without).
- A map change in a run is cheap: build the next arena on the same plot frame, swap `run.arena/monsters/squad`, destroy the
  old one, ask the client to stream there. The player stands on the same spot, so nothing moves.
- A test place built before a kit existed lacks it (StudioTest had no `ReplicatedStorage.MonsterKit`). Without a rebuild: base64
  the .rbxm in four 100k-char chunks into StringValues (one `run` each), decode in Luau, and
  `SerializationService:DeserializeInstancesAsync(buffer)` gives the instances. HttpService to localhost is not on the
  Assistant allowlist: do not look for a way round it.
- Imported meshes read back from the Edit datamodel (`Workspace.Scene.<name>_Node.<name>`): MeshId and Size of each, written as
  `tex "P", at {0, height/2, 0}`; Studio may crash during a long play session, so write the config before testing.
- Mood belongs to the map's config and a client script (`DungeonLight`): tween Lighting, an Atmosphere and a colour grade
  while the player attribute `DungeonMap` is set, and tween back to the place's own values when it clears.

## Dungeon Ember Lava, phase A (2026-11-09)

- Flat glowing things (lava veins, pools) are meshes in the GLB, not script parts: a ribbon or blob with a little
  thickness (0.3; `prepare` refuses a model under 0.01 high), painted WHITE in the middle and dark at the edge. Roblox
  multiplies vertex colour by the part colour, so Config turns the model Neon `#ff6a1a` and the middle glows hot while the
  rim stays a dark crust. The mesh's long axis is +X with the thick end at -X, which the plan turns at the corner.
- A piece that lies under everything (a vein) is its own zone (`floor`) and a group that claims nothing (`group(..., false)`);
  the generic plan tests skip that zone and a test of its own checks the fight's centre, the lanes and the thickening.
- A prop with no plan kind of its own can borrow a free slot of the map: the black dead snags went in `root`, the rubble in
  `log`, and no new plan kind was needed. A prop sized by width must be checked against the mesh: a Quaternius dead tree is
  3 high and 0.8 wide, so the slot's width range was cut to 6-9 to give 8 to 20 studs of height.
- Place the lit pieces first in a corner (the pools), then the rest: the lights land where the painting wants them.
- A map with no path draws none (`PathStyle = "none"`) but keeps the path keys: the plan reads them for the lanes.
- A skill's art is keyed by the skill's id (`Skill.Looks`), a blow's by the monster's way (`Ways` -> `Fx.Styles`, `Moves`): give
  a new boss both, and a test that no other skill has the same art (the owner: never one effect recoloured).

## Dungeon Mushroom Grove, phase B (2026-11-09)

- The default sky is bright blue at ClockTime 17.2 and pitch black from about 18.3; the dusk is a narrow window (17.6 still
  bright blue, 17.95 murky green-brown, 17.82 right). Brightness 2.6 with a mid-blue Ambient (#8a98b8, #9aaac8) keeps the
  dark teal woods readable; Brightness 1.4 at night was unplayable. Find the window by direct Lighting changes in the Client
  datamodel, then judge it through the real `DungeonLight` (attribute `DungeonMap`), since the eased values differ.
- The stud-look floor multiplies its colour with the light: a bright green floor (#6f8c36) glows under dusk light, a dark one
  (#566a2c) goes black and flat, a yellower olive (#7d8742) is what reads "mossy clearing at dusk" and lets the glow pools show.
- A live run on the test copy (waves 4, weak monsters) needs: the debug menu's "Mid" preset (Remotes.Debug, `{action="mid"}`) to
  give the farm slimes in the teams, the character moved beside the portal (`Layout.marketPortal()`, TOO_FAR otherwise), then
  Remotes.Village `DungeonEnter` / `DungeonNext` / `DungeonReplay` / `DungeonLeave`. A run clears in about 15 s, so watch the
  monsters with a server loop that logs each new child of `Arena.Monsters` (attributes MonsterName, Role) instead of timed shots.
- A `run` script in the server datamodel has its own `require` cache: `PlayerData.get` through it returns nil. Ask through the
  real remotes from a Client script instead.
- Hiding UI by walking up from a label hides the whole root: close a debug sheet with its own `Modal_<id>` and `Backdrop`.
- A scratchpad `inspect.py` shadows the standard library and makes Python (PIL) fail with `No module named 'bpy'`: never name
  scratch files after stdlib modules.
- Never `Write` over a lessons file to "append": use Edit with an anchor. (Restored from git here; nothing lost.)

## Dungeon Mushroom Grove, round 3 (ChatGPT review, 2026-11-09)

- A flat bright floor under dusk reads as "a green field": make the glow carry the magic instead. Neon runes in a light
  mint (#8fffe5) with marks 1.1 x 2.2 studs read from the game camera; point lights at Brightness 2.2, Range 18 pool on the floor.
- Lights asked for in the front of the view must be placed FIRST: the corners are full by the time the glow clusters come,
  so only 3 of 8 lights existed. Place the lit clusters before the bushes and flowers, and check the plan's count and
  position with a lune script before syncing. Every plan count (rocks, bushes...) is a test: more glow means a re-roll of the
  seed (search seeds in lune and keep one that passes the tests with all lights placed).
- Cooler ambient (#6f8a96) made the black backdrop pure black: halfway (#758f9c) kept the woods readable. Tinting only the far
  woods (`BackdropTints`, by plan zone) separates near willows from the wall at no triangle cost.
- A fight shot with no camera override (`shot` without coordinates) shows the game's own close camera: good for a live wave.

## Dungeon Ember Lava, phase B (2026-11-09)

- **Vertex colours are shown exactly as stored.** `fbx_to_glb.py` used to store PALETTE colours as linear values (the Grove palette
  was pre-brightened to hide it), so a dark palette (`#3a3446`) rendered near black in Studio. Dark props: build with `RAW=1`
  (raw sRGB stored) and choose hexes you want to SEE; judge a prop in Studio before trusting its palette.
- Emulate a rebuilt mesh before the owner re-imports it: on the client, read the old MeshId into an EditableMesh
  (`AssetService:CreateEditableMeshAsync(Content.fromUri(id))`), `GetColors` / `SetColor` the new values, make a donor with
  `CreateMeshPartAsync(Content.fromObject(em))`, then `part:ApplyMesh(donor)` and restore `Size` (it resets). Works in the
  Client context of a play test. `InsertService:LoadLocalAsset` and `Lighting.Technology` are capability-blocked there.
- A night map: `ClockTime 19.5` plus a bright `Ambient` gives a black starry sky while the ground stays readable; `Atmosphere`
  never recolours the Sky texture, so a dusk sky stays teal whatever its colours say. The glow (Neon, point lights, glow domes)
  then carries the scene, and it can be judged only through the real `DungeonLight` (toggle the player's `DungeonMap` attribute
  to "" then "lava" to re-ease after a Config change).
- The arena is built at world x about 2400 (z centre 6.6) for plot 1: a test camera at x=5000 shows sky and water. The squad
  stands at (2400, 3.6, 22), the monsters spawn on the far side (z -63 to 56).
- All arenas of all maps are built once at server start (3 now) and Replay reuses them: a Config change needs a play restart.
- `_G` persists between Client runs of `studio_mcp.js run` (a test camera flag survives); the first Client run right after a play
  start fails "Target is not reachable": wait about 12 s and retry.
- A watcher that waits for VICTORY must start after the level's transition: the previous level's VICTORY is still the state,
  so it returns at once ("0s end VICTORY"). Check the state first.
- Monster nodes in the arena are not Models: follow them with `PVInstance:GetPivot()`.

## Dungeon Ember Lava, round 4 (ChatGPT art-director review, 2026-11-09)

- Judge a map against the PAINTING's silhouette, not the prop list: round 3 had every number right and still read as a crystal
  wasteland because the rim was thin pale spires. Heavy LOW basalt masses (18-25 wide, 8-9 high) plus a few tall peaks in
  landmark groups, and lava as connected fissure systems (one a quarter, ending in a pool), are what make a crater.
- Place the thing that must stay connected (the fissure and the pool at its thick end) BEFORE anything that claims ground;
  placed after the 20-28 stud peaks, the pools never found room. In `DungeonArenaPlan` the lava block now runs first.
- Tune footprints, not counts, when the per-kind tests starve: masses `PineFoot`/`RuinFoot` 0.9 -> 0.7, `RockPairFoot` 9 -> 6.5,
  `StumpFoot` 0.5 -> 0.4 and a rim 4 studs wider brought ruins 3 -> 8, rocks 3 -> 12, stumps 5 -> 12 at the same Config counts.
  A lune script that prints the kind counts and where pools, fissures, peaks and ruins land beats guessing (delete it after).
- The place has no `Sky` instance. `Instance.new("Sky")` in code turned the whole sky navy and killed the horizon glow; the
  engine's own sky has a few faint stars that cannot be switched off. Sky colour then depends on `ClockTime` alone:
  at 18.2 it is almost black with a thin warm horizon band, 18.7 and later plain navy, 18.1 and earlier olive with clouds.
  `Atmosphere` colours barely change it. A floor shown at its stud colour needs `Ambient` near white and
  `ExposureCompensation` about 0.35 once the sun is under the horizon (Ambient 0.6 left `#3F3A42` at about 10 percent).
- Try lighting live before editing Config: a client run that sets `Lighting`, the `Atmosphere` and `DungeonGrade` values
  (about 20 lines) plus a `shot` is a 20-second loop; then put the winner into Config and resync.
- The owner's re-import can land as a SECOND `Scene` model next to the old one: list `workspace:GetChildren()` and read both;
  read ids and sizes from the new one, then destroy the old one (found by one of its old child names).
- The Magma Bull and Golem stand out of dark basalt through their own cracks and horns; a pool beside them tints the floor red
  through its point light, so the lights sit 3 studs above the pool and the masses stay inside their 22-stud range.

## Dungeon Frozen Ice, phase B (2026-11-09)

- A pale winter sky is a `Clouds` layer, not an Atmosphere: `Density`, `Offset` (up to 0.9) and `Haze` (up to 10) did not change
  the engine's blue day sky at all, while `workspace.Terrain` `Clouds` with `Cover 0.95`, `Density 0.55`, `Color #f4f8ff` turned
  it into a flat grey-white overcast (`Cover 1, Density 0.9` was too dark and grey). It is in `Arenas.<map>.Lighting.Clouds`;
  `client/DungeonLight` eases it and eases back to the place's own on any other map.
- The place has its own `ColorCorrection` (saturation +0.18, warm tint) under the `DungeonGrade` one: a cool pale map needs
  `Saturation` about -0.3 in its grade, not -0.04, to look desaturated at all.
- Smooth white dome hills (Tall 18-30) read as igloos and hid the backdrop groves behind them: keep the near ring low (9-15) and
  let only the far ring be tall. A far ring too low (24-38) shows the place's teal far sea at the horizon from low cameras.
- Heavy dark slate masses (`ruin` 9-13 tall, three a corner) with cyan crystals between them are what read as the painting's
  value contrast against the pale floor; crystal clusters stay few (two a corner, Neon with Transparency 0.25) and read well.
- A test copy built before the 28-model kit lacks the new models: base64 `assets/MonsterKit.rbxm` into nine `StringValue`
  chunks and decode (`SerializationService:DeserializeInstancesAsync`); `InsertService:LoadLocalAsset` is refused ("lacking
  capability RobloxScript"). A python script that writes the chunk files and runs each with `studio_mcp.js run` does it in
  one command.
- The test fights are over in 10 to 30 seconds at `StatScale 0.08`; the Mammoth died before its Tusk Charge. A bound follow
  camera stays bound across waves (`BindToRenderStep`), so for a boss shot: replay the level, a Server watcher returns when the
  monster appears (+1.5 s), then one `shot` call. `StatScale 0.2` let the Mammoth ram twice and the Yeti blizzard the squad.
- Events can be counted by a Client listener on `Remotes.Fight` (`aim/<skill>`, `hit/<skill>`), started BEFORE the Ice wave.

## Dungeon Frozen Ice, round 4 (ChatGPT art-director review, 2026-11-09)

- A MINIMIZED Studio window renders the 3D view pure white (only the CoreGui icons show), in Play and in Edit, whatever the
  scene holds; a restart without saving fixed it. Restore the window before shooting: `scratchpad\studio_window.ps1 -Restore`.
  First suspect it when every shot is flat white and the console is clean, before touching lighting or content.
- A restart without saving also loses everything done in the test copy: the Config patch, the loaded `MonsterKit` (monsters
  then show as the stand-in zombie slime) and the owner's import. Re-run `sync_all.ps1`, `patch_cfg.luau` (via `cycle.py`) and
  `load_kit.py` with the NEW studio id (the id changes on every Studio start).
- Two-stage work for new meshes: build and wire the plan, tests and Config with `Fallback` lists first (a kind with no models
  found falls back to the old look, so the code ships and passes before the re-import), then fill MeshIds after the owner imports.
  The `Hills` code takes a model list and stretches one prototype to a hill's size; with the list empty it still draws balls.
- Faceted ridges beat domes. What worked in the Blender generator: a height field with a rock/snow split by face normal
  (steep = slate, flat or high = snow), normalised so the tallest vertex is exactly the requested height; rock masses as
  3-5 jittered, tapered towers with a small cap overhang (a big overhang reads as mushrooms).
- A far silhouette must have its VALLEYS above the camera's eye, not just its peaks: at `Tall 34..50` and a 30 percent sink the
  dips fell below eye level and the teal sea showed through; `Tall 54..70` with `Sink 0.12` closed it from the player's view.
  The place's own green terrain is higher than any sensible far ring and still shows from corner cameras; judge the player's
  view, not the corner's.
- Landmarks that claim ground block the diagonal tree spots of the back corners: moving them from (+-60,-64) to (+-46,-72)
  brought the round-tree and bare-tree counts back; check the per-kind counts after moving any big mass.
- A flat dark contact disc (Cylinder, 0.12 thick, `CastShadow` false, `Transparency 0.45`) under a white monster gives the value
  contrast the floor cannot; it is parented in the creature's folder and moved with the other parts in `SlimeActor`'s batch.
- A far ring inherits the arena's `Hills.Sink` unless it names its own: Lava's `Far` ring sank 40 percent and its valleys fell to
  the floor line, so the farm's yellow-green terrain (about 3 degrees above the horizon) showed between the domes. Give every ring
  its own `Sink`, and check by a 15-degree sweep of the camera at the squad spot (script `look.luau`: Scriptable camera, HUD off).
- Phone-frame shots: resize the Studio window to about 1397 x 558 outer for an 860 x 390 viewport (the side panels take the rest;
  the ratio is not 1:1 and changes after every play start, so shoot a test image and read its size first). A minimised Studio
  renders the 3D view pure white; restore it before every shot. Monsters of a wave are random: wait for "any monster" or a time,
  not for one id.
- On a phone-sized screen the wave plate and a centred drops row cover the band where monsters and their name bars stand; the
  drops belong on the bottom edge.

## The big world (2026-11-14, tools/world/build_terrain.luau, build_scatter.luau, build_sites.luau, docs/WORLD.md)

- A world this size (4,600 x 4,400 studs) is a HEIGHTFIELD written with `WriteVoxels`, not `Fill*` shapes: one function
  `height(x, z)` of the plan, 32 x 32-column chunks with a `task.wait()` each: 1,260 chunks in 11 s. Moving a place is a
  number in `WorldPlan` and one re-run.
- Measured: with 4-stud voxels, full voxels below `b` and the voxel `[b, b+4]` at occupancy `f` show the surface at
  `b + 2 + 4f`. For a surface at `h`: `b = floor((h - 2) / 4) * 4`, `f = (h - 2 - b) / 4`. Water's surface is the top of the
  last full Water voxel.
- Region borders: a nearest-seed map with a weak warp gives ruler-straight borders and the owner's "chessboard". Warp the
  lookup point by noise at three scales (460, 130 and 24 studs here) and add every zone and village as a seed of its region.
  A shore drawn at one `z` is a rectangle: curve it (`|x|^3`) and add noise.
- A flattened pad with its own material shows as a stamped circle from above: flatten the height, keep the natural ground
  (only arenas and the Market get a floor material).
- A landmark that must be seen from far is terrain or taller than what hides it: a mesa 84 studs up read as a low hill at
  900 studs (130 reads); a spire inside a crater is hidden by the rim from below until its top clears the sight line
  (work the line out: eye height, rim height and distance).
- Cliffs: turn steep columns to Rock by the height difference to their neighbours (4.6 studs a column here; 2.6 on the
  hero mesa so it is all rock).
- Scatter by reading the land back: a raycast's `Material` says which region a spot is in, so the scatter needs no copy of
  the terrain's maths and follows any terrain change. Groves from a noise field with open ground between, nothing on road
  or pad materials, flowers along the roads. About 8,700 placements, 88 meshes, 3 s.
- Shots of a far place: `screen_capture` with a camera position shoots before terrain's detail has loaded (rivers and roads
  missing, blurry). Set `CurrentCamera.CFrame` by `execute_luau`, `task.wait(9)`, then capture with no camera arguments.
- `loadstring` works in the MCP execute context: pass a shared module as `PLAN=src/shared/WorldPlan.luau` and
  `loadstring(PLAN)()`, so builders and the game read one plan.
- Rings of kit pieces round an arena: find the ways in by where the sampled road curves cross the ring's circle, not from
  the plan's neighbours (a Catmull-Rom road leaves a point along its tangent).
- `save_place` once answered "Target is not reachable" and had saved all the same: check the file's time before retrying.
- Moving the game onto a new map (M4, 2026-11-14) was frames only, because every system already took its place from
  `Layout`: change the frames, then ONE re-runnable script in the work place moves the hand-built pieces by
  `new frame * old frame:Inverse()` (a `Model:PivotTo` carries 6,170 instances at once; positions kept in attributes
  need the same move) and marks each with an attribute so a second run leaves it alone.
- `tools/build_publish.luau` keeps only the Workspace children it names: a new top folder (`workspace.World`) is
  silently left out of the game until it is added there. Build the test place and count what the client holds.
- Terrain streams like instances: with streaming on, land beyond the target radius is not on the client, so far
  mountains seen in the work place (streaming off) do not show in the game. Judge far views in the streaming build.
- A play-test shot from a free camera: the game's camera script wins over `CurrentCamera.CFrame`; bind a render step
  after it (`RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value + 5, ...)`) that sets the CFrame,
  capture, then unbind.
- Clearing old terrain block by block: probe each block on a 20-stud grid from edge to edge; a 40-stud grid inset
  from the edges left slivers on the block lines.

## Scenery models through Meshy Smart Topology (2026-11-14, the three Heart gates)

- Smart Topology (Image to 3D, middle tab) takes ONE picture and a typed poly count and gives a textured triangle mesh
  at about that count for 15 credits in under a minute (3000 asked: 3,110 / 3,167 / 3,930 triangles). No Multi-view, no
  Remesh, no text prompt. A square crop of the subject from a concept sheet (padded with the sheet's background) is
  enough of a source.
- Carrying the picture in: after `carry.html?site=meshy...`, on `meshy.ai/robots.txt` store the hash's `review` part in
  `sessionStorage.reviewFiles` and navigate to `https://www.meshy.ai/workspace` yourself; the skill's redirect snippet
  reads `to` as "/workspace&prompt=" and lands on a missing page.
- The Texture switch keeps its state across a reload: read `button[role=switch]`'s `aria-checked` before clicking (a
  blind click turned it OFF; the price then reads 5 instead of 15).
- Every generation lists TWO entries: the grey mesh ("_generate") and the textured model ("_texture"). Open the
  textured one before downloading.
- The Download panel's format list is a Radix combobox that ignores clicks on its items here: focus the
  `button[role=combobox]` by javascript and type `g` (typeahead picks glb). The choice is kept for the next model.
- The download is an `<a download>` on a signed `assets.meshy.ai` address: catch it by wrapping
  `HTMLAnchorElement.prototype.click` (keep the full `href`), then fetch the three addresses with one scratchpad
  `.ps1` (`Invoke-WebRequest -OutFile`) into `art/models/...` (the folder Studio may upload from) and check the
  first four bytes read `glTF`. The task API (`/meshyd-api/...`) does not answer a plain page fetch: do not go that way.
- Before uploading, read the GLB's JSON chunk (accessor min/max) for size, axis and triangles: the gates are one mesh,
  one 2K texture, 1 unit wide, passage along Z (the kit's through-axis).
- `open_cloud_invoke` "Scope 'asset:read' has not been granted": first the owner's switch (Assistant Settings > MCP
  Permissions): stop and tell him. With the switch on, a Studio open on a LOCAL file (MapWork.rbxlx) is still refused:
  send the upload through a Studio whose place is saved to Roblox (`list_roblox_studios`: `persistedToCloud: true`).
  The asset belongs to the account, so `InsertService:LoadAsset` then works in MapWork.
- A Meshy model arrives as one MeshPart about 1 stud wide with a TextureID (no SurfaceAppearance): scale it in the
  builder (`put`, by height). Its passage is along Z. Which way its FRONT looks differs from file to file: the
  Ember Gate's front faced away from `lookAt`'s direction, the Root and Frost Gates' the other way. Counting
  lantern-coloured vertices in the GLB said all three were alike and was wrong: shoot every such piece from BOTH
  sides in Studio before calling its facing done (two gates stood back to front for a commit).
- `save_place` "Failed ... auto save is in progress" (the Output window says so): call it again a few seconds later
  and check the file's write time.
- An arch or gate from one mesh: the automatic collision hulls close most of the opening (Blockcast with a 4 x 6 x 2
  box: free only on the centre line), and CollisionFidelity set by script did not stick. Make the mesh non-colliding
  and stand two unseen blocks in its legs; prove the passage with Blockcast (`RespectCanCollide = true`).
- The owner may press Play while a job runs ("Edit datamodel is not available in Play mode", captures fail "Target is
  not reachable"): read `get_studio_state` first; do the work that needs no Studio, then take Edit for the rest.

### 31 era props in one sitting (2026-11-18, the owner's five prop sheets; ledger `hard-pieces.md`)

- **ChatGPT, one chat a sheet**, the sheet attached once (`tools/chatgpt/props.py <sheet>` writes the request and
  prints the carry address): "make N separate images, one object in each, in this order: (1) ... Keep each object
  exactly as in my sheet ... square, the sheet's three-quarter view, matte under soft even light, nothing glows,
  flat light grey #D9D9D9". Five objects came back as five separate 1254 px pictures in one reply, in order, all
  usable; the 11-object sheet went in batches of 4, 3 and 4 in the same chat. Five chats ran at once, one tab each.
- **The reply shows one big picture and a row of thumbnails**; the thumbnails' `img`s read 0 x 0 until loaded:
  collect every `main img` src (not `data:`, not alt "User attachment"), load each with `new Image()` (a 6 s race so
  a stuck one cannot hang the call), canvas, `receive.html`. A later batch in the same chat: take only the last N
  sources, or bring all back under a new prefix and pick by eye.
- **A two-object batch can come back as a stack**: the glass cart's square picture had the royal cart's dome at its
  foot, and the second picture was both carts side by side. Crop the good one (pad back to a square of its own grey)
  and ask in the same chat for "ONE new square image of ONLY the fifth ... not code, no cropping": it came right.
- **Meshy was signed out in the browser pane but signed in in the owner's Chrome** (Claude in Chrome). There no
  carry is needed: `file_upload` puts the local picture straight on the hidden `file-input` (find it again after the
  first upload: the ref changes once a picture is loaded, then stays).
- **Smart Topology today**: Meshy T2.5; Texture on reveals Model (Meshy N1 chosen) and Texture Resolution (2K); the
  price under Generate reads 15 (5 for the mesh, 10 for the texture, taken as each step starts).
- **The queue loop, one `browser_batch` for several pieces**: `file_upload` -> `triple_click` the poly-count textbox
  -> `type` the count -> `Tab` -> a javascript check that THROWS unless the count reads right, the first
  `button[role=switch]` is `aria-checked=true` and the price reads 15 (a throw stops the batch before money is
  spent) -> click Generate by ref -> wait 3 s. 31 pieces queued without waiting; each took 1-3 minutes.
- **Signed download links cannot be read back through Claude in Chrome** (its output filter blocks query strings),
  and the task API answers 401 to a page fetch. A Chrome download lands in the owner's Downloads folder: ask him
  once before downloading (file names, source, size).
- **The download loop, one `browser_batch` for 3-4 models** (31 in about 20 minutes): `Escape` (closes the last
  Download panel; with it open, the first click on a tile only closes it) -> click the textured tile -> wait 2 s ->
  javascript reads `Faces` -> click the toolbar's green download button -> a javascript check that THROWS unless the
  page says "Download Settings" and a `button[role=combobox]` reads `glb` (pick glb once from that list; it is kept)
  -> click the panel's Download -> wait 4 s -> a 0.2 screenshot to see which model it was. The file is
  `Meshy_AI_<Meshy's own title>_<download time>_texture.glb`: map files to pieces by download time in click order and
  check each file's triangles against the Faces read (`move_props.py` in that session's scratchpad: all 32 equal).
  Zoom the list again on every page: new entries shift the tiles.
- **Look at every build before using it** (owner: Meshy is not always right): render each GLB from front-left and
  back-right in Blender beside its ChatGPT picture. One of 31 was wrong (the plain window's front glass dark blue,
  yellow only at the back), only seen from the front. A simple fault like that is fixed in Blender, free; the owner
  does not want Meshy regenerations from me ("không sửa ở meshy nữa tốn token").
- **The owner works in the same Meshy tab**: he regenerated the spoon sign while I was downloading (a new entry
  jumped the list to page 1 and took 10 credits). A credit drop or a new tile may be his click.
- **Detailed pieces one at a time** (owner, the gates: "làm nhiều cái cùng 1 lúc chất lượng không cao"): a piece full
  of detail (a gate, an arch) is generated alone, the next only once the last one finished; light pieces may queue.
- **Two light pieces in one generation when credits are short** (fences, 2026-11-18): cut each picture to its outline
  (background read from a corner, pixels near it repainted the canvas grey so no box edge shows), stack the two as
  rows on one square of flat grey with a 12 percent gap, ask for the sum of their triangles. Meshy built both, each
  as clean as a single build; split them in Blender by loose parts above and below the widest empty height band, each
  half centred on its own box, the shared texture kept (`split_pairs.py` in that session's scratchpad).
- **A pane tab can hang** (every javascript call times out) while the owner's Chrome window is in front: `navigate`
  it to its own chat address; once it loaded it answered again a few minutes later.

### Tripo's gallery and the 14 free swaps (2026-11-18, the village props review, `props-review.md`)

- **Looking through Tripo's free gallery** (the owner: "tìm thử trên tripo ... chú ý thêm về số tam giác"): the site's
  private search API is off limits (a page fetch of it was refused as unauthorised access). What works, on
  `studio.tripo3d.ai/robots.txt` in the owner's Chrome: fetch the public tag pages `/3d-model-gallery/<tag>` and read
  `a[href^="/3d-model/"]` with their pictures; a model page's `__NUXT_DATA__` gives its face count and whether it is
  quads (about twice the triangles). The viewer pages freeze the tab often: wait 15-25 s, or close and open a new tab.
  Thumbnails come back to `art/inbox/` through `receive.html`. Nothing is exported before the owner has seen the
  candidates sheet ("bạn cho tôi xem ảnh trước khi download nhé"); an export is 5 credits at any resolution (1k).
- **What the gallery holds**: single pieces in the hand-painted style, no era set; most are 0.2-2 million triangles,
  so every one needs a Blender reduction to 4-10 thousand before Roblox.
- **A test place older than `Layout` skips the village's dressing**: in StudioTest the areas' `L1` models held parts
  300 studs from their stages, their bounding boxes grew to 400 studs, and `VillageStages`' free-ground check left
  every plaza bench, lamp, stall and crate out ("Skipped"). The village common is judged in MapWork's play test
  (`village-playtest`: `sync_all.ps1`, Play, never saved); there only one crate was skipped.
- **Swapping a kit model for an owned Meshy piece**: keep the old key as the stand-in while the meshes load
  (`place(...) or place(old ...)`, the map `PantryStages.StandIn`), and size the new piece by its own box (a stack of
  bales replaces three loose bales; the area's own loose bale goes when the stack stands).

## The Heart, redesigned (2026-11-14, tools/world/build_heart.luau, docs/references/heart/rounds.md)

The owner: "the central area is too poorly designed". Three reference pictures, six Meshy models, four rounds.

What worked
- **One ChatGPT message gave the whole brief**: a wide concept, a close view and a sheet of the new assets side by
  side (a second sheet asked in the same chat for the pieces the first lacked). Each asset was cropped square from the
  sheet (padded with the sheet's background) and went to Meshy Smart Topology as it was: six models, all usable
  first time, every front facing -Z.
- **An area that has its own builder gets its own file and its own folder.** `build_sites.luau` rebuilt `Sites` whole and
  would have wiped the Heart: it now takes `Sites.Heart` out before destroying the old folder and puts it back. A
  builder that owns a sub-folder says so in both headers.
- **A big floor's centrepiece is ONE picture**: ChatGPT draws the round paved disc with the crest on flat magenta,
  `tools/chatgpt/prepare_floor.py` keys and squares it (1024), `upload_image`, and it goes on as a Top Decal of an
  unseen 0.1-thick part over a plain stone disc (which shows until the picture loads). The stud slabs ring it.
  A Top decal's "up" pointed south here: turn the part by `math.pi` and look.
- **Kit crystals are painted, not tinted**, to match another model's colour: their texture is blue, so a tint only
  multiplies blue. `TextureID = ""`, SmoothPlastic, Reflectance 0.1, the colour wanted: facets then come from the
  game's light, as the owner likes it.
- **Moving water is two Beams on the same attachments**: a plain sheet (transparency 0.25) and a streak texture
  running over it (`rbxassetid://1610017834`, Wrap, TextureLength 7, TextureSpeed 1.3, ZOffset 0.3), `FaceCamera`
  off, LightEmission 0.4. CurveSize0 pushes along attachment 0's axis, CurveSize1 pulls back along attachment 1's:
  axis 1 pointing down makes the water end falling.
- **Read a model's side profile before aiming anything at it.** A small script cut the spout's GLB by its middle plane
  and printed the section in text (`python tools/world/glb_section.py <file.glb> <height in studs> [x offset]`:
  triangles crossing the plane, drawn two columns a stud at the height it stands in the game). It showed the mouth's floor 16-18 up, the back wall 3 in front of the middle and the
  lip 17 in front, and the water was placed right at the first try. Raycasts cannot do this: collision hulls close
  a cavity.
- **Water out of a mouth is two pours**: over the tongue (straight, fading in from clear at the throat so no hard
  edge shows in the dark), then off the lip (curved, down into the lake), sharing the lip's attachment.
- **Plants that must read from the sky are beds, not single flowers**: one bush with six flowers of one kind round it,
  a ring of beds near the arena and a looser one outside; trees 34-56 tall in two rows on the far shore.
- **A floor laid where a fight stands is a tenth of a stud over the land.** The zone fight reads its ground from the
  TERRAIN only (`ZoneGuards.ground`): a thicker floor swallows the fighters' feet and what the fight draws on the
  ground. 0.1 showed no z-fight against flat terrain in a shot from 640 studs up.

What went wrong
- **An Attachment's `WorldPosition` / `WorldAxis` set before it has a parent are taken as local values**: the spouts'
  water ended at twice the coordinates and could not be seen. Parent first, then the World* values.
- **A spout that stood 17 studs back from the water poured onto grass.** Place it from the water's edge: its middle at
  `LakeOuter + 17`, its foot on the ground at the waterline, the fall landing 12 studs inside the lake.
- **The first water started inside the lower lip** (a point guessed from the picture), so it seemed to come from under
  the chin; the owner asked for it to come from inside the mouth. Guessing a point on a model costs a round.
- **Do not crown a model with more of what it already has.** A giant kit crystal on the shrine's roof (three tries to
  seat it) was the one thing the owner vetoed: "the roof already has its crystals". When a landmark feels small, make
  the model bigger or dress the ground round it; do not stack kit pieces on a finished model.
- **A white-ish stone floor reads as a white disc from the sky.** Warm sandstone, alternate slabs a shade apart, a
  gold rim.
- **Sizes chosen at eye level are too small from the game's wide views**: lanterns ended at 11 tall, rune stones 22,
  guardians 28; lily pads the other way (10-15 wide looked like rafts: 8-12).
- **Bright particles on the owner's avatar** (ghosts, notes) look like creatures standing in the scene in a play
  shot: check `workspace` for parts there before hunting a bug in the scene.

## The Hidden Grotto behind Crownfall (2026-11-15, build_heart.luau section 9, docs/references/heart/rounds.md)

The owner: "a secret passage behind the waterfall and a cave area behind it". Two ChatGPT references, five rounds.

What worked
- **A cave in a height-field world is carved after the height field**, by the area's own re-runnable builder:
  overlapping `FillBall` air for the tunnel and the chamber, then the floor filled in WHOLE cells up to y 4 (a fill
  ending mid-cell leaves the surface anywhere in that cell; a full cell to 4 gives a surface at 5-6). Every prop
  stands on the surface a ray finds there, never on a guessed height.
- **Carved walls show the hill's own grass, which reads as hedges.** `ReadVoxels` over the cave's box, every grass,
  leafy grass, ground or mud cell within the carved ball's radius + 10 turned to Rock, `WriteVoxels` back (+4 still
  left grass on show; `Terrain:ReplaceMaterialInBall` does not exist).
- **A pool in a cave**: Air first, then Water (water does not take the place of solid ground), two cells deep over a
  slate bottom, and a turquoise PointLight under the water (range 13, brightness 3). At high graphics quality water is
  clear: one cell of it over sand read as plain sand. Edit captures draw water opaque, so judge water in Play at
  `QualityLevel.Level21`.
- **A secret mouth peeks out**: the tunnel's mouth sits a little to one side of the falling sheet, so a glowing kit
  crystal shows past the water's edge, as in the reference. Wholly behind the sheet, nothing at all showed.
- **Stepping stones are a kit rock flattened with `tall = 0.25`** (NatureKit MediumRock). OwnerKit FlatBoulder is a
  long thin slab (2.7 x 1.3 x 8.2) that read as sticks; WildKit QtRockPath_Round_Small_1 is a patch of gravel.
- **Walkability proved by MoveTo legs from the Server**, the root's position sampled every 0.25 s: shore, ledge,
  through the curtain, tunnel, chamber, round the pool.

What went wrong
- **Rays cast 2 studs over a sand floor graze its bumps** (hits at 2-8 studs): the wall-finding rays go 4 up.
- **PropKit GlowMushrooms' texture is orange**: a tint cannot turn it; paint it, as the crystals.
- **`beam_fade` as a soft light shaft drew a hard-edged box**; the ray streaks of `beam_light_shafts` were kept.
- **A re-run does not undo an earlier carve**: moving the tunnel left the first try's air behind (harmless here,
  hidden behind the curtain). Move carved things only where the old hole stays hidden, or rebuild the terrain.

## The Granary, a landmark built from parts against a reference sheet (2026-11-16, src/server/Granary.luau)

What worked
- **Hard shapes are not forced out of parts** (the owner's rule): regular ones go to Blender, sculpted ones to his
  Meshy with a ChatGPT reference picture; the list is `docs/areas/village-v2/hard-pieces.md`.
- **A slime statue is the game's slime**: clone `ClientKit.SlimeBody`, put it in a Model and `ScaleTo` (setting
  `Size` on a skinned mesh squashes it), tint a clone of `Looks.PlainFine` (`Mirror` shows a dark horizon band and
  hides the mouth); the face is the owner's sprites as Decals on invisible plates at `SlimeShape.frontPoint`.
- **A door about 0.45 of the front's width, an elliptical arch in three cuts, a stout tower without a belfry and a
  roof that outweighs the walls** read closest to the reference (ChatGPT round 1 said the same).
- **A tower stands on tie beams across the hall**, not on legs to the floor: the doorway and the hollow inside stay
  clear.
- **The 3/4 review camera** for the pantry cell: eye (-32, 17, -47), target (1, 12.5, 6), FoV 50; lean-to close-up
  eye (-26, 13, -14), target (-11, 7, 6).

What went wrong
- **A lean-to roof sloped up away from the wall at every era** and went unseen through three review rounds; the
  owner found it. After `Angles(0, pi/2, 0)` the slab's +Z points at the wall, so the tilt is `-atan(slope)`.
  Measure both ends of every sloped slab (`CFrame * (0, 0, ±Size.Z / 2)` in the area frame) instead of trusting a
  far shot, and look at the rafters: they crossed the slab.
- **Timber rails and tie beams at the top of a wall stand out of the roof slope** (a dark line on the thatch): stop
  the top storey's side bands 0.45 below the eaves and keep a front tie beam 0.4 short of each corner.
- **Syncing one module is not enough in Play**: `require` keeps the old copy inside the module that already loaded
  it. Sync every module of the chain (Architecture, Granary, PantryStages) each time.
- **`tools/chatgpt/shoot_setup.luau` and `shoot_camera.luau` expect Plot5**; after a restart the player had plot 1
  and they hung for 120 s. Read the player's `Plot` attribute and build the frame from it.
- **After a crash the browser pane's ChatGPT is signed out**: only the owner can sign in; keep the request text in
  the repo so nothing is lost.

Blender pieces on a part-built building (2026-11-16, `tools/blender/granary_pieces.py`, `tools/map/landmark_preview.luau`)
- **Each Blender object is its own `Config.LibraryKit` prop** (`<Piece>_<Slot>`, `mesh = 0` until uploaded) and the
  building asks for it by name (`piece(...)` -> `b.mesh`): with no mesh it gets nil and builds the old part stand-in,
  so the same feature step shows either. The upgrade ladder never changes, and the code ships before the upload.
- **See the pieces on the building BEFORE any upload**: the Blender script also writes one Luau script a piece
  (EditableMesh, vertices split per corner normal); run them in the Edit datamodel, then `landmark_preview.luau` builds
  the building at four levels with a stub kit that serves those meshes at the size and place Config gives them.
  Preview meshes do not survive a save: destroy both `GranaryPreview` folders when done.
- **`at` of a prop is from where the building HOLDS the piece** (a roof's eave centre, a column base's foot, an
  elbow's corner), not the exporter's bounding-box centre: write it by hand once in Config.
- **A fitter's elbow needs only its own port length of straight pipe each side** (0.7 x scale), not twice it: the
  first guard was too strict and the elbow never showed.
- **Count the mesh pieces a level** (the preview prints it): 4 / 10 / 21 / 31 at levels 20 / 30 / 40 / 50 told at
  once that the elbows were missing at 40.
- A helper named `box` in a Blender script that already has a `box` shadows it silently until the first call fails.
- A roof pipe that crosses a dormer went unseen in the far shots: route pipes side by side on the dormer-free part of
  the slope and look along the roof from the eave.
- **With the browser pane hidden `carry.html` hangs**: fetch the pictures on the local server's own page
  (`createImageBitmap` + `OffscreenCanvas` to base64), go to `chatgpt.com/robots.txt#to=/&review=...` yourself, then
  the usual sessionStorage step. Text goes in with `execCommand('insertText')`; the effort slider still needs a real
  click on its right end.

The final review of a landmark (2026-11-16, the Granary: 60-74 -> 80-86 of 100)
- **Check every point of the review against the code before building it**: of 25 points, 9 asked for what was already
  there (silo hoops, quoins, lean-to braces, ivory plaster) or went against the approved reference (ribs on a slate
  roof). What it cannot SEE is still a finding: braces hidden under a roof do nothing; put structure where the
  player's side shows it (knee braces along the beam, in the plane of the posts).
- **A big volume of Neon is one flat shape**: Neon takes no shading, so a tank of goo read as a green rectangle. The
  body in plain material (it shades round), a thin Neon slice for the surface.
- **Foil on a big surface blows out in the sun** (a silo drum looked self-lit); keep Foil for thin trims and use
  Metal with a brighter colour for big gold (Metal darkens: `246, 204, 96` reads as calm gold).
- **Shoot every ornament once from close**: the keystone stood in front of the gear's lower half at every far shot
  and nobody saw it, the reviewer included. An ornament over an arch takes the keystone's place.
- An ornament on glass needs a dark plate behind it (brass teeth on cyan glass could not be read).
- `for _, v in if a then {..} else {..} do` fails Studio's type checker ("cannot call a value of type {number} in
  union"): give the list a typed local first.
- When the owner is using the ChatGPT tab, read the answer in a second background tab; text needs no fronted tab.

The Kitchen, the second landmark (2026-11-17, `src/server/Kitchen.luau`; ChatGPT: likeness 78-88, finish 74-83)
- **Look in the owner's sheet kit BEFORE sorting a shape to Blender** (`src/shared/ConfigMeshyKit.luau`, 80 pieces):
  the oven, the parasol tables, the cauldron, the flower boxes, the banner and the ridge finial were all there, so
  three planned Blender pieces were never built. A piece is asked for with `painted(name, cf, scale)`; nil keeps the
  part stand-in.
- **`Enum.Material.Fabric` draws a dark weave**: a blue flag read navy-black against the sky and an awning's white
  stripes grey. Flags, pennants and awnings are `SmoothPlastic` (`Architecture.b.flag` too).
- **A dark plate behind a gold emblem is right on glass and wrong on white marble** (a black blob): on marble the
  plate takes the era's cloth colour.
- **A flat arch reads as a square opening**: half-width 9.5 with a rise of 3.2 under a jetty beam showed no curve from
  the player's height. Lower the spring and raise the crown (4.4 + 3.8), make the voussoirs prouder than the wall
  (0.7) and every other one darker, and keep corbels off the stones of the arch.
- **A glazed end flush with its steel reads as a drawn window**: set the glass 0.9 behind the fan on a deeper tie
  beam and run a half ring through the spokes. One recessed pane, never a second glass layer (transparent overdraw).
- **A cover 0.16 thick reads as paper**: an awning is 0.3 with a 0.7 valance on struts; thatch is 0.9 with a fat
  roll along the eave and one down each edge.
- **A portal wants a lining**: a marble jamb and soffit 0.6 inside the gold ring, deeper than the wall (T + 1), turn
  a hole in a wall into a doorway. Lanterns on the jamb move in with it.
- **A Meshy finial never sits over a dome's own lantern**; two parasol tables stand staggered (one nearer the house)
  so both show from the front; ribs on flat glass panes stay straight beams (a curved model stands off the panes).
- **The review camera hides one flank**: ChatGPT asked for the bread oven and the second kettle, both standing on
  the chimney's side. Shoot that flank once (`review/kitchen-final-l40-left.jpg`) before believing "missing", and
  send that shot too next time.
- **The review gets the Edit-preview shots** (the real pieces on); the play test shows stand-ins and proves only
  that it builds. `tools/map/sync_server.luau` does not list a new landmark module: `tools\map\sync_all.ps1` does.
- **`Config.luau` nears Studio's 200000-character limit**: the owner's sheet rows live in `ConfigMeshyKit.luau`,
  merged into `Config.LibraryKit`; the preview tool takes it as its own argument.
- An owner's sheet of many props in one GLB is cut by `tools/blender/meshy_sheet_split.py` (names in
  `meshy_sheets.json`); where a piece came twice, both were looked at on one contact sheet and the better one kept.

The village's meshes uploaded and worn for real (2026-11-17, `tools/kit/upload_village_pieces.js`)
- **The upload is one command, through a place saved to Roblox**: the owner opens his cloud place ("Slime") in Studio,
  then `node tools/kit/upload_village_pieces.js <that studio's id>` sends every `<key>_pieces.glb` and Blender `.fbx`
  under `art/models` as ONE Model a file (Open Cloud `/assets/v1/assets` by `open_cloud_invoke`), reads each
  MeshPart's name, mesh id and picture back with `InsertService:LoadAsset`, keeps `art/models/village_ids.json` (a key
  there is skipped next time) and writes the ids into `ConfigMeshyKit.luau` and `Config.luau`. A local place file
  answers "Scope 'asset:read' has not been granted"; screen control of Studio is not needed. A GLB of many objects
  keeps their names as the MeshParts' names and shares one picture. Never save the cloud place.
- **An uploaded GLB or FBX comes in half a turn round** (Blender front +Y -> Roblox front +Z, not -Z): a wall plaque
  showed its bare back, and only that told, because most pieces look the same from both sides. The proof without
  eyes: an FBX piece off the axis (`Pipe_Elbow`, `at` x 0.17) loads at x -0.17. `server/LibraryKit` turns every
  uploaded-file piece back half a turn round its own middle; `Architecture.b.mesh` must keep the source part's turn
  (it copied the place only, so the first fix showed nothing).
- **Look at one piece that has a front, alone, from both sides, the moment the meshes are up**
  (a clone at y 800, a shot from -Z and from +Z), before any building shot.
- **Real meshes in the Edit preview**: `tools/map/real_kit_preview.luau` fills `ServerStorage.GranaryPreview` from the
  uploaded ids ("96 pieces; failed: "), then `landmark_preview.luau` as before. The play test then proves the game's
  own kit: count the kit's MeshParts and how many are turned, preload the nine pictures (one "HttpError: Unknown" in
  the console was a passing fetch, `PreloadAsync` said Success).
- **One `screen_capture` a message**: four sent together came back with two pictures swapped for their neighbours'.
- **The owner's veto: Meshy straw laid over a slab roof** ("xấu lắm", it showed in patches). Thatch on a slab roof
  is the part-built one (0.9 thick, rolls at the eave and the ridge); a whole Meshy cap on a round tower or silo
  stays.

The Garden, the third landmark (2026-11-17, `src/server/Garden.luau`, `src/client/WindTurn.client.luau`)
- **Upload the new Blender pieces BEFORE the play test when the owner's cloud place is already open**
  (`list_roblox_studios` shows it): `upload_village_pieces.js` skips what `village_ids.json` has, so two new FBX files
  go up in a minute and the one play test shows the real meshes, not stand-ins.
- **A play test at night proves nothing about colour**: `client/DayNight` sets the light ten times a second from the
  server's clock, so setting `Lighting.ClockTime` once does not hold. For the shots, read the place's own day from the
  Server datamodel (`ClockTime`, `Brightness`, both ambients, the Atmosphere's `Color` and `Decay`) and write them on
  the Client in a `BindToRenderStep` at `RenderPriority.Last + 5`; it ends with the play test.
- **A later era must not stand lower than the one before it**: the era 4 greenhouse (top 13.9) was lower than the
  era 3 house. Measure each era's top in the preview before any review; a clerestory (glass between the aisle's roof
  and the vault) gives height without a wider footprint.
- **A Meshy dormer is held at its back and is deeper than a steep roof allows**: place it by the roof's pitch (its
  foot on the slope, its ridge meeting the slope) and squeeze its depth to that run, or it is buried to the window.
- **Leaf slabs with the LeafyGrass skin read as a mossy lid** from the play camera (and show autumn leaves): a canopy
  is round clumps (`b.ball`) in `Grass`, two greens, heights staggered.
- **Light cloth is never `Fabric`** (again: cream sails came out slate grey): `SmoothPlastic`.
- **The map's own scenery stands inside the landmark's rows**: the garden's sign (map scenery at x -9 outside the
  front fence) stood in a flower box. In the play test, list what the area holds besides `AreaStage` and measure it
  against the row (`PointToObjectSpace`), then leave its place free.
- **A thing that turns is a sub-Model tagged "Turn" with `TurnSpeed`** (degrees a second round its pivot's z); one
  client script turns every one within 150 studs at 30 Hz. Prove it in Play by reading the pivot twice half a second
  apart (13.5 degrees at speed 28), not by two screenshots.
- **One camera for all five eras, set once**: `_G.ShotAt(1, 1, (-9, 24, -38), (2, 5, 9))` for the garden cell; the
  first shot from farther off had to be taken again.
- **ChatGPT's one review (81 of 100 overall; 79, 84, 78, 81, 84 by era) and what held against the code**: of its
  points, four asked for what was built but hidden (era 3 pilasters and arch stones behind the rose arch and the ivy,
  the bed's gold trim, the header pipe, the goo tank). An ornament that covers the architecture hides the work the
  reviewer wants to see: say so in the brief, or shoot once without it.
- **The owner took the Meshy rose arch out the same day** ("không hợp với khu vườn này"): big cartoon blooms on a
  brown arch in front of a finished entrance fought the architecture. An ornament never stands across a building's
  best face; a step that goes is replaced at once so its level keeps a change (two clipped bushes in pots beside
  the door).
- **A request for a new floor an era was not taken**: the owner chose the stud look for floors, the map owns the
  soil floor, and the path already changes per tier. A review point against a standing rule of his is dropped and
  named in the report.

The Breeding House, the fourth landmark (2026-11-17, `src/server/BreedingHouse.luau`)
- **Judge the shapes with stand-in previews BEFORE the upload, then upload once**: the Blender pieces were put on the
  Edit preview from their FBX sizes first; the egg's height and the heart's place were settled there, and the two
  files went up a single time.
- **A roof ornament is modelled as broad as the sheet draws it**: the egg was modelled as a tall ovoid (1.9 high on
  2 wide) and read as "a tall ornament, not the dome" in the one review; it is now worn 1.1 wide and 0.85 tall by
  scale. Measure the sheet's width against height before modelling; a mesh takes a non-uniform scale, so a wrong
  proportion needs no new upload.
- **An egg on a drum's top reads tall and thin**: sink it to its widest (0.2-0.3 of its height into the drum), or,
  on a low house, stand it in a collar cone of the roof's own cover that rises out of the roof (straw rolls round
  it at era 1, a painted rim at era 2). Drums start where the house is tall enough (era 3).
- **A cone on a gabled roof must not be wider than the hall is deep**: its rim came out through the front gable as
  two dark triangles beside the emblem. Clamp its radius to the hall's half depth and carry it down on a short drum.
- **The cone roof's mesh stands 1.19 times its nominal height**: a cone hidden inside something needs its tip
  checked (the part's top against the cover's top, read from the preview), not reasoned.
- **Decor meshes do not answer raycasts** (`Raycast`, `GetPartBoundsInBox`): to find what shows through a wall,
  list the parts by their top or their bounds, or reason from the code.
- **An emblem never has a flower box, a lamp or a beam in front of it**: the box under the gable hid the heart; the
  boxes went to the gable beam, one each side.
- **An emblem with a front is wider than tall, with a deep notch**: from the yard's side view the heart's lobes
  closed into a teardrop; worn 1.12 wide.
- **Pinks**: a cool pink under `Wood` turns purple, a light warm rose (246, 160, 158) holds; violet `Neon` glows hot
  magenta in the game's light, a blue-violet (126, 104, 250) stays lavender.
- **A Meshy dormer at half size reads as a lump**: 0.7 of its size, pushed clear of the egg (the egg's radius plus
  1.8).
- **A pipe ends at the thing it feeds**: the incubator pipe stopped on the grass until it was run along the ground
  to the second incubator's place (the area module's coordinates, read from `BreedingStages`).
- **Marble at 250 washes out in daylight**: 242, 239, 232 keeps the mouldings' shade.
- **The carry page holds five pictures**: the flank shot was described in the brief in one clause instead ("the back
  wall is plain, it stands against the back fence").
- **ChatGPT's one review (likeness 83-87, finish 77-85 an era) against the code**: three of seven points asked for
  what was built (arch stones under the ivy, the glass vault behind the brick front, the laurel); two were taken
  (the egg's proportion, the heart), one in part (marble), two left (thatch fringe, wing braces).
- **Lit window gold washes out to white in daylight**: the Kitchen's pale Neon panes read white here;
  (250, 200, 105) keeps the gold, with the room's own light dimmed (0.9 to 0.6).
- **Copper under `Metal` reads as brown wood** when it starts dull; (226, 132, 78) reads copper. At the marble era the
  same hoops in copper looked rustic: every metal ornament there is gold.
- **A gate roof as deep as 3.6 outweighed the first house**: 3 deep, and the era-5 crown at 0.85, leave the eye on
  the house. Thatch slabs got a darker `Sand` roll half way up each slope (a flat slab reads as a lid), bare sail
  cloths got laths, and nine dark canopy balls became six lighter ones with gaps so the rafters show.

The Training Hall, the fifth landmark (2026-11-17, `src/server/TrainingHall.luau`)
- **Measure the hall against the yard's width before the play test**: at 15-18 wide in a 37.6 yard it read as a
  shed (the sheet's hall spans the yard's back). Widened to 20-23 inside the same fence; every placement was
  parametric (`hw`, `rise`), so nothing else moved.
- **Glass at transparency 0.4 vanishes in the game's daylight** (0.25 too): a glass vault was an empty steel cage.
  0.08 reads as coloured glass (`Architecture.new(..., 0.08)`); and the glass is a teal DARKER than the sky
  (84, 190, 180), a paler one read as "one pale sheet".
- **A glass front is panes in a frame**: lunette bars 0.1 thick did not show; 0.26 beams and a second ring half way
  out made it a window (the reviewer's first point).
- **Lit panes: a deep amber (238, 158, 60)**, deeper than the Garden's (250, 200, 105), which still washed out to
  white here and hid the window's bars. With the deep one the bars read in daylight.
- **A later era swaps an ornament that does not suit its material**: copper pipes over the vault are era 4's; on
  marble they became gold lanterns hanging in the portico (the same ladder row, written as built).
- **Masts and lamp standards never stand in front of a banner or an emblem**: the floodlight mast hid the tower's
  banner until it moved to the yard's back corner. A lamp head is a grid of lamps, not a blank glowing board.
- **Steel blades do not read on a gold disc**: the capital's shield has the squad's blue disc in a gold rim.
- **A point on a round log is four corner wedges** (`b.pyramid`): two wedges make a ridge that reads as a block from
  the side.
- **The flank the play camera hides still wants a shot**: the capital's wing end was a blank slab; three panels of
  warmer marble between pilasters, a plinth and a gold cornice, all within 0.25 of the wall.
- **Once the meshes are uploaded, the play-test shots are the review shots**: daylight, the real floor and
  stations, nothing to explain away in the brief.
- **The carry's attach readout said "files 0" and the six thumbnails were in the form**: the app takes the files and
  empties the input. Count the thumbnails, do not carry again.
- **ChatGPT's one review (likeness 73-86, finish 72-80 an era) against the code**: three of eight points asked for
  what was built (the era-2 tower's bands and posts, the era-4 pipes, the era-3 timber frame) and were only made
  stronger; five were taken (lunette, flank, panes, palisade points, thatch edge).

The village's second scale-up: houses K times, plots 390, the yards (2026-11-17, `docs/VILLAGE_SCALE.md` §6)
- **Grow the room before the house** (the owner: "bạn vẫn cứ cố nhét nó vào không gian chật hẹp cũ"): when a
  building grows, its plot, yard, fence and pond grow in the same job. Sizes are judged from straight above with
  all six side by side, against the one thing whose size he fixed (the pier).
- **A fence is built at its own size round the GROWN house**, never scaled with it (scaled pickets are giants):
  `Architecture.grown` gives where the lot's corner went, the runs are kept out of `grow` with
  `Architecture.keep`, and `X.fence()` hands the box to the `*Stages` module.
- **A fenced yard has one ground, edge to edge** (the owner on the garden: "tại sao nửa đằng sau ... lại để màu
  xanh?"): I laid soil only where the beds were and by era; he asked for the whole fenced box, at every level.
  The floor follows the fence, also beside and behind the house.
- **A big yard is not there to be filled** (the owner on the garden, after I grew it to six beds: "khoảng 4 garden
  bed thôi", "đúng với chức năng chứ không phải cứ đặt cho đầy khu đất ... chưa có hãy đề xuất"): few working
  things, one place with a job a wing (tool shed with the machines before it; a bench with its lamp and two flower
  beds looking over the beds), open soil left open. The kit's timber shed under red tiles sat right at eras 2-3 and
  clashed with the glass and marble houses: it stands only at 2-3, and the missing pieces are proposed with place
  and size (`garden-ladder.md`), not forced in. Look at a new piece beside the house of every era, not one.
- **A piece that joins a grown part to an unscaled one** (the pipe from the grown wing to the incubators' pad) is
  laid at grown coordinates and kept out of `grow`; left in, it stuck 11 studs out through the fence.
- **Stations move with the fence they stand against**, the middle stays open (the training ground); things that
  stood outside a fence (the incubators) come inside when the yard has the room (his note).
- **`_G.AreaShow` takes the area's own cell**, read from `AreaUpgrade.AREAS` (fishing -1,1; garden 1,1; pantry 0,1;
  kitchen -1,0; breeding 1,0; training -1,-1): a wrong cell built a Granary in the plaza. The pond's `PondStage`
  is not replaced by AreaShow: destroy a stray one by hand (play test only).
- **`save_place` answered "Target is not reachable" three times and saved each time**: read the file's time before
  trying again.
- **A hand-built village is moved, not built again**, when the plot's size changes: `tools/map/regrid_plot.luau`
  (old frames kept on the village as attributes first), then `stud_floor`, `pond_water_l1`, `tidy_plot`,
  `prepare_plots`. The pond's water is circles in `Config.Village.Pond`, read by the code and the map tools alike.

The village's civic buildings: town hall, inn, bandstand, forge (2026-11-24, `src/server/VillageCivic.luau`)
- **A new building never stands where it hides a landmark** (the owner: "che khuất những công trình chính rất
  nhiều"): it goes just outside the ring road, in the gap between two landmarks' L50 yards, its front turned to the
  plaza (yaw = the foot's own angle `atan2(x, z)` in plot coordinates). Find the gaps by script from the yards'
  extents at L50 before choosing a spot; one that fits nowhere moves a softer thing (the orchard went back a row).
- **A side building wears the landmarks' era looks**: its slots are named by what a part IS (roof covering `Straw`
  or `Tiles`, timber `Wood`, trims `Trim`, walls `Paint`, masonry `Stone`, era-4 brick `Clay`, a chimney `Chimney`),
  and one palette an era is built from `Granary.look(era)`. A slot the palette does not list keeps its model colour:
  the old `Egg2` roof came out pale and shiny at every era ("sao màu sắc chuyển sang màu trắng hết rồi?").
- **Never shiny plastic** (the owner: "trông như đồ giả"): SmoothPlastic/Plastic in a look turns into the part's real
  material (plaster, wood, stone). A chimney is masonry of its own, dark stone or red brick, modelled in courses.
- **A building players and slimes must not walk through** gets one invisible CanCollide solid over its body (front
  wall to back, 0.6 of its height); the porch and steps stay walkable, and a bandstand gets a drum for its floor and a
  ramp for its steps. Prove it by walking a character into each (it stopped 0.3 m before the wall).
- **A house is not bare**: two pots beside the way in (placed from the door's own offset, never on the steps), a
  bench and a lamp at the front corners INSIDE the house's width (outside it the town hall's lamp stood on the avenue),
  a shade tree of 6 m behind a back corner (4.5 m read as a sapling beside a 12-17 m house).
- **A window box is a crafted thing**: planks with a seam, a rim, brackets, soil, leaf mounds spilling over, trailing
  leaves and star flowers of two colours (about 165 triangles); a plain block with dots read as "rất kém".
- **The uploader's `open` of `village_ids.json` fails now and then** ("unknown error, open", Errno 22): run it again;
  the keys already written are skipped.
