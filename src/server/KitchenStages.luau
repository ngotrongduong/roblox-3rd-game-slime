--!strict
-- The kitchen's 50 levels (the owner, 2026-10-28: "the same as the pantry, the garden and the pen").
-- Five eras of ten levels. The inside was designed anew for every era (the owner, 2026-11-24: "thiết kế lại nội thất
-- nhà bếp cho từng thời kỳ ... chú ý tới số lượng working station"), and it grows a part at a time: "mỗi cấp nhỏ hoặc
-- vài cấp nhỏ sẽ nâng cấp một phần nội thất. và sẽ có một lần nâng cấp lớn ở những cấp chính chuyển era". In each era:
--   level 1 of the era   the big change: the cookhouse takes its next architecture (module `Kitchen`), and its cooking
--                        line is laid out again with one station for every cook it has then (Config.Work.SlotLevels:
--                        1 cook, then 2, 3 and 4 from the 11th, 21st and 31st levels): the old stove and new hobs
--                        side by side across the hall, each with its cook's place in front; from era 4 the stove goes
--                        and a row of four hobs under the copper hoods takes the line. The bread oven comes with
--                        era 3. The counter, the firewood and the oven take the era's places.
--   levels 2-5           one prop a level takes its next, better version: 2 ingredients, 3 grill (in the yard),
--                        4 water, 5 dishes
--   level 6, 8           the first half of the era's shelves, then the second
--   level 7              the prep table
--   level 9              the second prep table (eras 4 and 5, the big halls)
--   levels 6-10          the cookhouse also gains one feature a level (module `Kitchen`)
-- Until its level a piece shows the era before's version at its new place (none in era 1).
-- Positions are in the kitchen's own frame (x across, +x the left as one walks in; z from the front in), measured on
-- each era's Blender hall at prop height: the hall's inside runs between its side walls from the front opening (z -5)
-- to its back wall.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local PantryStages = require(script.Parent.PantryStages)
local PondStages = require(script.Parent.PondStages)
local Kitchen = require(script.Parent.Kitchen)
local YardKit = require(script.Parent.YardKit)

local KitchenStages = {}

KitchenStages.MaxLevel = 50

local TIERS = PantryStages.Tiers
local part, place = PantryStages.part, PantryStages.place

local FLOOR = 0.4 -- the pad's floor stands this far above the lawn; props stand on its top

-- the cooking line's depth of a station and the cook's step in front of it
local STOVE_HALF, HOB_HALF, COOK_GAP = 2.45, 1.3, 1.6

-- an era's inside: { x, z, turn } (turn in degrees: 0 faces the front, 90 faces -x, -90 faces +x)
type At = { number }
type Era = {
	counter: At,
	firewood: At,
	slots: { At }, -- ingredients, grill, water, dishes
	tables: { At },
	extra: At?,
	shelves: { At },
	oven: At?,
	peel: At?,
	sack: At,
}
local GRILL = { 7.5, -9.5, 90 } -- the yard, across the path from the terrace, on its heatproof slab
local ERA: { Era } = {
	{ -- the farm kitchen: one cook at the stove, the cauldron beside it, a trestle table behind
		counter = { -11.85, 12, -90 },
		firewood = { 6.5, 6.5, 0 },
		slots = { { -12, 8, -90 }, GRILL, { 12, 11, 90 }, { 10.8, 15, 90 } },
		tables = { { 0, 13.5, 0 } },
		shelves = { { 5.5, 20.3, 0 }, { -5.5, 20.3, 0 } },
		sack = { -11, 16, 0 },
	},
	{ -- the cottage kitchen: stove and a brick hob, a painted dresser on the back wall
		-- (a sloped stone kerb runs inside the walls, at the floor 12.4 from the middle: the pieces stand before it)
		counter = { -10.4, 12, -90 },
		firewood = { 9.5, 6.5, 0 },
		slots = { { -9.5, 22, -90 }, GRILL, { 10.6, 12, 90 }, { 11, 16.5, 90 } },
		tables = { { 0, 14, 0 } },
		shelves = { { 0, 25.4, 0 }, { -11, 18, -90 } },
		sack = { -8, 25, 0 },
	},
	{ -- the bakehouse: the stove between two iron hobs, the bread oven at the back left
		counter = { -12.3, 16, -90 },
		firewood = { 11, 6.5, 0 },
		slots = { { -12.3, 11, -90 }, GRILL, { 12.3, 12.5, 90 }, { -12.2, 21.5, -90 } },
		tables = { { 0, 15, 0 } },
		shelves = { { 5.6, 29.1, 0 }, { -5.6, 29.1, 0 } }, -- (between the back door and the arched windows)
		oven = { 10.5, 21, 90 },
		peel = { 13.2, 17.5 },
		sack = { 5.5, 21.5, 0 },
	},
	{ -- the great kitchen: four steel hobs under the hoods, a double island, the oven by the chimney
		counter = { -16.6, 18, -90 },
		firewood = { 15.5, 35, 0 },
		slots = { { -16.4, 12.5, -90 }, GRILL, { 16.4, 13, 90 }, { 16.4, 18, 90 } },
		tables = { { -2.6, 18, 0 }, { 2.6, 18, 0 } },
		extra = { 0, 30, 0 },
		-- (two on the back wall between its windows, one on the right wall between its windows)
		shelves = { { -6, 41, 0 }, { 6, 41, 0 }, { -17.4, 29.5, -90 } },
		oven = { 15.5, 30, 90 },
		peel = { 17.5, 26.5 },
		sack = { -15, 36, 0 },
	},
	{ -- the royal kitchen: four marble-and-gold hobs, the goo fridge and tap, a marble island
		-- (the stone plinth slopes in from the walls, at the floor 8.4 from the middle and 33 deep: all stands before it)
		counter = { -6.6, 17, -90 },
		firewood = { 6.3, 28.5, 0 },
		slots = { { -6.4, 12, -90 }, GRILL, { 7, 12, 90 }, { 6.5, 16.5, 90 } },
		tables = { { 0, 16, 0 } },
		extra = { -5, 24.5, 90 },
		shelves = { { -5, 31.5, 0 }, { 5, 31.5, 0 } },
		oven = { 6, 23, 90 },
		peel = { 7.4, 26 },
		sack = { -7.5, 29, 0 },
	},
}

local PROPS = {
	{ "VeggieCrates", "PickleBarrels", "SpiceCabinet", "IceBox", "GooFridge" },
	{ "CampGrill", "StoneGrill", "BrickBBQ", "SteelGrill", "PlasmaGrill" },
	{ "Barrel_Oak", "HandPump", "StoneSink", "SteelSink", "GooTap" },
	{ "DishRack", "PlateShelf", "ServingCart", "BuffetWarmer", "FoodDispenser" },
}
-- real heights (studs, the player is 5)
local HEIGHT = {
	{ 2.2, 3.2, 5.2, 5.6, 6 },
	{ 3, 3.6, 4.4, 4.2, 4.2 }, -- (a cooking face at a grown-up's waist)
	{ 3, 4.4, 3.2, 3.4, 4.2 },
	{ 3, 4.8, 3.4, 3.4, 5 },
}
local FOOT = { 2.8, 4.2, 2.6, 2.6 }
-- kit models whose front came out of generate_mesh sideways: the turn (degrees) that brings it to -Z
local FRONT_TURN: { [string]: number } = { HandPump = 90, GooTap = -90 }

-- The Blender furniture (tools/blender/kitchen_interior.py), each part painted in its era's materials.
type Paint = { [string]: { any } }
local WOOD: { any } = { Color3.fromRGB(196, 150, 100), Enum.Material.Wood }
local DARK: { any } = { Color3.fromRGB(120, 80, 52), Enum.Material.Wood }
local BUTCHER: { any } = { Color3.fromRGB(212, 170, 116), Enum.Material.Wood }
local TEAL: { any } = { Color3.fromRGB(90, 160, 160), Enum.Material.SmoothPlastic }
local WHITE: { any } = { Color3.fromRGB(250, 248, 240), Enum.Material.SmoothPlastic }
local BRICK: { any } = { Color3.fromRGB(176, 88, 66), Enum.Material.Brick }
local STONE: { any } = { Color3.fromRGB(150, 146, 140), Enum.Material.Slate }
local IRON: { any } = { Color3.fromRGB(60, 60, 66), Enum.Material.Metal }
local BRASS: { any } = { Color3.fromRGB(200, 160, 80), Enum.Material.Metal }
local STEEL: { any } = { Color3.fromRGB(200, 206, 212), Enum.Material.Metal }
local COPPER: { any } = { Color3.fromRGB(196, 112, 64), Enum.Material.Metal }
local BLACK: { any } = { Color3.fromRGB(40, 40, 46), Enum.Material.Metal }
local MARBLE: { any } = { Color3.fromRGB(246, 243, 236), Enum.Material.Marble }
local GOLD: { any } = { Color3.fromRGB(232, 190, 80), Enum.Material.Foil }
local ROYAL: { any } = { Color3.fromRGB(46, 70, 130), Enum.Material.SmoothPlastic }
local SOUP: { any } = { Color3.fromRGB(240, 170, 80), Enum.Material.SmoothPlastic }
local CARROT: { any } = { Color3.fromRGB(240, 140, 50), Enum.Material.SmoothPlastic }
local LEAF: { any } = { Color3.fromRGB(120, 190, 80), Enum.Material.SmoothPlastic }
local BREAD: { any } = { Color3.fromRGB(206, 146, 80), Enum.Material.SmoothPlastic }
local CLAY: { any } = { Color3.fromRGB(190, 110, 70), Enum.Material.SmoothPlastic }
local EMBER: { any } = { Color3.fromRGB(255, 140, 60), Enum.Material.Neon }
local HOB: { [number]: Paint } = {
	[2] = { Body = BRICK, Top = STONE, Iron = IRON, Glow = EMBER, Pot = COPPER, Food = SOUP },
	[3] = { Body = STONE, Top = IRON, Trim = BRASS, Iron = IRON, Glow = EMBER, Pot = COPPER, Food = SOUP },
	[4] = {
		Body = STEEL,
		Top = BLACK,
		Trim = COPPER,
		Iron = IRON,
		Glow = { Color3.fromRGB(120, 255, 200), Enum.Material.Neon },
		Pot = COPPER,
		Food = SOUP,
	},
	[5] = {
		Body = MARBLE,
		Top = BLACK,
		Trim = GOLD,
		Iron = GOLD,
		Glow = { Color3.fromRGB(140, 200, 255), Enum.Material.Neon },
		Pot = ROYAL, -- (the royal enamel doors)
		Food = SOUP,
	},
}
local BOARD: { any } = { Color3.fromRGB(222, 184, 134), Enum.Material.Wood }
local TABLE: { Paint } = {
	{ Top = WOOD, Body = DARK, Board = BOARD, Iron = IRON, Food = CARROT, Leaf = LEAF },
	{ Top = WOOD, Body = TEAL, Trim = WHITE, Board = BOARD, Iron = IRON, Food = CARROT, Leaf = LEAF },
	{ Top = BUTCHER, Body = DARK, Board = BOARD, Iron = IRON, Food = CARROT, Leaf = LEAF },
	{ Top = STEEL, Body = STEEL, Trim = COPPER, Board = BOARD, Iron = IRON, Food = CARROT, Leaf = LEAF },
	{
		Top = MARBLE,
		Body = { Color3.fromRGB(230, 226, 218), Enum.Material.Marble },
		Trim = GOLD,
		Board = BOARD,
		Iron = GOLD,
		Food = CARROT,
		Leaf = LEAF,
	},
}
local SHELF: { Paint } = {
	{ Body = WOOD, Top = DARK, Trim = IRON, Food = BREAD, Jars = CLAY },
	{
		Body = TEAL,
		Top = WOOD,
		Trim = WHITE,
		Jars = { Color3.fromRGB(230, 200, 120), Enum.Material.SmoothPlastic },
		Plates = WHITE,
	},
	{
		Body = DARK,
		Top = DARK,
		Trim = IRON,
		Food = { Color3.fromRGB(230, 120, 60), Enum.Material.SmoothPlastic },
		Jars = CLAY,
	},
	{
		Body = STEEL,
		Trim = COPPER,
		Glow = { Color3.fromRGB(120, 255, 150), Enum.Material.Neon },
		Jars = { Color3.fromRGB(200, 230, 245), Enum.Material.Glass },
	},
	{
		Body = MARBLE,
		Top = MARBLE,
		Trim = GOLD,
		Jars = { Color3.fromRGB(70, 110, 200), Enum.Material.SmoothPlastic },
		Plates = WHITE,
	},
}
-- an invisible block inside each piece, so nothing walks through it (the worn meshes do not collide)
local STOP = { Hob = Vector3.new(3.4, 3, 2.6), Table = Vector3.new(5, 3, 2.4), Shelf = Vector3.new(4, 5.6, 1.1) }

-- What a level holds: the era, how many cooks, each prop slot's era (0: none), each build's tier (floor, border,
-- rails and walls, lamps and roof, arch).
function KitchenStages.state(level: number): (number, number, { number }, { number })
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	local spots = Config.Work.BaseSlots
	for _, from in Config.Work.SlotLevels do
		spots += if level >= from then 1 else 0
	end
	local props, tiers = {}, {}
	for j = 1, 4 do
		props[j] = if s >= j + 1 then era else era - 1
	end
	for k = 1, 5 do
		tiers[k] = if s >= k + 5 then era + 1 else era
	end
	return era, spots, props, tiers
end

function KitchenStages.tierName(level: number): string
	local _, _, _, tiers = KitchenStages.state(level)
	return TIERS[tiers[1]].name
end

-- A part of the area itself takes a tier's colour; at tier 1 it keeps the look it was built with.
local function skin(p: BasePart, tier: number, colour: Color3, material: Enum.Material)
	if p:GetAttribute("BuiltColor") == nil then
		p:SetAttribute("BuiltColor", p.Color)
	end
	p.Color = if tier <= 1 then p:GetAttribute("BuiltColor") :: Color3 else colour
	PondStages.studLook(p, material)
end

local function glow(m: Model, name: string, size: Vector3, cf: CFrame, colour: Color3, range: number)
	local p = part(m, name, size, cf, colour, Enum.Material.Neon)
	p.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = colour
	light.Range = range
	light.Brightness = 0.7
	light.Parent = p
end

-- Where a piece of the area itself (the stove, the counter, the firewood, the first cook's mat) stood as built, in
-- the frame, kept on it the first time: every level stands it again from there, so going down a level works too.
local function builtAt(d: PVInstance, frame: CFrame): CFrame
	local b = d:GetAttribute("BuiltAt")
	if typeof(b) ~= "CFrame" then
		b = frame:ToObjectSpace(d:GetPivot())
		d:SetAttribute("BuiltAt", b)
	end
	return b :: CFrame
end

-- Stand area pieces so that the point (cx, cz) where they were built goes to (x, z), turned `yaw` about it.
local function standAt(list: { PVInstance }, frame: CFrame, cx: number, cz: number, x: number, z: number, yaw: number)
	for _, d in list do
		d:PivotTo(
			frame
				* CFrame.new(x, 0, z)
				* CFrame.Angles(0, math.rad(yaw), 0)
				* CFrame.new(-cx, 0, -cz)
				* builtAt(d, frame)
		)
	end
end

-- The middle of a built piece in the frame (x, z), measured once.
local function builtMiddle(d: Instance, frame: CFrame): (number, number)
	local mx, mz = d:GetAttribute("BuiltX"), d:GetAttribute("BuiltZ")
	if type(mx) ~= "number" or type(mz) ~= "number" then
		local box = if d:IsA("Model") then d:GetBoundingBox() elseif d:IsA("BasePart") then d.CFrame else CFrame.identity
		local p = frame:PointToObjectSpace(box.Position)
		mx, mz = p.X, p.Z
		d:SetAttribute("BuiltX", mx)
		d:SetAttribute("BuiltZ", mz)
	end
	return mx :: number, mz :: number
end

-- Hide (or show again) the old stove and everything that burns in it.
local function shown(list: { PVInstance }, on: boolean)
	for _, top in list do
		local all = top:GetDescendants()
		table.insert(all, top)
		for _, d in all do
			if d:IsA("BasePart") then
				if d:GetAttribute("BuiltT") == nil then
					d:SetAttribute("BuiltT", d.Transparency)
					d:SetAttribute("BuiltC", d.CanCollide)
				end
				d.Transparency = if on then d:GetAttribute("BuiltT") :: number else 1
				d.CanCollide = if on then d:GetAttribute("BuiltC") :: boolean else false
			elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Fire") or d:IsA("Smoke") then
				if d:GetAttribute("BuiltOn") == nil then
					d:SetAttribute("BuiltOn", (d :: any).Enabled)
				end
				(d :: any).Enabled = on and d:GetAttribute("BuiltOn") == true
			end
		end
	end
end

-- The kitchen's layer for a level. `area` is the kitchen model: its floor and border take their tiers, its stove,
-- counter, firewood and first cook's mat take the era's places.
function KitchenStages.build(area: Instance, frame: CFrame, level: number): Model
	local era, spots, props, tiers = KitchenStages.state(level)
	local s = level - (era - 1) * 10
	local E = ERA[era]
	local lineX, lineZ = Kitchen.line(era)
	local tw, tl = TIERS[tiers[3]], TIERS[tiers[4]]
	local m = Instance.new("Model")
	m.Name = "AreaStage"
	m:SetAttribute("Level", level)
	local at = function(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end

	-- the first station: the old stove while the line has one (eras 1-3), else the first hob
	local stoveFirst = era <= 3
	local function cookZ(i: number): number
		return lineZ - (if i == 1 and stoveFirst then STOVE_HALF else HOB_HALF) - COOK_GAP
	end
	local stove: { PVInstance } = {}
	for _, d in area:GetChildren() do
		if d.Name == "Floor" and d:IsA("BasePart") then
			skin(d, tiers[1], TIERS[tiers[1]].yard, TIERS[tiers[1]].yardMat)
		elseif d.Name == "FloorEdge" and d:IsA("BasePart") then
			skin(d, tiers[2], TIERS[tiers[2]].edge, TIERS[tiers[2]].yardMat)
		elseif d.Name == "CookingSpot1" and d:IsA("BasePart") then
			-- a stone standing pad, not straw by the fire (ChatGPT's 1st kitchen review), before the first station
			skin(d, 2, tw.base, tw.baseMat)
			local cx, cz = builtMiddle(d, frame)
			standAt({ d }, frame, cx, cz, lineX[1], cookZ(1), 0)
		elseif (d.Name == "FirewoodPile" or d.Name == "KitchenCounter") and d:IsA("Model") then
			local p = if d.Name == "FirewoodPile" then E.firewood else E.counter
			local cx, cz = builtMiddle(d, frame)
			standAt({ d }, frame, cx, cz, p[1], p[2], p[3])
			-- (its foot on the floor: the map has it on the lawn under the pad)
			local box, size = d:GetBoundingBox()
			local foot = frame:PointToObjectSpace(box.Position).Y - size.Y / 2
			d:PivotTo(d:GetPivot() + frame.UpVector * (FLOOR - foot))
		elseif d.Name == "Stove" or d.Name == "FireCore" or d.Name == "CampFlame" or d.Name == "ChimneyCap" then
			if d:IsA("PVInstance") then
				table.insert(stove, d)
			end
		end
	end
	local stoveModel = area:FindFirstChild("Stove")
	if stoveModel then
		local cx, cz = builtMiddle(stoveModel, frame)
		standAt(stove, frame, cx, cz, lineX[1], lineZ, 0)
		shown(stove, stoveFirst)
	end

	-- the cookhouse: its hall, great chimney and terrace (the cauldron, the hoods, the pot rack, the herbs and the roof
	-- lanterns are its own). The yard's paving runs on round all of it (no fence, no gate: the owner, 2026-11-23).
	Kitchen.build(m, frame, level)

	-- 4 lamps at the yard's front corners
	for _, sx in { -1, 1 } do
		part(m, "LampPost", Vector3.new(0.5, 5, 0.5), at(sx * 13.5, 2.5, -10.9), tl.frame, tl.frameMat)
		glow(m, "Lamp", Vector3.new(0.9, 0.9, 0.9), at(sx * 13.5, 5.4, -10.9), tl.glass, 10)
	end

	local tt = TIERS[tiers[3]]
	local function bit(name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?): BasePart
		local p = part(m, name, size, cf, col, mat or Enum.Material.SmoothPlastic)
		p.CanCollide = false
		p.CastShadow = false
		return p
	end
	-- the loose parts made since `n0` children are one prop (a `Prop` attribute: tools/map/prop_overlaps.luau
	-- measures them as one)
	local function tagFrom(n0: number, name: string)
		local kids = m:GetChildren()
		for i = n0 + 1, #kids do
			kids[i]:SetAttribute("Prop", name)
		end
	end

	-- a Blender piece of furniture at (x, z) turned `yaw`, with its block
	local function furniture(kind: string, e: number, p: At, label: string)
		local paint = (if kind == "Hob" then HOB[e] elseif kind == "Table" then TABLE[e] else SHELF[e]) :: Paint
		local list = {}
		for name, c in paint do
			table.insert(list, { name, c[1], c[2] })
		end
		table.sort(list, function(a, b)
			return a[1] < b[1]
		end)
		local cf = at(p[1], FLOOR, p[2]) * CFrame.Angles(0, math.rad(p[3] or 0), 0)
		local piece = YardKit.prop(m, `Kitchen{kind}{e}`, list, cf, 1)
		if piece then
			-- (from a step up, clear of the floor's kerbs)
			local size = STOP[kind] - Vector3.new(0, 0.5, 0)
			local block = Instance.new("Part")
			block.Name = "FurnitureStop"
			block.Size = size
			block.CFrame = cf * CFrame.new(0, 0.5 + size.Y / 2, 0)
			block.Anchored, block.CanCollide, block.Transparency = true, true, 1
			block.CastShadow = false
			block.Parent = piece
			piece.Name = label
		end
	end

	-- the cooking line: a station for every cook, a mat in front of each (the first is the area's own) with its
	-- marker WorkSpotN, and WorkFaceN where the cook looks (module `Spots` turns the cook to it)
	local faces = part(m, "WorkFaces", Vector3.one * 0.2, at(0, FLOOR, 0), tw.base)
	faces.Transparency, faces.CanCollide, faces.CanQuery, faces.CanTouch = 1, false, false, false
	for i = 1, math.min(spots, #lineX) do
		local x = lineX[i]
		if i > 1 or not stoveFirst then
			furniture("Hob", era, { x, lineZ, 0 }, `Hob{i}`)
		end
		local face = Instance.new("Attachment")
		face.Name = "WorkFace" .. i
		face.Parent = faces
		face.WorldCFrame = at(x, FLOOR + 2.5, lineZ)
		if i > 1 then
			local mat = part(
				m,
				"CookingSpot" .. i,
				Vector3.new(0.1, 3.6, 3.6),
				at(x, 0.45, cookZ(i)) * CFrame.Angles(0, 0, math.rad(90)),
				tw.base,
				tw.baseMat
			) :: Part
			mat.Shape = Enum.PartType.Cylinder
			-- (an invisible marker, as the area's own: the owner had the mats taken out, 2026-10-27)
			mat.CanCollide, mat.Transparency, mat.CastShadow = false, 1, false
			local mark = Instance.new("Attachment")
			mark.Name = "WorkSpot" .. i
			mark.Parent = mat
		end
	end

	-- the bread oven from era 3, its peel against the wall beside it
	local function turned(prop: Model?, yaw: number)
		if prop and yaw ~= 0 then
			-- turned on the spot, about its own middle
			local box = prop:GetBoundingBox()
			local centre = CFrame.new(box.Position)
			prop:PivotTo(centre * CFrame.Angles(0, math.rad(yaw), 0) * centre:ToObjectSpace(prop:GetPivot()))
		end
	end
	if E.oven then
		turned(place(m, frame, "BrickOven", E.oven[1], E.oven[2], 6, 4.6, FLOOR), E.oven[3])
	end
	if E.peel then
		local n0 = #m:GetChildren()
		local px, pz = E.peel[1], E.peel[2]
		part(
			m,
			"PeelHandle",
			Vector3.new(0.15, 3.2, 0.15),
			at(px, FLOOR + 2.2, pz) * CFrame.Angles(0, 0, 0.18),
			Color3.fromRGB(176, 128, 84),
			Enum.Material.Wood
		)
		part(
			m,
			"PeelPaddle",
			Vector3.new(0.12, 1.1, 1),
			at(px + 0.2, FLOOR + 0.6, pz) * CFrame.Angles(0, 0, 0.18),
			Color3.fromRGB(176, 128, 84),
			Enum.Material.Wood
		)
		tagFrom(n0, "Peel")
	end

	-- the prep tables (level 7, the second at level 9 in the big halls) and the shelves (half at level 6, the rest at
	-- level 8); before then the era before's piece at the new place
	local function stageEra(from: number): number
		return if s >= from then era else era - 1
	end
	for k, p in E.tables do
		if stageEra(7) >= 1 then
			furniture("Table", stageEra(7), p, `PrepTable{k}`)
		end
	end
	if E.extra then
		local e = if s >= 9 then era elseif ERA[era - 1].extra then era - 1 else 0
		if e >= 1 then
			furniture("Table", e, E.extra, "PrepTableExtra")
		end
	end
	local half = math.ceil(#E.shelves / 2)
	for k, p in E.shelves do
		local e = stageEra(if k <= half then 6 else 8)
		if e >= 1 then
			furniture("Shelf", e, p, `Shelf{k}`)
		end
	end
	-- a flour sack by the stores
	local nSack = #m:GetChildren()
	bit("FlourSack", Vector3.new(0.9, 1.2, 0.8), at(E.sack[1], FLOOR + 0.6, E.sack[2]), Color3.fromRGB(240, 232, 210))
	bit("SackTie", Vector3.new(0.5, 0.2, 0.45), at(E.sack[1], FLOOR + 1.25, E.sack[2]), Color3.fromRGB(196, 150, 90))
	tagFrom(nSack, "FlourSack")

	-- the dining table, outside on the cookhouse's terrace at the right (the owner, 2026-10-28: bigger, and
	-- outside): on its own deck until the terrace is raised on stone; the grill on its heatproof slab in the yard
	local tx, tz, DY = Kitchen.terrace(level)
	if DY < 0.5 then
		part(
			m,
			"DiningDeck",
			Vector3.new(8.4, 0.12, 6.6),
			at(tx, 0.06, tz),
			Color3.fromRGB(214, 176, 124),
			Enum.Material.WoodPlanks
		)
	end
	part(
		m,
		"GrillSlab",
		Vector3.new(4.8, 0.08, 4.8),
		at(GRILL[1], FLOOR + 0.04, GRILL[2]),
		Color3.fromRGB(150, 146, 140),
		Enum.Material.Slate
	)
	local nTable = #m:GetChildren()
	local top = DY + 2.75
	part(m, "TableTop", Vector3.new(6.4, 0.35, 2.6), at(tx, top, tz), tt.walls, tt.wallMat)
	for _, lx in { -2.8, 2.8 } do
		for _, lz in { -1, 1 } do
			part(m, "TableLeg", Vector3.new(0.35, 2.6, 0.35), at(tx + lx, DY + 1.3, tz + lz), tt.frame, tt.frameMat)
		end
	end
	for _, bz in { -1.9, 1.9 } do
		part(m, "Bench", Vector3.new(6, 0.3, 1), at(tx, DY + 1.6, tz + bz), tt.walls, tt.wallMat)
		for _, lx in { -2.4, 2.4 } do
			part(m, "BenchLeg", Vector3.new(0.35, 1.45, 0.8), at(tx + lx, DY + 0.73, tz + bz), tt.frame, tt.frameMat)
		end
	end
	for _, o in { { -2.2, -0.65 }, { 2.2, -0.65 }, { -2.2, 0.65 }, { 2.2, 0.65 } } do
		local plate = bit(
			"Plate",
			Vector3.new(0.08, 1, 1),
			at(tx + o[1], top + 0.22, tz + o[2]) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(250, 248, 240)
		) :: Part
		plate.Shape = Enum.PartType.Cylinder
	end
	local bowl = bit(
		"FruitBowl",
		Vector3.new(0.35, 1.2, 1.2),
		at(tx, top + 0.3, tz) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(196, 140, 84)
	) :: Part
	bowl.Shape = Enum.PartType.Cylinder
	for k, c in { Color3.fromRGB(240, 150, 60), Color3.fromRGB(150, 210, 80), Color3.fromRGB(230, 70, 70) } do
		local fruit = bit(
			"Fruit",
			Vector3.one * 0.5,
			at(tx - 0.3 + (k - 1) * 0.3, top + 0.62, tz + (k % 2) * 0.2 - 0.1),
			c
		) :: Part
		fruit.Shape = Enum.PartType.Ball
	end
	local loafCol = Color3.fromRGB(206, 146, 80)
	bit(
		"BreadBasket",
		Vector3.new(1, 0.4, 0.8),
		at(tx - 1.15, top + 0.38, tz),
		Color3.fromRGB(196, 140, 84),
		Enum.Material.Wood
	)
	for k = -1, 1, 2 do
		local loaf =
			bit("Loaf", Vector3.new(0.45, 0.4, 0.65), at(tx - 1.15 + k * 0.22, top + 0.62, tz), loafCol) :: Part
		loaf.Shape = Enum.PartType.Ball
	end
	local pie = bit(
		"Pie",
		Vector3.new(0.35, 1.2, 1.2),
		at(tx + 1.15, top + 0.35, tz) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(230, 170, 90)
	) :: Part
	pie.Shape = Enum.PartType.Cylinder
	tagFrom(nTable, "DiningTable")

	-- the picture board: a dish and a fork drawn on it, its face to the path (left of the entrance, the
	-- grill's slab takes the right at the village scale)
	local nBoard = #m:GetChildren()
	local board = at(-6, FLOOR + 2.2, -10.8) * CFrame.Angles(0, math.rad(20), 0)
	for _, sx in { -1, 1 } do
		part(
			m,
			"EaselLeg",
			Vector3.new(0.2, 2.6, 0.2),
			board * CFrame.new(sx * 0.6, -0.95, 0.2) * CFrame.Angles(-0.2, 0, 0),
			tt.frame,
			tt.frameMat
		)
	end
	part(m, "Board", Vector3.new(1.6, 1.3, 0.15), board, Color3.fromRGB(56, 76, 64))
	local dish = bit(
		"BoardDish",
		Vector3.new(0.05, 0.7, 0.7),
		board * CFrame.new(-0.2, 0, -0.1) * CFrame.Angles(0, math.pi / 2, 0),
		Color3.fromRGB(250, 248, 240)
	) :: Part
	dish.Shape = Enum.PartType.Cylinder
	bit("BoardFork", Vector3.new(0.1, 0.8, 0.05), board * CFrame.new(0.45, 0, -0.1), Color3.fromRGB(250, 248, 240))
	tagFrom(nBoard, "PictureBoard")

	-- outdoor dining on the lawn at the kitchen's left, past the great chimney (the owner, 2026-10-28: the lawn
	-- round an area is there to use), growing each era and never taken away: a picnic blanket, a second one, then
	-- a picnic table under a sunshade. The right side is the cookhouse's own terrace.
	local function picnicTable(x: number, z: number, shade: Color3?)
		local n0 = #m:GetChildren()
		-- the Blender table and sunshade (tools/blender/granary_pieces.py), else its part-built stand-in
		local worn = shade
			and YardKit.prop(m, "PicnicTable", {
				{ "Planks", tt.walls, tt.wallMat },
				{ "Frame", tt.frame, tt.frameMat },
				-- (Fabric reads as a dark knit on this mesh)
				{ "Shade", shade, Enum.Material.SmoothPlastic },
				{ "Pole", tt.frame, tt.frameMat },
			}, at(x, 0, z), 1)
		if not worn then
			part(m, "PicnicTop", Vector3.new(4.8, 0.3, 2), at(x, 2.5, z), tt.walls, tt.wallMat)
			for _, bz in { -1.35, 1.35 } do
				part(m, "PicnicBench", Vector3.new(4.8, 0.25, 0.9), at(x, 1.45, z + bz), tt.walls, tt.wallMat)
			end
			for _, ex in { -1.6, 1.6 } do
				part(m, "PicnicEnd", Vector3.new(0.3, 2.4, 3.4), at(x + ex, 1.2, z), tt.frame, tt.frameMat)
			end
		end
		for _, o in { { -1.1, -0.4 }, { 1.1, 0.4 } } do
			local plate = bit(
				"Plate",
				Vector3.new(0.08, 0.8, 0.8),
				at(x + o[1], 2.6, z + o[2]) * CFrame.Angles(0, 0, math.pi / 2),
				Color3.fromRGB(250, 248, 240)
			) :: Part
			plate.Shape = Enum.PartType.Cylinder
		end
		local jug = bit(
			"Jug",
			Vector3.new(0.5, 0.8, 0.5),
			at(x + 0.6, 2.95, z - 0.5),
			Color3.fromRGB(200, 230, 245),
			Enum.Material.Glass
		) :: Part
		jug.Transparency = 0.3
		if shade and not worn then
			part(m, "ShadePole", Vector3.new(0.25, 5.6, 0.25), at(x, 2.8, z), tt.frame, tt.frameMat)
			local canopy = part(
				m,
				"Shade",
				Vector3.new(0.35, 4.6, 4.6),
				at(x, 5.6, z) * CFrame.Angles(0, 0, math.pi / 2),
				shade,
				Enum.Material.Fabric
			) :: Part
			canopy.Shape = Enum.PartType.Cylinder
			local shadeTop = part(
				m,
				"ShadeTop",
				Vector3.new(0.5, 1.6, 1.6),
				at(x, 5.95, z) * CFrame.Angles(0, 0, math.pi / 2),
				shade,
				Enum.Material.Fabric
			) :: Part
			shadeTop.Shape = Enum.PartType.Cylinder
		end
		tagFrom(n0, "PicnicTable")
	end
	local function blanket(x: number, z: number, a: Color3)
		local n0 = #m:GetChildren()
		for qx = -1, 1, 2 do
			for qz = -1, 1, 2 do
				bit(
					"Blanket",
					Vector3.new(1.6, 0.06, 1.6),
					at(x + qx * 0.8, 0.04, z + qz * 0.8),
					if qx == qz then a else Color3.fromRGB(250, 248, 240)
				)
			end
		end
		bit(
			"Basket",
			Vector3.new(1, 0.6, 0.7),
			at(x + 0.6, 0.35, z - 0.5),
			Color3.fromRGB(196, 140, 84),
			Enum.Material.Wood
		)
		bit(
			"BasketHandle",
			Vector3.new(0.9, 0.12, 0.12),
			at(x + 0.6, 0.9, z - 0.5),
			Color3.fromRGB(176, 120, 70),
			Enum.Material.Wood
		)
		local apple = bit("Apple", Vector3.one * 0.45, at(x - 0.5, 0.28, z + 0.4), Color3.fromRGB(230, 70, 70)) :: Part
		apple.Shape = Enum.PartType.Ball
		tagFrom(n0, `Blanket{x}`)
	end
	-- (the village scale: 7 studs of lawn from the pad, clear of the chimney, its oven and its kettles)
	blanket(25, -5, Color3.fromRGB(220, 80, 80))
	if era >= 2 then
		blanket(27, -12, Color3.fromRGB(90, 140, 220))
	end
	if era >= 4 then
		-- (in front of the blankets: the chimney's kettles and the era 5 dome take the lawn beside the hall)
		picnicTable(27, -18, Color3.fromRGB(250, 236, 200))
	end

	-- the kitchen props: ingredients, grill, water and dishes, each at the era's place
	for j = 1, 4 do
		local e = props[j]
		if e > 0 then
			local slot = E.slots[j]
			local key = PROPS[j][e]
			local old = PantryStages.StandIn[key]
			local prop = place(m, frame, key, slot[1], slot[2], HEIGHT[j][e], FOOT[j], FLOOR)
				or (old and place(m, frame, old, slot[1], slot[2], HEIGHT[j][e], FOOT[j], FLOOR))
			turned(prop, slot[3] + (FRONT_TURN[PROPS[j][e]] or 0))
		end
	end
	-- (last: the paving takes in all that stands on the ground)
	PantryStages.yardAround(m, area, frame)
	return m
end

return KitchenStages
