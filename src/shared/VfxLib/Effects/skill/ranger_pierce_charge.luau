-- REVIEW ROUND 4
-- Golden Needle.
-- Preserve the round 3 spectral arrow and inward gathering.
-- Add a visible destination glint at the end of the aiming line
-- at every level, and a smaller, quieter ground ring at lv2.
-- Keep the approved lv3 ground ring unchanged.

local FULL = 0.65
local REACH = 12

local TIP = { 0.6, 0.55, -2.0 }
local STRING = { 1.65, 1.65, -0.85 }
local HEAD = { 1.65, 3.75, -2.25 }
local AIM_END = { TIP[1], TIP[2], TIP[3] - REACH }

local GOLD = {
	{ 0, { 255, 235, 175 } },
	{ 1, { 235, 155, 45 } },
}
local IVORY = {
	{ 0, { 255, 255, 245 } },
	{ 1, { 255, 225, 150 } },
}
local AMBER = {
	{ 0, { 255, 210, 100 } },
	{ 1, { 205, 115, 30 } },
}

local function spectralArrow(level)
	local size = ({ 5.2, 5.6, 6.0 })[level]

	return {
		name = "forming_arrow",
		texture = "goo_spectral_arrow",
		color = IVORY,
		at = "body",
		offset = {
			1.65,
			({ 2.85, 3.0, 3.15 })[level],
			-1.75,
		},
		locked = true,
		orientation = "FacingCamera",
		count = 1,
		life = { 0.73, 0.73 },
		size = {
			{ 0, size * 0.25 },
			{ 0.16, size * 0.70 },
			{ 0.42, size * 0.88 },
			{ 0.74, size },
			{ 1, size * 0.92 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, 0.12 },
			{ 0.55, 0.03 },
			{ 0.78, 0 },
			{ 1, 1 },
		},
		rotation = { -28, -28 },
		lightEmission = 1,
		brightness = 2.5 + level * 0.25,
		zOffset = 0.35,
	}
end

local function stringFlash(level)
	local size = if level == 2 then 2.4 else 2.8

	return {
		name = "drawn_string",
		texture = "star_flare",
		color = GOLD,
		at = "body",
		offset = STRING,
		locked = true,
		count = 1,
		life = { 0.73, 0.73 },
		size = {
			{ 0, size * 0.18 },
			{ 0.15, size * 0.65 },
			{ 0.42, size * 0.78 },
			{ 0.74, size },
			{ 1, size * 0.60 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.13, 0.18 },
			{ 0.65, 0.08 },
			{ 0.82, 0.06 },
			{ 1, 1 },
		},
		rotation = { 20, 20 },
		rotSpeed = { 35, 35 },
		lightEmission = 1,
		brightness = 1.7 + level * 0.3,
		zOffset = 0.8,
	}
end

