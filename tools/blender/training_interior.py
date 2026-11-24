# The Training Hall's training ground (area TrainingL1), redone inside and out for each era (the owner, 2026-11-24: every
# piece at real size and crafted for its era). Ten kinds, one of each an era: StrengthRig, AgilityRig, RestStation,
# GearStand, TrainDummy, ArcheryButt, PunchBag, HallRack, Bleacher, GearShed. Eras: 1 rustic timber and straw, 2 painted
# cottage (cream paint, pink trim), 3 brick and stone with iron, 4 slime tech (steel, brass, copper, glowing goo), 5 white
# marble and gold (blue glass). Made the way tools/blender/breeding_interior.py made the Breeding House's set: through
# granary_pieces.build, one object a material slot `{Piece}_{Slot}` (the game paints it by slot name).
# Builders work in METRES (a player is 5 studs = 1.75 m, 1 m = 2.86 studs); `fin` turns them into studs (1 Blender unit =
# 1 stud, Z up, the front on +Y = Roblox -Z, every foot's middle at the origin).
# New slots beyond the breeding set: Leather (dark brown), Canvas (undyed linen), Red and White (a target's rings),
# Rubber (near-black tyres).
# Run: tools/blender/training_interior.ps1 (TRAINING_ONLY=Name,Name builds only those). Out: art/models/granary/blender/
# (+ training_rows.txt: the Config.LibraryKit rows).
import math
import os
import random
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
from granary_pieces import M, cbox, box, lat, ball, bar, arch_band, prism, arc  # noqa: E402
from mathutils import Vector  # noqa: E402

PI = math.pi
TAU = 2 * PI
S = 2.86
for k, v in {"Wood": (0.62, 0.42, 0.24), "Trim": (0.95, 0.6, 0.7), "Straw": (0.9, 0.78, 0.4), "Brass": (0.78, 0.62, 0.28),
		"Water": (0.36, 0.72, 0.95), "Paint": (0.97, 0.92, 0.8), "Clay": (0.78, 0.4, 0.27), "Cushion": (0.95, 0.6, 0.7),
		"Cloth": (0.6, 0.75, 0.95), "Goo": (0.45, 1.0, 0.4), "Shingle": (0.9, 0.55, 0.62), "Leather": (0.45, 0.27, 0.15),
		"Canvas": (0.86, 0.8, 0.64), "Red": (0.86, 0.16, 0.16), "White": (0.97, 0.97, 0.95), "Rubber": (0.15, 0.15, 0.17)}.items():
	G.COL.setdefault(k, v)
ANG = {"Water": 20, "Goo": 30, "Straw": 30, "Cushion": 50, "Rope": 40, "Cloth": 50, "Leather": 50, "Canvas": 50, "Rubber": 50}

P = {1: "Wood", 2: "Paint", 3: "Iron", 4: "Steel", 5: "Marble"}  # the frame of each era
A = {1: "Rope", 2: "Trim", 3: "Iron", 4: "Brass", 5: "Gold"}  # its fittings
BLADE = {1: "Wood", 2: "Wood", 3: "Iron", 4: "Steel", 5: "Gold"}
GRIP = {1: "Rope", 2: "Leather", 3: "Leather", 4: "Leather", 5: "Cloth"}


class Slots(dict):
	def __missing__(self, k):
		self[k] = M()
		return self[k]


def fin(prefix, sl):
	res = []
	for name, m in sl.items():
		if not m.f:
			continue
		m.v = [(x * S, y * S, z * S) for x, y, z in m.v]
		res.append((prefix + "_" + name, m, (0, 0, 0), name, ANG.get(name, 35)))
	return res


# ---------------------------------------------------------------- shapes (the breeding set's, and a few more)
def frame(d):
	d = Vector(d).normalized()
	up = Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0))
	s = d.cross(up).normalized()
	return d, s, d.cross(s).normalized()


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


def poly_limb(m, pts, r, sides=4):
	for a, b in zip(pts, pts[1:]):
		limb(m, a, b, r, r, sides)


def blob(m, c, rx, ry, rz, sides=8, rings=3):
	prof = [(0.0, -1.0)] + [(math.cos(-PI / 2 + PI * k / rings), math.sin(-PI / 2 + PI * k / rings)) for k in range(1, rings)] + [(0.0, 1.0)]
	rng = G.lathe(m, prof, sides)
	G.xform(m, rng, lambda p: (c[0] + p[0] * rx, c[1] + p[1] * ry, c[2] + p[2] * rz))


def ring(m, R, r, z, sides=10, x=0.0, y=0.0, ky=1.0):
	# a ring of diamond section round a vertical axis; ky < 1 squashes it front to back (round an oval body)
	rng = G.lathe(m, [(R - r, z), (R, z + r), (R + r, z), (R, z - r)], sides, loop=True)
	G.xform(m, rng, lambda p: (x + p[0], y + p[1] * ky, p[2]))


def hoop(m, x, y, z, r0, r1, d, sides=12, axis="y"):
	# a ring of square section r0..r1 round an axis through (x, y, z), d deep: "y" stands in the XZ plane (faces the front)
	rng = G.lathe(m, [(r0, -d / 2), (r1, -d / 2), (r1, d / 2), (r0, d / 2)], sides, loop=True)
	if axis == "y":
		G.xform(m, rng, lambda p: (x + p[0], y + p[2], z + p[1]))
	else:
		G.xform(m, rng, lambda p: (x + p[2], y + p[0], z + p[1]))


def shell(m, outer, inner, sides=12, x=0.0, y=0.0):
	lat(m, outer + inner, sides, x, y)


def puck(m, r, z0, z1, sides=10, x=0.0, y=0.0):
	lat(m, [(0.0, z0), (r, z0), (r, z1), (0.0, z1)], sides, x, y)


def ext_x(m, poly, x0, x1):
	k = len(poly)
	i = m.add([(x0, y, z) for y, z in poly] + [(x1, y, z) for y, z in poly])
	m.f.append(tuple(range(i, i + k)))
	m.f.append(tuple(range(i + 2 * k - 1, i + k - 1, -1)))
	for j in range(k):
		j2 = (j + 1) % k
		m.f.append((i + j, i + j2, i + k + j2, i + k + j))


def ydisc(m, x, y, z, r, th, sides=10):
	# a round plate standing in the XZ plane from y to y + th (faces the front)
	rng = G.lathe(m, [(0.0, 0.0), (r, 0.0), (r, th), (0.0, th)], sides)
	G.xform(m, rng, lambda p: (x + p[0], y + p[2], z + p[1]))


def xdisc(m, x, y, z, r, th, sides=10):
	# a round plate across X from x to x + th (a barbell's weight)
	rng = G.lathe(m, [(0.0, 0.0), (r, 0.0), (r, th), (0.0, th)], sides)
	G.xform(m, rng, lambda p: (x + p[2], y + p[0], z + p[1]))


def dome(m, r, z0, z1, sides=10, t=0.025):
	h = z1 - z0
	out = [(r, z0), (r, z0 + 0.6 * h)] + [(r * math.cos(a), z0 + 0.6 * h + 0.4 * h * math.sin(a)) for a in (0.5, 1.0, 1.35)] + [(0.0, z1)]
	inn = [(max(p[0] - t, 0.0), p[1] - t) for p in reversed(out)]
	inn[0] = (0.0, inn[0][1])
	lat(m, out + inn, sides, 0, 0, loop=True)


def target(sl, x, y, z, R, glow=False):
	# a red and white target facing the front: a backing disc 3 cm thick, then each ring 1 cm proud of the last
	yy = y
	for i, (f, c) in enumerate(((1.0, "Red"), (0.8, "White"), (0.6, "Red"), (0.4, "White"), (0.2, "Glow" if glow else "Red"))):
		th = 0.03 if i == 0 else 0.01
		ydisc(sl[c], x, yy, z, R * f, th, 16 if i < 2 else 12)
		yy += th


def sword(sl, blade, grip, guard, tip, top, s=(1, 0, 0), glen=0.2, w=0.06):
	# a sword from its tip to its pommel, the blade's flat across `s`: a pointed blade, a guard, a wrapped grip, a pommel
	a, b, s = Vector(tip), Vector(top), Vector(s).normalized()
	d = (b - a).normalized()
	n = d.cross(s).normalized()
	s = n.cross(d).normalized()
	g = b - d * glen
	sec = lambda p, hw, ht: [tuple(p - s * hw - n * ht), tuple(p + s * hw - n * ht), tuple(p + s * hw + n * ht), tuple(p - s * hw + n * ht)]
	G.sweep(sl[blade], [sec(a, 0.006, 0.006), sec(a + d * 0.08, w / 2, 0.01), sec(g, w / 2, 0.01)])
	bar(sl[guard], tuple(g - s * 0.1), tuple(g + s * 0.1), 0.04, 0.035)
	limb(sl[grip], tuple(g), tuple(b - d * 0.03), 0.018, 0.018, 5)
	ball(sl[guard], tuple(b), 0.03, 6, 3)


def spear(sl, shaft, head, collar, foot, top):
	a, b = Vector(foot), Vector(top)
	d = (b - a).normalized()
	limb(sl[shaft], tuple(a), tuple(b - d * 0.24), 0.022, 0.022, 5)
	limb(sl[collar], tuple(b - d * 0.28), tuple(b - d * 0.22), 0.03, 0.03, 6)
	limb(sl[head], tuple(b - d * 0.24), tuple(b), 0.045, 0.004, 4)


def chain(m, x, y, z0, z1):
	# links 6 cm tall, each turned a quarter from the last, from z0 down to z1
	k, z = 0, z0 - 0.03
	while z > z1 + 0.025:
		hoop(m, x, y, z, 0.018, 0.028, 0.012, 6, "y" if k % 2 == 0 else "x")
		z -= 0.045
		k += 1


def tyre(m, x, y, R=0.3, a=0.1, b=0.13, sides=10):
	lat(m, [(R + a * math.cos(TAU * k / 8), b + b * math.sin(TAU * k / 8)) for k in range(8)], sides, x, y, loop=True)


def bag(sl, slot, band, y, z0, z1, r=0.2):
	# a punch bag hanging from z1 down to z0, rounded ends and two bands
	lat(sl[slot], [(0.0, z0), (r * 0.7, z0 + 0.01), (r, z0 + 0.1), (r, z1 - 0.1), (r * 0.75, z1 - 0.01), (0.0, z1)], 10, 0, y)
	for z in (z0 + 0.22, z1 - 0.22):
		lat(sl[band], [(r, z - 0.03), (r + 0.015, z - 0.025), (r + 0.015, z + 0.025), (r, z + 0.03)], 10, 0, y, loop=True)


