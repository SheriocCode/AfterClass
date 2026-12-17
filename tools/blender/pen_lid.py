"""The grown-up's pen cap. Keep the scratches and clip from the pocket mesh.
Coordinates are metres. The open rim is at x=0, facing left.
"""
import sys
import bmesh
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from math import cos, sin, tau
from forms import HERE, bpy, clear, output, Part, PAINT, METAL

clear()
with bpy.data.libraries.load(str(HERE/'Pocket06.blend'), link=False) as (src, dst):
    assert 'Pen' in src.meshes
    dst.meshes=['Pen']
mesh=dst.meshes[0]

# The cap and barrel actually overlap inside the pen. Retain entire islands,
# so the shaft cannot leave half a triangle inside the hollow rim.
bm=bmesh.new()
bm.from_mesh(mesh)
outside={v for v in bm.verts if v.co.x < .016}
todo=list(outside)
while todo:
    v=todo.pop()
    for edge in v.link_edges:
        n=edge.other_vert(v)
        if n not in outside:
            outside.add(n)
            todo.append(n)
bmesh.ops.delete(bm, geom=list(outside), context='VERTS')
for v in bm.verts:
    v.co.x-=.017
assert abs(min(v.co.x for v in bm.verts))<1.e-6
assert abs(max(v.co.x for v in bm.verts)-.045)<1.e-6
# The pocket view has a pen in the cap. In close-up its end faces would
# overlap and cover the bore. Retain the cylinder and open the brass ferrule.
ends=[f for f in bm.faces
      if any(all(abs(v.co.x-x)<1.e-6 for v in f.verts) for x in (0.,.003))]
assert len(ends)==3
bmesh.ops.delete(bm, geom=ends, context='FACES_ONLY')
bm.to_mesh(mesh)
bm.free()
mesh.update()
assert mesh.color_attributes.active_color and mesh.uv_layers.active
mesh.name='BluePenCap'
lid=bpy.data.objects.new(mesh.name,mesh)
bpy.context.scene.collection.objects.link(lid)
# Rolled brass edge, inner sleeve and the dark blind end.
inside=Part('Sleeve')
def lip(x,r,t,s,col,mat):
    points=[(u,y*cos(tau*i/16),y*sin(tau*i/16)) for u,y in ((x,r),(t,s)) for i in range(16)]
    faces=[(i,i+16,16+(i+1)%16,(i+1)%16) for i in range(16)]
    inside.add(points,faces,col,mat,abs(x-t)>.0001)
lip(0,.006326,-.00025,.0061,'dac39b',METAL)
lip(-.00025,.0061,-.00025,.00543,'c0a87b',METAL)
lip(-.00025,.00543,.00031,.0052,'836340',METAL)
lip(.00031,.0052,.00146,.00515,'504334',METAL)
lip(.00146,.00515,.0035,.00486,'151b25',PAINT)
lip(.0035,.00486,.014,.00416,'10141a',PAINT)
inside.rod((.01398,0,0),(.0141,0,0),.00422,'07090c',PAINT,16)
inside.finish()
print("PEN_LID",len(mesh.vertices),len(mesh.polygons))
output('PenLid06',(.04,.063,.068),(.022,.0,.0))
