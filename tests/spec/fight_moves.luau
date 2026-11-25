-- The fight move library (shared/FightMoves, Config.Moves): every move starts and ends at rest (whole turns are rest),
-- never gives NaN, clamps its time; every picked name exists; a pick never repeats the last one.
local Config = require("../../src/shared/Config")
local FightMoves = require("../../src/shared/FightMoves")

local M = Config.Moves

local function whole(x: number): boolean
	return math.abs(x - math.floor(x + 0.5)) < 1e-6
end

return function(T: any)
	T.test("every move starts and ends at rest, without NaN", function()
		for name, move in M.Library do
			local keys = move.keys
			T.ok(keys[1].t == 0 and keys[#keys].t == 1, name .. " keys span 0..1")
			for at = 0, 1, 1 do
				local f, s, u, p, r, y = FightMoves.sample(name, at)
				T.ok(f == 0 and s == 0 and u == 0, name .. " offset at rest at " .. at)
				T.ok(whole(p) and whole(r) and whole(y), name .. " upright at " .. at)
			end
			for step = 0, 40 do
				local values = { FightMoves.sample(name, step / 40) }
				for _, v in values do
					T.ok(v == v, name .. " NaN at " .. step)
				end
			end
			if move.hit then
				T.ok(move.hit > 0 and move.hit < 1, name .. " hit inside the move")
			end
		end
	end)

	T.test("sample clamps its time", function()
		local a = { FightMoves.sample("leapSlam", -2) }
		local b = { FightMoves.sample("leapSlam", 5) }
		for index = 1, 6 do
			T.ok(a[index] == 0 and b[index] == 0, "rest outside 0..1")
		end
		local _, _, up = FightMoves.sample("leapSlam", 0.42)
		T.ok(up > 1, "the leap is in the air at its top")
	end)

	T.test("every picked move exists and a pick never repeats the last", function()
		for kind, lists in M.Picks do
			for which, list in lists do
				for _, name in list do
					T.ok(M.Library[name] ~= nil, kind .. "." .. which .. " names " .. name)
				end
				if #list > 1 then
					local last = nil
					for count = 0, 20 do
						local name = FightMoves.pick(list, 7, count, last)
						T.ok(name ~= last, kind .. "." .. which .. " repeats " .. name)
						last = name
					end
				end
			end
		end
	end)

	T.test("an attack's hit lands after its lead", function()
		local seconds = FightMoves.seconds("leapSlam", 0.4, 0.5, 1)
		T.ok(math.abs(seconds * M.Library.leapSlam.hit - 0.4) < 1e-6, "hit at the lead")
		local kick, dust = FightMoves.crossed("leapSlam", 0.5, 0.6)
		T.ok(kick < 0 and dust, "the landing squashes and throws dust")
	end)
end
