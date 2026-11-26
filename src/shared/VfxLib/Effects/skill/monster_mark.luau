-- Monster Mark: the warning on the ground where a dungeon boss's or mini-boss's special will come down (Goo Lineage V2,
-- 2026-11-12, the owner: fights as dramatic as Genshin Impact's), one variant per map, each with its own pictures and
-- motion. It shows all through the wind-up (about 1.2 s): a seal opening and turning, rings closing in on the spot,
-- bits of the map's element lifting off it; the game cancels it softly as the release comes down. Numbers are studs on
-- a 5-stud box: the game plays it on the target's spot, or twice as wide round the caster for a special that bursts
-- there. Each in a colour its own floor does not swallow (the Meadow's floor is green, the Ice map's near-white).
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
local FLAKES = { layout = "Grid4x4", mode = "Loop", fps = { 1, 2 }, random = true }

-- The seal: one flat picture on the spot opening to `width` studs and turning, held until the release.
local function seal(name, texture, color, width, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, 0.12, 0 },
		flat = true,
		count = 1,
		life = { 1.5, 1.5 },
		size = { { 0, width * 0.55 }, { 0.12, width }, { 1, width } },
		transparency = { { 0, 1 }, { 0.1, 0.3 }, { 0.75, 0.1 }, { 1, 0.1 } },
		rotSpeed = { 30, 30 },
		zOffset = 0.5,
	}, over)
end

-- Rings closing in on the spot, one after the other, the last as the wind-up ends.
local function closing(name, texture, color, width, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		offset = { 0, 0.15, 0 },
		flat = true,
		bursts = { { 0.05, 1 }, { 0.45, 1 }, { 0.8, 1 } },
		life = { 0.42, 0.42 },
		size = { { 0, width * 1.15 }, { 1, width * 0.25 } },
		transparency = { { 0, 0.7 }, { 0.3, 0.1 }, { 0.85, 0.2 }, { 1, 1 } },
		zOffset = 0.6,
	}, over)
end

-- Bits lifting off the spot's ground, more and more. Kept within about 2 studs of it: the budget shrinks a big boss's
-- bursts to about half but never the spot they are born on, so a wider spread stood them far behind the boss.
local function lifting(name, texture, color, radius, over)
	return with({
		name = name,
		texture = texture,
		color = color,
		at = "ground",
		shape = "Disc",
		shapeStyle = "Surface",
		radius = radius,
		direction = "Top",
		life = { 0.6, 0.9 },
		size = { { 0, 0.3 }, { 0.3, 0.8 }, { 1, 0.3 } },
		transparency = { { 0, 0.5 }, { 0.2, 0 }, { 0.8, 0.15 }, { 1, 1 } },
		speed = { 2, 4 },
		spread = { 15, 15 },
		stream = { from = 0.05, to = 1.2, rate = { 4, 14 }, ease = "in" },
	}, over)
end

-- A flat beam lying on the spot's ground, square, `side` studs (at refHeight) a side, its picture stretched over it.
local MARK_LIFE = 1.5 -- (the game plays a mark again every markers.full seconds: each lasts a little longer)
local function flatSquare(name, texture, color, side, transparency, zOffset)
	return {
		zOffset = zOffset,
		name = name,
		texture = texture,
		colors = color,
		along = 1,
		from = { -side / 2, 0.12, 0 },
		to = { side / 2, 0.12, 0 },
		flat = true,
		width = { side, side },
		segments = 4,
		delay = 0,
		life = MARK_LIFE,
		transparency = transparency,
		glow = 0,
	}
end

-- The circle's soft disc: glow_disc_b's disc fills about the middle 55% of its square (seen in Studio 2026-11-27), so the
-- square is drawn wide enough that what shows ends on the circle's edge (10 studs across on the 5-stud box).
local function disc(name, color, see, zOffset, glow)
	local beam = flatSquare(name, "glow_disc_b", color, 10 * 1.9, { { 0, 1 }, { 0.08, see }, { 1, see } }, zOffset)
	beam.glow = glow or 0
	return beam
end

-- The circle's soft edge, pulsing: ring_soft's soft band lies a little inside its square's edge, so the square is drawn
-- a tenth wider than the circle (its middle then on the edge, checked against marks on the floor in Studio).
local function edge(name, color, see, zOffset)
	return flatSquare(name, "ring_soft", color, 11.4, {
		{ 0, 1 },
		{ 0.08, see },
		{ 0.4, see + 0.35 },
		{ 0.8, see },
		{ 1, see },
	}, zOffset)
end

