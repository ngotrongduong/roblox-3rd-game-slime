# The village BLACKSMITH'S FORGE, one closed body per era (the owner's approved sheet docs/areas/village-v2/forge-ref-sheet.jpg):
# Forge1 .. Forge5, worn as `Forge{era}` (one mesh a material slot `Forge{era}_{Paint}`, painted by slot name from
# BreedingStages PAINT; the pivot is the FRONT-CENTRE of the footprint (the front wall's face) on the ground, the front on
# Blender +Y = Roblox -Z, as the Town Hall's and the Inn's).
# BUILT WITH THE LANDMARKS' OWN BUILDERS (tools/blender/landmark_bodies.py, imported, not copied): Face, lbox / mbox / wall /
# courses / pblock / planks, window, plank_door, thatch + roll (era 1), tile_roof + verge_tiles + ridge_rolls with the TILE
# and SLATE moulds (eras 2 to 5), gable_wall, member / rivet with RANK_FACE (timbers by rank, a rivet at each joint), pipe3 +
# collar (era 4's copper, port to port), cl_pilaster / cl_entablature / cl_column (era 5's marble). Slots merged into
# BreedingStages PAINT names by MAP (Egg2 = the blue of eras 2 and 5; Glow = fire and lantern glass; Goo; Iron / Steel).
# The sheet, every era: a one-storey workshop, its gable to the front with a window and flower box in it, a tall chimney
# outside the LEFT wall (as seen from the front: Blender +x), a wide open bay under a lean-to awning on two posts, inside it
# a hearth with fire and a hood to the ceiling, a wall rack (three swords, a shield, hammers and tongs), an anvil on a stump,
# a quench barrel, a grindstone on a timber frame, a coal crate outside; a small arched door on the right (Blender -x) with
# a lantern over it; a hanging sign with an anvil on an iron bracket.
# Eras: 1 thatch + timber frame + cream plaster + stone chimney; 2 white boards + blue frames + blue slate; 3 grey stone +
# timber + red tiles; 4 red brick + dark riveted iron + copper pipes + a glowing green goo furnace; 5 white marble + gold
# trim + blue tiles + a blue crown banner + a marble chimney.
# REAL SIZE (the orchestrator's brief, metres -> studs at 1 m = 2.86 studs; a player is 1.75 m = 5 studs):
#   body 10.0 m wide (x +-14.30) x 8.0 m deep (z 0 .. 22.88 back from the front wall's face)
#   walls 4.0 m (11.44); ridge 7.0 m (20.02), pitch 0.60; roof overhang 0.45 m (1.3)
#   chimney 1.6 x 1.6 m (4.58) outside the left wall (x 14.30 .. 18.88, z 0.3 .. 4.88), top 8.5 m (24.31)
#   open bay 5.5 m wide (15.73: x -7.00 .. 8.73), opening 2.8 m high (8.0), 3.0 m deep (8.58), its ceiling 3.36 m (9.6)
#   awning 1.5 m out (posts at 4.0 studs, roof to 4.3), its plate's underside 2.76 m (7.9): over 2.1 m clear
#   hearth 1.4 m wide (4.0) x 1.2 m high (3.43), 1.0 m deep (2.86), its hood up to the ceiling
#   anvil top 0.85 m (2.43) on a stump 0.5 m (1.43); quench barrel 0.8 m (2.29); grindstone wheel 0.9 m across (r 1.29)
#   sword rack 1.8 m wide (5.15); side door 1.1 x 2.2 m (3.15 x 6.29); sign 0.8 m (2.29), its bottom at 2.4 m (6.86)
#   gable window 1.0 x 1.05 m (2.86 x 3.0); coal crate 0.9 x 0.6 x 0.4 m
# Closed body; the open bay is finished inside (back wall of planks, floor, ceiling and joists). Budget 6k-12k triangles.
# Run: tools/blender/village_forge.ps1 (FORGE_ONLY=Forge1,Forge4 builds only those). Out: art/models/granary/blender/
# (Forge{e}.fbx, previews, forge_rows.txt, forge_sheet.png: the five eras with a 1.75 m figure, forge_compare.png).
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
import village_townhall as VT  # noqa: E402  (the flower box, the chimney's courses, the slots; builds nothing on import)
from landmark_bodies import (Face, T, RANK_FACE, SLATE, TILE, cl_column, cl_entablature, cl_pilaster, collar, courses,  # noqa: E402
	gable_wall, lbox, mbar, mbox, member, pblock, pipe3, plank_door, planks, rivet, roll, ridge_rolls, seg, thatch, tile_roof,
	verge_tiles, wall, window)

PI = math.pi
S = 2.86
SLATE["scale"] = TILE["scale"] = 0.85

HW, D = 14.30, 22.88  # half the width, the depth (front wall's face at z 0)
EV, RIDGE = 11.44, 20.02
P = (RIDGE - EV) / HW  # 0.60
OVR = 1.3  # the main roof's overhang
BX0, BX1, BT, BD, CE = -7.0, 8.73, 8.0, 8.58, 9.6  # the bay: its sides (x), opening top, depth, ceiling
AWN, AWW, AWE = 4.0, 10.6, 4.3  # the awning's posts out, its foot on the wall, its roof's reach
AWP = 0.38  # its pitch
PU = (BX0 + 0.45, BX1 - 0.45)  # its two posts (x)
CX0, CX1, CZ0, CZ1, CT = HW, HW + 4.58, 0.3, 4.88, 24.31  # the chimney
CXC, CZC = (CX0 + CX1) / 2, (CZ0 + CZ1) / 2
DU, DW, DH = -10.6, 1.575, 6.29  # the side door's centre, half width, height
HX = 5.4  # the hearth's middle (x)
GW, GV = 2.86, 14.2  # the gable window: width, centre
FM = 0.5
TH = {1: 0.9, 2: 0.45, 3: 0.45, 4: 0.45, 5: 0.45}
MOULD = {2: SLATE, 3: TILE, 4: SLATE, 5: SLATE}
RH = {2: 1.4, 3: 2.2, 4: 1.6, 5: 2.6}  # a course's height (boards, stone, brick, ashlar)
RL = {2: 99.0, 3: 4.2, 4: 4.4, 5: 6.0}

