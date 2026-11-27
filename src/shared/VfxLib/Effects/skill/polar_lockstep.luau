-- Wave 6 A, review 4: keep approved charge/flight/field/steel look.
-- Smaller high-level front clip, a discreet side plane, target-centred snap,
-- and a retimed bottom-to-top lock followed by visible sideways unlatching.
-- Skill times start after the 1.20-second charge; no new runtime fields.

local WHITE = { { 255, 255, 255 } }
local MINT = { { 0, { 232, 255, 248 } }, { 1, { 52, 218, 188 } } }
local CONTACT = { { 0, { 235, 255, 249 } }, { 1, { 90, 229, 201 } } }

-- Approved independent pole flight. Do not change its paths or timing.
-- { startX, startY, delay, flightSeconds, bendX, bendY, bendZ, landX, landY }
local LANES = {
	{ -2.1, 1.55, 0.025, 0.525, -4.2, 2.2, -1.7, -2.65, 1.3 },
	{ 2.1, 1.4, 0.075, 0.48, 4.2, 1.7, 1.7, 2.65, 1.45 },
	{ -3.2, 2.15, 0.12, 0.44, -4.9, 2.8, -1.75, -3.35, 2.2 },
	{ 3.2, 0.85, 0.15, 0.41, 4.9, 1.5, 1.75, 3.35, 0.6 },
	{ -4.05, 2.5, 0.175, 0.4, -5.4, 3.0, -1.7, -4.15, 2.6 },
	{ 4.05, 0.7, 0.21, 0.365, 5.4, 1.1, 1.7, 4.15, 0.65 },
}

local function rail(i)
	local lane = LANES[i]
	local width = if i < 3 then 2.15 elseif i < 5 then 1.85 else 1.7
	return {
		name = "pole_flight_" .. i,
		texture = "polar_rail",
		colors = WHITE,
		caster = true,
		-- The pointed tip is at the bottom of the texture,
		-- which is the moving front of this Beam.
		from = { lane[1], lane[2], 2.9 },
		to = { lane[1], lane[2], -2.7 },
		width = { width, width },
		face = true,
		segments = 1,
		glow = 0,
		zOffset = 1.4,
		delay = lane[3],
		life = lane[4] + 0.07,
		transparency = {
			{ 0, 0.55 },
			{ 0.08, 0.03 },
			{ 0.89, 0.04 },
			{ 1, 1 },
		},
		strike = {
			at = 0,
			seconds = lane[4],
			bend = { lane[5], lane[6], lane[7] },
			aim = { lane[8], lane[9], 0 },
			wander = 0,
			trail = {
				texture = "streak_slash",
				colors = MINT,
				width = 0.48,
				life = 0.26,
				glow = 0.68,
				alpha = 0.26,
				taper = 0.1,
			},
		},
	}
end

local function flight(n)
	local beams = {}
	for i = 1, n do
		table.insert(beams, rail(i))
	end
	return beams
end

-- Approved target-centred field mark. No change to position, size or timing.
local function mark(name, diameter)
	return {
		name = name,
		texture = "polar_field_mark",
		color = MINT,
		along = 1,
		offset = { 0, 0.12, 0 },
		flat = true,
		cast = true,
		count = 1,
		life = { 1.48, 1.48 },
		size = {
			{ 0, diameter * 0.65 },
			{ 0.16, diameter },
			{ 0.66, diameter },
			{ 1, diameter * 0.96 },
		},
		transparency = {
			{ 0, 0.66 },
			{ 0.12, 0.06 },
			{ 0.66, 0.09 },
			{ 0.9, 0.35 },
			{ 1, 1 },
		},
		rotation = { 0, 0 },
		lightEmission = 1,
		brightness = 1.8,
		zOffset = 0.55,
	}
end

-- The source atlas has:
-- frames 1-3: separated combs
-- frames 4-6: counterpass
-- frames 7-9: reversal
-- frames 10-12: bottom-to-top zipper and full lock
-- frames 13-16: physical sideways unlatching
--
-- At 15 fps, starting at skill t=0.25:
-- frame 12 is near skill t=0.99 (cast 2.19)
-- frames 13-16 move apart during cast 2.25-2.45.
-- Transparency stays steady through the unlatch and fades afterward.
local function clamp(name, diameter)
	return {
		name = name,
		texture = "polar_clamp_flip",
		color = WHITE,
		along = 1,
		-- Centre only 2.2 studs behind the target instead of 3.7.
		-- Keeps the back view strong and the top view less displaced.
		offset = { 0, 2.65, -2.2 },
		upright = true,
		locked = true,
		count = 1,
		delay = 0.25,
		life = { 1.17, 1.17 },
		size = {
			{ 0, diameter * 0.92 },
			{ 0.5, diameter },
			{ 0.87, diameter },
			{ 1, diameter * 0.96 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.24 },
			{ 0.26, 0.13 },
			{ 0.87, 0.13 },
			{ 1, 1 },
		},
		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
			fps = { 15, 15 },
		},
		brightness = 1,
		zOffset = -0.85,
	}
