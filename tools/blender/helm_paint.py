# Colours the owner's bare Tripo helms (the owner, 2026-11-30: "có 2 mẫu chỉ có khung và chưa tô màu bạn hãy tô màu cho
# đúng texture giúp tôi như 2 hình mẫu tôi gửi cùng đây") from his reference picture. The model is cut to its budget
# and unwrapped; then every texel finds where its point shows in the picture (taken from a little above: the tilt is
# found by matching the outline; the back half reads the front, mirrored) and becomes one of a few flat colours, so
# light comes from the game, never painted in. A texel hidden from the picture by a part in front (velvet behind a gold
# arch) takes its triangle's colour, or its neighbours'; a loose part (a gem) takes its main colour whole. One mesh, one
# texture, as Roblox wears it. Writes art/models/helms/source/painted_<id>.glb (+ .png) and review/paint_<id>.png.
# Run: tools/blender/helm_paint.ps1
import bpy, bmesh, math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

SRC = "C:/Roblox 3rd game/art/models/helms/source"
REVIEW = "C:/Roblox 3rd game/art/models/helms/review"
TEXTURE = 1024
# flat colours (sRGB), by class index
NAMES = ["gold", "sapphire", "enamel", "velvet", "ivory", "bramble"]
PALETTE = np.array([
	(0.84, 0.62, 0.19),
	(0.12, 0.3, 0.85),
	(0.95, 0.93, 0.87),
	(0.12, 0.13, 0.5),
	(0.9, 0.85, 0.72),
	(0.28, 0.22, 0.15),
], dtype=np.float32)
GOLD, SAPPHIRE, ENAMEL, VELVET, IVORY, BRAMBLE = range(6)


def hsv(rgb):
	v = rgb.max(axis=1)
	s = (v - rgb.min(axis=1)) / np.maximum(v, 1e-6)
	return v, s


def tiara(rgb):
	# -1: the dark night behind it
	r, g, b = rgb[:, 0], rgb[:, 1], rgb[:, 2]
	v, s = hsv(rgb)
	out = np.full(len(rgb), GOLD)
	# (the photo's glare on the gold is near white too, only a little warmer)
	out[(s < 0.12) & (v > 0.8)] = ENAMEL
	out[(b > r + 0.12) & (b >= g) & (s > 0.35)] = SAPPHIRE
	out[v < 0.3] = -1
	return out


def crown(rgb):
	# -1: the white page behind it
	r, g, b = rgb[:, 0], rgb[:, 1], rgb[:, 2]
	v, s = hsv(rgb)
	out = np.full(len(rgb), GOLD)
	blue = (b > r + 0.1) & (b > g)
	out[blue & (v < 0.6)] = VELVET
	out[blue & (v >= 0.6)] = SAPPHIRE
	out[(s < 0.08) & (v > 0.9)] = -1
	return out


# (source file, reference picture or None, rule, triangle budget, id, velvet cap inside)
JOBS = [
	("tripo_convert_5af2a362-3d7f-4251-b297-4b94e2455772.glb", "ref_tiara.webp", tiara, 3500, "sun-tiara", False),
	("tripo_convert_65b1f221-16a2-4526-aee2-87e1ad1f2bb1.glb", "ref_crown.webp", crown, 3500, "royal-crown", True),
	# no picture: horns of bone over a dark bramble band, split by height
	("tripo_convert_88b4f48b-793f-49dd-89fd-2010a9b05e8c.glb", None, None, 2500, "antler-crown", False),
]
HORN_FROM = 0.4
# a crown's velvet cap: the innermost skin between the band and the orb, in these shares of the crown's height; the
# arches and strips over it stand further out and stay gold
CAP_FROM, CAP_TO = 0.22, 0.68
# the row of sapphire diamonds round the crown's band (flat in the model, only painted in the picture): band shares of
# the height, how many all round, how much of the band's height and of its share of the round each one fills
BAND_FROM, BAND_TO, DIAMONDS, DIAMOND_TALL, DIAMOND_WIDE = 0.05, 0.18, 18, 0.62, 0.7
# loose parts: small under this share of the piece's height across, middle-sized under the next; a small one longer than
# this many times its width is a ray; a middle one is a sapphire when this share of what the picture shows of it is blue
GEM_SMALL, GEM_MEDIUM, GEM_LONG, GEM_SHARE = 0.12, 0.3, 2.2, 0.4
# a middle part is a cut stone when its thinnest spread is under this share of its middle one and it is under this
# share of the height across
GEM_FLAT, GEM_STONE = 0.5, 0.15
# the crown's front and back lozenge: texels facing out (normal past STONE_FACING), past STONE_OUT of the depth from the
# middle, within STONE_WIDE of the height from the centre line, between these shares of the height
STONE_FACING, STONE_OUT, STONE_WIDE, STONE_FROM, STONE_TO = 0.6, 0.38, 0.052, 0.24, 0.41
# the tiara's white enamel is on its band and lower scrolls; above this share of its height a white glint is the gold's
ENAMEL_TO = 0.45


