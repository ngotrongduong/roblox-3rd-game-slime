-- Crushing Weight, review round 3.
-- Round 2: 80/100. Expected round 3: 89/100.
--
-- Preserve the accepted ground fractures and lifted stone art.
-- Replace the plain circular outline with an organic contracting
-- pressure vortex, and keep stone fragments outside the body's
-- central silhouette.

local CRIMSON = {
	{ 0, { 165, 15, 30 } },
	{ 0.55, { 240, 45, 55 } },
	{ 1, { 255, 120, 85 } },
}
local PRESSURE = {
	{ 0, { 255, 95, 65 } },
	{ 0.4, { 235, 40, 45 } },
	{ 1, { 155, 15, 30 } },
}
local HOT = {
	{ 0, { 255, 210, 165 } },
	{ 0.5, { 255, 90, 65 } },
	{ 1, { 190, 15, 30 } },
}
local STONE = { 195, 185, 175 }
local WEAPON = { 1.05, 0.65, -1.4 }

local function stoneLane(name: string, level: number, side: number, fine: boolean)
	local stoneSize = if fine then 0.35 else ({ 0.55, 0.62, 0.70 })[level]

	local radius = if fine then 3.15 else ({ 2.6, 2.75, 2.9 })[level]

	return {
		name = name,
		texture = "cg_grit_chunks",
		color = STONE,
		at = "feet",
		offset = { radius * side, 0.35, -0.4 },
		direction = "Top",
		speed = if fine then { 3.4, 4.5 } else { 1.7, 2.9 },
		spread = { 8, 8 },
		drag = if fine then 0.9 else 0.6,
		accel = { side * 0.8, 1.1, 0 },
		life = if fine then { 0.4, 0.5 } else { 0.60, 0.75 },
		size = {
			{ 0, stoneSize * 0.4 },
			{ 0.12, stoneSize },
			{ 0.8, stoneSize },
			{ 1, stoneSize * 0.65 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.1, 0 },
			{ 0.78, 0.08 },
			{ 1, 1 },
		},
		rotation = { -180, 180 },
		rotSpeed = if fine then { -220, 220 } else { -110, 130 },
		flipbook = {
			layout = "Grid2x2",
			mode = "Loop",
			fps = { 0, 0 },
			random = true,
		},
		lightEmission = 0,
		lightInfluence = 0,
		locked = false,
		bursts = if fine
			then {
				{ 0.10, 2 },
				{ 0.28, 2 },
				{ 0.48, 2 },
			}
			elseif level == 1 then {
				{ 0, 2 },
				{ 0.19, 2 },
				{ 0.40, 3 },
			}
			elseif level == 2 then {
				{ 0, 2 },
				{ 0.18, 2 },
				{ 0.38, 2 },
			}
			else {
				{ 0, 2 },
				{ 0.16, 3 },
				{ 0.38, 3 },
			},
	}
end

