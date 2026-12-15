"""Generate the editable character and its runtime glTF in Blender 4.5.
Dimensions are in metres. Helpers use Godot's Y-up basis and +Z as face direction.
"""
import bpy, bmesh, math, random, sys, os
from mathutils import Vector as V
from math import sin,cos,sqrt,pi,exp
root=os.path.abspath(os.path.join(os.path.dirname(__file__),"..",".."))
random.seed(42)
bpy.ops.wm.read_factory_settings(use_empty=True)
def axes(p):return V((p[0],-p[2],p[1]))
materials={}
def paint(h):
    if h in materials: return materials[h]
    mat=bpy.data.materials.new(h)
    mat.use_nodes=True
    bs=mat.node_tree.nodes.get("Principled BSDF")
    col=tuple((int(h[j:j+2],16)/255)**2.2 for j in (0,2,4))+(1,)
    mat.diffuse_color=col
    bs.inputs["Base Color"].default_value=col
    bs.inputs["Roughness"].default_value=.77
    materials[h]=mat
    return mat
def pivot(name,pos=(0,0,0),parent=None):
    obj=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(obj)
    obj.empty_display_size=.042
    obj.parent=parent
    obj.location=axes(pos)
    return obj
body=pivot('Breath')
head=pivot('HeadAim',(0,1.183,.069),body)
eyes=pivot('Blink',(0,0,0),head)
lips=pivot('Speech',(0,-.055,.089),head)
sit=pivot('Seated',parent=body)
stand=pivot('Standing',parent=body)
def mesh(name,verts,faces,clr,parent,sub=0):
    m=bpy.data.meshes.new(name)
    m.from_pydata([axes(p) for p in verts],[],faces)
    bm=bmesh.new()
    bm.from_mesh(m)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(m)
    bm.free()
    m.update()
    for poly in m.polygons: poly.use_smooth=True
    obj=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(obj)
    obj.parent=parent
    m.materials.append(paint(clr))
    if sub:
        mod=obj.modifiers.new("Cloth smoothing","SUBSURF")
        mod.levels=mod.render_levels=sub
    return obj
def shell(name,rings,col,parent,sub=1):
    n=len(rings[0])
    v=[p for ring in rings for p in ring]
    f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(rings)-1) for j in range(n)]
    f+=[tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))]
    return mesh(name,v,f,col,parent,sub)
def profile(name,levels,col,parent,warp=None,n=24,sub=1):
    rings=[]
    for y,rx,rz,z in levels:
        ring=[]
        for k in range(n):
            a=k*2*pi/n
            p=V((rx*sin(a),y,z+rz*cos(a)))
            ring.append(warp(p,a) if warp else p)
        rings.append(ring)
    return shell(name,rings,col,parent,sub)
def ellipse(name,p,r,col,parent,n=14,m=9):
    rings=[]
    for i in range(m+1):
        t=pi*(.006+.988*i/m)
        rings.append([V(p)+V((r[0]*sin(t)*cos(j*2*pi/n),r[1]*cos(t),r[2]*sin(t)*sin(j*2*pi/n))) for j in range(n)])
    return shell(name,rings,col,parent,0)
def stroke(name,path,width,col,parent,flat=1.,axis=(1,0,0),n=8,sub=1):
    pts=[V(p) for p in path]
    rings=[]
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized()
        a=V(axis)-d*V(axis).dot(d)
        if a.length<.02:a=d.orthogonal()
        a.normalize()
        b=d.cross(a)
        w=width[i] if type(width) in (list,tuple) else width
        rings.append([p+w*(a*cos(j*2*pi/n)+b*sin(j*2*pi/n)*flat) for j in range(n)])
    return shell(name,rings,col,parent,sub)
def thread(name,path,w,col,parent):
    return stroke(name,path,w,col,parent,axis=(0,0,1),n=6)
skin='b48c7c'
hair='201d20'
fringe='292327'
ivory='bcb7ab'
blue='303447'
trim='373947'
red='873e40'

