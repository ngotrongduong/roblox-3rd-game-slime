--!strict
-- The Slime Dungeon's fight drawn. The server runs it (src/server/Dungeon.luau) and sends Remotes.Fight batches that say
-- `dungeon = true`; ZombieFight draws the blows, the dodges, the falls and the healing on bodies it is given (ZombieFight.adopt),
-- and this file gives it those bodies: the squad's own slimes stand in a row in the middle of the arena (the server places no
-- slime bodies) and each monster comes in at its spawn point as a body made by MonsterLook, with a health bar (ZombieFight)
-- and its name and level over it. It also turns a fallen monster's drops into pictures floating up where it fell, keeps the
-- health bars to what the arena publishes, and clears everything when the run ends. No camera effects. One error never stops
-- the drawing: per-event work is in pcall.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local DungeonRules = require(ReplicatedStorage.Shared.Dungeon)
local Layout = require(ReplicatedStorage.Shared.Layout)
local TierPlate = require(ReplicatedStorage.Shared.TierPlate)
local ArenaReplay = require(script.Parent.ArenaReplay)
local FightFx = require(script.Parent.FightFx)
local MonsterLook = require(script.Parent.MonsterLook)
local SlimeActor = require(script.Parent.SlimeActor)
local SlimeLook = require(script.Parent.SlimeLook)
local SlimeHelm = require(script.Parent.SlimeHelm)
local SlimeWeapon = require(script.Parent.SlimeWeapon)
local SoundKit = require(script.Parent.SoundKit)
local UiDungeon = require(script.Parent.UiDungeon)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)
local WorldPlan = require(ReplicatedStorage.Shared.WorldPlan)
local ZombieFight = require(script.Parent.ZombieFight)
local ZombieTeams = require(script.Parent.ZombieTeams)

local D = Config.Dungeon
local P = D.View
local V = Config.Zombies.View
local player = Players.LocalPlayer

-- A body on the arena: its model, its actor, the node its health bar reads and the name over it (monsters).
type Body = {
	actor: SlimeActor.Slime,
	model: Model,
	node: Configuration,
	foe: boolean,
	tag: BillboardGui?,
	-- a Warded elite's plate: redraws its text when the shield goes up or breaks
	shielded: ((up: boolean) -> ())?,
}

local DungeonFight = {}
local bodies: { [string]: Body } = {}
local centre: Vector3? = nil
local startedAt = 0
local polling = false
local popsAlive = 0
local warned: { [string]: boolean } = {}

local function safe(label: string, work: () -> ())
	local ok, err = pcall(function(): any
		work()
		return nil
	end)
	if not ok and not warned[label] then
		warned[label] = true
		warn(Config.LogPrefix, "dungeon fight", label, "error:", err)
	end
end

local function flat(delta: Vector3): Vector3
	return Vector3.new(delta.X, 0, delta.Z)
end

local function screenScale(): number
	local camera = workspace.CurrentCamera
	return if camera then math.clamp(camera.ViewportSize.Y / 900, 0.7, 1.3) else 1
end

local function actorsFolder(): Instance
	return workspace:FindFirstChild("ZombieClientActors") or workspace
end

local function attribute(inst: Instance, name: string, default: number): number
	local value = inst:GetAttribute(name)
	return if type(value) == "number" and value == value then value else default
end

local function healthNode(hp: number, maxHp: number): Configuration
	local node = Instance.new("Configuration")
	node:SetAttribute("MaxHp", maxHp)
	node:SetAttribute("Hp", hp)
	return node
end

-- ===== Bodies =====

local function removeBody(id: string)
	local body = bodies[id]
	if not body then
		return
	end
	bodies[id] = nil
	ZombieFight.release(id)
	UiDungeon.bossHide(body.node)
	if body.tag then
		body.tag:Destroy()
	end
	SlimeActor.destroy(body.actor)
	body.model:Destroy()
	body.node:Destroy()
end

