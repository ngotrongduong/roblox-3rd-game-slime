-- Round 4: retain the accepted-looking mint-cyan speed strokes.
-- Lv3 gains a faint, breathing wind ring at hand height.
-- Cheap allows TWO emitters, so lv3 combines its stroke paths into
-- one faster orbiting source and uses the second for the wind ring.

local AIR = {
	{ 0, { 235, 255, 250 } },
	{ 0.30, { 165, 250, 235 } },
	{ 0.65, { 105, 220, 220 } },
	{ 1, { 65, 165, 185 } },
}

local STILL_CELL = {
	layout = "Grid2x2",
	mode = "Loop",
	fps = { 0, 0 },
	random = true,
}

local function sweep(name, phase, rate, life, side, radius, height, period, brightness)
	return {
		name = name,
		texture = "cg_air_streaks",
		color = AIR,
		flipbook = STILL_CELL,
		at = "body",
		orbit = {
			radius = radius,
			period = period,
			phase = phase,
			y = height,
			bob = { 0.30, 1.2 },
			sway = { 0.20, 1.4 },
			heading = true,
		},
		rate = rate,
		life = { life, life },
		size = {
			{ 0, side * 0.62 },
			{ 0.16, side },
			{ 0.58, side * 0.88 },
			{ 1, side * 0.32 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.13, 0.08 },
			{ 0.53, 0.24 },
			{ 1, 1 },
		},
		direction = "Front",
		speed = { 5, 8 },
		spread = { 18, 10 },
		drag = 1.5,
		orientation = "VelocityParallel",
		rotation = { -90, -90 },
		locked = false,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function windRing()
	return {
		name = "quiet_cyan_wind_ring",
		texture = "ring_crisp",
		color = {
			{ 0, { 175, 250, 245 } },
			{ 0.40, { 115, 225, 230 } },
			{ 1, { 70, 175, 205 } },
		},
		at = "body",
		lift = 0.40,
		flat = true,
		locked = true,
		rate = 1.5,
		life = { 0.85, 0.85 },
		size = {
			{ 0, 3.35 },
			{ 0.28, 4.40 },
			{ 0.68, 4.70 },
			{ 1, 4.95 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.18, 0.58 },
			{ 0.60, 0.68 },
			{ 1, 1 },
		},
		speed = { 0, 0 },
		rotation = { 0, 359 },
		rotSpeed = { 60, 60 },
		lightEmission = 1,
		brightness = 1.15,
		secondary = true,
	}
end

-- Keep lv1 and lv2 identical to round 3.
local lv1 = {
	sweep("left_speed", 0, 4, 0.38, 2.7, 2.30, 2.75, 1.25, 1.8),
	sweep("right_speed", 0.5, 4, 0.38, 2.7, 2.30, 2.75, 1.25, 1.8),
}

local lv2 = {
	sweep("left_speed", 0, 5, 0.40, 3.1, 2.45, 2.85, 1.10, 2.0),
	sweep("right_speed", 0.5, 5, 0.40, 2.8, 2.45, 3.10, 1.10, 1.9),
}

-- One source completes a turn before its oldest stroke disappears.
-- Previously emitted strokes remain unlocked and continue sliding.
-- Total stroke rate matches round 3 lv3.
local lv3 = {
	sweep("rapid_hand_sweep", 0, 16, 0.42, 3.45, 2.48, 3.0, 0.42, 2.15),
	windRing(),
}

return {
	id = "aura.swift_hands",
	name = "Swift Hands",
	kind = "aura",
	tier = "cheap",
	host = "slime",
	refHeight = 5,
	tags = {
		"passive",
		"charm",
		"speed",
		"dexterity",
		"wind",
		"mint",
		"quiet",
		"goo_lineage",
		"no_ground_disc",
	},
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { peak = 1.80 },
	defaultVariant = "lv3",
	pieces = lv3,
	variants = {
		lv1 = { tier = "cheap", pieces = lv1 },
		lv2 = { tier = "cheap", pieces = lv2 },
		lv3 = { tier = "cheap", pieces = lv3 },
	},
	source = {
		art = "Library cg_air_streaks and ring_crisp",
		from = "docs/vfx/plans/2026-11-25-goo-passives.md",
	},
}
