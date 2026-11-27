-- Heavy Bolt: a siege-crossbow bolt as long as a spear (crossbow skills, 2026-11-09: "Phá Thành Nỏ"), a line attack
-- that throws the foe back. The bolt (EffectCraft's `bolt_steel`, big) leaves with a boom of air and flies low and
-- heavy, a thick pale wake and a trail of vapour behind it. It hits like a ram: a big white pop, the ground under the
-- foe cracked, a rough shockwave on the ground, dust and rocks thrown on ahead in a cone, a gust; at lv2 the bolt
-- flies on out of the far side, at lv3 the cone of air is blown open behind the foe and the ground is gouged along the
-- path. Played at the foe with opts.from = the crossbow. Its level is the variant: lv1, lv2, lv3 (the default).
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 215, 230, 255 } } }
local AIR = { { 0, { 245, 250, 255 } }, { 1, { 200, 215, 235 } } }
local DUST = { { 0, { 210, 195, 170 } }, { 1, { 155, 140, 115 } } }
local FLIGHT = 0.28
local CHEST = 2.6

local function beams(n)
	local out: { any } = {}
	if n >= 2 then
		table.insert(out, {
			-- the bolt flying on out of the far side
			name = "exit",
			texture = "bolt_steel",
			colors = { { 255, 255, 255 }, { 255, 255, 255 } },
			along = 1,
			from = { 0, CHEST, 2.7 },
			to = { 0, CHEST, -2.7 },
			face = true,
			width = { 1.6, 1.6 },
			life = 0.2,
			roll = { to = 1.5, seconds = 0.2 },
			transparency = { { 0, 0 }, { 0.6, 0 }, { 1, 1 } },
			glow = 0,
			zOffset = 1,
		})
	end
	if n == 3 then
		-- the ground gouged along the path by the wind of it
		table.insert(out, {
			name = "gouge",
			texture = "crack_slit",
			colors = { { 255, 255, 255 }, { 255, 255, 255 } },
			along = { 0.35, 1 },
			from = { 0, 0.05, 0 },
			to = { 0, 0.05, 0 },
			flat = true,
			width = { 0.6, 1.6 },
			life = 1.3,
			transparency = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
			grow = { { 0, 0.3 }, { 0.1, 1 }, { 1, 1 } },
			glow = 0,
		})
	end
	return out
end

