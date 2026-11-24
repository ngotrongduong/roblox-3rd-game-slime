--!strict
-- The village's farm land between the landmarks (the owner's site plan, 2026-11-24, Config.VillagePlan): the slime
-- pasture right of the gate, the orchard and the field left of the avenue. VillageStages builds it into its layer. It
-- comes a piece a level in the first era (levels 6 to 10, the era's material steps, so each of those levels shows a
-- new thing) and stands from each later era's first level in that era's look:
--   6  the pasture's fence, three paddocks side by side, a gate in each one's front to the hamlet's lane
--   7  a water trough and a stack of hay in each paddock, and the brook across their middle
--   8  a slime shelter at the back of each paddock
--   9  the orchard: two rows of fruit trees
--   10 the field: five raised beds of carrots and cabbages, two close lines on each
-- Real sizes (1 m = 2.86 studs): the fence sections and gates are the yards' (the owner's sheet), a paddock 9.8 x 26 m,
-- the trough 2.5-2.8 m long and 0.6-0.8 m high, the hay stack 1.9 m, the shelter about 4.7 m wide, a fruit tree
-- 4.5-5.7 m, the brook 1.1 m wide, cabbages 0.4 m, carrot tops 0.35 m, the beds raised 20 cm.
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Architecture = require(script.Parent.Architecture)
local BreedingStages = require(script.Parent.BreedingStages)
local PantryStages = require(script.Parent.PantryStages)
local YardKit = require(script.Parent.YardKit)

local VillageFarm = {}

local P = Config.VillagePlan
local M = 2.86
local part, place = PantryStages.part, PantryStages.place

-- the village's own colours for its era-2 pieces (the pieces' own colours are the Breeding House's pink there): the
-- painted timber of the village's fence, white boards and blue trim, a blue slate roof
local function own(r: number, g: number, b: number, mat: Enum.Material): { any }
	return { Color3.fromRGB(r, g, b), mat }
