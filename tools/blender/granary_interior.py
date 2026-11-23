# The Granary's interior and yard pieces, one of each an era (the owner, 2026-11-24: "nhà kho thì ngoài thiết kế nội thất
# ra thì còn phải thiết kế các vật dụng và công trình bên ngoài nữa ... phù hợp với từng thời kỳ ... thiết kế một số
# chuyển động"): the grain bins (GranaryBin1-5), the store racks (GranaryRack1-5), the weighing scales (GranaryScale1-5),
# the loft hoist's jib and the sack it lifts (HoistJib, HoistSack: the sack moves in the game), a store tote that rides
# the conveyor or floats (StoreTote) and the yard's shelter of each era (YardShelter1-4: the fifth is StoreHutRoyal in
# granary_pieces.py). The layout that wears them is PantryStages.luau. Built through granary_pieces.build (one object a
# material slot, the game paints it), 1 Blender unit = 1 stud, Z up, the front on +Y (the game's -Z), every foot's middle
# at the origin (the sack's hook top is its origin: it swings and rises from there).
# Run: tools/blender/granary_interior.ps1. Out: art/models/granary/blender/.
import math
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
from granary_pieces import M, cbox, box, lat, ball, bar, arch_band, tile_roof  # noqa: E402

PI = math.pi
for k, v in {"Wood": (0.62, 0.42, 0.24), "Grain": (0.93, 0.78, 0.38), "Hay": (0.92, 0.8, 0.4),
		"Thatch": (0.78, 0.62, 0.34), "Paint": (0.3, 0.45, 0.6), "Trim": (0.95, 0.93, 0.88), "Jar": (0.75, 0.45, 0.3),
		"Box": (0.3, 0.5, 0.8), "Roof": (0.3, 0.32, 0.38)}.items():
	G.COL.setdefault(k, v)


def disc(m, x, y, z, r, h, sides=12):
	lat(m, [(0.0, z), (r, z), (r, z + h), (0.0, z + h)], sides, x, y)


def heap(m, x, y, z, r, h, sides=10):
	# a heap of grain: a low dome
	lat(m, [(0.0, z), (r, z), (r * 0.8, z + h * 0.45), (r * 0.45, z + h * 0.85), (0.0, z + h)], sides, x, y)


def sack(m, x, y, z, r, h, sides=8):
	# a full sack standing, its neck tied
	lat(m, [(0.0, z), (r * 0.8, z), (r, z + h * 0.25), (r * 0.95, z + h * 0.7), (r * 0.5, z + h * 0.88), (r * 0.25, z + h * 0.95),
		(r * 0.4, z + h * 1.06), (0.0, z + h * 1.1)], sides, x, y)


def sack_lying(m, x, y, z, length, r, sides=8):
	# a sack lying along X, a fat pillow
	rng = G.lathe(m, [(0.0, 0.0), (r * 0.6, 0.06), (r, length * 0.22), (r, length * 0.78), (r * 0.6, length * 0.94), (0.0, length)], sides)
	G.xform(m, rng, lambda q: (x - length / 2 + q[2], y + q[1], z + r * 0.8 + q[0] * 0.8))


def crate(body, band, x, y, z, s, d=None):
	d = d or s
	cbox(body, (x, y, z + s / 2), (s, d, s), 0.05)
	for t in (0.18, 0.82):
		cbox(band, (x, y, z + s * t), (s + 0.06, d + 0.06, 0.12), 0.02)


def jar(m, x, y, z, r, h, sides=8):
	lat(m, [(0.0, z), (r, z), (r * 1.1, z + h * 0.5), (r, z + h * 0.85), (r * 0.6, z + h * 0.9), (r * 0.65, z + h),
		(0.0, z + h)], sides, x, y)


def wheel_x(m, x, y, z, r, w, sides=12):
	# a wheel (a pulley, a windlass drum, a cart wheel) whose axle runs along X
	rng = G.lathe(m, [(0.0, -w / 2), (r, -w / 2), (r, w / 2), (0.0, w / 2)], sides)
	G.xform(m, rng, lambda q: (x + q[2], y + q[0], z + q[1]))


def wheel_y(m, x, y, z, r, w, sides=12):
	# a wheel or a dial whose axle runs along Y (it faces the front)
	rng = G.lathe(m, [(0.0, -w / 2), (r, -w / 2), (r, w / 2), (0.0, w / 2)], sides)
	G.xform(m, rng, lambda q: (x + q[0], y + q[2], z + q[1]))


def out(prefix, slots):
	o = (0, 0, 0)
	return [(prefix + n, m, o, c, 35) for n, m, c in slots if m.f]


# ---------------------------------------------------------------- the grain bins: 3.6 wide, 2.8 deep, about 3.4 tall
BW, BD, BH = 3.6, 2.8, 3.0


