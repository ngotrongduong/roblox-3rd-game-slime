-- Round 3: Vitriol Shatter.
-- Preserve the successful 3D falling flask and floor puddle.
-- Synchronize the splash envelopes at all three levels:
-- every splash is at full size within 0.08 s of impact.
-- Hold the full silhouette briefly for a reliable peak review.

local WAIT = 0.03
local FLIGHT = 0.70
local IMPACT = WAIT + FLIGHT

local GREEN = {
	{ 0, { 220, 255, 155 } },
	{ 0.35, { 145, 250, 65 } },
	{ 1, { 65, 175, 35 } },
}

local GLASS = {
	{ 0, { 245, 255, 245 } },
	{ 1, { 160, 235, 205 } },
}

local function markers(level: number): { [string]: number }
	local last = if level == 1 then 0.91 else 1.09
	return {
		throw = 0.03,
		impact = IMPACT,
		last = last,
		-- 0.12 s after impact: inside the full-size hold
		-- of the main splash, with glass and vapour visible.
		peak = IMPACT + 0.12,
		full = last + 4,
	}
end

local function projectile(level: number): any
	local spin = ({ 1.35, 1.65, 1.9 })[level]
	local turn = 25

	local models: { any } = if level == 1
		then {
			{
				model = "goo_flask_potion",
				size = 1.7,
				color = { 120, 255, 65 },
				spin = spin,
				turn = turn,
			},
		}
		else {
			{
				model = "goo_flask_glass",
				size = 2,
				color = { 185, 255, 225 },
				spin = spin,
				turn = turn,
			},
			{
				model = "goo_flask_potion",
				size = 1.56,
				color = { 120, 255, 60 },
				spin = spin,
				turn = turn,
			},
		}

	local out: any = {
		wait = WAIT,
		seconds = FLIGHT,
		arc = 0.45,
		ease = "in",
		model = models,
	}

	if level == 3 then
		out.trail = {
			texture = "streak_mist",
			colors = {
				{ 210, 255, 175 },
				{ 100, 225, 65 },
			},
			width = 0.32,
			life = 0.18,
			glow = 1,
			alpha = 0.2,
			taper = 0.15,
		}
	end

	return out
end

