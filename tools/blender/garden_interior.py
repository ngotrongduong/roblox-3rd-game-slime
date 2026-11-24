# The Garden's new plants, pots, trellises and tools, one of each an era (the owner, 2026-11-24: redo the garden's inside
# and outside per era, add fruit trees, pots, planters and tools, and redo the crude trees, pots and vines): FruitTree1-5,
# PotGroup1-5, BushPot1-5, VineTrellis1-5, PottingBench1-5, GardenTools1-5, GrapeBunch, GardenShed1, VineCanopy, HerbRack.
# Built through granary_pieces.build (one object a material slot, the game paints it). Builders work in METRES (the real
# size, the owner's hard rule: a player is 5 studs = 1.75 m, 1 m = 2.86 studs); `fin` turns them into studs (1 Blender
# unit = 1 stud, Z up, the front on +Y, every foot's middle at the origin). Fruit-tree crowns are 13 big soft leaf
# clumps (`puff`: a smooth-shaded 12 x 6 lathed ball, flattened underneath, vertices nudged; `tree_crown`, fruit in pairs
# or threes by `hang_fruit`); other plants' leaves are small faceted lumps (`lump`: a six-corner bipyramid, 8 triangles),
# fruit small balls, petals real petals. GARDEN_ONLY=FruitTree1,FruitTree2 builds only those pieces.
# Run: tools/blender/garden_interior.ps1. Out: art/models/granary/blender/ (+ garden_rows.txt: the Config.LibraryKit rows).
import math
import os
import random
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
from granary_pieces import M, cbox, box, lat, ball, bar, arch_band, prism  # noqa: E402
from mathutils import Vector  # noqa: E402

PI = math.pi
TAU = 2 * PI
S = 2.86
for k, v in {"Wood": (0.62, 0.42, 0.24), "Trim": (0.95, 0.93, 0.88), "Bark": (0.4, 0.28, 0.18), "Leaf": (0.4, 0.68, 0.18),
		"Leaf2": (0.27, 0.54, 0.17), "Fruit": (0.85, 0.2, 0.18), "Bloom": (0.95, 0.45, 0.6), "Pot": (0.78, 0.4, 0.27),
		"Soil": (0.33, 0.22, 0.15), "Straw": (0.9, 0.78, 0.4), "Brass": (0.78, 0.62, 0.28), "Water": (0.36, 0.72, 0.95)}.items():
	G.COL.setdefault(k, v)
ANG = {"Water": 20,"Leaf": 14, "Leaf2": 22, "Bloom": 14, "Fruit": 60, "Soil": 50, "Pot": 45, "Straw": 30}


class Slots(dict):
	def __missing__(self, k):
		self[k] = M()
		return self[k]


TREE_ANG = {"Leaf": 68, "Leaf2": 68}  # the trees' leaf clumps are smooth; other pieces' leaves keep their facets


def fin(prefix, sl, ang=None):
	res = []
	for name, m in sl.items():
		if not m.f:
			continue
		m.v = [(x * S, y * S, z * S) for x, y, z in m.v]
		res.append((prefix + "_" + name, m, (0, 0, 0), name, (ang or {}).get(name, ANG.get(name, 35))))
	return res


# ---------------------------------------------------------------- shapes
def frame(d, ref=None):
	d = Vector(d).normalized()
	up = Vector(ref) if ref is not None else (Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0)))
	s = d.cross(up)
	if s.length < 1e-4:
		s = d.cross(Vector((1, 0, 0)))
	s.normalize()
	return d, s, d.cross(s).normalized()


def lump(m, p, d, L, W, T=0.3, k=0.35, spin=0.0, ref=None):
	# a faceted leaf: pointed at both ends, W half wide, W*T half thick, widest `k` along its length L (8 triangles)
	d, s, t = frame(d, ref)
	if spin:
		c, sn = math.cos(spin), math.sin(spin)
		s, t = s * c + t * sn, t * c - s * sn
	p = Vector(p)
	i = m.add([tuple(p - d * (L * k)), tuple(p + s * W), tuple(p + t * (W * T)), tuple(p - s * W), tuple(p - t * (W * T)),
		tuple(p + d * (L * (1 - k)))])
	for a in range(4):
		b = (a + 1) % 4
		m.f.append((i, i + 1 + b, i + 1 + a))
		m.f.append((i + 5, i + 1 + a, i + 1 + b))


def limb(m, a, b, r0, r1, sides=5):
	a, b = Vector(a), Vector(b)
	d, s, t = frame(b - a)
	rows = []
	for p, r in ((a, r0), (b, r1)):
		i0 = m.add([tuple(p + (s * math.cos(TAU * k / sides) + t * math.sin(TAU * k / sides)) * r) for k in range(sides)])
		rows.append(list(range(i0, i0 + sides)))
	G.bridge(m, rows[0], rows[1], sides)
	m.f.append(tuple(reversed(rows[0])))
	m.f.append(tuple(rows[1]))


def blob(m, c, rx, ry, rz, sides=8, rings=4):
	prof = [(0.0, -1.0)] + [(math.cos(-PI / 2 + PI * k / rings), math.sin(-PI / 2 + PI * k / rings)) for k in range(1, rings)] + [(0.0, 1.0)]
	rng = G.lathe(m, prof, sides)
	G.xform(m, rng, lambda p: (c[0] + p[0] * rx, c[1] + p[1] * ry, c[2] + p[2] * rz))


def ring(m, R, r, z, sides=12, x=0.0, y=0.0):
	# a thin ring of round-ish section (a drip pipe, a hoop)
	lat(m, [(R - r, z), (R, z + r), (R + r, z), (R, z - r)], sides, x, y, loop=True)


def trunk(m, H, r0, r1, flare, wob, sides, phase, rough, rng, cut=1.0, grow=0.0, steps=6, x=0.0, y=0.0, z0=0.0):
	rows = []
	for k in range(steps + 1):
		t = cut * k / steps
		r = r0 + (r1 - r0) * t + r0 * flare * math.exp(-t * 7) + grow
		cx = x + wob * math.sin(t * 2.6 + phase) * t
		cy = y + wob * 0.7 * math.cos(t * 2.2 + phase) * t
		pts = [(cx + r * (1 + rough * (rng.random() - 0.5)) * math.cos(TAU * i / sides + t * 0.5),
			cy + r * (1 + rough * (rng.random() - 0.5)) * math.sin(TAU * i / sides + t * 0.5), z0 + H * t) for i in range(sides)]
		i0 = m.add(pts)
		rows.append(list(range(i0, i0 + sides)))
	for a, b in zip(rows, rows[1:]):
		G.bridge(m, a, b, sides)
	m.f.append(tuple(reversed(rows[0])))
	m.f.append(tuple(rows[-1]))
	return Vector((cx, cy, z0 + H * cut))


def gnarled(sl, k, H, z0=0.0, white=False):
	# The first tree's trunk (the owner: the most beautiful): gnarled, a wide root flare, 10 sides x 9 rows; every tree wears
	# the same shape (same seed) scaled by k. white: the lowest 5 rows (5/9 of H) again in the Trim slot, 1.2 cm proud
	# (era 2's whitewash, 1 m when H = 1.8). Returns the top.
	args = (0.26 * k, 0.17 * k, 0.9, 0.22 * k, 10, 0.5, 0.2)
	if white:  # (a fresh generator each, so both walk the same rough rows)
		trunk(sl["Trim"], H, *args, random.Random(11), steps=5, cut=5 / 9, grow=0.012, z0=z0)
	return trunk(sl["Bark"], H, *args, random.Random(11), steps=9, z0=z0)


def fib(n, zlo, zhi, ph0=0.0):
	# about n evenly spread unit directions with z in [zlo, zhi]
	nt = int(n * 2 / (zhi - zlo))
	out = []
	for i in range(nt):
		z = 1 - 2 * (i + 0.5) / nt
		if z < zlo or z > zhi:
			continue
		r = math.sqrt(1 - z * z)
		a = i * 2.399963 + ph0
		out.append(Vector((r * math.cos(a), r * math.sin(a), z)))
	return out


def crown(sl, sl2, c, rx, ry, rz, n, L, W, rng, tear=0.0, zmin=-0.55, core=0.72, flat=False):
	# a leaf crown: faceted leaf lumps lying over a dark core (Leaf2), a quarter of them set deeper in the second green
	for i, d in enumerate(fib(n, zmin, 1.0)):
		inner = i % 4 == 0 and not flat
		f = (0.76 if inner else (1.0 if flat else 1.0) * (0.94 + 0.1 * rng.random()))
		sc = 1 - tear * d.z
		p = Vector((c[0] + d.x * rx * sc * f, c[1] + d.y * ry * sc * f, c[2] + d.z * rz * f))
		u = d.cross(Vector((0, 0, 1)))
		u = u.normalized() if u.length > 1e-3 else Vector((1, 0, 0))
		v = d.cross(u)
		a = rng.random() * TAU
		ax = u * math.cos(a) + v * math.sin(a) + (d * 0.05 if flat else d * 0.3 + Vector((0, 0, -0.25)))
		sz = 0.8 + 0.4 * rng.random()
		lump(sl2 if inner else sl, p, ax, L * sz, W * sz, 0.28, 0.35, spin=rng.random() * TAU)
	blob(sl2, c, rx * core * (1 - tear * 0.2), ry * core * (1 - tear * 0.2), rz * core, 8, 4)


def tree_apple(m, p, r):
	x, y, z = p
	lat(m, [(0.0, z - r * 0.8), (r * 0.8, z - r * 0.45), (r, z + r * 0.15), (r * 0.5, z + r * 0.7), (0.0, z + r * 0.62)], 6, x, y)


def tree_pear(m, p, r):
	x, y, z = p
	lat(m, [(0.0, z - r), (r * 0.9, z - r * 0.4), (r * 0.7, z + r * 0.3), (r * 0.35, z + r), (0.0, z + r * 1.3)], 6, x, y)


def tree_lemon(m, p, r):
	x, y, z = p
	lat(m, [(0.0, z - r * 1.25), (r * 0.7, z - r * 0.65), (r, z), (r * 0.7, z + r * 0.65), (0.0, z + r * 1.25)], 6, x, y)


