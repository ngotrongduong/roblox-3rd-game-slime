# The village INN, one closed body per era (the owner's approved sheet docs/areas/village-v2/inn-ref-sheet.jpg): Inn1 .. Inn5,
# worn as `Inn{era}` (one mesh a material slot `Inn{era}_{Paint}`, painted by slot name from BreedingStages PAINT; the pivot is
# the FRONT-CENTRE of the footprint (the ground storey's front wall face) on the ground, the front on Blender +Y = Roblox -Z).
# BUILT WITH THE LANDMARKS' OWN BUILDERS (tools/blender/landmark_bodies.py, imported) and the Town Hall's small helpers
# (village_townhall.py, imported: hip, thatch_x, finish, lantern, flowers, the slot table), as the Town Hall and the cottage.
# The sheet, every era: two storeys, the upper floor jutting 0.5 m over the lower on timber brackets, three guest windows
# upstairs with flower boxes, a front cross gable over them, a big canted bay window downstairs on the left under its own
# little roof, the arched front door on the right under a small gabled porch with a lantern, a hanging inn sign (a mug and a
# bed, raised shapes, no letters) on an iron bracket at the right, a chimney on the left with its cap. Not the body: the
# sheet's barrel, bench, bushes and smoke.
# Eras: 1 thatch + brown timber frame on cream plaster; 2 white boards, blue frames, blue slate; 3 grey stone, timber bands,
# red tiles; 4 red brick, dark riveted iron, dark slates, a green goo-glass tank on the left piped to the chimney and the
# wall, a goo-glass bay roof; 5 white marble, gold trim and pilasters, blue roof.
# REAL SIZE (the orchestrator's brief, metres -> studs at 1 m = 2.86 studs; a player is 1.75 m = 5 studs):
#   body 11.0 m wide (x +-15.73) x 9.0 m deep (z 0 .. 25.74 from the ground storey's front face)
#   stone plinth 0.5 m (1.43); the floor at the door 0.3 m (0.86, two steps of 0.15 m)
#   ground storey 3.4 m (9.72): the upper floor at 10.58 (3.7 m)
#   jetty: the upper floor's front 0.5 m out (1.43), on stepped timber brackets
#   eaves 7.0 m (20.02); main ridge 11.0 m (31.46, pitch 0.84 over the 9.5 m deep upper floor)
#   front cross gable 6.3 m wide (x +-9.0), its ridge 10.5 m (29.9)
#   chimney 1.1 x 1.1 m (x -13.6 .. -10.45), its cap's top 12.0 m (34.32)
#   door 1.3 m wide (3.72) x 2.4 m high (6.86) to its arch's crown, from the 0.3 m floor (opening 2.4 m > 2.1 m)
#   upper windows 1.0 x 1.3 m (2.86 x 3.72), sills 0.8 m (2.29) over the upper floor
#   bay window 3.4 m wide (x -13.06 .. -3.34), 1.7 m high (4.86) glass, 0.8 m out (2.29), sill 0.6 m (1.72)
#   porch 2.6 m wide (7.44), 1.2 m deep (3.43), its eaves 2.6 m (7.44)
#   sign 0.9 x 0.9 m (2.57), its bottom 2.4 m (6.86), on an iron arm 3.4 m up (9.9)
# Closed body, no inside; sides plain (bands, posts), back plain. Budget 6k-12k triangles a body (phones).
# Run: tools/blender/village_inn.ps1 (INN_ONLY=Inn1,Inn3 builds only those). Out: art/models/granary/blender/ (Inn{e}.fbx,
# previews, inn_rows.txt, inn_sheet.png: the five eras with a 1.75 m figure, inn_compare.png: the owner's sheet over ours).
import json
import math
import os
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import village_townhall as TH  # noqa: E402  (sets LANDMARK_BODIES=NONE, the moulds' scale; builds nothing on import)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
import granary_pieces as G  # noqa: E402
import landmark_bodies as L  # noqa: E402
from granary_pieces import M  # noqa: E402
from landmark_bodies import (Face, T, RANK_FACE, SLATE, TILE, cl_entablature, cl_pilaster, collar, gable_wall, lbox, mbox,  # noqa: E402
	member, pipe3, plank_door, rafter_pair, rivet, ridge_rolls, seg, thatch, tile_roof, verge_tiles, wall, window)

PI = math.pi
S = 2.86
HW, Z1 = 15.73, 25.74  # half the width, the back (the ground storey's front face is z 0)
ZJ = 1.43  # the jetty: the upper floor's face is 0.5 m forward
PL, FL = 1.43, 0.86  # the plinth's top, the floor at the door
F2 = FL + 9.72  # the upper floor
EV = 20.02  # the eaves
RZ, RH = (Z1 - ZJ) / 2, (Z1 + ZJ) / 2  # the roof's middle (module z) and half depth
P = (27.46 - EV) / RH  # the main roof's pitch: ridge 9.6 m (round 3: lower, as the sheet's)
GH, GP = 12.87, 0.56  # the cross gable: 9.0 m wide (most of the 11 m front, as the sheet's), its ridge EV + 7.2 = 27.2 (9.5 m)
CX0, CX1, CZ0, CZ1, CT = -13.6, -10.45, 5.0, 8.15, 34.32  # the chimney
UW = (-10.0, 0.0, 10.0)  # the upper windows
WW, WH = 2.86, 3.72
WVC = F2 + 2.29 + WH / 2
BX, BHW, BD, BS, BT = -8.2, 4.86, 2.29, 1.72, 1.72 + 4.86  # the bay: centre, half width, out, sill, glass top
DX, DW, DH = 6.6, 1.86, 6.86  # the door: centre, half width, height from FL
PH, PD, PE, PP = 3.72, 3.43, 7.44, 0.75  # the porch: half width, depth, eaves, pitch
SU0, SU1, SV0 = 11.7, 14.27, 6.86  # the sign
FM = 0.5
FP, FB = FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
TH_ = {1: 1.2, 2: 0.45, 3: 0.45, 4: 0.45, 5: 0.45}
OV = {1: 1.72, 2: 1.72, 3: 1.72, 4: 1.72, 5: 1.72}  # the eaves 0.6 m out, chunky as the sheet's
MOULD = {2: SLATE, 3: TILE, 4: SLATE, 5: SLATE}

