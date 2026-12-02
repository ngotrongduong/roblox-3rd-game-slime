# The Inn's outdoor bar terrace, one model an era: InnBar1 .. InnBar5 (reference: docs/areas/village-v2/inn-bar-ref-sheet.webp,
# ChatGPT, five panels, era 1..5 left to right; style lock = the Inn's own sheet). Shapes, parts and era looks from the panels;
# sizes are REAL, not the panel's (in the picture the counter reaches a man's head and slimes sit on its top).
# Era looks: 1 thatch on a braced timber frame, a plank on two barrels, a barrel beside, hanging lanterns, a rail fence piece and
#   stepping stones; 2 painted posts with bracket lanterns, a striped awning with a scalloped front, a painted counter with a pale
#   stone front; 3 red tiles on stone piers and timber, a stone counter with a wooden top, one round table, a barrel; 4 a riveted
#   dark-steel frame, a copper pipe from a glowing green tank to the counter's tap, string lights, a teal parasol, a steel
#   counter with copper trim and rivets; 5 white columns, gold capitals and finials, a blue hipped roof with gold ridges, a paved
#   patio with low rails and flower boxes, a marble counter with a gold edge, two round tables with gold chairs.
#   Every era: mugs and plates of food along the counter (one set before each stool), a keg or tap, and the barkeeper's
#   bottle shelf or barrels behind.
# Colours: slots named as the Inn's (Wood, Trim, Paint, Stone, Straw, Tiles) are painted in the game by VillageCivic's PALETTE
#   (Granary.look of the era) exactly as the Inn is; the previews use those same colours (ERA below, copied from
#   src/server/Granary.luau look(e)). So era 2 reads green timber + red/white awning in the game, as the era-2 Inn does, not
#   the panel's blue. Fixed slots: Iron, Gold, Copper, Glow, Canvas, Plank (counter tops, stools), Teal (the parasol, bottles),
#   Goo (era 4's green tank), Leaf (era 5's flower boxes).
# Frame: metres, Blender x across, +Y = the guests' side (Roblox -Z), z up; origin on the ground at the middle of the counter's
#   front edge line. The barkeeper stands behind (Blender -Y = Roblox +Z). Scaled to studs (S) at the end.
# Run: tools/blender/village_innbar.ps1. Out: art/models/granary/blender/InnBar{e}.fbx (+ pieces.json rows), previews
#   docs/areas/village-v2/review/innbar-era{e}.png and innbar-sheet.png (the reference panels over ours), the game-camera
#   previews innbar-cam{e}.png and innbar-cam-sheet.png, the seat table printed ([innbar] lines) and written to
#   art/models/granary/blender/innbar_seats.txt.
import math
import os
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import village_fair as F  # noqa: E402  (its shapes and daylight render; builds nothing on import)
import bpy  # noqa: E402
import granary_pieces as G  # noqa: E402
from granary_pieces import M  # noqa: E402

PI, TAU = math.pi, 2 * math.pi
S = 2.86
rgb = lambda r, g, b: (r / 255, g / 255, b / 255)  # noqa: E731
bx, post, bar, cyl, ell = F.bx, F.post, F.bar, F.cyl, F.ell
G.OUT = "C:/Roblox 3rd game/art/models/granary/blender/"
REVIEW = "C:/Roblox 3rd game/docs/areas/village-v2/review/"
REF = "C:/Roblox 3rd game/docs/areas/village-v2/inn-bar-ref-sheet.webp"

# the Inn's era colours (src/server/Granary.luau look(e): wall, stone (era 3: lower), beam, roof, frame)
ERA = {
	1: dict(Paint=rgb(242, 224, 190), Stone=rgb(170, 158, 146), Wood=rgb(134, 78, 40), Straw=rgb(238, 172, 60), Tiles=rgb(238, 172, 60), Trim=rgb(134, 78, 40)),
	2: dict(Paint=rgb(242, 226, 196), Stone=rgb(170, 160, 150), Wood=rgb(70, 140, 104), Tiles=rgb(198, 70, 58), Trim=rgb(62, 128, 94)),
	3: dict(Paint=rgb(236, 216, 198), Stone=rgb(190, 172, 160), Wood=rgb(140, 82, 42), Tiles=rgb(198, 70, 58), Trim=rgb(140, 82, 42)),
	4: dict(Paint=rgb(232, 226, 214), Stone=rgb(150, 146, 140), Wood=rgb(66, 72, 80), Tiles=rgb(66, 108, 186), Trim=rgb(66, 72, 80)),
	5: dict(Paint=rgb(250, 249, 245), Stone=rgb(214, 208, 196), Wood=rgb(228, 222, 210), Tiles=rgb(44, 84, 170), Trim=rgb(236, 192, 76)),
}
FIXED = dict(Iron=rgb(60, 60, 66), Gold=rgb(236, 192, 76), Copper=rgb(184, 112, 70), Glow=rgb(255, 214, 120),
	Canvas=rgb(245, 236, 215), Plank=rgb(186, 128, 76), Teal=rgb(70, 150, 140), Goo=rgb(120, 230, 90), Leaf=rgb(84, 160, 66))
# the helper shapes' own colour names, folded into our slots (one mesh a material, few materials)
REMAP = {"TimberDark": "Wood", "Timber": "Wood", "Honey": "Gold"}

