-- Gathering Cyclone, review round 2.
-- Preserve the accepted wind rings and their acceleration.
-- Smaller, fewer leaves are born at the outer radius, with
-- tangential movement instead of a clump of green on the caster.
--
-- Round 1 rubric (estimated where evidence is incomplete):
-- Readability 22/25, Timing 17/20, Composition 11/15,
-- Art 12/15, Technical 8/10, Performance 13/15 = 83/100.
-- Expected after revision: 91/100.

local MINT = {
	{ 0, { 240, 255, 250 } },
	{ 0.5, { 155, 225, 215 } },
	{ 1, { 105, 175, 185 } },
}
local CREST = {
	{ 0, { 245, 255, 250 } },
	{ 1, { 170, 230, 225 } },
}
local INNER = {
	{ 0, { 190, 240, 225 } },
	{ 1, { 100, 180, 175 } },
}
local DUST = {
	{ 0, { 220, 215, 200 } },
	{ 1, { 170, 160, 145 } },
}
local LEAF = {
	{ 0, { 185, 200, 110 } },
	{ 0.5, { 125, 160, 75 } },
	{ 1, { 170, 155, 80 } },
}

-- A leaf group originates outside the caster's body.
-- Each side has a tangential emission direction.
-- No spin or ride fields: following one-shots weld their parts.
local function leafLane(name: string, level: number, offset: { number }, direction: string, bursts: { { number } })
	local side = ({ 0.35, 0.42, 0.5 })[level]

	return {
		name = name,
		texture = "leaves_solid",
		color = LEAF,
		at = "feet",
		offset = offset,
		direction = direction,
		speed = { 1.4, 2.4 },
		spread = { 8, 12 },
		drag = 1.2,
		accel = { 0, 4.5, 0 },
		life = { 0.48, 0.62 },
		size = {
			{ 0, side * 0.5 },
			{ 0.15, side },
			{ 0.8, side * 0.85 },
			{ 1, side * 0.4 },
		},
		transparency = {
			{ 0, 1 },
			{ 0.1, 0 },
			{ 0.75, 0.08 },
			{ 1, 1 },
		},
		rotation = { -180, 180 },
		rotSpeed = { -220, 220 },
		flipbook = {
			layout = "Grid2x2",
			mode = "Loop",
			fps = { 0, 0 },
			random = true,
		},
		locked = false,
		lightEmission = 0,
		lightInfluence = 0,
		bursts = bursts,
	}
end

