-- REVIEW ROUND 3
-- Round 2 score: 83/100. Expected after revision: 89/100.
--
-- Verdant Bowbind.
-- Preserve the accepted ground growth, size, placement and
-- green root circles. Give the original pale vine artwork
-- living spring-green colours, as approved by the owner.

local FULL = 0.80
local BOW = { 0.6, 0.5, -1.4 }

local VINE = {
	{ 0, { 200, 255, 190 } },
	{ 1, { 120, 220, 110 } },
}
local SAP = {
	{ 0, { 185, 255, 105 } },
	{ 1, { 45, 185, 65 } },
}
local LEAF = {
	{ 0, { 165, 235, 85 } },
	{ 1, { 40, 135, 65 } },
}
local BUD = {
	{ 0, { 235, 255, 185 } },
	{ 1, { 100, 215, 70 } },
}

local function growth(name, size, offset, delay, angle, alpha)
	local life = 0.87 - delay

	return {
		name = name,
		texture = "goo_snare_growth_flip",
		color = VINE,
		at = "body",
		offset = offset,
		locked = true,
		orientation = "FacingCamera",
		count = 1,
		delay = delay,
		life = { life, life },
		size = {
			{ 0, size * 0.75 },
			{ 0.20, size * 0.90 },
			{ 0.75, size },
			{ 1, size * 0.98 },
		},
		transparency = {
			{ 0, 0.75 },
			{ 0.12, alpha },
			{ 0.82, alpha },
			{ 1, 1 },
		},
		rotation = { angle, angle },
		flipbook = { layout = "Grid4x4", mode = "OneShot" },
		lightEmission = 0,
		lightInfluence = 0,
		brightness = 1.15,
		zOffset = 0.15,
	}
end

local function leaves(level)
	local size = ({ 0.75, 0.85, 0.95 })[level]

	return {
		name = "rising_green_leaves",
		texture = "leaves_solid",
		color = LEAF,
		at = "ground",
		offset = { 0, 0.25, 0 },
		radius = 2.9,
		height = 0.3,
		shape = "Disc",
		shapeStyle = "Surface",
		locked = true,
		life = { 0.40, 0.52 },
		size = {
			{ 0, size * 0.35 },
			{ 0.20, size },
			{ 0.76, size * 0.85 },
			{ 1, size * 0.35 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.03 },
			{ 0.72, 0.10 },
			{ 1, 1 },
		},
		direction = "Top",
		speed = { 4.8, 7.2 },
		spread = { 20, 20 },
		accel = { 0, -5.0, 0 },
		rotation = { -180, 180 },
		rotSpeed = { -130, 130 },
		flipbook = {
			layout = "Grid2x2",
			mode = "Random",
			fps = { 0, 0 },
			random = true,
		},
		lightEmission = 0,
		brightness = 1.1,
		bursts = if level == 1
			then { { 0.04, 5 }, { 0.23, 5 }, { 0.45, 6 } }
			elseif level == 2 then { { 0.04, 7 }, { 0.22, 8 }, { 0.43, 9 } }
			else { { 0.03, 8 }, { 0.19, 8 }, { 0.35, 8 }, { 0.49, 8 } },
	}
end

local function groundRing(level)
	local size = if level == 2 then 6.6 else 7.4

	return {
		name = "living_root_circle",
		texture = "cg_petal_ring",
		color = SAP,
		at = "ground",
		offset = { 0, 0.12, 0 },
		locked = true,
		flat = true,
		count = 1,
		life = { 0.87, 0.87 },
		size = {
			{ 0, size * 0.6 },
			{ 0.22, size * 0.85 },
			{ 0.76, size },
			{ 1, size * 0.95 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.16, 0.22 },
			{ 0.78, 0.14 },
			{ 1, 1 },
		},
		rotSpeed = { -45, -45 },
		lightEmission = 1,
		brightness = 1.6,
		zOffset = 0.18,
	}
end