# Measurements in millimetres about the eye line. Hermite interpolation
# gives one continuous surface from brow to chin and around the jaw.
def mm(x,y,z): return V((x,y,z))*.001
def bell(x,d):return exp(-(x/d)**2)
def sample(y,rows):
    i=0
    while i<len(rows)-2 and y>rows[i+1][0]:i+=1
    a,b,c,d=rows[max(0,i-1)],rows[i],rows[i+1],rows[min(len(rows)-1,i+2)]
    h=c[0]-b[0]
    t=max(0,min(1,(y-b[0])/h))
    return [b[j]+(c[j]-b[j])*t*t*(3-2*t)+h*t*(1-t)*((1-t)*(c[j]-a[j])/(c[0]-a[0])-t*(d[j]-b[j])/(d[0]-b[0])) for j in range(1,len(b))]
shape=[(-104,3,71,64),(-101,17,79,45),(-96,27,83,25),(-90,33,84,4),(-80,43,83,-24),(-66,55,86,-48),(-49,64,87,-70),(-31,71,89,-89),(-18,74,90,-98),(-8,74,90,-103),(6,74,91,-105),(20,74,94,-106),(47,75,92,-104),(75,70,82,-97),(98,58,68,-86),(119,34,42,-61),(126,6,7,-25)]
def relief(x,y):
    u=abs(x)
    r=2.4*bell(u-37,28)*bell(y+19,14) - 3.5*bell(u-31,21)*bell(y-1,9) # cheeks and orbits
    r+=1.75*bell(u-30,24)*bell(y-12,6)-.5*bell(u-49,20)*bell(y+44,18)
    r+=8.6*bell(x,10)*bell(y+15,23)+11.3*bell(x,9)*bell(y+30,7.8) # bridge and tip
    r+=5.2*bell(u-10,5.5)*bell(y+33,5.6)-2.4*bell(u-7,3.4)*bell(y+36.3,2.1)
    r+=3*bell(x,23)*bell(y+55,15)-1.25*bell(x,2.6)*bell(y+44,6)
    r+=2*bell(x,17)*bell(y+51+1.8*bell(x,4),3)+1.7*bell(x,14)*bell(y+60,4)
    return r-2*bell(x,13)*bell(y+69,4)+1.7*bell(x,16)*bell(y+85,8)
def front(x,y):
    w,z,b=sample(y,shape)
    c=sqrt(max(0,1-(x/w)**2))
    return (z+b)*.5+(z-b)*.5*c*(1+.235*(1-c*c))+relief(x,y)
def pigment(o,colors):
    attr=o.data.color_attributes.new(name="Tint",type='FLOAT_COLOR',domain='POINT')
    for pt,c in zip(attr.data,colors):
        pt.color=tuple((max(0,min(255,v))/255)**1.17 for v in c)+(1.,)
    o.data.color_attributes.active_color=attr
def tint(c,d,t):return [u+(v-u)*min(1,max(0,t)) for u,v in zip(c,d)]
rings=[]
colors=[]
for y in [-104,-102]+list(range(-100,-40,2))+list(range(-40,23))+list(range(24,98,4))+[98,109,119,124,126]:
    ring=[]
    w,z,b=sample(y,shape)
    for j in range(144):
        a=2*pi*j/144
        x=w*sin(a)
        c=cos(a)
        u=abs(x)
        depth=front(x,y) if c>=0 else (z+b)*.5+(z-b)*.5*c
        ring.append(mm(x,y,depth))
        col=(185,153,140)
        if c>0:
            col=tint(col,(188,100,92),.28*bell(u-43,20)*bell(y+21,13)+.28*bell(x,15)*bell(y+29,11))
            col=tint(col,(116,73,69),.41*bell(u-30,22)*bell(y,10)+.34*bell(x,12)*bell(y+37,4)+.27*bell(u-11,5)*bell(y+20,15))
            col=tint(col,(154,77,73),.77*bell(x,20)*bell(y+55,6))
            col=tint(col,(87,59,56),.38*bell(y-45,23)+.45*bell(y+102,10))
        colors.append(col)
    rings.append(ring)