def grain_bin(era):
	wood, grain, iron, trim, stone, sk = M(), M(), M(), M(), M(), M()
	if era == 1:
		# a plank bin: corner posts, upright boards, two battens, heaped with grain, a scoop on the heap, a sack beside
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(wood, (sx * (BW / 2 - 0.12), sy * (BD / 2 - 0.12), BH / 2 + 0.1), (0.26, 0.26, BH + 0.2), 0.04)
		n = 7
		for k in range(n):
			x = -BW / 2 + 0.3 + (BW - 0.6) * (k + 0.5) / n
			for sy in (-1, 1):
				cbox(wood, (x, sy * (BD / 2 - 0.06), BH / 2), (0.42, 0.1, BH - 0.1), 0.03)
		for k in range(5):
			y = -BD / 2 + 0.3 + (BD - 0.6) * (k + 0.5) / 5
			for sx in (-1, 1):
				cbox(wood, (sx * (BW / 2 - 0.06), y, BH / 2), (0.1, 0.42, BH - 0.1), 0.03)
		for z in (0.5, BH - 0.4):
			for sy in (-1, 1):
				cbox(trim, (0, sy * (BD / 2 + 0.02), z), (BW - 0.2, 0.08, 0.22), 0.03)
		box(grain, (0, 0, BH - 0.2), (BW - 0.25, BD - 0.25, 0.1))
		heap(grain, 0, 0, BH - 0.2, 1.4, 0.75)
		bar(wood, (0.4, 0.3, BH + 0.5), (1.4, 0.9, BH + 0.25), 0.12, 0.08)
		sack(sk, BW / 2 + 0.55, 0.6, 0.0, 0.5, 1.4)
	elif era == 2:
		# a painted bin: a framed body with panels, its lid hinged up at the back, a hasp, grain inside
		cbox(wood, (0, 0, BH / 2), (BW, BD, BH), 0.06)
		for sx in (-1, 1):
			cbox(trim, (sx * 0.85, BD / 2 + 0.02, 1.4), (1.4, 0.06, 1.9), 0.03)
			cbox(wood, (sx * 0.85, BD / 2 + 0.05, 1.4), (1.15, 0.06, 1.65), 0.03)
		cbox(trim, (0, 0, BH + 0.06), (BW + 0.12, BD + 0.12, 0.12), 0.03)
		box(grain, (0, 0, BH - 0.05), (BW - 0.3, BD - 0.3, 0.1))
		heap(grain, 0, 0.2, BH, 1.2, 0.5)
		# the lid, open and leaning back on its hinges
		a = math.radians(70)
		cy, cz = -BD / 2, BH + 0.12
		bar(wood, (0, cy, cz), (0, cy - math.cos(a) * BD, cz + math.sin(a) * BD), BW, 0.14)
		cbox(iron, (0, BD / 2 + 0.06, BH - 0.35), (0.3, 0.08, 0.45), 0.02)
		cbox(trim, (0, 0, 0.1), (BW + 0.1, BD + 0.1, 0.2), 0.03)
	elif era == 3:
		# a timber-framed bin on a stone plinth: slatted boards, iron straps, a hatch at the foot with a chute into a sack
		cbox(stone, (0, 0, 0.3), (BW + 0.2, BD + 0.2, 0.6), 0.06)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(wood, (sx * (BW / 2 - 0.14), sy * (BD / 2 - 0.14), 0.6 + (BH + 0.2) / 2), (0.3, 0.3, BH + 0.2), 0.04)
		for k in range(6):
			z = 0.85 + k * 0.48
			for sy in (-1, 1):
				cbox(wood, (0, sy * (BD / 2 - 0.1), z), (BW - 0.3, 0.1, 0.4), 0.03)
			for sx in (-1, 1):
				cbox(wood, (sx * (BW / 2 - 0.1), 0, z), (0.1, BD - 0.3, 0.4), 0.03)
		for z in (1.2, 2.9):
			for sy in (-1, 1):
				cbox(iron, (0, sy * (BD / 2 - 0.02), z), (BW + 0.04, 0.08, 0.14), 0.02)
				for sx in (-1, 1):
					G.stud(iron, (sx * (BW / 2 - 0.14), sy * (BD / 2 + 0.03), z), (0, sy, 0), 0.07)
		box(grain, (0, 0, BH + 0.55), (BW - 0.3, BD - 0.3, 0.1))
		heap(grain, 0, 0, BH + 0.6, 1.3, 0.55)
		cbox(wood, (0, BD / 2 + 0.05, 1.05), (0.9, 0.1, 0.7), 0.03)
		bar(wood, (0, BD / 2 + 0.05, 0.8), (0, BD / 2 + 0.65, 0.55), 0.6, 0.08)
		sack(sk, 0, BD / 2 + 0.85, 0.0, 0.42, 0.85)
		heap(grain, 0, BD / 2 + 0.85, 0.85, 0.3, 0.12, 8)
	elif era == 4:
		# a steel hopper on four legs: a drum, a cone under it, copper bands, a ladder at the back, a valve over a sack
		r, z0, z1 = 1.35, 1.6, 3.6
		lat(wood, [(0.12, 0.75), (r, z0), (r, z1), (r - 0.08, z1 + 0.08), (0.0, z1 + 0.35)], 16, 0, 0)
		for z in (z0 + 0.1, z1 - 0.2):
			lat(trim, [(r + 0.0, z), (r + 0.06, z + 0.06), (r + 0.06, z + 0.16), (r + 0.0, z + 0.22)], 16, 0, 0)
		for a in range(4):
			c, s = math.cos(a * PI / 2 + PI / 4), math.sin(a * PI / 2 + PI / 4)
			bar(iron, (c * (r - 0.05), s * (r - 0.05), z0 + 0.2), (c * (r + 0.25), s * (r + 0.25), 0.0), 0.16, 0.16)
			disc(iron, c * (r + 0.25), s * (r + 0.25), 0.0, 0.18, 0.06)
		lat(wood, [(0.14, 0.8), (0.14, 0.35), (0.2, 0.3), (0.0, 0.3)], 8, 0, 0)
		wheel_y(iron, 0, 0.32, 0.6, 0.24, 0.05)
		sack(sk, 0, 0.0, 0.0, 0.3, 0.25, 8)
		lat(trim, [(0.08, z1 + 0.35), (0.08, z1 + 0.7), (0.15, z1 + 0.7), (0.0, z1 + 0.75)], 8, 0, 0)
		for sx in (-0.25, 0.25):
			bar(iron, (sx, -r - 0.1, 0.0), (sx, -r - 0.1, z1), 0.07, 0.07)
		for k in range(7):
			cbox(iron, (0, -r - 0.1, 0.4 + k * 0.48), (0.5, 0.06, 0.06), 0.01)
	else:
		# a marble grain urn: a moulded foot, a belly with gold bands, a gold dome lid and finial, a gold spout
		lat(stone, [(0.0, 0.0), (1.45, 0.0), (1.45, 0.3), (1.3, 0.35), (1.1, 0.5), (1.25, 0.9), (1.5, 1.8), (1.45, 2.8),
			(1.2, 3.2), (0.0, 3.2)], 16, 0, 0)
		for z, r in ((0.95, 1.28), (2.3, 1.49)):
			lat(trim, [(r - 0.02, z), (r + 0.05, z + 0.06), (r + 0.05, z + 0.16), (r - 0.02, z + 0.22)], 16, 0, 0)
		lat(trim, [(1.25, 3.15), (1.2, 3.35), (0.9, 3.7), (0.4, 3.9), (0.0, 3.95)], 16, 0, 0)
		lat(trim, [(0.15, 3.9), (0.12, 4.1), (0.0, 4.1)], 8, 0, 0)
		ball(trim, (0, 0, 4.25), 0.2, 8, 5)
		bar(trim, (0, 1.3, 1.2), (0, 1.85, 0.85), 0.32, 0.22)
		heap(grain, 0, 1.95, 0.0, 0.55, 0.4)
	return out("GranaryBin%d_" % era, [("Wood", wood, "Wood"), ("Grain", grain, "Grain"), ("Iron", iron, "Iron"),
		("Trim", trim, "Trim"), ("Stone", stone, "Stone"), ("Sack", sk, "Sack")])


