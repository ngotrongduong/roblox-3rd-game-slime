-- Monster Special: what comes down when a dungeon monster's special goes off (Goo Lineage V2, 2026-11-12), one variant
-- per special, each with its own pictures, motion and burst (never one effect recoloured). The game plays it at the
-- caster's centre (a wall, a mend, a burst round itself) or at the target's spot (a bite, a blow, a breath, a fall); the
-- special's blows still land as the monster's own hit effect on top. The bosses' and mini-bosses' variants have a
-- wind-up of the same name (skill.monster_windup). Numbers are studs on a 5-stud box (the game scales them by the
-- monster's size). Solid pictures first (smoke, leaves, rocks, shards, glossy drops), lightEmission 0 to 0.4, so they read
-- on the bright maps; the added glows are small accents. A regular's release is about 60 particles at most, a boss's
-- about 120. (`embers_fly` is dark-backed: worn fully added, lightEmission 1, or its grey square shows on a bright map;
-- the packs' 4 x 4 explosion is pixelated at this size, the library's sharp redraw `explosion_sharp_1..3` is not.)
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
local LEAVES = { layout = "Grid2x2", mode = "Random" }
local ROCKS = { layout = "Grid2x2", mode = "PingPong", fps = { 0, 0 }, random = true }
local FLAKES = { layout = "Grid4x4", mode = "Loop", fps = { 1, 2 }, random = true }
local SHARP = { layout = "Grid2x2", mode = "OneShot" }

-- A ring (or any flat picture) lying on the ground, racing out to `width` studs. (A hair over the floor and drawn a
-- little toward the camera: on the floor itself, or pushed away from the camera, the floor hid it.)
local function wave(name, texture, color, width, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, 0.1, 0 },
		flat = true,
		count = 1,
		life = { 0.7, 0.7 },
		size = { { 0, width * 0.25 }, { 0.3, width * 0.8 }, { 1, width } },
		transparency = { { 0, 0 }, { 0.5, 0.2 }, { 1, 1 } },
		zOffset = 0.5,
	}, over)
end

-- A throw: `count` bits flung up and out from the centre, falling back.
local function fling(name, texture, color, count, speed, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		count = count,
		life = { 0.5, 1 },
		size = { { 0, 1.2 }, { 1, 0.4 } },
		transparency = { { 0, 0 }, { 0.7, 0.15 }, { 1, 1 } },
		speed = speed,
		spread = { 70, 70 },
		direction = "Top",
		accel = { 0, -14, 0 },
		drag = 1.2,
		rotation = { 0, 359 },
		rotSpeed = { -180, 180 },
		zOffset = 2,
	}, over)
end

-- One picture flaring at the centre and fading.
local function pop(name, texture, color, size, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		count = 1,
		life = { 0.45, 0.45 },
		size = { { 0, size * 0.5 }, { 0.2, size }, { 1, size * 1.15 } },
		transparency = { { 0, 0.2 }, { 0.15, 0 }, { 0.6, 0.2 }, { 1, 1 } },
		rotation = { 0, 359 },
		zOffset = 2,
	}, over)
end

-- Things standing up out of the ground in a ring, `height` studs tall.
local function rise(name, texture, color, count, height, radius, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, height * 0.4, 0 },
		shape = "Disc",
		shapeStyle = "Surface",
		radius = radius,
		orientation = "FacingCameraWorldUp",
		direction = "Top",
		count = count,
		speed = { 1, 2 },
		life = { 0.7, 1 },
		size = { { 0, height * 0.2 }, { 0.25, height }, { 0.8, height }, { 1, height * 0.8 } },
		transparency = { { 0, 0.3 }, { 0.15, 0 }, { 0.75, 0.1 }, { 1, 1 } },
		zOffset = 1,
	}, over)
end

-- Sparks hanging in the air over the spot, `lift` studs up in a ball `radius` wide, twinkling one after another (the
-- top layer of a release seen in 3D: the owner, 2026-11-27, "many skills have no depth, only 2D pictures on one plane").
local function glitter(name, texture, color, count, lift, radius, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, lift, 0 },
		shape = "Sphere",
		shapeStyle = "Volume",
		radius = radius,
		speed = { 0.3, 1 },
		spread = { 180, 180 },
		accel = { 0, 1.5, 0 },
		life = { 0.35, 0.6 },
		size = { { 0, 0 }, { 0.3, 1 }, { 1, 0 } },
		transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
		rotation = { 0, 359 },
		lightEmission = 0.8,
		zOffset = 2,
		stream = { from = 0.05, to = 0.6, rate = { count * 2.4, count * 1.2 } },
	}, over)
end

