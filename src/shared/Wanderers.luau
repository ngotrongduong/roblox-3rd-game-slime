--!strict
-- The Inn's wanderers (the owner, 2026-12-02; Config.Inn): every hour of server time a few strange slimes rest at the
-- bar in front of the Inn, and the player may recruit one into the village for Recruit Tokens while there is room. The
-- guests are never stored: `farm.inn` keeps the inputs of their roll (the hour, a seed, the farm's best level, the rare
-- factor, how many came), so every load rebuilds the same guests and a recruited seat stays empty. Pure rules: no Roblox.

local Breeding = if script then require(script.Parent.Breeding) else require("./Breeding")
local Colours = if script then require(script.Parent.Colours) else require("./Colours")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Genetics = if script then require(script.Parent.Genetics) else require("./Genetics")
local Growth = if script then require(script.Parent.Growth) else require("./Growth")
local Hatching = if script then require(script.Parent.Hatching) else require("./Hatching")
local Luck = if script then require(script.Parent.Luck) else require("./Luck")
local Materials = if script then require(script.Parent.Materials) else require("./Materials")
local Mutations = if script then require(script.Parent.Mutations) else require("./Mutations")
local Rng = if script then require(script.Parent.Rng) else require("./Rng")
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

type Farm = typeof(FarmState.newFarm(0))
type Slime = typeof(FarmState.newFarm(0).slimes[1])
type Inn = typeof(FarmState.newInn())
type Appearance = typeof(Mutations.none())

local C = Config.Inn

local Wanderers = {}

export type Guest = {
	slot: number,
	taken: boolean,
	level: number,
	price: number,
	-- the slime it becomes (id "inn-<hour>-<slot>"); its name, birth time and rest are set when it is recruited
	slime: Slime,
}

-- ===== the clock: the same hour for everyone, nothing stored =====

function Wanderers.hourOf(now: number): number
	return now // C.CycleSeconds
end

-- Whether the hour's guests are still at the bar (they leave StaySeconds into the hour).
function Wanderers.present(now: number): boolean
	return now % C.CycleSeconds < C.StaySeconds
end

function Wanderers.leavesAt(now: number): number
	return Wanderers.hourOf(now) * C.CycleSeconds + C.StaySeconds
end

function Wanderers.nextAt(now: number): number
	return (Wanderers.hourOf(now) + 1) * C.CycleSeconds
end

-- ===== the roll =====

-- The Inn's era at a village level: 0 before it stands, then 1..5 (its look changes every EraLevels levels after it is
-- built).
function Wanderers.era(villageLevel: number): number
	local built = Config.VillagePlan.Inn[4]
	if villageLevel < built then
		return 0
	end
	return math.min(#C.Guests, (villageLevel - built) // C.EraLevels + 1)
end

-- How many come at a village level: the Inn's era's.
function Wanderers.count(villageLevel: number): number
	local era = Wanderers.era(villageLevel)
	return if era == 0 then 0 else C.Guests[era]
end

-- The level guests are measured against: the best the farm has ever had or has now (selling the strongest does not make
-- the guests weaker or cheaper).
function Wanderers.anchor(farm: Farm): number
	local best = math.max(farm.lifetime.bestSlimeLevel, Stats.level(Stats.starter()))
	for _, s in farm.slimes do
		best = math.max(best, Stats.level(s.stats))
	end
	return best
end

-- Whether the guests kept are of another hour (a new roll is due).
function Wanderers.stale(farm: Farm, now: number): boolean
	return farm.inn.hour ~= Wanderers.hourOf(now)
end

-- Rolls this hour's guests into the farm when the kept ones are of another hour (`seed`: a fresh random number from the
-- server). Returns whether the farm changed.
function Wanderers.ensure(farm: Farm, seed: number, now: number): boolean
	if not Wanderers.stale(farm, now) then
		return false
	end
	farm.inn = {
		hour = Wanderers.hourOf(now),
		seed = math.floor(seed),
		level = Wanderers.anchor(farm),
		rare = Luck.multiplier(farm, now) * Breeding.rareFactor(farm.areas.breeding.level),
		count = Wanderers.count(FarmState.villageLevel(farm.areas)),
		taken = {},
	}
	return true
end

-- What a guest costs in Recruit Tokens: its kind's price (a material slime by its tier), raised by Surcharge for every
-- share of level above the anchor, rounded up.
function Wanderers.price(appearance: Appearance, level: number, anchor: number): number
	local base = C.Price.none
	if appearance.type == "material" then
		local material = Materials.get(appearance.definitionId or "")
		base = (C.Price.material :: any)[if material then material.tier else "common"]
	elseif appearance.type == "dual" or appearance.type == "secret" then
		base = (C.Price :: any)[appearance.type]
	end
	local above = math.max(0, level / math.max(anchor, 1) - 1)
	-- (the small step keeps 4.0000001 from costing 5)
	return math.ceil(base * (1 + C.Surcharge * above) - 1e-9)
end