# ---------------------------------------------------------------- the store racks: 4.4 wide, 1.3 deep, its back on -Y
RW, RD = 4.4, 1.3


def rack(era):
	wood, top, trim, goods, jars, sk, glow = M(), M(), M(), M(), M(), M(), M()
	by = -RD / 2
	if era == 1:
		# two rough posts each end, three plank shelves; sacks lying, clay jars, a coil of rope, a basket of apples
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(wood, (sx * (RW / 2 - 0.15), sy * (RD / 2 - 0.15), 2.3), (0.22, 0.22, 4.6), 0.04)
		for z in (0.4, 2.0, 3.6):
			for k in range(3):
				cbox(top, (0, -RD / 2 + 0.25 + k * 0.4, z), (RW, 0.38, 0.12), 0.03)
		sack_lying(sk, -1.0, 0.0, 0.46, 1.4, 0.38)
		sack_lying(sk, 0.6, 0.0, 0.46, 1.4, 0.38)
		for x, h in ((-1.4, 0.8), (-0.6, 0.6), (0.3, 0.9)):
			jar(jars, x, 0.05, 2.06, 0.28, h)
		lat(goods, [(0.3, 2.06), (0.5, 2.06), (0.5, 2.3), (0.3, 2.3)], 12, 1.4, 0.05, loop=True)
		lat(goods, [(0.0, 3.66), (0.45, 3.66), (0.5, 4.06), (0.0, 4.06)], 10, -1.0, 0.05)
		for k in range(3):
			ball(jars, (-1.15 + k * 0.3, 0.05, 4.14), 0.16, 6, 4)
		sack(sk, 1.0, 0.0, 3.66, 0.42, 0.75)
	elif era == 2:
		# a painted store cupboard: sides, a back, four shelves with a white lip; crates and jars on them
		for sx in (-1, 1):
			cbox(wood, (sx * (RW / 2 - 0.07), 0, 2.35), (0.14, RD, 4.7), 0.03)
		cbox(wood, (0, by + 0.05, 2.35), (RW, 0.1, 4.7), 0.02)
		cbox(wood, (0, 0, 4.72), (RW + 0.2, RD + 0.1, 0.14), 0.03)
		for z in (0.3, 1.5, 2.7, 3.9):
			cbox(top, (0, 0, z), (RW - 0.2, RD - 0.1, 0.1), 0.02)
			cbox(trim, (0, RD / 2 - 0.04, z), (RW - 0.2, 0.06, 0.16), 0.01)
		for k in range(2):
			crate(goods, trim, -1.0 + k * 2.0, 0.05, 0.36, 0.95)
		for k in range(4):
			jar(jars, -1.5 + k * 1.0, 0.0, 1.56, 0.25, 0.7)
		sack_lying(sk, -0.8, 0.0, 2.76, 1.5, 0.36)
		crate(goods, trim, 1.1, 0.05, 2.76, 0.8)
		for k in range(3):
			jar(jars, -1.2 + k * 1.2, 0.0, 3.96, 0.22, 0.55)
	elif era == 3:
		# a timber pigeonhole rack: three columns of cubbies, three rows; sacks, stoneware, cheese wheels, crates
		for k in range(4):
			x = -RW / 2 + 0.08 + k * (RW - 0.16) / 3
			cbox(wood, (x, 0, 2.4), (0.16, RD, 4.8), 0.03)
		cbox(wood, (0, by + 0.05, 2.4), (RW, 0.1, 4.8), 0.02)
		for z in (0.15, 1.7, 3.2, 4.72):
			cbox(top, (0, 0, z), (RW, RD, 0.14), 0.03)
		cw = (RW - 0.16) / 3
		for c in range(3):
			x = -RW / 2 + 0.08 + (c + 0.5) * cw
			sack(sk, x, 0.05, 0.22, 0.45, 1.05)
			if c == 1:
				for k in range(2):
					z = 1.77 + k * 0.3
					lat(goods, [(0.0, z), (0.5, z), (0.52, z + 0.15), (0.5, z + 0.28), (0.0, z + 0.28)], 12, x, 0.05)
			else:
				jar(jars, x - 0.25, 0.05, 1.77, 0.24, 0.9)
				jar(jars, x + 0.3, 0.05, 1.77, 0.2, 0.7)
			crate(goods, trim, x, 0.05, 3.27, 0.95)
	elif era == 4:
		# a steel pallet rack: two frames with braces, beams, decks; boxed goods, a pallet of sacks at the foot
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(trim, (sx * (RW / 2 - 0.08), sy * (RD / 2 - 0.08), 2.45), (0.14, 0.14, 4.9), 0.02)
			for k in range(4):
				bar(trim, (sx * (RW / 2 - 0.08), -RD / 2 + 0.1, 0.3 + k * 1.2), (sx * (RW / 2 - 0.08), RD / 2 - 0.1, 0.9 + k * 1.2),
					0.06, 0.06)
		for z in (1.65, 3.25, 4.8):
			for sy in (-1, 1):
				cbox(wood, (0, sy * (RD / 2 - 0.08), z), (RW - 0.1, 0.1, 0.22), 0.02)
			cbox(top, (0, 0, z + 0.12), (RW - 0.3, RD - 0.2, 0.04), 0.01)
		cbox(goods, (0, 0, 0.12), (RW - 0.4, RD - 0.15, 0.24), 0.02)
		for k in range(3):
			sack_lying(sk, -1.2 + k * 1.2, 0.0, 0.24, 1.0, 0.34)
		for k in range(3):
			crate(goods, top, -1.3 + k * 1.3, 0.0, 1.8, 0.9, 1.0)
		for k in range(2):
			crate(goods, top, -0.8 + k * 1.6, 0.0, 3.4, 1.0, 1.0)
	else:
		# a marble store cabinet: a gold-banded base with two gold-framed doors, an open marble shelf edged gold, jars of
		# glowing goo and gold-banded crates on it
		cbox(wood, (0, 0, 1.2), (RW, RD, 2.4), 0.06)
		cbox(trim, (0, 0, 0.12), (RW + 0.1, RD + 0.1, 0.24), 0.04)
		cbox(top, (0, 0.03, 2.46), (RW + 0.2, RD + 0.12, 0.14), 0.04)
		for sx in (-1, 1):
			cbox(trim, (sx * 1.05, RD / 2 + 0.02, 1.25), (1.8, 0.06, 1.8), 0.03)
			cbox(wood, (sx * 1.05, RD / 2 + 0.05, 1.25), (1.55, 0.06, 1.55), 0.03)
			ball(trim, (sx * 0.3, RD / 2 + 0.12, 1.35), 0.08, 6, 4)
			cbox(wood, (sx * (RW / 2 - 0.12), by + 0.35, 3.7), (0.24, 0.7, 2.4), 0.04)
		cbox(wood, (0, by + 0.05, 3.7), (RW, 0.1, 2.4), 0.03)
		cbox(top, (0, by + 0.35, 3.6), (RW - 0.3, 0.65, 0.12), 0.02)
		cbox(trim, (0, by + 0.69, 3.6), (RW - 0.3, 0.04, 0.14), 0.01)
		cbox(trim, (0, by + 0.35, 4.92), (RW + 0.3, 0.8, 0.16), 0.04)
		for k in range(4):
			lat(glow, [(0.0, 2.53), (0.26, 2.53), (0.26, 3.3), (0.0, 3.3)], 8, -1.5 + k * 1.0, by + 0.38)
			disc(trim, -1.5 + k * 1.0, by + 0.38, 3.3, 0.28, 0.08)
		for k in range(2):
			crate(top, trim, -0.9 + k * 1.8, by + 0.38, 3.66, 0.85, 0.6)
	return out("GranaryRack%d_" % era, [("Wood", wood, "Wood"), ("Top", top, "Timber"), ("Trim", trim, "Trim"),
		("Goods", goods, "Box"), ("Jars", jars, "Jar"), ("Sack", sk, "Sack"), ("Glow", glow, "TechGlass")])


