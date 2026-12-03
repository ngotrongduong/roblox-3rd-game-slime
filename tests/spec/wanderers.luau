--!strict
-- The Inn's wanderers: guests of the hour rebuilt from the inputs of their roll, breeding's own odds, a level near the
-- farm's strongest, a price in Recruit Tokens, and a recruit that is all or nothing.
local Colours = require("../../src/shared/Colours")
local Config = require("../../src/shared/Config")
local FarmKit = require("../lib/FarmKit")
local FarmSave = require("../../src/shared/FarmSave")
local FarmState = require("../../src/shared/FarmState")
local Genetics = require("../../src/shared/Genetics")
local Growth = require("../../src/shared/Growth")
local Mutations = require("../../src/shared/Mutations")
local ProfileLogic = require("../../src/shared/ProfileLogic")
local Stats = require("../../src/shared/Stats")
local W = require("../../src/shared/Wanderers")

local C = Config.Inn
local HOUR = 500000
-- ten minutes into an hour: the guests are there
local NOW = HOUR * C.CycleSeconds + 600

-- A farm at village level `level` (every area at it) with ten plain slimes of level 40, and `tokens` Recruit Tokens.
local function farm(level: number, tokens: number): any
	local f: any = FarmKit.farm(NOW, FarmKit.many(10))
	for _, area in f.areas do
		area.level = level
	end
	for _, s in f.slimes do
		s.stats = Stats.forLevel(40, { 1, 1, 1, 1 })
	end
	f.materials[C.Token] = tokens
	return f
end

local function deepCopy(v: any): any
	return ProfileLogic.deepCopy(v)
end

