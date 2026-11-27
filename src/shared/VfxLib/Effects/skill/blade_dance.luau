-- Blade Dance: a sword combo, blow after blow on one foe (physical skills, 2026-11-09: "Liên Hoàn Kiếm"). Each blow
-- has its own shape so the rhythm reads: a level cut right to left at the chest, a rising diagonal answering left to
-- right, a low sweep at the knees, a straight thrust through, and the finisher brought down overhead into the ground.
-- Every blow is swept steel with a pale wake, a white pop and orange sparks where it bites; the finisher cracks the
-- ground, throws rocks and blows a ring of dust out. Played at the ATTACKER's frame (VfxLib.play(id, root.CFrame)):
-- the foe 4.5 studs ahead. Its level is the variant: lv1 two blows and the finisher, lv2 three, lv3 (the default)
-- four and the finisher.
local STEEL = { { 175, 195, 225 }, { 230, 238, 255 }, { 255, 255, 255 } }
local WAKE = { { 200, 215, 235 }, { 240, 245, 255 } }
local HOT = { { 0, { 255, 250, 220 } }, { 0.4, { 255, 200, 90 } }, { 1, { 255, 110, 30 } } }
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 215, 230, 255 } } }
local DUST = { { 0, { 210, 195, 170 } }, { 1, { 155, 140, 115 } } }
local FOE = { 0, 0.5, -4.5 }
local SPOT = { 0, -2.5, -4.3 }

-- a blow: the swept steel and its wake, `at` seconds in, lying in the plane of its arc (flat: seen from above)
local function blow(name, from, to, bulge, at, wide, life)
	return {
		{
			name = name,
			texture = "slash_steel",
			colors = STEEL,
			from = from,
			to = to,
			bulge = bulge,
			width = { wide * 0.75, wide },
			delay = at,
			life = life,
			transparency = { { 0, 0 }, { 0.35, 0 }, { 1, 1 } },
			grow = { { 0, 0.6 }, { 0.3, 1 }, { 1, 1.15 } },
			edge = { 0.55, 0 },
			segments = 20,
			glow = 2.3,
			zOffset = 1,
		},
		{
			name = name .. "_wake",
			texture = "streak_mist",
			colors = WAKE,
			from = from,
			to = to,
			bulge = bulge,
			width = { wide * 1.2, wide * 1.6 },
			delay = at + 0.02,
			life = life + 0.1,
			transparency = { { 0, 0.45 }, { 0.3, 0.5 }, { 1, 1 } },
			grow = { { 0, 0.7 }, { 1, 1.3 } },
			edge = { 0.6, 0.2 },
			segments = 20,
			glow = 1.1,
		},
	}
end

-- the thrust: a straight streak of steel through the foe, its point past it
local function thrust(at)
	return {
		{
			name = "thrust",
			texture = "streak_slash",
			colors = { { 220, 232, 255 }, { 255, 255, 255 } },
			from = { 0.5, 0.5, -0.8 },
			to = { 0, 0.5, -8.2 },
			face = true,
			width = { 0.4, 1.1 },
			delay = at,
			life = 0.18,
			transparency = { { 0, 0 }, { 0.4, 0 }, { 1, 1 } },
			grow = { { 0, 0.5 }, { 0.2, 1 }, { 1, 0.8 } },
			edge = { 0.6, 0 },
			glow = 2.6,
			zOffset = 1,
		},
		{
			name = "thrust_wake",
			texture = "streak_mist",
			colors = WAKE,
			from = { 0.5, 0.5, -0.8 },
			to = { 0, 0.5, -8.6 },
			face = true,
			width = { 0.8, 2.4 },
			delay = at + 0.02,
			life = 0.26,
			transparency = { { 0, 0.4 }, { 1, 1 } },
			edge = { 0.7, 0.1 },
			glow = 1.2,
		},
	}
end

local function add(list, more)
	for _, beam in more do
		table.insert(list, beam)
	end
	return list
end

-- the blows of a level: their beams, the moments they bite, the moment the finisher lands
local function combo(level)
	local beams, bites = {}, {}
	local t = 0
	add(beams, blow("level", { 4.4, 0.6, -0.8 }, { -4.4, 0.3, -0.8 }, { 0, 0, -5.6 }, t, 2.4, 0.24))
	table.insert(bites, t + 0.06)
	t += 0.2
	add(beams, blow("rise", { -4, -1.3, -0.6 }, { 4.2, 2.8, -0.6 }, { 0, 0, -5.4 }, t, 2.4, 0.24))
	table.insert(bites, t + 0.06)
	if level >= 2 then
		t += 0.18
		add(beams, blow("sweep", { -4.6, -1.5, -0.8 }, { 4.6, -1.3, -0.8 }, { 0, 0, -5.8 }, t, 2.2, 0.22))
		table.insert(bites, t + 0.06)
	end
	if level >= 3 then
		t += 0.18
		add(beams, thrust(t))
		table.insert(bites, t + 0.04)
	end
	t += 0.22
	-- the finisher: from over the right shoulder down into the ground ahead, leaning so the camera sees its face
	add(beams, blow("finish", { 2, 5.2, -0.6 }, { -0.9, -2.4, -4.6 }, { 1, 1.8, -3 }, t, 3.4, 0.36))
	return beams, bites, t + 0.1
