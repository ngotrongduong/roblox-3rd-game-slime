# The Hamlet's KEEPER'S COTTAGE, one closed body per era (the owner, 2026-11-24, from docs/areas/village-v2/cottage-ref-sheet.jpg):
# Cottage1 .. Cottage5, worn as `Cottage{era}` through BreedingStages.wear (one mesh a material slot `Cottage{era}_{Slot}`, painted
# by slot name from BreedingStages PAINT; the pivot is the FRONT-CENTRE of the footprint on the ground, the front on Blender +Y =
# Roblox -Z, as the landmarks').
# BUILT WITH THE LANDMARKS' OWN BUILDERS (the owner, 2026-11-24: "why not build them with the same structure as the old buildings"):
# everything below is made by tools/blender/landmark_bodies.py's functions, imported (not copied): Face (a wall seen from outside),
# lbox / mbox / wall / courses / pblock / planks (blocks and walls), window (the landmarks' arched four-pane window in its frame),
# plank_door, thatch + roll (era 1's straw, as the Kitchen's and the Breeding House's), tile_roof + verge_tiles + ridge_rolls with
# the TILE and SLATE moulds (eras 2 to 5, item 27), gable_wall + rafter_pair (a gable under its roof), member / tbrace / rivet with
# RANK_FACE (timbers by rank, flush joints, a rivet at the joints of a gable, items 24 and 25), pipe3 + collar (era 4's copper),
# cl_pilaster + cl_entablature (era 5's marble). Their slots are the landmarks' (Stone Wall Lower Beam Board Roof Frame Glass
# Shutters Chimney Cap Gold Iron); at the end each one is merged into the BreedingStages PAINT name the game paints it with
# (MAP below), because BreedingStages.wear only paints PAINT's names: Wood, Straw, Paint, Stone, Bark, Glow, Leaf, Bloom, Iron, Tiles,
# Egg2, Clay, Copper, Goo, Glass, Steel, Brass, Marble, Gold. Egg2 is the BLUE of eras 2 and 5 (trim, roof, banner): the game gives
# it a deep blue per era through `own` (VillageFarm.COTTAGE_OWN).
# Eras: 1 thatch, brown timber frame, cream plaster; 2 white boards, blue frames and slate roof; 3 stone ground, half-timbered gable,
# red tiles, a dormer; 4 red brick, dark riveted iron, copper pipes, a green-goo glass bay (right) and tank (left); 5 white marble,
# gold trim, blue roof, a round turret (right) with a blue cone and a banner. All: a door in the middle under a small gabled porch
# with a lantern, arched windows either side, one window in the front gable, flower boxes, the chimney on the left.
# REAL SIZE (metres; a player is 1.75 m = 5 studs, 1 m = 2.86 studs; the owner's brief, not measured from the sheet). Studs below:
#   body 8.0 m wide (x +-11.44) x 10.0 m deep (z 0 .. 28.6 from the front), the ground walls 3.4 m (9.72), a tall FRONT GABLE 6.4 m
#   wide (x +-9.15) running the whole depth to a ridge of 9.0 m (25.74 with the ridge roll), crossed by a lower roof along x (its
#   ridge 6.6 m underneath, 19.3 on top: the sheet's side roofs sit lower), eaves no wider than 9.7 m, the chimney top 10.5 m
#   (30.0; 3.6 x 3.4 studs, outside the left wall), the door 3.6 studs (1.26 m) wide and 6.9 (2.4 m) high on a 0.5 step, the ground
#   windows 2.9 x 4.15 (1.0 x 1.45 m) with the sill at 2.7 (0.95 m), the porch 11.2 wide (3.9 m) and 5.3 out (1.85 m), its eaves 7.3
#   (2.55 m) and ridge 10.15 (3.55 m) underneath, its lantern's foot at 7.5 (2.62 m), the flower boxes 1.0 out under the sills.
# The woodpile, bench and bushes of the sheet are NOT part of the body. Closed house, no inside; sides finished, back wall plain.
# Run: tools/blender/hamlet_cottage.ps1. Out: art/models/granary/blender/ (+ cottage_rows.txt: the Config.LibraryKit rows).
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
from landmark_bodies import (Face, T, RANK_FACE, SLATE, TILE, cl_entablature, cl_pilaster, collar, courses, cut_u, cut_v,  # noqa: E402
	gable_wall, lbox, mbar, mbox, member, pblock, pipe3, plank_door, rafter_pair, rivet, roll, ridge_rolls, rnd, tbrace, thatch,
	tile_roof, verge_tiles, wall, window)

