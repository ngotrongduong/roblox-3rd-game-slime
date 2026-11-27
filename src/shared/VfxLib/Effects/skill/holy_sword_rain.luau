-- Holy Sword Rain: the light skill of wave 1 (docs/vfx/plans/2026-11-08-skills-wave-1.md), an area attack played at
-- the target. First the warning: a holy rune circle of its own (ChatGPT: eight swords to a star, feathers, glyphs)
-- appears on the ground, turning, and a glow fills it from the middle out (where, and when). Then great swords of
-- light (ChatGPT) FALL from the sky at random spots of the circle, each leaning its own way, a burst of sparks where
-- each strikes; a giant one falls last into the middle (markers.strike, 2.4 s): a flash, a pillar of light, a
-- shockwave, feathers and sparks thrown up; the swords fade by 3.6 s. One tone: gold and white. Its wind-up is
-- skill.holy_charge on the caster.
-- Its level is the variant (the owner: "level 1 drops 5 swords, the top level all of them"): lv1 5 swords, lv2 6,
-- lv3 8, lv4 10, lv5 (the default) 12; the giant sword at every level.
local GOLD = { { 0, { 255, 248, 215 } }, { 1, { 255, 200, 90 } } }
local SWORD = { { 255, 250, 225 }, { 255, 215, 120 } }
local GROUND = -2.5
local FIRST = 1 -- (the first sword starts to fall; the last WINDOW after it)
local WINDOW = 1
local STRIKE = 2.4
local FADE = 3.6
local LENGTH = 9.8 -- (a sword, hilt to point: twice the first rain's, the owner's ask)
local LEVELS = { lv1 = 5, lv2 = 6, lv3 = 8, lv4 = 10, lv5 = 12 }

