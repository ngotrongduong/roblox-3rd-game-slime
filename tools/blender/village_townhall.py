# The village TOWN HALL, one closed body per era (the owner's approved sheet docs/areas/village-v2/townhall-ref-sheet.jpg):
# TownHall1 .. TownHall5, worn as `TownHall{era}` (one mesh a material slot `TownHall{era}_{Paint}`, painted by slot name from
# BreedingStages PAINT; the pivot is the FRONT-CENTRE of the footprint (the main front wall's face) on the ground, the front on
# Blender +Y = Roblox -Z, as the landmarks' and the Keeper's Cottage's).
# BUILT WITH THE LANDMARKS' OWN BUILDERS (tools/blender/landmark_bodies.py, imported, not copied), as hamlet_cottage.py: Face,
# lbox / mbox / wall / courses / pblock, window, plank_door, thatch + roll (era 1), tile_roof + verge_tiles + ridge_rolls with
# the TILE and SLATE moulds (eras 2 to 5), gable_wall + rafter_pair, member / tbrace / rivet with RANK_FACE (timbers by rank, a
# rivet on the running timber's middle line at each joint), pipe3 + collar (era 4's copper, port to port), cl_pilaster +
# cl_entablature + cl_balustrade (era 5's marble). The landmarks' slots are merged into BreedingStages PAINT names by MAP
# (Egg2 = the blue of eras 2 and 5, and every era's banner).
# The sheet, every era: a long two-storey hall, a central bay a little forward under its own front gable, the clock tower
# rising behind that gable with a round cream clock, a balcony with a blue banner over the arched double door, three broad
# steps, two arched windows a floor on each wing with flower boxes, two lanterns by the door, a gold finial on the tower.
# Eras: 1 thatch + brown timber frame on cream plaster; 2 white boards, blue frames, blue slate roof; 3 grey stone, red tiles,
# wooden bands; 4 red brick, dark riveted iron, dark slates, two green goo-glass tanks on the roof piped into the tower;
# 5 white marble, gold trim, blue roof, a blue dome on the tower.
# REAL SIZE (the orchestrator's brief, metres -> studs at 1 m = 2.86 studs; a player is 1.75 m = 5 studs):
#   body 14.0 m wide (x +-20.02) x 10.0 m deep (z 0 .. 28.6 from the front wall's face)
#   floor of the ground storey on the plinth 0.51 m (1.46: three steps of 0.17 m = 0.486 each)
#   ground storey 4.0 m (11.44): the upper floor at 12.90; the eaves 8.0 m (22.88); the main ridge 11.1 m (31.75)
#   central bay 6.0 m wide (x +-8.58), 1.2 m forward (z -3.4 .. 0), its eaves 7.7 m (22.0), its gable's ridge 9.9 m (28.4)
#   clock tower 4.2 m wide (x +-6.0, z 0 .. 12.0), its walls to 12.9 m (37.0), its finial's tip 17.0 m (48.6)
#   clock face 1.8 m across (r 2.57), its centre 11.4 m (32.6)
#   double door 2.6 m wide (7.44) x 3.0 m high (8.58) to its arch's crown, on the top step (1.46)
#   steps: three, each 0.17 m high (0.486), 0.35 m deep (1.0), 5.0 m wide (14.3)
#   windows 1.1 x 1.8 m (3.15 x 5.15), sills 0.9 m (2.57) over each floor; the flower boxes under the sills
#   balcony on the upper floor, 1.05 m out (3.0) and 3.6 m wide (10.3), its railing 0.9 m (2.57); lanterns 2.5 m up (7.2)
# Closed body, no inside; sides finished (windows, bands), back plain. Budget about 6k-12k triangles a body (phones).
# Run: tools/blender/village_townhall.ps1. Out: art/models/granary/blender/ (TownHall{e}.fbx, previews, townhall_rows.txt,
# townhall_sheet.png: the five eras with a 1.75 m figure, townhall_compare.png: the owner's sheet over ours).
import json
import math
import os
import sys

os.environ["LANDMARK_BODIES"] = "NONE"
os.environ["LANDMARK_AUDIT"] = "1"
sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
import granary_pieces as G  # noqa: E402
import landmark_bodies as L  # noqa: E402
from granary_pieces import M  # noqa: E402
from landmark_bodies import (Face, T, RANK_FACE, SLATE, TILE, cl_balustrade, cl_entablature, cl_pilaster, collar, courses,  # noqa: E402
	gable_wall, lbox, mbox, member, pblock, pipe3, plank_door, rafter_pair, rivet, roll, ridge_rolls, seg, thatch, tile_roof,
	verge_tiles, wall, window)

PI = math.pi
S = 2.86
SLATE["scale"] = TILE["scale"] = 0.85  # (as the cottage: coarser tiles to keep a phone's budget)

HW, Z0, Z1, ZC = 20.02, 0.0, 28.6, 14.3  # half the width, the front wall's face, the back, the middle
FL = 1.46  # the ground storey's floor (three steps)
F2 = 12.90  # the upper floor (FL + 4.0 m)
EV = 22.88  # the eaves, 8.0 m
P = 0.45  # the main roof's pitch, low as the sheet's: ridge 22.88 + 0.45 * 14.3 = 29.3 (10.2 m)
BH, BZ, BE = 8.58, -3.4, 22.0  # the bay's half width, its front, its eaves
BP = 0.75  # the bay gable's pitch: ridge 22.0 + 0.75 * 8.58 = 28.4
TW, TZ0, TZ1, TB, TT = 6.0, 0.0, 12.0, 20.0, 37.0  # the tower's half width, front, back, foot (hidden), wall top
TC = (TZ0 + TZ1) / 2
CY, CR = 32.6, 2.57  # the clock's centre and radius (1.8 m across)
DW, DH = 3.72, 8.58  # the door's half width and height to its crown
WW, WHH = 3.15, 5.15  # a window, 1.1 x 1.8 m
SILL = 2.57  # 0.9 m over the floor
WV = (FL + SILL + WHH / 2, F2 + SILL + WHH / 2)  # the two floors' window centres
WU = (11.9, 16.7)  # the wings' windows (either side)
LH = 7.2  # the lanterns
FM = 0.5
FR, FP, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
TH = {1: 0.9, 2: 0.45, 3: 0.45, 4: 0.45, 5: 0.45}
OV = {1: 2.2, 2: 1.6, 3: 1.6, 4: 1.3, 5: 1.3}
MOULD = {2: SLATE, 3: TILE, 4: SLATE, 5: SLATE}
RH = {2: 1.6, 3: 2.4, 4: 2.2, 5: 2.8}  # a course's height (eras 2 boards, 3 stone, 4 brick, 5 ashlar)
RL = {2: 99.0, 3: 5.6, 4: 6.4, 5: 8.0}  # a block's length