# ---------------------------------------------------------------- the weighing scales: about 2.6 wide, 2 deep


def chain(m, a, b, n=5):
	# a hanging chain: a row of small links from a to b
	for k in range(n):
		t0, t1 = k / n, (k + 0.8) / n
		p0 = tuple(a[i] + (b[i] - a[i]) * t0 for i in range(3))
		p1 = tuple(a[i] + (b[i] - a[i]) * t1 for i in range(3))
		bar(m, p0, p1, 0.05, 0.05)


def pan(m, x, y, z, r):
	lat(m, [(0.0, z), (r * 0.7, z), (r, z + 0.14), (r * 0.95, z + 0.16), (r * 0.65, z + 0.05), (0.0, z + 0.05)], 12, x, y)


def scale(era):
	wood, iron, trim, sk, stone, glow, grain = M(), M(), M(), M(), M(), M(), M()
	if era == 1:
		# a beam balance hung from a timber tripod: two pans on chains, a sack on one, a stone weight on the other
		# (the beam hangs well under the apex, where the legs have spread clear of it)
		top = (0, 0, 4.3)
		for a in (PI / 2, PI / 2 + 2 * PI / 3, PI / 2 + 4 * PI / 3):
			bar(wood, (math.cos(a) * 1.4, math.sin(a) * 1.4, 0.0), top, 0.2, 0.2)
		bar(iron, (0, 0, 4.2), (0, 0, 2.95), 0.06, 0.06)
		bar(wood, (-1.15, 0, 2.9), (1.15, 0, 2.9), 0.14, 0.12)
		for sx in (-1, 1):
			for d in (-1, 1):
				chain(iron, (sx * 1.05, 0, 2.85), (sx * 1.05 + d * 0.32, 0, 1.5), 4)
			pan(wood, sx * 1.05, 0, 1.35, 0.42)
		sack(sk, -1.05, 0, 1.43, 0.28, 0.5, 8)
		cbox(stone, (1.05, 0, 1.57), (0.36, 0.3, 0.3), 0.08)
	elif era == 2:
		# a painted platform scale: a plank deck on a low frame, a column at the back with a round dial, a sack on it
		cbox(wood, (0, 0.2, 0.22), (2.0, 1.6, 0.36), 0.04)
		for k in range(4):
			cbox(trim, (-0.75 + k * 0.5, 0.2, 0.42), (0.44, 1.5, 0.06), 0.01)
		cbox(wood, (0, -0.75, 1.6), (0.36, 0.3, 2.8), 0.04)
		wheel_y(trim, 0, -0.55, 2.9, 0.48, 0.12, 16)
		wheel_y(iron, 0, -0.64, 2.9, 0.55, 0.06, 16)
		bar(iron, (0, -0.48, 2.9), (0.3, -0.48, 3.15), 0.05, 0.03)
		ball(iron, (0, -0.47, 2.9), 0.06, 6, 4)
		sack(sk, 0.2, 0.3, 0.45, 0.42, 0.9)
		cbox(trim, (0, -0.75, 3.05 + 0.5), (0.5, 0.36, 0.06), 0.01)
	elif era == 3:
		# a cast-iron platform scale: an iron frame with a timber deck, a column with the steelyard and its poise, a
		# stack of brass weights beside it, a sack and a crate on the deck
		cbox(iron, (0, 0.2, 0.18), (2.1, 1.7, 0.36), 0.04)
		cbox(wood, (0, 0.2, 0.39), (1.9, 1.5, 0.08), 0.02)
		lat(iron, [(0.22, 0.0), (0.16, 0.4), (0.12, 2.5), (0.18, 2.6), (0.0, 2.6)], 8, 0, -0.8)
		bar(iron, (-0.2, -0.8, 2.45), (1.3, -0.8, 2.45), 0.08, 0.1)
		cbox(trim, (0.75, -0.8, 2.45), (0.18, 0.16, 0.22), 0.03)
		ball(trim, (1.33, -0.8, 2.45), 0.08, 6, 4)
		for k in range(3):
			disc(trim, -1.35, -0.4, 0.0 + k * 0.2, 0.3 - k * 0.06, 0.18)
		ball(trim, (-1.35, -0.4, 0.68), 0.07, 6, 4)
		sack(sk, -0.3, 0.35, 0.43, 0.38, 0.8)
		crate(wood, iron, 0.5, 0.35, 0.43, 0.7)
	elif era == 4:
		# a digital floor scale: a steel plate with a hazard edge, a post with a glowing read-out, a tote on the plate
		cbox(wood, (0, 0.2, 0.08), (2.2, 1.8, 0.16), 0.02)
		for sx in (-1, 1):
			cbox(trim, (sx * 1.06, 0.2, 0.09), (0.1, 1.8, 0.18), 0.01)
		for sy in (-1, 1):
			cbox(trim, (0, 0.2 + sy * 0.86, 0.09), (2.2, 0.1, 0.18), 0.01)
		cbox(iron, (0.9, -0.9, 1.6), (0.14, 0.14, 3.2), 0.02)
		cbox(iron, (0.9, -0.86, 3.25), (0.9, 0.18, 0.55), 0.04)
		cbox(glow, (0.9, -0.76, 3.25), (0.72, 0.04, 0.34), 0.01)
		crate(sk, trim, -0.1, 0.25, 0.16, 1.0, 0.8)
		heap(grain, -0.1, 0.25, 1.1, 0.3, 0.18, 8)
	else:
		# a golden balance on a marble pedestal: a gold column, a gold beam, gold pans on chains, a goo crystal on one pan
		lat(stone, [(0.0, 0.0), (0.75, 0.0), (0.75, 0.2), (0.55, 0.3), (0.45, 1.6), (0.6, 1.7), (0.6, 1.85), (0.0, 1.85)], 12, 0, 0)
		lat(trim, [(0.12, 1.85), (0.1, 3.7), (0.16, 3.75), (0.0, 3.8)], 8, 0, 0)
		ball(trim, (0, 0, 3.95), 0.14, 8, 5)
		bar(trim, (-1.2, 0, 3.6), (1.2, 0, 3.6), 0.1, 0.08)
		for sx in (-1, 1):
			ball(trim, (sx * 1.22, 0, 3.6), 0.09, 6, 4)
			for d in (-1, 1):
				chain(trim, (sx * 1.1, 0, 3.55), (sx * 1.1 + d * 0.3, 0, 2.45), 4)
			pan(trim, sx * 1.1, 0, 2.3, 0.4)
		lat(glow, [(0.0, 2.37), (0.18, 2.45), (0.12, 2.75), (0.0, 2.85)], 6, -1.1, 0)
		ball(trim, (1.1, 0, 2.5), 0.15, 8, 5)
	return out("GranaryScale%d_" % era, [("Wood", wood, "Wood"), ("Iron", iron, "Iron"), ("Trim", trim, "Trim"),
		("Sack", sk, "Sack"), ("Stone", stone, "Stone"), ("Glow", glow, "TechGlass"), ("Grain", grain, "Grain")])


