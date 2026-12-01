--!strict
-- The pasture's three paddocks (Config.Pens; the owner, 2026-12-01: "trong làng còn có 3 khu farm plot có thể dùng để
-- chăn nuôi gia súc, sẽ có sản phẩm là thịt có thể dùng để nấu ăn"). A paddock is bought once with coins and then gives
-- its meat on its own clock for good; the player walks out to the gate and takes what is waiting, and the kitchen's
-- carriers then fetch that meat from the storehouse like any other raw ingredient.
-- farm.pens holds one number a paddock: 0 while it stands empty, otherwise the server time its meat started counting.
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Food = if script then require(script.Parent.Food) else require("./Food")
local Village = if script then require(script.Parent.Village) else require("./Village")

type Farm = typeof(FarmState.newFarm(0))

local Pens = {}

-- How many meats are waiting at paddock `index`: none while it holds no animal, and never more than its stackMax.
function Pens.ready(farm: Farm, index: number, now: number): number
	local def = Config.Pens.Pens[index]
	local at = farm.pens[index] or 0
	if not def or at <= 0 then
		return 0
	end
	return math.clamp(math.floor((now - at) / def.cycleSeconds), 0, def.stackMax)
end

-- Buys paddock `index` its animal, once and for good.
function Pens.buy(farm: Farm, index: number, now: number): (boolean, string?)
	local def = Config.Pens.Pens[index]
	if not def then
		return false, "NO_PEN"
	end
	if (farm.pens[index] or 0) > 0 then
		return false, "TAKEN"
	end
	if Village.level(farm) < def.villageLevel then
		return false, "NO_LEVEL"
	end
	if farm.coins < def.price then
		return false, "NO_COINS"
	end
	farm.coins -= def.price
	farm.pens[index] = now
	return true
end

-- Takes what is waiting at paddock `index` into the storehouse and returns how many were taken (0 when nothing waits
-- or the storehouse is full).
function Pens.collect(farm: Farm, index: number, now: number): number
	local def = Config.Pens.Pens[index]
	local waiting = Pens.ready(farm, index, now)
	if not def or waiting <= 0 then
		return 0
	end
	local took = Food.add(farm.storehouse, def.meat, waiting, Food.storehouseCapacity(farm.areas.pantry.level))
	if took <= 0 then
		return 0
	end
	if now - farm.pens[index] > def.stackMax * def.cycleSeconds then
		-- the paddock had filled to its cap, so its clock starts again from what is left standing at the gate
		farm.pens[index] = now - (waiting - took) * def.cycleSeconds
	else
		-- (moving the clock on by what was taken keeps the part-grown meat nobody has waited for yet)
		farm.pens[index] += took * def.cycleSeconds
	end
	return took
end

return Pens
