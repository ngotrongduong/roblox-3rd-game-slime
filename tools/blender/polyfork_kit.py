# The Polyfork models the owner approved for the village (2026-11-25, "Duyệt theo đề xuất", from
# art/library/polyfork/preview_batch1.jpg; polyfork.dev, free for commercial use, meshes CC BY 4.0) turned into kit
# pieces: each GLB (flat vertex colours on one material) is split by colour into one mesh a colour, at most MAXCOL,
# named <Key>_<Slot> (the slot's name picks its material in the game: Wood is wood, the rest goes matte by its colour,
# server/Matte), at its real size in studs (1 m = 2.857), the front to Blender +Y (Roblox -Z), the foot's middle at 0.
# Out: art/models/polyfork/blender/<Key>.fbx and .png (tools/kit/upload_village_pieces.js sends them up), and
# src/shared/ConfigPolyforkKit.luau (the kit rows, `mesh = 0` until the upload writes the ids).
# Run: tools/blender/polyfork_kit.ps1.
import colorsys
import json
import math
import os
import sys

os.environ["LANDMARK_BODIES"] = "NONE"
sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402
import granary_pieces as G  # noqa: E402

S = 2.857
LIB = "C:/Roblox 3rd game/art/library/polyfork/"
FARM = LIB + "kit-cozy-farm-cc979f/"
NAT = LIB + "kit-nature-forest-kit-f29d6a/"
MINE = LIB + "kit-mining/"
G.OUT = "C:/Roblox 3rd game/art/models/polyfork/blender/"
CONFIG = "C:/Roblox 3rd game/src/shared/ConfigPolyforkKit.luau"
IDS = "C:/Roblox 3rd game/art/models/village_ids.json"  # (tools/kit/upload_village_pieces.js writes it)
MAXCOL = 6
# key, file, scale, painted (its green parts are painted timber, not leaves), copies (a clump of several: x, y metres,
# turn degrees, scale)
PIECES = [
	("PfParkBench", LIB + "park-bench-dc8b62.glb", 1, True, None),
	("PfWell", NAT + "stone-well.glb", 1, True, None),
	("PfFlowerBed", FARM + "flower-bed.glb", 1, True, None),
	("PfSunflower", FARM + "sunflower.glb", 1, False, None),
	("PfBirdhouse", NAT + "birdhouse-post.glb", 1, True, None),
	# (one stem read as a stray weed on a lawn, 2026-11-25: a clump of four)
	("PfWildflowers", NAT + "wildflower.glb", 1.4, False, [(0, 0, 0, 1), (0.16, 0.1, 80, 0.85), (-0.12, 0.14, 160, 0.9), (0.03, -0.16, 250, 0.75)]),
	("PfCattail", NAT + "cattail-reed.glb", 1, False, None),
	("PfLilyPad", NAT + "lily-pad.glb", 1, False, None),
	("PfBoulder", NAT + "boulder-large.glb", 1, False, None),
	("PfBirch", NAT + "birch-tree.glb", 1.2, False, None),
	# (the maple, apple and plum went, 2026-11-25: the owner kept our own trees, tinted, and the era fruit trees)
	# The pasture's livestock (the owner, 2026-12-01: "3 khu farm plot có thể dùng để chăn nuôi gia súc, sẽ có sản phẩm
	# là thịt có thể dùng để nấu ăn"). Config.Pens stands these in the paddocks; the printed metres must read as a real
	# hen (0.4 m), pig (1.5 x 0.9 m) and cow (2.4 x 1.4 m) against a player of 1.75 m.
	("PfHen", FARM + "chicken.glb", 1, False, None),
	("PfPig", FARM + "farm-pig.glb", 1, False, None),
	("PfCow", FARM + "cow.glb", 1, False, None),
	# What the player gathers the village's build materials from (the owner, 2026-12-01: "Làm tier 2-5"; "cuốc có rất
	# nhiều trong asset pack"). Config.Harvest.Tiers stands these in their own regions; the printed metres must read as
	# a pickaxe of 0.8 m, a clay bank of 1.6 x 1.2 m, a stone outcrop of 2.0 x 1.5 m, a copper vein of 1.8 x 1.4 m and a
	# marble spire of 1.4 x 2.4 m against a player of 1.75 m. (The marble went through three files: a plain grey
	# rock-spire, then a 6 cm crystal-veined-slab and a brown mineral-geode-cluster; the karst limestone peak is the one
	# that reads as pale cut stone.)
	# (and the karst peak turned out to be a whole tree-topped mesa: the broken column is the one a player mines.)
	("PfPickaxe", MINE + "mining-pickaxe.glb", 1, True, None),
	("PfClayBank", MINE + "sandstone-outcrop.glb", 1, False, None),
	("PfStoneOutcrop", MINE + "rock-outcrop.glb", 1, False, None),
	("PfCopperVein", MINE + "copper-ore-deposit.glb", 1, False, None),
	("PfMarbleSpire", MINE + "broken-stone-column.glb", 1, False, None),
]
COLOURS = {}  # key -> {slot: (r, g, b) 0-255}
# A slot the pack paints wrong for what the game calls the piece: the copper deposit's nuggets are the pack's beige, so
# at the game's camera distance they read as wood chips in a rock rather than copper (play test 2026-12-02). The mesh
# does not change, only the colour the game paints it, so a re-run needs no new upload.
TINT = {
	"PfCopperVein": {"Wood": (198, 112, 54), "Wood2": (224, 148, 82)},
}