def puff(m, c, rx, ry, rz, rng, jit, sides=10, rings=4):
	# one soft leaf clump: a lathed ball (10 x 4, 60 triangles), flattened underneath, every vertex nudged `jit` so it is no
	# perfect ball; the slot's smoothing angle (TREE_ANG) makes it shade softly
	prof = [(0.0, -1.0)] + [(math.cos(-PI / 2 + PI * k / rings), math.sin(-PI / 2 + PI * k / rings)) for k in range(1, rings)] + [(0.0, 1.0)]
	span = G.lathe(m, prof, sides)

	def f(p):
		j = 1 + jit * (rng.random() * 2 - 1)
		z = p[2] * (0.72 if p[2] < 0 else 1.0)
		return (c[0] + p[0] * rx * j, c[1] + p[1] * ry * j, c[2] + z * rz * j)
	G.xform(m, span, f)


# the crown is 13 puffs, as fractions of the crown radius: (angle deg, distance from the axis, height, size, dark green)
PUFFS = [(0, 0.0, 0.5, 0.62, False), (40, 0.36, 0.42, 0.44, False), (200, 0.4, 0.38, 0.46, False)] \
	+ [(15 + 72 * i, 0.56, 0.05, 0.52, False) for i in range(5)] \
	+ [(30 + 60 * i, 0.68, -0.3, 0.35, True) for i in range(6)] \
	+ [(0, 0.0, 0.0, 0.42, True)]  # the last is the dark core that shows between the lower clumps


def tree_crown(sl, c, rx, rz, rng, tear=0.0, tidy=False):
	# A full rounded canopy of soft leaf clumps (the owner, 2026-11-24, from docs/areas/village-v2/fruittree-ref-sheet.jpg):
	# the big ones on top and at the sides, smaller darker ones under the edges, a dark gap between them where the branches
	# go in. Returns every clump for `spread_fruit`.
	lower = []  # every clump: (centre, horizontal radius, vertical radius)
	rot = rng.random() * 360  # each tree turns its own arrangement and nudges every clump (seeded), so no two crowns match
	vary = 0.03 if tidy else 0.1
	for i, (ang, dist, zf, sz, dark) in enumerate(PUFFS):
		a = math.radians(ang + rot + (0 if tidy else 20 * (rng.random() - 0.5)))
		d = dist * (1 - tear * zf) * (1 + vary * (rng.random() * 2 - 1))
		sz = sz * (1 + vary * (rng.random() * 2 - 1))
		sx, sv = sz * rx * (1 - tear * 0.12 * zf), sz * rx * 0.8
		p = (c[0] + math.cos(a) * d * rx, c[1] + math.sin(a) * d * rx, c[2] + zf * rz)
		puff(sl["Leaf2" if dark else "Leaf"], p, sx, sx, sv, rng, 0.02 if tidy else 0.05)
		lower.append((Vector(p), sx, sv))
	return lower


def canopy_point(c, clumps, d):
	# where the ray from the crown's middle along d leaves the canopy: the farthest exit over all clumps (each an ellipsoid,
	# its underside flattened like the mesh); returns (point, outward normal) or None
	best = None
	for p, sx, sv in clumps:
		for flat in (1.0, 0.72):
			rad = Vector((sx, sx, sv * flat))
			o = Vector(((c.x - p.x) / rad.x, (c.y - p.y) / rad.y, (c.z - p.z) / rad.z))
			e = Vector((d.x / rad.x, d.y / rad.y, d.z / rad.z))
			a, b, k = e.dot(e), 2 * o.dot(e), o.dot(o) - 1
			disc = b * b - 4 * a * k
			if disc < 0:
				continue
			t = (-b + math.sqrt(disc)) / (2 * a)
			if t <= 0:
				continue
			q = c + d * t
			if (q.z >= p.z) != (flat == 1.0):
				continue
			if best is None or t > best[0]:
				n = Vector(((q.x - p.x) / rad.x ** 2, (q.y - p.y) / rad.y ** 2, (q.z - p.z) / rad.z ** 2)).normalized()
				best = (t, q, n)
	return None if best is None else (best[1], best[2])


def spread_fruit(sl, c, clumps, make, r, n=13):
	# fruit spread evenly over the whole canopy (a Fibonacci spread of directions from the crown's middle, from the lower edge
	# to near the top), each snapped onto the canopy's outer surface and pushed out so it shows; every 4th site is a pair
	# (the second fruit leans to the side); each has one small leaf
	c = Vector(c)
	for i, d in enumerate(fib(n, -0.5, 0.8, 0.9)):
		t = Vector((-d.y, d.x, 0)).normalized()
		for k in range(2 if i % 4 == 1 else 1):
			dd = (d + t * (0.17 * (k * 2 - 1) if i % 4 == 1 else 0)).normalized()
			hit = canopy_point(c, clumps, dd)
			if hit is None:
				continue
			q, nrm = hit
			make(sl["Fruit"], tuple(q + nrm * r * 0.55), r)
			lump(sl["Leaf"], q + nrm * r * 1.5 + Vector((0, 0, r * 0.8)), nrm * 0.5 + Vector((0, 0, 0.6)), 0.16, 0.075, 0.25, 0.4, ref=(0, 0, 1))


def pear(m, p, r=0.07):
	x, y, z = p
	lat(m, [(0.0, z - r), (r * 0.95, z - r * 0.35), (r * 0.5, z + r * 0.7), (0.0, z + r * 1.3)], 6, x, y)


def apple(m, p, r=0.1):
	x, y, z = p
	lat(m, [(0.0, z - r * 0.85), (r, z - r * 0.1), (0.0, z + r * 0.8)], 7, x, y)


def lemon(m, p, r=0.065):
	x, y, z = p
	lat(m, [(0.0, z - r * 1.2), (r, z), (0.0, z + r * 1.2)], 6, x, y)


def flower(sb, sc, p, n=(0, 0, 1), r=0.05, petals=5, ref=None):
	d = Vector(n).normalized()
	_, u, v = frame(d, ref)
	p = Vector(p)
	for k in range(petals):
		a = TAU * k / petals
		dr = u * math.cos(a) + v * math.sin(a)
		lump(sb, p + dr * r * 0.5 + d * 0.004, dr + d * 0.2, r * 1.1, r * 0.48, 0.25, 0.2)
	ball(sc, tuple(p + d * 0.012), r * 0.28, 5, 2)


def vessel(sl, era, x, y, r, h, sides=8, z0=0.0):
	# a pot in the era's material: top radius r, height h; returns the soil's top
	body = {1: "Pot", 2: "Pot", 3: "Stone", 4: "Iron", 5: "Stone"}[era]
	acc = {1: "Pot", 2: "Trim", 3: "Stone", 4: "Glass", 5: "Trim"}[era]
	lat(sl[body], [(0.0, z0), (0.6 * r, z0), (0.66 * r, z0 + 0.05 * h), (0.93 * r, z0 + 0.8 * h), (0.93 * r, z0 + 0.84 * h)], sides, x, y)
	lat(sl[acc], [(0.92 * r, z0 + 0.78 * h), (1.06 * r, z0 + 0.8 * h), (1.08 * r, z0 + h), (0.88 * r, z0 + h),
		(0.85 * r, z0 + 0.95 * h)], sides, x, y)
	if era == 2:
		lat(sl["Trim"], [(0.6 * r, z0), (0.76 * r, z0), (0.82 * r, z0 + 0.14 * h), (0.68 * r, z0 + 0.14 * h)], sides, x, y, loop=True)
	elif era == 3:
		lat(sl["Stone"], [(0.74 * r, z0 + 0.4 * h), (0.99 * r, z0 + 0.4 * h), (0.99 * r, z0 + 0.48 * h),
			(0.74 * r, z0 + 0.48 * h)], sides, x, y, loop=True)
	elif era == 4:
		lat(sl["Glass"], [(0.75 * r, z0 + 0.4 * h), (0.88 * r, z0 + 0.4 * h), (0.88 * r, z0 + 0.52 * h), (0.75 * r, z0 + 0.52 * h)],
			sides, x, y, loop=True)
	elif era == 5:
		lat(sl["Trim"], [(0.55 * r, z0), (0.8 * r, z0), (0.74 * r, z0 + 0.1 * h), (0.6 * r, z0 + 0.1 * h)], sides, x, y, loop=True)
	lat(sl["Soil"], [(0.9 * r, z0 + 0.84 * h), (0.82 * r, z0 + 0.9 * h), (0.0, z0 + 0.92 * h)], sides, x, y)
	return z0 + 0.9 * h


def sack(m, x, y, z, r, h, sides=8):
	lat(m, [(0.0, z), (r * 0.8, z), (r, z + h * 0.25), (r * 0.95, z + h * 0.7), (r * 0.5, z + h * 0.88), (r * 0.25, z + h * 0.95),
		(r * 0.4, z + h * 1.06), (0.0, z + h * 1.1)], sides, x, y)


# ---------------------------------------------------------------- plants in pots
def geranium(sl, x, y, z, rng, bloom_n=3):
	for i in range(11):
		a = i * 2.4 + rng.random()
		el = 0.35 + 0.5 * rng.random()
		d = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
		lump(sl["Leaf"] if i % 3 else sl["Leaf2"], Vector((x, y, z)) + d * 0.1, d, 0.2, 0.07, 0.25, 0.4)
	for k in range(bloom_n):
		a = k * 2.0 + 0.5
		rr = 0.1 if k else 0.0
		flower(sl["Bloom"], sl["Straw"], (x + math.cos(a) * rr, y + math.sin(a) * rr, z + 0.17 + 0.05 * (k % 2)), (0, 0, 1), 0.06)


def herb(sl, x, y, z, rng):
	for i in range(16):
		a = i * 2.4 + rng.random()
		el = 0.9 + 0.5 * rng.random()
		d = Vector((math.cos(a) * math.cos(min(el, 1.45)), math.sin(a) * math.cos(min(el, 1.45)), math.sin(min(el, 1.45))))
		lump(sl["Leaf"] if i % 2 else sl["Leaf2"], Vector((x, y, z)) + d * 0.08 + Vector((0, 0, 0.03 * (i % 4))), d, 0.15, 0.05, 0.25, 0.4)


