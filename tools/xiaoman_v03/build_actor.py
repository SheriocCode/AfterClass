"""Build AfterClass's playable skinned character from the decoded Tripo Mixamo export."""
from pathlib import Path
from math import pi, exp
import bpy
from mathutils import Matrix, Vector

folder = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(folder/'Rig_Decoded.glb'), merge_vertices=True)
scene = bpy.context.scene
rig, = [o for o in scene.objects if o.type == 'ARMATURE']
body, = [o for o in scene.objects if o.type == 'MESH' and o.vertex_groups]
# Blender's glTF importer creates a hidden bone widget. Export only the skin and rig.
rig.name = 'XiaomanRig'
body.name = 'Xiaoman'
body.data.materials[0].name = 'Uniform'
xf = Matrix.Scale(1.70/body.dimensions.z,4) @ Matrix.Rotation(-pi/2,4,'Z')
body.data.transform(xf)
rig.data.transform(xf)
for b in rig.data.bones:
    b.name = b.name.removeprefix('mixamorig:')
bpy.context.view_layer.update()
print("RIG",len(rig.data.bones),list(body.vertex_groups.keys())[:8])
assert body.vertex_groups.get('Head') and body.vertex_groups.get('RightArm')
bpy.ops.object.select_all(action='DESELECT')
body.select_set(True)
bpy.context.view_layer.objects.active = body
mod = body.modifiers.new('Runtime', 'DECIMATE')
mod.ratio = 96000/len(body.data.polygons)
mod.use_collapse_triangulate = True
bpy.ops.object.modifier_move_to_index(modifier=mod.name, index=0)
bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
# Soft tissue motion is local to this particular mesh, in metres.
body.shape_key_add(name='Basis')
jaw = body.shape_key_add(name='Speech')
lids = body.shape_key_add(name='Lids')
for v in body.data.vertices:
    x,y,z = v.co
    if not (1.44 < z < 1.565 and y < -.045 and abs(x)<.065):
        continue
    front = min(1,(-y-.045)/.028)
    weight = front*exp(-((x+.002)/.032)**2-((z-1.475)/.022)**2)
    jaw.data[v.index].co.z -= .0055*weight
    jaw.data[v.index].co.y += .0019*weight
    seal = front*exp(-((abs(x+.010)-.031)/.017)**2-((z-1.538)/.009)**2)
    lids.data[v.index].co.z -= .003*seal
    lids.data[v.index].co.y += .0007*seal
for img in bpy.data.images:
    if img.type == 'IMAGE' and not img.packed_file:
        img.pack()
for area in bpy.context.screen.areas:
    if area.type == 'VIEW_3D':
        space = area.spaces.active
        space.region_3d.view_distance = 2.65
        space.region_3d.view_location = Vector((0,0,.85))
        space.region_3d.view_rotation = Vector((0,1,0)).to_track_quat('-Z','Y')
        space.region_3d.view_perspective = 'ORTHO'
        space.shading.color_type = 'TEXTURE'
        space.overlay.show_overlays = False
# Conform thin eye surfaces to the scanned eyelids and copy the underlying skin weights.
# UV coordinates are in the local eye plane so Godot can animate the iris and aperture.
from mathutils.geometry import barycentric_transform
verts, faces, coords, weights = [], [], [], []
for side in (-1,1):
    for j in range(17):
        for i in range(41):
            u, v = i/40, j/16
            center = -.040 if side<0 else .0205
            x = center + (u-.5)*.029
            z = (1.535 if side<0 else 1.5385) + (v-.5)*.016 + (u-.5)*(.0004 if side<0 else .004)
            hit,p,normal,index = body.ray_cast(Vector((x,-.20,z)),Vector((0,1,0)))
            assert hit
            f = body.data.polygons[index]
            tri = [body.data.vertices[n] for n in f.vertices]
            bary = barycentric_transform(p,*[n.co for n in tri],Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1)))
            row = {}
            for n,k in zip(tri,bary):
                for g in n.groups:
                    name = body.vertex_groups[g.group].name
                    row[name] = row.get(name,0)+max(0,k)*g.weight
            weights.append(row)
            verts.append((x,p.y-.00115,z))
            coords.append((u,v))
            n = len(verts)-1
            if i and j:
                faces.append((n-42,n-41,n,n-1))
eye_mesh = bpy.data.meshes.new('EyeSurface')
eye_mesh.from_pydata(verts,[],faces)
eye_mesh.update()
eyes = bpy.data.objects.new('Eyes',eye_mesh)
scene.collection.objects.link(eyes)
uv = eye_mesh.uv_layers.new()
for p in eye_mesh.polygons:
    p.use_smooth=True
    for k in p.loop_indices:
        uv.data[k].uv=coords[eye_mesh.loops[k].vertex_index]
for i,row in enumerate(weights):
    for name,weight in row.items():
        group=eyes.vertex_groups.get(name) or eyes.vertex_groups.new(name=name)
        group.add([i],weight,'REPLACE')
eyes.parent=rig
eyes.modifiers.new('Armature','ARMATURE').object=rig
placeholder = bpy.data.materials.new('Eyes_Godot_Overlay')
placeholder.use_nodes = True
placeholder.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.
placeholder.diffuse_color = (0,0,0,0)
eye_mesh.materials.append(placeholder)
eyes.select_set(True)
rig.select_set(True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'Xiaoman_Actor.blend'),compress=True)
print('ACTOR',len(body.data.polygons),len(body.data.vertices))
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/'assets'/'archive'/'Xiaoman_Actor.glb'),
    export_format='GLB', use_selection=True, export_animations=False,
    export_skins=True, export_morph=True, export_morph_normal=False,
    export_image_format='AUTO', export_yup=True, export_tangents=True)
