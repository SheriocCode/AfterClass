"""Reusable geometry for the hand-authored northern school set. All dimensions in metres.
The authoring plane uses Godot x,y(up),z. Conversion to Blender x,-z,y is proper-handed.
Each module has one palette material. The first UV component encodes finish type.
"""
from pathlib import Path
from math import sin,cos,pi,tau
import bpy
from mathutils import Vector as V, Matrix, Euler
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PAINT,WOOD,WALL,METAL,PAPER,LAMP,FABRIC,FOLIAGE,ROAD=range(9)
def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.scene.unit_settings.system='METRIC'
def linear(c):
    return tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1.,)
def palette():
    if 'MemoryPalette' in bpy.data.materials:return bpy.data.materials['MemoryPalette']
    mat=bpy.data.materials.new('MemoryPalette')
    mat.use_nodes=True
    bs=mat.node_tree.nodes.get("Principled BSDF")
    bs.inputs['Roughness'].default_value=.79
    vert=mat.node_tree.nodes.new("ShaderNodeVertexColor")
    vert.layer_name='Paint'
    mat.node_tree.links.new(vert.outputs[0],bs.inputs['Base Color'])
    vert.location=(-440,130)
    return mat
def paint_mesh(mesh,colors,finishes):
    layer=mesh.color_attributes.new(name='Paint',domain='CORNER',type='BYTE_COLOR')
    uv=mesh.uv_layers.new(name='Finish')
    # Blender glTF converts BYTE_COLOR to linear at export. Reuse vertices across flat faces.
    palette_data=[]
    flags=[]
    for face,shade,kind in zip(mesh.polygons,colors,finishes):
        palette_data.extend(shade*face.loop_total)
        flags.extend(((kind+.5)/10,.5)*face.loop_total)
    mesh.color_attributes['Paint'].data.foreach_set('color',palette_data)
    uv.data.foreach_set('uv',flags)
    mesh.materials.clear()
    mesh.materials.append(palette())
    mesh.update()
def rotation(rot):
    return Euler(rot,'XYZ').to_matrix() if isinstance(rot,(tuple,list)) else Matrix.Rotation(rot,3,'Y')
