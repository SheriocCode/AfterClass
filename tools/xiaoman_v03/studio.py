"""Build the separate lit turn sheet from the real high-resolution surface."""
import bpy
from mathutils import Vector
from math import pi
from pathlib import Path

root = Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(root/'Xiaoman_Master.blend'))
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 16
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 3
scene.cycles.diffuse_bounces = 2
scene.cycles.glossy_bounces = 1
prefs = bpy.context.preferences.addons['cycles'].preferences
for kind in ['OPTIX','CUDA']:
    try:
        prefs.compute_device_type = kind
        prefs.get_devices()
        for device in prefs.devices:
            device.use = device.type == kind
        if any(d.use for d in prefs.devices):
            scene.cycles.device = 'GPU'
            break
    except (TypeError, RuntimeError):
        continue
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGB'
scene.view_settings.view_transform = 'AgX'
scene.world = bpy.data.worlds.new('Softbox')
scene.world.use_nodes = True
scene.world.node_tree.nodes['Background'].inputs[0].default_value = (.54,.53,.55,1)
body = bpy.data.objects['Xiaoman']
mat = body.data.materials[0]
nodes, links = mat.node_tree.nodes, mat.node_tree.links
shader = next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
shader.inputs['Specular IOR Level'].default_value = .27
shader.inputs['Sheen Weight'].default_value = .045
for name, amount in [('Roughness',.62),('Metallic',0)]:
    socket = shader.inputs[name]
    if socket.is_linked:
        source = socket.links[0].from_socket
        op = nodes.new('ShaderNodeMath')
        op.operation = 'MULTIPLY_ADD'
        op.location = (shader.location.x-210, shader.location.y-(550 if name=='Metallic' else 750))
        links.new(source, op.inputs[0])
        op.inputs[1].default_value = .32 if name=='Roughness' else .06
        op.inputs[2].default_value = amount
        links.new(op.outputs[0], socket)
for node in nodes:
    if node.type=='NORMAL_MAP':
        node.inputs['Strength'].default_value=.52
# Bring the three views to the same scale, keeping a single linked mesh.
body.location.x = -.695
for name, x, a in [('Profile',0,-pi/2), ('Back',.695,pi)]:
    ob = body.copy()
    scene.collection.objects.link(ob)
    ob.name = name
    ob.rotation_mode = 'XYZ'
    ob.location.x, ob.rotation_euler.z = x,a

def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z','Y').to_euler()

def light(name, at, size, power, tint):
    data = bpy.data.lights.new(name, 'AREA')
    data.shape = 'DISK'
    data.size = size
    data.energy = power
    data.color = tint
    ob = bpy.data.objects.new(name, data)
    scene.collection.objects.link(ob)
    ob.location = at
    aim(ob, (0,0,1.1))

light('Window', (-2,-2.8,3.6), 3.0, 190, (1,.925,.837))
light('Bounce', (2.5,-1,1.8), 2.8, 60, (.79,.88,1))
light('Hair light', (.8,1.45,3.3), 2.2, 105, (.93,.95,1))
# Curved background and contact shadows
path = [(-8,0),(.45,0),(.75,.035),(1,.15),(1.22,.38),(1.35,.65),(1.4,1),(1.4,8)]
mesh = bpy.data.meshes.new('Sweep')
mesh.from_pydata([(x,y,z) for y,z in path for x in [-10,10]], [],
                 [(i,i+1,i+3,i+2) for i in range(0,len(path)*2-2,2)])
for p in mesh.polygons:
    p.use_smooth = True
floor = bpy.data.objects.new('Warm gray', mesh)
scene.collection.objects.link(floor)
bg = bpy.data.materials.new('Warm gray')
bg.use_nodes = True
bs = bg.node_tree.nodes['Principled BSDF']
bs.inputs['Base Color'].default_value = (.177,.148,.13,1)
bs.inputs['Roughness'].default_value = 1
mesh.materials.append(bg)
cam = bpy.data.objects.new('Turn sheet', bpy.data.cameras.new('Ortho'))
scene.collection.objects.link(cam)
scene.camera = cam
cam.data.type = 'ORTHO'
cam.data.ortho_scale = 2.46
cam.location = (0,-6,1.34)
aim(cam, (0,0,.855))
scene.render.resolution_x, scene.render.resolution_y = 1968,1476
scene.render.filepath = str(root/'studio.png')
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Xiaoman_Studio.blend'),compress=True)
bpy.ops.render.render(write_still=True)
cam.data.ortho_scale = .585
cam.location = (-.695,-4,1.235)
aim(cam, (-.695,0,1.466))
scene.render.resolution_x, scene.render.resolution_y = 1220,1100
scene.render.filepath = str(root/'detail.png')
bpy.ops.render.render(write_still=True)
