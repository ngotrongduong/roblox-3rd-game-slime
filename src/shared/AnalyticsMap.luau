--!strict
-- What server/Analytics sends, as data (docs/ANALYTICS.md): the Economy page's kind of each coin flow and the tutorial's
-- steps as the onboarding funnel.
local Config = if script then require(script.Parent.Config) else require("./Config")

local AnalyticsMap = {}

-- The tutorial's last state (shared/Guide.Done).
AnalyticsMap.Done = "done"

-- A coin flow's reason -> the kind the Economy page groups it by. The reason is the village request's action, "Robux:<key>"
-- for a purchase, or the name of the server module whose save change moved the coins.
local Kinds: { [string]: string } = {
	Sell = "Shop",
	SellMany = "Shop",
	SellDish = "Shop",
	BuySpice = "Shop",
	UpgradeArea = "Upgrade",
	SmithyCraft = "Smithy",
	SmithyTemper = "Smithy",
	Revive = "ContextualPurchase",
	WheelSpin = "TimedReward",
	IndexSeen = "TimedReward",
	Rewards = "TimedReward",
	ZombieFights = "Gameplay",
	Dungeon = "Gameplay",
	Arena = "Gameplay",
	Treasure = "Gameplay",
	Village = "Gameplay",
	Guide = "Onboarding",
}

function AnalyticsMap.kind(why: string): string
	if string.sub(why, 1, 6) == "Robux:" then
		return "IAP"
	end
	if string.sub(why, 1, 5) == "Claim" then
		return "TimedReward"
	end
	return Kinds[why] or "Other"
end

-- A tutorial step -> its place in the onboarding funnel (1 = the first step shown) and its name there, "done" last; nil for
-- anything else.
function AnalyticsMap.tutorialStep(step: string): (number?, string?)
	local steps = Config.Guide.Steps
	local at = table.find(steps, step)
	if at then
		return at, string.format("%02d %s", at, step)
	end
	if step == AnalyticsMap.Done then
		return #steps + 1, string.format("%02d done", #steps + 1)
	end
	return nil, nil
end

-- Up to three labels -> the custom fields Roblox reads (CustomField01..03).
function AnalyticsMap.fields(labels: { string }): { [string]: string }
	local out: { [string]: string } = {}
	for index = 1, math.min(#labels, 3) do
		out[string.format("CustomField%02d", index)] = labels[index]
	end
	return out
end

return AnalyticsMap