FIELDS = TH.FIELDS
MAP = {
	1: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Wood", Roof="Straw", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Stone", Gold="Gold", Iron="Iron"),
	2: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Stone", Gold="Gold", Iron="Iron"),
	3: dict(Stone="Stone", Wall="Stone", Lower="Stone", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Stone", Gold="Gold", Iron="Iron"),
	4: dict(Stone="Stone", Wall="Clay", Lower="Clay", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Brass", Gold="Brass", Iron="Iron"),
	5: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Gold", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Gold", Gold="Gold", Iron="Iron"),
}
for _e, _d in MAP.items():
	TH.flower_slots(_d, _e)


def mk():
	return {k: M() for k in FIELDS}


def drop(era, p):
	return TH_[era] * math.hypot(1, p)


# ---------------------------------------------------------------- on a face (u across, v up, n out)
def win(t, era, u, vc, w=WW, h=WH):
	# the landmarks' window of four panes in its frame, a low arch; parts inside the wall's inner face dropped (closed body);
	# era 1 brown shutters either side; the flower box under the sill
	tmp = mk()
	window(tmp, u, vc, w, h, 0.35, 0.24, "Frame", "Glass")
	for k, m in tmp.items():
		keep = [f for f in m.f if max(m.v[i][1] for i in f) > -T + 0.03]
		if keep:
			used = sorted({i for f in keep for i in f})
			re = {old: new for new, old in enumerate(used)}
			i0 = len(t[k].v)
			t[k].v.extend(m.v[i] for i in used)
			t[k].f.extend(tuple(i0 + re[i] for i in f) for f in keep)
	if era in (1, 3):  # (shutters either side, as painted on eras 1 and 3)
		for s in (-1, 1):
			lbox(t["Shutters"], u + s * (w / 2 + 0.35), u + s * (w / 2 + 1.35), vc - h / 2, vc + h / 2, 0.0, 0.2)
			lbox(t["Iron"], u + s * (w / 2 + 0.35), u + s * (w / 2 + 1.25), vc - 0.6, vc - 0.45, 0.2, 0.26)
			lbox(t["Iron"], u + s * (w / 2 + 0.35), u + s * (w / 2 + 1.25), vc + 0.45, vc + 0.6, 0.2, 0.26)
	# the flower box under the sill (the Town Hall's)
	TH.flowerbox(t, u, w, vc - h / 2 - 0.28)


def frame(t, era, u0, u1, bands, posts, rows=False):
	# a storey's frame by era: bands, posts between them (rank: set back), a rivet on each band's middle line at each post
	# (eras 1 and 4); era 5 marble bands with a gold line and pilasters
	if era == 5:
		for a, b in bands:
			lbox(t["Beam"], u0 - 0.1, u1 + 0.1, a, b, -0.05, 0.4)
			lbox(t["Gold"], u0 - 0.2, u1 + 0.2, b - 0.6, b, -0.05, 0.7)  # (a bold gold string course)
		for u in posts:
			for (a0, a1), (b0, b1) in zip(bands, bands[1:]):
				cl_pilaster(t, u, a1, b0 - 0.3, 0.9, 0.3, True)
		return
	fm = {1: FM, 2: 0.3, 3: 0.4, 4: FM}[era]
	for a, b in bands:
		lbox(t["Beam"], u0 - 0.2, u1 + 0.2, a, b, -0.1, fm)
		if era == 4 and rows and a > PL + 1.0:  # (era 4: a row of rivets along each iron band over the plinth, one every 0.6 m)
			n = int((u1 - u0) / 1.72)
			for k in range(n):
				rivet(t, u0 + (u1 - u0) * (k + 0.5) / n, (a + b) / 2, fm - 0.01, 0.15, "Cap")
	pw = 0.42 if era != 2 else 0.33
	for u in posts:
		for (a0, a1), (b0, b1) in zip(bands, bands[1:]):
			lbox(t["Beam"], u - pw, u + pw, a1, b0, -0.1, fm * RANK_FACE["post"])
		if era == 1 or (era == 4 and not rows):
			for a, b in bands:
				rivet(t, u, (a + b) / 2, fm - 0.01, 0.2, "Iron" if era == 1 else "Cap")


def door(t, era):
	# the arched plank door on the step: planks to the spring, an arched head of planks, a frame of short members round the
	# arch, jambs, a ring handle
	spring = FL + DH - DW * 0.62
	plank_door(t, DW, spring - FL, FL, "Frame", DX)
	pts = [(DX + u, v) for u, v in seg(2 * DW, spring, DH - (spring - FL))]
	G.prism(t["Shutters"], [(DX + DW, spring), (DX - DW, spring)] + pts[::-1], -0.02, 0.08)
	ar = [(DX + u * 1.1, (v - spring) * 1.1 + spring + 0.25) for u, v in seg(2 * DW, spring, DH - (spring - FL), 6)]
	for a, b in zip(ar, ar[1:]):
		member(t["Frame"], a, b, 0.5, -0.06, 0.3)
	for s in (-1, 1):
		lbox(t["Frame"], DX + s * DW, DX + s * (DW + 0.5), FL, spring + 0.3, -0.06, 0.3)
	L.ring(t["Gold" if era == 5 else "Iron"], (DX + 1.0, 0.12, FL + 3.2))


