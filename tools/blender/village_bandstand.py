# The village MUSIC BANDSTAND (an open octagonal gazebo), one closed body per era (the owner's approved sheet
# docs/areas/village-v2/bandstand-ref-sheet.jpg): Bandstand1 .. Bandstand5, worn as `Bandstand{era}` (one mesh a material slot
# `Bandstand{era}_{Paint}`, painted by slot name from BreedingStages PAINT; the pivot is the FRONT-CENTRE of the footprint (the
# front edge of the bottom step) on the ground, the front on Blender +Y = Roblox -Z, as the Inn's and the Town Hall's).
# BUILT WITH THE LANDMARKS' OWN BUILDERS (tools/blender/landmark_bodies.py, imported): Face, lbox / mbox / courses / pblock,
# member + cut_u / cut_v (joints cut flush), rivet with RANK_FACE (timbers by rank, a rivet on the running timber's middle line
# at each joint: dark iron on timber, brass on era 4's iron, gold on era 5), tile_roof + ridge_rolls with the TILE and SLATE
# moulds (one facet of the octagon cut along its two hips, turned eight times), thatch courses in the landmarks' straw look
# (era 1, built round the octagon here: `thatch` is for straight slopes), pipe3 + collar (era 4's copper, port to port),
# cl_column (era 5's marble). The slots are merged into BreedingStages PAINT names by MAP (Egg2 = the blue of eras 2 and 5).
# The sheet, every era: an octagonal raised floor with a plank deck, three front steps between cheeks, eight posts with knee
# braces up to the eave beam, a low X railing between the posts except at the steps, an octagonal roof to a finial ball,
# three lanterns hanging under the eaves, a music stand with an open book and a small drum on the floor.
# Eras: 1 timber + thatch; 2 white posts, blue trim, blue slate; 3 timber posts on grey stone piers and plinth, red tiles;
# 4 dark riveted iron on a red brick plinth, dark slates, copper, two green goo-glass lantern tanks on the front posts;
# 5 white marble columns, gold railing and brackets, blue tiles with gold ribs, a blue crown banner from the front eave.
# ARCHITECTURE (the owner's rules, over the sheet): era 4's sheet runs copper along the roof's hips to the finial: NOT built.
# Each tank's pipes leave its caps through brass flanges (ports): one drops down the tank's side and into the brick plinth's
# corner through a collar, one rises from the top cap and runs along the front eave beam on iron saddles into the other
# tank's top cap (port to port). Every member lands on a member: braces cut on the post's side and the beam's underside.
# REAL SIZE (the orchestrator's brief, metres -> studs at 1 m = 2.86 studs; a player is 1.75 m = 5 studs):
#   octagon 6.5 m across the flats (apothem 3.25 m = 9.30); floor top 0.8 m (2.29)
#   four steps 0.2 m each (0.572; the scale check, 2026-11-24: 0.267 m was a ladder's rise), 0.35 m deep (1.0), 2.2 m wide (6.29), between cheeks
#   posts 0.25 m (0.715) square (era 5 columns 0.35 m = 1.0 across), 2.9 m from the floor to the eave beam (8.29): beam
#     underside 3.7 m (10.58), its top 4.0 m (11.44)
#   knee braces' lowest point 2.25 m over the floor; lanterns' bottom 2.22 m over the floor (headroom over 2.1 m everywhere)
#   railing 0.9 m (2.57) over the floor; roof eaves 0.5 m (1.43) out of the beam; roof apex 7.0 m (20.02); finial top 7.5 m (21.45)
#   music stand 1.2 m (3.43); drum 0.5 m across (1.43), 0.45 m high (1.29)
# Open, so the inside is finished: the deck, the roof's underside (rafters, a hub), all eight sides. Budget 5k-10k triangles.
# Run: tools/blender/village_bandstand.ps1 (BANDSTAND_ONLY=Bandstand1,Bandstand3 builds only those). Out: art/models/granary/
# blender/ (Bandstand{e}.fbx, previews, bandstand_rows.txt, bandstand_sheet.png, bandstand_compare.png).
import json
import math
import os
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import village_townhall as TH  # noqa: E402  (sets LANDMARK_BODIES=NONE; builds nothing on import)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
import granary_pieces as G  # noqa: E402
import landmark_bodies as L  # noqa: E402
from granary_pieces import M  # noqa: E402
from landmark_bodies import (Face, RANK_FACE, SLATE, TILE, cl_column, collar, courses, cut_u, cut_v, lbox, member,  # noqa: E402
	pblock, pipe3, ridge_rolls, rivet, tile_roof)

TILE["scale"] = 1.35  # (finer tiles than the halls': the sheet's octagon shows about six courses a facet)
SLATE["scale"] = 1.05  # (bigger slates: era 4's budget)

PI = math.pi
S = 2.86
TAN = math.tan(PI / 8)
CO = math.cos(PI / 8)
A = 3.25 * S  # the floor's apothem (6.5 m across the flats)
FL = 0.8 * S  # the floor's top
NS = 4  # the steps (the last one is the floor's own edge)
SR, SD, SW = FL / NS, 0.35 * S, 2.2 * S  # a step's rise, depth; the flight's width
AP = A - 0.6  # the posts' line (apothem)
RP = AP / CO  # a post's centre (on the corner)
PW = 0.25 * S  # a post
EVB = FL + 2.9 * S  # the eave beam's underside
EVT = EVB + 0.3 * S  # its top
YAP, YFT = 7.0 * S, 7.5 * S  # the roof's apex, the finial's top
OVH = 0.5 * S  # the eaves out of the beam
TH_ = {1: 1.0, 2: 0.45, 3: 0.45, 4: 0.45, 5: 0.45}
MOULD = {2: SLATE, 3: TILE, 4: SLATE, 5: TILE}
BO = 0.42  # the beam's face out of the post line (main rank); the post's is PW/2 = 0.36
DE = AP + BO + OVH  # the eave's apothem
YSUP = YAP - 0.45  # the slab's top at the apex (the tiles and rolls bring it to YAP)
# (round 2: the eave stands OVER the beam, as the sheet's, so the beam, braces and lanterns are seen under it; a frieze board
# on each side closes the gap between the beam's top and the slab's underside)
YE = EVT + 0.7  # the slab's top at the eave
P = (YSUP - YE) / DE  # the roof's pitch
LB = EVB - 1.95  # the lanterns' bottom
RT = 10.45  # era 4: the tanks' axis (along the front corners' diagonal)
CYS = -(A + NS * SD)  # the octagon's centre from the pivot (the bottom step's front edge)

