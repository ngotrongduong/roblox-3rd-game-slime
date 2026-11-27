-- Spear Flurry: a storm of spear thrusts at one foe (physical skills, 2026-11-09: "Bách Liên Thương"). Stab after
-- stab, too fast to count: thin streaks of steel shot straight ahead, each from a little off the last (high, low,
-- left, right) so they fan into a sheaf of points; every stab bites the foe with a small white pop and a few sparks.
-- Then the last thrust, long and heavy, drives through: a thick streak with a wake of air, a big pop, a cone of rays
-- blown open past the foe, sparks and dust thrown on ahead. Played at the ATTACKER's frame (VfxLib.play(id,
-- root.CFrame)): the foe 4.5 studs ahead. Its level is the variant: lv1 six stabs, lv2 ten, lv3 (the default)
-- thirteen, each ending in the last thrust.
local HOT = { { 0, { 255, 250, 220 } }, { 0.4, { 255, 200, 90 } }, { 1, { 255, 110, 30 } } }
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 215, 230, 255 } } }
local DUST = { { 0, { 210, 195, 170 } }, { 1, { 155, 140, 115 } } }
local WAKE = { { 200, 215, 235 }, { 240, 245, 255 } }
local FOE = { 0, 0.5, -4.5 }
local STEP = 0.055 -- (seconds between stabs)

-- where each stab's point goes (x, y studs off the chest): spread round, never twice in a row on one side
local SPOTS = {
	{ 0.2, 0.3 },
	{ -0.7, -0.4 },
	{ 0.8, 0.9 },
	{ -0.3, 1.2 },
	{ 0.6, -0.7 },
	{ -0.9, 0.5 },
	{ 0.1, -0.2 },
	{ 0.9, 0.2 },
	{ -0.6, -0.9 },
	{ 0.4, 1.4 },
	{ -1, 0.1 },
	{ 0.5, -0.3 },
	{ -0.2, 0.8 },
}

local function stab(index, spot, at)
	return {
		name = "stab" .. index,
		-- (a ribbon of speed streaks, not the thin needle of streak_slash: that one was lost on the floor from behind)
		texture = "streak_mist",
		colors = { { 220, 232, 255 }, { 255, 255, 255 } },
		-- (from the right hand, out of the body's shadow, each point fanned wide: seen from behind, every stab is its
		-- own diagonal, not a dot lost behind the back)
		from = { 1.3 + spot[1] * 0.3, 0.3 + spot[2] * 0.3, -1 },
		to = { spot[1] * 2.6 - 0.3, 0.6 + spot[2] * 2, -8.5 },
		face = true,
		width = { 0.35, 1.2 },
		delay = at,
		life = 0.16,
		transparency = { { 0, 0 }, { 0.4, 0 }, { 1, 1 } },
		grow = { { 0, 0.4 }, { 0.25, 1 }, { 1, 0.7 } },
		edge = { 0.7, 0 },
		glow = 2.6,
		zOffset = 1,
	}
end

