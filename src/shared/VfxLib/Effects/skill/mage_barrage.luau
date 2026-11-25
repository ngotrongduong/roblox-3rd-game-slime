-- Mage Arcane Barrage, review round 2.
-- ONE spatial orb per play, from the focus to its own target.
-- The first review's white dot concealed the painted mesh.
-- Restore the broad, short and narrow, long proportions of
-- the library's proven Flame Orb method.
-- All swirl strips wear goo_arcane_wisp_strip_clear (the flame wisps' strip baked violet, filling the strip):
-- swirl_a/b were a thin curl in an empty square and showed as lines on the strip (round 2 sheet).
local WAIT = 0.03
local FLIGHT = 0.5
local IMPACT = WAIT + FLIGHT

local HEART = {
	{ 0, { 220, 185, 255 } },
	{ 0.45, { 175, 110, 255 } },
	{ 1, { 130, 60, 240 } },
}

local HALO = {
	{ 0, { 135, 55, 245 } },
	{ 0.35, { 155, 75, 255 } },
	{ 1, { 95, 65, 230 } },
}

local STARS = {
	{ 0, { 245, 230, 255 } },
	{ 0.45, { 195, 145, 255 } },
	{ 1, { 110, 95, 235 } },
}

local function orb(level)
	local mantleSize = ({ 1.15, 1.35, 1.5 })[level]
	local coreSize = ({ 1.0, 1.2, 1.35 })[level]
	local haloSize = ({ 2.5, 2.7, 3.0 })[level]

	local models: { any } = {
		{
			model = "swirl_strip",
			size = mantleSize,
			stretch = if level == 1 then 0.65 else 0.5,
			turn = 0,
			spin = 1.6,
			paint = "goo_arcane_wisp_strip_clear",
		},
	}

	if level >= 2 then
		table.insert(models, {
			model = "swirl_strip",
			size = if level == 3 then 1.3 else 1.13,
			stretch = 0.6,
			turn = 180,
			spin = 1.9,
			paint = "goo_arcane_wisp_strip_clear",
		})

		table.insert(models, {
			model = "swirl_strip",
			size = if level == 3 then 0.5 else 0.45,
			stretch = 4,
			turn = 90,
			spin = -2.4,
			paint = "goo_arcane_wisp_strip_clear",
		})
	end

	if level == 3 then
		table.insert(models, {
			model = "swirl_strip",
			size = 0.4,
			stretch = 5,
			turn = 270,
			spin = -2.8,
			paint = "goo_arcane_wisp_strip_clear",
		})
	end

	local riders: { any } = {
		{
			-- Small, bright centre. Do not pull it in front of
			-- the painted mesh with a large camera offset.
			name = "orb_heart",
			texture = "glow_soft",
			color = HEART,
			locked = true,
			-- (dense and violet like the Flame Orb's core, round 3: at 12 a second it blinked out of some frames and
			-- the near-white heart bleached to a white dot)
			life = { 0.1, 0.14 },
			size = {
				{ 0, coreSize * 1.3 },
				{ 1, coreSize * 1.05 },
			},
			transparency = {
				{ 0, 0.2 },
				{ 1, 0.65 },
			},
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 1,
			stream = {
				from = 0,
				to = FLIGHT,
				rate = { 30, 30 },
				burst = 1,
			},
		},
		{
			-- A wide, saturated violet halo supplies screen-space
			-- readability without replacing the mesh silhouette.
			name = "orb_halo",
			texture = "glow_soft",
			color = HALO,
			locked = true,
			life = { 0.15, 0.18 },
			size = {
				{ 0, haloSize * 0.75 },
				{ 0.25, haloSize },
				{ 0.7, haloSize * 0.95 },
				{ 1, haloSize * 0.7 },
			},
			transparency = {
				{ 0, 0.85 },
				{ 0.25, 0.58 },
				{ 0.7, 0.75 },
				{ 1, 1 },
			},
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1.5 + level * 0.2,
			zOffset = -0.45,
			stream = {
				from = 0,
				to = FLIGHT,
				rate = { 12, 12 },
				burst = 1,
			},
		},
	}

	if level >= 2 then
		local glintSize = if level == 3 then 1.8 else 1.4

		table.insert(riders, {
			name = "stellar_glint",
			texture = "star_flare_big",
			color = STARS,
			locked = true,
			life = { 0.18, 0.2 },
			size = {
				{ 0, glintSize * 0.4 },
				{ 0.3, glintSize },
				{ 0.75, glintSize * 0.65 },
				{ 1, 0.1 },
			},
			transparency = {
				{ 0, 0.7 },
				{ 0.3, 0.15 },
				{ 0.75, 0.4 },
				{ 1, 1 },
			},
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			rotSpeed = { 110, 110 },
			lightEmission = 1,
			brightness = 2.1,
			zOffset = 0.15,
			stream = {
				from = 0,
				to = FLIGHT,
				rate = { 8, 8 },
				burst = 1,
			},
		})
	end

	if level == 3 then
		table.insert(riders, {
			name = "shed_starlight",
			texture = "star_fat",
			color = STARS,
			locked = false,
			direction = "Back",
			life = { 0.2, 0.32 },
			size = {
				{ 0, 0.22 },
				{ 0.25, 0.4 },
				{ 0.65, 0.25 },
				{ 1, 0.04 },
			},
			transparency = {
				{ 0, 0.35 },
				{ 0.25, 0.05 },
				{ 0.7, 0.25 },
				{ 1, 1 },
			},
			speed = { 2.5, 5 },
			spread = { 55, 55 },
			drag = 2,
			rotation = { -180, 180 },
			rotSpeed = { -140, 140 },
			lightEmission = 1,
			brightness = 2.4,
			stream = {
				from = 0,
				to = FLIGHT,
				rate = { 24, 24 },
			},
		})
	end

	local projectile: any = {
		wait = WAIT,
		seconds = FLIGHT,
		arc = 1.6,
		model = models,
		riders = riders,
	}

	if level == 2 then
		projectile.trail = {
			texture = "streak_mist",
			colors = {
				{ 205, 155, 255 },
				{ 140, 75, 245 },
				{ 95, 85, 220 },
			},
			width = 0.45,
			life = 0.16,
			glow = 1.3,
			alpha = 0.3,
			taper = 0.1,
		}
	end

	-- Lv3 spends its four mid-tier beam units on four painted
	-- strips instead of three strips and one Trail. The two
	-- long strips themselves form a counter-rotating tail.
	return projectile
end

local function contact(level)
	local diameter = ({ 0.55, 0.65, 0.75 })[level]

	return {
		{
			name = "terminal_glint",
			texture = "glow_soft",
			color = HEART,
			at = "origin",
			count = 1,
			life = { 0.12, 0.12 },
			size = {
				{ 0, diameter },
				{ 0.25, diameter * 0.8 },
				{ 1, 0.08 },
			},
			transparency = {
				{ 0, 0.25 },
				{ 0.3, 0.5 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			lightEmission = 1,
			brightness = 1.35,
		},
	}
end

return {
	id = "skill.mage_barrage",
	name = "Mage Arcane Barrage",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"mage",
		"arcane",
		"missiles",
		"barrage",
		"violet",
		"blue",
		"ranged",
		"skill",
		"projectile",
	},
	blend = "additive",
	tintable = false,
	markers = {
		loose = WAIT,
		fire = WAIT,
		impact = IMPACT,
		last = IMPACT,
		peak = WAIT + FLIGHT * 0.55,
		full = IMPACT + 0.25,
	},
	projectile = orb(3),
	pieces = contact(3),
	variants = {
		lv1 = {
			tier = "cheap",
			projectile = orb(1),
			pieces = contact(1),
		},
		lv2 = {
			tier = "mid",
			projectile = orb(2),
			pieces = contact(2),
		},
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Mage Arcane Barrage, review round 2, 2026-11-25",
		art = "Models.list.swirl_strip; goo_arcane_wisp_strip_clear (cg_flame_wisp_strip baked violet); library glow_soft, star_flare_big, star_fat and streak_mist",
		licence = "Owner's generated artwork and existing library assets",
	},
	notes = "ONE orb per play. The game staggers three/four/five independent plays. Lv1 has one broad strip and a violet halo; lv2 three strips and a short trail; lv3 four strips with two counter-rotating tails and shed stars. Damage and hit.arcane_orb remain synchronized to markers.impact = 0.53. No duplicate landing burst.",
}
