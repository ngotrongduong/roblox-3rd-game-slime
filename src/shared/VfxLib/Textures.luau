-- Every picture an effect of the library may wear, by KEY. An effect names keys, never ids, so that a game whose
-- creator account holds its own uploads can swap them in one place (`VfxLib.setup{ textures = { key = id } }`).
--
-- An entry:
--   id     the asset id (a number) as uploaded under the owner's account (Mue_you), or an engine path ("rbxasset://...")
--   owner  the owner's own art (Goo Lineage's battle pictures, its icons): never recoloured, never redrawn; an effect may
--          tint it only where `tint` says the game it came from does so
--   tint   (owner art) the source game tints this one (a silver star that is every glint): a role colour may be laid on it
--   black  drawn on a BLACK background, not a transparent one: it must be drawn additive (LightEmission 1, dimmed by its
--          Brightness instead), or the black shows as a dark square round every particle (Egg Heist, the owner saw it round
--          the auras, 2026-10-19; measured on all 335 pack textures: more than 30% of the pixels opaque black). Never in an
--          ImageLabel or a Decal, which cannot add.
--   clear  a see-through shell's picture (tools/clear_paint.py): a paint whose dark is a real alpha and whose top third
--          is clear, worn on a shell's MeshPart (an aura's `dome`, a statue's `clear`); a MeshPart shows a picture's
--          alpha only while it is itself a hair see-through (lesson 338)
--   from   where it came from (the licence is in textures/LICENCES.md)
--
-- Asset privacy: images stay Open Use while the creator's Asset Privacy is off, so any experience can use these ids.
-- If it is ever turned on, grant each experience or re-upload from textures/src and pass the new ids to setup.
local Textures = {}

local ENGINE = "engine (Roblox's own content folder)"
local GL_BATTLE = "Goo Lineage: the owner's battle art (reference/goo-lineage-web/assets/battlefx-*.png)"
local GL_ICON = "Goo Lineage: the owner's icons (Config.Ui.Icons)"
local EH_PACK = "Egg Heist assets/Vfx: a free Creator Store pack in the owner's inventory, rebuilt without scripts"
local FLOOR_ART = "ChatGPT picture drawn for the owner's library (textures/floor/)"
local WING_ART = "ChatGPT picture drawn for the owner's library (textures/wings/)"
local SKILL_ART = "ChatGPT picture drawn for the owner's library (textures/fx/, textures/wings/)"
local EC_ART = "rendered for the owner's library by EffectCraft from a recipe (textures/fx/, tools/effectcraft/)"
local SLIME_WING_ART =
	"ChatGPT picture drawn for the owner's library in the style of the owner's Goo Lineage slime art (textures/wings/)"

