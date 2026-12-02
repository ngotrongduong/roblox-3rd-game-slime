--!strict
-- The Inn's wanderers as the player meets them (rules shared/Wanderers, numbers Config.Inn). One loop looks at every
-- player: when the hour's guests have not been rolled, it rolls them into the save (PlayerData.update only then: it
-- always marks the save dirty), and it publishes the guests that are at the bar in `Villages/<id>/Guests` (a folder
-- apart: `Slimes` is the player's own slimes). A guest is a Configuration named by its seat, its attributes Slot, Hour,
-- Id, Level, Attack, Defence, Speed, Hp, Colour, Material, DualId, SecretId ("" when the appearance is not that one),
-- Kind ("none" / "dual" / "material" / "secret"), Price (Recruit Tokens), Trait, At (its seat's top in the world) and
-- Facing (the way it looks); the folder's attributes Hour,
-- LeavesAt and NextAt are server time. The folder is empty between the guests' leaving and the next hour.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local FarmState = require(ReplicatedStorage.Shared.FarmState)
local Layout = require(ReplicatedStorage.Shared.Layout)
local Stats = require(ReplicatedStorage.Shared.Stats)
local Wanderers = require(ReplicatedStorage.Shared.Wanderers)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Village = require(script.Parent.Village)
local VillageCivic = require(script.Parent.VillageCivic)

local C = Config.Inn

local Inn = {}

-- Where seat `slot` of the bar of era `era` is on plot `plot` (the plot's own frame, as the village layer is built in):
-- the seat's top and the way its guest looks; nil when the era has no such seat.
function Inn.seat(plot: number, era: number, slot: number): (Vector3?, Vector3?)
	local seat = C.Seats[era] and C.Seats[era][slot]
	if not seat then
		return nil, nil
	end
	local bar = VillageCivic.bar(Layout.plotFrame(plot) * CFrame.new(0, Config.Map.GroundY or 2, 0))
	local face = math.rad(seat[4])
	return bar:PointToWorldSpace(Vector3.new(seat[1], seat[2], seat[3]) * C.Scale),
		bar:VectorToWorldSpace(Vector3.new(math.sin(face), 0, math.cos(face)))
end

local function villageOf(plot: number): Instance?
	local map = workspace:FindFirstChild("Map")
	local plotModel = map and map:FindFirstChild("Plot" .. plot)
	return plotModel and plotModel:FindFirstChild("Village")
end

-- The era of the bar standing on the plot (VillageCivic marks it on the village layer), else the save's: the guests sit
-- on the seats that are there, even while the layer is behind or ahead of the save (an upgrade's reveal, a debug level).
local function builtEra(plot: number?, farm: any): number
	local village = if plot then villageOf(plot) else nil
	local stage = village and village:FindFirstChild("VillageStage")
	local era = stage and stage:GetAttribute("InnEra")
	if type(era) == "number" then
		return era
	end
	return Wanderers.era(FarmState.villageLevel(farm.areas))
end

-- The player's Inn's era now (0: not built).
function Inn.eraOf(player: Player): number
	local farm = PlayerData.get(player)
	return if farm then builtEra(Plots.of(player), farm) else 0
end

local function guestsFolder(root: Folder): Folder
	local folder = root:FindFirstChild("Guests")
	if folder and folder:IsA("Folder") then
		return folder
	end
	local made = Instance.new("Folder")
	made.Name = "Guests"
	made.Parent = root
	return made
end

local function publish(root: Folder, farm: any, now: number, plot: number)
	local folder = guestsFolder(root)
	local guests = Wanderers.guests(farm, now)
	local era = builtEra(plot, farm)
	local open = {}
	for _, guest in guests do
		if not guest.taken then
			table.insert(open, guest.slot)
		end
	end
	-- What the folder shows now, kept on the folder itself (a weak table keyed by an Instance loses it: the Lua
	-- wrapper is collected while the Instance lives), so a look that changes nothing touches nothing. (The era moves
	-- the seats.)
	local key = `{farm.inn.hour}|{era}|{table.concat(open, ",")}`
	if folder:GetAttribute("Shown") == key then
		return
	end
	folder:SetAttribute("Shown", key)
	folder:ClearAllChildren()
	folder:SetAttribute("Hour", farm.inn.hour)
	folder:SetAttribute("LeavesAt", Wanderers.leavesAt(now))
	folder:SetAttribute("NextAt", Wanderers.nextAt(now))
	for _, guest in guests do
		local at, facing = Inn.seat(plot, era, guest.slot)
		if not guest.taken and at and facing then
			local slime = guest.slime
			local design = slime.appearanceMutation
			local id = design.definitionId or ""
			local entry = Instance.new("Configuration")
			entry.Name = tostring(guest.slot)
			entry:SetAttribute("Slot", guest.slot)
			entry:SetAttribute("Hour", farm.inn.hour)
			entry:SetAttribute("Id", slime.id)
			entry:SetAttribute("Level", Stats.level(slime.stats))
			entry:SetAttribute("Attack", slime.stats.attack)
			entry:SetAttribute("Defence", slime.stats.defence)
			entry:SetAttribute("Speed", slime.stats.speed)
			entry:SetAttribute("Hp", slime.stats.hp)
			entry:SetAttribute("Colour", slime.visibleColour)
			entry:SetAttribute("Material", if design.type == "material" then id else "")
			entry:SetAttribute("DualId", if design.type == "dual" then id else "")
			entry:SetAttribute("SecretId", if design.type == "secret" then id else "")
			entry:SetAttribute("Kind", design.type)
			entry:SetAttribute("Price", guest.price)
			entry:SetAttribute("Trait", slime.trait)
			entry:SetAttribute("At", at)
			entry:SetAttribute("Facing", facing)
			entry.Parent = folder
		end
	end
	print(Config.LogPrefix, "inn:", "guests of hour", farm.inn.hour, "at the bar:", #open)
end

-- One look at one player: roll the hour's guests when they are due, then publish them.
function Inn.refresh(player: Player)
	local root = Village.rootOf(player)
	local farm = PlayerData.get(player)
	local plot = Plots.of(player)
	if not root or not farm or plot == nil or not PlayerData.isReady(player) then
		return
	end
	local now = os.time()
	if FarmState.villageLevel(farm.areas) < Config.VillagePlan.Inn[4] then
		return
	end
	if Wanderers.stale(farm, now) then
		PlayerData.update(player, function(f: any)
			Wanderers.ensure(f, Random.new():NextInteger(1, 2147483646), now)
		end)
		farm = PlayerData.get(player)
		if not farm then
			return
		end
		print(Config.LogPrefix, "inn:", player.Name, "rolled", farm.inn.count, "guests for hour", farm.inn.hour)
	end
	publish(root, farm, now, plot)
	-- a new village layer (an upgrade to a new era) moves the seats: publish again at once, not at the next look
	local village = villageOf(plot)
	if village and not village:GetAttribute("InnWatched") then
		village:SetAttribute("InnWatched", true)
		village.ChildAdded:Connect(function(child)
			if child.Name ~= "VillageStage" then
				return
			end
			for _, p in Players:GetPlayers() do
				if Plots.of(p) == plot then
					-- (deferred: the old layer is destroyed right after the new one is parented)
					task.defer(pcall, Inn.refresh, p)
				end
			end
		end)
	end
end

-- Called once by Main.
function Inn.start()
	task.spawn(function()
		while true do
			task.wait(C.RefreshSeconds)
			for _, player in Players:GetPlayers() do
				local ok, err = (pcall :: any)(Inn.refresh, player)
				if not ok then
					warn(Config.LogPrefix, "inn: refresh failed:", err)
				end
			end
		end
	end)
end

return Inn