# ---------------------------------------------------------------- StrengthRig: 2.2 m wide (X) x 1.4 m deep, against a side fence
def strength_rig(era):
	sl = Slots()
	if era == 1:
		# a log barbell (stones lashed on its ends) on two forked posts, 1.1 m; two lifting stones beside it
		for sx in (-1, 1):
			X = 0.8 * sx
			box(sl["Wood"], (X, 0, 0.05), (0.14, 1.0, 0.1))
			limb(sl["Wood"], (X, 0, 0.1), (X, 0, 0.88), 0.07, 0.06, 6)
			for sy in (-1, 1):
				limb(sl["Wood"], (X, 0, 0.82), (X, sy * 0.08, 1.0), 0.03, 0.024, 5)
				limb(sl["Wood"], (X, sy * 0.42, 0.1), (X, sy * 0.04, 0.48), 0.03, 0.03, 4)
			ring(sl["Rope"], 0.065, 0.016, 0.76, 8, X)
			blob(sl["Stone"], (sx * 0.98, 0, 0.925), 0.1, 0.17, 0.17, 7, 3)
			hoop(sl["Rope"], sx * 0.86, 0, 0.925, 0.044, 0.06, 0.03, 6, "x")
		limb(sl["Wood"], (-1.05, 0, 0.925), (1.05, 0, 0.925), 0.045, 0.045, 6)
		blob(sl["Stone"], (0.35, 0.45, 0.13), 0.22, 0.17, 0.13, 7, 3)
		blob(sl["Stone"], (-0.3, 0.5, 0.1), 0.17, 0.15, 0.1, 7, 3)
	elif era == 2:
		# a painted barbell rack 1.4 m: two uprights on feet with braces, two crossbars, pink hooks holding two barbells
		for sx in (-1, 1):
			X = 0.85 * sx
			cbox(sl["Paint"], (X, -0.05, 0.04), (0.1, 1.1, 0.08), 0.015)
			cbox(sl["Paint"], (X, -0.05, 0.72), (0.1, 0.14, 1.28), 0.02)
			ball(sl["Trim"], (X, -0.05, 1.4), 0.045, 8, 4)
			bar(sl["Paint"], (X, -0.5, 0.08), (X, -0.1, 0.5), 0.05, 0.05)
			bar(sl["Paint"], (X, 0.4, 0.08), (X, 0.0, 0.5), 0.05, 0.05)
			for z in (1.08, 0.55):
				box(sl["Trim"], (X, 0.13, z), (0.06, 0.22, 0.05))
				box(sl["Trim"], (X, 0.225, z + 0.05), (0.06, 0.03, 0.08))
		for z in (1.25, 0.3):
			cbox(sl["Paint"], (0, -0.05, z), (1.6, 0.06, 0.1), 0.015)
			box(sl["Trim"], (0, -0.015, z), (1.5, 0.012, 0.04))
		for z in (1.13, 0.6):
			limb(sl["Iron"], (-1.05, 0.16, z), (1.05, 0.16, z), 0.025, 0.025, 6)
			for sx in (-1, 1):
				xdisc(sl["Trim"], 0.6 if sx > 0 else -0.68, 0.16, z, 0.2, 0.08, 12)
				xdisc(sl["Paint"], 0.68 if sx > 0 else -0.73, 0.16, z, 0.14, 0.05, 10)
				xdisc(sl["Iron"], 0.73 if sx > 0 else -0.78, 0.16, z, 0.04, 0.05, 6)
	elif era == 3:
		# an iron dumbbell rack 1.0 m: two riveted iron side plates on stone feet, three sloped tiers of iron dumbbells
		for sx in (-1, 1):
			cbox(sl["Stone"], (sx * 1.0, 0, 0.06), (0.22, 0.9, 0.12), 0.02)
			ext_x(sl["Iron"], [(0.4, 0.12), (0.4, 0.42), (-0.4, 1.0), (-0.4, 0.12)], sx * 1.0 - 0.025, sx * 1.0 + 0.025)
			for y, z in ((0.3, 0.2), (-0.3, 0.2), (-0.3, 0.85), (0.0, 0.5)):
				G.stud(sl["Iron"], (sx * 1.025, y, z), (sx, 0, 0), 0.025)
		for k in range(3):
			yc, zk = 0.22 - 0.22 * k, 0.3 + 0.22 * k
			for sy in (-1, 1):
				box(sl["Iron"], (0, yc + sy * 0.13, zk), (1.95, 0.04, 0.04))
			for i in range(5):
				x, r = -0.72 + 0.36 * i, 0.09 - 0.01 * k - 0.006 * (i % 2)
				zc = zk + 0.02 + r
				ydisc(sl["Iron"], x, yc + 0.1, zc, r, 0.07, 6)
				ydisc(sl["Iron"], x, yc - 0.17, zc, r, 0.07, 6)
				limb(sl["Iron"], (x, yc - 0.1, zc), (x, yc + 0.1, zc), 0.02, 0.02, 4)
	elif era == 4:
		# a steel weight bench 1.5 m: uprights with goo strips and brass hooks, a loaded barbell, a padded bench
		for sx in (-1, 1):
			X = 0.55 * sx
			cbox(sl["Steel"], (X, -0.4, 0.03), (0.12, 0.7, 0.06), 0.015)
			cbox(sl["Steel"], (X, -0.4, 0.75), (0.1, 0.1, 1.38), 0.02)
			lat(sl["Brass"], [(0.0, 1.44), (0.07, 1.44), (0.07, 1.47), (0.0, 1.5)], 8, X, -0.4)
			box(sl["Goo"], (X, -0.348, 0.8), (0.04, 0.012, 0.8))
			box(sl["Brass"], (X, -0.31, 1.05), (0.06, 0.08, 0.05))
			box(sl["Brass"], (X, -0.28, 1.1), (0.06, 0.025, 0.06))
			xdisc(sl["Steel"], 0.72 if sx > 0 else -0.8, -0.31, 1.1, 0.22, 0.08, 12)
			xdisc(sl["Iron"], 0.8 if sx > 0 else -0.85, -0.31, 1.1, 0.17, 0.05, 12)
			xdisc(sl["Brass"], 0.85 if sx > 0 else -0.9, -0.31, 1.1, 0.045, 0.05, 6)
			for y in (-0.7, -0.1):
				G.stud(sl["Brass"], (X, y, 0.06), (0, 0, 1), 0.025)
		cbox(sl["Steel"], (0, -0.4, 0.03), (1.3, 0.14, 0.06), 0.015)
		limb(sl["Steel"], (-1.05, -0.31, 1.1), (1.05, -0.31, 1.1), 0.028, 0.028, 6)
		cbox(sl["Cushion"], (0, 0.05, 0.47), (0.32, 1.1, 0.1), 0.04)
		cbox(sl["Steel"], (0, 0.05, 0.39), (0.2, 1.0, 0.06), 0.015)
		for y in (0.5, -0.2):
			cbox(sl["Steel"], (0, y, 0.21), (0.08, 0.08, 0.3), 0.015)
			cbox(sl["Steel"], (0, y, 0.03), (0.5, 0.08, 0.06), 0.015)
			for sx in (-1, 1):
				G.stud(sl["Brass"], (sx * 0.1, y, 0.39), (sx, 0, 0), 0.02)
	else:
		# a marble press frame 2.2 m: a stepped plinth with a goo core in its front, two columns, a lintel, a gold bar
		cbox(sl["Marble"], (0, 0, 0.15), (2.0, 1.1, 0.3), 0.04)
		cbox(sl["Marble"], (0, 0, 0.36), (1.7, 0.8, 0.12), 0.03)
		box(sl["Gold"], (0, 0.556, 0.26), (1.9, 0.012, 0.04))
		hoop(sl["Gold"], 0, 0.565, 0.14, 0.1, 0.13, 0.03, 12)
		ydisc(sl["Goo"], 0, 0.54, 0.14, 0.1, 0.035, 12)
		for sx in (-1, 1):
			X = 0.8 * sx
			lat(sl["Marble"], [(0.0, 0.42), (0.15, 0.42), (0.15, 0.5), (0.11, 0.56), (0.1, 1.9), (0.13, 1.96), (0.15, 2.02), (0.0, 2.02)], 10, X, 0)
			for z in (0.58, 1.86):
				lat(sl["Gold"], [(0.1, z - 0.025), (0.125, z - 0.02), (0.125, z + 0.02), (0.1, z + 0.025)], 10, X, 0, loop=True)
			box(sl["Gold"], (X, 0.17, 1.3), (0.06, 0.16, 0.05))
			box(sl["Gold"], (X, 0.25, 1.35), (0.06, 0.03, 0.08))
			xdisc(sl["Marble"], 0.45 if sx > 0 else -0.53, 0.22, 1.35, 0.25, 0.08, 14)
			xdisc(sl["Gold"], 0.53 if sx > 0 else -0.58, 0.22, 1.35, 0.06, 0.05, 8)
		limb(sl["Gold"], (-1.0, 0.22, 1.35), (1.0, 0.22, 1.35), 0.03, 0.03, 6)
		cbox(sl["Marble"], (0, 0, 2.11), (1.9, 0.3, 0.18), 0.03)
		box(sl["Gold"], (0, 0.152, 2.11), (1.8, 0.012, 0.05))
	return fin("StrengthRig%d" % era, sl)


