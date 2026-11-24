# The village WATER TOWER, one closed body per era (the owner's approved sheet docs/areas/village-v2/watertower-ref-sheet.jpg):
# WaterTower1 .. WaterTower5, worn as `WaterTower{era}` (one mesh a material slot `WaterTower{era}_{Slot}`, painted by slot name from
# BreedingStages PAINT; the pivot is the FRONT-CENTRE of the footprint on the ground, the front on Blender +Y = Roblox -Z, as the
# landmarks' and the cottages').
# Same structure as the old buildings (the owner, 2026-11-24): everything is made by tools/blender/landmark_bodies.py's own builders,
# imported, not copied: Face (a piece on its own face, turned and put in the tower's frame), lbox / pblock / courses (blocks and
# stone), ring_blocks (round courses of the tower, era 3), straw_prof + STRAW (the era-1 straw's section, turned round the cap),
# pipe3 + collar (the copper run, items 24), cl_column + cl_entablature + cl_balustrade (era 5's marble), ring (the door knocker),
# RANK_FACE (timbers by rank, item 25: legs the main, ties and rails behind them, braces the thinnest and set back). Their slots are
# the landmarks' (Stone Wall Lower Beam Board Roof Frame Glass Shutters Chimney Cap Gold Iron); at the end each one is merged into the
# BreedingStages PAINT name the game paints it with (MAP below): Wood, Straw, Paint, Stone, Bark, Glow, Iron, Tiles, Egg2, Copper, Goo,
# Glass, Steel, Brass, Marble, Gold. Egg2 is the BLUE of eras 2 and 5 (trim, cap, banner): the game gives it a deep blue per era.
# Eras: 1 a barrel tank (staves, iron hoops) on four timber legs with cross braces, a thatch cap; 2 the same, white boards, blue
# frame and cap; 3 a round stone tower with a plank door and a red tiled cone, the barrel on its timber deck; 4 a riveted iron tank on
# iron legs with copper pipes, two brass gauges and a green-goo porthole; 5 white marble columns, gold bands, a blue ribbed dome and a
# banner. EVERY era: a ladder up the left side to the walkway, and on the right a copper (era 5 gold) pipe from the tank down to a
# tap over a stone basin at the foot. The farmer, the bushes of the sheet and the water of the tap are NOT part of the body.
# REAL SIZE (metres; a player is 1.75 m = 5 studs, 1 m = 2.86 studs; the owner's brief, not measured from the sheet). Studs below:
#   total height 13 m (37.2) to the top of the cap or dome; the tank 4.3 m across (R 6.1, 12.2 studs; the staves bulge 0.2 each
#   way) and 4.0 m tall (11.4), its floor on the deck at 8.0 m (22.9); the deck 5.5 m square (15.8, half 7.9; era 3 a round deck of
#   the same size) 0.25 m thick, the walkway between tank and rail 1.5 studs (0.5 m), the rail 1.0 m (2.86) high; the legs 0.6 m
#   (1.7) square, leaning in from a 5.0 m (14.3) footprint at the ground to 3.5 m (10) apart at the top, on stone pads 1.0 m (2.8)
#   square; era 3: the tower 5.0 m (14.3) across at the foot, 4.2 m at the top, 7.7 m (22.2) high, the door 1.4 m (4) wide and 2.4 m
#   (6.95) high with a stone arch round it; era 5: columns 0.7 m (2.0) round, 3.85 m (11.0) apart, 7.3 m high;
#   the ladder 0.45 m between its rails (1.3), rungs 0.3 m (0.86) apart, rails to 1.0 m (2.9) over the deck; the copper pipe 0.21 m
#   thick (r 0.3, thicker than the 0.15 m the brief gives: a pipe that thin does not show at the game's camera); the basin 1.22 m
#   (3.5) square and 0.7 m (2.0) high, its tap's spout 1.2 m (3.4) up; the pipe's drop is outside the deck's edge, on brackets.
# Run: tools/blender/village_watertower.ps1 (WATERTOWER_ONLY=WaterTower1,WaterTower3 builds only those).
# Out: art/models/granary/blender/ (+ watertower_rows.txt: the Config.LibraryKit rows).
import json
import math
import os
import sys

# (importing the landmarks' module builds nothing when no body is asked for: it only defines its builders)
os.environ["LANDMARK_BODIES"] = "NONE"
os.environ["LANDMARK_AUDIT"] = "1"
sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
import landmark_bodies as L  # noqa: E402
from granary_pieces import M  # noqa: E402
from landmark_bodies import (RANK_FACE, Face, cl_balustrade, cl_column, cl_entablature, collar, courses, lbox, pblock,  # noqa: E402
	pipe3, ring, ring_blocks, straw_prof)

PI = math.pi
S = 2.86
R = 6.1  # the tank's mean radius (4.3 m wide)
ZD, ZT, ZTOP = 22.9, 34.3, 37.2  # the walkway (8 m), the tank's top, the cap's top (13 m)
HD = 7.9  # half the deck (5.5 m)
RP = 7.55  # the rail's plane
YF = 7.15  # the footprint's front: the pivot, from the tower's centre
LB, LT, LZ0, LZ1, LH = 5.65, 4.9, 0.9, 22.0, 1.0  # a leg's axis at the foot and at the top, its ends, its half width
RAIL_H = ZD + 2.9
PR = 0.3  # the pipe's radius
PX = -5.2  # the pipe's drop: on the viewer's right
LX = 5.4  # the ladder's middle: on the viewer's left
ZB, SP = 4.6, 2.0  # the tap's height and how far its spout reaches out
BRANCH = 2 * LH * RANK_FACE["brace"]  # a brace's depth (the leg is 2.0)
RUNG = 0.86