pigment(shell("Face",rings,'ffffff',head,0),colors)
for s in (-1,1):
    ellipse("Ear",(s*.072,-.014,-.004),(.011,.026,.016),skin,head)
    ellipse("Concha",(s*.078,-.014,.002),(.006,.015,.01),'ac705e',head)
    def onface(x,y,offset=.4):
        return mm(x*s,y,front(x,y)+offset)
    def line(name,xy,r,c,parent=head,off=.55):
        thread(name,[onface(x,y,off) for x,y in xy],[v/1000 for v in r],c,parent)
    line("Nostril",[(4,-36),(6,-35),(9,-35),(11,-36)],[.23,1.1,1.05,.15],"6a3d37",off=1.)
    line("Brow",[(16,14.8),(20,15.3),(30,16),(39,16.3),(47,15),(54,11)],[.6,2.05,2.2,1.85,1.15,.1],"483336",off=.97)
    line("Brow tail",[(20,15.5),(33,18.7),(43,18),(53,13)],[.18,.55,.36,.1],"775146",off=.81)
    # Lids and irises trimmed to the same palpebral fissure.
    v=[];f=[];cs=[];upper=[];lower=[];crease=[]
    for i in range(53):
        t=i/52
        x=15.7+30.2*t
        base=-2.+1.65*t+.38*s
        h=sin(pi*t)**.83
        top=base+5.6*h
        bottom=base-3.45*h
        upper.append(onface(x,top,.96))
        lower.append(onface(x,bottom,.82))
        crease.append(onface(x,top+2.2*h+.44,.67))
        for j in range(19):
            q=j/18
            y=bottom*(1-q)+top*q
            v.append(onface(x,y,.77+2.3*h*sin(pi*q)))
            dx=x-30.7+.65*s
            dy=y+.3
            rad=sqrt(dx*dx+dy*dy)
            col=tint((208,188,171),(132,91,83),q*q*.55+.46*(1-h))
            iris=tint((70,46,39),(30,23,25),q+.65*bell(rad-5.2,.7))
            iris=tint(iris,(22,18,21),min(1,3.3-rad))
            col=tint(col,iris,6.1-rad)
            col=tint(col,(218,201,179),.79*bell(dx+1.9*s,.88)*bell(dy-1.1,.79))
            cs.append(col)
            k=i*19+j
            if i*j:f.append((k-20,k-1,k,k-19))
    pigment(mesh("Eye",v,f,'ffffff',eyes),cs)
    thread("Upper lid",upper,[.00032+.00068*sin(j*pi/52) for j in range(53)],"38282a",eyes)
    thread("Lower lid",lower,.00043,"8b584c",eyes)
    thread("Crease",crease,.00039,"8d5b4e",head)
    line("Outer corner",[(44,.52),(46,1),(48,1.45)],[.84,.53,.07],"4c3531",eyes)
for name,y0,clr,width in [("Mouth",-55.4,"623637",.76)]:
    pts=[];th=[]
    for i in range(-22,23,2):
        y=y0-.52*bell(i,4)+1.22*(i/20)**2+.49*i/20
        pts.append(mm(i,y+55,front(i,y)-89+.71))
        th.append(.001*(.14+width*(1-(i/23)**2)))
    stroke(name,pts,th,clr,lips,.77,(0,1,0))
# Bob, slightly off-centre part with a straight, irregular fringe.
def bob(p,a):
    t=max(0,min(1,(cos(a)-.29)/.48))
    p.y+=max(0,.066-p.y)*t*t*(3-2*t)
    return p
profile("Bob",[(-.162,.079,.056,-.057),(-.139,.086,.076,-.043),(-.075,.089,.103,-.024),(-.002,.092,.117,-.011),(.059,.089,.116,-.009),(.092,.077,.099,-.008),(.12,.052,.067,-.008),(.136,.022,.031,-.008),(.137,.003,.008,-.008)],hair,head,bob,56)
for j in range(-12,13):
    x=j*.00565+random.uniform(-.002,.002)
    end=random.uniform(.011,.026)+.014*(x/.067)**4+.007*bell(x+.027,.011)
    shift=.012*sin(29*x+.16)+random.uniform(-.003,.003)
    def zf(x):return .1045-4.07*x*x
    path=[(x*.29-.016,.134,.018),(x*.77-.011,.115,zf(x)*.795),(x-.004,.075,zf(x)+.006),(x+shift,.041,zf(x+shift)+.001),(x+shift+.002,end+.006,zf(x+shift+.002)),(x+shift+.004,end,zf(x+shift+.004)-.001)]
    stroke("Fringe",path,[.005,.011,.008,.004,.002,.00017],random.choice([hair,fringe,'241f23','30282a']),head,.16)
