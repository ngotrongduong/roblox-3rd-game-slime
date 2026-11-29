-- The library's skinned 3D models: a serpent's whole body as one MeshPart, bent along its loop by its bones.
--
-- A MODEL (rigged in Blender, uploaded by Studio's Import 3D; its source GLB in models/<key>.glb):
--   mesh      the MeshPart's mesh asset id (no texture: drawn in the effect's colour, as `look`)
--   look      the Material it is drawn in ("ForceField": a see-through hologram, lit at its edges)
--   fill      (optional) the transparency of a Neon copy of the body under it, bent by the same bones: a faint solid
--             body, so the hologram still reads over a bright sky
--   length    studs from snout to tail tip at scale 1; snout: where the snout is on the part's Z (its head looks +Z)
--   root      the Root bone's place in the part; bones: spine bones S01.. under Root, the first at Z `first`, each
--             `step` studs behind the one before, all turned by `turn` (the import's rest rotation, row by row)
--   legs      { name, bone (the spine bone it hangs from), at (its place in that bone's frame), phase (share of a
--             stroke), swing (degrees forward and back), spread (degrees out from the body and in), period (seconds of
--             one stroke) }: a leg's bone, holding the leg rigidly from its shoulder, clawing as the serpent flies
--   wave      (optional) the body swimming up and down along its own path: { height (studs each way), length (studs
--             of one wave), period (seconds) }; the wave runs from the head back to the tail, small at the head
--   head      (optional) the head looking about on its own: { bones (how many spine bones from the snout turn with
--             it, about the next one), yaw, pitch (degrees each way), period (seconds of one look) }
--   tail      (optional) the tail swishing side to side: { bones (spine bones at the end), sway (studs each way at
--             the tip), length (studs of one swish), period (seconds) }
--   (lengths in the model's studs at scale 1)
--   area      square studs it covers (Budget)
local Models = {}

Models.list = {
	-- The owner's Crimson Sky Serpent (Meshy, 2026-11-08): a long eastern dragon made straight, four legs folded back
	-- for flight (docs/vfx/models.md)
	crimson_serpent = {
		mesh = 121014246534797,
		look = "ForceField",
		fill = 0.85,
		length = 14,
		snout = 7,
		root = { 0.0068, 0.5566, 0.0027 },
		bones = 24,
		first = 5.5935,
		step = 0.535317,
		turn = { -1, 0, 0, 0, 0, -1, 0, -1, 0 },
		-- (the arms claw quick and wide, the hind legs kick slower and close to the body)
		legs = {
			{
				name = "FrontL",
				bone = 5,
				at = { -0.7614, -0.0119, 0.2665 },
				phase = 0,
				swing = 28,
				spread = 16,
				period = 1.3,
			},
			{
				name = "FrontR",
				bone = 5,
				at = { 0.7614, -0.0119, 0.2665 },
				phase = 0.5,
				swing = 28,
				spread = 16,
				period = 1.3,
			},
			{
				name = "HindL",
				bone = 13,
				at = { -0.7614, -0.0309, 0.2665 },
				phase = 0.25,
				swing = 16,
				spread = 7,
				period = 1.9,
			},
			{
				name = "HindR",
				bone = 13,
				at = { 0.7614, -0.0309, 0.2665 },
				phase = 0.75,
				swing = 16,
				spread = 7,
				period = 1.9,
			},
		},
		-- (gentle slopes: a bone pushed off its path parts from the next, about 8% at the steepest)
		wave = { height = 0.5, length = 8, period = 1.7 },
		head = { bones = 3, yaw = 18, pitch = 10, period = 3.6 },
		tail = { bones = 9, sway = 0.4, length = 8, period = 1.4 },
		area = 20,
	},
}

-- A STATUE: a still textured MeshPart a one-shot's `bodies` stand in the world (the owner's own model, Tripo, 2026-11-14;
-- tools/blender/knight_prepare.py, models/guardian/guardian_knight_owner.glb, uploaded by Open Cloud as a Model):
--   mesh      the MeshPart's mesh asset id
--   texture   its picture's asset id (the MeshPart's TextureID: an import's picture is not carried by the mesh)
--   size      the MeshPart's size at scale 1 (studs); its middle is the part's middle, its feet the bottom
--   facing    degrees about up that turn its front to the play's -z (the way a caster faces); set by looking at it
--   look      (optional) the Material it is drawn in instead of its picture: "ForceField", a see-through ghost lit at its
--             edges (a picture on a ForceField turns to flowing streaks, lesson 314); the body's `color` tints it
--   fill      (with `look`) the transparency of a faint Neon copy under it, so the ghost still reads over a bright floor
--   paint     (with `look` and `fill`) a picture's asset id painted on the Neon copy by the mesh's UVs, its colours kept
--             (the picture's bottom at the model's foot): a wall of light bright at its foot, gone at its top
--   clear     (instead of `look`) a see-through SHELL: a Textures key of a CLEAR picture (tools/clear_paint.py) worn
--             on one Neon part a hair see-through: only its light shows, never its body or its top edge (the owner,
--             2026-11-15, lesson 338); its colours are kept
--   hinge     (optional) { x, y, z }: the model's FOOT in the part's own frame at scale 1 (studs from its middle), the
--             point a petal is turned about: a body's `bloom` clones it round a flower (tools/blender/lotus.py prints it
--             in the frame Roblox gives the part: Import 3D brings a GLB in turned half round about up, so Blender's
--             x and depth come in negated, lesson 358); a bloom turns each petal by `facing` about this foot, so the
--             petal's inside faces the flower's middle. A projectile's `model` is held by it on the flying point (the
--             orb a swirl strip winds back from, tools/blender/swirl_strip.py)
--   pitch     (optional, a projectile's `model`) degrees about its X that lay it along the flight after `facing`: a model
--             made standing up, its nose up its Y, flies nose first with -90 (its front is -z; 90 flew it tail first,
--             the 2026-11-28 shots with its trail showing)
--   statue   true: no bones, no `area` (Schema's serpents refuse it)
Models.list.guardian_knight = {
	mesh = 85240162598491,
	texture = 81879877784190,
	look = "ForceField",
	fill = 0.88,
	size = { 6.529, 9, 3.17 },
	facing = 0,
	statue = true,
}
-- The stock's own creatures (monsters/MonsterKit.rbxm, MonsterLib), worn as ghosts: the meshes come in one stud tall at
-- most; their sizes here are those at scale 1 (a spirit wolf six studs long, a golem eight tall). Both look along -z.
Models.list.ember_wolf = {
	mesh = 121775813364029,
	look = "ForceField",
	fill = 0.88,
	size = { 4.673, 5.324, 6 },
	facing = 0,
	statue = true,
}
Models.list.totem_golem = {
	mesh = 130444144834997,
	look = "ForceField",
	fill = 0.86,
	size = { 6.683, 8, 2.796 },
	facing = 0,
	statue = true,
}

-- CGHOW's flower (uQhhDxT4scI, 2026-11-15): ONE real lotus petal (its outline and colours ChatGPT's photoreal petal,
-- bent as a boat with a hooded tip: tools/blender/lotus.py, models/lotus_petal.glb, Studio Import 3D), its foot the
-- hinge a body's `bloom` turns it about; and the flower's middle, the seed pod in its skirts of stamens, painted from
-- above (textures/fx/lotus_pod.png, its blue between the stamens see-through)
Models.list.lotus_petal = {
	mesh = 110979780640559,
	texture = 102611017120476,
	size = { 1.1576, 1.9505, 0.435 },
	hinge = { 0.0008, -0.9737, -0.2115 },
	facing = 180,
	statue = true,
}
Models.list.lotus_pod = {
	mesh = 95780843910522,
	texture = 83552641363742,
	size = { 1.2416, 0.7387, 1.2416 },
	facing = 0,
	statue = true,
}

-- CGHOW's spawn cylinder (yl_er-KCQU0, 2026-11-15): an open tube, its walls both ways (tools/blender/tube.py,
-- models/tube.glb, Studio Import 3D), a see-through shell wearing the green curtain, clear above
Models.list.spawn_tube = {
	mesh = 90373498490636,
	clear = "cg_spawn_wall_paint_clear",
	size = { 2.756, 2.6, 2.756 },
	facing = 0,
	statue = true,
}