FIELDS = ("Stone", "Plinth", "Deck", "Post", "Beam", "Brace", "Rail", "Trim", "Roof", "Rib", "Fin", "Iron", "Cap", "Gold",
	"Glass", "Goo", "Copper", "Banner", "Page", "Cover", "Drum", "Skin", "Hoop", "Wall", "Step", "Stand")
MAP = {
	# (2026-11-24: slots by what a part IS, the landmarks' era colours: roof facets Straw (1) / Tiles (2-5) and nothing else,
	# posts, beams, braces Wood, rails, caps, ribs and trims Trim, masonry Stone, era 4's brick plinth Clay)
	1: dict(Stone="Stone", Plinth="Wood", Deck="Wood", Post="Wood", Beam="Wood", Brace="Wood", Rail="Trim", Trim="Trim",
		Roof="Straw", Rib="Straw", Fin="Gold", Cap="Iron", Step="Wood", Hoop="Bark", Stand="Bark"),
	2: dict(Stone="Stone", Plinth="Stone", Deck="Bark", Post="Wood", Beam="Wood", Brace="Wood", Rail="Trim", Trim="Trim",
		Roof="Tiles", Rib="Trim", Fin="Gold", Cap="Trim", Step="Stone", Hoop="Bark", Stand="Bark"),
	3: dict(Stone="Stone", Plinth="Stone", Deck="Bark", Post="Wood", Beam="Wood", Brace="Wood", Rail="Trim", Trim="Trim",
		Roof="Tiles", Rib="Trim", Fin="Gold", Cap="Iron", Step="Stone", Hoop="Bark", Stand="Bark"),
	4: dict(Stone="Stone", Plinth="Clay", Deck="Bark", Post="Wood", Beam="Wood", Brace="Wood", Rail="Trim", Trim="Trim",
		Roof="Tiles", Rib="Trim", Fin="Copper", Cap="Brass", Step="Stone", Hoop="Brass", Stand="Iron"),
	5: dict(Stone="Stone", Plinth="Stone", Deck="Bark", Post="Wood", Beam="Wood", Brace="Gold", Rail="Gold", Trim="Gold",
		Roof="Tiles", Rib="Gold", Fin="Gold", Cap="Gold", Step="Stone", Hoop="Gold", Stand="Gold"),
}
SAME = dict(Iron="Iron", Gold="Gold", Glass="Glow", Goo="Goo", Copper="Copper", Banner="Egg2", Page="Canvas", Cover="Leather",
	Drum="Red", Skin="Canvas", Wall="Paint")
PREVIEW = dict(TH.PREVIEW, White=(0.97, 0.97, 0.95), Red=(0.86, 0.16, 0.16), Canvas=(0.86, 0.8, 0.64), Leather=(0.45, 0.27, 0.15),
	Trim=(0.77, 0.64, 0.43), Egg2=(0.2, 0.36, 0.78))
PREVIEW_ERA = {e: dict(TH.PREVIEW_ERA.get(e, {})) for e in (1, 2, 3, 4, 5)}


def mk():
	return {k: M() for k in FIELDS}


def unit(t):
	# a point on the octagon of apothem 1 at perimeter parameter t (0..8; the corners at the integers, the front side 0..1)
	i, f = int(math.floor(t)) % 8, t - math.floor(t)
	a0, a1 = PI / 2 - PI / 8 + PI / 4 * i, PI / 2 - PI / 8 + PI / 4 * (i + 1)
	return ((math.cos(a0) * (1 - f) + math.cos(a1) * f) / CO, (math.sin(a0) * (1 - f) + math.sin(a1) * f) / CO)


def corner(i, r):
	a = PI / 2 - PI / 8 + PI / 4 * i
	return r * math.cos(a), r * math.sin(a), a


def slab(m, poly, z0, z1):
	# an outline of (x, y) points (anticlockwise seen from above) stood up from z0 to z1
	k = len(poly)
	i = m.add([(x, y, z0) for x, y in poly] + [(x, y, z1) for x, y in poly])
	m.f.append(tuple(range(i + k - 1, i - 1, -1)))
	m.f.append(tuple(range(i + k, i + 2 * k)))
	for j in range(k):
		j2 = (j + 1) % k
		m.f.append((i + j, i + j2, i + k + j2, i + k + j))


def octagon(a):
	return [corner(i, a / CO)[:2] for i in range(8)]


def xprism(m, outline, x0, x1):
	# an outline of (y, z) points stood across x from x0 to x1 (a step's cheek)
	k = len(outline)
	i = m.add([(x0, y, z) for y, z in outline] + [(x1, y, z) for y, z in outline])
	m.f.append(tuple(range(i, i + k)))
	m.f.append(tuple(range(i + 2 * k - 1, i + k - 1, -1)))
	for j in range(k):
		j2 = (j + 1) % k
		m.f.append((i + j, i + j2, i + k + j2, i + k + j))


def side(body, k, r, t):
	# a side's face (u along it, the viewer's left +; v up; n out) at apothem r, side k (0 the front, then anticlockwise
	# seen from above: 1 front-left ... 4 the back)
	ang = PI / 4 * k
	Face(ang, -r * math.sin(ang), r * math.cos(ang)).put(body, t)


