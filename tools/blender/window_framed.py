# Our own windows, built here instead of taken from a picture, painted by the game (the owner, 2026-11-19).
# Two plain ones in the era's own timber, for the places where an arch reads wrong (of an arched window in a square
# timber frame under a king post: "ở những vị trí như thế này thì làm cửa sổ hình vuông hoặc tròn sẽ đẹp hơn"):
# Window_Square, a square casing with a cross of mullions, a sill and a drip cap, and Window_Round, a round casing
# stepped in two rings with a cross; a peg on every joint. One mesh each: the module paints them its timber.
# And his five era windows remade (see OUR WINDOWS): "thay cho toàn bộ những khung cửa sổ cũ tôi đưa cho bạn bằng khung
# bạn dựng đi", after the stone arch: "nếu tự dựng thì màu sắc, chất lượng sẽ cao hơn ... tùy chỉnh dễ dàng hơn".
# Each one's glass (<name>_Glass) and its pane's outline in art/models/windows/meshy/panes.json (tools/blender/
# window_cut.py opens the bodies by it). Held as his were: the middle of the window at its back, the front to -Z
# (Blender's +Y). Writes art/models/windows/framed/framed_pieces.glb (the plain two), ours_pieces.glb (the five) and
# their check pictures, prints the ROW lines for ConfigMeshyKit.
#   blender -b --factory-startup -P tools/blender/window_framed.py
import json
import math
import os

import bmesh
import bpy
from mathutils import Vector

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "art", "models", "windows")
OUT = os.path.join(ROOT, "framed", "framed_pieces.glb")
CHECK = os.path.join(ROOT, "framed", "framed_check.png")
PANES = os.path.join(ROOT, "meshy", "panes.json")
GLASS, DEEP = 0.17, 0.02  # (the glass's back, in from the window's back, and its thickness: behind the mullions)
BEVEL = 0.03

bpy.ops.wm.read_factory_settings(use_empty=True)


class Solid:
	# closed pieces in one mesh; (x, z) is the window's face, y runs from its back (0) to its front
	def __init__(self):
		self.v, self.f = [], []

	def loft(self, poly0, y0, poly1, y1):
		# a prism whose two ends may be different outlines of as many corners (a stud's tapering sides)
		k, n = len(self.v), len(poly0)
		self.v += [(x, y0, z) for x, z in poly0] + [(x, y1, z) for x, z in poly1]
		self.f += [list(range(k, k + n)), list(range(k + n, k + 2 * n))]
		self.f += [[k + i, k + (i + 1) % n, k + n + (i + 1) % n, k + n + i] for i in range(n)]

	def prism(self, poly, y0, y1):
		self.loft(poly, y0, poly, y1)

	def ring(self, outer, inner, y0, y1):
		k, n = len(self.v), len(outer)
		for y in (y0, y1):
			self.v += [(x, y, z) for x, z in outer] + [(x, y, z) for x, z in inner]
		ob, ib, of, if_ = k, k + n, k + 2 * n, k + 3 * n
		for i in range(n):
			j = (i + 1) % n
			self.f += [[of + i, of + j, if_ + j, if_ + i], [ob + i, ib + i, ib + j, ob + j],
				[ob + i, ob + j, of + j, of + i], [ib + i, if_ + i, if_ + j, ib + j]]

	def strip(self, inner, outer, y0, y1):
		# a closed band between two open lines of as many points (an arch's inner and outer curve)
		k, n = len(self.v), len(inner)
		for y in (y0, y1):
			self.v += [(x, y, z) for x, z in inner] + [(x, y, z) for x, z in outer]
		ib, ob, i_f, of = k, k + n, k + 2 * n, k + 3 * n
		for i in range(n - 1):
			j = i + 1
			self.f += [[i_f + i, of + i, of + j, i_f + j], [ib + i, ib + j, ob + j, ob + i],
				[ib + i, i_f + i, i_f + j, ib + j], [ob + i, ob + j, of + j, of + i]]
		for e in (0, n - 1):
			self.f.append([ib + e, ob + e, of + e, i_f + e])

	def box(self, x0, x1, z0, z1, y0, y1):
		self.prism([(x0, z0), (x1, z0), (x1, z1), (x0, z1)], y0, y1)

	def peg(self, x, z, r, y0, y1):
		self.prism(circle(r, 8, x, z), y0, y1)

	def rod(self, p, q, r, n=8):
		# a round rod from p to q, both (x, y, z): a log, a column's shaft, a rope
		p, q = Vector(p), Vector(q)
		d = (q - p).normalized()
		a = d.cross(Vector((0, 1, 0)))
		if a.length < 1e-3:
			a = d.cross(Vector((1, 0, 0)))
		a.normalize()
		b = d.cross(a)
		k = len(self.v)
		for c in (p, q):
			for i in range(n):
				t = 2 * math.pi * i / n
				self.v.append(tuple(c + a * (r * math.cos(t)) + b * (r * math.sin(t))))
		self.f += [list(range(k, k + n)), list(range(k + n, k + 2 * n))]
		self.f += [[k + i, k + (i + 1) % n, k + n + (i + 1) % n, k + n + i] for i in range(n)]

	def object(self, name, bevel, segments=1):
		# (`bevel` is the width rounded off every sharp edge, 0 for none)
		me = bpy.data.meshes.new(name)
		me.from_pydata(self.v, [], self.f)
		bm = bmesh.new()
		bm.from_mesh(me)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
		bm.to_mesh(me)
		bm.free()
		ob = bpy.data.objects.new(name, me)
		bpy.context.scene.collection.objects.link(ob)
		if bevel:
			mod = ob.modifiers.new("bevel", "BEVEL")
			mod.width, mod.segments, mod.limit_method = bevel, segments, "ANGLE"
			mod.angle_limit = math.radians(40)
			dg = bpy.context.evaluated_depsgraph_get()
			ob.data = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
			ob.modifiers.remove(mod)
		return ob