# ---- REAL SIZES (metres -> studs at 2.86)
TOP, DEEP = 1.10, 0.60  # counter top 1.1 m (3.15), 0.6 m deep (1.72)
LEN = {1: 2.4, 2: 3.2, 3: 4.0, 4: 5.0, 5: 6.0}  # counter length: 6.9 / 9.2 / 11.4 / 14.3 / 17.2 studs
STOOL, STOOL_R = 0.75, 0.20  # bar stool seat 0.75 m (2.15), 0.4 m across (1.14)
CHAIR, TABLE, TABLE_R = 0.45, 0.75, 0.45  # chair seat 0.45 m (1.29); table 0.75 m high (2.15), 0.9 m across (2.57)
# the game's camera looks from behind and above the player (~35 degrees down, from the guests' side): the roof covers the
# barkeeper's side only and is high and shallow toward the guests, so the counter top, the stools and the guests read under it
EAVE, EAVE_F, RIDGE = 2.55, 3.0, 3.6  # back (lowest) eave 2.55 m (7.3 studs > 6.9), front eave 3.0 m (8.6), ridge 3.6 m (10.3)
POST = 0.18  # posts 0.18 m (0.51)
YB, YF = -1.70, 0.15  # the shelter's back posts (behind the barkeeper's shelf) and front posts (beside the counter's front edge)
OVER = 0.35  # roof overhang past the posts
RY = (YB + YF) / 2  # the ridge line
RUN = (YF - YB) / 2 + OVER  # ridge to either eave, across y
STOOL_Y = 0.45  # stools 0.45 m in front of the counter's front edge
TAB_Y = 2.30  # the round tables' centres, 2.3 m out (6.6 studs)
KEEPER_Y = -1.05  # the barkeeper's spot, 0.45 m behind the counter's back (room for a 0.9 m slime)
SHELF_Y0, SHELF_Y1 = YB - 0.32, YB - 0.1  # the bottle shelf, 0.22 m deep, behind the back posts (barkeeper clear to -1.5)
PATIO = 0.08  # era 5 paved patio 0.08 m (0.23)
# mug 0.12 m (0.34), plate 0.25 m (0.72), keg 0.34 m, bottle 0.27 m, lanterns 0.3 m; whole terrace <= 8 x 5 m (printed)


class T(dict):
	def __missing__(s, k):
		s[k] = M()
		return s[k]


def zr(y):
	# the gable roof's underside over y: ridge at RY, the shallow front slope to EAVE_F, the back slope to EAVE
	return RIDGE - (RIDGE - (EAVE_F if y > RY else EAVE)) * min(1.0, abs(y - RY) / RUN)


def stool(t, x, y, z0, seat, leg):
	# a round seat 0.4 m on four splayed legs with a footring
	cyl(t[seat], x, y, z0 + STOOL - 0.06, z0 + STOOL, STOOL_R, 10)
	for k in range(4):
		a = PI / 4 + PI / 2 * k
		c, s = math.cos(a), math.sin(a)
		bar(t[leg], (x + 0.17 * c, y + 0.17 * s, z0), (x + 0.11 * c, y + 0.11 * s, z0 + STOOL - 0.06), 0.045, 0.045)
	ring = [(x + 0.15 * math.cos(PI / 4 + PI / 2 * k), y + 0.15 * math.sin(PI / 4 + PI / 2 * k), z0 + 0.28) for k in range(4)]
	for p, q in zip(ring, ring[1:] + ring[:1]):
		bar(t[leg], p, q, 0.03, 0.03)


def chair(t, x, y, z0, face, seat, frame):
	# a chair facing `face` (a unit x, y): seat 0.45 m, its back on the far side up to 0.9 m
	fx, fy = face
	rx, ry = -fy, fx
	h = 0.21
	pt = lambda u, v, z: (x + u * rx + v * fx, y + u * ry + v * fy, z)  # noqa: E731
	tmp = M()
	G.box(tmp, (0, 0, z0 + CHAIR - 0.03), (0.42, 0.42, 0.06))
	F.put(t[seat], tmp, lambda p: pt(p[0], p[1], p[2]))
	for u in (-h + 0.03, h - 0.03):
		for v in (-h + 0.03, h - 0.03):
			bar(t[frame], pt(u, v, z0), pt(u, v, z0 + CHAIR - 0.06), 0.04, 0.04)
		bar(t[frame], pt(u, -h + 0.03, z0 + CHAIR), pt(u, -h + 0.0, z0 + 0.92), 0.045, 0.045)
	bar(t[frame], pt(-h, -h + 0.0, z0 + 0.86), pt(h, -h + 0.0, z0 + 0.86), 0.1, 0.04)


def mug(t, x, y, z, body="Copper"):
	# a tankard 0.12 m with a foam head and a handle (Copper folds into Iron, pewter, in eras 1-3)
	cyl(t[body], x, y, z, z + 0.12, 0.045, 8)
	ell(t["Canvas"], (x, y, z + 0.125), 0.05, 0.05, 0.035, 8, 2)  # (the foam, domed over the rim)
	bar(t[body], (x + 0.045, y, z + 0.03), (x + 0.085, y, z + 0.09), 0.02, 0.02)


def plate(t, x, y, z):
	# a plate 0.25 m with three golden bites on it (bread, fries)
	cyl(t["Canvas"], x, y, z, z + 0.02, 0.125, 10)
	for k in range(3):
		a = TAU * k / 3
		ell(t["Gold"], (x + 0.045 * math.cos(a), y + 0.045 * math.sin(a), z + 0.045), 0.045, 0.04, 0.03, 5, 2)


def table(t, x, y, z0, top, foot, lamp_frame, mugcol="Copper"):
	# a round table 0.9 m across, 0.75 m high, on a pedestal, a lantern 0.3 m tall, a mug and a plate
	cyl(t[top], x, y, z0 + TABLE - 0.05, z0 + TABLE, TABLE_R, 12)
	cyl(t[foot], x, y, z0 + 0.04, z0 + TABLE - 0.05, 0.05, 8)
	cyl(t[foot], x, y, z0, z0 + 0.04, 0.24, 8)
	F.lantern(t, (x, y, z0 + TABLE), 0.8, lamp_frame)
	mug(t, x + 0.25, y - 0.12, z0 + TABLE, mugcol)
	plate(t, x, y + 0.26, z0 + TABLE)


def barrel(t, c, h, r, staves="Plank", hoop="Iron"):
	# a light barrel for phones (F.barrel is ~730 triangles): a 10-sided bulged body, a lid, two proud hoops
	x, y, z = c
	bulge = lambda f: r * (0.86 + 0.14 * math.sin(PI * f))  # noqa: E731
	G.lat(t[staves], [(bulge(k / 4), z + h * k / 4) for k in range(5)] + [(r * 0.78, z + h), (r * 0.78, z + h - 0.02), (0.0, z + h - 0.02)], 10, x, y, cap_bottom=True)
	for f in (0.2, 0.8):
		rr = bulge(f) + 0.008
		G.lat(t[hoop], [(rr, z + h * f - 0.022), (rr, z + h * f + 0.022)], 10, x, y)


