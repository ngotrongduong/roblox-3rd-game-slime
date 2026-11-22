# The owner's windows opened through the landmarks' bodies (his notes, 2026-11-19: "có thể nhìn xuyên qua các ô kính
# ... từ bên ngoài hay bên trong đều có thể nhìn xuyên qua"). tools/blender/landmark_bodies.py hands every piece it builds
# to `cut`: for each window the game opens on that landmark's era (art/models/windows/openings.json, written from the
# game's own build by tools/map/window_openings.luau), the pane's outline (art/models/windows/meshy/panes.json, from
# tools/blender/window_glass.py) is pushed straight into the wall behind it. Rays along it find where the wall ends (the
# first way out of the solid it entered); a wall that does not end within REACH is a solid mass, left whole and named.
# Only the blocks a cutter touches go through the boolean, so the rest of the body stays exactly as built.
import json
import os
import re

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "art", "models", "windows")
REACH = 2.5  # (how deep behind a window a wall may end and still be its wall: as Architecture's)
LEAD = 0.3  # (how far in front of the glass the cut starts: inside the pane's outline nothing may stand there anyway)
_data = {}


def _load():
	if not _data:
		with open(os.path.join(ROOT, "openings.json"), encoding="utf-8") as fh:
			_data["open"] = json.load(fh)["openings"]
		with open(os.path.join(ROOT, "meshy", "panes.json"), encoding="utf-8") as fh:
			_data["panes"] = json.load(fh)
	return _data["open"], _data["panes"]


def _blender(p):
	# the module's (x, y up, z to the back) as Blender's (x, -z, y)
	return Vector((p[0], -p[2], p[1]))