PI = math.pi
S = 2.86
SLATE["scale"] = TILE["scale"] = 0.85  # (a model stud is a game stud: a tile 3.8 x 3.5, coarser than the Granary's to keep a small house's budget)

HW, Z0, Z1, ZC = 11.44, 0.0, 28.6, 14.3  # half the width, the front and the back, the middle (studs)
WH = 9.72  # the ground walls' top, 3.4 m
HA = 9.15  # half the front gable's width, 3.2 m
RA = 24.8  # the front gable roof's ridge (its top surface); the ridge roll on it makes 25.74, 9.0 m
RB = 19.3  # the cross roof's ridge (top surface), 6.6 m under it
PA = (RA - WH) / HA
PB = (RB - WH) / ZC
FM = 0.5  # the main timbers' face out of the wall; the others by rank (RANK_FACE, landmark-build item 25)
FR, FP, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))

TH = {1: 0.9, 2: 0.45, 3: 0.45, 4: 0.45, 5: 0.45}  # the roof slab's thickness
OA = {1: 2.2, 2: 1.4, 3: 1.4, 4: 1.0, 5: 1.0}  # the front gable roof's eave overhang
OB = {1: 2.4, 2: 2.0, 3: 2.0, 4: 1.6, 5: 1.4}  # the cross roof's
MOULD = {2: SLATE, 3: TILE, 4: SLATE, 5: SLATE}
DOOR_H = 6.9 / S

FIELDS = L.K_FIELDS + ("Goo", "BayGlass", "Copper", "Steel", "Bark", "Leaf", "Bloom")
# the landmarks' slot -> the BreedingStages PAINT name the game paints it with, an era each
MAP = {
	1: dict(Stone="Stone", Wall="Paint", Lower="Wood", Beam="Wood", Board="Wood", Roof="Straw", Frame="Wood", Glass="Glow",
		Shutters="Bark", Chimney="Stone", Cap="Stone", Gold="Gold", Iron="Iron"),
	2: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Egg2", Board="Egg2", Roof="Egg2", Frame="Egg2", Glass="Glow",
		Shutters="Bark", Chimney="Clay", Cap="Stone", Gold="Gold", Iron="Iron"),
	3: dict(Stone="Stone", Wall="Paint", Lower="Stone", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Bark", Chimney="Stone", Cap="Stone", Gold="Gold", Iron="Iron"),
	4: dict(Stone="Stone", Wall="Clay", Lower="Clay", Beam="Iron", Board="Iron", Roof="Steel", Frame="Iron", Glass="Glow",
		Shutters="Bark", Chimney="Clay", Cap="Brass", Gold="Brass", Iron="Iron"),
	5: dict(Stone="Marble", Wall="Marble", Lower="Marble", Beam="Marble", Board="Gold", Roof="Egg2", Frame="Gold", Glass="Glow",
		Shutters="Bark", Chimney="Marble", Cap="Gold", Gold="Gold", Iron="Iron"),
}
EXTRA = dict(Goo="Goo", BayGlass="Glass", Copper="Copper", Steel="Steel", Bark="Bark", Leaf="Leaf", Bloom="Bloom")
PREVIEW = dict(Goo=(0.35, 0.9, 0.5), Glass=(0.75, 0.9, 0.95), Copper=(0.77, 0.44, 0.26), Steel=(0.52, 0.5, 0.48),
	Bark=(0.44, 0.31, 0.21), Leaf=(0.34, 0.63, 0.27), Bloom=(1.0, 0.62, 0.72), Glow=(1.0, 0.8, 0.45), Brass=(0.8, 0.62, 0.27),
	Tiles=(0.75, 0.3, 0.24), Straw=(0.9, 0.75, 0.33), Egg2=(0.2, 0.36, 0.78), Clay=(0.78, 0.4, 0.27))
# the era's brick or board lines: (rows, a block's length on the front, on the sides)
LINES = {1: None, 2: (6, 99.0, 99.0), 3: (4, 5.7, 9.1), 4: (5, 7.6, 14.0), 5: (5, 5.7, 14.0)}


