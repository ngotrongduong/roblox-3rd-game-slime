-- Crimson War Drum, review round 3.
-- lv1: one restrained swirl and shield pressure.
-- lv2: layered crimson restraint and pressure.
-- lv3: a white-hot shield rim and a fast outward floor pulse.

local RED = {
	{ 0, { 255, 105, 100 } },
	{ 0.5, { 245, 40, 65 } },
	{ 1, { 170, 24, 48 } },
}

local CRIMSON = {
	{ 0, { 180, 22, 48 } },
	{ 0.65, { 230, 36, 58 } },
	{ 1, { 255, 65, 75 } },
}

local HOT = {
	{ 0, { 255, 185, 175 } },
	{ 0.35, { 255, 85, 80 } },
	{ 1, { 210, 28, 48 } },
}

local WHITE_HOT = {
	{ 0, { 255, 220, 210 } },
	{ 0.3, { 255, 248, 240 } },
	{ 0.55, { 255, 115, 105 } },
	{ 0.8, { 255, 48, 65 } },
	{ 1, { 180, 22, 45 } },
}

local PULSE_RED = {
	{ 0, { 255, 115, 110 } },
	{ 0.28, { 255, 220, 205 } },
	{ 0.5, { 255, 62, 70 } },
	{ 1, { 185, 18, 40 } },
}

local SHIELD = { 0.6, 0.5, -1.4 }
local FACE = { 0.6, 0.5, -1.65 }

local function pressure(name, bursts, size, life, brightness, upright)
	local piece = {
		name = name,
		texture = "goo_guardian_pressure",
		color = RED,
		at = "body",
		offset = if upright then FACE else SHIELD,
		locked = true,
		bursts = bursts,
		life = { life, life },
		size = {
			{ 0, size * 0.76 },
			{ 0.3, size * 0.94 },
			{ 0.55, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.12, 0.04 },
			{ 0.55, 0.02 },
			{ 0.8, 0.25 },
			{ 1, 1 },
		},
		rotation = { -18, 18 },
		rotSpeed = { -24, -24 },
		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
		},
		lightEmission = 1,
		brightness = brightness,
		zOffset = if upright then 0 else 2.8,
	}

	if upright then
		piece.upright = true
		piece.color = HOT
	end

	return piece
end

