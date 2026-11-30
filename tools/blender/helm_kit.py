# Helms the slimes wear on their heads (the owner, 2026-11-30: "tôi muốn helmet có thể đeo được cho slime ... tìm trong
# kho mẫu"), from the owner's low-poly library (C:/Ai kiem tien/products/lowpoly-library, CC0). Each helm is welded and
# cut to BUDGET triangles (as tools/blender/weapon_sets.py), sized on the slime body (one body height = 1, the body's
# radius at a height in src/shared/SlimeShape.luau) and rendered worn, for the owner to choose before anything is uploaded.
# Run: tools/blender/helm_kit.ps1
import bpy, bmesh, math, sys
from mathutils import Vector, Matrix

LIB = "C:/Ai kiem tien/products/lowpoly-library/models"
OWN = "C:/Roblox 3rd game/art/models/helms/source"
BODY = "C:/Roblox 3rd game/art/models/slime_body/SlimeBody.fbx"
REVIEW = "C:/Roblox 3rd game/art/models/helms/review"
BUDGET = 1800
# (gear id, library file, tier, kind, turn in degrees about the up axis, the number the owner knows it by)
# kind "cover": a helmet worn over the whole head, the face behind its opening (the owner, 2026-11-30: "trùm kín mặt");
# "brow": a band around the head just above the eyes; "crown": a ring sitting on the crown of the head;
# "mushroom": a cap worn as a hat, its stem hidden in the head.
# Left out: tall closed helms (Knight_Helmet, Golden_Gladiator, Helmet_2639); the owner dropped Helmet_Lamp (1) and
# Crimson_Warhound_Helm (10), and Starry_Crown (12) came out broken.
HELMS = [
	("helm-wood", "Weapons/Armor_Helmets/Watermelon_Helmet_4271t.glb", "Common", "cover", 0, 5),
	("helm-iron", "Weapons/Armor_Helmets/Iron_Warrior_Helmet_6900t.glb", "Uncommon", "cover", 0, 2),
	("helm-core", "Weapons/Armor_Helmets/Wolf_Helmet_2110t.glb", "Epic", "cover", 0, 3),
	("helm-bramble", "Props/Treasure_Loot/Emerald_Crown_4013t.glb", "Epic", "crown", 0, 4),
	("helm-mooncap", "Props/Nature/Lilac_Mooncap_552t.glb", "Common", "mushroom", 0, 6),
	("helm-toadstool", "Props/Nature/Scarlet_Cap_Meadow_7758t.glb", "Common", "mushroom", 0, 7),
	("helm-circlet", "Props/Treasure_Loot/Crown_2162t.glb", "Uncommon", "brow", 0, 8),
	("helm-horned", "Weapons/Armor_Helmets/Armor_Helmets_ebb0f4_6034t.glb", "Uncommon", "cover", 0, 9),
	("helm-tiara", "Props/Treasure_Loot/Pink_Crystal_Tiara_2936t.glb", "Epic", "crown", 0, 11),
	("helm-seraph", "Props/Treasure_Loot/Seraphic_Hood_Golden_Wings_8559t.glb", "Mythic", "cover", 0, 13),
	# the owner's own Tripo hats (2026-11-30); the three he sent bare were coloured by tools/blender/helm_paint.py
	("helm-feather", f"{OWN}/tripo_convert_1fb36ca6-6cf5-4a12-9457-4cce6d0fac81.glb", "Uncommon", "hat", 90, 14),
	("helm-sun-tiara", f"{OWN}/painted_sun-tiara.glb", "Epic", "crown", 0, 15),
	("helm-crown", f"{OWN}/painted_royal-crown.glb", "Legendary", "crown", 0, 16),
	("helm-antler", f"{OWN}/painted_antler-crown.glb", "Mythic", "crown", 0, 17),
	("helm-wizard", f"{OWN}/tripo_convert_8c9dab72-2843-4e86-8955-b99c35038bd9.glb", "Epic", "hat", 0, 18),
	("helm-paper", f"{OWN}/tripo_convert_c80d22fc-7b2e-4309-8d8d-a2487f02c3bc.glb", "Common", "hat", 0, 19),
	("helm-leaf", f"{OWN}/tripo_convert_e60b5d0f-3b81-44ee-a723-215684a885af.glb", "Common", "hat", 0, 20),
	("helm-straw", f"{OWN}/tripo_convert_f6230125-edd6-497a-8301-f7bd46eb7c57.glb", "Common", "hat", 0, 21),
]
# a piece's width across in body heights (the body is 1.05 wide at most), and how much of it the skin fills at its rim
WIDTH = {"crown": 0.78, "mushroom": 0.95, "hat": 0.9, "cover": 1.4}
# a piece wider or narrower than its kind's
# (the owner, 2026-11-30: 14, 15, 16, 20 and 21 a little bigger)
# (14 is turned to wear its peak in front, so its width across is its old depth)
# (the owner, 2026-11-30: 5 narrower with its height kept; 2 down 10%, 3 and 9 down 5%, whole)
OWN_WIDTH = {"helm-wood": 1.28, "helm-iron": 1.35, "helm-core": 1.57, "helm-horned": 1.33, "helm-feather": 0.62,
	"helm-sun-tiara": 0.9, "helm-crown": 0.94, "helm-antler": 1.0, "helm-wizard": 1.05, "helm-paper": 0.85,
	"helm-leaf": 1.15, "helm-straw": 1.15}
