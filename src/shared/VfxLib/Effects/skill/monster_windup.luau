-- Monster Windup: what the dungeon's bosses and mini-bosses do for about 1.2 s before a special goes off (Goo Lineage V2,
-- 2026-11-12), one variant each. The game plays it on the monster with `follow` and cancels it softly as the release
-- (skill.monster_special, the same variant) comes down. Every one is built the way the other charges are: streams that
-- speed up (ease "in"), things drawn in, a ring closing on the ground, a light swelling; but each has its own pictures,
-- motion and colour. Numbers are studs on a 5-stud host (the game scales them). Solid pictures first (smoke, leaves,
-- droplets, shards); the added glows are small accents so they still read on the bright maps. (`embers_fly` is
-- dark-backed: worn fully added, lightEmission 1, or its grey square shows on a bright map.)
-- (a field given as `false` is taken out of the base)
local function with(base, over)
	local out = table.clone(base)
	for key, value in over or {} do
		if value == false then
			out[key] = nil
		else
			out[key] = value
		end
	end
	return out
end

local FOUR = { layout = "Grid4x4", mode = "OneShot" }
local EIGHT = { layout = "Grid8x8", mode = "OneShot" }
local LEAVES = { layout = "Grid2x2", mode = "Random" }
local FLAKES = { layout = "Grid4x4", mode = "Loop", fps = { 1, 2 }, random = true }

-- Things drawn in to the middle of the host from a ball round it, faster and faster.
local function pulled(name, texture, color, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "body",
		shape = "Sphere",
		shapeStyle = "Surface",
		shapeInOut = "Inward",
		radius = 3,
		life = { 0.4, 0.5 },
		size = { { 0, 0.9 }, { 0.5, 0.6 }, { 1, 0.15 } },
		transparency = { { 0, 0.3 }, { 0.3, 0 }, { 1, 0.1 } },
		speed = { 6, 7 },
		stream = { from = 0.1, to = 1.15, rate = { 10, 30 }, ease = "in" },
	}, over)
end

-- Things lifting off the ground round the host.
local function rising(name, texture, color, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		shape = "Disc",
		shapeStyle = "Surface",
		radius = 2.8,
		direction = "Top",
		life = { 0.5, 0.7 },
		size = { { 0, 0.6 }, { 0.4, 1.3 }, { 1, 0.5 } },
		transparency = { { 0, 0.4 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
		speed = { 2, 4 },
		stream = { from = 0.05, to = 1.15, rate = { 8, 26 }, ease = "in" },
	}, over)
end

-- A ring on the ground closing in on the host, three times (a hair over the floor and drawn toward the camera: on the
-- floor itself the floor hid it).
local function closing(name, texture, color, width, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, 0.1, 0 },
		flat = true,
		life = { 0.55, 0.55 },
		size = { { 0, width }, { 0.7, width * 0.35 }, { 1, width * 0.2 } },
		transparency = { { 0, 0.5 }, { 0.2, 0 }, { 0.8, 0.15 }, { 1, 1 } },
		zOffset = 0.5,
		bursts = { { 0.1, 1 }, { 0.5, 1 }, { 0.9, 1 } },
	}, over)
end

-- A soft light swelling on the host (a small accent, held by the host).
local function swell(name, color, size, over)
	return with({
		name = name,
		texture = "glow_soft",
		color = color,
		at = "body",
		locked = true,
		count = 1,
		life = { 1.3, 1.3 },
		size = { { 0, size * 0.25 }, { 0.8, size }, { 1, size * 1.1 } },
		transparency = { { 0, 0.95 }, { 0.8, 0.45 }, { 1, 0.4 } },
		lightEmission = 0.6,
		zOffset = 0.5,
	}, over)
end

local function light(color, range)
	return { color = color, range = range, keys = { { 0, 0 }, { 1, 2 }, { 1.4, 0 } } }
end

