--!strict
-- Village upgrade costs and derived population capacity, with no currency changes on failure.
local Boosts = if script then require(script.Parent.Boosts) else require("./Boosts")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Needs = if script then require(script.Parent.Needs) else require("./Needs")
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

type Farm = typeof(FarmState.newFarm(0))
local Village = {}
Village.Areas = Config.Village.Areas

function Village.level(farm: Farm): number
	return FarmState.villageLevel(farm.areas)
end

-- What the farm can hold: the village's limit plus the Bigger Ranch pass's slots.
function Village.populationLimit(farm: Farm): number
	return FarmState.capacity(farm)
end

function Village.upgradeCost(level: number): number
	local anchors = Config.Village.UpgradePrices
	if level <= anchors[1].level then
		return anchors[1].price
	end
	for index = 2, #anchors do
		local high = anchors[index]
		local low = anchors[index - 1]
		if level <= high.level then
			-- Exact anchors are preserved; intermediate values get two significant digits.
			if level == high.level then
				return high.price
			end
			local fraction = (level - low.level) / (high.level - low.level)
			local value = low.price * (high.price / low.price) ^ fraction
			local magnitude = 10 ^ (math.floor(math.log10(value)) - 1)
			local rounded = math.floor(value / magnitude + 0.5) * magnitude
			return math.max(low.price, math.min(high.price, rounded))
		end
	end
	return anchors[#anchors].price
end

-- What the step from `level` to the next asks for beside its coins (Config.Village.UpgradeMaterials): the build material
-- of the era that step raises the area into, and how many. Level 10 -> 11 is the first step of era 2, so it asks for that
-- era's material at its `first` amount.
function Village.upgradeMaterial(level: number): (string, number)
	local built = level + 1
	local era = math.clamp(math.ceil(built / 10), 1, #Config.Village.UpgradeMaterials)
	local row = Config.Village.UpgradeMaterials[era]
	-- which of the era's ten steps this is, 1 to 10
	local step = math.clamp(built - (era - 1) * 10, 1, 10)
	local amount = row.first + (row.last - row.first) * (step - 1) / 9
	return row.item, math.max(1, math.floor(amount + 0.5))
end

-- Battle income fills the vault only to its ceiling; selling may go over it.
function Village.coinCap(pantryLevel: number): number
	return math.max(Config.Village.CoinCapMin, Config.Village.CoinCapPriceFactor * Village.upgradeCost(pantryLevel))
end

-- This farm's vault: the pantry's ceiling, times the Big Vault pass's factor.
function Village.farmCoinCap(farm: Farm): number
	return Village.coinCap(farm.areas.pantry.level) * Boosts.vaultFactor(farm)
end

function Village.upgrade(farm: Farm, areaId: string, free: boolean?): (boolean, string?)
	local area = (farm.areas :: any)[areaId]
	if not table.find(Village.Areas, areaId) or not area then
		return false, "NO_AREA"
	end
	if area.level >= Config.Village.MaxLevel then
		return false, "MAX_LEVEL"
	end
	local price = Village.upgradeCost(area.level)
	if not free and farm.coins < price then
		return false, "NO_COINS"
	end
	local item, need = Village.upgradeMaterial(area.level)
	if not free and (farm.materials[item] or 0) < need then
		return false, "NO_MATERIAL"
	end
	if not free then
		farm.coins -= price
		farm.materials[item] = (farm.materials[item] or 0) - need
	end
	area.level += 1
	-- Retain all assigned slots and progress; only grow the arrays.
	local work = (farm.work :: any)[areaId]
	if work then
		while #work.slots < FarmState.slotCount(area.level) do
			table.insert(work.slots, { progress = 0 })
		end
	end
	if areaId == "breeding" then
		while #farm.breeding.pairs < FarmState.breedingCount(area.level) do
			table.insert(farm.breeding.pairs, {})
		end
	end
	return true, nil
end

-- ===== The Inn =====
-- The village's Inn had no job but to stand there (Config.VillagePlan.Inn, built at village step 7). It is now the bed:
-- a slime that has worked itself tired naps on a bench for about seven minutes before it works again, and the player
-- who would rather not wait pays the Inn to wake the whole room rested at once. A fallen slime is not the Inn's
-- business - it is revived with food (Zombies.revive).

-- Whether the Inn would take this slime in: asleep, or too tired to work, and not a ghost.
local function needsBed(slime: any): boolean
	return slime.ghostUntil == nil and (slime.sleeping == true or Needs.isTired(slime.needs))
end

-- One bed for one night, by the slime's level (the game's one reward rule).
function Village.bedPrice(level: number): number
	return math.ceil(Config.Village.InnBedCoins * (1 + math.max(0, level) * 0.05))
end

-- How many slimes are at the Inn's door and what the whole room costs.
function Village.innRoom(farm: Farm): (number, number)
	local heads, coins = 0, 0
	for _, slime in farm.slimes do
		if needsBed(slime) then
			heads += 1
			coins += Village.bedPrice(Stats.level(slime.stats))
		end
	end
	return heads, coins
end

-- Pays for every tired slime at once and wakes them rested. All or nothing, as every other purchase in the game.
function Village.innRest(farm: Farm): (boolean, string?, number)
	local heads, coins = Village.innRoom(farm)
	if heads == 0 then
		return false, "NOBODY", 0
	end
	if farm.coins < coins then
		return false, "NO_COINS", 0
	end
	farm.coins -= coins
	for _, slime in farm.slimes do
		if needsBed(slime) then
			slime.needs.energy = Config.Needs.Max
			slime.sleeping = nil
		end
	end
	return true, nil, heads
end

return Village