# a piece wider than the head seats as if it were this wide: its brim stands out past the skin
SEAT_MAX = 1.0
# covering helmets narrower than COVER_WIDTH that keep its full height (any other one is scaled whole)
KEEP_HEIGHT = {"helm-wood"}
# hats sunk this much lower on the head than their brim's edge gives (body heights), and hats set level by their brim
# (18 came leaning back)
# (15, 17 and 20 lowered to just touch the head, the owner 2026-11-30)
OWN_DROP = {"helm-feather": 0.2, "helm-sun-tiara": 0.05, "helm-antler": 0.04, "helm-leaf": 0.05}
LEVEL = {"helm-wizard", "helm-sun-tiara"}
# helms worn as their side wings only: the share of the half width the wings start past
WINGS_ONLY = {"helm-seraph": 0.47}
WING_FROM = 0.35
# a piece left after the cut stays only if it has this share of the biggest piece's skin
WING_PIECE = 0.15
# the painted crowns keep the triangles their texture was painted on
OWN_BUDGET = {"helm-sun-tiara": 3500, "helm-crown": 3500, "helm-antler": 2500}
RIM_HUG = 0.92
# a covering helmet is stretched round the body: this wide and deep, from this height to this one (the eyes are at 0.51)
# (the owner, 2026-11-30: bigger, so the whole head is inside); a wider one grows upward by the same share
COVER_WIDTH, COVER_BOTTOM, COVER_TOP = 1.4, -0.02, 1.22
# a brow band sits here (its lowest point, the jewel at the front, just over the eyes), a little wider than the body there
BROW, BROW_EASE = 0.6, 1.06


def radius(y):
	profile = [0.1164, 0.3466, 0.4251, 0.4704, 0.4995, 0.5171, 0.5258, 0.5269, 0.5221, 0.5131, 0.4997, 0.4811, 0.4568,
		0.4248, 0.3822, 0.3253, 0.2417, 0.1508, 0.0997, 0.0671, 0.0]
	f = min(max(y, 0), 1) / 0.05
	i = min(int(f), len(profile) - 2)
	return profile[i] + (profile[i + 1] - profile[i]) * (f - i)


def join_new(before, name):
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
	# the glTF importer leaves quaternion rotation, which ignores rotation_euler
	obj.rotation_mode = "XYZ"
	return obj


def bounds(obj):
	vs = [v.co for v in obj.data.vertices]
	return Vector(map(min, *vs)), Vector(map(max, *vs))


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
	return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def body():
	before = set(bpy.data.objects)
	bpy.ops.import_scene.fbx(filepath=BODY)
	obj = join_new(before, "body")
	lo, hi = bounds(obj)
	obj.data.transform(Matrix.Translation(Vector((-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z))))
	obj.data.transform(Matrix.Scale(1 / (hi.z - lo.z), 4))
	mat = bpy.data.materials.new("goo")
	mat.use_nodes = True
	bsdf = mat.node_tree.nodes["Principled BSDF"]
	bsdf.inputs["Base Color"].default_value = (0.05, 0.25, 0.8, 1)
	bsdf.inputs["Roughness"].default_value = 0.25
	obj.data.materials.clear()
	obj.data.materials.append(mat)
	# two eyes on the front (-Y), where the face sits, to see whether a helm hides them
	eye = bpy.data.materials.new("eye")
	eye.use_nodes = True
	eye.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.02, 0.02, 1)
	parts = [obj]
	# (Config.Slime FaceHeight 0.51, EyeX 0.215)
	for side in (-1, 1):
		bpy.ops.mesh.primitive_uv_sphere_add(radius=0.065, location=(side * 0.215, -radius(0.51) + 0.06, 0.51))
		e = bpy.context.active_object
		e.data.materials.append(eye)
		parts.append(e)
	bpy.ops.object.select_all(action="DESELECT")
	for p in parts:
		p.select_set(True)
	bpy.context.view_layer.objects.active = obj
	bpy.ops.object.join()
	return obj