# ---------------------------------------------------------------- the loft hoist and its sack


def hoist_jib():
	# a timber post on the loft's edge, an arm reaching out over the hall (+Y) with a pulley at its end, a brace, a hand
	# windlass on the post (the game hangs the rope from the pulley's front and lifts the sack)
	wood, iron = M(), M()
	cbox(wood, (0, 0, 2.0), (0.34, 0.34, 4.0), 0.04)
	cbox(wood, (0, 0.85, 3.7), (0.26, 2.2, 0.3), 0.04)
	bar(wood, (0, 0.05, 2.5), (0, 1.1, 3.6), 0.18, 0.18)
	cbox(iron, (0, 1.8, 3.42), (0.22, 0.12, 0.3), 0.02)
	wheel_x(iron, 0, 1.8, 3.25, 0.26, 0.12, 12)
	wheel_x(wood, 0.36, 0, 1.3, 0.22, 0.4, 10)
	for sx in (0.14, 0.58):
		cbox(iron, (sx, 0.0, 1.3), (0.06, 0.12, 0.52), 0.01)
	bar(iron, (0.62, 0, 1.3), (0.62, 0.0, 0.9), 0.05, 0.05)
	bar(iron, (0.62, 0, 0.9), (0.8, 0.0, 0.9), 0.06, 0.06)
	cbox(wood, (0, 0, 0.06), (0.8, 0.8, 0.12), 0.03)
	return out("HoistJib_", [("Wood", wood, "Timber"), ("Iron", iron, "Iron")])


