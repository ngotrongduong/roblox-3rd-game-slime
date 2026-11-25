-- Aegis Assembly, review round 3.
-- Grounded armour cells form a broad defensive barricade.
-- Two plates at lv1, three at lv2, four and a hot foot seam at lv3.
-- No floating upper cells, camera-facing brace or detached beam.

local BLUE = {
	{ 0, { 65, 125, 245 } },
	{ 0.2, { 125, 215, 255 } },
	{ 0.55, { 48, 155, 255 } },
	{ 1, { 60, 140, 255 } },
}

local ICE = {
	{ 0, { 125, 220, 255 } },
	{ 0.3, { 220, 247, 255 } },
	{ 1, { 70, 155, 255 } },
}

local FLOOR_BLUE = {
	{ 0, { 40, 95, 210 } },
	{ 0.35, { 65, 155, 255 } },
	{ 0.75, { 80, 185, 255 } },
	{ 1, { 30, 85, 185 } },
}

local FULL = 0.8
local FRONT_Z = -2.85

-- The review sheets show point-up visible hexagons despite
-- the earlier flat-top asset description.
--
-- Use one horizontal row with equal bottom heights. For a
-- point-up hexagon, neighbours at the same height can share
-- their vertical side edges.
--
-- The actual luminous core is estimated at 86% of the
-- particle's picture height. Its width is sqrt(3)/2 of that.
-- Keep a small seam gap to avoid overlapping bright bevels.

local VISIBLE_HEIGHT = 0.86
local VISIBLE_WIDTH = VISIBLE_HEIGHT * math.sqrt(3) / 2
local SEAM_GAP = 0.04

-- An upright particle stays centred while its size changes.
-- Therefore, scaling a plate from a fixed centre alone cannot
-- keep its lower point on the ground.
--
-- Instead, emit the plate slowly UP from its starting height
-- using the existing velocity-perpendicular upright method's
-- fixed geometry only at its final position.
--
-- For this following effect, the safer supported approximation
-- is a fixed final centre with a short scale-in and an early
-- blue footprint. The finished plate is truly grounded;
-- during its brief assembly its lower point extends downward.
--
-- No unsupported animated offset, ride, spin or runtime change.

