# The helms the owner approved (2026-11-30, "Duyệt"), as they go into the game: each fitted on the slime body exactly as
# in the review picture (tools/blender/helm_kit.py `make`), one mesh named by its gear id, all in one FBX
# (art/models/helms/helms.fbx, uploaded as a Model), one texture a helm (<id>.png) and an icon render a helm
# (review/icon_<id>.png; tools/blender/weapon_icons_finish.py outlines it). Prints one HELMKIT line a helm with its size
# and its middle in the body's mesh space (Roblox axes, body heights, feet at 0): Config.Helms.Models.
# Run: tools/blender/helm_export.ps1
import bpy, math, sys
from mathutils import Vector, Matrix

sys.path.append("C:/Roblox 3rd game/tools/blender")
import helm_kit as K

ROOT = "C:/Roblox 3rd game/art/models/helms"
REVIEW = ROOT + "/review"
TEXTURE = 512
# the crowns painted by helm_paint.py keep their 1024 (their jewels are a few texels wide)
BIG = {"helm-sun-tiara", "helm-crown", "helm-antler"}


def image_of(obj):
	images = set()
	for mat in obj.data.materials:
		for node in mat.node_tree.nodes if mat and mat.use_nodes else []:
			if node.type == "BSDF_PRINCIPLED":
				links = node.inputs["Base Color"].links
				if links and links[0].from_node.type == "TEX_IMAGE":
					images.add(links[0].from_node.image)
	if len(images) != 1:
		raise RuntimeError(f"{obj.name}: {len(images)} base colour textures, one expected")
	return images.pop()


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.view_settings.view_transform = "Standard"
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 512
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
cam.data.clip_end = 40
scene.collection.objects.link(cam)
scene.camera = cam

pieces = []
for row in K.HELMS:
	gear = row[0]
	helm, tris = K.make(row)
	image = image_of(helm)
	side = 1024 if gear in BIG else TEXTURE
	if image.size[0] > side:
		image.scale(side, side)
	image.filepath_raw = f"{ROOT}/{gear}.png"
	image.file_format = "PNG"
	image.save()
	lo, hi = K.bounds(helm)
	size, mid = hi - lo, (lo + hi) / 2
	# (the FBX export turns Blender (x, y, z) into Roblox (-x, z, y))
	print(f"HELMKIT {gear} tris={tris} size={size.x:.4f} {size.z:.4f} {size.y:.4f} at={-mid.x:.4f} {mid.z:.4f} {mid.y:.4f}")
	pieces.append(helm)

# icons: each helm alone, from the front a little above and turned a little, filling the square
for helm in pieces:
	for o in pieces:
		o.hide_render = o != helm
	# (the wings alone read best straight on: turned, one hides behind the other)
	helm.rotation_euler = (0, 0, math.radians(0 if helm.name == "helm-seraph" else -20))
	bpy.context.view_layer.update()
	cam.rotation_euler = (math.radians(72), 0, 0)
	bpy.context.view_layer.update()
	to_cam = cam.matrix_world.to_3x3().inverted()
	vs = [to_cam @ (helm.matrix_world @ v.co) for v in helm.data.vertices]
	lo, hi = Vector(map(min, *vs)), Vector(map(max, *vs))
	cam.data.ortho_scale = max(hi.x - lo.x, hi.y - lo.y) * 1.08
	middle = cam.matrix_world.to_3x3() @ Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, 0))
	cam.location = middle + cam.matrix_world.to_3x3() @ Vector((0, 0, 10))
	scene.render.filepath = f"{REVIEW}/icon_{helm.name}.png"
	bpy.ops.render.render(write_still=True)
	helm.rotation_euler = (0, 0, 0)
for o in pieces:
	o.hide_render = False

bpy.ops.object.select_all(action="DESELECT")
for p in pieces:
	p.select_set(True)
bpy.context.view_layer.objects.active = pieces[0]
bpy.ops.export_scene.fbx(filepath=f"{ROOT}/helms.fbx", use_selection=True, object_types={"MESH"},
	axis_forward="-Z", axis_up="Y", apply_scale_options="FBX_SCALE_ALL", apply_unit_scale=True,
	use_space_transform=True, bake_space_transform=False, mesh_smooth_type="FACE", use_mesh_modifiers=False,
	use_tspace=False, path_mode="AUTO", embed_textures=False)
print("FBX helms.fbx")
print("DONE")
