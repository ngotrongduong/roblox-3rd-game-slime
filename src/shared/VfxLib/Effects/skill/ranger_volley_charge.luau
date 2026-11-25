-- REVIEW ROUND 3
-- Round 2 score: 83/100. Expected after revision: 88/100.
--
-- Silver Fletching Fan.
-- Preserve the successful raised arrow formation.
-- Remove the asymmetric wind curl at lv2/lv3.
-- Replace it with a complete, fine fan-shaped energy arc
-- behind the arrowheads, made from existing painted ring art.
-- This is a supporting accent, never the main silhouette.

local FULL = 0.75
local ROOT = { 0.6, 2.4, -1.4 }

local SILVER = {
	{ 0, { 235, 250, 255 } },
	{ 1, { 135, 215, 245 } },
}
local CYAN = {
	{ 0, { 155, 230, 255 } },
	{ 1, { 65, 155, 220 } },
}
local WHITE = {
	{ 0, { 255, 255, 255 } },
	{ 1, { 185, 230, 255 } },
}

local function origin(level)
	local size = ({ 1.5, 1.9, 2.3 })[level]

	return {
		name = "drawn_fan_origin",
		texture = "star_flare",
		color = CYAN,
		at = "body",
		offset = ROOT,
		locked = true,
		count = 1,
		life = { 0.81, 0.81 },
		size = {
			{ 0, 0.15 },
			{ 0.15, size * 0.65 },
			{ 0.52, size * 0.75 },
			{ 0.80, size },
			{ 1, size * 0.4 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.18 },
			{ 0.78, 0.08 },
			{ 1, 1 },
		},
		rotation = { 15, 15 },
		rotSpeed = { 40, 40 },
		lightEmission = 1,
		brightness = 1.9 + level * 0.2,
		zOffset = 0.4,
	}
end

local function gather(level)
	local size = ({ 0.45, 0.55, 0.65 })[level]

	return {
		name = "silver_gathering",
		texture = "glow_dot",
		color = CYAN,
		at = "body",
		offset = ROOT,
		locked = true,
		radius = 1.8 + level * 0.3,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Inward",
		life = { 0.25, 0.34 },
		size = {
			{ 0, size * 0.7 },
			{ 0.25, size },
			{ 0.75, size * 0.6 },
			{ 1, 0.05 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, 0.12 },
			{ 0.70, 0.20 },
			{ 1, 1 },
		},
		speed = { 5.0, 7.0 },
		lightEmission = 1,
		brightness = 2.0,
		bursts = if level == 1
			then { { 0.04, 3 }, { 0.27, 3 }, { 0.47, 4 } }
			elseif level == 2 then { { 0.04, 4 }, { 0.23, 5 }, { 0.48, 7 } }
			else { { 0.03, 5 }, { 0.18, 5 }, { 0.35, 7 }, { 0.49, 7 } },
	}
end

