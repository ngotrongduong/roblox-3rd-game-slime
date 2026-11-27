-- Holy Sword Barrage: the other way to cast the holy sword skill (skill.holy_sword_rain), the owner's variant: a holy
-- portal opens BEHIND the caster's back (the library's rune circle and the packs' rings spiralling in, turning, gold),
-- and swords of light (ChatGPT) come out of its face one by one, point first, the hilt last, fanned round the caster's
-- head, all pointing at the foe. Then they turn and DART at the target one after another, each on its own curved path
-- (`strike`: bent its own way, a little random each cast), a gold ribbon behind each hilt so the path shows, a spray of
-- sparks where each strikes. Last a giant sword comes out of the middle of the portal and drives into the target
-- (markers.strike, 3.3 s): a flash, a great star, a shockwave on the ground, feathers thrown up; the portal closes.
-- Played at the target with opts.from = the caster (its chest). Its level is the variant, as the rain's: lv1 5 swords
-- to lv5 (the default) 12; the giant sword at every level.
local GOLD = { { 0, { 255, 248, 215 } }, { 1, { 255, 200, 90 } } }
local SWORD = { { 255, 250, 225 }, { 255, 215, 120 } }
-- (the portal's middle in the caster's frame: above and just behind the head, small enough that the player's camera
-- behind the caster still sees the caster and the target under it)
local PORTAL = { 0, 6, 1.2 }
local LENGTH = 6
local OPEN = 0.35 -- (the first sword starts to come out; the last WINDOW after it)
local WINDOW = 1.1
local VOLLEY = 1.75 -- (the first sword darts; the last VOLLEY_SPREAD after it)
local VOLLEY_SPREAD = 0.7
local GREAT = 1.9 -- (the giant sword starts to come out)
local STRIKE = 3.3
local CLOSE = 3.8
local LEVELS = { lv1 = 5, lv2 = 6, lv3 = 8, lv4 = 10, lv5 = 12 }