FB_FIELDS = ("FBox", "FRim", "FBrk", "Soil", "Leaf2", "Bloom2")
FIELDS = L.K_FIELDS + ("Goo", "BayGlass", "Copper", "Steel", "Bark", "Leaf", "Bloom", "Banner", "Clock") + FB_FIELDS
# (2026-11-24: slots by what a part IS, the landmarks' era colours: roof covering Straw (1) / Tiles (2-5) and nothing else,
# structure and frames Wood, painted trims Trim, wall faces Paint, masonry Stone, era 4's brick Clay, the stack Chimney)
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
EXTRA = dict(Goo="Goo", BayGlass="Glass", Copper="Copper", Steel="Steel", Bark="Bark", Leaf="Leaf", Bloom="Bloom", Banner="Egg2",
	Clock="Marble", Soil="Soil", Leaf2="Leaf2", Bloom2="Bloom2")
PREVIEW = dict(Goo=(0.35, 0.9, 0.5), Glass=(0.75, 0.9, 0.95), Copper=(0.77, 0.44, 0.26), Steel=(0.3, 0.31, 0.34),
	Bark=(0.44, 0.31, 0.21), Leaf=(0.34, 0.63, 0.27), Bloom=(1.0, 0.95, 0.9), Glow=(1.0, 0.8, 0.45), Brass=(0.8, 0.62, 0.27),
	Tiles=(0.78, 0.28, 0.22), Straw=(0.93, 0.76, 0.3), Egg2=(0.2, 0.36, 0.78), Clay=(0.72, 0.34, 0.24), Marble=(0.95, 0.93, 0.88),
	Wood=(0.55, 0.32, 0.15), Paint=(0.96, 0.92, 0.84), Stone=(0.62, 0.62, 0.6), Iron=(0.24, 0.24, 0.27), Gold=(0.93, 0.75, 0.28),
	Chimney=(0.36, 0.35, 0.37), Trim=(0.55, 0.62, 0.45), Soil=(0.33, 0.22, 0.14), Leaf2=(0.46, 0.75, 0.32),
	Bloom2=(0.95, 0.42, 0.62))
# (previews in the game's era colours, the landmarks' own: the game paints by slot name)
PREVIEW_ERA = {1: dict(Wood=(0.64, 0.37, 0.16)),
	2: dict(Tiles=(0.78, 0.27, 0.23), Wood=(0.42, 0.6, 0.5), Paint=(0.96, 0.9, 0.78), Chimney=(0.7, 0.3, 0.22)),
	3: dict(Stone=(0.86, 0.8, 0.7), Wood=(0.55, 0.32, 0.16)),
	4: dict(Tiles=(0.26, 0.42, 0.73), Wood=(0.27, 0.29, 0.32), Chimney=(0.7, 0.3, 0.22)),
	5: dict(Tiles=(0.17, 0.33, 0.67), Paint=(0.97, 0.96, 0.94), Wood=(0.92, 0.9, 0.86), Stone=(0.86, 0.83, 0.78),
		Marble=(0.96, 0.95, 0.92), Chimney=(0.7, 0.3, 0.22))}


def mk():
	return {k: M() for k in FIELDS}


def drop(era, p):
	return TH[era] * math.hypot(1, p)


# ---------------------------------------------------------------- on a face (u across, v up, n out)
def _orient(m, f, ref):
	# append face f (indices into m.v) wound so its normal points away from `ref`
	p = [Vector(m.v[i]) for i in f]
	nrm = Vector((0, 0, 0))
	for i in range(len(p)):
		a, b = p[i], p[(i + 1) % len(p)]
		nrm += Vector(((a.y - b.y) * (a.z + b.z), (a.z - b.z) * (a.x + b.x), (a.x - b.x) * (a.y + b.y)))
	cen = sum(p, Vector((0, 0, 0))) / len(p)
	m.f.append(tuple(f) if nrm.dot(cen - Vector(ref)) >= 0 else tuple(reversed(f)))


def blob(m, c, rx, rz, ry, sides=5, seed=0):
	# a low-poly leafy mound (u, n, v): a pole, two rings, a pole; 15 faces, a little irregular
	i0 = m.add([(c[0], c[1], c[2] - rz)])
	for ring, (ca, sa) in enumerate(((0.8, -0.45), (0.75, 0.5))):
		m.add([(c[0] + rx * ca * (1 + 0.15 * math.sin(seed * 3.1 + k * 2.3 + ring)) * math.cos(2 * PI * (k + 0.5 * ring) / sides),
			c[1] + ry * ca * math.sin(2 * PI * (k + 0.5 * ring) / sides), c[2] + rz * sa) for k in range(sides)])
	top = m.add([(c[0], c[1], c[2] + rz)])
	a, b = i0 + 1, i0 + 1 + sides
	for k in range(sides):
		k2 = (k + 1) % sides
		_orient(m, (i0, a + k, a + k2), c)
		_orient(m, (a + k, a + k2, b + k), c)
		_orient(m, (a + k2, b + k2, b + k), c)
		_orient(m, (b + k, b + k2, top), c)


def star(m, c, r, tilt=0.7):
	# a flower head of five petals (u, n, v), facing out and up (tilt radians from out toward up), domed both sides: 20 tris
	nrm = Vector((0, math.cos(tilt), math.sin(tilt)))
	a, b = Vector((1, 0, 0)), Vector((0, -math.sin(tilt), math.cos(tilt)))
	cv = Vector(c)
	ring = m.add([tuple(cv + a * (rr * math.cos(PI / 2 + PI * k / 5)) + b * (rr * math.sin(PI / 2 + PI * k / 5)))
		for k in range(10) for rr in ((r if k % 2 == 0 else r * 0.42),)])
	f = m.add([tuple(cv + nrm * (r * 0.3))])
	for k in range(10):  # (front only: its back faces the wall and the leaves; 10 tris)
		_orient(m, (f, ring + k, ring + (k + 1) % 10), cv - nrm * r)


FB_SLOTS = {1: ("Wood", "Wood", "Iron"), 2: ("Wood", "Wood", "Iron"), 3: ("Wood", "Wood", "Iron"), 4: ("Iron", "Brass", "Iron"),
	5: ("Marble", "Gold", "Gold")}  # the flower box's body, rim, brackets by era


