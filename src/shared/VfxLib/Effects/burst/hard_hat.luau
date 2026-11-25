-- Round 5: a pure metallic CLANG.
-- The game supplies the actual helmet. Draw no artificial cap.
-- Thin steel sparks burst radially from its crown, cool to gold,
-- fall under gravity and disappear.
-- Lv2 adds an expanding shock ring.
-- Lv3 adds a second, smaller metallic flash.

local STEEL = {
	{ 0, { 240, 250, 255 } },
	{ 0.20, { 195, 225, 255 } },
	{ 0.48, { 255, 245, 205 } },
	{ 0.78, { 255, 205, 105 } },
	{ 1, { 215, 125, 45 } },
}

local WHITE_HOT = {
	{ 0, { 255, 255, 255 } },
	{ 0.42, { 235, 248, 255 } },
	{ 1, { 255, 210, 115 } },
}

local function flyingSparks(count, echoCount, side, brightness)
	local shots = { { 0.015, count } }

	if echoCount > 0 then
		table.insert(shots, { 0.085, echoCount })
	end

	return {
		name = "radial_steel_sparks",
		texture = "needle_glow",
		color = STEEL,
		at = "head",
		offset = { 0, 0.20, 0 },
		radius = 0.95,
		height = 0.25,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",
		bursts = shots,
		life = { 0.25, 0.40 },
		size = {
			{ 0, side * 0.48 },
			{ 0.15, side },
			{ 0.48, side * 0.84 },
			{ 0.76, side * 0.55 },
			{ 1, 0 },
		},
		squash = {
			{ 0, 0.45 },
			{ 0.25, 0.65 },
			{ 0.70, 0.55 },
			{ 1, 0.20 },
		},
		transparency = {
			{ 0, 0.18 },
			{ 0.08, 0 },
			{ 0.48, 0.10 },
			{ 0.75, 0.40 },
			{ 1, 1 },
		},
		speed = { 8, 14 },
		accel = { 0, -18, 0 },
		drag = 1.1,
		orientation = "VelocityParallel",
		-- With VelocityParallel the particle's long axis follows
		-- its velocity. Keep the stretched streak on that axis.
		rotation = { 0, 0 },
		locked = false,
		lightEmission = 1,
		lightInfluence = 0,
		brightness = brightness,
	}
end

local function clangFlash(name, side, delay, brightness)
	return {
		name = name,
		texture = "spec_star",
		color = WHITE_HOT,
		at = "head",
		offset = { 0, 0.35, 0 },
		count = 1,
		delay = delay,
		life = { 0.12, 0.12 },
		size = {
			{ 0, side * 0.38 },
			{ 0.16, side },
			{ 0.42, side * 0.86 },
			{ 0.70, side * 0.45 },
			{ 1, 0 },
		},
		transparency = {
			{ 0, 0.30 },
			{ 0.12, 0 },
			{ 0.45, 0.08 },
			{ 1, 1 },
		},
		rotation = { -15, 15 },
		locked = true,
		zOffset = 0.30,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function shockRing(side, brightness)
	return {
		name = "expanding_steel_shock",
		texture = "ring_crisp",
		color = {
			{ 0, { 235, 248, 255 } },
			{ 0.32, { 175, 215, 255 } },
			{ 0.75, { 255, 225, 155 } },
			{ 1, { 200, 145, 65 } },
		},
		at = "head",
		offset = { 0, 0.10, 0 },
		flat = true,
		locked = true,
		count = 1,
		delay = 0.025,
		life = { 0.28, 0.28 },
		size = {
			{ 0, 1.25 },
			{ 0.25, side * 0.58 },
			{ 0.55, side * 0.86 },
			{ 1, side },
		},
		transparency = {
			{ 0, 0.75 },
			{ 0.10, 0.06 },
			{ 0.42, 0.18 },
			{ 0.75, 0.58 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = brightness,
	}
end

-- Lv1: a clean, sharp clang and a complete outward spark burst.
local lv1 = {
	flyingSparks(14, 0, 0.85, 2.0),
	clangFlash("primary_clang", 1.85, 0.01, 2.7),
}

-- Lv2: the expanding ring communicates the metallic shock.
local lv2 = {
	flyingSparks(18, 4, 0.95, 2.2),
	clangFlash("primary_clang", 2.05, 0.01, 2.9),
	shockRing(4.30, 1.8),
}

-- Lv3: a fuller two-stage spark shower and the second bell strike.
-- The second flash is smaller than the first, not another explosion.
local lv3 = {
	flyingSparks(22, 10, 1.05, 2.4),
	clangFlash("primary_clang", 2.25, 0.01, 3.0),
	shockRing(4.80, 2.0),
	clangFlash("secondary_clang", 1.35, 0.12, 2.5),
}

return {
	id = "burst.hard_hat",
	name = "Hard Hat",
	kind = "burst",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	follow = true,
	tags = {
		"passive",
		"head",
		"helmet",
		"steel",
		"sparks",
		"clang",
		"defence",
		"goo_lineage",
		"no_ground_disc",
	},
	blend = "additive",
	palette = {},
	tintable = false,
	markers = {
		peak = 0.2, -- (every level is fullest at 0.2; at 0.10 lv3 had only begun, review round 9)
		full = 0.55,
	},
	defaultVariant = "lv3",
	pieces = lv3,
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = lv1,
		},
		lv2 = {
			tier = "cheap",
			pieces = lv2,
		},
		lv3 = {
			tier = "mid",
			pieces = lv3,
		},
	},
	source = {
		art = "Library needle_glow, spec_star and ring_crisp",
		from = "docs/vfx/plans/2026-11-25-goo-passives.md",
	},
}