def mk():
	return {k: M() for k in FIELDS}


def drop(era, p):
	return TH[era] * math.hypot(1, p)


# ---------------------------------------------------------------- the pieces on a face (u across, v up, n out)
def flowers(t, u, w):
	# a window's flower box under its sill (the sheet's, every era): a box, the green, three blooms
	lbox(t["Bark"], u - w / 2 - 0.3, u + w / 2 + 0.3, 1.5, 2.3, 0.0, 1.0)
	lbox(t["Leaf"], u - w / 2 - 0.2, u + w / 2 + 0.2, 2.3, 2.6, 0.1, 0.9)
	for k in (-1, 1):
		G.ball(t["Bloom"], (u + k * w * 0.25, 0.55, 2.75), 0.3, 5, 2)


def win(t, u, vc, w=2.9, h=4.15, box=True):
	# the landmarks' arched window of four panes in its frame (1.0 x 1.45 m for the ground ones). The window is made through
	# the wall (a pane and a frame on each face); this house is closed, so what lies inside the wall's inner face is dropped
	tmp = mk()
	window(tmp, u, vc, w, h, w / 2, 0.24, "Frame", "Glass")
	for k, m in tmp.items():
		keep = [f for f in m.f if max(m.v[i][1] for i in f) > -T + 0.03]
		if keep:
			used = sorted({i for f in keep for i in f})
			re = {old: new for new, old in enumerate(used)}
			i0 = len(t[k].v)
			t[k].v.extend(m.v[i] for i in used)
			t[k].f.extend(tuple(i0 + re[i] for i in f) for f in keep)
	if box:
		flowers(t, u, w)


def ground(t, era, u0, u1, length):
	# the ground floor's finish: boards (2), stone (3), brick (4), ashlar (5); proud 0.04 so the windows' panes stand out of it
	spec = LINES[era]
	if spec:
		courses(t["Lower"], u0, u1, 1.2, WH, -0.05, 0.04 if era != 3 else 0.06, spec[0], length, 0.03, pblock)


def timbers(t, u0, u1, posts, braces):
	# a wall's frame (eras 1 and 4): sill and plate the proudest, posts behind them, braces from the corners to the plate (cut
	# on the faces they meet; no rivets on a wall: the gables carry them)
	lbox(t["Beam"], u0 - 0.3, u1 + 0.3, 1.2, 1.8, -0.1, FM)
	lbox(t["Beam"], u0 - 0.3, u1 + 0.3, WH - 0.9, WH, -0.1, FM)
	for u in posts:
		lbox(t["Beam"], u - 0.45, u + 0.45, 1.8, WH - 0.9, -0.1, FP)
	if braces:
		for s in (-1, 1):
			a, b = (s * (u1 - 1.1), 6.4), (s * (u1 - 4.0), WH - 0.9)
			tbrace(t, a, b, 0.6, -0.05, FB, [cut_u(a[0], -s), cut_v(b[1], -1)], 0.7, heads=False)


def plinth(t, u0, u1):
	lbox(t["Stone"], u0, u1, 0, 1.2, -T, 0.3, 0.0)


# ---------------------------------------------------------------- the roofs
def roof_a(body, era):
	# the tall front gable's roof, ridge along z: straw of the Kitchen's thatch (era 1) or the TILE / SLATE roof of the others,
	# its slopes cut at the valleys where the cross roof is above them
	oa, th, r = OA[era], TH[era], body["Roof"]
	ex, ey = HA + oa, WH - PA * oa
	slant = math.hypot(1, PA)
	if era == 1:
		for s in (-1, 1):
			thatch(r, (s * ex, ey), (0, RA), Z0 - oa, Z1 + oa, 3, th, 0.5, 0.0, 4.0)
			dv = th * slant + 0.2
			for z in (Z0 - oa + 0.2, Z1 + oa - 0.2):  # (the barge boards UNDER the straw's ends)
				mbar(body["Board"], (s * (HA + 0.3), WH - PA * 0.3 - dv, z), (0, RA - dv, z), 0.3, 0.45)
		roll(r, (0, -(Z0 - oa - 0.25), RA + 0.1), (0, -(Z1 + oa + 0.25), RA + 0.1), 0.8)
		return
	mould = MOULD[era]

	def dz(x):
		return max(0.0, (RB - (RA - PA * abs(x))) / PB)

	for s in (-1, 1):
		for cut, cut0 in ((lambda p: ZC - dz(p), None), (None, lambda p: ZC + dz(p))):
			tile_roof(r, "z", (s * ex, ey), (0, RA), Z0 - oa, Z1 + oa, th, cut=cut, cut0=cut0, mould=mould)
		for z in (Z0 - oa + 0.45, Z1 + oa - 0.45):
			verge_tiles(r, (s * (ex + 0.15), ey, z), (0, RA, z), off=(s * PA * 0.3 / slant, 0.3 / slant, 0), mould=mould)
	ridge_rolls(r, (0, RA + 0.25, Z0 - oa - 0.3), (0, RA + 0.25, Z1 + oa + 0.3), mould=mould)