return function(T: any)
	T.test("the clock: an hour of server time, guests for StaySeconds of it", function()
		T.eq(W.hourOf(NOW), HOUR)
		T.eq(W.present(NOW), true)
		T.eq(W.present(HOUR * C.CycleSeconds + C.StaySeconds - 1), true)
		T.eq(W.present(HOUR * C.CycleSeconds + C.StaySeconds), false)
		T.eq(W.leavesAt(NOW), HOUR * C.CycleSeconds + C.StaySeconds)
		T.eq(W.nextAt(NOW), (HOUR + 1) * C.CycleSeconds)
	end)

	T.test("how many come: none before the Inn, then one more an Inn era", function()
		local built = Config.VillagePlan.Inn[4]
		T.eq(W.count(built - 1), 0)
		T.eq(W.count(built), C.Guests[1])
		T.eq(W.count(built + C.EraLevels - 1), C.Guests[1])
		T.eq(W.count(built + C.EraLevels), C.Guests[2])
		T.eq(W.count(built + 4 * C.EraLevels), C.Guests[5])
		T.eq(W.count(Config.Village.MaxLevel), C.Guests[#C.Guests])
	end)

	T.test("every Inn era's bar has a seat for each of its guests and a counter", function()
		for era, guests in C.Guests do
			T.eq(#C.Seats[era], guests)
			T.ok(C.Counter[era] ~= nil, `era {era} has a counter`)
		end
		T.eq(W.era(Config.VillagePlan.Inn[4] - 1), 0)
		T.eq(W.era(Config.Village.MaxLevel), #C.Guests)
	end)

	T.test("100,000 guests are as rare as breeding two plain slimes of different colours", function()
		-- what breeding gives, over every ordered pair of different colours (each guest's pair is uniform)
		local want = { secret = 0, dual = 0, material = 0, none = 0 }
		local pairs = 0
		for _, a in Colours.Ids do
			for _, b in Colours.Ids do
				if a ~= b then
					local c = Mutations.chances(
						{ colourGenotype = Genetics.homozygous(a), appearanceMutation = Mutations.none() },
						{ colourGenotype = Genetics.homozygous(b), appearanceMutation = Mutations.none() },
						1
					)
					want.secret += c.secret
					want.dual += c.dual
					want.material += c.plain * c.material
					want.none += c.plain * (1 - c.material) + c.random
					pairs += 1
				end
			end
		end
		local got = { secret = 0, dual = 0, material = 0, none = 0 }
		local n = 100000
		local inn = { hour = 1, seed = 0, level = 100, rare = 1, count = 1, taken = {} }
		for i = 1, n do
			inn.seed = i
			local g = W.guest(inn, 1) :: any
			got[g.slime.appearanceMutation.type] += 1
		end
		for kind, sum in want do
			T.near(got[kind] / n * 100, sum / pairs * 100, 0.5, kind)
		end
		T.ok(got.secret > 0 and got.dual > 0 and got.material > 0, "every kind turns up")
	end)

	T.test("the same hour shows the same guests, the next hour new ones", function()
		local f = farm(17, 0)
		T.eq(W.ensure(f, 12345, NOW), true)
		T.eq(f.inn.count, 3)
		local first = W.guests(f, NOW)
		T.eq(#first, 3)
		T.eq(W.ensure(f, 999, NOW + 60), false, "a second look in the hour rolls nothing")
		T.same(W.guests(f, NOW + 60), first)
		-- a rejoin: the farm through save and repair rebuilds the same guests
		local kept = FarmState.repair(deepCopy(f), NOW + 120)
		T.same(W.guests(kept, NOW + 120), first)
		-- they leave, and the next hour brings others
		T.same(W.guests(f, W.leavesAt(NOW)), {})
		T.eq(W.ensure(f, 777, W.nextAt(NOW)), true)
		local second = W.guests(f, W.nextAt(NOW))
		T.eq(#second, 3)
		T.ok(second[1].slime.id ~= first[1].slime.id)
	end)

	T.test("a guest is grown-up material: its level in the band, whole stats inside the limits", function()
		local f = farm(47, 0)
		W.ensure(f, 4242, NOW)
		T.eq(f.inn.level, 40)
		T.eq(#W.guests(f, NOW), 6)
		for i = 1, 200 do
			f.inn.seed = i
			for _, g in W.guests(f, NOW) do
				T.ok(g.level >= math.floor(40 * C.LevelBand[1]) and g.level <= math.floor(40 * C.LevelBand[2]), "level")
				T.eq(Stats.level(g.slime.stats), g.level)
				for _, key in Stats.Keys do
					local v = Stats.get(g.slime.stats, key)
					T.eq(v, math.floor(v), key .. " is whole")
					T.eq(v, Stats.clamp(key, v), key .. " is inside its limit")
				end
			end
		end
		-- the top of the limits is reachable and never passed
		T.eq(Stats.level(Stats.forLevel(5000, { 1, 1, 1, 1 })), 1296)
		T.eq(Stats.level(Stats.forLevel(1, { 1, 2, 3, 4 })), 4)
	end)

	T.test("the price: the kind's, raised up to half again above the farm's strongest", function()
		local none, dual = Mutations.none(), { type = "dual", definitionId = "x" }
		T.eq(W.price(none, 100, 100), C.Price.none)
		T.eq(W.price(none, 95, 100), C.Price.none, "a weaker guest is not cheaper")
		T.eq(W.price(none, 110, 100), math.ceil(C.Price.none * 1.5))
		T.eq(W.price(dual, 100, 100), C.Price.dual)
		T.eq(W.price({ type = "secret", definitionId = "x" }, 110, 100), math.ceil(C.Price.secret * 1.5))
		T.eq(W.price({ type = "material", definitionId = "gold" }, 100, 100), C.Price.material.precious)
	end)

	T.test("a recruit takes the tokens and puts the guest in the village, grown and rested, once", function()
		local f = farm(7, 100)
		W.ensure(f, 31337, NOW)
		local g = W.guests(f, NOW)[2]
		local before = #f.slimes
		local ok, why, slime = W.recruit(f, HOUR, 2, NOW)
		T.ok(ok, tostring(why))
		T.eq(#f.slimes, before + 1)
		T.eq((slime :: any).id, `inn-{HOUR}-2`)
		T.eq(f.materials[C.Token], 100 - g.price)
		T.same(f.inn.taken, { 2 })
		T.eq(Growth.isBaby((slime :: any).createdAt, NOW, g.level, 0), false, "grown")
		T.eq((slime :: any).breedReadyAt, NOW)
		T.ok(string.match((slime :: any).name, "^Slime %d+$") ~= nil, "named like a hatched slime")
		T.ok(FarmState.findSlime(f, `inn-{HOUR}-2`) ~= nil)
		T.eq(W.guests(f, NOW)[2].taken, true)
		-- a second recruit of the same seat is refused and changes nothing
		local copy = deepCopy(f)
		T.same({ W.recruit(f, HOUR, 2, NOW + 5) }, { false, "TAKEN" })
		T.same(f, copy)
		-- the farm passes repair as it is
		local kept = FarmState.repair(deepCopy(f), NOW)
		T.same(kept.inn, f.inn)
		T.eq(#kept.slimes, #f.slimes)
	end)

	T.test("every refusal changes nothing", function()
		local function refused(f: any, hour: any, slot: any, now: number, reason: string)
			local copy = deepCopy(f)
			T.same({ W.recruit(f, hour, slot, now) }, { false, reason }, reason)
			T.same(f, copy, reason .. " changed nothing")
		end
		local f = farm(7, 0)
		W.ensure(f, 5, NOW)
		refused(f, HOUR, 1, NOW, "NO_TOKENS")
		f.materials[C.Token] = 1000
		refused(f, HOUR, 3, NOW, "NO_GUEST")
		refused(f, HOUR, "1", NOW, "NO_GUEST")
		refused(f, HOUR - 1, 1, NOW, "GONE")
		refused(f, HOUR, 1, W.leavesAt(NOW), "GONE")
		refused(f, HOUR, 1, W.nextAt(NOW), "GONE")
		while #f.slimes < FarmState.capacity(f) do
			table.insert(f.slimes, FarmKit.slime("x" .. #f.slimes))
		end
		refused(f, HOUR, 1, NOW, "SLIME_CAP_REACHED")
		-- an egg holds a place too
		table.remove(f.slimes)
		f.eggs = { deepCopy(f.slimes[1]) }
		refused(f, HOUR, 1, NOW, "SLIME_CAP_REACHED")
	end)

	T.test("a version 19 save opens as 20 with an empty Inn, and a broken Inn is repaired", function()
		T.eq(Config.Save.SchemaVersion, 21)
		local stored = FarmState.repair(farm(7, 0), NOW)
		stored.inn = nil
		local result =
			ProfileLogic.prepareLoad({ schemaVersion = 19, savedAt = 0, data = stored }, FarmSave.hooks(), NOW)
		T.ok(result.ok)
		T.ok(result.migrated)
		T.same(result.data.inn, FarmState.newInn())
		-- seats that never came, a seat twice: dropped; an hour from the future: no guests
		local f = farm(7, 0)
		W.ensure(f, 5, NOW)
		f.inn.taken = { 1, 1, 9, 0.5, "2" }
		T.same(FarmState.repair(deepCopy(f), NOW).inn.taken, { 1 })
		f.inn.hour = HOUR + 1
		T.same(FarmState.repair(deepCopy(f), NOW).inn, FarmState.newInn())
	end)
end
