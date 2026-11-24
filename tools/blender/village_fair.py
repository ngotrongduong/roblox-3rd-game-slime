# The village fair's props rebuilt in Blender (the owner, 2026-11-24: the old ones came from Meshy or a free library, their
# quality uneven, their styles mixed, their colours too loud). Each keeps the SAME design as its old model (shape, parts,
# goods: art/models/props/meshy/stall/stall_pieces.glb, art/models/props/meshy/stallitems/stallitems_pieces.glb, their
# sheet_front.png renders, and the Studio shots of the old fair) and wears the village palette of the era it arrives in:
#   1 thatch straw and warm timber; 2 white-painted timber with blue; 3 stone with red tiles; 4 brick, dark iron, copper,
#   green goo glass; 5 white marble, gold and royal blue. Muted, cozy, never neon (colours from landmark_bodies.K_PAINT /
#   PAINT where the village has them, the rest inferred to sit beside them).
# Built in METRES (1 m = 2.857 studs, a player 1.75 m) and scaled to studs at the end. The pivot is the FRONT-CENTRE of the
# footprint on the ground, the front on Blender +Y = Roblox -Z (as the landmarks'); x across, the body runs back to -y.
# One mesh a material, named <Key>_<Colour>; colours in PAL. Heights are the brief's real heights (printed, measured).
# Run: tools/blender/village_fair.ps1 (FAIR_ONLY=FairCart1,FairBakery builds only those). Out: art/models/fair/blender/
# (an FBX and a front three-quarter PNG a piece, pieces.json, fair_rows.txt, and fair_sheet.png: every piece side by side
# with a 1.75 m figure).
import json
import math
import os
import sys

os.environ["LANDMARK_BODIES"] = "NONE"
sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
import granary_pieces as G  # noqa: E402
import landmark_bodies as L  # noqa: E402
from granary_pieces import M  # noqa: E402
import fair_carts  # noqa: E402  (the five market carts, built to the owner's favourite picture)

PI, TAU = math.pi, 2 * math.pi
S = 2.857
rgb = L.rgb
K1, K2, K3, K4, K5 = (L.K_PAINT[e] for e in (1, 2, 3, 4, 5))
# the palette: the village's own (K_PAINT) where it has one, the rest muted to sit beside them
PAL = {
	"Timber": K1["Beam"], "TimberDark": K1["Board"], "Plank": rgb(186, 128, 76), "Straw": K1["Roof"],
	"FootStone": K1["Stone"], "Canvas": rgb(245, 232, 205), "CanvasRed": rgb(196, 84, 68), "CanvasBlue": rgb(82, 122, 182),
	"WhitePaint": K2["Wall"], "BluePaint": rgb(80, 120, 168), "Stone": K3["Lower"], "TileRed": K3["Roof"],
	"Iron": K4["Beam"], "Copper": rgb(184, 112, 70), "Brick": K4["Lower"], "GooGlass": rgb(150, 204, 176), "Goo": rgb(92, 172, 108),
	"Marble": K5["Wall"], "Gold": rgb(214, 172, 74), "Royal": K5["Roof"], "Glow": K1["Glass"],
	"Apple": rgb(186, 52, 46), "Tomato": rgb(206, 72, 52), "Carrot": rgb(222, 118, 50), "Leaf": rgb(96, 140, 64),
	"Cabbage": rgb(146, 184, 100), "Pumpkin": rgb(214, 132, 54), "Plum": rgb(118, 82, 128), "Bread": rgb(204, 146, 80),
	"BloomPink": rgb(216, 124, 146), "BloomViolet": rgb(146, 108, 168), "Scoop": rgb(232, 182, 176), "Honey": rgb(214, 160, 70),
	"JarBlue": rgb(110, 146, 184), "Skin": rgb(220, 180, 140),
}
G.COL.update(PAL)
GOODS = {"Apple", "Tomato", "Carrot", "Cabbage", "Pumpkin", "Plum", "Bread", "BloomPink", "BloomViolet", "Scoop", "Leaf", "Glow"}

G.OUT = "C:/Roblox 3rd game/art/models/fair/blender/"
MAXCOL = 6
MERGE = {"Tomato": "Apple", "Plum": "Apple", "Pumpkin": "Carrot", "Cabbage": "Leaf"}


# ---------------------------------------------------------------- daylight pictures (a warm sun, a soft sky fill)
def lin(c):
	return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


def daylight(sc):
	# Roblox-like daylight: a strong warm sun with a crisp shadow on a light ground, a soft cool fill, slightly glossy paint
	if "Ground" not in bpy.data.objects:
		me = bpy.data.meshes.new("Ground")
		me.from_pydata([(-5000, -5000, -0.01), (5000, -5000, -0.01), (5000, 5000, -0.01), (-5000, 5000, -0.01)], [], [(0, 1, 2, 3)])
		gm = bpy.data.materials.new("GroundMat")
		gm.diffuse_color = (0.93, 0.92, 0.89, 1.0)
		me.materials.append(gm)
		sc.collection.objects.link(bpy.data.objects.new("Ground", me))
	for mat in bpy.data.materials:
		mat.use_nodes = True
		bsdf = mat.node_tree.nodes.get("Principled BSDF")
		if bsdf:
			if not bsdf.inputs["Base Color"].is_linked:
				bsdf.inputs["Base Color"].default_value = lin(tuple(mat.diffuse_color)[:3]) + (1.0,)
			bsdf.inputs["Roughness"].default_value = 0.35
	for name, rot, col, power in (("Sun", (math.radians(45), 0, math.radians(150)), (1.0, 0.92, 0.8), 4.5),
			("Fill", (math.radians(60), 0, math.radians(-40)), (0.8, 0.88, 1.0), 0.8)):
		ld = bpy.data.lights.new(name, "SUN")
		ld.color, ld.energy, ld.angle = col, power, math.radians(2)
		ob = bpy.data.objects.new(name, ld)
		ob.rotation_euler = rot
		sc.collection.objects.link(ob)
	wd = bpy.data.worlds.new("W")
	wd.use_nodes = True
	bg = wd.node_tree.nodes.get("Background")
	bg.inputs["Color"].default_value = (0.55, 0.62, 0.72, 1.0)
	bg.inputs["Strength"].default_value = 0.9
	sc.world = wd
	for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
		try:
			sc.render.engine = eng
			break
		except TypeError:
			continue
	try:
		sc.eevee.taa_render_samples = 16
	except AttributeError:
		pass
	sc.view_settings.view_transform = "Standard"


def render_day(objs, path, view=None):
	sc = bpy.context.scene
	bpy.context.view_layer.update()
	lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
	for ob in objs:
		for v in ob.data.vertices:
			w = ob.matrix_world @ v.co
			lo = Vector(map(min, lo, w))
			hi = Vector(map(max, hi, w))
	ctr, size = (lo + hi) / 2, (hi - lo)
	if "Ground" in bpy.data.objects:  # (each picture its own ground: a piece's objects are cleared between pieces)
		bpy.data.objects.remove(bpy.data.objects["Ground"], do_unlink=True)
	d = Vector(view or (0.55, 1.25, 0.6)).normalized()
	for ob in [o for o in bpy.data.objects if o.type in ("CAMERA", "LIGHT")]:
		bpy.data.objects.remove(ob, do_unlink=True)
	cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
	sc.collection.objects.link(cam)
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = size.length * 0.95 + 0.2
	cam.location = ctr + d * 60
	cam.data.clip_end = 500
	cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
	sc.camera = cam
	daylight(sc)
	sc.render.resolution_x = sc.render.resolution_y = 800
	sc.render.filepath = path
	bpy.ops.render.render(write_still=True)


G.render = render_day


class T(dict):
	# the piece's meshes, one a colour
	def __missing__(s, k):
		s[k] = M()
		return s[k]


def put(m, tmp, fn):
	i = len(m.v)
	m.v.extend(fn(p) for p in tmp.v)
	m.f.extend(tuple(i + k for k in f) for f in tmp.f)


# ---------------------------------------------------------------- shapes (metres)
def bx(m, x0, x1, y0, y1, z0, z1, ch=0.015):
	if ch <= 0.006:  # (small boards: a plain box, the gaps between them draw the joints)
		G.box(m, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0))
		return
	G.cbox(m, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), ch)


def post(m, x, y, z0, z1, w=0.12, ch=0.02):
	bx(m, x - w / 2, x + w / 2, y - w / 2, y + w / 2, z0, z1, ch)


def bar(m, a, b, w, t):
	G.bar(m, a, b, w, t)


def cyl(m, x, y, z0, z1, r, n=8):
	G.lat(m, [(r, z0), (r, z1)], n, x, y, cap_bottom=True, cap_top=True)


def ell(m, c, rx, ry, rz, n=8, rings=5):
	tmp = M()
	G.ball(tmp, (0, 0, 0), 1.0, n, rings)
	put(m, tmp, lambda p: (c[0] + p[0] * rx, c[1] + p[1] * ry, c[2] + p[2] * rz))


def wheel(t, rim, spoke, c, r, w=0.07, n=8):
	# a cart wheel, its axle along x: a rim, a hub and n spokes (joints as geometry)
	a, b = M(), M()
	G.lathe(a, [(r - 0.06, -w / 2), (r, -w / 2), (r, w / 2), (r - 0.06, w / 2)], 16, loop=True)
	G.lathe(b, [(0.05, -w), (0.08, -w * 0.4), (0.08, w * 0.4), (0.05, w)], 8, cap_bottom=True, cap_top=True)
	for k in range(n):
		q = TAU * k / n
		G.bar(b, (0.06 * math.cos(q), 0.06 * math.sin(q), 0), ((r - 0.04) * math.cos(q), (r - 0.04) * math.sin(q), 0), 0.04, 0.035)
	f = lambda p: (c[0] + p[2], c[1] + p[0], c[2] + p[1])
	put(t[rim], a, f)
	put(t[spoke], b, f)


def slope_strips(t, cols, x0, x1, yb, zb, yf, zf, n, th=0.05):
	# a canvas sloped from the back (yb, zb) to the front (yf, zf), n stripes across x in turn of `cols`
	w = (x1 - x0) / n
	for k in range(n):
		xc = x0 + (k + 0.5) * w
		bar(t[cols[k % len(cols)]], (xc, yb, zb), (xc, yf, zf), w + 0.002, th)