def turn(body, src, ang):
	c, s = math.cos(ang), math.sin(ang)
	for k, m in src.items():
		d = body[k]
		i = len(d.v)
		d.v.extend((x * c - y * s, x * s + y * c, z) for x, y, z in m.v)
		d.f.extend(tuple(i + j for j in f) for f in m.f)


# ---------------------------------------------------------------- the floor
def floor(body, era):
	# the core, the plinth's facing on all eight sides, the deck's lip and its planks
	slab(body["Plinth"], octagon(A - 0.2), 0.0, FL - 0.3)
	slab(body["Deck"], octagon(A + 0.12), FL - 0.3, FL - 0.12)
	hs = A * TAN
	for k in range(8):
		t = mk()
		if era == 1:  # (upright boards, a fascia board under the deck's lip)
			n = 5
			for j in range(n):
				u0 = -hs + 2 * hs * j / n
				lbox(t["Plinth"], u0 + 0.04, u0 + 2 * hs / n - 0.04, 0.0, FL - 0.45, -0.3, 0.06, 0.04)
			lbox(t["Beam"], -hs - 0.05, hs + 0.05, FL - 0.7, FL - 0.3, -0.3, 0.2)
		elif era == 2:  # (white boards between blue bands)
			courses(t["Plinth"], -hs, hs, 0.35, FL - 0.4, -0.3, 0.05, 3, 99.0, 0.03, pblock)
			lbox(t["Trim"], -hs - 0.05, hs + 0.05, 0.0, 0.35, -0.3, 0.12)
			lbox(t["Trim"], -hs - 0.05, hs + 0.05, FL - 0.62, FL - 0.3, -0.3, 0.18)
		elif era == 3:  # (grey stone courses under a stone coping)
			courses(t["Plinth"], -hs, hs, 0.0, FL - 0.5, -0.3, 0.08, 2, 2.6, 0.08, pblock)
			lbox(t["Stone"], -hs - 0.1, hs + 0.1, FL - 0.5, FL - 0.25, -0.3, 0.2, 0.04)
		elif era == 4:  # (red brick courses, a stone coping, stone quoins at the corners)
			courses(t["Plinth"], -hs + 0.5, hs - 0.5, 0.0, FL - 0.45, -0.3, 0.05, 4, 3.2, 0.04, pblock)
			lbox(t["Stone"], -hs - 0.1, hs + 0.1, FL - 0.45, FL - 0.22, -0.3, 0.22, 0.04)
			for s in (-1, 1):
				for j in range(3):
					w = 0.8 if j % 2 else 0.55
					lbox(t["Stone"], min(s * hs, s * (hs - w)), max(s * hs, s * (hs - w)),
						j * (FL - 0.45) / 3 + 0.03, (j + 1) * (FL - 0.45) / 3 - 0.03, -0.3, 0.1)  # (square: the budget)
		else:  # (marble ashlar, a gold band under the deck's lip)
			courses(t["Plinth"], -hs, hs, 0.0, FL - 0.5, -0.3, 0.06, 2, 3.6, 0.06, pblock)
			lbox(t["Gold"], -hs - 0.05, hs + 0.05, FL - 0.5, FL - 0.28, -0.3, 0.16)
		side(body, k, A, t)
	# the planks, front to back across the octagon, a groove between each
	n = 20
	for j in range(n):
		y0, y1 = -A - 0.1 + (2 * A + 0.2) * j / n + 0.05, -A - 0.1 + (2 * A + 0.2) * (j + 1) / n - 0.05
		poly = [(-30, y0), (30, y0), (30, y1), (-30, y1)]
		for i in range(8):
			cx, cy, a = corner(i, (A + 0.1) / CO)
			nx, ny = math.cos(a + PI / 8), math.sin(a + PI / 8)  # (the side after corner i: its outward normal)
			# keep the side of side i's line toward the centre
			poly = clip_xy(poly, (cx, cy), (-nx, -ny))
		if len(poly) >= 3:
			slab(body["Deck"], poly, FL - 0.12, FL)


def clip_xy(poly, c, nrm):
	return L.clip(poly, c, nrm)


def steps(body, era):
	# NS steps from the front side, each 0.2 m and 0.35 m deep, filled to the ground; cheeks either side, sloped
	st = body["Step"]
	for k in range(NS):
		y1 = A + (NS - k) * SD
		lbox_x(st, -SW / 2, SW / 2, A - 0.5, y1, 0.0, (k + 1) * SR - (0.08 if era in (2, 5) else 0.0))
		if era == 2:  # (blue treads)
			lbox_x(body["Trim"], -SW / 2, SW / 2, y1 - SD, y1, (k + 1) * SR - 0.08, (k + 1) * SR + 0.02)
		if era == 5:  # (a gold nosing on each tread)
			lbox_x(body["Gold"], -SW / 2, SW / 2, y1 - 0.25, y1 + 0.03, (k + 1) * SR - 0.08, (k + 1) * SR + 0.02)
			lbox_x(body["Step"], -SW / 2, SW / 2, y1 - SD, y1 - 0.25, (k + 1) * SR - 0.08, (k + 1) * SR)
	ch = body["Beam"] if era in (1, 4) else body["Step"]
	for s in (-1, 1):
		x0, x1 = s * SW / 2, s * (SW / 2 + 0.75)
		xprism(ch, [(A - 0.5, 0.0), (A + NS * SD + 0.15, 0.0), (A + NS * SD + 0.15, SR + 0.35), (A + 0.1, FL + 0.35), (A - 0.5, FL + 0.35)],
			min(x0, x1), max(x0, x1))
		if era == 4:
			rivet_m(body, (s * (SW / 2 + 0.75) + s * 0.0, A + 2.6, 1.6), (s, 0, 0))
		if era == 5:
			lbox_x(body["Gold"], min(x0, x1) - 0.05, max(x0, x1) + 0.05, A - 0.5, A + 0.4, FL + 0.35, FL + 0.5)


def lbox_x(m, x0, x1, y0, y1, z0, z1):
	G.box(m, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)))


