--!strict
-- The nodes a player breaks for the village's build materials (Config.Harvest; rules shared/Harvest; the owner,
-- 2026-12-01: "lúc đầu người chơi phải chạy ra ngoài chặt cây"). A node stands on the real ground out in its tier's own
-- region with a ProximityPrompt on an invisible post: hold it long enough and the tree leans, falls and leaves a stump,
-- the material goes into the player's save, and the tree grows back on the post after its own time.
-- The post never moves, so a node keeps its spot for the life of the server and the walk between them stays the one
-- tools/balance/material_road.luau balanced.
local AssetService = game:GetService("AssetService")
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
local S = H.Swing

local HarvestServer = {}

type Node = {
	tier: number,
	post: BasePart,
	holder: Model,
	foot: Vector3,
	standing: Model?, -- the tree, while one stands
	stump: Model?,
}

type Swing = { thread: thread?, tool: BasePart?, track: AnimationTrack }

local rng = Rng.new(os.time() + 7)
local folder: Folder
local remote: RemoteEvent
local nodeOf: { [ProximityPrompt]: Node } = {}
local swinging: { [Player]: Swing } = {}
local lastSaid: { [Player]: number } = {}
local toolOf: { [number]: BasePart } = {} -- one loaded mesh a tier, cloned into each hand

-- A part of a held tool: it hangs off the hand's weld and must not drag the character about or be hit by anything.
local function loose(p: BasePart)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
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

-- Stands this node's tree on its post, or tries again later while the library's meshes are still loading.
local function grow(node: Node)
	local def = H.Tiers[node.tier]
	local key = rng:pick(def.kit)
	local tree = PantryStages.place(node.holder, CFrame.new(node.foot), key, 0, 0, def.height, 99)
	if not tree then
		task.delay(10, function()
			if node.holder.Parent and not node.standing then
				grow(node)
			end
		end)
		return
	end
	tree.Name = "Standing"
	if node.stump then
		node.stump:Destroy()
		node.stump = nil
	end
	node.standing = tree
	local prompt = node.post:FindFirstChildWhichIsA("ProximityPrompt")
	if prompt then
		prompt.Enabled = true
	end
end

-- The tree tips over, slowly at first, and leaves its stump behind.
local function fell(node: Node, tree: Model)
	local def = H.Tiers[node.tier]
	local base = CFrame.new(node.foot)
	local offset = base:ToObjectSpace(tree:GetPivot())
	local steps = 14
	for step = 1, steps do
		local part = step / steps
		-- (it leans a little, then goes over: the fall accelerates as a real one does)
		tree:PivotTo(base * CFrame.Angles(math.rad(85) * part * part, 0, 0) * offset)
		task.wait(0.04)
	end
	tree:Destroy()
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
-- bare-handed rather than waits.
local function toolFor(tier: number): BasePart?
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
		built.Name = "HarvestTool"
		toolOf[tier] = built
		kept = built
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
	if root and root:IsA("BasePart") then
		local at = node.post.Position
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(at.X, root.Position.Y, at.Z))
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. S.Animation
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
		local weld = Instance.new("Weld")
		weld.Part0 = hand
		weld.Part1 = tool
		local grip = H.Tiers[node.tier].tool
		weld.C0 = CFrame.new(grip.grip[1], grip.grip[2], grip.grip[3])
			* CFrame.Angles(math.rad(grip.turn[1]), math.rad(grip.turn[2]), math.rad(grip.turn[3]))
		weld.Parent = tool
		tool.Parent = character
		s.tool = tool
	end
	s.thread = task.spawn(function()
		-- the swing is stretched to its share of the beat, so the blade lands on the beat and rests until the next one
		local swing = H.SwingSeconds * S.SwingShare
		while swinging[player] == s and character.Parent do
			track:Play(0.08)
			if track.Length > 0 then
				track:AdjustSpeed(track.Length / swing)
			end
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
	local def = H.Tiers[node.tier]
	local got, need = 0, nil :: number?
	local ok = PlayerData.update(player, function(farm: any)
		got, need = HarvestRules.chop(farm, node.tier, os.time())
	end)
	if not ok or got <= 0 then
		node.standing = tree
		if need then
			remote:FireClient(player, { need = need, at = node.post.Position })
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
		fell(node, tree)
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
