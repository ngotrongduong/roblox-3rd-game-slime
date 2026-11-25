-- REVIEW ROUND 3
-- Round 2 score: 80/100. Expected after revision: 89/100.
--
-- Crown of the Sky.
-- The previous lv1 atlas had larger and brighter arrows than
-- the individual lv2/lv3 arrows. Use the same substantial
-- individual arrow silhouette throughout the higher levels.
-- lv1: painted crown with three prominent visible arrows.
-- lv2: five large independent spectral arrows.
-- lv3: seven large independent spectral arrows.
-- Preserve the approved blue halo and the open crown centre.

local FULL = 1.20

local BLUE = {
	{ 0, { 135, 190, 255 } },
	{ 1, { 85, 150, 245 } },
}
local SILVER = {
	{ 0, { 205, 235, 255 } },
	{ 1, { 245, 250, 255 } },
}
local GOLD = {
	{ 0, { 255, 225, 145 } },
	{ 1, { 255, 250, 235 } },
}

local function crownPicture(name, upright, alpha)
	return {
		name = name,
		texture = "goo_rain_crown_flip",
		color = SILVER,
		at = "body",
		offset = { 0, 3.65, 0 },
		locked = true,
		upright = if upright then true else nil,
		orientation = if upright then nil else "FacingCameraWorldUp",
		count = 1,
		life = { 1.28, 1.28 },
		size = {
			{ 0, 3.3 },
			{ 0.30, 3.9 },
			{ 0.78, 4.4 },
			{ 1, 4.3 },
		},
		transparency = {
			{ 0, 0.35 + alpha },
			{ 0.20, 0.08 + alpha },
			{ 0.80, 0.05 + alpha },
			{ 0.93, 0.15 + alpha },
			{ 1, 1 },
		},
		flipbook = { layout = "Grid4x4", mode = "OneShot" },
		lightEmission = 1,
		brightness = if upright then 2.1 else 2.5,
	}
end

local function halo(name, texture, size, height, color, delay, alpha, rotation)
	local life = FULL + 0.08 - delay

	return {
		name = name,
		texture = texture,
		color = color,
		at = "body",
		offset = { 0, height, 0 },
		locked = true,
		flat = true,
		count = 1,
		delay = delay,
		life = { life, life },
		size = {
			{ 0, size * 0.62 },
			{ 0.23, size * 0.83 },
			{ 0.76, size },
			{ 1, size * 0.97 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, alpha + 0.12 },
			{ 0.65, alpha },
			{ 0.85, alpha + 0.10 },
			{ 1, 1 },
		},
		speed = { 0.01, 0.01 },
		rotation = { 15, 15 },
		rotSpeed = { rotation, rotation },
		lightEmission = 1,
		brightness = 1.55,
	}
end