def rivet_m(body, p, d, r=0.17, slot="Cap"):
	G.stud(body[slot], p, d, r)


# ---------------------------------------------------------------- the frame
def posts(body, era):
	# eight posts on the corners (era 3 on stone piers to the railing's top; era 4 on stone blocks; era 5 marble columns)
	for i in range(8):
		x, y, a = corner(i, RP)
		if era == 5:
			cl_column(body["Post"], body["Gold"], x, -y, FL, EVB, 0.5, 12, 0.0)
			continue
		foot = FL
		if era == 3:
			G.cbox(body["Stone"], (x, y, (FL + 2.75) / 2), (1.3, 1.3, FL + 2.75), 0.08, a)
			G.cbox(body["Stone"], (x, y, FL + 2.9), (1.5, 1.5, 0.3), 0.06, a)
			foot = FL + 3.05
		if era == 4:
			G.box(body["Stone"], (x, y, FL + 0.3), (1.15, 1.15, 0.6), a)
			foot = FL + 0.6
		G.cbox(body["Post"], (x, y, (foot + EVB) / 2), (PW, PW, EVB - foot), 0.05, a)
		if era == 2:  # (a blue foot and a blue collar under the beam)
			G.cbox(body["Trim"], (x, y, FL + 0.18), (PW + 0.2, PW + 0.2, 0.36), 0.03, a)
			G.cbox(body["Trim"], (x, y, EVB - 0.3), (PW + 0.16, PW + 0.16, 0.3), 0.03, a)


def frame_side(body, era, k):
	# a side's eave beam (main rank, proudest), two knee braces (brace rank, deepest) cut flush on the post's side and the
	# beam's underside, a rivet on the running timber's middle line where each lands; the railing unless the front
	t = mk()
	h = AP * TAN  # the corner's u
	pu = h - PW / 2 - 0.05  # the post's inner side
	b = t["Beam"]
	lbox(b, -h - 0.2, h + 0.2, EVB, EVT, -0.36, BO, 0.04)
	yfr = ysurf(AP + BO) - TH_[era] * math.hypot(1, P) + 0.15  # (the frieze up to the slab's underside)
	lbox(t["Beam" if era != 2 else "Trim"], -h - 0.1, h + 0.1, EVT - 0.05, yfr, -0.25, BO - 0.1)
	rk = "Cap"
	fb = BO * RANK_FACE["brace"]
	if era == 5:
		lbox(t["Gold"], -h - 0.2, h + 0.2, EVT - 0.25, EVT - 0.1, -0.36, BO + 0.08)
		lbox(t["Gold"], -h - 0.2, h + 0.2, EVB, EVB + 0.12, -0.36, BO + 0.04)
		for s in (-1, 1):  # (gold scroll brackets: a quarter arc of short pieces from the column's capital to the beam)
			R = 1.6
			cu, cv = s * (pu - R), EVB - R
			pts = [(cu + s * R * math.cos(q * PI / 2 / 4), cv + R * math.sin(q * PI / 2 / 4)) for q in range(5)]
			for p0, p1 in zip(pts, pts[1:]):
				member(t["Gold"], p0, p1, 0.26, -0.1, 0.1)
			G.ball(t["Gold"], (s * (pu - 0.45), 0.0, EVB - 0.45), 0.2, 6, 3)
	else:
		for s in (-1, 1):
			lo = (s * pu, EVB - 1.85)
			hi = (s * (pu - 1.85), EVB)
			member(t["Brace"], (lo[0] + s * 0.4, lo[1] - 0.4), (hi[0] - s * 0.4, hi[1] + 0.4), 0.5, -fb - 0.06, fb + 0.06,
				[cut_u(s * pu, -s), cut_v(EVB, -1)])
			if era in (1, 3, 4):
				rivet(t, s * (pu - 1.75), (EVB + EVT) / 2, BO - 0.01, 0.16, rk)  # (on the beam's middle line over the brace's head)
			if era == 2:  # (blue square plates over the beam-post joints)
				lbox(t["Trim"], s * h - 0.55, s * h + 0.55, EVB - 0.1, EVT + 0.05, BO - 0.05, BO + 0.06)
		if era in (1, 3, 4):
			for s in (-1, 1):
				rivet(t, s * h, (EVB + EVT) / 2, BO - 0.01, 0.18, rk)  # (where the beam lands on the post)
	if k != 0:
		railing(t, era, h - (0.7 if era == 3 else 0.45 if era == 5 else PW / 2))
	side(body, k, AP, t)
	# the knee braces' feet on the posts carry a rivet on the post's middle line (built in Blender axes: the post is the corner)
	if era in (1, 3, 4):
		for i in (k, k + 1):  # (side k runs from corner k to corner k + 1)
			x, y, a = corner(i % 8, RP)
			dx, dy = math.cos(a), math.sin(a)
			rivet_m(body, (x + dx * PW / 2, y + dy * PW / 2, EVB - 1.85), (dx, dy, 0), 0.15, rk)


def railing(t, era, uh):
	# a rail 0.9 m high: a bottom rail, a top rail, a middle post, an X in each half cut flush on the rails and posts; a rivet
	# on each X's crossing (eras 1, 4), a gold ball there (era 5)
	rl = t["Trim"] if era == 2 else t["Rail"]
	v0, v1 = FL + 0.25, FL + 0.55
	w0, w1 = FL + 2.27, FL + 2.57
	lbox(rl, -uh, uh, v0, v1, -0.16, 0.16, 0.03)
	lbox(rl, -uh, uh, w0, w1, -0.22, 0.22, 0.03)
	xs = t["Rail"] if era != 2 else t["Brace"]
	lbox(xs, -0.18, 0.18, v1, w0, -0.12, 0.12)
	for a, c in ((-uh, -0.18), (0.18, uh)):
		for p, q in (((a, v1), (c, w0)), ((a, w0), (c, v1))):
			du, dv = q[0] - p[0], q[1] - p[1]
			member(xs, (p[0] - du * 0.2, p[1] - dv * 0.2), (q[0] + du * 0.2, q[1] + dv * 0.2), 0.22, -0.07, 0.07,
				[cut_u(a, 1), cut_u(c, -1), cut_v(v1, 1), cut_v(w0, -1)])
		um, vm = (a + c) / 2, (v1 + w0) / 2
		if era in (1, 3):
			rivet(t, um, vm, 0.07, 0.12, "Cap")
		if era == 5:
			G.ball(t["Gold"], (um, 0.0, vm), 0.22, 6, 3)


