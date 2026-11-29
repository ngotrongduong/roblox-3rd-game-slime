# Makes the extra weapon sets (docs/WEAPONS.md §4b) from the owner's low-poly library (C:/Ai kiem tien/products/
# lowpoly-library, CC0): each weapon one mesh named by its gear id, its long axis up (Blender Z = Roblox Y), its flat face
# to the camera (Blender Y = Roblox Z), the head at the top, a bow's belly at Blender -X like the owner's bows
# (tools/blender/weapon_kit.py), cut down to about BUDGET triangles, centred on its box. Writes one FBX a set
# (art/models/weapons/<set>.fbx, uploaded as a Model), one texture a weapon (<id>.png, 512, uploaded as an image), a review
# picture a set (review/kit_<set>.png) and an icon render a weapon (review/icon_<id>.png; tools/blender/weapon_icons_finish.py
# outlines it). Prints one KIT line a weapon with its size in Roblox axes.
# Run: tools/blender/weapon_sets.ps1
import bpy, bmesh, math
from mathutils import Vector, Matrix

LIB = "C:/Ai kiem tien/products/lowpoly-library/models/Weapons"
ROOT = "C:/Roblox 3rd game/art/models/weapons"
REVIEW = ROOT + "/review"
BUDGET = 1600
# A model whose seams tear when cut to BUDGET keeps this many (still under a Legendary's 2800).
BIG = {"axe-iron": 2800, "crystal-core": 2800}
# (gear id, library file, height in Blender units: a set's tiers grow a little like the owner's, icon turn in degrees,
# kind: "head" puts the wider end up, "tip" the narrower end, "bow" the belly to -X)
SETS = {
	"axe": [
		("axe-wood", "Axes/Primitive_Stone_Axe_4007t.glb", 0.32, 45, "head"),
		("axe-iron", "Axes/Battle_Axe_5802t.glb", 0.33, 45, "head"),
		("axe-core", "Axes/Frostbite_Battleaxe_700t.glb", 0.345, 45, "head"),
	],
	"ember": [
		("ember-wood", "Bows_Crossbows/Recurve_Bow_3128t.glb", 0.32, 0, "bow"),
		("ember-iron", "Bows_Crossbows/Hunt_Bow_Uncommon_2069t.glb", 0.32, 0, "bow"),
		("ember-core", "Bows_Crossbows/Ember_Bow_Epic_2108t.glb", 0.32, 0, "bow"),
	],
	"crystal": [
		("crystal-wood", "Staffs_Wands/Azure_Crystal_Staff_3142t.glb", 0.51, 45, "tip"),
		("crystal-iron", "Staffs_Wands/Medieval_Fantasy_Wizard_Staff_5577t.glb", 0.525, 45, "head"),
		("crystal-core", "Staffs_Wands/Mystic_Crystal_Staff_10000t_2.glb", 0.54, 45, "head"),
	],
}


def base_colour(obj):
	for mat in obj.data.materials:
		if not (mat and mat.use_nodes):
			continue
		for node in mat.node_tree.nodes:
			if node.type == "BSDF_PRINCIPLED":
				links = node.inputs["Base Color"].links
				if links and links[0].from_node.type == "TEX_IMAGE":
					return links[0].from_node.image
	raise RuntimeError(f"{obj.name}: no base colour texture")


def load(gear, path):
	before = set(bpy.data.objects)
	bpy.ops.import_scene.gltf(filepath=f"{LIB}/{path}")
	new = [o for o in bpy.data.objects if o not in before]
	meshes = [o for o in new if o.type == "MESH"]
	bpy.ops.object.select_all(action="DESELECT")
	for o in meshes:
		o.select_set(True)
	bpy.context.view_layer.objects.active = meshes[0]
	if len(meshes) > 1:
		bpy.ops.object.join()
	obj = bpy.context.view_layer.objects.active
	obj.parent = None
	bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
	for o in new:
		if o != obj:
			bpy.data.objects.remove(o)
	obj.name = obj.data.name = gear
	return obj


def bounds(obj):
	vs = [v.co for v in obj.data.vertices]
	return Vector(map(min, *vs)), Vector(map(max, *vs))


def orient(obj, height, kind):
	lo, hi = bounds(obj)
	size = hi - lo
	# axes from longest to thinnest go to Z, X, Y
	order = sorted(range(3), key=lambda i: -size[i])
	rows = [None, None, None]
	for target, source in zip((2, 0, 1), order):
		row = [0.0, 0.0, 0.0]
		row[source] = 1.0
		rows[target] = row
	m = Matrix(rows)
	if m.determinant() < 0:
		m[1] = [-x for x in m[1]]
	obj.data.transform(m.to_4x4())
	lo, hi = bounds(obj)
	obj.data.transform(Matrix.Translation(-(lo + hi) / 2))
	lo, hi = bounds(obj)
	h = hi.z - lo.z
	vs = [v.co for v in obj.data.vertices]
	if kind != "bow":
		# the head is the wider end (a "tip" model's crystal is its narrower one)
		def width(sel):
			xs = [v.x for v in sel] or [0]
			return max(xs) - min(xs)
		top = width([v for v in vs if v.z > hi.z - h * 0.3])
		bottom = width([v for v in vs if v.z < lo.z + h * 0.3])
		if (bottom > top) == (kind == "head"):
			obj.data.transform(Matrix.Rotation(math.pi, 4, "Y"))
	else:
		# the grip, in the middle of the bow's height, stands at its belly side: that side goes to -X
		mid = [v.x for v in vs if abs(v.z) < h * 0.1]
		if sum(mid) / max(1, len(mid)) > 0:
			obj.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
	obj.data.transform(Matrix.Scale(height / h, 4))
	obj.data.update()