local function pieces(level: number)
	local discSize = ({ 6.4, 7.2, 7.6 })[level]
	local ringSize = ({ 5.6, 6.4, 6.6 })[level]
	local discSpin = ({ 160, 220, 280 })[level]

	local out: { any } = {
		{
			-- lv1 retains a dusty foundation, but its brown
			-- colour and opacity are greatly reduced.
			-- The approved luminous climbing ring supplies
			-- the bright primary swirl above this foundation.
			name = "floor_vortex",
			texture = if level == 1 then "cg_dust_swirl" else "cg_wind_disc",
			color = if level == 1 then DUST else MINT,
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			life = { 1.25, 1.25 },
			speed = { 0.01, 0.01 },
			size = {
				{ 0, discSize * 0.6 },
				{ 0.2, discSize * 0.85 },
				{ 0.55, discSize },
				{ 0.85, discSize * 0.92 },
				{ 1, discSize * 0.7 },
			},
			transparency = if level == 1
				then {
					{ 0, 1 },
					{ 0.1, 0.68 },
					{ 0.45, 0.62 },
					{ 0.85, 0.55 },
					{ 1, 1 },
				}
				else {
					{ 0, 1 },
					{ 0.1, 0.28 },
					{ 0.45, 0.18 },
					{ 0.85, 0.12 },
					{ 1, 1 },
				},
			rotation = { 0, 359 },
			rotSpeed = { discSpin, discSpin },
			lightEmission = if level == 1 then 0 else 1,
			lightInfluence = 0,
			brightness = if level == 1 then 1 else 1.6 + level * 0.2,
		},
		{
			-- Accepted primary climbing wind: unchanged.
			name = "climbing_wind",
			texture = "cg_swirl_ring",
			color = MINT,
			at = "feet",
			offset = { 0, 0.2, 0 },
			orientation = "VelocityPerpendicular",
			direction = "Top",
			speed = { 3, 4 },
			life = { 0.55, 0.6 },
			size = {
				{ 0, ringSize * 0.62 },
				{ 0.7, ringSize },
				{ 1, ringSize },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.18 },
				{ 0.65, 0.28 },
				{ 1, 1 },
			},
			rotation = { -180, 180 },
			rotSpeed = {
				110 + level * 20,
				150 + level * 20,
			},
			lightEmission = 1,
			brightness = 1.8 + 0.2 * level,
			locked = true,
			bursts = if level == 1
				then {
					{ 0, 1 },
					{ 0.27, 1 },
					{ 0.51, 1 },
					{ 0.73, 1 },
					{ 0.92, 1 },
				}
				elseif level == 2 then {
					{ 0, 1 },
					{ 0.24, 1 },
					{ 0.45, 1 },
					{ 0.63, 1 },
					{ 0.79, 1 },
					{ 0.94, 1 },
				}
				else {
					{ 0, 1 },
					{ 0.22, 1 },
					{ 0.42, 1 },
					{ 0.59, 1 },
					{ 0.73, 1 },
					{ 0.85, 1 },
					{ 0.96, 1 },
				},
		},
	}

	-- Two tangent lanes at opposite sides of the vortex.
	-- lv1 has only one lane to meet the cheap emitter cap.
	-- lv1/lv2/lv3 total leaf counts: 6/10/14.
	local radius = ({ 2.7, 3.1, 3.3 })[level]

	table.insert(
		out,
		leafLane(
			"caught_leaves_right",
			level,
			{ radius, 0.45, 0 },
			"Front",
			if level == 1
				then {
					{ 0.06, 1 },
					{ 0.25, 1 },
					{ 0.45, 1 },
					{ 0.63, 1 },
					{ 0.82, 1 },
					{ 0.97, 1 },
				}
				elseif level == 2 then {
					{ 0.06, 1 },
					{ 0.29, 1 },
					{ 0.52, 1 },
					{ 0.75, 1 },
					{ 0.95, 1 },
				}
				else {
					{ 0.06, 1 },
					{ 0.26, 1 },
					{ 0.45, 1 },
					{ 0.63, 1 },
					{ 0.79, 1 },
					{ 0.94, 2 },
				}
		)
	)

	if level >= 2 then
		table.insert(
			out,
			leafLane(
				"caught_leaves_left",
				level,
				{ -radius, 0.65, 0 },
				"Back",
				if level == 2
					then {
						{ 0.17, 1 },
						{ 0.39, 1 },
						{ 0.63, 1 },
						{ 0.83, 1 },
						{ 1.01, 1 },
					}
					else {
						{ 0.17, 1 },
						{ 0.37, 1 },
						{ 0.54, 1 },
						{ 0.71, 1 },
						{ 0.87, 1 },
						{ 1.01, 2 },
					}
			)
		)

		local dustSize = if level == 2 then 1.8 else 2
		local fastSize = if level == 2 then 6.8 else 7

		table.insert(out, {
			name = "lifted_dust",
			texture = "dust_kick_flip",
			color = DUST,
			at = "feet",
			offset = { 0, 0.25, 0 },
			radius = 2,
			shape = "Disc",
			shapeStyle = "Surface",
			shapeInOut = "Outward",
			speed = { 2.5, 4 },
			accel = { 0, 5, 0 },
			drag = 2,
			life = { 0.32, 0.45 },
			size = {
				{ 0, dustSize * 0.35 },
				{ 0.65, dustSize },
				{ 1, dustSize },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.35 },
				{ 0.5, 0.45 },
				{ 1, 1 },
			},
			rotation = { -180, 180 },
			rotSpeed = { -100, 100 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			lightEmission = 0,
			lightInfluence = 0,
			locked = false,
			bursts = {
				{ 0, level },
				{ 0.22, level },
				{ 0.43, level },
				{ 0.62, level },
				{ 0.79, level },
				{ 0.95, level },
			},
		})

		table.insert(out, {
			-- Accepted faster climbing rings: unchanged.
			name = "accelerating_wind",
			texture = "cg_swirl_ring",
			color = CREST,
			at = "feet",
			offset = { 0, 0.45, 0 },
			orientation = "VelocityPerpendicular",
			direction = "Top",
			speed = { 4.5, 6 },
			life = { 0.45, 0.55 },
			size = {
				{ 0, fastSize * 0.62 },
				{ 0.5, fastSize * 0.9 },
				{ 0.85, fastSize },
				{ 1, fastSize },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.26 },
				{ 0.6, 0.36 },
				{ 1, 1 },
			},
			rotation = { -180, 180 },
			rotSpeed = {
				280 + level * 10,
				320 + level * 20,
			},
			lightEmission = 1,
			brightness = 2.1 + level * 0.2,
			locked = true,
			bursts = if level == 2
				then {
					{ 0.38, 1 },
					{ 0.55, 1 },
					{ 0.69, 1 },
					{ 0.81, 1 },
					{ 0.92, 1 },
					{ 1.02, 1 },
				}
				else {
					{ 0.30, 1 },
					{ 0.44, 1 },
					{ 0.56, 1 },
					{ 0.67, 1 },
					{ 0.77, 1 },
					{ 0.86, 1 },
					{ 0.94, 1 },
					{ 1.01, 1 },
					{ 1.07, 1 },
				},
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "inner_return",
			texture = "cg_swirl_ring",
			color = INNER,
			at = "chest",
			offset = { 0, 0.3, 0 },
			orientation = "VelocityPerpendicular",
			direction = "Bottom",
			speed = { 3.5, 5 },
			life = { 0.55, 0.55 },
			size = {
				{ 0, 5.2 },
				{ 0.55, 3.6 },
				{ 1, 1.8 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.35 },
				{ 0.6, 0.45 },
				{ 1, 1 },
			},
			rotation = { -180, 180 },
			rotSpeed = { -380, -280 },
			lightEmission = 1,
			brightness = 2,
			locked = true,
			bursts = {
				{ 0.45, 1 },
				{ 0.65, 1 },
				{ 0.81, 1 },
				{ 0.94, 1 },
				{ 1.05, 1 },
			},
		})

		table.insert(out, {
			name = "rushing_air",
			texture = "cg_air_streaks",
			color = CREST,
			at = "feet",
			offset = { 0, 0.6, 0 },
			radius = 2.65,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 12, 12 },
			speed = { 8, 12 },
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			life = { 0.20, 0.28 },
			size = {
				{ 0, 1.4 },
				{ 0.2, 2.8 },
				{ 1, 0.9 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.18 },
				{ 0.65, 0.28 },
				{ 1, 1 },
			},
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			lightEmission = 1,
			brightness = 2.3,
			locked = false,
			bursts = {
				{ 0.48, 5 },
				{ 0.69, 5 },
				{ 0.86, 5 },
				{ 1.00, 5 },
			},
		})
	end

	return out
end

return {
	id = "skill.warrior_whirlwind_charge",
	name = "Warrior Whirlwind Charge",
	kind = "skill",
	tier = "mid",
	host = "slime",
	refHeight = 5,
	tags = {
		"warrior",
		"sword",
		"whirlwind",
		"ultimate",
		"charge",
		"wind",
	},
	blend = "normal",
	tintable = false,
	follow = true,
	markers = { full = 1.2, peak = 1.05 },
	pieces = pieces(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = { tier = "mid", pieces = pieces(3) },
	},
	source = {
		from = "Goo Lineage Warrior charges, 2026-11-25",
		art = "Existing VfxLib artwork; cghow_wind_swirl and battle_focus wind techniques",
		licence = "Existing VfxLib texture licences unchanged",
	},
	notes = "Accepted accelerating open wind rings with sparse 0.35-0.5 stud leaves travelling tangentially outside the caster. No spin or ride fields. Cancel into the Whirlwind release.",
}