-- The guest of seat `slot` of a roll (nil when that seat did not come): born of two plain parents of different colours
-- by breeding's own odds, at LevelBand of the anchor, grown.
function Wanderers.guest(inn: Inn, slot: number): Guest?
	if inn.hour < 1 or slot < 1 or slot > inn.count or slot ~= math.floor(slot) then
		return nil
	end
	local id = `inn-{inn.hour}-{slot}`
	local rng = Rng.new(Rng.hash(id) + inn.seed)
	local first = rng:pick(Colours.Ids)
	local others = table.clone(Colours.Ids)
	table.remove(others, table.find(others, first) :: number)
	local parentA = { colourGenotype = Genetics.homozygous(first), appearanceMutation = Mutations.none() }
	local parentB = { colourGenotype = Genetics.homozygous(rng:pick(others)), appearanceMutation = Mutations.none() }
	local outcome = Mutations.resolveOffspring(parentA, parentB, rng, inn.rare)
	local design = outcome.appearance
	local visible = Genetics.visibleColour(design, outcome.colourGenotype)
	local band = C.LevelBand
	local level = math.floor(inn.level * (band[1] + rng:next() * (band[2] - band[1])))
	local weights = { 0.5 + rng:next(), 0.5 + rng:next(), 0.5 + rng:next(), 0.5 + rng:next() }
	local stats = Stats.forLevel(level, weights)
	local seed = Rng.hash(id)
	local slime: Slime = {
		id = id,
		name = "Wanderer",
		seed = seed,
		assetId = Mutations.assetId(design, visible),
		stats = stats,
		colourGenotype = outcome.colourGenotype,
		visibleColour = visible,
		appearanceMutation = design,
		isFavourite = false,
		needs = FarmState.fullNeeds(),
		trait = FarmState.traitForSeed(seed),
		friends = {},
		buff = nil,
		autoDish = nil,
		ghostUntil = nil,
		createdAt = 1,
		breedReadyAt = 0,
		loadout = FarmState.emptyLoadout(),
		gear = FarmState.emptyGear(),
	}
	return {
		slot = slot,
		taken = table.find(inn.taken, slot) ~= nil,
		level = Stats.level(stats),
		price = Wanderers.price(design, Stats.level(stats), inn.level),
		slime = slime,
	}
end

-- The guests at the bar now, in seat order (none between their leaving and the next hour, or before this hour's roll).
function Wanderers.guests(farm: Farm, now: number): { Guest }
	local out = {}
	if Wanderers.stale(farm, now) or not Wanderers.present(now) then
		return out
	end
	for slot = 1, farm.inn.count do
		table.insert(out, Wanderers.guest(farm.inn, slot) :: Guest)
	end
	return out
end

-- Recruits the guest of `slot` of hour `hour` into the village, all or nothing (in place). Refusals: "GONE" (another
-- hour, or they left), "NO_GUEST", "TAKEN", "SLIME_CAP_REACHED" (breeding's own test: eggs count), "NO_TOKENS".
function Wanderers.recruit(farm: Farm, hour: any, slot: any, now: number): (boolean, string?, Slime?)
	if type(hour) ~= "number" or type(slot) ~= "number" then
		return false, "NO_GUEST", nil
	end
	if Wanderers.stale(farm, now) or hour ~= farm.inn.hour or not Wanderers.present(now) then
		return false, "GONE", nil
	end
	local guest = Wanderers.guest(farm.inn, slot)
	if guest == nil then
		return false, "NO_GUEST", nil
	end
	if guest.taken or FarmState.findSlime(farm, guest.slime.id) then
		return false, "TAKEN", nil
	end
	if #farm.slimes + #farm.eggs + 1 > FarmState.capacity(farm) then
		return false, "SLIME_CAP_REACHED", nil
	end
	local held = farm.materials[C.Token] or 0
	if held < guest.price then
		return false, "NO_TOKENS", nil
	end

	local slime = guest.slime
	slime.name = Hatching.nextName(farm)
	slime.createdAt = math.max(1, now - Growth.growUpSeconds(guest.level, 0) - 1)
	slime.breedReadyAt = now
	farm.materials[C.Token] = held - guest.price
	table.insert(farm.slimes, slime)
	table.insert(farm.inn.taken, slot)
	farm.lifetime.bestSlimeLevel = math.max(farm.lifetime.bestSlimeLevel, guest.level)
	-- Into the Index only when it is a new kind, with the Index's first-find coins (a recruit is not a hatch: a kind
	-- already found is not counted again, so it does not raise the avatar's rank).
	local design = slime.appearanceMutation
	local plain = design.type == "none"
	local bucket = if plain then farm.discoveries.base else (farm.discoveries :: any)[design.type]
	if bucket[if plain then slime.visibleColour else design.definitionId or ""] == nil then
		farm.discoveries = if plain
			then (Hatching.registerBase(farm.discoveries, slime.visibleColour, now))
			else (Hatching.registerDiscovery(farm.discoveries, design, now))
		local coins = Hatching.discoveryCoins(if plain then "plain" else design.type)
		farm.coins += coins
		farm.lifetime.coinsEarned += coins
	end
	return true, nil, slime
end

return Wanderers