for s in [-1,1]:
    for j in range(20):
        a=1.12+j*.105
        x=s*sin(a)
        z=cos(a)
        y=-.14-.042*sin((a-1)*.88)+random.uniform(-.017,.011)
        path=[(-.012,.136,.004),(.064*x,.129,.079*z),(.092*x,.079,.119*z),(.094*x,.022,.122*z-.005),((.091+.004*sin(j))*x,-.058,.124*z-.021),((.09+.007*sin(j))*x,y+.035,.117*z-.019),((.105+.013*sin(j))*x,y,.094*z-.02+.016*sin(7*j))]
        stroke("Cut hair",path,[.004,.018,.016,.013,.012,.009,.0014],random.choice([hair,fringe,'262124','211e22']),head,.225,(s*cos(a),0,-sin(a)))
    for j in range(4):
        x=s*(.062+j*.0024)
        stroke("Side hair",[(.5*x,.114,.069),(x,.078,.091),(1.07*x,.017,.075),(x*1.19,-.034,.075),(x*.94,-.109+.005*j,.069)],[.005,.011,.007,.004,.00023],hair if j%2 else fringe,head,.32,(0,0,1))
    for j in range(17):
        x=s*random.uniform(.067,.082)
        z=random.uniform(.047,.074)
        end=random.uniform(-.167,-.093)
        stroke("Flyaway",[(x*.52,.119,z),(x*.96,.065,z+.022),(x*1.17,.016,z),(x*1.2,-.061,z+.006),(x*1.02,end+.027,z+.016),(x*1.14,end,z+.017)],[.0005,.0016,.001,.00075,.0006,.00009],random.choice([hair,'3c3130','2c2627']),head,.65,sub=1,n=5)
    for j in range(21):
        x=random.uniform(-.065,.063)
        u=x+.013*sin(43*x)+random.uniform(-.008,.006)
        stroke("Wisps",[(x-.014,.118,.068),(x,.085,zf(x)+.01),(u,.043,zf(u)+.003),(u+.002,random.uniform(.008,.024),zf(u)-.003)],[.002,.0014,.0011,.0001],random.choice([hair,'382f2d','342c2d']),head,.47,n=5)
for i in (0,1):
    thread("Ochre clip",[(.071,.025+.004*i,.091),(.083,.03+.004*i,.082),(.094,.042+.004*i,.065),(.097,.049+.004*i,.047)],.0021,"bd8e3f" if i else "dfb964",head)
def folds(p,a):
    f=bell(p.y-.644,.091)
    p.z+=.002*cos(a*4+8*p.y)+(.002+.004*f)*sin(13*a+23*p.y)
    p.x+=.003*f*cos(17*a-17*p.y)
    p.y+=.004*sin(a*3+7*p.y)
    return p
profile("Neck",[(.976,.053,.061,.024),(1.04,.041,.045,.042),(1.142,.041,.053,.047)],skin,body)
levels=[(.487,.165,.119,0),(.493,.174,.129,.002),(.538,.171,.122,.002),(.554,.158,.116,0),(.565,.165,.129,.005),(.589,.178,.132,.009),(.631,.174,.121,.016),(.652,.174,.123,.019),(.684,.157,.11,.025),(.711,.167,.119,.022),(.762,.15,.105,.022),(.818,.15,.12,.024),(.873,.16,.126,.027),(.938,.177,.114,.029),(.98,.184,.087,.025),(.998,.169,.08,.027),(1.023,.074,.067,.039)]
jacket=profile("School tracksuit",levels,blue,body,folds,56)
jacket.data.materials.append(paint(trim))
for poly in jacket.data.polygons:
    if poly.center.z<.554:poly.material_index=1