local function pieces(n)
	local big = if n == 1 then 0.8 else 1
	local out = {
		{
			-- the loose: a boom of air at the crossbow (timed from the cast)
			name = "boom",
			texture = "impact_burst",
			color = WHITE,
			caster = { 0, 0, -2 },
			cast = true,
			count = 1,
			life = { 0.25, 0.25 },
			size = { { 0, 2.5 }, { 1, 5 } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 2,
		},
		{
			-- the hit: a big white pop ...
			name = "pop",
			texture = "impact_burst",
			color = WHITE,
			at = "body",
			count = 1,
			life = { 0.35, 0.35 },
			size = { { 0, 6 * big }, { 1, 11 * big } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 3,
		},
		{
			-- ... the ground cracked under the foe ...
			name = "crack",
			texture = "crack_ground",
			color = { { 255, 255, 255 } },
			at = "ground",
			offset = { 0, 0.05, 0 },
			flat = true,
			count = 1,
			life = { 1.3, 1.3 },
			size = { { 0, 3 }, { 0.06, 6.5 * big }, { 1, 6.8 * big } },
			transparency = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- ... a rough shockwave on the ground ...
			name = "shock",
			texture = "ring_rough",
			color = DUST,
			at = "ground",
			offset = { 0, 0.15, 0 },
			flat = true,
			count = 1,
			life = { 0.45, 0.45 },
			size = { { 0, 3 }, { 1, 13 * big } },
			transparency = { { 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- ... dust thrown on ahead in a cone ...
			name = "dust",
			texture = "dust_kick_flip",
			color = DUST,
			along = 1,
			offset = { 0, 0.4, -1 },
			count = if n == 1 then 8 else 12,
			life = { 0.6, 0.9 },
			size = { { 0, 1.6 }, { 1, 4 } },
			transparency = { { 0, 0.25 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 35, 25 },
			direction = "Front",
			drag = 3,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			locked = false,
		},
		{
			-- ... rocks with it ...
			name = "rocks",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			along = 1,
			offset = { 0, 0.5, -0.5 },
			count = 10,
			life = { 0.6, 0.9 },
			size = { { 0, 0.45 }, { 1, 0.3 } },
			speed = { 14, 22 },
			spread = { 30, 25 },
			direction = "Front",
			accel = { 0, -45, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -400, 400 },
			lightEmission = 0,
			locked = false,
			secondary = true,
		},
		{
			-- ... and a gust blown on through
			name = "gust",
			texture = "streaks_flat",
			color = AIR,
			along = 1,
			offset = { 0, CHEST, -1 },
			orientation = "VelocityParallel",
			count = 14,
			life = { 0.2, 0.35 },
			size = { { 0, 2.6 }, { 1, 1 } },
			transparency = { { 0, 0.2 }, { 1, 1 } },
			speed = { 30, 45 },
			spread = { 20, 20 },
			direction = "Front",
			drag = 4,
			lightEmission = 0.7,
			brightness = 1.4,
			locked = false,
		},
	}
	if n == 3 then
		table.insert(out, {
			-- the cone of air blown open behind the foe, standing across the line
			name = "cone",
			texture = "ring_rays",
			color = WHITE,
			along = 1,
			offset = { 0, CHEST, -3 },
			upright = true,
			count = 1,
			life = { 0.35, 0.35 },
			size = { { 0, 3 }, { 1, 10 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.5,
		})
	end
	return out
end

local function level(n)
	return { beams = beams(n), pieces = pieces(n) }
end

local LV3 = level(3)

return {
	id = "skill.heavy_bolt",
	name = "Heavy Bolt",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "crossbow", "ballista", "bolt", "knockback", "projectile", "ranged", "line", "dust", "skill" },
	blend = "additive",
	tintable = false,
	markers = { impact = FLIGHT, peak = FLIGHT + 0.06 },
	projectile = {
		seconds = FLIGHT,
		arc = 0,
		head = {
			texture = "bolt_steel",
			length = 5.4,
			width = 1.6,
			color = { { 255, 255, 255 } },
			glow = 0,
			zOffset = 1,
		},
		riders = {
			{
				-- a trail of vapour torn off behind the heavy bolt
				name = "vapour",
				texture = "smoke_cloud_soft",
				color = AIR,
				life = { 0.3, 0.5 },
				size = { { 0, 1.4 }, { 1, 3 } },
				transparency = { { 0, 0.45 }, { 1, 1 } },
				speed = { 0.3, 0.8 },
				spread = { 180, 180 },
				rotation = { -180, 180 },
				lightEmission = 0.6,
				brightness = 1,
				stream = { from = 0, to = FLIGHT, rate = { 60, 60 } },
			},
		},
		trail = {
			texture = "streak_mist",
			colors = { { 240, 245, 255 }, { 200, 215, 235 } },
			width = 2.6,
			life = 0.4,
			glow = 1.6,
		},
	},
	beams = LV3.beams,
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = { color = { 245, 240, 230 }, range = 14, keys = { { 0, 4 }, { 0.5, 0 } } },
	source = {
		from = "the library (crossbow skills, 2026-11-09)",
		art = "EffectCraft (bolt_steel, impact_burst: textures/fx); free Creator Store pack textures (no scripts: smoke_cloud_soft, streak_mist, crack_slit, crack_ground, ring_rough, dust_kick_flip, rocks, streaks_flat, ring_rays)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the crossbow as it is loosed: the bolt strikes at markers.impact (0.28 s); knock the foe back along the line there, a strong short shake. Levels: lv1, lv2 (the bolt flies on through), lv3 (default, the cone of air and the gouged ground). skill.draw_aim is its wind-up.",
}