# ---------------------------------------------------------------- AgilityRig: a lane 4.5 m long along Y (the game's Z) x 1.6 m wide
def agility_rig(era):
	sl = Slots()
	if era == 1:
		# a tyre run: six tyres zigzag, a rope across stakes at each end
		for i in range(6):
			tyre(sl["Rubber"], 0.3 * (-1) ** i, -1.9 + 0.76 * i)
		for sy in (-1, 1):
			for sx in (-1, 1):
				limb(sl["Wood"], (sx * 0.75, sy * 2.3, 0.0), (sx * 0.75, sy * 2.3, 0.5), 0.05, 0.045, 5)
				ring(sl["Rope"], 0.05, 0.015, 0.45, 6, sx * 0.75, sy * 2.3)
			limb(sl["Rope"], (-0.75, sy * 2.3, 0.45), (0.75, sy * 2.3, 0.45), 0.015, 0.015, 4)
	elif era == 2:
		# three painted hurdles 0.8 m between two painted kerb boards
		for sx in (-1, 1):
			cbox(sl["Paint"], (sx * 0.8, 0, 0.05), (0.08, 4.5, 0.1), 0.015)
		for y in (-1.5, 0.0, 1.5):
			for sx in (-1, 1):
				cbox(sl["Paint"], (sx * 0.68, y, 0.03), (0.08, 0.5, 0.06), 0.015)
				lat(sl["Paint"], [(0.0, 0.06), (0.04, 0.06), (0.035, 0.76), (0.0, 0.76)], 6, sx * 0.68, y)
				ball(sl["Trim"], (sx * 0.68, y, 0.78), 0.04, 6, 3)
			cbox(sl["Trim"], (0, y, 0.7), (1.32, 0.05, 0.08), 0.01)
			for x in (-0.4, 0.0, 0.4):
				box(sl["Paint"], (x, y, 0.7), (0.12, 0.056, 0.084))
			cbox(sl["Paint"], (0, y, 0.45), (1.32, 0.04, 0.06), 0.01)
	elif era == 3:
		# a timber balance beam 0.5 m high on three stone feet with iron cheeks, over a canvas mat
		cbox(sl["Canvas"], (0, 0, 0.03), (1.4, 4.5, 0.06), 0.02)
		cbox(sl["Wood"], (0, 0, 0.44), (0.12, 4.0, 0.12), 0.015)
		for y in (-1.7, 0.0, 1.7):
			cbox(sl["Stone"], (0, y, 0.22), (0.36, 0.36, 0.32), 0.03)
			for sx in (-1, 1):
				box(sl["Iron"], (sx * 0.07, y, 0.42), (0.02, 0.14, 0.12))
				G.stud(sl["Iron"], (sx * 0.08, y, 0.44), (sx, 0, 0), 0.02)
		for sy in (-1, 1):
			box(sl["Iron"], (0, sy * 2.01, 0.44), (0.13, 0.02, 0.13))
		for sy in (-1, 1):
			box(sl["Leather"], (0, sy * 2.2, 0.065), (1.3, 0.08, 0.01))
	elif era == 4:
		# a steel climbing wall 2.6 m at the far end: braced behind, goo strips, brass straps, coloured holds, landing mats
		cbox(sl["Steel"], (0, -1.95, 1.275), (1.6, 0.12, 2.55), 0.03)
		cbox(sl["Brass"], (0, -1.95, 2.575), (1.66, 0.16, 0.05), 0.015)
		for sx in (-1, 1):
			bar(sl["Steel"], (sx * 0.7, -2.0, 2.3), (sx * 0.7, -2.25, 0.04), 0.08, 0.08)
			cbox(sl["Iron"], (sx * 0.7, -2.22, 0.02), (0.16, 0.16, 0.04), 0.01)
			box(sl["Glow"], (sx * 0.76, -1.885, 1.3), (0.04, 0.012, 2.3))
		for z in (0.9, 1.8):
			box(sl["Brass"], (0, -1.886, z), (1.5, 0.012, 0.04))
		rnd = random.Random(7)
		for k in range(14):
			x, z = rnd.uniform(-0.6, 0.6), 0.35 + 2.0 * k / 13
			blob(sl[("Goo", "Copper", "Brass", "Red")[k % 4]], (x, -1.87, z), 0.07, 0.05, 0.06, 6, 2)
		cbox(sl["Cushion"], (0, -0.87, 0.12), (1.6, 2.04, 0.24), 0.05)
		cbox(sl["Cushion"], (0, 1.2, 0.1), (1.6, 2.1, 0.2), 0.05)
	else:
		# three marble arch gates 2.3 m, a gold hoop hanging in each to jump through
		for y in (-1.9, 0.0, 1.9):
			cbox(sl["Marble"], (0, y, 0.08), (1.7, 0.4, 0.16), 0.03)
			for sx in (-1, 1):
				cbox(sl["Marble"], (sx * 0.65, y, 0.83), (0.22, 0.3, 1.34), 0.02)
				box(sl["Gold"], (sx * 0.65, y, 1.45), (0.24, 0.32, 0.05))
				box(sl["Gold"], (sx * 0.65, y, 0.24), (0.24, 0.32, 0.05))
			arch_band(sl["Marble"], 0.0, 1.5, 0.54, 0.76, y - 0.15, y + 0.15, 0.0, PI, 10)
			cbox(sl["Marble"], (0, y, 2.22), (0.16, 0.34, 0.16), 0.02)
			hoop(sl["Gold"], 0, y, 1.2, 0.36, 0.42, 0.05, 16)
			limb(sl["Gold"], (0, y, 1.61), (0, y, 2.05), 0.015, 0.015, 4)
	return fin("AgilityRig%d" % era, sl)


# ---------------------------------------------------------------- RestStation: about 2.0 x 1.2 m
def rest_station(era):
	sl = Slots()
	if era == 1:
		# a split-log bench 0.45 m on splayed legs with a linen towel, a staved water bucket with a dipper
		ext_x(sl["Wood"], [(0.17 * math.cos(-PI * k / 6), 0.45 + 0.17 * math.sin(-PI * k / 6)) for k in range(7)], -0.95, 0.45)
		for x in (-0.85, 0.35):
			for sy in (-1, 1):
				limb(sl["Wood"], (x + 0.04 * (1 if x > 0 else -1), sy * 0.14, 0.011), (x, sy * 0.06, 0.34), 0.04, 0.035, 5)
		cbox(sl["Canvas"], (-0.55, 0, 0.475), (0.35, 0.3, 0.05), 0.015)
		shell(sl["Wood"], [(0.0, 0.0), (0.17, 0.0), (0.2, 0.36), (0.22, 0.38)], [(0.19, 0.38), (0.165, 0.04), (0.0, 0.03)], 10, 0.75)
		puck(sl["Water"], 0.175, 0.26, 0.29, 10, 0.75)
		for z, r in ((0.1, 0.18), (0.28, 0.195)):
			ring(sl["Rope"], r, 0.016, z, 10, 0.75)
		arch_band(sl["Rope"], 0.75, 0.38, 0.2, 0.22, -0.012, 0.012, 0.0, PI, 6)
		limb(sl["Wood"], (0.72, 0.04, 0.29), (0.6, 0.18, 0.62), 0.015, 0.015, 4)
		lat(sl["Wood"], [(0.0, 0.25), (0.05, 0.26), (0.06, 0.3), (0.0, 0.3)], 6, 0.73, 0.03)
	elif era == 2:
		# a painted bench with a backrest and a pink cushion, a water cooler 1.2 m (cabinet, glass jug, tap, cup rack)
		cbox(sl["Paint"], (-0.3, 0.1, 0.43), (1.3, 0.4, 0.05), 0.015)
		for x in (-0.88, 0.28):
			cbox(sl["Paint"], (x, 0.25, 0.2), (0.06, 0.06, 0.4), 0.01)
			cbox(sl["Paint"], (x, -0.08, 0.45), (0.06, 0.06, 0.9), 0.01)
		cbox(sl["Trim"], (-0.3, -0.08, 0.78), (1.3, 0.04, 0.15), 0.01)
		cbox(sl["Paint"], (-0.3, -0.08, 0.6), (1.2, 0.035, 0.08), 0.01)
		cbox(sl["Cushion"], (-0.3, 0.11, 0.48), (1.2, 0.34, 0.05), 0.02)
		cbox(sl["Paint"], (0.75, 0, 0.35), (0.4, 0.4, 0.7), 0.02)
		box(sl["Trim"], (0.75, 0, 0.03), (0.44, 0.44, 0.06))
		box(sl["Trim"], (0.75, 0, 0.68), (0.44, 0.44, 0.04))
		lat(sl["Glass"], [(0.0, 0.7), (0.15, 0.7), (0.17, 0.75), (0.17, 1.0), (0.12, 1.08), (0.05, 1.12), (0.0, 1.12)], 10, 0.75, 0)
		lat(sl["Water"], [(0.0, 0.72), (0.15, 0.72), (0.155, 0.98), (0.0, 0.98)], 10, 0.75, 0)
		lat(sl["Trim"], [(0.0, 1.11), (0.06, 1.11), (0.06, 1.2), (0.0, 1.2)], 8, 0.75, 0)
		box(sl["Trim"], (0.75, 0.22, 0.5), (0.08, 0.04, 0.06))
		limb(sl["Trim"], (0.75, 0.24, 0.48), (0.75, 0.24, 0.43), 0.012, 0.01, 5)
		box(sl["Trim"], (0.75, 0.22, 0.3), (0.16, 0.04, 0.02))
	elif era == 3:
		# a massage table 0.8 m: iron legs on stone feet with rails, a timber board, a leather pad and pillow, a towel
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Iron"], (sx * 0.82, sy * 0.27, 0.38), (0.05, 0.05, 0.64), 0.008)
				cbox(sl["Stone"], (sx * 0.82, sy * 0.27, 0.03), (0.12, 0.12, 0.06), 0.01)
				G.stud(sl["Iron"], (sx * 0.85, sy * 0.3, 0.73), (0, 0, 1), 0.02)
			box(sl["Iron"], (sx * 0.82, 0, 0.18), (0.04, 0.5, 0.04))
		for sy in (-1, 1):
			box(sl["Iron"], (0, sy * 0.27, 0.18), (1.6, 0.04, 0.04))
		cbox(sl["Wood"], (0, 0, 0.715), (1.9, 0.66, 0.03), 0.008)
		cbox(sl["Leather"], (0, 0, 0.765), (1.82, 0.6, 0.07), 0.03)
		blob(sl["Leather"], (0.72, 0, 0.8), 0.14, 0.22, 0.05, 8, 3)
		box(sl["Cloth"], (-0.6, 0.02, 0.81), (0.4, 0.56, 0.02))
		box(sl["Cloth"], (-0.6, 0.31, 0.66), (0.4, 0.02, 0.32))
	elif era == 4:
		# a steel ice-bath tub 0.8 m: an oval tub on feet, water and ice, a brass rim, a goo glow band, a copper tap, a step
		def oval(m, prof, sides=14, kx=1.35, ky=0.9):
			rng = G.lathe(m, prof, sides)
			G.xform(m, rng, lambda p: (p[0] * kx, p[1] * ky, p[2]))
		oval(sl["Steel"], [(0.0, 0.06), (0.55, 0.06), (0.62, 0.2), (0.64, 0.7), (0.66, 0.78), (0.6, 0.78), (0.58, 0.7), (0.52, 0.2), (0.0, 0.14)])
		oval(sl["Water"], [(0.0, 0.6), (0.575, 0.6), (0.575, 0.63), (0.0, 0.63)])
		rng = G.lathe(sl["Brass"], [(0.62, 0.78), (0.645, 0.8), (0.67, 0.78), (0.645, 0.76)], 14, loop=True)
		G.xform(sl["Brass"], rng, lambda p: (p[0] * 1.35, p[1] * 0.9, p[2]))
		rng = G.lathe(sl["Goo"], [(0.635, 0.42), (0.655, 0.44), (0.655, 0.48), (0.635, 0.5)], 14, loop=True)
		G.xform(sl["Goo"], rng, lambda p: (p[0] * 1.35, p[1] * 0.9, p[2]))
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Iron"], (sx * 0.6, sy * 0.3, 0.04), (0.14, 0.14, 0.08), 0.02)
		for k, (x, y) in enumerate(((-0.3, 0.1), (0.1, -0.15), (0.35, 0.12), (-0.05, 0.2), (0.5, -0.1))):
			box(sl["Glass"], (x, y, 0.635), (0.1, 0.1, 0.08), 0.4 * k)
		poly_limb(sl["Copper"], [(-0.93, 0.0, 0.2), (-0.93, 0.0, 0.92), (-0.75, 0.0, 0.92), (-0.75, 0.0, 0.84)], 0.025, 6)
		G.stud(sl["Copper"], (-0.93, 0.0, 0.25), (0, 0, -1), 0.04)
		hoop(sl["Brass"], -0.93, 0.05, 0.7, 0.04, 0.06, 0.015, 8)
		cbox(sl["Steel"], (0, 0.72, 0.12), (0.6, 0.26, 0.24), 0.03)
		box(sl["Glow"], (0, 0.852, 0.2), (0.4, 0.012, 0.03))
	else:
		# a marble heal pod 2.0 m: a marble foot, a cushion, a glass capsule in gold ribs round a glow crystal on a gold
		# spindle, a gold crown; a marble lamp pillar with a glow orb either side
		lat(sl["Marble"], [(0.0, 0.0), (0.6, 0.0), (0.6, 0.12), (0.52, 0.18), (0.5, 0.3), (0.0, 0.3)], 12, 0, 0)
		ring(sl["Gold"], 0.6, 0.025, 0.12, 12)
		puck(sl["Cushion"], 0.42, 0.3, 0.36, 12)
		dome(sl["Glass"], 0.45, 0.3, 1.85, 12)
		ring(sl["Gold"], 0.46, 0.03, 0.32, 12)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			c, s = math.cos(a), math.sin(a)
			pts = [(0.465 * c, 0.465 * s, 0.32)] + [(0.465 * math.cos(t) * c, 0.465 * math.cos(t) * s, 1.23 + 0.62 * math.sin(t)) for t in (0.0, 0.5, 1.0, 1.35)]
			poly_limb(sl["Gold"], pts, 0.016, 4)
		lat(sl["Gold"], [(0.0, 1.78), (0.14, 1.78), (0.12, 1.86), (0.06, 1.92), (0.0, 2.0)], 10, 0, 0)
		limb(sl["Gold"], (0, 0, 0.36), (0, 0, 0.9), 0.03, 0.03, 6)
		lat(sl["Glow"], [(0.0, 0.88), (0.12, 1.06), (0.12, 1.22), (0.0, 1.42)], 6, 0, 0)
		for sx in (-1, 1):
			X = 0.85 * sx
			lat(sl["Marble"], [(0.0, 0.0), (0.12, 0.0), (0.12, 0.08), (0.07, 0.14), (0.06, 1.0), (0.1, 1.03), (0.0, 1.03)], 8, X, 0)
			lat(sl["Gold"], [(0.0, 1.02), (0.1, 1.03), (0.11, 1.1), (0.09, 1.1), (0.0, 1.06)], 8, X, 0)
			ball(sl["Glow"], (X, 0, 1.13), 0.085, 8, 4)
	return fin("RestStation%d" % era, sl)


