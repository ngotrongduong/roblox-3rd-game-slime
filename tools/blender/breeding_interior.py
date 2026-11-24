# The Breeding House's new things, one of each an era (the owner, 2026-11-24: redo the breeding house's inside and yard per
# era, each item made properly, at real size): BreedNest, FeedStation, EggCare, SlimeBed, WarmLamp, WaterTrough, EggShelf,
# NurseryBed, BroodShelter, each 1-5. Eras: 1 hamlet (thatch, rough timber, straw, rope, clay), 2 painted (cream wood, pink
# trim), 3 town (dressed stone, red tile, iron), 4 slime tech (riveted steel, brass, copper, goo glass), 5 capital (marble,
# gold, blue glass). Built through granary_pieces.build (one object a material slot `{Piece}_{Slot}`, the game paints it).
# Builders work in METRES (a player is 5 studs = 1.75 m, 1 m = 2.86 studs); `fin` turns them into studs (1 Blender unit =
# 1 stud, Z up, the front on +Y = Roblox -Z, every foot's middle at the origin).
# Run: tools/blender/breeding_interior.ps1 (BREEDING_ONLY=Name,Name builds only those). Out: art/models/granary/blender/
# (+ breeding_rows.txt: the Config.LibraryKit rows).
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
for k, v in {"Wood": (0.62, 0.42, 0.24), "Trim": (0.95, 0.6, 0.7), "Straw": (0.9, 0.78, 0.4), "Brass": (0.78, 0.62, 0.28),
		"Water": (0.36, 0.72, 0.95), "Paint": (0.97, 0.92, 0.8), "Clay": (0.78, 0.4, 0.27), "Cushion": (0.95, 0.6, 0.7),
		"Cloth": (0.6, 0.75, 0.95), "Egg2": (0.69, 0.9, 0.85), "Hay": (0.88, 0.76, 0.38), "Goo": (0.45, 1.0, 0.4),
		"Cloud": (0.97, 0.97, 1.0), "Shingle": (0.9, 0.55, 0.62), "Leaf": (0.36, 0.62, 0.22)}.items():
	G.COL.setdefault(k, v)
ANG = {"Water": 20, "Goo": 30, "Straw": 30, "Hay": 30, "Cushion": 50, "Cloud": 70, "Egg": 60, "Egg2": 60, "Rope": 40, "Cloth": 50}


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


# ---------------------------------------------------------------- shapes
def frame(d, ref=None):
	d = Vector(d).normalized()
	up = Vector(ref) if ref is not None else (Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0)))
	s = d.cross(up)
	if s.length < 1e-4:
		s = d.cross(Vector((1, 0, 0)))
	s.normalize()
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


def ring(m, R, r, z, sides=10, x=0.0, y=0.0):
	# a thin ring of diamond section (a band, a hoop, a rope coil)
	lat(m, [(R - r, z), (R, z + r), (R + r, z), (R, z - r)], sides, x, y, loop=True)


def shell(m, outer, inner, sides=12, R=1.0, zo=0.0, x=0.0, y=0.0):
	# a bowl: `outer` from its bottom pole (r 0) up to the rim, `inner` from the rim down to the floor's pole (r 0); closed
	prof = [(p[0] * R, p[1] + zo) + tuple(p[2:]) for p in outer + inner]
	lat(m, prof, sides, x, y)


def puck(m, r, z0, z1, sides=10, x=0.0, y=0.0):
	# a flat closed disc (a water surface, a pad)
	lat(m, [(0.0, z0), (r, z0), (r, z1), (0.0, z1)], sides, x, y)


def ext_x(m, poly, x0, x1):
	# an outline of (y, z) points pushed along X from x0 to x1
	k = len(poly)
	i = m.add([(x0, y, z) for y, z in poly] + [(x1, y, z) for y, z in poly])
	m.f.append(tuple(range(i, i + k)))
	m.f.append(tuple(range(i + 2 * k - 1, i + k - 1, -1)))
	for j in range(k):
		j2 = (j + 1) % k
		m.f.append((i + j, i + j2, i + k + j2, i + k + j))


def egg(m, x, y, z, s=1.0, sides=5):
	# a slime egg 0.2 m wide, 0.26 m high, its foot at z
	lat(m, [(0.0, z), (0.08 * s, z + 0.03 * s), (0.1 * s, z + 0.12 * s), (0.07 * s, z + 0.21 * s), (0.0, z + 0.26 * s)], sides, x, y)


def cup(m, x, y, z):
	# a straw cup an egg sits in
	lat(m, [(0.0, z), (0.1, z + 0.015), (0.115, z + 0.06), (0.085, z + 0.05)], 5, x, y)


def wheel(m, cx, cy, cz, R, w=0.04, spokes=6, sides=10):
	# a cart wheel, axis along X
	rng = G.lathe(m, [(R - 0.045, -w), (R, -w), (R, w), (R - 0.045, w)], sides, loop=True)
	G.xform(m, rng, lambda p: (cx + p[2], cy + p[0], cz + p[1]))
	for k in range(spokes):
		a = TAU * k / spokes
		limb(m, (cx, cy, cz), (cx, cy + (R - 0.04) * math.cos(a), cz + (R - 0.04) * math.sin(a)), 0.014, 0.011, 4)
	ball(m, (cx, cy, cz), 0.055, 6, 3)


def stud_ring(m, R, z, n, r=0.025, x=0.0, y=0.0, off=0.0):
	for k in range(n):
		a = TAU * (k + off) / n
		G.stud(m, (x + R * math.cos(a), y + R * math.sin(a), z), (math.cos(a), math.sin(a), 0.0), r)


def squash_y(m, rng, k):
	G.xform(m, rng, lambda p: (p[0], p[1] * k, p[2]))


# ---------------------------------------------------------------- BreedNest: 2.0 m across, the rim 0.55 m, hollow open
def breed_nest(era):
	sl = Slots()
	if era == 1:
		# a ring of ten rough logs 0.15 m high, a woven straw bowl, twigs bound on with rope
		for k in range(10):
			a = TAU * (k + 0.5) / 10
			box(sl["Wood"], (0.83 * math.cos(a), 0.83 * math.sin(a), 0.085), (0.5, 0.34, 0.17), a + PI / 2 + 0.05 * (k % 3 - 1))
		shell(sl["Straw"], [(0.0, 0.15), (0.66, 0.15), (0.88, 0.3, 0.015), (0.97, 0.46, 0.015), (0.94, 0.55)],
			[(0.82, 0.55), (0.78, 0.5), (0.62, 0.4), (0.0, 0.385)])
		ring(sl["Rope"], 0.9, 0.035, 0.53)
		ring(sl["Rope"], 0.955, 0.03, 0.38)
		for k in range(16):
			a = TAU * k / 16
			b = a + 0.3
			limb(sl["Wood"], (0.94 * math.cos(a), 0.94 * math.sin(a), 0.27 + 0.03 * (k % 3)),
				(0.97 * math.cos(b), 0.97 * math.sin(b), 0.6 - 0.02 * (k % 2)), 0.016, 0.012, 4)
	elif era == 2:
		# a painted round plinth with a pink band, a woven basket, a pink cushion lining
		shell(sl["Paint"], [(0.0, 0.0), (1.0, 0.0), (1.0, 0.13), (0.95, 0.16)], [(0.7, 0.16), (0.0, 0.16)])
		lat(sl["Trim"], [(0.99, 0.04), (1.04, 0.07), (1.04, 0.11), (0.99, 0.14)], 12, 0, 0, loop=True)
		shell(sl["Straw"], [(0.0, 0.16), (0.66, 0.16), (0.88, 0.3, 0.015), (0.97, 0.45, 0.015), (0.94, 0.54)],
			[(0.84, 0.54), (0.82, 0.46), (0.66, 0.3), (0.0, 0.24)])
		shell(sl["Cushion"], [(0.0, 0.26), (0.56, 0.28), (0.72, 0.4), (0.8, 0.5), (0.76, 0.57)], [(0.68, 0.55), (0.6, 0.43), (0.0, 0.385)])
		ring(sl["Rope"], 0.95, 0.03, 0.4)
	elif era == 3:
		# a dressed stone ring basin, a straw lining, an iron band with rivets
		lat(sl["Stone"], [(0.0, 0.0), (1.0, 0.0), (1.0, 0.27), (0.97, 0.28), (0.97, 0.5), (0.93, 0.5), (0.8, 0.5), (0.8, 0.2), (0.0, 0.2)], 12, 0, 0)
		for k in range(12):
			a = TAU * (k + 0.5) / 12
			box(sl["Stone"], (0.9 * math.cos(a), 0.9 * math.sin(a), 0.525), (0.2, 0.52, 0.05), a)
			if k % 2 == 0:
				box(sl["Stone"], (0.99 * math.cos(a + 0.26), 0.99 * math.sin(a + 0.26), 0.14), (0.05, 0.02, 0.28), a + 0.26)
		shell(sl["Straw"], [(0.0, 0.2), (0.62, 0.22), (0.77, 0.34), (0.79, 0.5)], [(0.72, 0.53), (0.55, 0.41), (0.0, 0.385)])
		lat(sl["Iron"], [(0.99, 0.25), (1.04, 0.25), (1.04, 0.33), (0.99, 0.33)], 12, 0, 0, loop=True)
		stud_ring(sl["Iron"], 1.04, 0.29, 8, 0.03)
	elif era == 4:
		# a riveted steel cradle on an iron plate, a glowing goo heat ring round its belly, a brass rim
		lat(sl["Iron"], [(0.0, 0.0), (0.88, 0.0), (0.92, 0.04), (0.8, 0.13), (0.0, 0.13)], 12, 0, 0)
		shell(sl["Steel"], [(0.0, 0.12), (0.7, 0.12), (0.9, 0.25), (0.98, 0.42), (0.96, 0.5)], [(0.88, 0.5), (0.86, 0.43), (0.7, 0.39), (0.0, 0.385)])
		ring(sl["Goo"], 0.945, 0.05, 0.31)
		ring(sl["Brass"], 0.93, 0.045, 0.5)
		stud_ring(sl["Brass"], 0.975, 0.41, 12, 0.026)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			limb(sl["Brass"], (0.92 * math.cos(a), 0.92 * math.sin(a), 0.2), (0.96 * math.cos(a), 0.96 * math.sin(a), 0.5), 0.02, 0.02, 4)
	else:
		# a marble bowl on a stepped foot, gold rim and belly band, a blue cushion
		shell(sl["Marble"], [(0.0, 0.0), (1.0, 0.0), (1.0, 0.05), (0.88, 0.1), (0.62, 0.12), (0.82, 0.2), (0.96, 0.36), (0.98, 0.49), (0.94, 0.54)],
			[(0.82, 0.54), (0.8, 0.42), (0.62, 0.28), (0.0, 0.25)])
		ring(sl["Gold"], 0.9, 0.04, 0.54)
		lat(sl["Gold"], [(0.97, 0.26), (1.0, 0.28), (1.0, 0.34), (0.97, 0.36)], 12, 0, 0, loop=True)
		lat(sl["Gold"], [(1.01, 0.01), (1.04, 0.03), (1.01, 0.07)], 12, 0, 0, loop=True)
		shell(sl["Cushion"], [(0.0, 0.27), (0.56, 0.3), (0.74, 0.42), (0.8, 0.5), (0.75, 0.56)], [(0.66, 0.54), (0.55, 0.41), (0.0, 0.385)])
	return fin("BreedNest%d" % era, sl)


