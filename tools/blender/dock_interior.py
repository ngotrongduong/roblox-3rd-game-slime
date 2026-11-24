# The Dock's (fishing pond's) yard and boathouse props, one of each an era (the owner, 2026-11-24: every piece at real
# size and crafted for its era). Ten kinds: BaitShed, NetDryRack, FishCounter, CrateStack, OarRack, BoatRepair, Bollard,
# TrapStack, DockLamp, Workbench. Eras: 1 hamlet (raw timber, rope, thatch, iron), 2 painted (cream plaster and paint, red
# tiles, pink trim), 3 town (grey stone, red tiles, dark timber, iron), 4 slime tech (steel, copper, glass, green goo),
# 5 capital (white marble, gold, blue glass). Same road as tools/blender/training_interior.py: its helpers, through
# granary_pieces.build, one object a material slot `{Piece}_{Slot}` (the game paints it by slot name, BreedingStages PAINT).
# Builders work in METRES (a player is 5 studs = 1.75 m, 1 m = 2.86 studs); `fin` turns them into studs (1 Blender unit =
# 1 stud, Z up, the front on +Y = Roblox -Z as the gear shed, every foot's middle at the origin).
# No new slot: only names PAINT knows (Bark for real timber in every era, Cloud for ice, Egg2 for blue paint and cloth).
# Run: tools/blender/dock_interior.ps1 (DOCK_ONLY=Name,Name builds only those). Out: art/models/granary/blender/
# (+ dock_rows.txt: the Config.LibraryKit rows).
import math
import os
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
import training_interior as T  # noqa: E402
from granary_pieces import box, cbox, lat, ball, bar, arc, prism  # noqa: E402
from training_interior import Slots, fin, limb, poly_limb, blob, ring, hoop, shell, ext_x  # noqa: E402

PI = math.pi
TAU = 2 * PI
S = 2.86
for k, v in {"Cloud": (0.98, 0.98, 1.0), "Egg2": (0.77, 0.87, 0.98), "Bark": (0.44, 0.31, 0.21), "Wood": (0.62, 0.42, 0.24),
		"Straw": (0.9, 0.78, 0.4), "Clay": (0.78, 0.4, 0.27), "Tiles": (0.75, 0.25, 0.2)}.items():
	G.COL.setdefault(k, v)
T.ANG.update({"Cloud": 40, "Egg2": 40, "Bark": 40})

WALL = {1: "Wood", 2: "Paint", 3: "Stone", 4: "Steel", 5: "Marble"}
ROOF = {1: "Straw", 2: "Tiles", 3: "Tiles", 4: "Steel", 5: "Glass"}
FLOOR = {1: "Wood", 2: "Wood", 3: "Stone", 4: "Steel", 5: "Marble"}
P = {1: "Wood", 2: "Paint", 3: "Iron", 4: "Steel", 5: "Marble"}  # a frame
A = {1: "Rope", 2: "Trim", 3: "Iron", 4: "Brass", 5: "Gold"}  # its fittings
FISH = {1: "Clay", 2: "Cloth", 3: "Steel", 4: "Goo", 5: "Gold"}
FLOAT = {1: "Clay", 2: "Red", 3: "Wood", 4: "Goo", 5: "Gold"}
BUOY = {1: "Clay", 2: "Red", 3: "Red", 4: "Glow", 5: "Gold"}


# ---------------------------------------------------------------- shared shapes
def fish(sl, slot, x, y, z, L=0.3, flat=False):
	# a fish along X: standing in the XZ plane facing the front, or lying flat (on a tray)
	if flat:
		blob(sl[slot], (x, y, z), L * 0.5, L * 0.17, 0.018, 6, 2)
		box(sl[slot], (x + L * 0.58, y, z), (L * 0.2, L * 0.24, 0.012))
	else:
		blob(sl[slot], (x, y, z), L * 0.5, 0.012, L * 0.19, 6, 2)
		prism(sl[slot], [(x + L * 0.4, z), (x + L * 0.72, z + L * 0.2), (x + L * 0.72, z - L * 0.2)], y - 0.01, y + 0.01)


def net(sl, slot, x0, x1, zt, zb, y, pitch=0.25):
	# a hanging net: a grid of cords, the rows 1.4 cm proud of the columns
	n, m = max(1, round((x1 - x0) / pitch)), max(1, round((zt - zb) / pitch))
	cols = [x0 + (x1 - x0) * i / n for i in range(n + 1)]
	for x in cols:
		box(sl[slot], (x, y, (zt + zb) / 2), (0.014, 0.014, zt - zb))
	for j in range(m + 1):
		box(sl[slot], ((x0 + x1) / 2, y + 0.014, zb + (zt - zb) * j / m), (x1 - x0, 0.014, 0.014))
	return cols


def bucket(sl, slot, band, x, y, z0=0.0, h=0.32, r=0.17):
	lat(sl[slot], [(0.0, z0), (r * 0.85, z0), (r, z0 + h), (r + 0.015, z0 + h + 0.01), (r - 0.02, z0 + h + 0.01), (r * 0.85 - 0.02, z0 + 0.03), (0.0, z0 + 0.03)], 8, x, y)
	for z in (z0 + h * 0.25, z0 + h * 0.8):
		ring(sl[band], r * (0.88 + 0.12 * (z - z0) / h), 0.014, z, 8, x, y)
	G.arch_band(sl[band], x, z0 + h, r * 0.92, r * 0.92 + 0.014, y - 0.007, y + 0.007, 0.0, PI, 6)


def barrel(sl, slot, band, x, y, z0, h, r):
	lat(sl[slot], [(0.0, z0), (r * 0.85, z0), (r, z0 + h / 2), (r * 0.85, z0 + h), (0.0, z0 + h)], 10, x, y)
	for z, rr in ((z0 + h * 0.2, r * 0.93), (z0 + h * 0.8, r * 0.93)):
		ring(sl[band], rr, 0.016, z, 10, x, y)


def rope_coil(sl, x, y, z, R, n=3, r=0.03):
	for i in range(n):
		ring(sl["Rope"], R, r, z + 0.05 * i, 10, x, y)


def arcband_x(m, hy, z0, hz, t, x0, x1, n=8):
	# a half-round band in the YZ plane (outer half axes hy, hz; t thick) from x0 to x1
	out = [(hy * math.cos(PI * k / n), z0 + hz * math.sin(PI * k / n)) for k in range(n + 1)]
	inn = [((hy - t) * math.cos(PI * k / n), z0 + (hz - t) * math.sin(PI * k / n)) for k in range(n, -1, -1)]
	ext_x(m, out + inn, x0, x1)


def gable(m, hy, ze, ridge, oh, t, x0, x1):
	# a gable roof slab over walls y = +-hy, eaves ze, the underside rising to `ridge`; oh overhang, t thick
	k = (ridge - ze) / hy
	y0, zs = hy + oh, ze - (ridge - ze) / hy * oh
	ext_x(m, [(-y0, zs), (0.0, ridge), (y0, zs), (y0, zs + t), (0.0, ridge + t), (-y0, zs + t)], x0, x1)


def lantern(sl, frame, glass, x, y, z0, w, h, roof, pane=True):
	# a square lantern: foot, four corner posts, a pane, a glowing core, a pyramid cap and a knob
	box(sl[frame], (x, y, z0 + 0.02), (w + 0.04, w + 0.04, 0.04))
	for sx in (-1, 1):
		for sy in (-1, 1):
			limb(sl[frame], (x + sx * w / 2, y + sy * w / 2, z0 + 0.04), (x + sx * w / 2, y + sy * w / 2, z0 + h), 0.014, 0.014, 4)
	if pane:
		box(sl[glass], (x, y, z0 + h / 2 + 0.02), (w * 0.92, w * 0.92, h - 0.06))
	ball(sl["Glow"], (x, y, z0 + h / 2), w * 0.3, 8, 4)
	box(sl[frame], (x, y, z0 + h), (w + 0.04, w + 0.04, 0.03))
	lat(sl[roof], [(w * 0.78, z0 + h + 0.015), (0.0, z0 + h + 0.13)], 4, x, y, phase=PI / 4)
	ball(sl[roof], (x, y, z0 + h + 0.14), 0.025, 6, 3)