def hang_lantern(t, x, y, ztop, frame="Iron", chain=0.2):
	bar(t[frame], (x, y, ztop), (x, y, ztop - chain), 0.025, 0.025)
	F.lantern(t, (x, y, ztop - chain - 0.3), 0.8, frame)


def dress(t, L, xs, z0, mugcol="Copper", keg=True, tap="Copper"):
	# the counter's life: a mug and a plate before every stool, a second mug on the barkeeper's side every other one,
	# a small keg with its brass tap at the +x end (the panel's left)
	z = z0 + TOP
	for i, x in enumerate(xs):
		mug(t, x + 0.08, -0.13, z, mugcol)
		plate(t, x - 0.17, -0.3, z)
		if i % 2 == 0:
			mug(t, x - 0.32, -0.46, z, mugcol)
	if keg:
		kx = L / 2 - 0.26
		barrel(t, (kx, -0.4, z), 0.34, 0.15)
		bar(t[tap], (kx, -0.27, z + 0.2), (kx, -0.16, z + 0.2), 0.035, 0.035)
		bar(t[tap], (kx, -0.16, z + 0.215), (kx, -0.16, z + 0.12), 0.03, 0.03)
		bar(t["Plank"], (kx, -0.2, z + 0.22), (kx, -0.2, z + 0.32), 0.025, 0.04)  # (the tap's handle)


def shelf(t, x0, x1, wood, z0=0.0, boards=(1.0, 1.42), cols=("Teal", "Plank", "Glow")):
	# the barkeeper's bottle shelf behind the back posts: two uprights, a board at each height, bottles 0.27 m on each board
	top = z0 + boards[-1] + 0.45
	for x in (x0, x1):
		bx(t[wood], x - 0.04, x + 0.04, SHELF_Y0, SHELF_Y1, z0, top, 0.01)
	bx(t[wood], x0, x1, SHELF_Y0, SHELF_Y0 + 0.03, z0 + boards[0] - 0.4, top, 0.006)  # (its back board)
	for zb in boards:
		bx(t[wood], x0 + 0.04, x1 - 0.04, SHELF_Y0, SHELF_Y1, z0 + zb - 0.04, z0 + zb, 0.008)
		n = min(8, int((x1 - x0 - 0.16) / 0.3))  # (at most 8 a board: the triangle budget)
		for k in range(n):
			x = x0 + 0.12 + (x1 - x0 - 0.24) * (k + 0.5) / n
			col = cols[k % len(cols)]
			yy = (SHELF_Y0 + SHELF_Y1) / 2 + 0.02
			if col == "Glow":  # (a jar of honey-gold goo among the bottles)
				cyl(t["Glow"], x, yy, z0 + zb, z0 + zb + 0.14, 0.055, 6)
				cyl(t["Plank"], x, yy, z0 + zb + 0.14, z0 + zb + 0.17, 0.045, 6)
				continue
			cyl(t[col], x, yy, z0 + zb, z0 + zb + 0.18, 0.04, 6)
			G.lat(t[col], [(0.04, z0 + zb + 0.18), (0.016, z0 + zb + 0.22), (0.016, z0 + zb + 0.27)], 6, x, yy, cap_top=True)


def frame_box(t, hx, zb, zf, wood, w=POST, braces=True, rivet="Iron"):
	# four posts (back ones to zb, front ones to zf), front and back plates along x, sloped side ties along y, knee braces,
	# a rivet at each post-plate joint on the guests' face
	for sx in (-1, 1):
		for y, zt in ((YB, zb), (YF, zf)):
			post(t[wood], sx * hx, y, 0, zt, w, 0.02)
		bar(t[wood], (sx * hx, YB - 0.15, zb - 0.1), (sx * hx, YF + 0.15, zf - 0.1), w * 1.1, 0.2)
		if braces:
			for y, sy, zt in ((YF, -1, zf), (YB, 1, zb)):
				bar(t[wood], (sx * hx, y + sy * 0.06, zt - 0.6), (sx * hx, y + sy * 0.5, zt - 0.18), 0.1, 0.1)
	for y, zt in ((YB, zb), (YF, zf)):
		bx(t[wood], -hx - 0.25, hx + 0.25, y - w * 0.6, y + w * 0.6, zt - 0.18, zt, 0.02)
		for sx in (-1, 1):
			G.stud(t[rivet], (sx * hx, y + w * 0.6, zt - 0.09), (0, 1, 0), 0.03)
			if braces:
				bar(t[wood], (sx * (hx - 0.06), y, zt - 0.6), (sx * (hx - 0.5), y, zt - 0.18), 0.1, 0.1)
				G.stud(t[rivet], (sx * (hx - 0.42), y + 0.06, zt - 0.27), (0, 1, 0), 0.025)


def courses(t, col, hx, th, n, w, h):
	# n proud courses across each slope of a gable (thatch layers, tile rows), so the roof reads as straw or tiles from above
	for s in (1, -1):
		for row in range(n):
			y = RY + s * RUN * (row + 0.6) / n
			z = zr(y) + th + h * 0.3
			bar(t[col], (-hx - OVER, y, z), (hx + OVER, y, z), w, h)


def gable(t, col, hx, th=0.16):
	# a gable roof, its ridge along x over the shelter's middle; its underside is zr(y)
	for y1, ze in ((RY + RUN, EAVE_F), (RY - RUN, EAVE)):
		bar(t[col], (0, RY, RIDGE + th / 2), (0, y1, ze + th / 2), 2 * hx + 2 * OVER, th)


def counter_box(t, L, body, top, edge=None, front=None, z0=0.0):
	# the counter: a body set back 0.05 m, a top slab to the front edge line (y 0) with a lip, an optional front panel
	bx(t[body], -L / 2 + 0.05, L / 2 - 0.05, -DEEP + 0.05, -0.05, z0, z0 + TOP - 0.06, 0.02)
	bx(t[top], -L / 2, L / 2, -DEEP, 0.0, z0 + TOP - 0.06, z0 + TOP, 0.015)
	if edge:
		bx(t[edge], -L / 2 - 0.01, L / 2 + 0.01, -0.02, 0.01, z0 + TOP - 0.08, z0 + TOP - 0.04, 0.005)
	if front:
		bx(t[front], -L / 2 + 0.12, L / 2 - 0.12, -0.06, -0.02, z0 + 0.12, z0 + TOP - 0.18, 0.01)