local variants = {
	-- THE FOUR NEW REGULARS (2026-11-22): a circle 10 studs across on a 5-stud box, the game scales it to the studs the
	-- special reaches (Config.Dungeon.Fx `reach`); each in its creature's colours, never its map's boss mark
	-- bristle_divide (Bristlegoop's split, under itself): a ring of thorns in soil brown, rough rings closing, thorns lifting
	bristle_divide = {
		pieces = {
			seal("seal", "ring_thorned", { 105, 70, 38 }, 10, { lightEmission = 0.1 }),
			closing("rings", "ring_rough", { 150, 105, 55 }, 10),
			lifting("thorns", "spikes_up", { { 110, 70, 40 }, { 70, 45, 30 } }, 2, {
				orientation = "FacingCameraWorldUp",
				speed = { 1, 2 },
				size = { { 0, 0.3 }, { 0.3, 1 }, { 1, 0.4 } },
			}),
		},
	},
	-- spore_burst_rush (Sporepop's burst, under its target): a lime bubble ring, violet rings closing, spores and glossy
	-- teal bubbles lifting
	spore_burst_rush = {
		pieces = {
			seal("seal", "ring_bubble", { 120, 235, 110 }, 10, { lightEmission = 0.3 }),
			closing("rings", "ring_double", { 175, 110, 245 }, 10, { lightEmission = 0.3 }),
			lifting("spores", "spore", nil, 2.2, { role = "keep", size = { { 0, 0.3 }, { 0.3, 0.9 }, { 1, 0.3 } } }),
			lifting("bubbles", "bubble_gloss", { 90, 225, 205 }, 2.4, {
				accel = { 0, 1.5, 0 },
				transparency = { { 0, 0 }, { 1, 0.1 } },
				size = { { 0, 0.2 }, { 0.5, 0.8 }, { 1, 0 } },
			}),
		},
	},
	-- cinder_rush (Cindergob's burst, under its target): a fringed ring of fire, a white-hot crack web inside it, embers
	-- lifting
	cinder_rush = {
		pieces = {
			seal("ring", "ring_fringed", { 255, 120, 30 }, 10, { lightEmission = 0.5, rotSpeed = { -40, -40 } }),
			seal(
				"cracks",
				"crack_web",
				{ 255, 205, 70 },
				6,
				{ rotSpeed = { 0, 0 }, rotation = { 0, 359 }, lightEmission = 0.6 }
			),
			lifting("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, 2.2, {
				accel = { 0, 3, 0 },
				size = { { 0, 0.5 }, { 1, 0 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.05, to = 1.2, rate = { 6, 22 }, ease = "in" },
			}),
		},
	},
	-- ice_slick (Sleetgrip's slick, under its target): a deep blue cracked ring, wave rings closing, snow lifting
	ice_slick = {
		pieces = {
			seal("slick", "ring_cracked", { 50, 120, 235 }, 10, { rotSpeed = { 0, 0 }, lightEmission = 0 }),
			closing("rings", "ring_wave", { 80, 155, 250 }, 10, { lightEmission = 0.1 }),
			lifting("flakes", "snow_crystals_flip", { 100, 170, 255 }, 2, {
				accel = { 0, 1, 0 },
				flipbook = FLAKES,
				lightEmission = 0.1,
			}),
		},
	},
	-- the Meadow (Rotbloom, Bramblehorn): a thorned seal of amber and gold, gold spiky rings closing, leaves and pollen
	-- lifting (green would vanish on the green floor, and brown read as its shadow)
	meadow = {
		-- (each map's soft edge beam draws the circle at its true size: a boss's circle reaches 13 to 19 studs and its
		-- particles are held to 20 studs across, so the seal alone showed about half the ground it hits, 2026-11-27)
		beams = { edge("edge", { 235, 170, 50 }, 0) },
		pieces = {
			seal("seal", "ring_thorned", { 230, 165, 50 }, 9, { lightEmission = 0.25 }),
			closing("rings", "ring_spiky", { 255, 215, 70 }, 9, { lightEmission = 0.35 }),
			lifting("leaves", "leaves_solid", { { 200, 150, 60 }, { 230, 200, 80 } }, 2, {
				speed = { 1, 2 },
				accel = { 0, 0.5, 0 },
				rotation = { 0, 359 },
				rotSpeed = { -160, 160 },
				size = { { 0, 0.3 }, { 0.3, 0.6 }, { 1, 0.3 } },
				flipbook = LEAVES,
			}),
			lifting("pollen", "dot_round", { 255, 215, 60 }, 1.8, {
				accel = { 0, 2, 0 },
				size = { { 0, 0 }, { 0.3, 0.35 }, { 1, 0 } },
				lightEmission = 0.4,
				stream = { from = 0.2, to = 1.2, rate = { 4, 16 }, ease = "in" },
			}),
		},
	},
	-- the Mushroom Grove (Sporegorge, Hollowheart): a violet rune seal, a teal split ring turning the other way inside
	-- it, the owner's spores lifting
	grove = {
		beams = { edge("edge", { 165, 100, 240 }, 0) },
		pieces = {
			seal("seal", "rune_circle_violet", { 160, 95, 235 }, 9, { lightEmission = 0.3 }),
			seal("inner", "ring_split", { 60, 225, 195 }, 5.5, {
				offset = { 0, 0.18, 0 },
				rotSpeed = { -90, -90 },
				lightEmission = 0.35,
				zOffset = 0.7,
			}),
			closing("rings", "ring_crisp", { 175, 110, 245 }, 9, { lightEmission = 0.3 }),
			lifting("spores", "spore", nil, 1.9, { role = "keep", size = { { 0, 0.3 }, { 0.3, 0.9 }, { 1, 0.3 } } }),
		},
	},
	-- Ember Lava (Magmaw, Calderos): a web of cracks splitting open and glowing, fat fire rings closing, embers lifting
	lava = {
		beams = { edge("edge", { 255, 125, 35 }, 0) },
		pieces = {
			seal("cracks", "crack_web", { 255, 105, 30 }, 9, {
				size = { { 0, 2 }, { 0.6, 8 }, { 1, 9.5 } },
				rotSpeed = { 0, 0 },
				rotation = { 0, 359 },
				lightEmission = 0.5,
			}),
			closing("rings", "ring_fat_flip", { 255, 150, 50 }, 9, { flipbook = FOUR, lightEmission = 0.5 }),
			lifting("embers", "embers_fly", { { 255, 210, 100 }, { 255, 110, 30 } }, 2, {
				accel = { 0, 3, 0 },
				size = { { 0, 0.5 }, { 1, 0 } },
				lightEmission = 1,
				brightness = 3,
				stream = { from = 0.05, to = 1.2, rate = { 6, 22 }, ease = "in" },
			}),
		},
	},
	-- The Heart's King Goo and his court (royal, 2026-11-27): a soft disc of royal blue goo filling the circle, a soft gold
	-- edge pulsing on its rim, small gold glints lifting (a deep blue and a warm gold: neither vanishes on the pale floor).
	-- (The disc and the edge are flat BEAMS lying on the spot's ground (`along = 1`), not particles: a particle is held to
	-- the budget's 20 studs, so Goo Tide's warning, a 52-stud circle, showed 20 studs wide and the Crown Nova's 200-stud
	-- field the same, the slimes in the outer ground never warned, Studio 2026-11-27. A beam is drawn at any size.)
	royal = {
		pieces = {
			lifting("glints", "star_glint_small", { 255, 205, 70 }, 4.4, {
				size = { { 0, 0.15 }, { 0.3, 0.45 }, { 1, 0.1 } },
				lightEmission = 0.7,
			}),
		},
		beams = { disc("goo", { 40, 75, 215 }, 0.35), edge("edge", { 235, 170, 40 }, 0.1) },
	},
	-- The Crown Nova's two marks (the game plays them for a ground that covers the whole field and spares the ones close
	-- to the boss): `royal_safe` a clear gold edge with a faint gold light on the safe ground inside it, `royal_field` only a
	-- faint royal blue wash over the whole field
	royal_safe = {
		pieces = {},
		-- (drawn toward the camera, over the field's wash: the two lie on the same floor, the safe ground showed through
		-- it barely; a gold disc over the blue wash came out a muddy brown, so the safe ground is a warm light, lit (its
		-- glow brightens it, the one place a glow on this floor is wanted), Studio 2026-11-27)
		beams = { disc("floor", { 255, 235, 160 }, 0.35, 1, 0.7), edge("edge", { 240, 165, 30 }, 0, 1.2) },
	},
	royal_field = {
		pieces = {},
		-- (its lift grows with its scale like every number here: at the field's scale of 20 the wash floated 2.4 studs up
		-- and covered the safe ground's marks from above, Studio 2026-11-27. So it lies a twentieth as high, on the floor)
		beams = {
			with(disc("wash", { 40, 75, 215 }, 0.65), { from = { -9.5, 0.006, 0 }, to = { 9.5, 0.006, 0 } }),
		},
	},
	-- Frozen Ice (Rimetusk, Frostmaw): frost cracking out from the spot in a deep ice blue, crisp blue rings closing,
	-- snow crystals lifting (pale blue vanished on the near-white floor)
	ice = {
		beams = { edge("edge", { 55, 120, 235 }, 0) },
		pieces = {
			seal("frost", "crack_star", { 60, 130, 235 }, 9, {
				size = { { 0, 2.5 }, { 0.7, 8.5 }, { 1, 9.5 } },
				rotSpeed = { 0, 0 },
				rotation = { 0, 359 },
				lightEmission = 0.1,
			}),
			closing("rings", "ring_neon", { 80, 155, 250 }, 9, { lightEmission = 0.15 }),
			lifting("flakes", "snow_crystals_flip", { 100, 170, 255 }, 1.9, {
				accel = { 0, 1, 0 },
				size = { { 0, 0.3 }, { 0.3, 0.8 }, { 1, 0.4 } },
				flipbook = FLAKES,
				lightEmission = 0.1,
			}),
		},
	},
}

return {
	id = "skill.monster_mark",
	name = "Monster Mark",
	kind = "skill",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = { "dungeon", "monster", "boss", "telegraph", "warning", "ground", "green", "purple", "fire", "ice" },
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { full = 1.2 },
	pieces = variants.meadow.pieces,
	variants = variants,
	defaultVariant = "meadow",
	source = {
		from = "Goo Lineage V2 (2026-11-12): the dungeon bosses' warnings",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (spore)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
	notes = "Play at the spot a boss's special will come down as its wind-up starts (opts.variant = the map: meadow, grove, lava, ice; opts.size = the box standing on the floor there), twice as wide round the caster for a special that bursts round itself; cancel it softly (VfxLib.cancel) as the release comes down. Holds about 1.2 s.",
}