local function clearAll()
	SoundKit.setFight(nil)
	ZombieFight.endDungeon()
	UiDungeon.bossHide(nil)
	for _, body in bodies do
		if body.tag then
			body.tag:Destroy()
		end
		SlimeActor.destroy(body.actor)
		body.model:Destroy()
		body.node:Destroy()
	end
	table.clear(bodies)
	centre = nil
end

-- The name plate over a monster's health bar, in pixels (scaled with the screen, never in studs): its tier's fill, text colour
-- and shape sign (TierPlate), the level and name, an elite's affix word. A regular costs the label alone; a sign is one
-- turned square a point, behind the plate. Returns the tag and what redraws the text when a Warded shield changes.
local function nameTag(
	actor: SlimeActor.Slime,
	level: number,
	name: string,
	tier: string,
	affix: string?
): (BillboardGui, (up: boolean) -> ())
	local style = TierPlate.style(tier)
	local rich, plain = TierPlate.text(level, name, affix, true)
	local fits, measured = pcall(function(): Vector2
		return TextService:GetTextSize(
			plain,
			Config.Ui.TextSmall,
			Enum.Font.FredokaOne,
			Vector2.new(1000, P.NameHeight)
		)
	end)
	local width = math.clamp((if fits then measured.X else P.NameWidth) + P.PlatePad, P.PlateMin, P.NameWidth)
	local signs, head = TierPlate.signs(style.sign, width)
	local gui = Instance.new("BillboardGui")
	gui.Name = "MonsterTag"
	gui.Adornee = actor.body
	gui.Size = UDim2.fromOffset(P.NameWidth, head + P.NameHeight + V.BarHeight * style.bar)
	-- (its lower edge stands on the health bar's centre; the label sits above the bar's own height)
	gui.SizeOffset = Vector2.new(0, 0.5)
	gui.StudsOffset = Vector3.new(0, SlimeActor.topOffset(actor) + V.BarLift, 0)
	gui.AlwaysOnTop = false
	gui.MaxDistance = V.BarDistance
	gui.LightInfluence = 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = actor.body
	local scale = Instance.new("UIScale")
	scale.Scale = screenScale()
	scale.Parent = gui
	local accent = Color3.fromHex(style.accent)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 0, head)
	label.Size = UDim2.fromOffset(width, P.NameHeight)
	label.BackgroundColor3 = Color3.fromHex(style.plate)
	label.BackgroundTransparency = if style.sign == "none" then P.PlainPlateAlpha else 0
	label.BorderSizePixel = 0
	label.ZIndex = 2
	label.Font = Enum.Font.FredokaOne
	label.RichText = true
	label.Text = rich
	label.TextSize = Config.Ui.TextSmall
	label.TextColor3 = accent
	label.TextStrokeTransparency = 0.4
	label.TextStrokeColor3 = Color3.fromRGB(40, 28, 20)
	label.Parent = gui
	for _, point in signs do
		local sign = Instance.new("Frame")
		sign.AnchorPoint = Vector2.new(0.5, 0.5)
		sign.Position = UDim2.new(0.5, point.dx, 0, point.cy)
		sign.Size = UDim2.fromOffset(point.side, point.side)
		sign.Rotation = 45
		sign.BackgroundColor3 = accent
		sign.BorderSizePixel = 0
		sign.ZIndex = 1
		sign.Parent = gui
	end
	return gui, function(up: boolean)
		label.Text = (TierPlate.text(level, name, affix, up))
	end
end