def fern(sl, x, y, z, rng):
	for i in range(5):
		a = i * 1.26 + rng.random() * 0.3
		p = Vector((x, y, z + 0.02))
		el = 1.0
		for j in range(3):
			d = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
			lump(sl["Leaf"] if j % 2 else sl["Leaf2"], p + d * 0.06, d, 0.13, 0.045, 0.2, 0.4)
			p = p + d * 0.1
			el -= 0.35


def succulent(sl, x, y, z, rng):
	for ringn, (cnt, el, r0) in enumerate(((8, 0.7, 0.02), (6, 1.15, 0.0))):
		for i in range(cnt):
			a = TAU * i / cnt + ringn * 0.4
			d = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
			lump(sl["Leaf"] if ringn else sl["Leaf2"], Vector((x, y, z + 0.02)) + d * 0.06, d, 0.12, 0.04, 0.5, 0.4)


def pot_group(era):
	sl, rng = Slots(), random.Random(100 + era)
	# (x, y, top radius, height) in metres: the big pot 0.6 m, the middle 0.42, the small 0.34
	zb = vessel(sl, era, -0.4, -0.02, 0.3, 0.6)
	geranium(sl, -0.4, -0.02, zb, rng)
	zm = vessel(sl, era, 0.42, 0.04, 0.23, 0.42)
	herb(sl, 0.42, 0.04, zm, rng)
	zs = vessel(sl, era, 0.0, 0.38, 0.17, 0.34)
	(fern if era % 2 else succulent)(sl, 0.0, 0.38, zs, rng)
	return fin("PotGroup%d" % era, sl)


def bush_pot(era):
	sl, rng = Slots(), random.Random(200 + era)
	zt = vessel(sl, era, 0.0, 0.0, 0.45, 0.7, 10)
	if era < 5:
		# a clipped box ball 1 m wide: a dark core and flat leaf plates
		crown(sl["Leaf"], sl["Leaf2"], (0, 0, 1.1), 0.44, 0.44, 0.44, 64, 0.26, 0.13, rng, zmin=-0.7, core=0.92, flat=True)
	else:
		# a cone topiary in three tiers
		prof = [(0.0, 0.78), (0.5, 0.78), (0.52, 0.84), (0.38, 1.12), (0.43, 1.12), (0.3, 1.36), (0.34, 1.36), (0.0, 1.62)]
		lat(sl["Leaf2"], prof, 10, 0, 0)

		def rad(z):
			for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
				if z1 > z0 and z0 <= z <= z1:
					return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
			return 0.1
		for z in (0.9, 1.0, 1.18, 1.28, 1.42, 1.52):
			r = rad(z)
			n = max(4, round(r * 15))
			for i in range(n):
				a = TAU * (i + 0.5 * (z > 1.1) + 0.3 * (z > 1.3)) / n
				d = Vector((math.cos(a), math.sin(a), 0.45))
				t = Vector((-math.sin(a), math.cos(a), 0))
				lump(sl["Leaf"], Vector((r * math.cos(a), r * math.sin(a), z)), t + d * 0.1, 0.3, 0.13, 0.2, 0.5, spin=i * 0.3)
		# a gold-banded urn is the pot's Trim; a short stem under the cone
	limb(sl["Bark"], (0, 0, zt - 0.02), (0, 0, 0.85), 0.03, 0.03, 5)
	return fin("BushPot%d" % era, sl)


# ---------------------------------------------------------------- the fruit trees
def branches(sl, top, c, rx, rz, n, r0, rng, phase=0.4):
	for k in range(n):
		a = TAU * k / n + phase
		tgt = Vector((c[0] + math.cos(a) * rx * 0.6, c[1] + math.sin(a) * rx * 0.6, c[2] + rz * (-0.32 + 0.15 * (k % 2))))
		st = top - Vector((0, 0, 0.35))  # the fork starts a little down the trunk so it shows under the crown
		mid = (st + tgt) / 2 + Vector((math.cos(a) * 0.12, math.sin(a) * 0.12, 0.1))
		limb(sl, st, mid, r0, r0 * 0.65, 5)
		limb(sl, mid, tgt, r0 * 0.65, r0 * 0.3, 5)


def fruit_tree1():
	sl, rng = Slots(), random.Random(11)
	top = gnarled(sl, 1.0, 1.8)  # the thick gnarled trunk with a root flare every tree wears
	C = (0.05, 0.0, 3.1)
	branches(sl["Bark"], top, C, 1.5, 1.2, 4, 0.09, rng)
	clumps = tree_crown(sl, C, 1.5, 1.2, rng)
	spread_fruit(sl, C, clumps, tree_apple, 0.1)
	# a wooden ladder leaning into the crown (3 m, 0.45 m wide)
	F, T = Vector((1.05, 0.6, 0.0)), Vector((0.5, 0.2, 2.9))
	w = Vector((-(T.y - F.y), T.x - F.x, 0)).normalized() * 0.22
	for sg in (-1, 1):
		limb(sl["Wood"], F + w * sg, T + w * sg, 0.028, 0.025, 4)
	for k in range(7):
		t = 0.1 + 0.13 * k
		bar(sl["Wood"], tuple(F + (T - F) * t - w), tuple(F + (T - F) * t + w), 0.035, 0.035)
	# a basket of apples at the foot
	bx, by = -0.6, 0.7
	lat(sl["Straw"], [(0.0, 0.0), (0.16, 0.0), (0.22, 0.04), (0.26, 0.22), (0.235, 0.22), (0.2, 0.07), (0.0, 0.07)], 10, bx, by)
	arch_band(sl["Straw"], bx, 0.22, 0.2, 0.235, by - 0.015, by + 0.015, 0.0, PI, 6)
	for k in range(5):
		a = TAU * k / 5
		apple(sl["Fruit"], (bx + 0.1 * math.cos(a), by + 0.1 * math.sin(a), 0.17), 0.07)
	apple(sl["Fruit"], (bx, by, 0.25), 0.07)
	return fin("FruitTree1", sl, TREE_ANG)


def fruit_tree2():
	sl, rng = Slots(), random.Random(21)
	top = gnarled(sl, 0.85, 1.8, white=True)  # whitewashed to 1 m
	C = (0.0, 0.0, 3.2)
	branches(sl["Bark"], top, C, 1.35, 1.2, 4, 0.09 * 0.85, rng)
	clumps = tree_crown(sl, C, 1.35, 1.1, rng, tear=0.25)
	spread_fruit(sl, C, clumps, tree_pear, 0.1)
	return fin("FruitTree2", sl, TREE_ANG)


def fruit_tree3():
	sl, rng = Slots(), random.Random(31)
	# a round limestone-kerbed bed 2.7 m across, 0.2 m high
	for k in range(12):
		a = TAU * (k + 0.5) / 12
		box(sl["Stone"], (1.25 * math.cos(a), 1.25 * math.sin(a), 0.14), (0.3, 0.62, 0.28), a + PI / 2)
	lat(sl["Soil"], [(1.1, 0.0), (1.1, 0.2), (0.0, 0.24)], 12, 0, 0)
	top = gnarled(sl, 0.7, 2.3, z0=0.22)  # k 0.7 so its root flare clears the guard's bars
	# an iron tree guard 0.8 m across, 1.1 m high: six bars, two hoops, spear tips
	for k in range(6):
		a = TAU * k / 6
		x, y = 0.4 * math.cos(a), 0.4 * math.sin(a)
		limb(sl["Iron"], (x, y, 0.22), (x, y, 1.3), 0.017, 0.017, 4)
		lat(sl["Iron"], [(0.03, 1.3), (0.0, 1.42)], 4, x, y)
	for z in (0.5, 1.2):
		lat(sl["Iron"], [(0.38, z - 0.02), (0.42, z), (0.38, z + 0.02)], 10, 0, 0, loop=True)
	C = (0.0, 0.0, 3.4)
	branches(sl["Bark"], top, C, 1.5, 1.3, 4, 0.09 * 0.7, rng)
	clumps = tree_crown(sl, C, 1.6, 1.2, rng)
	spread_fruit(sl, C, clumps, tree_apple, 0.1)
	return fin("FruitTree3", sl, TREE_ANG)


def fruit_tree4():
	sl, rng = Slots(), random.Random(41)
	# a black-steel round planter 1 m tall, 1.4 m across, a teal band, a copper drip ring, a teal sensor post
	lat(sl["Iron"], [(0.0, 0.0), (0.55, 0.0), (0.6, 0.1), (0.68, 0.88), (0.68, 0.92)], 12, 0, 0)
	lat(sl["Iron"], [(0.66, 0.86), (0.73, 0.9), (0.73, 1.0), (0.64, 1.0), (0.62, 0.95)], 12, 0, 0)
	lat(sl["Glass"], [(0.62, 0.42), (0.7, 0.42), (0.72, 0.56), (0.64, 0.56)], 12, 0, 0, loop=True)
	for k in range(4):
		a = TAU * k / 4 + PI / 4
		box(sl["Iron"], (0.62 * math.cos(a), 0.62 * math.sin(a), 0.5), (0.1, 0.1, 0.9), a)
	lat(sl["Soil"], [(0.66, 0.9), (0.6, 0.97), (0.0, 0.99)], 12, 0, 0)
	ring(sl["Trim"], 0.42, 0.022, 1.0, 12)
	limb(sl["Trim"], (0.42, 0.0, 1.0), (0.66, 0.0, 1.0), 0.02, 0.02, 4)
	limb(sl["Trim"], (0.66, 0.0, 1.0), (0.72, 0.0, 0.7), 0.02, 0.02, 4)
	for k in range(4):
		a = TAU * k / 4 + 0.4
		ball(sl["Trim"], (0.42 * math.cos(a), 0.42 * math.sin(a), 1.03), 0.03, 5, 2)
	limb(sl["Iron"], (0.5, 0.3, 0.98), (0.5, 0.3, 1.5), 0.016, 0.016, 4)
	box(sl["Glass"], (0.5, 0.3, 1.55), (0.1, 0.1, 0.1))
	ball(sl["Glow"], (0.5, 0.3, 1.63), 0.03, 5, 2)
	top = gnarled(sl, 0.8, 1.5, z0=0.98)  # a little slimmer to fit the planter
	C = (0.0, 0.0, 2.85)
	branches(sl["Bark"], top, C, 1.3, 1.0, 4, 0.09 * 0.8, rng)
	clumps = tree_crown(sl, C, 1.3, 1.0, rng)
	spread_fruit(sl, C, clumps, tree_apple, 0.1)
	return fin("FruitTree4", sl, TREE_ANG)


