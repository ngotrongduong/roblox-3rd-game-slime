# The four ORE DEPOSITS the player mines for the village's build material (the owner, 2026-12-02: "phải dựng khối quặng
# bằng blender, dựng nhiều khối nhỏ riêng biệt, sau đó ghép chúng lại thành một khối quặng lớn. Sau khi chúng bị phá vỡ
# thì văng thành nhiều mảnh nhỏ ra xung quanh"): each deposit is 6-8 SEPARATE chunk meshes composed into one big block,
# so the game can unanchor the very same pieces and throw them with real mass (src/server/Harvest.luau).
#
# Every chunk is a convex polyhedron whose points sit on a squashed sphere and are then sliced by 2-3 random planes:
# the slices are big FLAT FRACTURE FACES, so a loose piece reads as broken off, not as a pebble. Flat shading (angle 0),
# one material a mesh, no textures: the game sets the colour and a real Roblox material (never plastic).
#
# 1 Blender unit = 1 stud; 1 m = 2.857 studs (a player 1.75 m = 5 studs). Sizes below are written in METRES first (the
# owner's real-size rule) and converted. The foot of every deposit is z = 0 at x = y = 0.
#
# COMPOSITION, as measured by the last run (offsets in STUDS from the deposit's foot to the piece's CENTRE, Roblox axes
# x, y up, z; the yaw/tilt is already baked into the mesh, so the game places the piece square). Also in
# art/models/granary/blender/ore_rows.txt and pieces.json.
#   OreClay    clay bank, 7.20 studs (2.52 m) tall, 8.86 across (1.23 x), 122 tris, colour 176,108,74
#     1_Core   ( 0.00, 3.60,  0.00) yaw   0  7.20 studs   5_Front (-0.69, 1.29, -2.40) yaw 200  2.57
#     2_Shelf  ( 2.80, 1.86, -0.46) yaw  35  3.71         6_Cap   ( 0.63, 5.99,  0.57) yaw  75  2.14
#     3_Left   (-2.63, 1.57, -0.49) yaw 115  3.14         7_Crumb ( 2.91, 0.93, -2.46) yaw 310  1.86
#     4_Back   ( 0.40, 1.43,  2.46) yaw 250  2.86
#   OreStone   boulder, 5.91 studs (2.07 m), 9.21 across (1.56 x), 122 tris, colour 150,150,152
#     1_Core   ( 0.00, 2.96,  0.00) yaw   0  5.91         5_Front (-0.51, 1.21, -2.71) yaw 205  2.43
#     2_Should.( 3.00, 1.79,  0.63) yaw  40  3.57         6_Cap   ( 0.74, 4.74, -0.40) yaw  95  2.29
#     3_Left   (-2.86, 1.64, -0.57) yaw 150  3.29         7_Crumb (-2.51, 0.86,  2.40) yaw  20  1.71
#     4_Back   ( 0.29, 1.36,  2.86) yaw 265  2.71
#   OreCopper  vein, 5.11 studs (1.79 m), 8.01 across (1.57 x), 136 tris, rock 150,150,152 + copper 196,120,62
#     1_Core   ( 0.00, 2.56,  0.00) yaw   0  5.11         5_Left  (-2.51, 1.36,  0.86) yaw 132  2.71
#     2_Vein   ( 1.77, 2.70, -1.49) yaw  28  3.00         6_Back  ( 0.23, 1.21,  2.57) yaw 262  2.43
#     3_VeinLow(-2.00, 1.29,  1.43) yaw 158  2.57         7_Nugget( 0.51, 3.69,  1.49) yaw  80  1.66
#     4_Should.( 2.57, 1.50,  0.74) yaw  48  3.00         8_NugSml(-1.26, 0.86, -2.17) yaw 300  1.71
#   OreMarble  outcrop, 7.20 studs (2.52 m), 8.91 across (1.24 x), 122 tris, colour 226,224,218
#     1_Core   ( 0.00, 3.60,  0.00) yaw   0  7.20         5_Front (-0.57, 1.36, -2.51) yaw 195  2.71
#     2_Blade  ( 2.91, 2.00, -0.57) yaw  30  4.00         6_Cap   ( 0.57, 5.97,  0.46) yaw  70  2.23
#     3_Left   (-2.86, 1.71,  0.40) yaw 140  3.43         7_Crumb ( 2.69, 0.91, -2.29) yaw 320  1.83
#     4_Back   ( 0.34, 1.50,  2.57) yaw 255  3.00
#
# Run: & "C:\Roblox 3rd game\tools\blender\ore_deposits.ps1"
# Out: art/models/granary/blender/Ore<Clay|Stone|Copper|Marble>.fbx + .png + rows in pieces.json and ore_rows.txt;
#      previews for the owner in art/models/ore/ (<name>_game.png at the player's camera, <name>_loose.png the pieces).
import json
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
from granary_pieces import M  # noqa: E402

