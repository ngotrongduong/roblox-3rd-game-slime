local AnalyticsMap = require("../../src/shared/AnalyticsMap")
local Config = require("../../src/shared/Config")
local FarmState = require("../../src/shared/FarmState")
local Feedback = require("../../src/shared/Feedback")
local Guide = require("../../src/shared/Guide")

return function(T)
	local F = Config.Feedback

	T.test("coin flows: actions, purchases and modules get their Economy kind", function()
		T.eq(AnalyticsMap.kind("Sell"), "Shop")
		T.eq(AnalyticsMap.kind("UpgradeArea"), "Upgrade")
		T.eq(AnalyticsMap.kind("Robux:goldPouch"), "IAP")
		T.eq(AnalyticsMap.kind("ClaimDaily"), "TimedReward")
		T.eq(AnalyticsMap.kind("ZombieFights"), "Gameplay")
		T.eq(AnalyticsMap.kind("Something new"), "Other")
	end)

	T.test("the tutorial's steps are the onboarding funnel in order, done last", function()
		T.eq(AnalyticsMap.Done, Guide.Done)
		local steps = Config.Guide.Steps
		for index, step in steps do
			local at, name = AnalyticsMap.tutorialStep(step)
			T.eq(at, index)
			T.eq(name, string.format("%02d %s", index, step))
		end
		T.eq((AnalyticsMap.tutorialStep(Guide.Done)), #steps + 1)
		T.eq((AnalyticsMap.tutorialStep("nonsense")), nil)
		T.ok(#steps + 1 <= 100, "Roblox's funnel holds 100 steps")
	end)

	T.test("custom fields: at most three, named as Roblox reads them", function()
		local fields = AnalyticsMap.fields({ "a", "b", "c", "d" })
		T.eq(fields.CustomField01, "a")
		T.eq(fields.CustomField03, "c")
		T.eq(fields.CustomField04, nil)
	end)

	T.test("a message: stars 1-5, a known topic, a short line, a known device", function()
		local ok = Feedback.check({ rating = 4, topic = "Bug", text = "  eggs stuck  ", device = "Phone" }, nil, 1000)
		T.ok(ok ~= nil)
		if ok then
			T.eq(ok.rating, 4)
			T.eq(ok.topic, "Bug")
			T.eq(ok.text, "eggs stuck")
			T.eq(ok.device, "Phone")
		end
		local bare = Feedback.check({ rating = 1 }, nil, 1000)
		T.ok(bare ~= nil and bare.topic == "None" and bare.text == "" and bare.device == "Unknown")
		for _, bad in
			{
				{ rating = 0 },
				{ rating = 6 },
				{ rating = 2.5 },
				{ rating = "5" },
				{ rating = 3, topic = "Hack" },
				{ rating = 3, text = 5 },
				{ rating = 3, text = string.rep("a", F.MaxChars + 1) },
				{ rating = 3, device = "Fridge" },
			}
		do
			local message, why = Feedback.check(bad, nil, 1000)
			T.eq(message, nil)
			T.ok(why ~= nil)
		end
		T.eq(select(2, Feedback.check("nope", nil, 1000)), "BAD_REQUEST")
		T.ok(Feedback.check({ rating = 3, text = string.rep("a", F.MaxChars) }, nil, 1000) ~= nil)
	end)

	T.test("one message a player every CooldownSeconds", function()
		T.eq(select(2, Feedback.check({ rating = 5 }, 1000, 1000 + F.CooldownSeconds - 1)), "COOLDOWN")
		T.ok(Feedback.check({ rating = 5 }, 1000, 1000 + F.CooldownSeconds) ~= nil)
	end)

	T.test("the card asks once, after AskAfterSeconds with the tutorial done", function()
		local farm = FarmState.newFarm(0)
		farm.lifetime.secsPlayed = F.AskAfterSeconds
		T.ok(not Feedback.due(farm), "not during the tutorial")
		farm.tutorialDone = true
		T.ok(Feedback.due(farm))
		farm.lifetime.secsPlayed = F.AskAfterSeconds - 1
		T.ok(not Feedback.due(farm), "not before the time")
		farm.lifetime.secsPlayed = F.AskAfterSeconds
		farm.feedbackAsked = true
		T.ok(not Feedback.due(farm), "asked already")
		farm.feedbackAsked = nil
		farm.feedbackAt = 5
		T.ok(not Feedback.due(farm), "sent one already")
	end)

	T.test("the kept record has no name or user id, and survives a save repair", function()
		local farm = FarmState.newFarm(0)
		farm.lifetime.secsPlayed = 5400
		local message = Feedback.check({ rating = 2, topic = "Too slow", text = "hi" }, nil, 86400) :: any
		local entry = Feedback.entry(message, "hi", farm, 86400, 12)
		T.eq(entry.r, 2)
		T.eq(entry.hrs, 1.5)
		T.eq(entry.v, 12)
		T.eq(entry.userId, nil)
		T.eq(entry.name, nil)
		T.eq(Feedback.dayKey(86400), "1970-01-02")
		farm.feedbackAt = 77
		farm.feedbackAsked = true
		local repaired = FarmState.repair(farm, 100)
		T.eq(repaired.feedbackAt, 77)
		T.eq(repaired.feedbackAsked, true)
	end)
end
