-- Round 5: preserve the successful returning ruby droplet.
-- Strengthen the receiving beat with a soft chest bloom and
-- considerably larger ascending pink-red recovery motes.
--
-- All levels remain cheap. The two arrival emitters are reserved
-- for the recovery ring and glowing motes. The motes' first,
-- overlapping stage supplies the soft bloom behind the ring.

local RUBY = {
	{ 0, { 255, 65, 75 } },
	{ 0.35, { 235, 15, 35 } },
	{ 1, { 205, 15, 45 } },
}

local RECOVERY = {
	{ 0, { 255, 195, 205 } },
	{ 0.20, { 255, 105, 145 } },
	{ 0.65, { 235, 45, 90 } },
	{ 1, { 170, 20, 55 } },
}

local WARM_RECOVERY = {
	{ 0, { 255, 125, 160 } },
	{ 0.25, { 255, 175, 165 } },
	{ 0.55, { 255, 225, 165 } },
	{ 1, { 245, 160, 100 } },
}

local function projectile(side, arc, width, trailLife)
	return {
		texture = "droplet_gloss",
		color = RUBY,
		seconds = 0.34,
		arc = arc,
		size = {
			{ 0, side * 0.70 },
			{ 0.15, side },
			{ 0.78, side },
			{ 0.94, side * 0.86 },
			{ 1, side * 0.40 },
		},
		transparency = {
			{ 0, 0.40 },
			{ 0.10, 0 },
			{ 0.88, 0 },
			{ 1, 0.65 },
		},
		rotation = { 90, 90 },
		lightEmission = 0.30,
		lightInfluence = 0,
		brightness = 1.65,
		trail = {
			texture = "cg_wisp_ribbon",
			colors = {
				{ 0, { 255, 115, 130 } },
				{ 0.35, { 255, 45, 75 } },
				{ 1, { 160, 10, 35 } },
			},
			width = width,
			life = trailLife,
			glow = 2.0,
			alpha = 0.03,
			taper = 0.05,
		},
	}
end

local function recoveryPulse(side, brightness, echo)
	local shots = { { 0, 1 } }

	if echo then
		table.insert(shots, { 0.075, 1 })
	end

	return {
		name = "chest_recovery_pulse",
		texture = "ring_crisp",
		color = RECOVERY,
		at = "body",
		offset = { 0, 0.45, 0 },
		bursts = shots,
		life = { 0.30, 0.30 },
		size = {
			{ 0, side * 0.62 },
			{ 0.18, side * 0.85 },
			{ 0.48, side },
			{ 1, side },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.12, 0.10 },
			{ 0.42, 0.18 },
			{ 0.75, 0.62 },
			{ 1, 1 },
		},
		orientation = "FacingCamera",
		zOffset = 0.25,
		locked = true,
		rotation = { 0, 359 },
		rotSpeed = { -30, 30 },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function recoveryBloom(count, echo, side, radius, warm)
	local shots = { { 0.005, count } }

	if echo > 0 then
		table.insert(shots, { 0.10, echo })
	end

	return {
		name = "bloom_and_rising_vital_energy",
		texture = "glow_dot",
		color = if warm then WARM_RECOVERY else RECOVERY,
		at = "body",
		offset = { 0, 0.30, 0 },
		radius = radius,
		height = 1.60,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",
		bursts = shots,
		life = { 0.30, 0.46 },

		-- The first stage is a broad, soft bloom.
		-- As the particles rise they shrink into separate motes.
		-- This combines the two visual beats in one emitter.
		size = {
			{ 0, 2.50 },
			{ 0.10, 2.50 },
			{ 0.30, side },
			{ 0.58, side * 0.82 },
			{ 0.80, side * 0.52 },
			{ 1, 0 },
		},
		transparency = {
			{ 0, 0.94 },
			{ 0.10, 0.82 },
			{ 0.30, 0.32 },
			{ 0.55, 0.38 },
			{ 0.80, 0.72 },
			{ 1, 1 },
		},

		-- Low outward velocity keeps the initial soft glow close
		-- to the wearer. Upward acceleration separates the motes.
		speed = { 0.35, 0.85 },
		accel = { 0, 12, 0 },
		drag = 0.8,
		orientation = "FacingCamera",
		locked = true,
		zOffset = 0.20,
		lightEmission = 1,
		brightness = if warm then 1.85 else 1.55,
	}
end

-- Preserve the reviewed projectile's size, timing and trajectory.
local shot1 = projectile(1.15, 2.8, 0.38, 0.22)
local shot2 = projectile(1.35, 3.2, 0.46, 0.24)
local shot3 = projectile(1.55, 3.6, 0.55, 0.26)

-- Lv1: a simple recovery pulse, soft bloom and five rising motes.
local lv1 = {
	recoveryPulse(3.90, 1.7, false),
	recoveryBloom(5, 0, 1.60, 1.65, false),
}

-- Lv2: a fuller pulse and a delayed group of larger recovery motes.
local lv2 = {
	recoveryPulse(4.30, 1.85, false),
	recoveryBloom(5, 3, 1.90, 1.75, false),
}

-- Lv3: a second overlapping ring, a richer recovery bloom and
-- larger motes transitioning to a warm golden-pink heal colour.
local lv3 = {
	recoveryPulse(4.60, 2.0, true),
	recoveryBloom(7, 4, 2.40, 1.85, true),
}

return {
	id = "hit.life_siphon",
	name = "Life Siphon",
	kind = "hit",
	tier = "cheap",
	host = "slime",
	refHeight = 5,
	tags = {
		"passive",
		"charm",
		"lifesteal",
		"drain",
		"ruby",
		"recovery",
		"droplets",
		"projectile",
		"goo_lineage",
		"no_ground_disc",
	},
	blend = "normal+bloom",
	palette = {},
	tintable = false,
	markers = {
		flight = 0.20,
		impact = 0.34,
		peak = 0.49,
		full = 0.92,
	},
	defaultVariant = "lv3",
	projectile = shot3,
	pieces = lv3,
	variants = {
		lv1 = {
			tier = "cheap",
			projectile = shot1,
			pieces = lv1,
		},
		lv2 = {
			tier = "cheap",
			projectile = shot2,
			pieces = lv2,
		},
		lv3 = {
			tier = "cheap",
			projectile = shot3,
			pieces = lv3,
		},
	},
	source = {
		art = "Library droplet_gloss, cg_wisp_ribbon, ring_crisp and glow_dot",
		from = "docs/vfx/plans/2026-11-25-goo-passives.md",
	},
}