S = 2.857  # studs in a metre
TAU = 2 * math.pi
SHOTS = "C:/Roblox 3rd game/art/models/ore/"

G.COL.update({
	"Clay": (0.690, 0.424, 0.290),       # 176,108,74 the owner's clay
	"ClayDark": (0.596, 0.345, 0.231),   # a damp broken face
	"StoneGrey": (0.588, 0.588, 0.596),  # 150,150,152
	"StoneDark": (0.494, 0.498, 0.510),
	"VeinRock": (0.482, 0.478, 0.470),   # the copper vein's host rock
	"VeinCopper": (0.769, 0.471, 0.243), # 196,120,62
	"VeinNugget": (0.933, 0.573, 0.235), # the bright nuggets
	"MarbleWhite": (0.886, 0.878, 0.855),  # 226,224,218
	"MarbleVein": (0.776, 0.769, 0.753),   # the faint grey veining
	"PlayerStandIn": (0.35, 0.37, 0.45),
})


# ---------------------------------------------------------------- one broken chunk
def chunk(seed, size, n=11, cuts=2, yaw=0.0, tilt=0.0):
	# A convex block whose `n` points lie on a sphere squashed to `size` (x, y, z in studs, the bounding box), sliced by
	# `cuts` planes (the flat fracture faces), turned `tilt` about x and `yaw` about z. Comes back centred on x, y with
	# its lowest point on z = 0.
	rnd = random.Random(seed)
	pts = []
	for i in range(n):
		z = 1 - 2 * (i + 0.5) / n + rnd.uniform(-0.1, 0.1)
		z = max(-1.0, min(1.0, z))
		r = math.sqrt(max(0.0, 1 - z * z))
		a = TAU * i * 0.6180339887 + rnd.uniform(-0.25, 0.25)
		k = rnd.uniform(0.86, 1.0)  # (uneven: facets of very different sizes; not so deep that the block comes out a spike)
		pts.append([r * math.cos(a) * size[0] / 2 * k, r * math.sin(a) * size[1] / 2 * k, z * size[2] / 2 * k])
	for c in range(cuts):
		d = [rnd.gauss(0, 1) for _ in range(3)]
		d[2] *= 0.55  # (fracture faces stand steep, like a split, not like a sawn slab)
		l = math.sqrt(sum(x * x for x in d)) or 1.0
		d = [x / l for x in d]
		sup = max(sum(p[i] * d[i] for i in range(3)) for p in pts)
		lim = sup * rnd.uniform(0.58, 0.80)
		for p in pts:
			o = sum(p[i] * d[i] for i in range(3)) - lim
			if o > 0:
				for i in range(3):
					p[i] -= d[i] * o
	ct, st = math.cos(tilt), math.sin(tilt)
	cy, sy = math.cos(yaw), math.sin(yaw)
	out = []
	for x, y, z in pts:
		y, z = y * ct - z * st, y * st + z * ct
		out.append((x * cy - y * sy, x * sy + y * cy, z))
	m = hull(out)
	# the slices and the uneven radii leave the block inside its box: stretched back to fill it, the piece is exactly the
	# real size written in DEPOSITS (the owner's real-size rule), then centred on x, y with its lowest point on z = 0
	lo = [min(p[i] for p in m.v) for i in range(3)]
	hi = [max(p[i] for p in m.v) for i in range(3)]
	k = [size[i] / max(1e-6, hi[i] - lo[i]) for i in range(3)]
	c = [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]]
	m.v = [tuple((p[i] - c[i]) * k[i] for i in range(3)) for p in m.v]
	return m