FIELDS = L.K_FIELDS + ("Goo", "BayGlass", "Copper", "Steel")
# the landmarks' slot -> the BreedingStages PAINT name the game paints it with, an era each
MAP = {
	1: dict(Stone="Stone", Wall="Wood", Lower="Wood", Beam="Wood", Board="Wood", Roof="Straw", Frame="Iron", Glass="Glow",
		Shutters="Bark", Chimney="Stone", Cap="Iron", Gold="Gold", Iron="Iron", Copper="Copper"),
	2: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Egg2", Board="Egg2", Roof="Egg2", Frame="Egg2", Glass="Glow",
		Shutters="Bark", Chimney="Stone", Cap="Gold", Gold="Gold", Iron="Iron", Copper="Copper"),
	3: dict(Stone="Stone", Wall="Stone", Lower="Wood", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Iron", Glass="Glow",
		Shutters="Bark", Chimney="Stone", Cap="Iron", Gold="Gold", Iron="Iron", Copper="Copper"),
	4: dict(Stone="Stone", Wall="Iron", Lower="Iron", Beam="Iron", Board="Iron", Roof="Steel", Frame="Iron", Glass="Glow",
		Shutters="Bark", Chimney="Marble", Cap="Brass", Gold="Brass", Iron="Iron", Copper="Copper", Goo="Goo", BayGlass="Glass",
		Steel="Steel"),
	5: dict(Stone="Marble", Wall="Marble", Lower="Marble", Beam="Marble", Board="Marble", Roof="Egg2", Frame="Gold", Glass="Glow",
		Shutters="Bark", Chimney="Marble", Cap="Gold", Gold="Gold", Iron="Iron", Copper="Gold"),
}
PAL = dict(Wood=(0.62, 0.36, 0.16), Straw=(0.92, 0.78, 0.32), Paint=(0.95, 0.94, 0.9), Egg2=(0.2, 0.36, 0.78),
	Stone=(0.62, 0.6, 0.56), Tiles=(0.75, 0.28, 0.22), Iron=(0.22, 0.24, 0.28), Steel=(0.52, 0.5, 0.48),
	Brass=(0.8, 0.62, 0.27), Copper=(0.77, 0.44, 0.26), Gold=(0.9, 0.68, 0.2), Goo=(0.35, 0.9, 0.5),
	Glass=(0.75, 0.9, 0.95), Glow=(1.0, 0.8, 0.45), Bark=(0.55, 0.36, 0.2), Marble=(0.97, 0.96, 0.93))


def mk():
	return {k: M() for k in FIELDS}


def leg(sx, sy, z):
	# a leg's axis at height z (it leans in from the foot to the top, on both axes)
	a = LB + (LT - LB) * (z - LZ0) / (LZ1 - LZ0)
	return (sx * a, sy * a, z)


def leg_face(z):
	# the front legs' front face (y) at height z
	return leg(1, 1, z)[1] + LH


def rtow(z):
	# era 3: the tower's outer radius at height z (5.0 m at the foot, 4.2 m at the top)
	return 7.15 - 1.15 * z / 22.2


def nail(m, p, d, r=0.16):
	# a 4-sided rivet head (6 triangles, closed) at p, standing out along the horizontal unit d (the standard's G.stud is 20: a
	# tank's rows of heads would not fit the budget with it)
	dx, dy = d
	ux, uy = -dy, dx
	i = m.add([(p[0] + ux * a * r, p[1] + uy * a * r, p[2] + b * r) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] +
		[(p[0] + dx * r * 0.9, p[1] + dy * r * 0.9, p[2])])
	for k in range(4):
		m.f.append((i + k, i + (k + 1) % 4, i + 4))
	m.f.append((i + 3, i + 2, i + 1, i))


# ---------------------------------------------------------------- the barrel (eras 1 to 3)
def lin_r(z):
	# the staves' outer radius at z: 3 sections, swelling 0.2 each way in the middle
	zm = (ZD + ZT) / 2
	if z <= zm:
		return R - 0.2 + 0.4 * (z - ZD) / (zm - ZD)
	return R + 0.2 - 0.4 * (z - zm) / (ZT - zm)


def barrel(t, slot, n=24):
	da = 2 * PI / n
	ha = 0.45 * da
	zs = (ZD, (ZD + ZT) / 2, ZT)
	for i in range(n):
		a = da * i
		secs = []
		for z in zs:
			ro = lin_r(z)
			ri = ro - 0.7
			secs.append([(ro * math.cos(a - ha), ro * math.sin(a - ha), z), (ro * math.cos(a + ha), ro * math.sin(a + ha), z),
				(ri * math.cos(a + ha), ri * math.sin(a + ha), z), (ri * math.cos(a - ha), ri * math.sin(a - ha), z)])
		G.sweep(t[slot], secs)
	G.lat(t[slot], [(0.0, ZD), (R - 0.9, ZD), (R - 0.9, ZT), (0.0, ZT)], n, 0, 0)  # (the core the gaps between staves show)