def scallops(t, cols, x0, x1, y, zt, n, depth=0.16, th=0.04):
	# the valance: a row of n scalloped tabs hanging from zt along x at y, in turn of `cols`
	w = (x1 - x0) / n
	for k in range(n):
		xa = x0 + k * w
		cx = xa + w / 2
		rz = min(w / 2 * 0.9, depth * 0.6)
		zv = zt - depth + rz
		pts = [(xa, zt)] + [(cx + w / 2 * math.cos(a), zv + rz * math.sin(a)) for a in
			[PI + PI * j / 6 for j in range(7)]] + [(xa + w, zt)]
		G.prism(t[cols[k % len(cols)]], pts, y - th / 2, y + th / 2)


def side_scallops(t, cols, x, y0, y1, zt0, zt1, n, depth=0.16, th=0.04):
	# the valance along a side (y0..y1 at x), its top sloping from zt0 to zt1
	tmp = T()
	scallops(tmp, cols, y0, y1, 0, 0, n, depth, th)
	for c, m in tmp.items():
		put(t[c], m, lambda p: (x + p[1], p[0], p[2] + zt0 + (zt1 - zt0) * (p[0] - y0) / (y1 - y0)))


def planks_x(m, x0, x1, y0, y1, z0, z1, n, gap=0.012):
	# a board of n planks side by side across x
	w = (x1 - x0) / n
	for k in range(n):
		bx(m, x0 + k * w + gap / 2, x0 + (k + 1) * w - gap / 2, y0, y1, z0, z1, 0.005)


def planks_z(m, x0, x1, y0, y1, z0, z1, n, gap=0.012):
	# a wall of n boards one above the other
	h = (z1 - z0) / n
	for k in range(n):
		bx(m, x0, x1, y0, y1, z0 + k * h + gap / 2, z0 + (k + 1) * h - gap / 2, 0.005)


def vault(m, x0, x1, cy, cz, r, a0, a1, n, kz, th):
	# a curved slab along x: the arc round (cy, cz) in the y-z plane from angle a0 to a1, `th` thick
	secs = []
	for k in range(n + 1):
		a = a0 + (a1 - a0) * k / n
		c, s = math.cos(a), math.sin(a) * kz
		ri, ro = r - th / 2, r + th / 2
		secs.append([(x0, cy + ri * c, cz + ri * s), (x1, cy + ri * c, cz + ri * s), (x1, cy + ro * c, cz + ro * s),
			(x0, cy + ro * c, cz + ro * s)])
	G.sweep(m, secs)


def arc_pts(cy, cz, r, a0, a1, n, kz):
	return [(cy + r * math.cos(a0 + (a1 - a0) * k / n), cz + kz * r * math.sin(a0 + (a1 - a0) * k / n)) for k in range(n + 1)]


def canopy(t, cols, cx, cy, R, z_apex, z_rim, panels=8, tabs=True):
	# a round parasol canopy of `panels` panels (colours in turn), each a thin curved shell, a scalloped tab under its rim
	th = 0.035
	for k in range(panels):
		m = t[cols[k % len(cols)]]
		a0, a1 = TAU * k / panels, TAU * (k + 1) / panels
		rows = [(0.04, z_apex), (R * 0.55, z_rim + (z_apex - z_rim) * 0.62), (R, z_rim)]
		top, bot = [], []
		for rr, zz in rows:
			for a in (a0, (a0 + a1) / 2, a1):
				top.append((cx + rr * math.cos(a), cy + rr * math.sin(a), zz))
				bot.append((cx + rr * math.cos(a), cy + rr * math.sin(a), zz - th))
		i = m.add(top + bot)
		g = lambda r_, j: r_ * 3 + j
		for r_ in range(2):
			for j in range(2):
				q = (g(r_, j), g(r_, j + 1), g(r_ + 1, j + 1), g(r_ + 1, j))
				m.f.append(tuple(i + v for v in q))
				m.f.append(tuple(i + 9 + v for v in reversed(q)))
		ring = [g(0, 0), g(0, 1), g(0, 2), g(1, 2), g(2, 2), g(2, 1), g(2, 0), g(1, 0)]
		for p, q in zip(ring, ring[1:] + ring[:1]):
			m.f.append((i + p, i + q, i + 9 + q, i + 9 + p))
		if tabs:
			am = (a0 + a1) / 2
			w = 2 * R * math.sin(PI / panels)
			tmp = T()
			scallops(tmp, ["x"], -w / 2, w / 2, 0, 0, 1, 0.12, 0.025)
			rr = R * math.cos(PI / panels)
			ca, sa = math.cos(am), math.sin(am)
			put(m, tmp["x"], lambda p: (cx + rr * ca - p[0] * sa + p[1] * ca, cy + rr * sa + p[0] * ca + p[1] * sa, z_rim + 0.01 + p[2]))


# ---------------------------------------------------------------- goods (real small shapes)
def apple(t, c, r=0.045, col="Apple", stem=True):
	ell(t[col], c, r, r, r * 0.9, 5, 3)
	if stem:
		bar(t["TimberDark"], (c[0], c[1], c[2] + r * 0.8), (c[0], c[1], c[2] + r * 1.25), 0.012, 0.012)


def carrot(t, base, length=0.2, r=0.028, lean=(0, 0), up=True):
	# a carrot, its point down when `up` (standing in a crate) or lying, with three green tops
	x, y, z = base
	dx, dy = lean
	if up:
		tmp = M()
		G.lathe(tmp, [(0.0, 0.0), (r * 0.6, length * 0.4), (r, length * 0.9), (r * 0.7, length)], 5, cap_top=True)
		put(t["Carrot"], tmp, lambda p: (x + p[0] + dx * p[2], y + p[1] + dy * p[2], z + p[2]))
		tx, ty, tz = x + dx * length, y + dy * length, z + length
		for k in range(3):
			a = TAU * k / 3 + 0.4
			bar(t["Leaf"], (tx, ty, tz - 0.01), (tx + 0.04 * math.cos(a), ty + 0.04 * math.sin(a), tz + 0.11), 0.02, 0.008)
	else:
		tmp = M()
		G.lathe(tmp, [(0.0, 0.0), (r * 0.6, length * 0.4), (r, length * 0.9), (r * 0.7, length)], 5, cap_top=True)
		ca, sa = math.cos(dx), math.sin(dx)
		put(t["Carrot"], tmp, lambda p: (x + p[2] * ca - p[0] * sa, y + p[2] * sa + p[0] * ca, z + p[1]))
		tx, ty = x + length * ca, y + length * sa
		for k in (-1, 1):
			bar(t["Leaf"], (tx, ty, z), (tx + 0.1 * ca - 0.03 * k * sa, ty + 0.1 * sa + 0.03 * k * ca, z + 0.03), 0.02, 0.008)


def cabbage(t, c, r=0.1):
	ell(t["Cabbage"], c, r, r, r * 0.85, 6, 4)
	for k in range(3):
		a = TAU * k / 3 + 0.3
		ell(t["Leaf"], (c[0] + r * 0.75 * math.cos(a), c[1] + r * 0.75 * math.sin(a), c[2] - r * 0.1), r * 0.55, r * 0.55, r * 0.5, 5, 2)


def pumpkin(t, c, r=0.13):
	for k in range(3):
		a = TAU * k / 3
		ell(t["Pumpkin"], (c[0] + r * 0.3 * math.cos(a), c[1] + r * 0.3 * math.sin(a), c[2]), r * 0.75, r * 0.75, r * 0.75, 6, 3)
	cyl(t["Leaf"], c[0], c[1], c[2] + r * 0.6, c[2] + r * 0.95, 0.018, 5)


def loaf(t, c, length=0.26, r=0.07, ang=0.0):
	ell(t["Bread"], c, length / 2, r, r * 0.75, 8, 4)
	if ang:
		m = t["Bread"]
		n = 8 * 3 + 2
		ca, sa = math.cos(ang), math.sin(ang)
		for i in range(len(m.v) - n, len(m.v)):
			p = m.v[i]
			dx, dy = p[0] - c[0], p[1] - c[1]
			m.v[i] = (c[0] + dx * ca - dy * sa, c[1] + dx * sa + dy * ca, p[2])
	for k in (-1, 0, 1):  # the slashes on its crust
		bar(t["Canvas"], (c[0] + k * length * 0.25 * math.cos(ang) - 0.04 * math.sin(ang), c[1] + k * length * 0.25 * math.sin(ang) + 0.04 * math.cos(ang), c[2] + r * 0.7),
			(c[0] + k * length * 0.25 * math.cos(ang) + 0.04 * math.sin(ang), c[1] + k * length * 0.25 * math.sin(ang) - 0.04 * math.cos(ang), c[2] + r * 0.7), 0.015, 0.01)


def jar(t, c, h, r, col, lid):
	G.lat(t[col], [(r * 0.85, c[2]), (r, c[2] + h * 0.15), (r, c[2] + h * 0.8), (r * 0.75, c[2] + h * 0.9)], 8, c[0], c[1], cap_bottom=True, cap_top=True)
	cyl(t[lid], c[0], c[1], c[2] + h * 0.88, c[2] + h, r * 0.82, 8)


def heap(t, kind, x0, x1, y0, y1, z, n_x, n_y, layers=2, r=0.045):
	# a heaped load of round goods: rows, each layer smaller and lifted into the gaps of the one below
	for l in range(layers):
		nx, ny = n_x - l, n_y - l
		if nx < 1 or ny < 1:
			break
		for i in range(nx):
			for j in range(ny):
				x = x0 + (x1 - x0) * (i + 0.5 + l * 0.5) / n_x
				y = y0 + (y1 - y0) * (j + 0.5 + l * 0.5) / n_y
				c = (x, y, z + r + l * r * 1.5)
				if kind == "Apple":
					apple(t, c, r, stem=(l == layers - 1))
				elif kind == "Tomato":
					ell(t["Tomato"], c, r, r, r * 0.85, 5, 3)
				elif kind == "Plum":
					ell(t["Plum"], c, r * 0.8, r * 0.8, r * 1.3, 5, 3)
				elif kind == "Cabbage":
					cabbage(t, c, r)