def decimate(obj):
	# the glTF import splits the mesh at every UV seam; welded first, a cut cannot tear the seams open (the owner saw
	# broken shapes, 2026-11-30). UVs live on the corners, so welding keeps them.
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00001)
	bm.to_mesh(obj.data)
	bm.free()
	tris = sum(len(p.vertices) - 2 for p in obj.data.polygons)
	budget = BIG.get(obj.name, BUDGET)
	if tris > budget:
		mod = obj.modifiers.new("d", "DECIMATE")
		mod.ratio = budget / tris
		bpy.ops.object.select_all(action="DESELECT")
		obj.select_set(True)
		bpy.context.view_layer.objects.active = obj
		bpy.ops.object.modifier_apply(modifier="d")
	return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def save_texture(obj, gear):
	image = base_colour(obj)
	if image.size[0] > 512:
		image.scale(512, 512)
	image.filepath_raw = f"{ROOT}/{gear}.png"
	image.file_format = "PNG"
	image.save()


def stage():
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE"
	scene.view_settings.view_transform = "Standard"
	world = bpy.data.worlds.new("w")
	scene.world = world
	world.use_nodes = True
	world.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1)
	world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
	sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
	sun.data.energy = 2.4
	sun.rotation_euler = (math.radians(40), math.radians(-20), math.radians(-25))
	scene.collection.objects.link(sun)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.rotation_euler = (math.radians(90), 0, 0)
	cam.data.clip_end = 30
	scene.collection.objects.link(cam)
	scene.camera = cam
	return cam


def review(pieces, name, cam):
	scene = bpy.context.scene
	scene.render.film_transparent = False
	scene.render.resolution_x, scene.render.resolution_y = 1500, 600
	sizes = [bounds(p)[1] - bounds(p)[0] for p in pieces]
	widest = max(max(s.x for s in sizes), max(s.z for s in sizes) * 0.5) * 1.3
	tallest = max(s.z for s in sizes)
	for i, p in enumerate(pieces):
		p.location = (i * widest, 0, 0)
	cam.data.ortho_scale = max(widest * len(pieces), tallest * 1500 / 600) * 1.02
	cam.location = Vector(((len(pieces) - 1) * widest / 2, -10, 0))
	scene.render.filepath = f"{REVIEW}/kit_{name}.png"
	bpy.ops.render.render(write_still=True)
	for p in pieces:
		p.location = (0, 0, 0)


def icon(piece, turn, cam, others):
	scene = bpy.context.scene
	scene.render.film_transparent = True
	scene.render.resolution_x = scene.render.resolution_y = 512
	for o in others:
		o.hide_render = o != piece
	piece.rotation_euler = (0, math.radians(turn), 0)
	bpy.context.view_layer.update()
	vs = [piece.matrix_world @ v.co for v in piece.data.vertices]
	lo, hi = Vector(map(min, *vs)), Vector(map(max, *vs))
	cam.data.ortho_scale = max(hi.x - lo.x, hi.z - lo.z) * 1.08
	cam.location = (lo + hi) / 2 + Vector((0, -2, 0))
	scene.render.filepath = f"{REVIEW}/icon_{piece.name}.png"
	bpy.ops.render.render(write_still=True)
	piece.rotation_euler = (0, 0, 0)
	for o in others:
		o.hide_render = False


def export(pieces, name):
	bpy.ops.object.select_all(action="DESELECT")
	for p in pieces:
		p.select_set(True)
	bpy.context.view_layer.objects.active = pieces[0]
	bpy.ops.export_scene.fbx(filepath=f"{ROOT}/{name}.fbx", use_selection=True, object_types={"MESH"},
		axis_forward="-Z", axis_up="Y", apply_scale_options="FBX_SCALE_ALL", apply_unit_scale=True,
		use_space_transform=True, bake_space_transform=False, mesh_smooth_type="FACE", use_mesh_modifiers=False,
		use_tspace=False, path_mode="AUTO", embed_textures=False)
	print(f"FBX {name}.fbx")


for name, rows in SETS.items():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	cam = stage()
	pieces = []
	for gear, path, height, turn, kind in rows:
		obj = load(gear, path)
		orient(obj, height, kind)
		tris = decimate(obj)
		save_texture(obj, gear)
		lo, hi = bounds(obj)
		size = hi - lo
		# (the FBX export turns Blender (x, y, z) into Roblox (-x, z, y))
		print(f"KIT {gear} tris={tris} size={round(size.x, 4)} {round(size.z, 4)} {round(size.y, 4)}")
		pieces.append(obj)
	review(pieces, name, cam)
	for p, row in zip(pieces, rows):
		p.rotation_mode = "XYZ"
		icon(p, row[3], cam, pieces)
	export(pieces, name)
print("DONE")