def load(path, name):
	before = set(bpy.data.objects)
	bpy.ops.import_scene.gltf(filepath=path)
	new = [o for o in bpy.data.objects if o not in before]
	meshes = [o for o in new if o.type == "MESH"]
	bpy.ops.object.select_all(action="DESELECT")
	for o in meshes:
		o.select_set(True)
	bpy.context.view_layer.objects.active = meshes[0]
	if len(meshes) > 1:
		bpy.ops.object.join()
	obj = bpy.context.view_layer.objects.active
	bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
	bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
	for o in new:
		if o != obj:
			bpy.data.objects.remove(o)
	obj.name = obj.data.name = name
	return obj


def cut(obj, budget):
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00001)
	bm.to_mesh(obj.data)
	bm.free()
	tris = sum(len(p.vertices) - 2 for p in obj.data.polygons)
	if tris > budget:
		mod = obj.modifiers.new("d", "DECIMATE")
		mod.ratio = budget / tris
		bpy.ops.object.select_all(action="DESELECT")
		obj.select_set(True)
		bpy.context.view_layer.objects.active = obj
		bpy.ops.object.modifier_apply(modifier="d")
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bmesh.ops.triangulate(bm, faces=bm.faces)
	bm.to_mesh(obj.data)
	bm.free()
	return len(obj.data.polygons)


def unwrap(obj):
	if not obj.data.uv_layers:
		obj.data.uv_layers.new(name="UVMap")
	bpy.ops.object.select_all(action="DESELECT")
	obj.select_set(True)
	bpy.context.view_layer.objects.active = obj
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.003)
	bpy.ops.object.mode_set(mode="OBJECT")


def picture(path, rule):
	img = bpy.data.images.load(path)
	w, h = img.size
	px = np.empty(w * h * 4, dtype=np.float32)
	img.pixels.foreach_get(px)
	px = px.reshape(h, w, 4)[..., :3]  # row 0 is the bottom
	mask = (rule(px.reshape(-1, 3)) >= 0).reshape(h, w)
	rows = np.where(mask.sum(axis=1) >= 3)[0]
	cols = np.where(mask.sum(axis=0) >= 3)[0]
	return px, (cols[0], cols[-1], rows[0], rows[-1]), mask


class View:
	# where a point shows in the picture: the piece's front box laid on the picture's object box, seen from `tilt` above
	def __init__(self, vs, box, tilt):
		self.mid_y = (vs[:, 1].min() + vs[:, 1].max()) / 2
		self.tilt = tilt
		self.xlo, self.xhi = vs[:, 0].min(), vs[:, 0].max()
		ups = self.up(vs)
		self.ulo, self.uhi = ups.min(), ups.max()
		self.box = box

	def up(self, p):
		return p[:, 2] * math.cos(self.tilt) + (p[:, 1] - self.mid_y) * math.sin(self.tilt)

	def pixel(self, p):
		x0, x1, y0, y1 = self.box
		col = x0 + (p[:, 0] - self.xlo) / (self.xhi - self.xlo) * (x1 - x0)
		row = y0 + (self.up(p) - self.ulo) / (self.uhi - self.ulo) * (y1 - y0)
		return row.astype(int), col.astype(int)

	def front(self, p):
		# the back half reads the front, mirrored
		q = p.copy()
		q[:, 1] = self.mid_y - np.abs(p[:, 1] - self.mid_y)
		return q