end

-- Small supplementary side profile.
-- Its attachment at x=1.5, z=-0.45 aims inward,
-- making a roughly 73-degree cross-axis plane.
-- It is not another large wall near the camera.
-- Both clips use the same timing and unlatch together.
local function side(name, diameter)
	return {
		name = name,
		texture = "polar_clamp_flip",
		color = WHITE,
		along = 1,
		offset = { 1.5, 2.65, -0.45 },
		upright = "in",
		locked = true,
		count = 1,
		delay = 0.25,
		life = { 1.17, 1.17 },
		size = {
			{ 0, diameter * 0.92 },
			{ 0.5, diameter },
			{ 0.87, diameter },
			{ 1, diameter * 0.96 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.12, 0.72 },
			{ 0.30, 0.62 },
			{ 0.87, 0.62 },
			{ 1, 1 },
		},
		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
			fps = { 15, 15 },
		},
		brightness = 0.85,
		zOffset = -0.75,
	}
end

local function brace(name, sideSign, delay)
	return {
		name = name,
		texture = "polar_rail",
		color = WHITE,
		along = 1,
		offset = { sideSign * 4.0, 2.8, -2.8 },
		count = 1,
		delay = delay,
		life = { 0.62, 0.62 },
		size = {
			{ 0, 1.5 },
			{ 0.34, 2.65 },
			{ 0.7, 2.65 },
			{ 1, 1.55 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.19, 0.1 },
			{ 0.75, 0.19 },
			{ 1, 1 },
		},
		direction = if sideSign < 0 then "Right" else "Left",
		speed = { 2.1, 2.7 },
		spread = { 4, 4 },
		rotation = { sideSign * 26, sideSign * 26 },
		locked = false,
		brightness = 1,
	}
end

-- The approved falling debris remains.
-- A small extra burst at t=0.965 provides a physical steel
-- snap around the target's chest at full lock, visible from
-- the side and top without another emitter.
local function splinters(name, amount, size)
	local fallingFirst = math.floor(amount * 0.7)
	local snap = math.max(2, math.floor(amount * 0.5))
	return {
		name = name,
		texture = "polar_splinters",
		color = WHITE,
		at = "body",
		offset = { 0, 1.55, 0.8 },
		radius = 2.4,
		height = 1.15,
		shape = "Sphere",
		shapeStyle = "Volume",
		bursts = {
			{ 0.965, snap },
			{ 1.15, fallingFirst },
			{ 1.3, amount - fallingFirst },
		},
		life = { 0.57, 0.67 },
		size = {
			{ 0, size * 0.8 },
			{ 0.15, size },
			{ 0.58, size * 0.78 },
			{ 1, size * 0.16 },
		},
		transparency = {
			{ 0, 0.35 },
			{ 0.16, 0.03 },
			{ 0.7, 0.25 },
			{ 1, 1 },
		},
		flipbook = {
			layout = "Grid2x2",
			mode = "Loop",
			fps = { 0, 0 },
			random = true,
		},
		direction = "Bottom",
		speed = { 4.3, 6.6 },
		spread = { 48, 48 },
		accel = { 0, -11, 0 },
		drag = 0.19,
		rotation = { -180, 180 },
		rotSpeed = { -180, 180 },
		locked = false,
		brightness = 1,
		secondary = true,
	}
end

local function upper()
	return {
		name = "upper_crimp",
		texture = "polar_rail",
		color = WHITE,
		along = 1,
		offset = { 0, 5.4, -3.1 },
		count = 1,
		delay = 0.85,
		life = { 0.65, 0.65 },
		size = {
			{ 0, 2.8 },
			{ 0.42, 5.4 },
			{ 0.76, 5.4 },
			{ 1, 3.3 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.24, 0.14 },
			{ 0.73, 0.24 },
			{ 1, 1 },
		},
		direction = "Bottom",
		speed = { 2.3, 2.8 },
		spread = { 0, 0 },
		rotation = { 180, 180 },
		locked = false,
		brightness = 1,
		secondary = true,
	}
end

local function outer(sideSign, delay)
	return {
		name = if sideSign < 0 then "outer_lock_left" else "outer_lock_right",
		texture = "polar_rail",
		color = WHITE,
		along = 1,
		offset = { sideSign * 4.8, 2.7, -3.0 },
		count = 1,
		delay = delay,
		life = { 0.72, 0.72 },
		size = {
			{ 0, 2.8 },
			{ 0.41, 5.3 },
			{ 0.79, 5.3 },
			{ 1, 3.0 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.14, 0.11 },
			{ 0.71, 0.18 },
			{ 1, 1 },
		},
		direction = if sideSign < 0 then "Right" else "Left",
		speed = { 2.0, 2.5 },
		spread = { 0, 0 },
		rotation = { sideSign * 34, sideSign * 34 },
		locked = false,
		brightness = 1,
		secondary = true,
	}
end