local function level(n)
	local count = if n == 1 then 6 elseif n == 2 then 10 else 13
	local beams, bites = {}, {}
	for i = 1, count do
		local at = (i - 1) * STEP
		table.insert(beams, stab(i, SPOTS[i], at))
		table.insert(bites, { at + 0.03, 1 })
	end
	local final = count * STEP + 0.12
	-- the last thrust: a thick streak driven through, a wake of air round it
	table.insert(beams, {
		name = "final",
		texture = "streak_mist",
		colors = { { 230, 238, 255 }, { 255, 255, 255 } },
		from = { 1.3, 0.45, -0.8 },
		to = { -0.3, 0.6, -10.5 },
		face = true,
		width = { 1, 2.6 },
		delay = final,
		life = 0.24,
		transparency = { { 0, 0 }, { 0.45, 0 }, { 1, 1 } },
		grow = { { 0, 0.4 }, { 0.15, 1.2 }, { 1, 0.8 } },
		edge = { 0.6, 0 },
		glow = 3,
		zOffset = 2,
	})
	table.insert(beams, {
		name = "final_wake",
		texture = "streak_mist",
		colors = WAKE,
		from = { 1.3, 0.45, -0.8 },
		to = { -0.3, 0.6, -11 },
		face = true,
		width = { 1.6, 4.4 },
		delay = final + 0.02,
		life = 0.34,
		transparency = { { 0, 0.35 }, { 1, 1 } },
		edge = { 0.7, 0.1 },
		glow = 1.3,
	})
	local hit = final + 0.04
	local sparks: { any } = {}
	for _, bite in bites do
		table.insert(sparks, { bite[1], 4 })
	end
	table.insert(sparks, { hit, 26 })
	local pieces = {
		{
			-- each stab bites: a small white pop ...
			name = "bite",
			texture = "impact_burst",
			color = WHITE,
			offset = FOE,
			box = { 0.25, 0.25, 0 },
			life = { 0.15, 0.15 },
			size = { { 0, 2 }, { 1, 3.2 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.5,
			zOffset = 3,
			bursts = bites,
		},
		{
			-- ... and a few sparks off the point (a fountain of them at the last thrust)
			name = "sparks",
			texture = "spark_dot",
			color = HOT,
			offset = FOE,
			orientation = "VelocityParallel",
			life = { 0.2, 0.45 },
			size = { { 0, 0.4 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 14, 26 },
			spread = { 70, 70 },
			direction = "Front",
			squash = { { 0, -0.8 }, { 1, -0.6 } },
			drag = 3,
			accel = { 0, -24, 0 },
			lightEmission = 1,
			brightness = 3,
			locked = false,
			bursts = sparks,
		},
		{
			-- the last thrust: a big pop where it drives through ...
			name = "pop",
			texture = "impact_burst",
			color = WHITE,
			offset = FOE,
			count = 1,
			delay = hit,
			life = { 0.32, 0.32 },
			size = { { 0, 5 }, { 1, 8.5 } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 2,
			zOffset = 3,
		},
		{
			-- ... a cone of rays blown open past the foe, standing across the thrust ...
			name = "cone",
			texture = "ring_rays",
			color = WHITE,
			offset = { 0, 0.5, -6 },
			upright = true,
			count = 1,
			delay = hit,
			life = { 0.3, 0.3 },
			size = { { 0, 2 }, { 1, 7 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.5,
		},
		{
			-- ... the air of it blown on ahead ...
			name = "gust",
			texture = "streaks_flat",
			color = { { 0, { 245, 250, 255 } }, { 1, { 200, 215, 235 } } },
			offset = FOE,
			orientation = "VelocityParallel",
			count = 10,
			delay = hit,
			life = { 0.2, 0.3 },
			size = { { 0, 2.4 }, { 1, 1 } },
			transparency = { { 0, 0.2 }, { 1, 1 } },
			speed = { 30, 45 },
			spread = { 18, 18 },
			direction = "Front",
			drag = 4,
			lightEmission = 0.7,
			brightness = 1.4,
			locked = false,
		},
		{
			-- ... and dust kicked up off the ground under it
			name = "dust",
			texture = "dust_kick_flip",
			color = DUST,
			at = "ground",
			offset = { 0, 0.3, -5.5 },
			count = 8,
			delay = hit,
			life = { 0.5, 0.8 },
			size = { { 0, 1.4 }, { 1, 3.2 } },
			transparency = { { 0, 0.25 }, { 1, 1 } },
			speed = { 6, 10 },
			spread = { 40, 30 },
			direction = "Front",
			drag = 3,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			locked = false,
			secondary = true,
		},
	}
	return { beams = beams, pieces = pieces, markers = { contact = 0.03, impact = hit, peak = hit + 0.04 } }
end

local LV3 = level(3)

return {
	id = "skill.spear_flurry",
	name = "Spear Flurry",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "physical", "spear", "thrust", "stab", "flurry", "combo", "steel", "melee", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = LV3.markers,
	beams = LV3.beams,
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 235, 240, 255 },
		range = 12,
		keys = {
			{ 0, 1.5 },
			{ LV3.markers.impact - 0.05, 1.5 },
			{ LV3.markers.impact, 4 },
			{ LV3.markers.impact + 0.5, 0 },
		},
	},
	source = {
		from = "the library (physical skills, 2026-11-09)",
		art = "EffectCraft (impact_burst: textures/fx); free Creator Store pack textures (no scripts: streak_slash, streak_mist, spark_dot, ring_rays, streaks_flat, dust_kick_flip)",
		licence = "rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the attacker's root CFrame as the flurry starts: a stab every 0.055 s (a small hit each), then the last thrust at markers.impact (0.87 s at lv3: shake and knock-back there). Levels: lv1 six stabs, lv2 ten, lv3 (default) thirteen. skill.battle_focus is its wind-up.",
}