local ORANGE = { { 255, 225, 110 }, { 255, 140, 35 } }
local GREENS = { { 110, 190, 60 }, { 70, 150, 50 } }
-- (ice and frost in a deep ice blue with little light of their own, never near-white: the Ice map's floor is near-white
-- (#ddebf5) and swallowed the pale blues too, on its own colour in the showroom)
local ICE = { { 110, 185, 255 }, { 60, 140, 240 } }
local SNOW = { 165, 212, 255 }
local FROST = { 70, 150, 245 }
local FROST_CLOUD = { { 150, 200, 255 }, { 95, 160, 245 } }
local LIME = { { 215, 255, 60 }, { 160, 240, 40 } }
-- (Sunny Meadow's second pair of bosses, V2 step 4: moss, earth browns and pollen for Mossgorge; Thornmaw adds poison
-- green and bark)
local MOSS = { { 85, 135, 50 }, { 120, 165, 60 } }
local EARTH = { 150, 120, 80 }
local POLLEN = { { 215, 235, 95 }, { 180, 215, 70 } }
local POISON = { { 155, 235, 55 }, { 115, 200, 40 } }
local BARK = { { 135, 95, 55 }, { 100, 70, 42 } }
local STILL = { layout = "Grid2x2", mode = "PingPong", fps = { 0, 0 }, random = true }
-- (the Mushroom Grove's pair of bosses, V2 step 4: violet fire for the Duskglob, toxic green for the Veilgullet)
local EIGHT = { layout = "Grid8x8", mode = "OneShot" }
local VIOLET_FIRE = { { 0, { 170, 90, 255 } }, { 1, { 90, 45, 135 } } }
local TOXIC = { { 175, 245, 70 }, { 120, 210, 50 } }
-- (the Ember Lava bosses: molten drops and black ash; the Frozen Ice bosses: a deeper ice blue for spikes on the white
-- floor)
local MOLTEN = { { 255, 225, 110 }, { 255, 140, 35 }, { 230, 70, 20 } }
local ASH = { { 70, 55, 50 }, { 45, 38, 36 } }
local DEEP = { { 80, 160, 250 }, { 40, 105, 220 } }
-- (the Heart's King Goo and his court: royal blue goo, warm gold, crystal in royal blue and gold, prism colours)
local ROYAL_DEEP = { { 60, 100, 235 }, { 35, 65, 200 } }
local ROYAL_SHARDS = { { 245, 185, 50 }, { 65, 105, 240 }, { 40, 75, 210 } }
local GOLD = { { 255, 205, 70 }, { 240, 160, 35 } }
local PRISM =
	{ { 255, 70, 70 }, { 255, 170, 30 }, { 255, 225, 60 }, { 70, 210, 90 }, { 50, 160, 255 }, { 150, 85, 255 } }

-- THE REAL SIZE OF THE HEART'S RELEASES (2026-11-27). The game plays an area special's release as wide as the ground it
-- hits (client ZombieFight landPart: scale = reach / 5, the reach a circle's or a spot's radius, half a lane's width at
-- its spot), so the Heart's play at 0.5 to 20 times what they say; authored for a 5-stud box, King Goo's tide threw
-- 7-stud drops and its ground was cut by the budget's 20-stud cap. So they are written in the studs the player sees (a
-- player is 5 studs, a slime 3 to 5) and divided here by the scale they play at: a piece's size, speed, accel, offset,
-- radius, height and zOffset, a beam's from, to and width (a beam's zOffset is not scaled).
local SLAM = 2 * 22 * math.tan(math.rad(50)) / 2 / 5 -- royal_slam: a 100 degree cone 44 long, one spot 22 out, reach 26.2
local TIDE = 26 / 5 -- goo_tide: a circle of 26 round him
local NOVA = 100 / 5 -- crown_nova: a circle of 100, the whole field
local BARRAGE = 5 / 5 -- crown_barrage: spots of 5
local RAY = 7 / 2 / 5 -- prism_ray: a lane 7 wide (90 long: four spots 22.5 apart)
local LANCE = 5 / 2 / 5 -- crystal_lance: a lane 5 wide (30 long: four spots 7.5 apart)
local QUAKE = 10 / 5 -- facet_quake: a circle of 10 round the Gemstone Golem
local HALO = 3.5 / 5 -- shard_halo: spots of 3.5
-- prismatic_ward: played at his feet at his fxScale, his look's size against a plain one (MonsterLook: StandIn.Sizes has no
-- "worldboss", so 1); his body is 24 studs tall and 9 from his middle to his skin (Config.Raid girth)
local WARD = 1
local KING_MIDDLE = 12

local function divided(keys, k)
	local out = {}
	for index, key in keys do
		out[index] = { key[1], key[2] / k, if key[3] then key[3] / k else nil }
	end
	return out
end

local function each(triple, k)
	return { triple[1] / k, triple[2] / k, triple[3] / k }
end

-- A variant written in real studs, as it is authored for scale `k`.
local function real(k, variant)
	local out = table.clone(variant)
	out.pieces = {}
	for index, given in variant.pieces do
		local piece = table.clone(given)
		piece.size = divided(piece.size, k)
		if piece.speed then
			piece.speed = { piece.speed[1] / k, (piece.speed[2] or piece.speed[1]) / k }
		end
		for _, field in { "accel", "offset" } do
			if piece[field] then
				piece[field] = each(piece[field], k)
			end
		end
		for _, field in { "radius", "height", "zOffset" } do
			if piece[field] then
				piece[field] /= k
			end
		end
		out.pieces[index] = piece
	end
	if variant.beams then
		out.beams = {}
		for index, given in variant.beams do
			local beam = table.clone(given)
			beam.from = each(beam.from, k)
			beam.to = each(beam.to, k)
			beam.width = { beam.width[1] / k, (beam.width[2] or beam.width[1]) / k }
			out.beams[index] = beam
		end
	end
	return out
end

-- A soft round picture lying on the ground as one flat BEAM, `radius` studs to its visible rim (a particle stops at the
-- budget's 20 studs). glow_disc_b's soft disc fills only about the middle 55% of its square (monster_lane, seen in
-- Studio 2026-11-27), a soft ring about 90% of its (Schema.Edge): the square is drawn that much wider. Its `glow` is its
-- LightEmission: 0 to 0.1, or a deep colour on the Heart's pale floor burns to the floor's white and vanishes.
local FILL = { glow_disc_b = 0.55, ring_soft = 0.9 }

local function lying(name, texture, color, radius, over)
	local side = 2 * radius / FILL[texture]
	return with({
		name = name,
		texture = texture,
		colors = color,
		along = 1,
		from = { -side / 2, 0.12, 0 },
		to = { side / 2, 0.12, 0 },
		flat = true,
		width = { side, side },
		segments = 1,
		delay = 0,
		life = 1,
		transparency = { { 0, 1 }, { 0.12, 0.3 }, { 0.6, 0.4 }, { 1, 1 } },
		glow = 0,
		zOffset = if texture == "ring_soft" then 0.5 else 0.4,
	}, over)
end

local variants = {
	-- THE FOUR NEW REGULARS (2026-11-22): the rings are 10 studs across on a 5-stud box, the game scales them to the studs
	-- the special reaches (Config.Dungeon.Fx `reach`)
	-- bristle_divide: Bristlegoop pops into its two copies: an olive sap splat, sap globs thrown out to both sides, thorns
	-- flying, a brown ring
	bristle_divide = {
		pieces = {
			pop("sap", "splat_white_flip", { { 150, 170, 45 }, { 90, 120, 32 } }, 9, {
				flipbook = FOUR,
				life = { 0.4, 0.4 },
			}),
			fling("globs", "dot_round", { { 165, 185, 45 }, { 110, 140, 35 } }, 10, { 6, 11 }, {
				spread = { 80, 80 },
				size = { { 0, 1 }, { 1, 0.4 } },
			}),
			fling("thorns", "shard_flat", { { 110, 70, 40 }, { 60, 38, 25 } }, 8, { 8, 14 }, {
				accel = { 0, -18, 0 },
				size = { { 0, 1.2 }, { 1, 0.4 } },
			}),
			wave("ring", "ring_rough", { 125, 90, 45 }, 10),
		},
	},
	-- spore_burst_rush: Sporepop bursts: a violet splat, a cloud of teal spore smoke, glossy bubbles and the owner's spores
	-- thrown, a lime bubble ring racing out to the edge of the circle
	spore_burst_rush = {
		pieces = {
			pop("splat", "impact_splat", { 190, 100, 240 }, 8, { life = { 0.35, 0.35 } }),
			fling("cloud", "smoke_blobs_flip", { { 120, 225, 200 }, { 90, 190, 180 } }, 5, { 2, 6 }, {
				at = "ground",
				life = { 0.7, 1 },
				size = { { 0, 3 }, { 1, 7 } },
				transparency = { { 0, 0.3 }, { 0.2, 0.15 }, { 1, 1 } },
				accel = { 0, 0, 0 },
				flipbook = FOUR,
				lightEmission = 0.2,
			}),
			fling("bubbles", "bubble_gloss", { 90, 225, 205 }, 10, { 3, 8 }, {
				accel = { 0, 3, 0 },
				life = { 0.5, 0.9 },
				size = { { 0, 0.2 }, { 0.5, 1 }, { 0.85, 1.2 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				lightEmission = 0.3,
			}),
			fling("spores", "spore", nil, 10, { 4, 9 }, {
				role = "keep",
				spread = { 180, 180 },
				accel = { 0, -3, 0 },
				size = { { 0, 0.8 }, { 1, 0.3 } },
			}),
			wave("ring", "ring_bubble", { 140, 240, 110 }, 10, { lightEmission = 0.3 }),
		},
	},
	-- cinder_rush: Cindergob bursts: a fire pop, embers thrown up, black ash, a ring of fire to the edge of the circle, a
	-- scorched crack web left a moment on the ground
	cinder_rush = {
		pieces = {
			pop(
				"blast",
				"hit_pop_b_flip",
				{ 255, 190, 80 },
				8,
				{ flipbook = FOUR, life = { 0.35, 0.35 }, lightEmission = 0.5 }
			),
			fling("embers", "embers_fly", { { 255, 215, 100 }, { 255, 110, 30 } }, 14, { 8, 15 }, {
				spread = { 180, 180 },
				accel = { 0, -6, 0 },
				size = { { 0, 0.7 }, { 1, 0 } },
				lightEmission = 1,
				brightness = 3,
			}),
			fling("ash", "ash_cloud", { 70, 62, 66 }, 3, { 2, 5 }, {
				at = "ground",
				accel = { 0, 1.5, 0 },
				life = { 0.7, 1 },
				size = { { 0, 2 }, { 1, 5 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.2 }, { 1, 1 } },
			}),
			wave("ring", "ring_burst_b_flip", { 255, 120, 40 }, 10, { flipbook = FOUR, lightEmission = 0.6 }),
			wave("scorch", "crack_web", { 255, 160, 40 }, 8, {
				life = { 0.9, 0.9 },
				size = { { 0, 3 }, { 0.2, 8 }, { 1, 8.5 } },
				transparency = { { 0, 0.05 }, { 0.5, 0.3 }, { 1, 1 } },
				lightEmission = 0.4,
			}),
		},
	},
	-- ice_slick: Sleetgrip's sleet pools under its target and stays as long as the slow does (Config.Dungeon.Binder.seconds):
	-- a deep blue cracked slick across the circle, a faint rim, frost lifting off it all along; shards splash up as it lands
	ice_slick = {
		duration = 3.2,
		pieces = {
			wave("slick", "ring_cracked", { 50, 120, 235 }, 10, {
				life = { 3, 3 },
				size = { { 0, 2 }, { 0.06, 9 }, { 1, 9.4 } },
				transparency = { { 0, 0.3 }, { 0.08, 0.1 }, { 0.85, 0.25 }, { 1, 1 } },
				lightEmission = 0,
			}),
			wave("rim", "ring_wave", { 90, 160, 250 }, 10, {
				life = { 3, 3 },
				size = { { 0, 4 }, { 0.06, 10 }, { 1, 10 } },
				transparency = { { 0, 0.4 }, { 0.1, 0.5 }, { 0.85, 0.6 }, { 1, 1 } },
				delay = 0.1,
			}),
			fling("flakes", "snow_crystals_flip", { 100, 170, 255 }, 0, { 0.5, 1.5 }, {
				at = "ground",
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 3.6,
				count = false,
				spread = { 20, 20 },
				accel = { 0, 0.8, 0 },
				drag = 0.6,
				life = { 0.9, 1.3 },
				flipbook = FLAKES,
				size = { { 0, 0.3 }, { 0.3, 0.9 }, { 1, 0.4 } },
				stream = { from = 0.2, to = 2.9, rate = { 5, 5 } },
				lightEmission = 0.1,
			}),
			fling("shards", "shard_crystal", { { 100, 175, 255 }, { 55, 125, 235 } }, 8, { 6, 11 }, {
				size = { { 0, 1.2 }, { 1, 0.4 } },
				accel = { 0, -14, 0 },
				lightEmission = 0.1,
			}),
		},
	},
	-- ROTBLOOM (meadow mini-boss)
	-- root_snare: roots and vines bursting up under the target and wrapping, clods and leaves thrown, a brown-green ring
	root_snare = {
		pieces = {
			rise("roots", "spikes_up", { { 145, 105, 60 }, { 105, 78, 45 } }, 7, 3.4, 1.8),
			rise("wrap", "spikes_cluster", { 85, 140, 55 }, 4, 3, 1.2, { delay = 0.08, rotation = { -20, 20 } }),
			fling(
				"leaves",
				"leaves_solid",
				GREENS,
				10,
				{ 6, 12 },
				{ flipbook = LEAVES, size = { { 0, 1 }, { 1, 0.4 } } }
			),
			fling(
				"clods",
				"blots_flip",
				{ 95, 70, 45 },
				8,
				{ 5, 10 },
				{ flipbook = FOUR, size = { { 0, 0.9 }, { 1, 0.3 } } }
			),
			wave("ring", "ring_rough", { 125, 88, 45 }, 13),
		},
	},
	-- BRAMBLEHORN (meadow boss)
	-- bramble_burst: a ring of thorns erupting outward along the ground, red berries and leaves flying, dust
	bramble_burst = {
		pieces = {
			rise("thorns", "spikes_up", { { 125, 150, 55 }, { 150, 110, 55 } }, 12, 3, 4),
			wave("ring", "ring_spiky", { 175, 130, 55 }, 18),
			fling(
				"leaves",
				"leaves_solid",
				{ { 120, 190, 60 }, { 210, 90, 50 } },
				10,
				{ 7, 13 },
				{ flipbook = LEAVES }
			),
			fling(
				"berries",
				"dot_solid",
				{ 205, 40, 45 },
				8,
				{ 7, 13 },
				{ size = { { 0, 0.5 }, { 1, 0.4 } }, accel = { 0, -18, 0 } }
			),
			fling("dust", "dust_kick_flip", { 200, 175, 135 }, 4, { 5, 9 }, {
				spread = { 180, 25 },
				accel = { 0, 0, 0 },
				drag = 2,
				size = { { 0, 1.6 }, { 1, 4.2 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.15 }, { 1, 1 } },
				flipbook = FOUR,
			}),
		},
	},
	-- horn_toss: an upward toss: dust and wood chips rising, a slam star at the target, leaves spinning up, a dust ring
	horn_toss = {
		pieces = {
			fling("dust", "dust_kick_flip", { 200, 175, 135 }, 5, { 10, 16 }, {
				spread = { 25, 25 },
				accel = { 0, -6, 0 },
				size = { { 0, 1.2 }, { 1, 3 } },
				transparency = { { 0, 0.45 }, { 0.2, 0.3 }, { 1, 1 } },
				flipbook = FOUR,
			}),
			fling(
				"chips",
				"shard_flat",
				{ 165, 120, 70 },
				10,
				{ 14, 22 },
				{ spread = { 22, 22 }, size = { { 0, 0.7 }, { 1, 0.25 } } }
			),
			pop("star", "burst_comic", { 255, 230, 160 }, 6, { life = { 0.25, 0.25 } }),
			fling("leaves", "leaves_solid", { { 120, 190, 60 }, { 200, 170, 60 } }, 8, { 12, 18 }, {
				spread = { 20, 20 },
				accel = { 0, -8, 0 },
				rotSpeed = { -400, 400 },
				flipbook = LEAVES,
			}),
			wave("ring", "ring_wave", { 200, 170, 120 }, 11),
		},
	},
	-- SPOREGORGE (mushroom mini-boss)
	-- gorge_bite: a giant bite: the owner's acid splat on the ground, acid drops and purple spores spraying, a lime ring
	gorge_bite = {
		pieces = {
			wave("splat", "acidSplat", nil, 7, {
				role = "keep",
				life = { 0.9, 0.9 },
				size = { { 0, 3 }, { 0.15, 7 }, { 1, 7.5 } },
				transparency = { { 0, 0.05 }, { 0.6, 0.1 }, { 1, 1 } },
			}),
			fling("drops", "acidDrop", nil, 12, { 9, 16 }, {
				role = "keep",
				orientation = "FacingCameraWorldUp",
				rotation = { 0, 0 },
				rotSpeed = { 0, 0 },
				size = { { 0, 0.8 }, { 1, 0.5 } },
				accel = { 0, -16, 0 },
			}),
			fling("spores", "spore", nil, 8, { 6, 12 }, { role = "keep", size = { { 0, 1 }, { 1, 0.3 } } }),
			wave("ring", "ringAcid", nil, 12, { role = "keep", delay = 0.05 }),
			pop("flash", "burstAcid", nil, 6, { role = "keep", life = { 0.3, 0.3 } }),
		},
	},
	-- HOLLOWHEART (mushroom boss)
	-- root_grasp: a wave of dark roots rippling outward over the ground, teal glints, purple dust
	root_grasp = {
		pieces = {
			wave("roots", "crack_ground", { 60, 35, 80 }, 12, { life = { 0.9, 0.9 } }),
			wave("ring", "ring_torn", { 80, 40, 120 }, 16, { delay = 0.05 }),
			wave("rip", "ring_shreds", { 40, 200, 180 }, 20, { delay = 0.12, lightEmission = 0.3 }),
			fling("glints", "star_glint_small", { 150, 255, 235 }, 10, { 3, 8 }, {
				spread = { 90, 90 },
				accel = { 0, 2, 0 },
				size = { { 0, 0 }, { 0.3, 0.7 }, { 1, 0 } },
				lightEmission = 0.6,
			}),
			fling("dust", "dust_kick_flip", { 110, 70, 150 }, 6, { 4, 8 }, {
				spread = { 180, 20 },
				accel = { 0, 0, 0 },
				drag = 2,
				size = { { 0, 1.6 }, { 1, 4.4 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.15 }, { 1, 1 } },
				flipbook = FOUR,
			}),
		},
	},
	-- heart_pulse: three teal shockwave rings racing out, a spiral rune flash at the centre, spores flung out
	heart_pulse = {
		pieces = {
			wave("rings", "ring_wave", { 70, 235, 210 }, 18, {
				count = false,
				bursts = { { 0, 1 }, { 0.14, 1 }, { 0.28, 1 } },
				lightEmission = 0.3,
			}),
			wave("rune", "rune_circle", { 110, 245, 225 }, 9, {
				life = { 0.5, 0.5 },
				size = { { 0, 3 }, { 0.3, 8 }, { 1, 9 } },
				rotSpeed = { 150, 150 },
				lightEmission = 0.4,
			}),
			pop(
				"flash",
				"halo_swirl",
				{ 110, 245, 225 },
				5,
				{ life = { 0.4, 0.4 }, rotSpeed = { 120, 120 }, lightEmission = 0.6 }
			),
			fling(
				"spores",
				"spore",
				nil,
				10,
				{ 8, 14 },
				{ role = "keep", spread = { 180, 180 }, size = { { 0, 1 }, { 1, 0.3 } } }
			),
		},
	},
	-- MAGMAW (lava mini-boss)
	-- molten_chomp: two bites of lava: splash chunks and molten droplets spraying round the target, embers, a scorch ring
	molten_chomp = {
		pieces = {
			fling("chunks", "splat_burst_flip", { 255, 165, 50 }, 0, { 9, 15 }, {
				count = false,
				bursts = { { 0, 8 }, { 0.25, 8 } },
				size = { { 0, 1.3 }, { 1, 0.5 } },
				accel = { 0, -16, 0 },
				flipbook = FOUR,
				-- (a little light: tinted orange, its grey shading read as brown mud)
				lightEmission = 0.35,
			}),
			fling("drops", "droplet_gloss", ORANGE, 12, { 8, 15 }, {
				orientation = "FacingCameraWorldUp",
				rotation = { 0, 0 },
				rotSpeed = { 0, 0 },
				size = { { 0, 0.6 }, { 1, 0.3 } },
				accel = { 0, -22, 0 },
				lightEmission = 0.4,
			}),
			fling("embers", "embers_fly", { { 255, 200, 90 }, { 255, 100, 25 } }, 10, { 5, 11 }, {
				size = { { 0, 0.5 }, { 1, 0 } },
				accel = { 0, 3, 0 },
				lightEmission = 1,
				brightness = 3,
			}),
			wave(
				"scorch",
				"ring_smoky",
				{ 70, 35, 25 },
				11,
				{ transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } } }
			),
			wave("glow", "ring_crisp", { 255, 150, 50 }, 8, { life = { 0.45, 0.45 }, lightEmission = 0.4 }),
		},
	},
	-- CALDEROS (lava boss)
	-- mane_lash: a sweeping crescent of flame at the target, a fire burst, flames licking up, embers, a scorched ring
	mane_lash = {
		pieces = {
			-- (raised and kept small: the pack's slash is soft at size, and the floor cut a big one in half)
			pop("slash", "fire_slash_flip", nil, 6, {
				role = "keep",
				offset = { 0, 2.5, 0 },
				life = { 0.5, 0.5 },
				rotation = { -25, 25 },
				flipbook = FOUR,
				zOffset = 3,
			}),
			pop("burst", "fire_burst_flip", nil, 4.5, {
				role = "keep",
				offset = { 0, 2, 0 },
				delay = 0.05,
				flipbook = FOUR,
			}),
			rise(
				"flames",
				"fire_curl_d_flip",
				nil,
				4,
				4.5,
				2.2,
				{ role = "keep", flipbook = FOUR, rotation = { -8, 8 } }
			),
			fling("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, 12, { 6, 13 }, {
				size = { { 0, 0.5 }, { 1, 0 } },
				accel = { 0, 3, 0 },
				lightEmission = 1,
				brightness = 3,
			}),
			wave(
				"scorch",
				"ring_smoky",
				{ 60, 35, 25 },
				13,
				{ transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } } }
			),
		},
	},
	-- meteor_rain: three fireballs falling from above onto the target, one after the other, each with an explosion,
	-- rock bits and a fire ring
	meteor_rain = {
		pieces = {
			{
				-- (born 16 studs up, stretched along their fall; gone as they reach the ground)
				name = "fireballs",
				texture = "fireball",
				role = "keep",
				at = "ground",
				offset = { 0, 16, 0 },
				shape = "Box",
				box = { 0.5, 0, 0.5 },
				orientation = "VelocityParallel",
				direction = "Bottom",
				bursts = { { 0, 1 }, { 0.25, 1 }, { 0.5, 1 } },
				life = { 0.34, 0.34 },
				size = { { 0, 2.6 }, { 1, 2.2 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				speed = { 26, 30 },
				spread = { 3, 3 },
				accel = { 0, -80, 0 },
				squash = { { 0, -0.5 }, { 1, -0.5 } },
				lightEmission = 0.3,
				zOffset = 2,
			},
			-- (each blast is two sheets of the sharp explosion, one after the other, high enough that the floor does not cut
			-- it)
			{
				name = "blasts",
				texture = "explosion_sharp_1",
				role = "keep",
				at = "ground",
				offset = { 0, 3, 0 },
				orientation = "FacingCameraWorldUp",
				bursts = { { 0.34, 1 }, { 0.59, 1 }, { 0.84, 1 } },
				life = { 0.16, 0.16 },
				size = { { 0, 1.5 }, { 1, 5 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				flipbook = SHARP,
				zOffset = 2,
			},
			{
				name = "blasts2",
				texture = "explosion_sharp_2",
				role = "keep",
				at = "ground",
				offset = { 0, 3, 0 },
				orientation = "FacingCameraWorldUp",
				bursts = { { 0.5, 1 }, { 0.75, 1 }, { 1, 1 } },
				life = { 0.22, 0.22 },
				size = { { 0, 5 }, { 1, 6 } },
				transparency = { { 0, 0 }, { 0.6, 0.1 }, { 1, 1 } },
				flipbook = SHARP,
				zOffset = 2,
			},
			fling("rocks", "rocks", nil, 0, { 9, 16 }, {
				role = "keep",
				at = "ground",
				count = false,
				bursts = { { 0.34, 4 }, { 0.59, 4 }, { 0.84, 4 } },
				spread = { 60, 60 },
				life = { 0.4, 0.7 },
				size = { { 0, 0.9 }, { 1, 0.27 } },
				accel = { 0, -30, 0 },
				flipbook = ROCKS,
			}),
			wave("ring", "ring_wave", { 255, 140, 50 }, 9, {
				count = false,
				bursts = { { 0.34, 1 }, { 0.59, 1 }, { 0.84, 1 } },
				life = { 0.4, 0.4 },
				size = { { 0, 2 }, { 1, 9 } },
				lightEmission = 0.3,
			}),
		},
	},
	-- RIMETUSK (ice mini-boss)
	-- frost_breath: a cloud of frost breath bursting over the target, ice crystals spraying, glitter, a frost ring
	frost_breath = {
		pieces = {
			-- (a solid puff tinted ice blue: the pack's frost cloud read as grey dust on a bright floor)
			fling("breath", "smoke_puff_solid_flip", FROST_CLOUD, 5, { 3, 7 }, {
				accel = { 0, 0, 0 },
				drag = 2,
				life = { 0.8, 1.1 },
				size = { { 0, 2 }, { 1, 6.5 } },
				transparency = { { 0, 0.4 }, { 0.15, 0.1 }, { 0.6, 0.4 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
			fling("crystals", "ice_shards_flip", ICE, 12, { 9, 16 }, {
				accel = { 0, -10, 0 },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
			fling("glitter", "snow_crystals_flip", SNOW, 8, { 3, 8 }, {
				accel = { 0, -3, 0 },
				flipbook = FLAKES,
				size = { { 0, 0.6 }, { 1, 0.3 } },
				lightEmission = 0.15,
			}),
			wave("ring", "ring_wave", FROST, 12),
		},
	},
	-- FROSTMAW (ice boss)
	-- glacier_gore: ice spikes erupting out of the ground under the target, crystal shards shattering, a snow burst
	glacier_gore = {
		pieces = {
			-- (ground spikes tinted ice: the pack's long pale shard, this tall, read as flat paper blades)
			rise(
				"spikes",
				"spikes_up",
				{ { 120, 195, 255 }, { 60, 135, 235 } },
				8,
				4.5,
				1.6,
				{ rotation = { -8, 8 }, lightEmission = 0.1 }
			),
			fling("shatter", "ice_shards_flip", ICE, 14, { 10, 18 }, {
				delay = 0.12,
				flipbook = FOUR,
				accel = { 0, -16, 0 },
				lightEmission = 0.1,
			}),
			fling("snow", "snow_crystals_flip", SNOW, 8, { 5, 10 }, {
				delay = 0.12,
				flipbook = FLAKES,
				accel = { 0, -4, 0 },
				lightEmission = 0.15,
			}),
			fling("puff", "smoke_puff_solid_flip", FROST_CLOUD, 3, { 2, 5 }, {
				delay = 0.1,
				accel = { 0, 0, 0 },
				size = { { 0, 2 }, { 1, 5.5 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.15 }, { 1, 1 } },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
			wave("ring", "ring_cracked", FROST, 14),
		},
	},
	-- frost_gale: a gale: snow streaks sweeping sideways over the target area, flakes flying, curls of wind, a wide
	-- white swirl ring
	frost_gale = {
		pieces = {
			fling("streaks", "streak_horizontal", { 140, 200, 255 }, 14, { 26, 36 }, {
				at = "body",
				shape = "Box",
				box = { 1.5, 0.8, 0.5 },
				direction = "Front",
				orientation = "VelocityParallel",
				spread = { 5, 5 },
				accel = { 0, 0, 0 },
				drag = 0.5,
				life = { 0.3, 0.5 },
				size = { { 0, 1.4 }, { 1, 0.6 } },
				lightEmission = 0.15,
			}),
			fling("flakes", "snow_crystals_flip", SNOW, 12, { 14, 24 }, {
				direction = "Front",
				spread = { 25, 25 },
				accel = { 0, -2, 0 },
				flipbook = FLAKES,
				size = { { 0, 0.7 }, { 1, 0.4 } },
				lightEmission = 0.15,
			}),
			wave("swirl", "swirl_wind_ring", { 100, 170, 250 }, 15, { rotSpeed = { 150, 200 } }),
			fling("gust", "gust_curl", SNOW, 4, { 12, 18 }, {
				direction = "Front",
				spread = { 15, 15 },
				accel = { 0, 0, 0 },
				life = { 0.4, 0.6 },
				size = { { 0, 2 }, { 1, 5 } },
				transparency = { { 0, 0.5 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { 60, 120 },
			}),
		},
	},

	-- MOSSGORGE (meadow mini-boss, V2 step 4). Its specials and Thornmaw's are played on each ground part the game draws
	-- (a spot of a cone, a lobbed spot, a ring), at the game's scale of the part: here a spot about 5 studs across.
	-- root_lash: a root whip sweeping the ground (up to 4 spots along a cone): one root lying on the floor lashing a third
	-- of a turn, a dark moss swoosh with it, a scuff of torn earth left behind, moss clumps and leaves flung, dust
	root_lash = {
		pieces = {
			wave("whip", "goo_snare_vine_strip", { { 125, 92, 52 }, { 100, 125, 52 } }, 6.5, {
				offset = { 0, 0.25, 0 },
				life = { 0.4, 0.4 },
				size = { { 0, 5.5 }, { 1, 6.5 } },
				transparency = { { 0, 0 }, { 0.6, 0.05 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { 330, 380 },
				zOffset = 1,
			}),
			wave("swipe", "crescent_swoosh", { 70, 110, 40 }, 7, {
				offset = { 0, 0.2, 0 },
				life = { 0.3, 0.3 },
				size = { { 0, 4.5 }, { 1, 7 } },
				transparency = { { 0, 0.1 }, { 0.5, 0.3 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { 300, 300 },
			}),
			wave("scuff", "crack_slit", { 85, 58, 32 }, 5, {
				offset = { 0, 0.06, 0 },
				life = { 1.4, 1.4 },
				size = { { 0, 2 }, { 0.1, 5 }, { 1, 5 } },
				transparency = { { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } },
				rotation = { 0, 359 },
				zOffset = 0.3,
			}),
			fling("moss", "smoke_tufts_flip", MOSS, 6, { 6, 11 }, {
				at = "ground",
				offset = { 0, 0.5, 0 },
				spread = { 60, 60 },
				accel = { 0, -16, 0 },
				size = { { 0, 1.2 }, { 1, 0.6 } },
				flipbook = FOUR,
			}),
			fling(
				"leaves",
				"leaves_solid",
				{ { 95, 160, 50 }, { 145, 190, 60 } },
				7,
				{ 7, 12 },
				{ at = "ground", offset = { 0, 0.5, 0 }, flipbook = LEAVES, size = { { 0, 0.9 }, { 1, 0.4 } } }
			),
			fling("dust", "dust_kick_flip", EARTH, 3, { 3, 6 }, {
				at = "ground",
				offset = { 0, 0.4, 0 },
				spread = { 180, 20 },
				accel = { 0, 0, 0 },
				drag = 2,
				size = { { 0, 1.2 }, { 1, 3 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.2 }, { 1, 1 } },
				flipbook = FOUR,
			}),
		},
	},
	-- pollen_volley: a lobbed pod lands (skill.monster_lob flies it): the glossy green pod swells and bursts, husk flakes
	-- flung, a yellow-green pollen cloud billowing up and hanging on a spot about 4 studs wide, pollen specks and motes,
	-- a pale haze settling on the ground
	pollen_volley = {
		pieces = {
			pop("pod", "bubble_gloss", { 140, 195, 60 }, 2.2, {
				at = "ground",
				offset = { 0, 0.9, 0 },
				life = { 0.14, 0.14 },
				size = { { 0, 1.5 }, { 1, 2.4 } },
				transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
				lightEmission = 0.1,
			}),
			fling("husk", "shard_flat", { { 120, 170, 55 }, { 95, 140, 45 } }, 6, { 6, 10 }, {
				at = "ground",
				offset = { 0, 0.9, 0 },
				spread = { 75, 75 },
				accel = { 0, -18, 0 },
				size = { { 0, 0.9 }, { 1, 0.4 } },
			}),
			{
				name = "cloud",
				texture = "smoke_puff_solid_flip",
				color = POLLEN,
				at = "ground",
				offset = { 0, 1, 0 },
				shape = "Disc",
				radius = 1.2,
				height = 0.05,
				count = 6,
				delay = 0.04,
				life = { 1.2, 1.6 },
				size = { { 0, 2 }, { 0.35, 4.6 }, { 1, 5.4 } },
				transparency = { { 0, 0.3 }, { 0.15, 0.1 }, { 0.6, 0.35 }, { 1, 1 } },
				speed = { 1, 2.5 },
				spread = { 70, 70 },
				direction = "Top",
				drag = 1.5,
				rotation = { 0, 359 },
				rotSpeed = { -25, 25 },
				flipbook = FOUR,
				lightEmission = 0.15,
				zOffset = 1,
			},
			fling("specks", "specks_rise_flip", { 230, 245, 120 }, 8, { 2, 5 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				spread = { 180, 180 },
				accel = { 0, 2, 0 },
				drag = 1.5,
				life = { 0.7, 1.1 },
				size = { { 0, 1.4 }, { 1, 0.6 } },
				rotSpeed = { -60, 60 },
				flipbook = { layout = "Grid8x8", mode = "OneShot" },
				lightEmission = 0.3,
				zOffset = 2,
			}),
			fling("motes", "dot_round", { 235, 250, 140 }, 10, { 2, 6 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				spread = { 180, 180 },
				accel = { 0, 1.5, 0 },
				drag = 1.5,
				life = { 0.8, 1.3 },
				size = { { 0, 0.45 }, { 1, 0.15 } },
				lightEmission = 0.3,
			}),
			wave("haze", "ring_haze", { 200, 225, 90 }, 6, {
				delay = 0.05,
				life = { 1.1, 1.1 },
				size = { { 0, 2 }, { 0.3, 5.2 }, { 1, 6 } },
				transparency = { { 0, 0.2 }, { 0.6, 0.4 }, { 1, 1 } },
			}),
		},
	},
	-- THORNMAW (meadow region boss, V2 step 4)
	-- briar_arc: a wide arc of thorns slashing (played at spots along a wide cone): a poison-green slash standing over the
	-- spot, thorns flung through it, poison-green scratch marks left on the ground, bark splinters, poison drops
	briar_arc = {
		pieces = {
			-- (a yellower lime than the poison green: on the Meadow's green floor the green slash was faint)
			pop("slash", "crescent_slash_flip", { { 205, 250, 80 }, { 170, 235, 55 } }, 5.5, {
				at = "ground",
				offset = { 0, 1.4, 0 },
				life = { 0.28, 0.28 },
				size = { { 0, 4 }, { 0.3, 5.5 }, { 1, 6 } },
				transparency = { { 0, 0 }, { 0.5, 0.1 }, { 1, 1 } },
				rotation = { -30, 30 },
				flipbook = FOUR,
				lightEmission = 0.3,
				zOffset = 3,
			}),
			fling("thorns", "goo_guard_thorn", { { 175, 210, 75 }, { 140, 105, 58 } }, 8, { 9, 15 }, {
				at = "ground",
				offset = { 0, 1.2, 0 },
				spread = { 70, 40 },
				accel = { 0, -18, 0 },
				size = { { 0, 1.3 }, { 1, 0.7 } },
				rotSpeed = { -300, 300 },
			}),
			{
				name = "scratches",
				texture = "slash_zigzag",
				color = { { 120, 215, 40 }, { 95, 180, 35 } },
				at = "ground",
				offset = { 0, 0.08, 0 },
				flat = true,
				shape = "Disc",
				radius = 0.8,
				height = 0.05,
				count = 3,
				delay = 0.05,
				life = { 1.3, 1.5 },
				size = { { 0, 1.5 }, { 0.08, 3.4 }, { 1, 3.4 } },
				transparency = { { 0, 0.1 }, { 0.7, 0.25 }, { 1, 1 } },
				speed = { 0, 0 },
				rotation = { 0, 359 },
				flipbook = { layout = "Grid2x2", mode = "Random" },
				lightEmission = 0.25,
				zOffset = 0.4,
			},
			fling("splinters", "goo_wood_splinters", BARK, 8, { 8, 13 }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				spread = { 70, 70 },
				accel = { 0, -20, 0 },
				size = { { 0, 1 }, { 1, 0.5 } },
				flipbook = STILL,
			}),
			fling("drops", "droplet_gloss", POISON, 5, { 6, 10 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				orientation = "FacingCameraWorldUp",
				rotation = { 0, 0 },
				rotSpeed = { 0, 0 },
				accel = { 0, -20, 0 },
				size = { { 0, 0.55 }, { 1, 0.35 } },
				lightEmission = 0.3,
			}),
		},
	},
	-- buried_seed: a buried seed bursting up (two delayed spots about 4 studs wide): earth clods thrown, roots breaking out
	-- and coiling, pale vines sprouting round them, a bramble thicket shooting up in the middle, a puff of dirt
	buried_seed = {
		pieces = {
			{
				name = "sprouts",
				texture = "roots_flip",
				role = "keep",
				at = "ground",
				offset = { 0, 1.2, 0 },
				shape = "Disc",
				radius = 1.1,
				height = 0.05,
				orientation = "FacingCameraWorldUp",
				count = 3,
				life = { 1.1, 1.3 },
				size = { { 0, 3.2 }, { 1, 3.6 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				speed = { 0, 0 },
				flipbook = FOUR,
				-- (in front of the thicket: behind it, the roots breaking out were hidden by the woven brambles)
				zOffset = 2,
			},
			{
				-- (behind the roots, a beat after them and smaller: the woven panel in front and at full size read as a
				-- wreath, not a thicket)
				name = "thicket",
				texture = "goo_bramble_panel",
				role = "keep",
				at = "ground",
				offset = { 0, 1.3, 0 },
				orientation = "FacingCameraWorldUp",
				count = 2,
				delay = 0.2,
				life = { 0.9, 1 },
				size = { { 0, 0.4 }, { 0.2, 2.6 }, { 0.8, 2.8 }, { 1, 2 } },
				transparency = { { 0, 0 }, { 0.7, 0.05 }, { 1, 1 } },
				speed = { 0, 0 },
				rotation = { -18, 18 },
				zOffset = 0.5,
			},
			rise(
				"vines",
				"goo_snare_growth_flip",
				{ { 105, 175, 55 }, { 140, 195, 70 } },
				4,
				2.6,
				1.8,
				{ delay = 0.05, height = 0.05, flipbook = FOUR, rotation = { -12, 12 }, speed = { 0, 0 } }
			),
			fling("clods", "cg_grit_chunks", { 125, 92, 60 }, 7, { 8, 13 }, {
				at = "ground",
				offset = { 0, 0.5, 0 },
				spread = { 55, 55 },
				accel = { 0, -24, 0 },
				size = { { 0, 0.8 }, { 1, 0.4 } },
				flipbook = STILL,
			}),
			fling("dirt", "dust_kick_flip", EARTH, 3, { 3, 6 }, {
				at = "ground",
				offset = { 0, 0.5, 0 },
				spread = { 180, 30 },
				accel = { 0, 0, 0 },
				drag = 2,
				size = { { 0, 1.3 }, { 1, 3.2 } },
				transparency = { { 0, 0.35 }, { 0.2, 0.2 }, { 1, 1 } },
				flipbook = FOUR,
			}),
		},
	},
	-- spine_ring: spines erupting all round a ring (played at the ring's centre, scaled to its outer radius: at scale 1
	-- the ring runs from about 2.5 to 5 studs out and the middle is left empty, safe): bone thorns and ground spikes
	-- shooting up round it, dirt and bark splinters tossed up off it, a poison-green spiked rim on the ground
	spine_ring = {
		pieces = {
			rise("spines", "goo_guard_thorn", { { 175, 210, 80 }, { 145, 108, 60 } }, 16, 1.9, 4, {
				-- (a flattened Sphere's surface is the ring itself, most of it at the rim; a flat Cylinder put them in two
				-- lines, front and back, seen from above)
				shape = "Sphere",
				height = 0.2,
				speed = { 0.5, 1.5 },
				life = { 0.7, 0.9 },
				size = { { 0, 0 }, { 0.15, 1.9 }, { 0.8, 1.75 }, { 1, 0 } },
				rotation = { -12, 12 },
			}),
			rise(
				"spikes",
				"spikes_row",
				BARK,
				7,
				1.8,
				4.3,
				{ shape = "Sphere", height = 0.2, speed = { 0.3, 0.8 }, delay = 0.04, rotation = { -6, 6 } }
			),
			-- (on the same flat ring a Sphere flies out level from its centre: lifted by `accel`, the dirt and splinters
			-- kick out and up off the ring)
			fling("toss", "dust_kick_flip", EARTH, 8, { 3, 5 }, {
				at = "ground",
				offset = { 0, 0.4, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3.8,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 6, 0 },
				drag = 2,
				size = { { 0, 1.2 }, { 1, 2.6 } },
				transparency = { { 0, 0.35 }, { 0.2, 0.2 }, { 1, 1 } },
				flipbook = FOUR,
			}),
			fling("splinters", "goo_wood_splinters", BARK, 10, { 4, 7 }, {
				at = "ground",
				offset = { 0, 0.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3.8,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 12, 0 },
				drag = 2.5,
				size = { { 0, 0.9 }, { 1, 0.45 } },
				flipbook = STILL,
			}),
			-- (a deep poison green: a light green rim was lost on the Meadow's green floor)
			-- (ring_spiky's dark band reaches out to about 0.8 of its size: at 7 it lies under the spines, 4 to 5.5
			-- studs out; at 10 it spread past them and the spines read as a heap in its middle)
			wave("rim", "ring_spiky", { 70, 135, 25 }, 7, {
				life = { 0.9, 0.9 },
				size = { { 0, 5.6 }, { 0.2, 6.7 }, { 1, 7 } },
				transparency = { { 0, 0 }, { 0.6, 0.15 }, { 1, 1 } },
			}),
		},
	},
	-- MUSHROOM GROVE BOSSES (V2 step 4): the Duskglob (shadow, violet fire, a spore lamp) and the Veilgullet (a dripping
	-- fungal veil, a big mouth; toxic green, mould threads). Played like the Meadow bosses' on each part the game draws.
	-- murk_ring: the shadow ring bursting into violet fire (played at the ring's centre, scaled to its outer radius: at
	-- scale 1 the ring runs from about 1.4 to 5 studs out, the middle left empty, safe): violet flames standing all
	-- round it, the owner's violet fire flaring among them, black shadow clinging low over it, violet motes lifting,
	-- the owner's violet ring at the rim and a burnt torn band left on the ground
	murk_ring = {
		pieces = {
			rise("fire", "fire_black_flip", VIOLET_FIRE, 14, 2.2, 3.3, {
				role = "keep",
				shape = "Sphere",
				height = 0.2,
				speed = { 0.5, 1.2 },
				life = { 0.7, 0.9 },
				size = { { 0, 0.4 }, { 0.2, 2.2 }, { 0.7, 2 }, { 1, 0.8 } },
				transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
				rotation = { -10, 10 },
				flipbook = FOUR,
				lightEmission = 0.6,
			}),
			rise("flare", "flame_violet_flip", nil, 6, 2.8, 3.6, {
				role = "keep",
				shape = "Sphere",
				height = 0.2,
				delay = 0.06,
				speed = { 0.3, 0.8 },
				life = { 0.6, 0.7 },
				transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
				rotation = { -8, 8 },
				flipbook = EIGHT,
				lightEmission = 1,
			}),
			-- (the shadow as a dark smoky band lying on the ring: shadow puffs born on the flat Sphere gathered in two
			-- clumps inside it, seen from above)
			wave("murk", "ring_smoky", { 45, 22, 70 }, 4.6, {
				life = { 1.2, 1.2 },
				size = { { 0, 3 }, { 0.15, 4.4 }, { 1, 4.6 } },
				transparency = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
				rotSpeed = { 30, 30 },
				zOffset = 0.4,
			}),
			fling("motes", "moteArcane", nil, 12, { 2, 4 }, {
				role = "keep",
				at = "ground",
				offset = { 0, 0.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3.4,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 6, 0 },
				drag = 1.5,
				size = { { 0, 0.6 }, { 1, 0.1 } },
				lightEmission = 1,
			}),
			wave("rim", "ringArcane", nil, 5.4, {
				role = "keep",
				life = { 0.9, 0.9 },
				size = { { 0, 3.5 }, { 0.2, 5.2 }, { 1, 5.4 } },
				lightEmission = 1,
			}),
			wave("scorch", "ring_torn", { 60, 28, 90 }, 5, {
				life = { 1.2, 1.2 },
				size = { { 0, 3 }, { 0.2, 4.8 }, { 1, 5 } },
				transparency = { { 0, 0.2 }, { 0.6, 0.35 }, { 1, 1 } },
				zOffset = 0.3,
			}),
		},
	},
	-- gloom_flare: a violet flash-burst at the spot (where skill.monster_bolt lands): the owner's violet star burst, a
	-- hot violet core, violet streaks shot out, violet fire puffing up, spores scattered, a violet ring
	gloom_flare = {
		pieces = {
			pop("flash", "burstArcane", nil, 5, { role = "keep", life = { 0.35, 0.35 }, lightEmission = 1 }),
			pop("core", "glow_soft", { 200, 130, 255 }, 3.5, { life = { 0.25, 0.25 }, lightEmission = 1 }),
			fling("streaks", "needle_glow", { 200, 140, 255 }, 10, { 10, 16 }, {
				spread = { 180, 90 },
				orientation = "VelocityParallel",
				accel = { 0, 0, 0 },
				drag = 3,
				life = { 0.25, 0.4 },
				size = { { 0, 1.2 }, { 1, 0.2 } },
				rotation = false,
				rotSpeed = false,
				lightEmission = 1,
			}),
			fling("fire", "fire_black_flip", VIOLET_FIRE, 4, { 3, 6 }, {
				role = "keep",
				spread = { 180, 40 },
				accel = { 0, 4, 0 },
				drag = 2,
				life = { 0.5, 0.7 },
				size = { { 0, 1.5 }, { 1, 3 } },
				transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
				flipbook = FOUR,
				lightEmission = 0.6,
			}),
			fling("spores", "spore", nil, 8, { 4, 8 }, {
				role = "keep",
				spread = { 180, 180 },
				accel = { 0, -2, 0 },
				drag = 1.5,
				size = { { 0, 0.8 }, { 1, 0.3 } },
			}),
			wave("ring", "ring_wave", { 150, 70, 220 }, 6, { lightEmission = 0.5 }),
		},
	},
	-- veil_spill: a slime splat that stays as a toxic pool for 3 s (the server bites whoever stands in it each second),
	-- then dries away: a heap of toxic sludge heaving and sinking, the toxic puddle left on the ground, foam fizzing and
	-- a toxic fume rising off it all along, the owner's toxic drops splashed up
	veil_spill = {
		duration = 3.3,
		pieces = {
			pop("heap", "sludge_flip", nil, 3.5, {
				role = "keep",
				life = { 0.8, 0.8 },
				rotation = { -15, 15 },
				flipbook = FOUR,
			}),
			wave("pool", "goo_acid_puddle", nil, 4.8, {
				role = "keep",
				offset = { 0, 0.06, 0 },
				life = { 3, 3 },
				size = { { 0, 2 }, { 0.06, 4.6 }, { 1, 4.8 } },
				transparency = { { 0, 0.2 }, { 0.08, 0.05 }, { 0.8, 0.15 }, { 1, 1 } },
				rotation = { 0, 359 },
				zOffset = 0.3,
			}),
			fling("fizz", "acid_fizz_flip", nil, 0, { 0.2, 0.5 }, {
				role = "keep",
				at = "ground",
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 1.8,
				count = false,
				spread = { 10, 10 },
				accel = { 0, 0.5, 0 },
				drag = 1,
				life = { 0.8, 1 },
				size = { { 0, 0.9 }, { 1, 1.2 } },
				rotation = { 0, 0 },
				rotSpeed = { 0, 0 },
				flipbook = FOUR,
				stream = { from = 0.2, to = 2.7, rate = { 4, 4 } },
			}),
			fling("fumes", "smoke_wisp_flip", TOXIC, 0, { 0.5, 1 }, {
				at = "ground",
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 1.6,
				count = false,
				spread = { 10, 10 },
				accel = { 0, 1, 0 },
				drag = 1,
				life = { 1, 1.3 },
				size = { { 0, 1 }, { 1, 2.2 } },
				transparency = { { 0, 0.8 }, { 0.3, 0.4 }, { 1, 1 } },
				rotation = { -10, 10 },
				rotSpeed = { 0, 0 },
				flipbook = FOUR,
				lightEmission = 0.2,
				stream = { from = 0.3, to = 2.6, rate = { 2, 2 } },
			}),
			fling("drops", "acidDrop", nil, 8, { 6, 10 }, {
				role = "keep",
				accel = { 0, -24, 0 },
				spread = { 60, 60 },
				size = { { 0, 0.8 }, { 1, 0.4 } },
			}),
		},
	},
	-- spore_lance: a toxic green lance burst on each spot along the lane: toxic spiked flames shooting up, toxic
	-- needles of light, a toxic shard blast, spores flung, a green-scorched smoky ring left
	spore_lance = {
		pieces = {
			pop("lance", "flame_spikes", { 170, 245, 70 }, 4.5, {
				at = "ground",
				offset = { 0, 1.8, 0 },
				orientation = "FacingCameraWorldUp",
				life = { 0.4, 0.4 },
				rotation = { 0, 0 },
				lightEmission = 0.5,
			}),
			rise("needles", "needle_glow", { 170, 245, 70 }, 5, 3, 1.2, {
				speed = { 2, 4 },
				life = { 0.3, 0.45 },
				lightEmission = 0.8,
			}),
			pop("blast", "impact_shards", { 160, 240, 60 }, 4, { life = { 0.3, 0.3 }, lightEmission = 0.3 }),
			fling("spores", "spore", nil, 6, { 6, 10 }, { role = "keep", size = { { 0, 0.8 }, { 1, 0.3 } } }),
			wave("scorch", "ring_smoky", { 90, 150, 40 }, 5, {
				life = { 1, 1 },
				transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } },
			}),
		},
	},
	-- mold_drain: a single blow on the one in front, played at the target (opts.from = the caster): pale mould threads
	-- wrapping round the target and drawing tight, a mould web on the ground under it, a green glow pulled out of it
	-- and back toward the caster (+z of the play's frame), green wisps with it (the caster heals)
	mold_drain = {
		pieces = {
			{
				name = "wrap",
				texture = "goo_snare_vine_strip",
				color = { { 235, 245, 215 }, { 190, 225, 160 } },
				count = 4,
				life = { 0.8, 0.9 },
				size = { { 0, 5.5 }, { 0.4, 4 }, { 1, 3.4 } },
				transparency = { { 0, 0 }, { 0.7, 0.05 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { -260, 260 },
				lightEmission = 0.25,
				zOffset = 2,
			},
			pop("sap", "glow_soft", { 150, 235, 110 }, 3, { delay = 0.1, lightEmission = 0.6 }),
			wave("web", "ring_shreds", { 70, 95, 50 }, 5.5, { life = { 0.9, 0.9 } }),
			{
				name = "drain",
				texture = "dot_round",
				color = { 170, 245, 120 },
				count = 18,
				delay = 0.15,
				life = { 0.5, 0.7 },
				size = { { 0, 0.75 }, { 1, 0.2 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				speed = { 9, 13 },
				spread = { 20, 20 },
				direction = "Back",
				drag = 0.5,
				lightEmission = 0.6,
				zOffset = 2,
			},
			{
				name = "wisps",
				texture = "smoke_wisp_flip",
				color = { { 150, 230, 100 }, { 110, 195, 80 } },
				count = 3,
				delay = 0.1,
				life = { 0.6, 0.6 },
				size = { { 0, 1 }, { 1, 2 } },
				transparency = { { 0, 0.5 }, { 0.3, 0.3 }, { 1, 1 } },
				speed = { 5, 7 },
				spread = { 15, 15 },
				direction = "Back",
				drag = 1,
				flipbook = FOUR,
				lightEmission = 0.3,
				zOffset = 1.5,
			},
		},
	},
	-- EMBER LAVA BOSSES (V2 step 4): the Emberclot (a cracked crust, a molten core) and the Cruciblob (a crown of boiling
	-- lava, black cracked shoulders). Played like the others on each part the game draws.
	-- heat_ring: a ring of heat bursting round the Emberclot (played at the ring's centre, scaled to its outer radius: at
	-- scale 1 the ring runs from about 1.4 to 5 studs out, the middle left empty, safe): curling flames standing all
	-- round it, tall fire jets among them, embers lifting, a hot orange rim and a black scorched band left on the ground
	heat_ring = {
		pieces = {
			rise("flames", "fire_curl_d_flip", nil, 14, 2.4, 3.3, {
				role = "keep",
				shape = "Sphere",
				height = 0.2,
				speed = { 0.5, 1.2 },
				life = { 0.6, 0.8 },
				transparency = { { 0, 0.5 }, { 0.12, 0 }, { 0.6, 0.15 }, { 1, 1 } },
				rotation = { -10, 10 },
				flipbook = FOUR,
				lightEmission = 0.4,
			}),
			rise("jets", "fire_beautiful_flip", nil, 5, 3.2, 3.6, {
				role = "keep",
				shape = "Sphere",
				height = 0.2,
				delay = 0.05,
				speed = { 0.5, 1 },
				life = { 0.7, 0.8 },
				rotation = { -8, 8 },
				flipbook = EIGHT,
				lightEmission = 0.3,
			}),
			fling("embers", "embers_fly", ORANGE, 14, { 2, 4 }, {
				at = "ground",
				offset = { 0, 0.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3.4,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 7, 0 },
				drag = 1.5,
				size = { { 0, 0.5 }, { 1, 0 } },
				rotation = false,
				rotSpeed = false,
				lightEmission = 1,
				brightness = 3,
			}),
			wave("rim", "ring_crisp", { 255, 120, 40 }, 5.4, {
				life = { 0.8, 0.8 },
				size = { { 0, 3.5 }, { 0.2, 5.2 }, { 1, 5.4 } },
				lightEmission = 0.5,
			}),
			wave("scorch", "ring_smoky", { 50, 35, 30 }, 4.6, {
				life = { 1.3, 1.3 },
				size = { { 0, 3 }, { 0.15, 4.4 }, { 1, 4.6 } },
				transparency = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
				zOffset = 0.3,
			}),
		},
	},
	-- spark_lob: the Emberclot's fire clot landing on the circle (where skill.monster_lob's spark_lob comes down): the
	-- lava clot splashing, an ember blast flaring over it, embers and sparks thrown out, the owner's crack on the ground
	spark_lob = {
		pieces = {
			pop(
				"clot",
				"cg_lava_blob_flip",
				nil,
				4,
				{ role = "keep", life = { 0.5, 0.5 }, flipbook = FOUR, lightEmission = 0.3 }
			),
			pop("blast", "fire_burst_flip", nil, 5.5, {
				role = "keep",
				delay = 0.04,
				life = { 0.55, 0.55 },
				flipbook = FOUR,
				lightEmission = 0.3,
			}),
			fling("embers", "embers_fly", ORANGE, 14, { 8, 14 }, {
				spread = { 180, 60 },
				accel = { 0, 2, 0 },
				drag = 2,
				size = { { 0, 0.55 }, { 1, 0 } },
				rotation = false,
				rotSpeed = false,
				lightEmission = 1,
				brightness = 3,
			}),
			fling("sparks", "spark_dot", { 255, 205, 100 }, 10, { 10, 16 }, {
				spread = { 180, 50 },
				accel = { 0, -22, 0 },
				drag = 1,
				life = { 0.35, 0.55 },
				size = { { 0, 0.45 }, { 1, 0.1 } },
				lightEmission = 1,
			}),
			wave("crack", "groundCrack", nil, 5, { role = "keep", life = { 1, 1 } }),
		},
	},
	-- molten_fan: a long narrow fan of fire, played on each spot of the cone: a rolling fire burst standing on the spot,
	-- flames licking up round it, embers, a black scorch with a glowing edge left on the ground
	molten_fan = {
		pieces = {
			pop("burst", "fire_beautiful_flip", nil, 4.5, {
				role = "keep",
				at = "ground",
				offset = { 0, 1.8, 0 },
				orientation = "FacingCameraWorldUp",
				life = { 0.6, 0.6 },
				rotation = { -10, 10 },
				flipbook = EIGHT,
				lightEmission = 0.3,
			}),
			rise("licks", "flame_beautiful_flip", nil, 4, 2.4, 1.6, {
				role = "keep",
				delay = 0.05,
				life = { 0.55, 0.7 },
				rotation = { -8, 8 },
				flipbook = EIGHT,
				lightEmission = 0.3,
			}),
			fling("embers", "embers_fly", ORANGE, 8, { 4, 8 }, {
				accel = { 0, 4, 0 },
				drag = 1.5,
				size = { { 0, 0.5 }, { 1, 0 } },
				rotation = false,
				rotSpeed = false,
				lightEmission = 1,
				brightness = 3,
			}),
			wave("scorch", "cg_toon_scorch_flip", nil, 4.5, {
				role = "keep",
				life = { 1.2, 1.2 },
				size = { { 0, 2 }, { 0.15, 4.2 }, { 1, 4.5 } },
				transparency = { { 0, 0 }, { 0.7, 0.15 }, { 1, 1 } },
				rotation = { 0, 359 },
				flipbook = FOUR,
				zOffset = 0.3,
			}),
		},
	},
	-- vent_core: a column of lava bursting up out of the floor crack on the circle, then gone: lava crystals bursting up,
	-- a molten jet sprayed high, lava lumps thrown out, a lava whirlpool glowing on the ground, a black smoke billow
	vent_core = {
		pieces = {
			pop("column", "cg_lava_spike_flip", nil, 5.5, {
				role = "keep",
				at = "ground",
				offset = { 0, 2.2, 0 },
				orientation = "FacingCameraWorldUp",
				life = { 0.8, 0.8 },
				rotation = { 0, 0 },
				flipbook = FOUR,
				lightEmission = 0.3,
			}),
			fling("jet", "droplet_gloss", MOLTEN, 14, { 14, 20 }, {
				at = "ground",
				spread = { 15, 15 },
				accel = { 0, -30, 0 },
				drag = 0.5,
				life = { 0.6, 0.9 },
				size = { { 0, 0.6 }, { 1, 0.35 } },
				orientation = "FacingCameraWorldUp",
				rotation = false,
				rotSpeed = false,
				lightEmission = 0.4,
			}),
			fling("lumps", "cg_lava_blob_flip", nil, 5, { 10, 14 }, {
				role = "keep",
				delay = 0.08,
				spread = { 40, 40 },
				accel = { 0, -28, 0 },
				size = { { 0, 0.9 }, { 1, 1.2 } },
				flipbook = FOUR,
				lightEmission = 0.3,
			}),
			wave("pool", "cg_lava_disc", nil, 5, {
				role = "keep",
				life = { 1.2, 1.2 },
				size = { { 0, 1.5 }, { 0.15, 4.6 }, { 1, 5 } },
				transparency = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
				rotation = { 0, 359 },
				rotSpeed = { 40, 40 },
				lightEmission = 1,
				zOffset = 0.3,
			}),
			fling("smoke", "smoke_billow", ASH, 2, { 2, 3 }, {
				delay = 0.2,
				spread = { 15, 15 },
				accel = { 0, 2, 0 },
				drag = 1.5,
				life = { 1.1, 1.3 },
				size = { { 0, 2.5 }, { 1, 6 } },
				transparency = { { 0, 0.5 }, { 0.2, 0.25 }, { 1, 1 } },
				rotSpeed = { -20, 20 },
				zOffset = 0,
			}),
		},
	},
	-- backflash: a flash thrown out BEHIND the Cruciblob, played on each spot of the cone at its back: a white-hot
	-- crescent burning away into embers, a hot glare, black crust chips flung, a puff of black ash
	backflash = {
		pieces = {
			pop("flash", "cg_slash_bright_flip", nil, 5, {
				role = "keep",
				at = "ground",
				offset = { 0, 1.5, 0 },
				life = { 0.4, 0.4 },
				rotation = { -30, 30 },
				flipbook = FOUR,
				lightEmission = 0.4,
			}),
			pop("glare", "glow_soft", { 255, 220, 150 }, 4, {
				at = "ground",
				offset = { 0, 1.5, 0 },
				life = { 0.25, 0.25 },
				lightEmission = 1,
			}),
			fling("chips", "cg_ember_rocks", nil, 6, { 7, 11 }, {
				role = "keep",
				accel = { 0, -28, 0 },
				size = { { 0, 0.6 }, { 1, 0.3 } },
				transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
				rotSpeed = { -260, 260 },
				flipbook = ROCKS,
			}),
			fling("ash", "smoke_dark_small_flip", ASH, 2, { 1, 2 }, {
				delay = 0.1,
				spread = { 30, 30 },
				accel = { 0, 1.5, 0 },
				drag = 2,
				life = { 0.7, 0.9 },
				size = { { 0, 1.5 }, { 1, 3 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { -20, 20 },
				flipbook = EIGHT,
				zOffset = 0.5,
			}),
		},
	},
	-- FROZEN ICE BOSSES (V2 step 4): Rimetusk's stomp, the Glazeglut (translucent frost, ice teeth, two horns) and the
	-- Glaciergut (glowing ice ridges, a cracked glowing chest core). Deep ice blues: the Ice map's floor is near-white.
	-- rime_stomp: Rimetusk stamps: ice spikes ringing the ground round it (played at its centre, scaled to the circle's
	-- radius: at scale 1 the spikes stand about 2 to 4 studs out), the owner's stamp wave, frost blown out flat along the
	-- ground, the owner's crack under its foot, rime mounds rising among the spikes (frozen feet)
	rime_stomp = {
		pieces = {
			rise("spikes", "spikes_cluster", DEEP, 14, 2.4, 3.8, {
				shape = "Sphere",
				height = 0.2,
				speed = { 0.3, 0.8 },
				life = { 0.9, 1.1 },
				rotation = { -10, 10 },
				lightEmission = 0.1,
			}),
			rise("rime", "rime_flip", nil, 6, 1.8, 2.6, {
				role = "keep",
				shape = "Sphere",
				height = 0.2,
				delay = 0.05,
				speed = { 0, 0.3 },
				life = { 0.9, 1 },
				flipbook = FOUR,
			}),
			wave("stamp", "ringShock", nil, 5.5, { role = "keep", life = { 0.6, 0.6 } }),
			fling("frost", "smoke_frost", nil, 6, { 6, 9 }, {
				role = "keep",
				at = "ground",
				offset = { 0, 0.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 1.5,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 0, 0 },
				drag = 2.5,
				life = { 0.7, 0.9 },
				size = { { 0, 1.2 }, { 1, 2.8 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
			}),
			wave("crack", "groundCrack", nil, 4.5, { role = "keep", life = { 1.2, 1.2 } }),
		},
	},
	-- frost_gasp: the Glazeglut's cone of frost breath, played on each spot of the cone: a frosty cloud rolling over the
	-- spot, rime mounds rising out of the ground (a rime coat), snow crystals glittering, a deep blue ring
	frost_gasp = {
		pieces = {
			pop("cloud", "smoke_frost", nil, 4.5, { role = "keep", life = { 0.8, 0.8 }, rotSpeed = { -30, 30 } }),
			rise("rime", "rime_flip", nil, 3, 1.8, 1.4, {
				role = "keep",
				speed = { 0, 0.3 },
				life = { 0.9, 1 },
				flipbook = FOUR,
			}),
			fling("glitter", "snow_crystals_flip", ICE, 6, { 3, 6 }, {
				accel = { 0, -3, 0 },
				drag = 1,
				size = { { 0, 0.6 }, { 1, 0.3 } },
				flipbook = FLAKES,
				lightEmission = 0.15,
			}),
			wave("ring", "ring_wave", FROST, 4.5, { life = { 0.8, 0.8 }, lightEmission = 0.1 }),
		},
	},
	-- ice_bite: the Glazeglut's heavy bite on one slime, played at the target: two jaws of ice crescents snapping shut on
	-- it (one turned over), a cold flash, ice chips cracking off, a frost puff, a crack under it
	ice_bite = {
		pieces = {
			pop("upper", "crescent_shards_flip", ICE, 4.5, {
				offset = { 0, 0.6, 0 },
				life = { 0.45, 0.45 },
				rotation = { 170, 190 },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
			pop("lower", "crescent_shards_flip", ICE, 4.5, {
				offset = { 0, -0.6, 0 },
				life = { 0.45, 0.45 },
				rotation = { -10, 10 },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
			pop(
				"flash",
				"glow_soft",
				{ 120, 190, 255 },
				3,
				{ delay = 0.08, life = { 0.25, 0.25 }, lightEmission = 0.8 }
			),
			fling("chips", "shard_crystal", DEEP, 8, { 8, 13 }, {
				delay = 0.08,
				spread = { 180, 180 },
				accel = { 0, -22, 0 },
				drag = 1,
				size = { { 0, 1.2 }, { 1, 0.4 } },
				lightEmission = 0.1,
			}),
			fling("puff", "smoke_frost", nil, 2, { 1, 2 }, {
				role = "keep",
				delay = 0.1,
				spread = { 180, 180 },
				accel = { 0, 1, 0 },
				drag = 2,
				life = { 0.6, 0.8 },
				size = { { 0, 1.5 }, { 1, 3 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
			}),
			wave("crack", "crack_ground", FROST, 4, { delay = 0.08, life = { 0.9, 0.9 } }),
		},
	},
	-- hail_rails: hail running down the Glaciergut's lanes, played on each spot of the three lanes: crystal shards of hail
	-- falling hard from high up onto the spot, a shard blast as they land, ice chips, snow, cracked ice left
	hail_rails = {
		pieces = {
			fling("hail", "shard_crystal", ICE, 4, { 28, 34 }, {
				offset = { 0, 10, 0 },
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 1.4,
				direction = "Bottom",
				spread = { 4, 4 },
				accel = { 0, 0, 0 },
				drag = 0,
				life = { 0.3, 0.32 },
				size = { { 0, 1.4 }, { 1, 1.2 } },
				transparency = { { 0, 0.2 }, { 0.2, 0 }, { 0.9, 0 }, { 1, 1 } },
				orientation = "VelocityParallel",
				rotation = { 0, 0 },
				rotSpeed = false,
				lightEmission = 0.2,
			}),
			pop("blast", "impact_shards", FROST, 4, { delay = 0.3, life = { 0.3, 0.3 }, lightEmission = 0.15 }),
			fling("chips", "shard_crystal", DEEP, 5, { 7, 11 }, {
				delay = 0.3,
				accel = { 0, -22, 0 },
				size = { { 0, 1 }, { 1, 0.4 } },
				lightEmission = 0.1,
			}),
			fling("snow", "smoke_frost", nil, 2, { 2, 3 }, {
				role = "keep",
				delay = 0.3,
				spread = { 60, 60 },
				accel = { 0, 0.5, 0 },
				drag = 2,
				life = { 0.6, 0.8 },
				size = { { 0, 1.5 }, { 1, 3 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
			}),
			wave("cracked", "crack_ground", { 50, 120, 225 }, 4.5, { delay = 0.3, life = { 1.1, 1.1 } }),
		},
	},
	-- frozen_shell: a shell of ice wrapping the Glaciergut's body for about 6 s (played on the caster, following it):
	-- crystal shards standing all over a ball round it, a glassy ice glaze over them, a frost burst as it closes, cold
	-- glints flickering on it all along, then it melts away
	frozen_shell = {
		follow = true,
		duration = 6.3,
		pieces = {
			{
				name = "shards",
				texture = "shard_crystal",
				color = ICE,
				at = "body",
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 2.4,
				count = 14,
				speed = { 0, 0 },
				life = { 5.8, 6 },
				size = { { 0, 0.3 }, { 0.06, 1.4 }, { 0.9, 1.4 }, { 1, 0.6 } },
				transparency = { { 0, 0.5 }, { 0.06, 0.05 }, { 0.85, 0.2 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = 0.15,
				zOffset = 1,
			},
			{
				name = "glaze",
				texture = "bubble_gloss",
				color = { 120, 190, 255 },
				at = "body",
				count = 1,
				life = { 6, 6 },
				size = { { 0, 2 }, { 0.06, 5.2 }, { 0.9, 5.2 }, { 1, 5.6 } },
				transparency = { { 0, 1 }, { 0.06, 0.45 }, { 0.85, 0.55 }, { 1, 1 } },
				lightEmission = 0.2,
				zOffset = 1.5,
			},
			pop(
				"burst",
				"burst_frost_flip",
				FROST,
				6,
				{ at = "body", life = { 0.45, 0.45 }, flipbook = EIGHT, lightEmission = 0.15 }
			),
			{
				name = "glints",
				texture = "star_glint_small",
				color = { 150, 215, 255 },
				at = "body",
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 2.5,
				speed = { 0, 0 },
				life = { 0.2, 0.3 },
				size = { { 0, 0 }, { 0.4, 0.9 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 0.8,
				zOffset = 2,
				stream = { from = 0.3, to = 5.6, rate = { 3, 3 } },
			},
		},
	},
	-- sleet_crash: the Glaciergut leaps and crashes down (played at its centre, scaled to the circle's radius): a fringed
	-- wave of ice racing out, ice shards thrown out flat all round, frost blown out along the ground, the ground cracked
	sleet_crash = {
		pieces = {
			wave("wave", "ring_fringed", { 40, 105, 220 }, 6, { life = { 0.8, 0.8 } }),
			fling("shards", "shard_crystal", DEEP, 14, { 9, 13 }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 1.5,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, -6, 0 },
				drag = 1.5,
				life = { 0.6, 0.8 },
				size = { { 0, 1.3 }, { 1, 0.5 } },
				orientation = "VelocityParallel",
				rotation = false,
				rotSpeed = false,
				lightEmission = 0.1,
			}),
			fling("frost", "smoke_frost", nil, 6, { 6, 9 }, {
				role = "keep",
				at = "ground",
				offset = { 0, 0.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 1.5,
				height = 0.2,
				spread = { 0, 0 },
				accel = { 0, 0, 0 },
				drag = 2.5,
				life = { 0.8, 1 },
				size = { { 0, 1.2 }, { 1, 3 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.3 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
			}),
			wave("crack", "crack_ground", { 50, 120, 225 }, 5, { life = { 1.2, 1.2 } }),
		},
	},

	-- THE HEART'S KING GOO AND HIS COURT (2026-11-27): deep royal blue, warm gold and saturated prism colours, little
	-- light on the big pieces (the Ice map's floor is pale). A lane's is played at up to four spots along it, a cone's once.
	-- (2026-11-27, the owner: "fade them out softly at their edges, make the pictures even round shapes; many skills have
	-- no depth, all 2D pictures on one plane". So every release here is three layers seen from the game's high camera:
	-- soft round pictures on the ground, things standing up or thrown up off it, and sparks or drops in the air above.)
	-- royal_slam (King Goo's cone, played once in its middle, 22 studs out: scale 5.24, real studs below): a soft pool of
	-- royal blue goo spreading under a lighter crest, walls of goo splashing up all round it, goo thrown high in drops that
	-- fall back, a low goo mist billowing, gold flecks hanging in the air over it
	--   pool (beams)  a deeper disc 24 across, then the pool 46 across (the cone is 52 wide there; 4 of it under his body)
	--   ripples       a soft ring 4 -> 19 across racing out (a particle), soft ring beams 30 and 44 across after it
	--   heave         goo heaving up near the middle, 3.2 tall      splash  walls of goo round 17 out, 3.5 to 5.5 tall
	--   drops         glossy drops 0.8 to 1.4, thrown 3 to 7 up      beads   fine beads 0.5 to 0.9, thrown higher
	--   mist          goo mist puffs 3 -> 8                          flecks  gold flecks 1.4, hanging 4 to 10 up, 28 across
	royal_slam = real(SLAM, {
		pieces = {
			wave("crest", "ring_soft", { 100, 150, 250 }, 19, {
				life = { 0.35, 0.35 },
				size = { { 0, 4 }, { 0.5, 15 }, { 1, 19 } },
				transparency = { { 0, 0.1 }, { 0.6, 0.25 }, { 1, 1 } },
				lightEmission = 0.05,
			}),
			rise("heave", "splash_water", { 50, 90, 225 }, 7, 3.2, 8, {
				delay = 0.04,
				life = { 0.4, 0.55 },
				speed = { 1, 2 },
				size = { { 0, 0.8, 0.2 }, { 0.25, 3.2, 0.6 }, { 0.8, 3.2, 0.6 }, { 1, 2.4, 0.5 } },
				rotation = { -20, 20 },
				lightEmission = 0.05,
			}),
			rise("splash", "splash_water", { 65, 110, 240 }, 14, 4.5, 17, {
				delay = 0.12,
				life = { 0.45, 0.6 },
				speed = { 1, 2.5 },
				size = { { 0, 1, 0.3 }, { 0.25, 4.5, 1 }, { 0.8, 4.5, 1 }, { 1, 3.6, 0.8 } },
				rotation = { -15, 15 },
				lightEmission = 0.05,
			}),
			fling("drops", "droplet_gloss", ROYAL_DEEP, 26, { 18, 26 }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				shape = "Disc",
				shapeStyle = "Volume",
				radius = 18,
				height = 0.5,
				spread = { 30, 30 },
				delay = 0.1,
				accel = { 0, -50, 0 },
				drag = 0.3,
				life = { 0.7, 1 },
				size = { { 0, 1.1, 0.3 }, { 1, 0.6, 0.2 } },
				orientation = "FacingCameraWorldUp",
				rotation = false,
				rotSpeed = false,
			}),
			fling("beads", "dot_round_b", ROYAL_DEEP, 20, { 20, 30 }, {
				at = "ground",
				offset = { 0, 0.5, 0 },
				shape = "Disc",
				shapeStyle = "Volume",
				radius = 20,
				height = 0.5,
				spread = { 35, 35 },
				delay = 0.12,
				accel = { 0, -55, 0 },
				drag = 0.3,
				life = { 0.6, 0.9 },
				size = { { 0, 0.7, 0.2 }, { 1, 0.3 } },
				rotSpeed = false,
			}),
			fling("mist", "smoke_puff_solid_flip", { { 90, 130, 240 }, { 60, 95, 220 } }, 7, { 2, 4 }, {
				at = "ground",
				offset = { 0, 1.5, 0 },
				shape = "Disc",
				shapeStyle = "Volume",
				radius = 16,
				height = 0.5,
				direction = "Top",
				spread = { 50, 50 },
				delay = 0.08,
				accel = { 0, 1, 0 },
				drag = 1.5,
				life = { 0.8, 1.1 },
				size = { { 0, 3, 0.6 }, { 1, 7, 1 } },
				transparency = { { 0, 0.5 }, { 0.3, 0.4 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
				flipbook = FOUR,
				zOffset = 1,
			}),
			-- (a flat ball: 28 across, 4 to 10 up, none under the floor)
			glitter(
				"flecks",
				"star_glint_small",
				GOLD,
				12,
				7,
				14,
				{ height = 6, size = { { 0, 0 }, { 0.3, 1.4 }, { 1, 0 } } }
			),
		},
		beams = {
			lying("core", "glow_disc_b", { 35, 65, 200 }, 12, {
				life = 0.9,
				transparency = { { 0, 1 }, { 0.1, 0.2 }, { 0.55, 0.3 }, { 1, 1 } },
				zOffset = 0.45,
			}),
			lying("pool", "glow_disc_b", { 45, 80, 220 }, 23, { delay = 0.06, life = 1.1 }),
			lying("ripple", "ring_soft", { 100, 150, 250 }, 15, {
				delay = 0.12,
				life = 0.45,
				transparency = { { 0, 1 }, { 0.2, 0.3 }, { 1, 1 } },
				glow = 0.05,
			}),
			lying("edge", "ring_soft", { 110, 160, 250 }, 22, {
				delay = 0.25,
				life = 0.6,
				transparency = { { 0, 1 }, { 0.2, 0.25 }, { 1, 1 } },
				glow = 0.05,
			}),
		},
	}),
	-- prism_ray (King Goo's line, played at four spots along it): a flare of a rainbow at the spot, rays of every colour
	-- shooting out, prism glints flung up; under it a soft round glow running through the prism's colours, and needles of
	-- coloured light shooting up off the ground into the flare
	-- (scale 0.7, real studs below: each spot is the lane's 7-stud width; a needle under a stud reads as nothing from the
	-- game's camera 50 studs off, so nothing here is drawn thinner than that)
	--   floor   a soft round glow 3 -> 12.5 square, its disc about 7 across (the lane's width), running through the colours
	--   shafts  needles of light 6 to 10.5 tall rising up into the flare   flare  a rainbow flare 8   rays  rainbow rays 10
	--   glints  prism glints 1.1 to 1.7 flung up 3 to 6                     motes  prism motes 0.7 to 1.1
	prism_ray = real(RAY, {
		pieces = {
			wave("floor", "glow_disc_b", PRISM, 12.5, {
				life = { 0.7, 0.7 },
				size = { { 0, 3 }, { 0.3, 10 }, { 1, 12.5 } },
				transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } },
				lightEmission = 0.1,
			}),
			rise("shafts", "needle_soft", PRISM, 7, 9, 2.2, {
				offset = { 0, 4, 0 },
				shapeStyle = "Volume",
				speed = { 5, 9 },
				drag = 2,
				life = { 0.45, 0.65 },
				size = { { 0, 2, 0.5 }, { 0.2, 9, 1.5 }, { 1, 6, 1 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.7, 0.2 }, { 1, 1 } },
				lightEmission = 0.5,
			}),
			-- (both rainbow pictures are drawn on black: worn fully added, or the black lies on the floor as a dark tile;
			-- seen in Studio 2026-11-27)
			pop("flare", "rainbow_flare", nil, 7, { role = "keep", life = { 0.4, 0.4 }, lightEmission = 1 }),
			pop(
				"rays",
				"rays_rainbow",
				nil,
				9,
				{ role = "keep", delay = 0.05, life = { 0.4, 0.4 }, lightEmission = 1 }
			),
			fling("glints", "star_glint_small", PRISM, 10, { 8, 13 }, {
				accel = { 0, -20, 0 },
				size = { { 0, 1.4, 0.3 }, { 1, 0.4 } },
				lightEmission = 0.7,
			}),
			fling("motes", "glow_dot_small", PRISM, 8, { 4, 8 }, {
				accel = { 0, -6, 0 },
				size = { { 0, 0.9, 0.2 }, { 1, 0.2 } },
				rotSpeed = false,
				lightEmission = 0.5,
			}),
		},
	}),
	-- goo_tide (King Goo's circle round himself, 26 studs): a soft tide of royal blue goo spreading out over the ground
	-- under a soft foam crest, a ring of goo surging up into standing splashes where it reaches the edge, goo thrown up
	-- along the edge and falling back, a fine spray high over it all, the ground left wet a moment
	-- (scale 5.2, real studs below; his body covers the middle 18 across, so nothing lies only there)
	--   tide (beams)  a deeper pool 32 across, then the tide 52 across lingering wet; soft foam rings 34 and 52 across
	--   swell         goo swelling up 15 out, 2.8 to 4.2 tall        surge  standing splashes at the edge, 24 out, 4 to 6
	--   drops         glossy drops 0.8 to 1.5 thrown 3 to 7 up       beads  fine spray 0.5 to 0.9 thrown higher
	--   mist          goo mist puffs 3 -> 8 along the edge
	goo_tide = real(TIDE, {
		pieces = {
			rise("swell", "splash_water", { 50, 90, 225 }, 10, 3.5, 15, {
				delay = 0.1,
				life = { 0.4, 0.55 },
				speed = { 1, 2 },
				size = { { 0, 0.8, 0.2 }, { 0.25, 3.5, 0.7 }, { 0.8, 3.5, 0.7 }, { 1, 2.6, 0.5 } },
				rotation = { -20, 20 },
				lightEmission = 0.05,
			}),
			rise("surge", "splash_water", { 65, 110, 240 }, 16, 5, 24, {
				delay = 0.22,
				life = { 0.45, 0.65 },
				speed = { 1, 2.5 },
				size = { { 0, 1, 0.3 }, { 0.25, 5, 1 }, { 0.8, 5, 1 }, { 1, 4, 0.8 } },
				rotation = { -15, 15 },
				lightEmission = 0.05,
			}),
			fling("drops", "droplet_gloss", ROYAL_DEEP, 30, { 18, 26 }, {
				at = "ground",
				offset = { 0, 0.8, 0 },
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 23,
				height = 0.5,
				spread = { 30, 30 },
				delay = 0.2,
				accel = { 0, -50, 0 },
				drag = 0.3,
				life = { 0.7, 1 },
				size = { { 0, 1.2, 0.3 }, { 1, 0.6, 0.2 } },
				orientation = "FacingCameraWorldUp",
				rotation = false,
				rotSpeed = false,
			}),
			fling("beads", "dot_round_b", ROYAL_DEEP, 24, { 22, 32 }, {
				at = "ground",
				offset = { 0, 0.5, 0 },
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 24,
				height = 0.5,
				spread = { 25, 25 },
				delay = 0.22,
				accel = { 0, -55, 0 },
				drag = 0.3,
				life = { 0.7, 1 },
				size = { { 0, 0.7, 0.2 }, { 1, 0.3 } },
				rotSpeed = false,
			}),
			fling("mist", "smoke_puff_solid_flip", { { 90, 130, 240 }, { 60, 95, 220 } }, 8, { 2, 4 }, {
				at = "ground",
				offset = { 0, 1.5, 0 },
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 22,
				height = 0.5,
				direction = "Top",
				spread = { 50, 50 },
				delay = 0.2,
				accel = { 0, 1, 0 },
				drag = 1.5,
				life = { 0.8, 1.1 },
				size = { { 0, 3, 0.6 }, { 1, 7, 1 } },
				transparency = { { 0, 0.5 }, { 0.3, 0.4 }, { 1, 1 } },
				rotSpeed = { -30, 30 },
				flipbook = FOUR,
				zOffset = 1,
			}),
		},
		beams = {
			lying("pool", "glow_disc_b", { 35, 65, 200 }, 16, {
				life = 0.9,
				transparency = { { 0, 1 }, { 0.1, 0.2 }, { 0.55, 0.3 }, { 1, 1 } },
				zOffset = 0.45,
			}),
			-- (the ground left wet a moment)
			lying("tide", "glow_disc_b", { 45, 80, 220 }, 26, {
				delay = 0.1,
				life = 1.4,
				transparency = { { 0, 1 }, { 0.1, 0.3 }, { 0.5, 0.4 }, { 1, 1 } },
			}),
			lying("foam", "ring_soft", { 110, 160, 250 }, 17, {
				delay = 0.06,
				life = 0.4,
				transparency = { { 0, 1 }, { 0.2, 0.3 }, { 1, 1 } },
				glow = 0.05,
			}),
			lying("crest", "ring_soft", { 110, 160, 250 }, 26, {
				delay = 0.2,
				life = 0.6,
				transparency = { { 0, 1 }, { 0.2, 0.25 }, { 1, 1 } },
				glow = 0.05,
			}),
		},
	}),
	-- crown_nova (King Goo's whole field, 100 studs): a soft wave of gold light sweeping out over the ground, a soft gold
	-- ring racing after it, a column of gold light standing up out of his feet, shafts of gold light shooting up all over
	-- the field behind the wave, a flash of gold, gold sparks thrown up
	-- (scale 20, real studs below: the wave across the field's 200 studs is beams, the rest is spread over it)
	--   wave (beams)  a soft gold disc 90 across, then 200 across; soft gold rings 96 and 196 across racing after them
	--   column        a column of gold light 19.5 standing up out of his feet (drawn in front of his body)
	--   shafts        shafts of gold light 4 to 12 tall shooting up all over the field (85 round him) behind the wave
	--   flash         a gold flash 16 at his middle               sparks  gold sparks 0.4 to 1.9 thrown up all over the field
	--   motes         gold motes 1.2 hanging over the field, drifting up
	crown_nova = real(NOVA, {
		pieces = {
			-- a column of gold light standing up out of his feet past his middle
			{
				name = "column",
				texture = "goo_guardian_bastion_pillar",
				color = { 255, 195, 60 },
				at = "ground",
				offset = { 0, 10, 0 },
				orientation = "FacingCameraWorldUp",
				count = 1,
				life = { 0.8, 0.8 },
				size = { { 0, 12 }, { 0.2, 19.5 }, { 1, 19.5 } },
				transparency = { { 0, 0.2 }, { 0.6, 0.2 }, { 1, 1 } },
				flipbook = FOUR,
				-- (drawn on black: added)
				lightEmission = 1,
				zOffset = 10,
			},
			-- shafts of gold light shooting up out of the ground all over the field as the wave sweeps out
			rise("shafts", "needle_soft", { { 255, 205, 70 }, { 240, 160, 35 } }, 16, 10, 85, {
				offset = { 0, 6, 0 },
				shapeStyle = "Volume",
				height = 1.5,
				delay = 0.15,
				speed = { 0.5, 1.5 },
				life = { 0.6, 0.9 },
				size = { { 0, 3, 1 }, { 0.2, 10, 2 }, { 1, 7, 1.5 } },
				lightEmission = 0.3,
			}),
			pop("flash", "nova_flare", { 255, 200, 70 }, 14, {
				at = "body",
				life = { 0.4, 0.4 },
				lightEmission = 0.6,
				zOffset = 10,
			}),
			fling("sparks", "star_glint_small", GOLD, 30, { 6, 14 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				shape = "Disc",
				shapeStyle = "Volume",
				radius = 80,
				height = 1.5,
				spread = { 25, 25 },
				delay = 0.15,
				accel = { 0, -14, 0 },
				drag = 0.8,
				life = { 0.6, 1 },
				size = { { 0, 1.6, 0.3 }, { 1, 0.4 } },
				lightEmission = 0.6,
			}),
			glitter("motes", "glow_dot_small", GOLD, 14, 3, 70, {
				shape = "Disc",
				height = 1.5,
				speed = { 0.5, 1.5 },
				spread = { 30, 30 },
				direction = "Top",
				accel = { 0, 2, 0 },
				life = { 0.6, 1 },
				size = { { 0, 0 }, { 0.3, 1.2 }, { 1, 0 } },
				lightEmission = 0.5,
				stream = { from = 0.2, to = 0.9, rate = { 26, 14 } },
			}),
		},
		beams = {
			-- (the discs only a faint light under the rings: at the lying() default the whole field turned one flat gold
			-- sheet, the arena's floor gone under it, Studio 2026-11-27; the racing rings carry the wave)
			lying("near", "glow_disc_b", { 245, 175, 45 }, 45, {
				life = 0.8,
				glow = 0.05,
				zOffset = 0.45,
				transparency = { { 0, 1 }, { 0.12, 0.55 }, { 0.6, 0.7 }, { 1, 1 } },
			}),
			lying("ring", "ring_soft", { 240, 170, 35 }, 48, {
				delay = 0.06,
				life = 0.45,
				transparency = { { 0, 1 }, { 0.2, 0.15 }, { 1, 1 } },
				glow = 0.1,
			}),
			lying("light", "glow_disc_b", { 240, 170, 40 }, 100, {
				delay = 0.15,
				life = 1,
				glow = 0.05,
				transparency = { { 0, 1 }, { 0.12, 0.75 }, { 0.6, 0.82 }, { 1, 1 } },
			}),
			lying("edge", "ring_soft", { 240, 170, 35 }, 98, {
				delay = 0.3,
				life = 0.6,
				transparency = { { 0, 1 }, { 0.2, 0.15 }, { 1, 1 } },
				glow = 0.1,
			}),
		},
	}),
	-- crown_barrage (King Goo's spots, one after another): a crystal shard of the crown landing: it stands stuck in the
	-- ground with crystals breaking up round it, a burst of blue shards, crystal pieces flung up, gold glints hanging over
	-- it, a soft dark dent and a soft gold ring of spikes on the ground
	-- (on the ground where it lands, not in the box's middle: a spot's box is as tall as King Goo)
	-- (scale 1, real studs below, a spot 10 across)
	--   dent    a soft dark dent 4 -> 17 square, its disc about 9 across   ring  a soft ring of gold spikes 10
	--   shard   the crown's shard stuck standing 4.6 tall                  crystals  crystals breaking up round it, 3
	--   burst   a burst of blue shards 5     pieces  crystal bits 0.5 to 1.6 flung 2 to 5 up     glints  gold glints 1.6
	crown_barrage = real(BARRAGE, {
		pieces = {
			wave("dent", "glow_disc_b", { 40, 75, 210 }, 17, {
				life = { 1, 1 },
				size = { { 0, 4 }, { 0.15, 15 }, { 1, 17 } },
				transparency = { { 0, 0.25 }, { 0.5, 0.35 }, { 1, 1 } },
				zOffset = 0.4,
			}),
			wave("ring", "ring_spiky_soft", { 240, 175, 40 }, 10, { life = { 0.5, 0.5 }, lightEmission = 0.2 }),
			-- the crown's shard stuck in the ground, standing, and crystals breaking up round it
			{
				name = "shard",
				texture = "shard_crystal",
				color = { { 70, 115, 245 }, { 50, 85, 220 } },
				at = "ground",
				offset = { 0, 2.2, 0 },
				orientation = "FacingCameraWorldUp",
				count = 1,
				life = { 0.9, 0.9 },
				size = { { 0, 1.8 }, { 0.08, 4.6 }, { 0.8, 4.3 }, { 1, 3.2 } },
				transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
				lightEmission = 0.1,
				zOffset = 1.5,
			},
			rise("crystals", "shard_crystal", ROYAL_SHARDS, 5, 3, 1.6, {
				delay = 0.04,
				life = { 0.5, 0.7 },
				size = { { 0, 0.6 }, { 0.25, 2.6, 0.4 }, { 0.8, 2.6, 0.4 }, { 1, 2 } },
				rotation = { -25, 25 },
				lightEmission = 0.1,
			}),
			pop("burst", "impact_shards_b", { 70, 115, 245 }, 5, {
				at = "ground",
				offset = { 0, 1.6, 0 },
				life = { 0.3, 0.3 },
				lightEmission = 0.15,
			}),
			fling("pieces", "shard_crystal", ROYAL_SHARDS, 10, { 9, 14 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				accel = { 0, -30, 0 },
				size = { { 0, 1.3, 0.3 }, { 1, 0.5 } },
				lightEmission = 0.1,
			}),
			glitter(
				"glints",
				"star_glint_sharp",
				{ 255, 205, 70 },
				5,
				3,
				2,
				{ size = { { 0, 0 }, { 0.3, 1.6 }, { 1, 0 } } }
			),
		},
	}),
	-- prismatic_ward (King Goo's shell, about 6 s, played on him following it): crystal facets standing all over a ball
	-- round him, a royal blue glaze with a prism sheen over them, a burst as it closes, prism glints flickering all along,
	-- motes of every colour rising off it, a soft blue light on the ground under it
	-- (scale WARD, real studs below, round his 24-stud body from the floor under him: its ball is 24 across, 0 to 24 up.
	-- Written for 2.7 studs round a 5-stud box it lay inside his body. The flat glow under it went: at this scale a
	-- picture lying on the floor is at most 20 across, all of it under his 18-wide body; a ring of crystals standing round
	-- his foot, outside his skin, is the ground layer)
	--   facets    crystal facets 0.8 -> 3.6 standing all over the ball      glaze  a royal blue glaze 19.5 in front of him
	--   sheen     a prism sheen 18.5 over it                                 burst  a gold burst 18 as it closes
	--   palisade  crystals 4 to 4.8 tall standing in a ring 22 across round his foot
	--   glints    prism glints 1.4 flickering on the ball                    motes  prism motes 0.8 rising off it
	prismatic_ward = real(WARD, {
		follow = true,
		duration = 6.3,
		pieces = {
			{
				name = "facets",
				texture = "shard_crystal",
				color = ROYAL_SHARDS,
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 12,
				count = 20,
				speed = { 0, 0 },
				life = { 5.8, 6 },
				size = { { 0, 0.8 }, { 0.06, 3, 0.6 }, { 0.9, 3, 0.6 }, { 1, 1.2 } },
				transparency = { { 0, 0.5 }, { 0.06, 0.1 }, { 0.85, 0.25 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = 0.15,
				zOffset = 1,
			},
			{
				name = "glaze",
				texture = "bubble_gloss",
				color = { 70, 105, 235 },
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				count = 1,
				life = { 6, 6 },
				size = { { 0, 6 }, { 0.06, 19.5 }, { 0.9, 19.5 }, { 1, 19.5 } },
				transparency = { { 0, 1 }, { 0.06, 0.55 }, { 0.85, 0.65 }, { 1, 1 } },
				lightEmission = 0.1,
				zOffset = 10,
			},
			{
				name = "sheen",
				texture = "rainbow_flare",
				role = "keep",
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				count = 1,
				life = { 6, 6 },
				size = { { 0, 6 }, { 0.06, 18.5 }, { 0.9, 18.5 }, { 1, 19 } },
				transparency = { { 0, 1 }, { 0.06, 0.75 }, { 0.85, 0.8 }, { 1, 1 } },
				rotSpeed = { 15, 15 },
				-- (drawn on black: added, as the Prism Ray's)
				lightEmission = 1,
				zOffset = 10.5,
			},
			pop("burst", "burst_star", { 255, 200, 70 }, 16, {
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				life = { 0.45, 0.45 },
				lightEmission = 0.5,
				zOffset = 11,
			}),
			rise("palisade", "shard_crystal", ROYAL_SHARDS, 12, 4, 11, {
				speed = { 0, 0 },
				life = { 5.8, 6 },
				size = { { 0, 0.5 }, { 0.06, 4, 0.8 }, { 0.9, 4, 0.8 }, { 1, 1.5 } },
				transparency = { { 0, 0.6 }, { 0.06, 0.05 }, { 0.85, 0.2 }, { 1, 1 } },
				rotation = { -20, 20 },
				lightEmission = 0.1,
			}),
			{
				name = "glints",
				texture = "star_glint_small",
				color = PRISM,
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 12.5,
				speed = { 0, 0 },
				life = { 0.2, 0.3 },
				size = { { 0, 0 }, { 0.4, 1.4 }, { 1, 0 } },
				rotation = { 0, 359 },
				lightEmission = 0.8,
				zOffset = 2,
				stream = { from = 0.3, to = 5.6, rate = { 3, 3 } },
			},
			-- motes of every colour rising off the shell
			{
				name = "motes",
				texture = "glow_dot_small",
				color = PRISM,
				at = "ground",
				offset = { 0, KING_MIDDLE, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 12,
				speed = { 0.2, 0.5 },
				accel = { 0, 2.5, 0 },
				life = { 0.8, 1.2 },
				size = { { 0, 0 }, { 0.3, 0.8 }, { 1, 0 } },
				transparency = { { 0, 0.2 }, { 0.7, 0.2 }, { 1, 1 } },
				lightEmission = 0.6,
				zOffset = 2,
				stream = { from = 0.3, to = 5.6, rate = { 3, 3 } },
			},
		},
	}),
	-- crystal_lance (the Royal Lancer's line, at up to four spots): crystal spikes and shards thrusting up out of a soft
	-- blue glow on the lane, a glint at their points, chips flung up
	-- (scale 0.5, real studs below: each spot is the lane's 5-stud width, the spots 7.5 apart)
	--   glow    a soft blue glow 2.5 -> 9 square, its disc about 5 across   spikes  crystal spikes 3.6 to 5.4 tall
	--   shards  crystal shards 2.8 to 4.2 tall thrusting up round them     glint  a gold glint 3 at their points
	--   chips   crystal chips 0.4 to 1.35 flung up                          sparks  gold sparks 0.3 to 1.3
	crystal_lance = real(LANCE, {
		pieces = {
			wave("glow", "glow_disc_b", { 50, 90, 225 }, 9, {
				life = { 0.8, 0.8 },
				size = { { 0, 2.5 }, { 0.3, 7.5 }, { 1, 9 } },
				transparency = { { 0, 0.25 }, { 0.5, 0.35 }, { 1, 1 } },
			}),
			rise("spikes", "spikes_up", ROYAL_SHARDS, 3, 4.5, 1.2, {
				life = { 0.5, 0.7 },
				size = { { 0, 0.9, 0.2 }, { 0.25, 4.5, 0.9 }, { 0.8, 4.5, 0.9 }, { 1, 3.6, 0.7 } },
				lightEmission = 0.15,
			}),
			rise("shards", "shard_crystal", { { 70, 115, 245 }, { 245, 185, 50 } }, 4, 3.5, 1.6, {
				delay = 0.05,
				life = { 0.45, 0.6 },
				size = { { 0, 0.7, 0.2 }, { 0.25, 3.5, 0.7 }, { 0.8, 3.5, 0.7 }, { 1, 2.8, 0.5 } },
				rotation = { -25, 25 },
				lightEmission = 0.1,
			}),
			pop("glint", "star_glint_sharp", { 255, 205, 70 }, 2.6, {
				at = "ground",
				offset = { 0, 4.5, 0 },
				delay = 0.1,
				life = { 0.3, 0.3 },
				lightEmission = 0.8,
			}),
			fling("chips", "shard_crystal", ROYAL_SHARDS, 7, { 8, 12 }, {
				at = "ground",
				offset = { 0, 1.2, 0 },
				accel = { 0, -30, 0 },
				size = { { 0, 1.1, 0.25 }, { 1, 0.4 } },
				lightEmission = 0.1,
			}),
			fling("sparks", "star_glint_small", { 255, 205, 70 }, 5, { 5, 9 }, {
				at = "ground",
				offset = { 0, 2, 0 },
				accel = { 0, -12, 0 },
				size = { { 0, 1.1, 0.2 }, { 1, 0.3 } },
				lightEmission = 0.7,
			}),
		},
	}),
	-- facet_quake (the Gemstone Golem's circle round itself): a soft ring wave of violet, faceted gem shards bursting up
	-- out of the ground all round and standing a moment, gems flung out, grey-blue dust blown out, the ground left dark
	-- (scale 2, real studs below, a circle 20 across round the Golem)
	--   wave    a soft violet ring 4 -> 19.5 racing out (a particle), a soft ring beam 20 across at its edge
	--   scar    the ground left dark: a soft violet disc 20 across (a beam)
	--   crystals  gem shards 3.6 to 5.4 tall bursting up 7 out       spikes  thin gem spikes 2.4 to 3.6 tall nearer in
	--   gems    gems 0.6 to 1.9 flung out                             dust   grey-blue dust puffs 2.5 -> 7 blown out
	facet_quake = real(QUAKE, {
		pieces = {
			wave("wave", "ring_soft", { 120, 70, 215 }, 19.5, {
				life = { 0.6, 0.6 },
				size = { { 0, 4 }, { 0.4, 15 }, { 1, 19.5 } },
			}),
			-- gem shards bursting up out of the ground all round, standing a moment
			rise("crystals", "shard_crystal", { { 150, 85, 255 }, { 50, 190, 230 } }, 10, 4.5, 7, {
				delay = 0.08,
				life = { 0.55, 0.75 },
				size = { { 0, 0.9, 0.2 }, { 0.25, 4.5, 0.9 }, { 0.8, 4.5, 0.9 }, { 1, 3.6, 0.7 } },
				rotation = { -25, 25 },
				lightEmission = 0.15,
			}),
			rise("spikes", "shard_thin", { { 120, 70, 215 }, { 255, 200, 60 } }, 6, 3, 4, {
				delay = 0.03,
				life = { 0.45, 0.6 },
				size = { { 0, 0.6, 0.1 }, { 0.25, 3, 0.6 }, { 0.8, 3, 0.6 }, { 1, 2.4, 0.4 } },
				rotation = { -20, 20 },
				lightEmission = 0.15,
			}),
			fling("gems", "shard_crystal", { { 150, 85, 255 }, { 50, 190, 230 }, { 255, 200, 60 } }, 14, { 12, 18 }, {
				at = "ground",
				offset = { 0, 1.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3,
				height = 0.4,
				spread = { 0, 0 },
				accel = { 0, -20, 0 },
				drag = 1.5,
				life = { 0.6, 0.8 },
				size = { { 0, 1.6, 0.3 }, { 1, 0.6 } },
				orientation = "VelocityParallel",
				rotation = false,
				rotSpeed = false,
				lightEmission = 0.2,
			}),
			fling("dust", "smoke_puff_solid_flip", { 120, 125, 165 }, 6, { 8, 12 }, {
				at = "ground",
				offset = { 0, 1.2, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				radius = 3,
				height = 0.4,
				spread = { 0, 0 },
				accel = { 0, 0, 0 },
				drag = 2.5,
				life = { 0.8, 1 },
				size = { { 0, 2.5, 0.5 }, { 1, 6, 1 } },
				transparency = { { 0, 0.4 }, { 0.3, 0.35 }, { 1, 1 } },
				flipbook = FOUR,
				rotSpeed = { -30, 30 },
			}),
		},
		beams = {
			lying("scar", "glow_disc_b", { 110, 60, 205 }, 10, {
				life = 1.2,
				transparency = { { 0, 1 }, { 0.1, 0.35 }, { 0.5, 0.45 }, { 1, 1 } },
			}),
			lying("edge", "ring_soft", { 120, 70, 215 }, 10, {
				delay = 0.25,
				life = 0.4,
				transparency = { { 0, 1 }, { 0.25, 0.3 }, { 1, 1 } },
			}),
		},
	}),
	-- shard_halo (the Ring Keeper's spots, three): a ring of gold and blue shards standing up and snapping shut on the
	-- spot over a soft gold ring closing, a soft blue glow as it shuts, shards thrown up, a glint flash
	-- (in 3D, 2026-11-27: the shards stand up in their ring and close in on the spot, not a flat ring shattering)
	-- (scale 0.7, real studs below, a spot 7 across)
	--   ring    a soft gold ring 9 -> 2 closing on the spot          glow  a soft blue glow 12 square, its disc about 6.6
	--   shards  gold and blue shards 1.8 -> 2.8 standing in a ring 9 across, snapping shut on the spot
	--   flecks  crystal flecks 0.4 to 1.3 thrown up as it shuts     sparks  gold sparks 0.3 to 1.1   glint  a gold glint 3.5
	shard_halo = real(HALO, {
		pieces = {
			wave("ring", "ring_soft", { 240, 175, 40 }, 9, {
				size = { { 0, 9 }, { 0.5, 3 }, { 1, 2 } },
				life = { 0.45, 0.45 },
				transparency = { { 0, 0.2 }, { 0.6, 0 }, { 1, 1 } },
				lightEmission = 0.25,
			}),
			wave("glow", "glow_disc_b", { 50, 90, 225 }, 12, {
				delay = 0.2,
				life = { 0.6, 0.6 },
				size = { { 0, 3 }, { 0.3, 10 }, { 1, 12 } },
				transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } },
			}),
			{
				name = "shards",
				texture = "shard_crystal",
				color = { { 245, 185, 50 }, { 70, 115, 245 } },
				at = "ground",
				offset = { 0, 1.6, 0 },
				shape = "Sphere",
				shapeStyle = "Surface",
				shapeInOut = "Inward",
				radius = 4.5,
				height = 0.4,
				orientation = "FacingCameraWorldUp",
				count = 9,
				speed = { 13, 15 },
				life = { 0.3, 0.3 },
				size = { { 0, 1.8 }, { 0.3, 2.8 }, { 0.85, 2.5 }, { 1, 1 } },
				transparency = { { 0, 0.3 }, { 0.2, 0 }, { 0.85, 0.1 }, { 1, 1 } },
				rotation = { -15, 15 },
				lightEmission = 0.15,
				zOffset = 1.5,
			},
			fling("flecks", "shard_crystal", ROYAL_SHARDS, 7, { 9, 14 }, {
				at = "ground",
				offset = { 0, 1, 0 },
				delay = 0.28,
				accel = { 0, -30, 0 },
				size = { { 0, 1.1, 0.2 }, { 1, 0.4 } },
				lightEmission = 0.1,
			}),
			fling("sparks", "glow_dot_small", { 255, 205, 70 }, 6, { 5, 9 }, {
				at = "ground",
				offset = { 0, 1.4, 0 },
				delay = 0.28,
				accel = { 0, -10, 0 },
				size = { { 0, 0.9, 0.2 }, { 1, 0.3 } },
				rotSpeed = false,
				lightEmission = 0.6,
			}),
			pop("glint", "star_glint_small", { 255, 205, 70 }, 3, {
				at = "ground",
				offset = { 0, 2, 0 },
				delay = 0.28,
				life = { 0.3, 0.3 },
				lightEmission = 0.8,
			}),
		},
	}),

	-- REGULARS (meadow)
	-- bloom_mend: Sapcaller's dandelion seeds puffing up, a soft gold-green ring, pollen
	bloom_mend = {
		pieces = {
			fling("seeds", "down_feather", { 250, 250, 240 }, 16, { 4, 9 }, {
				spread = { 60, 60 },
				accel = { 0, 2, 0 },
				drag = 1.4,
				life = { 0.8, 1.4 },
				size = { { 0, 0.4 }, { 0.2, 1.1 }, { 1, 0.7 } },
				rotSpeed = { -60, 60 },
				lightEmission = 0.15,
			}),
			wave("ring", "ring_soft", { 255, 215, 80 }, 9),
			pop("bloom", "glow_soft", { 255, 240, 170 }, 5, {
				life = { 0.5, 0.5 },
				transparency = { { 0, 0.5 }, { 0.2, 0.25 }, { 1, 1 } },
				lightEmission = 0.5,
			}),
			fling("pollen", "dot_round", { 255, 205, 60 }, 12, { 2, 6 }, {
				accel = { 0, 3, 0 },
				drag = 1.5,
				size = { { 0, 0.5 }, { 1, 0.15 } },
				lightEmission = 0.3,
			}),
		},
	},
	-- bark_wall: Barkhide's bark chips and leaves bursting round it, a brown ring, a short shield flash
	bark_wall = {
		pieces = {
			fling(
				"chips",
				"shard_flat",
				{ { 150, 100, 55 }, { 110, 75, 45 } },
				14,
				{ 8, 14 },
				{ spread = { 80, 80 }, accel = { 0, -18, 0 }, size = { { 0, 1.4 }, { 1, 0.5 } } }
			),
			fling("leaves", "leaves_solid", GREENS, 8, { 6, 10 }, { flipbook = LEAVES }),
			wave("ring", "ring_rough", { 125, 85, 45 }, 9),
			pop("flash", "glow_soft", { 225, 190, 120 }, 6, {
				life = { 0.3, 0.3 },
				transparency = { { 0, 0.5 }, { 0.2, 0.35 }, { 1, 1 } },
				lightEmission = 0.5,
			}),
		},
	},
	-- REGULARS (mushroom)
	-- acid_splash: Bilebloat's acid: the owner's splat and drops, lime bubbles popping, a lime ring
	acid_splash = {
		pieces = {
			wave("splat", "acidSplat", nil, 5, {
				role = "keep",
				life = { 0.9, 0.9 },
				size = { { 0, 2 }, { 0.15, 5 }, { 1, 5.4 } },
				transparency = { { 0, 0.05 }, { 0.6, 0.1 }, { 1, 1 } },
			}),
			fling("drops", "acidDrop", nil, 8, { 7, 13 }, {
				role = "keep",
				orientation = "FacingCameraWorldUp",
				rotation = { 0, 0 },
				rotSpeed = { 0, 0 },
				size = { { 0, 0.7 }, { 1, 0.45 } },
				accel = { 0, -16, 0 },
			}),
			fling("bubbles", "bubble_gloss", LIME, 6, { 2, 6 }, {
				accel = { 0, 3, 0 },
				life = { 0.5, 0.9 },
				size = { { 0, 0.2 }, { 0.5, 1 }, { 0.85, 1.2 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				lightEmission = 0.3,
			}),
			wave("ring", "ringAcid", nil, 9, { role = "keep", delay = 0.05 }),
		},
	},
	-- hex_mend: Hexcap's teal rune circle turning on the ground, glossy teal bubbles rising, motes
	hex_mend = {
		pieces = {
			wave(
				"rune",
				"rune_circle",
				{ 60, 235, 205 },
				10,
				{ life = { 1, 1 }, rotSpeed = { 90, 90 }, lightEmission = 0.4 }
			),
			fling("bubbles", "bubble_gloss", { 90, 240, 210 }, 10, { 2, 5 }, {
				at = "ground",
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 1.6,
				spread = { 25, 25 },
				accel = { 0, 2, 0 },
				drag = 0.5,
				life = { 0.8, 1.3 },
				size = { { 0, 0.2 }, { 0.4, 0.9 }, { 0.85, 1 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				lightEmission = 0.3,
			}),
			-- (dot_round, not mote_glow: mote_glow's dark square shows on a bright map)
			fling("motes", "dot_round", { 150, 255, 235 }, 8, { 1, 3 }, {
				spread = { 180, 180 },
				accel = { 0, 2, 0 },
				size = { { 0, 0 }, { 0.3, 0.45 }, { 1, 0 } },
				lightEmission = 0.4,
			}),
		},
	},
	-- rune_ward: Ruingut's green-teal rune ring flashing, stone chips, moss bits
	rune_ward = {
		pieces = {
			wave("ring", "rune_ring_outer", { 90, 230, 160 }, 9, { life = { 0.5, 0.5 }, lightEmission = 0.4 }),
			wave("ring2", "ring_double", { 70, 190, 150 }, 6, { delay = 0.06 }),
			fling("chips", "rocks", nil, 8, { 6, 11 }, {
				role = "keep",
				size = { { 0, 0.7 }, { 1, 0.25 } },
				flipbook = ROCKS,
			}),
			fling("moss", "leaves_solid", { 70, 130, 60 }, 6, { 4, 8 }, { flipbook = LEAVES }),
		},
	},
	-- REGULARS (lava)
	-- flare_pop: Wickling's small pop of fire, bits of fire, a few embers
	flare_pop = {
		pieces = {
			pop("pop", "fire_pop_flip", nil, 5, { role = "keep", flipbook = FOUR }),
			fling("bits", "fire_pop_small_flip", nil, 3, { 4, 8 }, {
				role = "keep",
				accel = { 0, 2, 0 },
				size = { { 0, 1.2 }, { 1, 0.5 } },
				flipbook = FOUR,
			}),
			fling("embers", "embers_fly", { { 255, 200, 90 }, { 255, 100, 25 } }, 8, { 4, 9 }, {
				size = { { 0, 0.4 }, { 1, 0 } },
				accel = { 0, 3, 0 },
				lightEmission = 1,
				brightness = 3,
			}),
		},
	},
	-- fireball: Blazegullet's explosion of fire, smoke puffs, a scorch ring, embers
	fireball = {
		pieces = {
			-- (the explosion's frames in three sheets played one after another, unturned so they line up; raised so the
			-- floor does not cut it)
			pop("ball", "explosion_sharp_1", nil, 6, {
				role = "keep",
				offset = { 0, 2, 0 },
				life = { 0.16, 0.16 },
				size = { { 0, 2 }, { 1, 6 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				rotation = { 0, 0 },
				flipbook = SHARP,
			}),
			pop("blast", "explosion_sharp_2", nil, 7, {
				role = "keep",
				offset = { 0, 2, 0 },
				delay = 0.16,
				life = { 0.2, 0.2 },
				size = { { 0, 6 }, { 1, 7 } },
				transparency = { { 0, 0 }, { 1, 0 } },
				rotation = { 0, 0 },
				flipbook = SHARP,
			}),
			pop("cool", "explosion_sharp_3", nil, 7, {
				role = "keep",
				offset = { 0, 2, 0 },
				delay = 0.36,
				life = { 0.3, 0.3 },
				size = { { 0, 7 }, { 1, 7.5 } },
				transparency = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } },
				rotation = { 0, 0 },
				flipbook = SHARP,
			}),
			pop("burst", "fire_burst_flip", nil, 4.5, {
				role = "keep",
				offset = { 0, 1.5, 0 },
				delay = 0.03,
				flipbook = FOUR,
			}),
			fling("smoke", "smoke_puff_solid_flip", { { 70, 60, 60 }, { 110, 95, 90 } }, 5, { 3, 7 }, {
				accel = { 0, 2, 0 },
				drag = 2,
				life = { 0.8, 1.2 },
				size = { { 0, 1.6 }, { 1, 4.5 } },
				transparency = { { 0, 0.3 }, { 0.2, 0.1 }, { 1, 1 } },
				flipbook = FOUR,
			}),
			wave(
				"scorch",
				"ring_smoky",
				{ 60, 40, 35 },
				11,
				{ transparency = { { 0, 0.2 }, { 0.5, 0.35 }, { 1, 1 } } }
			),
			fling("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, 10, { 6, 13 }, {
				size = { { 0, 0.5 }, { 1, 0 } },
				accel = { 0, 3, 0 },
				lightEmission = 1,
				brightness = 3,
			}),
		},
	},
	-- pyre_mend: Pyrekeeper's pale golden flame rising, sparks lifting, a warm ring
	pyre_mend = {
		pieces = {
			rise("flame", "fire_curl_c_flip", { 255, 235, 170 }, 3, 4, 0.8, { flipbook = FOUR }),
			fling("sparks", "spark_dot", { 255, 235, 170 }, 10, { 4, 9 }, {
				spread = { 40, 40 },
				accel = { 0, 5, 0 },
				drag = 1.5,
				size = { { 0, 0.3 }, { 1, 0.05 } },
				lightEmission = 0.8,
			}),
			wave("ring", "ring_soft", { 255, 215, 120 }, 8),
		},
	},
	-- basalt_wall: Basaltback's dark basalt chunks bursting up, a glowing crack ring, dust
	basalt_wall = {
		pieces = {
			fling("rocks", "rocks", { 110, 98, 98 }, 10, { 9, 16 }, {
				spread = { 55, 55 },
				accel = { 0, -22, 0 },
				size = { { 0, 1 }, { 1, 0.4 } },
				flipbook = ROCKS,
			}),
			wave("crack", "crack_glow", { 255, 120, 40 }, 9, { lightEmission = 0.5 }),
			wave("ring", "ring_cracked", { 255, 150, 60 }, 7, { delay = 0.05 }),
			fling("dust", "dust_kick_flip", { 90, 80, 75 }, 4, { 4, 8 }, {
				spread = { 180, 20 },
				accel = { 0, 0, 0 },
				drag = 2,
				size = { { 0, 1.4 }, { 1, 3.6 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.15 }, { 1, 1 } },
				flipbook = FOUR,
			}),
		},
	},
	-- REGULARS (ice)
	-- crystal_burst: an ice wisp's crystal shards bursting, glitter, a frost ring
	crystal_burst = {
		pieces = {
			-- (a deeper blue and a little bigger than the other ice: pale and thin, the flung shards read as glass slivers)
			fling("shards", "shard_crystal", { { 100, 175, 255 }, { 55, 125, 235 } }, 12, { 10, 17 }, {
				size = { { 0, 1.6 }, { 1, 0.5 } },
				accel = { 0, -14, 0 },
				lightEmission = 0.1,
			}),
			fling("glitter", "star_glint_small", { 150, 205, 255 }, 10, { 4, 10 }, {
				spread = { 180, 180 },
				accel = { 0, -2, 0 },
				size = { { 0, 0 }, { 0.3, 0.6 }, { 1, 0 } },
				lightEmission = 0.4,
			}),
			fling("chips", "ice_shards_flip", ICE, 8, { 8, 14 }, {
				flipbook = FOUR,
				accel = { 0, -16, 0 },
				size = { { 0, 1.5 }, { 1, 0.5 } },
				lightEmission = 0.1,
			}),
			wave("ring", "ring_wave", FROST, 9),
		},
	},
	-- frost_mend: Penguin's ring of ice crescents turning on the ground, sparkles and snow crystals rising
	frost_mend = {
		pieces = {
			-- (a solid ring of ice crescents: the snowflake floor circle is black-backed, added, and vanished on the Ice
			-- map's white floor, and the soft spiky ring was too faint to see there)
			wave(
				"frost",
				"ring_crescents",
				{ 80, 160, 250 },
				11,
				{ life = { 1, 1 }, rotSpeed = { 40, 40 }, lightEmission = 0.15 }
			),
			fling("sparkles", "star_twinkle", { 100, 175, 255 }, 12, { 2, 5 }, {
				accel = { 0, 4, 0 },
				drag = 1,
				size = { { 0, 0 }, { 0.3, 0.9 }, { 1, 0 } },
				lightEmission = 0.3,
			}),
			fling("flakes", "snow_crystals_flip", { 110, 180, 255 }, 10, { 2, 4 }, {
				at = "ground",
				shape = "Disc",
				shapeStyle = "Surface",
				radius = 1.8,
				spread = { 25, 25 },
				accel = { 0, 2, 0 },
				drag = 0.6,
				life = { 0.8, 1.3 },
				flipbook = FLAKES,
				size = { { 0, 0.3 }, { 0.3, 0.9 }, { 1, 0.5 } },
				lightEmission = 0.1,
			}),
		},
	},
	-- ice_wall: the golem's ice crystal shards rising round it, a frost ring, mist
	ice_wall = {
		pieces = {
			rise(
				"shards",
				"spikes_cluster",
				{ { 130, 200, 255 }, { 70, 145, 240 } },
				8,
				3.2,
				2.2,
				{ lightEmission = 0.1 }
			),
			wave("ring", "ring_wave", FROST, 9),
			fling("mist", "smoke_puff_solid_flip", FROST_CLOUD, 3, { 1, 3 }, {
				at = "ground",
				accel = { 0, 0, 0 },
				size = { { 0, 1.5 }, { 1, 4 } },
				transparency = { { 0, 0.4 }, { 0.2, 0.2 }, { 1, 1 } },
				flipbook = FOUR,
				lightEmission = 0.1,
			}),
		},
	},
}

return {
	id = "skill.monster_special",
	name = "Monster Special",
	kind = "skill",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = {
		"dungeon",
		"monster",
		"skill",
		"special",
		"per_creature",
		"green",
		"purple",
		"fire",
		"ice",
		"heal",
		"guard",
		"pollen",
		"thorns",
		"shadow",
		"toxic",
		"lava",
		"frost",
	},
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { impact = 0.1, peak = 0.3 },
	pieces = variants.root_snare.pieces,
	variants = variants,
	defaultVariant = "root_snare",
	source = {
		from = "Goo Lineage V2 (2026-11-12): the dungeon monsters' specials",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (acidSplat, acidDrop, ringAcid, burstAcid, spore, burstArcane, ringArcane, moteArcane, groundCrack, ringShock)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
	notes = "Play at the caster's centre (guards, mends, bursts) or at the target's spot (opts.from = the caster), opts.variant = the special's key (Config.Dungeon.Fx.Monsters[id].skills[key].variant); scale by the monster's size. A boss's special has skill.monster_windup of the same variant as its wind-up. The special's blows land as the monster's own hit effect on top. Mossgorge's and Thornmaw's (root_lash, pollen_volley, briar_arc, buried_seed, spine_ring) are played on each ground part the game draws, at the part's scale (scale 1 = a spot about 5 studs across; spine_ring at the ring's centre, scale 1 = an outer radius of 5 with the middle left empty); pollen_volley and buried_seed land from skill.monster_lob. The Mushroom Grove's Duskglob and Veilgullet the same way: murk_ring at the ring's centre (scale 1 = an outer radius of 5, the inner about 1.4 left empty); gloom_flare and veil_spill on each spot (gloom_flare flies in as skill.monster_bolt, veil_spill as skill.monster_lob; veil_spill's pool stays 3 s, then dries); spore_lance on each spot along the lane; mold_drain at the target with opts.from = the caster (its green glow flows back toward the caster). The Ember Lava and Frozen Ice bosses the same way: heat_ring at the ring's centre (scale 1 = an outer radius of 5, the inner about 1.4 left empty); rime_stomp and sleet_crash at the caster's centre (scale 1 = a radius of 5); spark_lob, vent_core on the circle's spot (spark_lob lands from skill.monster_lob); molten_fan, frost_gasp on each spot of the cone; backflash on each spot of the cone behind the caster; hail_rails on each spot of the three lanes; ice_bite at the target; frozen_shell on the caster's model (it follows it, about 6 s, then melts away).",
}