def sign(t, era):
	# the inn sign on an iron arm from a plate on the wall: two short chains, a board in a frame, a raised mug and a bed
	ir = t["Gold" if era == 5 else "Iron"]
	# (the arm leaves the jetty bracket at u 11.0 through an iron strap, under the rail)
	lbox(ir, 10.5, 11.5, 9.35, 9.8, -0.05, 1.4)  # (the strap round the bracket)
	lbox(ir, 11.5, 14.7, 9.45, 9.7, 0.9, 1.2)  # (the arm along the wall)
	member(ir, (11.5, 8.6), (12.6, 9.45), 0.16, 0.95, 1.15)  # (its stay from the bracket's foot)
	G.ball(ir, (14.75, 1.05, 9.58), 0.22, 6, 3)
	for u in (SU0 + 0.4, SU1 - 0.4):
		lbox(ir, u - 0.07, u + 0.07, SV0 + 2.5, 9.48, 1.0, 1.1)
	lbox(t["Bark"], SU0, SU1, SV0, SV0 + 2.57, 0.92, 1.18)
	fr = t["Gold" if era == 5 else "Iron"]
	for a, b, c, d in ((SU0 - 0.1, SU1 + 0.1, SV0 - 0.1, SV0 + 0.1), (SU0 - 0.1, SU1 + 0.1, SV0 + 2.47, SV0 + 2.67),
			(SU0 - 0.1, SU0 + 0.1, SV0, SV0 + 2.57), (SU1 - 0.1, SU1 + 0.1, SV0, SV0 + 2.57)):
		lbox(fr, a, b, c, d, 0.88, 1.24)
	g, uc = t["Gold"], (SU0 + SU1) / 2
	# (drawn mirrored: the whole body is mirrored in x at the end, so the mug's handle and the bed's head land as the sheet's)
	lbox(g, uc - 0.25, uc + 0.55, SV0 + 1.35, SV0 + 2.25, 1.18, 1.32)  # (the mug)
	lbox(g, uc - 0.3, uc + 0.6, SV0 + 2.1, SV0 + 2.3, 1.18, 1.36)  # (its rim)
	lbox(g, uc - 0.6, uc - 0.25, SV0 + 1.55, SV0 + 1.7, 1.18, 1.3)  # (its handle)
	lbox(g, uc - 0.6, uc - 0.45, SV0 + 1.55, SV0 + 2.05, 1.18, 1.3)
	lbox(g, uc - 0.6, uc - 0.25, SV0 + 1.9, SV0 + 2.05, 1.18, 1.3)
	lbox(g, uc - 0.8, uc + 0.8, SV0 + 0.45, SV0 + 0.65, 1.18, 1.3)  # (the bed: its frame, headboard, foot, pillow, cover)
	lbox(g, uc + 0.62, uc + 0.8, SV0 + 0.3, SV0 + 1.1, 1.18, 1.3)
	lbox(g, uc - 0.8, uc - 0.62, SV0 + 0.3, SV0 + 0.75, 1.18, 1.3)
	lbox(g, uc + 0.2, uc + 0.58, SV0 + 0.65, SV0 + 0.85, 1.18, 1.34)
	lbox(g, uc - 0.62, uc + 0.15, SV0 + 0.65, SV0 + 0.9, 1.18, 1.32)


def brackets(t, era, us):
	# the jetty: a soffit under the upper floor's overhang, a joist end and a stepped bracket under each upper post
	# round 3: a bold rail beam (the thickest rank, proudest) across the whole front under the upper floor, five chunky
	# stepped brackets under it, a rivet on the rail's middle line over each (eras 1, 4)
	cb = t["Beam" if era != 4 else "Iron"]
	rail = t["Beam"] if era != 5 else t["Stone"]
	lbox(rail, -HW - 0.5, HW + 0.5, F2 - 0.7, F2, -0.1, ZJ + 0.6, 0.05)
	for u in us:
		lbox(cb, u - 0.6, u + 0.6, F2 - 1.6, F2 - 0.7, -0.1, ZJ + 0.1, 0.04)
		if abs(u - BX) < 1.0:  # (the one over the bay stops on the bay's roof)
			continue
		lbox(cb, u - 0.5, u + 0.5, F2 - 2.6, F2 - 1.6, -0.1, ZJ - 0.4, 0.04)
		lbox(cb, u - 0.42, u + 0.42, F2 - 3.3, F2 - 2.6, -0.1, 0.4, 0.04)
		if era in (1, 4):
			rivet(t, u, F2 - 0.35, ZJ + 0.59, 0.22, "Iron" if era == 1 else "Cap")
			rivet(t, u, F2 - 1.15, ZJ + 0.09, 0.18, "Iron" if era == 1 else "Cap")
		if era == 5:
			lbox(t["Gold"], u - 0.65, u + 0.65, F2 - 0.85, F2 - 0.7, -0.1, ZJ + 0.2)
	if era == 5:
		lbox(t["Gold"], -HW - 0.55, HW + 0.55, F2 - 0.2, F2 + 0.05, -0.1, ZJ + 0.7)


