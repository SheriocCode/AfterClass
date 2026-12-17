"""Rebuild close props and optimize the original EastGate without changing its placement."""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'tools'/'base'/'EastGate.blend'),load_ui=False)
rng=Random(122)
def finish(name,col):
    if col=='ffeac0':return LAMP
    if col in ('435351','242f33','256359','181c20','9a9e97') or name in ['Bicycle','Cables']:return METAL
    if col in ('f8e8c7','d8c59a') or name in ['Ticket','Closure']:return PAPER
    if name=='Road' and col in ('565854','999081','978f81','9e9687','948d80','b1a892'):return ROAD
    if name in ['LastDesk','PhotoDay'] or col in ('805133','935731','674a37'):return WOOD
    if name in ['Ruins','Road','TeachingBlock']:return WALL
    return PAINT
for obj in list(bpy.context.scene.objects):
    if obj.type!='MESH': continue
    name=obj.name
    m=obj.data
    if name=='Ruins':
        # The same family flats and poplars outside both windows are now
        # instanced at runtime. Remove the old flat row of painted windows.
        import bmesh
        bm=bmesh.new()
        bm.from_mesh(m)
        panel=[v for v in bm.verts if (obj.matrix_world@v.co).x < 42]
        assert panel and all((obj.matrix_world@v.co).x < 41 for v in panel)
        bmesh.ops.delete(bm,geom=panel,context='VERTS')
        bm.to_mesh(m)
        bm.free()
        m.update()
    if name=='TeachingBlock':
        # The old backing plate had a second school with its rear wall
        # across the street. Only delete whole disconnected components.
        import bmesh
        bm=bmesh.new()
        bm.from_mesh(m)
        islands=set(bm.verts)
        cut=[]
        while islands:
            first=islands.pop()
            nodes=[first]
            for v in nodes:
                for edge in v.link_edges:
                    other=edge.other_vert(v)
                    if other in islands:
                        nodes.append(other)
                        islands.remove(other)
            if all((obj.matrix_world@v.co).y < -10.74 for v in nodes):
                cut.extend(nodes)
        assert 0 < len(cut) < len(bm.verts)*.6
        bmesh.ops.delete(bm,geom=cut,context='VERTS')
        print('REMOVED BACKING',len(cut))
        bm.to_mesh(m)
        bm.free()
        m.update()
    if name in ('Cart','PhotoDay','LastDesk','Bicycle'):
        bpy.data.objects.remove(obj,do_unlink=True)
        continue
    if name=='JuneLeaves':
        # A crease along the diagonal, two triangles per leaf. Tilt towards the street.
        q=Part('JuneLeaves')
        for i in range(0,len(m.polygons),4):
            k=i//4*5
            vert=[m.vertices[j+k].co.copy() for j in range(5)]
            if i%20==0 and vert[4].y>7: continue
            a,b,c,d,e=vert
            q.add([(p.x,p.z,-p.y) for p in (a,b+V((0,0,.035)),c,d+V((0,0,.035)))],[(0,1,2),(0,2,3)],
                tuple(m.materials[m.polygons[i].material_index].diffuse_color),FOLIAGE)
        bpy.data.objects.remove(obj,do_unlink=True)
        q.finish()
        continue
    for mod in list(obj.modifiers):
        if name in ('Ticket','BusShelter'):
            mod.segments=1
        else: obj.modifiers.remove(mod)
    colors=[tuple(mat.diffuse_color) for mat in m.materials]
    tags=[finish(name,mat.name.split('_')[-1]) for mat in m.materials]
    paint_mesh(m,[colors[p.material_index] for p in m.polygons],[tags[p.material_index] for p in m.polygons])
import east_detail
east_detail.graduate()
east_detail.final_desk()
east_detail.regulator()
import bicycles
bike=Part('Bicycle').start((-.398,0,-1.53),-pi/2)
bicycles.complete(bike,True)
bike.finish()
# The cart. Sloping canvas, notched scallops with seams, folded metal, caster forks, actual griddle.
q=Part("Cart")
iron='282e31'; steel='525d55'; chrome='a4a49a'; red='ab3c2e'; paper='f3dcac'
q.slab(3,.667,-1.61,1.63,.728,.84,red,METAL,.04,.014)
q.slab(3,.666,-1.182,1.49,.023,.516,paper,PAINT,.032,.006,(pi/2,0,0))
for y in [.353,.987]:
    q.slab(3,y,-1.61,1.65,.034,.86,steel,METAL,.042,.004)
for y in [.45,.88]:q.box(3,y,-1.168,1.386,.008,.002,'bc6640')
for x in [2.302,3.698]:
    for y in [.465,.865]:q.rod((x,y,-1.172),(x,y,-1.164),.008,'685542')