# ---------------------------------------------------------------- GearStand: about 1.6 x 1.0 m
def gear_stand(era):
	sl = Slots()
	if era == 1:
		# a rope-hooped barrel of wooden swords (1.3 m with the swords), a peg post with a wooden practice shield
		shell(sl["Wood"], [(0.0, 0.0), (0.28, 0.0), (0.32, 0.4), (0.28, 0.8)], [(0.25, 0.8), (0.29, 0.4), (0.0, 0.1)], 10, -0.3)
		for z, r in ((0.15, 0.3), (0.65, 0.3)):
			ring(sl["Rope"], r, 0.02, z, 10, -0.3)
		puck(sl["Straw"], 0.27, 0.6, 0.66, 10, -0.3)
		for k in range(5):
			a = TAU * k / 5 + 0.3
			c, s = math.cos(a), math.sin(a)
			sword(sl, "Wood", "Rope", "Wood", (-0.3 + 0.07 * c, 0.07 * s, 0.32), (-0.3 + 0.24 * c, 0.24 * s, 1.2 + 0.1 * (k % 2)), (-s, c, 0))
		box(sl["Wood"], (0.5, 0, 0.05), (0.5, 0.12, 0.1))
		box(sl["Wood"], (0.5, 0, 0.05), (0.12, 0.5, 0.1))
		limb(sl["Wood"], (0.5, 0, 0.1), (0.5, 0, 1.0), 0.05, 0.045, 6)
		ydisc(sl["Wood"], 0.5, 0.045, 0.7, 0.28, 0.04, 12)
		hoop(sl["Rope"], 0.5, 0.065, 0.7, 0.26, 0.29, 0.03, 12)
		ball(sl["Wood"], (0.5, 0.09, 0.7), 0.06, 6, 3)
	elif era == 2:
		# a painted shield rack 1.6 m: posts with pink finials, a back board, a shelf, three painted shields with crosses
		for sx in (-1, 1):
			cbox(sl["Paint"], (sx * 0.72, 0, 0.03), (0.1, 0.7, 0.06), 0.015)
			lat(sl["Paint"], [(0.0, 0.06), (0.06, 0.06), (0.05, 0.15), (0.045, 1.5), (0.0, 1.5)], 8, sx * 0.72, 0)
			ball(sl["Trim"], (sx * 0.72, 0, 1.55), 0.05, 8, 4)
		cbox(sl["Paint"], (0, -0.02, 1.05), (1.38, 0.04, 0.7), 0.01)
		cbox(sl["Trim"], (0, -0.02, 1.42), (1.44, 0.06, 0.04), 0.01)
		cbox(sl["Paint"], (0, 0.0, 0.4), (1.38, 0.4, 0.04), 0.01)
		for i, x in enumerate((-0.46, 0.0, 0.46)):
			ydisc(sl["Cloth" if i == 1 else "Paint"], x, 0.0, 1.05, 0.22, 0.04, 14)
			hoop(sl["Trim"], x, 0.05, 1.05, 0.2, 0.23, 0.025, 14)
			box(sl["Trim"], (x, 0.046, 1.05), (0.06, 0.012, 0.4))
			box(sl["Trim"], (x, 0.046, 1.05), (0.4, 0.012, 0.06))
			ball(sl["Trim"], (x, 0.055, 1.05), 0.05, 8, 3)
	elif era == 3:
		# an iron armour stand 1.8 m on a stone block: a cuirass with a leather belt and tassets, pauldrons, a helmet
		cbox(sl["Stone"], (0, 0, 0.08), (0.7, 0.6, 0.16), 0.03)
		limb(sl["Iron"], (0, 0, 0.16), (0, 0, 1.5), 0.03, 0.03, 6)
		rng = G.lathe(sl["Iron"], [(0.0, 0.85), (0.2, 0.86), (0.24, 1.0), (0.26, 1.2), (0.24, 1.32), (0.12, 1.4), (0.0, 1.42)], 10)
		G.xform(sl["Iron"], rng, lambda p: (p[0], p[1] * 0.65, p[2]))
		ring(sl["Leather"], 0.21, 0.03, 0.9, 10, ky=0.66)
		for sx in (-1, 1):
			blob(sl["Iron"], (sx * 0.26, 0, 1.34), 0.12, 0.13, 0.08, 8, 3)
			cbox(sl["Iron"], (sx * 0.09, 0.1, 0.78), (0.15, 0.04, 0.16), 0.01)
			G.stud(sl["Iron"], (sx * 0.12, 0.155, 1.15), (0, 1, 0), 0.02)
		lat(sl["Iron"], [(0.0, 1.48), (0.14, 1.48), (0.15, 1.6), (0.13, 1.72), (0.07, 1.78), (0.0, 1.8)], 10, 0, 0)
		box(sl["Leather"], (0, 0.14, 1.6), (0.16, 0.03, 0.03))
		lat(sl["Iron"], [(0.0, 1.42), (0.06, 1.42), (0.06, 1.48), (0.0, 1.48)], 6, 0, 0)
	elif era == 4:
		# a steel sparring robot 1.8 m: a base, a brass spring round a steel rod, a torso with a goo core, padded fists,
		# a head with a glowing visor and an antenna
		lat(sl["Steel"], [(0.0, 0.0), (0.4, 0.0), (0.4, 0.08), (0.3, 0.14), (0.0, 0.14)], 12, 0, 0)
		limb(sl["Steel"], (0, 0, 0.14), (0, 0, 0.86), 0.035, 0.035, 6)
		pts = [(0.08 * math.cos(TAU * k / 6), 0.08 * math.sin(TAU * k / 6), 0.16 + 0.68 * k / 24) for k in range(25)]
		poly_limb(sl["Brass"], pts, 0.014, 4)
		cbox(sl["Steel"], (0, 0, 1.1), (0.5, 0.32, 0.5), 0.06)
		hoop(sl["Brass"], 0, 0.17, 1.15, 0.07, 0.1, 0.03, 12)
		ydisc(sl["Goo"], 0, 0.15, 1.15, 0.075, 0.03, 12)
		for sx in (-1, 1):
			ball(sl["Brass"], (sx * 0.27, 0, 1.25), 0.07, 8, 4)
			limb(sl["Steel"], (sx * 0.3, 0, 1.25), (sx * 0.6, 0.15, 1.2), 0.045, 0.04, 6)
			blob(sl["Cushion"], (sx * 0.68, 0.19, 1.2), 0.1, 0.1, 0.1, 8, 3)
		limb(sl["Brass"], (0, 0, 1.34), (0, 0, 1.44), 0.05, 0.05, 6)
		cbox(sl["Steel"], (0, 0, 1.56), (0.3, 0.26, 0.26), 0.05)
		box(sl["Glow"], (0, 0.131, 1.58), (0.22, 0.012, 0.05))
		limb(sl["Steel"], (0.08, 0, 1.69), (0.08, 0, 1.79), 0.012, 0.01, 4)
		ball(sl["Glow"], (0.08, 0, 1.8), 0.025, 6, 3)
	else:
		# a marble weapon stand 2.0 m: a stepped base, an arched stele in a gold rim, two crossed gold swords, a shield boss
		cbox(sl["Marble"], (0, 0, 0.1), (1.4, 0.6, 0.2), 0.03)
		cbox(sl["Marble"], (0, 0, 0.25), (1.2, 0.45, 0.1), 0.02)
		box(sl["Gold"], (0, 0.302, 0.12), (1.3, 0.012, 0.04))
		prism(sl["Marble"], [(-0.5, 0.3), (0.5, 0.3)] + arc(0.0, 1.5, 0.5, 0.0, PI, 10), -0.08, 0.08)
		arch_band(sl["Gold"], 0.0, 1.5, 0.45, 0.5, 0.08, 0.1, 0.0, PI, 10)
		for sx in (-1, 1):
			box(sl["Gold"], (sx * 0.475, 0.09, 0.9), (0.05, 0.02, 1.2))
			sword(sl, "Gold", "Cloth", "Gold", (sx * 0.4, 0.115, 0.42), (-sx * 0.38, 0.115, 1.6), (1, 0, 0))
		ydisc(sl["Marble"], 0, 0.13, 1.03, 0.16, 0.03, 14)
		hoop(sl["Gold"], 0, 0.15, 1.03, 0.14, 0.18, 0.04, 14)
		ball(sl["Gold"], (0, 0.16, 1.03), 0.05, 8, 3)
	return fin("GearStand%d" % era, sl)


