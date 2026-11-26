-- Monster Lob: what a dungeon boss throws in a high arc for the travel time of a lobbed special (Goo Lineage V2, step 4,
-- 2026-11-26), one variant each, each its own thing in the air. Played at the landing spot with opts.from = the boss's
-- mouth; it flies about 0.3 s, and where it lands skill.monster_special of the same variant bursts (played by the game
-- at the landing), so nothing here lands: the only other piece is the puff it leaves the mouth with. Numbers are studs
-- on a 5-stud box (the game scales them by the boss's size); the arc's height is studs and is not scaled.
-- Solid pictures first, a little light at most, so they read on the bright Meadow.
local FOUR = { layout = "Grid4x4", mode = "OneShot" }
local FLIGHT = 0.3
local SPILL = 0.6 -- (veil_spill's slower heave)

-- the puff it leaves the mouth with (timed from the cast, at the caster)
local function launch(name, texture, color, size, over)
	local piece = {
		name = name,
		texture = texture,
		color = color,
		caster = { 0, 0, 0 },
		cast = true,
		orientation = "FacingCameraWorldUp",
		count = 2,
		life = { 0.3, 0.4 },
		size = { { 0, size * 0.4 }, { 1, size } },
		transparency = { { 0, 0.25 }, { 0.3, 0.2 }, { 1, 1 } },
		speed = { 0.5, 1.5 },
		spread = { 180, 180 },
		rotation = { 0, 359 },
		flipbook = FOUR,
		zOffset = 1,
	}
	for key, value in over or {} do
		-- (a field set to false is taken off)
		if value == false then
			piece[key] = nil
		else
			piece[key] = value
		end
	end
	return piece
end

local variants = {
	-- pollen_volley (Mossgorge): a glossy green pollen pod tumbling up and over, shedding yellow-green pollen behind it
	pollen_volley = {
		projectile = {
			name = "pod",
			texture = "bubble_gloss",
			color = { { 145, 200, 60 }, { 120, 175, 50 } },
			size = { { 0, 1.5 }, { 1, 1.7 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			lightEmission = 0.1,
			zOffset = 2,
			seconds = FLIGHT,
			arc = 5,
			riders = {
				{
					name = "pollen",
					texture = "dot_round",
					color = { { 235, 250, 130 }, { 205, 230, 90 } },
					life = { 0.3, 0.5 },
					size = { { 0, 0.5 }, { 1, 0.1 } },
					transparency = { { 0, 0 }, { 1, 0.4 } },
					speed = { 0.5, 1.5 },
					spread = { 180, 180 },
					accel = { 0, 1, 0 },
					lightEmission = 0.3,
					stream = { from = 0, to = FLIGHT, rate = { 40, 40 } },
				},
			},
		},
		pieces = {
			launch(
				"puff",
				"smoke_puff_solid_flip",
				{ { 215, 235, 95 }, { 180, 215, 70 } },
				2.2,
				{ lightEmission = 0.1 }
			),
		},
	},
	-- buried_seed (Thornmaw): a dark seed spat in a high arc, its point trailing, earth crumbs falling off behind it
	buried_seed = {
		projectile = {
			name = "seed",
			texture = "droplet_gloss",
			color = { { 90, 64, 38 }, { 65, 46, 28 } },
			size = { { 0, 1.1 }, { 1, 1.2 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotation = { 180, 180 },
			zOffset = 2,
			seconds = FLIGHT,
			arc = 5,
			riders = {
				{
					name = "crumbs",
					texture = "dust_specks_flip",
					color = { 115, 85, 52 },
					life = { 0.3, 0.45 },
					size = { { 0, 0.7 }, { 1, 0.3 } },
					transparency = { { 0, 0.1 }, { 1, 1 } },
					speed = { 0.3, 1 },
					spread = { 180, 180 },
					accel = { 0, -8, 0 },
					flipbook = FOUR,
					stream = { from = 0, to = FLIGHT, rate = { 30, 30 } },
				},
			},
		},
		pieces = {
			launch("spit", "smoke_puff_solid_flip", { { 160, 190, 90 }, { 135, 160, 75 } }, 1.8),
		},
	},
	-- veil_spill (the Mushroom Grove's Veilgullet): the owner's glossy blob of toxic slime heaved in a slower arc (0.6 s,
	-- its own markers), the owner's toxic drops dripping off it, a toxic fizz at its mouth as it leaves
	veil_spill = {
		markers = { impact = SPILL, peak = SPILL * 0.5 },
		projectile = {
			name = "blob",
			texture = "gooBlob",
			role = "keep",
			size = { { 0, 1.6 }, { 1, 1.8 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotSpeed = { -90, 90 },
			zOffset = 2,
			seconds = SPILL,
			arc = 6,
			riders = {
				{
					name = "drips",
					texture = "acidDrop",
					role = "keep",
					life = { 0.3, 0.45 },
					size = { { 0, 0.5 }, { 1, 0.3 } },
					transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
					speed = { 0.2, 0.8 },
					spread = { 180, 180 },
					accel = { 0, -16, 0 },
					stream = { from = 0, to = SPILL, rate = { 18, 18 } },
				},
			},
		},
		pieces = {
			launch("fizz", "acid_fizz_flip", nil, 2, { role = "keep" }),
		},
	},
	-- spark_lob (the Ember Lava's Emberclot): a glossy clot of molten lava spat in an arc, embers streaming off it, a
	-- little fire pop at its mouth as it leaves
	spark_lob = {
		projectile = {
			name = "clot",
			texture = "droplet_gloss",
			color = { { 255, 170, 60 }, { 240, 110, 30 } },
			size = { { 0, 1.3 }, { 1, 1.4 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotation = { 180, 180 },
			lightEmission = 0.4,
			zOffset = 2,
			seconds = FLIGHT,
			arc = 5,
			riders = {
				{
					name = "embers",
					texture = "embers_fly",
					color = { { 255, 210, 100 }, { 255, 110, 30 } },
					life = { 0.3, 0.45 },
					size = { { 0, 0.45 }, { 1, 0 } },
					transparency = { { 0, 0 }, { 1, 0.3 } },
					speed = { 0.5, 1.5 },
					spread = { 180, 180 },
					accel = { 0, 2, 0 },
					lightEmission = 1,
					brightness = 3,
					stream = { from = 0, to = FLIGHT, rate = { 40, 40 } },
				},
			},
		},
		pieces = {
			launch("pop", "fire_pop_small_flip", nil, 2, { role = "keep", lightEmission = 0.3 }),
		},
	},
	-- crown_barrage (King Goo, 2026-11-27): a crystal shard of the crown flung high and coming down point first, gold
	-- glints streaming off it (a deep royal blue: the Ice map's floor is pale), a gold puff at the crown as it leaves
	crown_barrage = {
		projectile = {
			name = "shard",
			texture = "shard_crystal",
			color = { { 55, 100, 235 }, { 35, 70, 200 } },
			size = { { 0, 2 }, { 1, 2.2 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			orientation = "VelocityParallel",
			lightEmission = 0.15,
			zOffset = 2,
			seconds = FLIGHT,
			arc = 14,
			riders = {
				{
					name = "glints",
					texture = "star_glint_small",
					color = { 255, 205, 70 },
					life = { 0.2, 0.35 },
					size = { { 0, 0.6 }, { 1, 0 } },
					transparency = { { 0, 0 }, { 1, 0.3 } },
					speed = { 0.3, 1 },
					spread = { 180, 180 },
					lightEmission = 0.8,
					stream = { from = 0, to = FLIGHT, rate = { 30, 30 } },
				},
			},
		},
		pieces = {
			launch("puff", "star_glint_small", { 255, 205, 70 }, 2.4, { flipbook = false, lightEmission = 0.8 }),
		},
	},
	-- meteor_rain (the Ember Lava's Calderos): a black rock of glowing crust hurled up in a high arc, tumbling, flames
	-- curling off it, a dark smoke puff at its mouth (the fireballs of its special then fall on the target)
	meteor_rain = {
		projectile = {
			name = "rock",
			texture = "cg_ember_rocks",
			role = "keep",
			size = { { 0, 1.6 }, { 1, 1.8 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotSpeed = { -240, 240 },
			flipbook = { layout = "Grid2x2", mode = "Loop", fps = { 0, 0 }, random = true },
			zOffset = 2,
			seconds = FLIGHT,
			arc = 8,
			riders = {
				{
					name = "flames",
					texture = "fire_curl_d_flip",
					role = "keep",
					life = { 0.25, 0.35 },
					size = { { 0, 1 }, { 1, 0.5 } },
					transparency = { { 0, 0.2 }, { 0.7, 0.3 }, { 1, 1 } },
					speed = { 0.3, 1 },
					spread = { 180, 180 },
					rotation = { 0, 359 },
					flipbook = FOUR,
					lightEmission = 0.3,
					stream = { from = 0, to = FLIGHT, rate = { 30, 30 } },
				},
			},
		},
		pieces = {
			launch("puff", "smoke_dark_small_flip", { { 70, 55, 50 }, { 45, 38, 36 } }, 2.2, {
				flipbook = { layout = "Grid8x8", mode = "OneShot" },
			}),
		},
	},
}

return {
	id = "skill.monster_lob",
	name = "Monster Lob",
	kind = "skill",
	tier = "cheap",
	host = "any",
	refHeight = 5,
	tags = {
		"dungeon",
		"monster",
		"boss",
		"projectile",
		"lob",
		"ranged",
		"per_creature",
		"green",
		"pollen",
		"seed",
		"toxic",
		"lava",
		"fire",
	},
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { impact = FLIGHT, peak = FLIGHT * 0.5 },
	projectile = variants.pollen_volley.projectile,
	pieces = variants.pollen_volley.pieces,
	variants = variants,
	defaultVariant = "pollen_volley",
	source = {
		from = "Goo Lineage V2 (2026-11-26): Sunny Meadow's and the Mushroom Grove's lobbed boss specials (Mossgorge, Thornmaw, Veilgullet), then the Ember Lava's (Emberclot, Calderos)",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (gooBlob, acidDrop)",
		licence = "the owner's own, free Creator Store and ChatGPT pictures already in the library",
	},
	notes = 'VfxLib.play("skill.monster_lob", landingPosition, { from = mouthPosition, scale = bossScale, variant = key }): flies about 0.3 s (markers.impact) in an arc 5 studs high; play skill.monster_special of the same variant at the landing then. Without opts.from only the mouth puff plays. Variants: pollen_volley (a green pollen pod), buried_seed (a dark seed), veil_spill (a blob of toxic slime; it flies 0.6 s in an arc 6 studs high, its own markers.impact), spark_lob (a clot of molten lava), meteor_rain (a burning rock in an arc 8 studs high).',
}