# ---------------------------------------------------------------- the roof
def ysurf(d):
	return YSUP - P * d


def roof(body, era):
	th = TH_[era]
	if era == 1:
		straw(body, th)
	else:
		mould = MOULD[era]
		for k in range(8):
			t = mk()
			tile_roof(t["Roof"], "x", (-DE, YE), (0.0, YSUP), -DE * TAN - 0.3, DE * TAN + 0.3, th,
				cut=lambda p: abs(p) * TAN + 0.02, cut0=lambda p: -abs(p) * TAN - 0.02, mould=mould)
			turn(body, t, PI / 4 * k)
		rib = body["Rib"]
		for i in range(8):
			x, y, a = corner(i, DE / CO)
			if era in (4, 5):  # (iron or gold ribs over the hips; era 4 brass rivets along them)
				r = 0.32 if era == 4 else 0.36
				L.roll(rib, (x, y, YE + 0.25), (0.0, 0.0, YSUP + 0.3), r, 6)
			else:
				ridge_rolls(rib, (x, YE + 0.3, -y), (0.0, YSUP + 0.3, 0.0), mould=mould)
		# the fascia round the eaves under the slab's edge
		fas = body["Gold" if era == 5 else "Beam" if era != 2 else "Trim"]
		for i in range(8):
			p, q = corner(i, (DE - 0.05) / CO), corner(i + 1, (DE - 0.05) / CO)
			G.bar(fas, (p[0], p[1], YE - th - 0.25), (q[0], q[1], YE - th - 0.25), 0.3, 0.55)
			if False:  # (era 4's fascia rivets: left out for the budget)
				for f in (0.5,):
					x, y = p[0] + (q[0] - p[0]) * f, p[1] + (q[1] - p[1]) * f
					a = math.atan2(y, x)
					rivet_m(body, (x + 0.15 * math.cos(a), y + 0.15 * math.sin(a), YE - th - 0.25), (math.cos(a), math.sin(a), 0), 0.12)
	# the underside: a rafter up each hip from the post's top and one up each side's middle from the beam, to a hub
	under = th * math.hypot(1, P)
	for i in range(8):
		x, y, a = corner(i, RP)
		d0 = AP
		g = G.bar
		g(body["Beam"], (x, y, ysurf(d0) - under - 0.25), (x * 0.08, y * 0.08, ysurf(AP * 0.08) - under - 0.25), 0.45, 0.5)
		a2 = a + PI / 8
		mx, my = AP * math.cos(a2), AP * math.sin(a2)
		g(body["Beam"], (mx, my, ysurf(AP) - under - 0.22), (mx * 0.1, my * 0.1, ysurf(AP * 0.1) - under - 0.22), 0.35, 0.4)
	G.lat(body["Beam"], [(0.0, ysurf(0) - under - 1.5), (1.0, ysurf(0) - under - 1.2), (1.1, ysurf(0) - under - 0.3), (0.0, ysurf(0) - under)],
		8, 0, 0, phase=PI / 8)
	# the finial: a collar on the apex, a neck, the ball, a small spike to 7.5 m
	f = body["Fin"]
	G.lat(f, [(0.0, YSUP - 0.2), (0.75, YSUP - 0.2), (0.6, YSUP + 0.35), (0.25, YSUP + 0.5), (0.22, YFT - 1.4)], 8, 0, 0)
	G.ball(f, (0, 0, YFT - 0.95), 0.6, 10, 6)
	G.lat(f, [(0.0, YFT - 0.4), (0.12, YFT - 0.4), (0.0, YFT)], 6, 0, 0)


def straw(body, th):
	# era 1: an octagonal straw slab and four hanging courses round it (the sheet's tiers), a rounded roll along the eaves,
	# a straw knob under the finial; built round the octagon's perimeter with a ragged foot (every other point hangs lower)
	r = body["Roof"]
	n_out = math.hypot(1, P)
	ye = YE
	G.lat(r, [(0.0, YSUP - th * n_out - 0.3), (DE / CO, ye - th * n_out), (DE / CO, ye), (0.0, YSUP)], 8, 0, 0, phase=PI / 8)
	rows = 4
	per = 6  # (points a side)
	for k in range(rows):
		d0 = DE * (1 - k / rows) + (0.3 if k == 0 else 0.0)
		d1 = max(0.6, DE * (1 - (k + 1) / rows) - 0.6)
		lip = 1.25 if k else 0.9  # (bold hanging tiers, as the sheet's)
		secs = []
		for j in range(8 * per + 1):
			t = j / per
			ux, uy = unit(t)
			jag = (0.45 if j % 2 else 0.1) + 0.12 * ((j * 7 + k * 3) % 5) / 4
			prof = [(d1, ysurf(d1) - 0.1), (d1 + 0.2, ysurf(d1) + 0.15), (d0 - 0.4, ysurf(d0 - 0.4) + lip),
				(d0 + 0.15, ysurf(d0) + 0.05 - jag), (d0 - 0.5, ysurf(d0 - 0.5) - 0.2)]
			secs.append([(ux * d, uy * d, y) for d, y in prof])
		G.sweep(r, secs, cap_end=False)
	# the rounded eave roll
	secs = []
	for j in range(8 * 3 + 1):
		ux, uy = unit(j / 3)
		c = (DE + 0.05, ye - th * 0.6)
		secs.append([(ux * (c[0] + 0.55 * math.cos(q)), uy * (c[0] + 0.55 * math.cos(q)), c[1] + 0.55 * math.sin(q)) for q in
			(G.TAU * i / 6 for i in range(6))])
	G.sweep(r, secs, cap_end=False)
	G.lat(r, [(0.0, YSUP - 1.4), (1.6, YSUP - 1.0), (1.2, YSUP - 0.1), (0.0, YSUP + 0.1)], 8, 0, 0, phase=PI / 8)


