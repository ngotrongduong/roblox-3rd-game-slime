-- Amber Cutting Edge, review round 3.
-- Round 2: 82/100. Expected round 3: 89/100.
--
-- Preserve the accepted golden crescent.
-- lv1: one compact, clean cutting edge.
-- lv2: the accepted full-sized crescent and its supporting edge.
-- lv3: a richer double crescent, finer sparks and a hotter edge.
-- No rectangular artwork.

local AMBER = {
	{ 0, { 255, 135, 25 } },
	{ 0.45, { 255, 185, 55 } },
	{ 1, { 255, 215, 100 } },
}
local GOLD = {
	{ 0, { 255, 220, 140 } },
	{ 0.5, { 255, 245, 210 } },
	{ 1, { 255, 195, 80 } },
}
local EMBER = {
	{ 0, { 255, 175, 60 } },
	{ 1, { 245, 105, 20 } },
}
local WEAPON = { 0.6, 0.5, -1.4 }

local function pieces(level: number)
	local arcSize = ({ 5.4, 6.8, 7.2 })[level]
	local sparkSize = ({ 1.3, 1.65, 1.8 })[level]
	local glintSize = ({ 1.4, 1.8, 2 })[level]

	local out: { any } = {
		{
			-- Keep the lower end near the blade while making lv1
			-- distinctly shorter than the higher levels.
			-- The stronger depth offset corrects the weak lv1
			-- back view without increasing its overall size.
			name = "drawn_edge",
			texture = "goo_cleave_trace_flip",
			color = AMBER,
			at = "body",
			offset = if level == 1 then { 1.45, 1.75, -1.25 } else { 1.75, 2.05, -1.25 },
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, arcSize * 0.96 },
				{ 0.65, arcSize },
				{ 1, arcSize },
			},
			transparency = {
				{ 0, 0.15 },
				{ 0.08, 0 },
				{ 0.92, 0 },
				{ 1, 0.25 },
			},
			rotation = { -8, -8 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			zOffset = if level == 1 then 2.8 else 2.1,
			lightEmission = 1,
			brightness = ({ 3, 3.7, 4.4 })[level],
		},
		{
			name = "rising_edge_sparks",
			texture = "cg_air_streaks",
			color = GOLD,
			at = "body",
			offset = { 1.05, 1.1, -1.4 },
			direction = "Top",
			spread = { 24, 18 },
			speed = { 5, 8 },
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			life = { 0.23, 0.3 },
			size = {
				{ 0, sparkSize * 0.65 },
				{ 0.2, sparkSize },
				{ 1, sparkSize * 0.2 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.1 },
				{ 0.7, 0.2 },
				{ 1, 1 },
			},
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			lightEmission = 1,
			brightness = 1.4 + level * 0.25,
			locked = false,
			zOffset = 0.8,
			bursts = if level == 1
				then {
					{ 0.03, 2 },
					{ 0.20, 2 },
					{ 0.38, 2 },
					{ 0.56, 4 },
				}
				elseif level == 2 then {
					{ 0.03, 4 },
					{ 0.20, 4 },
					{ 0.38, 6 },
					{ 0.56, 6 },
				}
				else {
					{ 0.03, 5 },
					{ 0.18, 6 },
					{ 0.33, 7 },
					{ 0.48, 8 },
					{ 0.59, 10 },
				},
		},
		{
			name = "blade_glint",
			texture = "star_glint_sharp",
			color = GOLD,
			at = "body",
			offset = WEAPON,
			locked = true,
			life = { 0.28, 0.28 },
			size = {
				{ 0, glintSize * 0.3 },
				{ 0.25, glintSize },
				{ 1, 0.1 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0 },
				{ 0.6, 0.2 },
				{ 1, 1 },
			},
			rotation = { 20, 20 },
			rotSpeed = { 45, 45 },
			zOffset = 1.5,
			lightEmission = 1,
			brightness = 1.9 + level * 0.25,
			bursts = if level == 3 then { { 0.06, 1 }, { 0.32, 1 }, { 0.58, 1 } } else { { 0.06, 1 }, { 0.58, 1 } },
		},
	}

	if level >= 2 then
		local echoSize = if level == 2 then 6.1 else 7.5

		table.insert(out, {
			-- lv2 retains its close parallel filament.
			-- lv3 separates the echo outward so it reads as a
			-- distinct, fainter crescent rather than thickening
			-- the main white-gold line.
			name = "warm_crescent_echo",
			texture = "goo_cleave_trace_flip",
			color = EMBER,
			at = "body",
			offset = if level == 2 then { 1.95, 2.2, -1.4 } else { 2.4, 2.35, -1.5 },
			locked = true,
			count = 1,
			delay = 0.08,
			life = { 0.74, 0.74 },
			size = {
				{ 0, echoSize * 0.95 },
				{ 0.6, echoSize },
				{ 1, echoSize },
			},
			transparency = {
				{ 0, 0.8 },
				{ 0.18, 0.45 },
				{ 0.8, 0.3 },
				{ 1, 0.6 },
			},
			rotation = if level == 2 then { -15, -15 } else { -23, -23 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			zOffset = 1.7,
			lightEmission = 1,
			brightness = if level == 2 then 2.2 else 1.9,
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "converging_embers",
			texture = "glow_dot",
			color = GOLD,
			at = "body",
			offset = { 1.35, 1.6, -1.4 },
			radius = 2.1,
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Inward",
			speed = { 6, 8 },
			life = { 0.24, 0.3 },
			size = {
				{ 0, 0.35 },
				{ 0.65, 0.55 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.1 },
				{ 0.8, 0.1 },
				{ 1, 1 },
			},
			locked = true,
			lightEmission = 1,
			brightness = 2.5,
			zOffset = 1.1,
			bursts = {
				{ 0.18, 4 },
				{ 0.30, 5 },
				{ 0.43, 6 },
				{ 0.55, 7 },
			},
		})
	end

	return out
end

local function beams(level: number)
	local width = ({ 0.42, 0.68, 0.85 })[level]

	local out: { any } = {
		{
			name = "spatial_cutting_edge",
			texture = "slash_steel",
			colors = {
				{ 255, 125, 25 },
				{ 255, 205, 95 },
				{ 255, 245, 205 },
			},
			from = { 1.25, 0.15, -1.5 },
			to = if level == 1 then { 1.7, 2.9, -1.95 } else { 1.7, 3.65, -2.15 },
			bulge = if level == 1 then { 1.05, 0.1, -0.15 } else { 1.35, 0.1, -0.15 },
			width = { width * 0.65, width },
			delay = 0.04,
			life = 0.78,
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.65 },
				{ 0.65, 0.15 },
				{ 1, 0.45 },
			},
			grow = {
				{ 0, 0.6 },
				{ 0.55, 1 },
				{ 1, 1 },
			},
			edge = { 0.35, 0.35 },
			segments = 16,
			glow = 2 + level * 0.2,
		},
	}

	if level == 3 then
		table.insert(out, {
			name = "inner_cutting_filament",
			texture = "slash_steel",
			colors = {
				{ 255, 190, 65 },
				{ 255, 245, 185 },
				{ 255, 250, 235 },
			},
			from = { 1.1, 0.3, -1.35 },
			to = { 1.55, 3.8, -2 },
			bulge = { 1.2, 0.1, -0.15 },
			width = { 0.24, 0.38 },
			delay = 0.18,
			life = 0.64,
			transparency = {
				{ 0, 1 },
				{ 0.25, 0.4 },
				{ 0.7, 0.03 },
				{ 1, 0.6 },
			},
			grow = {
				{ 0, 0.65 },
				{ 0.5, 1 },
				{ 1, 1 },
			},
			edge = { 0.4, 0.4 },
			segments = 16,
			glow = 2.8,
		})
	end

	return out
end

return {
	id = "skill.warrior_cleave_charge",
	name = "Warrior Cleave Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = {
		"warrior",
		"sword",
		"cleave",
		"charge",
		"orange",
		"steel",
	},
	blend = "normal",
	tintable = false,
	follow = true,
	markers = { full = 0.8, peak = 0.68 },
	pieces = pieces(3),
	beams = beams(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1), beams = beams(1) },
		lv2 = { tier = "mid", pieces = pieces(2), beams = beams(2) },
		lv3 = { tier = "mid", pieces = pieces(3), beams = beams(3) },
	},
	source = {
		from = "Goo Lineage Warrior charges, 2026-11-25",
		art = "goo_cleave_trace_flip; existing slash_steel, air and glint textures",
		licence = "ChatGPT output owned by the owner; existing VfxLib texture licences unchanged",
	},
	notes = "A compact single gold cutting edge grows into a richly layered crescent with a separate amber echo and converging sparks. Cancel as Cleave fires.",
}
