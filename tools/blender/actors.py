"""Produce a play mesh from the untouched 0.3 authored rigs. Blender 4.5, no add-ons."""
from pathlib import Path
import bpy
from math import exp
from mathutils import Vector
import numpy as np
here=Path(__file__).resolve().parent
root=here.parents[1]
def report(body):
    pts=[v.co for v in body.data.vertices]
    return [len(body.data.polygons),len(pts), sum(1 for x,y,z in pts if z>1.435 and y<-.039 and abs(x)<.09)]
def face_shape(v):
    # Bring the blocky mandible into the plane of the cheek. Y is negative at the nose.
    x,y,z=v.co
    def g(a):return exp(-a*a)
    fade=exp(-((z-1.623)/.159)**4)
    centre=x*(1.-.085*fade)
    high=z+.005*g((z-1.691)/.097)-.0023*g((z-1.651)/.011)*g((y+.087)/.043)
    front=min(1.,max(0.,(-y-.028)/.043))
    outward=min(1.,max(0.,(abs(centre)-.02)/.052))
    # The brow ridge is high on the inside and is painted on the mesh.
    d=min(1.,max(0.,(abs(centre+.004)-.037)/.023))
    brow=high-(1.6317-.008*d*d)
    mask=front*min(1.,max(0.,(.076-abs(centre))/.017))
    inner=g((abs(centre+.004)-.019)/.019)
    low=g((high-1.526)/.035)
    v.co.x=centre*(1.-.155*low*outward-.051*mask*g((high-1.607)/.045))
    v.co.z=high-(.568*brow+.0047*inner)*g(brow/.014)*mask+.005*low*outward
    # Taper the chin in profile and lift the mass below the mouth without moving the
    # neck seam or collapsing the eyelids. Work in rest-space on *each* morph target.
    jaw=g((high-1.48)/.049)*outward*front
    v.co.x*=1.-.216*jaw-.055*fade*g((high-1.597)/.12)
    v.co.z+=(.0135+.008*jaw)*g((high-1.479)/.068)*front
    v.co.z-=.0041*g((high-1.634)/.016)*mask
    v.co.y=y-.006*g((z-1.598)/.026)*g((y+.1)/.03)*g(x/.023)
    v.co.y+=mask*(.0038*g(brow/.0085)+.004*low*outward)
    v.co.y+=.006*outward*front*g((high-1.541)/.034)
    v.co.y-=.0011*g((high-1.548)/.011)*front*g(x/.028)
    v.co.y+=.009*jaw
    # Break up the straight sides at the base of the chin, soften the projection
    # of the brow, keep the ear / temple silhouette attached to the head.
    xf=abs(v.co.x+.003)
    front2=min(1.,max(0.,(-y+.015)/.078))
    z1=v.co.z
    delta=g((z1-1.492)/.034)*min(1.,xf/.062)
    v.co.x*=1.-.148*delta*front2+.036*g((z1-1.548)/.021)*outward*front2
    v.co.y+=.0043*g((z1-1.491)/.038)*front2
    v.co.z+=.0077*g((z1-1.485)/.046)*front2
    v.co.z+=.0017*(1.-inner)*g((z1-1.624)/.012)*front
    v.co.y+=.0019*g((z1-1.624)/.010)*front