def roof_b(body, era):
	# the cross roof along x: it is the skirt over the front and the sides' gables; its slopes stop at the valleys against the
	# tall gable (the sides' ends, the front skirt beyond the wall, stay whole)
	ob, th, r = OB[era], TH[era], body["Roof"]
	xe, ye = HW + ob, WH - PB * ob
	if era == 1:
		tmp = mk()  # (thatch runs along z: built so and turned a quarter to lie along x)
		for s in (-1, 1):
			thatch(tmp["Roof"], (s * (ZC + ob), ye), (0, RB), -xe, xe, 3, th, 0.5, 0.0, 4.0)
		roll(tmp["Roof"], (0, xe + 0.25, RB + 0.1), (0, -(xe + 0.25), RB + 0.1), 0.8)
		Face(-PI / 2, 0, -ZC).put(body, tmp)
		return
	mould = MOULD[era]

	def xv(z):
		return max(0.0, (RA - (RB - PB * abs(z - ZC))) / PA) if 0.3 < z < Z1 - 0.3 else 0.0

	slb = math.hypot(1, PB)
	for ez in (Z0 - ob, Z1 + ob):
		tile_roof(r, "x", (ez, ye), (ZC, RB), -xe, 0.0, th, cut=lambda p: -xv(p), mould=mould)
		tile_roof(r, "x", (ez, ye), (ZC, RB), 0.0, xe, th, cut0=lambda p: xv(p), mould=mould)
		for s in (-1, 1):
			verge_tiles(r, (s * (xe - 0.45), ye, ez), (s * (xe - 0.45), RB, ZC), off=(0, 0.3 / slb, 0), mould=mould)
	xr = max(2.0, (RA - RB) / PA - 0.6)
	for s in (-1, 1):
		ridge_rolls(r, (s * xr, RB + 0.2, ZC), (s * (xe + 0.2), RB + 0.2, ZC), mould=mould)


def porch_roof(body, era):
	# the little gabled porch's roof: 11.2 wide, 5.3 out, the eaves 7.3, the ridge 10.15 underneath
	hp, ey, rp, over = 5.58, 7.3, 10.5, 0.3
	pp = (rp - ey) / hp
	r = body["Roof"]
	if era == 1:
		for s in (-1, 1):
			thatch(r, (s * (hp + over), ey - pp * over), (0, rp), -5.6, 0.3, 2, 0.7, 0.4, 0.0, 2.8)
		roll(r, (0, 5.8, rp + 0.1), (0, -0.3, rp + 0.1), 0.45)
		return
	mould = MOULD[era]
	for s in (-1, 1):
		tile_roof(r, "z", (s * (hp + over), ey - pp * over), (0, rp), -5.6, 0.3, 0.3, mould=mould)
	ridge_rolls(r, (0, rp + 0.15, -5.6), (0, rp + 0.15, 0.3), mould=mould)