def crate(t, x0, x1, y0, y1, z0, h, col="Plank", rails=2):
	# a slatted crate: a plank floor, `rails` boards a side with gaps, corner posts
	planks_x(t[col], x0, x1, y0, y1, z0, z0 + 0.025, max(2, int((x1 - x0) / 0.1)))
	hb = h / rails
	for k in range(rails):
		za, zb = z0 + k * hb + 0.01, z0 + (k + 1) * hb - 0.01
		bx(t[col], x0, x1, y1 - 0.02, y1, za, zb, 0.006)
		bx(t[col], x0, x1, y0, y0 + 0.02, za, zb, 0.006)
		bx(t[col], x0, x0 + 0.02, y0, y1, za, zb, 0.006)
		bx(t[col], x1 - 0.02, x1, y0, y1, za, zb, 0.006)
	for x in (x0 + 0.02, x1 - 0.02):
		for y in (y0 + 0.02, y1 - 0.02):
			post(t["TimberDark"], x, y, z0, z0 + h, 0.035, 0.008)


def barrel(t, c, h, r, open_top=False, staves="Plank", hoop="Iron"):
	x, y, z = c
	bulge = lambda zz: r * (0.86 + 0.14 * math.sin(PI * zz / h))
	prof = [(r * 0.86, z)] + [(bulge(h * k / 6), z + h * k / 6) for k in range(1, 6)] + [(r * 0.86, z + h)]
	if open_top:
		prof += [(r * 0.78, z + h), (r * 0.78, z + h - 0.08), (0.0, z + h - 0.08)]
	else:
		prof += [(r * 0.8, z + h), (r * 0.8, z + h - 0.02), (0.0, z + h - 0.02)]
	G.lat(t[staves], prof, 14, x, y, cap_bottom=True)
	for k in range(14):  # the staves' joints, a shallow groove each
		a = TAU * (k + 0.5) / 14
		bar(t["TimberDark"], (x + bulge(h * 0.5) * 1.0 * math.cos(a), y + bulge(h * 0.5) * math.sin(a), z + h * 0.42),
			(x + bulge(h * 0.5) * math.cos(a), y + bulge(h * 0.5) * math.sin(a), z + h * 0.58), 0.008, 0.006)
	for f in (0.1, 0.32, 0.68, 0.9):
		zz = h * f
		rr = bulge(zz) + 0.008
		G.lat(t[hoop], [(rr, z + zz - 0.022), (rr + 0.006, z + zz - 0.01), (rr + 0.006, z + zz + 0.01), (rr, z + zz + 0.022)], 14, x, y)


def lantern(t, c, s=1.0, frame="Iron"):
	x, y, z = c
	cyl(t[frame], x, y, z, z + 0.03 * s, 0.09 * s, 8)
	bx(t["Glow"], x - 0.065 * s, x + 0.065 * s, y - 0.065 * s, y + 0.065 * s, z + 0.03 * s, z + 0.2 * s, 0.01)
	for sx in (-1, 1):
		for sy in (-1, 1):
			post(t[frame], x + sx * 0.07 * s, y + sy * 0.07 * s, z + 0.03 * s, z + 0.2 * s, 0.02 * s, 0.004)
	G.lat(t[frame], [(0.15 * s, z + 0.2 * s), (0.15 * s, z + 0.22 * s), (0.0, z + 0.32 * s)], 4, x, y, cap_bottom=True, phase=PI / 4)
	ell(t["Copper"], (x, y, z + 0.34 * s), 0.03 * s, 0.03 * s, 0.03 * s, 6, 3)


def flowers(t, x0, x1, y0, y1, z, cols, n):
	# a box of flowers: a green mound and n five-petal blooms over it
	ell(t["Leaf"], ((x0 + x1) / 2, (y0 + y1) / 2, z), (x1 - x0) / 2, (y1 - y0) / 2, 0.07, 8, 3)
	for k in range(n):
		u = (k + 0.5) / n
		x = x0 + (x1 - x0) * u
		y = (y0 + y1) / 2 + (0.06 if k % 2 else -0.06) * (y1 - y0) / 0.3
		col = cols[k % len(cols)]
		for p in range(5):
			a = TAU * p / 5
			ell(t[col], (x + 0.035 * math.cos(a), y + 0.035 * math.sin(a), z + 0.07), 0.03, 0.03, 0.015, 5, 2)
		ell(t["Honey"], (x, y, z + 0.08), 0.018, 0.018, 0.015, 5, 2)


# ---------------------------------------------------------------- the pieces
def stall_frame(t, w, d, zf, zb, wood="Timber", feet=None):
	# four posts (the back ones taller under a sloped roof), a top rail round them, knee braces in the front corners
	for sx in (-1, 1):
		post(t[wood], sx * w / 2, 0, 0, zf, 0.13)
		post(t[wood], sx * w / 2, -d, 0, zb, 0.13)
		bar(t[wood], (sx * w / 2, 0.0, zf - 0.08), (sx * w / 2, -d, zb - 0.08), 0.1, 0.12)
		bar(t["TimberDark"], (sx * w / 2 - sx * 0.05, 0.0, zf - 0.55), (sx * (w / 2 - 0.42), 0.0, zf - 0.12), 0.08, 0.07)
		if feet:
			for y in (0, -d):
				bx(t[feet], sx * w / 2 - 0.11, sx * w / 2 + 0.11, y - 0.11, y + 0.11, 0, 0.18, 0.03)
	bx(t[wood], -w / 2 - 0.08, w / 2 + 0.08, -0.06, 0.06, zf - 0.16, zf, 0.02)
	bx(t[wood], -w / 2 - 0.08, w / 2 + 0.08, -d - 0.06, -d + 0.06, zb - 0.16, zb, 0.02)


def fair_stall_thatch():
	# Stall_Thatch: a thatch roof on four timber posts on stone feet, rails and knee braces, a plank counter in front. 2.9 m
	t = T()
	w, d, zt = 2.4, 1.6, 2.1
	for sx in (-1, 1):
		for y in (0, -d):
			post(t["Timber"], sx * w / 2, y, 0.18, zt, 0.15)
			bx(t["FootStone"], sx * w / 2 - 0.13, sx * w / 2 + 0.13, y - 0.13, y + 0.13, 0, 0.22, 0.04)
		bx(t["Timber"], sx * w / 2 - 0.08, sx * w / 2 + 0.08, -d - 0.25, 0.25, zt - 0.18, zt, 0.02)  # (the tie beams across)
		for y, sy in ((0, -1), (-d, 1)):
			bar(t["TimberDark"], (sx * w / 2, y + sy * 0.05, zt - 0.6), (sx * w / 2, y + sy * 0.45, zt - 0.17), 0.09, 0.08)
	for y in (0, -d):
		bx(t["Timber"], -w / 2 - 0.25, w / 2 + 0.25, y - 0.08, y + 0.08, zt - 0.32, zt - 0.14, 0.02)
		for sx in (-1, 1):
			bar(t["TimberDark"], (sx * w / 2 - sx * 0.06, y, zt - 0.75), (sx * (w / 2 - 0.5), y, zt - 0.32), 0.09, 0.08)
	# the counter between the front posts
	planks_x(t["Plank"], -w / 2 + 0.08, w / 2 - 0.08, -0.5, 0.05, 0.92, 0.98, 5)
	planks_x(t["Plank"], -w / 2 + 0.08, w / 2 - 0.08, -0.05, 0.0, 0.3, 0.92, 7)
	for sx in (-1, 1):
		bx(t["Timber"], sx * (w / 2 - 0.2) - 0.05, sx * (w / 2 - 0.2) + 0.05, -0.5, -0.05, 0.22, 0.92)
	# the thatch: a slab each slope, a ragged hanging foot of straw bundles, a second course line, a straw roll on the ridge
	ry, rz, over = -d / 2, 2.72, 0.42
	ez = zt - 0.02
	for s in (1, -1):
		ey = ry + s * (d / 2 + over)
		bar(t["Straw"], (0, ry, rz), (0, ey, ez), w + 0.85, 0.2)
		my = (ry + ey) / 2
		# (the dripping edge: many slim bundles, every other one hanging lower, as the old stall's straw)
		for row, (yy, zz, rad) in enumerate(((ey, ez - 0.07, 0.11), (my + s * 0.08, (rz + ez) / 2 + 0.06, 0.08))):
			n = 22 if row == 0 else 16
			for k in range(n):
				x = -(w + 0.85) / 2 + (w + 0.85) * (k + 0.5) / n
				ell(t["Straw"], (x, yy, zz - (0.05 if k % 2 else 0)), (w + 0.85) / n * 0.6, rad * 0.8, rad * (1.25 if k % 2 else 1.0), 5, 3)
	G.lat(t["Straw"], [(0.0, -w / 2 - 0.5), (0.16, -w / 2 - 0.45), (0.16, w / 2 + 0.45), (0.0, w / 2 + 0.5)], 8, 0, 0)
	m = t["Straw"]
	n = 8 * 2 + 2
	for i in range(len(m.v) - n, len(m.v)):
		p = m.v[i]
		m.v[i] = (p[2], ry + p[1], rz + 0.02 + p[0])
	return t


def fair_stall_stripe(cols):
	# Stall_RedStripe / Stall_BlueStripe: four timber posts, a striped canvas sloping to the front, a scalloped valance on
	# the front and the sides, a canvas roll at the back. 2.8 m
	t = T()
	w, d, zf, zb = 2.3, 1.4, 2.25, 2.62
	stall_frame(t, w, d, zf, zb)
	x0, x1 = -w / 2 - 0.12, w / 2 + 0.12
	slope_strips(t, cols, x0, x1, -d - 0.12, zb + 0.08, 0.25, zf + 0.0, 8)
	scallops(t, cols, x0, x1, 0.27, zf + 0.02, 8, 0.24)
	for sx in (-1, 1):
		side_scallops(t, cols, sx * (w / 2 + 0.13), -d - 0.1, 0.25, zb + 0.06, zf + 0.02, 5, 0.2)
	bar(t[cols[1]], (x0 - 0.03, -d - 0.16, zb + 0.12), (x1 + 0.03, -d - 0.16, zb + 0.12), 0.16, 0.16)
	return t