# ---------------------------------------------------------------- TrainDummy: 1.9 m with its foot, arms 1.6 m, a target on the chest
def train_dummy(era):
	sl = Slots()
	if era == 1:
		# a timber post on a braced cross foot, a straw body bound with rope, straw arms, a sack head tied at the top
		box(sl["Wood"], (0, 0, 0.06), (1.0, 0.14, 0.12))
		box(sl["Wood"], (0, 0, 0.06), (0.14, 1.0, 0.12))
		for a in (0, PI / 2, PI, 3 * PI / 2):
			limb(sl["Wood"], (0.4 * math.cos(a), 0.4 * math.sin(a), 0.12), (0.05 * math.cos(a), 0.05 * math.sin(a), 0.45), 0.025, 0.025, 4)
		limb(sl["Wood"], (0, 0, 0.12), (0, 0, 1.5), 0.06, 0.055, 6)
		blob(sl["Straw"], (0, 0, 1.12), 0.24, 0.17, 0.34, 8, 4)
		for z, r in ((0.92, 0.195), (1.32, 0.195)):
			ring(sl["Rope"], r, 0.018, z, 10, ky=0.7)
		limb(sl["Straw"], (-0.8, 0, 1.3), (0.8, 0, 1.3), 0.06, 0.06, 6)
		for sx in (-1, 1):
			hoop(sl["Rope"], sx * 0.6, 0, 1.3, 0.055, 0.075, 0.03, 6, "x")
		ring(sl["Rope"], 0.07, 0.02, 1.5, 8)
		blob(sl["Canvas"], (0, 0, 1.67), 0.15, 0.14, 0.17, 8, 4)
		ring(sl["Rope"], 0.06, 0.016, 1.82, 6)
		blob(sl["Canvas"], (0, 0, 1.86), 0.05, 0.05, 0.05, 6, 3)
		target(sl, 0, 0.14, 1.12, 0.14)
	elif era == 2:
		# a painted post on a round foot, a padded body, painted arms with pink bands and padded ends, a padded head guard
		lat(sl["Paint"], [(0.0, 0.0), (0.42, 0.0), (0.42, 0.06), (0.3, 0.1), (0.08, 0.14), (0.0, 0.14)], 12, 0, 0)
		ring(sl["Trim"], 0.42, 0.025, 0.04, 12)
		lat(sl["Paint"], [(0.0, 0.14), (0.05, 0.14), (0.05, 1.5), (0.0, 1.5)], 8, 0, 0)
		rng = G.lathe(sl["Cushion"], [(0.0, 0.78), (0.2, 0.8), (0.24, 1.0), (0.24, 1.3), (0.18, 1.44), (0.0, 1.46)], 12)
		G.xform(sl["Cushion"], rng, lambda p: (p[0], p[1] * 0.7, p[2]))
		limb(sl["Paint"], (-0.7, 0, 1.3), (0.7, 0, 1.3), 0.045, 0.045, 6)
		for sx in (-1, 1):
			blob(sl["Cushion"], (sx * 0.72, 0, 1.3), 0.09, 0.08, 0.08, 8, 3)
			hoop(sl["Trim"], sx * 0.42, 0, 1.3, 0.04, 0.06, 0.05, 8, "x")
		ring(sl["Trim"], 0.06, 0.02, 1.48, 8)
		ball(sl["Cushion"], (0, 0, 1.66), 0.16, 10, 5)
		ring(sl["Trim"], 0.16, 0.025, 1.68, 12)
		blob(sl["Trim"], (0, 0, 1.82), 0.1, 0.1, 0.06, 8, 3)
		target(sl, 0, 0.14, 1.12, 0.14)
	elif era == 3:
		# a brick plinth with a stone cap, an iron post, a timber body with a bolted chest board, iron pauldrons, a timber
		# arm bar with iron caps, a leather head under an iron cap
		for k in range(3):
			cbox(sl["Clay"], (0, 0, 0.07 + 0.14 * k), (0.6 - 0.04 * (k % 2), 0.6 - 0.04 * (k % 2), 0.14), 0.02)
		cbox(sl["Stone"], (0, 0, 0.46), (0.66, 0.66, 0.08), 0.02)
		limb(sl["Iron"], (0, 0, 0.5), (0, 0, 1.52), 0.04, 0.04, 6)
		lat(sl["Iron"], [(0.04, 0.5), (0.08, 0.5), (0.08, 0.56), (0.04, 0.58)], 6, 0, 0, loop=True)
		cbox(sl["Wood"], (0, 0, 1.12), (0.46, 0.14, 0.56), 0.03)
		cbox(sl["Wood"], (0, 0.09, 1.1), (0.38, 0.04, 0.42), 0.01)
		for sx in (-1, 1):
			for z in (0.92, 1.28):
				G.stud(sl["Iron"], (sx * 0.16, 0.11, z), (0, 1, 0), 0.02)
			blob(sl["Iron"], (sx * 0.25, 0, 1.4), 0.13, 0.11, 0.07, 8, 3)
			box(sl["Iron"], (sx * 0.79, 0, 1.3), (0.03, 0.09, 0.09))
		bar(sl["Wood"], (-0.78, 0, 1.3), (0.78, 0, 1.3), 0.07, 0.07)
		ball(sl["Leather"], (0, 0, 1.64), 0.14, 10, 5)
		ring(sl["Iron"], 0.14, 0.02, 1.64, 12)
		lat(sl["Iron"], [(0.0, 1.7), (0.13, 1.7), (0.11, 1.77), (0.05, 1.81), (0.0, 1.82)], 10, 0, 0)
		ball(sl["Iron"], (0, 0, 1.85), 0.03, 6, 3)
		target(sl, 0, 0.11, 1.1, 0.14)
	elif era == 4:
		# a steel post on a studded base, a brass hip joint, a segmented steel chest, brass ball joints, steel arms and
		# fists, a steel head with a glowing visor and a brass sensor cap
		lat(sl["Steel"], [(0.0, 0.0), (0.4, 0.0), (0.4, 0.05), (0.2, 0.12), (0.08, 0.2), (0.0, 0.2)], 12, 0, 0)
		for k in range(6):
			a = TAU * k / 6
			G.stud(sl["Brass"], (0.32 * math.cos(a), 0.32 * math.sin(a), 0.07), (0, 0, 1), 0.025)
		lat(sl["Steel"], [(0.0, 0.2), (0.05, 0.2), (0.05, 0.82), (0.0, 0.82)], 8, 0, 0)
		ball(sl["Brass"], (0, 0, 0.82), 0.08, 8, 4)
		for k, w in enumerate((0.36, 0.44, 0.48, 0.46)):
			cbox(sl["Steel"], (0, 0, 0.885 + 0.14 * k), (w, 0.26, 0.14), 0.03)
		for sx in (-1, 1):
			ball(sl["Brass"], (sx * 0.27, 0, 1.32), 0.07, 8, 4)
			limb(sl["Steel"], (sx * 0.3, 0, 1.32), (sx * 0.72, 0, 1.28), 0.04, 0.035, 6)
			ball(sl["Brass"], (sx * 0.51, 0, 1.3), 0.05, 6, 3)
			ball(sl["Steel"], (sx * 0.76, 0, 1.28), 0.06, 8, 4)
		ball(sl["Brass"], (0, 0, 1.44), 0.06, 8, 4)
		cbox(sl["Steel"], (0, 0, 1.62), (0.26, 0.24, 0.28), 0.06)
		box(sl["Glow"], (0, 0.121, 1.64), (0.18, 0.012, 0.04))
		lat(sl["Brass"], [(0.0, 1.76), (0.08, 1.76), (0.07, 1.82), (0.03, 1.86), (0.0, 1.88)], 8, 0, 0)
		target(sl, 0, 0.13, 1.1, 0.14)
	else:
		# a marble base with a gold ring, a gold post, a gold-plated body with a goo core under the target, gold arms with
		# marble fists, a marble head with a gold crown band and finial
		lat(sl["Marble"], [(0.0, 0.0), (0.45, 0.0), (0.45, 0.08), (0.36, 0.12), (0.2, 0.24), (0.14, 0.4), (0.0, 0.4)], 12, 0, 0)
		ring(sl["Gold"], 0.45, 0.025, 0.09, 12)
		lat(sl["Gold"], [(0.0, 0.4), (0.045, 0.4), (0.045, 0.8), (0.0, 0.8)], 8, 0, 0)
		rng = G.lathe(sl["Gold"], [(0.0, 0.78), (0.2, 0.8), (0.24, 1.0), (0.24, 1.3), (0.18, 1.44), (0.0, 1.46)], 12)
		G.xform(sl["Gold"], rng, lambda p: (p[0], p[1] * 0.7, p[2]))
		hoop(sl["Gold"], 0, 0.15, 0.88, 0.055, 0.075, 0.03, 10)
		ball(sl["Goo"], (0, 0.13, 0.88), 0.055, 8, 4)
		limb(sl["Gold"], (-0.7, 0, 1.3), (0.7, 0, 1.3), 0.04, 0.04, 6)
		for sx in (-1, 1):
			ball(sl["Marble"], (sx * 0.73, 0, 1.3), 0.08, 8, 4)
		ball(sl["Marble"], (0, 0, 1.62), 0.15, 10, 5)
		ring(sl["Gold"], 0.15, 0.022, 1.66, 12)
		lat(sl["Gold"], [(0.0, 1.74), (0.06, 1.75), (0.04, 1.8), (0.06, 1.85), (0.0, 1.9)], 8, 0, 0)
		target(sl, 0, 0.14, 1.12, 0.14)
	return fin("TrainDummy%d" % era, sl)