# ---------------------------------------------------------------- roofs (module axes: x, y up, z back; front is -z)
def lean_thatch(body, cx, x0, x1, out, ye, yt, rows, th):
	# one slope of straw from an eave `out` in front of the wall up to the wall (built across x and turned, as thatch_x)
	tmp = mk()
	thatch(tmp["Roof"], (-out, ye), (0.3, yt), -(x1 - cx), -(x0 - cx), rows, th, 0.5, 0.0, 3.0)
	L.roll(tmp["Roof"], (-out + 0.2, x1 - cx + 0.2, ye - 0.2), (-out + 0.2, x0 - cx - 0.2, ye - 0.2), 0.65)  # (the rounded eave)
	Face(-PI / 2, cx, 0.0).put(body, tmp)


def gable_roof(body, era, cx, hx, ey, pitch, zf, zb, ov, rows=3):
	# a gabled roof, ridge along z from the front `zf` (less `ov`) to `zb`: tiles with verge tiles and ridge rolls, or straw
	r, th = body["Roof"], TH_[era]
	ex, eye, top = hx + ov, ey - pitch * ov, ey + pitch * hx
	z0 = zf - ov
	if era == 1:
		for s in (-1, 1):  # (thick rounded straw, a roll on the ridge and along each eave)
			thatch(r, (cx + s * ex, eye), (cx, top), z0, zb, rows, 1.0, 0.5, 0.0, 3.0)
			L.roll(r, (cx + s * (ex - 0.2), -(z0 - 0.2), eye - 0.25), (cx + s * (ex - 0.2), -zb, eye - 0.25), 0.6)
		L.roll(r, (cx, -(z0 - 0.2), top + 0.15), (cx, -zb, top + 0.15), 0.8)
		return top
	mould = MOULD[era]
	slant = math.hypot(1, pitch)
	for s in (-1, 1):
		tile_roof(r, "z", (cx + s * ex, eye), (cx, top), z0, zb, th, mould=mould)
		verge_tiles(r, (cx + s * (ex + 0.15), eye, z0 + 0.45), (cx, top, z0 + 0.45), off=(s * pitch * 0.3 / slant, 0.3 / slant, 0),
			mould=mould)
	ridge_rolls(r, (cx, top + 0.25, z0 - 0.3), (cx, top + 0.25, zb), mould=mould)
	return top


def chimney(body, era):
	# the chimney through the roof on the left: a stack (courses on eras 3 and 4), a band, its cap and pot
	# (2026-11-24: masonry in its own slot `Chimney`: courses of blocks ~0.38 m, a wider base where it leaves the roof with an
	# iron flashing, a wider crown course (gold on era 5), a cap stone and two pots)
	c = body["Chimney"]

	def roof_at(x, z):  # the roof's top over (x, z): hipped eras 2-5, gabled straw on era 1
		k = min(z + ZJ, Z1 - z) if era == 1 else min(HW - abs(x), z + ZJ, Z1 - z)
		return EV + P * k + drop(era, P)
	ys = [roof_at(x, z) for x in (CX0, CX1) for z in (CZ0, CZ1)]
	lo, hi = min(ys), max(ys)
	mbox(c, CX0, CX1, EV - 3.0, lo, CZ0, CZ1)
	TH.chimney_stack(body, era, CX0, CX1, CZ0, CZ1, lo - 0.4, CT - 1.6)
	mbox(c, CX0 - 0.18, CX1 + 0.18, lo - 0.6, hi + 0.5, CZ0 - 0.18, CZ1 + 0.18, 0.05)  # (the base course through the roof)
	mbox(body["Iron"], CX0 - 0.32, CX1 + 0.32, lo - 0.3, lo + 0.15, CZ0 - 0.32, CZ1 + 0.32)  # (flashing on the low side)
	crown = body["Gold"] if era == 5 else c
	mbox(crown, CX0 - 0.3, CX1 + 0.3, CT - 1.6, CT - 1.1, CZ0 - 0.3, CZ1 + 0.3, 0.06)
	mbox(c, CX0 - 0.12, CX1 + 0.12, CT - 1.1, CT - 0.8, CZ0 - 0.12, CZ1 + 0.12, 0.04)
	cz = (CZ0 + CZ1) / 2
	for px in (CX0 + 0.85, CX1 - 0.85):
		G.lat(c, [(0.0, CT - 0.8), (0.5, CT - 0.8), (0.42, CT - 0.15), (0.52, CT - 0.1), (0.52, CT), (0.0, CT)], 8, px, -cz)