def best_tilt(vs, box, mask):
	best, best_score = 0.0, -1.0
	h, w = mask.shape
	for deg in range(0, 32, 2):
		view = View(vs, box, math.radians(deg))
		row, col = view.pixel(vs)
		hit = np.zeros_like(mask)
		hit[np.clip(row, 0, h - 1), np.clip(col, 0, w - 1)] = True
		for _ in range(3):
			hit = hit | np.roll(hit, 1, 0) | np.roll(hit, -1, 0) | np.roll(hit, 1, 1) | np.roll(hit, -1, 1)
		score = (hit & mask).sum() / max((hit | mask).sum(), 1)
		if score > best_score:
			best, best_score = deg, score
	return math.radians(best)


def texels(obj):
	# every texel inside a triangle of the unwrap: (triangle, texture row, texture col, its point on the piece)
	uv = obj.data.uv_layers[0].data
	verts = obj.data.vertices
	out = []
	for p in obj.data.polygons:
		li = list(p.loop_indices)
		t = np.array([uv[i].uv for i in li]) * TEXTURE
		q = np.array([verts[obj.data.loops[i].vertex_index].co for i in li])
		x0, y0 = np.floor(t.min(axis=0)).astype(int)
		x1, y1 = np.ceil(t.max(axis=0)).astype(int)
		gx, gy = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
		pts = np.stack([gx.ravel() + 0.5, gy.ravel() + 0.5], axis=1)
		a, b, c = t
		v0, v1, v2 = b - a, c - a, pts - a
		d00, d01, d11 = v0 @ v0, v0 @ v1, v1 @ v1
		den = d00 * d11 - d01 * d01
		if abs(den) < 1e-12:
			continue
		d20, d21 = v2 @ v0, v2 @ v1
		bv = (d11 * d20 - d01 * d21) / den
		bw = (d00 * d21 - d01 * d20) / den
		bu = 1 - bv - bw
		inside = (bu >= -0.02) & (bv >= -0.02) & (bw >= -0.02)
		if not inside.any():
			# a triangle smaller than a texel still gets its nearest one
			inside = np.zeros(len(pts), dtype=bool)
			inside[np.argmin(np.abs(pts - t.mean(axis=0)).sum(axis=1))] = True
		bary = np.stack([bu, bv, bw], axis=1)[inside]
		out.append((p.index, gy.ravel()[inside], gx.ravel()[inside], bary @ q))
	return out


def classes_from_picture(obj, ref, rule, cells):
	px, box, mask = picture(f"{SRC}/{ref}", rule)
	h, w = mask.shape
	vs = np.array([v.co for v in obj.data.vertices])
	view = View(vs, box, best_tilt(vs, box, mask))
	print(f"TILT {round(math.degrees(view.tilt))}")
	tree = BVHTree.FromObject(obj, bpy.context.evaluated_depsgraph_get())
	toward = Vector((0, -math.cos(view.tilt), math.sin(view.tilt)))
	size = float(np.linalg.norm(vs.max(axis=0) - vs.min(axis=0)))
	result = []
	for tri, rows, cols, points in cells:
		front = view.front(points)
		r, c = view.pixel(front)
		k = rule(px[np.clip(r, 0, h - 1), np.clip(c, 0, w - 1)])
		for i, pt in enumerate(front):
			hit = tree.ray_cast(Vector(pt) + toward * size * 0.004, toward)
			if hit[0] is not None:
				k[i] = -1  # hidden from the picture by a part in front
		result.append(k)
	return result