def flower_slots(mp, era):
	b, r, k = FB_SLOTS[era]
	mp.update(FBox=b, FRim=r, FBrk=k)


for _e, _d in MAP.items():
	flower_slots(_d, _e)


def flowerbox(t, u, w, vt, n0=0.08, brackets=True):
	# a window's flower box (face axes u, n out, v up), real size: ~1.2 m long (the window + 0.1 m), 0.26 m high, 0.23 m deep,
	# its top `vt` just under the sill: two planks with a seam, a rim, two iron brackets to the wall; soil, leafy mounds, trailing
	# strands over the front, seven heads in two colours proud of the leaves. ~350 triangles.
	hl, H, D = (w + 0.3) / 2, 0.75, 0.66
	n1, vb = n0 + D, vt - H
	lbox(t["FBox"], u - hl, u + hl, vb, vt - 0.1, n0, n1 - 0.05)  # (the box: the lower plank's face)
	pl = t["FBox"].add([(u - hl, n1 - 0.05, vb + H / 2), (u + hl, n1 - 0.05, vb + H / 2), (u + hl, n1 + 0.02, vb + H / 2 + 0.02),
		(u - hl, n1 + 0.02, vb + H / 2 + 0.02), (u + hl, n1 + 0.02, vt - 0.1), (u - hl, n1 + 0.02, vt - 0.1)])
	for f in ((0, 1, 2, 3), (3, 2, 4, 5)):  # (the upper plank's face, proud of the lower: the seam is its lip)
		_orient(t["FBox"], tuple(pl + j for j in f), (u, n0, vb))
	lbox(t["FRim"], u - hl - 0.06, u + hl + 0.06, vt - 0.12, vt, n0 - 0.02, n1 + 0.06)
	if brackets:  # (two triangular brackets from the wall under the box)
		for s in (-1, 1):
			ub = u + s * (hl - 0.5)
			sec = [(n0, vb - 0.7), (n0, vb), (n1 - 0.1, vb)]
			i0 = t["FBrk"].add([(ub + d, nn, vv) for d in (-0.07, 0.07) for nn, vv in sec])
			ref = (ub, n0 + 0.15, vb - 0.15)
			for f in ((0, 1, 2), (3, 4, 5), (0, 2, 5, 3), (1, 2, 5, 4), (0, 1, 4, 3)):
				_orient(t["FBrk"], tuple(i0 + j for j in f), ref)
	so = t["Soil"].add([(u - hl + 0.1, n0 + 0.06, vt - 0.06), (u + hl - 0.1, n0 + 0.06, vt - 0.06),
		(u + hl - 0.1, n1 - 0.06, vt - 0.06), (u - hl + 0.1, n1 - 0.06, vt - 0.06)])
	t["Soil"].f.append((so, so + 1, so + 2, so + 3))  # (the soil's face, just under the rim, facing up)
	nm = n0 + D * 0.55
	for k, (f, r) in enumerate(((-0.66, 0.8), (0.0, 0.86), (0.66, 0.8))):  # (mounds spilling a little over the ends and front)
		blob(t["Leaf"], (u + f * hl, nm + 0.1 + 0.05 * (k % 2), vt + 0.1 + 0.06 * (k % 3)), r, r * 0.55, 0.5, 4, k)
	for f, dl in ((-0.45, 0.85), (0.55, 0.65)):  # (trailing strands over the front edge: a leafy blade each)
		us = u + f * hl
		i0 = t["Leaf2"].add([(us - 0.16, n1 + 0.07, vt + 0.05), (us + 0.16, n1 + 0.07, vt + 0.05), (us + 0.2, n1 + 0.14, vt - dl),
			(us - 0.04, n1 + 0.12, vt - dl - 0.15)])
		_orient(t["Leaf2"], (i0, i0 + 1, i0 + 2, i0 + 3), (us, n0, vt))
	for k, (f, dv, dn) in enumerate(((-0.8, 0.5, 0.1), (-0.48, 0.7, -0.04), (-0.15, 0.55, 0.14), (0.18, 0.74, 0.0),
			(0.5, 0.52, 0.12), (0.82, 0.66, 0.0))):
		star(t["Bloom" if k % 2 == 0 else "Bloom2"], (u + f * hl, n1 + 0.1 + dn, vt + dv + 0.12), 0.26 + 0.03 * (k % 3))


def chimney_stack(body, era, x0, x1, z0, z1, yb, ys, sides=(0, 1, 2, 3), course=1.1, block=3.2):
	# a masonry stack in the module axes (x, y up, z back) from yb to ys: a core, then on each face in `sides` (0 front -z, 1 +x,
	# 2 back +z, 3 -x) courses of proud blocks ~0.385 m tall with bevelled joints, every other course half a block on (reads as
	# stone blocks or brick under the game's Chimney paint)
	m = body["Chimney"]
	mbox(m, x0, x1, yb, ys, z0, z1)
	rows = max(1, round((ys - yb) / course))
	h = (ys - yb) / rows
	pr, ch, gap = 0.08, 0.06, 0.03
	for sd in sides:
		if sd in (0, 2):
			o, a, nv, ln = Vector((x0, 0, z0 if sd == 0 else z1)), Vector((1, 0, 0)), Vector((0, 0, -1 if sd == 0 else 1)), x1 - x0
		else:
			o, a, nv, ln = Vector((x1 if sd == 1 else x0, 0, z0)), Vector((0, 0, 1)), Vector((1 if sd == 1 else -1, 0, 0)), z1 - z0
		n = max(1, round(ln / block))
		step = ln / n
		for r in range(rows):
			cuts = [step * k for k in range(n + 1)]
			if r % 2:
				cuts = [0.0] + [step * (k + 0.5) for k in range(n)] + [ln]
			v0, v1 = yb + r * h + gap, yb + (r + 1) * h - gap
			for c0, c1 in zip(cuts, cuts[1:]):
				c0, c1 = c0 + gap, c1 - gap
				back = [(c0, v0), (c1, v0), (c1, v1), (c0, v1)]
				front = [(c0 + ch, v0 + ch), (c1 - ch, v0 + ch), (c1 - ch, v1 - ch), (c0 + ch, v1 - ch)]

				def P(cu, vv, d):
					q = o + a * cu + nv * d
					return (q.x, -q.z, vv)
				i0 = m.add([P(cu, vv, 0.0) for cu, vv in back] + [P(cu, vv, pr) for cu, vv in front])
				mid = o + a * ((c0 + c1) / 2) - nv * 1.0
				ref = (mid.x, -mid.z, (v0 + v1) / 2)
				_orient(m, (i0 + 4, i0 + 5, i0 + 6, i0 + 7), ref)
				for i in range(4):
					j = (i + 1) % 4
					_orient(m, (i0 + i, i0 + j, i0 + 4 + j, i0 + 4 + i), ref)


