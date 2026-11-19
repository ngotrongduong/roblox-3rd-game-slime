# The owner's windows made see-through (his notes, 2026-11-19: the panes are to be glass, "có thể nhìn xuyên qua các ô
# kính, không cần giữ tông màu vàng nữa ... từ bên ngoài hay bên trong đều có thể nhìn xuyên qua"). Reads
# art/models/windows/meshy/windows_pieces.glb (his five windows as the game holds them, each its Roblox size, its front
# to +Y), finds each pane: the biggest piece of faces that look to the front and wear the lit yellow of the picture
# (the gold studs, keystone, gear and crown are the same yellow, in smaller pieces). Then:
# - the pane is copied as a thin plate under the mullions: the five plates go into glass_pieces.glb beside it (the
#   props <Window>_Glass, held where the window is held), the ROW lines print their rows for ConfigMeshyKit;
# - the frame is opened: the pane's faces and the back's faces behind it are taken out and a reveal of the frame's own
#   colour runs from the pane's edge to the window's back; faces behind the pane that lie across the opening go too,
#   and the lit yellow left round the opening takes the colour of the nearest frame face; the five open frames go into
#   frames_pieces.glb (the same props and sizes as before, new meshes); glass_check.png shows each frame from the
#   front over its back;
# - each pane's outline goes into panes.json, by which tools/blender/window_cut.py opens the landmarks' bodies.
# The game lays the glass in the opening and cuts its own walls of parts behind it (Architecture's b.mesh, b.finish).
#   blender -b --factory-startup -P tools/blender/window_glass.py
import json
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "art", "models", "windows", "meshy")
SRC = os.path.join(HERE, "windows_pieces.glb")
OUT = os.path.join(HERE, "glass_pieces.glb")
FRAMES = os.path.join(HERE, "frames_pieces.glb")
CHECK = os.path.join(HERE, "glass_check.png")
PANES = os.path.join(HERE, "panes.json")  # each pane's outline in its prop's frame: landmark_bodies.py cuts the walls by it
FRONT = 0.05  # how far the glass stands in front of its pane
DEEP = 0.02  # how thick the plate is (a flat mesh has no size to scale by)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
windows = sorted((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: o.location.x)
image = next(n.image for n in windows[0].data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE")
iw, ih = image.size
pixels = np.empty(iw * ih * 4, dtype=np.float32)
image.pixels.foreach_get(pixels)
pixels = pixels.reshape(ih, iw, 4)[..., :3]

SAMPLES = [(1 / 3, 1 / 3, 1 / 3), (0.6, 0.2, 0.2), (0.2, 0.6, 0.2), (0.2, 0.2, 0.6), (0.45, 0.45, 0.1), (0.1, 0.45, 0.45), (0.45, 0.1, 0.45)]


def lit(rgb):
	# the panes' lit yellow: warm, bright and strong (the frames' wood and stone are darker or grey)
	mx, mn = rgb.max(), rgb.min()
	if mx < 0.62 or mx - mn < 0.35 * mx:
		return False
	r, g, b = rgb
	hue = (((g - b) / (mx - mn)) % 6 if mx == r else ((b - r) / (mx - mn) + 2 if mx == g else (r - g) / (mx - mn) + 4)) / 6
	return 0.06 < hue < 0.17


def open_frame(ob, tris, pane, lo, dim):
	# THE OPENING: the pane's faces go, any other face at the pane's depth inside its outline (a dark sliver), and all
	# the back (it lies on the wall and is only ever seen through the opening, where it would close it: its big
	# triangles cross the opening); each edge the pane shared with the frame runs back to the window's back as a reveal
	# in that frame face's own colour, turned the way that face is turned (or, where the face looks to the front,
	# towards the opening's middle)
	pane_y = max(p.y for t in pane for p in t["p"])
	def behind(x, z):
		for t in pane:
			(ax, az), (bx, bz), (cx, cz) = ((p.x, p.z) for p in t["p"])
			d = (bz - cz) * (ax - cx) + (cx - bx) * (az - cz)
			if abs(d) < 1e-12:
				continue
			w0 = ((bz - cz) * (x - cx) + (cx - bx) * (z - cz)) / d
			w1 = ((cz - az) * (x - cx) + (ax - cx) * (z - cz)) / d
			if w0 >= -1e-6 and w1 >= -1e-6 and w0 + w1 <= 1 + 1e-6:
				return True
		return False

	for t in pane:
		t["gone"] = True
	for t in tris:
		c = (t["p"][0] + t["p"][1] + t["p"][2]) / 3
		if t["n"].y < -0.8 or (t["n"].y > 0.8 and max(p.y for p in t["p"]) < pane_y + 0.004 and behind(c.x, c.z)):
			t["gone"] = True
	# (and every face at or behind the pane's depth that lies across the opening, seen through it: points well inside
	# the pane's outline, any face over one of them)
	x0, x1 = min(p.x for t in pane for p in t["p"]), max(p.x for t in pane for p in t["p"])
	z0, z1 = min(p.z for t in pane for p in t["p"]), max(p.z for t in pane for p in t["p"])
	m = 0.03
	pts = np.array([(x, z) for x in np.arange(x0, x1, 0.015) for z in np.arange(z0, z1, 0.015)
		if behind(x - m, z - m) and behind(x + m, z - m) and behind(x - m, z + m) and behind(x + m, z + m)])
	crossed = 0
	for t in tris:
		if t.get("gone") or max(p.y for p in t["p"]) > pane_y + 0.004 or not len(pts):
			continue
		(ax, az), (bx, bz), (cx, cz) = ((p.x, p.z) for p in t["p"])
		d = (bz - cz) * (ax - cx) + (cx - bx) * (az - cz)
		if abs(d) < 1e-12:
			continue
		w0 = ((bz - cz) * (pts[:, 0] - cx) + (cx - bx) * (pts[:, 1] - cz)) / d
		w1 = ((cz - az) * (pts[:, 0] - cx) + (ax - cx) * (pts[:, 1] - cz)) / d
		if np.any((w0 >= 0) & (w1 >= 0) & (w0 + w1 <= 1)):
			t["gone"] = True
			crossed += 1
	print("  across the opening behind the pane: %d faces" % crossed)
	# (the lit yellow left round the opening, the pane's sloped edges at the sill: they take the colour of the frame
	# beside them, no yellow is kept)
	tint = {}
	frame = [t for t in tris if not t.get("gone") and not t["yellow"]]
	for t in tris:
		c = sum(t["p"], Vector()) / 3
		if t.get("gone") or not t["yellow"] or not (x0 - 0.05 < c.x < x1 + 0.05 and z0 - 0.05 < c.z < z1 + 0.05):
			continue
		near = min(frame, key=lambda f: (sum(f["p"], Vector()) / 3 - c).length)
		tint[t["poly"]] = near["uv"]
		t["rgb"] = near["rgb"]
	print("  yellow round the opening, toned to the frame: %d faces" % len(tint))
	mw = ob.matrix_world
	shift = mw.translation  # (the import holds each window by its middle; it is not turned)
	back = lo.y - shift.y
	centre = sum((sum(t["p"], Vector()) / 3 for t in pane), Vector()) / len(pane) - shift
	bm = bmesh.new()
	bm.from_mesh(ob.data)
	bm.faces.ensure_lookup_table()
	uvl = bm.loops.layers.uv.active
	gone = [bm.faces[t["poly"]] for t in tris if t.get("gone")]
	out = set(gone)
	front = {bm.faces[t["poly"]] for t in pane}
	for i, uv in tint.items():
		for lp in bm.faces[i].loops:
			lp[uvl].uv = uv
	rim = []
	for f in front:
		for e in f.edges:
			keep = [g for g in e.link_faces if g not in out]
			if len(keep) != 1:
				continue
			g = keep[0]
			uv = {lp.vert: lp[uvl].uv.copy() for lp in g.loops}
			a, b = e.verts
			rim.append((a.co.copy(), b.co.copy(), uv[a], uv[b], g.normal.copy()))
	bmesh.ops.delete(bm, geom=gone, context="FACES_ONLY")
	for a, b, ua, ub, n in rim:
		a2, b2 = a.copy(), b.copy()
		a2.y = b2.y = back
		vs = [bm.verts.new(p) for p in (a, b, b2, a2)]
		f = bm.faces.new(vs)
		f.normal_update()
		mid = (a + b) / 2
		want = n if abs(n.dot(f.normal)) > 0.3 else Vector((centre.x - mid.x, 0, centre.z - mid.z))
		if f.normal.dot(want) < 0:
			f.normal_flip()
		for lp in f.loops:
			lp[uvl].uv = ua if lp.vert in (vs[0], vs[3]) else ub
	bm.to_mesh(ob.data)
	bm.free()
	pts = [mw @ v.co for v in ob.data.vertices]
	size = Vector([max(p[i] for p in pts) - min(p[i] for p in pts) for i in range(3)])
	print("  frame opened: %d faces out, %d reveal faces, size %.3f %.3f %.3f (was %.3f %.3f %.3f)" % (
		len(gone), len(rim), size.x, size.z, size.y, dim.x, dim.z, dim.y))


rows, plates, check = [], [], []
# (the outlines of the windows Claude made, tools/blender/window_framed.py, stay beside these)
with open(PANES, encoding="utf-8") as fh:
	panes = json.load(fh)
for ob in windows:
	me = ob.data
	me.calc_loop_triangles()
	uv = me.uv_layers.active.data
	mw = ob.matrix_world
	pts = [mw @ v.co for v in me.vertices]
	lo = Vector([min(p[i] for p in pts) for i in range(3)])
	hi = Vector([max(p[i] for p in pts) for i in range(3)])
	mid, dim = (lo + hi) / 2, hi - lo
	tris = []
	for lt in me.loop_triangles:
		a, b, c = (pts[i] for i in lt.vertices)
		n = (b - a).cross(c - a)
		area = n.length / 2
		if area < 1e-9:
			continue
		n.normalize()
		uvs = [uv[li].uv for li in lt.loops]
		hits = 0
		for w in SAMPLES:
			u = sum((uvs[k] * w[k] for k in range(3)), Vector((0, 0)))
			hits += lit(pixels[int(u.y % 1 * ih) % ih, int(u.x % 1 * iw) % iw])
		u = sum(uvs, Vector((0, 0))) / 3
		tris.append({"p": (a, b, c), "n": n, "area": area, "lit": hits >= 4 and n.y > 0.8, "yellow": hits >= 4, "uv": u.copy(),
			"rgb": pixels[int(u.y % 1 * ih) % ih, int(u.x % 1 * iw) % iw], "key": [tuple(round(x, 4) for x in p) for p in (a, b, c)], "poly": lt.polygon_index})
	# the lit faces in pieces joined at their corners
	owner = {}
	cand = [t for t in tris if t["lit"]]
	parent = list(range(len(cand)))

	def root(i):
		while parent[i] != i:
			parent[i] = parent[parent[i]]
			i = parent[i]
		return i

	for i, t in enumerate(cand):
		for k in t["key"]:
			if k in owner:
				parent[root(i)] = root(owner[k])
			else:
				owner[k] = i
	groups = {}
	for i in range(len(cand)):
		groups.setdefault(root(i), []).append(cand[i])
	# (the pane is the biggest lit piece: the gold studs, keystone, gear, crown and trims are smaller)
	kept = max(groups.values(), key=lambda g: sum(t["area"] for t in g))
	print("WINDOW", ob.name, "size %.3f %.3f %.3f" % (dim.x, dim.z, dim.y), "lit", len(cand), "pane", len(kept), "area %.3f" % sum(t["area"] for t in kept))
	for t in kept:
		t["glass"] = True
	# the pane's outline (its longest loop of edges used once), in the prop's frame, for the cut through the house's wall
	uses = {}
	for t in kept:
		for i in range(3):
			e = tuple(sorted((t["key"][i], t["key"][(i + 1) % 3])))
			uses[e] = uses.get(e, 0) + 1
	nxt = {}
	for (a, c), n in uses.items():
		if n == 1:
			nxt.setdefault(a, []).append(c)
			nxt.setdefault(c, []).append(a)
	loops, seen = [], set()
	for start in nxt:
		if start in seen:
			continue
		loop, prev, cur = [start], None, start
		seen.add(start)
		while True:
			step = [k for k in nxt[cur] if k != prev and (k not in seen or k == start)]
			if not step or step[0] == start:
				break
			prev, cur = cur, step[0]
			seen.add(cur)
			loop.append(cur)
		loops.append(loop)
	outline = max(loops, key=len)
	panes[ob.name] = {"outline": [[round(k[0] - mid.x, 4), round(k[2] - mid.z, 4)] for k in outline],
		"z": round(-dim.y / 2 - (max(p.y for t in kept for p in t["p"]) - mid.y), 4)}
	print("  pane outline", len(outline), "points of", sum(len(l) for l in loops), "in", len(loops), "loops")
	# (the glass stays under the mullions: half way from the pane to the lowest face that stands over it)
	pane_y = max(p.y for t in kept for p in t["p"])
	px0, px1 = min(p.x for t in kept for p in t["p"]), max(p.x for t in kept for p in t["p"])
	pz0, pz1 = min(p.z for t in kept for p in t["p"]), max(p.z for t in kept for p in t["p"])
	over = [min(p.y for p in t["p"]) - pane_y for t in tris if not t.get("glass") and t["n"].y > 0.8
		and px0 < sum(p.x for p in t["p"]) / 3 < px1 and pz0 < sum(p.z for p in t["p"]) / 3 < pz1]
	over = [h for h in over if h > 0.004]
	front = min(FRONT, 0.5 * min(over)) if over else FRONT
	print("  mullions stand %.3f over the pane: glass at %.3f" % (min(over) if over else -1, front))
	# the plate: each pane face `front` in front of itself, and its back DEEP behind that (turned round)
	verts, faces = [], []
	for t in kept:
		k = len(verts)
		for off in (front, front - DEEP):
			verts += [p + t["n"] * off for p in t["p"]]
		faces += [(k, k + 1, k + 2), (k + 5, k + 4, k + 3)]
	gm = bpy.data.meshes.new(ob.name + "_Glass")
	gm.from_pydata([v[:] for v in verts], [], faces)
	gm.update()
	go = bpy.data.objects.new(ob.name + "_Glass", gm)
	bpy.context.scene.collection.objects.link(go)
	glo = Vector([min(v[i] for v in verts) for i in range(3)])
	ghi = Vector([max(v[i] for v in verts) for i in range(3)])
	gmid, gdim = (glo + ghi) / 2, ghi - glo
	# (held as the window is: the middle of its back at the prop's origin, its front to -Z; Blender x, z, -y)
	rel = gmid - mid
	at = (rel.x, rel.z, -dim.y / 2 - rel.y)
	rows.append("%s = { { mesh = 0, tex = \"\", size = { %.3f, %.3f, %.3f }, at = { %.3f, %.3f, %.3f } } }," % (go.name, gdim.x, gdim.z, gdim.y, *at))
	plates.append(go)
	check.append((ob.name, lo, dim, tris))
	print("  glass tris", len(faces), "of", len(kept), "pane faces")
	open_frame(ob, tris, kept, lo, dim)

# the plates' points about their own middles, as Roblox will centre them
for go in plates:
	me = go.data
	lo = Vector([min(v.co[i] for v in me.vertices) for i in range(3)])
	hi = Vector([max(v.co[i] for v in me.vertices) for i in range(3)])
	for v in me.vertices:
		v.co -= (lo + hi) / 2
	go.location = (lo + hi) / 2
bpy.ops.object.select_all(action="DESELECT")
for go in plates:
	go.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, use_selection=True, export_format="GLB", export_materials="NONE")
bpy.ops.object.select_all(action="DESELECT")
for ob in windows:
	ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=FRAMES, use_selection=True, export_format="GLB", export_image_format="JPEG")