# ---------------------------------------------------------------- the front gable, the porch, the chimney
def gable_a(t, era, framed=True):
	# the front (and back) gable's face under the roof: plaster, rafters; eras 1, 3 and 4 the framing of a half-timbered gable
	# (a tie, two studs either side of the window up to a collar, a king post above it, braces from the tie), its rivets at
	# the joints; eras 2 and 5 the landmarks' plain gable (rail, struts)
	dr = drop(era, PA)
	gable_wall(t, HA, WH, PA, dr, RA, "Wall", rail=era in (2, 5), struts=era in (2, 5))
	if era in (2, 5):
		return
	rafter_pair(t["Beam"], PA, WH, RA, dr)
	if not framed:  # (the back's gable is plain: plaster and its rafters)
		return
	rv = "Cap" if era == 4 else "Iron"
	tv0, tv1 = WH + 1.6, WH + 2.4  # the tie
	top = lambda u: RA - dr - PA * abs(u)  # a rafter's underside over u
	bm = t["Beam"]
	ug = (RA - dr - tv1) / PA
	lbox(bm, -ug + 0.2, ug - 0.2, tv0, tv1, -0.1, FM)
	for s in (-1, 1):
		lbox(bm, s * 2.7 - 0.35, s * 2.7 + 0.35, tv1, top(2.7) - 0.2, -0.1, FP)
		a, b = (s * (ug - 0.7), tv1), (s * 3.3, tv1 + 2.6)
		tbrace(t, a, b, 0.5, -0.05, FB, [cut_u(s * 3.0, s), cut_v(tv1, 1)], 0.6, heads=False)
		rivet(t, s * 2.7, (tv0 + tv1) / 2, FM - 0.01, 0.28, rv)
	cv0 = WH + 8.3
	lbox(bm, -2.7, 2.7, cv0, cv0 + 0.6, -0.1, FR)
	lbox(bm, -0.35, 0.35, cv0 + 0.6, top(0) - 0.3, -0.1, FP)
	rivet(t, 0, cv0 + 0.3, FR - 0.01, 0.28, rv)
	for s in (-1, 1):
		rivet(t, s * 2.7, cv0 + 0.3, FR - 0.01, 0.28, rv)


def porch(body, era):
	t = mk()
	lf = "Gold" if era == 5 else "Iron"
	lbox(t["Stone"], -5.8, 5.8, 0, 0.45, 0.0, 5.6)  # (the porch's floor)
	for s in (-1, 1):  # (two posts, a tie between them, brackets)
		u = s * 5.0
		lbox(t["Beam"], u - 0.3, u + 0.3, 0.45, 7.3, 4.6, 5.2)
		lbox(t["Stone"], u - 0.5, u + 0.5, 0.45, 0.9, 4.4, 5.4)
		tbrace(t, (u, 5.6), (u - s * 1.8, 7.1), 0.4, 4.7, 5.1, [cut_u(u, -s), cut_v(7.1, -1)], 0.5, heads=False)
	lbox(t["Beam"], -5.4, 5.4, 6.9, 7.5, 4.6, 5.2)
	G.prism(t["Wall"], [(-4.9, 7.5), (4.9, 7.5), (0, 9.75)], 4.8, 5.0)
	# the lantern hung from the ridge: a cap, a frame, the light, a chain
	lbox(t[lf], -0.3, 0.3, 7.4, 7.55, 2.7, 3.3)
	lbox(t[lf], -0.3, 0.3, 8.7, 8.85, 2.7, 3.3)
	for sx in (-1, 1):
		for sn in (-1, 1):
			lbox(t[lf], sx * 0.27 - 0.03, sx * 0.27 + 0.03, 7.55, 8.7, 3.0 + sn * 0.27 - 0.03, 3.0 + sn * 0.27 + 0.03)
	G.ball(t["Glass"], (0, 3.0, 8.12), 0.34, 6, 3)
	lbox(t[lf], -0.03, 0.03, 8.85, 9.9, 2.97, 3.03)
	Face(0, 0, -Z0).put(body, t)
	porch_roof(body, era)