-- CGHOW's ice spikes (-AM7QtT7vuo, 2026-11-15): two rows of faceted crystals leaning out from a ring, a crown of
-- icicles (tools/blender/ice_crown.py, models/ice_crown.glb, Studio Import 3D), its copy painted frost to deep blue
Models.list.ice_crown = {
	mesh = 108260410217344,
	look = "ForceField",
	fill = 0.4,
	paint = 121231241479553,
	size = { 5.609, 2.411, 5.458 },
	facing = 0,
	statue = true,
}

-- CGHOW wave 6 (2026-11-15). His panned, eroding cylinder: the spawn tube's mesh again, a see-through shell wearing a
-- body breaking up into embers (the teleport)
Models.list.teleport_tube = {
	mesh = 90373498490636,
	clear = "cg_teleport_tube_paint_clear",
	size = { 2.756, 2.6, 2.756 },
	facing = 0,
	statue = true,
}
-- His heart ships (7sh9ja9L_NE): a heart outline drawn up into open walls (tools/blender/heart_tube.py,
-- models/heart_tube.glb, Studio Import 3D), a see-through shell wearing glossy pink walls, clear above
Models.list.heart_tube = {
	mesh = 124299072901597,
	clear = "cg_heart_tube_paint_clear",
	size = { 2.288, 1.6, 2.068 },
	facing = 0,
	statue = true,
}
-- His crack with rays (bm_Tv_MyNhE): branching cracks with jagged walls of rays on them (tools/blender/crack_rays.py,
-- models/crack_rays.glb, Studio Import 3D), in pink and in mint
Models.list.crack_rays_pink = {
	mesh = 136676610637392,
	clear = "cg_rays_pink_paint_clear",
	size = { 6.004, 1.599, 2.681 },
	facing = 0,
	statue = true,
}
Models.list.crack_rays_mint = {
	mesh = 136676610637392,
	clear = "cg_rays_mint_paint_clear",
	size = { 6.004, 1.599, 2.681 },
	facing = 0,
	statue = true,
}
-- The clip workflow's first new part (2026-11-28): a ring wall of water whose rim breaks into ten points, a droplet
-- over each (tools/blender/water_crown.py, models/water_crown.glb, Studio Import 3D), wearing wave_wall on its side
-- (burst.water_crown)
Models.list.water_crown = {
	mesh = 77463023941806,
	clear = "water_crown_wall_clear",
	size = { 6.736, 3.085, 6.616 },
	facing = 0,
	statue = true,
}
-- CGHOW wave 8 (2026-11-16). His Energy Burst's cage (F4p7Tf8Jv_0): five rough rings at their own tilts round one
-- middle, the tube thicker and thinner round each ring (tools/blender/ring_cage.py, models/ring_cage.glb, Studio Import
-- 3D), in a ChatGPT picture of charred rock with a few glowing cracks (textures/fx/cg_char_ring.png); a body that
-- spins and swells (`spin`, `grow`)
Models.list.ring_cage = {
	mesh = 94160462561388,
	texture = 127106549669177,
	size = { 1.966, 2.011, 1.917 },
	facing = 0,
	statue = true,
}
-- His Orb Trails' swoosh (Ulf_k8w_bBA, a Maya mesh): ONE twisted strip winding a turn back round the orb's line, flaring
-- from a small ring at its head (tools/blender/swirl_strip.py, models/swirl_strip.glb, Studio Import 3D); an orb wears
-- it many times over, each copy its own size, `stretch` (long and gently wound, or short and tight), `paint` (other
-- streaks: none repeats), `turn` and `spin` (the owner's reading of his effect, 2026-11-16). A see-through shell; its
-- own paint a ChatGPT strip of curling flame, white-hot at the head, fading out over the tail; held at the orb (its
-- hinge: the strip's origin), front -z; a projectile's `model`. Any element's orb is the same strip in its own pictures.
Models.list.swirl_strip = {
	mesh = 78476607009498,
	clear = "cg_flame_wisp_strip_clear",
	size = { 2.062, 2.025, 4.011 },
	hinge = { -0.0191, 0.063, -1.752 },
	facing = 0,
	statue = true,
}
-- CGHOW wave 9 (9gLWxlKCdIs, his energy shield, 2026-11-23): the aura dome's open half sphere as a burst's body,
-- wearing the fire tornado's streaks (white-yellow at the rim on the floor, dark red and clear towards the top); and
-- the tornado's twisted funnel drawn up into a tall narrow pillar wearing the flame wisps' curling strands, clear
-- between, so its strands wind up it as spirals while it spins
Models.list.fire_dome = {
	mesh = 117271829701905,
	clear = "cg_fire_funnel_paint_clear",
	size = { 2, 1, 2 },
	facing = 0,
	statue = true,
}
Models.list.fire_spiral = {
	mesh = 75965121013498,
	clear = "cg_flame_wisp_strip_clear",
	size = { 2.4, 7, 2.4 },
	facing = 0,
	statue = true,
}

-- The Alchemist's thrown flasks (Goo Lineage, 2026-11-25): a round-bottomed flask with a long neck (a free Creator Store
-- mesh, "Potion" 4787334062 by evoquarium, no scripts; it has no UVs, so it wears no picture). Worn twice as a projectile
-- `model`: the flask in ForceField, a glass shell lit at its edges, and the same mesh smaller in Neon, the potion
-- glowing inside it; each flier's `color` tints them (acid green, tonic pink, curse violet). Checked in Studio: in
-- Glass the Neon inside does not show; in ForceField it does.
Models.list.goo_flask_glass = {
	mesh = 4787334009,
	look = "ForceField",
	size = { 0.893, 1.2, 0.893 },
	facing = 0,
	statue = true,
}
-- CGHOW's rocket trail (I8hHeM6qn0Y, 2026-11-28): a plain rocket with four fins and a pointed nose (a free Creator Store
-- mesh, "Rocket Missile" 1837432213 by ShahDarius, no scripts, no picture), made standing up and laid along the flight
-- by its pitch; drawn white, his rocket's emissive white body (skill.cghow_rocket_trail)
Models.list.rocket_missile = {
	mesh = 1837432186,
	look = "SmoothPlastic",
	size = { 1.07, 3, 1.07 },
	-- (held at its nozzle: the rocket flies ahead of the flying point, its trail leaving from its tail)
	hinge = { 0, -1.45, 0 },
	facing = 0,
	pitch = -90,
	statue = true,
}
Models.list.goo_flask_potion = {
	mesh = 4787334009,
	look = "Neon",
	size = { 0.893, 1.2, 0.893 },
	facing = 0,
	statue = true,
}