# ---------------------------------------------------------------- lanterns, banner, tanks, the stand and the drum
def lantern(body, era, x, y):
	# a lantern hanging from the beam's underside: a hook, a cap, four corner posts round the glowing glass, a foot; its
	# bottom 2.22 m over the floor
	fr = body["Gold" if era == 5 else "Iron"]
	G.bar(fr, (x, y, EVB + 0.05), (x, y, EVB - 0.45), 0.12, 0.12)
	G.lat(fr, [(0.0, EVB - 0.45), (0.25, EVB - 0.45), (0.88, EVB - 0.75), (0.88, EVB - 0.85), (0.0, EVB - 0.85)], 4, x, y, phase=PI / 4)
	G.lat(body["Glass"], [(0.0, EVB - 1.75), (0.6, EVB - 1.75), (0.66, EVB - 1.3), (0.6, EVB - 0.85), (0.0, EVB - 0.85)], 8, x, y)
	for q in range(4):
		a = PI / 4 + PI / 2 * q
		px, py = x + 0.6 * math.cos(a), y + 0.6 * math.sin(a)
		G.bar(fr, (px, py, EVB - 1.75), (px, py, EVB - 0.85), 0.11, 0.11)
	G.lat(fr, [(0.0, LB), (0.68, LB), (0.75, EVB - 1.75), (0.0, EVB - 1.75)], 4, x, y, phase=PI / 4)


def lanterns(body, era):
	# three: the front-left and front-right sides' middles and the front's (era 5: the back's, the banner hangs at the front)
	for k in ((1, 7, 0) if era != 5 else (1, 7, 4)):
		a = PI / 2 + PI / 4 * k
		lantern(body, era, AP * math.cos(a), AP * math.sin(a))


def banner(body):
	# era 5: a blue banner from a gold rod under the front eave's fascia (out where the roof's edge does not hide it), a point
	# at its foot, a gold crown on it
	t = mk()
	n = 0.0
	top, w = YE - TH_[5] - 0.55, 0.95
	foot = FL + 2.12 * S  # (its point 2.12 m over the floor and the top step under it: headroom over 2.1 m)
	lbox(t["Gold"], -w - 0.3, w + 0.3, top - 0.2, top + 0.05, n, n + 0.25)
	for s in (-1, 1):
		G.ball(t["Gold"], (s * (w + 0.35), n + 0.12, top - 0.08), 0.16, 6, 3)
	G.prism(t["Banner"], [(w, top - 0.2), (-w, top - 0.2), (-w, foot + 0.7), (0, foot), (w, foot + 0.7)], n + 0.05, n + 0.2)
	cy = (top + foot) / 2 + 0.25
	G.prism(t["Gold"], [(-0.55, cy - 0.4), (0.55, cy - 0.4), (0.65, cy + 0.45), (0.3, cy + 0.1), (0, cy + 0.55), (-0.3, cy + 0.1),
		(-0.65, cy + 0.45)], n + 0.2, n + 0.3)
	lbox(t["Gold"], -w, w, foot + 0.7, foot + 0.82, n + 0.2, n + 0.26)
	side(body, 0, DE - 0.6, t)
	for s in (-1, 1):  # (the rod's two hangers up to the fascia)
		G.bar(body["Gold"], (s * (w + 0.35), DE - 0.48, top - 0.1), (s * (w + 0.35), DE - 0.48, YE - TH_[5] - 0.1), 0.1, 0.1)
	return foot


def tanks(body):
	# era 4: a goo-glass lantern tank on each front post (iron caps, green goo behind iron bars, held to the post by two iron
	# arms); its ports are brass flanges on its caps. A pipe leaves each bottom cap, drops beside the plinth's corner and turns
	# into the brick through a brass collar; one pipe joins the two top caps along the front eave beam on iron saddles.
	cu, ir, br = body["Copper"], body["Iron"], body["Cap"]
	g0, g1 = FL + 3.8, FL + 6.8
	for i in (0, 1):  # (the front side's two corners)
		x0, y0, a = corner(i, RP)
		x, y, _ = corner(i, RT)
		dx, dy = math.cos(a), math.sin(a)
		G.lat(ir, [(0.0, g0 - 0.6), (0.55, g0 - 0.6), (0.8, g0 - 0.3), (0.8, g0), (0.0, g0)], 10, x, y)
		G.lat(body["Goo"], [(0.0, g0), (0.62, g0), (0.62, g1), (0.0, g1)], 10, x, y)
		for q in range(6):
			b = G.TAU * q / 6
			G.bar(ir, (x + 0.68 * math.cos(b), y + 0.68 * math.sin(b), g0), (x + 0.68 * math.cos(b), y + 0.68 * math.sin(b), g1), 0.1, 0.1)
		G.lat(ir, [(0.0, g1), (0.8, g1), (0.8, g1 + 0.3), (0.5, g1 + 0.65), (0.0, g1 + 0.7)], 10, x, y)
		for z in (g1 + 0.15,):
			for q in range(3):
				b = G.TAU * q / 3 + PI / 2
				rivet_m(body, (x + 0.8 * math.cos(b), y + 0.8 * math.sin(b), z), (math.cos(b), math.sin(b), 0), 0.1)
		for z in (g0 + 0.5, g1 - 0.5):  # (the arms to the post)
			G.bar(ir, (x - dx * 0.6, y - dy * 0.6, z), (x0, y0, z), 0.22, 0.22)
			G.bar(ir, (x0 - 0.1 * dx, y0 - 0.1 * dy, z), (x0 + dx * 0.45, y0 + dy * 0.45, z), 0.5, 0.5)
		# down: from the bottom cap's port to the plinth's corner
		xc, yc, _ = corner(i, A / CO)
		pipe3(cu, [(x, y, g0 - 0.6), (x, y, 1.1), (xc + dx * 0.05, yc + dy * 0.05, 1.1)], 0.24, 0.6, 8)
		collar(br, (x, y, g0 - 0.62), (x, y, 0.0), 0.36, 0.2, 8)
		collar(br, (xc + dx * 0.12, yc + dy * 0.12, 1.1), (x, y, 1.1), 0.38, 0.22, 8)
		collar(br, (x, y, g0 - 2.2), (x, y, 0.0), 0.3, 0.16, 8)
	# up: from each top cap's port, up to the beam's line and along the front beam's face
	xa, ya, _ = corner(0, RT)
	z = EVB - 0.3  # (just under the beam's face line: the roof's underside is 10.7 over the pipe's line)
	pipe3(cu, [(xa, ya, g1 + 0.7), (xa, ya, z), (-xa, ya, z), (-xa, ya, g1 + 0.7)], 0.24, 0.6, 8)
	for s in (-1, 1):
		collar(br, (s * xa, ya, g1 + 0.72), (s * xa, ya, z), 0.36, 0.2, 8)
	for x in (-1.6, 1.6):  # (iron saddles from the pipe to the beam's face)
		G.bar(ir, (x, AP + BO - 0.05, z), (x, ya + 0.05, z), 0.35, 0.6)
		rivet_m(body, (x, ya + 0.27, z), (0, 1, 0), 0.12)
	return ya, z