def panel(name,rows,col,depth=.002):
    rings=[]
    for a,b in rows:
        a,b=V(a),V(b)
        c=(a+b)*.5
        rings.append([a,b,b-V((0,0,depth)),a-V((0,0,depth))])
    return shell(name,rings,col,body,0)
def front_cloth(x,y):
    w,d,z=sample(y,levels)
    a=math.asin(min(.999,max(-.999,x/w)))
    return folds(V((x,y,z+d*cos(a))),a).z
def patch(name,x1,x2,y1,y2,col,offset):
    rows=[]
    for i in range(37):
        x=x1+(x2-x1)*i/36
        def point(y):
            return (x,y-.008*(x/.14)**2,front_cloth(x,y)+offset)
        rows.append([point(y1),point(y2)])
    return panel(name,rows,col)
patch("Ivory chest stripe",-.139,.139,.846,.902,ivory,.004)
patch("Flag patch",.063,.11,.858,.891,"8c3f3b",.008)
for x,y,r in [(.073,.881,.0047),(.081,.886,.0017),(.085,.883,.0017),(.085,.878,.0017),(.081,.876,.0017)]:
    verts=[(x+sin(i*pi/5)*r*(1 if i%2==0 else .4),y+cos(i*pi/5)*r*(1 if i%2==0 else .4)-.003,front_cloth(x,y)+.011) for i in range(10)]
    mesh("Star",verts,[tuple(reversed(range(10)))],"dbc480",body)
thread("Zipper",[(0,y,front_cloth(0,y)+.004) for y in [.508,.53,.55,.576,.597,.64,.676,.692,.713,.752,.77,.81,.87,.94]],.0028,"76716b",body)
profile("Shirt",[(.967,.04,.042,.064),(1.018,.063,.059,.041),(1.047,.053,.047,.041),(1.053,.046,.04,.042)],ivory,body)
for s in [-1,1]:
    thread("Pocket welt",[(s*x,y,front_cloth(s*x,y)+.004) for x,y in [(.136,.592),(.129,.616),(.117,.65),(.108,.684),(.1,.722)]],.005,"aaa99e",body)
    def half(name,rows,c):
        panel(name,[[(x*s,y,z) for x,y,z in row] for row in rows],c,.004)
    half("Shirt placket", [[(0,.948,.153),(.001,.948,.153)],[(0,.993,.144),(.037,.993,.143)],[(0,1.022,.117),(.056,1.026,.105)]],ivory)
    half("Open track collar",[
        [(.031,.961,.149),(.126,.964,.119)],
        [(.051,.993,.138),(.114,1.009,.098)],
        [(.066,1.04,.049),(.087,1.038,.063)]],blue)
    thread("Collar edge",[(.03*s,.961,.15),(.072*s,.964,.141),(.126*s,.964,.121)],.0027,'999895',body)
    stroke("Folded neckerchief",[(.055*s,1.042,.009),(.062*s,1.025,.074),(.049*s,1.004,.134),(.03*s,.972,.153),(.0,.939,.158)],[.013,.016,.016,.012,.012],red,body,.43,(1,0,0))
    half("Shirt points",[
        [(.041,1.057,.067),(.056,1.055,.046)],
        [(.019,1.013,.133),(.063,1.023,.12)],
        [(.068,.991,.139),(.069,.989,.138)]],ivory)
    half("Scarf back",[
        [(0,1.035,-.036),(.067,1.025,-.031)],
        [(0,1.,-.064),(.111,.986,-.051)],
        [(0,.931,-.09),(.079,.953,-.077)],
        [(0,.902,-.098),(.001,.902,-.098)]],red)
    tail=[(.002,.949,.159),(.011*s,.915,.168),(.016*s,.868,.172),(.017*s,.825,.162),(.012*s,.793,.158),(.022*s,.747+.035*s,.163)]
    if s<0:tail=[(x,y,z+.01) for x,y,z in tail]
    stroke("Tie end",tail,[.011,.016,.018,.014,.011,.0007],red if s<0 else '75373a',body,.245)
    thread("Silk fold",[(x+.004,y,z+.003) for x,y,z in tail[:-1]],.0017,'8b4846',body)
