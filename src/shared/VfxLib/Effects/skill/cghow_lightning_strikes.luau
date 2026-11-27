-- CGHOW Lightning Strikes: CGHOW's "Lightning Strikes" (_2G_FpRoa4U) rebuilt (2026-11-15,
-- docs/vfx/references/cghow/46-lightning-strikes.md). A storm over an area: thin white-orange spikes of lightning
-- stab down out of the sky one after another at spots round the target, each striking the floor in a burst of light
-- that leaves a mark of white core and blue, magenta and gold forks; blue, purple and red sparks are thrown up where
-- each lands and smoke drifts off the scorched floor. His are falling spike meshes and a strike decal; here the spikes
-- are thin needles of light on falling beams (slide and fall) and each mark a ChatGPT picture (cg_strike_ground) born
-- where its spike lands. Played at the target.
local GROUND = -2.5
local HOT = { { 255, 250, 225 }, { 255, 170, 70 } }
local VOLT = { { 0, { 230, 240, 255 } }, { 0.4, { 120, 150, 255 } }, { 0.7, { 190, 90, 255 } }, { 1, { 255, 80, 90 } } }
local FIRST = 0.1
local STEP = 0.14
local FALL = 0.12

-- where the spikes land: spread over the area (a golden-angle turn each), a little off their beats
local RADII = { 2.2, 5.6, 4, 6.8, 3.2, 6, 1 }
local JITTER = { 0, 0.03, -0.02, 0.04, -0.03, 0.02, 0 }

local beams = {}
for i, r in RADII do
	local angle = math.rad(30 + (i - 1) * 137.508)
	local x, z = r * math.cos(angle), -r * math.sin(angle)
	table.insert(beams, {
		name = "spike" .. i,
		texture = "streak_slash",
		colors = HOT,
		from = { x, GROUND + 13, z },
		to = { x, GROUND - 0.2, z },
		width = { 1.4, 1.4 },
		delay = FIRST + (i - 1) * STEP + JITTER[i],
		life = 0.35,
		transparency = { { 0, 0 }, { 0.5, 0 }, { 1, 1 } },
		face = true,
		glow = 3,
		slide = { 0, 22, 0 },
		fall = FALL,
		land = "strike",
	})
end
local LAST = FIRST + (#RADII - 1) * STEP + FALL

return {
	id = "skill.cghow_lightning_strikes",
	name = "Lightning Strikes",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "lightning", "storm", "thunder", "strikes", "aoe", "area", "sky", "orange", "blue" },
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { first = FIRST + FALL, impact = LAST, peak = LAST },
	beams = beams,
	pieces = {
		{
			-- where each spike strikes: the mark of white core and blue, magenta and gold forks
			name = "strike",
			texture = "cg_strike_ground",
			color = { { 0, { 255, 255, 255 } }, { 1, { 255, 255, 255 } } },
			onLand = true,
			flat = true,
			count = 1,
			life = { 0.9, 0.9 },
			size = { { 0, 2 }, { 0.1, 5 }, { 1, 5.4 } },
			transparency = { { 0, 0 }, { 0.5, 0.2 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- ... a burst of light ...
			name = "burst",
			texture = "flare_burst",
			color = VOLT,
			onLand = true,
			count = 1,
			life = { 0.2, 0.2 },
			size = { { 0, 2 }, { 1, 5 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2.5,
			zOffset = 1,
		},
		{
			-- ... blue, purple and red sparks thrown up ...
			name = "sparks",
			texture = "ember_streak",
			color = VOLT,
			onLand = true,
			orientation = "VelocityParallel",
			count = 9,
			life = { 0.25, 0.5 },
			size = { { 0, 0.5 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 10, 18 },
			spread = { 60, 60 },
			direction = "Top",
			drag = 2,
			accel = { 0, -20, 0 },
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- ... and smoke drifting off the scorched floor
			name = "smoke",
			texture = "smoke_cloud_soft",
			color = { { 0, { 120, 110, 140 } }, { 1, { 60, 55, 70 } } },
			onLand = true,
			count = 2,
			life = { 0.9, 1.3 },
			size = { { 0, 1.5 }, { 1, 3.5 } },
			transparency = { { 0, 0.55 }, { 1, 1 } },
			speed = { 1, 2.5 },
			spread = { 30, 30 },
			direction = "Top",
			rotation = { -180, 180 },
			rotSpeed = { -30, 30 },
			lightEmission = 0,
			lightInfluence = 0.5,
			secondary = true,
		},
		{
			-- a dark glow of the storm over the area while it strikes
			name = "shade",
			texture = "glow_soft",
			color = { { 0, { 120, 140, 255 } }, { 1, { 170, 90, 255 } } },
			at = "ground",
			flat = true,
			count = 1,
			life = { LAST + 0.6, LAST + 0.6 },
			size = { { 0, 6 }, { 0.15, 16 }, { 1, 16 } },
			transparency = { { 0, 1 }, { 0.15, 0.7 }, { 0.8, 0.75 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1,
			secondary = true,
		},
	},
	light = {
		color = { 170, 170, 255 },
		range = 22,
		keys = {
			{ 0, 0 },
			{ FIRST + FALL, 5 },
			{ FIRST + FALL + 0.1, 1.5 },
			{ LAST - 0.02, 2 },
			{ LAST, 6 },
			{ LAST + 0.6, 0 },
		},
	},
	source = {
		from = "CGHOW, Lightning Strikes (youtube.com/watch?v=_2G_FpRoa4U), rebuilt 2026-11-15",
		art = "a ChatGPT picture drawn for the library (cg_strike_ground); free Creator Store pack textures (streak_slash, flare_burst, ember_streak, smoke_cloud_soft, glow_soft)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target (the middle of the storm, an area of about 7 studs round it): seven spikes strike one after another, the last at markers.impact.",
}
