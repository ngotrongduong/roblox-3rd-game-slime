--!strict
-- Bosses' area specials (kind "area", docs/WEAPONS.md §5e): the charge fixes the ground, the release flies, the blow lands
-- on whoever stands there; the shapes, the pick by the fight, slimes stepping off in time, a charge, a throw and a toss.
-- The skills here are made up for the test (put in Config.Combat.Skills and taken out again).
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Dungeon = require("../../src/shared/Dungeon")
local Rng = require("../../src/shared/Rng")

local DT = 0.05
local Skills = Config.Combat.Skills :: any

local function slime(id: string, x: number, z: number, extra: { [string]: any }?): any
	local out: any = { id = id, attack = 10, defence = 0, speed = 0, hp = 1e6, x = x, z = z }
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

-- (a slime that stands still and never strikes)
local function freeze(u: any)
	u.aimed, u.cooldown = true, 1e9
end

local function run(fight: any, seconds: number): { any }
	local all: { any } = {}
	for _ = 1, math.floor(seconds / DT + 0.5) do
		for _, event in Combat.step(fight, DT) do
			(event :: any).at = fight.seconds
			table.insert(all, event)
		end
	end
	return all
end

local function area(spec: { [string]: any }): any
	-- (no `every`: a special picked by the fight has none, 2026-11-26 a Studio run crashed on it)
	local out: any = { kind = "area", name = "Test Area", factor = 1, windup = 1, cooldown = 6 }
	for key, value in spec do
		out[key] = value
	end
	return out
end

local function boss(keys: { string }): any
	return { id = "b", attack = 10, defence = 0, speed = 0, hp = 1e9, kind = "melee", skills = keys }
end

-- A boss at the middle with skills `keys` (made up as `specs`), its target the first slime; the slimes stand still unless
-- named in `moving`.
local function bossFight(
	specs: { [string]: any },
	keys: { string },
	squad: { any },
	moving: { [string]: boolean }?
): any
	for key, spec in specs do
		Skills[key] = spec
	end
	local fight = Combat.new(squad, { boss(keys) }, Rng.new(5), { moves = true })
	for _, each in squad do
		if not (moving and moving[each.id]) then
			freeze(unitOf(fight, each.id))
		end
	end
	unitOf(fight, "b").target = unitOf(fight, squad[1].id)
	return fight
end

local function drop(specs: { [string]: any })
	for key in specs do
		Skills[key] = nil
	end
end

-- Who the skill struck, and how often.
local function struck(events: { any }, key: string): { [string]: number }
	local out: { [string]: number } = {}
	for _, event in events do
		if event.kind == "hit" and event.skill == key then
			out[event.to] = (out[event.to] or 0) + 1
		end
	end
	return out
end

