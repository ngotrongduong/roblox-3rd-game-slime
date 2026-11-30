--!strict
-- The two egg potions (the owner, 2026-12-01). Used only on an egg in an incubator, once each per egg. The baby is decided
-- when the egg is laid (Breeding.createEgg), so a potion changes the embryo: Mutation raises the chance it is a Secret,
-- Stat the chance it has the parents' best stats (and one extra bonus). Both are "conditional upgrades": a roll that, with
-- what the egg already was, gives exactly Factor times the original chance. Pure: every roll uses the injected Rng.
local Breeding = if script then require(script.Parent.Breeding) else require("./Breeding")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Genetics = if script then require(script.Parent.Genetics) else require("./Genetics")
local Luck = if script then require(script.Parent.Luck) else require("./Luck")
local Mutations = if script then require(script.Parent.Mutations) else require("./Mutations")
local RngModule = if script then require(script.Parent.Rng) else require("./Rng")
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

type Farm = typeof(FarmState.newFarm(0))
type Rng = typeof(RngModule.new(0))

local P = Config.Potions

local Potions = {}

-- What a potion needs to know about an egg: its Secret chance, the Secret recipe ids and the parents' best and lowest stats.
-- Recorded on the egg at laying; an older egg reads its parents instead (nil when they are gone).
local function facts(farm: Farm, egg: any, now: number): (number?, { string }?, any, any)
	if egg.secretChance and egg.secretIds and egg.parentBest and egg.parentLow then
		return egg.secretChance, egg.secretIds, egg.parentBest, egg.parentLow
	end
	local a = FarmState.findSlime(farm, egg.parentIds[1])
	local b = FarmState.findSlime(farm, egg.parentIds[2])
	if not (a and b) then
		return nil, nil, nil, nil
	end
	local c = Mutations.chances(a, b, Luck.multiplier(farm, now) * Breeding.rareFactor(farm.areas.breeding.level))
	local ids = {}
	for _, recipe in c.secrets do
		table.insert(ids, recipe.id)
	end
	local best, low = Breeding.parentRange(a.stats, b.stats)
	return c.secret, ids, best, low
end

-- Mutation Potion: p -> min(ChanceCap, factor * p). A not-yet-secret embryo becomes a Secret with the chance that makes the
-- whole come out so; the pity counter is not touched.
local function mutate(egg: any, p: number, ids: { string }, rng: Rng): (boolean, string?)
	if egg.embryo.appearanceMutation.type == "secret" then
		return false, "ALREADY_SECRET"
	elseif p <= 0 or #ids == 0 then
		return false, "NO_SECRET"
	end
	local target = math.min(Config.Mutation.ChanceCap, P.MutationFactor * p)
	if rng:next() < math.max(0, (target - p) / (1 - p)) then
		local appearance = { type = "secret", definitionId = rng:pick(ids) }
		egg.embryo.appearanceMutation = appearance
		egg.embryo.colourGenotype = Genetics.fromAppearance(appearance, egg.embryo.colourGenotype)
	end
	return true, nil
end

-- Stat Potion: per stat, the chance of the parents' best goes from 1/n (n values between the parents) to min(1, factor/n);
-- then the improvement roll (one stat to the best + a bonus) at factor times its chance.
local function boost(egg: any, best: any, low: any, rng: Rng)
	local stats = Stats.copy(egg.embryo.stats)
	for _, key in Stats.Keys do
		local top = Stats.get(best, key)
		if Stats.get(stats, key) < top then
			local base = 1 / (top - Stats.get(low, key) + 1)
			local target = math.min(1, P.StatFactor * base)
			if rng:next() < (target - base) / (1 - base) then
				Stats.set(stats, key, top)
			end
		end
	end
	if rng:next() < math.min(Config.Mutation.ChanceCap, P.StatFactor * Config.Breeding.ImproveChance) then
		local key = Stats.Keys[rng:int(1, #Stats.Keys)]
		local b = Config.Breeding
		local bonus = if key == "hp"
			then rng:int(b.HpBonusMin, b.HpBonusMax)
			else rng:int(b.StatBonusMin, b.StatBonusMax)
		Stats.set(stats, key, Stats.clamp(key, math.max(Stats.get(stats, key), Stats.get(best, key) + bonus)))
	end
	egg.embryo.stats = stats
end

-- Uses one potion (`kind` "mutation" | "stat") on an egg. (ok, reason?): "BAD_POTION", "NO_EGG", "NOT_INCUBATING" (a nest egg),
-- "HATCHED", "NO_POTION", "ALREADY_USED" (this kind on this egg), "ALREADY_SECRET", "NO_SECRET" (these parents cannot make
-- a Secret), "NO_PARENTS" (an old egg whose parents are gone). A refusal spends nothing; a Mutation Potion that does not
-- change the egg is spent all the same.
function Potions.use(farm: Farm, eggId: string, kind: string, now: number, rng: Rng): (boolean, string?)
	if kind ~= "mutation" and kind ~= "stat" then
		return false, "BAD_POTION"
	end
	local egg: any
	for _, e in farm.eggs do
		if e.id == eggId then
			egg = e
		end
	end
	if not egg then
		return false, "NO_EGG"
	elseif egg.place ~= "incubator" then
		return false, "NOT_INCUBATING"
	elseif egg.hatchAt == nil or egg.hatchAt <= now then
		return false, "HATCHED"
	elseif (farm.potions :: any)[kind] < 1 then
		return false, "NO_POTION"
	elseif if kind == "mutation" then egg.injected else egg.statBoosted then
		return false, "ALREADY_USED"
	end
	local p, ids, best, low = facts(farm, egg, now)
	if p == nil or ids == nil then
		return false, "NO_PARENTS"
	end
	if kind == "mutation" then
		local ok, why = mutate(egg, p, ids, rng)
		if not ok then
			return false, why
		end
		egg.injected = true
	else
		boost(egg, best, low, rng)
		egg.statBoosted = true
	end
	local held: any = farm.potions
	held[kind] -= 1
	return true, nil
end

return Potions