def velvet_cap(obj):
	# the cap found by shape: the picture cannot see it behind the arches
	vs = np.array([v.co for v in obj.data.vertices])
	axis = (vs[:, :2].min(axis=0) + vs[:, :2].max(axis=0)) / 2
	lo, hi = vs[:, 2].min(), vs[:, 2].max()
	tree = BVHTree.FromObject(obj, bpy.context.evaluated_depsgraph_get())
	eps = float(hi - lo) * 0.004

	# judged per texel, by a ray from the crown's middle at the texel's height: the cap is whatever it meets first, the
	# arches and strips lie outside it (the cap is lobed, so no round profile fits it)
	normals = np.array([p.normal for p in obj.data.polygons])

	def inside(points, tri):
		ph = (points[:, 2] - lo) / (hi - lo)
		# the undersides of the arches face the middle; the cap faces away from it
		facing = (points[:, :2] - axis) @ normals[tri][:2] > 0
		out = (ph > CAP_FROM) & (ph < CAP_TO) & facing
		for i in np.where(out)[0]:
			p = Vector(points[i])
			o = Vector((axis[0], axis[1], p.z))
			ray = p - o
			far = ray.length
			if far <= eps:
				continue
			ray.normalize()
			# the orb's stem stands in the middle: what is hit in the inner half of the way does not count
			start = far * 0.5
			hit = tree.ray_cast(o + ray * start, ray, far - eps - start)[0]
			out[i] = hit is None
		return out

	def diamond(points, tri):
		ph = (points[:, 2] - lo) / (hi - lo)
		d = points[:, :2] - axis
		facing = d @ normals[tri][:2] > 0
		turn = (np.arctan2(d[:, 1], d[:, 0]) / (2 * math.pi) * DIAMONDS) % 1 - 0.5
		mid = (BAND_FROM + BAND_TO) / 2
		tall = (BAND_TO - BAND_FROM) * DIAMOND_TALL / 2
		return facing & (np.abs(turn) / (DIAMOND_WIDE / 2) + np.abs(ph - mid) / tall <= 1)

	return inside, diamond


def classes_by_height(obj, cells):
	vs = np.array([v.co for v in obj.data.vertices])
	lo, hi = vs[:, 2].min(), vs[:, 2].max()
	return [np.where((pts[:, 2] - lo) / (hi - lo) > HORN_FROM, IVORY, BRAMBLE) for _, _, _, pts in cells]


def neighbours(obj):
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bm.faces.ensure_lookup_table()
	near = [[l.face.index for e in f.edges for l in e.link_loops if l.face.index != f.index] for f in bm.faces]
	bm.free()
	return near


def loose_parts(near):
	part = [-1] * len(near)
	parts = 0
	for f in range(len(near)):
		if part[f] >= 0:
			continue
		stack = [f]
		while stack:
			x = stack.pop()
			if part[x] >= 0:
				continue
			part[x] = parts
			stack.extend(m for m in near[x] if part[m] < 0)
		parts += 1
	return np.array(part), parts


