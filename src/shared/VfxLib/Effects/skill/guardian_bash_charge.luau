-- Gilded Compression, review round 2.
-- The shield develops a substantial golden pressure focus.
-- Preserve the rear stress fracture. Do not release an explosion.

local GOLD = {
	{ 0, { 225, 135, 35 } },
	{ 0.55, { 255, 195, 65 } },
	{ 1, { 255, 240, 170 } },
}

local HOT = {
	{ 0, { 255, 165, 35 } },
	{ 0.65, { 255, 225, 115 } },
	{ 1, { 255, 248, 215 } },
}

local AMBER = {
	{ 0, { 175, 90, 24 } },
	{ 0.45, { 255, 170, 45 } },
	{ 1, { 230, 125, 25 } },
}

local SHIELD = { 0.6, 0.5, -1.4 }
local REAR = { -0.55, 0.06, 1.15 }

local function core(size, brightness)
	return {
		name = "compression_core",
		texture = "star_flare",
		color = HOT,
		at = "body",
		offset = SHIELD,
		locked = true,
		count = 1,
		delay = 0.015,
		life = { 0.86, 0.86 },
		size = {
			{ 0, size * 0.3 },
			{ 0.16, size * 0.56 },
			{ 0.5, size * 0.83 },
			{ 0.7, size },
			{ 0.88, size * 0.92 },
			{ 1, size * 0.42 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.28 },
			{ 0.5, 0.08 },
			{ 0.7, 0.02 },
			{ 0.87, 0.04 },
			{ 1, 1 },
		},
		rotSpeed = { 45, 45 },
		zOffset = 2.7,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function pressure(size, brightness)
	return {
		name = "pressure_flare",
		texture = "goo_guardian_pressure",
		color = GOLD,
		at = "body",
		offset = SHIELD,
		locked = true,
		bursts = {
			{ 0.08, 1 },
			{ 0.36, 1 },
		},
		life = { 0.53, 0.53 },
		size = {
			{ 0, size * 0.85 },
			{ 0.3, size },
			{ 0.55, size * 0.95 },
			{ 0.8, size * 0.8 },
			{ 1, size * 0.55 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.2 },
			{ 0.5, 0.05 },
			{ 0.75, 0.18 },
			{ 1, 1 },
		},
		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
		},
		rotation = { 0, 90 },
		rotSpeed = { 65, 65 },
		zOffset = 2.7,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function gather(name, texture, bursts, radius, size, life, brightness, streak)
	local speed = radius / life

	local piece = {
		name = name,
		texture = texture,
		color = GOLD,
		at = "body",
		offset = SHIELD,
		locked = true,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Inward",
		radius = radius,
		bursts = bursts,
		life = { life, life },
		speed = { speed, speed },
		size = {
			{ 0, size * 0.5 },
			{ 0.22, size },
			{ 0.65, size * 0.85 },
			{ 0.88, size * 0.35 },
			{ 1, 0.04 },
		},
		transparency = {
			{ 0, 0.9 },
			{ 0.18, 0.08 },
			{ 0.65, 0.04 },
			{ 0.85, 0.3 },
			{ 1, 1 },
		},
		zOffset = 1.8,
		lightEmission = 1,
		brightness = brightness,
	}

	if streak then
		piece.orientation = "VelocityParallel"
		piece.rotation = { -90, -90 }
	else
		piece.rotation = { 0, 359 }
		piece.rotSpeed = { -60, 60 }
	end

	return piece
end

local function fracture(size, brightness)
	return {
		name = "stress_fracture",
		texture = "cg_ground_crack",
		color = AMBER,
		at = "ground",
		offset = REAR,
		flat = true,
		locked = true,
		count = 1,
		life = { 0.88, 0.88 },
		size = {
			{ 0, size * 0.34 },
			{ 0.15, size * 0.57 },
			{ 0.42, size * 0.85 },
			{ 0.7, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.32 },
			{ 0.42, 0.2 },
			{ 0.7, 0.04 },
			{ 0.88, 0.18 },
			{ 1, 1 },
		},
		rotation = { 28, 28 },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function rim(bursts, size, brightness)
	return {
		name = "compression_rim",
		texture = "ring_crisp",
		color = HOT,
		at = "body",
		offset = SHIELD,
		upright = true,
		locked = true,
		bursts = bursts,
		life = { 0.42, 0.42 },
		size = {
			{ 0, size },
			{ 0.3, size * 0.9 },
			{ 0.7, size * 0.6 },
			{ 1, size * 0.23 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.16, 0.25 },
			{ 0.65, 0.08 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = brightness,
	}
end

local function chips(bursts, size)
	return {
		name = "rising_chips",
		texture = "shard_flat",
		color = {
			{ 0, { 191, 153, 100 } },
			{ 1, { 112, 94, 76 } },
		},
		at = "ground",
		offset = { -0.55, 0.2, 1.15 },
		radius = 1,
		height = 0.1,
		locked = true,
		bursts = bursts,
		life = { 0.36, 0.46 },
		size = {
			{ 0, size * 0.6 },
			{ 0.15, size },
			{ 0.78, size * 0.86 },
			{ 1, size * 0.65 },
		},
		transparency = {
			{ 0, 0.85 },
			{ 0.12, 0.04 },
			{ 0.7, 0.12 },
			{ 1, 1 },
		},
		direction = "Top",
		speed = { 3.2, 4.5 },
		spread = { 32, 32 },
		accel = { 0, -12, 0 },
		rotation = { 0, 359 },
		rotSpeed = { -180, 180 },
		lightEmission = 0,
		brightness = 1,
		secondary = true,
	}
end

local function light(strength)
	return {
		color = { 255, 193, 80 },
		range = 6,
		keys = {
			{ 0, 0 },
			{ 0.16, strength * 0.15 },
			{ 0.38, strength * 0.42 },
			{ 0.61, strength },
			{ 0.75, strength * 0.55 },
			{ 0.88, 0 },
		},
	}
end

-- Cheap: the larger focus itself communicates compression.
-- Inward streaks remain the primary motion.
local LV1 = {
	core(3.2, 1.9),
	gather("gather", "needle_glow", {
		{ 0.04, 5 },
		{ 0.2, 6 },
		{ 0.37, 7 },
		{ 0.51, 6 },
	}, 2.7, 1, 0.38, 2, true),
	fracture(3.6, 1.25),
}

local LV2 = {
	core(3.8, 2.1),
	gather("gather", "needle_glow", {
		{ 0.04, 7 },
		{ 0.2, 8 },
		{ 0.37, 9 },
		{ 0.51, 10 },
	}, 3.1, 1.15, 0.4, 2.3, true),
	fracture(4.2, 1.5),
	pressure(4.8, 1.65),
	gather("fine_motes", "spec_star", {
		{ 0.24, 5 },
		{ 0.39, 5 },
		{ 0.53, 6 },
	}, 1.7, 0.45, 0.3, 2.1, false),
	rim({ { 0.32, 1 } }, 4.1, 1.5),
	chips({ { 0.18, 3 }, { 0.43, 3 } }, 0.35),
}

local LV3 = {
	core(4.4, 2.35),
	gather("gather", "needle_glow", {
		{ 0.04, 9 },
		{ 0.18, 11 },
		{ 0.34, 13 },
		{ 0.51, 15 },
	}, 3.6, 1.3, 0.42, 2.5, true),
	fracture(4.8, 1.75),
	pressure(5.8, 2),
	gather("fine_motes", "spec_star", {
		{ 0.22, 6 },
		{ 0.37, 8 },
		{ 0.52, 12 },
	}, 2, 0.55, 0.32, 2.4, false),
	rim({ { 0.18, 1 }, { 0.43, 1 } }, 4.8, 1.8),
	chips({ { 0.16, 3 }, { 0.32, 3 }, { 0.48, 4 } }, 0.45),
}

return {
	id = "skill.guardian_bash_charge",
	name = "Gilded Compression",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"guardian",
		"shield",
		"bash",
		"charge",
		"gold",
		"goo_lineage",
	},
	blend = "normal",
	tintable = false,
	follow = true,
	defaultVariant = "lv3",
	markers = { full = 0.75, peak = 0.61 },
	pieces = LV3,
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = LV1,
		},
		lv2 = {
			tier = "mid",
			pieces = LV2,
			light = light(0.9),
		},
		lv3 = {
			tier = "mid",
			pieces = LV3,
			light = light(1.3),
		},
	},
	source = {
		from = "Goo Guardian charge set, 2026-11-25",
		art = "Original pressure crest and existing library focus, sparks, fracture and fragments",
		licence = "Library art and existing Creator Store texture licences",
	},
	notes = "Review round 2: larger shield focus, sustained inward gathering, overlapping gold compression crests at lv2/lv3. Retain the accepted ground fracture. No release explosion.",
}