class _Window:
	def __init__(self, w, pane):
		c = w["place"]
		self.pos = Vector(c[0:3])
		self.rot = (c[3:6], c[6:9], c[9:12])  # the rows of the CFrame's rotation
		sx, sy, sz = w["scale"]
		self.outline = [(x * sx, y * sy) for x, y in pane["outline"]]
		self.front = pane["z"] * sz - 0.02  # (from the pane: nothing of the body may stand in front of the glass)
		# the cut starts a little further out: a block laid proud of the wall reaches the glass's plane, and a face lying
		# on the cutter's own face is never cut (the Granary's era 3 stone storey kept its blocks over two windows)
		self.lead = self.front - LEAD
		self.name = w["window"]

	def point(self, x, y, z):
		r = self.rot
		local = (x, y, z)
		return _blender([self.pos[i] + sum(r[i][j] * local[j] for j in range(3)) for i in range(3)])

	def direction(self):
		return (self.point(0, 0, 1) - self.point(0, 0, 0)).normalized()

	def prism(self, back):
		verts = [self.point(x, y, z) for z in (self.lead, back) for x, y in self.outline]
		n = len(self.outline)
		faces = [list(range(n)), list(range(2 * n - 1, n - 1, -1))]
		faces += [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
		return verts, faces


def _depth(win, tree):
	# where the wall behind the window ends, from rays along the opening: the middle and half way to each corner
	cx = sum(x for x, _ in win.outline) / len(win.outline)
	cy = sum(y for _, y in win.outline) / len(win.outline)
	d = win.direction()
	ends, solid = [], False
	for x, y in [(cx, cy)] + [((cx + x) / 2, (cy + y) / 2) for x, y in win.outline[:: max(1, len(win.outline) // 6)]]:
		# (the first face the ray goes in by, then the first it comes out by; a face hit within 0.3 behind that is the
		# same wall: a lining, a timber, a block laid over another; a lone plane only ever goes in)
		z0 = win.lead - 0.01
		start = win.point(x, y, z0)
		z_in, z_out, travelled = None, None, 0.0
		while travelled < REACH + 1:
			hit, normal, _, dist = tree.ray_cast(start, d, REACH + 1 - travelled)
			if hit is None:
				break
			travelled += dist + 1e-4
			start = hit + d * 1e-4
			if z_in is None:
				if normal.dot(d) < 0:
					z_in = travelled
				continue
			if normal.dot(d) > 0:
				z_out = travelled
				if tree.ray_cast(start, d, 0.3)[0] is None:
					break
		if z_in is None or z0 + z_in > 0.8:
			continue  # (no wall behind this point)
		if z_out is None or z0 + z_out > REACH:
			solid = True
			continue
		ends.append(z0 + z_out)
	return (max(ends) + 0.05 if ends else None), solid


def _islands(bm):
	seen, out = set(), []
	for f in bm.faces:
		if f in seen:
			continue
		stack, group = [f], []
		seen.add(f)
		while stack:
			g = stack.pop()
			group.append(g)
			for e in g.edges:
				for h in e.link_faces:
					if h not in seen:
						seen.add(h)
						stack.append(h)
		out.append(group)
	return out


def _smooth(ob):
	import math

	bm = bmesh.new()
	bm.from_mesh(ob.data)
	lim = math.radians(ob.get("angle", 30))
	for f in bm.faces:
		f.smooth = True
	for e in bm.edges:
		e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0.0) <= lim
	bm.to_mesh(ob.data)
	bm.free()


def _boxes_touch(lo1, hi1, lo2, hi2):
	return all(lo1[i] <= hi2[i] and lo2[i] <= hi1[i] for i in range(3))


def cut(pname, objs):
	if "Truss" in pname:
		return  # (an open truss is worn only on the levels before its gable holds a window: its king post stays whole)
	m = re.match(r"^([A-Z][a-z]+)[A-Za-z]*?(\d)$", pname)
	openings, panes = _load()
	# (a piece's own key wins over its era's: the Garden's era-3 roof on the stone walls (21-29) and on the jettied
	# storey (30) hold their windows at different heights, and one's openings would cut the other's tiles and wall)
	wins = openings.get(pname) or (openings.get(m.group(1) + m.group(2), []) if m else [])
	if not wins or not objs:
		return
	wins = [_Window(w, panes[w["window"]]) for w in wins if w["window"] in panes]
	# the whole piece as one tree for the rays (each object in the world)
	verts, polys = [], []
	for ob in objs:
		k = len(verts)
		verts += [ob.matrix_world @ v.co for v in ob.data.vertices]
		polys += [[k + i for i in p.vertices] for p in ob.data.polygons]
	tree = BVHTree.FromPolygons(verts, polys)
	cutters, opened = [], []
	for w in wins:
		back, solid = _depth(w, tree)
		if back is None:
			if solid:
				print("[window_cut]", pname, w.name, "at", tuple(round(v, 1) for v in w.point(0, 0, 0)), "is on a solid mass: left whole")
			else:
				print("[window_cut]", pname, w.name, "at", tuple(round(v, 1) for v in w.point(0, 0, 0)), "has none of this piece behind it")
			continue
		cutters.append(w.prism(back))
		opened.append((w, back))
	if not cutters:
		return
	cv, cf = [], []
	for v, f in cutters:
		k = len(cv)
		cv += v
		cf += [[k + i for i in face] for face in f]
	cme = bpy.data.meshes.new(pname + "_cutter")
	cme.from_pydata([p[:] for p in cv], [], cf)
	cme.update()
	cbm = bmesh.new()
	cbm.from_mesh(cme)
	bmesh.ops.recalc_face_normals(cbm, faces=cbm.faces)  # (each prism out: the exact boolean counts windings)
	cbm.to_mesh(cme)
	cbm.free()
	cob = bpy.data.objects.new(pname + "_cutter", cme)
	bpy.context.scene.collection.objects.link(cob)
	boxes = []
	for v, _ in cutters:
		boxes.append((Vector([min(p[i] for p in v) for i in range(3)]), Vector([max(p[i] for p in v) for i in range(3)])))
	total = 0
	for ob in objs:
		mw = ob.matrix_world
		bm = bmesh.new()
		bm.from_mesh(ob.data)
		touched = []
		for group in _islands(bm):
			pts = [mw @ v.co for f in group for v in f.verts]
			lo = Vector([min(p[i] for p in pts) for i in range(3)])
			hi = Vector([max(p[i] for p in pts) for i in range(3)])
			if any(_boxes_touch(lo, hi, a, b) for a, b in boxes):
				touched += group
		if not touched:
			bm.free()
			continue
		# the touched blocks as an object of their own, cut, then joined back
		bm.faces.index_update()
		ids = {f.index for f in touched}
		rest = bm.copy()
		rest.faces.index_update()
		keep = set(touched)
		bmesh.ops.delete(bm, geom=[f for f in bm.faces if f not in keep], context="FACES")
		bmesh.ops.delete(rest, geom=[f for f in rest.faces if f.index in ids], context="FACES")
		part = bpy.data.objects.new(ob.name + "_cut", bpy.data.meshes.new(ob.name + "_cut"))
		bm.to_mesh(part.data)
		bm.free()
		rest.to_mesh(ob.data)
		rest.free()
		part.matrix_world = mw
		part.data.materials.append(ob.data.materials[0])
		bpy.context.scene.collection.objects.link(part)
		mod = part.modifiers.new("cut", "BOOLEAN")
		mod.operation = "DIFFERENCE"
		mod.solver = "EXACT"
		mod.object = cob
		mod.use_self = True
		mod.use_hole_tolerant = True
		dg = bpy.context.evaluated_depsgraph_get()
		done = bpy.data.meshes.new_from_object(part.evaluated_get(dg))
		part.modifiers.remove(mod)
		part.data = done
		bpy.ops.object.select_all(action="DESELECT")
		part.select_set(True)
		ob.select_set(True)
		bpy.context.view_layer.objects.active = ob
		bpy.ops.object.join()
		_smooth(ob)
		total += 1
		print("[window_cut]", pname, ob.name, "cut by", len(cutters), "openings")
	bpy.data.objects.remove(cob, do_unlink=True)
	print("[window_cut]", pname, len(cutters), "of", len(wins), "windows opened through", total, "objects")
	# the proof: a ray through each opened window meets nothing of the body any more
	for ob in objs:
		mw = ob.matrix_world
		t = BVHTree.FromPolygons([mw @ v.co for v in ob.data.vertices], [list(p.vertices) for p in ob.data.polygons])
		for w, back in opened:
			cx = sum(x for x, _ in w.outline) / len(w.outline)
			cy = sum(y for _, y in w.outline) / len(w.outline)
			hit = t.ray_cast(w.point(cx, cy, w.lead - 0.01), w.direction(), back - w.lead)
			if hit[0] is not None:
				print("[window_cut]", pname, "STILL SHUT", w.name, "at", tuple(round(v, 1) for v in w.point(0, 0, 0)), "by", ob.name, "at depth", round(hit[3], 2))
