--!strict
-- King Goo, the World Boss of the Heart (Config.Raid, step 6a of docs/BOSS-SKILLS-PLAN.md): his six specials and his court's
-- three on the area engine, the whole-field Crown Nova that spares the close, the Prism Ray through the healthiest, his
-- phases at 70/40/15% (specials taught, the court called only while it has room), the Prismatic Ward that breaks with the
-- Ring Keeper, a boss that never walks, the frenzy at 150 s and the Heart zone's plan.
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Dungeon = require("../../src/shared/Dungeon")
local FarmKit = require("../lib/FarmKit")
local Rng = require("../../src/shared/Rng")
local ZoneFights = require("../../src/shared/ZoneFights")

local DT = 0.05
local LEVEL, WAVE = 100, 7

local function slime(id: string, x: number, z: number, hp: number?): any
	return { id = id, attack = 10, defence = 0, speed = 0, hp = hp or 1e6, x = x, z = z }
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

-- King Goo as the zone makes him (his stand, his stats at the Heart's level), at the middle of the field, with `keys` as his
-- specials (his own two when left out) and no phases unless `phases` is set.
local function king(keys: { string }?, phases: boolean?): any
	local fighter: any = Dungeon.monster(Dungeon.defOf("ice", "king_goo"), LEVEL, WAVE, "k", 1)
	fighter.x, fighter.z = 0, 0
	fighter.skills = keys or fighter.skills
	if not phases then
		fighter.phases = {}
	end
	return fighter
end

local function fightOf(boss: any, squad: { any }): any
	local fight = Combat.new(squad, { boss }, Rng.new(5), { moves = true, radius = 48 })
	for _, each in squad do
		freeze(unitOf(fight, each.id))
	end
	unitOf(fight, "k").target = unitOf(fight, squad[1].id)
	return fight
end

-- Each foe the special struck: its hits, in order.
local function struck(events: { any }, key: string): { [string]: { any } }
	local out: { [string]: { any } } = {}
	for _, event in events do
		if event.kind == "hit" and event.skill == key then
			out[event.to] = out[event.to] or {}
			table.insert(out[event.to], event)
		end
	end
	return out
end

local function special(key: string, squad: { any }, seconds: number?): { [string]: { any } }
	local fight = fightOf(king({ key }), squad)
	return struck(run(fight, seconds or 14), key)
end

-- The court a phase called: the monsters the "phase" events of this batch name, as the server and the sims add them.
local function callCourt(fight: any, events: { any }, n: number): number
	local added = 0
	for _, event in events do
		if event.kind == "phase" and event.summon then
			local called: any = Dungeon.summoned("ice", event.summon, unitOf(fight, "k"), WAVE, LEVEL, n + added)
			local joined = Combat.add(fight, called, "foe")
			if joined then
				freeze(joined)
				added += 1
			end
		end
	end
	return added
end

local function courtAlive(fight: any): number
	local count = 0
	for _, u in fight.units do
		if u.copy and u.hp > 0 then
			count += 1
		end
	end
	return count
end

return function(T: any)
	T.test("King Goo's defs are a World Boss with his court, in no dungeon map", function()
		local def: any = Dungeon.defOf("ice", "king_goo")
		T.eq(def.role, "worldboss")
		T.ok(def.stand ~= nil, "he has a place to stand")
		T.ok(not Dungeon.isMap("heart"), "no map of his own")
		for _, map in Config.Dungeon.Maps :: any do
			for _, each in map.monsters do
				T.ok(each.id ~= "king_goo", "he is in no dungeon map")
			end
		end
		for _, id in { "king_goo", "royal_lancer", "gemstone_golem", "ring_keeper" } do
			local look = (Config.Dungeon.Looks :: any)[id]
			T.ok(look ~= nil and look.mesh ~= nil and look.clips ~= nil, id .. " has a look")
		end
		local monster: any = Dungeon.monster(def, LEVEL, WAVE, "k", 1)
		T.eq(monster.tier, "world")
		monster.x, monster.z = 0, 0
		local called: any = Dungeon.summoned("ice", "royal_lancer", monster, WAVE, LEVEL, 1)
		T.ok(called ~= nil and called.copy == true, "the court are summons")
		T.ok(math.sqrt(called.x ^ 2 + called.z ^ 2) > def.girth, "that come outside his body")
		T.eq(
			#Dungeon.rollDrops(Dungeon.defOf("ice", "royal_lancer"), LEVEL, called.id, 1, nil, called),
			0,
			"that drop nothing"
		)
		for _, phase in def.phases do
			local summoned = Dungeon.defOf("ice", phase.summon)
			T.ok(summoned ~= nil and Config.Dungeon.Looks[phase.summon].mesh ~= nil, "he calls " .. phase.summon)
			for _, key in phase.teach or {} do
				T.ok((Config.Combat.Skills :: any)[key] ~= nil, "he is taught " .. key)
			end
		end
	end)

	T.test("Royal Slam: a cone in front, beside and behind are missed", function()
		local hit =
			special("royal_slam", { slime("t", 15, 0), slime("a", 30, 10), slime("s", 0, 25), slime("b", -10, 0) })
		T.ok(hit.t ~= nil and hit.a ~= nil, "the target and one farther in the cone")
		T.eq(hit.s, nil, "not one beside")
		T.eq(hit.b, nil, "nor one behind")
	end)

	T.test("Prism Ray: a line through the slime with the most health, who stands off it is missed", function()
		-- (its target is the weak one near; the ray points at the healthiest, far off to the east)
		local hit = special("prism_ray", {
			slime("t", 0, 12, 5e5),
			slime("h", 30, 0, 1e6),
			slime("w", 60, 1.5, 4e5),
			slime("o", 30, 12, 4e5),
		})
		T.ok(hit.h ~= nil, "the healthiest")
		T.ok(hit.w ~= nil, "and the one behind it on the line")
		T.eq(hit.t, nil, "his target is not on it")
		T.eq(hit.o, nil, "nor is one off it")
	end)

	T.test("Goo Tide: a wide circle round him, only when two stand in it, slowing them", function()
		local hit = special("goo_tide", { slime("t", 8, 0), slime("a", -15, 5), slime("f", 40, 0) })
		T.ok(hit.t ~= nil and hit.a ~= nil, "two inside")
		T.eq(hit.f, nil, "one outside")
		T.ok(hit.t[1].slow == true, "slowed")
		T.eq(special("goo_tide", { slime("t", 8, 0), slime("f", 40, 0) }).t, nil, "one alone inside is not worth it")
	end)

	T.test("Crown Nova: the whole field, a slime close to him takes half", function()
		local hit = special("crown_nova", { slime("c", 5, 0), slime("f", 30, 0), slime("g", -40, 20) })
		T.ok(hit.c ~= nil and hit.f ~= nil and hit.g ~= nil, "everyone is struck")
		T.near(hit.c[1].amount * 2, hit.f[1].amount, 1e-6, "the close one takes half")
		T.near(hit.g[1].amount, hit.f[1].amount, 1e-6, "the far ones all of it")
	end)

	T.test("Crown Nova: a slime that can run in does", function()
		local runner = slime("w", 26, 0)
		runner.class, runner.role, runner.skills, runner.speed = "warrior", "warrior", {}, 20
		local fight = fightOf(king({ "crown_nova" }), { runner, slime("f", 35, 0) })
		local w = unitOf(fight, "w")
		w.aimed, w.cooldown, w.skillReady.dash_strike = false, 1e9, 1e9
		w.target = nil
		local hit = struck(run(fight, 14), "crown_nova")
		T.ok(hit.f ~= nil, "the one that stayed is struck")
		T.ok(w.x < Config.Raid.Skills.crown_nova.near, "the runner ran in toward him")
		T.ok(w.x > Config.Raid.Monsters[1].girth, "and stopped outside his body")
		if hit.w then
			T.near(hit.w[1].amount * 2, hit.f[1].amount, 1e-6, "and took half")
		end
	end)

	T.test("Crown Barrage: a spot under each of the farthest slimes, one after another", function()
		local hit = special("crown_barrage", {
			slime("n", 5, 0),
			slime("a", 12, 0),
			slime("b", 20, 4),
			slime("c", -25, 0),
			slime("d", 0, 35),
		})
		T.eq(hit.n, nil, "the nearest has no spot")
		T.ok(hit.a ~= nil and hit.b ~= nil and hit.c ~= nil and hit.d ~= nil, "the four farthest have")
	end)

	T.test(
		"the court's specials: a lance down a lane, a quake round the golem, a halo under the nearest three",
		function()
			local def = function(id: string, keys: { string }): any
				local fighter: any = Dungeon.monster(Dungeon.defOf("ice", id), LEVEL, WAVE, "k", nil)
				fighter.x, fighter.z, fighter.skills, fighter.phases = 0, 0, keys, {}
				return fighter
			end
			local function of(id: string, key: string, squad: { any }): { [string]: { any } }
				local fight = fightOf(def(id, { key }), squad)
				return struck(run(fight, 12), key)
			end
			local lance =
				of("royal_lancer", "crystal_lance", { slime("t", 10, 0), slime("a", 22, 0.5), slime("s", 10, 8) })
			T.ok(lance.t ~= nil and lance.a ~= nil, "the lane through its target")
			T.eq(lance.s, nil, "off the lane")
			local quake =
				of("gemstone_golem", "facet_quake", { slime("t", 5, 0), slime("a", -6, 3), slime("f", 20, 0) })
			T.ok(quake.t ~= nil and quake.a ~= nil, "round it")
			T.eq(quake.f, nil, "not beyond")
			T.ok(quake.t[1].slow == true, "slowed")
			local halo = of(
				"ring_keeper",
				"shard_halo",
				{ slime("t", 6, 0), slime("a", 10, 2), slime("b", -12, 0), slime("f", 40, 0) }
			)
			T.ok(halo.t ~= nil and halo.a ~= nil and halo.b ~= nil, "the three nearest")
			T.eq(halo.f, nil, "not the far one")
		end
	)

	T.test("he never walks, and his plain blow reaches a slime across the whole field", function()
		local fighter = king({})
		fighter.x, fighter.z = 0, -10
		local fight = Combat.new(
			{ slime("t", 0, 40), slime("u", 20, 30) },
			{ fighter },
			Rng.new(5),
			{ moves = true, radius = 48 }
		)
		local events = run(fight, 20)
		local k = unitOf(fight, "k")
		T.eq(k.x, 0)
		T.eq(k.z, -10)
		local bolts = 0
		for _, event in events do
			T.ok(not (event.kind == "move" and event.from == "k"), "he sends no walk")
			if event.kind == "hit" and event.from == "k" and event.skill == nil then
				bolts += 1
				T.ok(event.ranged == true, "a bolt")
			end
		end
		T.ok(bolts > 0, "his bolt reached the far slime")
		-- (the slimes walk in and strike him from outside his body: distances are to his skin)
		local girth = (Config.Raid.Monsters[1] :: any).girth
		local struckHim = false
		for _, event in events do
			struckHim = struckHim or (event.kind == "hit" and event.to == "k")
		end
		T.ok(struckHim, "the slimes reach him")
		for _, id in { "t", "u" } do
			local s = unitOf(fight, id)
			local d = math.sqrt((s.x - k.x) ^ 2 + (s.z - k.z) ^ 2)
			T.ok(d >= girth, id .. " stands outside his body")
			T.ok(d <= girth + Config.Dungeon.Move.MeleeStuds + 1, id .. " stands at his skin")
		end
	end)

	T.test("through his entrance he strikes nothing and casts nothing", function()
		local fight = fightOf(king(nil, true), { slime("t", 12, 0), slime("u", 0, 12) })
		local first = math.huge
		for _, event in run(fight, 12) do
			if event.from == "k" and (event.kind == "hit" or event.kind == "aim" or event.kind == "release") then
				first = math.min(first, event.at)
			end
		end
		T.ok(first >= Config.Raid.Intro, "nothing before " .. Config.Raid.Intro .. " s (first at " .. first .. ")")
		T.ok(first < 12, "then he fights")
	end)

	T.test("his phases at 70, 40 and 15% each pass once: specials taught, the court called, harder, quicker", function()
		local fight = fightOf(king(nil, true), { slime("t", 20, 0) })
		local k = unitOf(fight, "k")
		local attack = k.attack
		T.eq(#k.skills, 2, "two specials in phase I")
		local function phases(events: { any }): { any }
			local out = {}
			for _, event in events do
				if event.kind == "phase" and not event.called then
					table.insert(out, event)
				end
			end
			return out
		end
		k.hp = k.maxHp * 0.69
		local first = run(fight, 0.1)
		T.eq(#phases(first), 1, "the first phase")
		T.ok(
			table.find(k.skills, "goo_tide") ~= nil and table.find(k.skills, "crown_nova") ~= nil,
			"Goo Tide and Crown Nova taught"
		)
		T.eq(#k.skills, 4)
		T.eq(callCourt(fight, first, 1), 1, "a Royal Lancer called")
		k.hp = k.maxHp * 0.39
		local second = run(fight, 0.1)
		T.eq(#phases(second), 1)
		T.ok(
			table.find(k.skills, "crown_barrage") ~= nil and table.find(k.skills, "prismatic_ward") ~= nil,
			"Barrage and Ward taught"
		)
		T.eq(#k.skills, 6)
		T.eq(callCourt(fight, second, 2), 1, "a Ring Keeper called")
		k.hp = k.maxHp * 0.14
		local third = run(fight, 0.1)
		T.eq(#phases(third), 1)
		T.near(k.attack, attack * 1.15, 1e-6, "harder")
		T.eq(k.skillGap, 2, "his specials come quicker")
		T.ok(k.skillGap < Config.Dungeon.BossSkillGap)
		T.eq(callCourt(fight, third, 3), 0, "the court is full: no Gemstone Golem yet")
		T.eq(courtAlive(fight), 2)
		T.eq(#phases(run(fight, 2)), 0, "each phase once")
		-- a member falls: the Golem takes its place, once
		unitOf(fight, "ks1").hp = 0
		local later = run(fight, 0.1)
		T.eq(callCourt(fight, later, 3), 1, "a Gemstone Golem in place of the fallen")
		T.eq(callCourt(fight, run(fight, 1), 4), 0, "and no more")
		T.eq(courtAlive(fight), 2, "never more than two")
	end)

	T.test(
		"the Prismatic Ward is 8% of his health for 6 s, needs a living Ring Keeper and breaks when it falls",
		function()
			local def = Dungeon.defOf("ice", "ring_keeper")
			local function warded(keeper: boolean): (any, { any })
				local fight = fightOf(king({ "prismatic_ward" }), { slime("t", 20, 0) })
				if keeper then
					local called: any = Dungeon.summoned("ice", "ring_keeper", unitOf(fight, "k"), WAVE, LEVEL, 1)
					freeze(Combat.add(fight, called, "foe") :: any)
				end
				-- (until the ward goes on, at most 40 s)
				local all: { any } = {}
				for _ = 1, 40 do
					for _, event in run(fight, 1) do
						table.insert(all, event)
					end
					if unitOf(fight, "k").barrier > 0 then
						break
					end
				end
				return fight, all
			end
			local without, none = warded(false)
			T.eq(unitOf(without, "k").barrier, 0, "no Ring Keeper, no ward")
			for _, event in none do
				T.ok(not (event.kind == "status" and event.status == "warded"), "nothing was warded")
			end
			local fight, events = warded(true)
			local k = unitOf(fight, "k")
			local seen = false
			for _, event in events do
				if event.kind == "status" and event.status == "warded" and event.to == "k" and event.seconds > 0 then
					seen = true
					T.near(event.seconds, 6, 1e-9, "for 6 s")
				end
			end
			T.ok(seen, "the ward was put on")
			T.ok(def ~= nil)
			T.near(k.barrier, k.maxHp * 0.08, 1e-6, "8% of his health")
			unitOf(fight, "ks1").hp = 0
			local broke = run(fight, 0.1)
			local ended = false
			for _, event in broke do
				if event.kind == "status" and event.status == "warded" and event.seconds == 0 and event.broken then
					ended = true
				end
			end
			T.ok(ended, "it breaks at once")
			T.eq(k.barrier, 0)
		end
	)

	T.test("as he falls his court falls with him", function()
		local fight = fightOf(king(), { slime("t", 20, 0) })
		local k = unitOf(fight, "k")
		local called: any = Dungeon.summoned("ice", "gemstone_golem", k, WAVE, LEVEL, 1)
		freeze(Combat.add(fight, called, "foe") :: any)
		k.hp = 0
		local events = run(fight, 0.1)
		T.eq(courtAlive(fight), 0)
		local fallen = false
		for _, event in events do
			fallen = fallen or (event.kind == "fallen" and event.to == "ks1")
		end
		T.ok(fallen, "a fallen event for the golem")
		T.eq(fight.winner, "squad")
	end)

	T.test("the frenzy comes once at 150 s: attack x1.2, cooldowns x0.85; no region Enrage before", function()
		local fight = fightOf(king(), { slime("t", 20, 0) })
		local k = unitOf(fight, "k")
		local attack = k.attack
		local F = Config.Raid.Frenzy
		local frenzies, enrages = 0, 0
		for _, event in run(fight, F.after + 10) do
			if event.kind == "phase" and event.enraged then
				enrages += 1
				T.ok(event.frenzy == true, "it says frenzy")
				T.ok(event.at >= F.after - 1e-6, "not before 150 s")
				frenzies += 1
			end
		end
		T.eq(enrages, 1, "once")
		T.eq(frenzies, 1)
		T.near(k.attack, attack * 1.2, 1e-6)
		T.near(k.cdMul, 0.85, 1e-9)
		T.eq(F.after, 150)
	end)

	T.test("the Heart's fight is King Goo alone, and still needs the three Thrones", function()
		local zone = Config.World.Zones.heart
		T.eq(#zone.waves, 1)
		T.eq(zone.waves[1].guard, "king_goo")
		T.eq(ZoneFights.waveKind("heart", 1), "boss")
		local plan: any = ZoneFights.plan("heart", 1, 1)
		T.eq(#plan, 1)
		T.eq(plan[1].defId, "king_goo")
		T.eq(plan[1].tier, "world")
		T.eq(plan[1].level, Config.World.Packs.LevelMax)
		T.ok(plan[1].stand ~= nil)
		T.eq(table.concat(zone.needs, ","), "b1,b2,b3")
		local farm = FarmKit.farm(1000)
		T.eq(ZoneFights.block(farm.world.beaten, "heart", 1000), "ZONE_LOCKED")
		for _, need in zone.needs do
			farm.world.beaten[need] = 1000
		end
		T.eq(ZoneFights.block(farm.world.beaten, "heart", 1000), nil)
	end)
end