local function sap(level)
	local size = if level == 2 then 0.55 else 0.65

	return {
		name = "living_sap",
		texture = "glow_dot",
		color = SAP,
		at = "ground",
		offset = { 0, 0.2, 0 },
		radius = 2.65,
		height = 0.3,
		shape = "Disc",
		shapeStyle = "Surface",
		locked = true,
		direction = "Top",
		speed = { 6, 8 },
		spread = { 10, 10 },
		life = { 0.42, 0.54 },
		size = {
			{ 0, size * 0.45 },
			{ 0.20, size },
			{ 0.70, size * 0.6 },
			{ 1, 0.05 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, 0.08 },
			{ 0.70, 0.12 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = 2.2,
		bursts = if level == 2
			then { { 0.04, 5 }, { 0.24, 6 }, { 0.44, 7 } }
			else { { 0.03, 6 }, { 0.19, 6 }, { 0.35, 7 }, { 0.49, 7 } },
	}
end

local function bowHeart()
	return {
		name = "bound_arrow_heart",
		texture = "star_flare",
		color = BUD,
		at = "body",
		offset = { 1.25, 1.35, -1.6 },
		locked = true,
		count = 1,
		life = { 0.87, 0.87 },
		size = {
			{ 0, 0.15 },
			{ 0.18, 1.1 },
			{ 0.50, 1.4 },
			{ 0.78, 2.0 },
			{ 1, 0.7 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.20 },
			{ 0.75, 0.08 },
			{ 1, 1 },
		},
		rotSpeed = { 55, 55 },
		lightEmission = 1,
		brightness = 2.3,
		zOffset = 0.5,
	}
end

local function budGlints()
	return {
		name = "unfolding_bud_lights",
		texture = "star_glint_sharp",
		color = BUD,
		at = "body",
		offset = { 0, 1.15, 0 },
		radius = 2.7,
		height = 2.0,
		shape = "Sphere",
		shapeStyle = "Surface",
		locked = true,
		life = { 0.22, 0.30 },
		size = {
			{ 0, 0.1 },
			{ 0.32, 0.8 },
			{ 0.60, 0.5 },
			{ 1, 0.05 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.20, 0.05 },
			{ 0.62, 0.2 },
			{ 1, 1 },
		},
		speed = { 0.4, 0.9 },
		rotation = { -180, 180 },
		rotSpeed = { -60, 60 },
		lightEmission = 1,
		brightness = 2.2,
		bursts = { { 0.24, 4 }, { 0.46, 6 } },
	}
end

local function pieces(level)
	local size = ({ 4.8, 5.3, 5.8 })[level]
	local spread = ({ 2.45, 2.7, 2.95 })[level]

	local out: { any } = {
		growth("left_ground_vine", size, { -spread, 0, 0.35 }, 0, -12, 0.04),
		growth("right_ground_vine", size, { spread, 0.1, -0.45 }, 0.04, 12, 0.04),
		leaves(level),
	}

	if level >= 2 then
		table.insert(out, groundRing(level))
		table.insert(out, sap(level))
	end

	if level == 3 then
		table.insert(out, growth("bow_limb_growth", 3.6, { 1.5, 1.2, -1.85 }, 0.12, -22, 0.14))
		table.insert(out, bowHeart())
		table.insert(out, budGlints())
	end

	return out
end

local function ribbon(name, from, to, width, bulge, delay, alpha)
	return {
		name = name,
		texture = "goo_snare_vine_strip",

		-- Match the newly tinted growing vines.
		colors = {
			{ 200, 255, 190 },
			{ 120, 220, 110 },
		},

		from = from,
		to = to,
		width = { width, width },
		bulge = bulge,
		delay = delay,
		life = 0.87 - delay,
		face = true,
		glow = 0,
		segments = 12,
		grow = {
			{ 0, 0.12 },
			{ 0.18, 0.55 },
			{ 0.48, 0.85 },
			{ 0.76, 1 },
			{ 1, 0.8 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.16, alpha },
			{ 0.80, alpha },
			{ 1, 1 },
		},
	}
end

local function beams(level)
	local out: { any } = {
		ribbon(
			"root_to_bow",
			{ 1.2, 1.7, -2.5 },
			{ 2.55, -1.95, -0.65 },
			({ 1.0, 1.15, 1.3 })[level],
			{ 0.55, 0, -0.2 },
			0.035,
			0.10
		),
	}

	if level >= 2 then
		table.insert(
			out,
			ribbon(
				"upper_bow_limb",
				{ BOW[1], BOW[2] + 1.9, BOW[3] - 0.1 },
				{ BOW[1] + 0.25, BOW[2] - 0.2, BOW[3] },
				if level == 2 then 0.85 else 1.05,
				{ 0.4, 0, -0.25 },
				0.09,
				0.08
			)
		)
		table.insert(
			out,
			ribbon(
				"arrow_shaft_vine",
				{ BOW[1], BOW[2] + 0.2, BOW[3] - 2.0 },
				BOW,
				if level == 2 then 0.75 else 0.85,
				{ 0.18, 0.15, 0 },
				0.13,
				0.12
			)
		)
	end

	if level == 3 then
		table.insert(
			out,
			ribbon(
				"lower_bow_limb",
				{ BOW[1] + 0.65, BOW[2] - 1.6, BOW[3] - 0.25 },
				BOW,
				0.95,
				{ -0.3, 0, -0.2 },
				0.17,
				0.08
			)
		)
	end

	return out
end

return {
	id = "skill.ranger_snare_charge",
	name = "Ensnaring Shot Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = { "ranger", "bow", "charge", "nature", "vines", "green", "slime" },
	blend = "normal+bloom",
	tintable = false,
	follow = true,
	markers = { full = FULL, peak = 0.66 },
	pieces = pieces(3),
	beams = beams(3),
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = pieces(1),
			beams = beams(1),
		},
		lv2 = {
			tier = "mid",
			pieces = pieces(2),
			beams = beams(2),
		},
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage Ranger charges, 2026-11-25; review round 3",
		art = "Original goo_snare_growth_flip and goo_snare_vine_strip, existing VfxLib leaves and sap light",
		licence = "Original artwork for the owner's library; existing VfxLib assets",
	},
	notes = "Round 3: preserve the accepted geometry, timing, leaves and green root circles. Tint the pale keyed botanical artwork with the owner-approved spring-green sequence. No new layers or increased cost.",
}
