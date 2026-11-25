-- Violet Singularity, review round 2.
-- A long astral spear grows above the right shoulder.
-- Its tip is the centre of gravity: rays and grains converge
-- there rather than spreading around the caster's chest.
local FULL = 0.7
local PEAK = 0.6
local TIP = { 1.15, 2.8, -2.75 }
local REAR = { 1.15, 2.8, 2.05 }

local CORE = {
	{ 0, { 120, 55, 235 } },
	{ 0.4, { 185, 125, 255 } },
	{ 0.8, { 225, 195, 255 } },
	{ 1, { 175, 105, 250 } },
}

local RAYS = {
	{ 0, { 100, 40, 225 } },
	{ 0.45, { 160, 95, 255 } },
	{ 0.8, { 210, 175, 255 } },
	{ 1, { 250, 230, 255 } },
}

local function spear(level)
	local width = ({ 0.85, 1.05, 1.3 })[level]

	local out: { any } = {
		{
			name = "astral_spear",
			texture = "needle_glow",
			colors = {
				{ 115, 55, 235 },
				{ 195, 135, 255 },
				{ 245, 225, 255 },
			},
			from = REAR,
			to = TIP,
			width = { width, width },
			face = true,
			life = 0.82,
			glow = 1.8 + level * 0.3,
			grow = {
				{ 0, 0.15 },
				{ 0.2, 0.75 },
				{ 0.55, 0.9 },
				{ 0.75, 1 },
				{ 0.88, 0.9 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 0.95 },
				{ 0.18, 0.25 },
				{ 0.6, 0.12 },
				{ 0.75, 0.02 },
				{ 0.88, 0.15 },
				{ 1, 1 },
			},
		},
	}

	if level == 3 then
		table.insert(out, {
			name = "spear_mantle",
			texture = "streak_mist",
			colors = {
				{ 100, 55, 230 },
				{ 180, 110, 255 },
				{ 140, 100, 250 },
			},
			from = { 1.15, 2.8, 1.9 },
			to = TIP,
			width = { 1.7, 0.35 },
			face = true,
			delay = 0.06,
			life = 0.76,
			glow = 1.7,
			grow = {
				{ 0, 0.2 },
				{ 0.3, 0.65 },
				{ 0.72, 1 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.3, 0.65 },
				{ 0.72, 0.22 },
				{ 1, 1 },
			},
		})
	end

	return out
end