end
local OWN = {
	Paint = { [2] = own(240, 234, 220, Enum.Material.SmoothPlastic) },
	Trim = { [2] = own(70, 100, 140, Enum.Material.SmoothPlastic) },
	Wood = { [2] = own(240, 234, 220, Enum.Material.SmoothPlastic) },
	Shingle = { [2] = own(80, 110, 150, Enum.Material.Slate) },
}
-- (a fruit tree's band and stakes are whitewash, whatever the village's trim)
local TREE_OWN = { Trim = { [2] = own(240, 234, 220, Enum.Material.SmoothPlastic) } }
local TREE_K = 1.2 -- (an orchard tree 4.5-5.7 m by era, its crown 4.1 m: 1.3 made the era-3 tree 6.2 m)
-- (the scale-checker, 2026-11-24: a trough 0.6-0.8 m high, a field shelter 5-6 m wide for several slimes)
local TROUGH_K = 1.25
local SHELTER_K = 1.3 -- (4.7-4.9 m wide; the kit's shelter grows evenly, so its ridge comes to 4.7 m)
-- a bed each: the kit's crop, its real height (studs), the step between two plants along a line, the two lines' offset
-- from the bed's middle, and the share of its height sunk in the soil. Only the kit's pieces that read as growing
-- plants: the carrot with its root in the bed and its leaves out (0.35 m), and the cabbage head; the tomato, corn and
-- pumpkin are fruit lying on the soil (the owner, 2026-11-24: "sao lại có quả cà chua nằm trên đất"), the carrot's
-- first stage a thin seedling
local CROPS = {
	{ "Carrot3", 0.7 * M, 1.7, 1.2, 0.5 },
	{ "Cabbage4", 0.4 * M, 2.3, 1.2, 0 },
	{ "Carrot3", 0.7 * M, 1.7, 1.2, 0.5 },
	{ "Cabbage4", 0.4 * M, 2.3, 1.2, 0 },
	{ "Carrot3", 0.7 * M, 1.7, 1.2, 0.5 },
}
local SOIL = Color3.fromRGB(122, 84, 54)
local FURROW = Color3.fromRGB(84, 58, 38)
local BED_TOP = 0.7 -- (a bed raised 20 cm over its furrows)
local WATER = Color3.fromRGB(96, 170, 220)
local BANK = Color3.fromRGB(150, 146, 138)

-- the zones that stand at `level`, for VillageStages to keep its props out of
function VillageFarm.zones(era: number, s: number): { { number } }
	local function has(step: number): boolean
		return era > 1 or s >= step
	end
	local z = {}
	if has(6) then
		table.insert(z, P.Pasture)
	end
	if has(9) then
		table.insert(z, P.Orchard)
	end
	if has(10) then
		table.insert(z, P.Field)
	end
	return z
end

local function cropKit(): Instance?
	local kit = ServerStorage:FindFirstChild("CropKit")
	local bundle = ServerStorage:FindFirstChild("Kit")
	return kit or (if bundle then bundle:FindFirstChild("CropKit") else nil)
end

-- The farm land into the village's layer `m` (frame: the plot's at the ground's top).
function VillageFarm.build(m: Instance, frame: CFrame, era: number, s: number)
	local function has(step: number): boolean
		return era > 1 or s >= step
	end
	if not has(6) then
		return
	end
	local b = Architecture.new(m, frame)
	local function wear(
		key: string,
		x: number,
		z: number,
		yaw: number,
		k: number?,
		colours: { [string]: { [number]: { any } } }?
	)
		BreedingStages.wear(m, frame, era, key, x, 0, z, yaw, k, colours or OWN)
	end

	-- ===== the pasture =====
	local x0, x1, z0, z1 = P.Pasture[1], P.Pasture[2], P.Pasture[3], P.Pasture[4]
	local n = P.Paddocks
	local w = (x1 - x0) / n
	local gate = YardKit.gateHalf(era) or 0
	local function run(ax: number, az: number, cx: number, cz: number, toGate: boolean)
		YardKit.fence(b, era, Vector3.new(ax, 0, az), Vector3.new(cx, 0, cz), toGate)
	end
	-- (each run's inside on its own +Z: round the pasture anticlockwise seen from above, the front from x0 to x1)
	for k = 1, n do
		local xa, xc = x0 + (k - 1) * w, x0 + (k - 0.5) * w
		run(xa, z0, xc - gate, z0, true)
		YardKit.gate(b, era, b.at(xc, 0, z0))
		run(xc + gate, z0, xa + w, z0, false)
	end
	run(x1, z0, x1, z1, false)
	run(x1, z1, x0, z1, false)
	run(x0, z1, x0, z0, false)
	for k = 1, n - 1 do
		run(x0 + k * w, z1, x0 + k * w, z0, false)
	end
	for k = 1, n do
		local xc = x0 + (k - 0.5) * w
		if has(7) then
			wear(`WaterTrough{era}`, xc + w / 2 - 4, z0 + 30, 90, TROUGH_K)
			place(m, frame, "HayBales_Stack", xc - w / 2 + 5, z0 + 32, 1.9 * M, 2.2 * M)
		end
		if has(8) then
			wear(`BroodShelter{era}`, xc, z1 - 8, 0, SHELTER_K)
		end
	end
	if has(7) then
		-- the brook: a winding run of water across the paddocks' middle with a stone bank either side
		local steps = 12
		for j = 0, steps - 1 do
			local xa, xb = x0 + 1 + (x1 - x0 - 2) * j / steps, x0 + 1 + (x1 - x0 - 2) * (j + 1) / steps
			local za, zb = z0 + 46 + math.sin(j * 0.9) * 3, z0 + 46 + math.sin((j + 1) * 0.9) * 3
			local a, c = Vector3.new(xa, 0, za), Vector3.new(xb, 0, zb)
			local len = (c - a).Magnitude + 1.2
			local cf = frame * CFrame.lookAt((a + c) / 2, c)
			local bank = part(
				m,
				"BrookBank",
				Vector3.new(1.1 * M + 1.6, 0.18, len),
				cf * CFrame.new(0, 0.09, 0),
				BANK,
				Enum.Material.Slate
			)
			bank.CanCollide = false
			local water = part(
				m,
				"Brook",
				Vector3.new(1.1 * M, 0.22, len),
				cf * CFrame.new(0, 0.11, 0),
				WATER,
				Enum.Material.Glass
			)
			water.CanCollide = false
			water.Transparency = 0.15
			water.CastShadow = false
		end
	end

	-- ===== the orchard: two rows of trees, 14 studs (5 m) apart =====
	if has(9) then
		local o = P.Orchard
		for _, x in { o[1] + 9, o[2] - 9 } do
			for z = o[3] + 8, o[4] - 6, 14 do
				wear(`FruitTree{era}`, x, z, (x * 7 + z * 13) % 360, TREE_K, TREE_OWN)
			end
		end
	end

	-- ===== the field: five raised beds along the avenue, two close lines of plants on each, dark furrows between
	-- (the owner, 2026-11-24: "nó phải là cây rau trồng", not fruit lying on the soil) =====
	local kit = cropKit()
	if has(10) and kit then
		local f = P.Field
		local long = f[4] - f[3] - 2
		local furrow = part(
			m,
			"FieldFurrows",
			Vector3.new(f[2] - f[1], 0.12, long),
			frame * CFrame.new((f[1] + f[2]) / 2, 0.06, (f[3] + f[4]) / 2),
			FURROW,
			Enum.Material.SmoothPlastic
		)
		furrow.CastShadow = false
		local pitch = (f[2] - f[1]) / #CROPS
		for i, c in CROPS do
			local x = f[1] + pitch * (i - 0.5)
			local soil = part(
				m,
				"FieldBed",
				Vector3.new(pitch - 2.4, BED_TOP, long - 1),
				frame * CFrame.new(x, BED_TOP / 2, (f[3] + f[4]) / 2),
				SOIL,
				Enum.Material.SmoothPlastic
			)
			soil.CastShadow = false
			local src = kit:FindFirstChild(c[1])
			if src and src:IsA("Model") then
				local _, size = src:GetBoundingBox()
				for _, side in { -1, 1 } do
					local k = 0
					for z = f[3] + 2.5 + (if side > 0 then c[3] / 2 else 0), f[4] - 2.5, c[3] do
						k += 1
						local plant = src:Clone()
						-- (the kit's crops carry a scale of their own; each plant a little bigger or smaller)
						plant:ScaleTo(plant:GetScale() * c[2] / size.Y * (0.85 + (k * 7 % 5) * 0.075))
						local box, grown = plant:GetBoundingBox()
						local foot = plant:GetPivot().Position.Y - (box.Position.Y - grown.Y / 2)
						plant:PivotTo(
							frame
								* CFrame.new(x + side * c[4], BED_TOP - 0.05 - grown.Y * c[5] + foot, z)
								* CFrame.Angles(0, math.rad((z * 37 + side * 50) % 360), 0)
						)
						for _, d in plant:GetDescendants() do
							if d:IsA("BasePart") then
								d.Anchored, d.CanCollide, d.CastShadow = true, false, false
							end
						end
						plant.Parent = m
					end
				end
			end
		end
	end
end

return VillageFarm
