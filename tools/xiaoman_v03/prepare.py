"""Blender 4.5, run with -b --factory-startup -P tools/xiaoman_v03/prepare.py."""
from pathlib import Path
import math
import bpy
import numpy as np
from mathutils import Matrix, Vector

folder = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.import_scene.gltf(filepath=str(folder / 'Xiaoman_Decoded.glb'), merge_vertices=True)
body, = [obj for obj in bpy.context.scene.objects if obj.type == 'MESH']
body.name = 'Xiaoman'
mesh = body.data
mesh.name = 'Xiaoman_High'
body.data.materials[0].name = 'Xiaoman_PBR'
# Original toes point along +X. Blender -Y maps to Godot +Z.
height = 1.70
scale = height / body.dimensions.z
mesh.transform(Matrix.Scale(scale, 4) @ Matrix.Rotation(-math.pi/2, 4, 'Z') @ body.matrix_world)
body.matrix_world = Matrix.Identity(4)
mesh.update()
coords = np.empty(len(mesh.vertices)*3, dtype=np.float32)
mesh.vertices.foreach_get("co", coords)
x, y, z = coords.reshape(-1, 3).T
print('BOUNDS', [(float(a.min()), float(a.max())) for a in (x,y,z)])
print('SOURCE', len(mesh.vertices), len(mesh.polygons))
for img in bpy.data.images:
    if img.type == 'IMAGE':
        print(img.name, tuple(img.size), img.colorspace_settings.name)
        if not img.packed_file:
            img.pack()
# Keep dense detail on the hairline, eyelids, kerchief and fingers.
sensitive = (z > 1.40) | ((np.abs(x) > .28) & (z < .92)) | ((np.abs(x) < .033) & (y < -.1) & (z > 1.10))
group = body.vertex_groups.new(name='Reduce_Cloth')
group.add(np.where(~sensitive)[0].tolist(), 1., 'REPLACE')
group.add(np.where(sensitive)[0].tolist(), .92, 'REPLACE')
mod = body.modifiers.new('Preview only', 'DECIMATE')
mod.ratio = min(1., 128000 / len(mesh.polygons))
mod.vertex_group = group.name
mod.vertex_group_factor = .00001
mod.use_collapse_triangulate = True
mod.show_viewport = mod.show_render = False
bpy.context.view_layer.objects.active = body
body.select_set(True)
for area in bpy.context.screen.areas:
    if area.type == 'VIEW_3D':
        space = area.spaces.active
        space.region_3d.view_distance = 2.65
        space.region_3d.view_location = Vector((0,0,.85))
        space.region_3d.view_rotation = Vector((0,1,0)).to_track_quat('-Z','Y')
        space.region_3d.view_perspective = 'ORTHO'
        space.shading.color_type = 'TEXTURE'
        space.overlay.show_overlays = False
bpy.ops.wm.save_as_mainfile(filepath=str(folder / 'Xiaoman_Master.blend'), compress=True)
mod.show_viewport = mod.show_render = True
bpy.ops.object.modifier_apply(modifier=mod.name)
print('PREVIEW', len(mesh.vertices), len(mesh.polygons))
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1] / 'assets' / 'archive' / 'Xiaoman_Review.glb'),
    export_format='GLB', export_yup=True, export_animations=False,
    export_image_format='AUTO', export_tangents=True, export_keep_originals=False)
