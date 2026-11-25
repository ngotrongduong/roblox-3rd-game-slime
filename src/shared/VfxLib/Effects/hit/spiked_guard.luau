-- Round 5: the successful thorn flight and impact silhouette remain.
-- A short translucent scarlet body flash confirms the retaliation.
-- The contact ring is now red rather than predominantly orange.
-- Lv3 retains its secondary broken-thorn splinters.

local THORN = {
	{ 0, { 195, 205, 145 } },
	{ 0.48, { 130, 155, 80 } },
	{ 1, { 95, 110, 55 } },
}

local SCARLET = {
	{ 0, { 255, 80, 55 } },
	{ 0.22, { 255, 35, 35 } },
	{ 0.65, { 235, 20, 40 } },
	{ 1, { 165, 10, 30 } },
}

local function projectile(side, arc, width)
	return {
		texture = "goo_guard_thorn",
		color = THORN,
		seconds = 0.28,
		arc = arc,
		size = {
			{ 0, side * 0.70 },
			{ 0.12, side },
			{ 0.85, side },
			{ 1, side * 0.70 },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.10, 0 },
			{ 0.90, 0 },
			{ 1, 0.70 },
		},
		rotation = { -90, -90 },
		lightEmission = 0.15,
		lightInfluence = 0,
		brightness = 1.3,
		trail = {
			texture = "cg_wisp_ribbon",
			colors = {
				{ 0, { 255, 215, 135 } },
				{ 1, { 205, 65, 35 } },
			},
			width = width,
			life = 0.13,
			glow = 1.8,
			alpha = 0.10,
			taper = 0.08,
		},
	}
end

local function contactRing(side, brightness, echo)
	local shots = { { 0, 1 } }

	if echo then
		table.insert(shots, { 0.065, 1 })
	end

	return {
		name = "scarlet_contact_ring",
		texture = "ring_crisp",
		color = SCARLET,
		at = "body",
		bursts = shots,
		life = { 0.24, 0.24 },
		size = {
			{ 0, 2.75 },
			{ 0.18, side * 0.82 },
			{ 0.55, side },
			{ 1, side },
		},
		transparency = {
			{ 0, 0.45 },
			{ 0.10, 0 },
			{ 0.42, 0.12 },
			{ 1, 1 },
		},
		orientation = "FacingCamera",
		zOffset = 0.80,
		locked = false,
		lightEmission = 1,
		brightness = brightness,
	}
end

local function thorns(count, echo, side, radius)
	local shots = { { 0, count } }

	if echo > 0 then
		table.insert(shots, { 0.065, echo })
	end

	return {
		name = "outward_bramble_thorns",
		texture = "goo_guard_thorn",
		color = THORN,
		at = "body",
		radius = radius,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",
		bursts = shots,
		life = { 0.25, 0.38 },
		size = {
			{ 0, side * 0.75 },
			{ 0.12, side },
			{ 0.65, side * 0.88 },
			{ 1, side * 0.28 },
		},
		transparency = {
			{ 0, 0.12 },
			{ 0.10, 0 },
			{ 0.65, 0.12 },
			{ 1, 1 },
		},
		speed = { 8, 13 },
		accel = { 0, -13, 0 },
		drag = 1.0,
		orientation = "VelocityParallel",
		rotation = { -105, -75 },
		locked = false,
		lightEmission = 0.12,
		lightInfluence = 0,
		brightness = 1.25,
	}
end

local function bodyFlash(side, brightness)
	return {
		name = "scarlet_body_flash",
		texture = "glow_dot",
		color = {
			{ 0, { 255, 55, 45 } },
			{ 0.25, { 255, 25, 35 } },
			{ 1, { 210, 15, 40 } },
		},
		at = "body",
		count = 1,
		life = { 0.15, 0.15 },
		size = {
			{ 0, side * 0.80 },
			{ 0.16, side },
			{ 0.58, side },
			{ 1, side * 0.90 },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.13, 0.15 },
			{ 0.40, 0.22 },
			{ 0.70, 0.60 },
			{ 1, 1 },
		},
		-- Centre the flash on the target's body and place the
		-- camera-facing picture just outside its opaque skin.
		orientation = "FacingCamera",
		zOffset = 1.60,
		locked = false,
		speed = { 0, 0 },
		lightEmission = 1,
		brightness = brightness,
	}
end

local function splinters()
	return {
		name = "broken_thorn_splinters",
		texture = "goo_guard_thorn",
		color = {
			{ 0, { 245, 235, 185 } },
			{ 1, { 135, 135, 70 } },
		},
		at = "body",
		radius = 1.85,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",
		bursts = { { 0.035, 5 }, { 0.095, 3 } },
		life = { 0.24, 0.36 },
		size = {
			{ 0, 0.40 },
			{ 0.15, 0.78 },
			{ 0.65, 0.62 },
			{ 1, 0.10 },
		},
		transparency = {
			{ 0, 0.15 },
			{ 0.12, 0 },
			{ 0.60, 0.15 },
			{ 1, 1 },
		},
		speed = { 9, 15 },
		accel = { 0, -18, 0 },
		drag = 1.2,
		rotation = { 0, 359 },
		rotSpeed = { -260, 260 },
		locked = false,
		lightEmission = 0.10,
		lightInfluence = 0,
		brightness = 1.25,
		secondary = true,
	}
end

-- Cheap variants have only two impact emitters plus the projectile.
-- Their second ring/flash is represented by a single broad red pulse
-- ring rather than adding an illegal fourth emitter.
local lv1 = {
	contactRing(3.85, 1.7, false),
	thorns(5, 0, 1.47, 1.65),
}

local lv2 = {
	contactRing(4.15, 1.9, true),
	thorns(7, 3, 1.75, 1.75),
}

local lv3 = {
	contactRing(4.50, 2.1, true),
	thorns(9, 4, 2.17, 1.85),
	bodyFlash(3.80, 1.35),
	splinters(),
}

local shot1 = projectile(1.75, 1.25, 0.45)
local shot2 = projectile(2.10, 1.50, 0.60)
local shot3 = projectile(2.45, 1.75, 0.78)

-- For lv1 and lv2 the ring and soft body flash share the projectile
-- carrier's emitter budget by choosing the body flash as the main
-- contact picture. This ensures every level actually flashes red.
-- Lv3 retains the separate crisp red ring as its extra impact layer.
lv1[1] = bodyFlash(3.30, 1.20)
lv2[1] = bodyFlash(3.55, 1.35)

return {
	id = "hit.spiked_guard",
	name = "Spiked Guard",
	kind = "hit",
	tier = "mid",
	host = "slime",
	refHeight = 3,
	tags = {
		"passive",
		"head",
		"thorns",
		"retaliation",
		"red",
		"projectile",
		"goo_lineage",
	},
	blend = "normal+bloom",
	palette = {},
	tintable = false,
	markers = {
		impact = 0.28,
		peak = 0.35,
		full = 0.76,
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
			tier = "mid",
			projectile = shot3,
			pieces = lv3,
		},
	},
	source = {
		art = "goo_guard_thorn tinted olive; library ring, glow and ribbon",
		from = "docs/vfx/plans/2026-11-25-goo-passives.md",
	},
}