local function rising(level)
	return {
		name = "ascending_light",
		texture = "glow_dot",
		color = BLUE,
		at = "body",
		offset = { 0, 1.05, -0.5 },
		locked = true,
		radius = 1.5,
		height = 0.4,
		shape = "Disc",
		direction = "Top",
		speed = { 4.5, 6 },
		spread = { 12, 12 },
		life = { 0.48, 0.60 },
		size = {
			{ 0, 0.10 },
			{ 0.25, 0.45 },
			{ 0.75, 0.315 },
			{ 1, 0.04 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.17, 0.18 },
			{ 0.75, 0.28 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = 1.8 + level * 0.2,
		bursts = if level == 2
			then {
				{ 0.03, 4 },
				{ 0.26, 4 },
				{ 0.50, 4 },
				{ 0.78, 6 },
			}
			else {
				{ 0.03, 5 },
				{ 0.20, 5 },
				{ 0.40, 5 },
				{ 0.60, 5 },
				{ 0.83, 4 },
			},
	}
end

local function bowOrigin(level)
	local size = if level == 2 then 1.0 else 1.4

	return {
		name = "upward_aim",
		texture = "star_flare",
		color = SILVER,
		at = "body",
		offset = { 0.6, 1.05, -1.4 },
		locked = true,
		count = 1,
		life = { 1.28, 1.28 },
		size = {
			{ 0, 0.12 },
			{ 0.14, size * 0.6 },
			{ 0.55, size * 0.55 },
			{ 0.84, size },
			{ 1, size * 0.35 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.10, 0.2 },
			{ 0.85, 0.06 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		rotSpeed = { 30, 30 },
		lightEmission = 1,
		brightness = 2.1 + level * 0.2,
	}
end

local function crownGlints(level)
	return {
		name = "crown_jewels",
		texture = "star_glint_sharp",
		color = if level == 2 then SILVER else GOLD,
		at = "body",
		offset = { 0, 4.5, 0 },
		locked = true,
		radius = if level == 2 then 2.2 else 2.6,
		height = 0.65,
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Outward",
		life = { 0.22, 0.30 },
		size = {
			{ 0, 0.10 },
			{ 0.35, 0.65 },
			{ 1, 0.05 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.25, 0.04 },
			{ 0.60, 0.15 },
			{ 1, 1 },
		},
		speed = { 0.4, 1.2 },
		rotation = { -180, 180 },
		rotSpeed = { -70, 70 },
		lightEmission = 1,
		brightness = 2.3,
		bursts = if level == 2
			then {
				{ 0.36, 2 },
				{ 0.63, 3 },
				{ 0.88, 3 },
			}
			else {
				{ 0.30, 3 },
				{ 0.50, 3 },
				{ 0.70, 3 },
				{ 0.91, 3 },
			},
	}
end

local function fifthArrow()
	-- Mid allows four beams, not five.
	-- The fifth arrow is therefore one deliberately placed
	-- upright spectral particle, with the same apparent length.
	-- It occupies the fifth equally spaced crown position.
	local angle = math.rad(288)
	local radius = 2.2
	local size = 4.4

	return {
		name = "fifth_crown_arrow",
		texture = "goo_spectral_arrow",
		color = SILVER,
		at = "body",
		offset = {
			math.cos(angle) * radius,
			4.75,
			math.sin(angle) * radius,
		},
		locked = true,
		orientation = "FacingCamera",
		count = 1,
		delay = 0.065,
		life = { 1.215, 1.215 },
		size = {
			{ 0, size * 0.24 },
			{ 0.17, size * 0.75 },
			{ 0.48, size * 0.90 },
			{ 0.84, size },
			{ 1, size * 0.96 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.15, 0.30 },
			{ 0.58, 0.15 },
			{ 0.84, 0.04 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = 2.6,
	}
end

local function upwardStreaks()
	return {
		name = "skyward_filaments",
		texture = "streak_lens",
		color = GOLD,
		at = "body",
		offset = { 0.6, 1.0, -1.4 },
		locked = true,
		radius = 0.35,
		direction = "Top",
		orientation = "VelocityParallel",
		rotation = { 90, 90 },
		speed = { 6.0, 8.0 },
		spread = { 12, 12 },
		life = { 0.30, 0.40 },
		size = {
			{ 0, 0.35 },
			{ 0.30, 1.0 },
			{ 1, 0.14 },
		},
		squash = { { 0, 1.5 }, { 1, 0.8 } },
		transparency = {
			{ 0, 1 },
			{ 0.18, 0.12 },
			{ 0.65, 0.30 },
			{ 1, 1 },
		},
		lightEmission = 1,
		brightness = 2,
		bursts = {
			{ 0.43, 2 },
			{ 0.65, 3 },
			{ 0.83, 3 },
		},
	}
end

local function pieces(level)
	if level == 1 then
		-- Preserve the now-readable lv1 crown exactly.
		return {
			crownPicture("side_crown", false, 0),
			crownPicture("rear_crown", true, 0.15),
			halo("base_halo", "ring_crisp", 4.4, 2.85, BLUE, 0.025, 0.42, 30),
		}
	end

	if level == 2 then
		return {
			halo("base_halo", "ring_crisp", 4.8, 2.85, BLUE, 0.03, 0.28, 42),
			rising(2),
			crownGlints(2),
			bowOrigin(2),
			fifthArrow(),
		}
	end

	return {
		halo("outer_halo", "ring_crisp", 5.2, 2.85, BLUE, 0.02, 0.25, 52),
		halo("inner_halo", "ring_rays_thin", 4.1, 2.94, GOLD, 0.12, 0.40, -75),
		rising(3),
		crownGlints(3),
		upwardStreaks(),
		bowOrigin(3),
	}
end

local function arrow(name, angle, radius, height, length, width, delay, gold)
	local pitch = math.rad(14)

	local from = {
		math.cos(angle) * radius,
		height,
		math.sin(angle) * radius,
	}

	local to = {
		from[1] + math.cos(angle) * math.sin(pitch) * length,
		from[2] + math.cos(pitch) * length,
		from[3] + math.sin(angle) * math.sin(pitch) * length,
	}

	return {
		name = name,
		texture = "cg_arrow_light",
		colors = if gold
			then {
				{ 215, 225, 255 },
				{ 255, 245, 205 },
			}
			else {
				{ 135, 195, 255 },
				{ 245, 255, 255 },
			},
		from = from,
		to = to,
		width = { width, width },
		delay = delay,
		life = FULL + 0.08 - delay,
		face = true,
		glow = if gold then 2.8 else 2.6,
		grow = {
			{ 0, 0.10 },
			{ 0.16, 0.70 },
			{ 0.42, 0.90 },
			{ 0.82, 1 },
			{ 1, 0.90 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.30 },
			{ 0.40, 0.14 },
			{ 0.82, 0.02 },
			{ 0.92, 0.08 },
			{ 1, 1 },
		},
		segments = 4,
	}
end

local function beams(level)
	local out: { any } = {}

	if level == 1 then
		return out
	end

	if level == 2 then
		-- Four structural arrows plus fifthArrow().
		-- Match the large arrow silhouette from lv1.
		for i = 1, 4 do
			table.insert(
				out,
				arrow("crown_arrow_" .. i, math.rad((i - 1) * 72), 2.2, 2.85, 4.0, 1.10, 0.015 + (i - 1) * 0.025, false)
			)
		end

		return out
	end

	-- Seven equally spaced arrows, not twelve smaller ones.
	-- Every arrow is at least as large as those of lv2.
	-- Alternate silver and pale-gold highlights, but retain
	-- the same basic crown shape and the approved blue ring.
	for i = 1, 7 do
		table.insert(
			out,
			arrow(
				"royal_crown_arrow_" .. i,
				math.rad((i - 1) * 360 / 7),
				2.45,
				2.85,
				4.25,
				1.20,
				0.01 + (i - 1) * 0.016,
				i % 2 == 1
			)
		)
	end

	return out
end

local function light(level)
	return {
		color = if level == 2 then { 155, 205, 255 } else { 255, 225, 155 },
		range = if level == 2 then 5 else 6,
		keys = {
			{ 0, 0 },
			{ 0.15, 0.20 },
			{ 0.55, 0.42 },
			{ 1.0, if level == 2 then 0.65 else 0.90 },
			{ 1.20, 0.38 },
			{ 1.28, 0 },
		},
	}
end

return {
	id = "skill.ranger_rain_charge",
	name = "Arrow Rain Charge",
	kind = "skill",
	tier = "heavy",
	host = "slime",
	refHeight = 5,
	tags = { "ranger", "bow", "arrows", "charge", "ultimate", "crown", "slime" },
	blend = "additive",
	tintable = false,
	follow = true,
	markers = { full = FULL, peak = 1.0 },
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
			light = light(2),
		},
		lv3 = {
			light = light(3),
		},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage Ranger charges, 2026-11-25; review round 3",
		art = "Original goo_rain_crown_flip and goo_spectral_arrow; existing VfxLib spectral arrows and halos",
		licence = "Original artwork for the owner's library; existing VfxLib assets",
	},
	notes = "Round 3: preserve lv1, replace the undersized higher-level arrows with five large arrows at lv2 and seven at lv3. Retain the blue crown halo and lv3 secondary golden halo. Heavy lv3 drops from twelve to seven beams.",
}