def tank(body):
	# era 4: a goo-glass tank on the left side by the front corner, held by two iron arms; its pipes leave gold flanges on its
	# caps (ports), one runs up past the eaves and level into the chimney's side through a collar, one down and into the side
	# wall through a collar: port to port (landmark-build item 24)
	X, Y = -HW - 2.9, -1.6
	G.lat(body["Iron"], [(0.0, 10.6), (1.45, 10.6), (1.45, 11.6), (0.0, 11.6)], 10, X, Y)
	G.lat(body["Goo"], [(0.0, 11.6), (1.25, 11.6), (1.25, 17.6), (0.0, 17.6)], 10, X, Y)  # (the green goo seen through iron bars)
	for k in range(6):
		a = 2 * PI * k / 6
		G.bar(body["Iron"], (X + 1.35 * math.cos(a), Y + 1.35 * math.sin(a), 11.6), (X + 1.35 * math.cos(a), Y + 1.35 * math.sin(a), 17.6), 0.14, 0.14)
	G.lat(body["Iron"], [(0.0, 17.6), (1.5, 17.6), (1.5, 18.3), (0.7, 18.9), (0.0, 18.9)], 10, X, Y)
	for y in (11.2, 17.95):
		rivet_pts = [(X + 1.5 * math.cos(2 * PI * k / 6), Y + 1.5 * math.sin(2 * PI * k / 6), y) for k in range(6)]
		for p in rivet_pts:
			G.stud(body["Cap"], p, (math.cos(math.atan2(p[1] - Y, p[0] - X)), math.sin(math.atan2(p[1] - Y, p[0] - X)), 0), 0.13)
	for y in (12.5, 16.5):  # (the arms to the side wall)
		G.bar(body["Iron"], (X + 1.3, Y, y), (-HW, Y, y), 0.3, 0.3)
	cz = -(CZ0 + CZ1) / 2
	up = [(X, Y, 18.9), (X, Y, 30.0), (X, cz, 30.0), (CX0, cz, 30.0)]
	pipe3(body["Copper"], up, 0.36, 0.9, 10)
	collar(body["Cap"], (X, Y, 18.95), (X, Y, 20.0), 0.55, 0.35, 10)
	collar(body["Cap"], (CX0, cz, 30.0), (CX0 - 1, cz, 30.0), 0.55, 0.35, 10)
	dn = [(X - 0.9, Y, 10.6), (X - 0.9, Y, 5.0), (-HW, Y, 5.0)]
	pipe3(body["Copper"], [(X - 0.9, Y, 11.0)] + dn[1:], 0.32, 0.8, 10)
	collar(body["Cap"], (X - 0.9, Y, 10.6), (X - 0.9, Y, 9.6), 0.5, 0.3, 10)
	collar(body["Cap"], (-HW, Y, 5.0), (-HW - 1, Y, 5.0), 0.5, 0.35, 10)
	G.bar(body["Iron"], (X - 0.9, Y, 10.6), (X - 0.9, Y, 11.0), 0.5, 0.5)


def roof_pipe(body, top):
	# era 4's copper over the roof, as painted: it leaves the chimney's side through a collar, runs level just over the front
	# gable's ridge on small iron saddles, and drops into the main roof's slope through a collar (port to port; never a
	# finial or the ridge's tip)
	cz = -(CZ0 + CZ1) / 2
	y = top + 1.3
	xe = 12.0
	yr = EV - P * OV[4] + P * ((CZ0 + CZ1) / 2 + ZJ + OV[4]) + 0.5  # (the slates' top at the pipe's line)
	pipe3(body["Copper"], [(CX1, cz, y), (xe, cz, y), (xe, cz, yr)], 0.4, 0.9, 10)
	collar(body["Cap"], (CX1, cz, y), (CX1 + 1, cz, y), 0.6, 0.35, 10)
	collar(body["Cap"], (xe, cz, yr), (xe, cz, yr + 1), 0.6, 0.35, 10)
	for x in (-5.0, 0.0, 5.0):
		foot = top + 0.3 if x == 0.0 else max(yr, top - GP * abs(x) + 0.5)
		G.bar(body["Iron"], (x, cz, foot), (x, cz, y - 0.38), 0.3, 0.3)
		G.bar(body["Iron"], (x - 0.15, cz, y - 0.45), (x + 0.15, cz, y - 0.45), 0.9, 0.25)  # (the saddle under the pipe)


# ---------------------------------------------------------------- the bay window
def bay(body, era):
	# a canted bay: a front and two 45-degree cheeks, each a stone base to the sill, panes in a grid of mullions, a head band;
	# its own little roof (hipped tiles, era 1 a straw lean-to, era 4 green goo glass with iron ribs)
	hf = BHW - BD
	cheek = BD * math.sqrt(2)
	faces = ((Face(0, BX, BD), hf, 4), (Face(PI / 4, BX - BHW + BD / 2, BD / 2), cheek / 2, 2),
		(Face(-PI / 4, BX + BHW - BD / 2, BD / 2), cheek / 2, 2))
	for face, hu, n in faces:
		t = mk()
		lbox(t["Stone"], -hu - 0.1, hu + 0.1, 0, BS, -0.6, 0.2, 0.04)
		lbox(t["Frame"], -hu - 0.15, hu + 0.15, BS - 0.3, BS, -0.6, 0.35)
		lbox(t["Glass"], -hu, hu, BS, BT, -0.6, -0.05)
		for k in range(n + 1):
			u = -hu + 2 * hu * k / n
			lbox(t["Frame"], u - 0.18, u + 0.18, BS, BT, -0.6, 0.15)
		lbox(t["Frame"], -hu, hu, BS + 2.6, BS + 2.85, -0.6, 0.1)
		for k in range(n):
			u = -hu + 2 * hu * (k + 0.5) / n
			lbox(t["Frame"], u - 0.08, u + 0.08, BS, BT, -0.6, 0.05)
		lbox(t["Frame" if era != 3 else "Beam"], -hu - 0.15, hu + 0.15, BT, BT + 0.6, -0.6, 0.3)
		if era == 4:
			for k in range(n + 1):
				rivet(t, -hu + 2 * hu * k / n, BT + 0.3, 0.29, 0.14, "Cap")
		face.put(body, t)
	ey = BT + 0.6
	if era == 5:  # (white columns on the bay's four corners, gold caps and feet)
		for x, y in ((BX - hf, BD + 0.25), (BX + hf, BD + 0.25), (BX - BHW + 0.2, 0.3), (BX + BHW - 0.2, 0.3)):
			G.lat(body["Beam"], [(0.0, BS), (0.42, BS), (0.38, BT), (0.0, BT)], 8, x, y)
			G.lat(body["Gold"], [(0.0, BS - 0.3), (0.55, BS - 0.3), (0.55, BS), (0.0, BS)], 8, x, y)
			G.lat(body["Gold"], [(0.0, BT), (0.55, BT), (0.6, BT + 0.4), (0.0, BT + 0.4)], 8, x, y)
	if era == 1:
		lean_thatch(body, BX, BX - BHW - 0.6, BX + BHW + 0.6, BD + 1.4, ey - 0.6, ey + 2.2, 3, 1.0)
		return
	r = body["Goo"] if era == 4 else body["Roof"]
	top = TH.hip(r, MOULD[era] if era != 4 else SLATE, BX, BHW, 0.0, BD, ey, 0.6, 0.7, TH_[era])
	if era == 4:  # (iron ribs over the glass: the hips and the front's middle)
		for sx in (-1, 1):
			pipe3(body["Iron"], [(BX + sx * (BHW + 0.7), BD + 0.7, ey - 0.42 + 0.35), (BX + sx * (BHW + 0.7 - BD - 0.7), 0.0, top + 0.35)], 0.16, 0.0, 6)
		pipe3(body["Iron"], [(BX, BD + 0.7, ey - 0.42 + 0.35), (BX, 0.0, top + 0.35)], 0.16, 0.0, 6)
	if era == 5:
		G.ball(body["Gold"], (BX, 0.4, top + 0.5), 0.5, 8, 4)