# ---------------------------------------------------------------- FeedStation: 1.2 m wide, 1.0-1.3 m high
def feed_station(era):
	sl = Slots()
	if era == 1:
		# a stump 0.46 m with a staved bucket (0.38 m, rope bands, rope handle) and a scoop; a plank trough beside (1.07 m high)
		lat(sl["Wood"], [(0.0, 0.0), (0.44, 0.0, 0.03), (0.34, 0.1), (0.3, 0.4), (0.31, 0.46), (0.0, 0.46)], 8, -0.25, 0)
		shell(sl["Wood"], [(0.0, 0.46), (0.19, 0.46), (0.23, 0.82), (0.25, 0.84)], [(0.215, 0.84), (0.19, 0.52), (0.0, 0.5)], 10, x=-0.25)
		lat(sl["Straw"], [(0.0, 0.8), (0.2, 0.78), (0.2, 0.8), (0.0, 0.88)], 8, -0.25, 0)
		ring(sl["Rope"], 0.215, 0.018, 0.58, 10, -0.25)
		ring(sl["Rope"], 0.235, 0.018, 0.76, 10, -0.25)
		arch_band(sl["Rope"], -0.25, 0.84, 0.21, 0.235, -0.012, 0.012, 0.0, PI, 6)
		limb(sl["Wood"], (-0.27, 0.03, 0.86), (-0.04, 0.2, 0.5), 0.016, 0.016, 4)
		lat(sl["Wood"], [(0.0, 0.46), (0.05, 0.47), (0.065, 0.5), (0.0, 0.5)], 6, -0.02, 0.21)
		for sx in (-1, 1):
			box(sl["Wood"], (0.4 + sx * 0.22, 0.0, 0.05), (0.07, 0.3, 0.1))
			box(sl["Wood"], (0.4 + sx * 0.285, 0.0, 0.2), (0.03, 0.3, 0.14))
		box(sl["Wood"], (0.4, 0.0, 0.12), (0.6, 0.3, 0.03))
		for sy in (-1, 1):
			box(sl["Wood"], (0.4, sy * 0.145, 0.2), (0.6, 0.03, 0.14))
		blob(sl["Straw"], (0.4, 0.0, 0.2), 0.25, 0.11, 0.07, 8, 3)
	elif era == 2:
		# a painted hay rack feeder 1.2 x 0.45 x 1.25 m: a trough on four legs, slats leaning back, pink rails
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(sl["Paint"], [(0.0, 0.0), (0.045, 0.0), (0.04, 0.08), (0.055, 0.14), (0.05, 0.45), (0.0, 0.45)], 6, sx * 0.55, sy * 0.19)
		box(sl["Paint"], (0, 0, 0.47), (1.2, 0.45, 0.04))
		for sy in (-1, 1):
			box(sl["Paint"], (0, sy * 0.21, 0.6), (1.2, 0.03, 0.24))
		for sx in (-1, 1):
			box(sl["Paint"], (sx * 0.585, 0, 0.6), (0.03, 0.45, 0.24))
		box(sl["Trim"], (0, 0.23, 0.55), (1.24, 0.015, 0.07))
		box(sl["Hay"], (0, 0, 0.67), (1.1, 0.34, 0.05))
		for sx in (-1, 1):
			limb(sl["Paint"], (sx * 0.56, -0.2, 0.7), (sx * 0.56, -0.28, 1.22), 0.03, 0.03, 4)
		for k in range(9):
			x = -0.5 + 1.0 * k / 8
			bar(sl["Paint"], (x, -0.12, 0.72), (x, -0.27, 1.2), 0.03, 0.03)
		box(sl["Trim"], (0, -0.28, 1.24), (1.2, 0.07, 0.06))
		box(sl["Paint"], (0, -0.2, 0.74), (1.1, 0.04, 0.04))
		blob(sl["Hay"], (0, -0.2, 0.98), 0.5, 0.1, 0.27, 8, 3)
	elif era == 3:
		# a stone grain trough 1.2 x 0.5 x 0.35 m, a stone hopper on two stone posts to 1.22 m, iron bands
		for sy in (-1, 1):
			cbox(sl["Stone"], (0, sy * 0.2, 0.175), (1.2, 0.1, 0.35), 0.02)
		for sx in (-1, 1):
			cbox(sl["Stone"], (sx * 0.55, 0, 0.175), (0.1, 0.3, 0.35), 0.02)
		box(sl["Stone"], (0, 0, 0.06), (1.0, 0.3, 0.12))
		box(sl["Straw"], (0, 0, 0.22), (1.0, 0.3, 0.2))
		for sx in (-1, 1):
			cbox(sl["Stone"], (sx * 0.25, -0.2, 0.62), (0.13, 0.13, 0.5), 0.02)
			box(sl["Iron"], (sx * 0.5, 0.255, 0.18), (0.05, 0.012, 0.36))
		lat(sl["Stone"], [(0.09, 0.55), (0.1, 0.75), (0.36, 1.0), (0.38, 1.22), (0.34, 1.22), (0.32, 1.0), (0.07, 0.76), (0.07, 0.55)], 4, 0, -0.2,
			loop=True, phase=PI / 4)
		lat(sl["Iron"], [(0.355, 1.04), (0.4, 1.04), (0.4, 1.1), (0.355, 1.1)], 4, 0, -0.2, loop=True, phase=PI / 4)
		box(sl["Iron"], (0, -0.1, 0.5), (0.2, 0.03, 0.14))
		bar(sl["Iron"], (0, -0.2, 0.57), (0, 0.0, 0.34), 0.1, 0.03)
	elif era == 4:
		# a steel auto-feeder: base 1.2 x 0.5 x 0.35, a steel column, a brass hopper to 1.28 m, a goo window, a copper feed pipe
		cbox(sl["Steel"], (0, 0, 0.175), (1.2, 0.5, 0.35), 0.04)
		box(sl["Iron"], (0, 0.08, 0.35), (1.0, 0.24, 0.02))
		stud_ring(sl["Brass"], 0.0, 0.0, 0)
		for sx in (-1, 1):
			for k in range(3):
				G.stud(sl["Brass"], (sx * 0.5 + 0.0, 0.25, 0.08 + 0.1 * k), (0, 1, 0), 0.025)
		lat(sl["Steel"], [(0.0, 0.35), (0.25, 0.35), (0.25, 0.85), (0.0, 0.85)], 10, 0, -0.12)
		lat(sl["Brass"], [(0.26, 0.85), (0.27, 0.9), (0.46, 1.2), (0.47, 1.28), (0.43, 1.28), (0.42, 1.2), (0.23, 0.92)], 10, 0, -0.12, loop=True)
		ring(sl["Brass"], 0.255, 0.025, 0.5, 10, 0, -0.12)
		box(sl["Glass"], (0, 0.05, 0.62), (0.2, 0.03, 0.34))
		box(sl["Goo"], (0, 0.07, 0.62), (0.13, 0.025, 0.26))
		lat(sl["Brass"], [(0.0, 0.1), (0.1, 0.1), (0.14, 0.16), (0.14, 0.35)], 8, 0, 0.14)
		limb(sl["Copper"], (0.25, -0.12, 0.7), (0.4, 0.0, 0.7), 0.025, 0.025, 5)
		limb(sl["Copper"], (0.4, 0.0, 0.7), (0.4, 0.0, 0.4), 0.025, 0.025, 5)
		ball(sl["Brass"], (0.4, 0.0, 0.7), 0.03, 6, 3)
	else:
		# a marble and gold goo feeder fountain: a basin 1.2 m across, 0.45 m, a column, a gold-rimmed upper bowl, a gold spout (1.3 m)
		shell(sl["Marble"], [(0.0, 0.0), (0.5, 0.0), (0.6, 0.1), (0.62, 0.4), (0.6, 0.45)], [(0.52, 0.45), (0.5, 0.32), (0.0, 0.3)], 14)
		puck(sl["Goo"], 0.51, 0.36, 0.39, 14)
		ring(sl["Gold"], 0.57, 0.035, 0.45, 14)
		lat(sl["Gold"], [(0.595, 0.14), (0.64, 0.16), (0.64, 0.22), (0.605, 0.24)], 14, 0, 0, loop=True)
		lat(sl["Marble"], [(0.0, 0.3), (0.22, 0.3), (0.12, 0.42), (0.09, 0.75), (0.2, 0.84), (0.34, 0.9), (0.36, 0.96), (0.3, 0.96),
			(0.26, 0.92), (0.0, 0.9)], 10, 0, 0)
		puck(sl["Goo"], 0.27, 0.92, 0.95, 10)
		ring(sl["Gold"], 0.35, 0.025, 0.96, 10)
		lat(sl["Gold"], [(0.0, 0.94), (0.08, 0.97), (0.05, 1.08), (0.07, 1.14), (0.04, 1.22), (0.0, 1.3)], 8, 0, 0)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			c, s = math.cos(a), math.sin(a)
			poly_limb(sl["Goo"], [(0.03 * c, 0.03 * s, 1.12), (0.16 * c, 0.16 * s, 1.1), (0.27 * c, 0.27 * s, 0.97)], 0.012)
	return fin("FeedStation%d" % era, sl)