def flowers(t, u, w, v0):
	# a window's flower box under its sill (v0 the sill's underside)
	flowerbox(t, u, w, v0 - 0.02)


def win(t, u, vc, w=WW, h=WHH, box=True):
	# the landmarks' arched window of four panes in its frame; the parts inside the wall's inner face are dropped (closed body)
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
		flowers(t, u, w, vc - h / 2 - 0.26)


def finish(t, era, u0, u1, v0, v1):
	# a storey's finish: boards (2), stone (3), brick (4), ashlar (5), proud 0.04 so frames and panes stand out of it
	if era == 1:
		return
	rows = max(2, round((v1 - v0) / RH[era]))
	courses(t["Lower"], u0, u1, v0, v1, -0.05, 0.04 if era != 3 else 0.06, rows, RL[era], 0.03, pblock)


def frame(t, era, u0, u1, posts, top=EV, plain=False):
	# a face's frame by era: bands at the sill, the upper floor and the eaves; posts between the windows (eras 1, 2, 4), the
	# rivets on the bands' middle lines at each post (eras 1 and 4); era 5 entablatures and pilasters; era 3 bands only
	if era == 5 and plain:  # (the back: two marble bands with a gold line, no dentils, for the budget)
		for v in (F2 - 0.7, top - 1.35):
			lbox(t["Beam"], u0, u1, v, v + 1.0, -0.05, 0.4)
			lbox(t["Gold"], u0 - 0.1, u1 + 0.1, v + 1.0, v + 1.35, -0.05, 0.55)
		return
	if era == 5:
		cl_entablature(t, u0, u1, F2 - 0.7, 0.0, 3.4)
		cl_entablature(t, u0, u1, top - 1.35, 0.0, 3.4)
		for u in posts:
			cl_pilaster(t, u, FL, F2 - 0.7, 1.0, 0.3, True)
			cl_pilaster(t, u, F2 + 0.65, top - 1.35, 1.0, 0.3, True)
		return
	fm = {1: FM, 2: 0.3, 3: 0.4, 4: FM}[era]
	bands = ((FL - 0.1, FL + 0.6), (F2 - 0.45, F2 + 0.45), (top - 0.9, top)) if era != 3 else ((F2 - 0.4, F2 + 0.4), (top - 0.8, top))
	for a, b in bands:
		lbox(t["Beam"], u0 - 0.2, u1 + 0.2, a, b, -0.1, fm)
	if era == 3:
		return
	pw = 0.45 if era != 2 else 0.35
	for u in posts:
		for (a0, a1), (b0, b1) in zip(bands, bands[1:]):
			lbox(t["Beam"], u - pw, u + pw, a1, b0, -0.1, fm * RANK_FACE["post"])
		if era in (1, 4):
			for a, b in bands:
				rivet(t, u, (a + b) / 2, fm - 0.01, 0.2, "Iron" if era == 1 else "Cap")


def plinth(t, u0, u1, out=0.3):
	lbox(t["Stone"], u0, u1, 0, FL, -T, out)


def lantern(t, u, v, era):
	# a lantern on an iron arm out of the wall: arm, cap, four posts, the light, a foot
	lf = "Gold" if era == 5 else "Iron"
	lbox(t[lf], u - 0.12, u + 0.12, v + 0.9, v + 1.15, 0.0, 1.3)
	lbox(t[lf], u - 0.12, u + 0.12, v + 1.15, v + 1.5, 1.05, 1.3)
	lbox(t[lf], u - 0.45, u + 0.45, v + 0.62, v + 0.9, 0.75, 1.65)
	for su in (-1, 1):
		for sn in (-1, 1):
			lbox(t[lf], u + su * 0.36 - 0.05, u + su * 0.36 + 0.05, v - 0.55, v + 0.62, 1.2 + sn * 0.36 - 0.05, 1.2 + sn * 0.36 + 0.05)
	G.ball(t["Glass"], (u, 1.2, v + 0.02), 0.42, 6, 3)
	lbox(t[lf], u - 0.42, u + 0.42, v - 0.75, v - 0.55, 0.78, 1.62)
	lbox(t["Beam" if era != 5 else "Gold"], u - 0.3, u + 0.3, v - 0.6, v + 1.7, -0.1, 0.2)  # (its back plate)


def door(t, era):
	# the arched double door on the top step: two leaves of planks to the spring, an arched head of planks, the frame round
	# it (jambs, an arch of short members), two ring handles
	spring = FL + DH - DW * 0.62
	plank_door(t, DW, spring - FL, FL, "Frame")
	pts = [(u, v) for u, v in seg(2 * DW, spring, DH - (spring - FL))]
	G.prism(t["Shutters"], [(DW, spring), (-DW, spring)] + pts[::-1], -0.02, 0.08)
	lbox(t["Iron"], -0.06, 0.06, FL + 0.05, FL + DH - 0.1, 0.0, 0.13)
	ar = [(u * 1.08, (v - spring) * 1.08 + spring + 0.25) for u, v in seg(2 * DW, spring, DH - (spring - FL), 6)]
	for a, b in zip(ar, ar[1:]):
		member(t["Frame"], a, b, 0.6, -0.06, 0.3)
	for s in (-1, 1):
		L.ring(t["Gold" if era == 5 else "Iron"], (s * 0.55, 0.12, FL + 3.4))
		lbox(t["Frame"], s * DW - 0.0 * s, s * (DW + 0.55), FL, spring + 0.3, -0.06, 0.3)


def clock(t, era):
	# the round cream clock (1.8 m across) in its rim, twelve hour marks, the hour hand at ten, the minute hand at twelve
	rim = "Gold" if era in (4, 5) else "Beam"
	pipe3(t[rim], [(0, -0.1, CY), (0, 0.3, CY)], CR + 0.4, 0.0, 20)
	pipe3(t["Clock"], [(0, -0.1, CY), (0, 0.42, CY)], CR, 0.0, 20)
	for k in range(12):
		a = 2 * PI * k / 12
		r = 0.17 if k % 3 == 0 else 0.11
		rivet(t, (CR - 0.42) * math.sin(a), CY + (CR - 0.42) * math.cos(a), 0.41, r, "Iron")
	member(t["Iron"], (0.15, CY - 0.1), (-1.15, CY + 0.72), 0.26, 0.42, 0.52)
	member(t["Iron"], (0, CY - 0.3), (0, CY + 1.95), 0.18, 0.5, 0.6)
	rivet(t, 0, CY, 0.6, 0.22, "Iron")


