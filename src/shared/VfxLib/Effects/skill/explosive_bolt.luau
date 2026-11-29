-- Explosive Bolt: a crossbow bolt with a charge of black powder at its head (crossbow skills, 2026-11-09: "Bạo Nỏ"),
-- a delayed blast on one spot. The bolt (EffectCraft's `bolt_steel`) flies and thuds into the foe and STICKS, its tail
-- standing out toward the shooter; a fuse fizzles at it for half a second, spitting sparks, glowing. Then the powder
-- goes off: a white flash, a fireball blooming to smoke (the packs' explosion redrawn sharp), a rough shockwave on the
-- ground, hot sparks and debris flung out, a column of grey smoke left rising; at lv3 two smaller blasts follow round
-- it (a cluster charge). Played at the foe with opts.from = the crossbow. Its level is the variant: lv1 a small blast,
-- lv2 the full one, lv3 (the default) and the cluster.
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 255, 235, 200 } } }
local HOT = { { 0, { 255, 250, 220 } }, { 0.4, { 255, 200, 90 } }, { 1, { 255, 110, 30 } } }
local DUST = { { 0, { 210, 195, 170 } }, { 1, { 155, 140, 115 } } }
local SMOKE = { { 0, { 175, 168, 160 } }, { 1, { 110, 106, 100 } } }
local FLIGHT = 0.2
local FUSE = 0.5 -- (after the bolt sticks: the blast)
local CHEST = 2.6
local STAGE = 0.15 -- (seconds of each quarter of the fireball)

-- the bolt left sticking in the foe, its tail toward the shooter
local STUCK = {
	name = "stuck",
	texture = "bolt_steel",
	colors = { { 255, 255, 255 }, { 255, 255, 255 } },
	along = 1,
	from = { 0, CHEST + 0.2, 2.2 },
	to = { 0, CHEST, 0.3 },
	face = true,
	width = { 0.9, 0.9 },
	life = FUSE + 0.03,
	transparency = { { 0, 0 }, { 1, 0 } },
	glow = 0,
	zOffset = 1,
}