def fruit_tree5():
	sl, rng = Slots(), random.Random(51)
	# a white marble tub 1.3 m across, 0.8 m high, gold bands and four gold feet
	lat(sl["Stone"], [(0.0, 0.1), (0.46, 0.1), (0.56, 0.16), (0.64, 0.72), (0.66, 0.74)], 14, 0, 0)
	lat(sl["Stone"], [(0.62, 0.7), (0.7, 0.74), (0.7, 0.82), (0.58, 0.82), (0.56, 0.78)], 14, 0, 0)
	for z, r0, r1 in ((0.3, 0.57, 0.64), (0.58, 0.61, 0.68)):
		lat(sl["Trim"], [(r0, z), (r1, z), (r1, z + 0.07), (r0, z + 0.07)], 14, 0, 0, loop=True)
	lat(sl["Trim"], [(0.6, 0.8), (0.72, 0.82), (0.72, 0.85), (0.58, 0.85)], 14, 0, 0, loop=True)
	for k in range(4):
		a = TAU * k / 4 + PI / 4
		lat(sl["Trim"], [(0.0, 0.0), (0.08, 0.02), (0.07, 0.1), (0.0, 0.12)], 6, 0.42 * math.cos(a), 0.42 * math.sin(a))
	lat(sl["Soil"], [(0.58, 0.78), (0.5, 0.8), (0.0, 0.82)], 14, 0, 0)
	top = gnarled(sl, 0.75, 1.0, z0=0.78)  # slimmer to fit the tub
	C = (0.0, 0.0, 2.55)
	branches(sl["Bark"], top, C, 1.18, 1.18, 4, 0.09 * 0.75, rng)
	clumps = tree_crown(sl, C, 1.18, 1.18, rng, tidy=True)  # a neat clipped shape
	spread_fruit(sl, C, clumps, tree_lemon, 0.095)
	return fin("FruitTree5", sl, TREE_ANG)


# ---------------------------------------------------------------- vine trellises
def diag_lattice(m, x0, x1, z0, z1, step, w, t, y):
	for mirror in (False, True):
		k = -int((x1 - x0) / step) - 1
		kmax = int((z1 - z0) / step) + 1
		while k <= kmax + int((x1 - x0) / step):
			off = k * step
			xa = max(x0, x0 - off)
			xb = min(x1, x0 + (z1 - z0) - off)
			if xb - xa > 0.12:
				pa, pb = (xa, y, z0 + off + (xa - x0)), (xb, y, z0 + off + (xb - x0))
				if mirror:
					pa, pb = (x0 + x1 - pa[0], y, pa[2]), (x0 + x1 - pb[0], y, pb[2])
				bar(m, pa, pb, w, t)
			k += 1


def vine_trellis(era):
	sl, rng = Slots(), random.Random(70 + era)
	W, TZ, H = 1.2, 0.4, 2.6
	fr = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Iron", 5: "Stone"}[era]
	lt = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Iron", 5: "Trim"}[era]
	tr = {1: "Wood", 2: "Wood", 3: "Stone", 4: "Iron", 5: "Stone"}[era]
	# the trough planter 1.2 x 0.4 x 0.4 m
	for sy in (-1, 1):
		box(sl[tr], (0, sy * 0.18, 0.2), (W, 0.04, 0.4))
	for sx in (-1, 1):
		box(sl[tr], (sx * (W / 2 - 0.02), 0, 0.2), (0.04, 0.4, 0.4))
	box(sl[tr], (0, 0, 0.02), (W, 0.4, 0.04))
	box(sl["Soil"], (0, 0, 0.33), (W - 0.08, 0.32, 0.06))
	if era == 2:
		box(sl["Trim"], (0, 0.205, 0.3), (W + 0.02, 0.012, 0.1))
	elif era == 3:
		for sx in (-0.4, 0.4):
			box(sl["Iron"], (sx, 0.205, 0.2), (0.05, 0.012, 0.4))
	elif era == 4:
		box(sl["Glass"], (0, 0.205, 0.2), (W + 0.01, 0.012, 0.08))
	elif era == 5:
		box(sl["Trim"], (0, 0.205, 0.33), (W + 0.04, 0.02, 0.07))
		box(sl["Trim"], (0, 0.205, 0.08), (W + 0.04, 0.02, 0.07))
	# the panel: two posts, a top rail, the lattice
	pz0, pz1 = TZ - 0.02, H - (0.11 if era == 5 else 0.0)
	for sx in (-1, 1):
		x = sx * (W / 2 - 0.06)
		if era == 1:
			limb(sl[fr], (x, 0, pz0), (x, 0, pz1), 0.038, 0.032, 5)
		else:
			box(sl[fr], (x, 0, (pz0 + pz1) / 2), (0.07, 0.07, pz1 - pz0))
		if era == 5:
			ball(sl["Trim"], (x, 0, pz1 + 0.05), 0.065, 6, 3)
			box(sl["Trim"], (x, 0, pz0 + 0.04), (0.11, 0.11, 0.08))
	box(sl[fr], (0, 0, pz1 - 0.05), (W - 0.1, 0.06, 0.08))
	ix0, ix1 = -W / 2 + 0.1, W / 2 - 0.1
	if era == 1:
		for k in range(5):
			box(sl[lt], (ix0 + (ix1 - ix0) * k / 4, 0, 1.5), (0.03, 0.03, 2.05))
		for k in range(6):
			box(sl[lt], (0, 0.022 * (1 if k % 2 else -1), 0.7 + 0.35 * k), (ix1 - ix0, 0.03, 0.04))
	elif era == 2:
		diag_lattice(sl[lt], ix0, ix1, 0.45, 2.45, 0.36, 0.035, 0.025, 0.0)
	elif era == 3:
		for k in range(4):
			box(sl[lt], (ix0 + (ix1 - ix0) * k / 3, 0, 1.45), (0.04, 0.03, 2.05))
		for k in range(7):
			box(sl[lt], (0, 0.02, 0.6 + 0.3 * k), (ix1 - ix0, 0.03, 0.04))
		for sx in (-1, 1):
			for z in (0.5, 2.4):
				bar(sl["Iron"], (sx * 0.5, 0.0, z - 0.14), (sx * 0.5, 0.045, z), 0.03, 0.03)
	elif era == 4:
		for k in range(5):
			box(sl[lt], (ix0 + (ix1 - ix0) * k / 4, 0, 1.45), (0.014, 0.014, 2.05))
		for k in range(9):
			box(sl[lt], (0, 0.012, 0.5 + 0.22 * k), (ix1 - ix0, 0.014, 0.014))
	else:
		for k in range(5):
			box(sl[lt], (ix0 + (ix1 - ix0) * k / 4, 0, 1.45), (0.025, 0.025, 2.05))
		for k in range(6):
			box(sl[lt], (0, 0.015, 0.6 + 0.35 * k), (ix1 - ix0, 0.025, 0.025))
	# the climbing vine: three wandering stems, leaves in pairs along them, an era's blooms
	LF = ("Leaf", "Leaf2")
	nodes, mids = [], []
	for sx, ph in ((-0.33, 0.0), (0.04, 2.0), (0.38, 4.0)):
		pts = [(sx + 0.17 * math.sin(2.4 * (k / 6) * PI + ph), 0.045, 0.4 + 2.05 * k / 6) for k in range(7)]
		for a, b in zip(pts, pts[1:]):
			limb(sl["Bark"], a, b, 0.013, 0.01, 3)
			mids.append(tuple((Vector(a) + Vector(b)) / 2))
		nodes += pts[1:]
	for i, p in enumerate(nodes + mids):
		for sgn in ((-1, 1) if i < len(nodes) else (1 if i % 2 else -1,)):
			a = (0.35 + 0.5 * rng.random()) * (1 if rng.random() < 0.5 else 1)
			d = Vector((sgn * math.cos(a), 0.05, math.sin(a) + 0.2))
			size = 0.14 if era != 3 else 0.12
			lump(sl[LF[(i + (sgn > 0)) % 2]], Vector(p) + d.normalized() * size * 0.5 + Vector((0, 0.01, 0)), d, size, size * 0.42, 0.2,
				0.45, ref=(0, 1, 0))
	if era == 2:
		for k, p in enumerate(nodes[1::3][:5]):
			flower(sl["Bloom"], sl["Straw"], (p[0] + 0.05, 0.1, p[2] + 0.04), (0, 1, 0.2), 0.045, 5, ref=(0, 0, 1))
	elif era == 3:
		for k, p in enumerate(nodes[2::3][:5]):
			ball(sl["Bloom"], (p[0] + 0.04, 0.07, p[2]), 0.02, 5, 2)
		for p in nodes[::2]:
			lump(sl["Leaf2"], Vector(p) + Vector((0.03, 0.025, 0.05)), (0.2, 0.1, 1), 0.12, 0.05, 0.2, 0.45, ref=(0, 1, 0))
	elif era == 4:
		for k, p in enumerate(nodes[1::4][:4]):
			flower(sl["Bloom"], sl["Glow"], (p[0] + 0.05, 0.1, p[2] + 0.03), (0, 1, 0.1), 0.06, 5, ref=(0, 0, 1))
	else:
		for x in (-0.42, -0.2, 0.0, 0.22, 0.44):
			z0 = pz1 - 0.1
			limb(sl["Bark"], (x, 0.04, z0), (x, 0.06, z0 - 0.07), 0.006, 0.006, 3)
			for j in range(7):
				ball(sl["Bloom"], (x + 0.015 * (j % 2), 0.065, z0 - 0.1 - 0.065 * j), 0.032 - 0.0025 * j, 5, 2)
	return fin("VineTrellis%d" % era, sl)


