# "Most Mutations Found" honour board built from scratch, the second board after HonorHatched (owner 2026-12-01: "Yes,
# rebuild it"). Reference: art/concepts/honor_boards/mutations.webp (front crop tripo_mutations_front.png, 1536 px).
# Every X/Z comes from pixels of that front crop through P(): foot at row 1453, star tip at row 81, centre column 767.5,
# so k = 17.2 studs / 1372 px. Depths (Y) are inferred from the three-quarter view. 1 Blender unit = 1 stud, origin at the
# foot's middle, front -Y in Blender = -Z in Roblox (same export as honor_hatched_build.py). One mesh per colour.
# Helpers are copied from honor_hatched_build.py (that script builds at import time, so it can not be imported).
# Writes art/models/honor_boards/v3/HonorMutations.{fbx,glb} and review/<tag>_{front,threeq,game}*.png.
# Run: tools/blender/honor_mutations_build.ps1 <tag>
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Matrix, Vector, Euler

NAME = "HonorMutations"
OUT = "C:/Roblox 3rd game/art/models/honor_boards/v3"
REF = "C:/Roblox 3rd game/art/concepts/honor_boards"
os.makedirs(OUT + "/review", exist_ok=True)
TAG = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "r"
K = 17.2 / 1372.0
CX, FOOT = 767.5, 1453.0


def P(px, py):
	return ((px - CX) * K, (FOOT - py) * K)


def L(px):
	return px * K