Textures.Images = {
	-- Roblox's own particles: always there, no upload
	engine_sparkle = { id = "rbxasset://textures/particles/sparkles_main.dds", from = ENGINE },
	engine_smoke = { id = "rbxasset://textures/particles/smoke_main.dds", from = ENGINE },

	-- Goo Lineage: the owner's battle art, uploaded 2026-11-03 (Config.Zombies.View.Fx.Textures)
	burstShock = { id = 133346055977942, owner = true, from = GL_BATTLE },
	moteShock = { id = 138447116339479, owner = true, from = GL_BATTLE },
	slashArc = { id = 95547681540742, owner = true, from = GL_BATTLE },
	sparkStar = { id = 106004463491821, owner = true, tint = true, from = GL_BATTLE }, -- silver: tinted in the hatch reveal
	holyHit = { id = 123273947779821, owner = true, from = GL_BATTLE },
	shockwave = { id = 94188471939456, owner = true, tint = true, from = GL_BATTLE }, -- the Material reveal tints it
	ring = { id = 91239577409299, owner = true, from = GL_BATTLE },
	ringShock = { id = 113076278171097, owner = true, from = GL_BATTLE },
	groundCrack = { id = 77360860823212, owner = true, from = GL_BATTLE },
	biteMarks = { id = 114773166164920, owner = true, from = GL_BATTLE },
	clawMarks = { id = 103284846741774, owner = true, from = GL_BATTLE },
	gooBlob = { id = 82520552927313, owner = true, from = GL_BATTLE },
	acidSplat = { id = 108936202345260, owner = true, from = GL_BATTLE },
	acidDrop = { id = 135178961338375, owner = true, from = GL_BATTLE },
	ringAcid = { id = 117408949400540, owner = true, from = GL_BATTLE },
	burstAcid = { id = 76291902623074, owner = true, from = GL_BATTLE },
	spore = { id = 76735351216148, owner = true, from = GL_BATTLE },
	burstArcane = { id = 75506448951291, owner = true, from = GL_BATTLE },
	ringArcane = { id = 70489654789239, owner = true, from = GL_BATTLE },
	moteArcane = { id = 118302010408844, owner = true, from = GL_BATTLE },
	healCross = { id = 110992077814805, owner = true, from = GL_BATTLE },
	-- (uploaded 2026-11-07 for the Secret slimes' wings, 256 px: textures/goo/)
	honey_drop = { id = 120943377828614, owner = true, from = GL_BATTLE }, -- battlefx-honey-drop.png
	rain_streak = { id = 118937264670762, owner = true, from = GL_BATTLE }, -- fx-rain-streak.png

	-- Goo Lineage: the owner's icons, drawn as particles untinted (the stat buffs, coins)
	icon_attack = { id = 99675585132127, owner = true, from = GL_ICON }, -- equip-sword.png
	icon_defence = { id = 74089620499791, owner = true, from = GL_ICON }, -- equip-shield.png
	icon_speed = { id = 96175650939419, owner = true, from = GL_ICON }, -- stat-speed.png (the bolt)
	icon_hp = { id = 113610467784918, owner = true, from = GL_ICON }, -- stat-hp.png (the heart)
	icon_coins = { id = 127025864156501, owner = true, from = GL_ICON }, -- mat-coins.png

	-- Egg Heist: ChatGPT's four snowflakes on black (Art.Images.fx_snowflakes), a 2 x 2 sheet
	fx_snowflakes = { id = 131500085377698, black = true, from = "Egg Heist: ChatGPT picture for the owner (Art)" },

	-- Egg Heist: the pictures of the trail bands (TrailLooks.STREAKS) and of its code-made particles (TrailLooks.TEXTURES)
	streak_mist = { id = 10365550877, black = true, from = EH_PACK .. " (Beams/Wind-01)" },
	streak_wisp = { id = 9541055154, black = true, from = EH_PACK .. " (Beams/Wind-01)" },
	streak_slash = { id = 15412407507, from = EH_PACK .. " (v_Model, its Trail)" },
	streak_crackle = { id = 12781800668, black = true, from = EH_PACK .. " (Auras/RNG-Aura-02)" },
	star4_drift = { id = 17087151546, from = EH_PACK .. " (Auras/RNG-Aura-02 Stars)" }, -- tiny 4-point stars
	fire_flipbook = { id = 16676455805, from = EH_PACK .. " (Auras/Fire-Aura-01, 4 x 4)" },
	smoke_soft = { id = 14595543880, from = EH_PACK .. " (Beams/Wind-01 Smoke1)" },

	-- The auras' floor art: ChatGPT's white glyph circles on black, drawn for the library 2026-11-07, one aura each
	-- (textures/floor/, tools/chatgpt/prepare_floor.py)
	floor_storm = { id = 76619451767562, black = true, from = FLOOR_ART }, -- lightning spokes, a crackling core
	floor_hellfire = { id = 94276349588941, black = true, from = FLOOR_ART }, -- flame tongues, horns, thorns
	floor_seraph = { id = 132509246080722, black = true, from = FLOOR_ART }, -- feather wreath, light rays, a starburst
	floor_frost = { id = 121052874628549, black = true, from = FLOOR_ART }, -- snowflake-crystal branches, a gem
	floor_sun = { id = 76293245597333, black = true, from = FLOOR_ART }, -- a corona of rays, sun discs, an eclipse
	floor_starfall = { id = 114926455086315, black = true, from = FLOOR_ART }, -- constellations, shooting stars, a star
	floor_inferno = { id = 98515243197047, black = true, from = FLOOR_ART }, -- a wheel of flame tongues, a fire sun
	floor_snow = { id = 105554355486394, black = true, from = FLOOR_ART }, -- a ring of snowflakes, wind curls
	floor_circuit = { id = 120509457131906, black = true, from = FLOOR_ART }, -- circuit traces, chips, a hex core
	floor_virus = { id = 80822659219182, black = true, from = FLOOR_ART }, -- hazard stripes, glitch blocks, germs
	floor_tide = { id = 128388524086939, black = true, from = FLOOR_ART }, -- curling waves, bubbles, a moon on ripples
	floor_gale = { id = 132718339327816, black = true, from = FLOOR_ART }, -- a whirlwind of streaks, leaves, clouds
	floor_sakura = { id = 134241700739354, black = true, from = FLOOR_ART }, -- a blossom wreath, drifting petals
	floor_nebula = { id = 101265158793025, black = true, from = FLOOR_ART }, -- a spiral galaxy, planets on an orbit
	floor_lunar = { id = 95823952979831, black = true, from = FLOOR_ART }, -- the moon's phases round a full moon
	floor_blood = { id = 107702465855979, black = true, from = FLOOR_ART }, -- bats, thorny roses, a bat across the moon
	floor_twilight = { id = 133180891691429, black = true, from = FLOOR_ART }, -- a fan of feathers, a moon facing a sun
	floor_aether = { id = 83019393544766, black = true, from = FLOOR_ART }, -- two hexagons, crystals, an orb
	floor_thunder = { id = 121808573489571, black = true, from = FLOOR_ART }, -- broken arc rings, sparks, a plasma ball
	floor_halo = { id = 91727967534464, black = true, from = FLOOR_ART }, -- a colonnade of light, rays, halo rings
	floor_nova = { id = 90581117069694, black = true, from = FLOOR_ART }, -- a supernova burst, rays, debris shards
	floor_prism = { id = 94709845938286, black = true, from = FLOOR_ART }, -- crystal prisms round a cut gem
	floor_atom = { id = 81850143878415, black = true, from = FLOOR_ART }, -- three electron orbits round a nucleus
	floor_violet = { id = 115144287571199, black = true, from = FLOOR_ART }, -- a spiral of iris petals, a blossom core

	-- The wings' pictures: ChatGPT's single RIGHT wing seen from behind, its root at the middle of the left edge, drawn
	-- for the library 2026-11-07, one wing effect each; stored TRANSPOSED for a flat Beam from root to tip
	-- (textures/wings/, tools/chatgpt/prepare_wing.py)
	wing_angel = { id = 72802240052539, black = true, from = WING_ART }, -- soft layered white feathers
	wing_seraph = { id = 134983143037017, black = true, from = WING_ART }, -- three tiers of long feathers, sparkles
	wing_phoenix = { id = 75723738134859, black = true, from = WING_ART }, -- feathers of curling flame tongues
	wing_frost = { id = 103260704184342, black = true, from = WING_ART }, -- ice shards and icicles, frost ferns
	wing_thunder = { id = 122324117391444, black = true, from = WING_ART }, -- branching lightning in a feather shape
	wing_fairy = { id = 88061897490534, black = true, from = WING_ART }, -- two veined see-through lobes
	wing_cherub = { id = 71385652161579, black = true, from = WING_ART }, -- a plump baby wing of 4 round feathers
	wing_ember = { id = 120112973298487, black = true, from = WING_ART }, -- a chubby wing of round flame licks
	wing_gem = { id = 130138188813664, black = true, from = WING_ART }, -- 3 faceted crystal gems, a star glint
	wing_spark = { id = 79281741924131, black = true, from = WING_ART }, -- 3 chunky zigzag bolts from a bright root
	-- (keyed from magenta, greyscale with alpha: solid wings drawn over the scene, not added)
	wing_bat = { id = 140315061588972, from = WING_ART }, -- finger bones, a scalloped leathery membrane, a claw
	-- (wing_bat cut at its wrist for the keyed rig, the seam slanting between its first two fingers:
	-- tools/chatgpt/split_wing.py wing_bat 0.45 0.37 0.04)
	wing_bat_arm = { id = 118473491842562, from = WING_ART }, -- the arm, the first finger, the inner membrane
	wing_bat_hand = { id = 95523101307312, from = WING_ART }, -- the wrist, the thumb claw, three fingers
	wing_leaf = { id = 117437671760662, from = WING_ART }, -- six long veined leaves fanning from the root
	wing_imp = { id = 101807439220681, from = WING_ART }, -- a chubby bat wing, 2 rounded bones, 2 scallops
	wing_imp_arm = { id = 100723044146049, from = WING_ART }, -- (split_wing.py wing_imp 0.47 0.37 0.03)
	wing_imp_hand = { id = 75563156110212, from = WING_ART },
	wing_butterfly = { id = 101266146963186, from = WING_ART }, -- two round lobes, spots and a pale band
	-- (a glow wing's solid body: its brightness made alpha, drawn normal under the added glow so a bright sky keeps it)
	wing_seraph_body = { id = 91830187796275, from = WING_ART }, -- wing_seraph as a solid body
	wing_phoenix_body = { id = 87556134822156, from = WING_ART }, -- wing_phoenix as a solid body
	wing_frost_body = { id = 121746763458180, from = WING_ART }, -- wing_frost as a solid body
	-- (Goo Lineage's winged Secret slimes: drawn in FULL COLOUR in the owner's slime art style, that slime's own picture
	-- as the style lock, keyed from green; worn untinted, role "keep": docs/vfx/plans/2026-11-07-slime-wings.md)
	wing_sun_phoenix = { id = 125204748532278, from = SLIME_WING_ART }, -- orange-gold layered flame feathers
	wing_gothic_bat = { id = 122549917968973, from = SLIME_WING_ART }, -- black bones, hot-pink membrane, rose vines
	wing_dream_butterfly = { id = 126844707518885, from = SLIME_WING_ART }, -- pink-lilac lobes, stars, dream swirls
	wing_rose_fairy = { id = 139766932741604, from = SLIME_WING_ART }, -- rose-petal lobes, gold filigree, a pink gem
	wing_lovebird = { id = 109513294434539, from = SLIME_WING_ART }, -- chubby red feathers, white-pink inner, a heart
	wing_twilight_moth = { id = 90828050100022, from = SLIME_WING_ART }, -- navy moth lobes, pink rims, crescent moons
	wing_royal_griffin = { id = 113556082774751, from = SLIME_WING_ART }, -- purple eagle feathers, gold tips and crest
	wing_star_owl = { id = 92820335705577, from = SLIME_WING_ART }, -- navy owl feathers, yellow stars, gold edge
	wing_honeybee = { id = 91549270646831, from = SLIME_WING_ART }, -- two pale honey-amber lobes, dark veins
	wing_fire_dragon = { id = 108695339438678, from = SLIME_WING_ART }, -- orange-red membrane, flame marks, a claw
	wing_rose_dragon = { id = 99271705132662, from = SLIME_WING_ART }, -- crimson petal membrane, thorny bones, roses
	wing_blood_moon_bat = { id = 83234994252942, from = SLIME_WING_ART }, -- deep crimson membrane, crescent moons
	wing_midnight_raven = { id = 71742131857925, from = SLIME_WING_ART }, -- blue-violet starry feathers
	wing_moonstone_gargoyle = { id = 73403857214768, from = SLIME_WING_ART }, -- stone bat wing, violet glowing cracks
	wing_cloud_pegasus = { id = 87002587421462, from = SLIME_WING_ART }, -- fluffy white feathers, cloud puff root
	wing_frost_swan = { id = 87110595868148, from = SLIME_WING_ART }, -- white crystal feathers, icy-blue tips
	wing_thunderbird = { id = 140158900770673, from = SLIME_WING_ART }, -- golden bolt feathers, electric-blue root
	wing_tempest_dragon = { id = 100436130534785, from = SLIME_WING_ART }, -- black-blue storm membrane, cyan bolts
	-- (the bat-type slime wings cut at their wrists for the keyed bat beat: split_wing.py <name> <seam top> <bottom>
	-- <band>, the seam between two fingers)
	wing_gothic_bat_arm = { id = 136433288161743, from = SLIME_WING_ART }, -- (0.33 0.40 0.03)
	wing_gothic_bat_hand = { id = 103682105613919, from = SLIME_WING_ART },
	wing_blood_moon_bat_arm = { id = 78481688260754, from = SLIME_WING_ART }, -- (0.30 0.30 0.03)
	wing_blood_moon_bat_hand = { id = 94250195415055, from = SLIME_WING_ART },
	wing_moonstone_gargoyle_arm = { id = 111878741812896, from = SLIME_WING_ART }, -- (0.67 0.40 0.025)
	wing_moonstone_gargoyle_hand = { id = 124950288069994, from = SLIME_WING_ART },
	wing_rose_dragon_arm = { id = 73042969592121, from = SLIME_WING_ART }, -- (0.24 0.44 0.03)
	wing_rose_dragon_hand = { id = 130346588313088, from = SLIME_WING_ART },
	wing_fire_dragon_arm = { id = 95688205527316, from = SLIME_WING_ART }, -- (0.26 0.44 0.03)
	wing_fire_dragon_hand = { id = 119425740701213, from = SLIME_WING_ART },
	wing_tempest_dragon_arm = { id = 96721618228755, from = SLIME_WING_ART }, -- (0.23 0.43 0.025)
	wing_tempest_dragon_hand = { id = 116159191061022, from = SLIME_WING_ART },
	-- (the machines' wings, 2026-11-07: steampunk game art in FULL COLOUR on green, keyed and worn untinted
	-- (prepare_wing.py --colour); the gears cut one each from a sheet (prepare_parts.py), turned flat on the wing)
	wing_jet = { id = 103804811099632, from = WING_ART }, -- riveted steel plates, copper trim, 2 thruster nozzles
	wing_clockwork = { id = 97061103161641, from = WING_ART }, -- a brass strut, 4 hub discs, brass feather blades
	wing_blade = { id = 132690163956133, from = WING_ART }, -- one slender steel blade, copper rim, a brass pivot hub
	gear_spoked = { id = 108580529908256, from = WING_ART }, -- a brass gear, 12 teeth, 6 spokes
	gear_holed = { id = 104239957557125, from = WING_ART }, -- a brass gear, 10 teeth, a copper face with holes
	gear_small = { id = 109635743775972, from = WING_ART }, -- a brass gear, 8 teeth, a copper face
	-- (the special wings, 2026-11-08: docs/vfx/plans/2026-11-08-special-wings.md. The sword in full colour on green,
	-- kept in a thin band (prepare_wing.py --colour --band 0.32); the rune and hologram wings white on black, tinted, each
	-- over its solid body copy)
	wing_sword = { id = 93273355596772, from = WING_ART }, -- a silver longsword, a gold winged guard, a blue gem
	wing_rune = { id = 134670599375467, black = true, from = WING_ART }, -- feathers of glyph line-art, a sigil root
	wing_rune_body = { id = 117395556933821, from = WING_ART }, -- wing_rune as a solid body
	wing_holo = { id = 98839948970497, black = true, from = WING_ART }, -- a wireframe of triangles and nodes
	wing_holo_body = { id = 134739251742214, from = WING_ART }, -- wing_holo as a solid body
	-- (the rune wing's circles, turned flat on it as gears: tools/chatgpt/prepare_rune.py; the lit glyph is the outer
	-- ring's top glyph cut out and made to glow, so it lies on the ring)
	rune_ring_outer = { id = 106289384881559, black = true, from = WING_ART }, -- two rings, eight glyphs between
	rune_ring_inner = { id = 140551633754717, black = true, from = WING_ART }, -- a ring, an eight-pointed star sigil
	rune_ring_lit = { id = 133489499771091, black = true, from = WING_ART }, -- rune_ring_outer's top glyph, glowing
	rune_flakes = { id = 86817255509072, black = true, from = WING_ART }, -- four single glyphs, a 2 x 2 sheet
	holo_bits = { id = 92802319996599, black = true, from = WING_ART }, -- pixels, a shard, a glitch bar, a hexagon (2 x 2)
	-- (the machines' particles: textures/fx/, prepare_glow.py)
	jet_plume = { id = 127150988081622, black = true, from = WING_ART }, -- a jet's exhaust, shock diamonds, licks
	steam_puff = { id = 109925013347705, from = WING_ART }, -- a billowing puff, its brightness made alpha

	-- The combat skills, wave 1 (2026-11-08: docs/vfx/plans/2026-11-08-skills-wave-1.md), on black, added. The fire
	-- pictures in FULL COLOUR (prepare_glow.py --colour: their yellow core and red tips are the look, worn untinted)
	skill_firebird = { id = 106666448251224, black = true, from = SKILL_ART }, -- a phoenix of flame seen from behind
	fire_flower = { id = 70995442250224, black = true, from = SKILL_ART }, -- eight petals of flame from above
	-- (an explosion drawn sharp at 1024: prepare_glow.py --big --colour; the packs' 4 x 4 fireball blurred at 12 studs)
	fire_blast = { id = 132208746845727, black = true, from = SKILL_ART }, -- a billowing fireball, a white-hot core
	fire_break = { id = 139009934958164, black = true, from = SKILL_ART }, -- the fireball breaking to a ring of tongues
	fire_shock = { id = 132543648248112, black = true, from = SKILL_ART }, -- a thin ring of flame from above
	-- (the packs' explosion_real_flip redrawn sharp by ChatGPT from the old sheet, the same 16 frames: four Grid2x2
	-- sheets of 512 px frames, played one after another; prepare_flip.py, keyed off magenta, full colour, not added)
	explosion_sharp_1 = { id = 129830265084395, from = SKILL_ART }, -- frames 1-4: a spark grows to a white-hot ball
	explosion_sharp_2 = { id = 85386062836353, from = SKILL_ART }, -- frames 5-8: the big ball, bits flying, golden
	explosion_sharp_3 = { id = 126267813442349, from = SKILL_ART }, -- frames 9-12: cooling to brown, smoke patches
	explosion_sharp_4 = { id = 84301493318306, from = SKILL_ART }, -- frames 13-16: dark smoke breaking to scraps
	-- (the packs' ring_fat_flip redrawn smooth by ChatGPT from the old sheet, the same 16 frames in one Grid4x4: its
	-- ring edges were jagged pixels; prepare_glow.py --big, white on black, tinted)
	ring_fat_sharp = { id = 116688253321871, black = true, from = SKILL_ART }, -- a fat ring thinning to a line, 4 x 4
	-- (one sword of light, white, stored transposed for a Beam from the hilt to the point: prepare_wing.py --band 0.30)
	light_sword = { id = 76155967329044, black = true, from = SKILL_ART }, -- a winged cross-guard, a long blade
	-- (floor art of its own, white on black, tinted: prepare_floor.py)
	floor_holy = { id = 105110376658675, black = true, from = SKILL_ART }, -- eight swords to a star, feathers, glyphs
	floor_void = { id = 115096348888339, black = true, from = SKILL_ART }, -- six smoky spiral arms, a black centre
	void_rim = { id = 105921695661976, black = true, from = SKILL_ART }, -- a black hole's bright rim, streams curling in

	-- The combat skills, wave 2 (2026-11-08: ice, earth, arcane), in FULL COLOUR, worn untinted. Spikes stored for a
	-- Beam from the base to the tip (prepare_beam.py --flip: the base is the top row)
	ice_spear = { id = 72666112748407, black = true, from = SKILL_ART }, -- a glowing ice spear, tip up (a particle)
	ice_spike = { id = 120518095597908, black = true, from = SKILL_ART }, -- a tall jagged ice spike, base on top
	stone_spike = { id = 97688961700042, from = SKILL_ART }, -- a rock spike split by lava veins, base on top (keyed)
	-- (a band of pink and violet ribbons wound round a white core, tiling along its length: a Beam that flows)
	arcane_band = { id = 81657266245577, black = true, from = SKILL_ART }, -- arcane energy, along the length
	-- (floor art in colour, 1024: prepare_glow.py --big --colour)
	floor_icelance = { id = 102342904294305, black = true, from = SKILL_ART }, -- a frost circle, snowflake, ice glyphs
	floor_arcane = { id = 135455192576039, black = true, from = SKILL_ART }, -- a pink hexagram, moons, a rune ring
	-- (wave 3, in full colour on black: the flying meteor, its top row behind)
	-- (the whole jade dragon seen from above, one picture cut in four slices top to bottom, its head first, each fading
	-- into the next over the rows they share: prepare_beam.py --slices=4)
	dragon_whole_1 = { id = 115889794677527, black = true, from = SKILL_ART }, -- its head, antlers, whiskers, mane
	dragon_whole_2 = { id = 88559866453092, black = true, from = SKILL_ART }, -- its front claws, scaled back, spine fin
	dragon_whole_3 = { id = 138621478578037, black = true, from = SKILL_ART }, -- its back, hind claws
	dragon_whole_4 = { id = 91342566566278, black = true, from = SKILL_ART }, -- its tail, a jade fin at the tip
	-- (the golden dragon of aura.golden_dragon, drawn from the side lying left to right, head on the right, its back up;
	-- one whole picture for a Trail, turned: prepare_beam.py --turn --length=1024, so its head is the top row and its
	-- back the left edge)
	dragon_side = { id = 80488500576338, black = true, from = SKILL_ART }, -- gold scales, cream belly, two clawed legs
	meteor_fall = { id = 128463314612190, black = true, from = SKILL_ART }, -- a burning rock, violet-fire tail on top
	-- (wave 4, 2026-11-08: tide, sanctuary, chains, time stop) a breaking wave drawn in full colour lying left to right,
	-- turned for a Beam (prepare_beam.py --turn --length=1024): its length the wave's width, its crest at one side
	wave_wall = { id = 91054925520908, black = true, from = SKILL_ART }, -- turquoise water, white foam crest, spray
	-- (white on black, tinted: prepare_glow.py; the floors prepare_floor.py)
	glass_sphere = { id = 110470050588728, black = true, from = SKILL_ART }, -- a glass bubble, bright rim, 12 ticks
	chain_loop = { id = 71352528460304, black = true, from = SKILL_ART }, -- a closed ring of 16 links from above
	leaves_glow = { id = 86175108378193, black = true, from = SKILL_ART }, -- four veined leaves (2 x 2)
	gears_silver = { id = 102734646647357, black = true, from = SKILL_ART }, -- four gears, one a toothed dial (2 x 2)
	floor_sanctuary = { id = 85580612294229, black = true, from = SKILL_ART }, -- a leaf wreath, a six-petal flower, a cross
	floor_judgement = { id = 70486604915504, black = true, from = SKILL_ART }, -- a chain ring, four padlocks, a keyhole
	-- The summoning skills (2026-11-09): the beasts called, seen from BEHIND as the player sees them from behind the
	-- caster. Spirits drawn in light on black, added; solid ones keyed off magenta, full colour. The standing ones are
	-- stored for a Beam from the feet (top row) up (prepare_beam.py --flip), so `emerge` brings the head out first.
	summon_wolf = { id = 127242025167802, black = true, from = SKILL_ART }, -- an ice-blue spirit wolf leaping away (a particle)
	summon_guardian = { id = 130276948979801, black = true, from = SKILL_ART }, -- a gold knight of light: tower shield, sword
	-- (the same knight drawn solid for bright ground: gold armour, blue cape and shield, dark outline, keyed off magenta,
	-- stored for a Beam from the feet up; worn normal, 2026-11-14)
	summon_guardian_bright = { id = 135021911799585, from = SKILL_ART },
	summon_golem = { id = 121447514135142, from = SKILL_ART }, -- a golem of rock slabs, amber rune cracks, moss
	-- (keyed by a plain key that keeps purple, prepare_beam.py --plain --flip: prepare_flip's fire key turns it green)
	summon_tentacle = { id = 70716005411734, from = SKILL_ART }, -- a purple-black tentacle, glowing violet suckers
	-- The Secret slimes' signatures (2026-11-10, Goo Lineage): keyed off magenta by unmixing it out of every pixel, so
	-- soft and see-through edges keep their colour; one scale for a sheet's four frames (tools/chatgpt/unmix_magenta.py).
	-- Solid, drawn normal: the glow leaves (leaves_glow) vanish on a bright sky or floor.
	leaves_solid = { id = 103435788705754, from = SKILL_ART }, -- four leaves, light grey: maple, oak, birch, holly (2 x 2)
	butterfly_flip = { id = 91112461922690, from = SKILL_ART }, -- a light-grey butterfly from above flapping, 2 x 2 loop
	-- (full colour, worn untinted)
	bee_flip = { id = 97180849526015, from = SKILL_ART }, -- a chubby honeybee from the side, wings beating, 2 x 2 loop
	-- The signatures' second round (2026-11-10, the owner: "small, not loud, but truly fitting and beautiful"): one
	-- picture each, 512, keyed the same way. White and light grey, tinted:
	heart_puffy = { id = 86067573132905, from = SKILL_ART }, -- a chubby glossy heart
	blossom_five = { id = 127785005425047, from = SKILL_ART }, -- a five-petal cherry blossom from above, notched petals
	rose_top = { id = 121999667549833, from = SKILL_ART }, -- a rose bloom from above, a spiral of petals
	koi_top = { id = 138089618563309, from = SKILL_ART }, -- a koi from above, head UP (VelocityParallel: it swims head first)
	bubble_gloss = { id = 138130484403547, from = SKILL_ART }, -- a see-through glass bubble, a bright shine
	droplet_gloss = { id = 107460170148223, from = SKILL_ART }, -- a glossy water drop, point UP (falling: rotation 0;
	-- a VelocityParallel spray: rotation 180, so the point trails)
	down_feather = { id = 114074618716227, from = SKILL_ART }, -- a fluffy little down feather
	gem_round = { id = 84274586076811, from = SKILL_ART }, -- a faceted round gem from above
	gust_curl = { id = 107418049747886, from = SKILL_ART }, -- a gust of wind: three soft curling strokes
	moth_flip = { id = 137535747251006, from = SKILL_ART }, -- a fuzzy moth from above flapping (open, half, shut, half), 2 x 2
	-- (full colour, worn untinted)
	daisy_colour = { id = 80302072044730, from = SKILL_ART }, -- a white daisy, a yellow middle
	lemon_slice = { id = 103054104053485, from = SKILL_ART }, -- a lemon slice
	peach_blossom = { id = 110052652170210, from = SKILL_ART }, -- a pink peach blossom, yellow stamens
	peppermint_candy = { id = 114832500049402, from = SKILL_ART }, -- a red-and-white peppermint swirl candy
	-- (2026-11-11, the owner: candies raining on the Peppermint Slime, none red or white)
	candy_rain_flip = { id = 87877814374887, from = SKILL_ART }, -- four candies: lemon, blue swirl, gumdrop, lollipop (2 x 2)

	-- Rendered by EffectCraft from a recipe (2026-11-09, tools/effectcraft/recipes/<key>.json, flipbook.ps1 -Black):
	-- white on black, tinted, 4 x 4
	ether_bloom = { id = 120063426779722, black = true, from = EC_ART }, -- a flash, energy strings opening to a ring
	-- The physical skills (2026-11-09): steel, dust and impact, not magic
	impact_burst = { id = 112419349280905, black = true, from = EC_ART }, -- a white pop, radial speed lines flying out
	-- (white, its brightness its alpha: flipbook.ps1 -Luma; drawn normal, tinted the colour of the ground's dust)
	dust_ring = { id = 117410698274537, from = EC_ART }, -- a puff of grainy dust hollowing into a ring, 4 x 4
	-- (a Beam's strip: rows along the length, a hot edge on the right, streaks fading to the left; -Grid 1 -Cell 512)
	slash_steel = { id = 124461862433137, black = true, from = EC_ART }, -- a blade's swept steel, one hard bright edge
	-- (full colour, worn untinted: a Beam from the nock (top row) to the point; drawn 1 : 4, stored square)
	arrow_steel = { id = 137131755131773, from = EC_ART }, -- an arrow: white vanes with a red band, wood, steel head
	-- (the same way: a Beam from the vanes (top row) to the head; drawn 1 : 4, stored square)
	bolt_steel = { id = 137919394637748, from = EC_ART }, -- a crossbow bolt: dark wood, iron vanes, brass bands, broad head

	-- (a Trail's strip drawn by ChatGPT for Goo Lineage's held weapons, 2026-11-13, cut by tools/chatgpt/ribbon_cut.py:
	-- a blade's slash, its top edge (Attachment0: the tip on a weapon band) a dark rim over a hard white edge, its body
	-- long painted speed streaks breaking into wisps toward the bottom edge; grey, tinted per rung and drawn NORMAL so
	-- the colour holds on snow and on a dark floor)
	ribbon_blade = { id = 111850810092618, from = SKILL_ART },
	-- ChatGPT clips (2026-11-13, the owner's way: a 1-3 s clip drawn by ChatGPT as 16 frames, cut, keyed off magenta and
	-- put back together by tools/chatgpt/clip_frames.py; one window for every frame, so the motion stays as drawn).
	-- Full colour, worn untinted (role "keep"), solid with a dark rim, 4 x 4 OneShot:
	acid_runs_flip = { id = 83050140248619, from = SKILL_ART }, -- a glob of acid swells, runs down in streams, foams, thins
	acid_fizz_flip = { id = 135071260596271, from = SKILL_ART }, -- acid foam: bubbles swell and pop in turn, wisps curl up
	honey_flip = { id = 91355511813437, from = SKILL_ART }, -- honey strands rise from a puddle, stretch, snap, drip back
	sludge_flip = { id = 121442310210954, from = SKILL_ART }, -- an acid splat heaves into a clinging heap, pops, sinks
	roots_flip = { id = 105250729328065, from = SKILL_ART }, -- clods burst, roots rise and coil, leaves open, they sink
	rime_flip = { id = 121581220368299, from = SKILL_ART }, -- frost rises into a crystal mound, glints, cracks, crumbles
	-- White and light grey with a dark rim, TINTED per rarity and drawn normal (the weapons' signs), 4 x 4 OneShot:
	rune_flip = { id = 125074325509032, from = SKILL_ART }, -- a diamond rune unfolds, rings itself, turns, shatters
	sun_flip = { id = 106693046227888, from = SKILL_ART }, -- a sun disc shoots out its rays, swells, cracks, sparkles away
	notes_flip = { id = 135817671555668, from = SKILL_ART }, -- music notes pop out, bob to a beat, sparkle away
	royal_flip = { id = 122042176023639, from = SKILL_ART }, -- a fleur-de-lis grows from a spark, glints, splits, drifts
	crown_flip = { id = 111824848817011, from = SKILL_ART }, -- a crown rises from its band point by point, glints, breaks
	alchemy_flip = { id = 121857226586912, from = SKILL_ART }, -- an alchemy sigil draws itself, glints, bursts into bubbles
	flask_flip = { id = 102659339614661, from = SKILL_ART }, -- a flask pops up, sloshes, pops its cork, bursts into bubbles
	-- A held weapon's whole aura, light drawn on black round the empty shape of the sword (the owner's way: ChatGPT made
	-- a GIF of the sword itself wearing it, then rebuilt only the effect frame by frame; clip_frames.py --black), worn
	-- normal over the sword, untinted, 4 x 4 OneShot, played as a loop; the same way for every held weapon with an
	-- aura, each cut centred on the weapon (clip_frames.py --fit) and stored mirrored (worn VelocityParallel):
	dawn_aura_flip = { id = 80679906109602, from = SKILL_ART }, -- gold and pink light ribbons rise round a sword, its gem pulses, a star flares on the tip, feathers spiral
	runeblade_aura_flip = { id = 78038446931823, from = SKILL_ART }, -- a violet glow traces a sword's edges, lilac diamond runes light up the blade, a ribbon circles
	sunfire_aura_flip = { id = 122559580291777, from = SKILL_ART }, -- crimson flames lick up a sword's edges, embers rise, a golden sun turns over the tip
	warden_aura_flip = { id = 132543006587991, from = SKILL_ART }, -- a royal-blue light runs round a shield's rim, a gold glint sweeps its crest, blue stars twinkle
	goo_aegis_aura_flip = { id = 116954023561347, from = SKILL_ART }, -- lime goo oozes round a shield's rim and drips off its point, bubbles rise and pop, leaves glow
	starfall_aura_flip = { id = 112376749259507, from = SKILL_ART }, -- violet starlight along a bow's limbs, its star gems flare, the string shimmers, gold stars fall
	moonsong_aura_flip = { id = 124028686879554, from = SKILL_ART }, -- silver moonlight swirls round a bow, crescent moons orbit, notes drift, a moon halo over the tip
	windwhisper_aura_flip = { id = 138216080740649, from = SKILL_ART }, -- teal wind arcs sweep round a bow's back, its string shimmers, white feathers drift
	prism_aura_flip = { id = 116130738945610, from = SKILL_ART }, -- a rainbow glow breaks out of a focus's gem ring, a rainbow ribbon swirls up it, prism shards drift
	mythic_aura_flip = { id = 93484442362719, from = SKILL_ART }, -- violet rings orbit a focus's head, its gem pulses violet, green leaves and violet sparkles drift
	astral_aura_flip = { id = 79438965814770, from = SKILL_ART }, -- a violet and blue nebula swirls round a scepter, a golden galaxy turns over its tip, gold stars twinkle
	bastion_aura_flip = { id = 113576792363952, from = SKILL_ART }, -- golden rays fan out behind a shield, gold light runs round its rim and towers, a crown of light, fleurs-de-lis rise
	enchanted_aura_flip = { id = 92425122518346, from = SKILL_ART }, -- a violet ribbon of light spirals up a staff, its crystal pulses violet, white sparkles twinkle
	lifebloom_aura_flip = { id = 79061085280710, from = SKILL_ART }, -- a staff's crystal pulses teal, teal and pink ribbons spiral up it, blossom petals drift away
	everbloom_aura_flip = { id = 129776412602947, from = SKILL_ART }, -- a crown of golden lily petals opens over a staff, green light pulses, golden leaves spiral up it
	satchel_aura_flip = { id = 113100218045348, from = SKILL_ART }, -- violet light swirls round a satchel, red and blue potion drops glow at its sides, bubbles rise
	philosopher_aura_flip = { id = 97738691526775, from = SKILL_ART }, -- a golden alchemy circle turns round a kit, a teal star pulses in it, a flask and a sprout glow
	elixir_aura_flip = { id = 135061578142484, from = SKILL_ART }, -- a golden halo over a kit, its gem pulses violet, violet wisps curl up its sides, rainbow bubbles drift
	-- CGHOW's tutorials rebuilt (2026-11-14, docs/vfx/references/cghow/): ChatGPT drew each tutorial's texture or clip.
	-- A Trail's or a Beam's strip, its rows along the length (prepare_beam.py --turn); on black, added:
	cg_wisp_ribbon = { id = 82914236264617, black = true, from = SKILL_ART }, -- white wispy flame streaks, a ribbon's panning noise
	cg_bolt_painted = { id = 88009824863279, black = true, from = SKILL_ART }, -- a painted lightning bolt, thin side forks
	-- (the bolt's dark copy: white, its brightness grown a little as its alpha; drawn normal, tinted near black)
	cg_bolt_shadow = { id = 110138047767663, from = SKILL_ART }, -- the painted bolt as a soft white mask
	-- (grey smoke unmixed off magenta, its soft edges kept grey: drawn normal, tinted near black under a ribbon)
	cg_smoke_ribbon = { id = 133453421105790, from = SKILL_ART }, -- a long twisting ribbon of soft smoke
	-- One picture, on black, added:
	cg_portal_ring = { id = 70577391153201, black = true, from = SKILL_ART }, -- a ring of swirling cloudy energy, an empty middle
	cg_portal_ring2 = { id = 102971491853958, black = true, from = SKILL_ART }, -- the same ring drawn again, other swirls
	-- One picture, keyed off magenta, drawn normal:
	cg_shock_ring = { id = 114654811814867, from = SKILL_ART }, -- a dust shockwave from above: billows outside, streaks inside
	cg_toon_orb = { id = 127573468211667, from = SKILL_ART }, -- a toon energy ball: a black outline, violet to pink, a glow at the bottom (worn untinted)
	-- 4 x 4: the dust ring cut into 16 wedges, each pointing UP (outward); a random still frame each (CGHOW's random UV crop)
	cg_shock_wedge_flip = { id = 85342935339300, from = SKILL_ART },
	-- ChatGPT clips, 4 x 4 OneShot (clip_frames.py; --black: light on black turned to alpha, drawn normal):
	cg_slash_bright_flip = { id = 97948882327740, from = SKILL_ART }, -- a white-hot pink and orange crescent burns away into embers (untinted)
	cg_slash_dark_flip = { id = 83951442178482, from = SKILL_ART }, -- a smoky black crescent with red embers erodes from its tail (untinted)
	cg_toon_flame_flip = { id = 98117628563425, from = SKILL_ART }, -- a flat cel-shaded flame grows, licks, tears off flakes, dies (untinted)
	cg_orb_crescent_flip = { id = 114464439130592, from = SKILL_ART }, -- a white crescent sweeps round a circle, grows and fades
	cg_orb_crackle_flip = { id = 133862210395509, from = SKILL_ART }, -- a thin ring, little lightning crackles flickering round it
	-- CGHOW wave 2 (2026-11-14). One picture, on black, added:
	cg_skull_ring = { id = 136287156489052, black = true, from = SKILL_ART }, -- a thin glowing ring from above, wisps and sparkles off its rim
	cg_ghost_skull = { id = 134889046198551, black = true, from = SKILL_ART }, -- a ghostly skull of soft light, a wispy tail below
	cg_magic_circle = { id = 139438382052444, black = true, from = SKILL_ART }, -- two rings, a band of glyphs, a six-pointed star inside
	-- (a Trail's and a Beam's strips, rows along the length, on black, added)
	cg_glitter_ribbon = { id = 76230896540517, black = true, from = SKILL_ART }, -- a thin wavy core strewn with tiny star sparkles
	cg_meteor_head = { id = 72502416454354, black = true, from = SKILL_ART }, -- a white-hot ball at the bottom, its fire tail streaming up
	-- ChatGPT clips, 4 x 4 OneShot (clip_frames.py; --black: light on black turned to alpha, drawn normal):
	cg_icicle_burst_flip = { id = 134710232167326, from = SKILL_ART }, -- a fan of pale blue icicles erupts from the ground, stands, shatters (untinted)
	cg_explosion_flip = { id = 124460687506440, from = SKILL_ART }, -- a flash swells to a rolling fireball, cools to red, smoke thins away (untinted)
	cg_smoke_wisp_flip = { id = 123326402301210, from = SKILL_ART }, -- a grey wisp of smoke rises, curls into tendrils, dissolves (tinted)
	cg_real_flame_flip = { id = 107156124653527, from = SKILL_ART }, -- a realistic flame tongue buds, licks up, tears off, dies to an ember (untinted)
	-- CGHOW wave 3 (2026-11-14). One picture, on black, added:
	cg_spin_ring_outer = { id = 92532802251718, black = true, from = SKILL_ART }, -- two rings of broken swirling light arcs, an empty middle
	cg_spin_ring_inner = { id = 123611484069968, black = true, from = SKILL_ART }, -- a tight swirling spiral of light strokes round a bright core
	cg_muzzle_front = { id = 87248594571704, black = true, from = SKILL_ART }, -- a muzzle flash down the barrel: a hot core, six smudged flame petals
	cg_ground_crack = { id = 126526309879251, black = true, from = SKILL_ART }, -- a shattered crater from above, glowing cracks branching out (1024)
	cg_swirl_ring = { id = 98555578807562, black = true, from = SKILL_ART }, -- four comet-like arcs of light swirling round an empty middle
	-- (a Trail's and a Beam's strips, rows along the length, on black, added)
	cg_trail_comet = { id = 74280824438698, black = true, from = SKILL_ART }, -- a bright orb at the top, a thin wavy tail thinning to wisps below
	cg_arrow_light = { id = 112050304807425, black = true, from = SKILL_ART }, -- an arrow of light: fletching flares at the top, the point at the bottom
	cg_muzzle_side = { id = 84695785351134, black = true, from = SKILL_ART }, -- a muzzle blast from the side: the hot muzzle on top, jagged tongues below
	cg_fire_stream = { id = 80492316667178, black = true, from = SKILL_ART }, -- a rope of fire: a white-hot core wrapped in twisting orange tongues (colour)
	-- (seamless grey tiles for tools/blender's dome and tornado: worn only as clear pictures coloured by --tint)
	cg_wind_streaks = { id = 124560037718248, from = SKILL_ART }, -- long thin wavy wind streaks running diagonally
	cg_aurora_grey = { id = 134245248769572, from = SKILL_ART }, -- the aurora curtain in grey
	-- (coloured tiles painted on a shell by its UVs, `dome.paint`: their colours kept)
	cg_aurora = { id = 133289864148080, from = SKILL_ART }, -- an aurora curtain: green at the foot through cyan and blue to violet, black above
	cg_tornado_paint = { id = 137827484451535, from = SKILL_ART }, -- the wind streaks graded dark crimson to red to hot white (a tornado's skin)
	-- ChatGPT clips, 4 x 4 OneShot (clip_frames.py), keyed off magenta, drawn normal, untinted:
	cg_erode_orb_flip = { id = 96055929283917, from = SKILL_ART }, -- a glossy black sphere erodes in holes with glowing red-orange edges
	cg_toon_blob_flip = { id = 107192260038988, from = SKILL_ART }, -- a toon fireball swells, cools to red and black, its red then black erode away
	cg_toon_scorch_flip = { id = 125796402096756, from = SKILL_ART }, -- a black scorch from above, its glowing edge eating in to the middle
	-- CGHOW wave 4 (2026-11-15). One picture, on black, added (white, tinted):
	cg_spawn_ring = { id = 134276966437639, black = true, from = SKILL_ART }, -- a teleporter pad from above: a thick notched ring, a thin ring inside
	cg_wind_disc = { id = 101249568925095, black = true, from = SKILL_ART }, -- a whirlwind from above: broken rings and curved swirl streaks, a faint middle
	cg_laser_arcs = { id = 123210978440566, black = true, from = SKILL_ART }, -- a thin full circle round three broken arcs and a hot dot
	cg_electric_ring = { id = 82125335542501, black = true, from = SKILL_ART }, -- a ring of crackling lightning, small forks in and out
	-- (on black, in colour, drawn added untinted)
	cg_burn_ring = { id = 135925558397749, black = true, from = SKILL_ART }, -- a thin ring of fire: a white-yellow line, orange and red flames, embers
	cg_lava_disc = { id = 85927724507003, black = true, from = SKILL_ART }, -- a lava whirlpool from above: a white-hot middle, orange spirals, a red rim, cracks
	-- (coloured tiles painted on a shell by its UVs: the image's bottom at the shell's foot)
	cg_fire_funnel_paint = { id = 82129379485685, from = SKILL_ART }, -- wavy fire streaks graded white-yellow (bottom) to orange to dark red (top)
	cg_spawn_wall_paint = { id = 95792612285332, from = SKILL_ART }, -- a curtain of green light streaks, white at the bottom, black at the top
	-- (a wing's picture, keyed off magenta, greyscale: prepare_wing.py --key; its root at the top, tinted lime)
	cg_tentacle = { id = 135603661059452, from = SKILL_ART }, -- a glossy tapering tentacle, bright rims, a darker middle, its tip curled
	-- ChatGPT clips, 4 x 4 OneShot (clip_frames.py), keyed off magenta, drawn normal, untinted:
	cg_lava_blob_flip = { id = 99742102682663, from = SKILL_ART }, -- a faceted lava lump swells yellow, cools red with cracks, turns brown, erodes to bits
	cg_toon_splat_flip = { id = 107278986087130, from = SKILL_ART }, -- a toon splat from above bursts yellow, cools red, turns a black scorch, erodes
	-- CGHOW wave 5 (2026-11-15). One picture, on black, added (white, tinted):
	cg_portal_rings = { id = 104717186234811, black = true, from = SKILL_ART }, -- a ground portal from above: an outer ring, broken inner arcs, ticks, a hot middle
	cg_crater_ring = { id = 82871357210267, black = true, from = SKILL_ART }, -- radial glowing cracks round a hole, small holes between them
	-- (a Trail's and a Beam's strips, rows along the length, on black, added)
	cg_sword_streaks = { id = 114140745805770, black = true, from = SKILL_ART }, -- five wavy lines of light along a sword's swing, the brightest at the top (the tip)
	cg_beam_crack = { id = 88781642565048, black = true, from = SKILL_ART }, -- a long glowing crack in the floor, side cracks and little holes
	cg_arcane_orb = { id = 80194873847388, black = true, from = SKILL_ART }, -- a violet fresnel orb at the bottom, jellyfish ribbon tentacles streaming up (colour)
	-- (keyed off magenta, drawn normal)
	cg_beam_shards = { id = 101552698208884, from = SKILL_ART }, -- two rows of dark violet jagged shards with a gap down the middle (a beam's sheath)
	cg_bubble = { id = 134140671548803, from = SKILL_ART }, -- a soap bubble, see-through, an iridescent rim and a window glint (untinted)
	-- (coloured tiles painted on a shell by its UVs: the image's bottom at the shell's foot)
	cg_ice_paint = { id = 121231241479553, from = SKILL_ART }, -- ice graded white frost (bottom) to deep blue (top)
	cg_scifi_grid_paint = { id = 73609508241581, from = SKILL_ART }, -- a cyan and magenta crisscross grid of light lines and pixels, brightest at the bottom
	-- 4 x 4 clips: the glitch is ChatGPT's GIF frames, colour on black, added; the pop is unmixed, drawn normal, untinted
	cg_glitch_flip = { id = 117265804000297, black = true, from = SKILL_ART }, -- red, green and blue glitch bars and blocks flicker and jump
	cg_bubble_pop_flip = { id = 89552226697888, from = SKILL_ART }, -- a soap bubble wobbles, tears open, curls into ribbons, scatters as droplets
	-- CGHOW wave 6 (2026-11-15). One picture, on black, added (white, tinted):
	cg_petal_ring = { id = 96301819187420, black = true, from = SKILL_ART }, -- a ground circle from above: a soft ring, wispy flame curls round its rim
	cg_teleport_pad = { id = 140486240590317, black = true, from = SKILL_ART }, -- a pad from above: three thin rings, ticks between the outer two, a hot middle
	cg_heart_outline = { id = 93040610769361, black = true, from = SKILL_ART }, -- a heart drawn as a thick glowing outline, a sparkle on its left lobe
	-- (on black, in colour, drawn added untinted)
	cg_strike_ground = { id = 134661480447306, black = true, from = SKILL_ART }, -- a lightning strike's mark from above: a white core, blue and magenta forks, gold arcs
	-- (a Beam's strip, rows along the length, on black in colour: a flat beam on the floor)
	cg_lava_crack = { id = 137640471732611, black = true, from = SKILL_ART }, -- a long lava crack with branches, white-yellow to orange to red
	-- (coloured tiles painted on a shell by its UVs: the image's bottom at the shell's foot)
	cg_energy_tube_paint = { id = 95328059993257, from = SKILL_ART }, -- wavy flame streaks rising, white-yellow (bottom) to orange to pink, black at the top
	cg_teleport_tube_paint = { id = 101423059603533, from = SKILL_ART }, -- orange streaks and square pixel embers rising and thinning out, black above
	cg_heart_tube_paint = { id = 136951523305588, from = SKILL_ART }, -- glossy pink, light at the foot, a glowing red band and a white-hot rim at the top
	cg_rays_pink_paint = { id = 135405781967513, from = SKILL_ART }, -- thin rays of uneven height, bright pink at the foot, black above
	cg_rays_mint_paint = { id = 127148977759251, from = SKILL_ART }, -- the same rays in mint
	-- (the shells' pictures made see-through, tools/clear_paint.py: the dark clear, the light dying out in tongues by
	-- two thirds of the height so a shell's top edge never lights; a dome's kept whole. The owner, 2026-11-15)
	cg_energy_tube_paint_clear = { id = 75888671250330, clear = true, from = SKILL_ART }, -- the rising flames, clear above
	cg_spawn_wall_paint_clear = { id = 129973240634258, clear = true, from = SKILL_ART }, -- the green light streaks, clear above
	cg_teleport_tube_paint_clear = { id = 136819828496388, clear = true, from = SKILL_ART }, -- the orange streaks and embers, clear above
	cg_heart_tube_paint_clear = { id = 97722997748963, clear = true, from = SKILL_ART }, -- the glossy pink, clear above
	cg_rays_pink_paint_clear = { id = 138999903628350, clear = true, from = SKILL_ART }, -- the pink rays, clear above
	cg_rays_mint_paint_clear = { id = 133530729700962, clear = true, from = SKILL_ART }, -- the mint rays, clear above
	-- (2026-11-28) wave_wall turned on its side (its foam crest on top, the spray over it cropped) and made clear: the
	-- paint of the water crown (Models.list.water_crown, burst.water_crown)
	water_crown_wall_clear = { id = 132333331515590, clear = true, from = SKILL_ART }, -- turquoise water, white foam crest on top
	-- (a funnel's: its wide top is the tornado, so the light dies out just under the rim: --cut 0.92 --fade 0.45)
	cg_tornado_paint_clear = { id = 111567320503405, clear = true, from = SKILL_ART }, -- the crimson wind streaks, clear at the rim
	cg_fire_funnel_paint_clear = { id = 131933160893454, clear = true, from = SKILL_ART }, -- the fire streaks, clear at the rim
	-- (a grey picture's colour baked in, `--tint R G B --as`: a MeshPart does not tint its picture, lesson 348)
	cg_wind_streaks_mint_clear = { id = 118335240599812, clear = true, from = SKILL_ART }, -- the wind streaks in mint, clear at the rim (--gain 2)
	cg_rays_gold_paint_clear = { id = 82199434949500, clear = true, from = SKILL_ART }, -- the mint rays baked gold (--tint 255 175 50 --gain 2.2 --cut 0.82 --fade 0.5): a tube bright at the foot, clear above
	-- domes (--cut 0.72 --fade 0.4): the light rises from the rim and dies out before the top
	cg_aurora_clear = { id = 124575768268489, clear = true, from = SKILL_ART }, -- the aurora curtain, its black clear
	cg_scifi_grid_paint_clear = { id = 73069102781784, clear = true, from = SKILL_ART }, -- the light grid, its black clear
	cg_wind_streaks_pink_clear = { id = 99629512123553, clear = true, from = SKILL_ART }, -- the wind streaks in pink (--tint, --gain 2)
	cg_flame_wisp_strip_clear = { id = 110036855269825, clear = true, from = SKILL_ART }, -- curling flame strands, white-hot at the foot to red at the top, clear between, fading out over the upper half in tongues (--cut 0.95 --fade 0.55): the flame wisps' paint, the tail dying out
	cg_bolt_strip_clear = { id = 72152283048036, clear = true, from = SKILL_ART }, -- six copies of the ChatGPT bolt (cg_bolt_painted) side by side along the length in a soft orange bloom, white-hot cores (--cut 0.95 --fade 0.55 --gain 2.6): the lightning orb's wisps
	-- ChatGPT clips, 4 x 4 OneShot (clip_frames.py; --black: light on black turned to alpha, drawn normal, untinted):
	cg_energy_orb_flip = { id = 87741671916005, from = SKILL_ART }, -- an orange energy ball erodes in holes with pink edges, breaks into wisps (a GIF's frames)
	cg_flame_crown_flip = { id = 119402574119481, from = SKILL_ART }, -- a ring of flame tongues splaying out round an empty middle, a loop (a GIF's frames)
	cg_lava_spike_flip = { id = 85865913704548, from = SKILL_ART }, -- lava crystals burst up, glow, cool red, crumble into embers
	-- (keyed off magenta, its pink restored with --fix red; a loop)
	cg_petal_flip = { id = 84304028287714, from = SKILL_ART }, -- a rose petal tumbling over and over, face, edge, back
	-- CGHOW wave 7 (2026-11-15). One picture, on black, added:
	cg_swirl_orb = { id = 77483746082047, black = true, from = SKILL_ART }, -- a ball of cyan and blue swirl arms curling into a white-hot middle (colour)
	-- (2 x 2, one note a cell, white on black, a random still frame each)
	cg_music_notes = { id = 74242948373768, black = true, from = SKILL_ART }, -- a treble clef, beamed quavers, a quaver, a crotchet
	-- (a spiral's and a Beam's strips, rows along the length, on black, added, in colour)
	cg_music_staff = { id = 139982355015583, black = true, from = SKILL_ART }, -- four wavy staff lines green to cyan, three little notes on them (seamless)
	cg_energy_tendrils = { id = 104541122526152, black = true, from = SKILL_ART }, -- a white-violet core line, purple lightning tendrils off both sides (seamless)
	cg_spiral_helix = { id = 105666736811488, black = true, from = SKILL_ART }, -- two blue ribbons of light winding round each other, two turns (seamless)
	cg_light_streaks = { id = 90406063882579, black = true, from = SKILL_ART }, -- thin cyan light streaks fanning from a white-hot point at the bottom (a spear's tip)
	-- (cg_trail_comet upside down: on a Beam the orb leads at the `to` end, its tail behind toward `from`)
	cg_trail_comet_down = { id = 118987328311588, black = true, from = SKILL_ART }, -- a bright orb at the bottom, a thin wavy tail thinning to wisps above
	-- (2 x 2, keyed off magenta with --pink so the pink stays whole, drawn normal, untinted, a random still frame each)
	cg_lotus_petals = { id = 82130761373826, from = SKILL_ART }, -- four loose pink lotus petals, white at their foot
	-- ChatGPT clips, 4 x 4 (clip_frames.py; magenta unmixed; --black: light on black to alpha):
	cg_smoke_plume_flip = { id = 116581474003595, from = SKILL_ART }, -- a white puff swells into a billowing cloud, thins into wisps, gone (tinted)
	cg_morpho_flip = { id = 127860839921068, from = SKILL_ART }, -- a blue morpho butterfly from above beating its wings shut and open, a loop (untinted)
	cg_spell_bubble_flip = { id = 87797891521452, from = SKILL_ART }, -- a spark grows into a swirling blue bubble on a ring, cracks, bursts into blue dust (untinted)
	-- skill.battle_focus redrawn (2026-11-16, the component pilot's fix queue): keyed off magenta (unmixed), greyscale,
	-- drawn normal so they read on snow as well as on a dark floor:
	cg_dust_swirl = { id = 134372859785418, from = SKILL_ART }, -- a whirlpool of billowing dust from above, five arms curling into an empty middle
	cg_stomp_ring = { id = 131875522639426, from = SKILL_ART }, -- a broken ring of billowing dust from above, pebbles thrown outward, an empty middle
	-- (2 x 2, one stone a cell, a random still frame each)
	cg_grit_chunks = { id = 133671867627404, from = SKILL_ART }, -- four crisp faceted stones with a dark rim: a slab, a wedge, a block, a shard
	-- (2 x 2, one streak a cell, white on black, added: each upright, a white-hot needle head at the top, a fading tail)
	cg_air_streaks = { id = 129369367526478, black = true, from = SKILL_ART }, -- four rushing-air streaks: straight, S-curved, split-tailed, short
	-- (the component pilot's fix queue item 2: cg_swirl_ring redrawn solid, keyed off magenta, greyscale)
	cg_wind_ring = { id = 102433403946400, from = SKILL_ART }, -- five billowing arcs of rushing air round an empty middle: white crests, grey bodies, dark trailing edges
	-- (fix queue item 3: cg_wind_ring's own shading through a navy - cobalt - white ramp, mirrored to turn the other way;
	-- the gusts drawn by ChatGPT in its style, keyed off magenta, through the same ramp: worn untinted)
	cg_wind_ring_cobalt = { id = 89738475688024, from = SKILL_ART }, -- cg_wind_ring in colour: white crests, deep cobalt bodies, navy trailing edges, mirrored
	cg_air_gusts = { id = 93380774311425, from = SKILL_ART }, -- 2 x 2: four wide billowing gusts of air, head up: straight, curling left, curling right, split tail; white crests, cobalt bodies, navy edges
	-- CGHOW wave 8 (2026-11-16). Beam and spiral strips, rows along the length (prepare_beam.py --turn), on black, added:
	cg_heal_wisps = { id = 86772073135062, black = true, from = SKILL_ART }, -- soft strands of light braiding over and under each other, veils and tiny sparkles between (seamless, tinted)
	cg_twist_ribbon = { id = 103261784783607, black = true, from = SKILL_ART }, -- a ribbon of light twisting about its length, two half turns pinched at the ends, ragged eroded edges (seamless, tinted)
	-- (a projectile's head laid along the flight, cut as cg_meteor_head: prepare_beam.py --turn --flip)
	cg_flame_orb_head = { id = 82881968285977, black = true, from = SKILL_ART }, -- a white-hot orb of fire at the BOTTOM (a head's front), a sheaf of thin curling flame wisps streaming up from it (colour)
	-- (one picture, square, white on black: a band of glowing grid squares standing upright, a bright line down its middle)
	cg_grid_band = { id = 109749687949676, black = true, from = SKILL_ART }, -- an upright band of glowing grid squares, ragged eroded sides, fading at the top and bottom
	-- (2 x 2, keyed off magenta (unmixed), drawn normal, untinted, a random still frame each)
	cg_ember_rocks = { id = 88768138208670, from = SKILL_ART }, -- four chunks of black volcanic rock with glowing orange cracks: a slab, a wedge, a block, a shard
	-- (clips, 4 x 4, clip_frames.py; the cube --black: its light to alpha, worn normal; the smoke unmixed off magenta)
	cg_cube_flip = { id = 73371530295790, from = SKILL_ART }, -- a glowing wire cube tumbling a quarter turn, pulsing bright twice, a loop (tinted)
	cg_shadow_swirl_flip = { id = 112279326694770, from = SKILL_ART }, -- a black puff twisting into a smoke swirl, thinning into tendrils, gone
	-- Origami Tempest (skills wave 5, 2026-11-23), drawn and designed by ChatGPT through tools/gpt (skill chatgpt-studio):
	-- solid pictures keyed off magenta (unmixed), worn untinted; the crease ring white on black, added
	origami_seal = { id = 87320072774466, from = SKILL_ART }, -- an ivory parchment charm, chamfered corners, a vermilion diamond knot, gold edging
	origami_fold_flip = { id = 124856947242065, from = SKILL_ART }, -- 2 x 2: that charm folding into a sharp-winged paper swallow (flat, half folded, bird, bird)
	origami_dart = { id = 123599082200090, from = SKILL_ART }, -- a paper swallow diving head down, wings swept back, vermilion swirl marks
	origami_bloom_flip = { id = 80768344883623, from = SKILL_ART }, -- 4 x 4: a paper dart bursts open into a giant folded fan flower, then shreds to scraps, gone
	origami_scraps = { id = 77769425297162, from = SKILL_ART }, -- 2 x 2: four paper scraps: a folded corner, a curling strip, a creased diamond, a torn shard
	origami_crease_ring = { id = 75172676382614, black = true, from = SKILL_ART }, -- a thin glowing ring with sharp folded crease spikes round it
	-- Polar Lockstep (skills wave 6, 2026-11-23), drawn and designed by ChatGPT through tools/gpt: solid steel pictures
	-- unmixed off magenta, worn untinted; the seam and the field mark white on black, added (tinted)
	polar_charge_flip = { id = 121770746801141, from = SKILL_ART }, -- 4 x 4: two steel blocks part, turn and become two tapered magnet poles side by side
	polar_rail = { id = 117425037920574, from = SKILL_ART }, -- one graphite steel pole plate, silver bevels, copper strips, its chamfered tip pointing DOWN
	polar_clamp_flip = { id = 83903466135976, from = SKILL_ART }, -- 4 x 4: two combs of steel teeth slide past, reverse, zip shut into a tall diamond lock, unlatch
	polar_splinters = { id = 112556045960768, from = SKILL_ART }, -- 2 x 2: a chipped steel tooth, a curled steel shaving, a steel rhombus, a bent copper tab
	polar_flux_seam = { id = 84579789136016, black = true, from = SKILL_ART }, -- a slender vertical diamond of broken glowing line segments, empty centre
	polar_field_mark = { id = 76703048606261, black = true, from = SKILL_ART }, -- top-down: two opposing broken bracket arcs, an empty centre
	-- Goo Lineage's charges, hits and passives lv1-lv3 (2026-11-25), drawn and designed by ChatGPT through tools/gpt
	-- (docs/vfx/plans/2026-11-25-goo-*.md): glow pictures white on black, added (tinted); solid ones unmixed off magenta
	goo_cleave_trace_flip = { id = 124714188813084, black = true, from = SKILL_ART }, -- 4 x 4: a thin crescent sword edge drawn out from a point to a full arc
	goo_guard_thorn = { id = 102503685481008, from = SKILL_ART }, -- one bone-white curved thorn, its point up and right
	goo_bramble_panel = { id = 87238634423386, from = SKILL_ART }, -- a shield of woven brown and green thorny branches, a few leaves, open weave
	goo_spectral_arrow = { id = 92165098179055, black = true, from = SKILL_ART }, -- one slim arrow pointing UP: narrow head, thin shaft, small fletching
	goo_snare_growth_flip = { id = 87802810800034, from = SKILL_ART }, -- 4 x 4: a pale vine sprouts, curls and grows leaves, rising from the bottom
	goo_snare_vine_strip = { id = 78220020334110, from = SKILL_ART }, -- one pale curling vine, bottom to top, a few small leaves
	goo_wood_splinters = { id = 133750572128240, from = SKILL_ART }, -- 2 x 2: four light wood splinters and shavings
	goo_mend_sun = { id = 139985629709437, black = true, from = SKILL_ART }, -- a soft heart at the centre of curling petal rays, a healing sun
	goo_holy_petal = { id = 98619484384839, black = true, from = SKILL_ART }, -- one glowing leaf-shaped petal, its tip UP, a soft midrib
	goo_ward_pearlglass = { id = 75842588772436, black = true, from = SKILL_ART }, -- a ring of glassy crescent arcs set with small pearls, empty centre
	goo_sanctuary_lotus_flip = { id = 126422654526499, black = true, from = SKILL_ART }, -- 4 x 4: a lotus opens from a bud to full bloom, seen from above
	goo_sanctuary_crown_flip = { id = 105645063014705, black = true, from = SKILL_ART }, -- 4 x 4: a pointed eight-petal star crown unfolds from a small star
	goo_lucky_clover = { id = 102514293020430, black = true, from = SKILL_ART }, -- one four-leaf clover, a short stem, soft glowing edges
	goo_guardian_pressure = { id = 91741495894602, black = true, from = SKILL_ART }, -- 4 x 4: a broken pressure crest swirls out from a dot to a wide open ring, then fades
	goo_guardian_hex_plate = { id = 77411470450591, black = true, from = SKILL_ART }, -- one flat-topped glass hexagon armour plate, bright bevelled rim, clear centre
	goo_guardian_wall_edge = { id = 92730848997389, black = true, from = SKILL_ART }, -- one thin horizontal threshold line with small diamond studs, ends tapered
	goo_guardian_bastion_seal = { id = 80689883817937, black = true, from = SKILL_ART }, -- top-down royal floor seal: a shield in a ring of crowns and scrollwork
	goo_guardian_bastion_pillar = { id = 128782699730809, black = true, from = SKILL_ART }, -- 4 x 4: a shaft of light rises from the floor, stands tall, thins away
	goo_volley_fan_flip = { id = 118268507161656, black = true, from = SKILL_ART }, -- 4 x 4: three arrows pointing UP fan out from one point at the bottom
	goo_rain_crown_flip = { id = 125151314144257, black = true, from = SKILL_ART }, -- 4 x 4: a ring of upward arrows rises round an ellipse, a crown of arrows
	goo_arcane_satellite = { id = 78042150530534, black = true, from = SKILL_ART }, -- one small arcane orb: a bright heart wrapped by two curling strands
	goo_arcane_swirl_a_clear = { id = 131352266716911, clear = true, from = SKILL_ART }, -- a broad violet energy stream curling up from the foot, clear above (--cut 0.95 --fade 0.55)
	goo_arcane_swirl_b_clear = { id = 119403054484967, clear = true, from = SKILL_ART }, -- three fine violet filaments weaving up from the foot, clear above (--gain 2.4)
	goo_heat_curl_flip = { id = 136391792543716, black = true, from = SKILL_ART }, -- 4 x 4: a faint curl of heat haze rising and fading
	goo_broken_heart_flip = { id = 96841586966727, black = true, from = SKILL_ART }, -- 4 x 4: a heart outline appears, cracks down the middle, splits and fades
	goo_glass_shard = { id = 122506724748277, from = SKILL_ART }, -- one curved pale glass shard, bright edges, a drip of green liquid at its foot
	goo_acid_puddle = { id = 125591346858852, from = SKILL_ART }, -- a bright green acid puddle from above, glossy, bubbles and droplets round it
	goo_taunt_exclamation = { id = 116589797444109, black = true, from = SKILL_ART }, -- one bold tilted "!" with a spiky anger burst of six rays behind it
	-- the barrage orb's broad strips: the flame wisps' strip (cg_flame_wisp_strip) baked violet, filling the strip's whole
	-- width as the flame orb's does (clear_paint --cut 0.95 --fade 0.55 --tint 175 95 255); the swirl_a/b paints are a
	-- thin curl in an empty square and read as lines on the strip
	goo_arcane_wisp_strip_clear = { id = 138198340527712, clear = true, from = SKILL_ART }, -- violet curling energy strands up the whole strip, clear between, dying out over the upper half
	-- CGHOW wave 10 (2026-11-28, docs/vfx/plans/2026-11-28-cghow-wave10.md), drawn by ChatGPT through tools/gpt.
	-- Keyed off magenta (unmixed), drawn normal, untinted:
	cg_logo_emblem = { id = 82045185991421, from = SKILL_ART }, -- a white emblem disc, a dark charcoal comet crest (a round head, three sweeping tails), a dark rim
	-- (4 x 4, --pink --trim 2, a random still piece each: the projected trail's splats)
	cg_projected_scene = { id = 85434241682520, from = SKILL_ART }, -- sixteen ragged sponge-edged splats, each a window onto one painted fantasy scene (blossom, sky, temple, portal, grass)
	-- (the splats' own edges, white on black, added: rim_from_alpha.py)
	cg_projected_rim = { id = 114416758623668, black = true, from = SKILL_ART }, -- 4 x 4: the ragged outline of each projected splat
	-- (the projected trail redone as a tear onto another world, 2026-11-29, docs/vfx/plans/2026-11-29-projected-trail-rift.md:
	-- one band drawn on green, unmixed, feathered, tiled and stored turned by band_cut.py: its rows along the trail, the
	-- band's top edge the right column)
	cg_rift_world = { id = 119974185602667, from = SKILL_ART }, -- another world seen through a torn band: a violet nebula, a big moon, pink and gold clouds, floating islands, a white temple with a waterfall; ragged soft borders
	-- (MOVING: the same world with its borders billowing and curling, warped into a 32-frame loop by band_flow.py, the
	-- borders rolling like liquid and the curls winding while the world in the middle stands still; 256 x 768, turned)
	cg_rift_live = {
		id = 119718123038699,
		from = SKILL_ART,
		fps = 20,
		frames = {
			119718123038699,
			111736731332011,
			94444495694448,
			115717774436016,
			105715572792988,
			76268403773235,
			98189882229800,
			70409258202478,
			125460186765043,
			136369500484421,
			88470403437817,
			70805915351279,
			110222055964983,
			90564094858876,
			97838797906800,
			125580571837603,
			78155521324663,
			131205390740942,
			129181005497173,
			128817420073320,
			79877779689849,
			111873157747900,
			111588783689580,
			120177834636185,
			110414244491313,
			85727822861219,
			123203373887584,
			125389245421002,
			75563513980692,
			82706294480504,
			98316095050917,
			131948923426846,
		},
	},
	-- (its outline in step with it, white on black, added; half the size, it is a soft line)
	cg_rift_live_edge = {
		id = 79267364068313,
		black = true,
		from = SKILL_ART,
		fps = 20,
		frames = {
			79267364068313,
			123996508788458,
			89176405559826,
			126090368978987,
			137780140165972,
			137405751220943,
			112646511718069,
			110624438024245,
			90843412722849,
			105654040486011,
			92204204873767,
			106642998799437,
			139843005328907,
			123028950289689,
			119673185739545,
			112923110230160,
			133924770629648,
			114287815434719,
			137513004191164,
			102042721985686,
			101746664558807,
			76191369963538,
			92185665583470,
			92192372631987,
			94858962611287,
			96642120234465,
			102743109081868,
			88882022601087,
			87346179451091,
			82186016204032,
			76710482372072,
			122271038824773,
		},
	},
	-- (a Trail's strips, rows along the length, the head at the top: prepare_beam.py --turn; on black, added, tinted)
	cg_logo_flame_strip = { id = 70916158464386, black = true, from = SKILL_ART }, -- a thick band of white fire, solid at the top, breaking into ragged wispy tongues toward the bottom
	cg_rocket_trail_strip = { id = 102204379702055, black = true, from = SKILL_ART }, -- a thin white-hot core line in fine streaks and a soft glow, the same all along (seamless)
	cg_fireball_streak = { id = 128823059642471, black = true, from = SKILL_ART }, -- a soft round blob of light at the top, smudged flame streaks pulled down from it, fading
	-- (a 4 x 4 loop, light on black turned to alpha: clip_frames.py --black; untinted)
	cg_fireball_flip = { id = 121627417075146, from = SKILL_ART }, -- a fireball's core: a white-yellow centre in an orange-red swirl licking outward, turning
	-- Celestial Beam (2026-11-29), ChatGPT art for CGHOW's celestial beam: the aperture and its dissolving echoes on
	-- black (worn untinted); two ray curtains for the Tube, bright at the ring, fading downward (clear_paint.py --cut 1)
	cg_celestial_ring = { id = 115385431807173, black = true, from = SKILL_ART }, -- a thin irregular white-cyan ring of light from above, an empty middle (1024)
	cg_celestial_ring_dissolve = { id = 89817877189704, black = true, from = SKILL_ART }, -- 4 x 4: that ring breaking into fading arcs
	cg_celestial_outer_paint_clear = { id = 136152609982810, clear = true, from = SKILL_ART }, -- uneven pale white-blue light shafts from the top edge, black gaps, clear below (--tint 230 247 255 --gain 1.1 --cut 1 --fade 0.015)
	cg_celestial_inner_paint_clear = { id = 79026322756438, clear = true, from = SKILL_ART }, -- softer broad pale shafts, fading in under the top, clear below (--tint 215 238 255 --gain 0.65 --cut 0.98 --fade 0.08)
	-- (the ring's donut, Models.Torus: the ring's own art and the electric ring's unrolled, tools/torus_paint.py)
	cg_celestial_torus_clear = { id = 91678672699923, clear = true, from = SKILL_ART }, -- strands of cg_celestial_ring four times round a donut, clear between (--floor 0.45 --gain 1.4 --rows 110 --tint 200 240 255)
	cg_celestial_ring_strip = { id = 123902633947211, black = true, from = SKILL_ART }, -- cg_celestial_ring unrolled, standing on end (a spiral's Beam: the ring's glowing core)
	cg_celestial_arcs_f1_clear = { id = 111973493061808, clear = true, from = SKILL_ART }, -- frames 1 to 6 of a flicker: cg_electric_ring unrolled (--frames 6 --band 90 --rows 120 --tint 205 238 255 --gain 1.3)
	cg_celestial_arcs_f2_clear = { id = 70685861619093, clear = true, from = SKILL_ART },
	cg_celestial_arcs_f3_clear = { id = 135936714805665, clear = true, from = SKILL_ART },
	cg_celestial_arcs_f4_clear = { id = 101073803886487, clear = true, from = SKILL_ART },
	cg_celestial_arcs_f5_clear = { id = 70506735866489, clear = true, from = SKILL_ART },
	cg_celestial_arcs_f6_clear = { id = 70664253004548, clear = true, from = SKILL_ART },
}

-- The pictures of the packs that the baker met (tools/bake.luau writes them here: `lune run tools/bake.luau`). Each is
-- named by what it shows, looked at in the packs' contact sheet.
Textures.Packs = require(if script then script.Parent.PackTextures else "./PackTextures")

for key, entry in Textures.Packs do
	if Textures.Images[key] == nil then
		Textures.Images[key] = entry
	end
end

-- (the black-backed ids of the packs, measured by Egg Heist: PetVfx.BlackBacked; any id here is drawn additive)
Textures.BlackIds = {
	[131500085377698] = true,
	[1053548563] = true,
	[1084975295] = true,
	[10365550877] = true,
	[10553903882] = true,
	[11037291253] = true,
	[11037538087] = true,
	[11183842680] = true,
	[11499447365] = true,
	[12390063093] = true,
	[12685367098] = true,
	[12761854004] = true,
	[12781800668] = true,
	[13621165663] = true,
	[13622785046] = true,
	[14111022442] = true,
	[14524175849] = true,
	[15020647902] = true,
	[16937144632] = true,
	[16951208736] = true,
	[17067057050] = true,
	[17087448166] = true,
	[17087712772] = true,
	[17087733793] = true,
	[17088300017] = true,
	[6280384227] = true,
	[7417144556] = true,
	[8068783649] = true,
	[8943878058] = true,
	[9035707329] = true,
	[9541055154] = true,
	[9572518235] = true,
}

local overrides = {}

-- A game's own uploads in place of the library's: { key = id }.
function Textures.override(map)
	for key, id in map or {} do
		overrides[key] = id
	end
end

function Textures.get(key)
	return Textures.Images[key]
end

-- A picture an effect brings with it (a packaged effect carries its own: `assets.textures`, packages/): kept only when
-- the key is new, so the library's own entry and a game's override always win.
function Textures.add(key, entry)
	if Textures.Images[key] == nil and type(entry) == "table" and entry.id ~= nil then
		Textures.Images[key] = entry
	end
end

local function idOf(key)
	local entry = Textures.Images[key]
	if overrides[key] ~= nil then
		return overrides[key]
	end
	return entry and entry.id
end

-- The content string of a key ("rbxassetid://123" or an engine path), "" when the key is unknown.
function Textures.url(key)
	local id = idOf(key)
	if type(id) == "number" then
		return "rbxassetid://" .. tostring(id)
	end
	return id or ""
end

-- The urls of a MOVING picture (`frames`: ids in order, the first one `id`; `fps` a second) and its fps, nil for a
-- still one. A trail band wears them one after another (Roblox cannot scroll or flip a Trail's picture); anything else
-- shows the first. A game's own upload in the key's place is a still picture.
function Textures.frames(key)
	local entry = Textures.Images[key]
	if not entry or not entry.frames or overrides[key] ~= nil then
		return nil
	end
	local urls = {}
	for index, id in entry.frames do
		urls[index] = "rbxassetid://" .. tostring(id)
	end
	return urls, entry.fps or 10
end

-- Whether a key's picture is drawn on black (see `black` above).
function Textures.isBlack(key)
	local entry = Textures.Images[key]
	if not entry then
		return false
	end
	if entry.black then
		return true
	end
	return type(entry.id) == "number" and Textures.BlackIds[entry.id] == true
end

-- Whether a key's picture is a see-through shell's (see `clear` above).
function Textures.isClear(key)
	local entry = Textures.Images[key]
	return entry ~= nil and entry.clear == true
end

-- The floor art of auras (rune circles, sigils, an element's ground pattern): one aura wears each (the tests check it).
-- New ones are named `floor_<element>`; these are the packs' circles from before that rule.
Textures.FloorPacks =
	{ rune_circle = true, rune_circle_violet = true, rune_ring_ornate = true, rune_ring_broken = true }

function Textures.isFloor(key)
	return Textures.FloorPacks[key] == true or string.sub(key, 1, 6) == "floor_"
end

-- The key of an id, nil when no entry has it (the baker uses it).
function Textures.keyOf(id)
	for key, entry in Textures.Images do
		if entry.id == id then
			return key
		end
	end
	return nil
end

return Textures