def fair_stall_glass():
	# Canopy_Glass: iron posts on copper feet, a curved roof of goo glass on three iron arches, iron brackets, copper knobs
	t = T()
	w, d, zt = 2.4, 1.5, 2.15
	cy, cz, r, kz = -d / 2, 2.1, 1.0, 0.75
	a0, a1 = math.asin(0.0), PI
	for sx in (-1, 1):
		for y in (0, -d):
			post(t["Iron"], sx * w / 2, y, 0.12, zt, 0.13)
			bx(t["Copper"], sx * w / 2 - 0.12, sx * w / 2 + 0.12, y - 0.12, y + 0.12, 0, 0.16, 0.03)
			sy = -1 if y == 0 else 1
			bar(t["Iron"], (sx * w / 2, y + sy * 0.05, zt - 0.6), (sx * w / 2, y + sy * 0.4, zt - 0.05), 0.07, 0.08)
		bx(t["Iron"], sx * w / 2 - 0.07, sx * w / 2 + 0.07, -d - 0.05, 0.05, zt - 0.14, zt, 0.02)
	for y in (0, -d):
		bx(t["Iron"], -w / 2 - 0.1, w / 2 + 0.1, y - 0.06, y + 0.06, zt - 0.14, zt, 0.02)
	xs = (-w / 2 - 0.15, -w / 6, w / 6, w / 2 + 0.15)
	for x in (-w / 2, 0, w / 2):  # the arches, their ends curled out past the posts
		pts = arc_pts(cy, cz, r, -0.12, PI + 0.12, 12, kz)
		for (ya, za), (yb, zb) in zip(pts, pts[1:]):
			bar(t["Iron"], (x, ya, za), (x, yb, zb), 0.09, 0.09)
		top = (x, cy, cz + r * kz + 0.06)
		ell(t["Copper"], top, 0.06, 0.06, 0.06, 6, 3)
		for e in (pts[0], pts[-1]):
			ell(t["Copper"], (x, e[0], e[1] - 0.04), 0.06, 0.06, 0.06, 6, 3)
	for xa, xb in zip(xs, xs[1:]):
		vault(t["GooGlass"], xa + 0.05, xb - 0.05, cy, cz, r - 0.02, 0.0, PI, 10, kz, 0.03)
	vault(t["Iron"], -w / 2 - 0.15, w / 2 + 0.15, cy, cz, r, PI / 2 - 0.05, PI / 2 + 0.05, 1, kz, 0.06)  # (the ridge bar)
	return t


def cart_base(t, w, d, z0, z1, body, trim, rim, spoke, wr, wheels_x=None, shafts=True, wy=None):
	# a cart's bed (a plank floor, plank sides, a rim of trim), two big wheels on its sides, the shafts out in front
	planks_z(t[body], -w / 2, w / 2, -0.04, 0.0, z0, z1, 3)
	planks_z(t[body], -w / 2, w / 2, -d, -d + 0.04, z0, z1, 2)
	for sx in (-1, 1):
		planks_z(t[body], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -d, 0.0, z0, z1, 2)
	bx(t[body], -w / 2, w / 2, -d, 0, z0, z0 + 0.04, 0.01)
	bx(t[trim], -w / 2 - 0.03, w / 2 + 0.03, -0.05, 0.02, z1 - 0.03, z1 + 0.02, 0.01)
	bx(t[trim], -w / 2 - 0.03, w / 2 + 0.03, -d - 0.02, -d + 0.05, z1 - 0.03, z1 + 0.02, 0.01)
	for sx in (-1, 1):
		bx(t[trim], sx * w / 2 - 0.04, sx * w / 2 + 0.03, -d, 0, z1 - 0.03, z1 + 0.02, 0.01)
		bx(t[trim], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -d - 0.02, -d + 0.04, z0 - 0.02, z1 + 0.02, 0.01)
		bx(t[trim], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -0.04, 0.02, z0 - 0.02, z1 + 0.02, 0.01)
	bx(t[trim], -w / 2, w / 2, -d / 2 - 0.05, -d / 2 + 0.05, z0 - 0.08, z0, 0.01)  # (the axle beam)
	wx = wheels_x or (w / 2 + 0.07)
	yy = -d / 2 if wy is None else wy
	for sx in (-1, 1):
		wheel(t, rim, spoke, (sx * wx, yy, wr), wr)
	if shafts:
		for sx in (-1, 1):
			bar(t[trim], (sx * (w / 2 - 0.12), -0.1, z0 + 0.02), (sx * (w / 2 - 0.2), 0.75, z0 - 0.1), 0.06, 0.06)
		bx(t[trim], -w / 2 + 0.15, w / 2 - 0.15, 0.68, 0.74, z0 - 0.13, z0 - 0.07, 0.01)
		post(t[trim], 0.0, -d + 0.1, 0.0, z0, 0.06)  # (the prop at the back)


def corner_posts(t, w, d, z0, z1, col, wd=0.07):
	for sx in (-1, 1):
		for y in (-0.03, -d + 0.03):
			post(t[col], sx * (w / 2 - 0.03), y, z0, z1, wd)


def veg_load(t, w, d, z, rich=True):
	# the market load as the old carts carry it: a green mound heaped over the rim, pumpkins, cabbages, apples and tomatoes
	# all over it, carrots spilling over the front
	ax, ay, hz = w * 0.5, d * 0.52, 0.2
	ell(t["Leaf"], (0, -d / 2, z), ax, ay, hz, 8, 3)

	def on(u, v, r):  # a good of radius r sitting on the mound at (u, v) (fractions of its half width / depth)
		s = max(0.0, 1 - u * u - v * v)
		return (u * ax, -d / 2 + v * ay, z + hz * math.sqrt(s) + r * 0.55)

	for u, v in ((-0.5, 0.1), (0.45, -0.3)):
		pumpkin(t, on(u, v, 0.13), 0.13)
	for u, v in ((0.0, 0.0), (0.2, 0.5), (-0.3, -0.45), (0.65, 0.35)):
		cabbage(t, on(u, v, 0.1), 0.1)
	for k in range(9):
		a = TAU * k / 9
		apple(t, on(0.7 * math.cos(a), 0.6 * math.sin(a), 0.05), 0.05, stem=False)
	for k in range(6):
		a = TAU * k / 6 + 0.3
		ell(t["Tomato"], on(0.35 * math.cos(a), 0.3 * math.sin(a), 0.045), 0.045, 0.045, 0.04, 5, 3)
	for k in range(4 if rich else 2):
		carrot(t, (-w * 0.35 + k * w * 0.2, -0.2, z + 0.16), 0.22, 0.03, (1.3 + 0.2 * k, 0), up=False)


