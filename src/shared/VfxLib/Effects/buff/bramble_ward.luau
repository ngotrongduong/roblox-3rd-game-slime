-- Round 6: a fuller living bramble wreath, a broad green-gold
-- ground glow and bright green-white glints along the protection.
--
-- All lifts are nonnegative.
-- The buff kind's maximum particle side is 2.5 studs.
-- Overlapping floor glows create a 4-5 stud illuminated footprint
-- without exceeding that limit or changing the runtime.
--
-- Lv1: wreath and ground glow.
-- Lv2: fuller wreath, broader ground glow and star glints.
-- Lv3: densest wreath, richest root light and more frequent stars.

local VINE_GREEN = {
	{ 0, { 145, 210, 105 } },
	{ 0.22, { 110, 185, 80 } },
	{ 0.65, { 90, 160, 70 } },
	{ 1, { 60, 120, 50 } },
}

local ROOT_LIGHT = {
	{ 0, { 195, 235, 105 } },
	{ 0.25, { 155, 225, 85 } },
	{ 0.65, { 100, 195, 65 } },
	{ 1, { 55, 135, 45 } },
}

local STAR_GREEN = {
	{ 0, { 195, 255, 155 } },
	{ 0.18, { 245, 255, 225 } },
	{ 0.40, { 205, 255, 160 } },
	{ 0.72, { 125, 235, 95 } },
	{ 1, { 65, 165, 65 } },
}

local function wreath(rate, life, radius, side, brightness)
	return {
		name = "interwoven_living_brambles",
		texture = "goo_snare_vine_strip",
		color = VINE_GREEN,

		-- Use the feet anchor and a positive lift instead of a
		-- negative lift from body. The wreath occupies the lower
		-- torso, leaving the head and equipment clearly visible.
		at = "feet",
		lift = 1.65,
		radius = radius,
		height = 1.10,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",

		rate = rate,
		life = { life, life },
		size = {
			{ 0, side * 0.88 },
			{ 0.15, side },
			{ 0.78, side },
			{ 1, side * 0.92 },
		},

		-- Broaden each curling vine into a more horizontal section
		-- of the wreath. Negative Squash widens the picture.
		squash = {
			{ 0, -0.45 },
			{ 0.50, -0.55 },
			{ 1, -0.45 },
		},

		-- Long readable middle phase: old branches remain visible
		-- while new branches grow into the spaces between them.
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.05 },
			{ 0.80, 0.08 },
			{ 1, 1 },
		},

		-- Full camera-facing keeps the branch art readable from
		-- above as well as from the fight camera.
		-- (lying along the ring, review round 9: stood up at 65-115 degrees the vines read as grass tufts at the feet)
		orientation = "FacingCamera",
		rotation = { -25, 25 },
		rotSpeed = { -18, 18 },

		-- Slow renewal and outward breathing, not flying debris.
		speed = { 0.05, 0.15 },
		drag = 1.5,
		locked = true,

		lightEmission = 0.30,
		lightInfluence = 0,
		brightness = brightness,
	}
end

local function groundGlow(rate, life, radius, brightness, alpha)
	return {
		name = "green_gold_root_bloom",
		texture = "glow_soft",
		color = ROOT_LIGHT,

		at = "feet",
		lift = 0.12,

		-- Several overlapping soft glows born across a shallow
		-- disc, rather than one small spot at the feet.
		--
		-- Approximate combined footprint:
		-- Lv1: 2 * 0.80 + 2.50 = 4.10 studs.
		-- Lv2: 2 * 1.05 + 2.50 = 4.60 studs.
		-- Lv3: 2 * 1.25 + 2.50 = 5.00 studs.
		radius = radius,
		height = 0.05,
		shape = "Disc",
		shapeStyle = "Volume",

		flat = true,
		locked = true,
		rate = rate,
		life = { life, life },

		size = {
			{ 0, 2.20 },
			{ 0.24, 2.50 },
			{ 0.76, 2.50 },
			{ 1, 2.30 },
		},

		-- Soft overlapping light, never an opaque green disc.
		transparency = {
			{ 0, 1 },
			{ 0.18, alpha },
			{ 0.65, alpha + 0.05 },
			{ 1, 1 },
		},

		speed = { 0, 0 },
		rotation = { 0, 359 },
		rotSpeed = { 8, 16 },

		lightEmission = 1,
		lightInfluence = 0,
		brightness = brightness,
	}
