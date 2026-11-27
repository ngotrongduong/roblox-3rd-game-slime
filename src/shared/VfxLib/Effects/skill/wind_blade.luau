-- Wind Blade: a sword swung so hard its cut flies off as a blade of air (physical skills, 2026-11-09: "Phong Nhận"),
-- melee turned ranged. A pale crescent of cutting wind leaves the attacker's swing and flies low and fast to the foe,
-- bowed toward it, a wake of air behind it, thin streaks of wind and dust torn off the ground under it all along the
-- way. It cuts through the foe: a thin bright scar across them, a white pop, a gust blown on past and dust kicked
-- up. Played at the foe with opts.from = the attacker. Its level is the variant: lv1 one level blade, lv2 two (the
-- second tilted), lv3 (the default) three: a level blade and a crossed pair.
local PALE = { { 200, 220, 240 }, { 235, 245, 255 }, { 255, 255, 255 } }
local WAKE = { { 190, 210, 235 }, { 235, 245, 255 } }
local AIR = { { 0, { 245, 250, 255 } }, { 1, { 200, 215, 235 } } }
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 215, 230, 255 } } }
local DUST = { { 0, { 210, 195, 170 } }, { 1, { 155, 140, 115 } } }
local FLY = 0.38
local CHEST = 3

-- a blade of air: `tilt` studs of rise from its left tip to its right, flying from `delay`
local function blade(name, tilt, delay, wide)
	local half = 2.6
	return {
		{
			name = name,
			texture = "slash_steel",
			colors = PALE,
			along = 0.06,
			from = { -half, CHEST - tilt / 2, 0 },
			to = { half, CHEST + tilt / 2, 0 },
			bulge = { 0, 0, -1.8 },
			width = { wide, wide },
			delay = delay,
			life = FLY + 0.12,
			roll = { to = 1, seconds = FLY },
			transparency = { { 0, 0.3 }, { 0.1, 0 }, { 0.8, 0 }, { 1, 1 } },
			grow = { { 0, 0.4 }, { 0.15, 1 }, { 0.8, 1.05 }, { 1, 1.3 } },
			edge = { 0.4, 0.4 },
			segments = 14,
			glow = 2,
			zOffset = 1,
		},
		{
			name = name .. "_wake",
			texture = "streak_mist",
			colors = WAKE,
			along = 0.03,
			from = { -half - 0.3, CHEST - tilt / 2, 0.8 },
			to = { half + 0.3, CHEST + tilt / 2, 0.8 },
			bulge = { 0, 0, -1.8 },
			width = { wide * 1.5, wide * 1.5 },
			delay = delay + 0.02,
			life = FLY + 0.12,
			roll = { to = 0.97, seconds = FLY },
			transparency = { { 0, 0.6 }, { 0.15, 0.45 }, { 0.8, 0.5 }, { 1, 1 } },
			edge = { 0.5, 0.5 },
			segments = 14,
			glow = 1.1,
		},
	}
end

-- the scar it leaves across the foe as it cuts through
local function scar(name, tilt, at)
	return {
		name = name,
		texture = "streak_slash",
		colors = { { 255, 255, 255 }, { 255, 255, 255 } },
		along = 1,
		from = { -2.4, CHEST - tilt / 2, 0 },
		to = { 2.4, CHEST + tilt / 2, 0 },
		face = true,
		width = { 0.35, 0.35 },
		delay = at,
		life = 0.3,
		transparency = { { 0, 0 }, { 0.5, 0 }, { 1, 1 } },
		grow = { { 0, 0.5 }, { 0.15, 1 }, { 0.7, 1 }, { 1, 3 } },
		glow = 3,
		zOffset = 2,
	}
end

