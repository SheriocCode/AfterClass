"""Blender 4.5. East Gate, 2014 / 2026. Co-ordinates in metres, +Y up before export."""
import bpy, math, random, pathlib
from math import sin, cos, pi, tau
from mathutils import Vector as V
root=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(615)
pick=rng.choice
u=rng.uniform
groups={}
mats={}
def begin(name,bevel=0):
    global data
    data=groups.setdefault(name, [[],[],[],bevel])
def face(pts,faces,c):
    v,f,ids,_=data
    n=len(v)
    v.extend((x,-z,y) for x,y,z in pts)
    f.extend(tuple(i+n for i in ring) for ring in faces)
    ids.extend([c]*len(faces))
def box(x,y,z,w,h,d,c,a=0,tilt=0):
    pts=[]
    for k in [-1,1]:
        for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            dx=i*w*.5*cos(tilt)-j*h*.5*sin(tilt)
            pts.append((x+dx*cos(a)+k*d*.5*sin(a), y+j*h*.5*cos(tilt)+i*w*.5*sin(tilt),z+k*d*.5*cos(a)-dx*sin(a)))
    face(pts,[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,(i+1)%4+4,i+4) for i in range(4)],c)
def rod(a,b,r,c,N=8,r2=None):
    a,b=V(a),V(b)
    d=(b-a).normalized()
    i=d.orthogonal().normalized()
    j=d.cross(i)
    face([p+(cos(t*tau/N)*i+sin(t*tau/N)*j)*w for p,w in [(a,r),(b,r if r2 is None else r2)] for t in range(N)], [tuple(reversed(range(N))),tuple(range(N,2*N))]+[(t,(t+1)%N,N+(t+1)%N,N+t) for t in range(N)],c)
def path(points,r,c):
    for a,b in zip(points,points[1:]): rod(a,b,r,c)
def wheel(x,y,z,r,t,c,start=0,end=tau):
    path([(x+r*cos(start+(end-start)*j/40),y+r*sin(start+(end-start)*j/40),z) for j in range(41)],t,c)
steel='435351'; iron='242f33'; ivory='e4d9b7'; rust='8c4d36'; red='9b3426'; green='256359'; black='181c20'; chrome='9a9e97'; paper='f8e8c7'
begin("Road")
box(0,-.16,0,64,.26,54,'565854')
for i in range(-16,17):
    for j in range(6):
        box(i*1.2,-.064,-4.55+j*1.2,1.194,.128,1.193,pick(['999081','978f81','9e9687','948d80']))
    box(i*1.2,-.057,2.22,1.19,.14,.31,'b1a892')
    if i%3==0:box(i*1.2,-.026,5.4,1.81,.005,.086,'cfbe86')
for j in range(9):box(3.68,-.025,2.88+j*.9,3,.006,.4,'bfbca9')
for j in range(190):
    box(u(-10,10),.009,u(-4,2.2),u(.037,.115),.005,u(.024,.046),pick(['b17f37','967141','ad8f4c','604c35']),u(0,pi))
for i in range(-7,8):
    x=i*2.1
    if 1<x<7:continue
    box(x,1.18,-5.12,2.1,2.36,.34,'a09885')
    box(x,2.4,-5.12,2.12,.112,.5,'6d726d')
    box(x,.42,-4.93,2.1,.83,.055,'737774')
    box(x-1,1.24,-5,.21,2.52,.53,'a99480')
for x in [1.26,7.14]:
    box(x,1.86,-4.96,.9,3.72,.96,'934f36')
    for i in range(31):
        box(x,i*.117+.066,-4.96,.91,.01,.98,'ba8868')
        box(x+(-.18 if i%2 else .12),i*.117+.12,-4.467,.01,.1,.009,'ba8868')
    for y,w in [(3.57,1.14),(3.74,1.02),(.23,1.01)]:box(x,y,-4.96,w,.23,w,'a79c84')
    box(x,4,-4.96,.46,.36,.46,'ffeac0')
    box(x,4.21,-4.96,.65,.067,.65,steel)
    box(x,1.98,-4.426,.51,2.71,.07,ivory)
for i in range(41):
    x=1.74+i*.123
    box(x,1.12,-4.9,.034,2.19,.045,steel)
    rod((x,2.19,-4.9),(x,2.35,-4.9),.051,steel,5,.002)