def stone_front(t, L, col, rows=3, h=0.3):
	# the counter's front: courses of stone blocks, the joints staggered, a little proud
	for r in range(rows):
		n = 6 if r % 2 else 5
		for k in range(n):
			x0 = -L / 2 + 0.07 + (L - 0.14) * k / n
			x1 = -L / 2 + 0.07 + (L - 0.14) * (k + 1) / n - 0.03
			bx(t[col], x0, x1, -0.06, -0.02, 0.04 + r * (h + 0.03), 0.04 + r * (h + 0.03) + h, 0.02)


def stool_xs(L, n):
	span = L - 0.7
	return [0.0] if n == 1 else [-span / 2 + span * k / (n - 1) for k in range(n)]


def era1():
	t, L, hx = T(), LEN[1], 1.65
	th = 0.22
	# shelter: thatched timber frame (panel 1), knee braces, straw roll on the ridge, a ragged straw eave
	frame_box(t, hx, zr(YB), zr(YF), "Wood")
	gable(t, "Straw", hx, th)
	courses(t, "Straw", hx, th, 3, 0.14, 0.12)
	G.lat(t["Straw"], [(0.0, -hx - 0.45), (0.16, -hx - 0.4), (0.16, hx + 0.4), (0.0, hx + 0.45)], 8, 0, 0)
	m = t["Straw"]
	for i in range(len(m.v) - 18, len(m.v)):
		p = m.v[i]
		m.v[i] = (p[2], RY + p[1], RIDGE + th + 0.02 + p[0])
	for s, ze in ((1, EAVE_F), (-1, EAVE)):  # (the straw ends hanging over each eave, every other one longer; lowest 2.45 m)
		n = 14
		for k in range(n):
			x = -hx - OVER + (2 * hx + 2 * OVER) * (k + 0.5) / n
			ell(t["Straw"], (x, RY + s * RUN, ze + 0.09 - (0.04 if k % 2 else 0)), (2 * hx + 0.7) / n * 0.6, 0.1, 0.12, 5, 3)
	# counter: a plank top on two barrels (1.0 m barrels + 0.1 m plank = 1.1 m)
	for sx in (-1, 1):
		barrel(t, (sx * (L / 2 - 0.4), -DEEP / 2, 0), 1.0, 0.32)
	F.planks_x(t["Plank"], -L / 2, L / 2, -DEEP, 0.0, TOP - 0.1, TOP, 4)
	# a barrel beside the counter's -x end, and the barkeeper's two barrels behind (a small keg on one)
	barrel(t, (-hx - 0.45, -0.35, 0), 0.9, 0.3)
	for x in (-0.75, 0.75):
		barrel(t, (x, YB - 0.2, 0), 0.9, 0.3)
	barrel(t, (0.75, YB - 0.2, 0.9), 0.34, 0.15)
	for x in (-hx + 0.2, hx - 0.2):
		hang_lantern(t, x, YF, zr(YF) - 0.18)
	# a short rail fence piece at the front right (the panel's corner) and three stepping stones toward the counter
	fx0, fx1, fy = -3.3, -2.0, 2.1
	for k in range(3):
		x = fx0 + (fx1 - fx0) * k / 2
		post(t["Wood"], x, fy, 0, 0.8, 0.12, 0.02)
		ell(t["Wood"], (x, fy, 0.8), 0.07, 0.07, 0.04, 6, 2)
	for z in (0.35, 0.65):
		bx(t["Wood"], fx0 - 0.1, fx1 + 0.1, fy - 0.03, fy + 0.03, z - 0.05, z + 0.05, 0.015)
	for x, y, r in ((0.15, 1.35, 0.24), (-0.3, 1.85, 0.22), (0.2, 2.35, 0.25)):
		ell(t["Stone"], (x, y, 0.0), r, r * 0.8, 0.05, 8, 2)
	seats = [("stool", x, STOOL_Y, 0) for x in stool_xs(L, 2)]
	seats_geom(t, seats, "Plank", "Wood")
	dress(t, L, stool_xs(L, 2), 0, keg=False)
	plate(t, 0.0, -0.45, TOP)
	return t, seats


def era2():
	t, L, hx = T(), LEN[2], 2.05
	# shelter: painted posts, a striped awning sloping from the back down to the high front, a scalloped valance (panel 2)
	ya, za, yb_, zb_ = YB - 0.25, 3.45, YF + 0.42, 3.06
	zat = lambda y: za + (zb_ - za) * (y - ya) / (yb_ - ya) - 0.03  # noqa: E731  (the awning's underside over y)
	frame_box(t, hx, zat(YB), zat(YF), "Wood", 0.16, braces=False)
	F.slope_strips(t, ["Tiles", "Canvas"], -hx - 0.2, hx + 0.2, ya, za, yb_, zb_, 10, 0.05)
	F.scallops(t, ["Tiles", "Canvas"], -hx - 0.2, hx + 0.2, yb_ + 0.02, zb_ + 0.01, 10, 0.16)  # bottom 2.91 m
	bar(t["Canvas"], (-hx - 0.22, ya - 0.02, za + 0.06), (hx + 0.22, ya - 0.02, za + 0.06), 0.14, 0.14)
	# counter: painted wood with a pale stone front, a painted top
	counter_box(t, L, "Trim", "Plank", "Trim")
	stone_front(t, L, "Stone")
	# a lantern on each front post, on a bracket toward the stools (bottom 2.45 m)
	for sx in (-1, 1):
		zarm = 2.9
		bar(t["Iron"], (sx * hx, YF + 0.08, zarm), (sx * hx, YF + 0.38, zarm), 0.03, 0.03)
		bar(t["Iron"], (sx * hx, YF + 0.08, zarm - 0.22), (sx * hx, YF + 0.3, zarm), 0.02, 0.02)
		hang_lantern(t, sx * hx, YF + 0.36, zarm, "Iron", 0.15)
	shelf(t, -hx + 0.25, hx - 0.25, "Trim")
	seats = [("stool", x, STOOL_Y, 0) for x in stool_xs(L, 3)]
	seats_geom(t, seats, "Plank", "Trim")
	dress(t, L, stool_xs(L, 3), 0)
	return t, seats


