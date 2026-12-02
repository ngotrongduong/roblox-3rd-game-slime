--!nocheck
-- How fast do Recruit Tokens come, and what do the Inn's guests cost in days? (the owner, 2026-12-02: a new currency to
-- recruit wandering slimes at the Inn, from PvP points, bosses, treasure, the wheel and the daily and hourly gifts).
--   lune run tools/balance/recruit_road.luau
--
-- What is assumed (a play test moves these; every reward number is read from Config):
--   * ACTIVE plays 3 hours a day, logs in every day, finishes the weekly chest, buys the PvP shop's tokens every week;
--     CASUAL plays 1 hour a day on 5 days of 7, buys 2 shop tokens a week and finishes the weekly chest every other week;
--   * an hour of play beats `minis` mini guards, `bosses` boss guards and `megas` of the Heart and opens `chests` chests
--     (twelve lie in the world, each comes back 3 minutes after it is opened, and the server shares them);
--   * the free wheel spin is the only spin (spins bought or banked add the token slice's share each).
-- It fails when a single source is more than half of an ACTIVE player's tokens, or treasure alone brings a token an hour.
local process = require("@lune/process")
local Config = require("../../src/shared/Config")
local W = require("../../src/shared/Wanderers")

local C = Config.Inn
local TOKEN = C.Token

local PLAYERS = {
	{
		name = "ACTIVE",
		hours = 3,
		days = 7,
		minis = 4,
		bosses = 1,
		megas = 0.2,
		chests = 6,
		shop = 5,
		weekly = 1,
	},
	{
		name = "CASUAL",
		hours = 1,
		days = 5,
		minis = 2,
		bosses = 0.5,
		megas = 0,
		chests = 3,
		shop = 2,
		weekly = 0.5,
	},
}

-- the expected tokens of one reward row list (Config.World.Reward lines)
local function lineTokens(lines): number
	local sum = 0
	for _, line in lines do
		if line.item == TOKEN then
			sum += line.chance * (line.min + line.max) / 2
		end
	end
	return sum
end

-- the tokens in a reward spec's items (Config.Rewards shapes)
local function itemTokens(spec): number
	local sum = 0
	for _, item in (spec and spec.items) or {} do
		if item.id == TOKEN then
			sum += item.count
		end
	end
	return sum
end

local R = Config.Rewards
local dailyWeek = 0
for _, day in R.Daily do
	dailyWeek += itemTokens(day)
end
local online = 0
for _, gift in R.Online do
	online += itemTokens(gift)
end
local wheelShare, wheelTotal = 0, 0
for _, slice in Config.Wheel.Slices do
	wheelTotal += slice.weight
	if itemTokens(slice.reward) > 0 then
		wheelShare += slice.weight * itemTokens(slice.reward)
	end
end
local shopRow
for _, row in Config.Arena.Shop do
	if row.item == TOKEN then
		shopRow = row
	end
end
local reward = Config.World.Reward

local failed = false
local perDay = {}
for _, p in PLAYERS do
	local week = {
		daily = dailyWeek * p.days / 7,
		online = online * p.days,
		wheel = wheelShare / wheelTotal * p.days,
		weekly = itemTokens(R.WeeklyChest) * p.weekly,
		shop = math.min(p.shop, shopRow.weeklyLimit),
		guards = p.days
			* p.hours
			* (p.minis * lineTokens(reward.mini) + p.bosses * lineTokens(reward.boss) + p.megas * lineTokens(reward.mega)),
		treasure = p.days * p.hours * p.chests * Config.World.Chests.TokenChance,
	}
	local total = 0
	for _, v in week do
		total += v
	end
	print(string.format("%s: %.1f tokens a week, %.2f a day (%d h a day, %d days a week)", p.name, total, total / 7, p.hours, p.days))
	for _, source in { "shop", "guards", "daily", "weekly", "online", "treasure", "wheel" } do
		print(string.format("   %-9s %5.2f a week  %3d%%", source, week[source], math.round(week[source] / total * 100)))
		if p.name == "ACTIVE" and week[source] > total / 2 then
			print("   FAIL: one source is more than half")
			failed = true
		end
	end
	print(string.format("   (the shop's %d a week cost %d PvP points)", week.shop, week.shop * shopRow.price))
	perDay[p.name] = total / 7
end
-- A player who does nothing but sweep the chests (twelve lie 500 studs apart and each comes back 3 minutes after it is
-- opened, so about one a minute on foot).
local SWEEP_PER_HOUR = 60
local sweep = SWEEP_PER_HOUR * Config.World.Chests.TokenChance
print(string.format("A chest sweeper (%d chests an hour) gets %.2f tokens an hour", SWEEP_PER_HOUR, sweep))
if sweep >= 1 then
	print("FAIL: treasure alone brings a token an hour")
	failed = true
end

-- ===== the guests: how often each kind sits at the bar, what it costs =====
local N = 50000
local kinds = { none = 0, dual = 0, material = 0, secret = 0 }
local cost = { none = 0, dual = 0, material = 0, secret = 0 }
local inn = { hour = 1, seed = 0, level = 100, rare = 1, count = 1, taken = {} }
for i = 1, N do
	inn.seed = i
	local g = W.guest(inn, 1)
	local kind = g.slime.appearanceMutation.type
	kinds[kind] += 1
	cost[kind] += g.price
end
print("")
print("The guests (rare factor 1; a better Breeding House and luck raise the rare ones as breeding's own odds do):")
print("   kind       share   average price   days of tokens (ACTIVE / CASUAL)   seen a day at 3 guests, 3 h")
for _, kind in { "none", "dual", "material", "secret" } do
	local price = cost[kind] / math.max(kinds[kind], 1)
	print(
		string.format(
			"   %-9s %5.1f%%   %6.1f          %5.1f / %5.1f                       %.2f",
			kind,
			kinds[kind] / N * 100,
			price,
			price / perDay.ACTIVE,
			price / perDay.CASUAL,
			kinds[kind] / N * 3 * 3
		)
	)
end
-- The level ladder: a recruit at the band's top raises the anchor by that much. It must stay slower than breeding and
-- training's own road: tools/balance/income_model's slime level 8 at village 10 to 40 at village 50, in the some 38
-- hours of play docs/ECONOMY.md's road takes to village 50 (measured with the material gate), at ACTIVE's hours a day.
local topPlain = W.price({ type = "none" }, math.floor(100 * C.LevelBand[2]), 100)
local perDayTop = perDay.ACTIVE / topPlain
local ladder = C.LevelBand[2] ^ perDayTop - 1
local road = (40 / 8) ^ (PLAYERS[1].hours / 38) - 1
print("")
print(
	string.format(
		"Ladder: the strongest plain guest costs %d; ACTIVE can take %.2f a day, so the guests climb at most %.1f%% a day"
			.. " (breeding's road: %.1f%% a day)",
		topPlain,
		perDayTop,
		ladder * 100,
		road * 100
	)
)
if ladder >= road then
	print("FAIL: recruiting climbs faster than breeding")
	failed = true
end
if failed then
	process.exit(1)
end