local function level(n)
	local blades = if n == 1
		then { { 0, 0 } }
		elseif n == 2 then { { 0, 0 }, { 2.4, 0.08 } }
		else { { 0, 0 }, { 2.4, 0.07 }, { -2.4, 0.14 } }
	local beams: { any } = {}
	for index, spec in blades do
		for _, beam in blade("blade" .. index, spec[1], spec[2], if index == 1 then 2.2 else 1.8) do
			table.insert(beams, beam)
		end
		table.insert(beams, scar("scar" .. index, spec[1], spec[2] + FLY))
	end
	local last = blades[#blades][2] + FLY
	local hits: { any } = {}
	for _, spec in blades do
		table.insert(hits, { spec[2] + FLY, 1 })
	end
	local sparks: { any } = {}
	for _, spec in blades do
		table.insert(sparks, { spec[2] + FLY, 10 })
	end
	local pieces = {
		{
			-- thin streaks of wind shed off the blade as it flies
			name = "streaks",
			texture = "streaks_flat",
			color = AIR,
			ride = "blade1",
			offset = { 0, 0, 0.4 },
			box = { 1.6, 0.1, 0.1 },
			shape = "Box",
			orientation = "VelocityParallel",
			life = { 0.2, 0.3 },
			size = { { 0, 1.8 }, { 1, 0.8 } },
			transparency = { { 0, 0.3 }, { 1, 1 } },
			speed = { 1, 3 },
			spread = { 180, 180 },
			lightEmission = 0.7,
			brightness = 1.3,
			stream = { from = 0.02, to = FLY, rate = { 40, 40 } },
		},
		{
			-- dust torn off the ground under it all along the way
			name = "wake_dust",
			texture = "dust_kick_flip",
			color = DUST,
			ride = "blade1",
			offset = { 0, -CHEST + 0.2, 0.6 },
			box = { 1.2, 0, 0.1 },
			shape = "Box",
			direction = "Top",
			life = { 0.5, 0.7 },
			size = { { 0, 1 }, { 1, 2.6 } },
			transparency = { { 0, 0.35 }, { 1, 1 } },
			speed = { 2, 4 },
			spread = { 30, 30 },
			drag = 2,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			stream = { from = 0.04, to = FLY, rate = { 22, 22 } },
		},
		{
			-- it cuts through: a white pop ...
			name = "pop",
			texture = "impact_burst",
			color = WHITE,
			at = "body",
			life = { 0.25, 0.25 },
			size = { { 0, 4 }, { 1, 7 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 3,
			bursts = hits,
		},
		{
			-- ... a few sparks where the wind's edge bites ...
			name = "sparks",
			texture = "spark_dot",
			color = { { 0, { 255, 255, 255 } }, { 1, { 190, 215, 255 } } },
			at = "body",
			orientation = "VelocityParallel",
			life = { 0.2, 0.4 },
			size = { { 0, 0.4 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 14, 24 },
			spread = { 180, 180 },
			squash = { { 0, -0.8 }, { 1, -0.6 } },
			drag = 3,
			accel = { 0, -20, 0 },
			lightEmission = 1,
			brightness = 2.5,
			locked = false,
			bursts = sparks,
		},
		{
			-- ... a gust blown on past the foe ...
			name = "gust",
			texture = "streaks_flat",
			color = AIR,
			along = 1,
			offset = { 0, CHEST, -0.5 },
			orientation = "VelocityParallel",
			count = 12,
			delay = last,
			life = { 0.2, 0.35 },
			size = { { 0, 2.4 }, { 1, 1 } },
			transparency = { { 0, 0.2 }, { 1, 1 } },
			speed = { 30, 45 },
			spread = { 30, 30 },
			direction = "Front",
			drag = 4,
			lightEmission = 0.7,
			brightness = 1.4,
			locked = false,
			secondary = true,
		},
		{
			-- ... and dust kicked up round the foe's feet
			name = "kick",
			texture = "dust_kick_flip",
			color = DUST,
			at = "feet",
			shape = "Disc",
			shapeInOut = "Outward",
			radius = 1.5,
			count = 8,
			delay = FLY,
			life = { 0.5, 0.8 },
			size = { { 0, 1.4 }, { 1, 3.2 } },
			transparency = { { 0, 0.25 }, { 1, 1 } },
			speed = { 5, 9 },
			drag = 3,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			locked = false,
		},
	}
	return { beams = beams, pieces = pieces, markers = { launch = 0, impact = FLY, peak = FLY * 0.65 } }
end

local LV3 = level(3)

return {
	id = "skill.wind_blade",
	name = "Wind Blade",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "sword", "wind", "slash", "projectile", "ranged", "air", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = LV3.markers,
	beams = LV3.beams,
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = { color = { 225, 240, 255 }, range = 12, keys = { { 0, 0 }, { FLY, 3 }, { FLY + 0.5, 0 } } },
	source = {
		from = "the library (physical skills, 2026-11-09)",
		art = "EffectCraft (slash_steel, impact_burst: textures/fx); free Creator Store pack textures (no scripts: streak_mist, streak_slash, streaks_flat, dust_kick_flip, spark_dot)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the attacker as the swing ends: the blade of air flies and cuts through at markers.impact (0.38 s), each further blade 0.07 s later. Levels: lv1 one blade, lv2 two, lv3 (default) three. skill.battle_focus is its wind-up.",
}