def era3():
	t, L, hx = T(), LEN[3], 2.45
	th = 0.14
	zb, zf = zr(YB), zr(YF)
	# shelter: stone piers at the back, timber posts at the front, a red tile roof (panel 3)
	for sx in (-1, 1):
		for k in range(6):  # (the pier: six stone blocks, the gaps between them draw the joints, every other one wider)
			za, zz = (zb - 0.18) * k / 6, (zb - 0.18) * (k + 1) / 6 - 0.025
			w = 0.24 if k % 2 else 0.22
			bx(t["Stone"], sx * hx - w, sx * hx + w, YB - w, YB + w, za, zz, 0.04)
		bx(t["Stone"], sx * hx - 0.14, sx * hx + 0.14, YF - 0.14, YF + 0.14, 0, 0.3, 0.03)
	frame_box(t, hx, zb, zf, "Wood")
	gable(t, "Tiles", hx, th)
	courses(t, "Tiles", hx, th, 4, 0.06, 0.08)
	for s, ze in ((1, EAVE_F), (-1, EAVE)):  # (the tiles' vertical joints: a shallow rib every 0.5 m down each slope)
		for k in range(int(2 * (hx + OVER) / 0.5)):
			x = -hx - OVER + 0.25 + 0.5 * k
			bar(t["Tiles"], (x, RY + s * 0.1, zr(RY + s * 0.1) + th + 0.03), (x, RY + s * RUN, ze + th + 0.03), 0.04, 0.05)
	bar(t["Tiles"], (-hx - 0.4, RY, RIDGE + th + 0.04), (hx + 0.4, RY, RIDGE + th + 0.04), 0.16, 0.14)
	# counter: stone base, wooden top
	counter_box(t, L, "Stone", "Plank", "Wood")
	stone_front(t, L, "Stone")
	for x in (-hx + 0.3, hx - 0.3):
		hang_lantern(t, x, YF, zf - 0.18)
	shelf(t, -hx + 0.3, hx - 0.3, "Wood")
	barrel(t, (hx + 0.45, -0.3, 0), 0.9, 0.3)
	seats = [("stool", x, STOOL_Y, 0) for x in stool_xs(L, 2)]
	tx = -1.1  # (the panel's table stands right of middle: our -x)
	seats += [("chair", tx - 0.68, TAB_Y, 0, (1, 0)), ("chair", tx + 0.68, TAB_Y, 0, (-1, 0))]
	seats_geom(t, seats, "Plank", "Wood")
	table(t, tx, TAB_Y, 0, "Plank", "Wood", "Iron")
	dress(t, L, stool_xs(L, 2) + [0.0], 0)
	return t, seats


def era4():
	t, L, hx = T(), LEN[4], 2.85
	zt = 3.0
	# shelter: a dark-steel pergola, gold rivets, a copper pipe from the goo tank to the counter's tap, string lights,
	# a teal parasol over the right end (panel 4)
	frame_box(t, hx, zt, zt, "Wood", 0.16, rivet="Gold")
	for sx in (-1, 1):
		for y in (YB, YF):
			for z in (0.6, 1.4, 2.2):
				G.stud(t["Gold"], (sx * hx, y + 0.085, z), (0, 1, 0), 0.025)
	for x in (-hx + 0.5, -hx / 2, 0, hx / 2, hx - 0.5):
		G.stud(t["Gold"], (x, YF + 0.105, zt - 0.09), (0, 1, 0), 0.025)
	# the panel's goo tank beside the back-left post (the panel's left = our +x): green glass 1.0 m on a copper base, a cap,
	# copper bands round the glass
	px = hx + 0.3
	cyl(t["Copper"], px, YB, 0, 0.15, 0.26, 10)
	cyl(t["Goo"], px, YB, 0.15, 1.15, 0.22, 10)
	for z in (0.45, 0.85):
		cyl(t["Copper"], px, YB, z - 0.025, z + 0.025, 0.235, 10)
	for a in range(4):
		q = PI / 4 + PI / 2 * a
		bar(t["Copper"], (px + 0.23 * math.cos(q), YB + 0.23 * math.sin(q), 0.15), (px + 0.23 * math.cos(q), YB + 0.23 * math.sin(q), 1.15), 0.03, 0.03)
	cyl(t["Copper"], px, YB, 1.15, 1.27, 0.26, 10)
	# the pipe: out of the tank's cap through a collar, up past the back plate, along it to the tap's x, down behind the
	# barkeeper, forward over the counter's back half and into the tap tower's collar; a collar at every bend
	kx, pz, cz = L / 2 - 0.26, zt + 0.12, TOP + 0.55
	run = [(px, YB, 1.27), (px, YB, pz), (kx, YB, pz), (kx, YB, cz), (kx, -0.36, cz), (kx, -0.36, TOP + 0.42)]
	for p, q in zip(run, run[1:]):
		bar(t["Copper"], p, q, 0.07, 0.07)
	for p in run[:-1]:
		cyl(t["Copper"], p[0], p[1], p[2] - 0.05, p[2] + 0.05, 0.065, 8)
	# the tap tower on the counter: a copper column, its collar under the pipe, a spout and a handle
	cyl(t["Copper"], kx, -0.36, TOP, TOP + 0.38, 0.05, 8)
	cyl(t["Copper"], kx, -0.36, TOP + 0.36, TOP + 0.44, 0.065, 8)
	bar(t["Copper"], (kx, -0.33, TOP + 0.3), (kx, -0.18, TOP + 0.3), 0.03, 0.03)
	bar(t["Copper"], (kx, -0.18, TOP + 0.31), (kx, -0.18, TOP + 0.2), 0.03, 0.03)
	bar(t["Iron"], (kx, -0.3, TOP + 0.32), (kx, -0.3, TOP + 0.46), 0.025, 0.04)
	# string lights: a sagging line between the front posts' tops, warm bulbs along it (lowest 2.65 m)
	pts = [(-hx + (2 * hx) * k / 14, YF + 0.12, zt - 0.2 - 0.15 * math.sin(PI * k / 14)) for k in range(15)]
	for p, q in zip(pts, pts[1:]):
		bar(t["Iron"], p, q, 0.015, 0.015)
	for p in pts[1:-1]:
		ell(t["Glow"], (p[0], p[1], p[2] - 0.05), 0.045, 0.045, 0.06, 6, 3)
	# the parasol on its pole behind the counter's right end, over the frame: its rim 3.1 m clears the 3.0 m plates
	cx, cy = -hx + 0.7, -1.2
	cyl(t["Iron"], cx, cy, 0, 3.75, 0.035, 6)
	cyl(t["Iron"], cx, cy, 0, 0.05, 0.25, 8)
	F.canopy(t, ["Teal", "Teal"], cx, cy, 1.4, 3.75, 3.1, 8, tabs=False)
	for k in range(8):  # (its copper ribs)
		a = TAU * k / 8
		bar(t["Copper"], (cx, cy, 3.77), (cx + 1.4 * math.cos(a), cy + 1.4 * math.sin(a), 3.12), 0.03, 0.03)
	ell(t["Copper"], (cx, cy, 3.8), 0.06, 0.06, 0.06, 6, 3)
	# counter: dark steel, copper trim top and foot, steel ribs with gold rivets between its panels, a wooden top
	counter_box(t, L, "Wood", "Plank", "Copper")
	bx(t["Copper"], -L / 2 + 0.04, L / 2 - 0.04, -0.075, -0.03, 0.0, 0.1, 0.005)
	for k in range(7):
		x = -L / 2 + 0.1 + (L - 0.2) * k / 6
		bx(t["Iron"], x - 0.04, x + 0.04, -0.08, -0.03, 0.1, TOP - 0.08, 0.005)
		for z in (0.3, 0.7):
			G.stud(t["Gold"], (x, -0.08, z), (0, 1, 0), 0.025)
	shelf(t, -hx + 0.3, kx - 0.2, "Wood")
	seats = [("stool", x, STOOL_Y, 0) for x in stool_xs(L, 5)]
	seats_geom(t, seats, "Plank", "Wood")
	dress(t, L, stool_xs(L, 5), 0, keg=False)
	return t, seats