# ---------------------------------------------------------------- BaitShed: foot 3.0 x 2.6 m, eaves 2.5 m, ridge 3.6-4.1 m,
# the door 0.85 x 2.2 m and a serving window with its counter (z 1.0 to 1.9) to the front (+Y)
def bait_shed(era):
	sl = Slots()
	w = sl[WALL[era]]
	box(sl[FLOOR[era]], (0, 0, 0.03), (2.9, 2.5, 0.06))
	# walls 0.1 m: back, two sides; the front in piers, a sill wall, a head over the window and a lintel over the door
	if era != 5:
		box(w, (0, -1.25, 1.25), (3.0, 0.1, 2.5))
	else:
		box(w, (0, -1.25, 1.25), (3.0, 0.1, 2.5))
	for sx in (-1, 1):
		box(w, (sx * 1.45, 0, 1.25), (0.1, 2.4, 2.5))
	for cx, cw, z0, h in ((-1.4, 0.2, 0.0, 2.5), (-0.475, 1.65, 0.0, 1.0), (-0.475, 1.65, 1.9, 0.6), (0.45, 0.2, 0.0, 2.5),
			(0.975, 0.85, 2.2, 0.3), (1.45, 0.1, 0.0, 2.5)):
		box(w, (cx, 1.25, z0 + h / 2), (cw, 0.1, h))
	box(sl["Wood" if era in (1, 3) else A[era] if era != 4 else "Brass"], (0.975, 1.31, 2.28), (0.9, 0.03, 0.05))  # the door's head board
	rf = sl[ROOF[era]]
	ze = 2.5
	if era in (1, 2, 3):
		ridge = {1: 3.45, 2: 3.5, 3: 3.7}[era]
		t = {1: 0.26, 2: 0.08, 3: 0.1}[era]
		oh = {1: 0.2, 2: 0.15, 3: 0.15}[era]  # (short at the front, so the fish sign under the eave shows)
		for sx in (-1, 1):
			ext_x(w, [(-1.3, ze), (0.0, ridge), (1.3, ze)], sx * 1.45 - 0.05, sx * 1.45 + 0.05)
		gable(rf, 1.3, ze, ridge, oh, t, -1.6, 1.6)
		top = ridge + t
	elif era == 4:
		# a mono-pitch steel roof sloping back, the side walls wedged to it
		zr = lambda y: 2.5 + (1.3 - y) / 2.6 * 0.9
		for sx in (-1, 1):
			ext_x(w, [(-1.3, 2.5), (1.3, 2.5), (-1.3, 3.4)], sx * 1.45 - 0.05, sx * 1.45 + 0.05)
		ext_x(rf, [(-1.5, zr(-1.5)), (1.5, zr(1.5)), (1.5, zr(1.5) + 0.1), (-1.5, zr(-1.5) + 0.1)], -1.6, 1.6)
		top = zr(-1.5) + 0.1
	else:
		# a blue glass barrel roof on gold ribs
		for sx in (-1, 1):
			ext_x(w, arc(0.0, 2.5, 1.3, 0.0, PI, 10, 1.2 / 1.3), sx * 1.45 - 0.05, sx * 1.45 + 0.05)
		arcband_x(rf, 1.55, 2.45, 1.31, 0.08, -1.6, 1.6, 12)
		for x in (-1.5, -0.75, 0.0, 0.75, 1.5):
			arcband_x(sl["Gold"], 1.58, 2.45, 1.34, 0.12, x - 0.04, x + 0.04, 12)
		top = 2.45 + 1.34
	# the counter shelf outside the window, an awning over it, the door leaf swung in, and the fish sign above
	cs = {1: "Wood", 2: "Trim", 3: "Stone", 4: "Steel", 5: "Gold"}[era]
	cbox(sl[cs], (-0.475, 1.5, 1.03), (1.85, 0.42, 0.06), 0.015)
	for sx in (-1, 1):
		bar(sl[cs], (-0.475 + sx * 0.85, 1.3, 0.95), (-0.475 + sx * 0.85, 1.62, 1.0), 0.05, 0.05)
	aw = {1: "Canvas", 2: "Trim", 3: "Cloth", 4: "Glass", 5: "Egg2"}[era]
	bar(sl[aw], (-0.475, 1.3, 1.98), (-0.475, 1.85, 1.76), 1.9, 0.03)
	leaf = sl["Steel" if era == 4 else "Wood"]
	box(leaf, (0.58, 0.8, 1.1), (0.04, 0.8, 2.1))
	sg = {1: "Wood", 2: "Trim", 3: "Wood", 4: "Steel", 5: "Marble"}[era]
	box(sl[sg], (-0.475, 1.31, 2.18), (1.0, 0.03, 0.26))
	fish(sl, FISH[era], -0.6, 1.335, 2.18, 0.5)
	if era == 1:
		for sx in (-1, 1):
			for sy in (-1, 1):
				limb(w, (sx * 1.5, sy * 1.3, 0.0), (sx * 1.5, sy * 1.3, 2.5), 0.08, 0.075, 6)
		for x in (-1.1, -0.8, -0.5, -0.2, 0.2, 0.5, 0.8, 1.1):
			box(w, (x, -1.31, 1.25), (0.06, 0.02, 2.4))
		limb(rf, (-1.65, 0, top + 0.02), (1.65, 0, top + 0.02), 0.1, 0.1, 6)
		for x in (-1.0, 0.0, 1.0):
			poly_limb(sl["Rope"], [(x, -1.5, 2.3), (x, -0.8, 3.0), (x, 0.0, top + 0.08), (x, 0.8, 3.0), (x, 1.5, 2.3)], 0.018, 4)
	elif era == 2:
		for sx in (-1, 1):
			for sy in (-1, 1):
				box(sl["Trim"], (sx * 1.47, sy * 1.27, 1.25), (0.1, 0.1, 2.5))
		box(sl["Trim"], (0.45, 1.31, 1.2), (0.2, 0.03, 2.4))
		box(sl["Trim"], (-0.475, 1.31, 1.95), (1.65, 0.03, 0.06))
		limb(sl["Trim"], (-1.65, 0, top + 0.05), (1.65, 0, top + 0.05), 0.07, 0.07, 6)
		for sx in (-1, 1):
			bar(sl["Trim"], (sx * 1.55, -1.55, ze - 0.3), (sx * 1.55, 0.0, ridge + 0.1), 0.05, 0.1)
			bar(sl["Trim"], (sx * 1.55, 1.55, ze - 0.3), (sx * 1.55, 0.0, ridge + 0.1), 0.05, 0.1)
	elif era == 3:
		for sx in (-1, 1):
			for sy in (-1, 1):
				for i in range(6):
					lx, ly = (0.3, 0.16) if i % 2 else (0.16, 0.3)
					box(sl["Stone"], (sx * (1.5 - lx / 2 + 0.01), sy * (1.3 - ly / 2 + 0.01), 0.2 + 0.4 * i), (lx, ly, 0.34))
		for z in (2.25,):
			box(sl["Wood"], (0.975, 1.3, z), (0.9, 0.06, 0.1))
		box(sl["Wood"], (0.59, 1.31, 1.1), (0.08, 0.04, 2.2))
		for x in (-1.0, -0.5, 0.0):
			limb(sl["Iron"], (x, 1.31, 1.0), (x, 1.31, 1.9), 0.012, 0.012, 4)
		for z in (0.35, 1.75):
			box(sl["Iron"], (0.62, 0.9, z), (0.02, 0.5, 0.06))
		cbox(sl["Stone"], (-0.95, -0.7, 3.5), (0.5, 0.5, 1.2), 0.02)  # the chimney, through the roof
		cbox(sl["Stone"], (-0.95, -0.7, 4.12), (0.62, 0.62, 0.08), 0.01)
		limb(rf, (-1.65, 0, top + 0.06), (1.65, 0, top + 0.06), 0.08, 0.08, 6)
		for sx in (-1, 1):
			box(sl["Wood"], (sx * 1.0, 1.62, 2.38), (0.1, 0.4, 0.1))
	elif era == 4:
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(w, (sx * 1.48, sy * 1.28, 1.25), (0.14, 0.14, 2.5), 0.02)
				for z in (0.3, 1.25, 2.2):
					G.stud(sl["Brass"], (sx * 1.48, sy * 1.35, z), (0, sy, 0), 0.025)
		box(sl["Glow"], (0.975, 1.31, 2.32), (0.8, 0.012, 0.05))
		box(sl["Brass"], (-0.475, 1.31, 1.0), (1.65, 0.012, 0.04))
		limb(sl["Copper"], (1.2, -0.9, 3.0), (1.2, -0.9, 3.95), 0.07, 0.07, 6)
		lat(sl["Copper"], [(0.07, 3.95), (0.12, 3.97), (0.0, 4.05)], 6, 1.2, -0.9)
		for z in (0.3, 0.8):
			box(sl["Goo"], (-1.51, 0.0, z + 0.3), (0.012, 2.3, 0.03))
	else:
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(w, (sx * 1.5, sy * 1.3, 1.25), (0.24, 0.24, 2.5), 0.02)
				box(sl["Gold"], (sx * 1.5, sy * 1.3, 2.46), (0.28, 0.28, 0.08))
				box(sl["Gold"], (sx * 1.5, sy * 1.3, 0.05), (0.28, 0.28, 0.1))
		box(sl["Gold"], (0.975, 1.31, 2.25), (0.9, 0.04, 0.08))
		box(sl["Gold"], (0.58, 1.31, 1.1), (0.08, 0.04, 2.2))
		for sx in (-1, 1):
			ball(sl["Gold"], (sx * 1.65, 0, 3.8), 0.07, 6, 3)
	return fin("BaitShed%d" % era, sl)