def banner(t, era, n):
	# the blue banner under the balcony's rail, from a gold rod, a point at its foot (era 5: a gold crown on it)
	top, w = F2 + 1.6, 1.25
	lbox(t["Gold"], -w - 0.3, w + 0.3, top, top + 0.25, n, n + 0.25)
	G.prism(t["Banner"], [(w, top), (-w, top), (-w, F2 - 1.7), (0, F2 - 2.6), (w, F2 - 1.7)], n + 0.25, n + 0.4)
	if era == 5:
		G.prism(t["Gold"], [(-0.6, F2 - 0.6), (0.6, F2 - 0.6), (0.7, F2 + 0.5), (0.3, F2 + 0.1), (0, F2 + 0.6), (-0.3, F2 + 0.1),
			(-0.7, F2 + 0.5)], n + 0.4, n + 0.5)


def balcony(body, t, era):
	# the balcony on the upper floor: a slab on two corbels, a balustrade on its front and ends, a flower box behind the rail
	nb, hw = 3.0, 5.15
	lbox(t["Stone"], -hw, hw, F2 - 0.55, F2, -0.1, nb)
	cb = t["Beam" if era != 4 else "Iron"]
	for s in (-1, 1):  # (two stepped corbels under the slab)
		u = s * (hw - 1.0)
		lbox(cb, u - 0.4, u + 0.4, F2 - 1.25, F2 - 0.55, -0.1, 2.0)
		lbox(cb, u - 0.4, u + 0.4, F2 - 2.1, F2 - 1.25, -0.1, 0.9)
	bal = {"Beam": t["Stone"] if era != 5 else t["Beam"], "Wall": t["Clock"] if era not in (4, 5) else t["Stone"], "Gold": t["Gold"]}
	cl_balustrade(bal, -hw + 0.3, hw - 0.3, F2, nb - 0.3, 2.57, 3.4, 0.62, 6, True)
	for s in (-1, 1):  # (two boxes behind the rail, standing on the slab's back)
		flowerbox(t, s * 1.9, 3.3, F2 + 2.4, 1.5, False)
		lbox(t["FBrk"], s * 1.9 - 0.15, s * 1.9 + 0.15, F2, F2 + 1.65, 1.7, 2.0)
	banner(t, era, nb)
	# the ends' railings, built on their own faces (u along the end, n out of it)
	for s in (-1, 1):
		e = mk()
		eb = {"Beam": e["Stone"] if era != 5 else e["Beam"], "Wall": e["Clock"] if era not in (4, 5) else e["Stone"], "Gold": e["Gold"]}
		u0, u1 = (-nb + 0.3, -0.3) if s > 0 else (0.3, nb - 0.3)
		cl_balustrade(eb, u0, u1, F2, 0.0, 2.57, 3.0, 0.62, 6, True)
		yield s, e


# ---------------------------------------------------------------- the roofs (module axes: x, y up, z back)
def hip(r, mould, cx, hx, zc, hz, ey, pitch, ov, th, finial=None):
	# a hipped roof of the TILE / SLATE moulds over walls hx x hz round (cx, zc), eaves `ov` out: four slopes cut along the
	# hips, verge tiles over the hips, ridge rolls along the ridge (none on a pyramid)
	xe, ze = hx + ov, hz + ov
	ye = ey - pitch * ov
	m = min(xe, ze)
	yt = ye + pitch * m
	for s in (-1, 1):
		pe = zc + s * ze
		tile_roof(r, "x", (pe, ye), (pe - s * m, yt), cx - xe, cx + xe, th, cut=lambda p, pe=pe: cx + xe - abs(p - pe),
			cut0=lambda p, pe=pe: cx - xe + abs(p - pe), mould=mould)
		pe = cx + s * xe
		tile_roof(r, "z", (pe, ye), (pe - s * m, yt), zc - ze, zc + ze, th, cut=lambda p, pe=pe: zc + ze - abs(p - pe),
			cut0=lambda p, pe=pe: zc - ze + abs(p - pe), mould=mould)
	xr = xe - m
	for sx in (-1, 1):
		for sz in (-1, 1):
			ridge_rolls(r, (cx + sx * xe, ye + 0.3, zc + sz * ze), (cx + sx * xr, yt + 0.3, zc + sz * (ze - m)), mould=mould)
	if xr > 0.5:
		ridge_rolls(r, (cx - xr, yt + 0.3, zc), (cx + xr, yt + 0.3, zc), mould=mould)
	return yt


def thatch_x(body, cx, hz, zc, x0, x1, ey, pitch, ov, th, rows):
	# era 1's straw, two slopes running along x (built along z and turned a quarter, as the cottage's cross roof), a roll on top
	tmp = mk()
	ye, top = ey - pitch * ov, ey + pitch * hz
	for s in (-1, 1):
		thatch(tmp["Roof"], (s * (hz + ov), ye), (0, top), -(x1 + ov - cx), -(x0 - ov - cx), rows, th, 0.5, 0.0, 4.0)
	roll(tmp["Roof"], (0, x1 + ov - cx + 0.25, top + 0.1), (0, x0 - ov - cx - 0.25, top + 0.1), 0.85)
	Face(-PI / 2, cx, -zc).put(body, tmp)
	return top


def main_roof(body, era):
	if era == 1:
		return thatch_x(body, 0, ZC, ZC, -HW, HW, EV, P, OV[1], TH[1], 4)
	return hip(body["Roof"], MOULD[era], 0, HW, ZC, ZC, EV, P, OV[era], TH[era])


def bay_roof(body, era):
	# the bay's gabled roof, ridge along z from its front to inside the tower
	ov, th, r = 1.0 if era > 1 else 1.6, TH[era], body["Roof"]
	ex, ey = BH + ov, BE - BP * ov
	top = BE + BP * BH
	z0, z1 = BZ - ov, 3.0
	if era == 1:
		for s in (-1, 1):
			thatch(r, (s * ex, ey), (0, top), z0, z1, 3, 0.8, 0.45, 0.0, 3.0)
		roll(r, (0, -(z0 - 0.25), top + 0.1), (0, -z1, top + 0.1), 0.6)
		return
	mould = MOULD[era]
	slant = math.hypot(1, BP)
	for s in (-1, 1):
		tile_roof(r, "z", (s * ex, ey), (0, top), z0, z1, th, mould=mould)
		verge_tiles(r, (s * (ex + 0.15), ey, z0 + 0.45), (0, top, z0 + 0.45), off=(s * BP * 0.3 / slant, 0.3 / slant, 0), mould=mould)
	ridge_rolls(r, (0, top + 0.25, z0 - 0.3), (0, top + 0.25, z1), mould=mould)