def era5():
	t, L, hx = T(), LEN[5], 3.35
	z0 = PATIO
	E5, R5 = 3.0, 3.7  # the entablature's foot 3.0 m (lowest edge), the hip's top 3.7 m
	# the paved patio (its slabs as a grid of joints), a gold kerb, low marble rails with gold-capped posts (gap in the
	# front middle), a flower box in each front corner
	px0, px1, py0, py1 = -3.85, 3.85, YB - 0.45, 2.75
	bx(t["Stone"], px0, px1, py0, py1, 0, z0, 0.01)
	for k in range(1, 11):
		x = px0 + (px1 - px0) * k / 11
		bx(t["Paint"], x - 0.01, x + 0.01, py0 + 0.02, py1 - 0.02, z0, z0 + 0.004, 0.0)
	for k in range(1, 7):
		y = py0 + (py1 - py0) * k / 7
		bx(t["Paint"], px0 + 0.02, px1 - 0.02, y - 0.01, y + 0.01, z0, z0 + 0.004, 0.0)
	bx(t["Gold"], px0 - 0.02, px1 + 0.02, py1 - 0.04, py1 + 0.02, 0, z0 + 0.01, 0.005)
	rail_h = 0.55
	runs = [((px0 + 0.1, py1 - 0.1), (-0.9, py1 - 0.1)), ((0.9, py1 - 0.1), (px1 - 0.1, py1 - 0.1)),
		((px0 + 0.1, py1 - 0.1), (px0 + 0.1, 0.6)), ((px1 - 0.1, py1 - 0.1), (px1 - 0.1, 0.6))]
	for a, b in runs:
		bar(t["Paint"], (a[0], a[1], z0 + rail_h), (b[0], b[1], z0 + rail_h), 0.12, 0.08)
		d = math.hypot(b[0] - a[0], b[1] - a[1])
		for k in range(1, int(d / 0.5)):  # (the balusters, plain square ones)
			f = k / int(d / 0.5)
			post(t["Paint"], a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, z0, z0 + rail_h - 0.04, 0.06, 0.0)
		for p in (a, b):
			bx(t["Paint"], p[0] - 0.09, p[0] + 0.09, p[1] - 0.09, p[1] + 0.09, z0, z0 + rail_h + 0.05, 0.02)
			ell(t["Gold"], (p[0], p[1], z0 + rail_h + 0.12), 0.07, 0.07, 0.07, 6, 3)
	for sx in (-1, 1):
		cxb, cyb = sx * (px1 - 0.55), py1 - 0.45
		bx(t["Paint"], cxb - 0.3, cxb + 0.3, cyb - 0.16, cyb + 0.16, z0, z0 + 0.3, 0.02)
		bx(t["Gold"], cxb - 0.32, cxb + 0.32, cyb - 0.18, cyb + 0.18, z0 + 0.27, z0 + 0.31, 0.006)
		F.flowers(t, cxb - 0.27, cxb + 0.27, cyb - 0.13, cyb + 0.13, z0 + 0.31, ["Tiles", "Canvas"], 4)
	# shelter: white columns, gold capitals and bases, a gold entablature, a blue hipped roof with gold ridges and finial
	for sx in (-1, 1):
		for y in (YB, YF):
			G.lat(t["Paint"], [(0.13, z0 + 0.12), (0.11, z0 + 0.2), (0.1, E5 - 0.3), (0.12, E5 - 0.22)], 10, sx * hx, y, cap_bottom=True, cap_top=True)
			bx(t["Gold"], sx * hx - 0.16, sx * hx + 0.16, y - 0.16, y + 0.16, z0, z0 + 0.12, 0.02)
			bx(t["Gold"], sx * hx - 0.16, sx * hx + 0.16, y - 0.16, y + 0.16, E5 - 0.22, E5 - 0.12, 0.02)
			ell(t["Gold"], (sx * hx, y, E5 - 0.26), 0.13, 0.13, 0.05, 8, 2)  # (the capital's roll)
	bx(t["Paint"], -hx - 0.2, hx + 0.2, YB - 0.2, YF + 0.2, E5 - 0.12, E5 + 0.12, 0.02)
	bx(t["Gold"], -hx - 0.24, hx + 0.24, YB - 0.24, YF + 0.24, E5 + 0.12, E5 + 0.18, 0.01)
	bx(t["Gold"], -hx - 0.21, hx + 0.21, YF + 0.19, YF + 0.22, E5 - 0.04, E5 + 0.04, 0.004)  # (a gold line along the frieze)
	tmp = M()
	G.lat(tmp, [(1.0, 0.0), (0.0, 1.0)], 4, 0, 0, cap_bottom=True, phase=PI / 4)
	ry, hy, hxr = RY, (YF - YB) / 2 + 0.45, hx + 0.45
	zr0, zr1 = E5 + 0.18, R5
	F.put(t["Tiles"], tmp, lambda p: (p[0] * hxr * 1.414, ry + p[1] * hy * 1.414, zr0 + p[2] * (zr1 + 0.15 - zr0)))
	for sx in (-1, 1):  # (gold ridges down the four hips, gold balls at their feet, as the panel's)
		for sy in (-1, 1):
			bar(t["Gold"], (sx * hxr, ry + sy * hy, zr0 + 0.03), (0, ry, zr1 + 0.18), 0.07, 0.07)
			ell(t["Gold"], (sx * hxr, ry + sy * hy, zr0 + 0.08), 0.09, 0.09, 0.09, 6, 3)
	for k in range(1, 4):  # (three rows of tiles round the hip, a little proud)
		f = k / 4
		for a, b in (((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))):
			bar(t["Tiles"], (a[0] * hxr * (1 - f), ry + a[1] * hy * (1 - f), zr0 + (zr1 + 0.15 - zr0) * f + 0.04),
				(b[0] * hxr * (1 - f), ry + b[1] * hy * (1 - f), zr0 + (zr1 + 0.15 - zr0) * f + 0.04), 0.05, 0.06)
	G.lat(t["Gold"], [(0.08, zr1 + 0.1), (0.08, zr1 + 0.2), (0.0, zr1 + 0.45)], 6, 0, ry, cap_bottom=True)
	ell(t["Gold"], (0, ry, zr1 + 0.17), 0.11, 0.11, 0.11, 6, 3)
	for sx in (-1, 1):  # (gold finials on the entablature's front corners)
		G.lat(t["Gold"], [(0.06, E5 + 0.18), (0.06, E5 + 0.26), (0.0, E5 + 0.42)], 6, sx * (hx + 0.1), YF + 0.1, cap_bottom=True)
		ell(t["Gold"], (sx * (hx + 0.1), YF + 0.1, E5 + 0.25), 0.07, 0.07, 0.07, 6, 3)
	for x in (-hx + 0.3, hx - 0.3):
		hang_lantern(t, x, YF, E5 - 0.12, "Gold")
	# counter: white marble, a gold edge, a stone top, gold-lined front panels
	bx(t["Paint"], -L / 2 + 0.05, L / 2 - 0.05, -DEEP + 0.05, -0.05, z0, z0 + TOP - 0.06, 0.02)
	bx(t["Stone"], -L / 2, L / 2, -DEEP, 0.0, z0 + TOP - 0.06, z0 + TOP, 0.015)
	bx(t["Gold"], -L / 2 - 0.01, L / 2 + 0.01, -0.02, 0.01, z0 + TOP - 0.09, z0 + TOP - 0.05, 0.005)
	bx(t["Gold"], -L / 2 + 0.05, L / 2 - 0.05, -0.07, -0.03, z0, z0 + 0.1, 0.005)
	for k in range(6):  # (the front's panels, a gold frame each)
		x = -L / 2 + 0.25 + (L - 0.5) * (k + 0.5) / 6
		for z in (0.3, 0.85):
			bx(t["Gold"], x - 0.3, x + 0.3, -0.06, -0.035, z0 + z, z0 + z + 0.04, 0.004)
		for xx in (x - 0.3, x + 0.26):
			bx(t["Gold"], xx, xx + 0.04, -0.06, -0.035, z0 + 0.3, z0 + 0.89, 0.004)
	shelf(t, -hx + 0.35, hx - 0.35, "Paint", z0, boards=(1.25,), cols=("Teal", "Gold", "Glow"))
	seats = [("stool", x, STOOL_Y, z0) for x in stool_xs(L, 2)]
	for tx in (-1.9, 1.9):
		seats += [("chair", tx - 0.68, TAB_Y, z0, (1, 0)), ("chair", tx + 0.68, TAB_Y, z0, (-1, 0))]
		table(t, tx, TAB_Y, z0, "Paint", "Gold", "Gold", "Gold")
	seats_geom(t, seats, "Tiles", "Gold")
	dress(t, L, stool_xs(L, 2) + [-1.0, 1.0], z0, "Gold", tap="Gold")
	return t, seats