def fair_cart(era):
	# PropCartBarrow (1), PropCartAwning (2), PropCartRoofed (3), PropCartGlass (4), PropCartRoyal (5): the era market carts,
	# loaded with vegetables
	t = T()
	if era == 1:
		# the barrow: a plank tray on a pair of wheels, two long handles back to the front's... (old: shafts forward), legs
		w, d, z0, z1 = 0.72, 0.78, 0.42, 0.75
		cart_base(t, w, d, z0, z1, "Plank", "Timber", "Timber", "TimberDark", 0.38, shafts=False)
		for sx in (-1, 1):
			bar(t["Timber"], (sx * 0.26, -d - 0.04, z0 + 0.03), (sx * 0.28, 0.44, z0 + 0.05), 0.06, 0.06)
		bx(t["Timber"], -0.31, 0.31, 0.36, 0.42, z0 + 0.02, z0 + 0.08, 0.01)
		post(t["Timber"], 0, -d + 0.1, 0.0, z0, 0.06)
		bx(t["Plank"], -w / 2 + 0.03, w / 2 - 0.03, -d + 0.03, -0.03, z1 - 0.14, z1 - 0.12, 0.005)  # (the load lies heaped to the rim)
		veg_load(t, w, d, z1 - 0.12)
		for k in range(4):
			carrot(t, (-0.1 + k * 0.07, -0.4 + (k % 2) * 0.06, z1 + 0.04), 0.2, 0.03, (0.4, -0.2), up=True)
		return t
	w, d, z0, z1, wr = 1.4, 0.8, 0.5, 0.85, 0.42
	if era == 2:
		cart_base(t, w, d, z0, z1, "WhitePaint", "BluePaint", "Timber", "Plank", wr)
		bx(t["BluePaint"], -w / 2 + 0.15, w / 2 - 0.15, 0.0, 0.02, z0 + 0.08, z1 - 0.08, 0.01)  # (the sign panel)
		bx(t["Canvas"], -w / 4, w / 4, 0.015, 0.03, z0 + 0.14, z1 - 0.14, 0.01)
		corner_posts(t, w, d, z1, 2.0, "Timber")
		slope_strips(t, ["CanvasBlue", "Canvas"], -w / 2 - 0.1, w / 2 + 0.1, -d - 0.05, 2.18, 0.2, 1.95, 6)
		scallops(t, ["CanvasBlue", "Canvas"], -w / 2 - 0.1, w / 2 + 0.1, 0.22, 1.96, 6, 0.18)
		bar(t["Canvas"], (-w / 2 - 0.12, -d - 0.08, 2.22), (w / 2 + 0.12, -d - 0.08, 2.22), 0.12, 0.12)
	elif era == 3:
		cart_base(t, w, d, z0, z1, "Plank", "Timber", "Timber", "Plank", wr)
		bx(t["Stone"], -w / 2 + 0.12, w / 2 - 0.12, 0.0, 0.025, z0 + 0.08, z1 - 0.08, 0.01)
		corner_posts(t, w, d, z1, 1.95, "Timber", 0.08)
		bx(t["Timber"], -w / 2 - 0.05, w / 2 + 0.05, -d - 0.04, 0.04, 1.92, 1.98, 0.01)
		# the tiled roof: a gable along x, four rows of tiles a slope, a ridge roll
		ry, rz, ez, over = -d / 2, 2.18, 1.95, 0.15
		for s in (1, -1):
			ey = ry + s * (d / 2 + over)
			for row in range(4):
				f0, f1 = row / 4, (row + 1.25) / 4
				p0 = (ry + (ey - ry) * f0, rz + (ez - rz) * f0)
				p1 = (ry + (ey - ry) * min(f1, 1.05), rz + (ez - rz) * min(f1, 1.05))
				n = 6
				for k in range(n):
					x = -w / 2 - 0.1 + (w + 0.2) * (k + 0.5 + (0.5 if row % 2 else 0)) / n
					if x > w / 2 + 0.1:
						continue
					bar(t["TileRed"], (x, p0[0], p0[1] + 0.02 * row), (x, p1[0], p1[1] + 0.02 * row), (w + 0.2) / n - 0.02, 0.05)
		G.lat(t["TileRed"], [(0.0, -w / 2 - 0.14), (0.06, -w / 2 - 0.12), (0.06, w / 2 + 0.12), (0.0, w / 2 + 0.14)], 6, 0, 0)
		m = t["TileRed"]
		for i in range(len(m.v) - 14, len(m.v)):
			p = m.v[i]
			m.v[i] = (p[2], ry + p[1], rz + 0.06 + p[0])
		bar(t["Iron"], (-w / 2 + 0.03, 0.0, 1.6), (-w / 2 - 0.18, 0.0, 1.6), 0.03, 0.03)
		lantern(t, (-w / 2 - 0.18, 0.0, 1.32), 0.9)
	elif era == 4:
		cart_base(t, w, d, z0, z1, "Brick", "Iron", "Iron", "Copper", wr)
		for sx in (-1, 1):
			for k in range(3):
				G.stud(t["Copper"], (sx * w / 4 + (k - 1) * 0.12, 0.02, z1 - 0.06), (0, 1, 0), 0.02)
		corner_posts(t, w, d, z1, 1.75, "Iron", 0.08)
		for x in (-w / 2 + 0.03, 0.0, w / 2 - 0.03):
			pts = arc_pts(-d / 2, 1.72, d / 2 + 0.03, 0.0, PI, 10, 1.0)
			for (ya, za), (yb, zb) in zip(pts, pts[1:]):
				bar(t["Iron"], (x, ya, za), (x, yb, zb), 0.07, 0.07)
		for xa, xb in ((-w / 2 + 0.06, -0.03), (0.03, w / 2 - 0.06)):
			vault(t["GooGlass"], xa, xb, -d / 2, 1.72, d / 2 + 0.01, 0.0, PI, 8, 1.0, 0.025)
		for x in (-w / 2 + 0.03, w / 2 - 0.03):  # (the glass sides: panes between the posts, an iron mullion)
			bx(t["GooGlass"], x - 0.012, x + 0.012, -d + 0.06, -0.06, z1 + 0.35, 1.7, 0.004)
			post(t["Iron"], x, -d / 2, z1 + 0.3, 1.72, 0.05)
			bx(t["Iron"], x - 0.03, x + 0.03, -d, 0.0, z1 + 0.3, z1 + 0.36, 0.01)
		ell(t["Copper"], (0, -d / 2, 1.72 + d / 2 + 0.07), 0.07, 0.07, 0.07, 6, 3)
		cyl(t["Copper"], 0, -d / 2, 2.12, 2.2, 0.03, 6)
	else:
		cart_base(t, w, d, z0, z1, "Marble", "Gold", "Royal", "Gold", wr)
		bx(t["Royal"], -w / 2 + 0.15, w / 2 - 0.15, 0.0, 0.02, z0 + 0.08, z1 - 0.08, 0.01)
		G.stud(t["Gold"], (0, 0.02, (z0 + z1) / 2), (0, 1, 0), 0.07)
		for sx in (-1, 1):
			for y in (-0.03, -d + 0.03):
				G.lat(t["Marble"], [(0.05, z1), (0.04, z1 + 0.1), (0.04, 1.55), (0.06, 1.62)], 8, sx * (w / 2 - 0.03), y, cap_bottom=True, cap_top=True)
		bx(t["Gold"], -w / 2 - 0.06, w / 2 + 0.06, -d - 0.06, 0.06, 1.6, 1.7, 0.02)
		# the royal blue dome, gold ribs, a scalloped gold-edged valance, gold finials
		tmp = M()
		G.lathe(tmp, [(1.0, 0.0)] + [(math.cos(PI / 2 * k / 5), math.sin(PI / 2 * k / 5)) for k in range(1, 5)] + [(0.0, 1.0)], 12, cap_bottom=True)
		put(t["Royal"], tmp, lambda p: (p[0] * (w / 2 + 0.06), -d / 2 + p[1] * (d / 2 + 0.06), 1.7 + p[2] * 0.42))
		for k in range(4):
			a = PI / 4 + PI / 2 * k
			pts = [((w / 2 + 0.07) * math.cos(PI / 2 * j / 5) * math.cos(a), -d / 2 + (d / 2 + 0.07) * math.cos(PI / 2 * j / 5) * math.sin(a),
				1.7 + 0.43 * math.sin(PI / 2 * j / 5)) for j in range(6)]
			for p, q in zip(pts, pts[1:]):
				bar(t["Gold"], p, q, 0.04, 0.03)
		scallops(t, ["Royal"], -w / 2 - 0.06, w / 2 + 0.06, 0.08, 1.66, 6, 0.14)
		for sx in (-1, 1):
			for y in (0.06, -d - 0.06):
				G.lat(t["Gold"], [(0.05, 1.7), (0.05, 1.76), (0.0, 1.9)], 6, sx * (w / 2 + 0.06), y, cap_bottom=True)
		G.lat(t["Gold"], [(0.06, 2.11), (0.04, 2.16), (0.0, 2.3)], 6, 0, -d / 2, cap_bottom=True)
	bx(t["Plank"], -w / 2 + 0.03, w / 2 - 0.03, -d + 0.03, -0.03, z1 - 0.14, z1 - 0.12, 0.005)
	veg_load(t, w, d, z1 - 0.12)
	return t


def fair_flower_cart():
	# FlowerCart: a cart with a flat canopy on four posts, flower boxes in its bed, two big wheels, a handle. 2.3 m
	t = T()
	w, d, z0, z1, wr = 1.5, 0.75, 0.45, 0.8, 0.4
	cart_base(t, w, d, z0, z1, "Plank", "Timber", "Timber", "TimberDark", wr, shafts=False)
	bar(t["Timber"], (-w / 2 + 0.1, -d, z1), (-w / 2 + 0.1, -d - 0.45, z1 + 0.1), 0.05, 0.05)
	bar(t["Timber"], (w / 2 - 0.1, -d, z1), (w / 2 - 0.1, -d - 0.45, z1 + 0.1), 0.05, 0.05)
	cyl_t = M()
	G.lathe(cyl_t, [(0.03, -w / 2 + 0.05), (0.03, w / 2 - 0.05)], 6, cap_bottom=True, cap_top=True)
	put(t["TimberDark"], cyl_t, lambda p: (p[2], -d - 0.45 + p[1], z1 + 0.1 + p[0]))
	for sx in (-1, 1):
		post(t["Timber"], sx * (w / 2 - 0.05), -d + 0.05, 0.6, 2.15, 0.07)
		post(t["Timber"], sx * (w / 2 - 0.05), -0.05, 0.6, 2.05, 0.07)
		bar(t["TimberDark"], (sx * (w / 2 - 0.05), -0.05, 1.75), (sx * (w / 2 - 0.05), -d + 0.05, 2.05), 0.05, 0.04)
	# the flat canopy: a plank frame and a canvas board on it, tilted to the front
	bar(t["Canvas"], (0, -d - 0.15, 2.2), (0, 0.15, 2.1), w + 0.3, 0.05)
	for y0, z in ((-d - 0.15, 2.18), (0.15, 2.08)):
		bx(t["Timber"], -w / 2 - 0.17, w / 2 + 0.17, y0 - 0.03, y0 + 0.03, z - 0.06, z + 0.06, 0.01)
	for sx in (-1, 1):
		bar(t["Timber"], (sx * (w / 2 + 0.15), -d - 0.15, 2.18), (sx * (w / 2 + 0.15), 0.15, 2.08), 0.05, 0.1)
	# three flower boxes in the bed
	for k, x in enumerate((-0.48, 0.0, 0.48)):
		bx(t["Straw"], x - 0.22, x + 0.22, -d + 0.08, -0.08, z1 - 0.05, z1 + 0.08, 0.01)
		flowers(t, x - 0.2, x + 0.2, -d + 0.1, -0.1, z1 + 0.1, [("BloomPink", "BloomViolet", "Pumpkin")[k], "BloomPink"], 4)
	return t