# ---------------------------------------------------------------- ArcheryButt: the face 1.2 m across, its centre 1.3 m, 1.9 m overall
def archery_butt(era):
	sl = Slots()

	def legs(slot, r=0.04):
		for sx in (-1, 1):
			limb(sl[slot], (sx * 0.55, 0.15, 0.018), (sx * 0.4, 0.0, 0.86), r, r * 0.85, 5)  # (a slanted end's rim dips by r*sin)
		limb(sl[slot], (0, -0.75, 0.018), (0, -0.14, 1.35), r, r * 0.85, 5)
		limb(sl[slot], (-0.44, 0.0, 0.66), (0.44, 0.0, 0.66), r * 0.85, r * 0.85, 5)

	if era == 1:
		# a round straw butt bound with rope on a timber tripod
		ydisc(sl["Straw"], 0, -0.15, 1.3, 0.6, 0.3, 14)
		for y in (-0.08, 0.08):
			hoop(sl["Rope"], 0, y, 1.3, 0.59, 0.62, 0.04, 14)
		legs("Wood")
		target(sl, 0, 0.15, 1.3, 0.45)
	elif era == 2:
		# a painted target board on painted legs, a pink rim
		ydisc(sl["Paint"], 0, -0.06, 1.3, 0.6, 0.12, 16)
		hoop(sl["Trim"], 0, 0.0, 1.3, 0.58, 0.62, 0.14, 16)
		legs("Paint", 0.045)
		for sx in (-1, 1):
			ball(sl["Trim"], (sx * 0.55, 0.15, 0.04), 0.04, 6, 3)
		target(sl, 0, 0.06, 1.3, 0.5)
	elif era == 3:
		# a straw boss in an iron hoop held in a square iron frame on a stone foot
		cbox(sl["Stone"], (0, -0.15, 0.12), (1.6, 0.6, 0.24), 0.03)
		ydisc(sl["Straw"], 0, -0.13, 1.3, 0.6, 0.26, 14)
		hoop(sl["Iron"], 0, 0.0, 1.3, 0.6, 0.63, 0.1, 14)
		for sx in (-1, 1):
			cbox(sl["Iron"], (sx * 0.7, 0, 1.07), (0.08, 0.08, 1.66), 0.01)
			box(sl["Iron"], (sx * 0.645, 0, 1.3), (0.05, 0.06, 0.06))
			bar(sl["Iron"], (sx * 0.7, -0.04, 0.9), (sx * 0.7, -0.4, 0.24), 0.05, 0.05)
			G.stud(sl["Iron"], (sx * 0.7, 0.04, 1.3), (0, 1, 0), 0.025)
		for z in (1.86, 0.66):
			cbox(sl["Iron"], (0, 0, z), (1.48, 0.08, 0.08), 0.01)
		target(sl, 0, 0.13, 1.3, 0.45)
	elif era == 4:
		# a canvas boss in a brass hoop on a steel frame and studded base, a lit bullseye, a copper cable to it
		cbox(sl["Steel"], (0, -0.15, 0.06), (1.6, 0.6, 0.12), 0.03)
		for x in (-0.7, 0.7):
			for y in (-0.38, 0.08):
				G.stud(sl["Brass"], (x, y, 0.12), (0, 0, 1), 0.025)
		ydisc(sl["Canvas"], 0, -0.12, 1.3, 0.6, 0.24, 14)
		hoop(sl["Brass"], 0, 0.0, 1.3, 0.6, 0.63, 0.1, 14)
		for sx in (-1, 1):
			cbox(sl["Steel"], (sx * 0.7, 0, 1.01), (0.09, 0.09, 1.78), 0.015)
			box(sl["Steel"], (sx * 0.645, 0, 1.3), (0.05, 0.06, 0.06))
			box(sl["Goo"], (sx * 0.7, 0.047, 0.7), (0.03, 0.012, 0.8))
		cbox(sl["Steel"], (0, 0, 1.86), (1.5, 0.09, 0.08), 0.015)
		poly_limb(sl["Copper"], [(0.4, -0.15, 0.12), (0.4, -0.2, 0.6), (0.2, -0.11, 1.1)], 0.02, 5)
		target(sl, 0, 0.12, 1.3, 0.45, glow=True)
	else:
		# a marble stand: a stepped base, two marble posts with gold caps, a straw boss in a gold rim
		cbox(sl["Marble"], (0, -0.1, 0.08), (1.6, 0.6, 0.16), 0.03)
		cbox(sl["Marble"], (0, -0.1, 0.2), (1.4, 0.45, 0.08), 0.02)
		box(sl["Gold"], (0, 0.202, 0.1), (1.5, 0.012, 0.04))
		ydisc(sl["Straw"], 0, -0.12, 1.3, 0.6, 0.24, 14)
		hoop(sl["Gold"], 0, 0.0, 1.3, 0.6, 0.64, 0.12, 16)
		for sx in (-1, 1):
			lat(sl["Marble"], [(0.0, 0.24), (0.1, 0.24), (0.08, 0.32), (0.07, 1.3), (0.0, 1.3)], 8, sx * 0.71, 0)
			lat(sl["Gold"], [(0.0, 1.3), (0.09, 1.3), (0.06, 1.38), (0.0, 1.42)], 8, sx * 0.71, 0)
		target(sl, 0, 0.12, 1.3, 0.5)
	return fin("ArcheryButt%d" % era, sl)


# ---------------------------------------------------------------- PunchBag: a frame 2.4 m, a bag 1.0 m long, 0.4 m across, 1.4 x 1.4 m
def punch_bag(era):
	sl = Slots()
	BY = 0.15  # the bag's line under the beam
	if era == 1:
		# a log post on crossed sole timbers with braces, a log beam, a rope hanger, a leather bag with rope bands
		box(sl["Wood"], (0, -0.6, 0.06), (1.4, 0.14, 0.12))
		box(sl["Wood"], (0, 0.0, 0.06), (0.14, 1.4, 0.12))
		limb(sl["Wood"], (0, -0.6, 0.12), (0, -0.6, 2.4), 0.08, 0.075, 6)
		limb(sl["Wood"], (0, -0.7, 2.3), (0, 0.3, 2.3), 0.07, 0.065, 6)
		limb(sl["Wood"], (0, -0.6, 1.8), (0, -0.1, 2.27), 0.04, 0.04, 5)
		for sx in (-1, 1):
			limb(sl["Wood"], (sx * 0.6, -0.6, 0.12), (sx * 0.05, -0.6, 0.6), 0.035, 0.035, 5)
		limb(sl["Wood"], (0, 0.6, 0.12), (0, -0.55, 0.9), 0.035, 0.035, 5)
		ring(sl["Rope"], 0.085, 0.02, 2.18, 8, 0, -0.6)
		hoop(sl["Rope"], 0, BY, 2.3, 0.065, 0.085, 0.04, 8, "x")
		limb(sl["Rope"], (0, BY, 2.23), (0, BY, 1.95), 0.018, 0.018, 4)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			limb(sl["Rope"], (0, BY, 1.95), (0.13 * math.cos(a), BY + 0.13 * math.sin(a), 1.74), 0.012, 0.012, 4)
		bag(sl, "Leather", "Rope", BY, 0.75, 1.75)
	elif era == 2:
		# a squared painted frame with pink braces and caps, an iron chain, a leather bag with pink bands
		cbox(sl["Paint"], (0, -0.6, 0.05), (1.4, 0.12, 0.1), 0.015)
		cbox(sl["Paint"], (0, 0.0, 0.05), (0.12, 1.4, 0.1), 0.015)
		cbox(sl["Paint"], (0, -0.6, 1.2), (0.12, 0.12, 2.2), 0.02)
		cbox(sl["Paint"], (0, -0.2, 2.32), (0.12, 1.0, 0.12), 0.02)
		cbox(sl["Trim"], (0, -0.6, 2.36), (0.16, 0.16, 0.08), 0.02)
		bar(sl["Trim"], (0, -0.6, 1.8), (0, -0.12, 2.27), 0.06, 0.06)
		for sx in (-1, 1):
			bar(sl["Trim"], (sx * 0.6, -0.6, 0.1), (sx * 0.06, -0.6, 0.6), 0.05, 0.05)
		bar(sl["Trim"], (0, 0.6, 0.1), (0, -0.54, 0.9), 0.05, 0.05)
		lat(sl["Iron"], [(0.0, 2.26), (0.04, 2.26), (0.04, 2.24), (0.0, 2.22)], 6, 0, BY)
		chain(sl["Iron"], 0, BY, 2.24, 1.85)
		lat(sl["Iron"], [(0.0, 1.75), (0.15, 1.75), (0.0, 1.86)], 8, 0, BY)
		bag(sl, "Leather", "Trim", BY, 0.75, 1.75)
	elif era == 3:
		# an iron frame on four stone feet, riveted braces, an iron chain, a leather bag with iron bands
		for x, y in ((-0.6, -0.6), (0.6, -0.6), (0, 0.6)):
			cbox(sl["Stone"], (x, y, 0.1), (0.24, 0.24, 0.2), 0.03)
		cbox(sl["Stone"], (0, -0.6, 0.14), (0.3, 0.3, 0.28), 0.03)
		box(sl["Iron"], (0, -0.6, 0.24), (1.3, 0.08, 0.08))
		box(sl["Iron"], (0, 0.0, 0.24), (0.08, 1.3, 0.08))
		cbox(sl["Iron"], (0, -0.6, 1.34), (0.1, 0.1, 2.12), 0.01)
		cbox(sl["Iron"], (0, -0.2, 2.35), (0.1, 1.0, 0.1), 0.01)
		bar(sl["Iron"], (0, -0.6, 1.8), (0, -0.12, 2.3), 0.05, 0.05)
		for p in ((0.05, -0.6, 1.8), (0.05, -0.12, 2.3), (0.05, -0.6, 2.35)):
			G.stud(sl["Iron"], p, (1, 0, 0), 0.025)
		chain(sl["Iron"], 0, BY, 2.3, 1.85)
		lat(sl["Iron"], [(0.0, 1.75), (0.15, 1.75), (0.0, 1.86)], 8, 0, BY)
		bag(sl, "Leather", "Iron", BY, 0.75, 1.75)
	elif era == 4:
		# a steel frame with brass collars and studs, a goo strip up the post, a brass chain, a leather bag with brass bands
		cbox(sl["Steel"], (0, -0.6, 0.04), (1.4, 0.14, 0.08), 0.02)
		cbox(sl["Steel"], (0, 0.0, 0.04), (0.14, 1.4, 0.08), 0.02)
		cbox(sl["Steel"], (0, -0.6, 1.24), (0.12, 0.12, 2.32), 0.02)
		cbox(sl["Steel"], (0, -0.2, 2.34), (0.12, 1.0, 0.12), 0.02)
		box(sl["Goo"], (0, -0.538, 1.2), (0.04, 0.012, 1.6))
		for z in (0.15, 2.2):
			cbox(sl["Brass"], (0, -0.6, z), (0.16, 0.16, 0.06), 0.015)
		bar(sl["Steel"], (0, -0.6, 1.8), (0, -0.12, 2.29), 0.06, 0.06)
		for x, y in ((-0.6, -0.6), (0.6, -0.6), (0, 0.6), (0, -0.6)):
			G.stud(sl["Brass"], (x, y, 0.08), (0, 0, 1), 0.03)
		chain(sl["Brass"], 0, BY, 2.28, 1.85)
		lat(sl["Brass"], [(0.0, 1.75), (0.15, 1.75), (0.0, 1.86)], 8, 0, BY)
		bag(sl, "Leather", "Brass", BY, 0.75, 1.75)
	else:
		# a marble column post on a marble foot, a gold beam and brace, a gold chain, a cloth bag with gold bands
		cbox(sl["Marble"], (0, -0.6, 0.06), (1.4, 0.3, 0.12), 0.03)
		cbox(sl["Marble"], (0, -0.05, 0.05), (0.3, 1.1, 0.1), 0.03)
		lat(sl["Marble"], [(0.0, 0.12), (0.12, 0.12), (0.12, 0.2), (0.08, 0.26), (0.075, 2.1), (0.11, 2.2), (0.12, 2.26), (0.0, 2.26)], 10, 0, -0.6)
		for z in (0.3, 2.12):
			lat(sl["Gold"], [(0.075, z - 0.025), (0.1, z - 0.02), (0.1, z + 0.02), (0.075, z + 0.025)], 10, 0, -0.6, loop=True)
		cbox(sl["Gold"], (0, -0.2, 2.33), (0.12, 1.0, 0.14), 0.02)
		bar(sl["Gold"], (0, -0.55, 1.8), (0, -0.12, 2.27), 0.05, 0.05)
		ball(sl["Gold"], (0, 0.3, 2.33), 0.07, 6, 3)
		chain(sl["Gold"], 0, BY, 2.26, 1.85)
		lat(sl["Gold"], [(0.0, 1.75), (0.15, 1.75), (0.0, 1.86)], 8, 0, BY)
		bag(sl, "Cloth", "Gold", BY, 0.75, 1.75)
	return fin("PunchBag%d" % era, sl)