def seats_geom(t, seats, seat, frame):
	for s in seats:
		if s[0] == "stool":
			stool(t, s[1], s[2], s[3], seat, frame)
		else:
			chair(t, s[1], s[2], s[3], s[4], seat, frame)
	return []


VIEW = (0.45, 1.0, 0.7)  # the three-quarter view: front-left, ~32 degrees down
CAM = (0.15, 1.0, 0.72)  # the game's camera: behind and above a player on the guests' side, ~35 degrees down
ROOF_SLOTS = ("Straw", "Tiles", "Canvas", "Teal")
ERAS = {1: era1, 2: era2, 3: era3, 4: era4, 5: era5}
SEATS = {}


def piece(e):
	def run():
		G.COL.update(FIXED)
		G.COL.update(ERA[e])
		t, seats = ERAS[e]()
		SEATS[e] = seats
		for a, b in dict(REMAP, **({"Copper": "Iron"} if e < 4 else {})).items():  # (eras 1-3: copper reads as iron, pewter)
			if a in t:
				F.put(t[b], t.pop(a), lambda p: p)
		out = []
		for col in sorted(t):
			m = t[col]
			if m.v:
				m.v = [(p[0] * S, p[1] * S, p[2] * S) for p in m.v]
				out.append(("InnBar%d_%s" % (e, col), m, (0, 0, 0), col, 35))
		return out
	return run