-- The library's swimming fish: small skinned MeshParts in their own painted texture, worn by an aura's `swimmers`
-- (Builder: each rides its orbit head first, its tail sweeping side to side).
--
-- A FISH (rigged by tools/blender/fish_rig.py, first in Goo Lineage, uploaded as one Model; its source in models/fish/):
--   mesh      the MeshPart's mesh asset id
--   texture?  its picture's id (a packaged effect's fish carry it); else Models.FishTexture (one file shares one picture)
--   size      the MeshPart's size at scale 1, its snout toward -Z (the front), its back up
--   bones     its spine, snout to tail: each bone's rest frame in the part (point, X axis, Y axis, 9 numbers), as
--             Roblox's import binds the skin to them; the client makes them, named `<key>_0`, `<key>_1`, ...
Models.FishTexture = 95909658020180
Models.fish = {
	-- The owner's decorative fish (2026-11-11): eight fancy goldfish with long fan tails, four on dark bodies (a moon, gold
	-- swirls, cherry blossoms, silver curls) and four on pale ones (ice blue, cream and gold, blossom pink, lilac)
	moon_ink = {
		mesh = 82627304127796,
		size = { 0.2251, 0.1021, 0.2319 },
		bones = {
			{ 0, -0.0199, -0.116, 1, 0, 0, 0, 0.0715, 0.9974 },
			{ 0, -0.014, -0.0348, 1, 0, 0, 0, 0.0648, 0.9979 },
			{ 0, -0.011, 0.0116, 1, 0, 0, 0, 0.2795, 0.9601 },
			{ 0, 0.0025, 0.058, 1, 0, 0, 0, -0.1721, 0.9851 },
		},
	},
	gold_ink = {
		mesh = 93052271190071,
		size = { 0.2148, 0.1045, 0.2275 },
		bones = {
			{ 0, -0.0195, -0.1138, 1, 0, 0, 0, 0.0153, 0.9999 },
			{ 0, -0.0182, -0.0341, 1, 0, 0, 0, 0.2627, 0.9649 },
			{ 0, -0.0058, 0.0114, 1, 0, 0, 0, -0.0742, 0.9972 },
			{ 0, -0.0092, 0.0569, 1, 0, 0, 0, 0.4758, 0.8796 },
		},
	},
	sakura_ink = {
		mesh = 121342531636735,
		size = { 0.229, 0.1021, 0.2319 },
		bones = {
			{ 0, -0.014, -0.116, 1, 0, 0, 0, -0.0019, 1 },
			{ 0, -0.0142, -0.0348, 1, 0, 0, 0, 0.0805, 0.9968 },
			{ 0, -0.0104, 0.0116, 1, 0, 0, 0, 0.121, 0.9927 },
			{ 0, -0.0048, 0.058, 1, 0, 0, 0, 0.2701, 0.9628 },
		},
	},
	silver_ink = {
		mesh = 101041736082859,
		size = { 0.2148, 0.1045, 0.2275 },
		bones = {
			{ 0, -0.0197, -0.1138, 1, 0, 0, 0, 0.0228, 0.9997 },
			{ 0, -0.0179, -0.0341, 1, 0, 0, 0, 0.2763, 0.9611 },
			{ 0, -0.0048, 0.0114, 1, 0, 0, 0, 0.0057, 1 },
			{ 0, -0.0045, 0.0569, 1, 0, 0, 0, 0.2657, 0.9641 },
		},
	},
	frost_white = {
		mesh = 86616017924613,
		size = { 0.2266, 0.1099, 0.2314 },
		bones = {
			{ 0, -0.0133, -0.1157, 1, 0, 0, 0, -0.0752, 0.9972 },
			{ 0, -0.0194, -0.0347, 1, 0, 0, 0, 0.1875, 0.9823 },
			{ 0, -0.0106, 0.0116, 1, 0, 0, 0, 0.2394, 0.9709 },
			{ 0, 0.0008, 0.0579, 1, 0, 0, 0, 0.2144, 0.9767 },
		},
	},
	cream_gold = {
		mesh = 115026543022654,
		size = { 0.2271, 0.1089, 0.2344 },
		bones = {
			{ 0, -0.014, -0.1172, 1, 0, 0, 0, -0.0009, 1 },
			{ 0, -0.014, -0.0352, 1, 0, 0, 0, 0.1279, 0.9918 },
			{ 0, -0.008, 0.0117, 1, 0, 0, 0, 0.1176, 0.9931 },
			{ 0, -0.0024, 0.0586, 1, 0, 0, 0, -0.124, 0.9923 },
		},
	},
	blossom_pink = {
		mesh = 140482603841354,
		size = { 0.2344, 0.104, 0.229 },
		bones = {
			{ 0, -0.0134, -0.1145, 1, 0, 0, 0, -0.0254, 0.9997 },
			{ 0, -0.0154, -0.0344, 1, 0, 0, 0, 0.1885, 0.9821 },
			{ 0, -0.0067, 0.0115, 1, 0, 0, 0, 0.1242, 0.9923 },
			{ 0, -0.0009, 0.0573, 1, 0, 0, 0, -0.0594, 0.9982 },
		},
	},
	lilac_white = {
		mesh = 71380294033098,
		size = { 0.2275, 0.1128, 0.2222 },
		bones = {
			{ 0, -0.0114, -0.1111, 1, 0, 0, 0, -0.0437, 0.999 },
			{ 0, -0.0148, -0.0333, 1, 0, 0, 0, 0.2953, 0.9554 },
			{ 0, -0.001, 0.0111, 1, 0, 0, 0, -0.0343, 0.9994 },
			{ 0, -0.0026, 0.0555, 1, 0, 0, 0, -0.073, 0.9973 },
		},
	},
}

