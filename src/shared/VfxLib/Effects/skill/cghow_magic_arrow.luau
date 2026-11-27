-- CGHOW Magic Arrow: CGHOW's "Gorgeous Magical Arrows" (V2eAyXizx84) rebuilt (2026-11-14,
-- docs/vfx/references/cghow/22-magical-arrows.md). A magic circle snaps open standing in front of the archer: rings
-- of swirling orange-gold light turning against each other; three rings of light race out of it, a burst of sparks
-- flies out in its plane, and a moment later an arrow of light shoots out of its middle, a ribbon, streaks, sparks
-- and faint smoke behind it. His circle is one Photoshop pattern split in four rings, each on its own rotator; here
-- it is two ChatGPT pictures (an outer pair of rings, an inner spiral) turning opposite ways, and the arrow is a
-- ChatGPT picture laid along its flight.
local GOLD = { { 0, { 255, 245, 210 } }, { 0.5, { 255, 180, 60 } }, { 1, { 255, 110, 30 } } }
local OPEN = 0.15 -- (the circle is open)
local WAIT = 0.35 -- (the arrow leaves)
local FLIGHT = 0.28
local HOLD = 1.1 -- (the circle's whole life)
-- (the circle before the bow hand, in the caster's frame: -z toward the target)
local CIRCLE = { 0, 0, -1.4 }

local function ring(name, texture, size, rotSpeed, z, brightness)
	return {
		name = name,
		texture = texture,
		color = GOLD,
		caster = { CIRCLE[1], CIRCLE[2], CIRCLE[3] + z },
		upright = true,
		cast = true,
		count = 1,
		life = { HOLD, HOLD },
		size = { { 0, 0 }, { OPEN / HOLD, size }, { 0.8, size }, { 1, size * 0.6 } },
		transparency = { { 0, 0.3 }, { OPEN / HOLD, 0 }, { 0.8, 0.1 }, { 1, 1 } },
		rotation = { 0, 0 },
		rotSpeed = { rotSpeed, rotSpeed },
		lightEmission = 1,
		brightness = brightness,
	}
end

return {
	id = "skill.cghow_magic_arrow",
	name = "Magic Arrow",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "arrow", "bow", "magic", "circle", "projectile", "ranged", "gold", "orange" },
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { fire = WAIT, impact = WAIT + FLIGHT, peak = WAIT + FLIGHT * 0.6 },
	projectile = {
		wait = WAIT,
		seconds = FLIGHT,
		arc = 0,
		head = {
			texture = "cg_arrow_light",
			length = 4.6,
			width = 1.3,
			colors = { { 255, 190, 80 }, { 255, 235, 170 }, { 255, 255, 240 } },
			glow = 2.4,
			zOffset = 1,
		},
		riders = {
			{
				-- a dotted line of sparks left behind the arrow
				name = "dots",
				texture = "glow_dot",
				color = GOLD,
				life = { 0.35, 0.6 },
				size = { { 0, 0.32 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				speed = { 0.5, 2.5 },
				spread = { 180, 180 },
				drag = 2,
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0, to = FLIGHT, rate = { 110, 110 } },
			},
			{
				-- streaks of light thrown back along the flight
				name = "streaks",
				texture = "needle_soft",
				color = GOLD,
				orientation = "VelocityParallel",
				life = { 0.15, 0.25 },
				size = { { 0, 0.7 }, { 1, 0.2 } },
				squash = { { 0, -1.5 }, { 1, -1.5 } },
				transparency = { { 0, 0.1 }, { 1, 1 } },
				speed = { 3, 7 },
				spread = { 20, 20 },
				direction = "Back",
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0, to = FLIGHT, rate = { 50, 50 } },
			},
			{
				-- faint smoke swelling on its line
				name = "smoke",
				texture = "smoke_cloud_soft",
				color = { { 0, { 255, 170, 90 } }, { 1, { 150, 90, 70 } } },
				life = { 0.5, 0.8 },
				size = { { 0, 0.9 }, { 1, 2.4 } },
				transparency = { { 0, 0.75 }, { 1, 1 } },
				speed = { 0.2, 0.6 },
				spread = { 180, 180 },
				rotation = { -180, 180 },
				rotSpeed = { -40, 40 },
				lightEmission = 0.5,
				zOffset = -1,
				secondary = true,
				stream = { from = 0, to = FLIGHT, rate = { 40, 40 } },
			},
		},
		trail = {
			texture = "streak_mist",
			colors = { { 255, 240, 190 }, { 255, 150, 50 }, { 200, 70, 30 } },
			width = 1.1,
			life = 0.4,
			glow = 2.2,
		},
	},
	pieces = {
		-- the magic circle: two pictures turning against each other
		ring("outer", "cg_spin_ring_outer", 5.2, 50, 0, 2.2),
		ring("inner", "cg_spin_ring_inner", 3, -120, -0.1, 2.6),
		{
			-- a glow behind the circle
			name = "halo",
			texture = "glow_soft",
			color = GOLD,
			caster = CIRCLE,
			cast = true,
			count = 1,
			life = { HOLD, HOLD },
			size = { { 0, 0 }, { 0.15, 6 }, { 0.8, 6 }, { 1, 0 } },
			transparency = { { 0, 0.9 }, { 0.15, 0.6 }, { 0.8, 0.65 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1,
			zOffset = -1,
		},
		{
			-- three rings of light racing out of the circle
			name = "waves",
			texture = "ring_wave",
			color = GOLD,
			caster = { CIRCLE[1], CIRCLE[2], CIRCLE[3] - 0.2 },
			upright = true,
			cast = true,
			bursts = { { 0, 1 }, { 0.1, 1 }, { 0.3, 1 } },
			life = { 0.4, 0.4 },
			size = { { 0, 1 }, { 1, 8 } },
			transparency = { { 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- a burst of sparks out of the circle as it opens
			name = "burst",
			texture = "ember_streak",
			color = GOLD,
			caster = CIRCLE,
			cast = true,
			orientation = "VelocityParallel",
			count = 40,
			life = { 0.25, 0.55 },
			size = { { 0, 0.4 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 10, 24 },
			spread = { 180, 180 },
			drag = 4,
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- a flash in the circle's middle as the arrow leaves
			name = "loose",
			texture = "flare_burst",
			color = GOLD,
			caster = CIRCLE,
			cast = true,
			count = 1,
			delay = WAIT,
			life = { 0.16, 0.16 },
			size = { { 0, 2 }, { 1, 5 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 3,
			zOffset = 1,
		},
		{
			-- it hits: a flash ...
			name = "hit",
			texture = "flare_burst",
			color = GOLD,
			at = "body",
			count = 1,
			life = { 0.2, 0.2 },
			size = { { 0, 3 }, { 1, 7 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 3,
			zOffset = 2,
		},
		{
			-- ... and sparks thrown off the target
			name = "spray",
			texture = "ember_streak",
			color = GOLD,
			at = "body",
			orientation = "VelocityParallel",
			count = 26,
			life = { 0.3, 0.7 },
			size = { { 0, 0.45 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 10, 22 },
			spread = { 180, 180 },
			accel = { 0, -14, 0 },
			drag = 2,
			lightEmission = 1,
			brightness = 3,
		},
	},
	light = {
		color = { 255, 170, 70 },
		range = 14,
		keys = { { 0, 0 }, { 0.05, 3 }, { WAIT, 2 }, { WAIT + FLIGHT, 5 }, { WAIT + FLIGHT + 0.5, 0 } },
	},
	source = {
		from = "CGHOW, Gorgeous Magical Arrows (youtube.com/watch?v=V2eAyXizx84), rebuilt 2026-11-14",
		art = "ChatGPT pictures drawn for the library (cg_spin_ring_outer, cg_spin_ring_inner, cg_arrow_light); free Creator Store pack textures (glow_dot, needle_soft, smoke_cloud_soft, streak_mist, glow_soft, ring_wave, ember_streak, flare_burst)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the bow hand: the circle opens before it, the arrow leaves at markers.fire and strikes at markers.impact. A volley is several plays a few hundredths apart, each from its own spot.",
}