def tower_roof(body, era):
	# eras 1 to 4: a steep hipped cap (era 1: straw, two slopes and straw gables) and a gold finial to 17.0 m; era 5: a drum,
	# a blue dome with gold ribs, gold urns on the corners and the finial
	g = body["Gold"]
	X, Y = 0.0, -TC
	if era == 5:
		mbox(body["Beam"], -TW - 0.5, TW + 0.5, TT, TT + 0.6, TZ0 - 0.5, TZ1 + 0.5, 0.05)
		mbox(g, -TW - 0.55, TW + 0.55, TT + 0.6, TT + 0.8, TZ0 - 0.55, TZ1 + 0.55)
		G.lat(body["Beam"], [(0.0, TT + 0.8), (5.0, TT + 0.8), (5.0, TT + 2.0), (0.0, TT + 2.0)], 16, X, Y)
		G.lat(g, [(5.15, TT + 1.9), (5.15, TT + 2.25)], 16, X, Y, cap_bottom=True)
		R, y0 = 4.9, TT + 2.2
		G.lat(body["Roof"], [(0.0, y0)] + [(R * math.cos(PI / 2 * k / 7), y0 + R * 0.95 * math.sin(PI / 2 * k / 7)) for k in range(7)]
			+ [(0.0, y0 + R * 0.95)], 16, X, Y)
		for k in range(8):
			a = 2 * PI * (k + 0.5) / 8
			pts = [(X + (R + 0.08) * math.cos(PI / 2 * j / 5) * math.cos(a), Y + (R + 0.08) * math.cos(PI / 2 * j / 5) * math.sin(a),
				y0 + (R * 0.95 + 0.08) * math.sin(PI / 2 * j / 5)) for j in range(5)]
			pipe3(g, pts, 0.16, 0.0, 4)
		top = y0 + R * 0.95
		G.lat(g, [(0.0, top - 0.2), (0.9, top - 0.1), (0.7, top + 0.6), (0.3, top + 0.9), (0.3, top + 1.6), (0.0, top + 1.6)], 10, X, Y)
		G.ball(g, (X, Y, top + 2.4), 0.9, 10, 5)
		G.lat(g, [(0.0, top + 3.1), (0.25, top + 3.2), (0.0, 48.6)], 6, X, Y)
		for sx in (-1, 1):
			for sz in (TZ0, TZ1):
				G.lat(g, [(0.0, TT + 0.8), (0.55, TT + 0.8), (0.3, TT + 1.3), (0.6, TT + 1.9), (0.0, TT + 2.6)], 8, sx * (TW - 0.1), -sz)
				G.ball(g, (sx * (TW - 0.1), -sz, TT + 2.8), 0.4, 6, 3)
		return
	ov = 1.0
	if era == 1:  # (a four-sided straw cap with a thick ragged-free eave: the thatch builder lays two slopes only)
		top = TT + 6.4
		G.lat(body["Roof"], [(0.0, TT - 0.9), ((TW + 1.6) * 1.414, TT - 0.9), ((TW + 1.6) * 1.414, TT - 0.2), (0.0, top)], 4, X, Y,
			phase=PI / 4)
	else:
		mbox(body["Beam"], -TW - 0.35, TW + 0.35, TT - 0.7, TT, TZ0 - 0.35, TZ1 + 0.35)
		top = hip(body["Roof"], MOULD[era], 0, TW, TC, TW, TT, 1.0, ov, TH[era])
	G.lat(g, [(0.0, top - 0.6), (0.6, top - 0.5), (0.55, top + 0.6), (0.3, top + 1.0), (0.0, top + 1.0)], 8, X, Y)
	G.ball(g, (X, Y, top + 1.8), 0.85, 8, 4)
	G.lat(g, [(0.0, top + 2.5), (0.22, top + 2.6), (0.0, 48.6)], 6, X, Y)


# ---------------------------------------------------------------- the tower's walls
def tower(body, era):
	faces = (("f", Face(0, 0, -TZ0), TW), ("b", Face(PI, 0, -TZ1), TW), ("r", Face(-PI / 2, TW, -TC), TC - TZ0 - T),
		("l", Face(PI / 2, -TW, -TC), TC - TZ0 - T))
	for tag, face, hu in faces:
		t = mk()
		wall(t["Wall"], -hu, hu, TB, TT)
		if era in (2, 3, 4, 5) and tag == "f":
			rows = max(2, round((TT - TB) / RH[era]))
			courses(t["Lower"], -hu, hu, TB, TT, -0.05, 0.04 if era != 3 else 0.06, rows, RL[era], 0.03, pblock)
		cu = hu if tag in "fb" else hu + T
		if era in (1, 4):
			# corner posts, a rail under the clock and the plate, rivets on the rails at the posts
			for a, b in ((CY - CR - 1.3, CY - CR - 0.6), (TT - 0.8, TT)):
				lbox(t["Beam"], -cu - 0.2, cu + 0.2, a, b, -0.1, FM)
				for s in (-1, 1):
					rivet(t, s * (cu - 0.5), (a + b) / 2, FM - 0.01, 0.2, "Iron" if era == 1 else "Cap")
			for s in (-1, 1):
				lbox(t["Beam"], s * (cu - 0.5) - 0.5, s * (cu - 0.5) + 0.5, TB, TT - 0.8, -0.1, FP)
			if era == 1 and tag == "f":
				for s in (-1, 1):  # (braces either side of the clock, from the rail to the posts)
					a, b = (s * (cu - 1.0), CY - CR - 0.6), (s * (cu - 1.0), TT - 0.8)
					L.tbrace(t, (s * (CR + 0.9), CY - CR - 0.6), (s * (cu - 1.0), CY + 0.4), 0.5, -0.05, FB,
						[L.cut_u(s * (cu - 1.0), -s), L.cut_v(CY - CR - 0.6, 1)], 0.6, heads=False)
		elif era == 2:
			for s in (-1, 1):
				lbox(t["Beam"], s * (cu - 0.45) - 0.45, s * (cu - 0.45) + 0.45, TB, TT, -0.1, 0.35)
			lbox(t["Beam"], -cu - 0.1, cu + 0.1, CY - CR - 1.1, CY - CR - 0.5, -0.1, 0.35)
		elif era == 3:
			for s in (-1, 1):
				lbox(t["Stone"], s * (cu - 0.5) - 0.5, s * (cu - 0.5) + 0.5, TB, TT, -0.1, 0.3)
			lbox(t["Beam"], -cu - 0.2, cu + 0.2, CY - CR - 1.1, CY - CR - 0.4, -0.1, 0.4)
		elif era == 5:
			for s in (-1, 1):
				cl_pilaster(t, s * (cu - 0.6), TB, TT - 1.35, 1.1, 0.3, True)
			if tag == "f":
				cl_entablature(t, -cu, cu, TT - 1.35, 0.0, 3.0)
			else:
				lbox(t["Gold"], -cu - 0.1, cu + 0.1, TT - 0.6, TT, -0.05, 0.5)
		if tag == "f":
			clock(t, era)
		face.put(body, t)