end

local function pieces(level)
	local _, bites, land = combo(level)
	local pops: { any } = {}
	for _, at in bites do
		table.insert(pops, { at, 1 })
	end
	local sparks: { any } = {}
	for _, at in bites do
		table.insert(sparks, { at, 10 })
	end
	table.insert(sparks, { land, 24 })
	return {
		{
			-- where each blow bites: a white pop with speed lines ...
			name = "bite",
			texture = "impact_burst",
			color = WHITE,
			offset = FOE,
			life = { 0.22, 0.22 },
			size = { { 0, 3 }, { 1, 5 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 3,
			bursts = pops,
		},
		{
			-- ... and orange sparks off the steel (a burst of them where the finisher lands)
			name = "sparks",
			texture = "spark_dot",
			color = HOT,
			offset = FOE,
			orientation = "VelocityParallel",
			life = { 0.2, 0.45 },
			size = { { 0, 0.45 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 16, 28 },
			spread = { 180, 180 },
			squash = { { 0, -0.8 }, { 1, -0.6 } },
			drag = 3,
			accel = { 0, -24, 0 },
			lightEmission = 1,
			brightness = 3,
			locked = false,
			bursts = sparks,
		},
		{
			-- the finisher: the ground cracks under the blade ...
			name = "crack",
			texture = "crack_ground",
			color = { { 255, 255, 255 } },
			at = "ground",
			offset = { 0, 0.05, -4.3 },
			flat = true,
			count = 1,
			delay = land,
			life = { 1.2, 1.2 },
			size = { { 0, 3 }, { 0.08, 7 }, { 1, 7.2 } },
			transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- ... a big pop where it lands ...
			name = "boom",
			texture = "impact_burst",
			color = WHITE,
			at = "ground",
			offset = { 0, 1.2, -4.3 },
			count = 1,
			delay = land,
			life = { 0.35, 0.35 },
			size = { { 0, 6 }, { 1, 10 } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 2,
			zOffset = 3,
		},
		{
			-- ... a ring of dust blown out along the ground ...
			name = "dust_ring",
			texture = "dust_ring",
			color = DUST,
			at = "ground",
			offset = SPOT,
			flat = true,
			count = 1,
			delay = land,
			life = { 0.8, 0.8 },
			size = { { 0, 4 }, { 1, 13 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- ... clouds of dust kicked up round it ...
			name = "kick",
			texture = "dust_kick_flip",
			color = DUST,
			at = "ground",
			offset = { 0, 0.3, -4.3 },
			count = 10,
			delay = land,
			life = { 0.6, 0.9 },
			size = { { 0, 1.5 }, { 1, 3.6 } },
			transparency = { { 0, 0.25 }, { 1, 1 } },
			speed = { 6, 11 },
			spread = { 80, 80 },
			direction = "Top",
			drag = 3,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			locked = false,
		},
		{
			-- ... and rocks thrown up, falling back
			name = "rocks",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			at = "ground",
			offset = { 0, 0.3, -4.3 },
			count = 10,
			delay = land,
			life = { 0.6, 0.9 },
			size = { { 0, 0.5 }, { 1, 0.35 } },
			speed = { 12, 20 },
			spread = { 45, 45 },
			direction = "Top",
			accel = { 0, -50, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -400, 400 },
			lightEmission = 0,
			locked = false,
			secondary = true,
		},
	}
end

local function level(n)
	local beams, _, land = combo(n)
	return { beams = beams, pieces = pieces(n), markers = { contact = 0.06, impact = land, peak = land + 0.04 } }
end

local LV3 = level(3)

return {
	id = "skill.blade_dance",
	name = "Blade Dance",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "sword", "slash", "combo", "thrust", "steel", "dust", "melee", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = LV3.markers,
	beams = LV3.beams,
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 235, 240, 255 },
		range = 14,
		keys = { { 0, 0 }, { 0.06, 2 }, { 0.7, 2 }, { LV3.markers.impact, 5 }, { LV3.markers.impact + 0.6, 0 } },
	},
	source = {
		from = "the library (physical skills, 2026-11-09)",
		art = "EffectCraft (slash_steel, impact_burst, dust_ring: textures/fx); free Creator Store pack textures (no scripts: streak_mist, streak_slash, spark_dot, crack_ground, dust_kick_flip, rocks)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the attacker's root CFrame on the combo's first swing. Blows bite at 0.06 s and every ~0.2 s after; the finisher lands at markers.impact (0.88 s at lv3: shake and hit-stop there). Levels: lv1 two blows + finisher, lv2 three, lv3 (default) four (the fourth a thrust). skill.battle_focus is its wind-up.",
}