# ---------------------------------------------------------------- NetDryRack: 3.0 m wide x 0.4 m deep, 2.3-2.6 m tall
def net_rack(era):
	sl = Slots()
	xs = [-1.4, 0.0, 1.4] if era in (1, 3, 5) else [-1.3, 1.3]
	zbar, top = 2.3, {1: 2.5, 2: 2.45, 3: 2.5, 4: 2.45, 5: 2.55}[era]
	for X in xs:
		if era == 1:
			limb(sl["Wood"], (X, 0, 0.0), (X, 0, top - 0.1), 0.08, 0.065, 6)
			for sy in (-1, 1):
				limb(sl["Wood"], (X, 0, top - 0.3), (X, sy * 0.09, top), 0.035, 0.028, 5)
			box(sl["Wood"], (X, 0, 0.04), (0.14, 0.4, 0.08))
			ring(sl["Rope"], 0.07, 0.016, zbar - 0.12, 8, X)
		elif era == 2:
			cbox(sl["Paint"], (X, 0, top / 2), (0.1, 0.1, top), 0.015)
			ball(sl["Trim"], (X, 0, top + 0.05), 0.06, 8, 4)
			for sy in (-1, 1):
				bar(sl["Paint"], (X, sy * 0.19, 0.05), (X, 0, 1.3), 0.06, 0.05)
			box(sl["Trim"], (X, 0, 0.03), (0.16, 0.2, 0.06))
		elif era == 3:
			cbox(sl["Stone"], (X, 0, 0.12), (0.3, 0.4, 0.24), 0.02)
			limb(sl["Iron"], (X, 0, 0.24), (X, 0, top - 0.04), 0.04, 0.035, 6)
			ball(sl["Iron"], (X, 0, top), 0.055, 6, 3)
			ring(sl["Iron"], 0.045, 0.014, 0.4, 6, X)
		elif era == 4:
			cbox(sl["Steel"], (X, 0, top / 2), (0.1, 0.1, top), 0.02)
			for sy in (-1, 1):
				bar(sl["Steel"], (X, sy * 0.2, 0.03), (X, sy * 0.03, 1.4), 0.07, 0.05)
			box(sl["Steel"], (X, 0, 0.02), (0.16, 0.44, 0.04))
			box(sl["Goo"], (X, 0.056, 1.3), (0.03, 0.012, 1.0))
			box(sl["Brass"], (X, 0, zbar), (0.14, 0.14, 0.05))
		else:
			lat(sl["Marble"], [(0.0, 0.0), (0.16, 0.0), (0.16, 0.1), (0.1, 0.14), (0.085, 2.3), (0.11, 2.34), (0.0, 2.34)], 10, X, 0)
			for z in (0.14, 2.3):
				ring(sl["Gold"], 0.1, 0.02, z, 10, X)
			lat(sl["Gold"], [(0.0, 2.34), (0.14, 2.34), (0.14, 2.42), (0.0, 2.42)], 8, X, 0)
			ball(sl["Gold"], (X, 0, 2.45), 0.05, 6, 3)  # (on the beam, which lies over the columns)
	xe = max(xs) + 0.2
	if era == 1:
		limb(sl["Wood"], (-xe, 0, zbar), (xe, 0, zbar), 0.05, 0.05, 6)
	elif era == 2:
		box(sl["Trim"], (0, 0, zbar), (2 * xe, 0.06, 0.08))
		box(sl["Paint"], (0, 0, zbar - 0.07), (2 * xe, 0.04, 0.06))
	elif era == 3:
		limb(sl["Iron"], (-xe, 0, zbar), (xe, 0, zbar), 0.03, 0.03, 6)
		for x in (-1.0, -0.4, 0.4, 1.0):
			hoop(sl["Iron"], x, 0.0, zbar - 0.04, 0.02, 0.035, 0.012, 6, "y")
	elif era == 4:
		limb(sl["Steel"], (-xe, 0, zbar), (xe, 0, zbar), 0.035, 0.035, 6)
		for sx in (-1, 1):
			ball(sl["Brass"], (sx * xe, 0, zbar), 0.05, 6, 3)
		box(sl["Glow"], (0, 0.045, zbar), (2 * xe - 0.2, 0.012, 0.02))
	else:
		cbox(sl["Marble"], (0, 0, zbar + 0.06), (2 * xe + 0.1, 0.26, 0.12), 0.02)
		box(sl["Gold"], (0, 0.131, zbar + 0.06), (2 * xe, 0.012, 0.04))
	ns = {1: "Rope", 2: "Rope", 3: "Rope", 4: "Copper", 5: "Egg2"}[era]
	y = 0.17
	if era == 4:
		cols = net(sl, ns, -1.1, 1.1, zbar - 0.07, 1.0, y, 0.22)
	elif len(xs) == 3:
		cols = net(sl, ns, -1.3, -0.1, zbar - 0.07, 1.0, y) + net(sl, ns, 0.1, 1.3, zbar - 0.07, 1.0, y)
	else:
		cols = net(sl, ns, -1.15, 1.15, zbar - 0.07, 1.0, y)
	for x in cols[::2]:  # floats knotted on the net's foot
		ball(sl[FLOAT[era]], (x, y + 0.007, 1.0), 0.055, 6, 3)
	return fin("NetDryRack%d" % era, sl)