def rim_height(width):
	# the height on the upper body where its diameter is a little under the piece's width: the rim hugs the skin there
	y = 0.35
	while y < 0.95 and 2 * radius(y) > width * RIM_HUG:
		y += 0.005
	return y


def level(obj):
	# the brim (the lowest fifth) laid flat: the normal of its plane, its direction of least spread, turned straight up
	lo, hi = bounds(obj)
	pts = [v.co for v in obj.data.vertices if v.co.z < lo.z + (hi.z - lo.z) * 0.2]
	mid = sum(pts, Vector()) / len(pts)
	cov = Matrix(((0, 0, 0), (0, 0, 0), (0, 0, 0)))
	for p in pts:
		d = p - mid
		for i in range(3):
			for j in range(3):
				cov[i][j] += d[i] * d[j]
	n = Vector((0, 0, 1))
	inv = cov.inverted_safe()
	for _ in range(30):
		n = (inv @ n).normalized()
	if n.z < 0:
		n = -n
	obj.data.transform(n.rotation_difference(Vector((0, 0, 1))).to_matrix().to_4x4())


def fit(obj, kind, turn, width, gear):
	obj.data.transform(Matrix.Rotation(math.radians(turn), 4, "Z"))
	if gear in LEVEL:
		level(obj)
	lo, hi = bounds(obj)
	obj.data.transform(Matrix.Translation(Vector((-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z))))
	lo, hi = bounds(obj)
	if kind == "cover":
		# a helmet is taller than wide, a slime the other way: widened round the body, its height kept to the body's
		sx = width / (hi.x - lo.x)
		sy = max(sx, width / (hi.y - lo.y))
		grow = max(width, COVER_WIDTH) if gear in KEEP_HEIGHT else width
		sz = (COVER_TOP - COVER_BOTTOM) * grow / COVER_WIDTH / (hi.z - lo.z)
		obj.data.transform(Matrix.Diagonal((sx, sy, sz, 1)))
		obj.data.transform(Matrix.Translation(Vector((0, 0, COVER_BOTTOM))))
		obj.data.update()
		return
	if kind == "brow":
		obj.data.transform(Matrix.Scale(2 * radius(BROW) * BROW_EASE / (hi.x - lo.x), 4))
		obj.data.transform(Matrix.Translation(Vector((0, 0, BROW))))
		obj.data.update()
		return
	# sized by its width across (a helm is deeper than wide), seated where the body is that wide, above the eyes
	obj.data.transform(Matrix.Scale(width / (hi.x - lo.x), 4))
	seat = 0
	if kind in ("mushroom", "hat"):
		# the cap's or brim's edge (the lowest point of its outer ring) sits on the skin, a stem goes down inside
		seat = min(v.co.z for v in obj.data.vertices if abs(v.co.x) > width * 0.35)
	drop = OWN_DROP.get(gear, 0)
	# a hat is seated by its narrower way across: an oval brim must clear the skin front and back too (a crown keeps
	# its seat by its width, the owner liked where 17 sat)
	lo, hi = bounds(obj)
	across = min(hi.x - lo.x, hi.y - lo.y, SEAT_MAX) if kind == "hat" else min(width, SEAT_MAX)
	obj.data.transform(Matrix.Translation(Vector((0, 0, rim_height(across) - seat - drop))))
	obj.data.update()


def keep_wings(obj, side):
	# only the gold wings out at the sides (the owner, 2026-11-30, of 13: "chỉ dùng 2 cặp cánh vàng 2 bên"): the model is
	# one piece, so a face stays when its colour in the texture is gold and it lies past `side` of the half width
	bsdf = next(n for m in obj.data.materials for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
	img = bsdf.inputs["Base Color"].links[0].from_node.image
	w, h = img.size
	px = list(img.pixels)
	uv = obj.data.uv_layers.active.data
	half = max(abs(v.co.x) for v in obj.data.vertices)
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	gone = []
	for f, p in zip(bm.faces, obj.data.polygons):
		u = sum(uv[i].uv.x for i in p.loop_indices) / p.loop_total % 1
		v = sum(uv[i].uv.y for i in p.loop_indices) / p.loop_total % 1
		at = (int(v * (h - 1)) * w + int(u * (w - 1))) * 4
		r, g, b = px[at:at + 3]
		gold = max(r, g, b) > 0.25 and max(r, g, b) - min(r, g, b) > 0.25 * max(r, g, b)
		# the gold cheek guards below are only rims once their white is gone: the wings are above WING_FROM
		if not gold or abs(p.center.x) < side * half or p.center.z < WING_FROM:
			gone.append(f)
	bmesh.ops.delete(bm, geom=gone, context="FACES")
	# what is left of the face trim are slivers in front of the face: only the big pieces (the wings) stay
	seen, pieces = set(), []
	for f in bm.faces:
		if f in seen:
			continue
		piece, stack = [], [f]
		while stack:
			x = stack.pop()
			if x in seen:
				continue
			seen.add(x)
			piece.append(x)
			stack.extend(o for e in x.edges for o in e.link_faces if o not in seen)
		pieces.append(piece)
	big = max(sum(f.calc_area() for f in p) for p in pieces)
	small = [f for p in pieces if sum(f.calc_area() for f in p) < big * WING_PIECE for f in p]
	bmesh.ops.delete(bm, geom=small, context="FACES")
	bm.to_mesh(obj.data)
	bm.free()


def label(text, at):
	bpy.ops.object.text_add(location=at, rotation=(math.radians(90), 0, 0))
	t = bpy.context.active_object
	t.data.body = text
	t.data.size = 0.13
	t.data.align_x = "CENTER"
	mat = bpy.data.materials.new("ink")
	mat.use_nodes = True
	mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.05, 0.05, 0.05, 1)
	t.data.materials.append(mat)