def chimney(body, era):
	# the great chimney outside the left wall (the Kitchen's and the Breeding House's: courses of blocks round a core, the
	# faces in turn), to 10.5 m with its cap; x 11.0 .. 14.6, z 6.9 .. 10.3
	slot = "Chimney"
	cx, cz, w, d = HW + 1.4, 8.6, 3.6, 3.4
	h = 29.4
	mbox(body[slot], cx - w / 2 + 0.25, cx + w / 2 - 0.25, 0, h, cz - d / 2 + 0.25, cz + d / 2 - 0.25)
	rows = max(3, rnd(h / 3.0))
	for ang, ox, oy, hu in ((-PI / 2, cx + w / 2, -cz, d / 2 + 0.05), (0, cx, -cz + d / 2, w / 2 - 0.3)):  # (outer and front faces)
		t = mk()
		courses(t[slot], -hu, hu, 0, h, -0.3, 0.05, rows, 3.7, 0.09, pblock)
		Face(ang, ox, oy).put(body, t)
	mbox(body["Cap"], cx - w / 2 - 0.2, cx + w / 2 + 0.2, h, h + 0.45, cz - d / 2 - 0.2, cz + d / 2 + 0.2, 0.05)
	mbox(body["Cap"], cx - 0.9, cx + 0.9, h + 0.45, h + 0.62, cz - 0.9, cz + 0.9)


# ---------------------------------------------------------------- the eras' own parts
def dormer(body):
	# era 3: a gabled dormer on the front slope of the cross roof, right of the middle (the sheet's), a window in its face
	cx = -10.7
	zf = 5.7
	y0 = RB - PB * (ZC - zf) - 1.6
	ze = y0 + 5.0
	zr = ze + 1.9
	t = mk()
	lbox(t["Wall"], -1.45, 1.45, y0, ze, -3.2, 0.0)
	G.prism(t["Wall"], [(-1.45, ze), (1.45, ze), (0, zr)], -3.2, 0.0)
	win(t, 0, y0 + 2.5, 2.1, 3.0, False)
	Face(0, cx, -zf).put(body, t)
	pd = (zr - ze) / 1.45
	for s in (-1, 1):
		tile_roof(body["Roof"], "z", (cx + s * 1.95, ze - pd * 0.5), (cx, zr + 0.15), zf - 0.7, zf + 3.2, 0.3, mould=TILE)
	ridge_rolls(body["Roof"], (cx, zr + 0.3, zf - 0.7), (cx, zr + 0.3, zf + 3.2), mould=TILE)


def era4_tech(body):
	# the glass bay with green goo (right of the door), the goo tank by the chimney (left), a copper pipe from the tank to
	# the chimney (the landmarks' pipe3 and collar, in Blender axes)
	cx, cy, R = -9.15, 1.0, 2.3
	ph = PI / 8
	G.lat(body["Stone"], [(0.0, 0.0), (R + 0.23, 0.0), (R + 0.23, 1.4), (0.0, 1.4)], 8, cx, cy, phase=ph)
	G.lat(body["BayGlass"], [(0.0, 1.4), (R, 1.4), (R, 8.4), (0.0, 8.4)], 8, cx, cy, phase=ph)
	G.lat(body["Goo"], [(0.0, 1.7), (R - 0.4, 1.7), (R - 0.4, 6.0), (0.0, 6.0)], 8, cx, cy, phase=ph)
	for i in range(8):
		a = 2 * PI * i / 8 + ph
		G.bar(body["Iron"], (cx + R * math.cos(a), cy + R * math.sin(a), 1.4), (cx + R * math.cos(a), cy + R * math.sin(a), 8.6), 0.13, 0.13)
	for z in (1.5, 8.4):
		G.lat(body["Iron"], [(R + 0.06, z - 0.07), (R + 0.06, z + 0.07)], 8, cx, cy, phase=ph, cap_bottom=True)
	G.lat(body["Steel"], [(R + 0.55, 8.3), (0.0, 10.4)], 8, cx, cy, phase=ph, cap_bottom=True)
	tx, ty = 13.2, 2.0
	G.lat(body["Iron"], [(0.0, 0.0), (1.45, 0.0), (1.45, 1.6), (0.0, 1.6)], 10, tx, ty)
	G.lat(body["BayGlass"], [(0.0, 1.6), (1.65, 1.6), (1.65, 8.1), (0.0, 8.1)], 10, tx, ty)
	G.lat(body["Goo"], [(0.0, 1.9), (1.4, 1.9), (1.4, 6.5), (0.0, 6.5)], 10, tx, ty)
	G.lat(body["Iron"], [(1.75, 8.1), (1.75, 8.45), (0.7, 8.7), (0.0, 8.7)], 10, tx, ty)
	pts = [(tx, -ty, 8.7), (tx, -ty, 12.7), (10.9, -ty, 12.7), (10.9, -8.6, 18.6), (12.6, -8.6, 18.6)]
	pipe3(body["Copper"], pts, 0.26, 0.8, 6)
	collar(body["Gold"], pts[1], pts[2], 0.4, 0.3, 6)
	collar(body["Gold"], pts[3], pts[4], 0.4, 0.3, 6)


