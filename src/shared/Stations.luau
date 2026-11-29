--!strict
-- Shared work-slot ownership and shift eligibility. No service or world state is consulted.
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Food = if script then require(script.Parent.Food) else require("./Food")
local Growth = if script then require(script.Parent.Growth) else require("./Growth")
local Needs = if script then require(script.Parent.Needs) else require("./Needs")
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

type Farm = typeof(FarmState.newFarm(0))
type Slot = typeof(FarmState.newFarm(0).work.fishing.slots[1])
type Slime = typeof(FarmState.newFarm(0).slimes[1])
local Stations = {}

function Stations.slotCount(level: number): number
	return FarmState.slotCount(level)
end

-- A faster slime needs less real time for the same amount of work.
function Stations.speedTimeFactor(speed: number): number
	local bonus = math.min(
		math.max(0, speed - Config.Stats.Starter.speed) * Config.Work.SpeedBonusPerSpd,
		Config.Work.SpeedBonusMax
	)
	return 1 / (1 + bonus)
end

function Stations.cycleSeconds(areaId: string, level: number): number
	local base = (Config.Work.CycleSeconds :: any)[areaId]
	return if base then base * Config.Work.CycleLevelFactor ^ (level - Config.Village.StartLevel) else math.huge
end

function Stations.isBusy(farm: Farm, slimeId: string): boolean
	for _, id in Config.Work.Areas do
		for _, slot in ((farm.work :: any)[id] :: any).slots do
			if slot.worker == slimeId or slot.reserve == slimeId then
				return true
			end
		end
	end
	return false
end

-- The training place a slime holds as its trainee, or nil.
function Stations.trainee(farm: Farm, slimeId: string): number?
	for index, slot in (farm.work.training :: any).slots do
		if slot.worker == slimeId then
			return index
		end
	end
	return nil
end

function Stations.canAssign(
	farm: Farm,
	slimeId: string,
	areaId: string,
	slotIndex: number,
	asReserve: boolean,
	now: number
): (boolean, string?)
	local slime = FarmState.findSlime(farm, slimeId)
	if not slime then
		return false, "MISSING_SLIME"
	end
	if
		Growth.isBaby(
			slime.createdAt,
			now,
			Stats.level(slime.stats),
			farm.areas.breeding.level - Config.Village.StartLevel
		)
	then
		return false, "BABY"
	end
	if slime.ghostUntil and slime.ghostUntil > now then
		return false, "GHOST"
	end
	if Stations.isBusy(farm, slimeId) then
		return false, "ALREADY_ASSIGNED"
	end
	if FarmState.inPair(farm, slimeId) then
		return false, "IN_PAIR"
	end
	if FarmState.teamOf(farm, slimeId) then
		return false, "IN_TEAM"
	end
	local area = (farm.work :: any)[areaId]
	if
		not area
		or not table.find(Config.Work.Areas, areaId)
		or type(slotIndex) ~= "number"
		or slotIndex % 1 ~= 0
		or not area.slots[slotIndex]
	then
		return false, "NO_SLOT"
	end
	local slot = area.slots[slotIndex]
	if if asReserve then slot.reserve else slot.worker then
		return false, "SLOT_TAKEN"
	end
	return true, nil
end

function Stations.assign(
	farm: Farm,
	slimeId: string,
	areaId: string,
	slotIndex: number,
	asReserve: boolean,
	now: number
): (boolean, string?)
	local ok, why = Stations.canAssign(farm, slimeId, areaId, slotIndex, asReserve, now)
	if not ok then
		return false, why
	end
	local slot = (farm.work :: any)[areaId].slots[slotIndex]
	if asReserve then
		slot.reserve = slimeId
	else
		slot.worker = slimeId
	end
	-- A training place with no stat chosen would never train (the owner saw no gains): it starts on the trainee's
	-- weakest stat (hp counted per HpPerLevel, as the level formula does); the player can change it any time.
	if areaId == "training" and not slot.stat then
		local slime = FarmState.findSlime(farm, slimeId)
		if slime then
			slot.stat = Stations.weakestStat(slime)
			slot.progress = 0
		end
	end
	return true, nil
end