def hull(pts):
	# the convex hull of `pts` as an M (bmesh does the work; the points swallowed inside are dropped)
	bm = bmesh.new()
	for p in pts:
		bm.verts.new(p)
	bm.verts.ensure_lookup_table()
	res = bmesh.ops.convex_hull(bm, input=bm.verts)
	dead = [g for g in res.get("geom_unused", []) if isinstance(g, bmesh.types.BMVert)]
	if dead:
		bmesh.ops.delete(bm, geom=dead, context="VERTS")
	bm.verts.index_update()
	bm.faces.index_update()
	m = M()
	m.v = [tuple(v.co) for v in bm.verts]
	m.f = [tuple(lp.vert.index for lp in f.loops) for f in bm.faces]
	bm.free()
	return m


# ---------------------------------------------------------------- the four deposits, in METRES
# (name, slot, dx, dy, base z, (wide, deep, high), points, cuts, yaw deg, tilt deg) -- dx/dy/z are the CENTRE of the
# footprint in metres from the deposit's foot, the base z the metres its lowest point sits above the ground
DEPOSITS = {
	"OreClay": ("Clay bank, 2.52 m tall, warm red-brown earth", [
		("Core", "Clay", 0.00, 0.00, 0.00, (1.55, 1.35, 2.52), 14, 3, 0, 0),
		("Shelf", "ClayDark", 0.98, 0.16, 0.00, (1.25, 1.15, 1.30), 11, 2, 35, 8),
		("Left", "Clay", -0.92, 0.17, 0.00, (1.15, 1.05, 1.10), 11, 2, 115, 6),
		("Back", "ClayDark", 0.14, -0.86, 0.00, (1.05, 1.00, 1.00), 10, 2, 250, 5),
		("Front", "Clay", -0.24, 0.84, 0.00, (0.95, 0.90, 0.90), 10, 2, 200, 7),
		("Cap", "Clay", 0.22, -0.20, 1.72, (0.85, 0.80, 0.75), 10, 3, 75, 14),
		("Crumb", "ClayDark", 1.02, 0.86, 0.00, (0.70, 0.65, 0.65), 9, 2, 310, 10),
	]),
	"OreStone": ("Grey boulder, 2.07 m tall", [
		("Core", "StoneGrey", 0.00, 0.00, 0.00, (1.75, 1.60, 2.07), 14, 3, 0, 0),
		("Shoulder", "StoneDark", 1.05, -0.22, 0.00, (1.20, 1.10, 1.25), 11, 2, 40, 7),
		("Left", "StoneGrey", -1.00, 0.20, 0.00, (1.15, 1.05, 1.15), 11, 2, 150, 6),
		("Back", "StoneGrey", 0.10, -1.00, 0.00, (1.05, 1.00, 0.95), 10, 2, 265, 5),
		("Front", "StoneDark", -0.18, 0.95, 0.00, (1.00, 0.95, 0.85), 10, 2, 205, 8),
		("Cap", "StoneGrey", 0.26, 0.14, 1.26, (0.95, 0.90, 0.80), 10, 3, 95, 12),
		("Crumb", "StoneDark", -0.88, -0.84, 0.00, (0.68, 0.62, 0.60), 9, 2, 20, 9),
	]),
	"OreCopper": ("Copper vein: grey rock with copper veins and bright nuggets, 1.79 m tall", [
		("Core", "VeinRock", 0.00, 0.00, 0.00, (1.55, 1.40, 1.79), 14, 3, 0, 0),
		("Vein", "VeinCopper", 0.62, 0.52, 0.42, (1.10, 0.55, 1.05), 10, 3, 28, 16),
		("VeinLow", "VeinCopper", -0.70, -0.50, 0.00, (0.95, 0.50, 0.90), 10, 3, 158, 12),
		("Shoulder", "VeinRock", 0.90, -0.26, 0.00, (1.05, 0.95, 1.05), 11, 2, 48, 7),
		("Left", "VeinRock", -0.88, -0.30, 0.00, (1.00, 0.92, 0.95), 11, 2, 132, 6),
		("Back", "VeinRock", 0.08, -0.90, 0.00, (0.90, 0.85, 0.85), 10, 2, 262, 5),
		("Nugget", "VeinNugget", 0.18, -0.52, 1.00, (0.62, 0.58, 0.58), 9, 3, 80, 11),
		("NuggetSmall", "VeinNugget", -0.44, 0.76, 0.00, (0.60, 0.55, 0.60), 9, 2, 300, 9),
	]),
	"OreMarble": ("Marble outcrop, 2.52 m tall, near-white with faint grey veining", [
		("Core", "MarbleWhite", 0.00, 0.00, 0.00, (1.45, 1.30, 2.52), 14, 3, 0, 0),
		("Blade", "MarbleWhite", 1.02, 0.20, 0.00, (1.15, 1.00, 1.40), 11, 3, 30, 6),
		("Left", "MarbleVein", -1.00, -0.14, 0.00, (1.05, 0.98, 1.20), 11, 3, 140, 7),
		("Back", "MarbleWhite", 0.12, -0.90, 0.00, (1.00, 0.95, 1.05), 10, 2, 255, 5),
		("Front", "MarbleWhite", -0.20, 0.88, 0.00, (0.95, 0.90, 0.95), 10, 3, 195, 8),
		("Cap", "MarbleVein", 0.20, -0.16, 1.70, (0.80, 0.75, 0.78), 10, 3, 70, 13),
		("Crumb", "MarbleWhite", 0.94, 0.80, 0.00, (0.66, 0.62, 0.64), 9, 2, 320, 10),
	]),
}