def turret(body):
	# era 5: a round turret out of the right roof (centre x -8.6, z 9.4; r 3.3), a blue cone with a gold finial, three windows
	cx, cy, R = -8.6, -9.4, 3.3
	ph = -PI / 12
	G.lat(body["Wall"], [(0.0, 8.6), (R, 8.6), (R, 24.0), (0.0, 24.0)], 12, cx, cy, phase=ph)
	G.lat(body["Gold"], [(R + 0.06, 22.9), (R + 0.06, 23.4)], 12, cx, cy, phase=ph, cap_bottom=True)
	G.lat(body["Roof"], [(R + 0.6, 23.7), (0.0, 30.7)], 12, cx, cy, phase=ph, cap_bottom=True)
	G.lat(body["Gold"], [(0.0, 30.6), (0.2, 30.7), (0.0, 31.9)], 6, cx, cy)
	G.ball(body["Gold"], (cx, cy, 31.0), 0.4, 8, 4)
	a = R * math.cos(PI / 12)
	for k in (-1, 0, 1):
		phi = PI / 2 + k * PI / 6
		t = mk()
		window(t, 0, 17.5, 1.8, 3.3, 0.9, 0.2, "Frame", "Glass")
		Face(phi - PI / 2, cx + a * math.cos(phi), cy + a * math.sin(phi)).put(body, t)


def banner(t):
	# the blue banner with a gold crown, hung from a gold pole on the front gable (right of the porch's ridge)
	u = -4.7
	lbox(t["Gold"], u - 1.5, u + 1.5, 14.6, 14.9, 0.3, 0.55)
	G.ball(t["Gold"], (u - 1.6, 0.42, 14.75), 0.24, 5, 2)
	G.ball(t["Gold"], (u + 1.6, 0.42, 14.75), 0.24, 5, 2)
	G.prism(t["Roof"], [(u - 1.0, 14.6), (u + 1.0, 14.6), (u + 1.0, 11.0), (u, 10.3), (u - 1.0, 11.0)], 0.28, 0.4)
	G.prism(t["Gold"], [(u - 0.4, 12.4), (u + 0.4, 12.4), (u + 0.46, 13.2), (u + 0.2, 12.95), (u, 13.3), (u - 0.2, 12.95), (u - 0.46, 13.2)], 0.4, 0.5)


