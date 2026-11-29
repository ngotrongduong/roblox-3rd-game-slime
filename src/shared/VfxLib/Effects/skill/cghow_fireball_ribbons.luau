-- CGHOW Fireball Ribbons: CGHOW's "UE5 Fireball Tutorial: Advanced Niagara Ribbon Trails" (WpG4l0liKUA) rebuilt
-- (2026-11-28, docs/vfx/references/cghow/79-fireball-ribbons.md). A fireball flies at the foe: a white-yellow centre
-- in an orange-red swirl whose licks stream outward, ringed by a dark smoky rim; behind it a long licking flame trail,
-- yellow-orange near the ball and red at its end, that does NOT stretch as it flies; small embers left drifting. His
-- core is a material of a radial pan and two ragged radial gradients (the bright one inside a bigger dark one); here
-- a ChatGPT clip of the core (light on black, a 4 x 4 loop) worn by the projectile, and a dark puff of smoke held
-- behind it for the rim (LightEmission 0: an added picture cannot darken). His trail is a ribbon tiled by its length
-- with the leading edge locked; here a Trail wearing a ChatGPT smudged flame streak held 14 studs long from the ball
-- back (`length`: TextureMode Wrap, it moves with the ball and never stretches), coloured over its life by his ramp. Played at the target with opts.from = the hand.
local HOT = { { 0, { 255, 250, 220 } }, { 0.4, { 255, 190, 70 } }, { 1, { 255, 100, 30 } } }
local SPARK = { { 0, { 255, 240, 190 } }, { 0.5, { 255, 160, 50 } }, { 1, { 220, 60, 20 } } }
local WAIT = 0.25
local FLIGHT = 0.8

return {
	id = "skill.cghow_fireball_ribbons",
	name = "Fireball Ribbons",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "fire", "fireball", "trail", "ribbon", "projectile", "ranged", "orange", "embers" },
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { fire = WAIT, impact = WAIT + FLIGHT, peak = WAIT + FLIGHT * 0.6 },
	projectile = {
		-- the fireball's core, its swirl turning and licking outward
		name = "core",
		texture = "cg_fireball_flip",
		role = "keep",
		size = { { 0, 2.4 }, { 1, 2.4 } },
		transparency = { { 0, 0 }, { 0.92, 0 }, { 1, 1 } },
		flipbook = { layout = "Grid4x4", mode = "Loop", fps = { 16, 16 } },
		-- (the ball spins round, the owner's note 2026-11-29: counter-clockwise on screen, so the clip's arms, which
		-- curve clockwise going out, trail the turn; a positive RotSpeed turns clockwise, lesson 428)
		rotSpeed = { -480, -480 },
		-- (a round ball: along its flight it was a flat sliver from behind, where the player's camera is)
		orientation = "FacingCamera",
		lightEmission = 1,
		brightness = 2,
		zOffset = 2,
		wait = WAIT,
		seconds = FLIGHT,
		arc = 0.35,
		riders = {
			{
				-- the dark smoky rim round it, held behind the core (his bigger dark disc)
				name = "rim",
				texture = "smoke_cloud_soft",
				color = { { 0, { 60, 30, 20 } }, { 1, { 35, 22, 20 } } },
				locked = true,
				life = { 0.15, 0.2 },
				size = { { 0, 3 }, { 1, 3.2 } },
				transparency = { { 0, 0.45 }, { 1, 0.75 } },
				speed = { 0.01, 0.01 },
				rotation = { -180, 180 },
				rotSpeed = { -60, 60 },
				lightEmission = 0,
				lightInfluence = 0.3,
				zOffset = 0.5,
				stream = { from = 0, to = FLIGHT, rate = { 24, 24 } },
			},
			{
				-- embers left along its path, stretched along their drift, rising a little
				name = "embers",
				texture = "ember_streak",
				color = SPARK,
				orientation = "VelocityParallel",
				life = { 0.7, 1.1 },
				size = { { 0, 0.3 }, { 1, 0.05 } },
				transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
				speed = { 1, 3 },
				spread = { 180, 180 },
				drag = 1.5,
				accel = { 0, 2, 0 },
				lightEmission = 1,
				brightness = 2.5,
				stream = { from = 0, to = FLIGHT, rate = { 28, 28 } },
			},
		},
		-- (one picture 14 studs long from the ball back: it licks but never stretches, his tiled ribbon)
		trail = {
			texture = "cg_fireball_streak",
			colors = { { 255, 245, 200 }, { 255, 170, 50 }, { 230, 70, 25 }, { 110, 20, 10 } },
			width = 2.6,
			life = 0.5,
			glow = 1.8,
			taper = 0.4,
			length = 14,
		},
	},
	pieces = {
		{
			-- fire gathering at the hand (timed from the cast)
			name = "gather",
			texture = "glow_soft",
			color = HOT,
			caster = { 0, 0, -0.6 },
			cast = true,
			count = 1,
			life = { WAIT + 0.08, WAIT + 0.08 },
			size = { { 0, 0.3 }, { 0.8, 2.2 }, { 1, 0.5 } },
			transparency = { { 0, 0.5 }, { 0.7, 0 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2.5,
			zOffset = 0.5,
		},
		{
			-- it lands: a white-hot flash ...
			name = "flash",
			texture = "glow_core",
			color = HOT,
			at = "body",
			count = 1,
			life = { 0.3, 0.3 },
			size = { { 0, 2.5 }, { 0.2, 6 }, { 1, 2 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 3,
			zOffset = 2,
		},
		{
			-- ... a rolling fireball thrown up, cooling to smoke ...
			name = "blast",
			texture = "cg_explosion_flip",
			role = "keep",
			at = "body",
			count = 2,
			life = { 0.8, 1 },
			size = { { 0, 3 }, { 1, 4.5 } },
			transparency = { { 0, 0 }, { 1, 0.15 } },
			speed = { 2, 4 },
			spread = { 60, 60 },
			direction = "Top",
			drag = 2,
			accel = { 0, 2, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -45, 45 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.5,
			brightness = 1.5,
			zOffset = 1,
		},
		{
			-- ... and a spray of embers
			name = "spray",
			texture = "ember_streak",
			color = SPARK,
			at = "body",
			orientation = "VelocityParallel",
			count = 22,
			life = { 0.35, 0.7 },
			size = { { 0, 0.45 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 10, 20 },
			spread = { 70, 70 },
			direction = "Top",
			drag = 1.5,
			accel = { 0, -24, 0 },
			lightEmission = 1,
			brightness = 3,
		},
	},
	-- (timed from the landing, at the spot, kept low so it never bleaches the foe, lesson 175)
	light = { color = { 255, 150, 60 }, range = 16, keys = { { 0, 2.5 }, { 0.15, 1.6 }, { 0.8, 0 } } },
	source = {
		from = "CGHOW, UE5 Fireball Tutorial: Advanced Niagara Ribbon Trails (youtube.com/watch?v=WpG4l0liKUA), rebuilt 2026-11-28",
		art = "ChatGPT pictures drawn for the library (cg_fireball_flip, cg_fireball_streak, cg_explosion_flip); free Creator Store pack textures (smoke_cloud_soft, ember_streak, glow_soft, glow_core)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's hand: fire gathers at the hand, the fireball leaves at markers.fire and bursts at markers.impact. Its trail's picture is a fixed 14 studs long, not stretched: it reads the same on a short throw and a long one.",
}