# ---------------------------------------------------------------- FishCounter: worktop 0.95 m, 1.8 x 0.7 m (a pole to 1.5 m at most)
def fish_counter(era):
	sl = Slots()
	TOP = {1: "Wood", 2: "Trim", 3: "Stone", 4: "Steel", 5: "Marble"}[era]
	cbox(sl[TOP], (0, 0, 0.93), (1.8, 0.7, 0.04), 0.012)
	if era == 1:
		for sx in (-1, 1):
			for sy in (-1, 1):
				limb(sl["Wood"], (sx * 0.8 + sx * 0.03, sy * 0.28 + sy * 0.03, 0.0), (sx * 0.8, sy * 0.28, 0.91), 0.045, 0.04, 5)
		for sy in (-1, 1):
			box(sl["Wood"], (0, sy * 0.28, 0.3), (1.6, 0.05, 0.05))
		box(sl["Wood"], (-0.4, 0, 0.32), (0.8, 0.5, 0.03))
		ring(sl["Rope"], 0.052, 0.014, 0.6, 6, -0.8, 0.28)
	elif era == 2:
		cbox(sl["Paint"], (-0.4, 0, 0.46), (1.0, 0.64, 0.88), 0.02)
		for x in (-0.65, -0.15):
			box(sl["Trim"], (x, 0.325, 0.5), (0.4, 0.012, 0.7))
			box(sl["Brass"], (x + 0.15, 0.335, 0.5), (0.04, 0.02, 0.1))
		for sy in (-1, 1):
			cbox(sl["Paint"], (0.83, sy * 0.28, 0.45), (0.07, 0.07, 0.9), 0.01)
		box(sl["Paint"], (0.83, 0, 0.3), (0.05, 0.6, 0.04))
	elif era == 3:
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Iron"], (sx * 0.8, sy * 0.28, 0.45), (0.07, 0.07, 0.9), 0.01)
				G.stud(sl["Iron"], (sx * 0.8, sy * 0.32, 0.8), (0, sy, 0), 0.02)
			box(sl["Iron"], (sx * 0.8, 0, 0.25), (0.05, 0.56, 0.05))
		for sy in (-1, 1):
			box(sl["Iron"], (0, sy * 0.28, 0.25), (1.6, 0.05, 0.05))
		box(sl["Wood"], (-0.3, 0, 0.275), (1.0, 0.5, 0.03))
	elif era == 4:
		cbox(sl["Steel"], (-0.3, 0, 0.44), (1.2, 0.62, 0.86), 0.02)
		box(sl["Goo"], (-0.3, 0.316, 0.7), (1.0, 0.012, 0.03))
		box(sl["Glass"], (-0.3, 0.0, 0.955), (1.0, 0.5, 0.03))
		for sy in (-1, 1):
			cbox(sl["Steel"], (0.8, sy * 0.28, 0.45), (0.07, 0.07, 0.9), 0.01)
		box(sl["Steel"], (0.8, 0, 0.25), (0.05, 0.6, 0.04))
		limb(sl["Copper"], (0.88, 0.1, 0.1), (0.88, 0.1, 0.5), 0.025, 0.025, 6)
		poly_limb(sl["Copper"], [(0.88, 0.1, 0.5), (0.88, 0.1, 0.82), (0.7, 0.1, 0.82)], 0.025, 6)
		limb(sl["Steel"], (-0.88, -0.3, 0.9), (-0.88, -0.3, 1.38), 0.03, 0.03, 6)
		ball(sl["Goo"], (-0.88, -0.3, 1.43), 0.07, 8, 4)
	else:
		for sx in (-1, 1):
			lat(sl["Marble"], [(0.0, 0.0), (0.15, 0.0), (0.15, 0.06), (0.09, 0.1), (0.08, 0.84), (0.13, 0.91), (0.0, 0.91)], 8, sx * 0.75, 0)
			for z in (0.08, 0.84):
				ring(sl["Gold"], 0.1, 0.018, z, 8, sx * 0.75)
		cbox(sl["Marble"], (-0.35, 0, 0.28), (0.9, 0.5, 0.05), 0.012)  # (a half shelf: the bucket stands beside it)
		box(sl["Gold"], (0, 0.356, 0.93), (1.8, 0.012, 0.045))
		limb(sl["Gold"], (-0.85, -0.3, 0.95), (-0.85, -0.3, 1.4), 0.025, 0.025, 6)
		ball(sl["Glow"], (-0.85, -0.3, 1.45), 0.07, 8, 4)
	# the ice tray with fish, a board with a knife, the bucket under
	TR = {1: "Wood", 2: "Trim", 3: "Steel", 4: "Steel", 5: "Gold"}[era]
	box(sl[TR], (-0.4, 0.0, 0.96), (0.78, 0.42, 0.03))
	for sx in (-1, 1):
		box(sl[TR], (-0.4 + sx * 0.385, 0, 0.99), (0.03, 0.42, 0.04))
	for sy in (-1, 1):
		box(sl[TR], (-0.4, sy * 0.195, 0.99), (0.78, 0.03, 0.04))
	box(sl["Cloud"], (-0.4, 0, 0.99), (0.72, 0.36, 0.04))
	for x, y in ((-0.65, 0.1), (-0.2, -0.12), (-0.5, -0.1)):
		cbox(sl["Cloud"], (x, y, 1.03), (0.07, 0.07, 0.05), 0.012)
	for i, (x, y, L) in enumerate(((-0.5, 0.08, 0.3), (-0.3, -0.07, 0.26), (-0.55, -0.09, 0.22))):
		fish(sl, FISH[era] if era != 4 else "Clay", x, y, 1.03, L, True)
	box(sl["Bark" if era != 4 else "Wood"], (0.35, 0.05, 0.96), (0.5, 0.36, 0.03))
	box(sl["Steel" if era != 4 else "Brass"], (0.5, 0.0, 0.985), (0.2, 0.025, 0.012))
	box(sl["Bark"], (0.38, 0.0, 0.985), (0.1, 0.03, 0.02))
	fish(sl, "Clay", 0.3, 0.09, 0.985, 0.2, True)
	BK = {1: "Wood", 2: "Paint", 3: "Wood", 4: "Steel", 5: "Gold"}[era]
	bucket(sl, BK, A[era] if era != 1 else "Rope", 0.45 if era != 2 else 0.5, 0.05, 0.0, 0.34, 0.17)
	return fin("FishCounter%d" % era, sl)


# ---------------------------------------------------------------- CrateStack: about 1.8 m wide, 1.2-1.5 m high
def crate(sl, slot, band, x, y, z0, sx, sy, sz, rot=0.0, diag=False):
	cbox(sl[slot], (x, y, z0 + sz / 2), (sx, sy, sz), 0.02, rot)
	for f in (0.22, 0.78):
		box(sl[band], (x, y, z0 + sz * f), (sx + 0.016, sy + 0.016, 0.05), rot)
	if diag:
		bar(sl[band], (x - sx * 0.4, y + sy / 2 + 0.01, z0 + 0.06), (x + sx * 0.4, y + sy / 2 + 0.01, z0 + sz - 0.06), 0.05, 0.016)


def crate_stack(era):
	sl = Slots()
	body = {1: "Wood", 2: "Paint", 3: "Wood", 4: "Steel", 5: "Marble"}[era]
	band = {1: "Rope", 2: "Trim", 3: "Iron", 4: "Brass", 5: "Gold"}[era]
	box(sl["Wood" if era != 5 else "Marble"], (-0.1, 0, 0.04), (1.4, 0.7, 0.08))  # a pallet
	if era == 5:
		for x, z0, sx in ((-0.55, 0.08, 0.7), (0.2, 0.08, 0.7)):
			cbox(sl["Marble"], (x, 0, z0 + 0.25), (sx, 0.6, 0.5), 0.02)
			ext_x(sl["Marble"], arc(0.0, z0 + 0.5, 0.3, 0.0, PI, 8, 0.15 / 0.3), x - sx / 2, x + sx / 2)  # the domed lid
			for f in (-0.22, 0.22):
				box(sl["Gold"], (x + f, 0, z0 + 0.25), (0.05, 0.62, 0.5))
				ext_x(sl["Gold"], arc(0.0, z0 + 0.5, 0.31, 0.0, PI, 8, 0.17 / 0.31) + arc(0.0, z0 + 0.5, 0.27, PI, 0.0, 8, 0.12 / 0.27),
					x + f - 0.025, x + f + 0.025)
			box(sl["Gold"], (x, 0.31, z0 + 0.45), (0.1, 0.02, 0.12))
		crate(sl, "Marble", "Gold", -0.2, 0.0, 0.72, 0.64, 0.54, 0.5, 0.0)
		cbox(sl["Gold"], (-0.2, 0.28, 0.97), (0.1, 0.02, 0.1), 0.005)
		lat(sl["Marble"], [(0.0, 0.0), (0.16, 0.0), (0.22, 0.2), (0.28, 0.5), (0.2, 0.78), (0.24, 0.9), (0.0, 0.9)], 10, 0.62, 0.05)
		for z in (0.1, 0.78):
			ring(sl["Gold"], 0.2, 0.02, z, 10, 0.62, 0.05)
		ball(sl["Gold"], (0.62, 0.05, 0.96), 0.05, 6, 3)
		return fin("CrateStack5", sl)
	diag = era in (1, 3)
	crate(sl, body, band, -0.55, 0, 0.08, 0.7, 0.6, 0.6, 0.0, diag)
	crate(sl, body, band, 0.2, 0, 0.08, 0.7, 0.6, 0.6, 0.0, diag)
	crate(sl, body, band, -0.2, 0.0, 0.68, 0.64, 0.54, 0.55, 0.18, False)
	if era == 4:
		for x in (-0.55, 0.2):
			box(sl["Goo"], (x, 0.307, 0.5), (0.5, 0.012, 0.03))
			box(sl["Brass"], (x, 0.31, 0.3), (0.12, 0.016, 0.08))
		box(sl["Glow"], (-0.2 + 0.05, 0.28, 1.0), (0.1, 0.01, 0.04), 0.18)
		barrel(sl, "Steel", "Brass", 0.62, 0.05, 0.0, 0.95, 0.28)
		for a in range(5):
			G.stud(sl["Brass"], (0.62 + 0.27 * math.cos(a * TAU / 5), 0.05 + 0.27 * math.sin(a * TAU / 5), 0.5), (math.cos(a * TAU / 5), math.sin(a * TAU / 5), 0), 0.02)
		ball(sl["Goo"], (0.62, 0.05, 0.97), 0.04, 6, 3)
	else:
		barrel(sl, "Wood", band, 0.62, 0.05, 0.0, 0.95, 0.28)
		puck_slot = "Straw" if era == 1 else "Wood"
		if era == 1:
			ring(sl["Rope"], 0.28, 0.02, 0.55, 10, 0.62, 0.05)
			limb(sl["Wood"], (0.2, 0.0, 0.14), (0.5, 0.2, 0.18), 0.018, 0.018, 4)
		if era == 3:
			limb(sl["Iron"], (-0.2, -0.33, 1.02), (-0.2, 0.33, 1.02), 0.012, 0.012, 4)
	return fin("CrateStack%d" % era, sl)


