--!strict
-- Monster system V2, milestone 1 (docs/MONSTER-SYSTEM-V2.md): the three new roles (splitter, bomber, binder), the four new
-- regulars and when the planner takes them, the elites and their three affixes, the cap on living monsters, the tiers.
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Dungeon = require("../../src/shared/Dungeon")
local Rng = require("../../src/shared/Rng")
local WorldPacks = require("../../src/shared/WorldPacks")

local D = Config.Dungeon
local DT = 0.05

local NEW = { green_bristle = true, dark_sporepop = true, lava_cinder = true, ice_sleet = true }

-- Config.Dungeon.Looks with a mesh given to only these of the new monsters (the planner only asks whether there is one).
local function looksWith(ids: { string }): any
	local looks = table.clone(D.Looks :: any)
	for id in NEW do
		looks[id] = { height = 4 }
	end
	for _, id in ids do
		looks[id] = { mesh = 1, height = 4 }
	end
	return looks
end

local ALL: { string } = { "green_bristle", "dark_sporepop", "lava_cinder", "ice_sleet" }

local function defOf(id: string): any
	local found = Dungeon.defOf("meadow", id)
	assert(found, id)
	return found
end

local function fighter(id: string, kind: string?, extra: { [string]: any }?): any
	local out: any = { id = id, attack = 0, defence = 0, speed = 0, hp = 1e9, kind = kind or "melee" }
	for key, value in extra or {} do
		out[key] = value
	end
	return out
end

local function unitOf(fight: any, id: string): any
	for _, each in fight.units do
		if each.id == id then
			return each
		end
	end
	error("no unit " .. id)
end

local function living(fight: any, side: string): number
	local count = 0
	for _, each in fight.units do
		if each.side == side and each.hp > 0 then
			count += 1
		end
	end
	return count
end

-- Every event of `seconds` of fight (calling `each(events)` after each step when given).
local function run(fight: any, seconds: number, each: (({ any }) -> ())?): { any }
	local all: { any } = {}
	for _ = 1, math.floor(seconds / DT) do
		local events = Combat.step(fight, DT)
		for _, event in events do
			table.insert(all, event)
		end
		if each then
			each(events)
		end
	end
	return all
end

local function dist(a: any, x: number, z: number): number
	return math.sqrt((a.x - x) ^ 2 + (a.z - z) ^ 2)
end

