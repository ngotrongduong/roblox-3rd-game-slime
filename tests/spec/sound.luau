local Config = require("../../src/shared/Config")
local SoundRules = require("../../src/shared/SoundRules")
local WorldPlan = require("../../src/shared/WorldPlan")

local S = Config.Sound

return function(T)
	T.test("take: never the last take twice running, always in range", function()
		for count = 1, 6 do
			for last = 1, count do
				for i = 0, 20 do
					local pick = SoundRules.take(count, last, i / 21)
					T.ok(pick >= 1 and pick <= count, "in range")
					if count > 1 then
						T.ok(pick ~= last, "not the last")
					end
				end
			end
		end
		T.eq(SoundRules.take(3, nil, 0.999), 3)
	end)

	T.test("cue: prefix groups, own settings win", function()
		T.eq(SoundRules.cue("hit.slash").Group, "Combat")
		T.eq(SoundRules.cue("egg.crack").Group, "World")
		T.eq(SoundRules.cue("ui.open").Group, "Ui")
		T.eq(SoundRules.cue("fight.wave").Group, "Ui")
		T.eq(SoundRules.cue("eat").MaxDistance, 45)
		T.eq(SoundRules.cue("swing.sword").Cooldown, S.Mix.Cooldown)
	end)

	T.test("place: villages, the hub, the Heart, the regions", function()
		local v = WorldPlan.Villages[1]
		T.eq(SoundRules.place(v.x, v.z), "village")
		T.eq(SoundRules.place(WorldPlan.Hub.x, WorldPlan.Hub.z), "market")
		T.eq(SoundRules.place(WorldPlan.Heart.x, WorldPlan.Heart.z), "heart")
		T.eq(SoundRules.place(0, 1450), "meadow") -- the open Vale sounds like the meadow
		T.eq(SoundRules.bed("village", true), "village_night")
		T.eq(SoundRules.bed("ember", false), "ember")
		T.eq(SoundRules.bed("market", false), "market_day")
		T.eq(SoundRules.bed("x", false, "lava"), "ember")
		T.eq(SoundRules.music("village", true), "village_night")
		T.eq(SoundRules.music("meadow", false, "ice"), "dungeon_ice")
	end)

	T.test("every key the rules name has its recordings", function()
		local function has(key: string)
			T.ok((S.Fx :: any)[key] ~= nil, "Fx." .. key)
		end
		for _, cues in SoundRules.Elements do
			for _, key in cues :: any do
				has(key)
			end
		end
		for _, key in S.Impacts :: any do
			has(key)
		end
		for _, kind in S.Voices :: any do
			has("voice." .. kind)
		end
		for _, family in { "sword", "legend", "shield", "staff", "focus", "kit", "bow" } do
			has(SoundRules.swing(family, false))
			has(SoundRules.hit(family))
		end
		has(SoundRules.swing(nil, true))
		for _, place in { "village", "meadow", "mushroom", "ember", "frost", "heart", "market" } do
			for _, night in { false, true } do
				T.ok((S.Beds :: any)[SoundRules.bed(place, night)] ~= nil, "bed " .. place)
				T.ok((S.Music :: any)[SoundRules.music(place, night)] ~= nil, "music " .. place)
				for _, call in SoundRules.calls(place, night) do
					T.ok((S.Calls :: any)[call] ~= nil, "call " .. call)
				end
			end
		end
		for _, map in { "meadow", "mushroom", "lava", "ice" } do
			T.ok((S.Beds :: any)[SoundRules.bed("", false, map)] ~= nil, "bed " .. map)
			T.ok((S.Music :: any)[SoundRules.music("", false, map)] ~= nil, "music " .. map)
		end
		for _, element in S.Elements :: any do
			T.ok(SoundRules.Elements[element] ~= nil, "element " .. element)
		end
	end)

	T.test("skillCues: class skills by the table, monster specials by kind and map", function()
		local meteor = SoundRules.skillCues("meteor", nil, nil) :: any
		T.eq(meteor.release, "release.fire")
		T.eq(meteor.impact, "impact.meteor")
		T.eq((SoundRules.skillCues("bloom_mend", { kind = "mend" }, "meadow") :: any).release, "heal")
		T.eq(
			(SoundRules.skillCues("bramble_burst", { kind = "all" }, "meadow", true) :: any).impact,
			"impact.explosion"
		)
		T.eq((SoundRules.skillCues("x", { kind = "single" }, "lava") :: any).release, "release.fire")
		T.eq(SoundRules.skillCues("x", nil, nil), nil)
		T.eq(SoundRules.voice("green_boar"), "voice.beast")
		T.eq(SoundRules.voice("nobody"), "voice.slime")
	end)
end
