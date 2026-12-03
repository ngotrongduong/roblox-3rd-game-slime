# Status

## 2026-12-03 — The pasture's animals walk about (the owner: "gắn chuyển động cơ bản cho chúng và chú ý để chúng chỉ đi lại trong khu vực riêng của chúng")

The hens, pigs and cows of the three paddocks no longer stand still. Each stands a while (a hen pecks, a pig roots),
then turns on the spot and walks to another place in its own paddock, rising with each footfall and swaying with its
stride (`client/PenAnimals`, numbers in `Config.Pens`: `walk`, `steps`, `bob`, `sway`, `dip`, `RestSeconds`).

- Where it may walk: `server/Pens` puts on each animal the box of its paddock's near strip, from the front fence to the
  hay and the trough (`WanderDepthStuds` 25, `FenceGapStuds` 1.5), already shrunk by the animal's own reach. Every step
  is clamped into that box, so no animal leaves its paddock or walks into the hay, the trough or the brook. Pen-mates
  pick spots away from each other and stop rather than walk through one another.
- Client only, the whole rigid model moves (the Polyfork meshes have no bones), only animals within 150 studs of the
  camera, 30 updates a second; the models stream atomically so a part never stays behind.

Seen in play (MapWork, village 40, all three paddocks bought): over 40 s all 9 animals walked (32-54 studs each); the
furthest any body reached was 13.0 of the paddock's 14 half-width and 11.9 of the 12.75 studs to the hay line; the head
(comb, snout, horns) is on each model's -Z, the way they walk. `CHECK OK`, `TYPES OK`.
Not verified: a phone frame, several players' plots at once.

## 2026-12-03 — The bandstand concert (the owner: "ok làm sân khấu nhạc đi … Chỉ có 1 slime lên biểu diễn và các slime còn lại sẽ cổ vũ … giới hạn tối đa là khoảng 10 con … chỉ những con không phải làm việc")

Every 20 minutes (`Config.Concert`, a 3-minute show, the same clock on every server and client) one free slime climbs the
bandstand's ramp and performs; up to ten free slimes stand in two rows before the ramp and cheer. Working slimes never
come (the brain gives them their job first); a slime with an errand does the errand. Each claims its place (`stage`,
`crowd:1..10`) until the show ends (`hold`), so there is one performer and never more than ten in the crowd.

- The show: an intro, then five acts in turn, one 16-beat phrase each at 120 bpm (groove, spin, jump, wave, call and
  answer), a finale and a bow (`shared/Concert`). The performer's and the crowd's motions follow the beat
  (`SlimeMotion` perform / cheer: hops, spins, sways, the crowd's wave running down the rows, call-and-answer), and so do
  their faces (`Config.Concert.Faces`: proud, wink, dare, laughing, loved; the crowd admiring, exciting, laughing).
- The stage (`client/ConcertStage`): four stage lights under the bandstand's roof, two on the performer and two swept
  over the crowd, colours changing on the beat, a glow on the stage; glitter on the big jumps, bubbles on the wave,
  hearts over the crowd, the finale's bursts; the concert music (licensed APM tracks) and the crowd's cheers. Built only
  near the stage and only while a show runs.
- Debug menu: "Concert now".

Seen in play (MapWork, village 40, 40 slimes): exactly 1 `perform` and 10 `cheer`, the performer on the stage's drum
(y 4.3), the lights and music on, effects at the jumps and finale, then at the end the lights gone, the music back, no
`perform`/`cheer` left. Shots `docs/areas/village-v2/review/concert-{crowd-night,stage-night,jump,finale,day}.jpg`.
`CHECK OK` (`tests/spec/concert.luau`), `TYPES OK`.
Not verified: the cheers heard (the cue's sound was not caught playing), a phone frame, the performer walking down the
ramp after the show (routing only), the toned-down beams seen at night (seen by day).

## 2026-12-03 — Town Hall orders (the owner: "ok làm tòa thị chính đi", after the list of buildings with no job)

The Town Hall stood for looks only. Now it takes **village orders**: each day three requests for goods the player
already makes (timber and ores from the bag, raw food from the storehouse, dishes from the fridge), handed in at the
Town Hall for coins and, for the hardest, a Recruit Token. It is a sink for what the village produces, where the daily
quests only count actions. Decisions (mine, the owner sets direction only):

- Three orders a day (easy, medium, hard), rolled once per day per player and saved as rolled, like the daily quests
  (`farm.orders = { day, list, done }`, schema 21). Same day reset as the quests (`Rewards.dayOf`).
- Only items the player can get now: a material whose tool they own or that they have held, a raw food their areas
  make, a dish their kitchen can cook. Amounts grow with the village level.
- Reward: coins worth more than selling the goods (`Config.TownHall`), the hard order also 1 Recruit Token. One
  token a day keeps the token road near the plan's 3-4 a day for a keen player.
- Handed in standing at the Town Hall's steps on your own plot (a button, then a card: the item's picture, have/need,
  the reward's picture and number, Deliver dimmed when short). All or nothing, server side, one save write.
- The orders open when the Town Hall stands (its step, village level 10).

Slices: 1 rules and save (`shared/TownOrders`, tests, schema 21); 2 the remote and the card; 3 seen in play.

**Done (all three).** `src/shared/TownOrders.luau` (roll, ensure, deliver, view), `tests/spec/town_orders.luau`
(10 tests), `farm.orders` in `FarmState` with repair, `ProfileLogic.migrateOrders` (save schema **21**: a publish must
shut down old servers), the `DeliverOrder` village request (`env.atTownHall`: your own plot, 16 studs from the hall's
steps; the request carries the card's `day`, so a card left open over UTC midnight cannot hand in the new day's order),
`server/Rewards.refresh` rolls and publishes the `Orders` attribute, `src/client/UiOrders.luau` ("Orders" prompt, F, at
the hall's steps; the "Village Orders" sheet). A repair that drops damaged orders keeps their day, so the same day is
never rolled again and a paid order cannot come back (the reviewer's finding). Seen in play (MapWork, village 40): from
afar TOO_FAR; at the hall Golden Carp x14 paid 112,500 by a real click on Deliver (toast, the row ticked, the
storehouse 870 -> 856), Timber x14 paid 225,000 (bag 250 -> 236), a second hand-in TAKEN, the dish order SHORT with an
empty fridge; after the day fix, without a day INVALID_ARGUMENT, yesterday's day NO_ORDER, today's paid. Shots
`docs/areas/village-v2/review/townhall-orders-{card,hall}.jpg`. `CHECK OK` (1021 tests), `TYPES OK`.
Not verified: the Recruit Token of the hard order paid in play (unit test only), a phone frame, the Deliver button
clicked after the day fix (the same request sent by script), the card at the real UTC rollover.

## 2026-12-02 — Recruit Tokens and the wanderers at the Inn's bar (all 4 slices done 2026-12-03; the owner: "hãy cho nhà trọ là nơi thu nhận thêm slime lang thang … bỏ cái nút Everyone is rested đi")

The paid bed is gone (`InnRest.luau`, `Village.innRoom/innRest`, `InnBedCoins`, their tests). In its place, the
plan in four slices: the token, the rules, the server and guests, then the bar terrace in front of the Inn.

- **Slice 1, the token.** `recruit_token` is a bag material with its own icon (ChatGPT, bronze coin with a slime and a
  pink heart, `art/icons/recruit_token.png`, 73419667045631). Seven sources: the PvP shop (150 points, 5 a week), zone
  guards (mini 5%, boss 20%, the Heart 2), treasure chests (1.5%), the wheel (it took Iron Ore's slice, weight 4), daily
  check-in days 5 and 7, the weekly chest (3), the 60-minute online gift (1). Seen in play (MapWork): after the debug
  "Materials +50" the Bag shows the token last, with its picture, x50.
- **Slice 2, the rules.** `src/shared/Wanderers.luau`: the hour's clock, how many come by the Inn's era (2-6), the
  guests rebuilt from `farm.inn` (save schema 20, `ProfileLogic.migrateInn`), breeding's own odds, level 0.95-1.10 of the
  farm's best, the price, and `recruit` (all or nothing; GONE, NO_GUEST, TAKEN, SLIME_CAP_REACHED, NO_TOKENS).
  `Stats.forLevel` makes whole stats of an exact level. `tests/spec/wanderers.luau` (9 tests: 100,000 guests within 0.5
  points of breeding's odds, same guests all hour and after a save, every refusal changes nothing, v19 opens as v20).
  `tools/balance/recruit_road.luau`: ACTIVE 5.3 tokens a day, CASUAL 1.7 (docs/ECONOMY.md). `CHECK OK` (1010 tests),
  `TYPES OK`.
- **Slice 3, in the game (2026-12-03).** `src/server/Inn.luau` rolls each hour's guests into the save (only when they
  are due) and publishes them in `Villages/<id>/Guests` (the key of what is shown sits on the folder's `Shown`
  attribute: a weak table keyed by the folder lost it and rebuilt the guests every 5 s, closing the card). The `Recruit`
  village request (`env.atInn`, 10 studs), `Village.arriveAt` (the recruit's first spot is its seat), and
  `src/client/UiInn.luau` (guests drawn with SlimeLook + SlimeActor, Invite (F) on the owner's own plot, a card with the
  token count, the price and Recruit, greyed with "Not enough tokens" / "Village full"). Seen in play (MapWork, village
  16): 2 guests Lv 28; Recruit took 3 tokens (80 -> 77), `inn-498949-1` joined (population 20 -> 21), the log says
  `inn: Mue_you recruited seat 1 of hour 498949 for 3`; recruiting it again answers TAKEN, from 60 studs TOO_FAR; the
  card closes and the guest goes when its entry goes. `CHECK OK` (1011 tests), `TYPES OK`.
- **Slice 4, the bar terrace (2026-12-03, the owner: "Yes, put them in").** Five Blender bars
  (`tools/blender/village_innbar.py`, `InnBar1..5`, uploaded, 47 kit rows in `ConfigCivicKit`) stand 25 studs before
  the Inn's door (`VillageCivic.bar`, `Config.Inn.Bar`), one an era, with their own ground in `zones()` and one solid
  box the counter's size (`InnBarCounter`; the rest does not collide). Awnings and the parasol wear Plaster
  (`BAR_PALETTE`): Fabric on wide faces rendered as dark sacking. `Config.Inn.Seats` holds each era's stools and chairs;
  the server puts each guest's seat and facing on its entry (`At`, `Facing`), the client seats it (`setSeated`: feet on
  the seat's top, not on the ground under the stool), and a recruit steps off 3 studs before its seat. Seen in play
  (MapWork): every era loads whole; era 1 guests sit on the stools (body bottom 4.15 = the seat's top). `prop_scale`
  (new village mode, `Village ^Inn ^Inn%d$ <level>`): InnBar1-5 3.6-4.2 m high, 5.1-8.9 m wide, the Inn 12 m, all ok;
  the `scale-checker` agent: `SCALE OK: 0 to fix.` `CHECK OK` (1012 tests), `TYPES OK`.
- **The Inn and its bar dressed, guests reseated on a new era (2026-12-03, the owner: "trang trí xung quanh khu nhà Inn
  và quầy bar"; then: slimes on the bar's seats floated after the village reached a new era).** Supplies at the bar's far
  end (1.5x, `InnSupply`), a lamp over its tables, firewood and crates at the Inn's walls (`VillageCivic`). The guests
  now sit on the bar that stands: VillageCivic marks the layer's `InnEra`, server/Inn seats them by it and publishes
  again the moment a new layer is parented (seen in play: guests on the new seats 0.05 s after the rebuild, client
  actors on them, every era 1-5). `prop_scale` era 1 and 5 all ok (barrels 0.9 m, InnSupply 1.3-1.4 m, firewood 1.1 m,
  lamps 3.0-3.5 m); `scale-checker`: `SCALE OK (0 to fix)` after its two barrel fixes. `CHECK OK`, `TYPES OK`.
- **String lights from the bar to the Inn (2026-12-03, the owner: "thêm dây đèn treo từ quầy bar sang Inn").** Two
  strands from the bar roof's back corners to the Inn's front floor beam, either side of the door (`Config.Inn.Festoon`),
  warm bulbs, one soft light each. The fair's festoon now uses the same `VillageCivic.festoon`. Seen in play at the game
  camera, eras 1-5 (`review/inn-festoon-era1..5.jpg`): lowest bulb 4.9 m. `scale-checker`: `SCALE OK`. `CHECK OK`
  (1012 tests), `TYPES OK`.
  Shots: `docs/areas/village-v2/review/inn-decor-*.jpg`.
- **The lights fixed, and greenery (2026-12-03, the owner: "dây đèn lơ lửng trong không khí"; "thêm vài chậu cây, bồn
  hoa, hoa cỏ dây leo").** Each strand now ends on an iron eye screwed into a real member: the bar's back corner posts
  (measured by rays on every era, `Config.Inn.FestoonBar`) and the Inn's riveted floor beam (3.7 m up); lowest bulb
  2.9 m. Ivy up the Inn's side walls and the bar's back wall, 1 m flower beds, 0.9 m pots at the bar's end
  (`VillageCivic.ivy`, moved from `VillageStages`). Seen in play, eras 1-5, side view and game camera
  (`review/inn-festoon-fix-era1..5.jpg`, `inn-greenery-*.jpg`). `prop_scale` era 1 and 5: beds 0.9-1.1 m, pots
  0.8-0.9 m; `scale-checker`: `SCALE OK`. `CHECK OK` (1012 tests), `TYPES OK`.
  Then (the owner: "các bồn hoa bị đặt sai hướng, hoặc bị chèn đè lên các vật phẩm khác"): the first era's bar has no
  back wall and its keg barrels stand out to 9.4, so its beds now stand clear behind them (`BarBack`, by rays on every
  era). The Inn's door pots had stood round the bay window (the door is at -6.5, not 6.6), one cut into its stone base;
  they now flank the porch steps, clear of the house on every era by rays (`DOOR`). Shots
  `review/inn-fix2-*.jpg`. `CHECK OK`, `TYPES OK`; sizes unchanged.
- **The bar 1.5x and on the grass (2026-12-03, the owner: "kích thước hơi nhỏ so với kích thước của slime, có thể tăng
  thêm khoảng 50%", then "có thể bỏ nền gạch dưới chân, chỉ cần quầy bar và ghế ngồi thôi").** `Config.Inn.Scale = 1.5`
  grows the bar, its counter's solid, the seats and the recruit's step together (every number stays the real one).
  Era 5 lost its paved patio, rails and flower boxes, era 1 its fence piece and stepping stones (InnBar1 and InnBar5
  rebuilt and uploaded again). The bigger bar overran the pantry's lane at 25 out, so it stands at `Bar = { 9, 28.5 }`,
  found by a search in play over the lawn between the ring road, the plaza and that lane (closest road per era 3.0,
  3.1, 1.9, -1.1, -0.5 studs: the last two are roof and parasol edges over the ring road's rim). Seen in play: guests sit
  with their bottom on the seat's top (5.23); `prop_scale` InnBar5 6.2 m high, 13.3 m wide, ok (its band is now
  5.1-6.9 m, the owner's 1.5x); bars 5.4-6.2 m high against the 12 m Inn; `scale-checker`: `SCALE OK (0 to fix)`.
  `CHECK OK` (1012 tests), `TYPES OK`.
- **Not verified.** A visitor on someone else's plot (needs two players) and a rejoin keeping the same guests (tests
  only: the in-memory store does not outlive a play test); era 2 at 1.5x seen only by numbers; guests seated at eras 2-5 (the test save stays at era 1: only
  the seat numbers and the test say each era has its seats); a recruit from the new seats; the token numbers are
  modelled, not played.

## 2026-12-02 — The Inn is a bed: one knock wakes the whole tired room (the owner: "tiếp tục làm phần tiếp theo đi")

The build-materials plan is finished, so the next thing on its "Later, one at a time" list is the first village
building that stands there with no job. The Inn is now the bed.

- **The rule, in `src/shared/Village.luau`.** `innRoom(farm)` counts the slimes at the door — asleep, or too tired to
  work (`Needs.isTired`) — and adds up what the night costs; `innRest(farm)` pays for all of them at once and sets
  their energy to full, all or nothing as every other purchase in the game. A ghost is never at the door: a fallen
  slime is revived with food, not with a bed. One bed is `Config.Village.InnBedCoins` (250) carried by the game's one
  reward rule, `coins * (1 + level * 0.05)`, so a strong worker's night costs more.
- **What the player meets, in `src/server/InnRest.luau`.** The whole Inn is the prompt's own line at its door —
  "Rest 3 slimes - 1,140", or "Everyone is rested" — refreshed on the same loop the Forge's counter uses. There is
  nothing to choose, so there is no sheet and no new remote; it copies `ForgeShop.luau` line for line. The door post
  lives in the plot's own `Inn` folder, never in the village layer, which is thrown away whenever the village levels
  up. Below the Inn's own step (village 7, `Config.VillagePlan.Inn`) the prompt says nothing at all.
- **Seen in play (MapWork, 2026-12-02).** With the village forced to level 7, the post stands on the Inn's doorstep,
  the sign read `Rest 8 slimes - 2,400` and was unaffordable at 0 coins; after selling two slimes at the Market it
  read `Rest 5 slimes - 10` (the bed priced at 1 for the test), the press charged the coins (360 → 358), the log said
  `inn: Mue_you rested 1` and `Sink Other 2 coins (InnRest)`, and the sign turned to `Everyone is rested`.
  `ProximityPromptService.PromptShown` fires for it; `screen_capture` does not photograph prompt UI, so the line was
  read off the instance, not off a picture. `tools/check.ps1` → `CHECK OK` (1001 tests), `tools/types.ps1` → `TYPES OK`.
- **Not verified / known.** The test needed two temporary edits to the place's own copy of `Config` (`Needs.Tired`
  high, `InnBedCoins` 1) because `execute_luau` cannot touch the real save; both were undone by re-syncing and the
  repo never held them. The real 250-coin price has not been felt in play, and no `scale-checker` run was due — the
  only thing placed is an invisible 1 x 5 x 1 post.

## 2026-12-02 — The axe bites with its blade, and a timber tree is a bare dead one (the owner: "rìu đang cầm ngược … hãy thay cây đang dùng bằng một cây khô, không có lá để dễ phân biệt")

- **The axe was held backwards, and the solve is why.** The roll about the haft had been searched by scoring
  `math.abs(edge · travel)`, and an absolute value cannot tell a blade from the poll on the other side of the same
  head: it picked 108 degrees, which drove the blunt poll into the trunk. Coloured beads on the mesh's own axes
  (+Y the head, -Y the butt, +X the broad blade, -X the poll) showed the grip *position* was right all along and only
  the roll was wrong. Re-solved with a **signed** dot against the head's measured fall direction
  (`(0.00, -0.88, 0.48)` in root space): **`turn = {0, 270, 0}`**, blade `(-0.03, -0.99, -0.15)`, straight down the
  fall. The same sweep showed the head lands at t=0.20 of the 0.50 s window and holds to 0.30, so `Land` is **0.40**,
  not the 0.46 that shipped.
- **A timber tree is now a bare dead tree.** The owner could not tell a tree he may chop from the scenery beside it,
  so `Config.Harvest.Tiers[1].kit` is `QtDeadTree_1/3/5` instead of the leafy kit pieces. The Vale scatters only green
  leafy trees (`tools/world/build_scatter.luau`) and `QtDeadTree` is scattered nowhere but Ember, so a leafless trunk
  in the Vale can only be a timber node. Same `height = 34` as the Vale's own trees, so nothing about its size moved.
- **The dead tree is painted dry, not burnt.** The library's piece wears a `SurfaceAppearance` whose overlay can only
  darken the part colour, so in full sun it came out near black. `Config.Harvest.Paints` (a new map beside `Deposits`,
  keyed by item) gives timber `#9C8870` on `Wood`, and `Harvest.grow` drops the overlay before painting — the owner's
  "real material, never plastic" rule gets the right material at the same time.
- **Seen in play (MapWork, 2026-12-02)**, at the game's own camera distance: a bare pale trunk with bare branches,
  unmistakable beside the Vale's green trees, and the axe one-handed on the haft with its blade against the trunk.
  `tools/check.ps1` → `CHECK OK` (999 tests), `tools/types.ps1` → `TYPES OK`.
- **Not verified / known.** The mesh bakes its own dark shading into the bottom third of the trunk, and a MeshPart's
  baked vertex colour cannot be lifted at run time: a pure white part colour still renders that base near black (tried
  in play). Sinking the model and the two other bare trees in the library (`CommonTree_Dead_3/4_Grove`, two plain
  forks) were both tried and were worse, so the dark root stays. Not published, no phone test, no `scale-checker` run
  — the swap kept the node's height exactly as it was.

## 2026-12-02 — The tool is really held, one hand on the haft, and the stroke is a plain up-and-down (the owner: "cho tay cầm cuốc/rìu ở cán, cầm bằng 1 tay thôi, dùng động tác vung lên xuống đơn giản thôi là được rồi")

Three faults in one sentence, and one root cause: the harvest tool was a loose `BasePart` welded to `RightHand` at a
guessed offset, and both tools played the same borrowed stock clip (`522635514`).

- **Why the hand was wrong.** The player's avatar is an **AnimationConstraint rig** — 15 `AnimationConstraint`, zero
  `Motor6D` — so no script may pose its joints, and a weld onto the hand's centre has no way of knowing where the fist
  actually is. The fix is the thing Roblox already has: a real `Tool`, parented straight to the character (equipped
  without ever passing through the backpack). The engine makes the `RightGrip` weld onto `RightHand.RightGripAttachment`,
  and the avatar's own `toolnone` pose closes the hand round it. `Tool.Grip` is the only number we set:
  `Handle.CFrame = RightGripAttachment.WorldCFrame * Grip:Inverse()`, so `grip = {0, -0.95, 0}` puts the fist a
  hand's width up the butt of the axe's 2.6-stud haft with the head out at the far end. The pickaxe's haft runs along
  its own Z, so it takes `grip = {0, 0, -0.95}` and a quarter turn, `turn = {90, 0, 0}`.
- **Generated clips were a dead end; Roblox's own one-handed swing is the answer.** Five generated candidates were
  measured and all five thrown away: two had the arm extended 2.5-3.3 studs and the left hand 3-4 studs from the root,
  one pointed a held tool up and back at the bottom of its arc, one swept diagonally, one struck on the loop seam. Both
  tools now swing **`522635514`** (Roblox's R15 `ToolSlash`, 0.50 s): the arm lifts and falls once in front, the fist
  stays on the haft, the head leads it down. Measured head path in root space `(1.05, 2.54, -2.32)` → `(0.94, -1.29,
  -2.41)` at a constant fist X ≈ 1.0, with a hold at the bottom and a mirrored return, so it loops without a seam.
  `Land = 0.40` (first read as 0.46; the whole arc was swept afterwards and the head reaches the bottom at t=0.20 of
  0.50 and holds there to 0.30). Two rows are kept in `Config.Harvest.Swing`, not one, so a tool can be given its own
  clip later without touching anything else.
- **Which way the head faces is the tool's `turn`, not the clip's.** `Tool.Grip`'s rotation is a roll about the haft,
  and because `CFrame.Angles(rx, ry, rz) = Rx * Ry * Rz` and the Grip is applied inverted, that roll is the **Y**
  number for both tools: `{0, ry, 0}` for the axe (haft along the mesh's Y) and `{90, ry, 0}` for the pickaxe (haft
  along its Z, so the quarter turn comes first). Both were solved in the play test by searching all 360 degrees for the
  roll that best met the owner's rule:
  - pickaxe `turn = {90, 91, 0}` — the head is a bar with a point at either end, and 91 degrees stands that bar
    upright, so a point is aimed straight down as the head falls ("khi mũi cuốc hạ xuống, mũi nhọn phải là điểm hướng
    xuống phía dưới"); measured bar direction `(0.15, 0.99, -0.01)`.
  - axe `turn = {0, 270, 0}` — the broad blade is on the mesh's +X side and the blunt poll on its -X, and 270 turns
    the blade down the way the head falls, so the blade and not the poll goes into the trunk ("phần lưỡi rìu hướng
    vào phía thân cây"). (First solved as 108, which was backwards: see the entry above.)
- **How a clip is judged without equipping anything:** stop the Action tracks on the **server** Animator first (the
  server's own harvest swing blends with yours and corrupts every reading), pose on the client, then sample
  `RightGripAttachment.WorldCFrame.Position + 2.25 * its UpVector` in `HumanoidRootPart` space while stepping
  `TimePosition`. **An unloaded track reports `Length == 0`**, so every `TimePosition` write is silently a no-op: wait
  for `track.Length > 0` before sampling anything.
- **The backpack hotbar is off for good** (`StarterGui:SetCoreGuiEnabled(Backpack, false)` in `client/Harvest`): a real
  Tool would draw one, nothing else in the game is ever held, and the HUD keeps its middle empty.
- **Seen in play (MapWork, 2026-12-02).** The axe at a timber node, at the game's own camera distance: one hand on the
  haft, the head out at the far end, the arm up with the blade against the trunk in one frame and down beside the body
  in the next — a plain up-and-down chop with the edge leading. The pickaxe, frozen on the land frame at a clay bank:
  one hand on the haft, head out front, the bar standing upright with a point straight down.
  `tools/check.ps1` → `CHECK OK` (999 tests), `tools/types.ps1` → `TYPES OK`.
- **Not verified:** not published; no phone test; the strokes were seen on the owner's own heavily-costumed avatar, not
  on a default one. The pickaxe was seen with its Grip set by hand to the numbers `Config` now holds, not driven
  through `Harvest.toolFor` — a clay node refuses to start a swing for the in-memory test profile (the Forge's pickaxe
  gate), so that path is untested in play.
- **Dropped, not owed.** The owner had also asked for the axe's stroke to be a horizontal sweep ("động tác vung rìu là
  theo chiều quét chém ngang"), which would need a clip made by hand (Blender) or the `Grip` animated per frame:
  `ToolSlash`'s arc is vertical and no fixed `Grip` rotation can turn a vertical arc into a horizontal one, since the
  head direction is the hand's rotation times a constant and the hand turns about the same shoulder axis. He let it go
  on 2026-12-02 ("thôi, cái này không cần nữa"). The up-and-down chop is what the game has.

## 2026-12-02 — The four ore deposits are in the game, each in its own stone (the owner: "Duyệt, làm tiếp nhưng nhớ gắn thêm texture cho chúng để dễ phân biệt")

The owner approved the Blender deposits, so they are uploaded, wired in and painted. A mined node is no longer a pile
of kit slabs: it is one model a tier, a tall core with six or seven loose chunks leaning round it.

- **Uploaded and named.** `tools/kit/upload_village_pieces.js` put the four on his account (`art/models/village_ids.json`):
  clay `120415277528209`, stone `91119141472844`, copper `75493862032086`, marble `138272806964358`. The upload runs
  only from the cloud place, never from `MapWork.rbxlx`.
- **Loaded once a tier, cloned onto every node.** `Harvest.deposit` does what `HonorBoards` does — `InsertService:LoadAsset`,
  paint, `CollisionFidelity = Box`, scale to the tier's `height`, pivot at the foot — and keeps the loaded model in
  `depositOf[tier]`, so a region of 30 clay banks loads one asset. Each clone is turned its own way. `Config.Harvest.Pile`
  and `pileOf` are gone with the slabs they stacked.
- **Each deposit wears a real material and its own colours** (`Config.Harvest.Deposits`), painted by the end of the
  piece's name: clay Slate `#C47E52` with darker shelves, stone Slate `#96969A`, copper Rock `#8E9298` with
  `CorrodedMetal` veins and `Metal` nuggets, marble Marble `#E6E4DE` with grey veining. Sandstone was tried on the clay
  first and its grain did not show at all at the game's camera distance; Ground and Mud showed grain but swallowed the
  warm colour and read as dark earth beside the grey boulder. Slate's layers are what a clay bank is, and they show.
- **Seen in play (MapWork, 2026-12-02):** all four stood and were measured server-side — clay 2.52 m, stone 2.07,
  copper 1.79, marble 2.52, against a player's 1.75 — and the clay deposit's seven chunks flew apart under their own
  weight and came to rest on the grass. `tools/check.ps1` → `CHECK OK` (999 tests), `tools/types.ps1` → `TYPES OK`.
- **Not verified:** not published; no phone test; the copper deposit is dark-on-dark in the Ember Lava at night and is
  read mostly by its orange veins and the map marker.
- **Left for later, the owner's call ("Để sau", 2026-12-02):** the copper deposit's two orange vein pieces are thin
  flat plates and the left one stands about a metre clear of the core, so it reads as a dropped shard rather than ore
  broken off the vein (the `scale-checker` agent's one non-size note). The fix is `tools/blender/ore_deposits.py`:
  move `OreCopper2_Vein` and `OreCopper3_VeinLow` against the core and thicken them, re-run
  `tools/blender/ore_deposits.ps1` with `ORE_ONLY=OreCopper`, show him the preview, upload again and put the new id in
  `Config.Harvest.Deposits.copper.Asset` and `art/models/village_ids.json`.

## 2026-12-02 — Harvesting rebuilt: a card you read standing at it, nodes you can find, and a node that breaks (the owner: "bảng tin hiện lên quá to"; "Phân bố các mỏ quặng và gỗ quá thưa thớt"; "Animation cho việc chặt cây và phá đá còn quá thô")

Five complaints in one message, all about the harvesting the day before. Four are done and seen in the engine; the
fifth (the ore block rebuilt in Blender) is modelled and waiting for the owner's look.

- **The card is read standing at the board, not from across the village.** `VillageStages` `NOTICE_CARD` is 250 × 98
  pixels (it was far wider) and `MaxDistance` is `NOTICE_READ = 15` studs, about five steps — past that it is gone, so
  it never hangs over the view. Its four lines now step down 19 / 13 / 11 / 10 pixels: they were all `TextScaled`, and
  a short lower line filled its box and drew bigger than the long line above it. A `UITextSizeConstraint` did not hold
  it back (measured in Studio: a cap of 12 still drew at 20), so the three lines under the headline carry a written
  `TextSize` and `TextTruncate.AtEnd`, and only the headline is scaled.
- **Three times the nodes, three times as slow to grow back.** Per tier the walk between nodes is halved and the count
  raised — timber 6 s / 15 nodes, clay 7 / 30, stone 9 / 18, copper 11 / 14, marble 15 / 9. Tiers 2-5 are patch-limited
  (`handPerHour = min(swinging, patch)`), so more nodes alone tripled their supply: `respawnSeconds` is multiplied by
  the same factor (clay 900, stone 1800, copper 3360, marble 8100) and `nodes / respawn` is unchanged, which is why
  `tools/balance/material_road.luau` still reads `MATERIAL ROAD OK` — shares 95 / 62 / 60 / 54 / 43 %, 38.3 h against
  the 38.2 h `docs/ECONOMY.md` allots, and the half-yield control still fails. The counts are the most that fit:
  `tests/spec/harvest.luau`'s room test is the measuring instrument, and capacity is capped by `WorldPacks.cells()`,
  not by spacing.
- **Every node is on the map.** `UiMap` reads `Spot`, `Item` and `Ready` off each holder in `workspace.HarvestNodes`
  and pools an `ImageLabel` of the material's own icon, faded (`Map.NodeFaded = 0.62`) while the node is broken; 13 px
  on the minimap, 20 on the sheet.
- **A blow lands, a tree falls, a deposit bursts.** Each swing kicks the node `Hit.KickStuds` away from the player and
  springs back (`jolt`, five eased steps about its foot — `Model.WorldPivot` only obeys with `PrimaryPart = nil`), and
  the client plays the new `hit.harvest_chip` at the blade's contact point, a wood or stone variant tinted to the
  tier. A tree creaks back, goes over 88°, bounces and settles (`fell`, four eased phases) and leaves its stump. A
  deposit shatters: every piece unanchored with `PhysicalProperties(3.2, 0.65, 0.18, 1, 1)` and thrown out and up, so
  it tumbles, knocks against its neighbours and lies where it lands before fading.
- **Seen in play (MapWork, 2026-12-02):** the tree went over and left its stump with `+2 Timber`; the clay deposit's
  28 parts flew apart and came to rest on the grass; the node markers are on the minimap; the card's four lines read in
  order at 7 studs. Piles measured after the fix — clay 2.77 m, stone 2.24, copper 1.94, marble 2.70, all over a
  player's 1.75 m. `tools/check.ps1` → `CHECK OK` (999 tests).
- **Not done here:** the ore deposits were modelled in Blender (`tools/blender/ore_deposits.py`, 7-8 loose chunks each,
  122-136 triangles a deposit) but not yet shown to the owner, so the ore tiers still wore kit models — the pile the
  player broke was stacked flat slabs, which is what he objected to. Done in the entry above. **Not verified:** not
  published; phones.

## 2026-12-02 — The five build materials have their pictures (the owner: "làm icon cho 5 nguyên liệu đi")

Timber, Clay, Stone, Copper and Marble had `icon = ""` since they were made, so every drop, bag row and reward tile
showed a plain tile with the short name — a stand-in, never the final look.

- **ChatGPT drew all five in one sheet, first try** (`art/inbox/build_materials.webp`), with four of the game's own
  dungeon icons attached as the style lock. Cut, keyed and sized to 256 px into `art/icons/dg_timber.png`,
  `dg_clay`, `dg_stone`, `dg_copper`, `dg_marble`.
- **Each is what the era is built of, not what it is dug from,** so none of them reads as a material the game already
  has: Timber is sawn planks tied with rope where Hardwood is round logs, Stone is cut masonry blocks where Iron Ore
  is a rough rock, Clay is a wet lump with two roof tiles, Copper is three ingots with patina in the crevices, Marble
  is a veined block with a gold-leaf edge.
- **Uploaded and wired** (`ConfigDungeon.luau` `Materials`, ids 124402164973784 / 101451175661260 / 123226258760748 /
  116683080253217 / 72410407772376). No code changed: `UiDungeon.dropIcon` already draws a numeric `icon` and falls
  back to the name tile only when there is none.
- **Seen in the running game (MapWork, 2026-12-02):** all five drawn on the client straight from `Config`, and
  `ContentProvider:GetAssetFetchStatus` reads `Success` on every one. `tools/check.ps1` → `CHECK OK` (999 tests).
- **Not verified:** not published; phones; not yet seen inside the bag and the drop sheet with real amounts.

## 2026-12-02 — The village notice board (the owner: "Làm bảng tin"; "bảng tin cho vào khu giữa trung tâm làng đi")

The last step of the build-material plan. The board has stood in the village since the village was built and said
nothing at all; now it is the one place that tells a player where a material comes from.

- **Four lines, no table** (`src/shared/NoticeBoard.luau`, pure, `tests/spec/notice_board.luau`): what the village is
  being built of now (`Village.upgradeMaterial`, the same material the upgrade pad asks for), what to break for it and
  in which land — in the node's own prompt words, so the board and the thing out in the grass say the same ("Dig Clay
  Banks in the Sunny Meadow") — the material the next era wants and the village level it opens at, and the line that
  says a squad sent there brings it home too. No amounts: the pad already says what a step costs.
  **The one level of each era that asks for a material the player may not break yet** (10, 20, 30, 40 — the era turns
  one level before `Harvest.openLevel`) says `Yours to break at village level N` instead, because until then the
  squads really are the only way, which is how the first clay, stone, copper and marble come home.
- **It is read as a card, not as paint on the board.** The first pass wrote the lines on the board itself with a
  SurfaceGui; at the game's camera distance on a phone that came out a pixel or two high. It is now a BillboardGui
  sized in screen pixels (the owner's standing rule for world labels), on an invisible anchor 1.6 studs over the
  board's top, hidden beyond 60 studs so it is not clutter from across the village.
- **It stands on the plaza, not at the gate** (the owner, mid-job: "bảng tin cho vào khu giữa trung tâm làng đi, khu
  đó có nhiều chỗ trống") — in a path gap with no seating nook, facing the centrepiece, so a player coming up the gate
  avenue reads its face. `docs/areas/village.md` said "one inside the gate and one at the plaza"; now there is the
  plaza's, and the community green keeps its own in eras 1-2.
- **The boards were lecterns and are now boards.** `NOTICE_FOOT` was 3.6 for four of the five eras, and the foot, not
  the height, was what really sized the model: era 2 came out 1.24 m, the kiosk 1.5 m, the holoboard 1.4 m. (The scale
  checker caught the same fault on the signpost on 2026-11-25 and only that one was fixed.) Measured in play after the
  change, against a 1.75 m player: Signpost 2.31 m, NoticeBoard 2.10 m, ClockPost 3.85 m, InfoKiosk 2.45 m,
  HoloBoard 2.80 m on a 3.37 x 3.34 m base. The last three are the scale checker's own numbers: a clock post is never
  shorter than the street lamp beside it (3.22 m), an info totem is read standing, and a display board cannot be the
  smallest thing on the marble plaza. It answered `SCALE OK` on the re-check, with the era-5 board clearing its
  nearest neighbour by 2.4 m.
- **Proved in a MapWork play test (2026-12-02),** all five eras' boards built and read from the game's own camera:
  era 1 "The village is built of Timber / Chop Timber Trees in the Home Vale / Clay from village level 11", era 2
  Clay / Sunny Meadow / Stone from 21, era 3 Stone / Mushroom Grove / Copper from 31, era 4 Marble / "Yours to break
  at village level 41", era 5 Marble / Frozen Ice / "Every land is yours to work".
  `tools/check.ps1` → `CHECK OK` (999 tests), `tools/types.ps1` → `TYPES OK`.
- **Not done:** the plan's "today's remaining allowance" line — the daily allowance was never built, so there is no
  number to show. (The five build materials had no icons either; the entry above fixed that the same day.)
  **Not verified:** not published; phones.

## 2026-12-02 — The squads bring the build material home (the owner: "Squad kiếm nguyên liệu")

Step 5 of the build-material plan. The player's own hands are the two entries below; this is the other half of every
era's supply, and the whole reason the five regions are split by material.

- **Every won pack pays its region's build material**, on top of the basic and the catalysts it already paid
  (`WorldPacks.loot`, one more roll in the pack's own stream): the whole units every time and the fraction as the
  chance of one more, so a pack pays `Config.Harvest.Tiers.dropPerFight` on average — 1 timber in the Home Vale,
  4 clay in the Sunny Meadow, 1.5 stone in the Mushroom Grove, 0.6 copper in the Ember Lava, 0.3 marble in the Frozen
  Ice. Those five numbers were already what `tools/balance/material_road.luau` counted the squads' half of the road
  on; nothing in the sim moved, so the road is where it was: `MATERIAL ROAD OK`, village 50 at 38.4 h against the
  38.2 h `docs/ECONOMY.md` allots, the squads carrying 8 / 38 / 40 / 46 / 57% of the five eras.
- **A mini or boss guard pays a lump of it too** — `Config.World.BuildDrop`, mini 3 and boss 9 pack fights' worth,
  the same shape as its coins. Read from the running engine, all 14 zones: m1/m2 12 clay, m3/m4/m7 5 stone,
  m5/m6/m8 2 copper, m9/m10 1 marble, b1 14 stone, b2 5 copper, b3 3 marble. With the rests (mini 300 s, boss 900 s)
  that is some 12-14% on top of the hour, so it does not move the road either.
  **The Heart pays none:** it stands in the Sunny Meadow, and the last fight of the game paying a pile of clay nobody
  needs is not a reward (it was 96 clay on the first pass, which is how the hole showed).
- **A long-standing wart fixed on the way:** `Config.World.Reward.mini` handed out `ore` in every region. The line is
  now `basic`, the placeholder the Dungeon's own loot lines already use, and `ZoneFights.reward` swaps it for the
  basic of the zone's own map — wood in the Meadow, silk in the Grove, crystal in the Ice.
- **Proved end to end in a MapWork play test (2026-12-02),** a real squad of four sent at three regions' packs:
  `p8x12 won, paid wood x1, timber x1` (Home Vale), `p9x11 won, paid wood x1, clay x4` (Sunny Meadow),
  `p7x8 won, paid silk x1, stone x2` (Mushroom Grove — the 1.5 rolled its extra unit). `tools/check.ps1` →
  `CHECK OK` (997 tests), `tools/types.ps1` → `TYPES OK`.
- **Not proved in engine:** a zone guard's lump paid by a fought win — only the reward lines the engine builds for all
  14 zones were read, because a zone run is several waves deep; the lines are what `shared/Dungeon` rolls, the same
  path the guards' coins and cores already take, and `tests/spec/zone_fights.luau` checks every zone's number.
- **Not done here:** the gate notice board (plan step 6's other half — the board that says what the village needs and
  which region drops what). **Not verified:** not published; phones.

## 2026-12-02 — The village Forge sells the pickaxes (the owner: "Lò rèn bán cuốc")

Step 6 of the build-material plan, the Forge half. The four nodes are the entry below.

- **One pickaxe a tier, bought in order at the Forge's counter.** `Config.Harvest.Tools`: Pickaxe I 400 coins +
  8 Timber, II 4,000 + 16 Clay, III 45,000 + 35 Stone, IV 300,000 + 55 Copper — each paid for out of the era just
  finished, so the surplus of one era buys the tool of the next. `farm.pickaxes` counts the ones owned and tier n needs
  n-1 of them (`Harvest.picksNeeded`); tier 1 is the axe every player carries and needs none. A pickaxe is only sold at
  the village level of the tier it digs (21, 31, 41), so it cannot be bought and left idle.
- **The shop is a prompt, not a sheet.** The plan asked for a client sheet with a Tools tab; a ProximityPrompt on an
  invisible counter 5 studs in front of the Forge's door says the whole line and buys on a hold — no remote, no UI
  file. `src/server/ForgeShop.luau` follows `src/server/Pens.luau` (the paddock gates): the counter lives in a `Forge`
  folder beside the plot, not inside `VillageStage`, which is rebuilt on every village level, and the prompt text is
  refreshed on a loop. `Harvest.buyPick` is all-or-nothing and `repair` caps `pickaxes` at the number the Forge sells.
- **The road still holds.** The pickaxes are a material sink, so `material_road.luau` now charges each one to the era
  that gathers it and the three middle yields went up to carry it (clay 3→4, stone 6→7, copper 6→7) —
  `lune run tools/balance/material_road.luau` → `MATERIAL ROAD OK`, village 50 at 38.4 h against the 38.2 h
  `docs/ECONOMY.md` allots, control still failing. `tools/check.ps1` → `CHECK OK` (995 tests),
  `tools/types.ps1` → `TYPES OK`.
- **Proved end to end in a MapWork play test (2026-12-02),** the ladder walked by holding the real prompts: at village
  16 the counter read `Buy Pickaxe I - 400 and 8 Timber`, the hold printed `[GooLineage] forge: Mue_you bought
  Pickaxe I` and the text became `Pickaxe II - needs village level 21`; a Clay Bank then paid `item=clay count=4`.
  At village 40 with one pickaxe a Boulder refused with `why=Pickaxe II needed from the Forge` and stayed standing;
  buying II and III at the counter turned the same Boulder into `item=stone count=7` and a Copper Vein into
  `item=copper count=7`, while a Marble Column still answered `Village level 41 needed`. (The village level was raised
  with `Remotes.Debug`'s `mid` / `late` presets, which is how a gated tier can be reached in a Studio test at all.)
- **Skipped on purpose:** a yield bonus per pickaxe tier (the plan's "a better tool raises yield per swing" — the tier
  gate is the whole job) and four distinct pickaxe models (all four swing `PfPickaxe`).
- **Art still missing:** a wood-chip burst texture (the dust stands in) and the five build-material icons
  (`ConfigDungeon.luau:1539-1543`, `icon = ""`).
- **Not done here:** the squads' region drops (plan step 5), the gate notice board (step 6's other half).
  **Not verified:** not published; phones.

## 2026-12-02 — Clay, stone, copper and marble: the other four materials are mined with a pickaxe (the owner: "Làm tier 2-5"; "cuốc có rất nhiều trong asset pack"; "Upload đi")

Step 4 of the build-material plan, minus the Forge (below). Tier 1 is the entry above.

- **Four nodes stand in their own regions.** Clay Bank in the Sunny Meadow (10 nodes, 4 swings, 3 clay, back in 5 min),
  Boulder in the Mushroom Grove (6, 5, 6 stone, 10 min), Copper Vein in the Ember Lava (5, 6, 6 copper, 20 min),
  Marble Column in the Frozen Ice (3, 8, 9 marble, 45 min). Each tier opens at the first level of the era it builds
  (11, 21, 31, 41); before that the prompt says what the village still needs.
- **The models are the owner's own Polyfork pack** (`tools/blender/polyfork_kit.py`, uploaded as five kit pieces):
  `PfPickaxe` 0.90 m, `PfClayBank` 2.52 m, `PfStoneOutcrop` 2.07 m, `PfCopperVein` 1.79 m, `PfMarbleSpire` 2.52 m. A
  mined-out node leaves the same model lower in the ground (0.74-1.02 m), the way a chopped tree leaves its stump.
  The pack paints the copper deposit's nuggets beige, which read as wood chips at the game's camera, so the piece has
  the kit's first colour override (`TINT` in the kit script; the mesh is untouched, so no re-upload).
- **The pickaxe is a model of five meshes, not one.** `src/server/Harvest.luau` welds a library model's parts into its
  biggest one and hands the character that, beside the single-mesh path the axe uses. The grip moved out of
  `Config.Harvest.Swing` into each tier's own `tool`, because the pickaxe's handle runs along a different axis.
- **The regions are smaller than the balance assumed.** A new test stands every tier's nodes and fails if a region
  cannot hold them: the Grove fits 6 of 8, the Ember Lava 5 of 6, the Frozen Ice 3 of 5. The counts came down and the
  yields went up (stone 4→6, copper 5→6, marble 6→9) so the road does not move —
  `tools/balance/material_road.luau` → `MATERIAL ROAD OK`, village 50 at 38.4 h against the 38.2 h `docs/ECONOMY.md`
  allots, and its control (half the yield) still fails.
- **Proved in a MapWork play test (2026-12-02).** All 32 nodes of the five tiers stood on real ground; the pickaxe was
  welded into the hand (2.56-stud handle, 4 welded parts) and the swing animation played; each node was looked at at
  the game's own camera distance. The `scale-checker` agent answered `SCALE OK` for all five pieces and their
  leftovers. `tools/check.ps1` → `CHECK OK` (992 tests), `tools/types.ps1` → `TYPES OK`.
- **Not proved in engine on the day:** breaking a tier 2-5 node and collecting its material, because a Studio test save
  cannot be raised to village level 11+ by script. (Done the same day with `Remotes.Debug`'s presets — see the entry
  above: clay, stone and copper all paid in play.)
- **Art still missing:** a wood-chip burst texture (the dust stands in) and the five build-material icons
  (`ConfigDungeon.luau:1539-1543`, `icon = ""`).
- **Not done here:** the Forge's pickaxe ladder (plan §6 — one pickaxe serves all four tiers for now), the squads'
  region drops (step 5), the gate notice board (step 6). **Not verified:** not published; phones.

## 2026-12-01 — The player chops trees for the Timber the village is built of (the owner: "người chơi thu thập nguyên liệu bằng cách nào"; "Làm luôn"; "họ cầm 1 cây rìu và có action vung rìu chém cây thật khớp cùng với mỗi nhịp")

Step 3 of the build-material plan — the first shippable slice. Steps 1-2 (the five materials, the upgrade gate, the
balance sim) are commit 7597523.

- **Tier 1, Timber.** 8 tree nodes stand in the Home Vale (`Config.Harvest.Tiers[1]`), each a `Chop` prompt held for
  4 swings × 0.8 s = 3.2 s, paying 2 Timber and growing back after 90 s. `src/shared/Harvest.luau` holds the rules
  (`openLevel`, `holdSeconds`, `apartStuds`, `spot`, `chop`) with 7 tests in `tests/spec/harvest.luau`;
  `src/server/Harvest.luau` stands the nodes, re-checks the distance and pays inside `PlayerData.update`.
- **The axe, swung on the beat.** The server welds the Stone Axe mesh (`Config.Weapons.Models["axe-wood"]`, 0.9 m) into
  the right hand and plays Roblox's R15 tool swing (522635514) on the character's own Animator, stretched to 62 % of
  the beat so the blade lands where the chop sound is. It goes through the Animator because an avatar's joints may be
  `AnimationConstraint`s, which no script may turn. The player is turned to face the node as the first swing begins.
  `ProximityPromptService.PromptButtonHoldBegan` never fires on the server, so the client sends `Harvest:FireServer(true
  / false)` and the server validates it against a standing node within range.
- **The models.** The nodes wear the valley's own scatter trees (`WildKit.QtCommonTree_1/_3/_5`) at its own 34 studs —
  the library's `CommonTree` renders its trunk black — and leave `NatureKit.Stump`, 0.84 m high and as wide as the
  trunk. `PantryStages.place` now looks in `WildKit` and `NatureKit` too (no name clashes; checked in engine). Nodes
  never stand on Water or Sand, so no tree grows on the beach.
- **Proved in a MapWork play test (2026-12-01).** A real key-hold on the prompt felled the tree, left the stump, burst
  the dust and toasted `+2 Timber`; the node grew back and was chopped again. The axe is welded (1.594 × 2.600 × 0.635
  studs) and the swing cycles once a beat (client `TimePosition` 0.39 0.50 0.50 0.50 0.08 0.22 0.35 0.49). The
  `scale-checker` agent answered `SCALE OK` for the tree (6.8× the player) and the stump. `tools/check.ps1` → `CHECK OK`
  (991 tests), `tools/types.ps1` → `TYPES OK`.
- **Art still missing:** a pickaxe model (none in the weapon set, so tiers 2-5 would swing empty-handed — they stand no
  nodes yet; the Polyfork pack gave one the next day, see the entry above), a wood-chip burst texture (the dust stands
  in), and the five build-material icons (`ConfigDungeon.luau:1539-1543`, `icon = ""`).
- **Not done here:** plan steps 4-6 — tiers 2-5 and the Forge's pickaxe ladder, the squads' region drops in
  `WorldPacks.loot` / `Config.World.Reward`, the gate notice board. **Not verified:** not published; phones.

## 2026-12-01 — Livestock in the pasture's three paddocks (the owner: "trong làng còn có 3 khu farm plot có thể dùng để chăn nuôi gia súc, sẽ có sản phẩm là thịt có thể dùng để nấu ăn"; "Làm ngay")

- Three paddocks, each bought once with coins at its own village level and then giving meat on its own clock for
  good: Hen (level 6, 800 coins, one Poultry every 5 min, 24 waiting at most), Pig (20, 15,000, 10 min, 12), Cow
  (35, 600,000, 20 min, 8). Each price is about 5.5 upgrades of its level. The meat goes straight into the
  storehouse, so the kitchen's carriers fetch it like any other raw food.
- Three meats (Poultry, Pork, Beef) and three dishes (Hen Skewer speed, Pork Bun defence, Beef Stew attack) —
  25 recipes now. A paddock never opens before the dish its meat cooks into (`tests/spec/pens.luau` holds that, the
  price band and the clock).
- `Config.Pens`, `src/shared/Pens.luau` (buy / ready / collect), `farm.pens` as **schema 19** with
  `ProfileLogic.migratePens`, `src/server/Pens.luau` (a ProximityPrompt at each gate, server-side distance re-check,
  the animals placed at their real height), hooked from `AreaUpgrade.attach` / `refreshVillage`.
- The animals are the Polyfork CC0 hen, pig and cow (`tools/blender/polyfork_kit.py`, real sizes 0.65 / 1.10 /
  1.46 m high). `polyfork_kit.py` now drops the backdrop dome those files ship and keeps the uploaded mesh ids from
  `art/models/village_ids.json`, so a re-run no longer wipes the village's props.
- Checked: CHECK OK (984 tests), TYPES OK. **Played in MapWork** (debug preset `late`, village 40): the three gates
  stand in the pasture 28 studs apart, the prompts read `Buy - 800` / `Buy - 15,000` / `Buy - 600,000` and are off
  below the pasture's step; buying the Hen paddock printed `pens: Mue_you bought the Hen paddock for 800`; the gate
  turned to `Collect 1 Poultry` 300 s later, and collecting took the storehouse's poultry from 58 to 59 and the sign
  back to `Growing`. The recipe (debug presets, pressing a world prompt) is now step 5-6 of skill `village-playtest`.
- The three models are uploaded (the owner opened the cloud place for it: `upload_village_pieces.js` needs a Studio
  whose place is saved to Roblox). `art/models/village_ids.json` and `ConfigPolyforkKit` carry the real mesh ids —
  cow 92723544943779, hen 104964467306507, pig 83588924191131 — so the animals now stand in the paddocks.
- Seen in Play and measured: the ring was pulled in to 5-8 studs and the animals moved to the near strip (the first
  try put a pig in the brook); worst fence clearance 0.93 m, nearest brook 6.32 m. `tools/map/prop_scale.luau` was
  taught to reach a folder-rooted group (`Plot1/Pens/Pen_*`) and given the three animal bands; proved with a control
  (a hen scaled 3x printed `TOO BIG`). The probe reads `ok` on all nine animals, and the `scale-checker` agent
  answers **`SCALE OK`** ("Pig now 0.9 m ... Cow 1.5 m ... Hen 0.7 m ... hen < pig < cow reads at a glance"). Its one
  finding — the pig read as bulky as a cow at 1.1 — is fixed: `Config.Pens` pig `height = 0.9`, band tightened to
  0.7-1.0.
- **Not verified:** not published; the dishes' effects not watched in a fight; phones.

## 2026-12-01: PUBLISHED, commit 2ee5ce4 is live

The owner overwrote "Goo Lineage V2" (place 118370379105805). The games API shows `updated` 2026-12-01T05:10:45Z.

What went live:
- the owner's admin panel;
- the Fast Hatch event and the Rainbow Hour;
- the Welcome Back gift;
- the Market highscores, with the two Blender honour boards.

How it was built and checked:
- Built from a clean worktree of 2ee5ce4, so the other sessions' uncommitted files in the main folder are NOT live.
- CHECK OK and PUBLISH PLACE OK. The debug modules were left out.
- The save shape changed since 6b927f0 (schema 18: potions, adminGifts). All servers were restarted through Open Cloud `restartServers` (200 OK).

Not seen yet:
- a live server's log;
- the admin panel on the live game;
- a save written and read back on the live game.

## 2026-11-30 — PUBLISHED: commit 6b927f0 is live (the helms; the owner overwrote "Goo Lineage V2", place 118370379105805; games API `updated` 2026-11-30T04:45:57Z). Built from a clean worktree of 6b927f0, so the other sessions' uncommitted files in the main folder are NOT live. Reviewer: no blockers. Save shape unchanged, no server shutdown. Play of the published place: no script errors. Not seen yet: a live server's log, a helm crafted and worn on the live game.

## 2026-11-30 — Helms the slimes wear, 18 of them (the owner: "tôi muốn helmet có thể đeo được cho slime ... tìm thêm chừng 5-10 mẫu nếu có thể để tăng số lượng equip"; approved: "Duyệt, làm tiếp")

- 18 helms, each the owner picked and tuned on the slime in Blender (`tools/blender/helm_kit.py`; three of his bare
  Tripo crowns coloured by `helm_paint.py`): Common 6 (Melon Helm, Moon Cap, Toadstool Cap, Paper Hat, Leaf Hat, Straw
  Hat), Uncommon 4 (Iron Helm, Silver Circlet, Horned Helm, Feather Cap), Epic 5 (Wolf Helm, Bramble Crown, Crystal
  Tiara, Sun Tiara, Wizard Hat), Mythic 2 (Seraph Wings, Antler Crown), Legendary 1 (Royal Crown, the first Legendary
  helm). The four old helm ids keep their saves; the Bramble Crown moved to Epic (Epic points, ATK 1 DEF 3 HP 20, its
  thorn passive kept; the Antler Crown takes its old Mythic numbers). New helms take their tier's passive.
- Exported as fitted (`tools/blender/helm_export.ps1`, one FBX, Model 72957570794583, a texture each, render icons in
  `art/icons/helms/`); `Config.Weapons.Helms` holds mesh, size and middle in body heights; `client/SlimeHelm` puts the
  helm on the head in the village, the Dungeon and the zombie march, riding the jelly's hop and lean. Recipes are now
  built from every piece's own tier (a helm costs half, as before).
- Checked: CHECK OK (949 tests; gear spec: every helm has its model, texture, picture and a helm passive), TYPES OK;
  StudioTest play (debug "late", then all 18 put on slimes through the Village remote): every helm drawn on its slime,
  middles where the fit puts them, shots at camera distance of the Wolf Helm, the Melon Helm and the Seraph Wings. Not
  seen: each of the 18 up close in game, a helm on a Secret slime with its own horns or ears (they may cross), a phone
  screen. Not published.

## 2026-11-30 — Three extra weapon sets, Common to Epic (the owner: "phát triển thêm vài bộ vũ khí từ common - epic với recipe khác nhau để người chơi có nhiều lựa chọn hơn")

- Axe (Sword class, HP-leaning), Ember (Bow class, all-in ATK), Crystal (Staff class, DEF over heal): 9 pieces, each with
  its own recipe pair, stats, 2-3 own skills with their own effects and sounds, a model from the owner's low-poly
  library with its own picture, and a render icon (`docs/WEAPONS.md` §4b). The owner approved the model previews.
- VfxLib: 6 effects imported from the library, runtime brought up to library main.
- Checked: CHECK OK (948 tests, new `weapon_sets` spec), TYPES OK; StudioTest play (debug "mid"): at the Smithy crafted
  axe-iron, ember-core, crystal-core and axe-core (server log "smithy: ... crafted"), put them on three team slimes
  ("gear: ... put"); each drawn with its own mesh and picture, the Rose Crystal Staff seen in a shot at camera distance.
  No errors (first load of the new pictures logs "being generated", which passes). Not seen: the new skills in a fight,
  a phone-sized screen. Not published.

## 2026-11-30 — Dungeon: go home while the squad fights; trainees stay and show their stat; breeding Best = highest free level (the owner: "người chơi có thể lựa chọn đứng xem hoặc thoát ra về nhà mà không ảnh hưởng gì tới quá trình slime chiến đấu ... trong khu vực training, slime không được rời vị trí training và phải thể hiện nó đang train về stat nào ... khi lựa chọn best slime sẽ mặc định chọn con slime có level cao nhất mà đang không làm việc hay ở trong nhóm nào")

- **Home in a Dungeon run**: a Home button above Leave (`DungeonHome`). The player goes to their village with the
  normal HUD; the run keeps fighting on the server (`run.away`: no client events, no player Dungeon* attributes, no
  pull-back) and ends by itself at Victory or Defeat. The squad's team carries `Dungeon=true` (`ZombieFights.setDungeon`):
  it cannot attack, explore or repeat, its chip shows the dungeon icon and its sheet says "In Dungeon" with Call back
  (which ends the run, `DungeonLeave`).
- **Training**: a slime seated as a trainee stays on its spot (`Stations.trainee`, `Brain.choose`): it does not tire,
  sleep or wander, and eats there when hungry (`VillageSim.step`). A cream badge with its stat icon floats beside it
  (`WorkMoves`, `Config.VillageClient.Train.Badge`).
- **Breeding picker**: Best is the highest Level among free slimes (not working, not in a team).
- Checked: CHECK OK, TYPES OK; StudioTest play (debug "late"): Home mid-run, the run went on from wave 3 to 10 and
  Victory, the Dungeon flag cleared; while away SetTeamExplore team 1 = TEAM_OUT, a second DungeonEnter = IN_RUN; the
  trainee held `work training` for 60 s with energy and fullness unchanged; the Speed badge seen beside it in a shot.
  Not seen: Call back pressed from home, a hungry trainee eating in place (unit test only), the breeding picker's Best
  mark on screen, a phone-sized screen. Not published.

## 2026-11-28 — PUBLISHED: commit aa7dcad is live (the owner overwrote "Goo Lineage V2", place 118370379105805; games API `updated` 2026-11-28T11:19:51Z). Built from a clean worktree of aa7dcad, so the 16 uncommitted files in the main folder (dungeon, arena replay, VfxLib hits, Layout, TierPlate, WorldPacks, ZoneFights and their tests) are NOT live. Save shape unchanged, no server shutdown. Not seen yet: a live server's log.

## 2026-11-28 — gear from the team sheet, HP shown in full (the owner: "trong team view, khi tôi bấm vào từng con slime thì nó sẽ hiện lên bảng thông tin của con slime đó và cho phép tôi thay đổi equipment của con đó trực tiếp ... thông tin HP của slime không được hiển thị đầy đủ")

- A tap anywhere on a member's card in a team's sheet (or its sword) opens that slime's page with its gear slots; the
  page's Back now returns to the same team sheet (`UiBook.openSlime(id, onBack)`), not the book's list.
- The slime page's stat values use the room the name leaves, so HP reads "20,000" instead of "2..."; the bonus pill is
  60 wide (`Config.Ui.SlimeSheet.BonusWidth`) for "+11,000" and up.
- Checked: CHECK OK (942 tests), TYPES OK; StudioTest play (debug "late"): Team 1 sheet, tap on Slime 2's card opened
  its page, HP "20,000 +11,000" seen in a shot, Wooden Sword equipped from it (server log "gear: ... put sword-wood"),
  Back came back to "Team 1 Home" with the new sword in the row. No errors. Not seen: a phone-sized screen.

## 2026-11-28 — PUBLISHED: commit 02dbff2 went live (the owner overwrote "Goo Lineage V2", place 118370379105805; games API `updated` 2026-11-28T05:00:27Z). Save shape unchanged, no server shutdown. Not seen yet: a live server's log and a live save round trip.

## 2026-11-28 — a lighter published place, and Play no longer opens on the old map (the owner: "kiểm tra tổng thể lại toàn bộ và xóa bớt đi những file hoặc asset mà ta không còn cần nữa")

- **Play during loading** used to skip the farm step, so the player stood on the template map until their own village
  was built. `src/first/Loader.client.luau` now always waits for `workspace.Villages.<UserId>` (at most
  `FarmSeconds`), Play or not. Play test: "loaded in 10.7 s (steps 1.5 8.1 ...)".
- **Publish place 22 MB → 13.3 MB**: the work place carried 51 stale `ServerStorage.LibraryKit` copies (~177k
  instances, ~96% of the place) that play tests had saved; the game builds its own at start (`server/LibraryKit.luau`).
  `tools/build_publish.luau` now drops every copy of each listed name, plus the kits only tools read (KitCache,
  FishKit, FoodKit, WorldKit, StudTexture1x1). StudioTest play: one LibraryKit of 2515 models, no errors.
- `src/shared/BossBodies.luau` (122 KB, required by nothing) removed.
- Left for a check before removing: 36 MonsterClips modules no look names (may be future monsters), kit children the
  code never names directly (names may be built), ~400 greybox pieces the stages delete. The repo's art, docs and
  MapWork never ship to players.

## 2026-11-28 — a 30 s trailer for the game's page (the owner: "dựng cho tôi một short video để tôi up lên roblox")

- `store/video/GooLineageV2_trailer.mp4` (clean: footage, music, the title logo at the end) and
  `GooLineageV2_trailer_words.mp4` (plus RAISE / HATCH / BATTLE). 1920x1080, 30 fps, 30.4 s, -13 LUFS. Gitignored:
  the music is Roblox catalog audio and the repo is public.
- Every shot is real play footage recorded in StudioTest with `video_capture` (HUD hidden, a scripted camera):
  the village from above, gardener, pier, training, the bunny secret, a Dual and a Secret hatch, Dungeon fights,
  the Veilgullet boss. Cut on the beat of "Epic Battle Momentum" (93280557270748, 130.8 bpm): the Secret egg bursts
  on the drop; ends on Victory Fanfare (1836473422), both played in Studio and recorded there.
- Roblox's rules for experience videos: 3 uploads a month (rejected ones count), reviewed, real current footage,
  no voice or sung music, no ad claims. The clean cut is the safer one to send.
- Not done: uploading (the owner's click, Creator Hub > the experience > Thumbnails). Not listened to by ear.
- 2026-12-03: Roblox rejected the uploaded trailer (asset 131776786249012, "does not meet the Video Quality
  Guidelines"). Roblox staff on the DevForum: these must be gameplay previews, not trailers (no cinematic cuts, no
  promotional text). Ours had big RAISE / HATCH / BATTLE words, a white flash frame, beat cuts, a logo end card, and
  the HUD hidden. Rebuilt as `store/video/GooLineageV2_gameplay.mp4`: 42.8 s, 1920x1080 (Studio Device Simulator
  set to a 1920x1080 device so the capture is 16:9), 30 fps, 11.6 Mbps, 62 MB, real play in MapWork with the real
  HUD and the game's own audio: a walk round the fountain, a camera turn over the square, the campfire, the Slime
  Book, a slime sent to fish. Straight cuts, no text, no effects. The owner-only Admin and Debug buttons and the
  owner's large avatar wings were hidden for the shots. Not uploaded (the owner's click); 2 of 3 uploads left this
  month.

## 2026-11-28 — one slime a garden bed (the owner: "trong khu làm vườn có 4 garden bed, mỗi slime sẽ làm việc trên 1 garden bed riêng")

- Gardener N tends only bed N (`GardenPlots.choose` with the slot, `GardenPlots.bed`, `Config.Work.GardenPlotsPerBed`
  10); with fewer gardeners than beds the beds are shared out (slot k: beds k, k+slots, ...), never one bed by two.
- Each gardener waits in front of its own bed: the garden stage puts `WorkSpotN` there; the server and the slot card
  read the stage's marker before the map's old `GardenSpot1.WorkSpot1` in the middle of the beds.
- Also: a revive costs `ceil(1 + level / 2)` food (was / 5): 3 at level 4, 11 at 20, 31 at 60.
- Checked: CHECK OK (942 tests), TYPES OK; StudioTest play at garden level 40 with 4 gardeners: every chore on its own
  bed, all four waiting 0.0 studs from their own bed's spot, seen in a shot.

## 2026-11-27 — the game's page on Roblox (the owner: "chúng ta vẫn chưa thiết kế front page và các mục khác cho game trên roblox")

- Live on the Creator Hub (universe 10775623623, place 118370379105805):
  - Name "Goo Lineage V2" and the English description from `store/description.txt` (Open Cloud place PATCH).
  - The icon, approved by Roblox ("Completed").
  - Three thumbnails, each with the title logo: breeding and hatching, the cozy village, the Dungeon fight. All three
    are on the Experience Detail Page; the breeding one is the active Home Page thumbnail.
  - Art: ChatGPT drew it from real game shots plus the owner's slime art. Cut by a scratch script.
  - Files in `store/art/`.
- Fixed: the server size was 50 while the village has 8 home plots (`Config.Map.PlotCount`); player 9 would have been
  kicked ("no free plot"). It is now 8.
- Then, with the owner's yes ("Yes, fill them in"):
  - Genre is Simulation, subgenre Idle. It is locked for 3 months.
  - The content questionnaire is sent:
    - Violence only against fantasy creatures; fantastical, childlike, unrealistic, no blood.
    - No fear, sexual content, gambling, language, substances or crude humour.
    - Digital purchases with paid random items; no trading.
    - Roblox's own chat and safety tools, answered as Roblox's guidance says.
    - All seven Roblox questions answered No.
  - Result: Roblox maturity **Mild** ("Paid Random Items (Policy API Followed), Violence (Repeated/Mild)"), no regional
    limits. The IARC ratings are pending (ESRB preview Everyone 10+; Brazil shows 18 with random items, 14 without).
- Left for the owner:
  - Making the game public.
  - Voice chat is on: his choice.
- Not seen: the public game page itself (the game is private); the breeding thumbnail on the detail page was still
  in moderation.

## 2026-11-27 — analytics and the feedback card (the owner, after publishing to Slime: "Tôi muốn thu thập thêm thông tin người chơi và feedback để có thể điều chỉnh game cho phù hợp với người chơi hơn")

Done (docs/ANALYTICS.md is the full map):
- server/Analytics sends Roblox analytics from the live server: Economy (`Coins` in and out by kind and reason, caught
  in `PlayerData.update` by comparing coins before and after; summed and sent every 60 s and on leaving), the onboarding
  funnel (the 16 tutorial steps, then `done`; a skip is its own `TutorialSkipped` event), and custom events
  `SlimeHatched`, `PackFight`, `DungeonRun`, `Feedback`, `LeftGame`.
- The feedback card: a speech-bubble button left of the trophy (after the tutorial), stars + topic + a 300-character
  line; opens by itself once after 30 min of play; one message every 10 min; filtered by Roblox; kept without name or
  user id in DataStore `Feedback1`, a key a day. Read with `tools/read_feedback.luau`. Icons by ChatGPT (feedback, star,
  star_empty). Save fields `feedbackAt`, `feedbackAsked` (optional, no schema bump).
- Checked: CHECK OK (940 tests, `tests/spec/analytics.luau` new), TYPES OK; a StudioTest play test showed the funnel
  (`01 book` -> `17 done`), the coin flush, a message kept and the cooldown, and the card drawn and answering taps (PC
  view; the phone view was not seen). The reviewer found no blocker; its fixes went in: the analytics can never break a
  save change or a leave (pcall), hatches and pack fights are counted a minute instead of one event each, the card's
  "asked" mark writes the save once.
- Not live yet: it reaches players with the next publish (`lune run tools/build_publish.luau`, the owner publishes).
  Charts fill about a day after the first events.

## 2026-11-27 — clean-up before publishing, Robux reviewed (the owner: "dọn dẹp các file game, xóa bỏ các phần thừa hoặc file tạm ... chuẩn bị cho việc publish game lên roblox. review lại toàn bộ những món có thể bán bằng robux, chuẩn bị các gói để bán bằng robux trong vip shop")

- Cleaned:
  - The three worktrees of 2026-11-22 (`fx-v2`, `monsters-m1`, `ui-tiers`, about 5.9 GB) removed. Their branches are
    merged into main and stay; nothing was uncommitted in them.
  - Out of the game: the 25 Egg Heist pet and 3 boss motion modules (`src/shared/Creatures`) and `BossKit`. No dungeon
    look names a `motion` any more, and the release build already dropped the MonsterKit they moved. Git history has
    them.
  - Set aside in `_archive/2026-11-27/` (ignored, still on disk): the work place's backup of 2026-10-30 (62 MB), 17
    particle check renders from `art/vfx`, and a second copy of the Kenney mini-dungeon zip from the repo root.
  - 46 Granary Blender exports that a later run had rewritten at the same size went back to the committed copies.
    `pieces.json` is kept and committed: it holds the measurements of the six civic pieces (cottages, water tower,
    town hall, inn, bandstand, forge).
  - Type fixes in `DockStages` and `monster_lane` (annotations only).
- Robux: `docs/MONETIZATION.md` §7. All 22 approved goods still fit the game (all still id 0). Three new goods are
  PROPOSED, awaiting the owner: Big Vault (pass, 99), Bigger Ranch Plus (pass, 129), Boost Trio (product, 59). The
  approved cosmetics (§6) are not built. The 16 shop icons are 256 px; the Creator Hub needs 512.
- Checks:
  - CHECK OK (930 passed).
  - TYPES OK.
  - `lune run tools/build_publish.luau`: PUBLISH PLACE OK. The debug menu and 12 work stages were left out.
- Not verified: no Studio play test after the clean-up (only the modules no look uses were removed).
- The owner approved all three ("Duyệt cả 3"). They are built:
  - In `Config.Robux.Products`: `ranch2`, `vault` and `boostTrio`, id 0 (SOON).
  - In the logic: `Boosts.vaultFactor` / `offlineSeconds`, `Village.farmCoinCap`, a bundle branch in `Products.grant`.
  - In the shop: one Bigger Ranch at a time, the Big Vault's and the trio's effect lines, "Save 23%" from real prices.
  - CHECK OK (933 passed, 3 new tests in `purchases`). TYPES OK.
  - Not seen: the new cards on screen (no Studio test).
  - The `reviewer` agent still has to read the receipt path before any publish.
- Icons ("Làm icon ngay"), all by ChatGPT, keyed and cut with `tools/chatgpt/cut_icon_grid.py`:
  - Nine new in-game icons (`art/icons/`, uploaded, ids in `Config.Ui.Icons`). The goods that shared a picture now
    have their own: Luck x2 clover, x4 horseshoe, x8 star, Big Vault, Boost Trio, Spin Bundle, Spin Crate, Extra
    Team Plus, Bigger Ranch Plus.
  - All 25 Creator Hub pictures at 512 px in `art/store/<icon>.png`. The 16 old ones are redrawn from themselves,
    same design. Every picture fits inside a circle, because the store crops game passes round.
  - CHECK OK (933 passed).
  - Seen in a MapWork play test at the VIP counter: the pass, gold and boost tabs show the new icons, the Big Vault
    line ("Vault x2 16h away") and Boost Trio's "Save 23%". The spins were hidden: Studio gave no region answer.
- `reviewer` read the whole receipt path. It found no blocker.
  - Fixed: a pass bought while the join check is still asking Roblox is never taken back by that check's older
    "no" (`Purchases.boughtHere`).
  - Fixed: a wrong comment in `Config.Robux`.
  - Left as is:
    - A Plus pass bought on the game's web page skips its "requires": the buyer still gets what it gives.
    - A Big Vault bought while offline counts from the next join.
    - Grants swap the farm's tables, the way `VillageSim` already does every tick.
- The 25 goods exist on Roblox ("Use Slime": the game's experience is "Slime", universe 10775623623, place
  118370379105805; the real game is published over it and renamed later).
  - Created with Open Cloud through the Slime Studio's MCP (`open_cloud_invoke`): 9 game passes, 16 developer
    products. Each has its approved price, its `art/store` picture and a short English description. All are for sale,
    with Managed pricing and trials off.
  - Read back from the lists: every price matches.
  - The ids are in `Config.Robux.Products`, and the `purchases` test now asks for one own id each. CHECK OK.
  - Not tried: a real purchase. They work only inside that universe, so first the game is published to "Slime".
- Next:
  - Publish the game to "Slime" (skill `publish`; the owner clicks Studio's Publish dialog). Rename the experience to
    "Goo Lineage V2" (his setting).
  - Then the owner makes the test purchases: one cheap product (Quest Reroll, 9) and one pass (Lucky Clover, 19).
  - The owner decides on building the cosmetics.
- Follow-up: the `monster_lane` annotation also belongs in `C:\roblox-vfx-library` (a session started there).

## 2026-11-27 — the Index's cards hold gifts (the owner: "thêm phần thưởng khi unlock các màu trong index")

- Each kind found holds a gift on its own Index card, claimed once by tapping the card (gold card, the gift's pictures
  over its foot; plain card once taken): a colour 1 spin; a Dual 10 min luck + 1 Core Fragment; a Material 1 spin + 5
  Iron Ore; a Secret 1 spin + 1 Monster Core (`Config.Index.Gifts`). The coins paid at the find stay as they were. The
  slime book's button carries a red count of the gifts waiting (after the tutorial). Save: `rewards.index`
  ("<bucket>/<id>" keys), repaired, no schema step. Rules `Rewards.claimIndex` / `indexState` / `indexReady`, request
  `ClaimIndex`.
- Checks: CHECK OK (930 passed, 3 new in `index_reward`). MapWork play test with the "late" preset: 11 colour cards gold
  with "spin x1", the book badge 9+, Red claimed (prize card "spin x1", the card turned plain, log `ClaimIndex red`), no
  new error. `types.ps1`: 9 findings, all in files not touched here (`DockStages`, `monster_lane`).
- Not seen: the Duals, Secrets and Materials tabs' gifts on screen (the test farm had none found); a phone frame.

## 2026-11-27 — every weapon its own skills (the owner: "mỗi một item sẽ có một bộ skill riêng, item có rarity cao hơn thì có nhiều skills hơn"; "chúng có thể chung basic skills nhưng những cấp sau thì sẽ có những skill hoành tráng và đẹp hơn")

- Done: slot 1 is the family's shared basic skill, slots 2+ the weapon's own; 1/2/3/4/4 skills for
  Common/Uncommon/Epic/Mythic/Legendary, plus the trait on Legendary (`docs/WEAPONS.md` §3.8, commit `20f970e`). Each of
  the 54 own skills wears a VFX library look and its own sound (commit `6fdbbb1`). The Bag shows a material's name and
  where it drops only (commit `4b7d675`). The King Goo and monster effects are merged into the VFX library (library
  commit `b39991f`), so an import no longer wipes them.
- **Parked by the owner (2026-11-27: "thôi chưa cần dựng skills làm gì, cứ lưu lại rồi tôi sẽ làm sau này"):** 25 own
  skills still borrow a near library look and need art of their own (ChatGPT): rune_cleave, rune_sever, daylight_arc,
  iron_bash, sticky_slam, goo_wall, goo_fortress, crown_bash, bastion_of_kings, whirling_volley, starfall, lunar_volley,
  moon_snare, moonfall, astral_frost, astral_meteor, moonlit_ring, enchanted_ward, petal_ward, lifebloom_sanctuary,
  bark_ward, everbloom_grove, hex_flask/grand_hex, gilded_curse, grand_tonic, grand_catalyst. Do not start it until
  the owner asks.
- Not seen yet: the Skills card on screen, and the new skill effects inside real fights.

## 2026-11-27 — King Goo wears the VFX library's skills (the owner: "tôi đã xem và thấy không hài lòng. bạn thử tìm trong thư viện VFX có bộ skills nào đẹp và phù hợp không thì lấy ra dùng đi, hoặc có thể ghép nhiều hiệu ứng có sẵn trong đó thành một skill hoàn chỉnh với hiệu ứng đẹp mắt")

- Each special is now made of finished library skills (`ConfigDungeon` `Fx.Monsters.king_goo.skills`, played by the new
  `ZombieFight.playArt`, each timed so its own blow lands with the hit):
  - royal_slam: the Gilded Compression charge (`guardian_bash_charge` lv3), then `mega_impact` halfway down the cone.
  - prism_ray: `holy_charge`, then `holy_sword_barrage` (gold seal, sword volley, beam) down the lane.
  - goo_tide: `tidal_charge`, then four `tidal_surge` waves rising round him.
  - crown_nova: the Sovereign Bastion charge (`guardian_bulwark_charge` lv3), then three `holy_sword_rain` lv3.
  - crown_barrage: `holy_charge`, his crown's shards lobbed, `cghow_ice_spikes` where each lands.
  - prismatic_ward: the Crown of Dawn (`healer_sanctuary_charge` lv3), then the pearl-glass ward (`healer_ward_charge` lv3).
- The ground warnings stay the soft royal marks. His court is unchanged.
- 7 library effects were copied into `src/shared/VfxLib/Effects/skill/` and `IMPORTED.json` by hand. `import.ps1`
  would drop the game-only `monster_*` effects that are not in the library yet.
- Checks:
  - CHECK OK (921 passed).
  - In MapWork Edit, single plays at the game camera: the tides, sword rains and barrage were seen.
  - A real fight was played in MapWork (the Heart unlocked in the place only, then put back and checked): the sword
    lines, magic circles, the ward bubble and ice crystals were seen on King Goo. No fight-effect warnings in the log.
- Not verified:
  - Each skill was not singled out in the fight.
  - Phone frame rate not measured.
- Still to do: the `monster_*` effects must go back into `C:\roblox-vfx-library` (a session started there).

## 2026-11-27 — King Goo's effects soft, round and deep (the owner: "một số hiệu ứng có góc cạnh rất rõ ràng ... hãy làm mờ dần ở phần rìa mép và chuyển phần hình ảnh sang dạng hình tròn đều ... nhiều skills không có chiều sâu")

- Ground warnings drawn only in soft round pictures that fade at their rims:
  - Lanes and cones (`skill.monster_lane`, every map): a chain of soft stretched discs, no straight side.
  - King Goo's circles (`skill.monster_mark` royal, `royal_safe`, `royal_field`): flat beams, so they are drawn at their true size.
- Found and fixed: a particle is held to the budget's 20 studs, so every circle wider than 20 showed about half its real ground.
  - Goo Tide showed 20 of 52 studs, the Crown Nova 20 of 200, and the other maps' boss circles (13 to 19 studs radius) about 10.
  - The other maps now get a soft edge ring beam in their own colour at the true size; their seals are unchanged.
- His nine specials (`monster_special`) and his wind-ups (`monster_windup`) are written in real studs at the scale the game plays them. Each has three layers:
  - a soft round ground (beams);
  - things standing up (splashes, crystals, light shafts);
  - bits in the air.
  - Wind-up pieces start outside his body instead of inside it.
- Studio lessons:
  - A Decal on a Transparency=1 part is sorted with the effects and hid them from an oblique camera. The Heart's medallion now sits on its opaque stone.
  - LightEmission on a deep colour over a pale floor washes it to white: 0 there.
  - A flat beam's lift grows with its scale: at scale 20 the field's wash floated 2.4 studs up and covered the safe ring.
  - A whole-field disc at the usual see-through turned the arena into one flat gold sheet: now faint, and the racing rings carry the wave.
- Proved:
  - `check.ps1` CHECK OK (921 passed).
  - The validation script: 580 ok, 0 failed. It checks real sizes, ground discs against their ground, and budgets.
  - In MapWork, shot from the game's camera with red guides at the real radius: the lane and cone, the royal circle, the Crown Nova's field and safe ring (21), Goo Tide (52 across, on the guides), a boss circle of 16 on two maps, the Royal Slam, the Crown Nova burst, the Prism Ray, Facet Quake and Crown Barrage.
- Not verified:
  - The wind-ups and the Prismatic Ward on his body.
  - The other maps' edge rings on their own floors.
  - The particles' timing (stills catch beams better than bursts).
  - Phones, and the owner's look.
- Found, not done:
  - `StandIn.Sizes` has no `worldboss`, so King Goo counts as a normal-size monster for knockback weight, heavy moves and death size, and his ward and wind-ups play at scale 1.
  - Adding `worldboss = 10` would also need the King Goo wind-ups and `WARD` divided by 2.2.

## 2026-11-27 — boss skills, step 6b: King Goo looks like a World Boss (the owner: "Làm 6b")

- His own effects (`docs/WEAPONS.md` §5e "His looks"): a new element `royal`, the nine specials of King Goo and his
  court each with their own wind-up and release, four new hit effects (his goo orb, his fall, his entrance), a goo
  slow, the Crown Nova's safe ring round him. About 30-50 particles a wind-up and 8-33 a release, under the 120 a
  special may cost.
- His entrance: 2 s (`Config.Raid.Intro`) in which he strikes nothing, roars and his crown's light rises, with the
  World Boss plate and banner. The plate, the bar in four parts and the Heart's music were already there.
- Found in the Studio runs and fixed: the Prism Ray left dark square tiles on the floor (`rainbow_flare` is drawn on
  black but was not marked so: now marked, so it is always added, in every effect that wears it); his goo orb flew
  bigger than two slimes (now about one); a boss whose fight ended inside a wind-up kept its gold glow on (any
  monster's: the glow now goes a second after, as the slimes' did).
- Proved: `check.ps1` CHECK OK (921 passed; world_boss: nothing struck or cast through his entrance; monster_fx: his
  and his court's specials all have looks); a validation script over every new look: 219 ok, 0 failed (textures,
  variants, flights). Three MapWork plays (the Heart unlocked and King Goo weakened in the place only, put back and
  saved): his roar and the WORLD BOSS banner as he came in, the Royal Slam's cone and flash, the Prism Ray's line and
  rainbow, the Crown Barrage's marks, the court called; no script error from this work.
- Not verified: the Crown Nova (its whole-field mark and safe ring), the Prismatic Ward on him and his fall were not
  caught on camera; the entrance's light (the roar was seen, the `arrive` look not made out); phones; the owner's look.
- To the VFX library: still to go in (a session in `C:\roblox-vfx-library`); until then an `import.ps1 --update` would
  drop the new files.
- Next: 6c (the Heart Raid for several players) when the owner says so.

## 2026-11-27 — boss skills, step 6a: King Goo guards the Heart (the owner: "chuẩn bị cho world boss ở trung tâm bản đồ")

- Step 6 is split in five (`docs/BOSS-SKILLS-PLAN.md` §7): 6a his rules (this entry), 6b his effects, plate, intro and
  music, 6c the Heart Raid for several players, 6d Queen Nyx, 6e the weekly board.
- The Heart's fight is King Goo alone (`Config.World.Zones.heart`, still locked behind the three Thrones), no longer the
  four region bosses in turn. He and his court live in `Config.Raid` (`src/shared/ConfigRaid.luau`; `docs/WEAPONS.md`
  §5e "The World Boss"): role `worldboss`, he never walks (his bolt reaches the whole field), six specials (Royal Slam,
  Prism Ray through the healthiest slime, Goo Tide, Crown Nova over the whole field that spares the slimes close to
  him, Crown Barrage, Prismatic Ward), phases at 70 / 40 / 15% that teach specials and call the Royal Lancer, the Ring
  Keeper and the Gemstone Golem (at most 2 at once; they fall with him), a frenzy after 150 s.
- Found in the Studio run and fixed: he was drawn 41 studs tall (look height 24 x 1.725), filling the screen with the
  slimes fighting inside his body. Now 24 studs tall (look height 14: 7 slimes, about the Heart's guardian statues) with
  a `girth` of 9 studs: `Combat` measures distances to his skin, so slimes stand and strike outside his body and his
  court comes outside it. That made the fight harder (win 45% -> 25%), so his blow went from x6.7 to x6.2.
- Proved: `check.ps1` CHECK OK (920 passed, 0 failed; new `tests/spec/world_boss.luau`); `lune run
  tools/balance/zone_sim.luau 20 plain 0.5 heart`: win 53% at team level, 27% four levels below, 63% four above, a won
  fight 143 s. In a MapWork play (the Heart unlocked and King Goo weakened in the work place only, both put back
  before saving): he stands at the Heart 25.8 x 24.1 x 22.7 studs with his name and a bar in four parts; living slimes
  13-16 studs from his middle; the Royal Lancer came at 70% 14.7 studs from his middle and the Ring Keeper at 40%;
  no script error from this work in the console.
- Not verified: the Gemstone Golem's call at 15%, the frenzy and a full-strength win in Studio; his six specials have
  no art of their own yet (6b); phones; the court is called at plain strength, without the zone's `power`; `types.ps1`
  still reports 8 findings, all in `src/server/DockStages.luau` (not this work). The Royal Lancer was grey for a moment
  as it appeared (its picture loading, or the white flash of a hit: not looked into).
- Next: 6b (effects for his six specials and the court's three through the VFX library, his plate, a 2 s intro, his
  music) when the owner says so.

## 2026-11-26 — boss skills, step 5: phases by health, monsters called, enraged after 120 s (the owner: "làm tiếp đi")

- Bosses change as their health falls (`docs/WEAPONS.md` §5e "Phases"): a special traded for a wider or quicker one,
  harder blows, a monster of the map called beside them; a region boss still up after 120 s is enraged. The client
  swells the boss and floats "Stronger!" / "Enraged!". The server adds a called monster to the wave (no drops, not in
  a zone's guard fight).
- Proved: `check.ps1` CHECK OK (906; boss_area: each phase once, traded, harder, called; enraged once after 120 s and
  never a mini-boss; every phase's swap and summon exist on its map); TYPES OK on Combat, server Dungeon, ZombieFight;
  `class_sim.luau 40 bosses 20 <map>` with the phases: Meadow mini 87/80%, bosses 52/46%; Grove 93/84%, 49/52%; Lava
  91/88%, 47/56%; Ice 88/85%, 56/51%.
- Not verified: nothing run in Studio (the owner looks in game himself): the swell and the words, a called monster
  coming in beside its boss; phones. The plan's Vineclot, Mucogrip, Slagspawn and Hailburst have no model yet, so
  those four calls are left out.
- Next: step 6 (King Goo and Queen Nyx with the Heart Raid) when the owner says so.

## 2026-11-26 — boss skills, step 4: Ember Lava and Frozen Ice (the owner: "ok làm nốt những vùng còn lại đi")

- Every region's bosses now fight with their plan's skill sets (`docs/WEAPONS.md` §5e "Ember Lava and Frozen Ice"):
  Magmaw, Calderos, Rimetusk and Frostmaw remade as area specials (Rime Stomp replaces Frost Breath); four new, each
  taking turns by level with the first two: **Emberclot** and **Glazeglut** (mini-bosses), **Cruciblob** and
  **Glaciergut** (bosses). New in `Combat`: `back` (a cone or line behind the caster), `lanes` + `gap` (lines side by
  side; with no places a foe is struck once) and kind `shell` (a barrier of `share` of its health, drawn as a guard).
- Proved: `check.ps1` CHECK OK (903; boss_area: every region's boss lands each of its specials, the Glaciergut's
  shell, the turn-taking of all four maps, `back` and `lanes`, a shell's barrier; two older Lava and Ice tests moved off
  the old skills); TYPES OK on Combat; `class_sim.luau 40 bosses 20 lava`: Magmaw beaten about 91%, Emberclot
  88%, Calderos 47%, Cruciblob 52%; `... ice`: Rimetusk 88%, Glazeglut 85%, Frostmaw 56%, Glaciergut 52%.
- To the VFX library (main 7b523ed): `hit.lava_ember`, `hit.lava_crucible`, `hit.ice_glaze`, `hit.ice_glacier`, 11
  wind-up and special variants, two lobs and an ember slow. The library's session found that several older ice effects
  wear a picture that is really a sheet of eyes (`ice_shards_flip`): left as they were, a job for the library.
- Not verified: nothing was run in Studio (the owner, 2026-11-26: no clips needed, he looks in game himself); the new
  bosses' meshes, textures and effects in a real fight; phones.
- Next: steps 5 and 6 (HP phases, summons) when the owner says so.

## 2026-11-26 — boss skills, step 4: the Mushroom Grove (the owner: "Tiếp tục làm vùng Mushroom Grove đi")

- The Grove's bosses fight with their plan's skill sets (`docs/WEAPONS.md` §5e "The Mushroom Grove"), areas wide from
  the start: Sporegorge (Spore Burst circle, Gorge Bite spat behind it), Hollowheart (Den Slam on its target's ground,
  Root Grasp under three, Heart Pulse round itself). Two new: **Duskglob** (mini-boss: Murk Ring, Gloom Flare) and
  **Veilgullet** (boss: Spore Lance, Veil Spill, Mold Drain). New in `Combat`: pools an area leaves behind (`linger`,
  `tick`, `pool`; slimes walk out of one they noticed) and `drain` (a blow that heals its caster). A def's `strength`
  multiplies one boss's attack (the def's `attack` was never read: stats come from level and role).
- Proved: `check.ps1` CHECK OK (901; boss_area: every Meadow and Grove boss lands each of its specials, the turn-taking,
  a pool's bites, a drain's heal; four older tests moved off the Grove's old skills); TYPES OK on Combat;
  `class_sim.luau 40 bosses 20 mushroom` (a boss's strength now counts only in its own fights): Sporegorge beaten
  about 93%, Duskglob 84%, Hollowheart 50%, Veilgullet 55%. A Studio run in MapWork (the boss and the mini-boss on wave
  1 with 3000x health, in the place only, never committed, the code put back and checked): the Veilgullet's lance and
  splats and the Duskglob's ring and flare seen, both on their own meshes, matte Fabric; no new errors. Videos:
  `C:\tmp\veilgullet-skills.mp4`, `C:\tmp\duskglob-skills.mp4`.
- To the VFX library: `hit.dark_dusk`, `hit.dark_veil`, `skill.monster_bolt`, five skill variants and a `veil_spill`
  lob (library main b0933b3).
- Not verified: the owner's look; Sporegorge and Hollowheart not filmed; a clear shot of a pool lying 3 s and of the
  drain's glow (the slimes crowd the boss, so the "farthest" spots land close to it); the Veilgullet's texture was
  still being prepared by Roblox at first load (it showed a moment later); phones.
- Next: Ember Lava, then Frozen Ice, the same way.

## 2026-11-26 — bosses: wider areas, slimes dodge less well (the owner, after watching fights)

- The owner: the slimes dodged the bosses so well they were hardly hurt; "tăng diện tích cho những đòn AOE và giảm độ
  thông minh trong việc né đòn của slime xuống một chút". Done: every Meadow boss area about 1.3x wider (`docs/WEAPONS.md`
  §5e); a slime sees a mark only 0.5 s after it is laid and an area's part at all 70% of the time
  (`Config.Classes.Stand.DodgeReact`, `DodgeChance`, `Combat.markedOf`). Each blow a little softer to keep his win rates
  (`RoleAttack` mini-boss 15 to 12.5, boss 4.5 to 3.8).
- Proved: `check.ps1` CHECK OK (899); TYPES OK on Combat; `class_sim.luau 40 bosses`: the slimes are struck by a boss's
  special about twice as often (Bramblehorn 5-7 to 11-13 a fight for GWRH and GMMH), mini-bosses beaten about 90%,
  bosses about 53%.
- Not verified: seen in Studio; `class_sim dungeon` best levels not measured again; phones.

## 2026-11-26 — boss skills, step 4: the Sunny Meadow (the owner: "Duyệt, làm bước 4")

- The Meadow's bosses fight with their plan's skill sets (`docs/WEAPONS.md` §5e "The Sunny Meadow"): Rotbloom's
  Pollen Shockwave is now a 3-phase circle round itself; two new monsters join, **Mossgorge** (mini-boss: Root Lash
  cone with a throw and slow, Pollen Volley lobbed onto two far slimes) and **Thornmaw** (boss: Briar Arc cone, Spine
  Ring round itself, Buried Seed sprouting under two far slimes). A map's two mini-bosses and two bosses take turns by
  level (`Dungeon.plan`, only the ones whose model is loaded). Their bodies wear a real material, never plastic
  (the owner: "không dùng texture plastic"): Mossgorge Grass, Thornmaw Wood (a look's `material` in `ClipRig`).
- Bosses hit harder (the owner: "boss khó đánh là đương nhiên ... tỷ lệ thắng chừng 50% là được rồi"): a new
  `RoleAttack` (mini-boss x15, boss x4.5), HP unchanged. The dungeon is harder for it and stays so, as he said.
- Proved: `check.ps1` CHECK OK (899; boss_area: every Meadow boss lands each of its specials, the turn-taking);
  TYPES OK on Dungeon and ClipRig; `class_sim.luau 40 bosses` (new part, 4 teams at their best level): mini-bosses
  beaten about 90% (Rotbloom 90-100%, Mossgorge 48-100%), bosses about 50% (Bramblehorn 17-67%, Thornmaw 34-57%),
  boss fights 45-75 s. `class_sim 40 dungeon` best levels: GWRH 23 to 20, GMMH 25 to 19, GGHA 23 to 19, bramble GWRH
  40 to 31, AAAA 7 to 12. A Studio run in MapWork (the boss and mini wave on wave 1 in the place only, never
  committed): Thornmaw's three skills and Mossgorge's two seen in turn, bark matte Wood and moss Grass; no new errors.
  Videos: `C:\tmp\thornmaw-skills.mp4`, `C:\tmp\mossgorge-skills.mp4`.
- To the VFX library: `hit.green_moss`, `hit.green_thorn`, `skill.monster_lob` and the five new skill variants went
  in through a library session (library main 7c48f39), the four regulars' game-only variants folded in first.
- Not verified: the owner's look; Rotbloom and Bramblehorn not filmed this round; phones. The Mini Boss stays near 90%
  (the 50% is read as the region boss only).
- Next: the Mushroom Grove, then Lava and Ice, the same way.

## 2026-11-26 — boss skills, step 3: the Bramblehorn pilot (the owner: "Làm bước 3")

- The Bramblehorn fights with its plan's three skills, picked by the fight (`Config.Dungeon.Skills`, `docs/WEAPONS.md`
  §5e "The Bramblehorn"): **Thorn Charge** (a 20-stud lane through its target, 1.4 s charge; it rushes 14 studs down
  it in 0.5 s, the one at the end struck at x2, everyone struck thrown 4 studs off the lane), **Bramble Burst** (an
  11-stud circle round itself, only when 2 slimes crowd it; stun 0.4) and **Horn Toss** (its target, 1 s, tossed over
  its back to land 12 studs behind it). New in `Combat`: `rush`, `tip`, `throw`, `toss` (a "move" event with its
  `arc`); the client flies a thrown or tossed body in that arc and a walk sent meanwhile waits till it lands
  (`ZombieFight.walk`). The old splash Thorn Charge (`Config.Combat.Skills.bramblehorn`) is gone.
- Proved: `check.ps1` CHECK OK (897; 2 new in `boss_area`, five checks moved off the Bramblehorn's old skills);
  `types.ps1` TYPES OK on ZombieFight and Combat; `class_sim.luau 40 dungeon` before and after: every team clears the
  same best level (HHHH 9 to 10), waves a level up within 0.1 but HHHH 6.2 to 5.3. A Studio run in MapWork (the boss
  on wave 1 and 3000x health in the place only, never committed): the boss used all three in turn about every 3 s,
  its lane under the charge, the rush along it, the burst's ring and thorns, the toss; no new errors. The first run
  showed the rush and the toss cut short on screen (the walk the server sends next started at once): fixed and seen
  again. Video: `C:\tmp\bramblehorn-skills.mp4`.
- Not verified: the owner's look and approval of the style (the plan's proof of this step); a clear close shot of the
  toss in the air (the slimes are small beside the boss at the game's camera); phones.
- Next: the owner looks in Studio and approves or marks changes; then step 4, region by region.

## 2026-11-26 — boss skills, step 2: the three phases drawn (the owner: "Làm bước 2")

- The client draws an area special (`docs/WEAPONS.md` §5e "Drawn"): the charge marks every part of its ground till the
  release (`skill.monster_mark` on circles, spots and a ring's two edges, replayed through a long charge; the new
  `skill.monster_lane` on lines and cones, one design per map and a cone of each), the body's charge art and glow; the
  "release" event fades them, flashes the body and flies its `fly` art; each part's impact plays its `release` art and
  `skill.monster_impact` as it lands, and every slime struck its `hit` art, the burst's hit-stop and flash, at once.
  Numbers in `Config.Dungeon.Fx.Area`.
- Fixed: a monster whose first special has no `every` (a special picked by the fight) crashed the fight
  (`Combat` unit start); the boss_area tests now use specials without `every`.
- Proved: `check.ps1` CHECK OK (895); `types.ps1 src/client/ZombieFight.luau` TYPES OK; a Studio run in MapWork (a
  Meadow monster given a test cone, ring and spots in the place only, never committed): the cone's lane measured 14
  studs long, 16.2 wide at its end, lying flat; shots of the spots' marks under the slimes, the cone's lane and the
  impact under the slimes struck; no new client errors.
- Not verified: the ring's two edges in a clear shot; any `fly` or `hit` art (no special names one yet); the Grove, Lava
  and Ice lanes by eye; MapWork could not be saved (Studio's file save failed; it only holds the repo's code).
- To the VFX library: `skill.monster_lane` went into `C:\roblox-vfx-library` unchanged (library main 9614ab8).
- Next: step 3, the Bramblehorn pilot (its own skill set and art), when the owner says so.

## 2026-11-26 — boss skills, step 1: the engine (the owner: "Duyệt, làm bước 1")

- The owner approved the boss skills plan (`docs/BOSS-SKILLS-PLAN.md`: every boss's skill set, each in three phases).
  Step 1, the server: a special of kind `area` fixes its ground as its charge begins (circle, ring, cone, line, spots),
  lets go with a "release" event and strikes whoever stands there when its flight ends; monsters with `cooldown`
  specials pick them by the fight (`Config.Dungeon.BossSkillGap` 3 s); classed slimes step off every shape, the target
  too (`docs/WEAPONS.md` §5e, `Combat` `zoneOf`, `letGo`, `strikeStep`, `chosenKey`, `markedOf`).
- Proved: `check.ps1` CHECK OK (895 tests, 6 new in `tests/spec/boss_area.luau`); `types.ps1` TYPES OK on Combat;
  `class_sim.luau 20 dungeon` the same as §5d for every team (RRRR 20, GWRH wood 23 / bramble 40, GMMH 25, GGHA 23,
  WRMA 17, WWWW 16, MMMM 17, GGGG 11, HHHH 9, AAAA 7): no boss uses the kind yet.
- Not verified: anything in Studio (nothing there changes until a boss uses the kind; the client draws the new events
  in step 2).
- Next: step 2, the client's three phases, when the owner says so.

## 2026-11-26 — big fight numbers (the owner: "Nhân 100 lần")

- Blows of 1-3 looked weak (DamageScale 0.18 keeps fights long). Every blow, heal and HP the player sees is now
  `Config.Combat.ShowScale` (100) times the real one; fights are reckoned as before. `UiKit.shown` formats them; used by
  the floating numbers (`ZombieFight`) and the HP on the slime sheet, card, list tiles, team sheet, gear and Smithy
  (`UiSlimeList.stat`). ATK, DEF and SPD are shown as they were.
- Proved: `check.ps1` CHECK OK; `types.ps1 src/client` TYPES OK; Play in MapWork, meadow level 1: the floating numbers
  read -498, -505, -657, -712; no client errors.
- Not verified: a screenshot with the numbers in the air (the team kills too fast for the capture), the HP on each
  sheet seen by eye.

## 2026-11-26 — class brains, step 3: the team together (the owner: "Làm bước 3")

- Classed slimes step off the ground a boss or mini-boss marks before its special lands (not the target, not a
  Guardian, only when they can get out in time) and wait at its edge; Guardians, Warriors, Rangers, Mages and
  Alchemists favour a foe on a hurt or mobbed team-mate (`docs/WEAPONS.md` §5d, `Config.Classes.Stand.DodgeMargin`,
  `Config.Classes.Aim` `hurt`/`mobbed`, `Combat` `markedOf`, `walkRate`, `aimScore`).
- Proved: `check.ps1` CHECK OK (889 tests, 2 new in `tests/spec/classes.luau`); `types.ps1` TYPES OK on Combat;
  class_sim dungeon step 2 vs step 3 in §5d (RRRR 18 -> 20, bramble GWRH 37 -> 40, GGGG 13 -> 11, the rest unchanged);
  Play in MapWork: the `late` team through all 10 waves of meadow level 5 with no game error on server or client.
- Not verified: the dodge seen by eye in Studio (the debug team wins before a boss winds up long enough to watch).

## 2026-11-26 — class brains, step 2: whom each class strikes (the owner: "Làm bước 2")

- A classed slime in a positional fight scores every foe by its class and goes for the best; it looks again every
  second and changes only for a clearly better foe (`docs/WEAPONS.md` §5c, `Config.Classes.Aim`, `Combat` `aimScore`,
  `bestFoe`, `pick`, `targetOf`).
- Proved: `check.ps1` CHECK OK (887 tests, 2 new in `tests/spec/classes.luau`); `types.ps1` TYPES OK on Combat;
  class_sim dungeon step 1 vs step 2 in §5c (most teams +1, Healer-only 0 -> 9, bramble GWRH 40 -> 37); Play in
  MapWork: team 1 of the `late` preset (Warrior, Guardian, Ranger, Mage, level 80) against the level-76 pack p3x6 in the
  open world: no game errors on server or client, the Guardian stood between the pack and the Ranger and Mage.
- Not verified: a Studio fight long enough to watch a target change or a fall-back (every debug team wins in seconds).

## 2026-11-26 — class brains, step 1: where each class stands (the owner: "nâng cấp AI chiến thuật cho từng class")

- The owner approved a 3-step plan (1 where each class stands and falling back, 2 whom to strike by score, 3 the team
  acting together); he said "Làm bước 1". Rules in `docs/WEAPONS.md` §5b, numbers in `Config.Classes.Stand`, code in
  `shared/Combat` (`stand`, `placeOf`, `shieldOf`, `chaserOf`, `havenOf`; `walk`'s step became `stepTo`; `hop` leans
  toward the shield). Guardian between its target and the squishies; Ranger/Mage behind the shield at reach; Healer and
  Alchemist 6 behind the shield and run to it when chased; Ranger steps back from a melee chaser; under 30% health a
  slime (not Guardian/Healer) falls back to a living Healer until 55%.
- Proved: `check.ps1` CHECK OK (885 tests, 4 new in `tests/spec/classes.luau`, each fails without the change);
  `types.ps1` TYPES OK on Combat; class_sim dungeon before/after (mixed teams +1 to +4 levels, §5b); Play in MapWork, a
  level-1 run with team 1 of the `late` preset (Warrior, Guardian, Ranger, Mage): no errors, Ranger and Mage kept ~20
  studs from the foes behind the Guardian.
- Not verified: falling back and the Healer/Alchemist places in Studio (the test team had no Healer or Alchemist, and the
  level-1 monsters died before reaching anyone); the Arena replay with the new moves.
- Next: step 2 when the owner says so.

## 2026-11-26 — slime work in the village's houses after the landmark rebuild (the owner: "một số hành động của slime không còn hoạt động nữa")

- Training: the trainees stood still. `client/WorkMoves` looked for the old kit's DummyBody / PunchingBag / ArcheryTarget;
  the rebuilt yard wears `TrainDummy{era}`, `PunchBag{era}`, `ArcheryButt{era}`. It now finds those (the butt is shot
  at with goo, the others lunged at and rocked). The yard's mats now open with the work slots (11, 21, 31; a 4th mat
  at 31): slot 2 had no mat at levels 11-20 and slot 4 never had one. The mats are 1.8 m across (were 1.26 m: the
  scale-checker found a slime covered its mat), the map's own first mat too.
- Breeding: the hall's models `Incubator{era}` share their names with the markers `Incubator1/2`, so a spot or an egg
  could take the model's place (another incubator). `Spots` and the client's egg drawing now prefer the marker.
- Kitchen, garden, breeding (courting, laying, hatching) checked working in Play at levels 16 and 40; nothing to fix there.
- Proved: CHECK OK (881), TYPES OK on the changed files; Play in MapWork at village 16 and 40: a trainee lunged 4.85
  studs at the bag (the code run on the slot-1 trainee lunged at the dummy, 3.9 studs), training spots 2 at level 16 and
  4 at level 40, incubator spots on their markers; `prop_scale` at Training 31 and 40 all ok; scale-checker on the
  mats: `SCALE OK`. Not verified: a phone, the owner's own save.

## 2026-11-25 — sound and music, everywhere (the owner: "tôi muốn chất lượng âm thanh chân thực nhất có thể")

- Design `docs/SOUND.md`. Only Roblox's licensed libraries: Pro Sound Effects (real recordings) for every effect, bed,
  call and loop; APM / DistroKid for music; found by creator with `tools/sound/search.js` (the open store is full of
  ripped game audio). `src/shared/ConfigSound.luau`: 16 music lists (each place, each Dungeon map, fight, boss, mega,
  arena), 9 stingers, 13 day/night beds, 6 calls, 12 positional loops, 112 effect keys, 497 ids, all loading.
- `client/SoundKit` (one way to play: takes never twice running, pitch and volume jitter, cooldowns, 24 voices, 140-stud
  hearing, ducking, groups Master/Music/Ambience/World/Combat/Ui with a compressor), `client/SoundScape` (music by place
  with rests and crossfades, fight music over it, beds by day and night crossfaded, calls from random sides, reverb by
  place, the nearest 6 sound sources: river and sea emitters that follow you, fountains, fires, torches, mills, flags,
  the forge, portals), pure rules in `shared/SoundRules` (tests/spec/sound.luau). Hooks in fights (swings by weapon,
  hits by kind and element, crits, guards, skill charge/release/impact by element, heals, statuses, dodges, falls,
  monster voices by body, boss roars, wave horns, victory/defeat), the Dungeon and Arena, hatches, farm work, upgrades,
  screens, rewards, levels. Vetoes kept: no sound per slime hop or landing, none when a monster dies.
- Proved: `CHECK OK` (881 passed); every id preloaded in Studio, 0 failures; a Play in MapWork walked market, mushroom,
  ember, frost, Heart and meadow: each its own music, night bed and reverb (City, Forest, Quarry, Mountains, Mountains,
  none); zone fights m1 and b1: 26 kinds of cue heard, at most 26 sounds at once, music back to the place after the
  victory stinger; a sheet opened with its sound. Fixed in the test: the fight preload passed id strings (read as images),
  and one fountain's jets took all six loop slots (sources of a kind within 25 studs now count once).
- Not verified: anything by ear (the mix, loudness, timing), farm work sounds (the test farm's slimes did no work),
  hatches, upgrades, the Arena, a phone. No volume or mute setting yet.
- 2026-11-26, the weak picks replaced with free CC0 recordings (the owner: "Yes, replace them"): bow release, kit throw,
  dark/nature/wind skills, ice voice, curse, stun, war drum, rod cast, dig, harvest, sizzle, buy, songbirds, gust, frog,
  mill, forge: 64 takes from BigSoundBank, OpenGameArt and Kenney, prepared with ffmpeg, uploaded to the owner's account,
  all Approved; sources and licences in `art/sounds/SOURCES.md`, originals in `art/library/sounds/` (gitignored).
  Proved: all 64 load in Studio (PreloadAsync Success), `check.ps1` CHECK OK (881 tests). Not verified by ear. Still
  approximate: harvest (twig snap + rustle), rod cast (whoosh + reel), stun (bells), mill (a watermill), forge (fire, no
  bellows), frog (quiet originals boosted).

## 2026-11-25 — Arena: fights in the Arena scene, the team is a village team (the owner's two bugs)

- "the fight plays right in front of me": the work place MapWork had no `ReplicatedStorage.ArenaStage`, so
  client/ArenaStage fell back to the field in front of the player. Built it there (`tools/map/build_arena_stage.luau`,
  preview removed, saved). The fallback now warns in the log. The published game takes the scene from the Rojo build.
- "pick one of the teams the player has, only teams in the village": `farm.arena.team` (slime ids) became
  `farm.arena.squad` (a village team number, 0 = none); the Arena's slimes are that team's line-up as it is now.
  Older saves take the team of the first old Arena slime that stands in one. `setTeam { team }` refuses BAD_TEAM,
  LOCKED, EMPTY_TEAM; `attack` refuses EXPLORING and TEAM_AWAY (out on a march or a fight, ZombieFights.teamOut).
  The Team tab is a row a village team; a team out shows its state and cannot be picked.
- Proved: `check.ps1` CHECK OK (876 tests). `types.ps1` has 12 findings, all in DockStages and Dungeon (not touched here).
  Studio play test in MapWork ("Mid" preset): team 1 and 2 picked, team 3 LOCKED, team 2 sent exploring -> attack
  EXPLORING and the screen says "That team is out of the village."; an attack from the Battle tab played in the Arena
  scene with team 1's four slimes. Not checked: the phone layout of the new Team tab; a team out marching for zombies
  (TEAM_AWAY) was not tried in Studio, only exploring.

## 2026-11-25 — the library's 35 class effects wired to their skills (the owner: "hãy gắn chúng vào các skills cho đúng")

- Imported VfxLib aa3fd95 (35 new: 21 skill charges, Arcane Barrage's orb, Acid Rain's flask, hit.arrow / arcane_orb /
  curse / taunt_mark, the 8 passives). Wired in `Config.Zombies.View.Skill.Looks` / `Traits` / `Status.Looks` and
  `client/ZombieFight`: every charge, cast hit and passive at lv1-lv3 by the weapon tier (`Skill.Levels`).
- Lucky Twig / Swift Hands: Combat `quietStep` sends a fight-long "status" as the wearer joins, the client wears the aura.
- The import brought back older copies of four game-edited monster effects (monster_signature / mark / special /
  windup, edited in the game in 29cc888, never in the library) and removed four monster hits the library lacks; all
  eight were restored from HEAD. Those game-side edits still need to go into the library, or the next import drops them again.
- Proved: `check.ps1` CHECK OK (876 tests), `types.ps1` TYPES OK on ZombieFight, Combat, ConfigZombies; a dungeon fight
  in Studio (level 21, mid squad) ran with no script errors. Not verified by eye: each new effect up close at the
  fight camera (the shot was too far, the avatar in front), the passive auras (the test squad wears no such gear).

## 2026-11-25 — Polyfork models in the village (the owner's request: "Duyệt theo đề xuất")

- The owner found polyfork.dev (free for commercial use, meshes CC BY 4.0; art/library/INDEX.md). From the preview sheet
  art/library/polyfork/preview_batch1.jpg (each beside a 1.75 m figure) he approved 13: park bench, stone well, flower
  bed, sunflower, birdhouse post, wildflowers (a clump of four), cattail, lily pad, boulder, birch, maple, apple, plum.
- tools/blender/polyfork_kit.ps1 splits each GLB by colour into kit pieces (art/models/polyfork/blender/, rows in
  src/shared/ConfigPolyforkKit.luau, ids by tools/kit/upload_village_pieces.js). LibraryKit gives the `Pf` pieces
  plaster (wood stays wood): Matte's grass grain made a birch crown read as a hedge.
- Placed at real size: era 4's bench (VillageStages, VillageCivic) is the park bench; the plaza's era 1-3 garden pieces
  are the birdhouse, the flower bed and the well; the orchard's potted trees are apple and plum trees in the ground
  (3.4 / 3.0 m, 0.3 m taller an era); a sunflower row along the field's far side; birch and maple among the shade trees,
  the wildflowers among the flower clumps; the pond's drawn reeds are cattails, lily pads off them, its bank stones
  boulders. The old pieces stand in while the meshes load.
- Then the owner: the many-coloured maple "không hợp với những cây chúng ta đang dùng", so it went, and the apple and
  plum went too: the orchard is back to the era's own FruitTree, changing with the village's level. Instead of the maple,
  our own round trees with golden (YasuTree13) and red (YasuTree06) leaves; a grove of three is now one kind (a red tree
  among green ones read as a red splash in one crown). Seen in Play at level 40.
- Verified: CHECK OK; a Play at village level 40 measured every piece (bench 0.95 m, well 1.86 m, apple 4.3 m,
  sunflowers 1.8-2.0 m, cattails 1.0-1.2 m); the scale-checker answered SCALE OK. Types: 12 findings, all in
  DockStages and Dungeon (not this change).

## 2026-11-25 — monster bone clips: Cast, Charge, Leap, Land, Dodge, Knockdown, GetUp, Stagger, Roar (the owner's request)

- `tools/blender/monster_actions.py` adds nine actions to every rig in memory (from each monster's own Attack/Hit/Die
  poses, 35 ms follow-through a part, Root never moves); `monster_clips.py` samples them into all 80
  `src/shared/MonsterClips/*.luau`. Mesh, bones, skin, rest pose unchanged (old lines byte-identical), nothing to upload;
  largest file Sapcaller 73,363 characters.
- `MonsterClip`: ranks (Stagger/Knockdown/GetUp 2), Charge loops and Knockdown holds until the next action.
- Wired: `Config.Moves.Clips` names the clips each fight move plays and when (leap/land on slams and hops, Charge on
  charges, Cast on casts, Dodge on dodges, Stagger, Roar on cheers, a landing on tumbles); `ZombieFight.startMove`.
- Previews: `art/models/monster_slimes/previews/clips/` (Stinglob, Magmaw, KingGoo; `_all` sheets).
- Proof: `CHECK OK` (876 passed), TYPES OK; Studio Play, zone m4 (lv 49) with the 'mid' squad: Rotbloom's clip data
  lists all 14 actions, a monster seen leaping and a landing dust ring, no script errors.
- Not verified: each clip at close range; Dodge is not mirrored to the step's side; Cast and Roar are subtle on small
  monsters.
- Later the same day (the owner: "Làm đi"): a light rigged monster knocked back by a crit or strong skill now plays the
  `knockdown` move (`Config.Moves.Picks.knock.rigged`): the root only slides it back with a hop and dust, its bones fall
  on their back (Knockdown), lie and get up (GetUp, at half the move's 2 s) instead of the whole body turning over;
  slimes and heavy monsters unchanged. `CHECK OK`, TYPES OK, a Studio fight ran with no script errors, but the fight
  was at night and too dark to see the fall itself: not verified by eye.

## 2026-11-25 — fight motion: leaps, flips, rolls, tumbles for slimes and monsters (the owner's request)

- A move library (`shared/FightMoves`, numbers in `ConfigMoves` read as `Config.Moves`) of body curves (offset and
  turn over time), drawn on a `layer` over the body's root (`SlimeActor`) inside ZombieFight's one motion loop.
- Melee: lunge cut, leap slam, spin cut, dash-through, rising cut, double hop, shield bash. Ranged/magic: back-step,
  strafe, jump and kneel shots, spin cast. Charges: crouch-tremble, float-turn, gather; ultimates leap-hang-slam.
  Casts: thrust, slam, raise, heal bloom. Dodges: side roll, back flip, duck, hop over. Hits: flinch, lean slide;
  crits and strong skills tumble back, bounce, lie, get up. Field: dash in, flank hop, retreat hop, ready hops.
  Victory: cheer flips. Picked by weapon family and moment, seeded, never twice in a row.
- Monsters share it, scaled: size 1.8+ uses heavy lists (slams, charges, staggers, no flips, lower arcs, slower).
  Rigged monsters keep their Attack/Hit/Die bone clips under the root move.
- `docs/fights/MOTION.md`: the move table and the Blender bone clips still to make for monsters.
- Proof: `CHECK OK` (875 passed, `tests/spec/fight_moves.luau`), TYPES OK; Studio Play in MapWork, zone m3 with the
  'mid' squad (lv 30): bodies rose up to 7.5 studs and tilted up to 43° in 6 s, a slime seen tumbled on its side, no
  script errors.
- Not verified: each move one by one at close range, bosses' heavy moves, the dash-in/flank hops (they rarely play
  since the server walks fighters), phone frame rate with a full squad.

## 2026-11-25 — fights upgraded: real materials, slung auras, skill cards, Head/Charm passives, longer fights, damage pops (the owner's request)

- Weapons and fight monsters no longer SmoothPlastic: `client/RealMaterial` gives each family a real material
  (`Config.Weapons.Real`: wood/bow/staff Wood, sword/shield/legend Metal, focus Slate, kit Leather; monster bodies
  Fabric; slime jelly stays glossy on purpose).
- A weapon's aura shows while slung on the back too (`SlimeWeapon`); wood/iron have none by the library's design.
- Skill card (`shared/SkillInfo`, `client/UiSkillInfo`): "Skills" in the bag's gear strip and the worn piece bar, "i"
  on each picker row; every skill's name, kind, timing, power, one line, the rarity that unlocks it.
- Head and Charm passives (`ConfigClasses.Passives`, hooks in `Combat`): Hard Hat, Lucky Twig, Second Wind, Swift
  Hands, Spiked Guard, Life Siphon, Bramble Ward, Executioner; `tests/spec/passives.luau`.
- Longer fights: `Combat.DamageScale` 0.3 -> 0.18, monster heals × `HealScale` 0.6, arena cap 150 s.
- Damage numbers pop out sideways from the one hit (`ZombieFight.popNumber`, `ConfigZombies.NumberPop`); red on slimes.
- Three-stage audit (charge, cast, hit) of all 24 skills and the 33 effects still to build: `docs/weapons/SKILL-VFX.md`
  §8. Charges wired from the library where one fits (frost_burst, healing_ring, dash_strike), arrow hits per target.
- Proof: `CHECK OK` (871 passed); Studio Play in MapWork: 16 slung weapons with real materials and auras, monsters
  Fabric, skill cards drawn, numbers seen in a fight (17 foe white, 1 crit orange, 4 coins).
- Not verified: red numbers on slimes (the lvl-80 test squad took no hits), passive flourishes in play, fight length by
  feel, phone view of the skill card.

## 2026-11-25 — the village's decoration re-arranged in three rounds (the owner's request)

- **The owner**: no more big buildings. Every decoration should stand where it makes sense:
  - street lamps turned to their paths;
  - benches and planters in sensible places;
  - trees and flowers chosen again and set with sense, no wide bare lawns;
  - real sizes, and no plastic; three rounds of self-review.
- **Done:**
  - **Greenery.** New `src/server/VillageGreenery.luau` (numbers in `Config.VillagePlan.Greenery`) uses the big world's
    WildKit plants. It places:
    - shade trees along the ring road;
    - beds inside the ring (a bush with a flower clump either side);
    - islands on the inner lawns (a small tree, bushes and flowers);
    - groves on the open land.
  - **Lamps.** Each lamp's arm hangs its lantern over the path.
  - **Benches.** The community green's benches stand in two rows square to the stage, and the cream blobs are gone.
  - **Real sizes.** The picnic table is 0.78 m to its top, the signpost 2.3 m and the era planters 1 m with their plants.
  - **Materials.** Untextured village parts take a material from their colour (`Matte.byColour`) instead of plastic.
- **Proof:**
  - CHECK OK; TYPES OK on the changed files.
  - Top-down and ground shots at L10 and L40.
  - Measured sizes: trees 4.6-9 m, bushes 1-1.6 m, flowers 0.5-0.8 m.
  - The scale-checker answered `SCALE OK` in round 2.
- **Not verified:** a phone frame rate. The greenery holds about 80 trees and 340 plant models, with shared meshes.

## 2026-11-24 — the village's civic buildings: town hall, inn, bandstand, forge (the owner's notes)

- **The owner** approved the four sheets and the Blender bodies, then on the first version:
  - They hid the landmarks. Each should face the central circle and move close to the paths.
  - Their materials, colours and textures did not match the five era looks.
  - Players and slimes walked through them.
  - They were bare round them.
  - The window flower boxes were poor, and "đừng dùng loại Plastic bóng loáng nữa".
  - Chimneys may be another material: dark stone or red brick.
  - Mid-way he asked "sao màu sắc chuyển sang màu trắng hết rồi?" (the old uploads' roof slot was outside the
    palette).
- **Done:**
  - **Placement.** Each building stands just outside the ring road in a gap between landmarks' L50 yards, front to the
    plaza (`Config.VillagePlan`). The orchard and the field moved back behind the town hall.
  - **Colours.** The slots are named by what a part is, painted from `Granary.look(era)`, matte, with a `Chimney` slot.
  - **Models rebuilt.** Crafted window boxes and coursed masonry chimneys; all 20 models re-uploaded.
  - **Collision.** One invisible solid each; the bandstand has a drum floor and a ramp up its steps.
  - **Things round each house.** Pots at the door, a bench, a lamp and a shade tree.
  - **Steps.** Bandstand 4 x 0.2 m, inn porch 2 x 0.15 m.
- **Proof:**
  - CHECK OK and TYPES OK.
  - A character walked into the town hall, inn and forge and stopped 0.3 m before each wall, and walked up onto the
    bandstand.
  - Shots at the game's camera distance at L10 and L50: era 1 thatch and timber, era 5 marble with blue tiles.
  - Scale-checker round 1 found the steps and round 2 the tree (now half the house's height); round 3 answered
    `SCALE OK`.
- **Not verified:** a phone view; eras 2-4 seen only in the Blender previews.

## 2026-11-24 — the fair's props redrawn in Blender (the owner's notes)

- **The owner**: the fair's Meshy props were uneven in quality and style and loud in colour, "dùng blender dựng lại toàn
  bộ"; no reference sheet, "dựng lại cho giống với mô hình cũ"; the gate stays the old model. He loved the five old
  carts: "tập trung mọi khả năng để dựng lại cho đẹp như hình mẫu"; their shafts in the old 3D files are broken, so
  rebuilt; the vegetables each modelled on their own, real size, in a box on every cart. Approved from the previews
  ("Duyệt, đưa vào game").
- 25 pieces (`tools/blender/village_fair.py`, the carts `fair_carts.py`, the vegetable kit `fair_veg.py`; output and
  previews in `art/models/fair/blender/`): four big stalls, six small stalls and kiosks, five era carts, three parasol
  tables, the lantern table, two shelves, crates and barrels. Their rows live in `src/shared/ConfigFairKit.luau`
  (merged into `Config.LibraryKit.Props`: ConfigLibraryKit is at 176k of Studio's 200k script limit), each mesh with its
  `colour`; `LibraryKit` puts each piece together whole (`FairCart3` and so on), glass see-through, timber in wood.
  `VillageStages` wears them at their drawn size (`FAIR_NEW`, `fput`), the old model standing in while meshes load.
- The goo vending machine moved to the flower cart's slot at era 5, so the capital shows the royal cart.
- **Proof**: CHECK OK; uploaded to the owner's account (`village_ids.json`); in Play at L10, L30, L50 every fair piece
  is the new one (22-23 a level, no old one left); shots at the game's camera distance at all three; the scale-checker
  found the barrel stack small (0.7 m barrels), worn 1.33x (1.86 m), then answered `SCALE OK`.
- **Not verified**: a phone view; the cart's carrots and lettuce up close in the game's light.

## 2026-11-24 — the village fair rebuilt at real size, with festoon lights (the owner's notes)

- **The owner**: "khu vực hội chợ có các quầy hàng rong nhưng kích thước quá bé, yêu cầu agent kiểm tra kích thước rồi
  tăng lên. cần thêm nhiều trang trí, đèn nháy để cho giống một khu chợ hơn. vẫn còn rất nhiều khu đất trống", and the
  village needs more buildings.
- Why they were small: the old market sat in a 12-16 stud green and capped every stall at 5 studs (1.75 m) wide.
- The fair moved to the kitchen lane's outer stretch (ring road to the kitchen's yard, 44 studs either side): the era's
  arch (3.7 m), four big stalls (2.8-2.9 m, a shelf of goods under each) facing the lane, a paved square of parasol
  tables and lantern tables behind each row, small stalls and carts (2.0-2.9 m) in the outer rows, stock behind, the
  era's pots; 12 timber (iron from era 4) poles of 4.2 m with festoon lights criss-crossing the lane and the squares
  (about 130 bulbs, 6 lights) that twinkle (`client/FairTwinkle`, only near the camera), bunting along them. Every slot
  is filled from level 4; later eras put finer stalls in (`FAIR_STALLS`). The old market's quadrant is now free.
- The +z side has two outer slots (the dock's bait shed and bench stand just beyond).
- **Proof**: CHECK OK; measured in Play at L10, L30, L50 (nothing skipped at L50); shots from the ring road at the
  game's camera distance and at a player's eye; in the client 109 of 119 bulbs dimmed at some point in 6 s (twinkle
  runs). The scale-checker answered `SCALE OK` in round 2, after the roofed carts grew from 2.0 m to 2.3 m.
- **Not verified**: a phone view; the carts at 2.3 m measured at L30 only.
- **Next**: new buildings for the empty land (proposed to the owner: the old market's quadrant, the land between the
  ring road and the Breeding house, the back-left lawn between the pond and the Granary).

## 2026-11-24 — the fruit trees' crowns rebuilt (the owner's notes)

- **The owner**: "mấy cây bạn dựng có tán lá hơi xấu ... và cái cọc màu trắng là để làm gì thế?", then on round 2:
  "cây đầu tiên có thân cây là đẹp nhất, những cây sau hãy dùng thân của cây đầu tiên đi. quả cần phải bố trí lại,
  phân bố đều trên tán lá"; approved round 3 ("Duyệt, cho vào game"). He wants to approve rebuilt models before they
  go into the game.
- FruitTree1-5 (`tools/blender/garden_interior.py`): the crown is 13 smooth puffy leaf clumps (the ChatGPT sheet
  `docs/areas/village-v2/fruittree-ref-sheet.jpg`), every era on the era-1 gnarled trunk (scaled to its pot), 16
  fruit spread evenly over the crown; the era-2 prop pole is gone. 2.0k-2.6k triangles; sizes as before. Every place
  that wears them (village orchard, Garden, Breeding, Training, Dock) gets the new look.
- **Proof**: CHECK OK; shots of the orchard at L10, L30, L50; the scale-checker answered `SCALE OK`.
- **Not verified**: Play, a phone view; the Garden, Breeding, Training and Dock trees not looked at; era-3 fruit is
  painted purple by the era's Fruit colour.
- **Next (hand-over, 2026-11-24)**: the site plan's three phases are done (roads and farm, cottages, water tower)
  and the trees rebuilt; the next village step is the owner's call. Open notes: era-3 apples purple (ask if he wants
  red); the scratchpad shot script's PondStages call is stale (a tool, not the game). Lessons: `studio-build`
  LESSONS "The village's farm, cottages, water tower and fruit trees", `landmark-build` section 6.

## 2026-11-24 — the village's water tower (its landmark)

- **The owner**: "Làm tháp nước đi", approved the ChatGPT sheet (`docs/areas/village-v2/watertower-ref-sheet.jpg`:
  "Duyệt, dựng đi").
- WaterTower1-5 (barrel on timber legs with thatch; painted white and blue; stone tower with red tiles; riveted iron
  with copper and goo glass; marble, gold and a blue dome) built with the landmarks' builders
  (`tools/blender/village_watertower.py`), uploaded, rows in `ConfigLibraryKit`; worn by `VillageFarm` from level 2
  behind the pasture (`Config.VillagePlan.WaterTower`). 13.0 m high. Details: `docs/VILLAGE_SCALE.md` section 7.
- **Proof**: CHECK OK; measured in the game 13.01 x 5.54 x 6.95 m; shots at L10, L30, L50; the scale-checker answered
  `SCALE OK`.
- **Not verified**: Play, a phone view, `prop_scale.luau` (one body, measured by script instead); eras 2 and 4 seen
  only in Blender previews.
- **Next**: the owner's call (the site plan's phases are done).

## 2026-11-24 — the keepers' cottages round the campfire (the site plan, phase 2)

- **The owner**: "Làm phần 2", approved the ChatGPT sheet (`docs/areas/village-v2/cottage-ref-sheet.jpg`: "Duyệt, dựng
  đi"), then asked why the first build did not follow the old buildings' structure ("tại sao không xây với cấu trúc
  giống như những công trình cũ").
- Three cottages face the campfire (`Config.VillagePlan.Cottages`, `VillageFarm`): levels 1, 3, 5, then all three in
  every later era. Cottage1-5 rebuilt from the landmarks' own Blender builders (`tools/blender/hamlet_cottage.py`
  imports `landmark_bodies.py`), uploaded, rows in `ConfigLibraryKit`.
- **Proof**: CHECK OK; shots at L10, L30, L50 from the campfire; base on the ground, 11.2 m with the era-5 turret;
  the scale-checker answered `SCALE OK`.
- **Not verified**: Play, a phone view, eras 2 and 4 seen only in Blender previews; 3.8k-8.8k triangles a body.
- **Next**: the village landmark (not a windmill: the Garden has one).

## 2026-11-24 — the village's roads and farm land (the owner's site plan, phase 1)

- **The owner's notes**: "Làm theo đề xuất", "Ok, dựng đi" on the site plan; the houses added later sized against the
  six landmarks; and on the field: "nó phải là cây rau trồng chứ sao lại có quả cà chua nằm trên đất".
- Roads laid again: an avenue from the gate, a ring road round the square, a lane to each landmark, the hamlet's lane
  (`tools/map/lay_roads.luau`, saved in MapWork); the plaza grows an era.
- Farm land a level (`VillageFarm.luau`): L6 pasture paddocks, L7 troughs, hay and brook, L8 shelters, L9 orchard,
  L10 a field of raised beds with carrots and cabbages. Details: `docs/VILLAGE_SCALE.md` section 7.
- **Proof**: CHECK OK; farm pieces measured at L10-L50; shots at L10 and L50; the scale-checker answered `SCALE OK`
  in round 2, after the hay stack grew to 1.9 m, the shelters to 4.7 m and the low troughs to 0.6 m.
- **Not verified**: Play, a phone view; the roads added about 900 parts.
- **Next (phase 2)**: the keepers' cottages round the campfire and a landmark (a windmill already stands behind the
  Granary).

## 2026-11-24 — the owner's notes on the Dock: the boat, the colours, the flower beds

- **The owner's note**: "con thuyền này quá bé ... tại sao màu nó lại là màu hồng và trắng? ... các chậu hoa quá bé và
  nên sắp xếp chúng sát vào bờ rào hoặc bờ tường".
- The boat moored at the pier is a real rowing boat: 1.4 x 4.1 m, up from 0.8 x 2.5 m (`Boathouse.luau`, BOAT_K).
- The Dock's worn pieces take the boathouse's colours (cream plaster, royal-blue trim, plain timber) where the
  shared paint was the Breeding House's pink: `BreedingStages.wear` takes an area's own slot colours (`DockStages` OWN).
- The level-9 raised flower beds are 1 m high (were 0.56 m) and stand against a fence: the Breeding House's side
  fences, the Training Hall's front fence each side of the gate, the Dock's near-bank fence by the pier.
- **Proof**: prop_scale and prop_overlaps at 15 levels of the Dock, Breeding House and Training Hall: 0 TOO / UNRATED,
  no overlaps; shots at L19, L49 and L50; the scale-checker answered `SCALE OK`; CHECK OK.
- **Not verified**: Play, a phone view, the owner's eye.
- Then "sửa luôn màu hồng ở nhà Training": the Training Hall's pieces take the hall's own colours too (`TrainingStages`
  OWN): era 2 cream, royal blue, timber, blue cloth, red tiles on the gear shed; era 5 royal-blue cushions. Shot at L19;
  CHECK OK.

## 2026-11-24 — the Dock's yard and boathouse inside redesigned for every era, at real size

- **The owner's note**: "tiếp tục đến phần thiết kế cho bến tàu" (as the Garden, Breeding House and Training Hall).
- **50 Blender pieces**, ten kinds in five eras (`tools/blender/dock_interior.py`): oar rack, workbench, crate stack,
  bollard, net drying rack, lobster-trap stack, bait shed, fish counter, boat on repair trestles, quay lamp. Placed by
  `src/server/DockStages.luau`; the code-drawn shed, counter, fish racks, barrels and landing net are gone. The yard
  grows by level: a net rack at 2, trees at 3, traps at 4, the bait shed and counter at 5, the repair boat at 6, a
  bench and lamp at 7, a second bollard at 8, flower beds at 9. Details: `docs/areas/village-v2/dock-remodel.md`,
  first section.
- **Proof**:
  - 0 new overlaps and 0 TOO / UNRATED at 15 levels, measured in Edit;
  - shots at levels 39 and 50, the yard and inside the boathouse;
  - the scale-checker answered `SCALE OK` in round 2, after two 2.8 m oar racks and a second crate stack filled the
    hall and the bait shed grew to 6.2-6.5 m in eras 4-5 (the slip boat measured 5.5-7.5 m, already real);
  - CHECK OK.
- **Not verified**: fishing at the pier in Play, a phone view, and the owner's eye.

## 2026-11-24 — the Training Hall's yard and inside redesigned for every era, at real size

- **The owner's note**: "tiếp tục đến phần thiết kế cho nhà luyện tập" (as the Garden and the Breeding House), and
  "Dựng lại cả 3 cái bia tập bắn, bù nhìn và túi cát nữa nhé".
- **50 Blender pieces**, ten kinds in five eras (`tools/blender/training_interior.py`):
  - the dummy, archery butt and punching bag, from every era's first level;
  - four stations (strength, agility, recovery, gear);
  - the hall's stand and its two wall racks;
  - the gear shed.
  The code-drawn dummy, equipment, racks and benches are gone. The yard grows by level: trees at 3, the gear shed at 5,
  a bench and lamp at 7, flower beds at 9. Details: `docs/areas/village-v2/training-remodel.md`, first section.
- **Config.LibraryKit** moved to `src/shared/ConfigLibraryKit.luau`: Config had passed Studio's 200000-character limit.
- **Proof**:
  - OVERLAPS 0 and 0 TOO / UNRATED at 15 levels, measured in Edit;
  - shots at levels 10, 30 and 50 and inside the hall;
  - the scale-checker answered `SCALE OK` in round 2, after the gear shed grew with the hall (4.1-4.5 m, door
    2.6 m+) and the wall racks went to 2.6 m, two on each side wall (one in era 3, between its windows);
  - CHECK OK.
- **Not verified**: training at the spots in Play, a phone view, and the owner's eye.

## 2026-11-24 — the Breeding House's nests, incubators, inside and yard redesigned for every era, at real size

- **The owner's note**: "Ổ trứng có thể sắp xếp trong nhà, máy ấp trứng ở bên ngoài ... Các công trình phụ trợ, đồ
  trang trí, cây cối cũng cần được thiết kế thêm để nó đỡ trống ... nâng cấp dần theo từng level nhỏ".
- **50 Blender pieces**, ten kinds in five eras (`tools/blender/breeding_interior.py`). The nests now stand inside the
  hall, the incubators out in the yard. The yard grows by level: trees at 3, a brood shelter at 5, a bench and lamp at
  7, flower beds at 9. Details: `docs/areas/village-v2/breeding-remodel.md`, first section.
- **Proof**:
  - OVERLAPS 0 and 0 TOO / UNRATED at 15 levels, measured in Edit (the Play datamodels' MCP plugin would not load);
  - shots at levels 1, 10, 30 and 50 and inside the hall;
  - the scale-checker answered `SCALE OK` in round 2;
  - CHECK OK.
- **Not verified**: slimes walking to the nests in the hall (needs Play), a phone view, and the owner's eye.

## 2026-11-24 — the Garden's plants, inside and yard redesigned for every era, at real size

- **The owner's note**: "thiết kế lại nội thất và ngoại thất của khu nhà vườn ... cây ăn quả, chậu hoa, chậu trồng cây
  ... dụng cụ làm vườn ... phù hợp với từng giai đoạn". Then: the trees, pots and vines were too crude, so "sửa lại
  chúng toàn bộ".
- **38 new Blender pieces** (`tools/blender/garden_interior.py`, rows in `Config.LibraryKit`):
  - fruit trees and pot groups for each era (apple to lemon, clay to marble);
  - bush pots, vine trellises, the pergola's vine and grapes;
  - a potting bench in the hall for each era, a tool stand in the yard for each era;
  - a herb rack, and the hamlet's shed.
- **Removed**: every code-drawn ball plant in `Garden.luau`. **Placed** in `GardenStages.luau`: an orchard of three
  trees, pots by the house and in the hall. **Resized to real**: the tool rack, shrubs, sheds, benches and scarecrow.
- **The owner's placement notes**: the shed, the bench, the lamp and the flower beds now stand against the side fences.
  The bush pots flank the path instead of standing in it. The hall's middle walk is clear.
- **The water tower's spout and chute** are rebuilt in Blender for each era (`WaterChute3-5`), replacing the crude
  parts. The scale-checker answered `SCALE OK` in round 3.
- **Proof**:
  - OVERLAPS 0 and prop_scale all ok at 15 levels;
  - scale-checker run twice (see `garden-remodel.md`);
  - shots at levels 10, 30, 40 and 50;
  - CHECK OK.
- **Not verified**: a phone view, and the owner's eye.

## 2026-11-24 — real size, checked every time: a new rule, a tool and an agent

- **The owner's note**: "cần phải đối chiếu với các vật phẩm chung quanh và bản thân công trình chính sao cho tỷ lệ phù
  hợp với thực tế ... luôn luôn có một agent kiểm tra lại xem tỷ lệ".
- **The rule** in `CLAUDE.md` ("Real size, checked every time"), the `landmark-build` skill (section 5), memory and the
  global guide: write each piece's real size before building; after, `tools/map/prop_scale.luau` (each prop's height in
  metres against a real band, buildings under a quarter of the house named) and the `scale-checker` agent
  (`.claude/agents/scale-checker.md`) until it answers `SCALE OK`.
- **The Granary fixed by it**: yard shelters and the royal hut worn per era (`SHELTER`), bins, racks, scale and jib
  grown (`GROW`), era 5's hall filled. `prop_overlaps.luau` now also tests hall furniture (foot under 2.6) and showed
  wall hits, all moved: OVERLAPS 0 at 20 levels.

## 2026-11-24 — the Granary's inside and yard redesigned for every era, with things that move

- **The owner's note**: "nhà kho thì ngoài thiết kế nội thất ra thì còn phải thiết kế các vật dụng và công trình bên
  ngoài nữa ... phù hợp với từng thời kỳ ... thiết kế một số chuyển động cho thêm phần sinh động".
- **New Blender pieces** (`tools/blender/granary_interior.py`, 22, uploaded, rows in `Config.LibraryKit`): GranaryBin1-5,
  GranaryRack1-5, GranaryScale1-5, HoistJib, HoistSack, StoreTote, YardShelter1-4.
- **The inside** (`PantryStages.INSIDE`): bins in the wing, racks on the right wall, the scale by the door, goods on the
  back; big change at an era's first level, then goods 3, rack 5, scale 7, rack 9. The yard gets a shelter an era
  (hay shelter, cart shed, brick weigh house, steel canopy). The old part-built store in `Granary.luau` is gone.
- **Motion** (`src/client/StoreMove.client.luau`): the hoist sack goes up to the loft and down (eras 2-4), a sack swings
  under era 1's shelter, the robot arm slews, era 5's marble totes hover. Table in `granary-remodel.md`.
- **Proof**: OVERLAPS 0 at 20 levels (1 5 9 10 11 ... 49 50); cutaway shots at 9 19 29 39 49 and the era-3 weigh house
  at eye level looked at; the hoist rope measured in Play (its top stays at the pulley); CHECK OK, no type findings in
  these files. Not verified: a phone view, and the owner's eye.

## 2026-11-24 — the Kitchen's inside redesigned for every era, one station a cook

- **The owner's note**: "Thiết kế lại nội thất nhà bếp cho từng thời kỳ ... chú ý tới số lượng working station", then
  "mỗi cấp nhỏ hoặc vài cấp nhỏ sẽ nâng cấp một phần nội thất. và sẽ có một lần nâng cấp lớn ở những cấp chính chuyển era".
- **New Blender furniture** (`tools/blender/kitchen_interior.py`, uploaded, rows in `Config.LibraryKit`): KitchenHob2-5,
  KitchenTable1-5, KitchenShelf1-5, each in its era's materials.
- **The cooking line** (`Kitchen.line`): 1, 2, 3, 4 stations from levels 1 / 11 / 21 / 31 (the old ladder drew 3 spots
  for 4 cooks and none for era 2's second); the stove leads it in eras 1-3, hobs under the hoods in eras 4-5; each
  cook stands in front of their own and faces it (`WorkFaceN`, read by `Spots`). Play-tested at L45: four cooks at
  their hobs, each facing it.
- **The rest** (`KitchenStages.ERA`): prep table, stores on the right wall, water and dishes on the left, the oven at
  the back from era 3, shelves on the back; an era's first level is the big change, then one part a level (2-5 the
  four props, 6 and 8 the shelves, 7 the table, 9 the second table). Plan in `docs/areas/village-v2/kitchen-ladder.md`.
- **Proof**: `prop_overlaps.luau` OVERLAPS 0 at L1 5 9 10 11 15 19 20 21 25 29 30 31 35 39 40 41 45 49 50; cutaway
  shots of every era's 9th level looked at; CHECK OK, TYPES OK. Not verified: a phone view, and the owner's eye.

## 2026-11-23 — yard props rearranged and measured, one building at a time (the Granary first)

- **The owner's note**: "sắp xếp lại những đồ props của từng building ... kiểm tra để chúng không bị chèn hoặc đè lên
  nhau. Một số prop được dựng bằng code khá sơ sài, có thể thiết kế lại bằng blender".
- **The measure**: `tools/map/prop_overlaps.luau` (run in Play, Server, ARGS `<Area> <areaId> <levels...>`) fires each
  level through AreaLevelChanged and reports every prop crossing another prop (box first, then part against part),
  the house, the fence or a path, and every prop sunk under the ground.
- **The Granary** (`PantryStages`): every slot's spot is written per era in the area's frame (`SPOT`, `BACK`, `HUT`),
  outside the house at every level of that era and of the next; the tank's pipe and the silo's chute belong to their
  props; the service yard slab is gone (one pad, its front edge only). L11–L50: `OVERLAPS 0` at all 13 levels
  measured. Seen in Play at L23 and L50 (front at the game's distance, top-down FOV 8).
- **New Blender pieces, NOT uploaded** (they wait for the cloud place "Slime", `node tools/kit/upload_village_pieces.js`):
  `YardHoist` (eras 2–3, worn through `YardKit.prop`) and `StoreHutRoyal` (era 5's store hut). Until then the
  part-built stand-ins show.
- **The Kitchen** (`KitchenStages`): the Blender bodies' walls reach further in than the old hall, so the wall props,
  the counter, the oven, the firewood, the bread shelf, the sack and bucket and the second and third cooks stand off
  the inside wall faces measured each era (`WALL_L`, `WALL_R`); era 5's narrow hall takes the counter and the third
  cook to the back; the grill stands clear of the porch, the picnic table in front of the blankets (the chimney's
  kettles and the era 5 dome took its old lawn). The loose groups carry a `Prop` attribute so they are measured.
  L10–L50: `OVERLAPS 0` at all 14 levels. Seen in Play at L50 inside the hall and from the front. New Blender piece,
  NOT uploaded: `PicnicTable` (table, benches and sunshade; the stand-in shows until then).
- **The Garden** (`GardenStages`): the rain barrel stands before the house's front, the fertiliser tank and goo
  composter (eras 4–5) and the straw beside the beds out of the later houses and the tower's basin; the front flowers
  stand beyond the fence planters (|x| 6..16), the harvest crates and the wheelbarrow inside the gate clear of the
  royal gate, the topiary and the vegetable bin. The irrigation arches' feet in the beds are by design (the measure
  lets them, `FITS`). L10–L50: `OVERLAPS 0` at all 14 levels. Seen in Play at L50 from the front. No new Blender piece.
- **The Breeding House** (`BreedingStages`): the hay store stands before the hall's floor, its broom on the side away
  from the feeder; the gate's planters clear the widest gate's piers; the area's sign stands 2.6 further out, clear of
  the fence posts' goo tubes and the royal gate. A nest's ribbon or tag and the hay's broom are by design (`FITS`).
  L10–L50: `OVERLAPS 0` at all 14 levels. Seen in Play at L50 from the front. No new Blender piece.
- **The Training Hall** (`TrainingStages`): the banner and the area's sign stand 4 further out on the lawn, before
  the front fence's planters and the royal gate (`FLAG_OUT`); in era 4 the two back stations step 5 in beside the
  floodlight masts that take the yard's back corners. L10–L50: `OVERLAPS 0` at all 14 levels. Seen in Play at L40
  from the front. No new Blender piece.
- **The Dock** (`DockStages`): the map's old kit lamp at the pier's foot (it stood inside one of the pier's own lamps)
  goes once the dock has its own lamps. The fourth rod stand on the blue rock is by design (`PAIR_OK`); the pond's
  low banks are not "sunk" (`LOW_GROUND`); the measure finds the pond's frame from its plot column and row, as
  AreaUpgrade builds it. L10–L50: `OVERLAPS 0` at all 14 levels. Seen top-down in Play at L50. No new Blender piece.
- **Uploaded through "Slime" and worn** (same day): `PicnicTable`, `YardHoist`, `StoreHutRoyal` (ids in
  `art/models/village_ids.json`, rows in `Config.LibraryKit`). Seen in Play upright and in their colours; their cloth
  (sunshade, rope, sack) is SmoothPlastic, as Fabric read as a dark knit on these meshes. Kitchen and Granary measured
  again with the real meshes: `OVERLAPS 0` at all 14 levels.

## 2026-11-20 — era 2: gable rafters, the smaller tile, the Garden's era 2

- **The owner's notes, done and seen in Play at level 20**:
  - The rafters, "phải làm giống như của cái nhà bếp ... nằm sát vào bên dưới mái nhà ... từ đỉnh nhọn tam giác cho
    tới hết phần mái": every Granary era-2 gable (the hall's front and back, the wing's front and back, the cross
    gable) has two rafters flush under the slab from the apex to the roof's end, and everything under them stops on
    their underside (`granary2` `rafters()`, landmark-build item 28). The back gable's two small windows moved in
    under the rafters (`Granary.luau`, `openings.json`). Shots: `review/granary-era2-rafters-*.jpg`.
  - The tile, "mỗi viên ngói vừa thô vừa to": `TILE` is the sheet's size now (3.2 x 3.0 game studs, lip 0.6, dome
    0.55, verges and ridge rolls scaled with it). Seven bodies rebuilt and re-uploaded (`GranaryBody2`, the Kitchen's
    four tiled ones, the Garden's two). Roof triangles: Granary 7,573, Kitchen 3,472, Garden 1,885. Shots:
    `review/era2-tile-small-*.jpg`.
- **The Garden's era 2** (its agent remodelled it from `views/garden_views_era2.webp`; `docs/areas/village-v2/
  garden-remodel.md`): a front-gabled cottage with a flared tiled roof, rafters by item 28, ranks, iron rivets, the
  dormer now worn (`GardenDormer2` was never in `BODIES`), roof SmoothPlastic. Fixed in Play: the part shell's side
  gables stood through the new roof as white spikes (only its front gable stays under the body), and the gable window
  hid behind the flower box (window 0.6 under the head rail, a 2-wide box on the tie). Seen at levels 11 and 20,
  `review/garden-era2-*.jpg`.
- **The Breeding House's era 2** (its agent remodelled it from `views/breeding_views_era2.webp`; `docs/areas/
  village-v2/breeding-remodel.md`): plaster and coral timber, one big front gable over a wide arch with the heart, a
  brick stove room with its chimney on the left, the wing at level 18 on the right, the new `TILE`, rafters by item 28,
  ranks, rivets, `Window_Square` windows seen through (8 open, 0 dark). Fixed in Play: the back gable's windows under
  the rafters and their flowers (moved in), the stove room's collider standing through its lean roof (lowered). Seen
  at levels 11 and 20 and walked into, `review/breeding-era2-*.jpg`.
- **The Training Hall's era 2** (its agent remodelled it from `views/training_views_era2.webp`; `docs/areas/
  village-v2/training-remodel.md`): plaster and royal-blue timber, the wide front arch under the crossed-swords ring,
  three arched windows a side, a plank back door, the tapering tower with its lantern storey and a tiled pyramid (a
  storey taller at level 20), the new `TILE`, rafters by item 28, ranks, rivets, `Window_Arch` windows (29 in
  `openings.json`). Fixed in Play: the sash was Neon, the frames read as stone (now the blue timber), the tower's
  windows faced the hall (now every seen face). Seen at levels 11 and 20 and walked into, `review/training-era2-*.jpg`.
- **The Dock's era 2** (its agent remodelled it from `views/dock_views_era2.webp`; `docs/areas/village-v2/
  dock-remodel.md`): plaster and royal-blue timber, the front open to the water under the fish, a back with its plank
  door, two arched windows and one in the gable (`Window_Arch`, 6 open, 0 dark), the new `TILE`, rafters by item 28,
  ranks, rivets, roof SmoothPlastic. Fixed in Play: the net hung behind a back window (now on the side wall) and the
  old body's frame, glass and shutter rows were left in the config (taken out). Seen at levels 11 and 20 and walked
  into, `review/dock-era2-*.jpg`. The owner's notes, done and seen in Play: the ridge roll floated over the top course
  (it was lifted 0.25 over every house's; now seated as theirs), and the two gold knee braces on the front are gone.
- **Done: era 2 of all six houses.**
- **Era 3, the same way, one house at a time (the owner: "ok làm tiếp đi")**:
  - The Granary's era 3 to the standard (`granary-remodel.md`, "To the standard"): every roof the shared `TILE`
    with its valleys cut and ridges seated, rafters by item 28, ranks, rivets (audit ok on every face), roof
    SmoothPlastic; masses and windows unchanged. `GranaryBody3`, `GranarySilo3` uploaded, seen at levels 21 and 30,
    walked into, `review/granary-era3-std-*.jpg`. The body is 24,095 triangles (the roof 6,797 at the sheet's tile).
    The owner's three notes on it, done and seen in Play at levels 21 and 30: the plates either side of the front's
    gablet raised to the foot of the eave's tiles; the front's two long banners over the ground floor's windows gone;
    the front's and the right's windows each in the middle of its stretch of wall, the lanterns over them.
  - The Kitchen's era 3 to the standard (`kitchen-remodel.md`, "To the standard"): one tile on every roof, the wing's
    slope split on a course so both valleys close, rafters flush, ranks, rivets in a new dark `Iron` slot (audit ok on
    every face); `KitchenBody3` uploaded, seen at levels 21 and 30, walked into, `review/kitchen-era3-std-*.jpg`.
    32,290 triangles (was 33,734).
  - The Garden's era 3 remodelled on `views/garden_views_era3.webp` (`garden-remodel.md`, "Era 3 remodel"): stone
    walls with the open arch under a raised stone wall and a timbered gablet, a hipped TILE roof with two dormers a
    face and one a side, a stone bay with a lean-to; level 30's jettied storey lifts the same roof. `GardenBody3`,
    `GardenRoof3`, `GardenStorey3` uploaded, seen at levels 21 and 30 (front and back), walked into,
    `review/garden-era3-std-*.jpg`. Openings per roof piece (`window_cut` takes a piece's own key first); opened panes
    are solid now (`Architecture` `b.finish`: a player walked out through a low sill).
    The owner's notes on it (the sheet "có nhiều điểm vô lý"; windows too big, timbers meeting nothing, a timber on
    stone, patched stones, tiles missing in front), done and seen in Play at 21 and 30 (`garden-remodel.md`, "The
    owner's notes on era 3"): one limestone storey on every side with a stone cornice, no timber on masonry; windows
    sized inside their panels; the storey's frame landing member on member; the roof closed beside the gablet; the
    back dormers' windows on their faces. The windmill tower now wears the same limestone. Then two more notes:
    the green ivy band and white balls over the arch taken out (the corners' ivy stays as level 28's step); the
    front hips showed a flat slab because their open tiles were wound inward. `granary_pieces.build` now turns every
    open island of a `_Roof` to face up (`tiles_up`). A scan of every exported roof found the same fault on
    `GardenDormer2` (7 of 14 tiles), `GranaryBody2` (7), `GranaryBody3` (3), `KitchenBody3` (4). All four were rebuilt
    and uploaded with identical triangle counts; the Garden's era-2 dormer was seen in Play at 20. The Granary's and
    the Kitchen's were proved by the file scan only, not seen in Play.
  - The Breeding House's era 3 remodelled on `views/breeding_views_era3.webp` (`breeding-remodel.md`, "Era 3" and "In
    the game"), as a building, not as the sheet (the owner: "làm tiếp các căn tiếp theo đi"): a half-timbered hall on
    a two-course stone plinth under a TILE hip roof with a front gablet and a back twin; a stone portal, a round turret
    with a battered foot and the chimney out through its cone, a gabled wing; every stone surface in blocks, one stone;
    the back door in a voussoir ring; ivy only on the front corners beside the arch. `BreedingBody3`, `BreedingRoof3`,
    `BreedingStorey3` uploaded, seen at 21 and 30 (front, back), walked into, `review/breeding-era3-*.jpg`. Not seen:
    a phone. Then the owner's note "căn chỉnh lại vị trí các cửa sổ và emblem cho cân đối": every window on the
    middle of its panel, one size a storey, the storey front in three equal bays a side, the heart inside the gablet
    (`breeding-remodel.md`, "The owner's note"), seen at 21 and 30.
  - The Training Hall's era 3 remodelled on `views/training_views_era3.webp` (`training-remodel.md`, "Era 3" and "In
    the game"): a masonry storey in blocks on one plinth course with a stone cornice, timber only in the gables (a
    half-timbered storey on a sill at 29-30), an open stone arch with a voussoir ring, merlons only on the corner
    towers (26) and the turret (30), the shield in the gable clear of the arch, the round turret engaged on the right
    wall. Five bodies uploaded, seen at 21 and 30 (front, back, side, corner), walked into,
    `review/training-era3-*.jpg`. Not seen: a phone.
  - The Dock's era 3 remodelled on `views/dock_views_era3.webp` (`dock-remodel.md`, "Era 3" and "In the game"): a
    stone boathouse in limestone blocks with an open boat arch of voussoirs between two piers, timber only in the
    gables (a half-timbered storey on a sill at 29-30), merlons only on the piers (26), the fish in its gable clear of
    the rafters, the lighthouse in block courses with one window, the striped awning over a side window (no longer
    across the arch). Five bodies uploaded, seen at 21 and 30, walked into, `review/dock-era3-*.jpg`. Not seen: a phone.
    The owner's note the same day took out the two square piers in front of the arch: the front wall now runs to quoins
    at the corners, and level 26's step (their merlons) became a blue banner over each front lantern; seen at 26 and 30.
  - Era 3 of all six houses is now remodelled. Next: the owner's notes on them.
- **Era 4, the same way, one house at a time (the owner: "làm tiếp era 4 các căn đi")**:
  - The Granary's era 4 to the standard (`granary-remodel.md`, "Era 4" -> "To the standard (2026-11-23)"): a shared
    `SLATE` mould next to `TILE` for every era-4 slate roof (the hall, the porch, the back hood), roof SmoothPlastic,
    gable rafters flush, ranks, dark iron rivets in a `Band` slot (audit ok on 15 faces). `GranaryBody4` uploaded, seen
    at level 40 (front, both slopes, back), `review/granary-era4-std-*.jpg`. Not seen: a phone.
  - The Kitchen's era 4 built as a building from its four-side sheet (`kitchen-remodel.md`, "Era 4"): `kitchen4()`, a
    red brick hall in a steel frame by rank, one great arch ringed in steel, a glass barrel vault, a lamp-lit clerestory
    under `SLATE`, the stone chimney tower outside the left wall; wing and dormers gone under it. `KitchenBody4`
    uploaded, 14 windows open, seen at level 40 (`review/kitchen-era4-l40-*.jpg`). Not seen: a phone.
  - The Garden's era 4 built as a building from its four-side sheet (`garden-remodel.md`, "Era 4"): one steel-and-glass
    hall 18 by 10 (the nave and aisles of parts gone) under a glass barrel vault, a glass clerestory with a gold finial,
    two copper pipes (a new `Copper` slot), ONE open front arch under a raised gable ring, a double door at the back,
    rivets dark iron. `GardenBody4` uploaded, no windows (the walls are glass), seen at level 40
    (`review/garden-era4-l40-*.jpg`). Not seen: a phone.
  - The owner's notes on era 4 (2026-11-23): rivets on a steel frame are gold (Granary, Kitchen, Garden repainted);
    steel by rank, members meeting, rivets at the crossings; copper pipes run port to port with collars, never to a
    finial's tip (landmark-build item 24). The three houses' steel and pipes are to be checked against it.
  - The Breeding House's era 4 built as a building (`breeding-remodel.md`, "Era 4"): a steel-and-glass hall on a brick
    plinth, one great arch with its bells, a glass barrel vault under the egg dome on a lit drum, the stone room with a
    straw hood and its chimney; two copper pipes from the goo tanks' tops into the dome's drum. `BreedingBody4`
    uploaded, 2 of 3 windows open, seen at level 40 (`review/breeding-era4-l40-*.jpg`). Not seen: a phone.
  - The Training Hall's era 4 built as a building (`training-remodel.md`, "Era 4"): dark stone in a riveted steel frame,
    one great open arch under a fan ring with the shield, a glass barrel vault, a plank door between four windows at the
    back; two copper pipes from the tower into a rib boss and the left wall. `TrainingBody4` uploaded, 18 of 18 window
    faces open, seen at level 40 (`review/training-era4-l40-*.jpg`).
  - The owner's note on the Training Hall's era 4 (not like its sheet; the emblem offset and too big for the roof
    above): the sheet's crown fanlight added over both ends; the shield 1.7 (was 2.8) under the crown with its glazed
    half clear, a thin glow line, flat on its ring; no battlements; riveted steel windows; seven vault bays; darker
    steel (`training-remodel.md`, "The owner's note"). Re-uploaded, seen in Play at level 40. Not seen: a phone.
    Then (his next note) the two crowns joined by a small glass barrel along the crest, its ribs over the main ribs.
  - The owner's note on the Kitchen's vault-end grid ("những thanh này nó đâu có giao nhau?"): every glass end's grid is
    now one lattice in its frame, bars running into the end rib or ring, the frame proudest (landmark-build item 24);
    fixed on the Kitchen (vault and clerestory ends), Garden, Breeding House and Training Hall; the Granary's tie rivets
    moved under the glazing bars. Re-uploaded, seen in Play (`review/kitchen-era4-grid-*.jpg`).
  - The Dock's era 4 built as a building (`dock-remodel.md`, "Era 4"): slate plinth, a steel frame by rank, the front
    wide open between two piers under a main beam with knee braces, a glass end in one lattice round the fish ring, a
    glass barrel vault, a plank door between two windows at the back; copper pipes from the lighthouse shaft into the
    hall's beam and from the goo tank into the shaft. `DockBody4` (5,748 triangles) uploaded, 4 of 4 window faces open,
    seen at level 40 (`review/dock-era4-l40-*.jpg`). All six houses' era 4 are done. Not seen: a phone, levels 31-39.
  - Era 5 of the five houses after the Granary, one at a time (the owner: "Làm era 5"). The Kitchen's done
    (`kitchen-remodel.md`, "Era 5"): `kitchen5()`, a white marble hall on a plinth, the great arch in a gold ring under
    a pediment on four free columns, blue tile roof with a balustraded deck under the great dome, the round marble
    tower with its crown, the loggia with its small dome; the chef emblem at 0.8 so it sits clear inside the
    pediment. `KitchenBody5` (18,234 triangles) uploaded, 26 window faces open, seen at level 50
    (`review/kitchen-era5-l50-*.jpg`). Next: the Garden, the Breeding House, the Training Hall, the Dock.
  - The Garden's era 5 done (`garden-remodel.md`, "Era 5"): `garden5()`, a white marble block 20 by 10 on a plinth,
    one great open arch with a gold-edged archivolt, four free columns under an entablature all round, a pediment
    with the slime's laurel clear inside it, flat decks under three blue glass domes; tall windows in their bays
    (scaled 1.15 x 1.4 after the Play look: at 1 they stood small mid-bay), a plank door at the back. `GardenBody5`
    (7,628 triangles) uploaded, 26 window faces open, seen at level 50 (`review/garden-era5-l50-*.jpg`).
  - The Breeding House's era 5 done (`breeding-remodel.md`, "Era 5"): `breeding5()`, a white marble palace on a
    plinth, the great open arch under a pediment with the heart and laurel inside it, the round marble chimney tower,
    two blue glass domes beside the egg dome, tall arched windows in gold surrounds, a plank door at the back.
    `BreedingBody5` (9,168 triangles) uploaded, 22 window faces open (the tower's 2 dark on its solid base), seen at
    level 50 front and back (`review/breeding-era5-l50-*.jpg`), walked in through the arch in Play.
  - The Training Hall's era 5 done (`training-remodel.md`, "Era 5"): `training5()`, a white marble hall on a plinth,
    the great open arch between paired free columns under a pediment with the shield clear inside it, an arcade of
    arches each side, a blue tiled barrel vault behind a balustraded parapet (gold ribs at 48-50,
    `training5_vault()`), the round tower at the -x front corner with its belvedere and blue dome; a double door at
    the back. `TrainingBody5` (16,530 triangles) uploaded with `TrainingRoof5` and `TrainingVault5`, 30 window faces
    open, seen at levels 47 and 50 (`review/training-era5-*.jpg`), walked in through the arch.
  - The Dock's era 5 done (`dock-remodel.md`, "Era 5"): `dock5()`, a white marble boathouse on a plinth, the great
    arch to the water between paired columns under a pediment with the fish medallion inside it, the blue barrel
    vault (the Training Hall's `training5_vault()` with options, gold ribs from 48), three arched windows a side, a
    plank door under a plain pediment at the back. `DockBody5` (7,186 triangles) uploaded with `DockRoof5` and
    `DockVault5`, 20 window faces open, seen at level 50 (`review/dock-era5-l50-*.jpg`), walked in from the landing.
    The lighthouse keeps its grown heights (far taller than the sheet draws). **All six houses' era 5 are done.**
  - The owner's two notes on era 5 (2026-11-23): the Dock's pediment rebuilt low with the sheet's stepped cap, the fish
    smaller inside it (`dock-remodel.md`, "The owner's note: the pediment rebuilt"); the Training Hall's pediment
    lowered and widened, its vault raised, the shield smaller (`training-remodel.md`, "The owner's note: the roof as
    the sheet draws it"). Both uploaded and seen in Play at 50, front and back.
  - The six houses sized by era (the owner, 2026-11-23): `Config.Village.HouseScale` is five Ks a house, so an era's
    houses are about one size and each era a little bigger (`docs/VILLAGE_SCALE.md` §6, "One K a era"). Seen side by
    side in the Edit line-up and on the plot in Play at levels 10 and 50 (`review/sizes-*.jpg`). The Boathouse grows
    forward from era 3 so it stays inside the plot's fence (the plot cannot grow: the Village Lane passes 1.5 studs
    from a neighbour's fence). Not seen: walking into the smaller Kitchen (K about 1) and Granary, a phone.
  - The owner's note on fit and size (2026-11-23; `landmark-build` item 30, LESSONS "Fit and size, not only place"):
    the Dock's net frame off the landing to two posts on the grass by the house, the bank fish rack at 0.85, the
    lighthouse window smaller and set into the shaft's curve between its rings; the Breeding House's yard deeper so it
    takes in the whole build; the Kitchen and the Granary without fence or gate (`PantryStages.yardAround`,
    `GateArch.luau` removed); the Garden's beds spread (`GardenYard.BedPitch` 18), its era 4 and 5 tanks off the
    wall. Seen in Play at levels 10 to 50. Built in Blender, **not uploaded yet**: the era-1 thatch lapped onto the
    gable rafters (Dock, Breeding House, Training Hall: `straw_seat`), the Dock's era-1 apex closed, the era-3
    lighthouse without its old window hole (until then era 3 shows the hole round the smaller window). They wait for
    the cloud place "Slime" to be open: `forget_uploads.py`, `upload_village_pieces.js`, `rows_to_config.py`, a look
    in Play.
  - The Garden's and the Training Hall's yards take in their whole build (the owner, 2026-11-23): their back fences
    moved out past the largest halls (Garden FZ1 29.7, FX 18.65, its -x side FXL 17.55; Training Hall FZ1 31.9), both
    areas pulled in (`AreaPull` garden 23, training 20) so no fence crosses the plot wall (corners 2.1 to 3.2 inside),
    the side stations, benches, vegetable bin and wheelbarrow inside the fences. MapWork regridded and saved. Measured
    at levels 10 to 50 in MapWork's Play and seen from straight above (Garden 30, Training 50) and from the back corner
    (Training 40). Only the Garden windmill's sail, 49 up, sweeps up to 3.2 past the side fence.
- **Not verified**: a phone view; the Garden's back and sides in Play (seen only on the elevations); its `L.board` is
  teal where the sheet's back door and cold-frame base are brown (left as the module's).

## 2026-11-19 — era 2: the Granary and the Kitchen to the standard, one roof

- **Done, the Granary's and the Kitchen's era 2 to era 1's standard**: timbers by rank (item 25), rivets to item 24,
  no window shut. One tile for every era-2 roof (`TILE`, `tile_roof` in `landmark_bodies.py`, landmark-build item 27).
  `GranaryBody2`, `GranarySilo2`, `KitchenBody2`, `KitchenLean2`, `KitchenAwning2`, `KitchenWing2`, `KitchenDormer2`
  rebuilt and re-uploaded.
- **The owner's note** "chú ý textture và cấu trúc của mái nhà cần phải đồng bộ". Done, in three parts:
  - The Granary's era-2 roof wears SmoothPlastic like the Kitchen's. Its ClayRoofTiles drew a second tile and made it
    darker.
  - The tile is a round clay tile (dome 1.1, lip 1.2, the crown kept to its top end), not a slate plate.
  - The Granary's valleys are cut, so the cross roof, the hall's slope and the wing's own roof no longer run through
    each other. A tile a valley crosses is shortened, not dropped.
  - Every era-2 roof of both houses is now c6463a SmoothPlastic, checked in Play. Shots are
    `review/granary-era2-roof-*.jpg` and `review/kitchen-era2-roof-*.jpg`.
- **Next**: era 2 of the Garden, the Breeding House, the Training Hall and the Dock, one at a time. Each is remodelled
  from `views/<house>_views_era2.webp` on a grid, with `tile_roof` / `TILE` and the valleys cut as `granary2` does.
  Each module's era-2 `roof` becomes `M.SmoothPlastic` (Garden.luau, BreedingHouse.luau, TrainingHall.luau and
  Boathouse.luau still have ClayRoofTiles). Then ranks, rivets and windows seen through.
- **Not verified**:
  - A phone view.
  - The Granary's dormers on the right slope are the module's part boxes, not modelled tiles.
  - `KitchenBody2` is 13.3k triangles (its chimney 5.2k) and `GranaryBody2` 21.6k.

## 2026-11-19 — timbers by rank; the Training Hall's era 1

- **The owner's rule** (landmark-build item 25, LESSONS "Timbers by rank"): timbers are never one thickness; "xà
  ngang thường dày và to nhất, các thanh xà chéo thường nhỏ hơn, các thanh xà dọc cũng thế". `RANK_FACE` in
  `landmark_bodies.py`: main (ties, plates, sills, rafters) 1.0 of the face and widest, rails 0.8, posts and studs
  0.62 (about 0.75 as wide), braces 0.32 (about 0.55 as wide); a free truss steps on both faces.
- **Done, the Breeding House's era 1 to the ranks**: `BreedingBody1`, `BreedingTruss1`, `BreedingGable1`,
  `BreedingLean1` rebuilt and re-uploaded; seen in Play from three quarters (`review/breeding-era1-ranks-*-play.jpg`).
- **Done, the Training Hall's era 1** (`training-remodel.md`): remodelled from its four-side sheet on a grid (open
  front between jamb posts, knee braces, plank walls with braces, the back door, three fat straw tiers, the lookout
  and its lantern room as drawn), timbers by rank, rivets to the standard, our `Window_Lashed` seen through
  (`b.finish()` added). Five bodies uploaded; Play at 1 and 10: 12 open, walked in, the walls hold
  (`review/training-era1-*-play.jpg`). Not seen: a phone. The tower stands 5.5 further out than drawn.
- **Tools**: `tools/kit/rows_to_config.py <build output>` sets the sizes and places of a build's rows in
  `ConfigMeshyKit.luau` (reports MISSING, STALE, TWICE); `tools/kit/forget_uploads.py <models>` takes re-cut bodies
  out of `village_ids.json` before an upload.
- **Done, the ranks on the Granary's, the Kitchen's and the Garden's era 1**: posts kept, the main timbers grown out
  to the posts' face / 0.62 (Granary 0.48, Kitchen 0.56 with its free trusses stepped on both faces, Garden 0.32);
  rivets on their timbers' new faces, the audit ok, no window shut. `GranaryBody1`, `KitchenBody1`, `KitchenTruss1`,
  `KitchenGable1`, `KitchenLean1`, `KitchenStack1`, `GardenBody1`, `GardenTruss1`, `GardenGable1`, `GardenLean1`
  re-uploaded; seen in Play from three quarters (`review/*-era1-ranks-*-play.jpg`), no errors. Not seen: a phone.
- **Done, the Dock's era 1** (`dock-remodel.md`): remodelled from its four-side sheet on a grid (open front to the
  water between corner posts, knee braces, a tie, four fat straw tiers, the plank back with its door and two windows),
  timbers by rank, rivets to the standard, our `Window_Lashed` seen through (8 open; `b.finish()` added). `DockBody1`,
  `DockTruss1`, `DockGable1` uploaded; Play at 1 and 10, walked in (`review/dock-era1-*-play.jpg`). Not seen: a
  phone. Era 1 of all six houses is now to one standard.
- **The owner's notes on the result**:
  - "kết cấu mái rạ cho tất cả các nhà era 1 không hoàn toàn giống nhau". Done: one straw for every era-1 roof and lean-to (`STRAW` in `landmark_bodies.py`, landmark-build item 26). The Granary and the Kitchen moved from `thatch()` courses to straw tiers. The tuft is 2 game studs on every house. The straw is now 1.8-3.4k triangles a house, from 5.5-9.6k. Ten bodies re-uploaded and seen in Play (`review/straw-era1-*-play.jpg`), no errors.
  - The gables stay an open truss at the first levels and close at level 6 (Dock) or 7 (the others), as the ladders say. The owner chose "Giữ như hiện tại" when asked.
- **Next (the owner's order)**: era 2 of all six, in a new session. Every house has its era-2 four-side sheet
  (`views/<house>_views_era2.webp`). The Granary's and the Kitchen's era 2 already wear bodies from their sheets (the
  2026-11-18 and 2026-11-19 sections below): bring them to era 1's standard (ranks item 25, rivets item 24, one straw
  item 26 where the roof is straw, windows seen through). Then the Garden (its WIP `garden2` builder still has gold
  rivets), the Breeding House, the Training Hall and the Dock, each remodelled from its sheet on a grid first.
- **Era 1, still open**: not seen on a phone; the Training tower 5.5 and the Dock lighthouse 3 studs out from where
  the sheets draw them; `KitchenBody1` about 24k triangles (chimney and frame) against a building's 1,500-4,000; the
  straw tiers' edges still step (tuft 2 studs).

## 2026-11-19 — the Garden's era 1 rivets and corners; the rivet audit

- **The owner's rule, settled** (landmark-build item 24, LESSONS "The Garden's era 1: rivets and corners"): a rivet
  sits on the running timber's middle line, straight across from where the stopping timber's middle line meets it
  (the middle of the crossing, not the seam where they touch); one rivet a spot; dark iron (`Iron` slot); one post a
  wall corner shared by both walls; no lantern over a rivet. Then his marks: few, the Granary's kind ("nhà vườn đang
  gắn quá nhiều đinh", "có chung kiểu đinh tán", "những đinh ở vị trí này có thể bỏ đi").
- **Done**: the Garden's era 1 with one post a corner, rivets only in the gables (six a gable, the truss seven), heads
  the Granary's in the game (r 0.12, iron), the porch lanterns between them (`garden-remodel.md`, "Corners and
  rivets"). `GardenBody1`, `GardenTruss1`, `GardenGable1`, `GardenLean1` rebuilt and re-uploaded.
- **New tool**: the rivet audit, `& "C:\Roblox 3rd game\tools\blender\landmark_bodies.ps1" -Audit <models>` (builds
  nothing; a build prints it too): a `RIVETS` line a face, flags SIZE, NOT-IRON, DOUBLE, DENSE against the Granary's
  era 1 (landmark-build item 24). Its first run over every era-1 model: the Granary and the Garden pass; the Kitchen's
  era 1 has pink heads of 0.13 to 0.25 in the game, nine doubled spots and a front twice as dense; the Breeding House,
  the Training Hall and the Dock have no rivets.
- **Seen in Play** at levels 1 and 10, front and back, daylight (`review/garden-era1-rivets-*-play.jpg`); no Garden
  errors. Not seen: a phone; the sides from the yard.
- **Done, the Kitchen's era 1 to the same standard** (`kitchen-remodel.md`, "Rivets to the Garden's standard"): rivets
  only in the gables and trusses, iron, 0.31 in the game, none under the tie beams; `KitchenBody1`, `KitchenTruss1`,
  `KitchenGable1` re-uploaded; seen in Play at 1 and 10 (`review/kitchen-era1-rivets-*-play.jpg`).
- **Done, the Breeding House's era 1** (`breeding-remodel.md`): remodelled from its four-side sheet on a grid (open
  front between jamb posts, tie, side and back framing, four fat straw tiers to a crown, lean-to and chimney as
  drawn), rivets to the standard (gables only, iron, audit ok), our `Window_Lashed` in every wall, seen through (12
  open, `b.finish()` added: the module had none). `BreedingBody1`, `BreedingTruss1`, `BreedingGable1`,
  `BreedingLean1`, `BreedingChimney1` uploaded; seen in Play at 1 and 10, front and back, walked in
  (`review/breeding-era1-*-play.jpg`). Not seen: a phone.
- **Tools**: `tools/map/merge_openings.py` puts only the remodelled eras of a preview into `openings.json`;
  `window_openings.luau` keys by the body's first word (`Breeding1`); the bodies' build shows `window_cut`'s lines.
- **Next (the owner's order, 2026-11-19)**: era 1 of the Training Hall and the Dock to one standard with the others
  (corners, rivets, joints, windows: item 24 and the audit; both modules still lack `b.finish()`), then era 2 of all
  six. `landmark_bodies.py` holds an unwired era-2 Garden builder (still gold rivets) for that round.

## 2026-11-19 — the Garden's era 1 remodelled from its four-side sheet

- **The owner's order**: a house not yet rebuilt to its sheet is rebuilt first, measured on a grid ("Nếu toà nhà chưa
  được chỉnh sửa lại theo đúng hình tham chiếu thì đừng có kiểm tra cửa sổ hay gì cả, xây lại cho đúng đi đã"; "sao
  trước đó đo kỹ lắm mà, còn chia ô các thứ để đo cho chính xác"). Already remodelled: the Granary 1-5, the Kitchen 1-3.
- **Done, era 1** (`docs/areas/village-v2/garden-remodel.md`, "Era 1"): `garden_set` era 1 rebuilt to the sheet's
  numbers (stone pads and heavy corner posts, the open front over a plank half wall with knee braces, the sides' rails,
  plaster and braces, the back's plank door with gold-studded straps, the gables' studs and king post on a square
  window, four swelling straw tiers to a crown at 11.58); `GardenBody1`, `GardenTruss1`, `GardenGable1`, `GardenLean1`
  rebuilt and re-uploaded, 6 open. Ours everywhere: `Window_Square` in the gables, `Window_Lashed` in the side walls.
  The part shell's ghosts all inside the body; a walk-in gap in the half wall; the interior keeps the back door clear.
  Tools: `tools/map/sheet_grid.py`, `tools/map/sheet_compare.py` (landmark-build 3c item 23, LESSONS).
- **Also in this change**: our windows and the pipe ends in the Garden's eras 2 to 5 from the window pass before the
  order (they are remodelled next, so seen again then).
- **Seen**: the four sides in the Edit preview beside the sheet (`review/garden-era1-sides.jpg`); Play at levels 1, 2,
  7 and 10 in daylight, walked in to the house's middle; no Garden errors. CHECK OK, TYPES OK. Not seen: a phone.
- **Next**: the Garden's eras 2 to 5 the same way, then the Kitchen's eras 4 and 5, the Breeding House, the Training
  Hall and the Dock, each remodelled from its sheet before its windows, pipes and joints.

## 2026-11-19 — our own windows in place of the owner's five; the Kitchen's era 2 joints

- **The owner's notes**: he liked the arched window Claude built for the Kitchen's stone storey and asked for all his
  old Meshy windows to be replaced by ones Claude builds, in every house so far; one ring of stones a window.
- **Done**: `window_framed.py` builds `Window_Lashed`, `_Painted`, `_Arch`, `_Riveted`, `_Palace` (window, surround,
  trim, glass; uploaded as "ours"); `painted()` in `Kitchen.luau` and `Granary.luau` puts ours wherever his was named.
  The Kitchen's era 3 body lost its `win_ring`s and was re-uploaded. Era 2's joints cut and riveted (item 22), its
  bodies re-uploaded. `kitchen-remodel.md`, landmark-build SKILL (windows).
- **Seen in Play**: the Kitchen at 10, 20, 30, the Granary at 10 to 50, close and whole (`review/windows-ours-*.jpg`).
  CHECK OK, TYPES OK. Not seen: a phone; the Granary's era-3 banner hangs over the window right of the door (as before).
- **Done, the Granary's era-3 front (the owner's marks)**: the hip's eave no longer runs across the gablet's window;
  the two small upper windows went; a square window in the middle bay; every timber of the front's timbered storey cut
  to what it meets with a rivet (`granary-remodel.md`, "Era 3"). `GranaryBody3` rebuilt and re-uploaded, 22 open, 2
  dark. Seen in Play at level 30 (`review/granary-era3-front-*.jpg`).
- **Done, the Granary's era-1 joints (item 22)**: its members already met tight; the missing rivets added (queen and
  king posts' heads and feet, the vent's sill, the arch's feet and crown, the back door's head, the sill rails at the
  corner posts, the lean-to's beam, rails and braces, the clock tower's string course and top beam). Only
  `GranaryBody1_Iron` changed and was re-uploaded. Seen in Play at 10 (`review/granary-era1-joints-*.jpg`).
- **Done, the Granary's era-2 joints**: the X panels' diagonals cut into their corners (they stopped short, a notch of
  plaster in each), the gables' studs and king posts cut along the roof, head rails for the king posts over the gable
  windows, the counter braces to the roof, a rivet on every joint; four module windows resized to fit their bays
  (`granary-remodel.md`, "Era 2"). `GranaryBody2` re-uploaded. Seen in Play at 20 (`review/granary-era2-joints-*.jpg`).
  The owner's mark after it: a round window in the wing's cross gable in place of the square one
  (`review/granary-era2-round-window*.jpg`).
- **Done, the Granary's era-3 back, sides and towers (item 22)**: corner posts to the roof, ties and plates cut on the
  roof and the posts, rafters to the king posts, braces cut into their corners, the clock tower's X bars post to post, a
  rivet on every joint (the sill's stand proud). The owner's mark on the back: its two small upper windows went, a round
  window in the middle bay; the two gables (right wall, wing end) round ones too, as era 2's. `GranaryBody3` rebuilt and
  re-uploaded, 15 open. Seen in Play at 30 (`review/granary-era3-back*.jpg`, `review/granary-era3-joints-*.jpg`).
  Not audited yet: the silos' stilt frames and the corner turret (their own pieces).
- **Done, the Granary's era-4 joints and copper pipes**: the gables' struts cut on the tie and the verges, the king
  post on a collar, the sides' X braces corner to corner, the porch as era 3's, rivets on every joint. The owner's mark
  on the pipes (connect silos and house so it looks right and makes sense): one riser from each dome into one main pipe
  over the row, square turn to the hall, down into its roof through a brass boot; the pipes that joined nothing gone.
  `GranaryBody4`, `GranaryPipes4` rebuilt and re-uploaded. Seen in Play at 40 (`review/granary-era4-*.jpg`).
- **The Granary's era 5**: masonry only (columns, entablature, arcade), checked close in Play at 50: nothing to change.
- **Done, the Kitchen's eras 4 and 5 (item 22 and the pipe rule)**: era 4's fan spokes meet the vault's end rib with a
  rivet over each, a rivet at each ring crossing, on the purlins over the ribs, on the end ribs, at the side walls'
  bar crossings (`KitchenBody4` re-uploaded). The copper pipes as systems: at 17 the hoods' duct rises through the roof
  and runs level into the chimney (it replaced arcs over the vault and a pipe down to the badge that joined nothing); at
  20 the two kettles' risers into one main into the chimney; flanges where pipes end (`kitchen-remodel.md`, era 4).
  Era 5 masonry: nothing to change. Seen in Play at 40 and 50 (`review/kitchen-era4-*.jpg`, `review/kitchen-era5-*.jpg`).
  CHECK OK, TYPES OK.
- **Done, the Kitchen's eras 4 and 5 windows** ("làm lại cửa sổ"): every old part window and the bodies' own arched
  frames gave way to ours (riveted at 4, palace at 5) on both faces: back, front piers, the capital's side bays, the
  wing, the dormers; sized to their walls; `KitchenBody4`, `KitchenBody5` cut by `window_cut` and re-uploaded. 11 open
  at 4, 17 open and 2 dark at 5, as in `openings.json`. Seen in Play at 40 and 50 (`review/kitchen-era*-windows-*.jpg`).
  CHECK OK, TYPES OK.
- **Next**: the silo frames of the Granary's eras 3 and 4 (their own pieces), then the Garden, Breeding House,
  Training Hall and Dock (their `pipe()` helpers are the Kitchen's old one: balls at both ends, check every pipe joins
  two things), then the emblems.

## 2026-11-19 — the Kitchen's era 3: beams, diagonals, square and round windows (the owner's notes)

- **The owner's notes**: square or round windows where an arch reads wrong in a square timber frame; a corner's beam to
  the post and the diagonal on to the beam; a missing post at the left room's front corner; the jetty beam to meet the
  great arch. Of two answers for the arch he chose the end cut along its curve ("tôi thích cách giải quyết thế này
  hơn"), then approved the whole round as the standard ("lần sau cứ theo như thế này mà xử lý"): landmark-build SKILL
  item 22, studio-build LESSONS.
- **Done**: `tools/blender/window_framed.py` (Claude's `Window_Square` and `Window_Round` in timber, see-through,
  uploaded; `Config.Glass.Windows`); `Kitchen.luau`'s `framed` puts the round one in the back gable and square ones in
  the dormers; `kitchen3` rebuilt (corner posts, beams, rafters, the arch beam) and re-uploaded. 24 open, 0 dark.
- **Seen**: Play at level 30 in daylight, front, back and both arch joints close (`review/kitchen-era3-beams-play.jpg`).
  CHECK OK, TYPES OK.
- **Done, the Kitchen's era 1 joints**: every brace, post, rafter and truss member cut on what it meets with a rivet
  (`kitchen-remodel.md`, "Era 1", Joints); `KitchenBody1`, `KitchenTruss1`, `KitchenGable1` rebuilt and re-uploaded,
  `KitchenTruss1_Cap` and `KitchenGable1_Cap` new. Seen in Play at levels 1 and 10 (`review/kitchen-era1-joints-play.jpg`).
- **Next**: the joint audit with item 22 on the Kitchen's era 2 and the Granary's eras 1 to 5, then the Kitchen's eras
  4 and 5, then the Garden, Breeding House, Training Hall and Dock, then the emblems.

## 2026-11-19 — tight timber joints and rivets (the owner's note), the Kitchen's era 3 first

- **The owner's rule** ("điểm giao nhau giữa các thanh giằng, xà cột ... chưa giao khít với nhau hoặc thừa"; "tại những
  điểm giao nhau thường có 1 cái đinh tán"; "kiểm tra cả ở những nhà đã dựng lúc trước nữa"): every brace, beam, post
  and rafter meets tight, nothing runs past a joint, a rivet on every joint; earlier houses checked too.
- **Done, the Kitchen's era 3**: `member`/`plate` and the cut helpers in `landmark_bodies.py` (a timber's end cut on
  the face it meets), the gables, dormers and turret redone that way with rivets (`kitchen-remodel.md`, "Era 3",
  Joints). Seen: before and after in the Edit preview (`review/kitchen-era3-joints.jpg`), level 30 in Play from the
  front and the back (`review/kitchen-era3-joints-play.jpg`). CHECK OK, TYPES OK.
- **Next**: the same check on the earlier bodies (the Kitchen's eras 1 and 2, the Granary's eras 1 to 5), then the
  Kitchen's eras 4 and 5 with tight joints from the start.

## 2026-11-19 — the Kitchen's era 3 remodelled from its four-side sheet

- **Done, era 3** (`docs/areas/village-v2/kitchen-remodel.md`, "Era 3"): a Blender body of its own (`kitchen3`: the
  town house, a stone storey of chamfered ashlar under a jettied half-timbered floor, the great arch with voussoirs,
  the left room, the square stone tower carrying the chimney past the ridge, the back wing and the loggia arch, a red
  tile roof with side dormers, the plank back door) and `KitchenTurret3` (the lit timber turret on the tower's outer
  front corner, level 30). The owner's `Window_StoneArch` in every wall (24 open, 0 dark). `Kitchen.luau`: a `town`
  flag with its own collision (ghost walls split round the back door, piers, the tower's foot), the terrace on the
  right with its balustrades and parasols, a blind recess before the front windows come. New in
  `landmark_bodies.py`: `pblock` (a block chamfered on its face only, 20 triangles; the body went from 69480 to 36546).
- **Seen**: the four sides in the Edit preview beside the sheet (`review/kitchen-era3-sides.jpg`); level 30 in a play
  test in daylight (`review/kitchen-era3-play.jpg`), no error in the console; walked in through the yard gate and
  round the stove into the hall, stopped by the front wall, the tower's foot, both nave walls, the back wall and the
  shut back door; 24 windows open in Play as in `openings.json`.
- **Not verified**: levels 21 to 29 one by one; a phone.
- **Next**: the Kitchen's eras 4 and 5 (`Window_Iron`, `Window_Marble`), then the Garden, Breeding House, Training Hall
  and Dock, then every emblem.

## 2026-11-19 — the owner's windows seen through, from outside and inside

- **The owner's notes**: "có thể nhìn xuyên qua các ô kính, không cần giữ tông màu vàng nữa"; "từ bên ngoài hay bên
  trong đều có thể nhìn xuyên qua".
- **Done**: the five Meshy windows' frames opened where their yellow panes were (`tools/blender/window_glass.py`: the
  pane's faces and the faces behind it out, the yellow round the opening toned to the frame, a glass piece
  `<name>_Glass` of its own, the pane outlines in `art/models/windows/meshy/panes.json`). The game lays clear glass in
  each (`Config.LibraryKit.WindowGlass`) and `Architecture`'s `b.finish()` cuts the walls of parts behind it; a window
  on a deep mass (the era-5 dormers and turrets) keeps a dark glass. The Blender bodies are cut through behind every
  open window (`tools/map/window_openings.luau` writes `art/models/windows/openings.json` from the game's own build,
  `tools/blender/window_cut.py` pushes each pane's outline through the wall and proves it with a ray). The Granary's
  five bodies and the Kitchen's two (with its wing and dormers) re-uploaded.
- **Seen in Play**: Granary level 30 out of and into its stone storey, level 50's wing, Kitchen level 20 from outside
  and inside (`review/windows-*.jpg`); open against dark windows per era match the cuts (Granary 6/0, 13/2, 24/2, 5/5,
  20/5; Kitchen 4/0, 16/0).
- **Not changed**: the Granary's era-3 front gable window sits behind the tiled pent roof that crosses the gable (an
  older clash of that era's design); the sills' tops show their own lit wood.
- **Next**: the Kitchen's eras 3 to 5; each house after it gets its openings the same way (build, `window_openings`,
  rebuild the bodies). Hand-over: `tools/blender/landmark_bodies.py` holds, uncommitted, Kitchen moulds begun for era 3
  and not called yet (`k_post`, `k_timber`, `k_brace`, `block_rows`, `ell`, `k_dormers` with a `lift` for a higher
  roof, after `ridge_rolls`): use them or drop them.

## 2026-11-19 — the Kitchen's era 2 remodelled from its four-side sheet

- **Done, era 2** (`docs/areas/village-v2/kitchen-remodel.md`, "Era 2"): a Blender body of its own (`kitchen2`: the
  cottage 28.6 by 33, corner posts 2.3 square on pads, the tie beam with bolts and a curved brace band, the gables
  framed, the sides and back framed with their braces, the back's plank door with iron straps and a ring, the brown
  frame of the back wall inside; a roof of domed tiles in staggered courses with a verge band and ridge rolls; the
  brick chimney with its plaster breast and cream courses) and four switched models: `KitchenLean2` (feature 5),
  `KitchenWing2` (7), `KitchenAwning2` (8), `KitchenDormer2` (9). The owner's `Window_Green` in every wall, the wing
  and the dormers. New moulds in `landmark_bodies.py`: `tile_slope`, `verge_tiles`, `ridge_rolls`.
- **Seen**: the four sides in the Edit preview beside the sheet (`review/kitchen-era2-sides.jpg`); level 20 in a
  play test in daylight (`review/kitchen-era2-play.jpg`), no error; walked in at the front, stopped by the left wall,
  the wing, the chimney's foot and the back door, under the lean-to to the wing.
- **Not verified**: levels 11 to 19 one by one; a phone.
- **Next**: the Kitchen's eras 3 to 5 (`Window_StoneArch`, `Window_Iron`, `Window_Marble`), then the Garden, Breeding
  House, Training Hall and Dock, then every emblem.

## 2026-11-19 — the Kitchen's era 1 remodelled from its four-side sheet

- **Done, era 1** (`docs/areas/village-v2/kitchen-remodel.md`, "Era 1"): a Blender body of its own (`kitchen1`: the
  hall 28.6 by 27.3 under a straw roof to 32.9, heavy corner posts 2.2 square, a walk-in bay between posts at +-6,
  plank half walls and rails in the side bays, the lintel on studs under the tie beam, great and knee braces, the
  sides and back framed and plastered, the back's plank door with a Z brace, the fieldstone hearth inside; the great
  chimney tapering up the left wall's back half) and its four switched parts rebuilt to it (`KitchenTruss1`,
  `KitchenGable1` with the louvred vent, `KitchenStack1`, `KitchenLean1` on four posts). The owner's `Window_Log` in
  the back and side walls, his iron lanterns on the corner posts. `Kitchen.luau`: `LOOKS` has `back`, `cx`, `cz` an
  era; the `hamlet` branches build the body's collision; the dining table is placed grown with the house (it stood in
  the hall's wall).
- **Seen**: the four sides in the Edit preview beside the sheet (`review/kitchen-era1-sides.jpg`); levels 6, 8 and 10
  in one play test in daylight (`review/kitchen-era1-play.jpg`), no Kitchen error in the console; walked in at the
  front, stopped by both side walls, a lean-to post and the chimney's foot.
- **Not verified**: a phone; the back in Play.
- **Next**: the Kitchen's eras 2 to 5 (`Window_Green`, `Window_StoneArch`, `Window_Iron`, `Window_Marble`), then the
  Garden, Breeding House, Training Hall and Dock, then every emblem.

## 2026-11-19 — the Granary's era 5 remodelled from its four-side sheet

- **Done, era 5** (`docs/areas/village-v2/granary-remodel.md`, "Era 5"): a Blender body of its own (`granary5`: the
  marble hall 24 by 22 on a moulded foot, four giant columns before the front under a deep entablature and a pediment
  with blue raking cornices and gold acroteria, the great door's round arch in a moulded ring with a gold keystone,
  its leaves open into the hall, pilasters and an entablature round the sides and back, the back door under a gold
  hood, blue tiles under a gold ridge and a balustrade along it, the clock tower's shaft with columns at its corners,
  the drum of a second dome on the right slope, the wing's pavilion with its pediments, the porch's arcade on five
  columns) and Blender silos (`granary_silo5`: golden drums in rings of eight columns under a marble ring beam). The
  owner's `Window_Marble` in every window (and `Window_Iron` in era 4's dormers and turrets). Uploaded, wired.
- **Seen**: the four sides in the Edit preview beside the sheet (`review/granary-era5-sides.jpg`); the front in one
  play test at level 50 in daylight (`review/granary-era5-play.jpg`), no error in the console; the great door walked
  in, the right wall stops from inside and from outside through the arcade, the wing opens off the hall and its outer
  wall stops.
- **Not verified**: a phone; levels 41 to 49 on the new body; the back in Play.
- **Next**: the other five houses era by era with his windows (the Kitchen first), then every emblem.

## 2026-11-19 — the Granary's era 4 remodelled from its four-side sheet

- **Done, era 4** (`docs/areas/village-v2/granary-remodel.md`, "Era 4"): a Blender body of its own (`granary4`: the
  hall 24 by 22, brick to 10.4 under the game's glass, a riveted iron frame with glazing bars and X braces, heavy
  riveted verges, slate courses, an iron door ring, the clock tower's iron cage, the conservatory's barrel vault on a
  stone balustrade, the porch on five iron posts with a jib and hook), Blender silos (`granary_silo4`: iron stilt
  frames and decks, rings, straps, rivets; glass and goo the game's) and one mesh of copper pipes (`granary_pipes4`).
  The owner's `Window_Iron` in the brick storey. Uploaded, wired.
- **Seen**: the four sides in the Edit preview beside the sheet (`review/granary-era4-sides.jpg`); the front in one
  play test at level 40 in daylight (`review/granary-era4-play.jpg`), no error in the console; the great door walked
  in, the walls and the conservatory's glass stop from inside and out.
- **Not verified**: a phone; levels 31 to 39 on the new body; the back and the porch in Play.
- **Next**: era 5 (`Window_Marble`), then the other five houses era by era with his windows, then every emblem.

## 2026-11-19 — the Granary's era 3 remodelled from its four-side sheet

- **Done, era 3** (`docs/areas/village-v2/granary-remodel.md`, "Era 3"): a Blender body of its own (`granary3`: the
  hall 22 by 23, an ashlar stone storey with quoins under a half-timbered one, a hipped roof with a front gablet over
  studs, a collar, braces and a king post, the great door's stone ring of voussoirs, a wall gable on the right, the
  two-storey wing, the porch, the clock tower behind the ridge), Blender silos (`granary_silo3`: stone drums with
  staggered joints on timber stilt frames, X braces, gold bands, a riveted hoop, a pipe; the third from level 26) and
  a Blender corner tower (`granary_turret3`: corbels, merlons, the owner's `Window_StoneArch`, a cone and flag, from
  level 27). The owner's `Window_StoneArch` in every window. Uploaded, wired.
- **Seen**: the four sides in the Edit preview beside the sheet (`review/granary-era3-sides.jpg`); the front in one
  play test at level 30 in daylight (`review/granary-era3-play.jpg`), no error in the console; the great door walked
  in, the right wall stops from inside and out.
- **Not verified**: a phone; levels 21 to 29 on the new body; the back and the porch in Play.
- **Next**: eras 4 and 5 (era 4's copper pipes and steel frames, `Window_Iron`; era 5 `Window_Marble`), then the
  other five houses era by era with his windows, then every emblem.

## 2026-11-18 — the Granary's era 2 remodelled from its four-side sheet

- **Done, era 2** (`docs/areas/village-v2/granary-remodel.md`, "Era 2"): a Blender body of its own (`granary2`: the
  hall 20 by 21 with walls 11.2 and the ridge 21.6, red corner and door posts with red X panels, the great door's
  brick ring of voussoirs, gables with studs, struts and a king post, red tile verges; the wing two storeys with a
  pent roof, gables front and back and a cross roof into the hall; the porch on six posts with knee braces; a flared
  tower cap; a railed catwalk along the ridge; the back door under a tile hood) and a Blender silo on its stilt
  frame (`granary_silo2`: legs, ring beams, X braces, a deck, 28 staves, two hoops over four straps, rivets). The
  owner's `Window_Green` in every window and both dormers. Uploaded, wired, CHECK OK (829), TYPES OK.
- **Seen**: the four sides in the Edit preview beside the sheet (`review/granary-era2-sides.jpg`); the front in one
  play test at level 20 in daylight (`review/granary-era2-play.jpg`), no error in the console; the great door walked
  in, the porch-side wall stops from inside and out. The silos' staves went from WoodPlanks to Wood in that test.
- **Not verified**: a phone; levels 11 to 19 on the new body; the porch, the back and the catwalk in Play.
- **Next**: eras 3 to 5 the same way (era 4's copper pipes and steel frames), then the other houses' windows, then
  every emblem.

## 2026-11-18 — the Granary's era 1 remodelled from its four-side sheet (the owner's marks, 40 of 100)

- **The owner's marks** (`docs/areas/village-v2/granary-remodel.md`): thin frame, wrong proportions, bare silos,
  rolled thatch, era 4's pipes and steel, his five Meshy windows to replace every window, every house's emblems poor.
- **Done, era 1**: a new Blender body (`granary1`: heavy posts and beams as drawn, the hall 17 by 18, the gable's
  louvred vent and king post, a plank back door, six thatch courses with ragged ends and no rolls, the lean-to with
  knee braces and a fence) and a whole Blender silo (`granary_silo1`: stone ring, staves light and dark, six iron
  hoops over upright straps, bright rivets on the crossings, his notes mid-turn); his `Window_Log` on the sides and
  back with its wood toned to the timber (his note: the frames' colour was off); his iron wall lanterns and a
  planter in the front bays; golden straw for every house's era 1. Uploaded, wired, CHECK OK (829), TYPES OK.
- **Seen**: the four sides in the Edit preview; the front and the silos in one play test at level 10 in daylight
  (`review/granary-era1-play.png`, `review/granary-era1-silo.png`).
- **Not verified**: a phone; the village layout round the deeper footprint (z 65.7 grown); the other five houses'
  era-1 roofs in the new straw were not looked at.
- **Next**: the Granary's eras 2 to 5 the same way, one by one (era 4's copper pipes and steel frames; windows
  `Window_Green`, `Window_StoneArch`, `Window_Iron`, `Window_Marble`, toned if off), then the other five houses'
  windows, then every emblem (size and place, then quality through ChatGPT pictures for his Meshy).

## 2026-11-18 — the six landmarks beside their ChatGPT four-side sheets, for the owner to mark

- **The owner**: the refine round stopped at colour and material; small details in the wrong place and structure out
  of proportion were not looked at. He asked for every building shot beside its ChatGPT reference, and he marks the
  fixes himself. His rule is in `landmark-build` §3c point 13: proportion, then position, then missing pieces,
  colour last.
- **Done**: `tools/map/landmark_sides.luau` sets each era's last level (10 to 50) out as the sheet draws it (front,
  left / back, right), fences and gates out, flat light, a grey wall behind. Six sheets, five rows each:
  `docs/areas/village-v2/review/sides-granary.jpg`, `-kitchen`, `-garden`, `-breeding`, `-training`, `-dock`.
  Studio cleaned after (Lighting back, FOV 70, the preview folders gone, nothing saved).
- **Not verified**: these are Edit-mode shots with the uploaded meshes; the game's light and the phone are not in
  them. Some yard pots and lamp glows stay in frame; the Garden's shots include its irrigation tower and windmill.
- **Next**: the owner's marks on the sheets, then one building at a time against them (shape and place first).

## 2026-11-18 — the 14 free prop swaps in the village (`docs/areas/village-v2/props-review.md`)

- **Swapped** to the owner's Meshy pieces, each with the old kit model as its stand-in while the meshes load: the
  market street's arch is the era's `PropGate*`, its crates and barrel `CrateStack_Wood` and `Barrel_Oak`, the garden
  piece's topiary `ConePot_Topiary`; the walls' planters the era's `PropPlanter*`, their era 5 lamp `PropLampRoyal`
  and urns `PropPotUrn`; the fountain's statue `SlimeStatue_Gold`; the Granary's, Garden's and Breeding House's
  barrels, crates and hay `Barrel_Oak`, `CrateStack_Wood`, `HayBales_Stack`; the Garden wing's planters and lamps the
  era's `PropPlanter*` and `PropLamp*`; the Kitchen's water barrel `Barrel_Oak`.
- **Proof**: MapWork's play test (code synced, never saved) at levels 20, 30, 40, 50 and the kitchen at 10: every new
  piece stands at its size, no stand-in left, one crate of the market skipped for room
  (`props/review/swaps_in_play.jpg`). CHECK OK (829 passed), TYPES OK.
- **Not verified**: the phone view. StudioTest's map is older than `Layout` and leaves the whole plaza dressing out
  (LESSONS): rebuild it from MapWork before the next village test there.
- **Tripo**: the free gallery searched, eight candidates on `props/review/tripo_candidates.jpg`; nothing exported
  until the owner picks. **Next**: his pick, then the benches the gallery lacks drawn by ChatGPT.

## 2026-11-18 — the Dock refined against its four-side sheets (`landmark-build` §3c, the sixth and last building)

- **Colour** (`Boathouse.luau` `LOOKS`, mirrored in `D_PAINT`), the same measured palette as the Training Hall's: era 1
  orange-brown timber; era 2 a deep royal blue on pink-cream plaster; era 3 pink-grey stone and warm brown timber; era
  4 mint glass and warm grey iron (the bank fence too); era 5 a warm marble. The lighthouse's white and red stay.
- **Shape**: era 1's thatch thick with each course proud (the shared thatched `gable_roof` mould): `DockBody1` rebuilt
  and uploaded. The other eras kept their shape.
- **Proof**: one play test in StudioTest, the five levels in daylight (`review/dock-body-l10.jpg` to `-l50`, before
  and after in `review/dock-refine-before-after.jpg`), no Dock error in the console. CHECK OK (829 passed), TYPES OK.
- **Not verified**: the phone view; walking in (shell and door unchanged). The new shots stand on flat lawn: the test
  built only `DockStages`, not the pond's growth (`PondStages.grow`) that lowers the ground round the pier, so the
  stilts and plinth are hidden there; the game's upgrade path is unchanged.
- Left as is: the sheet's era 3 roof is drawn blue; it stays the village's red tiles (one roof an era).
- **The round is done**: all six landmarks (Granary, Kitchen, Garden, Breeding House, Training Hall, Dock) refined
  against their four-side sheets. **Next** (the owner, 2026-11-18): the village layout.

## 2026-11-18 — the Training Hall refined against its four-side sheets (`landmark-build` §3c, the fifth building)

- **Colour** (`TrainingHall.luau` `LOOKS`, mirrored in `T_PAINT`), measured on the sheets: era 1 orange-brown timber
  and planks (it was a dark grey-brown); era 2 a deep royal blue (it was a light sky blue) on pink-cream plaster;
  era 3 a pink-grey stone storey and warm brown timber; era 4 mint glass and the Garden's warm grey iron; era 5 a
  warm marble.
- **Shape**: era 1's thatch thick with each course proud (the shared thatched `gable_roof` mould, from the Breeding
  round): `TrainingBody1` rebuilt and uploaded. The other eras kept their shape (no fields merged, no rebuild).
- **Proof**: one play test in StudioTest, the five levels in daylight (`review/training-body-l10.jpg` to `-l50`,
  before and after in `review/training-refine-before-after.jpg`), no Training error in the console. CHECK OK (829
  passed), TYPES OK.
- **Not verified**: the phone view; walking in (shell and door unchanged); the Edit preview was skipped (colour and
  one roof only, seen in Play).
- Left as is: era 4's vault stays the village's blue slate (one roof an era) where the sheet draws teal glass; the
  sheet's era 3 battlements on the hall's side walls are not built (the tower has them).
- **Next**: the Dock, the last building of the round (its era-1 thatch takes the same `gable_roof` straw).

## 2026-11-18 — the owner's fences and gates round the yards, his era props in the village, the Breeding House refined

- **Fences and gates** (the owner: "nhập chúng vào kho asset và dùng chúng cho các khu đất"): his five fence sections
  and five gates (Meshy, `art/models/village_props/fence`, `gate`) uploaded and worn by `src/server/YardKit.luau`
  round the Breeding House's, the Garden's and the Training Hall's yards at every era; the Kitchen's `GateArch` wears
  the gate of its tier. Each fence was cut in Blender (`tools/blender/fence_open.py`) into an open section (one post)
  and a bare one (none, the last of a run to a gate), so every joint shows ONE post. The ladder rows the gates take
  are in each ladder file and `hard-pieces.md` ("Fences and gates", "Worn"). Banners on the gate piers moved above
  the gates' flower boxes.
- **Era props**: the lamp posts, flower pots, avenue planters and the market's cart of `VillageStages` are his era
  sheets' pieces (`Prop*`, the old kit models stand in while a mesh loads); the Kitchen wears his blue spoon banner
  and gold bell finial. The uploader (`tools/kit/upload_village_pieces.js`) takes `village_props/<sheet>/*.glb`.
- **The Breeding House refined** (`landmark-build` §3c, the fourth building): colours measured on its four-side
  sheets (`LOOKS`, `B_PAINT`): orange-brown timber and pink-cream plaster at era 1, coral at era 2, pink-grey stone at
  era 3, mint glass and warm grey iron at era 4, a warm marble at era 5; era 1's thatch thick with each course
  proud (the shared thatched `gable_roof` mould) and a shaggier lean-to; rebuilt and uploaded.
- **Proof**: Edit preview of the yards at levels 10-50 (Breeding, Garden), 10/30/40/50 (Training); Play in StudioTest:
  Breeding 40, Garden 20, Training 30, Kitchen 30 (`review/yards-fences-gates.jpg`), the Breeding House at 10-50
  (`review/breeding-body-l10.jpg` to `-l50`, before and after in `review/breeding-refine-before-after.jpg`), the
  props earlier the same day. No new console error. CHECK OK (829 passed), TYPES OK.
- **Not verified**: the phone view; the yards at every level in Play (only one level each). The test place's map is
  older than `Layout`: its terrain stands over the yard floors and buried the fences, so the yard shots stand on a
  temporary lawn (Play only, never saved), and the Breeding shots on wild grass, not the stud yard.
- Not worn yet: the Dock's bank fence and the village's outer wall keep their own; the kitchen's signs, emblems
  and windows are uploaded but not placed.
- **Next**: the Training Hall refined (its era-1 thatch takes the new `gable_roof` straw at its rebuild), then the Dock.

## 2026-11-18 — village props reviewed (the owner: the old generated props are not pretty enough)

- `docs/areas/village-v2/props-review.md`: the 141 `generate_mesh` props the live modules place were shot one by one in
  MapWork and judged against the owner's era sheets: 50 keep, 14 swap to Meshy pieces we already own, 77 redo (mostly
  eras 4-5, which came out modern or sci-fi plastic). Marked sheets in `props/review/`.
- Proposed: phase 1 the village common (benches, market stalls, notice boards, garden centrepieces, gazebos, fountain
  pieces: 23), phase 2 the areas' work props (57), phase 3 new pieces (wall lanterns, hanging baskets, banner poles,
  picnic tables, bird house and beehive: 21). Meshy has 18 credits; topping up is the owner's call.
- **Next**: the 14 free swaps, once the landmark session is done with the yard modules; then the owner's choice of sets.

## 2026-11-18 — the Garden refined against its four-side sheets (`landmark-build` §3c, the third building)

- **Shape** (Blender, rebuilt and uploaded: `GardenBody1`, `GardenLean1`): era 1's thatch thick with each course
  standing proud (tiers, as the sheet), a fat ridge roll, the barge boards moved under the straw's ends; the
  lean-to's straw shaggier.
- **Colour** (`Garden.luau` `LOOKS`, mirrored in `G_PAINT`; no rebuild, the shared fields did not change), measured
  with `sheet_colours.py`: era 1 orange-brown timber and plank walls, warm cream plaster; era 2 green teal timber and
  window frames (it was a blue teal), cream plaster; era 3 warm mid-brown timber, a pale pink-grey stone storey and
  window surrounds; era 4 mint glass (walls and fans 0.15 see-through), a warm grey iron tuned in Play (navy black
  before); era 5 a warm marble.
- **Proof**: the Edit preview at levels 10-50 with the uploaded meshes; one play test in StudioTest, the five levels
  in daylight (`review/garden-body-l10.jpg` to `-l50`, before and after in `review/garden-refine-before-after.jpg`),
  no Garden error in the console. CHECK OK (829 passed), TYPES OK. The preview folder was destroyed.
- **Not verified**: the phone view; walking in (shell and door unchanged). The test place's garden cell is wild
  forest: its terrain and trees were cleared in Play only, so the new shots stand on grass, not the stud yard.
- Left open: the Granary's and the Kitchen's era 4 iron are darker than the Garden's (one look at the three side by
  side); era 1's shared thatch (232, 190, 84) is paler than the sheets' gold; era 4's vault stays the village's blue
  slate (one roof an era) where the sheet draws glass.
- **Next**: the Breeding House by the same loop, then the Training Hall and the Dock.

## 2026-11-18 — the Kitchen refined against its four-side sheets (`landmark-build` §3c, the second building)

- **Shape** (Blender, `landmark_bodies.py`, rebuilt and uploaded): every era's chimney a broad stack 1.2 times wider
  and standing 4 over the ridge (it was 6.5, a thin pipe); era 1 thatch thick and shaggy with a fat verge roll; era
  1's lean-to over the table in the same straw, its own model `KitchenLean1` (a new row) over the module's slab,
  which stays the collider.
- **Colour** (`Kitchen.luau` `LOOKS`, mirrored in `K_PAINT`), measured with `sheet_colours.py`: era 1 warm
  mid-brown timber, pinkish cream plaster, mauve-grey fieldstone chimney; era 2 teal timber and frames on cream;
  era 3 a pale warm stone storey, mid-brown timber; era 4 mint glass (the front glass and canopy 0.15 see-through,
  at 0.4 they read navy over the dark hall), a lighter grey iron.
- **One roof an era**: era 4's slate (66, 108, 186), set by the Granary's round in the Granary only, now on all six
  landmarks (`Boathouse`, `Garden`, `BreedingHouse`, `TrainingHall` and every `*_PAINT`).
- **Proof**: the Edit preview at levels 10-50 with the uploaded meshes; one play test in StudioTest, the five
  levels in daylight (`review/kitchen-body-l10.jpg` to `-l50`, before and after in
  `review/kitchen-refine-before-after.jpg`), no Kitchen error in the console. CHECK OK (829 passed), TYPES OK.
- **Not verified**: the phone view; walking in (the shell and door did not move); the other four landmarks' new era
  4 roof colour was not looked at in Studio (a colour only).
- Left as is: era 1 thatch (232, 190, 84) is shared by all six and a little paler than the Kitchen's sheet; era 4
  keeps the village's blue slate vault where the Kitchen's sheet draws glass (one roof an era).
- **Next**: the Garden by the same loop, then the Breeding House, Training Hall, Dock.

## 2026-11-18 — the Granary refined against its four-side sheets (the first building of `landmark-build` §3c)

The owner: "xem những hình tham chiếu cho từng tòa nhà, so sánh rồi chỉnh sửa theo hình mẫu cho đến khi đạt chất
lượng tốt nhất" (one building at a time; he dropped the decor GLBs he sent earlier as too poor, "tập trung sửa những
công trình nhà thôi"). The Granary is done; the Kitchen is next, then the Garden, Breeding House, Training Hall, Dock.

- **Shape** (Blender, `landmark_bodies.py`, rebuilt and uploaded): era 1 thatch about twice as thick with a fat
  verge roll, ridge and knob, the barge boards dropped under it, and a round door head (rise 1.5, it was 0.75);
  eras 2-3 an arched gable window in place of the round one, the king post split round it and the struts ending
  beside it (the module's part fallback the same); era 2's red brick door surround its own mesh
  (`GranaryBody2_Surround`, a new row).
- **Colour** (`Granary.luau` `LOOKS`, mirrored in the script's `PAINT`), measured on the sheets with the new
  `tools/map/sheet_colours.py`: era 1 warm plaster, orange-brown timber; era 2 cream plaster, sage timber, green
  window frames, red brick arch and keystone (it was a gold block), pale plank silos with iron hoops; era 3 warm
  stone and mid-brown timber (the shaded tone read black); era 4 grey iron (not navy), mint glass and tower, light
  stone foot, brighter slate, windows lit warm; era 5 windows lit warm.
- The loft hoist's sack hung across the new gable window: the jib went up under the ridge, the rope shorter.
- **Proof**: the Edit preview at levels 10-50 with the real uploaded meshes (StudioTest); one play test in
  StudioTest, the five levels shot in daylight (`review/granary-body-l10.jpg` to `-l50`, before and after side by
  side in `review/granary-refine-before-after.jpg`); no Granary error in the console. CHECK OK (829 passed),
  TYPES OK. The preview folders were destroyed.
- **Not verified**: the phone view; the house on its real plot at its real level (the shots rebuild the stage on
  the test place's plot); walking in was not repeated (the shell and the door did not move).
- **Next**: the Kitchen by the same loop (skill `landmark-build` §3c step 7 has what this round taught).

## 2026-11-17 (late night) — all six landmarks rebuilt in Blender: the method proved on the Granary's era 1

The owner: "dựng lại tất cả các công trình bằng blender ... với mỗi tòa nhà bạn hãy yêu cầu chatgpt cho xem hình
tham chiếu ở các mặt khác nhau", "cánh cửa chính mở nhé, và có thể đi vào bên trong nhà", and "chủ yếu là dựng phần
khung và kết cấu của căn nhà thôi, những phụ kiện kiểu như đèn, hoa, chậu hoa, các thứ khác đều có sẵn rồi".

- **Method** (skill `landmark-build` §3a): each era's visible shell is ONE Blender model `<Name>Body<era>`, one mesh
  a material, on the module's own numbers, held at `b.at(0, 0, 0)`; the old part shell stays hidden inside it as the
  collider (`b.ghost` in `Architecture.luau`); every fixture a level switches on is untouched (the kit's).
- **Done**: four-side reference sheets of the Granary's five eras (`docs/areas/village-v2/views/`, request rows in
  `tools/chatgpt/views.py`; chats era 1 `/c/6afc3a67-50b8-83ec-9bf5-228677a0cbb2`, 2 `/c/6afc3b25-de04-83ec-b3b4-de08fb7a8846`,
  3 `/c/6afc3b8a-278c-83ec-9d77-612979c2c34e`, 4 `/c/6afc3bb8-7c34-83ec-9ef5-4c57c63d9ecf`, 5 `/c/6afc3bd8-4670-83ec-b3ca-3fe86d7dbcbe`);
  `GranaryBody1` (`tools/blender/landmark_bodies.py`, 14088 triangles, 7 meshes, uploaded, rows in
  `src/shared/ConfigMeshyKit.luau`); `Granary.luau` wears it at era 1 (`SHELL`, `shell(on)`).
- **Proved** in the StudioTest play test at levels 1 and 10 (`review/granary-body-l1.jpg`, `-l10.jpg`): the
  character walked in through the great door, the walls stopped it from inside and outside, no error of this job
  in the console. TYPES OK, CHECK OK (829 passed).
- **Granary eras 2-5 done** (same night): one builder `granary(era)` on the module's `LOOKS` gives `GranaryBody2`
  to `GranaryBody5` (17988, 21416, 19016, 22932 triangles; a mesh a colour field of the Look, 33 rows in
  `ConfigMeshyKit.luau`, uploaded); `Granary.luau` wears them (`SHELL_LATER`, `SHELL_GLASS`: the glasshouse keeps
  its own glass walls). Proved in the StudioTest play test: "level 20: stands at x -0.0 y 8.7 z 19.3 after 3.1 s",
  level 30 z 18.0, level 40 z 19.1, level 50 z 19.2 (door at z 0), console clean; shots
  `review/granary-body-l20.jpg`, `-l30`, `-l40`, `-l50`. CHECK OK (829 passed), TYPES OK.
- **Kitchen done (2026-11-18)**: four-side sheets of its five eras (`views/kitchen_views_era1..5.webp`; chats, eras
  1-5: `/c/6afc4df5-10a0-83ec-8570-26d026e2485c`, `/c/6afc4e2d-34d8-83ec-9045-25310a59ff3b`,
  `/c/6afc4e42-3c74-83ec-a91b-e695d75389a5`, `/c/6afc4e57-9f44-83ec-982c-7a78b876e89a`,
  `/c/6afc4e6c-1b08-83ec-9a80-6a76f8a0ef3c`); `kitchen_set(era)` in `tools/blender/landmark_bodies.py` gives
  `KitchenBody1` to `KitchenBody5` (12724, 7564, 13108, 13804, 7396 triangles) and era 1's three switched pieces
  (`KitchenTruss1` the open truss of levels 1-6, `KitchenGable1` the plaster gable that closes it, `KitchenStack1`
  the upper chimney from level 8); 53 rows in `ConfigMeshyKit.luau`, uploaded; `Kitchen.luau` wears them (`SHELL`,
  `shell(on)`; the wing, the flue, the terrace and every fixture stay the game's). Timbers that stood out of the
  roof in the first preview were mended (the roof-line rule, skill `landmark-build` §3a) and uploaded again.
  Proved in the StudioTest play test at levels 1, 10, 20, 30, 40, 50: "walk in to z 8: x 0.0 y 2.2 z 7.2 after
  2.6 s" (front wall at z -5), the back wall stopped the character from outside at z 20.6, the side wall from
  inside at x 19.1 (eras 1-2), console clean; shots `review/kitchen-body-l01.jpg`, `-l10` to `-l50`.
  CHECK OK (829 passed), TYPES OK.
- **Garden done (2026-11-18)**: four-side sheets of the house's five eras (`views/garden_views_era1..5.webp`, rows
  in `views.py`: the sheet shows the whole fenced garden, only the house is asked for); `garden_set(era)` gives
  `GardenBody1` to `GardenBody5` (4188, 3332, 4288, 4528, 3960 triangles) and five switched pieces: era 1's open
  truss (`GardenTruss1`, levels 1-6), the gable that closes it (`GardenGable1`, from level 7), the lean-to
  (`GardenLean1`, from level 8), era 3's low roof over the stone storey (`GardenRoof3`, levels 21-29) or the
  timber storey under its roof (`GardenStorey3`, level 30); 47 rows in `ConfigMeshyKit.luau`, uploaded; `Garden.luau` wears them
  (`SHELL`, `shell(on)`; dormers, the water tower, the yard and every fixture stay the game's). From here on the
  era clusters are SHARED moulds in `landmark_bodies.py` (`arch_at`, `ring_band`, `arch_wall`, `rafter_pair`,
  `cross_roof`, `barrel`): the three houses left call them with their own numbers. Seen in the Edit preview at
  levels 1, 8, 10, 20, 25, 30, 40, 50; proved in the StudioTest play test at levels 10, 20, 30, 40, 50: "L10: from
  y 4.2 z 6.0 to x 0.0 y 5.2 z 37.2" and the same at the other four (yard at y 0, the house floor 1.04 higher, the
  open front at z 18.5, the back wall at z 44.5), no Garden error in the console; shots
  `review/garden-body-l01.jpg`, `-l10`, `-l20`, `-l25`, `-l30`, `-l40`, `-l50`. CHECK OK, TYPES OK.
- **Breeding House done (2026-11-18)**: four-side sheets of the hall's five eras (`views/breeding_views_era1..5.webp`;
  chats, eras 1-5: `/c/6afcd155-954c-83ec-a15c-b5949d62fb95`, `/c/6afcd204-3c44-83ec-8de2-ac272462d57e`,
  `/c/6afcd2bf-1c20-83ec-8936-7bf86676bd91`, `/c/6afcd456-2f28-83ec-b876-dae45432b5a9`,
  `/c/6afcd4a6-b3e8-83ec-adae-3a3914868968`); `breeding_set(era)` gives `BreedingBody1` to `BreedingBody5` (5816,
  3288, 6640, 6916, 4712 triangles) and seven switched pieces: era 1's open truss (`BreedingTruss1`, f < 2), the
  gable that closes it (`BreedingGable1`), the warm room (`BreedingLean1`, f 3) and its chimney
  (`BreedingChimney1`, f 4), era 2's wing (`BreedingWing2`, f 8), era 3's low roof (`BreedingRoof3`) or its jettied
  storey (`BreedingStorey3`, f 14); 64 rows in `ConfigMeshyKit.luau`, uploaded; `BreedingHouse.luau` wears them
  (`SHELL`, `shell(on)`; the heart, the dormers, the egg and its drum, the goo boiler and every fixture stay the
  game's). Built almost wholly from the shared moulds, six new ones added (`planks`, `plank_door`, `gable_roof`,
  `gable_wall`, `stone_stack`, `box_room`). **A fault older than this job mended**: `SPLIT_Z` 19 left what the
  hall carries on its face at its drawn size under the grown hall (era 3's storey windows and flower boxes hung
  inside the arch; era 5's columns, pediment ornaments and roof pipes stood small under the grown entablature);
  the split is 17.4 now. The warm room's hay bale is the kit's `HayBales_Stack`, not a box. Seen in the Edit
  preview at 10, 20, 30, 40, 50; proved in the StudioTest play test at the same five: "4.0/10.9 4.0/19.6 4.0/28.0
  4.0/35.5 4.0/39.2" at level 10 and the same line at 30, 40 and 50 (x/z in the area's frame, the open front at
  z 20, the nests inside at 40), no Breeding House error in the console; shots `review/breeding-body-l10.jpg` to
  `-l50`. CHECK OK (829 passed), TYPES OK.
- **Training Hall done (2026-11-18)**: four-side sheets of the hall's five eras (`views/training_views_era1..5.webp`,
  rows in `views.py`); `training_set(era)` gives `TrainingBody1` to `TrainingBody5` and fourteen switched pieces:
  era 1's open truss (`TrainingTruss1`) or the gable that closes it (`TrainingGable1`), the lookout
  (`TrainingLookout1`, f 4) and its cabin (`TrainingCabin1`, f 5); the tower of eras 2 to 4 at its two heights
  (`TrainingTower2` or `TrainingTall2` at f 10, `TrainingTower3` or `TrainingTall3` at f 15, `TrainingTower4` or
  `TrainingTall4` at f 20); era 3's low roof (`TrainingRoof3`) or its storey (`TrainingStorey3`, f 14); era 5's
  roof (`TrainingRoof5`) or its vault (`TrainingVault5`); 91 rows in `ConfigMeshyKit.luau`, uploaded;
  `TrainingHall.luau` wears them (`SHELL`, `shell(on)`; the shield, the banners, the kit columns, lamps, urns,
  masts and every fixture stay the game's). **Two faults found by looking**: (1) `bodied` asked for `<body>_Roof`,
  a field bodies 3 and 5 have not, so those eras silently kept the part build (the preview's mesh count, 16 and
  221, named it; it asks for `_Stone` now: 31 and 231); (2) older than this job, `SPLIT_Z` 16.5 left what the hall
  carries on its face at its drawn size before a hall 1.9 times bigger (the capital's portico, lamp standards and
  urns, the steel era's masts, the stone era's shoulder lamps, the shield's swords, which stand 1 proud of their
  disc): the split is 13.5 now. Seen in the Edit preview at 10, 20, 30, 40, 50; proved in the StudioTest play test
  at the same five, walked from the yard into the hall (x/y/z in the area's frame, the grown hall's front at 17.4,
  its back at 42.5): the character stood at z 31.1, 31.2, 31.2, 31.3, 31.1 at a level y of 5.3 to 5.4; no Training
  Hall error in the console; shots `review/training-body-l10.jpg` to `-l50`. CHECK OK (829 passed), TYPES OK.
- **Dock done (2026-11-18)**: four-side sheets of its five eras (`views/dock_views_era1..5.webp`, rows in
  `views.py`); `dock_set(era)` gives `DockBody1` to `DockBody5` and fifteen more models: era 1's open truss
  (`DockTruss1`) or the gable that closes it (`DockGable1`, f 1); era 3's low roof (`DockRoof3`) or its timbered
  storey (`DockStorey3`); era 5's roof (`DockRoof5`) or its vault (`DockVault5`, f 23); the lighthouse as its own
  model at each height (`DockLight1` to `DockLight5`, `DockTall2` to `DockTall5` once grown); 85 rows in
  `ConfigMeshyKit.luau`, uploaded; `Boathouse.luau` wears them (`SHELL`, `shell(on)`, `bodied` on `_Stone`; the
  floor, the end fans, the fish sign, columns, lanterns, banners, the gallery, lantern room and beacon stay the
  game's). Its mesh pieces all stand at z 28 or behind, so nothing of the body is left in front of the split 21.
  Seen in the Edit preview at 10, 20, 30, 40, 50 (29, 30, 28, 30, 54 mesh pieces); proved in the StudioTest play
  test at the same five, walked from the landing through the open front (x/y/z in the area's frame, the grown
  house's floor at z 68.7 to 94.2): the character went from z 61 to 65 on the landing to z 88.2 to 88.4 inside at
  a level y of 5.1 at every level; no Dock error in the console; shots `review/dock-body-l10.jpg` to `-l50`.
  CHECK OK (829 passed), TYPES OK.
- **All six landmarks are Blender bodies now.**
- **NEXT (the owner, 2026-11-18): refine the buildings one by one**, proportions and small details, "cho đẹp mắt
  và hoàn thiện hơn". Hand-over for a new session: read skill `landmark-build` section 3c (the loop, where each
  kind of fix lives, what must not move), then the one building the owner names. Build command:
  `tools\blender\landmark_bodies.ps1 <Model> ...` (written 2026-11-18 from the session's scratchpad scripts, NOT
  yet run from this path). Not made yet, wanted for this step: a play-test helper file (the session's `_G.Walk`,
  `_G.DockShow`, the daylight camera lived only in Studio; their recipe is in `studio-build/LESSONS.md`) and a
  sheet that lays a four-side reference beside the model's four elevations. Later: the village layout; an era-1
  silo piece for the Granary.
- **Not verified / open**: the phone view; the houses on their real plot (the open StudioTest holds a map older
  than `Layout`: reopen it after a rebuild from MapWork; for the Garden's proof the wild rocks and trees on its
  cell were hidden and the terrain cleared in Play, with a test pad as the yard's ground); the Granary's side and
  back walls at eras 2-5 were seen in the Edit preview only; the Kitchen's side wall at eras 3-5 was not reached in
  Play (a stove stood in the way); the Garden's side and back walls were not walked against; the yellow flower
  box under the Garden's cross gable hides most of that window at eras 2 and 3 (the game's own, as before); the
  Breeding House's side and back walls were not walked against, and the hay stack was seen in the Edit preview
  only; the Training Hall's side and back walls and its tower were not walked against; the Dock's side and back
  walls and its lighthouse were not walked against, and its proof stood on stilts over grass (that test map has no
  pond under it); whether the Granary, the Kitchen and the Garden leave face pieces in front of their own split
  was not looked for (the Breeding House and the Training Hall did).

## 2026-11-17 (night) — the garden's tool stores of eras 4 and 5, built in Blender; Blender first from now on

- The owner chose proposal 1 of `garden-ladder.md` ("Nhà kho thời kỳ 4-5"), then asked why part-built things are not
  as beautiful as ChatGPT's pictures and why Blender is not used ("blender dựng hình tốt hơn là dùng roblox"). Both
  stores are whole Blender buildings, one mesh a material (`tools/blender/granary_pieces.py` `tool_store_tech`,
  `tool_store_royal`; reference `docs/areas/village-v2/garden-toolstore-ref.jpg`, ChatGPT chat
  `/c/6afc0c66-1cb0-83ec-98e6-f69476698b95`), uploaded (13 meshes, ids in `Config.LibraryKit.Props`) and stood at
  the shed's spot by `Garden.toolStore` from `GardenStages.build`, door to the beds.
- Seen in the MapWork play test at 40 and 50, close from two sides and from above the gate
  (`docs/areas/village-v2/review/toolstore-*.jpg`). TYPES OK, CHECK OK (829 passed). MapWork saved, StudioTest rebuilt.
- The new default (skill `landmark-build` §3): Blender for every visible regular shape, parts only for hollow shells
  and floors, Meshy for sculpted ornaments.
- **Second round, the same night** (the owner: "chưa giống lắm, hãy cải thiện thêm một lần nữa", then "chúng ta có
  sẵn một số props cho cây đèn rồi, hãy dùng nó"): both stores rebuilt against the picture, measured off it at the
  footprint's width: about 12 studs tall, block plinths the door cuts through, jointed blocks, big stepped roof tiles,
  the steel store's wide lunette with its gear, a heavier riveted frame and a thick pipe; the marble store's front is
  no longer symmetric (door and pediment left, one round window right, columns on pedestals), its hip roof stops
  inside the gold cornice and the pediment stands at the cornice's edge. The steel store's lantern is now the kit's
  `WallLantern_Iron` (the Blender one and the `_Glow` mesh are gone). The stores have their own colours where the
  picture differs from the big house (`STORE` in `Garden.luau`); the roof stays the era's. 6970 and 5844 triangles.
  Seen in the MapWork play test at 40 and 50 (`review/toolstore2-*.jpg`). TYPES OK, CHECK OK (829 passed).
- The owner on the second round: "dựng hình tốt đấy, lưu lại bài học đi". The recipe is in
  `.claude/skills/studio-build/LESSONS.md` ("Whole small buildings from Blender", second round) and skill
  `landmark-build` §3. **Next session**: the owner picks the job; nothing is half done. Open offers he has not
  answered: the garden house's facade rebuilt in Blender; the village layout.
- **Not verified / open**: the phone view; no ChatGPT review of the stores (two small side works); the marble store's
  laurel is still scripted leaves (a sculpted one would be the owner's Meshy); the landmarks' own facades are still
  parts; the era-5 roof material (ClayRoofTiles, the era's) draws curved tiles where the picture has flat slates.
  The play test's log shows one error that is not this job's: `SlimeFaceStage` (a test stage left in MapWork's
  player scripts by `tools/slime`) cannot find `CreatureRig`.

## 2026-11-17 (evening) — the big village is in the saved place: plots, pond 3x, piers per era, the four yards

The section below this one is done: MapWork was regridded (`tools/map/regrid_plot.luau`, not built again), saved
(4:35 PM) and `assets/raw/StudioTest.rbxl` rebuilt from it. TYPES OK, CHECK OK (829 passed). Numbers and the
fence rule: `docs/VILLAGE_SCALE.md` §6.

- Pond 3.04 times its water (`Config.Village.Pond`), the Boathouse pulled forward (`Config.Map.AreaPull`), the pier
  restyled per era at its size, the Dock locked (`docs/areas/fishing.md`). `Packs.FarStuds` 2394 (from the log).
- The owner's notes on the level-50 top-down, all built and seen in the MapWork play test (from above and from the
  side; not on a phone):
  - Garden: the fence round the grown house (x +-46.8, z -12..44.5), and, his second note ("tại sao nửa đằng sau
    ... lại để màu xanh? hãy cho cả khu này thành màu đất"), soil over the WHOLE fenced garden at every level.
    Seen at 1 and 50. His third and fourth notes ("khoảng 4 garden bed thôi ... đất trống để bố trí các công
    trình phụ trợ, trang trí"; "đúng với chức năng chứ không phải cứ đặt cho đầy ... chưa có hãy đề xuất"): 2
    beds, 4 from era 2 (20 / 40 crop plots); from era 2 a work yard on the tower's side (the kit's tool shed at
    eras 2-3 only, the machines before it) and a seat on the other (bench, lamp, two flower beds, in the era's
    models); the rest of the soil open. Six pieces proposed and not built (`garden-ladder.md`). Seen in the
    MapWork play test at 20, 30, 40 and 50 from above the gate; not on a phone. Saved 4:53 PM.
  - Training: fence x +-35.72, z -16.4..38.3; floor to it, also beside the hall; stations along the side fences.
  - Kitchen: the terrace goes back past the wing with four parasol tables from level 27 (a modest step; an L round
    the back of the house was thought of and not built).
  - Breeding: fence x -44.3..52.3, z -19..43; floor to it; the four incubators inside, in two rows on the -x side;
    the pipe lands on their pad.
- **Not verified / open**: the phone view; the food balance with up to 40 crop plots; part counts of the bigger
  fences; `VillageStages` / `VillageWalls` hand-typed offsets, `Config.Pads.Spots`, `Guide.HomeShare` against the
  390 plot (the log warns "village path failed: flowers > player - using plaza route"); village Nature is sparse
  on the bigger lawn; the breeding yard's +x wing is empty; era-5 marble floors are very bright at noon; the
  pier's bait stall and tubs do not change with the era. Seen in the log and NOT this job's: `CreatureRig is not
  a valid member of ... SlimeFaceStage` (SlimeActor line 28).
- **Next (the owner picks)**: the village's own layout and pieces for the 390 plot (plaza, stalls, paths, lamps,
  trees), then a publish with a shutdown of old servers if the save shape changed (it did not in this job).

## 2026-11-17 (later) — the grown houses and the 390 plot are in the code; the saved place is NOT rebuilt yet

(Superseded by the section above: the place is rebuilt.) The code put the plots and villages where the saved
place had no pads, and Plot5's static content was still laid out for the 76 cell.

- The owner approved the six sizes from the line-up ("Được, làm tiếp"). Done in the code (TYPES OK, CHECK OK
  829 passed; seen in the Edit line-up at level 50 with the spec's K at 1: the same sizes as the approved
  picture; NOT in Play, not on a phone):
  - `Config.Village.HouseScale`; `Architecture.grow / grown / grownBox`; each landmark's `build` is `raise` then
    `grow`; each `footprint` is the grown box. Details in `docs/VILLAGE_SCALE.md` §6.
  - `Config.Map.PlotSize` 390; `WorldPlan.Village` PadRadius 290, GateOut 232; the eight villages in two tiers,
    West Cross and East Cross, the lane and spokes re-routed, `WorldPlan.curve`; `Packs.FarStuds` 2310.
- **Next, in this order**: (1) MapWork: back it up (`C:\tmp\MapWork.before-scale2.rbxlx`), open it, terrain rows
  0-34 and `sea` (`tools/world/build_terrain.luau`), `build_sites`, `build_scatter`, then the Plot5 template
  (`tools/map/build_*_l1`, `build_village`, `stud_floor`, `pond_water_l1`, `polish_plot`, `tidy_plot`,
  `dress_village_trees`, `dress_village_rocks`: several carry hand-typed numbers of the 228 plot), `prepare_plots`,
  the map picture (`tools/world/map_picture.ps1`, upload, `Config.World.Map.Image`), `lune run
  tools/build_publish.luau studio`. (2) yards and stations in each `*Stages` module for the 130 cell
  (`Architecture.grown` gives where a drawn point of the house went); `VillageStages` / `VillageWalls`
  hand-typed offsets (`GATE_X`, `CENTRE_FOOT`, stalls, the area "front" points in `PATHS`), `Config` `Pads.Spots`,
  `AreaUpgrade`'s pond entrance. (3) the pond 3 times its water area (`PondStages` `LOBES`, `GROW`), the piers
  per era at their present size, the Dock's lock, `docs/areas/fishing.md`. (4) one play test: read the server's
  "zombies: ... the farthest F studs" line into `Packs.FarStuds`.

## 2026-11-17 — the village grows: one roof an era, deeper halls, the six houses enlarged in a line-up; plots next

- The Dock was built after the owner's yes and committed as a checkpoint (`4d99066`: `Boathouse.luau` on
  `Architecture` through five eras, the fish emblem B15, ChatGPT's one review and the last edit, ONE lighthouse
  window at his word). It is NOT locked: he found the house and the pond far too small against the pier.
- His rules since (all in `docs/VILLAGE_SCALE.md` §6 and memory `village-bigger-pier-standard`): the pier keeps
  its size and is the standard; a house body at least 1.5 pier lengths wide and one deep; the lakeside house is
  the reference, the Granary central and larger; pond water 3 times its area; plots grow with the houses; judge
  from above, all six side by side; roofs of one era alike, the Granary's, domes and vaults too.
- **In the code now** (types OK, check OK 827, seen in the Edit line-up at levels 10, 20, 30, 40, 50; not in
  Play, not on a phone): (1) one roof an era in all six modules - thatch, red clay tiles, red clay tiles, blue
  roof shingles, blue clay tiles (`LOOKS[era].roof` and `mats.roof`); the era-4 and era-5 vaults and every royal
  dome wear `L.roof` (the Granary's era-5 domes too); end fans stay glass; the Breeding House keeps its egg and
  goo lanterns stay glass. (2) deeper halls: `depth` 10.4 Boathouse, 13.2 Training Hall, 11 Breeding House, 10
  Garden; their side walls are long and plain (one window): detail to add.
- **Only in the line-up** (`tools/map/lineup_preview.luau`, spec `tools/map/lineup_spec.txt`, run
  `real_kit_preview.luau` first): the house groups scaled K = 2.2 Granary, 1.45 Kitchen, 2.6 Garden, 2.3 Breeding
  House, 1.9 Training Hall, 2.45 Boathouse; bodies then about 37-44 wide and 25 deep, the Granary 53 x 40. The
  pictures went to the owner. The game still builds every house at K 1 in its 76 cell.
- **Next, in this order** (waits for his word on the sizes): K into `Config` and the modules (house sections in a
  child Model, `ScaleTo`), each `footprint`; the plot grid (`PlotSize` 228 to about 390, villages apart, MapWork
  ground by `VILLAGE_SCALE.md` phases B-E: MapWork must be opened); yards and stations re-spaced; the pond 3 times
  its water area; the piers checked era by era against the houses' materials; then the Dock's lock.
- Not updated: `docs/areas/fishing.md` still describes the old dock. The line-up folders and previews in
  StudioTest's Edit datamodel are destroyed, the camera's field of view is back at 70.

## 2026-11-17 — the Dock: the five-era sheet and the ladder; nothing built, the sheet waits for the owner's word

- The owner chose the dock as the next landmark ("Bến tàu"). Skill `landmark-build`, steps 1-3: ChatGPT's first
  sheet (new chat `/c/6afb9646-8c94-83ec-883d-ece4941c74f5`, with the Training Hall's and the Garden's sheets and
  the village's three concept paintings) is `docs/areas/village-v2/dock-ref-sheet.jpg`, cut into
  `dock-ref-era1..5.jpg`, and was sent to him.
- His note on it, the same hour: the pond is drawn small, in the village it must be bigger, "không phải chỉ là cái
  hồ bé tí". So the sheet is the model for the buildings only: the pond keeps the game's size (about 52 studs
  across, twice the sheet's) and its two new lobes; the boathouse stands on the back bank, taking no water.
- The plan, the 50 steps and the shape sorting are in `docs/areas/village-v2/dock-ladder.md`: the boathouse across
  the back bank with its water side open, the lighthouse at its left end (its five forms carry levels 10, 20, 30,
  40, 50), the round fish emblem on the gable, the pier and its boat in front. One new Blender piece (B15
  `FishEmblem`, `hard-pieces.md`), no new Meshy piece.
- **Next**: his yes on the sheet; then steps 4-9 (module `src/server/Boathouse.luau` on `Architecture`, called from
  `PondStages.build`; measure the back bank first: it may need the ground grown once at the back).

## 2026-11-17 — the Training Hall landmark built, play-tested, reviewed once and locked

- The owner approved the sheet ("Duyệt, dựng đi"). Built by skill `landmark-build`, steps 4-9.
- **What is in the game**: `src/server/TrainingHall.luau` on `Architecture`, called from `TrainingStages.build`
  (which keeps the floor, the dummy, the target, the weapon rack, the banner pole, the training spots and the four
  station slots; its stands, canopy, scoreboard, podium and trophy are cut out). One place at every era: the gate in
  the front fence, the hall across the back with an open front a player walks into (thatched drill shed, painted
  dojo, stone barracks with a half-timbered storey, steel and teal glass vault, marble hall with columns, arcade
  wings and a blue glass vault), the banner tower at its right end in five forms (levels 10, 20, 30, 40, 50), the
  round shield with crossed swords over the open front. The ground grew once at the back, for every level. 50 steps
  as in `docs/areas/village-v2/training-ladder.md` (rows 36 and 37 say where the build left the plan).
- **Pieces**: one new Blender piece, `ShieldEmblem` (B14: disc, rim, blades, hilts), built by
  `tools/blender/granary_pieces.py`, uploaded through the owner's cloud place (never saved) and worn (ids in
  `Config` and `art/models/village_ids.json`); six Blender pieces reused; the rest from the owner's Meshy sheets.
  No new Meshy piece.
- **Found while building**: the first play test showed the hall at half the yard's width, a shed against the sheet;
  it now spans 20 to 23 of the yard's 37.6 inside the same fence. Glass at the other landmarks' 0.4 (and at 0.25)
  all but vanished in the game's daylight: this module builds its glass at 0.08.
- **ChatGPT's one review** (likeness 86, 82, 79, 73, 86 by era; finish 78, 73, 72, 74, 80; "approve the architecture
  and progression, with a focused finishing pass rather than a redesign"). **Taken** in the one last edit: era 4's
  lunette as panes in a steel frame (thick bars, a second ring) with teal darker than the sky, thicker purlins and
  pipes, a steel hoop across the goo tank; the capital's blank wing end walls panelled between marble pilasters on a
  plinth under a gold cornice, its four columns a quarter thicker; every lit pane a deep amber (238, 158, 60) so the
  window's bars read in daylight; a post where each gable strut lands (eras 1-3); a cross brace in the foot bay of
  the era-2 tower; the palisade's points as four-sided pyramids; a verge roll and a second eave course on the
  thatch. **Left**: new bands and corner posts on the era-2 tower and more copper pipes at era 4 (both already
  built, now only made stronger), a stone edge band and bigger battlements at era 3 (lowest gain), a narrower
  thatch cap on the lookout (the owner's own Meshy piece).
- **Verified**: `tools\check.ps1` CHECK OK (827 tests) and `tools\types.ps1 src/server` TYPES OK, both after the
  last edit. Two play tests in StudioTest with the real meshes, in daylight, the second AFTER the last edit at
  levels 10, 20, 30, 40, 50: no error in the log (`docs/areas/village-v2/review/training-l*.jpg`).
- **Not verified**: the capital's panelled wing end was seen in the Edit preview only (`training-l50-flank.jpg`);
  the 50 steps were seen at each era's last level, not pair by pair; nobody has played it on a phone.
- **Next** (his to choose): the dock by the same skill; the village's layout; the Granary's 50 steps against the
  step test (postponed by him).

## 2026-11-17 — the Training Hall: the five-era sheet and the ladder (the plan this build followed)

- The owner chose the training ground as the next landmark ("Sân huấn luyện"). Skill `landmark-build`, steps 1-3:
  ChatGPT's first sheet (new chat `/c/6afb80dc-3ab0-83ec-841b-48264f101756`, with the Breeding House's and the
  Kitchen's sheets and the village's three concept paintings) is `docs/areas/village-v2/training-ref-sheet.jpg`,
  cut into `training-ref-era1..5.jpg`, and was sent to him.
- The plan, the 50 steps and the shape sorting are in `docs/areas/village-v2/training-ladder.md`: the hall across
  the back with its open front, the banner tower at its right end (its five forms carry levels 10, 20, 30, 40, 50),
  the round shield with crossed swords as the emblem. One new Blender piece (B14 `ShieldEmblem`, `hard-pieces.md`),
  no new Meshy piece.
- He said yes the same day; the build is the entry above.

## 2026-11-17 — the Breeding House landmark built, play-tested, reviewed once and locked

- The owner approved the sheet ("Duyệt, dựng đi"; reference `docs/areas/village-v2/breeding-ref-sheet.jpg`,
  `breeding-ref-era1..5.jpg`, ChatGPT chat `/c/6afb68c2-6688-83ec-a111-70354f61ff0b`). Built by skill
  `landmark-build`, steps 4-9.
- **What is in the game**: `src/server/BreedingHouse.luau` on `Architecture`, called from `BreedingStages.build`
  (which keeps the map's floor, the nests, the incubators, the work spots and the four prop slots; its old nesting
  shelter, fence and gate are cut out). One place at every era: the gate in the front fence, the hall across the back
  with an open front a player walks into (thatched nest hall, rose cottage, half-timbered stone house, brick, steel
  and glass hatchery, marble and gold royal hatchery), the spotted egg on its roof in five forms (levels 10, 20, 30,
  40, 50), the pink heart with the egg on the front gable, the warm room with its chimney, the right wing. The area
  grew once at the back, for every level: the back fence moved from z 19 to z 30 (`AreaStages` trim lines follow).
  50 steps as in `breeding-ladder.md` (rows 16 and 20 say where the build left the plan).
- **Pieces**: two new Blender pieces, `EggDome` (B12: shell, spots, ribs, bands) and `HeartEmblem` (B13: rim, heart,
  egg), built by `tools/blender/granary_pieces.py`, uploaded through the owner's cloud place (never saved) and worn
  (ids in `Config` and `art/models/village_ids.json`); eight Blender pieces reused; the rest from the owner's Meshy
  sheets. No new Meshy piece.
- **Verified**: `tools\check.ps1` CHECK OK (827 tests), `tools\types.ps1 src/server` TYPES OK, both after the last
  edit. One play test in StudioTest at levels 10, 20, 30, 40, 50 with the real meshes, in daylight: no error in the
  log (`review/breeding-play-l*.jpg`). That play test was BEFORE the last edit.
- **ChatGPT's one review** (likeness 84, 87, 83, 86, 84 by era; finish 77, 82, 80, 83, 85; "approve the architecture
  with targeted polish, no structural rebuild"). **Taken** in the one last edit: the egg worn 1.1 times as wide and
  0.85 as tall at every era (the sheet's eggs are broad domes; mine read as a tall ornament), the era-5 drum a stud
  lower, the heart 1.12 times as wide (its lobes closed into a teardrop from the side), the era-5 marble a shade
  off white. **Left**: shaggier thatch at era 1 (slab thatch with rolls is the owner's way; a fringe of small parts
  is dear on phones), braces and one more flower box on the era-2 wing (lowest gain; the wing has its frame, round
  window and box), and three points already built (era 3 arch stones and keystone under the ivy, the era 4 glass
  vault and brass rivets behind the brick front, the era 5 gold laurel round the heart).
- **Not verified**: the last edit was seen in the Edit preview only (`review/breeding-final-l*.jpg`, all five eras;
  the cone under the egg was shortened after the l20, l30 and l50 shots, its tip is inside the egg); the 50 steps
  were seen at each era's last level, not pair by pair; nobody has played it on a phone. The back wall is plain
  (`review/breeding-flank.jpg`): it stands against the back fence.
- **Next** (his to choose): the training ground or the dock by the same skill; the village's layout; the Granary's
  50 steps against the step test (postponed by him).
- **State left**: StudioTest is in Edit, both preview folders destroyed; the cloud place "Slime" was never saved.
  Uncommitted files of OTHER sessions stay untouched (arena and dungeon code, `art/vfx/*`, `docs/ui/dungeon/*`,
  `art/models/monsters/*.json`, `art/models/accessories/fantasy_wings/`). The picture server
  (`tools/chatgpt/serve.py`, port 18923) dies with the session.

## 2026-11-17 — the Garden landmark built, play-tested, reviewed once and locked

- The owner approved the sheet ("Duyệt, dựng đi"; reference `docs/areas/village-v2/garden-ref-sheet.jpg`,
  `garden-ref-era1..5.jpg`, ChatGPT chat `/c/6afb4b95-2914-83ec-b096-95f99182ce68`). Built by skill `landmark-build`,
  steps 4-9.
- **What is in the game**: `src/server/Garden.luau` on `Architecture`, called from `GardenStages.build` (which keeps
  the map's floor, the beds, the crops, the work spots and the four prop slots). One garden at every era: the gate in
  the front fence, the garden house across the back with an open front a player walks into (potting shed, tiled
  cottage, stone orangery with a half-timbered storey, steel and glass greenhouse, marble palm house under a blue
  dome), the water tower in the back left corner (well, trestle, windmill) with a wheel that turns
  (`src/client/WindTurn.client.luau`: any sub-Model tagged "Turn"). The area grew once at the back, for every level:
  the fence is x -18..18, z -12..28.5. 50 steps as in `garden-ladder.md`.
- **Pieces**: two new Blender pieces, `WindWheel_Blades` (B10) and `IrrigationArch_Copper` (B11), built by
  `tools/blender/granary_pieces.py`, uploaded through the owner's cloud place and worn (ids in `Config` and
  `art/models/village_ids.json`); eight Blender pieces reused; the rest from the owner's Meshy sheets. No new Meshy
  piece.
- **Verified**: `tools\check.ps1` CHECK OK (827 tests), `tools\types.ps1 src/server` TYPES OK. One play test in
  StudioTest at levels 10, 20, 30, 40, 50 with the real meshes: no Garden error in the console, the rotor turns
  (13.5 degrees in half a second at speed 28), `review/garden-play-l*.jpg`.
- **ChatGPT's one review**: 81 of 100 overall (79, 84, 78, 81, 84 by era), "approve the overall design, targeted
  polish". **Taken** in the one last edit: a darker course on the era-1 thatch (gate and house), the gate's roof 3
  deep instead of 3.6, laths on the era-2 sails, a darker brick red at era 3, a lighter pergola canopy with gaps,
  deeper window gold and a dimmer house light, brighter copper at era 4, gold irrigation hoops and a smaller gate
  crown at era 5, bigger gold urns on the balustrade. **Left**: a new floor an era (his stud look, the map's soil
  floor), new goo tanks and bed pipes (outside the ladder), and four points that are already built but hidden behind
  the rose arch and the ivy.
- **The owner's note, the same day**: "cái cổng hoa này có thể bỏ đi, trông nó không hợp với khu vườn này". The
  rose arch (step 19) is gone; step 19 is now two round clipped bushes in pots where the path reaches the house
  (`BushPot_Round` from his sheets), so the level still has its change. Seen in a play test at levels 30 and 50
  (`review/garden-door-l30.jpg`, `-l50.jpg`); CHECK OK, TYPES OK. The `garden-final-*` and `garden-play-*` shots
  still show the arch.
- **Not verified**: the rest of the last edit was seen in the Edit preview only (`review/garden-final-l*.jpg`); the
  50 steps were seen at each era's last level, not pair by pair; nobody has played it on a phone.
- **Next** (his to choose): the breeding pen, the training ground or the dock by the same skill; the village's
  layout; the Granary's 50 steps against the step test (postponed by him).
- **Hand-over (the session ended here at his word, 2026-11-17)**: a new session reads this entry, then skill
  `landmark-build` (it now holds the Garden's lessons, step 12 for his notes on a finished landmark, and the rule
  "no ornament across an entrance"). Commits `875e2e1` (Garden) and `730f6d7` (rose arch out) plus the hand-over
  commit are on `main`, not pushed. Uncommitted files of OTHER sessions stay untouched (arena and dungeon code,
  `art/vfx/*`, `docs/ui/dungeon/*`, `art/models/monsters/*.json`, `art/models/accessories/fantasy_wings/`).
  StudioTest was left in Play with the garden at level 50 (his session; a restart clears it); both preview folders
  are destroyed; the cloud place "Slime" was never saved. The picture server (`tools/chatgpt/serve.py`, port 18923)
  dies with the session: start it again before any ChatGPT job.

## 2026-11-17 — the Kitchen landmark built, reviewed once and locked; the owner's 80 sheet pieces cut and fitted

- The owner approved the sheet ("Duyệt") and sent two deliveries of Meshy sheet models (many props in one GLB; "take
  the better of a duplicate, repair open faces and smeared colour or leave a piece out").
- **Built**: `src/server/Kitchen.luau` on `Architecture` (`KitchenStages.build` calls it; cooking spots, stove,
  counter and the kit props stay): the hall with its open front, the great chimney on the left, the terrace on the
  right, 25 features over five eras as `docs/areas/village-v2/kitchen-ladder.md` has them.
- **The owner's sheets**: `tools/blender/meshy_sheet_split.py` cut nine sheets into 80 pieces (granary 8, kitchen 4,
  village 13, stall 9, stallitems 9, kitchenkit 7, flowerpots 10, environment 9, restaurant 11), repaired open faces
  and smears, and wrote one `<key>_pieces.glb` a sheet under `art/models/.../meshy/`; their rows are
  `src/shared/ConfigMeshyKit.luau` (merged into `Config.LibraryKit`, every `mesh = 0`). Duplicates: the village
  sheet's wall lantern, hoist sack and ivy corner lost to the granary sheet's. The Kitchen wears 15 of them, the
  Granary two (`GooTank_Glass`; `Banner_SlimeBlue` at the door and the wing); the table is in `hard-pieces.md`.
- **Blender**: two new pieces in `tools/blender/granary_pieces.py` (`ChimneyCrown_Gold`, `VentHood_Copper`); six of
  the Granary's reused. The preview tool is now `tools/map/landmark_preview.luau` (any landmark module).
- **ChatGPT's one review** (chat `/c/6afae216-2974-83ec-a85c-e5b5281ae5b3`, the five Edit-preview shots): likeness
  85 / 85 / 79 / 78 / 88, finish 74 / 77 / 79 / 76 / 83; keep all five designs, no more volume, no more ornaments;
  the weakness is depth, not decoration. **Taken** (inside existing steps, the ladder unchanged): thick straw with
  rolls on the era-1 lean-to; the awning 0.3 thick with a valance on struts; the era-3 arch with a lower spring, a
  higher crown and proud two-tone voussoirs, corbels moved off it; the era-4 glass set 0.9 behind the steel fan,
  a half ring through the spokes; a marble lining and gold imposts in the era-5 portal. **Rejected**: an oven at
  the chimney's foot and a second goo kettle (both there, on the flank its camera could not see:
  `review/kitchen-final-l40-left.jpg`); a jetty beam with corbels at era 3 (there since the first build).
- Also: `Architecture.b.flag` is SmoothPlastic (Fabric's weave turned flags navy-black), the era-5 emblem's plate is
  royal blue (a dark plate was a black blob on marble).
- **Verified**: every era's last level in the Edit preview with the pieces on, after the last edit
  (`review/kitchen-final-l10..l50.jpg`); a StudioTest play test building levels 10, 18, 20, 30, 40 and 50 with the
  stand-ins, no error in the console; `check.ps1` CHECK OK (827 tests), `types.ps1 src/server` TYPES OK.
- **Not verified**: the look of the last edit in Play (only that it builds; the play shots
  `review/kitchen-play-l*.jpg` are from before it); the ten levels of an era pair by pair against the step test; a
  phone frame (the real meshes and the Granary's fits in Play: done, below).
- **The meshes are uploaded (2026-11-17, "use the computer and import it yourself")**: he opened the cloud place
  "Slime" in Studio and `node tools/kit/upload_village_pieces.js <that studio's id>` put all 18 files on his account
  (nine `<key>_pieces.glb`, nine Blender `.fbx`; one Model a file, ids in `art/models/village_ids.json`) and wrote
  the 96 mesh ids and nine sheet pictures into `ConfigMeshyKit.luau` and `Config.luau`. Not in a row and unused:
  `Column_Shaft`, `Pipe_Flange`. Screen control of Studio was refused twice and was not needed; StudioTest (a local
  file) still answers "Scope 'asset:read' has not been granted", so uploads only go through a place saved to Roblox.
- **Facing**: Roblox brings a GLB or FBX in half a turn round (its front to +Z; the chef plaque showed its bare
  back). `server/LibraryKit` turns every such piece back (a "Meshy..." picture or none) and `Architecture.b.mesh`
  keeps the kit's turn; `tools/map/landmark_preview.luau` does the same for uploaded meshes, and
  `tools/map/real_kit_preview.luau` (run before it) fills the preview folder with the real meshes.
- **The owner's veto (2026-11-17)**: the Meshy straw laid over the roof slabs (`ThatchRoof_Gable`) "xấu lắm, use
  your own way": it is no longer worn by the Kitchen or the Granary (part-built thatch with rolls), and `b.thatch`
  is gone. The Granary's whole straw caps (`ThatchCap_Tower`, `ThatchCap_Silo`) stay; he has seen them only in my
  shots.
- **Verified with the real meshes**: both landmarks at the last level of every era in the Edit preview
  (`review/kitchen-real-l30..l50*.jpg`, `review/granary-real-l10..l50.jpg`); a StudioTest play test (Kitchen 30 and
  50, Granary 10 and 40: `review/*-realplay-*.jpg`) with 96 kit meshes loaded and turned, all nine pictures loading,
  no error or "mesh did not load" in the console; `check.ps1` CHECK OK (827 tests), `types.ps1 src/server` TYPES OK.
  **Not verified**: a phone frame; the sheet pieces no landmark wears yet (stalls, stall goods, windows, signs,
  environment), seen only as loading, not placed.
- **Next**: the Granary's 50 steps against the step test (he postponed it), then the next district by skill
  `landmark-build` (garden, breeding pen, training ground, dock) and the village layout.

## 2026-11-16 — the Kitchen, the second landmark: reference drawn, ladder and shape sorting written, nothing built

- The owner: check the Granary's ladder against the new rule later; build the next building now. My choice: the
  Kitchen (the village concept's restaurant with the big chimney), by skill `landmark-build`.
- **Reference** (step 1): `docs/areas/village-v2/kitchen-ref-sheet.jpg` and `kitchen-ref-era1..5.jpg`, ChatGPT chat
  `/c/6afae216-2974-83ec-a85c-e5b5281ae5b3`, first try: an open-fronted cookhouse, the great chimney always on the
  left, the terrace always on the right; thatch shed -> painted with a bread oven and awning -> stone arches with a
  smokehouse turret and parasols -> steel and glass with copper pipes and goo kettles -> marble with two blue domes
  and a golden chef slime. Sent to the owner. **He has not answered yet: that is the gate before any build.**
- **Ladder and sorting** (steps 2-3): `docs/areas/village-v2/kitchen-ladder.md` (50 rows, each a new part, an
  upgrade, a material or a swap; walked on paper against the step test) and the Kitchen's section of
  `hard-pieces.md` (3 pieces for his Meshy, 6 new Blender pieces, 7 reused from the Granary).
- **Not done / not verified**: no code, no Blender piece, no Studio look; the ladder has not been seen side by side.
- **Next, on his yes**: the request for the three Meshy reference pictures, then `src/server/Kitchen.luau` on
  `Architecture` (the cooking spots, stove, counter and props of `KitchenStages` stay), Blender pieces, preview.

## 2026-11-16 — the landmark process written down: skill `landmark-build`

- The owner, after the Granary: roughly fine, he will make some decoration props later; the whole road is to be kept
  as a finished process so the next buildings meet the least trouble and cost the least time and tokens.
- `.claude/skills/landmark-build/SKILL.md`: the ten steps with their gates (reference -> ladder -> sort the shapes
  -> parts -> Blender pieces -> Edit preview -> one play test -> ONE ChatGPT review -> close -> the owner's part),
  which shapes go to parts, Blender or his Meshy, the self-review list, the token savers, the don'ts, a ledger.
- **The owner's upgrade-step rule (new)**: a step is a new ornament, an ornament upgraded, a material moved to the
  next, or one part swapped for the next level's part; small but seen at once, a clear change of shape, colour or
  material, never a count alone ("2 flowers, now 3"). It is section 2 of the skill and the memory
  `upgrade-steps-small-part`.
- **Not done**: the Granary's own 50 steps have not been walked against that test (its 25 features are mostly new
  shapes; the store props of levels 2-5 of each era are the likeliest to be count-only). No code changed.
- **Next**: when the owner names the next district, start at step 1 of the skill.

## 2026-11-16 — the Granary: ChatGPT's final review and the last edit; the architecture is locked

- The owner's process: my own way first, the finished version to ChatGPT once, one last edit. Sent: the five eras with
  the Blender pieces on (`docs/areas/village-v2/review/granary-final-l*.jpg`, now the shots AFTER the last edit), chat
  `/c/6afa8838-60bc-83ec-9e7c-e90e412ffcf0`. Its verdict: architecture approved at all five eras, 80 / 86 / 84 / 80 /
  84 of 100 (round 1: 60-74); no bigger footprint, no taller tower, no more structures, keep the seven pieces.
- **Taken** (all inside existing steps, the upgrade ladder is unchanged): the goo tanks' drum is plain material with
  only the surface Neon (`Architecture.b.silo`: one flat Neon shape drowned the hall); the era-5 silo drums are
  brushed metal, not foil; knee braces along the lean-to's beam at eras 1-4 (its braces hid under the roof); a dark
  plate behind the era-4 gear, and no keystone under it (a gold block hid the gear's lower half: found in my own
  close-up, not by ChatGPT).
- **Rejected, with the reason**: silo hoops and masonry bands (already there: three hoops a silo), front buttresses
  at era 3 (the corners carry quoins), ivory plaster at era 2 (it is `244, 238, 224` already), cross-ribs on the
  era-4 roof (that roof is blue slate, as the approved reference has it), grain hatches and a silo plinth (the yard
  props and the owner's hanging sack carry the function).
- **Verified**: the last edit seen in the Edit preview at all five eras and in a StudioTest play test at levels 40
  and 46 (stand-ins, no error); `check.ps1` CHECK OK (827 tests), `types.ps1 src/server` TYPES OK.
- **Not verified**: the hall's inside from the player's camera (ChatGPT's last point), a phone-frame look, low-end
  phone cost, the uploaded meshes in a play test, prop collisions, `check_village_trees.luau`.
- The 8 reference pictures for the owner's Meshy pieces are drawn (`art/models/granary/refs/`) and were sent to him.
- **Next**: the owner uploads the seven FBX (below) and builds his eight pieces in Meshy; then the other five
  districts and the village layout, each landmark by the same road (reference, parts, Blender pieces, one review).

## 2026-11-16 — the Granary's seven Blender pieces: built, fitted, seen in a preview, not uploaded

- Built by `tools/blender/granary_pieces.py` (cone roof, glass dome, royal dome, column base and capital, balustrade,
  pipe elbow, gear): 14 mesh parts, each a `Config.LibraryKit` prop with `mesh = 0`. `Granary.luau` asks for them by
  name and keeps the part stand-in when one is missing, so the upgrade ladder is unchanged (one small part a level,
  the grandest at level 50). `Architecture.b.mesh` places a kit piece; `LibraryKit` skips a prop of id 0.
- **Verified**: seen on the building at levels 20/30/40/50 in the test place's Edit datamodel through EditableMesh
  previews (`tools/map/landmark_preview.luau`; shots `docs/areas/village-v2/review/granary-pieces-*.jpg`); the stand-in
  build ran in a play test at levels 10-50 without error; `check.ps1` CHECK OK (827 tests), `types.ps1 src/server`
  TYPES OK. Also fixed there: the two roof pipes of era 4 ran through the big dormer, now side by side beside it.
- **Not verified**: the real uploaded meshes in a play test (orientation of the gear and the elbow after an upload),
  a phone-frame look, the interior, prop collisions, `check_village_trees.luau`.
- **Waits for the owner**: the mesh upload (open a place saved to Roblox in Studio, e.g. "Slime", or one
  File > Import 3D of `art/models/granary/blender/*.fbx`). ChatGPT is signed in again: the request for his 8 Meshy
  reference pictures was sent (`docs/areas/village-v2/hard-pieces.md`).
- **Next**: the reference pictures into `art/models/granary/refs/`; his Meshy models; the upload; then the ONE final
  ChatGPT review of the Granary and the last edit; after that the other five districts and the village layout.

## 2026-11-16 — the Granary, second pass: textures, hollow hall, glasshouse era, the game's own slime as statue

After the owner's notes on the pilot (build 90% like the reference, real textures, a hollow hall, era 4 a steel-frame
glasshouse, a ChatGPT cross-check loop, "why rebuild the slime when we have the file", "the side roofs face the wrong
way"). Seen in a StudioTest play test at levels 10/20/30/40/50 (`docs/areas/upgrades/review/granary-r4-*.jpg`);
`check.ps1` CHECK OK (827 tests), `types.ps1 src/server` TYPES OK.
- `Granary.luau`: textured walls and roofs, a hall that is hollow inside, a big arched door, a stout clock tower on
  tie beams (the doorway is clear), the era-4 glass vault and roof pipes, a flat portico at era 5, a catslide lean-to
  at era 1. Statues are the game's own slime (`ClientKit.SlimeBody` with the owner's face sprites), gold or neon.
- Fixed from the owner's pictures: the lean-to roof sloped up away from the wall at every era (wrong sign); now high
  at the wall, low at the posts. The top timber rail and the front tie beam no longer stand out of the roof slope.
- ChatGPT round 1 (scores 60-74 of 100 per era): taken = bigger arched door, stout tower, dominant roof, more roof
  volumes; rejected = a barrel-vault main hall at era 4 (the sheet shows a pitched roof) and swapping the approved
  crane, container and shed props.
- **The owner's new rule** (memory `hard-shapes-blender-or-meshy`): hard shapes are not forced out of parts. The
  list is `docs/areas/village-v2/hard-pieces.md`: 8 sculpted pieces for his Meshy (crowned slime statue, crest,
  thatch roof and caps, lantern, hanging sack, ivy), 7 regular ones for Claude's Blender (cone roofs, domes, column,
  balustrade, pipes, gear).
- **Not done**: the ChatGPT reference pictures for his 8 pieces (the browser pane's ChatGPT is signed out since the
  crash: he signs in, then the request saved in `hard-pieces.md` is sent); the 7 Blender pieces; ChatGPT round 2
  (waits for those pieces); a phone-frame look; the interior was not shot again after the tie-beam change; prop
  collisions and `check_village_trees.luau` not re-run; the other five districts and the village layout.

## 2026-11-16 — village v2 pilot: the pantry is the Granary, built and seen at all five eras

The owner approved the granary reference (`docs/areas/village-v2/granary-ref-era*.jpg`, eras 2 and 4 concepts beside
them). Built from parts in the stud look, seen by day in a StudioTest play test at levels 10/20/30/40/50
(`docs/areas/upgrades/review/granary-v2-l*.jpg`); `check.ps1` CHECK OK (827 tests), `types.ps1` TYPES OK.
- `src/server/Architecture.luau`: the builder every landmark will use (walls, slab gable roofs, towers, silos,
  windows, clocks, banners, awnings). `src/server/Granary.luau`: the hall per era (thatched cottage, painted
  half-timber, stone and turrets, brick and steel with glass roof and goo tanks, marble and gold), a clock tower,
  lean-to and silos; `Granary.features(level)` adds one feature at each of levels 6-10 of an era, kept afterwards
  (25 features), so with the four store props of levels 2-5 every one of the 50 levels shows a change.
  182 parts at level 1, 655 at level 50; 26 to 47 studs tall (the old pantry: a 12 x 9 box).
- `PantryStages.luau` lost its old house (about 700 lines) and calls the Granary; props spread with the hall's width.
- **Not done**: no phone-frame look, no ChatGPT review round, the hall's wing from the reference (a second volume),
  thatch layering; the other five districts and the village layout; `check_village_trees.luau` not re-run against the
  bigger footprint.
- **The owner's open question** (2026-11-16): split buildings into parts made on Meshy/Tripo, and 100 small levels
  instead of 50. My advice given to him: structure stays parts (changes every level, recolours per era, stud look,
  cheap); Meshy/Tripo for hero ornaments (statues, bell, gear, weathervane, fountain pieces); 100 levels is his call
  on pace: it needs about 50 more visible steps a building, new costs and a save migration.

## 2026-11-16 — village rework ("village v2"): audit and concept pictures, nothing built yet

The owner is not happy with the village's buildings through its levels: he wants them taller, more detailed, better
finished and structured, and the whole village better laid out per level; the present buildings are "only a first
suggestion", a new system is allowed.
- **Audit** (StudioTest play, by day, levels 1/15/25/35/50): `docs/areas/upgrades/review/village-audit-*.jpg`. About
  80% of the 228-stud plot is lawn at every level; the six areas are small far-apart pads; levels add fences and lamps,
  no mass; no skyline. Pantry = a 12 x 9 box that stacks floors, kitchen = a thin canopy, breeding = a small frame
  hut, training = no building, garden and pond low; rustic leftovers at the marble era.
- **Assets**: the owner's Meshy library is `C:\Ai kiem tien\products\lowpoly-library` (3664 CC0 models: weapons and
  monsters, 4 buildings); look at it only through `tools\lowpoly_sheets.ps1` (contact sheets). Usable here: cute slimes
  as statues, weapons for the training armoury, a tower, a sawmill, a workbench. Buildings come from
  `art/library` (Quaternius Medieval Village MegaKit, Ultimate Fantasy RTS; Kenney fantasy-town, castle) and from
  ChatGPT concept -> Meshy for what no kit has.
- **Concept** (ChatGPT chat `/c/6afa8838-60bc-83ec-9e7c-e90e412ffcf0`): `docs/areas/village-v2/concept-era1-hamlet.jpg`,
  `concept-era3-town.jpg`, `concept-era5-capital.jpg`: one layout growing; each area a district with one landmark
  (granary with clock tower at the back centre, boathouse and lighthouse, conservatory and windmill, restaurant with a
  big chimney, hatchery with an egg dome, dojo hall with banner towers), slime houses and a market quarter (front
  right) filling the lawn, paved streets, a monument fountain.
- **Next**: the owner's word on the concept; then eras 2 and 4 pictures, a turnaround per landmark, and the pantry
  district as the pilot through all five eras (keep every work spot; an area may grow, never shrink).

## 2026-11-16 — the owner's two play-test notes: lamps far, chests, crowds, dungeon skies

Two lists of notes from the owner's own play. All in code, most seen in a Studio play test (StudioTest).
- **Night lamps** stay on every device however far (`tools/build_publish.luau` makes the ~90 lamp models Persistent;
  `Config.World.Lights.Bulb`); seen lit across the fields at night.
- **Index reward by rarity**, **forge hammer** turned a quarter about its handle (`ConfigUi`), **cooking info** shows the
  buff's strength, **Deep-Sea Leviathan's lure light** on the lure itself (`ConfigWear`; the library's extra lure layer
  removed, VfxLib cbf1a30), **coins past the cap** from rewards and Robux (`Zombies.payReward`).
- **Team tab**: each slime's row opens its equipment panel (seen).
- **Map**: no lines between the level bands; the player's teams that are out show as their picture and number (seen).
- **Treasure chests** (`Config.World.Chests`, `shared/Treasure`, `server/Treasure`): 12 in the open world, apart and
  off the roads, each with a gold light pillar seen from far (Beam, 16 segments so its foot fades); Open pays
  `Coins` x the level step of where it lies, past the cap, then a new one lies elsewhere 180 s later (seen: pillar from
  370 studs, toast "Treasure! +1,800", coins fly, chest gone).
- **A slime falls**: a toast "Revive <name> in m:ss or lose it forever!" (seen; the longer first line was cut).
- **Sold or deleted slime's gear** already went back to the bag (`FarmState.removeSlime`, test in `gear`).
- **Zone crowds** (`Config.World.Crowds`, `client/ZoneCrowds`): at every mini-boss and boss zone its guard stands with
  three of its map's monsters, client only, near the camera (seen at m1: 4 bodies).
- **Zone guards are the whole server's** (the owner's next notes: "hidden, how would the others fight it?", then "not
  first-come: split the reward by damage"): everyone sees a guard while it is up; squads fighting it at once share one
  health, and when it falls they share its drops by the damage each dealt (`ZoneFights.split`) and all win the zone;
  a run that had not reached the guard ends "Too late!"; then it is down for everyone for its rest
  (`server/ZoneGuards.fall`, anchor `FellAt` / `TakenBy`, `ZoneFights.backIn`; docs/WORLD.md §7). The crowd hides
  only for the one fighting it. Seen at m1: crowd there before, away during the fight, gone after the win with
  "Resting 4:40", back once the rest was over (FellAt moved back by hand); alone, the log reads "the guard of m1 fell,
  shared by damage: Mue_you 104" and the whole reward is the one player's. Not verified: two players on one guard (a
  Studio solo test has one player; the split itself is tested in `zone_fights`).
- **A revived slime leaves its team** (the owner: "it is out of the team and back in the village; the team goes on
  without it"): `Zombies.revive` takes it out of every line-up and formation (test in `zombies`); a march or a run
  already went on with the survivors. Not played in Studio (no quick way to kill a slime there).
- **Bosses and mini-bosses 1.5x** (`Config.Dungeon.LookScale.Big` 1.15 -> 1.725; measured 17.6 studs tall).
- **Training half as fast** (`Config.Work.CycleSeconds.training` 90 -> 180).
- **Dungeon skies**: the arenas moved to x 20000 (`ArenaOrigin`), and each map wears its own sky box
  (`Config.Dungeon.Skies`, drawn by `tools/world/dungeon_sky.py`, `client/DungeonLight`); the place's sky returns
  after the run (seen: Meadow's day with clouds, Grove's violet dusk with stars, Lava's red, Ice's overcast; nothing
  of the island shows).

**Proved:** CHECK OK (827 passed, `treasure` 2 passed, `zone_fights` with the shared rest and the split), TYPES OK. **Not verified:** the index reward, the hammer
swing, the cooking info and the Deep-Sea lure in Studio; a boss in a real run at the new size (a level-80 squad killed
it first); a phone frame for the new toasts.

## 2026-11-16 — pre-launch audit: CONDITIONAL GO

The owner asked for a full pre-launch audit, cleanup and optimization. Reports: `docs/audit/PRELAUNCH_AUDIT.md` (what was
checked and found), `docs/audit/OPTIMIZATION_RESULTS.md` (what changed, what was measured), `docs/audit/RELEASE_READINESS.md`
(gates, conditions, rollback). Work on branch `chore/prelaunch-audit`, merged into main with a merge commit.
- **Fixed**: a Robux grant that threw halfway kept half the good and no receipt, so Roblox's retry would pay that half
  again; `Products.redeem` now grants on a copy (test in `purchases`). The release build leaves `DebugPresets` out
  (only the Studio menu reads it) and refuses `Robux.TestGrant` and `Village.DevFreeUpgrades`. `ArenaReplay.playing`
  (unused) removed. Nothing in gameplay, balance or the save shape changed.
- **Found sound**: saves (no load failure becomes a new farm, migrations 1-17 tested), receipts, every remote validated
  and rate-limited, all test switches off, no secrets, no dead module, every per-player table cleared on leave.
- **Measured** in MapWork (PC, Studio): server 60 Hz in a warm Dungeon run, no memory growth over three runs (server and
  client); the village tick 0.155 ms a player a second on the Late farm (`tools/perf/server_bench.luau`).
**Proved:** CHECK OK (824 passed), TYPES OK, PUBLISH PLACE OK. **Not verified:** a phone, a live server, two players,
the cold first Dungeon run's hitches (42-482 ms server frames in Studio, source not isolated).
**Needs the owner:** a one-hour phone play on a private test place; the two textures that do not load
(`136198076207142` Heart guardians, `102905861327564` lava_tortoise); Robux products (22 at id 0) and the group id; shut
down all servers at publish.

## 2026-11-15 — the economy re-solved: the owner's road (20 levels in an hour, 30 in 2-4 h more, then ever slower)

The owner asked for the whole economy reviewed: coins from monsters, the areas' upgrade prices and the Smithy's prices,
so that the first 20 village levels take about an hour, the next ten 2-4 hours and every later level longer. Full
tables: `docs/ECONOMY.md`, "The owner's road (2026-11-15)".
- **Upgrade prices** (`Config.Village.UpgradePrices`): 70 at level 1 (was 150), 260 at 10 (550), 2,700 at 20 (2,100),
  28,000 at 30 (14,000), 250,000 at 40 (41,000), 700,000 at 49 (99,000). The old table was dear early and far too cheap
  late (a village that trains walked 30 to 50 in seven hours).
- **Dungeon coins** (`Config.Dungeon` drop lines, `Dungeon.rollDrops`): a monster's coin line is what it pays at level 0,
  the same by role in all four dungeons, and a run raises it by its monsters' level as a pack does. A won run pays
  3,200 coins at level 1 and 29,500 at 200 (was about 110 at every level), level with one team's five minutes on packs.
- **The world's packs**: stats 0.85 -> 0.55 of an even slime (already in e4b509b): the starters now win at home.
- **Kept after checking**: the Smithy's coins (a weapon is a quarter to a third of an upgrade where its tier opens),
  what a pack and a zone guard pay, sale values, spices. Rewards follow the prices by themselves.

**Proved:** CHECK OK (823 passed), TYPES OK on `Config` and `Dungeon`. `road_sim`: a village that trains a little reaches
20 at 0.91 h, 30 at 3.64 h, 40 at 11.7 h, 50 at 37.9 h (old prices: 1.23, 3.04, 5.88, 10.2 h); never trains: 0.99, 6.4,
47, 206 h. `early_game_sim` (real rules, one team only, nothing trained): village 10 at 10 min, 20 at 74-84 min by seed.
`loot_sim`: LOOT GATES OK. New guards: `tests/spec/village.luau` (the road's stretches), `tests/spec/loot.luau` (a run's
coins).

**Played in Studio** (MapWork, the in-memory save, 2026-11-15; requests sent by script, numbers read from the server and
the Output): a new farm has 0 coins, a vault of 2,000 and 70 on all six pads; real `UpgradeArea` requests charged 70, 80,
92, 100, 120, 140 (levels 1-6) and, from the debug "mid" village, 1,000, 1,300, 1,700, 2,100, 2,700 (levels 16-20); a
2,700 upgrade with 2,600 coins was refused `NO_COINS`; the vault grew to 21,000 with the pantry at 21. A won Meadow run
at level 1 (4 slimes of level 30) paid 3,341 coins (`road_sim` average 3,214): 61-175 a drop from the waves, 280 from
the mini-boss, 477 from the boss, and the wallet rose by exactly that (2,600 -> 5,941). No script error.
**Not verified:** the pacing itself: nobody played an hour, so the road still rests on assumptions (40 fights an hour a
team, a second team in use from level 10-15, a quarter of the training reaching the teams); a deeper Dungeon level and
the other three maps in play (only the tests and the sim); the prices as the pads and cards draw them, and a phone.

## 2026-11-15 — the big rebalance: four dungeons, loot by stage, tempering, spices, button feel, coin fly, forge scene

The owner asked for buttons that answer hover and press, backdrops behind slime portraits, a 2-3 s forge scene grander
by tier, coins flying out of a sale, rare spices and new dishes, and crafting, loot and monsters redone for every stage of
a player: four dungeons, each with its own material group, every recipe needing two groups, monsters in bands of ten
levels, simulations so a team of a level clears that level, five gear tiers with Legendary from 100. Planned with two
rounds of review by ChatGPT (plan file `n-ng-c-p-to-n-b-piped-shore.md`); docs: `SMITHY.md` (rewritten), `GAMEPLAY.md`
§5/§12/§14, `DUNGEON_MAPS.md` §6, `ECONOMY.md`, `WEAPONS.md` §4, `UI.md`.
- **Dungeon** (eda79ea): the gate has four tabs (Meadow, Grove, Lava, Ice); one shared depth (open up to the next
  checkpoint of five above the best cleared anywhere), a best per map; the end card offers Next Level and Checkpoint.
  Monsters: levels 1-10 hold Lv 4-10, every later band its own; 85% within one level, the rest in the band; mini-boss
  +1, boss +3. Save schema 16 (`dungeon = { best, maps }`, old best migrated).
- **Loot and the Smithy** (8a00973, 19b3452): Mushroom Silk and Frost Crystal join Hardwood and Iron Ore, one per dungeon,
  with a trophy each; Core Fragment, Monster Core and Boss Essence by depth; no luck multiplier; a 35% clear bonus;
  packs pay their region's basic. Every family takes a fixed pair of basics. Tempering: a plain Uncommon+ piece plus
  trophies becomes its "+" twin (+1 main stat, still below the next tier), one atomic server step. The Smithy screen
  shows where each material drops and a Temper row.
- **Cooking** (ea7badb, 9057ccd, 19967e1): Wild Honey, Moon Truffle, Golden Saffron at the Market's new Grocer tab (schema
  17, `farm.spices`); four Legendary dishes and two Lasting stews; spice dishes cook 4 and never sell; auto-feed keeps a
  running buff. Models for the nine new food items in ClientKit.
- **Screens** (375a8d6, 584e929, 42f079f, 1f9cf2d): every button grows on hover, shrinks and darkens on press, clicks;
  portraits stand on painted backdrops; a sale's coins fly to the HUD chip, which counts up and jingles.
- **Forge scene** (44059fd, `client/ForgeScene`, `Config.Ui.Forge`): at the Market anvil the hammer strikes 2-3 times, the
  face heats, the piece rises out of it with its tier's aura and its name card, screens and the character hidden; a tap
  skips a tier already seen. Its effects come from the VFX library (`hit.forge_strike`, `burst.forge_reveal`,
  `burst.forge_quench`, a variant per tier; imported with the runtime at 4c63757); their pictures are fetched at start.

**Proved:** CHECK OK (821 passed), TYPES OK. `dungeon_sim`: a team of the level clears 82-98 runs in 100, five levels
above 98-100, a run 4-5 min; `zone_sim`: the zone's team wins 77-90 in 100; `loot_sim` (new): a sword, shield, bow and
staff take a median of 4 runs at Iron (level 10), 4 at Epic (35), 5 at Mythic (70), 7 at Legendary (110), all within the
plan's gates. **Seen** in StudioTest Play: temper through the real button; coin fly and count-up; Grocer purchase;
backdrops in the lists; the forge scene for Iron, Epic and Legendary (Sunfire Blade's gold aura and card); the gate's
four tabs with each map's drops; a full Ice run at level 5 (monsters Lv 6-8 labelled, 22 Frost Crystal and 2 Frost Fang
paid), then Checkpoint jumped to level 10 in the same map (monsters Lv 10); won runs in Lava at 5 (boss Calderos Lv
10, 16 Iron Ore, 1 Ember Core), Meadow at 10 (boss Bramblehorn Lv 13, 23 Hardwood) and Grove at 15 (monsters Lv 11-19,
mini-boss Lv 16, boss Hollowheart Lv 18, 23 Mushroom Silk). With the library effects: the strike's sparks and stars on
the anvil, the Legendary reveal's gold pillar and swirls, and a temper's steam billowing round "Sunfire Blade +" (the
first temper showed no steam: its smoke picture was not loaded yet, hence `VfxLib.preload` of the three at start, library
4c63757; measured in Play: all 17 of their pictures read Success 8 s after start, where a preload of plain urls had left
16 Loading).
**Not verified:** the Common, Uncommon, Epic and Mythic reveals in play (seen only in the library's previews); sounds by
ear; the phone frame and hover; the new food icons inside StudioTest (its ClientKit is older); cooking a Legendary
batch; the skip tap. **Needs the owner:** the save shape changed twice (schemas 16 and 17): a publish must shut down every old
server.

## 2026-11-15 — Crownfall ends at its foot in foam and mist; the Hidden Grotto behind it

The owner: the falling water need not run on over the pool; make the foam at its foot more real (cloud and smoke
effects are fine); a secret passage behind the waterfall and a cave behind it. **The fall** (`tools/world/build_heart.luau`
section 8) now stops where it lands. **The foam**: a new `aura.waterfall_foam` (the game's VfxLib copy, to go into the
library): soft engine smoke billowing up, a low cloud rolling out over the pool, white splash and fine droplets, worn
by an unseen `FallFoot` anchor through `Config.World.Lights.Worn` (`client/WorldLights` attaches any part named
there). **The Hidden Grotto** (section 9, references `docs/references/heart/grotto_ref_*.webp`, rounds in
`docs/references/heart/rounds.md`): a mossy rock ledge with stepping stones from the pool's east shore along the
gorge wall, behind the curtain into a tunnel (a crystal's glow peeks past the water's edge), then a round chamber
carved in the hill: rock walls, a sand floor, a turquoise pool lit from under the water, a shaft of daylight, blue and
purple crystals, glow mushrooms, mossy boulders, a mossy log, two wall lanterns. MapWork saved.
**Proved:** CHECK OK (799 passed), TYPES OK (`WorldLights`, `waterfall_foam`); in MapWork Play the character walked
from the shore along the ledge, through the curtain and the tunnel and round the pool without sticking. **Seen** in
Play at high graphics quality: the foam by day and at night; the chamber at the player's camera; the ledge and the
crystal's glint from the shore. **Not verified:** a phone; the mist at low graphics quality (Studio's automatic
quality thins rate-based smoke heavily); the cave at night.

## 2026-11-15 — day and night, real fire on torches, lamps that glow, Crownfall falls down

The owner: the waterfall's streaks climbed, flames should be real fire, glowing lamps should glow, and a day/night
cycle. **Crownfall** (`tools/world/build_heart.luau`, and live in MapWork): a beam's texture runs from Attachment0 to
Attachment1, so each sheet now starts at its upstream end; all 15 beams read "falls" in play. **Day and night**
(`client/DayNight`, `shared/DayClock`, `Config.World.DayNight`): one clock for everyone from server time, 06-18 in 10
min, 18-06 in 4 min; the place's light eases to a moonlit night (brightness, ambients, air colour) and back; held
while a Dungeon map with its own light is on (`client/DungeonLight` no longer puts the clock and ambients back
itself). **Fire** (`client/WorldLights`, `Config.World.Lights`): all 60 `TorchSconce` torches burn with
`aura.cghow_toon_campfire` (imported from the library) on their bowls, day and night. **Lamps**: VillageLamp,
CrystalLantern and WoodLantern light up at night: their own lights on, the head wears a new `aura.lamp_glow` (in the
game's VfxLib copy, to go into the library) with a light of ours where the lamp has none; by day both go.
**Proved:** CHECK OK (799 passed, `tests/spec/day_clock.luau`), TYPES OK (`src/client`, `DayClock`); MapWork play with a
1-minute day and night: 60 fire anchors, 82 lamp glows at night and 0 by day, no WorldLights/DayNight error. **Seen:**
torches in Sporelight Glade burning at night; the fishing pond lamp and the lamps along the village path glowing warm;
the village by day unchanged. **Not verified:** a real phone (60 fires and 80 glows are cut to the nearest by VfxLib's
LOD, not measured on a weak phone), the blend back from a Dungeon map, crystal lanterns on the Heart's causeways at
night (not looked at). A client error `CreatureRig is not a valid member of SlimeFaceStage` showed in the log: MapWork's
slime-face test stage (`tools/slime/*`, not shipped) lacks a copy of `CreatureRig`; not this change.

## 2026-11-15 — VfxLib d5bfc24: Bulwark's spirit knight is the owner's 3D knight as a hologram

The game's VfxLib copy taken up to the library's main (`import.ps1 --update`, same 130 effects): the runtime learnt
one-shot 3D `bodies`, and `skill.spirit_guardian` (Bulwark's knight) is now the owner's own 3D knight drawn as a
see-through ghost. The weapon impacts by tier and the class skill pieces were already in the game since 60b30ec.
**Proved:** CHECK OK (797 passed), TYPES OK (`src/shared/VfxLib`); MapWork play: the knight played on meadow grass
and on snow with no VfxLib error in either log. **Seen:** on grass it reads as a pale gold ghost with its shield;
on snow, pale gold on white, it is hard to pick out, and from a far camera it melts into the glow. Not tried in a
real fight or on a phone.

## 2026-11-14 — the Heart redesigned (the central area)

**What it is** (the owner: "the central area is designed too poorly, redesign it"; then two notes while it was built:
no giant crystal on the shrine's roof, and the spouts' water must come from inside the statues' mouths).
- The whole Heart is built by `tools/world/build_heart.luau` (re-runnable; `build_sites.luau` now keeps `Sites.Heart`):
  the Crown Shrine at the north of the island with two big guardians, a paved arena (stud slabs, a gold rim, the
  crowned-slime crest as one picture, `rbxassetid://139392512230048`) ringed by 10 rune stones, flower beds and trees,
  kerbs with 24 crystal lanterns and 6 guardians along the three causeways, crystal islets and lily pads in the lake,
  4 slime-head spouts whose water wells up in the throat and falls from the lip, 6 ruined colonnades and two rows of
  trees on the far shore, Crownfall with moving streaks.
- Six new models (ChatGPT asset sheet -> Meshy Smart Topology, 90 credits, 673 -> 583): `art/models/world/heart/*.glb`,
  ledger in `docs/turnaround.md`, loader `tools/world/take_heart.luau`. The crest: `art/world/heart_medallion.png`
  (`tools/chatgpt/prepare_floor.py`). No game code changed.
- References, cameras, the four rounds' scores and the count: `docs/references/heart/rounds.md` (shots beside it).
- Lessons: `.claude/skills/studio-build/LESSONS.md` ("The Heart, redesigned"), `.claude/skills/playtest/SKILL.md`
  ("Driving a test without the mouse"), and the owner-level skills `chatgpt-art` and `meshy-multiview`. New tool:
  `tools/world/glb_section.py` (a model's side profile in text).

**Proved:** the builder's last run: "heart: 512 kit pieces, 961 parts, 25 lights, 31 beams; floor 132.0 lake 128.0;
missing:" (nothing missing); MapWork saved with it. In a MapWork play test (the repo's code synced in) the world came
up with no new error ("zones of the big world ready: 14 fights, 3 gates sealed, the rim walled in 60 pieces, 22
waystones"), the Heart's fight anchor stood at 136 (terrain 132 + lift) over a floor top of 132.1, and the causeway, the
arena and a spout's running water were seen at the game's camera (`docs/references/heart/shots/play_*.jpg`).
`build_sites.luau` re-run after it learnt to keep the Heart: "sites: 433 kit pieces, 4274 instances; missing:" and the
Heart still held its 31 beams and 4 spouts.
The Heart's own fight was run on the new floor (MapWork play test, the zone's lock lifted in the work place only and
put back by a sync, the debug menu's "late" farm): waves 1 to 3 of 4 were seen, the squad's slimes stood with their
bodies' bottoms at 132.0 and a monster (Calderos) at 131.9 over a floor top of 132.1
(`docs/references/heart/shots/play_fight_*.jpg`).

**Not verified:** the fight's last wave and its win were not waited for; skill marks drawn flat on the ground were not
looked at one by one over the floor; nothing was seen in a phone view; FPS on a phone not measured (about 91,000 new
triangles across the crater). StudioTest.rbxl has not been rebuilt from the new MapWork
(`lune run tools/build_publish.luau studio`, with StudioTest closed).

**Needs the owner:** nothing. The models live in MapWork (saved) and as GLB files in the repo.

## 2026-11-14 — exploration teams, one job a team, richer slime lists

**What it is** (the owner's request of 2026-11-14).
- A team can be set to **explore** one of the map's 8 level bands (`WorldPacks.bandName`, "Lv 1-20" ...): it then roams
  from pack to pack of that band by itself and comes home only when it is called back or every member has fallen. Saved as
  `farm.teams[n].explore` (optional, schema unchanged); request `SetTeamExplore { team, band }` (band 0 = call back, from
  anywhere; starting needs the player at the home team banner, the team home and not empty). Server: `ZombieFights`
  (`roamOn`, `recall`, the `Explore` attribute on `Teams/<n>`), rules in `shared/VillageRequests`.
- An exploring team's fights cost no energy or fullness and its wounds heal on the walk between packs. It walks at the
  slimes' own pace: `Config.Zombies.ExplorePace` (3 times as fast) was taken out on 2026-11-15, the owner wants slimes at
  their original speed everywhere (only players walk twice as fast). Its coins and losses are
  added up over the whole outing for the "home" notice.
- One job a team: the Dungeon refuses a team set to explore ("TEAM_OUT"); the Arena refuses an attack while one of its
  fighters is in an exploring team ("EXPLORING"; the Arena keeps its own line-up, so the rule is by slime).
- A line-up is changed only at the home team banner and only while the team is home ("TOO_FAR", "TEAM_OUT"); a buff dish
  can be fed to a slime that is out (`FeedDish`).
- Screens (`client/UiTeams`, `UiSlimeList`, `UiKit.dropdown`, numbers in `Config.Ui.Team`):
  - the home team sheet (the banner) has **Explore** in the place of Repeat: a dropdown of the 8 bands; while the team
    explores the button is "Call back", the line under the slots reads "Exploring Lv 1-20" and the slime list is hidden.
    Repeat stays on the pack's attack sheet, where an exploring team's card reads "Exploring <band>" and cannot be sent;
  - a team chip of the HUD opens the **members sheet**: only that team's own slimes (portrait, name, level, four stats,
    health, gear, a dish button), its job (Home / Marching / Fighting / Exploring <band> / Coming home) and "Call back";
    no other slimes and no way to change the line-up. The dish button opens `UiFood.open(own, slimeId)`: only the dishes,
    and the dish sheet has that slime chosen (Feed / When hungry);
  - every slime list (all go through `UiSlimeList`) shows on each tile the four fight stats and the worn gear, and its
    sort buttons are one "Sort: <name>" button at the right with a dropdown (picking the current one flips the order).
- Pictures still missing (stand-ins in use): an exploring / compass icon (the `map` icon stands in on the chip and the
  sheet; the Explore button is text only).
- The owner's number of the same day: players walk at `Config.World.WalkSpeed` 32.
- The minimap covering other HUD parts on a flattened window: the owner said no fix is needed (full screen is fine).

**Proved in a StudioTest play** (mid preset, band 1): the team went pack to pack without coming home (legs 19-32 s, 57-95 s
before `ExplorePace`, which is the pace again since 2026-11-15); called back while walking it was home in 6 s (with `ExplorePace`), called back in a fight it finished the fight and came
home; a team sent at band 8 died and its exploring ended; the Dungeon answered "TEAM_OUT", the Arena "EXPLORING", and
starting away from the banner "TOO_FAR". Seen on screen in the same play (a 1920 x 928 window): the home sheet with the new
tiles, the band dropdown, "Exploring Lv 1-20" with Call back, the members sheet with all four members and their dish
buttons, the Sort dropdown. `check.ps1`: 797 passed, CHECK OK; `types.ps1`: TYPES OK.

**Not verified:** the heal on the walk and the summed "home" notice were not looked at in play (the test vault was full, so
every kill paid 0); the dish list for one slime was seen only empty ("No dishes yet": the test save has no cooked dish);
the Book's, the Arena's and the Dungeon's slime lists were not opened; nothing was seen in Studio's phone device view.

## 2026-11-14 — M5b: packs Lv 4-150, the Heart's rim closed, waystones, the map (done)

**What it is** (the owner's request of 2026-11-14; every decision in `docs/WORLD.md` §7 "M5b").
- The Heart can only be entered through its three gates: an unseen wall runs along the crater's crest (`Config.World.RimWall`).
- Monsters stand all over the world in packs of 3-5 Dungeon monsters of their region, each pack at a fixed level by its
  distance from the nearest village: Lv 4 beside a village to Lv 150 at the farthest, read in 8 bands of 20 levels
  (`Config.World.Packs`, `shared/WorldPacks`, server `ZombieFights`). The camps at the gates are gone.
- 22 waystones (`server/Waystone`, `ZoneGuards`): one beside every zone's pad, one inside every village's gate. A zone's
  waystone opens for a player who has beaten that zone's guard; travel is `Remotes.Travel { action = "Zone" }`.
- The map (`client/UiMap`, `shared/MapView`): a small map at the top left of the HUD and the whole world on a sheet with
  the bands' legend, packs, zones, waystones and a Travel button. Eight icons by ChatGPT (`Config.Ui.Icons.map` ...).
- No save shape change (wins were already saved by M5, schema 15).

**Proved.** `tools\check.ps1`: CHECK OK, 795 passed. `tools\types.ps1`: TYPES OK. StudioTest play test (in-memory
store): 108 packs in bands 1-8 (42 / 15 / 13 / 8 / 8 / 10 / 6 / 6), Lv 4-150; a Lv 5 pack fought, gone, back after
30 s; the rim held a walking, jumping character at 8 points; "waystones: 22 stand in the world"; a zone's and a home's
waystone seen standing right with the rune lit; the sheet opened from the small map and from a waystone's prompt;
a locked zone read "Beat its guard to open"; Travel took the player Home, and to m1's waystone after m1 was won; no
error or warning of the map, packs or waystones in the log. Shots: `docs/references/world/shots/m5b_*.jpg`.
A pack pays: with room in the vault a Lv 4 pack of five paid 120 a swarmer and 180 a spitter, "earned 660".
A play test that logs "paid 0" has a full vault, not a fault: every Debug preset holds more coins than the vault
(early 2000 of 2000, mid 50000 of 7200, late 1000000 of 246000) and fight income stops at the vault. Spend the
coins first (area upgrades cost them) until the wallet is under the vault to see coins paid.

**Not verified.** A phone frame (the small map against the team chips at 360 x 640; the sheet's legend under the map
on a narrow screen). The
last numbers (`OutStuds` 54, set after measuring every zone's spot in the place) were not seen again in play. Two
players at once. MapWork has not been given this code (StudioTest has).

**Owner's numbers** (`Config.World`): `Packs.StatFactor` 0.85 (how strong a pack is against slimes of its level),
`Packs.Curve` 1.6, `Packs.GridStuds` 280 (how many packs), `Packs.CoinBase`, `Packs.MarchMostStuds` 60,
`Waystones.Look.Scale` 0.7; `Config.Ui.Map.MiniStuds` 700 (how much the small map shows).

**Zone guards match their packs (the owner said yes, 2026-11-14).** A zone is now made for a team of the level of the
packs round it and shows that level everywhere (`ZoneFights.level`; sign, HUD, monster tags): m1 6, m2 5, m3 24, m4 63,
b1 55, m5 26, m6 89, b2 63, m7 103, m8 114, m9 148, m10 127, b3 117, heart 150 (`Config.World.Zones` `level`, fitted
by `tools/balance/zone_sim.luau 40 fit`). Proved: CHECK OK (795 passed), TYPES OK; the sim at 80 seeds gives the target
team 61-86 % wins; StudioTest play: the 14 anchors carry those levels, m1 fought and won with the HUD and both tags
reading "Lv 6", no script error. Not verified: a far zone fought in play (only the sim), the zone's prompt card read by
eye.

**Guards' coins match their levels (the owner said yes, 2026-11-14).** `Config.World.Reward` coins are now mini
1000-1600, boss 3000-4500, mega 8000-12000 at level 0, raised by the zone's level as a pack monster's are (x 1 +
level x 0.05; `CoinsPerTier` is gone): m1 1300-2080, m9 8400-13440, b3 20550-30825, the Heart 68000-102000. Fight
income still stops at the vault. Proved: CHECK OK (795 passed), TYPES OK; StudioTest play: m1 won, the log "paid coins
1925", the Victory card shows 1925, the wallet rose by it. Not verified: a boss or the Heart's payout in play.

**Open.** Packs pay coins only. The waystone
is the same lit stone for everyone (the map says which are open). King Goo's own model. Studio said once "No asset
content representation" for `rbxassetid://135413526793030` (the Dungeon's green dandelion texture, not M5b's).

## 2026-11-14 — the team sheet: rows and three tactics (WEAPONS step 6; built and seen in play)

**What it is.** On the Teams sheet every slime of a team has a row pill (Front / Mid / Back, tap to cycle) and the team
one tactic button (Balanced / Focus Fire / Protect, pictures from ChatGPT in the owner's style, `Config.Ui.Icons.tactic*`).
Saved on the team (`formation`, `tactic`; optional fields, schema stays 15). The server places the squad by rows at the
start of a camp / pack fight and a Dungeon run and gives the tactic to `Combat.new`; the rules are in
`docs/WEAPONS.md` §13 "Step 6", the contract in `docs/briefs/team-sheet.md` (rules, server and tests by ChatGPT, branch
`chatgpt/team-sheet`; the screen by Claude). The Arena is untouched.

**Proved.** `tools\check.ps1`: CHECK OK, 791 tests passed, on top of M5b's packs (new: farmstate repair, zombies rows, requests
`SetTeamRow` / `SetTeamTactic`, dungeon `squadSpots`, classes: Balanced parity, Focus leadership, Protect targeting,
row hops). `tools\types.ps1`: TYPES OK for `src/shared`, `src/server`, `UiTeams`, `ZombieTeams`, `DungeonFight`.
`class_sim.luau 20 tactics`: no tactic dominates (table in WEAPONS §13).

**Seen in play** (MapWork at f462001, the emulated phone frame 750 x 381, `Debug late`): the sheet shows the row pill
under each slot and the tactic button with its picture, all inside the frame; a tap on a pill went Mid -> Back, a tap
on the button Balanced -> Focus Fire. `SetTeamRow` / `SetTeamTactic` change `Rows` / `Tactic` on `Teams/<n>` and
refuse a wrong row, tactic or slime. A Dungeon run (level 6) started in three rows: front +5 studs, middle 0, back -5
along the squad's facing. A pack fight (p4x7, team 2 = back, back, front, front) started with the fronts about 11
studs from the centre and the backs about 21, and was won. No error or warning from the sheet or the fights in the
client or server log.

**Not verified.** A tactic visibly changing whom the squad hits in a live fight (level-80 slimes end a fight in
seconds; the rules are proved by tests and `class_sim` only). A real phone. The slots do not show the weapon's
picture (§6 mentions it; not built).

**Also today.** VfxLib 60b30ec: Bulwark's spirit knight redrawn solid for bright ground: seen in play on the meadow
grass at the game camera, gold and navy, clear against the bright ground (Studio warned once "No asset content
representation" for its picture `summon_guardian_bright`, and for `rime_flip`, `acid_fizz_flip` and the dark totem's;
the knight drew all the same).
Ember Lava seen in a run with both Legendary debug teams: Meteor is strong and Catalyst Cloud reads on the dark ground;
Bulwark, Whirlwind, Arrow Rain, Momentum and Last Stand played there but were not framed.

## 2026-11-14 — M5, fights in the big world (done, except King Goo's own model)

**What it is.** Every zone of `WorldPlan.Zones` is a short Dungeon run fought in the open on the zone's pad
(`Config.World` = `shared/ConfigWorld`, rules `shared/ZoneFights`, server `ZoneGuards` + `server/Dungeon`, client
`UiDungeon.watchZones`, `DungeonFight`). The last wave is the zone's guard, which pays the zone's reward; a won zone
rests (mini 300 s, boss 900 s, mega 1800 s); the three boss zones open the gates of the Heart; the Heart needs all
three and is held by the four region bosses until King Goo has a model (M6). Wins are saved as
`farm.world.beaten` (**schema 15**: a publish must shut down all old servers). Zombie camps stay at the village gates.

**Proved.** `lune run tests/run.luau zone_fights`: 8 passed. `tools/balance/zone_sim.luau 60`: every zone 72-85 % for
its target team. Play test in StudioTest (in-memory store): 14 prompts and 3 seals made, far / locked / unknown /
resting entries refused, zones m1 and b1 fought on their pads and won, end card shows Leave only after a win and
Replay + Leave after a defeat (b3 lost), `Zone_m1` set, prompt reads "Resting 4:30", locks hang on the sealed gates,
gate_w's wall and lock went when b1 was won. Detail and every decision: `docs/WORLD.md` §7.

**Not verified.** The zone sheet opened from the prompt by hand (entry was sent by script); a phone view; what other
players see of a zone fight (it is drawn only for its owner); the Heart's own fight (only its lock was tried); MapWork
has not been given this code (StudioTest has). `tools\check.ps1` ends CHECK FAILED on one test that is not M5's:
`debug_presets:194` (the Late preset in `DebugPresets.luau` stands changed to `dungeonBest = 27`, uncommitted, by the
effects session); every other test passes (774). `types.ps1`: 1 finding, also theirs
(`VfxLib/Effects/skill/arrow_ring.luau:60`).

**Next.** King Goo's own model (`docs/WORLD.md` §5 row 10) and M6; the owner plays the zones and names the numbers
(`Config.World.Zones`, one `level` a zone). Publishing is the owner's, and this version changes the save shape.

## 2026-11-14 — the big world: the main map rebuilt ten times larger, and the game now runs in it (M4)

**M4, the switch (done).** `Layout` takes the Market's frame and the eight plot frames from `WorldPlan` (plot n =
village n, gate towards the hub; the Market at the hub, front to the north); nothing else in the game changed, saves
keep their shape. In MapWork (saved): the hand-built village `Map.Plot5` and `Map.Market` stand in the world, the
ground and pond basin lie under all eight plots, the old valley's scenery is parked in `ServerStorage.OldValley` and
its terrain is cleared (`tools/world/switch_over.luau`, `build_sites.luau`, `tools/map/prepare_plots.luau`; the file
before the move is `C:\tmp\MapWork.before-M4.rbxlx`). `tools/build_publish.luau` keeps `workspace.World`, drops
`OldValley`, streams with target 700 / minimum 64. Zombie groups stand out from each village's gate
(`Layout.campFrame`), an interim until M5. Detail and decisions: `docs/WORLD.md` §7.
**Proved:** `tools\check.ps1`: 745 passed, `CHECK OK`; play test in MapWork: plot 1 built in 0.28 s on its pad, Home and
Market travel through the real remote, portal and leaderboard in the Market, 81 zombie groups on land (server probe:
none on water or a slope), shots `docs/references/world/shots/play_village.jpg`, `play_market.jpg`; play test of the
streaming build (`StudioTest.rbxl`): same start, the client holds 3,454 of 18,603 scenery instances, travel without a
pause.
**Not verified:** a phone frame and FPS, a second player in another village, a zombie fight and a dungeon run in the
new world (the code paths did not change, they were not played), far views under streaming (the mountains do not
show from a village: `docs/WORLD.md` §6). `tools\types.ps1` ends with 1 finding, in the effects session's
`VfxLib/Effects/skill/arrow_ring.luau:60` (not this work's file; `WorldPlan.Roads` got its type here).
**Next.** M5: the fights move into the zones (design with `game-designer` first), then own models (M6), the phone
pass (M7).

### How the world was built (before M4)

The owner: keep the player village, rebuild the rest from the ground up, about 10x larger, natural (no chessboard),
made to explore: 8 villages, 1 shopping hub, 10 mini-boss zones, 3 boss zones, 1 mega-boss zone; kit assets first.
Everything about it is in **`docs/WORLD.md`** (audit, layout, zones, missing assets with ChatGPT and Meshy prompts,
plan, validation).

**Done.** `src/shared/WorldPlan.luau` (places, roads, river, the Heart; `tests/spec/world_plan.luau`, 9 tests) and
three re-runnable builders in `tools/world/` (terrain heightfield, scatter, sites). Built and saved in
`assets/raw/MapWork.rbxlx` as `workspace.World` + terrain, 6,000 studs north of the old valley, which is untouched:
Home Vale (Market at the hub, 8 village pads with gates, lane, 4 bridges, quay and lighthouse), Wayfarers' Cross
under a great oak, Mushroom Grove, Ember Terraces with the volcano, Frost Reach with peaks, and the Heart (rock mesa,
crater lake, island, three causeways and gates, the Crown, Crownfall feeding the river to the sea); 13 arena rings.

**Seen** (edit-mode shots, `docs/references/world/shots/`): the Cross view matches reference 2, the Heart from above
matches reference 1, hub, a bridge, Gloomroot Throne, Molten Throne, Glacier Throne, the quay. Counts: scenery 10,994
MeshParts from 88 meshes, sites 2,141 parts.
**Not verified:** a phone frame, triangles in view, FPS.

**Gates through Meshy (done: the three gates stand in the world).** Meshy's
Image to 3D has a **Smart Topology** tab (Meshy T2.5: ONE picture, a poly count typed in, Texture on with Meshy N1
2K = 15 credits, about 40 s, no Remesh needed; no multi-view there). Sources cut from `world_ref_3`:
`art/turnaround/<root|ember|frost>_gate/source.png`. Generated and textured in the owner's Meshy workspace (top of
the list), credits 718 -> 673; the textured GLB of each is in `art/models/world/gates/` (one mesh, one 2K texture,
about 1 unit wide, the passage along Z): **Root Gate** 3,930 triangles, **Ember Gate** 3,110, **Frost Gate** 3,167.
Uploaded as Models on the owner's account (Root 110858843893866, Ember 131059782610116, Frost 83305165757925)
through `open_cloud_invoke` on the Studio that has a place saved to Roblox ("Showroom skills"): a Studio on a local
file (MapWork) gets no asset token ("Scope 'asset:read' has not been granted") even after the owner grants it.
`tools/world/take_gates.luau` loads them into `ServerStorage.WorldKit`; section 4 of `tools/world/build_sites.luau`
stands them in place of the RuinArch, 42 studs tall, lantern side down the causeway. The mesh does not collide (its
automatic hulls left a passage one character wide, measured by Blockcast); two unseen `GateLeg` blocks stand in the
legs and leave the middle 14 studs free (Blockcast: a character box passes at the middle, is stopped from 5 studs
off-centre). Seen in edit-mode shots from the causeway side: `docs/references/world/shots/root_gate.jpg`,
`ember_gate.jpg`, `frost_gate.jpg`. A shot from INSIDE the Heart then showed the Root and Frost Gates stood back to
front (lanterns, mushrooms and flowers looking into the Heart; only the Ember Gate was right): their files face the
other way, so `build_sites.luau` turns those two; the three shots above are the corrected ones, all with the lantern
side to the causeway. **MapWork is saved with the gates** (2026-11-14 12:12, `ServerStorage.WorldKit` and the rebuilt
Sites); to rebuild from nothing: `tools/world/take_gates.luau`, then `tools/world/build_sites.luau` (PLAN=WorldPlan).
**Not verified:** a walk through each gate in a play test (the game still sends a character placed in the new world
back, until M4), the game's own camera, a phone.

## 2026-11-14 — fight effects audit; wave 1: the slimes' side raised to the monsters' level

The owner: audit weapons, monsters, monster skills, slime skills and battle effects, and raise the visuals as far as
possible with the VFX library's showroom (whole, in part or combined), Genshin Impact as the bar.

**Audit.** The monsters (28, their specials, the bosses' Burst and the regulars' Pop) already play the library end to
end. The slimes lagged: a crit was only a bigger 2D mark, their skills had no wind-up glow, no release flash and no
hit-stop, Taunt, Acid Rain, Goo Slam and Belly Bounce were 2D stand-ins, a fall was stars only, a win had no effect.
Weapons: trail, cast and aura by tier are in; the plain blow's impact is the same flat mark at every tier. Only the six
Common class skills are built.

**Wave 1, done** (`Config.Zombies.View`, `client/ZombieFight`, VfxLib a6e5ca3, 93 effects):
- Every slime skill: the caster glows in its way's colour through the aim (`Skill.Power`), flashes as it lets go, and a
  crit or a heavy skill blow gets hit-stop 0.13 s and a white flash (`View.Hard`).
- A crit has its class's own burst over the mark, sized by the weapon's tier (`Fx.CritLooks`: Warrior
  `hit.blade_cross`, Guardian `hit.comic_punch`, Ranger `hit.side_gust`, Mage `hit.shard_nova`, Healer `hit.holy`
  crit, Alchemist `burst.stylized_blast`).
- Goo Slam lands in `burst.cghow_dust_shockwave`, Belly Bounce in `burst.prism_pop`, Taunt raises `burst.shield_up`,
  Acid Rain splashes `hit.acid_splat` on each foe.
- A slime falls in `burst.smoke_poof`; the winners cheer in `burst.reward_glitter`; a big monster (size
  `Dungeon.Fx.FallImpactSize` or more) marks the ground in its element as it falls.
- Test: every library effect the slimes' fight names is imported (`tests/spec/monster_fx.luau`).

**Seen** in a MapWork play test (Frozen Ice, phone frame, 24-35 studs): each new effect on a test row at the game's
camera distance; a real Dungeon run of 8 waves played `burst.shield_up`, `hit.blade_cross` and `skill.monster_impact`
with no warning or error. **Not verified:** each moment framed in a live fight (they last 0.3 s), the four darker
maps, a real phone. White additive hits still read pale on the snow.

**Wave 2a, done the same day** (VfxLib 8984735, 99 effects): a plain blow of a held weapon lands in its family's own
impact at its tier, `hit.weapon_<family>` (six families x wood, iron, core, bramble, legend = 30 designs), over the
owner's mark, sized to the one struck, its floor pieces at the foe's feet (`Config.Weapons.Fx.Hit`, `HitHeight`;
`client/ZombieFight` `impact`). Seen in MapWork Play on Frozen Ice: the six families at wood, core and legend on a
test row from 26 studs, and a real run playing `hit.weapon_sword`, `_shield`, `_bow` and `_focus` with no warning.
Coloured bodies hold on the snow (sword, shield, kit, staff at core); still pale there: legend bow, staff and focus,
core shield and bow; the kit's burst reads as black ink. Sent back to the library session. Not seen: iron and
bramble, the dark maps, a real phone.

**Wave 2b, done the same day** (VfxLib 5c79d3b, 104 effects):
- **Taunt** is the library's Guardian Taunt (`skill.guardian_taunt`: three crimson rings, a gold shield emblem, a floor
  ring) instead of the icon bubble `burst.shield_up` (removed from the game's copy).
- **A charge per class through the aim** (`View.Skill.Power.Charge`, one line in `client/ZombieFight` `onAim`): Guardian
  `skill.guardian_charge`, Ranger `skill.draw_aim`, Mage `skill.arcane_charge`, Healer `skill.blessing_charge`,
  Alchemist `skill.alchemist_charge`; it rides the caster and fades as the skill fires.
- **The weapon impacts that were pale on snow were redone in the library** and imported again.
- Seen in MapWork Play on Frozen Ice: a real run played `skill.guardian_taunt`, `skill.guardian_charge`,
  `skill.arcane_charge`, `skill.draw_aim` and four `hit.weapon_*` with no warning; the charges on the real squad from
  behind (a ring of light round each; Mage and Healer strong, Guardian and Alchemist soft gold on the snow); a test row
  of the six impacts at legend (all coloured and clear now) and wood (small, each its own shape); Taunt's red rings
  read on snow, its gold emblem and floor ring are faint there.
- **Not verified:** the Healer's and the Alchemist's charge fired by a real skill (only played by hand on the squad),
  iron and bramble impacts, the four darker maps, a real phone.
- **Left as they are on purpose:** Acid Rain keeps the owner's flasks (the library's `skill.alchemist_acid_rain` flies
  0.73 s and drips 4-5 s, which does not fit the game's rain; `buff.acid_melt` already shows the drip) and Arcane
  Barrage keeps the owner's orbs with `burst.ether_burst` (the library's `skill.mage_barrage` is heavy and still pale
  on snow).

**Wave 3, done the same day: the twelve Uncommon and Epic class skills** (`docs/WEAPONS.md` §11 step 4; brief
`docs/briefs/class-skills-4.md`; VfxLib 3373918, 119 effects):
- **Rules** (`Combat`, `ConfigClasses`, written by ChatGPT, 16 tests): a class knows one skill a weapon tier
  (`Kinds.<class>.skills`), each on its own clock; the highest one that is ready and worth it is cast. Guardian Shield
  Bash, Shield Wall; Warrior Area Slash, Breaker Strike; Ranger Arrow Volley, Snare Arrow; Mage Frost Burst, Arcane
  Lance; Healer Healing Ring, Ward (a barrier); Alchemist Squad Tonic, Cursed Flask. Each sends a "cast" event first.
- **Drawing** (`View.Skill.Looks` rows with `cast`, `client/ZombieFight` `onCast`): each skill is one library effect
  played once from its "cast", and its blows, heals and statuses land on the effect's marker: `skill.guardian_bash`,
  `guardian_wall`, `great_cleave`, `cross_cut` (+ `hit.shield_shatter`), `fan_shot`, `arrow_ring`, `mage_frost_burst`,
  `arcane_ray`, `renewal_rain`, `healer_ward` (then `buff.warded` while the barrier holds), `alchemist_tonic`,
  `alchemist_cursed`. Squad Tonic and Shield Wall leave the attack / defence icons of `buff.stat_set` on those they cover.
- **Seen** in MapWork Play, real Dungeon runs (levels 3 and 6, both debug teams in Mythic weapons, the camera 22 studs
  behind the squad, pictures taken in the engine at each effect's beats): all twelve were cast with no warning or
  error; looked at: Shield Bash, Breaker Strike, Arrow Volley, Frost Burst, Arcane Lance, Shield Wall, Squad Tonic,
  Cursed Flask, Healing Ring, Ward. **Not verified:** Area Slash and Snare Arrow framed (they played, not looked at),
  Ward's lasting bubble alone (only in a crowded melee), a real phone. Healing Ring is faint on the bright meadow.

**Wave 4, done the same day: the six Mythic ultimates and the six Legendary traits** (`docs/WEAPONS.md` §11 step 5;
brief `docs/briefs/class-skills-5.md`; VfxLib 1a3ee47, 130 effects). Every weapon tier now has its own skill.
- **Rules** (`Combat`, `ConfigClasses`, written by ChatGPT, 57 tests in `classes`): the fourth skill of a class is its
  ultimate, known from a Mythic weapon (first cast after 12 s, then every 24 s, two ultimates of a team at least 1.5 s
  apart): Guardian Bulwark (the team takes less and is steadier), Warrior Whirlwind (0.8 s wind-up), Ranger Arrow Rain
  (1.2 s), Mage Meteor (1.5 s), Healer Sanctuary (four heals over 3 s), Alchemist Catalyst Cloud (the foes melt). A
  Legendary weapon adds its trait: Last Stand (Guardian), Momentum (Warrior), Hawkeye (Ranger), Echo (Mage), Overflow
  (Healer), Lingering Brew (Alchemist); Last Stand and Momentum send a "trait" event.
- **Drawing** (`View.Skill.Looks`, `View.Skill.Traits`, `client/ZombieFight`): Bulwark `skill.guardian_bulwark` (the
  seal) then `skill.spirit_guardian`, and `buff.stat_set` defence on those it covers; Whirlwind
  `skill.whirlwind_slash` after `skill.battle_focus`, the Warrior stays where it is; Arrow Rain
  `skill.ranger_rain_warning` on the ground through the wind-up, then `skill.arrow_volley`; Meteor
  `skill.mage_meteor_windup`, then `skill.meteor_fall`; Sanctuary `skill.healing_sanctuary`; Catalyst Cloud
  `skill.alchemist_catalyst` (+ `buff.acid_melt` on the foes); Last Stand `burst.last_stand` and Momentum
  `burst.momentum` on the slime with the trait's name. Hawkeye, Echo, Overflow and Lingering Brew change blows, heals
  and times that are already drawn.
- **Seen** in MapWork Play, real Dungeon runs (levels 3, 6 and 9, both debug teams in Legendary weapons, the camera 22
  studs behind the squad, pictures taken in the engine): all six ultimates and both trait flourishes played; the log
  has no warning or error from the fight drawing. Meteor, Whirlwind and Arrow Rain are strong; Bulwark's seal, circle
  and the shields on the squad read.
- **Bright maps, fixed in the library the same day (VfxLib 172d1da) and seen again in Dungeon runs:** Sanctuary on the
  snow was a white dome of glare that hid the fighters: now a gold ornamented ring on the ground, everyone in it
  visible (thin and pale on snow, but it reads). Bulwark's spirit knight on the meadow was a yellow-white blaze: now
  his crown, pale body, cape and raised blue-gold shield can be told. Catalyst Cloud's gas hardly showed on the meadow:
  now dark violet smoke over the foes, who stay visible.
- **Balance after steps 4-5** (`docs/WEAPONS.md` §13): at the same Arena power a higher tier now beats Common 75-100%
  (target about 63%): the skills are worth more than the Arena's power counts. **The owner decided 2026-11-14 to keep
  it** (rarer weapons are meant to win in the Arena): no rebalance.
- **Not verified:** Last Stand in a picture (it played twice, not framed), Sanctuary on a dark map, Hawkeye / Echo /
  Overflow / Lingering Brew by eye (tests only), a real phone.

## 2026-11-14 — favorite the game and join the group: a big gift each, the tutorial's last step

The owner: every game asks players to favorite it and join its community, with a big reward; put it at the end of the
tutorial. Done (`shared/Social`, `Config.Social`, save schema 14 `rewards.social`):
- **Tutorial step `social`** (last of `Config.Guide.Steps`): "A big gift! Tap the trophy..." with Next and Skip; the
  arrow points at the trophy, which shows on this step; the sheet opens on its new **Community** tab. Taking every gift
  or Next ends the tutorial. Players past the tutorial find the same tab on the trophy (its badge counts what waits).
- **Favorite** (3x the cheapest upgrade in coins, 30 min luck, 3 spins) and **Join our group** (5x, 60 min, 5 spins, 2
  monster cores), each paid once. The group is checked on the server (`IsInGroupAsync`, then the player's group list);
  a favorite cannot be seen by a server, so the client's word is taken once. `Config.Social.GroupId` is 0: **the group
  row stays hidden until the owner sends his group id**.
- Debug menu: Guide > "Last step". Seen in Studio on an iPhone 17 Pro frame: the card, the arrow at the trophy, the
  Community tab with its row. Not verifiable in Studio: Roblox's favorite and join prompts (an unpublished place has no
  favorite; no group id yet). The two icons (`favorite`, `community`) are stand-ins until drawn.

## 2026-11-13 — one fight everywhere: camps and the Arena by places, Piercing Shot pierces, weapons drawn

The owner: Piercing Shot must fly through, every foe on the arrow's path takes the blow; the camps and the Arena must be
fought by each fighter's place like the Dungeon; slimes there showed no weapon or skill; fights are the same everywhere
(one equipment system). Done (`docs/WEAPONS.md` §2, §3.3, §7; `docs/weapons/SKILL-VFX.md` §1):
- **Piercing Shot**: every foe within 36 studs along the arrow and 2.5 either side takes the full skill blow, nearest
  first (`Config.Classes.Skills.piercing_shot` length, width); the arrow flies to the farthest and each foe is struck as
  it passes.
- **Camps**: the fight is positional (`Config.Zombies.FieldRadius` 30): the team stands in its march formation, the
  zombies on their ring (`Zombies.formation`, `Zombies.ringSpot`, shared by server and client), and the bodies walk by
  the server's moves. March bodies wear their weapon on the back and draw it at the fight.
- **Arena**: positional too, two rows facing (`ArenaFight.spot`), both sides at slime walking speed, inside the field
  less `EdgeMargin`; the replay walks the bodies and each slime holds its weapon (`hand` in the replay's view).
- Seen in Studio: a camp-3 fight at level 85 (bodies walk, weapons from back to hand, skills, two slimes fell) and
  three Arena replays (walking, weapons in hand, skill bursts, Victory), no script error. Not seen: a clear frame of
  the arrow passing several foes (the tests check who is struck), a phone, the owner.
- **Arena bots hold weapons** (the owner's yes, the same day): four different classes a team at the tier of its level
  (`Config.Arena.BotTierLevels`, Common to Legendary), skills and all, power unchanged; `arena_sim` moved by noise
  only. Seen in an Arena replay: the rival team in its row, each with its weapon in hand.
- **Library e2037cf imported**: the redone weapon effects (78 new designs, same ids) and the last two status looks,
  `buff.acid_melt` and `buff.slowed`, so every lasting effect now shows. Weapon casts that mark the floor skip their
  own slime and weapon (`ignore`). The owner found the first cut ugly; the library redrew them as ChatGPT clips
  (1da91f8, imported): the slows now sit round the foot and the slime stays clear. Seen in an Arena replay (no error)
  and on the real slime mesh (`SKILL-VFX.md` §6).
- **Library b25782a imported**: the 18 held weapon auras are ChatGPT clips fixed on the weapon in 3D (a card through
  its middle that turns with it, motes round it); Sunfire is built in 3D (glowing gems, a flame winding up the blade).
  Seen in an Arena fight and up close, no error; not tried on a phone.

## 2026-11-13 — longer ranged reach, skill power by rarity, single and area targets, effects that last show

The owner: ranged reach 1.5 times; an attack skill weighs the plain blow times the weapon's rarity (Common 1.1,
Uncommon 1.2, ...) plus the weapon's own effect; single-target skills hit one foe, area skills every foe in the area;
buffs and debuffs show on every fighter under them while they last. Done (`docs/WEAPONS.md` §2-3,
`docs/weapons/SKILL-VFX.md` §6):
- **Reach**: Bow and Focus 24, Staff 22.5, Kit 21 (`Config.Classes.Kinds`); Mend's range 22.5.
- **Skill power**: `Config.Classes.SkillPower` = 1.1, 1.2, 1.3, 1.4, 1.5 by tier, on Dash Strike, Piercing Shot,
  Arcane Barrage and Acid Rain (a Common Dash Strike is now 1.1 x 1.05 of an ATK blow, it was 1.5).
- **Targets**: Piercing Shot strikes its foe only; Barrage and Acid Rain every foe within 7 / 8 of the target at full
  weight (the camps and the Arena, which have no places: 3 foes).
- **Effects that last**: a `status` event; taunted, shielded, guarded, stunned, melted and slowed each have a look worn
  on the body for as long as they last. Seen in a Frozen Ice run (taunt marks and Guardian shields, on the right
  fighters); the acid melt and the slow are ordered from the library and show nothing until they come.

Not done: the library's acid melt and slow; a balance sweep with the new numbers. Not seen: a phone, the owner.

## 2026-11-12 — skill effects from the library; the missing ones listed; weapon effects to be redone

The owner asked to redo the skill effects from our VFX library, to list and design the ones it lacks (he builds those
himself), and to redo the weapon effects: more striking at every tier, every weapon its own. Done
(`docs/weapons/SKILL-VFX.md`):
- **In the game**: Dash Strike plays the library's Flash Step (its cuts open as the blow lands), Piercing Shot its
  Piercing Arrow, Mend its Blessing Light, Arcane Barrage's orbs burst in its Ether Burst; each at the level of the
  caster's weapon tier (`View.Skill.Levels`, `TierScale`). Seen in a Frozen Ice run and a lineup, no errors.
- **The map of the 24 skills**: 15 have a library skill (the four in, and Bulwark, Area Slash, Breaker Strike,
  Whirlwind, Arrow Volley, Snare Arrow, Arrow Rain, Arcane Lance, Meteor, Healing Ring, Sanctuary for steps 4-5); 9
  have none (Taunt, Shield Bash, Shield Wall, Frost Burst, Ward, Acid Rain, Squad Tonic, Cursed Flask, Catalyst Cloud).
  Fourteen pieces in all are missing (those nine, Arcane Barrage's missiles, three wind-ups, Arrow Rain's warning),
  each with a proposed look.
- **Weapon effects**: the new rule (every weapon its own look from its model, a whole layer more at every tier, read
  from the gameplay camera and on the snow) and a theme for each of the 30, sent to the library session to build.

Not done: the library's new weapon effects (in the library session); the fourteen missing skills (the owner builds
them). Seen only on the snow map, where the library's white light is faint. Not seen: a phone, the owner.

## 2026-11-12 — weapons in hand (step 3): worn on the back, held in a fight, swung, shot and cast

The owner said "Làm bước 3" and set one rule for where weapons sit: at rest and in the village every weapon is slung
across the back, the Alchemy Kit always at the slime's left; in a fight the shield and the bow are in front, the sword,
focus and staff at the right; every blow and cast moves the weapon with its own effect. Done (`docs/WEAPONS.md` §14):
- **Models**: the owner's seven files cut into 30 weapons by `tools/blender/weapon_kit.ps1`, uploaded, named in
  `Config.Weapons.Models`.
- **Wearing and moves** (`client/SlimeWeapon`, `shared/WeaponMoves`): village slimes wear theirs on the back, Dungeon
  squads draw them as a fight begins and put them away when they fall; each family's attack and cast move (the
  original's) is timed so its blow meets the server's hit.
- **Shots and skills**: arrows from the bow, orbs from the focus, bolts of light from the staff, flasks from the kit,
  each with the owner's battle-art marks; Taunt rings, Arcane Barrage orbs, Acid Rain flasks, Mend light, the healer's
  heal mote. `tests/spec/weapons.luau` holds the placement rule, the models and the moves.
- Seen in Studio: the back, left and hand places from behind and in front, a full Frozen Ice run (arrows, orbs, marks),
  no errors (`docs/weapons/review/`).

- **Swing trails** from the VFX library (cdf384f): every family's move leaves its ribbon, finer each tier (the Legendary
  sword a crimson and gold arc with starlight and embers). Seen in a lineup and riding the weapons in a Dungeon run.
- **Cast bursts and auras** from the library (80de5f4): every cast goes off at the weapon's head (the Legendary shield's
  golden dome, the Everbloom staff's leaves of light), and Epic-and-up weapons wear their aura while in hand. Seen in a
  lineup and a Frozen Ice run.

Not done: weapons on the Arena's replay bodies and the zombie march; the higher-tier skills (steps 4-5). Not seen: a
phone, the owner.

## 2026-11-12 — classes balanced for the Arena; Legendary, a fifth weapon rarity; the owner's 30 weapon models in

The owner chose "balance first", then sent his 3D weapons (six Meshy files, a family's four tiers in a row each) and a
Legendary set ("a new grade ... rarity: Legendary"), and asked that higher rarities carry more and finer effects and move
better. Done:
- **Balance** (`docs/WEAPONS.md` §13): the first sweep had fought team against team positionally, which the Arena never
  does; the sim now runs `ArenaFight.simulate` itself. Heals weigh like a blow on a slime of the healer's own strength
  (they had outgrown blows at high levels); the Arena's rules of §7 are in (heals fade from 30 s, 90 s limit, the timeout
  goes to who stands, then health, then damage; was a free defence win). The Guardian always takes 20% less (35% while
  taunting); the damage classes beat at 1.0 with signature skills every 6-8 s (a weapon had made a slime weaker than a
  Brawler). Measured at level 60: mirror 50%, weapons over none 71%, one Healer heals 27-34% of the damage taken, every
  hard match-up of §10 inside 35-66%, no four of one class above 32%.
- **Legendary**: a fifth tier `legend` for weapons (Head and Charm stop at Mythic), six weapons (Sunfire Blade, Royal
  Bastion, Moonsong Bow, Astral Scepter, Everbloom Staff, Grand Elixir Pack), about 12 level points each, crafted from
  the Ember Lava and Frozen Ice trophies (4 + 4, Monster Core 3, Boss Essence 2, 1000 coins), pictures rendered from his
  set (`tools/blender/weapon_icons.ps1`); traits designed (§3.7), built with the ultimates in step 5. Seen in Studio:
  the Smithy's Legendary card, gold, with picture, stats and recipe.
- **Models**: all seven files in `art/models/weapons/source/`, looked at (`tools/blender/weapon_look.ps1`); step 3 cuts
  and holds them. The owner's rule on rarity looks is in WEAPONS.md §1 and §9.

Not done: weapons in hand (step 3, next), the higher-tier skills (steps 4-5). Not seen: a phone.

## 2026-11-12 — weapon classes built (steps 1-2): the weapon gives the class, six Common classes fight

The owner said "Bắt đầu xây". `docs/WEAPONS.md` steps 1-2 are in: the rules core in `Combat` (magic damage, heal
weight, flat crit, dodge on plain blows, skills on cooldowns, stun count, boss specials 8 s apart, melt, taunt), the six
Common classes with their brains and signature skills (Guardian Taunt and Intercept, Warrior Dash Strike, Ranger Piercing
Shot and hop, Mage Arcane Barrage and hop, Healer heals and Mend, Alchemist Acid Rain), numbers in `Config.Classes`;
the 24 weapons at the Smithy (one family a time on the Weapon tab, icons from the owner's equip art); a slime with no
weapon is a Brawler as before. Seen in Studio: dungeon runs with both debug teams, every class casting, no errors; the
Smithy's family row. The first sweep (`tools/balance/class_sim.luau`, WEAPONS.md §13) shows heals too strong (stalls),
ranged beating melee, Mythic winning 100% over Common, and little gain over a Brawler at level 60: tuning is step 7. Next: step 3, the
weapons in hand (models, swings, projectiles, skill effects through the VFX library). Not seen: a phone.

## 2026-11-12 — weapons, classes and skills designed (with ChatGPT); dungeon fixes

The owner asked for slimes that hold and swing weapons, a class and its skills and AI from the weapon, fewer skills at a
lower rarity, and support and counter classes, argued out with ChatGPT. Three rounds later the design is
`docs/WEAPONS.md`: his original's six families (Guardian/Shield, Warrior/Sword, Ranger/Bow, Mage/Arcane Focus,
Healer/Healing Staff, Alchemist/Alchemy Kit) plus the weaponless Brawler; Common = full AI + the signature skill,
Uncommon and Epic one skill more each, Mythic the ultimate; cooldown ultimates, taunt, stun count, threat, three fight
modes and the rings on the team sheet; its §11 is the build order (next: the rules core). Nothing of it is built yet.
Fixed before it (bc6cb40): village slimes no longer follow the player into the Dungeon (`Config.Brain.PlayerFollowStuds`),
knock-backs no longer add up and a big body is heavy (`KnockWeight`; not measured in a boss fight), the team chips are a
2 x 2 grid and a tap opens that team's sheet anywhere.

## 2026-11-12 — a loading screen that hides the start's hitches

The owner asked for a game loader (less lag when the game starts) and a loading screen that is not boring.
`src/first/Loader.client.luau` (Rojo puts it in `ReplicatedFirst.Loading`; numbers in `src/first/LoadingConfig.luau`,
since Config has not arrived when it starts) is the original's screen (`docs/reference/03-shell-ui-world.md` §3): the
owner's meadow (`scene.loading.png`, uploaded), the navy slime bouncing (tap it: a big hop and a "Boing! xN" count), a
gold bar and rotating tips. It waits for the game, the player's farm, the ground streamed around the character, the
first screen's pictures (every `Config.Ui.Icons` id and the HUD) and 15 smooth frames, each step capped, with a Play
button after 20 s; the log prints each step's seconds. `tools/build_publish.luau` and `tools/map/sync_all.ps1` carry it,
and the build no longer asks for the old MonsterKit (the monsters are uploaded meshes now). Seen in Studio: about 20 s
there, most of it the server building the plot (1-12 s in Studio, which runs both sides on one machine). Not seen: a
phone, a real server.

## 2026-11-11 — the 28 monster slimes are in the Dungeon, rigged and moving

The owner's four 3D files (one a region) are split into 28 monsters, rigged and given Idle, Move, Attack, Hit and Die in
Blender, uploaded, and every Dungeon monster now is its monster slime (`docs/MONSTER-SLIMES.md`, "In the game"): its
mesh from Roblox, its moves sampled into `src/shared/MonsterClips` and played by `client/ClipRig`, the fight starting
its attack so the blow lands on the hit. Their new names show over them. The Egg Heist creatures left the built game
(`assets/MonsterKit.rbxm` stays in the repo). Seen in Studio: all 28 in a line-up, an Ice run to wave 8, no errors. The
owner checks them in the game next ("khi nào xong hết tôi sẽ vào game kiểm tra 1 lượt"). Not seen: a phone.

## 2026-11-10 — Secret slimes wear their own pieces (Tempest Dragon, Steam Dragon, Fire-Ice Chimera, Shadow Wolf)

The owner sends a Meshy model per Secret slime (so far each one tail, one bat wing, one horn): `secret-black-blue`
Tempest Dragon, `secret-blue-red` Steam Dragon. `tools/blender/wear_kit.ps1 <Kit>` (a table per kit in `wear_kit.py`)
splits them, mirrors the wing and horn into pairs, sets them on a body one unit tall, renders `review/` and writes
`wear.json`; the FBX goes up through `open_cloud_invoke` (the owner approved `art/models` in Studio's MCP Permissions;
models 107139793078199 and 78918189995011), `InsertService:LoadAsset` gives the five mesh ids. `Config.Wear` maps a
Secret to its kit; `client/SlimeWear` builds the pieces from their mesh ids, `SlimeLook` puts them on, `SlimeActor` makes
them ride the skin (anchor + the jelly's lean) and flap (wings 12 degrees, 0.8 Hz). Next kit: a new table entry, run,
upload, a new `Config.Wear` entry. The owner saved the test place to Roblox as "Slime" (place 118370379105805). Not
seen: a phone.
Owner's note on the horns ("góc sừng của con steam dragon chưa đúng ... gốc của 2 cặp sừng còn bị lộ"): a horn's flat
base (found as the plane its bottom rests on; Steam's is the lip of a hollow cup) is now turned level, and the horn is
seated on the body so that base never shows (see the rule below); Steam's tips curl out to the sides
(`curl = "out"`), Tempest keeps its old look. Seen close up in Play.
Two more kits, the same day: `secret-navy-red` Fire-Ice Chimera (a red horn on its red side, a blue one on its blue
side, a red-to-blue arrow tail; model 109191823877589) and `secret-black-gray` Shadow Wolf (two wolf ears at the
shoulders, open to the front, and a bushy smoky tail; Tripo, model 89148182836943). `wear_kit.py` now takes any pieces
per kit (`pieces`: horn for horns and ears, wing, tail; `twin` mirrors one into a pair; `level = false` keeps a part as
the file stands it; a tail's `base` end and `sink`). Seen in Play from the front and the back.
Owner's rule for every horn and ear, the same day ("nằm sát phần ngoài của slime nhiều nhất có thể để giữ được các chi
tiết gần gốc"; the wolf's ears sank and lost their lower fur): a piece is no longer sunk to its collar. It is moved
along its axis until its foot (a horn's sole, the lowest tenth of an ear, `foot = "low"`) touches the skin, only the
foot's rim 0.02 under it, and where the shoulder falls away under the foot the lowest part is drawn down onto the skin
(`seat` in `wear_kit.py`). All four kits rebuilt: the wolf's ears stand at the shoulder edges with their fur hanging
down, the Chimera's spiked collars and the dragons' horn bands show. Models now 137031942711781, 88958587355820,
119200639103906, 117979860637781 (wings and tails kept their meshes).
The whole job is now the project skill `slime-wear` (the owner asked for a standard way, kept current): steps, every kit
field, upload and Config, lessons, `tools/blender/wear_inspect.ps1` (a file's loose bits and six renders before its kit
is written) and `play_check.luau` (every dressed Secret alive in a row in Play, with close-shot cameras). A dry run by
a fresh agent found its gaps (colour ids, kinds the tool lacks, sort and budget errors), now written in.
Three more kits, the same day: `secret-black-navy` Midnight Raven (two starry feathered wings; the owner: the painting's
wings are wrong, raised they stood too high, folded at the sides or on the back they were not what he wants: so, as
his sketch over the back view draws them, they grow from mid-back near the spine and spread wide and level out to the
sides, the long feathers curling up at the ends, beating slowly: kind `aim`; model 105971591012484; the owner approved
it as the standard for every bird's wing pair, pose, place and motion, in skill `slime-wear`), `secret-black-orange` Jack-o'-Slime (a sheet of pumpkin vines and leaves; the owner: the
vines grow out past the body as his painting draws them, so a leafy vine rises off each shoulder and a curling vine runs
down each side, upright and out past the outline, kind `frame`; vines at the foot in front and a big curly vine with
leaves on the back lie on the skin, kind `wrap`; the face stays clear; model 104420315090131) and `secret-black-pink`
Gothic Bat (bat ears, bat wings, a thorny tail growing from a rose to a pink tip; model 96930448698996). Tails and ears
now move (the owner: "gắn thêm chuyển động cho phần đuôi và tai"): every tail wags (`flap` about the up axis) and
trails the hop (`lag`: a spring on the slime's climb), every ear flicks back now and then on its own clock (`twitch`)
and trails the hop; `Config.Wear.Twitch` and `Config.Wear.Lag` hold the shared numbers, `tests/spec/wear.luau` fails a
tail or an ear that does not move. All seven dressed Secrets seen alive in Play (n/n pieces), the three new ones close
from the front, three-quarter and back; tails measured turning 10-20 degrees and ears 16-22 in Play. Not seen: a phone.
Three more, the same day: `secret-black-purple` Void Kraken (eight cosmic tentacles; the owner: they grow from under
the body and curl, uncurl and wriggle like an octopus's arms): new kind `tentacle` in `wear_kit.py` rigs each arm
with five bones (weights by distance along the arm over its surface) and exports them in the FBX; `client/SlimeWear`
makes the Bones by name under each skinned MeshPart and turns them each frame, a wave running to the tip while the arm
slowly curls and uncurls, every arm on its own beat; the front pair at +-40 degrees, the back pair tall so their curls
show over the shoulders; model 100288988956406, seen bending in Play. `secret-blue-orange` Sunshower Fox (fox ears and
a bushy tail; model 111111432845594). `secret-blue-pink` Cotton Candy Sheep (pink ram horns, sheep ears out to the
sides that flick up, a cotton-candy garland worn as a crown, puffs at the sides and in front; model 109726191050235).
All ten dressed Secrets n/n in Play; the older seven rebuilt unchanged after the tool change. Not seen: a phone.
The owner's look the same day: the sheep keeps only its horns and the tuft on its head; some tentacles sank into the
body and showed as stubs at its side, some turned their purple suckers up. `wear_kit` now finds each arm's suckers by
the texture's colour and searches its climb and roll: every arm joins under the body and goes out low, suckers down or
out, nothing through the side; model 91899436585494, seen in Play from the front, the back, low and above.
Three more from one file of the owner's (one white feathered wing, one bee wing, one torn bat wing), the same day:
`secret-blue-blue` Cloud Pegasus wears the white wing mirrored into a pair in the Raven's pose, smaller (model
87390925158467); `secret-black-yellow` Honeybee Slime the bee wings rising up and out from the upper back, buzzing
(14 degrees, 3 Hz) and see-through (new piece field `clear`, 0.35; model 71604348945099); `secret-black-red` Blood
Moon Bat the bat wings up and out from the upper shoulders as its painting has them, the two holes torn through the
membrane mended (`mend` in `wear_kit.py`: each hole found from the wing's outline, patched just under both faces,
each patch face wearing its own tile of the membrane's texture; model 113673886578474). All thirteen dressed Secrets
n/n in Play, the older ten rebuilt unchanged; the three new ones seen front and back, the mended wing close. Not
seen: a phone.
Then `secret-gray-purple` Moonstone Gargoyle from the owner's `gray_purple.glb` (stone bat wings, two horns, an
arrow-tipped tail): the wings spread up and out from the back of the shoulders (spread wing motion, 12 degrees at
0.8 Hz), the horns on the front of the head's top corners as the painting has them (set further back they merged with
the wing roots from the game's camera), the tail hanging from the back with a slow heavy wag (the painting shows no
tail; the file has one, so it is worn). Model 128659610713284; all fourteen dressed Secrets n/n in Play, the gargoyle
seen front, back, side and three-quarter. Not seen: a phone.
Then `secret-blue-white` Frost Swan from the owner's `ice crystal wings 3d model.glb` (the painting's ice pieces as
raised plaques), worn proud of the body as he asked: the two crystal frills up the lower front sides, their feathers
out past the outline to eye height, as the painting draws them (he said they are not a bird's wings: new kind `front`
in `wear_kit.py`, which keeps a plaque's relief outside the skin), and the crest on the front under the top (`wrap`).
Left out: the foot's crest (it would meet the ground as the jelly squashes) and the snowflake (it would sit on the
face). Model 106684279429446; all fifteen dressed Secrets n/n in Play, the older kits rebuilt unchanged, the swan seen
front, level, back, side and three-quarter. Not seen: a phone.
Hand-over: 15 of the 56 Secrets wear their pieces. The next one starts when the owner sends its file: skill
`slime-wear` from step 1. Everything learnt today, right and wrong, is in the skill (the owner's rules in SKILL.md, a
"What worked" list and every mistake with its fix in LESSONS.md); the close shots in Play are one command now,
`.claude/skills/slime-wear/shoot_close.ps1 <studio> <secret> <out>`.
Then three at once, the owner: "không cần phải chính xác như trong hình, chỉ cần gắn lên cho đẹp".
`secret-green-green` Forest Dryad: antlers at the top corners, the leafy hair round the top as the painting has it
(`front`), blossoms, a leaf and a vine on the back (model 117231029918059). `secret-gray-red` Iron Boar: two metal
tusks in red cuffs out of the lower sides, tips curling up (the owner: "là 2 cái nanh, không phải sừng"; worn as horns
with the new `spread` 90, which finds a sole facing sideways), a spiked circlet round the head (`aim`) and an armoured
tail (model 89853209729270); left out: two curved armour plates (they stood off the body like fins), the collar and a
gem. `secret-pink-yellow` Peach Blossom: the blossom crown across the top as painted (`front`), two clusters behind it
and a festoon across the back (model 136245608358614); left out: a bead blossom (on the face), a branch and petals.
All eighteen dressed Secrets n/n in Play, the three seen front, level, back, side and three-quarter; the other kits
were not rebuilt (`spread` defaults to the old 40). Not seen: a phone.
The owner's notes on them: the flower and leaf meshes were deformed ("giữ nguyên mesh ... không cần phải kéo để nó ôm
sát thân"), and the boar's tusks belong on the front of the face, not the sides. New kind `rigid` in `wear_kit.py`
(turned, moved and scaled only, touching the body at its deepest point): the Dryad's hair, blossoms, leaf and vine and
all of Peach Blossom's pieces now keep the file's 3D shape, with nearly all their triangles. The tusks stand low on the
front either side of the mouth, pointing forward, tips curling up (`spin`, a new horn field). Models: Forest Dryad
73928175279860, Iron Boar 122177229873839, Peach Blossom 136863691703075. Seen in Play from five sides; no other kit
uses the new fields. Not seen: a phone.
`secret-purple-purple` Amethyst Unicorn (model 130026127101028): the crystal horn at the top front, the mane from just
behind it over the head and down the back to the feet like a horse's (the owner's rule and sketch: pressed onto the
body, part of it in the jelly, flattened in width; never down the sides of the face), the file's row of five crystals
across the lower front. `secret-gray-orange` Copper Beetle (model 136341424878040): the painting's shell, every plate
as the file shapes it laid close on the body: the cap on the head, the shield down the back, shoulder and side plates
on the back and again on the front either side of the face (the owner: "nhớ ghép cả giáp ở phần trước thân nữa"), four
claws at the feet; left out: three small bands and two rivets. `rigid` gained `squash`, `tuck`, `fit` and `lay="side"`,
and a part may be worn twice; Forest Dryad and Peach Blossom rebuilt to the same numbers. `Config.Wear` moved to
`src/shared/ConfigWear.luau` (Config.luau neared Studio's script limit). All twenty dressed Secrets n/n in Play, the two
seen from five sides. Not seen: a phone.

Five more Secrets wear wings from the owner's `fantasy wings 3d model.glb` (five single wings, each mirrored into a
pair): `secret-pink-pink` Rose Fairy (fairy wings), `secret-pink-purple` Dream Butterfly, `secret-navy-pink` Twilight
Moth, all three worn on their straight inner edge down the back either side of the spine, level with the body (the
owner: not as their paintings, lower, bigger, joined at the straight edge, not the point), beating as a butterfly's do:
turning on that edge back toward each other and open again (fairy quick, butterfly slow, moth soft; `flap` gained
`bias`, `aim` gained `edge`);
`secret-orange-yellow` Sun Phoenix and `secret-purple-yellow` Royal Griffin, feathered wings in Midnight Raven's pose
and beat, tips at about +-1.0. All twenty-five dressed Secrets n/n in Play, the five seen from five sides. Not seen: a
phone.

Four more wear ears and a tail from the owner's `stylized fox tail 3d model.glb` (four rows of two ears and a tail):
`secret-navy-white` Arctic Wolf, `secret-orange-orange` Ember Tiger, `secret-orange-purple` Witch Cat and
`secret-orange-white` Creamsicle Fox. The ears stand at the top corners as the paintings have them, leaning out a
little, and flick now and then; the bushy tails sit low on the back, wagging and trailing the hop (wolf brisk, tiger slow,
cat lazy, fox bushy). The reference painting `slime.secret.orange-white.png` is the Yellow+White daisy slime (the
owner, 2026-11-10); the game's own Creamsicle Fox skin is right. All twenty-nine dressed Secrets n/n in Play. Not seen: a
phone.

The owner still saw light under those ears after the first fix. They now lean with the shoulder, set 0.08 into the
jelly with their foot drawn on over most of their height, and swivel about the upright instead of flicking back (a
flick tipped the foot's rim off the skin); every root checked in 3x close-ups of the Play shots from four sides.
Then the owner shot Ember Tiger and Creamsicle Fox close and low and still saw an ear's foot off the body: each pair
had one mirrored angle, though the file's two ears differ. Now every ear is turned on its own (`fit` in `wear_kit.py`)
to lay its whole foot rim on the skin, and the close shots add two from low at the front (`-lowright`, `-lowleft`).
The owner: each round made them worse; copy Sunshower Fox, whose ears he likes. The four now wear their ears at
Sunshower's exact place and angles (`at` +-0.34, 0, 0.7, lean out 32, no lean back, the default seat), scaled to its
height; the per-ear fit is gone from the tool, and the skill says every pair of ears copies Sunshower Fox.
He still saw them differ and placed the eight ears himself in the new ear editor (skill slime-wear: `ear_editor.luau`
puts the slimes on a stage over the map for Studio's Move and Rotate tools, `ear_read.luau` and `ear_write.py` bring
his places back). A piece now keeps an optional `turn` (degrees, about its own middle) in Config.Wear, drawn by
`SlimeWear` at rest and in motion; a hand-set pair is not held to the mirror test. Rebuilt from Config, the stage
reads back unchanged, and the Play shots show his angles. His rule from now on: Claude places ears roughly, he
fine-tunes them in the editor.

2026-11-11: seven more Secrets wear pieces from three owner files. `demon_wings.glb`: Coral Axolotl (`secret-orange-pink`,
gills that sway and small leaves) and Fire Dragon (`secret-orange-red`, big and small horns, bat wings that beat; the
file's wing was torn, `mend`'s new `scallop` fills the bitten edge to a smooth arc and the whole wing is worn on both
sides). `fantasy_icons.glb`: Autumn Fox (`secret-green-orange`, leaf fox ears, Sunshower's standard), Holly Deer
(`secret-green-red`, antlers with holly), Deep-Sea Leviathan (`secret-navy-navy`, paddling fins and a lure that bobs).
`bunny_ears.glb`: Snow Rabbit (`secret-white-white`) and Sakura Bunny (`secret-pink-white`, no painting: placed like
Snow Rabbit), ears and a cotton tail each. Models 136774730886462, 95357458515961, 134708971114673, 127539713384618,
81131164014814, 109887950093986, 111477370477627. The wings and fins were moved forward after the first Play shots hid
them behind the body from the front. Then the owner placed every piece of the seven himself in the editor (he added a
second pair of gills to Coral Axolotl) and asked for both sides alike: `ear_mirror.luau` evens each pair, and his
places are in Config.Wear, seen in Play.

2026-11-11, six more from two owner files, placed roughly for the owner to fine-tune in the editor (his rule).
`fantasy_wings_b.glb` (his second "fantasy wings" file): Rose Dragon (`secret-red-red`, red horns with a spiked collar,
whole bat wings that beat), Star Owl (`secret-navy-yellow`, starry feathered wings, Raven's pose), Thunder Ram
(`secret-gray-yellow`, ram horns, the file's left one on both sides; the golden cloud swirl worn as a wagging tail, the
painting shows none). `golden_wing.glb`: Thunderbird (`secret-blue-yellow`, golden wings, Raven's pose), Watermelon
Frog (`secret-green-pink`) and Poison Frog (`secret-green-purple`), frog feet flat on the ground at the front sides.
Not in the files: the Star Owl's and Thunderbird's crests, the Poison Frog's eyes. Models 112581261439114,
127121329117477, 138808936970841, 136944893323987, 100454179348381, 94042749760826. Seen in Play; the editor is open on
them in Studio.

2026-11-11, own bodies: Moss Golem (`secret-gray-green`), Stone Tortoise (`secret-gray-gray`) and Dragonfruit Slime
(`secret-purple-red`) now wear the owner's own 3D models as their whole body instead of a skin on the shared body
(`docs/turnaround.md`, last section: `tools/blender/secret_body.ps1`, `Config.Wear.Bodies`, `SlimeLook` applies the mesh
to the shared rigged body, no outline). Models 113714112407896, 83371849239636, 99837639422512. Seen in Play with
their faces and jelly motion.

2026-11-11, Sun Lion (`secret-yellow-yellow`) and Rose Hedgehog (`secret-gray-pink`): the owner's own models had a lumpy
front, so their body is now the shared body itself ("đúng với dáng của con slime gốc ... phần tóc giữ nguyên"):
`tools/blender/secret_mane.ps1 <folder>` fits the model onto the shared body, bakes its colours onto the shared UV (a new
skin in `SkinIds`; under the mane the sides grow over the back) and cuts the mane / spines with roses off as one worn
piece (`Config.Wear` kits SunLion and RoseHedgehog; a piece may carry its own `texture`). From the owner's phoenix file
(`PHOENIX_TAIL` in `wear_kit.py`): Sun Lion wears the golden lion's tail, Fire Salamander (`secret-red-yellow`) the red
flame ears and flame tail, placed roughly like the foxes'. Models 108739731666477, 133933723128891, 109881506240835,
99746958007317. Seen in Play.

2026-11-11, the owner's floral crown file ("tách chúng ra rồi trang trí cho mấy con slime đó"): `FLORAL_CROWN` in
`wear_kit.py` splits it into ten parts, worn rigid by five Secrets: Lily Spirit (`secret-green-white`) the lily vine
crown and a lily charm, Lemon Gecko (`secret-green-yellow`) the lemon crown and a lemon charm, Daisy Chick
(`secret-white-yellow`) the daisy headband and clip, Moon Orchid (`secret-purple-white`) the moon tiara, a charm and a
lock of violet hair with an orchid down the back, Sakura Bunny (`secret-pink-white`) a pink bow at the foot of its ear.
The owner then set them in the ear editor (the charms moved down onto the belly, the tiara narrowed); his squashed
charm sizes were made even again; then he took off Moon Orchid's hair and Daisy Chick's headband. Models 107571426691299, 110419457246053, 109973044006494, 100562823598542,
89760937609092. Seen in Play.
2026-11-11, the owner reviewed all 66 Secrets on the showcase stage (`.claude/skills/slime-wear/showcase_stage.luau` +
`showcase.luau`) and listed what to change in `aura.secret_signature`: every size x1.7 and rate x1.5 now (`GROW`,
`MORE`), the effect `mid` (up to six pieces, 40 a second), and per Secret: a candy rain (new `candy_rain_flip`, ChatGPT,
not red or white) on Peppermint; more petals (Moon Orchid, Rose Fairy); frosty steam and brighter snow (Arctic Wolf); a
cloud bank at the feet (Cloud Sheep); two koi swimming round on opposite sides (Yin-Yang) and a school of five (Sunset
Koi); pink and green bubbles (Watermelon Frog), more bubbles and hearts; three butterflies or moths always circling
(Dream Butterfly, Twilight Moth); the bats turned upright (Gothic Bat); real licking fire and embers (Sun Phoenix, Fire
Salamander, the Chimera's fire side, snow falling on its ice side); stars of three kinds (Star Owl, Galaxy Whale's ring);
crackling sparks over the body (Thunder Ram, bigger bolts on Tempest Dragon); Christmas lights blinking in four colours
(Holly Deer); rising bubbles (Lagoon Turtle, Void Kraken, Deep-Sea Leviathan, whose lure light now flashes); a grey cloud
with a lightning strike (Storm Shark) or rain (Raincloud Ram); shadow smoke at the feet (Shadow Wolf); a little solar
system (Universe Slime); drifting mist instead of the cartoon cloud (Sky Island Turtle). The runtime's orbits gained
`bob`, `sway` (a wandering path) and `heading` (a fish swims head first). In ConfigWear the Amethyst Unicorn's horn
stands upright and the Leviathan's lure arcs forward from the middle of its forehead. Then, at the owner's word ("we have
an effect library: take from it what can be used"), the fire, lightning and shadow pieces are the library's own Level 1
pet auras at a slime's size (`licks`, `embers`, `sparks` from `blazing_flames`; `bolts`, `zaps`, `charge` from
`electric_bolts`; `shadow_wisps`' dark smoke and wisps; the owner's `frozen_snowfall` flakes on Arctic Wolf), on Sun
Phoenix, Fire Salamander, the Chimera, Thunder Ram, Tempest Dragon and Shadow Wolf; the planets are twice the size. All
seen in Play on the showcase stage (horn, lure and upright bats included).

2026-11-11, the owner's eight decorative fish (`art/models/fish/decorative_fish.glb`): `tools/blender/fish_rig.py` (run by
`fish_rig.ps1`) splits them, names them (`moon_ink`, `gold_ink`, `sakura_ink`, `silver_ink`, `frost_white`, `cream_gold`,
`blossom_pink`, `lilac_white`), gives each a 4-bone spine and writes `fish.fbx` + `fish.json`. VfxLib gained `swimmers`
(`Models.fish`, `Builder` `fishTemplate`/`placeSwimmer`: a fish rides an orbit head first, its tail sweeping in a wave down
the bones; up to 6 an aura, full/half LOD only; Schema `swimmerProblem`). Yin-Yang Koi now has a white and a dark koi on
opposite sides, Sunset Koi a school of five; their old flipbook koi are gone. Seen in Play; `lilac_white` is not used yet.

## 2026-11-10 — Dungeon fight effects per monster, from the VFX library

The owner paused the old effect work and asked for each map group's skills to be rebuilt from his VFX library
(`C:\roblox-vfx-library`). Done: every one of the 28 dungeon monsters has its own blow and fall (`hit.<map>_<monster>`,
`death`/`shot` variants), each healer its own mend (`burst.{moth,deer,drake,penguin}_mend`), and each boss two skills
(wind-up, release): Meadow turtle `renewal_charge`/`pollen_shockwave`, boar `bramble_rage`/`burst.rock_smash`; Mushroom
wyrm `void_charge`/`spore_burst`, bear `umbral_growl`/`leap_slam`; Lava bull `meteor_charge`/`meteor_crash`, golem
`phoenix_charge`/`flame_jet`; Ice mammoth `frost_charge`/`ice_spear`, yeti `frost_howl`/`blizzard`. Wiring:
`Config.Dungeon.Fx` by monster id, `client/ZombieFight` and `client/DungeonFight` play them through `src/shared/VfxLib`
(imported copy; the village zombies and the slimes' own blows are unchanged). In-game shots of every moment:
`docs/ui/dungeon/fx-<map>-<moment>.png`. `skill.earth_rupture`'s stone Beams draw as blank white quads in this place (fine in
the Showroom): not used. Weak spots left: the Mushroom fox shot (not confirmed in game), the bear wind-up is faint on the
dark map, the Lava bull wind-up is pink-white. Not seen: a real phone.

## 2026-11-09 — Frozen Ice, the fourth and last dungeon map (round 4 after ChatGPT's review)

`MapOrder = {meadow, mushroom, lava, ice}`: all four maps of the original now turn per level. Props:
`tools/library/build_ice.ps1` + `make_ice.py` -> `IceProps.glb` (84 meshes: faceted snow ridges, a far land silhouette, snowy
cliff landmarks in the left and right thirds, hero/mid/small crystal clusters, snowbanks, frost bushes, frost patches and
cracks, Ultimate Nature snow pines and bare trees), imported by the owner, ids in `Config.LibraryKit.Props`. New plan kind
`mound`, `NeonAlpha` for translucent crystals, a `Lighting.Clouds` key in `DungeonLight` (overcast winter sky). Monsters: Arctic
Fox, Snow Leopard, Frost Wisp, Penguin (healer), Ice Golem, Mammoth (miniboss, `tuskcharge`), Yeti (`boss_Peaks`, `blizzard`,
a dark ground shadow, drops 2 `frost_fang`, icon from ChatGPT). Seen in a play test: Lava -> Ice swap, every monster, both
skills, the victory panel; shots `docs/ui/dungeon/ice-r1..r4-*.png`. Open: a thin teal strip of the place's far sea and a
green hill can still show at the edge of some views; ice effect art for the two skills and the Wisp shot; no phone view.
Lesson: a minimized Studio window renders the 3D view white (restore it before shooting).

## 2026-11-09 — Ember Lava, the third dungeon map (round 4 after ChatGPT's review)

`MapOrder = {meadow, mushroom, lava}`. Props: `tools/library/build_lava.ps1` + `make_lava.py` -> `LavaProps.glb` (low
basalt masses, ledges, plates, peaks, four connected lava fissures ending in six lit pools with burnt banks), imported by the
owner, ids in `Config.LibraryKit.Props`. Charcoal stud floor `#3F3A42`, starless night with `ExposureCompensation` per map in
`DungeonLight`. Monsters: Fire Newt, Ember Wolf, Phoenix, Inferno Dragon (healer), Rock Tortoise, Magma Bull (miniboss,
`lavastomp`), Magma Golem (`boss_Volcano`, `eruption`, drops 2 `ember_core`, icon from ChatGPT). Seen in a play test: Grove ->
Lava swap, every monster fighting, both skills, the victory panel; shots `docs/ui/dungeon/lava-r1..r4-*.png`. Open: fire
effect art for the two skills and the Phoenix shot (they reuse the battle art), the fissures read small from the player camera,
the far hills are round domes, faint clouds in the sky, no phone view; monsters still read small (all maps).

## 2026-11-09 — Mushroom Grove, round 3 (ChatGPT's review: the glow and runes carry the magic)

Floor `#6c7a40` (darker, less yellow, studs kept); six lit glow clusters (`Glow.Lights = {2,2,1,1}` per quarter, front quarters
first, Brightness 2.2, Range 18, Lift 2, no shadows) placed before the bushes so they find room (`Glows = 2` a corner, seed
`20261124`, the first seed that kept every plan count); runes `#8fffe5` with wider, longer marks (`Runes.MarkWidth/MarkLength`);
cooler shade (Ambient `#758f9c`, OutdoorAmbient `#8ca7b1`, Brightness 2.7, `GradeContrast 0.08` in `DungeonLight`, restored to 0
on exit; the brief's `#6f8a96`/`#86a0aa` was a touch murky); far woods a step darker than the near trees
(`BackdropTints`, zone-aware in the plan, Meadow untouched) so the near willows read against the wall. Seen: player, corner and
a live wave shot, `docs/ui/dungeon/mushroom-r3-*.png`, JPEGs in `review/`. Fewer roots/rocks on the rim than before (the crowd
was the price of six lights).

## 2026-11-09 — Mushroom Grove, phase B done (real props, dusk light, live run seen)

The owner's import of `MushroomProps.glb` is in: 46 Grove props are in `Config.LibraryKit.Props` (MeshId, `tex = "P"`,
`size` from the imported mesh, `at = {0, height/2, 0}`), so the arena stands on its real meshes (631 parts, 268 kit models in
the log). Light: `Config.Dungeon.Arenas.mushroom.Lighting` is dusk teal (ClockTime 17.82, Brightness 2.6, Ambient #8a98b8,
OutdoorAmbient #9aaac8, cool Atmosphere, a faint blue grade); lower ClockTimes (18+) turned the engine sky pitch black and
17.2 left it bright blue, the sunset window is narrow. The floor is a dusk olive (`FloorColour = #7d8742`).
Seen in a StudioTest play test (test-copy Config only: 4 waves, weak monsters, no entry limits; `MapFirstRandom = true` stays
in the repo): Meadow level 1 won, then Next level swapped to the Grove without a fall or flicker, the light eased in, and
over the Next and Replay runs all six Grove monsters fought (Forest Deer, Totem Golem, Cave Bat x2, Fairy Fox, Jungle Wyrm
on wave 3, Mama Bear on wave 4); the Victory panel shows the `glow_spore` chip (2 from the boss) with its own icon.
Shots: `docs/ui/dungeon/mushroom-r2-player.png`, `-r2-corner.png`, `mushroom-live-*.png`, JPEGs in
`docs/ui/dungeon/review/`. Not seen: a real phone, 8 players, the two-camera boss slam from close up, the light on the
Lava/Ice maps (not built). Still plain: the roots read as thin dark strips and the willows as dark blobs at dusk.

## 2026-11-08 — Mushroom Grove, phase A (code, props file, monsters; waits for the owner's import)

Built: the map turns per level (`Dungeon.mapForLevel(UserId, level)`, `Config.Dungeon.MapOrder = meadow, mushroom`; the run's
`mapId`, an arena swap on Next level, player attribute `DungeonMap`), per-map arenas (`Config.Dungeon.Arenas.<id>`,
`DungeonArena.template(mapId)`, `DungeonArenaPlan` with flagstone paths, rune circles, ruins, roots, glowing clusters with
a few point lights), the Grove's light (`client/DungeonLight`), seven monsters from Egg Heist (Jackalope, Cave Bat, Fairy
Fox, Deer, Totem Golem, Jungle Wyrm miniboss, Woods boss "Mama Bear"; `assets/MonsterKit.rbxm`, `src/shared/Creatures/`),
`glow_spore` as the map's trophy. The props are one file, `art/library/converted/MushroomProps.glb` (52 props, built by
`tools/library/build_grove.ps1`): THE OWNER MUST File > Import 3D it once. Until then the arena stands on a fallback of the
owner's own mushrooms and the valley's rocks and teal trees (seen at x=5000 in StudioTest, one warning in the log).
Next (phase B): MeshIds and sizes into `Config.LibraryKit.Props`, a player-camera play test, fix rounds, shots
`docs/ui/dungeon/mushroom-rN-*.png`. Not seen: the real props, the dusk light in a play test, the arena swap between maps
in a live run, Cave Bat / Fairy Fox / Deer / Wyrm / Woods in a fight, the `glow_spore` icon (missing, needs ChatGPT).

## 2026-11-08 — the Dungeon's Sunny Meadow rebuilt with library props (start here for the dungeon maps)

The owner asked for prettier dungeon maps from the downloaded packs and new monsters: Sunny Meadow first, then Mushroom,
Lava, Ice. Done: the Meadow arena (`server/DungeonArena`, `shared/DungeonArenaPlan`, `Config.Dungeon.Arena`) is built from
25 Quaternius Ultimate Nature props recoloured to the painting (`tools/library/take_fbx.ps1`, `fbx_to_glb.py`), packed by
`combine_glb.py` and imported by the owner with one File > Import 3D (`Config.LibraryKit.Props`): layered rim, two rows of
backdrop woods, a ring of hills, four tapered paths, the 35-stud fight circle clear. 273 models, about 70k triangles.
Reviewed with ChatGPT (darker woods, softer hills, paths fade before the fight); shots `docs/ui/dungeon/meadow-r9-*`.
Next: `docs/DUNGEON_MAPS.md` (Mushroom, Lava, Ice: props, seven Egg Heist monsters each, the map turning per level).
Not seen: a real phone's frame time with the 70k-triangle arena.

## 2026-11-06 — Rewards with items, the Lucky Wheel, the VIP Shop and the Robux core (start here)

The owner approved the list and the prices in `docs/MONETIZATION.md` (VIP 249, Luck x2/x4/x8 19/59/159, two team passes,
Bigger Ranch, gold packs, spins, potions, Starter Pack...) and asked for a daily Lucky Wheel and richer rewards.
- Rewards pay spins, food, dishes, materials and gear; 7-day check-in with milestones 14/30/60/100; 4 daily quests with a
  free redraw; weekly quests and chest; 27 Goals; the 60-minute online gift gives a spin. The Lucky Wheel: 1 free spin a
  day (VIP +1), a bank of spins, 9 slices with odds shown. Schema 12. Art by ChatGPT (`art/icons/`: wheel, 20 icons).
- Robux core: catalog `Config.Robux` (every id 0, the shop shows SOON), `server/Purchases` (receipts granted once, saved
  before PurchaseGranted), `shared/Products`, `shared/Boosts`, the luck curve (label -> real 1 + 0.4 log2), VIP and potion
  effects, 6 teams, the VIP chat tag and head crown, the VIP Shop with 4 tabs at the VIP counter. Schema 13. A reviewer
  read it; its 7 findings are fixed.
- Seen in StudioTest play tests: the Rewards sheet with item pictures, a wheel spin landing on its slice and paying once,
  the VIP Shop's VIP and Gold tabs. Not seen: Spins tab (PolicyService restricts in Studio), a real purchase, teams 5-6,
  the crown, the phone frame.
- Next: create the products on the Creator Hub (skill `robux-products`), fill the ids, the owner's test buys; a publish
  must shut down old servers (schema 13). Then the shared VFX library and the slime cosmetics (`MONETIZATION.md` §6).

## 2026-11-05 — The Market square tidied, the old Arena building removed (start here)

The owner: remove the arena built beside the Market, make the shopping area tidy and prettier. Done and saved in MapWork
(2026-11-06), seen in a StudioTest play test (`art/concept/review/market-tidy-r5-eye.png`, `-r5-play.jpg`): every prompt
and the portal at their new spots, no new errors in the log.
- `workspace.Map.Arena` deleted (the Arena is its own client scene since this morning).
- `tools/map/build_market.luau` rewritten: a round flagstone plaza on the fountain, five places on one circle facing it
  (`Config.Market`: Buyer 48,-28; Vip -48,-28; Smithy 48,28; Board 0,62; `Config.Dungeon.Portal.Market` -51,30), one
  straight paved way in, dressing in mirror pairs. `build_smithy.luau`: the Blacksmith gets its own roof, walls and
  chimney. `check_market.luau` MARKET OK. The MCP builders cannot `require` Config, so each keeps a copy of the numbers
  marked EQUAL to Config: change them together. `tools/map/preview_portal.luau` shows the portal in Edit shots (remove it
  before a save).
- Open: the owner's own look; a phone-frame look.

## 2026-11-05 — The Arena scene rebuilt in high detail

The owner after playing: spectators must face the middle (fixed: `ringCF`, never Lune's `CFrame.lookAt`), no player
in the arena (fixed), and the design was far too plain. Rebuilt from four ChatGPT close-ups
(`art/concept/arena-detail-*.webp`) plus a ChatGPT art-director review of the play shot: stone in offset courses, blue
rails with gold-capped posts, four aisle stairs, round arches with keystones and pilasters, eight towers with bronze
braziers and fire, a royal box with columns, drapes, trophy, crown and medallion, an orange gate with a deep tunnel,
portcullis and torches. 3,748 parts, 111 seats. Latest play shot `art/concept/review/arena-detail-r7-play.jpg`.
- Not taken from the review: more crowd density, a bigger trophy, a wider fighter formation (left for the owner's look).
- Open: the owner's own look in Studio; a phone-frame look.

## 2026-11-05 — The Arena is its own scene, seen by the attacker only

The owner: the building was too plain and must not be on the main map; only the attacking player sees a fight; many
attacks on one server at once must work. Done, details in `docs/ARENA.md`:
- `assets/ArenaStage.rbxm` (built by `lune run tools/map/build_arena_stage.luau`, from ChatGPT concept art, 8 review
  rounds): a colosseum with sand, crest, team gates, royal box, three tiers, braziers, bunting. Rojo ships it to
  ReplicatedStorage; `build_publish` copies it.
- `client/ArenaStage`: on Attack the screen fades, this client's own copy stands far from the map, the camera sits in the
  stands (FOV 50), controls are off; the player is not in the scene, only the camera; fade back afterwards. The
  server only simulates, so concurrent attacks cost nothing extra. The old building, its travel stop and prompt are gone.
- The stands hold 127 of the game's REAL slimes (owner's wish): `Crowd` spots filled by `ArenaStage.prepare()` with
  SlimeLook bodies and a still face (`SlimeFace.still`), 6 a frame, some hop and all cheer at the end.
- Gate shields and the royal medallion are ChatGPT art (`art/icons/arena_shield_*.png`, `arena_emblem.png`).
- Open: a phone-frame look at the scene; the owner's own look in Studio.

## 2026-11-05 — Arena stage 3: the screen, replay, titles, shop, the building, balance, review

Everything about the Arena is in `docs/ARENA.md`.
- Screen `UiArena` (Battle, Team, Ranking, Shop, Records), the replay on the Arena's sand (`ArenaReplay`, no camera
  effects), the "No.1 Arena" / "Top 10 Arena" title over heads (`ArenaTitles`), the shop on the server.
- The building (`tools/map/build_arena.luau`): beside the Market, in the lane towards plot 1 (the only flat ground big
  enough); Quick Travel "Arena", a gate prompt, the ranking board. **It is in MapWork only after the owner presses Ctrl+S
  there** (it was built and checked in StudioTest).
- Balance by simulated fights (`tools/balance/arena_sim.luau`): bots 8.75..150, every rival list keeps one team just
  below so a settled team still wins fights; a growing player earns ~160-230 points a day.
- Review and security audit: no way found for a client to cheat or count anything twice. Fixed: debug season tools only
  on the memory ladder, the publish check covers `Config.Arena.StudioUsesRealStore`, resend backs off, a shorter queue
  life, fewer ladder reads, a log race that could show "Match cancelled" for a confirmed match, a replay could clear a
  dungeon run's field.
- Open: the ladder's scale work before thousands of players a month (`docs/ARENA.md`, "Not yet proven"); the
  building's missing pictures (crests, numerals, lettering); a phone-frame look at the screen; real stores only after a
  publish (schema 11: shut down old servers).

## 2026-11-05 — Arena stages 1 and 2, the owner's Studio debug menu

The owner asked for an asynchronous PVP Arena (plan v2: `C:\Users\ngotr\.claude\plans\sorted-meandering-stearns.md`) and
a debug menu only he sees while testing.
- Debug menu (`OwnerDebug`, `UiDebug`, `DebugPresets`): Studio only, stripped from the published place by
  `tools/build_publish.luau`, which fails if either module is left. `lune run tools/build_publish.luau studio` builds
  `assets/raw/StudioTest.rbxl` with the menu, because Studio's MCP scripts cannot add modules to `Shared`.
- Arena logic (`Arena*` in `src/shared`), save schema 11 (`farm.arena`), `ArenaStore` (one ladder document a season,
  written only by the MemoryStore-elected leader; results on a MemoryStore queue; idempotent by seq), `Arena` service
  and `Remotes.Arena`. Points and rank count only once the ladder holds the match's outcome.
- Seen in a StudioTest play test: attack, apply, confirm (+60, rank 759); five fake servers with the real leader paused,
  88 attacks, 88 confirmed, 0 void, 0 left; End season, with the reward claimed once.
- Not seen: real MemoryStore and DataStore on a published server (the publish shuts old servers down: schema 11).
- Next: stage 3 (the Arena screen with 5 tabs, replay viewer, shop, top-10 titles, the 3D arena, then balance, review and
  security audit).

## 2026-11-05 — smoother on phones, server loops that survive an error

Measured in a `Publish.rbxl` play test (repo code synced in, one player). The server holds 60 Hz with a 0.12 ms heartbeat, and
remote traffic is near 0 kbps. DataStore use is within budget (autosave every 5 min, key moments merged into one write every
4 s, leaderboard reads every 60 s). The cost is in drawing, at the home plot:
- the Market's Dungeon portal was outside `EffectsLod`, so its 10 emitters and 4 lights stayed on from every plot. Now
  managed: 55 -> 45 emitters and 21 -> 17 lights on at home (none past their range), and 10/10 come on at the portal. Its 14
  rune canvases stop at 170 studs;
- every face (slimes, zombies, monsters) has 3 SurfaceGuis, all drawn at any distance. They now stop at
  `Config.Slime.FarStuds`, where a face no longer moves. SurfaceGuis drawn: 125 -> 25 at home, most of them from roaming
  zombies across the valley;
- the slime loop no longer makes a closure per slime per frame (pressure on the garbage collector).

Bugs fixed:
- five client scripts logged "Infinite yield possible" on `Villages` at every join: the server now makes the folder at
  start;
- an error in a player's village tick, or in its carry-prompt refresh, stopped that player's village for the whole
  session;
- one player's broken fight frame stopped the fights of every player after them;
- an error while a plot was being copied left it busy, so it could never be built or cleared again;
- Next level and Replay in the Dungeon could leave a run half reset;
- Home and Market travel worked inside a Dungeon run, and then the arena pulled the player back. It now says "Leave the
  Dungeon first."

Not seen live: the Dungeon travel refusal (a run needs 20 slimes and village level 15), a real phone, and 8 players. With 8
players the villages next door (342 studs away) are drawn too. From a read-only review, left as they are: a window in
`AreaUpgrade` where an upgrade that finishes while the plot is attaching may not show; leaderboard loops without pcall; no
length cap on some request ids (they are rejected later).

## 2026-11-04 — smoother frames, a faster first hour

The owner: the game stutters, and new players get bored waiting.

**Frames.** Measured in a play test with ScriptProfilerService:
- every script together takes under 1 ms a frame, and the server holds a steady 60 Hz;
- the cost is drawing: every plot's fires, fountain and lamps (49 emitters, 30 lights) stayed on at any distance, with big soft
  smoke particles.

Changes:
- `client/EffectsLod`: the Map's emitters stop beyond `Config.Perf.EmitterStuds` (170) and its lights beyond `LightStuds` (150),
  checked 4 times a second. In a play test: 27 emitters on at the village fire, 6 at the Market.
- `tools/build_publish.luau`, for the player place only:
  - small parts cast no shadow (314 parts);
  - meshes that are not skinned use Automatic detail (319);
  - streaming pauses only when the ground right around the character is missing (`MinimumRadiusPause` instead of
    `PauseOutsideLoadedArea`, which froze a running character).

These ship with the next publish.

**Early game** (`docs/ECONOMY.md`, `tools/balance/early_game_sim.luau`). Changes:
- the prices of levels 1-19 are halved;
- wounds heal in 30 s;
- a fight costs 2 energy and naps are twice as fast;
- camp 1 is easier (0.62).

Village level 5 now comes at 10 min (was 22), 10 at 30 min (was 75), 20 at 2.9 h (was 7.8). The fight cycle is 129 s instead
of 244 s.

## 2026-11-04 — cooks work a pan, trainees hit the dummy

The owner: a pan and a stove for the cooks, a dummy for the trainees. `client/WorkMoves` (client only, from what the server
publishes: Working, ClockKind, the village's Work slots), while the place's clock runs:
- cook: a frying pan built from parts like the rod and the hoe, steaming (Roblox's smoke picture); every `Cook.TossSeconds` the
  pan flicks and one of the dish's ingredients (their kit models, in turn) flies up, turns over and lands in it; motion
  `workCook`.
- trainee: every `Train.BeatSeconds` a windup, a lunge to the skin of the nearest dummy or punching bag and back, a mark in
  the style of the stat the place trains (FightFx, the battle art), every 4th blow heavy; the dummy rocks from its foot
  (client side, restored after). The archery target (and any target out of reach) is spat at with goo, aimed at the
  middle of its board. Motion `workTrain`.
Numbers in `Config.VillageClient.Cook` / `.Train`. Seen in a play test with the training ground at level 35, all three
places staffed: the dummy lunge 6.6 -> 2.1 studs and back each beat, the punching bag 8.3 -> 2.5 studs with the bag
rocking 8.6 degrees, the goo flying from the third place's slime to the archery board (`docs/work/cook-pan.jpg`,
`train-dummy.jpg`, `train-bag.jpg`, `train-archery.jpg`).

## 2026-11-04 — "Best" on the Teams sheet

The owner: a button that fills a team with the best slimes that can fight. `client/UiTeams`: "Best" (gold, beside Repeat) puts
the four strongest slimes that may join into the open tab's team: not at work, in a pair, a baby, a ghost or in another team;
those ready to march (awake, rested, unhurt) first, then by level, then HP. One `SetTeam` request; the server checks it as any
other. Seen in a play test on the phone frame: team 1 of three Lv 4 slimes became Lv 41, 41, 35, 35 (`docs/ui/kit/phone-teams-best.jpg`).

## 2026-11-04 — one frame per slime; every screen looked over for what is off

The owner: a frame inside a frame means nothing; drop one frame for each slime on every screen, and straighten anything off
centre, unbalanced or spilling out of its frame.
- Slime tiles (book, pickers, sell, teams), the old slime cards, team rows at the Dungeon gate and attack cards: the slime sits
  bare in its card; the tile's slime, level and stat line are stacked and centred.
- Book filters All / Free / Work / Baby were squeezed into circles with the word touching the edge: now pills wide enough.
- Sell sheet: tabs at the left as in the book, coins after them; the list takes the bottom room while no slime is picked.
  Teams: the empty "waiting" line no longer leaves a band above the list.
- Dish sale, Food panel and recipe rows: the kit's row plate instead of the old white boxes; "1" / "All" buttons are pills.
- Seen on the 844 x 350 phone frame (`docs/ui/kit/`): book, kitchen picker, sell, dish sale, Dungeon gate with a team, Teams,
  Food panel, recipes.

## 2026-11-04 — every screen in ChatGPT's painted UI kit; the slime page as in the concept

The owner: the UI in the game exactly like the one ChatGPT made, every other screen in the same style, and ask ChatGPT for any
piece that is missing. (`docs/UI.md`, "The UI kit".)
- ChatGPT drew the kit in three sheets (frames, buttons, ornaments) after the slime page concept; 28 pieces cut, 9-sliced and
  uploaded (`art/ui/kit/`, `Config.Ui.Kit`). The owner's ui-frame-gold and ui-frame-wood frames are retired.
- `UiKit` draws every modal, card, button, chip and bar with the kit, so the HUD chips, the book, Bag, Rewards, Smithy, Dungeon
  gate, Teams and every other screen changed together. A picked tile or row is tinted through `UiKit.setFill`.
- The slime page rebuilt piece by piece after the concept: hexagon portrait, name ribbon and Lv pill; slots with name plates;
  the pedestal and gold accents; the needs plate; a Feed button (dishes from the fridge) and an Equip button; the stats panel
  with its diamond, rows and green "+n" pills; the trait scroll.
- Seen in a MapWork play test on the 844 x 350 phone frame (`docs/ui/kit/`): slime page, Bag (and a picked tile), Smithy, Dungeon
  gate, Teams; Feed lowered Grilled Fish x2 → x1, Equip opened the Head list. Not done: the concept's warm glow behind the slime
  (needs a painted glow piece).

## 2026-11-04 — one Dungeon portal in the Market, a Bag, and the slime's page as an RPG sheet

The owner: Hand becomes Weapon and Tail becomes Charm; one portal for everyone in the Market, each player sent to their own
dungeon, a lock on it for a player who may not enter; the gate sheet without the two needs rows, only the drops as a plain list;
an inventory for each player, well sorted; and a slime page in the style of an RPG.
- Slot names: `Config.Smithy.SlotNames` (Weapon / Head / Charm) on every screen; the saved ids (hand, head, tail) stay.
- Portal: `Layout.marketPortal()` (`Config.Dungeon.Portal.Market`, back right of the square, the Blacksmith's mirror, facing the
  fountain), built once by `server/DungeonPortal`; entering still makes a private arena per player, leaving lands at the portal.
  The client puts a lock picture (`Config.Ui.Icons.lock`) over it and the prompt reads "Locked" (a tap says why) while
  `Dungeon.entryBlock` says no. Studio's screen capture never draws BillboardGuis, so the lock was checked by its state (shown at
  8 slimes / village 1, gone with 22 / village 15), not by a picture.
- Gate sheet: the needs row is gone; the drops are a two-column list (icon, name, amount) without frames.
- The Bag (`client/UiBag`, a round button beside the book's, once the Rewards are open): Materials as a grid of slots (empty ones
  faint, `Config.Ui.Bag.MaterialSlots`), Gear grouped Weapon / Head / Charm with the tier colour, "xN" and a badge for pieces a
  slime wears; a tap shows the item and what it makes or gives. Read-only.
- The slime's page (`client/UiSlimeSheet`, after a ChatGPT concept, `docs/ui/slime-sheet/concept.webp`): the slime on a
  pedestal with Weapon, Head and Charm slots round it, its needs under it, the four stats with the gear bonus in green, trait,
  Stop work. A slot opens a small picker (Take off, or a piece from the bag). The book takes the sheet's height on a wide screen
  (`UiKit.setModalHeight`). New icons by ChatGPT: lock, bag, the three empty slots.
- Seen in a MapWork play test (`docs/ui/slime-sheet/*.jpg`): the page, the picker, swapping a wooden sword for an iron one
  (+1 → +2 ATK, the wooden one back in the bag), both Bag tabs and the details strip; on the 844 x 350 phone frame both screens
  fit. Not done: the lock seen in a real client, the pedestal is plain parts of the frame (no art yet).

## 2026-11-04 — the Dungeon is for grown farms: 20 slimes and village level 15

The owner: a starter team losing is right, the Dungeon is not for new players; entering needs at least 20 slimes and a village
of a set level. The difficulty (`StatScale`, `WaveGrowth`) is unchanged.
- `Config.Dungeon.EnterMinSlimes = 20` (eggs not counted) and `EnterMinVillageLevel = 15`: 15 is the first village level whose
  population limit holds 20 slimes, so the two needs arrive together. `Dungeon.entryBlock` gives "FEW_SLIMES" or
  "VILLAGE_LEVEL"; the server checks it in `DungeonEnter` before anything else; a test covers both.
- The gate sheet shows the two needs at the top (slime picture "8/20", house picture "Lv 1/15", red while short) and keeps
  Enter off; the row is gone once both are met. The "Dungeon is open!" intro waits for the same.
- `tools/balance/dungeon_sim.luau` takes StatScale and WaveGrowth on its command line and has rows with wood and iron gear.
  Level 1, 40 seeds: starters reach wave 3.0, with wood gear 4.0, with iron gear 6.1, four level-20 slimes 8.3, level 40 clear.
- Seen in a MapWork play test (`docs/ui/dungeon/gate-needs.jpg`, `gate-met.jpg`): 8 slimes and village 1 → red needs, the server
  answers FEW_SLIMES; 22 slimes and village 15 → the row is gone and the server moves on to the team check.
- Phone frame: the game's screen squeezed to 844 x 350 points (UIScale 1, as on a phone) in the play test. The Smithy sheet
  (460 x 330) and the slime's page with its three gear slots (about 55 points each) fit and read
  (`docs/ui/smithy/phone-smithy.jpg`, `phone-gear.jpg`). A simulated frame, not a phone or Studio's device view.

## 2026-11-04 — fewer drops, gear crafted at the Blacksmith in the Market

The owner: few kinds of drops shared by the monsters (only the rate differs), a few rare things from the mini-boss and boss,
recipes for gear from them, and a Blacksmith in the Market. The design is `docs/SMITHY.md`.
- Drops: six materials (Hardwood, Iron Ore, Core Fragment, Monster Core, Boss Essence, Bramble Horn) plus coins and food, one
  `drops` list a monster in `Config.Dungeon.Maps`, each line rolled on its own, luck capped at 1 (`Dungeon.rollDrops`). Cloth and
  common parts no longer drop; held ones stay.
- Gear: 12 pieces in 3 slots (hand, head, tail) and 4 tiers, one recipe each (`Config.Smithy`, `shared/Gear`). Flat points in every
  fight (`Zombies.fighter`), never the slime's own stats. Save schema 10: `farm.gear` (the bag) and `slime.gear`; a sold or lost slime
  hands its gear back. Requests `SmithyCraft` (only near the stall, "FAR" otherwise), `GearEquip`, `GearUnequip`.
- Screens: the "Blacksmith" prompt opens the Smithy sheet (`client/UiSmithy`: tabs Hand/Head/Tail, have/need, Craft); the slime's
  page in the book has three gear slots (`client/UiGearSlots`). Icons by ChatGPT in the drop icons' style (`art/icons/gear_*.png`);
  `tools/chatgpt/prepare_icons.py` now keeps a violet gem that sits inside an outline.
- The stall: `tools/map/build_smithy.luau` after the owner's `blacksmith-01.png` (honey wood frame, blue and cream awning, crest
  board, stone furnace with fire, anvil, weapon rack, armour stand, water barrel, tools, blue banner), at `Config.Market.Smithy`
  facing the fountain; `build_market.luau` keeps it, paints its yard and lost the bush in front of it. No keeper slime: its spot
  is kept (`KeeperSpot`) for the owner.
- Seen in a MapWork play test: a dungeon run dropping by the new lists, the stall at the real camera, a craft (materials and coins
  taken once, "x1" in the bag), a second equip of the same piece refused, the slot on the slime's page with "+2 ATK"
  (`docs/ui/smithy/*.jpg`).

Not done or not known
- MapWork needs the owner's Ctrl+S for the stall; then `build_publish`.
- The "x1" moved 12 px in from the card's edge after the shot, not seen again. (Phone frame: see the entry above.)
- The Market is now about 96,000 triangles (the stall 13,000) against a 60,000 target.
- MapWork has no `MonsterKit`: its play test draws stand-ins for the monsters (Publish.rbxl has it).
- Starter slimes lose level 1 at wave 3: as the owner wants (see the entry above).

## 2026-11-04 — the dungeon's monsters are the owner's Egg Heist creatures

The owner: "Egg Heist already has many monster models; use them to save effort." The seven Sunny Meadow roles are now his Egg
Heist creatures, picked to fit a meadow and each role: Twigling (swarmer), Parrot (flying hunter), Bloom Sprite (ranged), Aurora Owl
(flying healer), Hedgehog (armoured), Mossback Gorilla (mini-boss, the gorilla with moss and blossoms) and Bramblehorn (boss, the
flower-frilled Triceratops). Names in `Config.Dungeon.Maps.meadow` follow the models; ids, stats and skills are unchanged.
`tools/kit/eggheist_models.luau` reads Egg Heist's `assets/Pets/*.rbxm` (read only) and writes `assets/MonsterKit.rbxm` (`kit`), or a
script that rebuilds them in an open Studio place from the owner's uploaded meshes (`studio`). They move by Egg Heist's own motion:
`shared/MotionKit`, `shared/Creature` and the seven `shared/Creatures/pet_*` modules are copied from Egg Heist, played by
`client/CreatureRig` (feet planted, wings beating, head looking about), on the same unseen slime body as before
(`Config.Dungeon.Looks`: `motion`, `height`, `hover`). `tools/map/sync_all.ps1` now syncs `src/shared/Creatures`. A spec checks that
every look's model is in the kit and its motion fits its bones and walks. Seen in a play test: all seven walking at the real camera,
a run in the arena with Parrots, Hedgehogs and Bloom Sprites fighting, no console errors (`docs/ui/dungeon/eggheist-*.jpg`). The
Blender builds stay in `art/models/monsters/` (a look with `pieces` still works). Not seen live: the mini-boss and the boss in a
run (seen walking in the lineup), a phone screen. The map's drop is still "Boar Tusk".

## 2026-11-04 — the Slime Dungeon's art: the Sunny Meadow arena and the seven monsters in 3D

The arena is built by the server from the kit after the owner's painting `battle.map.meadow.png` (`server/DungeonArena`, placed
by the pure, tested `shared/DungeonArenaPlan`, numbers in `Config.Dungeon.Arena`): stud grass, four dirt paths, rocks, flowers,
bushes, tree clumps in the corners, pines by the side paths, and a ring of woods behind that is NOT in the painting (it hides the
floor's edge; `BackdropCount` 0 removes it). About 330 parts. Shots: `docs/ui/dungeon/arena-meadow-*.jpg`.

The seven monsters were built in Blender from the owner's paintings by `tools/blender/monsters` (two rounds against the paintings,
`art/models/monsters/sheet.png`, `rounds.md`) as rigid pieces with their origins at the joints; the owner imported the FBX files
and they live in `assets/MonsterKit.rbxm` (ReplicatedStorage.MonsterKit; `tools/kit/export_monsters.luau` writes it from a saved
place). No animation is uploaded: `shared/MonsterMotion` turns each piece about its joint and `SlimeActor.dress` puts the pieces
on an unseen slime body, so the fight code is unchanged; joints and swings in `Config.Dungeon.Looks`. Seen in a play test: all
seven in the arena at the real camera, flyers hovering, a run with the models, no console errors (`docs/ui/dungeon/monsters-*.jpg`).
Weak still: Bramblehorn reads more ox than mossy boar, the bee flies level (the painting dives), the flyers' health bars may sit
low, the kit's flowers lack the painting's blue and white.

## 2026-11-04 — the Slime Dungeon (Sunny Meadow), first playable

The owner: an arena where monsters come in waves, more each wave, their level and strength rising. `docs/GAMEPLAY.md` §14.
A portal beside every village gate (Egg Heist's portal, rebuilt by the server from its published kit meshes, as the owner asked)
opens a sheet: pick teams and the level, Enter. A private arena per player; 10 waves of Sunny Meadow's 7 monsters (mini-boss on 5,
boss on 10); drops paid at each wave clear, the open wave lost on a defeat or a leave; Next Level / Replay / Leave at the end.
Saved: **schema 9** (`farm.dungeon.best`), so a publish must shut down old servers. Drop icons and the portal icon from ChatGPT
(`art/icons/dg_*.png`). Balance: the original's numbers beat four starters in wave 1, so `StatScale` 0.3 and a level is x1.6.

Proved in Studio play tests (`Publish.rbxl`): the portal at the gate (`docs/ui/dungeon-portal-gate.jpg`), the sheet with the drop
pictures, the HUD, slimes fighting, waves 1-2 cleared and paid (coins and carrots in the HUD), a defeat in wave 3 with the
Defeated card, Leave back in front of the portal, no console errors. Still stand-ins: the greybox arena and the monsters (zombie
bodies tinted by kind); next are the Sunny Meadow arena scene and the seven monster models from the owner's paintings. Not seen
live: a victory, Next Level, the mini-boss and boss skills, a phone screen.

## 2026-11-04 — new players start with eight slimes

The owner: the start is slow; begin with 8 slimes so a player can fight at once. `Config.Farm.StarterCount` is 8 (was 4): a full team of
four and four more for the fisher, the gardener and a pair (village level 1 holds 12). Only new farms; existing saves keep their slimes.
The test farm (`FarmKit.farm`) keeps the four slimes the specs were written for; a new spec checks that the tutorial's team step no longer
waits for a baby. Proved in a Studio play test of a fresh player: 8 slimes, 8/12 in the HUD, team 1 set to slimes 5-8 at the banner at
once, no game errors.

## 2026-11-04 — daily check-in, daily quests, online gifts and the slime Index

Retention features (`docs/GAMEPLAY.md` §13): a trophy button with a badge opens Daily (7-day check-in), Quests (3 a day, all done gives
luck) and Online (9 gifts for minutes played); coins scale with the cheapest next upgrade, luck is minutes of the x2 potion with a chip in
the top strip. The slime book has a second page, the Index of all 150 kinds (Secrets as shadows). Icons for the tabs and luck from ChatGPT
(`art/icons/`), the trophy and Index buttons are the owner's art. Two new intros. Saved in the farm: **schema 8**, so a publish must shut
down old servers; old saves start the rewards fresh. Lune tests in `tests/spec/rewards.luau` (383 pass), CHECK OK, TYPES OK.

Proved in a Studio play test (`Publish.rbxl`, shots in `docs/ui/rewards/`): the trophy hidden during the tutorial and shown after it with a
badge; Day 1 claimed (+160 coins, the tile Taken, the clock to midnight); three quests drawn; the 1-minute gift opened on its own and was
claimed (+100); the Index tabs with the found Navy and dark shadows; no errors from the new code in the console. Not seen live: quest
progress and its claim, the quest bonus, a real luck claim (the chip was shown by a local preview), a found Secret's golden shadow, the
two new intros (all covered by the Lune tests), and a real phone.

## 2026-11-03 — tutorial: the trail points the right way, breeding is quick while it runs

The owner: the arrows on the trail pointed the wrong way; speed up breeding during the tutorial. The trail is now a row of the gold
arrows each turned on the screen along the way (a Beam had laid the picture sideways); seen in a Studio shot pointing at the pond. While
the tutorial runs: courtship 10 s, hatching 10 s, growing up 30 s, and a pair goes courting before a nap or a meal
(`docs/GAMEPLAY.md` §12). Measured in Studio play tests: egg to hatch 16 s (was 68), hatch to adult 30 s with the baby growing from small
(was about 300), pair to egg 57-109 s (was 159), the rest being the parents' walk to the nest.

## 2026-11-03 — a step-by-step tutorial and feature intros

The owner: a detailed tutorial that walks a new player through the game and introduces the features. Now 14 steps (slime book, a fisher,
a gardener, the Food chip, a pair, the egg, the hatch, the Market, selling, home, the upgrade pads, a team, an attack, the win) and 12
one-time intros for later features (`docs/GAMEPLAY.md` §12). Each step points at the real thing and moves on only from real farm state
checked on the server; Skip at any time. Saved in the farm: **schema 7**, so a publish must shut down old servers; old saves count the
tutorial as done. Lune tests in `tests/spec/guide.luau`.

Proved in a Studio play test of a fresh player (`Publish.rbxl`): all 14 steps passed in order from real play (book and Food by clicks,
the egg laid at 159 s and hatched at 227 s, quick travel to the Market and home, the wait line until the baby grew up, the team, the
attack, 140 coins), then the "slime fell" intro with its arrow on the skull, closed by its button, and the Repeat intro after it; no game
errors in the console. Not seen: the world arrow and its trail in a picture (Studio captures show only the GUI), a real phone.

## 2026-11-03 — waving flags at the gate and the training ground

The owner: the team banner and the training ground's flag must be thin and fly softly like a real flag. Now both are one waving flag
(`tools/blender/flag.py` -> `art/models/flag/`, imported by the owner; meshes in `Config.Flag`): a wooden pole, a gold finial and a thin
two-sided cloth with the owner's sword art crossed, on a chain of 8 bones. The server puts it together from the meshes (`server/WavingFlag`,
the bones under the cloth so the skin follows them) and every client waves it (`client/FlagWave`: a ripple running to the free end, a slow
swing about the pole, a little droop; only near the camera, 30 updates a second). The kit's stiff BannerFlag is no longer used. Proved in a
Studio play test: both flags built, the cloth bends and moves, no errors. Not seen on a phone.

## 2026-11-03 — team banner at the gate, shorter prompt ranges, teams open with the village

The owner: the Teams prompt and the attack prompt worked from very far; put something at the gate for the line-ups; more teams as the village
levels up (4 at most). Now a team banner stands just inside the gate (Teams prompt within 10 studs), an attack needs 16 studs, and teams 2-4 open
at village levels 10, 20, 30 (`docs/GAMEPLAY.md` §8 "Teams"). Proved in a Studio play test: the banner beside the path, the prompt shown only near
it, team 2 refused (LOCKED) at village level 1, a line-up refused from 18 studs, an attack refused from 21 studs and sent from 12, only tab 1 shown at
level 1 and tabs 1-3 at level 20.

## 2026-11-03 — fights made dramatic (owner: "4 slimes attack in unison, no impact effects")

Done in three steps (`docs/GAMEPLAY.md` §8 "The fight"): each fighter on its own beat with a wind-up, a lunge, the owner's battle art on
impact, goo, knock-back, falls and a cheer; each moves about the field by its way of fighting (its strongest stat, a zombie's kind) and keeps
clear of the others; skills every few blows with their names called out. No camera effects (the owner). Balance re-run with `fight_sim`.

Proved in Studio play tests (`Publish.rbxl`): two fights won with no errors; the skill names showed once per cast (Goo Slam 7, Dash Strike 7,
Belly Bounce 5, Chomp 15); Goo Slam's cracks and rings, Belly Bounce's ring, Dash Strike's slashes and Jelly Guard's guard events all fired;
fighters stood apart. Not seen close up: Acid Rain (cast in play, not caught on camera) and Plague Burst (no plague zombie in the test groups), a real phone. No hit
sounds yet (the game has no sound assets).

## 2026-11-03 — before a publish, from the whole-repo audit: start here

Fixed: a publish now goes through `lune run tools/build_publish.luau`, which writes `assets/raw/Publish.rbxl` (the MapWork world, the repo's code, no labs or test stages, streaming on);
a Studio play test always uses the in-memory store (`Config.Save.StudioUsesRealStore`, off); a catch or garden chore whose slime is gone no longer jams its work place (`Stations.freeAbandoned`).

Proved by playing `Publish.rbxl` in Studio: the village, Market and slimes load with no errors; quick travel works; going to the far side of the valley dropped the client from about 9,000 parts to
2,630, and coming home brought back the village, prompts, bins and pad labels. Re-assigning a carrying fisher in play put the fish in the storehouse and the next catch came 59 s later;
a gardener re-assigned between chores carried on. Not measured: a real phone, 8 players at once, a real publish.

Also from the audit: a lost save lock now runs the leaving clean-up; a crashed server's lock frees in 300 s (refresh 60 s, 300 so a few minutes of DataStore trouble cannot steal a live lock); one
capacity formula and one pair check (`FarmState`); the request rules moved to `shared/VillageRequests` with a spec; team and health publishing runs 4 times a second; the dish toast shows what the server
paid; dead code removed. A reviewer read both audit commits: nothing blocking.

Proved in MapWork play tests: refusals with the right reasons; a slime sale paying 120; a march and fight with its reward; a cooked dish sold with 3 asked and 1 held, paying 1000; a real foreign lock
written to the store (a temporary patch, gone) lost the session, removed the village folder, freed the zombie group and kicked the player. Only read or tested, not seen: the crash lock time, the toast on screen.

Load test in `Publish.rbxl` with seven more village copies built by script (40,180 parts on the server, no slimes or other players): the client held 12,354 parts at home, 16,066 at the Market, 22,954 at
the valley's centre; the server kept 60 Hz. The frame rate means nothing here: 60, then a steady 14 wherever the character stood, probably Studio's window in the background.

What only the owner can do before players come: look on a real phone (F9 memory, frame rate), a test with friends, and say when to publish (`publish` skill).

## 2026-11-03 — the kitchen

Done and committed on `main`, not published (rules in `docs/GAMEPLAY.md` §5, numbers and measurements in `docs/ECONOMY.md`): a recipe per cook, 16 dishes with rarity
and timed buffs, Feed and When hungry, selling dishes at the Market, food rarity by pond and garden level, the coin vault, real upgrade prices (FreeUpgrades off),
13 new dish models in the kit, the buff badge and four effects from the owner's stat icons. Schema 6: a publish must shut down all old servers.

Proved in a MapWork play test: a cook takes the recipe's ingredients and makes the dish; a missing ingredient floats crossed out over the cook; a locked recipe is refused; the
recipe list and dish sheet open and act; Feed sets the buff; selling at the Market pays 1000; an upgrade pad charges 310 and raises the level; the vault-full number and toast
(with the coins set by script); badge and effects of all four stats at the player's camera (with epic buffs set by script); auto-eat (two slimes set to Grilled Fish got hungry on their
own, ate it and got the attack buff, with no script help). A reviewer read money, saves and remotes.

Only passed tests, not seen in play: dish buffs inside a real fight, fight income stopping at the vault, the save migration on a real old save, recipes above common.

Not seen or not known
- No screen has been seen on a phone frame: Claude cannot switch Studio's device view. To look at: the Market header (tight at 360 wide), recipe rows, the buff badge.
- Income from fights is still `price_curve`'s assumption, not a measured hour of play, so prices may need tuning. Dish prices are close together (1000 to 2000), to give
  level 1 some income.
- Golden Carp Feast and Starfruit Glazed Puffer came out peach rather than gold, and the puffer has small loose star slices: redo if the owner dislikes them.
- A rarer buff only means denser particles and a coloured badge frame; the effects use the owner's icons and have no glow.
- Graphics quality 0 (automatic) counts as full effects: no effects setting exists in the game yet.

## 2026-11-02 (late) — the Market built, the HUD made for phones: start here

Done and committed on `main`; nothing has been pushed to `origin/main` this stretch.
- The Market in MapWork, saved by the owner at 23:19 (`workspace.Map.Market`, `tools/map/build_market.luau`, `check_market.luau` ends MARKET OK; run the
  builder after `build_wild_slices`): slime buyer, VIP stall, a board of the 6 best slimes, fountain, surroundings, compared with `art/concept/market-1.jpg`
  in real shots and seen in play. The kit in the repo holds its new models; they did not change after the export.
- Quick travel: Market and Home buttons, the camera turns behind the character on arrival.
- HUD: coins, food, slimes and the village plate in one row on the line of Roblox's buttons (a ScreenGui with `TopbarSafeInsets`); the round buttons in a
  column on the right edge. The owner approved the compact size and asked for that line.
- Claude Code Game Studios installed, only the parts that fit (see `CLAUDE.md`).

Not done or not known
- The HUD's last move has not been seen on a phone frame, by Claude or (as far as reported) the owner.
- The Market is about 83,000 triangles by the builder's estimate against a target of 60,000; frame time on a cheap phone never measured. Cut first:
  `PinkDaisies`, `QtFern_1`, then walls.
- Still unlike the picture: grey flagstones (the tint does not take), thinner tree crowns. The Sell button at the buyer's has not been pressed in a test,
  and real DataStores for the board are untested.
- `rbxassetid://203785492` logs an asset error in play; it is in neither `src` nor the saved place, so probably the test player's avatar. `14025376080` ("Asset is not approved for the requester") is one particle texture of the owner's `CampFlame` pack, so that one emitter draws nothing in Studio; look at the campfire after a publish.
- VIP products and prices wait for the owner; none exist.

## 2026-11-02 — village bar done, economy researched

Playable in MapWork with one player: a village per player copied at their saved levels to the first free plot (`Plots`), 108 zombie groups shared
by the server in 9 slices (`docs/MAP.md` 1.4), teams set at the gate, orders given at a group, marches, wounds, repeat, a home notice, one sorted
slime list everywhere, revive within 15 minutes of play or a slime is lost for good, the shop, the rebuilt middle of the valley
(`tools/map/build_wild_slices.luau`).

Not done: Studio's multi-player test (nothing with two players has run); prices (upgrades still free; table in `docs/ECONOMY.md`); frame time on a
phone with the new map and roaming zombies. The owner saved MapWork on 2026-11-02 with all of this in it, and the kit in the repo matches that save.

## 2026-11-01 — ChatGPT's branch reviewed and partly redone: start here

Merged into `main` after a play test in MapWork: the upgrade reveal, the garden order, the population and hunger numbers, and the kitchen
rule. What was kept, redone, proved in play and still unchecked is in `docs/BUG_TRACKER.md`, "Claude's review of this branch".

## 2026-10-27 — project started

Done
- The original web game (makeplay.ai, "Goo Lineage V2") was read in full: its JS source, its
  `AGENTS.md`, 600+ art, sound and animation files (`reference/goo-lineage-web/`, gitignored),
  and all 514 messages the owner sent its AI builder.
- Reference specs written: `docs/reference/01`–`05` (farm, battle, UI and world, effects, the
  owner's history of requests and vetoes).
- `docs/DESIGN.md`: what the Roblox version keeps and changes, and the build order.
- Project skeleton: Rojo tree, Lune tests, StyLua, Selene, `tools/check.ps1` (CHECK OK).

Decided by the owner
- The look (`docs/DESIGN.md` §3): full 3D cartoon in the style of their art. Start Phase 1.

## 2026-10-27 — Phase 1, Foundation: done (logic and tests; not yet run in Studio)

Done
- Farm rules in `src/shared` (pure Luau, run in Lune and Roblox): `Rng` (mulberry32, matches the
  JS), `Colours`, `DualDesigns` (20), `SecretRecipes` (66), `Stats`, `Genetics` (colour + pattern
  genes), `Luck`, `Growth`, `Mutations`, `Breeding` (eligibility, timers, stat inheritance, eggs,
  pity, tutorial first egg), `Hatching` (idempotent), `FarmState` (types, `newFarm`, field-by-field
  `repair`). Times are server seconds.
- Player profiles: `ProfileLogic` (envelope, session lock, migrations, last-good copy, size
  budget), server `ProfileStore` (UpdateAsync lock, retries, budget, BindToClose) and `PlayerData`
  (get / update / markKeyMoment; autosave every 5 min when changed, key moments within 4 s).
  `FarmSave` plugs the farm in: a stored farm that cannot be read is never replaced by a fresh one.
- 136 Lune checks pass; `tools/types.ps1` TYPES OK.

Decisions taken while porting
- Starters are created already adult (the original left them babies for 3 s).
- Mutation rolls stay sequential like the original (secret 1%, dual 5%, base 10%), in one function
  (`Mutations.rollCategory`) so a single categorical roll can replace it later.
- Starting slots 20 (+5 a level, max 220), as in the original.

## 2026-10-27 — the map and the UI come first (owner)

The owner asked to redesign the map and the UI before Phase 2: one valley for 8 players, home
plots and a trading area on the rim, a flat Wild Garden in the middle with monster slimes and
fights (also between players' slimes), and six upgradable areas a plot (fishing, garden, kitchen,
pantry, training, breeding), each level changing the look a little. Proposal: `docs/MAP.md`;
waiting on the owner's choices in its §4. The UI redesign follows the map.

## 2026-10-27 — map approved, greybox built

- The owner approved all four points of `docs/MAP.md`, and set the UI direction (`docs/UI.md`):
  the simplest possible screen; every upgrade and interaction is done on the objects in the world.
  The detailed UI design waits; the owner asked to build the map first.
- `src/shared/Layout.luau` (+ `Config.Map`, `tests/spec/layout.luau`): every position of the valley.
- `tools/map/build_terrain.luau` and `tools/map/build_greybox.luau`: run through Studio's MCP in a
  work place (`assets/raw/MapWork.rbxlx`, a copy of the built place, gitignored), they build the
  terrain (floor, hills, the four quarters, streams, lava rills, ring road, paths, ponds) and a
  greybox (hedged plots with every area blocked out, the Market stalls, the Heart, goo springs,
  trees, lighting). Pictures: `docs/map-greybox/`.
- Open: the map is built in a work place only. The plan is to move both builders into the game
  (a server `World` module that builds the valley from `Layout` at start), so the real place needs
  no hand-saved terrain. Lava in the Ember rills is hidden under the basalt (fix in the art pass).

## 2026-10-27 — concept art before 3D (owner)

The owner asked not to build 3D yet: first ChatGPT concept art of the home plot, "the best
possible visuals, but a simple and clean design". Prompts: `docs/art/chatgpt-home-plot.md`
(style lock + the whole plot + each area at levels 1/4/7/10), with the owner's reference art
copied to `art/chatgpt-refs/`. All 9 pictures were generated (2026-10-27) in the owner's ChatGPT chat
"Image placement suggestion" (prompts sent from the browser pane; the reference pictures were pasted
through the ChatGPT desktop app, as the pane cannot attach files). Picture 1 approved and saved as
`art/inbox/1-plot.png`; 2-9 wait for the owner to download them (the pane cannot download).
The owner saved 2-9 in the project root; they are now `art/concept/2-fishing.png` .. `9-home.png`
(picture 1 was not among them).

First 3D trial (owner's request): the level-1 breeding house from `art/concept/7-breeding-L1.png`.
Three tries in the MapWork place: `generate_procedural_model` from the picture failed (red error box);
two `generate_mesh` text prompts written from the picture both came out cute; the second (scalloped
pink roof, heart on top, beams, stone base, arched door, round window) is placed in Plot 5's breeding
spot. Side by side: `docs/map-greybox/compare-breeding-L1.png`. Close in shape and colours; missing
the dressing around it (bushes, flower pots, stepping stones), the heart emblem over the door, the
warm window, and a real slime model; the roof is a little lilac.

## 2026-10-27 — plot areas, built directly in Studio (owner's restart)

- Level-1 fishing pond (`docs/areas/fishing.md`, approved) and level-1 vegetable garden built in Plot 5 of the
  work place by `tools/map/build_fishing_l1.luau`, `build_garden_l1.luau`; dressed with the free Creator Store
  "Nature stylized Pack" by `dress_plot_nature.luau`; lit by `lighting_storybook.luau` (research in
  `.claude/skills/studio-build/RESEARCH.md`, "Stylized cozy look"). Pictures `docs/areas/*-v3.jpg`.
- Builders place from `Config.Map.GroundY` (terrain surface at y = 2).
- Research "Do this first" items not yet applied: stylized grass MaterialVariant, darker rims, cartoon water,
  shadow discs, reed sway, outlines on hero props, CC0 packs (KayKit, Quaternius crops, Kenney).

## 2026-10-27 — the plot as a small village (owner)

- All six areas of Plot 5 (pond, pantry, garden, kitchen, breeding pen, training ground) now face
  the plot's middle (`Layout.plotAreaFacing`, tested). `tools/map/build_village.luau` adds the stone
  plaza with a well, lamps and planters, paved paths to each area and the gate, a tall wooden fence
  round the plot with a towered gate and name board, and kit trees, bushes and flowers; it clears the
  greybox hedge, meadow house and hatchery nest. Pictures `docs/areas/village-*.jpg`.
- The pond now holds real terrain water (owner's request; `pond_water_l1.luau`), the painted flat
  water is gone. The boulder "SteppingStones" models were removed from the pond and garden entrances
  (owner: badly placed); the garden has a straight line of flat stepping stones instead.
- Pond, second pass (owner): terrain water fills whole 4-stud voxels, so its surface sits near y = 0,
  two studs under the floor; the bank now steps down to it in two sand steps (`stud_floor.luau`), so no
  grass shows. Water as clear as it goes (`WaterTransparency` 1). Lilies sit on the surface. Five fish
  (koi and little blue fish, `generate_mesh`, kept in the work place's `ServerStorage.FishKit`) swim
  loose loops just under the surface, moved on the client by `src/client/PondFish.client.luau` (tag
  "PondFish"); seen working in a Studio play test. Deeper than about 1 stud the water's tint hides them.
  Pictures `docs/areas/fishing-real-water.jpg`, `fishing-fish.jpg`.
- Campfire, third pass (owner): in the empty front-right cell, a round earth stud floor with a stone
  ring, a log teepee and real-looking fire, six small seats (the owner's log benches and kit stumps,
  turned to the fire), lantern posts and tall trees behind; a path from the plaza. Picture
  `docs/areas/campfire.jpg`. The owner's models are in the work place's `ServerStorage.OwnerKit`
  (inserted from the Mue_you inventory with MCP `insert_asset`, scripts removed).
- Fire "like real" for the campfire and the kitchen stove (one recipe, `addFire` in both builders):
  the glow, embers and heat of the "Realistic Fire VFX" pack in the owner's inventory
  (`OwnerKit.CampFlame`, scaled, bloom calmed, tongues kept low), two layers of licking flames with
  Roblox's flame texture, and a light that flickers (`src/client/FireFlicker.client.luau`, tag
  "Flicker"). The stove's chimney smokes a little. Pictures `campfire.jpg`, `kitchen-fire.jpg`.
- Trees: every code-built tree (the greybox's trunk-and-ball trees on the valley rim and in the Wild
  Garden, 140) swapped for the owner's own tree models by `replace_greybox_trees.luau`;
  `build_greybox.luau` places the same on a rebuild. The ring of big trees inside the plot fence is
  the owner's trees too, 22-28 studs tall. Nothing in a home plot sways (owner).
- Taken out (owner): the eggs in the nest and the incubator, the two round grain sacks at the
  pantry, the round seed sack in the garden.
- Crops in growth stages (owner: they grow like a real process, seedling to harvest): Carrot1..4 and
  Cabbage1..4 (seedling, young, growing, ripe; `generate_mesh`, in the work place's
  `ServerStorage.CropKit`; the carrot root is buried, only its shoulder shows). Each plant in a bed is
  a model tagged "Crop" with attributes Crop and Stage; the beds now show the stages side by side.
  Picture `garden-crop-stages.jpg`.
- For later (Phase 2), as the owner asked: the growing system sets a plant's Stage over time and
  swaps in the next stage's model, scaling it up smoothly from the last; the training ground's dummy,
  target and rack get motion when a slime trains there.
- Props remade low poly (owner: "as beautiful and detailed as the crops, everything"): 21 models from
  `generate_mesh` in the work place's `ServerStorage.PropKit` — Stove, KitchenCounter, FirewoodPile,
  StorageShed, CrateStack, WoodBarrel, Cottage, Incubator, BirdNest, WaterTrough, HayBale,
  FlowerPot, TrainingDummy, ArcheryTarget, WeaponRack, BannerFlag, FishBucket, WateringCan,
  StoneWell, Planter, VillageLamp. `tools/map/replace_props.luau` (after build_village) swaps each
  part-built prop group for its kit model, fitted to the group's place and height and facing the
  area's front; the work-spot, nest and incubator markers stay as invisible parts, lamps keep their
  light. generate_mesh hands meshes back turned by a random angle: each kit mesh is set square when
  it goes into the kit. Floors, paths, fences and the area signs stay in the stud look. Pictures
  `docs/areas/props-*.jpg`, `prop-kit.jpg`.
- Fences, gates and signs low poly too (owner): PalisadeFence (the plot's tall fence),
  PicketFence (garden), RanchFence (breeding pen, training ground), VillageGate (keeps the plot's name
  board as a SurfaceGui on the model's board), PenGate (heart arch), and six signposts with their
  icon painted on (SignFishing, SignGarden, SignKitchen, SignPantry, SignBreeding, SignTraining).
  `tools/map/replace_fences.luau` cuts each fence run into bays and stretches one section mesh per
  bay (a MeshPart sizes freely); gates and signs go through `replace_props.luau`.
- Owner fixes: `tools/map/tidy_plot.luau` (last step) moves every tree, bush and prop that reached
  past the plot fence back inside, smaller if needed, and lays a skirt of small bushes, rocks, ferns
  and tufts along the outside foot of the fence (gate kept clear). `stud_floor.luau` now cuts only
  the plot itself and raises a 16-stud ring of grass round it to the floor's height (measured 1.4 to
  2.6 against the floor's 2), so the plot sits level with the ground round it.
- Build order now: ... build_village, replace_props, replace_fences, stud_floor, pond_water_l1,
  tidy_plot. Pictures `docs/areas/fence-*.jpg`, `village-top.jpg`.
- The kit is saved in the repo (owner: never make it again): `assets/Kit/*.rbxm` (PropKit, CropKit,
  FishKit, OwnerKit, NatureKit, HomePlot), exported from the saved work place by
  `lune run tools/kit/export_kit.luau`, built by Rojo into `ServerStorage.Kit`; index with every
  asset id in `docs/kit/README.md`. After each Ctrl+S in Studio, export again.
- The green blob-shadow discs under bushes and rocks are gone (owner); no builder makes them now.
- Area upgrades, 50 levels each, press E at an area's entrance (owner, 2026-10-27): the fishing pond
  (`src/server/PondStages.luau`) and the garden, pantry, kitchen, breeding pen and training ground
  (`src/server/AreaStages.luau`), all run by `src/server/AreaUpgrade.server.luau`. Every area keeps
  its size; five parts that never go away (floor/frame, rails or a bench, lamps, a crate, planters
  and light strips); levels 1-5 add them, then each level moves one part up a material tier
  (rustic wood ... marble and gold). Free and not saved yet (Phase 2: coins, saved levels, owner
  only). `tools/map/sync_server.luau` copies the server code into the work place; play tests start
  on the plaza (`tools/map/dev_spawn.luau`). Pictures `docs/areas/upgrades/`, `fishing-ingame/`.
- Pantry upgrades redone (owner: the store house itself must grow, and what is added must belong
  to a store): `src/server/PantryStages.luau`. The kit shed is replaced by a part-built house so its
  materials and storeys can change. Five eras of ten levels: the era's first level grows the house
  (2nd storey at 11, loading canopy at 21, 3rd storey at 31, rooftop lantern tower at 41); levels
  2-5 of the era add or upgrade four store props (transport, containers, lifting, stock: wheelbarrow
  > hand cart > pallet jack > forklift > hover cart; barrel rack > crate wall > grain silo >
  shipping container > goo tank; ladder > pulley hoist > crane > conveyor > robot arm; sack pallet
  > shelf > metal rack > plastic crates > vault, 20 new PropKit models); levels 6-10 move walls,
  roof, doors and windows, frame and foundation, yard up one material tier (rustic wood, painted
  timber, brick, steel and glass, slime tech, marble and gold). The other four areas wait for the
  owner's review one by one (AreaStages is the stopgap). Pictures `docs/areas/upgrades/pantry-v2-*`.
- Garden and breeding pen redone the pantry's way (owner approved the garden, 2026-10-28):
  `src/server/GardenStages.luau` (tool shed, vine pergola, greenhouse with an open door, irrigation
  windmill; water, tools, compost and scarecrow props) and `src/server/BreedingStages.luau` (the
  cupcake cottage grows into CakeCottage2..5, a nest or incubator more every era up to four each with
  their markers; feed, egg care, comfort and warmth props; fence, floor, nest platforms, pad and gate
  arch climb the tiers). 44 new PropKit models; `tools/kit/intake.luau` takes generated models into
  the kit square and fitted. The incubators are part-built with a clear glass dome so the egg shows
  (owner, 2026-10-28); the owner approved the pen.
- Kitchen redone the same way (`src/server/KitchenStages.luau`, `docs/areas/kitchen.md`): roof,
  walls and bread oven, chimney and pot rack, vent lantern; ingredients, grill, water and dishes
  props (19 new PropKit models); the props stand against the walls facing in (owner, 2026-10-28).
- Training ground redone the same way (`src/server/TrainingStages.luau`, `docs/areas/training.md`):
  stands, punching bag and floodlights, canopy and scoreboard, trophy podium; strength, agility,
  recovery and gear props (22 new PropKit models); the owner approved the kitchen and the training
  ground (2026-10-28). All six areas now have their own stages; `AreaStages` only gives the labels
  and prompt spots.
- The village (tall fence, gate, plaza) upgrades too (`src/server/VillageStages.luau`,
  `docs/areas/village.md`): its level is the average of the areas' levels; the well grows into
  fountains, pillars, lanterns, banners, wing walls, guardians and a crest join the fence and gate,
  (24 new PropKit models). Redone at the owner's word the same day: fence, gate, lamps and paving
  change style every era, decorations come in groups (benches, lamps, stalls, gardens, planters);
  7 more PropKit models (era lamps and benches). Waiting for the owner's review.
- Detail review loop (the owner, 2026-10-28): each main building is rebuilt with more detail,
  self-reviewed, then reviewed by ChatGPT in Claude's own browser pane (skill `chatgpt-review`) and
  revised. Pantry done in 3 rounds (pictures `docs/areas/upgrades/review/pantry-r*`): a roof shape
  per level (gable shed, gambrel barn, brick gable, low seamed steel, corniced marble), loading doors
  that lead the front, loft doors and hoist, then a cargo hatch from steel, windows by function,
  sandstone detail and a real lantern tower on marble. Next: the garden, breeding pen, kitchen,
  training ground and dock the same way.
- `tools/map/sync_client.luau` copies the client scripts into the work place for play tests.
- `tools/map/sync_shared.luau` copies the repo's Config and Layout into the work place (it swaps in
  fresh ModuleScripts, since Studio caches what require returned).
- Build order in Studio: build_fishing_l1, build_garden_l1, dress_plot_nature, polish_plot,
  build_kitchen_l1, build_pantry_l1, build_breeding_l1, build_training_l1, build_village, stud_floor,
  pond_water_l1.
- The work place must be saved in Studio (Ctrl+S) to keep the build.

## 2026-10-30 — end of the day: start here

Read `docs/LESSONS-village.md`; skills `village-playtest` and `chatgpt-code-job` are the repeated steps. The owner will pass the code on to
ChatGPT next: `docs/briefs/HANDOVER-2026-10-30.md` lists the open items. Fixed last: the frozen screen (a glide gait with no hop numbers stopped the
render loop), training without a chosen stat, each pair courting at its own nest. The kit in the repo matches the place the owner saved at 3:38 PM.

## 2026-10-29..30 — the living village through the owner's play rounds (hand-over)

Done since the first play test (every item checked in MapWork play tests; agents' reports in the commit messages)
- UI kit from the owner's art (`UiKit`, slime book, HUD with one Food chip opening `UiFood`), work-position markers with a
  per-place F prompt and one-tap picker (Suggested = highest SPD), a slime assigned to work pops up at its place; the
  breeding sheet ("Pairs" prompt) optimistic and instant; no area Manage prompts.
- Movement: PathfindingService routes, ground snapping, solid bins, gaits from the owner's movement lab
  (`Config.Gaits`: walk = Big leaps, stroll only inside the breeding area, baby gaits, glide when tired/hungry/sad),
  seats (`SeatShape`: resting and sleeping slimes sit on benches, logs and stumps).
- Work: fishing with rods, line, bobber and tosses into the fish bin; the garden cycle on saved CropPlots; SPD sets
  work speed; progress clocks over workers, courting pairs and eggs; hauling for every trait (`ErrandUrgency`, loads).
- Breeding: 2 -> 4 pairs by level; an egg's clock starts when laid, half speed in a nest, a parent carries it to a free
  incubator; eggs one real size (`EggScale`).
- Food: 6 fish and 6 vegetables with rarities (`Config.Food.Kinds`), the player carries in the right hand,
  Deposit store at the storehouse sign.
- Emotes: short pop-ups; z's, hearts (one at a time) and dizzy stars as lasting effects, sized in the world.
- Village scale (`docs/VILLAGE_SCALE.md`): plot 160 -> 228, valley x1.39, paths kept at the owner's 6 studs, every area
  spread (breeding 42x38, pond x1.3, garden x1.4, kitchen and training x1.3, storehouse yard), probes green at levels
  1/21/41 (`tools/map/probe_paths|probe_pads|probe_seats|scan_zfight|scan_rocks`), backup of the old place at
  `assets/raw/MapWork-before-scale-2026-10-30.rbxlx`.

Open
- The owner presses Ctrl+S in MapWork after the last spread (kitchen, storehouse, training), then
  `lune run tools/kit/export_kit.luau`.
- The areas still look small in their bigger cells (lots of lawn); the owner judges in play.
- Phase D/E of the scale plan: the Market, Wild Garden art pass (an odd straight water line), a 20-slime play test.
- Art: the clock-face badge (ChatGPT prompt sent), icons for close/back/plus/energy/fun, Secret slime 3D art.
- Next game steps: the hatch reveal by rarity, the slime shop and plot hand-out for 8 players, recipes for the new food.

## 2026-10-29 — Phase 2 started: the living slime village (gameplay approved, `docs/GAMEPLAY.md`)

Done (code by Codex and ChatGPT from briefs in `docs/briefs/`, checked and merged by the orchestrator)
- Colours: the pair's colour set and pools (Duals n(n-1)/2, Secrets n(n+1)/2), the 9-row kind table, random = a base
  colour the parents lack, materials on plain babies; luck sources (new player, server, potion, VIP); save schema 3.
- Village rules: needs (fullness, energy, fun), traits, friends, food chain (boxes, storehouse, counter, fridge, dishes,
  cooked-food permission), work slots and reserves, training, saved area levels and upgrade costs, population by
  village level, breeding pairs with courtship, nests and incubators, `VillageSim` (online, 8 h offline), ghosts;
  save schema 4.
- Server: the slime brain (`Brain`), a village per player (dev plot 5), routes through the plaza, spots from the plot's
  markers, replicated slime and egg state, the `Village` remote, paid saved upgrades.
- Client: slimes drawn from their look with `SlimeActor`, hopping along the server's legs, action motions, carried food,
  eggs; Manage sheets (key F) and the HUD strip. Surface looks come ready made in `ClientKit.Looks`
  (`tools/kit/export_client_kit.luau`): a game script may not set SurfaceAppearance maps.
- Play tests in MapWork: `tools/map/sync_all.ps1 -StudioId <id>` copies the whole game code in. The player spawns at the
  emotion stage: move the character to the plaza (slimes far from the camera do not animate).

Open
- Play-tested (picture `docs/play/village-first-test.jpg`): fishing and the garden fill their boxes, slimes carry to
  the storehouse and kitchen, a pair courts and lays, the egg is carried to an incubator and hatches, the baby waits in
  the nursery. Seen to fix next: a courting pair should go into the breeding house together (one partner courted
  alone at the plaza); the courtship and nursery spots need real markers.
- Art: collection boxes, the level-1 fridge, dishes, the egg, Config.Ui.Icons (18 icons), Secret slime 3D art.
- The hatch reveal by rarity and the nursery (step 4), the slime shop and plot hand-out for 8 players (step 5).

## 2026-10-28 — the village and every area's upgrades: done (owner: "the village design is finished")

Done (all checked in Studio at every era, committed, the kit exported into `assets/Kit`)
- Every area went through the review loop (skill `area-review`, ChatGPT rounds in each area's own chat, then the
  owner's play-test notes): pantry, garden, breeding pen, kitchen, training ground, fishing pond. Each was approved by
  the owner.
- The village (`VillageStages`): the plaza grows a ring each era; four seating nooks facing the fountain; the picnic
  green (gazebo, laid table beside it), the community green (a stage with its audience), the market street under an
  arch; era planters spread along all the paths; every path paved like the avenue; small plants moved off paving.
- The fence and the main gate per era (`VillageWalls`): painted timber, brick with ivy and torches, steel and glass,
  marble; lanterns and torches built and centred on every post; no plot name sign any more.
- The area gates (`GateArch`, breeding, kitchen, training) with generated emblems; the incubator rebuilt in detail per
  tier (`BreedingStages`).
- The fountain (`VillageFountain`): one per era, moving water (beam curtains, jets, splashes, ripples, shimmer), the
  golden slime statue on the marble one.
- The base slime body (2026-10-28): Blender build `tools/blender/slime_body.py`, files in `art/models/slime_body/`
  (rigged `SlimeBody.fbx` + `SlimeBodyOutline.fbx` hull, overlay/roughness/normal maps, `rounds.md`). Front silhouette
  IoU 0.984 against `slime.base.navy.png` (the ceiling for a round body); 2,400 triangles; bones Root/Base/Top and
  Left/Right/Front/Back (Bone.Transform squash about the feet). (First import 89067624889078 is superseded by the
  re-import below.) The look (owner): nothing painted on - highlights and shading come
  from the light; colour = Colours.luau's swatch on a glossy SurfaceAppearance (roughness 0.10), the hull at x0.6;
  `Lighting.EnvironmentSpecularScale` 1 (was 0) so the gloss reflects the sky. The baked overlay map is unused.
  `tools/slime/showcase.luau` puts the 11 on a stage in MapWork (shot `art/models/slime_body/studio_lineup.jpg`).
- The 55 Dual skins (2026-10-29, `docs/DUALS.md`): one design per colour pair, made by `tools/skins/make_skins.py`
  on the body's new all-round UV; re-imported body ids SlimeBody 71117254607762, SlimeBodyOutline 99817746239640;
  skin image ids in `art/models/slime_body/skins/asset_ids.json`. All 66 stand on the MapWork stage
  (`tools/slime/showcase.luau`, run with `node tools/studio_mcp.js run`). Approved by the owner in play
  ("every design is very beautiful"); `DualDesigns.luau` holds the 55.
- Slime materials (2026-10-29, the owner's pick; stage `tools/slime/materials.luau` beside the slime stage): Gold,
  Silver as "Mirror" metals (Chrome cut: it looked like Silver) (metalness 1, roughness 0.03, the chrome reflection map
  `art/models/slime_body/skins/mirror_metal.png` id 138184721337623 tinted per metal; standard PBR read milky because
  Roblox reflects only a blurred sky), Ice and Jelly see-through, and 14 Roblox materials: Neon, Wood, Marble,
  CrackedLava, Brick, Granite, Mud, Fabric, Sand, Grass, Glass, ForceField, ClayRoofTiles, Leather. They are a rare
  hatch mutation (`docs/MATERIALS.md`, `src/shared/Materials.luau`, rolled in `Mutations`); the Duals are one design
  per pair (55). Logic and tests done (save schema 2); the client drawing, the Sell remote and the book UI come with
  Phase 2.
- Faces, emotions and jelly motion (2026-10-29, approved by the owner in play: "everything is very good"): the owner's
  9 faces cut into parts plus drawn pieces (`art/faces/`, `tools/faces/make_faces.py`, ids in `src/shared/FaceArt.luau`);
  24 emotions as data (`src/shared/Expressions.luau`); face plates that ride the deformed skin
  (`src/shared/SlimeShape.luau`); spring-based jelly body motion with crouch-launch-land-wobble hops
  (`src/shared/SlimeMotion.luau`; the owner lifted the 2D squash vetoes, `docs/DESIGN.md`); the client rig
  `src/client/SlimeFace.luau` and the API for the future brain `src/client/SlimeActor.luau` (`Actor.new(model, emotion)`,
  `:setEmotion`, `:lookAt`, `:playMotion`, `:hop`); numbers in `Config.Slime`. Weak spots the owner may raise: gaze
  slides the whole eye (pupils are painted in), the yawn mouth, sulk turns far, every spring number untuned, drawn
  pieces (lids, swirl, brows, blush, sweat, emote icons) could become art.
- Review stages in MapWork, all at y 300 around z -800, joined by walkways: emotions at x -75
  (`tools/slime/emotions.ps1`), the 66 slimes at x 0 (`tools/slime/showcase.luau`), materials at x 75
  (`tools/slime/materials.luau`). `tools/slime/spawn_at_stage.luau` makes every Play start in front of the emotion
  stage (delete `Workspace.SlimeEmotions.SpawnAtStage` to spawn at the map's spawn again).
- How it was done is packaged: skills `area-review`, `prop-craft` (new: the owner's quality bar and placing rules,
  the generate/check/export tools `tools/kit/intake|viewer|upright|export_kit|check_kit.luau`), `chatgpt-review`;
  lessons in `.claude/skills/studio-build/LESSONS.md`; shots in `docs/areas/upgrades/review/`.

Next (proposed to the owner 2026-10-29, he ended the session before choosing; ask him first)
- Phase 2, step 1 (recommended): the slimes live on the farm with a first brain - a player's slimes appear on their
  plot drawn with their colour / Dual skin / material and faces (`SlimeActor`), the server owns needs (hunger, energy,
  fun, social), personality per slime and positions; Sims-style "smart objects" (the pantry, beds, the pond,
  benches, flowers...) advertise actions; slimes wander, eat, sleep, play, greet and argue, with emotions and looks
  toward the player. The owner wants motion, interaction and emotion as rich as possible: this game is a life-SIM.
- Step 2: breeding, eggs and the hatch reveal (escalating by rarity: normal, Dual, Material, Secret).
- Step 3: the collection book (11 + 55 + 18 + 66), selling (helpers exist in `Mutations`), the HUD strip.
- Not measured yet: the frame time of the full plot at the last era on a phone (the fountain alone is ~200 particles/s;
  the brick wall's ivy is ~1,100 small parts).

Next (after the map and UI are agreed)
- Phase 2, The farm: the 3D plot and the slimes on it, the nest house, eggs and the reveal, the
  breeding house, the collection book, selling. Needs the first 3D models (slime body, nest house)
  made from the owner's paintings, and remotes for Breed / Hatch / Sell.
- First Studio play test of the profile layer (in-memory store in an unpublished place).

Notes
- The MakePlay builder also wrote a `ROBLOX_EXPORT.md` in the original project on request, but the
  file is not served by the game host; it was rebuilt from its own notes (it has no access to the
  old chat), so the owner-history docs here are the better source.
- Sounds in `assets/lib/bvker-foley/` of the original come from a third-party library: check its
  licence before uploading them to Roblox.