def stand_ins(e):
	# a 1.75 m grey person beside the counter's left end, and three grey 0.9 m slime blobs on the first seats
	objs = []
	fig = M()
	G.lat(fig, [(0.0, 0.0), (0.18, 0.02), (0.2, 0.9), (0.16, 1.4), (0.0, 1.42)], 10, 0, 0)
	G.ball(fig, (0, 0, 1.58), 0.17, 10, 6)
	fig.v = [(p[0] * S, p[1] * S, p[2] * S) for p in fig.v]
	G.COL["Grey"] = (0.55, 0.55, 0.57)
	objs.append(G.to_object("Person", fig, ((LEN[e] / 2 + 0.6) * S, 1.2 * S, 0), "Grey", 40))
	for k, s in enumerate(SEATS[e][:3]):
		z = s[3] + (STOOL if s[0] == "stool" else CHAIR)
		b = M()
		G.ball(b, (0, 0, 0), 1.0, 10, 6)
		b.v = [((s[1] + p[0] * 0.42) * S, (s[2] + p[1] * 0.42) * S, (z + 0.45 + p[2] * 0.45) * S) for p in b.v]
		objs.append(G.to_object("Blob%d" % k, b, (0, 0, 0), "Grey", 40))
	return objs


def seat_table():
	lines = []
	for e in range(1, 6):
		lines.append("InnBar%d (studs, Roblox axes in the bar's frame: x across, y up, z = back of the bar, guests at -z):" % e)
		for k, s in enumerate(SEATS[e]):
			y = s[3] + (STOOL if s[0] == "stool" else CHAIR)
			if s[0] == "stool":
				face = "faces +Z (the counter)"
			else:
				face = "faces %s (the table)" % ("+X" if s[4][0] > 0 else "-X")
			lines.append("  seat %d %s: x %.2f, y %.2f, z %.2f, %s" % (k + 1, s[0], s[1] * S, y * S, -s[2] * S, face))
		z0 = PATIO if e == 5 else 0
		lines.append("  barkeeper: x 0.00, y %.2f (ground), z %.2f, faces -Z (the guests)" % (z0 * S, -KEEPER_Y * S))
	return lines


def footprint(objs):
	lo, hi = [1e9] * 3, [-1e9] * 3
	for ob in objs:
		for v in ob.data.vertices:
			w = ob.matrix_world @ v.co
			for i in range(3):
				lo[i], hi[i] = min(lo[i], w[i]), max(hi[i], w[i])
	return lo, hi


def lowest_overhead(objs):
	# the lowest point of the roof, awning or parasol (their slots' vertices above 2 m), metres
	z = 1e9
	for ob in objs:
		if ob.name.split("_")[-1] in ROOF_SLOTS:
			for v in ob.data.vertices:
				w = (ob.matrix_world @ v.co).z / S
				if w > 2.0:
					z = min(z, w)
	return z


def sheet():
	# innbar-sheet.png: the reference's five panels on top, our five previews below in the same order
	import numpy as np
	ref = bpy.data.images.load(REF)
	rw, rh = ref.size
	cell = 400
	W = cell * 5
	H2 = int(rh * W / rw)
	ref.scale(W, H2)
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(H2, W, 4)
	out = np.ones((H2 + cell, W, 4), dtype=np.float32)
	out[cell:, :, :] = top
	for e in range(1, 6):
		im = bpy.data.images.load(REVIEW + "innbar-era%d.png" % e)
		im.scale(cell, cell)
		out[0:cell, (e - 1) * cell:e * cell, :] = np.array(im.pixels[:], dtype=np.float32).reshape(cell, cell, 4)
	img = bpy.data.images.new("Sheet", W, H2 + cell, alpha=True)
	img.pixels[:] = out.ravel()
	img.filepath_raw = REVIEW + "innbar-sheet.png"
	img.file_format = "PNG"
	img.save()


def cam_sheet():
	# innbar-cam-sheet.png: the five game-camera previews side by side
	import numpy as np
	cell = 500
	out = np.ones((cell, cell * 5, 4), dtype=np.float32)
	for e in range(1, 6):
		im = bpy.data.images.load(REVIEW + "innbar-cam%d.png" % e)
		im.scale(cell, cell)
		out[:, (e - 1) * cell:e * cell, :] = np.array(im.pixels[:], dtype=np.float32).reshape(cell, cell, 4)
	img = bpy.data.images.new("CamSheet", cell * 5, cell, alpha=True)
	img.pixels[:] = out.ravel()
	img.filepath_raw = REVIEW + "innbar-cam-sheet.png"
	img.file_format = "PNG"
	img.save()


if __name__ == "__main__":
	pieces = [("InnBar%d" % e, piece(e)) for e in range(1, 6)]
	for name, _ in pieces:
		G.FRONT[name] = VIEW
	G.build(pieces, merge=True)
	os.makedirs(REVIEW, exist_ok=True)
	for e in range(1, 6):
		G.clear()
		objs = [G.to_object(n, m, loc, slot, ang) for n, m, loc, slot, ang in piece(e)()]
		lo, hi = footprint(objs)
		tris = sum(sum(len(p.vertices) - 2 for p in ob.data.polygons) for ob in objs)
		print("[innbar] InnBar%d: %d triangles, %d materials, %.2f x %.2f m (across x deep), top %.2f m, lowest overhead edge %.2f m; studs %.1f x %.1f, x %.1f..%.1f, z %.1f..%.1f" % (
			e, tris, len(objs), (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, hi[2] / S, lowest_overhead(objs), hi[0] - lo[0], hi[1] - lo[1], lo[0], hi[0], -hi[1], -lo[1]))
		objs += stand_ins(e)
		F.render_day(objs, REVIEW + "innbar-era%d.png" % e, VIEW)
		F.render_day(objs, REVIEW + "innbar-cam%d.png" % e, CAM)
	lines = seat_table()
	for ln in lines:
		print("[innbar]", ln)
	with open(G.OUT + "innbar_seats.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")
	sheet()
	cam_sheet()