# ---------------------------------------------------------------- OarRack: 1.4 m wide x 0.3 m deep, 2.1-2.4 m tall (five oars)
def oar(sl, shaft, blade, grip, x, y, z0, L, tip=None):
	zt = z0 + L - 0.55
	limb(sl[shaft], (x, y, z0), (x, y - 0.02, zt), 0.026, 0.024, 5)
	ball(sl[grip], (x, y, z0 + 0.02), 0.04, 6, 3)
	ring(sl[grip], 0.03, 0.012, z0 + 0.25, 6, x, y)
	bar(sl[blade], (x, y - 0.02, zt), (x, y - 0.03, z0 + L - 0.15), 0.13, 0.03)
	bar(sl[blade], (x, y - 0.03, z0 + L - 0.15), (x, y - 0.03, z0 + L), 0.17, 0.03)
	if tip:
		box(sl[tip], (x, y - 0.03, z0 + L - 0.02), (0.18, 0.034, 0.05))


def oar_rack(era):
	sl = Slots()
	Ls = [2.1, 2.25, 2.3, 2.2, 2.05]
	blade = {1: "Wood", 2: "Paint", 3: "Wood", 4: "Steel", 5: "Wood"}[era]
	for i, (x, L) in enumerate(zip((-0.5, -0.25, 0.0, 0.25, 0.5), Ls)):
		b = blade
		if era == 2:
			b = ("Paint", "Egg2", "Trim", "Egg2", "Paint")[i]
		oar(sl, "Bark" if era in (1, 3) else {2: "Paint", 4: "Steel", 5: "Marble"}[era], b, A[era] if era != 3 else "Rope", x, 0.0, 0.1, L,
			{3: "Iron", 4: "Goo", 5: "Gold"}.get(era))
	# the frame: a base board, two posts, a front and a back rail the oars stand between
	fr = P[era]
	if era == 1:
		box(sl["Wood"], (0, 0, 0.05), (1.5, 0.3, 0.1))
		for sx in (-1, 1):
			limb(sl["Wood"], (sx * 0.72, 0, 0.1), (sx * 0.72, 0, 1.25), 0.055, 0.05, 6)
			for sy in (-1, 1):
				limb(sl["Wood"], (sx * 0.72, 0, 1.0), (sx * 0.72, sy * 0.1, 1.3), 0.025, 0.022, 4)
		for sy in (-1, 1):
			limb(sl["Wood"], (-0.8, sy * 0.1, 1.15), (0.8, sy * 0.1, 1.15), 0.035, 0.035, 6)
	elif era == 2:
		box(sl["Paint"], (0, 0, 0.05), (1.5, 0.3, 0.1))
		box(sl["Trim"], (0, 0.152, 0.05), (1.5, 0.012, 0.05))
		for sx in (-1, 1):
			cbox(sl["Paint"], (sx * 0.72, 0, 0.7), (0.08, 0.1, 1.2), 0.012)
			ball(sl["Trim"], (sx * 0.72, 0, 1.35), 0.05, 8, 4)
		for sy in (-1, 1):
			box(sl["Paint"], (0, sy * 0.1, 1.15), (1.5, 0.04, 0.08))
		box(sl["Trim"], (0, 0.125, 1.15), (1.5, 0.012, 0.03))
	elif era == 3:
		cbox(sl["Stone"], (0, 0, 0.06), (1.5, 0.34, 0.12), 0.02)
		for sx in (-1, 1):
			limb(sl["Iron"], (sx * 0.72, 0, 0.12), (sx * 0.72, 0, 1.3), 0.03, 0.026, 6)
			ball(sl["Iron"], (sx * 0.72, 0, 1.34), 0.045, 6, 3)
			bar(sl["Iron"], (sx * 0.72, -0.2, 0.12), (sx * 0.72, 0, 0.7), 0.04, 0.04)
			bar(sl["Iron"], (sx * 0.72, 0.2, 0.12), (sx * 0.72, 0, 0.7), 0.04, 0.04)
		for sy in (-1, 1):
			box(sl["Iron"], (0, sy * 0.1, 1.15), (1.5, 0.03, 0.05))
			for x in (-0.37, 0.12, 0.37):
				G.stud(sl["Iron"], (x, sy * 0.115, 1.15), (0, sy, 0), 0.016)
	elif era == 4:
		cbox(sl["Steel"], (0, 0, 0.05), (1.5, 0.34, 0.1), 0.015)
		box(sl["Goo"], (0, 0.172, 0.05), (1.3, 0.012, 0.03))
		for sx in (-1, 1):
			cbox(sl["Steel"], (sx * 0.72, 0, 0.7), (0.07, 0.07, 1.2), 0.015)
			for sy in (-1, 1):
				bar(sl["Steel"], (sx * 0.72, sy * 0.15, 0.1), (sx * 0.72, 0, 0.5), 0.04, 0.04)
			ball(sl["Brass"], (sx * 0.72, 0, 1.33), 0.045, 6, 3)
		for sy in (-1, 1):
			box(sl["Steel"], (0, sy * 0.1, 1.15), (1.5, 0.03, 0.06))
		limb(sl["Brass"], (-0.74, 0.12, 1.15), (0.74, 0.12, 1.15), 0.016, 0.016, 5)
	else:
		cbox(sl["Marble"], (0, 0, 0.07), (1.6, 0.36, 0.14), 0.02)
		box(sl["Gold"], (0, 0.182, 0.07), (1.5, 0.012, 0.04))
		for sx in (-1, 1):
			lat(sl["Marble"], [(0.0, 0.14), (0.1, 0.14), (0.07, 0.2), (0.065, 1.28), (0.09, 1.34), (0.0, 1.34)], 8, sx * 0.76, 0)
			ring(sl["Gold"], 0.075, 0.016, 1.3, 8, sx * 0.76)
			ball(sl["Gold"], (sx * 0.76, 0, 1.4), 0.05, 6, 3)
		for sy in (-1, 1):
			box(sl["Marble"], (0, sy * 0.1, 1.15), (1.5, 0.035, 0.07))
			box(sl["Gold"], (0, sy * 0.1 + sy * 0.019, 1.15), (1.5, 0.006, 0.025))
	return fin("OarRack%d" % era, sl)


# ---------------------------------------------------------------- BoatRepair: an upturned rowing boat 3.6 m x 1.3 m on two trestles, 1.2-1.5 m high
HULL = {1: "Wood", 2: "Egg2", 3: "Wood", 4: "Steel", 5: "Marble"}
TRES = {1: "Wood", 2: "Paint", 3: "Iron", 4: "Steel", 5: "Marble"}


def hull(m, zb, d, ts, ws, flat_stern=False, n=7, W=0.65):
	secs = []
	for t, s in zip(ts, ws):
		sheer = 0.25 * (max(0.0, abs(t) - 0.8)) ** 2
		z0 = zb + sheer
		secs.append([(t, W * s * math.cos(PI * k / n), z0 + d * s * math.sin(PI * k / n)) for k in range(n + 1)])
	G.sweep(m, secs)