local function pieces(level: number): { any }
	local shardSize = ({ 0.55, 0.65, 0.72 })[level]
	local splashSize = ({ 5, 5.5, 6 })[level]
	local puddleSize = ({ 3.5, 4.8, 6 })[level]

	local out: { any } = {
		{
			-- Immediate liquid shatter.
			-- Identical normalized envelope at every level.
			-- 0.65 * 0.12 = 0.078 s to reach full size.
			-- Hold full size until 0.65 * 0.34 = 0.221 s.
			-- This keeps the complete silhouette visible
			-- despite small differences in Studio stepping.
			name = "acid_splash",
			texture = "acidSplat",
			role = "keep",
			at = "body",
			offset = { 0, 0.15, 0 },
			count = 1,
			delay = 0,
			life = { 0.65, 0.65 },
			size = {
				{ 0, splashSize * 0.62 },
				{ 0.06, splashSize * 0.88 },
				{ 0.12, splashSize },
				{ 0.34, splashSize },
				{ 0.55, splashSize * 0.93 },
				{ 0.82, splashSize * 0.77 },
				{ 1, splashSize * 0.65 },
			},
			transparency = {
				{ 0, 0.12 },
				{ 0.06, 0.03 },
				{ 0.12, 0.02 },
				{ 0.34, 0.02 },
				{ 0.65, 0.25 },
				{ 1, 1 },
			},
			rotation = { -18, 18 },
			lightEmission = 0,
			zOffset = 0.25,
		},
		{
			name = "glass_fragments",
			texture = "goo_glass_shard",
			color = GLASS,
			at = "body",
			count = ({ 9, 14, 24 })[level],
			life = { 0.40, 0.68 },
			size = {
				{ 0, shardSize * 0.9 },
				{ 0.12, shardSize },
				{ 0.7, shardSize * 0.85 },
				{ 1, shardSize * 0.45 },
			},
			transparency = {
				{ 0, 0.05 },
				{ 0.55, 0.12 },
				{ 0.8, 0.4 },
				{ 1, 1 },
			},
			direction = "Top",
			speed = { 6.5, 12.5 },
			spread = { 78, 78 },
			accel = { 0, -26, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -280, 280 },
			lightEmission = 0.25,
			brightness = 1.6,
			zOffset = 0.15,
		},
		{
			-- Preserve the successful floor reaction.
			-- Its slower spread follows the initial shatter,
			-- rather than competing with the impact flash.
			name = "corrosive_puddle",
			texture = "goo_acid_puddle",
			role = "keep",
			at = "ground",
			offset = { 0, 0.04, 0 },
			flat = true,
			count = 1,
			delay = 0.03,
			life = { 3.97, 3.97 },
			size = {
				{ 0, puddleSize * 0.35 },
				{ 0.045, puddleSize * 0.8 },
				{ 0.18, puddleSize },
				{ 0.5, puddleSize * 0.97 },
				{ 0.75, puddleSize * 0.90 },
				{ 1, puddleSize * 0.75 },
			},
			transparency = {
				{ 0, 0.65 },
				{ 0.045, 0.05 },
				{ 0.45, 0.12 },
				{ 0.75, 0.35 },
				{ 1, 1 },
			},
			rotation = { -180, 180 },
			lightEmission = 0,
		},
	}

	if level >= 2 then
		local bubbleSize = if level == 2 then 0.58 else 0.72

		table.insert(out, {
			name = "rising_bubbles",
			texture = "bubble_gloss",
			color = GREEN,
			at = "ground",
			offset = { 0, 0.2, 0 },
			radius = if level == 2 then 1.7 else 2.2,
			height = 0.18,
			shape = "Disc",
			direction = "Top",
			life = { 0.35, 0.6 },
			size = {
				{ 0, bubbleSize * 0.3 },
				{ 0.55, bubbleSize },
				{ 1, bubbleSize * 0.75 },
			},
			transparency = {
				{ 0, 0.55 },
				{ 0.2, 0.1 },
				{ 0.75, 0.15 },
				{ 1, 1 },
			},
			speed = { 1.3, 2.6 },
			spread = { 25, 25 },
			lightEmission = 0.25,
			brightness = 1.4,
			bursts = if level == 2
				then {
					{ 0.06, 5 },
					{ 0.52, 4 },
					{ 1.15, 3 },
					{ 1.95, 2 },
					{ 2.85, 1 },
				}
				else {
					{ 0.04, 7 },
					{ 0.42, 5 },
					{ 0.95, 4 },
					{ 1.60, 3 },
					{ 2.40, 2 },
					{ 3.15, 1 },
				},
		})

		local heatSize = if level == 2 then 2.3 else 2.8

		table.insert(out, {
			name = "hissing_vapour",
			texture = "goo_heat_curl_flip",
			color = {
				{ 0, { 215, 255, 165 } },
				{ 1, { 115, 210, 85 } },
			},
			at = "ground",
			offset = { 0, 0.25, 0 },
			radius = if level == 2 then 1.8 else 2.4,
			height = 0.2,
			shape = "Disc",
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.55, 0.8 },
			size = {
				{ 0, heatSize * 0.4 },
				{ 0.4, heatSize },
				{ 1, heatSize * 0.75 },
			},
			transparency = {
				{ 0, 0.6 },
				{ 0.25, 0.05 },
				{ 0.7, 0.25 },
				{ 1, 1 },
			},
			speed = { 1.2, 2.4 },
			spread = { 20, 20 },
			rotation = { -20, 20 },
			rotSpeed = { -20, 20 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = if level == 2 then 2.6 else 3.2,
			bursts = if level == 2
				then {
					{ 0.08, 2 },
					{ 0.55, 2 },
					{ 1.05, 2 },
					{ 1.65, 1 },
					{ 2.30, 1 },
				}
				else {
					{ 0.06, 4 },
					{ 0.42, 3 },
					{ 0.85, 3 },
					{ 1.35, 2 },
					{ 1.95, 2 },
					{ 2.65, 1 },
				},
			secondary = true,
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "liquid_spray",
			texture = "acidDrop",
			role = "keep",
			at = "body",
			count = 16,
			life = { 0.35, 0.55 },
			size = {
				{ 0, 0.52 },
				{ 0.75, 0.38 },
				{ 1, 0.12 },
			},
			transparency = {
				{ 0, 0.1 },
				{ 0.7, 0.15 },
				{ 1, 1 },
			},
			orientation = "VelocityParallel",
			direction = "Top",
			speed = { 4.5, 9 },
			spread = { 78, 78 },
			accel = { 0, -19, 0 },
			lightEmission = 0,
		})

		table.insert(out, {
			name = "perimeter_foam",
			texture = "acid_fizz_flip",
			color = GREEN,
			at = "ground",
			offset = { 0, 0.15, 0 },
			radius = 2.4,
			height = 0.2,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			life = { 0.4, 0.65 },
			size = {
				{ 0, 0.45 },
				{ 0.45, 1.2 },
				{ 1, 0.65 },
			},
			transparency = {
				{ 0, 0.6 },
				{ 0.25, 0.12 },
				{ 1, 1 },
			},
			speed = { 0.35, 0.9 },
			spread = { 30, 30 },
			rotation = { -35, 35 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.15,
			bursts = {
				{ 0.12, 4 },
				{ 0.48, 3 },
				{ 1.05, 3 },
				{ 1.85, 2 },
				{ 2.85, 1 },
			},
			secondary = true,
		})
	end

	return out
end

return {
	id = "skill.alchemist_acid_rain",
	name = "Alchemist Acid Rain",
	kind = "skill",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = {
		"alchemist",
		"acid",
		"flask",
		"rain",
		"green",
		"aoe",
		"bubbles",
		"glass",
		"skill",
	},
	blend = "normal+bloom",
	tintable = false,
	markers = markers(3),
	projectile = projectile(3),
	pieces = pieces(3),
	variants = {
		lv1 = {
			tier = "cheap",
			markers = markers(1),
			projectile = projectile(1),
			pieces = pieces(1),
		},
		lv2 = {
			tier = "mid",
			markers = markers(2),
			projectile = projectile(2),
			pieces = pieces(2),
		},
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, Acid Rain rebuild, 2026-11-25, review round 3",
		art = "owner's acidSplat and acidDrop; goo_flask_glass and goo_flask_potion statues; ChatGPT goo_glass_shard, goo_acid_puddle and goo_heat_curl_flip; library bubble_gloss, acid_fizz_flip and streak_mist",
		licence = "owner's art and library assets",
	},
	notes = "ONE flask per play, opts.from = sky above landing spot. Flight unchanged. Impact 0.73 s; all splash sizes reach maximum at 0.808 s and hold through 0.951 s. New peak 0.85 s. All layer names retained.",
}