for y in [.27,1.79,2.1]:box(4.2,y,-4.9,5,.076,.08,steel)
begin('TeachingBlock')
def school(cx,z,floors,cols):
    box(cx,floors*1.7,z-3,cols*3,3.4*floors,6,'c3b99e')
    for i in range(floors):
        y=i*3.4
        box(cx,y+1.15,z+.024,3*cols,1.12,.11,'8d4a37')
        for j in range(cols):
            x=cx+3*j-1.5*cols+1.5
            box(x,y+1.87,z+.085,2.5,2.04,.12,pick(['465157','424b4a','535b56','2e403e']))
            for k in range(5):box(x-1.25+.625*k,y+1.87,z+.17,.05,2.12,.07,'c7c4b6')
            for v in [.83,2.32,2.91]:box(x,y+v,z+.181,2.58,.059,.08,'c0bfb1')
            box(x-1.5,y+1.66,z+.08,.34,3.42,.37,'ae9d83')
        box(cx,y+3.26,z+.18,cols*3+.35,.21,.68,'ddd5bc')
    box(cx,3.4*floors+.4,z,cols*3+.44,.81,.64,'ae9b87')
    box(cx,3.4*floors+.84,z,cols*3+.64,.12,.86,'d6cdb4')
school(0,-15,4,12)
school(13,-28,8,6)
school(-16,-26,7,6)
for x in [-16,17]:
    box(x,6,1,5,12,29,'8c847a')
    for i in range(5):box(x,i*2.83,1,5.7,.25,29,'a09786')
school(0,17,5,13)
begin('Cables')
for x in [-11,-.62,10.9]:
    rod((x,0,-3.8),(x,9.7,-3.8),.166,'777466',12,.093)
    for y in [7.3,8.88,9.35]:
        box(x,y,-3.8,.095,.085,2.33,steel)
        for k in [-.95,-.58,.58,.95]: rod((x,y,-3.8+k),(x,y+.17,-3.8+k),.058,ivory)
    for y in [1.27,1.42,1.57]:rod((x,y,-3.8),(x,y+.08,-3.8),.17,'b39246')
    path([(x,5.6,-3.8),(x,6.46,-3.04),(x,6.74,-1.91),(x,6.74,-1.25)],.04,steel)
    box(x,6.66,-1.42,.39,.15,.88,steel)
    box(x,6.57,-1.42,.31,.065,.73,'ffeac0')
for a,b in zip([-23,-11,-.62,10.9],[-11,-.62,10.9,22]):
    for i in range(8):
        sag=u(.5,1.58)
        path([(a+(b-a)*t/16,7.42+(i%3)*.77-sag*sin(pi*t/16),-4.78+.282*i) for t in range(17)],.016,iron)
begin('PlaneTrees')
def branch(p,vec,r,n):
    q=p+vec
    rod(p,q,r,pick(['55493d','584b3c','514338']),7,r*.64)
    if n:
        for i in [-1,1]:
            branch(q,vec*.51+V((i*u(.18,.45),u(.01,.29),u(-.4,.4)))*n*.54,r*.61,n-1)
for x,z in [(-8,-3),(-1.65,-6.6),(8.7,-2.3),(10,-9),(-6,-10),(-11,-9),(4,-11)]:
    branch(V((x,0,z)),V((.16,2.64,.06)),.245,5)
begin('BusShelter',.012)
for x in [-6.24,-1.94]:
    for z in [-2.91,-1.11]:
        rod((x,.01,z),(x,2.77,z),.06,green,12)
        rod((x,0,z),(x,.31,z),.093,steel,12)
    box(x,2.73,-2,.14,.13,2.36,green)
for j in range(13):
    box(-4.09,2.78+.2*sin(pi*j/12),-3.16+j*.192,4.95,.077,.206,green)
box(-4.09,2.61,-.854,4.95,.36,.098,green)
box(-4.09,2.395,-.85,4.94,.06,.114,ivory)
box(-4.09,2.57,-1.58,2.67,.045,.177,'ffeac0')
box(-4.09,1.54,-2.88,4.34,1.69,.132,steel)
box(-4.09,1.54,-2.80,4.18,1.52,.045,ivory)
box(-4.09,2.125,-2.756,4.18,.3,.055,green)
for i in range(3):
    box(-4.2,1.13+i*.323,-2.765,3.75,.024,.027,red if i==1 else green)
    for j in range(12):
        x=-5.67+j*.247
        rod((x,1.13+i*.323,-2.759),(x,1.13+i*.323,-2.726),.05 if j==7 else .032,red if j==7 else steel,12)
for i in range(5):
    box(-4.55,.488,-2.51+i*.098,2.72,.045,.086,'875036')
    box(-4.55,.641+i*.102,-2.559,2.72,.085,.036,'a46b42')