def stage(width, height):
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE"
	scene.view_settings.view_transform = "Standard"
	# no mirrored labels in the glossy bodies
	scene.eevee.use_raytracing = False
	scene.render.resolution_x, scene.render.resolution_y = int(width * 260), int(height * 260)
	world = bpy.data.worlds.new("w")
	scene.world = world
	world.use_nodes = True
	world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1)
	world.node_tree.nodes["Background"].inputs[1].default_value = 0.7
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
	sun.data.energy = 2.6
	sun.rotation_euler = (math.radians(40), math.radians(-20), math.radians(-25))
	scene.collection.objects.link(sun)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = width
	cam.rotation_euler = (math.radians(80), 0, 0)
	cam.location = (width / 2 - 0.9, -20, height / 2 - 0.55 + 20 * math.tan(math.radians(10)))
	cam.data.clip_end = 60
	scene.collection.objects.link(cam)
	scene.camera = cam


def make(row):
	# one helm imported, cut and fitted on the body (body heights, feet at 0, front -Y); also used by helm_export.py
	gear, path, tier, kind, turn, known = row
	before = set(bpy.data.objects)
	bpy.ops.import_scene.gltf(filepath=path if path.startswith("C:") else f"{LIB}/{path}")
	helm = join_new(before, gear)
	tris = cut(helm, OWN_BUDGET.get(gear, BUDGET))
	fit(helm, kind, turn, OWN_WIDTH.get(gear, WIDTH.get(kind)), gear)
	if gear in WINGS_ONLY:
		keep_wings(helm, WINGS_ONLY[gear])
	return helm, sum(len(p.vertices) - 2 for p in helm.data.polygons) if gear in WINGS_ONLY else tris


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	# numbers after "--" (the owner's numbers): only those, each from the front and from the side, into helms_check.png
	picked = [int(a) for a in sys.argv[sys.argv.index("--") + 1:]] if "--" in sys.argv else []
	rows_in = [h for h in HELMS if h[5] in picked] if picked else HELMS
	shots = [(h, yaw) for h in rows_in for yaw in ((-12, -90) if picked else (-12,))]
	COLS, STEP_X, STEP_Z = 6, 1.8, 2.8
	rows = (len(shots) + COLS - 1) // COLS
	stage(COLS * STEP_X, rows * STEP_Z)
	template = body()
	made = {}
	for n, (row, yaw) in enumerate(shots):
		gear, path, tier, kind, turn, known = row
		if gear in made:
			helm = made[gear].copy()
			bpy.context.scene.collection.objects.link(helm)
		else:
			helm, tris = make(row)
			made[gear] = helm
			lo, hi = bounds(helm)
			print(f"HELM {gear} tris={tris} size={round(hi.x - lo.x, 3)} {round(hi.z - lo.z, 3)} {round(hi.y - lo.y, 3)}")
		x, z = (n % COLS) * STEP_X, -(n // COLS) * STEP_Z + (rows - 1) * STEP_Z
		slime = template.copy()
		bpy.context.scene.collection.objects.link(slime)
		for o in (slime, helm):
			o.rotation_euler = (0, 0, math.radians(yaw))
			o.location = (x, 0, z)
		label(f"{known}. {tier}\n{gear}", (x, -1, z - 0.4))
	bpy.data.objects.remove(template)
	bpy.context.scene.render.filepath = f"{REVIEW}/{'helms_check' if picked else 'helms_on_slime'}.png"
	bpy.ops.render.render(write_still=True)
	print("DONE")


if __name__ == "__main__":
	main()