-- where on the portal each sword comes out: a ring round its middle (clear of the caster's head), spread as if at
-- random for any first few (a golden-angle turn each, the radii shuffled), and how each one's path bends
local RINGS = { 2, 1.4, 1.75, 2.3, 1.55, 2.15, 1.3, 1.9, 2.25, 1.6, 2.05, 1.45 }
local LIFTS = { 2, -1, 3, 0.5, -0.5, 2.5, 1, -1, 3, 0, 1.5, -0.5 }
local FLIGHTS = { 0.4, 0.35, 0.45, 0.38, 0.42, 0.36, 0.44, 0.4, 0.37, 0.43, 0.39, 0.41 }
local AIMS = {
	{ 0.4, 0.3, 0 },
	{ -0.5, -0.2, 0.2 },
	{ 0.2, 0.6, -0.3 },
	{ -0.3, 0, 0.4 },
	{ 0.6, -0.4, 0 },
	{ -0.6, 0.4, -0.2 },
	{ 0, 0.8, 0.3 },
	{ 0.3, -0.6, -0.4 },
	{ -0.2, 0.2, 0.5 },
	{ 0.5, 0.5, 0.2 },
	{ -0.4, -0.5, -0.3 },
	{ 0.1, 0, 0 },
}

local function unit(x, y, z)
	local n = math.sqrt(x * x + y * y + z * z)
	return x / n, y / n, z / n
end

local function swords(count)
	local out: { any } = {}
	for i = 1, count do
		local angle = math.rad(90 + (i - 1) * 137.508)
		local ox, oy = RINGS[i] * math.cos(angle), RINGS[i] * math.sin(angle)
		local hilt = { PORTAL[1] + ox, PORTAL[2] + oy, PORTAL[3] }
		-- (pointing at the foe, fanned out from the portal's middle)
		local dx, dy, dz = unit(ox * 0.3, oy * 0.3 + 0.05, -1)
		local point = { hilt[1] + dx * LENGTH, hilt[2] + dy * LENGTH, hilt[3] + dz * LENGTH }
		local share = (i - 1) / (count - 1)
		local delay = OPEN + share * WINDOW
		local launch = VOLLEY + share * VOLLEY_SPREAD
		local flight = FLIGHTS[i]
		-- (each path bends out the side the sword came out of, some over the top, some low)
		local side = if ox >= 0 then 1 else -1
		table.insert(out, {
			name = "sword" .. i,
			texture = "light_sword",
			colors = SWORD,
			caster = true,
			-- (from the hilt to the point: the picture is stored that way)
			from = hilt,
			to = point,
			width = { 2.1, 2.1 },
			delay = delay,
			life = launch - delay + flight,
			transparency = { { 0, 0 }, { 1, 0 } },
			face = true,
			glow = 2,
			zOffset = 1,
			emerge = 0.3,
			strike = {
				at = launch - delay,
				seconds = flight,
				bend = { side * (5 + RINGS[i] * 1.5), LIFTS[i] * 1.5 + 1, 0 },
				aim = AIMS[i],
				wander = 1.2,
				trail = {
					texture = "streak_mist",
					colors = { { 255, 245, 210 }, { 255, 200, 90 } },
					width = 1.6,
					life = 0.35,
					glow = 2.5,
				},
			},
			land = "hit",
		})
	end
	table.insert(out, {
		-- the giant sword: out of the middle of the portal, then driven into the target
		name = "greatsword",
		texture = "light_sword",
		colors = SWORD,
		caster = true,
		from = { PORTAL[1], PORTAL[2] + 0.5, PORTAL[3] },
		to = { PORTAL[1], PORTAL[2] - 0.2, PORTAL[3] - 11 },
		width = { 4.2, 4.2 },
		delay = GREAT,
		life = STRIKE - GREAT,
		transparency = { { 0, 0 }, { 1, 0 } },
		face = true,
		glow = 2.5,
		zOffset = 2,
		emerge = 0.55,
		strike = {
			at = STRIKE - GREAT - 0.3,
			seconds = 0.3,
			bend = { 0, 4, 0 },
			trail = {
				texture = "streak_mist",
				colors = { { 255, 250, 230 }, { 255, 210, 110 } },
				width = 2,
				life = 0.3,
				glow = 2.5,
			},
		},
		land = "hit",
		landCount = 24,
	})
	return out
end

local variants = {}
for level, count in LEVELS do
	variants[level] = { beams = swords(count) }
end

return {
	id = "skill.holy_sword_barrage",
	name = "Holy Sword Barrage",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "holy", "light", "swords", "portal", "volley", "levels", "skill", "gold", "white" },
	blend = "additive",
	tintable = false,
	markers = { volley = VOLLEY + 0.4, strike = STRIKE, peak = 1.7 },
	pieces = {
		{
			-- the portal behind the caster: the holy rune circle standing up, turning, opening and closing (upright: a
			-- wall behind the head facing the foe, still whatever the camera does; the owner)
			name = "portal",
			texture = "floor_holy",
			color = GOLD,
			caster = PORTAL,
			upright = true,
			count = 1,
			life = { CLOSE, CLOSE },
			size = { { 0, 0 }, { 0.08, 5.6 }, { 0.88, 5.6 }, { 1, 0 } },
			transparency = { { 0, 0.65 }, { 0.08, 0.55 }, { 0.88, 0.6 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { 40, 40 },
			lightEmission = 1,
			brightness = 1.6,
		},
		{
			-- ... its middle: rings of light spiralling in (the packs' portal), the other way
			name = "swirl",
			texture = "portal_suck",
			color = GOLD,
			caster = PORTAL,
			upright = true,
			count = 1,
			life = { CLOSE, CLOSE },
			size = { { 0, 0 }, { 0.1, 4.4 }, { 0.88, 4.4 }, { 1, 0 } },
			transparency = { { 0, 0.6 }, { 0.1, 0.4 }, { 0.88, 0.45 }, { 1, 1 } },
			rotation = { -180, 180 },
			rotSpeed = { -150, -150 },
			lightEmission = 1,
			brightness = 1.3,
			zOffset = -0.5,
		},
		{
			-- ... and a soft glow behind it
			name = "glow",
			texture = "glow_soft",
			color = GOLD,
			caster = PORTAL,
			count = 1,
			life = { CLOSE, CLOSE },
			size = { { 0, 0 }, { 0.1, 7 }, { 0.88, 7 }, { 1, 0 } },
			transparency = { { 0, 0.9 }, { 0.1, 0.65 }, { 0.88, 0.7 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 1,
			zOffset = -1,
		},
		{
			-- where each sword strikes: a spray of gold sparks
			name = "hit",
			texture = "needle_soft",
			color = GOLD,
			onLand = true,
			count = 6,
			orientation = "VelocityParallel",
			life = { 0.25, 0.45 },
			size = { { 0, 0.55 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 8, 16 },
			spread = { 180, 180 },
			drag = 3,
			squash = { { 0, -1 }, { 1, -0.5 } },
			lightEmission = 1,
			brightness = 4,
		},
		{
			-- the giant sword's blow: the owner's holy hit, as drawn
			name = "flash",
			texture = "holyHit",
			role = "keep",
			at = "body",
			count = 1,
			delay = STRIKE,
			life = { 0.3, 0.3 },
			size = { { 0, 6 }, { 1, 10 } },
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
			size = { { 0, 4 }, { 0.3, 12 }, { 1, 8 } },
			transparency = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
			rotation = { 0, 0 },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 3,
		},
		{
			-- ... a shockwave on the ground round the target
			name = "shock",
			texture = "ring_rays",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			delay = STRIKE,
			life = { 0.5, 0.5 },
			size = { { 0, 2 }, { 1, 16 } },
			transparency = { { 0, 0 }, { 0.6, 0.5 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- ... feathers of light thrown up, drifting down
			name = "feathers",
			texture = "feather",
			color = { { 0, { 255, 252, 235 } }, { 1, { 255, 215, 130 } } },
			at = "waist",
			count = 14,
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
			secondary = true,
		},
	},
	beams = variants.lv5.beams,
	variants = variants,
	defaultVariant = "lv5",
	light = {
		color = { 255, 220, 140 },
		range = 18,
		keys = {
			{ 0, 0 },
			{ VOLLEY, 1.5 },
			{ STRIKE - 0.1, 1.5 },
			{ STRIKE, 6 },
			{ STRIKE + 0.5, 1 },
			{ CLOSE + 0.3, 0 },
		},
	},
	source = {
		from = "the library (skills wave 1, the owner's variant of the sword rain, 2026-11-08)",
		art = "ChatGPT pictures drawn for the library (light_sword, floor_holy); the owner's holy hit; free Creator Store pack textures (no scripts: portal_suck, star_flare_big, ring_rays, needle_soft, streak_mist)",
		licence = "ChatGPT output and the owner's art; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's chest: the portal stands behind the caster, facing the target. markers.volley: the swords strike from here (light hits); markers.strike: the giant sword's blow (the big damage). The level is the variant: lv1 (5 swords) to lv5 (12, the default). skill.holy_charge on the caster is its wind-up.",
}