def pieces_of(name, assembled=True):
	# (object name, M, location in studs, colour slot) for every chunk of a deposit. Assembled, the composition offset is
	# baked into the vertices (an FBX object's own location does not survive the import as a MeshPart); loose, each chunk
	# stands on its own origin.
	out = []
	for i, (tag, slot, dx, dy, dz, size, n, cuts, yaw, tilt) in enumerate(DEPOSITS[name][1]):
		m = chunk(sum(ord(c) * (i + 7) for c in name + tag), [v * S for v in size], n, cuts, math.radians(yaw), math.radians(tilt))
		at = (dx * S, dy * S, dz * S)
		if assembled:
			m.v = [(p[0] + at[0], p[1] + at[1], p[2] + at[2]) for p in m.v]
			at = (0.0, 0.0, 0.0)
		out.append(("%s%d_%s" % (name, i + 1, tag), m, at, slot))
	return out


def rows(name):
	return [(n, m, loc, slot, 0.0) for n, m, loc, slot in pieces_of(name)]  # angle 0: every edge stays sharp


# ---------------------------------------------------------------- previews for the owner
def shot(objs, path, player=True):
	# the deposit at the game's own camera: a perspective lens 70 degrees, the camera 20 studs back and 7 up, looking a
	# little down, with a 5-stud (1.75 m) player stand-in two studs clear of the deposit's front
	bpy.context.view_layer.update()
	lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
	for ob in objs:
		for v in ob.data.vertices:
			w = ob.matrix_world @ v.co
			lo, hi = Vector(map(min, lo, w)), Vector(map(max, hi, w))
	ctr = (lo + hi) / 2
	if player:
		m = M()
		G.box(m, (hi.x + 2.6, lo.y - 1.6, 2.5), (2.0, 1.0, 5.0))
		objs = objs + [G.to_object("PlayerStandIn", m, (0, 0, 0), "PlayerStandIn", 0.0)]
	sc = bpy.context.scene
	cam = bpy.data.objects.new("ShotCam", bpy.data.cameras.new("ShotCam"))
	sc.collection.objects.link(cam)
	cam.data.type = "PERSP"
	cam.data.angle = math.radians(70)
	at = Vector((ctr.x + 7.0, lo.y - 12.0, 6.0))
	cam.location = at
	cam.rotation_euler = (Vector((ctr.x, ctr.y, ctr.z * 0.9)) - at).to_track_quat("-Z", "Y").to_euler()
	sc.camera = cam
	w = bpy.data.worlds.new("W")
	w.color = (0.70, 0.74, 0.70)
	sc.world = w
	sc.render.engine = "BLENDER_WORKBENCH"
	sc.display.shading.color_type = "MATERIAL"
	sc.display.shading.light = "STUDIO"
	sc.view_settings.view_transform = "Standard"
	sc.render.resolution_x, sc.render.resolution_y = 900, 640
	sc.render.filepath = path
	bpy.ops.render.render(write_still=True)