# ---------------------------------------------------------------- the grape bunch (its top is the origin)
def grape_bunch():
	sl, rng = Slots(), random.Random(9)
	limb(sl["Bark"], (0, 0, 0.03), (0, 0, -0.07), 0.011, 0.009, 4)
	rows = 7
	for k in range(rows):
		t = k / (rows - 1)
		z = -0.09 - 0.34 * t
		rr = 0.055 * (1 - t) ** 0.8 + 0.012
		n = 1 if k == rows - 1 else max(3, round(TAU * rr / 0.05))
		for i in range(n):
			a = TAU * (i + 0.5 * (k % 2)) / n
			x, y = (0, 0) if n == 1 else (rr * math.cos(a), rr * math.sin(a))
			ball(sl["Fruit"], (x, y, z), 0.03, 5, 3)
	for sgn in (-1, 1):
		for j, ang in enumerate((-0.5, 0.0, 0.5)):
			d = Vector((sgn * math.cos(0.5 + ang * 0.7), 0, math.sin(0.5 + ang * 0.7) * 0.6 + 0.1))
			lump(sl["Leaf"] if j == 1 else sl["Leaf2"], Vector((sgn * 0.02, 0, 0.0)) + d.normalized() * 0.06, d, 0.14, 0.05, 0.2, 0.3,
				ref=(0, 1, 0))
	pts = [(-0.03 + (0.03 * (1 - k / 9) + 0.004) * math.cos(0.9 * k), 0.0, 0.03 + (0.03 * (1 - k / 9) + 0.004) * math.sin(0.9 * k) + 0.012 * k)
		for k in range(10)]
	for a, b in zip(pts, pts[1:]):
		limb(sl["Bark"], a, b, 0.004, 0.004, 3)
	return fin("GrapeBunch", sl)


# ---------------------------------------------------------------- potting benches: 2.4 x 0.7, worktop 0.9, back board to 1.9
def seedling(sl, x, y, z, rng):
	for sgn in (-1, 1):
		lump(sl["Leaf"], (x + sgn * 0.025, y, z + 0.04), (sgn, 0.0, 0.8), 0.07, 0.025, 0.3, 0.4, ref=(0, 1, 0))


def potting_bench(era):
	sl, rng = Slots(), random.Random(300 + era)
	F = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Iron", 5: "Trim"}[era]
	T = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Iron", 5: "Stone"}[era]
	X, Yh = 1.2, 0.35
	for sx in (-1, 1):
		for sy in (-1, 1):
			x, y = sx * (X - 0.1), sy * (Yh - 0.07)
			if era == 5:
				lat(sl["Trim"], [(0.0, 0.0), (0.05, 0.03), (0.04, 0.84), (0.0, 0.84)], 6, x, y)
			else:
				box(sl[F], (x, y, 0.42), (0.1, 0.1, 0.84))
		box(sl[F], (sx * (X - 0.1), 0, 0.27), (0.06, 2 * Yh - 0.16, 0.06))
	for sy in (-1, 1):
		box(sl[F], (0, sy * (Yh - 0.07), 0.27), (2 * X - 0.2, 0.06, 0.06))
		box(sl[F], (0, sy * (Yh - 0.07), 0.83), (2 * X - 0.2, 0.05, 0.1))
	box(sl[T], (-0.5, 0, 0.3), (1.2, 0.5, 0.04))  # the lower shelf, left half
	if era <= 3:
		for k in range(4):
			box(sl[T], (0, -0.35 + 0.175 * (k + 0.5), 0.875), (2 * X, 0.165, 0.05))
	else:
		cbox(sl[T], (0, 0, 0.875), (2 * X, 2 * Yh, 0.05), 0.012)
	# the back: two posts, a back board, two shelves
	by = -0.3
	for sx in (-1, 1):
		box(sl[F], (sx * 1.12, by, 1.4), (0.08, 0.08, 1.0))
	if era <= 3:
		for k in range(8):
			box(sl["Wood"], (-1.1 + 2.2 * (k + 0.5) / 8, by - 0.04, 1.4), (0.27, 0.025, 1.0))
	else:
		box(sl[T], (0, by - 0.04, 1.4), (2.3, 0.03, 1.0))
	for z in (1.3, 1.7):
		box(sl[T], (0, by + 0.12, z), (2.3, 0.24, 0.04))
		if era == 2:
			box(sl["Trim"], (0, by + 0.25, z), (2.3, 0.025, 0.08))
		elif era == 5:
			box(sl["Trim"], (0, by + 0.25, z), (2.3, 0.02, 0.05))
	if era == 3:
		for sx in (-0.9, 0.9):
			for z in (1.3, 1.7):
				bar(sl["Iron"], (sx, by + 0.02, z - 0.28), (sx, by + 0.2, z - 0.03), 0.03, 0.03)
			bar(sl["Iron"], (sx, -0.3, 0.83), (sx, -0.1, 0.83), 0.03, 0.03)
	elif era == 4:
		box(sl["Glow"], (0, by + 0.14, 1.66), (2.1, 0.04, 0.02))
	elif era == 5:
		for sx in (-0.9, 0.9):
			for z in (1.3, 1.7):
				bar(sl["Trim"], (sx, by + 0.02, z - 0.2), (sx, by + 0.2, z - 0.03), 0.03, 0.03)
	# seed trays with seedlings
	for tx, ty in ((-0.7, 0.02), (-0.15, 0.06)):
		box(sl["Pot"], (tx, ty, 0.925), (0.5, 0.3, 0.05))
		box(sl["Soil"], (tx, ty, 0.945), (0.46, 0.26, 0.03))
		for i in range(2):
			for j in range(2):
				seedling(sl, tx - 0.12 + 0.24 * i, ty - 0.06 + 0.12 * j, 0.96, rng)
	box(sl["Pot"], (-0.5, by + 0.12, 1.34), (0.5, 0.2, 0.04))
	box(sl["Soil"], (-0.5, by + 0.12, 1.36), (0.46, 0.17, 0.02))
	for i in range(3):
		seedling(sl, -0.65 + 0.15 * i, by + 0.12, 1.37, rng)
	# a stack of clay pots, a trowel, gloves
	for k in range(3):
		z = 0.9 + 0.06 * k
		lat(sl["Pot"], [(0.0, z), (0.065, z), (0.1, z + 0.17), (0.105, z + 0.18)], 8, 0.55, 0.06)
	bar(sl["Wood"], (0.95, -0.12, 0.93), (0.95, 0.02, 0.93), 0.03, 0.03)
	limb(sl["Iron"], (0.95, 0.02, 0.93), (0.95, 0.1, 0.93), 0.008, 0.008, 4)
	lump(sl["Iron"], (0.95, 0.2, 0.925), (0, 1, 0), 0.15, 0.04, 0.15, 0.4)
	for k, (gx, gy) in enumerate(((0.8, 0.14), (0.74, 0.0))):
		lump(sl["Sack"], (gx, gy, 0.915), (0.2 * (1 if k else -1), 1, 0), 0.2, 0.05, 0.35, 0.4)
	# a sack of soil on the floor under the bench's right half
	sack(sl["Sack"], 0.6, 0.0, 0.0, 0.2, 0.5)
	lat(sl["Soil"], [(0.14, 0.52), (0.1, 0.57), (0.0, 0.58)], 8, 0.6, 0.0)
	return fin("PottingBench%d" % era, sl)


# ---------------------------------------------------------------- tool stands: 1.5 wide, 0.6 deep, 2.0 tall
def hung_tools(sl, hd, ht, era):
	# a spade, a rake, a hoe and a fork hung by their handles from the rail (z 1.8) on the front side
	hz, y = 1.88, 0.09
	for kind, x in (("spade", -0.5), ("rake", -0.17), ("hoe", 0.17), ("fork", 0.5)):
		limb(sl[hd], (x, y, hz), (x, y, 0.72), 0.017, 0.016, 5)
		h = sl[ht]
		z = 0.72
		if kind == "spade":
			prism(h, [(x - 0.1, z), (x + 0.1, z), (x + 0.085, z - 0.22), (x, z - 0.3), (x - 0.085, z - 0.22)], y - 0.008, y + 0.008)
			box(sl[hd], (x, y, hz + 0.03), (0.2, 0.025, 0.03))
		elif kind == "rake":
			box(h, (x, y, z - 0.01), (0.42, 0.025, 0.03))
			for k in range(5):
				box(h, (x - 0.17 + 0.085 * k, y, z - 0.07), (0.012, 0.012, 0.1))
		elif kind == "hoe":
			bar(h, (x, y, z), (x + 0.02, y + 0.02, z - 0.08), 0.02, 0.02)
			prism(h, [(x - 0.1, z - 0.08), (x + 0.12, z - 0.08), (x + 0.1, z - 0.2), (x - 0.08, z - 0.2)], y + 0.012, y + 0.028)
		else:
			box(h, (x, y, z - 0.01), (0.2, 0.025, 0.03))
			for k in range(4):
				box(h, (x - 0.085 + 0.057 * k, y, z - 0.12), (0.014, 0.014, 0.22))
		if era == 3:
			box(sl["Iron"], (x, y + 0.05, 1.82), (0.02, 0.1, 0.02))
		elif era == 5:
			box(sl["Trim"], (x, y + 0.05, 1.82), (0.02, 0.1, 0.02))


