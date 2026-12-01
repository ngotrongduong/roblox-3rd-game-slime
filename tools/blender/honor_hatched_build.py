# "Most Slimes Hatched" honour board built from scratch (owner 2026-12-01: the Tripo model looked ugly, "try one board in
# Blender"). Reference: art/concepts/honor_boards/hatched.webp (front crop tripo_hatched_front.png, 1536 px square).
# Every X/Z comes from pixels of that front crop through P(): foot at row 1450, top of the egg at row 88, centre column 780,
# so k = 17.16 studs / 1362 px. Depths (Y) are inferred from the three-quarter view. 1 Blender unit = 1 stud, origin at
# the foot's middle, front -Y in Blender = -Z in Roblox (same export as honor_boards.py). One mesh per colour.
# Writes art/models/honor_boards/v2/HonorHatched.{fbx,glb} and review/{front,threeq}{,_cmp}.png; prints TRIS, PANEL, IOU.
# Run: tools/blender/honor_hatched_build.ps1
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Matrix, Vector, Euler

NAME = "HonorHatched"
OUT = "C:/Roblox 3rd game/art/models/honor_boards/v2"
REF = "C:/Roblox 3rd game/art/concepts/honor_boards"
os.makedirs(OUT + "/review", exist_ok=True)
TAG = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "r"  # round name, prefixes the review pictures
K = 17.16 / 1362.0  # studs per reference pixel
CX, FOOT = 780.0, 1450.0


def P(px, py):
	return ((px - CX) * K, (FOOT - py) * K)


def L(px):  # a pixel length in studs
	return px * K


