--!strict
-- The village's own ground plan (the owner, 2026-11-24: "Làm theo đề xuất", then "Ok, dựng đi" on the site plan): the
-- roads and the open zones that fill the plot between the six landmarks, in the plot's frame (x across, + to the left
-- seen from the gate, z from the gate at -195 in; studs, 1 m = 2.86). Measured against the six areas grown to level 50:
-- the Breeding yard ends at x -101, the Kitchen's at 83, the Garden's and the Granary's at z 66 and 71, the Training
-- yard at x 53 / z -53, the pond's ground at 49. Read through shared/VillagePlan.
return {
	-- the ring road round the village square: its middle line's radius and its width (10 = 3.5 m)
	RingRadius = 58,
	RingWidth = 10,
	-- the avenue from the gate to the plaza (12 = 4.2 m); the square's cross paths and the lanes to the houses (8 = 2.8 m)
	AvenueWidth = 12,
	LaneWidth = 8,
	-- the plaza round the fountain grows this much an era (16 studs at era 1, 26 = 9 m at era 5)
	PlazaGrow = 2.5,
	-- the lane from the avenue to the keepers' hamlet round the campfire: where it leaves the avenue (z)
	HamletLaneZ = -153,
	-- the zones, { x0, x1, z0, z1 }: the slime pasture right of the gate (its paddocks side by side across it), the
	-- orchard and the field left of the avenue, between it and the Training yard
	Pasture = { -98, -14, -146, -72 },
	Paddocks = 3,
	-- (x from 15: the avenue's planters stand at 9; the field from -182: the notice board by the gate at -185; both
	-- behind the town hall, which stands where the orchard's front rows were)
	Orchard = { 15, 50, -150, -122 },
	Field = { 15, 50, -182, -154 },
	-- the keepers' cottages round the campfire (-130, -130), each facing the fire 24 studs off its middle (the owner's
	-- sheet, docs/areas/village-v2/cottage-ref-sheet.jpg; 8 x 10 m, 9 m high): its front-centre foot (x, z) and the step
	-- of the first era it comes at (every later era has all three). West, then north (the Breeding yard ends at z -56),
	-- then south-west, 42 off so its eaves (10 m wide with the roof) keep 5 studs from the west one's and 5 from the
	-- plot's fence (the hamlet's lane comes up from the south at x -130, the pasture lies east)
	-- (The steps, the owner, 2026-11-25: "có nhiều level là cả 3 tòa nhà phụ trong làng đồng loạt lên cấp. cần phân chia
	-- lại cho đều từng level". A building's or a farm piece's step is the level of each era it comes at in the first era
	-- and takes that era's look at in every later one: before it, it keeps the last era's look. One building a level:
	-- 1, 3, 5 the cottages, 2 the bandstand, 4 the water tower, 6 the pasture, 7 the inn, 8 the forge, 9 the orchard
	-- and the field, 10 the town hall, the biggest change last; VillageStages keeps the village's own steps between.)
	Cottages = { { -154, -130, 1 }, { -130, -106, 3 }, { -160, -160, 5 } },
	CottageDepth = 29,
	-- the village's water tower (the owner, 2026-11-24, docs/areas/village-v2/watertower-ref-sheet.jpg; about 13 m high
	-- on a 5 x 5 m footing): behind the pasture's shelters, inside the ring road, facing the gate; its front-centre foot
	-- (x, z) and the step of the first era it comes at
	WaterTower = { -56, -58, 4 },
	-- the farm land's steps: the pasture (its fence, troughs, hay, brook and shelters), the orchard, the field
	FarmSteps = { Pasture = 6, Orchard = 9, Field = 9 },
	-- the village's civic buildings (the owner, 2026-11-24, approved the sheets docs/areas/village-v2/
	-- townhall/inn/bandstand/forge-ref-sheet.jpg: "Approved, build them"): their front-centre foot (x, z), the way the
	-- front looks (degrees; the front looks at -(sin, cos), so a foot's own angle faces the plaza) and the step of the
	-- first era they come at. The owner, 2026-11-24: the fronts turn to the central circle, close by the paths, and
	-- they must not hide the six landmarks: each stands just outside the ring road (66 out, its outer edge 63) in a gap
	-- between two landmarks' yards as they are at level 50 (the bandstand between the Garden's and the Granary's, the
	-- inn between the Granary's and the pond, the forge between the Breeding House's and the Garden's). The town hall
	-- (16 x 14 m) is too wide for any of them: it stands by the gate avenue where the orchard's front rows were, turned
	-- to the plaza (10 degrees short of square on, so it clears the avenue), its steps up to the ring road (the owner,
	-- 2026-11-25: "nhà thị chính vẫn chưa tiến sát vào lối đi"; its avenue-side corner 1.4 m off the road's edge).
	TownHall = { 30, -62, 168.5, 10 },
	Inn = { 26.8, 60.3, 24, 7 },
	Bandstand = { -23.7, 61.6, -21, 2 },
	Forge = { -60.3, 26.8, -66, 8 },
	-- The village's greenery (server/VillageGreenery; the owner, 2026-11-25: trees and flowers chosen and set with
	-- sense, no wide empty lawns, real sizes). Studs; 1 m = 2.86 studs.
	Greenery = {
		-- shade trees along the ring road's outside: out from its outer edge, apart along it, the angle kept clear
		-- either side of a path (degrees)
		RingTrees = { 4.5, 16, 10 },
		-- the flower beds inside the ring road (a bush, a clump of flowers either side): in from its inner edge, apart
		-- along it, the angle kept clear
		RingBorder = { 3.2, 12, 8 },
		-- groves on the open land: the grid looked over, the least distance from the middle, the room one takes
		-- (radius) and the most of them
		Groves = { 6, 70, 8, 22 },
		-- garden islands on the lawns inside the ring road (a small tree, bushes round it, flowers at its edge): the grid
		-- looked over, the room one takes (radius), the most of them
		Islands = { 4, 6, 10 },
		Tree = { 18, 26 }, -- (6.3-9 m)
		SmallTree = { 13, 16 }, -- (4.5-5.6 m: an ornamental tree on a lawn)
		Bush = { 3.2, 4.6 }, -- (1.1-1.6 m)
		Flower = { 1.5, 2.2 }, -- (a clump of garden flowers 0.5-0.8 m high)
		Rock = { 2.4, 3.6 },
	},
}
