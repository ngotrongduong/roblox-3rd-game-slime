--!strict
-- One deterministic simulation for online ticks and offline catch-up. No services or wall clock.
local Boosts = if script then require(script.Parent.Boosts) else require("./Boosts")
local Breeding = if script then require(script.Parent.Breeding) else require("./Breeding")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Food = if script then require(script.Parent.Food) else require("./Food")
local Growth = if script then require(script.Parent.Growth) else require("./Growth")
local GardenPlots = if script then require(script.Parent.GardenPlots) else require("./GardenPlots")
local Hatching = if script then require(script.Parent.Hatching) else require("./Hatching")
local Luck = if script then require(script.Parent.Luck) else require("./Luck")
local Needs = if script then require(script.Parent.Needs) else require("./Needs")
local ProfileLogic = if script then require(script.Parent.ProfileLogic) else require("./ProfileLogic")
local Rng = if script then require(script.Parent.Rng) else require("./Rng")
local Stations = if script then require(script.Parent.Stations) else require("./Stations")
local Stats = if script then require(script.Parent.Stats) else require("./Stats")
local Training = if script then require(script.Parent.Training) else require("./Training")

type Farm = typeof(FarmState.newFarm(0))
type Rng = typeof(Rng.new(0))
export type Event = {
	kind: string,
	item: string?,
	slimeId: string?,
	eggId: string?,
	area: string?,
	plot: number?,
	phase: string?,
	-- (hatched) the baby is a kind this farm had never hatched before
	first: boolean?,
}
export type Options = { errands: boolean, workReady: { [string]: string }?, courtReady: { [number]: boolean }? }
local VillageSim = {}

local function carry(from: { [string]: number }, to: { [string]: number }, keys: { string }, capacity: number)
	for _, item in keys do
		local available = from[item] or 0
		if available > 0 then
			local moved = Food.add(to, item, available, capacity)
			if moved > 0 then
				Food.take(from, item, moved)
			end
		end
	end
end

local function errands(farm: Farm, now: number)
	carry(
		farm.work.fishing.box,
		farm.storehouse,
		Config.Food.RawOrder,
		Food.storehouseCapacity(farm.areas.pantry.level)
	)
	carry(farm.work.garden.box, farm.storehouse, Config.Food.RawOrder, Food.storehouseCapacity(farm.areas.pantry.level))
	local wanted = Food.ingredientsWanted(farm)
	for _, item in Config.Food.RawOrder do
		local qty = wanted[item] or 0
		if qty > 0 then
			local moved =
				Food.add(farm.counter, item, math.min(qty, farm.storehouse[item] or 0), Config.Food.CounterCapacity)
			if moved > 0 then
				Food.take(farm.storehouse, item, moved)
			end
		end
	end
	carry(farm.work.kitchen.box, farm.fridge, Config.Food.DishOrder, Food.fridgeCapacity(farm.areas.kitchen.level))
	-- Move the oldest waiting nest egg first; a ready incubator never restarts.
	for _, egg in farm.eggs do
		if egg.place == "nest" then
			Breeding.placeInIncubator(farm, egg.id, now)
		end
	end
end