def boat_repair(era):
	sl = Slots()
	zb, d = 0.63, 0.55
	ts = [-1.8, -1.6, -1.0, -0.3, 0.3, 1.0, 1.6, 1.8]
	ws = [0.05, 0.5, 0.88, 1.0, 1.0, 0.88, 0.5, 0.05]
	if era in (2, 4):  # a flat transom stern
		ts[-1], ws[-1] = 1.8, 0.7
		ws[-2] = 0.85
	if era == 4:
		ws = [min(1.0, w * 1.0 + 0.1) if 0 < i < 7 else w for i, w in enumerate(ws)]
	hull(sl[HULL[era]], zb, d, ts, ws)
	band = A[era]
	bandslot = "Rope" if era == 1 else band
	for x in (-0.7, 0.0, 0.7):  # lashings, stripes or ribs over the hull
		n = 8
		out = [(0.65 * 1.04 * math.cos(PI * k / n), zb + d * 1.07 * math.sin(PI * k / n)) for k in range(n + 1)]
		inn = [(0.65 * 0.98 * math.cos(PI * k / n), zb + d * 0.97 * math.sin(PI * k / n)) for k in range(n, -1, -1)]
		ext_x(sl[bandslot], out + inn, x - 0.05, x + 0.05)
	kl = {1: "Wood", 2: "Trim", 3: "Iron", 4: "Goo", 5: "Gold"}[era]
	ksec = []  # the keel strip follows the hull's crown, sunk 1 cm into it
	for t, s in zip(ts, ws):
		zt = zb + 0.25 * (max(0.0, abs(t) - 0.8)) ** 2 + d * s
		ksec.append([(t, -0.035, zt - 0.01), (t, 0.035, zt - 0.01), (t, 0.035, zt + 0.05), (t, -0.035, zt + 0.05)])
	G.sweep(sl[kl], ksec[1:-1])
	if era == 4:
		for x in (-1.2, -0.6, 0.0, 0.6, 1.2):
			G.stud(sl["Brass"], (x, 0.0, zb + d + 0.06), (0, 0, 1), 0.025)
	if era == 5:
		poly_limb(sl["Gold"], [(-1.6, 0, zb + 0.35), (-1.85, 0, zb + 0.42), (-1.97, 0, zb + 0.58), (-1.88, 0, zb + 0.74)], 0.03, 5)
		ball(sl["Gold"], (-1.88, 0, zb + 0.78), 0.05, 6, 3)
	# two trestles under it
	tr = TRES[era]
	for x in (-0.95, 0.95):
		box(sl[tr], (x, 0, 0.58), (0.12, 1.0, 0.1))
		for sy in (-1, 1):
			bar(sl[tr], (x, sy * 0.45, 0.55), (x + 0.0, sy * 0.62, 0.0), 0.09, 0.08)
		bar(sl[tr], (x, -0.55, 0.25), (x, 0.55, 0.25), 0.07, 0.05)
		if era == 3:
			for sy in (-1, 1):
				cbox(sl["Stone"], (x, sy * 0.62, 0.04), (0.2, 0.2, 0.08), 0.015)
		if era == 5:
			box(sl["Gold"], (x, 0, 0.64), (0.14, 1.04, 0.025))
	# a paint pot with its paint, and a mallet lying on the floor
	pot = {1: "Clay", 2: "Trim", 3: "Iron", 4: "Brass", 5: "Gold"}[era]
	shell(sl[pot], [(0.0, 0.0), (0.12, 0.0), (0.13, 0.2)], [(0.115, 0.2), (0.105, 0.02), (0.0, 0.02)], 8, 1.4, 0.8)
	lat(sl["Red" if era != 4 else "Goo"], [(0.0, 0.17), (0.115, 0.17), (0.115, 0.185), (0.0, 0.185)], 8, 1.4, 0.8)
	G.arch_band(sl[pot], 1.4, 0.2, 0.12, 0.13, 0.79, 0.81, 0.0, PI, 6)
	limb(sl["Bark"], (-1.3, 0.75, 0.04), (-1.3, 1.1, 0.04), 0.02, 0.02, 5)
	limb(sl["Bark" if era < 4 else "Iron"], (-1.38, 1.1, 0.06), (-1.22, 1.1, 0.06), 0.045, 0.045, 6)
	return fin("BoatRepair%d" % era, sl)


# ---------------------------------------------------------------- Bollard: 0.6 m wide, 0.6-0.8 m high, a rope coiled round it
def bollard(era):
	sl = Slots()
	if era == 1:
		lat(sl["Wood"], [(0.0, 0.0), (0.17, 0.0), (0.16, 0.7), (0.12, 0.76), (0.0, 0.76)], 8, 0, 0)
		rope_coil(sl, 0, 0, 0.12, 0.19, 4)
		ring(sl["Rope"], 0.15, 0.02, 0.62, 8)
		poly_limb(sl["Rope"], [(0.19, 0.0, 0.14), (0.3, 0.1, 0.03), (0.2, 0.28, 0.025), (0.0, 0.3, 0.02)], 0.03, 4)
	elif era == 2:
		lat(sl["Paint"], [(0.0, 0.0), (0.2, 0.0), (0.18, 0.06), (0.14, 0.5), (0.18, 0.6), (0.18, 0.7), (0.12, 0.74), (0.0, 0.74)], 10, 0, 0)
		ring(sl["Trim"], 0.185, 0.025, 0.6, 10)
		ring(sl["Trim"], 0.2, 0.025, 0.04, 10)
		rope_coil(sl, 0, 0, 0.14, 0.165, 3)
		poly_limb(sl["Rope"], [(0.165, 0.0, 0.16), (0.3, 0.1, 0.03), (0.28, 0.24, 0.025)], 0.03, 4)
	elif era == 3:
		cbox(sl["Stone"], (0, 0, 0.05), (0.56, 0.56, 0.1), 0.02)
		lat(sl["Iron"], [(0.0, 0.1), (0.24, 0.1), (0.2, 0.18), (0.12, 0.24), (0.11, 0.5), (0.21, 0.6), (0.23, 0.7), (0.16, 0.74), (0.0, 0.74)], 10, 0, 0)
		for a in range(4):
			G.stud(sl["Iron"], (0.22 * math.cos(a * PI / 2 + 0.78), 0.22 * math.sin(a * PI / 2 + 0.78), 0.12), (0, 0, 1), 0.025)
		rope_coil(sl, 0, 0, 0.3, 0.14, 3)
		poly_limb(sl["Rope"], [(0.14, 0.0, 0.32), (0.3, 0.1, 0.11), (0.28, 0.24, 0.105)], 0.03, 4)
	elif era == 4:
		lat(sl["Steel"], [(0.0, 0.0), (0.28, 0.0), (0.28, 0.08), (0.16, 0.14), (0.15, 0.55), (0.2, 0.62), (0.0, 0.62)], 12, 0, 0)
		ring(sl["Goo"], 0.155, 0.02, 0.3, 12)
		lat(sl["Brass"], [(0.0, 0.62), (0.22, 0.62), (0.2, 0.7), (0.1, 0.74), (0.0, 0.74)], 12, 0, 0)
		ring(sl["Brass"], 0.28, 0.02, 0.08, 12)
		for a in range(6):
			G.stud(sl["Brass"], (0.24 * math.cos(a * TAU / 6), 0.24 * math.sin(a * TAU / 6), 0.08), (0, 0, 1), 0.02)
		rope_coil(sl, 0, 0, 0.36, 0.17, 3)
		poly_limb(sl["Rope"], [(0.17, 0.0, 0.38), (0.3, 0.1, 0.03), (0.2, 0.28, 0.025)], 0.03, 4)
	else:
		lat(sl["Marble"], [(0.0, 0.0), (0.26, 0.0), (0.26, 0.08), (0.17, 0.14), (0.14, 0.5), (0.19, 0.6), (0.0, 0.6)], 12, 0, 0)
		ring(sl["Gold"], 0.26, 0.022, 0.06, 12)
		lat(sl["Gold"], [(0.0, 0.6), (0.2, 0.6), (0.18, 0.68), (0.1, 0.74), (0.0, 0.78)], 12, 0, 0)
		ring(sl["Gold"], 0.145, 0.02, 0.5, 12)
		rope_coil(sl, 0, 0, 0.18, 0.165, 3)
		hoop(sl["Gold"], 0.0, 0.2, 0.3, 0.04, 0.06, 0.02, 8)
		poly_limb(sl["Rope"], [(0.165, 0.0, 0.2), (0.3, 0.1, 0.03), (0.22, 0.26, 0.025)], 0.03, 4)
	return fin("Bollard%d" % era, sl)


