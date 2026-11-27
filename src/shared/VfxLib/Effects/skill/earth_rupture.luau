-- Earth Rupture: a ground skill (skills wave 2, the owner's "Địa Chấn Liệt Thạch"). The caster stomps: dust bursts
-- out round the feet and a ring of lava light rolls out. A crack of glowing lava runs along the ground from the
-- caster's feet to the target, and a ROW OF STONE PILLARS (ChatGPT: a spike of rock split by lava veins, on Beams)
-- breaks out of the ground along it one after another, each a little taller, rocks thrown up where each breaks
-- through; the LAST and biggest erupts under the target with two smaller beside it: the ground cracks open glowing,
-- rocks fly high, dust rolls out, embers. The pillars stand a second, then crumble away. Earth brown with lava orange.
-- Played at the target with opts.from = the caster (the path runs on the target's ground: `along`). Its wind-up is
-- skill.earth_charge on the caster.
local LAVA = { { 0, { 255, 220, 120 } }, { 0.5, { 255, 130, 40 } }, { 1, { 200, 50, 20 } } }
local DUST = { { 0, { 175, 145, 110 } }, { 1, { 125, 100, 75 } } }
local ROCK = { { 255, 255, 255 }, { 255, 245, 235 } }
local STEP = 0.09 -- (between two pillars)
local FIRST = 0.08
local LAST = 0.62 -- (the big one starts to break out)
local OUT = 0.16 -- (the big one is all out)

-- the row: where along the way each pillar rises, how tall, which way it leans (a ragged row, not a fence)
local ROW = {
	{ along = 0.2, height = 2.4, lean = 0.3 },
	{ along = 0.34, height = 2.9, lean = -0.35 },
	{ along = 0.48, height = 3.4, lean = 0.25 },
	{ along = 0.62, height = 3.9, lean = -0.3 },
	{ along = 0.76, height = 4.5, lean = 0.35 },
}

local function pillar(name, along, from, to, width, delay, emerge)
	return {
		name = name,
		texture = "stone_spike",
		colors = ROCK,
		along = along,
		-- (from its base under the ground to its tip: the picture is stored that way)
		from = from,
		to = to,
		width = { width, width },
		delay = delay,
		life = LAST + OUT + 1.1 - delay,
		transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
		-- (it crumbles: thinner as it fades)
		grow = { { 0, 1 }, { 0.8, 1 }, { 1, 0.5 } },
		face = true,
		glow = 0,
		zOffset = 1,
		emerge = emerge,
		rise = "rocks",
	}
end

local beams = {
	{
		-- the crack of lava running along the ground from the caster's feet to the target, lying on it
		name = "crack",
		texture = "beam_lava",
		colors = { { 255, 200, 110 }, { 255, 110, 30 } },
		along = { 0.04, 1 },
		from = { 0, 0.06, 0 },
		to = { 0, 0.06, 0 },
		flat = true,
		width = { 0.9, 1.8 },
		delay = 0.04,
		life = LAST + OUT + 1.2,
		transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
		length = 4,
		glow = 2,
		emerge = LAST + 0.1,
	},
}
for i, spot in ROW do
	table.insert(
		beams,
		pillar(
			"pillar" .. i,
			spot.along,
			{ 0, -0.3, 0 },
			{ spot.lean, spot.height, 0 },
			spot.height * 0.55,
			FIRST + (i - 1) * STEP,
			0.1
		)
	)
end
-- the last and biggest under the target, two smaller ones beside it leaning out
table.insert(beams, pillar("great", 1, { 0, -0.6, 0 }, { 0.3, 9, 0 }, 5.2, LAST, OUT))
table.insert(beams, pillar("left", 1, { -1.7, -0.4, 0.4 }, { -3, 4.6, 0.6 }, 2.6, LAST + 0.05, 0.12))
table.insert(beams, pillar("right", 1, { 1.7, -0.4, -0.4 }, { 3, 5.2, -0.6 }, 2.8, LAST + 0.08, 0.12))

return {
	id = "skill.earth_rupture",
	name = "Earth Rupture",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "earth", "rock", "lava", "pillars", "line", "ground", "skill", "brown", "orange" },
	blend = "normal",
	tintable = false,
	markers = { stomp = 0, impact = LAST + OUT, peak = LAST + 0.1 },
	pieces = {
		{
			-- the stomp: dust bursting out round the caster's feet ...
			name = "stomp",
			texture = "dust_kick_flip",
			color = DUST,
			along = 0,
			count = 10,
			life = { 0.5, 0.8 },
			size = { { 0, 1.5 }, { 1, 3.5 } },
			transparency = { { 0, 0.2 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 10, 360 },
			direction = "Front",
			drag = 4,
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
		},
		{
			-- ... and a ring of lava light rolling out from it
			name = "shock",
			texture = "ring_rays",
			color = LAVA,
			along = 0,
			flat = true,
			count = 1,
			life = { 0.4, 0.4 },
			size = { { 0, 2 }, { 1, 10 } },
			transparency = { { 0, 0.1 }, { 0.6, 0.5 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- where each pillar breaks the ground: rocks thrown up
			name = "rocks",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			onLand = true,
			count = 5,
			life = { 0.5, 0.9 },
			size = { { 0, 0.4 }, { 1, 0.3 } },
			transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
			speed = { 8, 15 },
			spread = { 35, 35 },
			direction = "Top",
			accel = { 0, -35, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -360, 360 },
			lightEmission = 0,
		},
		{
			-- the big one: the ground cracks open, glowing, round the target ...
			name = "crater",
			texture = "crack_glow",
			color = LAVA,
			at = "ground",
			flat = true,
			count = 1,
			delay = LAST,
			life = { 1.6, 1.6 },
			size = { { 0, 2 }, { 0.1, 10 }, { 1, 11 } },
			transparency = { { 0, 0 }, { 0.7, 0.3 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2.5,
		},
		{
			-- ... rocks flying high ...
			name = "debris",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			at = "feet",
			box = { 0.8, 0, 0.8 },
			count = 18,
			delay = LAST + 0.04,
			life = { 0.8, 1.3 },
			size = { { 0, 0.5 }, { 1, 0.4 } },
			transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
			speed = { 16, 28 },
			spread = { 50, 50 },
			direction = "Top",
			accel = { 0, -35, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -360, 360 },
			lightEmission = 0,
		},
		{
			-- ... dust rolling out over the ground ...
			name = "dust",
			texture = "dust_kick_flip",
			color = DUST,
			at = "feet",
			count = 12,
			delay = LAST + 0.04,
			life = { 0.7, 1.1 },
			size = { { 0, 2.5 }, { 1, 5.5 } },
			transparency = { { 0, 0.15 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 10, 360 },
			direction = "Front",
			drag = 3,
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
		},
		{
			-- ... embers thrown up out of the crack ...
			name = "embers",
			texture = "fire_specks",
			color = LAVA,
			at = "feet",
			orientation = "VelocityParallel",
			count = 30,
			delay = LAST + 0.04,
			life = { 0.6, 1.1 },
			size = { { 0, 0.5 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 12, 22 },
			spread = { 40, 40 },
			direction = "Top",
			drag = 2,
			accel = { 0, -14, 0 },
			squash = { { 0, -1 }, { 1, -0.5 } },
			lightEmission = 1,
			brightness = 4,
		},
		{
			-- ... and a ring of lava light rolling out
			name = "ring",
			texture = "ring_rays",
			color = LAVA,
			at = "ground",
			flat = true,
			count = 1,
			delay = LAST,
			life = { 0.5, 0.5 },
			size = { { 0, 3 }, { 1, 16 } },
			transparency = { { 0, 0.05 }, { 0.6, 0.5 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
		},
	},
	beams = beams,
	light = {
		color = { 255, 130, 50 },
		range = 20,
		keys = {
			{ 0, 0 },
			{ 0.03, 3 },
			{ 0.4, 1.5 },
			{ LAST, 1.5 },
			{ LAST + 0.05, 6 },
			{ LAST + 0.8, 1.5 },
			{ 2.2, 0 },
		},
	},
	source = {
		from = "the library (skills wave 2, 2026-11-08)",
		art = "a ChatGPT picture drawn for the library (stone_spike); free Creator Store pack textures (no scripts: beam_lava, crack_glow, rocks, dust_kick_flip, fire_specks, ring_rays)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster: the row of pillars runs on the target's ground from under the caster to the target, the big one at markers.impact (a game may knock the target up there; the smaller pillars may hit what stands on the line). skill.earth_charge on the caster is its wind-up.",
}