def faces_of(path, scale, copies):
	# every face of the GLB as (world points in Blender metres, its sRGB colour 0-1), the front turned to +Y
	for ob in list(bpy.data.objects):
		bpy.data.objects.remove(ob, do_unlink=True)
	bpy.ops.import_scene.gltf(filepath=path)
	turn = Matrix.Rotation(math.pi, 4, "Z")  # (glTF's front comes in at -Y)
	out = []
	# (the kit's animal files ship a grey backdrop dome around the model; it is not part of the piece)
	for ob in [o for o in bpy.context.scene.objects if o.type == "MESH" and not o.name.startswith("Icosphere")]:
		me = ob.data
		attr = me.color_attributes[0] if me.color_attributes else None
		for p in me.polygons:
			pts = [ob.matrix_world @ me.vertices[i].co for i in p.vertices]
			if attr is not None:
				cs = [attr.data[li].color_srgb for li in p.loop_indices]
				c = tuple(sum(x[k] for x in cs) / len(cs) for k in range(3))
			else:
				c = (0.6, 0.6, 0.6)
			for dx, dy, rot, k in copies or [(0, 0, 0, 1)]:
				m = Matrix.Translation((dx, dy, 0)) @ Matrix.Rotation(math.radians(rot), 4, "Z") @ Matrix.Scale(k, 4)
				out.append(([turn @ m @ (Vector(q) * scale) for q in pts], c))
	for ob in list(bpy.data.objects):  # (the GLB itself must not stand in the piece's picture)
		bpy.data.objects.remove(ob, do_unlink=True)
	return out


def cluster(faces):
	# the colours, each face's one: near colours joined, then the smallest joined into its nearest until MAXCOL
	groups = []  # [colour, area, [face indices]]
	for i, (pts, c) in enumerate(faces):
		area = max((pts[1] - pts[0]).cross(pts[-1] - pts[0]).length, 1e-6)
		for g in groups:
			if sum((a - b) ** 2 for a, b in zip(g[0], c)) < (14 / 255) ** 2:
				g[2].append(i)
				g[1] += area
				break
		else:
			groups.append([c, area, [i]])
	while len(groups) > MAXCOL:
		groups.sort(key=lambda g: g[1])
		small = groups.pop(0)
		near = min(groups, key=lambda g: sum((a - b) ** 2 for a, b in zip(g[0], small[0])))
		near[2].extend(small[2])
	return groups


def slot_of(c, painted):
	h, s, v = colorsys.rgb_to_hsv(*c)
	if s < 0.15:
		return "White" if v > 0.75 else "Stone"
	if 0.04 < h < 0.13 and v < 0.75:
		return "Wood"
	if 0.17 <= h <= 0.45:
		return "PaintWood" if painted else "Leaf"
	return "Paint"


def piece(key, path, scale, painted, copies):
	def fn():
		faces = faces_of(path, scale, copies)
		pts = [p for f, _ in faces for p in f]
		lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
		hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
		foot = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
		print("[polyfork] %s: %.2f x %.2f x %.2f m (wide, deep, high)" % (key, hi.x - lo.x, hi.y - lo.y, hi.z - lo.z))
		out, used = [], {}
		COLOURS[key] = {}
		for col, _, idx in cluster(faces):
			base = slot_of(col, painted)
			used[base] = used.get(base, 0) + 1
			slot = base if used[base] == 1 else "%s%d" % (base, used[base])
			over = TINT.get(key, {}).get(slot)
			if over:
				col = tuple(c / 255 for c in over)
			G.COL[slot] = tuple(col)
			COLOURS[key][slot] = tuple(round(x * 255) for x in col)
			# (corners shared, so the normals are turned out over each whole shape, not face by face)
			m, at = G.M(), {}
			for i in idx:
				face = []
				for q in faces[i][0]:
					p = tuple(round(x * S, 4) for x in (q - foot))
					if p not in at:
						at[p] = m.add([p])
					face.append(at[p])
				if len(set(face)) >= 3:
					m.f.append(tuple(face))
			out.append(("%s_%s" % (key, slot), m, (0, 0, 0), slot, 1))
		return out

	return fn


def uploaded():
	# The mesh id already uploaded for each piece name, from the uploader's own record, so a re-run that adds a piece
	# does not wipe the ids of the pieces that are already in the game.
	out = {}
	if not os.path.exists(IDS):
		return out
	with open(IDS) as fh:
		for entry in json.load(fh).values():
			out.update(entry.get("pieces") or {})
	return out


def rows():
	with open(G.OUT + "pieces.json") as fh:
		rep = json.load(fh)
	kept = uploaded()
	lines = [
		"--!strict",
		"-- The Polyfork models the owner approved for the village (2026-11-25; polyfork.dev, free for commercial use, meshes",
		"-- CC BY 4.0), rows of Config.LibraryKit.Props kept in a file of their own (Studio's script size limit). Written by",
		"-- tools/blender/polyfork_kit.py; the ids by tools/kit/upload_village_pieces.js.",
		"",
		"return {",
	]
	for key, *_ in PIECES:
		for name, o in sorted(rep[key]["objects"].items()):
			c = COLOURS[key][name.split("_", 1)[1]]
			lines.append("\t%s = {" % name)
			lines.append("\t\t{ mesh = %d, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g }, colour = { %d, %d, %d } }," % (
				kept.get(name, 0), *o["size_studs_xyz"], *o["centre_studs_xyz"], *c))
			lines.append("\t},")
	lines.append("}")
	with open(CONFIG, "w", newline="\n") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	for key, *_ in PIECES:
		G.FRONT[key] = (0.55, 1.25, 0.6)
	G.build([(k, piece(k, p, sc, pa, cp)) for k, p, sc, pa, cp in PIECES])
	rows()