# ---------------------------------------------------------------- TrapStack: 1.2 m wide, 0.9-1.3 m high (four traps and a buoy)
def trap(sl, fr, mesh, x, y, z0, sx, sy, sz, round_top=False, th=0.03):
	if round_top:
		for xe in (-0.5, 0.0, 0.5):
			ex = x + xe * sx
			out = [(sy / 2 * math.cos(PI * k / 8), z0 + sz * math.sin(PI * k / 8)) for k in range(9)]
			inn = [((sy / 2 - th) * math.cos(PI * k / 8), z0 + (sz - th) * math.sin(PI * k / 8)) for k in range(8, -1, -1)]
			ext_x(sl[fr], [(y + a, b) for a, b in out + inn], ex - 0.015, ex + 0.015)
		for a in (30, 90, 150):
			yy, zz = y + sy / 2 * math.cos(math.radians(a)), z0 + sz * math.sin(math.radians(a))
			box(sl[mesh], (x, yy, zz), (sx, 0.018, 0.018))
		for sgn in (-1, 1):
			box(sl[fr], (x, y + sgn * sy / 2, z0 + 0.015), (sx, 0.03, 0.03))
		return
	for zz in (z0 + th / 2, z0 + sz - th / 2):
		for sgn in (-1, 1):
			box(sl[fr], (x, y + sgn * (sy / 2 - th / 2), zz), (sx, th, th))
			box(sl[fr], (x + sgn * (sx / 2 - th / 2), y, zz), (th, sy - 2 * th, th))
	for sgx in (-1, 1):
		for sgy in (-1, 1):
			box(sl[fr], (x + sgx * (sx / 2 - th / 2), y + sgy * (sy / 2 - th / 2), z0 + sz / 2), (th, th, sz - 2 * th))
	for xx in (-0.25, 0.0, 0.25):
		box(sl[mesh], (x + xx * sx, y + sy / 2 - 0.01, z0 + sz / 2), (0.016, 0.016, sz - th))
		box(sl[mesh], (x + xx * sx, y, z0 + sz - 0.01), (0.016, sy - th, 0.016))


def trap_stack(era):
	sl = Slots()
	fr = {1: "Wood", 2: "Paint", 3: "Iron", 4: "Steel", 5: "Gold"}[era]
	me = {1: "Rope", 2: "Trim", 3: "Iron", 4: "Brass", 5: "Gold"}[era]
	rnd = era in (3, 5)
	pal = "Marble" if era == 5 else "Wood"
	for x in (-0.5, 0.0, 0.5):
		box(sl[pal], (x * 1.1, 0, 0.03), (0.12, 0.62, 0.06))
	for z in (0.03,):
		for y in (-0.25, 0.0, 0.25):
			box(sl[pal], (0, y, 0.075), (1.25, 0.07, 0.03))
	z1, z2, z3 = 0.09, 0.4, 0.71
	sx, sy, sz = 0.58, 0.5, 0.3
	trap(sl, fr, me, -0.3, 0, z1, sx, sy, sz, rnd)
	trap(sl, fr, me, 0.3, 0, z1, sx, sy, sz, rnd)
	trap(sl, fr, me, 0.0, 0.0, z2, sx, sy, sz, rnd)
	trap(sl, fr, me, -0.1, 0.0, z3, sx, sy, sz, rnd)
	if era == 4:
		for x in (-0.3, 0.3):
			box(sl["Goo"], (x, 0.262, z1 + 0.15), (0.3, 0.012, 0.04))
	if era == 2:
		for x in (-0.3, 0.3):
			box(sl["Trim"], (x, 0.26, z1 + 0.15), (0.08, 0.012, 0.2))
	by = BUOY[era]
	top = z3 + sz if not rnd else z3 + sz
	ball(sl[by], (-0.1, 0.0, top + 0.1), 0.13, 8, 4)  # sits on the top trap
	if era == 2:
		ring(sl["White"], 0.13, 0.02, top + 0.1, 8, -0.1, 0.0)
	poly_limb(sl["Rope"], [(-0.1, 0.0, top + 0.05), (0.08, 0.26, z3 + 0.2), (0.15, 0.27, z2 + 0.1), (0.3, 0.29, z1 + 0.1)], 0.016, 4)
	return fin("TrapStack%d" % era, sl)


# ---------------------------------------------------------------- DockLamp: a quay lantern post, 2.7-3.1 m tall
def dock_lamp(era):
	sl = Slots()
	if era == 1:
		cbox(sl["Wood"], (0, 0, 0.06), (0.4, 0.4, 0.12), 0.02)
		limb(sl["Wood"], (0, 0, 0.1), (0, 0, 2.5), 0.09, 0.07, 6)
		bar(sl["Wood"], (0, 0, 2.05), (0.3, 0, 2.5), 0.06, 0.06)
		bar(sl["Wood"], (0, 0, 2.5), (0.38, 0, 2.5), 0.06, 0.06)
		ring(sl["Rope"], 0.085, 0.016, 2.0, 6)
		limb(sl["Iron"], (0.38, 0, 2.5), (0.38, 0, 2.38), 0.012, 0.012, 4)
		lantern(sl, "Iron", "Glass", 0.38, 0, 2.28, 0.2, 0.34, "Iron", pane=False)
	elif era == 2:
		cbox(sl["Paint"], (0, 0, 0.1), (0.36, 0.36, 0.2), 0.02)
		box(sl["Trim"], (0, 0, 0.21), (0.4, 0.4, 0.03))
		lat(sl["Paint"], [(0.0, 0.22), (0.09, 0.22), (0.07, 2.6), (0.0, 2.6)], 4, 0, 0, phase=PI / 4)
		ring(sl["Trim"], 0.075, 0.02, 2.5, 4)
		ball(sl["Trim"], (0, 0, 2.65), 0.05, 6, 3)
		lantern(sl, "Trim", "Glass", 0, 0, 2.6, 0.26, 0.28, "Trim")
		for sx in (-1, 1):
			bar(sl["Paint"], (sx * 0.08, 0, 0.3), (sx * 0.2, 0, 0.7), 0.05, 0.04)
	elif era == 3:
		cbox(sl["Stone"], (0, 0, 0.1), (0.4, 0.4, 0.2), 0.02)
		lat(sl["Iron"], [(0.0, 0.2), (0.14, 0.2), (0.1, 0.32), (0.05, 0.6), (0.04, 2.5), (0.07, 2.56), (0.0, 2.56)], 8, 0, 0)
		for z in (0.5, 1.6, 2.4):
			ring(sl["Iron"], 0.05, 0.015, z, 8)
		G.arch_band(sl["Iron"], 0.18, 2.35, 0.17, 0.19, -0.012, 0.012, 0.0, PI, 8)
		bar(sl["Iron"], (0.0, 0, 2.52), (0.36, 0, 2.52), 0.025, 0.025)
		limb(sl["Iron"], (0.36, 0, 2.52), (0.36, 0, 2.42), 0.01, 0.01, 4)
		lantern(sl, "Iron", "Glass", 0.36, 0, 2.3, 0.22, 0.36, "Iron")
	elif era == 4:
		lat(sl["Steel"], [(0.0, 0.0), (0.2, 0.0), (0.2, 0.06), (0.1, 0.12), (0.06, 0.3), (0.05, 2.5), (0.0, 2.5)], 8, 0, 0)
		for z in (0.5, 1.5):
			box(sl["Goo"], (0, 0.052, z + 0.3), (0.025, 0.01, 0.5))
		ring(sl["Brass"], 0.06, 0.018, 2.4, 8)
		bar(sl["Steel"], (0, 0, 2.55), (0.3, 0, 2.7), 0.05, 0.05)
		lat(sl["Glass"], [(0.0, 2.55), (0.13, 2.57), (0.14, 2.75), (0.12, 2.8), (0.0, 2.8)], 10, 0.3, 0)
		ball(sl["Glow"], (0.3, 0, 2.68), 0.08, 8, 4)
		ring(sl["Goo"], 0.135, 0.015, 2.67, 10, 0.3)
		lat(sl["Copper"], [(0.0, 2.8), (0.16, 2.8), (0.09, 2.88), (0.0, 2.92)], 10, 0.3, 0)
	else:
		cbox(sl["Marble"], (0, 0, 0.1), (0.44, 0.44, 0.2), 0.02)
		box(sl["Gold"], (0, 0, 0.21), (0.48, 0.48, 0.03))
		lat(sl["Marble"], [(0.0, 0.22), (0.14, 0.22), (0.1, 0.3), (0.085, 2.45), (0.11, 2.52), (0.0, 2.52)], 10, 0, 0)
		for z in (0.3, 2.4):
			ring(sl["Gold"], 0.1, 0.02, z, 10)
		lat(sl["Gold"], [(0.0, 2.52), (0.17, 2.52), (0.17, 2.58), (0.0, 2.62)], 10, 0, 0)
		ball(sl["Glow"], (0, 0, 2.78), 0.14, 10, 5)
		G.arch_band(sl["Gold"], 0, 2.78, 0.145, 0.165, -0.012, 0.012, 0.0, PI, 8)
		hoop(sl["Gold"], 0, 0, 2.78, 0.145, 0.165, 0.024, 10, "x")
		lat(sl["Gold"], [(0.0, 2.92), (0.1, 2.92), (0.05, 3.0), (0.0, 3.06)], 8, 0, 0)
	return fin("DockLamp%d" % era, sl)


