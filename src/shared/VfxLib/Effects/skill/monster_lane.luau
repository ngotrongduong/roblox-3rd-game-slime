-- Monster Lane: the warning on the ground where a dungeon boss's line or cone special will sweep (Goo Lineage V2,
-- 2026-11-26, boss skills step 2: every special has three phases, its charge, its release and its impact on the slimes).
-- skill.monster_mark marks a circle; this marks a lane from the caster to the end of its reach, held all through the
-- wind-up; the game cancels it softly as the release comes. One variant per map, each in its own colours and its own
-- soft ring, and a `_cone` of each that widens from the caster. Numbers are studs on a 5-stud box: the game plays it at
-- the far end with opts.from = the caster's spot and opts.scale = the lane's width (a cone's far width) / 5.
--
-- The owner, 2026-11-27, on King Goo's cone (it was flat sheets of shards with straight hard sides): "some effects have
-- very sharp corners and edges: fade them out softly at their edges and make the pictures even round shapes". So the
-- lane is drawn ONLY in soft round pictures: overlapping soft discs stretched down its length (four on a line, two on a
-- cone: see CONE_SPANS; a chain of soft
-- ovals, each fading to nothing at its rim, so the path has a soft outline and no straight side or cut end anywhere),
-- brightening one after another from the caster out (a gentle pulse running down the lane). A line also has soft round
-- lights down its middle and soft rings rippling out of them in turn. (A cone has no particles: its pictures are sized
-- by its far width, and a wide cone is shorter than it is wide, so a disc sized to its width would spill behind the
-- caster; the stretched discs follow its real length.)
local HOLD = 4 -- (cancelled as the release comes: no wind-up is longer)
local PERIOD = 1 -- seconds between two pulses of one oval
local RUN = 0.16 -- seconds the pulse takes from one oval to the next

-- (the shares of the lane each oval covers. glow_disc_b's disc fills only about the middle 55% of its square, seen in
-- Studio 2026-11-27: drawn the lane's own size the warning showed half as wide as the ground it hits, a thin wobbly
-- chain. So each oval runs past its share at both ends and is drawn PAD times as wide; what shows of them meets end to
-- end, from just off the caster to the lane's end)
local SPANS = { { -0.06, 0.36 }, { 0.18, 0.6 }, { 0.41, 0.83 }, { 0.62, 1.08 } }
-- (a cone: four ovals stacked down a wide cone, shorter than it is wide, showed as horizontal streaks like blinds and
-- spilled a blob behind the caster, Studio 2026-11-27. So two: a soft egg from the caster to the end, widening as the
-- cone does, and a wide soft oval over its far half filling the far corners)
local CONE_SPANS = { { 0, 1.1 }, { 0.42, 1.12 } }
local PAD = 1.75

-- An oval's see-through over its life: in, then a pulse every PERIOD seconds from `phase`, out at the end.
local function pulse(see, phase)
	local keys = { { 0, 1 }, { 0.05, see } }
	local t = phase
	while t + PERIOD * 0.5 < HOLD * 0.96 do
		local peak = t / HOLD
		if peak > 0.05 then
			table.insert(keys, { peak, math.max(see - 0.22, 0) })
		end
		table.insert(keys, { (t + PERIOD * 0.5) / HOLD, see })
		t += PERIOD
	end
	table.insert(keys, { 0.97, see })
	table.insert(keys, { 1, 1 })
	return keys
end

-- The lane's width (studs at refHeight, 5 = all of it at the far end) at `f` of the way out.
local function widthAt(wide, f)
	return wide[1] + (wide[2] - wide[1]) * f
end

-- One map's lane. `look` = { colors, see, glow, ring = { texture, colors, glow }, light = colors }.
local function lane(look, wide, line)
	local beams = {}
	local spans: { { number } } = if line then SPANS else CONE_SPANS
	for index, span in spans do
		table.insert(beams, {
			name = "oval" .. index,
			texture = "glow_disc_b",
			colors = look.colors,
			along = span,
			from = { 0, 0.1, 0 },
			to = { 0, 0.1, 0 },
			flat = true,
			width = { PAD * widthAt(wide, math.max(span[1], 0)), PAD * widthAt(wide, math.min(span[2], 1)) },
			-- (a cone's oval lies on a trapezoid: enough segments that the picture is not bent along its diagonal)
			segments = 8,
			delay = 0,
			life = HOLD,
			transparency = pulse(look.see, 0.15 + (index - 1) * (if line then RUN else RUN * 2)),
			glow = look.glow,
			zOffset = 0.5 + index * 0.02,
		})
	end
	local pieces = {}
	if line then
		for index, f in { 0.25, 0.5, 0.75 } do
			local wave = 0.2 + (index - 1) * 0.25
			-- a soft round light lying down the middle, swelling with the pulse
			table.insert(pieces, {
				name = "light" .. index,
				texture = "glow_soft_round",
				color = look.light,
				along = f,
				offset = { 0, 0.14, 0 },
				flat = true,
				count = 1,
				life = { HOLD, HOLD },
				size = { { 0, 1.2 }, { 0.06, 2.2 }, { 0.5, 2.5 }, { 1, 2.5 } },
				transparency = pulse(0.35, wave + 0.1),
				lightEmission = look.ring.glow,
				zOffset = 0.62,
			})
			-- a soft ring rippling out of it to the lane's sides, one after another from the caster out
			local bursts = {}
			local t = wave
			while t < HOLD - 0.9 do
				table.insert(bursts, { t, 1 })
				t += PERIOD
			end
			table.insert(pieces, {
				name = "ripple" .. index,
				texture = look.ring.texture,
				color = look.ring.colors,
				along = f,
				offset = { 0, 0.16, 0 },
				flat = true,
				bursts = bursts,
				life = { 0.9, 0.9 },
				size = { { 0, 1.2 }, { 1, 4.7 } },
				transparency = { { 0, 0.6 }, { 0.25, 0.25 }, { 1, 1 } },
				rotation = { 0, 359 },
				lightEmission = look.ring.glow,
				zOffset = 0.66,
			})
		end
	end
	return { pieces = pieces, beams = beams }
end

local LINE = { 5, 5 }
local CONE = { 0.75, 5 }

-- (every picture drawn normal in a deep colour of its own: a glow added on black vanishes on the bright floors, and pale
-- colours on the Ice map's and the Heart's near-white floor. The ovals' `glow` is their LightEmission: any on a pale
-- floor brightens the blue to the floor's own white and the lane vanished, Studio 2026-11-27; 0 there, a little on the
-- mid floors, more only on the dark lava)
local looks = {
	-- the Meadow: a path of amber dust, a soft ring of gold spikes rippling (green would vanish on its green floor)
	meadow = {
		colors = { { 225, 165, 60 }, { 205, 140, 50 } },
		see = 0.4,
		glow = 0.1,
		light = { 255, 215, 90 },
		ring = { texture = "ring_spiky_soft", colors = { 255, 205, 70 }, glow = 0.4 },
	},
	-- the Mushroom Grove: a violet path, teal spore haze rippling
	grove = {
		colors = { { 160, 105, 245 }, { 135, 85, 225 } },
		see = 0.4,
		glow = 0.1,
		light = { 70, 230, 200 },
		ring = { texture = "ring_haze", colors = { 70, 225, 195 }, glow = 0.45 },
	},
	-- Ember Lava: a molten path, orange to red, a fat soft fire ring rippling
	lava = {
		colors = { { 255, 140, 35 }, { 225, 70, 20 } },
		see = 0.35,
		glow = 0.6,
		light = { 255, 215, 100 },
		ring = { texture = "ring_donut", colors = { 255, 165, 50 }, glow = 0.7 },
	},
	-- Frozen Ice: a deep ice-blue path (pale blue vanished on the near-white floor), a double frost ring rippling
	ice = {
		colors = { { 70, 140, 245 }, { 50, 110, 230 } },
		see = 0.3,
		glow = 0,
		light = { 80, 150, 250 },
		ring = { texture = "ring_double", colors = { 55, 120, 240 }, glow = 0.2 },
	},
	-- The Heart's King Goo (royal): a path of royal blue goo, gold lights down its middle, a soft gold ring rippling (a
	-- deep blue and a warm gold: neither vanishes on the pale floor)
	royal = {
		colors = { { 50, 90, 225 }, { 40, 75, 210 } },
		see = 0.3,
		glow = 0,
		light = { 245, 185, 50 },
		ring = { texture = "ring_soft", colors = { 240, 175, 40 }, glow = 0.3 },
	},
}

local variants = {}
for map, look in looks do
	variants[map] = lane(look, LINE, true)
	variants[map .. "_cone"] = lane(look, CONE, false)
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
		"soft",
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
		from = "Goo Lineage V2 (2026-11-26, soft and round since 2026-11-27): the dungeon bosses' line and cone warnings",
		art = "the library's soft pictures (glow_disc_b, glow_soft_round, ring_soft, ring_spiky_soft, ring_haze, ring_donut, ring_double)",
		licence = "free Creator Store pictures already in the library",
	},
	notes = "Play at the far end of the lane with opts.from = the caster's spot, opts.variant = the map (meadow, grove, lava, ice, royal; <map>_cone for a cone), opts.scale = the lane's width (a cone's far width) / 5 and opts.size = the box standing on the floor there; it holds up to 4 s, cancel it softly (VfxLib.cancel) as the release comes. Only soft round pictures (the owner, 2026-11-27): no straight side, no cut end.",
}