def garden_tools(era):
	sl, rng = Slots(), random.Random(400 + era)
	ft = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Iron", 5: "Stone"}[era]
	hd = {1: "Wood", 2: "Wood", 3: "Wood", 4: "Trim", 5: "Trim"}[era]
	ht = {1: "Iron", 2: "Iron", 3: "Iron", 4: "Trim", 5: "Trim"}[era]
	for sx in (-1, 1):
		x = sx * 0.7
		if era == 1:
			for sy in (-1, 1):
				limb(sl[ft], (x, sy * 0.25, 0.0), (x, 0.0, 1.95), 0.045, 0.04, 5)
		elif era == 5:
			lat(sl["Stone"], [(0.0, 0.0), (0.11, 0.0), (0.11, 0.1), (0.07, 0.14), (0.065, 1.8), (0.09, 1.85), (0.0, 1.9)], 8, x, 0)
			ball(sl["Trim"], (x, 0, 1.98), 0.06, 6, 3)
		else:
			box(sl[ft], (x, 0, 1.0), (0.08, 0.08, 2.0))
			box(sl[ft], (x, 0, 0.04), (0.08, 0.56, 0.08))
	rail = {1: "Wood", 2: "Trim", 3: "Wood", 4: "Iron", 5: "Trim"}[era]
	box(sl[rail], (0, 0, 1.8), (1.5, 0.07, 0.07))
	box(sl[ft], (0, 0, 0.4), (1.4, 0.05, 0.05))
	if era == 2:
		box(sl["Trim"], (0, 0.04, 1.93), (1.5, 0.02, 0.08))
	hung_tools(sl, hd, ht, era)
	wc = "Trim" if era >= 4 else "Iron"
	# a watering can (0.3 m) and a basket (0.4 m) at the foot
	lat(sl[wc], [(0.0, 0.0), (0.13, 0.0), (0.14, 0.02), (0.14, 0.24), (0.1, 0.27), (0.0, 0.27)], 10, -0.4, 0.1)
	limb(sl[wc], (-0.4 + 0.12, 0.1, 0.1), (-0.4 + 0.3, 0.1, 0.28), 0.02, 0.012, 5)
	lat(sl[wc], [(0.0, 0.29), (0.035, 0.28), (0.04, 0.3), (0.0, 0.31)], 6, -0.4 + 0.31, 0.1)
	limb(sl[wc], (-0.4 - 0.13, 0.1, 0.25), (-0.4 - 0.2, 0.1, 0.17), 0.012, 0.012, 4)
	limb(sl[wc], (-0.4 - 0.2, 0.1, 0.17), (-0.4 - 0.13, 0.1, 0.05), 0.012, 0.012, 4)
	bx, by = 0.4, 0.1
	lat(sl["Straw"], [(0.0, 0.0), (0.14, 0.0), (0.19, 0.04), (0.22, 0.2), (0.2, 0.2), (0.17, 0.07), (0.0, 0.07)], 10, bx, by)
	arch_band(sl["Straw"], bx, 0.2, 0.18, 0.205, by - 0.015, by + 0.015, 0.0, PI, 6)
	for k in range(3):
		a = TAU * k / 3
		ball(sl["Fruit"], (bx + 0.07 * math.cos(a), by + 0.07 * math.sin(a), 0.15), 0.055, 6, 3)
	return fin("GardenTools%d" % era, sl)


# ---------------------------------------------------------------- the era-1 tool shed: 3.6 wide, 3.0 deep, 2.4 to the eaves
def garden_shed1():
	sl, rng = Slots(), random.Random(5)
	hx, hy, ez, rz = 1.8, 1.5, 2.4, 4.0
	for x, y in ((-hx, -hy), (hx, -hy), (-hx, hy), (hx, hy), (-hx, 0), (hx, 0)):
		box(sl["Stone"], (x, y, 0.07), (0.45, 0.45, 0.14), rng.random())
	z0 = 0.14
	for sy in (-1, 1):
		for sx in (-1, 1):
			box(sl["Wood"], (sx * hx, sy * hy, (z0 + ez) / 2), (0.14, 0.14, ez - z0))
	for sx in (-1, 1):
		box(sl["Wood"], (sx * hx, 0, (z0 + ez) / 2), (0.12, 0.12, ez - z0))
		box(sl["Wood"], (sx * hx, 0, z0 + 0.05), (0.12, 2 * hy, 0.1))
		box(sl["Wood"], (sx * hx, 0, ez + 0.05), (0.14, 2 * hy + 0.2, 0.12))
		box(sl["Wood"], (sx * 0.6, hy, (z0 + 2.2) / 2), (0.1, 0.12, 2.2 - z0))
	box(sl["Wood"], (0, -hy, z0 + 0.05), (2 * hx, 0.12, 0.1))
	box(sl["Wood"], (0, hy, ez + 0.05), (2 * hx + 0.2, 0.12, 0.12))
	box(sl["Wood"], (0, -hy, ez + 0.05), (2 * hx + 0.2, 0.12, 0.12))
	box(sl["Wood"], (0, hy, 2.2), (1.2, 0.12, 0.1))
	# back wall: planks
	for k in range(9):
		box(sl["Wood"], (-hx + 0.2 + (2 * hx - 0.4) * (k + 0.5) / 9, -hy - 0.01, (z0 + ez) / 2 + 0.05), (0.38, 0.05, ez - z0 - 0.2))
	# front wall either side of the door (an opening 1.1 m wide, 2.1 m high): planks, and the lintel run
	for sx in (-1, 1):
		for k in range(3):
			box(sl["Wood"], (sx * (0.7 + 0.42 * k + 0.2), hy + 0.01, (z0 + 2.3) / 2), (0.4, 0.05, 2.3 - z0))
	for k in range(3):
		box(sl["Wood"], (-0.45 + 0.45 * k, hy + 0.01, 2.3), (0.44, 0.05, 0.2))
	for pts in (((-hx, ez), (hx, ez), (0, rz)),):
		for y in (hy, -hy):
			prism(sl["Wood"], list(pts), y - 0.03, y + 0.03)
	for sx in (-1, 1):
		bar(sl["Wood"], (sx * 0.3, hy + 0.05, ez + 0.05), (sx * 1.15, hy + 0.05, ez + 0.05), 0.07, 0.04)
	box(sl["Wood"], (0, hy + 0.06, ez + 0.65), (0.1, 0.05, 1.2))
	# wattle side walls: woven rods round upright stakes (a window gap on the -X wall)
	for sx in (-1, 1):
		for k in range(5):
			box(sl["Bark"], (sx * hx, -1.2 + 0.6 * k, (z0 + ez) / 2), (0.05, 0.05, ez - z0 - 0.15))
		for k in range(7):
			z = 0.4 + 0.3 * k
			offs = 0.032 * (1 if k % 2 else -1)
			if sx < 0 and 1.2 < z < 1.9:
				box(sl["Bark"], (sx * hx + offs, 1.0, z), (0.05, 0.9, 0.06))
				box(sl["Bark"], (sx * hx + offs, -1.15, z), (0.05, 0.5, 0.06))
			else:
				box(sl["Bark"], (sx * hx + offs, 0, z), (0.05, 2 * hy - 0.2, 0.06))
	wy = -0.45
	for z in (1.2, 1.9):
		box(sl["Wood"], (-hx, wy, z), (0.09, 0.62, 0.06))
	for y in (wy - 0.28, wy + 0.28):
		box(sl["Wood"], (-hx, y, 1.55), (0.09, 0.06, 0.7))
	# a plank shutter hung open
	box(sl["Wood"], (-hx - 0.16, wy - 0.45, 1.55), (0.06, 0.3, 0.66), 0.5)
	# the door leaf hung open 80 degrees on its +X hinge, outwards
	hing = Vector((0.55, hy + 0.1, 0))
	dr = Vector((-math.cos(math.radians(80)), math.sin(math.radians(80)), 0))
	ang = math.atan2(dr.y, dr.x)
	for k in range(4):
		c = hing + dr * (0.14 + 0.27 * k)
		box(sl["Wood"], (c.x, c.y, 1.05), (0.26, 0.04, 2.05), ang)
	for z in (0.4, 1.7):
		c = hing + dr * 0.55 + Vector((0, 0, 0)) + Vector((-dr.y, dr.x, 0)) * 0.03
		box(sl["Wood"], (c.x, c.y, z), (1.05, 0.03, 0.12), ang)
		box(sl["Iron"], (hing.x + dr.x * 0.15, hing.y + dr.y * 0.15, z), (0.3, 0.04, 0.05), ang)
	# the deep thatched gable roof in layered courses, with a ridge roll
	for sx in (-1, 1):
		for k, (dz, t) in enumerate(((0.0, 0.3), (0.49, 0.26), (0.98, 0.22))):
			a = (sx * (hx + 0.35 - 0.45 * k), 0, ez - 0.2 + dz)
			b = (0, 0, rz - 0.15)
			bar(sl["Straw"], a, b, 2 * hy + 0.5 - 0.1 * k, t)
	rng2 = G.lathe(sl["Straw"], [(0.0, -hy - 0.3), (0.2, -hy - 0.3), (0.2, hy + 0.3), (0.0, hy + 0.3)], 7)
	G.xform(sl["Straw"], rng2, lambda q: (q[0], q[2], rz - 0.05 + q[1]))
	# tools leaning by the door (right of it): a spade and a rake
	for x, kind in ((1.15, "spade"), (1.45, "rake")):
		limb(sl["Wood"], (x, hy + 0.3, 0.05), (x, hy + 0.1, 1.55), 0.02, 0.018, 4)
		if kind == "spade":
			prism(sl["Iron"], [(x - 0.1, 0.05), (x + 0.1, 0.05), (x + 0.085, 0.27), (x, 0.35), (x - 0.085, 0.27)], hy + 0.29, hy + 0.31)
		else:
			box(sl["Iron"], (x, hy + 0.3, 0.07), (0.4, 0.03, 0.04))
			for k in range(5):
				box(sl["Iron"], (x - 0.16 + 0.08 * k, hy + 0.3, 0.02), (0.012, 0.03, 0.08))
	return fin("GardenShed1", sl)