# ---------------------------------------------------------------- Workbench: top 0.95 m, 2.0 x 0.8 m, nothing above 1.1 m
def workbench(era):
	sl = Slots()
	TOP = {1: "Wood", 2: "Paint", 3: "Wood", 4: "Steel", 5: "Marble"}[era]
	cbox(sl[TOP], (0, 0, 0.92), (2.0, 0.8, 0.06), 0.012)
	if era == 1:
		for sx in (-1, 1):
			for sy in (-1, 1):
				limb(sl["Wood"], (sx * 0.9, sy * 0.3, 0.0), (sx * 0.9, sy * 0.3, 0.9), 0.06, 0.055, 6)
			box(sl["Wood"], (sx * 0.9, 0, 0.3), (0.06, 0.6, 0.06))
		box(sl["Wood"], (0, -0.3, 0.3), (1.8, 0.06, 0.06))
		for sy in (-1, 1):
			ring(sl["Rope"], 0.06, 0.012, 0.8, 6, 0.9, sy * 0.3)
	elif era == 2:
		cbox(sl["Paint"], (-0.5, 0, 0.45), (0.85, 0.7, 0.86), 0.02)
		for z in (0.25, 0.65):
			box(sl["Trim"], (-0.5, 0.356, z), (0.7, 0.012, 0.3))
			box(sl["Brass"], (-0.5, 0.366, z), (0.16, 0.02, 0.03))
		for sx in (0.7, 0.95):
			for sy in (-1, 1):
				cbox(sl["Paint"], (sx, sy * 0.3, 0.45), (0.07, 0.07, 0.9), 0.01)
		box(sl["Paint"], (0.82, 0, 0.3), (0.05, 0.6, 0.04))
	elif era == 3:
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(sl["Iron"], (sx * 0.9, sy * 0.32, 0.45), (0.08, 0.08, 0.9), 0.01)
				cbox(sl["Stone"], (sx * 0.9, sy * 0.32, 0.03), (0.16, 0.16, 0.06), 0.01)
			box(sl["Iron"], (sx * 0.9, 0, 0.25), (0.06, 0.6, 0.06))
		for sy in (-1, 1):
			box(sl["Iron"], (0, sy * 0.32, 0.25), (1.8, 0.06, 0.06))
			box(sl["Iron"], (0, sy * 0.405, 0.88), (2.0, 0.02, 0.1))
		box(sl["Stone"], (0, 0, 0.28), (1.8, 0.6, 0.04))
		for x in (-0.8, -0.3, 0.3, 0.8):
			G.stud(sl["Iron"], (x, 0.415, 0.88), (0, 1, 0), 0.02)
	elif era == 4:
		for sx in (-1, 1):
			cbox(sl["Steel"], (sx * 0.9, 0, 0.45), (0.1, 0.74, 0.9), 0.015)
			box(sl["Brass"], (sx * 0.9, 0, 0.02), (0.14, 0.78, 0.04))
		cbox(sl["Steel"], (0, 0.3, 0.3), (1.7, 0.1, 0.5), 0.015)
		box(sl["Steel"], (0, 0, 0.27), (1.8, 0.7, 0.04))
		box(sl["Glow"], (0, 0.37, 0.87), (1.9, 0.012, 0.03))
		box(sl["Goo"], (0, 0.356, 0.45), (1.2, 0.012, 0.03))
		for x in (-0.6, 0.0, 0.6):
			G.stud(sl["Brass"], (x, 0.356, 0.3), (0, 1, 0), 0.025)
	else:
		for sx in (-1, 1):
			lat(sl["Marble"], [(0.0, 0.0), (0.17, 0.0), (0.17, 0.05), (0.1, 0.1), (0.09, 0.84), (0.14, 0.9), (0.0, 0.9)], 8, sx * 0.85, 0)
			for z in (0.06, 0.84):
				ring(sl["Gold"], 0.11, 0.018, z, 8, sx * 0.85)
		box(sl["Marble"], (0, 0, 0.27), (1.7, 0.6, 0.04))
		box(sl["Gold"], (0, 0.406, 0.92), (2.0, 0.012, 0.05))
		box(sl["Gold"], (0, 0, 0.9), (1.9, 0.7, 0.02))
	# the vice at the front-left corner, planks and a mallet
	vs = {1: "Wood", 2: "Iron", 3: "Iron", 4: "Brass", 5: "Gold"}[era]
	box(sl[vs], (-0.82, 0.3, 1.015), (0.14, 0.16, 0.12))
	box(sl[vs], (-0.92, 0.3, 1.03), (0.05, 0.2, 0.14))
	limb(sl[vs], (-0.95, 0.3, 0.995), (-1.1, 0.3, 0.995), 0.016, 0.016, 5)
	limb(sl[vs], (-1.1, 0.2, 0.995), (-1.1, 0.4, 0.995), 0.014, 0.014, 5)
	for i, z in enumerate((0.9775, 1.0025)):
		box(sl["Bark"], (0.3 + 0.04 * i, -0.1 + 0.05 * i, z + 0.0), (1.1, 0.16, 0.022), 0.04 * i)
	if era != 2:
		for z in (0.3, 0.325, 0.35):
			box(sl["Bark"], (0.1, 0.0, z), (1.3, 0.14, 0.022))
	limb(sl["Bark"], (-0.3, -0.25, 0.97), (0.0, -0.25, 0.97), 0.018, 0.018, 5)
	limb(sl["Bark" if era < 4 else "Iron"], (-0.34, -0.33, 0.985), (-0.34, -0.17, 0.985), 0.04, 0.04, 6)
	return fin("Workbench%d" % era, sl)


KINDS = (("BaitShed", bait_shed), ("NetDryRack", net_rack), ("FishCounter", fish_counter), ("CrateStack", crate_stack),
	("OarRack", oar_rack), ("BoatRepair", boat_repair), ("Bollard", bollard), ("TrapStack", trap_stack), ("DockLamp", dock_lamp),
	("Workbench", workbench))
PIECES = []
for _n, _f in KINDS:
	PIECES += [("%s%d" % (_n, e), (lambda f=_f, e=e: f(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("DOCK_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]

# the real-size band of each kind's overall height (m): a size outside it is printed OUT
BAND = {"BaitShed": (3.4, 4.2), "NetDryRack": (2.3, 2.6), "FishCounter": (0.95, 1.5), "CrateStack": (1.2, 1.5), "OarRack": (2.1, 2.4),
	"BoatRepair": (1.2, 1.5), "Bollard": (0.6, 0.8), "TrapStack": (0.9, 1.3), "DockLamp": (2.7, 3.1), "Workbench": (0.95, 1.1)}


def report():
	import json
	with open(G.OUT + "pieces.json") as fh:
		rep = json.load(fh)
	lines, bad = [], 0
	for name, v in sorted(rep.items()):
		kind = name[:-1]
		if kind not in BAND:
			continue
		lo, hi = [1e9] * 3, [-1e9] * 3
		for o in v["objects"].values():
			for i in range(3):
				lo[i] = min(lo[i], o["centre_studs_xyz"][i] - o["size_studs_xyz"][i] / 2)
				hi[i] = max(hi[i], o["centre_studs_xyz"][i] + o["size_studs_xyz"][i] / 2)
		h = (hi[1] - lo[1]) / S
		ok = BAND[kind][0] - 0.02 <= h <= BAND[kind][1] + 0.02
		bad += not ok
		print("[dock] %s: %d triangles, size m (x, y up, z) = %.2f x %.2f x %.2f, foot y %.3f, height %s %s, slots %s" % (name, v["triangles"],
			(hi[0] - lo[0]) / S, h, (hi[2] - lo[2]) / S, lo[1] / S, "ok" if ok else "OUT", BAND[kind], ",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	with open(G.OUT + "dock_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")
	print("[dock] heights out of band:", bad)


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (-1, 0, 0.2), "right": (1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True)
	report()