-- (the Heart's King Goo and his court, 2026-11-27: warm gold, deep royal blue and saturated prism colours, never
-- near-white: the Ice map's floor is pale)
local ROYAL = { { 60, 105, 240 }, { 35, 70, 205 } }
local PRISM =
	{ { 255, 70, 70 }, { 255, 170, 30 }, { 255, 225, 60 }, { 70, 210, 90 }, { 50, 160, 255 }, { 150, 85, 255 } }
local STONE = { layout = "Grid2x2", mode = "PingPong", fps = { 0, 0 }, random = true }

local variants = {
	-- THE FOUR NEW REGULARS (2026-11-22), one wind-up of about 1.2 s each, the telegraph of their role
	-- BRISTLEGOOP (meadow splitter)
	-- bristle_divide: its thorns bristling up out of the ground round it, olive sap globs drawn in as its two lobes
	-- swell, a thorned ring closing
	bristle_divide = {
		pieces = {
			rising("thorns", "spikes_up", { { 110, 70, 40 }, { 70, 45, 30 } }, {
				radius = 2.4,
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				size = { { 0, 0.5 }, { 0.4, 2.2 }, { 1, 1.6 } },
				rotation = { -12, 12 },
				stream = { from = 0.05, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
			pulled("sap", "dot_round", { { 165, 185, 45 }, { 110, 140, 35 } }, {
				radius = 2.6,
				size = { { 0, 0.8 }, { 1, 0.2 } },
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			closing("ring", "ring_thorned", { 105, 70, 38 }, 6),
			swell("lobes", { 170, 195, 50 }, 3.6),
		},
	},
	-- SPOREPOP (grove bomber)
	-- spore_burst_rush: teal spores leaking out of its sacs and its belly pulsing faster and faster, a bubble ring
	-- closing on the ground
	spore_burst_rush = {
		pieces = {
			rising("spores", "spore", nil, {
				role = "keep",
				at = "body",
				shape = "Sphere",
				shapeInOut = "Outward",
				radius = 1.6,
				speed = { 1.5, 3 },
				size = { { 0, 0.5 }, { 0.4, 0.9 }, { 1, 0.3 } },
				rotation = { 0, 359 },
				rotSpeed = { -90, 90 },
				stream = { from = 0.05, to = 1.15, rate = { 4, 22 }, ease = "in" },
			}),
			swell("belly", { 90, 225, 205 }, 4.4, {
				life = { 0.4, 0.4 },
				size = { { 0, 1.6 }, { 0.4, 4.4 }, { 1, 2.4 } },
				transparency = { { 0, 0.8 }, { 0.3, 0.4 }, { 1, 1 } },
				count = false,
				bursts = { { 0.05, 1 }, { 0.4, 1 }, { 0.65, 1 }, { 0.85, 1 }, { 1, 1 }, { 1.1, 1 } },
			}),
			closing("ring", "ring_bubble", { 150, 240, 110 }, 10),
		},
	},
	-- CINDERGOB (lava bomber)
	-- cinder_rush: its cracks flaring white-hot, embers pouring up, black ash pulled in, a ring of heat closing
	cinder_rush = {
		light = light({ 255, 140, 50 }, 8),
		pieces = {
			rising("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, {
				radius = 2,
				speed = { 5, 8 },
				accel = { 0, 6, 0 },
				life = { 0.5, 0.8 },
				size = { { 0, 0 }, { 0.2, 0.45 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				rotation = { -180, 180 },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.05, to = 1.15, rate = { 8, 30 }, ease = "in" },
			}),
			pulled("ash", "ash_cloud", { 70, 62, 66 }, {
				radius = 3,
				size = { { 0, 1.8 }, { 1, 0.6 } },
				transparency = { { 0, 0.6 }, { 0.3, 0.2 }, { 1, 0.5 } },
				rotation = { 0, 359 },
				stream = { from = 0.1, to = 1.15, rate = { 4, 12 }, ease = "in" },
			}),
			closing("heat", "ring_fringed", { 255, 120, 30 }, 8, { lightEmission = 0.4 }),
			swell("core", { 255, 130, 30 }, 3.8),
		},
	},
	-- SLEETGRIP (ice binder)
	-- ice_slick: sleet and frost crystals drawn into its hooked crest, the crest glowing cold, a cracked ring closing
	ice_slick = {
		pieces = {
			pulled("flakes", "snow_crystals_flip", { 100, 170, 255 }, {
				at = "head",
				radius = 3.4,
				size = { { 0, 1 }, { 1, 0.3 } },
				flipbook = FLAKES,
				lightEmission = 0.1,
				stream = { from = 0.05, to = 1.15, rate = { 8, 24 }, ease = "in" },
			}),
			pulled("shards", "ice_shards_flip", { { 95, 170, 245 }, { 55, 125, 230 } }, {
				at = "head",
				radius = 3,
				size = { { 0, 1.3 }, { 1, 0.3 } },
				flipbook = FOUR,
				lightEmission = 0.15,
				stream = { from = 0.1, to = 1.15, rate = { 4, 12 }, ease = "in" },
			}),
			closing("frost", "ring_cracked", { 60, 140, 240 }, 8),
			swell("crest", { 90, 160, 250 }, 3.6, { at = "head", lightEmission = 0.2 }),
		},
	},
	-- ROTBLOOM (meadow mini-boss)
	-- root_snare: roots and leaves curling up off the ground round it, earth specks pulled in, a green ring closing
	root_snare = {
		pieces = {
			rising("roots", "spikes_up", { { 135, 95, 50 }, { 105, 75, 45 } }, {
				radius = 3,
				orientation = "FacingCameraWorldUp",
				speed = { 1.5, 3 },
				size = { { 0, 0.6 }, { 0.4, 2.8 }, { 1, 2 } },
				transparency = { { 0, 0.5 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { -15, 15 },
				rotSpeed = { -30, 30 },
				stream = { from = 0.05, to = 1.15, rate = { 8, 20 }, ease = "in" },
			}),
			rising("leaves", "leaves_solid", { { 185, 215, 70 }, { 235, 205, 80 } }, {
				radius = 2.8,
				speed = { 2, 3.5 },
				accel = { 0, 1, 0 },
				size = { { 0, 0.6 }, { 0.4, 1.2 }, { 1, 0.5 } },
				rotation = { 0, 359 },
				rotSpeed = { -120, 120 },
				flipbook = LEAVES,
				stream = { from = 0.1, to = 1.15, rate = { 6, 16 }, ease = "in" },
			}),
			pulled("specks", "dust_specks_flip", { 90, 62, 38 }, {
				at = "ground",
				radius = 3.4,
				speed = { 4, 5 },
				size = { { 0, 0.8 }, { 1, 0.2 } },
				flipbook = FOUR,
				stream = { from = 0.1, to = 1.15, rate = { 8, 22 }, ease = "in" },
			}),
			closing("ring", "ring_wave", { 125, 88, 45 }, 9),
		},
	},
	-- BRAMBLEHORN (meadow boss)
	-- bramble_burst: bramble thorns pushing up round it, autumn leaves and red berries sucked in, a thorned ring closing,
	-- a warm light swelling
	bramble_burst = {
		light = light({ 255, 190, 90 }, 10),
		pieces = {
			rising("thorns", "spikes_cluster", { { 125, 150, 55 }, { 150, 110, 55 } }, {
				radius = 3.2,
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				size = { { 0, 0.5 }, { 0.4, 2.4 }, { 1, 1.8 } },
				transparency = { { 0, 0.5 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { -12, 12 },
				stream = { from = 0.05, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			pulled("leaves", "leaves_solid", { { 150, 200, 60 }, { 225, 130, 50 } }, {
				size = { { 0, 1.2 }, { 0.5, 0.9 }, { 1, 0.3 } },
				rotation = { 0, 359 },
				rotSpeed = { -200, 200 },
				flipbook = LEAVES,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			pulled("berries", "dot_solid", { 210, 40, 45 }, {
				size = { { 0, 0.6 }, { 1, 0.3 } },
				stream = { from = 0.15, to = 1.15, rate = { 4, 12 }, ease = "in" },
			}),
			closing("ring", "ring_thorned", { 175, 130, 55 }, 9.5),
			swell("warm", { 255, 200, 100 }, 3.4),
		},
	},
	-- horn_toss: hooves pawing: dust puffing up round its feet, clods of earth kicked up, a ring of dust closing
	horn_toss = {
		pieces = {
			rising("dust", "dust_kick_flip", { 205, 180, 140 }, {
				radius = 3,
				speed = { 2, 4 },
				spread = { 40, 40 },
				size = { { 0, 1.2 }, { 1, 3 } },
				transparency = { { 0, 0.5 }, { 0.15, 0.2 }, { 1, 1 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				stream = { from = 0.05, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
			rising("clods", "rocks", nil, {
				role = "keep",
				radius = 3,
				speed = { 5, 9 },
				spread = { 35, 35 },
				accel = { 0, -18, 0 },
				size = { { 0, 0.7 }, { 1, 0.45 } },
				rotation = { 0, 359 },
				rotSpeed = { -150, 150 },
				flipbook = { layout = "Grid2x2", mode = "PingPong", fps = { 0, 0 }, random = true },
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			closing("ring", "ring_rough", { 215, 190, 150 }, 9, {
				transparency = { { 0, 0.6 }, { 0.2, 0.25 }, { 0.8, 0.35 }, { 1, 1 } },
			}),
		},
	},
	-- SPOREGORGE (mushroom mini-boss)
	-- gorge_bite: lime drool falling, lime fumes pulled into its maw, its glow pulsing lime
	gorge_bite = {
		pieces = {
			rising("drool", "acidDrop", nil, {
				role = "keep",
				at = "front",
				shape = "Box",
				radius = false,
				box = { 0.5, 0.2, 0.1 },
				direction = "Bottom",
				orientation = "FacingCameraWorldUp",
				speed = { 0, 0.3 },
				accel = { 0, -9, 0 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.2 }, { 0.2, 1 }, { 1, 0.8 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				stream = { from = 0.05, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			pulled("fumes", "smoke_wisp_flip", { { 200, 255, 60 }, { 150, 230, 40 } }, {
				radius = 3.4,
				size = { { 0, 2.4 }, { 1, 0.9 } },
				transparency = { { 0, 0.8 }, { 0.2, 0 }, { 1, 0.5 } },
				flipbook = FOUR,
				lightEmission = 0.3,
				stream = { from = 0.1, to = 1.15, rate = { 8, 20 }, ease = "in" },
			}),
			swell("pulse", { 200, 255, 60 }, 3.4, {
				life = { 0.4, 0.4 },
				size = { { 0, 1.5 }, { 0.4, 3.4 }, { 1, 2.4 } },
				transparency = { { 0, 0.8 }, { 0.3, 0.4 }, { 1, 1 } },
				count = false,
				bursts = { { 0.05, 1 }, { 0.45, 1 }, { 0.8, 1 }, { 1.05, 1 } },
			}),
		},
	},
	-- HOLLOWHEART (mushroom boss)
	-- root_grasp: dark purple smoke and teal motes drawn in low along the ground, a teal ring closing
	root_grasp = {
		pieces = {
			pulled("smoke", "smoke_floor_flip", { { 70, 35, 110 }, { 110, 60, 150 } }, {
				at = "ground",
				radius = 3.2,
				speed = { 3, 4 },
				life = { 0.6, 0.8 },
				size = { { 0, 2.4 }, { 1, 0.9 } },
				transparency = { { 0, 1 }, { 0.2, 0.1 }, { 0.8, 0.3 }, { 1, 1 } },
				flipbook = FOUR,
				rotation = { 0, 359 },
				stream = { from = 0.05, to = 1.15, rate = { 8, 22 }, ease = "in" },
			}),
			-- (dot_round, not mote_glow: mote_glow's dark square shows on a bright map)
			pulled("motes", "dot_round", { 70, 240, 215 }, {
				at = "ground",
				radius = 3,
				speed = { 4, 5 },
				size = { { 0, 0.5 }, { 0.5, 0.4 }, { 1, 0.1 } },
				lightEmission = 0.4,
				stream = { from = 0.1, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
			closing("ring", "ring_double", { 60, 230, 200 }, 10),
		},
	},
	-- heart_pulse: its heart beating faster and faster: a teal glow and a thump ring at the chest on a quickening beat,
	-- a beat ring racing out on the ground with each thump, teal motes drawn in
	heart_pulse = {
		light = light({ 80, 240, 215 }, 10),
		pieces = {
			-- (the glow alone was lost in its own teal chest on a bright map: the ground ring carries the beat; born as
			-- wide as the boss and fading only at the end: born smaller, it was under its body until it had faded)
			closing("beat", "ring_wave", { 60, 225, 200 }, 16, {
				life = { 0.45, 0.45 },
				size = { { 0, 8.5 }, { 1, 16 } },
				transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
				lightEmission = 0.5,
				bursts = { { 0.05, 1 }, { 0.5, 1 }, { 0.8, 1 }, { 0.97, 1 }, { 1.1, 1 } },
			}),
			swell("heart", { 80, 240, 215 }, 3.4, {
				at = "chest",
				life = { 0.35, 0.35 },
				size = { { 0, 1.2 }, { 0.3, 3.4 }, { 1, 1.6 } },
				transparency = { { 0, 0.7 }, { 0.25, 0.25 }, { 1, 1 } },
				lightEmission = 0.7,
				count = false,
				bursts = { { 0.05, 1 }, { 0.5, 1 }, { 0.8, 1 }, { 0.97, 1 }, { 1.1, 1 } },
			}),
			swell("thump", { 150, 255, 235 }, 4.5, {
				texture = "ring_wave",
				at = "chest",
				life = { 0.4, 0.4 },
				size = { { 0, 1 }, { 1, 4.5 } },
				transparency = { { 0, 0.3 }, { 1, 1 } },
				lightEmission = 0.3,
				secondary = true,
				count = false,
				bursts = { { 0.05, 1 }, { 0.5, 1 }, { 0.8, 1 }, { 0.97, 1 }, { 1.1, 1 } },
			}),
			pulled("motes", "dot_round", { 110, 245, 225 }, {
				at = "chest",
				radius = 2.6,
				size = { { 0, 0.5 }, { 0.5, 0.4 }, { 1, 0.1 } },
				lightEmission = 0.4,
				stream = { from = 0.1, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
		},
	},
	-- MAGMAW (lava mini-boss)
	-- molten_chomp: lava bubbling in its maw: embers rising fast, molten drops, small fire pops, orange light swelling
	molten_chomp = {
		light = light({ 255, 140, 50 }, 10),
		pieces = {
			rising("embers", "embers_fly", { { 255, 170, 50 }, { 255, 90, 20 } }, {
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.5, 0, 0.3 },
				speed = { 5, 9 },
				accel = { 0, 2, 0 },
				life = { 0.4, 0.6 },
				size = { { 0, 0 }, { 0.2, 0.5 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.05, to = 1.15, rate = { 10, 34 }, ease = "in" },
			}),
			rising("drops", "droplet_gloss", { { 255, 225, 110 }, { 255, 140, 35 }, { 230, 70, 20 } }, {
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.5, 0, 0.3 },
				orientation = "FacingCameraWorldUp",
				speed = { 2, 4 },
				accel = { 0, -14, 0 },
				size = { { 0, 0.3 }, { 0.2, 0.6 }, { 1, 0.45 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				lightEmission = 0.4,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			{
				name = "bubbles",
				texture = "fire_pop_small_flip",
				role = "keep",
				at = "head",
				orientation = "FacingCameraWorldUp",
				life = { 0.35, 0.35 },
				size = { { 0, 1.6 }, { 1, 2.4 } },
				transparency = { { 0, 0.2 }, { 0.7, 0.3 }, { 1, 1 } },
				flipbook = FOUR,
				lightEmission = 0.3,
				bursts = { { 0.2, 1 }, { 0.5, 1 }, { 0.75, 1 }, { 0.95, 1 }, { 1.1, 1 } },
			},
			swell("glow", { 255, 140, 50 }, 3.4, { at = "head" }),
		},
	},
	-- CALDEROS (lava boss)
	-- mane_lash: its mane flaring: tall flames round it, embers pulled up, orange light swelling
	mane_lash = {
		light = light({ 255, 140, 50 }, 12),
		pieces = {
			rising("mane", "flame_beautiful_flip", nil, {
				role = "keep",
				radius = 1.8,
				orientation = "FacingCameraWorldUp",
				speed = { 2, 4 },
				accel = { 0, 4, 0 },
				size = { { 0, 2 }, { 0.4, 3.8 }, { 1, 2 } },
				transparency = { { 0, 0.5 }, { 0.12, 0 }, { 0.7, 0.2 }, { 1, 1 } },
				rotation = { -10, 10 },
				flipbook = EIGHT,
				lightEmission = 0.3,
				brightness = 1.2,
				stream = { from = 0.05, to = 1.15, rate = { 8, 26 }, ease = "in" },
			}),
			rising("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, {
				radius = 2.5,
				speed = { 5, 8 },
				accel = { 0, 6, 0 },
				life = { 0.5, 0.8 },
				size = { { 0, 0 }, { 0.2, 0.45 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				rotation = { -180, 180 },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			swell("glow", { 255, 140, 50 }, 4),
		},
	},
	-- meteor_rain: embers and fire streaming UP from it to a point high over its head, a red glow growing there
	meteor_rain = {
		light = light({ 255, 90, 50 }, 12),
		pieces = {
			rising("fire", "fire_curl_flip", nil, {
				role = "keep",
				at = "body",
				shape = "Sphere",
				radius = 0.8,
				orientation = "FacingCameraWorldUp",
				speed = { 13, 17 },
				spread = { 6, 6 },
				life = { 0.5, 0.6 },
				size = { { 0, 1.4 }, { 0.4, 1.8 }, { 1, 0.5 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 1, 1 } },
				flipbook = FOUR,
				lightEmission = 0.3,
				stream = { from = 0.05, to = 1.15, rate = { 8, 26 }, ease = "in" },
			}),
			rising("embers", "embers_fly", { { 255, 220, 120 }, { 255, 120, 30 } }, {
				at = "body",
				shape = "Sphere",
				radius = 1,
				speed = { 12, 16 },
				spread = { 10, 10 },
				life = { 0.45, 0.6 },
				size = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.1, to = 1.15, rate = { 10, 30 }, ease = "in" },
			}),
			swell("sky", { 255, 70, 40 }, 5, { offset = { 0, 7.5, 0 }, lightEmission = 0.7 }),
		},
	},
	-- RIMETUSK (ice mini-boss)
	-- frost_breath: icy mist sucked into its mouth, frost crystals pulled in, a cold blue light
	-- (no light: on the Ice map's near-white floor it only burnt the floor round it to white and hid the mist)
	frost_breath = {
		pieces = {
			-- (a deep ice blue with little light of its own, never near-white: the pack's grey frost cloud and pale shards
			-- were lost on a bright floor, and the Ice map's floor is near-white; drawn into its MOUTH from in front of it:
			-- round its head they lay over its own ice-blue body and could not be seen)
			pulled("mist", "smoke_puff_solid_flip", { { 150, 200, 255 }, { 95, 160, 245 } }, {
				at = "front",
				radius = 4,
				size = { { 0, 2.2 }, { 1, 0.6 } },
				transparency = { { 0, 0.6 }, { 0.2, 0.1 }, { 1, 0.4 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				lightEmission = 0.1,
				stream = { from = 0.05, to = 1.15, rate = { 10, 26 }, ease = "in" },
			}),
			pulled("crystals", "ice_shards_flip", { { 95, 170, 245 }, { 55, 125, 230 } }, {
				at = "front",
				radius = 3.8,
				size = { { 0, 1.4 }, { 1, 0.3 } },
				flipbook = FOUR,
				lightEmission = 0.15,
				stream = { from = 0.1, to = 1.15, rate = { 8, 20 }, ease = "in" },
			}),
			closing("frost", "ring_wave", { 60, 140, 240 }, 9),
			swell("glow", { 90, 160, 250 }, 4, { at = "front", lightEmission = 0.3 }),
		},
	},
	-- FROSTMAW (ice boss)
	-- glacier_gore: ice shards forming round it, a frost ring spreading over the ground, blue light
	glacier_gore = {
		light = light({ 120, 180, 255 }, 12),
		pieces = {
			-- (shards tinted ice blue, standing up out of the floor round the boss's feet: pale and close in they were lost,
			-- at its middle they rose over its head, at 1.6 the tall shard read as paper blades and spun at 0.9 they were
			-- specks. Frostmaw plays at scale 2.2 and is about 17 studs wide, so 8 of these units: at 7.5 they stood 16
			-- studs out, behind the camera and far behind the boss)
			rising("shards", "shard_crystal", { { 110, 185, 255 }, { 60, 135, 240 } }, {
				radius = 4.4,
				speed = { 0.4, 1.2 },
				spread = { 10, 10 },
				life = { 0.6, 0.9 },
				size = { { 0, 0 }, { 0.3, 1.8 }, { 0.8, 1.8 }, { 1, 0 } },
				transparency = { { 0, 0.2 }, { 0.2, 0 }, { 0.8, 0 }, { 1, 1 } },
				rotation = { -20, 20 },
				lightEmission = 0.1,
				stream = { from = 0.05, to = 1.15, rate = { 10, 24 }, ease = "in" },
			}),
			-- (born wider than the boss: at 9 to 15 it lay under its body all its life. A ring is a burst, and the bursts'
			-- area cap halves them on a boss this big: these sizes play at about 1.05, not 2.2)
			closing("frost", "ring_cracked", { 70, 150, 245 }, 19, {
				size = { { 0, 14 }, { 0.6, 18 }, { 1, 19 } },
				transparency = { { 0, 0.3 }, { 0.3, 0.1 }, { 1, 1 } },
				lightEmission = 0.1,
			}),
			swell("glow", { 120, 180, 255 }, 4),
		},
	},
	-- frost_gale: a snow whirl round it speeding up: flakes pouring up faster and faster, a spinning ring, curls of wind
	frost_gale = {
		pieces = {
			-- (all of it outside the boss's body and ice blue: close in and near-white, the body and the floor hid it.
			-- Frostmaw is about 17 studs wide; the flakes play at scale 2.2 and the whirl, a burst halved by the bursts'
			-- area cap, at about 1.43: the flakes rise at 6.5 and the whirl starts at 13)
			rising("flakes", "snow_crystals_flip", { 150, 205, 255 }, {
				radius = 6.5,
				spread = { 20, 20 },
				life = { 0.6, 0.9 },
				size = { { 0, 0.7 }, { 1, 0.4 } },
				rotation = { 0, 359 },
				rotSpeed = { -200, 200 },
				flipbook = FLAKES,
				lightEmission = 0.1,
				stream = { from = 0.05, to = 1.15, rate = { 4, 36 }, ease = "in" },
			}),
			closing("whirl", "swirl_wind_ring", { 100, 170, 250 }, 18, {
				life = { 0.5, 0.5 },
				size = { { 0, 13 }, { 1, 18 } },
				transparency = { { 0, 0.3 }, { 0.3, 0.1 }, { 1, 1 } },
				rotSpeed = { 160, 220 },
				bursts = { { 0.05, 1 }, { 0.45, 1 }, { 0.8, 1 } },
			}),
			rising("gusts", "gust_curl", { 150, 205, 255 }, {
				at = "body",
				radius = 3.4,
				shape = "Sphere",
				speed = { 1, 2 },
				life = { 0.5, 0.7 },
				size = { { 0, 1.2 }, { 1, 2.2 } },
				transparency = { { 0, 0.8 }, { 0.3, 0.4 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { 120, 240 },
				secondary = true,
				stream = { from = 0.1, to = 1.15, rate = { 3, 14 }, ease = "in" },
			}),
		},
	},

	-- MOSSGORGE (meadow mini-boss, V2 step 4: mossy green body, two root hooks, a jaw)
	-- root_lash: its two root hooks raised back over its shoulders, growing taller, moss bristling off its body, leaves
	-- shaken loose, a dark moss ring closing on the ground
	root_lash = {
		pieces = {
			swell("hookL", { 125, 92, 52 }, 4.2, {
				texture = "goo_snare_vine_strip",
				offset = { -1.5, 1.4, 1.1 },
				orientation = "FacingCameraWorldUp",
				size = { { 0, 0.8 }, { 0.5, 3.6 }, { 0.85, 4.2 }, { 1, 4.4 } },
				transparency = { { 0, 0.6 }, { 0.15, 0 }, { 0.9, 0 }, { 1, 0.3 } },
				rotation = { 28, 28 },
				lightEmission = 0,
			}),
			swell("hookR", { 125, 92, 52 }, 4.2, {
				texture = "goo_snare_vine_strip",
				offset = { 1.5, 1.4, 1.1 },
				orientation = "FacingCameraWorldUp",
				size = { { 0, 0.8 }, { 0.5, 3.6 }, { 0.85, 4.2 }, { 1, 4.4 } },
				transparency = { { 0, 0.6 }, { 0.15, 0 }, { 0.9, 0 }, { 1, 0.3 } },
				rotation = { -28, -28 },
				lightEmission = 0,
			}),
			rising("moss", "smoke_tufts_flip", { { 85, 135, 50 }, { 120, 165, 60 } }, {
				at = "body",
				shape = "Sphere",
				radius = 2.2,
				direction = false,
				shapeInOut = "Outward",
				speed = { 1, 2 },
				life = { 0.35, 0.5 },
				size = { { 0, 0.5 }, { 0.4, 1.2 }, { 1, 0.6 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 1, 1 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				stream = { from = 0.05, to = 1.15, rate = { 6, 22 }, ease = "in" },
			}),
			rising("leaves", "leaves_solid", { { 95, 160, 50 }, { 145, 190, 60 } }, {
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.6, 0, 0.5 },
				speed = { 1, 2.5 },
				spread = { 60, 60 },
				accel = { 0, -6, 0 },
				life = { 0.6, 0.8 },
				size = { { 0, 0.9 }, { 1, 0.6 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { -200, 200 },
				flipbook = LEAVES,
				stream = { from = 0.2, to = 1.15, rate = { 3, 12 }, ease = "in" },
			}),
			closing("ring", "ring_torn", { 80, 125, 45 }, 9),
		},
	},
	-- pollen_volley: the moss lumps on its back swelling into glossy pods, yellow-green pollen drawn in to them, a soft
	-- pollen glow over its back
	pollen_volley = {
		pieces = {
			swell("lumps", { 125, 175, 55 }, 1.6, {
				texture = "bubble_gloss",
				at = "head",
				shape = "Box",
				-- (spread wide and kept small: three at 1.7 studs on one spot merged into one ball)
				box = { 0.9, 0, 0.5 },
				offset = { 0, -0.2, 0.6 },
				count = 3,
				size = { { 0, 0.4 }, { 0.6, 0.8 }, { 0.9, 1.1 }, { 1, 1.25 } },
				transparency = { { 0, 0.3 }, { 0.15, 0 }, { 1, 0 } },
				lightEmission = 0.1,
				zOffset = 1,
			}),
			pulled("pollen", "dot_round", { 225, 245, 110 }, {
				at = "head",
				radius = 3,
				size = { { 0, 0.5 }, { 0.5, 0.4 }, { 1, 0.1 } },
				lightEmission = 0.3,
				stream = { from = 0.1, to = 1.15, rate = { 8, 26 }, ease = "in" },
			}),
			pulled("haze", "specks_rise_flip", { 210, 235, 95 }, {
				at = "head",
				radius = 3.4,
				size = { { 0, 1.6 }, { 1, 0.6 } },
				flipbook = EIGHT,
				lightEmission = 0.2,
				stream = { from = 0.15, to = 1.15, rate = { 4, 12 }, ease = "in" },
			}),
			swell("glow", { 220, 240, 120 }, 3.6, { at = "head", offset = { 0, 0, 0.6 }, lightEmission = 0.4 }),
		},
	},
	-- THORNMAW (meadow region boss, V2 step 4: three thorn crowns, a saw-tooth mouth, bark)
	-- briar_arc: its thorn crowns quivering (thorns flickering on its top, leaning back), poison drool off its gaping
	-- mouth, bark splinters drawn in, a poison-green spiked ring closing, a poison glow in its mouth
	briar_arc = {
		pieces = {
			rising("crowns", "goo_guard_thorn", { { 175, 210, 80 }, { 145, 108, 60 } }, {
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.7, 0, 0.4 },
				orientation = "FacingCameraWorldUp",
				speed = { 0, 0.4 },
				life = { 0.14, 0.22 },
				size = { { 0, 1.5 }, { 1, 1.7 } },
				transparency = { { 0, 0.1 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 10, 40 },
				stream = { from = 0.05, to = 1.15, rate = { 10, 28 }, ease = "in" },
			}),
			rising("drool", "droplet_gloss", { { 155, 235, 55 }, { 115, 200, 40 } }, {
				at = "front",
				shape = "Box",
				radius = false,
				box = { 0.6, 0.15, 0.1 },
				direction = "Bottom",
				orientation = "FacingCameraWorldUp",
				speed = { 0, 0.3 },
				accel = { 0, -10, 0 },
				life = { 0.45, 0.6 },
				size = { { 0, 0.2 }, { 0.2, 0.6 }, { 1, 0.45 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				rotation = { 0, 0 },
				lightEmission = 0.3,
				stream = { from = 0.1, to = 1.15, rate = { 4, 14 }, ease = "in" },
			}),
			pulled("splinters", "goo_wood_splinters", { { 135, 95, 55 }, { 100, 70, 42 } }, {
				radius = 3.4,
				size = { { 0, 1 }, { 0.5, 0.8 }, { 1, 0.3 } },
				rotation = { 0, 359 },
				rotSpeed = { -200, 200 },
				flipbook = { layout = "Grid2x2", mode = "PingPong", fps = { 0, 0 }, random = true },
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			closing("ring", "ring_spiky", { 120, 205, 45 }, 11, { lightEmission = 0.2 }),
			swell("maw", { 160, 240, 60 }, 3, { at = "front", lightEmission = 0.4 }),
		},
	},
	-- buried_seed: seeds spat from its mouth in quick spits, each with a little puff, dirt specks drawn in along the
	-- ground, a brown ring closing
	buried_seed = {
		pieces = {
			{
				name = "seeds",
				texture = "droplet_gloss",
				color = { { 95, 68, 40 }, { 70, 50, 30 } },
				at = "front",
				orientation = "VelocityParallel",
				life = { 0.5, 0.7 },
				size = { { 0, 0.55 }, { 1, 0.5 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				speed = { 7, 10 },
				spread = { 25, 25 },
				direction = "Top",
				accel = { 0, -22, 0 },
				rotation = { 180, 180 },
				zOffset = 1,
				bursts = { { 0.25, 3 }, { 0.55, 3 }, { 0.8, 3 }, { 1, 3 }, { 1.12, 3 } },
			},
			{
				name = "spit",
				texture = "smoke_puff_solid_flip",
				color = { { 160, 190, 90 }, { 135, 160, 75 } },
				at = "front",
				orientation = "FacingCameraWorldUp",
				life = { 0.3, 0.3 },
				size = { { 0, 0.8 }, { 1, 2 } },
				transparency = { { 0, 0.3 }, { 0.3, 0.2 }, { 1, 1 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				zOffset = 0.5,
				bursts = { { 0.25, 1 }, { 0.55, 1 }, { 0.8, 1 }, { 1, 1 }, { 1.12, 1 } },
			},
			pulled("dirt", "dust_specks_flip", { 110, 82, 50 }, {
				at = "ground",
				radius = 3.2,
				speed = { 4, 5 },
				size = { { 0, 0.8 }, { 1, 0.2 } },
				flipbook = FOUR,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			-- (a faint ring: at full strength it outshone the seeds)
			closing("ring", "ring_rough", { 130, 100, 60 }, 8.5, {
				transparency = { { 0, 0.6 }, { 0.2, 0.3 }, { 0.8, 0.4 }, { 1, 1 } },
			}),
		},
	},
	-- spine_ring: its body clenching: spines rising and standing on its back, bark grit drawn tight round it, a ring
	-- closing faster and faster, a poison glow swelling
	spine_ring = {
		pieces = {
			rising("spines", "goo_guard_thorn", { { 175, 210, 80 }, { 145, 108, 60 } }, {
				at = "body",
				shape = "Sphere",
				radius = 2.1,
				shapePartial = 0.5,
				orientation = "FacingCameraWorldUp",
				speed = { 0.3, 0.8 },
				life = { 0.6, 0.8 },
				size = { { 0, 0 }, { 0.3, 2 }, { 0.8, 2.2 }, { 1, 0 } },
				transparency = { { 0, 0.2 }, { 0.2, 0 }, { 0.8, 0 }, { 1, 1 } },
				rotation = { -25, 25 },
				stream = { from = 0.05, to = 1.15, rate = { 12, 36 }, ease = "in" },
			}),
			pulled("grit", "dust_specks_flip", { 125, 92, 55 }, {
				radius = 3.6,
				size = { { 0, 0.9 }, { 1, 0.2 } },
				flipbook = FOUR,
				stream = { from = 0.1, to = 1.15, rate = { 8, 22 }, ease = "in" },
			}),
			closing("clench", "ring_double", { 125, 90, 50 }, 10, {
				life = { 0.4, 0.4 },
				bursts = { { 0.1, 1 }, { 0.5, 1 }, { 0.8, 1 }, { 1, 1 }, { 1.12, 1 } },
			}),
			swell("glow", { 160, 240, 60 }, 3.4, { lightEmission = 0.35 }),
		},
	},
	-- MUSHROOM GROVE BOSSES (V2 step 4): the Duskglob (a dark goo mini-boss with one black eye and a glowing spore lamp;
	-- shadow, violet fire) and the Veilgullet (a boss with a dripping fungal veil and a big mouth; toxic green, mould)
	-- murk_ring: its eye shutting (a darkness closing over its face), black shadow seeping out over the ground all round
	-- it, a dark ring spreading out, a few violet motes lifting
	murk_ring = {
		pieces = {
			swell("lid", { 40, 20, 60 }, 3.2, {
				at = "head",
				transparency = { { 0, 0.95 }, { 0.8, 0.2 }, { 1, 0.15 } },
				lightEmission = 0,
				zOffset = 1,
			}),
			-- (on a flat Sphere the puffs leave its rim level, out over the ground)
			{
				name = "seep",
				texture = "cg_shadow_swirl_flip",
				color = { { 70, 35, 105 }, { 30, 18, 50 } },
				at = "ground",
				offset = { 0, 0.4, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 1.2,
				height = 0.2,
				life = { 1, 1.2 },
				size = { { 0, 1.6 }, { 1, 3.4 } },
				transparency = { { 0, 0.6 }, { 0.2, 0.1 }, { 0.8, 0.3 }, { 1, 1 } },
				speed = { 2.5, 3.5 },
				spread = { 0, 0 },
				drag = 0.5,
				rotation = { 0, 359 },
				rotSpeed = { -60, 60 },
				flipbook = FOUR,
				stream = { from = 0.1, to = 1.15, rate = { 8, 22 }, ease = "in" },
			},
			closing("spread", "ring_smoky", { 120, 55, 175 }, 5, {
				lightEmission = 0.3,
				size = { { 0, 1.2 }, { 0.6, 4 }, { 1, 5 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.1 }, { 0.8, 0.3 }, { 1, 1 } },
				bursts = { { 0.2, 1 }, { 0.6, 1 }, { 0.95, 1 } },
			}),
			rising("motes", "moteArcane", nil, {
				role = "keep",
				radius = 3.6,
				size = { { 0, 0 }, { 0.3, 0.5 }, { 1, 0.2 } },
				lightEmission = 1,
				stream = { from = 0.2, to = 1.15, rate = { 3, 9 }, ease = "in" },
			}),
		},
	},
	-- gloom_flare: its spore lamp glowing brighter and brighter, teal-violet glints flickering on it, spores drawn up
	-- into it, the owner's violet ring closing
	gloom_flare = {
		light = light({ 120, 230, 210 }, 12),
		pieces = {
			swell("lamp", { 90, 215, 195 }, 4, {
				at = "head",
				transparency = { { 0, 0.9 }, { 0.8, 0.15 }, { 1, 0.1 } },
				lightEmission = 1,
			}),
			rising("glints", "star_glint_small", { 200, 150, 255 }, {
				at = "head",
				shape = "Sphere",
				radius = 0.8,
				speed = { 0.3, 0.8 },
				life = { 0.2, 0.3 },
				size = { { 0, 0 }, { 0.4, 0.9 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 1,
				stream = { from = 0.1, to = 1.15, rate = { 4, 16 }, ease = "in" },
			}),
			pulled("spores", "spore", nil, {
				role = "keep",
				at = "head",
				radius = 2.6,
				size = { { 0, 0.6 }, { 0.5, 0.45 }, { 1, 0.15 } },
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			closing("ring", "ringArcane", nil, 7, { role = "keep", lightEmission = 1 }),
		},
	},
	-- veil_spill: its veil dripping: the owner's toxic drops falling off its rim faster and faster, toxic runs down its
	-- sides, a toxic puddle spreading under it
	veil_spill = {
		light = light({ 150, 230, 60 }, 8),
		pieces = {
			rising("drips", "acidDrop", nil, {
				role = "keep",
				at = "body",
				shape = "Box",
				radius = false,
				box = { 0.9, 0.2, 0.9 },
				direction = "Bottom",
				orientation = "FacingCameraWorldUp",
				speed = { 0, 0.5 },
				accel = { 0, -14, 0 },
				life = { 0.4, 0.6 },
				size = { { 0, 0.3 }, { 0.2, 0.7 }, { 1, 0.5 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				stream = { from = 0.05, to = 1.15, rate = { 6, 22 }, ease = "in" },
			}),
			rising("runs", "acid_runs_flip", nil, {
				role = "keep",
				at = "body",
				shape = "Box",
				radius = false,
				box = { 0.7, 0.5, 0.7 },
				speed = { 0, 0 },
				life = { 0.8, 1 },
				size = { { 0, 1.2 }, { 1, 1.5 } },
				transparency = { { 0, 0.2 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				flipbook = FOUR,
				zOffset = 1,
				stream = { from = 0.05, to = 1.15, rate = { 2, 6 }, ease = "in" },
			}),
			{
				name = "puddle",
				texture = "goo_acid_puddle",
				role = "keep",
				at = "ground",
				offset = { 0, 0.1, 0 },
				flat = true,
				locked = true,
				count = 1,
				life = { 1.3, 1.3 },
				size = { { 0, 1 }, { 1, 4 } },
				transparency = { { 0, 0.7 }, { 0.8, 0.2 }, { 1, 0.3 } },
				rotation = { 0, 359 },
				zOffset = 0.5,
			},
		},
	},
	-- spore_lance: its mouth gathering a toxic glow: toxic streaks and specks drawn into its mouth, faster and faster,
	-- a toxic light swelling in it
	spore_lance = {
		light = light({ 150, 235, 60 }, 10),
		pieces = {
			pulled("streaks", "needle_glow", { 150, 235, 60 }, {
				at = "front",
				radius = 3,
				orientation = "VelocityParallel",
				size = { { 0, 0.8 }, { 1, 0.2 } },
				lightEmission = 0.8,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			pulled("specks", "dot_round", { 190, 255, 90 }, {
				at = "front",
				radius = 2.4,
				size = { { 0, 0.45 }, { 0.5, 0.35 }, { 1, 0.1 } },
				lightEmission = 0.6,
				stream = { from = 0.1, to = 1.15, rate = { 8, 24 }, ease = "in" },
			}),
			swell("maw", { 150, 235, 60 }, 3, { at = "front", lightEmission = 0.7 }),
		},
	},
	-- mold_drain: its veil reaching out: pale mould threads stretching out ahead of it, a sickly green light drawn in,
	-- a green glow swelling
	mold_drain = {
		pieces = {
			rising("threads", "goo_snare_vine_strip", { { 235, 245, 215 }, { 190, 225, 160 } }, {
				at = "front",
				shape = "Box",
				radius = false,
				box = { 0.6, 0.4, 0.1 },
				direction = "Front",
				orientation = "VelocityParallel",
				speed = { 3, 5 },
				drag = 2,
				life = { 0.5, 0.7 },
				size = { { 0, 1.2 }, { 0.5, 2.8 }, { 1, 2 } },
				transparency = { { 0, 0.2 }, { 0.2, 0 }, { 0.8, 0.05 }, { 1, 1 } },
				lightEmission = 0.25,
				stream = { from = 0.05, to = 1.15, rate = { 6, 16 }, ease = "in" },
			}),
			pulled("motes", "dot_round", { 170, 245, 120 }, {
				radius = 2.8,
				size = { { 0, 0.6 }, { 0.5, 0.45 }, { 1, 0.1 } },
				lightEmission = 0.6,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			swell("glow", { 150, 240, 115 }, 3.8, { lightEmission = 0.6 }),
		},
	},
	-- EMBER LAVA BOSSES (V2 step 4): the Emberclot (a mini-boss with a cracked crust and a molten core) and the Cruciblob
	-- (a boss with a crown of boiling lava and black cracked shoulders). Each wind-up streams for as long as its charge
	-- (its own `markers`), the rest as the others.
	-- heat_ring (1.3 s): its crust cracking: chips of black glowing crust popping off it, its core glowing red through,
	-- embers lifting round it, a hot ring closing on the ground
	heat_ring = {
		markers = { full = 1.3, peak = 1.1 },
		light = light({ 255, 80, 40 }, 10),
		pieces = {
			rising("crust", "cg_ember_rocks", nil, {
				role = "keep",
				at = "body",
				shape = "Sphere",
				radius = 1.7,
				speed = { 2, 4 },
				spread = { 40, 40 },
				accel = { 0, -16, 0 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.5 }, { 1, 0.35 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				rotation = { -180, 180 },
				rotSpeed = { -200, 200 },
				flipbook = { layout = "Grid2x2", mode = "Loop", fps = { 0, 0 }, random = true },
				stream = { from = 0.1, to = 1.25, rate = { 4, 16 }, ease = "in" },
			}),
			swell("core", { 255, 70, 30 }, 3.8, {
				life = { 1.4, 1.4 },
				transparency = { { 0, 0.95 }, { 0.8, 0.3 }, { 1, 0.25 } },
				lightEmission = 0.8,
			}),
			rising("embers", "embers_fly", { { 255, 190, 90 }, { 255, 90, 25 } }, {
				radius = 2.6,
				speed = { 4, 7 },
				accel = { 0, 3, 0 },
				life = { 0.5, 0.8 },
				size = { { 0, 0 }, { 0.2, 0.45 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.1, to = 1.25, rate = { 6, 20 }, ease = "in" },
			}),
			closing("heat", "ring_crisp", { 255, 110, 40 }, 10, {
				lightEmission = 0.4,
				bursts = { { 0.1, 1 }, { 0.55, 1 }, { 1, 1 } },
			}),
		},
	},
	-- spark_lob (1.0 s): its molten jaw gathering sparks: sparks drawn into its mouth faster and faster, little flames
	-- licking up at its lips, an orange glow swelling there
	spark_lob = {
		markers = { full = 1, peak = 0.85 },
		light = light({ 255, 150, 60 }, 9),
		pieces = {
			pulled("sparks", "spark_dot", { 255, 205, 100 }, {
				at = "front",
				radius = 3,
				size = { { 0, 0.5 }, { 0.5, 0.35 }, { 1, 0.1 } },
				lightEmission = 1,
				stream = { from = 0.05, to = 0.95, rate = { 10, 34 }, ease = "in" },
			}),
			rising("licks", "flame_tiny_flip", nil, {
				role = "keep",
				at = "front",
				shape = "Box",
				radius = false,
				box = { 0.5, 0, 0.2 },
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				life = { 0.35, 0.5 },
				size = { { 0, 0.4 }, { 0.4, 0.9 }, { 1, 0.5 } },
				flipbook = EIGHT,
				lightEmission = 0.3,
				stream = { from = 0.1, to = 0.95, rate = { 6, 20 }, ease = "in" },
			}),
			swell("jaw", { 255, 150, 50 }, 2.8, {
				at = "front",
				life = { 1, 1 },
				lightEmission = 0.6,
			}),
		},
	},
	-- molten_fan (1.4 s): its crown of lava boiling over: lava lumps bubbling up out of its crown, molten drops spilling
	-- down over it, spiky flames on the crown, an orange glow swelling
	molten_fan = {
		markers = { full = 1.4, peak = 1.2 },
		light = light({ 255, 140, 50 }, 12),
		pieces = {
			rising("boil", "cg_lava_blob_flip", nil, {
				role = "keep",
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.7, 0, 0.5 },
				speed = { 2, 4 },
				accel = { 0, -12, 0 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.5 }, { 0.3, 1.1 }, { 1, 0.8 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				lightEmission = 0.3,
				stream = { from = 0.05, to = 1.35, rate = { 4, 14 }, ease = "in" },
			}),
			rising("spill", "droplet_gloss", { { 255, 225, 110 }, { 255, 140, 35 }, { 230, 70, 20 } }, {
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.9, 0, 0.7 },
				direction = "Bottom",
				orientation = "FacingCameraWorldUp",
				speed = { 0, 1 },
				accel = { 0, -14, 0 },
				life = { 0.45, 0.6 },
				size = { { 0, 0.3 }, { 0.2, 0.6 }, { 1, 0.45 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				lightEmission = 0.4,
				stream = { from = 0.1, to = 1.35, rate = { 6, 20 }, ease = "in" },
			}),
			rising("crown", "flames_spiky_flip", nil, {
				role = "keep",
				at = "head",
				shape = "Box",
				radius = false,
				box = { 0.7, 0, 0.5 },
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				life = { 0.4, 0.55 },
				size = { { 0, 0.8 }, { 0.4, 1.6 }, { 1, 1 } },
				rotation = { -10, 10 },
				flipbook = FOUR,
				lightEmission = 0.3,
				stream = { from = 0.05, to = 1.35, rate = { 6, 18 }, ease = "in" },
			}),
			swell("glow", { 255, 140, 50 }, 4, { at = "head", life = { 1.5, 1.5 } }),
		},
	},
	-- vent_core (1.0 s): a glowing lava crack opening on the floor in front of it, dark smoke and embers rising off it
	vent_core = {
		markers = { full = 1, peak = 0.85 },
		light = light({ 255, 110, 40 }, 9),
		pieces = {
			{
				name = "crack",
				texture = "cg_lava_crack",
				role = "keep",
				at = "ground",
				offset = { 0, 0.1, -3 },
				flat = true,
				locked = true,
				count = 1,
				life = { 1.1, 1.1 },
				size = { { 0, 1 }, { 0.8, 4.5 }, { 1, 5 } },
				transparency = { { 0, 0.8 }, { 0.6, 0.2 }, { 1, 0.1 } },
				rotation = { 0, 359 },
				lightEmission = 1,
				zOffset = 0.5,
			},
			rising("smoke", "smoke_wisp_flip", { { 80, 62, 58 }, { 55, 45, 44 } }, {
				offset = { 0, 0, -3 },
				radius = 1.4,
				speed = { 1.5, 3 },
				life = { 0.6, 0.9 },
				size = { { 0, 0.8 }, { 1, 2.2 } },
				transparency = { { 0, 0.7 }, { 0.3, 0.35 }, { 1, 1 } },
				rotation = { -10, 10 },
				flipbook = FOUR,
				stream = { from = 0.2, to = 0.95, rate = { 3, 10 }, ease = "in" },
			}),
			rising("embers", "embers_fly", { { 255, 200, 90 }, { 255, 100, 25 } }, {
				offset = { 0, 0, -3 },
				radius = 1.4,
				speed = { 4, 8 },
				life = { 0.4, 0.6 },
				size = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.3, to = 0.95, rate = { 6, 20 }, ease = "in" },
			}),
		},
	},
	-- backflash (1.2 s): its black shoulders cracking with light: bright glints flickering over its back, black crust
	-- flaking off behind it, a hot white light swelling at its back
	backflash = {
		light = light({ 255, 200, 120 }, 10),
		pieces = {
			rising("glints", "star_glint_small", { 255, 210, 130 }, {
				at = "body",
				offset = { 0, 0.5, 0.6 },
				shape = "Sphere",
				radius = 1.6,
				shapePartial = 0.5,
				speed = { 0.2, 0.6 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 1 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 1,
				stream = { from = 0.1, to = 1.15, rate = { 6, 26 }, ease = "in" },
			}),
			rising("flakes", "cg_ember_rocks", nil, {
				role = "keep",
				at = "body",
				offset = { 0, 0.6, 0.8 },
				shape = "Box",
				radius = false,
				box = { 0.8, 0.2, 0.2 },
				direction = "Back",
				speed = { 2, 4 },
				accel = { 0, -16, 0 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.45 }, { 1, 0.3 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				rotation = { -180, 180 },
				rotSpeed = { -240, 240 },
				flipbook = { layout = "Grid2x2", mode = "Loop", fps = { 0, 0 }, random = true },
				stream = { from = 0.2, to = 1.15, rate = { 3, 12 }, ease = "in" },
			}),
			swell("flare", { 255, 215, 140 }, 3.6, { offset = { 0, 0.6, 1.2 }, lightEmission = 0.8 }),
		},
	},
	-- FROZEN ICE BOSSES (V2 step 4): Rimetusk's new stomp, the Glazeglut (a translucent frosty mini-boss with ice teeth
	-- and two horns) and the Glaciergut (a boss with two glowing ice ridges on its back and a cracked glowing chest core).
	-- Deep ice blues, no light of their own (the Ice map's near-white floor burns to white under one).
	-- THE HEART'S KING GOO AND HIS COURT (2026-11-27), each special its own design. Deep royal blue, warm gold and
	-- saturated prism colours (the Ice map's floor is pale: nothing near-white, little light on the big pieces)
	-- royal_slam (1.5 s, King Goo): the crown shining: a gold light swelling over his head, gold glints sparkling round it,
	-- beads of royal blue goo rising up his body, gold motes drawn in to the crown from all round, a soft gold ring closing
	-- on the ground
	-- (REAL SIZE, 2026-11-27: King Goo's wind-ups play on his model at his fxScale, 1 today (MonsterLook's StandIn.Sizes
	-- has no "worldboss"), so the numbers here are the studs seen. His body is 24 studs tall and 9 from his middle to his
	-- skin: written for a 5-stud host, pieces 1.5 to 7 round his middle were inside him and his rings on the ground lay
	-- under him. Nothing flat on the ground can be drawn past 20 studs at this scale (the budget's cap, a beam's width), so
	-- what closes on him is a ring of things standing on the ground, drawn in from where the special will reach.)
	-- royal_slam: crown light 4.5 -> 5, gold glints 1.2 round it, goo beads 0.5 to 0.9 rising up his skin (10 round),
	-- gold motes 0.8 drawn in to the crown from 8 round, gold sparks 1.2 closing in on his skin from 18 round
	royal_slam = {
		markers = { full = 1.5, peak = 1.3 },
		pieces = {
			swell("crown", { 255, 195, 60 }, 4.5, { at = "crown", life = { 1.6, 1.6 }, lightEmission = 0.5 }),
			rising("glints", "star_glint_small", { 255, 205, 70 }, {
				at = "crown",
				shape = "Sphere",
				radius = 3,
				speed = { 0.2, 0.6 },
				life = { 0.2, 0.35 },
				size = { { 0, 0 }, { 0.4, 1.2 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 0.8,
				zOffset = 2,
				stream = { from = 0.05, to = 1.45, rate = { 6, 22 }, ease = "in" },
			}),
			rising("beads", "droplet_gloss", ROYAL, {
				offset = { 0, 1, 0 },
				radius = 10,
				height = 0.4,
				speed = { 5, 8 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.5 }, { 0.4, 0.9 }, { 1, 0.3 } },
				transparency = { { 0, 0.2 }, { 0.8, 0 }, { 1, 1 } },
				orientation = "FacingCameraWorldUp",
				stream = { from = 0.1, to = 1.45, rate = { 8, 24 }, ease = "in" },
			}),
			-- gold motes drawn in to the crown from all round him (2026-11-27: the wind-up read in 3D, not only its ring)
			pulled("gather", "glow_dot_small", { { 255, 215, 90 }, { 240, 165, 40 } }, {
				at = "crown",
				radius = 8,
				speed = { 13, 15 },
				size = { { 0, 0.8 }, { 1, 0.15 } },
				lightEmission = 0.6,
				stream = { from = 0.15, to = 1.45, rate = { 6, 20 }, ease = "in" },
			}),
			-- (a flat ring sphere, 0.4 high, its pictures sent in: a ring of gold sparks closing on him)
			pulled("ring", "star_glint_small", { { 255, 205, 70 }, { 240, 165, 40 } }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				radius = 18,
				height = 0.4,
				speed = { 14, 16 },
				life = { 0.5, 0.55 },
				size = { { 0, 0.6 }, { 0.3, 1.2 }, { 1, 0.6 } },
				lightEmission = 0.5,
				stream = { from = 0.1, to = 1.45, rate = { 8, 22 }, ease = "in" },
			}),
		},
	},
	-- prism_ray (1.5 s, King Goo): motes of every colour streaming in to one bright crystal point in front of him
	prism_ray = {
		markers = { full = 1.5, peak = 1.3 },
		pieces = {
			pulled("motes", "star_glint_small", PRISM, {
				at = "front",
				radius = 4,
				size = { { 0, 1 }, { 1, 0.2 } },
				lightEmission = 0.7,
				stream = { from = 0.1, to = 1.45, rate = { 10, 30 }, ease = "in" },
			}),
			pulled("dust", "glow_dot_small", PRISM, {
				at = "front",
				radius = 2.6,
				size = { { 0, 0.7 }, { 1, 0.1 } },
				lightEmission = 0.5,
				stream = { from = 0.3, to = 1.45, rate = { 6, 18 }, ease = "in" },
			}),
			swell("point", { 255, 215, 120 }, 2.6, { at = "front", life = { 1.6, 1.6 }, lightEmission = 0.9 }),
		},
	},
	-- goo_tide (1.5 s, King Goo): he breathes in: droplets of royal goo and wind streaks pulled in to his body, a wave
	-- ring closing on the ground
	-- goo_tide (real studs, his fxScale 1): goo drops 0.2 to 1 and wind streaks 0.6 to 1.6 pulled in to his skin from 16
	-- and 17 round his middle, and goo drawn in off the ground from the tide's own edge, 25 round: drops 0.4 to 1.1
	goo_tide = {
		markers = { full = 1.5, peak = 1.3 },
		pieces = {
			pulled("drops", "droplet_gloss", ROYAL, {
				radius = 16,
				speed = { 13, 15 },
				size = { { 0, 1 }, { 1, 0.2 } },
				orientation = "FacingCameraWorldUp",
				stream = { from = 0.1, to = 1.45, rate = { 8, 24 }, ease = "in" },
			}),
			pulled("wind", "streak_needle", { { 90, 135, 245 }, { 50, 90, 220 } }, {
				radius = 17,
				orientation = "VelocityParallel",
				speed = { 15, 17 },
				size = { { 0, 1.6 }, { 1, 0.6 } },
				lightEmission = 0.1,
				stream = { from = 0.2, to = 1.45, rate = { 6, 18 }, ease = "in" },
			}),
			-- (a flat ring sphere on the ground, its drops sent in toward him)
			pulled("edge", "droplet_gloss", { { 50, 90, 225 }, { 35, 65, 200 } }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				radius = 25,
				height = 0.4,
				speed = { 22, 26 },
				life = { 0.6, 0.7 },
				size = { { 0, 0.5 }, { 0.3, 1.1 }, { 1, 0.4 } },
				orientation = "FacingCameraWorldUp",
				stream = { from = 0.1, to = 1.45, rate = { 10, 26 }, ease = "in" },
			}),
		},
	},
	-- crown_nova (2 s, King Goo): the crown rising over his head: gold halos climbing off it, gold rays, sparks gathering
	-- into it from all round, a gold light swelling
	crown_nova = {
		markers = { full = 2, peak = 1.8 },
		pieces = {
			rising("halo", "ring_halo", { 255, 195, 60 }, {
				at = "head",
				shape = false,
				radius = false,
				flat = true,
				direction = "Top",
				speed = { 1.6, 1.6 },
				life = { 1, 1 },
				size = { { 0, 2 }, { 1, 5 } },
				transparency = { { 0, 0.4 }, { 0.3, 0 }, { 1, 1 } },
				lightEmission = 0.4,
				zOffset = 1,
				stream = false,
				bursts = { { 0.1, 1 }, { 0.7, 1 }, { 1.3, 1 } },
			}),
			rising("rays", "star_glint_sharp", { 255, 210, 80 }, {
				at = "crown",
				shape = "Sphere",
				radius = 0.6,
				speed = { 0.1, 0.3 },
				life = { 0.3, 0.45 },
				size = { { 0, 0.5 }, { 0.4, 2.2 }, { 1, 0.4 } },
				transparency = { { 0, 0.2 }, { 0.5, 0 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { -60, 60 },
				lightEmission = 0.9,
				zOffset = 2,
				stream = { from = 0.1, to = 1.95, rate = { 4, 14 }, ease = "in" },
			}),
			-- (real studs, his fxScale 1: sparks 0.1 to 0.9 drawn in from 9 round the crown over his 18-wide head)
			pulled("sparks", "star_glint_small", { { 255, 215, 90 }, { 240, 160, 35 } }, {
				at = "crown",
				radius = 9,
				speed = { 15, 17 },
				size = { { 0, 0.9 }, { 1, 0.1 } },
				lightEmission = 0.8,
				stream = { from = 0.2, to = 1.95, rate = { 8, 26 }, ease = "in" },
			}),
			swell("sun", { 255, 190, 55 }, 8, { at = "crown", life = { 2.1, 2.1 }, lightEmission = 0.6 }),
		},
	},
	-- crown_barrage (1.2 s, King Goo): crystal shards of the crown circling it faster and faster, gold glints on them
	-- (real studs, his fxScale 1: shards 0.8 to 1.6 in a ring 10 across over his head, a crown light 6)
	crown_barrage = {
		pieces = {
			rising("shards", "shard_crystal", { { 60, 105, 240 }, { 35, 70, 205 } }, {
				at = "crown",
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 5,
				height = 0.4,
				speed = { 0, 0 },
				life = { 0.5, 0.6 },
				size = { { 0, 0.8 }, { 0.3, 1.6 }, { 1, 1 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = 0.15,
				stream = { from = 0.05, to = 1.15, rate = { 8, 22 }, ease = "in" },
			}),
			rising("glints", "star_glint_small", { 255, 205, 70 }, {
				at = "crown",
				shape = "Sphere",
				radius = 5,
				speed = { 0.2, 0.5 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 1.2 }, { 1, 0 } },
				lightEmission = 0.9,
				zOffset = 2,
				stream = { from = 0.1, to = 1.15, rate = { 6, 18 }, ease = "in" },
			}),
			swell("crown", { 255, 195, 60 }, 6, { at = "crown", life = { 1.3, 1.3 }, lightEmission = 0.5 }),
		},
	},
	-- prismatic_ward (1 s, King Goo): crystal facets of every colour gathering at his chest, prism glints flickering
	-- (real studs, his fxScale 1: facets 0.25 to 1.6 drawn in to his skin from 14 round his chest; the glints 1.2 and the
	-- light 5 on his front, where they show, not in his middle, 9 inside his skin)
	prismatic_ward = {
		markers = { full = 1, peak = 0.85 },
		pieces = {
			pulled("facets", "shard_crystal", { { 60, 105, 240 }, { 150, 85, 255 }, { 50, 190, 230 } }, {
				at = "chest",
				radius = 14,
				speed = { 11, 13 },
				size = { { 0, 1.6 }, { 1, 0.25 } },
				rotation = { 0, 359 },
				lightEmission = 0.15,
				stream = { from = 0.05, to = 0.95, rate = { 10, 26 }, ease = "in" },
			}),
			rising("glints", "star_glint_small", PRISM, {
				at = "front",
				shape = "Sphere",
				radius = 3,
				speed = { 0.2, 0.5 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 1.2 }, { 1, 0 } },
				lightEmission = 0.8,
				zOffset = 2,
				stream = { from = 0.1, to = 0.95, rate = { 6, 18 }, ease = "in" },
			}),
			swell("core", { 120, 100, 245 }, 5, { at = "front", life = { 1.1, 1.1 }, lightEmission = 0.5 }),
		},
	},
	-- crystal_lance (1.2 s, Royal Lancer): its lance tip glinting, crystal sparks lining up along the lance in front of it
	crystal_lance = {
		pieces = {
			rising("glints", "star_glint_sharp", { 255, 210, 80 }, {
				at = "front",
				offset = { 0, 0.4, 0 },
				shape = "Sphere",
				radius = 0.4,
				speed = { 0.1, 0.3 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 1.3 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 0.9,
				zOffset = 2,
				stream = { from = 0.1, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
			rising("sparks", "shard_thin", { { 70, 115, 245 }, { 40, 80, 215 } }, {
				at = "front",
				offset = { 0, 0.4, 0 },
				shape = "Box",
				radius = false,
				box = { 0.1, 0.1, 1.6 },
				direction = "Front",
				orientation = "VelocityParallel",
				speed = { 3, 6 },
				life = { 0.2, 0.3 },
				size = { { 0, 0.9 }, { 1, 0.3 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				lightEmission = 0.15,
				stream = { from = 0.05, to = 1.15, rate = { 6, 20 }, ease = "in" },
			}),
			swell("tip", { 255, 195, 70 }, 2.4, { at = "front", life = { 1.3, 1.3 }, lightEmission = 0.6 }),
		},
	},
	-- facet_quake (1.2 s, Gemstone Golem): its gems glowing, pebbles and gem chips lifting off the ground round it, a
	-- soft ring of spikes closing
	facet_quake = {
		pieces = {
			swell("gems", { 190, 120, 255 }, 3.4, { lightEmission = 0.5 }),
			rising("chips", "shard_crystal", { { 150, 85, 255 }, { 50, 190, 230 }, { 255, 200, 60 } }, {
				radius = 3,
				speed = { 3, 6 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.6 }, { 0.4, 1.1 }, { 1, 0.4 } },
				rotation = { 0, 359 },
				rotSpeed = { -150, 150 },
				lightEmission = 0.15,
				stream = { from = 0.05, to = 1.15, rate = { 8, 22 }, ease = "in" },
			}),
			rising("pebbles", "rocks", nil, {
				role = "keep",
				radius = 3,
				speed = { 1, 3 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.5 }, { 1, 0.4 } },
				rotSpeed = { -200, 200 },
				flipbook = STONE,
				stream = { from = 0.1, to = 1.15, rate = { 4, 12 }, ease = "in" },
			}),
			closing("ring", "ring_spiky_soft", { 130, 70, 225 }, 14, { lightEmission = 0.1 }),
		},
	},
	-- shard_halo (1.2 s, Ring Keeper): two rings of shards (blue at its chest, gold at its waist) forming round it faster and faster, a gold light in its middle
	shard_halo = {
		pieces = {
			rising("ringA", "shard_crystal", { { 60, 105, 240 }, { 35, 70, 205 } }, {
				at = "chest",
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 2.2,
				height = 0.2,
				speed = { 0, 0 },
				life = { 0.4, 0.5 },
				size = { { 0, 0.4 }, { 0.3, 0.9 }, { 1, 0.5 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = 0.15,
				stream = { from = 0.05, to = 1.15, rate = { 8, 20 }, ease = "in" },
			}),
			rising("ringB", "shard_crystal", { 245, 185, 50 }, {
				at = "waist",
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 2.8,
				height = 0.2,
				speed = { 0, 0 },
				life = { 0.4, 0.5 },
				size = { { 0, 0.4 }, { 0.3, 0.9 }, { 1, 0.5 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = 0.2,
				stream = { from = 0.05, to = 1.15, rate = { 6, 16 }, ease = "in" },
			}),
			swell("core", { 255, 195, 60 }, 2.8, { at = "chest", lightEmission = 0.6 }),
		},
	},
	-- rime_stomp (1.2 s, Rimetusk): its snow fur bristling: frost wisps lifting off its body, rime mounds rising round
	-- its feet, a cracked ring closing
	rime_stomp = {
		pieces = {
			rising("fur", "frost_wisp_flip", { { 90, 165, 250 }, { 50, 115, 225 } }, {
				at = "body",
				shape = "Sphere",
				radius = 2,
				speed = { 0.5, 1.5 },
				life = { 0.4, 0.6 },
				size = { { 0, 0.6 }, { 0.4, 1.3 }, { 1, 0.6 } },
				rotation = { -20, 20 },
				flipbook = FOUR,
				lightEmission = 0.1,
				stream = { from = 0.05, to = 1.15, rate = { 8, 26 }, ease = "in" },
			}),
			rising("rime", "rime_flip", nil, {
				role = "keep",
				radius = 3,
				speed = { 0, 0 },
				orientation = "FacingCameraWorldUp",
				offset = { 0, 0.5, 0 },
				life = { 0.7, 0.9 },
				size = { { 0, 1 }, { 1, 1.1 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				flipbook = FOUR,
				stream = { from = 0.15, to = 1.15, rate = { 4, 14 }, ease = "in" },
			}),
			closing("ring", "ring_cracked", { 60, 140, 240 }, 14, { lightEmission = 0.1 }),
		},
	},
	-- frost_gasp (1.2 s, Glazeglut): it breathes in and clouds over: a frosty cloud thickening on its body, snow crystals
	-- drawn into its mouth, a cold blue light swelling in it
	frost_gasp = {
		pieces = {
			rising("cloud", "smoke_frost", nil, {
				role = "keep",
				at = "body",
				shape = "Sphere",
				radius = 1.6,
				speed = { 0.2, 0.6 },
				life = { 0.6, 0.8 },
				size = { { 0, 1 }, { 1, 2.4 } },
				transparency = { { 0, 0.8 }, { 0.3, 0.35 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { -30, 30 },
				stream = { from = 0.05, to = 1.15, rate = { 4, 16 }, ease = "in" },
			}),
			pulled("crystals", "snow_crystals_flip", { { 90, 165, 250 }, { 55, 125, 230 } }, {
				at = "front",
				radius = 3.6,
				size = { { 0, 0.8 }, { 1, 0.2 } },
				flipbook = FLAKES,
				lightEmission = 0.15,
				stream = { from = 0.1, to = 1.15, rate = { 8, 24 }, ease = "in" },
			}),
			swell("chill", { 90, 160, 250 }, 3.6, { lightEmission = 0.3 }),
		},
	},
	-- ice_bite (1.0 s, Glazeglut): its ice-tooth jaw opening wide: rows of ice teeth parting, cold glints in its mouth
	ice_bite = {
		markers = { full = 1, peak = 0.85 },
		pieces = {
			rising("upper", "shard_crystal", { { 110, 185, 255 }, { 60, 140, 240 } }, {
				at = "front",
				offset = { 0, 0.35, 0 },
				shape = "Box",
				radius = false,
				box = { 0.6, 0, 0.1 },
				direction = "Top",
				orientation = "FacingCameraWorldUp",
				speed = { 0.6, 1 },
				life = { 0.3, 0.4 },
				size = { { 0, 0.5 }, { 0.3, 1.2 }, { 1, 1 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				rotation = { 180, 180 },
				lightEmission = 0.1,
				zOffset = 1.5,
				stream = { from = 0.05, to = 0.95, rate = { 8, 22 }, ease = "in" },
			}),
			rising("lower", "shard_crystal", { { 110, 185, 255 }, { 60, 140, 240 } }, {
				at = "front",
				offset = { 0, -0.35, 0 },
				shape = "Box",
				radius = false,
				box = { 0.6, 0, 0.1 },
				direction = "Bottom",
				orientation = "FacingCameraWorldUp",
				speed = { 0.6, 1 },
				life = { 0.3, 0.4 },
				size = { { 0, 0.5 }, { 0.3, 1.2 }, { 1, 1 } },
				transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
				rotation = { 0, 0 },
				lightEmission = 0.1,
				zOffset = 1.5,
				stream = { from = 0.05, to = 0.95, rate = { 8, 22 }, ease = "in" },
			}),
			rising("glints", "star_glint_small", { 120, 195, 255 }, {
				at = "front",
				shape = "Sphere",
				radius = 0.5,
				speed = { 0.2, 0.5 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 1 }, { 1, 0 } },
				lightEmission = 0.6,
				zOffset = 2,
				stream = { from = 0.2, to = 0.95, rate = { 4, 14 }, ease = "in" },
			}),
			swell("maw", { 90, 160, 250 }, 3, { at = "front", life = { 1.1, 1.1 }, lightEmission = 0.3 }),
		},
	},
	-- hail_rails (1.5 s, Glaciergut): its back ridges glowing: needles of blue light rising off the two ridges, hail
	-- shards streaming up high over it, a blue glow gathering up there
	hail_rails = {
		markers = { full = 1.5, peak = 1.3 },
		pieces = {
			rising("ridges", "needle_glow", { 110, 185, 255 }, {
				at = "body",
				offset = { 0, 0.9, 0.4 },
				shape = "Box",
				radius = false,
				box = { 0.8, 0, 0.6 },
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				life = { 0.3, 0.45 },
				size = { { 0, 0.4 }, { 0.4, 1.4 }, { 1, 0.6 } },
				transparency = { { 0, 0.2 }, { 0.5, 0 }, { 1, 1 } },
				lightEmission = 0.8,
				stream = { from = 0.05, to = 1.45, rate = { 6, 22 }, ease = "in" },
			}),
			rising("hail", "shard_crystal", { { 110, 185, 255 }, { 60, 140, 240 } }, {
				at = "body",
				shape = "Sphere",
				radius = 1,
				speed = { 12, 16 },
				spread = { 10, 10 },
				life = { 0.45, 0.6 },
				size = { { 0, 0.8 }, { 1, 0.4 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				orientation = "VelocityParallel",
				lightEmission = 0.1,
				stream = { from = 0.2, to = 1.45, rate = { 6, 22 }, ease = "in" },
			}),
			swell("sky", { 100, 175, 255 }, 4.5, {
				offset = { 0, 7, 0 },
				life = { 1.6, 1.6 },
				lightEmission = 0.5,
			}),
		},
	},
	-- frozen_shell (1.0 s, Glaciergut): its chest core cracking with light: a pale blue light swelling at its chest,
	-- glints flickering on the cracks, frost crystals drawn into it
	frozen_shell = {
		markers = { full = 1, peak = 0.85 },
		pieces = {
			swell("core", { 140, 210, 255 }, 3, {
				at = "chest",
				life = { 1.1, 1.1 },
				transparency = { { 0, 0.9 }, { 0.8, 0.2 }, { 1, 0.15 } },
				lightEmission = 0.9,
			}),
			rising("cracks", "star_glint_small", { 150, 215, 255 }, {
				at = "chest",
				shape = "Sphere",
				radius = 0.9,
				speed = { 0.2, 0.5 },
				life = { 0.15, 0.25 },
				size = { { 0, 0 }, { 0.4, 0.9 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 1,
				stream = { from = 0.05, to = 0.95, rate = { 6, 22 }, ease = "in" },
			}),
			pulled("rime", "snow_crystals_flip", { { 100, 175, 255 }, { 60, 135, 240 } }, {
				at = "chest",
				radius = 3,
				size = { { 0, 0.8 }, { 1, 0.2 } },
				flipbook = FLAKES,
				lightEmission = 0.15,
				stream = { from = 0.1, to = 0.95, rate = { 8, 22 }, ease = "in" },
			}),
		},
	},
	-- sleet_crash (1.2 s, Glaciergut): its body rising for the leap: snow puffs kicked up round its feet, flakes swirling
	-- up past it, a sleet ring closing
	sleet_crash = {
		pieces = {
			rising("kick", "smoke_frost", nil, {
				role = "keep",
				radius = 2.6,
				speed = { 2, 4 },
				life = { 0.5, 0.7 },
				size = { { 0, 1 }, { 1, 2.6 } },
				transparency = { { 0, 0.7 }, { 0.3, 0.3 }, { 1, 1 } },
				rotation = { 0, 359 },
				stream = { from = 0.3, to = 1.15, rate = { 4, 16 }, ease = "in" },
			}),
			rising("flakes", "snow_crystals_flip", { { 90, 165, 250 }, { 55, 125, 230 } }, {
				radius = 3.2,
				speed = { 6, 10 },
				life = { 0.5, 0.7 },
				size = { { 0, 0.7 }, { 1, 0.4 } },
				rotation = { 0, 359 },
				rotSpeed = { -200, 200 },
				flipbook = FLAKES,
				lightEmission = 0.1,
				stream = { from = 0.1, to = 1.15, rate = { 6, 22 }, ease = "in" },
			}),
			closing("ring", "ring_wave", { 60, 140, 240 }, 16, { lightEmission = 0.1 }),
		},
	},
}

return {
	id = "skill.monster_windup",
	name = "Monster Windup",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"dungeon",
		"monster",
		"boss",
		"charge",
		"windup",
		"skill",
		"per_creature",
		"green",
		"purple",
		"fire",
		"ice",
		"shadow",
		"toxic",
		"lava",
		"frost",
	},
	blend = "normal",
	palette = {},
	tintable = false,
	follow = true,
	markers = { full = 1.2, peak = 1 },
	pieces = variants.root_snare.pieces,
	variants = variants,
	defaultVariant = "root_snare",
	source = {
		from = "Goo Lineage V2 (2026-11-12): the dungeon monsters' specials",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (acidDrop, moteArcane, spore, ringArcane)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
	notes = "The wind-up of a boss's or mini-boss's special, played on the monster with follow = true, opts.variant = the special's key (Config.Dungeon.Fx.Monsters[id].skills[key].variant); cancelled softly as skill.monster_special of the same variant comes down. Holds about 1.2 s; the Ember Lava and Frozen Ice bosses' streams last their own charge (heat_ring 1.3, spark_lob 1.0, molten_fan 1.4, vent_core 1.0, backflash 1.2, rime_stomp 1.2, frost_gasp 1.2, ice_bite 1.0, hail_rails 1.5, frozen_shell 1.0, sleet_crash 1.2 s).",
}