COL = {  # measured on hatched.webp (flat-lit middle of each area)
	"Stone": "DFC49B", "Cream": "FBE9C3", "Panel": "2B2125", "Gold": "F6B31F", "Wood": "B0622A",
	"RoofTile": "2A45B8", "Banner": "E2405C", "EggSpot": "F27E98", "Slime": "EE4C84", "Ink": "4A1A2C", "Glint": "FFFFFF",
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


def mk(mat, bm, bevel=0.0, seg=2, smooth=False):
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
		b.harden_normals = False
	OBJS.append(o)
	return o


def hexa(mat, pts, bevel=0.04, seg=1):  # 8 corners: bottom quad then top quad, same winding
	bm = bmesh.new()
	v = [bm.verts.new(p) for p in pts]
	for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
		bm.faces.new([v[i] for i in f])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk(mat, bm, bevel, seg)


def box(mat, x0, x1, z0, z1, y0, y1, bevel=0.06, seg=1):  # one chamfer: two segments doubled the triangles (round 1)
	return hexa(mat, [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
		(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], bevel, seg)


def pbox(mat, px0, px1, py0, py1, y0, y1, bevel=0.06, seg=1):  # a box from reference pixels (py0 top, py1 bottom)
	x0, z1 = P(px0, py0)
	x1, z0 = P(px1, py1)
	return box(mat, x0, x1, z0, z1, y0, y1, bevel, seg)


def prism(mat, pts, y0, y1, bevel=0.04, seg=1):  # polygon in (x, z) studs, extruded along Y
	bm = bmesh.new()
	f = bm.faces.new([bm.verts.new((x, y0, z)) for x, z in pts])
	r = bmesh.ops.extrude_face_region(bm, geom=[f])
	bmesh.ops.translate(bm, vec=(0, y1 - y0, 0), verts=[e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	return mk(mat, bm, bevel, seg)


def pprism(mat, pxs, y0, y1, bevel=0.04, seg=1):
	return prism(mat, [P(a, b) for a, b in pxs], y0, y1, bevel, seg)


def ell(mat, c, r, lo=None, hi=None, N=20, M=8, pointy=1.15, solid=0.0, rot=None, scale=1.0):
	"""Ellipsoid patch between latitude functions lo(a)/hi(a) (degrees; None = pole). a = azimuth, -90 = front (-Y)."""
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
	if solid:
		s = o.modifiers.new("s", "SOLIDIFY")
		s.thickness = solid
		s.offset = -1
	o.matrix_world = Matrix.Translation(c) @ ((rot or Euler()).to_matrix().to_4x4())
	return o


def egg_point(r, lat, a, pointy=1.15):
	la = math.radians(lat)
	p = Vector((math.cos(la) * math.cos(a) * r[0], math.cos(la) * math.sin(a) * r[1], math.sin(la) * r[2] * (pointy if la > 0 else 1)))
	n = Vector((p.x / r[0] ** 2, p.y / r[1] ** 2, p.z / (r[2] * (pointy if la > 0 else 1)) ** 2)).normalized()
	return p, n


def dab(mat, c, r, lat, az, size, depth=0.35, sink=0.4, N=8, pointy=1.15):
	"""A flattened round dab (spot, eye, glint) lying on an egg/sphere surface at (lat, azimuth in degrees)."""
	p, n = egg_point(r, lat, math.radians(az), pointy)
	q = Vector((0, 0, 1)).rotation_difference(n)
	o = ell(mat, Vector((0, 0, 0)), (size[0], size[1], size[0] * depth), N=N, M=3, pointy=1.0)
	o.matrix_world = Matrix.Translation(c + p + n * (size[0] * depth * (1 - 2 * sink))) @ q.to_matrix().to_4x4() @ o.matrix_world
	return o


def zig(base, amp, teeth, phase=0.0):  # a latitude function: zigzag around `base`
	def f(a):
		u = (a / (2 * math.pi) * teeth + phase) % 1.0
		return base + amp * (1 - 4 * abs(u - 0.5))
	return f


def rot_y(objs, centre, deg):  # turn finished pieces about a point in the XZ plane (Blender Y axis)
	m = Matrix.Translation(centre) @ Matrix.Rotation(math.radians(deg), 4, "Y") @ Matrix.Translation(-centre)
	for o in objs:
		o.matrix_world = m @ o.matrix_world


# ================================================================================================
# PLINTH (Stone): two broad tiers of blocks, two steps in the middle, a base block under each pillar
def blocks(px0, px1, py0, py1, y0, y1, n):
	w = (px1 - px0) / n
	for i in range(n):
		pbox("Stone", px0 + i * w + 1, px0 + (i + 1) * w - 1, py0, py1, y0, y1, 0.07)


blocks(278, 1282, 1370, 1450, -2.15, 2.15, 4)
blocks(292, 1268, 1312, 1370, -1.95, 1.95, 4)
blocks(405, 1155, 1252, 1312, -1.70, 1.60, 3)
blocks(455, 1105, 1195, 1252, -1.40, 1.50, 3)
for s in (-1, 1):
	cx = 780 + s * (780 - 385)
	pbox("Stone", cx - 68, cx + 68, 1195, 1312, -1.20, 0.60, 0.07)

# ================================================================================================
# PILLARS (Cream shafts, Gold bands, gold egg finials, red banners, gold diamonds)
PY, PH = -0.30, 0.80  # pillar centre depth, half depth (inferred: square, as wide as it is deep)
for s in (-1, 1):
	cx = 780 + s * (780 - 382)
	pbox("Cream", cx - 63, cx + 63, 718, 1152, PY - PH, PY + PH, 0.06)
	pbox("Gold", cx - 76, cx + 76, 1150, 1196, PY - PH - 0.12, PY + PH + 0.12, 0.06)  # foot band
	pbox("Gold", cx - 72, cx + 72, 698, 722, PY - PH - 0.10, PY + PH + 0.10, 0.05)  # neck band
	pbox("Cream", cx - 66, cx + 66, 688, 700, PY - PH - 0.03, PY + PH + 0.03, 0.03)
	pbox("Gold", cx - 86, cx + 86, 630, 690, PY - PH - 0.20, PY + PH + 0.20, 0.07)  # cap
	pbox("Gold", cx - 60, cx + 60, 612, 632, PY - 0.55, PY + 0.55, 0.05)  # finial seat
	x, z = P(cx, 578)  # widest row; egg 515..615 in the picture, so 37 px below and 60 above (round 1 read as a ball)
	# the crack is a step: the top half sits 5% proud of the bottom along a zigzag (one colour can not draw a line)
	ell("Gold", Vector((x, PY, z)), (L(46), L(46), L(38)), N=12, M=6, pointy=1.7)
	# r8: a raised zigzag band round the middle reads as the picture's crack line
	ell("Gold", Vector((x, PY, z)), (L(46), L(46), L(38)), lo=zig(0, 9, 6), hi=zig(13, 9, 6), N=18, M=1, pointy=1.7, solid=0.06, scale=1.07)
	# banner: gold shield shape, red inset in front, cream egg emblem with a red zigzag
	gold = [(cx - 72, 718), (cx + 72, 718), (cx + 72, 935), (cx, 990), (cx - 72, 935)]
	red = [(cx - 58, 730), (cx + 58, 730), (cx + 58, 925), (cx, 972), (cx - 58, 925)]
	fy = PY - PH
	pprism("Gold", gold, fy - 0.14, fy + 0.02, 0.04)
	pprism("Banner", red, fy - 0.24, fy - 0.12, 0.03)
	ex, ez = P(cx, 838)
	ell("Cream", Vector((ex, fy - 0.24, ez)), (L(40), 0.10, L(42)), N=12, M=4, pointy=1.15)
	zz = [(cx - 40 + i * 10, 840 - (8 if i % 2 else -6)) for i in range(9)]
	zz += [(cx + 40 - i * 10, 856 - (8 if (8 - i) % 2 else -6)) for i in range(9)]
	pprism("Banner", zz, fy - 0.37, fy - 0.27, 0.0)
	# diamond
	pprism("Gold", [(cx, 1034), (cx + 25, 1072), (cx, 1110), (cx - 25, 1072)], fy - 0.14, fy + 0.02, 0.05)

# ================================================================================================
# CENTRE: wood back, dark panel, gold frame with square corner blocks
pbox("Wood", 448, 1112, 445, 1195, -0.60, 0.80, 0.06)
PANEL_FRONT = -1.20
pbox("Panel", 535, 1025, 538, 1097, PANEL_FRONT, -0.60, 0.0)
FB0, FB1 = -1.45, -0.95  # frame bar depth
# r8: rounder bevels on the bars and bigger, prouder corner blocks so the gold catches light
pbox("Gold", 485, 1075, 492, 540, FB0, FB1, 0.11, 2)  # top bar
pbox("Gold", 485, 1075, 1095, 1140, FB0, FB1, 0.11, 2)  # bottom bar
pbox("Gold", 485, 537, 492, 1140, FB0, FB1, 0.11, 2)  # left
pbox("Gold", 1023, 1075, 492, 1140, FB0, FB1, 0.11, 2)  # right
for cxp in (508, 1052):
	for cyp in (515, 1118):
		pbox("Gold", cxp - 50, cxp + 50, cyp - 48, cyp + 48, FB0 - 0.28, FB1 + 0.05, 0.12, 1)

# ================================================================================================
# ROOF: wood eave rim with a gold band, a hipped roof of blue tile rows, a wood gable, the cream crest
x0, _ = P(322, 0)
x1, _ = P(1238, 0)
_, zw0 = P(0, 472)
_, zw1 = P(0, 440)
_, zg1 = P(0, 420)
box("Wood", x0 + 0.1, x1 - 0.1, zw0, zw1, -1.50, 1.50, 0.06)
box("Gold", x0, x1, zw1, zg1, -1.62, 1.62, 0.05)
W0, D0, Z0 = x1 - 0.15, 1.55, zg1  # roof foot
Wt, _ = P(1135, 0)
_, Z1 = P(0, 300)
Dt = 0.3  # r8: a lower front pitch so the tile rows face the game camera


def roof_face(a, b, c, d, rows=4, cols=6, th=0.2):
	"""Wedge shingles on the quad a(b) bottom edge -> d(c) top edge: thick at the foot, thin at the head, so every
	row shows a step over the next (r7's thin even slabs read as flat blue)."""
	nrm = (b - a).cross(d - a).normalized()
	if nrm.z < 0:
		nrm = -nrm
	for r in range(rows):
		t0, t1 = r / rows, min(1.0, (r + 1) / rows + 0.06)
		lo0, lo1 = a.lerp(d, t0), b.lerp(c, t0)
		hi0, hi1 = a.lerp(d, t1), b.lerp(c, t1)
		off = (r % 2) * 0.5 / cols
		for k in range(cols + (1 if r % 2 else 0)):
			u0 = max(0.0, k / cols - off) + 0.012
			u1 = min(1.0, (k + 1) / cols - off) - 0.012
			if u1 <= u0:
				continue
			q = [lo0.lerp(lo1, u0), lo0.lerp(lo1, u1), hi0.lerp(hi1, u1), hi0.lerp(hi1, u0)]
			top = [q[0] + nrm * th, q[1] + nrm * th, q[2] + nrm * th * 0.35, q[3] + nrm * th * 0.35]
			hexa("RoofTile", [p - nrm * 0.02 for p in q] + top, 0.0)  # no bevel: budget (round 2)


A = [Vector((-W0, -D0, Z0)), Vector((W0, -D0, Z0)), Vector((W0, D0, Z0)), Vector((-W0, D0, Z0))]
B = [Vector((-Wt, -Dt, Z1)), Vector((Wt, -Dt, Z1)), Vector((Wt, Dt, Z1)), Vector((-Wt, Dt, Z1))]
hexa("RoofTile", A + B, 0.0)  # core under the tiles
# 3 rows: 4 rows of bevelled tiles alone cost 4588 triangles (round 1); the back keeps the plain core
roof_face(A[0], A[1], B[1], B[0], 5, 8)  # front
roof_face(A[1], A[2], B[2], B[1], 5, 3)  # right side
roof_face(A[3], A[0], B[0], B[3], 5, 3)  # left side
box("Gold", -Wt - 0.05, Wt + 0.05, Z1 - 0.02, Z1 + 0.16, -Dt - 0.05, Dt + 0.05, 0.05)  # ridge cap
# gable: wood pediment in front of the roof, two proud rafters on its sloped edges
GY0 = -1.62
pprism("Wood", [(452, 445), (780, 238), (1108, 445)], GY0, 0.2, 0.05)
for s in (-1, 1):
	a = (780 + s * 335, 448)
	b = (780, 228)
	ax, az = P(*a)
	bx, bz = P(*b)
	d = Vector((bx - ax, bz - az)).normalized()
	n = Vector((-d.y, d.x)) * L(34) * (1 if s < 0 else -1)
	pts = [(ax, az), (bx, bz), (bx - n.x, bz - n.y), (ax - n.x, az - n.y)]
	prism("Wood", pts, GY0 - 0.16, GY0 + 0.05, 0.05)
# crest: three pointed arches of cream on a gold edge
SP = [(470, 655), (655, 905), (905, 1090)]


def crest(lift, base=True):
	pts = [P(1090, 500), P(470, 500)] if base else []
	for (l, r) in SP:
		m = (l + r) / 2
		top = (378 if l == 655 else 400) - lift
		cusp = 480 - lift  # deep cusps: round 2's arches read as low humps
		for t in np.linspace(0, 1, 7):
			pts.append(P(l + (m - l) * t, cusp - (cusp - top) * t * (1.6 - 0.6 * t)))
		for t in np.linspace(1, 0, 7)[1:]:
			pts.append(P(r - (r - m) * t, cusp - (cusp - top) * t * (1.6 - 0.6 * t)))
	return pts


prism("Cream", crest(0), GY0 - 0.32, GY0 - 0.12, 0.04)
# r8: a thick gold rim following every scallop, proud of the cream (top curve, then the same curve 20 px lower)
rim = crest(6, False)
prism("Gold", rim + [(x, z - L(26)) for x, z in reversed(rim)], GY0 - 0.44, GY0 - 0.2, 0.05)

# ================================================================================================
# TOP: cracked egg (lower shell), pink slime peeking out, lifted top shell, gold burst rays
ex, ez = P(780, 348)
EC = Vector((ex, -0.95, ez))
ER = (L(158), 1.35, L(92))  # picture: x 625..935; rim zigzag high in front (round 2 rim sat too low)
# rim at row ~320, under the mouth (a rim at 34 degrees hid it, round 5)
ell("Cream", EC, ER, hi=zig(14, 12, 6, 0.25), N=18, M=4, pointy=1.25, solid=0.10)
for lat, az, sz in ((-20, -125, 0.42), (5, -50, 0.36), (-38, -80, 0.30), (-10, -160, 0.34), (-5, -18, 0.30), (-25, 150, 0.34), (-20, 30, 0.34)):
	dab("EggSpot", EC, ER, lat, az, (sz, sz), 0.12, 0.3)  # flat painted spots, not bumps (round 2)
sx, sz_ = P(780, 272)
SC = Vector((sx, -0.9, sz_))
SR = L(122)  # r8: rounder and bigger, sitting in the shell (r7 read small and squashed)
SRR = (SR, SR * 0.88, SR * 0.97)
ell("Slime", SC, SRR, N=18, M=9, pointy=1.0)
# face (front is azimuth -90): big oval eyes with glints, a D-shaped open smile with a tongue, rosy cheeks
for s in (-1, 1):
	dab("Ink", SC, SRR, 16, -90 + s * 19, (0.22, 0.32), 0.3, 0.3, 10, 1.0)
	dab("Glint", SC, (SR * 1.05, SR * 0.93, SR * 1.02), 24, -90 + s * 19 + s * 4, (0.1, 0.1), 0.5, 0.0, 8, 1.0)
	dab("Banner", SC, SRR, -2, -90 + s * 40, (0.22, 0.14), 0.2, 0.4, 8, 1.0)  # cheeks
fy_ = SC.y - SRR[1] * math.cos(math.radians(8))  # the slime's front just under the eyes
mz = SC.z - SR * 0.2
mouth = [(SC.x - 0.3, mz + 0.06), (SC.x + 0.3, mz + 0.06)] + [(SC.x + 0.3 * math.cos(a), mz + 0.06 - 0.3 * math.sin(a))
	for a in np.linspace(0.25, math.pi - 0.25, 7)]
prism("Ink", mouth, fy_ - 0.06, fy_ + 0.25, 0.02)
prism("EggSpot", [(SC.x + 0.17 * math.cos(a), mz - 0.12 - 0.11 * math.sin(a)) for a in np.linspace(0, math.pi, 7)],
	fy_ - 0.09, fy_ + 0.1, 0.0)  # tongue
# lifted top shell: built upright at its own centre, then tipped back and to the left, resting on the head
tx, tz = P(760, 150)
TC = Vector((tx, -0.9, tz))
TR = (L(128), 1.05, L(78))  # the picture's lid spans x 640..880 (round 1 was too small)
lid = [ell("Cream", TC, TR, lo=zig(-12, 12, 7), N=14, M=4, pointy=1.3, solid=0.10)]
for lat, az, sz in ((40, -110, 0.36), (25, -40, 0.30), (55, 160, 0.30), (20, -150, 0.26)):
	lid.append(dab("EggSpot", TC, (TR[0], TR[1], TR[2] * 1.3 / 1.15), lat, az, (sz, sz), 0.12, 0.3))
rot_y(lid, TC, -16)  # picture: the lid's rim rises to the right (round 3 tipped it the wrong way)
m_back = Matrix.Translation(TC) @ Matrix.Rotation(math.radians(-22), 4, "X") @ Matrix.Translation(-TC)
for o in lid:  # r8: tipped back so the zigzag rim shows from the front
	o.matrix_world = m_back @ o.matrix_world
# burst rays: three short gold bars each side (left measured, right mirrored)
RAYS = [((520, 205), (588, 228)), ((556, 132), (600, 196)), ((690, 95), (700, 120))]
for (a, b) in RAYS[:2]:
	for s in (-1, 1):
		ax, az = P(*a)
		bx, bz = P(*b)
		ax, bx = ax * s, bx * s
		d = Vector((bx - ax, bz - az))
		n = Vector((-d.y, d.x)).normalized()
		w0, w1 = L(13), L(20)
		prism("Gold", [(ax + n.x * w0, az + n.y * w0), (bx + n.x * w1, bz + n.y * w1), (bx - n.x * w1, bz - n.y * w1),
			(ax - n.x * w0, az - n.y * w0)], -1.15, -0.85, 0.06)

# ================================================================================================
# WREATH at the panel's foot: gold laurel branches round a cream egg with pink zigzags, a red ribbon with forked ends
wx, wz = P(780, 1262)
WC = Vector((wx, -2.18, wz))
WR = (L(72), 0.55, L(78))
ell("Cream", WC, WR, N=16, M=8, pointy=1.25)
ell("EggSpot", WC, WR, lo=zig(10, 7, 6), hi=zig(20, 7, 6), N=24, M=1, pointy=1.25, scale=1.03)
ell("EggSpot", WC, WR, lo=zig(-32, 7, 6, 0.5), hi=zig(-22, 7, 6, 0.5), N=24, M=1, pointy=1.25, scale=1.03)
dab("EggSpot", WC, WR, 62, -90, (0.25, 0.25), 0.3, 0.45)
# laurel: leaves along two arcs, a thin stem under them
ccx, ccz = P(780, 1250)
RX, RZ = L(165), L(120)  # r8: two arcs hugging the egg (r7's wide arcs stood apart from it)
for s in (-1, 1):
	pts = []
	for i in range(9):
		th = math.radians(255 - i * 15) if s < 0 else math.radians(-75 + i * 15)  # r9: 19-degree steps closed the ring
		pts.append(Vector((ccx + math.cos(th) * RX, -2.45, ccz + math.sin(th) * RZ)))
	cu = bpy.data.curves.new("stem", "CURVE")
	cu.dimensions = "3D"
	cu.bevel_depth = 0.05
	cu.bevel_resolution = 0
	cu.resolution_u = 2
	sp = cu.splines.new("POLY")
	sp.points.add(len(pts) - 1)
	for p, q in zip(sp.points, pts):
		p.co = (*q, 1)
	co = bpy.data.objects.new("stem", cu)
	scene.collection.objects.link(co)
	co.data.materials.append(MATS["Gold"])
	OBJS.append(co)
	for i in range(1, 9):
		p = pts[i]
		t = (pts[min(i + 1, 8)] - pts[i - 1]).normalized()
		ang = math.atan2(t.z, t.x)
		size = 0.7 - 0.025 * i  # leaf length; r8 ellipsoid leaves read as beads, so a pointed lens-shaped slab
		dirs = [ang + math.radians(45), ang - math.radians(45)] + ([ang] if i == 8 else [])
		for a2 in dirs:
			u = Vector((math.cos(a2), math.sin(a2)))
			v = Vector((-u.y, u.x))
			base = Vector((p.x, p.z)) + u * 0.05
			outline = [base + u * (size * tt) + v * (size * 0.34 * math.sin(math.pi * tt) * sg)
				for sg in (1, -1) for tt in ((0.15, 0.35, 0.6, 0.85) if sg > 0 else (1.0, 0.85, 0.6, 0.35, 0.15, 0.0))]
			prism("Gold", [(q.x, q.y) for q in outline], -2.55, -2.37, 0.0)  # bevel on the concave outline cost 1800 tris (r9)
# ribbon: a curved band with two forked tails, each on a gold backing
# r8: a swept band that dips round the egg's foot, comes forward in the middle and lifts into forked tails
def ribbon(mat, half_w, dy, thick):
	bm = bmesh.new()
	n = 13
	top, bot = [], []
	for i in range(n):
		u = i / (n - 1) * 2 - 1  # -1 left tip .. 1 right tip
		x = u * L(300)
		zc = P(0, 1372)[1] + L(55) * u ** 4 - L(18) * (1 - u ** 2)  # dips under the egg, tips lift (r9 too soft, r10's 100 px read as horns)
		y = -2.75 + 0.45 * u ** 2 + dy  # forward in the middle, curling back at the tails
		tilt = L(14) * u  # the band twists a little toward its tips
		top.append(bm.verts.new((x - tilt * 0.3, y, zc + half_w)))
		bot.append(bm.verts.new((x + tilt * 0.3, y + 0.05, zc - half_w)))
	# forked ends: the end segment is a pentagon with a notch pushed in between its two outer corners
	mL = bm.verts.new((top[0].co + bot[0].co) / 2 + (top[1].co - top[0].co) * 0.8)
	mR = bm.verts.new((top[-1].co + bot[-1].co) / 2 + (top[-2].co - top[-1].co) * 0.8)
	for i in range(n - 1):
		if i == 0:
			bm.faces.new((mL, bot[0], bot[1], top[1], top[0]))
		elif i == n - 2:
			bm.faces.new((bot[i], bot[i + 1], mR, top[i + 1], top[i]))
		else:
			bm.faces.new((bot[i], bot[i + 1], top[i + 1], top[i]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	o = mk(mat, bm)
	s = o.modifiers.new("s", "SOLIDIFY")
	s.thickness = thick
	return o


ribbon("Gold", L(34), 0.06, 0.08)  # gold edge showing above and below the red
ribbon("Banner", L(26), -0.04, 0.1)
k_ = P(780, 1360)  # r9: the knot at 1385 hung under the band
ell("Banner", Vector((k_[0], -2.95, k_[1])), (0.32, 0.18, 0.26), N=10, M=4, pointy=1.0)  # the knot
for s in (-1, 1):  # two loops of the bow beside the knot
	ell("Banner", Vector((k_[0] + s * 0.55, -2.85, k_[1] + 0.05)), (0.42, 0.14, 0.26), N=10, M=4, pointy=1.0,
		rot=Euler((0, math.radians(-s * 15), 0)))

# ================================================================================================
# apply modifiers, one mesh a colour
dg = bpy.context.evaluated_depsgraph_get()
final = {}
for o in OBJS:
	ev = o.evaluated_get(dg)
	me = bpy.data.meshes.new_from_object(ev, depsgraph=dg)
	me.transform(o.matrix_world)
	mat = o.active_material.name if o.type == "MESH" else "Gold"
	final.setdefault(mat, []).append(me)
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
print(f"TRIS total {total}")
lo = Vector((min(v.co.x for o in parts for v in o.data.vertices), min(v.co.y for o in parts for v in o.data.vertices), min(v.co.z for o in parts for v in o.data.vertices)))
hi = Vector((max(v.co.x for o in parts for v in o.data.vertices), max(v.co.y for o in parts for v in o.data.vertices), max(v.co.z for o in parts for v in o.data.vertices)))
print(f"SIZE studs w={hi.x - lo.x:.2f} h={hi.z - lo.z:.2f} d={hi.y - lo.y:.2f} foot_z={lo.z:.2f}")
px0, pz1 = P(535, 538)
px1, pz0 = P(1025, 1097)
# Roblox frame: (x, y, z) = (-bx, bz, by); front is -Z
print(f"PANEL centre=({-(px0 + px1) / 2:.3f}, {(pz0 + pz1) / 2:.3f}) front_z={PANEL_FRONT:.3f} w={px1 - px0:.3f} h={pz1 - pz0:.3f}")

# ================================================================================================
# renders: front and three-quarter, light grey, soft studio light; side by side with the reference; silhouette IoU
# EEVEE, a soft key light and a bright grey sky: Workbench's studio light left every colour grey (rounds 1-2)
scene.render.engine = "BLENDER_EEVEE"
scene.view_settings.view_transform = "Standard"
scene.world = bpy.data.worlds.new("w")
scene.world.use_nodes = True
bg = scene.world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (1, 1, 1, 1)
bg.inputs["Strength"].default_value = 0.6  # 0.75 bleached the stone (round 3)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 2.2
sun.data.angle = math.radians(25)
sun.rotation_euler = (math.radians(55), 0, math.radians(-30))
scene.collection.objects.link(sun)
for n, m in MATS.items():
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = 0.3 if n in ("Gold", "Slime", "Glint", "Ink") else 0.6
	b.inputs["Metallic"].default_value = 0.35 if n == "Gold" else 0.0
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 768
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.type = "ORTHO"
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


# "game": the player's view, perspective from 14 m (40 studs), 25 degrees above, front three-quarter
for view, yaw, pitch in (("front", 0.0, 0.0), ("threeq", -35.0, 8.0), ("game", -35.0, 25.0)):
	r, pr = math.radians(yaw), math.radians(pitch)
	d = Vector((math.sin(r) * math.cos(pr), -math.cos(r) * math.cos(pr), math.sin(pr)))
	off = Vector((math.cos(r), math.sin(r), 0)) * (-768 + 780) * K * -1  # the picture's model sits 12 px right of centre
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
	ref_img, _ = load(f"{REF}/tripo_hatched_{'front' if view == 'front' else 'three_quarter'}.png")
	ref_img.scale(768, 768)
	ref = np.array(ref_img.pixels[:], dtype=np.float32).reshape(768, 768, 4)
	rmask = (ref[..., 3] > 0.5) & ~(ref[..., :3].min(axis=2) > 0.95)
	ref_rgb = ref[..., :3] * ref[..., 3:4] + GREY * (1 - ref[..., 3:4])
	ref_rgb[~rmask] = GREY
	both = np.concatenate([np.concatenate([ref_rgb, np.ones_like(al)], axis=2), shot], axis=1)
	save(both, f"{OUT}/review/{TAG}_{view}_cmp.png")
	if view == "front":
		mmask = a[..., 3] > 0.5
		iou = (rmask & mmask).sum() / max(1, (rmask | mmask).sum())
		print(f"IOU front {iou:.3f}")
		diff = np.zeros((768, 768, 4), dtype=np.float32)
		diff[..., 3] = 1
		diff[..., 0] = (mmask & ~rmask)  # red: model only
		diff[..., 2] = (rmask & ~mmask)  # blue: picture only
		diff[..., 1] = (rmask & mmask) * 0.6
		save(diff, f"{OUT}/review/{TAG}_front_iou.png")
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