def close_splits(body):
    # A few zero-length edges in the retargeted input leave pinholes when posed.
    # Resolve only coincident boundary pairs. Copy the UVs from the nearest
    # adjoining face onto the tiny closing triangles.
    import bmesh
    bm=bmesh.new()
    bm.from_mesh(body.data)
    def report():
        return (sum(v.is_boundary for v in bm.verts),sum(not e.is_manifold for e in bm.edges),sum(not v.is_manifold for v in bm.verts))
    print("Input boundary verts / bad edges / bad verts",report())
    edge_verts=[v for v in bm.verts if v.is_boundary]
    if edge_verts:
        bmesh.ops.remove_doubles(bm,verts=edge_verts,dist=.00004)
    dangling=[e for e in bm.edges if e.is_boundary]
    if dangling:
        fs=bmesh.ops.holes_fill(bm,edges=dangling,sides=6)['faces']
        for face in fs: face.smooth=True
        if fs:bmesh.ops.triangulate(bm,faces=fs)
    # Narrow four-edge slivers on the back fold around a diagonal that
    # already has two faces. Triangulate the boundary directly and use
    # the neighbouring loops for orientation, material and UV coordinates.
    rim=[e for e in bm.edges if e.is_boundary]
    if rim:
        assert len(rim)<=16
        new=bmesh.ops.triangle_fill(bm,edges=rim,use_beauty=True,use_dissolve=False)
        patches=[f for f in new['geom'] if isinstance(f,bmesh.types.BMFace)]
        if patches:
            for face in patches:face.smooth=True
            bmesh.ops.face_attribute_fill(bm,faces=patches,use_normals=True,use_data=True)
    # Where two closed surfaces share just one vertex, give each fan its own vertex.
    # Existing skin weights, UVs and point morph offsets stay attached to their fan.
    for v in list(bm.verts):
        if not v.is_valid or v.is_manifold or v.is_boundary: continue
        faces=set(v.link_faces)
        comp=[]
        while faces:
            todo=[faces.pop()]
            fan=set(todo)
            while todo:
                here=todo.pop()
                for e in here.edges:
                    if v not in e.verts:continue
                    for other in e.link_faces:
                        if other in faces:
                            fan.add(other)
                            faces.remove(other)
                            todo.append(other)
            comp.append(fan)
        if len(comp)>1:
            centre=v.co.copy()
            bmesh.utils.vert_separate(v,list(v.link_edges))
            nearby=[u for u in bm.verts if (u.co-centre).length<.000002]
            for fan in comp:
                merge=[u for u in nearby if u.is_valid and set(u.link_faces)&fan]
                if len(merge)>1:bmesh.ops.remove_doubles(bm,verts=merge,dist=.000002)
    print("Closed boundary verts / bad edges / bad verts",report())
    bm.normal_update()
    bm.to_mesh(body.data)
    bm.free()
    body.data.update()

def cheeks(body,girlish):
    # Millimetres of motion at the mouth corners, not a scale of the whole head.
    # These can be blended with Speech and Lids without changing the rest pose.
    worry=body.shape_key_add(name="Worry")
    smile=body.shape_key_add(name="Warmth")
    speak=body.data.shape_keys.key_blocks['Speech']
    x0,z0=(-.0058,1.4872) if girlish else (-.003,1.5274)
    edge=.0219 if girlish else .0288
    front_y=.047 if girlish else .086
    eye_z=1.536 if girlish else 1.5997
    for v in body.data.vertices:
        x,y,z=v.co
        if z<z0-.047 or z>eye_z+.058 or abs(x)>.076:continue
        f=min(1,max(0,(-y-front_y)/.016))
        if f==0:continue
        def oval(u,a,h,w):
            return exp(-((abs(x-x0)-u)/a)**2-((z-h)/w)**2)*f
        width=abs(x-x0)
        side=1 if x>x0 else -1
        m=oval(edge,.014,z0+.001,.014)
        cheek=oval(edge+.018,.019,eye_z-.022,.013)
        brow=oval(.024,.013,eye_z+.025,.011)
        centre=oval(.002,.017,z0+.0005,.007)
        if girlish:
            speak.data[v.index].co.z+=.0012*centre
        else:
            # The former shape was centred at the original nose base.
            lip=oval(.002,.026,z0-.014,.017)
            speak.data[v.index].co=v.co+Vector((0,.0016*lip,-.00488*lip+.0017*centre))
        worry.data[v.index].co.z+=(-.0063 if girlish else -.0043)*m+.0028*brow-.0016*cheek+.0007*centre
        worry.data[v.index].co.x-=side*(.0023*m+.0013*brow)
        worry.data[v.index].co.y+=.0015*m-.0017*centre
        smile.data[v.index].co.z+=(.00357 if girlish else .00577)*m+.0024*cheek-.0013*brow
        smile.data[v.index].co.x+=side*.00156*m
        smile.data[v.index].co.y+=.0017*m-.0015*cheek
    print('Expression loops',sum((w.co-v.co).length>.0004 for v,w in zip(body.data.vertices,worry.data)))