end

local function thornStars(rate, life, radius, side, brightness)
	return {
		name = "living_thorn_star_glints",
		texture = "spec_star",
		color = STAR_GREEN,

		-- The glint source slowly travels around the wreath,
		-- lighting successive portions of the bramble protection.
		-- The small vertical bob follows the wreath's upper edge.
		at = "body",
		lift = 0,
		orbit = {
			radius = radius,
			period = 3.6,
			phase = 0.25,
			y = 1.95,
			bob = { 0.32, 2.4 },
			sway = { 0.12, 3.0 },
		},

		rate = rate,
		life = { life, life },

		-- A quick, bright star twinkle, then a gentle decay.
		-- More glints at lv3, without increasing their reach.
		size = {
			{ 0, side * 0.15 },
			{ 0.14, side },
			{ 0.36, side * 0.82 },
			{ 0.65, side * 0.42 },
			{ 1, 0 },
		},

		transparency = {
			{ 0, 1 },
			{ 0.12, 0 },
			{ 0.30, 0.04 },
			{ 0.60, 0.35 },
			{ 1, 1 },
		},

		orientation = "FacingCamera",
		rotation = { -35, 35 },
		rotSpeed = { -45, 45 },
		speed = { 0, 0 },
		locked = true,
		zOffset = 0.12,

		lightEmission = 1,
		lightInfluence = 0,
		brightness = brightness,
		secondary = true,
	}
end

-- Lv1: a complete protective wreath and broad green root light.
-- Both primary layers remain on Low quality.
-- The cheap tier permits two emitters, so no independent stars.
local lv1 = {
	wreath(7, 0.95, 1.95, 2.35, 1.40),
	-- (more, fainter glows spread wider, review round 9: the fewer, closer ones still read as one small spot)
	groundGlow(6, 0.65, 1.05, 1.40, 0.34),
}

-- Lv2: stronger, more continuous brambles, a wider ground glow,
-- and individual green-white highlights tracing the protection.
local lv2 = {
	wreath(8, 1.00, 2.05, 2.45, 1.50),
	groundGlow(7, 0.65, 1.35, 1.55, 0.3),
	thornStars(3, 0.50, 2.15, 0.70, 2.00),
}

-- Lv3: the densest wreath, slightly broader branches, a five-stud
-- ground footprint, and frequent bright star glints.
-- No extra ambient particles, no PointLight and no fourth emitter.
local lv3 = {
	wreath(9, 1.05, 2.15, 2.50, 1.65),
	groundGlow(8, 0.65, 1.6, 1.70, 0.26),
	thornStars(5, 0.60, 2.25, 0.95, 2.40),
}

return {
	id = "buff.bramble_ward",
	name = "Bramble Ward",
	kind = "buff",
	tier = "mid",
	host = "slime",
	-- (the game's slime is about 3 studs, as warded/slowed: at 5 the wreath shrank by 0.6 and sat inside the ball)
	refHeight = 3,

	tags = {
		"passive",
		"buff",
		"barrier",
		"shield",
		"bramble",
		"nature",
		"thorns",
		"green",
		"goo_lineage",
	},

	blend = "normal+bloom",
	palette = {},
	tintable = false,

	markers = {
		peak = 2.40,
	},

	defaultVariant = "lv3",
	pieces = lv3,

	variants = {
		lv1 = {
			tier = "cheap",
			pieces = lv1,
		},
		lv2 = {
			tier = "mid",
			pieces = lv2,
		},
		lv3 = {
			tier = "mid",
			pieces = lv3,
		},
	},

	source = {
		art = "Green-tinted goo_snare_vine_strip; library glow_soft and spec_star",
		from = "docs/vfx/plans/2026-11-25-goo-passives.md",
	},

	notes = "Attach while the barrier holds; detach when it breaks. Overlapping flat glows widen the illuminated ground footprint while respecting the buff particle size cap.",
}
