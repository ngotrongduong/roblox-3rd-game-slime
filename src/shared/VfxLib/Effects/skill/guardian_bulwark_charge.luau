-- Sovereign Bastion, review round 2.
-- Preserve the beautiful royal seal. Centre the pillar on the
-- Guardian and establish a stronger ascending shaft at every level.

local GOLD = {
	{ 0, { 185, 108, 28 } },
	{ 0.35, { 255, 190, 65 } },
	{ 0.75, { 255, 222, 125 } },
	{ 1, { 230, 160, 45 } },
}

local IVORY = {
	{ 0, { 255, 181, 55 } },
	{ 0.4, { 255, 219, 125 } },
	{ 0.78, { 255, 243, 195 } },
	{ 1, { 255, 231, 145 } },
}

local GATHER_GOLD = {
	{ 0, { 225, 140, 35 } },
	{ 0.45, { 255, 198, 75 } },
	{ 1, { 255, 247, 212 } },
}

local SHIELD = { 0.6, 0.5, -1.5 }

local function seal(size, speed, brightness)
	return {
		name = "sovereign_seal",
		texture = "goo_guardian_bastion_seal",
		color = GOLD,
		at = "ground",
		offset = { 0, 0.07, 0 },
		flat = true,
		locked = true,
		count = 1,
		life = { 1.5, 1.5 },
		size = {
			{ 0, size * 0.48 },
			{ 0.1, size * 0.8 },
			{ 0.24, size * 0.95 },
			{ 0.68, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.1, 0.22 },
			{ 0.32, 0.1 },
			{ 0.55, 0.08 },
			{ 0.72, 0.02 },
			{ 0.85, 0.12 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		rotSpeed = { speed, speed },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function pillar(name, size, delay, depth, fps, brightness, alpha)
	local life = 1.5 - delay

	return {
		name = name,
		texture = "goo_guardian_bastion_pillar",
		color = IVORY,
		at = "ground",
		offset = {
			0,
			size * 0.42 + 0.05,
			depth,
		},
		locked = true,
		count = 1,
		delay = delay,
		life = { life, life },
		size = {
			{ 0, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, math.min(alpha + 0.2, 0.9) },
			{ 0.3, alpha },
			{ 0.55, math.min(alpha + 0.06, 0.9) },
			{ 0.72, alpha },
			{ 0.86, math.min(alpha + 0.15, 0.9) },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		flipbook = {
			layout = "Grid4x4",
			mode = "Loop",
			fps = { fps, fps },
		},
		zOffset = 0.65,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function gather(name, texture, bursts, radius, size, life, brightness, streak)
	local speed = radius / life

	local piece = {
		name = name,
		texture = texture,
		color = GATHER_GOLD,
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
			{ 0, size * 0.32 },
			{ 0.22, size },
			{ 0.65, size * 0.82 },
			{ 0.88, size * 0.35 },
			{ 1, 0.04 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.16, 0.2 },
			{ 0.43, 0.07 },
			{ 0.76, 0.15 },
			{ 0.9, 0.6 },
			{ 1, 1 },
		},
		zOffset = 1.5,
		lightEmission = 1,
		brightness = brightness,
	}

	if streak then
		piece.orientation = "VelocityParallel"
		piece.rotation = { -90, -90 }
	else
		piece.rotation = { 0, 359 }
		piece.rotSpeed = { -45, 45 }
	end

	return piece
end

local function rise(bursts, radius, size, brightness)
	return {
		name = "ascending_motes",
		texture = "spec_star",
		color = IVORY,
		at = "ground",
		offset = { 0, 0.12, 0 },
		shape = "Disc",
		radius = radius,
		height = 0.12,
		locked = true,
		bursts = bursts,
		life = { 0.48, 0.65 },
		direction = "Top",
		speed = { 5, 7.2 },
		spread = { 12, 12 },
		accel = { 0, 1.5, 0 },
		size = {
			{ 0, size * 0.25 },
			{ 0.2, size },
			{ 0.65, size * 0.65 },
			{ 1, 0.04 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.12 },
			{ 0.55, 0.12 },
			{ 0.8, 0.45 },
			{ 1, 1 },
		},
		rotation = { 0, 359 },
		rotSpeed = { -80, 80 },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function counterSeal(size, speed, brightness)
	return {
		name = "counter_seal",
		texture = "rune_ring_ornate",
		color = GOLD,
		at = "ground",
		offset = { 0, 0.095, 0 },
		flat = true,
		locked = true,
		count = 1,
		delay = 0.15,
		life = { 1.3, 1.3 },
		size = {
			{ 0, size * 0.8 },
			{ 0.24, size * 0.93 },
			{ 0.65, size },
			{ 1, size },
		},
		transparency = {
			{ 0, 1 },
			{ 0.18, 0.5 },
			{ 0.46, 0.38 },
			{ 0.7, 0.22 },
			{ 0.88, 0.35 },
			{ 1, 1 },
		},
		rotation = { 22.5, 22.5 },
		rotSpeed = { speed, speed },
		lightEmission = 1,
		brightness = brightness,
		secondary = true,
	}
end

local function focus(size, brightness)
	return {
		name = "shield_focus",
		texture = "star_flare",
		color = IVORY,
		at = "body",
		offset = SHIELD,
		locked = true,
		count = 1,
		delay = 0.45,
		life = { 1, 1 },
		size = {
			{ 0, size * 0.18 },
			{ 0.2, size * 0.4 },
			{ 0.45, size * 0.78 },
			{ 0.58, size },
			{ 0.78, size * 0.8 },
			{ 1, size * 0.4 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.2, 0.55 },
			{ 0.45, 0.2 },
			{ 0.58, 0.04 },
			{ 0.8, 0.14 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		rotSpeed = { 35, 35 },
		zOffset = 2.4,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function light(strength)
	return {
		color = { 255, 211, 125 },
		range = 8,
		keys = {
			{ 0, 0 },
			{ 0.15, strength * 0.15 },
			{ 0.4, strength * 0.4 },
			{ 0.72, strength * 0.65 },
			{ 1.02, strength },
			{ 1.2, strength * 0.5 },
			{ 1.5, 0 },
		},
	}
end

-- At 1.02 s, 22 fps puts the looping pillar near its strongest
-- internal frames instead of its initial faint phase.
local LV1 = {
	seal(6.8, 35, 1.7),
	pillar("rear_pillar", 8.8, 0.015, 0.25, 22, 2.3, 0.04),
	gather("shieldward_motes", "glow_dot", {
		{ 0.34, 4 },
		{ 0.55, 6 },
		{ 0.76, 8 },
		{ 0.94, 6 },
	}, 2.6, 0.65, 0.42, 2.2, false),
}

local LV2 = {
	seal(7, 45, 1.7),
	pillar("rear_pillar", 9.5, 0.015, 0.3, 23, 2.45, 0.04),
	gather("shieldward_motes", "glow_dot", {
		{ 0.28, 4 },
		{ 0.46, 6 },
		{ 0.64, 8 },
		{ 0.82, 10 },
		{ 0.95, 8 },
	}, 2.9, 0.75, 0.42, 2.35, false),
	rise({
		{ 0.12, 4 },
		{ 0.3, 5 },
		{ 0.49, 5 },
		{ 0.68, 4 },
		{ 0.86, 4 },
	}, 2.45, 0.45, 1.95),
	counterSeal(7.6, -28, 0.95),
	focus(2.5, 2),
}

local LV3 = {
	seal(7.6, 55, 1.95),
	pillar("rear_pillar", 10.2, 0.015, 0.35, 24, 2.6, 0.03),
	gather("shieldward_motes", "glow_dot", {
		{ 0.25, 6 },
		{ 0.43, 8 },
		{ 0.61, 10 },
		{ 0.77, 12 },
		{ 0.94, 12 },
	}, 3.2, 0.85, 0.42, 2.5, false),
	rise({
		{ 0.1, 5 },
		{ 0.25, 6 },
		{ 0.41, 6 },
		{ 0.57, 7 },
		{ 0.72, 7 },
		{ 0.88, 5 },
	}, 2.65, 0.55, 2.2),
	counterSeal(8.2, -36, 1.1),
	focus(3.1, 2.4),
	pillar("inner_filament", 7.4, 0.26, 0.15, 12, 1.6, 0.32),
	gather("shieldward_filaments", "needle_glow", {
		{ 0.56, 5 },
		{ 0.73, 7 },
		{ 0.91, 10 },
	}, 2.8, 0.95, 0.38, 2.35, true),
}

LV3[7].secondary = true

return {
	id = "skill.guardian_bulwark_charge",
	name = "Sovereign Bastion",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"guardian",
		"shield",
		"bulwark",
		"ultimate",
		"charge",
		"gold",
		"goo_lineage",
	},
	blend = "additive",
	tintable = false,
	follow = true,
	defaultVariant = "lv3",
	markers = { full = 1.2, peak = 1.02 },
	pieces = LV3,
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = LV1,
		},
		lv2 = {
			tier = "mid",
			pieces = LV2,
			light = light(0.95),
		},
		lv3 = {
			tier = "mid",
			pieces = LV3,
			light = light(1.4),
		},
	},
	source = {
		from = "Goo Guardian charge set, 2026-11-25",
		art = "Original bastion seal and pillar, with existing library motes and glints",
		licence = "Library art and existing Creator Store texture licences",
	},
	notes = "Review round 2: preserve the accepted seal, reposition the pillar to the Guardian's centre, strengthen its vertical silhouette and keep the seal bright through peak. The ultimate remains mid-tier at lv3.",
}