# ---------------------------------------------------------------- HallRack: against the hall's wall, 2.1 m tall, 1.8 m wide, 0.4 m deep
def hall_rack(era):
	sl = Slots()
	p, a = P[era], A[era]
	z0 = 0.12 if era == 3 else 0.0
	for sx in (-1, 1):
		if era == 3:
			cbox(sl["Stone"], (sx * 0.85, -0.05, 0.06), (0.2, 0.3, 0.12), 0.02)
		cbox(sl[p], (sx * 0.85, -0.12, (z0 + 2.1) / 2), (0.1, 0.12, 2.1 - z0), 0.015)
		if era == 1:
			for z in (1.2, 1.55):
				ring(sl["Rope"], 0.07, 0.016, z + 0.05, 6, sx * 0.85, -0.12)
		elif era == 4:
			for z in (0.4, 1.0, 1.6):
				G.stud(sl["Brass"], (sx * 0.85, -0.06, z), (0, 1, 0), 0.025)
		elif era in (2, 5):
			box(sl[a], (sx * 0.85, -0.12, 1.98), (0.13, 0.15, 0.05))
			box(sl[a], (sx * 0.85, -0.12, z0 + 0.03), (0.13, 0.15, 0.06))
	cbox(sl[p], (0, -0.12, 2.03), (1.84, 0.14, 0.14), 0.02)
	cbox(sl[p], (0, 0.0, 0.15), (1.6, 0.4, 0.06), 0.015)
	for z in (1.2, 1.55):
		cbox(sl[p], (0, -0.04, z), (1.6, 0.16, 0.05), 0.01)
	if era == 4:
		box(sl["Glow"], (0, -0.04, 1.947), (1.5, 0.08, 0.012))
	elif era == 5:
		box(sl["Gold"], (0, 0.052, 2.03), (1.8, 0.012, 0.05))
	elif era == 3:
		for sx in (-1, 1):
			for z in (1.2, 1.55):
				box(sl["Iron"], (sx * 0.77, 0.045, z), (0.06, 0.012, 0.06))
	for x in (-0.7, -0.5, -0.3):
		spear(sl, "Wood", BLADE[era] if era > 2 else "Iron", a if era > 1 else "Rope", (x, 0.0, 0.18), (x, 0.0, 2.0))
	for x in (-0.02, 0.2):
		sword(sl, BLADE[era], GRIP[era], a if era > 1 else "Wood", (x, 0.0, 0.42), (x, 0.0, 1.47), (1, 0, 0), 0.225)
	bow = "Gold" if era == 5 else "Wood"
	arch_band(sl[bow], 0.45, 1.3, 0.22, 0.25, 0.065, 0.095, -1.3, 1.3, 10, 2.4)
	tip = 0.45 + 0.235 * math.cos(1.3)
	limb(sl["Rope"], (tip, 0.08, 1.3 - 0.578), (tip, 0.08, 1.3 + 0.578), 0.008, 0.008, 4)
	for z in (1.2, 1.55):
		x = 0.45 + 0.235 * math.cos(math.asin((z - 1.3) / 0.564))
		box(sl[a if era > 1 else "Wood"], (x, 0.07, z - 0.03), (0.05, 0.06, 0.03))
	return fin("HallRack%d" % era, sl)


# ---------------------------------------------------------------- Bleacher: three tiers, the top seat 1.3 m, 4 m wide, 2.4 m deep
HT = (0.43, 0.87, 1.3)


def tiers():
	# (front edge y, back edge y, seat top z) of each tier, the lowest at the front (+Y)
	return [(1.2 - 0.8 * k, 0.4 - 0.8 * k, HT[k]) for k in range(3)]


def stairs(z_off=0.0):
	pts = [(1.2, 0.0)]
	for yf, yb, h in tiers():
		pts += [(yf, h - 0.05 + z_off), (yb, h - 0.05 + z_off)]
	return pts + [(-1.2, 0.0)]


def bleacher(era):
	sl = Slots()
	T = tiers()
	if era == 1:
		# planks on logs: each tier two plank seats on two logs on log posts
		for yf, yb, h in T:
			for yy in (yf - 0.2, yf - 0.6):
				box(sl["Wood"], (0, yy, h - 0.025), (4.0, 0.36, 0.05))
				zl = h - 0.05 - 0.07
				limb(sl["Wood"], (-2.0, yy, zl), (2.0, yy, zl), 0.07, 0.07, 6)
				for x in (-1.8, 0.0, 1.8):
					limb(sl["Wood"], (x, yy, 0.0), (x, yy, zl - 0.06), 0.065, 0.06, 5)
				for x in (-1.8, 1.8):
					ring(sl["Rope"], 0.07, 0.015, zl - 0.09, 6, x, yy)
	elif era in (2, 4):
		# painted (2) or steel (4) stringers, two boards a tier; 2: pink nosing and a cushion runner; 4: glow under each
		# seat edge, brass hand rails at the back and up the sides
		p = P[era]
		for x in (-1.95, 0.0, 1.95):
			ext_x(sl[p], stairs(), x - 0.04, x + 0.04)
		for yf, yb, h in T:
			for yy in (yf - 0.2, yf - 0.6):
				cbox(sl[p], (0, yy, h - 0.025), (4.0, 0.38, 0.05), 0.01)
			if era == 2:
				box(sl["Trim"], (0, yf - 0.005, h - 0.025), (4.0, 0.03, 0.06))
				cbox(sl["Cushion"], (0, yf - 0.2, h + 0.03), (3.7, 0.3, 0.06), 0.02)
			else:
				box(sl["Glow"], (0, yf - 0.02, h - 0.06), (3.9, 0.012, 0.02))
		if era == 4:
			for x in (-1.9, -0.6, 0.6, 1.9):
				limb(sl["Brass"], (x, -1.15, 1.25), (x, -1.15, 2.2), 0.025, 0.025, 6)
			for z in (1.75, 2.2):
				limb(sl["Brass"], (-1.95, -1.15, z), (1.95, -1.15, z), 0.025, 0.025, 6)
			for sx in (-1, 1):
				pts = []
				for yf, yb, h in T:
					limb(sl["Brass"], (sx * 1.97, yf - 0.1, h), (sx * 1.97, yf - 0.1, h + 0.9), 0.022, 0.022, 6)
					pts.append((sx * 1.97, yf - 0.1, h + 0.9))
				pts.append((sx * 1.97, -1.15, 2.2))
				poly_limb(sl["Brass"], pts, 0.025, 6)
	else:
		# 3: stone tiers of four blocks each with timber seats and iron end straps; 5: marble tiers, gold riser bands and
		# rails, a cushion runner
		st = "Stone" if era == 3 else "Marble"
		for yf, yb, h in T:
			for i in range(4):
				cbox(sl[st], (-1.5 + 1.0 * i, (yf + yb) / 2 if h < 0.5 else (yf + yb) / 2, (h - 0.05) / 2), (1.0, 0.8, h - 0.05), 0.025)
			if era == 3:
				for yy in (yf - 0.2, yf - 0.58):
					cbox(sl["Wood"], (0, yy, h - 0.025), (3.96, 0.34, 0.05), 0.01)
				for sx in (-1, 1):
					box(sl["Iron"], (sx * 2.005, yf - 0.4, h - 0.12), (0.012, 0.6, 0.06))
			else:
				cbox(sl["Marble"], (0, yf - 0.4, h - 0.025), (4.0, 0.8, 0.05), 0.012)
				box(sl["Gold"], (0, yf + 0.006, h - 0.1), (4.0, 0.012, 0.04))
				cbox(sl["Cushion"], (0, yf - 0.2, h + 0.03), (3.7, 0.3, 0.06), 0.02)
		if era == 5:
			for x in (-1.9, -0.6, 0.6, 1.9):
				limb(sl["Gold"], (x, -1.15, 1.3), (x, -1.15, 2.2), 0.025, 0.025, 6)
				ball(sl["Gold"], (x, -1.15, 2.22), 0.04, 6, 3)
			limb(sl["Gold"], (-1.95, -1.15, 2.15), (1.95, -1.15, 2.15), 0.025, 0.025, 6)
			limb(sl["Gold"], (-1.95, -1.15, 1.72), (1.95, -1.15, 1.72), 0.02, 0.02, 6)
	return fin("Bleacher%d" % era, sl)


# ---------------------------------------------------------------- GearShed: 2.6 x 2.0 m, eaves 2.4 m, ridge 3.2 m, a door 2.1 m high to the front
WALL = {1: "Wood", 2: "Paint", 3: "Clay", 4: "Steel", 5: "Marble"}
ROOF = {1: "Straw", 2: "Shingle", 3: "Tiles", 4: "Steel", 5: "Glass"}


def shed_roof(m, ridge_u, oh, x0, x1, n=0, t=0.08, base=0.06, top=None):
	# a gable along X over the walls' line y = +-1.0 (eaves z 2.4): the underside rises to ridge_u; n courses of wedges
	k = ridge_u - 2.4
	y0, ze = 1.0 + oh, 2.4 - k * oh
	under = [(-y0, ze), (0.0, ridge_u), (y0, ze)]
	if top is None:
		top = []
		for i in range(n):
			a, b = -y0 + y0 * i / n, -y0 + y0 * (i + 1) / n
			za, zb = ze + (ridge_u - ze) * i / n, ze + (ridge_u - ze) * (i + 1) / n
			top += [(a, za + base + t), (b, zb + base)]
		top[-1] = (0.0, ridge_u + base)
	poly = under + [(-y, z) for y, z in top] + list(reversed(top))[1:]
	ext_x(m, poly, x0, x1)
	return ze


