--!strict
-- The nodes a player breaks for the village's build materials (Config.Harvest; rules shared/Harvest; the owner,
-- 2026-12-01: "lúc đầu người chơi phải chạy ra ngoài chặt cây"). A node stands on the real ground out in its tier's own
-- region with a ProximityPrompt on an invisible post: hold it long enough and the tree leans, falls and leaves a stump,
-- the material goes into the player's save, and the tree grows back on the post after its own time.
-- The post never moves, so a node keeps its spot for the life of the server and the walk between them stays the one
-- tools/balance/material_road.luau balanced.
local AssetService = game:GetService("AssetService")
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local HarvestRules = require(ReplicatedStorage.Shared.Harvest)
local Rng = require(ReplicatedStorage.Shared.Rng)
local WorldPlan = require(ReplicatedStorage.Shared.WorldPlan)
local LibraryKit = require(script.Parent.LibraryKit)
local PantryStages = require(script.Parent.PantryStages)
local PlayerData = require(script.Parent.PlayerData)

local H = Config.Harvest

local HarvestServer = {}

type Node = {
	tier: number,
	post: BasePart,
	holder: Model,
	foot: Vector3,
	standing: Model?, -- the tree, while one stands
	stump: Model?,
}

type Swing = { thread: thread?, tool: Tool?, track: AnimationTrack }

local rng = Rng.new(os.time() + 7)
local folder: Folder
local remote: RemoteEvent
local nodeOf: { [ProximityPrompt]: Node } = {}
local swinging: { [Player]: Swing } = {}
local lastSaid: { [Player]: number } = {}
local toolOf: { [number]: Tool } = {} -- one built tool a tier, cloned into each hand
local depositOf: { [number]: Model } = {} -- one loaded deposit a mined tier, cloned onto each of its nodes

-- A part of a held tool: it hangs off the hand's weld and must not drag the character about or be hit by anything.
local function loose(p: BasePart)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
end

-- A number somewhere in [lo, hi].
local function span(lo: number, hi: number): number
	return lo + rng:next() * (hi - lo)
end

-- Which way a node goes when it is struck from `from`: away from it, flat along the ground.
local function awayFrom(node: Node, from: Vector3): Vector3
	local out = node.foot - from
	out = Vector3.new(out.X, 0, out.Z)
	return if out.Magnitude < 0.5 then Vector3.new(0, 0, 1) else out.Unit
end