q.slab(3,1.046,-1.61,1.83,.08,1.,chrome,METAL,.042,.008)
q.slab(3,1.054,-1.61,1.833,.008,1.003,'696761',METAL,.04,.0)
for i in [-1,1]:
    x=3+i*.656
    for z in [-1.97,-1.256]:
        q.rod((x,.97,z),(x,2.191,z),.019,steel)
        for y in [1.112,1.971,2.134]:
            q.rod((x,y-.021,z),(x,y+.021,z),.025,chrome)
        for rad,r,c in [(.145,.031,'252627'),(.114,.012,chrome)]:
            q.pipe([(x+rad*cos(j*tau/20),.183+rad*sin(j*tau/20),z) for j in range(20)],r,c,METAL,7,True)
        q.rod((x,.183,z-.048),(x,.183,z+.048),.026,chrome)
        for j in range(4):
            a=j*pi/4
            q.rod((x+.113*cos(a),.183+.113*sin(a),z),(x-.113*cos(a),.183-.113*sin(a),z),.004,steel,sides=4)
        for s in [-1,1]:
            q.box(x,.245,z+.034*s,.048,.145,.012,steel,METAL)
    q.pipe([(x-.081*i,.924,-1.286),(x+.235*i,.92,-1.286),(x+.277*i,.92,-1.338),
        (x+.277*i,.92,-1.913),(x+.23*i,.92,-1.955),(x-.082*i,.92,-1.955)],.017,chrome)
    for v in [-.32,.32]: q.rod((x,2.098,-1.615+v),(x,2.3,-1.61),.016,steel)
q.rod((2,2.295,-1.61),(4,2.295,-1.61),.023,steel)
for j in range(17):
    x=2.04+j*.12
    c=red if j%2 else paper
    for s in [-1,1]:q.box(x,2.245,-1.61+s*.375,.1202,.031,.767,c,FABRIC,(s*.185,0,0))
    # Extend the awning into a soft wave over the stove.
    pts=[(x-.06,2.189,-.867),(x+.06,2.189,-.867)]
    pts+=[(x+.06*cos(t*pi/8),2.089-.059*sin(t*pi/8),-.852-.006*cos(t*pi/4)) for t in range(9)]
    q.add(pts,[tuple(reversed(range(11)))],c,FABRIC)
    q.pipe(pts[2:],.0036,'d7b482',FABRIC,4)
    if j%2==0:q.box(x,2.112,-2.363,.121,.16,.023,c,FABRIC)
q.slab(3,1.827,-1.407,1.138,.042,.301,'8b2923',METAL,.03,.006,(pi/2,0,0))
for x in [2.53,3.47]:
    q.rod((x,1.958,-1.4),(x,2.268,-1.4),.006,iron)
    q.rod((x,1.951,-1.39),(x,1.951,-1.373),.011,chrome)
for y in [1.702,1.95]:q.box(3,y,-1.381,.949,.008,.006,'eac08c')
q.rod((2.59,1.65,-1.405),(3.41,1.65,-1.405),.016,'fff2c2',LAMP)
q.slab(2.91,1.115,-1.512,.834,.057,.608,iron,METAL,.021,.005)
for x in [2.506,3.314]:q.box(x,1.158,-1.509,.014,.043,.597,steel,METAL)
for x in [2.817,3.087]:
    q.slab(x,1.15,-1.455,.197,.014,.238,'bd6b27',PAINT,.027,.002,.078)
    q.slab(x,1.158,-1.46,.185,.006,.205,'de9d51',PAINT,.025,.001,-.13)
    for i in range(33):
        q.box(x+rng.uniform(-.073,.073),1.163,rng.uniform(-1.552,-1.367),.021,.006,.009,rng.choice(['bb4a26','597539','f0d093','b43318']),PAINT,rng.uniform(0,3))
for j,c in enumerate([red,'c89331','e9dab2']):
    x=3.456+j*.129
    z=-1.452-j*.047
    for y,h,r,r2,color in [(1.096,.219,.054,.054,c),(1.315,.038,.054,.031,c),(1.353,.029,.034,.034,'863526'),(1.382,.055,.014,.005,'a4422c'),(1.16,.083,.056,.056,paper)]:
        q.rod((x,y,z),(x,y+h,z),r,color,PAINT,12,r2)
for i in range(10):
    q.rod((2.349,1.093+i*.011,-1.382),(2.349,1.114+i*.011,-1.382),.081,paper,PAPER,14,.105)
q.rod((2.349,1.207,-1.382),(2.349,1.218,-1.382),.098,'ead8b2',PAPER,14,.098)
q.rod((2.335,1.093,-1.69),(2.335,1.28,-1.69),.067,'9b3e23',METAL,14)
for j in range(18):
    a=j*2.4
    q.rod((2.335,1.13,-1.69),(2.335+.076*cos(a),1.395+rng.uniform(-.047,.015),-1.69+.074*sin(a)),.004,paper,WOOD,5)
q.slab(2.607,1.155,-1.61,.119,.008,.195,chrome,METAL,.011,.001,-.211)
q.rod((2.629,1.154,-1.704),(2.664,1.219,-1.837),.011,steel)
q.rod((2.664,1.219,-1.837),(2.71,1.29,-1.999),.023,'8a5233',WOOD)
q.finish()
output("EastGate06",(4,1.68,3.32),(2.51,1.32,-1.5))
