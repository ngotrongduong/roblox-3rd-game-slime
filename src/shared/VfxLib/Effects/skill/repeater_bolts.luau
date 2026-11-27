-- Repeater Bolts: a repeating crossbow emptied into one foe (crossbow skills, 2026-11-09: "Liên Nỏ"). Bolt after
-- bolt (EffectCraft's `bolt_steel`: dark wood, iron vanes, a broad steel head) leaves the crossbow with a snap of air,
-- flies flat and fast, a short pale streak behind it, and thuds into the foe a little off the last: a small white pop
-- and a few hot sparks off the steel each time. Played at the foe with opts.from = the crossbow. Its level is the
-- variant: lv1 four bolts, lv2 six, lv3 (the default) eight.
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 215, 230, 255 } } }
local AIR = { { 0, { 245, 250, 255 } }, { 1, { 200, 215, 235 } } }
local HOT = { { 0, { 255, 250, 220 } }, { 0.4, { 255, 200, 90 } }, { 1, { 255, 110, 30 } } }
local STEP = 0.09 -- (seconds between bolts)
local FLIGHT = 0.16
-- (where each bolt strikes, studs off the foe's middle: spread round, never twice on one side)
local AIMS = {
	{ 0.2, 0.4, 0 },
	{ -0.4, -0.2, 0 },
	{ 0.4, -0.5, 0 },
	{ -0.2, 0.7, 0 },
	{ 0.5, 0.2, 0 },
	{ -0.5, 0.3, 0 },
	{ 0.1, -0.6, 0 },
	{ 0, 0.1, 0 },
}

local function bolts(count)
	local out: { any } = {}
	for i = 1, count do
		table.insert(out, {
			name = "bolt" .. i,
			texture = "bolt_steel",
			colors = { { 255, 255, 255 }, { 255, 255, 255 } },
			caster = true,
			-- (from the vanes to the head, lying in the crossbow's groove)
			from = { 0, 0, 0.4 },
			to = { 0, 0, -1.8 },
			width = { 0.8, 0.8 },
			delay = (i - 1) * STEP,
			life = 0.02 + FLIGHT,
			transparency = { { 0, 0 }, { 1, 0 } },
			face = true,
			glow = 0,
			zOffset = 1,
			strike = {
				at = 0.02,
				seconds = FLIGHT,
				bend = { 0, 0.3, 0 },
				aim = AIMS[i],
				trail = {
					texture = "streak_mist",
					colors = { { 240, 245, 255 }, { 200, 215, 235 } },
					width = 0.7,
					life = 0.18,
					glow = 1.3,
				},
			},
			land = "thud",
		})
	end
	return out
end

local function times(count, offset, n)
	local out: { any } = {}
	for i = 1, count do
		table.insert(out, { (i - 1) * STEP + offset, n })
	end
	return out
end

local function level(count)
	local last = (count - 1) * STEP + 0.02 + FLIGHT
	return {
		beams = bolts(count),
		pieces = {
			{
				-- a snap of air at the crossbow with every bolt
				name = "snap",
				texture = "streak_lens",
				color = AIR,
				caster = { 0, 0, -1.6 },
				orientation = "VelocityParallel",
				rotation = { 90, 90 }, -- (streak_lens is drawn upright: turned along its flight; lesson 363)
				life = { 0.1, 0.16 },
				size = { { 0, 1.4 }, { 1, 0.5 } },
				transparency = { { 0, 0.2 }, { 1, 1 } },
				speed = { 6, 10 },
				spread = { 20, 20 },
				direction = "Front",
				lightEmission = 0.8,
				brightness = 1.5,
				bursts = times(count, 0.02, 3),
			},
			{
				-- where each bolt thuds in: a small white pop ...
				name = "thud",
				texture = "impact_burst",
				color = WHITE,
				onLand = true,
				count = 1,
				life = { 0.18, 0.18 },
				size = { { 0, 1.8 }, { 1, 3.4 } },
				speed = { 0.01, 0.01 },
				flipbook = { layout = "Grid4x4", mode = "OneShot" },
				lightEmission = 1,
				brightness = 1.6,
				zOffset = 2,
			},
			{
				-- ... and a few hot sparks off the steel
				name = "sparks",
				texture = "spark_dot",
				color = HOT,
				at = "body",
				orientation = "VelocityParallel",
				life = { 0.2, 0.4 },
				size = { { 0, 0.4 }, { 1, 0.1 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				speed = { 12, 20 },
				spread = { 180, 180 },
				squash = { { 0, -0.8 }, { 1, -0.6 } },
				drag = 3,
				accel = { 0, -24, 0 },
				lightEmission = 1,
				brightness = 3,
				locked = false,
				bursts = times(count, 0.02 + FLIGHT, 6),
			},
		},
		markers = { impact = 0.02 + FLIGHT, last = last, peak = last - STEP * 0.5 },
	}
end

local LV3 = level(8)

return {
	id = "skill.repeater_bolts",
	name = "Repeater Bolts",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "crossbow", "bolts", "rapid", "volley", "projectile", "ranged", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = LV3.markers,
	beams = LV3.beams,
	pieces = LV3.pieces,
	variants = { lv1 = level(4), lv2 = level(6), lv3 = {} },
	defaultVariant = "lv3",
	source = {
		from = "the library (crossbow skills, 2026-11-09)",
		art = "EffectCraft (bolt_steel, impact_burst: textures/fx); free Creator Store pack textures (no scripts: streak_mist, streak_lens, spark_dot)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the crossbow: a bolt every 0.09 s, the first strikes at markers.impact (0.18 s), the last at markers.last (0.81 s at lv3); a small hit each. Levels: lv1 four bolts, lv2 six, lv3 (default) eight. skill.draw_aim is its wind-up.",
}