# ---------------------------------------------------------------- a grape vine mat lying on a pergola: 2.2 x 2.6 x 0.35 m
def vine_canopy():
	sl, rng = Slots(), random.Random(77)
	HX, HY = 1.1, 1.3

	def thick(x, y):
		return max(0.0, 1 - (abs(x) / HX) ** 2 * 0.55 - (abs(y) / HY) ** 2 * 0.55)
	# wandering woody stems along Y
	stems = []
	for sx, ph in ((-0.8, 0.0), (-0.4, 1.7), (0.0, 3.1), (0.4, 4.4), (0.8, 5.5)):
		pts = []
		for k in range(6):
			y = -1.2 + 2.4 * k / 5
			x = sx + 0.11 * math.sin(2.1 * k / 5 * PI + ph)
			pts.append((x, y, 0.04 + 0.08 * thick(x, y) + 0.012 * math.sin(k + ph)))
		for a, b in zip(pts, pts[1:]):
			limb(sl["Wood"], a, b, 0.014, 0.011, 3)
		stems.append(pts)
	# a few cross shoots
	for pts in stems[::2]:
		a = Vector(pts[2])
		b = a + Vector((0.3 * (1 if pts[2][0] < 0 else -1), 0.12, 0.03))
		limb(sl["Wood"], a, b, 0.009, 0.007, 3)
		stems.append([tuple(a), tuple(b)])
	for pts, k in ((stems[0], 3), (stems[2], 1), (stems[4], 3)):
		c = Vector(pts[k])
		for j in range(4):
			a0, a1 = 1.3 * j, 1.3 * (j + 1)
			r0, r1 = 0.05 * (1 - j / 4), 0.05 * (1 - (j + 1) / 4)
			limb(sl["Wood"], c + Vector((r0 * math.cos(a0), r0 * math.sin(a0) * 0.3, r0 * math.sin(a0) + 0.02)),
				c + Vector((r1 * math.cos(a1), r1 * math.sin(a1) * 0.3, r1 * math.sin(a1) + 0.02)), 0.004, 0.004, 3)
	n = 0
	for pts in stems:
		for a, b in zip(pts, pts[1:]):
			for u in (0.2, 0.5, 0.8):
				p = Vector(a) + (Vector(b) - Vector(a)) * u
				th = thick(p.x, p.y)
				if rng.random() < 0.3 and th < 0.5:
					continue
				for layer in range(1 + (th > 0.6)):
					ang = rng.random() * TAU
					d = Vector((math.cos(ang), math.sin(ang), 0.1 + 0.2 * rng.random()))
					sz = 0.17 + 0.07 * rng.random()
					q = p + Vector((0, 0, 0.04 + 0.1 * th * (layer + rng.random())))
					lump(sl["Leaf" if (n + layer) % 3 else "Leaf2"], q + d.normalized() * sz * 0.4, d, sz, sz * 0.5, 0.15, 0.4)
					n += 1
	return fin("VineCanopy", sl)


# ---------------------------------------------------------------- the herb rack: a 1.2 m pole, five bundles tied under it
def herb_rack():
	sl, rng = Slots(), random.Random(88)
	limb(sl["Wood"], (-0.6, 0, 0), (0.6, 0, 0), 0.02, 0.02, 6)
	for sx in (-1, 1):
		ball(sl["Wood"], (sx * 0.61, 0, 0), 0.03, 6, 3)
	kinds = ("Leaf", "Bloom", "Straw", "Leaf", "Bloom")
	for i, kd in enumerate(kinds):
		x = -0.48 + 0.24 * i
		for j in range(8):
			a = TAU * j / 8 + i
			rr = 0.035 if j else 0.0
			d = Vector((0.12 * math.cos(a), 0.12 * math.sin(a), -1))
			base = Vector((x + rr * math.cos(a) * 0.5, rr * math.sin(a) * 0.5, -0.045))
			w = 0.02 if kd == "Bloom" else 0.04
			L = 0.3 + 0.03 * rng.random()
			lump(sl[kd], base, d, L, w, 0.35, 0.05, spin=j * 0.8)
			if kd == "Bloom":
				lump(sl["Leaf"], base, d, 0.1, 0.012, 0.5, 0.05)
		limb(sl["Straw"], (x, 0, 0.0), (x, 0, -0.045), 0.012, 0.01, 4)
		lat(sl["Straw"], [(0.04, -0.07), (0.052, -0.063), (0.052, -0.055), (0.04, -0.05)], 6, x, 0, loop=True)
	return fin("HerbRack", sl)


# ---------------------------------------------------------------- the water chutes (WaterChute3-5)
# Frame (metres here, studs after `fin`): the origin is the foot of the tower wall on the chute's middle line at floor
# level, the wall is the plane y = 0 (Blender y = Roblox -Z: the chute runs out along Blender +Y = Roblox -Z), Z up.
# Real sizes: the spout mouth 4.09 m up (4.5 module units), a 0.6 m pipe out of the wall; the flume 1.3 m across (1.0 m
# inside), 0.4 m deep, 2.0 m long from y 0.5 to 2.5, its floor falling from 2.95 m to 1.55 m (3.3 -> 1.75 module units
# (module units 3.3 -> 1.75 times 2.6 = 8.6 -> 4.5 studs = 3.0 -> 1.6 m); a pier under its foot end, a corbel or brackets
# under the head. The water ribbon runs from the spout's mouth, arcs onto the flume floor and pours off the lip.
SZ = 4.09
HEAD, FOOT = (0.5, 2.95), (2.5, 1.55)
SLOPE = (FOOT[1] - HEAD[1]) / (FOOT[0] - HEAD[0])
TH = math.atan(-SLOPE)
NY, NZ = math.sin(TH), math.cos(TH)  # the flume floor's normal in (y, z)


def floor_z(y):
	return HEAD[1] + SLOPE * (y - HEAD[0])


def fp(y, u, v):
	# a point of the flume: along y, `u` across, `v` above the floor's top face
	return (u, y + NY * v, floor_z(y) + NZ * v)


def fl_sec(y, prof):
	return [fp(y, u, v) for u, v in prof]


def lat_y(m, prof, sides, x, z, **kw):
	# a lathe round a horizontal axis along +Y: prof is (radius, y)
	rng = G.lathe(m, prof, sides, **kw)
	G.xform(m, rng, lambda q: (x + q[0], q[2], z + q[1]))


def rivet(m, p, d, r=0.03):
	rng = G.lathe(m, [(r, 0.0), (r * 0.6, r * 0.5), (0.0, r * 0.7)], 4)
	p, d = Vector(p), Vector(d)
	u = Vector((0, 0, 1)).cross(d)
	u = u.normalized() if u.length > 1e-6 else Vector((1, 0, 0))
	v = d.cross(u)
	G.xform(m, rng, lambda q: tuple(p + u * q[0] + v * q[1] + d * q[2]))


def prism_yz(m, outline, x0, x1):
	# an outline of (y, z) points in the side plane, from x0 to x1 across
	k = len(outline)
	i = m.add([(x0, y, z) for y, z in outline] + [(x1, y, z) for y, z in outline])
	m.f.append(tuple(range(i, i + k)))
	m.f.append(tuple(range(i + 2 * k - 1, i + k - 1, -1)))
	for j in range(k):
		j2 = (j + 1) % k
		m.f.append((i + j, i + j2, i + k + j2, i + k + j))


def u_prof(hw, wall, floor, top, bevel=0.0):
	# a U ring (outside, then inside), `hw` the half width outside
	b = bevel
	return [(-hw, top), (-hw, -floor + b), (-hw + b, -floor), (hw - b, -floor), (hw, -floor + b), (hw, top),
		(hw - wall, top), (hw - wall, 0.0), (-hw + wall, 0.0), (-hw + wall, top)]


def water(m, pts):
	# pts: (y, z, width, thickness) along the flow; a ribbon the game paints as water
	secs = []
	for k, (y, z, w, t) in enumerate(pts):
		a, b = pts[max(k - 1, 0)], pts[min(k + 1, len(pts) - 1)]
		ty, tz = b[0] - a[0], b[1] - a[1]
		n = math.hypot(ty, tz)
		ty, tz = ty / n, tz / n
		ny, nz = -tz, ty
		hy, hz = ny * t / 2, nz * t / 2
		secs.append([(-w / 2, y - hy, z - hz), (w / 2, y - hy, z - hz), (w / 2, y + hy, z + hz), (-w / 2, y + hy, z + hz)])
	G.sweep(m, secs)


def water_path(lip_y, lip_z):
	pts = []
	for k in range(6):  # the arc out of the spout's mouth onto the flume floor
		s = k / 5
		pts.append((0.62 + 0.42 * s, SZ - (SZ - (floor_z(1.04) + NZ * 0.07)) * s * s, 0.2 + 0.5 * s, 0.18 - 0.08 * s))
	for y in (1.3, 1.6, 1.9, 2.2, 2.5):
		pts.append((y + NY * 0.07, floor_z(y) + NZ * 0.07, 0.8, 0.1))
	pts.append((lip_y, lip_z, 0.8, 0.07))
	for k in range(1, 6):  # the sheet pouring off the lip into the basin (down to z 0.9)
		s = k / 5
		pts.append((lip_y + 0.5 * s, lip_z - 0.3 * s - (lip_z - 0.3 - 0.9) * s * s, 0.8, 0.06 - 0.02 * s))
	return pts


def chute_common(sl, wslot="Water"):
	lip_y, lip_z = 2.64, floor_z(2.5) - 0.1 + 0.05
	water(sl[wslot], water_path(lip_y, lip_z))


