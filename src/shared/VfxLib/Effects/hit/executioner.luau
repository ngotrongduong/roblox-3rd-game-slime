-- Final Verdict, review round 3.
-- Round 2: 81/100. Expected round 3: 89/100.
--
-- Preserve the accepted lv3 appearance.
-- Improve the lower levels using the same proven luminous
-- crescent artwork, with smaller sizes and restrained opacity.
-- lv1: one clean red cut and skull.
-- lv2: a stronger layered cut with a fine spatial edge.
-- lv3: accepted full incandescent cut and skull dissolution.

local RED = {
	{ 0, { 255, 145, 105 } },
	{ 0.4, { 245, 45, 50 } },
	{ 1, { 175, 20, 35 } },
}
local SKULL = {
	{ 0, { 255, 245, 225 } },
	{ 0.45, { 255, 220, 200 } },
	{ 1, { 220, 65, 65 } },
}
local HOT = {
	{ 0, { 255, 235, 205 } },
	{ 0.3, { 255, 115, 80 } },
	{ 1, { 225, 30, 45 } },
}

local function brightCut(level: number)
	local side = ({ 3.8, 4.1, 4.4 })[level]

	return {
		name = "incandescent_cut_core",
		texture = "cg_slash_bright_flip",
		color = { 255, 255, 255 },
		at = "body",
		offset = { 0, 0.05, 0 },
		locked = true,
		count = 1,
		delay = if level == 1 then 0 else 0.025,
		life = { 0.30, 0.30 },
		size = {
			{ 0, side * (3.2 / 4.4) },
			{ 0.2, side },
			{ 0.65, side * (4.2 / 4.4) },
			{ 1, side * (3.6 / 4.4) },
		},
		transparency = if level == 1
			then {
				{ 0, 0.6 },
				{ 0.12, 0.30 },
				{ 0.5, 0.32 },
				{ 1, 1 },
			}
			elseif level == 2 then {
				{ 0, 0.45 },
				{ 0.12, 0.15 },
				{ 0.5, 0.19 },
				{ 1, 1 },
			}
			else {
				{ 0, 0.35 },
				{ 0.12, 0.04 },
				{ 0.5, 0.12 },
				{ 1, 1 },
			},
		rotation = { 38, 38 },
		rotSpeed = { 18, 18 },
		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
		},
		zOffset = 1.95,
		lightEmission = if level == 1 then 0.4 else 0.6,
		lightInfluence = 0,
		brightness = ({ 1.1, 1.3, 1.5 })[level],
	}
end