def hoist_sack():
	# an iron hook (its top is the origin) and a tied sack under it
	iron, sk, rope = M(), M(), M()
	lat(iron, [(0.06, -0.05), (0.06, 0.0), (0.0, 0.02)], 6, 0, 0)
	bar(iron, (0, 0, -0.02), (0, 0, -0.35), 0.07, 0.07)
	arch_band(iron, 0, -0.42, 0.06, 0.12, -0.03, 0.03, a0=0.0, a1=-PI * 1.4, n=8)
	sack(sk, 0, 0, -2.0, 0.55, 1.35)
	lat(rope, [(0.2, -0.62), (0.22, -0.56), (0.22, -0.48), (0.2, -0.44)], 8, 0, 0, loop=True)
	return out("HoistSack_", [("Iron", iron, "Iron"), ("Sack", sk, "Sack"), ("Rope", rope, "Rope")])


def store_tote():
	# a stacking tote, open, its goods showing over the rim (the game tints them per era)
	box_, trim, goods = M(), M(), M()
	cbox(box_, (0, 0, 0.42), (1.5, 1.1, 0.84), 0.05)
	cbox(trim, (0, 0, 0.86), (1.58, 1.18, 0.08), 0.02)
	for sx in (-1, 1):
		cbox(trim, (sx * 0.77, 0, 0.62), (0.04, 0.4, 0.14), 0.01)
	for k, (x, y) in enumerate(((-0.4, -0.15), (0.05, 0.2), (0.45, -0.1))):
		ball(goods, (x, y, 0.85 + 0.04 * k), 0.26, 8, 5)
	return out("StoreTote_", [("Box", box_, "Box"), ("Trim", trim, "Trim"), ("Goods", goods, "Glow")])


# ---------------------------------------------------------------- the yard's shelters: 7 wide, 4.4 deep, open to +Y
SW, SDP = 7.0, 4.4