local function fanPicture()
	-- Approved lv1 appearance: unchanged.
	return {
		name = "upright_three_arrow_fan",
		texture = "goo_volley_fan_flip",
		color = SILVER,
		at = "body",
		offset = { 0.6, 4.05, -1.4 },
		locked = true,
		upright = true,
		count = 1,
		life = { 0.81, 0.81 },
		size = {
			{ 0, 2.2 },
			{ 0.18, 3.0 },
			{ 0.72, 3.8 },
			{ 1, 3.65 },
		},
		transparency = {
			{ 0, 0.25 },
			{ 0.18, 0.06 },
			{ 0.82, 0.05 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		speed = { 0.01, 0.01 },
		flipbook = { layout = "Grid4x4", mode = "OneShot" },
		lightEmission = 1,
		brightness = 2.0,
		zOffset = 0.2,
	}
end

local function centralArrow()
	return {
		name = "central_royal_arrow",
		texture = "goo_spectral_arrow",
		color = WHITE,
		at = "body",
		offset = { ROOT[1], ROOT[2] + 2.1, ROOT[3] - 1.1 },
		locked = true,
		orientation = "FacingCamera",
		count = 1,
		delay = 0.025,
		life = { 0.785, 0.785 },
		size = {
			{ 0, 2.0 },
			{ 0.16, 3.4 },
			{ 0.48, 4.0 },
			{ 0.80, 4.6 },
			{ 1, 4.3 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.26 },
			{ 0.52, 0.16 },
			{ 0.80, 0.04 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = 2.5,
		zOffset = 0.2,
	}
end

local function feathers()
	return {
		name = "silver_feathers",
		texture = "down_feather",
		color = SILVER,
		at = "body",
		offset = ROOT,
		radius = 1.2,
		locked = true,
		life = { 0.32, 0.43 },
		size = {
			{ 0, 0.2 },
			{ 0.25, 0.7 },
			{ 0.65, 0.6 },
			{ 1, 0.15 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.18, 0.15 },
			{ 0.70, 0.28 },
			{ 1, 1 },
		},
		direction = "Top",
		speed = { 1.2, 2.5 },
		spread = { 65, 65 },
		accel = { 0, -3, 0 },
		rotation = { -180, 180 },
		rotSpeed = { -120, 120 },
		lightEmission = 0.35,
		bursts = { { 0.20, 4 }, { 0.44, 4 } },
	}
end

local function fanAccent(level)
	-- Use a complete symmetric ring, rather than the cropped
	-- asymmetric windspin texture. Keep it faint and place it
	-- behind the arrow formation, away from the caster's feet.
	local size = if level == 2 then 4.0 else 5.0

	return {
		name = "symmetric_fan_halo",
		texture = "ring_crisp",
		color = CYAN,
		at = "body",
		offset = {
			ROOT[1],
			ROOT[2] + 1.65,
			ROOT[3] - 0.45,
		},
		locked = true,
		upright = true,
		count = 1,
		delay = 0.10,
		life = { 0.70, 0.70 },
		size = {
			{ 0, size * 0.35 },
			{ 0.35, size * 0.80 },
			{ 0.75, size },
			{ 1, size * 0.95 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.20, 0.66 },
			{ 0.75, 0.57 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		rotSpeed = { 45, 45 },
		lightEmission = 1,
		brightness = 1.2,
	}
end

local function pieces(level)
	local out: { any } = {
		origin(level),
		gather(level),
	}

	if level == 1 then
		table.insert(out, fanPicture())
	else
		table.insert(out, fanAccent(level))
	end

	if level == 3 then
		table.insert(out, centralArrow())
		table.insert(out, feathers())
	end

	return out
end

local function arrowBeam(name, from, to, width, delay, glow, alpha)
	return {
		name = name,
		texture = "cg_arrow_light",
		colors = {
			{ 135, 215, 245 },
			{ 245, 255, 255 },
		},
		from = from,
		to = to,
		width = { width, width },
		delay = delay,
		life = 0.81 - delay,
		face = true,
		glow = glow,
		grow = {
			{ 0, 0.18 },
			{ 0.15, 0.70 },
			{ 0.48, 0.85 },
			{ 0.82, 1 },
			{ 1, 0.78 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, alpha + 0.2 },
			{ 0.48, alpha + 0.1 },
			{ 0.82, alpha },
			{ 1, 1 },
		},
		segments = 4,
	}
end

local function beams(level)
	local out: { any } = {}

	if level == 1 then
		table.insert(
			out,
			arrowBeam("central_arrow_depth", ROOT, { ROOT[1], ROOT[2] + 3.0, ROOT[3] - 1.8 }, 0.65, 0.025, 1.6, 0.45)
		)

		return out
	end

	-- Preserve the successful round 2 geometry exactly.
	local reach = if level == 2 then 4.0 else 4.7
	local width = if level == 2 then 0.85 else 1.0
	local pitch = math.rad(48)

	local angles = if level == 2 then { -46, -16, 16, 46 } else { -58, -26, 26, 58 }

	local starts = if level == 2 then { -0.7, -0.24, 0.24, 0.7 } else { -0.95, -0.38, 0.38, 0.95 }

	for i, degrees in angles do
		local yaw = math.rad(degrees)
		local outer = i == 1 or i == 4
		local delay = if outer then 0.055 else 0.015
		local rise = reach * math.sin(pitch)

		local from = {
			ROOT[1] + starts[i],
			ROOT[2] + (if outer then 0 else 0.28),
			ROOT[3],
		}

		local to = {
			from[1] + math.sin(yaw) * reach * 0.92,
			from[2] + rise * (if outer then 0.83 else 1.08),
			from[3] - math.cos(yaw) * reach * math.cos(pitch),
		}

		table.insert(
			out,
			arrowBeam(
				"raised_fan_arrow_" .. i,
				from,
				to,
				width,
				delay,
				if level == 2 then 2.0 else 2.5,
				if level == 2 then 0.12 else 0.04
			)
		)
	end

	return out
end

return {
	id = "skill.ranger_volley_charge",
	name = "Arrow Volley Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = { "ranger", "bow", "arrows", "fan", "charge", "cyan", "slime" },
	blend = "normal+bloom",
	tintable = false,
	follow = true,
	markers = { full = FULL, peak = 0.62 },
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
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage Ranger charges, 2026-11-25; review round 3",
		art = "Original goo_volley_fan_flip and goo_spectral_arrow; existing VfxLib spectral arrows and rings",
		licence = "Original artwork for the owner's library; existing VfxLib assets",
	},
	notes = "Round 3 preserves lv1 and all individual arrow geometry. Removes asymmetric wind curls and the redundant lv3 pressure ripple. Replaces them with one restrained symmetric halo behind the raised fan.",
}
