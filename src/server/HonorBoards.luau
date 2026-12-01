--!strict
-- The Market's two honour boards (the owner, 2026-12-01: "mỗi bảng highscore là một bảng riêng với thiết kế riêng"): his
-- Tripo models, cleaned in Blender and uploaded (Config.Highscores.Boards[].Asset), loaded here as DungeonPortal loads its
-- pieces, stood on the Market's ground at their Spot facing the fountain, each with a flat Screen part laid on its dark
-- panel for client/LeaderboardScreen to draw the scores on.
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)

local H = Config.Highscores

local HonorBoards = {}

local function place(entry: any, market: Instance)
	local ok, asset = pcall(function()
		return InsertService:LoadAsset(entry.Asset)
	end)
	local source: Instance? = if ok then (asset :: Instance):FindFirstChildWhichIsA("Model") or asset else nil
	if not source or not source:FindFirstChildWhichIsA("BasePart", true) then
		warn(Config.LogPrefix, "honour board", entry.Model, "did not load:", if ok then "no parts" else asset)
		return
	end
	local board = Instance.new("Model")
	board.Name = entry.Model
	for _, child in source:GetChildren() do
		child.Parent = board
	end
	(asset :: Instance):Destroy()
	for _, part in board:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanTouch = false
			local key = string.sub(part.Name, #entry.Model + 1)
			local body = if string.sub(part.Name, -4) == "Gold"
				then H.GoldMaterial
				else entry.BodyMaterial or H.BodyMaterial
			part.Material = (Enum.Material :: any)[entry.Materials and entry.Materials[key] or body]
			local hex = entry.Colours and entry.Colours[key]
			if hex then
				part.Color = Color3.fromHex(hex)
			end
			pcall(function()
				(part :: any).CollisionFidelity = Enum.CollisionFidelity.Box
			end)
		end
	end
	-- the pivot at the foot's middle, so the board stands on the ground at its spot
	local box, size = board:GetBoundingBox()
	board.WorldPivot = box * CFrame.new(0, -size.Y / 2, 0)

	local at = Layout.marketPoint(entry.Spot)
	local centre = Layout.marketFrame().Position
	-- shortcut: the saved Market still has the bush tools/map/build_market.luau no longer puts where the board stands; it
	-- goes here until the Market is rebuilt in the work place
	local surroundings = market:FindFirstChild("Surroundings")
	local decors: { Instance } = if surroundings then surroundings:GetChildren() else {}
	for _, decor in decors do
		if decor.Name == H.ReplacesDecor and decor:IsA("Model") then
			local p = decor:GetPivot().Position
			if Vector3.new(p.X - at.X, 0, p.Z - at.Z).Magnitude < H.ReplacesWithin then
				decor:Destroy()
			end
		end
	end
	-- its front (-Z) looks at the fountain
	local base = CFrame.lookAt(at, Vector3.new(centre.X, at.Y, centre.Z))
	board:PivotTo(base)

	local s = entry.Screen
	local screen = Instance.new("Part")
	screen.Name = Config.Market.ScreenName
	screen.Anchored = true
	screen.CanCollide = false
	screen.CanQuery = false
	screen.CanTouch = false
	screen.CastShadow = false
	screen.Transparency = 1
	screen.Size = Vector3.new(s.width, s.height, H.ScreenDepth)
	screen.CFrame = base * CFrame.new(s.x, s.y, s.z - H.ScreenDepth / 2)
	screen.Parent = board

	local F = H.Fill
	local lamp = Instance.new("Part")
	lamp.Name = "Fill"
	lamp.Anchored = true
	lamp.CanCollide = false
	lamp.CanQuery = false
	lamp.CanTouch = false
	lamp.Transparency = 1
	lamp.Size = Vector3.new(0.2, 0.2, 0.2)
	lamp.CFrame =
		CFrame.lookAt((base * CFrame.new(0, F.Up, -F.Out)).Position, (base * CFrame.new(0, F.AimUp, 0)).Position)
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Angle = F.Angle
	light.Range = F.Range
	light.Brightness = F.Brightness
	light.Color = Color3.fromHex(F.Colour)
	light.Shadows = false
	light.Parent = lamp
	lamp.Parent = board

	-- streamed in whole: piece by piece a phone would show half a board
	board.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	board.Parent = market
	print(Config.LogPrefix, "honour board", entry.Model, "placed in the Market")
end

function HonorBoards.start()
	task.spawn(function()
		local map = workspace:WaitForChild("Map", 30)
		local market = if map then map:WaitForChild(Config.Market.Model, 30) else nil
		if not market then
			warn(Config.LogPrefix, "honour boards: no Market to stand in")
			return
		end
		for _, entry in H.Boards do
			if entry.Asset ~= 0 then
				place(entry, market)
			end
		end
	end)
end

return HonorBoards
