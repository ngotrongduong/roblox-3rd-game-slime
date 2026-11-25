-- Challenge Brand.
-- A crimson warning mark springs above a taunted foe while a
-- restraint ring closes around its feet.
-- Designed for several marked foes at once: no point lights,
-- beams, continuous emitters or large opaque pictures.

local MARK_RED = {
	{ 0, { 255, 85, 80 } },
	{ 0.12, { 255, 95, 90 } },
	{ 0.28, { 255, 48, 65 } },
	{ 0.65, { 245, 35, 55 } },
	{ 1, { 175, 20, 40 } },
}

local HOT_RED = {
	{ 0, { 255, 105, 95 } },
	{ 0.12, { 255, 135, 120 } },
	{ 0.25, { 255, 80, 75 } },
	{ 0.65, { 255, 45, 60 } },
	{ 1, { 190, 22, 42 } },
}

local RING_RED = {
	{ 0, { 205, 25, 45 } },
	{ 0.25, { 255, 55, 65 } },
	{ 0.65, { 255, 85, 80 } },
	{ 1, { 190, 20, 40 } },
}

local GLOW_RED = {
	{ 0, { 220, 25, 45 } },
	{ 0.35, { 255, 50, 60 } },
	{ 1, { 175, 15, 35 } },
}

local SPARK_RED = {
	{ 0, { 255, 205, 180 } },
	{ 0.25, { 255, 90, 80 } },
	{ 0.65, { 255, 35, 55 } },
	{ 1, { 185, 15, 35 } },
}

local FULL = 1.25
local PEAK = 0.22

-- The head anchor is at the top of the foe.
-- Keep the complete warning picture above the body, including
-- its oversized entrance, rather than hiding its lower dot
-- inside the slime.
local function markLift(size)
	return size * 0.6 + 0.25
end