-- The stat a trainee starts on when none is chosen: its weakest (hp counted per HpPerLevel, as the level formula does).
function Stations.weakestStat(slime: Slime): string
	local best, bestValue = Stats.Keys[1], math.huge
	for _, key in Stats.Keys do
		local value = Stats.get(slime.stats, key)
		if key == "hp" then
			value /= Config.Stats.HpPerLevel
		end
		if value < bestValue then
			best, bestValue = key, value
		end
	end
	return best
end

function Stations.unassign(farm: Farm, areaId: string, slotIndex: number, asReserve: boolean): boolean
	local area = (farm.work :: any)[areaId]
	local slot = if area then area.slots[slotIndex] else nil
	if not slot then
		return false
	end
	if asReserve then
		slot.reserve = nil
	else
		slot.worker = nil
	end
	return true
end

function Stations.setTrainingStat(farm: Farm, slotIndex: number, statKey: string): boolean
	local slot = farm.work.training.slots[slotIndex]
	if not slot or not table.find(Stats.Keys, statKey) then
		return false
	end
	slot.stat = statKey
	slot.progress = 0
	return true
end

-- Ingredients no staffed cook needs go back to the storehouse, as far as it has room, so a changed recipe or a cook who
-- left cannot jam the counter.
function Stations.returnUnusedCounter(farm: Farm)
	local level = farm.areas.kitchen.level
	local useful: { [string]: boolean } = {}
	for _, other in farm.work.kitchen.slots do
		if other.worker or other.reserve then
			local dish = (Config.Food.Dishes :: any)[Food.slotRecipe(other, level)]
			for item in dish.ingredients do
				useful[item] = true
			end
		end
	end
	for _, item in Config.Food.RawOrder do
		if not useful[item] then
			local moved = Food.add(
				farm.storehouse,
				item,
				farm.counter[item] or 0,
				Food.storehouseCapacity(farm.areas.pantry.level)
			)
			if moved > 0 then
				Food.take(farm.counter, item, moved)
			end
		end
	end
end

-- A held catch or a planned garden chore belongs to the slime on its way with it (busySpots: "work:<area>:<slot>"). When no
-- slime is (sold, moved to other work), the catch goes in the bin as soon as it fits and the chore is dropped: the crop has
-- not changed yet, so the next worker does it. Without this the place stays jammed until the player rejoins.
function Stations.freeAbandoned(farm: Farm, busySpots: { [string]: boolean })
	for _, areaId in Config.Work.Areas do
		local workArea = (farm.work :: any)[areaId]
		for index, slot in workArea.slots do
			if not busySpots["work:" .. areaId .. ":" .. index] then
				slot.task, slot.plot = nil, nil
				if slot.pending and Food.add(workArea.box, slot.pending, 1, Config.Work.BoxCapacity) > 0 then
					slot.pending = nil
				end
			end
		end
	end
end

function Stations.setCookRecipe(farm: Farm, slotIndex: number, recipeId: string): boolean
	local slot = if type(slotIndex) == "number" and slotIndex % 1 == 0 then farm.work.kitchen.slots[slotIndex] else nil
	if not slot or not Food.recipeUnlocked(recipeId, farm.areas.kitchen.level) then
		return false
	end
	slot.recipe = recipeId
	slot.progress = 0
	Stations.returnUnusedCounter(farm)
	return true
end

local function eligible(farm: Farm, id: string?, now: number): Slime?
	if not id then
		return nil
	end
	local slime = FarmState.findSlime(farm, id)
	if not slime or (slime.ghostUntil and slime.ghostUntil > now) then
		return nil
	end
	if
		Growth.isBaby(
			slime.createdAt,
			now,
			Stats.level(slime.stats),
			farm.areas.breeding.level - Config.Village.StartLevel
		)
	then
		return nil
	end
	if slime.sleeping or Needs.isTired(slime.needs) then
		return nil
	end
	return slime
end

-- The reserve only replaces the worker when the worker cannot sustain its shift.
function Stations.activeWorker(farm: Farm, slot: Slot, now: number): Slime?
	local worker = eligible(farm, slot.worker, now)
	if worker and not Needs.isHungry(worker.needs) then
		return worker
	end
	local reserve = eligible(farm, slot.reserve, now)
	if reserve and not Needs.isHungry(reserve.needs) then
		return reserve
	end
	-- A hungry worker still does half-speed work when no fit reserve is present.
	return worker
end

return Stations