def water_chute(era):
	sl = Slots()
	chute_common(sl)
	lipd = (0.0, 0.14, -0.1)  # the drip lip: the floor bent down past the end
	if era == 3:
		fl, pr = sl["Stone"], u_prof(0.65, 0.15, 0.12, 0.32)
		n = 5
		for k in range(n):
			y0, y1 = 0.5 + 2.0 * k / n + 0.01, 0.5 + 2.0 * (k + 1) / n - 0.01
			G.sweep(fl, [fl_sec(y0, pr), fl_sec(y1, pr)])
		for y in (0.62, 1.5, 2.38):
			bp = [(-0.675, 0.32), (-0.675, -0.145), (0.675, -0.145), (0.675, 0.32), (0.65, 0.32), (0.65, -0.12), (-0.65, -0.12), (-0.65, 0.32)]
			G.sweep(sl["Iron"], [fl_sec(y, bp), fl_sec(y + 0.07, bp)])
		a = Vector(fp(2.5, 0, -0.04))
		G.bar(fl, tuple(a), tuple(a + Vector(lipd)), 1.0, 0.06)
		# the pier under the foot end: four dressed courses; a corbel of two steps under the head
		for k, (w, d) in enumerate(((0.86, 0.56), (0.78, 0.5), (0.8, 0.52), (0.74, 0.5))):
			G.box(fl, (0.02 * (k % 2), 2.0, 0.22 + 0.44 * k), (w, d, 0.43), 0.04 * k)
		prism_yz(fl, [(0.0, 2.15), (0.0, 2.8), (0.6, 2.8), (0.6, 2.62), (0.4, 2.62), (0.4, 2.4), (0.2, 2.4), (0.2, 2.15)], -0.35, 0.35)
		# the iron spout: a plate with four studs, the pipe with a lip ring, a brace under it
		ir = sl["Iron"]
		G.cbox(ir, (0, 0.04, SZ), (0.5, 0.08, 0.5), 0.03)
		lat_y(ir, [(0.19, 0.08), (0.19, 0.11), (0.13, 0.15), (0.13, 0.5), (0.175, 0.53), (0.175, 0.62), (0.1, 0.62), (0.1, 0.5)], 8, 0, SZ)
		for sx in (-1, 1):
			for sz in (-1, 1):
				rivet(ir, (sx * 0.2, 0.08, SZ + sz * 0.2), (0, 1, 0))
		G.bar(ir, (0, 0.06, SZ - 0.36), (0, 0.5, SZ - 0.14), 0.1, 0.05)
	elif era == 4:
		fl, pr = sl["Steel"], u_prof(0.65, 0.06, 0.06, 0.34)
		G.sweep(fl, [fl_sec(0.5, pr), fl_sec(2.5, pr)])
		a = Vector(fp(2.5, 0, -0.03))
		G.bar(fl, tuple(a), tuple(a + Vector(lipd)), 1.18, 0.05)
		for sx in (-1, 1):  # the brass rolled rim
			G.sweep(sl["Brass"], [fl_sec(0.5, [(sx * 0.57, 0.34), (sx * 0.69, 0.34), (sx * 0.69, 0.42), (sx * 0.57, 0.42)]),
				fl_sec(2.5, [(sx * 0.57, 0.34), (sx * 0.69, 0.34), (sx * 0.69, 0.42), (sx * 0.57, 0.42)])])
			for y in (0.75, 1.05, 1.35, 1.65, 1.95, 2.25):
				rivet(sl["Brass"], fp(y, sx * 0.65, 0.18), (sx, 0, 0))
		bp = [(-0.69, 0.34), (-0.69, -0.1), (0.69, -0.1), (0.69, 0.34), (0.65, 0.34), (0.65, -0.06), (-0.65, -0.06), (-0.65, 0.34)]
		for y in (0.9, 1.5, 2.1):
			G.sweep(sl["Iron"], [fl_sec(y, bp), fl_sec(y + 0.07, bp)])
		ir = sl["Iron"]
		for sx in (-1, 1):  # iron legs under the foot end, crossed, a saddle on top; a bracket out of the wall at the head
			G.bar(ir, (sx * 0.58, 1.8, 0.0), (sx * 0.5, 2.05, 1.72), 0.09, 0.09)
			G.cbox(ir, (sx * 0.58, 1.8, 0.02), (0.22, 0.22, 0.04), 0.01)
			G.bar(ir, (sx * 0.4, 0.02, 1.9), (sx * 0.4, 0.5, 2.78), 0.08, 0.08)
			G.bar(ir, (sx * 0.4, 0.02, 2.78), (sx * 0.4, 0.55, 2.78), 0.08, 0.08)
		G.bar(ir, (-0.55, 1.93, 0.4), (0.55, 1.95, 1.3), 0.06, 0.06)
		G.bar(ir, (0.55, 1.93, 0.4), (-0.55, 1.95, 1.3), 0.06, 0.06)
		G.cbox(ir, (0, 2.0, 1.76), (1.2, 0.32, 0.07), 0.02)
		# the copper spout: flange with four brass bolts, pipe, brass collars, a bell mouth, a valve with a wheel
		cu, br = sl["Copper"], sl["Brass"]
		lat_y(cu, [(0.3, 0.0), (0.3, 0.07), (0.2, 0.1), (0.14, 0.11)], 8, 0, SZ)
		lat_y(cu, [(0.14, 0.1), (0.12, 0.14), (0.12, 0.52), (0.19, 0.6), (0.2, 0.64), (0.16, 0.64), (0.1, 0.5)], 8, 0, SZ)
		for y in (0.2, 0.46):
			lat_y(br, [(0.12, y), (0.155, y), (0.155, y + 0.05), (0.12, y + 0.05)], 8, 0, SZ, loop=True)
		for sx in (-1, 1):
			for sz in (-1, 1):
				rivet(br, (sx * 0.2, 0.07, SZ + sz * 0.2), (0, 1, 0), 0.035)
		G.lat(br, [(0.0, SZ + 0.1), (0.09, SZ + 0.11), (0.09, SZ + 0.2), (0.04, SZ + 0.24), (0.04, SZ + 0.33)], 8, 0, 0.33)
		ring(br, 0.2, 0.022, SZ + 0.35, 8, 0, 0.33)
		G.bar(br, (-0.2, 0.33, SZ + 0.35), (0.2, 0.33, SZ + 0.35), 0.035, 0.035)
		G.bar(br, (0, 0.13, SZ + 0.35), (0, 0.53, SZ + 0.35), 0.035, 0.035)
	else:
		fl, pr = sl["Marble"], [(-0.65, 0.3), (-0.65, 0.0), (-0.5, -0.14), (0.5, -0.14), (0.65, 0.0), (0.65, 0.3), (0.49, 0.3), (0.49, 0.02),
			(-0.49, 0.02), (-0.49, 0.3)]
		G.sweep(fl, [fl_sec(0.5, pr), fl_sec(2.5, pr)])
		a = Vector(fp(2.5, 0, -0.06))
		G.bar(fl, tuple(a), tuple(a + Vector(lipd)), 1.0, 0.06)
		go = sl["Gold"]
		for sx in (-1, 1):  # gold rim edges
			rp = [(sx * 0.46, 0.3), (sx * 0.69, 0.3), (sx * 0.69, 0.37), (sx * 0.46, 0.37)]
			G.sweep(go, [fl_sec(0.5, rp), fl_sec(2.5, rp)])
		bp = [(-0.68, 0.3), (-0.68, 0.0), (-0.52, -0.17), (0.52, -0.17), (0.68, 0.0), (0.68, 0.3), (0.65, 0.3), (0.65, 0.0), (0.5, -0.14),
			(-0.5, -0.14), (-0.65, 0.0), (-0.65, 0.3)]
		for y in (0.62, 1.5, 2.38):
			G.sweep(go, [fl_sec(y, bp), fl_sec(y + 0.06, bp)])
		# a marble baluster under the foot end with a gold collar and saddle; a three-step corbel with a gold cap under the head
		G.lat(fl, [(0.0, 0.0), (0.3, 0.0), (0.3, 0.1), (0.2, 0.16), (0.16, 0.45), (0.2, 0.95), (0.16, 1.3), (0.28, 1.5), (0.3, 1.62),
			(0.3, 1.74), (0.0, 1.74)], 8, 0, 2.0)
		G.lat(go, [(0.2, 1.2), (0.24, 1.24), (0.24, 1.3), (0.2, 1.34)], 8, 0, 2.0, loop=True)
		G.cbox(go, (0, 2.0, 1.78), (0.9, 0.46, 0.08), 0.02)
		prism_yz(fl, [(0.0, 2.1), (0.0, 2.78), (0.62, 2.78), (0.62, 2.66), (0.46, 2.66), (0.46, 2.5), (0.3, 2.5), (0.3, 2.32), (0.14, 2.32),
			(0.14, 2.1)], -0.35, 0.35)
		G.box(go, (0, 0.31, 2.8), (0.76, 0.62, 0.04))
		# the spout: a marble plaque with a gold scallop crest, a gold rosette, a fluted gold pipe with a flared lip
		G.cbox(fl, (0, 0.05, SZ + 0.1), (0.8, 0.1, 1.0), 0.05)
		lat_y(go, [(0.32, 0.1, 0.04), (0.28, 0.14), (0.17, 0.16)], 12, 0, SZ)
		lat_y(go, [(0.15, 0.16), (0.12, 0.2), (0.12, 0.5), (0.16, 0.54), (0.22, 0.6), (0.22, 0.64), (0.14, 0.64), (0.1, 0.5)], 10, 0, SZ)
		for y in (0.26, 0.42):
			lat_y(go, [(0.12, y), (0.15, y), (0.15, y + 0.04), (0.12, y + 0.04)], 10, 0, SZ, loop=True)
		cz, shell = SZ + 0.32, []
		for k in range(21):
			a2 = PI * k / 20
			r2 = 0.3 + (0.035 if k % 2 else 0.0)
			shell.append((r2 * math.cos(a2), cz + r2 * math.sin(a2)))
		prism(go, shell, 0.1, 0.18)
	return fin("WaterChute%d" % era, sl)


PIECES = [("FruitTree%d" % e, (lambda e=e: [fruit_tree1, fruit_tree2, fruit_tree3, fruit_tree4, fruit_tree5][e - 1]())) for e in (1, 2, 3, 4, 5)] \
	+ [("PotGroup%d" % e, (lambda e=e: pot_group(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("BushPot%d" % e, (lambda e=e: bush_pot(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("VineTrellis%d" % e, (lambda e=e: vine_trellis(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("GrapeBunch", grape_bunch)] \
	+ [("PottingBench%d" % e, (lambda e=e: potting_bench(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("GardenTools%d" % e, (lambda e=e: garden_tools(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("WaterChute%d" % e, (lambda e=e: water_chute(e))) for e in (3, 4, 5)] \
	+ [("GardenShed1", garden_shed1), ("VineCanopy", vine_canopy), ("HerbRack", herb_rack)]

ONLY = os.environ.get("GARDEN_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]


def report():
	import json
	with open(G.OUT + "pieces.json") as fh:
		rep = json.load(fh)
	lines = []
	for name, _ in PIECES:
		v = rep[name]
		lo, hi = [1e9] * 3, [-1e9] * 3
		for o in v["objects"].values():
			for i in range(3):
				lo[i] = min(lo[i], o["centre_studs_xyz"][i] - o["size_studs_xyz"][i] / 2)
				hi[i] = max(hi[i], o["centre_studs_xyz"][i] + o["size_studs_xyz"][i] / 2)
		print("[garden] %s: %d triangles, size m (x, y up, z) = %.2f x %.2f x %.2f" % (name, v["triangles"], (hi[0] - lo[0]) / S,
			(hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	if ONLY:  # a filtered build keeps the full garden_rows.txt and prints its own rows
		print("[garden] rows:\n" + "\n".join(lines))
		return
	with open(G.OUT + "garden_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (-1, 0, 0.2), "right": (1, 0, 0.2)}
	G.build(PIECES, views={"WaterChute%d" % e: TURN for e in (3, 4, 5)}, merge=True)
	report()