def jewels(obj, cells, raw, classes, inside):
	# the small details, a loose part each in the model, coloured whole (the owner, 2026-11-30: "tô màu kỹ hơn ở những chi
	# tiết nhỏ"): a small compact one is a sapphire, unless it is a pearl lying on the velvet cap; a small long one (a sun
	# ray) is gold; a middle-sized one (a fleur, the front lozenge) is a sapphire when the picture says so, else gold
	part, parts = loose_parts(neighbours(obj))
	vs = np.array([v.co for v in obj.data.vertices])
	tall = vs[:, 2].max() - vs[:, 2].min()
	lo = np.full((parts, 3), np.inf)
	hi = np.full((parts, 3), -np.inf)
	verts = [set() for _ in range(parts)]
	for p in obj.data.polygons:
		pts = vs[list(p.vertices)]
		i = part[p.index]
		lo[i] = np.minimum(lo[i], pts.min(axis=0))
		hi[i] = np.maximum(hi[i], pts.max(axis=0))
		verts[i].update(p.vertices)

	def spread(i):
		# the part's three spreads along its own axes, longest first: a ray is long, a set gem flat, a bead round
		pts = vs[list(verts[i])]
		return np.sqrt(np.maximum(np.linalg.eigvalsh(np.cov((pts - pts.mean(axis=0)).T)), 0))[::-1]

	votes = np.zeros((parts, len(NAMES)))
	for (tri, _, _, _), k in zip(cells, raw):
		seen = k[k >= 0]
		votes[part[tri]] += np.bincount(seen, minlength=len(NAMES))
	axis = (vs[:, :2].min(axis=0) + vs[:, :2].max(axis=0)) / 2
	tree = BVHTree.FromObject(obj, bpy.context.evaluated_depsgraph_get())
	choice = {}
	for i in range(parts):
		size = np.sort(hi[i] - lo[i])
		across = float(np.linalg.norm(size)) / tall
		if len(verts[i]) < 4:
			continue
		axes = spread(i)
		if across < GEM_SMALL:
			if axes[0] > axes[1] * GEM_LONG:
				choice[i] = GOLD
				continue
			choice[i] = SAPPHIRE
			if inside:
				# a pearl on the cap: the first thing met going in toward the middle is velvet
				mid = (lo[i] + hi[i]) / 2
				toward = Vector((axis[0] - mid[0], axis[1] - mid[1], 0)).normalized()
				reach = float(np.linalg.norm(size)) / 2
				hit = tree.ray_cast(Vector(mid) + toward * reach * 1.1, toward, reach * 3)
				if hit[0] is not None and inside(np.array([hit[0]]), hit[2])[0]:
					choice[i] = GOLD
		elif across < GEM_MEDIUM:
			blue = votes[i].sum() and votes[i][SAPPHIRE] >= votes[i].sum() * GEM_SHARE
			# a flat cut stone (the diamonds on the side fleurs); the fleurs themselves are bigger
			stone = axes[2] < axes[1] * GEM_FLAT and across < GEM_STONE
			choice[i] = SAPPHIRE if blue or stone else GOLD
	normals = np.array([p.normal for p in obj.data.polygons])
	depth = np.ptp(vs[:, 1])
	for (tri, _, _, points), k in zip(cells, classes):
		if part[tri] in choice:
			k[:] = choice[part[tri]]
		elif not inside:
			# on the tiara's big gold pieces a stone is whole triangles of blue; a few blue texels are the picture's noise
			blue = k == SAPPHIRE
			if blue.mean() < 0.5:
				k[blue] = GOLD
			else:
				k[:] = SAPPHIRE
		if inside:
			# the crown's big lozenge, front and back, is cast in one piece with the gold strip above it
			ph = (points[:, 2] - vs[:, 2].min()) / tall
			ahead = np.sign(points[:, 1] - axis[1]) * normals[tri][1] > STONE_FACING
			out = np.abs(points[:, 1] - axis[1]) > depth * STONE_OUT
			mid_x = np.abs(points[:, 0] - axis[0]) < tall * STONE_WIDE
			k[ahead & out & mid_x & (ph > STONE_FROM) & (ph < STONE_TO)] = SAPPHIRE


def settle(obj, cells, classes):
	# a hidden texel takes its triangle's colour; a triangle with none seen takes its neighbours'; a gem its main colour
	n = len(obj.data.polygons)
	tri_class = np.full(n, -1)
	for (tri, _, _, _), k in zip(cells, classes):
		seen = k[k >= 0]
		if len(seen):
			tri_class[tri] = np.bincount(seen, minlength=len(NAMES)).argmax()
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bm.faces.ensure_lookup_table()
	near = [[l.face.index for e in f.edges for l in e.link_loops if l.face.index != f.index] for f in bm.faces]
	for _ in range(50):
		todo = np.where(tri_class < 0)[0]
		if not len(todo):
			break
		new = tri_class.copy()
		for t in todo:
			got = [tri_class[m] for m in near[t] if tri_class[m] >= 0]
			if got:
				new[t] = max(set(got), key=got.count)
		tri_class = new
	tri_class[tri_class < 0] = GOLD
	bm.free()
	part, parts = loose_parts(near)
	area = np.array([p.area for p in obj.data.polygons])
	small = {}
	for i in range(parts):
		sel = part == i
		if area[sel].sum() < area.sum() * 0.03:
			small[i] = np.bincount(tri_class[sel], weights=area[sel], minlength=len(NAMES)).argmax()
	out = []
	for (tri, _, _, _), k in zip(cells, classes):
		k = k.copy()
		if part[tri] in small:
			k[:] = small[part[tri]]
		else:
			k[k < 0] = tri_class[tri]
		out.append(k)
	return out