# the check: each window seen from the front (top row) and from behind (bottom row, mirrored), the faces that are
# left in the picture's colour: the opening shows the grey behind
CELL = 320
canvas = np.full((CELL * 2, CELL * len(check), 3), 0.75, dtype=np.float32)


def draw(q, colour):
	x0, y0 = np.maximum(np.floor(q.min(0)).astype(int), 0)
	x1, y1 = np.minimum(np.ceil(q.max(0)).astype(int) + 1, (canvas.shape[1], canvas.shape[0]))
	d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
	if x1 <= x0 or y1 <= y0 or abs(d) < 1e-9:
		return
	ys, xs = np.mgrid[y0:y1, x0:x1] + 0.5
	w0 = ((q[1, 1] - q[2, 1]) * (xs - q[2, 0]) + (q[2, 0] - q[1, 0]) * (ys - q[2, 1])) / d
	w1 = ((q[2, 1] - q[0, 1]) * (xs - q[2, 0]) + (q[0, 0] - q[2, 0]) * (ys - q[2, 1])) / d
	canvas[y0:y1, x0:x1][(w0 >= 0) & (w1 >= 0) & (w0 + w1 <= 1)] = colour


for i, (name, lo, dim, tris) in enumerate(check):
	k = (CELL - 20) / max(dim.x, dim.z)
	for row, side in ((0, 1), (1, -1)):
		for t in sorted(tris, key=lambda t: side * sum(p.y for p in t["p"])):
			if t["n"].y * side <= 0.05 or t.get("gone"):
				continue
			q = np.array([(i * CELL + 10 + ((p.x - lo.x) if side > 0 else (lo.x + dim.x - p.x)) * k,
				row * CELL + CELL - 10 - (p.z - lo.z) * k) for p in t["p"]])
			draw(q, np.array(t["rgb"]) * (0.55 + 0.45 * abs(t["n"].y)))
img = bpy.data.images.new("glass_check", canvas.shape[1], canvas.shape[0])
rgba = np.concatenate([canvas[::-1], np.ones((canvas.shape[0], canvas.shape[1], 1), dtype=np.float32)], axis=2)
img.pixels.foreach_set(rgba.ravel())
img.filepath_raw = CHECK
img.file_format = "PNG"
img.save()
with open(PANES, "w") as fh:
	json.dump(panes, fh, indent=1)
for r in rows:
	print("ROW", r)
print("GLASS OK", len(plates))