-- The real ground under a world point, or nil where nothing a node may stand on is (the rule the packs and the chests
-- use: terrain, not water, not a cliff).
local function ground(x: number, z: number): Vector3?
	local ignore: { Instance } = { folder }
	for _, player in game:GetService("Players"):GetPlayers() do
		local character = player.Character
		if character then
			table.insert(ignore, character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(Vector3.new(x, 2000, z), Vector3.new(0, -4000, 0), params)
	if not hit or hit.Instance ~= workspace.Terrain then
		return nil
	end
	-- not the sea, not a cliff, and not the beach: a lone tree on bare sand at the water's edge reads as a mistake
	if hit.Material == Enum.Material.Water or hit.Material == Enum.Material.Sand then
		return nil
	end
	if hit.Normal.Y < Config.World.Packs.MinNormalY then
		return nil
	end
	return hit.Position
end

-- What is left on the post while the node grows back: the stump of the tree, the vein worn down into the ground.
local function stumpOn(node: Node)
	local def = H.Tiers[node.tier]
	local stump = PantryStages.place(node.holder, CFrame.new(node.foot), def.stump, 0, 0, def.stumpHeight, 99)
	if stump then
		stump.Name = "Stump"
		for _, d in stump:GetDescendants() do
			if d:IsA("BasePart") then
				d.CastShadow = false
			end
		end
		node.stump = stump
	end
end

-- The Blender deposit a mined tier stands as (Config.Harvest.Deposits), or nil for a tier that stands as one kit model
-- and falls over instead (the timber tree).
local function depositDef(tier: number): any
	return (H.Deposits :: any)[H.Tiers[tier].item]
end

-- A mined node's deposit: the tier's own uploaded model, loaded from Roblox the first time one is asked for and cloned
-- onto every node of that tier, turned its own way. Its chunks are loose meshes on purpose, so breaking the node can
-- throw them (the owner, 2026-12-02: "dựng nhiều khối nhỏ riêng biệt, sau đó ghép chúng lại thành một khối quặng lớn"),
-- and each is painted by the end of its name so a player tells the four deposits apart.
local function deposit(node: Node): Model?
	local def = H.Tiers[node.tier]
	local dep = depositDef(node.tier)
	local kept = depositOf[node.tier]
	if not kept then
		local ok, asset = pcall(function()
			return InsertService:LoadAsset(dep.Asset)
		end)
		local loaded = asset :: Instance
		local source = if ok then loaded:FindFirstChildWhichIsA("Model") else nil
		if not source or not source:FindFirstChildWhichIsA("BasePart", true) then
			warn(Config.LogPrefix, "harvest: deposit", def.item, "did not load:", if ok then "no parts" else asset)
			return nil
		end
		local built = source :: Model
		built.Parent = nil
		loaded:Destroy()
		for _, part in built:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanTouch = false
				part.CanCollide = true
				-- the piece's own paint where it has one (OreCopper2_Vein -> Vein), the deposit's where it has not
				local slot = string.match(part.Name, "_(%a+)$")
				local paint = if slot then dep.Pieces[slot] else nil
				part.Material = (Enum.Material :: any)[if paint then paint.Material else dep.Material]
				part.Color = Color3.fromHex(if paint then paint.Colour else dep.Colour)
				-- a chunk's shadow is not worth its cost on a phone; the core casts one
				part.CastShadow = string.sub(part.Name, -5) == "_Core"
				pcall(function()
					(part :: any).CollisionFidelity = Enum.CollisionFidelity.Box
				end)
			end
		end
		-- at the height the tier is balanced for, pivoted at the foot's middle so a clone stands on the ground
		local _, grown = built:GetBoundingBox()
		built:ScaleTo(built:GetScale() * (def.height / grown.Y))
		local box, size = built:GetBoundingBox()
		built.PrimaryPart = nil
		built.WorldPivot = box * CFrame.new(0, -size.Y / 2, 0)
		depositOf[node.tier] = built
		kept = built
	end
	local model = kept:Clone()
	model:PivotTo(CFrame.new(node.foot) * CFrame.Angles(0, span(0, math.pi * 2), 0))
	model.Parent = node.holder
	return model
end

-- Stands this node on its post, or tries again later while the deposit or the library's meshes are still loading.
local function grow(node: Node)
	local def = H.Tiers[node.tier]
	local standing = if depositDef(node.tier)
		then deposit(node)
		else PantryStages.place(node.holder, CFrame.new(node.foot), rng:pick(def.kit), 0, 0, def.height, 99)
	if not standing then
		task.delay(10, function()
			if node.holder.Parent and not node.standing then
				grow(node)
			end
		end)
		return
	end
	-- a kit node the tier repaints (the timber tree's bark): the library's overlay texture goes, the paint stays
	local paint = (H.Paints :: any)[def.item]
	if paint then
		for _, part in standing:GetDescendants() do
			if part:IsA("BasePart") then
				local overlay = part:FindFirstChildWhichIsA("SurfaceAppearance")
				if overlay then
					overlay:Destroy()
				end
				part.Color = Color3.fromHex(paint.Colour)
				part.Material = (Enum.Material :: any)[paint.Material]
			end
		end
	end
	standing.Name = "Standing"
	-- its pivot at its own foot, so a kick and a fall turn it about the ground the way a real one turns
	standing.PrimaryPart = nil
	standing.WorldPivot = CFrame.new(node.foot)
	if node.stump then
		node.stump:Destroy()
		node.stump = nil
	end
	node.standing = standing
	node.holder:SetAttribute("Ready", true)
	local prompt = node.post:FindFirstChildWhichIsA("ProximityPrompt")
	if prompt then
		prompt.Enabled = true
	end
end

-- The kick one landed blow gives what stands: over a little away from the player, back past where it stood, and still.
-- The angle is worked out from KickStuds at the TOP of it, so a 12 m tree and a 2 m boulder move the same hand's width
-- (the owner, 2026-12-02: the chopping "còn quá thô").
local function jolt(node: Node, away: Vector3)
	local standing = node.standing
	if not standing then
		return
	end
	local def = H.Tiers[node.tier]
	local base = CFrame.new(node.foot)
	local axis = Vector3.new(away.Z, 0, -away.X)
	local full = math.atan(H.Hit.KickStuds / def.height)
	local steps = { 1, 0.3, -0.35, -0.1, 0 }
	for _, part in steps do
		if node.standing ~= standing or not standing.Parent then
			return
		end
		standing:PivotTo(base * CFrame.fromAxisAngle(axis, full * part))
		task.wait(H.Hit.Seconds / #steps)
	end
end

-- The tree goes over away from the player and leaves its stump behind: it creaks back on itself, goes over faster and
-- faster, bounces once where it lands and settles (Config.Harvest.Fall).
local function fell(node: Node, tree: Model, away: Vector3)
	local F = H.Fall
	local base = CFrame.new(node.foot)
	local axis = Vector3.new(away.Z, 0, -away.X)
	-- `bend` under 1 slows as it goes, over 1 speeds up
	local function turn(seconds: number, from: number, to: number, bend: number)
		local steps = math.max(1, math.floor(seconds * 60))
		for step = 1, steps do
			if not tree.Parent then
				return
			end
			local part = (step / steps) ^ bend
			tree:PivotTo(base * CFrame.fromAxisAngle(axis, math.rad(from + (to - from) * part)))
			task.wait(1 / 60)
		end
	end
	turn(F.CreakSeconds, 0, -F.CreakDegrees, 0.5)
	turn(F.OverSeconds, -F.CreakDegrees, F.OverDegrees, 2.2)
	turn(F.BounceSeconds * 0.45, F.OverDegrees, F.OverDegrees - F.BounceDegrees, 0.6)
	turn(F.BounceSeconds * 0.55, F.OverDegrees - F.BounceDegrees, F.OverDegrees, 1.4)
	tree:Destroy()
	stumpOn(node)
end

-- A mined node bursts: every chunk of the deposit is cut free of the ground, thrown out and up from the middle of it,
-- spun, and faded where it lands (the owner, 2026-12-02: "khi khối quặng bị phá vỡ chúng sẽ nổ tung văng làm nhiều
-- mảnh ra xung quanh").
local function shatter(node: Node, pile: Model)
	local def = H.Tiers[node.tier]
	local B = H.Shatter
	-- (off the node, so what has been thrown is no longer part of what grows back on it)
	pile.Parent = folder
	local middle = node.foot + Vector3.new(0, def.height * 0.3, 0)
	local function spin(): number
		local turn = span(B.SpinRadians[1], B.SpinRadians[2])
		return if rng:next() < 0.5 then -turn else turn
	end
	local pieces: { BasePart } = {}
	for _, d in pile:GetDescendants() do
		if d:IsA("BasePart") then
			local out = d.Position - middle
			out = Vector3.new(out.X, 0, out.Z)
			out = if out.Magnitude < 0.2 then Vector3.new(span(-1, 1), 0, span(-1, 1)).Unit else out.Unit
			d.Anchored = false
			d.CanTouch = false
			d.CastShadow = false
			-- the weight of real rock, so a piece tumbles and knocks against the others rather than drifting
			d.Massless = false
			d.CanCollide = true
			d.CustomPhysicalProperties = PhysicalProperties.new(B.Density, B.Friction, B.Elasticity, 1, 1)
			d.AssemblyLinearVelocity = out * span(B.OutStuds[1], B.OutStuds[2])
				+ Vector3.new(0, span(B.UpStuds[1], B.UpStuds[2]), 0)
			d.AssemblyAngularVelocity = Vector3.new(spin(), spin(), spin())
			table.insert(pieces, d)
		end
	end
	stumpOn(node)
	task.delay(B.LifeSeconds, function()
		local steps = math.max(1, math.floor(B.FadeSeconds * 20))
		for step = 1, steps do
			for _, p in pieces do
				if p.Parent then
					p.Transparency = step / steps
				end
			end
			task.wait(B.FadeSeconds / steps)
		end
		pile:Destroy()
	end)
end

-- A tool the library holds as a model of several meshes (the pickaxe, from the owner's Polyfork pack): its parts are
-- welded into the biggest of them, and that one part is what the hand then holds.
local function fromKit(key: string, lengthStuds: number): BasePart?
	local src = LibraryKit.find(key)
	if not src or not src:IsA("Model") then
		return nil
	end
	local model = src:Clone() :: Model
	local _, size = model:GetBoundingBox()
	model:ScaleTo(model:GetScale() * (lengthStuds / math.max(size.X, size.Y, size.Z)))
	local parts: { BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	local root = parts[1]
	for _, p in parts do
		if p.Size.Magnitude > root.Size.Magnitude then
			root = p
		end
	end
	if not root then
		model:Destroy()
		return nil
	end
	for _, p in parts do
		if p ~= root then
			local weld = Instance.new("Weld")
			weld.Part0 = root
			weld.Part1 = p
			weld.C0 = root.CFrame:ToObjectSpace(p.CFrame)
			weld.Parent = p
			p.Parent = root
		end
	end
	root.Parent = nil
	model:Destroy()
	return root
end

-- The tier's tool, loaded from Roblox the first time one is asked for. nil while it loads: then the player swings
-- bare-handed rather than waits. It is a real Tool: the engine seats its Handle on the hand's grip attachment and the
-- avatar's own hold pose takes over, which a part welded to the hand never did (the owner, 2026-12-02: "vị trí cầm
-- dụng cụ bị sai, tư thế cầm cũng sai").
local function toolFor(tier: number): Tool?
	local def = H.Tiers[tier].tool
	local kept = toolOf[tier]
	if not kept then
		local built: BasePart? = nil
		if def.mesh ~= 0 then
			local ok, made = pcall(function()
				return AssetService:CreateMeshPartAsync(Content.fromAssetId(def.mesh))
			end)
			if ok and made then
				local part = made :: MeshPart
				local longest = math.max(part.Size.X, part.Size.Y, part.Size.Z)
				part.Size = part.Size * (def.lengthStuds / longest)
				part.TextureID = def.texture
				built = part
			end
		elseif def.kit ~= "" then
			built = fromKit(def.kit, def.lengthStuds)
		end
		if not built then
			return nil
		end
		for _, p in built:GetDescendants() do
			if p:IsA("BasePart") then
				loose(p)
			end
		end
		loose(built)
		built.Name = "Handle"
		local tool = Instance.new("Tool")
		tool.Name = "HarvestTool"
		tool.RequiresHandle = true
		tool.CanBeDropped = false
		tool.ManualActivationOnly = true
		tool.Grip = CFrame.new(def.grip[1], def.grip[2], def.grip[3])
			* CFrame.Angles(math.rad(def.turn[1]), math.rad(def.turn[2]), math.rad(def.turn[3]))
		built.Parent = tool
		toolOf[tier] = tool
		kept = tool
	end
	return kept:Clone()
end

-- Puts the tool down and stops the swing.
local function drop(player: Player)
	local s = swinging[player]
	if not s then
		return
	end
	swinging[player] = nil
	if s.thread then
		task.cancel(s.thread)
	end
	s.track:Stop(0.15)
	if s.tool then
		s.tool:Destroy()
	end
end

-- The player takes the tier's tool in hand and starts swinging at the node they are holding.
local function startSwing(player: Player, node: Node)
	drop(player)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	local hand = if character then character:FindFirstChild("RightHand") else nil
	if not character or not animator or not hand or not hand:IsA("BasePart") then
		return
	end
	-- the axe has to land in the tree, so the player is turned to face it once as the first swing begins
	local root = character:FindFirstChild("HumanoidRootPart")
	local from = node.post.Position - Vector3.new(0, 0, 5)
	if root and root:IsA("BasePart") then
		local at = node.post.Position
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(at.X, root.Position.Y, at.Z))
		from = root.Position
	end
	local away = awayFrom(node, from)
	local sw = (H.Swing :: any)[H.Tiers[node.tier].tool.swing]
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. sw.Animation
	local ok, track = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if not ok or not track then
		return
	end
	local s: Swing = { track = track }
	swinging[player] = s
	local tool = toolFor(node.tier)
	-- (the mesh may have taken a moment to load; the player can have let go by then)
	if tool and swinging[player] ~= s then
		tool:Destroy()
		return
	end
	if tool then
		-- (a Tool parented straight to the character is equipped without ever passing through the backpack)
		tool.Parent = character
		s.tool = tool
	end
	s.thread = task.spawn(function()
		-- One stroke a beat: the window [From, From + Cycle] of the clip is stretched over the beat, and the beat
		-- starts it again from the top. The window begins and ends on the same pose, so the restart does not show.
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		track:Play(0.12)
		track:AdjustSpeed(sw.Cycle / H.SwingSeconds)
		local land = H.SwingSeconds * sw.Land
		while swinging[player] == s and character.Parent do
			track.TimePosition = sw.From
			-- the blade reaches the wood partway through the stroke, so the node takes its kick there: the same instant
			-- the client's chop sound and chip burst are on
			task.delay(land, function()
				if swinging[player] == s then
					jolt(node, away)
				end
			end)
			task.wait(H.SwingSeconds)
		end
		-- (the character was rebuilt under us)
		if swinging[player] == s then
			swinging[player] = nil
		end
	end)
end

local function use(node: Node, player: Player)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - node.post.Position).Magnitude > H.PromptRangeStuds + 6 then
		return
	end
	drop(player)
	local tree = node.standing
	if not tree then
		return
	end
	-- (taken before the save is touched, so two players holding the same tree cannot both fell it)
	node.standing = nil
	node.holder:SetAttribute("Ready", false)
	local away = awayFrom(node, root.Position)
	local def = H.Tiers[node.tier]
	local got, why = 0, nil :: string?
	local ok = PlayerData.update(player, function(farm: any)
		got, why = HarvestRules.chop(farm, node.tier, os.time())
	end)
	if not ok or got <= 0 then
		node.standing = tree
		node.holder:SetAttribute("Ready", true)
		if why then
			remote:FireClient(player, { why = why, at = node.post.Position })
		end
		return
	end
	local prompt = node.post:FindFirstChildWhichIsA("ProximityPrompt")
	if prompt then
		prompt.Enabled = false
	end
	PlayerData.markKeyMoment(player, "gathered " .. def.item)
	remote:FireClient(player, { item = def.item, count = got, at = node.post.Position })
	print(Config.LogPrefix, "harvest:", player.Name, "took", got, def.item)
	task.spawn(function()
		if depositDef(node.tier) then
			shatter(node, tree)
		else
			fell(node, tree, away)
		end
		task.wait(def.respawnSeconds)
		if node.holder.Parent then
			grow(node)
		end
	end)
end

-- One node of `tier` on the ground at this plan point.
local function make(tier: number, px: number, pz: number, foot: Vector3)
	local def = H.Tiers[tier]
	local holder = Instance.new("Model")
	holder.Name = "Node_" .. def.item .. "_" .. math.floor(px) .. "_" .. math.floor(pz)
	holder.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	-- what the map reads off a node: which material it gives, where it stands and whether anything stands there now
	-- (the owner, 2026-12-02: "hiển thị vị trí trên bản đồ để dễ tìm kiếm hơn")
	holder:SetAttribute("Item", def.item)
	holder:SetAttribute("Spot", foot)
	holder:SetAttribute("Ready", false)
	local post = Instance.new("Part")
	post.Name = "Post"
	post.Size = Vector3.new(2, 6, 2)
	post.CFrame = CFrame.new(foot + Vector3.new(0, 3, 0))
	post.Transparency = 1
	post.Anchored = true
	post.CanCollide = false
	post.CanQuery = false
	post.CanTouch = false
	post.Parent = holder
	holder.PrimaryPart = post
	local node: Node = { tier = tier, post = post, holder = holder, foot = foot, standing = nil, stump = nil }
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HarvestPrompt"
	prompt.ActionText = def.action
	prompt.ObjectText = def.object
	prompt.HoldDuration = HarvestRules.holdSeconds(tier)
	prompt.MaxActivationDistance = H.PromptRangeStuds
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = post
	nodeOf[prompt] = node
	prompt.Triggered:Connect(function(player: Player)
		use(node, player)
	end)
	holder.Parent = folder
	grow(node)
end

function HarvestServer.start()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		local made = Instance.new("Folder")
		made.Name = "Remotes"
		made.Parent = ReplicatedStorage
		remotes = made
	end
	local found = (remotes :: Instance):FindFirstChild(H.Remote)
	if not found then
		local made = Instance.new("RemoteEvent")
		made.Name = H.Remote
		made.Parent = remotes
		found = made
	end
	remote = found :: RemoteEvent
	folder = Instance.new("Folder")
	folder.Name = H.Folder
	folder.Parent = workspace
	-- The tool and the swing while a player holds a node's prompt. Only the client is told a prompt is being held
	-- (ProximityPromptService's hold events never reach the server), so it says so here and the server does the rest:
	-- it turns the arm itself, which every player in the world then sees. What the client says is only "I am holding":
	-- the server finds the node, so a faked message can do no more than swing an axe at nothing.
	remote.OnServerEvent:Connect(function(player: Player, holding: any)
		-- (stopping is never held back: a tap begins and ends the hold in the same instant, and an arm left swinging
		-- would never come down)
		if holding ~= true then
			drop(player)
			return
		end
		local now = os.clock()
		if now - (lastSaid[player] or 0) < 0.2 then
			return
		end
		lastSaid[player] = now
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if not root or not root:IsA("BasePart") then
			return
		end
		for prompt, node in nodeOf do
			if
				prompt.Enabled
				and node.standing
				and (root.Position - node.post.Position).Magnitude <= H.PromptRangeStuds + 6
			then
				startSwing(player, node)
				return
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		drop(player)
		lastSaid[player] = nil
	end)
	task.spawn(function()
		for tier, def in H.Tiers do
			if #def.kit == 0 then
				continue -- (the tiers whose nodes are not modelled yet)
			end
			local taken: { { number } } = {}
			for _ = 1, def.nodes do
				local px, pz = HarvestRules.spot(rng, tier, taken, function(x: number, z: number): boolean
					local wx, wz = WorldPlan.world(x, z)
					return ground(wx, wz) ~= nil
				end)
				if px and pz then
					local wx, wz = WorldPlan.world(px, pz)
					local foot = ground(wx, wz)
					if foot then
						table.insert(taken, { px, pz })
						make(tier, px, pz, foot)
					end
				end
			end
			print(Config.LogPrefix, "harvest:", #taken, def.item, "nodes of", def.nodes, "stand")
		end
	end)
end

return HarvestServer