class Part:
    def __init__(self,name):
        self.name=name
        self.v=[];self.f=[];self.shades=[];self.tags=[];self.smooth=[]
        self.transform=Matrix.Identity(4)
    def start(self,loc=(0,0,0),rot=0):
        self.transform=Matrix.Translation(V(loc))@rotation(rot).to_4x4()
        return self
    def add(self,pts,faces,c,tag=PAINT,smooth=False):
        n=len(self.v)
        for p in pts:
            x,y,z=self.transform@V(p)
            self.v.append((x,-z,y))
        self.f.extend(tuple(n+i for i in face) for face in faces)
        self.shades.extend([linear(c) if isinstance(c,str) else c]*len(faces))
        self.tags.extend([tag]*len(faces))
        self.smooth.extend([smooth]*len(faces) if isinstance(smooth,bool) else smooth)
    def box(self,x,y,z,w,h,d,c,tag=PAINT,rot=0):
        r=rotation(rot)
        ctr=V((x,y,z))
        pts=[ctr+r@V((i*w*.5,j*h*.5,k*d*.5)) for k in [-1,1] for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
        self.add(pts,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],c,tag)
    def slab(self,x,y,z,w,h,d,c,tag=PAINT,r=.012,b=.003,rot=0,steps=3):
        # Flat top and bottom, with a real bevel on the perimeter and radiused corners.
        r=min(r,w*.495,d*.495)
        b=min(b,h*.42,r*.8)
        ctr=V((x,y,z))
        m=rotation(rot)
        pts=[]; fs=[]; smooth=[]
        loops=[(-h*.5,b),(-h*.5+b,0),(h*.5-b,0),(h*.5,b)] if b else [(-h*.5,0),(h*.5,0)]
        for height,shrink in loops:
            for k,(sx,sz) in enumerate([(1,-1),(-1,-1),(-1,1),(1,1)]):
                for l in range(steps+1):
                    a=(k+l/steps)*pi*.5
                    pts.append(ctr+m@V((sx*(w*.5-r)+cos(a)*(r-shrink),height,sz*(d*.5-r)-sin(a)*(r-shrink))))
        n=(steps+1)*4
        for layer in range(len(loops)-1):
            for k in range(n):
                i=layer*n+k;j=layer*n+(k+1)%n
                fs.append((i,j,j+n,i+n));smooth.append(False)
        fs.extend([tuple(reversed(range(n))),tuple(range(len(pts)-n,len(pts)))])
        self.add(pts,fs,c,tag,smooth+[False,False])
    def rod(self,a,b,r,c,tag=METAL,sides=8,r2=None):
        a=V(a);b=V(b)
        if (b-a).length<.00001:return
        d=(b-a).normalized()
        i=d.orthogonal().normalized()
        j=d.cross(i)
        pts=[p+(i*cos(tau*k/sides)+j*sin(tau*k/sides))*rad for p,rad in [(a,r),(b,r if r2 is None else r2)] for k in range(sides)]
        n=sides
        self.add(pts,[(t,(t+1)%n,(t+1)%n+n,t+n) for t in range(n)]+[tuple(reversed(range(n))),tuple(range(n,2*n))],c,tag,[True]*n+[False,False])
    def pipe(self,pts,r,c,tag=METAL,n=7,closed=False):
        pts=list(map(V,pts))
        if closed and (pts[-1]-pts[0]).length<.00001:pts.pop()
        m=len(pts); v=[];f=[];side=None
        for i,p in enumerate(pts):
            last=pts[i-1] if i or closed else p
            nxt=pts[(i+1)%m] if closed or i<m-1 else p
            t=(nxt-last).normalized()
            if side is None:side=t.orthogonal().normalized()
            side=(side-t*t.dot(side)).normalized()
            up=t.cross(side)
            rad=r if isinstance(r,(float,int)) else r[i]
            for k in range(n):
                v.append(p+rad*(cos(tau*k/n)*side+sin(tau*k/n)*up))
                if i<m-1 or closed:
                    a=i*n+k;b=i*n+(k+1)%n
                    f.append((a,b,(b+n)%(n*m),(a+n)%(n*m)))
        self.add(v,f,c,tag,True)
    def finish(self,loc=(0,0,0)):
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.v,[],self.f)
        mesh.update()
        mesh.polygons.foreach_set("use_smooth",self.smooth)
        paint_mesh(mesh,self.shades,self.tags)
        obj=bpy.data.objects.new(self.name,mesh)
        obj.location=(loc[0],-loc[2],loc[1])
        bpy.context.scene.collection.objects.link(obj)
        print("CHUNK",self.name,len(self.v),sum(len(f)-2 for f in self.f))
        return obj
def output(name,camera=(2,1.7,4),at=(0,1,0)):
    import inspect
    from output_owner import check_owner
    check_owner(name,inspect.currentframe().f_back.f_globals['__file__'])
    scene=bpy.context.scene
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            ctx=area.spaces.active
            ctx.overlay.show_overlays=False
            ctx.shading.color_type='VERTEX'
            ctx.shading.light='STUDIO'
            ctx.shading.show_cavity=True
            ctx.shading.cavity_type='BOTH'
            view=ctx.region_3d
            a=V((at[0],-at[2],at[1]));p=V((camera[0],-camera[2],camera[1]))
            view.view_location=a
            view.view_distance=(a-p).length
            view.view_rotation=(a-p).to_track_quat('-Z','Y')
            view.view_perspective='PERSP'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/(name+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(ROOT/'assets'/'scenes'/(name+'.glb')),export_format='GLB',export_apply=True,export_yup=True,export_animations=False,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
    print(name,'EXPORTED')