for x in [-5.57,-4.57,-3.57]:
    for z in [-2.51,-2.11]:box(x,.237,z,.058,.475,.065,steel)
    box(x,.448,-2.326,.069,.067,.607,steel)
    box(x,.758,-2.601,.06,.6,.047,steel)
rod((-2.47,0,-1.08),(-2.47,2.27,-1.08),.038,steel,16)
box(-2.47,1.51,-1.06,.692,1.28,.112,green)
box(-2.47,1.52,-.985,.62,1.15,.05,paper)
box(-2.47,1.892,-.946,.622,.339,.034,red)
for i in range(6):box(-2.47,1.018+i*.107,-.95,.55,.006,.009,'97795a')
begin("Bicycle")
for x in [-.97,.16]:
    y=.34
    for r,t,c in [(.325,.021,black),(.299,.011,chrome),(.04,.021,steel)]:wheel(x,y,-1.53,r,t,c)
    for j in range(24):
        a=j*tau/24
        rod((x,y,-1.53+.033*(-1)**j),(x+.298*cos(a),y+.298*sin(a),-1.53),.0024,chrome,5)
    wheel(x,y,-1.53,.361,.012,green,.46,2.74)
def frame(pts,r,c,z=-1.53):
    path([(x,y,z) for x,y in pts],r,c)
frame([(-.97,.34),(-.57,.775),(-.098,.76),(-.46,.299),(-.97,.34)],.017,green)
frame([(-.622,.9),(-.46,.3)],.021,green)
frame([(-.116,.897),(.16,.34)],.023,green)
frame([(-.073,.793),(-.16,.984),(.016,1.04)],.013,chrome)
rod((.016,1.04,-1.83),(.016,1.04,-1.23),.014,chrome)
for z in [-1.83,-1.33]:rod((.016,1.04,z),(.016,1.04,z+.11),.024,black)
box(-.629,.902,-1.53,.242,.052,.172,'432b23')
box(-.969,.73,-1.53,.391,.038,.238,steel)
for z in [-1.62,-1.44]:frame([(-1.11,.73),(-.97,.34),(-.85,.73)],.008,steel,z)
wheel(-.46,.302,-1.466,.117,.008,chrome)
frame([(-.968,.367),(-.46,.419),(-.46,.185),(-.969,.312)],.006,iron,-1.466)
for s in [-1,1]:
    frame([(-.46,.30),(-.46+s*.101,.30+s*.1)],.012,steel,-1.53+s*.083)
    box(-.46+s*.101,.30+s*.1,-1.53+s*.123,.094,.027,.096,black)
    rod((-.58,.306,-1.53),(-.85,0,-1.53+s*.19),.01,steel)
for y in [.715,.92]:
    for z in [-1.7,-1.36]:box(.21,y,z,.332,.009,.009,iron)
    for x in [.044,.376]:box(x,y,-1.53,.009,.009,.349,iron)
for i in range(11):
    for z in [-1.7,-1.36]:box(.045+i*.033,.816,z,.004,.203,.004,iron)
begin("Cart",.006)
box(3,.668,-1.61,1.62,.73,.838,red)
box(3,.668,-1.184,1.52,.55,.031,ivory)
box(3,1.046,-1.61,1.82,.081,.994,chrome)
for x in [2.346,3.654]:
    for z in [-2,-1.23]:
        rod((x,.2,z),(x,2.14,z),.024,steel)
        wheel(x,.184,z,.151,.031,black)
        wheel(x,.184,z,.111,.02,chrome)
        for j in range(8):rod((x,.184,z),(x+.111*cos(j*pi/4),.184+.111*sin(j*pi/4),z),.005,steel)
for j in range(17):
    x=2.04+j*.12
    c=red if j%2 else paper
    box(x,2.192,-1.61,.121,.075,1.479,c)
    box(x,2.094,-.88,.12,.123,.041,c)
    rod((x,2.033,-.903),(x,2.033,-.86),.059,c,12)
box(3,1.827,-1.407,1.113,.298,.045,'8b2923')
box(3,1.659,-1.405,.83,.031,.06,'ffeac0')
box(2.89,1.102,-1.493,.82,.061,.596,iron)
for x in [2.872,3.099]:
    box(x,1.141,-1.45,.176,.012,.221,'d69953')
    for i in range(22):box(x+u(-.066,.066),1.15,u(-1.53,-1.36),.026,.006,.014,pick(['b54a26','497138','f0d093']),u(0,3))
