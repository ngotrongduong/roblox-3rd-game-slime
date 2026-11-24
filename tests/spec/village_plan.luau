local Config = require("../../src/shared/Config")

return function(T)
	local ok, VillagePlan = pcall(require, "../../src/shared/VillagePlan")
	T.test("VillagePlan loads", function()
		T.ok(ok, tostring(VillagePlan))
	end)
	if not ok then
		return
	end
	local P = Config.VillagePlan
	local half = Config.Map.PlotSize / 2
	local zones = { pasture = P.Pasture, orchard = P.Orchard, field = P.Field }
	local segments = VillagePlan.segments()

	T.test("a lane to every landmark, the avenue and the hamlet's lane", function()
		T.eq(#segments, 9)
	end)

	T.test("no zone is crossed by a road, and each lies inside the fence", function()
		for name, z in zones do
			T.ok(
				z[1] > -half + 6 and z[2] < half - 6 and z[3] > -half + 4 and z[4] < half - 6,
				name .. " inside the fence"
			)
			for x = z[1], z[2], 2 do
				for y = z[3], z[4], 2 do
					T.ok(
						not VillagePlan.onRoad(x, y, 1, segments),
						string.format("%s clear of roads at %d, %d", name, x, y)
					)
				end
			end
		end
	end)

	T.test("the zones do not overlap each other or the campfire", function()
		local c = VillagePlan.Camp
		for a, za in zones do
			T.ok(not VillagePlan.inZone(za, c.x, c.z, -c.r - 4), a .. " clear of the campfire")
			for b, zb in zones do
				if a < b then
					local apart = za[2] <= zb[1] or zb[2] <= za[1] or za[4] <= zb[3] or zb[4] <= za[3]
					T.ok(apart, a .. " and " .. b .. " apart")
				end
			end
		end
	end)
end
