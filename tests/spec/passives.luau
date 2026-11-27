--!strict
-- The Head and Charm passives of worn gear (Config.Classes.Passives) in the fight engine, one test each.
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Gear = require("../../src/shared/Gear")
local Rng = require("../../src/shared/Rng")

return function(T: any)
	local DT = Config.Zombies.FightStepSeconds
	local P: any = Config.Classes.Passives

	local function slime(id: string, passive: string?, extra: { [string]: any }?): any
		local out: any = { id = id, attack = 10, defence = 0, speed = 0, hp = 1e6, passives = { passive } }
		for key, value in extra or {} do
			out[key] = value
		end
		return out
	end
	local function foe(id: string, extra: { [string]: any }?): any
		local out: any = { id = id, attack = 0, defence = 0, speed = 0, hp = 1e6, kind = "melee" }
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
	-- (a fighter that stands still and never strikes, so a test sees only what it asks about)
	local function freeze(u: any, target: any?)
		u.aimed, u.cooldown, u.target = true, 1e9, target
	end
	local function run(fight: any, seconds: number): { any }
		local all: { any } = {}
		for _ = 1, math.floor(seconds / DT + 0.5) do
			for _, event in Combat.step(fight, DT) do
				table.insert(all, event)
			end
		end
		return all
	end
	local function only(events: { any }, check: (any) -> boolean): { any }
		local out: { any } = {}
		for _, event in events do
			if check(event) then
				table.insert(out, event)
			end
		end
		return out
	end
	local function trait(events: { any }, key: string): { any }
		return only(events, function(e)
			return e.kind == "trait" and e.trait == key
		end)
	end
	-- the health a squad blow of attack 100 takes off an unarmoured foe
	local PLAIN = Combat.damage(100, 0)

	T.test("Gear.passives lists the passives of the worn head and tail pieces", function()
		T.same(Gear.passives({ gear = { head = "helm-hard", tail = "charm-twig" } } :: any), {})
		local head, tail
		for id, piece in Config.Smithy.Gear :: any do
			if piece.passive == "hard_hat" then
				head = id
			elseif piece.passive == "lucky_twig" then
				tail = id
			end
		end
		T.ok(head and tail)
		local out = Gear.passives({ gear = { head = head, tail = tail } } :: any)
		T.eq(#out, 2)
		T.ok(table.find(out, "hard_hat") and table.find(out, "lucky_twig"))
		T.same(Gear.passives({} :: any), {})
	end)

	T.test("hard_hat cuts only the first blow taken", function()
		local fight = Combat.new({ slime("s", "hard_hat") }, { foe("f", { attack = 100, hp = 1e9 }) }, Rng.new(3))
		freeze(unitOf(fight, "s"))
		local events = run(fight, 6)
		local hits = only(events, function(e)
			return e.kind == "hit" and e.to == "s"
		end)
		T.ok(#hits >= 3)
		T.near(hits[1].amount, PLAIN * (1 - P.hard_hat.taken), 1e-9)
		T.near(hits[2].amount, PLAIN, 1e-9)
		T.eq(#trait(events, "hard_hat"), 1)
		T.eq(trait(events, "hard_hat")[1].from, "s")
	end)

	T.test("second_wind heals once when health first falls under the line", function()
		local fight = Combat.new(
			{ slime("s", "second_wind", { hp = 310, maxHp = 1000 }) },
			{ foe("f", { attack = 100, hp = 1e9 }) },
			Rng.new(3)
		)
		freeze(unitOf(fight, "s"))
		local events = run(fight, 6)
		T.eq(#trait(events, "second_wind"), 1)
		local heals = only(events, function(e)
			return e.kind == "heal" and e.skill == "second_wind"
		end)
		T.eq(#heals, 1)
		T.near(heals[1].amount, 1000 * P.second_wind.heal, 1e-9)
		T.ok(unitOf(fight, "s").hp > 1000 * P.second_wind.below)
	end)

	T.test("spiked_guard returns a share of a plain melee blow and can fell the attacker", function()
		local fight = Combat.new({ slime("s", "spiked_guard") }, { foe("f", { attack = 100, hp = 1000 }) }, Rng.new(3))
		freeze(unitOf(fight, "s"))
		local events = run(fight, 3)
		local blow = only(events, function(e)
			return e.kind == "hit" and e.to == "s"
		end)[1]
		local back = only(events, function(e)
			return e.kind == "hit" and e.to == "f" and e.skill == "spiked_guard"
		end)[1]
		T.near(back.amount, blow.amount * P.spiked_guard.share, 1e-9)
		T.eq(back.from, "s")
		T.eq(trait(events, "spiked_guard")[1].to, "f")
		-- a foe on its last health falls to its own blow
		local weak = Combat.new({ slime("s", "spiked_guard") }, { foe("f", { attack = 100, hp = 1 }) }, Rng.new(3))
		freeze(unitOf(weak, "s"))
		local out = run(weak, 3)
		T.ok(unitOf(weak, "f").hp <= 0)
		T.ok(#only(out, function(e)
			return e.kind == "fallen" and e.to == "f"
		end) >= 1)
	end)

	T.test("bramble_ward gives a thorn barrier every 10 seconds, never above a bigger ward", function()
		local fight = Combat.new({ slime("s", "bramble_ward", { hp = 1000 }) }, { foe("f") }, Rng.new(3))
		freeze(unitOf(fight, "s"))
		freeze(unitOf(fight, "f"))
		local s = unitOf(fight, "s")
		T.eq(#trait(run(fight, 9.5), "bramble_ward"), 0)
		local events = run(fight, 1)
		T.eq(#trait(events, "bramble_ward"), 1)
		local warded = only(events, function(e)
			return e.kind == "status" and e.status == "warded" and e.skill == "bramble_ward"
		end)
		T.eq(#warded, 1)
		T.near(warded[1].seconds, P.bramble_ward.seconds, 1e-9)
		T.near(s.barrier, 1000 * P.bramble_ward.share, 1e-9)
		T.eq(#trait(run(fight, 10), "bramble_ward"), 1)
		-- a bigger ward in place is kept
		s.barrier, s.barrierUntil = 500, fight.seconds + 15
		T.eq(#trait(run(fight, 10), "bramble_ward"), 1)
		T.eq(s.barrier, 500)
	end)

	T.test("lucky_twig adds its chance on top of the capped crit chance", function()
		local function crits(passive: string?): number
			local fight = Combat.new({ slime("s", passive) }, { foe("f", { hp = 1e12 }) }, Rng.new(5))
			freeze(unitOf(fight, "f"), unitOf(fight, "s"))
			local n = 0
			for _, e in run(fight, 600) do
				if e.kind == "hit" and e.from == "s" and e.crit then
					n += 1
				end
			end
			return n
		end
		local plain, lucky = crits(nil), crits("lucky_twig")
		T.ok(plain > 0)
		T.ok(lucky > plain)
	end)

	T.test("swift_hands shortens a class skill's cooldown", function()
		local skill = Config.Classes.Weapons["sword-wood"][1]
		local cooldown = (Config.Combat.Skills :: any)[skill].cooldown
		local function rearm(passive: string?): number
			local fighter = slime("w", passive, { class = "warrior", role = "warrior", tier = 1, skills = {} })
			local fight = Combat.new({ fighter }, { foe("f", { hp = 1e12 }) }, Rng.new(5))
			freeze(unitOf(fight, "f"))
			local w = unitOf(fight, "w")
			local before = w.skillReady[skill]
			for _ = 1, math.floor(60 / DT) do
				Combat.step(fight, DT)
				if w.skillReady[skill] ~= before then
					return w.skillReady[skill] - fight.seconds
				end
			end
			error("skill never used")
		end
		T.near(rearm(nil), cooldown, 1e-6)
		T.near(rearm("swift_hands"), cooldown * (1 - P.swift_hands.cooldown), 1e-6)
	end)

	T.test("life_siphon heals a share of the damage dealt, only when hurt", function()
		local function play(hp: number): ({ any }, any)
			local fighter = slime("s", "life_siphon", { attack = 100, hp = hp, maxHp = 1000 })
			local fight = Combat.new({ fighter }, { foe("f", { hp = 1e9 }) }, Rng.new(3))
			freeze(unitOf(fight, "f"), unitOf(fight, "s"))
			return run(fight, 3), unitOf(fight, "s")
		end
		local events, s = play(500)
		local hit = only(events, function(e)
			return e.kind == "hit" and e.from == "s"
		end)[1]
		local heal = only(events, function(e)
			return e.kind == "heal" and e.skill == "life_siphon"
		end)[1]
		T.near(heal.amount, hit.amount * P.life_siphon.share, 1e-9)
		T.eq(heal.from, "s")
		T.eq(heal.to, "s")
		T.ok(s.hp > 500)
		local full, whole = play(1000)
		T.eq(#only(full, function(e)
			return e.kind == "heal"
		end), 0)
		T.eq(whole.hp, 1000)
	end)

	T.test("executioner adds damage against a foe below the line, with a trait event", function()
		local function strike(hp: number): ({ any }, any)
			local fighter = slime("s", "executioner", { attack = 100 })
			local fight = Combat.new({ fighter }, { foe("f", { hp = hp, maxHp = 1000 }) }, Rng.new(3))
			freeze(unitOf(fight, "f"), unitOf(fight, "s"))
			local events = run(fight, 3)
			return events, only(events, function(e)
				return e.kind == "hit" and e.from == "s"
			end)[1]
		end
		local function base(hit: any): number
			return hit.amount / (if hit.crit then Config.Combat.CritFactor else 1)
		end
		local low, lowHit = strike(250)
		T.near(base(lowHit), PLAIN * (1 + P.executioner.dealt), 1e-9)
		T.eq(trait(low, "executioner")[1].to, "f")
		local high, highHit = strike(900)
		T.near(base(highHit), PLAIN, 1e-9)
		T.eq(#trait(high, "executioner"), 0)
	end)
end
