--!strict
-- The pasture's three paddocks as the player meets them (Config.Pens; rules shared/Pens; the owner, 2026-12-01: "trong
-- làng còn có 3 khu farm plot có thể dùng để chăn nuôi gia súc, sẽ có sản phẩm là thịt có thể dùng để nấu ăn"). Each
-- paddock has a post at its gate with a ProximityPrompt: the plot's owner buys the paddock there once with coins, and
-- from then on walks back to take the meat that has gathered. The meat goes straight into the storehouse, where the
-- kitchen's carriers fetch it like any other raw food.
--
-- The animals stand in the paddock (the Polyfork models of Config.Pens, placed at their real height) and are built the
-- first time the paddock is seen stocked; each player's own client walks them about (client/PenAnimals). They live in the plot's own "Pens" folder, not in the village layer, which is
-- thrown away and rebuilt whenever the village's level moves on.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PenRules = require(ReplicatedStorage.Shared.Pens)
local PantryStages = require(script.Parent.PantryStages)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)

local C = Config.Pens
local M = 2.86 -- studs a metre

local PensServer = {}

type Pen = {
	index: number,
	plot: number,
	model: Model,
	post: BasePart,
	prompt: ProximityPrompt,
	frame: CFrame,
	middle: Vector2, -- where the animals stand, in the village's frame
	stocked: boolean,
	level: number,
}
local pens: { Pen } = {}
local running = false

-- 1,234,567
local function money(amount: number): string
	local text = string.format("%d", math.floor(amount))
	local more = 1
	while more > 0 do
		text, more = string.gsub(text, "^(%-?%d+)(%d%d%d)", "%1,%2")
	end
	return text
end