def shelter(era):
	wood, roof, trim, hay, sk, iron, stone, brick = M(), M(), M(), M(), M(), M(), M(), M()
	hx, hy = SW / 2 - 0.25, SDP / 2 - 0.25
	if era == 1:
		# a hay shelter: four rough posts with knee braces, plates and a ridge beam on two king posts, a deep thatched
		# gable roof in three layered courses with a ridge roll, hay bales under it (a sack hangs from its front plate in
		# the game)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(wood, (sx * hx, sy * hy, 2.1), (0.32, 0.32, 4.2), 0.05)
				bar(wood, (sx * hx, sy * hy, 3.2), (sx * (hx - 0.9), sy * hy, 4.05), 0.16, 0.16)
			cbox(wood, (sx * hx, 0, 4.15), (0.28, SDP - 0.2, 0.28), 0.04)
			bar(wood, (sx * hx, 0, 4.3), (sx * hx, 0, 6.0), 0.2, 0.2)
		for sy in (-1, 1):
			cbox(wood, (0, sy * hy, 4.15), (SW - 0.2, 0.3, 0.3), 0.04)
		cbox(wood, (0, 0, 6.1), (SW - 0.2, 0.26, 0.26), 0.04)
		for sy in (-1, 1):
			for k, (dz, t) in enumerate(((0.0, 0.5), (0.32, 0.36), (0.6, 0.3))):
				a = (0, sy * (SDP / 2 + 0.75 - 0.48 * k), 3.9 + dz)
				b = (0, 0, 6.35 + dz * 0.4)
				bar(roof, a, b, SW + 0.7 - k * 0.15, t)
		rng = G.lathe(roof, [(0.0, -SW / 2 - 0.3), (0.34, -SW / 2 - 0.3), (0.34, SW / 2 + 0.3), (0.0, SW / 2 + 0.3)], 8)
		G.xform(roof, rng, lambda q: (q[2], q[0], 6.75 + q[1]))
		for x, y, z in ((-2.2, -0.9, 0.0), (-0.6, -0.9, 0.0), (1.0, -0.9, 0.0), (-1.4, -0.9, 0.95), (0.2, -0.9, 0.95),
				(2.3, 0.4, 0.0)):
			cbox(hay, (x, y, z + 0.47), (1.55, 1.05, 0.94), 0.12)
			for t in (-0.3, 0.3):
				cbox(trim, (x + t * 1.5, y, z + 0.47), (0.06, 1.08, 0.97), 0.01)
		heap(hay, 1.4, 1.2, 0.0, 0.8, 0.45, 10)
		bar(wood, (2.85, 1.5, 0.0), (3.05, 1.7, 2.3), 0.08, 0.08)
	elif era == 2:
		# a painted cart shed: posts and plates in the era's paint, plank back and ends, a slate lean-to roof with white
		# bargeboards, a shelf of sacks along the back, sacks on the floor, a cart wheel leaning on the end
		for sx in (-1, 0, 1):
			cbox(trim, (sx * hx, hy, 2.3), (0.3, 0.3, 4.6), 0.04)
		cbox(trim, (0, hy, 4.7), (SW - 0.1, 0.32, 0.32), 0.04)
		for sx in (-1, 1):
			cbox(trim, (sx * hx, -hy, 2.9), (0.3, 0.3, 5.8), 0.04)
		cbox(trim, (0, -hy, 5.85), (SW - 0.1, 0.32, 0.32), 0.04)
		n = 14
		for k in range(n):
			x = -hx + 0.1 + (2 * hx - 0.2) * (k + 0.5) / n
			cbox(wood, (x, -hy - 0.05, 2.8), (2 * hx / n - 0.05, 0.12, 5.5), 0.02)
		for sx in (-1, 1):
			for k in range(7):
				y = -hy + 0.15 + (2 * hy - 0.3) * (k + 0.5) / 7
				zt = 5.7 - (y + hy) / (2 * hy) * 1.0
				cbox(wood, (sx * (hx + 0.05), y, zt / 2), (0.12, (2 * hy) / 7 - 0.05, zt), 0.02)
		a, b = (0, SDP / 2 + 0.6, 4.6), (0, -SDP / 2 - 0.4, 6.1)
		bar(roof, a, b, SW + 0.6, 0.22)
		for k in range(8):
			t = (k + 0.5) / 8
			cbox(roof, (0, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t + 0.14), (SW + 0.6, 0.12, 0.08), 0.02)
		for sx in (-1, 1):
			bar(trim, (sx * (SW / 2 + 0.32), a[1], a[2] + 0.1), (sx * (SW / 2 + 0.32), b[1], b[2] + 0.1), 0.1, 0.36)
		cbox(wood, (0, -hy + 0.5, 2.2), (SW - 0.8, 0.8, 0.12), 0.03)
		for k in range(4):
			sack(sk, -2.2 + k * 1.45, -hy + 0.5, 2.26, 0.4, 0.85)
		for k in range(3):
			sack_lying(sk, -1.6 + k * 1.6, -hy + 0.6, 0.0, 1.4, 0.4)
		wheel_x(wood, SW / 2 + 0.25, 1.0, 1.1, 1.05, 0.14, 14)
		wheel_x(iron, SW / 2 + 0.25, 1.0, 1.1, 0.2, 0.3, 8)
	elif era == 3:
		# a brick weigh house: brick walls on a stone footing, stone quoins, an arched opening with a stone ring and a
		# timber counter, a slate hip roof
		ZT = 4.8
		cbox(stone, (0, 0, 0.2), (SW + 0.2, SDP + 0.2, 0.4), 0.05)
		cbox(brick, (0, -hy, 0.4 + (ZT - 0.4) / 2), (SW - 0.3, 0.5, ZT - 0.4), 0.03)
		for sx in (-1, 1):
			cbox(brick, (sx * hx, 0, 0.4 + (ZT - 0.4) / 2), (0.5, SDP - 0.3, ZT - 0.4), 0.03)
			cbox(brick, (sx * (hx - 0.95), hy, 0.4 + (ZT - 0.4) / 2), (1.9, 0.5, ZT - 0.4), 0.03)
			for k in range(5):
				for sy in (-1, 1):
					cbox(stone, (sx * (hx + 0.02), sy * (hy + 0.02), 0.65 + k * 0.9), (0.62 if k % 2 else 0.45,
						0.45 if k % 2 else 0.62, 0.42), 0.04)
		R, zs = 1.6, 2.6
		cbox(brick, (0, hy, (zs + R + ZT) / 2 + 0.1), (2 * R + 0.1, 0.5, ZT - zs - R + 0.2), 0.03)
		arch_band(stone, 0, zs, R, R + 0.35, hy - 0.27, hy + 0.32, n=12)
		cbox(stone, (0, hy + 0.05, zs + R + 0.2), (0.5, 0.6, 0.5), 0.05)
		cbox(wood, (0, hy - 0.1, 1.35), (2 * R - 0.05, 0.9, 0.14), 0.03)
		cbox(wood, (0, hy - 0.3, 0.85), (2 * R - 0.2, 0.12, 0.9), 0.02)
		cbox(stone, (0, 0, ZT + 0.1), (SW + 0.5, SDP + 0.5, 0.25), 0.05)
		tile_roof(roof, SW / 2 + 0.45, SDP / 2 + 0.45, ZT + 0.22, 1.4, 0.25, ZT + 2.3, 3, 0.9)
		cbox(stone, (0, 0, ZT + 2.33), (2.9, 0.5, 0.16), 0.04)
		for k in range(3):
			sack(sk, -2.0 + k * 0.7, -hy + 0.6, 0.4, 0.34, 0.75)
	else:
		# a steel loading canopy: steel posts and beams, a corrugated mono-pitch roof with a yellow fascia, a roll-up
		# shutter at the back under its roller box, hazard bollards at the front corners, crates waiting
		for sx in (-1, 1):
			for sy in (-1, 1):
				h = 5.2 if sy > 0 else 4.6
				cbox(iron, (sx * hx, sy * hy, h / 2), (0.3, 0.3, h), 0.02)
				cbox(iron, (sx * hx, sy * hy, 0.06), (0.6, 0.6, 0.12), 0.02)
			bar(iron, (sx * hx, hy, 5.2), (sx * hx, -hy, 4.6), 0.3, 0.3)
		for sy in (-1, 1):
			cbox(iron, (0, sy * hy, (5.2 if sy > 0 else 4.6) + 0.05), (SW - 0.1, 0.26, 0.3), 0.02)
		a, b = (0, SDP / 2 + 0.7, 5.45), (0, -SDP / 2 - 0.5, 4.8)
		n = 14
		pitch = (SW + 0.6) / n
		for k in range(n):
			x = -SW / 2 - 0.3 + pitch * (k + 0.5)
			bar(roof, (x, a[1], a[2]), (x, b[1], b[2]), pitch * 0.55, 0.16)
			if k < n - 1:
				bar(roof, (x + pitch / 2, a[1], a[2] - 0.06), (x + pitch / 2, b[1], b[2] - 0.06), pitch * 0.5, 0.1)
		cbox(trim, (0, a[1], a[2] - 0.1), (SW + 0.7, 0.12, 0.5), 0.02)
		for sx in (-1, 1):
			bar(trim, (sx * (SW / 2 + 0.33), a[1], a[2] - 0.1), (sx * (SW / 2 + 0.33), b[1], b[2] - 0.1), 0.08, 0.4)
		cbox(iron, (0, -hy, 4.15), (SW - 0.6, 0.6, 0.6), 0.05)
		for k in range(14):
			cbox(stone, (0, -hy + 0.05, 0.2 + k * 0.28), (SW - 0.9, 0.1, 0.24), 0.02)
		for sx in (-1, 1):
			lat(trim, [(0.0, 0.0), (0.2, 0.0), (0.2, 1.1), (0.16, 1.2), (0.0, 1.2)], 10, sx * (hx - 0.1), hy + 0.8)
			for z in (0.3, 0.75):
				lat(iron, [(0.205, z), (0.215, z + 0.02), (0.215, z + 0.16), (0.205, z + 0.18)], 10, sx * (hx - 0.1), hy + 0.8,
					loop=True)
		for k in range(2):
			crate(sk, trim, -1.5 + k * 1.6, -hy + 1.0, 0.0, 1.1, 1.0)
	return out("YardShelter%d_" % era, [("Wood", wood, "Wood"), ("Roof", roof, "Thatch" if era == 1 else "Roof"),
		("Trim", trim, "Trim"), ("Hay", hay, "Hay"), ("Sack", sk, "Sack"), ("Iron", iron, "Iron"),
		("Stone", stone, "Stone"), ("Brick", brick, "Brick")])


PIECES = [("GranaryBin%d" % e, (lambda e=e: grain_bin(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("GranaryRack%d" % e, (lambda e=e: rack(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("GranaryScale%d" % e, (lambda e=e: scale(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("HoistJib", hoist_jib), ("HoistSack", hoist_sack), ("StoreTote", store_tote)] \
	+ [("YardShelter%d" % e, (lambda e=e: shelter(e))) for e in (1, 2, 3, 4)]

if __name__ == "__main__":
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, merge=True)