def sheets(name):
	# <name>_game.png: assembled, at the player's camera. <name>_loose.png: the chunks in a row, standing apart, so the
	# flat fracture faces can be judged on their own.
	os.makedirs(SHOTS, exist_ok=True)
	G.clear()
	objs = [G.to_object(n, m, loc, slot, 0.0) for n, m, loc, slot in pieces_of(name)]
	shot(objs, SHOTS + name + "_game.png")
	G.clear()
	objs, x = [], 0.0
	for n, m, loc, slot in pieces_of(name, False):
		wide = max(p[0] for p in m.v) - min(p[0] for p in m.v)
		x += wide / 2 + 0.6
		objs.append(G.to_object(n, m, (x, 0, 0), slot, 0.0))
		x += wide / 2 + 0.6
	G.render(objs, SHOTS + name + "_loose.png", (0.6, -1.0, 0.55))


if __name__ == "__main__":
	only = os.environ.get("ORE_ONLY")
	names = [n for n in DEPOSITS if not only or n in only.split(",")]
	G.build([(n, (lambda n=n: rows(n))) for n in names], merge=True)
	with open(G.OUT + "pieces.json") as fh:
		report = json.load(fh)
	lines = []
	for n in names:
		want = {"OreClay": 7.20, "OreStone": 5.90, "OreCopper": 5.10, "OreMarble": 7.20}[n]
		info = report[n]["objects"]
		top = max(o["centre_studs_xyz"][1] + o["size_studs_xyz"][1] / 2 for o in info.values())
		wide = max(max(o["centre_studs_xyz"][i] + o["size_studs_xyz"][i] / 2 for o in info.values()) -
			min(o["centre_studs_xyz"][i] - o["size_studs_xyz"][i] / 2 for o in info.values()) for i in (0, 2))
		lines.append("[ore] %s  %s" % (n, DEPOSITS[n][0]))
		lines.append("[ore]   deposit %.2f studs tall (%.2f m; wanted %.2f) %.2f studs across = %.2f x its height, %d triangles"
			% (top, top / S, want, wide, wide / top, report[n]["triangles"]))
		for (nm, _m, _loc, _slot, _a), (tag, slot, dx, dy, dz, size, _n, _c, yaw, tilt) in zip(rows(n), DEPOSITS[n][1]):
			o = info[nm]
			lines.append("[ore]   %-22s at (%6.2f,%6.2f,%6.2f) studs  rot (%3d yaw,%2d tilt) deg  %5.2f studs high (%.2f m)  %2d tris  slot %s"
				% (nm, o["centre_studs_xyz"][0], o["centre_studs_xyz"][1], o["centre_studs_xyz"][2], yaw, tilt,
					o["size_studs_xyz"][1], o["size_studs_xyz"][1] / S, o["triangles"], slot))
		sheets(n)
	with open(G.OUT + "ore_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")
	print("\n".join(lines))