# ---------------------------------------------------------------- era 4: the goo tanks on the roof, piped into the tower
def tanks(body):
	# a tank a side on the main roof (x +-13.6, z 7.0): an iron foot sunk into the slates, a glass drum with green goo, an iron
	# cap. Its pipe leaves a gold flange on the CAP's body (its port, landmark-build item 24), runs 0.9 out, rises to 36.0 and
	# runs level into the tower's side wall through a gold collar: tank to tower, port to port
	for s in (-1, 1):
		x, z = s * 13.6, 7.0
		X, Y = x, -z
		G.lat(body["Iron"], [(0.0, 24.6), (2.1, 24.6), (2.1, 28.2), (0.0, 28.2)], 10, X, Y)
		G.lat(body["BayGlass"], [(0.0, 28.2), (1.9, 28.2), (1.9, 33.6), (0.0, 33.6)], 10, X, Y)
		G.lat(body["Goo"], [(0.0, 28.4), (1.65, 28.4), (1.65, 32.6), (0.0, 32.6)], 10, X, Y)
		for y in (28.3, 33.5):
			G.lat(body["Iron"], [(2.0, y - 0.15), (2.0, y + 0.15)], 10, X, Y, cap_bottom=True)
		for k in range(6):
			a = 2 * PI * k / 6
			G.bar(body["Iron"], (X + 1.95 * math.cos(a), Y + 1.95 * math.sin(a), 28.2), (X + 1.95 * math.cos(a), Y + 1.95 * math.sin(a), 33.6), 0.16, 0.16)
		G.lat(body["Iron"], [(0.0, 33.6), (2.15, 33.6), (2.15, 34.8), (1.2, 35.6), (0.0, 35.6)], 10, X, Y)
		G.ball(body["Cap"], (X, Y, 36.0), 0.45, 6, 3)
		port = (x - s * 2.1, 34.2, z)
		pts = [(x - s * 1.6, 34.2, z), (x - s * 3.0, 34.2, z), (x - s * 3.0, 36.0, z), (s * (TW - 0.4), 36.0, z)]
		B = [(p[0], -p[2], p[1]) for p in pts]
		pipe3(body["Copper"], B, 0.42, 0.9, 10)
		collar(body["Cap"], (port[0], -z, port[1]), (port[0] - s, -z, port[1]), 0.62, 0.35, 10)
		collar(body["Cap"], (s * TW, -z, 36.0), (s * (TW + 1), -z, 36.0), 0.62, 0.4, 10)
		collar(body["Cap"], (s * 8.6, -z, 36.0), (s * 9.6, -z, 36.0), 0.55, 0.25, 10)


