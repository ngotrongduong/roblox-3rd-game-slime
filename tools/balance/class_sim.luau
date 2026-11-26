--!nocheck
-- The weapon classes on the real Combat (docs/WEAPONS.md §10):
--   dungeon: each team of four (four of one class, Brawlers, mixed) in full 10-wave runs on the meadow, positional as in
--     the Slime Dungeon: the highest dungeon level it clears in half the runs or more; then, at that level, the share of
--     the time Rangers and Mages stand out of the danger range, the skills cast and each class's share of the damage.
--   teams: team against team as the Arena fights them (ArenaFight.simulate: not positional, heals fading, the timeout
--     decided by who stands): the hard match-ups of §10 and four of one class against a mixed team. The first team's share
--     of wins (it attacks on odd seeds, defends on even ones), its healing as a share of the damage it took, the length.
--   tiers: each tier's team against the same team with Common weapons, at the same slime stats and at the same Arena power
--     (the Common slimes get the level points the better weapons add, as the Arena's matching counts them).
--   bosses: each of the map's bosses and mini-bosses met by mixed teams at their best level (the share beaten).
--   lune run tools/balance/class_sim.luau [seeds] [part] [slimeLevel] [map]
-- (a team is its letters: G guardian, W warrior, R ranger, M mage, H healer, A alchemist, B a Brawler with no weapon;
-- `part` is dungeon, teams, tiers or tactics, the first three when left out; the slimes are level 20 when slimeLevel is left out)
local process = require("@lune/process")
local ArenaFight = require("../../src/shared/ArenaFight")
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Dungeon = require("../../src/shared/Dungeon")
local Rng = require("../../src/shared/Rng")
local Stats = require("../../src/shared/Stats")

local SEEDS = tonumber(process.args[1]) or 40
local PART = process.args[2]
local LEVEL = tonumber(process.args[3]) or 20
local D = Config.Dungeon
local K = Config.Classes
local STEP = Config.Zombies.FightStepSeconds
local MAP = process.args[4] or "meadow"
-- (the squad's tactic in the dungeon runs: the `tactics` part tries each, the others fight Balanced)
local TACTIC = "balanced"
local LETTERS = { G = "guardian", W = "warrior", R = "ranger", M = "mage", H = "healer", A = "alchemist" }
local FAMILY = {}
for family, class in K.Families do
	FAMILY[class] = family
end

-- A slime of LEVEL (and `extra` level points; spread evenly over its stats, as dungeon_sim) holding its class's weapon
-- of `tier`; a Brawler holds none and fights by its strongest stat, as today.
local function slime(id: string, letter: string, tier: string, seed: number, extra: number?): any
	local share = (LEVEL + (extra or 0)) / #Stats.Keys
	local f: any = { id = id, attack = share, defence = share, speed = share, hp = share * Config.Stats.HpPerLevel }
	local class = LETTERS[letter]
	if class then
		for key, points in Config.Smithy.Gear[FAMILY[class] .. "-" .. tier].stats do
			f[key] += points
		end
		f.class, f.tier, f.skills, f.role = class, K.Tiers[tier], {}, class
	end
	f.maxHp = f.hp
	if not class then
		f.role = Combat.role(f, seed)
	end
	return f
end

-- The level points a weapon adds, as the Arena's power counts them (hp per level).
local function points(letter: string, tier: string): number
	local class = LETTERS[letter]
	if not class then
		return 0
	end
	local sum = 0
	for key, n in Config.Smithy.Gear[FAMILY[class] .. "-" .. tier].stats do
		sum += if key == "hp" then n / Config.Stats.HpPerLevel else n
	end
	return sum
end

-- The team in the dungeon's squad row; `flip` stands it on the far side of the middle (the other team of a match-up).
-- `extras` are each slime's extra level points.
local function team(letters: string, tier: string, prefix: string, seed: number, flip: boolean, extras: { number }?): { any }
	local out = {}
	local rows: { string } = {}
	for index = 1, #letters do
		local f = slime(prefix .. index, letters:sub(index, index), tier, seed + index, extras and extras[index])
		f.row = if f.class then K.Rows.Default[f.class] else K.Rows.Brawler
		table.insert(out, f)
		table.insert(rows, f.row)
	end
	local spots = Dungeon.squadSpots(rows)
	for index, f in out do
		local point = spots[index]
		f.x, f.z = if flip then -point.x else point.x, if flip then -point.z else point.z
	end
	return out
end

local function newTally(): any
	return { ranged = 0, safe = 0, casts = {}, damage = {}, total = 0, healed = 0, hops = 0, dashes = 0 }
end

-- One step's events and the ranged units' places into the tally.
local function count(fight: any, events: { any }, tally: any, classOf: { [string]: string })
	for _, event in events do
		local class = classOf[event.from]
		if class then
			if event.kind == "hit" and event.amount then
				tally.damage[class] = (tally.damage[class] or 0) + event.amount
				tally.total += event.amount
			elseif event.kind == "heal" and event.amount then
				tally.healed += event.amount
			elseif event.kind == "move" and event.hop then
				tally.hops += 1
			elseif event.kind == "move" and event.dash then
				tally.dashes += 1
			end
			if event.kind == "aim" and event.skill then
				tally.casts[event.skill] = (tally.casts[event.skill] or 0) + 1
			end
		end
	end
	for _, u in fight.units do
		if u.hp > 0 and (u.class == "ranger" or u.class == "mage") and classOf[u.id] then
			local nearest = math.huge
			for _, other in fight.units do
				if other.side ~= u.side and other.hp > 0 then
					nearest = math.min(nearest, math.sqrt((u.x - other.x) ^ 2 + (u.z - other.z) ^ 2))
				end
			end
			if nearest < math.huge then
				tally.ranged += 1
				tally.safe += if nearest >= K.DangerStuds then 1 else 0
			end
		end
	end
end

-- One 10-wave run at this dungeon level, spawning as in play (dungeon_sim): the waves it cleared (D.Waves: all). `pick`
-- names the def that comes on the mini-boss's or the boss's wave instead of the one the level gives (the `bosses` part).
local function dungeonRun(letters: string, tier: string, level: number, seed: number, tally: any, pick: any?): number
	local rng = Rng.new(seed)
	local squad = team(letters, tier, "s", seed, false)
	local classOf = {}
	for _, f in squad do
		classOf[f.id] = f.class or "brawler"
	end
	local fight = Combat.new(squad, {}, rng, { moves = true, radius = D.ArenaRadius, tactics = { squad = TACTIC } })
	fight.open = true
	for wave = 1, D.Waves do
		local queue = Dungeon.plan(MAP, level, wave, seed * 31)
		local kind = Dungeon.waveKind(wave)
		if pick and pick[kind] then
			local main = Dungeon.mainLevel(level)
			local above = if kind == "boss" then D.BossAbove else D.MiniBossAbove
			queue = { Dungeon.monster(pick[kind], main + above, wave, "m" .. wave .. "-1", nil, main) }
		end
		local next = 1
		local sinceSpawn = D.SpawnSeconds
		local started = fight.seconds
		while true do
			local alive = 0
			local taken = {}
			for _, u in fight.units do
				if u.hp > 0 then
					table.insert(taken, u)
					alive += if u.side == "foe" then 1 else 0
				end
			end
			if next > #queue and alive == 0 then
				break
			end
			sinceSpawn += STEP
			if next <= #queue and alive < D.MaxAlive and sinceSpawn >= D.SpawnSeconds then
				local monster = table.clone(queue[next])
				monster.x, monster.z = Dungeon.spawnPoint(rng, taken)
				Combat.add(fight, monster, "foe")
				next += 1
				sinceSpawn = 0
			end
			local events = Combat.step(fight, STEP)
			-- (a boss's phase calls a monster beside it, as the Dungeon does)
			for _, event in events do
				if event.kind == "phase" and event.summon then
					for _, u in fight.units do
						if u.id == event.to then
							local main = Dungeon.mainLevel(level)
							local called =
								Dungeon.summoned(MAP, event.summon, u, wave, main, event.phase or 1)
							if called then
								Combat.add(fight, called :: any, "foe")
							end
						end
					end
				end
			end
			if pick and pick[kind] then
				for _, event in events do
					if event.kind == "hit" and event.amount and not classOf[event.from] then
						tally.bossDamage = (tally.bossDamage or 0) + event.amount
						tally.bossBlows = (tally.bossBlows or 0) + 1
						if event.skill then
							tally.bossSkills = (tally.bossSkills or 0) + 1
						end
					end
				end
			end
			count(fight, events, tally, classOf)
			if fight.winner == "foe" or fight.seconds - started > Config.Zombies.FightMaxSeconds then
				return wave - 1
			end
		end
		if pick and pick[kind] then
			-- (how the picked one's wave went: its seconds and the squad's HP left as it fell)
			local left, most = 0, 0
			for _, u in fight.units do
				if u.side ~= "foe" then
					left += math.max(0, u.hp)
					most += u.maxHp or u.hp
				end
			end
			tally.bossSeconds = (tally.bossSeconds or 0) + fight.seconds - started
			tally.bossLeft = (tally.bossLeft or 0) + left / math.max(1e-9, most)
			tally.bossWon = (tally.bossWon or 0) + 1
		end
		for _ = 1, math.floor(D.PauseSeconds / STEP) do
			Combat.step(fight, STEP)
		end
	end
	return D.Waves
end

-- The share of runs cleared and the average waves cleared.
local function clearShare(letters: string, tier: string, level: number, tally: any): (number, number)
	local cleared, waves = 0, 0
	for seed = 1, SEEDS do
		local done = dungeonRun(letters, tier, level, seed, tally)
		cleared += if done == D.Waves then 1 else 0
		waves += done
	end
	return cleared / SEEDS, waves / SEEDS
end

-- The highest level cleared in half the runs: up in doubling steps, then halving the gap.
local function bestLevel(letters: string, tier: string): number
	local low, high = 0, 1
	while high <= 512 and clearShare(letters, tier, high, newTally()) >= 0.5 do
		low, high = high, high * 2
	end
	while high - low > 1 do
		local mid = (low + high) // 2
		if clearShare(letters, tier, mid, newTally()) >= 0.5 then
			low = mid
		else
			high = mid
		end
	end
	return low
end

local function casts(tally: any): string
	local out = {}
	for key, n in tally.casts do
		table.insert(out, string.format("%s %.1f", key, n / SEEDS))
	end
	table.sort(out)
	return table.concat(out, ", ")
end

local function shares(tally: any): string
	local out = {}
	for class, amount in tally.damage do
		table.insert(out, string.format("%s %.0f%%", class, amount / math.max(1e-9, tally.total) * 100))
	end
	table.sort(out)
	return table.concat(out, ", ")
end

if PART == nil or PART == "dungeon" then
	print(string.format("## Dungeon (%s), slimes level %d, %d seeds a probe", MAP, LEVEL, SEEDS))
	print("")
	print(
		"| team | tier | best level | waves cleared a level up | ranged out of danger | skills a run | damage share | healed a run |"
	)
	print("|---|---|---|---|---|---|---|---|")
	local rows = {
		{ "WWWW", "wood" },
		{ "GGGG", "wood" },
		{ "RRRR", "wood" },
		{ "MMMM", "wood" },
		{ "HHHH", "wood" },
		{ "AAAA", "wood" },
		{ "BBBB", "wood" },
		{ "GWRH", "wood" },
		{ "GMMH", "wood" },
		{ "WRMA", "wood" },
		{ "GGHA", "wood" },
		{ "GWRH", "bramble" },
	}
	for _, row in rows do
		local best = bestLevel(row[1], row[2])
		local _, above = clearShare(row[1], row[2], best + 1, newTally())
		local tally = newTally()
		clearShare(row[1], row[2], math.max(1, best), tally)
		print(
			string.format(
				"| %s | %s | %d | %.1f | %s | %s | %s | %.0f |",
				row[1],
				row[2],
				best,
				above,
				if tally.ranged > 0 then string.format("%.0f%%", tally.safe / tally.ranged * 100) else "-",
				casts(tally),
				shares(tally),
				tally.healed / SEEDS
			)
		)
	end
	print("")
end

-- Each boss and mini-boss of the map (the boss skills plan's measure: a mini-boss beaten 80-90% of the time, a boss
-- 65-75%): mixed teams at their best level, every run meeting that one on its wave; the share of the runs that reach
-- its wave and beat it. Only asked for by name.
if PART == "bosses" then
	print(string.format("## Bosses (%s), slimes level %d, %d seeds; beaten / reached at the team's best level", MAP, LEVEL, SEEDS))
	print("")
	local defs = {}
	for _, def in (D.Maps :: any)[MAP].monsters do
		if def.role == "miniboss" or def.role == "boss" then
			table.insert(defs, def)
		end
	end
	local head, line = "| team | best level |", "|---|---|"
	for _, def in defs do
		head ..= " " .. def.name .. " (" .. def.role .. ") |"
		line ..= "---|"
	end
	print(head)
	print(line)
	-- (a boss's own `strength` counts only in its own fights: off for the level search and for the other role)
	local strengths = {}
	for _, def in (D.Maps :: any)[MAP].monsters do
		strengths[def] = def.strength
		def.strength = nil
	end
	for _, row in { { "GWRH", "wood" }, { "GMMH", "wood" }, { "WRMA", "wood" }, { "GGHA", "wood" } } do
		-- (the level the team's waves allow: found with the bosses as they were before the boss skills plan, which
		-- never stopped a run, so the boss's own strength does not move the level it is measured at)
		local roleAttack, roleHp = D.RoleAttack, D.RoleHp
		D.RoleAttack, D.RoleHp = {}, { miniboss = 3, boss = 5 }
		local best = math.max(1, bestLevel(row[1], row[2]))
		D.RoleAttack, D.RoleHp = roleAttack, roleHp
		local out = string.format("| %s | %d |", row[1], best)
		for _, def in defs do
			local wave = if def.role == "boss" then D.BossWave else D.MiniBossWave
			local reached, beaten = 0, 0
			local tally = newTally()
			-- (the other of the two roles as it was before, so the runs reach this one's wave as often as the waves allow)
			local other = if def.role == "boss" then "miniboss" else "boss"
			local oldHp = { miniboss = 3, boss = 5 }
			local attack, hp = D.RoleAttack[other], D.RoleHp[other]
			D.RoleAttack[other], D.RoleHp[other] = 1, oldHp[other]
			def.strength = strengths[def]
			for seed = 1, SEEDS do
				local done = dungeonRun(row[1], row[2], best, seed, tally, { [def.role] = def })
				reached += if done >= wave - 1 then 1 else 0
				beaten += if done >= wave then 1 else 0
			end
			def.strength = nil
			D.RoleAttack[other], D.RoleHp[other] = attack, hp
			local won = math.max(1, tally.bossWon or 0)
			out ..= string.format(
				" %.0f%% (%d), %.0f s, %.0f%% HP left, %.0f blows (%.0f skill) %.0f dmg |",
				beaten / math.max(1, reached) * 100,
				reached,
				(tally.bossSeconds or 0) / won,
				(tally.bossLeft or 0) / won * 100,
				(tally.bossBlows or 0) / SEEDS,
				(tally.bossSkills or 0) / SEEDS,
				(tally.bossDamage or 0) / SEEDS
			)
		end
		print(out)
	end
	for def, strength in strengths do
		def.strength = strength
	end
	print("")
end

-- The team sheet's tactics (docs/WEAPONS.md 6): the same mixed teams in the dungeon under each tactic: the highest level
-- cleared in half the runs and the waves cleared one level above it. Only asked for by name (it is slow).
if PART == "tactics" then
	print(string.format("## Tactics in the dungeon (%s), slimes level %d, %d seeds a probe", MAP, LEVEL, SEEDS))
	print("")
	print("| team | tier | tactic | best level | waves cleared a level up |")
	print("|---|---|---|---|---|")
	for _, row in { { "GWRH", "wood" }, { "GMMH", "wood" }, { "WRMA", "wood" }, { "GWRH", "bramble" } } do
		for _, tactic in K.Tactics.Order do
			TACTIC = tactic
			local best = bestLevel(row[1], row[2])
			local _, above = clearShare(row[1], row[2], best + 1, newTally())
			print(string.format("| %s | %s | %s | %d | %.1f |", row[1], row[2], tactic, best, above))
		end
	end
	TACTIC = "balanced"
	print("")
end

-- One match-up as the Arena fights it: the first team attacks on odd seeds and defends on even ones. Its win share, the
-- share of fights that ran to the time limit, its healing as a share of the damage it took, and the average length.
-- `extras` are the second team's slimes' extra level points.
local function matchUp(a: string, tierA: string, b: string, tierB: string, extras: { number }?): (number, number, number, number)
	local wins, timeouts, seconds, healed, taken = 0, 0, 0, 0, 0
	for seed = 1, SEEDS do
		local aAttacks = seed % 2 == 1
		local first = team(a, tierA, "a", seed, false)
		local second = team(b, tierB, "b", seed * 7, false, extras)
		local replay = if aAttacks
			then ArenaFight.simulate(first, second, seed)
			else ArenaFight.simulate(second, first, seed)
		seconds += replay.seconds
		timeouts += if replay.seconds >= Config.Arena.MaxFightSeconds - 1e-6 then 1 else 0
		wins += if replay.won == aAttacks then 1 else 0
		-- (the first team's fighters are "a:a1" or "d:a1": the letter after the side's prefix)
		for _, step in replay.steps do
			for _, event in step.events do
				if event.kind == "heal" and event.amount and event.from:sub(3, 3) == "a" then
					healed += event.amount
				elseif event.kind == "hit" and event.amount and event.to:sub(3, 3) == "a" then
					taken += event.amount
				end
			end
		end
	end
	return wins / SEEDS, timeouts / SEEDS, healed / math.max(1e-9, taken), seconds / SEEDS
end

local function matchRow(a: string, tierA: string, b: string, tierB: string, question: string, extras: { number }?)
	local win, timeout, heal, seconds = matchUp(a, tierA, b, tierB, extras)
	print(
		string.format(
			"| %s %s | %s %s | %s | %.0f%% | %.0f%% | %.0f%% | %.0f |",
			a,
			tierA,
			b,
			tierB,
			question,
			win * 100,
			timeout * 100,
			heal * 100,
			seconds
		)
	)
end

local HEADER = "| first team | second team | question | first wins | to the limit | first healed / taken | seconds |"

if PART == nil or PART == "teams" then
	print(string.format("## Team against team (the Arena's fight), slimes level %d, %d seeds", LEVEL, SEEDS))
	print("")
	print(HEADER)
	print("|---|---|---|---|---|---|---|")
	local rows = {
		{ "GWRH", "wood", "GWRH", "wood", "the mirror (50%)" },
		{ "GHHR", "wood", "WRMA", "wood", "can healing stall?" },
		{ "RRMH", "wood", "WWGA", "wood", "ranged against melee" },
		{ "GGHA", "wood", "WRMA", "wood", "protected back row (65-70% at most)" },
		{ "HHGW", "wood", "WWRM", "wood", "two Healers against hitters" },
		{ "GWRH", "wood", "GMAH", "wood", "both have a way to win" },
		{ "GMMH", "wood", "GWRH", "wood", "tank and mages clump" },
		{ "GWRH", "wood", "WRMA", "wood", "one Healer against none" },
	}
	for _, letter in { "W", "G", "R", "M", "H", "A", "B" } do
		table.insert(rows, { string.rep(letter, 4), "wood", "GWRH", "wood", "four of one class never the best" })
	end
	table.insert(rows, { "GWRH", "wood", "BBBB", "wood", "weapons over none, same stats" })
	for _, row in rows do
		matchRow(row[1], row[2], row[3], row[4], row[5])
	end
	print("")
end

if PART == nil or PART == "tiers" then
	print(string.format("## Tiers against Common (the Arena's fight), slimes level %d, %d seeds", LEVEL, SEEDS))
	print("")
	print(HEADER)
	print("|---|---|---|---|---|---|---|")
	for _, letters in { "GWRH", "WRMA" } do
		for index = 2, #Config.Smithy.TierOrder do
			local tier = Config.Smithy.TierOrder[index]
			matchRow(letters, tier, letters, "wood", "same stats")
			local extras = {}
			for slot = 1, #letters do
				local letter = letters:sub(slot, slot)
				extras[slot] = points(letter, tier) - points(letter, "wood")
			end
			matchRow(letters, tier, letters, "wood", "same Arena power", extras)
		end
	end
	-- a well-built Common team against badly built Mythic and Legendary ones, at the same slime stats
	for _, letter in { "W", "G", "M", "A", "H" } do
		for _, tier in { "bramble", "legend" } do
			matchRow("GWRH", "wood", string.rep(letter, 4), tier, "a good Common build against a poor one")
		end
	end
	-- (the Brawlers get the level points the Common weapons add: the class against none at the same power)
	local extras = {}
	for slot = 1, 4 do
		extras[slot] = points(("GWRH"):sub(slot, slot), "wood")
	end
	matchRow("GWRH", "wood", "BBBB", "wood", "weapons over none, same Arena power", extras)
	print("")
end