FIELDS = L.K_FIELDS + ("Goo", "BayGlass", "Copper", "Steel", "Bark", "Leaf", "Bloom", "Banner", "Inside", "Fire", "Coal",
	"Water", "Blade", "Sign") + VT.FB_FIELDS
# (2026-11-24: slots by what a part IS, the landmarks' era colours; see village_townhall.py)
MAP = {
	1: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Wood", Roof="Straw", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Iron", Gold="Gold", Iron="Iron"),
	2: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Iron", Gold="Gold", Iron="Iron"),
	3: dict(Stone="Stone", Wall="Stone", Lower="Stone", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Iron", Gold="Gold", Iron="Iron"),
	4: dict(Stone="Stone", Wall="Clay", Lower="Clay", Beam="Wood", Board="Wood", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Brass", Gold="Brass", Iron="Iron"),
	5: dict(Stone="Stone", Wall="Paint", Lower="Paint", Beam="Wood", Board="Gold", Roof="Tiles", Frame="Wood", Glass="Glow",
		Shutters="Trim", Chimney="Chimney", Cap="Gold", Gold="Gold", Iron="Iron"),
}
for _e, _d in MAP.items():
	VT.flower_slots(_d, _e)
EXTRA = dict(Goo="Goo", BayGlass="Glass", Copper="Copper", Steel="Steel", Bark="Bark", Leaf="Leaf", Bloom="Bloom", Banner="Egg2",
	Inside="Wood", Fire="Glow", Coal="Iron", Water="Water", Blade="Steel", Sign="Gold", Soil="Soil", Leaf2="Leaf2",
	Bloom2="Bloom2")
PREVIEW = dict(Goo=(0.35, 0.9, 0.5), Glass=(0.75, 0.9, 0.95), Copper=(0.77, 0.44, 0.26), Steel=(0.72, 0.72, 0.74),
	Bark=(0.44, 0.31, 0.21), Leaf=(0.34, 0.63, 0.27), Bloom=(1.0, 0.95, 0.9), Glow=(1.0, 0.8, 0.45), Brass=(0.8, 0.62, 0.27),
	Tiles=(0.78, 0.28, 0.22), Straw=(0.93, 0.76, 0.3), Egg2=(0.2, 0.36, 0.78), Clay=(0.72, 0.34, 0.24), Marble=(0.95, 0.93, 0.88),
	Wood=(0.55, 0.32, 0.15), Paint=(0.96, 0.92, 0.84), Stone=(0.62, 0.62, 0.6), Iron=(0.24, 0.24, 0.27), Gold=(0.93, 0.75, 0.28),
	Water=(0.38, 0.67, 0.86), Chimney=VT.PREVIEW["Chimney"], Trim=VT.PREVIEW["Trim"], Soil=VT.PREVIEW["Soil"],
	Leaf2=VT.PREVIEW["Leaf2"], Bloom2=VT.PREVIEW["Bloom2"])
PREVIEW_ERA = {e: dict(VT.PREVIEW_ERA.get(e, {})) for e in (1, 2, 3, 4, 5)}
PREVIEW_ERA[4]["Iron"] = (0.2, 0.2, 0.23)


def mk():
	return {k: M() for k in FIELDS}


def drop(era):
	return TH[era] * math.hypot(1, P)


def roof_y(x):
	# the main roof's underside over x (its slab's foot line)
	return EV + P * (HW - abs(x))


# ---------------------------------------------------------------- small parts on a face (u across, v up, n out)
def flowers(t, u, w, v0):
	VT.flowerbox(t, u, w, v0 - 0.02)


def win(t, u, vc, w, h):
	# the landmarks' window of four panes in its frame, its inner face dropped (closed body), a flower box under it
	tmp = mk()
	window(tmp, u, vc, w, h, 0.35, 0.26, "Frame", "Glass")
	for k, m in tmp.items():
		keep = [f for f in m.f if max(m.v[i][1] for i in f) > -T + 0.03]
		if keep:
			used = sorted({i for f in keep for i in f})
			re = {old: new for new, old in enumerate(used)}
			i0 = len(t[k].v)
			t[k].v.extend(m.v[i] for i in used)
			t[k].f.extend(tuple(i0 + re[i] for i in f) for f in keep)
	flowers(t, u, w, vc - h / 2 - 0.26)


def finish(t, era, u0, u1, v0, v1):
	# boards (2), stone (3), brick (4), ashlar (5), proud of the core; era 1 is plaster
	if era == 1 or v1 - v0 < 0.5 or u1 - u0 < 0.5:
		return
	rows = max(1, round((v1 - v0) / RH[era]))
	courses(t["Lower"], u0, u1, v0, v1, -0.05, 0.04 if era != 3 else 0.07, rows, RL[era], 0.03, pblock)


def lantern(t, u, v, n, era):
	# a lantern on an iron arm out of the wall (v its glass's middle): a back plate, the arm, cap, four posts, the light, a foot
	lf = "Gold" if era == 5 else "Iron"
	lbox(t[lf], u - 0.3, u + 0.3, v - 0.4, v + 1.7, -0.05, 0.15)
	lbox(t[lf], u - 0.1, u + 0.1, v + 1.25, v + 1.45, 0.0, n)
	lbox(t[lf], u - 0.45, u + 0.45, v + 0.62, v + 0.9, n - 0.45, n + 0.45)
	G.lat(t[lf], [(0.4, v + 0.9), (0.0, v + 1.25)], 4, u, n, phase=PI / 4)
	for su in (-1, 1):
		for sn in (-1, 1):
			lbox(t[lf], u + su * 0.36 - 0.05, u + su * 0.36 + 0.05, v - 0.55, v + 0.62, n + sn * 0.36 - 0.05, n + sn * 0.36 + 0.05)
	G.ball(t["Glass"], (u, n, v + 0.02), 0.42, 6, 3)
	lbox(t[lf], u - 0.42, u + 0.42, v - 0.75, v - 0.55, n - 0.42, n + 0.42)


def door(t, era):
	# the small arched plank door on the right of the front, a surround of the era's stone (timber in era 1), a ring
	spring = DH - DW * 0.55
	plank_door(t, DW, spring, 0.0, "Frame", DU)
	pts = [(DU + u, v) for u, v in seg(2 * DW, spring, DH - spring)]
	G.prism(t["Shutters"], [(DU + DW, spring), (DU - DW, spring)] + pts[::-1], -0.02, 0.08)
	sur = "Frame" if era in (1, 2, 4) else "Stone"
	ar = [(DU + (u - DU) * 1.12, (v - spring) * 1.12 + spring + 0.3) for u, v in seg(2 * DW, spring, DH - spring, 6)]
	for a, b in zip(ar, ar[1:]):
		member(t[sur], a, b, 0.65, -0.06, 0.32)
	for s in (-1, 1):
		lbox(t[sur], DU + s * DW, DU + s * (DW + 0.6), 0.0, spring + 0.35, -0.06, 0.32)
	L.ring(t["Gold" if era == 5 else "Iron"], (DU + 0.85, 0.12, 3.1))
	lantern(t, DU, DH + 1.45, 0.9, era)


# ---------------------------------------------------------------- the walls' frames
def corner_posts(body, era):
	for sx in (-1, 1):
		for zf, d in ((0.0, 1), (D, -1)):
			if era in (1, 2, 4):
				fp = FM * RANK_FACE["post"]
				mbox(body["Beam"], sx * (HW - 0.9), sx * (HW + fp), 0.0, EV, zf - d * fp, zf + d * 0.9)
			elif era == 3:
				for k in range(int(EV / 2.2)):
					y = k * 2.2
					a = 1.5 if k % 2 else 0.9
					mbox(body["Stone"], sx * (HW - a), sx * (HW + 0.3), y + 0.05, y + 2.15, zf - d * 0.3, zf + d * (2.4 - a), 0.05)
			else:
				mbox(body["Beam"], sx * (HW - 0.9), sx * (HW + 0.3), 0.0, EV - 1.35, zf - d * 0.3, zf + d * 0.9, 0.05)


def plate_band(t, era, u0, u1):
	# the wall plate under the eaves / the gable (main rank) and a stone plinth at the foot
	if era == 5:
		cl_entablature(t, u0, u1, EV - 1.35, 0.0, 2.6)
	elif era == 3:
		lbox(t["Beam"], u0 - 0.2, u1 + 0.2, EV - 0.8, EV, -0.1, 0.4)
	else:
		lbox(t["Beam"], u0 - 0.2, u1 + 0.2, EV - 0.9, EV, -0.1, FM if era != 2 else 0.3)


def plinth(t, u0, u1, out=0.3):
	lbox(t["Stone"], u0, u1, 0.0, 0.9, -T, out, 0.04)


def front(body, era):
	t = mk()
	wall(t["Wall"], -HW, HW, 0.0, EV, holes=[(BX0, BX1, 0.0, BT)])
	for u0, u1 in ((-HW, BX0), (BX1, HW)):
		plinth(t, u0, u1)
		finish(t, era, u0, u1, 0.9, EV)
	finish(t, era, BX0, BX1, BT, EV)
	dp = drop(era)
	gable_wall(t, HW, EV, P, dp, RIDGE, "Wall", rail=False, struts=False)
	plate_band(t, era, -HW, HW)
	fm = FM if era != 2 else 0.3
	# the bay's frame: a lintel over it (main), its jamb posts (post rank), rivets on the lintel at the posts
	if era == 5:
		for u in (BX0 - 0.55, BX1 + 0.55):
			cl_pilaster(t, u, 0.0, BT + 0.1, 1.1, 0.3, True)
		lbox(t["Beam"], BX0 - 1.2, BX1 + 1.2, BT + 0.1, BT + 0.85, -0.05, 0.45)
		lbox(t["Gold"], BX0 - 1.3, BX1 + 1.3, BT + 0.85, BT + 1.1, -0.05, 0.55)
	else:
		lbox(t["Beam"], BX0 - 1.0, BX1 + 1.0, BT, BT + 0.85, -0.1, fm)
		for u in (BX0 - 0.45, BX1 + 0.45):
			lbox(t["Beam"] if era != 3 else t["Stone"], u - 0.45, u + 0.45, 0.0 if era != 3 else 0.9, BT, -0.1,
				fm * RANK_FACE["post"] if era != 3 else 0.3)
			if era in (1, 4):
				rivet(t, u, BT + 0.42, fm - 0.01, 0.2, "Iron" if era == 1 else "Cap")
		if era in (1, 4):  # (the plate over the corner posts and the pier posts)
			for u in (-HW + 0.45, HW - 0.45):
				rivet(t, u, EV - 0.45, fm - 0.01, 0.2, "Iron" if era == 1 else "Cap")
	if era in (1, 4):  # (a post in the right pier, beside the door, from plinth to plate; a rail at the bay's lintel height)
		u = DU - DW - 1.1
		lbox(t["Beam"], u - 0.4, u + 0.4, 0.9, EV - 0.9, -0.1, fm * RANK_FACE["post"])
		lbox(t["Beam"], -HW, BX0 - 1.0, BT, BT + 0.85, -0.1, fm * RANK_FACE["rail"])
		lbox(t["Beam"], BX1 + 1.0, HW, BT, BT + 0.85, -0.1, fm * RANK_FACE["rail"])
		rivet(t, u, BT + 0.42, fm * RANK_FACE["rail"] - 0.01, 0.18, "Iron" if era == 1 else "Cap")
		u = (BX1 + HW) / 2  # (a post in the left pier too, a brace to the rail)
		lbox(t["Beam"], u - 0.4, u + 0.4, 0.9, BT, -0.1, fm * RANK_FACE["post"])
		rivet(t, u, BT + 0.42, fm * RANK_FACE["rail"] - 0.01, 0.18, "Iron" if era == 1 else "Cap")
	# the gable: tie beam on the plate, a window with its flower box, rafters under the verge
	if era in (1, 4):
		L.rafter_pair(t["Beam"], P, EV, RIDGE, dp)
		lbox(t["Beam"], -0.35, 0.35, GV + 2.0, RIDGE - dp - 0.5, -0.1, fm * RANK_FACE["post"])
	win(t, 0.0, GV, GW, 3.0)
	if era == 2:  # (blue frames round the gable window and the plate)
		lbox(t["Beam"], -GW / 2 - 0.6, GW / 2 + 0.6, GV + 1.6, GV + 2.1, -0.1, 0.3)
	door(t, era)
	lantern(t, 0.9, BT - 1.4, 0.8, era)  # (the bay's lantern, hung on its lintel: its foot 2.3 m up)
	if era == 5:  # (the blue crown banner on a gold rod over the door)
		top, w, u = roof_y(DU) - dp - 0.6, 1.35, DU
		lbox(t["Gold"], u - w - 0.3, u + w + 0.3, top, top + 0.25, 0.0, 0.5)
		G.prism(t["Banner"], [(u + w, top), (u - w, top), (u - w, top - 3.2), (u, top - 4.0), (u + w, top - 3.2)], 0.25, 0.4)
		G.prism(t["Gold"], [(u - 0.55, top - 1.9), (u + 0.55, top - 1.9), (u + 0.65, top - 0.9), (u + 0.28, top - 1.3), (u, top - 0.8),
			(u - 0.28, top - 1.3), (u - 0.65, top - 0.9)], 0.4, 0.5)
		for s in (-1, 1):
			lbox(t["Gold"], u + s * w - 0.06, u + s * w + 0.06, top - 3.2, top, 0.4, 0.46)
	Face(0, 0, 0).put(body, t)


def sides_back(body, era):
	ud = D / 2 - T
	for face, tag in ((Face(-PI / 2, HW, -D / 2), "l"), (Face(PI / 2, -HW, -D / 2), "r")):
		t = mk()
		wall(t["Wall"], -ud, ud, 0.0, EV)
		plinth(t, -ud, ud)
		finish(t, era, -ud, ud, 0.9, EV)
		plate_band(t, era, -ud, ud)
		if tag == "r":
			win(t, 2.5, 6.0, 2.6, 3.2)
		if era in (1, 4):
			for u in (-2.5, 4.5):
				lbox(t["Beam"], u - 0.4, u + 0.4, 0.9, EV - 0.9, -0.1, FM * RANK_FACE["post"])
				rivet(t, u, EV - 0.45, FM - 0.01, 0.18, "Iron" if era == 1 else "Cap")
		face.put(body, t)
	t = mk()
	wall(t["Wall"], -HW, HW, 0.0, EV)
	plinth(t, -HW - 0.3, HW + 0.3)
	if era != 4:  # (era 4's back stays plain brick colour: its courses broke the 12k budget)
		finish(t, era, -HW, HW, 0.9, EV)
	plate_band(t, era, -HW, HW)
	gable_wall(t, HW, EV, P, drop(era), RIDGE, "Wall", rail=False, struts=False)
	Face(PI, 0, -D).put(body, t)
	corner_posts(body, era)


# ---------------------------------------------------------------- the open bay's inside
def bay(body, era):
	# the back wall and the two side walls of planks, a floor of the era's stone, a plank ceiling on three joists
	t = mk()
	planks(t["Inside"], BX0, BX1, 0.0, CE, 0.9)
	rack(t, era)
	Face(0, 0, -BD).put(body, t)
	for face, hu in ((Face(PI / 2, BX1, -BD / 2), BD / 2), (Face(-PI / 2, BX0, -BD / 2), BD / 2)):
		t = mk()
		planks(t["Inside"], -hu, hu, 0.0, CE, 0.9)
		face.put(body, t)
	fl = M()  # (the floor: flags laid as a face lying down, u along x, v back into the bay, n up)
	courses(fl, BX0, BX1, 0.0, BD, 0.0, 0.12, 3, 2.6, 0.04, pblock)
	i0 = len(body["Stone"].v)
	body["Stone"].v.extend((x, -z, y) for x, y, z in fl.v)
	body["Stone"].f.extend(tuple(i0 + j for j in f[::-1]) for f in fl.f)
	mbox(body["Inside"], BX0, BX1, CE, CE + 0.3, 0.0, BD)
	for x in (BX0 + 3.6, (BX0 + BX1) / 2, BX1 - 3.6):
		mbox(body["Shutters"], x - 0.35, x + 0.35, CE - 0.55, CE, 0.0, BD)


def rack(t, era):
	# on the bay's back wall (u = x): a board of three swords, a shield, a rail of hammers and tongs
	bd = t["Bark"]
	lbox(bd, -2.0, 3.15, 2.6, 7.2, 0.0, 0.18)  # (the sword board, 1.8 m wide)
	for v in (6.3, 3.2):
		lbox(t["Inside"], -2.0, 3.15, v, v + 0.35, 0.18, 0.4)
	for u in (-0.9, 0.57, 2.05):
		G.prism(t["Blade"], [(u - 0.2, 3.1), (u + 0.2, 3.1), (u + 0.2, 5.9), (u, 6.4), (u - 0.2, 5.9)], 0.42, 0.55)
		lbox(t["Gold" if era == 5 else "Iron"], u - 0.5, u + 0.5, 2.95, 3.15, 0.4, 0.62)
		lbox(t["Bark"], u - 0.1, u + 0.1, 2.15, 2.95, 0.42, 0.58)
		G.ball(t["Gold" if era == 5 else "Iron"], (u, 0.5, 2.05), 0.16, 5, 2)
	# the shield (heater shape) right of the board, a boss
	su, sv = -3.5, 6.2
	G.prism(t["Iron"], [(su - 1.0, sv + 1.0), (su + 1.0, sv + 1.0), (su + 1.0, sv - 0.2), (su, sv - 1.4), (su - 1.0, sv - 0.2)], 0.0, 0.25)
	G.prism(t["Steel"], [(su - 0.8, sv + 0.82), (su + 0.8, sv + 0.82), (su + 0.8, sv - 0.15), (su, sv - 1.15), (su - 0.8, sv - 0.15)], 0.25, 0.35)
	G.ball(t["Gold"], (su, 0.35, sv + 0.1), 0.3, 6, 3)
	# hammers and tongs on a rail
	lbox(bd, -6.6, -2.6, 4.2, 4.6, 0.0, 0.35)
	for k, u in enumerate((-6.1, -5.3, -4.5, -3.7, -2.9)):
		lbox(t["Bark"], u - 0.08, u + 0.08, 2.4, 4.4, 0.35, 0.5)
		if k % 2 == 0:
			lbox(t["Iron"], u - 0.3, u + 0.3, 2.2, 2.6, 0.3, 0.55)
		else:
			lbox(t["Iron"], u - 0.18, u - 0.06, 2.3, 4.0, 0.36, 0.48)
			lbox(t["Iron"], u + 0.06, u + 0.18, 2.3, 4.0, 0.36, 0.48)


def hearth(body, era):
	# the stone hearth on the back wall (eras 1, 2, 3, 5): two cheeks, a bed with coals and fire, a lintel, a hood to the ceiling
	st = body["Stone"]
	z0, z1, hw = BD - 2.86, BD, 2.0
	for s in (-1, 1):
		mbox(st, HX + s * 1.25, HX + s * hw, 0.0, 3.43, z0, z1, 0.1)
	mbox(st, HX - hw - 0.15, HX + hw + 0.15, 2.5, 3.43, z0 - 0.15, z1, 0.1)
	mbox(st, HX - 1.25, HX + 1.25, 0.0, 0.85, z0, z1, 0.05)
	mbox(body["Coal"], HX - 1.25, HX + 1.25, 0.85, 2.5, z1 - 0.6, z1)
	for k, (dx, h) in enumerate(((-0.55, 1.2), (0.0, 1.55), (0.55, 1.1))):
		G.lat(body["Fire"], [(0.42, 0.9), (0.3, 0.9 + h * 0.5), (0.0, 0.9 + h)], 5, HX + dx, -(z0 + 1.2))
	for dx in (-0.8, -0.3, 0.3, 0.8):
		G.ball(body["Coal"], (HX + dx, -(z0 + 0.6), 0.95), 0.25, 5, 2)
	hood = body["Stone"] if era in (1, 3) else body["Beam"] if era == 5 else body["Chimney"]
	a, b = (HX - hw - 0.2, HX + hw + 0.2, z0 - 0.25), (HX - 1.1, HX + 1.1, z1 - 1.6)
	G.sweep(hood, [[(a[0], -z1, 3.43), (a[1], -z1, 3.43), (a[1], -a[2], 3.43), (a[0], -a[2], 3.43)],
		[(b[0], -z1, CE), (b[1], -z1, CE), (b[1], -b[2], CE), (b[0], -b[2], CE)]])
	mbox(body["Gold" if era == 5 else "Beam" if era != 2 else "Iron"], a[0] - 0.1, a[1] + 0.1, 3.43, 3.85, a[2] - 0.1, z1)


def furnace(body):
	# era 4: an iron furnace, a fire behind a grate below and a glass drum of green goo above, piped to the chimney
	fz = BD - 1.9
	X, Y = HX, -fz
	ir = body["Iron"]
	mbox(ir, HX - 1.9, HX + 1.9, 0.0, 3.2, fz - 1.7, fz + 1.7, 0.08)
	mbox(body["Fire"], HX - 1.15, HX + 1.15, 0.6, 2.4, fz - 1.78, fz - 1.6)
	for k in range(5):
		x = HX - 1.0 + 0.5 * k
		mbox(ir, x - 0.07, x + 0.07, 0.6, 2.4, fz - 1.88, fz - 1.74)
	for sx in (-1, 1):
		for v in (0.3, 2.9):
			G.stud(body["Cap"], (HX + sx * 1.6, -(fz - 1.7), v), (0, 1, 0), 0.17)
	G.lat(body["BayGlass"], [(0.0, 3.2), (1.7, 3.2), (1.7, 6.3), (0.0, 6.3)], 12, X, Y)
	G.lat(body["Goo"], [(0.0, 3.3), (1.5, 3.3), (1.5, 5.9), (0.0, 5.9)], 12, X, Y)
	for v in (3.3, 6.2):
		G.lat(ir, [(1.8, v - 0.15), (1.8, v + 0.15)], 12, X, Y, cap_bottom=True)
	for k in range(6):
		a = 2 * PI * (k + 0.5) / 6
		G.bar(ir, (X + 1.75 * math.cos(a), Y + 1.75 * math.sin(a), 3.2), (X + 1.75 * math.cos(a), Y + 1.75 * math.sin(a), 6.3), 0.16, 0.16)
	G.lat(ir, [(0.0, 6.3), (1.9, 6.3), (1.9, 6.8), (0.9, 7.4), (0.0, 7.4)], 12, X, Y)
	cp, cl = body["Copper"], body["Cap"]
	# its flue: from the cap's crown (a collar) straight up into the ceiling (a collar)
	pipe3(cp, [(X, Y, 7.2), (X, Y, CE + 0.2)], 0.45, 0.0, 10)
	collar(cl, (X, Y, 7.45), (X, Y, 8), 0.65, 0.3, 10)
	collar(cl, (X, Y, CE - 0.15), (X, Y, 0), 0.65, 0.3, 10)
	# a feed from the cap's side (a collar) across to the bay's left wall (a collar)
	pipe3(cp, [(X + 1.6, Y, 6.9), (X + 2.3, Y, 6.9), (X + 2.3, Y, 8.0), (BX1 + 0.1, Y, 8.0)], 0.32, 0.6, 10)
	collar(cl, (X + 1.75, Y, 6.9), (X + 3, Y, 6.9), 0.48, 0.25, 10)
	collar(cl, (BX1 - 0.05, Y, 8.0), (BX1 - 1, Y, 8.0), 0.48, 0.3, 10)


def pipes4(body):
	# era 4 outside: out of the front wall's left pier (a collar), along the wall to the chimney, up its front face, clamped,
	# and into the chimney's face near its top (a collar): port to port, never across a pane or a roof's tip
	cp, cl = body["Copper"], body["Cap"]
	n = 0.8
	x0, v0 = (BX1 + HW) / 2 + 1.4, 9.2
	pts = [(x0, -0.2, v0), (x0, n, v0), (CXC, n, v0), (CXC, n, CT - 3.0), (CXC, -CZ0 - 0.2, CT - 3.0)]
	pipe3(cp, pts, 0.4, 0.8, 10)
	collar(cl, (x0, 0.12, v0), (x0, 1, v0), 0.6, 0.3, 10)
	collar(cl, (CXC, -CZ0 + 0.18, CT - 3.0), (CXC, 1, CT - 3.0), 0.6, 0.3, 10)
	for v in (13.5, 17.5):  # (clamps: a band round the pipe, its strap into the chimney's face)
		collar(cl, (CXC, n, v), (CXC, n, v + 1), 0.52, 0.3, 10)
		mbox(cl, CXC - 0.12, CXC + 0.12, v - 0.15, v + 0.15, -n, CZ0)


# ---------------------------------------------------------------- tools of the trade
def props(body, era):
	ax, az = 1.3, 3.0  # the anvil on its stump
	G.lat(body["Bark"], [(0.0, 0.0), (1.0, 0.0), (0.95, 1.43), (0.0, 1.43)], 8, ax, -az)
	an = body["Iron"]
	mbox(an, ax - 0.8, ax + 0.7, 1.43, 1.62, az - 0.5, az + 0.5)
	mbox(an, ax - 0.42, ax + 0.32, 1.62, 1.95, az - 0.3, az + 0.3)
	mbox(an, ax - 1.0, ax + 0.9, 1.95, 2.43, az - 0.42, az + 0.42, 0.06)
	G.prism(an, [(ax + 0.9, 2.0), (ax + 0.9, 2.43), (ax + 2.0, 2.35)], -(az + 0.3), -(az - 0.3))
	bx, bz = -2.2, 2.4  # the quench barrel
	G.lat(body["Inside"], [(0.0, 0.0), (0.8, 0.0), (0.95, 1.15), (0.8, 2.29), (0.0, 2.29)], 10, bx, -bz)
	G.lat(body["Water"], [(0.78, 2.1), (0.0, 2.15)], 10, bx, -bz, cap_bottom=False)
	for v in (0.45, 1.85):
		G.lat(body["Iron"], [(0.88, v - 0.1), (0.9, v + 0.1)], 10, bx, -bz)
	gx, gz, gc, gr = -5.0, 2.6, 2.1, 1.29  # the grindstone
	pipe3(body["Stone"] if era != 4 else body["Steel"], [(gx, -gz + 0.28, gc), (gx, -gz - 0.28, gc)], gr, 0.0, 14)
	G.bar(body["Iron"], (gx, -gz + 0.9, gc), (gx, -gz - 0.9, gc), 0.14, 0.14)
	for s in (-1, 1):  # (an A-frame a side, a foot rail, the crank)
		y = -gz + s * 0.7
		G.bar(body["Inside"], (gx - 1.4, y, 0.0), (gx, y, gc + 0.2), 0.28, 0.28)
		G.bar(body["Inside"], (gx + 1.4, y, 0.0), (gx, y, gc + 0.2), 0.28, 0.28)
		G.bar(body["Inside"], (gx - 1.0, y, 0.7), (gx + 1.0, y, 0.7), 0.22, 0.22)
	G.bar(body["Iron"], (gx, -gz + 0.9, gc), (gx + 0.6, -gz + 0.9, gc - 0.4), 0.12, 0.12)
	# the coal crate outside, before the left pier
	cx, cz = 11.4, -1.6
	for y0, y1 in ((0.05, 0.55), (0.6, 1.1)):
		mbox(body["Inside"], cx - 1.3, cx + 1.3, y0, y1, cz - 0.86, cz + 0.86)
	for s in (-1, 1):
		mbox(body["Bark"], cx + s * 1.3 - 0.15, cx + s * 1.3 + 0.15, 0.0, 1.2, cz - 0.95, cz + 0.95)
	import random
	rnd = random.Random(3)
	for i in range(9):
		G.ball(body["Coal"], (cx - 0.9 + 0.9 * (i % 3) + rnd.uniform(-0.1, 0.1), -(cz - 0.5 + 0.5 * (i // 3)), 1.15 + rnd.uniform(0, 0.2)),
			0.36, 5, 3)


# ---------------------------------------------------------------- the chimney (outside the left wall)
def chimney(body, era):
	# (2026-11-24: its own slot `Chimney`, courses ~0.38 m of blocks ~0.8 m on its three outer faces)
	ch = body["Chimney"]
	mbox(ch, CX0 - 0.2, CX0, 0.0, CT - 1.2, CZ0, CZ1)
	VT.chimney_stack(body, era, CX0, CX1, CZ0, CZ1, 0.0, CT - 1.2, sides=(0, 1, 2), block=2.3)
	cap = body["Gold"] if era == 5 else body["Chimney"]
	band = body["Gold"] if era == 5 else body["Iron"] if era == 4 else ch
	if era in (4, 5):
		for v in (5.0, 13.0):
			mbox(band, CX0 - 0.1, CX1 + 0.15, v, v + 0.4, CZ0 - 0.15, CZ1 + 0.15)
	mbox(ch, CX0 - 0.35, CX1 + 0.35, CT - 1.2, CT - 0.5, CZ0 - 0.35, CZ1 + 0.35, 0.06)
	mbox(cap, CX0 - 0.5, CX1 + 0.5, CT - 0.5, CT - 0.2, CZ0 - 0.5, CZ1 + 0.5, 0.04)
	mbox(ch, CXC - 1.2, CXC + 1.2, CT - 0.2, CT, CZC - 1.2, CZC + 1.2)
	mbox(body["Coal"], CXC - 0.85, CXC + 0.85, CT - 0.1, CT + 0.02, CZC - 0.85, CZC + 0.85)


# ---------------------------------------------------------------- the roofs (module axes: x, y up, z back)
def main_roof(body, era):
	r = body["Roof"]
	ex, ey = HW + OVR, EV - P * OVR
	z0, z1 = -0.9, D + 0.9
	if era == 1:
		for s in (-1, 1):
			thatch(r, (s * ex, ey), (0, RIDGE), z0, z1, 4, TH[1], 0.5, 0.0, 3.0)
		roll(r, (0, -(z0 - 0.25), RIDGE + 0.1), (0, -(z1 + 0.25), RIDGE + 0.1), 0.8)
		for z in (z0 + 0.3, z1 - 0.3):  # (barge boards under the straw's ends)
			for s in (-1, 1):
				mbar(body["Beam"], (s * (HW + 0.3), EV - P * 0.3 - 1.2, z), (0, RIDGE - 1.2, z), 0.3, 0.45)
		return
	mould, th = MOULD[era], TH[era]
	slant = math.hypot(1, P)
	for s in (-1, 1):
		tile_roof(r, "z", (s * ex, ey), (0, RIDGE), z0, z1, th, mould=mould)
		for z in (z0 + 0.45, z1 - 0.45):
			verge_tiles(r, (s * (ex + 0.15), ey, z), (0, RIDGE, z), off=(s * P * 0.3 / slant, 0.3 / slant, 0), mould=mould)
	ridge_rolls(r, (0, RIDGE + 0.25, z0 - 0.3), (0, RIDGE + 0.25, z1 + 0.3), mould=mould)
	# the barge board under the front verge: blue (2), timber (3), riveted iron (4), gold (5)
	bb = body["Board"] if era != 3 else body["Beam"]
	dp = drop(era)
	for s in (-1, 1):
		mbar(bb, (s * (ex - 0.1), ey - dp / 2 - 0.25, z0 + 0.1), (0, RIDGE - dp / 2 - 0.25, z0 + 0.1), 0.45, dp + 0.4)
		if era == 4:
			for k in range(1, 6):
				f = k / 6
				x, y = s * (ex - 0.1) * (1 - f), (ey - dp / 2 - 0.25) * (1 - f) + (RIDGE - dp / 2 - 0.25) * f
				G.stud(body["Cap"], (x, -(z0 + 0.1) + 0.24, y), (0, 1, 0), 0.17)
	# the apex: a blue boss (2), a wooden peg (3), a riveted iron disc (4), a gold finial (5)
	ay, az = RIDGE + 0.2, -(z0 - 0.2)
	if era == 2:
		pipe3(body["Board"], [(0, az, ay), (0, az + 0.35, ay)], 0.9, 0.0, 12)
	elif era == 4:
		pipe3(body["Iron"], [(0, az, ay), (0, az + 0.3, ay)], 0.95, 0.0, 12)
		G.stud(body["Cap"], (0, az + 0.3, ay), (0, 1, 0), 0.3)
	elif era == 5:
		pipe3(body["Gold"], [(0, az, ay), (0, az + 0.35, ay)], 0.95, 0.0, 12)
		G.lat(body["Gold"], [(0.0, RIDGE + 0.4), (0.4, RIDGE + 0.6), (0.2, RIDGE + 1.4), (0.0, RIDGE + 1.5)], 8, 0, az - 0.6)
		G.ball(body["Gold"], (0, az - 0.6, RIDGE + 1.95), 0.5, 8, 4)
		G.lat(body["Gold"], [(0.0, RIDGE + 2.4), (0.15, RIDGE + 2.5), (0.0, RIDGE + 3.4)], 6, 0, az - 0.6)


def awning(body, era):
	# the lean-to over the bay: two posts (round marble columns in era 5), a plate on them, a tie from each post back into the
	# wall, knee braces, rivets at the joints; its roof from the wall (10.6) down past the plate
	b = body["Beam"]
	x0, x1 = BX0 - 0.7, BX1 + 0.7
	top = AWW - AWP * AWN - drop(era if era != 1 else 2)  # the plate's top, under the roof's slab
	pl0 = top - 0.6
	for x in PU:
		if era == 5:
			cl_column(b, body["Gold"], x, -AWN, 0.0, pl0, 0.62, 10, 0.0)
		else:
			fp = 0.42
			mbox(body["Stone"], x - 0.62, x + 0.62, 0.0, 0.7, -AWN - 0.62, -AWN + 0.62, 0.05)
			mbox(b, x - fp, x + fp, 0.7, pl0, -AWN - fp, -AWN + fp, 0.05)
		mbox(b, x - 0.3, x + 0.3, pl0, top, -AWN + 0.3, 0.0)  # (the tie, post to wall)
		for s in (-1, 1):  # (knee braces, post to plate)
			if (x == PU[0] and s < 0) or (x == PU[1] and s > 0):
				continue
			G.bar(b, (x, AWN, pl0 - 1.8), (x + s * 1.8, AWN, pl0), 0.3, 0.36)
		if era in (1, 4):
			G.stud(body["Iron" if era == 1 else "Cap"], (x, AWN + 0.5, pl0 + 0.3), (0, 1, 0), 0.18)
	mbox(b, x0, x1, pl0, top, -AWN - 0.5, -AWN + 0.5, 0.04)
	if era == 5:
		mbox(body["Gold"], x0, x1, pl0 - 0.15, pl0, -AWN - 0.55, -AWN + 0.55)
	r = body["Roof"]
	ey = AWW - AWP * AWE
	if era == 1:
		tmp = mk()
		thatch(tmp["Roof"], (-AWE, ey), (0.0, AWW), -x1 - 0.3, -x0 + 0.3, 2, 0.7, 0.45, 0.0, 3.0)
		Face(-PI / 2, 0, 0).put(body, tmp)
		return
	tile_roof(r, "x", (-AWE, ey), (0.0, AWW), x0 - 0.3, x1 + 0.3, TH[era], mould=MOULD[era])
	if era == 5:
		mbox(body["Gold"], x0 - 0.3, x1 + 0.3, ey - 0.5, ey - 0.25, -AWE - 0.1, -AWE + 0.2)


def sign(body, era):
	# an iron bracket out of the right wall near the front, a sign of gold-painted board with an iron anvil, on two hooks
	z, v = 1.4, 9.7
	ir = body["Iron"]
	mbox(ir, -HW - 0.1, -HW + 0.0, v - 2.4, v + 0.5, z - 0.3, z + 0.3)
	mbox(ir, -HW - 4.6, -HW, v, v + 0.24, z - 0.1, z + 0.1)
	G.bar(ir, (-HW, -z, v - 2.2), (-HW - 2.4, -z, v), 0.14, 0.14)
	G.ball(ir, (-HW - 4.6, -z, v + 0.12), 0.22, 5, 2)
	cx, b0, b1 = -HW - 2.8, 6.86, 9.15
	for dx in (-0.75, 0.75):
		mbox(ir, cx + dx - 0.05, cx + dx + 0.05, b1, v, z - 0.05, z + 0.05)
	mbox(ir, cx - 1.25, cx + 1.25, b0 - 0.1, b1 + 0.1, z - 0.12, z + 0.12)
	mbox(body["Sign"], cx - 1.12, cx + 1.12, b0 + 0.03, b1 - 0.03, z - 0.2, z + 0.2)
	vc = (b0 + b1) / 2
	for y0, y1 in ((-(z - 0.2), -(z - 0.3)), (-(z + 0.3), -(z + 0.2))):
		G.prism(ir, [(cx - 0.6, vc + 0.1), (cx + 0.5, vc + 0.1), (cx + 0.5, vc + 0.5), (cx - 0.6, vc + 0.5)], min(y0, y1), max(y0, y1))
		G.prism(ir, [(cx - 1.0, vc + 0.5), (cx - 0.6, vc + 0.5), (cx - 0.6, vc + 0.2)], min(y0, y1), max(y0, y1))
		G.prism(ir, [(cx - 0.2, vc - 0.3), (cx + 0.15, vc - 0.3), (cx + 0.15, vc + 0.1), (cx - 0.2, vc + 0.1)], min(y0, y1), max(y0, y1))
		G.prism(ir, [(cx - 0.55, vc - 0.55), (cx + 0.5, vc - 0.55), (cx + 0.5, vc - 0.3), (cx - 0.55, vc - 0.3)], min(y0, y1), max(y0, y1))


# ---------------------------------------------------------------- the forge
def forge(era):
	mp = MAP[era]
	for pn, c in PREVIEW.items():
		G.COL[pn] = c
	for pn, c in PREVIEW_ERA.get(era, {}).items():
		G.COL[pn] = c
	body = mk()
	front(body, era)
	sides_back(body, era)
	bay(body, era)
	if era == 4:
		furnace(body)
		pipes4(body)
	else:
		hearth(body, era)
	props(body, era)
	chimney(body, era)
	main_roof(body, era)
	awning(body, era)
	sign(body, era)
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
	return [("Forge%d_%s" % (era, pn), m, (0, 0, 0), pn, 35) for pn, m in sorted(out.items())]


PIECES = [("Forge%d" % e, (lambda e=e: forge(e))) for e in (1, 2, 3, 4, 5)]
ONLY = os.environ.get("FORGE_ONLY")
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
		print("[forge] %s: %d triangles, all-over m (x wide, y up, z deep) = %.2f x %.2f x %.2f, x %.2f .. %.2f, z %.2f .. %.2f m, foot y %.3f, slots %s" % (
			name, v["triangles"], (hi[0] - lo[0]) / S, (hi[1] - lo[1]) / S, (hi[2] - lo[2]) / S, lo[0] / S, hi[0] / S, lo[2] / S, hi[2] / S,
			lo[1] / S, ",".join(sorted(k.split("_")[1] for k in v["objects"]))))
		for on, o in sorted(v["objects"].items()):
			sz, at = o["size_studs_xyz"], o["centre_studs_xyz"]
			lines.append("\t\t%s = {\n\t\t\t{ mesh = 0, tex = \"\", size = { %g, %g, %g }, at = { %g, %g, %g } },\n\t\t}," % (on, *sz, *at))
	print("[forge] brief (m): body %.2f x %.2f, walls %.2f, ridge %.2f, chimney %.2f x %.2f top %.2f, bay %.2f wide x %.2f high x %.2f deep, ceiling %.2f, awning out %.2f, plate underside %.2f, hearth %.2f x %.2f, anvil top %.2f, barrel %.2f, wheel %.2f, rack %.2f, door %.2f x %.2f, sign %.2f bottom %.2f" % (
		2 * HW / S, D / S, EV / S, RIDGE / S, (CX1 - CX0) / S, (CZ1 - CZ0) / S, CT / S, (BX1 - BX0) / S, BT / S, BD / S, CE / S, AWE / S,
		(AWW - AWP * AWN - drop(2) - 0.6) / S, 4.0 / S, 3.43 / S, 2.43 / S, 2.29 / S, 2.58 / S, 5.15 / S, 2 * DW / S, DH / S, 2.29 / S,
		6.86 / S))
	if not ONLY:
		with open(G.OUT + "forge_rows.txt", "w") as fh:
			fh.write("\n".join(lines) + "\n")


def sheet():
	# the five eras from the front (3 over 2, as the owner's sheet), each beside a 1.75 m figure, one scale; then the owner's
	# sheet over ours (forge_compare.png)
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
		objs.append(G.to_object("Figure", fig, (-10.6, 3.0, 0), "Skin", 40))
		sc = bpy.context.scene
		d = Vector((0, 1.0, 0.12)).normalized()
		cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
		sc.collection.objects.link(cam)
		cam.data.type = "ORTHO"
		cam.data.ortho_scale = 44.0
		cam.location = Vector((0, -10, 12.5)) + d * 150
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
	img.filepath_raw = G.OUT + "forge_sheet.png"
	img.file_format = "PNG"
	img.save()
	ref = bpy.data.images.load("C:/Roblox 3rd game/docs/areas/village-v2/forge-ref-sheet.jpg")
	ref.scale(3 * c, 2 * c)
	top = np.array(ref.pixels[:], dtype=np.float32).reshape(2 * c, 3 * c, 4)
	both = np.ones((4 * c, 3 * c, 4), dtype=np.float32)
	both[2 * c:] = top
	both[:2 * c] = out
	img = bpy.data.images.new("Compare", 3 * c, 4 * c, alpha=True)
	img.pixels[:] = both.ravel()
	img.filepath_raw = G.OUT + "forge_compare.png"
	img.file_format = "PNG"
	img.save()


if __name__ == "__main__":
	TURN = {"front": (0, 1, 0.12), "back": (0, -1, 0.2), "left": (1, 0, 0.2), "right": (-1, 0, 0.2)}
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, views={name: TURN for name, _ in PIECES}, merge=True, cut=up)
	report()
	sheet()