local function addSquad(id: string, role: string, spot: Vector3, facing: Vector3)
	local village = ZombieTeams.root()
	local folder = if village then village:FindFirstChild("Slimes") else nil
	local node = if folder then folder:FindFirstChild(id) else nil
	if not node or not node:IsA("Configuration") then
		return
	end
	local model = SlimeLook.build({
		Colour = node:GetAttribute("Colour"),
		Material = node:GetAttribute("Material"),
		DualId = node:GetAttribute("DualId"),
		SecretId = node:GetAttribute("SecretId"),
		Scale = attribute(node, "Scale", 1),
	})
	model.Name = "Dungeon_" .. id
	model:PivotTo(CFrame.lookAt(spot, spot + facing))
	model.Parent = actorsFolder()
	local actor = SlimeActor.new(model, V.FighterFace)
	if not actor then
		model:Destroy()
		return
	end
	actor.body.CanCollide = false
	-- its weapon, drawn from its back into its hand as it comes in (SlimeWeapon)
	local ok, worn = pcall(function(): any
		return HttpService:JSONDecode(tostring(node:GetAttribute("Gear") or ""))
	end)
	SlimeWeapon.wear(model, if ok and type(worn) == "table" and type(worn.hand) == "string" then worn.hand else nil)
	SlimeWeapon.fight(model, true)
	SlimeHelm.wear(model, if ok and type(worn) == "table" and type(worn.head) == "string" then worn.head else nil)
	-- (the real health comes from the arena; until it is there the bar is full)
	local hp = healthNode(1, 1)
	bodies[id] = { actor = actor, model = model, node = hp, foe = false, tag = nil, shielded = nil }
	ZombieFight.adopt(id, {
		actor = actor,
		stand = spot,
		foe = false,
		way = role,
		size = 1,
		dead = false,
		node = hp,
		gone = nil,
	})
	SlimeActor.kick(actor, "squash", V.PopSquash)
	SlimeActor.hop(actor, V.PopHop)
end