def rect(hx, hz):
	return [(-hx, -hz), (hx, -hz), (hx, hz), (-hx, hz)]


def rect_at(hw, z0, z1):
	return [(-hw, z0), (hw, z0), (hw, z1), (-hw, z1)]


def circle(r, n, cx=0.0, cz=0.0):
	return [(cx + r * math.cos(2 * math.pi * i / n), cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def seg(hw, spring, crown):
	# the middle's height and the radius of a round head from the springing to the crown over an opening 2 hw wide
	c = (crown * crown - hw * hw - spring * spring) / (2 * (crown - spring))
	return c, crown - c


def arch_outline(hw, foot, r, c, n=16):
	# an outline `hw` each side of the middle, from its foot round a head `r` round about (0, c)
	a = math.acos(min(1.0, hw / r))
	return [(-hw, foot), (hw, foot)] + [(r * math.cos(t), c + r * math.sin(t))
		for t in (a + (math.pi - 2 * a) * i / n for i in range(n + 1))]


def arc(r, c, a0, a1, n=16):
	return [(r * math.cos(t), c + r * math.sin(t)) for t in (a0 + (a1 - a0) * i / n for i in range(n + 1))]


def bar(p, q, half):
	# a straight bar `half` each side of the line from p to q on the face, as an outline
	k = half / math.hypot(q[0] - p[0], q[1] - p[1])
	nx, nz = (p[1] - q[1]) * k, (q[0] - p[0]) * k
	return [(p[0] + nx, p[1] + nz), (q[0] + nx, q[1] + nz), (q[0] - nx, q[1] - nz), (p[0] - nx, p[1] - nz)]


N = 32  # (the round one's segments)

# WINDOW_SQUARE: the casing 2.6 square round an opening of 1.9, 0.42 deep; a mullion and a transom 0.14 wide set back
# in it (their ends run into the casing: no seam); a sill 3.1 long proud of the casing and a drip cap over it; a peg at
# each corner of the casing and one where the bars cross
sq = Solid()
sq.ring(rect(1.3, 1.3), rect(0.95, 0.95), 0.0, 0.42)
sq.box(-0.07, 0.07, -1.0, 1.0, 0.08, 0.34)
sq.box(-1.0, 1.0, -0.07, 0.07, 0.08, 0.34)
sq.box(-1.55, 1.55, -1.5, -1.3, 0.0, 0.66)
sq.box(-1.45, 1.45, 1.3, 1.48, 0.0, 0.56)
for x in (-1.125, 1.125):
	for z in (-1.125, 1.125):
		sq.peg(x, z, 0.075, 0.4, 0.47)
sq.peg(0, 0, 0.1, 0.32, 0.4)

# WINDOW_ROUND: an outer ring 3 across, 0.3 deep, and a prouder inner ring round an opening 2.2 across; the cross set
# back in it; a peg where each bar meets the ring and one where they cross
rd = Solid()
rd.ring(circle(1.5, N), circle(1.31, N), 0.0, 0.3)
rd.ring(circle(1.34, N), circle(1.1, N), 0.0, 0.44)
rd.box(-0.07, 0.07, -1.15, 1.15, 0.08, 0.34)
rd.box(-1.15, 1.15, -0.07, 0.07, 0.08, 0.34)
for x, z in ((0, 1.22), (0, -1.22), (1.22, 0), (-1.22, 0)):
	rd.peg(x, z, 0.075, 0.42, 0.49)
rd.peg(0, 0, 0.1, 0.32, 0.4)

gs = Solid()
gs.box(-0.98, 0.98, -0.98, 0.98, GLASS, GLASS + DEEP)
gr = Solid()
gr.prism(circle(1.13, N), GLASS, GLASS + DEEP)

pieces = [sq.object("Window_Square", BEVEL), gs.object("Window_Square_Glass", 0),
	rd.object("Window_Round", BEVEL), gr.object("Window_Round_Glass", 0)]
outlines = {"Window_Square": (rect(0.95, 0.95), GLASS), "Window_Round": (circle(1.1, N), GLASS)}

# OUR WINDOWS: each of his five in four pieces the module paints: <name> the window itself in the era's boards (a
# casing set back in the opening and its bars), <name>_Frame its surround, <name>_Trim the rope or the gold on it, and
# <name>_Glass. Each keeps his window's opening, a hair inside it (the walls are already cut for it), and about his
# window's size, so it takes his place at his scale.
OG = 0.09  # (the glass's back: through the middle of the bars)
ours, kinds = [], []


def window(name, frame, trim, sash, glass, opening, glass_y=OG, frame_bevel=BEVEL, frame_segments=1):
	ga = Solid()
	ga.prism(glass, glass_y, glass_y + DEEP)
	ours.extend([sash.object(name, BEVEL), frame.object(name + "_Frame", frame_bevel, frame_segments),
		trim.object(name + "_Trim", 0.02), ga.object(name + "_Glass", 0)])
	outlines[name] = (opening, glass_y)


def casing(opening, inner, bars):
	# the window itself: a casing round the opening, its bars set back in it (their ends run into the casing)
	s = Solid()
	s.ring(opening, inner, 0.0, 0.2)
	for x0, x1, z0, z1 in bars:
		s.box(x0, x1, z0, z1, 0.03, 0.16)
	return s


# WINDOW_LASHED, the hamlet's (his Window_Log): four round logs crossing past each other at the corners, each crossing
# lashed with an X of rope; a casing with a cross of bars. Its opening 1.9 wide, from -0.67 to 0.76.
LW, LB, LT = 0.95, -0.67, 0.76
LM = (LB + LT) / 2
lf = Solid()
for s in (1, -1):
	lf.rod((s * 1.16, 0.21, -1.22), (s * 1.16, 0.21, 1.3), 0.21)
for z, r in ((LT + 0.21, 0.21), (LB - 0.23, 0.23)):
	lf.rod((-1.66, 0.32, z), (1.66, 0.32, z), r)
lt = Solid()
for cx in (1.16, -1.16):
	for cz in (LT + 0.21, LB - 0.23):
		for dx, dz in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
			lt.rod((cx, 0.6, cz), (cx + dx * 0.25, 0.2, cz + dz * 0.25), 0.045, 6)
window("Window_Lashed", lf, lt, casing(rect_at(LW, LB, LT), rect_at(LW - 0.12, LB + 0.12, LT - 0.12),
	[(-0.045, 0.045, LB + 0.06, LT - 0.06), (-LW + 0.06, LW - 0.06, LM - 0.045, LM + 0.045)]),
	rect_at(LW - 0.07, LB + 0.07, LT - 0.07), rect_at(LW, LB, LT), frame_bevel=0.04)

# WINDOW_PAINTED, the village's (his Window_Green): a broad painted board frame, a raised panel down each side and a
# moulding round the window, a sill under it; a gold stud on each corner; a casing with a cross of bars. Its opening
# 1.8 wide, from -0.65 to 0.8.
PW, PB, PT = 0.9, -0.65, 0.8
PM = (PB + PT) / 2
pf = Solid()
pf.ring(rect_at(1.62, -1.15, 1.36), rect_at(PW, PB, PT), 0.0, 0.24)
pf.ring(rect_at(PW + 0.16, PB - 0.16, PT + 0.16), rect_at(PW, PB, PT), 0.24, 0.32)
for s in (1, -1):
	pf.box(min(s * 1.13, s * 1.47), max(s * 1.13, s * 1.47), PB, PT, 0.24, 0.3)
pf.box(-1.8, 1.8, -1.36, -1.15, 0.0, 0.56)
pt = Solid()
for x in (1.3, -1.3):
	for z in (1.1, -0.92):
		pt.loft([(x + a, z + b) for a, b in rect(0.15, 0.15)], 0.24, [(x + a, z + b) for a, b in rect(0.04, 0.04)], 0.44)
window("Window_Painted", pf, pt, casing(rect_at(PW, PB, PT), rect_at(PW - 0.12, PB + 0.12, PT - 0.12),
	[(-0.045, 0.045, PB + 0.06, PT - 0.06), (-PW + 0.06, PW - 0.06, PM - 0.045, PM + 0.045)]),
	rect_at(PW - 0.07, PB + 0.07, PT - 0.07), rect_at(PW, PB, PT))

# WINDOW_ARCH, the town's (his Window_StoneArch; the first one, 2026-11-19: "dựng khung cửa sổ gỗ nằm bên trong khung
# cửa sổ vòm bạn tự dựng", then "tôi thích cái khung cửa sổ bạn dựng đấy, rất đẹp"): dressed stones rounded at their
# edges (a sill, three blocks up each jamb, long and short, seven voussoirs and a prouder keystone); a gold boss on the
# keystone and a stud on every joint of the bars; a casing, a mullion and two transoms. Its opening 1.4 wide, its foot
# at -1.03, a head springing at 0.17 and rising to 0.66 from a middle under the springing. One ring of stones a window
# (his note): the bodies have none of their own round it.
AW, FOOT, SPRING, CROWN = 0.70, -1.03, 0.17, 0.66
AC, AR = seg(AW, SPRING, CROWN)
RING, JOINT, PROUD = 0.48, 0.035, 0.48  # (the voussoirs across, the joints between stones, the stones off the wall)
st = Solid()
st.box(-1.1, 1.1, FOOT - 0.3, FOOT, 0.0, 0.62)  # the sill
a0 = math.acos(AW / AR)
# (the springer's top runs along the first joint, the radius at the springing, half a joint below it)
top_out = ((AR + RING) * math.cos(a0) + math.sin(a0) * JOINT / 2, AC + (AR + RING) * math.sin(a0) - math.cos(a0) * JOINT / 2)
top_in = SPRING - JOINT / 2 / math.cos(a0)
for s in (1, -1):
	st.prism([(s * x, z) for x, z in ((AW, FOOT + JOINT), (1.36, FOOT + JOINT), (1.36, -0.62), (AW, -0.62))], 0, PROUD)
	st.prism([(s * x, z) for x, z in ((AW, -0.62 + JOINT), (1.16, -0.62 + JOINT), (1.16, -0.21), (AW, -0.21))], 0, PROUD)
	st.prism([(s * x, z) for x, z in ((AW, -0.21 + JOINT), (1.36, -0.21 + JOINT), (1.36, top_out[1]), top_out,
		(AW, top_in))], 0, PROUD)
side = (math.pi / 2 - math.radians(12) - a0) / 3  # (the keystone spans 24 degrees, three voussoirs each side of it)
cuts = [a0 + side * i for i in range(4)] + [math.pi - a0 - side * i for i in range(3, -1, -1)]
d = JOINT / 2 / (AR + RING / 2)
for i in range(7):
	t0, t1 = cuts[i] + d, cuts[i + 1] - d
	tm = (t0 + t1) / 2
	r1, y1 = (AR + RING + 0.16, PROUD + 0.12) if i == 3 else (AR + RING, PROUD)
	# (from the middle of its inner curve, the one corner every other corner can be seen from: Roblox fans faces)
	st.prism([(r * math.cos(t), AC + r * math.sin(t)) for r, t in
		((AR, tm), (AR, t1), (r1, t1), (r1, tm), (r1, t0), (AR, t0))], 0, y1)
gd = Solid()
kz = AC + AR + (RING + 0.16) / 2
gd.prism(circle(0.13, 12, 0, kz), PROUD + 0.1, PROUD + 0.18)
gd.prism(circle(0.075, 12, 0, kz), PROUD + 0.18, PROUD + 0.25)
for x, z, r, y in ((0, -0.42, 0.055, 0.2), (0, 0.15, 0.055, 0.2), (0, FOOT + 0.065, 0.045, 0.24),
	(0, CROWN - 0.065, 0.045, 0.24), (0.635, -0.42, 0.045, 0.24), (-0.635, -0.42, 0.045, 0.24),
	(0.635, 0.15, 0.045, 0.24), (-0.635, 0.15, 0.045, 0.24)):
	gd.peg(x, z, r, y, y + 0.06)
wd = Solid()
wd.ring(arch_outline(AW, FOOT, AR, AC), arch_outline(AW - 0.13, FOOT + 0.13, AR - 0.13, AC), 0.02, 0.26)
wd.box(-0.05, 0.05, FOOT + 0.08, CROWN - 0.08, 0.07, 0.22)
for z in (-0.42, 0.15):
	wd.box(-0.6, 0.6, z - 0.045, z + 0.045, 0.07, 0.22)
window("Window_Arch", st, gd, wd, arch_outline(AW - 0.08, FOOT + 0.08, AR - 0.08, AC), arch_outline(AW, FOOT, AR, AC),
	glass_y=0.12, frame_bevel=0.06, frame_segments=2)

# WINDOW_RIVETED, the glasshouse's (his Window_Iron): an iron plate round a low-arched opening with a raised rim at
# its inner and outer edge, rivets round it and on the sill; a gear on its crown; a casing with a mullion and a
# transom. Its opening 1.48 wide, its foot at -0.97, a head springing at 0.02 and rising to 0.35.
IW, IB, IS, IC = 0.74, -0.97, 0.02, 0.35
ic, ir = seg(IW, IS, IC)
rf = Solid()
outer = arch_outline(IW + 0.42, IB - 0.3, ir + 0.42, ic)
rf.ring(outer, arch_outline(IW, IB, ir, ic), 0.0, 0.22)
rf.ring(arch_outline(IW + 0.1, IB - 0.1, ir + 0.1, ic), arch_outline(IW, IB, ir, ic), 0.22, 0.3)
rf.ring(outer, arch_outline(IW + 0.32, IB - 0.2, ir + 0.32, ic), 0.22, 0.3)
rf.box(-1.32, 1.32, IB - 0.32, IB, 0.0, 0.42)
rt = Solid()
for s in (1, -1):
	for z in (-0.82, -0.54, -0.26, 0.02):
		rt.peg(s * (IW + 0.21), z, 0.05, 0.2, 0.27)
for k in range(7):
	t = math.radians(40 + 100 * k / 6)
	rt.peg((ir + 0.21) * math.cos(t), ic + (ir + 0.21) * math.sin(t), 0.05, 0.2, 0.27)
for x in (-1.0, -0.5, 0.0, 0.5, 1.0):
	rt.peg(x, IB - 0.16, 0.05, 0.4, 0.47)
gz = ic + ir + 0.42 + 0.2  # (the gear's middle, standing on the plate's crown)
rt.ring(circle(0.3, 24, 0, gz), circle(0.11, 24, 0, gz), 0.1, 0.36)
for k in range(8):
	t = 2 * math.pi * (k + 0.5) / 8
	rt.prism(bar((0.27 * math.cos(t), gz + 0.27 * math.sin(t)), (0.41 * math.cos(t), gz + 0.41 * math.sin(t)), 0.07),
		0.1, 0.36)
rt.peg(0, gz, 0.07, 0.1, 0.42)
window("Window_Riveted", rf, rt, casing(arch_outline(IW, IB, ir, ic), arch_outline(IW - 0.11, IB + 0.11, ir - 0.11, ic),
	[(-0.04, 0.04, IB + 0.06, IC - 0.06), (-IW + 0.06, IW - 0.06, -0.34, -0.26)]),
	arch_outline(IW - 0.06, IB + 0.06, ir - 0.06, ic), arch_outline(IW, IB, ir, ic))

# WINDOW_PALACE, the capital's (his Window_Marble): a marble archivolt round the opening down to a plinth, a column
# each side on a gold base under a gold capital, an entablature block on each, a hood over the arch resting on them, a
# medallion with a gold crown on the crown; a casing with a mullion and two transoms. Its opening 1.36 wide, its foot at
# -1.03, a head springing at 0.11 and rising to 0.6.
MW, MB, MS, MC = 0.68, -1.03, 0.11, 0.6
mc, mr = seg(MW, MS, MC)
ma = math.asin((MS - mc) / mr)  # (the springing's angle on the opening's curve)
mo = mr + 0.4  # (the archivolt's outer curve)
foot = (mo * math.cos(ma), mc + mo * math.sin(ma))
mf = Solid()
mf.strip(arc(mr, mc, ma, math.pi - ma), arc(mo, mc, ma, math.pi - ma), 0.0, 0.3)
for s in (1, -1):
	mf.prism([(s * x, z) for x, z in ((MW, MB), (foot[0], MB), foot, (MW, MS))], 0.0, 0.3)
	mf.rod((s * 1.32, 0.2, MB + 0.14), (s * 1.32, 0.2, 0.25), 0.14, 12)
	mf.box(min(s * 0.86, s * 1.58), max(s * 0.86, s * 1.58), 0.4, 0.58, 0.0, 0.46)
hi, ho = math.asin((0.58 - mc) / mo), math.asin((0.58 - mc) / (mo + 0.16))
mf.strip(arc(mo, mc, hi, math.pi - hi), arc(mo + 0.16, mc, ho, math.pi - ho), 0.0, 0.42)
mf.box(-1.6, 1.6, MB - 0.42, MB, 0.0, 0.5)
mz = mc + mo + 0.16 + 0.12  # (the medallion's middle, on the hood's crown)
mf.prism(circle(0.26, 20, 0, mz), 0.0, 0.4)
mt = Solid()
for s in (1, -1):
	mt.box(min(s * 1.12, s * 1.52), max(s * 1.12, s * 1.52), MB, MB + 0.14, 0.0, 0.4)
	mt.box(min(s * 1.1, s * 1.54), max(s * 1.1, s * 1.54), 0.25, 0.4, 0.0, 0.42)
mt.ring(circle(0.26, 20, 0, mz), circle(0.2, 20, 0, mz), 0.4, 0.46)
mt.box(-0.13, 0.13, mz - 0.09, mz - 0.01, 0.4, 0.48)  # (the crown: a band and three points)
for poly in (((-0.13, -0.01), (-0.05, -0.01), (-0.15, 0.09)), ((-0.06, -0.01), (0.06, -0.01), (0.0, 0.12)),
	((0.05, -0.01), (0.13, -0.01), (0.15, 0.09))):
	mt.prism([(x, mz + z) for x, z in poly], 0.4, 0.48)
window("Window_Palace", mf, mt, casing(arch_outline(MW, MB, mr, mc), arch_outline(MW - 0.11, MB + 0.11, mr - 0.11, mc),
	[(-0.04, 0.04, MB + 0.06, MC - 0.06), (-MW + 0.06, MW - 0.06, -0.49, -0.41), (-MW + 0.06, MW - 0.06, MS - 0.04,
	MS + 0.04)]), arch_outline(MW - 0.06, MB + 0.06, mr - 0.06, mc), arch_outline(MW, MB, mr, mc))

# the rows: each piece about its own middle (as Roblox centres it), its middle from the window's held point
rows = []
for ob in pieces + ours:
	me = ob.data
	lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
	hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
	mid, dim = (lo + hi) / 2, hi - lo
	for v in me.vertices:
		v.co -= mid
	ob.location = mid
	rows.append("%s = { { mesh = 0, tex = \"\", size = { %.3f, %.3f, %.3f }, at = { %.3f, %.3f, %.3f } } }," % (
		ob.name, dim.x, dim.z, dim.y, mid.x, mid.z, -mid.y))
	print("PIECE", ob.name, "tris", sum(len(p.vertices) - 2 for p in me.polygons))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
for group, path in ((pieces, OUT), (ours, os.path.join(ROOT, "framed", "ours_pieces.glb"))):
	bpy.ops.object.select_all(action="DESELECT")
	for ob in group:
		ob.select_set(True)
	bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_materials="NONE")

# the panes' outlines beside the owner's (window_glass.py keeps these when it runs again)
with open(PANES, encoding="utf-8") as fh:
	panes = json.load(fh)
for name, (poly, glass) in outlines.items():
	panes[name] = {"outline": [[round(x, 4), round(z, 4)] for x, z in poly], "z": -glass}
with open(PANES, "w") as fh:
	json.dump(panes, fh, indent=1)

# the checks: the plain two side by side, a little from the side; the five in a row before a wall, painted as the
# eras paint them (the window brown, logs, green boards, stone, iron, marble; rope or gold), the glass blue
for ob, dx in zip(pieces, (-1.8, -1.8, 1.8, 1.8)):
	ob.location.x += dx
	ob.color = (0.2, 0.45, 0.7, 1) if ob.name.endswith("_Glass") else (0.59, 0.33, 0.16, 1)
FRAMES = ((0.55, 0.33, 0.16, 1), (0.24, 0.5, 0.37, 1), (0.84, 0.82, 0.76, 1), (0.28, 0.29, 0.31, 1), (0.88, 0.86, 0.82, 1))
for k in range(5):
	sash, frame, trim, glass = ours[4 * k:4 * k + 4]
	for ob, colour in ((sash, (0.36, 0.2, 0.1, 1)), (frame, FRAMES[k]),
		(trim, (0.77, 0.64, 0.43, 1) if k == 0 else (0.93, 0.72, 0.22, 1)), (glass, (0.2, 0.45, 0.7, 1))):
		ob.color = colour
		ob.location.x += (k - 2) * 4.0
		ob.hide_render = True
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.color_type = "OBJECT"
scene.display.shading.light = "STUDIO"
scene.render.resolution_x, scene.render.resolution_y = 960, 540
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
scene.collection.objects.link(cam)
cam.location = Vector((2.4, 9.0, 1.6))
cam.rotation_euler = (Vector((0, 0, 0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.lens = 50
scene.camera = cam
scene.render.filepath = CHECK
bpy.ops.render.render(write_still=True)
for ob in pieces:
	ob.hide_render = True
for ob in ours:
	ob.hide_render = False
wall = Solid()
wall.box(-10.5, 10.5, -2.2, 2.2, -0.3, 0.0)
wall.object("check_wall", 0).color = (0.55, 0.55, 0.58, 1)
scene.render.resolution_x, scene.render.resolution_y = 1920, 600
cam.location = Vector((3.0, 30.0, -1.0))
cam.rotation_euler = (Vector((0, 0, 0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
scene.render.filepath = os.path.join(ROOT, "framed", "ours_check.png")
bpy.ops.render.render(write_still=True)
for r in rows:
	print("ROW", r)
print("FRAMED OK", len(pieces) + len(ours))