for j,c in enumerate([red,'ad752b',ivory]):
    x=3.466+j*.126
    rod((x,1.09,-1.49),(x,1.34,-1.49),.054,c,16)
    rod((x,1.34,-1.49),(x,1.433,-1.49),.044,c,16,.009)
for i in range(14):rod((2.349,1.101+i*.009,-1.34),(2.349,1.111+i*.009,-1.34),.078,paper,16,.095)
begin("PhotoDay",.006)
for j in range(3):
    y=.19+j*.285
    z=-1.2-j*.475
    for s in range(3):box(4,y,z+s*.154,5.33,.059,.151,'a77047')
    for x in [1.58,2.87,4.12,5.39,6.42]:
        box(x,y*.5,z,.052,y,.056,steel)
        box(x,y-.047,z+.15,.061,.047,.488,steel)
for j in range(3):
    a=tau*j/3+.3
    rod((4,1.22,2.36),(4+.545*cos(a),0,2.36+.545*sin(a)),.018,iron)
rod((4,1.21,2.36),(4,1.49,2.36),.026,chrome)
box(4,1.555,2.36,.266,.165,.117,black)
box(4,1.646,2.36,.118,.066,.114,black)
box(4,1.689,2.36,.146,.041,.088,ivory)
rod((4,1.555,2.34),(4,1.555,2.18),.07,iron,24)
rod((4,1.555,2.19),(4,1.555,2.17),.046,'162331',24)
box(4,1.55,2.424,.143,.098,.015,'394d4d')
for x in [1.37,6.63]:rod((x,0,-2.61),(x,3,-2.61),.034,chrome)
box(4,2.57,-2.6,5.28,.616,.04,red)
begin("Closure",.005)
for j in range(2):
    box(4.2,1.17,-4.751,5.45,.113,.018,'bea368',0,.32*(-1)**j)
box(4.2,1.49,-4.603,1.404,1.023,.048,ivory)
box(4.2,1.898,-4.573,1.32,.14,.016,red)
# Empty classroom in the former building
begin("Ruins")
def B(x,y,z,w,h,d,c,a=0,t=0):box(50+x,y,z,w,h,d,c,a,t)
B(0,-.11,0,8,.22,10,'726c60')
B(0,3.69,0,8.2,.2,10,'ada895')
for i in range(-7,8):B(0,.002,i*.625,8,.003,.008,'595649')
for i in range(-6,7):B(i*.625,.002,0,.008,.003,10,'595649')
for s in [-1,1]:
    B(0,1.81,s*5,8.1,3.62,.17,'c7bfa7')
    B(0,.67,s*4.895,8,.04+1.3,.058,'477466')
    B(0,1.357,s*4.86,8,.044,.079,'324a3c')
    B(0,.05,s*4.855,8,.13,.055,iron)
    for j in range(56):
        B(u(-3.7,3.7),u(.31,1.29),s*4.855,u(.013,.15),u(.015,.06),.008,pick(['747865','918c74','647764']),0,u(-.37,.37))
B(4,1.8,0,.18,3.6,10,'aaa48d')
B(3.89,.64,0,.06,1.28,10,'406959')
for x in [-4]:
    B(x,.529,0,.229,1.06,10,'447666')
    B(x,3.29,0,.24,.64,10,'bbb198')
    B(x,1.075,0,.46,.072,10,'aca489')
    for j in range(9):
        B(x,2,j*1.2-4.8,.177,2,.126,steel)
    for y in [1.16,2.55,2.94]:B(x,y,0,.199,.076,9.95,steel)
    for z in [-3.6,-1.2,1.2,3.6]:
        B(x,2,z,.29,1.83,.157,'aaa38f')
        for j in range(12): B(-3.813,.489,z-.51+j*.09,.236,.759,.071,'b3a58f')
    for y in [.213,.829]:B(-3.8,y,0,.13,.074,10,'927763')
B(-10,1.3,0,1,3.9,33,'baa88e')
for j in range(19):B(-9.46,2.29,j*1.5-11,.09,1.55,1.2,'4e5d5a')
B(0,1.921,-4.814,5.43,1.654,.127,'694d34')
B(0,1.927,-4.733,5.21,1.5,.063,'233f39')
B(0,1.133,-4.61,5.5,.081,.212,'765d45')
for x in [-2.56,0,2.56]:
    for z in [-2,2]:
        B(x,3.12,z,1.56,.097,.261,chrome,0,.071 if x==0 else 0)
        for d in [-.66,.66]: B(x+d,3.343,z,.019,.454,.022,steel)