-- A monster comes in at its spawn point, facing the middle. MonsterLook makes the body; the rest is the same for any look.
local function addMonster(event: { [string]: any })
	local floor = centre
	if not floor or type(event.id) ~= "string" then
		return
	end
	local id: string = event.id
	removeBody(id)
	local at = Vector3.new(event.wx, floor.Y, event.wz)
	local look = MonsterLook.build({ defId = event.defId, kind = event.foeKind, role = event.role, name = event.name })
	local toward = flat(floor - at)
	local facing = if toward.Magnitude > 1e-3 then toward.Unit else Vector3.zAxis
	look.model.Name = "Monster_" .. id
	look.model:PivotTo(CFrame.lookAt(at, at + facing))
	look.model.Parent = actorsFolder()
	local actor = SlimeActor.new(look.model, look.face)
	if not actor then
		look.model:Destroy()
		return
	end
	actor.body.CanCollide = false
	if look.creature then
		SlimeActor.dress(actor, look.creature)
	end
	local hp = if type(event.hp) == "number" then event.hp else 1
	local node = healthNode(hp, hp)
	-- (its tier: how the server ranks it; the bar and the plate follow it, TierPlate)
	local tier = if type(event.tier) == "string" then event.tier else "regular"
	local affix = if type(event.affix) == "string" then event.affix else nil
	local style = TierPlate.style(tier)
	local name = tostring(event.name or "")
	node:SetAttribute("BarScale", style.bar)
	if style.sign ~= "none" then
		node:SetAttribute("BarEdge", style.accent)
	end
	if affix == "warded" then
		node:SetAttribute("Warded", true)
	end
	local tag, shielded = nameTag(actor, tonumber(event.level) or 1, name, tier, affix)
	local body: Body = {
		actor = actor,
		model = look.model,
		node = node,
		foe = true,
		tag = tag,
		shielded = if affix == "warded" then shielded else nil,
	}
	bodies[id] = body
	if style.title then
		UiDungeon.entrance(tier, name)
		UiDungeon.bossShow(tier, name, node)
		-- (its gong, its roar and its own music: the mega boss's at a mega zone)
		SoundKit.play("fight.boss")
		SoundKit.play("voice.boss", actor.body)
		SoundKit.stinger("boss_arrive")
		local zoneId = player:GetAttribute("DungeonZone")
		local mega = false
		for _, zone in WorldPlan.Zones do
			mega = mega or (zone.id == zoneId and zone.kind == "mega")
		end
		SoundKit.setFight(if mega then "mega" else "boss", centre)
		-- (a World Boss's entrance, Config.Raid.Intro long: he roars as his crown's light rises, its `arrive` look)
		if tier == "world" then
			SlimeActor.act(actor, "Roar")
			local fx = if type(event.defId) == "string" then (Config.Dungeon.Fx.Monsters :: any)[event.defId] else nil
			if fx and fx.blow then
				pcall(VfxLib.play, fx.blow, look.model, { variant = "arrive" })
			end
		end
	end
	local ways: { [string]: string } = P.Ways :: any
	ZombieFight.adopt(id, {
		actor = actor,
		stand = at,
		foe = true,
		way = ways[event.foeKind] or "rotten",
		fx = if type(event.defId) == "string" then (Config.Dungeon.Fx.Monsters :: any)[event.defId] else nil,
		size = look.size,
		dead = false,
		node = node,
		gone = function()
			removeBody(id)
		end,
	})
	SlimeActor.kick(actor, "squash", V.PopSquash)
	SlimeActor.hop(actor, V.PopHop)
end

-- ===== Drops =====

-- What a fallen monster dropped, as pictures with their numbers floating up where it fell.
local function popDrops(at: Vector3, drops: { any })
	if popsAlive >= P.PopMax or #drops == 0 then
		return
	end
	popsAlive += 1
	local anchor = FightFx.anchorAt(at)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Drops"
	gui.Adornee = anchor
	gui.Size = UDim2.fromOffset(#drops * (P.PopIcon + 34), P.PopIcon + 8)
	gui.AlwaysOnTop = true
	gui.MaxDistance = Config.Zombies.DrawDistance
	gui.LightInfluence = 0
	gui.Parent = anchor
	local scale = Instance.new("UIScale")
	scale.Scale = screenScale()
	scale.Parent = gui
	local group = Instance.new("CanvasGroup")
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(1, 1)
	group.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = group
	for order, drop in drops do
		local cell = Instance.new("Frame")
		cell.BackgroundTransparency = 1
		cell.Size = UDim2.fromOffset(P.PopIcon + 28, P.PopIcon)
		cell.LayoutOrder = order
		cell.Parent = group
		local row = Instance.new("UIListLayout")
		row.FillDirection = Enum.FillDirection.Horizontal
		row.VerticalAlignment = Enum.VerticalAlignment.Center
		row.Padding = UDim.new(0, 2)
		row.SortOrder = Enum.SortOrder.LayoutOrder
		row.Parent = cell
		UiDungeon.dropIcon(cell, drop.item, P.PopIcon, { LayoutOrder = 1 })
		local number = Instance.new("TextLabel")
		number.BackgroundTransparency = 1
		number.Size = UDim2.new(1, -P.PopIcon - 2, 1, 0)
		number.Font = Enum.Font.FredokaOne
		number.Text = tostring(drop.amount)
		number.TextSize = Config.Ui.TextNormal
		number.TextXAlignment = Enum.TextXAlignment.Left
		number.TextColor3 = Color3.fromHex(V.NumberColours.Coins)
		number.TextStrokeTransparency = 0
		number.TextStrokeColor3 = Color3.fromRGB(40, 28, 20)
		number.LayoutOrder = 2
		number.Parent = cell
	end
	TweenService:Create(
		anchor,
		TweenInfo.new(P.PopSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = anchor.Position + Vector3.new(0, P.PopRise, 0) }
	):Play()
	task.delay(P.PopSeconds * 0.5, function()
		TweenService:Create(group, TweenInfo.new(P.PopSeconds * 0.5), { GroupTransparency = 1 }):Play()
	end)
	task.delay(P.PopSeconds + 0.1, function()
		popsAlive -= 1
		anchor:Destroy()
	end)
end

-- ===== Health =====

-- The arena the server published for this player (its attributes name the owner); nil until it has streamed in.
local function arenaModel(): Instance?
	local folder = workspace:FindFirstChild(D.ArenaFolder)
	if not folder then
		return nil
	end
	for _, child in folder:GetChildren() do
		if child:GetAttribute("Owner") == player.UserId then
			return child
		end
	end
	return nil
end

-- The health bars follow what the arena publishes. A monster's bar only ever drops to the published number here (the blows
-- and heals of the events moved it already, and the published number is a quarter second old); the squad's follows it.
-- The server's stand-in Parts are hidden for this client: the bodies here are what is seen.
local function follow()
	local arena = arenaModel()
	if not arena then
		return
	end
	local monsters = arena:FindFirstChild("Monsters")
	local squad = arena:FindFirstChild("Squad")
	if monsters then
		for _, part in monsters:GetChildren() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
				local body = bodies[part.Name]
				if body then
					local maxHp = attribute(part, "MaxHp", attribute(body.node, "MaxHp", 1))
					body.node:SetAttribute("MaxHp", maxHp)
					local hp = attribute(part, "Hp", maxHp)
					if hp < attribute(body.node, "Hp", maxHp) then
						body.node:SetAttribute("Hp", hp)
					end
				end
			end
		end
	end
	if squad then
		for _, node in squad:GetChildren() do
			local body = bodies[node.Name]
			if body and not body.foe then
				local maxHp = attribute(node, "MaxHp", 1)
				body.node:SetAttribute("MaxHp", maxHp)
				body.node:SetAttribute("Hp", attribute(node, "Hp", maxHp))
			end
		end
	end
end

local function startPolling()
	if polling then
		return
	end
	polling = true
	task.spawn(function()
		while next(bodies) ~= nil or centre ~= nil do
			safe("follow", follow)
			-- (a run that is over without a "leave" reaching us: the bodies go with the phase)
			local phase = player:GetAttribute("DungeonPhase")
			if (type(phase) ~= "string" or phase == "") and os.clock() - startedAt > P.ClearGrace then
				clearAll()
			end
			task.wait(P.PollSeconds)
		end
		polling = false
	end)
end

-- ===== Events =====

-- The run begins: the field is made ready, the squad stands in a row across the middle (a little towards the player, facing
-- away from them into the arena).
local function onStart(event: { [string]: any })
	-- (an Arena replay still playing shares ZombieFight's field: it ends first, so its finish cannot clear the run's)
	ArenaReplay.stop()
	clearAll()
	local plot = ZombieTeams.plot()
	if not plot or type(event.members) ~= "table" then
		return
	end
	-- (a zone of the big world is fought on its own pad: the server says where, how wide and where the player stands)
	local middle: Vector3 = if typeof(event.at) == "Vector3" then event.at else Layout.arenaFrame(plot).Position
	local spot: Vector3 = if typeof(event.spot) == "Vector3" then event.spot else Layout.arenaPlayerSpot(plot).Position
	centre = middle
	startedAt = os.clock()
	SoundKit.setFight("dungeon", middle)
	SoundKit.preload("voice.")
	ZombieFight.setArena(middle, if type(event.radius) == "number" then event.radius else D.ArenaRadius)
	local toPlayer = flat(spot - middle)
	toPlayer = if toPlayer.Magnitude > 1e-3 then toPlayer.Unit else Vector3.zAxis
	local members: { string } = event.members
	local roles: { [string]: string } = if type(event.roles) == "table" then event.roles else {}
	-- (the server puts the fighters at these same places: shared/Dungeon.squadSpots, by the rows of the team sheet)
	local rows: { string } = {}
	for index in members do
		local row = if type(event.rows) == "table" then event.rows[index] else nil
		rows[index] = if type(row) == "string" then row else Config.Classes.Rows.Brawler
	end
	local spots = DungeonRules.squadSpots(rows)
	for index, id in members do
		addSquad(id, roles[id] or "attack", middle + Vector3.new(spots[index].x, 0, spots[index].z), -toPlayer)
	end
	startPolling()
end

-- Health moves with the events at once: a blow takes from a monster, a heal gives back.
local function moveHealth(id: string, change: number)
	local body = bodies[id]
	if not body or not body.foe then
		return
	end
	local maxHp = attribute(body.node, "MaxHp", 1)
	body.node:SetAttribute("Hp", math.clamp(attribute(body.node, "Hp", maxHp) + change, 0, maxHp))
end

local function onFallen(event: { [string]: any })
	local id = event.to
	if type(id) ~= "string" or type(event.drops) ~= "table" then
		return
	end
	local body = bodies[id]
	local at = ZombieFight.where(id)
	if body and body.foe and at then
		moveHealth(id, -math.huge)
		local drops: { any } = event.drops
		task.delay(P.PopDelay, function()
			safe("drops", function()
				popDrops(at + Vector3.new(0, body.actor.body.Size.Y, 0), drops)
			end)
		end)
	end
end

local function onEvents(events: { any })
	for _, event in events do
		safe("event " .. tostring(event.kind), function()
			local kind = event.kind
			if kind == "start" then
				onStart(event)
			elseif kind == "spawn" then
				addMonster(event)
			elseif kind == "status" then
				-- a Warded elite's shield: up (seconds above 0) or broken (0); its plate and bar show which
				local body = if type(event.to) == "string" then bodies[event.to] else nil
				if body and body.shielded and event.status == "warded" and type(event.seconds) == "number" then
					local up = event.seconds > 0
					body.node:SetAttribute("Warded", up)
					body.shielded(up)
				end
			elseif kind == "move" then
				-- a fighter walks: to the place the server says (flat from the middle), in the time it says
				local floor = centre
				if
					floor
					and type(event.from) == "string"
					and type(event.tx) == "number"
					and type(event.tz) == "number"
					and type(event.seconds) == "number"
				then
					ZombieFight.walk(
						event.from,
						Vector3.new(floor.X + event.tx, floor.Y, floor.Z + event.tz),
						event.seconds
					)
				end
			elseif kind == "wave" then
				pcall(UiDungeon.banner, event.waveKind, event.wave)
				SoundKit.play("fight.wave")
			elseif kind == "hit" then
				if type(event.to) == "string" and type(event.amount) == "number" then
					moveHealth(event.to, -event.amount)
				end
			elseif kind == "heal" then
				if type(event.to) == "string" and type(event.amount) == "number" then
					moveHealth(event.to, event.amount)
				end
			elseif kind == "fallen" then
				onFallen(event)
			elseif kind == "leave" then
				clearAll()
			end
		end)
	end
end

-- The monster slimes of the map a run is on start loading as it begins, so their meshes are there by the first wave. A
-- zone of the big world names its map in its numbers, and its guards may come from other maps.
local function prepareMap()
	local mapId = player:GetAttribute("DungeonMap")
	local zoneId = player:GetAttribute("DungeonZone")
	local zone = if type(zoneId) == "string" then (Config.World.Zones :: any)[zoneId] else nil
	local map = (D.Maps :: any)[if zone then zone.map else mapId]
	if map then
		local ids = {}
		for _, def in map.monsters do
			table.insert(ids, def.id)
		end
		for _, entry in if zone then zone.waves else {} do
			if entry.guard then
				table.insert(ids, entry.guard)
				-- (the monsters a guard's phases call, King Goo's court)
				local def = DungeonRules.defOf(zone.map, entry.guard)
				for _, phase in if def then def.phases or {} else {} do
					if phase.summon then
						table.insert(ids, phase.summon)
					end
				end
			end
		end
		MonsterLook.prepare(ids)
	end
end

function DungeonFight.start()
	ZombieFight.setDungeon(onEvents)
	for _, name in { "DungeonMap", "DungeonZone" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			safe("prepare", prepareMap)
		end)
	end
	safe("prepare", prepareMap)
end

return DungeonFight