def hoop(t, slot, z0, z1, nails=16, sides=24, nslot="Cap"):
	G.lat(t[slot], [(lin_r(z0) - 0.2, z0), (lin_r(z0) + 0.3, z0), (lin_r(z1) + 0.3, z1), (lin_r(z1) - 0.2, z1)], sides, 0, 0, loop=True)
	zc = (z0 + z1) / 2
	rr = lin_r(zc) + 0.28
	for k in range(nails):
		a = 2 * PI * (k + 0.5) / nails
		nail(t[nslot], (rr * math.cos(a), rr * math.sin(a), zc), (math.cos(a), math.sin(a)), 0.16)


def straw_cone(m, tiers, sides=32):
	# era 1's straw: the shared section of the landmarks' straw (straw_prof, STRAW: a fringe of tufts every other one hanging
	# lower, the face swelling, the thickness under it) turned round the tank, a tier tucked under the next
	tip, prof = straw_prof(False)
	hg = 0.32 * 2.3 / L.STRAW["scale"]
	for r0, y0, r1, y1 in tiers:
		rows = []
		for t, out, rise in prof:
			z = y0 + (y1 - y0) * t + rise
			if (t, out, rise) == tip:
				z -= hg
			rows.append((r0 + (r1 - r0) * t + out, z, hg if (t, out, rise) == tip else 0.0))
		G.lat(m, rows, sides, 0, 0, loop=True)


def cone_courses(m, pts, lip, drop, zig, sides=24):
	# a tower's cap (not tiles: item 27): courses of a cone, each foot a lip proud of the course below, a scalloped fringe
	prof = [(0.0, pts[0][1] - drop)]
	for k in range(len(pts) - 1):
		(r0, z0), (r1, z1) = pts[k], pts[k + 1]
		prof.append((r0 + lip, z0 - drop, zig))
		prof.append((r1, z1))
	G.lat(m, prof, sides, 0, 0)


def cap(t, era):
	if era == 1:
		G.lat(t["Roof"], [(0.0, 33.0), (7.1, 33.0), (7.1, 33.25), (0.0, 33.25)], 24, 0, 0)
		straw_cone(t["Roof"], [(7.2, 33.3, 5.6, 35.0), (5.9, 34.8, 3.7, 36.2), (4.0, 36.0, 1.0, 37.0)])
		G.lat(t["Roof"], [(1.2, 36.6), (0.7, 37.0), (0.0, 37.2)], 8, 0, 0, cap_bottom=True)
	else:
		cone_courses(t["Roof"], [(7.3, 33.5), (6.3, 34.3), (5.1, 35.1), (3.8, 35.8), (2.3, 36.4), (0.0, 37.0)], 0.3, 0.25, 0.25)
		G.lat(t["Roof"], [(0.55, 36.8), (0.3, 37.0), (0.0, 37.22)], 8, 0, 0, cap_bottom=True)


# ---------------------------------------------------------------- the frame under the tank
def feet(t):
	for sx in (-1, 1):
		for sy in (-1, 1):
			lbox(t["Stone"], sx * LB - 1.5, sx * LB + 1.5, 0.0, 0.9, sy * LB - 1.5, sy * LB + 1.5, 0.05)