def fair_fruit_stall():
	# FruitStall: a plank counter with crates of fruit and veg under a striped awning. Era 2: white-painted, blue. 2.7 m
	t = T()
	w, d = 1.8, 0.8
	planks_x(t["WhitePaint"], -w / 2, w / 2, -0.04, 0.0, 0.05, 0.85, 9)
	planks_x(t["WhitePaint"], -w / 2, w / 2, -d, -d + 0.04, 0.05, 0.85, 9)
	for sx in (-1, 1):
		planks_z(t["WhitePaint"], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -d, 0, 0.05, 0.85, 4)
	bx(t["BluePaint"], -w / 2 - 0.04, w / 2 + 0.04, -d - 0.04, 0.04, 0.0, 0.07, 0.01)
	bx(t["BluePaint"], -w / 2 - 0.06, w / 2 + 0.06, -d - 0.06, 0.06, 0.85, 0.92, 0.01)
	for sx in (-1, 1):
		post(t["BluePaint"], sx * w / 2, 0.0, 0.0, 0.92, 0.07)
		post(t["Timber"], sx * (w / 2 - 0.05), -d + 0.05, 0.92, 2.5, 0.08)
		post(t["Timber"], sx * (w / 2 - 0.05), -0.05, 0.92, 2.25, 0.08)
	bx(t["Timber"], -w / 2 - 0.02, w / 2 + 0.02, -0.09, -0.01, 2.17, 2.25, 0.01)
	slope_strips(t, ["CanvasBlue", "Canvas"], -w / 2 - 0.12, w / 2 + 0.12, -d - 0.05, 2.62, 0.28, 2.25, 8)
	scallops(t, ["CanvasBlue", "Canvas"], -w / 2 - 0.12, w / 2 + 0.12, 0.3, 2.26, 8, 0.2)
	bar(t["Canvas"], (-w / 2 - 0.14, -d - 0.08, 2.66), (w / 2 + 0.14, -d - 0.08, 2.66), 0.12, 0.12)
	# three crates tipped to the front: apples, carrots, cabbages
	z = 0.92
	for k, x in enumerate((-0.58, 0.0, 0.58)):
		crate(t, x - 0.26, x + 0.26, -d + 0.1, -0.05, z, 0.14, rails=1)
		if k == 0:
			heap(t, "Apple", x - 0.22, x + 0.22, -d + 0.14, -0.1, z + 0.03, 3, 4, 2, 0.06)
		elif k == 1:
			for i in range(3):
				for j in range(2):
					carrot(t, (x - 0.18 + i * 0.12, -d + 0.2 + j * 0.15, z + 0.05), 0.22, 0.03, (0.2, 0.15), up=False)
		else:
			heap(t, "Cabbage", x - 0.22, x + 0.22, -d + 0.14, -0.1, z + 0.02, 2, 2, 1, 0.11)
	return t


def fair_ice_cream():
	# IceCreamCart: a small cart on four little wheels, a parasol over it, a cone sign on its front. Era 3. 2.3 m
	t = T()
	w, d, z0, z1 = 0.8, 0.5, 0.22, 0.82
	planks_z(t["Canvas"], -w / 2, w / 2, -0.04, 0.0, z0, z1, 4)
	planks_z(t["Canvas"], -w / 2, w / 2, -d, -d + 0.04, z0, z1, 4)
	for sx in (-1, 1):
		planks_z(t["Canvas"], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -d, 0, z0, z1, 4)
		bx(t["TileRed"], sx * w / 2 - 0.03, sx * w / 2 + 0.03, -d - 0.02, 0.02, z0, z1, 0.01)
	bx(t["Stone"], -w / 2 - 0.05, w / 2 + 0.05, -d - 0.05, 0.05, z1, z1 + 0.06, 0.015)
	bx(t["TileRed"], -w / 2 - 0.02, w / 2 + 0.02, -d - 0.02, 0.02, z0 - 0.04, z0 + 0.02, 0.01)
	for sx in (-1, 1):
		for y in (-0.06, -d + 0.06):
			tmp = T()
			wheel(tmp, "TileRed", "Stone", (0, 0, 0), 0.12, 0.04, 6)
			for c, m in tmp.items():
				put(t[c], m, lambda p, sx=sx, y=y: (sx * (w / 2 + 0.03) + p[0], y + p[1], 0.12 + p[2]))
	# the tubs in the top, the handle at the back
	for k, x in enumerate((-0.2, 0.0, 0.2)):
		cyl(t["Stone"], x, -d / 2, z1 + 0.06, z1 + 0.1, 0.07, 8)
		ell(t[("Scoop", "Canvas", "Bread")[k]], (x, -d / 2, z1 + 0.1), 0.06, 0.06, 0.04, 6, 3)
	bar(t["Stone"], (-w / 2 + 0.05, -d, z1 - 0.05), (-w / 2 + 0.05, -d - 0.2, z1 + 0.1), 0.03, 0.03)
	bar(t["Stone"], (w / 2 - 0.05, -d, z1 - 0.05), (w / 2 - 0.05, -d - 0.2, z1 + 0.1), 0.03, 0.03)
	bx(t["Stone"], -w / 2 + 0.03, w / 2 - 0.03, -d - 0.22, -d - 0.18, z1 + 0.08, z1 + 0.12, 0.01)
	# the cone sign on the front: a waffle cone, a scoop
	G.prism(t["Bread"], [(-0.1, 0.62), (0.1, 0.62), (0.0, 0.3)], 0.0, 0.04)
	for k in range(3):
		bar(t["TimberDark"], (-0.07 + k * 0.05, 0.045, 0.6), (-0.02 + k * 0.03, 0.045, 0.4), 0.01, 0.008)
	ell(t["Scoop"], (0, 0.03, 0.66), 0.1, 0.035, 0.08, 8, 3)
	# the parasol on its pole
	cyl(t["Stone"], 0.2, -d / 2, z1 + 0.06, 2.2, 0.025, 6)
	canopy(t, ["TileRed", "Canvas"], 0.2, -d / 2, 0.75, 2.2, 1.85, 8)
	ell(t["Stone"], (0.2, -d / 2, 2.23), 0.04, 0.04, 0.05, 6, 3)
	return t