def bake(cells, classes, name):
	buf = np.zeros((TEXTURE, TEXTURE, 4), dtype=np.float32)
	filled = np.zeros((TEXTURE, TEXTURE), dtype=bool)
	for (_, rows, cols, _), k in zip(cells, classes):
		rows, cols = np.clip(rows, 0, TEXTURE - 1), np.clip(cols, 0, TEXTURE - 1)
		buf[rows, cols, :3] = PALETTE[k]
		buf[rows, cols, 3] = 1
		filled[rows, cols] = True
	# grow the islands a few texels so their edges never show the empty texture
	for _ in range(6):
		for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			src = np.roll(np.roll(buf, dy, 0), dx, 1)
			got = np.roll(np.roll(filled, dy, 0), dx, 1) & ~filled
			buf[got] = src[got]
			filled |= got
	buf[..., 3] = 1
	img = bpy.data.images.new(name, TEXTURE, TEXTURE)
	img.pixels.foreach_set(buf.ravel())
	img.filepath_raw = f"{SRC}/painted_{name}.png"
	img.file_format = "PNG"
	img.save()
	return img


def dress(obj, img):
	mat = bpy.data.materials.new(obj.name)
	mat.use_nodes = True
	tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
	tex.image = img
	bsdf = mat.node_tree.nodes["Principled BSDF"]
	mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
	obj.data.materials.clear()
	obj.data.materials.append(mat)


def check(obj, name):
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE"
	scene.view_settings.view_transform = "Standard"
	scene.world = bpy.data.worlds.new("w")
	scene.world.use_nodes = True
	scene.world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1)
	scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.8
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
	sun.data.energy = 2.5
	sun.rotation_euler = (math.radians(45), 0, math.radians(-30))
	scene.collection.objects.link(sun)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.rotation_euler = (math.radians(80), 0, 0)
	scene.collection.objects.link(cam)
	scene.camera = cam
	vs = [v.co for v in obj.data.vertices]
	lo, hi = Vector(map(min, *vs)), Vector(map(max, *vs))
	cam.data.ortho_scale = max(hi.x - lo.x, hi.z - lo.z) * 1.1
	cam.location = (lo + hi) / 2 + Vector((0, -10, 10 * math.tan(math.radians(10))))
	cam.data.clip_end = 40
	scene.render.resolution_x = scene.render.resolution_y = 800
	scene.render.filepath = f"{REVIEW}/paint_{name}.png"
	bpy.ops.render.render(write_still=True)


for src, ref, rule, budget, name, cap in JOBS:
	bpy.ops.wm.read_factory_settings(use_empty=True)
	obj = load(f"{SRC}/{src}", name)
	tris = cut(obj, budget)
	unwrap(obj)
	cells = texels(obj)
	if ref:
		raw = classes_from_picture(obj, ref, rule, cells)
	else:
		raw = classes_by_height(obj, cells)
	classes = settle(obj, cells, raw)
	inside = None
	if cap:
		inside, diamond = velvet_cap(obj)
		for (tri, _, _, points), k in zip(cells, classes):
			# the band's gems are shapes in the metal: a whole triangle each, never loose specks
			k[k == VELVET] = GOLD
			k[:] = np.bincount(k, minlength=len(NAMES)).argmax()
			k[inside(points, tri)] = VELVET
			k[diamond(points, tri)] = SAPPHIRE
	if ref:
		jewels(obj, cells, raw, classes, inside)
		vs = np.array([v.co for v in obj.data.vertices])
		mid = (vs[:, :2].min(axis=0) + vs[:, :2].max(axis=0)) / 2
		normals = np.array([p.normal for p in obj.data.polygons])
		for (tri, _, _, points), k in zip(cells, classes):
			high = (points[:, 2] - vs[:, 2].min()) / np.ptp(vs[:, 2]) > ENAMEL_TO
			# and only on the outside: the inside of the ring is plain gold
			inward = (points[:, :2] - mid) @ normals[tri][:2] < 0
			k[(k == ENAMEL) & (high | inward)] = GOLD
	img = bake(cells, classes, name)
	dress(obj, img)
	check(obj, name)
	bpy.ops.object.select_all(action="DESELECT")
	obj.select_set(True)
	bpy.ops.export_scene.gltf(filepath=f"{SRC}/painted_{name}.glb", use_selection=True, export_format="GLB")
	counts = np.bincount(np.concatenate(classes), minlength=len(NAMES))
	print(f"PAINT {name} tris={tris} texels={dict(zip(NAMES, counts.tolist()))}")
print("DONE")