local function light(peak)
	return {
		color = { 87, 222, 194 },
		range = 16,
		keys = {
			{ 0, 0 },
			{ 0.42, 0.3 },
			{ 0.57, peak * 0.62 },
			{ 0.98, peak },
			{ 1.48, 0 },
		},
	}
end

return {
	id = "skill.polar_lockstep",
	name = "Polar Lockstep",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = {
		"magnetism",
		"steel",
		"copper",
		"mechanical",
		"lock",
		"ranged",
		"aoe",
	},
	blend = "normal",
	tintable = false,
	duration = 2.0,
	markers = {
		warn = 0,
		contact = 0.57,
		lock = 0.99,
		peak = 0.99,
		unlatch = 1.12,
		release = 1.27,
	},
	defaultVariant = "lv3",
	beams = flight(4),
	pieces = {
		mark("field_mark", 6.4),
		{
			name = "contact",
			texture = "burst_star_c",
			color = CONTACT,
			at = "body",
			offset = { 0, 1.15, -0.35 },
			cast = true,
			-- First contact and a second brief flash at full lock.
			-- Both use the same existing emitter.
			bursts = {
				{ 0.55, 1 },
				{ 0.985, 1 },
			},
			life = { 0.2, 0.2 },
			size = {
				{ 0, 2.3 },
				{ 0.27, 4.0 },
				{ 1, 3.0 },
			},
			transparency = {
				{ 0, 0.48 },
				{ 0.22, 0.13 },
				{ 0.7, 0.6 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.15,
			zOffset = 0.08,
		},
		clamp("main_clamp", 12.8),
		side("cross_axis_lock", 2.9),
		brace("left_brace", -1, 0.7),
		brace("right_brace", 1, 0.77),
		{
			name = "inner_flux_seam",
			texture = "polar_flux_seam",
			color = MINT,
			along = 1,
			offset = { 0, 2.65, -2.05 },
			upright = true,
			locked = true,
			count = 1,
			delay = 0.84,
			life = { 0.43, 0.43 },
			size = {
				{ 0, 2.0 },
				{ 0.38, 4.6 },
				{ 0.77, 4.6 },
				{ 1, 3.2 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.2, 0.19 },
				{ 0.74, 0.18 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.25,
			zOffset = -0.25,
		},
		splinters("metal_fragments", 8, 1.42),
	},
	light = light(1.75),
	variants = {
		lv1 = {
			tier = "mid",
			beams = flight(2),
			drop = {
				"field_mark",
				"main_clamp",
				"cross_axis_lock",
				"left_brace",
				"right_brace",
				"inner_flux_seam",
				"metal_fragments",
			},
			extra = {
				mark("field_lv1", 4.9),
				clamp("clamp_lv1", 8.0),
				side("profile_lv1", 2.1),
				splinters("fragments_lv1", 3, 1.05),
			},
			light = light(0.95),
		},
		lv2 = {
			tier = "mid",
			beams = flight(2),
			drop = {
				"field_mark",
				"main_clamp",
				"cross_axis_lock",
				"inner_flux_seam",
				"metal_fragments",
			},
			extra = {
				mark("field_lv2", 5.7),
				clamp("clamp_lv2", 10.0),
				side("profile_lv2", 2.4),
				splinters("fragments_lv2", 5, 1.2),
			},
			light = light(1.15),
		},
		lv3 = {
			tier = "mid",
		},
		lv4 = {
			tier = "heavy",
			beams = flight(4),
			drop = {
				"field_mark",
				"main_clamp",
				"cross_axis_lock",
				"metal_fragments",
			},
			extra = {
				mark("field_lv4", 7.1),
				clamp("clamp_lv4", 12.85),
				side("profile_lv4", 3.2),
				splinters("fragments_lv4", 11, 1.55),
				upper(),
			},
			light = light(2.05),
		},
		lv5 = {
			tier = "heavy",
			beams = flight(6),
			drop = {
				"field_mark",
				"main_clamp",
				"cross_axis_lock",
				"metal_fragments",
			},
			extra = {
				mark("field_lv5", 8.0),
				clamp("clamp_lv5", 14.7),
				side("profile_lv5", 3.6),
				splinters("fragments_lv5", 14, 1.68),
				upper(),
				outer(-1, 0.79),
				outer(1, 0.86),
			},
			light = light(2.32),
		},
	},
	source = {
		from = "VfxLib fight skills wave 6 set A, review 4 (2026-11-23)",
		art = "ChatGPT polar_rail, polar_clamp_flip, polar_splinters, polar_flux_seam, polar_field_mark; library streak_slash and burst_star_c",
		licence = "Owner-directed original artwork plus existing library assets",
	},
	notes = "Approved charge, rail flight, target floor mark, central opening and falling metal retained. Main clamp 2.2 studs behind target; lv4/lv5 about 15% smaller. Small inward-facing side profile is faint. Second short mint contact and steel splinter snap at full lock; atlas frames 13-16 separate sideways at cast 2.30-2.45 before fade. No runtime additions.",
}