return function(T: any)
	T.test("each shape strikes the foes on its ground and nobody off it", function()
		local function hits(spec: any, squad: { any }): { [string]: number }
			local specs = { t_area = area(spec) }
			local fight = bossFight(specs, { "t_area" }, squad)
			local out = struck(run(fight, 7), "t_area")
			drop(specs)
			return out
		end
		-- a cone from the boss toward its target: in front yes, beside and behind no
		local cone = hits({ shape = "cone", length = 10, angle = 60 }, {
			slime("t", 4, 0),
			slime("a", 9, 1),
			slime("s", 0, 8),
			slime("k", -4, 0),
		})
		T.eq(cone.t, 1, "the target in front")
		T.eq(cone.a, 1, "and one farther in the cone")
		T.eq(cone.s, nil, "not one beside")
		T.eq(cone.k, nil, "nor one behind")
		-- a ring round the boss: its middle is safe
		local ring = hits(
			{ shape = "ring", at = "self", inner = 4, radius = 8 },
			{ slime("t", 3, 0), slime("a", 6, 0), slime("f", 10, 0) }
		)
		T.eq(ring.t, nil, "close in is safe")
		T.eq(ring.a, 1, "on the ring is struck")
		T.eq(ring.f, nil, "outside is safe")
		-- a line from the boss through its target, `width` wide
		local line = hits(
			{ shape = "line", length = 12, width = 2 },
			{ slime("t", 4, 0), slime("a", 8, 0.5), slime("s", 8, 3) }
		)
		T.eq(line.t, 1)
		T.eq(line.a, 1, "on the line behind the target")
		T.eq(line.s, nil, "off the line")
		-- spots under the two farthest foes
		local spots = hits(
			{ shape = "spots", at = "far", count = 2, radius = 2 },
			{ slime("t", 4, 0), slime("a", 9, 0), slime("f", 12, 4) }
		)
		T.eq(spots.t, nil, "the near one has no spot")
		T.eq(spots.a, 1)
		T.eq(spots.f, 1)
	end)

	T.test("the ground is fixed as the charge begins: a target that walks off is missed", function()
		local specs = { t_area = area({ shape = "circle", at = "target", radius = 3 }) }
		local fight = bossFight(specs, { "t_area" }, { slime("t", 4, 0), slime("a", 5, 1) })
		local aimed = false
		for _ = 1, 200 do
			for _, event in Combat.step(fight, DT) do
				if event.kind == "aim" and event.skill == "t_area" then
					aimed = true
					T.ok(event.zone ~= nil and (event.zone :: any).shape == "circle", "the aim carries its ground")
				end
			end
			if aimed then
				break
			end
		end
		T.ok(aimed, "the special was announced")
		unitOf(fight, "t").x = 10
		local hit = struck(run(fight, 2), "t_area")
		drop(specs)
		T.eq(hit.t, nil, "the target walked off and is missed")
		T.eq(hit.a, 1, "the one still there is struck")
	end)

	T.test("the blow lands when the release arrives, a spot `stagger` after the one before", function()
		local specs = {
			t_area = area({ shape = "spots", count = 2, radius = 2, windup = 1.2, travel = 0.5, stagger = 0.3 }),
		}
		local fight = bossFight(specs, { "t_area" }, { slime("t", 4, 0), slime("a", -6, 0) })
		local events = run(fight, 7)
		drop(specs)
		local aimAt: number?, releaseAt: number? = nil, nil
		local hits: { number } = {}
		for _, event in events do
			if event.skill == "t_area" then
				if event.kind == "aim" and not aimAt then
					aimAt = event.at
				elseif event.kind == "release" and not releaseAt then
					releaseAt = event.at
					T.near(event.seconds, 0.5, 1e-9, "the release says how long it flies")
				elseif event.kind == "hit" then
					table.insert(hits, event.at)
				end
			end
		end
		T.ok(aimAt ~= nil and releaseAt ~= nil, "aimed and released")
		T.near((releaseAt :: number) - (aimAt :: number), 1.2, DT + 1e-6, "the whole charge")
		T.eq(#hits, 2)
		T.near(hits[1] - (releaseAt :: number), 0.5, DT + 1e-6, "then its flight")
		T.near(hits[2] - hits[1], 0.3, DT + 1e-6, "and the next spot after it")
	end)

	T.test("a boss picks the special the fight asks for, ready, never two within BossSkillGap", function()
		local specs = {
			t_ring = area({ shape = "ring", at = "self", inner = 4, radius = 8, cooldown = 5 }),
			t_bite = { kind = "single", name = "Test Bite", every = 1, factor = 2, windup = 0.6, cooldown = 2 },
		}
		-- its target close in, nobody on the ring: the ring is never worth it, the bite is
		local fight = bossFight(specs, { "t_ring", "t_bite" }, { slime("t", 3, 0) })
		local aims: { number } = {}
		for _, event in run(fight, 20) do
			if event.kind == "aim" and event.skill then
				T.eq(event.skill, "t_bite", "only the bite")
				table.insert(aims, event.at)
			end
		end
		T.ok(#aims >= 3, "the bite again and again: " .. #aims)
		for index = 2, #aims do
			T.ok(aims[index] - aims[index - 1] >= Config.Dungeon.BossSkillGap - DT - 1e-6, "kept apart")
		end
		-- a slime on the ring: the ring, first in the list, comes as soon as it is ready
		local ringed = bossFight(specs, { "t_ring", "t_bite" }, { slime("t", 3, 0), slime("a", 6, 0) })
		local ringAt: number? = nil
		for _, event in run(ringed, 10) do
			if event.kind == "aim" and event.skill == "t_ring" and not ringAt then
				ringAt = event.at
			end
		end
		drop(specs)
		local ready = Config.Combat.OpeningCooldown + 5 * Config.Classes.OpeningShare
		T.ok(
			ringAt ~= nil and (ringAt :: number) < ready + Config.Dungeon.BossSkillGap + 1,
			"the ring at " .. tostring(ringAt)
		)
	end)

	T.test("a classed slime steps off an area's ground in time, even the boss's target", function()
		local specs = { t_area = area({ shape = "circle", at = "target", radius = 4, windup = 1.5 }) }
		local fight = bossFight(
			specs,
			{ "t_area" },
			{ slime("w", 4, 0, { class = "warrior", role = "warrior", skills = {}, speed = 20 }) },
			{ w = true }
		)
		local w = unitOf(fight, "w")
		w.skillReady.dash_strike = 1e9
		local aimed = false
		local hit = 0
		for _ = 1, 160 do
			for _, event in Combat.step(fight, DT) do
				if event.kind == "aim" and event.skill == "t_area" and not aimed then
					aimed = true
					-- (its own blow not yet announced: a fighter winding up stands still)
					w.aimed, w.cooldown = false, 5
				elseif event.kind == "hit" and event.skill == "t_area" then
					hit += 1
				end
			end
		end
		drop(specs)
		T.ok(aimed, "the boss charged it")
		T.eq(hit, 0, "the Warrior was off it as it landed")
	end)

	T.test("a charge rushes its line, strikes the end one at `tip` and throws everyone struck off it", function()
		local specs = {
			t_area = area({
				shape = "line",
				length = 20,
				width = 6,
				travel = 0.5,
				rush = 14,
				tip = 3,
				throw = 4,
			}),
		}
		local fight = bossFight(specs, { "t_area" }, { slime("t", 5, 0), slime("a", 12, 1) })
		local events = run(fight, 7)
		drop(specs)
		local rushed, thrown, amounts, part = nil, {}, {}, nil
		for _, event in events do
			if event.kind == "release" then
				part = event.zone.parts[1]
			elseif event.kind == "move" and event.from == "b" and event.dash then
				rushed = event
			elseif event.kind == "move" and event.arc and event.arc > 0 then
				thrown[event.from] = event
			elseif event.kind == "hit" and event.skill == "t_area" then
				amounts[event.to] = event.amount
			end
		end
		T.ok(rushed ~= nil and part ~= nil, "the boss charged")
		local r, p = rushed :: any, part :: any
		T.near(math.sqrt((r.tx - r.x) ^ 2 + (r.tz - r.z) ^ 2), 14, 1e-6, "14 studs along its line")
		T.near(r.tx - p.x, p.dx * 14, 1e-6)
		T.ok(amounts.a > amounts.t * 2, "the one at the end struck hardest")
		for _, id in { "t", "a" } do
			local u = unitOf(fight, id)
			T.ok(thrown[id] ~= nil, id .. " thrown")
			local across = math.abs((u.x - p.x) * p.dz - (u.z - p.z) * p.dx)
			T.ok(across > 3 + 4 - 1e-6, id .. " off the line: " .. across)
		end
	end)

	T.test("a toss throws its target over the caster to land `toss` studs behind it", function()
		local specs = {
			t_toss = { kind = "single", name = "Test Toss", factor = 1, windup = 1, toss = 12, cooldown = 6 },
		}
		local fight = bossFight(specs, { "t_toss" }, { slime("t", 5, 0) })
		local events = run(fight, 7)
		drop(specs)
		local tossed = nil
		for _, event in events do
			if event.kind == "move" and event.from == "t" and event.arc then
				tossed = event
			end
		end
		T.ok(tossed ~= nil and (tossed :: any).arc > 10, "tossed high")
		T.near(unitOf(fight, "t").x, -12, 1e-6, "behind the boss")
	end)

	T.test("every region's boss and mini-boss lands each of its own specials on a squad spread out", function()
		local defs = {}
		for _, map in { "meadow", "mushroom", "lava", "ice" } do
			for _, def in Config.Dungeon.Maps[map].monsters do
				table.insert(defs, def)
			end
		end
		for _, def in defs do
			if def.role == "boss" or def.role == "miniboss" then
				-- (they walk and strike as slimes do: a charge's throw must not leave them scattered for good)
				local squad = {}
				-- (one behind the boss, for a flash thrown back)
				for index, at in { { 4, 0 }, { 6, 2 }, { 5, -3 }, { 16, 0 }, { 18, 5 }, { -5, 1 } } do
					table.insert(squad, slime("s" .. index, at[1], at[2], { speed = 3 }))
				end
				local fight = Combat.new(squad, { boss(def.skills) }, Rng.new(5), { moves = true })
				local events = run(fight, 60)
				for _, key in def.skills do
					T.ok(Skills[key] ~= nil and Skills[key].cooldown ~= nil, key .. " is picked by the fight")
					if Skills[key].kind == "shell" then
						local wrapped = false
						for _, event in events do
							if event.kind == "status" and event.status == "warded" and event.skill == key then
								wrapped = true
							end
						end
						T.ok(wrapped, def.name .. " wraps itself in " .. key)
					else
						T.ok(next(struck(events, key)) ~= nil, def.name .. " lands " .. key)
					end
				end
			end
		end
	end)

	T.test("a map's two mini-bosses and two bosses take turns by level, once both have a model", function()
		local mini, boss = Config.Dungeon.MiniBossWave, Config.Dungeon.BossWave
		T.eq(Dungeon.plan("meadow", 1, mini, 1)[1].defId, "green_turtle")
		T.eq(Dungeon.plan("meadow", 2, mini, 1)[1].defId, "green_moss")
		T.eq(Dungeon.plan("meadow", 1, boss, 1)[1].defId, "green_boar")
		T.eq(Dungeon.plan("meadow", 2, boss, 1)[1].defId, "green_thorn")
		T.eq(Dungeon.plan("meadow", 3, boss, 1)[1].defId, "green_boar")
		-- with no models at all, the first of the role
		T.eq(Dungeon.plan("meadow", 2, boss, 1, { looks = {} })[1].defId, "green_boar")
		T.eq(Dungeon.plan("mushroom", 1, mini, 1)[1].defId, "dark_wyrm")
		T.eq(Dungeon.plan("mushroom", 2, mini, 1)[1].defId, "dark_dusk")
		T.eq(Dungeon.plan("mushroom", 1, boss, 1)[1].defId, "dark_bear")
		T.eq(Dungeon.plan("mushroom", 2, boss, 1)[1].defId, "dark_veil")
		T.eq(Dungeon.plan("lava", 1, mini, 1)[1].defId, "lava_bull")
		T.eq(Dungeon.plan("lava", 2, mini, 1)[1].defId, "lava_ember")
		T.eq(Dungeon.plan("lava", 1, boss, 1)[1].defId, "lava_golem")
		T.eq(Dungeon.plan("lava", 2, boss, 1)[1].defId, "lava_crucible")
		T.eq(Dungeon.plan("ice", 1, mini, 1)[1].defId, "ice_mammoth")
		T.eq(Dungeon.plan("ice", 2, mini, 1)[1].defId, "ice_glaze")
		T.eq(Dungeon.plan("ice", 1, boss, 1)[1].defId, "ice_yeti")
		T.eq(Dungeon.plan("ice", 2, boss, 1)[1].defId, "ice_glacier")
	end)

	T.test("`back` turns a cone behind the caster and `lanes` lays lines side by side, `gap` apart", function()
		local function hits(spec: any, squad: { any }): { [string]: number }
			local specs = { t_area = area(spec) }
			local fight = bossFight(specs, { "t_area" }, squad)
			local out = struck(run(fight, 7), "t_area")
			drop(specs)
			return out
		end
		local back = hits(
			{ shape = "cone", back = true, length = 10, angle = 90, least = 1 },
			{ slime("t", 4, 0), slime("k", -5, 0) }
		)
		T.eq(back.t, nil, "not the target in front")
		T.eq(back.k, 1, "the one behind")
		-- three lanes of 2 studs, 6 apart: on each lane yes, between them no
		local lanes = hits({ shape = "line", lanes = 3, gap = 6, length = 14, width = 2 }, {
			slime("t", 6, 0),
			slime("l", 8, 6),
			slime("r", 8, -6),
			slime("m", 8, 3),
		})
		T.eq(lanes.t, 1, "the middle lane")
		T.eq(lanes.l, 1, "one side lane")
		T.eq(lanes.r, 1, "the other")
		T.eq(lanes.m, nil, "not between them")
		-- with no places, the lanes strike each foe once
		Skills.t_area = area({ shape = "line", lanes = 3, gap = 6, length = 14, width = 2 })
		local squad = { slime("a", 0, 0) }
		local fight = Combat.new(squad, { boss({ "t_area" }) }, Rng.new(5))
		freeze(unitOf(fight, "a"))
		local once = struck(run(fight, 6), "t_area")
		Skills.t_area = nil
		T.eq(once.a, 1, "struck once, not once a lane")
	end)

	T.test("a shell wraps the caster in a barrier of `share` of its health that blows strike first", function()
		local specs = {
			t_shell = { kind = "shell", name = "Test Shell", share = 0.2, seconds = 6, windup = 1, cooldown = 6 },
		}
		local fight = bossFight(specs, { "t_shell" }, { slime("t", 3, 0) })
		local b = unitOf(fight, "b")
		local events = run(fight, 6)
		drop(specs)
		local wrapped = false
		for _, event in events do
			if event.kind == "status" and event.status == "warded" and event.skill == "t_shell" then
				wrapped = true
			end
		end
		T.ok(wrapped, "it wrapped itself")
		T.near(b.barrier, b.maxHp * 0.2, 1e-6, "a fifth of its health")
		T.eq(b.hp, b.maxHp, "nothing struck it yet")
	end)

	T.test("a pool left behind bites whoever stays in it every tick until it dries up", function()
		Skills.t_area = area({
			shape = "spots",
			count = 1,
			radius = 3,
			travel = 0.5,
			linger = 3,
			tick = 1,
			pool = 0.5,
		})
		-- (ready 3.5 s in, lands at 5, bites at 6, 7 and 8; ready again only at 9.5)
		local fight = bossFight({}, { "t_area" }, { slime("t", 6, 0) })
		local events = run(fight, 9)
		Skills.t_area = nil
		local landed, bites = 0, 0
		for _, event in events do
			if event.kind == "hit" and event.skill == "t_area" then
				if event.pool then
					bites += 1
				else
					landed += 1
				end
			end
		end
		T.eq(landed, 1, "it lands once")
		T.eq(bites, 3, "then bites once a second for 3 s")
		T.eq(#fight.pools, 0, "and dries up")
	end)

	T.test("a drain draws its share of the health it took back into the caster", function()
		local specs = {
			t_drain = { kind = "single", name = "Test Drain", factor = 1, windup = 1, drain = 0.5, cooldown = 6 },
		}
		local fight = bossFight(specs, { "t_drain" }, { slime("t", 5, 0) })
		local b = unitOf(fight, "b")
		b.hp = b.maxHp / 2
		local events = run(fight, 6)
		drop(specs)
		local hit, healed = nil, nil
		for _, event in events do
			if event.kind == "hit" and event.skill == "t_drain" then
				hit = event.amount
			elseif event.kind == "heal" and event.skill == "t_drain" then
				healed = event.amount
			end
		end
		T.ok(hit ~= nil and healed ~= nil, "struck and healed")
		T.near(healed :: any, (hit :: any) * 0.5, 1e-6, "half of it back")
	end)

	T.test("a boss passes each phase once as its health falls: harder, a special traded, a monster called", function()
		local fighter = boss({ "briar_arc", "spine_ring" })
		fighter.phases = {
			{ at = 0.6, swap = { briar_arc = "briar_arc_wide" } },
			{ at = 0.3, summon = "green_bristle", harder = 1.2 },
		}
		local fight = Combat.new({ slime("t", 30, 0) }, { fighter }, Rng.new(5), { moves = true })
		freeze(unitOf(fight, "t"))
		local b = unitOf(fight, "b")
		local attack = b.attack
		b.hp = b.maxHp * 0.5
		local first = run(fight, 0.1)
		b.hp = b.maxHp * 0.2
		local second = run(fight, 0.1)
		local later = run(fight, 1)
		local function phases(events: { any }): { any }
			local out = {}
			for _, event in events do
				if event.kind == "phase" then
					table.insert(out, event)
				end
			end
			return out
		end
		T.eq(#phases(first), 1, "the first phase")
		T.ok(table.find(b.skills, "briar_arc_wide") ~= nil and table.find(b.skills, "briar_arc") == nil, "traded")
		T.eq(#phases(second), 1, "the second phase")
		T.eq(phases(second)[1].summon, "green_bristle")
		T.near(b.attack, attack * 1.2, 1e-6, "harder")
		T.eq(#phases(later), 0, "each once")
		-- the monster it calls stands beside it, drops nothing, and is of its map
		local called = Dungeon.summoned("meadow", "green_bristle", b, 10, 20, 2) :: any
		T.ok(called ~= nil and called.copy == true and called.defId == "green_bristle", "a copy of the def")
		T.ok(math.abs(called.x - b.x) > 1, "beside the boss")
		T.eq(Dungeon.summoned("meadow", "no_such", b, 10, 20, 1), nil)
	end)

	T.test("a region boss still standing Enrage.after seconds after it came is enraged, a mini-boss never", function()
		local E = Config.Dungeon.Enrage
		-- (how often it was enraged, and its attack after against before)
		local function after(role: string): (number, number)
			local fighter = boss({})
			fighter.defRole = role
			local fight = Combat.new({ slime("t", 30, 0) }, { fighter }, Rng.new(5), { moves = true })
			freeze(unitOf(fight, "t"))
			local b = unitOf(fight, "b")
			local attack = b.attack
			local enraged = 0
			for _, event in run(fight, E.after + 1) do
				if event.kind == "phase" and event.enraged then
					enraged += 1
					T.ok(event.at >= E.after - 1e-6, "not before")
				end
			end
			return enraged, b.attack / attack
		end
		local count, grew = after("boss")
		T.eq(count, 1, "the boss is enraged once")
		T.near(grew, E.attack, 1e-6)
		T.eq((after("miniboss")), 0, "a mini-boss is not")
	end)

	T.test(
		"every phase of every map's bosses trades for a stronger special it has and calls a monster of its map",
		function()
			for mapId, map in Config.Dungeon.Maps do
				for _, def in map.monsters do
					local last = 1
					for _, phase in def.phases or {} do
						T.ok(phase.at < last, def.id .. " phases go down")
						last = phase.at
						for old, new in phase.swap or {} do
							T.ok(table.find(def.skills, old) ~= nil, def.id .. " has " .. old)
							T.eq(Skills[new].look, old, new .. " wears " .. old .. "'s art")
						end
						if phase.summon then
							local called = Dungeon.defOf(mapId, phase.summon)
							T.ok(
								called ~= nil and Config.Dungeon.Looks[phase.summon].mesh ~= nil,
								def.id .. " calls " .. phase.summon
							)
						end
					end
				end
			end
		end
	)

	T.test("with no places, a spot strikes only the foe it was put under", function()
		Skills.t_area = area({ shape = "spots", count = 2, radius = 2 })
		local squad = { slime("a", 0, 0), slime("c", 0, 0), slime("d", 0, 0) }
		local fight = Combat.new(squad, { boss({ "t_area" }) }, Rng.new(5))
		for _, each in squad do
			freeze(unitOf(fight, each.id))
		end
		local hit = struck(run(fight, 7), "t_area")
		Skills.t_area = nil
		local count = 0
		for _, n in hit do
			count += n
		end
		T.eq(count, 2, "two spots, two blows")
	end)
end
