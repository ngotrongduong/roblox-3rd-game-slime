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
	-- (x from 15: the avenue's planters stand at 9; the field from -180: the notice board by the gate at -185)
	Orchard = { 15, 50, -128, -72 },
	Field = { 15, 50, -180, -134 },
	-- the keepers' cottages round the campfire (-130, -130), each facing the fire 24 studs off its middle (the owner's
	-- sheet, docs/areas/village-v2/cottage-ref-sheet.jpg; 8 x 10 m, 9 m high): its front-centre foot (x, z) and the step
	-- of the first era it comes at (every later era has all three). West, then north (the Breeding yard ends at z -56),
	-- then south-west, 42 off so its eaves (10 m wide with the roof) keep 5 studs from the west one's and 5 from the
	-- plot's fence (the hamlet's lane comes up from the south at x -130, the pasture lies east)
	Cottages = { { -154, -130, 1 }, { -130, -106, 3 }, { -160, -160, 5 } },
	CottageDepth = 29,
	-- the village's water tower (the owner, 2026-11-24, docs/areas/village-v2/watertower-ref-sheet.jpg; about 13 m high
	-- on a 5 x 5 m footing): behind the pasture's shelters, inside the ring road, facing the gate; its front-centre foot
	-- (x, z) and the step of the first era it comes at
	WaterTower = { -56, -58, 2 },
}
