"""Convert the exported Mixamo rig to AfterClass coordinates. Run under Blender 4.5."""
from pathlib import Path
from math import atan2, exp
import bpy
from mathutils import Matrix, Vector

folder = Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(folder/'Rig_Decoded.glb'), merge_vertices=True)
scene = bpy.context.scene
rig, = [ob for ob in scene.objects if ob.type=='ARMATURE']
body, = [ob for ob in scene.objects if ob.type=='MESH' and ob.vertex_groups]
body.name = "Father"
rig.name = "FatherRig"
for bone in rig.data.bones:
    bone.name = bone.name.removeprefix('mixamorig:')
bones = rig.data.bones
axis = bones['LeftArm'].head_local-bones['RightArm'].head_local
rotation = -atan2(axis.y,axis.x)
xf = Matrix.Scale(1.76/body.dimensions.z,4) @ Matrix.Rotation(rotation,4,'Z')
body.data.transform(xf)
rig.data.transform(xf)
for name in ['Head','Neck','LeftArm','LeftForeArm','LeftHand','LeftHandMiddle1','LeftUpLeg','LeftLeg','LeftFoot','LeftToeBase']:
    print(name,tuple(round(x,4) for x in bones[name].head_local))
bpy.ops.object.select_all(action='DESELECT')
body.select_set(True)
bpy.context.view_layer.objects.active=body
mod=body.modifiers.new('Runtime','DECIMATE')
mod.ratio=min(1.,82000/len(body.data.polygons))
mod.use_collapse_triangulate=True
bpy.ops.object.modifier_move_to_index(modifier=mod.name,index=0)
bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
body.shape_key_add(name='Basis')
speech=body.shape_key_add(name='Speech')
for v in body.data.vertices:
    x,y,z=v.co
    if abs(x)<.076 and z>1.48 and y<-.04:
        wt=exp(-(x/.037)**2-((z-1.567)/.024)**2)*min(1.,(-y-.04)/.046)
        speech.data[v.index].co.z-=.007*wt
        speech.data[v.index].co.y+=.002*wt
for image in bpy.data.images:
    if image.type=='IMAGE' and not image.packed_file:image.pack()
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        space=area.spaces.active
        space.region_3d.view_location=Vector((0,0,.88))
        space.region_3d.view_rotation=Vector((0,1,0)).to_track_quat('-Z','Y')
        space.region_3d.view_distance=2.75
        space.region_3d.view_perspective='ORTHO'
        space.shading.color_type='TEXTURE'
        space.overlay.show_overlays=False
rig.select_set(True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'Father_Actor.blend'),compress=True)
print("FATHER",len(body.data.polygons),len(bones))
bpy.ops.export_scene.gltf(filepath=str(folder.parents[1]/'assets'/'archive'/'Father_Actor.glb'),
    export_format='GLB',use_selection=True,export_animations=False,export_morph_normal=False,
    export_skins=True,export_morph=True,export_image_format='AUTO',export_yup=True,export_tangents=True)