local function doWork(
	farm: Farm,
	now: number,
	seconds: number,
	rng: Rng,
	events: { Event },
	workReady: { [string]: string }?
)
	local plots = farm.work.garden.plots
	if plots then
		GardenPlots.grow(plots, seconds)
	end
	local reservedPlots: { [number]: boolean } = {}
	for _, slot in farm.work.garden.slots do
		if slot.plot and slot.task then
			reservedPlots[slot.plot] = true
		end
	end
	for _, areaId in Config.Work.Areas do
		local workArea = (farm.work :: any)[areaId]
		local level = (farm.areas :: any)[areaId].level
		local cycle = Stations.cycleSeconds(areaId, level)
		for slotIndex, slot in workArea.slots do
			if areaId == "garden" and plots and slot.task and slot.plot then
				if workReady == nil then
					-- A logged-out worker's saved chore is finished in abstract simulation.
					local crop = GardenPlots.apply(
						plots,
						slot.plot,
						slot.task,
						if slot.task == "plant" then Food.roll("veg", rng, farm.areas.garden.level) else ""
					)
					if crop then
						farm.lifetime.cropsHarvested += 1
						if Food.add(workArea.box, crop, 1, Config.Work.BoxCapacity) == 0 then
							slot.pending = crop
						end
						local event: Event = { kind = "collected", area = "garden", item = crop, plot = slot.plot }
						table.insert(events, event)
					end
					slot.task, slot.plot = nil, nil
				else
					continue
				end
			end
			if slot.pending then
				-- On reconnect/offline the missing actor must never make an earned item vanish.
				-- Deliver it to the bin as soon as there is room, or keep the pending item saved.
				if workReady == nil and Food.add(workArea.box, slot.pending, 1, Config.Work.BoxCapacity) > 0 then
					slot.pending = nil
				end
				if slot.pending then
					continue
				end
			end
			local worker = Stations.activeWorker(farm, slot, now)
			-- a trainee placed before stats were chosen on assignment starts on its weakest stat
			if worker and areaId == "training" and not slot.stat then
				slot.stat = Stations.weakestStat(worker)
			end
			if
				not worker
				or (workReady and workReady[worker.id] ~= "work:" .. areaId .. ":" .. slotIndex)
				or (areaId == "training" and not slot.stat)
				-- training runs only while its owner is online (the owner, 2026-11-27): the catch-up has no workReady
				or (areaId == "training" and not workReady)
			then
				continue
			end
			if
				(areaId == "fishing" or areaId == "garden" or areaId == "kitchen")
				and Food.total(workArea.box) >= Config.Work.BoxCapacity
			then
				continue
			end
			local recipeId: string? = nil
			if areaId == "kitchen" then
				local chosen = Food.slotRecipe(slot, level)
				recipeId = chosen
				local recipe = (Config.Food.Dishes :: any)[chosen]
				local ready = Food.canCook(farm) and Food.hasIngredients(farm, recipe)
				-- An empty counter cannot bank work towards a later dish.
				if not ready then
					slot.progress = 0
					continue
				end
				cycle = Food.cookSeconds(chosen, level)
			end
			local progress = slot.progress
				+ math.max(0, seconds)
					* Needs.workFactor(worker.needs)
					/ Stations.speedTimeFactor(worker.stats.speed)
			if areaId == "garden" and plots then
				local actionSeconds = Config.Work.GardenActionSeconds
					* Config.Work.CycleLevelFactor ^ (level - Config.Village.StartLevel)
				local iterations = 0
				while progress >= actionSeconds and iterations < Config.Work.GardenPlotCount do
					iterations += 1
					local index, action = GardenPlots.choose(plots, reservedPlots, slotIndex, #workArea.slots)
					if not index or not action then
						progress = 0
						break
					end
					if action == "harvest" and Food.total(workArea.box) >= Config.Work.BoxCapacity then
						progress = actionSeconds
						break
					end
					if workReady then
						-- A live chore is recorded now but changes the crop only after its visible action.
						slot.plot, slot.task = index, action
						reservedPlots[index] = true
						local event: Event = {
							kind = "gardenAction",
							area = "garden",
							slimeId = worker.id,
							plot = index,
							phase = action,
						}
						table.insert(events, event)
					else
						local crop = GardenPlots.apply(
							plots,
							index,
							action,
							if action == "plant" then Food.roll("veg", rng, farm.areas.garden.level) else ""
						)
						if crop then
							farm.lifetime.cropsHarvested += 1
							Food.add(workArea.box, crop, 1, Config.Work.BoxCapacity)
							table.insert(
								events,
								{ kind = "collected", area = "garden", item = crop, slimeId = worker.id, plot = index }
							)
						else
							local event: Event = {
								kind = "gardenAction",
								area = "garden",
								slimeId = worker.id,
								plot = index,
								phase = action,
							}
							table.insert(events, event)
						end
					end
					progress -= actionSeconds
					if slot.task then
						break
					end
				end
				slot.progress = progress
				continue
			end
			while progress >= cycle do
				-- A batch never partly fits: leave progress waiting until a carrier empties the box.
				local output = Config.Work.FishingYield
				if
					(areaId == "fishing" or areaId == "garden")
					and Food.total(workArea.box) + output > Config.Work.BoxCapacity
				then
					progress = cycle
					break
				end
				if areaId == "fishing" then
					-- Which fish bites is rolled here, by rarity weight (Config.Food.Kinds).
					local caught = Food.roll("fish", rng, farm.areas.fishing.level)
					farm.lifetime.fishCaught += Config.Work.FishingYield
					if workReady then
						-- Online the catch is held until the fish reaches the visible bin.
						slot.pending = caught
					else
						Food.add(workArea.box, caught, Config.Work.FishingYield, Config.Work.BoxCapacity)
					end
					table.insert(events, { kind = "collected", item = caught, area = "fishing", slimeId = worker.id })
				elseif areaId == "kitchen" then
					local id = recipeId :: string
					local dish = (Config.Food.Dishes :: any)[id]
					local made = Food.cookYield(farm, id)
					if made < 1 or not Food.canCook(farm) or not Food.hasIngredients(farm, dish) then
						progress = 0
						break
					end
					Food.takeIngredients(farm, dish)
					Food.add(workArea.box, id, made, Config.Work.BoxCapacity)
					farm.lifetime.dishesCooked += made
					table.insert(events, { kind = "cooked", item = id })
				elseif areaId == "training" then
					local statKey = slot.stat
					local before = Stats.get(worker.stats, statKey)
					local chance = Training.gainChance(statKey, before, level, Luck.multiplier(farm, now))
					worker.stats = Training.finishSession(worker.stats, statKey, rng, chance)
				end
				progress -= cycle
				if slot.pending then
					break
				end
			end
			slot.progress = progress
		end
	end
end

function VillageSim.step(input: Farm, now: number, seconds: number, rng: Rng, opts: Options): (Farm, { Event })
	local farm: Farm = (ProfileLogic.deepCopy(input) :: any) :: Farm
	local events: { Event } = {}
	Stations.returnUnusedCounter(farm)
	-- An egg in a nest hatches there too, slower (the owner, 2026-10-29); one saved before that rule has no
	-- clock yet and starts now, at the nest's rate.
	for _, egg in farm.eggs do
		if egg.place == "nest" and egg.hatchAt == nil then
			egg.hatchAt = now
				+ Breeding.nestSeconds(
					egg,
					farm.areas.breeding.level,
					farm.tutorialDone == false,
					Boosts.hatchFactor(farm, now)
				)
			egg.status = FarmState.eggStatus(egg, now)
		end
		-- The hatch bar runs from the egg's stored start; an egg saved without one gets it now, from the time its stage takes
		-- at the present speed (the bar then never moves when a potion ends).
		if egg.hatchAt ~= nil and egg.hatchStart == nil then
			local span = Breeding.incubationSeconds(
				Stats.level(egg.embryo.stats),
				farm.areas.breeding.level,
				farm.tutorialDone == false,
				Boosts.hatchFactor(farm, now)
			) * (if egg.place == "nest" then Config.Breeding.NestSlowFactor else 1)
			egg.hatchStart = egg.hatchAt - math.max(span, egg.hatchAt - now)
		end
	end
	local duration = math.max(0, seconds)
	local active: { [string]: boolean } = {}
	for _, areaId in Config.Work.Areas do
		for slotIndex, slot in (farm.work :: any)[areaId].slots do
			local worker = Stations.activeWorker(farm, slot, now)
			if
				worker and (not opts.workReady or opts.workReady[worker.id] == "work:" .. areaId .. ":" .. slotIndex)
			then
				active[worker.id] = true
			end
		end
	end
	local expired: { string } = {}
	for _, slime in farm.slimes do
		local wasGhost = slime.ghostUntil ~= nil and slime.ghostUntil <= now
		if slime.ghostUntil == nil then
			-- a trainee stays at its place (Brain.choose): its needs hold, and it eats there when it came in hungry
			local trainee = Stations.trainee(farm, slime.id) ~= nil
			if trainee then
				slime.sleeping = nil
			elseif opts.errands and Needs.isTired(slime.needs) then
				slime.sleeping = true
			end
			local baby = Growth.isBaby(
				slime.createdAt,
				now,
				Stats.level(slime.stats),
				farm.areas.breeding.level - Config.Village.StartLevel
			)
			local activity = if slime.sleeping then "sleep" elseif active[slime.id] then "work" else "idle"
			if not trainee then
				slime.needs = Needs.tick(slime.needs, activity, duration, baby)
			end
			if slime.sleeping and Needs.rested(slime.needs) then
				slime.sleeping = nil
			end
			if (opts.errands or trainee) and Needs.wantsFood(slime.needs) then
				local item = Food.eat(farm, slime.id, now)
				if item then
					table.insert(events, { kind = "ate", item = item, slimeId = slime.id })
				end
			end
		end
		if wasGhost then
			table.insert(expired, slime.id)
		end
	end
	-- Nobody revived it in time: it is gone for good (the owner, 2026-11-02), unless the village would die out with it.
	for _, id in expired do
		if #farm.slimes > Config.Zombies.MinSlimes then
			FarmState.removeSlime(farm, id)
			table.insert(events, { kind = "lost", slimeId = id })
		else
			local slime = FarmState.findSlime(farm, id)
			if slime then
				slime.ghostUntil = nil
				slime.sleeping = nil
				slime.needs.fullness = Config.Needs.Start
				slime.needs.energy = Config.Needs.Start
				table.insert(events, { kind = "revived", slimeId = id })
			end
		end
	end
	doWork(farm, now, duration, rng, events, opts.workReady)
	if opts.errands then
		errands(farm, now)
	end
	-- Automatic courtship and laying use the genetics/pity path shared with manual breeding.
	local serial = farm.lifetime.breeds * Config.Breeding.IdAttempts
	local function newId(kind: string): string
		serial += 1
		return kind .. "-village-" .. tostring(math.floor(now)) .. "-" .. tostring(serial)
	end
	for index, pair in farm.breeding.pairs do
		if pair.a and pair.b then
			if pair.courtingUntil and now >= pair.courtingUntil then
				local result = Breeding.layEgg(farm, index, now, rng, newId)
				if result.ok then
					farm = result.farm
					table.insert(events, { kind = "laid", eggId = if result.egg then result.egg.id else nil })
				end
			elseif
				not pair.courtingUntil
				-- (only a pair seen courting in the breeding yard: never in the catch-up, which has no courtReady)
				and opts.courtReady ~= nil
				and opts.courtReady[index]
				and Breeding.pairReady(farm, index, now).ok
			then
				Breeding.startCourtship(farm, index, now)
			end
		end
	end
	-- Errand mode places newly laid eggs on the same tick when space exists.
	if opts.errands then
		errands(farm, now)
	end
	while true do
		local egg = Hatching.nextReadyEgg(farm, now)
		if not egg then
			break
		end
		local result = Hatching.hatch(farm, egg.id, now)
		if not result.ok then
			break
		end
		farm = result.farm
		table.insert(events, {
			kind = "hatched",
			eggId = egg.id,
			slimeId = if result.slime then result.slime.id else nil,
			first = result.firstDiscovery ~= nil or result.newColour == true,
		})
	end
	farm.lastSimulatedAt = now
	return farm, events
end

function VillageSim.catchUp(input: Farm, lastSimulatedAt: number, now: number, rng: Rng): (Farm, { Event })
	local elapsed = math.clamp(now - lastSimulatedAt, 0, Boosts.offlineSeconds(input))
	local interval = Config.Village.StepSeconds
	local start = now - elapsed
	local farm: Farm = (ProfileLogic.deepCopy(input) :: any) :: Farm
	-- A dead slime's time only runs while its owner plays: a crash or a night away never costs a slime.
	local away = math.max(0, now - lastSimulatedAt)
	for _, slime in farm.slimes do
		if slime.ghostUntil then
			slime.ghostUntil += away
		end
	end
	-- So does a courtship: pairs court and lay only while their owner plays (the owner, 2026-12-01); one under way
	-- carries on from where it stopped.
	for _, pair in farm.breeding.pairs do
		if pair.courtingUntil then
			pair.courtingUntil += away
		end
	end
	local events: { Event } = {}
	local steps = math.floor(elapsed / interval)
	for i = 1, steps do
		local batch: { Event }
		farm, batch = VillageSim.step(farm, start + i * interval, interval, rng, { errands = true })
		for _, event in batch do
			table.insert(events, event)
		end
	end
	farm.lastSimulatedAt = now
	return farm, events
end

return VillageSim