local function restraint(texture, size, brightness, rotationSpeed)
	return {
		name = "restraint",
		texture = texture,
		color = CRIMSON,
		at = "ground",
		offset = { 0, 0.06, 0 },
		flat = true,
		locked = true,
		count = 1,
		life = { 0.86, 0.86 },
		size = {
			{ 0, size },
			{ 0.15, size * 0.97 },
			{ 0.5, size * 0.85 },
			{ 0.8, 4.15 },
			{ 1, 3.5 },
		},
		transparency = {
			{ 0, 0.8 },
			{ 0.12, 0.18 },
			{ 0.55, 0.04 },
			{ 0.82, 0.04 },
			{ 1, 1 },
		},
		rotSpeed = { rotationSpeed, rotationSpeed },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function sparks(bursts, size, brightness)
	return {
		name = "rim_sparks",
		texture = "needle_glow",
		color = HOT,
		at = "body",
		offset = SHIELD,
		locked = true,
		bursts = bursts,
		life = { 0.25, 0.34 },
		size = {
			{ 0, size * 0.5 },
			{ 0.2, size },
			{ 0.65, size * 0.65 },
			{ 1, 0.04 },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.15, 0.05 },
			{ 0.65, 0.15 },
			{ 1, 1 },
		},
		speed = { 7, 12 },
		spread = { 180, 180 },
		drag = 2,
		orientation = "VelocityParallel",
		rotation = { -90, -90 },
		zOffset = 1.5,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function floorEcho(size, speed, brightness)
	return {
		name = "floor_echo",
		texture = "cg_swirl_ring",
		color = RED,
		at = "ground",
		offset = { 0, 0.09, 0 },
		flat = true,
		locked = true,
		count = 1,
		delay = 0.12,
		life = { 0.74, 0.74 },
		size = {
			{ 0, size },
			{ 0.3, size * 0.92 },
			{ 0.7, size * 0.78 },
			{ 1, 4.1 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.2, 0.48 },
			{ 0.65, 0.2 },
			{ 0.85, 0.3 },
			{ 1, 1 },
		},
		rotation = { 20, 20 },
		rotSpeed = { speed, speed },
		lightEmission = 1,
		brightness = brightness,
		secondary = true,
	}
end

-- lv3 only: a crisp outward pressure wave.
-- Its motion opposes the contracting restraint underneath it.
-- Born at 0.44 s, strongest at the existing 0.56 s review marker.
local function outwardPulse()
	return {
		name = "outward_floor_pulse",
		texture = "ring_crisp",
		color = PULSE_RED,
		at = "ground",
		offset = { 0, 0.13, 0 },
		flat = true,
		locked = true,
		count = 1,
		delay = 0.44,
		life = { 0.32, 0.32 },
		size = {
			{ 0, 3.5 },
			{ 0.15, 4.8 },
			{ 0.375, 8.6 },
			{ 0.65, 9.8 },
			{ 1, 10.4 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.18 },
			{ 0.28, 0.02 },
			{ 0.45, 0.06 },
			{ 0.7, 0.48 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = 2.8,
	}
end

local function hotShieldRim()
	local piece = pressure("shield_seam", { { 0.09, 1 }, { 0.29, 1 }, { 0.46, 1 } }, 3.8, 0.34, 3, true)

	piece.color = WHITE_HOT

	return piece
end

local function light(strength)
	return {
		color = { 255, 56, 65 },
		range = 6,
		keys = {
			{ 0, 0 },
			{ 0.12, strength * 0.25 },
			{ 0.32, strength * 0.5 },
			{ 0.56, strength },
			{ 0.7, strength * 0.45 },
			{ 0.86, 0 },
		},
	}
end

-- lv1: retain the recognisable shield pressure, but only one
-- ground swirl and two pressure pulses. No overlapping floor rings.
local LV1 = {
	pressure("pressure", { { 0.02, 1 }, { 0.36, 1 } }, 4.9, 0.46, 1.45, false),
	restraint("cg_swirl_ring", 5.9, 1.3, 55),
	sparks({ { 0.1, 4 }, { 0.4, 6 } }, 0.5, 1.7),
}

-- lv2: preserve the round-2 composition.
local LV2 = {
	pressure("pressure", { { 0.02, 1 }, { 0.23, 1 }, { 0.41, 1 } }, 5.9, 0.4, 2.2, false),
	restraint("ring_crisp", 6.6, 1.65, 0),
	pressure("shield_seam", { { 0.16, 1 }, { 0.44, 1 } }, 3.3, 0.32, 1.8, true),
	sparks({ { 0.08, 5 }, { 0.29, 5 }, { 0.48, 6 } }, 0.6, 2.2),
	floorEcho(7, 95, 1),
}

-- lv3: retain the richer spiral and add a clearly different
-- outward motion and a white-hot shield-face pressure crest.
local LV3 = {
	pressure("pressure", { { 0.02, 1 }, { 0.24, 1 }, { 0.41, 1 } }, 6.5, 0.42, 2.65, false),
	restraint("ring_crisp", 7.1, 1.85, 0),
	hotShieldRim(),
	sparks({ { 0.08, 6 }, { 0.3, 8 }, { 0.49, 10 } }, 0.65, 2.5),
	floorEcho(7.5, 155, 1.25),
	outwardPulse(),
}

return {
	id = "skill.guardian_taunt_charge",
	name = "Crimson War Drum",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"guardian",
		"shield",
		"taunt",
		"charge",
		"crimson",
		"goo_lineage",
	},
	blend = "additive",
	tintable = false,
	follow = true,
	defaultVariant = "lv3",
	markers = { full = 0.7, peak = 0.56 },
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
			light = light(1.1),
		},
	},
	source = {
		from = "Goo Guardian charge set, 2026-11-25",
		art = "Original pressure flipbook and existing library rings and sparks",
		licence = "Library art and existing Creator Store texture licences",
	},
	notes = "Review round 3: simplify lv1 to one restrained floor swirl, preserve lv2, and give lv3 a white-hot shield rim and a fast outward floor pulse against the contracting restraint. Play on the caster and cancel with a 0.12 s fade.",
}