def stand_and_drum(body, era):
	# the music stand (1.2 m) on the viewer's left with an open book; the drum (0.5 m across) on the right
	sx, sy = 2.0, -1.4
	st = body["Stand"]
	for q in range(3):
		b = PI / 2 + G.TAU * q / 3
		G.bar(st, (sx + 0.95 * math.cos(b), sy + 0.95 * math.sin(b), FL), (sx, sy, FL + 1.3), 0.12, 0.12)
	top = FL + 1.2 * S
	G.bar(st, (sx, sy, FL + 1.2), (sx, sy, top - 0.7), 0.14, 0.14)
	# the desk tilted back 30 degrees toward the front (+y), 0.6 m wide, 0.42 m high
	tilt = math.radians(30)
	h, w = 1.2, 0.86
	cz = top - h / 2 * math.cos(tilt)

	def dp(u, v, n):  # (desk axes: u across, v up its face, n out of it toward the front)
		return (sx + u, sy + v * math.sin(tilt) + n * math.cos(tilt) - 0.1, cz + v * math.cos(tilt) - n * math.sin(tilt))

	G.sweep(st, [[dp(u, v, n) for v, n in ((-h / 2, -0.06), (-h / 2, 0.06), (h / 2, 0.06), (h / 2, -0.06))] for u in (-w, w)])
	G.sweep(st, [[dp(u, v, n) for v, n in ((-h / 2 - 0.12, -0.06), (-h / 2 - 0.12, 0.25), (-h / 2 + 0.05, 0.25), (-h / 2 + 0.05, -0.06))]
		for u in (-w, w)])
	# the book: a cover, two pages bowed up from the spine
	G.sweep(body["Cover"], [[dp(u, v, n) for v, n in ((-0.5, 0.06), (-0.5, 0.12), (0.5, 0.12), (0.5, 0.06))] for u in (-0.78, 0.78)])
	for s in (-1, 1):
		G.sweep(body["Page"], [[dp(u, v, n) for v, n in ((-0.45, 0.12), (-0.45, 0.16 + bow), (0.45, 0.16 + bow), (0.45, 0.12))]
			for u, bow in ((0.0, 0.02), (s * 0.35, 0.16), (s * 0.72, 0.06))])
	# the drum: a red shell between two hoops, a canvas head, cords in a zigzag
	dx, dy, r, hh = -2.3, -1.0, 0.715, 1.29
	G.lat(body["Drum"], [(0.0, FL), (r, FL), (r * 1.03, FL + hh / 2), (r, FL + hh), (0.0, FL + hh)], 12, dx, dy)
	G.lat(body["Skin"], [(0.0, FL + hh), (r - 0.02, FL + hh), (r - 0.02, FL + hh + 0.04), (0.0, FL + hh + 0.04)], 12, dx, dy)
	for z0 in (FL, FL + hh - 0.2):
		G.lat(body["Hoop"], [(r + 0.05, z0), (r + 0.09, z0 + 0.04), (r + 0.09, z0 + 0.18), (r + 0.05, z0 + 0.22)], 12, dx, dy,
			cap_bottom=False, loop=True)
	for q in range(8):
		a0, a1 = G.TAU * q / 8, G.TAU * (q + 0.5) / 8
		G.bar(body["Skin"], (dx + (r + 0.06) * math.cos(a0), dy + (r + 0.06) * math.sin(a0), FL + 0.22),
			(dx + (r + 0.06) * math.cos(a1), dy + (r + 0.06) * math.sin(a1), FL + hh - 0.2), 0.06, 0.06)
		G.bar(body["Skin"], (dx + (r + 0.06) * math.cos(a1), dy + (r + 0.06) * math.sin(a1), FL + hh - 0.2),
			(dx + (r + 0.06) * math.cos(a0 + G.TAU / 8), dy + (r + 0.06) * math.sin(a0 + G.TAU / 8), FL + 0.22), 0.06, 0.06)


# ---------------------------------------------------------------- the bandstand
INFO = {}


