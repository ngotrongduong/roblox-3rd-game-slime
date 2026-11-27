-- Bat Swarm: a summoning skill (2026-11-09, the owner's "summoning, triệu tập quái vật các loại để hỗ trợ tấn công":
-- "Huyết Dơi"), a swarm called to attack. A blood-red circle opens behind the caster's head and bats pour out of it;
-- the swarm streams through the air at the foe, a crimson haze and a trail of bats behind it, and swirls round them,
-- biting again and again (the owner's bite marks), blood-red sparks flung off; at lv3 a blood circle spreads under
-- the foe. Then the bats scatter. Played at the foe with opts.from = the caster. Its level is the variant: lv1 a small
-- swarm and two bites, lv2 three, lv3 (the default) four and the circle.
local BLOOD = { { 0, { 255, 120, 130 } }, { 1, { 190, 20, 40 } } }
-- (the bats themselves dark, barely lit: added and bright they read as pink paper cut-outs against the sky)
local BAT = { { 0, { 150, 20, 35 } }, { 1, { 80, 8, 18 } } }
local HAZE = { { 0, { 200, 40, 60 } }, { 1, { 110, 10, 25 } } }
local PORTAL = { 0, 5.5, 1.4 } -- (the circle behind the caster's head, their frame)
local WAIT = 0.4 -- (the circle opens; then the swarm leaves)
local FLIGHT = 0.6
local SWIRL = 1.4 -- (seconds the swarm swirls round the foe)
local LEVELS = { lv1 = { 14, 2 }, lv2 = { 20, 3 }, lv3 = { 26, 4 } }
-- (the pack's bats are drawn lying on their side: -90 stands them head up; their own 2 x 2 wingbeat)
local BATS = { layout = "Grid2x2", mode = "Loop", fps = { 24, 24 } }

local function pieces(swarm, bites, circle)
	local out = {
		{
			-- the blood-red circle opening behind the caster's head (timed from the cast) ...
			name = "portal",
			texture = "floor_blood",
			color = BLOOD,
			caster = PORTAL,
			upright = true,
			cast = true,
			count = 1,
			life = { WAIT + FLIGHT, WAIT + FLIGHT },
			size = { { 0, 0 }, { 0.3, 5 }, { 0.8, 5 }, { 1, 0 } },
			transparency = { { 0, 0.5 }, { 0.3, 0.2 }, { 0.8, 0.3 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { 60, 60 },
			lightEmission = 1,
			brightness = 1.4,
		},
		{
			-- ... bats pouring out of it toward the foe
			name = "pour",
			texture = "bats_flip",
			color = BAT,
			caster = PORTAL,
			cast = true,
			life = { 0.6, 0.9 },
			size = { { 0, 0.8 }, { 0.2, 1.6 }, { 1, 1.4 } },
			transparency = { { 0, 1 }, { 0.15, 0 }, { 0.8, 0 }, { 1, 1 } },
			speed = { 9, 14 },
			spread = { 35, 25 },
			direction = "Front",
			rotation = { -105, -75 },
			flipbook = BATS,
			lightEmission = 0.25,
			brightness = 1,
			locked = false,
			stream = { from = 0.15, to = WAIT + FLIGHT * 0.5, rate = { 30, 30 } },
		},
		{
			-- the swarm swirling round the foe
			name = "swirl",
			texture = "bats_flip",
			color = BAT,
			at = "body",
			box = { 2, 1.4, 2 },
			spin = 0.8,
			count = swarm,
			life = { SWIRL - 0.3, SWIRL },
			size = { { 0, 0.8 }, { 0.1, 1.8 }, { 1, 1.5 } },
			transparency = { { 0, 1 }, { 0.08, 0 }, { 0.85, 0 }, { 1, 1 } },
			speed = { 0.5, 1.5 },
			spread = { 180, 180 },
			rotation = { -105, -75 },
			flipbook = BATS,
			lightEmission = 0.25,
			brightness = 1,
			locked = true,
		},
		{
			-- they bite again and again (the owner's bite marks, as drawn)
			name = "bites",
			texture = "biteMarks",
			role = "keep",
			at = "body",
			box = { 0.6, 0.6, 0.3 },
			life = { 0.3, 0.3 },
			size = { { 0, 1.8 }, { 0.3, 3 }, { 1, 3.2 } },
			transparency = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } },
			rotation = { -40, 40 },
			lightEmission = 1,
			brightness = 1.3,
			zOffset = 3,
			bursts = (function()
				local list: { any } = {}
				for k = 1, bites do
					table.insert(list, { 0.05 + (k - 1) * 0.3, 1 })
				end
				return list
			end)(),
		},
		{
			-- blood-red sparks flung off at each bite
			name = "sparks",
			texture = "spark_dot",
			color = BLOOD,
			at = "body",
			orientation = "VelocityParallel",
			life = { 0.25, 0.45 },
			size = { { 0, 0.35 }, { 1, 0.08 } },
			speed = { 10, 18 },
			spread = { 180, 180 },
			squash = { { 0, -1 }, { 1, -0.6 } },
			drag = 2,
			accel = { 0, -25, 0 },
			lightEmission = 1,
			brightness = 2.5,
			locked = false,
			bursts = (function()
				local list: { any } = {}
				for k = 1, bites do
					table.insert(list, { 0.05 + (k - 1) * 0.3, 8 })
				end
				return list
			end)(),
		},
		{
			-- then the bats scatter
			name = "scatter",
			texture = "bats_flip",
			color = BAT,
			at = "body",
			count = math.floor(swarm * 0.6),
			delay = SWIRL - 0.2,
			life = { 0.7, 1 },
			size = { { 0, 1.6 }, { 1, 1.1 } },
			transparency = { { 0, 0 }, { 0.7, 0 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 180, 60 },
			direction = "Top",
			drag = 1,
			rotation = { -105, -75 },
			flipbook = BATS,
			lightEmission = 0.25,
			brightness = 1,
			locked = false,
		},
	}
	if circle then
		table.insert(out, {
			-- a blood circle spreading under the foe
			name = "circle",
			texture = "floor_blood",
			color = BLOOD,
			at = "ground",
			offset = { 0, 0.1, 0 },
			flat = true,
			count = 1,
			life = { SWIRL + 0.2, SWIRL + 0.2 },
			size = { { 0, 2 }, { 0.15, 8 }, { 1, 8.5 } },
			transparency = { { 0, 1 }, { 0.15, 0.25 }, { 0.8, 0.4 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { 40, 40 },
			lightEmission = 1,
			brightness = 1.3,
		})
	end
	return out
end

local variants = {}
for name, level in LEVELS do
	variants[name] = {
		pieces = pieces(level[1], level[2], name == "lv3"),
		markers = {
			leave = WAIT,
			impact = WAIT + FLIGHT,
			last = WAIT + FLIGHT + 0.05 + (level[2] - 1) * 0.3,
			peak = WAIT + FLIGHT + 0.35,
		},
	}
end

return {
	id = "skill.bat_swarm",
	name = "Bat Swarm",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "summon", "summoning", "swarm", "bats", "blood", "crimson", "dark", "projectile", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = variants.lv3.markers,
	projectile = {
		-- (the swarm's heart: a knot of bats flying at the foe)
		texture = "bats_flip",
		color = BAT,
		size = { { 0, 1.5 }, { 0.2, 2.8 }, { 1, 2.8 } },
		rotation = { -90, -90 },
		flipbook = BATS,
		lightEmission = 0.25,
		brightness = 1,
		zOffset = 1,
		wait = WAIT,
		seconds = FLIGHT,
		arc = 1.5,
		riders = {
			{
				-- a trail of bats left flapping behind it
				name = "trail_bats",
				texture = "bats_flip",
				color = BAT,
				life = { 0.4, 0.7 },
				size = { { 0, 1.1 }, { 1, 1.4 } },
				transparency = { { 0, 0 }, { 0.7, 0 }, { 1, 1 } },
				speed = { 1.5, 4 },
				spread = { 180, 180 },
				rotation = { -105, -75 },
				flipbook = BATS,
				lightEmission = 0.25,
				brightness = 1,
				stream = { from = 0, to = FLIGHT, rate = { 45, 45 } },
			},
			{
				-- ... and a crimson haze
				name = "haze",
				texture = "smoke_cloud_soft",
				color = HAZE,
				life = { 0.35, 0.5 },
				size = { { 0, 1.8 }, { 1, 3 } },
				transparency = { { 0, 0.55 }, { 1, 1 } },
				speed = { 0.3, 1 },
				spread = { 180, 180 },
				rotation = { -180, 180 },
				lightEmission = 0.6,
				brightness = 1,
				stream = { from = 0, to = FLIGHT, rate = { 35, 35 } },
			},
		},
		trail = {
			texture = "streak_mist",
			colors = { { 255, 120, 130 }, { 170, 20, 40 } },
			width = 1.6,
			life = 0.35,
			glow = 1.2,
		},
	},
	pieces = variants.lv3.pieces,
	variants = { lv1 = variants.lv1, lv2 = variants.lv2, lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 255, 70, 90 },
		range = 12,
		keys = { { 0, 0 }, { 0.05, 1.8 }, { SWIRL, 1 }, { SWIRL + 0.3, 0 } },
	},
	source = {
		from = "the library (summoning skills, 2026-11-09)",
		art = "ChatGPT pictures drawn for the library (floor_blood); the owner's bite marks; free Creator Store pack textures (no scripts: bats_flip, smoke_cloud_soft, spark_dot, streak_mist)",
		licence = "ChatGPT output and the owner's art; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the caster: the swarm leaves at markers.leave (0.4 s), reaches the foe at markers.impact (1.0 s) and bites every 0.3 s to markers.last: a small hit each (lifesteal fits). Levels: lv1 two bites, lv2 three, lv3 (default) four and the blood circle. skill.summon_call is its wind-up.",
}