COL = {  # measured on tripo_mutations_front.png / mutations.webp (flat-lit middle of each area)
	# r3 Stone: picture's shaft reads #764A95 (r2's 8A6BB0 rendered pale lavender)
	"Stone": "7A529E", "StoneDark": "5E4C78", "Teal": "2E7F7A", "Panel": "2B2125", "Gold": "F6B31F",
	"SlimePink": "EE4C84", "SlimeCyan": "3FD6C8", "Ink": "3A1F2E", "Glass": "EAFBF4", "Potion": "8EE830",
	"CrystalCyan": "5FE6EC", "CrystalViolet": "A75BE6",
	"GemRed": "E8352F", "GemOrange": "FBC21E", "GemGreen": "5CD613", "GemBlue": "2E9BF0", "GemViolet": "A23FE0",
}
bpy.ops.wm.read_factory_settings(use_empty=True)
MATS = {}
for n, h in COL.items():
	m = bpy.data.materials.new(n)
	c = tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
	lin = tuple(((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c)
	m.diffuse_color = (*lin, 1)
	m.use_nodes = True
	m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin, 1)
	MATS[n] = m
scene = bpy.context.scene
OBJS = []


def mk(mat, bm, bevel=0.0, seg=1, smooth=False):
	me = bpy.data.meshes.new(mat)
	bm.to_mesh(me)
	bm.free()
	me.materials.append(MATS[mat])
	o = bpy.data.objects.new(mat, me)
	scene.collection.objects.link(o)
	if smooth:
		for p in me.polygons:
			p.use_smooth = True
	if bevel > 0:
		b = o.modifiers.new("b", "BEVEL")
		b.width = bevel
		b.segments = seg
		b.limit_method = "ANGLE"
		b.angle_limit = math.radians(40)
	OBJS.append(o)
	return o


def hexa(mat, pts, bevel=0.04, seg=1):
	bm = bmesh.new()
	v = [bm.verts.new(p) for p in pts]
	for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
		bm.faces.new([v[i] for i in f])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk(mat, bm, bevel, seg)


def box(mat, x0, x1, z0, z1, y0, y1, bevel=0.06, seg=1):
	return hexa(mat, [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
		(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], bevel, seg)


def pbox(mat, px0, px1, py0, py1, y0, y1, bevel=0.06, seg=1):
	x0, z1 = P(px0, py0)
	x1, z0 = P(px1, py1)
	return box(mat, x0, x1, z0, z1, y0, y1, bevel, seg)


def prism(mat, pts, y0, y1, bevel=0.04, seg=1):
	bm = bmesh.new()
	f = bm.faces.new([bm.verts.new((x, y0, z)) for x, z in pts])
	r = bmesh.ops.extrude_face_region(bm, geom=[f])
	bmesh.ops.translate(bm, vec=(0, y1 - y0, 0), verts=[e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk(mat, bm, bevel, seg)


def pprism(mat, pxs, y0, y1, bevel=0.04, seg=1):
	return prism(mat, [P(a, b) for a, b in pxs], y0, y1, bevel, seg)


def ell(mat, c, r, lo=None, hi=None, N=20, M=8, pointy=1.0, rot=None, scale=1.0):
	"""Ellipsoid (or a latitude band of one) round c; a = azimuth, -90 = front (-Y)."""
	bm = bmesh.new()
	rows = []
	for j in range(M + 1):
		t = j / M
		row = []
		for i in range(N):
			a = 2 * math.pi * i / N
			la = -90.0 if lo is None else lo(a)
			lb = 90.0 if hi is None else hi(a)
			lat = math.radians(la + (lb - la) * t)
			z = math.sin(lat) * r[2] * (pointy if lat > 0 else 1.0)
			row.append(bm.verts.new((math.cos(lat) * math.cos(a) * r[0] * scale, math.cos(lat) * math.sin(a) * r[1] * scale, z * scale)))
		rows.append(row)
	for j in range(M):
		for i in range(N):
			bm.faces.new((rows[j][i], rows[j][(i + 1) % N], rows[j + 1][(i + 1) % N], rows[j + 1][i]))
	bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
	bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-5)
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	o = mk(mat, bm, smooth=True)
	o.matrix_world = Matrix.Translation(c) @ ((rot or Euler()).to_matrix().to_4x4())
	return o


def pell(mat, px, py, y, rx, ry, rz, **kw):  # an ellipsoid at a reference pixel; rx, rz in pixels, ry in studs
	x, z = P(px, py)
	return ell(mat, Vector((x, y, z)), (L(rx), ry, L(rz)), **kw)


def ring(mat, px, py, rxo, rzo, rxi, rzi, y0, y1, N=32, bevel=0.03):
	"""A flat elliptic ring (pixel radii) facing -Y, between depths y0 (front) and y1."""
	cx, cz = P(px, py)
	bm = bmesh.new()
	L4 = [[bm.verts.new((cx + math.cos(2 * math.pi * i / N) * L(rx), y, cz + math.sin(2 * math.pi * i / N) * L(rz))) for i in range(N)]
		for rx, rz, y in ((rxo, rzo, y0), (rxi, rzi, y0), (rxi, rzi, y1), (rxo, rzo, y1))]
	for k in range(4):
		a, b = L4[k], L4[(k + 1) % 4]
		for i in range(N):
			bm.faces.new((a[i], a[(i + 1) % N], b[(i + 1) % N], b[i]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk(mat, bm, bevel, 1)


def star4(mat, px, py, ro, ri, y0, y1, bevel=0.03):  # a four-point star, pixel radii
	pts = [(px + math.cos(math.pi / 2 + i * math.pi / 4) * (ro if i % 2 == 0 else ri),
		py - math.sin(math.pi / 2 + i * math.pi / 4) * (ro if i % 2 == 0 else ri)) for i in range(8)]
	return pprism(mat, pts, y0, y1, bevel)


def tube(mat, pts, r):  # a round bar along studs points (x, y, z)
	cu = bpy.data.curves.new("tube", "CURVE")
	cu.dimensions = "3D"
	cu.bevel_depth = r
	cu.bevel_resolution = 0  # a 4-sided bar: round bars cost ~1000 tris (r1)
	cu.use_fill_caps = True
	sp = cu.splines.new("POLY")
	sp.points.add(len(pts) - 1)
	for p, q in zip(sp.points, pts):
		p.co = (*q, 1)
	o = bpy.data.objects.new(mat, cu)
	scene.collection.objects.link(o)
	cu.materials.append(MATS[mat])
	OBJS.append(o)
	return o


def spiral(mat, px, py, r0, turns, y, r, n=22, start=0.0, flip=1, tail=None):
	"""A flat spiral tube winding inward from radius r0 (pixels) over `turns`."""
	cx, cz = P(px, py)
	pts = [Vector(tail)] if tail else []
	for i in range(n + 1):
		t = i / n
		a = start + flip * t * turns * 2 * math.pi
		rr = L(r0) * (1 - 0.8 * t)
		pts.append(Vector((cx + math.cos(a) * rr, y, cz + math.sin(a) * rr)))
	return tube(mat, pts, r)


def crystal(mat, px, py, h, wb, ws, tilt, y, mid=0.7):
	"""A faceted six-sided crystal (flat shaded): base half-width wb, shoulder half-width ws at mid*h, then a sharp
	pyramid point; pixels; a corner faces the camera so the middle ridge reads; tilted `tilt` degrees about Y.
	r7: picture's cyan is 55 px at the foot, 105 at the shoulder (row 380), point a third of the height."""
	bm = bmesh.new()
	an = [math.radians(-90 + 60 * i) for i in range(6)]
	b = [bm.verts.new((math.cos(a) * L(wb), math.sin(a) * L(wb) * 0.8, 0)) for a in an]
	m = [bm.verts.new((math.cos(a) * L(ws), math.sin(a) * L(ws) * 0.8, L(h) * mid)) for a in an]
	t = bm.verts.new((0, 0, L(h)))
	bm.faces.new(b[::-1])
	for i in range(6):
		j = (i + 1) % 6
		bm.faces.new((b[i], b[j], m[j], m[i]))
		bm.faces.new((m[i], m[j], t))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	o = mk(mat, bm)
	x, z = P(px, py)
	o.matrix_world = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(tilt), 4, "Y")
	return o


def leaf(base, ang, ln, wd, yb, rise):
	"""A plump almond leaf (studs): flat back at yb, a raised middle ridge `rise` proud, sharp tips; ang in the XZ plane."""
	u = Vector((math.cos(ang), math.sin(ang)))
	v = Vector((-u.y, u.x))
	ts = (0.2, 0.45, 0.72)
	q = lambda t, k: base + u * (ln * t) + v * (wd * k * math.sin(math.pi * t ** 0.85))
	bm = bmesh.new()
	t0 = bm.verts.new((base.x, yb, base.y))
	tip = base + u * ln
	t1 = bm.verts.new((tip.x, yb, tip.y))
	up = [bm.verts.new((q(t, 1).x, yb, q(t, 1).y)) for t in ts]
	dn = [bm.verts.new((q(t, -1).x, yb, q(t, -1).y)) for t in ts]
	rg = [bm.verts.new((q(t, 0).x, yb - rise * math.sin(math.pi * t ** 0.85), q(t, 0).y)) for t in ts]
	for side in (up, dn):
		seq_o = [t0] + side + [t1]
		seq_r = [t0] + rg + [t1]
		for i in range(4):
			f = [seq_o[i], seq_o[i + 1], seq_r[i + 1], seq_r[i]]
			f = [x for k, x in enumerate(f) if x not in f[:k]]
			bm.faces.new(f)
	bm.faces.new([t0] + up + [t1] + dn[::-1])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk("Gold", bm, smooth=True)  # r7d: smooth, flat shading read jagged


def sprig(s):
	"""r7: one laurel sprig, a "(" (left) or ")" (right) from the flask's foot up to its shoulder, 4 pairs + a tip leaf.
	Stem measured on the picture's left sprig: foot (722, 1412), bow (662, 1362), top (645, 1290)."""
	B0, C, B1 = (722, 1412), (640, 1380), (645, 1290)
	def at(t):
		px = (1 - t) ** 2 * B0[0] + 2 * t * (1 - t) * C[0] + t * t * B1[0]
		py = (1 - t) ** 2 * B0[1] + 2 * t * (1 - t) * C[1] + t * t * B1[1]
		x, z = P(CX - s * (CX - px), py)
		return Vector((x, z))
	pts = [at(t) for t in np.linspace(0, 1, 7)]
	tube("Gold", [Vector((p.x, -2.4, p.y)) for p in pts], 0.035)
	LN, WD = L(46), L(14)  # r7b: plumper (r7a's 11 read thin)
	for t in (0.2, 0.42, 0.64, 0.84):
		p = at(t)
		d = (at(t + 0.05) - at(t - 0.05)).normalized()
		ang = math.atan2(d.y, d.x)
		for side in (1, -1):  # one leaf out each side, swept 48 degrees toward the tip
			leaf(p, ang + side * math.radians(40), LN, WD, -2.36, 0.16)
	d = (at(1.0) - at(0.92)).normalized()
	leaf(at(1.0) - d * L(6), math.atan2(d.y, d.x), LN, WD, -2.36, 0.16)


def flask(px, py, rb, y, big=True):
	"""r8: a real flask in relief (r7 was a ball in a ring): rounded-conical body with a flat-ish bottom, narrow neck, gold
	lip, green liquid in the lower part, glass above, a gold band hugging the outline. Measured on the plaque's flask
	(rb = 50 px, centre row 1325): lip 1242..1260, neck 33 px wide to row 1290, widest 118 px at row 1347, bottom row 1392."""
	# (dy, half-w) in rb; r8b: rounder bulb (r8a's straight cone read as a lab flask, the picture's is round-bellied)
	BODY = [(-0.8, 0.31), (-0.62, 0.48), (-0.38, 0.78), (-0.08, 1.02), (0.0, 1.06), (0.3, 1.18), (0.68, 1.15), (1.0, 1.0),
		(1.24, 0.74), (1.36, 0.42)]
	def outline(prof, grow):
		g = grow / rb
		bot = prof[-1][0]
		right = [(px + rb * (w + g), py + rb * (dy + (g if dy == bot else 0))) for dy, w in prof]
		left = [(px - rb * (w + g), py + rb * (dy + (g if dy == bot else 0))) for dy, w in reversed(prof)]
		return right + left
	th = 0.12 if big else 0.08
	pprism("Gold", outline([(-1.5, 0.33)] + BODY, 7), y + 0.12, y - 0.02, 0.03)  # gold band round glass and liquid
	pprism("Potion", outline([d for d in BODY if d[0] >= 0], 0), y - 0.02, y - 0.02 - th, th * 0.6, 2)
	pprism("Glass", outline([(-1.5, 0.3)] + [d for d in BODY if d[0] <= 0], 0), y - 0.02, y - 0.02 - th * 0.8, th * 0.4, 2)
	pbox("Gold", px - rb * 0.5, px + rb * 0.5, py - rb * 1.68, py - rb * 1.36, y - 0.04 - th, y + 0.12, 0.03)  # lip


# ================================================================================================
# BASE: gold foot band either side, stone blocks under the pillars, teal plaque framed in gold in the middle
for s in (-1, 1):
	m = lambda px: CX + s * (px - CX)
	xa, xb = sorted((m(180), m(455)))
	pbox("Gold", xa, xb, 1380, 1450, -2.25, 2.05, 0.07)
	# stone pedestal: slanted top (rows 1258..1290), front blocks with gaps (block lines)
	x0 = P(min(m(200), m(462)), 0)[0]
	x1 = P(max(m(200), m(462)), 0)[0]
	x2 = P(min(m(245), m(430)), 0)[0]
	x3 = P(max(m(245), m(430)), 0)[0]
	zb, zm, zt = P(0, 1381)[1], P(0, 1292)[1], P(0, 1258)[1]
	hexa("Stone", [(x0, -1.95, zb), (x1, -1.95, zb), (x1, 1.85, zb), (x0, 1.85, zb),
		(x0, -1.95, zm), (x1, -1.95, zm), (x1, 1.85, zm), (x0, 1.85, zm)], 0.06)
	hexa("Stone", [(x0, -1.95, zm), (x1, -1.95, zm), (x1, 1.85, zm), (x0, 1.85, zm),
		(x2, -1.25, zt), (x3, -1.25, zt), (x3, 1.25, zt), (x2, 1.25, zt)], 0.05)
	# r6: blocks stand 0.3 proud with 10 px joints; the lower course is the darker stone
	for (a, b, r0, r1, mat) in ((205, 326, 1296, 1334, "Stone"), (336, 458, 1296, 1334, "Stone"),
			(205, 264, 1344, 1378, "StoneDark"), (274, 392, 1344, 1378, "StoneDark"), (402, 458, 1344, 1378, "StoneDark")):
		xa, xb = sorted((m(a), m(b)))
		pbox(mat, xa, xb, r0, r1, -2.25, -1.9, 0.04)
	xa, xb = sorted((m(452), m(518)))
	pbox("Gold", xa, xb, 1298, 1446, -2.3, 1.6, 0.06)  # the plaque's side posts
pbox("Stone", 452, 1083, 1392, 1442, -2.0, 1.6, 0.05)  # low purple step under the plaque
# plaque: gold frame then a teal face, the top edge rising in the middle
PLQ = [(515, 1395), (1020, 1395), (1020, 1290), (940, 1262), (595, 1262), (515, 1290)]
PLQ_G = [(500, 1398), (1035, 1398), (1035, 1282), (950, 1246), (585, 1246), (500, 1282)]
pprism("Gold", PLQ_G, -2.2, 1.5, 0.05)
pprism("Teal", PLQ, -2.32, -2.0, 0.03)
flask(768, 1325, 50, -2.55)
for s in (1, -1):  # s=1 the picture's left sprig, -1 its mirror on the right
	sprig(s)

# ================================================================================================
# PILLARS: stone pedestal, gold foot band, square stone shaft, gold band, stone collar, gold cap, crystals,
# a teal pennant with a star, a potion and a small star, a carved spiral under it
PY, PH = 0.0, 0.92
for s in (-1, 1):
	cx = CX + s * (CX - 342)
	pbox("Stone", cx - 85, cx + 85, 1205, 1262, PY - PH - 0.25, PY + PH + 0.25, 0.07)
	pbox("Gold", cx - 95, cx + 95, 1165, 1207, PY - PH - 0.18, PY + PH + 0.18, 0.06)
	pbox("Stone", cx - 73, cx + 73, 640, 1167, PY - PH, PY + PH, 0.06)
	pbox("Gold", cx - 98, cx + 98, 600, 642, PY - PH - 0.18, PY + PH + 0.18, 0.06)
	x0, _ = P(cx - 85, 0)
	x1, _ = P(cx + 85, 0)
	x2, _ = P(cx - 95, 0)
	x3, _ = P(cx + 95, 0)
	za, zb = P(0, 600)[1], P(0, 556)[1]
	hexa("StoneDark", [(x0, PY - PH - 0.05, za), (x1, PY - PH - 0.05, za), (x1, PY + PH + 0.05, za), (x0, PY + PH + 0.05, za),
		(x2, PY - PH - 0.15, zb), (x3, PY - PH - 0.15, zb), (x3, PY + PH + 0.15, zb), (x2, PY + PH + 0.15, zb)], 0.04)
	pbox("Gold", cx - 120, cx + 120, 500, 558, PY - PH - 0.35, PY + PH + 0.35, 0.08)
	# crystals: one tall cyan in the middle, two violet leaning out (picture: cyan 275..380 to row 328)
	# r6: long prisms with short faceted tips (r5's read as stubby cones), bases sunk 4 px into the cap's top
	# r7 cluster, measured on the picture's left pillar (mirrored on the right): cyan foot (325, 500), tip row 329;
	# violets lean out ~35 degrees, tips (237, 402) and (407, 402); one tiny violet point in front at the foot
	ox = cx + 17 * s  # the cluster's foot
	crystal("CrystalCyan", ox, 506, 177, 28, 50, 0, PY - 0.2, 0.68)
	# r7b: violets plumper (r7a's read as thin wedges), feet closer in so the tips land on (237, 402) / (407, 402)
	# r7c: feet further out and 30 degrees, longer body / shorter point (r7b showed only flat shards beside the cyan)
	crystal("CrystalViolet", ox + 28 * s, 504, 118, 24, 36, 30 * s, PY - 0.05, 0.7)  # outer (leans away from the panel)
	crystal("CrystalViolet", ox - 28 * s, 504, 112, 24, 34, -30 * s, PY - 0.05, 0.7)
	crystal("CrystalViolet", ox + 14 * s, 506, 42, 10, 14, -12 * s, PY - 0.75, 0.6)
	# pennant
	fy = PY - PH
	pprism("Gold", [(cx - 58, 640), (cx + 58, 640), (cx + 58, 925), (cx, 982), (cx - 58, 925)], fy - 0.12, fy + 0.02, 0.03)
	pprism("Teal", [(cx - 46, 650), (cx + 46, 650), (cx + 46, 918), (cx, 965), (cx - 46, 918)], fy - 0.2, fy - 0.1, 0.02)
	star4("Gold", cx, 700, 36, 9, fy - 0.3, fy - 0.15)
	star4("Gold", cx + 28, 735, 12, 3, fy - 0.27, fy - 0.15, 0.0)
	star4("Gold", cx, 910, 24, 6, fy - 0.28, fy - 0.15, 0.02)
	flask(cx, 822, 34, fy - 0.42, big=False)
	# carved spiral relief (raised, same stone)
	spiral("Stone", cx, 1062, 52, 2.0, fy - 0.16, 0.17, flip=-s, start=math.radians(200 if s < 0 else -20))  # r2: bolder; r6: raised deeper for the game camera

# ================================================================================================
# CENTRE: stone back, dark panel, gold frame (rounded top with the gem row), gold corner blocks
pbox("Stone", 430, 1105, 470, 1250, -0.7, 0.7, 0.06)
PANEL_FRONT = -1.0
PNL = (482, 1062, 566, 1200)
pbox("Panel", PNL[0], PNL[1], PNL[2], PNL[3], PANEL_FRONT, -0.65, 0.0)
FB0, FB1 = -1.28, -0.85
pbox("Gold", 422, 1113, 1198, 1246, FB0, FB1, 0.09)  # one chamfer: budget (r1 was 11908 tris)
pbox("Gold", 422, 484, 560, 1246, FB0, FB1, 0.09)
pbox("Gold", 1060, 1113, 560, 1246, FB0, FB1, 0.09)
R = 62
top = [(422, 568), (1113, 568)]
for (ccx, a0) in ((1113 - R, 0), (422 + R, 90)):
	for t in np.linspace(0, 1, 5):
		a = math.radians(a0 + 90 * t)
		top.append((ccx + R * math.cos(a), 462 + R - R * math.sin(a)))
pprism("Gold", top, FB0, FB1 + 0.1, 0.09)
for (bx, by) in ((452, 605), (1083, 605), (452, 1180), (1083, 1180)):
	pbox("Gold", bx - 34, bx + 34, by - 34, by + 34, FB0 - 0.18, FB1, 0.08)
for (gx, mat) in ((548, "GemRed"), (658, "GemOrange"), (768, "GemGreen"), (878, "GemBlue"), (988, "GemViolet")):
	# r6: gems 1.4x, domed, each in a bezel standing proud of the top bar
	ring("Gold", gx, 507, 52, 52, 38, 38, FB0 - 0.25, FB0 + 0.05, 16, 0.0)
	pell(mat, gx, 507, FB0 - 0.1, 40, 0.32, 40, N=12, M=5)

# ================================================================================================
# ARCH: gold rim, purple stone band, teal field; gold scrolls; gold ring medallion with the two-colour slime; gold star
ACX, ACZ = P(CX, 478)
def half_ellipse(rx, rz, n=18):
	return [(ACX + L(rx) * math.cos(math.pi * i / n), ACZ + L(rz) * math.sin(math.pi * i / n)) for i in range(n + 1)]


prism("Gold", half_ellipse(378, 282), -0.55, 0.55, 0.05)
prism("Stone", half_ellipse(352, 258), -0.68, 0.45, 0.05)
prism("Gold", half_ellipse(292, 205), -0.74, -0.6, 0.02)
prism("Teal", half_ellipse(280, 193), -0.8, -0.65, 0.02)
for s in (-1, 1):  # scrolls: a curl out at each side with its tail running in to the ring's foot
	cx = CX + s * (CX - 545)
	tx, tz = P(CX + s * 120, 448)
	spiral("Gold", cx, 410, 44, 1.3, -0.92, 0.13, flip=s, start=math.radians(-90), tail=(tx, -0.92, tz))
# medallion ring and its purple field
ring("Gold", CX, 300, 192, 172, 147, 128, -1.2, -0.55, 26, 0.05)  # r6: rim 1.5x thicker
pell("StoneDark", CX, 300, -0.8, 150, 0.12, 131, N=24, M=2)  # purple field behind the slime
# slime: one body, cut down the middle; left half pink, right half cyan; a teardrop tip on top
SX, SZ = P(768, 330)
SC = Vector((SX, -1.0, SZ))
SR = (L(132), 0.62, L(102))
for mat, keep_left in (("SlimePink", True), ("SlimeCyan", False)):
	o = ell(mat, SC, SR, N=20, M=9, pointy=1.12)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, 0), plane_no=(1, 0, 0),
		clear_outer=keep_left, clear_inner=not keep_left)
	bmesh.ops.holes_fill(bm, edges=bm.edges[:], sides=0)
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	bm.to_mesh(o.data)
	bm.free()
tip = ell("SlimeCyan", SC + Vector((L(30), 0.05, L(102) * 1.05)), (L(36), 0.3, L(52)), N=10, M=5, pointy=1.4,
	rot=Euler((0, math.radians(30), 0)))
# face: big dark eyes with two glints each, an open smile with a pink tongue
def on_front(px, py, back=0.0):  # the slime's front surface at a pixel
	x, z = P(px, py)
	u = (x - SC.x) / SR[0]
	w = (z - SC.z) / (SR[2] * (1.12 if z > SC.z else 1))
	return SC.y - SR[1] * math.sqrt(max(0.05, 1 - u * u - w * w)) + back


for s in (-1, 1):
	ex = 768 + s * 44
	pell("Ink", ex, 305, on_front(ex, 305, 0.06), 27, 0.1, 32, N=12, M=4)  # r2: bigger eyes
	pell("Glass", ex + 8, 294, on_front(ex, 305, -0.04), 10, 0.05, 10, N=8, M=3)
	pell("Glass", ex - 9, 318, on_front(ex, 305, -0.04), 5, 0.04, 5, N=6, M=2)
fy_ = on_front(768, 365, 0.03)
mz = P(0, 352)[1]
mouth = [(SC.x - L(42), mz), (SC.x + L(42), mz)] + [(SC.x + L(42) * math.cos(a), mz - L(40) * math.sin(a))
	for a in np.linspace(0.2, math.pi - 0.2, 7)]
prism("Ink", mouth, fy_ - 0.05, fy_ + 0.3, 0.02)
prism("SlimePink", [(SC.x + L(18) * math.cos(a), mz - L(22) - L(12) * math.sin(a)) for a in np.linspace(0, math.pi, 7)],
	fy_ - 0.08, fy_ + 0.1, 0.0)
star4("Gold", CX, 122, 62, 24, -1.25, -0.7, 0.05)  # r6: sits on the ring's top (ring top row 128)  # r2: fatter, like the picture's

# ================================================================================================
# apply modifiers, one mesh a colour
dg = bpy.context.evaluated_depsgraph_get()
final = {}
for o in OBJS:
	ev = o.evaluated_get(dg)
	me = bpy.data.meshes.new_from_object(ev, depsgraph=dg)
	me.transform(o.matrix_world)
	final.setdefault(o.active_material.name if o.type == "MESH" else o.data.materials[0].name, []).append(me)
for o in list(scene.objects):
	bpy.data.objects.remove(o)
parts = []
total = 0
for mat, mes in final.items():
	bm = bmesh.new()
	for me in mes:
		bm.from_mesh(me)
	bmesh.ops.triangulate(bm, faces=bm.faces)
	me = bpy.data.meshes.new(NAME + mat)
	bm.to_mesh(me)
	bm.free()
	me.materials.clear()
	me.materials.append(MATS[mat])
	for p in me.polygons:
		p.material_index = 0
	o = bpy.data.objects.new(NAME + mat, me)
	scene.collection.objects.link(o)
	parts.append(o)
	n = len(me.polygons)
	total += n
	print(f"TRIS {o.name} {n} #{COL[mat]}")
print(f"TRIS total {total} meshes {len(parts)}")
vs = [v.co for o in parts for v in o.data.vertices]
lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
print(f"SIZE studs w={hi.x - lo.x:.2f} h={hi.z - lo.z:.2f} d={hi.y - lo.y:.2f} foot_z={lo.z:.2f} y={lo.y:.2f}..{hi.y:.2f}")
px0, pz1 = P(PNL[0], PNL[2])
px1, pz0 = P(PNL[1], PNL[3])
# Roblox frame: (x, y, z) = (-bx, bz, by); front is -Z
print(f"PANEL centre=({-(px0 + px1) / 2:.3f}, {(pz0 + pz1) / 2:.3f}) front_z={PANEL_FRONT:.3f} w={px1 - px0:.3f} h={pz1 - pz0:.3f}")

# ================================================================================================
# renders (same set-up as HonorHatched)
scene.render.engine = "BLENDER_EEVEE"
scene.view_settings.view_transform = "Standard"
scene.world = bpy.data.worlds.new("w")
scene.world.use_nodes = True
bg = scene.world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (1, 1, 1, 1)
bg.inputs["Strength"].default_value = 0.6
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 2.2
sun.data.angle = math.radians(25)
sun.rotation_euler = (math.radians(55), 0, math.radians(-30))
scene.collection.objects.link(sun)
for n, m in MATS.items():
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = 0.6 if n in ("Stone", "Teal", "Panel") else 0.3
	b.inputs["Metallic"].default_value = 0.35 if n == "Gold" else 0.0
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 768
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.clip_end = 300
cam.data.ortho_scale = 1536 * K
scene.collection.objects.link(cam)
scene.camera = cam
GREY = np.array([0.86, 0.86, 0.87])


def load(path):
	img = bpy.data.images.load(path)
	w, h = img.size
	return img, np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)


def save(arr, path):
	im = bpy.data.images.new("o", arr.shape[1], arr.shape[0], alpha=True)
	im.pixels[:] = arr.ravel()
	im.filepath_raw = path
	im.file_format = "PNG"
	im.save()
	bpy.data.images.remove(im)


for view, yaw, pitch in (("front", 0.0, 0.0), ("threeq", 35.0, 8.0), ("game", 35.0, 25.0)):  # picture turns its right side to us (r1 had -35)
	r, pr = math.radians(yaw), math.radians(pitch)
	d = Vector((math.sin(r) * math.cos(pr), -math.cos(r) * math.cos(pr), math.sin(pr)))
	off = Vector((math.cos(r), math.sin(r), 0)) * (768 - CX) * K
	cam.data.type = "PERSP" if view == "game" else "ORTHO"
	cam.data.lens = 50
	cam.location = Vector((0, 0, (FOOT - 769) * K)) + off + d * (40 if view == "game" else 80)
	cam.rotation_euler = (math.radians(90) - pr, 0, r)
	raw = f"{OUT}/review/_raw_{view}.png"
	scene.render.filepath = raw
	bpy.ops.render.render(write_still=True)
	im, a = load(raw)
	al = a[..., 3:4]
	rgb = a[..., :3] * al + GREY * (1 - al)
	shot = np.concatenate([rgb, np.ones_like(al)], axis=2)
	save(shot, f"{OUT}/review/{TAG}_{view}.png")
	if view == "game":
		bpy.data.images.remove(im)
		continue
	ref_img, _ = load(f"{REF}/tripo_mutations_{'front' if view == 'front' else 'three_quarter'}.png")
	ref_img.scale(768, 768)
	ref = np.array(ref_img.pixels[:], dtype=np.float32).reshape(768, 768, 4)
	rmask = (ref[..., 3] > 0.5) & ~(ref[..., :3].min(axis=2) > 0.95)
	ref_rgb = ref[..., :3] * ref[..., 3:4] + GREY * (1 - ref[..., 3:4])
	ref_rgb[~rmask] = GREY
	both = np.concatenate([np.concatenate([ref_rgb, np.ones_like(al)], axis=2), shot], axis=1)
	save(both, f"{OUT}/review/{TAG}_{view}_cmp.png")
	if view == "front":
		mmask = a[..., 3] > 0.5
		print(f"IOU front {(rmask & mmask).sum() / max(1, (rmask | mmask).sum()):.3f}")
		diff = np.zeros((768, 768, 4), dtype=np.float32)
		diff[..., 3] = 1
		diff[..., 0] = (mmask & ~rmask)
		diff[..., 2] = (rmask & ~mmask)
		diff[..., 1] = (rmask & mmask) * 0.6
		save(diff, f"{OUT}/review/{TAG}_front_iou.png")
	bpy.data.images.remove(im)
	bpy.data.images.remove(ref_img)

# close-ups at full reference scale (1536): picture crop | render crop, boxes (x0, y0, x1, y1) in picture pixels, y down.
# r7: the owner called the crystals and laurels wrong; these crops are how they are checked.
scene.render.resolution_x = scene.render.resolution_y = 1536
CROPS = {"front": {"crystal": ((200, 300, 470, 520),) * 2, "laurel": ((580, 1220, 960, 1420),) * 2,
	"flask": ((690, 1225, 850, 1410),) * 2, "bannerflask": ((280, 745, 410, 880),) * 2},
	"threeq": {"crystal": ((920, 240, 1200, 470), (980, 350, 1260, 580)), "laurel": ((480, 1130, 860, 1350), (500, 1220, 880, 1440))}}
for view, yaw, pitch in (("front", 0.0, 0.0), ("threeq", 35.0, 8.0)):
	r, pr = math.radians(yaw), math.radians(pitch)
	d = Vector((math.sin(r) * math.cos(pr), -math.cos(r) * math.cos(pr), math.sin(pr)))
	cam.data.type = "ORTHO"
	cam.location = Vector((0, 0, (FOOT - 769) * K)) + Vector((math.cos(r), math.sin(r), 0)) * (768 - CX) * K + d * 80
	cam.rotation_euler = (math.radians(90) - pr, 0, r)
	scene.render.filepath = f"{OUT}/review/_raw_big.png"
	bpy.ops.render.render(write_still=True)
	im, a = load(f"{OUT}/review/_raw_big.png")
	shot = a[..., :3] * a[..., 3:4] + GREY * (1 - a[..., 3:4])
	ref_img, ref = load(f"{REF}/tripo_mutations_{'front' if view == 'front' else 'three_quarter'}.png")
	rgb = ref[..., :3] * ref[..., 3:4] + GREY * (1 - ref[..., 3:4])
	for name, (rb, mb) in CROPS[view].items():
		cut = lambda arr, b: arr[1536 - b[3]:1536 - b[1], b[0]:b[2]]
		A, B = cut(rgb, rb), cut(shot, mb)
		h = min(A.shape[0], B.shape[0])
		pair = np.concatenate([A[:h], np.full((h, 8, 3), 1.0), B[:h]], axis=1)
		save(np.concatenate([pair, np.ones((h, pair.shape[1], 1))], axis=2).astype(np.float32), f"{OUT}/review/{TAG}_crop_{name}_{view}.png")
	bpy.data.images.remove(im)
	bpy.data.images.remove(ref_img)

# ================================================================================================
bpy.ops.object.select_all(action="DESELECT")
for o in parts:
	o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.export_scene.fbx(filepath=f"{OUT}/{NAME}.fbx", use_selection=True, object_types={"MESH"},
	axis_forward="-Z", axis_up="Y", apply_scale_options="FBX_SCALE_ALL", apply_unit_scale=True,
	use_space_transform=True, bake_space_transform=False, mesh_smooth_type="FACE", use_mesh_modifiers=False,
	use_tspace=False, path_mode="AUTO", embed_textures=False)
bpy.ops.export_scene.gltf(filepath=f"{OUT}/{NAME}.glb", export_format="GLB", use_selection=True, export_yup=True, export_apply=False)
print("DONE")