profile("Loose knot",[(.928,.012,.009,.165),(.943,.019,.015,.164),(.962,.016,.013,.162)],"89433e",body)
# Two editable garment poses. Each sleeve follows the arm through the elbow.
for s in [-1,1]:
    for up,node in [(False,sit),(True,stand)]:
        if not up:
            hip=[(.09,.552,.002),(.096,.543,.133),(.095,.544,.291),(.097,.529,.392),(.097,.492,.416),(.093,.442,.414),(.093,.407,.405),(.095,.211,.348),(.106,.129,.333),(.106,.106,.334),(.105,.092,.334)]
            foot=.335
            path=[(.156,.984,.035),(.207,.965,.049),(.227,.93,.083),(.227,.831,.165),(.219,.823,.183),(.214,.799,.214),(.204,.793,.249),(.187,.81,.298),(.175,.827,.342),(.16,.847,.391),(.144,.855,.415),(.135,.859,.439)]
        else:
            hip=[(.077,.539,.0),(.086,.455,.014),(.097,.335,.054),(.096,.126,.046),(.09,.058,.047),(.088,.019,.037),(.082,-.07,.037),(.086,-.221,.017),(.086,-.269,.007),(.088,-.29,.007),(.088,-.334,.007)]
            foot=0
            path=[(.156,.988,.035),(.206,.97,.047),(.229,.947,.038),(.235,.827,.019),(.242,.807,.026),(.232,.773,.028),(.237,.735,.046),(.235,.653,.048),(.229,.607,.053),(.223,.55,.051),(.222,.528,.058),(.221,.511,.061)]
        if not up and s>0:
            path=[(.15,.979,.03),(.181,.956,.034),(.19,.921,.032),(.194,.836,.038),(.203,.8,.031),(.202,.774,.036),(.211,.712,.053),(.213,.685,.072),(.215,.636,.119),(.204,.597,.161),(.199,.587,.179),(.196,.576,.195)]
        elif not up:
            path=[(.147,.984,.03),(.18,.961,.04),(.188,.925,.074),(.192,.836,.149),(.195,.808,.181),(.201,.799,.213),(.186,.797,.256),(.164,.808,.304),(.139,.822,.344),(.121,.844,.384),(.108,.853,.412),(.105,.854,.427)]
        else:
            path=[(.137,.992,.024),(.164,.966,.024),(.17,.93,.027),(.184,.836,.019),(.195,.806,.022),(.193,.772,.025),(.202,.737,.037),(.218,.685,.042),(.233,.637,.046),(.25,.609,.051),(.252,.566,.055),(.258,.54,.057)]
        mirror=lambda pt:V((pt[0]*s,pt[1],pt[2]))
        def stripe(name,path,widths,clr):
            n=40
            o=stroke(name,[mirror(pt) for pt in path],widths,clr,node,n=n)
            o.data.materials.append(paint(ivory))
            for i,poly in enumerate(o.data.polygons):
                if i%n in (1,2,n-3,n-2) and i<n*(len(path)-2):poly.material_index=1
        leg_w=[.091,.092,.086,.084,.088,.082,.074,.077,.085,.066,.057]
        stripe("Trouser leg",hip,leg_w,blue)
        base=.004 if not up else -.414
        ellipse("Canvas shoe",(.091*s,base+.057,foot+.038),(.057,.05,.13),"9c978e",node)
        ellipse("Rubber sole",(.091*s,base+.022,foot+.039),(.061,.022,.134),"a9a79b",node)
        stroke("Ankle cuff",[(s*.09,base+h,foot+.005) for h in [.073,.081,.104,.126]],[.054,.064,.067,.074],trim,node,n=20)
        ellipse("Toe cap",(.091*s,base+.044,foot+.119),(.051,.028,.054),"c6bdae",node)
        for i in range(3):
            thread("Shoelace",[(s*.066,base+.099,foot+.034+i*.016),(s*.091,base+.126,foot+.034+i*.016),(s*.118,base+.093,foot+.034+i*.016)],.0028,"fff3d4",node)
        sleeve=[.027,.052,.055,.047,.052,.054,.048,.056,.046,.053,.037,.025]
        stripe("Padded sleeve",path,sleeve,blue)

        stroke("Ribbed cuff",[mirror(p) for p in path[-3:]]+ [mirror(path[-1])+V((0,-.005 if up else .0,.005 if not up else .0))],[.036,.039,.034,.032],trim,node,n=16)
        # Palm and five fingers in the local frame of the wrist
        wrist=mirror(path[-1])
        if up: wrist.y+=.012
        def hand(u,v,w):
            if not up and s>0:return wrist+V((w-.25*v,-.59*v+.2*u,v*.72+u))
            if up:return wrist+V((s*(w-.55*u-.72*v*v),-v,-u*.86-.19*v))
            return wrist+V((s*(u-.58*v),w-.09*v,v))
        stroke("Hand",[hand(0,-.017,0),hand(0,.044,0),hand(0,.079,0)],[.031,.043,.037],skin,node,.56,(0,0,1) if up else (1,0,0),14)
        for j,length in enumerate([.066,.073,.068,.055]):
            u=(j-1.5)*.015
            stroke("Finger",[hand(u,.062,0),hand(u,.097,.001),hand(u*1.02,.074+length*.78,-.006),hand(u*1.04,.074+length,-.009)],[.0101,.009,.0081,.0069],skin,node)
        stroke("Thumb",[hand(-.016,.021,0),hand(-.04,.045,-.006),hand(-.057,.074,-.012),hand(-.057,.091,-.011)],[.018,.014,.012,.009],skin,node)