def expression_mask(body,girlish):
    # Keep the painted texture intact. Secondary UVs describe face-space in metres
    # and are used for the restrained colour response of cheeks, eyes and mouth.
    m=body.data
    base=m.uv_layers.active_index
    layer=m.uv_layers.new(name="Portrait")
    coord=np.empty((len(m.vertices),2),dtype=np.float32)
    lids=None if girlish else body.shape_key_add(name="Lids")
    weight=0
    for v in m.vertices:
        x,y,z=v.co
        if not girlish and y<-.074 and abs(x)<.078 and 1.572<z<1.626:
            dx=(x-(-.0373 if x<0 else .0296))/.0166
            dz=z-1.5999
            w=exp(-.616*dx**4-.277*(dz/.008)**4)
            lids.data[v.index].co.z-=.97*dz*w
            lids.data[v.index].co.y-=.00085*w
            if w>.37:weight+=1
        front= min(1.,max(0.,(-y-.02)/.021))
        coord[v.index]=(.5+x*3.,.5+((z-(1.536 if girlish else 1.5997))*3.)*front+2.*(1.-front)) if z>1.312 else (.5,-1.)
    idx=np.empty(len(m.loops),dtype=np.int32)
    m.loops.foreach_get('vertex_index',idx)
    layer.data.foreach_set('uv',coord[idx].ravel())
    m.uv_layers.active_index=base
    m.uv_layers[base].active_render=True
    print("Portrait UV",len(m.uv_layers),"Eyelid vertices",weight)