-- where the swords fall: spread over the WHOLE cast circle as if at random, not bunched round the target (the owner),
-- any first few spread too (a golden-angle turn each; radii even over the circle's area, 2.5 to 12 studs, shuffled),
-- each leaning a little its own way, and each a little off its beat. (The circle, a flat particle of size 15, spans
-- about 28 studs on the ground, measured from above in Studio: its rune ring sits at about 13.)
local RADII = { 10.9, 4.4, 9, 12, 6.7, 10.3, 2.5, 11.4, 8.2, 5.5, 9.7, 7.4 }
local LEANS = { 0.8, -0.6, 0.3, -0.9, 0.7, -0.2, -0.7, 0.5, -0.4, 0.9, -0.8, 0.2 }
local JITTER = { 0, 0.04, -0.03, 0.05, -0.02, 0.03, -0.04, 0.02, 0.05, -0.03, 0.01, 0 }

local function swords(count)
	local out: { any } = {}
	for i = 1, count do
		local angle = math.rad(90 + (i - 1) * 137.508)
		local x, z = RADII[i] * math.cos(angle), -RADII[i] * math.sin(angle)
		-- (leaning across its own radius, so the circle reads as a field of swords stuck in at random)
		local lx, lz = -math.sin(angle) * LEANS[i], -math.cos(angle) * LEANS[i]
		local top = { x + lx, GROUND + LENGTH - 0.6, z + lz }
		local point = { x, GROUND - 0.6, z }
		local d = { top[1] - point[1], top[2] - point[2], top[3] - point[3] }
		local n = math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
		local delay = FIRST + (i - 1) * WINDOW / (count - 1) + JITTER[i]
		table.insert(out, {
			name = "sword" .. i,
			texture = "light_sword",
			colors = SWORD,
			-- (from the hilt to the point: the picture is stored that way; the point into the ground, stuck)
			from = top,
			to = point,
			width = { 3.4, 3.4 },
			delay = delay,
			life = FADE - delay,
			transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
			face = true,
			glow = 2,
			-- (it falls along its own line, from 22 studs up it)
			slide = { d[1] / n * 22, d[2] / n * 22, d[3] / n * 22 },
			fall = 0.18,
			land = "strike",
		})
	end
	table.insert(out, {
		-- the last, giant sword into the middle
		name = "greatsword",
		texture = "light_sword",
		colors = SWORD,
		from = { 0, GROUND + 17.4, 0 },
		to = { 0, GROUND - 0.6, 0 },
		width = { 6, 6 },
		delay = STRIKE - 0.2,
		life = FADE - STRIKE + 0.4,
		transparency = { { 0, 0 }, { 0.75, 0 }, { 1, 1 } },
		face = true,
		glow = 2.5,
		zOffset = 1,
		slide = { 0, 30, 0 },
		fall = 0.2,
		land = "strike",
		landCount = 24,
	})
	table.insert(out, {
		-- the pillar of light up from the middle at the strike (shafts of light, a pack picture)
		name = "pillar",
		texture = "beam_light_shafts",
		colors = { { 255, 250, 230 }, { 255, 215, 120 } },
		from = { 0, GROUND, 0 },
		to = { 0, GROUND + 26, 0 },
		width = { 6, 2 },
		delay = STRIKE,
		life = 0.6,
		grow = { { 0, 0.3 }, { 0.15, 1.2 }, { 1, 0.2 } },
		transparency = { { 0, 0 }, { 0.4, 0.2 }, { 1, 1 } },
		edge = { 0, 0.6 },
		face = true,
		speed = 2,
		glow = 2,
	})
	return out
end

local variants = {}
for level, count in LEVELS do
	variants[level] = { beams = swords(count) }
end

return {
	id = "skill.holy_sword_rain",
	name = "Holy Sword Rain",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	blend = "additive",
	tintable = false,
	tags = { "holy", "light", "swords", "rain", "aoe", "telegraph", "levels", "skill", "gold", "white" },
	markers = { first = FIRST + 0.18, strike = STRIKE, peak = STRIKE + 0.2 },
	pieces = {
		{
			-- the warning: the holy circle on the ground, turning slowly, brightest at the strike
			name = "circle",
			texture = "floor_holy",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			life = { FADE, FADE },
			size = { { 0, 5 }, { 0.06, 15 }, { 1, 15 } },
			transparency = { { 0, 1 }, { 0.06, 0.25 }, { 0.6, 0.1 }, { 0.75, 0 }, { 0.85, 0.3 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { 14, 14 },
			lightEmission = 1,
			brightness = 1.6,
		},
		{
			-- ... and a glow filling it from the middle out, full at the strike (when)
			name = "fill",
			texture = "glow_soft",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			life = { STRIKE + 0.1, STRIKE + 0.1 },
			size = { { 0, 0 }, { 0.95, 15 }, { 1, 15 } },
			transparency = { { 0, 0.85 }, { 0.9, 0.55 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 1.5,
		},
		{
			-- where each sword strikes: a spray of gold sparks (born at its point as it lands)
			name = "strike",
			texture = "needle_soft",
			color = GOLD,
			onLand = true,
			count = 7,
			orientation = "VelocityParallel",
			life = { 0.3, 0.55 },
			size = { { 0, 0.6 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 8, 16 },
			spread = { 70, 70 },
			direction = "Top",
			drag = 3,
			accel = { 0, -10, 0 },
			squash = { { 0, -1 }, { 1, -0.5 } },
			lightEmission = 1,
			brightness = 4,
		},
		{
			-- the flash of the great strike (the owner's holy hit, as drawn)
			name = "flash",
			texture = "holyHit",
			role = "keep",
			at = "body",
			count = 1,
			delay = STRIKE,
			life = { 0.3, 0.3 },
			size = { { 0, 7 }, { 1, 11 } },
			transparency = { { 0, 0 }, { 0.5, 0.35 }, { 1, 1 } },
			rotation = { -15, 15 },
			lightEmission = 1,
			brightness = 1.2,
			zOffset = 2,
		},
		{
			-- ... a great four-point star of light over it
			name = "glint",
			texture = "star_flare_big",
			color = GOLD,
			at = "body",
			count = 1,
			delay = STRIKE,
			life = { 0.45, 0.45 },
			size = { { 0, 4 }, { 0.3, 13 }, { 1, 9 } },
			transparency = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
			rotation = { 0, 0 },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 3,
		},
		{
			-- the shockwave racing out past the swords (a ring of rays)
			name = "shock",
			texture = "ring_rays",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			delay = STRIKE,
			life = { 0.5, 0.5 },
			size = { { 0, 3 }, { 1, 22 } },
			transparency = { { 0, 0 }, { 0.6, 0.5 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- feathers of light thrown up, then drifting down
			name = "feathers",
			texture = "feather",
			color = { { 0, { 255, 252, 235 } }, { 1, { 255, 215, 130 } } },
			at = "waist",
			count = 18,
			delay = STRIKE,
			life = { 1.2, 1.8 },
			size = { { 0, 0 }, { 0.1, 0.7 }, { 1, 0.5 } },
			transparency = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 55, 55 },
			direction = "Top",
			drag = 3,
			drift = "fall",
			rotation = { -180, 180 },
			rotSpeed = { -120, 120 },
			lightEmission = 0.6,
			brightness = 2,
		},
		{
			-- motes of light rising off the circle while it warns
			name = "motes",
			texture = "glow_dot",
			color = GOLD,
			at = "feet",
			box = { 2.6, 0, 2.6 },
			life = { 0.6, 1 },
			size = { { 0, 0 }, { 0.3, 0.3 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 2, 4 },
			spread = { 10, 10 },
			direction = "Top",
			lightEmission = 1,
			brightness = 3,
			secondary = true,
			stream = { from = 0.1, to = STRIKE, rate = { 8, 30 }, ease = "in" },
		},
	},
	beams = variants.lv5.beams,
	variants = variants,
	defaultVariant = "lv5",
	light = {
		color = { 255, 220, 140 },
		range = 22,
		keys = {
			{ 0, 0 },
			{ FIRST, 1 },
			{ FIRST + 0.15, 2.5 },
			{ STRIKE - 0.1, 1.5 },
			{ STRIKE, 6 },
			{ STRIKE + 0.5, 1.5 },
			{ FADE, 0 },
		},
	},
	source = {
		from = "the library (skills wave 1, 2026-11-08)",
		art = "ChatGPT pictures drawn for the library (light_sword, floor_holy); the owner's holy hit; free Creator Store pack textures (no scripts: beam_light_shafts, star_flare_big, ring_rays, needle_soft, glow_dot)",
		licence = "ChatGPT output and the owner's art; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target; markers.strike is when the giant sword lands (the damage, an area of about 15 studs). The skill's level is the variant: lv1 (5 swords) to lv5 (12, the default). skill.holy_charge on the caster is its wind-up; skill.holy_sword_barrage is the other way to cast it.",
}
