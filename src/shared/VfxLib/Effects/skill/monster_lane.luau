-- Monster Lane: the warning on the ground where a dungeon boss's line or cone special will sweep (Goo Lineage V2,
-- 2026-11-26, boss skills step 2: every special has three phases, its charge, its release and its impact on the slimes).
-- skill.monster_mark marks a circle; this marks a lane from the caster to the end of its reach: a wide see-through band
-- of the map's ground cracking open, and a bright crack running out down its middle, held all through the wind-up; the
-- game cancels it softly as the release comes. One variant per map, each its own pictures and colours, and a `_cone`
-- of each that widens from the caster. Numbers are studs on a 5-stud box: the game plays it at the far end with
-- opts.from = the caster's spot and opts.scale = the lane's width (a cone's far width) / 5.
local HOLD = 4 -- (cancelled as the release comes: no wind-up is longer)

local function with(base, over)
	local out = table.clone(base)
	for key, value in over do
		out[key] = value
	end
	return out
end

-- One map's lane: its `band` over the whole lane, its `edge` along both sides, its `core` crack running out down the
-- middle. `wide` = { atFrom, atTo } of the lane (5 = the whole lane at the far end).
local function lane(look, wide)
	local narrow = { wide[1] * 0.32, wide[2] * 0.32 }
	local beams = {}
	if look.band then
		table.insert(
			beams,
			with(look.band, {
				name = "band",
				along = { 0, 1 },
				from = { 0, 0.1, 0 },
				to = { 0, 0.1, 0 },
				flat = true,
				width = wide,
				delay = 0,
				life = HOLD,
				transparency = { { 0, 1 }, { 0.06, look.see or 0.45 }, { 0.97, look.see or 0.4 }, { 1, 1 } },
				edge = { 0.25, 0 },
				zOffset = 0.5,
			})
		)
	end
	if look.edge then
		-- (its sides drawn out from the caster: on a bright floor the shape is read by its edges)
		for _, side in { -1, 1 } do
			table.insert(
				beams,
				with(look.edge, {
					name = if side < 0 then "edgeLeft" else "edgeRight",
					along = { 0, 1 },
					from = { side * wide[1] / 2, 0.12, 0 },
					to = { side * wide[2] / 2, 0.12, 0 },
					flat = true,
					width = { 0.9, 0.9 },
					delay = 0,
					life = HOLD,
					transparency = { { 0, 1 }, { 0.06, 0.05 }, { 0.97, 0.05 }, { 1, 1 } },
					zOffset = 0.55,
				})
			)
		end
	end
	local core = look.core
	-- (the crack runs out from the caster in two lengths, the second as the first has reached halfway; one length with
	-- edges, to keep within the mid tier's beams)
	local spans = if look.edge then { { 0, 1 } } else { { 0, 0.5 }, { 0.5, 1 } }
	for index, span in spans do
		table.insert(
			beams,
			with(core, {
				name = "crack" .. index,
				along = span,
				from = { 0, 0.15, 0 },
				to = { 0, 0.15, 0 },
				flat = true,
				width = {
					narrow[1] + (narrow[2] - narrow[1]) * span[1],
					narrow[1] + (narrow[2] - narrow[1]) * span[2],
				},
				delay = 0.12 + (index - 1) * 0.3,
				life = HOLD - 0.12 - (index - 1) * 0.3,
				transparency = { { 0, 1 }, { 0.05, 0.05 }, { 0.97, 0.05 }, { 1, 1 } },
				zOffset = 0.6,
			})
		)
	end
	return { pieces = {}, beams = beams }
end

local LINE = { 5, 5 }
local CONE = { 0.75, 5 }

-- (pictures on black are added: they vanish on a bright floor, so the Meadow's and the Ice's lanes are drawn in
-- pictures laid over the ground, seen in Studio 2026-11-26)
local looks = {
	-- the Meadow: a band of amber dust, amber bramble vines along both sides, a gold crack running out (green would
	-- vanish on its green floor)
	meadow = {
		band = { texture = "cg_smoke_ribbon", colors = { { 235, 180, 70 }, { 205, 140, 50 } }, length = 8, glow = 0.3 },
		see = 0.35,
		edge = {
			texture = "goo_snare_vine_strip",
			colors = { { 225, 160, 55 }, { 180, 115, 40 } },
			length = 4,
			glow = 0.4,
		},
		core = { texture = "cg_beam_crack", colors = { { 255, 225, 110 }, { 255, 190, 60 } }, length = 4, glow = 1.6 },
	},
	-- the Mushroom Grove: a sheath of violet shards round the lane, teal spore-light flowing out down its middle
	grove = {
		band = { texture = "cg_beam_shards", colors = { { 175, 120, 255 } }, length = 6, glow = 0.4 },
		core = {
			texture = "arcane_band",
			colors = { { 70, 230, 200 }, { 150, 110, 255 } },
			length = 5,
			speed = 3,
			glow = 1.4,
		},
	},
	-- Ember Lava: the ground splitting in its own lava colours, a white-hot lava crack running out
	lava = {
		band = { texture = "cg_lava_crack", role = "keep", length = 7, glow = 0.5 },
		core = { texture = "cg_lava_crack", role = "keep", length = 4, glow = 2 },
	},
	-- Frozen Ice: a sheath of deep ice-blue shards (pale blue vanished on the near-white floor), blue energy running out
	ice = {
		band = { texture = "cg_beam_shards", colors = { { 70, 140, 245 } }, length = 6, glow = 0.3 },
		see = 0.2,
		core = {
			texture = "goo_arcane_wisp_strip_clear",
			colors = { { 80, 150, 250 }, { 50, 110, 230 } },
			length = 5,
			speed = 3,
			glow = 0.6,
		},
	},
	-- The Heart's King Goo (royal): a sheath of royal blue crystal shards with gold light running out down its middle (a
	-- deep blue and a warm gold: neither vanishes on the Ice map's pale floor)
	royal = {
		band = { texture = "cg_beam_shards", colors = { { 45, 85, 220 } }, length = 6, glow = 0.3 },
		see = 0.25,
		edge = { texture = "cg_beam_crack", colors = { { 235, 170, 40 }, { 205, 140, 30 } }, length = 4, glow = 0.5 },
		core = {
			texture = "goo_arcane_wisp_strip_clear",
			colors = { { 255, 200, 60 }, { 240, 160, 40 } },
			length = 5,
			speed = 3,
			glow = 0.7,
		},
	},
}

local variants = {}
for map, look in looks do
	variants[map] = lane(look, LINE)
	variants[map .. "_cone"] = lane(look, CONE)
end

return {
	id = "skill.monster_lane",
	name = "Monster Lane",
	kind = "skill",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = {
		"dungeon",
		"monster",
		"boss",
		"telegraph",
		"warning",
		"ground",
		"line",
		"cone",
		"green",
		"purple",
		"fire",
		"ice",
	},
	blend = "normal",
	palette = {},
	tintable = false,
	markers = {},
	pieces = variants.meadow.pieces,
	beams = variants.meadow.beams,
	variants = variants,
	defaultVariant = "meadow",
	source = {
		from = "Goo Lineage V2 (2026-11-26): the dungeon bosses' line and cone warnings",
		art = "the library's pictures (cg_smoke_ribbon, goo_snare_vine_strip, cg_beam_crack, cg_beam_shards, arcane_band, cg_lava_crack, goo_arcane_wisp_strip_clear)",
		licence = "ChatGPT pictures drawn for the library, owned by the owner",
	},
	notes = "Play at the far end of the lane with opts.from = the caster's spot, opts.variant = the map (meadow, grove, lava, ice; <map>_cone for a cone), opts.scale = the lane's width (a cone's far width) / 5 and opts.size = the box standing on the floor there; it holds up to 4 s, cancel it softly (VfxLib.cancel) as the release comes.",
}