def legs(t, tiers, rivets=True):
	# four legs the main timbers (1.7 square, leaning in), their foot on a stone pad; on each of the four faces an X of braces
	# (the thinnest, 0.32 of the face deep, set back) per tier, between the legs' axes so their ends are buried in the legs; a
	# rivet on the leg's face across from each brace's end (item 24: on the running timber)
	for sx in (-1, 1):
		for sy in (-1, 1):
			G.bar(t["Beam"], leg(sx, sy, LZ0), leg(sx, sy, LZ1), 2 * LH, 2 * LH)
	for lo, hi in tiers:
		for fa, fb in (((-1, 1), (1, 1)), ((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((-1, -1), (-1, 1))):
			for za, zb in ((lo, hi), (hi, lo)):
				G.bar(t["Beam"], leg(*fa, za), leg(*fb, zb), BRANCH, 0.9)
			for f in (fa, fb):
				for z in (lo, hi):
					c = leg(*f, z)
					dx, dy = (f[0], 0) if fa[0] == fb[0] else (0, f[1])
					face = (c[0] + dx * LH, c[1] + dy * LH, c[2])
					if rivets:
						nail(t["Cap"], face, (dx, dy), 0.17)


def plates4(t, tiers):
	# era 4: a gusset plate over each leg joint, four rivets on it (the plate the proudest of the joint)
	seen = set()
	for lo, hi in tiers:
		for sx in (-1, 1):
			for sy in (-1, 1):
				for z in (lo, hi):
					c = leg(sx, sy, z)
					for dx, dy in ((sx, 0), (0, sy)):
						if (sx, sy, z, dx, dy) in seen:
							continue
						seen.add((sx, sy, z, dx, dy))
						if dx:
							lbox(t["Beam"], c[0] + dx * LH, c[0] + dx * (LH + 0.25), c[2] - 1.15, c[2] + 1.15, c[1] - 1.15, c[1] + 1.15)
						else:
							lbox(t["Beam"], c[0] - 1.15, c[0] + 1.15, c[2] - 1.15, c[2] + 1.15, c[1] + dy * LH, c[1] + dy * (LH + 0.25))
						for a in (-0.75, 0.75):
							for b in (-0.75, 0.75):
								p = (c[0] + dx * (LH + 0.25), c[1] + a, c[2] + b) if dx else (c[0] + a, c[1] + dy * (LH + 0.25), c[2] + b)
								nail(t["Cap"], p, (dx, dy), 0.14)


def deck_frame(t, rank_slot="Beam"):
	# the deck's ties on the legs' tops (the rail rank: 0.8 of the leg's face, set back), knee braces under the overhang, the deck
	for sx in (-1, 1):
		lbox(t[rank_slot], sx * LT - 0.8, sx * LT + 0.8, 21.2, 22.2, -LT, LT)
		lbox(t[rank_slot], -LT, LT, 21.2, 22.2, sx * LT - 0.8, sx * LT + 0.8)
		for sy in (-1, 1):
			a = leg(sx, sy, 19.0)
			G.bar(t[rank_slot], a, (sx * 7.3, sy * LT, 22.45), BRANCH, 0.8)
			G.bar(t[rank_slot], a, (sx * LT, sy * 7.3, 22.45), BRANCH, 0.8)
	lbox(t["Board"], -HD, HD, 22.2, ZD, -HD, HD, 0.06)


def square_rail(t, rail, post, gaps=()):
	# a rail 1.0 m high round the square deck: posts, a mid rail and a top rail, broken where a ladder comes up; the pipe crosses
	# between the two rails
	for ang, ox, oy, gp in ((0, 0, RP, gaps), (PI, 0, -RP, ()), (-PI / 2, RP, 0, ()), (PI / 2, -RP, 0, ())):
		lt = mk()
		segs = [(-RP, RP)]
		for g0, g1 in gp:
			segs = [x for a, b in segs for x in ((a, min(b, g0)), (max(a, g1), b)) if x[1] - x[0] > 0.05]
		for u0, u1 in segs:
			lbox(lt[rail], u0, u1, RAIL_H - 0.35, RAIL_H, -0.17, 0.17)
			lbox(lt[rail], u0, u1, 23.9, 24.2, -0.14, 0.14)
		for u in (-RP, -3.8, 0.0, 3.8, RP):
			if not any(g0 - 0.2 < u < g1 + 0.2 for g0, g1 in gp):
				lbox(lt[post], u - 0.2, u + 0.2, ZD, RAIL_H, -0.2, 0.2)
		Face(ang, ox, oy).put(t, lt)


# ---------------------------------------------------------------- the ladder, the pipe, the basin
def ladder(t, ox, oy, ang, gap, ztop=ZD + 2.9):
	# 0.45 m between the rails (1.3), a rung every 0.3 m (0.86), the rails 1.0 m over the walkway; its back touches the deck's edge
	# (n = 0), brackets run back to what carries it (gap(z) = how far that is)
	lt = mk()
	for s in (-1, 1):
		lbox(lt["Shutters"], s * 0.65 - 0.15, s * 0.65 + 0.15, 0.5, ztop, 0.0, 0.4)
	z = 1.3
	while z < ztop - 0.5:
		lbox(lt["Shutters"], -0.65, 0.65, z - 0.18, z + 0.18, 0.03, 0.37)
		z += RUNG
	for z in (5.0, 10.0, 15.0, 20.0):
		g = gap(z)
		if g > 0.05:
			lbox(lt["Iron"], -0.5, 0.5, z - 0.2, z + 0.2, -g - 0.15, 0.0)
	lbox(lt["Stone"], -1.1, 1.1, 0.0, 0.5, -0.1, 0.8)
	Face(ang, ox, oy).put(t, lt)


def pipe_run(t, pts, supports=(), br_y=lambda z: 0.0, py=0.0):
	# a plumber's run (item 24): from a flange on the tank's body to the tap, straight with square elbows, brass bands, brackets
	pipe3(t["Copper"], pts, PR, 0.9, 8)
	for z in supports:
		collar(t["Gold"], (PX, py, z), (PX, py, z + 1), PR + 0.2, 0.5, 8)
		y0 = br_y(z)
		if py - y0 > 0.3:
			lbox(t["Iron"], PX - 0.2, PX + 0.2, z - 0.2, z + 0.2, y0 - 0.15, py)


def tap(t, py):
	# the spout 1.2 m up over the basin's middle: a brass body, a stem and a handle, a nozzle ring
	collar(t["Gold"], (PX, py + 1.0, ZB), (PX, py + SP, ZB), PR + 0.22, 0.9, 8)
	lbox(t["Gold"], PX - 0.12, PX + 0.12, ZB + 0.2, ZB + 0.7, py + 0.88, py + 1.12)
	lbox(t["Gold"], PX - 0.65, PX + 0.65, ZB + 0.7, ZB + 0.95, py + 0.9, py + 1.1)
	collar(t["Gold"], (PX, py + SP, ZB - 1.0), (PX, py + SP, ZB - 2.0), PR + 0.15, 0.3, 8)


def basin(t, cx, cy):
	# 1.22 m (3.5) square, 0.7 m (2.0) high: a floor, four walls of cut stone 0.7 thick
	lbox(t["Stone"], cx - 1.75, cx + 1.75, 0.0, 0.6, cy - 1.75, cy + 1.75, 0.04)
	for ang, ox, oy, hu in ((0, cx, cy + 1.75, 1.75), (PI, cx, cy - 1.75, 1.75), (-PI / 2, cx + 1.75, cy, 1.05), (PI / 2, cx - 1.75, cy, 1.05)):
		lt = mk()
		courses(lt["Stone"], -hu, hu, 0.6, 2.0, -0.7, 0.0, 2, 1.8, 0.05, pblock)
		Face(ang, ox, oy).put(t, lt)


def standard_run(t, era, ysf, py, extra=(), supp=(8.0, 14.0, 20.0), br_y=None):
	# eras 1, 2, 3 and 5: out of the tank's body through a flange at the walkway, level to the drop outside the deck's edge,
	# plumb down to the tap, out over the basin, the spout down; one thickness all the way
	zp = 25.0
	pts = [(PX, ysf - 0.5, zp), (PX, py, zp)] + list(extra) + [(PX, py, ZB), (PX, py + SP, ZB), (PX, py + SP, ZB - 1.1)]
	pipe_run(t, pts, supp, br_y or (lambda z: leg_face(z)), py)
	collar(t["Gold"], (PX, ysf + 0.05, zp), (PX, py, zp), PR + 0.28, 0.35, 8)
	tap(t, py)
	basin(t, PX, py + SP)


def ysf_of(z, r):
	return math.sqrt(max(r * r - PX * PX, 0.0))


# ---------------------------------------------------------------- eras
def era1or2(era):
	t = mk()
	feet(t)
	legs(t, ((4.0, 19.5),))
	deck_frame(t)
	barrel(t, "Wall" if era == 2 else "Lower")
	hoop(t, "Frame", 23.3, 24.5)
	hoop(t, "Frame", 31.8, 33.0)
	cap(t, era)
	if era == 2:
		square_rail(t, "Wall", "Beam", ((4.1, 6.7),))
	else:
		square_rail(t, "Beam", "Beam", ((4.1, 6.7),))
	ladder(t, LX, HD, 0.0, lambda z: HD - leg_face(z))
	standard_run(t, era, ysf_of(25.0, lin_r(25.0)), HD + PR)
	return t


def era3():
	t = mk()
	# the stone tower: a plinth, a core, courses of cut blocks round it (a plank door and an arch in front)
	G.lat(t["Stone"], [(0.0, 0.0), (7.55, 0.0), (7.55, 0.8), (7.3, 1.0), (0.0, 1.0)], 24, 0, 0)
	G.lat(t["Stone"], [(0.0, 0.0), (rtow(0) - 0.3, 0.0), (rtow(22.2) - 0.3, 22.2), (0.0, 22.2)], 24, 0, 0)
	rows = 10
	h = (22.0 - 1.0) / rows
	for r in range(rows):
		z0, z1 = 1.0 + r * h, 1.0 + (r + 1) * h
		ring_blocks(t["Stone"], 0, 0, z0, z1, rtow((z0 + z1) / 2), 1, 20, r % 2, holes=[(-PI / 2, 0.5, 0.0, 9.0)])
	# the door: boards, ledges, a half-round head, a stone arch (voussoirs) and jambs round it, a ring knocker
	lt = mk()
	for i in range(4):
		lbox(lt["Shutters"], -1.95 + i * 0.975 + 0.03, -1.95 + (i + 1) * 0.975 - 0.03, 0.0, 5.0, 0.0, 0.1)
	G.arch_slab(lt["Shutters"], 0.0, 5.0, 5.0, 1.95, 0.0, 0.1, 10)
	for v in (0.9, 4.0):
		lbox(lt["Iron"], -1.9, 1.9, v, v + 0.26, 0.1, 0.2, 0.03)
	for s in (-1, 1):
		lbox(lt["Stone"], s * 1.95 if s > 0 else -3.6, 3.6 if s > 0 else s * 1.95, 0.0, 5.0, -0.9, 0.45, 0.04)
	for k in range(9):
		a0 = PI * k / 9
		a1 = PI * (k + 1) / 9
		G.arch_band(lt["Stone"], 0.0, 5.0, 1.95, 3.6, -0.9, 0.45, a0 + 0.02, a1 - 0.02, 1)
	ring(lt["Iron"], (1.1, 0.2, 3.0))
	Face(0, 0, 6.98).put(t, lt)
	# the deck: round, on eight corbels out of the wall, each with a knee brace
	G.lat(t["Board"], [(0.0, 22.2), (HD, 22.2), (HD, ZD), (0.0, ZD)], 24, 0, 0)
	for k in range(8):
		a = 2 * PI * k / 8
		c, s = math.cos(a), math.sin(a)
		G.bar(t["Beam"], (5.5 * c, 5.5 * s, 21.55), (7.3 * c, 7.3 * s, 21.55), 0.9, 1.3)
		G.bar(t["Beam"], (6.0 * c, 6.0 * s, 18.6), (7.0 * c, 7.0 * s, 21.1), BRANCH, 0.8)
	barrel(t, "Lower")
	hoop(t, "Frame", 23.3, 24.5)
	hoop(t, "Frame", 31.8, 33.0)
	cap(t, 3)
	# the round rail: sixteen posts (offset so the pipe and the ladder pass between), two rails, none across the ladder
	th_l = 40.0
	pos = [(11.25 + 22.5 * k) for k in range(-8, 8)]
	for th in pos:
		a = math.radians(th)
		lbox(t["Beam"], RP * math.sin(a) - 0.2, RP * math.sin(a) + 0.2, ZD, RAIL_H, RP * math.cos(a) - 0.2, RP * math.cos(a) + 0.2)
	for th0, th1 in zip(pos, pos[1:] + [pos[0] + 360.0]):
		if th0 < th_l < th1 or th0 <= th_l - 7 and th1 >= th_l + 7:
			continue
		a0, a1 = math.radians(th0), math.radians(th1)
		for z, w in ((RAIL_H - 0.18, 0.35), (24.05, 0.3)):
			G.bar(t["Beam"], (RP * math.sin(a0), RP * math.cos(a0), z), (RP * math.sin(a1), RP * math.cos(a1), z), 0.3, w)
	# the ladder on the round deck's left front: its plane touches the rim, brackets back to the tower
	al = math.radians(th_l)
	ladder(t, HD * math.sin(al), HD * math.cos(al), -al, lambda z: HD - rtow(z))
	# the pipe follows the tower's taper: plumb outside the rim to under the deck, then down to the tap
	rim_y = math.sqrt(RP * RP - PX * PX)
	py = math.sqrt(HD * HD - PX * PX) + PR
	pyb = ysf_of(ZB, rtow(ZB)) + 0.9
	zp = 25.0
	pts = [(PX, ysf_of(zp, lin_r(zp)) - 0.5, zp), (PX, py, zp), (PX, py, 21.4), (PX, pyb, ZB), (PX, pyb + SP, ZB), (PX, pyb + SP, ZB - 1.1)]
	pipe3(t["Copper"], pts, PR, 0.9, 8)
	collar(t["Gold"], (PX, ysf_of(zp, lin_r(zp)) + 0.05, zp), (PX, py, zp), PR + 0.28, 0.35, 8)
	for z in (8.0, 14.0, 19.0):
		y = py + (pyb - py) * (21.4 - z) / (21.4 - ZB)
		collar(t["Gold"], (PX, y, z), (PX, y, z + 1), PR + 0.2, 0.5, 8)
		w = math.sqrt(max(rtow(z) ** 2 - PX * PX, 0.0))
		lbox(t["Iron"], PX - 0.2, PX + 0.2, z - 0.2, z + 0.2, w - 0.2, y)
	collar(t["Gold"], (PX, pyb + 1.0, ZB), (PX, pyb + SP, ZB), PR + 0.22, 0.9, 8)
	lbox(t["Gold"], PX - 0.12, PX + 0.12, ZB + 0.2, ZB + 0.7, pyb + 0.88, pyb + 1.12)
	lbox(t["Gold"], PX - 0.65, PX + 0.65, ZB + 0.7, ZB + 0.95, pyb + 0.9, pyb + 1.1)
	collar(t["Gold"], (PX, pyb + SP, ZB - 1.0), (PX, pyb + SP, ZB - 2.0), PR + 0.15, 0.3, 8)
	basin(t, PX, pyb + SP)
	return t


def gauge(t, ang, z):
	# a brass gauge (0.5 m across) on the tank's wall: a cream face, a brass bezel, a needle and ticks, on the facet's plane
	a = math.radians(ang)
	ap = R * math.cos(math.radians(7.5))
	lt = mk()
	rng = G.lathe(lt["Chimney"], [(0.0, -0.2), (1.15, -0.2), (1.15, 0.25), (0.0, 0.25)], 12)
	G.xform(lt["Chimney"], rng, lambda q: (q[0], q[2], q[1] + z))
	rng = G.lathe(lt["Gold"], [(1.1, 0.1), (1.45, 0.1), (1.45, 0.6), (1.1, 0.45)], 12, loop=True)
	G.xform(lt["Gold"], rng, lambda q: (q[0], q[2], q[1] + z))
	G.bar(lt["Iron"], (0.0, 0.3, z), (0.55, 0.3, z + 0.55), 0.08, 0.1)
	for k in range(5):
		b = PI * (0.15 + 0.175 * k)
		lbox(lt["Iron"], 0.85 * math.cos(b) - 0.05, 0.85 * math.cos(b) + 0.05, z + 0.85 * math.sin(b) - 0.05, z + 0.85 * math.sin(b) + 0.05, 0.2, 0.3)
	Face(a - PI / 2, ap * math.cos(a), ap * math.sin(a)).put(t, lt)


def porthole(t, ang, zc):
	# a stadium window with green goo behind glass in a brass frame, on the facet's plane
	a = math.radians(ang)
	ap = R * math.cos(math.radians(7.5))
	lt = mk()

	def stadium(r, hl):
		return G.arc(0.0, zc + hl, r, 0.0, PI, 8) + G.arc(0.0, zc - hl, r, PI, 2 * PI, 8)
	G.prism(lt["Gold"], stadium(1.75, 2.1), -0.45, 0.3)
	G.prism(lt["Goo"], stadium(1.3, 2.1), 0.15, 0.42)
	G.prism(lt["BayGlass"], stadium(1.3, 2.1), 0.42, 0.5)
	Face(a - PI / 2, ap * math.cos(a), ap * math.sin(a)).put(t, lt)


def era4():
	t = mk()
	feet(t)
	tiers = ((3.5, 12.0), (12.0, 20.0))
	legs(t, tiers, rivets=False)
	plates4(t, tiers)
	deck_frame(t)
	# the riveted tank: plates, belts with a row of heads, vertical straps, a steel shoulder and a copper crown
	G.lat(t["Wall"], [(0.0, ZD), (R, ZD), (R, 33.2)], 24, 0, 0)
	G.lat(t["Roof"], [(R + 0.05, 33.1), (5.0, 34.4), (2.6, 36.0), (0.0, 36.0)], 24, 0, 0)
	G.lat(t["Copper"], [(2.75, 35.9), (2.7, 36.25), (2.0, 36.8), (1.0, 37.1), (0.0, 37.2)], 24, 0, 0)
	ap = R * math.cos(math.radians(7.5))
	for z in (23.6, 26.9, 30.2, 33.0):
		G.lat(t["Frame"], [(R - 0.05, z - 0.22), (R + 0.18, z - 0.22), (R + 0.18, z + 0.22), (R - 0.05, z + 0.22)], 24, 0, 0, loop=True)
		for k in range(24):
			a = math.radians(7.5 + 15 * k)
			rr = (R + 0.18) * math.cos(math.radians(7.5)) + 0.0
			nail(t["Cap"], (rr * math.cos(a), rr * math.sin(a), z), (math.cos(a), math.sin(a)), 0.15)
	for k in range(12):
		ang = 22.5 + 30 * k
		if abs(ang - 67.5) < 20 or abs(ang - 112.5) < 20:
			continue
		a = math.radians(ang)
		lt = mk()
		lbox(lt["Frame"], -0.25, 0.25, ZD + 0.3, 33.0, -0.1, 0.12)
		Face(a - PI / 2, ap * math.cos(a), ap * math.sin(a)).put(t, lt)
	gauge(t, 67.5, 30.2)
	gauge(t, 67.5, 26.4)
	porthole(t, 112.5, 28.4)
	square_rail(t, "Beam", "Beam", ((4.1, 6.7),))
	ladder(t, LX, HD, 0.0, lambda z: HD - leg_face(z))
	# the right-hand pipe: out of the dome's body through a brass flange, up and over to the drop outside the deck, down to the tap
	r4 = lambda x, y: math.hypot(x, y)
	zp = 36.75
	p0 = (-2.4, 2.4, 35.2)
	pts = [p0, (p0[0], p0[1], zp), (PX, HD + PR, zp), (PX, HD + PR, ZB), (PX, HD + PR + SP, ZB), (PX, HD + PR + SP, ZB - 1.1)]
	pipe_run(t, pts, (8.0, 14.0, 20.0, 28.0), lambda z: leg_face(z) if z < 22.0 else HD, HD + PR)
	collar(t["Gold"], (p0[0], p0[1], 35.5), (p0[0], p0[1], 36.5), PR + 0.28, 0.35, 8)
	tap(t, HD + PR)
	basin(t, PX, HD + PR + SP)
	# the left-hand pipe: from the dome down the tank's side to a boot in the walkway
	q0 = (3.6, 2.4, 34.6)
	qd = (5.0, 4.6)
	pipe3(t["Copper"], [q0, (q0[0], q0[1], 36.5), (qd[0], qd[1], 36.5), (qd[0], qd[1], ZD + 0.3)], PR, 0.9, 8)
	collar(t["Gold"], (q0[0], q0[1], 35.0), (q0[0], q0[1], 36.0), PR + 0.28, 0.35, 8)
	collar(t["Gold"], (qd[0], qd[1], ZD + 0.9), (qd[0], qd[1], ZD), PR + 0.5, 0.5, 8)
	collar(t["Gold"], (qd[0], qd[1], 30.0), (qd[0], qd[1], 31.0), PR + 0.2, 0.5, 8)
	return t


def era5():
	t = mk()
	# four marble columns (cl_column), a solid entablature on them with the deck over it, an X of marble between each pair
	for sx in (-1, 1):
		for sy in (-1, 1):
			cl_column(t["Beam"], t["Gold"], sx * 5.5, -sy * 5.5, 0.0, 20.85, 1.0, 10, 0.0)
	lbox(t["Beam"], -6.85, 6.85, 20.85, 22.2, -6.85, 6.85)
	for ang, ox, oy in ((0, 0, 6.9), (PI, 0, -6.9), (-PI / 2, 6.9, 0), (PI / 2, -6.9, 0)):
		lt = mk()
		cl_entablature(lt, -6.9, 6.9, 20.85, 0.0, 2.0, 0.0)
		Face(ang, ox, oy).put(t, lt)
	lbox(t["Board"], -HD, HD, 22.2, ZD, -HD, HD, 0.06)
	lbox(t["Gold"], -HD - 0.02, HD + 0.02, 22.2, 22.35, -HD - 0.02, HD + 0.02)
	for fa, fb, o in (((-1, 1), (1, 1), (0, 1)), ((-1, -1), (1, -1), (0, -1)), ((1, -1), (1, 1), (1, 0)), ((-1, -1), (-1, 1), (-1, 0))):
		for k, (za, zb) in enumerate(((3.0, 17.5), (17.5, 3.0))):
			d = 0.15 if k else -0.15
			pa = (fa[0] * 5.5 + o[0] * d, fa[1] * 5.5 + o[1] * d, za)
			pb = (fb[0] * 5.5 + o[0] * d, fb[1] * 5.5 + o[1] * d, zb)
			G.bar(t["Beam"], pa, pb, 0.6, 0.8)
	# the tank: marble, three gold bands, a blue ribbed dome on a gold ring, a gold ball; a banner on the front
	G.lat(t["Wall"], [(0.0, ZD), (R, ZD), (R, ZT)], 24, 0, 0)
	for z, hw in ((23.6, 0.35), (29.0, 0.45), (33.9, 0.4)):
		G.lat(t["Gold"], [(R - 0.05, z - hw), (R + 0.25, z - hw), (R + 0.25, z + hw), (R - 0.05, z + hw)], 24, 0, 0, loop=True)
	sp = [(6.5, 34.3), (6.4, 34.8), (5.8, 35.6), (4.6, 36.2), (3.0, 36.6), (1.4, 36.75)]
	G.lat(t["Roof"], [(0.0, 34.3)] + sp + [(0.0, 36.8)], 24, 0, 0)
	pts, nrm = [], []
	for i, (r, z) in enumerate(sp):
		a, b = sp[max(i - 1, 0)], sp[min(i + 1, len(sp) - 1)]
		nz, nr = (b[1] - a[1]), -(b[0] - a[0])
		ln = math.hypot(nz, nr)
		pts.append((r, z))
		nrm.append((nz / ln, nr / ln))
	for k in range(8):
		phi = 2 * PI * k / 8
		c, s = math.cos(phi), math.sin(phi)
		G.rib(t["Gold"], [((r + 0.06 * n[0]) * c, (r + 0.06 * n[0]) * s, z + 0.06 * n[1]) for (r, z), n in zip(pts, nrm)],
			[(n[0] * c, n[0] * s, n[1]) for n in nrm], phi, 0.13, 0.08)
	G.lat(t["Gold"], [(6.45, 34.3), (6.75, 34.3), (6.75, 34.6), (6.45, 34.8)], 24, 0, 0, loop=True)
	G.ball(t["Gold"], (0.0, 0.0, 36.85), 0.35, 8, 4)
	lt = mk()
	u = -0.9
	lbox(lt["Gold"], u - 1.5, u + 1.5, 31.5, 31.8, 0.0, 0.3)
	G.prism(lt["Roof"], [(u - 1.0, 31.5), (u + 1.0, 31.5), (u + 1.0, 27.4), (u, 26.7), (u - 1.0, 27.4)], 0.0, 0.14)
	G.prism(lt["Gold"], [(u - 0.4, 29.0), (u + 0.4, 29.0), (u + 0.46, 29.8), (u + 0.2, 29.55), (u, 29.9), (u - 0.2, 29.55), (u - 0.46, 29.8)], 0.14, 0.22)
	Face(0, 0, R + 0.35).put(t, lt)
	# the walkway's marble balustrade, broken for the ladder and for the pipe
	for ang, ox, oy, gp in ((0, 0, RP, ((-5.8, -4.6), (4.1, 6.7))), (PI, 0, -RP, ()), (-PI / 2, RP, 0, ()), (PI / 2, -RP, 0, ())):
		segs = [(-RP, RP)]
		for g0, g1 in gp:
			segs = [x for a, b in segs for x in ((a, min(b, g0)), (max(a, g1), b)) if x[1] - x[0] > 0.6]
		lt = mk()
		for u0, u1 in segs:
			cl_balustrade(lt, u0, u1, ZD, 0.0, 2.9, 3.6, 1.3, 4, True)
		Face(ang, ox, oy).put(t, lt)
	ladder(t, LX, HD, 0.0, lambda z: HD - (6.5 if z < 20.0 else 7.65))
	standard_run(t, 5, ysf_of(25.0, R), HD + PR, br_y=lambda z: 6.5)
	return t


def tower(era):
	for pn, c in PAL.items():
		G.COL[pn] = c
	t = {1: lambda: era1or2(1), 2: lambda: era1or2(2), 3: era3, 4: era4, 5: era5}[era]()
	mp = MAP[era]
	body = mk()
	Face(0, 0, -YF).put(body, t)  # (the pivot: the front-centre of the footprint on the ground, the front on +Y)
	out = {}
	for fld in FIELDS:
		m = body[fld]
		if not m.v:
			continue
		pn = mp[fld]
		tgt = out.setdefault(pn, M())
		i = len(tgt.v)
		tgt.v.extend(m.v)
		tgt.f.extend(tuple(i + j for j in f) for f in m.f)
	return [("WaterTower%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("WaterTower%d" % e, (lambda e=e: tower(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("WATERTOWER_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]


def report():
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
		print("[watertower] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, foot y %.3f, tank %.2f m x %.2f m, "
			"deck %.2f m, slots %s" % (name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[1] / S,
			2 * R / S, (ZT - ZD) / S, 2 * HD / S, ",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	with open(G.OUT + "watertower_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.45)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True)
	report()