local function gather(level)
	local size = ({ 0.60, 0.70, 0.80 })[level]
	local radius = ({ 1.8, 2.2, 2.5 })[level]

	return {
		name = "arrowhead_convergence",
		texture = "glow_dot",
		color = GOLD,
		at = "body",
		offset = HEAD,
		locked = true,
		radius = radius,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Inward",
		speed = {
			radius / 0.30,
			radius / 0.26,
		},
		life = { 0.26, 0.30 },
		size = {
			{ 0, size * 0.65 },
			{ 0.18, size },
			{ 0.65, size * 0.55 },
			{ 1, 0.03 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.13, 0.05 },
			{ 0.80, 0.10 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = 2.4,
		bursts = if level == 1
			then {
				{ 0.025, 4 },
				{ 0.19, 4 },
				{ 0.33, 4 },
				{ 0.43, 4 },
			}
			elseif level == 2 then {
				{ 0.03, 6 },
				{ 0.16, 6 },
				{ 0.30, 6 },
				{ 0.43, 6 },
			}
			else {
				{ 0.025, 8 },
				{ 0.16, 8 },
				{ 0.30, 8 },
				{ 0.43, 8 },
			},
	}
end

local function compression(level)
	local size = ({ 2.25, 3.6, 4.2 })[level]

	return {
		name = "string_compression",
		texture = "ring_rays_thin",
		color = GOLD,
		at = "body",
		offset = STRING,
		locked = true,
		life = { 0.33, 0.33 },
		size = {
			{ 0, size },
			{ 0.35, size * 0.82 },
			{ 0.75, size * 0.48 },
			{ 1, 0.4 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.18 },
			{ 0.70, 0.10 },
			{ 1, 1 },
		},
		rotation = { 0, 180 },
		rotSpeed = { 85, 110 },
		lightEmission = 1,
		brightness = 1.9,
		bursts = if level == 1
			then { { 0.045, 1 }, { 0.36, 1 } }
			elseif level == 2 then { { 0.33, 1 } }
			else { { 0.11, 1 }, { 0.36, 1 } },
	}
end

local function headFlash(level)
	local size = if level == 2 then 1.25 else 1.65

	return {
		name = "concentrated_arrowhead",
		texture = "star_glint_sharp",
		color = IVORY,
		at = "body",
		offset = HEAD,
		locked = true,
		count = 1,
		delay = 0.06,
		life = { 0.67, 0.67 },
		size = {
			{ 0, size * 0.15 },
			{ 0.20, size * 0.50 },
			{ 0.50, size * 0.70 },
			{ 0.76, size },
			{ 1, size * 0.50 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.18, 0.22 },
			{ 0.76, 0.04 },
			{ 1, 1 },
		},
		rotation = { 15, 15 },
		rotSpeed = { 45, 45 },
		lightEmission = 1,
		brightness = 2.4,
		zOffset = 0.5,
	}
end

local function aimEndGlint(level)
	-- This is an aiming cue, not a gameplay target lock.
	-- Its world position is exactly the beam's forward endpoint.
	-- FacingCamera gives it a readable silhouette even when
	-- the aim line itself is viewed almost directly end-on.
	local size = ({ 1.20, 1.55, 1.90 })[level]

	return {
		name = "gold_aim_endpoint",
		texture = "star_glint_sharp",
		color = {
			{ 0, { 255, 245, 200 } },
			{ 0.72, { 255, 225, 125 } },
			{ 1, { 255, 185, 65 } },
		},
		at = "body",
		offset = AIM_END,
		locked = true,
		orientation = "FacingCamera",
		count = 1,
		delay = 0.04,
		life = { 0.69, 0.69 },
		size = {
			{ 0, size * 0.15 },
			{ 0.15, size * 0.72 },
			{ 0.32, size * 0.50 },
			{ 0.48, size * 0.85 },
			{ 0.60, size * 0.64 },
			{ 0.73, size },
			{ 0.88, size * 0.70 },
			{ 1, size * 0.20 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.12 },
			{ 0.32, 0.30 },
			{ 0.48, 0.08 },
			{ 0.60, 0.20 },
			{ 0.73, 0.02 },
			{ 0.88, 0.15 },
			{ 1, 1 },
		},
		rotation = { 15, 15 },
		rotSpeed = { 30, 30 },
		lightEmission = 1,
		brightness = 2.4 + level * 0.20,

		-- A small camera-side bias helps the point remain visible
		-- if it intersects a foe's surface. It is not a large
		-- through-wall marker.
		zOffset = 0.65,
	}
end

local function groundGather(level)
	local size = if level == 2 then 5.8 else 7.2
	local alpha = if level == 2 then 0.56 else 0.33

	return {
		name = "precision_footing",
		texture = "ring_crisp",
		color = AMBER,
		at = "ground",
		offset = { 0, 0.12, 0 },
		flat = true,
		locked = true,
		count = 1,
		life = { 0.71, 0.71 },
		size = if level == 3
			then {
				{ 0, 7.2 },
				{ 0.25, 6.8 },
				{ 0.75, 5.4 },
				{ 1, 4.9 },
			}
			else {
				{ 0, size },
				{ 0.25, size * 0.94 },
				{ 0.75, size * 0.75 },
				{ 1, size * 0.68 },
			},
		transparency = {
			{ 0, 1 },
			{ 0.15, alpha + 0.09 },
			{ 0.75, alpha },
			{ 1, 1 },
		},
		rotSpeed = { -55, -55 },
		lightEmission = 1,
		brightness = if level == 2 then 1.15 else 1.4,
		zOffset = 0.15,
	}
end

local function pieces(level)
	-- Cheap lv1 has only three emitters. Keep the primary
	-- arrow and its small gathering ring. Exchange its loose
	-- gathering motes for the more important endpoint glint.
	local out: { any } = {
		spectralArrow(level),
		compression(level),
		aimEndGlint(level),
	}

	if level >= 2 then
		table.insert(out, gather(level))
		table.insert(out, stringFlash(level))
		table.insert(out, headFlash(level))
		table.insert(out, groundGather(level))
	end

	return out
end

local function needle(name, width, alpha, glow, flow)
	return {
		name = name,
		texture = "streak_mist",
		colors = {
			{ 255, 250, 225 },
			{ 255, 220, 140 },
		},
		from = TIP,
		to = AIM_END,
		width = { width, width },
		life = 0.73,
		face = true,
		glow = glow,
		length = if flow == 0 then REACH else 3.0,
		speed = flow,
		segments = 12,
		edge = { 0, 0.4 },
		grow = {
			{ 0, 0.18 },
			{ 0.16, 0.70 },
			{ 0.75, 1 },
			{ 1, 0.65 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, alpha + 0.12 },
			{ 0.72, alpha },
			{ 0.9, alpha },
			{ 1, 1 },
		},
	}
end

local function beams(level)
	local out: { any } = {
		needle("aim_core", ({ 0.26, 0.30, 0.34 })[level], 0.02, 2.5, 0),
	}

	if level >= 2 then
		table.insert(out, needle("aim_sheath", if level == 2 then 0.65 else 0.80, 0.60, 1.4, 0))
	end

	if level == 3 then
		table.insert(out, needle("inward_highlight", 0.22, 0.15, 2.6, -1.2))
	end

	return out
end

return {
	id = "skill.ranger_pierce_charge",
	name = "Piercing Shot Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = {
		"ranger",
		"bow",
		"charge",
		"aim",
		"pierce",
		"gold",
		"slime",
	},
	blend = "additive",
	tintable = false,
	follow = true,
	markers = { full = FULL, peak = 0.53 },
	pieces = pieces(3),
	beams = beams(3),
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = pieces(1),
			beams = beams(1),
		},
		lv2 = {
			tier = "mid",
			pieces = pieces(2),
			beams = beams(2),
		},
		lv3 = {
			light = {
				color = { 255, 220, 155 },
				range = 5,
				keys = {
					{ 0, 0 },
					{ 0.12, 0.25 },
					{ 0.38, 0.55 },
					{ 0.53, 1.0 },
					{ 0.65, 0.4 },
					{ 0.73, 0 },
				},
			},
		},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage Ranger charges, 2026-11-25; review round 4",
		art = "Original goo_spectral_arrow and existing VfxLib rings, glints and streaks",
		licence = "Original artwork for the owner's library; existing VfxLib assets",
	},
	notes = "Round 4: all levels gain a pulsing gold point at the end of the 12-stud aim line. lv2 gains a smaller, fainter ground ring; lv3 keeps its existing ground ring. lv1 exchanges gathering motes for its endpoint glint to retain the cheap tier. The endpoint is fixed relative to the caster, not an enemy attachment.",
}
