--!strict
-- Events that bring players back: Rainbow Hour (UTC windows, the x2 on luck) and the Welcome Back gift (time away read before
-- the offline catch-up, a gift of 3 or 7 days, a claim that pays once, a save that keeps it).
local Config = require("../../src/shared/Config")
local Events = require("../../src/shared/Events")
local FarmSave = require("../../src/shared/FarmSave")
local FarmState = require("../../src/shared/FarmState")
local Luck = require("../../src/shared/Luck")
local ProfileLogic = require("../../src/shared/ProfileLogic")
local Rng = require("../../src/shared/Rng")
local VillageRequests = require("../../src/shared/VillageRequests")
local VillageSim = require("../../src/shared/VillageSim")
local WelcomeBack = require("../../src/shared/WelcomeBack")

local DAY = 86400
-- midnight UTC of a day; Rainbow Hour starts at 01:00 and 13:00 UTC
local D = 20000 * DAY
local R = Config.Events.RainbowHour

local function env(): any
	return {}
end

return function(T: any)
	T.test("Rainbow Hour: just before, inside, at the end, and the next start", function()
		Events.forceRainbow(0)
		local active, endsAt, nextAt = Events.rainbow(D + 3599)
		T.ok(not active)
		T.eq(endsAt, nil)
		T.eq(nextAt, D + 3600)
		active, endsAt, nextAt = Events.rainbow(D + 3600 + 10)
		T.ok(active)
		T.eq(endsAt, D + 3600 + R.Seconds)
		T.eq(nextAt, D + 13 * 3600)
		-- the end second is already out
		active, _, nextAt = Events.rainbow(D + 3600 + R.Seconds)
		T.ok(not active)
		T.eq(nextAt, D + 13 * 3600)
		-- the evening window, then the next day's first
		active, endsAt = Events.rainbow(D + 13 * 3600)
		T.ok(active)
		T.eq(endsAt, D + 14 * 3600)
		active, _, nextAt = Events.rainbow(D + 14 * 3600)
		T.ok(not active)
		T.eq(nextAt, D + DAY + 3600)
	end)

	T.test("Rainbow Hour across midnight", function()
		local keep, keepSeconds = R.StartHoursUtc, R.Seconds
		R.StartHoursUtc = { 23 }
		R.Seconds = 7200
		local active, endsAt = Events.rainbow(D + 23 * 3600 + 5)
		T.ok(active)
		T.eq(endsAt, D + DAY + 3600)
		-- after midnight the window of the day before is still on
		active, endsAt = Events.rainbow(D + DAY + 30)
		T.ok(active, "a window that began the evening before")
		T.eq(endsAt, D + DAY + 3600)
		T.ok(not (Events.rainbow(D + DAY + 3600)))
		R.StartHoursUtc, R.Seconds = keep, keepSeconds
	end)

	T.test("a forced Rainbow Hour runs until its end and no longer", function()
		Events.forceRainbow(D + 5 * 3600)
		local active, endsAt = Events.rainbow(D + 4 * 3600)
		T.ok(active)
		T.eq(endsAt, D + 5 * 3600)
		T.ok(not (Events.rainbow(D + 5 * 3600)))
		Events.forceRainbow(0)
		T.ok(not (Events.rainbow(D + 4 * 3600)))
	end)

	T.test("Rainbow Hour doubles Luck.multiplier as a real factor, and only inside the hour", function()
		Events.forceRainbow(0)
		local farm: any = FarmState.newFarm(D)
		local outside = Luck.multiplier(farm, D + 100)
		local inside = Luck.multiplier(farm, D + 3600 + 100)
		T.eq(outside, 1)
		T.eq(inside, R.LuckFactor * outside)
		-- a luck label (curve) keeps its curve; the hour multiplies on top of it
		farm.luckPotionUntil = D + DAY
		T.near(Luck.multiplier(farm, D + 3600 + 100), R.LuckFactor * Luck.multiplier(farm, D + 100), 1e-9)
		-- the shop's label and real factor are untouched
		local label, real = Luck.view(farm, D + 3600 + 100)
		T.eq(label, Config.Luck.Potion)
		T.eq(real, Luck.real(label))
		-- the cap on a chance still holds
		T.eq(Luck.chance(0.9, inside), Config.Mutation.ChanceCap)
	end)

	T.test("away time is read before the catch-up moves it: 2 days no gift, 3 small, 7 big", function()
		local w = Config.Events.WelcomeBack
		for _, case in { { 2, nil }, { 3, 3 }, { 7, 7 } } do
			local farm: any = FarmState.newFarm(D)
			local last = D + DAY * 10 - case[1] * DAY - 100
			farm.lastSimulatedAt = last
			local now = D + DAY * 10
			-- the order of server/Village: offer from the saved time, then catch up
			local days = WelcomeBack.offer(farm, now - farm.lastSimulatedAt)
			local after = VillageSim.catchUp(farm, last, now, Rng.new(1))
			T.eq(days, case[2], case[1] .. " days away")
			T.eq(after.lastSimulatedAt, now)
			T.eq(if after.welcomeBack then after.welcomeBack.days else nil, case[2])
			-- control: read after the catch-up, the same farm shows no time away
			T.eq(WelcomeBack.offer(after, now - after.lastSimulatedAt), nil)
		end
		T.eq(w.MinDays, 3)
		-- a brand-new farm gets nothing
		local fresh: any = FarmState.newFarm(D)
		T.eq(WelcomeBack.offer(fresh, D - fresh.lastSimulatedAt), nil)
		T.eq(fresh.welcomeBack, nil)
	end)

	T.test("an unclaimed gift is replaced only by a bigger one", function()
		local farm: any = FarmState.newFarm(D)
		T.eq(WelcomeBack.offer(farm, 4 * DAY), 4)
		T.eq(WelcomeBack.offer(farm, 5 * DAY), nil)
		T.eq(farm.welcomeBack.days, 4)
		T.eq(WelcomeBack.offer(farm, 8 * DAY), 8)
		T.eq(WelcomeBack.offer(farm, 20 * DAY), nil)
		T.eq(farm.welcomeBack.days, 8)
	end)

	T.test(
		"the claim pays once: coins, luck added to a running potion, a Stat Potion; 7 days also a Mutation Potion",
		function()
			local farm: any = FarmState.newFarm(D)
			farm.luckPotionUntil = D + 600
			WelcomeBack.offer(farm, 3 * DAY)
			T.ok(VillageRequests.valid({ action = "ClaimWelcomeBack" }, true))
			local ok, _, coins = VillageRequests.run(farm, { action = "ClaimWelcomeBack" }, D, env())
			T.ok(ok and coins and coins > 0)
			T.eq(farm.coins, coins)
			T.eq(farm.luckPotionUntil, D + 600 + Config.Events.WelcomeBack.LuckMinutes * 60)
			T.eq(farm.potions.stat, 1)
			T.eq(farm.potions.mutation, 0)
			T.eq(farm.welcomeBack, nil)
			-- a second claim pays nothing
			local ok2, why = VillageRequests.run(farm, { action = "ClaimWelcomeBack" }, D, env())
			T.ok(not ok2)
			T.eq(why, "NONE")
			T.eq(farm.coins, coins)
			T.eq(farm.potions.stat, 1)
			WelcomeBack.offer(farm, 7 * DAY)
			T.ok((WelcomeBack.claim(farm, D)))
			T.eq(farm.potions.stat, 2)
			T.eq(farm.potions.mutation, 1)
		end
	)

	T.test("a pending gift survives a save round trip; an older save loads with none", function()
		local farm: any = FarmState.newFarm(D)
		WelcomeBack.offer(farm, 9 * DAY)
		local load = ProfileLogic.prepareLoad(
			{ schemaVersion = Config.Save.SchemaVersion, savedAt = D, data = farm },
			FarmSave.hooks(),
			D + 1
		)
		T.ok(load.ok)
		T.eq(load.data.welcomeBack.days, 9)
		local view = WelcomeBack.view(load.data, D + 1)
		T.ok(view.big and view.grant.coins > 0)
		-- a damaged field is dropped, not trusted
		farm.welcomeBack = { days = "many" }
		local repaired = FarmState.repair(farm, D)
		T.eq(repaired.welcomeBack, nil)
		-- a save from before the gift (schema 17, no field) migrates and loads
		local old: any = FarmState.newFarm(D)
		old.potions = nil
		old.welcomeBack = nil
		local loaded =
			ProfileLogic.prepareLoad({ schemaVersion = 17, savedAt = D, data = old }, FarmSave.hooks(), D + 1)
		T.ok(loaded.ok and loaded.migrated)
		T.eq(loaded.data.welcomeBack, nil)
		T.eq(WelcomeBack.view(loaded.data, D + 1), nil)
	end)
end