-- An aura's `dome`: an open half sphere of radius 1 (a 2 x 1 x 2 MeshPart, its rim at the bottom), UVs wrapping the
-- picture twice round it and from the rim up to the top (tools/blender/dome.py, models/dome.glb, Studio Import 3D)
Models.Dome = 117271829701905

-- An aura's `dome` with model "Tornado": an open twisted funnel, foot at the bottom, 2 studs high, top radius 1 (a
-- 2 x 2 x 2 MeshPart), an inner wall too, UVs wound up it (tools/blender/tornado.py, models/tornado.glb, Import 3D)
Models.Tornado = 75965121013498

-- An aura's `dome` with model "Tube": the spawn tube's open cylinder, foot at the bottom, its walls both ways (a
-- 2.756 x 2.6 x 2.756 MeshPart as Import 3D sized it), UVs wrapping three times round, from the foot to the top
-- (tools/blender/tube.py); CGHOW's panned cylinders of a lasting aura (his death energy, 2026-11-15). AS A DOME the
-- engine creates it at 2.12 x 2 x 2.12: `radius` R stands 2 R high and 2.12 R across (measured 2026-11-29)
Models.Tube = 90373498490636

-- An aura's `torus`: a donut lying flat, its tube's middle 1 from the axis and the tube 0.085 thick (a 2.17 x 0.166 x
-- 2.17 MeshPart as the engine makes it, measured), UVs once round the ring and once round the tube
-- (tools/blender/torus.py, models/torus.glb, Studio Import 3D 2026-11-29)
Models.Torus = 130261778202076

-- A model an effect brings with it (a packaged effect: `assets.models`): kept only when the key is new.
function Models.add(key, entry)
	if Models.list[key] == nil and type(entry) == "table" and entry.mesh ~= nil then
		Models.list[key] = entry
	end
end

-- A fish an effect brings with it (a packaged effect: `assets.fish`, each with its `texture`): kept only when new.
function Models.addFish(key, entry)
	if Models.fish[key] == nil and type(entry) == "table" and entry.mesh ~= nil then
		Models.fish[key] = entry
	end
end

-- A projectile's 3D statues as a list: its `model` is one { model = key, ... } or a list of them.
function Models.fliers(projectile)
	local model = projectile.model
	if model == nil then
		return {}
	end
	return if model.model ~= nil then { model } else model
end

function Models.boneName(index)
	return string.format("S%02d", index)
end

return Models