def build(name,goal,limit):
    girlish=name=='Xiaoman'
    bpy.ops.wm.open_mainfile(filepath=str(root/'tools'/(name.lower()+'_v03')/(name+'_Actor.blend')),load_ui=False)
    bpy.context.preferences.filepaths.save_version=0
    scene=bpy.context.scene
    body=bpy.data.objects[name]
    rig=bpy.data.objects[name+'Rig']
    print(name,'initial',report(body))
    # Narrow the father's exaggerated square jaw and angle the brows very slightly as a rest edit.
    if not girlish:
        for k in body.data.shape_keys.key_blocks:
            for v in k.data:
                face_shape(v)
        for v,k in zip(body.data.vertices,body.data.shape_keys.key_blocks[0].data):v.co=k.co
    for key in ['Head','LeftShoulder','LeftHand','LeftHandMiddle1','RightArm','RightForeArm','LeftUpLeg','LeftLeg','LeftFoot']:
        print(key,tuple(round(k,4) for k in rig.data.bones[key].head_local))
    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True)
    bpy.context.view_layer.objects.active=body
    # Transfer the existing expressions through topology changes.
    shape_names=[]
    for shape in list(body.data.shape_keys.key_blocks)[1:]:
        a=body.data.attributes.new(name='delta'+shape.name,type='FLOAT_VECTOR',domain='POINT')
        shape_names.append(shape.name)
        for p,v,b in zip(shape.data,body.data.vertices,a.data): b.vector=p.co-v.co
    body.shape_key_clear()
    close_splits(body)
    for layer in list(body.data.attributes):
        if layer.name not in ['deltaSpeech','deltaLids']: continue
        print(layer.name,len(layer.data))
    # No collapses on expression loops. Milder reduction in articulation regions.
    decim=body.vertex_groups.new(name="Simplify")
    groups=[[] for i in range(4)]
    # A collapse across an atlas seam breaks the painted white stripe, cuffs and zipper.
    m=body.data
    idx=np.empty(len(m.loops),dtype=np.int32)
    uv=np.empty((len(idx),2),dtype=np.float32)
    m.loops.foreach_get('vertex_index',idx)
    m.uv_layers.active.data.foreach_get('uv',uv.ravel())
    coords=np.zeros((len(m.vertices),2))
    coords[idx]=uv
    seam=set(idx[np.linalg.norm(coords[idx]-uv,axis=1)>.00025])
    print('Protected atlas seams',len(seam))
    for v in body.data.vertices:
        x,y,z=v.co
        if v.index in seam or (z>limit and y<-.017 and abs(x)<.10): level=0
        elif girlish and 1.087<z<1.453 and y<-.018 and abs(x)<.194: level=0
        elif not girlish and abs(x)<.05 and .78<z<1.52 and y<-.018: level=0
        elif (not girlish and abs(x)>.483) or (girlish and abs(x)>.223 and z<1.12): level=0
        elif z>limit or (abs(x)>.24 and z<1.01) or .394<z<.52: level=1
        elif abs(x)>.238 or .717<z<.924: level=2
        else: level=3
        groups[level].append(v.index)
    for i,weight in enumerate([0.,.35,.76,1.]): decim.add(groups[i],weight,'REPLACE')
    mod=body.modifiers.new('Silhouette','DECIMATE')
    mod.ratio=goal/len(body.data.polygons)
    mod.vertex_group=decim.name
    mod.vertex_group_factor=2.0
    mod.use_collapse_triangulate=True
    bpy.ops.object.modifier_move_to_index(modifier=mod.name,index=0)
    bpy.ops.object.modifier_apply(modifier=mod.name)
    if "Simplify" in body.vertex_groups: body.vertex_groups.remove(body.vertex_groups["Simplify"])
    close_splits(body)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
    bpy.ops.object.vertex_group_normalize_all(lock_active=False)
    print(name,'optimized',report(body))
    body.shape_key_add(name='Basis')
    for label in shape_names:
        k=body.shape_key_add(name=label)
        attr=body.data.attributes['delta'+label]
        assert len(attr.data)==len(body.data.vertices)
        print('Peak motion',label,max(v.vector.length for v in attr.data))
        for v,p,a in zip(k.data,body.data.vertices,attr.data): v.co=p.co+a.vector
        body.data.attributes.remove(attr)
    expression_mask(body,girlish)
    cheeks(body,girlish)
    if girlish:
        eyes=bpy.data.objects['Eyes']
        eyes.select_set(True)
    # Store the surface character in vertex color. R head and hands, G temple,
    # B lower face. Response is evaluated at runtime under the actual lights.
    col=body.data.color_attributes.new(name='Zones',domain='POINT',type='FLOAT_COLOR')
    def ramp(a,b,x):return max(0,min(1,(x-a)/(b-a)))
    for v in body.data.vertices:
        x,y,z=v.co
        head=ramp(limit-.072,limit+.002,z) if girlish else ramp(1.373,1.409,z)
        hand=ramp(.225,.284,abs(x))*ramp(1.018,.94,z) if girlish else ramp(.51,.59,abs(x))
        temples=0 if girlish else ramp(1.607,1.674,z)*ramp(1.754,1.667,z)*ramp(.046,.084,abs(x))
        lower=0 if girlish else exp(-((z-1.511)/.029)**2)*ramp(-.039,-.076,y)
        col.data[v.index].color=(max(head,hand),temples,lower,1)
    mat=body.data.materials[0]
    bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    for key in ['Roughness','Metallic']:
        sock=bs.inputs[key]
        for link in list(sock.links): mat.node_tree.links.remove(link)
    bs.inputs['Roughness'].default_value=.83
    bs.inputs['Metallic'].default_value=0
    for n in list(mat.node_tree.nodes):
        if n.type=='TEX_IMAGE':
            im=n.image
            print('Map',im.name,list(im.size))
            if 'normal' in im.name.lower() and im.size[0]>1024:
                im.scale(1024,1024)
                im.pack()
            if 'basecolor' in im.name.lower() and im.size[0]>2048:
                im.scale(2048,2048)
                im.pack()
    rig.select_set(True)
    bpy.ops.wm.save_as_mainfile(filepath=str(here/(name+'06.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(root/'assets'/'actors'/(name+'06.glb')),export_format='GLB',use_selection=True,
        export_yup=True,export_animations=False,export_morph=True,export_morph_normal=False,export_skins=True,
        export_image_format='AUTO',export_tangents=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
for char,goal,limit in [('Xiaoman',55500,1.427),('Father',38500,1.49)]:
    build(char,goal,limit)
print("ACTORS_06_OK")