# ---------------------------------------------------------------- the hall
def townhall(era):
	mp = MAP[era]
	for pn, c in PREVIEW.items():
		G.COL[pn] = c
	for pn, c in PREVIEW_ERA.get(era, {}).items():
		G.COL[pn] = c
	body = mk()
	ws = (FL, F2), (F2, EV)
	# ---- the front wings (the bay stands over the middle)
	t = mk()
	wall(t["Wall"], -HW, HW, 0, EV)
	plinth(t, -HW - 0.3, HW + 0.3)
	for s in (-1, 1):
		for v0, v1 in ws:
			finish(t, era, s * BH if s > 0 else -HW, HW if s > 0 else -BH, v0, v1)
		for u in WU:
			for vc in WV:
				win(t, s * u, vc)
	frame(t, era, -HW, HW, (-19.5, -14.3, -9.2, 9.2, 14.3, 19.5))
	Face(0, 0, -Z0).put(body, t)
	# ---- the back: plain (plinth, bands, corner posts)
	t = mk()
	wall(t["Wall"], -HW, HW, 0, EV)
	plinth(t, -HW - 0.3, HW + 0.3)
	frame(t, era, -HW, HW, (-19.5, 19.5), plain=True)
	Face(PI, 0, -Z1).put(body, t)
	# ---- the sides: finish, two windows a floor, bands, posts
	ud = ZC - T
	for face in (Face(-PI / 2, HW, -ZC), Face(PI / 2, -HW, -ZC)):
		t = mk()
		wall(t["Wall"], -ud, ud, 0, EV)
		plinth(t, -ud, ud)
		for vc in WV:  # (one window a floor on a side: the sheet never shows the sides, the budget is a phone's)
			win(t, 0.0, vc)
		frame(t, era, -ud, ud, (-ZC + 0.8, ZC - 0.8), plain=True)
		if era == 1:
			gable_wall(t, ZC, EV, P, drop(1, P), EV + P * ZC, "Wall", rail=True, struts=True)
		face.put(body, t)
	# ---- the corners: posts (1, 2, 4), quoins (3); era 5 has its pilasters on the faces
	for sx in (-1, 1):
		for zf, d in ((Z0, 1), (Z1, -1)):
			if era in (1, 2, 4):
				mbox(body["Beam"], sx * (HW - 1.0), sx * (HW + FP), 0 if era != 2 else FL, EV, zf - d * FP, zf + d * 1.0)
			elif era == 3:
				for k in range(int((EV - FL) / 2.2)):
					y = FL + k * 2.2
					a = 1.6 if k % 2 else 1.0
					mbox(body["Stone"], sx * (HW - a), sx * (HW + 0.3), y + 0.05, y + 2.15, zf - d * 0.3, zf + d * (2.6 - a), 0.05)
	# ---- the bay: its front (door, balcony, the big window, lanterns, steps, the gable), its two short sides
	t = mk()
	wall(t["Wall"], -BH, BH, 0, BE)
	plinth(t, -BH - 0.3, BH + 0.3, 0.2)
	for v0, v1 in ws:
		finish(t, era, -BH, BH, v0, min(v1, BE))
	for k in range(3):  # (the three steps: 0.17 m high, 0.35 m deep, 5.0 m wide)
		lbox(t["Stone"], -7.15, 7.15, k * 0.486, (k + 1) * 0.486, -0.1, (3 - k) * 1.0, 0.04)
	door(t, era)
	for s in (-1, 1):
		lantern(t, s * 6.0, FL + LH - 1.46 - 0.4, era)
	win(t, 0, F2 + 3.4, 4.0, 6.0, False)
	frame(t, era, -BH, BH, (-7.9, 7.9), top=BE)
	gable_wall(t, BH, BE, BP, drop(era, BP), BE + BP * BH, "Wall", rail=era in (2, 3, 5), struts=False)
	if era in (1, 4):
		rafter_pair(t["Beam"], BP, BE, BE + BP * BH, drop(era, BP))
		tv = BE + 0.9
		lbox(t["Beam"], -BH + 1.4, BH - 1.4, BE - 0.1, tv, -0.1, FM)
		lbox(t["Beam"], -0.35, 0.35, tv, BE + BP * BH - drop(era, BP) - 0.4, -0.1, FP)
		rivet(t, 0, (BE - 0.1 + tv) / 2, FM - 0.01, 0.22, "Iron" if era == 1 else "Cap")
	if era == 5:
		G.ball(t["Gold"], (0, 0.3, BE + 3.0), 0.7, 8, 4)
	ends = list(balcony(body, t, era))
	Face(0, 0, -BZ).put(body, t)
	for s, e in ends:  # (the balcony's end railings: their faces at x = +-4.85, u along z from the bay's face out)
		(Face(-PI / 2, s * 4.85, -BZ) if s > 0 else Face(PI / 2, s * 4.85, -BZ)).put(body, e)
	for face in (Face(-PI / 2, BH, BZ / 2), Face(PI / 2, -BH, BZ / 2)):
		t = mk()
		hu = -BZ / 2
		wall(t["Wall"], -hu, hu, 0, BE)
		plinth(t, -hu - 0.3, hu)
		face.put(body, t)
	for sx in (-1, 1):  # (the bay's front corners)
		if era in (1, 2, 4):
			mbox(body["Beam"], sx * (BH - 0.9), sx * (BH + FP), FL if era == 2 else 0, BE, BZ - FP, BZ + 0.9)
		elif era == 3:
			mbox(body["Stone"], sx * (BH - 0.9), sx * (BH + 0.3), FL, BE, BZ - 0.3, BZ + 0.9, 0.05)
		elif era == 5:
			mbox(body["Beam"], sx * (BH - 0.9), sx * (BH + 0.3), FL, BE, BZ - 0.3, BZ + 0.9, 0.05)
			G.ball(body["Gold"], (sx * BH, -BZ, BE + 0.9), 0.55, 8, 4)
	# ---- roofs, tower, the era's own parts
	main_roof(body, era)
	bay_roof(body, era)
	tower(body, era)
	tower_roof(body, era)
	if era == 4:
		tanks(body)
	if era == 5:
		xr = HW - ZC
		for sx in (-1, 1):  # (gold urns on the main ridge's ends)
			G.lat(body["Gold"], [(0.0, EV + P * ZC), (0.6, EV + P * ZC + 0.2), (0.3, EV + P * ZC + 0.8), (0.6, EV + P * ZC + 1.4),
				(0.0, EV + P * ZC + 2.0)], 8, sx * xr, -ZC)
			G.ball(body["Gold"], (sx * xr, -ZC, EV + P * ZC + 2.3), 0.45, 6, 3)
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
	return [("TownHall%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("TownHall%d" % e, (lambda e=e: townhall(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("TOWNHALL_ONLY")
if ONLY:
	PIECES = [p for p in PIECES if p[0] in ONLY.split(",")]


def up(name, objs):
	# open tiles (tile_solid) face up whatever paint their roof is merged into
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
		print("[townhall] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, z %.2f .. %.2f m, foot y %.3f, slots %s" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[2] / S, hi[2] / S, lo[1] / S,
			",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	print("[townhall] brief (m): body %.2f x %.2f, ground storey %.2f, eaves %.2f, ridge %.2f, bay ridge %.2f, tower %.2f wide, walls %.2f, tip %.2f, clock %.2f across at %.2f, door %.2f x %.2f, steps 3 x %.3f, window %.2f x %.2f, sills %.2f, railing %.2f" % (
		2 * HW / S, Z1 / S, (F2 - FL) / S, EV / S, (EV + P * ZC) / S, (BE + BP * BH) / S, 2 * TW / S, TT / S, 48.6 / S, 2 * CR / S, CY / S,
		2 * DW / S, DH / S, 0.486 / S, WW / S, WHH / S, SILL / S, 2.57 / S))
	if not ONLY:
		with open(G.OUT + "townhall_rows.txt", "w") as fh:
			fh.write("\n".join(lines) + "\n")


def sheet():
	# the five eras from the front (as the owner's sheet: 3 over 2), each beside a 1.75 m figure on the steps' foot, one
	# scale for all; then the owner's sheet over ours (townhall_compare.png)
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
		objs.append(G.to_object("Figure", fig, (0, 8.5, 0), "Skin", 40))
		sc = bpy.context.scene
		d = Vector((0, 1.0, 0.22)).normalized()
		cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
		sc.collection.objects.link(cam)
		cam.data.type = "ORTHO"
		cam.data.ortho_scale = 60.0
		cam.location = Vector((0, -14, 25)) + d * 150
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
	img.filepath_raw = G.OUT + "townhall_sheet.png"
	img.file_format = "PNG"
	img.save()
	ref = bpy.data.images.load("C:/Roblox 3rd game/docs/areas/village-v2/townhall-ref-sheet.jpg")
	ref.scale(3 * c, 2 * c)
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(2 * c, 3 * c, 4)
	both = np.ones((4 * c, 3 * c, 4), dtype=np.float32)
	both[2 * c:] = top
	both[:2 * c] = out
	img = bpy.data.images.new("Compare", 3 * c, 4 * c, alpha=True)
	img.pixels[:] = both.ravel()
	img.filepath_raw = G.OUT + "townhall_compare.png"
	img.file_format = "PNG"
	img.save()


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.12), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True, cut=up)
	report()
	sheet()
