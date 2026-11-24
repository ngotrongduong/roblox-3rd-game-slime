# The village landmarks' BODIES, whole, from Blender (the owner, 2026-11-17: "dựng lại tất cả các công trình bằng
# blender", "cánh cửa chính mở nhé, và có thể đi vào bên trong nhà"): each era of a building is one set of meshes, one
# object a MATERIAL (the game paints the era's colour and a real material), hollow, its great door standing open. The
# sizes are the landmark module's own (LOOKS in src/server/Granary.luau ...), so the module's part shell, kept unseen
# as the collision, and everything a level switches on still fit. Measured from ChatGPT's four-side sheets
# (docs/areas/village-v2/views/). Run headless:
#   & "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\landmark_bodies.py"
# It writes art/models/granary/blender/<Body>.fbx (the folder tools/kit/upload_village_pieces.js uploads), <Body>.png and
# four elevations <Body>_front / _left / _back / _right.png to hold beside the sheet.
#
# Axes: the module's (x, y up, z from the front wall to the back; +x is the left as one walks in) become Blender's
# (x, -z, y): the front faces +Y, the origin is the middle of the front wall's foot.
import json
import math
import os
import random
import re
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
import window_cut  # noqa: E402
from granary_pieces import M  # noqa: E402
from mathutils import Vector  # noqa: E402

G.COL.update({"Plaster": (0.93, 0.86, 0.71), "Timber": (0.43, 0.28, 0.16), "Thatch": (0.91, 0.75, 0.33),
	"Planks": (0.59, 0.38, 0.21), "Pane": (1.0, 0.84, 0.47)})

BASE, FLOOR, T = 1.2, 0.4, 0.6  # the stone foot, the yard's paving, a wall's thickness: as in the modules
SLOTS = ("Stone", "Plaster", "Timber", "Thatch", "Planks", "Iron", "Pane")


def new():
	return {k: M() for k in SLOTS}


class Face:
	# A wall seen from outside, in the axes the helpers of granary_pieces draw in: local x along the wall (to the
	# viewer's LEFT), y out of the wall, z up. `ang` turns it round the up axis, (ox, oy) is where its origin stands.
	def __init__(s, ang, ox, oy):
		s.c, s.s, s.ox, s.oy = math.cos(ang), math.sin(ang), ox, oy

	def put(s, out, t):
		done = set()  # (two slots of one colour share a mesh: see `granary`)
		for k, src in t.items():
			if id(src) in done:
				continue
			done.add(id(src))
			m = out[k]
			i = len(m.v)
			m.v.extend((s.ox + x * s.c - y * s.s, s.oy + x * s.s + y * s.c, z) for x, y, z in src.v)
			m.f.extend(tuple(i + j for j in f) for f in src.f)


def lbox(m, u0, u1, v0, v1, n0, n1, ch=0.0):
	# a box in a face's axes: u along the wall, v up, n out of it
	c, s = ((u0 + u1) / 2, (n0 + n1) / 2, (v0 + v1) / 2), (abs(u1 - u0), abs(n1 - n0), abs(v1 - v0))
	if ch:
		G.cbox(m, c, s, ch)
	else:
		G.box(m, c, s)


def pblock(m, u0, u1, v0, v1, n0, n1, ch=0.09):
	# a facing block whose back and sides are buried in the core and its neighbours: only its face's edges chamfered (a
	# closed solid of 20 triangles; lbox's chamfered box is 44, and a wall of them broke a body's budget, 2026-11-19)
	ch = min(ch, (u1 - u0) * 0.4, (v1 - v0) * 0.4, (n1 - n0) * 0.8)
	a = n1 - ch
	i0 = m.add([(u, n0, v) for u, v in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))] +
		[(u, a, v) for u, v in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))] +
		[(u, n1, v) for u, v in ((u0 + ch, v0 + ch), (u1 - ch, v0 + ch), (u1 - ch, v1 - ch), (u0 + ch, v1 - ch))])
	m.f.append(tuple(i0 + j for j in (3, 2, 1, 0)))
	for i in range(4):
		j = (i + 1) % 4
		m.f.append((i0 + i, i0 + j, i0 + 4 + j, i0 + 4 + i))
		m.f.append((i0 + 4 + i, i0 + 4 + j, i0 + 8 + j, i0 + 8 + i))
	m.f.append(tuple(i0 + 8 + j for j in range(4)))


def mbox(m, x0, x1, y0, y1, z0, z1, ch=0.0):
	# a box in the module's axes
	lbox(m, x0, x1, y0, y1, -z1, -z0, ch)


def mbar(m, p, q, w, t):
	G.bar(m, (p[0], -p[2], p[1]), (q[0], -q[2], q[1]), w, t)


def seg(w, spring, rise, n=8):
	# the points of a low arch over an opening `w` wide, from its +u end to its -u end
	r = (w * w / 4 + rise * rise) / (2 * rise)
	a = math.asin(w / 2 / r)
	return [(r * math.sin(a - 2 * a * k / n), spring + rise - r + r * math.cos(a - 2 * a * k / n)) for k in range(n + 1)]


def wall(m, u0, u1, v0, v1, holes=(), n0=-T, n1=0.0):
	# a wall from corner to corner, less its holes (u0, u1, v0, v1), as boxes
	us = sorted({u0, u1} | {x for h in holes for x in h[:2] if u0 < x < u1})
	for a, b in zip(us, us[1:]):
		mid, v = (a + b) / 2, v0
		for h in sorted((h for h in holes if h[0] < mid < h[1]), key=lambda h: h[2]):
			if h[2] > v + 1e-3:
				lbox(m, a, b, v, h[2], n0, n1)
			v = max(v, h[3])
		if v < v1 - 1e-3:
			lbox(m, a, b, v, v1, n0, n1)


def courses(m, u0, u1, v0, v1, n0, n1, rows, length=2.0, ch=0.09, blk=lbox):
	# courses of chamfered blocks, every other one half a block on: the joints are real grooves (`blk` pblock: cheaper)
	h = (v1 - v0) / rows
	n = max(1, round((u1 - u0) / length))
	step = (u1 - u0) / n
	for r in range(rows):
		cuts = [u0 + step * k for k in range(n + 1)]
		if r % 2:
			cuts = [u0] + [u0 + step * (k + 0.5) for k in range(n)] + [u1]
		for a, b in zip(cuts, cuts[1:]):
			blk(m, a, b, v0 + r * h, v0 + (r + 1) * h, n0, n1, ch)


def window(t, uc, vc, w, h, rise=0.32, fw=0.24, frame="Timber", pane="Pane"):
	# An arched window of four panes in a timber frame that goes through the wall, a pane on each face. The wall is
	# not cut: the game's own wall (the collision) stands inside the model's and would show in the hole.
	v0, top = vc - h / 2, vc + h / 2
	spring = top - rise
	arcp = [(uc + x, z) for x, z in seg(w, spring, rise)]
	fr = t[frame]
	for n0, n1 in ((0.0, 0.06), (-T - 0.06, -T)):
		G.prism(t[pane], [(uc - w / 2, v0), (uc + w / 2, v0)] + arcp, n0, n1)
		lbox(fr, uc - 0.07, uc + 0.07, v0, top - 0.02, n0 - 0.04, n1 + 0.04)
		lbox(fr, uc - w / 2, uc + w / 2, vc - 0.07, vc + 0.07, n0 - 0.04, n1 + 0.04)
	for s in (-1, 1):
		lbox(fr, uc + s * w / 2, uc + s * (w / 2 + fw), v0, spring, -T - 0.14, 0.2, 0.04)
	lbox(fr, uc - w / 2 - 0.42, uc + w / 2 + 0.42, v0 - 0.26, v0, -T - 0.2, 0.42, 0.05)
	G.prism(fr, [(uc - w / 2 - fw, top + fw), (uc - w / 2 - fw, spring)] + arcp[::-1] + [(uc + w / 2 + fw, spring),
		(uc + w / 2 + fw, top + fw)], -T - 0.14, 0.2)


def hatch(t, uc, vc, w, h):
	# a loft hatch: louvres in a timber frame, proud of the wall
	fr, pl = t["Timber"], t["Planks"]
	for s in (-1, 1):
		lbox(fr, uc + s * w / 2, uc + s * (w / 2 + 0.26), vc - h / 2, vc + h / 2, 0, 0.3, 0.05)
	lbox(fr, uc - w / 2 - 0.36, uc + w / 2 + 0.36, vc + h / 2, vc + h / 2 + 0.28, 0, 0.34, 0.05)
	lbox(fr, uc - w / 2 - 0.36, uc + w / 2 + 0.36, vc - h / 2 - 0.28, vc - h / 2, 0, 0.38, 0.05)
	lbox(pl, uc - w / 2, uc + w / 2, vc - h / 2, vc + h / 2, 0, 0.08)
	n = round(h / 0.34)
	for k in range(n):
		v = vc - h / 2 + (k + 0.5) * h / n
		sec = ((0.08, v + 0.13), (0.26, v - 0.02), (0.26, v - 0.09), (0.08, v + 0.06))
		G.sweep(pl, [[(u, nn, vv) for nn, vv in sec] for u in (uc - w / 2, uc + w / 2)])


def ring(m, c, r0=0.26, r=0.055):
	# a ring handle lying on a face, its middle at c
	rng = G.lathe(m, [(r0 + r * math.cos(G.TAU * k / 6), r * math.sin(G.TAU * k / 6)) for k in range(6)], 10, loop=True)
	G.xform(m, rng, lambda q: (c[0] + q[0], c[1] + q[2], c[2] + q[1]))


def roll(m, p, q, r, sides=8):
	# a round roll from p to q (Blender points)
	p, q = G.Vector(p), G.Vector(q)
	d = (q - p).normalized()
	u = d.cross(G.Vector((0, 0, 1)) if abs(d.z) < 0.95 else G.Vector((1, 0, 0))).normalized()
	v = u.cross(d)
	G.sweep(m, [[tuple(c + r * (math.cos(G.TAU * i / sides) * u + math.sin(G.TAU * i / sides) * v)) for i in range(sides)]
		for c in (p, q)])


def thatch(m, eave, top, z0, z1, rows, thick=0.8, lip=0.42, ends=0.0, step=0.5):
	# One slope of thatch from `eave` up to `top` ((x, y) in the module's axes), z0..z1 along the ridge: a slab under
	# `rows` courses, each standing `lip` proud over the one below, its foot ragged (every other point hangs lower).
	# `ends` > 0 cuts each course's two ends unevenly, up to that far out (a verge of straw, not a sawn edge).
	(ex, ey), (tx, ty) = eave, top
	run = math.hypot(tx - ex, ty - ey)
	dx, dy = (tx - ex) / run, (ty - ey) / run
	nx, ny = (-dy, dx) if dx > 0 else (dy, -dx)  # the slope's normal, the one that points up

	def at(a, nn, z):
		return (ex + dx * a + nx * nn, -z, ey + dy * a + ny * nn)

	G.sweep(m, [[at(0, -thick, z), at(0, 0, z), at(run, 0, z), at(run, -thick, z)] for z in (z0, z1)])
	nz = max(2, round((z1 - z0 + 0.3) / step))  # (`step` 0.5 for the landmarks; the cottage's small roofs take a coarser one)
	rnd = random.Random(7)
	for k in range(rows):
		a0 = run * k / rows - (0.28 if k == 0 else 0.55)
		a1 = run * (k + 1) / rows + 0.05
		foot = -thick if k == 0 else -0.05  # (the eave's course is as thick as the roof)
		c0, c1 = z0 - 0.15, z1 + 0.15
		if ends:
			c0, c1 = c0 - ends * rnd.random(), c1 + ends * rnd.random()
		secs = []
		for j in range(nz + 1):
			z = c0 + (c1 - c0) * j / nz
			# the foot is one unbroken fringe that leans out over the course below: tufts of uneven length
			jag = (0.5 if j % 2 else 0.12) + 0.14 * rnd.random()
			hi = lip * (0.85 + 0.3 * rnd.random())
			secs.append([at(a0 + 0.1, foot, z), at(a0 - jag, hi, z), at(a1, 0.03, z), at(a1, -0.05, z)])
		G.sweep(m, secs)


def gable_frame(t, half, wall_h, rise, hatch_y):
	# what the front and the back gable share: the tie beam, king post, struts, rafters under the thatch, a collar and
	# the loft hatch on it
	fr, ridge = t["Timber"], wall_h + rise
	lbox(fr, -half - 0.18, half + 0.18, wall_h - 0.25, wall_h + 0.25, -0.1, 0.26, 0.07)
	lbox(fr, -0.21, 0.21, wall_h + 0.25, ridge - 1.3, -0.1, 0.18, 0.05)
	for s in (-1, 1):
		G.bar(fr, (s * half * 0.62, 0.04, wall_h + 0.2), (0, 0.04, wall_h + rise * 0.55), 0.3, 0.36)
		G.bar(fr, (s * (half - 1.3), 0.06, wall_h + 0.15), (0, 0.06, ridge - 1.15), 0.34, 0.4)
	lbox(fr, -half * 0.39, half * 0.39, hatch_y - 1.25, hatch_y - 0.9, -0.1, 0.2, 0.05)
	hatch(t, 0, hatch_y, 1.6, 1.8)


# ---------------------------------------------------------------- the Granary


def granary1():
	# era 1 (LOOKS[1] of Granary.luau), remodelled 2026-11-18 on the owner's marks (40 of 100: thin timbers, the wrong
	# proportions, round rolls on the thatch), measured on views/granary_views_era1.webp with a pixel grid
	# (docs/areas/village-v2/granary-remodel.md): a hall as deep as it is wide under a steep straw roof of six hanging
	# courses, a heavy frame of brown timber, the great door under a timber arch, a louvred vent between queen posts in
	# each gable, the clock tower on tie beams, an open lean-to along the right wall. The windows are the owner's
	# (Window_Log, hung by the module); the tower's straw cap, the clock, the lanterns and the silos are the game's.
	hw, d, wall_h, rise, over, verge = 8.5, 18.0, 9.4, 6.8, 1.85, 1.3
	ridge, pitch = wall_h + rise, rise / hw  # (the thatch's top line: 16.2 over the ridge, 9.4 over the walls)
	plate, tie, foot = (7.15, 7.9), (7.8, 8.7), 1.75  # the eave sides' wall plate, the gables' tie beam, the stone foot
	dw, spring, crown = 8.0, 5.6, 7.3  # the great door: its width, where its timber arch springs, its inner crown
	P0 = -0.1  # a timber's back against the plaster's face
	# the timbers' faces by rank (the owner, 2026-11-19: "trông nó quá phẳng"; RANK_FACE, landmark-build item 25): the main
	# timbers (tie beams, wall plates, sills, arch, rafters) stand proudest and widest, rails next, posts and studs 0.62 of
	# it (the corner posts' 0.3), braces and struts the deepest and thinnest
	FM = 0.48
	FR, FP, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
	TH = 1.1 # the thatch's thickness across the slope
	slant = math.hypot(1, pitch)
	raf = ridge - TH * slant - 0.4 * slant  # the rafters' middle line over the ridge: they lie under the straw

	def raf_y(x):
		return raf - pitch * abs(x)

	out = new()
	front, back = Face(0, 0, 0), Face(math.pi, 0, -d)
	left, right = Face(-math.pi / 2, hw, -d / 2), Face(math.pi / 2, -hw, -d / 2)
	stone, timber = out["Stone"], out["Timber"]

	def foot_courses(t, u0, u1):
		# the stone foot outside: two courses of blocks standing proud of the plaster
		courses(t["Stone"], u0, u1, 0, foot, -0.35, 0.3, 2, 1.7)

	def post(t, u, v0, v1, w=0.75):
		lbox(t["Timber"], u - w / 2, u + w / 2, v0, v1, P0, FP, 0.07)

	def rail(t, u0, u1, v0, v1):
		# a sill on the stone foot: a main timber
		lbox(t["Timber"], u0, u1, v0, v1, P0, FM, 0.07)

	def rivet(t, u, v, r=0.17, n=FM - 0.02):
		# a rivet head on a joint (the owner's rule, 2026-11-19: one at every joint), its foot just in the face at n (the
		# face of the timber that runs on there: a main timber's unless told)
		G.stud(t["Iron"], (u, n, v), (0, 1, 0), r)

	RAIL = FM - 0.02  # (a rivet's depth on a sill, a main timber)

	# the core of the foot under the floor
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)

	# the dock before the door (the leaves swing out over it) and its steps
	leaf_w = dw / 2 - 0.06
	dock_d, dock_hw = leaf_w + 0.6, dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = new()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = new()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	for i in range(3):
		mbox(stone, -4.8 + i * 3.2, -1.6 + i * 3.2, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	def gable(t):
		# what the front and the back share over the walls: the tie beam past the corners, the plaster triangle, the
		# rafters under the straw's verge, queen posts up to them, the louvred vent on the tie beam, the king post
		fr, pl = t["Timber"], t["Planks"]
		lbox(fr, -hw - 0.35, hw + 0.35, tie[0], tie[1], P0, FM, 0.08)
		G.prism(t["Plaster"], [(-hw + 0.2, tie[1]), (hw - 0.2, tie[1]), (0, raf + 0.3)], -T, 0)
		for s in (-1, 1):
			G.bar(fr, (s * (hw + 0.2), (FM - 0.28) / 2, raf_y(hw + 0.2)), (0, (FM - 0.28) / 2, raf), 0.5, FM + 0.28)
			post(t, s * 4.6, tie[1], raf_y(4.6), 0.7)
			for u in (4.6, 8.1):
				rivet(t, s * u, (tie[0] + tie[1]) / 2)
			rivet(t, s * 4.6, raf_y(4.6))  # (the queen post's head, on the rafter)
		vw, v0, v1 = 4.0, tie[1] + 0.2, 11.3
		lbox(pl, -vw / 2, vw / 2, v0, v1, -0.05, 0.08)
		for s in (-1, 1):
			lbox(fr, s * vw / 2, s * (vw / 2 + 0.6), v0 - 0.1, v1 + 0.1, P0, FP, 0.06)
		lbox(fr, -vw / 2 - 0.75, vw / 2 + 0.75, v1, v1 + 0.55, P0, FR, 0.06)
		lbox(fr, -vw / 2 - 0.75, vw / 2 + 0.75, v0 - 0.2, v0 + 0.15, P0, FR, 0.06)
		lbox(fr, -0.2, 0.2, v0, v1, P0, FB + 0.04, 0.04)  # (its middle stile: thin, a brace's depth)
		n = round((v1 - v0) / 0.42)
		for k in range(n):
			v = v0 + (k + 0.5) * (v1 - v0) / n
			sec = ((0.06, v + 0.16), (0.27, v - 0.03), (0.27, v - 0.1), (0.06, v + 0.07))
			for a, b in ((-vw / 2, -0.2), (0.2, vw / 2)):
				G.sweep(pl, [[(u, nn, vv) for nn, vv in sec] for u in (a, b)])
		post(t, 0, v1 + 0.55, raf - 0.1, 0.7)  # the king post to the apex
		for s in (-1, 1):
			rivet(t, s * (vw / 2 + 0.3), v1 + 0.27, 0.14, FR - 0.02)  # (the stiles' heads on the head rail)
			rivet(t, s * (vw / 2 + 0.3), v0 - 0.02, 0.14, FR - 0.02)  # (the stiles' feet on the sill)
		rivet(t, 0, v1 + 0.27, 0.14, FR - 0.02)  # (the king post's foot)
		rivet(t, 0, raf - 0.05)  # (its head, where the rafters meet)

	# THE FRONT: the great door between heavy posts under a timber arch; the side bays plastered on the stone foot, a
	# sill rail over it (the lanterns and the planters are the module's)
	t = new()
	ar = (dw * dw / 4 + (crown - spring) ** 2) / (2 * (crown - spring))
	cy = crown - ar
	half_a = math.asin(dw / 2 / ar)

	def arcp(r, n=14):
		return [(r * math.sin(-half_a + 2 * half_a * k / n), cy + r * math.cos(-half_a + 2 * half_a * k / n))
			for k in range(n + 1)]

	wall(t["Plaster"], -hw, hw, foot, tie[0], [(-dw / 2, dw / 2, 0, tie[0])])
	G.prism(t["Plaster"], [(-dw / 2, tie[0])] + arcp(ar) + [(dw / 2, tie[0])], -T, 0)
	G.prism(t["Timber"], arcp(ar) + arcp(ar + 0.6)[::-1], -0.3, FM)  # (the arch: a main timber, the proudest)
	rivet(t, 0, crown + 0.3, 0.15)  # (the arch's crown under the tie beam)
	for s in (-1, 1):
		post(t, s * (dw / 2 + 0.5), 0, tie[0], 1.0)  # (the great door's posts keep their width)
		rivet(t, s * (dw / 2 + 0.21), spring + 0.21, 0.15)  # (the arch's foot on the post)
		foot_courses(t, s * (dw / 2 + 1.0), s * (hw + 0.3))
		rail(t, s * (dw / 2 + 1.0), s * (hw - 0.4), foot, 2.5)
		for u in (dw / 2 + 1.4, hw - 0.9):
			rivet(t, s * u, 2.12, 0.14, RAIL)
	gable(t)
	front.put(out, t)

	# the leaves, swung open past square onto the dock: planks cut to the arch's line in a frame of stiles and rails,
	# an X brace in each (the sheet's barn door), iron straps at the hinges, a ring handle
	for s in (-1, 1):
		t = new()
		tm = t["Timber"]

		def head(x):
			return cy + math.sqrt(ar * ar - (dw / 2 - x) ** 2) - 0.06

		for k in range(5):
			x0, x1 = leaf_w * k / 5 + 0.015, leaf_w * (k + 1) / 5 - 0.015
			G.prism(t["Planks"], [(x0, BASE + 0.04), (x1, BASE + 0.04), (x1, head(x1)), (x0, head(x0))], -0.13, 0.13)
		lbox(tm, 0.0, 0.45, BASE + 0.04, head(0.45) - 0.02, -0.21, 0.21, 0.04)
		lbox(tm, leaf_w - 0.45, leaf_w, BASE + 0.04, head(leaf_w) - 0.02, -0.21, 0.21, 0.04)
		lo, hi = BASE + 0.55, spring - 0.5
		lbox(tm, 0.0, leaf_w, BASE + 0.04, lo, -0.21, 0.21, 0.04)
		lbox(tm, 0.0, leaf_w, hi, spring, -0.21, 0.21, 0.04)
		G.bar(tm, (0.45, 0, lo), (leaf_w - 0.45, 0, hi), 0.38, 0.45)
		G.bar(tm, (0.45, 0, hi), (leaf_w - 0.45, 0, lo), 0.38, 0.45)
		for v in (BASE + 1.0, spring - 1.0):
			lbox(t["Iron"], -0.05, 1.5, v - 0.13, v + 0.13, -0.25, 0.25, 0.03)
		for n in (-0.24, 0.24):
			ring(t["Iron"], (leaf_w - 0.8, n, BASE + 2.7))
		Face(math.radians(90 - s * 10), s * dw / 2, 0.2).put(out, t)

	# THE SIDES: posts at the thirds (bays of six), a sill rail on the stone foot, the wall plate under the eave (the
	# owner's windows in the bays are the module's)
	for face in (left, right):
		t = new()
		wall(t["Plaster"], -d / 2 + T, d / 2 - T, foot, plate[1] + 1.0)
		foot_courses(t, -d / 2 + 0.4, d / 2 - 0.4)
		rail(t, -d / 2 + 0.3, d / 2 - 0.3, foot, 2.5)
		lbox(t["Timber"], -d / 2 - 0.35, d / 2 + 0.35, plate[0], plate[1], P0, FM, 0.08)
		for u in (-3.0, 3.0):
			post(t, u, 2.5, plate[0])
			rivet(t, u, 2.12)
			rivet(t, u, (plate[0] + plate[1]) / 2)
		for u in (-d / 2 + 0.5, d / 2 - 0.5):
			rivet(t, u, (plate[0] + plate[1]) / 2)
		for u in (-d / 2 + 0.9, d / 2 - 0.9):
			rivet(t, u, 2.12, 0.14, RAIL)  # (the sill rail into the corner post)
		face.put(out, t)

	# THE BACK: a plank door with a Z brace on two stone steps between posts, the gable as the front's (a window each
	# side of the door is the module's)
	t = new()
	fr = t["Timber"]
	door_w, door_h = 2.6, 4.0
	jamb = door_w / 2 + 0.45
	wall(t["Plaster"], -hw, hw, foot, tie[0])
	for s in (-1, 1):
		foot_courses(t, s * (jamb + 0.45), s * (hw + 0.3))
		rail(t, s * (jamb + 0.45), s * (hw - 0.4), foot, 2.5)
		post(t, s * jamb, BASE, tie[0], 0.9)
		rivet(t, s * jamb, (tie[0] + tie[1]) / 2)
		rivet(t, s * jamb, BASE + door_h + 0.3, 0.15, FR - 0.02)  # (the door's head over the post)
		for u in (jamb + 0.85, hw - 0.9):
			rivet(t, s * u, 2.12, 0.14, RAIL)
	lbox(fr, -jamb - 0.45, jamb + 0.45, BASE + door_h, BASE + door_h + 0.6, P0, FR, 0.06)
	# (the back door is shut and lies on the wall, which is not cut: the game's own wall stands inside the model's)
	for k in range(4):
		lbox(t["Planks"], -door_w / 2 + k * door_w / 4 + 0.012, -door_w / 2 + (k + 1) * door_w / 4 - 0.012, BASE + 0.03,
			BASE + door_h, 0, 0.12)
	for v in (BASE + 0.3, BASE + door_h - 0.3):
		lbox(fr, -door_w / 2, door_w / 2, v - 0.25, v + 0.25, 0.1, 0.3, 0.04)
	G.bar(fr, (-door_w / 2 + 0.3, 0.2, BASE + 0.55), (door_w / 2 - 0.3, 0.2, BASE + door_h - 0.55), 0.2, 0.4)
	for v in (BASE + 0.9, BASE + door_h - 0.9):
		lbox(t["Iron"], door_w / 2 - 1.1, door_w / 2 + 0.05, v - 0.1, v + 0.1, 0.12, 0.34, 0.02)
	ring(t["Iron"], (-door_w / 2 + 0.45, 0.32, BASE + door_h / 2), 0.2, 0.045)
	lbox(t["Stone"], -2.0, 2.0, 0, 0.8, 0.3, 1.6, 0.08)
	lbox(t["Stone"], -1.7, 1.7, 0.8, BASE - 0.06, 0.3, 1.0, 0.07)
	gable(t)
	back.put(out, t)

	# the corner posts, a stud and more through, standing on the foot
	for sx in (-1, 1):
		for z0, z1 in ((-0.35, 0.6), (d - 0.6, d + 0.35)):
			mbox(timber, sx * (hw - 0.6), sx * (hw + FP), foot, plate[1], z0, z1, 0.07)

	# THE ROOF: six courses of straw a slope, each hanging its fringe over the one below, the verge's ends ragged (no
	# rolls: the owner, "phần mép của mái rơm không phồng lên như một hình trụ"), a short saddle of straw over the ridge
	# (2026-11-19, the owner: "kết cấu mái rạ cho tất cả các nhà era 1 không hoàn toàn giống nhau": the straw of every
	# era-1 house is `straw_tier`'s. Four tiers up the straw's top line (16.2 over the ridge, 0.8 a stud across), the
	# lower three open over the gable down to the rafters, the top one closing over the ridge; the verge stands out 1.3
	# at the foot and steps in a little a tier)
	th = out["Thatch"]

	def line(y):
		return (ridge - y) / pitch

	def gable_cut(y):
		return max(0.0, (raf + 0.4 - y) / pitch)

	tiers = ((8.0, 10.9), (10.6, 13.0), (12.7, 14.7), (14.4, 16.0))
	for k, (y0, y1) in enumerate(tiers):
		c0 = d / 2 + verge - 0.3 * k
		straw_tier(th, d / 2, y0, y1, (line(y0), line(y1)), (c0, c0 - 0.15), 1.4,
			cut=None if k == 3 else gable_cut, crown=ridge + 0.25 if k == 3 else None)

	# THE CLOCK TOWER: on tie beams across the hall, its legs through the roof; the cap, the clock and the flag are
	# the game's (the dial 3.2 across over the ridge, the shaft's top at 20.2, as the sheet has them)
	tw, zt = 5.3, d * 0.55
	dial = tw * 0.3
	clock_y = ridge + 0.6 + dial
	shaft_top, t_foot = clock_y + dial + 0.2, ridge - pitch * tw / 2 - 0.8
	mbox(out["Plaster"], -tw / 2, tw / 2, t_foot, shaft_top, zt - tw / 2, zt + tw / 2)
	for sx in (-1, 1):
		for sz in (-1, 1):
			mbox(timber, sx * (tw / 2 - 0.65), sx * (tw / 2 + 0.15), t_foot, shaft_top, zt + sz * (tw / 2 - 0.65),
				zt + sz * (tw / 2 + 0.15), 0.07)
			mbox(timber, sx * (tw / 2 - 0.6), sx * tw / 2, wall_h - 0.6, t_foot + 0.3, zt + sz * (tw / 2 - 0.6), zt + sz * tw / 2,
				0.05)
	for sz in (-1, 1):
		z = zt + sz * (tw / 2 - 0.3)
		mbox(timber, -hw + T - 0.05, hw - T + 0.05, wall_h - 1.2, wall_h - 0.6, z - 0.3, z + 0.3, 0.06)
	string_y = clock_y - dial - 0.65
	mbox(timber, -tw / 2 - 0.3, tw / 2 + 0.3, string_y - 0.35, string_y + 0.35, zt - tw / 2 - 0.3, zt + tw / 2 + 0.3, 0.07)
	mbox(timber, -tw / 2 - 0.5, tw / 2 + 0.5, shaft_top, shaft_top + 0.5, zt - tw / 2 - 0.5, zt + tw / 2 + 0.5, 0.1)
	mbox(timber, -tw / 2 - 0.85, tw / 2 + 0.85, shaft_top + 0.5, shaft_top + 0.8, zt - tw / 2 - 0.85, zt + tw / 2 + 0.85, 0.08)
	# a rivet where the string course and the top beam cross each corner post, on every face
	iron = out["Iron"]
	for y, o in ((string_y, tw / 2 + 0.28), (shaft_top + 0.25, tw / 2 + 0.48)):
		for k in (-1, 1):
			a = k * (tw / 2 - 0.25)
			mrivet(iron, (a, y, zt - o), (0, 0, -1), 0.15)
			mrivet(iron, (a, y, zt + o), (0, 0, 1), 0.15)
			mrivet(iron, (o, y, zt + a), (1, 0, 0), 0.15)
			mrivet(iron, (-o, y, zt + a), (-1, 0, 0), 0.15)

	# THE LEAN-TO along the right wall: straw on a flatter pitch, tucked under the hall's eave, on three posts with knee
	# braces both ways and a fence of two rails along its open side (the module's era-1 lean-to: z 4.4 to 18.2, 7.6 out,
	# 7.6 high at the wall)
	z0, z1, lean_out, lean_hi, slope = 4.4, 18.2, 7.6, 7.6, 0.42
	run = lean_out + 0.5
	straw_lean(th, -hw - run, lean_hi - slope * run, -hw - 0.4, lean_hi - slope * 0.4, z0 - 0.5, z1 + 0.5)
	px = -(hw + lean_out - 0.3)
	beam_y = lean_hi - slope * (lean_out - 0.3) - 0.8 * math.hypot(1, slope) - 0.3
	mbox(timber, -hw - 0.35, -hw, lean_hi - 1.45, lean_hi - 0.9, z0 - 0.3, z1 + 0.3, 0.05)
	bx = 0.42  # (the beam, a main timber, stands wider and prouder than the posts under it: 0.26 half width)
	mbox(timber, px - bx, px + bx, beam_y - 0.3, beam_y + 0.3, z0 - 0.3, z1 + 0.3, 0.05)
	zc = (z0 + z1) / 2
	for y in (FLOOR + 0.8, FLOOR + 1.6):
		mbox(timber, px - 0.13, px + 0.13, y - 0.18, y + 0.18, z0 + 0.3, z1 - 0.3, 0.04)
	for z in (z0 + 0.3, zc, z1 - 0.3):
		mbox(stone, px - 0.55, px + 0.55, FLOOR - 0.4, FLOOR + 0.3, z - 0.55, z + 0.55, 0.08)
		mbox(timber, px - 0.26, px + 0.26, FLOOR + 0.3, beam_y - 0.3, z - 0.26, z + 0.26, 0.07)
		# rivets on the open side: the beam on the post, the fence's rails through it (the upper one where the braces'
		# feet meet the post too), each brace's head
		mrivet(iron, (px - bx + 0.02, beam_y, z), (-1, 0, 0))
		for y in (FLOOR + 0.8, FLOOR + 1.6):
			mrivet(iron, (px - 0.24, y, z), (-1, 0, 0), 0.14)
		for dz in ((-1.4, 1.4) if z == zc else (1.4,) if z < zc else (-1.4,)):
			mbar(timber, (px, beam_y - 1.5, z), (px, beam_y - 0.2, z + dz), 0.22, 0.26)
			mrivet(iron, (px - bx + 0.02, beam_y - 0.1, z + dz * 0.92), (-1, 0, 0), 0.14)
		mbar(timber, (px - 0.3, beam_y + 0.25, z), (-hw, lean_hi - 1.15, z), 0.35, 0.4)

	return [("GranaryBody1_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v]


def granary_silo1():
	# The hamlet's silo, whole (the module stands it at its foot and stretches it to each silo's height), as the sheet
	# draws it: 5.3 across on a stone ring of two courses as high as the hall's foot, staves light and dark to the
	# drum's top at 14.4, six riveted iron hoops over four upright straps, a timber rim. The straw cap is the
	# owner's (ThatchCap_Silo).
	sr, ring_h, top = 2.65, 1.75, 14.4
	out = new()
	st, pl, tm, ir = out["Stone"], out["Planks"], out["Timber"], out["Iron"]
	for c in range(2):
		for k in range(12):
			a = G.TAU * (k + 0.5 * c) / 12
			R = sr + 0.08
			G.cbox(st, (R * math.cos(a), R * math.sin(a), ring_h * (c + 0.5) / 2),
				(0.5, 2 * math.pi * R / 12 - 0.08, ring_h / 2 - 0.05), 0.1, a)
	n = 24
	for k in range(n):
		a = G.TAU * (k + 0.5) / n
		G.cbox(pl if k % 2 else tm, ((sr - 0.13) * math.cos(a), (sr - 0.13) * math.sin(a), (ring_h + top) / 2),
			(0.26, 2 * math.pi * sr / n - 0.03, top - ring_h), 0.06, a)
	G.lathe(tm, [(sr - 0.22, ring_h), (sr - 0.22, top), (0.0, top)], 16)
	# as the sheet draws it (the owner, 2026-11-18: "còn cái sọc thẳng đứng ở silo đâu?", "chỗ giao nhau giữa cái sọc
	# thẳng đứng và đai hoop còn có cái đinh tán nữa"): six hoops, four upright straps UNDER them (one seen a little off
	# the middle of each side), a rivet every 30 degrees round each hoop and a bigger one where a strap crosses it; the
	# rivets their own mesh (`GranarySilo1_Rivet`), so the game paints them bright as the sheet's silver heads
	hoops = [ring_h + 0.6 + (top - ring_h - 0.95) * k / 5 for k in range(6)]
	off = G.TAU / 24
	rv = M()
	for k in range(4):
		a = off + G.TAU * k / 4
		G.cbox(ir, ((sr + 0.04) * math.cos(a), (sr + 0.04) * math.sin(a), (ring_h + top) / 2),
			(0.12, 0.3, top - ring_h - 0.2), 0.03, a)
	for y in hoops:
		G.lathe(ir, [(sr - 0.04, y - 0.2), (sr + 0.12, y - 0.16), (sr + 0.12, y + 0.16), (sr - 0.04, y + 0.2)], 32)
		for k in range(12):
			a = off + G.TAU * k / 12
			G.stud(rv, ((sr + 0.11) * math.cos(a), (sr + 0.11) * math.sin(a), y), (math.cos(a), math.sin(a), 0),
				0.3 if k % 3 == 0 else 0.2)
	G.lathe(tm, [(sr - 0.3, top), (sr + 0.14, top), (sr + 0.14, top + 0.28), (sr - 0.3, top + 0.28)], 24, loop=True)
	return [("GranarySilo1_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v] + [
		("GranarySilo1_Rivet", rv, (0, 0, 0), "Iron", 35)]


# ---------------------------------------------------------------- the Granary's eras 2 to 5, one builder
#
# Eras 2-5 share one plan (a hall with a great arched door, a wing on the left, a lean-to on the right, a clock tower
# over the ridge), so one function builds them from a copy of the module's LOOKS. A slot is a colour FIELD of the
# module's Look (wall, lower, beam ...): the game paints `GranaryBody<era>_<Slot>` with that field's colour, which
# also gives it the era's material. Two fields of one colour at an era share one mesh, under the first one's name.

FIELDS = ("Stone", "Wall", "Lower", "Beam", "Board", "Surround", "Frame", "Roof", "Door", "Band", "Glass", "TowerWall",
	"TowerCap", "Gold")
SQ2 = math.sqrt(2)


def rgb(r, g, b):
	return (round(r / 255, 4), round(g / 255, 4), round(b / 255, 4))


IRON = rgb(58, 60, 68)
LOOK = {  # (eras 2 to 4 have their own builders since 2026-11-18, `granary2` to `granary4`; their PAINT stays here)
	5: dict(hw=12, d=18, wall_h=12.8, rise=6.5, over=1, dw=10, dh=8.6, lower_h=None, jet=0.0, glass=False, floors=(),
		rows=((4.6, 1.6, 2.4, 1), (11.15, 1.5, 1.5, 0)), timber=False, wing=(9, 10, 7.6, 2.6), tower=8.5, spire=0, cap="dome"),
}
PAINT = {
	2: dict(Stone=rgb(170, 160, 150), Wall=rgb(242, 226, 196), Lower=rgb(242, 226, 196), Beam=rgb(70, 140, 104),
		Board=rgb(52, 112, 84), Surround=rgb(184, 72, 56), Frame=rgb(62, 128, 94), Roof=rgb(198, 70, 58),
		Door=rgb(172, 104, 48), Band=IRON, Glass=rgb(255, 222, 140), TowerWall=rgb(242, 226, 196), TowerCap=rgb(52, 150, 150),
		Gold=rgb(236, 190, 70)),
	3: dict(Stone=rgb(150, 134, 124), Wall=rgb(236, 216, 198), Lower=rgb(190, 172, 160), Beam=rgb(140, 82, 42),
		Board=rgb(140, 82, 42), Surround=rgb(222, 208, 196), Frame=rgb(140, 82, 42), Roof=rgb(198, 70, 58),
		Door=rgb(104, 66, 44), Band=IRON, Glass=rgb(255, 222, 140), TowerWall=rgb(198, 180, 166), TowerCap=rgb(198, 70, 58),
		Gold=rgb(236, 190, 70)),
	4: dict(Stone=rgb(150, 146, 140), Wall=rgb(126, 226, 208), Lower=rgb(198, 112, 74), Beam=rgb(66, 72, 80),
		Board=rgb(66, 72, 80), Surround=rgb(66, 72, 80), Frame=rgb(66, 72, 80), Roof=rgb(66, 108, 186), Door=rgb(150, 94, 54),
		Band=rgb(38, 40, 46), Glass=rgb(255, 212, 120), TowerWall=rgb(100, 210, 192), TowerCap=rgb(100, 210, 192),
		Gold=rgb(224, 170, 70)),  # (Band: the rivet heads, dark iron as the village's standard; the frame's iron is Beam)
	5: dict(Stone=rgb(214, 208, 196), Wall=rgb(250, 249, 245), Lower=rgb(250, 249, 245), Beam=rgb(228, 222, 210),
		Board=rgb(236, 192, 76), Surround=rgb(236, 192, 76), Frame=rgb(236, 192, 76), Roof=rgb(44, 84, 170),
		Door=rgb(52, 90, 166), Band=rgb(236, 192, 76), Glass=rgb(255, 214, 120), TowerWall=rgb(250, 249, 245),
		TowerCap=rgb(44, 84, 170), Gold=rgb(236, 192, 76)),
}


def rnd(x):
	# Luau's math.round (Python's rounds a half to the even number)
	return math.floor(x + 0.5)


def bay_centres(length):
	# the module's bayCentres: the middles of a wall's bays, between the posts of `timbers`
	n = max(1, rnd(length / 3.2))
	step = (length - 0.4) / n
	return [-length / 2 + 0.2 + (i + 0.5) * step for i in range(n)]


def faces(hw, d, off):
	# a hall's four walls, front, back, left and right, standing `off` out
	return (Face(0, 0, off), Face(math.pi, 0, -d - off), Face(-math.pi / 2, hw + off, -d / 2),
		Face(math.pi / 2, -hw - off, -d / 2))


def timbers(m, u0, u1, v0, v1, braces=True, ends=False, gap=None, rivets=False):
	# The module's b.timber on a face: a rail at the foot and the top, a post about every 3.2 (`ends`: only the two
	# end ones), a brace in each end bay. `gap` (u0, u1) leaves a door's place free of the foot rail and of posts.
	length, n0, n1 = u1 - u0, -0.06, 0.24
	if gap:
		lbox(m, u0, gap[0], v0, v0 + 0.4, n0, n1, 0.05)
		lbox(m, gap[1], u1, v0, v0 + 0.4, n0, n1, 0.05)
	else:
		lbox(m, u0, u1, v0, v0 + 0.4, n0, n1, 0.05)
	lbox(m, u0, u1, v1 - 0.4, v1, n0, n1, 0.05)
	bays = max(1, rnd(length / 3.2))
	step = (length - 0.4) / bays
	for i in (0, bays) if ends else range(bays + 1):
		u = u0 + 0.2 + i * step
		if gap and gap[0] - 0.2 < u < gap[1] + 0.2:
			continue
		lbox(m, u - 0.2, u + 0.2, v0 + 0.4, v1 - 0.4, n0, n1 - 0.02, 0.05)
		if rivets:
			for v in (v0 + 0.2, v1 - 0.2):
				G.stud(m, (u, n1, v), (0, 1, 0), 0.1)
	if braces and not ends and bays >= 2 and v1 - v0 >= 3:
		G.bar(m, (u0 + 0.4, 0.06, v0 + 0.4), (u0 + step, 0.06, v1 - 0.4), 0.2, 0.32)
		G.bar(m, (u1 - 0.4, 0.06, v0 + 0.4), (u1 - step, 0.06, v1 - 0.4), 0.2, 0.32)


def tiled(m, axis, eave, top, e0, e1, rows, thick, lip=0.13, a_from=0.0, cut=None, cut0=None):
	# One slope of tiles from `eave` up to `top`: (x, y) of the module with the ridge along z (`axis` "z"), or (z, y)
	# with the ridge along x ("x"); e0..e1 along the ridge. A slab `thick` deep, its top on the roof's line as the
	# module's is, under `rows` courses that each stand `lip` proud at their foot. `a_from` starts it that far up the
	# slope (the courses stay where a whole slope's are); `cut` (the slope's own x or z -> e1) ends it on a slanting
	# line, a valley against another roof; `cut0` (-> e0) starts it on one, a hip.
	(ep, ey), (tp, ty) = eave, top
	run = math.hypot(tp - ep, ty - ey)
	dp, dy = (tp - ep) / run, (ty - ey) / run
	np, ny = (-dy, dp) if dp > 0 else (dy, -dp)  # the slope's normal, the one that points up

	def at(a, nn, e):
		p, y = ep + dp * a + np * nn, ey + dy * a + ny * nn
		return (p, -e, y) if axis == "z" else (e, -p, y)

	def far(a, d=0.0):
		return (max(e0 + 0.01, cut(ep + dp * a)) if cut else e1) + d

	def near(a, d=0.0):
		return (min(e1 - 0.01, cut0(ep + dp * a)) if cut0 else e0) - d

	G.sweep(m, [[at(a_from, -thick, near(a_from)), at(a_from, 0, near(a_from)), at(run, 0, near(run)),
		at(run, -thick, near(run))],
		[at(a_from, -thick, far(a_from)), at(a_from, 0, far(a_from)), at(run, 0, far(run)), at(run, -thick, far(run))]])
	for k in range(rows):
		a0, a1 = run * k / rows - (0.15 if k == 0 else 0.0), run * (k + 1) / rows + 0.03
		if a1 <= a_from:
			continue
		a0 = max(a0, a_from)
		foot = -thick if k == 0 else 0.0  # (the eave's course is as thick as the roof)
		G.sweep(m, [[at(a0, foot, near(a0, 0.05)), at(a0, lip, near(a0, 0.05)), at(a1, 0.015, near(a1, 0.05)),
			at(a1, -0.02, near(a1, 0.05))],
			[at(a0, foot, far(a0, 0.05)), at(a0, lip, far(a0, 0.05)), at(a1, 0.015, far(a1, 0.05)),
				at(a1, -0.02, far(a1, 0.05))]])


def girdle(out, mk, F, slot, x, z, v0, v1, proud, ch=0.04):
	# a band round the four walls `F` of a hall (`x`, `z`: half its width and half its depth, to the walls' faces)
	for i, face in enumerate(F):
		e = x + proud if i < 2 else z
		t = mk()
		lbox(t[slot], -e, e, v0, v1, 0, proud, ch)
		face.put(out, t)


def granary(era):
	L = LOOK[era]
	hw, d, wall_h, rise, over, dw, jet = L["hw"], L["d"], L["wall_h"], L["rise"], L["over"], L["dw"], L["jet"]
	glass, timber = L["glass"], L["timber"]
	lower_top = L["lower_h"] or wall_h
	half = hw + jet
	pitch, ridge = rise / half, wall_h + rise
	door_top = BASE + L["dh"]
	R = dw * 0.36  # the arch's rise: a low half ellipse, cut straight three times a side in the module's wall
	spring = door_top - R
	inner = dw / 2 + 0.9
	w_out, w_len, w_h, w_rise = L["wing"]
	wz0, wz1 = 1.6, 1.6 + w_len
	wzc, x1 = (wz0 + wz1) / 2, hw + w_out
	hole_top = w_h - 0.8  # the way through the left wall into the wing
	lean_hi = min(wall_h - 0.6, 8.2)

	paint = PAINT[era]
	alias, first = {}, {}
	for k in FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in FIELDS}

	def win(t, u, y, w, h, rd):
		if rd:
			window(t, u, y + w / 4, w, h + w / 2, w / 2, 0.24, "Frame", "Glass")
		else:
			window(t, u, y, w, h, 0.3, 0.24, "Frame", "Glass")

	def arch(k):
		return (dw / 2 * math.cos(math.radians(k * 30)), spring + R * math.sin(math.radians(k * 30)))

	out = mk()
	F0, F1 = faces(hw, d, 0.0), faces(hw, d, jet)
	stone, board, beam, roof = out["Stone"], out["Board"], out["Beam"], out["Roof"]
	wf, wb, wo = Face(0, 0, -wz0), Face(math.pi, 0, -wz1), Face(-math.pi / 2, x1, -wzc)  # the wing's three walls

	# the stone foot of the hall and of the wing: two courses of blocks round a core
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)
	mbox(stone, hw, x1 + 0.2, 0, BASE - 0.02, wz0 - 0.2, wz1 + 0.2)
	for face, u0, u1 in ((F0[0], -hw - 0.3, hw + 0.3), (F0[1], -hw - 0.3, hw + 0.3), (F0[2], -d / 2 + 0.35, d / 2 - 0.35),
		(F0[3], -d / 2 + 0.35, d / 2 - 0.35), (wf, hw + 0.3, x1 + 0.3), (wb, -x1 - 0.3, -hw - 0.3),
		(wo, -w_len / 2 + 0.35, w_len / 2 - 0.35)):
		t = mk()
		courses(t["Stone"], u0, u1, 0, BASE, -0.35, 0.3, 2)
		face.put(out, t)

	# the dock before the door and its step (the capital's leaves open into the hall: a shallower dock)
	leaf_w = dw / 2 - 0.06
	dock_d, dock_hw = (3.6 if era == 5 else leaf_w + 0.6), dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = mk()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = mk()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	sw = dock_hw - 0.5
	for i in range(3):
		mbox(stone, -sw + i * sw * 2 / 3, -sw + (i + 1) * sw * 2 / 3, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	# THE WALLS, a storey at a time (the glasshouse's stay the game's own glass and brick: only its frame is modelled)
	storeys = [(BASE, lower_top, "Lower", 0.0, F0)]
	if L["lower_h"]:
		storeys.append((lower_top, wall_h, "Wall", jet, F1))
	if not glass:
		for y0, y1, slot, off, F in storeys:
			X, e = hw + off, d / 2 + off - T
			t = mk()
			wall(t[slot], -X, X, y0, y1, [(-dw / 2, dw / 2, BASE, door_top)])
			if y0 <= spring and y1 >= door_top:
				# (the corners over the arch, cut as the module's wall is: the ring below hides the cuts)
				for s in (-1, 1):
					G.prism(t[slot], [(s * x, y) for x, y in (arch(0), (dw / 2, door_top), arch(3), arch(2), arch(1))], -T, 0)
			F[0].put(out, t)
			t = mk()
			wall(t[slot], -X, X, y0, y1)
			F[1].put(out, t)
			t = mk()
			wall(t[slot], -e, e, y0, y1, [(wz0 + T - d / 2, wz1 - T - d / 2, BASE, hole_top)] if y0 < hole_top else [])
			F[2].put(out, t)
			t = mk()
			wall(t[slot], -e, e, y0, y1)
			F[3].put(out, t)
			# the wing's walls
			if y0 < w_h:
				for face, u0, u1 in ((wf, hw, x1), (wb, -x1, -hw), (wo, -w_len / 2 + T, w_len / 2 - T)):
					t = mk()
					wall(t[slot], u0, u1, y0, min(y1, w_h))
					face.put(out, t)

	# THE ROOF: courses of tiles, a roll along the ridge, barge boards at the gables
	t_roof = min(0.6, max(0.25, half * 2 * 0.035))  # (the module's slab)
	drop = t_roof * math.sqrt(1 + pitch * pitch)
	eave_x = half + over
	eave_y = ridge - pitch * eave_x
	rz0, rz1 = -jet - over, d + jet + over
	for s in (-1, 1):
		tiled(roof, "z", (s * eave_x, eave_y), (0, ridge), rz0, rz1, max(4, rnd(math.hypot(eave_x, ridge - eave_y) / 1.15)),
			t_roof)
		for z in (rz0 - 0.12, rz1 + 0.12):
			mbar(board, (s * (eave_x + 0.1), eave_y - pitch * 0.1 - drop / 2, z), (0, ridge - drop / 2, z), 0.3, t_roof + 0.35)
	roll(roof, (0, -rz0 + 0.25, ridge + 0.1), (0, -rz1 - 0.25, ridge + 0.1), 0.4)

	# THE GABLES, front and back: the wall's triangle under the roof, a tie beam, king post and struts, a round window
	for face in F1[:2]:
		t = mk()
		if not glass:
			G.prism(t["Wall"], [(-half + drop / pitch, wall_h), (half - drop / pitch, wall_h), (0, ridge - drop)], -T, 0)
		lbox(t["Board"], -half + 0.4, half - 0.4, wall_h - 0.25, wall_h + 0.25, -0.05, 0.3, 0.06)
		# (eras 2 and 3: an arched window in the gable, as both sheets draw it, 2026-11-18; it was a round one. The king
		# post stops under its sill and goes on over its head, the struts end beside its frame; the module's
		# b.window(gf(0, gableY - 0.3), w, 1.4, ..., { arch = true }) is the same window)
		gw, gy = 2.6 + 0.2 * era, wall_h + rise * 0.36 - 0.3
		arched = era in (2, 3)
		if timber:
			posts = [(wall_h + 0.25, ridge - drop - 0.2)]
			if arched:
				posts = [(wall_h + 0.25, gy - 0.7 - 0.26), (gy + 0.7 + gw / 2 + 0.24, ridge - drop - 0.2)]
			for v0, v1 in posts:
				lbox(t["Beam"], -0.2, 0.2, v0, v1, -0.05, 0.25, 0.05)
			for s in (-1, 1):
				foot, head = (s * half * 0.62, 0.1, wall_h + 0.2), (0, 0.1, wall_h + rise * 0.55)
				if arched:
					k = 1 - (gw / 2 + 0.4) / (half * 0.62)
					head = (s * (gw / 2 + 0.4), 0.1, foot[2] + k * (head[2] - foot[2]))
				G.bar(t["Beam"], foot, head, 0.3, 0.36)
		if arched:
			win(t, 0, gy, gw, 1.4, True)
		face.put(out, t)

	# THE FRAME: bands of timber (steel on the glasshouse) at the module's floors, their posts where b.timber's stand
	if timber:
		fl = L["floors"]
		for i in range(len(fl) - 1):
			y0, y1 = fl[i], fl[i + 1]
			off = jet if y0 >= lower_top else 0.0
			F = F1 if off else F0
			X, e = hw + off, d / 2 + off
			cut = 0.45 if i == len(fl) - 2 else 0.0  # (under the eaves the side walls' top rail stops short)
			t = mk()
			timbers(t["Beam"], wz1 - d / 2 if y0 < hole_top else -e, e, y0, y1 - cut, rivets=glass)
			F[2].put(out, t)
			t = mk()
			timbers(t["Beam"], -e, e, y0, y1 - cut, rivets=glass)
			F[3].put(out, t)
			t = mk()
			timbers(t["Beam"], -X, X, y0, y1, gap=(-1.5, 1.5) if y0 < BASE + 4 else None, rivets=glass)
			F[1].put(out, t)
			t = mk()
			if y0 >= door_top:
				timbers(t["Beam"], -X, X, y0, y1, rivets=glass)
			else:
				timbers(t["Beam"], -X, -inner, y0, y1, ends=True, rivets=glass)
				timbers(t["Beam"], inner, X, y0, y1, ends=True, rivets=glass)
			F[0].put(out, t)
	else:
		# marble: pilasters with golden heads between the bays, a band under the roof
		def pilaster(t, u):
			lbox(t["Beam"], u - 0.45, u + 0.45, BASE, wall_h, -0.05, 0.3, 0.06)
			lbox(t["Beam"], u - 0.6, u + 0.6, BASE, BASE + 0.5, -0.05, 0.4, 0.07)
			lbox(t["Gold"], u - 0.65, u + 0.65, wall_h - 0.5, wall_h, -0.05, 0.46, 0.07)

		n = rnd(d / 3.2)
		tl, tr = mk(), mk()
		for i in range(n + 1):
			z = 0.45 + i * (d - 0.9) / n
			if not wz0 < z < wz1:
				pilaster(tl, z - d / 2)
			pilaster(tr, d / 2 - z)
		F0[2].put(out, tl)
		F0[3].put(out, tr)
		t = mk()
		for x in (-hw + 0.45, -inner, inner, hw - 0.45):
			pilaster(t, x)
		F0[0].put(out, t)
		t = mk()
		for x in (-hw + 0.45, hw - 0.45):
			pilaster(t, x)
		F0[1].put(out, t)
		girdle(out, mk, F0, "Beam", hw, d / 2, wall_h - 0.7, wall_h, 0.25, 0.05)
		girdle(out, mk, F0, "Gold", hw, d / 2, wall_h - 0.85, wall_h - 0.65, 0.35, 0.03)

	if L["lower_h"] and jet > 0:
		# the town's hall: its plaster storey stands out on a beam over corbels, quoins up the stone corners
		girdle(out, mk, F1, "Beam", hw + jet, d / 2 + jet, lower_top - 0.25, lower_top + 0.25, 0.18, 0.05)
		for i, face in enumerate(F0):
			e = hw if i < 2 else d / 2
			n = rnd(2 * e / 1.7)
			t = mk()
			for k in range(n + 1):
				u = -e + 0.5 + k * (2 * e - 1) / n
				if (i == 0 and abs(u) < dw / 2 + 1.5) or (i == 2 and wz0 - 0.6 < u + d / 2 < wz1 + 0.6):
					continue
				G.sweep(t["Beam"], [[(uu, 0.0, lower_top - 0.95), (uu, 0.5, lower_top - 0.3), (uu, 0.5, lower_top - 0.24),
					(uu, 0.0, lower_top - 0.24)] for uu in (u - 0.17, u + 0.17)])
			face.put(out, t)
		for s in (-1, 1):
			for back in (False, True):
				for i in range(5):
					wide, y = (1.3 if i % 2 == 0 else 0.9), BASE + 0.7 + i * 1.5
					z0, z1 = (d + 0.12 - wide, d + 0.12) if back else (-0.12, wide - 0.12)
					mbox(out["Surround"], s * (hw + 0.12 - wide), s * (hw + 0.12), y - 0.45, y + 0.45, z0, z1, 0.07)
	if glass:
		# the glasshouse: a stone cap along the brick foot and on the corner piers (the piers stay the game's brick)
		girdle(out, mk, F0, "Stone", hw, d / 2, lower_top - 0.15, lower_top + 0.15, 0.2)
		for s in (-1, 1):
			mbox(stone, s * (hw - 0.5) - 0.85, s * (hw - 0.5) + 0.85, spring, spring + 0.35, -0.35, 1.35, 0.06)

	# THE GREAT DOOR: jambs, imposts, the arch's ring, the two leaves swung open past square
	jw = 1.3 if glass else 1.1 if era == 3 else 0.55
	t = mk()
	jamb = t["Lower" if glass else "Surround"]
	for s in (-1, 1):
		a, b = sorted((s * (dw / 2 - 0.08), s * (dw / 2 + jw)))
		if era in (3, 4):
			courses(jamb, a, b, BASE, spring - 0.18, -0.7, 0.4, rnd((spring - BASE) / 0.85), jw + 1, 0.06)
		else:
			lbox(jamb, a, b, BASE, spring - 0.18, -0.7, 0.4, 0.06)
		a, b = sorted((s * (dw / 2 - 0.22), s * (dw / 2 + jw + 0.2)))
		lbox(t["Surround"], a, b, spring - 0.18, spring + 0.18, -0.8, 0.5, 0.05)

	def ring_at(k, n):
		a = math.pi * k / n
		c, sn = math.cos(a), math.sin(a)
		xi, zi, xo, zo = (dw / 2 - 0.24) * c, spring + (R - 0.24) * sn, (dw / 2 + 0.55) * c, spring + (R + 0.55) * sn
		return [(xi, -0.7, zi), (xo, -0.7, zo), (xo, 0.4, zo), (xi, 0.4, zi)]

	if era == 3:
		for k in range(13):  # stone voussoirs, a joint between each
			G.sweep(t["Surround"], [ring_at(k + 0.035, 13), ring_at(k + 0.965, 13)])
	else:
		G.sweep(t["Surround"], [ring_at(k, 18) for k in range(19)])
	F0[0].put(out, t)

	leaf_h = spring - BASE
	planks = max(4, rnd(leaf_w / 0.8))

	def leaf_top(x):
		# a leaf's top follows the arch: low at its hinge, high where the two meet
		q = (dw / 2 - x) / (dw / 2 - 0.32)
		return spring + (R - 0.32) * math.sqrt(max(0.0, 1 - q * q))

	for s in (-1, 1):
		t = mk()
		for k in range(planks):
			xa, xb = leaf_w * k / planks + 0.015, leaf_w * (k + 1) / planks - 0.015
			G.prism(t["Door"], [(xa, BASE + 0.04), (xb, BASE + 0.04), (xb, leaf_top(xb)), (xa, leaf_top(xa))], -0.13, 0.13)
		lo, hi = BASE + leaf_h * 0.22, BASE + leaf_h * 0.78
		for v in (lo, hi):
			lbox(t["Band"], 0.05, leaf_w - 0.2, v - 0.12, v + 0.12, -0.2, 0.2, 0.03)
		G.bar(t["Band"], (0.3, 0, lo + 0.2), (leaf_w - 0.35, 0, hi - 0.2), 0.36, 0.3)
		for n in (-0.2, 0.2):
			ring(t["Band"], (leaf_w - 0.55, n, BASE + leaf_h * 0.5))
		if era == 5:
			Face(-math.radians(90 - s * 10), s * dw / 2, -T - 0.2).put(out, t)
		else:
			Face(math.radians(90 - s * 10), s * dw / 2, 0.2).put(out, t)

	# THE WINDOWS, where the module's stand (between the posts); the back has its own, clear of its small door
	for y, w, h, rd in L["rows"]:
		up = L["lower_h"] is not None and y > lower_top
		off, F = (jet, F1) if up else (0.0, F0)
		X = hw + off
		t = mk()
		if y - h / 2 > door_top + 0.3:
			for c in bay_centres(X * 2)[1:-1]:
				if abs(c) > 2.3:
					win(t, c, y, w, h, rd)
		else:
			for s in (-1, 1):
				win(t, s * (inner + (X - inner) / 2 + 0.25), y, w, h, rd)
		F[0].put(out, t)
		t = mk()
		for c in bay_centres(X * 2)[1:-1]:
			if abs(c) > 2.3 or y - h / 2 > BASE + 4.6:
				win(t, c, y, w, h, rd)
		F[1].put(out, t)
		if not glass:
			cs = bay_centres(d + off * 2)
			tl, tr = mk(), mk()
			for c in cs[1:-1] if timber else cs:
				z = d / 2 + c
				if not (wz0 - 1 < z < wz1 + 1 and y - h / 2 < w_h + w_rise + 0.3):
					win(tl, c, y, w, h, rd)
				if y - h / 2 > lean_hi + 0.4 or z > 10.2 + 1.4:
					win(tr, -c, y, w, h, rd)
			F[2].put(out, tl)
			F[3].put(out, tr)

	# THE BACK: a small plank door on two stone steps (shut; it lies on the wall, which is not cut)
	t = mk()
	door_h = 3.7
	for s in (-1, 1):
		lbox(t["Beam"], s * 0.95, s * 1.25, BASE, BASE + door_h, 0, 0.26, 0.05)
	lbox(t["Beam"], -1.45, 1.45, BASE + door_h, BASE + door_h + 0.35, 0, 0.3, 0.05)
	for k in range(4):
		lbox(t["Door"], -0.95 + k * 0.475 + 0.012, -0.475 + k * 0.475 - 0.012, BASE + 0.03, BASE + door_h, 0, 0.1)
	for v in (BASE + 0.7, BASE + door_h - 0.7):
		lbox(t["Band"], -0.9, 0.55, v - 0.1, v + 0.1, 0.08, 0.15, 0.02)
	G.bar(t["Beam"], (-0.8, 0.14, BASE + 0.95), (0.8, 0.14, BASE + door_h - 0.95), 0.1, 0.22)
	ring(t["Band"], (0.62, 0.17, BASE + door_h / 2), 0.2, 0.045)
	lbox(t["Stone"], -1.7, 1.7, 0, 0.8, 0.3, 1.5, 0.08)
	lbox(t["Stone"], -1.4, 1.4, 0.8, BASE - 0.06, 0.3, 0.95, 0.07)
	F0[1].put(out, t)

	# THE CLOCK TOWER on tie beams across the hall; the clock, the gallery, the domes and the flag stay the game's
	tw, zt = L["tower"], d * 0.55
	dial = tw * 0.34
	clock_y = ridge + 0.6 + dial
	shaft_top, foot, tie_y = clock_y + dial + 1, ridge - pitch * tw / 2 - 0.8, wall_h - 0.9
	if not glass:
		mbox(out["TowerWall"], -tw / 2, tw / 2, foot, shaft_top, zt - tw / 2, zt + tw / 2)
	for sx in (-1, 1):
		for sz in (-1, 1):
			mbox(board, sx * (tw / 2 - 0.35), sx * (tw / 2 + 0.15), foot, shaft_top, zt + sz * (tw / 2 - 0.35),
				zt + sz * (tw / 2 + 0.15), 0.06)
			mbox(board, sx * (tw / 2 - 0.6), sx * tw / 2, tie_y, foot + 0.3, zt + sz * (tw / 2 - 0.6), zt + sz * tw / 2, 0.05)
	for sz in (-1, 1):
		z = zt + sz * (tw / 2 - 0.3)
		mbox(board, -hw + T - 0.05, hw - T + 0.05, tie_y - 0.3, tie_y + 0.3, z - 0.3, z + 0.3, 0.06)
	string_y, top = clock_y - dial - 0.65, shaft_top + 0.5
	for grow, y0, y1, ch in ((0.25, string_y - 0.18, string_y + 0.18, 0.06), (0.5, shaft_top, top, 0.1)):
		mbox(board, -tw / 2 - grow, tw / 2 + grow, y0, y1, zt - tw / 2 - grow, zt + tw / 2 + grow, ch)
	if L["cap"] == "pyramid":
		mbox(board, -tw / 2 - 0.85, tw / 2 + 0.85, top, top + 0.3, zt - tw / 2 - 0.85, zt + tw / 2 + 0.85, 0.08)
		# its cap: a pyramid of tile courses, each over the one below
		hb, y0, n, prof = (tw + 1.5) / 2, top + 0.3, 7, []
		for k in range(n):
			prof += [((hb * (1 - k / n) + 0.2) * SQ2, y0 + L["spire"] * k / n),
				((hb * (1 - (k + 1) / n) + 0.04) * SQ2, y0 + L["spire"] * (k + 1) / n)]
		prof.append((0.0, y0 + L["spire"] + 0.12))
		G.lat(out["TowerCap"], prof, 4, 0, -zt, cap_bottom=True, phase=math.pi / 4)

	# THE WING on the left, under a roof of its own that runs into the hall's
	if glass:
		# the glasshouse wing: steel ribs, a ridge, a sill and a fan over the game's glass barrel vault
		a = w_out / 2
		xm = hw + a
		for z in (wz0 - 0.25, wzc, wz1 + 0.25):
			t = mk()
			G.arch_band(t["Beam"], xm, w_h, a + 0.05, a + 0.6, -0.18, 0.18, 0, math.pi, 12, w_rise / (a + 0.3))
			Face(0, 0, -z).put(out, t)
		for k in range(1, 6):
			mbar(beam, (xm, w_h + 0.1, wz0 - 0.1), (xm + (a + 0.3) * math.cos(math.pi * k / 6),
				w_h + w_rise * math.sin(math.pi * k / 6), wz0 - 0.1), 0.2, 0.2)
		mbox(beam, xm - 0.2, xm + 0.2, w_h + w_rise - 0.05, w_h + w_rise + 0.25, wz0 - 0.4, wz1 + 0.4, 0.04)
		mbox(beam, xm - a - 0.3, xm + a + 0.3, w_h - 0.18, w_h + 0.18, wz0 - 0.35, wz0 + 0.15, 0.04)
		for z0, z1 in ((wz0 - 0.2, wz0 + T + 0.2), (wz1 - T - 0.2, wz1 + 0.2)):
			mbox(stone, hw - 0.1, x1 + 0.1, lower_top - 0.15, lower_top + 0.15, z0, z1, 0.04)
	else:
		wt = min(0.6, max(0.25, w_len * 0.035))
		wp = w_rise / (w_len / 2)
		wdrop = wt * math.sqrt(1 + wp * wp)
		for s in (-1, 1):
			ez, ey = wzc + s * (w_len / 2 + 0.8), w_h - wp * 0.8
			tiled(roof, "x", (ez, ey), (wzc, w_h + w_rise), hw - 0.1, x1 + 0.8,
				max(3, rnd(math.hypot(w_len / 2 + 0.8, w_rise + wp * 0.8) / 1.15)), wt)
			mbar(board, (x1 + 0.92, ey - wdrop / 2, ez), (x1 + 0.92, w_h + w_rise - wdrop / 2, wzc), 0.3, wt + 0.35)
		roll(roof, (hw + 0.2, -wzc, w_h + w_rise + 0.08), (x1 + 1.0, -wzc, w_h + w_rise + 0.08), 0.32)
		# its gable on the outer wall, a round eye in it; a window to the front, two on the outer wall
		y, w, h, rd = L["rows"][0]
		wy, eye = BASE + (w_h - BASE) * 0.55, w_h + w_rise * 0.36
		t = mk()
		G.prism(t["Wall"], [(-w_len / 2 + wdrop / wp, w_h), (w_len / 2 - wdrop / wp, w_h), (0, w_h + w_rise - wdrop)], -T, 0)
		G.arch_band(t["Frame"], 0, eye, 0.55, 0.8, 0.0, 0.3, 0, G.TAU, 16)
		G.prism(t["Glass"], G.arc(0, eye, 0.55, 0, G.TAU, 16)[:-1], 0.0, 0.2)
		framed = timber and era != 3
		# (in a frame the outer wall's windows stand in its end bays: the module's stood on the posts)
		for u in (bay_centres(w_len)[0], bay_centres(w_len)[-1]) if framed else (-0.22 * w_len, 0.22 * w_len):
			win(t, u, wy, w, h, rd)
		if framed:
			timbers(t["Beam"], -w_len / 2, w_len / 2, BASE, w_h, braces=False)
		wo.put(out, t)
		t = mk()
		win(t, hw + w_out / 2, wy, w, h, rd)
		if framed:
			timbers(t["Beam"], hw, x1, BASE, w_h)
		wf.put(out, t)
		if framed:
			t = mk()
			timbers(t["Beam"], -x1, -hw, BASE, w_h)
			wb.put(out, t)
	if glass:
		# (its steel band over the brick foot)
		for face, u0, u1 in ((wf, hw, x1), (wo, -w_len / 2, w_len / 2)):
			t = mk()
			timbers(t["Beam"], u0, u1, lower_top, w_h, braces=False, rivets=True)
			face.put(out, t)
	if era == 5:
		# a golden line round the hall at the wing's eaves (not across the doorway), a golden band round the wing's top
		for i, face in enumerate(F0):
			e = hw + 0.1 if i < 2 else d / 2
			t = mk()
			if i == 0:
				lbox(t["Gold"], -e, -dw / 2 - jw, w_h - 0.45, w_h - 0.15, 0, 0.1)
				lbox(t["Gold"], dw / 2 + jw, e, w_h - 0.45, w_h - 0.15, 0, 0.1)
			else:
				lbox(t["Gold"], -e, e, w_h - 0.45, w_h - 0.15, 0, 0.1)
			face.put(out, t)
		for face, u0, u1 in ((wf, hw, x1 + 0.15), (wb, -x1 - 0.15, -hw), (wo, -w_len / 2 - 0.15, w_len / 2 + 0.15)):
			t = mk()
			lbox(t["Gold"], u0, u1, w_h - 0.5, w_h, 0, 0.15, 0.04)
			face.put(out, t)

	# THE LEAN-TO along the right wall: tiles on a plate and a beam, three posts (round ones on the capital's)
	z0, z1, lean_out = 1.6, 10.2, 6.2
	slope, run = 1.6 / lean_out, lean_out + 0.6
	tiled(roof, "z", (-hw - run, lean_hi - slope * run + 0.18), (-hw, lean_hi + 0.18), z0 - 0.5, z1 + 0.5, 6, 0.35)
	px, beam_y = -(hw + lean_out - 0.3), lean_hi - slope * (lean_out - 0.3) - 0.4
	mbox(board, -hw - 0.3, -hw, lean_hi - 0.5, lean_hi - 0.1, z0 - 0.3, z1 + 0.3, 0.05)
	mbox(board, px - 0.2, px + 0.2, beam_y - 0.2, beam_y + 0.2, z0 - 0.3, z1 + 0.3, 0.05)
	zc = (z0 + z1) / 2
	for z in (z0 + 0.3, zc, z1 - 0.3):
		mbox(stone, px - 0.5, px + 0.5, FLOOR - 0.4, FLOOR + 0.3, z - 0.5, z + 0.5, 0.08)
		if era == 5:
			G.lat(beam, [(0.5, FLOOR + 0.3), (0.5, FLOOR + 0.6), (0.36, FLOOR + 0.78), (0.33, beam_y - 0.68),
				(0.5, beam_y - 0.5), (0.5, beam_y - 0.2)], 10, px, -z)
		else:
			mbox(board, px - 0.25, px + 0.25, FLOOR + 0.3, beam_y - 0.2, z - 0.25, z + 0.25, 0.07)
			mbar(board, (px, beam_y - 1.5, z), (px + 1.3, beam_y + 0.1, z), 0.3, 0.3)
			for dz in ((-1.3, 1.3) if z == zc else (1.3,) if z < zc else (-1.3,)):
				mbar(board, (px, beam_y - 1.5, z), (px, beam_y - 0.1, z + dz), 0.3, 0.3)
		mbar(board, (px - 0.5, beam_y + 0.2 + slope * 0.5, z), (-hw, lean_hi - 0.45, z), 0.3, 0.3)

	G.COL.update(paint)
	return [(f"GranaryBody{era}_{k}", out[k], (0, 0, 0), k, 35) for k in FIELDS if k not in alias and out[k].v]


def granary2():
	# era 2 (LOOKS[2] of Granary.luau), remodelled 2026-11-18 on the owner's marks (thin timbers, the wrong proportions,
	# poor windows), measured on views/granary_views_era2.webp (docs/areas/village-v2/granary-remodel.md): a hall as
	# deep as it is wide under a steep tiled roof with red verges; green posts, red door posts and red X panels; the
	# great door under a thick ring of red brick; a two-storey wing on the left under a cross roof (its own gables to
	# the front, the back and the left, a pent roof over its ground storey); an open porch on six posts along the right
	# wall; the clock tower on tie beams, a railed catwalk from it along the right slope to the silos. The windows are
	# the owner's (Window_Green, hung by the module); lanterns, planters, banners, clock, dormers and silos the game's.
	hw, d, wall_h, rise, over = 10.0, 21.0, 11.2, 10.4, 1.2
	ridge, pitch = wall_h + rise, rise / hw
	dw, door_top = 9.6, BASE + 8.6
	R = dw * 0.36
	spring = door_top - R
	foot, tie, jw = 2.2, (11.0, 11.7), 1.1  # the stone foot outside, the gables' tie beam, the brick ring's legs
	P0, P1 = -0.1, 0.3  # a timber's back and face against the plaster's face (the posts', as they stand)
	# the timbers' faces by rank (landmark-build item 25, the owner 2026-11-19: "trông nó quá phẳng"): the posts stay at
	# P1, so the main timbers (tie beams, wall plates, sills, storey beams) stand at P1 / 0.62 and grow OUT past them,
	# rails next, braces and struts the deepest: no outline moves, no post needs a new joint
	FM = P1 / RANK_FACE["post"]
	FR, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["brace"]
	w_out, w_len, w_h, w_rise = 9.5, 19.0, 16.8, 4.8  # the module's LOOKS[2].wing
	wz0, wz1 = 1.6, 1.6 + w_len
	wzc, x1, wxc = (wz0 + wz1) / 2, hw + w_out, hw + w_out / 2
	t_roof, w_t = 0.6, 0.5
	drop = t_roof * math.sqrt(1 + pitch * pitch)
	wp = w_rise / (w_out / 2)  # the wing's own roof (its ridge front to back over the wing's middle)
	wdrop = w_t * math.sqrt(1 + wp * wp)
	cdrop = w_t * SQ2  # the cross roof (its ridge across, from the hall's ridge to the wing's outer gable, pitch 1)

	paint = PAINT[2]
	alias, first = {}, {}
	for k in FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in FIELDS}

	def post(t, u, v0, v1, w=0.8, slot="Beam"):
		lbox(t[slot], u - w / 2, u + w / 2, v0, v1, P0, P1, 0.06)

	def rail(t, u0, u1, v0, v1, slot="Beam", n1=None):
		# a rail (rank "rail"); a sill or a storey beam passes FM
		lbox(t[slot], u0, u1, v0, v1, P0, FR if n1 is None else n1, 0.06)

	def rivet(t, u, v, n=FM - 0.02, r=0.15):
		# a rivet head (landmark-build 24: few, the gable's framing first, one a spot, on the middle line of the timber
		# that runs on), its foot just in the face of that timber at n (a main timber's unless told); r 0.15 is the
		# Granary era 1's 0.14 to 0.17 in the game (0.33 over HouseScale 2.2)
		G.stud(t["Band"], (u, n, v), (0, 1, 0), r)

	UP, LOW = FB, FB - 0.03  # (a diagonal's face; the one lapped under it at a crossing)

	def strut(t, a, b, cuts, slot="Beam", w=0.45, n1=UP):
		# a diagonal from a to b (u, v), both on the faces it meets, its ends cut on them (`cuts`: no gap in a corner,
		# nothing past it)
		du, dv = b[0] - a[0], b[1] - a[1]
		member(t[slot], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, P0 + 0.01, n1, cuts)

	def xpanel(t, u0, u1, v0, v1, slot="Beam", w=0.45, more=()):
		# an X filling a bay between two posts' inner edges u0..u1 and two rails' faces v0..v1, each diagonal cut on
		# the posts and the rails (and `more`: a rafter over the bay), the second lapped under the first; one rivet on
		# the crossing
		box = (cut_u(u0, 1), cut_u(u1, -1), cut_v(v0, 1), cut_v(v1, -1)) + tuple(more)
		strut(t, (u0, v0), (u1, v1), box, slot, w, UP)
		strut(t, (u0, v1), (u1, v0), box, slot, w, LOW)
		rivet(t, (u0 + u1) / 2, (v0 + v1) / 2, UP - 0.01)

	# THE GABLES' RAFTERS (the owner, 2026-11-19, on this era: "cái thanh xà gỗ chéo nằm bên dưới các mái chéo phải làm
	# giống như của cái nhà bếp mới đúng", "nó phải nằm sát vào bên dưới mái nhà", "kéo dài từ đỉnh nhọn tam giác cho tới
	# hết phần mái"): a main timber each side of every gable, flush under the slab, mitred at the apex, down to the
	# roof's end, as the Kitchen's; every timber under it is cut on its underside. (The struts that stood lower, a strip
	# of plaster between them and the roof, are gone.)
	R_W = 0.75  # (a rafter's width across: the Kitchen's 1.1 at its HouseScale 1.45, in this house's studs)
	W_W, C_W = 0.65, 0.6  # (the wing's gables' and the cross gable's, smaller gables)

	def under_line(apex, p, w=R_W):
		# the rafters' underside on the s side of a gable whose slab's underside passes through `apex` at pitch p
		hv = w / 2 * math.hypot(1, p)
		return lambda s: cut_line((apex[0], apex[1] - 2 * hv), -s * p, -1)

	def rafters(t, apex, p, ends, w=R_W, foot=None):
		# the two rafters: ends[0] / ends[1] how far each runs out from the apex on the -u / +u side, cut plumb there (the
		# roof's end), with `foot` also seated (cut level) on a plate at that height; mitred at the apex, a rivet on it
		au, av = apex
		hv = w / 2 * math.hypot(1, p)
		mid = av - hv
		for i, s in enumerate((-1, 1)):
			run = ends[i]
			cuts = [cut_u(au, s), cut_u(au + s * run, -s)] + ([cut_v(foot, 1)] if foot is not None else [])
			member(t["Beam"], (au - s * 1.0, mid + p * 1.0), (au + s * (run + 1.0), mid - p * (run + 1.0)), w, P0, FM, cuts)
		rivet(t, au, mid)

	def meet(a, b, mid0, p):
		# where the line a -> b (u, v, on the +u side) crosses a rafter's middle line v = mid0 - p * u: a rivet's spot
		du, dv = b[0] - a[0], b[1] - a[1]
		k = (mid0 - p * a[0] - a[1]) / (dv + p * du)
		return a[0] + k * du, a[1] + k * dv

	hall_under = under_line((0, ridge - drop), pitch)
	h_mid = ridge - drop - R_W / 2 * math.hypot(1, pitch)  # (the hall's rafters' middle line at the apex)

	def foot_courses(t, u0, u1):
		courses(t["Stone"], u0, u1, 0, foot, -0.35, 0.3, 2, 1.7)

	def arch(k):
		return (dw / 2 * math.cos(math.radians(k * 30)), spring + R * math.sin(math.radians(k * 30)))

	out = mk()
	F = faces(hw, d, 0.0)  # front, back, left, right
	wf, wb, wo = Face(0, 0, -wz0), Face(math.pi, 0, -wz1), Face(-math.pi / 2, x1, -wzc)  # the wing's three walls
	stone, beam, roof, wood = out["Stone"], out["Beam"], out["Roof"], out["Door"]

	# the core of the foot under the floors of the hall and the wing
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)
	mbox(stone, hw, x1 + 0.2, 0, BASE - 0.02, wz0 - 0.2, wz1 + 0.2)

	# the dock before the door and its step
	leaf_w = dw / 2 - 0.06
	dock_d, dock_hw = leaf_w + 0.6, dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = mk()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = mk()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	sw = dock_hw - 0.5
	for i in range(3):
		mbox(stone, -sw + i * sw * 2 / 3, -sw + (i + 1) * sw * 2 / 3, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	def gable_wall(t, ends=(hw + over, hw + over)):
		# the plaster triangle, the rafters to the roof's end, the tie beam between them cut along their underside (a
		# rivet where each end stops, on the rafter)
		G.prism(t["Wall"], [(-hw + drop / pitch, wall_h), (hw - drop / pitch, wall_h), (0, ridge - drop)], -T, 0)
		rafters(t, (0, ridge - drop), pitch, ends)
		tm = (tie[0] + tie[1]) / 2
		member(t["Beam"], (-hw, tm), (hw, tm), tie[1] - tie[0], P0, FM, [hall_under(-1), hall_under(1)])
		for s in (-1, 1):
			rivet(t, s * (h_mid - tm) / pitch, tm)

	# THE FRONT: red corner and door posts, in each side bay three red rails with a red X under and over the lantern
	# (the module's), a green tie beam; the great door's brick ring on legs down to the ground, a keystone. The gable:
	# the rafters, a stud each side of the owner's window, a king post over it, a brace from each stud's foot up to the
	# rafter. (The corner posts and the upper X stop on the rafter's underside where it comes down past the tie.)
	t = mk()
	wall(t["Wall"], -hw, hw, foot, wall_h, [(-dw / 2, dw / 2, 0, door_top)])
	for s in (-1, 1):
		G.prism(t["Wall"], [(s * x, y) for x, y in (arch(0), (dw / 2, door_top), arch(3), arch(2), arch(1))], -T, 0)
		member(t["Surround"], (s * 9.6, foot), (s * 9.6, tie[0]), 0.8, P0, P1, [hall_under(s)])
		post(t, s * 6.3, foot, tie[0], 0.8, "Surround")
		foot_courses(t, s * (dw / 2 + jw), s * (hw + 0.3))
		u0, u1 = sorted((s * 6.7, s * 9.2))
		for v0, v1 in ((2.2, 2.7), (5.4, 5.9), (8.4, 8.9)):
			rail(t, u0, u1, v0, v1, "Surround", FM if v0 == 2.2 else None)  # (the sill is a main timber)
		xpanel(t, u0, u1, 2.7, 5.4, "Surround")
		xpanel(t, u0, u1, 8.9, tie[0], "Surround", more=(hall_under(s),))
	gable_wall(t)
	# (the owner's item 22: the studs and the king post cut along the rafters' underside, the king post on a head rail
	# over the module's window (12.6 to 16.2), the brace from the stud's foot to the rafter. Rivets, the gable's framing
	# only (item 24): each stud's foot on the tie and its head on the rafter, the brace's head on the rafter, the head
	# rail's end on the stud, the king post's foot on the head rail)
	head = 16.2
	rail(t, -2.5, 2.5, head, head + 0.45)
	for s in (-1, 1):
		member(t["Beam"], (s * 2.9, tie[1]), (s * 2.9, ridge), 0.8, P0, P1, [hall_under(s)])
		a, b = (3.3, tie[1]), (6.65, 13.82)
		strut(t, (s * a[0], a[1]), (s * b[0], b[1]), [cut_v(tie[1], 1), cut_u(s * 3.3, s), hall_under(s)], w=0.42)
		hu, hv_ = meet(a, b, h_mid, pitch)
		rivet(t, s * hu, hv_)  # (the brace's head, on the rafter)
		rivet(t, s * 2.9, (tie[0] + tie[1]) / 2)
		rivet(t, s * 2.9, h_mid - pitch * 2.9)  # (the stud's head, on the rafter)
		rivet(t, s * 2.9, head + 0.22, P1 - 0.02)  # (the head rail's end, on the stud)
	member(t["Beam"], (0, head + 0.45), (0, ridge), 0.8, P0, P1, [hall_under(-1), hall_under(1)])
	rivet(t, 0, head + 0.22, FR - 0.02)
	F[0].put(out, t)

	# the great door's ring of brick: legs of courses, an impost, thirteen voussoirs with a joint between each, a keystone
	t = mk()
	red = t["Surround"]
	for s in (-1, 1):
		a, b = sorted((s * (dw / 2 - 0.08), s * (dw / 2 + jw)))
		courses(red, a, b, 0, spring - 0.18, -0.7, 0.4, rnd((spring - 0.18) / 0.85), jw + 1, 0.06)
		a, b = sorted((s * (dw / 2 - 0.22), s * (dw / 2 + jw + 0.2)))
		lbox(red, a, b, spring - 0.18, spring + 0.18, -0.8, 0.5, 0.05)

	def ring_at(k, n):
		a = math.pi * k / n
		c, sn = math.cos(a), math.sin(a)
		xi, zi, xo, zo = (dw / 2 - 0.24) * c, spring + (R - 0.24) * sn, (dw / 2 + 0.95) * c, spring + (R + 0.95) * sn
		return [(xi, -0.7, zi), (xo, -0.7, zo), (xo, 0.4, zo), (xi, 0.4, zi)]

	for k in range(13):
		G.sweep(red, [ring_at(k + 0.035, 13), ring_at(k + 0.965, 13)])
	lbox(red, -0.55, 0.55, door_top - 0.4, door_top + 1.05, -0.8, 0.55, 0.06)
	F[0].put(out, t)

	# the leaves, swung open past square onto the dock: planks to the arch's line, iron straps, a ring handle
	leaf_h = spring - BASE
	planks = max(4, rnd(leaf_w / 0.8))

	def leaf_top(x):
		q = (dw / 2 - x) / (dw / 2 - 0.32)
		return spring + (R - 0.32) * math.sqrt(max(0.0, 1 - q * q))

	for s in (-1, 1):
		t = mk()
		for k in range(planks):
			xa, xb = leaf_w * k / planks + 0.015, leaf_w * (k + 1) / planks - 0.015
			G.prism(t["Door"], [(xa, BASE + 0.04), (xb, BASE + 0.04), (xb, leaf_top(xb)), (xa, leaf_top(xa))], -0.13, 0.13)
		lo, hi = BASE + leaf_h * 0.22, BASE + leaf_h * 0.78
		for v in (lo, hi):
			lbox(t["Band"], 0.05, leaf_w - 0.2, v - 0.12, v + 0.12, -0.2, 0.2, 0.03)
		G.bar(t["Band"], (0.3, 0, lo + 0.2), (leaf_w - 0.35, 0, hi - 0.2), 0.36, 0.3)
		for n in (-0.2, 0.2):
			ring(t["Band"], (leaf_w - 0.55, n, BASE + leaf_h * 0.5))
		Face(math.radians(90 - s * 10), s * dw / 2, 0.2).put(out, t)

	# THE BACK: a plank door under a red tile hood on stone steps, the owner's windows each side (the module's), red X
	# panels in the outer bays; the gable with three of his windows, a stud each side of the middle one, short studs
	# outside the side ones, a king post and two struts over it
	t = mk()
	wall(t["Wall"], -hw, hw, foot, wall_h)
	door_w, door_h = 3.4, 5.0
	for s in (-1, 1):
		foot_courses(t, s * (door_w / 2 + 0.6), s * (hw + 0.3))
		member(t["Beam"], (s * 9.7, foot), (s * 9.7, tie[0]), 0.6, P0, P1, [hall_under(s)])
		post(t, s * 7.65, foot, tie[0], 0.7)
		post(t, s * 3.6, foot, tie[0], 0.6)
		post(t, s * (door_w / 2 + 0.3), BASE, tie[0], 0.6)
		u0, u1 = sorted((s * (door_w / 2 + 0.6), s * 9.4))
		rail(t, u0, u1, 2.2, 2.7, "Beam", FM)  # (the sill)
		u0, u1 = sorted((s * 8.0, s * 9.4))
		rail(t, u0, u1, 6.0, 6.4, "Surround")
		xpanel(t, u0, u1, 2.7, 6.0, "Surround", 0.4)
	rail(t, -9.4, 9.4, 7.4, 7.9)
	rail(t, -door_w / 2 - 0.6, door_w / 2 + 0.6, BASE + door_h, BASE + door_h + 0.5)
	lbox(t["Stone"], -door_w / 2 - 0.6, door_w / 2 + 0.6, 0, BASE, -0.35, 0.3, 0.06)
	for k in range(4):
		lbox(t["Door"], -door_w / 2 + k * door_w / 4 + 0.012, -door_w / 2 + (k + 1) * door_w / 4 - 0.012, BASE + 0.03,
			BASE + door_h, 0, 0.12)
	for v in (BASE + 1.0, BASE + door_h - 1.0):
		lbox(t["Band"], -door_w / 2 + 0.1, door_w / 2 - 0.9, v - 0.12, v + 0.12, 0.1, 0.18, 0.02)
	ring(t["Band"], (door_w / 2 - 0.5, 0.2, BASE + door_h / 2), 0.2, 0.045)
	lbox(t["Stone"], -2.2, 2.2, 0, 0.6, 0.3, 1.9, 0.08)
	lbox(t["Stone"], -1.9, 1.9, 0.6, BASE - 0.04, 0.3, 1.1, 0.07)
	for s in (-1, 1):
		# the hood's two brackets
		G.bar(t["Beam"], (s * 2.4, 0.2, 5.9), (s * 2.4, 1.2, 6.65), 0.3, 0.3)
	# (the porch's roof meets this gable's right end: its rafter stops at the wall's corner over it)
	gable_wall(t, (hw + over, hw))
	# (item 22: the studs and the king post cut along the rafters' underside, the king post on a head rail over the
	# module's middle window (12.1 to 15.1), the struts from the head rail by the studs to the king post's sides; the
	# module's small windows outside the studs, under the rafters)
	head = 15.15
	rail(t, -2.2, 2.2, head, head + 0.45)
	for s in (-1, 1):
		member(t["Beam"], (s * 2.6, tie[1]), (s * 2.6, ridge), 0.8, P0, P1, [hall_under(s)])
		strut(t, (s * 2.2, head + 0.45), (s * 0.4, head + 2.45), [cut_v(head + 0.45, 1), cut_u(s * 2.2, -s), cut_u(s * 0.4, s)],
			w=0.4)
		rivet(t, s * 2.6, (tie[0] + tie[1]) / 2)  # (the stud's foot, on the tie)
		rivet(t, s * 2.6, h_mid - pitch * 2.6)  # (its head, on the rafter)
		rivet(t, s * 2.6, head + 0.22, P1 - 0.02)  # (the head rail's end, on the stud)
	member(t["Beam"], (0, head + 0.45), (0, ridge), 0.8, P0, P1, [hall_under(-1), hall_under(1)])
	rivet(t, 0, head + 0.22, FR - 0.02)  # (the king post's foot, on the head rail)
	rivet(t, 0, head + 2.9, P1 - 0.02)  # (the struts' heads, on the king post)
	F[1].put(out, t)
	tile_roof(roof, "x", (d + 1.6, 6.85), (d, 7.95), -2.8, 2.8, 0.3)

	# THE LEFT: the hall's wall is open to the wing (the module's way through), a sliver shows before the wing
	t = mk()
	wall(t["Wall"], -d / 2 + T, d / 2 - T, foot, wall_h, [(wz0 + T - d / 2, wz1 - T - d / 2, 0, wall_h + 1)])
	foot_courses(t, -d / 2 + 0.35, wz0 - d / 2)
	lbox(t["Beam"], -d / 2 - 0.3, wz0 - d / 2, 9.5, 10.2, P0, FM, 0.06)
	F[2].put(out, t)

	# THE RIGHT, under the porch: posts where the porch's rafters land, a sill rail, the plate under the eave; a red X
	# panel in the bay before the porch
	t = mk()
	wall(t["Wall"], -d / 2 + T, d / 2 - T, foot, wall_h)
	foot_courses(t, -d / 2 + 0.35, d / 2 - 0.35)
	rail(t, -d / 2 + 0.3, d / 2 - 0.3, 2.2, 2.7, "Beam", FM)  # (the sill)
	lbox(t["Beam"], -d / 2 - 0.3, d / 2 + 0.3, 9.5, 10.2, P0, FM, 0.06)
	lean = (4.0, 21.4, 7.0, 9.2, 0.47)  # the module's LEAN_2: z0, z1, how far out, high at the wall, slope
	lean_z = [lean[0] + 0.3 + i * (lean[1] - lean[0] - 0.6) / 5 for i in range(6)]
	for z in lean_z:
		if z < d - 0.8:
			post(t, d / 2 - z, 2.7, 9.5)
	# the red X before the porch, from the first post to the corner post's inner face (it stopped 0.3 short of it); no
	# rivets on the posts, the sill or the plate (item 24)
	u0, u1 = d / 2 - 3.9, d / 2 - 0.5
	rail(t, u0, u1, 5.4, 5.9, "Surround")
	xpanel(t, u0, u1, 2.7, 5.4, "Surround", 0.4)
	F[3].put(out, t)

	# the hall's corner posts, through the corner (behind the front's red ones)
	for sx in (-1, 1):
		for z0, z1 in ((-0.05, 0.5), (d - 0.5, d + 0.05)):
			mbox(beam, sx * (hw - 0.5), sx * (hw + 0.3), foot, 9.5, z0, z1, 0.06)

	# THE ROOF: tile courses, red tiles capping each verge, a roll along the ridge (inside the wing the left slope stops
	# at the wall: its eave is not run through the wing's store)
	eave_x = hw + over
	eave_y = ridge - pitch * eave_x
	rz0, rz1 = -over, d + over
	sl = math.sqrt(1 + pitch * pitch)
	for s in (-1, 1):
		parts = [(None, None)]
		if s > 0:
			# the left slope stops at its two valleys against the cross roof, which stands over it between them (the
			# owner, 2026-11-19: the tiles of the two roofs crossed in a jumble there); past the valleys' feet, under the
			# cross roof's eave and the wing, it stops at the wing's front and back walls
			parts = [(lambda p: max(wzc - pitch * p, wz0 + 0.3), None), (None, lambda p: min(wzc + pitch * p, wz1 - 0.3))]
		for cu, cu0 in parts:
			tile_roof(roof, "z", (s * eave_x, eave_y), (0, ridge), rz0, rz1, t_roof, cut=cu, cut0=cu0)
		for z in (rz0 + 0.15, rz1 - 0.15):
			verge_tiles(roof, (s * (eave_x + 0.05), eave_y, z), (0, ridge, z), off=(-0.12 * s * pitch / sl, -0.12 / sl, 0.0))
	ridge_rolls(roof, (0, ridge + 0.12, rz0 - 0.3), (0, ridge + 0.12, rz1 + 0.3))

	# THE WING: two storeys to 16.8, plastered, framed in green
	for face, u0, u1 in ((wf, hw, x1 + 0.3), (wb, -x1 - 0.3, -hw), (wo, -w_len / 2 + 0.35, w_len / 2 - 0.35)):
		t = mk()
		foot_courses(t, u0, u1)
		face.put(out, t)
	for face, sg in ((wf, 1), (wb, -1)):
		t = mk()
		a, b = sorted((sg * hw, sg * x1))
		wall(t["Wall"], a, b, foot, w_h)
		G.prism(t["Wall"], [(sg * (hw + wdrop / wp), w_h), (sg * (x1 - wdrop / wp), w_h), (sg * wxc, w_h + w_rise - wdrop)],
			-T, 0)
		# its gable (item 22): the rafters from the apex to the wing roof's two ends (over the hall's roof and past the
		# outer wall), the plate and the corner posts stopping on their underside, the king post on the plate. Rivets
		# (item 24): the king post's foot on the plate, each end of the plate on its rafter
		apex = (sg * wxc, w_h + w_rise - wdrop)
		wu = under_line(apex, wp, W_W)
		inner, outer = wxc - (hw - 0.6), x1 + 0.9 - wxc
		rafters(t, apex, wp, (inner, outer) if sg > 0 else (outer, inner), W_W)
		for x in (13.0, 16.5):
			post(t, sg * x, foot, 16.1)
		for x in (10.4, 19.1):
			member(t["Beam"], (sg * x, foot), (sg * x, 16.1), 0.8, P0, P1, [wu(-1), wu(1)])
		for v0, v1 in ((2.2, 2.7), (4.6, 5.1), (9.4, 10.0), (13.4, 13.9)):
			a, b = sorted((sg * 10.8, sg * 18.7))
			rail(t, a, b, v0, v1, "Beam", FM if v0 in (2.2, 9.4) else None)  # (the sill and the storey beam are main)
		member(t["Beam"], (sg * 10.3, 16.4), (sg * 19.2, 16.4), 0.6, P0, FM, [wu(-1), wu(1)])
		for x0, x2 in ((10.8, 12.6), (16.9, 18.7)):
			a, b = sorted((sg * x0, sg * x2))
			xpanel(t, a, b, 5.1, 9.4)
		member(t["Beam"], (sg * wxc, 16.7), (sg * wxc, w_h + w_rise), 0.7, P0, P1, [wu(-1), wu(1)])
		rivet(t, sg * wxc, 16.4)
		w_mid = apex[1] - W_W / 2 * math.hypot(1, wp)
		for side in (-1, 1):
			rivet(t, sg * (wxc + side * (w_mid - 16.4) / wp), 16.4)  # (the plate's end, on the rafter)
		face.put(out, t)
	t = mk()
	wall(t["Wall"], -w_len / 2 + T, w_len / 2 - T, foot, w_h)
	G.prism(t["Wall"], [(-4.8 + cdrop, w_h), (4.8 - cdrop, w_h), (0, ridge - cdrop)], -T, 0)
	for u in (-9.1, -4.8, 0, 4.8, 9.1):
		post(t, u, foot, 15.1)
	for v0, v1 in ((2.2, 2.7), (9.4, 10.0)):
		rail(t, -8.7, 8.7, v0, v1, "Beam", FM)  # (the sill and the storey beam)
	lbox(t["Beam"], -w_len / 2 - 0.3, w_len / 2 + 0.3, 15.1, 15.7, P0, FM, 0.06)
	for s in (-1, 1):
		a, b = sorted((s * 5.2, s * 8.7))
		xpanel(t, a, b, 2.7, 9.4)
	# the cross roof's gable (item 22): the rafters from the apex to the roof's end at the wall (where the wing's own
	# roof takes over), seated on the plate; a collar between them, posts on it beside the module's round window (17.56
	# to 19.24) up to them. Rivets: each post's foot on the collar and head on its rafter, the collar's ends on them
	c_apex = (0, ridge - cdrop)
	cu = under_line(c_apex, 1.0, C_W)
	c_mid = c_apex[1] - C_W / 2 * SQ2
	rafters(t, c_apex, 1.0, (4.8, 4.8), C_W, foot=15.7)
	member(t["Beam"], (-5.0, 17.2), (5.0, 17.2), 0.6, P0, FR, [cu(-1), cu(1)])  # (the collar: a rail)
	for s in (-1, 1):
		member(t["Beam"], (s * 1.5, 17.5), (s * 1.5, ridge), 0.5, P0, P1, [cu(-1), cu(1)])
		rivet(t, s * 1.5, 17.2, FR - 0.02)  # (the post's foot, on the collar)
		rivet(t, s * 1.5, c_mid - 1.5)  # (its head, on the rafter)
		rivet(t, s * (c_mid - 17.2), 17.2)  # (the collar's end, on the rafter)
	wo.put(out, t)
	# its inner wall over the hall's eave, a plate under the wing's own eave
	mbox(out["Wall"], hw, hw + T, wall_h - 0.3, w_h, wz0 + T, wz1 - T)
	mbox(beam, hw - 0.3, hw, 15.2, 15.8, wz0, wz1, 0.05)

	# its roofs: its own, ridge front to back with a gable each end; the cross roof, ridge from the hall's ridge to the
	# wing's outer gable (the hall's part fills the valley over the hall's left slope); a pent roof over the ground
	# storey at the front and the back
	for ex in (hw - 0.6, x1 + 0.9):
		ey = w_h - wp * abs(ex - (hw if ex < wxc else x1))
		# (each slope stops at its valleys against the cross roof, which crosses it at the same ridge height)
		tile_roof(roof, "z", (ex, ey), (wxc, w_h + w_rise), wz0 - 0.9, wz1 + 0.9, w_t, cut=lambda p: wzc - wp * abs(p - wxc))
		tile_roof(roof, "z", (ex, ey), (wxc, w_h + w_rise), wz0 - 0.9, wz1 + 0.9, w_t, cut0=lambda p: wzc + wp * abs(p - wxc))
		sg = 1 if ex > wxc else -1
		sw_ = math.sqrt(1 + wp * wp)
		for z in (wz0 - 0.75, wz1 + 0.75):
			verge_tiles(roof, (ex + 0.05 * sg, ey, z), (wxc, w_h + w_rise, z), off=(-0.1 * sg * wp / sw_, -0.1 / sw_, 0.0))
	ridge_rolls(roof, (wxc, w_h + w_rise + 0.1, wz0 - 1.1), (wxc, w_h + w_rise + 0.1, wz1 + 1.1))
	a_w = (w_h - wp * 0.9 - 12.1) * SQ2  # (over the wing the cross roof starts at its outer eave's height)
	for ez in (wz0, wz1):
		sg = 1 if ez > wzc else -1
		# each slope stops at its valleys: against the hall's left slope, and against the wing's own roof on both sides
		# of the wing's ridge (it runs on under the wing's inner eave to the wing's wall, where that roof is not)
		tile_roof(roof, "x", (ez, 12.1), (wzc, ridge), 0.0, wxc, w_t, cut0=lambda p, sg=sg: sg * (p - wzc) / pitch,
			cut=lambda p, sg=sg: max(wxc - sg * (p - wzc) / wp, hw))
		tile_roof(roof, "x", (ez, 12.1), (wzc, ridge), wxc, x1 + 0.9, w_t, a_from=a_w,
			cut0=lambda p, sg=sg: wxc + sg * (p - wzc) / wp)
		za = ez - sg * a_w / SQ2
		verge_tiles(roof, (x1 + 0.75, 12.1 + a_w / SQ2, za), (x1 + 0.75, ridge, wzc), off=(0.0, -0.085, -0.085 * sg))
	ridge_rolls(roof, (0.0, ridge + 0.1, wzc), (x1 + 1.0, ridge + 0.1, wzc))
	for ez in (wz0 - 2.6, wz1 + 2.6):
		tile_roof(roof, "x", (ez, 10.1), (wz0 if ez < wzc else wz1, 13.4), 11.4, x1 + 0.6, 0.35)

	# THE PORCH along the right wall: tiles tucked under the hall's eave, a wall plate, rafters, a beam on six posts
	# with knee braces both ways, on stone pads
	z0, z1, lo_out, hi, slope = lean
	run = lo_out + 0.6
	tile_roof(roof, "z", (-hw - run, hi - slope * run + 0.18), (-hw, hi + 0.18), z0 - 0.5, z1 + 0.5, 0.35)
	ls = math.sqrt(1 + slope * slope)
	for z in (z0 - 0.35, z1 + 0.35):
		verge_tiles(roof, (-hw - run, hi - slope * run + 0.18, z), (-hw - 0.2, hi + 0.18 - slope * 0.2, z),
			off=(0.1 * slope / ls, -0.1 / ls, 0.0))
	px = -(hw + lo_out - 0.3)
	beam_y = hi - slope * (lo_out - 0.3) - 0.62
	raf = hi - 0.41  # the rafters' middle line at the wall
	mbox(wood, -hw - 0.3, -hw, raf - 0.6, raf - 0.16, z0 - 0.3, z1 + 0.3, 0.05)
	mbox(wood, px - 0.25, px + 0.25, beam_y - 0.25, beam_y + 0.25, z0 - 0.3, z1 + 0.3, 0.05)
	band = out["Band"]
	for i, z in enumerate(lean_z):
		mbox(stone, px - 0.55, px + 0.55, FLOOR - 0.4, FLOOR + 0.3, z - 0.55, z + 0.55, 0.08)
		mbox(wood, px - 0.3, px + 0.3, FLOOR + 0.3, beam_y - 0.25, z - 0.3, z + 0.3, 0.07)
		# one rivet on the open side where the beam runs over the post (item 24: none on the braces)
		mrivet(band, (px - 0.25, beam_y, z), (-1, 0, 0), 0.15)
		for dz in ((1.4,) if i == 0 else (-1.4,) if i == 5 else (-1.4, 1.4)):
			mbar(wood, (px, beam_y - 1.7, z), (px, beam_y - 0.15, z + dz), 0.3, 0.32)
		mbar(wood, (px, beam_y - 1.2, z), (px + 1.3, raf - slope * (lo_out - 1.6) - 0.2, z), 0.3, 0.32)
		mbar(wood, (-hw - run + 0.3, raf - slope * (run - 0.3), z), (-hw, raf, z), 0.3, 0.32)

	# THE CLOCK TOWER on tie beams across the hall; the clock, its side dials and the flag are the game's
	tw, zt, spire = 7.3, 7.2, 4.6
	board = out["Board"]
	dial = tw * 0.34
	clock_y = ridge + 0.6 + dial
	shaft_top, t_foot, tie_y = clock_y + dial + 1, ridge - pitch * tw / 2 - 0.8, wall_h - 0.9
	mbox(out["TowerWall"], -tw / 2, tw / 2, t_foot, shaft_top, zt - tw / 2, zt + tw / 2)
	for sx in (-1, 1):
		for sz in (-1, 1):
			mbox(board, sx * (tw / 2 - 0.45), sx * (tw / 2 + 0.2), t_foot, shaft_top, zt + sz * (tw / 2 - 0.45),
				zt + sz * (tw / 2 + 0.2), 0.06)
			mbox(board, sx * (tw / 2 - 0.6), sx * tw / 2, tie_y, t_foot + 0.3, zt + sz * (tw / 2 - 0.6), zt + sz * tw / 2, 0.05)
	for sz in (-1, 1):
		z = zt + sz * (tw / 2 - 0.3)
		mbox(board, -hw + T - 0.05, hw - T + 0.05, tie_y - 0.3, tie_y + 0.3, z - 0.3, z + 0.3, 0.06)
	string_y, top = clock_y - dial - 0.35, shaft_top + 0.5
	for grow, y0, y1, ch in ((0.3, string_y - 0.25, string_y + 0.25, 0.06), (0.5, shaft_top, top, 0.1)):
		mbox(board, -tw / 2 - grow, tw / 2 + grow, y0, y1, zt - tw / 2 - grow, zt + tw / 2 + grow, ch)
	mbox(board, -tw / 2 - 0.85, tw / 2 + 0.85, top, top + 0.3, zt - tw / 2 - 0.85, zt + tw / 2 + 0.85, 0.08)
	# a rivet where the string course and the top band cross each corner post, on every face (item 22)
	for y, o in ((string_y, tw / 2 + 0.28), ((shaft_top + top) / 2, tw / 2 + 0.48)):
		for k in (-1, 1):
			a = k * (tw / 2 - 0.125)
			mrivet(out["Band"], (a, y, zt - o), (0, 0, -1), 0.15)
			mrivet(out["Band"], (a, y, zt + o), (0, 0, 1), 0.15)
			mrivet(out["Band"], (o, y, zt + a), (1, 0, 0), 0.15)
			mrivet(out["Band"], (-o, y, zt + a), (-1, 0, 0), 0.15)
	# its cap: a flared pyramid of tile courses, each over the one below
	hb, y0, n, prof = (tw + 1.8) / 2, top + 0.3, 7, []
	for k in range(n):
		prof += [((hb * (1 - k / n) ** 1.4 + 0.2) * SQ2, y0 + spire * k / n),
			((hb * (1 - (k + 1) / n) ** 1.4 + 0.04) * SQ2, y0 + spire * (k + 1) / n)]
	prof.append((0.0, y0 + spire + 0.12))
	G.lat(out["TowerCap"], prof, 4, 0, -zt, cap_bottom=True, phase=math.pi / 4)

	# THE CATWALK from the tower along the right slope to the first silo: a plank deck at the ridge's height on two
	# joists, a railing each side and across its front end, two legs down to the slope
	cx0, cx1, cz0, cz1, cy = -7.6, -3.65, 9.0, 23.0, 21.3
	for k in range(rnd((cz1 - cz0) / 0.7)):
		za, zb = cz0 + (cz1 - cz0) * k / rnd((cz1 - cz0) / 0.7), cz0 + (cz1 - cz0) * (k + 1) / rnd((cz1 - cz0) / 0.7)
		mbox(wood, cx0, cx1, cy - 0.25, cy, za + 0.02, zb - 0.02, 0.03)
	for x in (cx0 + 0.3, cx1 - 0.3):
		mbox(wood, x - 0.2, x + 0.2, cy - 0.7, cy - 0.25, cz0, cz1, 0.04)
	for x in (cx0 + 0.12, cx1 - 0.12):
		mbox(wood, x - 0.12, x + 0.12, cy + 1.35, cy + 1.6, cz0, cz1, 0.03)
		mbox(wood, x - 0.08, x + 0.08, cy + 0.7, cy + 0.85, cz0, cz1, 0.02)
		for k in range(rnd((cz1 - cz0) / 1.8) + 1):
			z = cz0 + 0.12 + (cz1 - cz0 - 0.24) * k / rnd((cz1 - cz0) / 1.8)
			mbox(wood, x - 0.13, x + 0.13, cy, cy + 1.35, z - 0.13, z + 0.13, 0.03)
	mbox(wood, cx0, cx1, cy + 1.35, cy + 1.6, cz0, cz0 + 0.24, 0.03)
	mbox(wood, cx0, cx1, cy + 0.7, cy + 0.85, cz0 + 0.04, cz0 + 0.2, 0.02)
	for z in (12.6, 20.2):
		mbox(wood, -5.95, -5.35, ridge - pitch * 5.95 - 0.4, cy - 0.7, z - 0.3, z + 0.3, 0.05)
		mbox(wood, cx0, cx1, cy - 0.75, cy - 0.3, z - 0.25, z + 0.25, 0.04)

	G.COL.update(paint)
	return [(f"GranaryBody2_{k}", out[k], (0, 0, 0), k, 35) for k in FIELDS if k not in alias and out[k].v]


def granary_silo2():
	# The village's silo, whole (the module stands it at its foot): a drum 6.9 across of staves from 12.8 to 22.6 on a
	# timber stilt frame (four legs on stone pads, ring beams, an X brace on each face, a deck of boards), two iron hoops
	# over four upright straps, a bright rivet every 22.5 degrees round each and a bigger one where a strap crosses it
	# (their own mesh, `GranarySilo2_Rivet`), a timber rim. The tiled cap is the game's (ConeRoof_Tiles).
	sr, deck, top, leg, lh = 3.45, 12.8, 22.6, 3.1, 12.0
	out = new()
	st, pl, tm, ir = out["Stone"], out["Planks"], out["Timber"], out["Iron"]
	for sx in (-1, 1):
		for sy in (-1, 1):
			G.cbox(st, (sx * leg, sy * leg, 0.3), (1.1, 1.1, 0.6), 0.08)
			G.cbox(tm, (sx * leg, sy * leg, (0.6 + lh) / 2), (0.7, 0.7, lh - 0.6), 0.06)
	for k in range(4):
		a = G.TAU * k / 4
		c, s = math.cos(a), math.sin(a)
		for z0, z1 in ((0.9, 1.4), (10.0, 10.6), (11.5, 12.0)):
			G.cbox(tm, (c * leg, s * leg, (z0 + z1) / 2), (0.5, 2 * leg, z1 - z0), 0.05, a)
		e = leg - 0.35
		for v0, v1 in ((1.55, 9.85), (9.85, 1.55)):
			G.bar(tm, (c * leg - s * e, s * leg + c * e, v0), (c * leg + s * e, s * leg - c * e, v1), 0.4, 0.45)
	for i in range(7):
		G.cbox(tm, (-3.0 + i, 0, (lh + deck) / 2), (0.96, 7.0, deck - lh), 0.05)
	n = 28
	for k in range(n):
		a = G.TAU * (k + 0.5) / n
		G.cbox(pl, ((sr - 0.13) * math.cos(a), (sr - 0.13) * math.sin(a), (deck + top) / 2),
			(0.26, 2 * math.pi * sr / n - 0.03, top - deck), 0.05, a)
	G.lathe(pl, [(sr - 0.22, deck), (sr - 0.22, top), (0.0, top)], 16)
	off = G.TAU / 8
	rv = M()
	for k in range(4):
		a = off + G.TAU * k / 4
		G.cbox(ir, ((sr + 0.04) * math.cos(a), (sr + 0.04) * math.sin(a), (deck + top) / 2),
			(0.12, 0.34, top - deck - 0.2), 0.03, a)
	for y in (13.3, 20.2):
		G.lathe(ir, [(sr - 0.04, y - 0.24), (sr + 0.13, y - 0.2), (sr + 0.13, y + 0.2), (sr - 0.04, y + 0.24)], 32)
		for k in range(16):
			a = off + G.TAU * k / 16
			G.stud(rv, ((sr + 0.12) * math.cos(a), (sr + 0.12) * math.sin(a), y), (math.cos(a), math.sin(a), 0),
				0.32 if k % 4 == 0 else 0.2)
	G.lathe(tm, [(sr - 0.3, top), (sr + 0.16, top), (sr + 0.16, top + 0.3), (sr - 0.3, top + 0.3)], 24, loop=True)
	return [("GranarySilo2_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v] + [
		("GranarySilo2_Rivet", rv, (0, 0, 0), "Iron", 35)]


def granary3():
	# era 3 (LOOKS[3] of Granary.luau), remodelled 2026-11-18 on the owner's marks (thin timbers, the wrong proportions,
	# poor windows), measured on views/granary_views_era3.webp (docs/areas/village-v2/granary-remodel.md): a ground
	# storey of stone blocks under a half-timbered one; the front hipped round a steep timbered gablet over the great
	# door's massive ring of stone, a pent over its left bay; a wall gable on the right over the porch; a low stone wing
	# on the left under a cross gable, a pent behind it; the clock tower on tie beams, X-braced over the ridge. The
	# windows are the owner's (Window_StoneArch, hung by the module); banners, lanterns, dormers, the clock, the silos
	# and the turret are the game's.
	hw, d, wall_h, rise, over = 11.0, 23.0, 13.8, 6.6, 1.0
	low = 9.6  # the stone storey's top
	ridge, pitch = wall_h + rise, rise / hw
	ph = 1.2  # the hipped front's pitch
	over_f = over * pitch / ph  # (the front's eave as high as the sides')
	z_h = rise / ph  # where the ridge begins
	gw, gtop, over_g = 5.7, 20.1, 0.6  # the gablet: half its width at the eave, its apex, its verge's overhang
	gp = (gtop - wall_h) / gw
	dw, door_top = 7.4, BASE + 6.2
	R = dw * 0.36
	spring = door_top - R
	ring_w = 1.8  # the door's ring of stone
	P0, P1 = -0.1, 0.3  # a timber's back and face against the plaster's face
	sill = (low, low + 0.8)
	t_roof, w_t = 0.6, 0.5
	drop = t_roof * math.sqrt(1 + pitch * pitch)
	drop_h = t_roof * math.sqrt(1 + ph * ph)
	drop_g = w_t * math.sqrt(1 + gp * gp)
	w_out, w_len, w_h, w_rise = 6.5, 12.4, 7.8, 5.2  # the module's LOOKS[3].wing
	wz0, wz1 = 1.6, 1.6 + w_len
	wzc, x1 = (wz0 + wz1) / 2, hw + w_out
	wp = w_rise / (w_len / 2)
	wdrop = w_t * math.sqrt(1 + wp * wp)
	wl = 3.0  # the wing's stone under its timbered front and back
	zt, tw, spire = 10.0, 6.2, 3.8  # the module's ZT_3, LOOKS[3].tower and .spire
	gz0, gz1, gtop2 = zt - 6.0, zt + 6.0, 18.7  # the wall gable on the right
	gp2 = (gtop2 - wall_h) / 6.0
	drop2 = w_t * math.sqrt(1 + gp2 * gp2)
	# the owner's standard (landmark-build 22 to 28, the Granary's era 2 the worked example, 2026-11-20): timbers by
	# rank (the posts stand at P1, so the main timbers at P1 / 0.62 and grow OUT past them: no outline moves), the
	# era's one tile, rafters flush under every gable's slab
	FM = P1 / RANK_FACE["post"]
	FR = FM * RANK_FACE["rail"]
	FB = FM * RANK_FACE["brace"]
	R_H, R_G, R_W, R_C = 0.75, 0.55, 0.6, 0.65  # the rafters' widths: the hall's, the gablet's, the wing's, the wall gable's

	paint = PAINT[3]
	alias, first = {}, {}
	for k in FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in FIELDS}

	def post(t, u, v0, v1, w=0.8, slot="Beam"):
		lbox(t[slot], u - w / 2, u + w / 2, v0, v1, P0, P1, 0.06)

	def brace(t, a, b, cuts, w=0.42):
		# (items 22, 25) a brace from a to b (u, v), cut on the posts, rails and sill it meets: the thinnest rank, set the
		# deepest; its rivets, if any, are on the timbers it meets (item 24), not on it
		tbrace(t, a, b, w, P0 + 0.02, FB, cuts, 0.6, "Band", False)

	def rivet(t, u, v, n=FM - 0.02, r=0.15):
		# a rivet head (item 24: few, the gable's framing first, one a spot, on the middle line of the timber that runs
		# on), its foot just in the face of that timber at n (a main timber's unless told); r 0.15 is the Granary era
		# 1's 0.14 to 0.17 in the game
		G.stud(t["Band"], (u, n, v), (0, 1, 0), r)

	def under_line(apex, p, w):
		# the rafters' underside on the s side of a gable whose slab's underside passes through `apex` at pitch p
		hv = w / 2 * math.hypot(1, p)
		return lambda s: cut_line((apex[0], apex[1] - 2 * hv), -s * p, -1)

	def rafters(t, apex, p, ends, w, foot=None):
		# (item 28) the two rafters of a gable: a main timber each side, its top on the slab's underside, mitred at the
		# apex with a rivet there, out to ends[0] / ends[1] (the roof's end, cut plumb), and with `foot` also seated
		# (cut level) on a plate at that height
		au, av = apex
		hv = w / 2 * math.hypot(1, p)
		mid = av - hv
		for i, s in enumerate((-1, 1)):
			run = ends[i]
			cuts = [cut_u(au, s), cut_u(au + s * run, -s)] + ([cut_v(foot, 1)] if foot is not None else [])
			member(t["Beam"], (au - s * 1.0, mid + p * 1.0), (au + s * (run + 1.0), mid - p * (run + 1.0)), w, P0, FM, cuts)
		rivet(t, au, mid)
		return mid

	def foot_courses(t, u0, u1):
		courses(t["Stone"], u0, u1, 0, BASE, -0.35, 0.3, 1, 1.8)

	def ashlar(t, u0, u1, v0, v1, rows, length=2.2, skip=None):
		# courses of stone blocks on a face, every other one half a block on, the joints real grooves
		h = (v1 - v0) / rows
		n = max(1, rnd((u1 - u0) / length))
		step = (u1 - u0) / n
		for r in range(rows):
			cuts = [u0 + step * k for k in range(n + 1)]
			if r % 2:
				cuts = [u0] + [u0 + step * (k + 0.5) for k in range(n)] + [u1]
			va, vb = v0 + r * h, v0 + (r + 1) * h
			for a, b in zip(cuts, cuts[1:]):
				if not (skip and skip((a + b) / 2, (va + vb) / 2)):
					G.pillow(t["Lower"], [(b, 0, va), (a, 0, va), (a, 0, vb), (b, 0, vb)], (0, 1, 0), 0.1, 0.07)

	def tiles(m, p, q, k, w, t, off=(0.0, 0.0, 0.0)):
		# a run of `k` verge tiles from p to q (the module's axes), a joint between each
		for i in range(k):
			a0, a1 = (i + 0.04) / k, (i + 0.96) / k
			mbar(m, tuple(p[j] + (q[j] - p[j]) * a0 + off[j] for j in range(3)),
				tuple(p[j] + (q[j] - p[j]) * a1 + off[j] for j in range(3)), w, t)

	def arch(k):
		return (dw / 2 * math.cos(math.radians(k * 30)), spring + R * math.sin(math.radians(k * 30)))

	def under_g(u):
		# the gablet's roof underside, `u` from its middle
		return gtop - gp * abs(u) - drop_g

	out = mk()
	F = faces(hw, d, 0.0)  # front, back, left, right
	wf, wb, wo = Face(0, 0, -wz0), Face(math.pi, 0, -wz1), Face(-math.pi / 2, x1, -wzc)  # the wing's three walls
	stone, beam, roof, sur = out["Stone"], out["Beam"], out["Roof"], out["Surround"]

	# the core of the foot under the floors of the hall and the wing
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)
	mbox(stone, hw, x1 + 0.2, 0, BASE - 0.02, wz0 - 0.2, wz1 + 0.2)

	# the dock before the door and its step
	leaf_w = dw / 2 - 0.06
	dock_d, dock_hw = leaf_w + 0.6, dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = mk()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = mk()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	sw = dock_hw - 0.5
	for i in range(3):
		mbox(stone, -sw + i * sw * 2 / 3, -sw + (i + 1) * sw * 2 / 3, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	# quoins up the stone storey's corners, long and short in turn on each face
	for sx in (-1, 1):
		for zc, sz in ((0.0, 1), (d, -1)):
			for i in range(8):
				y0 = BASE + i * (low - BASE) / 8
				wa = 1.5 if i % 2 == 0 else 1.0
				xa, xb = sorted((sx * (hw - wa), sx * (hw + 0.22)))
				za, zb = sorted((zc - sz * 0.22, zc + sz * (2.5 - wa)))
				mbox(sur, xa, xb, y0 + 0.03, y0 + (low - BASE) / 8 - 0.03, za, zb, 0.08)

	# THE FRONT: the stone storey's blocks round the great door; over it the timbered storey (corner posts, posts at
	# the gablet's feet, a stud each side of its window, braces between) on a heavy sill, a plate under the hip's eave;
	# the gablet: a collar over the window, a king post, rafters under its verges. The pent over the left bay.
	def in_ring(u, v):
		g = ring_w + 0.15
		if abs(u) > dw / 2 + g:
			return False
		return v < spring or (u / (dw / 2 + g)) ** 2 + ((v - spring) / (R + g)) ** 2 < 1

	t = mk()
	wall(t["Lower"], -hw, hw, BASE, low, [(-dw / 2, dw / 2, 0, door_top)])
	for s in (-1, 1):
		G.prism(t["Lower"], [(s * x, y) for x, y in (arch(0), (dw / 2, door_top), arch(3), arch(2), arch(1))], -T, 0)
	ashlar(t, -hw, hw, BASE, low, 8, 2.2, in_ring)
	foot_courses(t, -hw - 0.3, -dock_hw)
	foot_courses(t, dock_hw, hw + 0.3)
	wall(t["Wall"], -hw, hw, low, wall_h)
	G.prism(t["Wall"], [(-gw + drop_g / gp, wall_h), (gw - drop_g / gp, wall_h), (0, gtop - drop_g)], -T, 0)
	lbox(t["Beam"], -hw - 0.3, hw + 0.3, sill[0], sill[1], P0, FM, 0.07)
	# (under the hip's eave, its top at the foot of the eave's tiles: `tile_slope`'s first course starts 0.2 down the
	# slope and is t_roof deep. Under the slab's line at the plate's face it stood 0.4 lower, plaster showing over it:
	# the owner, 2026-11-20, "thanh xà ngang ở 2 bên mái cần phải nâng lên cho sát với phần chân mái ngói")
	h_foot = wall_h - over_f * ph - (0.2 * ph + t_roof) / math.hypot(1, ph)
	pl = (h_foot - 0.57, h_foot - 0.02)
	# (the owner, 2026-11-19, item 22: every timber runs to what it meets, cut on it; the bays that held the two small
	# windows a post and a brace each, his square window between the studs in the middle. The plates run from the
	# corners to the studs. 2026-11-20, item 28: the gablet's two rafters flush under its slab from the apex, mitred
	# there with a rivet, down to the plates they sit on; the collar's ends, the studs and the king post stop on their
	# underside; rivets (item 24) only in the gablet's framing)
	pm, cm = (pl[0] + pl[1]) / 2, 15.3  # (the plate's and the collar's middles)
	g_under = under_line((0, gtop - drop_g), gp, R_G)
	g_mid = gtop - drop_g - R_G / 2 * math.hypot(1, gp)  # (the rafters' middle line at the apex)
	rafters(t, (0, gtop - drop_g), gp, (gw + over_g, gw + over_g), R_G, foot=pl[1])
	for s in (-1, 1):
		a, b = sorted((s * 2.9, s * (hw + 0.3)))
		lbox(t["Beam"], a, b, pl[0], pl[1], P0, FM, 0.06)
		post(t, s * 10.65, sill[1], pl[0], 0.8)
		post(t, s * 7.6, sill[1], pl[0], 0.7)
		post(t, s * 4.9, sill[1], pl[0], 0.7)
		post(t, s * 2.6, sill[1], cm - 0.2, 0.6)
		cut_in = lambda u0, u1: (cut_u(s * u0, -s), cut_u(s * u1, s), cut_v(pl[0], -1), cut_v(sill[1], 1))
		brace(t, (s * 10.25, pl[0]), (s * 7.95, sill[1]), cut_in(10.25, 7.95))
		brace(t, (s * 4.55, pl[0]), (s * 2.9, sill[1]), cut_in(4.55, 2.9))
		rivet(t, s * 2.6, pm, P1 - 0.02)  # (the stud, over the plate that stops on it)
		rivet(t, s * 2.6, cm, FR - 0.02)  # (its head, on the collar)
		rivet(t, s * (g_mid - pl[1] - 0.25) / gp, pl[1] + 0.25)  # (the rafter's foot, on the rafter)
		rivet(t, s * (g_mid - cm) / gp, cm, FR - 0.02)  # (the collar's end, on the rafter)
	member(t["Beam"], (-5.0, cm), (5.0, cm), 0.4, P0, FR, (g_under(-1), g_under(1)))
	member(t["Beam"], (0, cm + 0.2), (0, gtop), 0.5, P0, P1, (g_under(-1), g_under(1)))
	rivet(t, 0, cm, FR - 0.02)  # (the king post's foot, on the collar)
	F[0].put(out, t)
	# (its brackets)
	for x in (6.0, 10.9):
		mbar(beam, (x, 7.7, -0.05), (x, 8.75, -1.05), 0.25, 0.25)
	tile_roof(roof, "x", (-1.4, 8.4), (0.0, 9.35), 5.6, hw + 0.3, 0.3)

	# the great door's ring of stone: block jambs, an impost, ten voussoirs and a keystone, a joint between each
	t = mk()
	rg = t["Surround"]
	for s in (-1, 1):
		for i, (v0, v1) in enumerate(((0.0, 1.6), (1.6, 3.2), (3.2, spring - 0.2))):
			a, b = sorted((s * (dw / 2 - 0.05), s * (dw / 2 + (ring_w if i % 2 == 0 else ring_w - 0.45))))
			lbox(rg, a, b, v0 + 0.03, v1 - 0.03, -0.75, 0.45, 0.08)
		a, b = sorted((s * (dw / 2 - 0.25), s * (dw / 2 + ring_w + 0.25)))
		lbox(rg, a, b, spring - 0.2, spring + 0.2, -0.8, 0.55, 0.06)

	def ring_at(k, n, g0=-0.1, g1=ring_w, n0=-0.75, n1=0.45):
		a = math.pi * k / n
		c, sn = math.cos(a), math.sin(a)
		return [((dw / 2 + g0) * c, n0, spring + (R + g0) * sn), ((dw / 2 + g1) * c, n0, spring + (R + g1) * sn),
			((dw / 2 + g1) * c, n1, spring + (R + g1) * sn), ((dw / 2 + g0) * c, n1, spring + (R + g0) * sn)]

	nv = 11
	for k in range(nv):
		if k == nv // 2:
			G.sweep(rg, [ring_at(k + 0.035, nv, -0.25, ring_w + 0.4, -0.85, 0.65),
				ring_at(k + 0.965, nv, -0.25, ring_w + 0.4, -0.85, 0.65)])
		else:
			G.sweep(rg, [ring_at(k + 0.035, nv), ring_at(k + 0.965, nv)])
	F[0].put(out, t)

	# the leaves, swung open past square onto the dock: planks to the arch's line, iron straps, a ring handle
	leaf_h = spring - BASE
	planks = max(4, rnd(leaf_w / 0.8))

	def leaf_top(x):
		q = (dw / 2 - x) / (dw / 2 - 0.32)
		return spring + (R - 0.32) * math.sqrt(max(0.0, 1 - q * q))

	for s in (-1, 1):
		t = mk()
		for k in range(planks):
			xa, xb = leaf_w * k / planks + 0.015, leaf_w * (k + 1) / planks - 0.015
			G.prism(t["Door"], [(xa, BASE + 0.04), (xb, BASE + 0.04), (xb, leaf_top(xb)), (xa, leaf_top(xa))], -0.13, 0.13)
		lo, hi = BASE + leaf_h * 0.22, BASE + leaf_h * 0.78
		for v in (lo, hi):
			lbox(t["Band"], 0.05, leaf_w - 0.2, v - 0.12, v + 0.12, -0.2, 0.2, 0.03)
		G.bar(t["Band"], (0.3, 0, lo + 0.2), (leaf_w - 0.35, 0, hi - 0.2), 0.36, 0.3)
		for n in (-0.2, 0.2):
			ring(t["Band"], (leaf_w - 0.55, n, BASE + leaf_h * 0.5))
		Face(math.radians(90 - s * 10), s * dw / 2, 0.2).put(out, t)

	# THE BACK: the stone storey with an arched plank door in a ring of stone, on steps; the timbered storey on its
	# sill, a tie under the gable broken by the middle window, a stud each side of it up to a collar, a king post,
	# struts, braces in the outer bays
	door_w, door_r = 3.8, 1.9
	bd_spring = BASE + 3.0

	def in_door(u, v):
		g = door_r + 0.85
		return abs(u) < g and (v < bd_spring or u * u + (v - bd_spring) ** 2 < g * g)

	t = mk()
	wall(t["Lower"], -hw, hw, BASE, low)
	ashlar(t, -hw, hw, BASE, low, 8, 2.2, in_door)
	foot_courses(t, -hw - 0.3, -2.4)
	foot_courses(t, 2.4, hw + 0.3)
	for k in range(5):
		xa, xb = -door_w / 2 + k * door_w / 5 + 0.012, -door_w / 2 + (k + 1) * door_w / 5 - 0.012
		tops = [bd_spring + math.sqrt(max(0.0, door_r * door_r - x * x)) for x in (xa, xb)]
		G.prism(t["Door"], [(xa, BASE + 0.03), (xb, BASE + 0.03), (xb, tops[1]), (xa, tops[0])], 0, 0.14)
	for v in (BASE + 0.9, bd_spring - 0.2):
		lbox(t["Band"], -door_w / 2 + 0.1, door_w / 2 - 0.7, v - 0.12, v + 0.12, 0.12, 0.2, 0.02)
	ring(t["Band"], (door_w / 2 - 0.5, 0.22, BASE + 2.4), 0.2, 0.045)
	for s in (-1, 1):
		a, b = sorted((s * (door_r + 0.02), s * (door_r + 0.8)))
		for v0, v1 in ((BASE, BASE + 1.5), (BASE + 1.5, bd_spring)):
			lbox(t["Surround"], a, b, v0 + 0.03, v1 - 0.03, -0.2, 0.32, 0.07)
	for k in range(7):
		a0, a1 = math.pi * (k + 0.04) / 7, math.pi * (k + 0.96) / 7
		G.sweep(t["Surround"], [[(r * math.cos(a), n, bd_spring + r * math.sin(a)) for r, n in
			((door_r + 0.02, -0.2), (door_r + 0.8, -0.2), (door_r + 0.8, 0.32), (door_r + 0.02, 0.32))] for a in (a0, a1)])
	lbox(t["Stone"], -2.4, 2.4, 0, 0.6, 0.3, 1.7, 0.08)
	lbox(t["Stone"], -2.1, 2.1, 0.6, BASE - 0.04, 0.3, 1.0, 0.07)
	wall(t["Wall"], -hw, hw, low, wall_h)
	G.prism(t["Wall"], [(-hw + drop / pitch, wall_h), (hw - drop / pitch, wall_h), (0, ridge - drop)], -T, 0)
	lbox(t["Beam"], -hw - 0.3, hw + 0.3, sill[0], sill[1], P0, FM, 0.07)
	tie = (wall_h - 0.6, wall_h)
	tm = (tie[0] + tie[1]) / 2
	# (item 22, 2026-11-19: the corner posts rise to the roof, the tie runs from the stud to the rafters. 2026-11-20,
	# item 28: the gable's two rafters flush under the slab from the apex, mitred there with a rivet, down to the eave
	# (past the wall's corner); the tie's ends, the corner posts, the braces' heads and the king post stop on their
	# underside; a rivet where the tie's ends stop on the rafters, at the stud and the post's heads and the king post's
	# foot, none on a sill or a corner post, item 24)
	hall_under = under_line((0, ridge - drop), pitch, R_H)
	h_mid = ridge - drop - R_H / 2 * math.hypot(1, pitch)  # (the rafters' middle line at the apex)
	rafters(t, (0, ridge - drop), pitch, (hw + over, hw + over), R_H)
	rl = lambda u: h_mid - pitch * u - R_H / 2 * math.hypot(1, pitch)  # (a rafter's underside at u)
	for s in (-1, 1):
		member(t["Beam"], (s * 2.4, tm), (s * 12.0, tm), tie[1] - tie[0], P0, FM, (cut_u(s * 2.7, s), hall_under(s)))
		member(t["Beam"], (s * 10.65, sill[1]), (s * 10.65, ridge), 0.8, P0, P1, (hall_under(s),))
		post(t, s * 7.6, sill[1], tie[0], 0.7)
		post(t, s * 2.4, sill[1], 14.6, 0.6)
		brace(t, (s * 7.95, sill[1]), (s * 10.25, rl(10.25)),
			(cut_u(s * 7.95, s), cut_u(s * 10.25, -s), cut_v(sill[1], 1), hall_under(s)))
		rivet(t, s * (h_mid - tm) / pitch, tm)  # (the tie's end, on the rafter)
		rivet(t, s * 7.6, tm)  # (the post's head, on the tie)
		rivet(t, s * 2.4, tm, P1 - 0.02)  # (the tie's end, on the stud)
		rivet(t, s * 2.4, 14.8, FR - 0.02)  # (the stud's head, on the head rail)
	lbox(t["Beam"], -2.7, 2.7, 14.6, 15.0, P0, FR, 0.06)
	member(t["Beam"], (0, 14.9), (0, ridge), 0.5, P0, P1, (cut_v(15.0, 1), hall_under(-1), hall_under(1)))
	rivet(t, 0, 14.8, FR - 0.02)  # (the king post's foot, on the head rail)
	F[1].put(out, t)

	# THE LEFT: the hall's wall open to the wing below its roof; blocks before and behind it; the timbered storey over
	# the wing's roof, a plate under the eave; the pent between the wing and the corner turret
	t = mk()
	wall(t["Lower"], -d / 2 + T, d / 2 - T, BASE, low, [(wz0 + T - d / 2, wz1 - T - d / 2, 0, w_h - 0.8)])
	ashlar(t, -d / 2, wz0 - d / 2, BASE, low, 8, 2.2)
	ashlar(t, wz1 - d / 2, d / 2, BASE, low, 8, 2.2)
	foot_courses(t, -d / 2 - 0.3, wz0 - d / 2)
	foot_courses(t, wz1 - d / 2, d / 2 + 0.3)
	wall(t["Wall"], -d / 2 + T, d / 2 - T, low, wall_h)
	lbox(t["Beam"], -d / 2 - 0.3, d / 2 + 0.3, sill[0], sill[1], P0, FM, 0.07)
	side_pl = (wall_h - FM * pitch - drop - 0.6, wall_h - FM * pitch - drop - 0.05)
	spm = (side_pl[0] + side_pl[1]) / 2
	# (the plate dies into the wing's roof, cut along its slopes either side of its ridge: broken square 1.0 from the
	# ridge, its ends stood over the tiles)
	wc_u = wzc - d / 2
	for sg in (-1, 1):
		member(t["Beam"], (wc_u, spm), (sg * (d / 2 + 0.3), spm), side_pl[1] - side_pl[0], P0, FM,
			(cut_line((wc_u, w_h + w_rise), -sg * wp, 1),))
	for z in (0.35, 4.7, 10.9, 14.3, 18.3, 22.65):
		post(t, z - d / 2, sill[1], side_pl[0], 0.7)
	pv = (cut_v(side_pl[0], -1), cut_v(sill[1], 1))
	brace(t, (4.35 - d / 2, side_pl[0]), (1.9 - d / 2, sill[1]), (cut_u(4.35 - d / 2, -1),) + pv)
	brace(t, (11.25 - d / 2, side_pl[0]), (13.7 - d / 2, sill[1]), (cut_u(11.25 - d / 2, 1),) + pv)
	F[2].put(out, t)
	tile_roof(roof, "z", (hw + 1.4, 8.7), (hw, 9.55), wz1 + 0.95, 18.4, 0.3)

	# THE RIGHT, under the porch: the stone storey's blocks; the timbered storey, its plate under the eave either side
	# of the wall gable, a tie at the gable's foot, struts in it
	t = mk()
	wall(t["Lower"], -d / 2 + T, d / 2 - T, BASE, low)
	ashlar(t, -d / 2, d / 2, BASE, low, 8, 2.2)
	foot_courses(t, -d / 2 - 0.3, d / 2 + 0.3)
	wall(t["Wall"], -d / 2 + T, d / 2 - T, low, wall_h)
	G.prism(t["Wall"], [(d / 2 - gz1 + drop2 / gp2, wall_h), (d / 2 - gz0 - drop2 / gp2, wall_h), (d / 2 - zt, gtop2 - drop2)],
		-T, 0)
	lbox(t["Beam"], -d / 2 - 0.3, d / 2 + 0.3, sill[0], sill[1], P0, FM, 0.07)
	# (item 22, 2026-11-19: the plates run to the wall gable's posts, the owner's round window under the rafters.
	# 2026-11-20, item 28: its two rafters flush under the slab from the apex (mitred, a rivet) to the plates' ends where
	# the hall's roof takes over; the tie between the posts, the posts and the middle post stop on their underside)
	tie2 = (wall_h - 0.55, wall_h + 0.05)
	c2 = d / 2 - zt  # (the gable's middle)
	c_under = under_line((c2, gtop2 - drop2), gp2, R_C)
	c_mid = gtop2 - drop2 - R_C / 2 * math.hypot(1, gp2)  # (the rafters' middle line at the apex)
	lbox(t["Beam"], d / 2 - gz0 + 0.35, d / 2 + 0.3, side_pl[0], side_pl[1], P0, FM, 0.06)
	lbox(t["Beam"], -d / 2 - 0.3, d / 2 - gz1 - 0.35, side_pl[0], side_pl[1], P0, FM, 0.06)
	rafters(t, (c2, gtop2 - drop2), gp2, (6.35, 6.35), R_C)
	tm2 = (tie2[0] + tie2[1]) / 2
	member(t["Beam"], (c2 - 6.5, tm2), (c2 + 6.5, tm2), tie2[1] - tie2[0], P0, FM, (c_under(-1), c_under(1)))
	for sg in (-1, 1):
		rivet(t, c2 + sg * (c_mid - tm2) / gp2, tm2)  # (the tie's end, on the rafter)
	rivet(t, c2, tm2, P1 - 0.02)  # (the middle post's head, on the tie)
	for z in (0.35, gz0, zt, gz1, 19.6, 22.65):
		if z in (gz0, gz1):
			member(t["Beam"], (d / 2 - z, sill[1]), (d / 2 - z, wall_h + 3), 0.7, P0, P1, (c_under(-1), c_under(1)))
		else:
			post(t, d / 2 - z, sill[1], tie2[0] if z == zt else side_pl[0], 0.7)
	pv = (cut_v(side_pl[0], -1), cut_v(sill[1], 1))
	brace(t, (d / 2 - 0.7, side_pl[0]), (d / 2 - gz0 + 0.35, sill[1]),
		(cut_u(d / 2 - 0.7, -1), cut_u(d / 2 - gz0 + 0.35, 1)) + pv)
	brace(t, (d / 2 - gz1 - 0.35, sill[1]), (d / 2 - 19.25, side_pl[0]),
		(cut_u(d / 2 - gz1 - 0.35, -1), cut_u(d / 2 - 19.25, 1)) + pv)
	brace(t, (d / 2 - 19.95, side_pl[0]), (d / 2 - 22.3, sill[1]),
		(cut_u(d / 2 - 19.95, -1), cut_u(d / 2 - 22.3, 1)) + pv)
	F[3].put(out, t)

	# THE ROOF: tile courses; the front hipped (its slope ends on the hip, the sides' on it, a roll along each hip),
	# the back a gable with red tiles capping its verges, a roll along the ridge. Under the wall gable the right slope
	# starts at the wall: its eave is not run through the gable.
	eave_x = hw + over
	eave_y = ridge - pitch * eave_x
	rz1 = d + over
	sl = math.sqrt(1 + pitch * pitch)
	RO = 0.2  # (a ridge roll's middle over the slab's apex: seated as every house's; lifted it floated, the owner 2026-11-20)

	def hip_z(p):
		return (rise - pitch * abs(p)) / ph - 0.05

	# (2026-11-20, landmark-build 27: every tiled roof of the era is the one TILE, `tile_roof` / `verge_tiles` /
	# `ridge_rolls`; where roofs meet each slope is cut along the valley, crossed tiles shortened, none run on under
	# another) the hall's slope on the left (+x), its eave to the hip
	tile_roof(roof, "z", (eave_x, eave_y), (0, ridge), 0.0, rz1, t_roof, cut0=hip_z)
	# the slope on the right (-x) meets the wall gable's two slopes in a valley (a V opening to the eave, its point at
	# x -(ridge - gtop2) / pitch): below the point the hall's slope is two pieces either side of the V, above it one
	# piece across; split on a course so the courses run on from piece to piece
	f_v = lambda p: max(0.0, (pitch * -p - (ridge - gtop2)) / gp2)  # (the V's half width at p)
	course_h = math.hypot(eave_x, ridge - eave_y) / max(1, rnd(math.hypot(eave_x, ridge - eave_y) / (TILE["course"] / TILE["scale"])))
	a_v = rnd((eave_x - (ridge - gtop2) / pitch) * sl / course_h) * course_h  # (the slope's length to the course by the V's point)
	top_v = (-eave_x + a_v / sl, eave_y + pitch * a_v / sl)
	tile_roof(roof, "z", (-eave_x, eave_y), top_v, 0.0, zt, t_roof, cut=lambda p: zt - f_v(p), cut0=hip_z)
	tile_roof(roof, "z", (-eave_x, eave_y), top_v, zt, rz1, t_roof, cut0=lambda p: zt + f_v(p))
	tile_roof(roof, "z", (-eave_x, eave_y), (0, ridge), 0.0, rz1, t_roof, a_from=a_v, cut0=hip_z)
	# the hip's slopes: the gablet's V (its point at z (gtop - wall_h) / ph, 5.25) divides the front hip the same way
	hip1 = lambda p: (rise - ph * p) / pitch + 0.05
	hip0 = lambda p: -(rise - ph * p) / pitch - 0.05
	x_v = lambda p: max(0.0, (gtop - wall_h - ph * p) / gp)  # (the gablet's half width at z = p, where the hip rises over it)
	h_eave = (-over_f, wall_h - over_f * ph)
	tile_roof(roof, "x", h_eave, (z_h, ridge), -eave_x, 0.0, t_roof, cut=lambda p: -x_v(p), cut0=hip0)
	tile_roof(roof, "x", h_eave, (z_h, ridge), 0.0, eave_x, t_roof, cut=hip1, cut0=lambda p: x_v(p))
	for s in (-1, 1):
		verge_tiles(roof, (s * (eave_x + 0.05), eave_y, rz1 - 0.15), (0, ridge, rz1 - 0.15),
			off=(-0.12 * s * pitch / sl, -0.12 / sl, 0.0))
		ridge_rolls(roof, (s * eave_x, eave_y + RO, -over_f), (0, ridge + RO, z_h))
	ridge_rolls(roof, (0, ridge + RO, z_h - 0.3), (0, ridge + RO, rz1 + 0.3))

	# the gablet over the door: its slopes run back into the hip and stop on the valley, red tiles on its verges, a roll
	# on its ridge
	sg_ = math.sqrt(1 + gp * gp)
	for s in (-1, 1):
		tile_roof(roof, "z", (s * (gw + over_g), wall_h - over_g * gp), (0, gtop), -over_g, (gtop - wall_h) / ph + 0.5,
			w_t, cut=lambda p: (gtop - wall_h - gp * abs(p)) / ph)
		verge_tiles(roof, (s * (gw + over_g + 0.05), wall_h - over_g * gp, -over_g + 0.15), (0, gtop, -over_g + 0.15),
			off=(-0.12 * s * gp / sg_, -0.12 / sg_, 0.0))
	# (its roll runs on until the hip has swallowed it: ended where they meet, its end stood out of the hip as a fin)
	ridge_rolls(roof, (0, gtop + RO, -over_g + 0.3), (0, gtop + RO, z_h))

	# the wall gable on the right: its slopes run into the right slope and stop on the valley, tiles on its verges, a
	# roll on its ridge
	s2 = math.sqrt(1 + gp2 * gp2)
	for ez in (gz0 - 0.9, gz1 + 0.9):
		tile_roof(roof, "x", (ez, wall_h - 0.9 * gp2), (zt, gtop2), -eave_x, 0.0, w_t,
			cut=lambda p: -(ridge - (gtop2 - gp2 * abs(p - zt))) / pitch)
		sg = 1 if ez > zt else -1
		verge_tiles(roof, (-eave_x + 0.15, wall_h - 0.9 * gp2, ez), (-eave_x + 0.15, gtop2, zt),
			off=(0.0, -0.1 / s2, -0.1 * sg * gp2 / s2))
	ridge_rolls(roof, (-eave_x - 0.2, gtop2 + RO, zt), (-(ridge - gtop2) / pitch + 0.45, gtop2 + RO, zt))

	# THE WING: stone to 3 under a timbered front and back, its end all stone under a timbered gable
	for face, u0, u1 in ((wf, hw, x1 + 0.3), (wb, -x1 - 0.3, -hw), (wo, -w_len / 2 - 0.3, w_len / 2 + 0.3)):
		t = mk()
		foot_courses(t, u0, u1)
		face.put(out, t)
	w_pl = (w_h - FM * wp - wdrop - 0.55, w_h - FM * wp - wdrop - 0.05)
	for face, sg in ((wf, 1), (wb, -1)):
		t = mk()
		a, b = sorted((sg * hw, sg * x1))
		wall(t["Lower"], a, b, BASE, wl)
		ashlar(t, a, b, BASE, wl, 2, 2.2)
		wall(t["Wall"], a, b, wl, w_h)
		lbox(t["Beam"], a, b + 0.3 if sg > 0 else b, wl, wl + 0.45, P0, FM, 0.06)
		a2, b2 = sorted((sg * hw, sg * (x1 + 0.3)))
		lbox(t["Beam"], a2, b2, w_pl[0], w_pl[1], P0, FM, 0.06)
		for x in (11.35, 17.15):
			post(t, sg * x, wl + 0.45, w_pl[0], 0.6)
		pv = (cut_v(w_pl[0], -1), cut_v(wl + 0.45, 1))
		brace(t, (sg * 11.65, wl + 0.45), (sg * 12.9, w_pl[0]), (cut_u(sg * 11.65, sg),) + pv, 0.4)
		brace(t, (sg * 16.85, wl + 0.45), (sg * 15.6, w_pl[0]), (cut_u(sg * 16.85, -sg),) + pv, 0.4)
		face.put(out, t)
	t = mk()
	wall(t["Lower"], -w_len / 2 + T, w_len / 2 - T, BASE, w_h)
	ashlar(t, -w_len / 2, w_len / 2, BASE, w_h, 6, 2.2)
	apex = w_h + w_rise - wdrop  # (the gable's apex under its roof)
	G.prism(t["Wall"], [(-w_len / 2 + wdrop / wp, w_h), (w_len / 2 - wdrop / wp, w_h), (0, apex)], -T, 0)
	# (item 22, 2026-11-19: the plate runs to the verges, the owner's round window under the rafters. 2026-11-20, item
	# 28: a rafter each side flush under the slab from the apex, mitred there with a rivet, to the roof's end; the plate
	# stops on their underside, a rivet where it does)
	wu = under_line((0, apex), wp, R_W)
	w_mid = apex - R_W / 2 * math.hypot(1, wp)  # (the rafters' middle line at the apex)
	rafters(t, (0, apex), wp, (7.0, 7.0), R_W)
	member(t["Beam"], (-7.0, w_h + 0.2), (7.0, w_h + 0.2), 0.5, P0, FM, (wu(-1), wu(1)))
	for s in (-1, 1):
		rivet(t, s * (w_mid - (w_h + 0.2)) / wp, w_h + 0.2)  # (the plate's end, on the rafter)
	wo.put(out, t)
	# its roof: the ridge across, out from under the hall's eave to its gable
	sw_ = math.sqrt(1 + wp * wp)
	for ez in (wz0 - 0.9, wz1 + 0.9):
		tile_roof(roof, "x", (ez, w_h - wp * 0.9), (wzc, w_h + w_rise), hw - 0.5, x1 + 0.9, w_t)
		sg = 1 if ez > wzc else -1
		verge_tiles(roof, (x1 + 0.75, w_h - wp * 0.9, ez), (x1 + 0.75, w_h + w_rise, wzc),
			off=(0.0, -0.1 / sw_, -0.1 * sg * wp / sw_))
	ridge_rolls(roof, (hw - 0.3, w_h + w_rise + RO, wzc), (x1 + 1.1, w_h + w_rise + RO, wzc))

	# THE PORCH along the right wall: tiles tucked under the stone storey's top, a wall plate, rafters, a beam on three
	# posts with knee braces both ways and a brace to the wall, on stone pads
	z0, z1, lo_out, hi, slope = 1.0, 22.0, 8.0, 9.6, 0.42  # the module's LEAN_3
	run = lo_out + 0.6
	tile_roof(roof, "z", (-hw - run, hi - slope * run + 0.18), (-hw, hi + 0.18), z0 - 0.5, z1 + 0.5, 0.35)
	ls = math.sqrt(1 + slope * slope)
	for z in (z0 - 0.35, z1 + 0.35):
		verge_tiles(roof, (-hw - run, hi - slope * run + 0.18, z), (-hw - 0.2, hi + 0.18 - slope * 0.2, z),
			off=(0.1 * slope / ls, -0.1 / ls, 0.0))
	px = -(hw + lo_out - 0.3)
	beam_y = hi - slope * (lo_out - 0.3) - 0.62
	raf = hi - 0.41  # the rafters' middle line at the wall
	mbox(beam, -hw - 0.3, -hw, raf - 0.6, raf - 0.16, z0 - 0.3, z1 + 0.3, 0.05)
	mbox(beam, px - 0.25, px + 0.25, beam_y - 0.25, beam_y + 0.25, z0 - 0.3, z1 + 0.3, 0.05)
	posts = (z0 + 0.3, (z0 + z1) / 2, z1 - 0.3)
	# (item 22, 2026-11-19: the knee braces' and the wall braces' heads ended square under the beam and the rafters, the
	# end rafters stood 0.15 off the posts' braces; no rivets. Now each head is cut on what it meets, the rafters line up
	# with the posts, a rivet on the beam over each post, on each post at its braces' feet and on each brace's head)
	band = out["Band"]
	under_raf = lambda x: raf - 0.17 + slope * (x + hw)  # (a rafter's underside, x out from the wall)
	for i, z in enumerate(posts):
		mbox(stone, px - 0.55, px + 0.55, FLOOR - 0.4, FLOOR + 0.3, z - 0.55, z + 0.55, 0.08)
		mbox(beam, px - 0.3, px + 0.3, FLOOR + 0.3, beam_y - 0.25, z - 0.3, z + 0.3, 0.07)
		for dz in ((1.6,) if i == 0 else (-1.6,) if i == 2 else (-1.6, 1.6)):
			mbar_cut(beam, (px, beam_y - 1.9, z), (px, beam_y + 0.3, z + dz * 2.2 / 1.75), 0.32, 0.34,
				[((0, beam_y - 0.25, 0), (0, -1, 0))])
		mbar_cut(beam, (px, beam_y - 1.2, z), (px + 1.8, beam_y - 1.2 + 1.8 * 1.754 / 1.3, z), 0.3, 0.32,
			[((px + 1.3, under_raf(px + 1.3), 0), (slope, -1, 0))])
		mrivet(band, (px - 0.27, beam_y, z), (-1, 0, 0), 0.15)
	n_r = rnd((z1 - z0) / 2.1)
	for k in range(n_r + 1):
		z = z0 + 0.3 + (z1 - z0 - 0.6) * k / n_r
		mbar(beam, (-hw - run + 0.3, raf - slope * (run - 0.3), z), (-hw, raf, z), 0.3, 0.32)

	# THE CLOCK TOWER on tie beams across the hall, X-braced from the roof to a band, its plastered dial storey over
	# it; the clock, its side dials and the flag are the game's
	dial = tw * 0.27
	clock_y = ridge + 1.9 + dial
	string_y = clock_y - dial - 0.65
	shaft_top, t_foot, tie_y = clock_y + dial + 0.5, ridge - pitch * tw / 2 - 0.8, wall_h - 0.9
	mbox(out["Wall"], -tw / 2, tw / 2, t_foot, shaft_top, zt - tw / 2, zt + tw / 2)
	for sx in (-1, 1):
		for sz in (-1, 1):
			mbox(beam, sx * (tw / 2 - 0.45), sx * (tw / 2 + 0.2), t_foot, shaft_top, zt + sz * (tw / 2 - 0.45),
				zt + sz * (tw / 2 + 0.2), 0.06)
			mbox(beam, sx * (tw / 2 - 0.6), sx * tw / 2, tie_y, t_foot + 0.3, zt + sz * (tw / 2 - 0.6), zt + sz * tw / 2, 0.05)
	for sz in (-1, 1):
		z = zt + sz * (tw / 2 - 0.3)
		mbox(beam, -hw + T - 0.05, hw - T + 0.05, tie_y - 0.3, tie_y + 0.3, z - 0.3, z + 0.3, 0.06)
	# (item 22, 2026-11-19: the X braces ended square short of the corner posts and the band. Now each runs corner to
	# corner of its bay, cut on the posts, the band and the tiles: across the ridge only their upper halves come out of
	# the tiles, a V; a rivet near each end that shows, on the crossing where it shows, and where each post meets a band)
	g, bt, k = tw / 2 - 0.45, string_y - 0.25, tw / 2 + 0.1  # (the posts' inner faces, the band's underside, the face)
	iron = out["Band"]

	def xbar(a, b, at, cuts):
		# a brace of the bay from a to b ((u, v) on a face), `at` (u, v) -> module point; extended past its cuts
		du, dv = b[0] - a[0], b[1] - a[1]
		mbar_cut(beam, at(a[0] - du * 0.2, a[1] - dv * 0.2), at(b[0] + du * 0.2, b[1] + dv * 0.2), 0.25, 0.45, cuts)
		return lambda f: (a[0] + du * f, a[1] + dv * f), math.hypot(du, dv)

	for s in (-1, 1):
		# (u, v) on a face, `n` out from the tower's middle -> a module point
		across = lambda u, v, n=k, s=s: (u, v, zt + s * n)  # (the faces across the ridge: the roof rises to the middle)
		along = lambda u, v, n=k, s=s: (s * n, v, zt + u)  # (the faces along it: the roof level under them)
		for side in (-1, 1):
			at, ln = xbar((-side * g, ridge - pitch * g), (side * g, bt), across,
				[((side * g, 0, 0), (-side, 0, 0)), ((0, bt, 0), (0, -1, 0)), ((0, ridge, 0), (side * pitch, 1, 0))])
			mrivet(iron, across(*at(1 - 0.55 / ln), k + 0.14), (0, 0, s), 0.15)
			at, ln = xbar((-side * g, ridge - pitch * k - 0.05), (side * g, bt), along,
				[((s * k, 0, zt + side * g), (0, 0, -side)), ((s * k, 0, zt - side * g), (0, 0, side)),
					((0, bt, 0), (0, -1, 0)), ((0, ridge, 0), (s * pitch, 1, 0))])
			for f in (0.55 / ln, 1 - 0.55 / ln):
				mrivet(iron, along(*at(f), k + 0.14), (s, 0, 0), 0.15)
		mrivet(iron, along(0, (ridge - pitch * k + bt) / 2, k + 0.14), (s, 0, 0), 0.15)
		for lat in (-1, 1):
			for y, off in ((string_y, tw / 2 + 0.28), (shaft_top + 0.25, tw / 2 + 0.48)):
				mrivet(iron, across(lat * (tw / 2 - 0.125), y, off), (0, 0, s), 0.15)
				mrivet(iron, along(lat * (tw / 2 - 0.125), y, off), (s, 0, 0), 0.15)
	top = shaft_top + 0.5
	for grow, y0, y1, ch in ((0.3, string_y - 0.25, string_y + 0.25, 0.06), (0.5, shaft_top, top, 0.1)):
		mbox(beam, -tw / 2 - grow, tw / 2 + grow, y0, y1, zt - tw / 2 - grow, zt + tw / 2 + grow, ch)
	mbox(beam, -tw / 2 - 0.85, tw / 2 + 0.85, top, top + 0.3, zt - tw / 2 - 0.85, zt + tw / 2 + 0.85, 0.08)
	# its cap: a flared pyramid of tile courses, each over the one below
	hb, y0, n, prof = 3.7, top + 0.3, 7, []
	for k in range(n):
		prof += [((hb * (1 - k / n) ** 1.4 + 0.2) * SQ2, y0 + spire * k / n),
			((hb * (1 - (k + 1) / n) ** 1.4 + 0.04) * SQ2, y0 + spire * (k + 1) / n)]
	prof.append((0.0, y0 + spire + 0.12))
	G.lat(out["TowerCap"], prof, 4, 0, -zt, cap_bottom=True, phase=math.pi / 4)

	G.COL.update(paint)
	return [(f"GranaryBody3_{k}", out[k], (0, 0, 0), k, 35) for k in FIELDS if k not in alias and out[k].v]


def block_joints(m, r, z0, h, rows, k):
	# the upright joints of a round drum's courses (`rows` of `h` from z0, `k` blocks a course), half a block on every
	# other course: a dark bead each, as the sheets draw the mortar (the course lines are the drum's own grooves)
	for i in range(rows):
		for j in range(k):
			a = G.TAU * (j + (0.5 if i % 2 else 0.0)) / k
			c, s = math.cos(a), math.sin(a)
			tx, ty = -s * 0.08, c * 0.08

			def sec(z):
				return [((r - 0.04) * c + tx, (r - 0.04) * s + ty, z), ((r + 0.05) * c, (r + 0.05) * s, z),
					((r - 0.04) * c - tx, (r - 0.04) * s - ty, z)]

			G.sweep(m, [sec(z0 + i * h + 0.12), sec(z0 + (i + 1) * h - 0.02)])


def granary_silo3():
	# The town's silo, whole (the module stands it at its foot): a drum of stone courses 5.7 across from the ground to
	# 22.1 inside a timber frame to 8.7 (posts on stone pads, a ring of beams top and foot, an X brace on each face, a
	# rivet where it crosses), short iron struts up to a gilded band, an iron hoop under a stone rim, an iron pipe up
	# its side to the hall's side (+x). The tiled cap is the game's (ConeRoof_Tiles). Silos 6 apart share the frame's
	# corner posts.
	sr, top, fh, e = 2.85, 22.1, 8.7, 3.0
	out, gold = new(), M()
	st, pl, tm, ir = out["Stone"], out["Planks"], out["Timber"], out["Iron"]
	n = 18
	h = (top - 0.5) / n
	prof = [(sr - 0.08, 0.0)]
	for i in range(n):
		prof += [(sr - 0.07, i * h + 0.05), (sr, i * h + 0.13), (sr, (i + 1) * h - 0.02)]
	prof.append((0.0, top - 0.5))
	G.lathe(pl, prof, 24)
	block_joints(st, sr, 0.0, h, n, 8)
	for sx in (-1, 1):
		for sy in (-1, 1):
			G.cbox(st, (sx * e, sy * e, 0.3), (1.0, 1.0, 0.6), 0.08)
			G.cbox(tm, (sx * e, sy * e, (0.6 + fh) / 2), (0.62, 0.62, fh - 0.6), 0.06)
	for k in range(4):
		a = G.TAU * k / 4
		c, s = math.cos(a), math.sin(a)
		for z0, z1 in ((0.9, 1.4), (fh - 0.6, fh)):
			G.cbox(tm, (c * e, s * e, (z0 + z1) / 2), (0.8, 2 * e, z1 - z0), 0.05, a)  # (rail rank: proud of the 0.62 posts)
		f = e - 0.35
		for v0, v1 in ((1.55, fh - 0.75), (fh - 0.75, 1.55)):
			G.bar(tm, (c * e - s * f, s * e + c * f, v0), (c * e + s * f, s * e - c * f, v1), 0.32, 0.4)
		G.stud(ir, ((e + 0.42) * c, (e + 0.42) * s, (1.55 + fh - 0.75) / 2), (c, s, 0), 0.15)
	for k in range(8):
		a = G.TAU * (k + 0.5) / 8
		G.cbox(ir, ((sr + 0.1) * math.cos(a), (sr + 0.1) * math.sin(a), (fh + 10.9) / 2), (0.22, 0.3, 10.9 - fh), 0.03, a)
	G.lathe(gold, [(sr - 0.05, 10.9), (sr + 0.3, 10.95), (sr + 0.3, 11.55), (sr - 0.05, 11.6)], 24)
	G.lathe(ir, [(sr - 0.05, 19.3), (sr + 0.15, 19.35), (sr + 0.15, 19.75), (sr - 0.05, 19.8)], 24)
	for k in range(12):
		a = G.TAU * k / 12
		G.stud(ir, ((sr + 0.14) * math.cos(a), (sr + 0.14) * math.sin(a), 19.55), (math.cos(a), math.sin(a), 0), 0.15)
	G.lathe(st, [(sr - 0.3, top - 0.55), (sr + 0.25, top - 0.5), (sr + 0.3, top), (0.0, top)], 24)
	G.lat(ir, [(0.17, 11.6), (0.17, 19.3)], 8, sr + 0.34, 0.0)
	for y in (13.4, 17.4):
		G.cbox(ir, (sr + 0.17, 0.0, y), (0.36, 0.14, 0.22), 0.02)
	G.COL.setdefault("Gold", PAINT[3]["Gold"])
	return [("GranarySilo3_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v] + [
		("GranarySilo3_Gold", gold, (0, 0, 0), "Gold", 35)]


def granary_turret3():
	# The town's corner tower at the hall's back left (the module stands it at its foot, from level 27): a drum of stone
	# courses 7 across on a stone foot, a ring of corbels under a crenellated parapet, its top under the game's cone
	# (ConeRoof_Tiles); its windows are the owner's.
	tr, top = 3.5, 19.5
	out = new()
	st, tm = out["Stone"], out["Plaster"]  # (the drum and the parapet; the foot, the corbels and the copings)
	# (the drum's joints, dark, in the Timber slot)
	G.lathe(tm, [(tr + 0.35, 0.0), (tr + 0.35, BASE - 0.12), (tr + 0.2, BASE), (tr - 0.2, BASE)], 28)
	n = rnd((16.1 - BASE) / 1.2)
	h = (16.1 - BASE) / n
	prof = [(tr - 0.1, BASE)]
	for i in range(n):
		prof += [(tr - 0.07, BASE + i * h + 0.05), (tr, BASE + i * h + 0.13), (tr, BASE + (i + 1) * h - 0.02)]
	prof += [(tr - 0.1, 16.1), (0.0, 16.1)]
	G.lathe(st, prof, 28)
	block_joints(out["Timber"], tr, BASE, h, n, 10)
	for k in range(16):
		a = G.TAU * (k + 0.5) / 16
		c, s = math.cos(a), math.sin(a)
		for r0, r1, y0, y1 in ((tr - 0.2, tr + 0.25, 16.1, 16.5), (tr - 0.2, tr + 0.45, 16.5, 16.9)):
			G.cbox(tm, ((r0 + r1) / 2 * c, (r0 + r1) / 2 * s, (y0 + y1) / 2), (r1 - r0, 0.55, y1 - y0 - 0.03), 0.04, a)
	G.lathe(tm, [(tr - 0.3, 16.9), (tr + 0.55, 16.9), (tr + 0.55, 17.3), (tr - 0.3, 17.3)], 28, loop=True)
	p0, p1 = tr - 0.05, tr + 0.4
	G.lathe(st, [(p1, 17.3), (p1, 17.8), (p0, 17.8), (p0, 17.3)], 28, loop=True)
	for k in range(12):
		a = G.TAU * k / 12
		G.cbox(st, ((p0 + p1) / 2 * math.cos(a), (p0 + p1) / 2 * math.sin(a), 18.45), (p1 - p0, 1.15, 1.3), 0.06, a)
	G.lathe(tm, [(p0 - 0.1, 19.1), (p1 + 0.12, 19.1), (p1 + 0.12, top), (p0 - 0.1, top)], 28, loop=True)
	G.lathe(st, [(p0, 16.95), (0.0, 16.95)], 28)
	return [("GranaryTurret3_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v]


def granary4():
	# era 4 (LOOKS[4] of Granary.luau), remodelled 2026-11-19 on the owner's marks (the steel frames thin and of the
	# wrong shape, no copper pipes, the wrong proportions), measured on views/granary_views_era4.webp
	# (docs/areas/village-v2/granary-remodel.md): a tall brick storey under a glass band in a heavy iron frame with gold
	# rivets; glass gables front and back on a tie, a collar, a king post, struts and glazing bars, under heavy verges;
	# blue slate on the side slopes; the great door's iron ring; the clock tower's iron cage on tie beams; the
	# conservatory's ribbed vault on the left over a balustrade; the porch on five iron posts along the right, its jib.
	# The game draws the glass, the brick walls and the tower's glass (SHELL_GLASS); the windows are the owner's
	# (Window_Iron); the silos and the copper pipes are models of their own (granary_silo4, granary_pipes4).
	hw, d, wall_h, rise, over = 12.0, 22.0, 13.6, 7.4, 1.0
	low = 10.4  # the brick storey's top
	ridge, pitch = wall_h + rise, rise / hw
	dw, door_top = 10.8, BASE + 8.6
	R = dw * 0.36
	spring = door_top - R
	P0, P1 = -0.04, 0.4  # an iron member's back and face against the wall's face
	# (item 25, 2026-11-23: timbers by rank. The posts already stand at P1 = 0.62 of the main's face, so the main
	# timbers (tie, plates, rafters, the beam on the brick) grow OUT to 0.65, rails 0.52, braces 0.21)
	MAIN, RAIL, BRACE = 0.65, 0.52, 0.21
	t_roof = 0.6
	sl = math.sqrt(1 + pitch * pitch)
	drop = t_roof * sl
	RW = 0.9  # a gable rafter's width across the slope
	w_out, w_len, w_h, w_rise = 9.5, 15.0, 8.8, 4.6  # the module's LOOKS[4].wing
	wz0, wz1 = 1.6, 1.6 + w_len
	wzc, x1 = (wz0 + wz1) / 2, hw + w_out
	zt, tw = 9.0, 9.0  # the module's ZT_4 and LOOKS[4].tower
	lean = (1.0, 20.0, 7.0, 9.8, 0.40)  # the module's LEAN_4

	paint = PAINT[4]
	alias, first = {}, {}
	for k in FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in FIELDS}

	def post(t, u, v0, v1, w=0.9):
		lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, P0, P1, 0.06)

	def rail(t, u0, u1, v0, v1, n1=P1):
		lbox(t["Beam"], u0, u1, v0, v1, P0, n1, 0.06)

	def rivet(t, u, v, n=MAIN, r=0.15):
		# a dark iron head (the era's Band slot, r 0.15 = 0.33 in the game) on the face at depth n
		G.stud(t["Band"], (u, n - 0.02, v), (0, 1, 0), r)

	def rivets(t, us, v, n=MAIN):
		for u in us:
			rivet(t, u, v, n)

	def bars(t, u0, u1, v0, v1, step=1.5, w=0.2):
		# glazing bars on the game's glass between two members
		k = max(1, rnd((u1 - u0) / step))
		for i in range(1, k):
			u = u0 + (u1 - u0) * i / k
			lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, P0, 0.16, 0.02)

	def foot_courses(t, u0, u1):
		courses(t["Stone"], u0, u1, 0, BASE, -0.35, 0.3, 1, 1.8)

	def under(u):
		# the roof's underside over a gable, `u` from its middle
		return ridge - pitch * abs(u) - drop

	def verge_cut(s):
		# keep below a gable rafter's lower edge (its top on the roof's underside, RW wide across the slope)
		return cut_line((0, under(0) - RW * sl), -s * pitch, -1)

	def roof_cut(s):
		# keep below the roof's underside
		return cut_line((0, under(0)), -s * pitch, -1)

	def gable_post(t, s):
		# a corner post of a gable end: from the foot up, its head cut on the rafter's lower edge (item 22 and 28)
		u = s * (hw - 0.45)
		member(t["Beam"], (u, BASE), (u, wall_h + 1.0), 0.9, P0, P1, (cut_v(BASE, 1), verge_cut(s)))

	def gable(t):
		# a glass gable's frame (items 22, 25, 28; 2026-11-23): a rafter each side, flush under the roof from the apex
		# to the wall's corner (its top on the slab's underside, mitred at the apex, cut plumb at the corner), the tie
		# at the foot running to the corners and cut on the roof, a collar and a short king post under the apex (the
		# glowing slime stands in the middle under it, as the sheet has it), a strut each side from the tie up to the
		# rafter, glazing bars between. Ranks: rafters, tie MAIN, collar RAIL, king post POST (P1), struts BRACE.
		# One rivet a joint on the running timber's middle line (item 24): the apex mitre, each strut's head on the
		# rafter and foot on the tie, each collar end on its rafter, the king post's foot on the collar; none on the
		# corner posts or the tie's ends.
		tie = (wall_h - 0.85, wall_h - 0.15)
		tm = (tie[0] + tie[1]) / 2
		c0 = under(0) - 0.45 * sl  # (the rafters' middle line at the apex)
		col = (17.94, 18.3)
		cm = (col[0] + col[1]) / 2
		member(t["Beam"], (-hw - 0.5, tm), (hw + 0.5, tm), tie[1] - tie[0], P0, MAIN, (cut_u(-hw, 1), cut_u(hw, -1), roof_cut(-1), roof_cut(1)))
		foot_u = []
		for s in (-1, 1):
			# the rafter: from the apex mitre to the roof's end, cut plumb at the eave (the slates reach hw + over)
			p, q = (0.0, c0), (s * (hw + 1.5), c0 - pitch * (hw + 1.5))
			member(t["Beam"], (p[0] - s * 1.0, p[1] + pitch), q, RW, P0, MAIN, (cut_u(0, s), cut_u(s * (hw + over - 0.1), -s)))
			a, b = (s * 2.6, tie[1]), (s * hw * 0.58, under(hw * 0.58) - 0.85)
			du, dv = b[0] - a[0], b[1] - a[1]
			member(t["Beam"], (a[0] - du * 0.2, a[1] - dv * 0.2), (b[0] + du * 0.2, b[1] + dv * 0.2), 0.45, P0, BRACE,
				(cut_v(tie[1], 1), verge_cut(s)))
			# (the strut's head: where its middle line meets the rafter's; its foot: where it meets the tie's)
			th = (c0 - pitch * s * a[0] - a[1]) / (dv + pitch * s * du)
			rivet(t, a[0] + du * th, a[1] + dv * th, MAIN)
			tf = (tm - a[1]) / dv
			foot_u.append(abs(a[0] + du * tf))
			rivet(t, a[0] + du * tf, tm, MAIN)
			rivet(t, s * (c0 - cm) / pitch, cm, MAIN)  # (the collar's end on the rafter)
			for u in (3.4, 5.2, 7.0, 8.8, 10.6):
				top = under(u) - RW * sl + 0.1
				if top > tie[1] + 0.3:
					lbox(t["Beam"], s * u - 0.1, s * u + 0.1, tie[1], top, P0, 0.16, 0.02)
		# (a tie rivet under two glazing bars' feet each side, where a bar lands on the tie; none on the ends)
		for u in (-8.8, -5.2, 5.2, 8.8):
			rivet(t, u, tm, MAIN)
		member(t["Beam"], (-3.0, cm), (3.0, cm), col[1] - col[0], P0, RAIL, (verge_cut(-1), verge_cut(1)))
		member(t["Beam"], (0, col[1] - 0.3), (0, under(0)), 0.6, P0, P1, (cut_v(col[1], 1), verge_cut(-1), verge_cut(1)))
		rivet(t, 0, cm, RAIL)  # (the king post's foot on the collar)
		rivet(t, 0, c0, MAIN)  # (the apex mitre)

	out = mk()
	F = faces(hw, d, 0.0)  # front, back, left, right
	stone, beam, roof, band = out["Stone"], out["Beam"], out["Roof"], out["Band"]

	# the core of the foot under the floors of the hall and the wing
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)
	mbox(stone, hw, x1 + 0.3, 0, BASE - 0.02, wz0 - 0.3, wz1 + 0.3)

	# the dock before the door and its step
	leaf_w = dw / 2 - 0.06
	dock_d, dock_hw = leaf_w + 0.6, dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = mk()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = mk()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	sw = dock_hw - 0.5
	for i in range(3):
		mbox(stone, -sw + i * sw * 2 / 3, -sw + (i + 1) * sw * 2 / 3, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	# THE FRONT: iron posts at the corners and by the door up to the gable's tie, a heavy beam on the brick storey's
	# top, glazing bars in the glass band; the door's iron ring; the gable
	jp = dw / 2 + 0.95  # the posts by the door
	t = mk()
	foot_courses(t, -hw - 0.3, -dock_hw)
	foot_courses(t, dock_hw, hw + 0.3)
	for s in (-1, 1):
		gable_post(t, s)
		post(t, s * jp, BASE, wall_h - 0.85, 0.8)
		bars(t, min(s * (jp + 0.4), s * (hw - 0.9)), max(s * (jp + 0.4), s * (hw - 0.9)), low + 0.6, wall_h - 0.85)
	bars(t, -jp + 0.4, jp - 0.4, low + 0.6, wall_h - 0.85)
	rail(t, -hw - 0.2, hw + 0.2, low, low + 0.6, MAIN)
	# (item 24: the beam's rivets by the door's posts and between, none on the corner posts or the beam's ends)
	rivets(t, (-9.0, -jp, -3.3, 3.3, jp, 9.0), low + 0.3)
	gable(t)
	F[0].put(out, t)

	# the great door's iron ring: jambs to the spring, a band round the arch, rivets along its middle
	t = mk()
	g0, g1 = -0.12, 0.75
	for s in (-1, 1):
		a, b = sorted((s * (dw / 2 + g0), s * (dw / 2 + g1)))
		lbox(t["Beam"], a, b, BASE, spring, -0.1, 0.5, 0.06)

	def ring_at(a, ga, gb, na=-0.1, nb=0.5):
		c, sn = math.cos(a), math.sin(a)
		return [((dw / 2 + ga) * c, na, spring + (R + ga) * sn), ((dw / 2 + gb) * c, na, spring + (R + gb) * sn),
			((dw / 2 + gb) * c, nb, spring + (R + gb) * sn), ((dw / 2 + ga) * c, nb, spring + (R + ga) * sn)]

	G.sweep(t["Beam"], [ring_at(math.pi * k / 20, g0, g1) for k in range(21)])
	for k in (2, 4, 6, 8, 10):  # (the ring's rivets, one every third of a quarter on its middle line; none on the jambs)
		a = math.pi * k / 12
		G.stud(t["Band"], ((dw / 2 + 0.31) * math.cos(a), 0.5, spring + (R + 0.31) * math.sin(a)), (0, 1, 0), 0.15)
	F[0].put(out, t)

	# the leaves, swung open past square onto the dock: planks to the arch's line, iron straps, a ring handle
	leaf_h = spring - BASE
	planks = max(4, rnd(leaf_w / 0.8))

	def leaf_top(x):
		q = (dw / 2 - x) / (dw / 2 - 0.12)
		return spring + (R - 0.12) * math.sqrt(max(0.0, 1 - q * q))

	for s in (-1, 1):
		t = mk()
		for k in range(planks):
			xa, xb = leaf_w * k / planks + 0.015, leaf_w * (k + 1) / planks - 0.015
			G.prism(t["Door"], [(xa, BASE + 0.04), (xb, BASE + 0.04), (xb, leaf_top(xb)), (xa, leaf_top(xa))], -0.13, 0.13)
		lo, hi = BASE + leaf_h * 0.22, BASE + leaf_h * 0.78
		for v in (lo, hi):
			lbox(t["Beam"], 0.05, leaf_w - 0.2, v - 0.14, v + 0.14, -0.2, 0.2, 0.03)
		G.bar(t["Beam"], (0.3, 0, lo + 0.2), (leaf_w - 0.35, 0, hi - 0.2), 0.36, 0.3)
		for n in (-0.2, 0.2):
			ring(t["Beam"], (leaf_w - 0.55, n, BASE + leaf_h * 0.5))
		Face(math.radians(90 - s * 10), s * dw / 2, 0.2).put(out, t)

	# THE BACK: posts between the owner's four windows and by the small door, its plank leaf in an iron frame under a
	# little slate hood on brackets; the beam on the brick; the gable
	t = mk()
	foot_courses(t, -hw - 0.3, -1.9)
	foot_courses(t, 1.9, hw + 0.3)
	for s in (-1, 1):
		gable_post(t, s)
		for u, w in ((7.3, 0.7), (2.6, 0.7)):
			post(t, s * u, BASE, wall_h - 0.85, w)
		bars(t, min(s * 2.95, s * (hw - 0.9)), max(s * 2.95, s * (hw - 0.9)), low + 0.6, wall_h - 0.85)
	bars(t, -2.25, 2.25, low + 0.6, wall_h - 0.85)
	rail(t, -hw - 0.2, hw + 0.2, low, low + 0.6, MAIN)
	rivets(t, (-7.3, -2.6, 2.6, 7.3), low + 0.3)  # (where the posts meet the beam; none on the corner posts)
	bd_w, bd_h = 3.2, 5.6
	for k in range(4):
		xa, xb = -bd_w / 2 + k * bd_w / 4 + 0.012, -bd_w / 2 + (k + 1) * bd_w / 4 - 0.012
		lbox(t["Door"], xa, xb, BASE + 0.03, BASE + bd_h, 0, 0.14, 0.02)
	G.bar(t["Beam"], (-bd_w / 2 + 0.3, 0.2, BASE + 0.4), (bd_w / 2 - 0.3, 0.2, BASE + bd_h - 0.4), 0.14, 0.3)
	lbox(t["Beam"], -bd_w / 2 - 0.35, bd_w / 2 + 0.35, BASE + bd_h, BASE + bd_h + 0.4, P0, 0.36, 0.04)
	for s in (-1, 1):
		lbox(t["Beam"], min(s * bd_w / 2, s * (bd_w / 2 + 0.35)), max(s * bd_w / 2, s * (bd_w / 2 + 0.35)), BASE,
			BASE + bd_h, P0, 0.36, 0.04)
		G.bar(t["Beam"], (s * 1.9, 0.6, BASE + bd_h + 0.2), (s * 1.9, 1.1, BASE + bd_h + 1.1), 0.25, 0.3)
	hood = BASE + bd_h + 1.1
	# (the hood's two slopes are the village's SLATE, as the hall's: in a face's frame tile_roof's "z" axis runs along
	# n, so the slope's ridge e = -n; the iron gable plate in front closes it)
	for s in (-1, 1):
		tile_roof(t["Roof"], "z", (s * 2.5, hood), (0, hood + 1.5), -1.4, 0.0, 0.14, mould=SLATE)
	G.prism(t["Beam"], [(-2.65, hood - 0.2), (2.65, hood - 0.2), (0, hood + 1.45), (-2.65, hood - 0.02)], 1.4, 1.55)
	lbox(t["Stone"], -2.2, 2.2, 0, 0.6, 0.3, 1.5, 0.08)
	lbox(t["Stone"], -1.9, 1.9, 0.6, BASE - 0.04, 0.3, 0.9, 0.07)
	gable(t)
	F[1].put(out, t)

	# THE SIDES: posts at the bays from the foot to a plate under the eave, the beam on the brick, X braces in the glass
	# band; the left's above the conservatory's vault, the right's behind the porch
	side_pl = (wall_h - MAIN * pitch - drop - 0.6, wall_h - MAIN * pitch - drop - 0.05)
	bay_z = [0.45 + i * (d - 0.9) / 6 for i in range(7)]
	for face, sg in ((F[2], 1), (F[3], -1)):
		t = mk()
		for z in bay_z:
			u = sg * (z - d / 2)
			covered = sg > 0 and wz0 - 0.5 < z < wz1 + 0.5
			post(t, u, w_h if covered else BASE, side_pl[0], 0.8)
		rail(t, -d / 2 - 0.2, d / 2 + 0.2, low, low + 0.6, MAIN)
		rail(t, -d / 2 - 0.3, d / 2 + 0.3, side_pl[0], side_pl[1], MAIN)
		# (item 24: the beam's rivets where the posts between the end ones meet it; none on the corner posts or the plate)
		rivets(t, [sg * (z - d / 2) for z in bay_z[1:-1]], low + 0.3)
		# (item 22, 2026-11-19: the X braces stopped 0.05 off the posts and 0.1 off the rail and the plate. Now each
		# diagonal runs corner to corner of its bay, cut on the posts, the rail and the plate, one lapped behind the
		# other, a rivet near each end and on the crossing)
		for za, zb in zip(bay_z, bay_z[1:]):
			ua, ub = sorted((sg * (za - d / 2), sg * (zb - d / 2)))
			ca, cb, va, vb = ua + 0.4, ub - 0.4, low + 0.6, side_pl[0]
			cuts = (cut_u(ca, 1), cut_u(cb, -1), cut_v(va, 1), cut_v(vb, -1))
			# (braces are the thinnest rank: BRACE and a hair under it for the one lapped behind; one rivet, on the crossing)
			for (pa, pb), n1 in ((((ca, va), (cb, vb)), BRACE), (((ca, vb), (cb, va)), BRACE - 0.06)):
				du, dv = pb[0] - pa[0], pb[1] - pa[1]
				member(t["Beam"], (pa[0] - du * 0.2, pa[1] - dv * 0.2), (pb[0] + du * 0.2, pb[1] + dv * 0.2), 0.3, P0, n1,
					cuts)
			rivet(t, (ca + cb) / 2, (va + vb) / 2, BRACE + 0.02)
		if sg > 0:
			foot_courses(t, -d / 2 - 0.3, wz0 - d / 2 - 0.3)
			foot_courses(t, wz1 - d / 2 + 0.3, d / 2 + 0.3)
		else:
			foot_courses(t, -d / 2 - 0.3, d / 2 + 0.3)
		face.put(out, t)

	# THE ROOF: slate courses on both slopes, past the gables by the overhang; heavy iron verges with rivets over the
	# slates' ends; an iron ridge
	eave_x = hw + over
	eave_y = ridge - pitch * eave_x
	# (item 27, 2026-11-23: both slopes are the village's SLATE through `tile_roof`, flat slates in lapped courses; the iron
	# barge boards and the iron ridge stay as the sheet has them, not slates. No valley: the glass gables, the cage and
	# the conservatory's vault are not roofs that meet a slope)
	for s in (-1, 1):
		tile_roof(roof, "z", (s * eave_x, eave_y), (0, ridge), -over, d + over, t_roof, mould=SLATE)
	for z in (-over + 0.22, d + over - 0.22):
		for s in (-1, 1):
			mbar(beam, (s * (eave_x + 0.1), eave_y - 0.32, z), (0, ridge - 0.32 + 0.05, z), 0.5, 0.95)
			for i in (2, 4, 6, 8):  # (a few heads on the barge board, the running timber)
				x = s * eave_x * i / 10
				zz = z - 0.28 if z < 0 else z + 0.28
				G.stud(band, (x, -zz, ridge - pitch * abs(x) - 0.32), (0, 1 if z < 0 else -1, 0), 0.15)
	mbox(beam, -0.4, 0.4, ridge - 0.15, ridge + 0.32, -over - 0.1, d + over + 0.1, 0.06)
	for z in [-over + 0.6 + i * (d + 2 * over - 1.2) / 10 for i in range(11)]:
		if abs(z - zt) > tw / 2 + 0.4:
			G.stud(band, (0, -z, ridge + 0.32), (0, 0, 1), 0.15)

	# THE CLOCK TOWER: an iron cage round the game's glass, posts at its corners, bands at its foot, under the dial and
	# under the cornice, bars between, rivets; its legs on two tie beams across the hall
	r_c = tw * 0.34
	clock_y = ridge + 0.6 + r_c
	shaft_top = clock_y + r_c + 1
	string_y = clock_y - r_c - 0.65
	t_foot, tie_y = ridge - pitch * tw / 2 - 0.8, wall_h - 0.9
	e = tw / 2
	for sx in (-1, 1):
		for sz in (-1, 1):
			mbox(beam, sx * (e - 0.45), sx * (e + 0.25), t_foot, shaft_top, zt + sz * (e - 0.45), zt + sz * (e + 0.25), 0.06)
			mbox(beam, sx * (e - 0.6), sx * e, tie_y, t_foot + 0.3, zt + sz * (e - 0.6), zt + sz * e, 0.05)
	for sz in (-1, 1):
		z = zt + sz * (e - 0.3)
		mbox(beam, -hw + T - 0.05, hw - T + 0.05, tie_y - 0.3, tie_y + 0.3, z - 0.3, z + 0.3, 0.06)
	for grow, y0, y1 in ((0.2, ridge - pitch * e + 0.05, ridge - pitch * e + 0.55), (0.25, string_y - 0.3, string_y + 0.3),
			(0.25, shaft_top - 0.7, shaft_top), (0.5, shaft_top, shaft_top + 0.5)):
		mbox(beam, -e - grow, e + grow, y0, y1, zt - e - grow, zt + e + grow, 0.06)
	tf = (Face(0, 0, -(zt - e)), Face(math.pi, 0, -(zt + e)), Face(-math.pi / 2, e, -zt), Face(math.pi / 2, -e, -zt))
	for fi, face in enumerate(tf):
		t = mk()
		for u in (-e / 3, e / 3):
			lbox(t["Beam"], u - 0.12, u + 0.12, ridge - pitch * e + 0.55, string_y - 0.3, P0, 0.18, 0.02)
			if fi == 1:  # (the others have the game's dials)
				lbox(t["Beam"], u - 0.12, u + 0.12, string_y + 0.3, shaft_top - 0.7, P0, 0.18, 0.02)
		for v, g in ((string_y, 0.25), (shaft_top - 0.35, 0.25), (shaft_top + 0.25, 0.5)):
			rivets(t, [-e + 0.3 + (2 * e - 0.6) * i / 8 for i in range(9)], v, g + 0.02)
		face.put(out, t)

	# THE CONSERVATORY on the left: a stone foot, a balustrade before its glass, iron posts with round heads between,
	# its vault's ribs (the game's glass between), purlins, a ridge, a fan of bars at each end, rivets
	wf, wb, wo = Face(0, 0, -wz0), Face(math.pi, 0, -wz1), Face(-math.pi / 2, x1, -wzc)
	runs = ((wf, hw + 0.2, x1), (wb, -x1, -hw - 0.2), (wo, -w_len / 2, w_len / 2))
	rib_z = [wz0 - 0.25] + [wz0 + w_len * k / 6 for k in range(1, 6)] + [wz1 + 0.25]
	for face, u0, u1 in runs:
		t = mk()
		foot_courses(t, u0 - (0.3 if face is wb else 0), u1 + (0.3 if face is not wb else 0))
		lbox(t["Stone"], u0, u1, BASE, BASE + 0.18, -0.05, 0.36, 0.03)
		lbox(t["Stone"], u0, u1, BASE + 1.15, BASE + 1.38, -0.05, 0.4, 0.04)
		nb = max(2, rnd((u1 - u0) / 0.5))
		for k in range(nb):
			u = u0 + (u1 - u0) * (k + 0.5) / nb
			G.lat(t["Stone"], [(0.1, BASE + 0.18), (0.15, BASE + 0.35), (0.08, BASE + 0.62), (0.13, BASE + 0.88),
				(0.09, BASE + 1.15)], 8, u, 0.17)
		np_ = max(2, rnd((u1 - u0) / 2.4))
		us = [u0 + 0.3 + (u1 - u0 - 0.6) * k / np_ for k in range(np_ + 1)]
		for u in us:
			lbox(t["Stone"], u - 0.32, u + 0.32, BASE, BASE + 1.45, -0.05, 0.44, 0.04)
			post(t, u, BASE + 1.45, w_h, 0.36)
		rail(t, u0, u1, BASE + 1.45, BASE + 1.75, 0.3)
		# (the outer side's eave beam is the vault's main timber, by the ranks of item 25 and the owner's note of 2026-11-23:
		# deep and proud enough for every rib's foot to land on its top, a rivet on its face under each rib's middle)
		if face is wo:
			rail(t, u0, u1, w_h - 0.5, w_h, 0.8)
			for z in rib_z:
				rivet(t, z - wzc, w_h - 0.25, 0.8)
		else:
			rail(t, u0, u1, w_h - 0.35, w_h, 0.32)
		for ua, ub in zip(us, us[1:]):
			c, h = (ua + ub) / 2, (ub - ua) / 2 - 0.18
			sp = w_h - 0.5 - h
			G.sweep(t["Beam"], [[(c + (h - g) * math.cos(a), n, sp + (h - g) * math.sin(a)) for g, n in
				((0.0, P0), (0.16, P0), (0.16, 0.22), (0.0, 0.22))] for a in [math.pi * k / 10 for k in range(11)]])
		face.put(out, t)

	a_ = w_out / 2
	xm = hw + a_

	def ell(tt, g):
		return (xm + (a_ + 0.3 + g) * math.cos(tt), w_h + (w_rise + g) * math.sin(tt))

	# (ranks, item 25 and the owner's note of 2026-11-23: the two END ribs are the vault's main timbers, 0.5 wide and 0.65
	# deep; the ribs between them the middle rank, 0.34 wide and 0.5 deep, their inner face flush with the glass's; the
	# purlins run on the ribs' backs, 0.22 wide, 0.26 deep and proud of them by 0.11. Every rib stands on the outer eave
	# beam, whose top spans its foot (x 21.67 to 22.3). Each rivet sits where the purlin crosses a rib, on the purlin's
	# face (the middle ribs) or on the end rib's face over the purlin's end; the ridge, the crown purlin, wears its own)
	end_ribs = (rib_z[0], rib_z[-1])
	for z in rib_z:
		rw, g1 = (0.25, 0.5) if z in end_ribs else (0.17, 0.35)
		secs = []
		for k in range(25):
			tt = math.pi * k / 24
			(xa, ya), (xb, yb) = ell(tt, -0.15), ell(tt, g1)
			secs.append([(xa, -(z - rw), ya), (xb, -(z - rw), yb), (xb, -(z + rw), yb), (xa, -(z + rw), ya)])
		G.sweep(beam, secs)
		for k in (1, 2, 4, 5):
			x, y = ell(math.pi * k / 6, 0.5 if z in end_ribs else 0.46)
			c, s = math.cos(math.pi * k / 6), math.sin(math.pi * k / 6)
			G.stud(band, (x, -z, y), (c, 0, s), 0.15)
	for k in (1, 2, 4, 5):
		tt = math.pi * k / 6
		(xa, ya), (xb, yb) = ell(tt, 0.2), ell(tt, 0.46)
		mbar(beam, ((xa + xb) / 2, (ya + yb) / 2, wz0 - 0.4), ((xa + xb) / 2, (ya + yb) / 2, wz1 + 0.4), 0.22, 0.26)
	xr, yr = ell(math.pi / 2, 0.35)
	mbox(beam, xr - 0.25, xr + 0.25, yr - 0.1, yr + 0.28, wz0 - 0.5, wz1 + 0.5, 0.05)
	for z in rib_z[1:-1]:
		G.stud(band, (xr, -z, yr + 0.28), (0, 0, 1), 0.15)
	for z in end_ribs:
		mbox(beam, hw - 0.3, x1 + 0.8, w_h - 0.2, w_h + 0.2, z - 0.25, z + 0.25, 0.04)
		hub = (xm, w_h + 0.1, z)
		for k in range(1, 6):
			x, y = ell(math.pi * k / 6, 0.05)
			mbar(beam, hub, (x, y, z), 0.2, 0.2)
		G.stud(band, (xm, -(z - 0.1 if z < wzc else z + 0.1), w_h + 0.1), (0, 1 if z < wzc else -1, 0), 0.15)  # (on the spokes' face)

	# THE PORCH along the right wall: slates under the brick storey's top, a plate, rafters, a beam on five iron posts
	# with knee braces both ways and a brace to the wall, on stone pads; at the front post a jib with its hook
	z0, z1, lo_out, hi, slope = lean
	run = lo_out + 0.6
	tile_roof(roof, "z", (-hw - run, hi - slope * run + 0.18), (-hw, hi + 0.18), z0 - 0.5, z1 + 0.5, 0.35, mould=SLATE)
	ls = math.sqrt(1 + slope * slope)
	for z in (z0 - 0.35, z1 + 0.35):
		mbar(beam, (-hw - run - 0.05, hi - slope * run + 0.05, z), (-hw - 0.1, hi + 0.05 - slope * 0.1, z), 0.3, 0.5)
	px = -(hw + lo_out - 0.3)
	beam_y = hi - slope * (lo_out - 0.3) - 0.4
	raf = hi - 0.41
	mbox(beam, -hw - 0.35, -hw, raf - 0.6, raf - 0.16, z0 - 0.3, z1 + 0.3, 0.05)
	mbox(beam, px - 0.28, px + 0.28, beam_y - 0.28, beam_y + 0.28, z0 - 0.3, z1 + 0.3, 0.05)
	posts = [z0 + 0.3 + i * (z1 - z0 - 0.6) / 4 for i in range(5)]
	# (item 22, 2026-11-19: the knee braces' and the wall braces' heads ended square under the beam and the rafters, the
	# rafters stood between the posts. Now each head is cut on what it meets, a rivet on each knee brace's head, the
	# rafters line up with the posts, as era 3's)
	under_raf = lambda x: raf - 0.16 + slope * (x + hw)  # (a rafter's underside, x out from the wall)
	for i, z in enumerate(posts):
		mbox(stone, px - 0.55, px + 0.55, FLOOR - 0.4, FLOOR + 0.3, z - 0.55, z + 0.55, 0.08)
		mbox(beam, px - 0.25, px + 0.25, FLOOR + 0.3, beam_y - 0.28, z - 0.25, z + 0.25, 0.04)
		mbox(beam, px - 0.36, px + 0.36, FLOOR + 0.3, FLOOR + 0.6, z - 0.36, z + 0.36, 0.04)
		for dz in ((1.5,) if i == 0 else (-1.5,) if i == 4 else (-1.5, 1.5)):
			mbar_cut(beam, (px, beam_y - 1.7, z), (px, beam_y + 0.3, z + dz * 2.0 / 1.5), 0.24, 0.28,
				[((0, beam_y - 0.28, 0), (0, -1, 0))])
		wy = raf - slope * (lo_out - 1.6) - 0.2 - (beam_y - 1.1)
		mbar_cut(beam, (px, beam_y - 1.1, z), (px + 1.3 * 1.4, beam_y - 1.1 + wy * 1.4, z), 0.24, 0.28,
			[((px + 1.3, under_raf(px + 1.3), 0), (slope, -1, 0))])
		G.stud(band, (px - 0.27, -z, beam_y), (-1, 0, 0), 0.15)  # (one a post, on the beam over it: the knee braces' heads share it)
	n_r = 8  # (two rafters a bay, one over each post)
	for k in range(n_r + 1):
		z = z0 + 0.3 + (z1 - z0 - 0.6) * k / n_r
		mbar(beam, (-hw - run + 0.3, raf - slope * (run - 0.3), z), (-hw, raf, z), 0.22, 0.3)
	# (the jib: an arm out of the front post under the beam, a strut under it, a pulley, a chain and a hook)
	jz, jy = posts[0], beam_y - 0.7
	mbar(beam, (px - 0.2, jy, jz), (px - 3.2, jy, jz), 0.3, 0.36)
	mbar(beam, (px - 0.2, jy - 2.2, jz), (px - 2.7, jy - 0.1, jz), 0.22, 0.26)
	hx = px - 2.95
	pipe3(beam, [(hx, -jz + 0.13, jy - 0.35), (hx, -jz - 0.13, jy - 0.35)], 0.42, 0.0, 12)
	for k in range(5):
		ring(beam, (hx, -jz, jy - 0.8 - k * 0.42), 0.16, 0.05)
	pipe3(beam, [(hx, -jz, jy - 2.75), (hx, -jz, jy - 3.45)], 0.08, 0.0, 6)
	pipe3(beam, [(hx + 0.42 * math.cos(a), -jz, jy - 3.85 + 0.42 * math.sin(a))
		for a in [math.pi * (0.5 - 1.6 * k / 12) for k in range(13)]], 0.08, 0.0, 6)

	G.COL.update(paint)
	return [(f"GranaryBody4_{k}", out[k], (0, 0, 0), k, 35) for k in FIELDS if k not in alias and out[k].v]


def granary_silo4():
	# The slime-tech silo (the module stands it at its foot): a glass drum 6 across on a riveted iron deck 8 up, its
	# stilt frame of four posts on stone pads with ring beams and an X brace on each face, iron rings at the drum's foot,
	# middle and top, six straps between, gold rivets. The glass, the goo and the ribbed dome are the game's.
	sr, deck, top, e = 3.0, 8.0, 16.0, 3.1
	out, gold = new(), M()
	st, ir = out["Stone"], out["Iron"]
	for sx in (-1, 1):
		for sy in (-1, 1):
			G.cbox(st, (sx * e, sy * e, 0.3), (1.0, 1.0, 0.6), 0.08)
			G.cbox(ir, (sx * e, sy * e, (0.6 + deck) / 2), (0.55, 0.55, deck - 0.6), 0.04)
			G.cbox(ir, (sx * e, sy * e, 0.75), (0.75, 0.75, 0.3), 0.03)
			for z in (deck - 0.9, 1.2):
				G.stud(gold, (sx * (e + 0.28), sy * e, z), (sx, 0, 0), 0.12)
				G.stud(gold, (sx * e, sy * (e + 0.28), z), (0, sy, 0), 0.12)
	for k in range(4):
		a = G.TAU * k / 4
		c, s = math.cos(a), math.sin(a)
		for z0, z1 in ((1.0, 1.45), (deck - 0.75, deck - 0.3)):
			G.cbox(ir, (c * e, s * e, (z0 + z1) / 2), (0.36, 2 * e, z1 - z0), 0.03, a)
		f = e - 0.35
		for v0, v1 in ((1.55, deck - 0.85), (deck - 0.85, 1.55)):
			G.bar(ir, (c * e - s * f, s * e + c * f, v0), (c * e + s * f, s * e - c * f, v1), 0.2, 0.32)
		G.stud(gold, ((e + 0.15) * c, (e + 0.15) * s, (1.55 + deck - 0.85) / 2), (c, s, 0), 0.17)
	G.lathe(ir, [(0.0, deck - 0.3), (sr + 0.5, deck - 0.3), (sr + 0.5, deck + 0.05), (sr + 0.15, deck + 0.05)], 28)
	for y0, y1 in ((deck, deck + 0.6), (11.75, 12.05), (top - 0.6, top)):
		G.lathe(ir, [(sr - 0.05, y0), (sr + 0.16, y0 + 0.04), (sr + 0.16, y1 - 0.04), (sr - 0.05, y1)], 28)
	for k in range(6):
		a = G.TAU * (k + 0.5) / 6
		G.cbox(ir, ((sr + 0.07) * math.cos(a), (sr + 0.07) * math.sin(a), (deck + top) / 2), (0.16, 0.26, top - deck - 1.1),
			0.02, a)
	for y, n in ((deck + 0.3, 16), (top - 0.3, 16), (11.9, 12), (deck - 0.12, 16)):
		for k in range(n):
			a = G.TAU * (k + 0.25) / n
			r = sr + (0.5 if y < deck else 0.16)
			G.stud(gold, (r * math.cos(a), r * math.sin(a), y), (math.cos(a), math.sin(a), 0), 0.11)
	G.COL.setdefault("Gold", PAINT[4]["Gold"])
	return [("GranarySilo4_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v] + [
		("GranarySilo4_Gold", gold, (0, 0, 0), "Gold", 35)]


def pipe3(m, pts, r, bend=0.8, sides=10):
	# a round pipe along a path of points (Blender's axes), its corners bent round `bend`
	from mathutils import Vector
	pts = [Vector(p) for p in pts]
	path = [pts[0]]
	for a, p, b in zip(pts, pts[1:], pts[2:]):
		if bend <= 0:
			path.append(p)
			continue
		u, v = (a - p), (b - p)
		k = min(bend, u.length / 2, v.length / 2)
		s0, s1 = p + u.normalized() * k, p + v.normalized() * k
		for i in range(6):
			q = i / 5
			path.append(s0 * (1 - q) ** 2 + p * 2 * q * (1 - q) + s1 * q * q)
	path.append(pts[-1])
	t0 = (path[1] - path[0]).normalized()
	n = t0.cross(Vector((0, 0, 1)) if abs(t0.z) < 0.9 else Vector((1, 0, 0))).normalized()
	rings = []
	for k, p in enumerate(path):
		tg = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
		n = (n - tg * n.dot(tg)).normalized()
		b = tg.cross(n)
		i0 = m.add([tuple(p + r * (math.cos(G.TAU * i / sides) * n + math.sin(G.TAU * i / sides) * b)) for i in range(sides)])
		rings.append(list(range(i0, i0 + sides)))
	for a, b in zip(rings, rings[1:]):
		G.bridge(m, a, b, sides)
	m.f.append(tuple(reversed(rings[0])))
	m.f.append(tuple(rings[-1]))


def collar(m, p, q, r, length=0.24, sides=10):
	# a flange round a pipe at p, the pipe running towards q
	from mathutils import Vector
	p, q = Vector(p), Vector(q)
	tg = (q - p).normalized()
	pipe3(m, [tuple(p - tg * length / 2), tuple(p + tg * length / 2)], r, 0.0, sides)


def granary_pipes4():
	# The slime-tech copper pipes, in the hall's own axes (the module holds them at the front wall's foot): the goo
	# leaves each silo through its dome's finial up a short riser into ONE main pipe over the row, level with the
	# ridge; past the first silo it turns square to the hall and drops into the right slope just inside the back
	# gable. Brass flanges on the finials, bands on the tees, clamps along the runs, a boot where it goes through the
	# slates.
	# (the owner, 2026-11-19: "điều chỉnh vị trí và hướng đi của các ống đồng nối giữa các silo và căn nhà ... suy nghĩ
	# nên kết nối thế nào cho đẹp và hợp lý chứ không phải cứ có ống đồng là được". Before, a pipe ran slantwise from
	# the first silo to the roof, each silo's arched over onto the next, two arched out of the roof and back into it by
	# the tower and one from the eave onto the porch's roof: they joined nothing)
	# THE PLUMBER'S RUN (the owner, 2026-11-23: "các ống đồng phải kết nối trực tiếp vào đỉnh hoặc thân của silo thay vì
	# chỉ chạm vào đỉnh nhọn của silo"; landmark-build item 24): the finials are no ports. Each silo's port is a gold
	# flange on the BODY of its top ring (a plain cylinder 3.16 round, 15.4 to 16.0 up) on the side that faces the hall;
	# a pipe leaves it level 0.7 toward the hall, an elbow, and rises plumb 3.3 to ONE main along the row (r 0.36; the
	# second and third silos' branches 0.28 tee into it under a band), square elbows covered by balls. The main runs level
	# at 19.0 to x -7.5, past the third silo's dome, turns square to the hall and drops plumb through a boot (a gold
	# collar sunk across the slope) into the right slope 1.0 inside the back gable. Each pipe has its job: the silos'
	# goo to the hall's loft. Ends: port flange (silo ring body) to boot collar (slate roof), nothing on a finial.
	cu, gold = M(), M()
	ridge, pitch = 13.6 + 7.4, 7.4 / 12.0
	silo_x, silo_z = (-23.2, -16.6, -10.0), 26.8  # the module's SILOS_4
	ring_r, port = 3.16, 15.7  # the silo's top ring and the height of its port
	zr, main = 23.1, 19.0  # the risers' and the main's line: clear of the dome (face 23.64) and of the gable's barge boards (23.03)
	xe, ze = -7.5, 21.0  # where the main turns to the hall and where it drops
	R, rb = 0.36, 0.28  # the main's radius and a branch's

	def B(x, y, z):
		return (x, -z, y)

	def ball(p, rad):
		G.ball(gold, B(*p), rad)

	roof = ridge - pitch * abs(xe) + 0.05
	z_in = silo_z - ring_r + 0.3  # (the pipe starts inside the ring's body)
	pipe3(cu, [B(silo_x[0], port, z_in), B(silo_x[0], port, zr), B(silo_x[0], main, zr), B(xe, main, zr), B(xe, main, ze),
		B(xe, roof - 0.35, ze)], R, 0.0)
	for p in ((silo_x[0], port, zr), (silo_x[0], main, zr), (xe, main, zr), (xe, main, ze)):
		ball(p, R * 1.3)
	for x in silo_x[1:]:
		pipe3(cu, [B(x, port, z_in), B(x, port, zr), B(x, main, zr)], rb, 0.0)
		ball((x, port, zr), rb * 1.3)
		collar(gold, B(x, main, zr), B(x + 1, main, zr), R * 1.5, 0.3)  # (the band on the tee)
	for x, rr in zip(silo_x, (R, rb, rb)):
		collar(gold, B(x, port, silo_z - ring_r), B(x, port, zr), rr * 1.8, 0.3)  # (the port's flange on the ring's body)
		collar(gold, B(x, port + 1.7, zr), B(x, main, zr), rr * 1.45, 0.25)  # (a clamp on the riser)
	for x in ((silo_x[0] + silo_x[1]) / 2, (silo_x[1] + silo_x[2]) / 2, (silo_x[2] + xe) / 2):
		collar(gold, B(x, main, zr), B(x + 1, main, zr), R * 1.4, 0.25)
	collar(gold, B(xe, main, (zr + ze) / 2), B(xe, main, ze), R * 1.4, 0.25)
	collar(gold, B(xe, (main + roof) / 2 + 0.6, ze), B(xe, roof, ze), R * 1.4, 0.25)
	collar(gold, B(xe, roof, ze), B(xe, main, ze), 0.62, 0.9)  # (the boot, sunk across the slope)
	G.COL.setdefault("Copper", (0.77, 0.44, 0.26))
	G.COL.setdefault("Gold", PAINT[4]["Gold"])
	return [("GranaryPipes4_Copper", cu, (0, 0, 0), "Copper", 35), ("GranaryPipes4_Gold", gold, (0, 0, 0), "Gold", 35)]


# ---------------------------------------------------------------- the capital's moulds (era 5: the Granary's, the Kitchen's)
# (made once, called with each house's numbers: a cluster two houses share is a mould, landmark-build 3a)


def cl_pilaster(t, u, v0, v1, w=0.8, n1=0.3, sharp=False):
	# a marble pilaster on a face: a moulded foot, the shaft, a golden capital under its abacus (`sharp`: unchamfered
	# boxes, 12 triangles each, where a body's budget is tight)
	k = 0.0 if sharp else 1.0
	lbox(t["Beam"], u - w / 2 - 0.12, u + w / 2 + 0.12, v0, v0 + 0.45, -0.02, n1 + 0.1, 0.05 * k)
	lbox(t["Beam"], u - w / 2, u + w / 2, v0 + 0.45, v1 - 0.5, -0.02, n1, 0.04 * k)
	lbox(t["Gold"], u - w / 2 - 0.12, u + w / 2 + 0.12, v1 - 0.5, v1 - 0.14, -0.02, n1 + 0.1, 0.05 * k)
	lbox(t["Gold"], u - w / 2 - 0.2, u + w / 2 + 0.2, v1 - 0.14, v1, -0.02, n1 + 0.16, 0.03 * k)


def cl_entablature(t, u0, u1, v, deep=0.0, dentil=1.1, ch=0.02):
	# 1.35 high from v: an architrave, a golden line, the frieze, small blocks (`dentil` apart) under a cornice with a
	# golden edge; `deep` brings it out over columns
	lbox(t["Beam"], u0, u1, v, v + 0.4, -0.05, deep + 0.3, 0.03)
	lbox(t["Gold"], u0, u1, v + 0.4, v + 0.55, -0.05, deep + 0.36, 0.02)
	lbox(t["Wall"], u0, u1, v + 0.55, v + 0.95, -0.05, deep + 0.22)
	k = max(2, rnd((u1 - u0) / dentil))
	for i in range(k + 1):
		u = u0 + 0.2 + (u1 - u0 - 0.4) * i / k
		lbox(t["Beam"], u - 0.13, u + 0.13, v + 0.72, v + 0.95, deep + 0.2, deep + 0.55, ch)
	lbox(t["Beam"], u0 - 0.15, u1 + 0.15, v + 0.95, v + 1.27, -0.05, deep + 0.65, 0.05)
	lbox(t["Gold"], u0 - 0.15, u1 + 0.15, v + 1.27, v + 1.35, -0.05, deep + 0.55, 0.02)


def cl_column(beam, gold, x, z, y0, y1, r=0.6, sides=16, ch=0.05):
	# a round marble column in the module's axes: a square plinth, a golden torus, the shaft narrowing a little,
	# a golden capital and its abacus (`ch` the plinth's and abacus's chamfer: 0 for a cheaper column)
	X, Y = x, -z
	mbox(beam, x - r - 0.25, x + r + 0.25, y0, y0 + 0.32, z - r - 0.25, z + r + 0.25, ch)
	G.lat(gold, [(r + 0.22, y0 + 0.32), (r + 0.26, y0 + 0.45), (r + 0.12, y0 + 0.58), (r, y0 + 0.62)], sides, X, Y)
	G.lat(beam, [(r, y0 + 0.6), (r * 1.02, y0 + (y1 - y0) * 0.35), (r * 0.88, y1 - 0.85)], sides, X, Y)
	G.lat(gold, [(r * 0.86, y1 - 0.9), (r * 0.95, y1 - 0.72), (r * 1.25, y1 - 0.48), (r * 1.4, y1 - 0.3)], sides, X, Y)
	mbox(gold, x - r * 1.45, x + r * 1.45, y1 - 0.32, y1, z - r * 1.45, z + r * 1.45, ch and 0.04)


def cl_balustrade(t, u0, u1, v0, n=0.0, h=1.4, posts=2.8, step=0.5, sides=6, cheap=False):
	# a marble balustrade on a face: a foot rail, lathed balusters (`step` apart, `sides` round), a rail with a golden
	# line, posts with golden balls (`cheap`: square posts and coarser balls, for a long run on a phone's budget)
	pc = 0.0 if cheap else 0.04
	lbox(t["Beam"], u0, u1, v0, v0 + 0.2, n - 0.22, n + 0.22, 0.0 if cheap else 0.03)
	lbox(t["Beam"], u0, u1, v0 + h - 0.22, v0 + h, n - 0.26, n + 0.26, pc)
	lbox(t["Gold"], u0, u1, v0 + h - 0.02, v0 + h + 0.05, n - 0.14, n + 0.14)
	b0, b1 = v0 + 0.2, v0 + h - 0.22
	k = max(2, rnd((u1 - u0) / step))
	prof = [(0.08, b0), (0.15, b0 + (b1 - b0) * 0.3), (0.07, b0 + (b1 - b0) * 0.7), (0.1, b0 + (b1 - b0) * 0.88),
		(0.08, b1)]
	if cheap:
		prof = [(0.1, b0), (0.15, b0 + (b1 - b0) * 0.3), (0.07, b0 + (b1 - b0) * 0.75), (0.09, b1)]
	for i in range(k):
		u = u0 + (u1 - u0) * (i + 0.5) / k
		G.lat(t["Wall"], prof, sides, u, n)
	np_ = max(1, rnd((u1 - u0) / posts))
	for i in range(np_ + 1):
		u = u0 + 0.25 + (u1 - u0 - 0.5) * i / np_
		lbox(t["Beam"], u - 0.25, u + 0.25, v0, v0 + h + 0.08, n - 0.3, n + 0.3, pc)
		G.ball(t["Gold"], (u, n, v0 + h + 0.3), 0.2, *((6, 3) if cheap else (8, 4)))


def granary5():
	# era 5 (LOOKS[5] of Granary.luau), remodelled 2026-11-19 on its four-side sheet (views/granary_views_era5.webp,
	# docs/areas/village-v2/granary-remodel.md "Era 5"): a white marble hall on a moulded foot; four giant columns before
	# the front under a deep entablature and a pediment with blue raking cornices and golden acroteria; the great door's
	# round arch in a moulded ring with a golden keystone, its blue leaves open inwards; pilasters and the entablature
	# round the sides and the back, the back door under a golden hood; blue tiles under a golden ridge and a balustrade
	# along it behind the tower; the clock tower's marble shaft with columns at its corners; the drum of a second dome on
	# the right slope; the wing's pavilion on the left under its own pediment; the porch's arcade on five columns along
	# the right. The windows are the owner's (Window_Marble); the domes, the crest, the portico, the turrets and the silos
	# (granary_silo5) are the game's.
	hw, d, wall_h, rise, over = 12.0, 22.0, 12.8, 6.5, 1.0
	ridge, pitch = wall_h + rise, rise / hw
	dw, door_top = 10.0, BASE + 8.6
	R = dw / 2  # a round arch (the module's straight cuts lie inside it)
	spring = door_top - R
	t_roof = 0.6
	drop = t_roof * math.sqrt(1 + pitch * pitch)
	w_out, w_len, w_h, w_rise = 9.0, 16.0, 9.4, 3.2  # the module's LOOKS[5].wing
	wz0, wz1 = 1.6, 1.6 + w_len
	wzc, x1, xm = (wz0 + wz1) / 2, hw + w_out, hw + w_out / 2
	zt, tw = 6.5, 9.0  # the module's ZT_5 and LOOKS[5].tower
	lean = (1.0, 21.0, 6.6, 9.4, 0.32)  # the module's LEAN_5
	dx, dz, d_top, d_r = -5.5, 15.0, 20.8, 3.9  # the module's DOME_5: the second dome's drum
	ent = 11.05  # the entablature round the hall, to 12.4: on the eave sides its cornice lies in the roof's slab
	eave_x = hw + over
	eave_y = ridge - pitch * eave_x

	paint = PAINT[5]
	alias, first = {}, {}
	for k in FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in FIELDS}

	out = mk()
	stone, wallm, beam, gold, roof = out["Stone"], out["Wall"], out["Beam"], out["Gold"], out["Roof"]

	pilaster, entablature = cl_pilaster, cl_entablature

	def foot(t, u0, u1):
		# the moulded marble foot: two courses of blocks under a cap
		courses(t["Stone"], u0, u1, 0, BASE, -0.05, 0.32, 2, 2.4)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, BASE, BASE + 0.22, -0.05, 0.4, 0.05)

	def column(x, z, y0, y1, r=0.6, sides=16):
		cl_column(beam, gold, x, z, y0, y1, r, sides)

	balustrade = cl_balustrade

	def pediment(t, base_v, corners):
		# a gable end's field over its entablature, its top under the roof's slab; the raking cornice under the verge, a
		# blue band on a golden edge, a golden fascia on the slab's end; golden acroteria at the apex (and the feet)
		ux = (ridge - drop - base_v) / pitch
		G.prism(t["Wall"], [(-ux, base_v), (ux, base_v), (0, ridge - drop)], -T, 0.0)
		for s in (-1, 1):
			G.bar(t["Roof"], (s * hw, 0.5, wall_h - drop - 0.35), (0, 0.5, ridge - drop - 0.35), 0.9, 0.7)
			G.bar(t["Gold"], (s * hw, 0.52, wall_h - drop - 0.74), (0, 0.52, ridge - drop - 0.74), 0.94, 0.12)
			G.bar(t["Gold"], (s * eave_x, over + 0.03, eave_y - drop / 2), (0, over + 0.03, ridge - drop / 2), 0.07,
				drop + 0.08)
			if corners:
				lbox(t["Gold"], s * (hw + 0.2) - 0.32, s * (hw + 0.2) + 0.32, base_v, base_v + 0.45, 1.2, 1.8, 0.04)
				G.ball(t["Gold"], (s * (hw + 0.2), 1.5, base_v + 0.75), 0.32, 8, 5)
		lbox(t["Gold"], -0.4, 0.4, ridge - 0.2, ridge + 0.45, 0.35, 1.15, 0.04)
		G.ball(t["Gold"], (0, 0.75, ridge + 0.8), 0.36, 8, 5)

	F = faces(hw, d, 0.0)  # front, back, left, right

	# the core of the foot under the floors of the hall and the wing
	mbox(stone, -hw - 0.2, hw + 0.2, 0, BASE - 0.02, -0.2, d + 0.2)
	mbox(stone, hw, x1 + 0.3, 0, BASE - 0.02, wz0 - 0.3, wz1 + 0.3)

	# the dock before the door (the leaves open inwards, so it is shallow) and its step
	dock_d, dock_hw = 3.6, dw / 2 + 1.5
	mbox(stone, -dock_hw + 0.12, dock_hw - 0.12, 0, BASE - 0.1, -dock_d + 0.12, 0)
	t = mk()
	courses(t["Stone"], -dock_hw, dock_hw, 0, BASE - 0.14, -0.4, 0, 2, 2.2)
	Face(0, 0, dock_d).put(out, t)
	for ang, x in ((-math.pi / 2, dock_hw), (math.pi / 2, -dock_hw)):
		t = mk()
		courses(t["Stone"], -dock_d / 2 + 0.4, dock_d / 2 - 0.4, 0, BASE - 0.14, -0.4, 0, 2, 1.8)
		Face(ang, x, dock_d / 2).put(out, t)
	for i in range(4):
		for j in range(2):
			mbox(stone, -dock_hw + i * dock_hw / 2, -dock_hw + (i + 1) * dock_hw / 2, BASE - 0.14, BASE,
				-dock_d + j * dock_d / 2, -dock_d + (j + 1) * dock_d / 2, 0.05)
	sw = dock_hw - 0.5
	for i in range(3):
		mbox(stone, -sw + i * sw * 2 / 3, -sw + (i + 1) * sw * 2 / 3, 0, 0.8, -dock_d - 1.2, -dock_d, 0.08)

	# THE FRONT: the wall round the great door's round arch, the foot, the deep entablature over four giant columns on
	# pedestals, the pediment; the door's moulded ring, its jambs with golden imposts, a golden keystone
	t = mk()
	arch_wall(t["Wall"], dw / 2, hw, spring, R, BASE, ent + 1.35)
	foot(t, -hw - 0.3, -dock_hw)
	foot(t, dock_hw, hw + 0.3)
	entablature(t, -hw - 0.5, hw + 0.5, ent, 1.35)
	pediment(t, ent + 1.35, True)
	for s in (-1, 1):
		pilaster(t, s * (dw / 2 + 0.45), BASE, spring, 0.9, 0.35)
	ring_band(t["Beam"], dw / 2, spring, R, 0.0, 0.85, -0.02, 0.36)
	ring_band(t["Gold"], dw / 2, spring, R, 0.85, 1.05, -0.02, 0.42)
	G.prism(t["Gold"], [(-0.5, door_top - 0.25), (0.5, door_top - 0.25), (0.75, door_top + 1.15), (-0.75, door_top + 1.15)],
		-0.02, 0.6)
	F[0].put(out, t)
	for s in (-1, 1):
		for x in (7.4, 10.9):
			mbox(beam, s * x - 0.95, s * x + 0.95, 0, BASE + 0.25, -1.8, 0.1, 0.06)
			mbox(gold, s * x - 1.0, s * x + 1.0, BASE + 0.25, BASE + 0.33, -1.85, 0.12, 0.02)
			column(s * x, -0.85, BASE + 0.33, ent, 0.6)

	# the leaves, swung open past square into the hall: a round head to the arch's line, golden panel mouldings, a ring
	leaf_w = dw / 2 - 0.06

	def leaf_top(u):
		x = dw / 2 - u  # the shut leaf's point `u` from its hinge
		return spring + math.sqrt((R - 0.12) ** 2 - x * x) if abs(x) < R - 0.12 else spring

	for s in (-1, 1):
		t = mk()
		head = [(leaf_w * (8 - j) / 8 + 0.03 * j / 8, 0.0) for j in range(9)]
		outline = [(0.03, BASE + 0.04), (leaf_w, BASE + 0.04)] + [(u, max(BASE + 0.5, leaf_top(u))) for u, _ in head]
		G.prism(t["Door"], outline, -0.13, 0.13)
		for v in (BASE + 1.1, spring - 0.3):
			lbox(t["Gold"], 0.3, leaf_w - 0.3, v - 0.08, v + 0.08, -0.17, 0.17)
		for u in (0.38, leaf_w - 0.38):
			lbox(t["Gold"], u - 0.08, u + 0.08, BASE + 1.1, spring - 0.3, -0.17, 0.17)
		for n in (-0.17, 0.17):
			ring(t["Gold"], (leaf_w - 0.55, n, BASE + 3.4))
		Face(math.radians(s * 10 - 90), s * dw / 2, -(T + 0.2)).put(out, t)

	# THE BACK: pilasters between the owner's four windows and by the small door, the entablature, the pediment (the
	# owner's windows in it); the door's two leaves shut on the wall in a marble surround under a golden hood
	t = mk()
	wall(t["Wall"], -hw, hw, BASE, ent + 1.35)
	foot(t, -hw - 0.3, hw + 0.3)
	for s in (-1, 1):
		for u, w in ((hw - 0.45, 0.9), (7.25, 0.8), (2.95, 0.8)):
			pilaster(t, s * u, BASE + 0.22, ent, w)
	entablature(t, -hw - 0.15, hw + 0.15, ent)
	pediment(t, ent + 1.35, False)
	bd_w, bd_h = 2.8, 4.8
	for s in (-1, 1):
		a, b = sorted((s * 0.03, s * bd_w / 2))
		lbox(t["Door"], a, b, BASE + 0.22, BASE + bd_h, 0, 0.14, 0.02)
		cu = s * bd_w / 4
		for v in (BASE + 1.0, BASE + bd_h - 0.6):
			lbox(t["Gold"], cu - 0.45, cu + 0.45, v - 0.06, v + 0.06, 0.1, 0.2)
		for uu in (cu - 0.45, cu + 0.45):
			lbox(t["Gold"], uu - 0.06, uu + 0.06, BASE + 1.0, BASE + bd_h - 0.6, 0.1, 0.2)
		G.ball(t["Gold"], (s * 0.25, 0.2, BASE + 2.7), 0.1, 6, 3)
		pilaster(t, s * (bd_w / 2 + 0.35), BASE + 0.22, BASE + bd_h + 0.2, 0.55, 0.25)
	hb = BASE + bd_h + 0.55
	lbox(t["Beam"], -bd_w / 2 - 0.8, bd_w / 2 + 0.8, BASE + bd_h + 0.2, hb, -0.02, 0.5, 0.04)
	secs = []
	for k in range(13):
		c, sn = math.cos(math.pi * k / 12), math.sin(math.pi * k / 12)
		secs.append([(1.7 * c, -0.02, hb + 0.6 * sn), (1.95 * c, -0.02, hb + 0.85 * sn + 0.05),
			(1.95 * c, 0.48, hb + 0.85 * sn + 0.05), (1.7 * c, 0.48, hb + 0.6 * sn)])
	G.sweep(t["Gold"], secs)
	G.prism(t["Wall"], [(1.7 * math.cos(math.pi * k / 12), hb + 0.6 * math.sin(math.pi * k / 12)) for k in range(13)],
		-0.02, 0.3)
	F[1].put(out, t)

	# THE SIDES: pilasters at the bays (on the left none where the wing stands before it), the entablature, the foot;
	# the left wall open into the wing as the module's
	bay_z = [0.45 + i * (d - 0.9) / 6 for i in range(7)]
	for face, sg in ((F[2], 1), (F[3], -1)):
		t = mk()
		holes = ((wz0 + T - d / 2, wz1 - T - d / 2, BASE, w_h - 0.8),) if sg > 0 else ()
		wall(t["Wall"], -d / 2, d / 2, BASE, wall_h - 0.1, holes)
		for z in bay_z:
			if not (sg > 0 and wz0 - 0.5 < z < wz1 + 0.5):
				pilaster(t, sg * (z - d / 2), BASE + 0.22, ent, 0.8)
		entablature(t, -d / 2 - 0.15, d / 2 + 0.15, ent)
		if sg > 0:
			foot(t, -d / 2 - 0.3, wz0 - d / 2 - 0.3)
			foot(t, wz1 - d / 2 + 0.3, d / 2 + 0.3)
		else:
			foot(t, -d / 2 - 0.3, d / 2 + 0.3)
		face.put(out, t)

	# THE ROOF: blue tiles past the pediments by the overhang, a golden fascia along each eave, a golden ridge roll; a
	# balustrade on a marble plinth along the ridge behind the tower
	rows = max(6, rnd(math.hypot(eave_x, ridge - eave_y) / 0.85))
	for s in (-1, 1):
		tiled(roof, "z", (s * eave_x, eave_y), (0, ridge), -over, d + over, rows, t_roof, 0.12)
		mbar(gold, (s * (eave_x + 0.03), eave_y - drop / 2, -over), (s * (eave_x + 0.03), eave_y - drop / 2, d + over), 0.07,
			drop + 0.08)
	roll(gold, (0, over + 0.05, ridge + 0.12), (0, -(d + over + 0.05), ridge + 0.12), 0.26)
	zb0, zb1 = zt + tw / 2 + 0.7, d - 0.3
	mbox(beam, -0.55, 0.55, ridge - 0.35, ridge + 0.3, zb0, zb1, 0.05)
	t = mk()
	balustrade(t, -(zb1 - zb0) / 2, (zb1 - zb0) / 2, ridge + 0.3, 0.0, 1.3)
	Face(-math.pi / 2, 0.0, -(zb0 + zb1) / 2).put(out, t)

	# THE CLOCK TOWER: its marble shaft round the module's, a string course over the ridge, a column at each corner up to
	# a golden band and the cornice; its legs on two tie beams across the hall
	r_c = tw * 0.27
	clock_y = ridge + 0.6 + r_c
	shaft_top = clock_y + r_c + 1
	string_y = clock_y - r_c - 0.65
	t_foot, tie_y = ridge - pitch * tw / 2 - 0.8, wall_h - 0.9
	e = tw / 2
	for face in (Face(0, 0, -(zt - e)), Face(math.pi, 0, -(zt + e)), Face(-math.pi / 2, e, -zt), Face(math.pi / 2, -e, -zt)):
		t = mk()
		wall(t["Wall"], -e, e, t_foot, shaft_top, (), -0.3, 0.0)
		face.put(out, t)
	for grow, y0, y1, m in ((0.3, string_y - 0.3, string_y + 0.3, beam), (0.36, string_y + 0.3, string_y + 0.4, gold),
			(0.25, shaft_top - 0.5, shaft_top - 0.02, gold), (0.6, shaft_top - 0.02, shaft_top + 0.55, beam)):
		mbox(m, -e - grow, e + grow, y0, y1, zt - e - grow, zt + e + grow, 0.04)
	for sx in (-1, 1):
		for sz in (-1, 1):
			column(sx * (e + 0.05), zt + sz * (e + 0.05), string_y + 0.4, shaft_top - 0.5, 0.4, 12)
			mbox(beam, sx * (e - 0.6), sx * e, tie_y, t_foot + 0.3, zt + sz * (e - 0.6), zt + sz * e, 0.05)
	for sz in (-1, 1):
		z = zt + sz * (e - 0.3)
		mbox(beam, -hw + T - 0.05, hw - T + 0.05, tie_y - 0.3, tie_y + 0.3, z - 0.3, z + 0.3, 0.06)

	# THE SECOND DOME's drum on the right slope: marble, pilasters from the roof, golden-framed lit panes on its outer
	# half, a moulded cornice and a lid (the dome is the game's RoyalDome)
	X, Y = dx, -dz
	G.lat(wallm, [(d_r, ridge - pitch * (abs(dx) + d_r) - 0.3), (d_r, d_top - 0.6)], 28, X, Y)
	G.lat(beam, [(d_r - 0.1, d_top - 0.6), (d_r + 0.3, d_top - 0.5), (d_r + 0.42, d_top - 0.12), (d_r + 0.15, d_top),
		(0.0, d_top)], 28, X, Y)
	G.lat(gold, [(d_r + 0.01, d_top - 0.95), (d_r + 0.1, d_top - 0.9), (d_r + 0.1, d_top - 0.7), (d_r + 0.01, d_top - 0.65)],
		28, X, Y)
	for k in range(8):
		a = G.TAU * k / 8
		c, sn = math.cos(a), math.sin(a)
		y_low = ridge - pitch * abs(dx + d_r * c) - 0.2
		G.cbox(beam, (X + (d_r + 0.12) * c, Y + (d_r + 0.12) * sn, (y_low + d_top - 0.6) / 2), (0.24, 0.55, d_top - 0.6 - y_low),
			0.03, a)
		a = G.TAU * (k + 0.5) / 8
		c, sn = math.cos(a), math.sin(a)
		if ridge - pitch * abs(dx + d_r * c) < d_top - 3.4:
			ya, yb = d_top - 3.0, d_top - 1.1
			G.cbox(gold, (X + (d_r + 0.03) * c, Y + (d_r + 0.03) * sn, (ya + yb) / 2), (0.08, 1.25, yb - ya + 0.25), 0.01, a)
			G.cbox(out["Glass"], (X + (d_r + 0.07) * c, Y + (d_r + 0.07) * sn, (ya + yb) / 2), (0.06, 1.0, yb - ya), 0.01, a)

	# THE WING's pavilion on the left: marble walls with pilasters and an entablature (its cornice in its eave's slab),
	# a pediment to the front and the back, blue tiles with a golden ridge and fascia; open to the hall
	pw = w_rise / (w_out / 2)
	ow, w_t = 0.6, 0.5
	drop_w = w_t * math.sqrt(1 + pw * pw)
	ridge_w = w_h + w_rise
	w_ent = 7.4
	for face, sgn in ((Face(0, 0, -wz0), 1), (Face(math.pi, 0, -wz1), -1)):
		t = mk()
		ua, ub = sorted((sgn * hw, sgn * x1))
		uc = sgn * xm
		wall(t["Wall"], ua, ub, BASE, w_h)
		G.prism(t["Wall"], [(ua, w_h - 0.1), (ub, w_h - 0.1), (uc, ridge_w - drop_w)], -T, 0.0)
		foot(t, ua - (0.3 if sgn < 0 else 0.0), ub + (0.3 if sgn > 0 else 0.0))
		for u in (ua + 0.45, ub - 0.45):  # (the owner's window in the middle, the banners either side of it)
			pilaster(t, u, BASE + 0.22, w_ent, 0.8)
		entablature(t, ua, ub, w_ent)
		for ue in (ua, ub):
			G.bar(t["Roof"], (ue, 0.3, w_h - drop_w - 0.25), (uc, 0.3, ridge_w - drop_w - 0.25), 0.55, 0.5)
			G.bar(t["Gold"], (ue, 0.32, w_h - drop_w - 0.52), (uc, 0.32, ridge_w - drop_w - 0.52), 0.58, 0.1)
			G.bar(t["Gold"], (ue, ow + 0.03, w_h - drop_w / 2), (uc, ow + 0.03, ridge_w - drop_w / 2), 0.07, drop_w + 0.06)
		G.ball(t["Gold"], (uc, 0.4, ridge_w + 0.35), 0.28, 8, 5)
		face.put(out, t)
	t = mk()
	wall(t["Wall"], -w_len / 2, w_len / 2, BASE, w_h - 0.1)
	foot(t, -w_len / 2 - 0.3, w_len / 2 + 0.3)
	for i in range(5):
		pilaster(t, -w_len / 2 + 0.45 + i * (w_len - 0.9) / 4, BASE + 0.22, w_ent, 0.8)
	entablature(t, -w_len / 2 - 0.15, w_len / 2 + 0.15, w_ent)
	# a small pediment over the middle bays, its roof running back into the wing's slope
	pb, ph, pa = w_ent + 1.35, 4.3, w_ent + 1.35 + 4.3 * 0.62
	G.prism(t["Wall"], [(-ph + 0.3, pb), (ph - 0.3, pb), (0, pa - 0.1)], -3.4, 0.0)
	for s in (-1, 1):
		G.bar(t["Roof"], (s * ph, -1.45, pb + 0.05), (0, -1.45, pa + 0.2), 3.9, 0.45)
		G.bar(t["Gold"], (s * ph, 0.47, pb - 0.12), (0, 0.47, pa + 0.03), 0.1, 0.4)
		G.ball(t["Gold"], (s * (ph - 0.2), 0.3, pb + 0.35), 0.24, 8, 4)
	G.ball(t["Gold"], (0, 0.3, pa + 0.7), 0.3, 8, 5)
	Face(-math.pi / 2, x1, -wzc).put(out, t)
	rows_w = max(4, rnd(math.hypot(w_out / 2, w_rise) / 0.85))
	for xe, ye in ((x1 + ow, w_h - pw * ow), (hw + 0.05, w_h - pw * 0.05)):
		tiled(roof, "z", (xe, ye), (xm, ridge_w), wz0 - ow, wz1 + ow, rows_w, w_t, 0.1)
	roll(gold, (xm, -(wz0 - ow - 0.05), ridge_w + 0.1), (xm, -(wz1 + ow + 0.05), ridge_w + 0.1), 0.2)
	mbar(gold, (x1 + ow + 0.03, w_h - pw * ow - drop_w / 2, wz0 - ow), (x1 + ow + 0.03, w_h - pw * ow - drop_w / 2, wz1 + ow),
		0.07, drop_w + 0.06)

	# THE PORCH along the right wall: blue tiles from under the hall's eave, golden edges, a plate and rafters; five
	# marble columns on stone pads, and between each two a round arch in a marble wall with a ring and a golden
	# keystone, under an entablature along the posts
	z0, z1, lo_out, hi, slope = lean
	run = lo_out + 0.6
	tiled(roof, "z", (-hw - run, hi - slope * run + 0.18), (-hw, hi + 0.18), z0 - 0.5, z1 + 0.5, 6, 0.35, 0.1)
	mbar(gold, (-hw - run - 0.03, hi - slope * run, z0 - 0.5), (-hw - run - 0.03, hi - slope * run, z1 + 0.5), 0.07, 0.42)
	for z in (z0 - 0.5, z1 + 0.5):
		mbar(gold, (-hw - run, hi - slope * run, z), (-hw - 0.1, hi - slope * 0.1, z), 0.07, 0.42)
	px = -(hw + lo_out - 0.3)
	beam_y = hi - slope * (lo_out - 0.3) - 0.4
	top = beam_y - 0.25
	raf = hi - 0.41
	mbox(beam, -hw - 0.35, -hw, raf - 0.6, raf - 0.16, z0 - 0.3, z1 + 0.3, 0.05)
	posts = [z0 + 0.3 + i * (z1 - z0 - 0.6) / 4 for i in range(5)]
	for z in posts:
		mbox(stone, px - 0.75, px + 0.75, 0, FLOOR + 0.3, z - 0.75, z + 0.75, 0.06)
		column(px, z, FLOOR + 0.3, top, 0.45, 12)
	n_r = rnd((z1 - z0) / 1.9)
	for k in range(n_r + 1):
		z = z0 + 0.15 + (z1 - z0 - 0.3) * k / n_r
		mbar(beam, (-hw - run + 0.4, raf - slope * (run - 0.4), z), (-hw, raf, z), 0.22, 0.3)
	zc = (z0 + z1) / 2
	t = mk()
	for za, zb in zip(posts, posts[1:]):
		ua, ub = sorted((zc - za, zc - zb))
		uc, half = (ua + ub) / 2, (ub - ua) / 2 - 0.45
		sp = top - half - 0.5
		for k in range(6):
			(pu, pv), (qu, qv) = ((uc + half * math.cos(math.pi * j / 6), sp + half * math.sin(math.pi * j / 6)) for j in (k, k + 1))
			G.prism(t["Wall"], [(pu, pv), (pu, top), (qu, top), (qu, qv)], -0.2, 0.2)
		secs = []
		for k in range(13):
			c, sn = math.cos(math.pi * k / 12), math.sin(math.pi * k / 12)
			secs.append([(uc + half * c, -0.26, sp + half * sn), (uc + (half + 0.28) * c, -0.26, sp + (half + 0.28) * sn),
				(uc + (half + 0.28) * c, 0.26, sp + (half + 0.28) * sn), (uc + half * c, 0.26, sp + half * sn)])
		G.sweep(t["Beam"], secs)
		G.prism(t["Gold"], [(uc - 0.22, sp + half - 0.05), (uc + 0.22, sp + half - 0.05), (uc + 0.3, sp + half + 0.45),
			(uc - 0.3, sp + half + 0.45)], -0.3, 0.3)
	lbox(t["Beam"], zc - z1 - 0.3, zc - z0 + 0.3, top, top + 0.36, -0.3, 0.3, 0.03)
	lbox(t["Gold"], zc - z1 - 0.3, zc - z0 + 0.3, top + 0.36, top + 0.44, -0.33, 0.33, 0.02)
	Face(math.pi / 2, px, -zc).put(out, t)

	G.COL.update(paint)
	return [(f"GranaryBody5_{k}", out[k], (0, 0, 0), k, 35) for k in FIELDS if k not in alias and out[k].v]


def granary_silo5():
	# The capital's silo (the module stands it at its foot): a golden drum 6 across in a ring of eight marble columns
	# with golden bases and capitals, on a moulded marble foot, under a marble ring beam with a golden line; golden hoops
	# round the drum. The dome over the ring is the game's (RoyalDome).
	sr, top, cr = 3.0, 16.0, 3.45  # the module's siloR, SILO_5_TOP; the columns' ring
	out, gold = new(), M()
	st, drum, ir = out["Stone"], out["Planks"], out["Iron"]
	G.lathe(st, [(cr + 0.6, 0.0), (cr + 0.6, 0.7), (cr + 0.42, 0.85), (cr + 0.42, 1.0), (0.0, 1.0)], 32)
	G.lathe(drum, [(sr, 1.0), (sr, top - 0.9)], 32)
	for y in (1.0 + (top - 2.0) * f for f in (0.22, 0.5, 0.78)):
		G.lathe(gold, [(sr - 0.02, y - 0.16), (sr + 0.12, y - 0.1), (sr + 0.12, y + 0.1), (sr - 0.02, y + 0.16)], 32)
	for k in range(8):
		a = G.TAU * (k + 0.5) / 8
		x, y = cr * math.cos(a), cr * math.sin(a)
		G.lat(gold, [(0.38, 1.0), (0.38, 1.16), (0.27, 1.34)], 10, x, y)
		G.lat(ir, [(0.26, 1.3), (0.27, 6.0), (0.22, top - 1.4)], 10, x, y)
		G.lat(gold, [(0.21, top - 1.45), (0.27, top - 1.25), (0.4, top - 1.0)], 10, x, y)
	G.lathe(ir, [(sr - 0.1, top - 1.0), (cr + 0.55, top - 1.0), (cr + 0.55, top - 0.35), (cr + 0.72, top - 0.2),
		(cr + 0.72, top), (sr - 0.1, top)], 36, loop=True)
	G.lathe(gold, [(cr + 0.56, top - 0.78), (cr + 0.63, top - 0.72), (cr + 0.63, top - 0.56), (cr + 0.56, top - 0.5)], 36)
	G.COL.setdefault("Gold", PAINT[5]["Gold"])
	return [("GranarySilo5_" + k, out[k], (0, 0, 0), k, 35) for k in SLOTS if out[k].v] + [
		("GranarySilo5_Gold", gold, (0, 0, 0), "Gold", 35)]


# ---------------------------------------------------------------- the Kitchen
# src/server/Kitchen.luau: an open-fronted cookhouse 28.6 wide and 17.3 deep. The model's origin is the module's own
# (the front wall's outer face stands at z -5), the great chimney outside the left wall. The slots are the Look's
# colour fields, as the Granary's. What a level switches on stays the game's: lanterns, flower boxes, the side bays'
# and the gable's windows, the oven, wing, terrace, dormers, pipes, the vault's glass ends, columns, the emblem.
# The first era changes with its levels, so three of its parts are models of their own: the open truss (levels 1-6),
# the closed plaster gable (from 7) and the chimney's upper stack (from 8).

K_FIELDS = ("Stone", "Wall", "Lower", "Beam", "Board", "Roof", "Frame", "Glass", "Shutters", "Chimney", "Cap", "Gold",
	"Iron")
K_HW, K_Z0, K_Z1, K_BAY, K_AISLE, K_CX, K_CZ = 14.3, -5.0, 12.3, 9.5, 10.7, 16.5, 6.2
K_TX, K_TZ0, K_TZ1 = -22.9, -4.6, 5.6  # the module's terrace: its posts' reach and its cover, front to back
K_LOOK = {
	1: dict(wall_h=8.2, rise=9.6, over=1.8, thick=0.9, stack=4.0, win=(5, 2.0)),
	2: dict(wall_h=8.6, rise=9.6, over=1.5, thick=0.6, stack=4.0, win=(5, 2.0)),
	3: dict(wall_h=9.6, rise=10.4, over=1.4, thick=0.6, stack=4.0, spring=4.4, arch_r=3.8, win=(7, 1.4)),
	4: dict(wall_h=9.6, rise=9.4, over=0.8, thick=0.2, stack=4.0, spring=5.0, arch_r=3.4),
	5: dict(wall_h=12.0, rise=6.5, over=0.5, thick=0.5, stack=11.0, spring=6.2, arch_r=4.0),
}
K_PAINT = {
	1: dict(Stone=rgb(150, 146, 138), Wall=rgb(242, 226, 206), Lower=rgb(186, 122, 72), Beam=rgb(164, 94, 42),
		Board=rgb(140, 78, 32), Roof=rgb(238, 172, 60), Frame=rgb(150, 86, 38), Glass=rgb(255, 214, 120),
		Shutters=rgb(120, 150, 96), Chimney=rgb(176, 152, 146), Cap=rgb(140, 124, 120), Gold=rgb(236, 190, 70),
		Iron=rgb(60, 60, 66)),
	2: dict(Stone=rgb(156, 152, 146), Wall=rgb(246, 230, 210), Lower=rgb(156, 96, 52), Beam=rgb(74, 136, 128),
		Board=rgb(60, 114, 106), Roof=rgb(198, 70, 58), Frame=rgb(70, 132, 124), Glass=rgb(255, 222, 140),
		Shutters=rgb(58, 60, 68), Chimney=rgb(190, 92, 66), Cap=rgb(232, 222, 200), Gold=rgb(236, 190, 70),
		Iron=rgb(60, 60, 66)),
	3: dict(Stone=rgb(176, 160, 152), Wall=rgb(246, 232, 220), Lower=rgb(222, 204, 192), Beam=rgb(150, 84, 40),
		Board=rgb(128, 70, 32), Roof=rgb(198, 70, 58), Frame=rgb(222, 216, 202), Glass=rgb(255, 222, 140),
		Shutters=rgb(222, 216, 202), Chimney=rgb(204, 196, 192), Cap=rgb(164, 156, 152), Gold=rgb(236, 190, 70),
		Iron=rgb(60, 60, 66)),
	4: dict(Stone=rgb(74, 80, 92), Wall=rgb(120, 232, 204), Lower=rgb(198, 112, 74), Beam=rgb(72, 74, 78),
		Board=rgb(58, 60, 64), Roof=rgb(66, 108, 186), Frame=rgb(214, 208, 196), Glass=rgb(255, 226, 150),
		Shutters=rgb(150, 98, 56), Chimney=rgb(124, 122, 120), Cap=rgb(84, 86, 92), Gold=rgb(224, 170, 70),
		Iron=rgb(60, 60, 66)),
	5: dict(Stone=rgb(214, 208, 196), Wall=rgb(250, 249, 245), Lower=rgb(250, 249, 245), Beam=rgb(228, 222, 210),
		Board=rgb(236, 192, 76), Roof=rgb(44, 84, 170), Frame=rgb(236, 192, 76), Glass=rgb(255, 230, 160),
		Shutters=rgb(150, 96, 56), Chimney=rgb(244, 242, 236), Cap=rgb(206, 200, 188), Gold=rgb(236, 192, 76),
		Iron=rgb(60, 60, 66)),
}
KITCHEN = {}


def kitchen1():
	# era 1 (LOOKS[1] of Kitchen.luau), remodelled 2026-11-19 on the owner's marks (posts and beams far too thin, a wide
	# low hall where the drawing has one about as deep as it is wide and twice as tall, a thin chimney, rolls on the
	# straw), measured on views/kitchen_views_era1.webp with a pixel grid (docs/areas/village-v2/kitchen-remodel.md,
	# 0.089 stud a pixel): a hall 28.6 wide and 27.3 deep, open to the front between heavy corner posts, a plank half
	# wall in each side bay, a lintel and a tie beam under a plaster gable with a louvred vent, six hanging courses of
	# straw a slope, the great fieldstone chimney tapering up the left wall's back half through the eave, a straw lean-to
	# on two rows of posts along the right wall's front half. The windows are the owner's (Window_Log, hung by the
	# module); the lanterns, the finial and the flag are the game's. Returns the five models the module asks for.
	hw, z0, z1 = 14.3, -5.0, 22.3
	d, zc = z1 - z0, (z0 + z1) / 2
	pitch, over, verge, TH = 0.9, 3.0, 3.0, 1.9  # (the sheet's straw is thick: at 1.4 it read as shingles)
	ridge = 20.0 + pitch * hw  # the straw's top: 20 over the wall line (the module's wallH), 32.87 over the ridge
	slant = math.hypot(1, pitch)
	under = ridge - TH * slant  # the straw's underside over the ridge
	raf = under - 0.55 * slant  # the gables' rafters' middle line over the ridge: they lie under the straw
	raf_in = under - 0.5 * slant  # the trusses' inside
	plate, tie, lintel = (16.5, 17.5), (17.5, 19.3), (14.4, 15.8)
	sill, rail, bay = 0.9, (5.0, 5.8), 6.0
	P0 = -0.1  # a timber's back against the plaster's face
	# the timbers' faces by rank (the owner, 2026-11-19: "trông nó quá phẳng"; RANK_FACE, landmark-build item 25): the main
	# timbers (tie beams, plates, sills, rafters) proudest and widest, rails next, posts and studs 0.62 of it (the corner
	# posts' 0.35 stand as they were), braces and struts deepest and thinnest
	KM = 0.56
	KR, KP, KB = (KM * RANK_FACE[k] for k in ("rail", "post", "brace"))
	ci = hw - 1.85 # the corner posts' inner faces (2.2 square, 0.35 proud of both walls)
	cx, cz, row = 19.45, 14.0, 35.28 / 18  # the chimney's middle (the module's CX, CZ) and its courses

	def raf_y(x):
		return raf - pitch * abs(x)

	def mk():
		return {k: M() for k in K_FIELDS}

	body, truss, gable, stack, lean = mk(), mk(), mk(), mk(), mk()
	front, back = Face(0, 0, -z0), Face(math.pi, 0, -z1)
	sides = (Face(-math.pi / 2, hw, -zc), Face(math.pi / 2, -hw, -zc))
	beam = body["Beam"]

	def post(t, u, v0, v1, w=1.3, n0=P0, n1=KP):
		lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, n0, n1, 0.08)

	def timber(t, u0, u1, v0, v1, n0=P0, n1=KM):
		# a main timber (a tie beam, a plate, a sill) unless given a rail's KR
		lbox(t["Beam"], u0, u1, v0, v1, n0, n1, 0.08)

	def nail(t, u, v, n):
		# a joint's rivet (landmark-build item 24, the standard the owner set on the Garden, 2026-11-19): the Granary's
		# head in the game (0.31: 0.215 at the Kitchen's 1.45), dark iron, on the running timber's face at depth n. Only
		# the gables and the trusses carry them: none on the walls, posts, rails, sills or braces ("nhà vườn đang gắn
		# quá nhiều đinh", "những đinh ở vị trí này có thể bỏ đi")
		rivet(t, u, v, n - 0.01, 0.215, "Iron")

	def cross(a, b, top, slope):
		# where the middle line of a member from a to b (u, v) crosses a rafter's middle line v = top - slope * |u|
		m = (b[1] - a[1]) / (abs(b[0]) - abs(a[0]))
		u = (top - a[1] + m * abs(a[0])) / (m + slope)
		return math.copysign(u, b[0]), top - slope * u

	TIE_M = sum(tie) / 2  # (the front's and the back's tie beam's middle line)
	r_hv = 0.55 * slant  # (the gable rafters' half depth, upright: 1.1 wide)
	r_foot = (raf - r_hv - tie[1]) / pitch  # (where their underside comes down to the tie beam's top)

	def under_r(s):
		return cut_line((0, raf - r_hv), -s * pitch, -1)

	def rafters(t):
		# a gable's rafters under the straw's verge: mitred at the apex, their feet cut level on the tie beam's top
		# (they used to run on past it, down the corner posts' faces); no rivet at the apex or on the tie's ends (the
		# Garden's standard)
		for s in (-1, 1):
			member(t["Beam"], (-s * 1.0, raf + pitch), (s * (hw + 2), raf_y(hw + 2)), 1.1, -0.175, KM,
				[cut_u(0, s), cut_v(tie[1], 1)])

	def closed(t):
		# a gable over its tie beam: plaster, the louvred vent between queen posts, a king post to the apex
		xt = (raf - tie[1]) / pitch
		G.prism(t["Wall"], [(-xt, tie[1]), (xt, tie[1]), (0, raf)], -T, 0)
		fr, pl = t["Beam"], t["Lower"]
		vw, v0 = 4.5, tie[1] + 0.7
		v1 = raf_y(vw / 2 + 0.75) - 0.75 - 0.6  # (its head keeps under the rafters)
		lbox(pl, -vw / 2, vw / 2, v0, v1, -0.05, 0.08)
		for s in (-1, 1):
			lbox(fr, s * vw / 2, s * (vw / 2 + 0.6), v0 - 0.1, v1 + 0.1, P0, KP, 0.06)
			member(fr, (s * 3.3, tie[1]), (s * 3.3, raf + 1), 0.7, P0, KP, [under_r(s)])  # (a queen post, up to the rafter)
			nail(t, s * 3.3, TIE_M, KM)  # (the queen post on the tie: on the tie's middle line under it)
			nail(t, s * 3.3, raf_y(3.3), KM)  # (its head: where its middle line crosses the rafter's)
		lbox(fr, -vw / 2 - 0.75, vw / 2 + 0.75, v1, v1 + 0.55, P0, KR, 0.06)
		lbox(fr, -vw / 2 - 0.75, vw / 2 + 0.75, v0 - 0.45, v0, P0, KR, 0.06)
		lbox(fr, -0.2, 0.2, v0, v1, P0, KB + 0.04, 0.04)  # (its middle stile: thin, a brace's depth)
		n = round((v1 - v0) / 0.5)
		for k in range(n):
			v = v0 + (k + 0.5) * (v1 - v0) / n
			sec = ((0.06, v + 0.2), (0.3, v - 0.04), (0.3, v - 0.12), (0.06, v + 0.08))
			for a, b in ((-vw / 2, -0.2), (0.2, vw / 2)):
				G.sweep(pl, [[(u, nn, vv) for nn, vv in sec] for u in (a, b)])
		member(fr, (0, v1 + 0.55), (0, raf + 1), 0.7, P0, KP, [under_r(-1), under_r(1)])  # (the king post: no rivet)

	# THE FRONT: heavy corner posts, two inner posts either side of the walk-in bay, a plank half wall and a rail in
	# each side bay, the lintel on studs under the tie beam, great braces from the corner posts, knee braces inward. No
	# rivets under the tie beam (the Garden's standard; they were 50, with nine doubled and iron plates on the sills)
	t = mk()
	timber(t, -hw - 0.35, hw + 0.35, tie[0], tie[1], -T - 0.3, KM)
	timber(t, -ci, ci, lintel[0], lintel[1], -0.7, KR)
	for u in (0, -3.0, 3.0, -6.0, 6.0, -9.2, 9.2):
		post(t, u, lintel[1], tie[0], 0.6, -0.4, KP)
	for s in (-1, 1):
		post(t, s * bay, 0, lintel[0], 1.3, -0.85)
		# the great brace from the corner post up to the tie beam, lapped over the lintel, and the knee brace from the
		# inner post to the lintel, both cut on the faces they meet
		tbrace(t, (s * ci, 11.4), (s * 6.9, tie[0]), 0.8, -0.05, KB, [cut_u(s * ci, -s), cut_v(tie[0], -1)], 0.9,
			heads=False)
		tbrace(t, (s * (bay - 0.65), 12.0), (s * 3.4, lintel[0]), 0.6, -0.05, KB,
			[cut_u(s * (bay - 0.65), -s), cut_v(lintel[0], -1)], 0.7, heads=False)
		u0, u1 = sorted((s * (bay + 0.65), s * ci))
		timber(t, u0, u1, 0, sill, -0.5)
		planks(t["Lower"], u0, u1, sill, 4.6, 0.95)
		timber(t, u0 - 0.05, u1 + 0.05, 4.6, 5.3, -0.7, KR)
		timber(t, u0, u1, 9.8, 10.8, -0.5, KR)
	rafters(t)
	front.put(body, t)

	# the corner posts, through both walls
	for sx in (-1, 1):
		for za, zb in ((z0 - 0.35, z0 + 1.85), (z1 - 1.85, z1 + 0.35)):
			mbox(beam, sx * ci, sx * (hw + 0.35), 0, tie[0], za, zb, 0.1)

	# THE SIDES: a sill, planks to a rail, plaster to the wall plate, a post in the middle, braces under the plate (the
	# owner's window in one bay of each is the module's: the left's front bay, the right's back bay behind the lean-to)
	e = d / 2
	for face in sides:
		t = mk()
		timber(t, -e - 0.35, e + 0.35, 0, sill, -T)
		planks(t["Lower"], -e + 1.85, e - 1.85, sill, rail[0], 0.95)
		timber(t, -e, e, rail[0], rail[1], -T - 0.05, KR)
		wall(t["Wall"], -e, e, rail[1], plate[0])
		timber(t, -e - 0.35, e + 0.35, plate[0], plate[1], -T - 0.1)
		post(t, 0, sill, plate[0], 1.3, -T - 0.15)
		for s in (-1, 1):
			# the braces from the corner post and the middle post up to the plate, cut on the faces they meet (they were
			# square bars, their ends over the posts and into the plate); no rivets on a side wall (the Garden's)
			tbrace(t, (s * (e - 1.85), 12.8), (s * (e - 5.0), plate[0]), 0.6, -0.1, KB,
				[cut_u(s * (e - 1.85), -s), cut_v(plate[0], -1)], 0.7, heads=False)
			tbrace(t, (s * 0.65, 12.8), (s * 3.85, plate[0]), 0.6, -0.1, KB, [cut_u(s * 0.65, s), cut_v(plate[0], -1)],
				0.7, heads=False)
		face.put(body, t)

	# THE BACK: a plank door with a Z brace between posts, a bay either side for the owner's windows (the module's),
	# planks to a rail, a head rail, the gable as the front's closed one; inside, the fieldstone hearth under a mantel
	t = mk()
	dw, dh = 3.2, 11.6  # half the door's width, its head
	jamb = dw + 0.65
	timber(t, -hw - 0.35, hw + 0.35, 0, sill, -T)
	wall(t["Wall"], -jamb, jamb, sill, rail[1])
	wall(t["Wall"], -hw, hw, rail[1], tie[0])
	for s in (-1, 1):
		u0, u1 = sorted((s * (jamb + 0.65), s * ci))
		planks(t["Lower"], u0, u1, sill, rail[0], 0.95)
		timber(t, u0, u1, rail[0], rail[1], -T - 0.05, KR)
		timber(t, u0, u1, 13.0, 13.7, -0.1, KR)
		post(t, s * jamb, sill, tie[0], 1.3, -T - 0.15)
		tbrace(t, (s * ci, 15.0), (s * (ci - 2.2), tie[0]), 0.6, -0.1, KB, [cut_u(s * ci, -s), cut_v(tie[0], -1)], 0.6,
			heads=False)  # (no rivets under the tie beam: the Garden's standard)
	timber(t, -hw - 0.35, hw + 0.35, tie[0], tie[1], -T - 0.3)
	dr = t["Lower"]
	for k in range(6):
		lbox(dr, -dw + k * dw / 3 + 0.03, -dw + (k + 1) * dw / 3 - 0.03, sill + 0.03, dh, 0.0, 0.16)
	for v in (sill + 1.4, dh - 1.4):
		lbox(t["Beam"], -dw + 0.15, dw - 0.15, v - 0.4, v + 0.4, 0.14, 0.36, 0.04)
		lbox(t["Iron"], dw - 2.4, dw + 0.1, v - 0.18, v + 0.18, 0.34, 0.42, 0.02)
	G.bar(t["Beam"], (-dw + 0.6, 0.25, sill + 1.8), (dw - 0.6, 0.25, dh - 1.8), 0.22, 0.7)
	ring(t["Iron"], (-dw + 0.9, 0.4, (sill + dh) / 2), 0.4, 0.08)
	timber(t, -jamb - 0.65, jamb + 0.65, dh, dh + 0.8, -0.1, KR)
	rafters(t)
	closed(t)
	# (the chimney's own warm fieldstone: in the floor's grey cobble it read dark green through the open front)
	courses(t["Chimney"], -5.4, 5.4, 0.24, 13.0, -T - 0.35, -T + 0.02, 7, 1.8)
	lbox(t["Beam"], -6.0, 6.0, 13.0, 13.9, -T - 0.6, -T, 0.06)
	back.put(body, t)

	# the floor where the yard's pad does not reach, flush under it (the module's HallFloor is its collision)
	mbox(body["Stone"], -hw + T, hw - T, 0, 0.24, z0, z1 - T)

	# two trusses over the hall: a tie at the plate, a king post, rafters under the straw, struts; every joint tight
	# (the owner, 2026-11-19): the rafters mitred at the apex and seated on the tie's top, the king post's head cut to
	# the rafters' undersides, the struts from its sides to the rafters' undersides. Their rivets as the Garden's open
	# truss (landmark-build 24), through, a head on each face: the king post on the tie's middle line, ONE where both
	# struts' feet meet the king post, each strut's head where its middle line crosses the rafter's; none on the tie's
	# ends or at the apex
	kr = (raf_in - plate[1] - 0.4) / (hw - 0.7)  # (the rafters' slope)
	ku = raf_in - 0.45 * math.hypot(1, kr)  # (their underside over the ridge line)
	wi = hw - T + 0.05  # (the tie's ends in the walls)

	def truss_rivets(x, y, zt, o=0.44):
		# a rivet on both faces of the member it is in, o out of the truss's middle: the tie and the rafters are main
		# timbers 0.9 thick (0.44), the king post 0.7 (0.34), a strut 0.4
		for sz in (-1, 1):
			mrivet(body["Iron"], (x, y, zt + sz * o), (0, 0, sz), 0.215)

	for zt in (z0 + d / 3, z0 + 2 * d / 3):
		# (a free truss steps on both faces: the tie and the rafters 0.9 thick, the king post 0.7, the struts 0.4)
		mbox(beam, -wi, wi, plate[0], plate[1], zt - 0.45, zt + 0.45, 0.08)
		G.prism(beam, [(-0.45, plate[1]), (0.45, plate[1]), (0.45, ku - kr * 0.45), (0, ku), (-0.45, ku - kr * 0.45)],
			-zt - 0.35, -zt + 0.35)
		truss_rivets(0, sum(plate) / 2, zt)  # (the king post on the tie)
		truss_rivets(0, plate[1] + 1.6, zt, 0.34)  # (both struts' feet on the king post)
		for s in (-1, 1):
			f = (s * (hw - 0.7), plate[1] + 0.4)
			mbar_cut(beam, (f[0] + s * 1.0, f[1] - kr * 1.0, zt), (-s * 0.5, raf_in + kr * 0.5, zt), 0.9, 0.9,
				[((0, plate[1], zt), (0, 1, 0)), ((s * wi, 0, zt), (-s, 0, 0)), ((0, 0, zt), (s, 0, 0))])
			# the strut: from the king post's side up to the rafter's underside at x 6.5
			a, b = (s * 0.45, plate[1] + 1.6), (s * 6.5, ku - kr * 6.5 - 0.3)
			du, dv = b[0] - a[0], b[1] - a[1]
			mbar_cut(beam, (a[0] - du * 0.2, a[1] - dv * 0.2, zt), (b[0] + du * 0.2, b[1] + dv * 0.2, zt), 0.4, 0.6,
				[((s * 0.45, 0, zt), (s, 0, 0)), ((0, ku, zt), (-s * kr, -1, 0))])
			truss_rivets(*cross(a, b, raf_in, kr), zt)  # (its head on the rafter)

	# THE ROOF: six courses of straw a slope, each hanging its fringe over the one below, the verges ragged, a saddle
	# over the ridge (no rolls: the owner on the Granary's); a timber block at each end of the ridge (the finial's)
	# (2026-11-19, the owner: "kết cấu mái rạ cho tất cả các nhà era 1 không hoàn toàn giống nhau": the straw of every
	# era-1 house is `straw_tier`'s. Four tiers up the straw's top line (32.87 over the ridge, 0.9 a stud across), the
	# lower three open over the gable down to the straw's old underside, the top one closing over the ridge)
	th = body["Roof"]

	def line(y):
		return (ridge - y) / pitch

	def gable_cut(y):
		return max(0.0, (under - y) / pitch)

	tiers = ((17.4, 22.3), (21.9, 26.6), (26.2, 29.9), (29.5, 32.5))
	for k, (y0, y1) in enumerate(tiers):
		c0 = d / 2 + verge - 0.4 * k
		straw_tier(th, zc, y0, y1, (line(y0), line(y1)), (c0, c0 - 0.2), 1.4,
			cut=None if k == 3 else gable_cut, crown=ridge + 0.25 if k == 3 else None)
	for za, zb in ((z0 - verge + 0.4, z0 - verge + 2.8), (z1 + verge - 2.8, z1 + verge - 0.4)):
		mbox(beam, -1.4, 1.4, ridge - 0.5, ridge + 1.15, za, zb, 0.12)

	# THE FRONT GABLE a level switches: before feature 2 an open truss (a king post, a collar, struts), then closed
	# (every joint tight: the king post's head cut to the rafters' undersides, the collar's ends and the struts' heads
	# cut on them, the struts' feet on the king post's sides). The truss's seven rivets, as the Garden's: the king post
	# on the tie's middle line, the collar across it, the collar's ends and the struts' heads where their middle lines
	# cross the rafters', ONE where both struts' feet meet the king post
	t = mk()
	# (an open truss steps on both faces round the rafters' middle, n 0.19: the king post +-0.23, the collar +-0.29, the
	# struts +-0.12, against the rafters' +-0.37)
	rc = (KM - 0.175) / 2
	pk, pc, pb = (rc - KP * 0.66, rc + KP * 0.66), (rc - KR * 0.66, rc + KR * 0.66), (rc - KB * 0.66, rc + KB * 0.66)
	member(t["Beam"], (0, tie[1]), (0, raf + 1), 0.7, *pk, [under_r(-1), under_r(1)])
	nail(t, 0, TIE_M, KM)
	member(t["Beam"], (-hw, 24.9), (hw, 24.9), 0.7, *pc, [under_r(-1), under_r(1)])
	nail(t, 0, 24.9, pc[1])  # (the collar across the king post: on the collar's face)
	nail(t, 0, tie[1] + 1.2, pk[1])  # (both struts' feet, on the king post)
	for s in (-1, 1):
		nail(t, *cross((0, 24.9), (s * hw, 24.9), raf, pitch), KM)  # (the collar's end on the rafter)
		a, b = (s * 0.45, tie[1] + 1.2), (s * 7.3, raf_y(7.3) - r_hv - 0.35)
		tbrace(t, a, b, 0.6, *pb, [cut_u(s * 0.45, s), under_r(s)], 0.7, heads=False)
		nail(t, *cross(a, b, raf, pitch), KM)  # (the strut's head on the rafter)
	front.put(truss, t)
	t = mk()
	closed(t)
	front.put(gable, t)

	# THE GREAT CHIMNEY outside the left wall: fieldstone courses tapering from 9.4 by 10 at the foot to 7.4 at its
	# shoulder (35.3), a corbelled shoulder of two courses, a stone pot (the module's flue and smoke stand on it). The
	# first levels' stops at 33.3 (17 courses); feature 3 adds the rest (KitchenStack1).
	def courses_of(m, r0, r1):
		rng = random.Random(11 + r0)
		for r in range(r0, r1):
			v0, v1 = r * row, (r + 1) * row
			f = (v0 + v1) / 2 / 35.28
			hx, hz = (9.4 - 2.0 * f) / 2, (10.0 - 2.6 * f) / 2
			ring_of(m, rng, r, v0, v1, hx, hz, 2.0)

	def ring_of(m, rng, r, v0, v1, hx, hz, length):
		# one course round the core; the corners taken in turn by the x and the z faces, the joints staggered
		mbox(m, cx - hx + 0.3, cx + hx - 0.3, v0, v1, cz - hz + 0.3, cz + hz - 0.3)
		ax = hz + 0.05 if r % 2 else hz - 0.35  # how far the x faces' blocks run along z
		az = hx - 0.35 if r % 2 else hx + 0.05
		for half, along, fixed, on_x in ((ax, cz, cx + hx, True), (ax, cz, cx - hx, True), (az, cx, cz + hz, False),
			(az, cx, cz - hz, False)):
			n = max(2, round(2 * half / length))
			step = 2 * half / n
			cuts = [-half + step * k for k in range(n + 1)]
			if r % 2:
				cuts = [-half] + [-half + step * (k + 0.5) for k in range(n)] + [half]
			out = 1 if fixed > (cx if on_x else cz) else -1
			for a, b in zip(cuts, cuts[1:]):
				p = 0.06 * rng.random()
				f0, f1 = sorted((fixed - out * 0.35, fixed + out * p))
				if on_x:
					mbox(m, f0, f1, v0 + 0.03, v1 - 0.03, along + a + 0.03, along + b - 0.03, 0.12)
				else:
					mbox(m, along + a + 0.03, along + b - 0.03, v0 + 0.03, v1 - 0.03, f0, f1, 0.12)

	courses_of(body["Chimney"], 0, 17)
	courses_of(stack["Chimney"], 17, 18)
	rng = random.Random(5)
	ring_of(stack["Chimney"], rng, 0, 35.28, 36.5, 4.0, 4.0, 2.1)
	ring_of(stack["Chimney"], rng, 1, 36.5, 37.8, 4.4, 4.4, 2.2)
	mbox(stack["Chimney"], cx - 2.25, cx + 2.25, 37.8, 39.07, cz - 2.25, cz + 2.25, 0.15)
	mbox(stack["Chimney"], cx - 2.45, cx + 2.45, 39.07, 39.37, cz - 2.45, cz + 2.45, 0.08)

	# THE STRAW LEAN-TO along the right wall's front half (feature 5; the module's terrace cover, TZ0..TZ1): three
	# courses on a flatter pitch from under the hall's eave, four rafters on two purlins, four posts on stone pads with
	# knee braces both ways, a ledger on the wall
	tz0, tz1, hi, sl, out_ = -4.6, 9.4, 15.3, 0.5, 13.0  # (its top 15 under the hall's eave fringe there)
	straw_lean(lean["Roof"], -(hw + out_), hi - sl * out_, -hw + 0.1, hi + sl * 0.1, tz0 - 0.5, tz1 + 0.5)
	slant2 = math.hypot(1, sl)

	def lu(x):
		# the lean-to's straw's underside over x
		return hi - sl * (-hw - x) - 0.9 * slant2

	lb = lean["Beam"]
	mbox(lb, -hw - 0.5, -hw, lu(-hw) - 1.0, lu(-hw) - 0.15, tz0 - 0.3, tz1 + 0.3, 0.05)
	zs = [tz0 + 0.6 + k * (tz1 - tz0 - 1.2) / 3 for k in range(4)]
	for z in zs:
		mbar(lb, (-hw - 0.3, lu(-hw - 0.3) - 0.4, z), (-(hw + out_) + 0.6, lu(-(hw + out_) + 0.6) - 0.4, z), 0.6, 0.7)
	for px in (-17.6, -24.0):
		ptop = lu(px) - 0.79  # under the rafters
		mbox(lb, px - 0.55, px + 0.55, ptop - 0.9, ptop, tz0 - 0.3, tz1 + 0.3, 0.06)  # (the purlin: a main timber)
		for pz in (zs[0], zs[-1]):
			mbox(lean["Stone"], px - 0.9, px + 0.9, 0, 0.5, pz - 0.9, pz + 0.9, 0.08)
			mbox(lb, px - 0.45, px + 0.45, 0.5, ptop - 0.9, pz - 0.45, pz + 0.45, 0.07)  # (a post: 0.75 of the purlin's)
			foot = ptop - 3.3
			dz = 1 if pz < (tz0 + tz1) / 2 else -1
			mbar(lb, (px, foot, pz), (px, ptop - 1.0, pz + dz * 2.3), 0.34, 0.36)
			for dx in (-1, 1):
				mbar(lb, (px, foot, pz), (px + dx * 2.2, lu(px + dx * 2.2) - 0.85, pz), 0.34, 0.36)

	def rows(name, dd):
		return [(f"{name}_{k}", dd[k], (0, 0, 0), k, 35) for k in K_FIELDS if dd[k].v]

	return dict(body=rows("KitchenBody1", body), truss=rows("KitchenTruss1", truss), gable=rows("KitchenGable1", gable),
		stack=rows("KitchenStack1", stack), lean=rows("KitchenLean1", lean))


def tile_solid(m, secs):
	# a tile as its domed back (the section's three middle points swept from the foot to the top end) and the face of its
	# foot: no bottom, no sides, no top end (the slab is under it, the next course's foot over its top, a joint's edge
	# stands 0.3 studs off the slab), 7 triangles for the sweep's 16
	a, b = m.add(secs[0]), m.add(secs[1][1:4])
	for i in range(2):
		m.f.append((a + 1 + i, a + 2 + i, b + 1 + i, b + i))
	m.f.append(tuple(a + 4 - i for i in range(5)))


def tile_slope(m, axis, eave, top, e0, e1, rows, thick, size=2.9, lip=0.32, cut=None, cut0=None, dome=None,
		a_from=0.0, light=False):
	# One slope of SEPARATE tiles, in tiled's axes: the slab, then `rows` courses of tiles about `size` along the
	# ridge, every other course half a tile on, each with a domed back (its crown `dome` over its edges, 0.4 of the foot
	# by default) and a foot standing `lip` proud of the course below; a valley's `cut` (-> e1) or `cut0` (-> e0) trims
	# the tiles that cross it; `a_from` starts it that far up the slope (the courses stay where a whole slope's are);
	# `light`: open-bottomed tiles (`tile_solid`). Era 2's roofs call it through `tile_roof` (the TILE standard).
	(ep, ey), (tp, ty) = eave, top
	run = math.hypot(tp - ep, ty - ey)
	dp, dy = (tp - ep) / run, (ty - ey) / run
	npp, ny = (-dy, dp) if dp > 0 else (dy, -dp)  # the slope's normal, the one that points up

	def at(a, nn, e):
		p, y = ep + dp * a + npp * nn, ey + dy * a + ny * nn
		return (p, -e, y) if axis == "z" else (e, -p, y)

	def near(a):
		return min(e1 - 0.01, cut0(ep + dp * a)) if cut0 else e0

	def far(a):
		return max(e0 + 0.01, cut(ep + dp * a)) if cut else e1

	G.sweep(m, [[at(a, nn, f(a)) for a, nn in ((a_from, -thick), (a_from, 0), (run, 0), (run, -thick))] for f in (near, far)])
	lo_e = min(near(a_from), near(run))
	hi_e = max(far(a_from), far(run))
	n = max(1, rnd((hi_e - lo_e) / size))
	step = (hi_e - lo_e) / n
	for k in range(rows):
		a0 = run * k / rows - (0.2 if k == 0 else 0.0)
		a1 = run if k == rows - 1 else run * (k + 1) / rows + 0.35
		if a1 <= a_from + 0.05:
			continue
		a0 = max(a0, a_from)
		foot = -thick if k == 0 else 0.0  # (the eave's course is as thick as the roof)
		off = step / 2 if k % 2 else 0.0
		cuts = [lo_e - off + step * j for j in range(n + 2)]
		for ta, tb in zip(cuts, cuts[1:]):

			def span(a, ta=ta, tb=tb):
				return max(ta + 0.12, near(a)), min(tb - 0.12, far(a))

			t0, t1 = a0, a1
			ends = [span(a) for a in (t0, t1)]
			wide = [hi - lo >= 0.25 for lo, hi in ends]
			if not all(wide):
				if not (light and any(wide)):
					continue
				# era 2's TILE: a tile a valley's cut crosses within its course is not dropped (that left a strip of bare
				# slab along every valley, Play 2026-11-19) but ends where it still has its width
				good, bad = (t0, t1) if wide[0] else (t1, t0)
				for _ in range(8):
					mid = (good + bad) / 2
					lo, hi = span(mid)
					good, bad = (mid, bad) if hi - lo >= 0.25 else (good, mid)
				ends[wide.index(False)] = span(good)
				if wide[0]:
					t1 = good
				else:
					t0 = good
			secs = []
			# era 2's TILE (`dome` given) keeps half its crown up to the top end, so a tile reads as a round clay tile
			# all along, not a wedge that is round only at its foot (Play, 2026-11-19: flat slate-like plates)
			top_h, top_dm = (0.55 * dome, 0.5 * dome) if dome is not None else (0.05, 0.02)
			for (lo, hi), a, base, h, dm in ((ends[0], t0, foot, lip, 0.4 * lip if dome is None else dome),
					(ends[1], t1, -0.02, top_h, top_dm)):
				mid = (lo + hi) / 2
				secs.append([at(a, base, lo), at(a, h - dm, lo), at(a, h, mid), at(a, h - dm, hi), at(a, base, hi)])
			if light:
				tile_solid(m, secs)
			else:
				G.sweep(m, secs)


def tile_roof(m, axis, eave, top, e0, e1, thick, cut=None, cut0=None, a_from=0.0, mould=None):
	# One slope of era 2's tiles, the TILE standard (landmark-build item 27): `tile_slope` with the width, course
	# length, lip and dome of TILE (game studs, over the house's HouseScale); the courses are as many as fit the run.
	# `mould=SLATE` gives era 4's flat slates through the same road (valleys, a_from and the rest unchanged).
	mould = mould or TILE
	run = math.hypot(top[0] - eave[0], top[1] - eave[1])
	s = mould["scale"]
	tile_slope(m, axis, eave, top, e0, e1, max(1, rnd(run / (mould["course"] / s))), thick, mould["w"] / s, mould["lip"] / s,
		cut, cut0, mould["dome"] / s, a_from, True)


def verge_tiles(m, p, q, k=None, w=None, t=None, off=(0.0, 0.0, 0.0), mould=None):
	# a run of `k` verge tiles from p to q (the module's axes), a joint between each; left out, k is one a course and w
	# and t are the mould's (TILE, era 2; SLATE, era 4), else the caller's (the later eras)
	mould = mould or TILE
	s = mould["scale"]
	if k is None:
		k = max(1, rnd(math.dist(p, q) / (mould["course"] / s)))
	w = mould["verge_w"] / s if w is None else w
	t = mould["verge_t"] / s if t is None else t
	for i in range(k):
		a0, a1 = (i + 0.04) / k, (i + 0.96) / k
		mbar(m, tuple(p[j] + (q[j] - p[j]) * a0 + off[j] for j in range(3)),
			tuple(p[j] + (q[j] - p[j]) * a1 + off[j] for j in range(3)), w, t)


def ridge_rolls(m, p, q, r=None, piece=3.0, mould=None):
	# a ridge of round rolls from p to q (the module's axes), a joint between each; left out, r is the mould's radius
	# (TILE, era 2; SLATE, era 4) and a roll is one tile wide
	sides = 8
	mould = mould or TILE
	if r is None:
		r, piece, sides = mould["ridge"] / mould["scale"], mould["w"] / mould["scale"], 6
	k = max(1, rnd(math.dist(p, q) / piece))
	for i in range(k):
		a, b = [[p[j] + (q[j] - p[j]) * f for j in range(3)] for f in ((i + 0.03) / k, (i + 0.97) / k)]
		roll(m, (a[0], -a[2], a[1]), (b[0], -b[2], b[1]), r, sides)


# the Kitchen's timber on a face (its back 0.1 into the plaster, its face 0.45 out): a post, a rail, a brace
def k_post(t, u, v0, v1, w=1.1, n0=-0.1, n1=0.45):
	lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, n0, n1, 0.08)


def k_timber(t, u0, u1, v0, v1, n0=-0.1, n1=0.4):
	lbox(t["Beam"], u0, u1, v0, v1, n0, n1, 0.08)


def k_brace(t, a, b, w=0.9):
	G.bar(t["Beam"], (a[0], 0.145, a[1]), (b[0], 0.145, b[1]), 0.47, w)


# TIGHT JOINTS (the owner, 2026-11-19: "điểm giao nhau giữa các thanh giằng, xà cột ... chưa giao khít với nhau hoặc
# thừa"; "tại những điểm giao nhau thường có 1 cái đinh tán"): a timber's end is cut on the face of the member it meets
# (a post's top on a rafter's underside, a brace's ends on a beam's top and a post's side, rafters mitred at the apex),
# nothing runs past a joint, and a rivet sits at every joint. In a face: (u, v) and n out, as lbox.
def clip(poly, c, nrm):
	# the part of a convex outline (u, v) on the side of the line through c that nrm points to
	out = []
	for i, a in enumerate(poly):
		b = poly[(i + 1) % len(poly)]
		da = (a[0] - c[0]) * nrm[0] + (a[1] - c[1]) * nrm[1]
		db = (b[0] - c[0]) * nrm[0] + (b[1] - c[1]) * nrm[1]
		if da >= 0:
			out.append(a)
		if (da >= 0) != (db >= 0):
			k = da / (da - db)
			out.append((a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k))
	return out


def cut_u(u0, keep):
	# keep keep * (u - u0) >= 0: a plumb cut (a post's side, a beam's end)
	return ((u0, 0.0), (keep, 0.0))


def cut_v(v0, keep):
	# keep keep * (v - v0) >= 0: a level cut (a beam's top or underside)
	return ((0.0, v0), (0.0, keep))


def cut_line(c, slope, keep):
	# keep the side of the line through c with this slope above it (keep 1) or below it (keep -1): a rafter's underside
	return (c, (-slope * keep, keep))


def member(m, p, q, w, n0, n1, cuts=()):
	# a timber in a face along p -> q (u, v), w wide in the face, n0..n1 deep, its ends cut by `cuts` (give p and q past
	# them; with none an end is square)
	du, dv = q[0] - p[0], q[1] - p[1]
	ln = math.hypot(du, dv)
	ou, ov = -dv / ln * w / 2, du / ln * w / 2
	poly = [(p[0] - ou, p[1] - ov), (q[0] - ou, q[1] - ov), (q[0] + ou, q[1] + ov), (p[0] + ou, p[1] + ov)]
	for c, nrm in cuts:
		poly = clip(poly, c, nrm)
	if len(poly) < 3:
		return
	plate(m, poly, n0, n1)


def plate(m, poly, n0, n1):
	# a flat piece in a face from an outline (u, v) turning either way, n0..n1 deep
	area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(poly, poly[1:] + poly[:1]))
	G.prism(m, poly if area > 0 else poly[::-1], n0, n1)


def rivet(t, u, v, n, r=0.17, slot="Cap"):
	# a round iron head on a joint, on the face at depth n (in the era's iron slot: Cap, or Shutters where Cap is not)
	G.stud(t[slot], (u, n, v), (0, 1, 0), r)


# THE TIMBERS' RANKS (the owner, 2026-11-19, on the Breeding House's open truss: "những thanh xà ngang, dọc hay chéo đều
# có cùng một độ dày giống nhau là sai, xà ngang thường dày và to nhất, các thanh xà chéo thường nhỏ hơn, các thanh xà
# dọc cũng thế ... để tạo độ sâu"; landmark-build item 25): how far each kind of timber stands out of its wall, as a
# share of the main timbers' face (tie beams, wall plates, sills, principal rafters: the proudest and the widest). The
# faces step back main -> rail -> post (posts, studs, king posts) -> brace (braces, struts), so a frame reads in layers;
# a post is about 0.75 of the main's width, a brace about 0.55. Rivets sit on the face of the timber they are in.
RANK_FACE = {"main": 1.0, "rail": 0.8, "post": 0.62, "brace": 0.32}


def tbrace(t, a, b, w, n0, n1, cuts, inset=0.8, slot="Cap", heads=True):
	# a brace in a face from a to b (u, v), on the faces it meets, its ends cut by `cuts`, a rivet near each end (none
	# with `heads` False: the era-1 standard puts a brace's rivets, if any, on the timbers it meets, landmark-build 24)
	du, dv = b[0] - a[0], b[1] - a[1]
	member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, n0, n1, cuts)
	k = inset / math.hypot(du, dv)
	for f in (k, 1 - k) if heads else ():
		rivet(t, a[0] + du * f, a[1] + dv * f, n1, 0.17, slot)


def mrivet(m, p, d, r=0.17):
	# a rivet head in module axes at p, facing d
	G.stud(m, (p[0], -p[2], p[1]), (d[0], -d[2], d[1]), r)


def mbar_cut(m, p, q, w, t, cuts=(), heads=(), hm=None):
	# mbar (module axes) whose long edges stop on planes: cuts = [(point, normal to the kept side)] in module axes, p and
	# q given past them; `heads` = distances along it from p's cut end for a rivet on its side (in mesh hm)
	B = lambda v: Vector((v[0], -v[2], v[1]))
	a, b = B(p), B(q)
	d = (b - a).normalized()
	side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0))).normalized()
	nrm = side.cross(d).normalized()
	offs = [-side * w / 2 - nrm * t / 2, side * w / 2 - nrm * t / 2, side * w / 2 + nrm * t / 2, -side * w / 2 + nrm * t / 2]
	ends = []
	for o in offs:
		lo, hi = 0.0, (b - a).length
		for c, n in cuts:
			c, n = B(c), B(n)
			dn = d.dot(n)
			if abs(dn) < 1e-9:
				continue
			lam = (c - a - o).dot(n) / dn
			if dn > 0:
				lo = max(lo, lam)
			else:
				hi = min(hi, lam)
		ends.append((a + o + d * lo, a + o + d * hi))
	G.sweep(m, [[tuple(e[0]) for e in ends], [tuple(e[1]) for e in ends]])
	lo0 = min((e[0] - a).dot(d) for e in ends)
	for h in heads:
		G.stud(hm or m, tuple(a + d * (lo0 + h) + side * w / 2), tuple(side), 0.15)


def block_rows(m, u0, u1, v0, v1, n0, n1, rows, length=2.0, gap=None, ch=0.09, blk=lbox):
	# courses() round an opening in the middle of the face: no block of a row stands nearer u = 0 than gap(v) (the
	# opening's half width) at the row's foot or head
	h = (v1 - v0) / rows
	for r in range(rows):
		vb, vt = v0 + r * h, v0 + (r + 1) * h
		g = max(gap(vb), gap(vt)) if gap else 0.0
		for a0, a1 in (((u0, -g), (g, u1)) if g > 0 else ((u0, u1),)):
			if a1 - a0 < 0.4:
				continue
			n = max(1, round((a1 - a0) / length))
			step = (a1 - a0) / n
			cuts = [a0 + step * k for k in range(n + 1)]
			if r % 2:
				cuts = [a0] + [a0 + step * (k + 0.5) for k in range(n)] + [a1]
			for a, b in zip(cuts, cuts[1:]):
				blk(m, a, b, vb, vt, n0, n1, ch)


def ell(half, spring, rise, a, g=0.0):
	# a point of a half-elliptic arch `half` wide each side and `rise` high over its spring, `g` outside its line
	return ((half + g) * math.cos(a), spring + (rise + g) * math.sin(a))


def k_dormers(dormer, mk, ridge, pitch, lift, rivet):
	# THE KITCHEN'S DORMERS, one on each slope (the cottage's feature 9, the town's): a plastered face at |x| 10 over a
	# sill on the tiles, corner posts, a head rail, its gable with rafters and a king post, plaster cheeks down to the
	# hall's roof, a tiled roof whose ridge runs in to the valley (the owner's window in each face is the module's).
	# The cottage's heights; `lift` raises them onto a higher roof.
	dz0, dz1, dxf, d_line, dpch, d_th = -0.1, 6.9, 10.0, 26.6 + lift, 0.95, 0.5
	dzc, dhw = (dz0 + dz1) / 2, (dz1 - dz0) / 2
	dsl = math.hypot(1, dpch)
	d_ridge = d_line + dpch * dhw
	d_raf = d_ridge - d_th * dsl - 0.35 * dsl

	def valley(y):
		# where the dormer's roof at the height y meets the hall's
		return (ridge - y) / pitch

	# the gable's timbers tight (the owner, 2026-11-19): the rafters mitred at the apex and cut plumb at the tiles' edge,
	# flush under the slab (item 28), the posts, the collar and the king post cut to their undersides; by rank (item 25:
	# the posts at 0.45, the main timbers at 0.45 / 0.62, the collar a rail), the rivets by item 24: the posts' feet on the
	# sill, their heads on the rafters, the collar's ends on the rafters, the king post's foot on the collar, the apex
	FM = 0.45 / RANK_FACE["post"]
	FR = FM * RANK_FACE["rail"]
	r_hv = 0.35 * dsl  # (the rafters' half depth, upright: 0.7 wide)
	r_under = d_raf - r_hv  # (their underside over the apex)

	def under_d(sg):
		return cut_line((0, r_under), -sg * dpch, -1)

	for s in (-1, 1):
		t = mk()
		wall(t["Wall"], -dhw, dhw, 22.2 + lift, d_line)
		xt = (d_raf - d_line + 0.6) / dpch
		G.prism(t["Wall"], [(-xt, d_line - 0.6), (xt, d_line - 0.6), (0, d_raf)], -T, 0)
		k_timber(t, -dhw - 0.3, dhw + 0.3, 22.9 + lift, 23.55 + lift, -0.1, FM)
		for sg in (-1, 1):
			pu = sg * (dhw - 0.35)
			member(t["Beam"], (pu, 23.55 + lift), (pu, d_raf), 0.7, -0.1, 0.42, [under_d(sg)])
			member(t["Beam"], (-sg * 1.0, d_raf + dpch), (sg * (dhw + 2), d_raf - dpch * (dhw + 2)), 0.7, -0.05, FM,
				[cut_u(0, sg), cut_u(sg * (dhw + 0.55), -sg)])
			rivet(t, pu, (22.9 + 23.55) / 2 + lift)
			rivet(t, pu, d_raf - dpch * abs(pu))
			rivet(t, sg * ((r_under - 26.15 - lift) / dpch - 0.35), 26.15 + lift)
		member(t["Beam"], (-dhw, 26.15 + lift), (dhw, 26.15 + lift), 0.5, -0.1, FR, [under_d(-1), under_d(1)])
		member(t["Beam"], (0, 26.4 + lift), (0, d_raf), 0.6, -0.1, 0.4, [under_d(-1), under_d(1)])
		rivet(t, 0, 26.15 + lift, FR - 0.02)
		rivet(t, 0, d_raf)
		(Face(-math.pi / 2, dxf, -dzc) if s > 0 else Face(math.pi / 2, -dxf, -dzc)).put(dormer, t)
		for zf, f, su in ((dz0, Face(0, 0, -dz0), s), (dz1, Face(math.pi, 0, -dz1), -s)):
			t = mk()
			G.prism(t["Wall"], [(su * dxf, 22.8 + lift), (su * dxf, d_line - 0.05),
				(su * (valley(d_line) - 0.2), d_line - 0.05)], -T, 0)
			lbox(t["Beam"], su * (valley(d_line) + 0.3), su * (dxf + 0.3), d_line - 0.55, d_line - 0.05, -0.1, 0.45, 0.06)
			f.put(dormer, t)
		dr_ = dormer["Roof"]
		for eave_z, sz in ((dz0 - 0.6, 1), (dz1 + 0.6, -1)):
			ey_ = d_line - dpch * 0.6

			def yd(p, eave_z=eave_z, ey_=ey_):
				return ey_ + dpch * abs(p - eave_z)

			if s > 0:
				tile_roof(dr_, "x", (eave_z, ey_), (dzc, d_ridge), 0.0, dxf + 0.5, d_th, cut0=lambda p, yd=yd: valley(yd(p)))
			else:
				tile_roof(dr_, "x", (eave_z, ey_), (dzc, d_ridge), -dxf - 0.5, 0.0, d_th, cut=lambda p, yd=yd: -valley(yd(p)))
			verge_tiles(dr_, (s * (dxf + 0.3), ey_, eave_z), (s * (dxf + 0.3), d_ridge, dzc),
				off=(0, 0.45 / dsl, -sz * dpch * 0.45 / dsl))
		# (the roll runs on until the hall's slope has swallowed it, at the apex + 0.2 as every house's)
		ridge_rolls(dr_, (s * (valley(d_ridge) - 0.45), d_ridge + 0.2, dzc), (s * (dxf + 0.6), d_ridge + 0.2, dzc))


def arch_core(m, uc, half, spring, rise, u0, u1, v0, top, n0=-T, n1=0.0, cuts=8):
	# a wall from u0 to u1 on a face with ONE arched opening (an ellipse `half` wide each side of uc, springing at
	# `spring`, `rise` high): its two piers, the wall over the arch in straight cuts (a ring of voussoirs hides them)
	lbox(m, u0, uc - half, v0, top, n0, n1)
	lbox(m, uc + half, u1, v0, top, n0, n1)
	pts = [ell(half, spring, rise, math.pi * k / (2 * cuts)) for k in range(2 * cuts + 1)]
	for (px, py), (qx, qy) in zip(pts, pts[1:]):
		G.prism(m, [(uc + px, py), (uc + px, top), (uc + qx, top), (uc + qx, qy)], n0, n1)


def voussoirs(m, uc, half, spring, rise, g0, g1, n0, n1, k, key=0.0, gap=0.08):
	# `k` cut stones round an elliptic arch on a face (its middle at u = uc), a joint between each; the middle one (k
	# odd) stands `key` further out and a little prouder: the keystone
	da = gap / (2 * min(half, rise))
	for i in range(k):
		kk = key if k % 2 and i == k // 2 else 0.0
		lo, hi = math.pi * i / k + da, math.pi * (i + 1) / k - da
		secs = []
		for j in range(4):
			a = lo + (hi - lo) * j / 3
			(ui, vi), (uo, vo) = (ell(half, spring, rise, a, g) for g in (g0, g1 + kk))
			nn = n1 + kk / 3
			secs.append([(uc + ui, n0, vi), (uc + uo, n0, vo), (uc + uo, nn, vo), (uc + ui, nn, vi)])
		G.sweep(m, secs)


def block_tower(out, mk, slot, x0, x1, z0, z1, y0, y1, row=1.1, length=2.2, faces="flbr", core=True):
	# a shaft of cut stone x0..x1, z0..z1 (the Kitchen's town tower): a core, then courses of chamfered blocks on the
	# faces named (f the front, l the +x side, b the back, r the -x side), every other course half a block on; the
	# front's and the back's run over the sides' ends, so a corner is whole
	if core:
		mbox(out[slot], x0 + 0.05, x1 - 0.05, y0, y1, z0 + 0.05, z1 - 0.05)
	rows = max(1, rnd((y1 - y0) / row))
	xc, zc = (x0 + x1) / 2, (z0 + z1) / 2
	hx, hz = (x1 - x0) / 2, (z1 - z0) / 2
	for key, ang, ox, oy, half in (("f", 0, xc, -z0, hx + 0.1), ("l", -math.pi / 2, x1, -zc, hz),
			("b", math.pi, xc, -z1, hx + 0.1), ("r", math.pi / 2, x0, -zc, hz)):
		if key in faces:
			t = mk()
			courses(t[slot], -half, half, y0, y1, -0.1, 0.1, rows, length, blk=pblock)
			Face(ang, ox, oy).put(out, t)


def kitchen2():
	# era 2 (LOOKS[2] of Kitchen.luau), remodelled 2026-11-19 on the owner's marks, measured on
	# views/kitchen_views_era2.webp (docs/areas/village-v2/kitchen-remodel.md, 0.0867 stud a pixel on the front): a
	# teal-timbered hall 28.6 wide and 33 deep, its roof line 19.4 over the walls, a steep roof of separate red tiles
	# (six courses a slope, verge tiles, a ridge of rolls) over a brown ridge beam; the front open between heavy corner
	# posts on stone pads under great curved braces, the plastered gable over the bolted tie beam framed by queen studs
	# and diagonals round the owner's window; the sides on a stone plinth with a mid rail, a head rail over the window
	# bay and long braces; the back's brown plank door with iron straps between two window bays over V braces, the
	# brown frame of its inner face seen through the front; the brick chimney outside the left wall under a cream cap
	# and a pot. The parts a level switches are models of their own: the tiled lean-to over the terrace (feature 5),
	# its striped awning (8), the tall wing at the right back (7), a dormer on each slope (9). Windows, lanterns,
	# flower boxes, the oven and the flag are the module's.
	hw, z0, z1 = 14.3, -5.0, 28.0
	d, zc = z1 - z0, (z0 + z1) / 2
	pitch, over, verge, TH = 0.9, 1.2, 3.0, 1.2  # (the sheet's eaves hang just over the plates, its verges far out)
	line = 19.4  # the roof's top over the walls' faces (the module's wallH)
	ridge = line + pitch * hw
	slant = math.hypot(1, pitch)
	under = ridge - TH * slant  # the slab's underside over the ridge
	raf = under - 0.6 * slant  # the gables' rafters' middle line over the ridge: under the slab
	plate, tie = (16.4, 17.2), (17.2, 18.6)
	plinth, rail = 1.8, (6.7, 7.8)
	P0, P1 = -0.1, 0.45  # a timber's back and face against the plaster's face (the posts', as they stand)
	# the timbers' faces by rank (landmark-build item 25, the owner 2026-11-19): the posts stay at P1, so the main timbers
	# (tie beams, wall plates, sills, principal rafters) stand at P1 / 0.62 and grow OUT past them, rails next, braces the
	# deepest: no outline moves, no post needs a new joint
	FM = P1 / RANK_FACE["post"]
	FR, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["brace"]
	ci = hw - 1.95  # the corner posts' inner faces (2.3 square, 0.35 proud of both walls)
	cx0, cx1, cz0, cz1 = 15.7, 22.1, 3.6, 11.0  # the chimney's shaft (the module's CX 18.9, CZ 7.3)
	rng = random.Random(23)

	def raf_y(x):
		return raf - pitch * abs(x)

	def mk():
		return {k: M() for k in K_FIELDS}

	body, lean, awning, wing, dormer = mk(), mk(), mk(), mk(), mk()
	front, back = Face(0, 0, -z0), Face(math.pi, 0, -z1)
	left, right = Face(-math.pi / 2, hw, -zc), Face(math.pi / 2, -hw, -zc)
	beam, lw = body["Beam"], body["Lower"]

	def post(t, u, v0, v1, w=1.1, n0=P0, n1=P1):
		lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, n0, n1, 0.08)

	def timber(t, u0, u1, v0, v1, n0=P0, n1=FR):
		# a rail (rank "rail"); a plate, a tie beam or a sill passes FM
		lbox(t["Beam"], u0, u1, v0, v1, n0, n1, 0.08)

	def brace(t, a, b, w, cuts):
		# a brace (rank "brace") cut on the faces it meets (`cuts`), no rivets of its own (landmark-build 24)
		tbrace(t, a, b, w, P0 + 0.01, FB, cuts, 0.8, "Shutters", False)

	def framed_brace(t, a, b, w=0.9):
		# a brace from a post's face to another's (a and b on the faces in u, 0.05 off the rails' or the plate's faces
		# in v): cut plumb on both posts and level on both rails
		su, sv = (1 if b[0] > a[0] else -1), (1 if b[1] > a[1] else -1)
		brace(t, a, b, w, [cut_u(a[0], su), cut_u(b[0], -su), cut_v(a[1] - 0.05 * sv, sv), cut_v(b[1] + 0.05 * sv, -sv)])

	def bolt(t, u, v, n=FM - 0.02, r=0.235):
		# a rivet head (landmark-build 24: few, the gable's framing first, one a spot, on the middle line of the timber
		# that runs on), its foot in the face of that timber at n (a main timber's unless told); r 0.235 is the Granary
		# era 1's 0.14 to 0.17 in the game (0.34 over HouseScale 1.45)
		G.stud(t["Shutters"], (u, n, v), (0, 1, 0), r)

	r_hv = 0.55 * slant  # (the gable rafters' half depth, upright: 1.1 wide)

	def under_r(s):
		return cut_line((0, raf - r_hv), -s * pitch, -1)

	def gable(t, wy, wh, ww):
		# a gable over its tie beam: plaster to the rafters, the rafters under the verge (mitred at the apex, seated on
		# the tie beam), queen studs and a king post cut to their undersides, a post either side of the owner's window
		# (the module's: its middle at wy, wh tall, ww wide) under a head rail, diagonals from the window posts' feet to
		# the studs' heads, short struts outside the studs up to the rafters. Rivets, the gable's framing only (item 24):
		# the studs' and the window posts' feet on the tie, the studs' and the outer struts' heads on the rafters, the head
		# rail on each post, the king post's foot on it, the apex)
		xt = (raf - tie[1]) / pitch
		G.prism(t["Wall"], [(-xt, tie[1]), (xt, tie[1]), (0, raf)], -T, 0)
		head, wp = wy + wh / 2, ww / 2 + 0.5
		tie_m = (tie[0] + tie[1]) / 2
		for s in (-1, 1):
			member(t["Beam"], (-s * 1.0, raf + pitch), (s * (hw + 2), raf_y(hw + 2)), 1.1, -0.175, FM,
				[cut_u(0, s), cut_v(tie[1], 1)])
			member(t["Beam"], (s * 7.5, tie[1]), (s * 7.5, raf + 1), 1.1, P0, P1, [under_r(s)])
			post(t, s * wp, tie[1], head, 1.0)
			brace(t, (s * (wp + 0.5), tie[1]), (s * 6.95, raf_y(6.95) - r_hv), 0.8,
				[cut_v(tie[1], 1), cut_u(s * (wp + 0.5), s), cut_u(s * 6.95, -s), under_r(s)])
			brace(t, (s * 8.05, tie[1]), (s * 10.6, raf_y(10.6) - r_hv), 0.7, [cut_v(tie[1], 1), cut_u(s * 8.05, s), under_r(s)])
			bolt(t, s * 7.5, tie_m)
			bolt(t, s * wp, tie_m)
			bolt(t, s * 7.5, raf_y(7.5))
			bolt(t, s * 10.6, raf_y(10.6))
			bolt(t, s * wp, head + 0.5, FR - 0.02)
		bolt(t, 0, raf)  # (the apex)
		timber(t, -wp - 0.5, wp + 0.5, head, head + 1.0)
		member(t["Beam"], (0, head + 1.0), (0, raf + 1), 1.0, P0, P1, [under_r(-1), under_r(1)])
		bolt(t, 0, head + 0.5, FR - 0.02)  # (the king post's foot)

	# THE FRONT: the bolted tie beam, the great curved braces from the corner posts with plaster behind them, the gable
	t = mk()
	timber(t, -hw - 0.35, hw + 0.35, tie[0], tie[1], -T - 0.3, FM)
	ax, ay = 7.1, 12.3
	ra, rb = ci - ax, tie[0] - ay
	for s in (-1, 1):
		quarter = [math.pi / 2 * k / 12 for k in range(13)]
		G.prism(t["Wall"], [(s * (ax + ra * math.cos(a)), ay + rb * math.sin(a)) for a in quarter] + [(s * ci, tie[0])],
			-T, 0)
		G.sweep(t["Beam"], [[(s * (ax + (ra + g) * math.cos(a)), nn, ay + (rb + g) * math.sin(a))
			for g, nn in ((0, P0), (1.8, P0), (1.8, FB), (0, FB))] for a in quarter])
	gable(t, 23.15, 4.65, 5.17)
	front.put(body, t)

	# the corner posts through both walls, on stone pads
	for sx in (-1, 1):
		for za, zb in ((z0 - 0.35, z0 + 1.95), (z1 - 1.95, z1 + 0.35)):
			mbox(beam, sx * ci, sx * (hw + 0.35), plinth, tie[0], za, zb, 0.1)
			mbox(body["Stone"], sx * (ci - 0.55), sx * (hw + 0.9), 0, plinth, za - 0.55, zb + 0.55, 0.12)

	# THE SIDES: a stone plinth, plaster to the wall plate and on to the roof's underside, posts, a mid rail, a head rail
	# over the window bay (the owner's window is the module's), long braces from the plate; under the right's window an X
	e = d / 2
	ce = e - 1.95
	SIDE = {  # posts (z), braces (z at the plate, z at y 11), the mid rail's runs (z), an X under the window
		1: (((2.4, 3.6), (13.9, 15.3), (20.7, 22.1)), ((2.4, z0 + 1.95), (cz1, 13.9), (z1 - 1.95, 22.1)),
			((z0 + 1.95, z1 - 1.95),), False),
		-1: (((2.4, 3.6), (9.6, 10.8), (13.9, 15.3), (20.7, 22.1)),
			((2.4, z0 + 1.95), (3.6, 9.6), (10.8, 13.9), (z1 - 1.95, 22.1)), ((z0 + 1.95, 10.8), (13.9, 22.1)), True),
	}
	for s, face in ((1, left), (-1, right)):
		posts, braces, rails, x_under = SIDE[s]
		t = mk()
		courses(t["Stone"], -ce, ce, 0, plinth, -T - 0.3, 0.3, 1, 3.0)
		wall(t["Wall"], -e, e, plinth, plate[0])
		wall(t["Wall"], -e - 0.35, e + 0.35, plate[1], line - TH * slant + 0.1)
		timber(t, -e - 0.35, e + 0.35, plate[0], plate[1], -T - 0.1, FM)
		runs = [sorted((s * (za - zc), s * (zb - zc))) for za, zb in rails]
		for za, zb in posts:
			post(t, s * ((za + zb) / 2 - zc), plinth, plate[0], zb - za)
		for u0, u1 in runs:
			timber(t, u0, u1, rail[0], rail[1])
		u0, u1 = sorted((s * (15.3 - zc), s * (20.7 - zc)))
		timber(t, u0, u1, 13.2, 14.3)
		for za, zb in braces:
			framed_brace(t, (s * (za - zc), plate[0] - 0.05), (s * (zb - zc), 11.0))
		if x_under:
			framed_brace(t, (u0, plinth + 0.05), (u1, rail[0] - 0.05), 0.8)
			framed_brace(t, (u0, rail[0] - 0.05), (u1, plinth + 0.05), 0.8)
			bolt(t, (u0 + u1) / 2, (plinth + rail[0]) / 2, FB - 0.01)  # (where the X crosses: the one rivet of a side wall)
		face.put(body, t)

	# THE BACK: the plinth to the door's jambs, the brown plank door with two iron straps and a ring, a window bay
	# either side (the module's windows) on a sill rail over V braces, a head rail across, a strut pair over each window
	# bay, the bolted tie beam, the gable; inside, the brown frame the front shows: a boarded dado, rails and posts
	t = mk()
	dw2, dh = 2.2, 11.7  # half the door's width, its head
	wall(t["Wall"], -hw, hw, 0.24, tie[0])
	timber(t, -hw - 0.35, hw + 0.35, tie[0], tie[1], -T - 0.3, FM)
	timber(t, -ci, ci, 12.2, 13.4)
	for s in (-1, 1):
		u0, u1 = sorted((s * 3.3, s * ci))
		courses(t["Stone"], u0, u1, 0, plinth, -T - 0.3, 0.3, 1, 3.0)
		post(t, s * 2.75, 0, tie[0])
		for u in (6.05, 10.45):
			post(t, s * u, plinth, tie[0])
		a, b = sorted((s * 6.6, s * 9.9))
		timber(t, a, b, 6.8, 7.5)
		# the V under the window and the strut pair over it, cut on the posts, the rails and each other (mitred where
		# they meet at 8.25), a rivet at each meeting (no rivets on the posts or the sill rail, landmark-build 24)
		for ua, va, vb in ((6.6, 6.75, plinth + 0.05), (9.9, 6.75, plinth + 0.05), (6.6, 13.45, tie[0] - 0.05),
				(9.9, 13.45, tie[0] - 0.05)):
			framed_brace(t, (s * ua, va), (s * 8.25, vb), 0.8)
		bolt(t, s * 8.25, plinth + 0.5, FB - 0.01)
		bolt(t, s * 8.25, tie[0] - 0.5, FB - 0.01)
	dr = t["Lower"]
	for k in range(5):
		for n0, n1 in ((-0.02, 0.2), (-T - 0.22, -T + 0.02)):
			lbox(dr, -dw2 + k * 0.88 + 0.03, -dw2 + (k + 1) * 0.88 - 0.03, 0.24, dh, n0, n1)
	lbox(dr, -dw2 - 0.1, dw2 + 0.1, dh, 12.2, -0.05, 0.25, 0.04)
	for v in (3.2, 9.4):
		lbox(t["Shutters"], -dw2 + 0.12, dw2 - 0.12, v - 0.32, v + 0.32, 0.2, 0.3, 0.03)
	ring(t["Shutters"], (-1.2, 0.36, 5.9), 0.45, 0.09)
	nin0, nin1 = -T - 0.22, -T + 0.02  # the inner face
	for s in (-1, 1):
		u0, u1 = sorted((s * dw2, s * (hw - T)))
		k = max(1, rnd(u1 - u0))
		st = (u1 - u0) / k
		for j in range(k):
			lbox(dr, u0 + j * st + 0.03, u0 + (j + 1) * st - 0.03, 0.24, 3.3, nin0 - (0.05 if j % 2 else 0.0), nin1)
		lbox(dr, u0, u1, 3.3, 4.1, nin0 - 0.08, nin1, 0.05)
		for u in (2.75, 6.05, 10.45):
			lbox(dr, s * u - 0.5, s * u + 0.5, 4.1, plate[0], nin0 - 0.1, nin1, 0.06)
		a, b = sorted((s * 6.6, s * 9.9))
		lbox(dr, a, b, 6.8, 7.5, nin0 - 0.06, nin1, 0.05)
	lbox(dr, -(hw - T), hw - T, 12.2, 13.2, nin0 - 0.08, nin1, 0.05)
	gable(t, 22.9, 3.9, 4.34)
	back.put(body, t)

	# the floor where the yard's pad does not reach (the module's HallFloor is its collision), two trusses, the ridge
	# beam whose ends show under both verges
	mbox(body["Stone"], -hw + T, hw - T, 0, 0.24, z0, z1 - T)
	# (as the hamlet's: rafters mitred at the apex and seated on the tie, the king post's head and the struts cut to
	# their undersides, a rivet on both faces of every joint)
	raf_in = under - 0.5 * slant
	kr = (raf_in - plate[1] - 0.4) / (hw - 0.7)
	ku = raf_in - 0.45 * math.hypot(1, kr)
	wi = hw - T + 0.05

	def truss_rivets(x, y, zt, half):
		for sz in (-1, 1):
			mrivet(body["Shutters"], (x, y, zt + sz * half), (0, 0, sz), 0.235)

	for zt in (z0 + d / 3, z0 + 2 * d / 3):
		mbox(lw, -wi, wi, plate[0], plate[1], zt - 0.45, zt + 0.45, 0.08)
		G.prism(lw, [(-0.45, plate[1]), (0.45, plate[1]), (0.45, ku - kr * 0.45), (0, ku), (-0.45, ku - kr * 0.45)],
			-zt - 0.45, -zt + 0.45)
		truss_rivets(0, plate[1] + 0.45, zt, 0.45)
		for s in (-1, 1):
			f = (s * (hw - 0.7), plate[1] + 0.4)
			mbar_cut(lw, (f[0] + s * 1.0, f[1] - kr * 1.0, zt), (-s * 0.5, raf_in + kr * 0.5, zt), 0.8, 0.9,
				[((0, plate[1], zt), (0, 1, 0)), ((s * wi, 0, zt), (-s, 0, 0)), ((0, 0, zt), (s, 0, 0))])
			truss_rivets(s * 0.6, raf_in - kr * 0.6, zt, 0.4)
			a, b = (s * 0.45, plate[1] + 1.6), (s * 6.5, ku - kr * 6.5 - 0.3)
			du, dv = b[0] - a[0], b[1] - a[1]
			mbar_cut(lw, (a[0] - du * 0.2, a[1] - dv * 0.2, zt), (b[0] + du * 0.2, b[1] + dv * 0.2, zt), 0.6, 0.6,
				[((s * 0.45, 0, zt), (s, 0, 0)), ((0, ku, zt), (-s * kr, -1, 0))])
			truss_rivets(a[0] + du * 0.12, a[1] + dv * 0.12, zt, 0.3)
	mbox(lw, -0.85, 0.85, 28.6, 30.5, z0 - 0.9, z1 + 0.9, 0.08)

	# THE ROOF: six courses of separate tiles a slope, verge tiles along both gables, a ridge of rolls
	rf = body["Roof"]
	ex, ey = hw + over, line - pitch * over
	for s in (-1, 1):
		tile_roof(rf, "z", (s * ex, ey), (0, ridge), z0 - verge, z1 + verge, TH)
		for z in (z0 - verge + 0.45, z1 + verge - 0.45):  # (a thick band over the slab's edge, as the sheet's)
			verge_tiles(rf, (s * (ex + 0.15), ey, z), (0, ridge, z), off=(s * pitch * 0.3 / slant, 0.3 / slant, 0))
	ridge_rolls(rf, (0, ridge + 0.25, z0 - verge - 0.3), (0, ridge + 0.25, z1 + verge + 0.3))

	# THE CHIMNEY outside the left wall: bricks over a mortar core, a plastered breast between it and the wall (the
	# sheet's front shows plaster there), a cream cap in two courses at ridge + 1, a brick pot (the module's flue and
	# smoke stand on it)
	cm, mo = body["Chimney"], body["Cap"]
	top_b = ridge + 1.0
	hb = top_b / rnd(top_b / 0.95)
	mbox(mo, cx0 + 0.06, cx1 - 0.06, 0, top_b, cz0 + 0.06, cz1 - 0.06)
	mbox(body["Wall"], hw - 0.1, cx0 + 0.05, plinth, line - TH * slant, cz0 + 0.4, cz1 - 0.4)
	mbox(body["Stone"], hw - 0.1, cx0 + 0.05, 0, plinth, cz0 + 0.3, cz1 - 0.3, 0.08)

	def bricks(f, u0, u1, v0, v1, length=2.4):
		t = mk()
		n = max(1, rnd((u1 - u0) / length))
		step = (u1 - u0) / n
		for r in range(rnd((v1 - v0) / hb)):
			cuts = [u0 + step * k for k in range(n + 1)]
			if r % 2:
				cuts = [u0] + [u0 + step * (k + 0.5) for k in range(n)] + [u1]
			for a, b in zip(cuts, cuts[1:]):
				lbox(t["Chimney"], a + 0.05, b - 0.05, v0 + r * hb + 0.05, v0 + (r + 1) * hb - 0.05, -0.1,
					0.05 + 0.04 * rng.random())
		f.put(body, t)

	bricks(Face(-math.pi / 2, cx1, -(cz0 + cz1) / 2), -(cz1 - cz0) / 2, (cz1 - cz0) / 2, 0, top_b)
	bricks(Face(0, 0, -cz0), cx0, cx1, 0, top_b)
	bricks(Face(math.pi, 0, -cz1), -cx1, -cx0, 0, top_b)
	eave_v = rnd(17.0 / hb) * hb  # (below the eave the plastered breast hides the shaft's inner face)
	bricks(Face(math.pi / 2, cx0, -(cz0 + cz1) / 2), -(cz1 - cz0) / 2, (cz1 - cz0) / 2, eave_v, top_b)
	ccx, ccz = (cx0 + cx1) / 2, (cz0 + cz1) / 2
	for v0, v1 in ((top_b, top_b + 1.1), (top_b + 1.2, top_b + 2.3)):
		mbox(mo, cx0 - 0.6, cx1 + 0.6, v0, v1, cz0 - 0.6, cz1 + 0.6, 0.12)
	mbox(mo, cx0 - 0.4, cx1 + 0.4, top_b + 1.0, top_b + 1.3, cz0 - 0.4, cz1 + 0.4)
	mbox(cm, ccx - 2.0, ccx + 2.0, top_b + 2.3, top_b + 3.6, ccz - 2.0, ccz + 2.0, 0.1)
	mbox(cm, ccx - 2.2, ccx + 2.2, top_b + 3.6, top_b + 4.03, ccz - 2.2, ccz + 2.2, 0.08)

	# THE LEAN-TO along the right wall's front half (feature 5; the module's terrace): brown posts on stone pads in
	# two rows, a beam on each row with brackets, rafters from a ledger on the wall, four courses of tiles (its Roof,
	# only until the awning comes) with verge tiles
	lz0, lz1, l_hi, l_sl, l_out, l_th = -7.2, 9.2, 16.3, 0.31, -28.8, 0.6  # (its top just under the right wall's plate)
	ls = math.hypot(1, l_sl)
	l_ey = l_hi - l_sl * (-hw - l_out)

	def lu(x):
		# the lean-to's tiles' underside over x
		return l_hi - l_sl * (-hw - x) - l_th * ls

	tile_roof(lean["Roof"], "z", (l_out, l_ey), (-hw, l_hi), lz0, lz1, l_th)
	for z in (lz0 + 0.4, lz1 - 0.4):
		verge_tiles(lean["Roof"], (l_out - 0.1, l_ey, z), (-hw - 0.1, l_hi, z), off=(-l_sl * 0.45 / ls, 0.45 / ls, 0))
	lb, li = lean["Lower"], lean["Shutters"]
	mbox(lb, -hw - 0.6, -hw, lu(-hw) - 1.0, lu(-hw) - 0.1, lz0 + 0.3, lz1 - 0.3, 0.05)
	rz = [lz0 + 0.5 + k * (lz1 - lz0 - 1.0) / 5 for k in range(6)]
	for z in rz:
		mbar(lb, (-hw - 0.3, lu(-hw - 0.3) - 0.4, z), (l_out + 0.4, lu(l_out + 0.4) - 0.4, z), 0.55, 0.7)
	# the posts' knee braces cut on the post's side and the beam's underside, a rivet near each end; a rivet where each
	# rafter sits on a beam and on each post's head (the owner's joints, 2026-11-19)
	for px in (-15.9, -26.2):
		top_p = lu(px) - 1.75  # under the rafters
		mbox(lb, px - 0.5, px + 0.5, top_p, top_p + 1.0, lz0 + 0.2, lz1 - 0.2, 0.06)
		for pz in (-6.4, 8.4):
			mbox(lean["Stone"], px - 1.0, px + 1.0, 0, 0.6, pz - 1.0, pz + 1.0, 0.08)
			mbox(lb, px - 0.6, px + 0.6, 0.6, top_p, pz - 0.6, pz + 0.6, 0.07)
			mrivet(li, (px - 0.6, top_p - 0.4, pz), (-1, 0, 0), 0.235)  # (the one rivet of each post, under its beam)
			dz = 1 if pz < 1 else -1
			p, q = (top_p - 2.6, pz), (top_p + 0.1, pz + dz * 2.4)
			dv, dw = q[0] - p[0], q[1] - p[1]
			mbar_cut(lb, (px, p[0] - dv * 0.2, p[1] - dw * 0.2), (px, q[0] + dv * 0.2, q[1] + dw * 0.2), 0.45, 0.55,
				[((px, 0, pz + dz * 0.6), (0, 0, dz)), ((px, top_p, pz), (0, -1, 0))])

	# THE AWNING over the lean-to (feature 8, in place of its tiles): thirteen red and white stripes sagging a little
	# from the hall's eave to the outer row, a scalloped valance along the outer edge and down both ends
	aw_red, aw_white = awning["Roof"], awning["Cap"]

	def a_y(x):
		f = (-hw - x) / (-hw - l_out)
		return l_hi + 0.15 + (12.8 - l_hi) * f - 0.5 * math.sin(math.pi * f)

	xs = [-hw - (-hw - l_out) * j / 8 for j in range(9)]
	za_, zb_ = lz0 - 0.3, lz1 + 0.3
	for k in range(13):
		za, zb = za_ + (zb_ - za_) * k / 13, za_ + (zb_ - za_) * (k + 1) / 13
		m = aw_red if k % 2 == 0 else aw_white
		G.sweep(m, [[(x, -za, a_y(x)), (x, -zb, a_y(x)), (x, -zb, a_y(x) + 0.15), (x, -za, a_y(x) + 0.15)] for x in xs])
		t = mk()
		uc, hw_ = -(za + zb) / 2, (zb - za) / 2
		top_v = a_y(l_out) + 0.15
		G.prism(t["Roof" if k % 2 == 0 else "Cap"], [(-zb, top_v), (-za, top_v)] + [(uc + hw_ * math.cos(a), top_v - 1.2 - 0.5 *
			math.sin(a)) for a in (math.pi * j / 6 for j in range(7))], -0.06, 0.06)
		Face(math.pi / 2, l_out, 0).put(awning, t)
	for zf, f in ((za_, Face(0, 0, -za_)), (zb_, Face(math.pi, 0, -zb_))):
		sg = 1 if zf < 0 else -1  # (the back end's u is -x)
		for k in range(11):
			x0, x1 = xs[0] + (l_out - xs[0]) * k / 11, xs[0] + (l_out - xs[0]) * (k + 1) / 11
			t = mk()
			v0, v1 = a_y(x0) + 0.15, a_y(x1) + 0.15
			# the flap's top along the cloth, its foot a scallop from x1's side back to x0's
			foot = [(sg * (x1 + (x0 - x1) * q), v1 + (v0 - v1) * q - 0.9 - 0.4 * math.sin(math.pi * q))
				for q in (j / 6 for j in range(7))]
			G.prism(t["Roof" if k % 2 == 0 else "Cap"], [(sg * x0, v0), (sg * x1, v1)] + foot, -0.06, 0.06)
			f.put(awning, t)

	# THE WING at the right back (feature 7): two storeys of teal frame on a stone plinth, the owner's windows (the
	# module's) in its front and its right wall, its own tiled roof with the ridge front to back, plaster above the
	# hall's roof on the inner side
	wx1, wz0, wz1 = -23.3, 10.4, 25.4
	wxc, wzc, whw, wl = (-hw + wx1) / 2, (wz0 + wz1) / 2, (-hw - wx1) / 2, (wz1 - wz0) / 2
	w_pl, w_line, wpch, w_th = (20.7, 21.5), 23.4, 0.95, 0.8
	wsl = math.hypot(1, wpch)
	w_ridge = w_line + wpch * whw
	w_raf = w_ridge - w_th * wsl - 0.5 * wsl

	def w_raf_y(u):
		return w_raf - wpch * abs(u)

	w_hv = 0.45 * wsl  # (the wing's gable rafters' half depth, upright)

	def wing_gable(t, uc):
		# its rafters mitred at the apex and seated on the plate, the king post and the struts cut to their undersides
		xt = (w_raf - w_pl[1]) / wpch
		G.prism(t["Wall"], [(uc - xt, w_pl[1]), (uc + xt, w_pl[1]), (uc, w_raf)], -T, 0)
		under_w = [cut_line((uc, w_raf - w_hv), -s * wpch, -1) for s in (-1, 1)]
		for s, cut_s in zip((-1, 1), under_w):
			member(t["Beam"], (uc - s * 1.0, w_raf + wpch), (uc + s * (whw + 2), w_raf_y(whw + 2)), 0.9, -0.1, FM,
				[cut_u(uc, s), cut_v(w_pl[1], 1)])
			brace(t, (uc + s * 0.45, w_pl[1]), (uc + s * 2.6, w_raf_y(2.6) - w_hv), 0.6,
				[cut_u(uc + s * 0.45, s), cut_v(w_pl[1], 1), cut_s])
		member(t["Beam"], (uc, w_pl[1]), (uc, w_raf + 1), 0.9, P0, P1, under_w)
		bolt(t, uc, w_pl[1] + 0.4, FR - 0.02)  # (the king post's foot)
		bolt(t, uc, w_raf, FM - 0.02)  # (the apex)

	def storeys(t, u0, u1, posts, braces):
		# a wall of the wing from u0 to u1: plinth, plaster, mid rail, head rail, plate, posts and braces (u, v, u, v),
		# a rivet where each post meets the rails and the plate
		courses(t["Stone"], u0 + 0.6, u1 - 0.6, 0, plinth, -T - 0.3, 0.3, 1, 3.0)
		wall(t["Wall"], u0, u1, plinth, w_pl[0])
		for v0, v1 in (rail, (13.2, 14.3)):
			timber(t, u0, u1, v0, v1)
		timber(t, u0 - 0.3, u1 + 0.3, w_pl[0], w_pl[1], -T - 0.1, FM)
		for u, w in posts:
			post(t, u, plinth, w_pl[0], w)
		for a, b in braces:
			framed_brace(t, a, b, 0.8)

	t = mk()  # (its windows at x -19.9, between the corner post and the post at -17, clear of the hall's eave)
	storeys(t, wx1, -hw, ((wx1 + 0.3, 1.3), (-17.0, 1.0), (-hw - 0.6, 1.2)), ())
	wing_gable(t, wxc)
	Face(0, 0, -wz0).put(wing, t)
	t = mk()
	storeys(t, hw, -wx1, ((-wx1 - 0.3, 1.3), (-wxc, 1.0), (hw + 0.6, 1.2)),
		(((hw + 1.2, w_pl[0] - 0.05), (-wxc - 0.5, 14.35)), ((-wx1 - 0.65, w_pl[0] - 0.05), (-wxc + 0.5, 14.35)),
			((hw + 1.2, rail[1] + 0.05), (-wxc - 0.5, 13.15)), ((-wx1 - 0.65, rail[1] + 0.05), (-wxc + 0.5, 13.15))))
	wing_gable(t, -wxc)
	Face(math.pi, 0, -wz1).put(wing, t)
	t = mk()
	storeys(t, -wl, wl, ((-wl + 0.3, 1.3), (-2.95, 1.0), (2.75, 1.0), (wl - 0.3, 1.3)),
		(((-wl + 0.65, w_pl[0] - 0.05), (-3.45, 14.35)), ((wl - 0.65, w_pl[0] - 0.05), (3.25, 14.35)),
			((-wl + 0.65, rail[1] + 0.05), (-3.45, 13.15)), ((wl - 0.65, rail[1] + 0.05), (3.25, 13.15))))
	wall(t["Wall"], -wl - 0.3, wl + 0.3, w_pl[1], w_line - w_th * wsl + 0.1)
	Face(math.pi / 2, wx1, -wzc).put(wing, t)
	t = mk()
	wall(t["Wall"], -wl, wl, tie[0], w_line - w_th * wsl + 0.1)
	timber(t, -wl - 0.3, wl + 0.3, w_pl[0], w_pl[1], -T - 0.1, FM)
	Face(-math.pi / 2, -hw, -wzc).put(wing, t)
	for z in (wz0, wz1):
		mbox(wing["Beam"], wx1 - 0.35, wx1 + 0.95, plinth, w_pl[0], z - 0.65, z + 0.65, 0.08)
	wr = wing["Roof"]
	w_ey = w_line - wpch * 1.0
	for eave in ((-hw, w_line), (wx1 - 1.0, w_ey)):
		tile_roof(wr, "z", eave, (wxc, w_ridge), wz0 - 1.0, wz1 + 1.0, w_th)
		sg = 1 if eave[0] > wxc else -1
		for z in (wz0 - 0.6, wz1 + 0.6):
			verge_tiles(wr, (eave[0] + 0.05 * sg, eave[1], z), (wxc, w_ridge, z), off=(sg * wpch * 0.5 / wsl, 0.5 / wsl, 0))
	ridge_rolls(wr, (wxc, w_ridge + 0.1, wz0 - 1.2), (wxc, w_ridge + 0.1, wz1 + 1.2))

	# THE DORMERS, one on each slope (feature 9): a plastered face at |x| 10 over a sill on the tiles, corner posts, a
	# head rail, its gable with rafters and a king post, plaster cheeks down to the hall's roof, a tiled roof whose
	# ridge runs in to the valley (the owner's window in each face is the module's)
	dz0, dz1, dxf, d_line, dpch, d_th = -0.1, 6.9, 10.0, 26.6, 0.95, 0.5
	dzc, dhw = (dz0 + dz1) / 2, (dz1 - dz0) / 2
	dsl = math.hypot(1, dpch)
	d_ridge = d_line + dpch * dhw
	d_raf = d_ridge - d_th * dsl - 0.35 * dsl

	def valley(y):
		# where the dormer's roof at the height y meets the hall's
		return (ridge - y) / pitch

	d_hv = 0.35 * dsl  # (the dormer's rafters' half depth, upright)
	under_d = [cut_line((0, d_raf - d_hv), -sg * dpch, -1) for sg in (-1, 1)]
	for s in (-1, 1):
		t = mk()
		wall(t["Wall"], -dhw, dhw, 22.2, d_line)
		xt = (d_raf - d_line + 0.6) / dpch
		G.prism(t["Wall"], [(-xt, d_line - 0.6), (xt, d_line - 0.6), (0, d_raf)], -T, 0)
		timber(t, -dhw - 0.3, dhw + 0.3, 22.9, 23.55, P0, FM)
		# its rafters mitred at the apex and cut plumb at the tiles' edge, the king post cut to their undersides, a
		# rivet on every joint (the owner's, 2026-11-19; the era-3 dormers' way)
		for sg in (-1, 1):
			post(t, sg * (dhw - 0.35), 23.55, 25.9, 0.7)
			bolt(t, sg * (dhw - 0.35), 25.5, FR - 0.02)  # (the post's head on the head rail)
			member(t["Beam"], (-sg * 0.6, d_raf + dpch * 0.6), (sg * (dhw + 1.5), d_raf - dpch * (dhw + 1.5)), 0.7, -0.05,
				FM, [cut_u(0, sg), cut_u(sg * (dhw + 0.5), -sg)])
		timber(t, -dhw + 0.2, dhw - 0.2, 25.9, 26.4)
		member(t["Beam"], (0, 26.4), (0, d_raf + 1), 0.6, P0, P1, under_d)
		bolt(t, 0, 26.75, FR - 0.02)  # (the king post's foot)
		bolt(t, 0, d_raf, FM - 0.02)  # (the apex)
		(Face(-math.pi / 2, dxf, -dzc) if s > 0 else Face(math.pi / 2, -dxf, -dzc)).put(dormer, t)
		for zf, f, su in ((dz0, Face(0, 0, -dz0), s), (dz1, Face(math.pi, 0, -dz1), -s)):
			t = mk()
			G.prism(t["Wall"], [(su * dxf, 22.8), (su * dxf, d_line - 0.05), (su * (valley(d_line) - 0.2), d_line - 0.05)],
				-T, 0)
			lbox(t["Beam"], su * (valley(d_line) + 0.3), su * (dxf + 0.3), d_line - 0.55, d_line - 0.05, P0, FM, 0.06)
			f.put(dormer, t)
		dr_ = dormer["Roof"]
		for eave_z, sz in ((dz0 - 0.6, 1), (dz1 + 0.6, -1)):
			ey_ = d_line - dpch * 0.6

			def yd(p, eave_z=eave_z, ey_=ey_):
				return ey_ + dpch * abs(p - eave_z)

			if s > 0:
				tile_roof(dr_, "x", (eave_z, ey_), (dzc, d_ridge), 0.0, dxf + 0.5, d_th, cut0=lambda p, yd=yd: valley(yd(p)))
			else:
				tile_roof(dr_, "x", (eave_z, ey_), (dzc, d_ridge), -dxf - 0.5, 0.0, d_th, cut=lambda p, yd=yd: -valley(yd(p)))
			verge_tiles(dr_, (s * (dxf + 0.3), ey_, eave_z), (s * (dxf + 0.3), d_ridge, dzc),
				off=(0, 0.45 / dsl, -sz * dpch * 0.45 / dsl))
		ridge_rolls(dr_, (s * (valley(d_ridge) - 0.3), d_ridge + 0.05, dzc), (s * (dxf + 0.6), d_ridge + 0.05, dzc))

	def rows(name, dd):
		return [(f"{name}_{k}", dd[k], (0, 0, 0), k, 35) for k in K_FIELDS if dd[k].v]

	return dict(body=rows("KitchenBody2", body), lean=rows("KitchenLean2", lean), awning=rows("KitchenAwning2", awning),
		wing=rows("KitchenWing2", wing), dormer=rows("KitchenDormer2", dormer))


def kitchen3():
	# era 3, the town (LOOKS[3] of Kitchen.luau), remodelled 2026-11-19 on views/kitchen_views_era3.webp (0.084 stud a
	# pixel on the front; docs/areas/village-v2/kitchen-remodel.md, "Era 3"): a storey of pale cut stone 13.4 high
	# with ONE great elliptic arch of voussoirs, a half-timbered gable over it round an oval frame for the emblem (14);
	# a steep roof of separate red tiles (pitch 1, its line 19 over the nave's walls, the ridge 33.3) running on as
	# shallow catslides over a closed room on the left and over the loggia and the wing on the right; the great stone
	# tower outside the left room, a pot on it for the flue; the loggia's arch to the terrace on the right side; the
	# wing's cross gable at the right back; a dormer on each slope (9); the back's plank door in a ring of voussoirs.
	# The turret on the tower (15) is its own model. Windows, lanterns, flower boxes, the oven, the terrace, the flag
	# and the emblem are the module's.
	hw, z0, z1 = 14.3, -5.0, 30.0
	d, zc = z1 - z0, (z0 + z1) / 2
	pitch, line, TH, verge = 1.0, 19.0, 1.2, 1.6
	ridge = line + pitch * hw
	slant = math.hypot(1, pitch)
	under = ridge - TH * slant  # the slab's underside over the ridge
	raf = under - 0.55 * slant  # the gables' rafters' middle line over the ridge: flush under the slab (item 28)
	XL, XR = 20.3, -24.0  # the left room's outer wall; the loggia's arcade and the wing's gable
	ap, ATH = 0.45, 0.9  # the catslides' pitch and thickness
	aslant = math.hypot(1, ap)
	stone, jetty = 13.4, 14.5  # the stone storey's head, the jetty beam's top
	P1 = 0.45  # (the posts' face)
	# the owner's standard (landmark-build 22 to 28, the Granary's and the Kitchen's era 2 the worked examples,
	# 2026-11-20): timbers by rank (the posts stand at P1, so the main timbers at P1 / 0.62 and grow OUT past them: no
	# outline moves), the era's one tile, the gables' rafters flush under the slab, dark iron rivets by item 24
	FM = P1 / RANK_FACE["post"]
	FR, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["brace"]
	RO = 0.2  # (a ridge roll's middle over the slab's apex: seated as every house's; lifted it floated, the owner 2026-11-20)
	A_HALF, A_SPRING, A_RISE, A_RING = 9.5, 9.0, 4.1, 2.5  # the great arch (the module's BAY)
	L_ZC, L_HALF, L_SPRING, L_RISE, L_RING = 5.5, 6.9, 8.4, 3.6, 1.3  # the loggia's, its middle at z 5.5
	D_HALF, D_SPRING, D_RING = 2.7, 6.2, 1.6  # the back door's
	W_Z0, w_pch, w_th, w_eave = 13.0, 0.69, 0.8, 14.2  # the wing: from z 13 back, its ridge along x, eaves 1 out
	w_zc = (W_Z0 + z1) / 2
	wsl = math.hypot(1, w_pch)
	w_ridge = w_eave + w_pch * (w_zc - W_Z0 + 1.0)
	T_X1, T_Z0, T_Z1 = 27.0, 2.7, 12.1  # the tower's foot
	S_X1, S_Z0, S_Z1 = 26.3, 3.3, 11.5  # its shaft over the string course
	tcx, tcz = (XL + S_X1) / 2, (S_Z0 + S_Z1) / 2  # (the module's CX, CZ: the pot, its flue and the smoke)
	t_top = ridge + 1.1
	OVAL = (20.4, 6.9, 4.0, 0.8)  # the emblem's frame: its middle's height, its half width and height, the timber
	# (the stone storey's windows bring their own ring of stones: the module's Window_Arch. The owner, 2026-11-19: one
	# ring a window; the body's rings round them went)

	def mk():
		return {k: M() for k in K_FIELDS}

	def ya(x):
		# a catslide's top over x
		return line - ap * (abs(x) - hw)

	def ya_u(x):
		return ya(x) - ATH * aslant

	def raf_y(x):
		return raf - pitch * abs(x)

	def yw(z):
		# the wing roof's top over z
		return w_ridge - w_pch * abs(z - w_zc)

	def yw_u(z):
		return yw(z) - w_th * wsl

	def wing_valley(z):
		# how far out (|x|) the wing's roof at z runs in to the nave's slope or a catslide
		y = yw(z)
		return ridge - y if y >= line else hw + (line - y) / ap

	def aisle_cut(x, s):
		# where the right catslide over x meets the wing's front slope (s -1) or its back slope (s 1)
		return w_zc + s * (w_ridge - ya(x)) / w_pch

	def arch_gap(half, spring, rise, ring):
		# block_rows' gap round an arch and its ring of voussoirs
		def gap(v):
			if v <= spring:
				return half
			q = (v - spring) / (rise + ring)
			return (half + ring) * math.sqrt(max(0.0, 1 - q * q))
		return gap

	def stone_rows(t, u0, u1, gap=None):
		# the stone storey's face: a plinth course standing out, nine courses over it (the sheet's blocks, 1.4 by 3)
		block_rows(t["Lower"], u0, u1, 0, 1.0, -0.05, 0.3, 1, 3.2, gap, blk=pblock)
		block_rows(t["Lower"], u0, u1, 1.0, stone, -0.05, 0.14, 9, 3.0, gap, blk=pblock)

	def rivet(t, u, v, n=None, r=0.235):
		# a dark iron head (item 24: few, the gable's framing first, one a spot, on the middle line of the timber that runs
		# on), its foot just in the face of that timber at n (a main timber's unless told); r 0.235 is the Granary era 1's
		# 0.14 to 0.17 in the game (0.34 over HouseScale 1.45)
		G.stud(t["Iron"], (u, FM - 0.02 if n is None else n, v), (0, 1, 0), r)

	JM = (stone + jetty) / 2  # (the jetty beam's middle line)

	def impost(t, half, ring, spring):
		for s in (-1, 1):
			lbox(t["Frame"], s * (half - 0.25), s * (half + ring + 0.3), spring - 0.55, spring, -T - 0.12, 0.42, 0.06)

	# the gables' timbers, every joint tight with a rivet on it (the owner, 2026-11-19): the barge rafters mitred at the
	# apex and ending on the corner post at the nave's wall line; the catslides' rafters from that post down to the jetty
	# beam's end, seated on its top; posts cut to the rafters' undersides; braces cut into their corners
	hr = 0.55 * slant  # (the barge rafters' half depth, upright: 1.1 wide)
	ru = raf - hr  # (their underside over the ridge line)
	hc = 0.4 * aslant  # (the catslides' rafters': 0.8 wide)
	cat_top = ya_u(hw) - 0.02  # (their top at the nave's wall line, flush under the slab)
	cat_mid = lambda u: cat_top - hc - ap * (abs(u) - hw)  # (a catslide rafter's middle line over u)

	def under_rafters():
		return [cut_line((0, ru), -pitch, -1), cut_line((0, ru), pitch, -1)]

	def gable_post(t, u, v0, w, n1=0.45, foot=True):
		# a stud from the jetty beam to the rafters' underside: its foot's rivet on the beam, its head's on the rafter
		# (item 24: on the middle line of the timber that runs on); the king post has its own
		member(t["Beam"], (u, v0), (u, ridge + 2), w, -0.1, n1, under_rafters())
		if u:
			rivet(t, u, raf - pitch * abs(u))
		if foot:
			rivet(t, u, JM)

	def barge(t, s):
		inner = hw - 0.5  # (the corner post's inner face)
		member(t["Beam"], (-s * 1.5, raf + pitch * 1.5), (s * (inner + 2), raf - pitch * (inner + 2)), 1.1, -0.175, FM,
			[cut_u(0, s), cut_u(s * inner, -s)])
		rivet(t, s * (inner - 0.5), raf - pitch * (inner - 0.5))
		# the last nave tiles stop short of the wall line: the barge's end grows up to the catslide's underside, run on
		# inwards, so no plaster shows between it, the corner post and the tiles
		top_i, cat_i = raf + hr - pitch * inner, ya_u(hw) - 0.02 + ap * (hw - inner)
		u0 = inner - (cat_i - top_i) / (pitch - ap)
		plate(t["Beam"], [(s * u0, raf + hr - pitch * u0), (s * inner, top_i), (s * inner, cat_i)], -0.175, FM)

	def corner_post(t, s, v0):
		# where the nave's slope meets the catslide: up to the catslide's underside, its line run on inwards (the nave's
		# slab ends short of the wall line at the gable, so a post cut to the nave's underside left a notch of plaster);
		# one post a corner, no rivet on it (item 24)
		member(t["Beam"], (s * hw, v0), (s * hw, ridge), 1.0, -0.1, 0.45, [cut_line((s * hw, ya_u(hw) - 0.02), -s * ap, -1)])

	def cat_rafter(t, s, end, v0):
		cv = cat_top - hc
		member(t["Beam"], (s * (hw - 1), cv + ap), (end + s * 3, cv - ap * (abs(end) - hw + 3)), 0.8, -0.1, FM,
			[cut_u(s * (hw + 0.5), s), cut_u(end, -s), cut_v(v0, 1)])
		rivet(t, s * (hw + 0.95), cv - ap * 0.95)
		# (its foot's rivet: by its end, or where it still stands deep on the jetty beam when it runs on to a corner post
		# and thins out along the beam's top: the owner, 2026-11-19, the rafter to meet the beam)
		uj = hw + (cv - hc - v0) / ap
		uf = min(abs(end) - 0.6, uj + 0.35)
		rivet(t, s * uf, max(v0 + 0.36, cv - ap * (uf - hw)))

	def cat_post(t, u, v0, w):
		# a stud under the catslide's rafter: its foot's rivet on the jetty beam, its head's on the rafter
		s = 1 if u > 0 else -1
		bot = cat_top - 2 * hc  # (the catslide rafter's underside at the wall line)
		member(t["Beam"], (u, v0), (u, ridge), w, -0.1, 0.45, [cut_line((s * hw, bot), -s * ap, -1)])
		rivet(t, u, JM)
		rivet(t, u, cat_mid(u))

	def brace(t, a, b, w, cuts):
		# the thinnest rank, set the deepest; its rivets are on the timbers it meets (item 24), not on it
		du, dv = b[0] - a[0], b[1] - a[1]
		member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, -0.09, FB, cuts)

	body, tur = mk(), mk()

	# THE FRONT: the stone storey round the great arch (its piers, the wall over it, courses, voussoirs on imposts), the
	# side bays' stone rings (the module's windows, 13), the jetty beam with bolts; the gable's plaster round the oval
	# frame and its dark-wood panel, the king post, posts, rails and braces; the catslides' fronts over the side bays,
	# the rafters under every verge, the right corner's post
	t = mk()
	arch_core(t["Lower"], 0, A_HALF, A_SPRING, A_RISE, XR, XL, 0, jetty)
	stone_rows(t, XR, XL + 0.12, arch_gap(A_HALF, A_SPRING, A_RISE, A_RING))
	voussoirs(t["Frame"], 0, A_HALF, A_SPRING, A_RISE, 0.0, A_RING, -T - 0.05, 0.35, 11, 0.5)
	impost(t, A_HALF, A_RING, A_SPRING)
	ring_x = (A_HALF + A_RING) * math.sqrt(1 - ((stone - A_SPRING) / (A_RISE + A_RING)) ** 2)  # (at the jetty's foot)

	def ring_u(v):
		# the voussoirs' outer curve at the height v (and a hair off it)
		q = (v - A_SPRING) / (A_RISE + A_RING)
		return (A_HALF + A_RING) * math.sqrt(max(0.0, 1 - q * q)) + 0.02

	# the jetty beam each side of the arch runs on until it meets the arch, its end cut along the voussoirs' outer curve
	# (the owner, 2026-11-19: "thanh xà ngang phải giao nhau với phần vòm cong chứ không dừng ở 1 đoạn"; of a square end
	# over the arch's shoulder and this pointed one along the curve he chose this: "tôi thích cách giải quyết thế này
	# hơn"); its other end on the right corner's post, or lapping the left corner. The outline starts and ends at the
	# far corners: Roblox fans each face from its first vertex, and a fan from a point on the curve spikes past it
	for s, end in ((1, XL + 0.3), (-1, XR + 0.7)):
		curve = [(s * ring_u(jetty - (jetty - stone) * i / 6), jetty - (jetty - stone) * i / 6) for i in range(7)]
		plate(t["Beam"], [(end, jetty)] + curve + [(end, stone)], -0.1, FM)
		rivet(t, s * (ring_u(JM) + 0.8), JM)  # (a bolt by the arch: on that joint too)
	G.prism(t["Wall"], [(-hw, jetty), (hw, jetty), (hw, raf_y(hw)), (0, raf), (-hw, raf_y(hw))], -T, 0)
	oy, orx, ory, ow = OVAL
	for a0 in (0.0, math.pi):
		G.sweep(t["Beam"], [[((orx + g) * math.cos(a), nn, oy + (ory + g) * math.sin(a))
			for g, nn in ((-ow / 2, -0.1), (ow / 2, -0.1), (ow / 2, FM), (-ow / 2, FM))]
			for a in (a0 + math.pi * j / 16 for j in range(17))])
	G.prism(t["Board"], [((orx - 0.2) * math.cos(a), oy + (ory - 0.2) * math.sin(a)) for a in
		(G.TAU * j / 32 for j in range(32))], -0.05, 0.1)
	k0 = oy + ory + ow / 2 - 0.1
	gable_post(t, 0, k0, 1.0, 0.4, foot=False)  # the king post on the oval frame (the frame proud of it)
	rivet(t, 0, k0 + 0.4, 0.4)  # (its foot, on the frame)
	rivet(t, 0, raf)  # (the apex)
	for s in (-1, 1):
		barge(t, s)
		corner_post(t, s, jetty)
		gable_post(t, s * 10.2, jetty, 1.0)
		gable_post(t, s * 12.7, jetty, 0.8)
		k_timber(t, s * (orx + 0.3), s * 9.7, oy - 0.4, oy + 0.4, -0.1, FR)
		rivet(t, s * (orx + 0.8), oy, FR - 0.02)  # (the rail's end on the oval; its other end meets the stud's head)
		# the brace from the post's foot to the oval frame, its top end along the frame's middle line (under the frame)
		a, b = (s * 9.7, jetty), (s * 5.9, oy - ory * 0.62)
		ea = math.atan2((b[1] - oy) / ory, abs(b[0]) / orx)
		e, en = (s * orx * math.cos(ea), oy + ory * math.sin(ea)), (s * math.cos(ea) / orx, math.sin(ea) / ory)
		brace(t, a, b, 0.8, [cut_v(jetty, 1), cut_u(s * 9.7, -s), (e, en)])
		rivet(t, e[0], e[1])  # (the brace's head, on the oval's frame)
	xr_ = hw + (ya_u(hw) - jetty) / ap  # (where the right catslide's slab comes down to the jetty's top)
	G.prism(t["Wall"], [(hw, jetty), (XL, jetty), (XL, ya_u(XL)), (hw, ya_u(hw))], -T, 0)
	G.prism(t["Wall"], [(-hw, jetty), (-hw, ya_u(hw)), (-xr_, jetty)], -T, 0)
	for x in (15.8, 18.2, -15.8, -18.2):
		cat_post(t, x, jetty, 0.7)
	for s, end in ((1, XL + 0.3), (-1, XR + 0.7)):
		cat_rafter(t, s, end, jetty)
	# the corner posts (the owner, 2026-11-19: the left one was missing, "phần bên trái nhà này thiếu cái cột gỗ"): the
	# right one up to the catslide's underside, the jetty beam and the rafter run on to it; the left one up to the
	# catslide's rafter, as the back's left corner, the beam lapping the corner over it
	member(t["Beam"], (XR + 0.25, 1.0), (XR + 0.25, ridge), 0.9, -0.1, 0.45, [cut_line((-hw, ya_u(hw) - 0.02), ap, -1)])
	member(t["Beam"], (XL - 0.45, 1.0), (XL - 0.45, ridge), 0.9, -0.1, 0.45, [cut_line((hw, cat_top - 2 * hc), -ap, -1)])
	Face(0, 0, -z0).put(body, t)

	# THE LEFT ROOM'S OUTER WALL: stone (behind the tower only its core), two stone rings (the module's windows), the
	# jetty beam, plaster up to the catslide, rafter tails under its eave
	def uz(z):
		return z - zc

	t = mk()
	lbox(t["Lower"], uz(z0), uz(z1), 0, jetty, -T, 0)
	for a, b in ((uz(z0), uz(T_Z0)), (uz(T_Z1), uz(z1))):
		stone_rows(t, a, b)
		k_timber(t, a - (0.3 if a == uz(z0) else 0.0), b + (0.3 if b == uz(z1) else 0.0), stone, jetty, -0.1, FM)
	lbox(t["Wall"], uz(z0), uz(z1), jetty, ya_u(XL) + 0.05, -T, 0)
	for k in range(15):
		u = uz(z0) + 1.2 + k * (d - 2.4) / 14
		if not uz(T_Z0) - 0.3 < u < uz(T_Z1) + 0.3:
			G.bar(t["Beam"], (u, -0.1, ya_u(XL) - 0.3), (u, 0.9, ya_u(XL + 0.9) - 0.3), 0.35, 0.4)
	Face(-math.pi / 2, XL, -zc).put(body, t)

	# THE RIGHT SIDE: the loggia's arch to the terrace (its piers, the stone over it up into the catslide, voussoirs on
	# imposts); the wing's gable over the stone with its stone ring (the module's window), a beam, posts, braces, the
	# rafters under its verge
	def ur(z):
		return L_ZC - z

	t = mk()
	arch_core(t["Lower"], 0, L_HALF, L_SPRING, L_RISE, ur(W_Z0), ur(z0), 0, 13.9)
	lbox(t["Lower"], ur(z1), ur(W_Z0), 0, stone, -T, 0)
	stone_rows(t, ur(z1), ur(z0) + 0.12, arch_gap(L_HALF, L_SPRING, L_RISE, L_RING))
	voussoirs(t["Frame"], 0, L_HALF, L_SPRING, L_RISE, 0.0, L_RING, -T - 0.05, 0.3, 9, 0.35)
	impost(t, L_HALF, L_RING, L_SPRING)
	G.prism(t["Wall"], [(ur(W_Z0), stone), (ur(z1), stone), (ur(z1), yw_u(z1)), (ur(w_zc), yw_u(w_zc)),
		(ur(W_Z0), yw_u(W_Z0))], -T, 0)
	# (its timbers tight as the gables': the verge rafters mitred at the apex and seated on the stone storey's head, the
	# beam's and the posts' ends on their undersides, the braces into their corners, a rivet on every joint)
	uc, hw_ = ur(w_zc), 0.45 * wsl
	wv = w_ridge - w_th * wsl - 0.03 - 2 * hw_  # (the verge rafters' underside over the ridge line)
	w_under = [cut_line((uc, wv), w_pch, -1), cut_line((uc, wv), -w_pch, -1)]
	member(t["Beam"], (uc - 12, stone + 0.3), (uc + 12, stone + 0.3), 0.6, -0.1, FM, w_under)
	member(t["Beam"], (uc, stone + 0.6), (uc, w_ridge + 2), 0.9, -0.1, 0.45, w_under)
	vc = wv + hw_  # (the verge rafters' middle line over the apex)
	rivet(t, uc, stone + 0.3)  # (the king post's foot, on the tie)
	rivet(t, uc, vc)  # (the apex)
	for sg in (-1, 1):
		u = ur(w_zc + sg * 4.6)
		member(t["Beam"], (u, stone + 0.6), (u, w_ridge + 2), 0.8, -0.1, 0.45, w_under)
		rivet(t, u, stone + 0.3)  # (the stud's foot, on the tie)
		rivet(t, u, vc - w_pch * 4.6)  # (its head, on the rafter)
		brace(t, (u + sg * 0.4, stone + 0.6), (uc - sg * 0.45, yw_u(w_zc) - 2.0), 0.7,
			[cut_v(stone + 0.6, 1), cut_u(u + sg * 0.4, sg), cut_u(uc - sg * 0.45, -sg)])
		ue = ur(w_zc + sg * (w_zc - W_Z0 + 0.3))
		member(t["Beam"], (uc + sg * 1.5, vc + w_pch * 1.5), (ue - sg * 2, vc - w_pch * (abs(ue - uc) + 2)), 0.9, -0.1, FM,
			[cut_u(uc, -sg), cut_u(ue, sg), cut_v(stone, 1)])
		rivet(t, ue + sg * 0.7, max(stone + 0.45, vc - w_pch * (abs(ue - uc) - 0.7)))
	Face(math.pi / 2, XR, -L_ZC).put(body, t)

	# THE NAVE'S SIDE WALLS: stone to the jetty's foot, plaster up to the catslides; in the loggia (the right one)
	# courses, two stone rings (the module's windows) and the jetty beam
	def un(z):
		return zc - z

	t = mk()
	lbox(t["Lower"], un(z1 - T), un(z0 + T), 0, stone, -T, 0)
	lbox(t["Wall"], un(z1 - T), un(z0 + T), stone, ya_u(hw) + 0.1, -T, 0)
	stone_rows(t, un(W_Z0), un(z0 + T))
	k_timber(t, un(W_Z0), un(z0 + T), stone, jetty, -0.1, FM)
	Face(math.pi / 2, -hw, -zc).put(body, t)
	t = mk()
	lbox(t["Lower"], uz(z0 + T), uz(z1 - T), 0, stone, -T, 0)
	lbox(t["Wall"], uz(z0 + T), uz(z1 - T), stone, ya_u(hw) + 0.1, -T, 0)
	Face(-math.pi / 2, hw, -zc).put(body, t)

	# THE WING'S FRONT WALL, the loggia's back: stone and courses, the jetty beam, plaster up to the catslide
	t = mk()
	lbox(t["Lower"], XR + T, -hw, 0, stone, -T, 0)
	stone_rows(t, XR + T, -hw)
	k_timber(t, -21.0, -hw, stone, jetty, -0.1, FM)
	G.prism(t["Wall"], [(-hw, stone), (-hw, ya_u(hw)), (XR + T, ya_u(XR + T)), (XR + T, stone)], -T, 0)
	Face(0, 0, -W_Z0).put(body, t)

	# THE BACK (u = -x): the stone storey round the plank door's arch and its voussoirs, the stone rings (the module's
	# windows), corner posts, the jetty beam with bolts; the gable round the module's window (posts, a sill rail and a
	# head rail, the king post, queen posts, braces), plaster over the side rooms, rafters under the verges
	t = mk()
	arch_core(t["Lower"], 0, D_HALF, D_SPRING, D_HALF, -XL, -XR, 0, jetty)
	stone_rows(t, -XL - 0.12, -XR + 0.12, arch_gap(D_HALF, D_SPRING, D_HALF, D_RING))
	voussoirs(t["Frame"], 0, D_HALF, D_SPRING, D_HALF, 0.0, D_RING, -T - 0.05, 0.35, 9, 0.4)
	member(t["Beam"], (-XL + 0.45, 1.0), (-XL + 0.45, ridge), 0.9, -0.1, 0.45,
		[cut_line((-hw, cat_top - 2 * hc), ap, -1)])  # (the left room's corner post, up to the catslide's rafter)
	k_post(t, -XR - 0.45, 1.0, yw_u(z1) - 0.15, 0.9)
	k_timber(t, -XL - 0.3, -XR - 0.9, stone, jetty, -0.1, FM)  # (on to the wing's corner post)
	bd = t["Board"]  # the door, shut: boards up to the arch, two iron straps with nails, a ring
	for i in range(6):
		ua, ub = -D_HALF + i * D_HALF / 3, -D_HALF + (i + 1) * D_HALF / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = D_SPRING + math.sqrt(max(0.0, D_HALF * D_HALF - u_in * u_in))
		lbox(bd, ua + 0.03, ub - 0.03, 0.24, top_v, -0.5, -0.2 + (0.05 if i % 2 else 0.0))
	for v in (1.8, 5.0):
		lbox(t["Cap"], -D_HALF + 0.15, D_HALF - 0.15, v - 0.3, v + 0.3, -0.22, -0.1, 0.03)
		for u in (-1.6, 0.0, 1.6):
			rivet(t, u, v, -0.12, 0.22)  # (a strap's nails: the same iron head as the frame's, one size)
	ring(t["Cap"], (-1.3, -0.05, 3.6), 0.4, 0.08)
	G.prism(t["Wall"], [(-hw, jetty), (hw, jetty), (hw, raf_y(hw)), (0, raf), (-hw, raf_y(hw))], -T, 0)
	G.prism(t["Wall"], [(-XL, jetty), (-hw, jetty), (-hw, ya_u(hw)), (-XL, ya_u(XL))], -T, 0)
	G.prism(t["Wall"], [(hw, jetty), (xr_, jetty), (hw, ya_u(hw))], -T, 0)
	gy, gs = 20.0, 1.3  # (the module's gable window: its middle, its size)
	gw, gh = 1.446 * gs + 0.6, 1.5 * gs
	sv = gy - gh  # (the sill rail's top)
	member(t["Beam"], (-hw, sv - 0.4), (hw, sv - 0.4), 0.8, -0.1, FR, under_rafters())  # the sill rail, across
	k_timber(t, -gw - 0.45, gw + 0.45, gy + gh, gy + gh + 0.8, -0.1, FR)
	gable_post(t, 0, gy + gh + 0.8, 1.0, foot=False)
	rivet(t, 0, gy + gh + 0.4, FR - 0.02)  # (the king post's foot, on the head rail)
	rivet(t, 0, raf)  # (the apex)
	for s in (-1, 1):
		barge(t, s)
		corner_post(t, s, jetty)
		k_post(t, s * gw, jetty, gy + gh, 0.9)
		rivet(t, s * gw, JM)  # (the window post's foot, on the beam)
		rivet(t, s * gw, sv - 0.4, FR - 0.02)  # (the sill rail, over the post)
		rivet(t, s * gw, gy + gh + 0.4, FR - 0.02)  # (the head rail, over it)
		gable_post(t, s * 7.5, jetty, 1.0)
		gable_post(t, s * 11.4, jetty, 0.8)
		rivet(t, s * 7.5, sv - 0.4, FR - 0.02)  # (the sill rail, over the stud)
		brace(t, (s * (gw + 0.45), jetty), (s * 7.0, sv - 0.8), 0.8,
			[cut_v(jetty, 1), cut_v(sv - 0.8, -1), cut_u(s * (gw + 0.45), s), cut_u(s * 7.0, -s)])
		brace(t, (s * 8.0, jetty), (s * 11.0, sv - 0.8), 0.7,
			[cut_v(jetty, 1), cut_v(sv - 0.8, -1), cut_u(s * 8.0, s), cut_u(s * 11.0, -s)])
	for s, end in ((-1, -XL - 0.3), (1, -XR - 0.9)):
		cat_rafter(t, s, end, jetty)
	Face(math.pi, 0, -z1).put(body, t)

	# THE ROOF: the nave's two slopes from the catslides' heads to the ridge, the catslides (the right one stops at the
	# wing's valleys, before it and behind it), the wing's cross gable running in to the nave; verge tiles, ridge rolls
	rf = body["Roof"]
	# (landmark-build 27, 2026-11-20: every slope is the one TILE through `tile_roof`, `verge_tiles`, `ridge_rolls`; each
	# slope stops on its valley with the crossed tiles shortened; every roll sits at its slab's apex + RO)
	for s in (-1, 1):
		tile_roof(rf, "z", (s * hw, line), (0, ridge), z0 - verge, z1 + verge, TH)
		for z in (z0 - verge + 0.45, z1 + verge - 0.45):
			verge_tiles(rf, (s * (hw + 0.15), line, z), (0, ridge, z), off=(s * pitch * 0.3 / slant, 0.3 / slant, 0))
	ridge_rolls(rf, (0, ridge + RO, z0 - verge - 0.3), (0, ridge + RO, z1 + verge + 0.3))
	exl, exr = XL + 1.0, XR - 1.0
	tile_roof(rf, "z", (exl, ya(exl)), (hw, line), z0 - verge, z1 + verge, ATH)
	tile_roof(rf, "z", (exr, ya(exr)), (-hw, line), z0 - verge, 0.0, ATH, cut=lambda x: aisle_cut(x, -1))
	tile_roof(rf, "z", (exr, ya(exr)), (-hw, line), 0.0, z1 + verge, ATH, cut0=lambda x: aisle_cut(x, 1))
	for ex in (exl, exr):
		s = 1 if ex > 0 else -1
		for z in (z0 - verge + 0.4, z1 + verge - 0.4):
			verge_tiles(rf, (ex + s * 0.1, ya(ex), z), (s * hw, line, z), off=(s * ap * 0.3 / aslant, 0.3 / aslant, 0))
	# (the wing's slope meets the right catslide below the line where its top passes the nave's eave line, and the nave's
	# slope above it: two valleys, each a straight line in plan, but a slab has two sections only, so the slope is split
	# on a course line at the kink (the Granary's era 3, `a_v`): the lower piece is cut by the catslide, the upper one,
	# started up the slope with `a_from` so the courses run on, by the nave)
	w_run = math.hypot(w_zc - (W_Z0 - 1.0), w_ridge - w_eave)
	w_ch = w_run / max(1, rnd(w_run / (TILE["course"] / TILE["scale"])))  # (a course along the slope)
	a_k = (line - w_eave) / w_pch * wsl  # (the slope's length to the height of the nave's eave line)
	a_v = rnd(a_k / w_ch) * w_ch
	for eave_z, sz in ((W_Z0 - 1.0, 1), (z1 + 1.0, -1)):
		top_v = (eave_z + sz * a_v / wsl, w_eave + w_pch * a_v / wsl)
		tile_roof(rf, "x", (eave_z, w_eave), top_v, exr, 0.0, w_th, cut=lambda p: -(hw + (line - yw(p)) / ap))
		tile_roof(rf, "x", (eave_z, w_eave), (w_zc, w_ridge), exr, 0.0, w_th, cut=lambda p: -(ridge - yw(p)), a_from=a_v)
		verge_tiles(rf, (exr + 0.1, w_eave, eave_z), (exr + 0.1, w_ridge, w_zc), off=(0, 0.4 / wsl, -sz * w_pch * 0.4 / wsl))
	# (the wing's roll runs on until the nave's slope has swallowed it, as the Granary's gablet's: ended short it stopped
	# in the air before the slope)
	ridge_rolls(rf, (exr - 0.3, w_ridge + RO, w_zc), (-(ridge - w_ridge) / pitch + 0.45, w_ridge + RO, w_zc))
	k_dormers(body, mk, ridge, pitch, 0.0, rivet)

	# THE TOWER outside the left room: its foot of cut stone, a string course, the shaft to ridge + 1.1, two cap courses
	# and a round pot (the module's flue and smoke stand on its rim, 3.7 over the ridge)
	block_tower(body, mk, "Chimney", XL, T_X1, T_Z0, T_Z1, 0, stone, 1.4, 2.3, "flb")
	mbox(body["Cap"], XL, T_X1 + 0.3, stone, stone + 0.7, T_Z0 - 0.3, T_Z1 + 0.3, 0.1)
	block_tower(body, mk, "Chimney", XL, S_X1, S_Z0, S_Z1, stone + 0.7, t_top, 1.4, 2.3, "flb")
	block_tower(body, mk, "Chimney", XL, S_X1, S_Z0, S_Z1, ya(XL) + 0.3, t_top, 1.4, 2.3, "r", False)
	mbox(body["Cap"], XL - 0.4, S_X1 + 0.4, t_top, t_top + 0.8, S_Z0 - 0.4, S_Z1 + 0.4, 0.12)
	mbox(body["Chimney"], XL - 0.15, S_X1 + 0.15, t_top + 0.8, t_top + 1.3, S_Z0 - 0.15, S_Z1 + 0.15, 0.1)
	ph = math.pi / 8
	G.lat(body["Chimney"], [(2.1, t_top + 1.3), (1.95, t_top + 1.9), (1.8, t_top + 2.9)], 8, tcx, -tcz, phase=ph)
	G.lat(body["Cap"], [(1.75, t_top + 2.8), (2.15, t_top + 2.85), (2.15, t_top + 3.3), (1.0, t_top + 3.3),
		(0.0, t_top + 3.1)], 8, tcx, -tcz, phase=ph)

	# floors where the pad does not reach (the module's HallFloor is the nave's collision): the nave's, the loggia's,
	# the closed rooms'
	st = body["Stone"]
	mbox(st, -hw + T, hw - T, 0, 0.24, z0, z1 - T)
	mbox(st, XR + T, -hw, 0, 0.24, z0 + T, W_Z0)
	mbox(st, hw, XL - T, 0, 0.24, z0 + T, z1 - T)
	mbox(st, XR + T, -hw, 0, 0.24, W_Z0 + T, z1 - T)
	# three trusses over the nave (the module's lanterns hang from the front one's tie), the ridge beam whose ends show
	# under both verges; the loggia's rafters from a ledger on the nave's wall to a plate on the arcade
	bd = body["Board"]
	raf_in = under - 0.5 * slant
	tie = (16.4, 17.2)
	for zt in (4.4, 13.0, 21.6):
		mbox(bd, -hw + T - 0.05, hw - T + 0.05, tie[0], tie[1], zt - 0.45, zt + 0.45, 0.08)
		mbox(bd, -0.45, 0.45, tie[1], raf_in - 0.6, zt - 0.45, zt + 0.45, 0.06)
		for s in (-1, 1):
			mbar(bd, (s * (hw - 0.7), tie[1] + 0.4, zt), (0, raf_in, zt), 0.8, 0.9)
			mbar(bd, (s * 0.4, tie[1] + 1.6, zt), (s * 6.5, raf_in - pitch * 6.5 - 0.55, zt), 0.6, 0.6)
	mbox(bd, -0.85, 0.85, under - 2.0, under - 0.1, z0 - 0.9, z1 + 0.9, 0.08)
	mbox(bd, -hw - 0.5, -hw, ya_u(hw) - 1.3, ya_u(hw) - 0.7, z0 + T, W_Z0)
	mbox(bd, XR + T, XR + T + 0.5, 13.2, 13.7, z0 + T, W_Z0)
	for k in range(8):
		z = z0 + T + 0.5 + k * (W_Z0 - z0 - T - 1.0) / 7
		mbar(bd, (-hw - 0.2, ya_u(hw + 0.2) - 0.35, z), (XR + T + 0.2, ya_u(XR + T + 0.2) - 0.35, z), 0.45, 0.6)

	# THE TURRET (feature 15), its own model: a timber lantern room hung on the tower's outer front corner (as all
	# three of the sheet's views have it) over a corbel and three struts, lit panes in its open faces (the one inside
	# the shaft left out), an octagonal cone of tile courses, a gold finial
	tx, tz, ta = S_X1 + 0.7, S_Z0, 3.8
	ty0, ty1 = 22.8, 27.6
	oc = ta / math.cos(ph)  # (its corners' radius)
	G.lat(tur["Board"], [(oc + 0.35, ty0 - 0.5), (oc + 0.35, ty0)], 8, tx, -tz, cap_bottom=True, cap_top=True, phase=ph)
	G.lat(tur["Beam"], [(oc - 0.7, ty0 - 1.3), (oc - 0.2, ty0 - 0.5)], 8, tx, -tz, cap_bottom=True, cap_top=True, phase=ph)
	# three struts from the shaft's faces, their feet cut on the stone, their heads flush under the floor ring, a brass
	# rivet at each foot
	sq2 = math.sqrt(0.5)
	under_ring = ((0, ty0 - 0.5, 0), (0, -1, 0))
	for p, q, face in (((S_X1 - 2.2, ty0 - 3.6, S_Z0 + 0.1), (S_X1 - 2.2, ty0 - 0.7, tz - ta + 0.9), (0, 0, -1)),
			((S_X1 - 0.1, ty0 - 3.6, S_Z0 + 2.6), (tx + ta - 0.9, ty0 - 0.7, S_Z0 + 2.6), (1, 0, 0)),
			((S_X1 - 0.3, ty0 - 3.6, S_Z0 + 0.3), (tx + 1.8, ty0 - 0.7, tz - 1.8), (sq2, 0, -sq2))):
		d = [q[i] - p[i] for i in range(3)]
		ln = math.sqrt(sum(c * c for c in d))
		d = [c / ln for c in d]
		p2 = tuple(p[i] - d[i] * 1.5 for i in range(3))
		q2 = tuple(q[i] + d[i] * 1.5 for i in range(3))
		mbar_cut(tur["Beam"], p2, q2, 0.5, 0.6, [((S_X1, 0, S_Z0), face), under_ring], (0.55,), tur["Gold"])
	w = ta * math.tan(ph)
	for k in range(-2, 5):
		phi = k * math.pi / 4
		t = mk()
		lbox(t["Board"], -w, w, ty0, ty0 + 1.1, -0.35, 0.0)
		lbox(t["Board"], -w, w, ty1 - 0.8, ty1, -0.35, 0.0)
		lbox(t["Glass"], -w, w, ty0 + 1.1, ty1 - 0.8, -0.3, -0.12)
		lbox(t["Beam"], -0.12, 0.12, ty0 + 1.1, ty1 - 0.8, -0.2, 0.06)
		lbox(t["Beam"], -w, w, ty0 + 2.55, ty0 + 2.75, -0.2, 0.06)
		lbox(t["Beam"], -w - 0.05, w + 0.05, ty0 + 0.95, ty0 + 1.15, -0.2, 0.18)
		# brass rivets on the frame's joints: the bars' crossing, the bar on the sill, the sill at the corner posts
		for u, n, v in ((0, 0.06, ty0 + 2.65), (0, 0.18, ty0 + 1.05), (-w + 0.5, 0.18, ty0 + 1.05), (w - 0.5, 0.18, ty0 + 1.05)):
			G.stud(t["Gold"], (u, n, v), (0, 1, 0), 0.11)
		Face(-phi, tx + ta * math.sin(phi), -(tz - ta * math.cos(phi))).put(tur, t)
	for k in range(8):
		a = (k + 0.5) * math.pi / 4
		px, pz = tx + oc * math.sin(a), tz - oc * math.cos(a)
		mbox(tur["Beam"], px - 0.25, px + 0.25, ty0, ty1, pz - 0.25, pz + 0.25)
	G.lat(tur["Beam"], [(oc + 0.2, ty1), (oc + 0.2, ty1 + 0.35)], 8, tx, -tz, cap_bottom=True, cap_top=True, phase=ph)
	H, R0, n = 5.4, (ta + 1.1) / math.cos(ph), 5

	def cone_r(z):
		return R0 * (1 - z / H)

	prof = []
	for c in range(n):
		b_ = c * H / n
		prof.append((cone_r(0) + 0.08, 0.0) if c == 0 else (cone_r(b_), b_))
		prof.append((cone_r(b_) + (0.02 if c == 0 else 0.0), b_ + 0.3))
		prof.append((cone_r(b_ + H / n) - 0.25, b_ + H / n) if c < n - 1 else (0.0, H))
	cy = ty1 + 0.3
	G.lat(tur["Roof"], [(r, cy + z) for r, z in prof], 8, tx, -tz, cap_bottom=True, phase=ph)
	ay = cy + H
	G.lat(tur["Gold"], [(0.0, ay - 0.25), (0.4, ay - 0.05), (0.4, ay + 0.3), (0.65, ay + 0.6), (0.65, ay + 0.95),
		(0.3, ay + 1.3), (0.14, ay + 2.2), (0.0, ay + 2.5)], 8, tx, -tz, phase=ph)

	def rows(name, dd):
		return [(f"{name}_{k}", dd[k], (0, 0, 0), k, 35) for k in K_FIELDS if dd[k].v]

	return dict(body=rows("KitchenBody3", body), turret=rows("KitchenTurret3", tur))


def kitchen4():
	# era 4, the slime-tech hall (LOOKS[4] of Kitchen.luau), remodelled 2026-11-23 on views/kitchen_views_era4.webp
	# (about 13.2 px a stud, the front hall 380 px for 28.6 studs; docs/areas/village-v2/kitchen-remodel.md, "Era 4"): a
	# red brick hall 28.6 wide and 36 deep, its head 13.4, in a steel frame (corner posts, a heavy beam at the head, a rail
	# at 10.3, an inverted V in each bay); ONE great front arch ringed in steel; a glass barrel vault over it (spring 13.4,
	# rise 6.8) in steel ribs and purlins, a raised clerestory on the crown (warm lamp panes, arched end glass in
	# mullions) under a faceted roof of blue slate (crest 26.7); the grey stone tower outside the left wall with its gold
	# band, the flue and smoke the module's; the back's plank door in a ring of pale stones between two windows. Depth,
	# head, rise and the clerestory's size are INFERRED from the sheet's scale. Windows, lanterns, kettles, the oven, the
	# canopy, the gear, the banners and the flag are the module's.
	hw, z0, z1 = 14.3, -5.0, 31.0
	zc = (z0 + z1) / 2
	wall, spring, rise = 13.4, 13.4, 6.8
	P1 = 0.45
	FM = P1 / RANK_FACE["post"]
	FR, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["brace"]
	A_HALF, A_SPRING, A_RISE, A_RING = 9.5, 8.0, 4.2, 0.9  # the great arch (the module's BAY)
	D_HALF, D_SPRING, D_RING = 2.1, 6.7, 1.0  # the back door's
	BEAM, RAIL = (12.8, 14.0), (9.9, 10.7)
	BM, RM = sum(BEAM) / 2, sum(RAIL) / 2
	CH_X, CH_Z = 16.5, 16.0  # the tower (the module's CX, CZ)
	cz0, cz1 = -3.0, 29.0  # the clerestory's ends
	RH, CS, CR = 4.3, 23.2, 3.5  # its half width, its roof's spring and rise
	crest = CS + CR
	ridge = crest

	def mk():
		return {k: M() for k in K_FIELDS}

	def rivet(t, u, v, n=None, r=0.235):
		G.stud(t["Iron"], (u, FM - 0.02 if n is None else n, v), (0, 1, 0), r)

	def post(t, u, v0, v1, w=0.9):
		lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, -0.1, P1, 0.08)

	def brace(t, a, b, w, cuts):
		du, dv = b[0] - a[0], b[1] - a[1]
		member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, -0.09, FB, cuts)

	def arch_gap(half, sp, rs, ring):
		def gap(v):
			if v <= sp:
				return half
			q = (v - sp) / (rs + ring)
			return (half + ring) * math.sqrt(max(0.0, 1 - q * q))
		return gap

	def belts(t, u0, u1, v0, v1, gap=None):
		# the brick's courses: proud bands, every 1.2 (the wall stays one flat core)
		k = 0
		v = v0
		while v + 0.12 < v1:
			g = max(gap(v), gap(v + 0.12)) if gap else 0.0
			for a, b in (((u0, -g), (g, u1)) if g > 0 else ((u0, u1),)):
				if b - a > 0.4:
					lbox(t["Lower"], a, b, v, v + 0.12, -0.05, 0.1)
			v += 1.2

	def plinth(t, u0, u1, gap=None):
		block_rows(t["Frame"], u0, u1, 0, 1.0, -0.05, 0.3, 1, 3.2, gap, blk=pblock)

	def head(t, u0, u1):
		# the heavy beam at the head, its ends on the corner posts
		lbox(t["Beam"], u0, u1, BEAM[0], BEAM[1], -0.1, FM, 0.08)

	def rail(t, u0, u1):
		lbox(t["Beam"], u0, u1, RAIL[0], RAIL[1], -0.1, FR, 0.08)

	def bays(t, ps):
		# posts between the corners, the inverted V in each bay, a rivet on each joint (item 24: on the timber that runs)
		for u in ps[1:-1]:
			post(t, u, 1.0, BEAM[0])
			rivet(t, u, BM)
			rivet(t, u, RM, FR - 0.02)
		for ua, ub in zip(ps, ps[1:]):
			uc = (ua + ub) / 2
			a, b = (ua + 0.45, RAIL[1]), (ub - 0.45, RAIL[1])
			brace(t, a, (uc, BEAM[0]), 0.7, [cut_v(RAIL[1], 1), cut_v(BEAM[0], -1), cut_u(a[0], 1), cut_u(b[0], -1)])
			brace(t, b, (uc, BEAM[0]), 0.7, [cut_v(RAIL[1], 1), cut_v(BEAM[0], -1), cut_u(a[0], 1), cut_u(b[0], -1)])
			rivet(t, uc, BM)

	def vault_end(t):
		# a vault's end glass in ONE lattice of steel in its frame (the sheet: mullions every 3.6, two rails; the owner,
		# 2026-11-23, of bars that stopped short in the air: "những thanh này nó đâu có giao nhau?"): a sill across the
		# foot, every mullion from the sill up INTO the end rib's band, both rails from rib to rib in front of the
		# mullions, a rivet on the rail at every crossing the emblem's gear (r 3, centre 17.1) leaves in sight; the end
		# rib stands proudest of all (its face 0.75 out, the rails' 0.58, the mullions' 0.45)
		# NOTE the rivet sentence above is narrowed below: alternate crossings only
		def cx(v):
			return hw * math.sqrt(max(0.0, 1 - ((v - spring) / rise) ** 2))
		pts = [ell(hw, spring, rise, math.pi * k / 24) for k in range(25)]
		G.prism(t["Wall"], pts, -0.15, 0)
		lbox(t["Beam"], -hw, hw, spring, spring + 0.5, -0.1, FR, 0.0)
		for v in (16.2, 18.8):
			x = cx(v - 0.2) + 0.3
			lbox(t["Beam"], -x, x, v - 0.2, v + 0.2, -0.1, FR, 0.0)
			# (on alternate crossings, a checkerboard: odd on the low rail, even on the high, so the face stays under the
			# rivet audit's density)
			for k in range(-3, 4):
				if (k % 2 == (1 if v < 17 else 0)) and abs(k * 3.6) < cx(v) - 0.6 and math.hypot(k * 3.6, v - 17.1) > 3.3:
					rivet(t, k * 3.6, v, FR - 0.02)
		for k in range(-3, 4):
			u = k * 3.6
			top = spring + rise * math.sqrt(max(0.0, 1 - ((abs(u) + 0.2) / hw) ** 2)) + 0.3
			lbox(t["Beam"], u - 0.2, u + 0.2, spring + 0.5, top, -0.1, P1)

	body, tur = mk(), mk()

	# THE FRONT: brick piers round the great arch, plinth blocks, the steel ring, the head beam on both corner posts,
	# the rail over each pier, the glass behind the arch under the vault (a steel fan on it, the module's emblem hub)
	t = mk()
	arch_core(t["Lower"], 0, A_HALF, A_SPRING, A_RISE, -hw, hw, 0, wall)
	gap = arch_gap(A_HALF, A_SPRING, A_RISE, A_RING)
	belts(t, -hw, hw, 1.0, wall, gap)
	plinth(t, -hw, hw, lambda v: A_HALF + 0.3)
	ring_band(t["Beam"], A_HALF, A_SPRING, A_RISE, 0.0, A_RING, -T - 0.05, FM)
	head(t, -hw - 0.5, hw + 0.5)
	for s in (-1, 1):
		post(t, s * hw, 0, BEAM[1], 1.0)
		rivet(t, s * hw, BM)
		rail(t, min(s * 9.3, s * (hw + 0.5)), max(s * 9.3, s * (hw + 0.5)))
		rivet(t, s * hw, RM, FR - 0.02)
		rivet(t, s * 3.5, BEAM[0] + 0.2)  # (the ring on the beam)
	Face(0, 0, -z0).put(body, t)

	# the glass behind the arch's head under the vault: its end at z0 + 0.9, a fan of steel on it
	t = mk()
	zg = z0 + 0.9
	vault_end(t)
	Face(0, 0, -zg).put(body, t)

	# THE SIDES (left +x u = z - zc, right -x u = zc - z): brick, plinth, the steel frame, the tower's foot behind it
	ps = [-18.0 + 9.0 * k for k in range(5)]
	for ang, ox in ((-math.pi / 2, hw), (math.pi / 2, -hw)):
		t = mk()
		lbox(t["Lower"], -18.0 + T, 18.0 - T, 0, wall, -T, 0)
		belts(t, -18.0, 18.0, 1.0, wall)
		plinth(t, -18.0, 18.0)
		head(t, -18.3, 18.3)
		rail(t, -18.3, 18.3)
		bays(t, ps)
		Face(ang, ox, -zc).put(body, t)

	# THE BACK: brick round the plank door's arch, its ring of pale stones, plinth, posts, beam and rail, the V braces
	t = mk()
	arch_core(t["Lower"], 0, D_HALF, D_SPRING, D_HALF, -hw, hw, 0, wall)
	belts(t, -hw, hw, 1.0, wall, arch_gap(D_HALF, D_SPRING, D_HALF, D_RING))
	plinth(t, -hw, hw, lambda v: D_HALF + 0.6)
	voussoirs(t["Frame"], 0, D_HALF, D_SPRING, D_HALF, 0.0, D_RING, -T - 0.05, 0.3, 9, 0.35)
	head(t, -hw - 0.5, hw + 0.5)
	rail(t, -hw - 0.5, hw + 0.5)
	bd = t["Board"]
	for i in range(6):
		ua, ub = -D_HALF + i * D_HALF / 3, -D_HALF + (i + 1) * D_HALF / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = D_SPRING + math.sqrt(max(0.0, D_HALF * D_HALF - u_in * u_in))
		lbox(t["Shutters"], ua, ub, 0.24, top_v, -0.5, -0.2 + (0.06 if i % 2 else 0.0))
	for v in (1.8, 5.0):
		lbox(bd, -D_HALF + 0.15, D_HALF - 0.15, v - 0.3, v + 0.3, -0.22, -0.1, 0.03)
		for u in (-1.2, 1.2):
			G.stud(t["Iron"], (u, -0.12, v), (0, 1, 0), 0.22)
	ring(t["Cap"], (-1.0, -0.05, 3.6), 0.4, 0.08)
	for s in (-1, 1):
		post(t, s * hw, 0, BEAM[1], 1.0)
		rivet(t, s * hw, BM)
		rivet(t, s * hw, RM, FR - 0.02)
		post(t, s * 4.5, 1.0, BEAM[0])
		rivet(t, s * 4.5, BM)
		rivet(t, s * 4.5, RM, FR - 0.02)
	for ua, ub in ((-hw, -4.5), (-4.5, 4.5), (4.5, hw)):
		ca, cb = (ua + (0.5 if ua == -hw else 0.45), ub - (0.5 if ub == hw else 0.45))
		uc = (ua + ub) / 2
		for end in (ca, cb):
			brace(t, (end, RAIL[1]), (uc, BEAM[0]), 0.7, [cut_v(RAIL[1], 1), cut_v(BEAM[0], -1), cut_u(ca, 1), cut_u(cb, -1)])
		rivet(t, uc, BM)
	Face(math.pi, 0, -z1).put(body, t)

	# THE VAULT: a glass shell on the walls' heads from the front glass to the back wall, steel ribs and purlins; the
	# back end is brick
	n = 24
	for k in range(n):
		a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
		lo, hi = (a0, a1) if k < n // 2 else (a1, a0)
		sec = [ell(hw, spring, rise, lo, -0.12), ell(hw, spring, rise, lo, 0.0), ell(hw, spring, rise, hi, 0.0),
			ell(hw, spring, rise, hi, -0.12)]
		G.sweep(body["Wall"], [[(x, -z, y) for x, y in sec] for z in (zg, z1 - T)])
	# (ranks, item 25 and the owner's note of 2026-11-23: the two END ribs are the vault's main timbers, 0.6 wide and 0.9
	# deep, their feet on the head beams like the middle ribs' (0.4 wide, 0.65 deep); the purlins, 0.24 round, run on the
	# ribs' backs; one rivet where each of the 2nd, 4th and 6th crosses a rib, on the purlin over a middle rib, on the end
	# rib's face over the purlin's end)
	# (the end ribs stand 0.75 proud of their end glass, so its lattice's bars run into them: 2026-11-23)
	ribs = (zg - 0.35, 4.1, 13.0, 21.9, z1 - T + 0.35)
	for z in ribs:
		end = z in (ribs[0], ribs[-1])
		rw, g1 = (0.4, 0.8) if end else (0.2, 0.55)
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (ell(hw, spring, rise, math.pi * k / n, g) for g in (-0.1, g1))
			secs.append([(x0, -(z - rw), y0), (x1, -(z - rw), y1), (x1, -(z + rw), y1), (x0, -(z + rw), y0)])
		G.sweep(body["Beam"], secs)
	for k in range(1, 8):
		x, y = ell(hw, spring, rise, math.pi * k / 8, 0.45)
		roll(body["Beam"], (x, -zg, y), (x, -(z1 - T), y), 0.12, 6)
		if k in (2, 4, 6):
			a = math.pi * k / 8
			nx, ny = rise * math.cos(a), hw * math.sin(a)
			nl = math.hypot(nx, ny)
			for z in ribs:
				hx, hy = ell(hw, spring, rise, a, 0.8 if z in (ribs[0], ribs[-1]) else 0.57)
				G.stud(body["Iron"], (hx, -z, hy), (nx / nl, 0, ny / nl), 0.21)
	t = mk()
	vault_end(t)
	Face(math.pi, 0, -(z1 - T)).put(body, t)

	# THE CLERESTORY on the crown: warm lamp panes between steel mullions along both sides, the arched end glass with
	# its mullions and ring, then the roof of slate
	for ang, ox in ((-math.pi / 2, RH), (math.pi / 2, -RH)):
		t = mk()
		ua, ub = (cz0 - zc), (cz1 - zc)
		lbox(t["Glass"], ua, ub, 19.9, CS - 0.4, -0.3, 0.0)
		lbox(t["Beam"], ua, ub, 19.5, 20.1, -0.1, FM, 0.05)
		lbox(t["Beam"], ua, ub, CS - 0.6, CS, -0.1, FM, 0.05)
		for k in range(int((ub - ua) / 2.0) + 1):
			u = ua + 0.2 + k * (ub - ua - 0.4) / int((ub - ua) / 2.0)
			lbox(t["Beam"], u - 0.18, u + 0.18, 20.1, CS - 0.6, -0.1, P1, 0.03)
			rivet(t, u, 19.8)
		Face(ang, ox, -zc).put(body, t)
	for zE, ang in ((cz0, 0.0), (cz1, math.pi)):
		t = mk()
		pts = [ell(RH, CS, CR, math.pi * k / 16) for k in range(17)]
		G.prism(t["Wall"], [(-RH, 19.5), (RH, 19.5)] + pts, -0.2, 0)
		lbox(t["Beam"], -RH - 0.2, RH + 0.2, 19.5, 20.1, -0.2, FM, 0.05)
		ring_band(t["Beam"], RH, CS, CR, 0.0, 0.4, -0.2, FR)
		for u in (-RH, -RH / 2, 0.0, RH / 2, RH):
			# (each mullion runs up INTO the ring's band, measured at its inner edge; the rivet on the ring's middle line)
			top = CS + CR * math.sqrt(max(0.0, 1 - ((abs(u) - 0.18) / RH) ** 2)) + 0.15
			lbox(t["Beam"], u - 0.18, u + 0.18, 20.1, top, -0.2, P1, 0.03)
			rivet(t, u, 19.8)
			if abs(u) < RH:
				rivet(t, u, CS + (CR + 0.2) * math.sqrt(1 - (u / (RH + 0.2)) ** 2), FR - 0.02)
		Face(ang, 0, -zE).put(body, t)
	rf = body["Roof"]
	zA, zB = cz0 - 0.5, cz1 + 0.5
	for k in range(4):
		(px, py), (qx, qy) = (ell(RH + 0.3, CS, CR, math.radians(22.5 * j)) for j in (k, k + 1))
		for s in (-1, 1):
			tile_roof(rf, "z", (s * px, py), (s * qx, qy), zA, zB, 0.35, mould=SLATE)
			for z in (zA + 0.3, zB - 0.3):
				verge_tiles(rf, (s * px, py, z), (s * qx, qy, z), mould=SLATE)
	ridge_rolls(rf, (0, crest + 0.2, zA - 0.2), (0, crest + 0.2, zB + 0.2), mould=SLATE)

	# THE TOWER outside the left wall: a foot of grey stone, a shoulder, a narrower shaft, a gold band, two cap courses
	# and a short pot under the module's flue
	# (the sheet's tower tapers from 7.5 to 5.5 across, 6.4 to 4.7 out; the shaft is one tapered core in courses)
	top = ridge + 2.6
	ya, yb = wall + 0.6, top - 1.5

	def sz(y):
		k = (y - ya) / (yb - ya)
		return 20.2 - 1.2 * k, 3.7 - 0.9 * k  # (the outer face's x, the half width in z)

	block_tower(body, mk, "Chimney", hw - 0.7, 20.4, CH_Z - 3.8, CH_Z + 3.8, 0, wall, 2.7, 3.0, "flb")
	mbox(body["Cap"], hw - 0.7, 20.7, wall, ya, CH_Z - 4.0, CH_Z + 4.0, 0.1)
	secs = []
	for y in (ya, yb):
		x1, h = sz(y)
		secs.append([(hw - 0.2, -(CH_Z - h), y), (x1, -(CH_Z - h), y), (x1, -(CH_Z + h), y), (hw - 0.2, -(CH_Z + h), y)])
	G.sweep(body["Chimney"], secs)
	y = ya + 1.6
	while y < yb - 0.3:
		x1, h = sz(y)
		mbox(body["Chimney"], hw - 0.2, x1 + 0.08, y, y + 0.16, CH_Z - h - 0.08, CH_Z + h + 0.08)
		y += 2.0
	x1, h = sz(yb)
	mbox(body["Gold"], hw - 0.3, x1 + 0.25, yb, yb + 0.6, CH_Z - h - 0.25, CH_Z + h + 0.25, 0.08)
	mbox(body["Cap"], hw - 0.4, x1 + 0.4, yb + 0.6, top - 0.1, CH_Z - h - 0.4, CH_Z + h + 0.4, 0.1)
	mbox(body["Chimney"], hw - 0.1, x1 - 0.2, top - 0.1, top + 0.7, CH_Z - 1.8, CH_Z + 1.8, 0.1)

	# the floor where the pad does not reach, and the Stone plinth under the steel's feet
	mbox(body["Stone"], -hw + T, hw - T, 0, 0.24, z0, z1 - T)

	def rows(name, dd):
		return [(f"{name}_{k}", dd[k], (0, 0, 0), k, 35) for k in K_FIELDS if dd[k].v]

	return dict(body=rows("KitchenBody4", body))


def kitchen5():
	# era 5, the capital (LOOKS[5] of Kitchen.luau), remodelled 2026-11-23 on views/kitchen_views_era5.webp (12.2 px a
	# stud: the front pediment's 360 px are the hall's 28.6 and its overhangs; heights from each view's ground line;
	# docs/areas/village-v2/kitchen-remodel.md, "Era 5"): a white marble hall 28.6 wide and 40 deep on a plinth of two
	# block courses, pilasters with golden capitals between its windows and an entablature all round (to 15.6); ONE great
	# arch in front (spring 7.4, rise 5) in a golden ring and a marble lining, four free columns before the piers carrying
	# the entablature out, a pediment to 25.4 with blue raking cornices and golden acroteria; blue tiles: the pediment's
	# gable runs back to 8, a skirt round the rest at its pitch up to a marble deck at 18.55 (the great dome's drum,
	# feature 25, stands on it), a hip at the back; the round marble tower engaged in the left wall, golden bands, a
	# cornice and the cap the crown sits on (crown, flue and smoke the module's); the loggia on the right: an arcade of
	# nine columns on the terrace's balustrade line round three sides under an entablature and a balustraded marble deck
	# (the small dome, feature 24, on it); the back's plank door in a marble surround. The hall's depth (the sheet's 45
	# drawn as 40, for the plot) and the loggia's arch heights are INFERRED. Windows, lanterns, banners, the emblem, the
	# kettles, the oven, both domes, the deck's balustrade and the flag are the module's.
	hw, z0, z1 = K_HW, -5.0, 35.0
	zc = (z0 + z1) / 2
	WALL, ENT, PLINTH = 15.6, 14.25, 1.6  # the cornice's top (the module's wallH), the entablature's foot, the plinth
	A_HALF, A_SPRING, A_RISE = 9.5, 7.4, 5.0  # the great arch (the module's BAY, spring, archR)
	RISE = 7.3  # (round 2: 9.8 stood 2.5 over the sheet's apex on the front overlay)
	APEX = WALL + RISE  # the pediment's (the module's ridge)
	pitch = RISE / hw
	over, t_roof = 0.5, 0.6
	drop = t_roof * math.sqrt(1 + pitch * pitch)
	eave_x, eave_y = hw + over, WALL - pitch * over
	XD, ZG = 10.0, 7.5  # the deck's edge (x) and the pediment gable's back wall (z)
	DECK = WALL + pitch * (hw - XD)
	ZE = z1 + over  # the back eave
	ZH = ZE - (eave_x - XD)  # the back hip's top
	CX, CZ, RT, TTOP = 17.6, 10.0, 3.6, 29.2  # the tower (the module's CX, CZ; its top the module's ridge + stack)
	LXI, LXO, LZF, LZB = -15.4, -32.65, -4.85, 14.0  # the loggia's column lines (the terrace's balustrade line)
	LCAP, LCROWN, LENT = 8.6, 12.3, 12.6
	LDECK = LENT + 1.35
	# the sides' pilasters (the tower between 5.6 and 14.4; the module's windows in the middles, 0.6, 17.73, 24.4, 31.07)
	SIDE_P = [z0 + 0.6, 5.6, 14.4, 21.07, 27.73, z1 - 0.6]

	def mk():
		return {k: M() for k in K_FIELDS}

	body = mk()
	beam, gold, roof = body["Beam"], body["Gold"], body["Roof"]

	def joints(t, u0, u1, v0, v1, gap=None):
		# the marble's courses: a line a hair proud every 1.3 (the wall stays one flat core; the skill's item 29: a smooth
		# stone field reads as plaster)
		v = v0 + 1.9
		while v < v1 - 0.3:
			g = max(gap(v), gap(v + 0.08)) if gap else 0.0
			for a, b in (((u0, -g), (g, u1)) if g > 0 else ((u0, u1),)):
				if b - a > 0.4:
					lbox(t["Stone"], a, b, v, v + 0.08, -0.05, 0.04)
			v += 1.9

	def plinth(t, u0, u1):
		courses(t["Stone"], u0, u1, 0, PLINTH, -0.05, 0.3, 2, 3.4, blk=pblock)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, PLINTH, PLINTH + 0.22, -0.05, 0.4, 0.05)

	def pilaster(t, u):
		cl_pilaster(t, u, PLINTH + 0.22, ENT, 1.2, 0.35, True)

	def entab(t, u0, u1, deep=0.0):
		cl_entablature(t, u0, u1, ENT, deep, 2.0, 0.0)

	def pediment(t, base, e_x, e_y, front):
		# a gable end's field over `base`, its top under the tiles' slab; under its verge a blue raking cornice on a golden
		# edge, each foot ON the base, a golden fascia on the slab's end (from its eave `e_x`, `e_y`); golden acroteria
		ux = (APEX - drop - base) / pitch
		G.prism(t["Wall"], [(-ux, base), (ux, base), (0, APEX - drop)], -T, 0.0)
		for s in (-1, 1):
			ua = (APEX - drop - 0.7 - base) / pitch
			G.bar(t["Roof"], (s * ua, 0.5, base + 0.35), (0, 0.5, APEX - drop - 0.35), 0.9, 0.7)
			ub = (APEX - drop - 0.8 - base) / pitch
			G.bar(t["Gold"], (s * ub, 0.52, base + 0.06), (0, 0.52, APEX - drop - 0.74), 0.94, 0.12)
			G.bar(t["Gold"], (s * e_x, over + 0.03, e_y - drop / 2), (0, over + 0.03, APEX - drop / 2), 0.07, drop + 0.08)
			if front:
				lbox(t["Gold"], s * (hw + 0.2) - 0.32, s * (hw + 0.2) + 0.32, base, base + 0.45, 1.2, 1.8, 0.04)
				G.ball(t["Gold"], (s * (hw + 0.2), 1.5, base + 0.75), 0.32, 8, 5)
		if front:
			# (the module's flag and bell stand on this block's top)
			lbox(t["Gold"], -0.45, 0.45, APEX - 0.6, APEX + 0.2, -0.4, 0.6, 0.04)
		else:
			G.ball(t["Gold"], (0, 0.3, APEX + 0.15), 0.3, 8, 5)

	# THE FRONT: marble round the great arch, its plinth, the portal's lining and golden imposts, the ring and keystone,
	# the entablature brought out over four free columns, the pediment
	def agap(v):
		g = A_HALF + 0.75
		if v <= A_SPRING:
			return g
		q = (v - A_SPRING) / (A_RISE + 0.75)
		return g * math.sqrt(max(0.0, 1 - q * q))

	t = mk()
	arch_core(t["Wall"], 0, A_HALF, A_SPRING, A_RISE, -hw, hw, 0, WALL)
	joints(t, -hw, hw, PLINTH, ENT, agap)
	for s in (-1, 1):
		a, b = sorted((s * A_HALF, s * (hw + 0.3)))
		plinth(t, a, b)
		a, b = sorted((s * (A_HALF - 0.6), s * A_HALF))
		lbox(t["Wall"], a, b, 0, A_SPRING, -T - 0.5, 0.5)
		a, b = sorted((s * (A_HALF - 0.82), s * (A_HALF + 0.12)))
		lbox(t["Gold"], a, b, A_SPRING - 0.02, A_SPRING + 0.32, -T - 0.67, 0.67, 0.05)
	ring_band(t["Wall"], A_HALF, A_SPRING, A_RISE, -0.6, 0.02, -T - 0.5, 0.5)
	ring_band(t["Gold"], A_HALF, A_SPRING, A_RISE, 0.0, 0.75, -T - 0.15, 0.15)
	crown = A_SPRING + A_RISE
	G.prism(t["Gold"], [(-0.55, crown + 0.1), (0.55, crown + 0.1), (0.75, crown + 1.45), (-0.75, crown + 1.45)],
		-T - 0.3, 0.3)
	entab(t, -hw - 0.5, hw + 0.5, 1.35)
	pediment(t, WALL, eave_x, eave_y, True)
	Face(0, 0, -z0).put(body, t)
	for s in (-1, 1):
		for x in (A_HALF + 0.95, hw - 0.75):
			mbox(beam, s * x - 0.95, s * x + 0.95, 0, PLINTH - 0.1, z0 - 1.95, z0 - 0.05)
			mbox(gold, s * x - 1.0, s * x + 1.0, PLINTH - 0.1, PLINTH - 0.02, z0 - 2.0, z0)
			cl_column(beam, gold, s * x, z0 - 1.0, PLINTH - 0.02, ENT, 0.6, 12, 0.0)

	# THE SIDES (left +x u = z - zc, right -x u = zc - z): whole marble walls (the owner's windows are cut through them by
	# window_cut), the plinth, a pilaster at each bay's edge, the entablature
	for ang, ox, sg in ((-math.pi / 2, hw, 1), (math.pi / 2, -hw, -1)):
		t = mk()
		lbox(t["Wall"], -20.0, 20.0, 0, WALL, -T, 0)
		joints(t, -20.0, 20.0, PLINTH, ENT)
		plinth(t, -20.3, 20.3)
		for z in SIDE_P:
			pilaster(t, sg * (z - zc))
		entab(t, -20.5, 20.5)
		Face(ang, ox, -zc).put(body, t)

	# THE BACK: the wall, its plinth, pilasters at the corners and either side of the door, the entablature; the door's
	# two plank leaves shut under a round head in a moulded marble surround, a golden keystone and rings
	DW, DS = 2.0, 5.0  # half the door's width, its spring (a round head to 7)
	t = mk()
	lbox(t["Wall"], -hw, hw, 0, WALL, -T, 0)
	joints(t, -hw, hw, PLINTH, ENT, lambda v: DW + 0.8 if v < DS + DW + 0.8 else 0.0)
	plinth(t, -hw - 0.3, -DW - 0.6)
	plinth(t, DW + 0.6, hw + 0.3)
	for s in (-1, 1):
		for u in (4.6, hw - 0.6):
			pilaster(t, s * u)
	entab(t, -hw - 0.5, hw + 0.5)
	for i in range(6):
		ua, ub = -DW + i * DW / 3, -DW + (i + 1) * DW / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = DS + math.sqrt(max(0.0, DW * DW - u_in * u_in))
		lbox(t["Shutters"], ua + 0.02, ub - 0.02, 0.3, top_v, 0.0, 0.12 + (0.04 if i % 2 else 0.0))
	for s in (-1, 1):
		a, b = sorted((s * DW, s * (DW + 0.5)))
		lbox(t["Beam"], a, b, 0.3, DS, -0.02, 0.35, 0.04)
		ring(t["Gold"], (s * 0.4, 0.18, 3.4), 0.25, 0.05)
	ring_band(t["Beam"], DW, DS, DW, 0.0, 0.5, -0.02, 0.35, n=16)
	G.prism(t["Gold"], [(-0.3, DS + DW + 0.05), (0.3, DS + DW + 0.05), (0.42, DS + DW + 0.7), (-0.42, DS + DW + 0.7)],
		-0.02, 0.45)
	Face(math.pi, 0, -z1).put(body, t)

	# THE ROOF: blue tiles (the Granary's era-5 courses), the pediment's gable to ZG + over, a skirt at the same pitch
	# round the rest up to the deck, a hip at the back; golden fascias, ridge and hips; the marble deck; the gable's back
	# wall over the deck
	rows_lo = max(4, rnd(math.hypot(eave_x - XD, DECK - eave_y) / 0.85))
	rows_hi = max(6, rnd(math.hypot(XD, APEX - DECK) / 0.85))
	for s in (-1, 1):
		tiled(roof, "z", (s * eave_x, eave_y), (s * XD, DECK), z0 - over, ZE, rows_lo, t_roof, 0.12,
			cut=lambda p: ZE - (eave_x - abs(p)))
		tiled(roof, "z", (s * XD, DECK), (0, APEX), z0 - over, ZG + over, rows_hi, t_roof, 0.12)
		mbar(gold, (s * (eave_x + 0.03), eave_y - drop / 2, z0 - over), (s * (eave_x + 0.03), eave_y - drop / 2, ZE), 0.07,
			drop + 0.08)
		roll(gold, (s * eave_x, -ZE, eave_y + 0.12), (s * XD, -ZH, DECK + 0.12), 0.2)
	tiled(roof, "x", (ZE, eave_y), (ZH, DECK), -eave_x, eave_x, rows_lo, t_roof, 0.12,
		cut=lambda p: eave_x - (ZE - p), cut0=lambda p: -(eave_x - (ZE - p)))
	mbar(gold, (-eave_x, eave_y - drop / 2, ZE + 0.03), (eave_x, eave_y - drop / 2, ZE + 0.03), 0.07, drop + 0.08)
	roll(gold, (0, -(z0 - over - 0.05), APEX + 0.12), (0, -(ZG + over + 0.05), APEX + 0.12), 0.26)
	mbox(beam, -XD - 0.05, XD + 0.05, DECK - 0.5, DECK, ZG, ZH)
	t = mk()
	pediment(t, DECK, XD, DECK, False)
	Face(math.pi, 0, -ZG).put(body, t)

	# THE TOWER engaged in the left wall: a moulded foot, the marble shaft narrowing a little, a course line every 1.6,
	# golden bands (the second in the hall's entablature's line), a cornice, a golden ring and the cap the crown sits on
	X, Y = CX, -CZ
	y_lo, y_hi = PLINTH + 0.35, TTOP - 1.5

	def r_at(y):
		return RT - 0.12 * (y - y_lo) / (y_hi - y_lo)

	SD = 16
	G.lat(body["Cap"], [(RT + 0.4, 0.0), (RT + 0.4, PLINTH), (RT + 0.15, PLINTH + 0.3)], SD, X, Y)
	G.lat(body["Chimney"], [(RT + 0.15, PLINTH + 0.3), (RT, y_lo), (r_at(y_hi), y_hi)], SD, X, Y)
	bands = (3.1, ENT + 0.47, 18.9, 26.4)
	y = PLINTH + 2.4
	while y < y_hi - 0.6:
		if all(abs(y - yb) > 0.9 for yb in bands) and y > PLINTH + 1:
			r = r_at(y)
			G.lat(beam, [(r - 0.01, y), (r + 0.05, y + 0.01), (r + 0.05, y + 0.09), (r - 0.01, y + 0.1)], SD, X, Y)
		y += 2.4
	for yb in bands:
		r = r_at(yb)
		G.lat(gold, [(r - 0.02, yb - 0.25), (r + 0.14, yb - 0.2), (r + 0.14, yb + 0.2), (r - 0.02, yb + 0.25)], SD, X, Y)
	r = r_at(y_hi)
	G.lat(beam, [(r - 0.02, y_hi), (RT + 0.1, y_hi + 0.1), (RT + 0.1, y_hi + 0.55), (RT + 0.4, y_hi + 0.85),
		(RT + 0.45, TTOP)], SD, X, Y)
	G.lat(gold, [(RT + 0.45, TTOP), (RT + 0.5, TTOP + 0.05), (RT + 0.5, TTOP + 0.2), (RT + 0.3, TTOP + 0.25)], SD, X, Y)
	G.lat(body["Cap"], [(RT + 0.3, TTOP + 0.25), (RT + 0.15, TTOP + 0.7), (0.0, TTOP + 0.7)], SD, X, Y)

	# THE LOGGIA on the right: nine columns on pedestals on the terrace's balustrade line (the module's balustrade runs
	# between them), round arches in marble between them under an entablature on three sides, a marble deck and its
	# balustrade with golden balls
	LXM, LZC = (LXI + LXO) / 2, (LZF + LZB) / 2
	side_z = [LZF + (LZB - LZF) * k / 4 for k in range(5)]
	cols = [(LXI, LZF), (LXM, LZF), (LXO, LZF)] + [(LXO, z) for z in side_z[1:]] + [(LXM, LZB), (LXI, LZB)]
	for x, z in cols:
		mbox(beam, x - 0.8, x + 0.8, 0, 1.3, z - 0.8, z + 0.8)
		mbox(gold, x - 0.85, x + 0.85, 1.3, 1.38, z - 0.85, z + 0.85)
		cl_column(beam, gold, x, z, 1.38, LCAP, 0.5, 10, 0.0)

	def arcade(face, us, u_lo, u_hi):
		# one side's arches (the columns at `us` along it; its outer face at n 0, the columns' line at n -0.5): a pier
		# over each capital, the wall over each arch in straight cuts under a moulded archivolt, a golden keystone
		t = mk()
		w = t["Wall"]
		for u in us:
			lbox(w, max(u - 0.55, u_lo), min(u + 0.55, u_hi), LCAP, LENT, -1.0, 0.0)
		if u_hi - (us[-1] + 0.55) > 0.05:
			lbox(w, us[-1] + 0.55, u_hi, LCAP, LENT, -1.0, 0.0)
		if us[0] - 0.55 - u_lo > 0.05:
			lbox(w, u_lo, us[0] - 0.55, LCAP, LENT, -1.0, 0.0)
		for ua, ub in zip(us, us[1:]):
			uc, half = (ua + ub) / 2, (ub - ua) / 2 - 0.55
			sp = max(LCAP, LCROWN - half)
			rs = LCROWN - sp
			pts = [ell(half, sp, rs, math.pi * k / 10) for k in range(11)]
			for (px, py), (qx, qy) in zip(pts, pts[1:]):
				G.prism(w, [(uc + px, py), (uc + px, LENT), (uc + qx, LENT), (uc + qx, qy)], -1.0, 0.0)
			secs = []
			for k in range(11):
				(ui, vi), (uo, vo) = (ell(half, sp, rs, math.pi * k / 10, g) for g in (0.0, 0.32))
				secs.append([(uc + ui, -1.05, vi), (uc + uo, -1.05, vo), (uc + uo, 0.06, vo), (uc + ui, 0.06, vi)])
			G.sweep(t["Beam"], secs)
			G.prism(t["Gold"], [(uc - 0.3, LCROWN + 0.05), (uc + 0.3, LCROWN + 0.05), (uc + 0.4, LCROWN + 0.55),
				(uc - 0.4, LCROWN + 0.55)], -1.1, 0.12)
		cl_entablature(t, u_lo, u_hi, LENT, 0.0, 2.0, 0.0)
		cl_balustrade(t, u_lo + 0.3, u_hi - 0.3, LDECK, -0.45, 1.4, 3.0, 0.75, 4, True)
		face.put(body, t)

	arcade(Face(0, 0, -(LZF - 0.5)), [LXO, LXM, LXI], LXO - 0.5, -hw)
	arcade(Face(math.pi / 2, LXO - 0.5, -LZC), sorted(LZC - z for z in side_z), LZC - (LZB + 0.5), LZC - (LZF - 0.5))
	arcade(Face(math.pi, 0, -(LZB + 0.5)), [-LXI, -LXM, -LXO], hw, -(LXO - 0.5))
	mbox(beam, LXO - 0.5, -hw, LDECK - 0.5, LDECK, LZF - 0.5, LZB + 0.5)

	# the floor where the pad does not reach
	mbox(body["Stone"], -hw + T, hw - T, 0, 0.24, z0, z1 - T)

	def rows(name, dd):
		return [(f"{name}_{k}", dd[k], (0, 0, 0), k, 35) for k in K_FIELDS if dd[k].v]

	return dict(body=rows("KitchenBody5", body))


def kitchen_set(era):
	# every model of one era: {"body": rows, "truss": rows, "gable": rows, "stack": rows} (era 1 is kitchen1's, era 2
	# kitchen2's; this shared builder's era-1 and era-2 branches go once eras 3-5 have theirs)
	if era in KITCHEN:
		return KITCHEN[era]
	if era == 1:
		KITCHEN[1] = kitchen1()
		return KITCHEN[1]
	if era == 2:
		KITCHEN[2] = kitchen2()
		return KITCHEN[2]
	if era == 3:
		KITCHEN[3] = kitchen3()
		return KITCHEN[3]
	if era == 4:
		KITCHEN[4] = kitchen4()
		return KITCHEN[4]
	if era == 5:
		KITCHEN[5] = kitchen5()
		return KITCHEN[5]
	L = K_LOOK[era]
	HW, Z0, Z1, BAY, CX, CZ = K_HW, K_Z0, K_Z1, K_BAY, K_CX, K_CZ
	ZC, LEN = (Z0 + Z1) / 2, Z1 - Z0
	wall_h, rise, over, thick = L["wall_h"], L["rise"], L["over"], L["thick"]
	half = K_AISLE if era == 5 else HW  # half the main roof's span
	pitch, ridge = rise / half, wall_h + rise
	under = thick + 0.5
	e = LEN / 2 - T  # half a side wall, between the front and the back wall

	paint = K_PAINT[era]
	alias, first = {}, {}
	for k in K_FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in K_FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in K_FIELDS}

	body, truss, gable, stack = mk(), mk(), mk(), mk()
	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	sides = ((1, Face(-math.pi / 2, HW, -ZC)), (-1, Face(math.pi / 2, -HW, -ZC)))  # (a side's u is s * (z - ZC))
	beam = body["Beam"]

	# THE FRONT ----------------------------------------------------------------------------------------------------
	t = mk()
	if era <= 2:
		# posts on stone pads under a tie beam, knee braces; the side bays a plank panel, then a low plaster wall
		tie = wall_h - 0.9
		for x in (-(HW - 0.45), -BAY, BAY, HW - 0.45):
			lbox(t["Stone"], x - 0.8, x + 0.8, 0.25, FLOOR + 0.62, -1.25, 0.35, 0.1)
			lbox(t["Beam"], x - 0.48, x + 0.48, FLOOR + 0.6, tie, -0.93, 0.03, 0.07)
			lbox(t["Beam"], x - 0.62, x + 0.62, tie - 0.4, tie, -1.07, 0.17, 0.06)
		# (it ends at the posts' outer faces and a hair under the eaves: a longer or higher one stands out of the roof)
		lbox(t["Beam"], -HW + 0.1, HW - 0.1, tie, tie + 0.88, -0.93, 0.03, 0.08)
		for s in (-1, 1):
			for a, dd in ((BAY - 0.45, -2.6), (BAY + 0.45, 1.6), (HW - 0.9, -1.6)):
				G.bar(t["Beam"], (s * a, -0.45, tie - abs(dd)), (s * (a + dd), -0.45, tie + 0.1), 0.45, 0.5)
			x0, x1 = BAY + 0.45, HW - 0.9
			if era == 1:
				w = (x1 - x0) / 5
				lbox(t["Lower"], s * x0, s * x1, 0.3, 2.85, -0.5, -0.4)
				for k in range(5):
					lbox(t["Lower"], s * (x0 + k * w + 0.03), s * (x0 + (k + 1) * w - 0.03), 0.3, 2.9, -0.6, -0.3)
				lbox(t["Beam"], s * x0, s * x1, 2.9, 3.22, -0.7, -0.2, 0.05)
				lbox(t["Beam"], s * x0, s * x1, FLOOR, FLOOR + 0.3, -0.66, -0.24, 0.04)
			else:
				lbox(t["Wall"], s * x0, s * x1, 0.3, FLOOR + 3.22, -0.72, -0.18)
				lbox(t["Beam"], s * (x0 - 0.1), s * (x1 + 0.1), FLOOR + 3.2, FLOOR + 3.56, -0.92, 0.02, 0.06)
				lbox(t["Beam"], s * x0, s * x1, FLOOR, FLOOR + 0.36, -0.78, -0.12, 0.04)
	else:
		# piers either side of ONE wide arch (the wall over it cut straight four times a side, as the module's is:
		# the ring hides the cuts), a ring of stones, steel or gold round it, a keystone
		spring, R = L["spring"], L["arch_r"]
		top = wall_h - 1.2 if era == 5 else wall_h  # (the capital's entablature takes the rest)
		ring = {3: "Frame", 4: "Beam", 5: "Gold"}[era]
		crown = spring + R

		def arch(a, g):
			return ((BAY + g) * math.cos(a), spring + (R + g) * math.sin(a))

		def band(m, g0, g1, n0, n1, a0=0.0, a1=math.pi, n=24):
			secs = []
			for k in range(n + 1):
				(ui, vi), (uo, vo) = (arch(a0 + (a1 - a0) * k / n, g) for g in (g0, g1))
				secs.append([(ui, n0, vi), (uo, n0, vo), (uo, n1, vo), (ui, n1, vi)])
			G.sweep(m, secs)

		for s in (-1, 1):
			lbox(t["Lower"], s * BAY, s * HW, 0, top, -T, 0)
			for k in range(4):
				(px, py), (qx, qy) = (arch(math.radians(j * 22.5), 0) for j in (k, k + 1))
				G.prism(t["Lower"], [(s * px, py), (s * px, top), (s * qx, top), (s * qx, qy)], -T, 0)
			u0, u1 = sorted((s * (BAY - 0.2), s * (HW + 0.2)))
			courses(t["Stone"], u0, u1, 0, 1.0, -T - 0.2, 0.2, 1, 1.7)
			if era <= 4:
				for i in range(4):
					long = 0.9 if i % 2 else 1.3
					lbox(t["Frame"], s * BAY, s * (BAY + long), 1.04 + i * 0.9, 1.66 + i * 0.9, -T - 0.12, 0.12, 0.06)
			lbox(t["Frame"], s * (BAY - 0.2), s * (BAY + 1.3), spring - 0.33, spring + 0.13, -T - 0.22, 0.22, 0.06)
			if era == 5:
				# the portal: a marble lining inside the gold ring, deeper than the wall
				lbox(t["Wall"], s * (BAY - 0.6), s * BAY, 0, spring, -T - 0.5, 0.5)
				lbox(t["Gold"], s * (BAY - 0.82), s * (BAY + 0.12), spring - 0.02, spring + 0.32, -T - 0.67, 0.67, 0.05)
		if era == 3:
			# cut stone: proud voussoirs, every other one darker and a little lower
			span = math.radians(85.2)
			for s in (0, 1):
				for k in range(6):
					a0, a1 = span * k / 6 + 0.006, span * (k + 1) / 6 - 0.006
					if s:
						a0, a1 = math.pi - a0, math.pi - a1
					dark = k % 2 == 1
					band(t["Stone" if dark else "Frame"], -0.25, 0.82 if dark else 0.92, -T - (0.27 if dark else 0.35),
						0.27 if dark else 0.35, a0, a1, 2)
		elif era == 4:
			band(t["Beam"], -0.25, 0.7, -T - 0.15, 0.15)
			for k in range(1, 24):
				u, v = arch(math.pi * k / 24, 0.35)
				G.stud(t["Beam"], (u, 0.15, v), (0, 1, 0), 0.11)
		else:
			band(t["Gold"], 0.0, 0.7, -T - 0.15, 0.15)
			band(t["Wall"], -0.6, 0.02, -T - 0.5, 0.5)
		key = 1.5 if era == 3 else 1.2
		ky0, ky1 = crown + 0.55 - (key + 0.1) / 2, crown + 0.55 + (key + 0.1) / 2
		kd = (key - 0.7) / 2 + 0.06
		G.prism(t[ring], [(-0.53 * key, ky0), (0.53 * key, ky0), (0.67 * key, ky1), (-0.67 * key, ky1)], -T - kd, kd)
		if era == 3:
			# the jetty: a beam on corbels under the half-timbered gable
			lbox(t["Beam"], -HW + 0.1, HW - 0.1, wall_h - 0.82, wall_h - 0.02, -0.82, 0.52, 0.07)
			for x in (-HW + 0.5, -11.9, -BAY, BAY, 11.9, HW - 0.5):
				lbox(t["Beam"], x - 0.3, x + 0.3, wall_h - 1.5, wall_h - 0.8, -0.25, 0.65, 0.06)
				lbox(t["Beam"], x - 0.24, x + 0.24, wall_h - 1.9, wall_h - 1.5, -0.25, 0.36, 0.05)
		elif era == 4:
			# the vault's tie beam, riveted, a brass gear at the fan's hub; the fan's spokes and ring
			hub = wall_h + 0.2
			lbox(t["Beam"], -HW - 0.32, HW + 0.32, wall_h - 0.27, wall_h + 0.27, -1.27, 0.27, 0.06)
			for i in range(-6, 7):
				if abs(i) > 0:
					G.stud(t["Beam"], (i * 2.2, 0.27, wall_h), (0, 1, 0), 0.12)
			G.cog(t["Gold"], 0, hub, 1.15, 0.27, 0.5, 10)
			# (item 22: the spokes run deep enough to meet the vault's end rib from behind (n 0.4) and on under it to 0.1
			# inside its outer line, a rivet on the rib over each; the ring flush with their faces, a rivet where each
			# crosses it; they floated 0.48 behind the rib, unriveted)
			ring_u, ring_v = 0.55 * HW, 0.55 * rise
			for k in range(1, 12):
				a = math.radians(k * 15)
				ex, ey = (HW - 0.1) * math.cos(a), wall_h + (rise - 0.1) * math.sin(a)
				G.bar(t["Beam"], (0, 0.04, hub), (ex, 0.04, ey), 0.72, 0.25)
				G.stud(t["Beam"], ((HW - 0.25) * math.cos(a), 0.9, wall_h + (rise - 0.25) * math.sin(a)), (0, 1, 0), 0.12)
				kc = 1 / math.hypot(ex / ring_u, (ey - hub) / ring_v)
				G.stud(t["Beam"], (kc * ex, 0.4, hub + kc * (ey - hub)), (0, 1, 0), 0.1)
			secs = []
			for k in range(21):
				a = math.pi * k / 20
				c, sn = math.cos(a), math.sin(a)
				secs.append([((ring_u + g) * c, n, hub + (ring_v + g) * sn) for g, n in
					((-0.13, -0.34), (0.13, -0.34), (0.13, 0.4), (-0.13, 0.4))])
			G.sweep(t["Beam"], secs)
	front.put(body, t)

	# THE WALLS ----------------------------------------------------------------------------------------------------
	# the back wall, a plank door drawn on it (the stove stands inside; the game's windows either side, cut through it
	# by window_cut)
	t = mk()
	wall(t["Lower" if era in (3, 4) else "Wall"], -HW, HW, 0.3, wall_h)
	if era <= 2:
		timbers(t["Beam"], -HW + 0.15, HW - 0.15, FLOOR, wall_h - 0.1)
	else:
		courses(t["Stone"], -HW - 0.2, HW + 0.2, 0, 1.0, -0.1, 0.2, 1, 2.0)
	door = {1: "Lower", 2: "Shutters", 3: "Beam", 4: "Board", 5: "Cap"}[era]
	for k in range(4):
		lbox(t[door], -1.3 + k * 0.65 + 0.02, -1.3 + (k + 1) * 0.65 - 0.02, FLOOR, FLOOR + 4.6, -0.02, 0.14)
	for s in (-1, 1):
		lbox(t["Frame"], s * 1.3, s * 1.62, FLOOR, FLOOR + 4.6, -0.02, 0.27, 0.05)
	lbox(t["Frame"], -1.75, 1.75, FLOOR + 4.6, FLOOR + 4.96, -0.02, 0.31, 0.05)
	back.put(body, t)
	if era <= 2:
		t = mk()
		timbers(t["Beam"], -HW + T, HW - T, FLOOR, wall_h)
		Face(0, 0, -(Z1 - T)).put(body, t)

	# the side walls
	bays = bay_centres(LEN - 2 * T)
	for s, face in sides:
		t = mk()
		if era >= 3:
			u0, u1 = sorted((s * (Z0 + T + 0.2 - ZC), s * (Z1 - 0.1 - ZC)))
			courses(t["Stone"], u0, u1, 0, 1.0, -0.1, 0.2, 1, 2.0)
		if era == 1:
			# a plank half wall between posts: a shed, open under the eaves
			u0, u1 = sorted((s * (Z0 + 0.9 - ZC), s * (Z1 - T - ZC)))
			n = rnd((u1 - u0) / 0.95)
			w = (u1 - u0) / n
			for k in range(n):
				lbox(t["Lower"], u0 + k * w + 0.03, u0 + (k + 1) * w - 0.03, 0.3, 3.6, -T, 0.02 if k % 2 else -0.02)
			lbox(t["Beam"], u0, u1, 3.6, 3.92, -T - 0.17, 0.17, 0.05)
			for i in (1, 2, 3):
				u = s * (Z0 + 0.45 + i * (LEN - 0.75) / 4 - ZC)
				lbox(t["Beam"], u - 0.38, u + 0.38, 0.3, wall_h - 0.55, -0.78, 0.1, 0.06)
				for d in (-1, 1):
					G.bar(t["Beam"], (u + d * 0.3, -0.34, wall_h - 2.3), (u + d * 1.9, -0.34, wall_h - 0.55), 0.4, 0.4)
			lbox(t["Beam"], -LEN / 2 - 0.05, LEN / 2 + 0.05, wall_h - 0.62, wall_h - 0.03, -0.82, 0.0, 0.06)
		elif era == 4:
			# a brick foot under glass (the game's) in a riveted steel frame
			wall(t["Lower"], -e, e, 0.3, 4.4)
			lbox(t["Beam"], -e, e, 4.38, 4.72, -0.72, 0.14, 0.04)
			lbox(t["Beam"], -LEN / 2 - 0.05, LEN / 2 + 0.05, wall_h - 0.52, wall_h + 0.02, -0.72, 0.16, 0.05)
			step, mid = (LEN - 0.4) / 4, (4.7 + wall_h - 0.5) / 2
			for i in range(5):
				u = -LEN / 2 + 0.2 + i * step
				lbox(t["Beam"], u - 0.24, u + 0.24, 4.7, wall_h - 0.5, -0.58, 0.14, 0.04)
				for v in (5.1, mid, wall_h - 0.9):
					G.stud(t["Beam"], (u, 0.14, v), (0, 1, 0), 0.1)
				if i < 4:
					lbox(t["Beam"], u + step / 2 - 0.06, u + step / 2 + 0.06, 4.7, wall_h - 0.5, -0.1, 0.06)
					G.stud(t["Beam"], (u + step / 2, 0.06, mid), (0, 1, 0), 0.08)  # (where the bar crosses the rail)
			lbox(t["Beam"], -e, e, mid - 0.07, mid + 0.07, -0.1, 0.06)
		else:
			wall(t["Lower" if era == 3 else "Wall"], -e, e, 0.3, wall_h)
			if era == 2:
				# (0.3 under the eaves: the roof's line passes the wall's top, a timber proud of it stood out of the tiles)
				timbers(t["Beam"], -e, e, FLOOR, wall_h - 0.3, braces=False)
				lbox(t["Beam"], -e, e, 6.0, 6.4, -0.06, 0.22, 0.05)
			elif era == 3:
				lbox(t["Frame"], -e, e, 6.6, 6.9, -0.02, 0.16, 0.04)
				lbox(t["Beam"], -LEN / 2, LEN / 2, wall_h - 0.95, wall_h - 0.4, -0.02, 0.3, 0.06)
			else:
				# the capital: pilasters under a cornice, gold at their heads and along it
				n = len(bays)
				step = (LEN - 2 * T - 0.4) / n
				for i in range(n + 1):
					u = -e + 0.2 + i * step
					lbox(t["Stone"], u - 0.5, u + 0.5, 0.9, wall_h - 1.7, -0.02, 0.32, 0.05)
					lbox(t["Stone"], u - 0.62, u + 0.62, 0, 1.0, -0.02, 0.46, 0.06)
					lbox(t["Gold"], u - 0.62, u + 0.62, wall_h - 1.75, wall_h - 1.3, -0.02, 0.44, 0.05)
				lbox(t["Wall"], -LEN / 2 - 0.05, LEN / 2 + 0.05, wall_h - 1.2, wall_h + 0.02, -0.05, 0.52, 0.05)
				lbox(t["Wall"], -LEN / 2 - 0.05, LEN / 2 + 0.05, wall_h - 0.28, wall_h + 0.04, 0.4, 0.72, 0.04)
				lbox(t["Gold"], -LEN / 2 - 0.05, LEN / 2 + 0.05, wall_h - 1.34, wall_h - 1.16, -0.02, 0.6, 0.04)
			# (the game's windows in the bays, cut through by window_cut)
		face.put(body, t)

	# THE ROOF -----------------------------------------------------------------------------------------------------
	if era != 4:
		# a great gable to the front (the capital's: a pediment over the nave): courses of thatch or tiles, a roll
		# along the ridge, barge boards
		eave_x = half + over
		eave_y = ridge - pitch * eave_x
		rz0, rz1 = Z0 - over, Z1 + over
		drop = thick * math.sqrt(1 + pitch * pitch)
		run = math.hypot(eave_x, ridge - eave_y)
		for s in (-1, 1):
			if era == 1:
				# (thicker, each course standing well proud, as the sheet's: at 0.9 and 0.42 it read as flat shingles)
				thatch(body["Roof"], (s * eave_x, eave_y), (0, ridge), rz0, rz1, 5, thick + 0.25, 0.62)
			else:
				tiled(body["Roof"], "z", (s * eave_x, eave_y), (0, ridge), rz0, rz1, max(4, rnd(run / 1.15)), thick)
			for z in (rz0 - 0.12, rz1 + 0.12):
				mbar(body["Board"], (s * (eave_x + 0.1), eave_y - pitch * 0.1 - drop / 2, z), (0, ridge - drop / 2, z), 0.3,
					thick + 0.35)
		roll(body["Roof"], (0, -rz0 + 0.25, ridge + 0.15), (0, -rz1 - 0.25, ridge + 0.15), 0.85 if era == 1 else 0.4)

		def gable_end(t, tie):
			# the wall's triangle under the roof; the timber eras frame it: rafters, struts, a post, a collar
			G.prism(t["Wall"], [(-half + drop / pitch, wall_h), (half - drop / pitch, wall_h), (0, ridge - drop)], -T, 0)
			if era > 3:
				return
			bm = t["Beam"]
			# (every timber's eave end keeps half a stud under the roof's line: the module's own stood out of the roof)
			xs = HW - 0.8 / pitch - 0.2
			for s in (-1, 1):
				G.bar(bm, (s * xs, 0.1, wall_h + 0.3), (0, 0.1, ridge - under - 0.25), 0.3, 0.5)
				G.bar(bm, (s * 3.4, 0.08, wall_h + 0.2), (s * 6.8, 0.08, ridge - pitch * 6.8 - under - 0.5), 0.26, 0.45)
			# (the post stops at the gable's window, which is the game's)
			wy, wh = L["win"]
			lbox(bm, -0.25, 0.25, wall_h, wall_h + wy - wh / 2 - 0.45, -0.02, 0.26, 0.04)
			if wall_h + wy + wh / 2 + 0.45 < ridge - under - 0.6:
				lbox(bm, -0.25, 0.25, wall_h + wy + wh / 2 + 0.45, ridge - under - 0.5, -0.02, 0.26, 0.04)
			cw = half * (1 - 3.3 / rise) - 1
			lbox(bm, -cw, cw, wall_h + 3.08, wall_h + 3.52, -0.02, 0.26, 0.04)
			if tie:
				lbox(bm, -HW + 0.9, HW - 0.9, wall_h - 0.25, wall_h + 0.25, -0.02, 0.28, 0.05)

		t = mk()
		gable_end(t, True)
		back.put(body, t)
		t = mk()
		gable_end(t, False)
		front.put(gable if era == 1 else body, t)
		if era == 1:
			# the open truss the first levels show in place of the gable
			t = mk()
			bm, n = t["Beam"], -0.45
			for s in (-1, 1):
				G.bar(bm, (s * (HW - 1.2), n, wall_h + 0.1), (0, n, ridge - under), 0.6, 0.6)
				G.bar(bm, (s * 3.4, n, wall_h), (s * 6.8, n, ridge - pitch * 6.8 - under - 0.4), 0.45, 0.45)
			lbox(bm, -0.3, 0.3, wall_h, ridge - under, n - 0.3, n + 0.3, 0.05)
			cw = half * 0.45 - 0.5
			lbox(bm, -cw, cw, wall_h + rise * 0.55 - 0.25, wall_h + rise * 0.55 + 0.25, n - 0.25, n + 0.25, 0.05)
			front.put(truss, t)
		if era <= 3:
			# two trusses over the hall
			for z in (Z0 + 4.3, Z1 - 1.8):
				mbox(beam, -HW + T - 0.05, HW - T + 0.05, wall_h - 0.62, wall_h + 0.02, z - 0.32, z + 0.32, 0.05)
				mbox(beam, -0.27, 0.27, wall_h, ridge - under, z - 0.27, z + 0.27)
				for s in (-1, 1):
					mbar(beam, (s * (HW - 1.1), wall_h + 0.1, z), (0, ridge - under, z), 0.5, 0.5)
		else:
			# the capital: flat aisle roofs either side of the nave, an entablature across the front, gold lines
			for s in (-1, 1):
				mbox(body["Stone"], s * (K_AISLE - 0.05), s * (HW + 0.05), wall_h - 0.22, wall_h + 0.22, Z0 - 0.05, Z1 + 0.05)
			mbox(body["Wall"], -HW - 0.57, HW + 0.57, wall_h - 1.22, wall_h + 0.02, Z0 - 1.72, Z0 + 0.62, 0.06)
			for y in (wall_h - 0.2, wall_h - 1.22):
				mbox(body["Gold"], -HW - 0.66, HW + 0.66, y, y + 0.17, Z0 - 1.81, Z0 + 0.4, 0.03)
	else:
		# a barrel vault in the era's roof: courses of shingles under steel ribs and purlins, an arch at each end
		za, zb = Z0 - over, Z1 + over

		def P(a, g):
			return ((HW + g) * math.cos(a), wall_h + (rise + g) * math.sin(a))

		def rib(z0, z1, g0, g1, n=16):
			secs = []
			for k in range(n + 1):
				(x0, y0), (x1, y1) = (P(math.pi * k / n, g) for g in (g0, g1))
				secs.append([(x0, -z0, y0), (x1, -z0, y1), (x1, -z1, y1), (x0, -z1, y0)])
			G.sweep(beam, secs)

		for k in range(16):
			a0, a1 = math.pi * k / 16, math.pi * (k + 1) / 16
			lo, hi = (a0, a1) if k < 8 else (a1, a0)
			sec = [P(lo, -0.15), P(lo, 0.3), P(hi, 0.17), P(hi, -0.15)]
			G.sweep(body["Roof"], [[(x, -z, y) for x, y in sec] for z in (za, zb)])
		rib_z = [Z0 + 0.2 + i * (LEN - 0.4) / 4 for i in range(5)]
		for z in rib_z:
			rib(z - 0.2, z + 0.2, 0.1, 0.5)
		rib(za - 0.1, za + 0.4, -0.45, 0.55)
		rib(zb - 0.4, zb + 0.1, -0.45, 0.55)
		for k in range(1, 12):
			a = math.radians(k * 15)
			x, y = P(a, 0.4)
			rr = 0.2 if k == 6 else 0.14
			roll(beam, (x, -za + 0.05, y), (x, -zb - 0.05, y), rr, 6)
			# (item 22: a rivet on the purlin over each rib it crosses, and on each end rib over the purlin's end)
			nx, ny = math.cos(a) / (HW + 0.5), math.sin(a) / (rise + 0.5)
			nl = math.hypot(nx, ny)
			out = (nx / nl, 0, ny / nl)
			px, py = P(a, 0.4 + rr)
			for z in rib_z:
				G.stud(beam, (px, -z, py), out, 0.09)
			ex, ey = P(a, 0.55)
			for z in (za + 0.15, zb - 0.15):
				G.stud(beam, (ex, -z, ey), out, 0.1)

	# THE GREAT CHIMNEY, outside the left wall: a foot, a shoulder, two shafts, a cap -----------------------------------
	tall_top = ridge + L["stack"]
	low_top = ridge + 1.5  # (the first era's, before its upper stack is built)
	mid_top = min(wall_h + 6, (low_top if era == 1 else tall_top) - 3)

	def tier(dst, slot, w, y0, y1):
		h = w / 2
		if era == 5:
			# the capital's is round
			r = w * 0.55 + 0.1
			G.lat(dst[slot], [(r, y0), (r, y1)], 16, CX, -CZ, cap_bottom=True, cap_top=True)
		elif slot == "Chimney" and era != 2:
			# stone: courses of blocks round a core
			mbox(dst[slot], CX - h + 0.25, CX + h - 0.25, y0, y1, CZ - h + 0.25, CZ + h - 0.25)
			rows = max(1, rnd((y1 - y0) / 1.5))
			for ang, ox, oy, wide in ((-math.pi / 2, CX + h, -CZ, True), (math.pi / 2, CX - h, -CZ, True),
				(0, CX, -CZ + h, False), (math.pi, CX, -CZ - h, False)):
				tt = mk()
				half_u = h + 0.05 if wide else h - 0.3
				courses(tt[slot], -half_u, half_u, y0, y1, -0.3, 0.05, rows, 1.9 if wide else 1.6)
				Face(ang, ox, oy).put(dst, tt)
		else:
			mbox(dst[slot], CX - h - 0.05, CX + h + 0.05, y0, y1, CZ - h - 0.05, CZ + h + 0.05, 0.08)

	# (a broad stack, as every era's sheet draws it: at 4.4 to 2.8 it read as a thin pipe behind the roof)
	tier(body, "Chimney", 5.3, 0, 5)
	tier(body, "Cap", 4.8, 5, 5.6)
	tier(body, "Chimney", 4.1, 5.6, mid_top)
	tier(body, "Cap", 3.85, mid_top, mid_top + 0.5)
	tier(body, "Chimney", 3.4, mid_top + 0.5, low_top if era == 1 else tall_top)
	if era == 1:
		tier(stack, "Chimney", 3.4, low_top, tall_top)
	tier(stack if era == 1 else body, "Cap", 4.3, tall_top, tall_top + 0.7)
	if era == 3:
		tier(body, "Frame", 3.65, mid_top + 4, mid_top + 4.4)
	elif era >= 4:
		for fr in (0.2, 0.55, 0.9):
			y = mid_top + (tall_top - mid_top) * fr
			tier(body, "Gold", 3.7, y - 0.22, y + 0.22)
		tier(body, "Gold", 4.4, 8.2, 8.7)

	# THE HAMLET'S STRAW LEAN-TO over the table (the module's LeanRoof at feature 5, a slab of 0.9 from the wall at
	# 6.6 to the posts at 5.35): two shaggy courses on its top face, the slab kept as the collision
	lean = mk()
	if era == 1:
		y0 = min(wall_h - 1.6, 8)
		thatch(lean["Roof"], (K_TX - 0.5, y0 - 1.25 + 0.45), (-HW, y0 + 0.45), K_TZ0 - 0.4, K_TZ1 + 0.4, 2, 0.9, 0.55)

	def rows(name, d):
		return [(f"{name}_{k}", d[k], (0, 0, 0), k, 35) for k in K_FIELDS if k not in alias and d[k].v]

	KITCHEN[era] = dict(body=rows(f"KitchenBody{era}", body), truss=rows("KitchenTruss1", truss),
		gable=rows("KitchenGable1", gable), stack=rows("KitchenStack1", stack), lean=rows("KitchenLean1", lean))
	return KITCHEN[era]


def kitchen(era, part="body"):
	G.COL.update(K_PAINT[era])
	return kitchen_set(era)[part]


# ---------------------------------------------------------------- moulds every later landmark shares
# (the owner, 2026-11-18: the parts that come back house after house are made once and called with other numbers)


def arch_at(half, spring, R, a, g=0.0):
	# a point of the modules' arch (half its width, its spring line, its rise) at angle `a`, `g` outside it
	return ((half + g) * math.cos(a), spring + (R + g) * math.sin(a))


def ring_band(m, half, spring, R, g0, g1, n0, n1, a0=0.0, a1=math.pi, n=24):
	# a band round that arch on a face: from g0 to g1 outside it, n0..n1 out of the wall
	secs = []
	for k in range(n + 1):
		(ui, vi), (uo, vo) = (arch_at(half, spring, R, a0 + (a1 - a0) * k / n, g) for g in (g0, g1))
		secs.append([(ui, n0, vi), (uo, n0, vo), (uo, n1, vo), (ui, n1, vi)])
	G.sweep(m, secs)


def arch_wall(m, half, hw, spring, R, v0, top, n0=-T, n1=0.0):
	# a front wall with ONE wide arch: a pier each side, the wall over the arch cut straight four times a side as the
	# modules' archWall is (a ring hides the cuts)
	for s in (-1, 1):
		lbox(m, s * half, s * hw, v0, top, n0, n1)
		for k in range(4):
			(px, py), (qx, qy) = (arch_at(half, spring, R, math.radians(j * 22.5)) for j in (k, k + 1))
			G.prism(m, [(s * px, py), (s * px, top), (s * qx, top), (s * qx, qy)], n0, n1)


def rafter_pair(m, pitch, y, ridge, drop, n=0.08, w=0.26, t=0.4, gap=0.3):
	# two rafters on a gable's face, parallel to the roof and `gap` under its slab: no timber stands out of a roof
	d = drop + gap
	x0 = (ridge - d - (y + 0.5)) / pitch
	for s in (-1, 1):
		G.bar(m, (s * x0, n, y + 0.5), (0, n, ridge - d), w, t)


def cross_roof(out, mk, y, half, z0, z1, up, cross, cu, over=0.9, over2=0.6, tie=False):
	# The modules' tiledRoof: a gabled roof whose ridge runs along x over walls `half` wide from z0 to z1, `up` high
	# from the wall top `y`, and a cross gable `cross` wide and `cu` high over the middle of the front. Tiles (the
	# cross slopes end in the valleys), ridge rolls, barge boards, the three gables' plaster and their timber.
	zc, span = (z0 + z1) / 2, z1 - z0
	pm, p2 = up / (span / 2), cu / (cross / 2)
	th, th2 = min(0.6, max(0.25, span * 0.035)), min(0.6, max(0.25, cross * 0.035))
	drop, drop2 = th * math.sqrt(1 + pm * pm), th2 * math.sqrt(1 + p2 * p2)
	ridge, xe = y + up, half + over
	# (the cross eave stops where it would sink under the main slope)
	cx = min(cross / 2 + over2, (cu + pm * over2) / p2 - 0.02)
	roof, board = out["Roof"], out["Board"]
	rows = max(4, rnd(math.hypot(span / 2 + over, up + pm * over) / 1.15))
	rows2 = max(3, rnd(math.hypot(cx, p2 * cx) / 1.15))
	fe, be = (z0 - over, y - pm * over), (z1 + over, y - pm * over)
	tiled(roof, "x", be, (zc, ridge), -xe, xe, rows, th)
	for a, b in ((-xe, -cross / 2), (cross / 2, xe)):
		tiled(roof, "x", fe, (zc, ridge), a, b, rows, th)
	# (behind the cross gable's wall the main slope starts inside it: no eave strip stands before that wall)
	tiled(roof, "x", fe, (zc, ridge), -cross / 2, cross / 2, rows, th, a_from=(over + 0.5) * math.sqrt(1 + pm * pm))
	roll(roof, (-xe - 0.15, -zc, ridge + 0.08), (xe + 0.15, -zc, ridge + 0.08), 0.3)
	roll(roof, (0, -(z0 - over2 - 0.15), y + cu + 0.06), (0, -(z0 + cu / pm + 0.2), y + cu + 0.06), 0.26)
	zv = z0 - over2 - 0.1
	for s in (-1, 1):
		tiled(roof, "z", (s * cx, y + cu - p2 * cx), (0, y + cu), z0 - over2, None, rows2, th2,
			cut=lambda x: z0 + (cu - p2 * abs(x)) / pm)
		x = s * (xe + 0.1)
		for (ez, ey), d in ((fe, -1), (be, 1)):
			mbar(board, (x, ey - pm * 0.1 - drop / 2, ez + d * 0.1), (x, ridge - drop / 2, zc), 0.3, th + 0.35)
		mbar(board, (s * (cx + 0.1), y + cu - p2 * (cx + 0.1) - drop2 / 2, zv), (0, y + cu - drop2 / 2, zv), 0.3, th2 + 0.35)
		# a side's gable: plaster under the slab, a post, a rail, rafters
		t = mk()
		bm = t["Beam"]
		G.prism(t["Wall"], [(-span / 2 + drop / pm, y), (span / 2 - drop / pm, y), (0, ridge - drop)], -T, 0)
		lbox(bm, -0.2, 0.2, y, ridge - drop - 0.3, -0.02, 0.24, 0.04)
		hl = min(span * 0.25, (up * 0.58 - drop - 0.17) / pm - 0.05)
		lbox(bm, -hl, hl, y + up * 0.42 - 0.17, y + up * 0.42 + 0.17, -0.02, 0.22, 0.04)
		rafter_pair(bm, pm, y, ridge, drop)
		if tie:
			lbox(bm, -span / 2 + 0.6, span / 2 - 0.6, y - 0.02, y + 0.38, -0.02, 0.26, 0.05)
		Face(-s * math.pi / 2, s * half, -zc).put(out, t)
	# the front gable (the game's own window stands before it)
	t = mk()
	G.prism(t["Wall"], [(-cross / 2 + drop2 / p2, y), (cross / 2 - drop2 / p2, y), (0, y + cu - drop2)], -T, 0)
	hl = cross / 2 - (0.3 + drop2) / p2 - 0.1
	lbox(t["Beam"], -hl, hl, y - 0.17, y + 0.3, -0.02, 0.24, 0.05)
	rafter_pair(t["Beam"], p2, y, y + cu, drop2)
	Face(0, 0, -z0).put(out, t)


def barrel(roof, beam, hw, spring, R, za, zb, ribs, lip=0.3, rib=(0.1, 0.5), purlins=11, n=16):
	# a barrel vault over walls `hw` apart from za to zb: courses in the era's roof, ribs ((z, half its width)) and
	# purlins in its steel
	def P(a, g):
		return arch_at(hw, spring, R, a, g)

	for k in range(n):
		a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
		lo, hi = (a0, a1) if k < n // 2 else (a1, a0)
		sec = [P(lo, -0.15), P(lo, lip), P(hi, lip * 0.55), P(hi, -0.15)]
		G.sweep(roof, [[(x, -z, y) for x, y in sec] for z in (za, zb)])
	for z, w in ribs:
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (P(math.pi * k / n, g) for g in rib)
			secs.append([(x0, -(z - w), y0), (x1, -(z - w), y1), (x1, -(z + w), y1), (x0, -(z + w), y0)])
		G.sweep(beam, secs)
	for k in range(1, purlins + 1):
		x, y = P(math.pi * k / (purlins + 1), rib[1] - 0.1)
		roll(beam, (x, -za + 0.05, y), (x, -zb - 0.05, y), 0.12, 6)


def planks(m, u0, u1, v0, v1, w=0.7):
	# a wall of boards on a face: every other one a little proud, grooves between
	k = max(1, round((u1 - u0) / w))
	step = (u1 - u0) / k
	lbox(m, u0, u1, v0, v1, -T, -0.04)
	for i in range(k):
		lbox(m, u0 + i * step + 0.03, u0 + (i + 1) * step - 0.03, v0, v1 + 0.02, -T, 0.05 if i % 2 else 0.0)


def plank_door(t, w, h, floor, frame="Beam", uc=0.0):
	# a plank door on a wall's face, `w` half its width: boards, two ledges, jambs and a head
	pl = t["Shutters"]
	lbox(pl, uc - w, uc + w, floor, floor + h, -0.02, 0.05)
	for i in range(4):
		lbox(pl, uc - w + i * w / 2 + 0.03, uc - w + (i + 1) * w / 2 - 0.03, floor + 0.04, floor + h - 0.04, 0.0, 0.1)
	for v in (floor + 0.55, floor + h - 0.8):
		lbox(pl, uc - w + 0.08, uc + w - 0.08, v, v + 0.26, 0.05, 0.16, 0.03)
	for s in (-1, 1):
		lbox(t[frame], uc + s * w, uc + s * (w + 0.3), floor, floor + h, -0.06, 0.26, 0.05)
	lbox(t[frame], uc - w - 0.4, uc + w + 0.4, floor + h, floor + h + 0.35, -0.06, 0.3, 0.05)


def gable_roof(out, mk, cx, half, y, za, zb, up, over, thatched=False, barge="Board"):
	# The modules' frontGable: a roof whose ridge runs front to back over walls `half` each side of x = cx, from za to
	# zb, `up` high from the wall top `y`: thatch or tiles, barge boards at both ends, a ridge roll. Returns its pitch,
	# the slab's drop and the ridge's height, for the gables under it.
	pitch = up / half
	# (thatch thick, each course standing proud, as the four-side sheets draw it: the Garden's, 2026-11-18)
	th = 0.9 if thatched else min(0.6, max(0.25, half * 2 * 0.035))
	drop, ridge = th * math.sqrt(1 + pitch * pitch), y + up
	run = math.hypot(half + over, up + pitch * over)
	t = mk()
	for s in (-1, 1):
		eave = (s * (half + over), y - pitch * over)
		if thatched:
			thatch(t["Roof"], eave, (0, ridge), za - over, zb + over, max(3, rnd(run / 2.6)), th, 0.7)
			# the barge boards UNDER the straw's ends (in front of it they hid its courses)
			dv = drop + 0.2
			for z in (za - over + 0.2, zb + over - 0.2):
				mbar(t[barge], (s * (half + 0.3), y - pitch * 0.3 - dv, z), (0, ridge - dv, z), 0.3, 0.45)
			continue
		tiled(t["Roof"], "z", eave, (0, ridge), za - over, zb + over, max(3, rnd(run / 1.15)), th)
		for z in (za - over - 0.12, zb + over + 0.12):
			mbar(t[barge], (s * (half + over + 0.1), y - pitch * (over + 0.1) - drop / 2, z), (0, ridge - drop / 2, z), 0.3,
				th + 0.35)
	r = 0.8 * min(1, half / 5) if thatched else 0.3
	roll(t["Roof"], (0, -(za - over - 0.25), ridge + 0.1), (0, -(zb + over + 0.25), ridge + 0.1), r)
	Face(0, cx, 0).put(out, t)
	return pitch, drop, ridge


def gable_wall(t, half, y, pitch, drop, ridge, slot="Wall", rail=True, struts=True, n0=-T):
	# a gable's face under such a roof (the face's u = 0 under the ridge): plaster under the slab, a rail on the wall
	# top, two struts, rafters; no post in the middle (an emblem hangs there)
	G.prism(t[slot], [(-half + drop / pitch, y), (half - drop / pitch, y), (0, ridge - drop)], n0, 0)
	bm = t["Beam"]
	if rail:
		lbox(bm, -half + 0.9, half - 0.9, y - 0.02, y + 0.42, -0.02, 0.26, 0.05)
	if struts:
		for s in (-1, 1):
			G.bar(bm, (s * half * 0.62, 0.08, y + 0.3), (s * half * 0.3, 0.08, ridge - drop - pitch * half * 0.3 - 0.55), 0.24, 0.3)
	if rail or struts:
		rafter_pair(bm, pitch, y, ridge, drop)


def stone_stack(out, mk, slot, cx, cz, w, y0, y1, row=0.9):
	# a square chimney shaft of fieldstone: courses of blocks round a core (the Kitchen's)
	h = w / 2
	mbox(out[slot], cx - h + 0.25, cx + h - 0.25, y0, y1, cz - h + 0.25, cz + h - 0.25)
	rows = max(1, rnd((y1 - y0) / row))
	for ang, ox, oy, wide in ((-math.pi / 2, cx + h, -cz, True), (math.pi / 2, cx - h, -cz, True),
		(0, cx, -cz + h, False), (math.pi, cx, -cz - h, False)):
		tt = mk()
		half_u = h + 0.05 if wide else h - 0.3
		courses(tt[slot], -half_u, half_u, y0, y1, -0.3, 0.05, rows, w)
		Face(ang, ox, oy).put(out, tt)


def box_room(out, mk, xa, xb, za, zb, v0, v1, slot, faces="fob", n0=-T):
	# the walls of a room that stands against a hall: its front, its outer side (xb) and its back, corner to corner
	t = mk()
	u0, u1 = sorted((xa, xb))
	if "f" in faces:
		lbox(t[slot], u0, u1, v0, v1, n0, 0)
		Face(0, 0, -za).put(out, t)
	if "b" in faces:
		t = mk()
		lbox(t[slot], -u1, -u0, v0, v1, n0, 0)
		Face(math.pi, 0, -zb).put(out, t)
	if "o" in faces:
		s = 1 if xb > xa else -1
		t = mk()
		lbox(t[slot], -(zb - za) / 2, (zb - za) / 2, v0, v1, n0, 0)
		Face(-s * math.pi / 2, xb, -(za + zb) / 2).put(out, t)


# ---------------------------------------------------------------- the Garden's house
# (only the house across the back of the garden: fence, gate, beds, water tower, the glass and the kit's pieces stay
# the module's)

G_FIELDS = ("Stone", "Wall", "Lower", "Beam", "Gold", "Board", "Roof", "Frame", "Glass", "Shutters", "Iron", "Copper")
GF, G_Z0, G_Z1 = 0.2, 18.5, 28.5  # the module's FLOOR, HZ and zb: its floor, its front wall and its back wall
G_LOOK = {1: (5.4, 6.41, 4.2), 2: (6.5, 6.55, 5.55), 3: (7.2, 4.5, 4.7), 4: (9.0, 6.4, 3.2), 5: (10.0, 6.95, 2.55)}  # hw, wallH, rise
# (Iron: the rivets on the timbers' joints, dark as the Granary's, every era; the owner, 2026-11-19)
G_PAINT = {
	1: dict(Stone=rgb(150, 146, 138), Wall=rgb(240, 212, 178), Lower=rgb(182, 106, 50), Beam=rgb(172, 98, 42),
		Gold=rgb(236, 190, 70), Board=rgb(148, 82, 34), Roof=rgb(238, 172, 60), Frame=rgb(158, 90, 38),
		Glass=rgb(255, 214, 120), Shutters=rgb(120, 150, 96), Iron=IRON),
	2: dict(Stone=rgb(232, 222, 200), Wall=rgb(244, 224, 194), Lower=rgb(190, 92, 66), Beam=rgb(62, 132, 116),
		Gold=rgb(236, 190, 70), Board=rgb(172, 98, 42), Roof=rgb(198, 70, 58), Frame=rgb(68, 140, 124),
		Glass=rgb(250, 198, 100), Shutters=rgb(60, 138, 120), Iron=IRON),
	3: dict(Stone=rgb(176, 156, 148), Wall=rgb(246, 232, 214), Lower=rgb(206, 188, 180), Beam=rgb(150, 88, 40),
		Gold=rgb(236, 190, 70), Board=rgb(128, 70, 32), Roof=rgb(190, 62, 50), Frame=rgb(216, 200, 192),
		Glass=rgb(250, 198, 100), Shutters=rgb(120, 150, 96), Iron=IRON),
	4: dict(Stone=rgb(92, 94, 100), Wall=rgb(100, 230, 200), Lower=rgb(198, 112, 74), Beam=rgb(128, 124, 120),
		Gold=rgb(224, 170, 70), Board=rgb(104, 101, 98), Roof=rgb(66, 108, 186), Frame=rgb(214, 208, 196),
		Glass=rgb(250, 202, 108), Shutters=rgb(104, 101, 98), Iron=IRON),
	5: dict(Stone=rgb(226, 210, 206), Wall=rgb(248, 236, 232), Lower=rgb(226, 210, 206), Beam=rgb(240, 226, 222),
		Gold=rgb(236, 192, 76), Board=rgb(236, 192, 76), Roof=rgb(44, 84, 170), Frame=rgb(236, 192, 76),
		Glass=rgb(250, 204, 112), Shutters=rgb(176, 112, 58), Iron=IRON),  # (era 5's Shutters: the back's plank door)
}
for _p in G_PAINT.values():
	_p["Copper"] = rgb(226, 132, 78)  # (the era-4 greenhouse's pipes; no other era writes it, so it has no mesh there)
G_NAMES = dict(body="GardenBody{}", truss="GardenTruss1", gable="GardenGable1", lean="GardenLean1", roof="GardenRoof3",
	storey="GardenStorey3", dormer="GardenDormer2")
GARDEN = {}


def rr(s, a, c, r):
	# the right half of a rounded rectangle (half sizes a across, c along, corners r), from the front's middle round to
	# the back's middle: the point `s` along it and the outward normal there, (x, z, nx, nz) about its middle
	l1, la, l2 = a - r, math.pi * r / 2, 2 * (c - r)
	if s <= l1:
		return s, -c, 0.0, -1.0
	s -= l1
	if s <= la:
		k = s / r
		return a - r + r * math.sin(k), -c + r - r * math.cos(k), math.sin(k), -math.cos(k)
	s -= la
	if s <= l2:
		return a, -c + r + s, 1.0, 0.0
	s -= l2
	if s <= la:
		k = s / r
		return a - r + r * math.cos(k), c - r + r * math.sin(k), math.cos(k), math.sin(k)
	return max(0.0, a - r - (s - la)), c, 0.0, 1.0


def rr_len(a, c, r):
	return 2 * (a - r) + math.pi * r + 2 * (c - r)


def rr_from(x, a, c, r):
	# how far round from the front's middle that half reaches x
	if x <= a - r:
		return max(0.0, x)
	return a - r + r * math.asin(min(1.0, (x - (a - r)) / r))


# The ONE straw of every era-1 roof (the owner, 2026-11-19: "kết cấu mái rạ cho tất cả các nhà era 1 không hoàn toàn
# giống nhau"): the fat tiers of `straw_tier` and the lean-tos' `straw_lean` all cut their section from these. What may
# differ per house is what its sheet draws (tier count, heights, widths, the gable cut). `tuft` is one tuft's width along
# the fringe in GAME studs (every other one hangs lower): the module's step is tuft / the house's HouseScale (`scale`,
# set per body by `audited`), so the six roofs show one tuft size in the game. It sets the triangles: about 16 a tuft
# round a tier's foot. The hang is 0.32 at the Breeding House's scale 2.3 and keeps its game length on the others.
STRAW = dict(bulge=2.0, tuft=2.0, thick=0.6, scale=2.3)
STRAW_FACE = ((0.15, 0.22), (0.35, 0.15), (0.6, 0.07), (1.0, 0.0))

# The ONE tile of every era-2 roof (landmark-build item 27, the owner's order 2026-11-19: era 2 of the six houses to one
# standard): `tile_roof`, `verge_tiles` and `ridge_rolls` cut their sizes from these, in GAME studs; the module's value is
# the game's / the house's HouseScale (`scale`, set per body by `audited`), so the six roofs show one tile. The sheets draw
# a tile about 3 studs across and 3 down, and that is its size (the owner, 2026-11-20, on the first one, widened to 5.6 by
# 5.0 to keep a house's tiles under 4,000 triangles: "mỗi viên ngói vừa thô vừa to"); its relief and the verges and
# ridge rolls shrink with it. The Granary's tiles come to about 10,000 triangles, 7 a tile. `w` along the ridge, `course`
# up the slope, `lip` the foot's height over the course below, `dome` the crown's rise over the tile's edges, `ridge`
# the ridge roll's radius, `verge_w` and `verge_t` the verge tile's width and its thickness out of the slope. `tiled()`
# stays for eras 3 to 5.
TILE = dict(w=3.2, course=3.0, lip=0.6, dome=0.55, ridge=0.75, verge_w=1.1, verge_t=1.4, scale=2.2)

# The ONE slate of every era-4 roof (landmark-build item 27, 2026-11-23): the blue slate of the village, flat slates the
# size of the sheet's (measured on the Granary's era-4 right slope: about 3.1 studs across, 3.4 down the slope once the
# slope's foreshortening is undone), courses lapped (`lip` 0.35 the foot over the course below), a crown of only 0.1
# so a slate reads flat and not as a clay tile. Same road as TILE: `tile_roof(..., mould=SLATE)`, `verge_tiles` and
# `ridge_rolls` with `mould=SLATE`; a house differs only in run, pitch and cuts. `audited` sets its scale.
SLATE = dict(w=3.0, course=3.2, lip=0.35, dome=0.1, ridge=0.7, verge_w=1.0, verge_t=1.0, scale=2.2)


def straw_step():
	return STRAW["tuft"] / STRAW["scale"]


def straw_hang():
	return 0.32 * 2.3 / STRAW["scale"]


def straw_prof(crown=False):
	# the section as (t, out, rise): round the fringe and up the face, then back down inside (the face's rows close
	# where a high `p` turns it in under the next tier). `bulge` swells the fringe and the face out of the line: at 1 the
	# tiers read as thin slabs beside the sheets
	b, thick = STRAW["bulge"], STRAW["thick"]
	tip = (0.0, 0.24 * b, 0.1)
	face = [(t, o * b, 0.0) for t, o in STRAW_FACE]
	inside = (0.06, -thick * 0.7, 0.22)
	return tip, [inside, tip] + face if crown else [tip] + face + [(1.0, -thick * 0.6, 0.0), (0.5, -thick, 0.0), inside]


def straw_lean(m, xo, yo, xi, yi, z0, z1):
	# A lean-to's straw: ONE slope of the same tier, from the eave (xo, yo) up to the wall (xi, yi), z0..z1 along it: the
	# same section (a fringe of tufts, every other one hanging lower, the face swelling then lying down on the line, the
	# thickness `thick` under it), swept along z and closed at both ends
	b, thick = STRAW["bulge"], STRAW["thick"]
	run = math.hypot(xi - xo, yi - yo)
	dx, dy = (xi - xo) / run, (yi - yo) / run
	nx, ny = (-dy, dx) if dx > 0 else (dy, -dx)  # the slope's normal, the one that points up
	away = 1.0 if xo > xi else -1.0  # outward, off the wall
	prof = [(0.0, 0.0, 0.24 * b, 0.1)] + [(t, o * b, 0.0, 0.0) for t, o in STRAW_FACE] + [
		(1.0, -thick, 0.0, 0.0), (0.0, -thick, 0.0, 0.05)]
	hg = straw_hang()

	def section(z, hang):
		return [(xo + (xi - xo) * t + nx * n + away * (out + (0.06 if hang and k == 0 else 0.0)), -z,
			yo + (yi - yo) * t + ny * n + rise - (hg if hang and k == 0 else 0.0)) for k, (t, n, out, rise) in enumerate(prof)]

	n = max(2, 2 * round((z1 - z0) / straw_step() / 2))
	G.sweep(m, [section(z0 + (z1 - z0) * j / n, j % 2 == 0) for j in range(n + 1)])


def straw_seat(depth):
	# how far (plumb, down from its top edge) a tier's cut edge laps onto a gable rafter `depth` deep (plumb): enough
	# that no gap shows between straw and timber, short of the rivets on the rafter's middle line. (The owner,
	# 2026-11-23: "có một khoảng hở nhỏ giữa khung gỗ và mái rạ": the edges stood 0.55 off the rafters' outer edge)
	return max(0.05, min(0.3, depth / 2 - 0.18))


def straw_tier(m, zc, y0, y1, a, c, p=2.0, cut=None, crown=None):
	# One tier of a beehive thatch (the Garden's era 1): a band of straw round the house from y0 up to y1, where the
	# tier above hides it; `a` and `c` its half width across and along (at its foot, at its top), drawn in faster
	# towards the top as `p` grows; its foot one fringe of tufts, every other one hanging lower. `cut(y)`: the half
	# width it leaves open over each gable, and it is two halves, front to back round each side; `crown` (a height):
	# it closes over the top in a low cap instead of tucking under a tier. Its section is `straw_prof`'s.
	step, hg = straw_step(), straw_hang()

	def size(t):
		f = t**p
		aa, cc = a[0] - (a[0] - a[1]) * f, c[0] - (c[0] - c[1]) * f
		return aa, cc, min(1.3, 0.45 * aa, 0.45 * cc)

	tip, prof = straw_prof(crown)

	def point(u, side, t, out, rise):
		y = y0 + (y1 - y0) * t + rise
		aa, cc, r = size(t)
		s0 = rr_from(cut(y), aa, cc, r) if cut else 0.0
		x, z, nx, nz = rr(s0 + u * (rr_len(aa, cc, r) - 2 * s0), aa, cc, r)
		return (side * (x + nx * out), -(zc + z + nz * out), y)

	def section(u, side, j):
		hang = j % 2 == 0
		return [point(u, side, t, out + 0.06, rise - hg) if (t, out, rise) == tip and hang else
			point(u, side, t, out, rise) for t, out, rise in prof]

	aa, cc, r = size(0.0)
	s0 = rr_from(cut(y0), aa, cc, r) if cut else 0.0
	n = max(4, 2 * round((rr_len(aa, cc, r) - 2 * s0) / step / 2))
	if cut:
		for side in (1, -1):
			G.sweep(m, [section(j / n, side, j) for j in range(n + 1)])
		return
	rows = []
	for sec in [section(j / n, 1, j) for j in range(n)] + [section(1 - j / n, -1, n + j) for j in range(n)]:
		i0 = m.add(sec)
		rows.append(list(range(i0, i0 + len(sec))))
	k = len(rows)
	if not crown:
		for i in range(k):
			G.bridge(m, rows[i], rows[(i + 1) % k], len(prof))
		return
	for i in range(k):
		ra, rb = rows[i], rows[(i + 1) % k]
		for q in range(len(prof) - 1):
			m.f.append((ra[q], rb[q], rb[q + 1], ra[q + 1]))
	# the cap: a ring half way in, the crown's middle over it; a ceiling under the band
	at, ct, _ = size(1.0)
	shrink = (ct - at * 0.5) / ct
	mid = [m.add([(m.v[r[-1]][0] * 0.5, -zc + (m.v[r[-1]][1] + zc) * shrink, y1 + (crown - y1) * 0.65)]) for r in rows]
	cap, low = m.add([(0.0, -zc, crown)]), m.add([(0.0, -zc, y0 + 0.22)])
	for i in range(k):
		j = (i + 1) % k
		m.f.append((rows[i][-1], rows[j][-1], mid[j], mid[i]))
		m.f.append((mid[i], mid[j], cap))
		m.f.append((rows[j][0], rows[i][0], low))


def garden4(body, mk, hw, Z0, Z1):
	# era 4, the slime-tech GREENHOUSE (LOOKS[4] of Garden.luau), remodelled 2026-11-23 on views/garden_views_era4.webp
	# (the front's 600 px are the hall's 18 studs: 33.5 px a stud; docs/areas/village-v2/garden-remodel.md, "Era 4"): an
	# all-glass hall 18 wide and 10 deep in a steel frame on a dark plinth of blocks: glass walls in a grid under a head
	# beam, ONE great open arch in the front ringed in steel, a double door in the back, a glass barrel vault (spring 6.4,
	# rise 3.2) in ribs and purlins with a raised arched gable ring at each end, a raised glass clerestory on the crown
	# with a gold finial, two copper pipes bending over the roof. The sheet's depth (about 16) is INFERRED shorter: the
	# module's plot is 10 deep. Heights above the floor are `h`, in the module's y `Y(h)`. Lanterns, the interior, the
	# pipe from the tower and the colliders are the module's.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	PL, GL, BT = 1.0, 5.5, 6.4  # the plinth's top, the glass's top (the head beam's foot), the head beam's top
	MID = 3.25  # the rail across the glass
	RISE = 3.2
	P1 = 0.45
	FM = P1 / RANK_FACE["post"]
	FR = FM * RANK_FACE["rail"]
	FB = FM * RANK_FACE["brace"]
	RR = 0.13  # a rivet's radius (0.34 in the game at the Garden's 2.6)

	def Y(h):
		return GF + h

	spring = Y(BT)
	A_HALF, A_SPRING, A_RISE, A_RING = 3.2, 3.9, 1.6, 0.5  # the great arch (its top meets the head beam)
	G_HALF, G_RISE, G_RING = 4.4, 3.0, 0.5  # the raised gable ring over each end
	D_HALF, D_SPRING, D_RISE, D_RING = 1.7, 3.0, 1.2, 0.35  # the back door
	C_HALF, C_SPRING, C_RISE = 3.0, Y(10.2), 1.2  # the clerestory
	cz0, cz1 = Z0 + 2.6, Z1 - 2.6

	def rivet(t, u, v, n=None):
		G.stud(t["Iron"], (u, FM - 0.02 if n is None else n, v), (0, 1, 0), RR)

	def post(t, u, v0, v1, w):
		lbox(t["Beam"], u - w / 2, u + w / 2, v0, v1, -0.1, P1, 0.08)

	def head(t, u0, u1):
		lbox(t["Beam"], u0, u1, Y(GL), Y(BT), -0.1, FM, 0.08)

	def rails(t, u0, u1):
		# the sill rail over the plinth, the middle rail (it runs in front of the posts)
		lbox(t["Beam"], u0, u1, Y(PL), Y(PL) + 0.25, -0.1, FR)
		lbox(t["Beam"], u0, u1, Y(MID) - 0.14, Y(MID) + 0.14, -0.1, FR)

	def glaze(t, u0, u1, v0, v1, cells, rows, mid=False):
		# the grid of a glass panel: mullions, and rails (the middle one is `rails`')
		for k in range(1, cells):
			u = u0 + (u1 - u0) * k / cells
			lbox(t["Beam"], u - 0.07, u + 0.07, v0, v1, -0.2, 0.1)
		for j in range(1, rows):
			v = v0 + (v1 - v0) * j / rows
			if not (mid and abs(v - Y(MID)) < 0.3):
				lbox(t["Beam"], u0, u1, v - 0.07, v + 0.07, -0.2, 0.14)

	def at_u(m, du, fn):
		i0 = len(m.v)
		fn()
		for i in range(i0, len(m.v)):
			x, y, z = m.v[i]
			m.v[i] = (x + du, y, z)

	def brace(t, a, b, cuts):
		du, dv = b[0] - a[0], b[1] - a[1]
		member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), 0.45, -0.09, FB, cuts)

	def shell(m, half, sp, rise, z0, z1, thick, n):
		# a barrel of glass from z0 to z1 (one closed sweep along the arch)
		secs = []
		for k in range(n + 1):
			(xi, yi), (xo, yo) = ell(half, sp, rise, math.pi * k / n, -thick), ell(half, sp, rise, math.pi * k / n)
			secs.append([(xi, -z0, yi), (xo, -z0, yo), (xo, -z1, yo), (xi, -z1, yi)])
		G.sweep(m, secs)

	def arch_rib(m, half, sp, rise, z, w, g0, g1, n):
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (ell(half, sp, rise, math.pi * k / n, g) for g in (g0, g1))
			secs.append([(x0, -(z - w / 2), y0), (x1, -(z - w / 2), y1), (x1, -(z + w / 2), y1), (x0, -(z + w / 2), y0)])
		G.sweep(m, secs)

	def end_face(t, back):
		# a gable end: glass walls in the grid, the posts, the head beam and gold plates, the vault's end glass in its
		# rib, the raised ring with its grid and gold boss, the plinth blocks
		if back:
			arch_core(t["Wall"], 0, D_HALF, Y(D_SPRING), D_RISE, -hw + 0.1, hw - 0.1, Y(PL), Y(GL), -0.3, -0.1)
		else:
			arch_core(t["Wall"], 0, A_HALF, Y(A_SPRING), A_RISE, -hw + 0.1, hw - 0.1, Y(PL), Y(GL), -0.3, -0.1)
		gap = (D_HALF + D_RING) if back else A_HALF
		block_rows(t["Stone"], -hw - 0.45, hw + 0.45, Y(0), Y(PL), -0.05, 0.3, 1, 2.0, lambda v: gap, blk=pblock)
		inner = (D_HALF + D_RING) if back else (A_HALF + 0.6)
		for s in (-1, 1):
			pblock(t["Stone"], min(s * (hw - 0.8), s * (hw + 0.7)), max(s * (hw - 0.8), s * (hw + 0.7)), Y(0), Y(PL) + 0.1,
				-0.1, 0.5)
			post(t, s * hw, Y(0), Y(BT), 0.9)
			rivet(t, s * hw, Y((GL + BT) / 2))
			rivet(t, s * hw, Y(MID), FR - 0.02)
			a, b = sorted((s * inner, s * (hw - 0.45)))
			rails(t, a, b)
			glaze(t, a, b, Y(PL), Y(GL), max(2, round((b - a) / 1.1)), 4, True)
			lbox(t["Gold"], s * 4.2 - 0.6, s * 4.2 + 0.6, Y(5.6), Y(6.3), FM, FM + 0.1, 0.03)
		head(t, -hw - 0.5, hw + 0.5)
		if back:
			ring_band(t["Beam"], D_HALF, Y(D_SPRING), D_RISE, 0.0, D_RING, -0.35, FR)
			for s in (-1, 1):
				lbox(t["Beam"], min(s * D_HALF, s * (D_HALF + D_RING)), max(s * D_HALF, s * (D_HALF + D_RING)), Y(0),
					Y(D_SPRING), -0.35, FR, 0.04)
			dpts = [(-D_HALF, Y(0)), (D_HALF, Y(0))] + [ell(D_HALF, Y(D_SPRING), D_RISE, math.pi * k / 12) for k in range(13)]
			G.prism(t["Board"], dpts, -0.25, 0.0)
			lbox(t["Beam"], -0.05, 0.05, Y(0), Y(D_SPRING + D_RISE), -0.25, 0.1)
			for s in (-1, 1):
				ua, ub = sorted((s * 0.2, s * 1.45))
				pp = [(ua, Y(2.1)), (ub, Y(2.1))] + [ell((ub - ua) / 2, Y(3.2), 0.5, math.pi * k / 8) for k in range(9)]
				G.prism(t["Wall"], [(x + (ua + ub) / 2 if i > 1 else x, v) for i, (x, v) in enumerate(pp)], 0.0, 0.07)
				lbox(t["Gold"], s * 0.14 - 0.06, s * 0.14 + 0.06, Y(1.5), Y(2.2), 0.0, 0.22, 0.02)
			lbox(t["Gold"], -0.5, 0.5, Y(D_SPRING + D_RISE + 0.1), Y(D_SPRING + D_RISE + 0.6), FR, FR + 0.1, 0.03)
		else:
			ring_band(t["Beam"], A_HALF, Y(A_SPRING), A_RISE, 0.0, A_RING, -0.35, FM)
			for s in (-1, 1):
				lbox(t["Beam"], min(s * A_HALF, s * 3.8), max(s * A_HALF, s * 3.8), Y(PL), Y(A_SPRING), -0.35, P1, 0.08)
		pts = [ell(hw, spring, RISE, math.pi * k / 24) for k in range(25)]
		G.prism(t["Wall"], pts, -0.3, -0.1)
		ring_band(t["Beam"], hw, spring, RISE, 0.0, 0.5, -0.3, FM - 0.1)  # (the vault's end rib: main rank, its foot on the head beam; the raised ring over it stands 0.1 prouder)
		ring_band(t["Beam"], G_HALF, spring, G_RISE, 0.0, G_RING, -0.3, FM)
		# (the ring's grid runs INTO the ring, never stops short of it: the owner, 2026-11-23)
		for u in (-2.2, 0.0, 2.2):
			tv = spring + G_RISE * math.sqrt(1 - (max(0.0, abs(u) - 0.08) / G_HALF) ** 2) + 0.15
			lbox(t["Beam"], u - 0.08, u + 0.08, spring, tv, -0.2, FR)
		xr = G_HALF * math.sqrt(1 - (1.4 / G_RISE) ** 2) + 0.15
		lbox(t["Beam"], -xr, xr, spring + 1.4, spring + 1.55, -0.2, FR)
		G.ball(t["Gold"], (0, FM - 0.05, spring + G_RISE + G_RING / 2), 0.42)

	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	t = mk()
	end_face(t, False)
	front.put(body, t)
	t = mk()
	end_face(t, True)
	back.put(body, t)

	# THE SIDES (u = s * (z - ZC): the front is at -s * e): plinth blocks, the glass, the posts every 2.5, the end bays
	# braced, the middle two arched, the gold plate at the front end of the head beam
	for s, F in ((1, Face(-math.pi / 2, hw, -ZC)), (-1, Face(math.pi / 2, -hw, -ZC))):
		t = mk()
		block_rows(t["Stone"], -e, e, Y(0), Y(PL), -0.05, 0.3, 1, 2.0, blk=pblock)
		lbox(t["Wall"], -e + 0.05, e - 0.05, Y(PL), Y(GL), -0.3, -0.1)
		head(t, -e - 0.3, e + 0.3)
		rails(t, -e, e)
		for u in (-2.5, 0.0, 2.5):
			post(t, u, Y(PL), Y(GL), 0.5)
			rivet(t, u, Y((GL + BT) / 2))
			rivet(t, u, Y(MID), FR - 0.02)
		for ua, ub in ((-e + 0.25, -2.75), (2.75, e - 0.25)):
			uc = (ua + ub) / 2
			glaze(t, ua, ub, Y(PL), Y(GL), 2, 4, True)
			a1, a2, b = (ua, Y(3.9)), (ub, Y(3.9)), (uc, Y(GL))
			brace(t, a1, b, [cut_v(Y(GL), -1), cut_u(a1[0], 1), cut_u(b[0], -1)])
			brace(t, a2, b, [cut_v(Y(GL), -1), cut_u(a2[0], -1), cut_u(b[0], 1)])
		for uc in (-1.25, 1.25):
			def bay(uc=uc):
				ring_band(t["Beam"], 1.0, Y(4.4), 1.1, 0.0, 0.16, -0.2, 0.12)
				lbox(t["Beam"], -0.07, 0.07, Y(4.4), Y(5.5), -0.2, 0.1)
			glaze(t, uc - 1.0, uc + 1.0, Y(PL), Y(4.4), 2, 3, True)
			at_u(t["Beam"], uc, bay)
		fu = -s * e
		lbox(t["Gold"], fu + s * 0.4 - 0.55, fu + s * 0.4 + 0.55, Y(5.6), Y(6.3), FM, FM + 0.1, 0.03)
		F.put(body, t)

	# THE VAULT: a glass barrel from the front's end glass to the back's, seven ribs between, nine purlins over them
	# (a rivet where the crown's purlin crosses each rib)
	# (ranks, item 25 and the owner's note of 2026-11-23: the vault's ribs are the middle rank, 0.46 wide and 0.6 deep
	# (g -0.1 to 0.5), their feet on the head beams (x 8.9 to 9.5 on a beam 8.9 to 9.73); the purlins thin bars on the
	# ribs' backs, 0.14 round, so a rib reads three times a purlin; the end ribs, the rings, are the main rank in the end
	# faces. A rivet on the crown purlin over each rib, the running timber's middle)
	shell(body["Wall"], hw, spring, RISE, Z0 + 0.1, Z1 - 0.1, 0.12, 24)
	for k in range(-3, 4):
		arch_rib(body["Beam"], hw, spring, RISE, ZC + k * 1.25, 0.46, -0.1, 0.5, 24)
	for k in range(1, 10):
		x, y = ell(hw, spring, RISE, math.pi * k / 10, 0.5)
		roll(body["Beam"], (x, -(Z0 + 0.1), y), (x, -(Z1 - 0.1), y), 0.07, 6)
	for k in range(-3, 4):
		G.stud(body["Iron"], (0, -(ZC + k * 1.25), spring + RISE + 0.57), (0, 0, 1), RR)

	# THE CLERESTORY on the crown: lit glass between steel mullions along both sides, an arched glass end with its ring, the
	# glass barrel over it in two ribs and a ridge of gold, the gold finial
	for ang, ox in ((-math.pi / 2, C_HALF), (math.pi / 2, -C_HALF)):
		t = mk()
		ua, ub = cz0 - ZC, cz1 - ZC
		lbox(t["Wall"], ua, ub, Y(9.3), C_SPRING, -0.25, -0.05)
		lbox(t["Beam"], ua, ub, Y(9.2), Y(9.6), -0.1, FR)
		lbox(t["Beam"], ua, ub, C_SPRING - 0.2, C_SPRING + 0.2, -0.1, FR)
		for k in range(7):
			u = ua + 0.1 + k * (ub - ua - 0.2) / 6
			lbox(t["Beam"], u - 0.08, u + 0.08, Y(9.6), C_SPRING - 0.2, -0.1, P1 * 0.7)
		Face(ang, ox, -ZC).put(body, t)
	for zE, ang in ((cz0, 0.0), (cz1, math.pi)):
		t = mk()
		pts = [(-C_HALF, Y(9.2)), (C_HALF, Y(9.2))] + [ell(C_HALF, C_SPRING, C_RISE, math.pi * k / 16) for k in range(17)]
		G.prism(t["Wall"], pts, -0.25, 0.0)
		lbox(t["Beam"], -C_HALF - 0.2, C_HALF + 0.2, Y(9.2), Y(9.6), -0.25, FR)
		ring_band(t["Beam"], C_HALF, C_SPRING, C_RISE, 0.0, 0.3, -0.25, FR)
		for u in (-1.5, 0.0, 1.5):
			# (up INTO the ring's band, measured at the mullion's inner edge: the owner, 2026-11-23)
			tv = C_SPRING + C_RISE * math.sqrt(1 - (max(0.0, abs(u) - 0.08) / C_HALF) ** 2) + 0.12
			lbox(t["Beam"], u - 0.08, u + 0.08, Y(9.6), tv, -0.2, P1 * 0.7)
		Face(ang, 0, -zE).put(body, t)
	shell(body["Wall"], C_HALF, C_SPRING, C_RISE, cz0, cz1, 0.1, 16)
	for z in (cz0 + 0.17, ZC, cz1 - 0.17):
		arch_rib(body["Beam"], C_HALF, C_SPRING, C_RISE, z, 0.34, -0.08, 0.3, 16)
	roll(body["Gold"], (0, -(cz0 - 0.1), C_SPRING + C_RISE + 0.28), (0, -(cz1 + 0.1), C_SPRING + C_RISE + 0.28), 0.14)
	G.lat(body["Gold"], [(r, GF + h) for r, h in ((0.0, 11.15), (0.9, 11.15), (0.9, 11.35), (0.7, 11.55), (0.7, 11.75),
		(0.55, 12.0), (0.3, 12.35), (0.3, 12.8), (0.5, 13.05), (0.6, 13.4), (0.5, 13.75), (0.22, 14.0), (0.0, 14.05))],
		10, 0, -ZC)

	# THE COPPER PIPES (the owner, 2026-11-23: a pipe ends INTO a body through a collar, runs straight with square
	# elbows, on a saddle where it meets a roof; landmark-build item 24). They were two arcs ending in the curve of the
	# clerestory's glass roof and on the vault's glass. Now, each side (the sheet's pair, mirrored): a steel VENT BOX on
	# the clerestory's side wall over the rail gap, 1.4 wide, standing 0.73 out; the pipe (r 0.28) leaves the box's face
	# through a gold collar and runs level at 10.55 over the vault to x 6.4, an elbow (a gold ball), then plumb down
	# 1.3 onto a steel SADDLE on the middle rib's back, through a gold boot collar sunk into the saddle. Two rivets on the
	# box's face, at the pipe's height, 0.5 each side of its middle; a clamp mid-run. The saddle spans the rib (0.46
	# wide) and a little glass either side; the rib and purlins under it are the vault's.
	PR, PY, PX = 0.28, Y(10.55), 6.4
	ang = math.acos(PX / (hw + 0.5))
	ys = spring + (RISE + 0.5) * math.sin(ang)  # (the rib's back under the pipe's foot)
	for s in (-1, 1):
		xa, xb = sorted((s * (C_HALF - 0.35), s * (C_HALF + FM)))
		mbox(body["Beam"], xa, xb, Y(9.4), Y(11.1), ZC - 0.8, ZC + 0.8, 0.05)
		for dz in (-0.6, 0.6):
			G.stud(body["Iron"], (s * (C_HALF + FM - 0.01), -(ZC + dz), PY), (s, 0, 0), RR)
		roll(body["Copper"], (s * (C_HALF + 0.3), -ZC, PY), (s * PX, -ZC, PY), PR, 10)
		roll(body["Copper"], (s * PX, -ZC, PY), (s * PX, -ZC, ys + 0.1), PR, 10)
		G.ball(body["Gold"], (s * PX, -ZC, PY), PR * 1.35)
		roll(body["Gold"], (s * (C_HALF + FM - 0.15), -ZC, PY), (s * (C_HALF + FM + 0.15), -ZC, PY), PR * 1.6, 10)
		roll(body["Gold"], (s * (C_HALF + FM + 1.3), -ZC, PY), (s * (C_HALF + FM + 1.55), -ZC, PY), PR * 1.45, 10)
		mbox(body["Beam"], s * PX - 0.5, s * PX + 0.5, ys - 0.25, ys + 0.1, ZC - 0.5, ZC + 0.5, 0.04)
		roll(body["Gold"], (s * PX, -ZC, ys), (s * PX, -ZC, ys + 0.4), PR * 1.7, 10)


def garden5(body, mk, Z0, Z1):
	# era 5, the capital's PALM HOUSE (LOOKS[5] of Garden.luau), remodelled 2026-11-23 on views/garden_views_era5.webp
	# (the front's 640 px are the house's 20 studs: 32 px a stud; heights from each view's ground line, the lawn, y 0;
	# docs/areas/village-v2/garden-remodel.md, "Era 5"): a white marble house 20 wide and 10 deep on a plinth, ONE great
	# arch in the middle of its front (half 3.2, spring 3.9) in a moulded marble archivolt edged in gold, gold imposts on
	# pilasters; four free columns before the front carrying an entablature (5.6 to 6.95) that runs round the house; a
	# pediment over the middle (to 9.5) roofed in marble slabs 1.6 back to the hall's attic; the hall's attic (x +-5, to
	# 8.0) rising behind it over the wings' decks; arched windows in the wings, the sides and the back (ours, cut by
	# window_cut), the back's plank door shut in a marble surround. The sheet's depth (about 14) is INFERRED 10: the plot.
	# The domes (24, 25), the emblem (23), the lanterns, the ivy and every window are the module's.
	ZC = (Z0 + Z1) / 2
	HW, PL, CAP = 10.0, 0.6, 0.72  # half the front; the plinth's top; its cap's (the columns' and pilasters' foot)
	ENT, TOP, ATTIC = 5.6, 6.95, 8.0  # the entablature's foot and the cornice's top (the wings' decks); the hall's attic
	# the great arch (its archivolt's gold edge meets the entablature at 5.6; round 2: crown 5.05 to 5.3, nearer the
	# sheet's 5.56, the archivolt thinner)
	A_HALF, A_SPRING, A_RISE = 3.2, 4.0, 1.3
	AP, PE, PY = 9.5, 5.3, 7.3  # the pediment's apex; its eave's x and the slab's top there (on the cornice)
	pitch = (AP - PY) / PE
	th = 0.35
	drop = th * math.sqrt(1 + pitch * pitch)
	ZP = Z0 + 1.6  # the pediment's roof ends at the hall's attic (the side views' thin block at the front)
	CZ, COLS = Z0 - 0.85, (4.6, 9.3)  # the free columns' line and their x
	DW, DS = 1.0, 2.6  # half the back door's width, its spring (a round head to 3.6)
	JOINT = 1.15  # the marble's course lines (item 29: a smooth stone field reads as plaster)
	beam, gold = body["Beam"], body["Gold"]

	def joints(t, u0, u1, v0, v1, holes=()):
		# a line a hair proud every JOINT, broken where a window, the arch or the door stands
		v = v0 + JOINT
		while v < v1 - 0.3:
			cuts = sorted((a, b) for a, b, c, d in holes if c - 0.05 < v + 0.08 and v < d + 0.05) + [(u1, u1)]
			a = u0
			for ha, hb in cuts:
				if ha - a > 0.4:
					lbox(t["Stone"], a, ha, v, v + 0.08, -0.05, 0.04)
				a = max(a, hb)
			v += JOINT

	def plinth(t, u0, u1, deep=0.3):
		courses(t["Stone"], u0, u1, 0, PL, -0.05, deep, 1, 2.0, blk=pblock)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, PL, CAP, -0.05, deep + 0.08, 0.04)

	def pilaster(t, u, v1=ENT):
		cl_pilaster(t, u, CAP, v1, 0.8, 0.3, True)

	def entab(t, u0, u1, v=ENT, deep=0.0):
		cl_entablature(t, u0, u1, v, deep, 1.0, 0.0)

	def win(u, v, s):
		# where ours (Window_Palace, its frame 3.2 x 3.0 at scale 1) stands: the course lines stop round it
		return (u - 1.6 * s - 0.1, u + 1.6 * s + 0.1, v - 1.5 * s - 0.1, v + 1.5 * s + 0.1)

	# THE FRONT: marble round the great arch, the plinth deep enough to carry the columns, the impost pilasters and
	# their gold, the archivolt, the entablature brought out over the columns, the pediment's field and raking cornices
	t = mk()
	arch_core(t["Wall"], 0, A_HALF, A_SPRING, A_RISE, -HW, HW, 0, ENT)
	lbox(t["Wall"], -HW, HW, ENT, TOP, -T, 0)
	joints(t, -HW, HW, CAP, ENT, [(-3.9, 3.9, 0, ENT)] + [win(s * 6.95, 3.1, 1.0) for s in (-1, 1)])
	for s in (-1, 1):
		a, b = sorted((s * A_HALF, s * (HW + 0.3)))
		plinth(t, a, b, 1.75)
		cl_pilaster(t, s * 3.75, CAP, A_SPRING, 0.6, 0.25, True)
		a, b = sorted((s * (A_HALF - 0.15), s * (A_HALF + 0.75)))
		lbox(t["Gold"], a, b, A_SPRING - 0.05, A_SPRING + 0.22, -T - 0.2, 0.42, 0.03)
	ring_band(t["Beam"], A_HALF, A_SPRING, A_RISE, 0.0, 0.2, -T - 0.15, 0.25)
	ring_band(t["Gold"], A_HALF, A_SPRING, A_RISE, 0.2, 0.3, -T, 0.2)
	entab(t, -HW - 0.3, HW + 0.3, ENT, 1.2)
	ux = (AP - drop - TOP) / pitch
	G.prism(t["Wall"], [(-ux, TOP), (ux, TOP), (0, AP - drop)], -T, 0.0)
	for s in (-1, 1):
		# (the raking cornice flush under the slab, its foot on the entablature's cornice; a gold line under it)
		ua = (AP - drop - 0.45 - TOP) / pitch
		G.bar(t["Beam"], (s * ua, 0.95, TOP + 0.225), (0, 0.95, AP - drop - 0.225), 1.9, 0.45)
		ub = (AP - drop - 0.57 - TOP) / pitch
		G.bar(t["Gold"], (s * ub, 0.97, TOP + 0.06), (0, 0.97, AP - drop - 0.51), 1.94, 0.12)
	Face(0, 0, -Z0).put(body, t)
	for s in (-1, 1):
		for x in COLS:
			cl_column(beam, gold, s * x, CZ, CAP, ENT, 0.45, 12, 0.0)

	# THE SIDES (left +x u = z - ZC, right -x u = ZC - z): whole marble walls (ours cut through by window_cut: a big one
	# in the front bay, two small ones in the back bay), the plinth, pilasters at the corners and between the bays
	e = (Z1 - Z0) / 2
	for ang, ox, sg in ((-math.pi / 2, HW, 1), (math.pi / 2, -HW, -1)):
		t = mk()
		lbox(t["Wall"], -e, e, 0, TOP, -T, 0)
		wins = [(sg * (Z0 + 2.7 - ZC), 3.1, 0.95), (sg * (Z0 + 6.3 - ZC), 2.4, 0.42), (sg * (Z0 + 8.1 - ZC), 2.4, 0.42)]
		joints(t, -e, e, CAP, ENT, [win(*w) for w in wins])
		plinth(t, -e - 0.3, e + 0.3)
		for z in (Z0 + 0.45, Z0 + 4.9, Z1 - 0.45):
			pilaster(t, sg * (z - ZC))
		entab(t, -e - 0.3, e + 0.3)
		Face(ang, ox, -ZC).put(body, t)

	# THE BACK: the wings' walls to the cornice, the hall's middle up to its attic under its own entablature; the door's
	# plank leaves shut under a round head in a moulded marble surround, a gold keystone and rings
	t = mk()
	lbox(t["Wall"], -HW, HW, 0, TOP, -T, 0)
	lbox(t["Wall"], -5.0, 5.0, TOP, ATTIC, -T, 0)
	holes = [win(s * 7.05, 3.1, 1.0) for s in (-1, 1)] + [win(u, 5.1, 0.42) for u in (-1.7, 0.0, 1.7)]
	joints(t, -HW, HW, CAP, 6.65, holes + [(-DW - 0.6, DW + 0.6, 0, DS + DW + 0.9)])
	plinth(t, -HW - 0.3, -DW - 0.6)
	plinth(t, DW + 0.6, HW + 0.3)
	for s in (-1, 1):
		for u in (4.6, 9.55):
			pilaster(t, s * u)
	entab(t, -HW - 0.3, -5.0)
	entab(t, 5.0, HW + 0.3)
	entab(t, -5.2, 5.2, 6.65)
	for i in range(6):
		ua, ub = -DW + i * DW / 3, -DW + (i + 1) * DW / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = DS + math.sqrt(max(0.0, DW * DW - u_in * u_in))
		lbox(t["Shutters"], ua + 0.02, ub - 0.02, 0.25, top_v, 0.0, 0.1 + (0.04 if i % 2 else 0.0))
	for s in (-1, 1):
		a, b = sorted((s * DW, s * (DW + 0.4)))
		lbox(t["Beam"], a, b, 0.25, DS, -0.02, 0.3, 0.03)
		ring(t["Gold"], (s * 0.3, 0.16, 1.6), 0.18, 0.04)
	ring_band(t["Beam"], DW, DS, DW, 0.0, 0.4, -0.02, 0.3, n=16)
	G.prism(t["Gold"], [(-0.22, DS + DW + 0.05), (0.22, DS + DW + 0.05), (0.32, DS + DW + 0.55),
		(-0.32, DS + DW + 0.55)], -0.02, 0.38)
	Face(math.pi, 0, -Z1).put(body, t)

	# THE HALL'S ATTIC over the wings' decks, from the pediment's roof to the back: a marble band, a cornice with a gold
	# edge and a gold line under it (the sheet's band at 8.0); the pediment's back gable over the attic's deck
	def attic(t, u0, u1):
		lbox(t["Wall"], u0, u1, TOP, ATTIC, -T, 0)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, TOP, TOP + 0.18, -0.05, 0.15)
		lbox(t["Gold"], u0, u1, ATTIC - 0.55, ATTIC - 0.45, -0.05, 0.08)
		lbox(t["Beam"], u0 - 0.1, u1 + 0.1, ATTIC - 0.38, ATTIC - 0.06, -0.05, 0.35, 0.03)
		lbox(t["Gold"], u0 - 0.1, u1 + 0.1, ATTIC - 0.06, ATTIC + 0.02, -0.05, 0.28)

	ea, za = (Z1 - ZP) / 2, (Z1 + ZP) / 2
	for ang, ox in ((-math.pi / 2, 5.0), (math.pi / 2, -5.0)):
		t = mk()
		attic(t, -ea, ea)
		Face(ang, ox, -za).put(body, t)
	t = mk()
	attic(t, -5.0, 5.0)
	Face(0, 0, -ZP).put(body, t)
	t = mk()
	u8 = (AP - drop - ATTIC) / pitch
	G.prism(t["Wall"], [(-u8, ATTIC), (u8, ATTIC), (0, AP - drop)], -T, 0.0)
	Face(math.pi, 0, -ZP).put(body, t)

	# THE PEDIMENT'S ROOF: two marble slabs from the front's overhang back to the attic, a gold fascia on their front
	# ends, a gold roll on the ridge, a gold ball at the apex
	for s in (-1, 1):
		G.prism(beam, [(0, AP), (s * PE, PY), (s * PE, PY - drop), (0, AP - drop)], -ZP, -(Z0 - 1.95))
		G.bar(gold, (s * PE, -(Z0 - 1.98), PY - drop / 2), (0, -(Z0 - 1.98), AP - drop / 2), 0.07, drop + 0.08)
	roll(gold, (0, -(Z0 - 2.0), AP + 0.08), (0, -ZP, AP + 0.08), 0.16)
	G.ball(gold, (0, -(Z0 - 1.8), AP + 0.4), 0.3, 8, 5)

	# THE DECKS: the wings' (and the ceiling under the pediment) at the cornice's top, the hall's at the attic's (the
	# domes, 24 and 25, stand on them)
	mbox(beam, -HW, HW, TOP - 0.3, TOP, Z0, Z1)
	mbox(beam, -5.0, 5.0, ATTIC - 0.3, ATTIC, ZP, Z1)


def garden_set(era):
	# every model of one era: the body, and the pieces a level switches (era 1's open truss, closed gable and
	# lean-to; era 3's roof on the ground storey, or its jettied upper storey under that roof)
	if era in GARDEN:
		return GARDEN[era]
	hw, wall_h, rise = G_LOOK[era]
	Z0, Z1 = G_Z0, G_Z1
	ZC, top, e = (Z0 + Z1) / 2, GF + wall_h, (Z1 - Z0) / 2

	paint = G_PAINT[era]
	alias, first = {}, {}
	for k in G_FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in G_FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in G_FIELDS}

	parts = {k: mk() for k in G_NAMES}
	body = parts["body"]
	beam, board = body["Beam"], body["Board"]
	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	sides = ((1, Face(-math.pi / 2, hw, -ZC)), (-1, Face(math.pi / 2, -hw, -ZC)))  # (a side's u is s * (z - ZC))

	def door(t, w, h, frame="Beam"):
		plank_door(t, w, h, GF, frame)

	if era == 1:
		# A POTTING SHED, measured on garden_views_era1.webp with a pixel grid (0.0231 stud a pixel: the walls' 467 px
		# are hw * 2; docs/areas/village-v2/garden-remodel.md): heavy posts on tall stone pads, a tie beam on knee
		# braces over the open front, a plank half wall with a walk-in gap, plaster over planks on the sides and the
		# back, the back's plank door, gables of studs and struts round a window, and four tiers of straw like a
		# beehive: the lower two stop at the gables' rafters, the upper two close round the crown.
		# The frame is the Granary's (the owner, 2026-11-19: "mỗi góc tường chỉ có chung 1 cột thôi", "đinh tán phải đóng
		# ở vị trí giao nhau giữa các thanh gỗ", "đinh gắn ở vị trí giao nhau ở giữa chứ không phải ở chỗ 2 thanh chạm vào
		# nhau", one where several meet, dark iron as the Granary's): ONE post a corner, which both walls' timbers run
		# into, every timber's face flush at G1F out of its wall. A joint has a timber that runs on (a post, a beam, a
		# rail) and one that stops on it; its rivet sits on the middle line of the one that runs on, straight across from
		# where the other's middle line meets it (where two cross square, simply where their middle lines cross); two
		# joints at one place share one rivet
		stone = body["Stone"]
		pad, tie, hz = GF + 0.97, top - 0.75, (Z1 - Z0) / 2
		RU, RK, V9 = 3.15, 1.085, 9.25  # the rafters' inner edge on the tie beam, its run a stud up; the straw over 9.25
		# the timbers' faces by rank (the owner, 2026-11-19: "trông nó quá phẳng"; RANK_FACE, landmark-build item 25): G1F
		# is the posts' (the corner posts stand as they were), the main timbers' (tie beam, plates, sills, rafters) 0.32
		# are the proudest, then rails, the braces and struts the deepest
		G1F, PIN, POUT, PDEEP = 0.2, 4.3, 5.6, 1.1  # the posts' face; a corner post's inner and outer x, its depth in
		FM = G1F / RANK_FACE["post"]
		FR, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["brace"]
		SU, PC, TM = hz - PDEEP, (PIN + POUT) / 2, (tie + top) / 2  # the side walls' ends; a post's and the tie's middle
		SP, SQ = (1.61, top - 0.23), (2.89, 7.3)  # a gable strut's axis, from the tie beam up to a rafter
		SK = (SQ[1] - SP[1]) / (SQ[0] - SP[0])

		def rafter_in(v):
			return RU - (v - top) * RK

		def zr(zf, d, n0, n1):
			# depths n0..n1 in from an end wall's face (zf, d 1 the front, -1 the back) as the module's z
			return zf + d * n0, zf + d * n1

		def g1_nail(t, u, v):
			# a joint's rivet at (u, v), its foot just in the flush faces. Its head is the Granary's era-1 small one at
			# the Garden's bigger scale (0.14 there at 2.2, here 2.6: 0.12; the owner, 2026-11-19: "có chung kiểu đinh
			# tán" with the Granary). Only the gables carry rivets: the walls under the tie beam have none (his marks:
			# "nhà vườn đang gắn quá nhiều đinh", "những đinh ở vị trí này có thể bỏ đi", every one on the posts, the
			# half wall and the tie beam's ends)
			rivet(t, u, v, FM - 0.01, 0.12, "Iron")  # (every head stands on a main timber's face: the tie beam or a rafter)

		def g1_brace(t, a, b, w, cuts):
			# a brace from a to b (u, v: where its middle line meets the timbers it stops on), its ends cut on them
			du, dv = b[0] - a[0], b[1] - a[1]
			member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, -0.25, FB, cuts)

		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				# each corner: one post on its stone pad
				mbox(stone, s * (PIN - 0.15), s * (POUT + 0.15), GF, pad, *zr(zf, d, -G1F - 0.15, PDEEP + 0.15), 0.08)
				mbox(beam, s * PIN, s * POUT, pad, top, *zr(zf, d, -G1F, PDEEP), 0.06)
			# (the side's plate, under the straw: a main timber, proud of the corner posts' face)
			mbox(beam, s * (hw - 0.6), s * (POUT + FM - G1F), tie, top, Z0 + PDEEP, Z1 - PDEEP)
		for zf, d in ((Z0, 1), (Z1, -1)):
			mbox(beam, -PIN, PIN, tie, top, *zr(zf, d, -FM, 0.55), 0.06)  # (the tie beam, between the posts)

		def g1_gable(t, closed):
			# a gable on the tie beam: rafters seated on it, studs beside the window and struts in the corners cut to
			# the rafters' undersides, all running up into the third tier's straw (the sheet hides the apex there). Its
			# rivets, the six the owner kept: in the tie beam's middle under each stud, and in each rafter where the
			# stud's and the strut's middle lines cross the rafter's (they meet it nearly square)
			bm = t["Beam"]
			if closed:
				u9 = rafter_in(V9) + 0.3
				G.prism(t["Wall"], [(-RU - 0.3, top), (RU + 0.3, top), (u9, V9), (-u9, V9)], -T, 0)
				# (the window is the game's Window_Square, 6.9 to 8.54 with its own sill; the king post stands on its head)
				member(bm, (0, 8.2), (0, 9.6), 0.3, -0.06, G1F, (cut_v(8.54, 1), cut_v(V9, -1)))
			# (a closed gable's timbers stand on its plaster, backs in it; an open truss stands free, so its members step on
			# both faces round the rafters' middle: the rafters -0.12 to FM, the posts and the braces centred on it)
			cn = (FM - 0.12) / 2
			a0, a1, a2 = (-0.1, -0.06, -0.06) if closed else (-0.12, 2 * cn - G1F, 2 * cn - FB)
			rm = RU + 0.3 # (a rafter's middle line at the tie beam's top; it runs in RK a stud up)
			hu = (top + rm / RK - SP[1] + SK * SP[0]) / (SK + 1 / RK)  # (the strut's middle line on the rafter's)
			for s in (-1, 1):
				inner = cut_line((s * RU, top), -s / RK, -1)
				member(bm, (s * (RU + 0.3 + 0.4 * RK), top - 0.4), (s * (rafter_in(9.6) + 0.3), 9.6), 0.4, a0, FM,
					(cut_v(top, 1), cut_v(V9, -1)))
				member(bm, (s * 1.165, top - 0.3), (s * 1.165, 9.0), 0.3, a1, G1F, (cut_v(top, 1), inner))
				member(bm, (s * SP[0], SP[1]), (s * SQ[0], SQ[1]), 0.22, a2, FB, (cut_v(top, 1), inner))
				for u, v in ((1.165, TM), (1.165, top + (rm - 1.165) / RK), (hu, top + (rm - hu) / RK)):
					g1_nail(t, s * u, v)

		# the front: knee braces into the posts and the beam, a plank half wall each side of the walk-in gap
		t = mk()
		for s in (-1, 1):
			g1_brace(t, (s * PIN, 4.64), (s * (PIN - 1.1), tie), 0.3, (cut_u(s * PIN, -s), cut_v(tie, -1)))
			u0, u1 = sorted((s * 1.85, s * (PIN - 0.15)))
			lbox(t["Beam"], u0, u1, GF, GF + 0.35, -0.62, FM, 0.04)  # (the sill, to the post's pad: a main timber)
			u0, u1 = sorted((s * 1.85, s * PIN))
			planks(t["Lower"], u0, u1, GF + 0.35, 2.05)
			lbox(t["Beam"], u0, u1, 2.05, 2.42, -0.62, FR, 0.05)
			# (the sheet's half wall runs on across; the game's door stays open, a post each side of the gap)
			lbox(t["Beam"], s * 1.5, s * 1.85, GF, 2.6, -0.62, G1F, 0.05)
		front.put(body, t)
		# the sides: planks to the sill, plaster to the plate, a head rail under the straw, braces from the corners
		# where the rail meets the post
		for s, F in sides:
			t = mk()
			lbox(t["Beam"], -SU + 0.15, SU - 0.15, GF, 0.66, -0.62, FM, 0.04)  # (the sill, between the posts' pads)
			planks(t["Lower"], -SU, SU, 0.66, 2.26)
			lbox(t["Beam"], -SU, SU, 2.26, 2.61, -0.66, FR, 0.05)
			wall(t["Wall"], -SU, SU, 2.61, top)
			lbox(t["Beam"], -SU, SU, 4.98, 5.33, -0.06, FR, 0.05)
			for d in (1, -1):
				u = -d * SU
				g1_brace(t, (u, 2.61), (u + d * 2.2, 4.98), 0.3, (cut_u(u, d), cut_v(2.61, 1), cut_v(4.98, -1)))
			F.put(body, t)
		# the back: planks and plaster either side of the shut plank door, great braces, the closed gable
		t = mk()
		for s in (-1, 1):
			u0, u1 = sorted((s * 1.88, s * (PIN - 0.15)))
			lbox(t["Beam"], u0, u1, GF, GF + 0.35, -0.62, FM, 0.04)
			u0, u1 = sorted((s * 1.88, s * PIN))
			planks(t["Lower"], u0, u1, GF + 0.35, 2.26)
			lbox(t["Beam"], u0, u1, 2.26, 2.63, -0.66, FR, 0.05)
			g1_brace(t, (s * PIN, 3.41), (s * (PIN - 1.65), tie), 0.3, (cut_u(s * PIN, -s), cut_v(tie, -1)))
			lbox(t["Beam"], s * 1.26, s * 1.88, GF, 4.78, -0.62, G1F, 0.05)  # (the door's post)
		wall(t["Wall"], -PIN, PIN, 2.63, tie, [(-1.88, 1.88, 2.63, 5.35)])
		lbox(t["Beam"], -2.08, 2.08, 4.78, 5.35, -0.62, FR, 0.05)  # (the door's head, on its posts)
		lbox(t["Lower"], -1.26, 1.26, GF, 4.78, -0.3, -0.02)
		for i in range(5):
			lbox(t["Lower"], -1.26 + i * 0.504 + 0.02, -1.26 + (i + 1) * 0.504 - 0.02, GF, 4.76, -0.1, 0.06 if i % 2 else 0.02)
		for v0, v1 in ((1.1, 1.56), (3.63, 4.13)):
			lbox(t["Board"], -1.2, 1.2, v0, v1, 0.0, 0.16, 0.03)
		ring(t["Iron"], (-0.74, 0.1, 2.54), 0.28, 0.06)
		g1_gable(t, True)
		back.put(body, t)

		def gable_cut(y):
			# the straw stops over the rafters' outer edge, plumb under their feet (the rivets on their middle lines
			# show)
			return max(0.0, rafter_in(max(y, top)) + 0.55)

		# (each tier's face fitted to the sheet's outline on a stud grid, front and side: it swells, then turns in under
		# the next one, whose fringe stands 0.2 to 0.4 proud of it; the third stands a little further out at the
		# gables than drawn, over the rafters' tops)
		roof = body["Roof"]
		straw_tier(roof, ZC, 5.25, 7.95, (6.45, 4.05), (hz + 1.05, hz + 0.1), 3.5, cut=gable_cut)
		straw_tier(roof, ZC, 7.55, 9.43, (5.06, 3.14), (hz + 0.51, hz - 0.29), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, 9.03, 10.81, (3.69, 1.47), (hz + 0.1, hz - 1.33), 1.64)
		straw_tier(roof, ZC, 10.41, 11.6, (2.45, 1.79), (hz - 0.84, hz - 1.48), 3.5, crown=11.78)
		# the open truss of the first levels, then the plaster gable that closes it (its window is the game's)
		# (the open truss: the king post stands on the tie beam, no collar to crowd the studs' joints)
		t = mk()
		g1_gable(t, False)
		cn = (FM - 0.12) / 2  # (the free truss's middle, as g1_gable's)
		member(t["Beam"], (0, top - 0.3), (0, 9.6), 0.3, 2 * cn - G1F, G1F, (cut_v(top, 1), cut_v(V9, -1)))
		g1_nail(t, 0, TM)  # (the king post in the tie beam)
		front.put(parts["truss"], t)
		t = mk()
		g1_gable(t, True)
		front.put(parts["gable"], t)
		# the lean-to along the right wall (the game's level 3), its head tucked under the first tier's fringe and over
		# the wall's window (its frame's top is 4.94, half a stud out): two posts and the plate on them, flush on the
		# open side (no rivets: it is wall, not gable)
		ln = parts["lean"]
		straw_lean(ln["Roof"], -hw - 4.25, GF + 3.55, -hw + 0.05, GF + 5.5, Z0 + 0.6, Z1)
		for z in (Z0 + 1, Z1 - 0.4):
			mbox(ln["Beam"], -hw - 3.89, -hw - 3.31, GF, GF + 3.15, z - 0.22, z + 0.22, 0.05)  # (posts)
		# (the plate on them, a main timber: proud of the posts' open face by FM - G1F)
		mbox(ln["Beam"], -hw - 3.89 - (FM - G1F), -hw - 3.31, GF + 3.15, GF + 3.6, Z0 + 0.7, Z1 - 0.1, 0.05)
	elif era == 2:
		# A COTTAGE, measured on garden_views_era2.webp with a pixel grid (0.026 stud a pixel: the front's 500 px are
		# hw * 2; docs/areas/village-v2/garden-remodel.md, "Era 2"): teal posts on pads and cream plaster, one wide flat
		# arch open in the front, a plank door between two windows at the back, and a front gable of red tiles whose
		# eaves kick out over the side walls (0.85 to the kink, 0.42 beyond it), the verges flaring at their foot; the
		# dormer on the left slope (the game's 7) and the glass cold frame along the right wall
		# Remodelled 2026-11-19 to the era-2 standard of the Granary and the Kitchen: the roof is `tile_roof` /
		# `verge_tiles` / `ridge_rolls` (TILE), the timbers stand by rank (item 25: plates, ties, sills, the arch ring and
		# the gables' rafters FM the proudest, rails, posts, braces the deepest), rivets are dark iron and only in the
		# gables' framing (item 24), and every gable has a main rafter FLUSH under the slab from the apex to the eave's
		# end (the owner, 2026-11-19; the Kitchen's way), each stud, post and brace cut on its underside.
		roof = body["Roof"]
		RID, KX, KP, LP, XE, TH, RW = 12.3, 4.4, 0.94, 0.42, 7.35, 0.4, 0.42
		FM = 0.40  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		KY = RID - KP * KX  # the kink's top
		EY = KY - LP * (XE - KX)  # the eave's
		A, B = RID - TH * math.hypot(1, KP), KY - TH * math.hypot(1, LP)  # the slab's underside at the ridge, the kink
		DA, DB = RW * math.hypot(1, KP), RW * math.hypot(1, LP)  # a rafter's depth, plumb, on each pitch
		UJ = (A - B - LP * KX) / (KP - LP)  # where the two undersides meet
		UB = (A - DA - B + DB - LP * KX) / (KP - LP)  # and the two rafters' lower edges
		PAD, AW, SPR, AR = GF + 0.75, 3.64, GF + 4.45, 1.4  # the pads' top; the arch's half width, spring and rise

		def low(u):
			# the lower pitch's underside at |u|
			return B - LP * (abs(u) - KX)

		def flare(x):
			# how far a verge stands out of its gable: 0.15 at the ridge, 0.9 at the eave (the side views' trapezoid)
			return 0.15 + 0.75 * min(1.0, abs(x) / XE)

		# the roof: two pitches a side (the lower one runs on under the upper's first course), a ridge roll between
		# two end blocks
		sl_u, sl_l = math.hypot(1, KP), math.hypot(1, LP)
		for s in (-1, 1):
			for eave, tip in (((s * XE, EY), (s * (KX - 0.3), KY + LP * 0.3)), ((s * KX, KY), (0, RID))):
				tile_roof(roof, "z", eave, tip, Z0 - 1.0, Z1 + 1.0, TH, cut=lambda x: Z1 + flare(x),
					cut0=lambda x: Z0 - flare(x))
			for sz in (-1, 1):
				zf = lambda x, sz=sz: (Z0 - flare(x) + 0.3) if sz < 0 else (Z1 + flare(x) - 0.3)
				verge_tiles(roof, (s * (XE + 0.05), EY, zf(XE)), (s * KX, KY, zf(KX)),
					off=(s * LP * 0.3 / sl_l, 0.3 / sl_l, 0))
				verge_tiles(roof, (s * KX, KY, zf(KX)), (0, RID, zf(0)), off=(s * KP * 0.3 / sl_u, 0.3 / sl_u, 0))
		ridge_rolls(roof, (0, RID + 0.2, Z0 - 0.4), (0, RID + 0.2, Z1 + 0.4))
		for za, zb in ((Z0 - 0.35, Z0 + 0.8), (Z1 - 0.8, Z1 + 0.35)):
			mbox(roof, -0.9, 0.9, RID - 0.2, RID + 1.0, za, zb, 0.08)
		# the corners: a post on its pad, proud of both walls
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				mbox(beam, s * 5.55, s * 6.9, GF, PAD, zf - d * 0.4, zf + d * 1.0, 0.06)
				mbox(beam, s * 5.7, s * 6.75, PAD, top - 0.5, zf - d * FP, zf + d * 0.85, 0.05)

		def gable(t, front):
			# the plaster under the roof, a rafter a pitch along its underside, a king post; the front's studs, tie beam
			# over the arch and the window's head rail (the window is the game's Window_Square), the back's collar
			bm, wl = t["Beam"], t["Wall"]
			yj = A - KP * UJ
			plate(wl, [(-UJ, top), (UJ, top), (UJ, yj), (0, A), (-UJ, yj)], -T, 0)
			ue = XE - 0.05  # (the rafters run to the eave's end)
			for s in (-1, 1):
				plate(wl, [(s * UJ, top), (s * hw, top), (s * hw, low(hw)), (s * UJ, yj)], -T, 0)
				plate(bm, [(0, A), (s * UJ, yj), (s * UB, A - DA - KP * UB), (0, A - DA)], -0.06, FM)
				plate(bm, [(s * UJ, yj), (s * ue, low(ue)), (s * ue, low(ue) - DB), (s * UB, A - DA - KP * UB)], -0.06, FM)
			under = (cut_line((0, A - DA), -KP, -1), cut_line((0, A - DA), KP, -1))
			rm = lambda u: A - DA / 2 - KP * abs(u)  # (the rafter's middle line: the rivets' height)
			bolt = lambda u, v, n: rivet(t, u, v, n - 0.01, 0.12, "Iron")
			bolt(0, rm(0), FM)  # (the apex)
			if front:
				# the tie beam over the wall plate, its top flush on the rafters' lower edges
				tb0, tb1 = top - 0.05, A - DA - KP * UB
				ex = 5.0
				ey = low(ex) - DB
				plate(bm, [(-ex, tb0), (ex, tb0), (ex, ey), (UB, tb1), (-UB, tb1), (-ex, ey)], -0.06, FM)
				member(bm, (-2, 9.975), (2, 9.975), 0.35, -0.06, FR, (cut_u(-1.85, 1), cut_u(1.85, -1)))
				member(bm, (0, 9.9), (0, 11.5), 0.5, -0.06, FP, (cut_v(10.15, 1),) + under)
				bolt(0, 10.1, FR)  # (the king post's foot on the head rail)
				for s in (-1, 1):
					member(bm, (s * 2.09, 6.0), (s * 2.09, 10.5), 0.48, -0.06, FP, (cut_v(tb1, 1),) + under)
					bolt(s * 2.09, rm(2.09), FM)  # (the stud's head on the rafter)
					bolt(s * 2.09, (tb0 + tb1) / 2, FM)  # (its foot on the tie beam)
			else:
				member(bm, (-2, 8.33), (2, 8.33), 0.46, -0.06, FR, (cut_u(-1.85, 1), cut_u(1.85, -1)))
				member(bm, (0, top - 0.3), (0, 11.5), 0.56, -0.06, FP, (cut_v(top, 1),) + under)
				bolt(0, 8.33, FR)  # (the king post's foot on the collar)
				for s in (-1, 1):
					bolt(s * 2.15, rm(2.15), FM)  # (the stud's head on the rafter)

		# the front: the arch's posts on pads, its ring with three gold studs, the plate from post to corner
		t = mk()
		bm = t["Beam"]
		arch_wall(t["Wall"], AW, hw, SPR, AR, GF, top)
		ring_band(bm, AW, SPR, AR, -0.05, 0.6, -0.1, FM)
		for s in (-1, 1):
			lbox(bm, s * (AW - 0.09), s * (AW + 0.96), GF, PAD, -0.14, FM, 0.05)  # (the pad: a sill, a main timber)
			lbox(bm, s * AW, s * (AW + 0.73), PAD, top - 0.5, -0.1, FP, 0.04)
			lbox(bm, s * AW, s * (hw + 0.25), top - 0.5, top, -0.1, FM, 0.04)
		lbox(bm, -0.35, 0.35, 5.95, 6.6, FM - 0.02, FM + 0.1, 0.03)  # (the keystone)
		gable(t, True)
		front.put(body, t)
		# the sides: a sill, a rail and the plate between the corner posts, two posts, braces from the corners
		for s, F in sides:
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -e, e, GF, top)
			ua, ub = -(e - 0.85), e - 0.85
			lbox(bm, ua, ub, GF, 0.8, -0.08, FM, 0.04)
			lbox(bm, ua, ub, 4.15, 4.6, -0.08, FR, 0.04)
			lbox(bm, -e - 0.25, e + 0.25, top - 0.5, top, -0.1, FM, 0.04)
			for u in (-1.67, 1.67):
				lbox(bm, u - 0.37, u + 0.37, 0.8, 4.15, -0.08, FP, 0.04)
				lbox(bm, u - 0.37, u + 0.37, 4.6, top - 0.5, -0.08, FP, 0.04)
			for d, u in ((1, ua), (-1, ub)):
				tbrace(t, (u, 4.6), (u + d * 1.7, top - 0.5), 0.4, -0.08, FB,
					(cut_u(u, d), cut_v(4.6, 1), cut_v(top - 0.5, -1)), 0.5, "Shutters", False)
			F.put(body, t)
		# the back: studs from the sill to the rafters beside the door, its posts and head, the rail, braces; the plank
		# door with a lit window of four panes and a gold knob (the two windows are the game's)
		t = mk()
		bm, bd = t["Beam"], t["Board"]
		wall(t["Wall"], -hw, hw, GF, top)
		lbox(bm, -(hw - 0.8), hw - 0.8, 4.15, 4.6, -0.08, FR, 0.04)
		lbox(bm, -(hw + 0.25), hw + 0.25, top - 0.5, top, -0.1, FM, 0.04)
		lbox(bm, -1.85, 1.85, 3.42, 3.8, -0.08, FR, 0.04)
		for s in (-1, 1):
			lbox(bm, s * (hw - 0.8), s * 1.4, GF, 0.8, -0.08, FM, 0.04)
			lbox(bm, s * 0.85, s * 1.4, GF, 3.42, -0.08, FP, 0.04)
			member(bm, (s * 2.15, 0.6), (s * 2.15, 10.5), 0.6, -0.08, FP,
				(cut_v(0.8, 1), cut_line((0, A - DA), -s * KP, -1)))
			tbrace(t, (s * (hw - 0.8), 4.6), (s * (hw - 2.8), top - 0.5), 0.42, -0.08, FB,
				(cut_u(s * (hw - 0.8), -s), cut_v(4.6, 1), cut_v(top - 0.5, -1)), 0.5, "Shutters", False)
		lbox(bd, -0.85, 0.85, GF, 3.26, -0.1, 0.02)
		for i in range(4):
			lbox(bd, -0.85 + i * 0.425 + 0.02, -0.85 + (i + 1) * 0.425 - 0.02, GF + 0.04, 3.22, 0.0, 0.08)
		lbox(bd, -0.78, 0.78, 0.7, 0.95, 0.06, 0.14, 0.03)
		lbox(t["Glass"], -0.45, 0.45, 2.2, 3.0, 0.06, 0.1)
		for u0, u1, v0, v1 in ((-0.55, 0.55, 2.1, 2.2), (-0.55, 0.55, 3.0, 3.1), (-0.55, -0.45, 2.1, 3.1), (0.45, 0.55, 2.1, 3.1),
			(-0.04, 0.04, 2.2, 3.0), (-0.45, 0.45, 2.56, 2.64)):
			lbox(bd, u0, u1, v0, v1, 0.06, 0.16, 0.02)
		lbox(t["Gold"], -0.64, -0.46, 1.62, 1.8, 0.06, 0.2, 0.04)  # (the knob)
		gable(t, False)
		back.put(body, t)
		# the cold frame along the right wall (-x), its front a little before the house's: boards to 1.05, glass walls in
		# a frame of the door's wood, a glass roof falling from a ledger on the wall to its outer rail (its glass is the
		# game's)
		cx0, cx1, cz0, cz1 = -hw, -hw - 2.6, Z0 - 0.2, ZC + 0.85
		k = 10
		for i in range(k):
			za, zb = cz0 + i * (cz1 - cz0) / k, cz0 + (i + 1) * (cz1 - cz0) / k
			mbox(board, cx1 - (0.05 if i % 2 else 0.0), cx1 + 0.14, GF, 1.05, za + 0.02, zb - 0.02)
		for zq, d in ((cz0, 1), (cz1, -1)):
			for i in range(4):
				xa, xb = cx1 + i * 0.65, cx1 + (i + 1) * 0.65
				mbox(board, xa + 0.02, xb - 0.02, GF, 1.05, zq - d * (0.05 if i % 2 else 0.0), zq + d * 0.14)
			zp = zq + d * 0.1
			mbox(board, cx1 - 0.02, cx1 + 0.2, GF, 2.97, zp - 0.1, zp + 0.1, 0.03)
			mbox(board, cx0 - 0.2, cx0, GF, 4.85, zp - 0.1, zp + 0.1, 0.03)
			mbar(board, (cx1 + 0.05, 2.9, zp), (cx0 - 0.05, 4.85, zp), 0.2, 0.2)
			mbox(board, cx1, cx0, 1.0, 1.22, zq - 0.06, zq + d * 0.2, 0.03)
		mbox(board, cx1 - 0.06, cx1 + 0.22, 1.0, 1.22, cz0 - 0.04, cz1 + 0.04, 0.03)
		mbox(board, cx1 - 0.06, cx1 + 0.22, 2.75, 2.97, cz0 - 0.04, cz1 + 0.04, 0.03)
		mbox(board, cx0 - 0.25, cx0 + 0.02, 4.75, 5.0, cz0, cz1, 0.03)
		for j in (1, 2):
			zq = cz0 + j * (cz1 - cz0) / 3
			mbox(board, cx1 - 0.02, cx1 + 0.14, 1.2, 2.8, zq - 0.07, zq + 0.07)
			mbar(board, (cx1 + 0.1, 2.99, zq), (cx0 - 0.05, 4.92, zq), 0.14, 0.14)
		mbar(board, (cx1 + 1.3, 4.0, cz0), (cx1 + 1.3, 4.0, cz1), 0.14, 0.14)
		# the dormer (the game's 7) on the left slope, a little before the middle: teal from its sill on the roof to a
		# gable over the window (the game's), going back into the roof; a little tiled roof with a cap on its front
		dr, DZ, DX, DE, DT = parts["dormer"], ZC - 2.06, 4.72, 9.35, 10.44
		DHW, DTH, DRD = 0.95, 0.25, 0.3  # the face's half width, the slab's thickness, a rafter's depth (plumb: * slant)
		dpch = (DT - DE) / 1.45
		dsl = math.hypot(1, dpch)
		d_under = DT - DTH * dsl  # the slab's underside over the ridge
		d_rd = DRD * dsl

		def d_edge(u):
			# the rafters' lower edge at |u| (the plaster's top)
			return d_under - d_rd - dpch * abs(u)

		def valley(y):
			# where the dormer's roof at the height y meets the main roof's upper plane
			return (RID - y) / KP

		t = mk()
		HD = 8.75
		G.prism(t["Beam"], [(-DHW, 7.4), (DHW, 7.4), (DHW, HD), (-DHW, HD)], -3.2, 0)
		G.prism(t["Wall"], [(-DHW, HD), (DHW, HD), (DHW, d_edge(DHW)), (0, d_edge(0)), (-DHW, d_edge(DHW))], -3.2, 0)
		lbox(t["Beam"], -DHW - 0.1, DHW + 0.1, 8.05, 8.25, 0.0, FM, 0.03)  # (the sill, a main timber)
		lbox(t["Glass"], -0.62, 0.62, 8.3, 9.25, -0.3, -0.24)
		for s in (-1, 1):
			# the main rafter flush under the slab from the apex to the eave's end, mitred at the apex
			member(t["Beam"], (-s * 0.3, d_under - d_rd / 2 + dpch * 0.3), (s * 1.45, d_under - d_rd / 2 - dpch * 1.45), DRD,
				-0.05, FM, (cut_u(0, s), cut_u(s * 1.4, -s)))
		rivet(t, 0, d_under - d_rd / 2, FM - 0.01, 0.12, "Iron")  # (the apex)
		Face(-math.pi / 2, DX, -DZ).put(dr, t)
		for eave_z, sz in ((DZ - 1.45, 1), (DZ + 1.45, -1)):

			def yd(p, eave_z=eave_z):
				return DE + dpch * abs(p - eave_z)

			tile_roof(dr["Roof"], "x", (eave_z, DE), (DZ, DT), 0.0, DX + 0.5, DTH,
				cut0=lambda p, yd=yd: valley(yd(p)))
			verge_tiles(dr["Roof"], (DX + 0.3, DE, eave_z), (DX + 0.3, DT, DZ), off=(0, 0.3 / dsl, -sz * dpch * 0.3 / dsl))
		ridge_rolls(dr["Roof"], (valley(DT) - 0.3, DT + 0.05, DZ), (DX + 0.4, DT + 0.05, DZ))
	elif era == 3:
		# AN ORANGERY, remodelled 2026-11-22 on garden_views_era3.webp with a pixel grid (front 45.76 px a stud: the wall's
		# 659 px are hw * 2; the heights are read off the front and the back, the sides by outline only, their 39.3 px a
		# stud across being the sheet's 8.6 deep against the module's 10; docs/areas/village-v2/garden-remodel.md, "Era 3
		# remodel"): pale stone on a darker plinth under a HIPPED roof of red tiles that stands much higher than the walls
		# (the sheet's walls are 4.5 high over the floor, the roof's ridge 9.4), a stone arch wall rising in the middle of
		# the front under a timbered GABLET with its window, two dormers on the front slope and two on the back (a gabled
		# one and one with a hipped front, turned half way round on the back), a dormer on each side slope, the quoins
		# full height, one wide round arch open in the front between two big arched windows (the module's), the back's
		# arched plank door between two small windows and two big ones. The module's stone bay stays on the left wall (the
		# cold frame's upgrade), under a lean-to of the TILE. At the era's last level a jettied timber storey lifts the
		# same roof.
		# Built as a building, not as the sheet (the owner, 2026-11-22: the sheet has "nhiều điểm vô lý"; windows too big
		# for their walls, timbers on stone, rails and braces that meet nothing, walls in several stones, tiles missing by
		# the gablet): the ground storey is masonry on all four sides, one stone (its backing the blocks' own, the
		# dressings one paler tone, the plinth one darker) under a stone cornice where the eaves sit on it; timber only
		# where the frame is timber (the gablet, the dormers, the storey), each member landing on another; the hips'
		# tiles run in under the gablet's eave to its cheeks.
		# The roof is the era-2 standard: `tile_roof` / `verge_tiles` / `ridge_rolls` of TILE, valleys cut, ridge rolls
		# seated at the slab's apex + 0.2, a plate under every tiled eave with its top at the foot of the first course, a
		# rafter flush under every gable's slab mitred at the apex, timbers by rank (item 25), dark rivets only in gable
		# framing (item 24).
		FM = 0.40  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		AW, SPR, AR, PL = 2.35, GF + 2.2, 2.35, 0.63  # the front arch's half width, spring and rise; the plinth's height
		CR, RAISE = 3.1, GF + 5.4  # the raised stone wall over the arch: half its width, its top
		DWH, DSP = 0.85, GF + 2.15  # the back door's half width and spring (its crown is 3.4 over the floor)
		QT = top - 0.2  # the block courses' and quoins' top: under the roof's line at the wall (they stood through the tiles)
		OVER, PH, TR, OVG = 0.5, 1.2, 0.5, 0.5  # the eaves out of the walls, the hips' pitch, the slab, the gablet's verge
		GW, GE, GBY = 1.75, 2.95, 2.9  # the gablet: half its plaster face, half its eave tip, the eave's height over the wall
		RO, TD, PW = 0.2, 0.3, 0.42  # a ridge roll over the slab's apex, a dormer's slab, a plate's depth

		def dface(t, u0, y0, dt, de, dhw, dov, hipped):
			# a dormer's face in its own axes (u across, v up, n out), centred on u0, its base y0: the plaster up to the
			# slab's underside (a gable, or under a head plate where the front is hipped), the sill and the two posts by
			# rank, a main rafter flush under the slab with a rivet at the apex (item 28)
			dpx = (dt - de) / dov
			sdx = math.hypot(1, dpx)
			uu = lambda u: dt - dpx * abs(u - u0) - TD * sdx
			bm, wl = t["Beam"], t["Wall"]
			sill = y0 + 0.4
			lbox(bm, u0 - dhw - 0.1, u0 + dhw + 0.1, sill, sill + 0.24, -0.06, FM, 0.03)
			if hipped:
				head = de + dpx * (dov - dhw) - TD * sdx
				plate(wl, [(u0 - dhw, y0), (u0 + dhw, y0), (u0 + dhw, head), (u0 - dhw, head)], -0.3, 0)
				lbox(bm, u0 - dhw - 0.1, u0 + dhw + 0.1, head - 0.3, head, -0.06, FM, 0.03)
				for s in (-1, 1):
					pu = u0 + s * (dhw - 0.18)
					lbox(bm, pu - 0.18, pu + 0.18, sill + 0.24, head - 0.3, -0.06, FP, 0.03)
					rivet(t, pu, head - 0.15, FM - 0.01, 0.12, "Iron")
					rivet(t, pu, sill + 0.12, FM - 0.01, 0.12, "Iron")
				return
			plate(wl, [(u0 - dhw, y0), (u0 + dhw, y0), (u0 + dhw, uu(u0 + dhw)), (u0, uu(u0)), (u0 - dhw, uu(u0 - dhw))], -0.3, 0)
			a0 = uu(u0)
			da = 0.3 * sdx
			for s in (-1, 1):
				ue = u0 + s * (dov - 0.05)
				plate(bm, [(u0, a0), (ue, a0 - dpx * (dov - 0.05)), (ue, a0 - dpx * (dov - 0.05) - da), (u0, a0 - da)], -0.06, FM)
			under = (cut_line((u0, a0 - da), -dpx, -1), cut_line((u0, a0 - da), dpx, -1))
			rm = lambda u: a0 - da / 2 - dpx * abs(u - u0)
			for s in (-1, 1):
				pu = u0 + s * (dhw - 0.18)
				member(bm, (pu, sill + 0.2), (pu, dt), 0.36, -0.06, FP, (cut_v(sill + 0.24, 1),) + under)
				rivet(t, pu, rm(pu), FM - 0.01, 0.12, "Iron")
				rivet(t, pu, sill + 0.12, FM - 0.01, 0.12, "Iron")
			rivet(t, u0, rm(u0), FM - 0.01, 0.12, "Iron")

		def g3_roof(out, yb, hh, zf, zbk, storey):
			# the roof of the era over walls hh each side of x = 0 from z zf to zbk, whose top is yb: everything in the
			# module's axes. The FRONT half is built once (the hips' slopes, the gablet, the two dormers, the plates) and
			# put on twice, the second time turned half way round about the middle: the back is the front's twin
			zc = (zf + zbk) / 2
			e2 = (zbk - zf) / 2
			rg = yb + rise  # the slab's top over the ridge
			pitch = rise / hh
			sl = math.hypot(1, pitch)
			over_f = OVER * pitch / PH  # (the hips' eave as high as the sides')
			z_h = rise / PH  # where the ridge begins, from the front wall
			eave_x = hh + OVER
			eave_y = rg - pitch * eave_x
			gby = yb + GBY
			gp = (rg - gby) / GE
			sg = math.hypot(1, gp)
			roof = out["Roof"]
			hip_z = lambda p: (rise - pitch * abs(p)) / PH - 0.05
			# the long slopes, each cut where the hips begin at either end; the ridge roll along the whole ridge
			for s in (-1, 1):
				tile_roof(roof, "z", (s * eave_x, eave_y), (0, rg), zf, zbk, TR, cut0=lambda p: zf + hip_z(p),
					cut=lambda p: zbk - hip_z(p) + 0.1)
			ridge_rolls(roof, (0, rg + RO, zf - OVG + 0.3), (0, rg + RO, zbk + OVG - 0.3))
			# the plates under the long eaves, their top at the foot of the first course: timber on the timbered storey,
			# a stone cornice on the stone walls (no timber lies on masonry)
			pl = "Beam" if storey else "Frame"
			h_s = yb - OVER * pitch - (0.2 * pitch + TR) / sl
			for s, F in ((1, Face(-math.pi / 2, hh, -zc)), (-1, Face(math.pi / 2, -hh, -zc))):
				t = mk()
				lbox(t[pl], -e2 - 0.25, e2 + 0.25, h_s - PW, h_s, -0.05, FM, 0.04)
				F.put(out, t)
			# THE FRONT HALF
			fr = mk()
			fb = fr["Roof"]
			xe_ = lambda p: (rise - PH * (p - zf)) / pitch + 0.05  # (where a hip meets the long slope)
			# (where it meets the gablet: under the gablet's eave it runs in to the gablet's cheek, over that it stops on the
			# gablet's slope; it stopped at the eave's tip, and the front showed a hole up to the eave, the owner 2026-11-22)
			# (on the stone walls the eave's courses in front of the raised wall stop at its sides: the wall rises through
			# the eave, the tiles do not cross its face)
			xv_ = lambda p: (CR if not storey and p < zf + T
				else GW - 0.05 if yb + PH * (p - zf) < rg - gp * GW - TR * sg
				else min(GE, max(0.0, (rg - yb - PH * (p - zf)) / gp)))
			h_eave = (zf - over_f, yb - over_f * PH)
			tile_roof(fb, "x", h_eave, (zf + z_h, rg), -eave_x, 0.0, TR, cut=lambda p: -xv_(p), cut0=lambda p: -xe_(p))
			tile_roof(fb, "x", h_eave, (zf + z_h, rg), 0.0, eave_x, TR, cut=xe_, cut0=xv_)
			for s in (-1, 1):
				# the hip's roll, from the eave's corner to where the gablet's slab has swallowed it
				ridge_rolls(fb, (s * eave_x, eave_y + RO, zf - over_f),
					(s * GE, rg - pitch * GE + RO, zf + (rise - pitch * GE) / PH))
				# the gablet's slopes run back into the hips and stop on the valleys; red tiles on its verges
				tile_roof(fb, "z", (s * GE, gby), (0, rg), zf - OVG, zf + 6.0, TR,
					cut=lambda p: zf + (rg - gp * abs(p) - yb) / PH)
				verge_tiles(fb, (s * (GE + 0.05), gby, zf - OVG + 0.15), (0, rg, zf - OVG + 0.15),
					off=(-0.12 * s * gp / sg, -0.12 / sg, 0.0))
			# the plates under the hips' eaves, from the stone's raised wall (or the storey's post under the gablet's) to
			# the corner: the storey frame's head, or the stone walls' cornice
			h_f = yb - OVER * pitch - (0.2 * PH + TR) / math.hypot(1, PH)
			t = mk()
			for s in (-1, 1):
				lbox(t[pl], s * (GW - 0.05 if storey else CR), s * (hh + 0.25), h_f - PW, h_f, -0.05, FM, 0.04)
			Face(0, 0, -zf).put(fr, t)
			# the gablet's face: plaster from its base to the slab's underside, a tie, two posts, a main rafter flush
			# under the slab each side mitred at the apex, a rivet where each timber stops on another
			ug = lambda x: rg - gp * abs(x) - TR * sg  # (the slab's underside)
			a0 = ug(0)
			da = 0.42 * sg
			gb0 = yb if storey else RAISE
			t = mk()
			bm = t["Beam"]
			plate(t["Wall"], [(-GW, gb0), (GW, gb0), (GW, ug(GW)), (0, a0), (-GW, ug(GW))], -T, 0)
			xr = GE - 0.05
			for s in (-1, 1):
				plate(bm, [(0, a0), (s * xr, a0 - gp * xr), (s * xr, a0 - gp * xr - da), (0, a0 - da)], -0.06, FM)
			under = (cut_line((0, a0 - da), -gp, -1), cut_line((0, a0 - da), gp, -1))
			rm = lambda u: a0 - da / 2 - gp * abs(u)
			bolt = lambda u, v, n: rivet(t, u, v, n - 0.01, 0.12, "Iron")
			lbox(bm, -GW - 0.05, GW + 0.05, gb0, gb0 + 0.42, -0.06, FM, 0.04)
			bolt(0, rm(0), FM)
			for s in (-1, 1):
				u = s * (GW - 0.25)
				member(bm, (u, gb0 + 0.2), (u, a0 + 1), 0.5, -0.06, FP, (cut_v(gb0 + 0.42, 1),) + under)
				bolt(u, rm(u), FM)
				bolt(u, gb0 + 0.21, FM)
			Face(0, 0, -zf).put(fr, t)
			# its cheeks: a plumb plaster plate each side from the front plane back to where the hip meets the slab
			for s in (-1, 1):
				t = mk()
				ze = (ug(GW) - yb) / PH
				plate(t["Wall"], [(s * (zf - zc), yb), (s * (zf + ze - zc), yb + PH * ze), (s * (zf - zc), ug(GW))], -0.2, 0)
				Face(-s * math.pi / 2, s * GW, -zc).put(fr, t)
			# the two dormers on the front slope: a gable at +x, a hipped front at -x
			ZD = zf + 0.4
			y0d = yb + PH * 0.4 - 0.25
			DHW, DOV = 0.95, 1.4
			DT, DE = yb + 3.9, yb + 2.7
			dpd = (DT - DE) / DOV
			sdd = math.hypot(1, dpd)
			for xd, hipped in ((4.2, False), (-4.9, True)):
				yd = lambda p, xd=xd: DT - dpd * abs(p - xd)
				cutd = lambda p, yd=yd: zf + (yd(p) - yb) / PH + 0.05
				t = mk()
				dface(t, xd, y0d, DT, DE, DHW, DOV, hipped)
				Face(0, 0, -ZD).put(fr, t)
				dr = fr["Roof"]
				zroll = zf + (DT + RO - yb) / PH - 0.2
				if hipped:
					zp = ZD - 0.45 + DOV
					tile_roof(dr, "x", (ZD - 0.45, DE), (zp, DT), xd - DOV, xd + DOV, TD,
						cut0=lambda p, xd=xd: xd - DOV + (p - (ZD - 0.45)) - 0.03,
						cut=lambda p, xd=xd: xd + DOV - (p - (ZD - 0.45)) + 0.03)
					for sx in (-1, 1):
						tile_roof(dr, "z", (xd + sx * DOV, DE), (xd, DT), ZD - 0.45, zf + 8.0, TD,
							cut0=lambda p, xd=xd: (ZD - 0.45) + (DOV - abs(p - xd)) - 0.03, cut=cutd)
						ridge_rolls(dr, (xd + sx * DOV, DE + RO, ZD - 0.45), (xd, DT + RO, zp))
					ridge_rolls(dr, (xd, DT + RO, zp), (xd, DT + RO, zroll))
				else:
					for sx in (-1, 1):
						tile_roof(dr, "z", (xd + sx * DOV, DE), (xd, DT), ZD - 0.45, zf + 8.0, TD, cut=cutd)
						verge_tiles(dr, (xd + sx * (DOV + 0.05), DE, ZD - 0.3), (xd, DT, ZD - 0.3),
							off=(-0.12 * sx * dpd / sdd, -0.12 / sdd, 0.0))
					ridge_rolls(dr, (xd, DT + RO, ZD - 0.35), (xd, DT + RO, zroll))
				ytop = DT - dpd * DHW - TD * sdd
				for s in (-1, 1):
					t = mk()
					zq = zf + (ytop - yb) / PH
					plate(t["Wall"], [(s * (ZD - zc), y0d), (s * (zq - zc), yb + PH * (zq - zf)), (s * (ZD - zc), ytop)], -0.2, 0)
					Face(-s * math.pi / 2, xd + s * DHW, -zc).put(fr, t)
			Face(0, 0, 0).put(out, fr)
			Face(math.pi, 0, -2 * zc).put(out, fr)
			# THE SIDE DORMERS: one on each slope in the middle of the ridge's run, a gable, its ridge across the slope
			XF = hh - 1.3
			ys = rg - pitch * XF
			y0s = ys - 0.3
			DHS, DOS, DTS = 0.85, 1.25, ys - 0.3 + 3.0
			DES = DTS - 0.8 * DOS
			dps = (DTS - DES) / DOS
			sds = math.hypot(1, dps)
			sd = mk()
			t = mk()
			dface(t, 0.0, y0s, DTS, DES, DHS, DOS, False)
			Face(-math.pi / 2, XF, -zc).put(sd, t)
			sr = sd["Roof"]
			vy = lambda y: (rg - y) / pitch + 0.05  # (where a dormer's roof at the height y meets the long slope)
			for sz in (-1, 1):
				tile_roof(sr, "x", (zc + sz * DOS, DES), (zc, DTS), 0.0, XF + 0.45, TD,
					cut0=lambda p: vy(DTS - dps * abs(p - zc)))
				verge_tiles(sr, (XF + 0.3, DES, zc + sz * (DOS + 0.05)), (XF + 0.3, DTS, zc),
					off=(0.0, -0.12 / sds, -0.12 * sz * dps / sds))
			ridge_rolls(sr, (vy(DTS + RO) + 0.2, DTS + RO, zc), (XF + 0.35, DTS + RO, zc))
			yq = DTS - dps * DHS - TD * sds
			for sz in (-1, 1):
				t = mk()
				xq = (rg - yq) / pitch
				# (a cheek's face looks along z: u is x for the one facing the front, -x for the one facing the back)
				ux = 1 if sz < 0 else -1
				plate(t["Wall"], [(ux * XF, y0s), (ux * xq, yq), (ux * XF, yq)], -0.2, 0)
				(Face(0, 0, -(zc - DHS)) if sz < 0 else Face(math.pi, 0, -(zc + DHS))).put(sd, t)
			Face(0, 0, 0).put(out, sd)
			Face(math.pi, 0, -2 * zc).put(out, sd)

		# ---- the front: the raised stone wall with its arch, quoins, plinth, the ring of voussoirs
		t = mk()
		stn, lw, frm = t["Stone"], t["Lower"], t["Frame"]
		# (the wall's core in the blocks' own stone: where no block covers it, the spandrels and the raised wall, it reads
		# as the same wall; a darker core there made patches, the owner 2026-11-22)
		arch_wall(lw, AW, CR, SPR, AR, GF, RAISE)
		for s in (-1, 1):
			lbox(lw, s * CR, s * hw, GF, top, -T, 0)
			u0, u1 = sorted((s * (AW + 0.6), s * (hw - 1.0)))
			courses(lw, u0, u1, GF + PL, QT, -0.1, 0.1, 4, 1.65, 0.05, pblock)
			u0, u1 = sorted((s * (AW + 0.02), s * (hw + 0.18)))
			courses(stn, u0, u1, GF, GF + PL, -0.1, 0.2, 1, 1.8, 0.07, pblock)
			for k in range(2):  # (the jamb's big blocks, down to the plinth)
				v0 = GF + PL + k * (SPR - GF - PL) / 2
				pblock(frm, *sorted((s * AW, s * (AW + (0.55 if k % 2 else 0.8)))), v0 + 0.03, v0 + (SPR - GF - PL) / 2 - 0.03,
					-0.1, 0.22)
		for i in range(11):
			big = i % 2 == 0
			ring_band(frm, AW, SPR, AR, -0.05, 0.55 if big else 0.48, -T - 0.1,
				0.25 if big else 0.18, math.pi * i / 11 + 0.012, math.pi * (i + 1) / 11 - 0.012, 3)
		G.prism(frm, [(-0.32, SPR + AR + 0.3), (0.32, SPR + AR + 0.3), (0.48, SPR + AR + 0.7), (-0.48, SPR + AR + 0.7)], -T - 0.1, 0.42)
		lbox(frm, -CR - 0.1, CR + 0.1, RAISE - 0.22, RAISE, -0.05, 0.3, 0.04)  # (the raised wall's coping)
		front.put(body, t)
		# the quoins: full height at all four corners, long and short blocks by turns
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				for i in range(5):
					long, y = i % 2 == 0, GF + PL + i * (QT - GF - PL) / 5
					mbox(body["Frame"], s * (hw - (1.0 if long else 0.65)), s * (hw + 0.12), y, y + (QT - GF - PL) / 5 - 0.05,
						zf - d * 0.12, zf + d * (0.65 if long else 1.0))
		# ---- the sides: the front's stone all the way up, its courses between the quoins (the sheet's plaster band with a
		# sill and braces on the stone was timber on masonry, and its braces met nothing once the storey stood on it)
		for s, F in sides:
			t = mk()
			wall(t["Lower"], -e, e, GF, top)
			courses(t["Lower"], -(e - 1.0), e - 1.0, GF + PL, QT, -0.1, 0.1, 4, 2.0, 0.05, pblock)
			courses(t["Stone"], -e - 0.18, e + 0.18, GF, GF + PL, -0.1, 0.2, 1, 2.0, 0.07, pblock)
			F.put(body, t)
		# ---- the back: stone with the arched plank door in a ring of voussoirs
		t = mk()
		stn, lw, frm, bd = t["Stone"], t["Lower"], t["Frame"], t["Board"]
		arch_wall(lw, DWH, hw, DSP, DWH, GF, top)
		for s in (-1, 1):
			u0, u1 = sorted((s * (DWH + 0.5), s * (hw - 1.0)))
			courses(lw, u0, u1, GF + PL, QT, -0.1, 0.1, 4, 2.3, 0.05, pblock)
			u0, u1 = sorted((s * (DWH + 0.02), s * (hw + 0.18)))
			courses(stn, u0, u1, GF, GF + PL, -0.1, 0.2, 1, 1.8, 0.07, pblock)
			for k in range(2):
				v0 = GF + PL + k * (DSP - GF - PL) / 2
				pblock(frm, *sorted((s * DWH, s * (DWH + (0.4 if k % 2 else 0.55)))), v0 + 0.03, v0 + (DSP - GF - PL) / 2 - 0.03,
					-0.1, 0.2)
		for i in range(7):
			big = i % 2 == 0
			ring_band(frm, DWH, DSP, DWH, -0.03, 0.42 if big else 0.36, -T - 0.1,
				0.2 if big else 0.14, math.pi * i / 7 + 0.02, math.pi * (i + 1) / 7 - 0.02, 3)
		G.prism(frm, [(-0.25, DSP + DWH + 0.2), (0.25, DSP + DWH + 0.2), (0.36, DSP + DWH + 0.5), (-0.36, DSP + DWH + 0.5)],
			-T - 0.1, 0.32)
		rd = DWH - 0.03
		leaf = [(rd, GF)] + [arch_at(rd, DSP, rd, math.pi * k / 8) for k in range(9)] + [(-rd, GF)]
		G.prism(bd, leaf, -0.1, 0.04)
		for i in range(4):
			ua, ub = -rd + i * rd / 2 + 0.03, -rd + (i + 1) * rd / 2 - 0.03
			um = max(abs(ua), abs(ub))
			lbox(bd, ua, ub, GF + 0.04, DSP + math.sqrt(max(0.0, rd * rd - um * um)) - 0.04, 0.0, 0.1)
		for v in (GF + 0.55, DSP - 0.1):
			lbox(bd, -rd + 0.08, rd - 0.08, v, v + 0.26, 0.05, 0.16, 0.03)
		lbox(t["Gold"], 0.45, 0.63, GF + 1.5, GF + 1.68, 0.06, 0.2, 0.04)  # (the knob)
		# the back's gablet is the front's turned round, its foot at the raised wall's top: the same raised stone and
		# coping under it here, or the hall shows through between the eaves (the first play test, 2026-11-22)
		lbox(lw, -CR, CR, top - 0.05, RAISE, -T, 0)
		lbox(frm, -CR - 0.1, CR + 0.1, RAISE - 0.22, RAISE, -0.05, 0.3, 0.04)
		back.put(body, t)
		# ---- the bay on the left wall (-x): stone walls on a plinth course, a lean-to of the TILE
		x1, x2, bz0, bz1, by = -hw, -hw - 3.4, Z0 + 1.6, Z1 - 0.8, GF + 2.6
		blw, bst = body["Lower"], body["Stone"]
		mbox(blw, x2, x1, GF, by, bz0, bz0 + T)
		mbox(blw, x2, x2 + T, GF, by, bz0, bz1)
		mbox(blw, x2, x1, GF, by, bz1 - T, bz1)
		mbox(bst, x2 - 0.16, x1, GF, GF + 0.8, bz0 - 0.16, bz0 + 0.3, 0.07)
		mbox(bst, x2 - 0.16, x2 + 0.3, GF, GF + 0.8, bz0 - 0.16, bz1 + 0.16, 0.07)
		mbox(bst, x2 - 0.16, x1, GF, GF + 0.8, bz1 - 0.3, bz1 + 0.16, 0.07)
		for zq in (bz0, bz1 - T):
			t = mk()
			G.prism(t["Lower"], [(x2, by), (x1, by), (x1, GF + 3.4)], -T, 0)
			Face(0, 0, -zq).put(body, t)
		tile_roof(body["Roof"], "z", (x2 - 0.6, GF + 2.95), (x1, GF + 3.8), bz0 - 0.5, bz1 + 0.5, 0.4)
		# ---- the roof on the ground storey (levels 21 to 29)
		g3_roof(parts["roof"], top, hw, Z0, Z1, False)
		# ---- the jettied upper storey of level 30, under the same roof one storey higher
		st = parts["storey"]
		sh, half, z0, z1 = 3.8, hw + 0.3, Z0 - 0.6, Z1 + 0.2
		ry, zc2, e2 = top + sh, (z0 + z1) / 2, (z1 - z0) / 2
		# its frame lands member on member (the owner, 2026-11-22: a top rail floated over the eave plate, studs and
		# braces met nothing): a sole beam all round on the stone walls' top (the front's on brackets, jettied 0.6), a
		# sill rail on it, the roof's eave plates as the head, a post at each corner up to the plate, a post up to the tie
		# under each of the gablet's posts with a lintel between them in the plate's line, a stud either side of each
		# window; the back the front's twin with the game's three windows too; the sides posts and rails
		pch = rise / half
		hfb = ry - OVER * pch - (0.2 * PH + TR) / math.hypot(1, PH) - PW  # (the hips' plate's foot: the front's head)
		hsb = ry - OVER * pch - (0.2 * pch + TR) / math.hypot(1, pch) - PW  # (the long eaves' plate's foot)
		sill = top + 0.9
		sole = (top - 0.03, top + 0.53)
		G3_STUDS = (3.36, 5.34)  # (either side of the game's window at 4.35: Window_Square at 0.48 is 1.49 wide)
		mbox(st["Beam"], -half - 0.15, half + 0.15, *sole, z0 - 0.05, z0 + 0.65, 0.06)
		mbox(st["Beam"], -half - 0.15, half + 0.15, *sole, z1 - 0.65, z1 + 0.05, 0.06)
		for s in (-1, 1):
			mbox(st["Beam"], *sorted((s * (half - 0.65), s * (half + 0.05))), *sole, z0 + 0.65, z1 - 0.65, 0.06)
		for x in (-half + 0.3, -AW - 0.5, AW + 0.5, half - 0.3):
			mbar(st["Board"], (x, top - 1.1, Z0 - 0.05), (x, top + 0.05, z0 + 0.2), 0.4, 0.4)
		for F in (Face(0, 0, -z0), Face(math.pi, 0, -z1)):
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -half, half, top + 0.5, ry)
			lbox(bm, -half + 0.3, half - 0.3, top + 0.5, sill, -0.06, FR, 0.05)
			for s in (-1, 1):
				lbox(bm, *sorted((s * (GW - 0.45), s * (GW - 0.05))), sill, ry, -0.06, FP, 0.05)
				for u in G3_STUDS:
					lbox(bm, *sorted((s * (u - 0.2), s * (u + 0.2))), sill, hfb, -0.06, FP, 0.05)
			lbox(bm, -(GW - 0.45), GW - 0.45, hfb, hfb + PW, -0.06, FR, 0.05)
			F.put(st, t)
		for s in (-1, 1):
			t = mk()
			wall(t["Wall"], -e2, e2, top + 0.5, ry)
			timbers(t["Beam"], -e2 + 0.3, e2 - 0.3, top + 0.5, hsb + 0.4)  # (its top rail inside the eave plate)
			Face(-s * math.pi / 2, s * half, -zc2).put(st, t)
			for zf, d in ((z0, 1), (z1, -1)):
				mbox(st["Beam"], s * (half - 0.5), s * (half + 0.1), top + 0.5, hfb, zf - d * 0.1, zf + d * 0.5, 0.05)
		g3_roof(st, ry, half, z0, z1, True)
	elif era == 4:
		garden4(body, mk, hw, Z0, Z1)
	else:
		garden5(body, mk, Z0, Z1)

	def rows(name, d):
		return [(f"{name}_{k}", d[k], (0, 0, 0), k, 35) for k in G_FIELDS if k not in alias and d[k].v]

	GARDEN[era] = {k: rows(G_NAMES[k].format(era), d) for k, d in parts.items()}
	return GARDEN[era]


def garden(era, part="body"):
	G.COL.update(G_PAINT[era])
	return garden_set(era)[part]


# ---------------------------------------------------------------- the Breeding House's hall
# (only the hall across the back of the pen with what is joined to it: the warm room, the wings, the turret, the
# boiler's foot and stack, the tower. The fence, the heart, the egg and its drum, the glass, the columns and the kit's
# pieces stay the module's)
B_FIELDS = ("Stone", "Wall", "Lower", "Beam", "Gold", "Board", "Roof", "Frame", "Glass", "Shutters", "Iron")
BF, B_Z0, B_Z1 = 0.4, 20.0, 31.0  # the module's FLOOR, HZ and zb
B_LOOK = {1: (7.0, 7.0, 6.0), 2: (8.2, 7.6, 6.75), 3: (8.6, 8.0, 4.2), 4: (8.0, 5.4, 2.8), 5: (12.2, 7.3, 0.0)}  # hw, wallH, rise
B_PAINT = {
	1: dict(Stone=rgb(168, 136, 134), Wall=rgb(246, 226, 212), Lower=rgb(182, 104, 50), Beam=rgb(170, 94, 40),
		Gold=rgb(236, 190, 70), Board=rgb(140, 72, 28), Roof=rgb(238, 172, 60), Frame=rgb(160, 86, 36),
		Glass=rgb(250, 204, 110), Shutters=rgb(150, 110, 150), Iron=rgb(60, 60, 66)),
	2: dict(Stone=rgb(232, 222, 200), Wall=rgb(250, 228, 214), Lower=rgb(190, 92, 66), Beam=rgb(246, 126, 114),
		Gold=rgb(236, 190, 70), Board=rgb(214, 92, 82), Roof=rgb(198, 70, 58), Frame=rgb(250, 246, 236),
		Glass=rgb(250, 198, 100), Shutters=rgb(150, 96, 54), Iron=rgb(60, 60, 66)),
	3: dict(Stone=rgb(176, 148, 160), Wall=rgb(250, 228, 214), Lower=rgb(208, 180, 192), Beam=rgb(164, 96, 52),
		Gold=rgb(236, 190, 70), Board=rgb(124, 70, 44), Roof=rgb(190, 62, 50), Frame=rgb(222, 216, 202),
		Glass=rgb(250, 198, 100), Shutters=rgb(150, 110, 150), Iron=rgb(60, 60, 66)),
	4: dict(Stone=rgb(92, 94, 100), Wall=rgb(104, 230, 206), Lower=rgb(198, 112, 74), Beam=rgb(128, 124, 120),
		Gold=rgb(224, 170, 70), Board=rgb(104, 101, 98), Roof=rgb(238, 172, 60), Frame=rgb(226, 206, 178),
		Glass=rgb(250, 202, 108), Shutters=rgb(150, 96, 54), Iron=rgb(236, 186, 84)),  # (era 4 of 2026-11-23: gold rivets, brown planks)
	5: dict(Stone=rgb(226, 210, 206), Wall=rgb(248, 236, 232), Lower=rgb(226, 210, 206), Beam=rgb(240, 226, 222),
		Gold=rgb(236, 192, 76), Board=rgb(236, 192, 76), Roof=rgb(44, 84, 170), Frame=rgb(236, 192, 76),
		Glass=rgb(250, 204, 112), Shutters=rgb(176, 112, 58), Iron=rgb(60, 60, 66)),  # (era 5, 2026-11-23: a brown back door)
}
# (Iron: the rivets in the gables, dark as the Granary's, every era: the alias loop reads every field; the owner,
# 2026-11-19)
B_NAMES = dict(body="BreedingBody{}", truss="BreedingTruss1", gable="BreedingGable1", lean="BreedingLean1",
	chimney="BreedingChimney1", wing="BreedingWing2", roof="BreedingRoof3", storey="BreedingStorey3")
BREEDING = {}


def breeding4(body, mk, front, back, sides, hw, Z0, Z1, top, rise):
	# era 4, the slime-tech hatchery (LOOKS[4] of BreedingHouse.luau), remodelled 2026-11-23 on
	# views/breeding_views_era4.webp (about 31 px a stud; docs/areas/village-v2/breeding-remodel.md, "Era 4"): a low steel
	# and glass hall 16 wide and 11 deep on a red brick plinth (glass between steel posts, a heavy head beam at 5.4, ONE
	# great arch in the front under a steel ring with two gold bells hanging in it, a plank door under an arched fanlight in
	# the back), a glass barrel vault (spring 5.4, rise 2.8: the module's egg dome sits on its crown) under ribs and
	# purlins, a small cream stone room outside the left wall under a straw hood with its stone chimney, and the goo tank's
	# brick foot and riveted steel drum outside the front's left. Steel by rank (landmark-build items 22, 24, 25, the owner's
	# note 2026-11-23): the head beam, the arch ring and the end ribs proudest, the sill rails next, the posts and the
	# vault's ribs behind them, the glazing bars and braces thinnest; every member lands on the one it meets; a gold rivet
	# (the Iron slot) on the running member's middle line at each crossing. The egg dome, the goo tank's glass, the heart,
	# the lamps, the stone room's windows and the copper pipes are the module's.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	FM = 0.42  # the main steel's face out of the wall
	FR, P1, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
	RV = 0.14  # a rivet's radius (the Granary's head: 0.31 in the game)
	SY0, SL1 = BF + 1.0, BF + 1.4  # the plinth's top, the sill rail's top
	HB0 = top - 0.8  # the head beam's underside
	PW = 0.9  # a corner post's depth into the hall
	PIN = hw - PW
	A, SPA, RA, RING = 3.8, BF + 2.5, 2.6, 0.7  # the front arch: half width, spring, rise, the steel ring's width
	RF = FM + 0.06  # the ring's face
	GN0, GN1 = -0.2, -0.05  # the glass wall's thickness
	WY0, WSP, WR = BF + 1.7, BF + 3.5, 0.8  # a window's sill, its spring, its rise
	st, cap, low, beam, gold, glass, shut, roof = (body[k] for k in ("Stone", "Frame", "Lower", "Beam", "Gold", "Wall", "Shutters", "Roof"))

	def nail(t, u, v, n):
		rivet(t, u, v, n - 0.01, RV, "Iron")

	def post(t, u, v1, w=0.5):
		# a post from the plinth up under the head beam, on a foot of dark stone
		lbox(t["Beam"], u - w / 2, u + w / 2, SY0, v1, -0.1, P1)
		lbox(t["Stone"], u - w / 2 - 0.1, u + w / 2 + 0.1, BF, SY0, -0.05, P1 + 0.1, 0.04)

	def ring_at(m, uc, half, spring, R, g0, g1, n0, n1, n=10):
		secs = []
		for k in range(n + 1):
			(ui, vi), (uo, vo) = (arch_at(half, spring, R, math.pi * k / n, g) for g in (g0, g1))
			secs.append([(uc + ui, n0, vi), (uc + uo, n0, vo), (uc + uo, n1, vo), (uc + ui, n1, vi)])
		G.sweep(m, secs)

	def bay_window(t, uc, wd):
		# a steel frame round an arched pane of the glass wall: an arch, two jambs, a sill, a mullion and a transom (one
		# rivet where the transom stops on the mullion)
		fn = P1 - 0.06
		ring_at(t["Beam"], uc, wd, WSP, WR, 0.0, 0.2, GN0, fn, 8)
		for s in (-1, 1):
			lbox(t["Beam"], uc + s * wd, uc + s * (wd + 0.2), WY0, WSP, GN0, fn)
		lbox(t["Beam"], uc - wd - 0.2, uc + wd + 0.2, WY0 - 0.2, WY0, GN0, fn + 0.04)
		lbox(t["Beam"], uc - 0.07, uc + 0.07, WY0, WSP + WR, GN0, fn - 0.04)
		my = (WY0 + WSP) / 2
		lbox(t["Beam"], uc - wd, uc + wd, my - 0.07, my + 0.07, GN0, fn - 0.1)
		nail(t, uc, my, fn - 0.04)

	def vault_end(t, heads=True):
		# a vault's end: glass, its end rib (main rank) on the head beam, four mullions, a rail across them with a rivet
		# on each crossing (the heart is the module's, in front of the middle)
		pts = [ell(hw, top, rise, math.pi * k / 24) for k in range(25)]
		plate(t["Wall"], pts, GN0, GN1)
		ring_band(t["Beam"], hw, top, rise, -0.12, 0.4, -0.3, FM, n=24)
		# (the rail and the mullions run INTO the end rib's band, -0.12 to 0.4 outside the glass, never stop short of it:
		# the owner, 2026-11-23)
		vr = top + 1.2
		x = hw * math.sqrt(1 - ((vr - 0.1 - top) / rise) ** 2) + 0.15
		lbox(t["Beam"], -x, x, vr - 0.1, vr + 0.1, -0.1, FR, 0.0)
		for u in (-5.0, -2.0, 2.0, 5.0):
			tv = top + rise * math.sqrt(1 - ((abs(u) + 0.11) / hw) ** 2) + 0.15
			lbox(t["Beam"], u - 0.11, u + 0.11, top, tv, -0.1, P1 - 0.06)
			if heads:
				nail(t, u, vr, FR)

	# the corner posts: ONE each, which both walls run into, to the head beam; on dark stone feet
	for s in (-1, 1):
		for zf, d in ((Z0, 1), (Z1, -1)):
			mbox(beam, s * PIN, s * (hw + P1), SY0, HB0 + 0.05, zf - d * P1, zf + d * PW)
			mbox(st, s * (PIN - 0.05), s * (hw + P1 + 0.1), BF, SY0, zf - d * (P1 + 0.1), zf + d * (PW + 0.05), 0.04)

	# THE FRONT: glass round the great arch, the brick plinth, the sill rails, the ring on its legs, the head beam cut to
	# the ring, a window in each bay, the bells
	t = mk()
	arch_core(t["Wall"], 0, A, SPA, RA, -hw, hw, SY0, top, GN0, GN1)
	block_rows(t["Lower"], -hw, hw, BF, SY0, -0.05, 0.22, 1, 2.4, lambda v: A, blk=pblock)
	ring_band(t["Beam"], A, SPA, RA, 0.0, RING, -0.3, RF, n=16)
	# (the sheet's brown timber liner inside the ring)
	ring_band(t["Shutters"], A, SPA, RA, -0.3, 0.0, -0.3, 0.3, n=16)
	for s in (-1, 1):
		lbox(t["Shutters"], s * (A - 0.3), s * A, SY0, SPA, -0.3, 0.3)
	g = 0.3
	a_lo = math.asin((HB0 - SPA) / (RA + g))
	arc = [arch_at(A, SPA, RA, a_lo + (math.pi / 2 - a_lo) * k / 6, g) for k in range(7)]
	vm = (HB0 + top) / 2
	am = math.asin((vm - SPA) / (RA + RING / 2))
	for s in (-1, 1):
		lbox(t["Beam"], s * A, s * (A + RING), SY0, SPA, -0.3, RF, 0.04)
		lbox(t["Beam"], s * (A + RING), s * (hw + FR), SY0, SL1, -0.1, FR)
		plate(t["Beam"], [(s * u, v) for u, v in arc] + [(s * (hw + FM), top), (s * (hw + FM), HB0)], -0.1, FM)
		nail(t, s * (A + RING / 2), (SY0 + SL1) / 2, RF)
		nail(t, s * (A + RING / 2) * math.cos(am), vm, RF)
		bay_window(t, s * (A + RING + PIN) / 2, 0.8)
		# a bell, hung from the ring's crown on a bar
		bu = s * 1.3
		G.lat(t["Gold"], [(0.7, 4.0), (0.6, 4.25), (0.44, 4.75), (0.3, 5.1), (0.0, 5.25)], 12, bu, 0.05, cap_bottom=True)
		lbox(t["Beam"], bu - 0.06, bu + 0.06, 5.2, SPA + RA * math.sqrt(1 - (1.3 / A) ** 2) + 0.1, -0.01, 0.11)
	front.put(body, t)

	# THE SIDES (u = s * (z - ZC)): glass, plinth, sill rail, head beam, two posts that split it in three bays, a window
	# in each bay
	bw = (2 * (e - PW) - 1.0) / 3
	for s, F in sides:
		t = mk()
		lbox(t["Wall"], -e, e, SY0, top, GN0, GN1)
		block_rows(t["Lower"], -e, e, BF, SY0, -0.05, 0.22, 1, 2.4, None, blk=pblock)
		lbox(t["Beam"], -(e + FR), e + FR, SY0, SL1, -0.1, FR)
		lbox(t["Beam"], -(e + FM), e + FM, HB0, top, -0.1, FM, 0.04)
		for u in (-(bw / 2 + 0.25), bw / 2 + 0.25):
			post(t, u, HB0 + 0.05)
			nail(t, u, vm, FM)
		for uc in (-(bw + 0.5), 0.0, bw + 0.5):
			bay_window(t, uc, 0.9)
		F.put(body, t)

	# THE BACK: glass, plinth round the door, the plank door under an arched fanlight in a steel ring on two jamb posts,
	# two posts between the door and each corner, a window in each bay, the head beam, the vault's end
	DW, DSP = 1.0, BF + 3.2
	t = mk()
	lbox(t["Wall"], -hw, hw, SY0, top, GN0, GN1)
	block_rows(t["Lower"], -hw, hw, BF, SY0, -0.05, 0.22, 1, 2.4, lambda v: DW, blk=pblock)
	lbox(t["Beam"], -(hw + FM), hw + FM, HB0, top, -0.1, FM, 0.04)
	for s in (-1, 1):
		lbox(t["Beam"], s * 1.5, s * (hw + FR), SY0, SL1, -0.1, FR)
		for pu in (s * (DW + 0.25), s * 4.6):
			post(t, pu, HB0 + 0.05)
			nail(t, pu, vm, FM)
		bay_window(t, s * 2.925, 0.8)
		bay_window(t, s * 5.975, 0.7)
	ring_band(t["Beam"], DW, DSP, 1.0, 0.0, 0.35, -0.3, FR, n=10)
	lbox(t["Beam"], -DW, DW, DSP - 0.08, DSP + 0.08, -0.1, FR - 0.06)
	for a in (math.pi / 4, math.pi / 2, 3 * math.pi / 4):
		u, v = arch_at(DW, DSP, 1.0, a)
		G.bar(t["Beam"], (0, 0.0, DSP), (u, 0.0, v), 0.1, 0.12)
	for i in range(4):
		ua = -DW + i * DW / 2
		lbox(t["Shutters"], ua + 0.03, ua + DW / 2 - 0.03, BF + 0.04, DSP - 0.08, -0.05, 0.08 if i % 2 else 0.04)
	for v in (BF + 0.9, DSP - 0.7):
		lbox(t["Beam"], -DW + 0.1, DW - 0.1, v - 0.12, v + 0.12, 0.08, 0.15)
	ring(t["Gold"], (0.4, 0.1, BF + 1.9), 0.14, 0.04)
	vault_end(t, False)
	back.put(body, t)

	# THE VAULT: a glass shell on the head beams from the front's glass to the back's, three ribs between the end ribs
	# (their feet on the head beams), seven purlins running through them on the ribs' backs; a rivet where a purlin
	# crosses a rib at the 2nd, 4th and 6th
	n = 24
	for k in range(n):
		a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
		lo, hi = (a0, a1) if k < n // 2 else (a1, a0)
		sec = [ell(hw, top, rise, lo, -0.12), ell(hw, top, rise, lo, 0.0), ell(hw, top, rise, hi, 0.0), ell(hw, top, rise, hi, -0.12)]
		G.sweep(body["Wall"], [[(x, -z, y) for x, y in sec] for z in (Z0 + 0.05, Z1 - 0.05)])
	for j in (1, 2, 3):
		z = Z0 + (Z1 - Z0) * j / 4
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (ell(hw, top, rise, math.pi * k / n, gg) for gg in (-0.12, 0.4))
			secs.append([(x0, -(z - 0.2), y0), (x1, -(z - 0.2), y1), (x1, -(z + 0.2), y1), (x0, -(z + 0.2), y0)])
		G.sweep(body["Beam"], secs)
		for k in (2, 4, 6):
			a = math.pi * k / 8
			x, y = ell(hw, top, rise, a, 0.39)
			nx, ny = rise * math.cos(a), hw * math.sin(a)
			ln = math.hypot(nx, ny)
			G.stud(body["Iron"], (x, -z, y), (nx / ln, 0, ny / ln), RV)
	for k in range(1, 8):
		x, y = ell(hw, top, rise, math.pi * k / 8, 0.26)
		roll(body["Beam"], (x, -(Z0 - 0.15), y), (x, -(Z1 + 0.15), y), 0.1, 6)
	front_t = mk()
	vault_end(front_t)
	front.put(body, front_t)

	# THE STONE ROOM outside the left wall: cream stone on a brick base, the module's windows in the front, the outer
	# side and the back (the courses leave holes there), a straw hood on its eave and wall plate, the stone chimney
	RX0, RX1, RZ0, RZ1 = hw, 11.2, 25.0, 29.7
	RT = BF + 3.8
	RZC = (RZ0 + RZ1) / 2

	def winhole(uc, vc, s=0.75):
		# where a Window_Arch's glass stands at that scale (its piece is 1.24 x 1.53, its middle 0.185 under the frame's)
		c = vc - 0.185 * s
		return (uc - 0.62 * s - 0.06, uc + 0.62 * s + 0.06, c - 0.765 * s - 0.06, c + 0.765 * s + 0.06)

	mbox(cap, RX0, RX1, BF, RT, RZ0, RZ1)
	WV = BF + 2.5
	for F, u0, u1, holes in ((Face(0, 0, -RZ0), RX0, RX1 + 0.12, (winhole(9.6, WV),)),
			(Face(-math.pi / 2, RX1, -RZC), RZ0 - RZC, RZ1 - RZC, (winhole(-1.2, WV),)),
			(Face(math.pi, 0, -RZ1), -(RX1 + 0.12), -RX0, (winhole(-9.6, WV),))):
		t = mk()
		stone_course(t["Lower"], u0, u1, BF, BF + 1.0, 1, 2.0, pp=0.22)
		stone_course(t["Frame"], u0, u1, BF + 1.0, RT, 3, 1.5, holes)
		F.put(body, t)
	straw_lean(roof, 11.8, BF + 3.7, 8.2, BF + 4.9, RZ0 - 0.6, RZ1 + 0.6)
	CX0, CX1, CZ0, CZ1, CY = 9.9, 12.0, 27.0, 29.3, BF + 9.0
	block_tower(body, mk, "Stone", CX0, CX1, CZ0, CZ1, BF, CY, 1.1, 2.2, "flbr")
	mbox(cap, CX0 - 0.15, CX1 + 0.15, CY, CY + 0.3, CZ0 - 0.15, CZ1 + 0.15, 0.04)
	mbox(st, CX0 + 0.5, CX1 - 0.5, CY + 0.3, CY + 0.9, CZ0 + 0.5, CZ1 - 0.5, 0.04)

	# THE GOO TANK's brick foot, a gold band, and the riveted steel drum round the module's glass tank (its base at
	# BF + 2.1; the glass worn 3.2 across, 3.4 high)
	TX, TZ, TB = 13.4, 23.0, BF + 2.1
	mbox(st, TX - 2.2, TX + 2.2, BF, BF + 0.5, TZ - 2.2, TZ + 2.2, 0.05)
	mbox(low, TX - 2.1, TX + 2.1, BF + 0.5, BF + 1.4, TZ - 2.1, TZ + 2.1, 0.05)
	mbox(gold, TX - 2.2, TX + 2.2, BF + 1.4, TB, TZ - 2.2, TZ + 2.2, 0.05)
	for yb, yt in ((TB - 0.15, TB + 0.2), (TB + 3.35, TB + 3.75)):
		G.lat(beam, [(1.7, yb), (1.95, yb), (1.95, yt), (1.7, yt)], 16, TX, -TZ)
	for k in range(6):
		a = math.pi * k / 3
		x, z = TX + 1.78 * math.cos(a), TZ + 1.78 * math.sin(a)
		roll(beam, (x, -z, TB + 0.2), (x, -z, TB + 3.35), 0.11, 6)
		for yb, yt in ((TB - 0.15, TB + 0.2), (TB + 3.35, TB + 3.75)):
			G.stud(body["Iron"], (TX + 1.94 * math.cos(a), -(TZ + 1.94 * math.sin(a)), (yb + yt) / 2), (math.cos(a), -math.sin(a), 0), RV)
	G.lat(beam, [(1.95, TB + 3.75), (1.9, TB + 3.9), (1.55, TB + 4.2), (1.0, TB + 4.45), (0.6, TB + 4.55), (0.55, TB + 4.8),
		(0.55, TB + 5.3), (0.85, TB + 5.3), (0.85, TB + 5.5), (0.0, TB + 5.5)], 16, TX, -TZ)


def breeding5(body, mk, HW, Z0, Z1):
	# era 5, the capital's royal hatchery (LOOKS[5] of BreedingHouse.luau), built 2026-11-23 on views/breeding_views_era5.webp
	# (28 px a stud: the back's 684 px between its corner pilasters are the hall's 24.4, the left view's 302 px its 10.8
	# deep; heights from each view's ground line, the lawn, y 0; docs/areas/village-v2/breeding-remodel.md, "Era 5"): ONE
	# white marble hall 24.4 wide and 11 deep on a plinth, pilasters with golden capitals and an entablature all round
	# (5.7 to 7.05), an attic parapet to 7.7 round a flat deck (the egg's drum, the wing domes and the pipes are the
	# module's); in the front ONE great arch (half 3.85, spring 3.85, crown 5.35) in a moulded archivolt edged in gold on
	# impost pilasters, a frontispiece of two broad pilasters under the entablature brought out, a pediment over it to
	# 10.9 (the heart and its laurels are the module's, clear inside the tympanum); the back's plank door under a round
	# head in a marble surround with a gold keystone; the round marble chimney tower on a square base at the +x back
	# corner (the warm room's), gold bands, a moulded cap and a pot. Windows are ours (`Window_Palace`), the walls whole
	# behind them (window_cut opens them). No rivets: marble and gold have none.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	PL, CAP = 0.9, 1.05  # the plinth's top, its cap's (the pilasters' foot)
	ENT = 5.7  # the entablature's foot (cl_entablature: 1.35 high, to 7.05)
	TOPE, PAR, DECK = ENT + 1.35, 7.55, 7.7  # the cornice's top; the attic parapet's; its cap's (the module's crest)
	A, SP, R = 3.85, 3.85, 1.5  # the great arch: half its width, its spring, its rise (crown 5.35, the archivolt to 5.68)
	PE, AP = 6.4, 10.9  # the pediment: half its base on the cornice, its apex
	pitch = (AP - TOPE) / PE
	drop = 0.35 * math.sqrt(1 + pitch * pitch)
	ZP = Z0 + 0.6  # the pediment's roof ends here, in front of the egg's drum (r 4.65 at z 25.5)
	MP, MW = 5.35, 1.2  # the frontispiece's pilasters: their middle and width
	JOINT = 1.15  # the marble's course lines (landmark-build 29: a smooth stone field reads as plaster)
	DW, DS = 1.3, 2.4  # the back door: half its width, its spring (a round head to 3.7)
	TX, TZ, TBX, TBZ = 14.3, 29.5, 2.1, 2.0  # the tower's middle and its base's half sizes (x 12.2..16.4, z 27.5..31.5)
	TB = 5.6  # the tower base's top
	beam, gold = body["Beam"], body["Gold"]

	def win(u, v, sx, sy):
		# where ours (Window_Palace, its frame 3.2 x 3.0 at scale 1, held at its middle) stands: no course line there
		return (u - 1.6 * sx - 0.1, u + 1.6 * sx + 0.1, v - 1.5 * sy - 0.1, v + 1.5 * sy + 0.1)

	def joints(t, u0, u1, v0, v1, holes=()):
		v = v0 + JOINT
		while v < v1 - 0.3:
			cuts = sorted((a, b) for a, b, c, d in holes if c - 0.05 < v + 0.08 and v < d + 0.05) + [(u1, u1)]
			a = u0
			for ha, hb in cuts:
				if ha - a > 0.4:
					lbox(t["Stone"], a, ha, v, v + 0.08, -0.05, 0.04)
				a = max(a, hb)
			v += JOINT

	def plinth(t, u0, u1, deep=0.3):
		courses(t["Stone"], u0, u1, 0, PL, -0.05, deep, 1, 2.0, blk=pblock)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, PL, CAP, -0.05, deep + 0.08, 0.04)

	def pilaster(t, u, w=0.8, v1=ENT, n1=0.3):
		cl_pilaster(t, u, CAP, v1, w, n1, True)

	def attic(t, u0, u1):
		# the attic parapet over the cornice, its moulded cap with a gold line under it
		lbox(t["Wall"], u0, u1, TOPE, PAR, -T, 0)
		lbox(t["Gold"], u0, u1, PAR - 0.12, PAR - 0.04, -0.05, 0.08)
		lbox(t["Beam"], u0 - 0.1, u1 + 0.1, PAR, DECK, -0.05, 0.3, 0.03)

	# THE FRONT: marble round the great arch, the plinth, the impost pilasters, the archivolt in gold, the frontispiece's
	# broad pilasters, the wings' pilasters and windows (ours), the entablature (out over the frontispiece), the wings'
	# attic, the pediment's field and its raking cornices
	wx = 7.78  # the wing windows' middle (between the frontispiece's pilaster, 5.95, and the wing's, 9.6)
	fwins = [win(s * wx, 3.3, 1.0, 1.4) for s in (-1, 1)]
	t = mk()
	arch_core(t["Wall"], 0, A, SP, R, -HW, HW, 0, TOPE)
	joints(t, -HW, HW, CAP, ENT, [(-A - 0.75, A + 0.75, 0, ENT)] + fwins)
	for s in (-1, 1):
		a, b = sorted((s * A, s * (HW + 0.3)))
		plinth(t, a, b)
		cl_pilaster(t, s * (A + 0.35), CAP, SP + 0.15, 0.6, 0.25, True)
		pilaster(t, s * MP, MW, ENT, 0.4)
		for u in (10.0, 11.75):
			pilaster(t, s * u)
		a, b = sorted((s * 6.3, s * (HW + 0.3)))
		cl_entablature(t, a, b, ENT, 0.0, 1.1, 0.0)
		a, b = sorted((s * 6.4, s * HW))
		attic(t, a, b)
	ring_band(t["Beam"], A, SP, R, 0.0, 0.22, -T - 0.1, 0.25)
	ring_band(t["Gold"], A, SP, R, 0.22, 0.33, -T, 0.2)
	cl_entablature(t, -6.3, 6.3, ENT, 0.45, 1.1, 0.0)
	ux = (AP - drop - TOPE) / pitch
	G.prism(t["Wall"], [(-ux, TOPE), (ux, TOPE), (0, AP - drop)], -T, 0.0)
	for s in (-1, 1):
		# (the raking cornice flush under the slab, its foot on the entablature's cornice; a gold line under it)
		ua = (AP - drop - 0.45 - TOPE) / pitch
		G.bar(t["Beam"], (s * ua, 0.55, TOPE + 0.225), (0, 0.55, AP - drop - 0.225), 1.1, 0.45)
		ub = (AP - drop - 0.57 - TOPE) / pitch
		G.bar(t["Gold"], (s * ub, 0.57, TOPE + 0.06), (0, 0.57, AP - drop - 0.51), 1.14, 0.12)
	Face(0, 0, -Z0).put(body, t)

	# THE SIDES (left +x u = z - ZC, right -x u = ZC - z): whole marble walls, a big window in the front bay and a small
	# one in the back bay (the +x side's back bay is behind the tower), the plinth, pilasters at the corners and between the
	# bays, the entablature, the attic
	PZ = (Z0 + 0.45, Z0 + 6.9, Z1 - 0.45)  # the pilasters' z
	for ang, ox, sg in ((-math.pi / 2, HW, 1), (math.pi / 2, -HW, -1)):
		t = mk()
		lbox(t["Wall"], -e, e, 0, TOPE, -T, 0)
		holes = [win(sg * (Z0 + 3.68 - ZC), 3.3, 1.0, 1.4)]
		if sg < 0:
			holes.append(win(sg * (Z0 + 8.7 - ZC), 2.9, 0.62, 1.0))
		joints(t, -e, e, CAP, ENT, holes)
		plinth(t, -e - 0.3, e + 0.3)
		for z in PZ:
			pilaster(t, sg * (z - ZC))
		cl_entablature(t, -e - 0.3, e + 0.3, ENT, 0.0, 1.1, 0.0)
		attic(t, -e, e)
		Face(ang, ox, -ZC).put(body, t)

	# THE BACK: the wall, its plinth broken at the door, pilasters at the corners and the middle block's edges, five
	# windows' bays (ours), the entablature, the attic; the door's plank leaves shut under a round head in a moulded marble
	# surround, a gold keystone and rings
	bwins = [win(s * u, 2.85, 0.56, 0.95) for s in (-1, 1) for u in (3.5, 7.35, 10.0)]
	t = mk()
	lbox(t["Wall"], -HW, HW, 0, TOPE, -T, 0)
	joints(t, -HW, HW, CAP, ENT, bwins + [(-DW - 0.6, DW + 0.6, 0, DS + DW + 0.9)])
	plinth(t, -HW - 0.3, -DW - 0.6)
	plinth(t, DW + 0.6, HW + 0.3)
	for s in (-1, 1):
		for u in (5.6, 11.75):
			pilaster(t, s * u)
	cl_entablature(t, -HW - 0.3, HW + 0.3, ENT, 0.0, 1.1, 0.0)
	attic(t, -HW, HW)
	for i in range(6):
		ua, ub = -DW + i * DW / 3, -DW + (i + 1) * DW / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = DS + math.sqrt(max(0.0, DW * DW - u_in * u_in))
		lbox(t["Shutters"], ua + 0.02, ub - 0.02, 0.25, top_v, 0.0, 0.1 + (0.04 if i % 2 else 0.0))
	for s in (-1, 1):
		a, b = sorted((s * DW, s * (DW + 0.45)))
		lbox(t["Beam"], a, b, 0.25, DS, -0.02, 0.32, 0.03)
		ring(t["Gold"], (s * 0.32, 0.16, 1.7), 0.2, 0.045)
	ring_band(t["Beam"], DW, DS, DW, 0.0, 0.45, -0.02, 0.32, n=16)
	ring_band(t["Gold"], DW, DS, DW, 0.45, 0.55, -0.02, 0.24, n=16)
	G.prism(t["Gold"], [(-0.24, DS + DW + 0.05), (0.24, DS + DW + 0.05), (0.34, DS + DW + 0.6),
		(-0.34, DS + DW + 0.6)], -0.02, 0.4)
	Face(math.pi, 0, -Z1).put(body, t)

	# THE PEDIMENT'S ROOF: two marble slabs from the front's overhang back to ZP, a gold fascia on their front ends, a gold
	# roll on the ridge, gold balls at the apex and the eaves; its back gable over the deck
	PY = AP - pitch * PE
	for s in (-1, 1):
		G.prism(beam, [(0, AP), (s * PE, PY), (s * PE, PY - drop), (0, AP - drop)], -ZP, -(Z0 - 1.15))
		G.bar(gold, (s * PE, -(Z0 - 1.18), PY - drop / 2), (0, -(Z0 - 1.18), AP - drop / 2), 0.07, drop + 0.08)
		G.ball(gold, (s * (PE - 0.1), -(Z0 - 0.8), PY + 0.3), 0.26, 8, 5)
	roll(gold, (0, -(Z0 - 1.2), AP + 0.08), (0, -ZP, AP + 0.08), 0.16)
	G.ball(gold, (0, -(Z0 - 1.0), AP + 0.4), 0.32, 8, 5)
	t = mk()
	u8 = (AP - drop - DECK) / pitch
	G.prism(t["Wall"], [(-u8, DECK - 0.1), (u8, DECK - 0.1), (0, AP - drop)], -T, 0.0)
	Face(math.pi, 0, -ZP).put(body, t)

	# THE DECK the parapets stand round (the egg's drum, the wing domes and the pipes' saddles stand on it)
	mbox(beam, -HW + 0.05, HW - 0.05, PAR - 0.3, PAR, Z0 + 0.05, Z1 - 0.05)

	# THE TOWER at the +x back corner (the warm room's chimney): a square marble base on the plinth with corner pilasters
	# and a small cornice (the module's windows in its front and outer side), a round shaft narrowing a little with
	# course lines and two gold bands, a moulded cap with a gold ring, a pot
	mbox(body["Wall"], 12.2, TX + TBX, 0, TB - 0.3, TZ - TBX + 0.1, TZ + TBZ)
	for F, half in ((Face(0, TX, -(TZ - TBZ)), TBX), (Face(-math.pi / 2, TX + TBX, -TZ), TBZ),
			(Face(math.pi, TX, -(TZ + TBZ)), TBX)):
		t = mk()
		plinth(t, -half - 0.05, half + 0.05)
		for s in (-1, 1):
			cl_pilaster(t, s * (half - 0.35), CAP, TB - 0.7, 0.6, 0.25, True)
		lbox(t["Beam"], -half - 0.05, half + 0.05, TB - 0.7, TB - 0.4, -0.05, 0.25, 0.03)
		lbox(t["Gold"], -half - 0.05, half + 0.05, TB - 0.4, TB - 0.3, -0.05, 0.3)
		lbox(t["Beam"], -half - 0.15, half + 0.15, TB - 0.3, TB, -0.05, 0.45, 0.04)
		joints(t, -half + 0.7, half - 0.7, CAP, TB - 0.7, [win(0, 2.9, 0.55, 0.95)])
		F.put(body, t)
	mbox(beam, 12.2, TX + TBX + 0.15, TB - 0.05, TB, TZ - TBZ - 0.15, TZ + TBZ + 0.15)
	X, Y = TX, -TZ
	SD = 16
	y_lo, y_hi = TB, 11.3

	def r_at(y):
		return 1.55 - 0.15 * (y - y_lo) / (y_hi - y_lo)

	G.lat(body["Wall"], [(1.75, y_lo), (1.75, y_lo + 0.25), (1.55, y_lo + 0.4), (r_at(y_hi), y_hi)], SD, X, Y)
	bands = (7.3, 10.2)
	y = y_lo + 1.2
	while y < y_hi - 0.4:
		if all(abs(y - yb) > 0.5 for yb in bands):
			r = r_at(y)
			G.lat(beam, [(r - 0.01, y), (r + 0.04, y + 0.01), (r + 0.04, y + 0.08), (r - 0.01, y + 0.09)], SD, X, Y)
		y += 1.1
	for yb in bands:
		r = r_at(yb)
		G.lat(gold, [(r - 0.02, yb - 0.22), (r + 0.14, yb - 0.17), (r + 0.14, yb + 0.17), (r - 0.02, yb + 0.22)], SD, X, Y)
	r = r_at(y_hi)
	G.lat(beam, [(r - 0.02, y_hi), (r + 0.15, y_hi + 0.1), (r + 0.15, y_hi + 0.3), (1.85, y_hi + 0.55), (1.85, y_hi + 0.75)],
		SD, X, Y)
	G.lat(gold, [(1.85, y_hi + 0.75), (1.9, y_hi + 0.8), (1.9, y_hi + 0.95), (1.7, y_hi + 1.0)], SD, X, Y)
	G.lat(beam, [(1.7, y_hi + 1.0), (0.95, y_hi + 1.05), (0.9, y_hi + 1.6), (1.05, y_hi + 1.7), (1.05, y_hi + 1.85),
		(0.7, y_hi + 1.85), (0.7, y_hi + 1.3)], SD, X, Y)

	# the floor where the module's pad does not reach
	mbox(body["Stone"], -HW + T, HW - T, 0, 0.24, Z0, Z1 - T)


def breeding_set(era):
	# every model of one era: the body, and the pieces a level switches (era 1's open truss, closed gable, lean-to and
	# chimney; era 2's right wing; era 3's roof on the stone hall, or its jettied storey under that roof)
	if era in BREEDING:
		return BREEDING[era]
	hw, wall_h, rise = B_LOOK[era]
	Z0, Z1 = B_Z0, B_Z1
	ZC, top, e = (Z0 + Z1) / 2, BF + wall_h, (Z1 - Z0) / 2
	rz0, rz1 = Z0 + 1.2, Z1 - 0.5  # the side rooms' front and back
	rzm, re = (rz0 + rz1) / 2, (rz1 - rz0) / 2

	paint = B_PAINT[era]
	alias, first = {}, {}
	for k in B_FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in B_FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in B_FIELDS}

	parts = {k: mk() for k in B_NAMES}
	body = parts["body"]
	beam, board = body["Beam"], body["Board"]
	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	sides = ((1, Face(-math.pi / 2, hw, -ZC)), (-1, Face(math.pi / 2, -hw, -ZC)))  # (a side's u is s * (z - ZC))

	def room_faces(xa, xb):
		# a side room's front (u = x), outer side (u = s * (z - rzm)) and back (u = -x): it stands from the hall's
		# wall xa out to xb
		s = 1 if xb > xa else -1
		return Face(0, 0, -rz0), Face(-s * math.pi / 2, xb, -rzm), Face(math.pi, 0, -rz1)

	def room_roof(dst, cx, half, y, slot="Wall"):
		# a side room's own front-gabled roof, with its two gables
		p, d, r = gable_roof(dst, mk, cx, half, y, rz0, rz1, half * 0.85, 0.5)
		for F in (Face(0, cx, -rz0), Face(math.pi, cx, -rz1)):
			t = mk()
			gable_wall(t, half, y, p, d, r, slot, rail=False, struts=False)
			if slot == "Wall":
				rafter_pair(t["Beam"], p, y, r, d)
			F.put(dst, t)

	if era == 1:
		# A HAY BARN, measured on breeding_views_era1.webp with a pixel grid (0.04 stud a pixel: the front's 360 px
		# between the corner posts' faces are hw * 2 + 0.4; docs/areas/village-v2/breeding-remodel.md): the whole front
		# open between two jamb posts under a tie beam on knee braces, a corner post beside each; half-timbered sides and
		# back (planks to a rail, plaster, a middle rail, braces up from the corners, the plate), the back's plank door
		# between two studs that run up to the rafters, four tiers of straw like a beehive, the warm room on the left
		# wall (+x) with its fieldstone chimney. The frame is the Garden's standard (landmark-build items 21, 22, 24, 25):
		# ONE post a corner, which both walls run into, joints cut tight, the faces stepped by rank (tie beams, plates,
		# sills and rafters proudest, then rails, then posts and studs, the braces and struts deepest and thinnest),
		# rivets only in the gables (dark iron, the Granary's head at this scale: 0.31 in the game)
		stone = body["Stone"]
		FM = 0.32  # the main timbers' face out of the wall (RANK_FACE): the rails', the posts' (B1F) and the braces' after
		FR, B1F, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
		PIN, PDEEP, JIN = 6.0, 1.0, 4.68  # a corner post's inner x and depth; a jamb's inner x
		POUT = hw + B1F
		PADC, PADJ = BF + 1.05, BF + 0.8  # the corner pads' top, the jambs' (and the middle posts')
		FT0, FT1 = BF + 7.5, BF + 8.25  # the front tie beam, on the jambs
		BT0 = top - 0.7  # the back tie beam's underside (the side plates' is top - 0.4)
		RAIL0, RAIL1, MID0, MID1 = BF + 1.95, BF + 2.3, BF + 4.45, BF + 5.0
		PITCH = 0.76  # (37 degrees, the front's rafters)
		RK = 0.8 * math.sqrt(1 + PITCH * PITCH)  # a rafter's depth, plumb
		V9 = BF + 11.3  # the third tier's straw closes over the gables there
		SU = e - PDEEP  # the side walls' ends, at the corner posts
		KS = top + 0.85  # where the back truss's struts meet its king post

		def rbot(u):
			# a rafter's underside: it seats on the corner post's inner top corner
			return top + PITCH * (PIN - abs(u))

		def rmid(u):
			return rbot(u) + RK / 2

		def under(s):
			return cut_line((s * PIN, top), -s * PITCH, -1)

		def um(y):
			# where a rafter's middle line stands at the height y
			return PIN - (y - top - RK / 2) / PITCH

		def nail(t, u, v, n=FM):
			# a joint's rivet, its foot just in the face of the timber it is in (a tie beam's or a rafter's unless told;
			# the Granary's era-1 head: 0.14 at 2.2, here 2.3)
			rivet(t, u, v, n - 0.01, 0.135, "Iron")

		def brace(t, a, b, w, cuts):
			# a brace from a to b (u, v: where its middle line meets the timbers it stops on), its ends cut on them, its
			# face the deepest
			du, dv = b[0] - a[0], b[1] - a[1]
			member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, -0.25, FB, cuts)

		def runs(t, spans, v0, v1, n1=FR, n0=-0.62):
			# rails (sills and plates are given FM)
			for u0, u1 in spans:
				lbox(t["Beam"], u0, u1, v0, v1, n0, n1, 0.04)

		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				# each corner: one post on its stone pad, to the plate
				mbox(stone, s * (PIN + 0.04), s * (POUT + 0.15), BF, PADC, zf - d * (B1F + 0.15), zf + d * (PDEEP + 0.15), 0.08)
				mbox(beam, s * PIN, s * POUT, PADC, top, zf - d * B1F, zf + d * PDEEP, 0.06)
			# the front's jambs on their pads
			mbox(stone, s * (JIN - 0.05), s * (PIN - 0.03), BF, PADJ, Z0 - B1F - 0.15, Z0 + PDEEP + 0.15, 0.08)

		def b1_gable(t, closed, back=False):
			# a gable on its tie beam: rafters seated on the corner posts, the studs from the tie (the back's from the
			# sill) cut to the rafters' undersides, all running up into the third tier's straw. Its rivets: in the tie
			# beam's middle under each stud, and in each rafter where the stud's middle line crosses the rafter's
			bm = t["Beam"]
			y0, tm, su = (top, (BT0 + top) / 2, 2.5) if back else (FT1, (FT0 + FT1) / 2, 2.75)
			if closed:
				plate(t["Wall"], [(-um(y0), y0), (um(y0), y0), (um(V9), V9), (-um(V9), V9)], -T, 0)
			for s in (-1, 1):
				member(bm, (s * (POUT + 0.6), rmid(POUT + 0.6)), (0, rmid(0)), 0.8, -0.25, FM,
					(cut_u(s * POUT, -s), cut_u(0, s), cut_v(top, 1), cut_v(V9, -1)))
				if not back:
					member(bm, (s * su, y0 - 0.3), (s * su, rmid(su) + 1), 0.55, -0.06, B1F, (cut_v(y0, 1), under(s)))
				nail(t, s * su, tm)
				nail(t, s * su, rmid(su))

		# the front: the jamb posts to the tie beam (beside the corner posts, cut on the rafters), knee braces into the
		# beam; nothing else, the whole front open
		t = mk()
		for s in (-1, 1):
			ju = (JIN + PIN) / 2
			member(t["Beam"], (s * ju, PADJ - 0.3), (s * ju, FT1 + 1), PIN - JIN, -PDEEP, B1F,
				(cut_v(PADJ, 1), cut_v(FT0, -1), under(s)))
			brace(t, (s * JIN, BF + 5.36), (s * 2.4, FT0), 0.4, (cut_u(s * JIN, -s), cut_v(FT0, -1)))
		member(t["Beam"], (-PIN, (FT0 + FT1) / 2), (PIN, (FT0 + FT1) / 2), FT1 - FT0, -0.6, FM, (under(-1), under(1)))
		front.put(body, t)
		# the sides: a sill between the pads, planks to the rail, plaster to the plate, a middle rail, a middle post,
		# braces rising from the corner posts to the plate (the right wall's two windows are the game's)
		for s, F in sides:
			t = mk()
			lbox(t["Stone"], -0.65, 0.65, BF, PADJ, -0.75, B1F + 0.15, 0.08)
			runs(t, ((-SU, -0.65), (0.65, SU)), BF, BF + 0.4, FM)
			for u0, u1 in ((-SU, -0.45), (0.45, SU)):
				planks(t["Lower"], u0, u1, BF + 0.4, RAIL0)
			runs(t, ((-SU, -0.45), (0.45, SU)), RAIL0, RAIL1)
			runs(t, ((-SU, -0.45), (0.45, SU)), MID0, MID1)
			wall(t["Wall"], -SU, SU, RAIL0, top - 0.4)
			lbox(t["Beam"], -SU, SU, top - 0.4, top, -0.66, FM, 0.05)
			lbox(t["Beam"], -0.45, 0.45, PADJ, top - 0.4, -0.62, B1F, 0.05)
			for d in (1, -1):
				u = -d * SU
				brace(t, (u, MID1), (u + d * 1.7, top - 0.4), 0.38, (cut_u(u, d), cut_v(MID1, 1), cut_v(top - 0.4, -1)))
			F.put(body, t)
		# the back: the tie beam between the corner posts, two studs from the sill to the rafters, the plank door between
		# them, planks to the rail, plaster, the middle rail, braces from the corners; its gable's king post and the two
		# struts from its foot to the studs' heads (the two windows are the game's)
		t = mk()
		bm = t["Beam"]
		lbox(bm, -PIN, PIN, BT0, top, -0.62, FM, 0.05)
		for s in (-1, 1):
			member(bm, (s * 2.5, BF - 0.3), (s * 2.5, 14), 0.7, -0.62, B1F, (cut_v(BF, 1), under(s)))
			outer, inner = sorted((s * 2.85, s * PIN)), sorted((s * 1.28, s * 2.15))
			runs(t, (outer,), BF, BF + 0.4, FM)
			planks(t["Lower"], outer[0], outer[1], BF + 0.4, RAIL0)
			planks(t["Lower"], inner[0], inner[1], BF, RAIL0)
			runs(t, (outer, inner), RAIL0, RAIL1)
			runs(t, (outer,), MID0, MID1)
			brace(t, (s * PIN, MID1), (s * (PIN - 1.7), BT0), 0.38, (cut_u(s * PIN, -s), cut_v(MID1, 1), cut_v(BT0, -1)))
			lbox(bm, s * 0.98, s * 1.28, BF, BF + 3.7, -0.62, B1F, 0.05)  # (the door's jamb)
			member(bm, (0, KS), (s * 2.5, rmid(2.5)), 0.34, -0.06, FB, (cut_u(s * 0.25, s), cut_u(s * 2.15, -s), under(s)))
		runs(t, ((-2.15, 2.15),), MID0, MID1)
		lbox(bm, -1.28, 1.28, BF + 3.7, MID0, -0.62, FR, 0.05)  # (the door's head, under the rail)
		wall(t["Wall"], -PIN, PIN, RAIL0, BT0, [(-1.28, 1.28, RAIL0, MID0)])
		lbox(t["Lower"], -0.98, 0.98, BF, BF + 3.7, -0.3, -0.02)
		for i in range(4):
			lbox(t["Lower"], -0.98 + i * 0.49 + 0.02, -0.98 + (i + 1) * 0.49 - 0.02, BF, BF + 3.68, -0.1, 0.06 if i % 2 else 0.02)
		for v0 in (BF + 0.8, BF + 2.8):
			lbox(t["Board"], -0.92, 0.92, v0, v0 + 0.4, 0.0, 0.16, 0.03)
		ring(t["Gold"], (0.62, 0.12, BF + 1.9), 0.13, 0.05)
		member(bm, (0, top - 0.3), (0, V9 + 1), 0.5, -0.06, B1F, (cut_v(top, 1), cut_v(V9, -1)))
		nail(t, 0, (BT0 + top) / 2)  # (the king post on the tie beam)
		nail(t, 0, KS, B1F)  # (the struts' feet on the king post: one for both, in the king post's face)
		b1_gable(t, True, back=True)
		back.put(body, t)

		def gable_cut(y):
			# the straw laps onto the rafters' outer edge (the rivets on their middle lines show)
			return max(0.0, PIN - (max(y, top) + straw_seat(RK) - top - RK) / PITCH)

		# (each tier fitted to the sheet's outline, front and side: it swells, then turns in under the next one, whose
		# fringe stands 0.2 to 0.3 proud of it; the lower two stop at the gables' rafters, the third runs on across the
		# gables, the fourth closes round the crown where the game's nest and egg sit)
		roof = body["Roof"]
		straw_tier(roof, ZC, BF + 7.2, BF + 9.5, (8.8, 6.44), (e + 0.9, e), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, BF + 9.1, BF + 11.3, (7.28, 4.72), (e + 0.4, e + 0.1), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, BF + 10.9, BF + 12.4, (5.6, 3.52), (e + 0.5, e - 1.58), 1.5)
		straw_tier(roof, ZC, BF + 12.0, BF + 12.8, (4.6, 3.0), (e - 0.5, e - 1.6), 2.0, crown=BF + 13.05)
		# the open truss of the first levels (its king post on the tie beam), then the plaster gable that closes it (the
		# heart hangs on it)
		t = mk()
		b1_gable(t, False)
		member(t["Beam"], (0, FT1 - 0.3), (0, V9 + 1), 0.5, -0.06, B1F, (cut_v(FT1, 1), cut_v(V9, -1)))
		nail(t, 0, (FT0 + FT1) / 2)
		front.put(parts["truss"], t)
		t = mk()
		b1_gable(t, True)
		front.put(parts["gable"], t)
		# the warm room along the left wall (the game's level 3): one post a corner on its pad, planks, a rail, plaster to
		# its plate and up to its straw, two courses of straw falling from under the hall's first tier (no rivets: it is
		# wall, not gable; its four windows are the game's)
		ln = parts["lean"]
		x1, x2 = hw, hw + 6.4
		LP0, LP1 = BF + 4.0, BF + 4.4

		def lroof(x):
			return BF + 7.2 - 0.37 * (x - x1)

		def lunder(x):
			return lroof(x) - 0.64

		for zf, d in ((rz0, 1), (rz1, -1)):
			mbox(ln["Stone"], x2 - 1.1, x2 + 0.35, BF, PADJ, zf - d * 0.35, zf + d * 1.15, 0.08)
			mbox(ln["Beam"], x2 - 1.0, x2 + B1F, PADJ, LP1, zf - d * B1F, zf + d * 1.0, 0.06)
		F0, F1, F2 = room_faces(x1, x2)
		for F, k in ((F0, 1), (F2, -1)):
			t = mk()
			ua, ub = sorted((k * x1, k * (x2 - 1.0)))
			runs(t, ((ua, ub),), BF, BF + 0.4, FM)
			planks(t["Lower"], ua, ub, BF + 0.4, RAIL0)
			runs(t, ((ua, ub),), RAIL0, RAIL1)
			runs(t, ((ua, ub),), LP0, LP1, FM)
			plate(t["Wall"], [(k * x1, RAIL0), (k * x2, RAIL0), (k * x2, lunder(x2)), (k * x1, lunder(x1))], -T, 0)
			lbox(t["Beam"], k * 10.8, k * 11.6, BF + 0.4, LP0, -0.62, B1F, 0.05)
			F.put(ln, t)
		t = mk()
		ua, ub = -(re - 1.0), re - 1.0
		runs(t, ((ua, ub),), BF, BF + 0.4, FM)
		planks(t["Lower"], ua, ub, BF + 0.4, RAIL0)
		runs(t, ((ua, ub),), RAIL0, RAIL1)
		wall(t["Wall"], ua, ub, RAIL0, LP0)
		runs(t, ((ua, ub),), LP0, LP1, FM)
		mu = 25.4 - rzm
		lbox(t["Beam"], mu - 0.4, mu + 0.4, BF + 0.4, LP0, -0.62, B1F, 0.05)
		F1.put(ln, t)
		straw_lean(ln["Roof"], x2 + 0.6, lroof(x2 + 0.6), x1 + 0.05, lroof(x1 + 0.05), rz0 - 0.6, rz1 + 0.6)
		# the fieldstone chimney through that roof, stepped in as drawn, an iron pot on its cap stone
		ch = parts["chimney"]
		cx = hw + 3.9
		stone_stack(ch, mk, "Stone", cx, ZC, 3.8, BF, BF + 8.76, 1.1)
		stone_stack(ch, mk, "Stone", cx, ZC, 3.3, BF + 8.76, BF + 11.8, 1.0)
		stone_stack(ch, mk, "Stone", cx, ZC, 3.5, BF + 11.8, BF + 12.64, 0.84)
		G.lat(ch["Iron"], [(1.0, BF + 12.6), (1.0, BF + 13.2), (0.72, BF + 13.2), (0.72, BF + 12.9)], 12, cx, -ZC)
	elif era == 2:
		# A TIMBER HALL UNDER ONE BIG TILED GABLE, measured on breeding_views_era2.webp with a pixel grid (0.026 stud a
		# pixel: the front's 430 px between the hall's corner posts are hw * 2; docs/areas/village-v2/breeding-remodel.md,
		# "Era 2"): ONE wide arch open in the front between coral piers under a ring of coral timber and a tie beam, a plaster
		# gable with its heart over it, a plank door in an arch of bricks between two windows at the back, the brick stove
		# room on the left wall under its own gently sloping tiles with a brick chimney, the little right wing beside it.
		# The standard of the Granary, Kitchen and Garden (landmark-build items 21, 22, 24, 25, 27): the roof is `tile_roof` /
		# `verge_tiles` / `ridge_rolls` (TILE), the timbers stand by rank (plates, ties, sills, the arch ring and the
		# gable's rafters FM the proudest, rails, posts, braces the deepest), rivets are dark iron and only in the gable's
		# framing, and every gable has a main rafter FLUSH under the slab from the apex to the eave's end, each stud cut on
		# its underside. The sheet's four views disagree in scale (the hall's wall is 9.4 high in the front, 7.1 in the
		# back; its depth 17.8 in the sides): heights are their mean, the depth the owner's.
		roof, stone, low, brown = body["Roof"], body["Stone"], body["Lower"], body["Shutters"]
		P, TH, RW, XE = 0.75, 0.4, 0.5, hw + 1.3  # the roof's pitch (the front's rafters, laid over the render), its slab, a rafter, the eave
		FM = 0.40  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		hy = math.hypot(1, P)
		A = top + 0.1 + P * hw  # the slab's underside at the ridge (it is 0.1 over the wall's top at the gable's foot)
		RID = A + TH * hy
		EY = RID - P * XE
		DA = RW * hy  # a rafter's depth, plumb
		UE = XE - 0.05  # (the rafters run to the eave's end)
		PAD = BF + 0.75
		AW, SPR, AR, RING = 5.3, BF + 4.4, 2.0, 0.8  # the arch's half width, spring and rise; its ring
		SG = 3.0  # the front gable's studs
		BX = 2.5  # the back's studs beside the door
		DW, DSP = 1.25, BF + 2.8  # the back door's half width and its spring (a round arch)

		def bx(m, x0, x1, y0, y1, z0, z1, ch=0.0):
			mbox(m, min(x0, x1), max(x0, x1), y0, y1, min(z0, z1), max(z0, z1), ch)

		def flare(x):
			# how far a verge stands out of its gable: 0.15 at the ridge, 0.9 at the eave
			return 0.15 + 0.75 * min(1.0, abs(x) / XE)

		def rm(u):
			# the rafter's middle line: the rivets' height
			return A - DA / 2 - P * abs(u)

		# the roof: one pitch a side from the ridge roll to an eave that kicks out over the walls
		for s in (-1, 1):
			tile_roof(roof, "z", (s * XE, EY), (0, RID), Z0 - 1.0, Z1 + 1.0, TH, cut=lambda x: Z1 + flare(x),
				cut0=lambda x: Z0 - flare(x))
			for sz in (-1, 1):
				zf = lambda x, sz=sz: (Z0 - flare(x) + 0.3) if sz < 0 else (Z1 + flare(x) - 0.3)
				verge_tiles(roof, (s * (XE + 0.05), EY, zf(XE)), (0, RID, zf(0)), off=(s * P * 0.3 / hy, 0.3 / hy, 0))
		ridge_rolls(roof, (0, RID + 0.2, Z0 - 0.4), (0, RID + 0.2, Z1 + 0.4))

		# the hall's four corners: a post on its pad, proud of both walls (the front pair brown as the sheet draws them)
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				bx(beam, s * (hw - 1.15), s * (hw + 0.4), BF, PAD, zf - d * 0.4, zf + d * 1.1, 0.06)
				bx(brown if d > 0 else beam, s * (hw - 1.0), s * (hw + FP), PAD, top - 0.4, zf - d * FP, zf + d * 0.9, 0.05)

		def gable(t, front):
			# the plaster under the roof, its two main rafters, the studs cut on their underside, an iron head on each joint
			bm, wl = t["Beam"], t["Wall"]
			plate(wl, [(-hw, top), (hw, top), (hw, top + 0.1), (0, A), (-hw, top + 0.1)], -T, 0)
			for s in (-1, 1):
				plate(bm, [(0, A), (s * UE, A - P * UE), (s * UE, A - P * UE - DA), (0, A - DA)], -0.06, FM)
			under = (cut_line((0, A - DA), -P, -1), cut_line((0, A - DA), P, -1))
			bolt = lambda u, v, n: rivet(t, u, v, n - 0.01, 0.135, "Iron")
			bolt(0, rm(0), FM)  # (the apex)
			if front:
				# the tie beam over the arch, its ends cut on the rafters' lower edge; two studs from it to the rafters
				tm = top + 0.025
				member(bm, (-hw - 1.5, tm), (hw + 1.5, tm), 0.85, -0.06, FM, under)
				for s in (-1, 1):
					member(bm, (s * SG, top), (s * SG, A - 1.0), 0.48, -0.06, FP, (cut_v(top + 0.45, 1),) + under)
					bolt(s * SG, rm(SG), FM)  # (the stud's head on the rafter)
					bolt(s * SG, tm, FM)  # (its foot on the tie beam)
			else:
				# the back: a king stud from the plate to the apex
				member(bm, (0, top - 0.3), (0, A), 0.5, -0.06, FP, (cut_v(top, 1),) + under)
				bolt(0, top - 0.45, FM)  # (its foot on the plate)

		# the front: the arch (piers on pads, a ring with its keystone), the plate from the pier to the corner post
		t = mk()
		bm = t["Beam"]
		arch_wall(t["Wall"], AW, hw, SPR, AR, BF, top)
		ring_band(bm, AW, SPR, AR, -0.05, RING, -0.1, FM)
		for s in (-1, 1):
			lbox(bm, s * (AW - 0.09), s * (AW + RING + 0.3), BF, PAD, -0.14, FM, 0.05)  # (the pad: a sill, a main timber)
			lbox(bm, s * AW, s * (AW + RING), PAD, SPR, -0.1, FP, 0.04)
			lbox(bm, s * AW, s * (hw + 0.25), top - 0.4, top, -0.1, FM, 0.04)
			lbox(bm, s * (AW + RING + 0.3), s * (hw - 1.0), BF, BF + 0.5, -0.1, FR, 0.04)  # (the skirting to the corner)
		lbox(bm, -0.45, 0.45, SPR + AR - 0.05, SPR + AR + RING + 0.05, FM - 0.02, FM + 0.1, 0.03)  # (the keystone)
		gable(t, True)
		front.put(body, t)
		# the sides: the plaster, a sill and the plate on it (the rooms stand against them)
		for s, F in sides:
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -e, e, BF, top)
			lbox(bm, -e - 0.25, e + 0.25, top - 0.4, top, -0.1, FM, 0.04)
			lbox(bm, -(e - 1.0), e - 1.0, BF, BF + 0.7, -0.08, FM, 0.04)
			F.put(body, t)
		# the back: plaster, the plate (a main timber), two studs beside the door, a skirting; the door a round arch of
		# planks in a ring of bricks with a gold knob (the two windows, with their sills, and the gable's are the game's)
		t = mk()
		bm, low, brown = t["Beam"], t["Lower"], t["Shutters"]
		wall(t["Wall"], -hw, hw, BF, top)
		lbox(bm, -(hw + 0.25), hw + 0.25, top - 0.9, top, -0.1, FM, 0.04)
		for s in (-1, 1):
			lbox(bm, s * (BX - 0.28), s * (BX + 0.28), BF + 0.6, top - 0.9, -0.08, FP, 0.04)
			lbox(bm, s * (BX - 0.45), s * (BX + 0.45), BF, BF + 0.6, -0.1, FM, 0.04)  # (the stud's pad)
			lbox(low, s * (BX + 0.45), s * (hw - 1.0), BF, BF + 0.6, -0.06, 0.1, 0.04)
			# (a sill under each of the game's windows)
			lbox(t["Frame"], s * 4.8 - 1.35, s * 4.8 + 1.35, BF + 2.5, BF + 2.85, -0.05, 0.3, 0.05)
		arc = [(DW * math.cos(a * math.pi / 8), DSP + DW * math.sin(a * math.pi / 8)) for a in range(9)]
		G.prism(brown, [(-DW, BF), (DW, BF)] + arc, -0.1, 0.06)
		for u in (-0.62, 0.0, 0.62):
			lbox(brown, u - 0.03, u + 0.03, BF + 0.1, BF + 2.8, 0.05, 0.12)
		for v in (BF + 0.9, BF + 2.2):
			lbox(brown, -DW + 0.1, DW - 0.1, v, v + 0.24, 0.05, 0.16, 0.03)
		ring_band(low, DW, DSP, DW, 0.0, 0.5, -0.06, 0.2)
		for s in (-1, 1):
			lbox(low, s * DW, s * (DW + 0.5), BF, DSP, -0.06, 0.2, 0.03)
		lbox(t["Gold"], 0.7, 0.9, BF + 1.55, BF + 1.75, 0.06, 0.2, 0.04)
		gable(t, False)
		back.put(body, t)

		# the side rooms: a plaster room with a gently sloping lean roof tucked under the hall's eave (its high end 7.6,
		# the Granary's way: the hall's slab stands over it), the walls cut on the roof's underside, a plate along it
		XL, YL = hw + 0.35, 7.0

		def room(dst, sg, w, sl, post, bricks):
			lh = math.hypot(1, sl)
			xa, xb = sg * hw, sg * (hw + w)
			yu = lambda x: YL - TH * lh - sl * (abs(x) - XL)
			xe = hw + w + 0.8
			za, zz = rz0 - 0.7, rz1 + 0.7
			tile_roof(dst["Roof"], "z", (sg * xe, YL - sl * (xe - XL)), (sg * XL, YL), za, zz, TH)
			for zf in (za + 0.3, zz - 0.3):
				verge_tiles(dst["Roof"], (sg * (xe + 0.05), YL - sl * (xe + 0.05 - XL), zf), (sg * XL, YL, zf),
					off=(sg * sl * 0.3 / lh, 0.3 / lh, 0))
			F0, F1, F2 = room_faces(xa, xb)
			for F, k in ((F0, 1), (F2, -1)):
				t = mk()
				ua, ub = k * xa, k * xb
				plate(t["Wall"], [(ua, BF), (ub, BF), (ub, yu(xb)), (ua, yu(xa))], -T, 0)
				plate(t["Beam"], [(ua, yu(xa) - 0.4), (ub, yu(xb) - 0.4), (ub, yu(xb)), (ua, yu(xa))], -0.06, FM)
				if bricks:
					lbox(t["Beam"], ua, ub, BF, BF + 0.45, -0.08, FM, 0.04)
					courses(t["Lower"], min(ua, ub), max(ua, ub), BF + 0.45, BF + 2.7, -0.1, 0.1, 4, 1.5, 0.08, pblock)
					lbox(t["Beam"], ua, ub, BF + 2.7, BF + 3.0, -0.08, FR, 0.04)
				else:
					lbox(t["Beam"], ua + k * 0.6, ub - k * 0.6, BF, BF + 0.5, -0.08, FM, 0.04)
				F.put(dst, t)
			t = mk()
			lbox(t["Wall"], -re, re, BF, yu(xb), -T, 0)
			lbox(t["Beam"], -re, re, yu(xb) - 0.4, yu(xb), -0.06, FM, 0.04)
			lbox(t["Beam"], -re + 0.9, re - 0.9, BF, BF + 0.5, -0.08, FM, 0.04)
			if bricks:
				courses(t["Lower"], -re + 0.9, re - 0.9, BF + 0.5, BF + 2.0, -0.1, 0.1, 3, 1.5, 0.08, pblock)
				lbox(t["Frame"], -1.3, 1.3, BF + 2.05, BF + 2.4, -0.05, 0.3, 0.05)  # (the sill of the game's window)
			F1.put(dst, t)
			for zf, d in ((rz0, 1), (rz1, -1)):
				bx(dst["Beam"], xb - sg * 1.1, xb + sg * 0.35, BF, PAD, zf - d * 0.35, zf + d * 1.1, 0.06)
				bx(dst[post], xb - sg * 0.95, xb + sg * FP, PAD, yu(xb) - 0.4, zf - d * FP, zf + d * 0.9, 0.05)

		room(body, 1, 7.2, 0.25, "Beam", True)
		# the brick chimney through its roof: courses of bricks, a cap of pale stone (the pot is the game's)
		cx, cz, y1 = hw + 2.5, ZC + 0.5, BF + 11.4
		stone_stack(body, mk, "Lower", cx, cz, 2.4, BF + 5.6, y1, 0.8)
		bx(stone, cx - 1.6, cx + 1.6, y1 - 0.02, y1 + 0.4, cz - 1.6, cz + 1.6, 0.08)
		# the right wing (level 18): the same, a little lower, brown posts, a window and its sill in the front
		wg = parts["wing"]
		room(wg, -1, 4.6, 0.30, "Shutters", False)
		t = mk()
		lbox(t["Frame"], -(hw + 2.3) - 1.4, -(hw + 2.3) + 1.4, BF + 1.55, BF + 1.9, -0.05, 0.3, 0.05)
		Face(0, 0, -rz0).put(wg, t)
	elif era == 3:
		# A HALF-TIMBERED HALL ON A STONE PLINTH WITH ONE GREAT STONE PORTAL, remodelled 2026-11-22 on
		# breeding_views_era3.webp (docs/areas/village-v2/breeding-remodel.md, "Era 3"): plaster in a timber frame on a
		# plinth of blocks, the portal a masonry arch from the ground (piers, voussoirs, a keystone) that the frame butts
		# against, a round stone turret on the left (+x) under the kit's cone roof, a half-timbered wing on the right
		# (-x) under its own tiles, all under a HIPPED roof of the TILE whose ridge runs along the hall (x), a gablet
		# over the portal and a small one over the back door, a dormer on each hip. At the era's last levels a jettied
		# timber storey lifts the same roof.
		# Built as a building, not as the sheet (the owner, 2026-11-22: the sheet has "nhieu diem vo ly"; the Garden's
		# complaints held here too: windows too big for their walls, timbers and braces that meet nothing, a timber
		# lying on a stone wall, patches of several stones, a slope missing its tiles): masonry is masonry on every face
		# (the portal, the plinth and the turret: backing = the blocks' own tone, one pale dressing tone, one darker plinth
		# tone), timber only where the frame is timber and every member lands on another (a sill on the plinth, posts
		# between sill and plate, rails between posts, a brace between post, rail and plate); each window of the module
		# sits inside its panel with a margin; the block courses stop 0.2 under the roof line; the eave rows stop at the
		# gablet's sides and the hips' tiles run to its cheeks. The roof is the era-2 standard (`tile_roof`,
		# `verge_tiles`, `ridge_rolls` of the TILE; a rafter flush under every gable's slab, mitred at the apex; timbers
		# by rank, item 25; dark rivets only in gable framing, item 24).
		FM = 0.40  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		stn, lwr, dress = body["Stone"], body["Lower"], body["Frame"]
		# the plinth's height (a fifth to a quarter of the ground storey, the sheet's two courses; the highest it can be: the
		# hall's side windows' frames, the module's, start at 1.8 over the floor and the sill must end under them or the
		# window cut leaves stubs of it in the opening), a corner post's size along its walls, a plate's depth; the plinth
		# stands PP proud of the plaster and the sill (SLH thick, FM proud) overhangs it by a drip; the 0.16 of its top is
		# the weathered cap
		PL, CP, PW, PP, SLH = 1.6, 0.9, 0.42, 0.25, 0.2
		QT = top - 0.2  # the block courses' top: under the roof's line at the wall (they stood through the tiles)
		# the front portal's half width, spring and rise (its crown 6.9 over the floor); the sheet's is 4.1 across 5.7 of
		# masonry, taken 0.3 narrower so each front bay keeps a window's panel
		AW, SPR, AR = 3.8, BF + 4.4, 2.5
		CRP = AW + 1.5  # ... and the half width of its masonry
		DWB, DSB = 1.05, BF + 3.1  # the back door's half width and spring (a round arch)
		JW = 0.5  # its stone jambs' width
		PB1 = DWB + 1.0  # the door's frame posts' outer face: two posts either side of the ring and jambs, a plate over them
		CRB = PB1 - 0.15
		OVER, PH, TR, OVG, RO, GBY, TD = 0.5, 1.2, 0.5, 0.5, 0.2, 0.3, 0.3  # eaves out of the walls, the hips' pitch, the slab, the gablets' verge, a ridge roll over the slab's apex, a gablet's eave over the wall, a dormer's slab
		GATES = {-1: (CRP + 0.15, CRP + 1.2), 1: (CRB + 0.15, CRB + 1.2)}  # the front's and back's gablet: half its plaster face, half its eave's tip
		SL0, RV0, RV1 = BF + PL, BF + 4.85, BF + 5.2  # the plinth's top (the sill's foot), the mid rail (over the back door's keystone)
		pf = rise / e
		HS = top - OVER * pf - (0.2 * pf + TR) / math.hypot(1, pf)  # the long eaves' plate's top: the foot of the first course

		def fwall(t, ua, ub, hs, v0, v1, mids=(), rv=(RV0, RV1)):
			# the timber frame of one wall between two stops (a corner post's face, a portal's stone): the sill from v0 and the
			# plate under hs (the main timbers), plaster between up to v1, a post at each of `mids` (its centre), a rail at
			# `rv` between the posts and in each upper panel a brace from the outer stop up to the plate (no rivets in a
			# wall: item 24)
			bm = t["Beam"]
			cuts = [ua]
			for m in mids:
				cuts += [m - 0.25, m + 0.25]
			cuts.append(ub)
			lbox(bm, ua, ub, v0, v0 + SLH, -0.1, FM, 0.04)
			lbox(bm, ua, ub, hs - PW, hs, -0.1, FM, 0.04)
			wall(t["Wall"], ua, ub, v0 + SLH, v1)
			for m in mids:
				lbox(bm, m - 0.25, m + 0.25, v0 + SLH, hs - PW, -0.1, FP, 0.04)
			if not rv:
				return
			for a, b_ in zip(cuts[0::2], cuts[1::2]):
				lbox(bm, a, b_, rv[0], rv[1], -0.1, FR, 0.04)
				k = min(1.7, b_ - a - 0.2)
				if k < 0.8:
					continue
				d = -1 if (a + b_) > 0 else 1  # the brace leans to the middle of the wall: its foot is on the outer stop
				fu = b_ if d < 0 else a
				du, dv = d * k, hs - PW - rv[1]
				member(bm, (fu - du * 0.3, rv[1] - dv * 0.3), (fu + du * 1.3, rv[1] + dv * 1.3), 0.38, -0.05, FB,
					(cut_u(fu, d), cut_v(rv[1], 1), cut_v(hs - PW, -1)))

		def dface(t, u0, y0, dt, de, dhw, dov):
			# a gabled dormer's (or the wing's) face in its own axes (u across, v up, n out), centred on u0, its foot y0:
			# the plaster up to the slab's underside, a sill, two posts by rank, a main rafter flush under the slab each
			# side mitred at the apex, a rivet where one timber stops on another (item 28)
			dpx = (dt - de) / dov
			sdx = math.hypot(1, dpx)
			uu = lambda u: dt - dpx * abs(u - u0) - TD * sdx
			bm, wl = t["Beam"], t["Wall"]
			sill = y0 + 0.4
			lbox(bm, u0 - dhw - 0.1, u0 + dhw + 0.1, sill, sill + 0.24, -0.06, FM, 0.03)
			plate(wl, [(u0 - dhw, y0), (u0 + dhw, y0), (u0 + dhw, uu(u0 + dhw)), (u0, uu(u0)), (u0 - dhw, uu(u0 - dhw))], -0.3, 0)
			a0 = uu(u0)
			da = 0.3 * sdx
			for s in (-1, 1):
				ue = u0 + s * (dov - 0.05)
				plate(bm, [(u0, a0), (ue, a0 - dpx * (dov - 0.05)), (ue, a0 - dpx * (dov - 0.05) - da), (u0, a0 - da)], -0.06, FM)
			under = (cut_line((u0, a0 - da), -dpx, -1), cut_line((u0, a0 - da), dpx, -1))
			rm = lambda u: a0 - da / 2 - dpx * abs(u - u0)
			for s in (-1, 1):
				pu = u0 + s * (dhw - 0.18)
				member(bm, (pu, sill + 0.2), (pu, dt), 0.36, -0.06, FP, (cut_v(sill + 0.24, 1),) + under)
				rivet(t, pu, rm(pu), FM - 0.01, 0.135, "Iron")
				if rm(pu) - (sill + 0.12) > 0.4:  # (a low gable: the rafter's end and the sill meet at the post's foot: one head)
					rivet(t, pu, sill + 0.12, FM - 0.01, 0.135, "Iron")
			rivet(t, u0, rm(u0), FM - 0.01, 0.135, "Iron")

		def br3_roof(out, yb, hl, zf, zbk, storey):
			# the era's roof over walls whose top is yb, hl each side of x = 0, from z zf to zbk (the module's axes): two long
			# slopes (profile in z, the ridge along x) cut where the hips begin and where each gablet stands, the hips at
			# both ends, the front's and the back's gablet, a dormer on each hip. A STOREY's own plates are here (the ground
			# walls' are the body's)
			zc2, e2 = (zf + zbk) / 2, (zbk - zf) / 2
			rg = yb + rise
			pch = rise / e2
			sl = math.hypot(1, pch)
			xe = hl + OVER * pch / PH  # the hips' eaves stand as high as the long ones
			lr = hl - rise / PH  # where the ridge ends
			ey = rg - pch * (e2 + OVER)
			roof = out["Roof"]
			xr = lambda p: hl - (rise - pch * abs(p - zc2)) / PH + 0.05  # where a long slope meets a hip, at the profile z = p
			dh = lambda x: (rise - PH * (hl - abs(x))) / pch + 0.05  # a hip's reach from the ridge's line, at the profile x
			ridge_rolls(roof, (-lr, rg + RO, zc2), (lr, rg + RO, zc2))
			for sx in (-1, 1):
				tile_roof(roof, "z", (sx * xe, ey), (sx * lr, rg), zc2 - e2 - OVER, zc2 + e2 + OVER, TR,
					cut0=lambda x: zc2 - dh(x), cut=lambda x: zc2 + dh(x))
				for sg in (-1, 1):
					ridge_rolls(roof, (sx * xe, ey + RO, zc2 + sg * (e2 + OVER)), (sx * lr, rg + RO, zc2))
			for sg, F in ((-1, Face(0, 0, -zf)), (1, Face(math.pi, 0, -zbk))):
				gw, ge = GATES[sg]
				gby = yb + GBY
				gp = (rg - gby) / ge
				sgp = math.hypot(1, gp)
				ze = zc2 + sg * (e2 + OVER)
				xv = lambda p, ge=ge, gp=gp: max(0.0, min(ge, pch / gp * abs(p - zc2)) - 0.05)  # the gablet's valley with the long slope
				# the long slope: the eave rows stop at the gablet's sides, behind the face they stop on its valleys
				tile_roof(roof, "x", (ze, ey), (zc2, rg), -xe, 0.0, TR, cut=lambda p, xv=xv: -xv(p), cut0=lambda p: -xr(p))
				tile_roof(roof, "x", (ze, ey), (zc2, rg), 0.0, xe, TR, cut=xr, cut0=xv)
				# the gablet's two slopes run from its eave back to those valleys, red tiles on its verges, a roll on its ridge
				zt = zc2 + sg * (e2 + OVG)
				zv = zc2 + sg * (e2 + OVG - 0.15)
				for s in (-1, 1):
					if sg < 0:
						tile_roof(roof, "z", (s * ge, gby), (0, rg), zt, zc2, TR,
							cut=lambda p, gp=gp: zc2 - gp * abs(p) / pch + 0.05)
					else:
						tile_roof(roof, "z", (s * ge, gby), (0, rg), zc2, zt, TR,
							cut0=lambda p, gp=gp: zc2 + gp * abs(p) / pch - 0.05)
					verge_tiles(roof, (s * (ge + 0.05), gby, zv), (0, rg, zv), off=(-0.12 * s * gp / sgp, -0.12 / sgp, 0.0))
				ridge_rolls(roof, (0, rg + RO, zc2 + sg * (e2 + OVG - 0.3)), (0, rg + RO, zc2))
				# its face: plaster from the wall's top to the slab's underside, a tie, two posts, a main rafter flush under
				# the slab each side, a rivet where each timber stops on another
				ug = lambda x, gp=gp, sgp=sgp: rg - gp * abs(x) - TR * sgp  # (the slab's underside)
				a0 = ug(0)
				da = 0.42 * sgp
				xq = ge - 0.05
				t = mk()
				bm = t["Beam"]
				plate(t["Wall"], [(-gw, yb), (gw, yb), (gw, ug(gw)), (0, a0), (-gw, ug(gw))], -T, 0)
				for s in (-1, 1):
					plate(bm, [(0, a0), (s * xq, a0 - gp * xq), (s * xq, a0 - gp * xq - da), (0, a0 - da)], -0.06, FM)
				under = (cut_line((0, a0 - da), -gp, -1), cut_line((0, a0 - da), gp, -1))
				rm = lambda u, a0=a0, da=da, gp=gp: a0 - da / 2 - gp * abs(u)
				lbox(bm, -gw - 0.05, gw + 0.05, yb, yb + 0.42, -0.06, FM, 0.04)
				rivet(t, 0, rm(0), FM - 0.01, 0.135, "Iron")
				for s in (-1, 1):
					u = s * (gw - 0.25)
					member(bm, (u, yb + 0.2), (u, a0 + 1), 0.5, -0.06, FP, (cut_v(yb + 0.42, 1),) + under)
					rivet(t, u, rm(u), FM - 0.01, 0.135, "Iron")
					if rm(u) - (yb + 0.21) > 0.4:  # (the rafter's end and the tie meet at the post's foot: one head)
						rivet(t, u, yb + 0.21, FM - 0.01, 0.135, "Iron")
				F.put(out, t)
				# its cheeks: a plumb plaster plate each side from the front plane back to where the long slope meets the slab
				ze_ = (ug(gw) - yb) / pch
				for s in (-1, 1):
					t = mk()
					uc = lambda k, s=s, sg=sg: s * (sg * e2 - sg * k)
					plate(t["Wall"], [(uc(0), yb), (uc(ze_), yb + pch * ze_), (uc(0), ug(gw))], -0.2, 0)
					Face(-s * math.pi / 2, s * gw, -zc2).put(out, t)
			if storey:
				hsp = yb - OVER * pch - (0.2 * pch + TR) / sl
				hfp = yb - OVER * pch - (0.2 * PH + TR) / math.hypot(1, PH)
				for sg, F in ((-1, Face(0, 0, -zf)), (1, Face(math.pi, 0, -zbk))):
					t = mk()
					for s in (-1, 1):
						lbox(t["Beam"], *sorted((s * (GATES[sg][0] - 0.05), s * (hl + 0.25))), hsp - PW, hsp, -0.05, FM, 0.04)
					F.put(out, t)
				for s, F in ((1, Face(-math.pi / 2, hl, -zc2)), (-1, Face(math.pi / 2, -hl, -zc2))):
					t = mk()
					lbox(t["Beam"], -e2 - 0.25, e2 + 0.25, hfp - PW, hfp, -0.05, FM, 0.04)
					F.put(out, t)
			# THE HIPS' DORMERS: one on each, a gable, its ridge down the slope; the module's window sits in its face
			XF = hl - 1.0
			ys = yb + PH * (hl - XF)
			y0s = ys - 0.3
			DHS, DOS, DTS = 0.85, 1.25, ys + 2.3
			DES = DTS - 0.8 * DOS
			dps = (DTS - DES) / DOS
			sds = math.hypot(1, dps)
			zdc = zc2 + 2.2
			vy = lambda y: hl - (y - yb) / PH + 0.05  # where a dormer's roof at the height y meets the hip
			yq = DTS - dps * DHS - TD * sds
			xq = hl - (yq - yb) / PH
			for sx in (-1, 1):
				t = mk()
				dface(t, 0.0, y0s, DTS, DES, DHS, DOS)
				Face(-sx * math.pi / 2, sx * XF, -zdc).put(out, t)
				for sz in (-1, 1):
					if sx > 0:
						tile_roof(roof, "x", (zdc + sz * DOS, DES), (zdc, DTS), 0.0, XF + 0.45, TD,
							cut0=lambda p: vy(DTS - dps * abs(p - zdc)))
					else:
						tile_roof(roof, "x", (zdc + sz * DOS, DES), (zdc, DTS), -(XF + 0.45), 0.0, TD,
							cut=lambda p: -vy(DTS - dps * abs(p - zdc)))
					verge_tiles(roof, (sx * (XF + 0.3), DES, zdc + sz * (DOS + 0.05)), (sx * (XF + 0.3), DTS, zdc),
						off=(0.0, -0.12 / sds, -0.12 * sz * dps / sds))
					t = mk()
					ux = sx if sz < 0 else -sx  # (a cheek's face looks along z: u is x for the one facing the front)
					plate(t["Wall"], [(ux * XF, y0s), (ux * xq, yq), (ux * XF, yq)], -0.2, 0)
					(Face(0, 0, -(zdc - DHS)) if sz < 0 else Face(math.pi, 0, -(zdc + DHS))).put(out, t)
				ridge_rolls(roof, (sx * (vy(DTS + RO) + 0.2), DTS + RO, zdc), (sx * (XF + 0.35), DTS + RO, zdc))

		def row_of(m, u0, u1, v0, v1, odd, length, pp, ch=0.07):
			# one course of chamfered blocks between u0 and u1, the odd courses half a block on (the joints are grooves)
			n = max(1, round((u1 - u0) / length))
			step = (u1 - u0) / n
			cuts = [u0 + step * k for k in range(n + 1)]
			if odd and n > 1:
				cuts = [u0] + [u0 + step * (k + 0.5) for k in range(n)] + [u1]
			for a, b_ in zip(cuts, cuts[1:]):
				pblock(m, a, b_, v0, v1, -0.1, pp, ch)

		def plinth(m, u0, u1, v0, v1, length=1.8):
			# the plinth of one wall: TWO courses of blocks standing PP proud of the plaster, a weathered cap on them (its top
			# falls outward) under the sill
			cap = 0.16
			hh = (v1 - v0 - cap) / 2
			for r in range(2):
				row_of(m, u0, u1, v0 + r * hh, v0 + (r + 1) * hh, r % 2, length, PP)
			vb = v1 - cap
			G.sweep(m, [[(u, -0.1, vb), (u, PP + 0.03, vb), (u, PP + 0.03, v1 - 0.1), (u, -0.1, v1)] for u in (u0, u1)])

		def portal_blocks(m, aw, spr, ar, cr, v0, v1, nrow, length):
			# the masonry round a portal as coursed blocks, not a flat panel: from the voussoir ring's outer edge at the
			# course's top out to the pier's edge `cr`, and over the crown across the whole width (the ring hides the
			# overlap: it stands prouder than the blocks)
			g = 0.55
			hh = (v1 - v0) / nrow
			for r in range(nrow):
				va, vb = v0 + r * hh, v0 + (r + 1) * hh
				dv = vb - spr
				if dv <= 0:
					wo = aw + 0.8  # (the jamb's big blocks stand there)
				elif dv >= ar + g:
					wo = 0.0
				else:
					wo = (aw + g) * math.sqrt(1 - (dv / (ar + g)) ** 2)
				if wo < 0.05:
					row_of(m, -cr, cr, va, vb, r % 2, length, 0.1, 0.05)
				else:
					for s in (-1, 1):
						if cr - wo > 0.3:
							row_of(m, *sorted((s * wo, s * cr)), va, vb, r % 2, length, 0.1, 0.05)

		def round_blocks(m, cx, cz, y0, y1, rf0, rf1, nrow, nseg, odd0=0, xmin=-1e9):
			# courses of cut blocks round a (battered) turret: the outer faces are flat, tangent to the circle of radius rf (the
			# apothem) at each block's middle, rf running from rf0 at y0 to rf1 at y1; a block reaches 0.3 into the core; joints
			# are grooves; each is a closed hexahedron (12 triangles)
			da = 2 * math.pi / nseg
			hh = (y1 - y0) / nrow
			for r in range(nrow):
				ya, yb = y0 + r * hh + 0.035, y0 + (r + 1) * hh - 0.035
				ra = rf0 + (rf1 - rf0) * (ya - y0) / (y1 - y0)
				rb = rf0 + (rf1 - rf0) * (yb - y0) / (y1 - y0)
				for k in range(nseg):
					ac = (k + 0.5 * ((r + odd0) % 2)) * da
					if cx + rb * math.cos(ac) < xmin:  # (inside the hall's wall: never seen)
						continue
					h = da / 2 - 0.035 / max(ra, rb)
					secs = []
					for a in (ac - h, ac + h):
						k_ = 1.0 / math.cos(h)
						pts = []
						for rr, yy in ((ra - 0.3, ya), (ra * k_, ya), (rb * k_, yb), (rb - 0.3, yb)):
							pts.append((cx + rr * math.cos(a), -(cz + rr * math.sin(a)), yy))
						secs.append(pts)
					G.sweep(m, secs)

		# ---- the four corner posts: ONE a corner on the plinth, which both walls run into
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				mbox(beam, s * (hw - CP), s * (hw + FP), SL0, HS, zf - d * FP, zf + d * CP, 0.05)
		# ---- the front: the stone portal from the ground, the frame in a bay each side of it
		t = mk()
		pst, plw, pdr = t["Stone"], t["Lower"], t["Frame"]
		arch_wall(plw, AW, CRP, SPR, AR, BF, top)
		for s in (-1, 1):
			u0, u1 = sorted((s * (AW + 0.02), s * (hw + 0.18)))
			plinth(plw, u0, u1, BF, SL0)
			for k in range(2):  # (the jamb's big blocks, down to the plinth)
				v0 = SL0 + k * (SPR - SL0) / 2
				pblock(pdr, *sorted((s * AW, s * (AW + (0.55 if k % 2 else 0.8)))), v0 + 0.03, v0 + (SPR - SL0) / 2 - 0.03,
					-0.1, 0.22)
			fwall(t, *sorted((s * CRP, s * (hw - CP))), HS, SL0, top)
		portal_blocks(plw, AW, SPR, AR, CRP, SL0, QT, 7, 1.7)
		for i in range(11):
			big = i % 2 == 0
			ring_band(pdr, AW, SPR, AR, -0.05, 0.55 if big else 0.48, -T - 0.1, 0.25 if big else 0.18,
				math.pi * i / 11 + 0.012, math.pi * (i + 1) / 11 - 0.012, 3)
		G.prism(pdr, [(-0.32, SPR + AR + 0.3), (0.32, SPR + AR + 0.3), (0.48, SPR + AR + 0.7), (-0.48, SPR + AR + 0.7)],
			-T - 0.1, 0.42)
		lbox(pdr, -CRP - 0.1, CRP + 0.1, top - 0.3, top, -0.05, 0.3, 0.04)  # (the coping the gablet stands on)
		front.put(body, t)
		# ---- the sides: plinth, frame; the right (+x) one's back bay holds the module's window (the turret stands before
		# its front bay, the wing along the left one)
		for s, F in sides:
			t = mk()
			plinth(t["Lower"], -e - 0.18, e + 0.18, BF, SL0, 2.0)
			fwall(t, -(e - CP), e - CP, HS, SL0, top, mids=(1.6,))
			F.put(body, t)
		# ---- the back: an arched door in a small voussoir ring (the front portal's, smaller) on two stone jambs, set in the
		# timber frame between two posts under a rail and the plate, plaster round it (no stone panel up to the gablet:
		# the owner's note, 2026-11-23), a post between the two bays each side
		t = mk()
		plw, pdr, bd, bm = t["Lower"], t["Frame"], t["Board"], t["Beam"]
		SR = DWB + JW  # (the jambs' outer face)
		arch_wall(t["Wall"], DWB, PB1, DSB, DWB, BF, top)
		lbox(bm, -PB1, PB1, HS - PW, HS, -0.1, FM, 0.04)  # (the plate over the door's bay)
		lbox(bm, -SR, SR, RV0, RV1, -0.1, FR, 0.04)  # (the rail over the keystone, between the posts)
		for s in (-1, 1):
			u0, u1 = sorted((s * (DWB + 0.02), s * (hw + 0.18)))
			plinth(plw, u0, u1, BF, SL0)
			for k in range(2):  # (the jambs' two big blocks on the plinth)
				v0 = SL0 + k * (DSB - SL0) / 2
				pblock(pdr, *sorted((s * DWB, s * (DWB + (JW if k % 2 else JW - 0.08)))), v0 + 0.03, v0 + (DSB - SL0) / 2 - 0.03,
					-0.1, 0.2)
			pa, pb_ = sorted((s * SR, s * PB1))
			lbox(bm, pa, pb_, SL0, SL0 + SLH, -0.1, FM, 0.04)  # (the sill's stub under the door post)
			lbox(bm, pa, pb_, SL0 + SLH, HS - PW, -0.1, FP, 0.04)  # (the door post: on the sill, to the plate)
			fwall(t, *sorted((s * PB1, s * (hw - CP))), HS, SL0, top, mids=(s * 4.95,))
		for i in range(7):
			big = i % 2 == 0
			ring_band(pdr, DWB, DSB, DWB, -0.03, 0.42 if big else 0.36, -T - 0.1, 0.2 if big else 0.14,
				math.pi * i / 7 + 0.02, math.pi * (i + 1) / 7 - 0.02, 3)
		G.prism(pdr, [(-0.25, DSB + DWB + 0.2), (0.25, DSB + DWB + 0.2), (0.36, DSB + DWB + 0.5), (-0.36, DSB + DWB + 0.5)],
			-T - 0.1, 0.32)
		rd = DWB - 0.03
		leaf = [(rd, BF)] + [arch_at(rd, DSB, rd, math.pi * k / 8) for k in range(9)] + [(-rd, BF)]
		G.prism(bd, leaf, -0.1, 0.04)
		for i in range(4):
			ua, ub = -rd + i * rd / 2 + 0.03, -rd + (i + 1) * rd / 2 - 0.03
			um = max(abs(ua), abs(ub))
			lbox(bd, ua, ub, BF + 0.04, DSB + math.sqrt(max(0.0, rd * rd - um * um)) - 0.04, 0.0, 0.1)
		for v in (BF + 0.55, DSB - 0.1):
			lbox(bd, -rd + 0.08, rd - 0.08, v, v + 0.26, 0.05, 0.16, 0.03)
		lbox(t["Gold"], 0.45, 0.63, BF + 1.5, BF + 1.68, 0.06, 0.2, 0.04)  # (the knob)
		back.put(body, t)
		# ---- the round turret on the left (+x), set into the hall's end wall (its cone roof is the kit's): a plinth ring,
		# a band under its upper window, a cornice, and the chimney through its cone. Round one on the sheet's scale (the
		# first round had it 40 percent too tall: its cone eave stood at 12.4 where the sheet's, seen against the hall's
		# 7 stud wall, stands at 10.5, its apex level with the hall's ridge, its chimney a stud above that)
		# 2026-11-23: the sheet's BATTERED FOOT (wider up to a third of its height, a string course where it steps in) then
		# block courses, all in the plinth's and portal's one stone (Lower); every face is blocks as geometry: 16 round, the
		# foot's face radius (apothem) falling 3.56 at the floor to 3.40 under the string course (BF + 3.8), 3.04 above it
		tx, tz, th = hw + 2.8, Z0 + 3.8, BF + 10.1
		NS, KC = 16, 1.0 / math.cos(math.pi / 16)  # (a polygon's corner radius over its face radius)
		SC0, SC1 = BF + 3.8, BF + 4.18  # the string course
		G.lat(lwr, [(3.2 * KC, BF), (3.2 * KC, SC1), (2.85 * KC, SC1), (2.85 * KC, th)], NS, tx, -tz, cap_top=True, phase=math.pi / NS)
		round_blocks(lwr, tx, tz, BF, SC0, 3.56, 3.40, 3, NS, 0, hw + 0.1)
		G.lat(dress, [(3.1 * KC, SC0), (3.52 * KC, SC0), (3.52 * KC, SC0 + 0.2), (3.2 * KC, SC1), (3.1 * KC, SC1)], NS, tx, -tz,
			loop=True, phase=math.pi / NS)
		round_blocks(lwr, tx, tz, SC1, th - 0.5, 3.04, 3.04, 5, NS, 1, hw + 0.1)
		G.lat(dress, [(2.95 * KC, BF + 6.3), (3.2 * KC, BF + 6.3), (3.2 * KC, BF + 6.7), (2.95 * KC, BF + 6.7)], NS, tx, -tz,
			loop=True, phase=math.pi / NS)
		G.lat(dress, [(2.95 * KC, th - 0.5), (3.14 * KC, th - 0.5), (3.42 * KC, th - 0.36), (3.42 * KC, th + 0.02), (2.95 * KC, th + 0.02)],
			NS, tx, -tz, loop=True, phase=math.pi / NS)
		# (the chimney stands in the turret, off its axis toward the back, and comes out through the cone: the same stone,
		# courses of blocks from where it leaves the cone, a dressed band and cap)
		cx, cz, y1 = tx, tz + 1.2, BF + 14.4
		mbox(lwr, cx - 0.66, cx + 0.66, th - 0.3, y1, cz - 0.66, cz + 0.66, 0.0)
		block_tower(body, mk, "Lower", cx - 0.73, cx + 0.73, cz - 0.73, cz + 0.73, BF + 11.6, y1 - 1.2, row=0.8, length=0.85, core=False)
		block_tower(body, mk, "Lower", cx - 0.73, cx + 0.73, cz - 0.73, cz + 0.73, y1 - 0.88, y1 - 0.02, row=0.86, length=0.85, core=False)
		mbox(dress, cx - 0.92, cx + 0.92, y1 - 1.2, y1 - 0.88, cz - 0.92, cz + 0.92, 0.05)
		mbox(dress, cx - 0.97, cx + 0.97, y1 - 0.02, y1 + 0.42, cz - 0.97, cz + 0.97, 0.07)
		# ---- the wing on the right (-x): a plinth, the frame, plaster, its own gabled roof of the TILE (its ridge along z,
		# its gables to the front and back, its inner slope ending under the hall's hip eave) with a rafter flush under each
		# gable's slab
		xa, xb, xc = -hw, -hw - 5.6, -hw - 2.8
		PLW, CPW, PWW, DOW = 1.3, 0.7, 1.1, 3.3  # (the plinth's height: its window's frame starts at 1.55, under the sill's top; the sheet's wing roof is steep, its gable 3.7 over 2.8: pitch 1.1)
		WTT = BF + 6.0  # the slab's top over the walls (the sheet's: 7.0 against the hall's 7.5)
		HW = WTT - OVER * PWW - (0.2 * PWW + TR) / math.hypot(1, PWW)  # the plate's top
		YR = WTT + PWW * 2.8
		YE = YR - PWW * DOW
		for sx, zf, d in ((xb, rz0, 1), (xb, rz1, -1), (xa, rz0, 1), (xa, rz1, -1)):
			x0, x1 = (sx - FP, sx + CPW) if sx == xb else (sx - CPW, sx + 0.1)
			mbox(beam, x0, x1, BF + PLW, HW, zf - d * FP, zf + d * CPW, 0.05)
		F0, F1, F2 = room_faces(xa, xb)
		for F, k in ((F0, 1), (F2, -1)):
			t = mk()
			u0, u1 = sorted((k * (xb - 0.18), k * xa))
			plinth(t["Lower"], u0, u1, BF, BF + PLW)
			ua, ub = sorted((k * (xb + CPW), k * (xa - CPW)))
			fwall(t, ua, ub, HW, BF + PLW, HW, rv=None)
			dface(t, k * xc, HW, YR, YE, 2.8, DOW)
			F.put(body, t)
		t = mk()
		plinth(t["Lower"], -re - 0.18, re + 0.18, BF, BF + PLW, 1.9)
		fwall(t, -(re - CPW), re - CPW, HW, BF + PLW, HW, mids=(0.0,), rv=None)
		F1.put(body, t)
		wr = body["Roof"]
		for s in (-1, 1):
			tile_roof(wr, "z", (xc + s * DOW, YE), (xc, YR), rz0 - OVG, rz1 + OVG, TR)
			for zv, sg in ((rz0 - OVG + 0.15, 1), (rz1 + OVG - 0.15, -1)):
				verge_tiles(wr, (xc + s * (DOW + 0.05), YE, zv), (xc, YR, zv),
					off=(-0.12 * s * PWW / math.hypot(1, PWW), -0.12 / math.hypot(1, PWW), 0.0))
		ridge_rolls(wr, (xc, YR + RO, rz0 - OVG + 0.3), (xc, YR + RO, rz1 + OVG - 0.3))
		# ---- the roof on the hall (levels 21 to 28)
		br3_roof(parts["roof"], top, hw, Z0, Z1, False)
		# ---- the jettied storey of levels 29 and 30, under the same roof one storey higher: a deep sole beam on the
		# plate (the front's jettied 0.6, on two corner brackets), a sill rail on it, the roof's eave plates as the
		# head, a post at each corner and one under each of the gablet's posts, a lintel between them in the plate's line,
		# a stud in the middle, the sides posts, rails and braces
		st = parts["storey"]
		sh, half, z0s, z1s = 4.2, hw + 0.3, Z0 - 0.6, Z1 + 0.2
		ry, zc3, e3 = top + sh, (z0s + z1s) / 2, (z1s - z0s) / 2
		pch3 = rise / e3
		hsp3 = ry - OVER * pch3 - (0.2 * pch3 + TR) / math.hypot(1, pch3)
		hfp3 = ry - OVER * pch3 - (0.2 * PH + TR) / math.hypot(1, PH)
		SOLE, SLL = (top - 0.9, top + 0.53), top + 0.8
		mbox(st["Beam"], -half - 0.15, half + 0.15, *SOLE, z0s - 0.05, z0s + 0.65, 0.06)
		mbox(st["Beam"], -half - 0.15, half + 0.15, *SOLE, z1s - 0.65, z1s + 0.05, 0.06)
		for s in (-1, 1):
			mbox(st["Beam"], *sorted((s * (half - 0.65), s * (half + 0.05))), *SOLE, z0s + 0.65, z1s - 0.65, 0.06)
			mbar(st["Board"], (s * (half - 0.3), top - 2.0, Z0 - 0.05), (s * (half - 0.3), SOLE[0] + 0.1, z0s + 0.2), 0.4, 0.4)
			for zf, d in ((z0s, 1), (z1s, -1)):
				mbox(st["Beam"], s * (half - CP), s * (half + FP), SOLE[1], hsp3, zf - d * FP, zf + d * CP, 0.05)
		for sg, F in ((-1, Face(0, 0, -z0s)), (1, Face(math.pi, 0, -z1s))):
			gw = GATES[sg][0]
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -half, half, top + 0.5, ry)
			lbox(bm, -(half - CP), half - CP, top + 0.5, SLL, -0.06, FR, 0.04)
			for s in (-1, 1):
				lbox(bm, *sorted((s * (gw - 0.45), s * (gw - 0.05))), SLL, ry, -0.06, FP, 0.04)
			lbox(bm, -(gw - 0.45), gw - 0.45, hsp3 - PW, hsp3, -0.06, FR, 0.04)
			if sg < 0:
				lbox(bm, -0.2, 0.2, SLL, hsp3 - PW, -0.06, FP, 0.04)
				# (a stud each side halfway between the middle one and the gablet's post: three equal bays a side, 2.2
				# wide, a window in the middle of each; the owner, 2026-11-23: the windows "cân đối")
				for s in (-1, 1):
					lbox(bm, *sorted((s * 2.4, s * 2.8)), SLL, hsp3 - PW, -0.06, FP, 0.04)
			F.put(st, t)
		for s in (-1, 1):
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -e3, e3, top + 0.5, ry)
			lbox(bm, -(e3 - CP), e3 - CP, top + 0.5, SLL, -0.06, FR, 0.04)
			lbox(bm, -0.25, 0.25, SLL, hfp3 - PW, -0.06, FP, 0.04)
			for d in (-1, 1):
				# (a brace from the corner post's side and the sill rail up to the plate, leaning to the middle)
				fu, hb = d * (e3 - CP), hfp3 - PW
				du, dv = -d * 2.2, hb - SLL
				member(bm, (fu - du * 0.3, SLL - dv * 0.3), (fu + du * 1.3, SLL + dv * 1.3), 0.4, -0.05, FB,
					(cut_u(fu, -d), cut_v(SLL, 1), cut_v(hb, -1)))
			Face(-s * math.pi / 2, s * half, -zc3).put(st, t)
		br3_roof(st, ry, half, z0s, z1s, True)
	elif era == 4:
		breeding4(body, mk, front, back, sides, hw, Z0, Z1, top, rise)
	else:
		# the capital's royal hatchery, built from its four-side sheet (`breeding5`, 2026-11-23)
		breeding5(body, mk, hw, Z0, Z1)

	def rows(name, d):
		return [(f"{name}_{k}", d[k], (0, 0, 0), k, 35) for k in B_FIELDS if k not in alias and d[k].v]

	BREEDING[era] = {k: rows(B_NAMES[k].format(era), d) for k, d in parts.items()}
	return BREEDING[era]


def breeding(era, part="body"):
	G.COL.update(B_PAINT[era])
	return breeding_set(era)[part]


# ---------------------------------------------------------------- the Training Hall
# (the hall across the back of the yard and the tower at its right end. The yard, the shield, the glass, the columns,
# the galleries, the caps and the kit's pieces stay the module's)
T_FIELDS = ("Stone", "Wall", "Lower", "Beam", "Gold", "Board", "Roof", "Frame", "Glass", "Shutters", "Iron")
TF, T_Z0, T_Z1 = 0.4, 17.4, 30.6  # the module's FLOOR, HZ and zb
T_LOOK = {1: (10.0, 6.4, 6.0), 2: (10.6, 7.1, 7.0), 3: (11.0, 7.4, 4.95), 4: (11.4, 6.7, 4.6), 5: (10.9, 5.85, 2.9)}  # hw, wallH, rise
T_TOWER = {1: (2.8, 1.8), 2: (2.3, 1.2), 3: (2.7, 0.0), 4: (2.7, 0.5), 5: (2.25, 0.0)}  # half its width, its gap to the hall (era 3's built against it; era 5's stands on the hall's -x front corner, training5)
T_PAINT = {
	1: dict(Stone=rgb(150, 146, 138), Wall=rgb(204, 120, 62), Lower=rgb(176, 96, 46), Beam=rgb(150, 78, 34),
		Gold=rgb(236, 190, 70), Board=rgb(118, 60, 26), Roof=rgb(238, 172, 60), Frame=rgb(160, 86, 36),
		Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), Iron=rgb(60, 60, 66)),
	2: dict(Stone=rgb(214, 206, 188), Wall=rgb(248, 226, 208), Lower=rgb(226, 214, 190), Beam=rgb(66, 88, 206),
		Gold=rgb(236, 190, 70), Board=rgb(46, 60, 150), Roof=rgb(198, 70, 58), Frame=rgb(250, 246, 236),
		Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), Iron=rgb(60, 60, 66)),
	3: dict(Stone=rgb(170, 152, 158), Wall=rgb(248, 228, 220), Lower=rgb(206, 186, 190), Beam=rgb(160, 88, 48),
		Gold=rgb(236, 190, 70), Board=rgb(120, 62, 36), Roof=rgb(190, 62, 50), Frame=rgb(228, 216, 212),
		Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), Iron=rgb(60, 60, 66)),
	4: dict(Stone=rgb(92, 94, 100), Wall=rgb(104, 230, 206), Lower=rgb(112, 108, 106), Beam=rgb(128, 124, 120),
		Gold=rgb(224, 170, 70), Board=rgb(104, 101, 98), Roof=rgb(66, 108, 186), Frame=rgb(140, 136, 132),
		Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), Iron=rgb(236, 186, 84)),
	5: dict(Stone=rgb(226, 210, 206), Wall=rgb(248, 236, 232), Lower=rgb(226, 210, 206), Beam=rgb(240, 226, 222),
		Gold=rgb(236, 192, 76), Board=rgb(236, 192, 76), Roof=rgb(44, 84, 170), Frame=rgb(236, 192, 76),
		Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), Iron=rgb(60, 60, 66)),
}
T_NAMES = dict(body="TrainingBody{}", truss="TrainingTruss1", gable="TrainingGable1", lookout="TrainingLookout1",
	cabin="TrainingCabin1", tower="TrainingTower{}", tall="TrainingTall{}", roof="TrainingRoof{}",
	storey="TrainingStorey3", vault="TrainingVault5")
TRAINING = {}


def tfrustum(m, cx, cz, y0, y1, h0, h1):
	# a square frustum in the module's axes, its four sides (its ends sit inside the foot and the band): half widths h0, h1
	ring = ((-1, 1), (1, 1), (1, -1), (-1, -1))  # (anticlockwise from above in Blender's axes, the sides face out)
	i0 = m.add([(cx + a * h0, -(cz + b * h0), y0) for a, b in ring] + [(cx + a * h1, -(cz + b * h1), y1) for a, b in ring])
	for i in range(4):
		j = (i + 1) % 4
		m.f.append((i0 + i, i0 + j, i0 + 4 + j, i0 + 4 + i))


def stone_course(m, u0, u1, v0, v1, rows, length, holes=(), gap=None, ends=None, pp=0.12, ch=0.07):
	# courses of facing blocks (`pblock`, 20 triangles) on a face from u0 to u1, every other course half a block on, a
	# groove between blocks; no block stands over a hole (u0, u1, v0, v1: a window's glass) or nearer u = 0 than
	# gap(va, vb) (an arch's ring or jamb); ends(r) gives a course its own ends (quoins at a corner)
	h = (v1 - v0) / rows
	for r in range(rows):
		va, vb = v0 + r * h, v0 + (r + 1) * h
		a0, a1 = ends(r) if ends else (u0, u1)
		g = gap(va, vb) if gap else 0.0
		spans = [(a0, -g), (g, a1)] if g > 0 else [(a0, a1)]
		for h0, h1, w0, w1 in holes:
			if w1 <= va or w0 >= vb:
				continue
			cut = []
			for a, b in spans:
				if h1 <= a or h0 >= b:
					cut.append((a, b))
					continue
				if h0 > a:
					cut.append((a, h0))
				if h1 < b:
					cut.append((h1, b))
			spans = cut
		for a, b in spans:
			if b - a < 0.3:
				continue
			n = max(1, round((b - a) / length))
			step = (b - a) / n
			cuts = [a + step * k for k in range(n + 1)]
			if r % 2 and n > 1:
				cuts = [a] + [a + step * (k + 0.5) for k in range(n)] + [b]
			for c0, c1 in zip(cuts, cuts[1:]):
				pblock(m, c0 + 0.03, c1 - 0.03, va + 0.03, vb - 0.03, -0.1, pp, ch)


def ring_blocks(m, cx, cz, y0, y1, rf, rows, nseg, odd0=0, holes=(), xmax=1e9):
	# courses of cut blocks round a round tower whose middle is (cx, cz) in the module's axes: flat faces tangent to the
	# circle of radius rf at each block's middle, a block reaching 0.3 into the core, a groove between blocks (12
	# triangles each); none where a hole (angle, half angle, y0, y1: a window; angle 0 is +x, pi / 2 the back) is, nor
	# whose face stands at x over xmax (inside a wall it is built against)
	da = 2 * math.pi / nseg
	hh = (y1 - y0) / rows
	for r in range(rows):
		ya, yb = y0 + r * hh + 0.035, y0 + (r + 1) * hh - 0.035
		for k in range(nseg):
			ac = (k + 0.5 * ((r + odd0) % 2)) * da
			if cx + rf * math.cos(ac) > xmax:
				continue
			if any(abs((ac - a + math.pi) % (2 * math.pi) - math.pi) < ha and yb > w0 and ya < w1 for a, ha, w0, w1 in holes):
				continue
			h = da / 2 - 0.035 / rf
			k_ = 1.0 / math.cos(h)
			secs = []
			for a in (ac - h, ac + h):
				secs.append([(cx + rr * math.cos(a), -(cz + rr * math.sin(a)), yy)
					for rr, yy in ((rf - 0.3, ya), (rf * k_, ya), (rf * k_, yb), (rf - 0.3, yb))])
			G.sweep(m, secs)


def training4(body, mk, front, back, sides, hw, Z0, Z1, top, rise):
	# era 4, the armoured hall (LOOKS[4] of TrainingHall.luau), built 2026-11-23 on views/training_views_era4.webp (26.9
	# px a stud, the hall 22.8 wide; docs/areas/village-v2/training-remodel.md, "Era 4"): dark stone walls on a plinth
	# (courses of blocks as geometry), riveted steel by rank (landmark-build 22, 24, 25): the head beam and the arch ring
	# the proudest, the plinth band next, the pilasters and corner posts behind them, the vault's ribs between, the
	# purlins and glazing bars thinnest; every member lands on the one it meets and a gold rivet (the Iron slot) sits on
	# the running member's middle line at a crossing. ONE great open arch in the front under a steel ring (a timber
	# liner in it), a half-round fan ring over it on two posts (the shield is the module's), a plank door in a ring in
	# the back, a glass barrel vault on the head beams under ribs, purlins and glazing bars. Windows are the module's:
	# the walls stay whole behind them (window_cut opens them); the tower, the lamps and the pipes are the module's.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	FM = 0.42  # the main steel's face out of the wall
	FR, P1, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
	RV = 0.17  # a rivet's radius (the Granary's head: 0.31 in the game at 1.9)
	SY0, SB1 = TF + 1.0, TF + 1.35  # the plinth's top, the plinth band's top
	HB0 = top - 0.9  # the head beam's underside
	vm = (HB0 + top) / 2
	PW = 0.9  # a corner post's depth into the hall
	PIN = hw - PW
	A, SPA, RA, RING = 7.7, TF + 4.4, 1.9, 0.7  # the front arch: half width, spring, rise, the steel ring's width
	RF = FM + 0.06  # the ring's face
	GN0, GN1 = -0.2, -0.05  # the glass wall's thickness
	# the crown ring over each end (the sheet's raised fanlight): its inner radius and width, its centre on the end rib's
	# band where its feet stand (y of the rib's middle line at x = FIN + FW / 2), the posts under the front's
	FIN, FW, PX = 2.55, 0.5, 2.0
	CY = top + (rise + 0.14) * math.sqrt(1 - ((FIN + FW / 2) / (hw + 0.14)) ** 2)
	WV, WSX, WSY = TF + 3.9, 1.15, 1.6  # a window's middle and its scales (Window_Riveted, the module's, 2026-11-23)
	DW, DSP, DR, DRING = 1.4, TF + 3.4, 1.4, 0.4  # the back door: half width, spring, rise, its ring
	BX = 4.03  # a side's window pitch (3 bays, 2 pilasters)
	st, low, beam, cap = body["Stone"], body["Lower"], body["Beam"], body["Frame"]
	nrib = 6  # ribs between the end ribs (the sheet's side draws seven bays; 4 until 2026-11-23)

	def nail(t, u, v, n):
		rivet(t, u, v, n - 0.01, RV, "Iron")

	def wh(uc, sx=WSX, sy=WSY):
		# the rectangle a Window_Riveted's frame fills at that scale (its frame is 2.64 x 2.06, its middle 0.26 under the
		# piece's): no block there
		vc = WV - 0.26 * sy
		return (uc - 1.32 * sx - 0.08, uc + 1.32 * sx + 0.08, vc - 1.03 * sy - 0.08, vc + 1.03 * sy + 0.08)

	def pilaster(t, u, rivet_on=True):
		lbox(t["Lower"], u - 0.35, u + 0.35, SB1, HB0, -0.1, P1, 0.03)
		lbox(t["Lower"], u - 0.5, u + 0.5, TF, SB1 + 0.25, -0.1, FM + 0.04, 0.04)  # its foot
		if rivet_on:
			nail(t, u, vm, FM)

	def ring_at(m, half, spring, R, g0, g1, n0, n1, a0, a1, n=12):
		ring_band(m, half, spring, R, g0, g1, n0, n1, a0, a1, n)

	def crown(t, full):
		# the sheet's raised fanlight over each end (the owner, 2026-11-23: the hall did not match its sheet): a steel ring
		# standing on the end rib (its feet in the rib's band at CY), its upper half rising over the crest with glass and
		# five radial bars from a sill across its feet; the front's ring is whole, its lower half on the end glass behind
		# the module's shield (centre 1.4 under CY, so the glazing shows as a crescent over it, as drawn)
		ring_at(t["Frame"], FIN, CY, FIN, 0.0, FW, -0.3, FM + 0.08, 0.0, math.pi, 14)
		if full:
			ring_at(t["Frame"], FIN, CY, FIN, 0.0, FW, -0.3, FM + 0.08, math.pi, 2 * math.pi, 14)
		plate(t["Wall"], [(FIN * math.cos(math.pi * k / 14), CY + FIN * math.sin(math.pi * k / 14)) for k in range(15)],
			GN0, GN1)
		lbox(t["Beam"], -FIN - 0.15, FIN + 0.15, CY - 0.1, CY + 0.12, -0.1, FR)
		for k in range(1, 6):
			a = math.pi * k / 6
			G.bar(t["Beam"], (0.4 * math.cos(a), 0.0, CY + 0.4 * math.sin(a)),
				((FIN + 0.2) * math.cos(a), 0.0, CY + (FIN + 0.2) * math.sin(a)), 0.09, 0.14)
		for a in (math.pi / 6, math.pi / 2, 5 * math.pi / 6):
			nail(t, (FIN + FW / 2) * math.cos(a), CY + (FIN + FW / 2) * math.sin(a), FM + 0.08)

	def vault_end(t, front):
		# the glass end, its end rib (main rank) on the head beam, the crown ring on it; a rail from the end rib to a post
		# each side of the middle (the front's posts carry the crown's lower half, behind the shield), two mullions a side,
		# a rivet on each crossing
		plate(t["Wall"], [ell(hw, top, rise, math.pi * k / 24) for k in range(25)], GN0, GN1)
		ring_band(t["Beam"], hw, top, rise, -0.12, 0.4, -0.3, FM, n=24)
		crown(t, front)
		# (the rail runs from inside a post INTO the end rib's band, the mullions and posts up into what they meet: no bar
		# stops short in the air, the owner, 2026-11-23)
		vr = top + 1.2
		x = hw * math.sqrt(1 - ((vr - 0.1 - top) / rise) ** 2) + 0.15
		for s in (-1, 1):
			# the post: from the head beam into the crown's ring (front) or the end rib (back)
			pv = CY - math.sqrt(max(0.0, (FIN + FW / 2) ** 2 - PX ** 2)) if front else top + rise * math.sqrt(1 - ((PX + 0.2) / hw) ** 2) + 0.15
			lbox(t["Beam"], s * (PX - 0.2), s * (PX + 0.2), top, pv, -0.1, P1)
			lbox(t["Beam"], s * PX, s * x, vr - 0.1, vr + 0.1, -0.1, FR, 0.0)
			for u in (6.0, 8.7):
				tv = top + rise * math.sqrt(1 - ((u + 0.11) / hw) ** 2) + 0.15
				lbox(t["Beam"], s * u - 0.11, s * u + 0.11, top, tv, -0.1, P1 - 0.06)
				nail(t, s * u, vr, FR)

	# the corner posts: ONE each, which both walls run into, up to the head beam; on dark feet (Lower); the front ones
	# carry a cap (the sheet's riveted pier cap; no battlements on this era since 2026-11-23)
	for s in (-1, 1):
		for zf, d in ((Z0, 1), (Z1, -1)):
			mbox(low, s * PIN, s * (hw + P1), SB1 + 0.25, HB0 + 0.05, zf - d * P1, zf + d * PW, 0.03)
			mbox(low, s * (PIN - 0.05), s * (hw + P1 + 0.15), TF, SB1 + 0.25, zf - d * (P1 + 0.15), zf + d * (PW + 0.05), 0.04)
		mbox(cap, s * 9.4, s * (hw + 0.3), top, top + 0.5, Z0 - 0.55, Z0 + 0.4, 0.05)

	# THE FRONT: the walls beside the arch in courses on the plinth, the plinth band, the ring on its legs with a timber
	# liner, the head beam cut to the ring, the glass end with its fan
	t = mk()
	arch_core(t["Stone"], 0, A, SPA, RA, -hw, hw, SY0, top, -T, -0.05)
	stone_course(t["Stone"], -(hw + 0.1), hw + 0.1, TF, SY0, 1, 2.2, gap=lambda a, b: A, pp=0.3)

	def ring_gap(va, vb):
		return (A + RING) if va < SPA else (A + RING) * math.sqrt(max(0.0, 1 - ((va - SPA) / (RA + RING)) ** 2))

	stone_course(t["Stone"], -hw, hw, SB1, HB0, 6, 2.2, gap=ring_gap)
	ring_band(t["Frame"], A, SPA, RA, 0.0, RING, -0.3, RF, n=16)
	ring_band(t["Shutters"], A, SPA, RA, -0.3, 0.0, -0.3, 0.3, n=16)
	a_lo = math.asin((HB0 - SPA) / (RA + RING))
	a_hi = math.asin((top - SPA) / (RA + RING))
	arc = [arch_at(A, SPA, RA, a_lo + (a_hi - a_lo) * k / 6, RING) for k in range(7)]
	am = math.asin((vm - SPA) / (RA + RING / 2))
	for s in (-1, 1):
		lbox(t["Shutters"], s * (A - 0.3), s * A, SY0, SPA, -0.3, 0.3)
		lbox(t["Frame"], s * A, s * (A + RING), SY0, SPA, -0.3, RF, 0.04)
		lbox(t["Beam"], s * (A + RING), s * (hw + FR), SY0, SB1, -0.1, FR)
		plate(t["Beam"], [(s * u, v) for u, v in arc] + [(s * (hw + FM), top), (s * (hw + FM), HB0)], -0.1, FM)
		nail(t, s * (A + RING / 2), (SY0 + SB1) / 2, RF)
		nail(t, s * (A + RING / 2) * math.cos(am), vm, RF)
	vault_end(t, True)
	front.put(body, t)

	# THE SIDES (u = s * (z - ZC)): the core, the plinth, courses round the module's three windows, the plinth band, the
	# head beam, two pilasters that split it in three bays (the -x side's front bay stands behind the tower: no window)
	for s, F in sides:
		t = mk()
		wins = [u for u in (-BX, 0.0, BX) if not (s == -1 and u > 0)]
		lbox(t["Stone"], -e, e, SY0, top, -T, -0.05)
		stone_course(t["Stone"], -(e + 0.1), e + 0.1, TF, SY0, 1, 2.2, pp=0.3)
		stone_course(t["Stone"], -(e - PW + 0.2), e - PW + 0.2, SB1, HB0, 4, 2.0, holes=[wh(u) for u in wins])
		lbox(t["Beam"], -(e + FR), e + FR, SY0, SB1, -0.1, FR)
		lbox(t["Beam"], -(e + FM), e + FM, HB0, top, -0.1, FM, 0.04)
		for u in (-BX / 2, BX / 2):
			pilaster(t, u)
		F.put(body, t)

	# THE BACK: the core, the plinth round the door, courses round the four windows and the door's ring, the plank door
	# in a steel ring on two jambs, a pilaster between the door and each window and between the windows, the head beam,
	# a plank liner inside (cut round the windows), the vault's end with its fan on spokes
	t = mk()
	bwins = (-8.2, -4.3, 4.3, 8.2)
	lbox(t["Stone"], -hw, hw, SY0, top, -T, -0.05)
	stone_course(t["Stone"], -(hw + 0.1), hw + 0.1, TF, SY0, 1, 2.2, gap=lambda a, b: DW, pp=0.3)

	def door_gap(va, vb):
		return (DW + DRING) if va < DSP else (DW + DRING) * math.sqrt(max(0.0, 1 - ((va - DSP) / (DR + DRING)) ** 2))

	stone_course(t["Stone"], -PIN - 0.2, PIN + 0.2, SB1, HB0, 4, 2.0, holes=[wh(u) for u in bwins], gap=door_gap)
	lbox(t["Beam"], -(hw + FM), hw + FM, HB0, top, -0.1, FM, 0.04)
	for s in (-1, 1):
		lbox(t["Beam"], s * (DW + DRING), s * (hw + FR), SY0, SB1, -0.1, FR)
		for u in (2.35, 6.25, 10.15):
			pilaster(t, s * u, u < 7)
	arcp = [arch_at(DW, DSP, DR, math.pi * k / 10) for k in range(11)]
	G.prism(t["Shutters"], [(-DW, TF), (DW, TF)] + arcp, -0.02, 0.05)
	for i in range(1, 4):
		lbox(t["Shutters"], -DW + i * DW / 2 - 0.03, -DW + i * DW / 2 + 0.03, TF + 0.04, DSP + 0.6, 0.0, 0.09)
	for v in (TF + 0.9, DSP - 0.5):
		lbox(t["Board"], -DW + 0.1, DW - 0.1, v - 0.12, v + 0.12, 0.05, 0.16, 0.03)
	ring_band(t["Beam"], DW, DSP, DR, 0.0, DRING, -0.3, FR, n=10)
	for s in (-1, 1):
		lbox(t["Beam"], s * DW, s * (DW + DRING), TF, DSP, -0.3, FR, 0.03)
	ring(t["Gold"], (0.5, 0.12, TF + 1.9), 0.14, 0.04)
	wall(t["Shutters"], -hw + 0.1, hw - 0.1, TF, HB0, [wh(u) for u in bwins], -T - 0.1, -T + 0.02)
	vault_end(t, False)
	back.put(body, t)

	# THE VAULT: a glass shell on the head beams from the front's glass to the back's, four ribs between the end ribs (their
	# feet on the head beams), seven purlins running through them on the ribs' backs, a glazing bar mid-bay; a rivet where a
	# purlin crosses a rib at the 45, 90 and 135 degrees of the first and last, at the 90 of the two between
	n = 24
	zr = [Z0 + (Z1 - Z0) * j / (nrib + 1) for j in range(nrib + 2)]
	for k in range(n):
		a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
		lo, hi = (a0, a1) if k < n // 2 else (a1, a0)
		sec = [ell(hw, top, rise, lo, -0.12), ell(hw, top, rise, lo, 0.0), ell(hw, top, rise, hi, 0.0), ell(hw, top, rise, hi, -0.12)]
		G.sweep(body["Wall"], [[(x, -z, y) for x, y in sec] for z in (Z0 + 0.05, Z1 - 0.05)])
	for z in zr[1:-1]:
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (ell(hw, top, rise, math.pi * k / n, gg) for gg in (-0.12, 0.4))
			secs.append([(x0, -(z - 0.2), y0), (x1, -(z - 0.2), y1), (x1, -(z + 0.2), y1), (x0, -(z + 0.2), y0)])
		G.sweep(beam, secs)
	for j, z in enumerate(zr[1:-1], 1):
		for k in ((2, 4, 6) if j in (1, nrib) else (4,)):
			a = math.pi * k / 8
			x, y = ell(hw, top, rise, a, 0.39)
			nx, ny = rise * math.cos(a), hw * math.sin(a)
			ln = math.hypot(nx, ny)
			G.stud(body["Iron"], (x, -z, y), (nx / ln, 0, ny / ln), RV)
	for z0, z1 in zip(zr, zr[1:]):
		z = (z0 + z1) / 2
		secs = []
		for k in range(13):
			(x0, y0), (x1, y1) = (ell(hw, top, rise, math.pi * k / 12, gg) for gg in (-0.12, 0.2))
			secs.append([(x0, -(z - 0.04), y0), (x1, -(z - 0.04), y1), (x1, -(z + 0.04), y1), (x0, -(z + 0.04), y0)])
		G.sweep(beam, secs)
	for k in range(1, 8):
		x, y = ell(hw, top, rise, math.pi * k / 8, 0.26)
		roll(beam, (x, -(Z0 - 0.15), y), (x, -(Z1 + 0.15), y), 0.1, 6)
	# the pipes' boss: a steel block through the first rib on the tower's side (module: the main pipe enters it)
	mbox(cap, -10.9, -10.3, 8.8, 10.0, zr[1] - 0.6, zr[1] + 0.6, 0.04)

	# THE LANTERN (the owner, 2026-11-23: "Nối 2 phần vòm cong bên trên mái thành một mái vòm nhỏ"): the two crown rings
	# joined by a small glass barrel along the crest. It springs from a steel curb each side, laid along the main ribs at
	# the crown's feet (CY); its ribs stand over the main ribs (each lands on one through the curb), a ridge and two
	# purlins run through them into the crown rings, the crowns stay the proudest; a rivet on each rib's back at the ridge
	def cpt(r, a):
		return r * math.cos(a), CY + r * math.sin(a)

	LZ0, LZ1, m = Z0 + 0.05, Z1 - 0.05, 16
	for k in range(m):
		a0, a1 = math.pi * k / m, math.pi * (k + 1) / m
		sec = [cpt(FIN + 0.08, a0), cpt(FIN + 0.2, a0), cpt(FIN + 0.2, a1), cpt(FIN + 0.08, a1)]
		G.sweep(body["Wall"], [[(x, -z, y) for x, y in sec] for z in (LZ0, LZ1)])
	for s in (-1, 1):
		mbox(beam, s * (FIN - 0.05), s * (FIN + FW + 0.05), CY - 0.25, CY + 0.3, LZ0, LZ1, 0.03)
	for z in zr[1:-1]:
		secs = []
		for k in range(m + 1):
			(x0, y0), (x1, y1) = cpt(FIN, math.pi * k / m), cpt(FIN + 0.42, math.pi * k / m)
			secs.append([(x0, -(z - 0.15), y0), (x1, -(z - 0.15), y1), (x1, -(z + 0.15), y1), (x0, -(z + 0.15), y0)])
		G.sweep(beam, secs)
		G.stud(body["Iron"], (0.0, -z, CY + FIN + 0.41), (0.0, 0.0, 1.0), RV)
	for a in (math.pi / 3, math.pi / 2, 2 * math.pi / 3):
		x, y = cpt(FIN + 0.3, a)
		roll(beam, (x, -LZ0, y), (x, -LZ1, y), 0.09, 6)


_entablature = cl_entablature


def training5(body, mk, HW, Z0, Z1):
	# era 5, the capital's hall (LOOKS[5] of TrainingHall.luau), built 2026-11-23 on views/training_views_era5.webp (31 px
	# a stud: the front's and the back's 676 px between the hall's ends are its 21.8; heights from each view's ground
	# line, the lawn, y 0; docs/areas/village-v2/training-remodel.md, "Era 5"): ONE white marble hall 21.8 wide and 13.2
	# deep on a plinth, pilasters with golden capitals and an entablature all round (4.9 to 6.25), a balustrade round a
	# flat deck (the vault over it is a piece of its own: TrainingRoof5, then TrainingVault5); in the front ONE great arch
	# (half 2.6, spring 3.3, crown 4.5) behind a portico of two pairs of free columns under an entablature and a pediment
	# to 11.0 (the shield and its laurels are the module's, clear inside the tympanum); each side of it an arcade of
	# arches RD deep, a balustrade across each foot, the window ours in the wall behind; the sides' arcades of three
	# (the -x side's first is solid behind the tower) and a window bay at the back; the back's double door under a round
	# head in a marble surround with a gold keystone; the ROUND marble tower at the -x front corner to 7.75 (its
	# belvedere, cone or dome are the module's). Windows are ours (`Window_Palace`), the walls whole behind them
	# (window_cut opens them). No rivets: marble and gold have none.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	PL, CAP = 0.8, 0.95  # the plinth's top, its cap's (the pilasters' foot)
	ENT = 4.9  # the entablature's foot (cl_entablature: 1.35 high)
	TOPE, BAL = ENT + 1.35, 1.0  # the cornice's top, the parapet balustrade's height on it
	GA, GS, GR = 2.6, 3.3, 1.2  # the great arch: half its width, its spring, its rise
	AS, RD, P = 3.55, 0.8, 0.45  # the arcades: their spring; how deep their bays are; a pier's width
	PF, CZ, CR = Z0 - 1.9, Z0 - 1.15, 0.55  # the portico's front (the pediment's face), its columns' line and radius
	CX = (3.2, 4.75)  # the columns' x (each side)
	PE, AP = 6.1, 10.15  # the pediment: half its base on the cornice, its apex (the sheet's: low, wider than the portico)
	pitch = (AP - TOPE) / PE
	drop = 0.35 * math.sqrt(1 + pitch * pitch)
	ZP = Z0 + 1.6  # the pediment's roof ends here, over the vault's front
	JOINT = 1.15  # the marble's course lines (landmark-build 29)
	DW, DS = 1.05, 2.3  # the back door: half its width, its spring (a round head to 3.35)
	TX, TZ, TR, TT = -HW, Z0 + 1.0, 2.25, 7.6  # the tower: its middle, its shaft's radius, its cornice's top
	beam, gold = body["Beam"], body["Gold"]

	def cl_entablature(t, u0, u1, v, deep=0.0, _dentil=1.1, ch=0.0):
		# (the capital's mould with its blocks 2 apart: at 1.1 the body broke the phones' budget)
		_entablature(t, u0, u1, v, deep, 2.0, ch)

	def win(u, v, sx, sy):
		# where ours (Window_Palace, its frame 3.2 x 3.0 at scale 1, held at its middle) stands: no course line there
		return (u - 1.6 * sx - 0.1, u + 1.6 * sx + 0.1, v - 1.5 * sy - 0.1, v + 1.5 * sy + 0.1)

	def joints(t, u0, u1, v0, v1, holes=()):
		v = v0 + JOINT
		while v < v1 - 0.3:
			cuts = sorted((a, b) for a, b, c, d in holes if c - 0.05 < v + 0.08 and v < d + 0.05) + [(u1, u1)]
			a = u0
			for ha, hb in cuts:
				if ha - a > 0.4:
					lbox(t["Stone"], a, ha, v, v + 0.08, -0.05, 0.04)
				a = max(a, hb)
			v += JOINT

	def plinth(t, u0, u1, deep=0.3):
		courses(t["Stone"], u0, u1, 0, PL, -0.05, deep, 1, 2.0, blk=pblock)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, PL, CAP, -0.05, deep + 0.08, 0.04)

	def pilaster(t, u, w=0.85):
		cl_pilaster(t, u, CAP, ENT, w, 0.3, True)

	def parapet(t, u0, u1):
		cl_balustrade(t, u0, u1, TOPE, -0.3, BAL, 4.0, 1.1, 4, True)

	def arcade(t, F, u0, u1, ucs, AH):
		# an arcade's skin from u0 to u1: piers RD deep between the open arches (ucs, half AH wide), the spandrels up to
		# the entablature, the wall RD behind where our windows stand, a sill in each bay; each arch's moulded archivolt
		# edged in gold, small impost pilasters on its piers and a balustrade across its foot (F(u): the face at u)
		cs = sorted(ucs)
		ends = [u0] + [(a + b) / 2 for a, b in zip(cs, cs[1:])] + [u1]
		for uc, a, b in zip(cs, ends, ends[1:]):
			arch_core(t["Wall"], uc, AH, AS, AH, a, b, 0, ENT, -RD, 0.0, 3)
			lbox(t["Stone"], uc - AH, uc + AH, 0, CAP, -RD, 0.0)
			a2 = mk()
			ring_band(a2["Beam"], AH, AS, AH, 0.0, 0.2, -0.05, 0.14, n=6)
			ring_band(a2["Gold"], AH, AS, AH, 0.2, 0.27, -0.05, 0.1, n=6)
			for s in (-1, 1):
				# (one impost a pier: the next arch's left one would stand on this one's right)
				if s < 0 or uc == cs[-1]:
					cl_pilaster(a2, s * (AH + 0.2), CAP, AS + 0.15, 0.34, 0.16, True)
			# the balustrade across its foot, between the jambs (no posts: the piers are its ends)
			lbox(a2["Beam"], -AH, AH, CAP, CAP + 0.18, -0.5, -0.1)
			lbox(a2["Beam"], -AH, AH, CAP + 0.75, CAP + 0.95, -0.52, -0.08)
			lbox(a2["Gold"], -AH, AH, CAP + 0.95, CAP + 1.0, -0.42, -0.18)
			k = max(2, rnd(2 * AH / 0.42))
			for i in range(k):
				G.lat(a2["Wall"], [(0.09, CAP + 0.18), (0.14, CAP + 0.38), (0.07, CAP + 0.6), (0.09, CAP + 0.75)], 4,
					-AH + 2 * AH * (i + 0.5) / k, -0.3)
			F(uc).put(body, a2)
		if not cs:
			lbox(t["Wall"], u0, u1, 0, ENT, -RD, 0.0)
		lbox(t["Wall"], u0, u1, 0, ENT, -RD - T, -RD)

	def urn(x, z, y):
		# a gold urn on a marble block at a parapet's corner (the sheet's finials)
		mbox(beam, x - 0.32, x + 0.32, y, y + 0.55, z - 0.32, z + 0.32, 0.03)
		G.lat(gold, [(0.18, y + 0.55), (0.3, y + 0.7), (0.34, y + 0.95), (0.16, y + 1.2), (0.2, y + 1.3), (0.0, y + 1.75)],
			6, x, -z)

	def front_face(o):
		return Face(0, o, -Z0)

	# THE FRONT: the wall round the great arch (archivolt in gold), the arcades each side (the -x side's outer bay is
	# solid: the tower stands before it), the corners, the plinth, the entablature, the wings' balustrade
	t = mk()
	arch_core(t["Wall"], 0, GA, GS, GR, -5.45, 5.45, 0, TOPE)
	ring_band(t["Beam"], GA, GS, GR, 0.0, 0.25, -T - 0.1, 0.25, n=16)
	ring_band(t["Gold"], GA, GS, GR, 0.25, 0.35, -T, 0.2, n=16)
	for s in (-1, 1):
		a, b = sorted((s * 5.45, s * 10.0))
		arcade(t, front_face, a, b, [6.7, 8.75] if s > 0 else [-6.7], 0.8)
		a, b = sorted((s * 10.0, s * HW))
		lbox(t["Wall"], a, b, 0, ENT, -RD - T, 0.0)
		a, b = sorted((s * 5.45, s * HW))
		lbox(t["Wall"], a, b, ENT, TOPE, -T, 0.0)
		a, b = sorted((s * GA, s * (HW + 0.3)))
		plinth(t, a, b)
		pilaster(t, s * 10.45)
		a, b = sorted((s * 5.45, s * (HW + 0.3)))
		cl_entablature(t, a, b, ENT, 0.0, 1.1, 0.0)
	parapet(t, 6.1, HW - 0.3)
	parapet(t, -8.3, -6.1)
	Face(0, 0, -Z0).put(body, t)

	# THE PORTICO: a plinth block under each pair of columns (the way in between them stays at the floor), four marble
	# columns with golden capitals, the entablature over them back to the wall with its two returns, the pediment's
	# field and raking cornices with a gold line under them
	for s in (-1, 1):
		a, b = sorted((s * 2.45, s * 5.55))
		mbox(body["Stone"], a, b, 0, PL, PF + 0.05, Z0, 0.04)
		mbox(beam, a - 0.05, b + 0.05, PL, CAP, PF, Z0, 0.04)
		for x in CX:
			cl_column(beam, gold, s * x, CZ, CAP, ENT, CR, 8, 0.0)
	t = mk()
	cl_entablature(t, -5.55, 5.55, ENT, 0.0, 1.1, 0.0)
	lbox(t["Wall"], -5.55, 5.55, ENT, TOPE, -(Z0 - PF), 0.0)
	ux = (AP - drop - TOPE) / pitch
	G.prism(t["Wall"], [(-ux, TOPE), (ux, TOPE), (0, AP - drop)], -T, 0.0)
	for s in (-1, 1):
		ua = (AP - drop - 0.45 - TOPE) / pitch
		G.bar(t["Beam"], (s * ua, 0.55, TOPE + 0.225), (0, 0.55, AP - drop - 0.225), 1.1, 0.45)
		ub = (AP - drop - 0.57 - TOPE) / pitch
		G.bar(t["Gold"], (s * ub, 0.57, TOPE + 0.06), (0, 0.57, AP - drop - 0.51), 1.14, 0.12)
	Face(0, 0, -PF).put(body, t)
	hp = (Z0 - PF) / 2
	for ang, ox in ((-math.pi / 2, 5.55), (math.pi / 2, -5.55)):
		t = mk()
		cl_entablature(t, -hp, hp, ENT, 0.0, 1.1, 0.0)
		Face(ang, ox, -(PF + Z0) / 2).put(body, t)

	# THE PEDIMENT'S ROOF: two marble slabs from the cornice's overhang back to ZP, a gold fascia on their front ends, a
	# gold roll on the ridge, gold balls at the apex and the eaves; its back gable over the deck
	PY = AP - pitch * PE
	for s in (-1, 1):
		G.prism(beam, [(0, AP), (s * PE, PY), (s * PE, PY - drop), (0, AP - drop)], -ZP, -(PF - 0.6))
		G.bar(gold, (s * PE, -(PF - 0.63), PY - drop / 2), (0, -(PF - 0.63), AP - drop / 2), 0.07, drop + 0.08)
		G.ball(gold, (s * (PE - 0.1), -(PF - 0.25), PY + 0.3), 0.26, 8, 5)
	roll(gold, (0, -(PF - 0.65), AP + 0.08), (0, -ZP, AP + 0.08), 0.16)
	G.ball(gold, (0, -(PF - 0.45), AP + 0.4), 0.32, 8, 5)
	t = mk()
	u8 = (AP - drop - TOPE + 0.1) / pitch
	G.prism(t["Wall"], [(-u8, TOPE - 0.1), (u8, TOPE - 0.1), (0, AP - drop)], -T, 0.0)
	Face(math.pi, 0, -ZP).put(body, t)

	# THE SIDES (+x u = z - ZC, -x u = ZC - z): a corner at the front, an arcade of three (the -x side's first bay solid,
	# the tower before it), a pilaster, a window bay at the back (ours, course lines round it), the plinth, the
	# entablature, the balustrade (the -x side's from behind the tower)
	ZA = (Z0 + 2.358, Z0 + 4.924, Z0 + 7.49)  # the arches' middles (half 1.058, piers 0.45)
	for ang, ox, sg in ((-math.pi / 2, HW, 1), (math.pi / 2, -HW, -1)):
		def F(o, ang=ang, ox=ox, sg=sg):
			return Face(ang, ox, -(ZC + sg * o))

		def U(z, sg=sg):
			return sg * (z - ZC)

		t = mk()
		a, b = sorted((U(Z0 + 0.85), U(Z0 + 9.0)))
		arcade(t, F, a, b, [U(z) for z in (ZA if sg > 0 else ZA[1:])], 1.058)
		a, b = sorted((U(Z0), U(Z0 + 0.85)))
		lbox(t["Wall"], a, b, 0, ENT, -RD - T, 0.0)
		a, b = sorted((U(Z0 + 9.0), U(Z1)))
		lbox(t["Wall"], a, b, 0, ENT, -RD - T, 0.0)
		joints(t, a, b, CAP, ENT, [win(U(Z0 + 11.1), 3.0, 0.6, 1.05)])
		lbox(t["Wall"], -e, e, ENT, TOPE, -T, 0.0)
		plinth(t, -e - 0.3, e + 0.3)
		for z in (Z0 + 0.425, Z0 + 9.425, Z1 - 0.425):
			pilaster(t, U(z))
		cl_entablature(t, -e - 0.3, e + 0.3, ENT, 0.0, 1.1, 0.0)
		parapet(t, -e + 0.3, e - 0.3) if sg > 0 else parapet(t, -e + 0.3, U(Z0 + 3.4))
		Face(ang, ox, -ZC).put(body, t)

	# THE BACK: the wall, its plinth broken at the door, pilasters at the corners and between the bays, four windows'
	# bays (ours), the entablature, the balustrade; the door's two leaves shut under a round head in a moulded marble
	# surround, a gold keystone, gold plates and rings
	bwins = [win(s * u, 2.9, 0.75, 1.15) for s in (-1, 1) for u in (4.2, 8.2)]
	t = mk()
	lbox(t["Wall"], -HW, HW, 0, TOPE, -T, 0.0)
	joints(t, -HW, HW, CAP, ENT, bwins + [(-DW - 0.6, DW + 0.6, 0, DS + DW + 0.9)])
	plinth(t, -HW - 0.3, -DW - 0.6)
	plinth(t, DW + 0.6, HW + 0.3)
	for s in (-1, 1):
		for u in (2.4, 6.0, 10.45):
			pilaster(t, s * u, 0.9)
	cl_entablature(t, -HW - 0.3, HW + 0.3, ENT, 0.0, 1.1, 0.0)
	parapet(t, -HW + 0.3, HW - 0.3)
	for i in range(6):
		ua, ub = -DW + i * DW / 3, -DW + (i + 1) * DW / 3
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = DS + math.sqrt(max(0.0, DW * DW - u_in * u_in))
		lbox(t["Shutters"], ua + 0.02, ub - 0.02, 0.25, top_v, 0.0, 0.1 + (0.04 if i % 2 else 0.0))
	lbox(t["Gold"], -0.03, 0.03, 0.25, DS + DW, 0.0, 0.16)
	for s in (-1, 1):
		a, b = sorted((s * DW, s * (DW + 0.45)))
		lbox(t["Beam"], a, b, 0.25, DS, -0.02, 0.32, 0.03)
		ring(t["Gold"], (s * 0.25, 0.16, 1.6), 0.16, 0.04)
		for v in (0.9, 2.6):
			G.prism(t["Gold"], [(s * 0.52, v - 0.22), (s * 0.74, v), (s * 0.52, v + 0.22), (s * 0.3, v)], 0.08, 0.16)
	ring_band(t["Beam"], DW, DS, DW, 0.0, 0.45, -0.02, 0.32, n=12)
	ring_band(t["Gold"], DW, DS, DW, 0.45, 0.55, -0.02, 0.24, n=12)
	G.prism(t["Gold"], [(-0.24, DS + DW + 0.05), (0.24, DS + DW + 0.05), (0.34, DS + DW + 0.6),
		(-0.34, DS + DW + 0.6)], -0.02, 0.4)
	Face(math.pi, 0, -Z1).put(body, t)

	# THE DECK the parapets stand round (the vault stands on it), urns at the parapet's corners and beside the pediment
	mbox(beam, -HW + 0.05, HW - 0.05, TOPE - 0.3, TOPE, Z0 + 0.05, Z1 - 0.05)
	for x, z in ((HW - 0.3, Z0 + 0.3), (HW - 0.3, Z1 - 0.3), (-HW + 0.3, Z1 - 0.3), (6.75, Z0 + 0.3), (-6.75, Z0 + 0.3)):
		urn(x, z, TOPE)

	# THE TOWER at the -x front corner (half before the front, the hall's corner inside it): a round marble shaft on a
	# plinth, course lines, a gold band between its two windows' rows (ours, the module's), a moulded cornice with a gold
	# ring, its flat top where the module's cone, belvedere and dome stand (7.75)
	X, Y, SD = TX, -TZ, 16
	G.lat(body["Stone"], [(TR + 0.3, 0.0), (TR + 0.3, PL)], SD, X, Y)
	G.lat(beam, [(TR + 0.38, PL), (TR + 0.38, CAP), (TR, CAP + 0.06)], SD, X, Y)
	G.lat(body["Wall"], [(TR, CAP), (TR, TT - 0.6)], SD, X, Y)
	for y in (2.2, 5.6):
		G.lat(beam, [(TR - 0.01, y), (TR + 0.04, y + 0.01), (TR + 0.04, y + 0.08), (TR - 0.01, y + 0.09)], SD, X, Y)
	G.lat(gold, [(TR - 0.02, 3.35), (TR + 0.14, 3.4), (TR + 0.14, 3.7), (TR - 0.02, 3.75)], SD, X, Y)
	G.lat(beam, [(TR, TT - 0.6), (TR + 0.15, TT - 0.5), (TR + 0.15, TT - 0.3), (TR + 0.35, TT - 0.15), (TR + 0.35, TT)],
		SD, X, Y)
	G.lat(gold, [(TR + 0.35, TT), (TR + 0.4, TT + 0.04), (TR + 0.4, TT + 0.12), (TR + 0.3, TT + 0.15)], SD, X, Y)
	G.lat(beam, [(TR + 0.3, TT + 0.15), (TR + 0.3, TT + 0.15)], SD, X, Y, cap_top=True)

	# the floor where the module's pad does not reach
	mbox(body["Stone"], -HW + T, HW - T, 0, 0.24, Z0, Z1 - T)


def training5_vault(dst, HW, Z0, Z1, top, rise, ribs, hv=None, inset=1.0, ve=2.6, across=3, crest=True, finials=False):
	# era 5's vault on the hall's deck (training5): a barrel of blue tiles along the hall, half an ellipsoid at each end
	# (the sheet's rounded ends), tile lines across and along it; `ribs` (levels 48 to 50, TrainingVault5) adds its gold:
	# a rim along its foot, three ribs across, one along the crest and two over each end. One sided: its inside is never
	# seen (the deck under it). (The Dock's era 5 shares it: `hv` its half width, `inset` its ends from the walls, `ve`
	# their length, `across` ribs, no `crest` strip but a third rib over each end, a gold finial on each rib's top)
	HV, VE = HW - 1.0 if hv is None else hv, ve  # its half width at the foot, its ends' length
	ZV0, ZV1 = Z0 + inset, Z1 - inset
	zc0, zc1 = ZV0 + VE, ZV1 - VE
	NA, J = 20, 6
	rib_z = [zc0 + (zc1 - zc0) * i / (across - 1) for i in range(across)]

	def c_at(z):
		d = (zc0 - z) if z < zc0 else (z - zc1) if z > zc1 else 0.0
		return math.sqrt(max(0.0, 1 - (d / VE) ** 2))

	def S(a, z, g=0.0):
		# (`g` out of the surface: on the ends also out along the hall, or a strip there sinks into the tiles)
		c = c_at(z)
		zo = z - g * (zc0 - z) / VE if z < zc0 else z + g * (z - zc1) / VE if z > zc1 else z
		return ((HV + g) * math.cos(a) * c, -zo, top + (rise + g) * math.sin(a) * c)

	zs = [zc0 - VE * math.sin(math.pi / 2 * j / J) for j in range(J, -1, -1)]
	zs += [zc1 + VE * math.sin(math.pi / 2 * j / J) for j in range(J + 1)]
	m = dst["Roof"]
	for z0, z1 in zip(zs, zs[1:]):
		zm = min(max((z0 + z1) / 2, zc0), zc1)
		for k in range(NA):
			a0, a1 = math.pi * k / NA, math.pi * (k + 1) / NA
			q = [S(a0, z0), S(a1, z0), S(a1, z1), S(a0, z1)]
			pts = [p for i, p in enumerate(q) if math.dist(p, q[i - 1]) > 1e-5]
			if len(pts) < 3:
				continue
			n = Vector(pts[1]) - Vector(pts[0])
			n = n.cross(Vector(pts[2]) - Vector(pts[1]))
			mid = sum((Vector(p) for p in pts), Vector()) / len(pts)
			if n.dot(mid - Vector((0, -zm, top))) < 0:
				pts.reverse()
			i0 = m.add(pts)
			m.f.append(tuple(range(i0, i0 + len(pts))))

	def along(dm, a, w, h, z0, z1, n):
		# a strip on the vault at angle a from z0 to z1, `w` wide and `h` proud
		da = w / (2 * HV)
		secs = []
		for i in range(n + 1):
			z = z0 + (z1 - z0) * i / n
			secs.append([S(a - da, z, -0.02), S(a - da, z, h), S(a + da, z, h), S(a + da, z, -0.02)])
		G.sweep(dm, secs)

	def across(dm, z, w, h, n=NA):
		# a strip over the vault at z, `w` wide and `h` proud
		secs = []
		for k in range(n + 1):
			a = math.pi * k / n
			secs.append([S(a, z - w / 2, -0.02), S(a, z - w / 2, h), S(a, z + w / 2, h), S(a, z + w / 2, -0.02)])
		G.sweep(dm, secs)

	# the tile lines (in the tiles' blue, the light draws them): along at every tenth, across every 1.5 and twice on
	# each end
	e0, e1 = ZV0 + 0.25, ZV1 - 0.25
	for k in range(1, 10):
		if not (ribs and crest and k == 5):
			along(m, math.pi * k / 10, 0.08, 0.05, e0, e1, 2 * J + 2)
	z = zc0 + 1.5
	while z < zc1 - 0.7:
		if not (ribs and any(abs(z - rz) < 0.6 for rz in rib_z)):
			across(m, z, 0.08, 0.05, 14)
		z += 1.5
	for d in (0.5, 0.85):
		for zz in (zc0 - VE * d, zc1 + VE * d):
			across(m, zz, 0.08, 0.05, 12)
	if not ribs:
		return
	g = dst["Gold"]
	for a in (0.03, math.pi - 0.03):
		along(g, a, 0.3, 0.1, ZV0 + 0.15, ZV1 - 0.15, 2 * J + 2)
	if crest:
		along(g, math.pi / 2, 0.32, 0.15, ZV0 + 0.1, ZV1 - 0.1, 2 * J + 2)
	for zz in rib_z:
		across(g, zz, 0.34, 0.15)
		if finials:
			y = top + rise + 0.13
			G.lat(g, [(0.2, y), (0.3, y + 0.15), (0.2, y + 0.4), (0.09, y + 0.5), (0.15, y + 0.62), (0.0, y + 0.95)], 6,
				0, -zz)
	for a in (math.pi / 4, 3 * math.pi / 4) if crest else (math.pi / 4, math.pi / 2, 3 * math.pi / 4):
		along(g, a, 0.26, 0.12, ZV0 + 0.2, zc0, J)
		along(g, a, 0.26, 0.12, zc1, ZV1 - 0.2, J)


def training_set(era):
	# every model of one era: the body, and the pieces a level switches (era 1's open truss, closed gable, lookout stand
	# and cabin; the tower of eras 2 to 4 at its two heights; era 3's roof on the stone hall, or its timber storey under
	# that roof; era 5's tiled roof, or its vault behind the pediment)
	if era in TRAINING:
		return TRAINING[era]
	hw, wall_h, rise = T_LOOK[era]
	Z0, Z1 = T_Z0, T_Z1
	ZC, top, e = (Z0 + Z1) / 2, TF + wall_h, (Z1 - Z0) / 2
	tr, gap = T_TOWER[era]
	tx, tz = (-hw, Z0 + 1.0) if era == 5 else (-(hw + tr + gap), Z0 + 3.3)

	paint = T_PAINT[era]
	alias, first = {}, {}
	for k in T_FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in T_FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in T_FIELDS}

	parts = {k: mk() for k in T_NAMES}
	body = parts["body"]
	beam, board = body["Beam"], body["Board"]
	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	sides = ((1, Face(-math.pi / 2, hw, -ZC)), (-1, Face(math.pi / 2, -hw, -ZC)))  # (a side's u is s * (z - ZC))
	corners = ((-1, -1), (1, -1), (1, 1), (-1, 1))

	def round_tower(dst, slot, y1):
		# the round tower's shaft on its stone foot (inside the game's windows, which stand 0.03 off its wall)
		G.lat(dst[slot], [(tr + 0.02, TF + 0.9), (tr + 0.02, y1)], 16, tx, -tz, cap_top=True)
		G.lat(dst["Stone"], [(tr + 0.34, TF), (tr + 0.34, TF + 0.96), (tr + 0.04, TF + 1.12)], 16, tx, -tz)

	def hoop(m, y, h, r0, r1):
		G.lat(m, [(r0, y - h), (r1, y - h + 0.06), (r1, y + h - 0.06), (r0, y + h)], 16, tx, -tz)

	def spoke(dst, slot, a, w, v0, v1, r0, r1, ch=0.05):
		# a block on the round tower's wall, `a` round it
		t = mk()
		lbox(t[slot], -w, w, v0, v1, r0, r1, ch)
		Face(a, tx, -tz).put(dst, t)

	if era == 1:
		# A PLANK BARN, measured on training_views_era1.webp with a pixel grid (0.0434 stud a pixel: the front's 470 px
		# between the corner posts' faces are hw * 2 + 0.4; docs/areas/village-v2/training-remodel.md): the whole front
		# open between two jamb posts under a tie beam on knee braces, a corner post beside each; plank walls on a sill
		# under a plate, a middle post each side, braces up to the plate; the back's plank door in its frame under a
		# louvred vent; three tiers of straw; the lookout tower beside the right wall (-x). The frame is the Garden's
		# standard (landmark-build items 21, 22, 24): ONE post a corner, which both walls run into, every timber's face
		# flush at B1F out of its wall, joints cut tight, rivets only in the gables (dark iron, 0.31 in the game at
		# HouseScale 1.9)
		stone = body["Stone"]
		# (the owner, 2026-11-19: timbers do not all stand out alike, "trông nó quá phẳng". Ranks of the main timber,
		# 0.95 deep and 0.8 wide (ties, plates, sills, rafters), each centred at n -0.125 so the steps show both sides
		# of a truss: posts, studs, king posts 0.7 deep (studs 0.6 wide); mid rails 0.8 deep; braces and struts 0.5
		# deep, 0.48 wide)
		DM, DV, DR, DD = (-0.6, 0.35), (-0.458, 0.207), (-0.505, 0.255), (-0.36, 0.11)
		B1F, PIN, PDEEP, JIN = DV[1], 9.0, 1.0, 7.5  # the posts' face; a corner post's inner x and depth; a jamb's inner x
		POUT = hw + B1F
		PAD, SILL = TF + 1.0, TF + 0.9  # every stone pad's top; the sills'
		FT0, FT1 = TF + 6.8, TF + 7.6  # the tie beams, front and back, their ends on the rafters
		TM = (FT0 + FT1) / 2
		PL0 = top - 0.8  # the side plates' underside
		PITCH = 0.67  # (34 degrees, the front's rafters)
		RL = math.sqrt(1 + PITCH * PITCH)
		RK = 0.8 * RL  # a rafter's depth, plumb
		V9 = TF + 12.8  # the third tier's straw closes over the gables there
		SU = e - PDEEP  # the side walls' ends, at the corner posts

		def rbot(u):
			# a rafter's underside: it seats on the corner post's inner top corner
			return top + PITCH * (PIN - abs(u))

		def rmid(u):
			return rbot(u) + RK / 2

		def under(s):
			return cut_line((s * PIN, top), -s * PITCH, -1)

		def across(s, u):
			# the rafter's middle line straight across from where a timber's middle line meets its underside at |u|
			return s * (u + PITCH * 0.4 / RL), rbot(u) + 0.4 / RL

		def nail(t, u, v):
			# a joint's rivet, its foot just in the flush faces (the Granary's head in the game: 0.31 / 1.9)
			rivet(t, u, v, DM[1] - 0.01, 0.163, "Iron")  # (every head stands on a main timber's face)

		def brace(t, a, b, w, cuts):
			# a brace from a to b (u, v: where its middle line meets the timbers it stops on), its ends cut on them
			du, dv = b[0] - a[0], b[1] - a[1]
			member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), 0.48, *DD, cuts)

		def gplanks(m, u0, u1, v0, v1, cuts, w=0.7):
			# planks() cut to a gable's outline
			k = max(1, round((u1 - u0) / w))
			step = (u1 - u0) / k
			for i in range(-1, k):
				a, b = (u0, u1) if i < 0 else (u0 + i * step + 0.03, u0 + (i + 1) * step - 0.03)
				poly = [(a, v0), (b, v0), (b, v1), (a, v1)]
				for c, nrm in cuts:
					poly = clip(poly, c, nrm)
				if len(poly) >= 3:
					plate(m, poly, -T, -0.04 if i < 0 else (0.05 if i % 2 else 0.0))

		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				# each corner: one post on its stone pad, to the plate
				mbox(stone, s * (PIN + 0.04), s * (POUT + 0.15), TF, PAD, zf - d * (B1F + 0.15), zf + d * (PDEEP + 0.15), 0.08)
				mbox(beam, s * PIN, s * POUT, PAD, top, zf - d * B1F, zf + d * PDEEP, 0.06)
			# the front's jambs on their pads
			mbox(stone, s * (JIN - 0.05), s * (PIN - 0.03), TF, PAD, Z0 - B1F - 0.15, Z0 + PDEEP + 0.15, 0.08)

		def t1_gable(t, closed, back=False):
			# a gable on its tie beam: rafters seated on the corner posts, a strut each side from the tie to the rafter
			# (the back's two studs too, the vent's sides), all running up into the third tier's straw. Its rivets: the
			# struts' and studs' heads on the rafters, the studs' feet on the tie
			bm = t["Beam"]
			if closed:
				gplanks(t["Wall"], -PIN, PIN, FT1 - 0.05, V9, (under(-1), under(1)))
			for s in (-1, 1):
				member(bm, (s * (POUT + 0.6), rmid(POUT + 0.6)), (0, rmid(0)), 0.8, *DM,
					(cut_u(s * POUT, -s), cut_u(0, s), cut_v(top, 1), cut_v(V9, -1)))
				ua, ub = (2.4, 4.7) if back else (2.3, 3.8)
				brace(t, (s * ua, FT1), (s * ub, rbot(ub)), 0.48, (cut_v(FT1, 1), under(s)))
				nail(t, *across(s, ub))
				if back:
					member(bm, (s * 1.55, FT1 - 0.3), (s * 1.55, rmid(1.55) + 1), 0.6, *DV, (cut_v(FT1, 1), under(s)))
					nail(t, s * 1.55, TM)
					nail(t, *across(s, 1.55))
			if back:
				# the louvred vent between the studs
				for v0, v1 in ((TF + 8.57, TF + 9.1), (TF + 10.85, TF + 11.4)):
					lbox(bm, -1.25, 1.25, v0, v1, *DR, 0.04)
				lbox(t["Board"], -1.3, 1.3, TF + 9.1, TF + 10.85, -0.1, 0.06)
				for k in range(4):
					v = TF + 9.2 + k * 0.42
					lbox(bm, -1.3, 1.3, v, v + 0.26, -0.1, 0.16, 0.03)

		# the front: the jamb posts to the tie beam (beside the corner posts, cut on the rafters), knee braces into the
		# beam; nothing else, the whole front open
		t = mk()
		for s in (-1, 1):
			ju = (JIN + PIN) / 2
			member(t["Beam"], (s * ju, PAD - 0.3), (s * ju, FT1 + 1), PIN - JIN, -PDEEP, B1F,
				(cut_v(PAD, 1), cut_v(FT0, -1), under(s)))
			brace(t, (s * JIN, TF + 4.4), (s * 5.2, FT0), 0.48, (cut_u(s * JIN, -s), cut_v(FT0, -1)))
		member(t["Beam"], (-PIN, TM), (PIN, TM), FT1 - FT0, *DM, (under(-1), under(1)))
		front.put(body, t)
		# the sides: a sill between the pads, planks to the plate, a middle post on its pad, braces rising from the
		# corner and middle posts to the plate (the two windows a side are the game's)
		for s, F in sides:
			t = mk()
			lbox(t["Stone"], -0.7, 0.7, TF, PAD, -0.75, B1F + 0.15, 0.08)
			for u0, u1 in ((-SU, -0.6), (0.6, SU)):
				lbox(t["Beam"], u0, u1, TF, SILL, *DM, 0.04)
				planks(t["Wall"], u0, u1, SILL, PL0)
			lbox(t["Beam"], -SU, SU, PL0, top, *DM, 0.05)
			lbox(t["Beam"], -0.6, 0.6, PAD, PL0, *DV, 0.05)
			for d in (1, -1):
				u = -d * SU
				brace(t, (u, TF + 4.0), (u + d * 1.25, PL0), 0.48, (cut_u(u, d), cut_v(PL0, -1)))
				brace(t, (-d * 0.6, TF + 4.0), (-d * 1.74, PL0), 0.48, (cut_u(-d * 0.6, -d), cut_v(PL0, -1)))
			F.put(body, t)
		# the back: the tie beam as the front's, planks to it, the plank door in its frame (jambs under a head), a brace
		# from each corner post to the tie; its gable closed, the vent in it (the two windows are the game's)
		t = mk()
		bm = t["Beam"]
		member(bm, (-PIN, TM), (PIN, TM), FT1 - FT0, *DM, (under(-1), under(1)))
		for s in (-1, 1):
			outer = sorted((s * 2.25, s * PIN))
			lbox(bm, outer[0], outer[1], TF, SILL, *DM, 0.04)
			planks(t["Wall"], outer[0], outer[1], SILL, FT0)
			lbox(bm, s * 1.33, s * 2.25, TF, TF + 4.35, *DV, 0.05)  # (the door's jamb)
			brace(t, (s * PIN, TF + 5.1), (s * 6.3, FT0), 0.48, (cut_u(s * PIN, -s), cut_v(FT0, -1)))
		lbox(bm, -2.25, 2.25, TF + 4.35, TF + 5.1, *DR, 0.05)  # (the door's head)
		planks(t["Wall"], -2.25, 2.25, TF + 5.1, FT0)
		lbox(t["Lower"], -1.33, 1.33, TF, TF + 4.35, -0.3, -0.02)
		for i in range(4):
			lbox(t["Lower"], -1.33 + i * 0.665 + 0.02, -1.33 + (i + 1) * 0.665 - 0.02, TF, TF + 4.33, -0.1, 0.06 if i % 2 else 0.02)
		for v0 in (TF + 0.9, TF + 3.2):
			lbox(t["Board"], -1.25, 1.25, v0, v0 + 0.4, 0.0, 0.16, 0.03)
		ring(t["Gold"], (0.65, 0.12, TF + 2.0), 0.2, 0.06)
		t1_gable(t, True, back=True)
		back.put(body, t)

		def gable_cut(y):
			# the straw laps onto the rafters' outer edge (the rivets on their middle lines show)
			return max(0.0, PIN - (max(y, top) + straw_seat(RK) - top - RK) / PITCH)

		# (each tier fitted to the sheet's outline, front and side, each fringe standing proud of the tier under it; the
		# lower two stop at the gables' rafters, the third runs on across the gables and closes in the ridge)
		roof = body["Roof"]
		straw_tier(roof, ZC, TF + 6.3, TF + 10.6, (11.0, 8.7), (e + 1.2, e + 0.3), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, TF + 10.4, TF + 12.8, (9.0, 6.6), (e + 0.6, e + 0.1), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, TF + 12.6, TF + 14.6, (6.9, 2.0), (e + 0.4, e - 0.8), 1.5, crown=TF + 15.3)
		# the open truss of the first levels (its king post on the tie beam), then the plank gable that closes it (the
		# shield hangs on it)
		t = mk()
		t1_gable(t, False)
		member(t["Beam"], (0, FT1 - 0.3), (0, V9 + 1), 0.6, *DV, (cut_v(FT1, 1), cut_v(V9, -1)))
		nail(t, 0, TM)
		front.put(parts["truss"], t)
		t = mk()
		t1_gable(t, True)
		front.put(parts["gable"], t)
		# the lookout (level 9): four legs leaning in from their pads, two bands, an X in every bay of every face, the
		# deck as high as the hall's third tier (no rivets: it is no gable)
		lk = parts["lookout"]
		DK0, DK1 = TF + 13.3, TF + 14.3

		def leg(y):
			# a leg's middle line, out from the tower's middle, at the height y
			return 2.75 - 0.6 * (y - TF) / 13.3

		for a in corners:
			mbox(lk["Stone"], tx + a[0] * 2.75 - 0.6, tx + a[0] * 2.75 + 0.6, TF, TF + 0.8,
				tz + a[1] * 2.75 - 0.6, tz + a[1] * 2.75 + 0.6, 0.06)
			mbar(lk["Beam"], (tx + a[0] * leg(TF + 0.8), TF + 0.8, tz + a[1] * leg(TF + 0.8)),
				(tx + a[0] * leg(DK0), DK0, tz + a[1] * leg(DK0)), 0.7, 0.7)
		for y0, y1 in ((TF + 3.8, TF + 4.7), (TF + 8.8, TF + 9.7)):
			h = leg((y0 + y1) / 2)
			for d in (-1, 1):
				mbox(lk["Beam"], tx - h - 0.45, tx + h + 0.45, y0, y1, tz + d * h - 0.4, tz + d * h + 0.4, 0.05)
				mbox(lk["Beam"], tx + d * h - 0.4, tx + d * h + 0.4, y0, y1, tz - h + 0.4, tz + h - 0.4, 0.05)
		for y0, y1 in ((TF + 0.8, TF + 3.8), (TF + 4.7, TF + 8.8), (TF + 9.7, DK0)):
			h0, h1 = leg(y0), leg(y1)
			for d in (-1, 1):
				for k, o in ((1, 0.12), (-1, 0.32)):
					# (the second of each X a little further out, so the two cross without fighting)
					mbar(lk["Board"], (tx - k * h0, y0, tz + d * (h0 + o)), (tx + k * h1, y1, tz + d * (h1 + o)), 0.22, 0.42)
					mbar(lk["Board"], (tx + d * (h0 + o), y0, tz - k * h0), (tx + d * (h1 + o), y1, tz + k * h1), 0.22, 0.42)
		mbox(lk["Beam"], tx - 3.05, tx + 3.05, DK0, DK1, tz - 3.05, tz + 3.05, 0.06)
		# the lantern room (level 10): four posts on the deck, a lantern with its cross bars, a ring beam, the straw cap
		# in two tiers and a turned finial (the game's flag mast stands up through it)
		cb, RB = parts["cabin"], TF + 15.8
		for a in corners:
			x, z = tx + a[0] * 2.3, tz + a[1] * 2.3
			mbox(cb["Beam"], x - 0.25, x + 0.25, DK1, RB, z - 0.25, z + 0.25, 0.04)
		mbox(cb["Glass"], tx - 0.85, tx + 0.85, DK1 + 0.2, RB - 0.2, tz - 0.85, tz + 0.85)
		for y0, y1 in ((DK1, DK1 + 0.2), (RB - 0.2, RB)):
			mbox(cb["Beam"], tx - 1.0, tx + 1.0, y0, y1, tz - 1.0, tz + 1.0, 0.04)
		mbox(cb["Beam"], tx - 0.07, tx + 0.07, DK1 + 0.2, RB - 0.2, tz - 0.9, tz + 0.9)
		mbox(cb["Beam"], tx - 0.9, tx + 0.9, DK1 + 0.2, RB - 0.2, tz - 0.07, tz + 0.07)
		ym = (DK1 + RB) / 2
		mbox(cb["Beam"], tx - 0.9, tx + 0.9, ym - 0.07, ym + 0.07, tz - 0.9, tz + 0.9)
		mbox(cb["Beam"], tx - 2.65, tx + 2.65, RB, RB + 0.4, tz - 2.65, tz + 2.65, 0.05)
		cap = M()
		straw_tier(cap, tz, RB + 0.2, TF + 18.6, (3.95, 2.0), (3.95, 2.0), 1.0)
		straw_tier(cap, tz, TF + 18.2, TF + 19.2, (2.2, 0.9), (2.2, 0.9), 1.0, crown=TF + 19.7)
		i0 = len(cb["Roof"].v)
		cb["Roof"].v.extend((x + tx, y, z) for x, y, z in cap.v)
		cb["Roof"].f.extend(tuple(i0 + j for j in f) for f in cap.f)
		G.lat(cb["Beam"], [(0.55, TF + 19.45), (0.55, TF + 19.85), (0.28, TF + 20.0), (0.28, TF + 20.9), (0.42, TF + 21.0),
			(0.48, TF + 21.3), (0.3, TF + 21.65), (0.0, TF + 21.75)], 10, tx, -tz, cap_bottom=True)
	elif era == 2:
		# A HALF-TIMBERED HALL UNDER ONE BIG TILED GABLE, measured on training_views_era2.webp with a pixel grid (0.0417 stud
		# a pixel in the front, centre x 297, ground y 568; docs/areas/village-v2/training-remodel.md, "Era 2"): a wide arch
		# open in the front between blue jamb posts under a ring and a tie beam, the round crest in the plaster gable, three
		# arched windows a side, an arched plank door between two windows at the back, and the square tapering tower on the
		# right (-x) under its own tiled pyramid. The standard of the Granary, Kitchen, Garden and Breeding House
		# (landmark-build items 21, 22, 24, 25, 27, 28): `tile_roof` / `verge_tiles` / `ridge_rolls` (TILE), timbers by rank,
		# one post a corner, a dark iron rivet at each gable joint on the running timber's middle line, every gable's
		# two main rafters flush under the slab and each stud cut on their underside
		roof, stone, low, brown = body["Roof"], body["Stone"], body["Lower"], body["Shutters"]
		P, TH, RW, XE = 0.62, 0.4, 0.5, hw + 0.9  # the roof's pitch (the front's rafters), its slab, a rafter, the eave
		FM = 0.45  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		hy = math.hypot(1, P)
		A = top + 0.1 + P * hw  # the slab's underside at the ridge
		RID = A + TH * hy
		EY = RID - P * XE
		DA = RW * hy  # a rafter's depth, plumb
		UE = XE - 0.05
		PAD = TF + 0.75
		AW, SPR, AR, RING = 7.2, TF + 4.5, 1.9, 0.7  # the front arch's half width, spring, rise and ring
		SG = 3.8  # the front gable's studs
		BX = 3.3  # the back's studs beside the door
		DW, DSP, DR = 1.1, TF + 2.5, 0.4  # the back door's half width, spring and ring (a round arch; 4.4 high in the sheet)
		RAIL0, RAIL1 = TF + 5.0, TF + 5.7  # the rails over the windows

		def bx(m, x0, x1, y0, y1, z0, z1, ch=0.0):
			mbox(m, min(x0, x1), max(x0, x1), y0, y1, min(z0, z1), max(z0, z1), ch)

		def flare(x):
			# how far a verge stands out of its gable: 0.15 at the ridge, 0.9 at the eave
			return 0.15 + 0.75 * min(1.0, abs(x) / XE)

		def rm(u):
			return A - DA / 2 - P * abs(u)  # the rafter's middle line: the rivets' height

		for s in (-1, 1):
			tile_roof(roof, "z", (s * XE, EY), (0, RID), Z0 - 1.0, Z1 + 1.0, TH, cut=lambda x: Z1 + flare(x),
				cut0=lambda x: Z0 - flare(x))
			for sz in (-1, 1):
				zf = lambda x, sz=sz: (Z0 - flare(x) + 0.3) if sz < 0 else (Z1 + flare(x) - 0.3)
				verge_tiles(roof, (s * (XE + 0.05), EY, zf(XE)), (0, RID, zf(0)), off=(s * P * 0.3 / hy, 0.3 / hy, 0))
		ridge_rolls(roof, (0, RID + 0.2, Z0 - 0.4), (0, RID + 0.2, Z1 + 0.4))

		# the hall's four corners: ONE post on its pad, proud of both walls
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				bx(stone, s * (hw - 1.25), s * (hw + 0.5), TF - 0.05, TF + 0.2, zf - d * 0.5, zf + d * 1.2, 0.05)
				bx(beam, s * (hw - 1.15), s * (hw + 0.4), TF + 0.2, PAD, zf - d * 0.4, zf + d * 1.1, 0.06)
				bx(beam, s * (hw - 1.0), s * (hw + FP), PAD, top - 0.4, zf - d * FP, zf + d * 0.9, 0.05)

		def gable(t, front):
			# the plaster under the roof, its two main rafters, the studs cut on their underside, an iron head on each joint
			bm, wl = t["Beam"], t["Wall"]
			plate(wl, [(-hw, top), (hw, top), (hw, top + 0.1), (0, A), (-hw, top + 0.1)], -T, 0)
			for s in (-1, 1):
				plate(bm, [(0, A), (s * UE, A - P * UE), (s * UE, A - P * UE - DA), (0, A - DA)], -0.06, FM)
			under = (cut_line((0, A - DA), -P, -1), cut_line((0, A - DA), P, -1))
			bolt = lambda u, v, n: rivet(t, u, v, n - 0.01, 0.163, "Iron")
			bolt(0, rm(0), FM)  # (the apex)
			if front:
				tm = top + 0.025
				member(bm, (-hw - 1.5, tm), (hw + 1.5, tm), 0.85, -0.06, FM, under)
				for s in (-1, 1):
					member(bm, (s * SG, top), (s * SG, A - 1.0), 0.48, -0.06, FP, (cut_v(top + 0.45, 1),) + under)
					bolt(s * SG, rm(SG), FM)
					bolt(s * SG, tm, FM)
			else:
				# the back: a king post from over the window to the apex
				member(bm, (0, top + 3.3), (0, A), 0.5, -0.06, FP, (cut_v(top + 3.4, 1),) + under)
				bolt(0, top + 3.6, FM)
				bolt(0, rm(0) - 0.6, FM)
				for s in (-1, 1):
					member(bm, (s * BX, top), (s * BX, A - 1.0), 0.48, -0.06, FP, (cut_v(top, 1),) + under)
					bolt(s * BX, rm(BX), FM)  # (the stud's head on the rafter)
					bolt(s * BX, top - 0.2, FM)  # (its foot on the plate)

		# the front: the arch (jamb posts on pads, a ring with its keystone), the plate from each jamb to its corner post
		t = mk()
		bm = t["Beam"]
		arch_wall(t["Wall"], AW, hw, SPR, AR, TF, top)
		ring_band(bm, AW, SPR, AR, -0.05, RING, -0.1, FM)
		for s in (-1, 1):
			lbox(bm, s * (AW - 0.09), s * (AW + RING + 0.3), TF, PAD, -0.14, FM, 0.05)
			lbox(bm, s * AW, s * (AW + RING), PAD, SPR, -0.1, FP, 0.04)
			lbox(bm, s * AW, s * (hw + 0.25), top - 0.4, top, -0.1, FM, 0.04)
			lbox(bm, s * (AW + RING + 0.3), s * (hw - 1.0), TF, TF + 0.5, -0.1, FR, 0.04)
			lbox(bm, s * (AW + RING), s * (hw - 1.0), RAIL0, RAIL1, -0.08, FR, 0.04)
		lbox(bm, -0.45, 0.45, SPR + AR - 0.05, SPR + AR + RING + 0.05, FM - 0.02, FM + 0.1, 0.03)  # (the keystone)
		gable(t, True)
		front.put(body, t)
		# the sides: plaster, the plate and the sill, a rail over the windows, a post between them
		for s, F in sides:
			t = mk()
			bm = t["Beam"]
			wall(t["Wall"], -e, e, TF, top)
			lbox(bm, -e - 0.25, e + 0.25, top - 0.4, top, -0.1, FM, 0.04)
			lbox(bm, -(e - 1.0), e - 1.0, TF, TF + 0.7, -0.08, FM, 0.04)
			lbox(bm, -(e - 1.0), e - 1.0, RAIL0, RAIL1, -0.08, FR, 0.04)
			for u in (-2.3, 2.3):
				lbox(bm, u - 0.32, u + 0.32, TF + 0.7, RAIL0, -0.08, FP, 0.04)
				lbox(bm, u - 0.32, u + 0.32, RAIL1, top - 0.4, -0.08, FP, 0.04)
			F.put(body, t)
		# the back: plaster, the plate, a post each side of the door, a sill under each window; the door a round arch of
		# planks in a blue ring with gold straps and a ring handle (the two windows and the gable's are the game's)
		t = mk()
		bm = t["Beam"]
		wall(t["Wall"], -hw, hw, TF, top)
		lbox(bm, -(hw + 0.25), hw + 0.25, top - 0.4, top, -0.1, FM, 0.04)
		lbox(bm, -(hw - 1.0), hw - 1.0, RAIL0, RAIL1, -0.08, FR, 0.04)
		for s in (-1, 1):
			lbox(bm, s * (BX - 0.28), s * (BX + 0.28), TF + 0.7, RAIL0, -0.08, FP, 0.04)
			lbox(bm, s * (BX - 0.28), s * (BX + 0.28), RAIL1, top - 0.4, -0.08, FP, 0.04)
			lbox(bm, s * (DW + DR), s * (hw - 1.0), TF, TF + 0.7, -0.08, FM, 0.04)
		arc = [(DW * math.cos(a * math.pi / 8), DSP + DW * math.sin(a * math.pi / 8)) for a in range(9)]
		brown = t["Shutters"]
		G.prism(brown, [(-DW, TF), (DW, TF)] + arc, -0.1, 0.06)
		for u in (-0.35, 0.35):
			lbox(brown, u - 0.03, u + 0.03, TF + 0.1, DSP + DW - 0.1, 0.05, 0.12)
		for v in (TF + 0.9, TF + 2.2):
			lbox(t["Gold"], -DW + 0.1, DW - 0.1, v, v + 0.24, 0.05, 0.16, 0.03)
		ring_band(bm, DW, DSP, DW, 0.0, DR, -0.06, 0.2)
		for s in (-1, 1):
			lbox(bm, s * DW, s * (DW + DR), TF, DSP, -0.06, 0.2, 0.03)
		ring(t["Gold"], (0.6, 0.12, TF + 1.6), 0.2, 0.06)
		gable(t, False)
		back.put(body, t)

		# THE TOWER (levels 11+, the tall one from 16): a stone foot, a plaster shaft that tapers, four leaning corner legs,
		# a rail round it and a post on each face the yard sees, a blue band, the lantern storey (the game's lit windows in
		# it) and a tiled pyramid. Absolute module coordinates, as the module's slabs are
		def tower_body(dst, H):
			yG = H - 3.2  # (the module's gallery floor)
			y0, y1 = TF + 0.9, yG - 0.3
			TB0, TB1 = tr + 0.45, tr + 0.15
			half = lambda y: TB0 + (TB1 - TB0) * (y - y0) / (y1 - y0)
			bx(dst["Stone"], tx - tr - 0.65, tx + tr + 0.65, TF, y0, tz - tr - 0.65, tz + tr + 0.65, 0.08)
			tfrustum(dst["Wall"], tx, tz, y0, y1, TB0, TB1)
			for a in corners:
				c0, c1 = half(y0) - 0.1, half(y1) - 0.1
				mbar(dst["Beam"], (tx + a[0] * c0, y0, tz + a[1] * c0), (tx + a[0] * c1, y1, tz + a[1] * c1), 0.9, 0.9)
			rg0, rg1 = TF + 3.3, TF + 4.0
			h = half((rg0 + rg1) / 2)
			for d in (-1, 1):
				bx(dst["Beam"], tx - h - 0.15, tx + h + 0.15, rg0, rg1, tz + d * (h - 0.1), tz + d * (h + 0.2), 0.04)
				bx(dst["Beam"], tx + d * (h - 0.1), tx + d * (h + 0.2), rg0, rg1, tz - h - 0.15, tz + h + 0.15, 0.04)
			for ya, yb in ((y0, rg0), (rg1, y1)):
				h = half((ya + yb) / 2)
				bx(dst["Beam"], tx - 0.3, tx + 0.3, ya, yb, tz - h - 0.2, tz - h + 0.15, 0.04)
				bx(dst["Beam"], tx - h - 0.2, tx - h + 0.15, ya, yb, tz - 0.3, tz + 0.3, 0.04)
			bx(dst["Beam"], tx - tr - 1.05, tx + tr + 1.05, yG - 0.3, yG + 0.6, tz - tr - 1.05, tz + tr + 1.05, 0.06)
			# the lantern storey (its face 0.02 out of the game's slab, where the game's windows stand)
			bx(dst["Wall"], tx - tr - 0.02, tx + tr + 0.02, yG + 0.6, H + 0.6, tz - tr - 0.02, tz + tr + 0.02)
			for a in corners:
				bx(dst["Beam"], tx + a[0] * (tr + 0.02) - 0.3, tx + a[0] * (tr + 0.02) + 0.3, yG + 0.6, H + 0.3,
					tz + a[1] * (tr + 0.02) - 0.3, tz + a[1] * (tr + 0.02) + 0.3, 0.04)
			bx(dst["Board"], tx - tr - 0.9, tx + tr + 0.9, H + 0.1, H + 0.5, tz - tr - 0.9, tz + tr + 0.9, 0.05)
			# the tiled pyramid: four slopes, the hips rolled
			E, ye = tr + 1.4, H + 0.25
			ya = ye + 2.4
			for s in (-1, 1):
				tile_roof(dst["Roof"], "z", (tx + s * E, ye), (tx, ya), tz - E, tz + E, 0.35,
					cut=lambda x: tz + abs(x - tx), cut0=lambda x: tz - abs(x - tx))
				tile_roof(dst["Roof"], "x", (tz + s * E, ye), (tz, ya), tx - E, tx + E, 0.35,
					cut=lambda z: tx + abs(z - tz), cut0=lambda z: tx - abs(z - tz))
			for a in corners:
				ridge_rolls(dst["Roof"], (tx + a[0] * E, ye + 0.2, tz + a[1] * E), (tx, ya + 0.2, tz))

		tower_body(parts["tower"], TF + 13.3)
		tower_body(parts["tall"], TF + 16.3)
	elif era == 3:
		# A STONE HALL WITH ONE GREAT ARCH, remodelled 2026-11-23 on training_views_era3.webp (training-remodel.md, "Era
		# 3"; 27.5 px a stud in the front, heights over the floor) and built as a building, not as the sheet
		# (landmark-build item 29): the ground storey is masonry on all four sides (one plinth course in the plinth tone,
		# block courses as geometry in one stone, a cornice in the dressing at its top), the open arch a ring of
		# voussoirs on piers between two square corner towers whose parapets stand on corbels (their merlons are the
		# module's, level 26), the round turret against the right wall in block courses from its plinth up. Timber only
		# in the gables (each on its tie on the cornice) and, at levels 29-30, in the half-timbered storey that stands on
		# a sill on the cornice: no timber lies on stone, no merlon stands on the roof. The windows are the module's
		# (`Window_Arch`, `Window_Square`): the blocks leave their glass clear
		FM = 0.40  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		stn, lwr, dress = body["Stone"], body["Lower"], body["Frame"]
		PLH = TF + 1.0  # the plinth course's top
		CB0, CB1 = top - 0.5, top - 0.1  # the cornice (its top under the slab's line, top + 0.1)
		ROWS, BL = 6, 2.3  # the walls' courses between the plinth and the cornice, a block's length
		AW, SPR, AR, RG = 5.4, TF + 4.0, 1.9, 1.0  # the great arch: half width, spring, rise, its ring (sheet 5.5, 4.3, 1.6, 1.2)
		TX0, TX1, TZA = 7.3, hw + 0.6, Z0 - 1.8  # the corner towers: inner and outer x, front z
		CT0, CT1, PT0, PT1 = TF + 5.4, TF + 5.9, TF + 6.7, TF + 6.85  # their corbels, parapet, cap
		WY, WX, WS = TF + 3.4, 0.95, 1.15  # the hall's windows (the module's Window_Arch): centre, scale across and up
		DW, DSP, DR, JW = 1.15, TF + 2.9, 0.5, 0.45  # the back door: half width, spring (a round arch), ring, a jamb
		P, TH, OV = rise / hw, 0.4, 0.5  # the roof's pitch, slab, verge overhang
		hy = math.hypot(1, P)
		XE = hw + 0.5
		DA = 0.5 * hy  # a rafter's depth, plumb

		def glass(uc, vc, sx, sy):
			# where a Window_Arch's glass stands at that scale (its piece is 1.24 x 1.53, its middle 0.185 under the frame's)
			c = vc - 0.185 * sy
			return (uc - 0.62 * sx - 0.06, uc + 0.62 * sx + 0.06, c - 0.765 * sy - 0.06, c + 0.765 * sy + 0.06)

		def ring_gap(half, spr, ar, g, jamb):
			# how near the middle a course of blocks may come round an arch of that ring: the jamb under the spring, the
			# ring's outer curve over it, nothing over its crown
			def f(va, vb):
				if vb <= spr:
					return half + jamb
				v = max(va, spr) - spr
				return 0.0 if v >= ar + g else (half + g) * math.sqrt(1 - (v / (ar + g)) ** 2) + 0.02
			return f

		# ---- the front: the arch's piers and the wall over it in courses, the ring, the keystone, the cornice
		t = mk()
		arch_wall(t["Lower"], AW, hw, SPR, AR, TF, CB1)
		stone_course(t["Lower"], -TX0, TX0, PLH, CB0, ROWS, BL, gap=ring_gap(AW, SPR, AR, RG, 0.6))
		stone_course(t["Stone"], -TX0, TX0, TF, PLH, 1, 2.2, gap=lambda va, vb: AW, pp=0.25)
		for s in (-1, 1):
			for k in range(2):  # (each jamb's two big dressed blocks on the plinth)
				v0 = PLH + k * (SPR - PLH) / 2
				pblock(t["Frame"], *sorted((s * AW, s * (AW + (0.6 if k % 2 else 0.9)))), v0 + 0.03, v0 + (SPR - PLH) / 2 - 0.03,
					-0.1, 0.22)
		for i in range(13):
			big = i % 2 == 0
			ring_band(t["Frame"], AW, SPR, AR, -0.05, RG if big else RG - 0.12, -T - 0.1, 0.3 if big else 0.22,
				math.pi * i / 13 + 0.012, math.pi * (i + 1) / 13 - 0.012, 3)
		plate(t["Frame"], [(-0.34, SPR + AR - 0.05), (0.34, SPR + AR - 0.05), (0.5, CB0), (-0.5, CB0)], -T - 0.1, 0.42)
		lbox(t["Frame"], -hw - 0.35, hw + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
		front.put(body, t)
		# ---- the corner towers either side of the arch: a core, the plinth course, block courses, corbels, a parapet
		# course standing out on them and a cap (the front's window is the module's; its merlons are level 26's)
		for s in (-1, 1):
			xa, xb = sorted((s * TX0, s * TX1))
			xc, hx, zc_, hz = (xa + xb) / 2, (xb - xa) / 2, (TZA + Z0) / 2, (Z0 - TZA) / 2
			mbox(lwr, xa + 0.1, xb - 0.1, TF, PT0, TZA + 0.1, Z0)
			for F, half, front_ in ((Face(0, xc, -TZA), hx, True), (Face(-math.pi / 2, xb, -zc_), hz, False),
					(Face(math.pi / 2, xa, -zc_), hz, False)):
				# (the front's courses run over the sides' front ends, so a corner is whole; each side's back end runs into the
				# hall's wall)
				t = mk()
				w = half + (0.12 if front_ else 0.0)
				holes = (glass(0.0, TF + 3.3, 0.8, 0.95),) if front_ else ()
				stone_course(t["Stone"], -half - 0.25, half + 0.25, TF, PLH, 1, 2.2, pp=0.25)
				stone_course(t["Lower"], -w, w, PLH, CT0, 5, 1.6, holes)
				ks = (-1.6, -0.55, 0.55, 1.6) if front_ else (-0.45, 0.45)
				for u in ks:
					lbox(t["Frame"], u - 0.2, u + 0.2, CT0, CT0 + 0.25, -0.1, 0.15)
					lbox(t["Frame"], u - 0.2, u + 0.2, CT0 + 0.25, CT1, -0.1, 0.3)
				stone_course(t["Lower"], -half - 0.3, half + 0.3, CT1, PT0, 1, 1.2, pp=0.3)
				F.put(body, t)
			mbox(dress, xa - 0.38, xb + 0.38, PT0, PT1, TZA - 0.38, Z0, 0.04)
		# ---- the sides: plinth, courses round the windows, quoins at the back corner, the cornice
		for s, F in sides:
			t = mk()
			wall(t["Lower"], -e, e, TF, CB1)
			stone_course(t["Stone"], -e, e, TF, PLH, 1, 2.2, pp=0.25)
			holes = [glass(d * 3.3, WY, WX, WS) for d in (-1, 1) if not (s == -1 and d == 1)]  # (the turret hides that one)
			ql = lambda r: 0.6 if r % 2 == 0 else 1.0
			stone_course(t["Lower"], -e, e, PLH, CB0, ROWS, BL, holes,
				ends=lambda r, s=s: (-e, e - ql(r)) if s > 0 else (-e + ql(r), e))
			lbox(t["Frame"], -e - 0.35, e + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
			F.put(body, t)
		hq = (CB0 - PLH) / ROWS
		for s in (-1, 1):
			for r in range(ROWS):
				y = PLH + r * hq
				lx, lz = (1.0, 0.6) if r % 2 == 0 else (0.6, 1.0)
				mbox(dress, *sorted((s * (hw - lx), s * (hw + 0.14))), y + 0.03, y + hq - 0.03, Z1 - lz, Z1 + 0.14)
		# ---- the back: an arched plank door in a ring of voussoirs on two dressed jambs, two windows, quoins, the cornice
		t = mk()
		arch_wall(t["Lower"], DW, hw, DSP, DW, TF, CB1)
		bl = lambda r: 1.0 if r % 2 == 0 else 0.6
		stone_course(t["Lower"], -hw, hw, PLH, CB0, ROWS, BL, [glass(u, WY, WX, WS) for u in (-5.6, 5.6)],
			ring_gap(DW, DSP, DW, DR, JW), ends=lambda r: (-hw + bl(r), hw - bl(r)))
		stone_course(t["Stone"], -hw - 0.25, hw + 0.25, TF, PLH, 1, 2.2, gap=lambda va, vb: DW + JW, pp=0.25)
		for s in (-1, 1):
			for k in range(2):
				v0 = TF + k * (DSP - TF) / 2
				pblock(t["Frame"], *sorted((s * DW, s * (DW + (JW if k % 2 else JW + 0.15)))), v0 + 0.03, v0 + (DSP - TF) / 2 - 0.03,
					-0.1, 0.2)
		for i in range(7):
			big = i % 2 == 0
			ring_band(t["Frame"], DW, DSP, DW, -0.03, DR if big else DR - 0.08, -T - 0.1, 0.22 if big else 0.16,
				math.pi * i / 7 + 0.02, math.pi * (i + 1) / 7 - 0.02, 3)
		rd = DW - 0.03
		bd = t["Board"]
		G.prism(bd, [(rd, TF)] + [arch_at(rd, DSP, rd, math.pi * k / 8) for k in range(9)] + [(-rd, TF)], -0.1, 0.04)
		for i in range(4):
			ua, ub = -rd + i * rd / 2 + 0.03, -rd + (i + 1) * rd / 2 - 0.03
			um = max(abs(ua), abs(ub))
			lbox(bd, ua, ub, TF + 0.04, DSP + math.sqrt(max(0.0, rd * rd - um * um)) - 0.04, 0.0, 0.1)
		for v in (TF + 0.55, DSP - 0.2):
			lbox(t["Iron"], -rd + 0.06, rd - 0.06, v, v + 0.22, 0.05, 0.15, 0.02)
		ring(t["Iron"], (-0.55, 0.14, TF + 1.6), 0.2, 0.05)
		lbox(t["Frame"], -hw - 0.35, hw + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
		back.put(body, t)

		def t_roof(out, yl):
			# the hall's tiled gable (the TILE standard, item 27), its slab's underside meeting the walls' line at yl
			A = yl + P * hw
			RID = A + TH * hy
			EY = RID - P * XE
			roof = out["Roof"]
			for s in (-1, 1):
				tile_roof(roof, "z", (s * XE, EY), (0, RID), Z0 - OV, Z1 + OV, TH)
				for zv in (Z0 - OV + 0.3, Z1 + OV - 0.3):
					verge_tiles(roof, (s * (XE + 0.05), EY, zv), (0, RID, zv), off=(s * P * 0.3 / hy, 0.3 / hy, 0))
			ridge_rolls(roof, (0, RID + 0.2, Z0 - OV - 0.1), (0, RID + 0.2, Z1 + OV + 0.1))

		def t_gable(t, yl, t0, t1, tie=True):
			# a gable on its tie (t0..t1): plaster up to the slab's underside, the two main rafters flush under it mitred
			# at the apex (item 28), a king post, two posts, a rail between them, a brace each side from the tie up to its
			# post; a dark rivet where a post or the king post stops on the tie or a rafter, and at the apex (item 24)
			A = yl + P * hw
			bm = t["Beam"]
			plate(t["Wall"], [(-hw, t0), (hw, t0), (hw, yl), (0, A), (-hw, yl)], -0.75, 0)
			for s in (-1, 1):
				ue = XE - 0.05
				plate(bm, [(0, A), (s * ue, A - P * ue), (s * ue, A - P * ue - DA), (0, A - DA)], -0.06, FM)
			under = (cut_line((0, A - DA), -P, -1), cut_line((0, A - DA), P, -1))
			rm = lambda u: A - DA / 2 - P * abs(u)
			bolt = lambda u, v: rivet(t, u, v, FM - 0.01, 0.163, "Iron")
			tm = (t0 + t1) / 2
			if tie:
				member(bm, (-hw - 1, tm), (hw + 1, tm), t1 - t0, -0.06, FM, under)
			PX, RV = 3.8, t1 + 2.0
			for s in (-1, 1):
				member(bm, (s * PX, t1 - 0.2), (s * PX, A), 0.5, -0.06, FP, (cut_v(t1, 1),) + under)
				bolt(s * PX, rm(PX))
				bolt(s * PX, tm)
				a, b_ = (s * 6.6, t1), (s * (PX + 0.25), RV - 0.1)
				du, dv = b_[0] - a[0], b_[1] - a[1]
				member(bm, (a[0] - du * 0.3, a[1] - dv * 0.3), (b_[0] + du * 0.3, b_[1] + dv * 0.3), 0.36, -0.06, FB,
					(cut_v(t1, 1), cut_u(s * (PX + 0.25), s)))
			member(bm, (-PX, RV), (PX, RV), 0.4, -0.06, FR, (cut_u(-PX + 0.25, 1), cut_u(PX - 0.25, -1)))
			member(bm, (0, t1 - 0.2), (0, RV), 0.5, -0.06, FP, (cut_v(t1, 1), cut_v(RV - 0.2, -1)))
			member(bm, (0, RV), (0, A), 0.5, -0.06, FP, (cut_v(RV + 0.2, 1),) + under)
			bolt(0, rm(0))
			bolt(0, tm)

		# ---- the roof on the stone hall (levels 21 to 28): its gables' ties on the cornice
		rf = parts["roof"]
		t_roof(rf, top + 0.1)
		for F in (front, back):
			t = mk()
			t_gable(t, top + 0.1, CB1, top + 0.35)
			F.put(rf, t)
		# ---- the half-timbered storey of levels 29 and 30 under the same roof one storey higher: a sill on the cornice,
		# ONE post a corner, posts between the bays, the plate as its head (front and back: the gable's tie), plaster
		# between; a brace in each bay without a window, from a post's foot to the next post's head (the windows,
		# Window_Square, are the module's)
		st = parts["storey"]
		y2 = top + 3.4
		SL1, PL0 = top + 0.35, y2 - 0.45
		PS0, PS1 = y2 - 0.67, y2 - 0.22  # the sides' plates, under the eave's slab
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				mbox(st["Beam"], *sorted((s * (hw - 0.6), s * (hw + FP))), SL1, PL0, *sorted((zf - d * FP, zf + d * 0.6)), 0.05)

		def s_face(t, H, posts, braces, plate_v, gable):
			# one face of the storey between its corner posts; `gable`: the plate is the gable's tie (t_gable draws it), and
			# the front's and back's sill runs on over the sides' ends to close the corner
			bm = t["Beam"]
			ext = FM if gable else 0.0
			lbox(bm, -H - ext, H + ext, CB1, SL1, -0.1, FM, 0.04)
			wall(t["Wall"], -H, H, SL1, plate_v[0] if gable else plate_v[1] + 0.22, n0=-0.75)
			if not gable:
				lbox(bm, -H, H, *plate_v, -0.1, FM, 0.04)
			for u in posts:
				lbox(bm, u - 0.25, u + 0.25, SL1, plate_v[0], -0.1, FP, 0.04)
			for fu, hu in braces:
				k = 1 if hu > fu else -1
				a, b_ = (fu, SL1), (hu, plate_v[0])
				du, dv = b_[0] - a[0], b_[1] - a[1]
				member(bm, (a[0] - du * 0.3, a[1] - dv * 0.3), (b_[0] + du * 0.3, b_[1] + dv * 0.3), 0.36, -0.06, FB,
					(cut_u(fu, k), cut_u(hu, -k), cut_v(SL1, 1), cut_v(plate_v[0], -1)))

		for F in (front, back):
			t = mk()
			s_face(t, hw, (-7.3, -3.8, 0.0, 3.8, 7.3), ((0.25, 3.55), (-0.25, -3.55), (hw - 0.6, 7.55), (-hw + 0.6, -7.55)),
				(PL0, y2), True)
			t_gable(t, y2, PL0, y2)
			F.put(st, t)
		for s, F in sides:
			t = mk()
			s_face(t, e, (-2.2, 2.2), ((-e + 0.6, -2.45), (e - 0.6, 2.45)), (PS0, PS1), False)
			F.put(st, t)
		t_roof(st, y2)
		# ---- THE ROUND TURRET against the right wall at its two heights (level 30 a floor taller, its parapet
		# crenellated): a core, one plinth course, block courses from it up leaving the module's windows clear, corbels,
		# a parapet course on them under a cap, the neck the kit's cone stands on
		for key, H in (("tower", TF + 12.6), ("tall", TF + 16.2)):
			tw = parts[key]
			tall = key == "tall"
			wins = [(-math.pi / 2, TF + 9.8), (math.pi, TF + 4.0), (math.pi, TF + 9.8), (math.pi / 2, TF + 4.0)]
			if tall:
				wins = [(a, TF + y) for a, ys in ((-math.pi / 2, (4.0, 13.5)), (math.pi, (4.0, 8.6, 13.5)),
					(math.pi / 2, (4.0, 8.6))) for y in ys]
			holes = [(a, 0.3, y - 1.0, y + 0.85) for a, y in wins]
			G.lat(tw["Lower"], [(tr + 0.02, TF), (tr + 0.02, H - 0.9), (tr + 0.4, H - 0.9), (tr + 0.4, H + 0.33)], 16, tx, -tz,
				cap_top=True)
			ring_blocks(tw["Stone"], tx, tz, TF, TF + 1.0, tr + 0.38, 1, 14, 0, xmax=-hw - 0.05)
			nr = max(1, round((H - 1.5 - TF - 1.0) / 0.95))
			ring_blocks(tw["Lower"], tx, tz, TF + 1.0, H - 1.5, tr + 0.2, nr, 14, 1, holes, xmax=-hw - 0.05)
			for k in range(14):
				a = (k + 0.5) * 2 * math.pi / 14
				spoke(tw, "Frame", a, 0.2, H - 1.5, H - 1.2, tr, tr + 0.4, 0.0)
				spoke(tw, "Frame", a, 0.2, H - 1.2, H - 0.9, tr, tr + 0.66, 0.0)
			ring_blocks(tw["Lower"], tx, tz, H - 0.9, H + 0.3, tr + 0.66, 1, 16, 0)
			G.lat(tw["Frame"], [(tr + 0.3, H + 0.3), (tr + 0.74, H + 0.3), (tr + 0.74, H + 0.45), (tr + 0.3, H + 0.45)], 16,
				tx, -tz, loop=True)
			# (no neck: the kit's cone stands on the core's top inside the parapet, as the sheet's does)
			if tall:
				for k in range(8):
					spoke(tw, "Lower", k * math.pi / 4 + math.pi / 8, 0.42, H + 0.45, H + 1.3, tr + 0.3, tr + 0.7, 0.05)
	elif era == 4:
		# THE ARMOURED HALL (training4): stone walls in steel, a glass vault, one great open arch; the riveted steel tower
		# at its right end, whole or with its goo core open between ribs
		training4(body, mk, front, back, sides, hw, Z0, Z1, top, rise)
		H, y0 = TF + 16.2, TF + 9.6
		for key, solid in (("tower", H), ("tall", y0)):
			tw = parts[key]
			round_tower(tw, "Lower", solid)
			y = TF + 3.2
			while y <= solid + 1e-6:
				hoop(tw["Beam"], y, 0.2, tr, tr + 0.16)
				for k in range(8):
					a = k * math.pi / 4 + 0.3
					G.stud(tw["Gold"], (tx - (tr + 0.14) * math.sin(a), -tz + (tr + 0.14) * math.cos(a), y),
						(-math.sin(a), math.cos(a), 0), 0.13)
				y += 3.2
			if key == "tall":
				ym = (y0 + H - 1) / 2
				for k in range(6):
					spoke(tw, "Beam", k * math.pi / 3 + 0.5, 0.25, y0 - 0.1, H - 0.98, tr - 0.4, tr + 0.1, 0.04)
				hoop(tw["Beam"], ym, 0.23, tr - 0.5, tr - 0.2)
				G.lat(tw["Lower"], [(tr + 0.16, H - 1.03), (tr + 0.16, H + 0.03)], 16, tx, -tz, cap_bottom=True, cap_top=True)
	else:
		# THE CAPITAL'S HALL, built from its four-side sheet (`training5`, 2026-11-23): one marble hall with a portico,
		# arcades, a balustraded deck and the round tower at its -x front corner; the deck's vault is a piece of its own,
		# plain blue tiles (levels 41 to 47) or with its gold ribs (48 to 50)
		training5(body, mk, hw, Z0, Z1)
		# (the sheet's vault, measured on its side view: 3.5 over the deck, its rounded ends 2.4 long, 0.4 in from the
		# walls; the owner, 2026-11-23: "phần mái của nhà training cũng sai rồi")
		training5_vault(parts["roof"], hw, Z0, Z1, top, 3.5, False, inset=0.4, ve=2.4)
		training5_vault(parts["vault"], hw, Z0, Z1, top, 3.5, True, inset=0.4, ve=2.4)

	def rows(name, d):
		return [(f"{name}_{k}", d[k], (0, 0, 0), k, 35) for k in T_FIELDS if k not in alias and d[k].v]

	TRAINING[era] = {k: rows(T_NAMES[k].format(era), d) for k, d in parts.items()}
	return TRAINING[era]


def training(era, part="body"):
	G.COL.update(T_PAINT[era])
	return training_set(era)[part]


# ---------------------------------------------------------------- the Dock
# (the boathouse on the pond's bank, its whole front open to the water, and the lighthouse beside it. The floor, the
# landing, the fish, the glass, the columns, the battlements, the lighthouse's door, gallery, lantern room and cap and
# the kit's pieces stay the module's)
D_FIELDS = ("Stone", "Wall", "Lower", "Beam", "Gold", "Board", "Roof", "Frame", "Glass", "Shutters", "White", "Red", "Iron")
DF, D_X, D_Z0, D_Z1 = 0.4, -2.0, 28.6, 39.0  # the module's FLOOR, BX, HZ and zb
D_LX, D_LZ = 12.0, 32.5  # the lighthouse's middle
D_LOOK = {1: (7.6, 5.1, 5.4), 2: (8.0, 7.4, 5.9), 3: (8.2, 6.8, 5.4), 4: (8.4, 6.4, 4.6), 5: (8.4, 5.5, 3.0)}  # hw, wallH, rise
D_GROWN = {1: (1, 1), 2: (1, 2), 3: (2, 3), 4: (3, 4), 5: (4, 5)}  # how far the lighthouse has grown: "light", "tall"
D_SAME = dict(Glass=rgb(238, 158, 60), Shutters=rgb(176, 128, 78), White=rgb(244, 240, 230), Red=rgb(204, 62, 54),
	Iron=rgb(60, 60, 66))  # (the rivets in the hamlet's gables, dark as the Granary's)
D_PAINT = {
	1: dict(Stone=rgb(150, 146, 138), Wall=rgb(204, 120, 62), Lower=rgb(176, 96, 46), Beam=rgb(150, 78, 34),
		Gold=rgb(236, 190, 70), Board=rgb(118, 60, 26), Roof=rgb(238, 172, 60), Frame=rgb(160, 86, 36), **D_SAME),
	2: dict(Stone=rgb(214, 206, 188), Wall=rgb(248, 226, 208), Lower=rgb(226, 214, 190), Beam=rgb(66, 88, 206),
		Gold=rgb(236, 190, 70), Board=rgb(46, 60, 150), Roof=rgb(198, 70, 58), Frame=rgb(250, 246, 236), **D_SAME),
	3: dict(Stone=rgb(170, 152, 158), Wall=rgb(248, 228, 220), Lower=rgb(206, 186, 190), Beam=rgb(160, 88, 48),
		Gold=rgb(236, 190, 70), Board=rgb(120, 62, 36), Roof=rgb(190, 62, 50), Frame=rgb(228, 216, 212), **D_SAME),
	4: dict(Stone=rgb(92, 94, 100), Wall=rgb(104, 230, 206), Lower=rgb(112, 108, 106), Beam=rgb(128, 124, 120),
		Gold=rgb(224, 170, 70), Board=rgb(104, 101, 98), Roof=rgb(66, 108, 186), Frame=rgb(140, 136, 132),
			**dict(D_SAME, Iron=rgb(236, 186, 84))),  # (the steel's rivets are gold, as the Training Hall's era 4)
	5: dict(Stone=rgb(226, 210, 206), Wall=rgb(248, 236, 232), Lower=rgb(226, 210, 206), Beam=rgb(240, 226, 222),
		Gold=rgb(236, 192, 76), Board=rgb(236, 192, 76), Roof=rgb(44, 84, 170), Frame=rgb(236, 192, 76), **D_SAME),
}
D_NAMES = dict(body="DockBody{}", truss="DockTruss1", gable="DockGable1", roof="DockRoof{}", storey="DockStorey3",
	vault="DockVault5", light="DockLight{}", tall="DockTall{}")
DOCK = {}


def dock4(body, mk, front, back, sides, hw, Z0, Z1, top, rise):
	# era 4, the steel and glass boathouse (LOOKS[4] of Boathouse.luau), built 2026-11-23 on views/dock_views_era4.webp (the
	# front's 525 px between the pylons are hw * 2 + 0.5, 31 px a stud; docs/areas/village-v2/dock-remodel.md, "Era 4"), as
	# the Training Hall's era 4 (landmark-build 22, 24, 25, 29): dark steel walls on a slate plinth, a glass barrel vault
	# in riveted ribs on the head beams. Steel by rank (`RANK_FACE`): the head beams, plinth bands and the vault's end ribs
	# the proudest, the corner posts, mid posts and mullions behind them, the vault's ribs between, purlins and glazing
	# bars thinner, the X braces and knee braces thinnest; every member lands on the one it meets and a GOLD rivet (the Iron
	# slot) sits on the running member's middle line at a crossing. The whole front is open (the great door, walkable)
	# between two pylons under a head beam on knee braces; the glass end above carries the module's fish ring; the back has
	# a plank door in a steel ring between two posts each side of it and the module's two square windows; the sides are
	# X-braced panels between posts. Windows are the module's (the walls stay whole behind them for window_cut); the goo
	# tubes, the lamps, the pipes and the lighthouse are the module's.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	FM = 0.42  # the main steel's face out of the wall
	FR, P1, FB = (FM * RANK_FACE[k] for k in ("rail", "post", "brace"))
	RV = 0.127  # a rivet's radius (the Granary's head: 0.31 in the game at the Dock's HouseScale 2.45)
	SY0, SB1 = DF + 0.9, DF + 1.25  # the plinth's top, the plinth band's top
	HB0 = top - 0.9  # the head beam's underside
	vm = (HB0 + top) / 2
	PW = 0.9  # a rear corner post's depth into the house
	PIN = hw - PW
	OP = 6.2  # the open front's half width: the pylons stand outside it
	CB0, CB1 = DF + 2.6, DF + 2.9  # the pylon's block top, its band's top
	GN0, GN1 = -0.2, -0.05  # the glass end's thickness
	WU, WV, WS = 4.8, DF + 3.3, 0.8  # the back windows (Window_Square, the module's): middle x, y, scale (frame 3.1 * scale)
	DW, DSP, DR, DRING = 1.3, DF + 3.2, 1.3, 0.4  # the back door: half width, spring, rise, its steel ring
	st, low, beam, cap = body["Stone"], body["Lower"], body["Beam"], body["Frame"]
	nrib = 4  # ribs between the end ribs

	def nail(t, u, v, n):
		rivet(t, u, v, n - 0.01, RV, "Iron")

	def vault_end(t):
		# the glass end on the head beam: its end rib (main rank), two rails and two mullions a side. Every mullion stands on
		# the head beam and runs UP INTO the end rib's band (its top at its inner edge + 0.15), every rail from band to band
		# (its end at the curve at its lower edge + 0.15); a rivet on the rail at each crossing. The rails pass behind the
		# module's fish ring
		plate(t["Wall"], [ell(hw, top, rise, math.pi * k / 24) for k in range(25)], GN0, GN1)
		ring_band(t["Beam"], hw, top, rise, -0.12, 0.4, -0.3, FM, n=24)
		for vr in (top + 1.25, top + 2.85):
			x = hw * math.sqrt(1 - ((vr - 0.1 - top) / rise) ** 2) + 0.15
			lbox(t["Beam"], -x, x, vr - 0.1, vr + 0.1, -0.1, FR)
			for s in (-1, 1):
				for u in (3.2, 6.0):
					nail(t, s * u, vr, FR)
		for s in (-1, 1):
			for u in (3.2, 6.0):
				tv = top + rise * math.sqrt(1 - ((u - 0.11) / hw) ** 2) + 0.15
				lbox(t["Beam"], s * u - 0.11, s * u + 0.11, top, tv, -0.1, P1 - 0.06)

	# the rear corner posts (ONE each, both walls run into it) on dark feet; the front pylons (the front corners' posts)
	for s in (-1, 1):
		mbox(low, s * PIN, s * (hw + P1), SB1 + 0.25, HB0 + 0.05, Z1 - PW, Z1 + P1, 0.03)
		mbox(low, s * (PIN - 0.05), s * (hw + P1 + 0.15), DF, SB1 + 0.25, Z1 - PW - 0.05, Z1 + P1 + 0.15, 0.04)
		xe = hw + P1
		# the pylon: a slate foot, a dark block under a band, a recessed upper stage (the goo tube is the module's); its top
		# is under the head beam, which runs across over it (a cap on the beam under the module's battlement)
		mbox(st, s * (OP - 0.15), s * (xe + 0.15), DF, SY0, Z0 - 0.7, Z0 + 1.9, 0.06)
		mbox(low, s * OP, s * xe, SY0, CB0, Z0 - 0.48, Z0 + 1.7, 0.04)
		mbox(cap, s * (OP - 0.1), s * (xe + 0.1), CB0, CB1, Z0 - 0.58, Z0 + 1.8, 0.04)
		mbox(low, s * OP, s * xe, CB1, HB0, Z0, Z0 + 1.7, 0.03)
		mbox(cap, s * (OP - 0.1), s * (xe + 0.1), top, top + 0.5, Z0 - 0.58, Z0 + 1.8, 0.05)

	# THE FRONT: the head beam across (main rank, a real beam 1.3 deep), a knee brace each side from the pylon's inner
	# face to its underside, the pylon's posts and band, the glass end over it
	t = mk()
	lbox(t["Beam"], -(hw + FM), hw + FM, HB0, top, -0.9, FM, 0.04)
	for s in (-1, 1):
		a, b_ = (s * OP, HB0 - 2.6), (s * (OP - 2.6), HB0)  # (the brace's middle line meets the pylon and the beam there)
		du, dv = b_[0] - a[0], b_[1] - a[1]
		member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b_[0] + du * 0.3, b_[1] + dv * 0.3), 0.5, -0.3, FB,
			(cut_u(s * OP, -s), cut_v(HB0, -1)))
		nail(t, s * (OP - 2.6), vm, FM)  # (its head, on the head beam)
		for u in sorted((s * OP, s * (hw + P1 - 0.5))):  # (the upper stage's two posts)
			lbox(t["Beam"], u, u + 0.5, CB1, HB0, -0.1, P1, 0.03)
	vault_end(t)
	front.put(body, t)

	# THE SIDES (u = s * (z - ZC)): a dark core, the plinth and its band, the head beam, two mid posts (the goo tubes stand on
	# them) that split the wall between the front pylon and the rear post in three bays, an X in each bay (a rivet where
	# it crosses)
	zp = [Z0 + 1.7 + 7.8 * k / 3 for k in (1, 2)]  # (the mid posts' middle lines, in z)
	zs = [Z0 + 1.7] + [z for p in zp for z in (p - 0.35, p + 0.35)] + [Z1 - PW]
	for s, F in sides:
		t = mk()
		lbox(t["Lower"], -e, e, SY0, top, -T, -0.05)
		stone_course(t["Stone"], -(e + 0.1), e + 0.1, DF, SY0, 1, 2.2, pp=0.3)
		lbox(t["Beam"], -(e + FR), e + FR, SY0, SB1, -0.1, FR)
		lbox(t["Beam"], -(e + FM), e + FM, HB0, top, -0.1, FM, 0.04)
		for z in zp:
			u = s * (z - ZC)
			lbox(t["Beam"], u - 0.35, u + 0.35, SB1, HB0, -0.1, P1, 0.03)
		for z0, z1 in ((zs[0], zs[1]), (zs[2], zs[3]), (zs[4], zs[5])):
			a, b_ = sorted((s * (z0 - ZC), s * (z1 - ZC)))
			for p, q in (((a, SB1), (b_, HB0)), ((a, HB0), (b_, SB1))):
				du, dv = q[0] - p[0], q[1] - p[1]
				member(t["Beam"], (p[0] - du * 0.3, p[1] - dv * 0.3), (q[0] + du * 0.3, q[1] + dv * 0.3), 0.3, -0.1, FB,
					(cut_u(a, 1), cut_u(b_, -1), cut_v(SB1, 1), cut_v(HB0, -1)))
			nail(t, (a + b_) / 2, (SB1 + HB0) / 2, FB)
		F.put(body, t)
	# a boss on the lighthouse side's head beam for the main pipe (the module's), at z 32.5
	t = mk()
	lbox(t["Beam"], -1.3 - 0.6, -1.3 + 0.6, HB0 + 0.02, top - 0.02, FM, FM + 0.12, 0.04)
	sides[0][1].put(body, t)

	# THE BACK: a dark core, the plinth round the door, the plank door in a steel ring on two jambs, a post between the door
	# and each window and one outside each, the head beam, a plank liner inside (cut round the windows), the glass end
	t = mk()
	lbox(t["Lower"], -hw, hw, SY0, top, -T, -0.05)
	stone_course(t["Stone"], -(hw + 0.1), hw + 0.1, DF, SY0, 1, 2.2, gap=lambda a, b: DW, pp=0.3)
	lbox(t["Beam"], -(hw + FM), hw + FM, HB0, top, -0.1, FM, 0.04)
	for s in (-1, 1):
		lbox(t["Beam"], s * (DW + DRING), s * (hw + FR), SY0, SB1, -0.1, FR)
		for u in (2.65, 6.8):
			lbox(t["Beam"], s * u - 0.35, s * u + 0.35, SB1, HB0, -0.1, P1, 0.03)
	arcp = [arch_at(DW, DSP, DR, math.pi * k / 10) for k in range(11)]
	G.prism(t["Shutters"], [(-DW, DF), (DW, DF)] + arcp, -0.02, 0.05)
	for i in range(1, 4):
		lbox(t["Shutters"], -DW + i * DW / 2 - 0.03, -DW + i * DW / 2 + 0.03, DF + 0.04, DSP + 0.6, 0.0, 0.09)
	for v in (DF + 0.9, DSP - 0.5):
		lbox(t["Board"], -DW + 0.1, DW - 0.1, v - 0.12, v + 0.12, 0.05, 0.16, 0.03)
	ring_band(t["Beam"], DW, DSP, DR, 0.0, DRING, -0.3, FR, n=10)
	for s in (-1, 1):
		lbox(t["Beam"], s * DW, s * (DW + DRING), DF, DSP, -0.3, FR, 0.03)
	ring(t["Gold"], (0.5, 0.12, DF + 1.9), 0.14, 0.04)
	wh = [(s * WU - 1.3, s * WU + 1.3, WV - 1.3, WV + 1.3) for s in (-1, 1)]
	wh = [(min(a, b), max(a, b), c, d) for a, b, c, d in wh]
	wall(t["Shutters"], -hw + 0.1, hw - 0.1, DF, HB0, wh, -T - 0.1, -T + 0.02)
	for s in (-1, 1):
		for u in (2.65, 6.8):
			lbox(t["Board"], s * u - 0.12, s * u + 0.12, DF, HB0, -T - 0.14, -T - 0.08)  # (the liner's straps behind the posts)
	vault_end(t)
	back.put(body, t)

	# THE VAULT: a glass shell on the head beams from the front's glass to the back's, four ribs between the end ribs (their
	# feet on the head beams), seven purlins running through them on the ribs' backs, a glazing bar mid-bay; a rivet where a
	# purlin crosses a rib at the 45, 90 and 135 degrees of the first and last, at the 90 of the two between
	n = 24
	zr = [Z0 + (Z1 - Z0) * j / (nrib + 1) for j in range(nrib + 2)]
	for k in range(n):
		a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
		lo, hi = (a0, a1) if k < n // 2 else (a1, a0)
		sec = [ell(hw, top, rise, lo, -0.12), ell(hw, top, rise, lo, 0.0), ell(hw, top, rise, hi, 0.0), ell(hw, top, rise, hi, -0.12)]
		G.sweep(body["Wall"], [[(x, -z, y) for x, y in sec] for z in (Z0 + 0.05, Z1 - 0.05)])
	for z in zr[1:-1]:
		secs = []
		for k in range(n + 1):
			(x0, y0), (x1, y1) = (ell(hw, top, rise, math.pi * k / n, gg) for gg in (-0.12, 0.4))
			secs.append([(x0, -(z - 0.2), y0), (x1, -(z - 0.2), y1), (x1, -(z + 0.2), y1), (x0, -(z + 0.2), y0)])
		G.sweep(beam, secs)
	for j, z in enumerate(zr[1:-1], 1):
		for k in ((2, 4, 6) if j in (1, nrib) else (4,)):
			a = math.pi * k / 8
			x, y = ell(hw, top, rise, a, 0.39)
			nx, ny = rise * math.cos(a), hw * math.sin(a)
			ln = math.hypot(nx, ny)
			G.stud(body["Iron"], (x, -z, y), (nx / ln, 0, ny / ln), RV)
	for z0, z1 in zip(zr, zr[1:]):
		z = (z0 + z1) / 2
		secs = []
		for k in range(13):
			(x0, y0), (x1, y1) = (ell(hw, top, rise, math.pi * k / 12, gg) for gg in (-0.12, 0.2))
			secs.append([(x0, -(z - 0.04), y0), (x1, -(z - 0.04), y1), (x1, -(z + 0.04), y1), (x0, -(z + 0.04), y0)])
		G.sweep(beam, secs)
	for k in range(1, 8):
		x, y = ell(hw, top, rise, math.pi * k / 8, 0.26)
		roll(beam, (x, -(Z0 - 0.15), y), (x, -(Z1 + 0.15), y), 0.1, 6)


def dock5(body, mk, HW, Z0, Z1):
	# era 5, the capital's boathouse (LOOKS[5] of Boathouse.luau), built 2026-11-23 on views/dock_views_era5.webp (33 px a
	# stud: the front's 579 px and the back's 575 px between the cornice's ends are hw * 2 + 0.6; heights from each view's
	# ground line, the lawn, y 0; docs/areas/village-v2/dock-remodel.md, "Era 5"), as the Training Hall's era 5: ONE white
	# marble hall 16.8 wide and 10.4 deep on a plinth, pilasters with golden capitals and an entablature all round (4.55
	# to 5.9); in the front ONE great arch (half 3.0, crown 4.2, open to the floor: the way to the landing) behind a
	# portico of two pairs of free columns under an entablature and a pediment to 11.2 (the fish, its ring and laurels are
	# the module's, clear inside the tympanum), a window bay each side; the sides three window bays between pilasters; the
	# back a plain pediment in courses, an arched plank door with a gold ring between two window bays; the vault over the
	# deck is a piece of its own (training5_vault: DockRoof5, then DockVault5), its ends under the two pediments' roofs.
	# Windows are ours (`Window_Palace`), the walls whole behind them (window_cut opens them). The lighthouse stays the
	# module's and its own pieces. No rivets: marble and gold have none.
	ZC, e = (Z0 + Z1) / 2, (Z1 - Z0) / 2
	PL, CAP = 0.75, 0.9  # the plinth's top, its cap's (the pilasters' foot)
	ENT = 4.55  # the entablature's foot (1.35 high)
	TOPE = ENT + 1.35  # the cornice's top: the vault springs there
	GA, GS, GR = 3.0, 3.15, 1.05  # the great arch: half its width, its spring, its rise
	PF, CZ, CR = Z0 - 1.95, Z0 - 1.2, 0.55  # the portico's front (the pediment's face), its columns' line and radius
	CX, PX = (3.95, 5.3), 6.25  # the columns' x (each side), the portico entablature's half length
	# the pediments, measured on the sheet (the owner, 2026-11-23: "chóp tam giác ... bị dựng sai"): low, the front's
	# rakes 4.2 over the cornice on a half base of 6.4, the back's 3.2 on 6.3; each crowned by an attic block (half
	# BH) under a small cap pediment (half CH, its eaves CE and apex CA over the cornice) with the ball and finials
	PE, RISE, BH = 6.4, 4.2, 1.7  # the front: half base, the rakes' rise, the attic block's half width
	PEB, RISEB, BHB = 6.3, 3.2, 1.45  # the back's
	CH, CE, CA = 2.0, 3.4, 4.6  # the cap pediments (both faces)
	JOINT = 1.15  # the marble's course lines
	DW, DS = 0.85, 2.75  # the back door: half its width, its spring (a round head to 3.6)
	beam, gold = body["Beam"], body["Gold"]

	def cl_entablature(t, u0, u1, v):
		# (the capital's mould with its blocks 2 apart, as training5's: the phones' budget)
		_entablature(t, u0, u1, v, 0.0, 2.0, 0.0)

	def win(u, v, sx, sy):
		# where ours (Window_Palace, its frame 3.2 x 3.0 at scale 1, held at its middle) stands: no course line there
		return (u - 1.6 * sx - 0.1, u + 1.6 * sx + 0.1, v - 1.5 * sy - 0.1, v + 1.5 * sy + 0.1)

	def joints(t, u0, u1, v0, v1, holes=()):
		v = v0 + JOINT
		while v < v1 - 0.3:
			cuts = sorted((a, b) for a, b, c, d in holes if c - 0.05 < v + 0.08 and v < d + 0.05) + [(u1, u1)]
			a = u0
			for ha, hb in cuts:
				if ha - a > 0.4:
					lbox(t["Stone"], a, ha, v, v + 0.08, -0.05, 0.04)
				a = max(a, hb)
			v += JOINT

	def plinth(t, u0, u1, deep=0.3):
		courses(t["Stone"], u0, u1, 0, PL, -0.05, deep, 1, 2.0, blk=pblock)
		lbox(t["Beam"], u0 - 0.05, u1 + 0.05, PL, CAP, -0.05, deep + 0.08, 0.04)

	def pilaster(t, u, w=0.85):
		cl_pilaster(t, u, CAP, ENT, w, 0.3, True)

	def pediment(F, zf, zr, back, pe, rise, bh):
		# a low pediment on the cornice, its face at zf (F: that face), its two marble roof slabs from 0.6 before it back
		# to zr (into the vault's end), a gable there; its rakes die into an attic block (half bh, flush with the field)
		# that rises to the cap pediment's eaves; the cap: a ledge, a small gable roofed back to zr, raking cornices, a
		# gold ball at its apex and a finial at each of its eaves; raking cornices and a finial at each eave of the main
		# one, a gold line under its rakes on the front, course lines in the back one's field and block
		pitch = rise / pe
		drop = 0.35 * math.sqrt(1 + pitch * pitch)
		ap, rb, bt = TOPE + rise, TOPE + pitch * (pe - bh), TOPE + CE
		cpitch = (CA - CE) / CH
		cdrop = 0.3 * math.sqrt(1 + cpitch * cpitch)
		d = 1 if back else -1  # (out of the face, in z)
		t = mk()
		ux = (ap - drop - TOPE) / pitch
		field = [(-ux, TOPE), (ux, TOPE), (bh, rb - drop), (bh, bt), (-bh, bt), (-bh, rb - drop)]
		G.prism(t["Wall"], field, -T, 0.0)
		cu = CH - 0.1
		G.prism(t["Wall"], [(-cu, bt), (cu, bt), (0, TOPE + CA - cdrop)], -T, 0.0)
		# (the rakes run up until their top meets the cap's ledge, or to the apex where they stay under it)
		xe = max(0.0, pe - (CE - 0.32 + drop) / pitch)
		ve = TOPE + pitch * (pe - xe) - drop
		for s in (-1, 1):
			ua = (ap - drop - 0.45 - TOPE) / pitch
			G.bar(t["Beam"], (s * ua, 0.55, TOPE + 0.225), (s * xe, 0.55, ve - 0.225), 1.1, 0.45)
			if not back:
				ub = (ap - drop - 0.57 - TOPE) / pitch
				G.bar(t["Gold"], (s * ub, 0.57, TOPE + 0.06), (s * xe, 0.57, ve - 0.51), 1.14, 0.12)
			# the cap's raking cornices
			G.bar(t["Beam"], (s * (CH - 0.2), 0.4, bt + 0.18), (0, 0.4, TOPE + CA - cdrop - 0.18), 0.8, 0.36)
		lbox(t["Beam"], -CH - 0.1, CH + 0.1, bt - 0.32, bt, -0.05, 1.2, 0.04)  # the cap's ledge (over the rakes' ends)
		if back:
			v = TOPE + JOINT
			while v < bt - 0.6:
				h = max((ap - drop - 0.5 - v - 0.08) / pitch - 0.1, bh - 0.1)
				lbox(t["Stone"], -h, h, v, v + 0.08, -0.05, 0.04)
				v += JOINT
		F.put(body, t)
		py = TOPE
		z0, z1 = sorted((zf + d * 0.6, zr))
		zo = zf + d * 0.63  # (the slabs' front ends)
		mbox(body["Wall"], -bh, bh, rb - drop - 0.3, bt, min(zf, zr), max(zf, zr))  # the attic block
		cz0, cz1 = sorted((zf + d * 0.85, zr))
		for s in (-1, 1):
			G.prism(beam, [(s * bh, rb), (s * pe, py), (s * pe, py - drop), (s * bh, rb - drop)], -z1, -z0)
			if not back:
				G.bar(gold, (s * pe, -zo, py - drop / 2), (s * bh, -zo, rb - drop / 2), 0.07, drop + 0.08)
			x, y = s * (pe - 0.15), py + 0.05
			G.lat(gold, [(0.22, y), (0.3, y + 0.15), (0.2, y + 0.4), (0.09, y + 0.5), (0.15, y + 0.62), (0.0, y + 0.95)],
				6, x, -(zf + d * 0.3))
			# the cap's roof slabs, and a finial on each of its eaves
			G.prism(beam, [(0, TOPE + CA), (s * (CH + 0.1), bt), (s * (CH + 0.1), bt - cdrop), (0, TOPE + CA - cdrop)],
				-cz1, -cz0)
			x, y = s * (CH - 0.05), bt + 0.05
			G.lat(gold, [(0.18, y), (0.24, y + 0.12), (0.16, y + 0.32), (0.07, y + 0.4), (0.12, y + 0.5), (0.0, y + 0.78)],
				6, x, -(zf + d * 0.45))
		roll(gold, (0, -(zf + d * 0.85), TOPE + CA + 0.06), (0, -zr, TOPE + CA + 0.06), 0.14)
		G.ball(gold, (0, -(zf + d * 0.55), TOPE + CA + 0.38), 0.32, 8, 5)
		t = mk()
		u8 = (ap - drop - TOPE + 0.1) / pitch
		G.prism(t["Wall"], [(-u8, TOPE - 0.1), (u8, TOPE - 0.1), (bh, rb - drop), (bh, bt), (-bh, bt), (-bh, rb - drop)],
			-T, 0.0)
		G.prism(t["Wall"], [(-cu, bt), (cu, bt), (0, TOPE + CA - cdrop)], -T, 0.0)
		Face(0 if back else math.pi, 0, -zr).put(body, t)

	# THE FRONT: the wall round the great arch (its archivolt edged in gold, a small impost on each jamb), a window bay each
	# side between the portico and the corner pilaster, the plinth, the entablature outside the portico
	fwins = [win(s * 6.65, 2.85, 0.5, 1.05) for s in (-1, 1)]
	t = mk()
	arch_core(t["Wall"], 0, GA, GS, GR, -HW, HW, 0, TOPE)
	ring_band(t["Beam"], GA, GS, GR, 0.0, 0.25, -T - 0.1, 0.25, n=16)
	ring_band(t["Gold"], GA, GS, GR, 0.25, 0.33, -T, 0.2, n=16)
	joints(t, -HW, HW, CAP, ENT, fwins + [(-GA - 0.4, GA + 0.4, 0, ENT)])
	for s in (-1, 1):
		a, b = sorted((s * GA, s * (HW + 0.3)))
		plinth(t, a, b)
		pilaster(t, s * 7.95)
		cl_pilaster(t, s * (GA + 0.2), CAP, GS + 0.15, 0.34, 0.16, True)
		a, b = sorted((s * PX, s * (HW + 0.3)))
		cl_entablature(t, a, b, ENT)
	Face(0, 0, -Z0).put(body, t)

	# THE PORTICO: a plinth block under each pair of columns (the way in between them stays at the floor), four marble
	# columns with golden capitals, the entablature over them back to the wall with its two returns, the pediment
	for s in (-1, 1):
		a, b = sorted((s * (GA + 0.05), s * (PX + 0.05)))
		mbox(body["Stone"], a, b, 0, PL, PF + 0.05, Z0, 0.04)
		mbox(beam, a - 0.05, b + 0.05, PL, CAP, PF, Z0, 0.04)
		for x in CX:
			cl_column(beam, gold, s * x, CZ, CAP, ENT, CR, 8, 0.0)
	t = mk()
	cl_entablature(t, -PX, PX, ENT)
	lbox(t["Wall"], -PX, PX, ENT, TOPE, -(Z0 - PF), 0.0)
	Face(0, 0, -PF).put(body, t)
	hp = (Z0 - PF) / 2
	for ang, ox in ((-math.pi / 2, PX), (math.pi / 2, -PX)):
		t = mk()
		cl_entablature(t, -hp, hp, ENT)
		Face(ang, ox, -(PF + Z0) / 2).put(body, t)
	pediment(Face(0, 0, -PF), PF, Z0 + 1.6, False, PE, RISE, BH)

	# THE SIDES (+x u = z - ZC, -x u = ZC - z): whole walls in courses, three window bays between pilasters (ours in
	# them), the plinth, the entablature
	for ang, ox, sg in ((-math.pi / 2, HW, 1), (math.pi / 2, -HW, -1)):
		t = mk()
		lbox(t["Wall"], -e, e, 0, TOPE, -T, 0.0)
		joints(t, -e, e, CAP, ENT, [win(sg * (z - ZC), 2.85, 0.65, 1.05) for z in (Z0 + 2.0, Z0 + 5.2, Z0 + 8.4)])
		plinth(t, -e - 0.3, e + 0.3)
		for z in (Z0 + 0.4, Z0 + 3.6, Z0 + 6.8, Z1 - 0.4):
			pilaster(t, sg * (z - ZC))
		cl_entablature(t, -e - 0.3, e + 0.3, ENT)
		Face(ang, ox, -ZC).put(body, t)

	# THE BACK: the wall, its plinth broken at the door, pilasters at the corners and beside the door, two window bays
	# (ours), the entablature, the plain pediment; the door's planks under a round head in a moulded marble surround, a
	# gold keystone, a gold ring in its middle and two gold straps
	t = mk()
	lbox(t["Wall"], -HW, HW, 0, TOPE, -T, 0.0)
	joints(t, -HW, HW, CAP, ENT, [win(s * 5.2, 2.85, 0.75, 1.05) for s in (-1, 1)] + [(-DW - 0.6, DW + 0.6, 0, DS + DW + 0.9)])
	plinth(t, -HW - 0.3, -DW - 0.5)
	plinth(t, DW + 0.5, HW + 0.3)
	for s in (-1, 1):
		for u in (2.5, 7.95):
			pilaster(t, s * u)
	cl_entablature(t, -HW - 0.3, HW + 0.3, ENT)
	for i in range(4):
		ua, ub = -DW + i * DW / 2, -DW + (i + 1) * DW / 2
		u_in = ua if abs(ua) < abs(ub) else ub
		top_v = DS + math.sqrt(max(0.0, DW * DW - u_in * u_in))
		lbox(t["Shutters"], ua + 0.02, ub - 0.02, 0.4, top_v, 0.0, 0.1 + (0.04 if i % 2 else 0.0))
	for v in (1.0, 2.5):
		lbox(t["Gold"], -DW + 0.05, DW - 0.05, v, v + 0.14, 0.0, 0.17)
	ring(t["Gold"], (0, 0.18, 1.75), 0.2, 0.05)
	for s in (-1, 1):
		a, b = sorted((s * DW, s * (DW + 0.4)))
		lbox(t["Beam"], a, b, 0.4, DS, -0.02, 0.3, 0.03)
	ring_band(t["Beam"], DW, DS, DW, 0.0, 0.4, -0.02, 0.3, n=12)
	ring_band(t["Gold"], DW, DS, DW, 0.4, 0.48, -0.02, 0.22, n=12)
	G.prism(t["Gold"], [(-0.2, DS + DW + 0.05), (0.2, DS + DW + 0.05), (0.3, DS + DW + 0.55), (-0.3, DS + DW + 0.55)],
		-0.02, 0.38)
	Face(math.pi, 0, -Z1).put(body, t)
	pediment(Face(math.pi, 0, -Z1), Z1, Z1 - 1.6, True, PEB, RISEB, BHB)

	# THE DECK the vault stands on (its underside the ceiling seen through the arch)
	mbox(beam, -HW + 0.05, HW - 0.05, TOPE - 0.3, TOPE, Z0 + 0.05, Z1 - 0.05)


def dock_set(era):
	# every model of one era: the body, the pieces a level switches (era 1's open truss or closed gable; era 3's roof
	# on the stone hall, or its timber storey under that roof; era 5's tiled roof, or its vault behind the pediment)
	# and the lighthouse's shaft at its two heights. The house is drawn round x = 0 and moved to the module's BX.
	if era in DOCK:
		return DOCK[era]
	hw, wall_h, rise = D_LOOK[era]
	Z0, Z1 = D_Z0, D_Z1
	ZC, top, e = (Z0 + Z1) / 2, DF + wall_h, (Z1 - Z0) / 2

	paint = D_PAINT[era]
	alias, first = {}, {}
	for k in D_FIELDS:
		if paint[k] in first:
			alias[k] = first[paint[k]]
		else:
			first[paint[k]] = k

	def mk():
		own = {k: M() for k in D_FIELDS if k not in alias}
		return {k: own[alias.get(k, k)] for k in D_FIELDS}

	parts = {k: mk() for k in D_NAMES}
	body = parts["body"]
	beam, board, stone, gold = body["Beam"], body["Board"], body["Stone"], body["Gold"]
	front, back = Face(0, 0, -Z0), Face(math.pi, 0, -Z1)
	sides = ((1, Face(-math.pi / 2, hw, -ZC)), (-1, Face(math.pi / 2, -hw, -ZC)))  # (a side's u is s * (z - ZC))
	posts = (-hw + 0.35, -hw / 3, hw / 3, hw - 0.35)

	def footing(t, u0, u1):
		# a course of stone under a timber wall, over the floor's edge
		lbox(t["Stone"], u0, u1, -0.3, DF + 0.02, -0.05, 0.22, 0.06)

	def lighthouse(dst, grown):
		# the lighthouse's foot and its tapering shaft (the module's drums stand inside it): whitewash with red bands,
		# then stone with pale courses, steel with hoops, ribs and rivets, marble with gold courses; a neck under the
		# gallery
		y0, r0, r1 = 1.1, 2.5, 1.9
		H, n = 8.5 + 2.6 * grown, 4 + grown
		hd = H / n

		def R(y):
			return r0 + (r1 - r0) * y / H

		def lat(m, prof, **kw):
			G.lat(m, prof, 20, D_LX, -D_LZ, **kw)

		def hoop(m, y, h, g):
			r = R(y - y0)
			lat(m, [(r - 0.05, y - h), (r + g, y - h + 0.05), (r + g, y + h - 0.05), (r - 0.05, y + h)])

		lat(dst["Lower" if era == 4 else "Stone"], [(3.3, -3.0), (3.14, 0.82)])
		lat(dst["Gold" if era >= 4 else "Frame"], [(3.14, 0.8), (3.34, 0.84), (3.34, 1.04), (3.22, 1.1), (r0 - 0.1, 1.1)])
		if era == 3:
			# (stone shows its blocks as geometry, landmark-build item 29: the foot's courses over the water, then the
			# shaft's courses round a darker core, each course a step in the taper, leaving the module's door and its
			# one window clear; a dressed cornice under the gallery, no hoops)
			ring_blocks(dst["Stone"], D_LX, D_LZ, -1.6, 0.78, 3.3, 2, 16, 0)
			lat(dst["Stone"], [(R(0), y0), (R(H), y0 + H)], cap_top=True)
			# (the module's door goes through the courses; its one window sits on the blocks' faces, its back edges on
			# them: the hole the courses left round it showed the core either side of the smaller window of the owner's
			# note of 2026-11-23, which asked that a fixture be checked for fit, not only placed)
			holes = [(-math.pi / 2, 1.0 / r0, y0 - 0.1, y0 + 2.9)]
			nr = max(1, round(H / 0.95))
			hh = H / nr
			for k in range(nr):
				ring_blocks(dst["Lower"], D_LX, D_LZ, y0 + k * hh, y0 + (k + 1) * hh, R((k + 0.5) * hh) + 0.1, 1, 14, k % 2,
					holes)
			lat(dst["Frame"], [(r1, y0 + H - 0.7), (r1 + 0.38, y0 + H - 0.3), (r1 + 0.38, y0 + H)])
			return
		red = {n - 1} | ({n - 3} if era == 2 and grown >= 2 else set())
		slot = "White"
		for k in range(1, n + 1):
			slot = ("Red" if k in red else "White") if era <= 2 else "Stone" if era <= 4 else "Wall"
			lat(dst[slot], [(R((k - 1) * hd), y0 + (k - 1) * hd), (R(k * hd), y0 + k * hd)], cap_top=k == n)
			if k < n and era == 4:
				hoop(dst["Board"], y0 + k * hd, 0.25, 0.16)
			elif k < n and era >= 3:
				hoop(dst["Gold" if era == 5 else "Frame"], y0 + k * hd, 0.12, 0.12)
		lat(dst[slot], [(r1, y0 + H - 0.7), (r1 + 0.28, y0 + H - 0.3), (r1 + 0.28, y0 + H)])
		if era == 4:
			for deg in (-152, -28, 28, 152):
				c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
				mbar(dst["Board"], (D_LX + c * (r0 + 0.1), y0, D_LZ + s * (r0 + 0.1)),
					(D_LX + c * (r1 + 0.1), y0 + H, D_LZ + s * (r1 + 0.1)), 0.3, 0.3)
				if deg < 0:
					for k in range(1, n):
						rr = R(k * hd) + 0.24
						G.stud(dst["Gold"], (D_LX + c * rr, -(D_LZ + s * rr), y0 + k * hd), (c, -s, 0), 0.16)

	if era == 1:
		# A PLANK BOATHOUSE ON PILES, measured on dock_views_era1.webp with a pixel grid (docs/areas/village-v2/
		# dock-remodel.md; 0.0375 stud a pixel: the front's 411 px between the corner posts' outer faces are
		# hw * 2 + 2 * B1F): the whole front open between two corner posts under a tie beam on knee braces, a deck rim
		# on piles under the walls, plank walls to a plate, the back's plank door between two windows under a king
		# post gable, four tiers of straw. The frame is the Training Hall's standard (landmark-build items 22, 24, 25):
		# ONE post a corner, timbers by rank, joints cut tight, rivets only in the gables (dark iron, 0.31 in the game
		# at HouseScale 2.45)
		DM, DV, DR, DD = (-0.6, 0.35), (-0.458, 0.207), (-0.505, 0.255), (-0.36, 0.11)
		B1F, PIN, PDEEP = DV[1], 6.75, 1.05  # the posts' face; a corner post's inner x and depth
		POUT = hw + B1F
		PX = (PIN + POUT) / 2  # a corner post's middle line
		DECK0, DECK1 = DF - 0.7, DF + 0.04  # the deck rim beams (the module's floor top is DF)
		FT0, FT1 = DF + 5.25, DF + 6.2  # the tie beams, front and back, their ends on the rafters
		TM = (FT0 + FT1) / 2
		PL0 = top - 0.7  # the side plates' underside
		PITCH = 0.93  # (43 degrees, the front's rafters)
		RL = math.sqrt(1 + PITCH * PITCH)
		RK = 0.8 * RL  # a rafter's depth, plumb
		V9 = DF + 12.2  # the top tier's straw closes over the gables there (0.1 under its top: the tips stay under its cap)
		SU = e - PDEEP  # the side walls' ends, at the corner posts

		def rbot(u):
			# a rafter's underside: it seats on the corner post's inner top corner
			return top + PITCH * (PIN - abs(u))

		def rmid(u):
			return rbot(u) + RK / 2

		def under(s):
			return cut_line((s * PIN, top), -s * PITCH, -1)

		def across(s, u):
			# the rafter's middle line straight across from where a timber's middle line meets its underside at |u|
			return s * (u + PITCH * 0.4 / RL), rbot(u) + 0.4 / RL

		def nail(t, u, v):
			# a joint's rivet (the Garden's head in the game: 0.31 / 2.45), on a main timber's face
			rivet(t, u, v, DM[1] - 0.01, 0.127, "Iron")

		def brace(t, a, b, w, cuts):
			# a brace from a to b (u, v: where its middle line meets the timbers it stops on), its ends cut on them
			du, dv = b[0] - a[0], b[1] - a[1]
			member(t["Beam"], (a[0] - du * 0.3, a[1] - dv * 0.3), (b[0] + du * 0.3, b[1] + dv * 0.3), w, *DD, cuts)

		def gplanks(m, u0, u1, v0, v1, cuts, w=0.7):
			# planks() cut to a gable's outline
			k = max(1, round((u1 - u0) / w))
			step = (u1 - u0) / k
			for i in range(-1, k):
				a, b = (u0, u1) if i < 0 else (u0 + i * step + 0.03, u0 + (i + 1) * step - 0.03)
				poly = [(a, v0), (b, v0), (b, v1), (a, v1)]
				for c, nrm in cuts:
					poly = clip(poly, c, nrm)
				if len(poly) >= 3:
					plate(m, poly, -T, -0.04 if i < 0 else (0.05 if i % 2 else 0.0))

		def pile(x, z, collar):
			# a round pile down into the water (the mid ones carry a collar under the deck)
			prof = [(0.6, -3.0), (0.6, DECK0 - (0.5 if collar else 0.0))]
			if collar:
				prof += [(0.74, DECK0 - 0.5), (0.74, DECK0 - 0.18), (0.6, DECK0)]
			G.lat(beam, prof, 10, x, -z)

		ZF, ZB = Z0 + 0.42, Z1 - 0.42  # (the piles' and posts' middle lines, front and back)
		for x in (-PX, -hw / 3, hw / 3, PX):
			for z in (ZF, ZB):
				pile(x, z, abs(x) < PX - 1)
		for s in (-1, 1):
			for k in (1, 2):
				pile(s * PX, ZF + (ZB - ZF) * k / 3, True)
			for zf, d in ((Z0, 1), (Z1, -1)):
				# each corner: ONE post to the plate on its deck block
				mbox(beam, s * PIN, s * POUT, DF, top, zf - d * B1F, zf + d * PDEEP, 0.06)
				mbox(beam, s * (PX - 0.73), s * (PX + 0.72), DF - 0.85, DF + 0.1, zf - d * 0.31, zf + d * 1.14, 0.06)
		# the deck's rim beams between the blocks, under the walls
		mbox(beam, -PX + 0.73, PX - 0.73, DECK0, DECK1, Z0 - 0.35, Z0 + 0.6, 0.04)
		mbox(beam, -PX + 0.73, PX - 0.73, DECK0, DECK1, Z1 - 0.6, Z1 + 0.35, 0.04)
		for s in (-1, 1):
			mbox(beam, s * (hw - 0.6), s * (hw + 0.35), DECK0, DECK1, Z0 + 1.14, Z1 - 1.14, 0.04)

		def t1_gable(t, closed, back=False):
			# a gable on its tie beam: rafters seated on the corner posts, a strut each side from the tie to the rafter
			# (the back's king post too), all running up into the top tier's straw. Its rivets: the struts' heads on
			# the rafters, the king post's foot on the tie
			bm = t["Beam"]
			if closed:
				gplanks(t["Wall"], -PIN, PIN, FT1 - 0.05, V9, (under(-1), under(1)))
			for s in (-1, 1):
				member(bm, (s * (POUT + 0.6), rmid(POUT + 0.6)), (0, rmid(0)), 0.8, *DM,
					(cut_u(s * POUT, -s), cut_u(0, s), cut_v(top, 1), cut_v(V9, -1)))
				ua, ub = (0.55, 3.0) if back else (2.4, 3.9)
				brace(t, (s * ua, FT1), (s * ub, rbot(ub)), 0.6, (cut_v(FT1, 1), under(s)))
				nail(t, *across(s, ub))
			if back:
				member(bm, (0, FT1 - 0.3), (0, rbot(0) + 1), 0.7, *DV, (cut_v(FT1, 1), under(-1), under(1)))
				nail(t, 0, TM)

		# the front: a knee brace each side from the corner post to the tie beam; nothing else, the whole front open
		t = mk()
		for s in (-1, 1):
			brace(t, (s * PIN, DF + 3.43), (s * 4.7, FT0), 0.6, (cut_u(s * PIN, -s), cut_v(FT0, -1)))
		member(t["Beam"], (-PIN, TM), (PIN, TM), FT1 - FT0, *DM, (under(-1), under(1)))
		front.put(body, t)
		# the sides: planks between the posts to a plate, a brace rising from each corner post to the plate (the one
		# window a side is the game's)
		for s, F in sides:
			t = mk()
			lbox(t["Beam"], -SU, SU, PL0, top, *DM, 0.05)
			planks(t["Wall"], -SU, SU, DF, PL0)
			for d in (1, -1):
				u = -d * SU
				brace(t, (u, DF + 2.1), (u + d * 1.3, PL0), 0.6, (cut_u(u, d), cut_v(PL0, -1)))
			F.put(body, t)
		# the back: the tie beam as the front's, planks to it, the plank door in its frame (jambs under a head), a
		# brace from each corner post to the tie; its gable closed, the king post in it (the two windows are the game's)
		t = mk()
		bm = t["Beam"]
		member(bm, (-PIN, TM), (PIN, TM), FT1 - FT0, *DM, (under(-1), under(1)))
		for s in (-1, 1):
			outer = sorted((s * 1.75, s * PIN))
			planks(t["Wall"], outer[0], outer[1], DF, FT0)
			lbox(bm, s * 1.05, s * 1.75, DF, DF + 3.4, *DV, 0.05)  # (the door's jamb)
			brace(t, (s * PIN, DF + 3.3), (s * 4.8, FT0), 0.6, (cut_u(s * PIN, -s), cut_v(FT0, -1)))
		lbox(bm, -1.75, 1.75, DF + 3.4, DF + 4.0, *DR, 0.05)  # (the door's head)
		planks(t["Wall"], -1.75, 1.75, DF + 4.0, FT0)
		lbox(t["Lower"], -1.05, 1.05, DF, DF + 3.4, -0.3, -0.02)
		for i in range(4):
			lbox(t["Lower"], -1.05 + i * 0.525 + 0.02, -1.05 + (i + 1) * 0.525 - 0.02, DF, DF + 3.38, -0.1, 0.06 if i % 2 else 0.02)
		for v0 in (DF + 0.3, DF + 2.55):
			lbox(t["Board"], -1.0, 1.0, v0, v0 + 0.4, 0.0, 0.16, 0.03)
		G.ball(t["Gold"], (-0.75, 0.2, DF + 1.45), 0.2)
		t1_gable(t, True, back=True)
		back.put(body, t)

		def gable_cut(y):
			# the straw laps onto the rafters' outer edge (the rivets on their middle lines show)
			return max(0.0, PIN - (max(y, top) + straw_seat(RK) - top - RK) / PITCH)

		# (each tier fitted to the sheet's outline, front and side, each fringe standing proud of the tier under it; the
		# lower three stop at the gables' rafters, the top one runs on across the gables and closes in the crown. The
		# top one's face stays 0.05 out of the rafters' faces (e + 0.35) all the way up, so the rafters, planks and king
		# post end inside it: drawn in to e - 0.5 at its top, the rafters' cut tips stood up out of the crown, the
		# owner's note of 2026-11-23)
		roof = body["Roof"]
		straw_tier(roof, ZC, DF + 4.9, DF + 7.6, (9.17, 7.3), (e + 1.45, e + 0.4), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, DF + 7.4, DF + 9.6, (7.39, 5.1), (e + 0.95, e + 0.25), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, DF + 9.4, DF + 11.3, (5.23, 3.0), (e + 0.6, e + 0.1), 1.3, cut=gable_cut)
		straw_tier(roof, ZC, DF + 11.05, DF + 12.3, (3.08, 1.8), (e + 0.4, e + 0.4), 1.5, crown=DF + 13.0)
		# the open truss of the first levels (its king post on the tie beam), then the plank gable that closes it (the
		# fish hangs on it)
		t = mk()
		t1_gable(t, False)
		member(t["Beam"], (0, FT1 - 0.3), (0, V9 + 1), 0.7, *DV, (cut_v(FT1, 1), cut_v(V9, -1)))
		nail(t, 0, TM)
		front.put(parts["truss"], t)
		t = mk()
		t1_gable(t, True)
		front.put(parts["gable"], t)
	elif era == 2:
		# A HALF-TIMBERED BOATHOUSE UNDER ONE TILED GABLE, measured on dock_views_era2.webp with a pixel grid (docs/areas/
		# village-v2/dock-remodel.md, "Era 2"; the front's 452 px between the corner posts' outer faces are hw * 2 + 0.9,
		# 0.0374 stud a pixel, the back 0.039, each view its own centre): the whole front open between two blue legs
		# (a corner post and a jamb on one pad) under a lintel on haunch braces, a tie beam and the great gable with the
		# gold-ringed fish; plaster walls between blue posts and rails, no window on a side; the back's arched plank door
		# between two arched windows, a round-headed window in its gable. The standard of the Granary, Kitchen, Garden,
		# Breeding House and Training Hall (landmark-build items 22, 24, 25, 27, 28): `tile_roof` / `verge_tiles` /
		# `ridge_rolls` (TILE), timbers by rank, one post a corner, dark iron rivets on the gables' joints (the running
		# timber's middle line), each gable's two main rafters flush under the slab, every stud cut on their underside.
		roof, stone = body["Roof"], body["Stone"]
		P, TH, RW, XE = 0.72, 0.4, 0.9, 9.6  # the roof's pitch (the front's rafters), its slab, a rafter, the eave
		FM = 0.5  # the main timbers' face; rail, post and brace faces by RANK_FACE
		FR, FP, FB = FM * RANK_FACE["rail"], FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		hy = math.hypot(1, P)
		A = top + 0.1 + P * hw  # the slab's underside at the ridge
		RID = A + TH * hy
		EY = RID - P * XE
		DA = RW * hy  # a rafter's depth, plumb
		UE = XE - 0.05
		PAD = DF + 1.3  # the blue pads under the posts
		TIE = 0.95  # the tie beam's height (the lintel under it on the front)
		PL = 0.65  # a side plate's
		PX0, PX1 = hw - 0.3, hw + 0.45  # a corner post's x (a side's face is hw)
		JA, JB = 6.3, 7.2  # the front's jamb posts
		SG, SG2, BG = 3.4, 5.4, 2.9  # the front gable's studs, its small ones; the back's
		DW, DSP, DR = 1.5, DF + 4.0, 0.45  # the back door: half its width, where it arches, its ring
		DPX = 2.36  # the back's posts beside the door
		ZM = Z0 + 0.55 + 0.42 * (Z1 - Z0 - 1.1)  # the sides' middle post (the sheet's, 0.42 of the way back)

		def bx(m, x0, x1, y0, y1, z0, z1, ch=0.0):
			mbox(m, min(x0, x1), max(x0, x1), y0, y1, min(z0, z1), max(z0, z1), ch)

		def flare(x):
			# how far a verge stands out of its gable: 0.15 at the ridge, 0.9 at the eave
			return 0.15 + 0.75 * min(1.0, abs(x) / XE)

		def rm(u):
			return A - DA / 2 - P * abs(u)  # the rafter's middle line: the rivets' height

		for s in (-1, 1):
			tile_roof(roof, "z", (s * XE, EY), (0, RID), Z0 - 1.0, Z1 + 1.0, TH, cut=lambda x: Z1 + flare(x),
				cut0=lambda x: Z0 - flare(x))
			for sz in (-1, 1):
				zf = lambda x, sz=sz: (Z0 - flare(x) + 0.3) if sz < 0 else (Z1 + flare(x) - 0.3)
				verge_tiles(roof, (s * (XE + 0.05), EY, zf(XE)), (0, RID, zf(0)), off=(s * P * 0.3 / hy, 0.3 / hy, 0))
		# (seated as every house's, 0.2 over the apex: lifted to the sheet's 0.45 it floated over the top course in Play,
		# the owner, 2026-11-20: "hàng ngói trên cùng sao nó lại lơ lửng thế kia?")
		ridge_rolls(roof, (0, RID + 0.2, Z0 - 0.4), (0, RID + 0.2, Z1 + 0.4))

		def pad(s, xa, xb, za, zb):
			# a blue pad on a thin stone foot
			bx(stone, s * (xa - 0.08), s * (xb + 0.08), DF - 0.05, DF + 0.2, za - 0.08, zb + 0.08, 0.04)
			bx(beam, s * xa, s * xb, DF + 0.2, PAD, za, zb, 0.06)

		for s in (-1, 1):
			pad(s, JA - 0.15, hw + 0.55, Z0 - 0.45, Z0 + 1.35)  # (one pad under the front's corner post and its jamb)
			pad(s, hw - 0.75, hw + 0.55, Z1 - 1.35, Z1 + 0.45)
			pad(s, hw - 0.75, hw + 0.55, ZM - 0.65, ZM + 0.65)
			# the corner posts (ONE a corner, proud of both walls), to the rafters
			bx(beam, s * PX0, s * PX1, PAD, top - 0.4, Z0 - FP, Z0 + 0.9, 0.05)
			bx(beam, s * PX0, s * PX1, PAD, top - 0.4, Z1 - 0.9, Z1 + FP, 0.05)
			# the jamb of the open front
			bx(beam, s * JA, s * JB, PAD, DF + 4.2, Z0 - FP, Z0 + 0.9, 0.05)

		def gable(t, front):
			# the plaster under the roof, its two main rafters, the tie, the studs cut on the rafters' underside, an iron head
			# on each joint
			bm, wl = t["Beam"], t["Wall"]
			v0 = top - TIE if front else top
			plate(wl, [(-hw, v0), (hw, v0), (hw, top + 0.1), (0, A), (-hw, top + 0.1)], -T, 0)
			for s in (-1, 1):
				plate(bm, [(0, A), (s * UE, A - P * UE), (s * UE, A - P * UE - DA), (0, A - DA)], -0.06, FM)
			under = (cut_line((0, A - DA), -P, -1), cut_line((0, A - DA), P, -1))
			bolt = lambda u, v: rivet(t, u, v, FM - 0.01, 0.127, "Iron")
			tm = top - TIE / 2
			member(bm, (-hw - 1.5, tm), (hw + 1.5, tm), TIE, -0.06, FM, under)
			bolt(0, rm(0))  # (the apex)
			if front:
				for s in (-1, 1):
					member(bm, (s * SG, top - 0.2), (s * SG, A - 1.0), 0.6, -0.06, FP, (cut_v(top - 0.2, 1),) + under)
					member(bm, (s * SG2, top - 0.2), (s * SG2, A - 1.0), 0.45, -0.06, FP, (cut_v(top - 0.2, 1),) + under)
					bolt(s * SG, rm(SG))
					bolt(s * SG, tm)
				member(bm, (0, DF + 11.4), (0, A), 0.75, -0.06, FP, (cut_v(DF + 11.4, 1),) + under)
			else:
				for s in (-1, 1):
					member(bm, (s * BG, top - 0.2), (s * BG, A - 1.0), 0.75, -0.06, FP, (cut_v(top - 0.2, 1),) + under)
					bolt(s * BG, rm(BG))  # (the stud's head on the rafter)
					bolt(s * BG, tm)  # (its foot on the tie)
				# the sill under the gable's window
				lbox(bm, -1.45, 1.45, DF + 8.5, DF + 8.68, -0.06, 0.3, 0.03)

		# the front: the lintel on its haunch braces, a strip of plaster by each jamb (the sheet's gold knee braces and their
		# balls left out: the owner, 2026-11-20, "bỏ 2 thanh màu vàng ở 2 bên nhà cá đi")
		t = mk()
		bm = t["Beam"]
		gable(t, True)
		lbox(bm, -4.97, 4.97, top - TIE - 0.6, top - TIE, -0.06, FR, 0.03)
		for s in (-1, 1):
			member(bm, (s * 6.75, DF + 3.9), (s * 5.1, top - TIE + 0.1), 0.9, -0.06, FR,
				(cut_v(top - TIE, -1), cut_u(s * JB, -s)))
			# (the plaster by the jamb and over it, behind the haunch)
			lbox(t["Wall"], s * JB, s * PX0, PAD, DF + 4.4, -T, 0)
			plate(t["Wall"], [(s * 5.0, DF + 4.4), (s * PX0, DF + 4.4), (s * PX0, top - TIE), (s * 5.0, top - TIE)], -T, 0)
		front.put(body, t)
		# the sides: plaster, the plate and the sill, a rail between the posts, the middle post (no window: the sheet has
		# none on a side)
		for s, F in sides:
			t = mk()
			bm = t["Beam"]
			um = s * (ZM - ZC)
			wall(t["Wall"], -e, e, DF, top)
			lbox(bm, -e - FP, e + FP, top - PL, top, -0.08, FM, 0.04)
			lbox(bm, -e, e, DF + 0.2, DF + 1.1, -0.08, FM, 0.04)
			lbox(bm, -(e - 0.5), e - 0.5, DF + 4.3, DF + 4.95, -0.08, FR, 0.04)
			lbox(bm, um - 0.4, um + 0.4, PAD, top - PL, -0.08, FP, 0.04)
			F.put(body, t)
		# the back: plaster, the rails, a post each side of the door, the door a segmental arch of planks in a blue ring
		# with a gold knob (the two windows and the gable's are the kit's)
		t = mk()
		bm = t["Beam"]
		wall(t["Wall"], -hw, hw, DF, top)
		gable(t, False)
		for s in (-1, 1):
			lbox(bm, s * (DPX + 0.375), s * (PX0 + 0.1), DF + 1.7, DF + 2.3, -0.08, FR, 0.04)
			lbox(bm, s * (DPX - 0.375), s * (DPX + 0.375), DF, top - TIE, -0.08, FP, 0.04)
			lbox(bm, s * (DW + 0.01), s * (DW + DR), DF, DSP, -0.06, FR, 0.03)
			lbox(bm, s * 5.0 - 1.3, s * 5.0 + 1.3, DF + 2.98, DF + 3.18, -0.06, 0.3, 0.03)  # (the windows' sills)
		arc = seg(DW * 2, DSP, 0.7)
		poly = [(-DW, DF), (DW, DF)] + arc
		G.prism(t["Board"], poly, -0.1, 0.06)
		for u in (-0.9, -0.3, 0.3, 0.9):
			lbox(t["Board"], u - 0.03, u + 0.03, DF + 0.1, DSP + 0.5, 0.05, 0.12)
		outer = seg(DW * 2 + DR * 2, DSP, 0.7 + DR)
		plate(bm, arc + outer[::-1], -0.06, FR)
		G.ball(t["Gold"], (-1.04, 0.2, DF + 2.2), 0.22)
		back.put(body, t)
	elif era == 3:
		# A STONE BOATHOUSE WITH ONE BOAT ARCH, remodelled 2026-11-23 on dock_views_era3.webp (dock-remodel.md, "Era 3";
		# 0.034 stud a pixel in the front, heights over the floor) and built as a building, not as the sheet
		# (landmark-build item 29), as the Training Hall's era 3: the ground storey is masonry on all four sides (one
		# plinth course in the plinth tone, block courses as geometry in one stone, a cornice in the dressing at its
		# top), the boat arch a ring of voussoirs in the front wall, quoins at all four corners (the owner, 2026-11-23,
		# took out the two square piers that stood in front of it: "2 cột vuông ở phía trước của nhà cá có thể bỏ đi").
		# Timber only in the gables (each on its tie on the cornice) and, at levels 29-30, in the half-timbered storey on a
		# sill on the cornice: no timber lies on or runs down over stone. The windows are the module's (`Window_Arch`,
		# `Window_Square`): the blocks leave their glass clear
		FM = 0.40  # the main timbers' face; post and brace faces by RANK_FACE
		FP, FB = FM * RANK_FACE["post"], FM * RANK_FACE["brace"]
		dress = body["Frame"]
		PLH = DF + 1.0  # the plinth course's top
		CB0, CB1 = top - 0.5, top - 0.1  # the cornice (its top under the slab's line, top + 0.1)
		ROWS, BL = 6, 2.3  # the walls' courses between the plinth and the cornice, a block's length
		AW, SPR, AR, RG = 5.0, DF + 3.5, 1.7, 0.9  # the boat arch: half width, spring, rise, its ring (outer crown 6.1)
		PX1 = hw + 0.4  # where the gables' ties end, a hand past the cornice
		WY, WX, WS = DF + 3.85, 0.95, 1.15  # the hall's windows (the module's Window_Arch): centre, scale across and up
		SIDE_Z, BACK_U = (Z0 + 2.4, Z0 + 7.2), 4.6  # (each in the middle of its panel)
		DW, DSP, DR, JW = 1.15, DF + 2.9, 0.5, 0.45  # the back door: half width, spring (a round arch), ring, a jamb
		GP = 2.8  # the gables' posts, clear of the fish's riveted ring (outer 1.9, centre 2.5 over the walls' top)
		P, TH, OV = rise / hw, 0.4, 0.45  # the roof's pitch, slab, verge overhang
		hy = math.hypot(1, P)
		XE = hw + 0.5
		DA = 0.5 * hy  # a rafter's depth, plumb

		def glass(uc, vc, sx, sy):
			# where a Window_Arch's glass stands at that scale (its piece is 1.24 x 1.53, its middle 0.185 under the frame's)
			c = vc - 0.185 * sy
			return (uc - 0.62 * sx - 0.06, uc + 0.62 * sx + 0.06, c - 0.765 * sy - 0.06, c + 0.765 * sy + 0.06)

		def ring_gap(half, spr, ar, g, jamb):
			# how near the middle a course of blocks may come round an arch of that ring
			def f(va, vb):
				if vb <= spr:
					return half + jamb
				v = max(va, spr) - spr
				return 0.0 if v >= ar + g else (half + g) * math.sqrt(1 - (v / (ar + g)) ** 2) + 0.02
			return f

		# ---- the front: the wall round the arch in courses between the quoins, the ring, the keystone, the cornice
		t = mk()
		arch_wall(t["Lower"], AW, hw, SPR, AR, DF, CB1)
		bl = lambda r: 1.0 if r % 2 == 0 else 0.6
		stone_course(t["Lower"], -hw, hw, PLH, CB0, ROWS, BL, gap=ring_gap(AW, SPR, AR, RG, 0.6),
			ends=lambda r: (-hw + bl(r), hw - bl(r)))
		stone_course(t["Stone"], -hw - 0.25, hw + 0.25, DF, PLH, 1, 2.2, gap=lambda va, vb: AW, pp=0.25)
		for s in (-1, 1):
			for k in range(2):  # (each jamb's two big dressed blocks on the plinth)
				v0 = PLH + k * (SPR - PLH) / 2
				pblock(t["Frame"], *sorted((s * AW, s * (AW + (0.6 if k % 2 else 0.9)))), v0 + 0.03, v0 + (SPR - PLH) / 2 - 0.03,
					-0.1, 0.22)
		for i in range(13):
			big = i % 2 == 0
			ring_band(t["Frame"], AW, SPR, AR, -0.05, RG if big else RG - 0.12, -T - 0.1, 0.3 if big else 0.22,
				math.pi * i / 13 + 0.012, math.pi * (i + 1) / 13 - 0.012, 3)
		plate(t["Frame"], [(-0.34, SPR + AR - 0.05), (0.34, SPR + AR - 0.05), (0.5, CB0), (-0.5, CB0)], -T - 0.1, 0.42)
		lbox(t["Frame"], -hw - 0.35, hw + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
		front.put(body, t)
		# ---- the sides: plinth, courses round the two windows, quoins at both corners, the cornice
		for s, F in sides:
			t = mk()
			wall(t["Lower"], -e, e, DF, CB1)
			stone_course(t["Stone"], -e, e, DF, PLH, 1, 2.2, pp=0.25)
			holes = [glass(s * (z - ZC), WY, WX, WS) for z in SIDE_Z]
			ql = lambda r: 0.6 if r % 2 == 0 else 1.0
			stone_course(t["Lower"], -e, e, PLH, CB0, ROWS, BL, holes, ends=lambda r: (-e + ql(r), e - ql(r)))
			lbox(t["Frame"], -e - 0.35, e + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
			F.put(body, t)
		hq = (CB0 - PLH) / ROWS
		for s in (-1, 1):
			for r in range(ROWS):
				y = PLH + r * hq
				lx, lz = (1.0, 0.6) if r % 2 == 0 else (0.6, 1.0)
				xs = sorted((s * (hw - lx), s * (hw + 0.14)))
				mbox(dress, *xs, y + 0.03, y + hq - 0.03, Z1 - lz, Z1 + 0.14)
				mbox(dress, *xs, y + 0.03, y + hq - 0.03, Z0 - 0.14, Z0 + lz)
		# ---- the back: an arched plank door in a ring of voussoirs on two dressed jambs, two windows, quoins, the cornice
		t = mk()
		arch_wall(t["Lower"], DW, hw, DSP, DW, DF, CB1)
		bl = lambda r: 1.0 if r % 2 == 0 else 0.6
		stone_course(t["Lower"], -hw, hw, PLH, CB0, ROWS, BL, [glass(u, WY, WX, WS) for u in (-BACK_U, BACK_U)],
			ring_gap(DW, DSP, DW, DR, JW), ends=lambda r: (-hw + bl(r), hw - bl(r)))
		stone_course(t["Stone"], -hw - 0.25, hw + 0.25, DF, PLH, 1, 2.2, gap=lambda va, vb: DW + JW, pp=0.25)
		for s in (-1, 1):
			for k in range(2):
				v0 = DF + k * (DSP - DF) / 2
				pblock(t["Frame"], *sorted((s * DW, s * (DW + (JW if k % 2 else JW + 0.15)))), v0 + 0.03,
					v0 + (DSP - DF) / 2 - 0.03, -0.1, 0.2)
		for i in range(7):
			big = i % 2 == 0
			ring_band(t["Frame"], DW, DSP, DW, -0.03, DR if big else DR - 0.08, -T - 0.1, 0.22 if big else 0.16,
				math.pi * i / 7 + 0.02, math.pi * (i + 1) / 7 - 0.02, 3)
		rd = DW - 0.03
		bd = t["Board"]
		G.prism(bd, [(rd, DF)] + [arch_at(rd, DSP, rd, math.pi * k / 8) for k in range(9)] + [(-rd, DF)], -0.1, 0.04)
		for i in range(4):
			ua, ub = -rd + i * rd / 2 + 0.03, -rd + (i + 1) * rd / 2 - 0.03
			um = max(abs(ua), abs(ub))
			lbox(bd, ua, ub, DF + 0.04, DSP + math.sqrt(max(0.0, rd * rd - um * um)) - 0.04, 0.0, 0.1)
		for v in (DF + 0.55, DSP - 0.2):
			lbox(t["Iron"], -rd + 0.06, rd - 0.06, v, v + 0.22, 0.05, 0.15, 0.02)
		ring(t["Iron"], (-0.55, 0.14, DF + 1.6), 0.2, 0.05)
		lbox(t["Frame"], -hw - 0.35, hw + 0.35, CB0, CB1, -0.1, 0.35, 0.04)
		back.put(body, t)

		def d_roof(out, yl):
			# the hall's tiled gable (the TILE standard, item 27), its slab's underside meeting the walls' line at yl
			A = yl + P * hw
			RID = A + TH * hy
			EY = RID - P * XE
			roof = out["Roof"]
			for s in (-1, 1):
				tile_roof(roof, "z", (s * XE, EY), (0, RID), Z0 - OV, Z1 + OV, TH)
				for zv in (Z0 - OV + 0.3, Z1 + OV - 0.3):
					verge_tiles(roof, (s * (XE + 0.05), EY, zv), (0, RID, zv), off=(s * P * 0.3 / hy, 0.3 / hy, 0))
			ridge_rolls(roof, (0, RID + 0.2, Z0 - OV - 0.1), (0, RID + 0.2, Z1 + OV + 0.1))

		def d_gable(t, yl, t0, t1):
			# a gable on its tie (t0..t1, its ends on the piers or the walls): plaster up to the slab's underside, the two
			# main rafters flush under it mitred at the apex (item 28), a king post the fish hangs on, two posts clear of
			# the fish's ring, a brace each side from the tie up to its post; a dark rivet where a post or the king post
			# stops on the tie or a rafter, and at the apex (item 24)
			A = yl + P * hw
			bm = t["Beam"]
			plate(t["Wall"], [(-hw, t0), (hw, t0), (hw, yl), (0, A), (-hw, yl)], -0.75, 0)
			for s in (-1, 1):
				ue = XE - 0.05
				plate(bm, [(0, A), (s * ue, A - P * ue), (s * ue, A - P * ue - DA), (0, A - DA)], -0.06, FM)
			under = (cut_line((0, A - DA), -P, -1), cut_line((0, A - DA), P, -1))
			rm = lambda u: A - DA / 2 - P * abs(u)
			bolt = lambda u, v: rivet(t, u, v, FM - 0.01, 0.127, "Iron")
			tm = (t0 + t1) / 2
			member(bm, (-PX1, tm), (PX1, tm), t1 - t0, -0.06, FM, under)
			for s in (-1, 1):
				member(bm, (s * GP, t1 - 0.2), (s * GP, A), 0.5, -0.06, FP, (cut_v(t1, 1),) + under)
				bolt(s * GP, rm(GP))
				bolt(s * GP, tm)
				hu = GP + 0.25
				a, b_ = (s * 4.6, t1), (s * hu, t1 + 1.5)  # (a knee brace at 45 degrees, clear of the rafter)
				du, dv = b_[0] - a[0], b_[1] - a[1]
				member(bm, (a[0] - du * 0.3, a[1] - dv * 0.3), (b_[0] + du * 0.3, b_[1] + dv * 0.3), 0.36, -0.06, FB,
					(cut_v(t1, 1), cut_u(s * hu, s)) + under)
			member(bm, (0, t1 - 0.2), (0, A), 0.5, -0.06, FP, (cut_v(t1, 1),) + under)
			bolt(0, rm(0))
			bolt(0, tm)

		# ---- the roof on the stone hall (levels 21 to 28): its gables' ties on the cornice
		rf = parts["roof"]
		d_roof(rf, top + 0.1)
		for F in (front, back):
			t = mk()
			d_gable(t, top + 0.1, CB1, top + 0.35)
			F.put(rf, t)
		# ---- the half-timbered storey of levels 29 and 30 (the module's 3 studs) under the same roof one storey higher:
		# a sill on the cornice, ONE post a corner, posts between the bays, the plate as its head (front and back: the
		# gable's tie), plaster between; a brace in each bay without a window (the windows, Window_Square, are the
		# module's: two in the front and the back, one in each side's middle bay)
		st = parts["storey"]
		y2 = top + 3.0
		SL1, PL0 = top + 0.35, y2 - 0.45
		PS0, PS1 = y2 - 0.67, y2 - 0.22  # the sides' plates, under the eave's slab
		for s in (-1, 1):
			for zf, d in ((Z0, 1), (Z1, -1)):
				mbox(st["Beam"], *sorted((s * (hw - 0.6), s * (hw + FP))), SL1, PL0, *sorted((zf - d * FP, zf + d * 0.6)), 0.05)

		def s_face(t, H, posts, braces, plate_v, gable):
			# one face of the storey between its corner posts; `gable`: the plate is the gable's tie (d_gable draws it)
			bm = t["Beam"]
			ext = FM if gable else 0.0
			lbox(bm, -H - ext, H + ext, CB1, SL1, -0.1, FM, 0.04)
			wall(t["Wall"], -H, H, SL1, plate_v[0] if gable else plate_v[1] + 0.22, n0=-0.75)
			if not gable:
				lbox(bm, -H, H, *plate_v, -0.1, FM, 0.04)
			for u in posts:
				lbox(bm, u - 0.25, u + 0.25, SL1, plate_v[0], -0.1, FP, 0.04)
			for fu, hu in braces:
				k = 1 if hu > fu else -1
				a, b_ = (fu, SL1), (hu, plate_v[0])
				du, dv = b_[0] - a[0], b_[1] - a[1]
				member(bm, (a[0] - du * 0.3, a[1] - dv * 0.3), (b_[0] + du * 0.3, b_[1] + dv * 0.3), 0.36, -0.06, FB,
					(cut_u(fu, k), cut_u(hu, -k), cut_v(SL1, 1), cut_v(plate_v[0], -1)))

		for F in (front, back):
			t = mk()
			s_face(t, hw, (-5.4, -2.0, 0.0, 2.0, 5.4), ((hw - 0.6, 5.65), (-hw + 0.6, -5.65), (1.75, 0.25), (-1.75, -0.25)),
				(PL0, y2), True)
			d_gable(t, y2, PL0, y2)
			F.put(st, t)
		for s, F in sides:
			t = mk()
			s_face(t, e, (-1.8, 1.8), ((-e + 0.6, -2.05), (e - 0.6, 2.05)), (PS0, PS1), False)
			F.put(st, t)
		d_roof(st, y2)
	elif era == 4:
		dock4(body, mk, front, back, sides, hw, Z0, Z1, top, rise)
	else:
		# THE CAPITAL'S BOATHOUSE, built from its four-side sheet (`dock5`, 2026-11-23): one marble hall with a portico
		# and the great arch, window bays between pilasters, a pediment front and back; the deck's vault is a piece of its
		# own (the Training Hall's mould, its ends under the pediments' roofs), plain blue tiles (levels 41 to 47) or with
		# its gold ribs and their finials (48 to 50)
		dock5(body, mk, hw, Z0, Z1)
		for key, ribs in (("roof", False), ("vault", True)):
			training5_vault(parts[key], hw, Z0, Z1, top, rise, ribs, hv=hw - 0.25, inset=0.25, ve=2.0, across=5,
				crest=False, finials=True)

	seen = set()
	for d in parts.values():  # (the house was drawn round x = 0)
		for m in d.values():
			if id(m) not in seen:
				seen.add(id(m))
				m.v[:] = [(q[0] + D_X, q[1], q[2]) for q in m.v]
	g0, g1 = D_GROWN[era]
	lighthouse(parts["light"], g0)
	if g1 != g0:
		lighthouse(parts["tall"], g1)

	def rows(name, d):
		return [(f"{name}_{k}", d[k], (0, 0, 0), k, 35) for k in D_FIELDS if k not in alias and d[k].v]

	DOCK[era] = {k: rows(D_NAMES[k].format(era), d) for k, d in parts.items()}
	return DOCK[era]


def dock(era, part="body"):
	G.COL.update(D_PAINT[era])
	return dock_set(era)[part]


ELEVATIONS = {"front": (0, 1, 0.02), "left": (1, 0, 0.02), "back": (0, -1, 0.02), "right": (-1, 0, 0.02)}
BODIES = [("GranaryBody1", granary1), ("GranarySilo1", granary_silo1), ("GranaryBody2", granary2),
	("GranarySilo2", granary_silo2), ("GranaryBody3", granary3), ("GranarySilo3", granary_silo3),
	("GranaryTurret3", granary_turret3), ("GranaryBody4", granary4), ("GranarySilo4", granary_silo4),
	("GranaryPipes4", granary_pipes4)]
BODIES += [("GranaryBody5", granary5), ("GranarySilo5", granary_silo5)]
BODIES += [(f"KitchenBody{e}", lambda e=e: kitchen(e)) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"Kitchen{p.capitalize()}1", lambda p=p: kitchen(1, p)) for p in ("truss", "gable", "stack", "lean")]
BODIES += [(f"Kitchen{p.capitalize()}2", lambda p=p: kitchen(2, p)) for p in ("lean", "awning", "wing", "dormer")]
BODIES += [("KitchenTurret3", lambda: kitchen(3, "turret"))]
BODIES += [(f"GardenBody{e}", lambda e=e: garden(e)) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"Garden{p.capitalize()}1", lambda p=p: garden(1, p)) for p in ("truss", "gable", "lean")]
BODIES += [("GardenDormer2", lambda: garden(2, "dormer"))]
BODIES += [(f"Garden{p.capitalize()}3", lambda p=p: garden(3, p)) for p in ("roof", "storey")]
BODIES += [(f"BreedingBody{e}", lambda e=e: breeding(e)) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"Breeding{p.capitalize()}1", lambda p=p: breeding(1, p)) for p in ("truss", "gable", "lean", "chimney")]
BODIES += [("BreedingWing2", lambda: breeding(2, "wing"))]
BODIES += [(f"Breeding{p.capitalize()}3", lambda p=p: breeding(3, p)) for p in ("roof", "storey")]
BODIES += [(f"TrainingBody{e}", lambda e=e: training(e)) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"Training{p.capitalize()}1", lambda p=p: training(1, p)) for p in ("truss", "gable", "lookout", "cabin")]
BODIES += [(f"Training{p.capitalize()}{e}", lambda p=p, e=e: training(e, p)) for e in (2, 3, 4) for p in ("tower", "tall")]
BODIES += [(f"Training{p.capitalize()}3", lambda p=p: training(3, p)) for p in ("roof", "storey")]
BODIES += [(f"Training{p.capitalize()}5", lambda p=p: training(5, p)) for p in ("roof", "vault")]
BODIES += [(f"DockBody{e}", lambda e=e: dock(e)) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"Dock{p.capitalize()}1", lambda p=p: dock(1, p)) for p in ("truss", "gable")]
BODIES += [(f"Dock{p.capitalize()}3", lambda p=p: dock(3, p)) for p in ("roof", "storey")]
BODIES += [(f"Dock{p.capitalize()}5", lambda p=p: dock(5, p)) for p in ("roof", "vault")]
BODIES += [(f"DockLight{e}", lambda e=e: dock(e, "light")) for e in (1, 2, 3, 4, 5)]
BODIES += [(f"DockTall{e}", lambda e=e: dock(e, "tall")) for e in (2, 3, 4, 5)]
# (LANDMARK_BODIES=GranaryBody2,GranaryBody3 in the environment builds only those)
if os.environ.get("LANDMARK_BODIES"):
	BODIES = [b for b in BODIES if b[0] in os.environ["LANDMARK_BODIES"].split(",")]
# the body's own picture from the front right, as the concept sheet shows it
for name, _ in BODIES:
	G.FRONT[name] = (-0.75, 1.0, 0.45)


# The rivet audit (landmark-build item 24; the owner, 2026-11-19: every lesson into a tool "để những lần sau ta chỉ cần
# gọi chúng ra là sẽ có bộ quy chuẩn đầy đủ và không mắc lỗi cũ nữa"). Every body built prints one RIVETS line a face:
# its heads, their radius in the game, their colour, how much face each has, where they stand (module x or z, y), and
# flags what the standard forbids: SIZE (not the Granary's era-1 head in the game, 0.14 to 0.17 times 2.2), NOT-IRON
# (a gold or bright head), DOUBLE (two heads at one spot), DENSE (a body's face with less face a head than the
# Granary's era 1, whose faces have 104 to 216 square studs a head; a gable or truss piece is not judged alone: its heads
# stand on its body's face, so add them to the body's). A head is found in the meshes by its shape (G.stud: a ring of
# five, a ring of five, a pole, a bottom centre). The Granary's silo hoops (GranarySilo1, 0.44 and 0.66) are its bolts,
# bigger by design: their SIZE is the one the owner has seen and kept.
HOUSE = {"Granary": "Granary", "Kitchen": "Kitchen", "Garden": "Garden", "Breeding": "BreedingHouse",
	"Training": "TrainingHall", "Dock": "Boathouse"}
with open("C:/Roblox 3rd game/src/shared/Config.luau", encoding="utf-8") as fh:
	_hs = re.search(r"HouseScale = \{(.*?)\n\t\}", fh.read(), re.S).group(1)
# (a house's scale by era since 2026-11-22, five numbers a house; a model's era is its name's last digit)
SCALE = {k: [float(x) for x in v.split(",")] for k, v in re.findall(r"(\w+) = \{([^}]*)\}", _hs)}
HEAD = (0.14 * 2.2 - 0.01, 0.17 * 2.2 + 0.01)  # a head's radius in the game, the Granary's era 1
FACE_A_HEAD = 100.0  # square studs of a body's face (in the game) a head at least, the Granary's era 1


def heads(m):
	v, out, i = m.v, [], 0
	while i + 12 <= len(v):
		b = Vector(v[i + 11])
		d = Vector(v[i + 10]) - b
		r = (Vector(v[i]) - b).length
		ok = r > 1e-4 and abs(d.length - 0.8 * r) < 0.02 * r
		if ok:
			n = d.normalized()
			ok = all(abs((Vector(v[i + k]) - b).length - r) < 0.02 * r and abs((Vector(v[i + k]) - b).dot(n)) < 0.02 * r
				for k in range(5)) and all(abs((Vector(v[i + k]) - b).dot(n) - 0.55 * r) < 0.02 * r for k in range(5, 10))
		if ok:
			out.append((b, n, r))
			i += 12
		else:
			i += 1
	return out


def audited(name, fn):
	def run():
		scale = SCALE[HOUSE[next(k for k in HOUSE if name.startswith(k))]][int(name[-1]) - 1]
		STRAW["scale"] = TILE["scale"] = SLATE["scale"] = scale  # (the straw's tuft, the tile and the slate are in game studs)
		parts = list(fn())
		lo, hi = [1e9] * 3, [-1e9] * 3  # (the model's box, Blender axes)
		for _, m, loc, _, _ in parts:
			for i in range(3):
				c = [p[i] for p in m.v]
				if c:
					lo[i], hi[i] = min(lo[i], min(c) + loc[i]), max(hi[i], max(c) + loc[i])
		span = {"front": (0, 2), "back": (0, 2), "left": (1, 2), "right": (1, 2), "top": (0, 1), "under": (0, 1)}
		faces = {}
		for obj, m, loc, slot, _ in parts:
			for b, n, r in heads(m):
				p = b + Vector(loc)
				x, y, z, dx, dy, dz = p.x, p.z, -p.y, n.x, n.z, -n.y  # (module axes: x, y up, z to the back)
				ax = max((abs(dx), "x"), (abs(dy), "y"), (abs(dz), "z"))[1]
				face = {"x": "left" if dx > 0 else "right", "y": "top" if dy > 0 else "under",
					"z": "front" if dz < 0 else "back"}[ax]
				uv = (z if ax == "x" else x, y if ax != "y" else z)
				faces.setdefault(face, []).append(({"x": x, "y": y, "z": z}[ax], uv, r, slot))
		if not faces:
			print("RIVETS", name, "none")
		planes = {}  # (a face's heads by plane: a wall, each truss inside; more than a stud apart in depth is another)
		for face, hs in faces.items():
			hs.sort(key=lambda e: e[0])
			group = [hs[0]]
			for e in hs[1:] + [None]:
				if e and e[0] - group[-1][0] <= 1.0:
					group.append(e)
					continue
				planes[f"{face}@{sum(g[0] for g in group) / len(group):.1f}"] = [g[1:] for g in group]
				group = [e]
		for plane, hs in planes.items():
			face = plane.split("@")[0]
			i, j = span[face]
			w, h = hi[i] - lo[i], hi[j] - lo[j]
			a = w * h * scale * scale / len(hs)
			rs = sorted({round(r, 3) for _, r, _ in hs})
			flags = []
			if any(not HEAD[0] <= r * scale <= HEAD[1] for r in rs):
				flags.append("SIZE")
			for slot in sorted({s for _, _, s in hs}):
				rgb = [round(c * 255) for c in G.COL.get(slot, (1, 1, 1))[:3]]
				if max(rgb) > 110 or max(rgb) - min(rgb) > 25:
					flags.append(f"NOT-IRON {slot} {tuple(rgb)}")
			for k, (p, r, _) in enumerate(hs):
				if any(math.dist(p, q) < 2.5 * max(r, s) for q, s, _ in hs[:k]):
					flags.append(f"DOUBLE ({p[0]:.2f}, {p[1]:.2f})")
			if a < FACE_A_HEAD and "Body" in name:
				flags.append("DENSE")
			at = " ".join(f"({u:.2f},{v:.2f})" for (u, v), _, _ in sorted(hs, key=lambda e: (-e[0][1], e[0][0])))
			print("RIVETS", name, plane, len(hs), "heads r", "/".join(f"{r:g}" for r in rs),
				"(game " + "/".join(f"{r * scale:.2f}" for r in rs) + ")", "slots", ",".join(sorted({s for _, _, s in hs})),
				f"{a:.1f} sq studs a head of a {w:.1f} x {h:.1f} face;", " ".join(flags) or "ok;", "at", at)
		return parts
	return run


BODIES = [(name, audited(name, fn)) for name, fn in BODIES]
if os.environ.get("LANDMARK_AUDIT"):
	# (the audit alone: nothing built, no file written)
	for _, fn in BODIES:
		fn()
else:
	# (the owner's windows the game opens are cut through each body's walls: tools/blender/window_cut.py)
	G.build(BODIES, views={name: ELEVATIONS for name, _ in BODIES}, merge=True, cut=window_cut.cut)

	# the kit rows of what was built, for src/shared/ConfigMeshyKit.luau (a new piece gets `mesh = 0`; the upload fills it)
	with open(G.OUT + "pieces.json", encoding="utf-8") as fh:
		built = json.load(fh)
	for name, _ in BODIES:
		for obj, info in built[name]["objects"].items():
			size, at = (", ".join(f"{v:g}" for v in info[k]) for k in ("size_studs_xyz", "centre_studs_xyz"))
			print(f'ROW\t\t{obj} = {{ {{ mesh = 0, tex = "", size = {{ {size} }}, at = {{ {at} }} }} }},')