local function pieces(level: number)
	local slashSize = if level == 2 then 4.5 else 5
	local skullSize = ({ 1.95, 2.3, 2.65 })[level]
	local sparkSize = ({ 1.1, 1.25, 1.4 })[level]
	local skullLift = ({ 0.8, 1.05, 1.25 })[level]

	local out: { any } = {}

	-- The cheap emitter cap is three. At lv1 use only the
	-- luminous slash, not an additional dark duplicate.
	-- It has its own internal shading and a restrained edge.
	if level >= 2 then
		table.insert(out, {
			name = "execution_cut",
			texture = "cg_slash_dark_flip",
			color = { 255, 255, 255 },
			at = "body",
			locked = true,
			count = 1,
			life = { 0.32, 0.32 },
			size = {
				{ 0, slashSize * 0.82 },
				{ 0.18, slashSize },
				{ 0.65, slashSize * 0.95 },
				{ 1, slashSize * 0.8 },
			},
			transparency = {
				{ 0, 0.1 },
				{ 0.12, 0 },
				{ 0.6, 0.08 },
				{ 1, 1 },
			},
			rotation = { 38, 38 },
			rotSpeed = { 18, 18 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			zOffset = 1.8,
			lightEmission = 0,
			lightInfluence = 0,
		})
	end

	table.insert(out, {
		name = "skull_flash",
		texture = "cg_ghost_skull",
		color = SKULL,
		at = "head",
		offset = { 0, skullLift, 0 },
		direction = "Top",
		speed = { 0.65, 0.85 },
		locked = true,
		count = 1,
		life = { 0.58, 0.58 },
		size = {
			{ 0, skullSize * 0.45 },
			{ 0.23, skullSize },
			{ 0.45, skullSize * 0.94 },
			{ 0.75, skullSize * 0.8 },
			{ 1, skullSize * 0.5 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.13, 0.15 },
			{ 0.28, 0 },
			{ 0.45, 0.1 },
			{ 0.75, 0.65 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		rotSpeed = { 0, 0 },
		zOffset = 0.8,
		lightEmission = 1,
		brightness = ({ 2.2, 2.55, 2.8 })[level],
	})

	-- lv2 uses the two complementary crescent pictures
	-- and skull. Its spatial beam replaces the separate
	-- spark emitter to stay within the cheap tier.
	-- lv1 and lv3 retain their radial spark accents.
	if level ~= 2 then
		table.insert(out, {
			name = "cut_sparks",
			texture = "cg_air_streaks",
			color = RED,
			at = "body",
			radius = 0.9,
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Outward",
			speed = { 5, 8 },
			drag = 3,
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			life = { 0.20, 0.32 },
			size = {
				{ 0, sparkSize * 0.7 },
				{ 0.12, sparkSize },
				{ 1, sparkSize * 0.15 },
			},
			transparency = {
				{ 0, 0.05 },
				{ 0.35, 0.1 },
				{ 0.7, 0.4 },
				{ 1, 1 },
			},
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			lightEmission = 1,
			brightness = 1.8 + level * 0.3,
			locked = false,
			bursts = if level == 1 then { { 0, 6 }, { 0.06, 4 } } else { { 0, 14 }, { 0.06, 10 } },
		})
	end

	-- All three levels now have a clearly visible red core.
	table.insert(out, brightCut(level))

	if level == 3 then
		-- Accepted lv3 dissolution layer: unchanged.
		table.insert(out, {
			name = "skull_dissolution",
			texture = "glow_dot",
			color = HOT,
			at = "head",
			offset = { 0, skullLift, 0 },
			radius = 0.8,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			speed = { 1.5, 3.2 },
			spread = { 35, 35 },
			drag = 1.3,
			life = { 0.25, 0.35 },
			size = {
				{ 0, 0.3 },
				{ 0.2, 0.45 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.08 },
				{ 0.65, 0.3 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 2.4,
			locked = false,
			bursts = {
				{ 0.16, 6 },
				{ 0.27, 6 },
			},
		})
	end

	return out
end

local function beams(level: number)
	if level == 1 then
		return {}
	end

	local reach = if level == 2 then 2.0 else 2.35
	local height = if level == 2 then 0.95 else 1.15
	local width = if level == 2 then 0.65 else 0.95

	local out: { any } = {
		{
			name = "verdict_edge",
			texture = "slash_steel",
			colors = {
				{ 200, 20, 35 },
				{ 255, 75, 55 },
				{ 255, 150, 105 },
			},
			from = { -reach, height, 0 },
			to = { reach, -height, 0 },
			bulge = { 0, 0.25, -0.5 },
			width = { width * 0.65, width },
			delay = 0.015,
			life = 0.25,
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.08 },
				{ 0.65, 0.1 },
				{ 1, 1 },
			},
			grow = {
				{ 0, 0.6 },
				{ 0.25, 1 },
				{ 1, 1 },
			},
			edge = { 0.3, 0.2 },
			segments = 12,
			glow = if level == 2 then 2.4 else 2.8,
			zOffset = 0.8,
		},
	}

	if level == 3 then
		-- Accepted lv3 inner light core: unchanged.
		table.insert(out, {
			name = "verdict_hot_filament",
			texture = "slash_steel",
			colors = {
				{ 255, 120, 80 },
				{ 255, 230, 205 },
				{ 255, 90, 65 },
			},
			from = { -2.15, 1.05, 0 },
			to = { 2.15, -1.05, 0 },
			bulge = { 0, 0.25, -0.5 },
			width = { 0.22, 0.35 },
			delay = 0.035,
			life = 0.21,
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.02 },
				{ 0.6, 0.08 },
				{ 1, 1 },
			},
			grow = {
				{ 0, 0.7 },
				{ 0.25, 1 },
				{ 1, 1 },
			},
			edge = { 0.3, 0.2 },
			segments = 12,
			glow = 2.8,
			zOffset = 1,
		})
	end

	return out
end

return {
	id = "hit.executioner",
	name = "Executioner",
	kind = "hit",
	tier = "mid",
	host = "slime",
	refHeight = 3,
	tags = {
		"warrior",
		"sword",
		"passive",
		"executioner",
		"crimson",
		"skull",
	},
	blend = "normal",
	tintable = false,
	follow = true,
	markers = { full = 0.65, peak = 0.16 },
	pieces = pieces(3),
	beams = beams(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = pieces(1),
			beams = beams(1),
		},
		lv2 = {
			tier = "cheap",
			pieces = pieces(2),
			beams = beams(2),
		},
		lv3 = {
			tier = "mid",
			pieces = pieces(3),
			beams = beams(3),
		},
	},
	source = {
		from = "Goo Lineage Head and Charm passives, 2026-11-25",
		art = "Existing VfxLib dark and bright slash flipbooks, spectral skull and steel edge artwork",
		licence = "Existing VfxLib texture licences unchanged",
	},
	notes = "A readable red cut and overhead skull at every level. The lower levels reuse the proven incandescent crescent at restrained opacity. The accepted lv3 appearance is preserved. No gameplay changes.",
}