# ---------------------------------------------------------------- EggCare: 1.0-1.2 m high
def egg_care(era):
	sl = Slots()
	if era == 1:
		# an egg basket (0.8 m across the handle, to 1.13 m) on a little wooden stand 0.64 m high
		for sx in (-1, 1):
			for sy in (-1, 1):
				limb(sl["Wood"], (sx * 0.33, sy * 0.25, 0.0), (sx * 0.22, sy * 0.16, 0.62), 0.03, 0.026, 5)
		for sy in (-1, 1):
			box(sl["Wood"], (0, sy * 0.17, 0.5), (0.5, 0.04, 0.04))
		for sx in (-1, 1):
			box(sl["Wood"], (sx * 0.23, 0, 0.5), (0.04, 0.3, 0.04))
		for k in range(3):
			box(sl["Wood"], (0, -0.14 + 0.14 * k, 0.645), (0.56, 0.12, 0.03))
		shell(sl["Straw"], [(0.0, 0.66), (0.2, 0.66), (0.33, 0.78, 0.012), (0.39, 0.93, 0.012), (0.37, 1.0)],
			[(0.32, 1.0), (0.29, 0.9), (0.15, 0.76), (0.0, 0.72)], 10)
		ring(sl["Rope"], 0.37, 0.018, 0.86, 10)
		arch_band(sl["Straw"], 0.0, 0.98, 0.34, 0.39, -0.015, 0.015, 0.0, PI, 8, 0.4)
		for k in range(4):
			a = TAU * k / 4 + 0.6
			egg(sl["Egg"], 0.13 * math.cos(a), 0.13 * math.sin(a), 0.74)
		egg(sl["Egg"], 0.0, 0.0, 0.78)
	elif era == 2:
		# a painted egg crate 0.9 x 0.6 m on four legs (1.02 m high): slatted sides, pink corner posts and rim, straw and six eggs
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(sl["Paint"], [(0.0, 0.0), (0.04, 0.0), (0.035, 0.1), (0.05, 0.2), (0.045, 0.6), (0.0, 0.6)], 6, sx * 0.4, sy * 0.25)
				box(sl["Trim"], (sx * 0.44, sy * 0.29, 0.82), (0.05, 0.05, 0.4))
		box(sl["Paint"], (0, 0, 0.62), (0.9, 0.6, 0.04))
		for z in (0.68, 0.8):
			for sy in (-1, 1):
				box(sl["Paint"], (0, sy * 0.29, z), (0.84, 0.025, 0.09))
			for sx in (-1, 1):
				box(sl["Paint"], (sx * 0.43, 0, z), (0.025, 0.54, 0.09))
		box(sl["Hay"], (0, 0, 0.66), (0.82, 0.54, 0.05))
		for k in range(3):
			for j in range(2):
				egg(sl["Egg"], -0.25 + 0.25 * k, -0.13 + 0.26 * j, 0.68)
		for sy in (-1, 1):
			box(sl["Trim"], (0, sy * 0.29, 1.03), (0.94, 0.05, 0.04))
		for sx in (-1, 1):
			box(sl["Trim"], (sx * 0.44, 0, 1.03), (0.05, 0.54, 0.04))
	elif era == 3:
		# an iron-wheeled egg cart 0.64 wide, 1.0 long, handles to 1.05 m: wooden bed, two iron wheels (0.72 m), straw and eggs
		box(sl["Wood"], (0, 0, 0.5), (0.64, 1.0, 0.04))
		for sx in (-1, 1):
			box(sl["Wood"], (sx * 0.31, 0, 0.62), (0.03, 1.0, 0.2))
			wheel(sl["Iron"], sx * 0.39, 0.1, 0.36, 0.36)
		for sy in (-1, 1):
			box(sl["Wood"], (0, sy * 0.485, 0.62), (0.58, 0.03, 0.2))
		limb(sl["Iron"], (-0.39, 0.1, 0.36), (0.39, 0.1, 0.36), 0.025, 0.025, 5)
		box(sl["Iron"], (0, 0.1, 0.45), (0.64, 0.05, 0.05))
		box(sl["Straw"], (0, 0, 0.55), (0.58, 0.94, 0.06))
		for k in range(5):
			egg(sl["Egg"], -0.14 + 0.14 * (k % 3) + 0.07 * (k // 3), -0.2 + 0.3 * (k // 3) + 0.1 * (k % 2), 0.58)
		for sx in (-1, 1):
			bar(sl["Iron"], (sx * 0.28, -0.4, 0.55), (sx * 0.28, -0.98, 1.05), 0.04, 0.04)
			box(sl["Iron"], (sx * 0.28, -0.98, 1.06), (0.05, 0.1, 0.04))
		bar(sl["Iron"], (-0.28, -0.98, 1.06), (0.28, -0.98, 1.06), 0.04, 0.04)
		limb(sl["Wood"], (0.0, 0.5, 0.5), (0.0, 0.62, 0.0), 0.03, 0.03, 4)
		box(sl["Wood"], (0.0, 0.62, 0.02), (0.3, 0.05, 0.04))
	elif era == 4:
		# an egg scanner desk 1.0 x 0.6 m, top at 0.85, screen to 1.28 m: a brass scanning ring over an egg, a goo screen
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Iron"], (sx * 0.45, sy * 0.25, 0.4), (0.07, 0.07, 0.8))
			box(sl["Iron"], (sx * 0.45, 0, 0.2), (0.05, 0.5, 0.05))
		cbox(sl["Steel"], (0, 0, 0.83), (1.0, 0.6, 0.06), 0.02)
		cbox(sl["Steel"], (0.25, 0.0, 0.5), (0.4, 0.5, 0.3), 0.02)
		for k in range(3):
			stud_ring(sl["Brass"], 0.0, 0.0, 0)
		G.stud(sl["Brass"], (0.25, 0.26, 0.5), (0, 1, 0), 0.04)
		limb(sl["Steel"], (0, -0.2, 0.86), (0, -0.2, 1.0), 0.03, 0.03, 6)
		cbox(sl["Steel"], (0, -0.2, 1.08), (0.7, 0.07, 0.4), 0.025)
		box(sl["Goo"], (0, -0.162, 1.08), (0.6, 0.012, 0.3))
		box(sl["Glow"], (-0.15, -0.155, 1.12), (0.18, 0.01, 0.03))
		lat(sl["Steel"], [(0.0, 0.86), (0.2, 0.86), (0.2, 0.9), (0.0, 0.9)], 10, -0.25, 0.1)
		ring(sl["Brass"], 0.16, 0.022, 1.1, 10, -0.25, 0.1)
		for k in range(3):
			a = TAU * k / 3 + 0.5
			limb(sl["Brass"], (-0.25 + 0.16 * math.cos(a), 0.1 + 0.16 * math.sin(a), 0.9), (-0.25 + 0.16 * math.cos(a), 0.1 + 0.16 * math.sin(a), 1.1),
				0.014, 0.014, 4)
		egg(sl["Egg"], -0.25, 0.1, 0.9)
		egg(sl["Egg"], 0.3, 0.1, 0.86, 0.9)
		lat(sl["Steel"], [(0.0, 0.86), (0.1, 0.86), (0.08, 0.89), (0.0, 0.89)], 8, 0.3, 0.1)
	else:
		# a marble egg pod 1.18 m high: a marble plate on three gold legs, a pink cushion, a glass dome with a gold ring and knob
		for k in range(3):
			a = TAU * k / 3
			c, s = math.cos(a), math.sin(a)
			poly_limb(sl["Gold"], [(0.42 * c, 0.42 * s, 0.0), (0.36 * c, 0.36 * s, 0.25), (0.28 * c, 0.28 * s, 0.56)], 0.028, 5)
			ball(sl["Gold"], (0.42 * c, 0.42 * s, 0.03), 0.045, 6, 3)
		lat(sl["Marble"], [(0.0, 0.55), (0.42, 0.55), (0.47, 0.6), (0.42, 0.66), (0.0, 0.66)], 12, 0, 0)
		ring(sl["Gold"], 0.46, 0.025, 0.605, 12)
		lat(sl["Cushion"], [(0.0, 0.66), (0.34, 0.66), (0.33, 0.72), (0.0, 0.76)], 10, 0, 0)
		for k in range(3):
			a = TAU * k / 3 + 0.4
			egg(sl["Egg"], 0.14 * math.cos(a), 0.14 * math.sin(a), 0.72, 0.9)
		lat(sl["Glass"], [(0.45, 0.66), (0.44, 0.8), (0.38, 0.97), (0.22, 1.1), (0.0, 1.14), (0.0, 1.12), (0.2, 1.07), (0.36, 0.95), (0.42, 0.8), (0.43, 0.66)],
			12, 0, 0, loop=True)
		ring(sl["Gold"], 0.45, 0.028, 0.675, 12)
		ball(sl["Gold"], (0.0, 0.0, 1.16), 0.045, 6, 3)
	return fin("EggCare%d" % era, sl)


# ---------------------------------------------------------------- SlimeBed: 2.0 x 1.5 m, 0.5-0.8 m high
def slime_bed(era):
	sl = Slots()
	if era == 1:
		# a straw pile 0.62 m high in a frame of two rows of logs (2.0 x 1.5 m), tied with rope
		for z in (0.1, 0.26):
			for sy in (-1, 1):
				limb(sl["Wood"], (-1.0, sy * 0.72, z), (1.0, sy * 0.72, z), 0.085, 0.085, 6)
			for sx in (-1, 1):
				limb(sl["Wood"], (sx * 0.95, -0.72, z + 0.02), (sx * 0.95, 0.72, z + 0.02), 0.075, 0.075, 6)
		for c in ((-0.45, 0.0, 0.3, 0.55, 0.62, 0.3), (0.45, 0.05, 0.3, 0.55, 0.6, 0.3), (0.0, -0.1, 0.4, 0.6, 0.5, 0.26), (0.0, 0.3, 0.3, 0.7, 0.4, 0.22)):
			blob(sl["Straw"], c[:3], c[3], c[4], c[5], 8, 3)
		for x in (-0.5, 0.5):
			pts = [(x, 0.8 * math.sin(PI * (k / 8 - 0.5)) , 0.3 + 0.36 * math.cos(PI * (k / 8 - 0.5)) ** 0.7) for k in range(9)]
			poly_limb(sl["Rope"], [(p[0], p[1] * 0.9, p[2]) for p in pts], 0.022, 4)
		for sx in (-1, 1):
			ring(sl["Rope"], 0.0, 0.0, 0.0, 3) if False else None
			limb(sl["Rope"], (sx * 0.95, -0.74, 0.1), (sx * 0.95, -0.74, 0.34), 0.026, 0.026, 4)
			limb(sl["Rope"], (sx * 0.95, 0.74, 0.1), (sx * 0.95, 0.74, 0.34), 0.026, 0.026, 4)
	elif era == 2:
		# a cushion pile on a low painted bed (2.0 x 1.5, headboard to 0.8 m): pink trim, a mattress and two pillows
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(sl["Paint"], [(0.0, 0.0), (0.055, 0.0), (0.045, 0.06), (0.065, 0.12), (0.06, 0.2), (0.0, 0.2)], 6, sx * 0.93, sy * 0.68)
		for sy in (-1, 1):
			box(sl["Paint"], (0, sy * 0.72, 0.28), (2.0, 0.06, 0.26))
		for sx in (-1, 1):
			box(sl["Paint"], (sx * 0.97, 0, 0.28), (0.06, 1.5, 0.26))
		box(sl["Paint"], (0, 0, 0.17), (1.9, 1.4, 0.04))
		box(sl["Trim"], (0, 0.735, 0.31), (2.0, 0.015, 0.06))
		box(sl["Paint"], (0, -0.72, 0.5), (2.0, 0.06, 0.56))
		prism(sl["Trim"], [(-1.0, 0.78), (1.0, 0.78), (1.0, 0.82), (-1.0, 0.82)], -0.78, -0.66)
		arch_band(sl["Trim"], 0.0, 0.5, 0.6, 0.66, -0.76, -0.68, 0.0, PI, 8, 0.12)
		cbox(sl["Cushion"], (0, 0.02, 0.37), (1.84, 1.34, 0.2), 0.07)
		blob(sl["Cushion"], (-0.45, -0.4, 0.55), 0.35, 0.22, 0.12, 8, 3)
		blob(sl["Cushion"], (0.45, -0.4, 0.55), 0.35, 0.22, 0.12, 8, 3)
		blob(sl["Cushion"], (0.0, 0.2, 0.52), 0.8, 0.28, 0.1, 8, 3)
	elif era == 3:
		# a small trampoline on a stone frame, 2.0 x 1.5 m oval, the ring at 0.5 m on four stone feet, iron springs and band
		rng = G.lathe(sl["Stone"], [(0.9, 0.5), (1.0, 0.57), (0.9, 0.64), (0.8, 0.57)], 16, loop=True)
		squash_y(sl["Stone"], rng, 0.75)
		rng = G.lathe(sl["Iron"], [(0.985, 0.5), (1.03, 0.5), (1.03, 0.58), (0.985, 0.58)], 16, loop=True)
		squash_y(sl["Iron"], rng, 0.75)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Stone"], (sx * 0.72, sy * 0.48, 0.25), (0.26, 0.26, 0.5), 0.03)
		rng = G.lathe(sl["Cloth"], [(0.0, 0.5), (0.68, 0.55), (0.68, 0.59), (0.0, 0.54)], 16)
		squash_y(sl["Cloth"], rng, 0.75)
		for k in range(14):
			a = TAU * k / 14
			c, s = math.cos(a), math.sin(a)
			poly_limb(sl["Iron"], [(0.68 * c, 0.68 * s * 0.75, 0.57), (0.74 * c, 0.74 * s * 0.75, 0.6), (0.8 * c, 0.8 * s * 0.75, 0.57)], 0.011, 4)
	elif era == 4:
		# a padded steel slime bed (2.0 x 1.5, 0.7 m): steel frame on iron legs, a padded top, a goo-glow edge, brass corners
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Iron"], (sx * 0.9, sy * 0.65, 0.1), (0.12, 0.12, 0.2))
				ball(sl["Brass"], (sx * 0.96, sy * 0.71, 0.4), 0.06, 6, 3)
		cbox(sl["Steel"], (0, 0, 0.31), (2.0, 1.5, 0.22), 0.05)
		cbox(sl["Cushion"], (0, 0.0, 0.52), (1.86, 1.36, 0.22), 0.09)
		for sy in (-1, 1):
			box(sl["Goo"], (0, sy * 0.755, 0.34), (1.9, 0.02, 0.04))
		for sx in (-1, 1):
			box(sl["Goo"], (sx * 1.005, 0, 0.34), (0.02, 1.4, 0.04))
		cbox(sl["Steel"], (0, -0.7, 0.5), (2.0, 0.1, 0.4), 0.03)
		for k in range(7):
			G.stud(sl["Brass"], (-0.9 + 0.3 * k, -0.65, 0.62), (0, 1, 0), 0.025)
		for k in range(6):
			G.stud(sl["Brass"], (-0.75 + 0.3 * k, 0.755, 0.27), (0, 1, 0), 0.022)
	else:
		# a floating cloud bed (2.0 x 1.5, 0.8 m): puffs of cloud with a pink cushion, a small marble foot under it
		lat(sl["Marble"], [(0.0, 0.0), (0.36, 0.0), (0.38, 0.04), (0.24, 0.1), (0.1, 0.18), (0.1, 0.26), (0.18, 0.28), (0.0, 0.28)], 10, 0, 0)
		ring(sl["Gold"], 0.38, 0.025, 0.04, 10)
		lat(sl["Gold"], [(0.1, 0.13), (0.14, 0.15), (0.14, 0.19), (0.1, 0.21)], 10, 0, 0, loop=True)
		for c in ((-0.6, -0.05, 0.5, 0.42, 0.42, 0.2), (0.58, 0.0, 0.5, 0.44, 0.42, 0.2), (0.0, 0.05, 0.48, 0.6, 0.52, 0.2),
				(-0.25, -0.4, 0.52, 0.42, 0.34, 0.19), (0.3, 0.42, 0.5, 0.42, 0.34, 0.19), (-0.4, 0.4, 0.5, 0.36, 0.3, 0.18),
				(0.1, -0.42, 0.5, 0.42, 0.3, 0.19), (0.75, -0.3, 0.48, 0.26, 0.24, 0.16), (-0.8, 0.3, 0.48, 0.26, 0.24, 0.16)):
			blob(sl["Cloud"], c[:3], c[3], c[4], c[5], 8, 3)
		blob(sl["Cushion"], (0.0, 0.0, 0.64), 0.72, 0.52, 0.09, 8, 3)
		blob(sl["Cushion"], (-0.45, -0.25, 0.72), 0.28, 0.18, 0.08, 8, 3)
		for k in range(3):
			ball(sl["Gold"], (-0.4 + 0.4 * k, 0.3 - 0.15 * (k % 2), 0.72), 0.03, 5, 2)
	return fin("SlimeBed%d" % era, sl)


# ---------------------------------------------------------------- WarmLamp: 2.0-2.4 m high, foot about 0.8 m
def warm_lamp(era):
	sl = Slots()
	if era == 1:
		# an oil lantern (0.3 m) hanging by a rope from the hooked arm of a rough post (2.25 m), crossed foot 0.8 m
		limb(sl["Wood"], (0, 0, 0.0), (0, 0, 2.25), 0.065, 0.055, 6)
		box(sl["Wood"], (0, 0, 0.05), (0.8, 0.13, 0.1))
		box(sl["Wood"], (0, 0, 0.14), (0.13, 0.8, 0.1))
		for a in (0, PI / 2, PI, 3 * PI / 2):
			limb(sl["Wood"], (0.34 * math.cos(a), 0.34 * math.sin(a), 0.1), (0.06 * math.cos(a), 0.06 * math.sin(a), 0.5), 0.022, 0.022, 4)
		bar(sl["Wood"], (0, 0, 2.12), (0.55, 0, 2.18), 0.07, 0.07)
		limb(sl["Wood"], (0, 0, 1.82), (0.42, 0, 2.15), 0.03, 0.03, 4)
		poly_limb(sl["Iron"], [(0.55, 0, 2.2), (0.56, 0, 2.3), (0.5, 0, 2.34), (0.46, 0, 2.28)], 0.012)
		limb(sl["Rope"], (0.5, 0, 2.17), (0.5, 0, 1.98), 0.012, 0.012, 4)
		lat(sl["Iron"], [(0.0, 1.66), (0.09, 1.66), (0.1, 1.7), (0.1, 1.73)], 6, 0.5, 0)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			limb(sl["Iron"], (0.5 + 0.09 * math.cos(a), 0.09 * math.sin(a), 1.7), (0.5 + 0.09 * math.cos(a), 0.09 * math.sin(a), 1.93), 0.01, 0.01, 4)
		lat(sl["Iron"], [(0.12, 1.93), (0.1, 1.97), (0.0, 2.04), (0.0, 1.97)], 6, 0.5, 0, loop=False)
		ring(sl["Iron"], 0.1, 0.012, 1.7, 6, 0.5, 0)
		ball(sl["Glow"], (0.5, 0, 1.82), 0.075, 6, 3)
		for sx in (-1, 1):
			pass
	elif era == 2:
		# a painted heat lamp (2.2 m): round foot 0.84 m, pole, curved arm, a pink shade over a warm bulb
		lat(sl["Paint"], [(0.0, 0.0), (0.4, 0.0), (0.42, 0.05), (0.3, 0.12), (0.09, 0.22), (0.06, 0.35), (0.06, 1.9), (0.08, 1.95), (0.0, 1.95)], 10, 0, 0)
		ring(sl["Trim"], 0.4, 0.03, 0.05, 10)
		lat(sl["Trim"], [(0.065, 0.9), (0.1, 0.92), (0.1, 0.98), (0.065, 1.0)], 8, 0, 0, loop=True)
		poly_limb(sl["Paint"], [(0, 0, 1.92), (0.12, 0, 2.12), (0.3, 0, 2.2), (0.45, 0, 2.17)], 0.03, 5)
		ball(sl["Trim"], (0, 0, 1.97), 0.06, 6, 3)
		shell(sl["Trim"], [(0.0, 2.27), (0.12, 2.25), (0.27, 2.12), (0.31, 2.02)], [(0.28, 2.02), (0.11, 2.1), (0.0, 2.2)], 10, x=0.45)
		ring(sl["Paint"], 0.3, 0.014, 2.03, 10, 0.45, 0)
		ball(sl["Glow"], (0.45, 0, 2.05), 0.075, 6, 3)
	elif era == 3:
		# a cast-iron warming stove 1.3 m on a stone plinth (0.8 m, 0.34 m), glowing door, a pipe to 2.2 m
		lat(sl["Stone"], [(0.0, 0.0), (0.4, 0.0), (0.4, 0.3), (0.35, 0.34), (0.0, 0.34)], 8, 0, 0)
		lat(sl["Iron"], [(0.0, 0.34), (0.3, 0.34), (0.34, 0.5), (0.36, 0.9), (0.28, 1.12), (0.18, 1.24), (0.0, 1.26)], 8, 0, 0)
		ring(sl["Iron"], 0.355, 0.025, 0.46, 8)
		ring(sl["Iron"], 0.365, 0.025, 0.86, 8)
		box(sl["Iron"], (0, 0.335, 0.62), (0.32, 0.05, 0.38))
		box(sl["Glow"], (0, 0.362, 0.64), (0.2, 0.02, 0.22))
		box(sl["Iron"], (0.13, 0.372, 0.62), (0.025, 0.02, 0.1))
		lat(sl["Iron"], [(0.0, 1.22), (0.11, 1.22), (0.08, 1.3), (0.07, 1.32)], 8, 0, 0)
		limb(sl["Iron"], (0, 0, 1.3), (0, 0, 2.15), 0.07, 0.07, 8)
		for z in (1.5, 1.85):
			lat(sl["Iron"], [(0.07, z), (0.1, z), (0.1, z + 0.05), (0.07, z + 0.05)], 8, 0, 0, loop=True)
		lat(sl["Iron"], [(0.0, 2.13), (0.12, 2.13), (0.12, 2.18), (0.0, 2.24)], 8, 0, 0)
		lat(sl["Iron"], [(0.36, 0.5), (0.4, 0.5), (0.4, 0.54), (0.36, 0.54)], 8, 0, 0, loop=True)
	elif era == 4:
		# a monitor pole 2.25 m, foot 0.8 m: a goo screen, a brass heat dish hanging forward at the top, a copper cable
		lat(sl["Steel"], [(0.0, 0.0), (0.4, 0.0), (0.4, 0.05), (0.15, 0.12), (0.075, 0.25), (0.075, 2.2), (0.0, 2.2)], 10, 0, 0)
		stud_ring(sl["Brass"], 0.34, 0.06, 6, 0.025)
		lat(sl["Brass"], [(0.08, 0.5), (0.11, 0.52), (0.11, 0.58), (0.08, 0.6)], 8, 0, 0, loop=True)
		cbox(sl["Steel"], (0, 0.14, 1.35), (0.4, 0.08, 0.3), 0.02)
		box(sl["Goo"], (0, 0.185, 1.35), (0.33, 0.012, 0.22))
		box(sl["Glow"], (-0.08, 0.192, 1.4), (0.12, 0.008, 0.025))
		limb(sl["Steel"], (0, 0.0, 1.35), (0, 0.1, 1.35), 0.04, 0.04, 5)
		bar(sl["Steel"], (0, 0, 2.15), (0, 0.32, 2.15), 0.08, 0.08)
		lat(sl["Brass"], [(0.3, 2.2), (0.26, 2.1), (0.1, 2.03), (0.0, 2.02), (0.0, 2.06), (0.08, 2.07), (0.24, 2.14), (0.27, 2.2)], 12, 0, 0.32, loop=True)
		ring(sl["Brass"], 0.3, 0.025, 2.2, 12, 0, 0.32)
		ball(sl["Glow"], (0, 0.32, 2.1), 0.065, 6, 3)
		poly_limb(sl["Copper"], [(0.075, 0.0, 0.2), (0.1, 0.05, 0.3), (0.09, 0.1, 1.3)], 0.014, 4)
		limb(sl["Copper"], (0.08, 0.0, 1.5), (0.08, 0.0, 2.1), 0.014, 0.014, 4)
	else:
		# a gold and marble beacon (2.35 m, foot 0.8 m): a marble column on a stepped foot, gold bands, a gold cup with a blue glow crystal
		lat(sl["Marble"], [(0.0, 0.0), (0.4, 0.0), (0.4, 0.08), (0.3, 0.14), (0.16, 0.26), (0.12, 0.45), (0.12, 1.45), (0.17, 1.55), (0.19, 1.62), (0.0, 1.62)], 10, 0, 0)
		for z, r in ((0.3, 0.14), (0.8, 0.125), (1.4, 0.13)):
			lat(sl["Gold"], [(r, z), (r + 0.035, z), (r + 0.035, z + 0.05), (r, z + 0.05)], 10, 0, 0, loop=True)
		ring(sl["Gold"], 0.4, 0.025, 0.05, 10)
		lat(sl["Gold"], [(0.0, 1.62), (0.15, 1.64), (0.24, 1.74), (0.3, 1.9), (0.27, 1.9), (0.2, 1.76), (0.0, 1.72)], 10, 0, 0)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			c, s = math.cos(a), math.sin(a)
			poly_limb(sl["Gold"], [(0.28 * c, 0.28 * s, 1.88), (0.2 * c, 0.2 * s, 2.1), (0.05 * c, 0.05 * s, 2.28)], 0.014, 4)
		lat(sl["Glow"], [(0.0, 1.8), (0.14, 1.98), (0.15, 2.1), (0.0, 2.3)], 6, 0, 0)
		ball(sl["Gold"], (0.0, 0.0, 2.31), 0.045, 6, 3)
	return fin("WarmLamp%d" % era, sl)


# ---------------------------------------------------------------- WaterTrough: 2.0 long (X), 0.6 high, 0.6 wide, Water its own slot
def water_trough(era):
	sl = Slots()
	if era == 1:
		# a hollowed log 0.56 m thick (top at 0.6) on two wooden blocks, a rope band at each end
		zc, R, Ri = 0.32, 0.28, 0.2
		out = [(R * math.cos(math.radians(a)), zc + R * math.sin(math.radians(a))) for a in range(150, 391, 30)]
		zi = zc + 0.05
		inn = [(Ri * math.cos(math.radians(a)), zi + Ri * math.sin(math.radians(a))) for a in range(30, -211, -30)]
		ext_x(sl["Wood"], out + inn, -1.0, 1.0)
		wl = [(-0.012 + (Ri - 0.012) * math.cos(math.radians(a)), 0) for a in ()]
		zw = zi - 0.03
		pts = [((Ri - 0.012) * math.cos(math.radians(a)), zi + (Ri - 0.012) * math.sin(math.radians(a))) for a in range(-10, -171, -20)]
		ext_x(sl["Water"], pts, -0.92, 0.92)
		for sx in (-1, 1):
			plug = [(Ri * math.cos(math.radians(a)), zi + Ri * math.sin(math.radians(a))) for a in range(30, -211, -30)]
			ext_x(sl["Wood"], plug, sx * 0.92 - 0.04 if sx > 0 else -1.0, sx * 1.0 if sx > 0 else -0.88)
			box(sl["Wood"], (sx * 0.7, 0, 0.06), (0.24, 0.5, 0.12), 0.15 * sx)
			ring(sl["Rope"], 0.0, 0.0, 0.0, 3) if False else None
			poly_limb(sl["Rope"], [(sx * 0.82, 0.29 * math.cos(math.radians(a)) * 1.02, zc + 0.29 * math.sin(math.radians(a))) for a in range(150, 391, 30)], 0.016, 4)
	elif era == 2:
		# painted wood, 0.07 m planks, pink rim and corner posts, a plank floor
		ext_x(sl["Paint"], [(-0.3, 0.52), (-0.3, 0.1), (-0.26, 0.06), (0.26, 0.06), (0.3, 0.1), (0.3, 0.52), (0.23, 0.52), (0.23, 0.14), (-0.23, 0.14), (-0.23, 0.52)],
			-1.0, 1.0)
		for sx in (-1, 1):
			box(sl["Paint"], (sx * 0.965, 0, 0.35), (0.07, 0.46, 0.5))
			for sy in (-1, 1):
				box(sl["Trim"], (sx * 0.93, sy * 0.28, 0.3), (0.12, 0.08, 0.6))
				box(sl["Trim"], (sx * 0.75, 0, 0.0), (0.1, 0.5, 0.0)) if False else None
		for sy in (-1, 1):
			box(sl["Trim"], (0, sy * 0.275, 0.56), (2.0, 0.07, 0.08))
		for sx in (-1, 1):
			box(sl["Trim"], (sx * 0.965, 0, 0.56), (0.08, 0.5, 0.08))
		box(sl["Trim"], (0, 0.305, 0.3), (1.6, 0.012, 0.06))
		for sx in (-1, 1):
			box(sl["Paint"], (sx * 0.7, 0, 0.03), (0.16, 0.5, 0.06))
		box(sl["Water"], (0, 0, 0.36), (1.86, 0.42, 0.36))
	elif era == 3:
		# stone: 0.1 m walls of dressed blocks, iron straps and rivets, a stone sill
		cbox(sl["Stone"], (0, 0, 0.08), (2.0, 0.6, 0.16), 0.02)
		for sy in (-1, 1):
			for k in range(4):
				cbox(sl["Stone"], (-0.75 + 0.5 * k, sy * 0.25, 0.38), (0.5, 0.1, 0.44), 0.015)
		for sx in (-1, 1):
			cbox(sl["Stone"], (sx * 0.95, 0, 0.38), (0.1, 0.4, 0.44), 0.015)
		box(sl["Water"], (0, 0, 0.3), (1.8, 0.4, 0.28))
		for sx in (-0.6, 0.6):
			box(sl["Iron"], (sx, 0, 0.6), (0.06, 0.62, 0.025))
			for sy in (-1, 1):
				box(sl["Iron"], (sx, sy * 0.305, 0.38), (0.06, 0.012, 0.44))
				G.stud(sl["Iron"], (sx, sy * 0.312, 0.46), (0, sy, 0), 0.025)
				G.stud(sl["Iron"], (sx, sy * 0.312, 0.3), (0, sy, 0), 0.025)
	elif era == 4:
		# riveted steel (a bevelled tub on iron legs), a brass rolled rim and rivets, a brass tap on the end with a valve
		ext_x(sl["Steel"], [(-0.3, 0.55), (-0.3, 0.2), (-0.24, 0.14), (0.24, 0.14), (0.3, 0.2), (0.3, 0.55), (0.26, 0.55), (0.26, 0.22), (0.22, 0.18),
			(-0.22, 0.18), (-0.26, 0.22), (-0.26, 0.55)], -1.0, 1.0)
		for sx in (-1, 1):
			box(sl["Steel"], (sx * 0.98, 0, 0.36), (0.04, 0.52, 0.44))
			for sy in (-1, 1):
				box(sl["Iron"], (sx * 0.8, sy * 0.22, 0.07), (0.1, 0.1, 0.14))
			box(sl["Iron"], (sx * 0.8, 0, 0.12), (0.08, 0.5, 0.05))
		for sy in (-1, 1):
			ext_x(sl["Brass"], [(sy * 0.24, 0.55), (sy * 0.33, 0.55), (sy * 0.33, 0.6), (sy * 0.24, 0.6)], -1.0, 1.0)
			for k in range(9):
				G.stud(sl["Brass"], (-0.9 + 0.225 * k, sy * 0.305, 0.36), (0, sy, 0), 0.022)
		for sx in (-1, 1):
			ext_x(sl["Brass"], [(-0.33, 0.55), (0.33, 0.55), (0.33, 0.6), (-0.33, 0.6)], sx * 1.0 - 0.04 if sx > 0 else -1.04, sx * 1.04 if sx > 0 else -0.96) if False else None
		box(sl["Water"], (0, 0, 0.36), (1.9, 0.4, 0.3))
		# the tap on the +X end: a pipe out of the wall, an elbow down, a valve wheel
		poly_limb(sl["Brass"], [(1.0, 0.0, 0.45), (1.2, 0.0, 0.45)], 0.04, 6)
		poly_limb(sl["Brass"], [(1.2, 0.0, 0.45), (1.2, 0.0, 0.3)], 0.04, 6)
		ball(sl["Brass"], (1.2, 0.0, 0.45), 0.05, 6, 3)
		limb(sl["Brass"], (1.1, 0.0, 0.45), (1.1, 0.0, 0.56), 0.015, 0.015, 4)
		box(sl["Brass"], (1.1, 0.0, 0.57), (0.02, 0.1, 0.02))
	else:
		# marble: a moulded tub with a gold rim band and gold gadroon band, a gold spout on the end wall
		ext_x(sl["Marble"], [(-0.3, 0.56), (-0.3, 0.2), (-0.26, 0.12), (-0.18, 0.04), (0.18, 0.04), (0.26, 0.12), (0.3, 0.2), (0.3, 0.56), (0.22, 0.56),
			(0.22, 0.2), (0.18, 0.14), (-0.18, 0.14), (-0.22, 0.2), (-0.22, 0.56)], -1.0, 1.0)
		for sx in (-1, 1):
			box(sl["Marble"], (sx * 0.96, 0, 0.36), (0.08, 0.46, 0.5))
		for sy in (-1, 1):
			ext_x(sl["Gold"], [(sy * 0.21, 0.56), (sy * 0.32, 0.56), (sy * 0.32, 0.6), (sy * 0.21, 0.6)], -1.02, 1.02)
			ext_x(sl["Gold"], [(sy * 0.3, 0.3), (sy * 0.325, 0.3), (sy * 0.325, 0.36), (sy * 0.3, 0.36)], -1.0, 1.0)
		for sx in (-1, 1):
			box(sl["Gold"], (sx * 1.02, 0, 0.58), (0.06, 0.66, 0.04))
		box(sl["Water"], (0, 0, 0.35), (1.88, 0.42, 0.3))
		# the spout at the -X end: a gold boss, a pipe with a flared lip over the water
		lat(sl["Gold"], [(0.0, 0.0), (0.12, 0.0), (0.1, 0.04), (0.0, 0.06)], 8, 0, 0) if False else None
		G.lat(sl["Gold"], [(0.0, 0.0)] + [(0, 0)] * 0, 3, 0, 0) if False else None
		poly_limb(sl["Gold"], [(-1.0, 0.0, 0.47), (-1.14, 0.0, 0.5), (-1.14, 0.0, 0.62)], 0.045, 6)
		ball(sl["Gold"], (-1.14, 0.0, 0.5), 0.06, 6, 3)
		poly_limb(sl["Gold"], [(-1.14, 0.0, 0.62), (-0.95, 0.0, 0.66), (-0.8, 0.0, 0.6)], 0.04, 6)
		lat(sl["Gold"], [(0.0, 0.0)], 3, 0, 0) if False else None
		G.lat(sl["Gold"], [(0.06, 0.0), (0.0, 0.0)], 3, 0, 0) if False else None
		ball(sl["Gold"], (-0.8, 0.0, 0.595), 0.05, 6, 3)
	return fin("WaterTrough%d" % era, sl)


# ---------------------------------------------------------------- EggShelf: 3.0 m long (X), 2.2 m high, 0.5 m deep (back at -Y)
def egg_shelf(era):
	sl = Slots()
	P = {1: "Wood", 2: "Paint", 3: "Stone", 4: "Steel", 5: "Marble"}[era]
	zs = (0.42, 1.04, 1.66)
	if era == 1:
		# rough timber: four posts, uneven boards, back planks, a roof board, rope at the corners
		for x in (-1.45, 0.0, 1.45):
			for y in (-0.2, 0.2):
				box(sl["Wood"], (x, y, 1.1), (0.12, 0.1, 2.2), 0.04 * (x > 0))
		for k in range(14):
			box(sl["Wood"], (-1.4 + 2.8 * (k + 0.5) / 14, -0.235, 1.1 + 0.01 * (k % 3)), (0.2, 0.03, 2.1 - 0.02 * (k % 4)))
		for z in zs:
			box(sl["Wood"], (0, 0.0, z), (3.0, 0.5, 0.05))
		box(sl["Wood"], (0, 0, 2.18), (3.1, 0.56, 0.06))
		for x in (-1.45, 1.45):
			ring(sl["Rope"], 0.0, 0.0, 0.0, 3) if False else None
			box(sl["Rope"], (x, 0.255, 1.04), (0.07, 0.015, 0.12))
			box(sl["Rope"], (x, 0.255, 1.66), (0.07, 0.015, 0.12))
	elif era == 2:
		# a painted cupboard: side panels, back, a cornice with scallops and a pink skirt, pink shelf edges
		for sx in (-1, 1):
			box(sl["Paint"], (sx * 1.46, 0.0, 1.1), (0.08, 0.5, 2.2))
			box(sl["Trim"], (sx * 1.46, 0.255, 1.1), (0.1, 0.012, 2.2))
		box(sl["Paint"], (0, -0.23, 1.1), (2.9, 0.04, 2.1))
		for z in zs:
			box(sl["Paint"], (0, 0.0, z), (2.9, 0.46, 0.05))
			box(sl["Trim"], (0, 0.235, z), (2.9, 0.012, 0.07))
		box(sl["Paint"], (0, 0, 0.12), (3.0, 0.5, 0.24))
		box(sl["Trim"], (0, 0.255, 0.12), (3.04, 0.012, 0.12))
		box(sl["Paint"], (0, 0, 2.12), (3.0, 0.5, 0.16))
		box(sl["Trim"], (0, 0, 2.2), (3.1, 0.58, 0.05))
		for k in range(12):
			x = -1.375 + 2.75 * k / 11
			arch_band(sl["Trim"], x, 2.04, 0.0, 0.1, 0.25, 0.265, PI, TAU, 4, 0.7)
	elif era == 3:
		# a stone niche shelf: two stone piers, a stone back, stone slabs on iron brackets, an iron strap at each pier
		for sx in (-1, 1):
			cbox(sl["Stone"], (sx * 1.4, 0.0, 1.1), (0.2, 0.5, 2.2), 0.02)
			box(sl["Iron"], (sx * 1.4, 0.255, 0.55), (0.22, 0.012, 0.07))
			box(sl["Iron"], (sx * 1.4, 0.255, 1.65), (0.22, 0.012, 0.07))
		cbox(sl["Stone"], (0, -0.2, 1.1), (2.6, 0.1, 2.1), 0.015)
		for z in zs:
			cbox(sl["Stone"], (0, 0.0, z), (2.6, 0.46, 0.08), 0.015)
			for x in (-1.0, 0.0, 1.0):
				bar(sl["Iron"], (x, -0.12, z - 0.34), (x, 0.2, z - 0.045), 0.04, 0.03)
				bar(sl["Iron"], (x, 0.2, z - 0.1), (x, 0.2, z - 0.04), 0.04, 0.03)
		cbox(sl["Stone"], (0, 0, 2.16), (3.0, 0.56, 0.12), 0.02)
		cbox(sl["Stone"], (0, 0, 0.05), (3.0, 0.56, 0.1), 0.02)
	elif era == 4:
		# a steel rack: four steel uprights, perforated back, steel shelves with a goo light strip under each
		for x in (-1.45, 1.45):
			for y in (-0.22, 0.22):
				cbox(sl["Steel"], (x, y, 1.1), (0.08, 0.08, 2.2), 0.015)
		box(sl["Iron"], (0, -0.23, 1.1), (2.9, 0.025, 2.1))
		for k in range(5):
			for z in (0.85, 1.45, 2.0):
				box(sl["Steel"], (-1.2 + 0.6 * k, -0.213, z), (0.35, 0.012, 0.06))
		for z in zs:
			cbox(sl["Steel"], (0, 0.0, z), (2.9, 0.5, 0.05), 0.012)
			box(sl["Goo"], (0, 0.15, z - 0.04), (2.6, 0.04, 0.025))
			box(sl["Brass"], (0, 0.26, z), (2.9, 0.012, 0.06))
		box(sl["Steel"], (0, 0, 2.18), (3.0, 0.5, 0.06))
		for x in (-1.45, 1.45):
			for z in (0.2, 1.1, 2.0):
				G.stud(sl["Brass"], (x, 0.26, z), (0, 1, 0), 0.02)
	else:
		# a marble display: marble sides, plinth and cornice, gold edges, glass doors in gold frames
		for sx in (-1, 1):
			cbox(sl["Marble"], (sx * 1.46, 0.0, 1.1), (0.08, 0.5, 2.2), 0.012)
		box(sl["Marble"], (0, -0.23, 1.1), (2.9, 0.04, 2.1))
		for z in zs:
			cbox(sl["Marble"], (0, 0.0, z), (2.9, 0.46, 0.04), 0.01)
			box(sl["Gold"], (0, 0.235, z), (2.9, 0.012, 0.045))
		cbox(sl["Marble"], (0, 0, 0.1), (3.0, 0.52, 0.2), 0.02)
		box(sl["Gold"], (0, 0.265, 0.2), (3.02, 0.012, 0.03))
		cbox(sl["Marble"], (0, 0, 2.11), (3.0, 0.52, 0.14), 0.02)
		box(sl["Gold"], (0, 0.265, 2.0), (2.92, 0.012, 0.03))
		box(sl["Gold"], (0, 0.265, 2.2), (3.02, 0.012, 0.03))
		for k in range(2):
			x = -0.73 + 1.46 * k
			for z in (0.22, 1.98):
				box(sl["Gold"], (x, 0.255, z), (1.38, 0.014, 0.025))
			for dx in (-0.69, 0.0, 0.69):
				box(sl["Gold"], (x + dx, 0.255, 1.1), (0.025, 0.014, 1.78))
			box(sl["Glass"], (x, 0.258, 1.1), (1.34, 0.008, 1.74)) if False else None
			for sc in (-0.34, 0.34):
				box(sl["Glass"], (x + sc, 0.258, 1.1), (0.64, 0.008, 1.74))
		for dx in (-1.5, 1.5):
			ball(sl["Gold"], (dx, 0.0, 2.24), 0.05, 6, 3)
	# the straw cups and eggs: nine, three to a shelf (Egg and Egg2)
	for i, z in enumerate(zs):
		for j in range(3):
			x = -0.9 + 0.9 * j
			cup(sl["Straw"], x, 0.02, z + 0.025)
			egg(sl["Egg" if (i + j) % 2 == 0 else "Egg2"], x, 0.02, z + 0.04)
	return fin("EggShelf%d" % era, sl)


# ---------------------------------------------------------------- NurseryBed: 1.6 m across, 0.6 m high, two eggs
def nursery_bed(era):
	sl = Slots()
	if era == 1:
		# a straw bed in a ring of four rope coils (0.5 m), two eggs sunk in it
		for z in (0.07, 0.19, 0.31, 0.43):
			ring(sl["Rope"], 0.72 + 0.01 * (z > 0.2), 0.07, z, 10)
		shell(sl["Straw"], [(0.0, 0.1), (0.65, 0.12), (0.68, 0.42), (0.55, 0.5)], [(0.42, 0.4), (0.0, 0.3)], 10)
	elif era == 2:
		# a padded painted basket: woven painted wicker, a pink rim, a pink cushion pad
		shell(sl["Paint"], [(0.0, 0.04), (0.5, 0.04), (0.74, 0.2, 0.012), (0.8, 0.4, 0.012), (0.78, 0.5)], [(0.7, 0.5), (0.66, 0.38), (0.5, 0.18), (0.0, 0.14)], 12)
		ring(sl["Trim"], 0.75, 0.04, 0.5, 12)
		shell(sl["Cushion"], [(0.0, 0.15), (0.48, 0.17), (0.64, 0.32), (0.7, 0.46), (0.64, 0.52)], [(0.5, 0.42), (0.0, 0.32)], 12)
		for k in range(3):
			a = TAU * k / 3 + 0.3
			ball(sl["Trim"], (0.55 * math.cos(a), 0.55 * math.sin(a), 0.04), 0.06, 6, 3)
	elif era == 3:
		# a stone-edged straw bed: a dressed stone ring 0.42 m with a rim, a heaped straw bed in it
		lat(sl["Stone"], [(0.8, 0.0), (0.8, 0.34), (0.82, 0.36), (0.82, 0.42), (0.6, 0.42), (0.6, 0.0)], 12, 0, 0, loop=True)
		for k in range(12):
			a = TAU * (k + 0.5) / 12
			box(sl["Stone"], (0.81 * math.cos(a + 0.26), 0.81 * math.sin(a + 0.26), 0.18), (0.03, 0.02, 0.34), a + 0.26) if False else None
			box(sl["Stone"], (0.71 * math.cos(a), 0.71 * math.sin(a), 0.435), (0.14, 0.26, 0.04), a)
		shell(sl["Straw"], [(0.0, 0.05), (0.63, 0.05), (0.66, 0.3), (0.55, 0.4)], [(0.35, 0.34), (0.0, 0.28)], 10)
	elif era == 4:
		# a steel warming cradle on four iron legs: a glowing goo pad under the eggs, a goo ring under the bowl, a brass rim
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			poly_limb(sl["Iron"], [(0.55 * math.cos(a), 0.55 * math.sin(a), 0.0), (0.46 * math.cos(a), 0.46 * math.sin(a), 0.26)], 0.03, 4)
		shell(sl["Steel"], [(0.0, 0.2), (0.4, 0.2), (0.66, 0.32), (0.78, 0.5), (0.76, 0.58)], [(0.68, 0.58), (0.64, 0.48), (0.4, 0.34), (0.0, 0.3)], 12)
		ring(sl["Goo"], 0.43, 0.04, 0.2, 12)
		ring(sl["Brass"], 0.72, 0.04, 0.58, 12)
		puck(sl["Goo"], 0.4, 0.3, 0.325, 12)
		stud_ring(sl["Brass"], 0.775, 0.45, 10, 0.024)
	else:
		# a marble cradle on a gold foot, a gold rim, a blue cushion, two eggs (0.63 m)
		lat(sl["Gold"], [(0.0, 0.0), (0.36, 0.0), (0.36, 0.04), (0.2, 0.1), (0.12, 0.2), (0.0, 0.2)], 10, 0, 0)
		shell(sl["Marble"], [(0.0, 0.18), (0.3, 0.2), (0.62, 0.32), (0.78, 0.48), (0.76, 0.56)], [(0.66, 0.56), (0.62, 0.46), (0.4, 0.34), (0.0, 0.3)], 12)
		ring(sl["Gold"], 0.71, 0.04, 0.56, 12)
		lat(sl["Gold"], [(0.7, 0.3), (0.74, 0.32), (0.76, 0.38), (0.72, 0.4)], 12, 0, 0, loop=True) if False else None
		shell(sl["Cushion"], [(0.0, 0.3), (0.4, 0.31), (0.55, 0.4), (0.6, 0.5), (0.55, 0.55)], [(0.44, 0.47), (0.0, 0.36)], 12)
	pos = {1: 0.3, 2: 0.32, 3: 0.28, 4: 0.325, 5: 0.36}[era]
	s = 0.9 if era == 5 else 1.0
	for sx, rot in ((-0.17, 0), (0.17, 1)):
		egg(sl["Egg"], sx, 0.0, pos, s)
	return fin("NurseryBed%d" % era, sl)


# ---------------------------------------------------------------- BroodShelter: 3.5 x 3.0 m roofed, eaves 2.4 m, ridge 3.6 m, open sides
EZ, RZ = 2.4, 3.45


def roof_poly(top_l, under_t=0.0):
	# the gable's outline (y, z): the underside eave -> ridge -> eave, then the top from the right eave up over the ridge
	# and down the left; `top_l`: the left half's top path from its eave up to the ridge
	under = [(-1.5, EZ), (0.0, RZ), (1.5, EZ)]
	right = [(-y, z) for y, z in top_l]
	return under + right + list(reversed(top_l))[1:]


def saw(n, t, y0=-1.5, y1=0.0, z0=EZ, z1=RZ):
	# the top path of a course roof: n courses, each a wedge thick `t` at its lower edge
	pts = []
	for i in range(n):
		a, b = y0 + (y1 - y0) * i / n, y0 + (y1 - y0) * (i + 1) / n
		za, zb = z0 + (z1 - z0) * i / n, z0 + (z1 - z0) * (i + 1) / n
		pts += [(a, za + t), (b, zb + 0.012)]
	pts[-1] = (y1, z1 + 0.012)
	return pts


def brood_shelter(era):
	sl = Slots()
	X, Y = 1.5, 1.2  # post spacing
	if era == 1:
		# thatch on rough poles: four round poles with rope lashings, tie logs, thick straw roof with a ridge roll
		for sx in (-1, 1):
			for sy in (-1, 1):
				limb(sl["Wood"], (sx * X, sy * Y, 0.0), (sx * (X - 0.02), sy * Y, 2.55), 0.09, 0.075, 6)
				ring(sl["Rope"], 0.08, 0.018, 2.35, 8, sx * X, sy * Y)
		for sy in (-1, 1):
			limb(sl["Wood"], (-1.7, sy * Y, 2.45), (1.7, sy * Y, 2.45), 0.075, 0.075, 6)
		for sx in (-1, 1):
			limb(sl["Wood"], (sx * X, -1.35, 2.3), (sx * X, 1.35, 2.3), 0.065, 0.065, 6)
		for k in range(5):
			x = -1.2 + 0.6 * k
			limb(sl["Wood"], (x, -1.4, 2.4), (x, 0.0, 3.3), 0.04, 0.04, 5)
			limb(sl["Wood"], (x, 1.4, 2.4), (x, 0.0, 3.3), 0.04, 0.04, 5)
		top = [(-1.62, EZ + 0.28), (-1.3, EZ + 0.52), (-0.8, EZ + 0.8), (-0.4, EZ + 0.98), (0.0, RZ + 0.12)]
		under = [(-1.5, EZ), (0.0, RZ - 0.1), (1.5, EZ)]
		ext_x(sl["Straw"], under + [(-y, z) for y, z in top] + list(reversed(top))[1:] + [(-1.5, EZ)][:0], -1.85, 1.85)
		limb(sl["Straw"], (-1.9, 0, RZ + 0.1), (1.9, 0, RZ + 0.1), 0.15, 0.15, 6)
		for x in (-1.2, 0.0, 1.2):
			ring(sl["Rope"], 0.0, 0.0, 0.0, 3) if False else None
			poly_limb(sl["Rope"], [(x, -1.0, EZ + 0.78), (x, -0.5, EZ + 0.97), (x, 0.0, RZ + 0.2), (x, 0.5, EZ + 0.97), (x, 1.0, EZ + 0.78)], 0.02, 4)
	elif era == 2:
		# painted posts with pink caps and a shingle roof in the era's pastel
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(sl["Paint"], [(0.0, 0.0), (0.11, 0.0), (0.1, 0.1), (0.07, 0.16), (0.07, 2.3), (0.09, 2.34), (0.0, 2.34)], 8, sx * X, sy * Y)
				lat(sl["Trim"], [(0.1, 0.2), (0.12, 0.22), (0.12, 0.28), (0.1, 0.3)], 8, sx * X, sy * Y, loop=True)
				lat(sl["Trim"], [(0.09, 2.2), (0.12, 2.24), (0.12, 2.3), (0.09, 2.34)], 8, sx * X, sy * Y, loop=True)
		for sy in (-1, 1):
			box(sl["Paint"], (0, sy * Y, 2.47), (3.4, 0.12, 0.2))
			box(sl["Trim"], (0, sy * (Y + 0.065), 2.47), (3.4, 0.012, 0.06))
		for sx in (-1, 1):
			box(sl["Paint"], (sx * X, 0, 2.45), (0.12, 2.4, 0.16))
		for sx in (-1, 1):
			arch_band(sl["Trim"], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0, 1) if False else None
		for sy in (-1, 1):
			for sx in (-0.75, 0.75):
				bar(sl["Paint"], (sx, sy * (Y - 0.02), 2.2), (sx, sy * (Y - 0.02), 2.2), 0.01, 0.01) if False else None
		top = saw(4, 0.07)
		ext_x(sl["Shingle"], roof_poly(top), -1.75, 1.75)
		limb(sl["Trim"], (-1.82, 0, RZ + 0.1), (1.82, 0, RZ + 0.1), 0.09, 0.09, 6)
		for sx in (-1, 1):
			box(sl["Trim"], (sx * 1.77, 0, 0.0), (0.0, 0.0, 0.0)) if False else None
			prism(sl["Trim"], [(sx * 1.74, EZ + 0.25), (sx * 1.74, EZ + 0.25), (sx * 1.74, EZ + 0.25)], 0, 0) if False else None
	elif era == 3:
		# stone piers (0.4 m square, 2.3 m) with plinths and caps, timber plates, a red tile roof with a stone ridge
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Stone"], (sx * X, sy * Y, 0.1), (0.5, 0.5, 0.2), 0.03)
				cbox(sl["Stone"], (sx * X, sy * Y, 1.2), (0.38, 0.38, 2.0), 0.02)
				cbox(sl["Stone"], (sx * X, sy * Y, 2.28), (0.5, 0.5, 0.16), 0.03)
				box(sl["Iron"], (sx * X, sy * Y, 1.0), (0.4, 0.4, 0.05))
		for sy in (-1, 1):
			box(sl["Wood"], (0, sy * Y, 2.44), (3.4, 0.2, 0.2))
		for sx in (-1, 1):
			box(sl["Wood"], (sx * X, 0, 2.46), (0.2, 2.2, 0.16))
		top = saw(6, 0.06)
		ext_x(sl["Tiles"], roof_poly(top), -1.75, 1.75)
		limb(sl["Stone"], (-1.8, 0, RZ + 0.06), (1.8, 0, RZ + 0.06), 0.11, 0.11, 6)
		for sx in (-1, 1):
			for sy in (-1, 1):
				bar(sl["Iron"], (sx * (X - 0.2), sy * Y, 2.38), (sx * (X - 0.55), sy * Y, 2.44), 0.05, 0.05)
	elif era == 4:
		# steel posts and a glass gable roof on steel rafters with brass braces and a glow strip along the ridge
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Steel"], (sx * X, sy * Y, 1.2), (0.14, 0.14, 2.4), 0.02)
				cbox(sl["Iron"], (sx * X, sy * Y, 0.05), (0.34, 0.34, 0.1), 0.02)
				for k in range(4):
					G.stud(sl["Brass"], (sx * X + (0.12 if k % 2 else -0.12), sy * Y + (0.12 if k < 2 else -0.12), 0.1), (0, 0, 1), 0.025)
				bar(sl["Brass"], (sx * X, sy * Y, 2.0), (sx * (X - 0.5), sy * Y, 2.42), 0.05, 0.05)
		for sy in (-1, 1):
			cbox(sl["Steel"], (0, sy * Y, 2.5), (3.4, 0.14, 0.16), 0.02)
		for sx in (-1, 1):
			cbox(sl["Steel"], (sx * X, 0, 2.5), (0.14, 2.4, 0.16), 0.02)
		for x in (-1.7, -0.85, 0.0, 0.85, 1.7):
			for sy in (-1, 1):
				bar(sl["Steel"], (x, sy * 1.5, EZ + 0.0), (x, 0.0, RZ - 0.02), 0.07, 0.06)
		cbox(sl["Steel"], (0, 0, RZ), (3.5, 0.14, 0.12), 0.02)
		box(sl["Glow"], (0, 0, RZ - 0.1), (3.2, 0.06, 0.03))
		for sy in (-1, 1):
			for k in range(4):
				x0 = -1.7 + 0.85 * k
				prism_pts = [(1.5 * sy * 1.0, EZ + 0.05), (0.0, RZ + 0.02), (0.0, RZ + 0.05), (1.5 * sy, EZ + 0.08)]
				ext_x(sl["Glass"], [(sy * 1.5, EZ + 0.08), (0.02 * sy, RZ + 0.06), (0.02 * sy, RZ + 0.1), (sy * 1.5, EZ + 0.12)], x0 + 0.06, x0 + 0.79)
		limb(sl["Brass"], (-1.8, 0, RZ + 0.11), (1.8, 0, RZ + 0.11), 0.045, 0.045, 5)
		for sx in (-1, 1):
			ball(sl["Brass"], (sx * 1.8, 0, RZ + 0.11), 0.07, 6, 3)
	else:
		# marble columns (0.45 m at the foot, 2.4 m) with gold bands, marble beams, a blue-glass roof in gold ribs
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(sl["Marble"], [(0.0, 0.0), (0.3, 0.0), (0.3, 0.1), (0.24, 0.14), (0.2, 0.3), (0.17, 1.0), (0.17, 2.0), (0.2, 2.2), (0.27, 2.26), (0.3, 2.34),
					(0.0, 2.34)], 8, sx * X, sy * Y)
				lat(sl["Gold"], [(0.19, 0.22), (0.23, 0.22), (0.23, 0.3), (0.2, 0.32)], 8, sx * X, sy * Y, loop=True)
				lat(sl["Gold"], [(0.17, 2.0), (0.215, 2.02), (0.215, 2.1), (0.18, 2.12)], 8, sx * X, sy * Y, loop=True)
		for sy in (-1, 1):
			cbox(sl["Marble"], (0, sy * Y, 2.47), (3.5, 0.28, 0.26), 0.03)
			box(sl["Gold"], (0, sy * (Y + 0.145), 2.47), (3.5, 0.012, 0.07))
		for sx in (-1, 1):
			cbox(sl["Marble"], (sx * X, 0, 2.47), (0.26, 2.2, 0.26), 0.03)
		top = [(-1.5, EZ + 0.08), (0.0, RZ + 0.04)]
		ext_x(sl["Glass"], [(-1.5, EZ + 0.04), (0.0, RZ), (1.5, EZ + 0.04), (1.5, EZ + 0.1), (0.0, RZ + 0.06), (-1.5, EZ + 0.1)], -1.75, 1.75)
		for x in (-1.75, -0.88, 0.0, 0.88, 1.75):
			for sy in (-1, 1):
				bar(sl["Gold"], (x, sy * 1.52, EZ + 0.06), (x, 0.0, RZ + 0.07), 0.07, 0.06)
		limb(sl["Gold"], (-1.8, 0, RZ + 0.1), (1.8, 0, RZ + 0.1), 0.07, 0.07, 6)
		for sy in (-1, 1):
			limb(sl["Gold"], (-1.78, sy * 1.5, EZ + 0.08), (1.78, sy * 1.5, EZ + 0.08), 0.045, 0.045, 5)
		for sx in (-1, 1):
			ball(sl["Gold"], (sx * 1.8, 0, RZ + 0.1), 0.1, 6, 3)
	return fin("BroodShelter%d" % era, sl)


# ---------------------------------------------------------------- Incubator: 1.0 m across the foot, 1.9 m high, bed top at 0.98 m
BED = 0.98  # the egg's bed top = 2.8 studs above the foot (the game places a real egg there; the bed stays empty)


def dome(m, r, z0, z1, sides=10, t=0.02):
	h = z1 - z0
	out = [(r, z0), (r, z0 + 0.2 * h)] + [(r * math.cos(a), z0 + 0.2 * h + 0.8 * h * math.sin(a)) for a in (0.4, 0.8, 1.2, PI / 2)]
	inn = [(max(p[0] - t, 0.0), p[1] - t) for p in reversed(out)]
	inn[0] = (0.0, inn[0][1])
	lat(m, out + inn, sides, 0, 0, loop=True)


def disc_front(m, x, y, z, r, th, sides=8):
	# a round plate on the +Y face
	rng = G.lathe(m, [(0.0, 0.0), (r, 0.0), (r, th), (0.0, th)], sides)
	G.xform(m, rng, lambda p: (x + p[0], y + p[2], z + p[1]))


def panel(sl, era, rim, dialc, y):
	# the control panel on the front: a dial and a lit porthole
	disc_front(sl[dialc], -0.2, y, 0.52, 0.09, 0.03)
	disc_front(sl["Glow"], -0.2, y + 0.03, 0.52, 0.025, 0.012, 6)
	disc_front(sl[rim], 0.2, y, 0.52, 0.12, 0.035)
	disc_front(sl["Glow"], 0.2, y + 0.035, 0.52, 0.085, 0.015)


def incubator(era):
	sl = Slots()
	if era == 1:
		# a wooden box 1.0 x 0.8 on four feet, straw bed, a glass-sided cage over it, a brass lamp on a roof (1.9 m)
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Wood"], (sx * 0.42, sy * 0.32, 0.04), (0.14, 0.14, 0.08))
		box(sl["Wood"], (0, 0, 0.5), (1.0, 0.8, 0.84))
		for z in (0.22, 0.78):
			box(sl["Wood"], (0, 0.0, z), (1.06, 0.86, 0.06))
		for k in range(4):
			box(sl["Wood"], (0, 0.405, 0.15 + 0.2 * k), (0.9, 0.01, 0.014))
		box(sl["Wood"], (0, 0, 0.94), (0.96, 0.76, 0.04))
		panel(sl, era, "Brass", "Brass", 0.4)
		puck(sl["Straw"], 0.3, 0.94, BED, 10)
		ring(sl["Straw"], 0.3, 0.025, BED, 10)
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Wood"], (sx * 0.4, sy * 0.3, 1.28), (0.06, 0.06, 0.62))
		for sx in (-1, 1):
			box(sl["Glass"], (sx * 0.4, 0, 1.28), (0.012, 0.54, 0.56))
		for sy in (-1, 1):
			box(sl["Glass"], (0, sy * 0.3, 1.28), (0.74, 0.012, 0.56))
		box(sl["Wood"], (0, 0, 1.6), (0.94, 0.74, 0.05))
		prism(sl["Wood"], [(-0.47, 1.62), (0.47, 1.62), (0.0, 1.76)], -0.37, 0.37)
		lat(sl["Brass"], [(0.0, 1.74), (0.07, 1.74), (0.05, 1.8), (0.04, 1.84)], 8, 0, 0)
		shell(sl["Brass"], [(0.0, 1.85), (0.06, 1.85), (0.15, 1.9)], [(0.12, 1.86), (0.0, 1.8)], 8) if False else None
		lat(sl["Brass"], [(0.04, 1.8), (0.14, 1.78), (0.16, 1.9), (0.0, 1.9)], 8, 0, 0)
		ball(sl["Glow"], (0, 0, 1.82), 0.06, 6, 3)
		poly_limb(sl["Rope"], [(0.25, -0.1, 1.76), (0.3, -0.45, 1.5), (0.3, -0.55, 0.8), (0.3, -0.62, 0.1)], 0.018, 4)
	elif era == 2:
		# cream enamel: a round body 1.0 m across on pink ball feet, a pink band, a round glass dome, a pink finial (1.9 m)
		lat(sl["Paint"], [(0.0, 0.1), (0.46, 0.1), (0.5, 0.2), (0.5, 0.85), (0.46, 0.94), (0.0, 0.94)], 12, 0, 0)
		lat(sl["Trim"], [(0.495, 0.3), (0.53, 0.32), (0.53, 0.38), (0.495, 0.4)], 12, 0, 0, loop=True)
		lat(sl["Trim"], [(0.47, 0.9), (0.52, 0.92), (0.52, 0.97), (0.46, 0.96)], 12, 0, 0, loop=True)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			ball(sl["Trim"], (0.36 * math.cos(a), 0.36 * math.sin(a), 0.07), 0.08, 6, 3)
		panel(sl, era, "Trim", "Brass", 0.49)
		puck(sl["Cushion"], 0.3, 0.94, BED, 10)
		dome(sl["Glass"], 0.36, BED, 1.6, 10)
		ring(sl["Trim"], 0.37, 0.03, BED + 0.01, 12)
		lat(sl["Trim"], [(0.0, 1.6), (0.12, 1.6), (0.08, 1.66), (0.04, 1.72), (0.1, 1.78), (0.06, 1.86), (0.0, 1.9)], 8, 0, 0)
		poly_limb(sl["Brass"], [(0.0, -0.45, 0.8), (0.0, -0.58, 0.5), (0.0, -0.58, 0.1)], 0.03, 6)
		limb(sl["Brass"], (0.0, -0.45, 0.8), (0.0, -0.3, 0.9), 0.03, 0.03, 6)
	elif era == 3:
		# riveted copper: a round body with two iron bands, a copper dome cap, a glass dome, an iron pipe up the back (1.9 m)
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Iron"], (sx * 0.35, sy * 0.35, 0.05), (0.14, 0.14, 0.1))
		lat(sl["Copper"], [(0.0, 0.1), (0.46, 0.1), (0.5, 0.2), (0.5, 0.85), (0.46, 0.94), (0.0, 0.94)], 12, 0, 0)
		for z in (0.28, 0.76):
			lat(sl["Iron"], [(0.495, z), (0.535, z), (0.535, z + 0.07), (0.495, z + 0.07)], 12, 0, 0, loop=True)
			stud_ring(sl["Iron"], 0.535, z + 0.035, 6, 0.02)
		panel(sl, era, "Iron", "Iron", 0.5)
		puck(sl["Straw"], 0.3, 0.94, BED, 10)
		dome(sl["Glass"], 0.36, BED, 1.5, 10)
		ring(sl["Iron"], 0.37, 0.03, BED + 0.01, 10)
		for k in range(4):
			a = TAU * k / 4 + 0.4
			poly_limb(sl["Iron"], [(0.36 * math.cos(a), 0.36 * math.sin(a), BED), (0.33 * math.cos(a), 0.33 * math.sin(a), 1.3),
				(0.2 * math.cos(a), 0.2 * math.sin(a), 1.44), (0.0, 0.0, 1.5)], 0.014, 4)
		lat(sl["Copper"], [(0.0, 1.48), (0.2, 1.48), (0.14, 1.58), (0.0, 1.6)], 10, 0, 0)
		limb(sl["Iron"], (0, -0.35, 0.9), (0, -0.45, 1.84), 0.05, 0.05, 6)
		poly_limb(sl["Iron"], [(0.0, 0.0, 1.58), (0.0, -0.2, 1.7), (0.0, -0.45, 1.84)], 0.05, 6)
		lat(sl["Iron"], [(0.05, 1.8), (0.09, 1.8), (0.09, 1.9), (0.05, 1.9)], 6, 0, -0.45, loop=True)
	elif era == 4:
		# brushed steel: an octagonal body on iron feet, a screen with blue lights, a glass dome in a steel collar, a goo tube (1.9 m)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Iron"], (sx * 0.34, sy * 0.34, 0.05), (0.16, 0.16, 0.1), 0.02)
		lat(sl["Steel"], [(0.0, 0.1), (0.46, 0.1), (0.52, 0.2), (0.52, 0.85), (0.47, 0.94), (0.0, 0.94)], 8, 0, 0, phase=PI / 8)
		lat(sl["Iron"], [(0.5, 0.84), (0.54, 0.84), (0.54, 0.88), (0.5, 0.88)], 8, 0, 0, loop=True, phase=PI / 8)
		cbox(sl["Iron"], (0, 0.49, 0.52), (0.5, 0.04, 0.32), 0.012)
		box(sl["Goo"], (0, 0.512, 0.53), (0.42, 0.012, 0.24))
		for k in range(3):
			disc_front(sl["Glow"], -0.1 + 0.1 * k, 0.51, 0.32, 0.025, 0.02, 6)
		disc_front(sl["Brass"], 0.0, 0.5, 0.74, 0.07, 0.03)
		disc_front(sl["Glow"], 0.0, 0.53, 0.74, 0.02, 0.012, 6)
		puck(sl["Cushion"], 0.3, 0.94, BED, 10)
		dome(sl["Glass"], 0.36, BED, 1.55, 10)
		ring(sl["Steel"], 0.38, 0.035, BED + 0.01, 10)
		lat(sl["Steel"], [(0.0, 1.5), (0.18, 1.5), (0.12, 1.6), (0.0, 1.62)], 10, 0, 0)
		ring(sl["Brass"], 0.17, 0.02, 1.52, 10)
		limb(sl["Steel"], (0.0, 0.0, 1.6), (0.0, 0.0, 1.9), 0.014, 0.01, 4)
		ball(sl["Glow"], (0.0, 0.0, 1.9), 0.035, 6, 3)
		limb(sl["Goo"], (0.44, -0.3, 0.95), (0.44, -0.3, 1.5), 0.035, 0.035, 6)
		poly_limb(sl["Goo"], [(0.44, -0.3, 1.5), (0.3, -0.2, 1.58), (0.1, -0.05, 1.6)], 0.035, 6)
		for z in (0.95, 1.25, 1.5):
			lat(sl["Iron"], [(0.04, z), (0.055, z), (0.055, z + 0.04), (0.04, z + 0.04)], 6, 0.44, -0.3, loop=True)
		poly_limb(sl["Iron"], [(0.0, -0.5, 0.4), (0.0, -0.62, 0.3), (0.0, -0.62, 0.05)], 0.03, 6)
	else:
		# white marble: a round body on gold feet, gold ribs up a blue-glass dome, a gold crown finial (1.9 m)
		for k in range(4):
			a = TAU * k / 4 + PI / 4
			lat(sl["Gold"], [(0.0, 0.0), (0.06, 0.0), (0.07, 0.06), (0.05, 0.12), (0.0, 0.12)], 6, 0.38 * math.cos(a), 0.38 * math.sin(a))
		lat(sl["Marble"], [(0.0, 0.1), (0.42, 0.1), (0.5, 0.2), (0.5, 0.82), (0.47, 0.9), (0.46, 0.94), (0.0, 0.94)], 10, 0, 0)
		lat(sl["Gold"], [(0.495, 0.28), (0.53, 0.3), (0.53, 0.35), (0.495, 0.37)], 10, 0, 0, loop=True)
		lat(sl["Gold"], [(0.47, 0.9), (0.52, 0.92), (0.52, 0.96), (0.46, 0.96)], 10, 0, 0, loop=True)
		panel(sl, era, "Gold", "Gold", 0.48)
		puck(sl["Cushion"], 0.3, 0.94, BED, 10)
		dome(sl["Glass"], 0.36, BED, 1.62, 10)
		ring(sl["Gold"], 0.37, 0.03, BED + 0.01, 10)
		for k in range(4):
			a = TAU * k / 4 + 0.4
			c, s = math.cos(a), math.sin(a)
			pts = [(0.375 * c, 0.375 * s, BED), (0.378 * c, 0.378 * s, 1.18), (0.3 * c, 0.3 * s, 1.45), (0.14 * c, 0.14 * s, 1.58), (0.02 * c, 0.02 * s, 1.64)]
			poly_limb(sl["Gold"], pts, 0.014, 4)
		ring(sl["Gold"], 0.2, 0.014, 1.5, 8)
		lat(sl["Gold"], [(0.0, 1.62), (0.08, 1.62), (0.06, 1.68), (0.1, 1.76), (0.07, 1.76), (0.05, 1.7), (0.0, 1.7)], 8, 0, 0)
		for k in range(3):
			a = TAU * k / 3
			lump_pts = [(0.03 * math.cos(a), 0.03 * math.sin(a), 1.72), (0.09 * math.cos(a), 0.09 * math.sin(a), 1.84), (0.0, 0.0, 1.9)]
			poly_limb(sl["Gold"], lump_pts, 0.012, 4)
		ball(sl["Gold"], (0.0, 0.0, 1.88), 0.04, 6, 3)
		poly_limb(sl["Gold"], [(0.0, -0.45, 0.8), (0.0, -0.58, 0.5), (0.0, -0.58, 0.1)], 0.03, 6)
	return fin("Incubator%d" % era, sl)


PIECES = []
for _n, _f in (("BreedNest", breed_nest), ("FeedStation", feed_station), ("EggCare", egg_care), ("SlimeBed", slime_bed),
		("WarmLamp", warm_lamp), ("WaterTrough", water_trough), ("EggShelf", egg_shelf), ("NurseryBed", nursery_bed),
		("BroodShelter", brood_shelter), ("Incubator", incubator)):
	PIECES += [("%s%d" % (_n, e), (lambda f=_f, e=e: f(e))) for e in (1, 2, 3, 4, 5)]

ONLY = os.environ.get("BREEDING_ONLY")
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
		print("[breeding] %s: %d triangles, size m (x, y up, z) = %.2f x %.2f x %.2f, slots %s" % (name, v["triangles"], (hi[0] - lo[0]) / S,
			(hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, ",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	with open(G.OUT + "breeding_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (-1, 0, 0.2), "right": (1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True)
	report()
