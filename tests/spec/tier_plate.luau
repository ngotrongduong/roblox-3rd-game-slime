--!strict
-- The name plate of each monster tier (src/shared/TierPlate, Config.Dungeon.View.Tiers): five tiers, each its own shape sign.
local Config = require("../../src/shared/Config")
local TierPlate = require("../../src/shared/TierPlate")

local V = Config.Dungeon.View

return function(T: any)
	T.test("five tiers, each with its own shape; an unknown tier is a regular", function()
		local want = { regular = "none", elite = "spikes", mini = "diamond", ["local"] = "crown", world = "floating" }
		local seen: { [string]: boolean } = {}
		for tier, sign in want do
			T.eq(TierPlate.style(tier).sign, sign, tier)
			T.ok(not seen[sign], "shape of " .. tier .. " is its own")
			seen[sign] = true
		end
		T.eq(TierPlate.style("nonsense").sign, "none")
		T.eq(TierPlate.style(nil).sign, "none")
	end)

	T.test(
		"the sign points: spikes 2, diamond 1, crown 3, floating 3, none 0, all inside the tag and on the plate",
		function()
			local counts = { none = 0, spikes = 2, diamond = 1, crown = 3, floating = 3 }
			for kind, count in counts do
				local signs, head = TierPlate.signs(kind, 120)
				T.eq(#signs, count, kind)
				T.eq(head > 0, count > 0, kind)
				for _, sign in signs do
					T.ok(math.abs(sign.dx) <= 60, kind .. " stays over the plate")
					T.ok(sign.cy - sign.side * math.sqrt(0.5) >= -1e-6, kind .. " does not rise above the tag")
				end
			end
			local _, crown = TierPlate.signs("crown", 120)
			local _, floating = TierPlate.signs("floating", 120)
			T.ok(floating > crown + V.SignGap - 1e-6, "a floating crown leaves a gap")
		end
	)

	T.test("bosses get a bigger bar and the top bar; regulars and elites do not", function()
		T.ok(TierPlate.style("regular").top ~= true and TierPlate.style("elite").top ~= true)
		T.ok(TierPlate.style("mini").top == true and TierPlate.style("local").top == true)
		T.ok(TierPlate.style("mini").bar > TierPlate.style("elite").bar)
		T.ok(TierPlate.style("local").bar > TierPlate.style("mini").bar)
		T.eq(TierPlate.style("regular").bar, 1)
		T.eq(TierPlate.style("mini").title, "MINI BOSS")
		T.eq(TierPlate.style("local").title, "LOCAL BOSS")
		T.ok((TierPlate.style("local").intro :: number) > (TierPlate.style("mini").intro :: number))
	end)

	T.test("the plate text: level and name; an elite's affix word; Warded struck once its shield is broken", function()
		local rich, plain = TierPlate.text(12, "Raider", nil, false)
		T.eq(rich, "Lv 12  Raider")
		T.eq(plain, "Lv 12  Raider")
		for affix, entry in V.Affixes :: any do
			local withWord, shown = TierPlate.text(3, "Raider", affix, true)
			T.eq(shown, "Lv 3  " .. entry.word .. " Raider", affix)
			T.ok(
				string.find(withWord, entry.word, 1, true) ~= nil and string.find(withWord, "<s>", 1, true) == nil,
				affix
			)
		end
		local broken = TierPlate.text(3, "Raider", "warded", false)
		T.ok(string.find(broken, "<s>Warded</s>", 1, true) ~= nil)
		T.eq((TierPlate.text(3, "Raider", "swift", false)), (TierPlate.text(3, "Raider", "swift", true)))
	end)
end