-- The animals of a paddock that has just been bought, spread round its middle and each turned its own way.
local function stock(pen: Pen)
	local def = C.Pens[pen.index]
	local P = Config.VillagePlan
	local width, z0 = (P.Pasture[2] - P.Pasture[1]) / P.Paddocks, P.Pasture[3]
	for k = 1, def.animals do
		local turn = (k / def.animals) * math.pi * 2
		-- (a ring small enough that even a cow, 6.7 studs long, keeps clear of the paddock's 28-stud-wide fences)
		local reach = 5 + (k % 2) * 3
		local model = PantryStages.place(
			pen.model,
			pen.frame,
			def.kit,
			pen.middle.X + math.cos(turn) * reach,
			pen.middle.Y + math.sin(turn) * reach,
			def.height * M,
			99
		)
		if not model then
			return -- (the kit's meshes are not up yet: nothing stands rather than something wrong)
		end
		model:PivotTo(model:GetPivot() * CFrame.Angles(0, turn, 0))
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = false, false, false, false
			end
		end
		-- client/PenAnimals walks it about: the ground its pivot may stand on, a box in the paddock's frame from the
		-- front fence to the hay and the trough, shrunk by the animal's own reach so no part of it crosses a fence
		local box, size = model:GetBoundingBox()
		local off = model:GetPivot().Position - box.Position
		local body = math.max(size.X, size.Z) / 2 + Vector2.new(off.X, off.Z).Magnitude
		model:SetAttribute("Animal", def.animal)
		model:SetAttribute(
			"Pen",
			pen.frame * CFrame.new(pen.middle.X, 0, z0 + (C.FenceGapStuds + C.WanderDepthStuds) / 2)
		)
		model:SetAttribute("HalfX", math.max(0, width / 2 - C.FenceGapStuds - body))
		model:SetAttribute("HalfZ", math.max(0, (C.WanderDepthStuds - C.FenceGapStuds) / 2 - body))
		-- (whole or not at all: a part streamed in on its own would stand where the server left it)
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		CollectionService:AddTag(model, "PenAnimal")
	end
	pen.stocked = true
end

-- What the gate's prompt says now, from the owner's saved farm (nil: the plot has no owner loaded).
local function sign(pen: Pen): (string, boolean)
	local def = C.Pens[pen.index]
	local owner = Plots.ownerOf(pen.plot)
	local farm = if owner then PlayerData.get(owner) else nil
	if not farm or pen.level < Config.VillagePlan.FarmSteps.Pasture then
		return "", false -- (no owner loaded, or the pasture itself is not built yet)
	end
	if pen.level < def.villageLevel then
		return `Needs village level {def.villageLevel}`, false
	end
	if (farm.pens[pen.index] or 0) <= 0 then
		return `Buy - {money(def.price)}`, farm.coins >= def.price
	end
	if not pen.stocked then
		stock(pen)
	end
	local waiting = PenRules.ready(farm, pen.index, os.time())
	if waiting <= 0 then
		return "Growing", false
	end
	local kind = (Config.Food.Kinds :: any)[def.meat]
	return `Collect {waiting} {kind.name}`, true
end

-- (a prompt the player cannot act on still reads: it says what the paddock is waiting for, and pressing it does
-- nothing, because the rules refuse it)
local function refresh(pen: Pen)
	local text, canDo = sign(pen)
	pen.prompt.ActionText = text
	pen.prompt.Enabled = text ~= ""
	pen.prompt.HoldDuration = if canDo then 0.3 else 0
end

local function use(pen: Pen, player: Player)
	if Plots.ownerOf(pen.plot) ~= player then
		return
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - pen.post.Position).Magnitude > C.PromptRangeStuds + 6 then
		return
	end
	local def = C.Pens[pen.index]
	local bought, took, why = false, 0, nil :: string?
	PlayerData.update(player, function(farm: any)
		local now = os.time()
		if (farm.pens[pen.index] or 0) <= 0 then
			bought, why = PenRules.buy(farm, pen.index, now)
		else
			took = PenRules.collect(farm, pen.index, now)
		end
	end)
	if bought then
		PlayerData.markKeyMoment(player, "bought a paddock")
		print(Config.LogPrefix, "pens:", player.Name, "bought the", def.animal, "paddock for", def.price)
	elseif why then
		print(Config.LogPrefix, "pens:", player.Name, "cannot buy the", def.animal, "paddock:", why)
	elseif took > 0 then
		print(Config.LogPrefix, "pens:", player.Name, "took", took, def.meat)
	end
	refresh(pen)
end

-- Every paddock of one plot's pasture, into `parent`. The returned function tells them the village's level: below the
-- pasture's own step there is nothing to stand at, and a paddock below its level only says what it is waiting for.
function PensServer.attach(parent: Instance, plot: number, frame: CFrame): (number) -> ()
	local P = Config.VillagePlan
	local x0, x1, z0 = P.Pasture[1], P.Pasture[2], P.Pasture[3]
	local width = (x1 - x0) / P.Paddocks
	local made: { Pen } = {}
	for index = 1, math.min(#C.Pens, P.Paddocks) do
		local def = C.Pens[index]
		local xc = x0 + (index - 0.5) * width
		local model = Instance.new("Model")
		model.Name = "Pen_" .. def.animal
		local post = Instance.new("Part")
		post.Name = "Gate"
		post.Size = Vector3.new(1, 5, 1)
		post.CFrame = frame * CFrame.new(xc, 2.5, z0 + 3)
		post.Transparency = 1
		post.Anchored = true
		post.CanCollide = false
		post.CanQuery = false
		post.CanTouch = false
		post.Parent = model
		model.PrimaryPart = post
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PenPrompt"
		prompt.ObjectText = def.animal .. " Pen"
		prompt.ActionText = ""
		prompt.Enabled = false
		prompt.MaxActivationDistance = C.PromptRangeStuds
		prompt.RequiresLineOfSight = false
		prompt.Parent = post
		model.Parent = parent
		local pen: Pen = {
			index = index,
			plot = plot,
			model = model,
			post = post,
			prompt = prompt,
			frame = frame,
			-- the near strip, between the gate and the brook (z -103..-97 of the village plan), where the paddock's
			-- hay and water trough stand: the far half is the brook and the shelters, and an animal in the water
			-- reads as a mistake
			middle = Vector2.new(xc, z0 + 16),
			stocked = false,
			level = 0,
		}
		prompt.Triggered:Connect(function(player: Player)
			use(pen, player)
		end)
		table.insert(pens, pen)
		table.insert(made, pen)
	end
	if not running then
		running = true
		task.spawn(function()
			while true do
				task.wait(C.RefreshSeconds)
				for at = #pens, 1, -1 do
					if not pens[at].model.Parent then
						table.remove(pens, at)
					else
						refresh(pens[at])
					end
				end
			end
		end)
	end
	return function(level: number)
		for _, pen in made do
			pen.level = level
			refresh(pen)
		end
	end
end

return PensServer