local function mark(size, brightness, hot)
	return {
		name = "warning_mark",
		texture = "goo_taunt_exclamation",
		color = if hot then HOT_RED else MARK_RED,
		at = "head",
		offset = { 0, markLift(size), 0 },
		locked = true,
		count = 1,
		delay = 0.015,
		life = { 1.235, 1.235 },

		-- Spring-like entrance, small recoil, then settle.
		-- A second gentle pulse keeps the mark alive without
		-- making the warning difficult to read.
		size = {
			{ 0, size * 0.24 },
			{ 0.045, size * 0.76 },
			{ 0.09, size * 1.18 },
			{ 0.145, size * 0.94 },
			{ 0.2, size },
			{ 0.4, size * 0.97 },
			{ 0.53, size * 1.055 },
			{ 0.66, size },
			{ 0.82, size * 0.95 },
			{ 1, size * 0.68 },
		},

		transparency = {
			{ 0, 1 },
			{ 0.04, 0.24 },
			{ 0.09, 0.02 },
			{ 0.2, 0.04 },
			{ 0.4, 0.1 },
			{ 0.53, 0.02 },
			{ 0.7, 0.12 },
			{ 0.82, 0.2 },
			{ 0.92, 0.58 },
			{ 1, 1 },
		},

		-- The artwork is already tilted.
		-- Do not add random rotations that could turn the
		-- exclamation mark sideways or upside down.
		rotation = { 0, 0 },
		speed = { 0, 0 },
		zOffset = 0.3,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function restraint(size, brightness)
	return {
		name = "closing_restraint",
		texture = "ring_crisp",
		color = RING_RED,
		at = "ground",
		offset = { 0, 0.065, 0 },
		flat = true,
		locked = true,
		count = 1,
		life = { 1.12, 1.12 },

		-- Approximately 3-stud initial radius, closing to
		-- a 1.2-stud radius beneath the foe.
		size = {
			{ 0, size },
			{ 0.12, size * 0.95 },
			{ 0.28, size * 0.76 },
			{ 0.48, size * 0.54 },
			{ 0.68, 2.55 },
			{ 0.84, 2.4 },
			{ 1, 2.4 },
		},

		transparency = {
			{ 0, 1 },
			{ 0.075, 0.18 },
			{ 0.2, 0.06 },
			{ 0.48, 0.04 },
			{ 0.68, 0.12 },
			{ 0.84, 0.48 },
			{ 1, 1 },
		},

		lightEmission = 1,
		brightness = brightness,
	}
end

-- lv2/lv3: a separate soft red glow behind the sharp mark.
-- Keep it subtle so the six-ray silhouette remains readable.
local function warningGlow(size, brightness)
	return {
		name = "warning_glow",
		texture = "glow_dot",
		color = GLOW_RED,
		at = "head",
		offset = { 0, markLift(size), 0 },
		locked = true,
		count = 1,
		delay = 0.015,
		life = { 1.235, 1.235 },

		size = {
			{ 0, size * 0.4 },
			{ 0.09, size * 1.55 },
			{ 0.2, size * 1.2 },
			{ 0.4, size * 1.16 },
			{ 0.53, size * 1.3 },
			{ 0.72, size * 1.15 },
			{ 1, size * 0.7 },
		},

		transparency = {
			{ 0, 1 },
			{ 0.06, 0.74 },
			{ 0.12, 0.62 },
			{ 0.25, 0.76 },
			{ 0.42, 0.8 },
			{ 0.53, 0.7 },
			{ 0.75, 0.85 },
			{ 1, 1 },
		},

		speed = { 0, 0 },
		zOffset = 0.05,
		lightEmission = 1,
		brightness = brightness,
		secondary = true,
	}
end

-- lv3: a second restraint snaps inward much faster than the
-- main ring. Its leading edge is brightest at the review peak.
local function snapRing()
	return {
		name = "snap_restraint",
		texture = "ring_crisp",

		color = {
			{ 0, { 255, 65, 70 } },
			{ 0.25, { 255, 195, 180 } },
			{ 0.5, { 255, 45, 60 } },
			{ 1, { 185, 18, 40 } },
		},

		at = "ground",
		offset = { 0, 0.11, 0 },
		flat = true,
		locked = true,
		count = 1,
		delay = 0.13,
		life = { 0.42, 0.42 },

		size = {
			{ 0, 6.5 },
			{ 0.12, 6 },
			{ 0.25, 4.8 },
			{ 0.48, 3.2 },
			{ 0.7, 2.45 },
			{ 1, 2.4 },
		},

		transparency = {
			{ 0, 1 },
			{ 0.1, 0.18 },
			{ 0.24, 0.02 },
			{ 0.45, 0.12 },
			{ 0.7, 0.48 },
			{ 1, 1 },
		},

		lightEmission = 1,
		brightness = 2.15,
	}
end

-- A few short sparks thrown off the warning at its entrance.
-- The exclamation itself supplies the six large anger rays;
-- these are deliberately much smaller, so they do not turn
-- the symbol into an explosion or obscure neighbouring foes.
local function angerSparks(size)
	return {
		name = "anger_sparks",
		texture = "needle_glow",
		color = SPARK_RED,
		at = "head",
		offset = { 0, markLift(size), 0 },
		locked = true,

		bursts = {
			{ 0.075, 6 },
			{ 0.15, 4 },
		},

		life = { 0.25, 0.34 },

		size = {
			{ 0, 0.14 },
			{ 0.18, 0.42 },
			{ 0.5, 0.32 },
			{ 0.78, 0.16 },
			{ 1, 0.03 },
		},

		transparency = {
			{ 0, 0.8 },
			{ 0.12, 0.04 },
			{ 0.42, 0.12 },
			{ 0.75, 0.5 },
			{ 1, 1 },
		},

		direction = "Top",
		spread = { 180, 180 },
		speed = { 3.5, 5.5 },
		drag = 3,
		accel = { 0, -2, 0 },
		orientation = "VelocityParallel",
		rotation = { -90, -90 },
		zOffset = 0.3,
		lightEmission = 1,
		brightness = 1.9,
		secondary = true,
	}
end

-- lv1: clean warning silhouette and one closing restraint.
-- Two emitters are enough; no decorative filler.
local LV1 = {
	-- (brightness held down, review round 9: additive at 1.65-2.45 bleached the mark to pale pink at its peak)
	mark(1.5, 1.3, false),
	restraint(5.6, 1.35),
}

-- lv2: stronger luminous bevel and restrained red back-glow.
local LV2 = {
	mark(1.8, 1.55, true),
	restraint(6, 1.6),
	warningGlow(1.8, 1.15),
}

-- lv3: unmistakable warning, two distinct inward ground
-- motions and a brief scatter of small anger sparks.
local LV3 = {
	mark(2.2, 1.8, true),
	restraint(6.4, 1.8),
	warningGlow(2.2, 1.35),
	snapRing(),
	angerSparks(2.2),
}

return {
	id = "hit.taunt_mark",
	name = "Challenge Brand",
	kind = "hit",
	tier = "mid",
	host = "slime",
	refHeight = 3,

	tags = {
		"guardian",
		"shield",
		"taunt",
		"warning",
		"crimson",
		"goo_lineage",
	},

	blend = "additive",
	tintable = false,
	follow = true,
	defaultVariant = "lv3",

	markers = {
		full = FULL,
		peak = PEAK,
	},

	pieces = LV3,

	variants = {
		lv1 = {
			tier = "cheap",
			pieces = LV1,
		},

		lv2 = {
			tier = "mid",
			pieces = LV2,
		},

		lv3 = {
			tier = "mid",
			pieces = LV3,
		},
	},

	source = {
		from = "Goo Guardian charge set, 2026-11-25",
		art = "Original goo_taunt_exclamation; existing ring_crisp, glow_dot and needle_glow",
		licence = "Library art and existing Creator Store texture licences",
	},

	notes = "Play independently on each taunted foe. The overhead warning springs into view, settles and gently pulses while a crimson restraint closes beneath the foe. lv2 adds a hotter rim and soft back-glow; lv3 adds a fast second closing ring and ten short anger sparks. No lights, beams, spin or ride. This is short-lived taunt feedback, not a persistent status indicator.",
}