local function pieces(level: number)
	local ringSize = ({ 4.6, 5.2, 5.6 })[level]
	local crackSize = ({ 5.4, 6.2, 6.8 })[level]

	local out: { any } = {
		{
			-- Reuse the proven organic wind-ring art, but reverse
			-- its size motion: large at birth, shrinking inward.
			-- Its broken sweeping strokes communicate compression
			-- more clearly than the previous perfect circle.
			name = "blade_compression",
			texture = "cg_swirl_ring",
			color = CRIMSON,
			at = "body",
			offset = WEAPON,
			direction = "Front",
			orientation = "VelocityPerpendicular",
			speed = { 0.01, 0.01 },
			locked = true,
			life = { 0.40, 0.40 },
			size = {
				{ 0, ringSize },
				{ 0.2, ringSize * 0.88 },
				{ 0.5, ringSize * 0.62 },
				{ 0.8, ringSize * 0.30 },
				{ 1, ringSize * 0.12 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.18 },
				{ 0.5, 0.08 },
				{ 0.78, 0.12 },
				{ 1, 1 },
			},
			rotation = { 0, 180 },
			rotSpeed = {
				-170 - level * 35,
				-130 - level * 25,
			},
			lightEmission = 1,
			brightness = 1.9 + level * 0.35,
			zOffset = 1.2,
			bursts = if level == 1
				then { { 0, 1 }, { 0.25, 1 }, { 0.53, 1 } }
				elseif level == 2 then { { 0, 1 }, { 0.22, 1 }, { 0.45, 1 }, { 0.59, 1 } }
				else { { 0, 1 }, { 0.20, 1 }, { 0.40, 1 }, { 0.58, 1 } },
		},
		{
			-- Accepted ground crack: unchanged from round 2.
			name = "pressure_fracture",
			texture = "cg_ground_crack",
			color = CRIMSON,
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, crackSize * 0.45 },
				{ 0.35, crackSize * 0.8 },
				{ 0.78, crackSize },
				{ 1, crackSize },
			},
			transparency = {
				{ 0, 1 },
				{ 0.14, 0.42 },
				{ 0.48, 0.32 },
				{ 0.82, 0.12 },
				{ 1, 0.8 },
			},
			rotation = { 0, 359 },
			lightEmission = 1,
			brightness = 1.5 + level * 0.25,
		},
	}

	-- Explicit lateral lanes, rather than a large emission disc.
	-- Avoid opaque rocks crossing the caster's face.
	-- lv1 uses one lane to stay inside three emitters.
	table.insert(out, stoneLane("levitating_stones_right", level, 1, false))

	if level >= 2 then
		table.insert(out, stoneLane("levitating_stones_left", level, -1, false))

		local pressureSize = if level == 2 then 2.5 else 2.8
		local coreSize = if level == 2 then 2.2 else 2.5

		table.insert(out, {
			name = "pressure_gather",
			texture = "cg_air_streaks",
			color = PRESSURE,
			at = "body",
			offset = WEAPON,
			radius = 2.15 + level * 0.1,
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Inward",
			speed = { 7, 10 },
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			life = { 0.22, 0.28 },
			size = {
				{ 0, pressureSize },
				{ 1, pressureSize * 0.25 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.17, 0.1 },
				{ 0.7, 0.12 },
				{ 1, 1 },
			},
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			lightEmission = 1,
			brightness = 1.5 + level * 0.3,
			locked = true,
			bursts = if level == 2
				then {
					{ 0, 3 },
					{ 0.15, 4 },
					{ 0.30, 5 },
					{ 0.43, 6 },
					{ 0.56, 6 },
				}
				else {
					{ 0, 4 },
					{ 0.15, 5 },
					{ 0.30, 6 },
					{ 0.43, 7 },
					{ 0.56, 8 },
				},
		})

		table.insert(out, {
			name = "crimson_core",
			texture = "glow_soft",
			color = CRIMSON,
			at = "body",
			offset = WEAPON,
			locked = true,
			count = 1,
			life = { 0.85, 0.85 },
			size = {
				{ 0, coreSize },
				{ 0.65, coreSize * 0.65 },
				{ 1, coreSize * 0.5 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.65 },
				{ 0.7, 0.32 },
				{ 0.9, 0.2 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 1.2,
		})

		local lineSize = if level == 2 then 2.8 else 3.2

		table.insert(out, {
			name = "steel_red_edge",
			texture = "flare_line_e",
			color = HOT,
			at = "body",
			offset = WEAPON,
			locked = true,
			life = { 0.28, 0.28 },
			size = {
				{ 0, lineSize * 0.45 },
				{ 0.25, lineSize },
				{ 1, 0.1 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.05 },
				{ 0.6, 0.25 },
				{ 1, 1 },
			},
			rotation = { 65, 65 },
			rotSpeed = { -40, -40 },
			zOffset = 1.6,
			lightEmission = 1,
			brightness = 2.3 + level * 0.2,
			bursts = if level == 2 then { { 0.08, 1 }, { 0.58, 1 } } else { { 0.08, 1 }, { 0.34, 1 }, { 0.58, 1 } },
		})
	end

	if level == 3 then
		table.insert(out, {
			-- A second inward pressure current, turned across
			-- the primary ring. The two orientations add depth
			-- without restoring a camera-facing circle.
			name = "cross_pressure",
			texture = "cg_swirl_ring",
			color = HOT,
			at = "body",
			offset = WEAPON,
			direction = "Right",
			orientation = "VelocityPerpendicular",
			speed = { 0.01, 0.01 },
			locked = true,
			life = { 0.34, 0.34 },
			size = {
				{ 0, 4.2 },
				{ 0.4, 3.0 },
				{ 0.8, 1.1 },
				{ 1, 0.2 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.30 },
				{ 0.6, 0.15 },
				{ 1, 1 },
			},
			rotation = { 0, 180 },
			rotSpeed = { 240, 300 },
			lightEmission = 1,
			brightness = 2.2,
			zOffset = 1.2,
			bursts = {
				{ 0.16, 1 },
				{ 0.38, 1 },
				{ 0.56, 1 },
			},
		})
	end

	return out
end

local function beams(level: number)
	local width = ({ 0.48, 0.65, 0.85 })[level]

	return {
		{
			name = "compressed_blade_edge",
			texture = "slash_steel",
			colors = {
				{ 160, 15, 30 },
				{ 245, 50, 55 },
				{ 255, 170, 125 },
			},
			from = { 0.8, 0, -1.4 },
			to = { 1.45, 2.35, -1.7 },
			bulge = { 0.18, 0, -0.1 },
			width = { width, width * 0.35 },
			delay = 0.02,
			life = 0.80,
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.6 },
				{ 0.45, 0.25 },
				{ 0.82, 0.05 },
				{ 1, 0.35 },
			},
			grow = {
				{ 0, 0.65 },
				{ 0.45, 1 },
				{ 1, 0.85 },
			},
			edge = { 0.2, 0.3 },
			segments = 12,
			glow = 1.8 + level * 0.25,
		},
	}
end

return {
	id = "skill.warrior_breaker_charge",
	name = "Warrior Breaker Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = {
		"warrior",
		"sword",
		"breaker",
		"charge",
		"crimson",
		"stone",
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
		art = "Existing cg_swirl_ring, cg_ground_crack, slash_steel and grit artwork",
		licence = "Existing VfxLib texture licences unchanged",
	},
	notes = "Organic crimson pressure currents rotate and contract into the weapon. Smaller stones rise outside the body from lateral lanes. Ground cracks retain the accepted round-2 appearance. Cancel as Breaker fires.",
}