begin('LastDesk',.009)
for j,(x,z,a) in enumerate([(-2.45,.11,0),(2.7,3,.36),(2.6,3.79,-.28),(1.4,3.52,.17),(.5,3.66,-.27),(2.6,-3.8,.18)]):
    def desk(x0,y,z0,w,h,d,c):
        B(x+cos(a)*x0+sin(a)*z0,y,z+cos(a)*z0-sin(a)*x0,w,h,d,c,a)
    desk(0,.764,0,1.365,.073,.516,'a17148')
    desk(0,.617,.18,1.288,.22,.044,'724e34')
    desk(0,.539,0,1.29,.039,.433,'815138')
    for dx in [-.604,0,.604]:
        desk(dx,.663,0,.044,.18,.451,'6b472e')
        desk(dx,.284,0,.046,.52,.087,steel)
        desk(dx,.033,0,.055,.066,.471,steel)
    if j==0:
        desk(-.34,.418,.609,.461,.056,.349,'97653d')
        desk(-.34,.787,.781,.464,.177,.036,'97653d')
        for dx in [-.53,-.15]:
            for dz in [.47,.75]:desk(dx,.407 if dz>.7 else .2,dz,.033,.814 if dz>.7 else .4,.039,iron)
for k in range(58):
    B(u(-2,2.97),.012,u(-4,4),u(.083,.24),.01,u(.05,.28),pick([ivory,'bdb190','937650']),u(0,pi))
for k in range(9):
    B(3.53,.08,-2.3+k*.423,.226,.136,.366,'887660',u(-.62,.62))
# Two seasonal crowns are exported independently of the trunk meshes.
begin("JuneLeaves")
for x,z in [(-8,-3),(-1.65,-6.6),(8.7,-2.3),(10,-9),(-6,-10),(-11,-9),(4,-11)]:
    for i in range(88):
        a=u(0,tau)
        d=u(.28,3.1)
        q=V((x+d*cos(a),u(5.43,7.6)-d*.51,z+d*sin(a)*.74))
        tone=pick(['435338','354932','586a41','67734b','485d41','5e754b'])
        for j in range(24):
            o=q+V((u(-.68,.68),u(-.54,.54),u(-.62,.62)))
            a=u(0,tau)
            w=V((cos(a),u(-.78,.78),sin(a)))*u(.13,.38)
            t=V((-sin(a),u(-.38,.48),cos(a)))*u(.087,.21)
            face([o-w,o+t,o+w,o-t,o+V((0,.082,0))],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],tone)
begin('PavementDetails')
for j in range(38):
    x=(j-19)*.49
    box(x,.014,1.45,.482,.016,.404,'bca673')
    for k in range(4):
        box(x,.024,1.298+.098*k,.406,.017,.041,'c3ac75')
for x in [-6.2,-1.8,6.8]:
    box(x,.007,1.946,.63,.013,.32,'202624')
    for j in range(16):box(x-.3+j*.04,.017,1.946,.018,.021,.328,'535651')
for j in range(52):
    x=rng.uniform(-7.8,7.6)
    z=pick([2.14,-4.62])
    box(x,.017,z,.011,.018,u(.03,.21),'6e6a52',u(-1,1))
begin('Ticket',.001)
box(47.78,.804,-.01,.193,.004,.092,'d8c59a')
for x in [47.698,47.862]:
    box(x,.8065,-.01,.004,.001,.087,'914c38')
for z in [-.047,.027]:
    box(47.78,.8065,z,.161,.001,.003,'914c38')
def material(c):
    if c not in mats:
        m=bpy.data.materials.new("Finish_"+c)
        m.use_nodes=True
        col=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        bs=m.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Base Color"].default_value=col
        bs.inputs["Roughness"].default_value=.85
        if c=='ffeac0':
            bs.inputs["Emission Color"].default_value=col
            bs.inputs["Emission Strength"].default_value=1.3
        m.diffuse_color=col
        mats[c]=m
    return mats[c]
for name,(vs,fs,cs,bev) in groups.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vs,[],fs)
    mesh.update()
    slots=list(dict.fromkeys(cs))
    for c in slots:mesh.materials.append(material(c))
    mesh.polygons.foreach_set("material_index",[slots.index(c) for c in cs])
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    if bev:
        mod=obj.modifiers.new("Soft edges","BEVEL")
        mod.width=bev
        mod.segments=2
        mod.harden_normals=True
    print("BUILT",name,len(fs))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/"tools"/"EastGate.blend"))
bpy.ops.export_scene.gltf(filepath=str(root/"assets"/"archive"/"EastGate.glb"),export_format='GLB',export_apply=True,export_yup=True)