return function(T: any)
	-- ===== the config =====

	T.test("the new roles weigh as the rest of the regulars; the new regulars are there, one a map", function()
		for _, role in { "splitter", "bomber", "binder" } do
			T.eq((D.RoleFactor :: any)[role], 0.55, role)
		end
		local want = {
			meadow = { id = "green_bristle", role = "splitter", skill = "bristle_divide", name = "Bristlegoop" },
			mushroom = { id = "dark_sporepop", role = "bomber", skill = "spore_burst_rush", name = "Sporepop" },
			lava = { id = "lava_cinder", role = "bomber", skill = "cinder_rush", name = "Cindergob" },
			ice = { id = "ice_sleet", role = "binder", skill = "ice_slick", name = "Sleetgrip" },
		}
		for mapId, expected in want do
			local found: any = nil
			for _, each in (D.Maps :: any)[mapId].monsters do
				if each.id == expected.id then
					found = each
				end
			end
			T.ok(found ~= nil, mapId .. " has " .. expected.id)
			T.eq(found.role, expected.role)
			T.eq(found.name, expected.name)
			T.eq(found.cost, 2)
			T.eq(found.skills[1], expected.skill)
			T.eq(found.unlock, "NewRegulars")
			local look: any = D.Looks[expected.id]
			T.ok(look ~= nil and look.mesh ~= nil and look.texture ~= nil, expected.id .. " has its model")
			T.eq(look.clips, expected.name)
		end
		T.eq(D.Unlock.NewRegulars, 6)
		T.eq(D.Unlock.Elites, 11)
		T.eq(D.Unlock.TwoElites, 51)
		T.eq(Config.Combat.Skills.spore_burst_rush.radius, 5)
		T.eq(Config.Combat.Skills.cinder_rush.radius, 4)
	end)

	-- ===== the planner =====

	T.test(
		"a monster whose look has no mesh is in no wave, at any level; with a mesh it is drawn from level 6",
		function()
			local none = looksWith({})
			for _, level in { 1, 6, 11, 30, 51, 120 } do
				for wave = 1, D.Waves do
					for seed = 1, 20 do
						for _, mapId in D.MapOrder do
							for _, monster in Dungeon.plan(mapId, level, wave, seed, { looks = none }) do
								T.ok(not NEW[monster.defId], monster.defId .. " has no model yet")
							end
						end
					end
				end
			end
			local looks = looksWith(ALL)
			local seen: { [string]: boolean } = {}
			for level = 1, 5 do
				for wave = 1, D.Waves do
					for seed = 1, 30 do
						for _, mapId in D.MapOrder do
							for _, monster in Dungeon.plan(mapId, level, wave, seed, { looks = looks }) do
								T.ok(not NEW[monster.defId], "not before level 6: " .. monster.defId)
							end
						end
					end
				end
			end
			for _, level in { 6, 11, 51 } do
				for wave = 1, D.Waves do
					for seed = 1, 30 do
						for _, mapId in D.MapOrder do
							for _, monster in Dungeon.plan(mapId, level, wave, seed, { looks = looks }) do
								if NEW[monster.defId] then
									seen[monster.defId] = true
								end
							end
						end
					end
				end
			end
			for id in NEW do
				T.ok(seen[id], id .. " is drawn once its model is there")
			end
			-- one model given: only that one
			local only = looksWith({ "ice_sleet" })
			for seed = 1, 30 do
				for wave = 1, D.Waves do
					for _, mapId in D.MapOrder do
						for _, monster in Dungeon.plan(mapId, 20, wave, seed, { looks = only }) do
							T.ok(not NEW[monster.defId] or monster.defId == "ice_sleet", monster.defId)
						end
					end
				end
			end
		end
	)

	T.test("the open world's zones and packs take none of the new regulars or elites", function()
		local looks = looksWith(ALL)
		for seed = 1, 30 do
			for wave = 1, D.Waves do
				for _, mapId in D.MapOrder do
					for _, monster in Dungeon.plan(mapId, 60, wave, seed, { looks = looks, world = true }) do
						T.ok(not NEW[monster.defId], monster.defId)
						T.ok(monster.tier ~= "elite", "no elite in the open world")
					end
				end
			end
		end
		for _, mapId in D.MapOrder do
			for _, def in WorldPacks.roster(mapId) do
				T.ok(not NEW[def.id], def.id .. " is not in a pack")
			end
		end
	end)

	T.test("elites: one on waves 3, 7 and 9 from level 11, two on 7 and 9 from level 51, none elsewhere", function()
		local function count(level: number, wave: number, seed: number): number
			local elites = 0
			for _, monster in Dungeon.plan("meadow", level, wave, seed) do
				if monster.tier == "elite" then
					elites += 1
				end
			end
			return elites
		end
		for seed = 1, 40 do
			for wave = 1, D.Waves do
				for _, level in { 1, 6, 10 } do
					T.eq(count(level, wave, seed), 0, `no elite on level {level}`)
				end
				local one = table.find(D.EliteWaves, wave) ~= nil
				local two = table.find(D.TwoEliteWaves, wave) ~= nil
				for _, level in { 11, 20, 50 } do
					T.eq(count(level, wave, seed), if one then 1 else 0, `level {level} wave {wave}`)
				end
				for _, level in { 51, 100, 200 } do
					T.eq(count(level, wave, seed), if two then 2 elseif one then 1 else 0, `level {level} wave {wave}`)
				end
			end
		end
	end)

	T.test(
		"an elite is a regular with a seeded affix: HP x2, attack x1.2, size x1.25, cost x2, inside the budget",
		function()
			local E = D.Elite
			local affixes: { [string]: number } = {}
			for seed = 1, 60 do
				for _, wave in { 3, 7, 9 } do
					local crowd = Dungeon.plan("meadow", 60, wave, seed)
					local cost = 0
					for _, monster in crowd do
						local def = defOf(monster.defId)
						T.ok(def.role ~= "miniboss" and def.role ~= "boss", "an elite is a regular")
						if monster.tier == "elite" then
							cost += def.cost * E.CostFactor
							affixes[monster.affix :: string] = (affixes[monster.affix :: string] or 0) + 1
							T.eq(monster.size, E.Size)
							local plain =
								Dungeon.monster(def, monster.level, wave, monster.id, nil, Dungeon.mainLevel(60))
							T.near(monster.hp, plain.hp * E.Hp, 1e-9)
							T.near(monster.attack, plain.attack * E.Attack, 1e-9)
							T.near(monster.defence, plain.defence, 1e-9)
							T.eq(plain.tier, "regular")
							T.eq(plain.size, 1)
							T.eq(plain.affix, nil)
						else
							cost += def.cost
							T.eq(monster.tier, "regular")
							T.eq(monster.affix, nil)
						end
					end
					T.ok(cost <= (Dungeon.budget(wave) :: number), `wave {wave} fits its budget with its elites`)
					-- the same seed, the same wave, the same affixes
					local again = Dungeon.plan("meadow", 60, wave, seed)
					for index, monster in crowd do
						T.eq(again[index].defId, monster.defId)
						T.eq(again[index].affix, monster.affix)
						T.eq(again[index].level, monster.level)
					end
				end
			end
			for _, name in E.Affixes do
				T.ok((affixes[name] or 0) > 0, name .. " is drawn")
			end
			T.eq(#E.Affixes, 3)
		end
	)

	T.test("an elite that does not fit the budget is not forced in", function()
		local was = D.Elite.CostFactor
		D.Elite.CostFactor = 1000
		for seed = 1, 20 do
			for _, wave in { 3, 7, 9 } do
				local crowd = Dungeon.plan("meadow", 60, wave, seed)
				T.ok(#crowd > 0, "the wave is still a crowd")
				for _, monster in crowd do
					T.eq(monster.tier, "regular")
				end
			end
		end
		D.Elite.CostFactor = was
	end)

	T.test("every monster the planner sends carries its tier: regular, elite, mini, local", function()
		local mini = Dungeon.plan("lava", 30, D.MiniBossWave, 7)[1]
		local boss = Dungeon.plan("lava", 30, D.BossWave, 7)[1]
		T.eq(mini.tier, "mini")
		T.eq(boss.tier, "local")
		T.eq(mini.size, 1)
		T.eq(boss.affix, nil)
		local tiers: { [string]: boolean } = {}
		for wave = 1, D.Waves do
			for _, monster in Dungeon.plan("lava", 30, wave, 7) do
				tiers[monster.tier] = true
			end
		end
		T.ok(tiers.regular and tiers.elite and tiers.mini and tiers["local"], "all four on one level")
	end)

	T.test("an elite's coins come twice as many, a split copy drops nothing", function()
		local def = defOf("green_bristle")
		local plain = Dungeon.monster(def, 10, 3, "x")
		local elite = Dungeon.monster(def, 10, 3, "x", nil, nil, "swift")
		local copy = table.clone(plain)
		copy.copy = true
		local richer = false
		for seed = 1, 200 do
			local a = Dungeon.rollDrops(def, 10, "x", seed, "meadow", plain)
			local b = Dungeon.rollDrops(def, 10, "x", seed, "meadow", elite)
			T.eq(#Dungeon.rollDrops(def, 10, "x", seed, "meadow", copy), 0, "a copy drops nothing")
			T.eq(#a, #b, "the same lines drop")
			for index, drop in a do
				if drop.item == "coins" then
					T.eq(b[index].amount, math.floor(drop.amount * D.Elite.Coins + 0.5))
					richer = true
				else
					T.eq(b[index].amount, drop.amount)
				end
			end
		end
		T.ok(richer, "coins dropped")
	end)

	-- ===== the splitter =====

	local function splitter(id: string, hp: number?): any
		return fighter(id, "melee", { hp = hp or 100, skills = { "bristle_divide" }, defRole = "splitter" })
	end

	T.test(
		"a splitter at 25% HP stands a marked 1.2 s wind-up out and is replaced by two copies of 25% each",
		function()
			local fight = Combat.new({ fighter("s") }, { splitter("f") }, Rng.new(4))
			local f = unitOf(fight, "f")
			T.eq(#f.skills, 0, "the split is a passive, not taken in turn")
			-- (above the line nothing happens)
			f.hp = 26
			-- (a blow of the squad always stings for something: its health is held at 26%)
			for _, event in
				run(fight, 3, function()
					f.hp = 26
				end)
			do
				T.ok(
					event.kind ~= "split" and event.skill ~= "bristle_divide",
					`26% of its health: no split, no wind-up: {event.kind} {event.from} {event.to} {event.skill}`
				)
			end
			f.hp = 25
			local events = run(fight, 0.1)
			local aim: any = nil
			for _, event in events do
				if event.kind == "aim" and event.from == "f" then
					aim = event
				end
			end
			T.ok(aim ~= nil, "the wind-up is announced")
			T.eq(aim.to, "f")
			T.eq(aim.skill, "bristle_divide")
			T.near(aim.seconds, 1.2, 1e-9)
			local started = fight.seconds
			local split: any = nil
			for _ = 1, 40 do
				for _, event in Combat.step(fight, DT) do
					if event.kind == "split" then
						split = event
						T.near(fight.seconds - started, 1.2, DT + 1e-6)
					end
				end
			end
			T.ok(split ~= nil, "it divides")
			T.eq(split.from, "f")
			T.eq(split.to, "f")
			T.eq(#split.copies, 2)
			T.eq(f.hp, 0, "the splitter is replaced")
			for index, copy in split.copies do
				local body = unitOf(fight, copy.id)
				T.eq(copy.id, "fc" .. index)
				T.eq(body.copy, true)
				T.eq(body.side, "foe")
				T.near(body.maxHp, 100 * D.Split.hp, 1e-9)
				T.near(copy.hp, 100 * D.Split.hp, 1e-9)
				T.eq(body.splitKey, "")
			end
			T.ok(split.copies[1].x ~= split.copies[2].x, "the two stand apart")
			T.eq(living(fight, "foe"), 2)
		end
	)

	T.test("a copy never splits, whatever its health", function()
		local fight = Combat.new({ fighter("s") }, { splitter("f") }, Rng.new(4))
		unitOf(fight, "f").hp = 10
		local events = run(fight, 2)
		local copies: any = nil
		for _, event in events do
			if event.kind == "split" then
				copies = event.copies
			end
		end
		T.ok(copies ~= nil)
		for _, copy in copies do
			unitOf(fight, copy.id).hp = 1
		end
		for _, event in run(fight, 6) do
			T.ok(event.kind ~= "split" and not (event.kind == "aim" and event.to == event.from), "no second split")
		end
		T.eq(living(fight, "foe"), 2)
	end)

	T.test("enough damage in the wind-up kills a splitter first: no copies", function()
		local fight = Combat.new({ fighter("s") }, { splitter("f") }, Rng.new(4))
		local f = unitOf(fight, "f")
		f.hp = 20
		run(fight, 0.1)
		T.ok(f.splitAt > 0, "it is winding up")
		f.hp = 0
		for _, event in run(fight, 3) do
			T.ok(event.kind ~= "split", "no copies")
		end
		T.eq(#fight.units, 2)
		T.eq(living(fight, "foe"), 0)
	end)

	T.test("the cap: a split that would pass MaxAlive does not happen, the splitter keeps fighting", function()
		-- six splitters, all at the line: room for two splits (6 -> 7 -> 8), the other four stay
		local foes: { any } = {}
		for index = 1, 6 do
			table.insert(foes, splitter("f" .. index))
		end
		local fight = Combat.new({ fighter("s") }, foes, Rng.new(9))
		for _, each in fight.units do
			if each.side == "foe" then
				each.hp = 20
			end
		end
		local most, splits = 0, 0
		run(fight, 6, function(events: { any })
			most = math.max(most, living(fight, "foe"))
			for _, event in events do
				if event.kind == "split" then
					splits += 1
				end
			end
		end)
		T.ok(most <= D.MaxAlive, "never more than MaxAlive: " .. most)
		T.eq(splits, 2)
		T.eq(living(fight, "foe"), D.MaxAlive)
		local kept = 0
		for index = 1, 6 do
			if unitOf(fight, "f" .. index).hp > 0 then
				kept += 1
			end
		end
		T.eq(kept, 4, "the four that could not split are still there")
		-- it never tries again, even when room opens
		for _, each in fight.units do
			if each.side == "foe" and each.copy then
				each.hp = 0
			end
		end
		for _, event in run(fight, 4) do
			T.ok(event.kind ~= "split", "no delayed split")
		end
	end)

	T.test("a split that loses its room during the wind-up fizzles", function()
		local foes: { any } = { splitter("f") }
		for index = 1, 6 do
			table.insert(foes, fighter("g" .. index))
		end
		local fight = Combat.new({ fighter("s") }, foes, Rng.new(9))
		local f = unitOf(fight, "f")
		f.hp = 20
		run(fight, 0.1)
		T.ok(f.splitAt > 0, "7 stand: it has room, and winds up")
		Combat.add(fight, fighter("late"), "foe")
		for _, event in run(fight, 3) do
			T.ok(event.kind ~= "split", "the queue took its room")
		end
		T.ok(f.hp > 0, "it keeps fighting")
		T.eq(living(fight, "foe"), 8)
	end)

	-- ===== the bomber =====

	T.test("a bomber rushes its target, bursts in the monster's radius on it and is spent", function()
		for _, id in { "dark_sporepop", "lava_cinder" } do
			local def = defOf(id)
			local key = def.skills[1]
			local skill = Config.Combat.Skills[key]
			local squad = { fighter("a", "melee", { x = 0, z = 0 }), fighter("b", "melee", { x = 2, z = 0 }) }
			table.insert(squad, fighter("c", "melee", { x = 0, z = 60 }))
			local bomber =
				fighter("f", "melee", { attack = 100, skills = def.skills, defRole = def.role, x = 12, z = 0 })
			local fight = Combat.new(squad, { bomber }, Rng.new(3), { moves = true })
			local f = unitOf(fight, "f")
			T.near(f.moveMul, skill.rush, 1e-9)
			local burst: any = nil
			local hits: { any } = {}
			local fallen: any = nil
			local aimedAt = 0
			for _ = 1, math.floor(20 / DT) do
				for _, event in Combat.step(fight, DT) do
					if event.kind == "aim" and event.from == "f" then
						aimedAt = fight.seconds
					elseif event.kind == "burst" then
						burst = event
						T.near(fight.seconds - aimedAt, skill.windup, DT + 1e-6)
					elseif event.kind == "hit" and event.from == "f" and event.skill == key then
						local victim = unitOf(fight, event.to)
						table.insert(hits, { event = event, x = victim.x, z = victim.z })
					elseif event.kind == "fallen" and event.to == "f" then
						fallen = event
					end
				end
				if fallen then
					break
				end
			end
			T.ok(burst ~= nil, id .. " bursts")
			T.eq(burst.radius, skill.radius)
			T.eq(burst.skill, key)
			T.eq(burst.from, "f")
			T.ok(#hits >= 1, "it hits its target at least")
			for _, hit in hits do
				T.ok(
					math.sqrt((hit.x - burst.x) ^ 2 + (hit.z - burst.z) ^ 2) <= skill.radius + 0.6,
					id .. " hits only inside its radius"
				)
				T.ok(hit.event.to ~= "c", "the far slime is not touched")
				T.ok(hit.event.splash, "a burst is an area")
			end
			T.ok(fallen ~= nil, "it dies in its burst")
			T.eq(fallen.skill, key)
			T.eq(f.hp, 0)
			T.eq(living(fight, "foe"), 0)
		end
	end)

	-- ===== the binder =====

	local function binderFight(): any
		local squad = { fighter("a", "melee", { x = 0, z = 0 }), fighter("b", "melee", { x = 1, z = 0 }) }
		local binder =
			fighter("f", "ranged", { attack = 1, skills = { "ice_slick" }, defRole = "binder", x = 14, z = 0 })
		return Combat.new(squad, { binder }, Rng.new(5), { moves = true })
	end

	T.test("a binder marks a circle under a target: slimes inside run 40% slower, those outside do not", function()
		local B = D.Binder
		local fight = binderFight()
		-- a third slime far from any puddle
		Combat.add(fight, fighter("far", "melee", { x = 0, z = -50 }), "squad")
		local puddle: any = nil
		local aimed = false
		local checked = false
		local castAt = 0
		run(fight, 40, function(events: { any })
			for _, event in events do
				if event.kind == "aim" and event.from == "f" and event.skill == "ice_slick" then
					aimed = true
				elseif event.kind == "puddle" and not puddle then
					puddle = event
					castAt = fight.seconds
					T.ok(aimed, "the puddle was announced (marked) first")
				end
			end
			-- (the puddle bites on the step after it is cast)
			if puddle and not checked and fight.seconds > castAt then
				checked = true
				T.eq(puddle.radius, B.radius)
				T.eq(puddle.seconds, B.seconds)
				T.eq(puddle.skill, "ice_slick")
				local inside = 0
				for _, each in fight.units do
					if each.side == "squad" then
						if dist(each, puddle.x, puddle.z) <= B.radius then
							inside += 1
							T.ok(each.slowUntil > fight.seconds, each.id .. " is slowed inside")
							T.near(each.slowBy, B.slow, 1e-9)
						else
							T.ok(each.slowUntil <= fight.seconds, each.id .. " is not slowed outside")
						end
					end
				end
				T.ok(inside >= 1, "the target stands in it")
			end
		end)
		T.ok(puddle ~= nil, "it casts")
	end)

	T.test("a puddle slows for its seconds, then the slow lingers and ends", function()
		local B = D.Binder
		local fight = binderFight()
		local at: number? = nil
		local victim: any = nil
		local slowedFor = 0
		local ended: boolean? = nil
		run(fight, 40, function(events: { any })
			for _, event in events do
				if event.kind == "puddle" and not at then
					at = fight.seconds
					victim = unitOf(fight, event.to)
					victim.x, victim.z = event.x, event.z
				end
			end
			if at and fight.seconds <= (at :: number) + B.seconds + 1 then
				if victim.slowUntil > fight.seconds then
					slowedFor = fight.seconds - (at :: number)
				end
			elseif at and ended == nil and fight.seconds <= (at :: number) + B.seconds + B.linger + 2 then
				-- (the binder may cast again later: only the first puddle's end is looked at)
				ended = victim.slowUntil <= fight.seconds
			end
		end)
		T.ok(at ~= nil)
		T.ok(
			slowedFor >= B.seconds - 0.2 and slowedFor <= B.seconds + B.linger + 0.2,
			"slowed about its seconds: " .. slowedFor
		)
		T.eq(ended, true, "the slow ended")
	end)

	T.test("at most two puddles of one binder stand at a time", function()
		local B = D.Binder
		local was = B.seconds
		B.seconds = 1000
		local fight = binderFight()
		local casts = 0
		local standing = 0
		run(fight, 80, function(events: { any })
			for _, event in events do
				if event.kind == "puddle" then
					casts += 1
				end
			end
			standing = math.max(standing, #fight.puddles)
		end)
		B.seconds = was
		T.eq(casts, B.maxPuddles, "two puddles, then none")
		T.ok(standing <= B.maxPuddles, "never more than two stand: " .. standing)
	end)

	-- ===== the elite affixes =====

	local function elite(id: string, affix: string, extra: { [string]: any }?): any
		local out = fighter(id, "melee", { affix = affix, defRole = "raider" })
		for key, value in extra or {} do
			out[key] = value
		end
		return out
	end

	T.test("Swift: it walks 1.2 x as fast and its beat is 1.2 x as fast", function()
		local E = D.Elite.swift
		local fight = Combat.new({ fighter("s") }, { elite("fast", "swift"), fighter("slow") }, Rng.new(8))
		local fast, slow = unitOf(fight, "fast"), unitOf(fight, "slow")
		T.near(fast.moveMul, E.move, 1e-9)
		T.near(fast.beatMul, E.attackSpeed, 1e-9)
		T.eq(slow.moveMul, 1)
		T.eq(slow.beatMul, 1)
		local blows = { fast = 0, slow = 0 }
		for _, event in run(fight, 60) do
			if event.kind == "hit" or event.kind == "dodge" then
				if event.from == "fast" then
					blows.fast += 1
				elseif event.from == "slow" then
					blows.slow += 1
				end
			end
		end
		T.ok(blows.fast > blows.slow * 1.1, `{blows.fast} blows against {blows.slow}`)
		-- walking: from the same distance it arrives sooner
		local function arrival(affix: string?): number
			local walker = fighter("w", "melee", { x = 0, z = 0, affix = affix })
			local start = Combat.new(
				{ walker },
				{ fighter("t", "melee", { x = 80, z = 0, speed = 0 }) },
				Rng.new(2),
				{ moves = true }
			)
			local me = unitOf(start, "w")
			-- (the target stays put: it is the one that is not walking, its place is pinned each step)
			for _ = 1, 4000 do
				unitOf(start, "t").x = 80
				Combat.step(start, DT)
				if math.abs(me.x - 80) <= Config.Dungeon.Move.MeleeStuds + 0.5 then
					return start.seconds
				end
			end
			return math.huge
		end
		T.ok(arrival("swift") < arrival(nil), "it arrives sooner")
	end)

	T.test("Warded: a shield of 20% max HP that comes back after 8 s without taking a blow", function()
		local E = D.Elite.warded
		local fight = Combat.new(
			{ fighter("s", "melee", { x = 0, z = 0 }) },
			{ elite("f", "warded", { hp = 100, x = 1000, z = 0 }) },
			Rng.new(8),
			{ moves = true }
		)
		local f = unitOf(fight, "f")
		T.near(f.barrier, 100 * E.shield, 1e-9)
		T.near(f.ward, 100 * E.shield, 1e-9)
		T.eq(f.wardBack, E.back)
		-- (far apart: nothing strikes while the clock runs)
		f.barrier = 1
		f.hurtAt = fight.seconds
		run(fight, E.back - 0.5)
		T.near(f.barrier, 1, 1e-9, "not back before its time")
		local shown = false
		for _, event in run(fight, 1) do
			if event.kind == "status" and event.to == "f" and event.status == "warded" and event.seconds > 0 then
				shown = true
			end
		end
		T.near(f.barrier, f.ward, 1e-9)
		T.ok(shown, "the shield shows again")
		-- a blow takes it down, and resets the quiet time
		local near = Combat.new(
			{ fighter("s2", "melee", { attack = 100, x = 0, z = 0 }) },
			{ elite("e", "warded", { hp = 1000, x = 2, z = 0 }) },
			Rng.new(8),
			{ moves = true }
		)
		local absorbed = 0
		for _, event in run(near, 6) do
			if event.kind == "hit" and event.to == "e" and event.absorbed then
				absorbed += event.absorbed
			end
		end
		T.ok(absorbed > 0, "the shield took blows first")
		T.ok(unitOf(near, "e").hurtAt > 0)
	end)

	T.test("Volatile: it bursts on death, 4 studs, 70% of its attack", function()
		local E = D.Elite.volatile
		local squad =
			{ fighter("b", "melee", { attack = 1e6, x = 3, z = 0 }), fighter("c", "melee", { x = 0, z = 40 }) }
		local foe = elite("f", "volatile", { attack = 100, hp = 10, x = 2, z = 0 })
		local fight = Combat.new(squad, { foe }, Rng.new(6), { moves = true })
		local burst: any = nil
		local hits: { any } = {}
		local fell = false
		local f, b, c = unitOf(fight, "f"), unitOf(fight, "b"), unitOf(fight, "c")
		-- (the killer strikes from 6 studs, outside the burst: b is kept beside the elite and c far from it)
		local events = run(fight, 20, function()
			if f.hp > 0 then
				b.x, b.z = f.x + 1, f.z
				c.x, c.z = f.x + 30, f.z
			end
		end)
		for _, event in events do
			if event.kind == "fallen" and event.to == "f" then
				fell = true
			elseif event.kind == "burst" then
				burst = event
			elseif event.kind == "hit" and event.skill == "volatile_burst" then
				table.insert(hits, event)
			end
		end
		T.ok(fell, "it fell")
		T.ok(burst ~= nil, "and burst")
		T.eq(burst.radius, E.radius)
		T.eq(burst.skill, "volatile_burst")
		local where = ""
		for _, each in fight.units do
			where ..= `{each.id}@{each.x},{each.z} `
		end
		T.ok(#hits >= 1, `the burst hit someone: {where} burst@{burst.x},{burst.z}`)
		for _, hit in hits do
			T.ok(hit.to ~= "c", "the far slime is safe")
			T.near(hit.amount, Combat.damage(100, 0) * E.factor, 1e-6)
		end
		-- once
		local bursts = 0
		for _, event in run(fight, 3) do
			if event.kind == "burst" then
				bursts += 1
			end
		end
		T.eq(bursts, 0)
	end)

	T.test("a plain monster is unchanged: no shield, no burst, no split", function()
		local fight = Combat.new({ fighter("s") }, { fighter("f") }, Rng.new(1))
		local f = unitOf(fight, "f")
		T.eq(f.barrier, 0)
		T.eq(f.ward, 0)
		T.eq(f.boom, nil)
		T.eq(f.splitKey, "")
		T.eq(f.moveMul, 1)
		T.eq(#fight.puddles, 0)
	end)
end
