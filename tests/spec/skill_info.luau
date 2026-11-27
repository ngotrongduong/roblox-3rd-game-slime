--!strict
-- What a gear piece tells the player about its fight skills (shared/SkillInfo): every piece has its lines, every
-- number filled in, a weapon lists its own skills (and a Legendary its trait), a Head and a Charm their passive.
local Config = require("../../src/shared/Config")
local SkillInfo = require("../../src/shared/SkillInfo")

return function(T: any)
	T.test("every piece has fight lines with every number filled in", function()
		for id, piece in Config.Smithy.Gear :: any do
			local info = SkillInfo.of(id)
			T.ok(info ~= nil, id)
			if info then
				T.ok(#info.entries >= 1, id .. " has something to show")
				for _, entry in info.entries do
					T.ok(#entry.line > 10, id .. " " .. entry.name .. " has a line")
					T.ok(string.find(entry.line, "{", 1, true) == nil, id .. ": " .. entry.line)
				end
				if piece.slot ~= "hand" then
					T.eq(info.entries[1].tag, "Passive")
				end
			end
		end
	end)

	T.test("a weapon shows its own skills, and a Legendary also its trait", function()
		local iron = SkillInfo.of("sword-iron") :: SkillInfo.Info
		T.eq(#iron.entries, 2)
		T.eq(iron.entries[1].name, "Dash Strike")
		T.eq(iron.entries[2].name, "Iron Breaker")
		T.eq(iron.entries[2].rarity, "Uncommon")
		-- Iron Breaker at Uncommon: SkillPower 1.2 x power 1.1
		T.eq(iron.entries[2].power, "Power 132%")
		local legend = SkillInfo.of("sword-legend") :: SkillInfo.Info
		T.eq(#legend.entries, 5)
		T.eq(legend.entries[4].timing, "Ultimate: every 24s")
		T.eq(legend.entries[5].tag, "Passive")
	end)

	T.test("a number below one reads as a percent", function()
		T.eq(SkillInfo.fill("{a}% for {b}s at {c}x", { a = 0.35, b = 4, c = 1.35 }), "35% for 4s at 1.35x")
	end)
end