local function plate(name, x, size, delay, brightness)
	local life = 1.02 - delay
	local assembled = 0.18 / life
	local bottomClearance = 0.045

	local centreY = size * VISIBLE_HEIGHT / 2 + bottomClearance

	return {
		name = name,
		texture = "goo_guardian_hex_plate",
		color = BLUE,
		at = "ground",
		offset = {
			x,
			centreY,
			FRONT_Z,
		},
		upright = true,
		locked = true,
		count = 1,
		delay = delay,
		life = { life, life },
		size = {
			{ 0, size * 0.25 },
			{ assembled * 0.45, size * 0.54 },
			{ assembled * 0.78, size * 0.88 },
			{ assembled, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ assembled * 0.4, 0.5 },
			{ assembled * 0.78, 0.16 },
			{ assembled, 0.02 },
			{ assembled + 0.1, 0.08 },
			{ 0.72, 0.02 },
			{ 0.86, 0.12 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function rowWidth(count, size)
	local width = size * VISIBLE_WIDTH
	return width * count + SEAM_GAP * (count - 1)
end

local function cellX(index, count, size)
	local spacing = size * VISIBLE_WIDTH + SEAM_GAP

	return (index - (count + 1) / 2) * spacing
end

-- A thin, restrained blue floor contact under the entire wall.
-- Use the existing reviewed floor picture rather than a Beam.
-- Rotation 0 preserves the round-2 transverse alignment:
-- the texture's long axis runs across the wall, local X.
local function footprint(size, brightness)
	return {
		name = "ground_threshold",
		texture = "goo_guardian_wall_edge",
		color = FLOOR_BLUE,
		at = "ground",
		offset = { 0, 0.065, FRONT_Z },
		flat = true,
		locked = true,
		count = 1,
		delay = 0,
		life = { 1.02, 1.02 },
		size = {
			{ 0, size * 0.3 },
			{ 0.12, size * 0.78 },
			{ 0.3, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.09, 0.24 },
			{ 0.28, 0.12 },
			{ 0.65, 0.08 },
			{ 0.86, 0.25 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = brightness,
	}
end

-- The brighter reinforcement seam is upright and positioned
-- with its centre just above the actual floor contact.
--
-- The horizontal artwork is narrow within its square.
-- Its thin luminous line lies along local X, not toward the
-- camera, and therefore cannot become a long floor streak
-- when seen from the side.
local function edgeLight(size)
	return {
		name = "foot_locking_seam",
		texture = "goo_guardian_wall_edge",
		color = ICE,
		at = "ground",
		offset = {
			0,
			0.18,
			FRONT_Z - 0.025,
		},
		upright = true,
		locked = true,
		count = 1,
		delay = 0.36,
		life = { 0.66, 0.66 },
		size = {
			{ 0, size * 0.45 },
			{ 0.16, size * 0.8 },
			{ 0.34, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.35 },
			{ 0.34, 0.08 },
			{ 0.55, 0.04 },
			{ 0.78, 0.22 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = 1.85,
	}
end

-- Small ascending accents explain the upward assembly motion
-- without introducing an oversized second wall.
local function raisingMotes(count, width, size, brightness)
	return {
		name = "raising_motes",
		texture = "spec_star",
		color = ICE,
		at = "ground",
		offset = { 0, 0.18, FRONT_Z },
		box = { width, 0.04, 0.035 },
		locked = true,
		bursts = {
			{ 0.07, count / 2 },
			{ 0.34, count / 2 },
		},
		life = { 0.38, 0.5 },
		direction = "Top",
		speed = { 5.5, 7.5 },
		spread = { 8, 8 },
		drag = 1,
		size = {
			{ 0, size * 0.3 },
			{ 0.18, size },
			{ 0.65, size * 0.65 },
			{ 1, 0.03 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.16, 0.12 },
			{ 0.55, 0.16 },
			{ 0.8, 0.45 },
			{ 1, 1 },
		},
		rotation = { 0, 359 },
		rotSpeed = { -45, 45 },
		lightEmission = 1,
		brightness = brightness,
		secondary = true,
	}
end

local function light(strength)
	return {
		color = { 80, 165, 255 },
		range = 6,
		keys = {
			{ 0, 0 },
			{ 0.16, strength * 0.2 },
			{ 0.42, strength * 0.5 },
			{ 0.68, strength },
			{ 0.8, strength * 0.45 },
			{ 1.02, 0 },
		},
	}
end

local SIZE1 = 3.8
local SIZE2 = 4.0
local SIZE3 = 4.3

-- The floor picture's visible horizontal extent is about 85%
-- of the particle size. Compensate for its black side margins.
local FOOT1 = rowWidth(2, SIZE1) / 0.85
local FOOT2 = rowWidth(3, SIZE2) / 0.85
local FOOT3 = rowWidth(4, SIZE3) / 0.85

-- lv1: two substantial grounded hexagonal armour cells.
-- The threshold appears before the cells finish assembling.
-- Exactly three emitters; no light and no beam.
local LV1 = {
	footprint(FOOT1, 1.15),
	plate("left", cellX(1, 2, SIZE1), SIZE1, 0.025, 1.8),
	plate("right", cellX(2, 2, SIZE1), SIZE1, 0.15, 1.8),
}

-- lv2: a three-cell barricade, assembled from its centre.
-- Blue motes travel upward as the two flanks materialize.
local LV2 = {
	footprint(FOOT2, 1.4),
	plate("centre", cellX(2, 3, SIZE2), SIZE2, 0.025, 2.05),
	plate("left", cellX(1, 3, SIZE2), SIZE2, 0.13, 1.95),
	plate("right", cellX(3, 3, SIZE2), SIZE2, 0.24, 1.95),
	raisingMotes(10, 0.85, 0.38, 1.7),
}

-- lv3: four substantial cells, symmetrical expansion from
-- the centre, and a separate bright foot-locking seam.
-- All four lower vertices meet the same ground plane.
local LV3 = {
	footprint(FOOT3, 1.5),
	plate("inner_left", cellX(2, 4, SIZE3), SIZE3, 0.015, 2.35),
	plate("inner_right", cellX(3, 4, SIZE3), SIZE3, 0.095, 2.35),
	plate("outer_left", cellX(1, 4, SIZE3), SIZE3, 0.21, 2.25),
	plate("outer_right", cellX(4, 4, SIZE3), SIZE3, 0.31, 2.25),
	raisingMotes(18, 1.25, 0.46, 2),
	edgeLight(FOOT3),
}

return {
	id = "skill.guardian_wall_charge",
	name = "Aegis Assembly",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"guardian",
		"shield",
		"wall",
		"charge",
		"hexagon",
		"blue",
		"goo_lineage",
	},
	blend = "additive",
	tintable = false,
	follow = true,
	defaultVariant = "lv3",
	markers = { full = FULL, peak = 0.68 },
	pieces = LV3,
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = LV1,
		},
		lv2 = {
			tier = "mid",
			pieces = LV2,
			light = light(0.8),
		},
		lv3 = {
			tier = "mid",
			pieces = LV3,
			light = light(1.15),
		},
	},
	source = {
		from = "Goo Guardian charge set, 2026-11-25",
		art = "Original goo_guardian_hex_plate and goo_guardian_wall_edge, with existing spec_star",
		licence = "Library art and existing Creator Store texture licences",
	},
	notes = "Review round 3: two, three and four grounded upright hexagonal plates. Calculate their final centres from the visible artwork height above the ground anchor. Remove floating upper cells and detached braces. A restrained floor threshold precedes assembly; lv3 adds a separate upright locking seam along the wall foot. Verify prepared texture margins and grounding in Studio.",
}