def gear_shed(era):
	sl = Slots()
	w, rf = sl[WALL[era]], sl[ROOF[era]]
	ridge_u = 2.95 if era == 1 else 3.06
	# walls 0.1 m: the back, two sides, the front in two piers and a lintel over a doorway 1.0 wide, 2.1 high
	if era != 4:
		box(w, (0, -0.95, 1.2), (2.6, 0.1, 2.4))
		for sx in (-1, 1):
			box(w, (sx * 1.25, 0, 1.2), (0.1, 1.8, 2.4))
			box(w, (sx * 0.9, 0.95, 1.2), (0.8, 0.1, 2.4))
			ext_x(w, [(-1.0, 2.4), (0.0, ridge_u), (1.0, 2.4)], sx * 1.25 - 0.05, sx * 1.25 + 0.05)
		box(w, (0, 0.95, 2.25), (1.0, 0.1, 0.3))
	floor = {1: "Wood", 2: "Wood", 3: "Stone", 4: "Steel", 5: "Marble"}[era]
	box(sl[floor], (0, 0, 0.025), (2.4, 1.8, 0.05))
	leaf = sl["Steel" if era == 4 else "Wood"]
	box(leaf, (0.475, 0.425, 1.06), (0.05, 0.95, 2.02))  # the door leaf, swung in against the right pier's inside
	if era == 1:
		# plank walls with battens, log corner posts, a timber door frame, a braced leaf, a thick thatch with a ridge roll
		for x in (-1.1, -0.9, -0.7, 0.7, 0.9, 1.1):
			box(w, (x, 1.01, 1.2), (0.06, 0.02, 2.36))
		for x in (-1.0, -0.6, -0.2, 0.2, 0.6, 1.0):
			box(w, (x, -1.01, 1.2), (0.06, 0.02, 2.36))
		for sx in (-1, 1):
			for y in (-0.6, -0.2, 0.2, 0.6):
				box(w, (sx * 1.31, y, 1.2), (0.02, 0.06, 2.36))
			for sy in (-1, 1):
				limb(w, (sx * 1.3, sy * 1.0, 0.0), (sx * 1.3, sy * 1.0, 2.4), 0.08, 0.075, 6)
			box(w, (sx * 0.53, 1.03, 1.05), (0.06, 0.06, 2.1))
		box(w, (0, 1.03, 2.13), (1.12, 0.06, 0.06))
		for z in (0.4, 1.7):
			box(leaf, (0.44, 0.425, z), (0.02, 0.88, 0.12))
		bar(leaf, (0.44, 0.82, 0.45), (0.44, 0.03, 1.65), 0.1, 0.02)
		top = [(-1.3, 2.235 + 0.14), (-0.65, 2.235 + 0.36 + 0.2), (0.0, 3.13)]
		shed_roof(rf, ridge_u, 0.3, -1.5, 1.5, top=top)
		limb(rf, (-1.55, 0, 3.12), (1.55, 0, 3.12), 0.1, 0.1, 6)
		for x in (-1.0, 0.0, 1.0):
			poly_limb(sl["Rope"], [(x, -0.9, 2.62), (x, -0.45, 2.94), (x, 0.0, 3.23), (x, 0.45, 2.94), (x, 0.9, 2.62)], 0.018, 4)
	elif era == 2:
		# painted walls, pink corner boards, door frame and barge boards, a shingle roof with a pink ridge
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Trim"], (sx * 1.27, sy * 0.99, 1.2), (0.1, 0.06, 2.4))
				box(sl["Trim"], (sx * 1.29, sy * 0.97, 1.2), (0.06, 0.1, 2.4))
			box(sl["Trim"], (sx * 0.54, 1.02, 1.05), (0.08, 0.04, 2.1))
			box(sl["Trim"], (sx * 0.9, 1.01, 0.08), (0.8, 0.02, 0.16))
		box(sl["Trim"], (0, 1.02, 2.15), (1.16, 0.04, 0.08))
		ze = shed_roof(rf, ridge_u, 0.2, -1.45, 1.45, n=4)
		limb(sl["Trim"], (-1.5, 0, ridge_u + 0.1), (1.5, 0, ridge_u + 0.1), 0.07, 0.07, 6)
		for sx in (-1, 1):
			for sy in (-1, 1):
				bar(sl["Trim"], (sx * 1.47, sy * 1.2, ze + 0.06), (sx * 1.47, 0.0, ridge_u + 0.1), 0.04, 0.1)
		box(sl["Trim"], (0.44, 0.425, 1.06), (0.02, 0.8, 0.04))
	elif era == 3:
		# brick walls with stone quoins, a stone plinth course and lintel, a red tile roof with a stone ridge, iron hinges
		for sx in (-1, 1):
			for sy in (-1, 1):
				for i in range(6):
					lx, ly = (0.34, 0.2) if i % 2 else (0.2, 0.34)
					box(sl["Stone"], (sx * (1.3 - lx / 2 + 0.02), sy * (1.0 - ly / 2 + 0.02), 0.2 + 0.4 * i), (lx, ly, 0.36))
		box(sl["Stone"], (0, -1.0, 0.12), (2.5, 0.06, 0.24))
		for sx in (-1, 1):
			box(sl["Stone"], (sx * 0.9, 1.0, 0.12), (0.8, 0.06, 0.24))
			box(sl["Stone"], (sx * 1.3, 0, 0.12), (0.06, 1.7, 0.24))
			box(sl["Stone"], (sx * 0.56, 1.01, 1.05), (0.12, 0.04, 2.1))
		box(sl["Stone"], (0, 1.02, 2.25), (1.3, 0.06, 0.3))
		ze = shed_roof(rf, ridge_u, 0.2, -1.45, 1.45, n=6, t=0.06)
		limb(sl["Stone"], (-1.5, 0, ridge_u + 0.09), (1.5, 0, ridge_u + 0.09), 0.09, 0.09, 6)
		for z in (0.35, 1.75):
			box(sl["Iron"], (0.44, 0.7, z), (0.02, 0.4, 0.06))
			G.stud(sl["Iron"], (0.43, 0.6, z), (-1, 0, 0), 0.02)
		ball(sl["Iron"], (0.44, 0.05, 1.05), 0.03, 6, 3)
	elif era == 4:
		# a steel frame: corner and door posts, steel panels below and glass above, a transom with a goo strip over the
		# door, a ribbed steel roof with a brass ridge, brass rivets
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(w, (sx * 1.23, sy * 0.93, 1.2), (0.14, 0.14, 2.4), 0.02)
				for z in (0.3, 1.2, 2.1):
					G.stud(sl["Brass"], (sx * 1.23, sy * 1.0, z), (0, sy, 0), 0.025)
			cbox(w, (sx * 0.53, 0.93, 1.2), (0.1, 0.14, 2.4), 0.015)
			box(w, (sx * 0.87, 0.95, 0.6), (0.6, 0.06, 1.2))
			box(sl["Glass"], (sx * 0.87, 0.95, 1.75), (0.6, 0.04, 1.1))
			box(w, (sx * 1.25, 0, 0.6), (0.06, 1.72, 1.2))
			box(sl["Glass"], (sx * 1.25, 0, 1.75), (0.04, 1.72, 1.1))
			box(sl["Brass"], (sx * 0.87, 0.985, 1.2), (0.6, 0.012, 0.04))
			ext_x(w, [(-1.0, 2.4), (0.0, ridge_u), (1.0, 2.4)], sx * 1.25 - 0.05, sx * 1.25 + 0.05)
		box(w, (0, -0.95, 0.6), (2.32, 0.06, 1.2))
		box(sl["Glass"], (0, -0.95, 1.75), (2.32, 0.04, 1.1))
		for sy in (-1, 1):
			box(w, (0, sy * 0.95, 2.35), (2.6, 0.1, 0.1))
		for sx in (-1, 1):
			box(w, (sx * 1.25, 0, 2.35), (0.1, 1.9, 0.1))
		box(w, (0, 0.95, 2.2), (0.96, 0.08, 0.2))
		box(sl["Glow"], (0, 0.996, 2.2), (0.8, 0.012, 0.05))
		box(sl["Glass"], (0.44, 0.425, 1.4), (0.012, 0.5, 0.6))
		shed_roof(rf, ridge_u, 0.2, -1.45, 1.45, n=4, t=0.05)
		limb(sl["Brass"], (-1.5, 0, ridge_u + 0.08), (1.5, 0, ridge_u + 0.08), 0.06, 0.06, 6)
		for sx in (-1, 1):
			ball(sl["Brass"], (sx * 1.5, 0, ridge_u + 0.08), 0.08, 6, 3)
	else:
		# marble walls on a marble plinth, corner pilasters with gold capitals, a gold door frame, a blue glass roof with
		# gold eaves, barge boards, ridge and finials
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(w, (sx * 1.3, sy * 1.0, 1.2), (0.22, 0.22, 2.4), 0.02)
				box(sl["Gold"], (sx * 1.3, sy * 1.0, 2.33), (0.26, 0.26, 0.08))
			box(w, (sx * 0.9, 1.0, 0.1), (0.8, 0.08, 0.2))
			box(w, (sx * 1.3, 0, 0.1), (0.08, 1.8, 0.2))
			box(sl["Gold"], (sx * 0.55, 1.015, 1.07), (0.08, 0.04, 2.14))
		box(w, (0, -1.0, 0.1), (2.4, 0.08, 0.2))
		box(sl["Gold"], (0, 1.015, 2.16), (1.18, 0.04, 0.08))
		ze = shed_roof(rf, ridge_u, 0.2, -1.45, 1.45, n=5, t=0.06)
		limb(sl["Gold"], (-1.5, 0, ridge_u + 0.1), (1.5, 0, ridge_u + 0.1), 0.06, 0.06, 6)
		for sx in (-1, 1):
			ball(sl["Gold"], (sx * 1.5, 0, ridge_u + 0.12), 0.08, 6, 3)
			for sy in (-1, 1):
				bar(sl["Gold"], (sx * 1.47, sy * 1.2, ze + 0.06), (sx * 1.47, 0.0, ridge_u + 0.1), 0.04, 0.1)
		for sy in (-1, 1):
			limb(sl["Gold"], (-1.45, sy * 1.2, ze + 0.07), (1.45, sy * 1.2, ze + 0.07), 0.035, 0.035, 6)
		for z in (0.35, 1.75):
			box(sl["Gold"], (0.44, 0.7, z), (0.02, 0.4, 0.06))
	return fin("GearShed%d" % era, sl)


PIECES = []
for _n, _f in (("StrengthRig", strength_rig), ("AgilityRig", agility_rig), ("RestStation", rest_station), ("GearStand", gear_stand),
		("TrainDummy", train_dummy), ("ArcheryButt", archery_butt), ("PunchBag", punch_bag), ("HallRack", hall_rack),
		("Bleacher", bleacher), ("GearShed", gear_shed)):
	PIECES += [("%s%d" % (_n, e), (lambda f=_f, e=e: f(e))) for e in (1, 2, 3, 4, 5)]

ONLY = os.environ.get("TRAINING_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]


def report():
	import json
	with open(G.OUT + "pieces.json") as fh:
		rep = json.load(fh)
	lines = []
	for name, _ in sorted(rep.items()):
		if not any(name.startswith(n) for n in ("StrengthRig", "AgilityRig", "RestStation", "GearStand", "TrainDummy", "ArcheryButt",
				"PunchBag", "HallRack", "Bleacher", "GearShed")):
			continue
		v = rep[name]
		lo, hi = [1e9] * 3, [-1e9] * 3
		for o in v["objects"].values():
			for i in range(3):
				lo[i] = min(lo[i], o["centre_studs_xyz"][i] - o["size_studs_xyz"][i] / 2)
				hi[i] = max(hi[i], o["centre_studs_xyz"][i] + o["size_studs_xyz"][i] / 2)
		print("[training] %s: %d triangles, size m (x, y up, z) = %.2f x %.2f x %.2f, foot y %.3f, slots %s" % (name, v["triangles"],
			(hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[1] / S, ",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	with open(G.OUT + "training_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (-1, 0, 0.2), "right": (1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True)
	report()
