--!nocheck
-- Does the village's build material arrive in time? (the owner, 2026-12-01: "tỷ lệ drop đồ cần phải tính toán để phù
-- hợp với tốc độ phát triển của làng"). For each of the five eras it sums the material its ten steps ask of all six
-- areas (Config.Village.UpgradeMaterials), holds that against the hours the owner's road allots those levels (the same
-- target road road_sim solves the prices from, whose sums docs/ECONOMY.md records), and prints what one player's hands
-- and his squads bring in those hours (Config.Harvest).
--   lune run tools/balance/material_road.luau
--
-- What is assumed (a play test moves these, and Config.Harvest with them):
--   * the player gathers while the farm earns, so a stretch takes the longer of its coin hours and its material hours;
--   * he spends the stretch gathering its own tier, walking from node to node;
--   * a team wins FIGHTS_PER_TEAM_HOUR fights an hour and a new team is at full use TEAM_RAMP_LEVELS levels after it
--     opens (both the same as road_sim).
-- It fails when a stretch falls outside the design: tier 1 is the player's own hands (the owner: "lúc đầu người chơi
-- phải chạy ra ngoài chặt cây"), tiers 2-5 are about half hands and half squads, and from tier 2 on the coins must stay
-- the gate, not the material.
local process = require("@lune/process")
local Config = require("../../src/shared/Config")
local Village = require("../../src/shared/Village")

local AREAS = #Config.Village.Areas
local H = Config.Harvest

-- ===== the owner's road =====
-- The same four numbers road_sim solves the prices from; their sums are the hours in docs/ECONOMY.md.
local FIRST_MINUTES = 0.6
local EARLY_GROWTH = 1.155
local LATE_GROWTH = 1.12
local LATE_FROM = 20

local function targetMinutes(level: number): number
	if level < LATE_FROM then
		return FIRST_MINUTES * EARLY_GROWTH ^ (level - 1)
	end
	return FIRST_MINUTES * EARLY_GROWTH ^ (LATE_FROM - 1) * LATE_GROWTH ^ (level - LATE_FROM)
end

-- ===== the player =====
local FIGHTS_PER_TEAM_HOUR = 40
local TEAM_RAMP_LEVELS = 5

local function teams(level: number): number
	local sum = 1
	for index = 2, #Config.Zombies.TeamOpensAt do
		sum += math.clamp((level - Config.Zombies.TeamOpensAt[index] + 1) / TEAM_RAMP_LEVELS, 0, 1)
	end
	return sum
end

-- What his hands bring in an hour: the swinging, or how fast the patch grows back, whichever is slower.
local function handPerHour(tier, yield: number): number
	local swinging = 3600 / (tier.walkSeconds + tier.hits * H.SwingSeconds) * yield
	local patch = tier.nodes * yield * 3600 / tier.respawnSeconds
	return math.min(swinging, patch)
end

-- One era's ten steps: the material all six areas ask for, the hours the road allots them, the average teams out there.
local function stretch(era: number)
	local tier = H.Tiers[era]
	local need, minutes, teamSum, steps = 0, 0, 0, 0
	for level = math.max(1, (era - 1) * H.TierLevels), era * H.TierLevels - 1 do
		local item, amount = Village.upgradeMaterial(level)
		assert(item == tier.item, `era {era} builds in {item} but Config.Harvest.Tiers[{era}] gathers {tier.item}`)
		need += amount * AREAS
		minutes += targetMinutes(level)
		teamSum += teams(level)
		steps += 1
	end
	-- the pickaxe the Forge sells for the next tier is paid for out of this era's own material (Config.Harvest.Tools)
	local tool = H.Tools[era]
	if tool then
		assert(tool.item == tier.item, `Tools[{era}] costs {tool.item} but era {era} gathers {tier.item}`)
		need += tool.count
	end
	return need, minutes / 60, teamSum / steps
end

-- ===== the table =====
local function report(label: string, yieldFactor: number): number
	print(
		`\n{label}: {FIGHTS_PER_TEAM_HOUR} fights an hour a team, the material of each region's own packs`
	)
	print(
		"era | material | village | needs | road hours | needs/h | hands/h | share | squads/h | together/h | material hours | the stretch really takes | reached at"
	)
	local bad, clock, coinClock = 0, 0, 0
	for era, tier in H.Tiers do
		local need, coinHours, teamCount = stretch(era)
		local hand = handPerHour(tier, tier.yield * yieldFactor)
		local squads = teamCount * FIGHTS_PER_TEAM_HOUR * tier.dropPerFight
		local together = hand + squads
		local materialHours = need / together
		local real = math.max(coinHours, materialHours)
		local share = hand / together
		clock += real
		coinClock += coinHours
		-- tier 1 is his own hands; from tier 2 on the hands are about half and the coins must stay the gate
		local want = if era == 1 then share >= 0.8 else share >= 0.3 and share <= 0.7 and materialHours <= coinHours
		if not want then
			bad += 1
		end
		print(
			string.format(
				"%3d | %-8s | %2d-%2d | %6d | %9.2f | %7.0f | %7.0f | %4.0f%% | %8.0f | %10.0f | %13.2f | %8.2f (%4.2fx) | %6.2f %s",
				era,
				tier.item,
				math.max(1, (era - 1) * H.TierLevels),
				era * H.TierLevels,
				need,
				coinHours,
				need / coinHours,
				hand,
				share * 100,
				squads,
				together,
				materialHours,
				real,
				real / coinHours,
				clock,
				if want then "" else "<-- OUT OF BAND"
			)
		)
	end
	print(
		string.format(
			"village 50 reached at %.1f h with the material gate, %.1f h on coins alone (%.2fx); docs/ECONOMY.md allots %.1f h",
			clock,
			coinClock,
			clock / coinClock,
			coinClock
		)
	)
	return bad
end

local bad = report("THE REAL NUMBERS (Config.Harvest)", 1)

-- The control: halve every node's yield and the stretches must fall out of band, or this check proves nothing.
print("\n-- control --")
local control = report("HALF THE YIELD (this must fail)", 0.5)
if control == 0 then
	print("\nMATERIAL ROAD BROKEN: the control passed, so the bands above test nothing")
	process.exit(1)
end

if bad > 0 then
	print(`\nMATERIAL ROAD FAILED: {bad} of {#H.Tiers} stretches out of band`)
	process.exit(1)
end
print("\nMATERIAL ROAD OK")