local function charge(level)
	local coreSize = ({ 1.45, 1.7, 1.95 })[level]
	local radius = ({ 2.0, 2.25, 2.5 })[level]
	local raySize = ({ 1.2, 1.4, 1.6 })[level]
	local rayRate = ({ 24, 36, 48 })[level]
	local ringSize = ({ 3.0, 3.6, 4.1 })[level]

	local out: { any } = {
		{
			name = "singularity",
			texture = "glow_soft",
			color = CORE,
			at = "body",
			offset = TIP,
			count = 1,
			locked = true,
			life = { 0.82, 0.82 },
			size = {
				{ 0, 0.25 },
				{ 0.18, coreSize * 0.65 },
				{ 0.48, coreSize },
				{ 0.75, coreSize * 0.86 },
				{ 0.88, coreSize * 0.9 },
				{ 1, 0.15 },
			},
			transparency = {
				{ 0, 0.9 },
				{ 0.18, 0.35 },
				{ 0.48, 0.1 },
				{ 0.75, 0.02 },
				{ 0.88, 0.1 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			lightEmission = 1,
			brightness = 2.3 + level * 0.3,
			zOffset = 0.6,
		},
		{
			-- needle_glow is upright artwork. On VelocityParallel,
			-- turn it 90 degrees and squash positively (lesson 323).
			name = "converging_rays",
			texture = "needle_glow",
			color = RAYS,
			at = "body",
			offset = TIP,
			radius = radius,
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Inward",
			orientation = "VelocityParallel",
			locked = true,
			life = { 0.22, 0.25 },
			size = {
				{ 0, raySize * 0.45 },
				{ 0.2, raySize },
				{ 0.7, raySize * 0.7 },
				{ 1, 0.05 },
			},
			rotation = { 90, 90 },
			squash = {
				{ 0, 1.4 },
				{ 0.6, 1.8 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 0.75 },
				{ 0.18, 0.05 },
				{ 0.7, 0.1 },
				{ 1, 1 },
			},
			speed = {
				radius / 0.26,
				radius / 0.25,
			},
			stream = {
				from = 0,
				to = 0.65,
				rate = { rayRate, rayRate },
				burst = 5,
			},
			lightEmission = 1,
			brightness = 2.3 + level * 0.25,
			zOffset = 0.45,
		},
		{
			name = "compression_ring",
			texture = "ring_crisp",
			color = { 170, 95, 255 },
			at = "body",
			offset = TIP,
			count = 1,
			delay = 0.025,
			locked = true,
			life = { 0.78, 0.78 },
			size = {
				{ 0, ringSize },
				{ 0.25, ringSize * 0.95 },
				{ 0.55, ringSize * 0.8 },
				{ 0.75, ringSize * 0.58 },
				{ 1, 0.15 },
			},
			transparency = {
				{ 0, 0.95 },
				{ 0.18, 0.18 },
				{ 0.55, 0.2 },
				{ 0.75, 0.05 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			rotSpeed = { 90, 90 },
			lightEmission = 1,
			brightness = 2,
			zOffset = 0.5,
		},
	}

	if level >= 2 then
		local seal = if level == 3 then 6.5 else 5.3

		table.insert(out, {
			name = "lance_seal",
			texture = "rune_circle_violet",
			color = { 155, 100, 255 },
			ground = true,
			offset = { 0, 0.06, 0 },
			flat = true,
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, seal * 0.3 },
				{ 0.2, seal * 0.8 },
				{ 0.72, seal },
				{ 1, seal },
			},
			transparency = {
				{ 0, 1 },
				{ 0.2, 0.4 },
				{ 0.72, if level == 3 then 0.08 else 0.25 },
				{ 1, 1 },
			},
			speed = { 0.01, 0.01 },
			rotSpeed = { -80, -80 },
			flipbook = {
				layout = "Grid4x4",
				mode = "Loop",
			},
			lightEmission = 1,
			brightness = if level == 3 then 2.4 else 1.8,
		})

		local glint = if level == 3 then 1.7 else 1.35

		table.insert(out, {
			name = "stellar_point",
			texture = "star_flare_big",
			color = CORE,
			at = "body",
			offset = TIP,
			count = 1,
			delay = 0.06,
			locked = true,
			life = { 0.76, 0.76 },
			size = {
				{ 0, 0.1 },
				{ 0.3, glint * 0.55 },
				{ 0.72, glint },
				{ 0.9, glint * 0.6 },
				{ 1, 0.05 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.3, 0.4 },
				{ 0.72, 0.02 },
				{ 0.9, 0.2 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			rotation = { 15, 15 },
			rotSpeed = { 85, 85 },
			lightEmission = 1,
			brightness = 2.7,
			zOffset = 0.8,
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "absorbed_stars",
			texture = "star_fat",
			color = RAYS,
			at = "body",
			offset = TIP,
			radius = 2.5,
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Inward",
			locked = true,
			life = { 0.25, 0.28 },
			size = {
				{ 0, 0.12 },
				{ 0.2, 0.36 },
				{ 0.72, 0.24 },
				{ 1, 0.02 },
			},
			transparency = {
				{ 0, 0.65 },
				{ 0.2, 0 },
				{ 0.7, 0.1 },
				{ 1, 1 },
			},
			speed = { 8.5, 8.9 },
			rotation = { -180, 180 },
			rotSpeed = { -130, 130 },
			stream = {
				from = 0.08,
				to = 0.64,
				rate = { 25, 25 },
				burst = 3,
			},
			lightEmission = 1,
			brightness = 2.6,
			zOffset = 0.3,
		})
	end

	return out
end

return {
	id = "skill.mage_lance_charge",
	name = "Violet Singularity",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = {
		"mage",
		"arcane",
		"violet",
		"charge",
		"singularity",
		"gravity",
	},
	blend = "additive",
	tintable = false,
	markers = {
		full = FULL,
		peak = PEAK,
	},
	pieces = charge(3),
	beams = spear(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = charge(1),
			beams = spear(1),
		},
		lv2 = {
			tier = "mid",
			pieces = charge(2),
			beams = spear(2),
		},
		lv3 = {},
	},
	source = {
		from = "Goo Lineage Mage VFX, review round 2",
		art = "Library needle_glow, glow_soft, ring_crisp, rune_circle_violet, star_flare_big, streak_mist and star_fat",
		licence = "Existing library assets",
	},
	notes = "A 4.8-stud spear forms above the right shoulder and points forward. Inward rays converge at its tip. Lv2 adds the ground seal and stellar point; lv3 adds a wider violet mantle and absorbed stars. Cancel over 0.12 s on release.",
}