local function pieces(n)
	local big = if n == 1 then 0.75 else 1
	local out = {
		{
			-- the fuse fizzling at the bolt's tail, spitting sparks ...
			name = "fuse",
			texture = "spark_dot",
			color = HOT,
			along = 1,
			offset = { 0, CHEST + 0.2, 1.9 },
			orientation = "VelocityParallel",
			life = { 0.15, 0.3 },
			size = { { 0, 0.3 }, { 1, 0.05 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 4, 8 },
			spread = { 180, 180 },
			squash = { { 0, -0.6 }, { 1, -0.4 } },
			accel = { 0, -20, 0 },
			lightEmission = 1,
			brightness = 3,
			locked = false,
			stream = { from = 0, to = FUSE, rate = { 50, 70 }, ease = "in" },
		},
		{
			-- ... and glowing
			name = "glow",
			texture = "glow_soft",
			color = { { 0, { 255, 200, 110 } }, { 1, { 255, 140, 50 } } },
			along = 1,
			offset = { 0, CHEST + 0.2, 1.9 },
			count = 1,
			life = { FUSE, FUSE },
			size = { { 0, 0.8 }, { 0.8, 1.6 }, { 1, 2.4 } },
			transparency = { { 0, 0.4 }, { 1, 0.1 } },
			lightEmission = 1,
			brightness = 2,
			zOffset = 2,
		},
		{
			-- the blast: a white flash ...
			name = "flash",
			texture = "impact_burst",
			color = WHITE,
			at = "body",
			count = 1,
			delay = FUSE,
			life = { 0.25, 0.25 },
			size = { { 0, 6 * big }, { 1, 10 * big } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 3,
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
			delay = FUSE,
			life = { 0.45, 0.45 },
			size = { { 0, 3 }, { 1, 15 * big } },
			transparency = { { 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- ... hot sparks flung out ...
			name = "sparks",
			texture = "spark_dot",
			color = HOT,
			at = "body",
			orientation = "VelocityParallel",
			count = 30,
			delay = FUSE,
			life = { 0.4, 0.8 },
			size = { { 0, 0.5 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 20, 34 },
			spread = { 180, 180 },
			squash = { { 0, -1 }, { 1, -0.6 } },
			drag = 2,
			accel = { 0, -30, 0 },
			lightEmission = 1,
			brightness = 3,
			locked = false,
		},
		{
			-- ... debris thrown up, falling back ...
			name = "debris",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			at = "feet",
			box = { 0.6, 0, 0.6 },
			count = 12,
			delay = FUSE,
			life = { 0.7, 1 },
			size = { { 0, 0.45 }, { 1, 0.3 } },
			speed = { 14, 22 },
			spread = { 50, 50 },
			direction = "Top",
			accel = { 0, -50, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -400, 400 },
			lightEmission = 0,
			locked = false,
		},
		{
			-- ... and grey smoke left rising
			name = "smoke",
			-- (round puffs: smoke_billow is a long streak and stood across the screen as a shaft of light)
			texture = "smoke_cloud_soft",
			color = SMOKE,
			at = "body",
			box = { 0.5, 0.3, 0.5 },
			count = 7,
			delay = FUSE + 0.15,
			life = { 1.2, 1.6 },
			size = { { 0, 3.5 }, { 1, 8 } },
			transparency = { { 0, 0.2 }, { 0.6, 0.5 }, { 1, 1 } },
			speed = { 1, 3 },
			spread = { 30, 30 },
			direction = "Top",
			drag = 1,
			rotation = { -180, 180 },
			rotSpeed = { -30, 30 },
			-- (this picture shows only lit: at 0 it was not seen at all, as in the other skills that wear it)
			lightEmission = 0.5,
			brightness = 1,
			zOffset = -1,
			secondary = true,
		},
	}
	-- the fireball blooming to smoke: the packs' explosion redrawn sharp (Phoenix Strike's), its 16 frames over four
	-- 2 x 2 sheets played one after another (the pack's own sheet was blocky this big)
	for k = 1, 4 do
		table.insert(out, {
			name = "blast" .. k,
			texture = "explosion_sharp_" .. k,
			color = { { 255, 255, 255 } },
			at = "body",
			count = 1,
			delay = FUSE + (k - 1) * STAGE,
			life = { STAGE, STAGE },
			size = { { 0, (5 + (k - 1) * 1.5) * big }, { 1, (5 + k * 1.5) * big } },
			transparency = if k < 4 then { { 0, 0 }, { 1, 0 } } else { { 0, 0.1 }, { 1, 0.7 } },
			flipbook = { layout = "Grid2x2", mode = "OneShot" },
			lightEmission = 0.35,
			brightness = 1.3,
			zOffset = 1,
		})
	end
	if n == 3 then
		table.insert(out, {
			-- the cluster: two smaller balls of fire going off round it
			name = "cluster",
			texture = "explosion_sharp_2",
			color = { { 255, 255, 255 } },
			at = "feet",
			box = { 1.6, 0.2, 1.6 },
			life = { 0.3, 0.3 },
			size = { { 0, 3 }, { 1, 5.5 } },
			transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid2x2", mode = "OneShot" },
			lightEmission = 0.35,
			brightness = 1.4,
			bursts = { { FUSE + 0.14, 1 }, { FUSE + 0.26, 1 } },
		})
	end
	return out
end

local function level(n)
	-- (peak: the fireball at its fullest, in its second sheet; earlier the white flash hid it)
	return { pieces = pieces(n), markers = { stick = FLIGHT, impact = FLIGHT + FUSE, peak = FLIGHT + FUSE + 0.25 } }
end

local LV3 = level(3)

return {
	id = "skill.explosive_bolt",
	name = "Explosive Bolt",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "crossbow", "bolt", "explosive", "powder", "fire", "projectile", "ranged", "aoe", "skill" },
	blend = "additive",
	tintable = false,
	markers = LV3.markers,
	projectile = {
		seconds = FLIGHT,
		arc = 0,
		head = {
			texture = "bolt_steel",
			length = 2.2,
			width = 0.9,
			color = { { 255, 255, 255 } },
			glow = 0,
			zOffset = 1,
		},
		trail = {
			texture = "streak_mist",
			colors = { { 240, 245, 255 }, { 200, 215, 235 } },
			width = 1,
			life = 0.3,
			glow = 1.3,
		},
	},
	beams = { STUCK },
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 255, 190, 110 },
		range = 18,
		-- (a strong light washed the foe and the fireball white: kept low, the fireball is the light)
		keys = { { 0, 0.5 }, { FUSE - 0.05, 1 }, { FUSE, 2.5 }, { FUSE + 0.6, 0 } },
	},
	source = {
		from = "the library (crossbow skills, 2026-11-09)",
		art = "EffectCraft (bolt_steel, impact_burst: textures/fx); free Creator Store pack textures (no scripts: streak_mist, spark_dot, glow_soft, ring_rough, rocks, smoke_cloud_soft); the packs' explosion redrawn sharp by ChatGPT (explosion_sharp_1-4)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the crossbow: the bolt sticks at markers.stick (0.2 s) and blows at markers.impact (0.7 s): damage in a ~6-stud circle there, a strong shake. Levels: lv1 a small blast, lv2 the full one, lv3 (default) two more round it. skill.draw_aim is its wind-up.",
}
