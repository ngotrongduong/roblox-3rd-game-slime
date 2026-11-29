-- CGHOW Rainbow Tails: CGHOW's "Create Dynamic Shooting Trails VFX in Unreal Engine 4" (sdjyJM57nyg) rebuilt
-- (2026-11-15, docs/vfx/references/cghow/53-rainbow-tails.md). A dark orb with a red rim gathers at the caster's hand;
-- out of it seven shooting stars race to the target, one of each colour of the rainbow, each a bright head with a thin
-- wavy tail, each on its own curve, over and over while it holds; where they land a second dark orb opens, fire bursts
-- back toward the caster, sparks fly, green lights wink and a cloud of plasma swells blue to orange and fades. His
-- trails are ribbons behind projectile particles on curving paths; here each is a curved Beam from the hand to the
-- target wearing a ChatGPT comet picture (head at the `to` end) flowing along it. Played at the target with
-- opts.from = the hand.
local FIRE = 0.4
local HOLD = 1.2
local END = FIRE + HOLD
-- (the palm, in the caster's frame: -z toward the target)
local HAND = { 0, 0, -0.6 }
local RED = { { 0, { 255, 120, 90 } }, { 1, { 255, 40, 30 } } }
local DARK = { { 0, { 18, 8, 24 } }, { 1, { 30, 10, 30 } } }
local FLAME = { { 0, { 255, 245, 200 } }, { 0.35, { 255, 170, 60 } }, { 1, { 230, 60, 20 } } }

-- the seven shooting stars: a colour, a curve, a speed each
-- (both ends saturated: a near-white end washed the first preview to one pale loop)
local RAINBOW = {
	{ { 255, 70, 70 }, { 255, 40, 40 } },
	{ { 255, 160, 50 }, { 255, 130, 30 } },
	{ { 255, 235, 70 }, { 255, 220, 40 } },
	{ { 90, 255, 120 }, { 60, 235, 90 } },
	{ { 70, 225, 255 }, { 40, 200, 255 } },
	{ { 80, 120, 255 }, { 60, 90, 255 } },
	{ { 180, 90, 255 }, { 160, 60, 255 } },
}
-- (small curves: a braid of streaks; the first preview's 1.5 to 2.2 studs drew a hollow loop on a 5 stud throw)
local BULGE = {
	{ 0.8, 0.4, 0.5 },
	{ -0.7, 0.7, -0.4 },
	{ 0.2, 1.1, 0.3 },
	{ 0.6, -0.5, -0.6 },
	{ -0.9, -0.2, 0.4 },
	{ -0.3, 0.9, -0.7 },
	{ 1, 0.1, -0.2 },
}
local tails = {}
for i, colors in RAINBOW do
	tails[i] = {
		name = `tail_{i}`,
		start = "from",
		texture = "cg_trail_comet_down",
		colors = colors,
		from = HAND,
		to = { 0, 0, 0 },
		bulge = BULGE[i],
		width = { 0.45, 0.75 },
		delay = FIRE + (i % 3) * 0.05,
		life = HOLD,
		grow = { { 0, 0.3 }, { 0.1, 1 }, { 0.85, 1 }, { 1, 0 } },
		transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
		length = 6,
		-- (a positive TextureSpeed slides the picture toward `to`, lesson 427: the stars fly to the target; the
		-- negative speed of lesson 294 flew them back into the hand, the owner saw it 2026-11-29)
		speed = 2.6 + (i % 4) * 0.4,
		face = true,
		glow = 2.2,
		zOffset = 1,
	}
end

local function darkOrb(name, where, delay, life)
	return {
		-- a dark orb (drawn normal: it stays dark)
		name = name,
		texture = "glow_disc",
		color = DARK,
		caster = where.caster,
		at = where.at,
		count = 1,
		delay = delay,
		life = { life, life },
		size = { { 0, 0.3 }, { 0.2, 1.7 }, { 0.9, 1.6 }, { 1, 0 } },
		transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.9, 0 }, { 1, 1 } },
		lightEmission = 0,
		lightInfluence = 0,
		zOffset = 0.5,
	}
end

local function redRim(name, where, delay, life)
	return {
		-- ... its red rim, turning
		name = name,
		texture = "ring_thin",
		color = RED,
		caster = where.caster,
		at = where.at,
		count = 1,
		delay = delay,
		life = { life, life },
		size = { { 0, 0.4 }, { 0.2, 2.1 }, { 0.9, 2 }, { 1, 0.3 } },
		transparency = { { 0, 0.4 }, { 0.2, 0 }, { 0.9, 0.1 }, { 1, 1 } },
		rotation = { -180, 180 },
		rotSpeed = { 180, 180 },
		lightEmission = 1,
		brightness = 3,
		zOffset = 0.8,
	}