# ---------------------------------------------------------------- the porch
def porch(body, era):
	# the porch: a step, two posts (era 5 columns), a beam across, the gable's face (era 1/4 a king post and rafters), its roof,
	# the lantern above the door
	b = body["Beam" if era != 3 else "Beam"]
	mbox(body["Stone"], DX - PH - 0.3, DX + PH + 0.3, 0, FL, -(PD + 0.4), 0.0, 0.05)
	# (a second step before it, half the floor's height: two 0.15 m rises, the scale check of 2026-11-24)
	mbox(body["Stone"], DX - PH - 0.3, DX + PH + 0.3, 0, FL / 2, -(PD + 0.4 + 0.86), -(PD + 0.4), 0.05)
	for s in (-1, 1):
		x = DX + s * (PH - 0.35)
		if era == 5:
			G.lat(body["Beam"], [(0.0, FL), (0.45, FL), (0.4, PE - 0.6), (0.0, PE - 0.6)], 8, x, PD - 0.35)
			G.lat(body["Gold"], [(0.0, PE - 0.6), (0.55, PE - 0.6), (0.55, PE - 0.3), (0.0, PE - 0.3)], 8, x, PD - 0.35)
		else:
			mbox(b, x - 0.33, x + 0.33, FL, PE - 0.3, -(PD - 0.02), -(PD - 0.68))
			if era == 3:
				mbox(body["Stone"], x - 0.5, x + 0.5, FL, FL + 1.2, -(PD + 0.15), -(PD - 0.85), 0.05)
		mbox(b, x - 0.3, x + 0.3, PE - 0.6, PE - 0.2, -PD, 0.0)  # (a side plate back to the wall)
	t = mk()
	lbox(t["Beam"], DX - PH - 0.1, DX + PH + 0.1, PE - 0.3, PE + 0.3, -0.7, 0.0)
	ridge = PE + 0.3 + PP * PH
	d = drop(era, PP)
	G.prism(t["Wall"], [(DX - PH + d / PP, PE + 0.3), (DX + PH - d / PP, PE + 0.3), (DX, ridge - d)], -0.5, 0.0)
	if era in (1, 4):
		lbox(t["Beam"], DX - 0.25, DX + 0.25, PE + 0.3, ridge - d - 0.2, 0.0, FP)
		rivet(t, DX, PE, 0.01, 0.18, "Iron" if era == 1 else "Cap")
	if era == 5:
		lbox(t["Gold"], DX - PH - 0.15, DX + PH + 0.15, PE + 0.3, PE + 0.55, -0.5, 0.1)
	Face(0, 0, PD).put(body, t)
	top = gable_roof(body, era, DX, PH, PE + 0.3, PP, -PD, 0.0, 0.6, 2)
	if era == 5:
		G.ball(body["Gold"], (DX, PD + 0.6, top + 0.5), 0.45, 8, 4)


