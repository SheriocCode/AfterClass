"""Turn the decoded +X-facing Tripo deck into a 52 cm wide +Z-facing desk prop."""
from pathlib import Path
import bpy,math
from mathutils import Matrix
root=Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(root/'tools/base/Recorder_Decoded.glb'),merge_vertices=True)
body,=[o for o in bpy.context.scene.objects if o.type=='MESH']
body.name='Recorder'
body.data.transform(Matrix.Scale(.52/body.dimensions.y,4) @ Matrix.Rotation(-math.pi/2,4,'Z') @ body.matrix_world)
body.matrix_world=Matrix.Identity(4)
print("RECORDER",len(body.data.polygons))
bpy.ops.export_scene.gltf(filepath=str(root/'assets/props/Recorder.glb'),export_format='GLB',export_animations=False,export_tangents=True)