# ---------------------------------------------------------------- the house
def cottage(era):
	mp = MAP[era]
	for fld, pn in list(mp.items()) + list(EXTRA.items()):
		G.COL[pn] = L.K_PAINT[era].get(fld, PREVIEW.get(pn, G.COL.get(pn, (0.8, 0.8, 0.8))))
	for pn, c in PREVIEW.items():
		if pn not in mp.values() and pn not in EXTRA.values():
			G.COL.setdefault(pn, c)
	G.COL["Egg2"] = (0.2, 0.36, 0.78)  # (the preview's deep blue; the game paints it by era)
	body = mk()
	gs = "Stone" if era == 3 else "Wall"
	rv = "Cap" if era == 4 else "Iron"
	front, back = Face(0, 0, -Z0), Face(PI, 0, -Z1)
	sides = ((1, Face(-PI / 2, HW, -ZC)), (-1, Face(PI / 2, -HW, -ZC)))  # (a side's u is s * (z - ZC) on +x, ZC - z on -x)
	ud = ZC - T  # the sides run between the front's and the back's slabs
	sl = LINES[era]
	# ---- the front: wall, foot, the door under the porch, the windows either side, the gable
	t = mk()
	wall(t[gs], -HW, HW, 0, WH)
	plinth(t, -HW - 0.3, HW + 0.3)
	ground(t, era, -HW, HW, sl[1] if sl else 0)
	if era in (1, 4):
		timbers(t, -HW, HW, (-9.5, 9.5), True)
	elif era == 2:
		lbox(t["Beam"], -HW - 0.3, HW + 0.3, WH - 0.9, WH, -0.1, FM)
	elif era == 3:
		lbox(t["Beam"], -HW - 0.2, HW + 0.2, WH - 0.9, WH, -0.1, FM)
	elif era == 5:
		cl_entablature(t, -HW, HW, WH - 1.35, 0.0, 3.4)
		for s in (-1, 1):
			cl_pilaster(t, s * (HW - 0.6), 1.2, WH - 1.35, 1.2, 0.3, True)
	lbox(t["Stone"], -3.2, 3.2, 0, 0.5, -0.2, 1.9)  # (the door's step)
	plank_door(t, 1.8, 6.9, 0.5, "Beam", 0.0)
	win(t, 6.6, 4.8)
	if era != 4:
		win(t, -6.6, 4.8)
	win(t, 0, 15.4, 3.2, 4.1, False)  # (the one window in the front gable)
	gable_a(t, era)
	if era == 5:
		banner(t)
	front.put(body, t)
	# ---- the back: plain (no windows, no finish beyond the foot), its gable
	t = mk()
	wall(t[gs], -HW, HW, 0, WH)
	plinth(t, -HW - 0.3, HW + 0.3)
	if era in (1, 4):
		timbers(t, -HW, HW, (-9.5, 0, 9.5), False)
	elif era in (2, 3):
		lbox(t["Beam"], -HW - 0.3, HW + 0.3, WH - 0.9, WH, -0.1, FM)
	elif era == 5:
		cl_entablature(t, -HW, HW, WH - 1.35, 0.0, 3.4)
	gable_a(t, era, False)
	back.put(body, t)
	# ---- the sides: the foot, the finish, a window, the cross roof's gable above
	for s, face in sides:
		t = mk()
		wall(t[gs], -ud, ud, 0, WH)
		plinth(t, -ud, ud)
		ground(t, era, -ud, ud, sl[2] if sl else 0)
		if era in (1, 4):
			timbers(t, -ud, ud, (0,), True)
		elif era in (2, 3):
			lbox(t["Beam"], -ud, ud, WH - 0.9, WH, -0.1, FM)
		elif era == 5:
			cl_entablature(t, -ud, ud, WH - 1.35, 0.0, 3.4)
		gable_wall(t, ZC, WH, PB, drop(era, PB), RB, "Wall", rail=True, struts=True)
		face.put(body, t)
	# ---- the corner posts through both walls (eras 1 and 4), pilasters round the corners (era 5), piers (era 3)
	for sx in (-1, 1):
		for zf, d in ((Z0, 1), (Z1, -1)):
			if era in (1, 4):
				mbox(body["Beam"], sx * (HW - 1.1), sx * (HW + FP), 0, WH, zf - d * FP, zf + d * 1.1)
			elif era == 3:
				mbox(body["Stone"], sx * (HW - 0.6), sx * (HW + 0.3), 1.2, WH, zf - d * 0.3, zf + d * 0.6)
			elif era == 2:
				mbox(body["Beam"], sx * (HW - 0.8), sx * (HW + 0.3), 0, WH, zf - d * 0.3, zf + d * 0.8)
	roof_a(body, era)
	roof_b(body, era)
	porch(body, era)
	chimney(body, era)
	if era == 3:
		dormer(body)
	if era == 4:
		era4_tech(body)
	if era == 5:
		turret(body)
		for z in (-0.4, Z1 + 0.4):
			G.ball(body["Gold"], (0, -z, RA + 0.6), 0.4, 6, 3)
	out = {}
	for fld in FIELDS:
		m = body[fld]
		if not m.v:
			continue
		pn = mp.get(fld) or EXTRA[fld]
		tgt = out.setdefault(pn, M())
		i = len(tgt.v)
		tgt.v.extend(m.v)
		tgt.f.extend(tuple(i + j for j in f) for f in m.f)
	return [("Cottage%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("Cottage%d" % e, (lambda e=e: cottage(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("COTTAGE_ONLY")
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
		print("[cottage] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, foot y %.3f, door %.2f m, slots %s" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[1] / S, DOOR_H,
			",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	with open(G.OUT + "cottage_rows.txt", "w") as fh:
		fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
	# (left / right as a viewer standing in front sees the house: the chimney side is the left, camera at Blender +x)
	TURN = {"front": (0, 1, 0.2), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True)
	report()