# ---------------------------------------------------------------- the inn
def inn(era):
	mp = MAP[era]
	for pn, c in TH.PREVIEW.items():
		G.COL[pn] = c
	for pn, c in TH.PREVIEW_ERA.get(era, {}).items():
		G.COL[pn] = c
	body = mk()
	# ---- the ground storey's front: wall, plinth (split at the door), finish, the door, the bay behind its own faces, bands,
	# posts, the jetty's brackets, the sign
	t = mk()
	wall(t["Wall"], -HW, HW, 0, F2)
	for a, b in ((-HW - 0.3, DX - DW - 0.6), (DX + DW + 0.6, HW + 0.3)):
		lbox(t["Stone"], a, b, 0, PL, -T, 0.3, 0.04)
	TH.finish(t, era, -HW, HW, PL, F2 - 0.4)
	door(t, era)
	gposts = (-HW + 0.5, -2.2, 2.1, 11.6, HW - 0.5)
	frame(t, era, -HW, HW, ((PL - 0.05, PL + 0.45), (F2 - 0.4, F2)), gposts if era != 3 else (), rows=True)
	brackets(t, era, (-HW + 0.6, BX, -1.5, 11.0, HW - 0.6))
	sign(t, era)
	TH.lantern(t, DX, F2 - 2.4, era)
	Face(0, 0, 0).put(body, t)
	# ---- the upper storey's front (the jetty): wall, finish, three windows with flower boxes, bands, posts, the cross gable
	t = mk()
	wall(t["Wall"], -HW, HW, F2, EV)
	TH.finish(t, era, -HW, HW, F2 + 0.5, EV - 0.8)
	for u in UW:
		win(t, era, u, WVC)
	frame(t, era, -HW, HW, ((F2, F2 + 0.5), (EV - 0.8, EV)), (-HW + 0.5, -5.0, 5.0, HW - 0.5), rows=True)
	d = drop(era, GP)
	ridge = EV + GP * GH
	gable_wall(t, GH, EV, GP, d, ridge, "Wall", rail=era in (2, 3, 5), struts=False)
	apex = ridge - d
	if era in (1, 2, 3, 4):
		# the gable's timber framing (round 3): the tie is the eaves band; a king post (post rank), a collar beam (rail rank)
		# at half the rise, two braces (brace rank, thinnest, set deepest) from the tie up to the king post; a rivet at
		# each joint on the running timber's middle line
		fr = {1: FM, 2: 0.3, 3: 0.4, 4: FM}[era]
		fp, fb = fr * RANK_FACE["post"], fr * RANK_FACE["brace"]
		vc = EV + (apex - EV) * 0.5
		hc = (apex - vc) / GP - 0.3
		lbox(t["Beam"], -0.4, 0.4, EV, apex - 0.35, -0.1, fp)
		lbox(t["Beam"], -hc, hc, vc - 0.35, vc + 0.35, -0.1, fr)
		hb = GH * 0.55
		for s in (-1, 1):
			member(t["Beam"], (s * hb, EV - 0.5), (-s * 0.2, vc - 0.5), 0.5, -0.1, fb, [L.cut_v(EV, 1), L.cut_u(s * 0.4, s)])
		rk = "Iron" if era in (1, 2, 3) else "Cap"
		rivet(t, 0, EV - 0.4, FM - 0.01, 0.2, rk)
		rivet(t, 0, vc, fr - 0.01, 0.2, rk)
		for s in (-1, 1):
			rivet(t, s * hb, EV - 0.4, FM - 0.01, 0.2, rk)
			rivet(t, s * (hc - 0.6), vc, fr - 0.01, 0.2, rk)
		rivet(t, 0, vc - 0.9, fp - 0.01, 0.16, rk)  # (where both braces land on the king post)
		if era in (1, 4):
			rafter_pair(t["Beam"], GP, EV, ridge, d)
	if era == 5:  # (a marble pediment: a gold rim on both rakes and the base, a gold finial ball on the apex)
		for s in (-1, 1):
			member(t["Gold"], (s * (GH - d / GP), EV), (0, apex), 0.6, -0.05, 0.45)
		lbox(t["Gold"], -GH + d / GP, GH - d / GP, EV, EV + 0.5, -0.05, 0.6)
		G.ball(t["Gold"], (0, 0.4, EV + (apex - EV) * 0.45), 0.8, 8, 4)
	Face(0, 0, ZJ).put(body, t)
	# ---- the back: plain (plinth, bands, two corner posts)
	t = mk()
	wall(t["Wall"], -HW, HW, 0, EV)
	lbox(t["Stone"], -HW - 0.3, HW + 0.3, 0, PL, -T, 0.3)
	frame(t, era, -HW, HW, ((F2 - 0.4, F2 + 0.4), (EV - 0.8, EV)), (-HW + 0.5, HW - 0.5) if era != 3 else ())
	Face(PI, 0, -Z1).put(body, t)
	# ---- the sides: the ground storey (z 0 .. Z1) and the upper (z -ZJ .. Z1), plinth, bands; era 1 the straw's gables
	for sx, rot in ((1, -PI / 2), (-1, PI / 2)):
		t = mk()
		ud = Z1 / 2 - T
		wall(t["Wall"], -ud, ud, 0, F2)
		lbox(t["Stone"], -ud, ud, 0, PL, -T, 0.3)
		TH.finish(t, era, -ud, ud, PL, F2 - 0.4)
		frame(t, era, -ud, ud, ((PL - 0.05, PL + 0.45), (F2 - 0.4, F2)), ())
		Face(rot, sx * HW, -Z1 / 2).put(body, t)
		t = mk()
		ud = RH - T
		wall(t["Wall"], -ud, ud, F2, EV)
		TH.finish(t, era, -ud, ud, F2 + 0.5, EV - 0.8)
		frame(t, era, -ud, ud, ((F2, F2 + 0.5), (EV - 0.8, EV)), (0.0,) if era != 3 else ())
		if era == 1:
			gable_wall(t, RH, EV, P, drop(1, P), EV + P * RH, "Wall", rail=True, struts=True)
		Face(rot, sx * HW, -RZ).put(body, t)
	# ---- the corners: posts (1, 2, 4), stone quoins (3); era 5's pilasters stand on the faces
	for sx in (-1, 1):
		for zf, d_, v0, v1 in ((0.0, 1, 0, F2), (-ZJ, 1, F2, EV), (Z1, -1, 0, EV)):
			if era in (1, 2, 4):
				mbox(body["Beam"], sx * (HW - 0.9), sx * (HW + FP), max(v0, PL if era == 2 else 0), v1, zf - d_ * FP, zf + d_ * 0.9)
			elif era == 3:
				for k in range(int((v1 - max(v0, PL)) / 2.2)):
					y = max(v0, PL) + k * 2.2
					a = 1.5 if k % 2 else 0.9
					mbox(body["Stone"], sx * (HW - a), sx * (HW + 0.3), y + 0.05, y + 2.15, zf - d_ * 0.3, zf + d_ * (2.4 - a), 0.05)
			elif era == 5:
				mbox(body["Beam"], sx * (HW - 0.9), sx * (HW + 0.3), max(v0, PL), v1, zf - d_ * 0.3, zf + d_ * 0.9, 0.05)
	# ---- the bay, the porch, roofs, chimney, the era's own parts
	bay(body, era)
	porch(body, era)
	if era == 1:  # (thick rounded straw: five courses, a roll on the ridge and along both eaves)
		tmp = mk()
		ov = OV[1]
		ye, yt = EV - P * ov, EV + P * RH
		for s in (-1, 1):
			thatch(tmp["Roof"], (s * (RH + ov), ye), (0, yt), -(HW + ov), HW + ov, 5, TH_[1], 0.55, 0.0, 4.0)
			L.roll(tmp["Roof"], (s * (RH + ov - 0.2), HW + ov + 0.2, ye - 0.25), (s * (RH + ov - 0.2), -HW - ov - 0.2, ye - 0.25), 0.75)
		L.roll(tmp["Roof"], (0, HW + ov + 0.3, yt + 0.15), (0, -HW - ov - 0.3, yt + 0.15), 1.0)
		Face(-PI / 2, 0, -RZ).put(body, tmp)
	else:
		TH.hip(body["Roof"], MOULD[era], 0, HW, RZ, RH, EV, P, OV[era], TH_[era])
	top = gable_roof(body, era, 0.0, GH, EV, GP, -ZJ, 9.0, 1.0 if era > 1 else 1.4)
	if era == 5:
		G.lat(body["Gold"], [(0.0, top), (0.5, top + 0.2), (0.3, top + 0.8), (0.0, top + 0.9)], 8, 0, ZJ + 0.8)
		G.ball(body["Gold"], (0, ZJ + 0.8, top + 1.5), 0.7, 8, 4)
	chimney(body, era)
	if era == 4:
		tank(body)
		roof_pipe(body, top)
	out = {}
	for fld in FIELDS:
		m = body[fld]
		if not m.v:
			continue
		pn = mp.get(fld) or TH.EXTRA[fld]
		tgt = out.setdefault(pn, M())
		i = len(tgt.v)
		# built with the bay at -x; mirrored here so the chimney and bay stand on the viewer's LEFT as the sheet's (seen from the
		# front, Blender +x is the viewer's left): x negated, faces' winding reversed
		tgt.v.extend((-p[0], p[1], p[2]) for p in m.v)
		tgt.f.extend(tuple(i + j for j in reversed(f)) for f in m.f)
	return [("Inn%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("Inn%d" % e, (lambda e=e: inn(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("INN_ONLY")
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
		print("[inn] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, z %.2f .. %.2f m, foot y %.3f, slots %s" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[2] / S, hi[2] / S, lo[1] / S,
			",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	print("[inn] brief (m): body %.2f x %.2f, ground storey %.2f, jetty %.2f, eaves %.2f, ridge %.2f, cross gable %.2f, chimney top %.2f, door %.2f x %.2f, upper window %.2f x %.2f, bay %.2f wide %.2f high %.2f out sill %.2f, porch %.2f wide eaves %.2f, sign %.2f bottom %.2f" % (
		2 * HW / S, Z1 / S, (F2 - FL) / S, ZJ / S, EV / S, (EV + P * RH) / S, (EV + GP * GH) / S, CT / S, 2 * DW / S, DH / S, WW / S, WH / S,
		2 * BHW / S, (BT - BS) / S, BD / S, BS / S, 2 * PH / S, PE / S, (SU1 - SU0) / S, SV0 / S))
	if not ONLY:
		with open(G.OUT + "inn_rows.txt", "w") as fh:
			fh.write("\n".join(lines) + "\n")


def sheet():
	# the five eras from the front (3 over 2, as the owner's sheet), each with a 1.75 m figure before the door, one scale for
	# all; then the owner's sheet over ours (inn_compare.png)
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
		objs.append(G.to_object("Figure", fig, (-DX, PD + 1.5, 0), "Skin", 40))
		sc = bpy.context.scene
		d = Vector((0, 1.0, 0.12)).normalized()
		cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
		sc.collection.objects.link(cam)
		cam.data.type = "ORTHO"
		cam.data.ortho_scale = 44.0
		cam.location = Vector((0, -6, 17.5)) + d * 150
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
	img.filepath_raw = G.OUT + "inn_sheet.png"
	img.file_format = "PNG"
	img.save()
	ref = bpy.data.images.load("C:/Roblox 3rd game/docs/areas/village-v2/inn-ref-sheet.jpg")
	ref.scale(3 * c, 2 * c)
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(2 * c, 3 * c, 4)
	both = np.ones((4 * c, 3 * c, 4), dtype=np.float32)
	both[2 * c:] = top
	both[:2 * c] = out
	img = bpy.data.images.new("Compare", 3 * c, 4 * c, alpha=True)
	img.pixels[:] = both.ravel()
	img.filepath_raw = G.OUT + "inn_compare.png"
	img.file_format = "PNG"
	img.save()


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.12), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True, cut=up)
	report()
	sheet()