end

return {
	id = "skill.cghow_rainbow_tails",
	name = "Rainbow Tails",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = {
		"cghow",
		"tutorial",
		"rainbow",
		"trails",
		"shooting_star",
		"comet",
		"ranged",
		"skill",
		"magic",
		"colourful",
	},
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { fire = FIRE, peak = FIRE + 0.3, ending = END },
	pieces = {
		darkOrb("orb", { caster = HAND }, 0, END),
		redRim("rim", { caster = HAND }, 0, END),
		darkOrb("hit_orb", { at = "body" }, FIRE + 0.15, HOLD),
		redRim("hit_rim", { at = "body" }, FIRE + 0.15, HOLD),
		{
			-- fire bursting back toward the caster where they land ...
			name = "flames",
			texture = "fire_beautiful_flip",
			color = FLAME,
			at = "body",
			direction = "Back",
			life = { 0.3, 0.5 },
			size = { { 0, 1.4 }, { 0.5, 2 }, { 1, 0.8 } },
			transparency = { { 0, 0.1 }, { 0.7, 0.35 }, { 1, 1 } },
			speed = { 6, 10 },
			spread = { 35, 35 },
			drag = 3,
			rotation = { -20, 20 },
			flipbook = { layout = "Grid8x8", mode = "OneShot" },
			lightEmission = 0.7,
			brightness = 2,
			stream = { from = FIRE + 0.15, to = END - 0.1, rate = { 30, 18 } },
		},
		{
			-- ... sparks flying off it ...
			name = "sparks",
			texture = "ember_streak",
			color = FLAME,
			at = "body",
			orientation = "VelocityParallel",
			life = { 0.3, 0.6 },
			size = { { 0, 0.4 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 10, 18 },
			spread = { 180, 180 },
			accel = { 0, -8, 0 },
			drag = 2,
			lightEmission = 1,
			brightness = 3,
			stream = { from = FIRE + 0.15, to = END - 0.1, rate = { 35, 20 } },
		},
		{
			-- ... green lights winking round it ...
			name = "lights",
			texture = "glow_dot",
			color = { { 0, { 220, 255, 220 } }, { 1, { 80, 255, 120 } } },
			at = "body",
			radius = 1.8,
			shape = "Sphere",
			life = { 0.3, 0.6 },
			size = { { 0, 0 }, { 0.3, 0.35 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.2 } },
			speed = { 0.2, 1 },
			spread = { 180, 180 },
			lightEmission = 1,
			brightness = 3,
			secondary = true,
			stream = { from = FIRE + 0.2, to = END, rate = { 16, 10 } },
		},
		{
			-- ... and a cloud of plasma swelling blue to orange to yellow, fading
			name = "plasma",
			texture = "smoke_cloud_soft",
			color = { { 0, { 90, 140, 255 } }, { 0.5, { 255, 140, 50 } }, { 1, { 255, 230, 90 } } },
			at = "body",
			count = 5,
			delay = FIRE + 0.2,
			life = { 1, 1.4 },
			size = { { 0, 0 }, { 0.4, 3.2 }, { 1, 0 } },
			transparency = { { 0, 0.4 }, { 0.5, 0.5 }, { 1, 1 } },
			speed = { 0.5, 1.5 },
			spread = { 180, 180 },
			drag = 1,
			rotation = { -180, 180 },
			rotSpeed = { -40, 40 },
			lightEmission = 0.8,
			brightness = 1.4,
			secondary = true,
		},
	},
	beams = tails,
	light = {
		color = { 255, 170, 120 },
		range = 18,
		keys = { { 0, 0.3 }, { FIRE, 2.5 }, { FIRE + 0.2, 4 }, { END - 0.2, 3 }, { END + 0.4, 0 } },
	},
	source = {
		from = "CGHOW, Create Dynamic Shooting Trails VFX in Unreal Engine 4 (youtube.com/watch?v=sdjyJM57nyg), rebuilt 2026-11-15",
		art = "a ChatGPT picture drawn for the library (cg_trail_comet, turned upside down: cg_trail_comet_down); free Creator Store pack textures (glow_disc, ring_thin, fire_beautiful_flip, ember_streak, glow_dot, smoke_cloud_soft)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the hand: the orb gathers for markers.fire seconds, then the shooting stars race to the target until markers.ending (a game may deal damage a few times a second in between).",
}