# Keep the .blend fully editable. Combine same-material subparts only in the runtime export.
bpy.context.scene.render.engine="BLENDER_EEVEE_NEXT"
for obj in stand.children:
    obj.hide_set(True)
    obj.hide_render=True
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        space=area.spaces.active
        space.region_3d.view_distance=2.5
        space.region_3d.view_location=axes((0,.79,0))
        space.shading.color_type='MATERIAL'
        space.region_3d.view_rotation=V((0,1,-.27)).to_track_quat('-Z','Y')
        space.shading.show_cavity=True
# Match painted mesh colour in Blender Material Preview.
painted=materials['ffffff']
painted.diffuse_color=(.65,.39,.28,1.)
attr=painted.node_tree.nodes.new("ShaderNodeVertexColor")
attr.layer_name="Tint"
painted.node_tree.links.new(attr.outputs['Color'],painted.node_tree.nodes.get("Principled BSDF").inputs['Base Color'])
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(root,"tools","base","Xiaoman.blend"),compress=True)
painted.node_tree.nodes.remove(attr)
for obj in stand.children:
    obj.hide_set(False)
    obj.hide_render=False
bpy.ops.object.select_all(action='DESELECT')
for obj in bpy.context.scene.objects:
    if obj.type=='MESH':obj.select_set(True)
bpy.context.view_layer.objects.active=next(o for o in bpy.context.scene.objects if o.type=='MESH')
bpy.ops.object.convert(target="MESH")
for node in [eyes,lips,head,sit,stand,body]:
    parts=sorted([o for o in node.children if o.type=='MESH'],key=lambda p:p.name!='Face')
    if not parts:continue
    bpy.ops.object.select_all(action='DESELECT')
    for obj in parts:obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1:bpy.ops.object.join()
    parts[0].name=node.name+"Geo"
print("XIAOMAN triangles",sum(len(p.vertices)-2 for o in bpy.context.scene.objects if o.type=="MESH" for p in o.data.polygons))
bpy.ops.export_scene.gltf(filepath=os.path.join(root,"assets","actors","Xiaoman.glb"),export_format="GLB",export_yup=True,export_animations=False,export_cameras=False,export_lights=False,export_tangents=False,export_vertex_color='ACTIVE')