def bandstand(era):
	mp = MAP[era]
	for pn, c in PREVIEW.items():
		G.COL[pn] = c
	for pn, c in PREVIEW_ERA.get(era, {}).items():
		G.COL[pn] = c
	body = mk()
	floor(body, era)
	steps(body, era)
	posts(body, era)
	for k in range(8):
		frame_side(body, era, k)
	roof(body, era)
	lanterns(body, era)
	stand_and_drum(body, era)
	if era == 5:
		INFO["banner_foot"] = banner(body)
	if era == 4:
		INFO["pipe"] = tanks(body)
	out = {}
	for fld in FIELDS:
		m = body[fld]
		if not m.v:
			continue
		pn = mp.get(fld) or SAME[fld]
		tgt = out.setdefault(pn, M())
		i = len(tgt.v)
		tgt.v.extend((p[0], p[1] + CYS, p[2]) for p in m.v)
		tgt.f.extend(tuple(i + j for j in f) for f in m.f)
	return [("Bandstand%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("Bandstand%d" % e, (lambda e=e: bandstand(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("BANDSTAND_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]


def up(name, objs):
	for ob in objs:
		G.tiles_up(ob)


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
		print("[bandstand] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, z %.2f .. %.2f m, foot y %.3f, slots %s" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[2] / S, hi[2] / S, lo[1] / S,
			",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	under_front = ysurf(AP + BO) - TH_[2] * math.hypot(1, P)
	print("[bandstand] brief (m): across flats %.2f, floor %.2f, step rise %.3f depth %.2f width %.2f, post %.2f, floor to beam %.2f, "
		"beam top %.2f, brace low over floor %.2f, lantern bottom over floor %.2f, railing %.2f, eave overhang %.2f, eave edge %.2f, "
		"roof apex slab %.2f (+tiles ~%.2f), finial top %.2f, stand %.2f, drum %.2f, pitch %.3f (%.1f deg)" % (
			2 * A / S, FL / S, SR / S, SD / S, SW / S, PW / S, (EVB - FL) / S, EVT / S, (EVB - 1.85 - FL) / S, (LB - FL) / S, 2.57 / S,
			OVH / S, YE / S, YSUP / S, YAP / S, YFT / S, 1.2, 0.5, P, math.degrees(math.atan(P))))
	if "banner_foot" in INFO:
		print("[bandstand] era 5 banner point over floor %.2f m" % ((INFO["banner_foot"] - FL) / S))
	if "pipe" in INFO:
		ya, z = INFO["pipe"]
		print("[bandstand] era 4 pipe along the beam at y %.2f z %.2f (top %.2f), roof slab underside there %.2f" % (
			ya, z, z + 0.24, ysurf(ya + 0.24) - TH_[4] * math.hypot(1, P)))
	print("[bandstand] roof underside at the beam's face %.2f vs beam top %.2f (studs)" % (under_front, EVT))
	if not ONLY:
		with open(G.OUT + "bandstand_rows.txt", "w") as fh:
			fh.write("\n".join(lines) + "\n")


def sheet():
	# the five eras from the front and a little above (3 over 2, as the owner's sheet), each with a 1.75 m figure beside the
	# steps, one scale for all; then the owner's sheet over ours (bandstand_compare.png)
	import numpy as np
	cells = []
	for name, fn in PIECES:
		G.clear()
		objs = [G.to_object(n, m, loc, slot, ang) for n, m, loc, slot, ang in fn()]
		fig = M()
		G.lat(fig, [(0.0, 0.0), (0.18, 0.02), (0.2, 0.9), (0.16, 1.4), (0.0, 1.42)], 10, 0, 0)
		G.ball(fig, (0, 0, 1.58), 0.17, 10, 6)
		fig.v = [(p[0] * S, p[1] * S, p[2] * S) for p in fig.v]
		G.COL["Skin"] = (0.2, 0.3, 0.75)
		objs.append(G.to_object("Figure", fig, (SW / 2 + 3.0, 0.5, 0), "Skin", 40))
		sc = bpy.context.scene
		d = Vector((0, 1.0, 0.14)).normalized()
		cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
		sc.collection.objects.link(cam)
		cam.data.type = "ORTHO"
		cam.data.ortho_scale = 28.0
		cam.location = Vector((0, CYS, 10.5)) + d * 150
		cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
		cam.data.clip_end = 1000
		sc.camera = cam
		w = bpy.data.worlds.new("W")
		w.color = (0.78, 0.78, 0.8)
		sc.world = w
		sc.render.engine = "BLENDER_WORKBENCH"
		sc.display.shading.color_type = "MATERIAL"
		sc.display.shading.light = "STUDIO"
		sc.display.shading.show_shadows = True
		sc.view_settings.view_transform = "Standard"
		sc.render.resolution_x = sc.render.resolution_y = 600
		path = G.OUT + name + "_cell.png"
		sc.render.filepath = path
		bpy.ops.render.render(write_still=True)
		im = bpy.data.images.load(path)
		cells.append(np.array(im.pixels[:], dtype=np.float32).reshape(600, 600, 4))
	if len(cells) != 5:
		return
	c = 600
	out = np.ones((2 * c, 3 * c, 4), dtype=np.float32)
	for i, a in enumerate(cells[:3]):
		out[c:, i * c:(i + 1) * c] = a
	for i, a in enumerate(cells[3:]):
		x = c // 2 + i * c
		out[:c, x:x + c] = a
	img = bpy.data.images.new("Sheet", 3 * c, 2 * c, alpha=True)
	img.pixels[:] = out.ravel()
	img.filepath_raw = G.OUT + "bandstand_sheet.png"
	img.file_format = "PNG"
	img.save()
	ref = bpy.data.images.load("C:/Roblox 3rd game/docs/areas/village-v2/bandstand-ref-sheet.jpg")
	ref.scale(3 * c, 2 * c)
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(2 * c, 3 * c, 4)
	both = np.ones((4 * c, 3 * c, 4), dtype=np.float32)
	both[2 * c:] = top
	both[:2 * c] = out
	img = bpy.data.images.new("Compare", 3 * c, 4 * c, alpha=True)
	img.pixels[:] = both.ravel()
	img.filepath_raw = G.OUT + "bandstand_compare.png"
	img.file_format = "PNG"
	img.save()


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.12), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True, cut=up)
	report()
	sheet()
