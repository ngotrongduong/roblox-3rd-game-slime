--!strict
-- The fishing pond's stage for AreaUpgrade, in the same shape as the other areas' (build(area, frame, level)): the
-- pier and the banks' life (PondStages) with the Dock landmark on them (Boathouse: the boathouse, the lighthouse, the
-- fence, the boat). The two meet here and not in PondStages because Architecture, which Boathouse builds on, reads
-- PondStages' stud look.
-- Then the yard and the boathouse's inside wear their era's Blender pieces (tools/blender/dock_interior.py) at their
-- real size (the owner's rule, 2026-11-24: 1 m = 2.86 studs), one more each level of an era:
--   1 an oar rack, a workbench and a crate stack in the house, a bollard at the pier's foot
--   2 a net drying rack on the near bank   3 two shade trees   4 a stack of lobster traps by the pier's foot
--   5 the bait shed and its fish counter at the way in   6 a boat up on trestles for repair
--   7 a bench and a quay lamp   8 a second bollard   9 flower beds either side of the way in
local Boathouse = require(script.Parent.Boathouse)
local BreedingStages = require(script.Parent.BreedingStages)
local PantryStages = require(script.Parent.PantryStages)
local PondStages = require(script.Parent.PondStages)

local DockStages = {}

local DOCK_X = -3 -- the pier's line in the pond's frame (AreaUpgrade's DOCK_X)
local M = 5 / 1.75 -- studs a metre

-- The near bank's pieces, in the area's frame (x, z, turn)
local BOLLARDS = { { -7.6, -20.6, 0 }, { 1.6, -20.6, 0 } }
local NET_AT = { -19, -26, 0 }
local TREES = { { -42, -14, 30 }, { 44, -12, 200 } }
local TRAPS_AT = { -11.5, -23, 20 }
local SHED_AT = { 30, -31, 35 }
-- (a shed beside a house grown 2.5-3.4 times: above real size, 6-7 m at the last two eras beside a 34-40 m landmark,
-- the scale-checker)
local SHED_K = { 1.2, 1.3, 1.3, 1.6, 1.6 }
local RACK_K = 1.15 -- (the oar racks 2.8 m, a wall rack in a tall hall)
local COUNTER_AT = { 19, -22, 0 } -- (clear of the fish bin, 9.4 -26.7)
local BOAT_AT = { -30, -31, 90 }
local REST_AT = { 45, -24 } -- the bench, the lamp beside it
local BEDS_X, BEDS_Z = { -11, 5 }, -33 -- either side of the way in
local BENCHES = { "LogBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench" }
local BEDS = { "PropPlanterWood", "PropPlanterRiveted", "PropPlanterStone", "PropPlanterCrown", "PropPlanterRoyal" }
local ROOM = 6 -- studs round a near-bank piece kept clear of the map's trees and bushes

function DockStages.build(area: Instance, frame: CFrame, level: number): Model
	local stage = PondStages.build(level, frame * CFrame.new(DOCK_X, 0, 0))
	local era = Boathouse.features(level)
	local lv = (level - 1) % 10 + 1
	local spots: { { number } } = { BOLLARDS[1] }
	local function from(step: number, list: { { number } })
		if lv >= step then
			for _, s in list do
				table.insert(spots, s)
			end
		end
	end
	from(2, { NET_AT })
	from(3, TREES)
	from(4, { TRAPS_AT })
	from(5, { SHED_AT, COUNTER_AT })
	from(6, { BOAT_AT })
	from(7, { REST_AT })
	from(8, { BOLLARDS[2] })
	from(9, { { BEDS_X[1], BEDS_Z }, { BEDS_X[2], BEDS_Z } })
	-- where the landmark or a piece stands, any tree or bush goes
	local x0, x1, z0, z1 = Boathouse.footprint(level)
	for _, d in (area.Parent or area):GetDescendants() do
		if d:IsA("Model") and d.Parent and d.Parent.Name == "Nature" then
			local p = frame:PointToObjectSpace(d:GetPivot().Position)
			local gone = p.X > x0 and p.X < x1 and p.Z > z0 and p.Z < z1
			for _, s in spots do
				gone = gone or Vector2.new(p.X - s[1], p.Z - s[2]).Magnitude < ROOM
			end
			if gone then
				d.Parent = nil
			end
		end
	end
	Boathouse.build(stage, frame, level)
	-- the map's old kit lamp at the pier's foot goes once the pier has its own lamps there (it stood in one of them)
	if stage:FindFirstChild("LampPost", true) then
		local old = area:FindFirstChild("VillageLamp")
		if old then
			old.Parent = nil
		end
	end

	local function wear(key: string, s: { number }, y: number?, k: number?): Model?
		return BreedingStages.wear(stage, frame, era, `{key}{era}`, s[1], y or 0, s[2], s[3] or 0, k)
	end
	-- INSIDE THE BOATHOUSE: the oar rack standing free on the left (the side wall has windows in every era), the
	-- workbench along the right wall, crates near its front (the boat on its slip keeps the middle)
	local ix0, ix1, front, back, floor = Boathouse.inside(level)
	local deep = back - front
	-- (two racks side by side, 2.8 m, a 3.6 m run: one 2.4 m rack read thin in the grown hall, the scale-checker)
	for _, t in { 0.45, 0.7 } do
		wear("OarRack", { ix0 + 2.2 * M, front + deep * t, -90 }, floor, RACK_K)
	end
	-- (the bench between the wall's posts in every era; crates before and behind it)
	wear("Workbench", { ix1 - 0.8 * M, front + deep * 0.5, 90 }, floor)
	wear("CrateStack", { ix1 - 2.2 * M, front + 3.2 * M, 0 }, floor) -- (behind the slime-tech era's front pylons)
	wear("CrateStack", { ix1 - 2.2 * M, front + deep * 0.68, 90 }, floor)
	-- THE NEAR BANK
	wear("Bollard", BOLLARDS[1])
	if lv >= 2 then
		wear("NetDryRack", NET_AT)
	end
	if lv >= 3 then
		for _, t in TREES do
			wear("FruitTree", t)
		end
	end
	if lv >= 4 then
		wear("TrapStack", TRAPS_AT)
	end
	if lv >= 5 then
		wear("BaitShed", SHED_AT, 0, SHED_K[era])
		wear("FishCounter", COUNTER_AT)
	end
	if lv >= 6 then
		wear("BoatRepair", BOAT_AT)
	end
	if lv >= 7 then
		PantryStages.place(stage, frame, BENCHES[era], REST_AT[1], REST_AT[2], 2.7, 6.8, 0.1)
		wear("DockLamp", { REST_AT[1] + 4.5, REST_AT[2], 0 })
	end
	if lv >= 8 then
		wear("Bollard", BOLLARDS[2])
	end
	if lv >= 9 then
		for _, x in BEDS_X do
			PantryStages.place(stage, frame, BEDS[era], x, BEDS_Z, 1.6, 4, 0)
		end
	end
	return stage
end

return DockStages