def fair_bakery():
	# BakeryKiosk: a cart-counter of bread under a striped awning, one wheel, legs at the other end. Era 3. 2.9 m
	t = T()
	w, d, z0, z1 = 1.8, 0.75, 0.32, 0.95
	planks_x(t["Plank"], -w / 2, w / 2, -0.04, 0.0, z0, z1, 10)
	for k in range(10):  # (the old stall's cream and wood stripes: every other board cream)
		if k % 2:
			x0 = -w / 2 + k * w / 10
			bx(t["Canvas"], x0 + 0.01, x0 + w / 10 - 0.01, -0.005, 0.005, z0 + 0.02, z1 - 0.02, 0.003)
	planks_x(t["Plank"], -w / 2, w / 2, -d, -d + 0.04, z0, z1, 10)
	for sx in (-1, 1):
		planks_z(t["Plank"], sx * w / 2 - 0.02, sx * w / 2 + 0.02, -d, 0, z0, z1, 4)
	bx(t["Stone"], -w / 2 - 0.06, w / 2 + 0.06, -d - 0.06, 0.06, z1, z1 + 0.06, 0.015)
	bx(t["Timber"], -w / 2 - 0.02, w / 2 + 0.02, -d - 0.02, 0.02, z0 - 0.06, z0, 0.01)
	wheel(t, "Timber", "Plank", (-w / 2 - 0.07, -d / 2, 0.32), 0.32)
	for y in (-0.08, -d + 0.08):
		post(t["Timber"], w / 2 - 0.1, y, 0.0, z0, 0.08)
	for sx in (-1, 1):
		post(t["Timber"], sx * (w / 2 - 0.05), -d + 0.05, z1, 2.7, 0.08)
		post(t["Timber"], sx * (w / 2 - 0.05), -0.05, z1, 2.4, 0.08)
	bx(t["Timber"], -w / 2 - 0.02, w / 2 + 0.02, -0.09, -0.01, 2.32, 2.4, 0.01)
	slope_strips(t, ["TileRed", "Canvas"], -w / 2 - 0.12, w / 2 + 0.12, -d - 0.05, 2.78, 0.28, 2.4, 8)
	scallops(t, ["TileRed", "Canvas"], -w / 2 - 0.12, w / 2 + 0.12, 0.3, 2.41, 8, 0.2)
	bar(t["Canvas"], (-w / 2 - 0.14, -d - 0.08, 2.82), (w / 2 + 0.14, -d - 0.08, 2.82), 0.12, 0.12)
	# the bread: round loaves, long loaves, buns, a stack on a board
	z = z1 + 0.06
	for x in (-0.6, -0.3):
		ell(t["Bread"], (x, -0.3, z + 0.06), 0.11, 0.11, 0.08, 8, 4)
		bar(t["Canvas"], (x - 0.06, -0.3, z + 0.135), (x + 0.06, -0.3, z + 0.135), 0.015, 0.01)
	loaf(t, (0.05, -0.25, z + 0.05), 0.32, 0.065, 0.2)
	loaf(t, (0.05, -0.5, z + 0.05), 0.32, 0.065, -0.1)
	for k in range(4):
		ell(t["Bread"], (0.45 + (k % 2) * 0.16, -0.22 - (k // 2) * 0.18, z + 0.04), 0.06, 0.06, 0.045, 6, 3)
	bx(t["Plank"], -0.78, -0.12, -0.62, -0.48, z, z + 0.02, 0.005)
	for k in range(3):
		loaf(t, (-0.45, -0.55, z + 0.06 + k * 0.08), 0.28, 0.045, 0.0)
	return t


def fair_goo_vending():
	# GooVending: a goo-drinks machine, an arched window on the goo inside, buttons, a drinks slot. Era 5 (marble, gold, royal
	# blue) with era 4's copper and goo glass. 2.3 m
	t = T()
	w, d, h = 1.1, 0.75, 2.05
	for sx in (-1, 1):
		for y in (-0.1, -d + 0.1):
			cyl(t["Gold"], sx * (w / 2 - 0.1), y, 0.0, 0.08, 0.05, 6)
	bx(t["Marble"], -w / 2, w / 2, -d, 0.0, 0.08, h, 0.1)
	bx(t["Royal"], -w / 2 - 0.02, w / 2 + 0.02, -d - 0.02, 0.02, h - 0.05, h + 0.12, 0.05)
	bx(t["Gold"], -w / 2 - 0.03, w / 2 + 0.03, -d - 0.03, 0.03, h - 0.08, h - 0.03, 0.01)
	bx(t["Gold"], -w / 2 - 0.02, w / 2 + 0.02, -d - 0.02, 0.02, 0.08, 0.13, 0.01)
	G.lat(t["Gold"], [(0.08, h + 0.12), (0.06, h + 0.16), (0.0, h + 0.25)], 6, 0, -d / 2, cap_bottom=True)
	# the arched window (gold frame, the goo glass, a green goo pool behind it)
	cz, r = 1.45, 0.34
	G.arch_band(t["Gold"], 0, cz, r, r + 0.06, 0.0, 0.05, 0.0, PI, 10)
	for sx in (-1, 1):
		bx(t["Gold"], sx * (r + 0.03) - 0.03, sx * (r + 0.03) + 0.03, 0.0, 0.05, 0.9, cz, 0.005)
	bx(t["Gold"], -r - 0.06, r + 0.06, 0.0, 0.05, 0.86, 0.92, 0.005)
	G.prism(t["GooGlass"], [(-r, 0.92), (r, 0.92)] + [(r * math.cos(a), cz + r * math.sin(a)) for a in [PI * k / 10 for k in range(11)]], -0.02, 0.02)
	G.prism(t["Goo"],[(-r + 0.02, 0.94), (r - 0.02, 0.94), (r - 0.02, 1.12), (0.15, 1.18), (0.0, 1.13), (-0.15, 1.2), (-r + 0.02, 1.13)], 0.015, 0.03)
	# the buttons on a royal blue panel, the slot below
	bx(t["Royal"], -0.36, 0.36, 0.0, 0.03, 0.62, 0.8, 0.01)
	for k in range(3):
		G.lat(t["Gold"], [(0.045, 0.03), (0.04, 0.055), (0.0, 0.065)], 8, 0, 0, cap_bottom=True)
		m = t["Gold"]
		for i in range(len(m.v) - 18, len(m.v)):
			p = m.v[i]
			m.v[i] = (-0.2 + k * 0.2 + p[0], p[2], 0.71 + p[1])
	bx(t["Iron"], -0.26, 0.26, -0.06, 0.01, 0.28, 0.48, 0.02)
	bx(t["Gold"], -0.3, 0.3, 0.0, 0.03, 0.24, 0.28, 0.005)
	# era 4's copper: a pipe from the top into the window's glass
	G.bar(t["Copper"], (w / 2 - 0.15, -d / 2, h + 0.05), (w / 2 - 0.15, -d / 2, h + 0.22), 0.06, 0.06)
	G.bar(t["Copper"], (w / 2 - 0.15, -d / 2 - 0.03, h + 0.19), (w / 2 - 0.15, 0.02, h + 0.19), 0.06, 0.06)
	return t


def fair_stall_empty():
	# Stall_Empty: a small timber booth, a plank bench-counter on rails, a cloth canopy with swagged drapes. Era 1. 2.4 m
	t = T()
	w, d, h = 1.7, 0.9, 2.25
	for sx in (-1, 1):
		for y in (0.0, -d):
			post(t["TimberDark"], sx * w / 2, y, 0.0, h, 0.09)
		bx(t["Timber"], sx * w / 2 - 0.05, sx * w / 2 + 0.05, -d, 0, 0.15, 0.22, 0.01)
		bx(t["TimberDark"], sx * w / 2 - 0.05, sx * w / 2 + 0.05, -d - 0.04, 0.04, h - 0.08, h, 0.01)
	for y in (0.0, -d):
		bx(t["TimberDark"], -w / 2 - 0.04, w / 2 + 0.04, y - 0.05, y + 0.05, h - 0.08, h, 0.01)
	bx(t["Timber"], -w / 2, w / 2, -0.04, 0.04, 0.15, 0.22, 0.01)
	planks_x(t["Plank"], -w / 2 + 0.05, w / 2 - 0.05, -d + 0.05, -0.05, 0.62, 0.68, 6)
	for sx in (-1, 1):
		bx(t["Timber"], sx * (w / 2 - 0.1) - 0.04, sx * (w / 2 - 0.1) + 0.04, -d + 0.05, -0.05, 0.55, 0.62, 0.01)
	# the cloth: a flat top, swags across the front and the sides, tails at the front corners
	bx(t["CanvasRed"], -w / 2 - 0.06, w / 2 + 0.06, -d - 0.06, 0.06, h, h + 0.05, 0.01)
	scallops(t, ["CanvasRed"], -w / 2 - 0.06, w / 2 + 0.06, 0.07, h + 0.04, 2, 0.32, 0.03)
	for sx in (-1, 1):
		side_scallops(t, ["CanvasRed"], sx * (w / 2 + 0.07), -d - 0.06, 0.06, h + 0.04, h + 0.04, 2, 0.26, 0.03)
		G.prism(t["CanvasRed"], [(sx * (w / 2 + 0.06), h + 0.04), (sx * (w / 2 - 0.1), h + 0.04), (sx * (w / 2 - 0.02), h - 0.75), (sx * (w / 2 + 0.06), h - 0.7)], 0.07, 0.1)
	cyl(t["TimberDark"], 0, -d / 2, h + 0.05, h + 0.12, 0.04, 6)
	return t


def parasol_table(cols):
	# ParasolTable_*: a round table on a post, two plank benches, a parasol of eight panels with a finial. Era 1 timber. 2.5 m
	t = T()
	cy = -0.9
	G.lat(t["Timber"], [(0.5, 0.7), (0.5, 0.76), (0.0, 0.76)], 12, 0, cy, cap_bottom=True)
	G.lat(t["TimberDark"], [(0.06, 0.04), (0.06, 0.7)], 8, 0, cy)
	G.lat(t["Iron"], [(0.26, 0.0), (0.22, 0.05), (0.06, 0.07), (0.0, 0.07)], 8, 0, cy, cap_bottom=True)
	for sy in (-1, 1):
		y = cy + sy * 0.72
		planks_x(t["Plank"], -0.5, 0.5, y - 0.13, y + 0.13, 0.42, 0.47, 1)
		bx(t["Plank"], -0.5, 0.5, y - 0.14, y - 0.02, 0.42, 0.47, 0.01)
		for sx in (-1, 1):
			for yy in (y - 0.1, y + 0.1):
				bar(t["TimberDark"], (sx * 0.38, yy, 0.42), (sx * 0.43, yy, 0.0), 0.05, 0.05)
			bx(t["TimberDark"], sx * 0.42 - 0.025, sx * 0.42 + 0.025, y - 0.1, y + 0.1, 0.18, 0.23, 0.005)
	cyl(t["TimberDark"], 0, cy, 0.76, 2.4, 0.03, 6)
	canopy(t, cols, 0, cy, 1.15, 2.38, 1.92, 8)
	G.lat(t["TimberDark"], [(0.05, 2.38), (0.06, 2.42), (0.0, 2.5)], 6, 0, cy, cap_bottom=True)
	return t


def fair_lantern_table():
	# RoundTable_Lantern: a round table on a turned post, three stools round it, a lantern on top. Era 1. 1.4 m
	t = T()
	cy = -0.7
	G.lat(t["Timber"], [(0.55, 0.68), (0.57, 0.71), (0.57, 0.76), (0.0, 0.76)], 14, 0, cy, cap_bottom=True)
	G.lat(t["TimberDark"], [(0.3, 0.0), (0.26, 0.08), (0.09, 0.14), (0.08, 0.6), (0.18, 0.68)], 10, 0, cy, cap_bottom=True)
	G.lat(t["Iron"], [(0.31, 0.02), (0.31, 0.06)], 10, 0, cy)
	for k in range(3):
		a = PI / 2 + TAU * k / 3 + PI / 3
		x, y = 0.78 * math.cos(a), cy + 0.78 * math.sin(a)
		G.lat(t["Timber"], [(0.17, 0.4), (0.18, 0.43), (0.18, 0.46), (0.0, 0.46)], 10, x, y, cap_bottom=True)
		for j in range(3):
			b = TAU * j / 3 + a
			bar(t["TimberDark"], (x + 0.09 * math.cos(b), y + 0.09 * math.sin(b), 0.41), (x + 0.15 * math.cos(b), y + 0.15 * math.sin(b), 0.0), 0.04, 0.04)
	lantern(t, (0, cy, 0.76), 1.8)
	return t


def fair_shelf(kind):
	# Shelf_Vegetables / Shelf_Jars: a stepped display shelf, three tiers stepping back, round posts, goods on each. 1.3 m
	t = T()
	w = 1.1
	tiers = ((0.12, 0.0, -0.45), (0.55, -0.1, -0.45), (0.95, -0.2, -0.45))  # (height, front edge, back edge)
	for sx in (-1, 1):
		post(t["Timber"], sx * w / 2, -0.45, 0.0, 1.22, 0.07)
		post(t["Timber"], sx * w / 2, -0.02, 0.0, 0.62, 0.07)
		bar(t["Timber"], (sx * w / 2, -0.02, 0.6), (sx * w / 2, -0.43, 1.18), 0.07, 0.07)
		ell(t["TimberDark"], (sx * w / 2, -0.45, 1.26), 0.05, 0.05, 0.05, 6, 3)
	for z, yf, yb in tiers:
		planks_x(t["Plank"], -w / 2 - 0.04, w / 2 + 0.04, yb, yf, z, z + 0.04, 3, 0.0)
		bx(t["Plank"], -w / 2 - 0.04, w / 2 + 0.04, yf - 0.03, yf, z + 0.04, z + 0.09, 0.005)  # (the lip)
	bx(t["Timber"], -w / 2, w / 2, -0.47, -0.43, 1.18, 1.26, 0.01)
	if kind == "veg":
		z, yf, yb = tiers[0]
		for k in range(4):
			cabbage(t, (-0.4 + k * 0.27, (yf + yb) / 2, z + 0.13), 0.11)
		z, yf, yb = tiers[1]
		heap(t, "Tomato", -0.5, 0.0, yb + 0.05, yf - 0.04, z + 0.04, 5, 3, 2, 0.05)
		heap(t, "Plum", 0.05, 0.5, yb + 0.05, yf - 0.04, z + 0.04, 4, 3, 1, 0.055)
		z, yf, yb = tiers[2]
		for k in range(6):
			carrot(t, (-0.48 + (k % 3) * 0.04, yb + 0.06 + k * 0.035, z + 0.06), 0.22, 0.03, (0.15, 0.1), up=False)
		for k in range(4):
			ell(t["Leaf"], (0.12 + k * 0.1, (yf + yb) / 2, z + 0.08), 0.04, 0.12, 0.04, 6, 3)
	else:
		looks = (("Honey", "TimberDark"), ("JarBlue", "Canvas"), ("Cabbage", "Copper"), ("Canvas", "TileRed"), ("Apple", "Canvas"))
		for ti, (z, yf, yb) in enumerate(tiers):
			n = 4 if ti < 2 else 4
			for k in range(n):
				col, lid = looks[(k + ti * 2) % len(looks)]
				hh = (0.2, 0.16, 0.22)[ti]
				jar(t, (-0.4 + k * 0.27, (yf + yb) / 2, z + 0.04), hh, 0.09 if ti == 0 else 0.075, col, lid)
	return t


def fair_crate_apple():
	t = T()
	crate(t, -0.33, 0.33, -0.45, 0.0, 0.0, 0.24)
	bx(t["Plank"], -0.31, 0.31, -0.43, -0.02, 0.1, 0.12, 0.005)  # (a false floor: the apples heap over the rim)
	heap(t, "Apple", -0.3, 0.3, -0.42, -0.03, 0.12, 5, 3, 2, 0.055)
	return t


def fair_crate_carrot():
	t = T()
	crate(t, -0.3, 0.3, -0.38, 0.0, 0.0, 0.2)
	for i in range(6):
		for j in range(3):
			carrot(t, (-0.24 + i * 0.096, -0.3 + j * 0.11, 0.12), 0.26, 0.032, (0.05, 0.12), up=True)
	return t


def fair_barrel_apples():
	t = T()
	barrel(t, (0, -0.36, 0.0), 0.92, 0.34, open_top=True)
	for k in range(7):
		a = TAU * k / 7
		apple(t, (0.17 * math.cos(a), -0.36 + 0.17 * math.sin(a), 0.88), 0.055)
	apple(t, (0, -0.36, 0.92), 0.055)
	return t


def fair_barrel_stack():
	# BarrelStack_Three: two barrels on the ground, a third on top across them. 1.4 m
	t = T()
	h, r = 0.7, 0.3
	for x in (-0.31, 0.31):
		barrel(t, (x, -0.34, 0.0), h, r)
	barrel(t, (0, -0.4, h), h, r)
	return t


PIECES = [
	("FairStallThatch", fair_stall_thatch, 2.9), ("FairStallRed", lambda: fair_stall_stripe(["CanvasRed", "Canvas"]), 2.8),
	("FairStallBlue", lambda: fair_stall_stripe(["CanvasBlue", "Canvas"]), 2.8), ("FairStallGlass", fair_stall_glass, 2.9),
	("FairFlowerCart", fair_flower_cart, 2.3), ("FairFruitStall", fair_fruit_stall, 2.7), ("FairIceCream", fair_ice_cream, 2.3),
	("FairBakery", fair_bakery, 2.9), ("FairGooVending", fair_goo_vending, 2.3), ("FairStallEmpty", fair_stall_empty, 2.4),
] + [("FairCart%d" % e, (lambda e=e: fair_carts.cart(sys.modules[__name__], e)), 1.2 if e == 1 else 2.3) for e in (1, 2, 3, 4, 5)] + [
	("FairParasolRed", lambda: parasol_table(["CanvasRed", "Canvas"]), 2.5),
	("FairParasolBlue", lambda: parasol_table(["CanvasBlue", "Canvas"]), 2.5),
	("FairParasolCream", lambda: parasol_table(["Canvas"]), 2.5), ("FairLanternTable", fair_lantern_table, 1.4),
	("FairShelfVeg", lambda: fair_shelf("veg"), 1.3), ("FairShelfJars", lambda: fair_shelf("jars"), 1.3),
	("FairCrateApple", fair_crate_apple, 0.35), ("FairCrateCarrot", fair_crate_carrot, 0.5),
	("FairBarrelApples", fair_barrel_apples, 1.0), ("FairBarrelStack", fair_barrel_stack, 1.4),
]
ONLY = os.environ.get("FAIR_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]
TARGET = {k: h for k, _, h in PIECES}


def studs(key, fn):
	# metres -> studs, one object a colour
	def run():
		t = fn()
		# at most MAXCOL colour meshes a piece (draw calls): the goods first take their nearest kin's colour, then the
		# smallest meshes join the nearest colour among the biggest. The five market carts (the owner's favourites, one
		# shows at a time) keep one material a colour
		cart = key.startswith("FairCart")
		for a, b in ({} if cart else MERGE).items():
			if a in t and b in t:
				put(t[b], t.pop(a), lambda p: p)
			elif a in t:
				t[b] = t.pop(a)
		while len(t) > (99 if cart else MAXCOL):
			# (goods join goods, timbers and trims join their own kind: a canopy never turns the colour of a flower)
			small = min((k for k in t if not k.startswith("Canvas")), key=lambda k: len(t[k].f))
			isg = lambda k: k in GOODS or k in ("Honey", "JarBlue", "Scoop", "BloomViolet")
			rest = [k for k in t if k != small and isg(k) == isg(small)] or [k for k in t if k != small]
			near = min(rest, key=lambda k: sum((PAL[k][i] - PAL[small][i]) ** 2 for i in range(3)))
			put(t[near], t.pop(small), lambda p: p)
		out = []
		for col in sorted(t):
			m = t[col]
			if not m.v:
				continue
			m.v = [(p[0] * S, p[1] * S, p[2] * S) for p in m.v]
			out.append(("%s_%s" % (key, col), m, (0, 0, 0), col, 50 if col in GOODS else 35))
		return out
	return run


def sheet(rows, path, res):
	# pieces side by side in rows with a 1.75 m figure at each row's start, one front three-quarter picture in daylight
	G.clear()
	# (seen from the front, +x is on the picture's left: the pieces run to -x, the rows step back and so up the picture)
	objs = []
	for ri, row in enumerate(reversed(rows)):
		x = 0.0
		fig = M()
		G.lat(fig, [(0.0, 0.0), (0.18, 0.02), (0.2, 0.9), (0.16, 1.4), (0.0, 1.42)], 10, 0, 0)
		G.ball(fig, (0, 0, 1.58), 0.17, 10, 6)
		fig.v = [(p[0] * S, p[1] * S, p[2] * S) for p in fig.v]
		y0 = -(len(rows) - 1 - ri) * 9.0 * S
		objs.append(G.to_object("Figure%d" % ri, fig, (x, y0, 0), "Skin", 40))
		x -= 0.8 * S
		for key, fn, _ in row:
			parts = studs(key, fn)()
			lo = min(min(p[0] for p in m.v) for _, m, _, _, _ in parts)
			hi = max(max(p[0] for p in m.v) for _, m, _, _, _ in parts)
			x -= hi + 0.3 * S
			for n, m, _, col, ang in parts:
				objs.append(G.to_object(n, m, (x, y0, 0), col, ang))
			x -= -lo + 0.3 * S
	sc = bpy.context.scene
	bpy.context.view_layer.update()
	lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
	for ob in objs:
		for v in ob.data.vertices:
			w = ob.matrix_world @ v.co
			lo = Vector(map(min, lo, w))
			hi = Vector(map(max, hi, w))
	ctr = (lo + hi) / 2
	d = Vector((-0.2, 1.0, 0.42)).normalized()
	cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
	sc.collection.objects.link(cam)
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = (hi.x - lo.x) * 1.08
	cam.location = ctr + d * 200
	cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
	cam.data.clip_end = 1000
	sc.camera = cam
	daylight(sc)
	sc.render.resolution_x, sc.render.resolution_y = res
	sc.render.filepath = path
	bpy.ops.render.render(write_still=True)


def compare():
	# carts_compare.png: the owner's picture on top, our five carts below in the same order, from the same angle
	import numpy as np
	ref = bpy.data.images.load(G.OUT + "carts_owner_reference.webp")
	rw, rh = ref.size
	cell = rw // 5
	shots = []
	for e in range(1, 6):
		im = bpy.data.images.load(G.OUT + "FairCart%d.png" % e)
		im.scale(cell, cell)
		shots.append(np.array(im.pixels[:], dtype=np.float32).reshape(cell, cell, 4))
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(rh, rw, 4)
	H = rh + cell
	out = np.ones((H, rw, 4), dtype=np.float32)
	out[cell:, :, :] = top  # (Blender's pixel rows run bottom-up: the picture on top sits in the last rows)
	for i, s in enumerate(shots):
		out[0:cell, i * cell:(i + 1) * cell, :] = s
	img = bpy.data.images.new("Compare", rw, H, alpha=True)
	img.pixels[:] = out.ravel()
	img.filepath_raw = G.OUT + "carts_compare.png"
	img.file_format = "PNG"
	img.save()


def report():
	with open(G.OUT + "pieces.json") as fh:
		rep = json.load(fh)
	lines = []
	for name, _, want in PIECES:
		v = rep[name]
		lo, hi = [1e9] * 3, [-1e9] * 3
		for o in v["objects"].values():
			for i in range(3):
				lo[i] = min(lo[i], o["centre_studs_xyz"][i] - o["size_studs_xyz"][i] / 2)
				hi[i] = max(hi[i], o["centre_studs_xyz"][i] + o["size_studs_xyz"][i] / 2)
		print("[fair] %s: %d triangles, %.2f x %.2f x %.2f m (wide, HIGH, deep), the brief's %.2f m, foot %.3f, %d colours" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, want, lo[1] / S, len(v["objects"])))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			c = PAL[on.split("_", 1)[1]]
			lines.append("\t\t%s = { mesh = 0, size = { %g, %g, %g }, at = { %g, %g, %g }, colour = { %d, %d, %d } }," % (
				on, *sz, *at, round(c[0] * 255), round(c[1] * 255), round(c[2] * 255)))
	with open(G.OUT + "fair_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	for name, _, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	# the carts from the owner's picture's angle: their near side, the shafts to the left; the glass wagon from its back end
	for e in (2, 3):
		G.FRONT["FairCart%d" % e] = (-1.0, 0.3, 0.26)
	for e in (1, 5):  # (in the picture these two show their other side, the shafts to the right)
		G.FRONT["FairCart%d" % e] = (1.0, 0.3, 0.26)
	G.FRONT["FairCart4"] = (-0.45, -1.0, 0.3)
	G.build([(k, studs(k, fn)) for k, fn, _ in PIECES], merge=bool(ONLY))
	report()
	if all("FairCart%d" % e in TARGET for e in range(1, 6)):
		compare()
	if not ONLY:
		sheet([PIECES[:8], PIECES[8:15], PIECES[15:]], G.OUT + "fair_sheet.png", (3000, 1900))
		sheet([PIECES[:10]], G.OUT + "fair_sheet_stalls.png", (3000, 1100))
