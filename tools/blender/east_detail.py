"""East gate, second visit. Graduating class risers, school camera and worn furniture."""
from forms import *
from random import Random
def graduate():
    q=Part('PhotoDay')
    rng=Random(20160609)
    steel='545857';black='24262b';silver='adab9f';red='ac3827';ivory='ebe0c4'
    for j in range(3):
        y=.19+j*.285
        z=-1.2-j*.475
        for s in range(3):
            q.slab(4,y,z+s*.154,5.33,.059,.151,rng.choice(['95613c','a87247','ad7346','a56c42']),WOOD,.014,.004,steps=2)
            for x in [1.58,2.87,4.12,5.39,6.42]:
                q.rod((x,y+.029,z+s*.154),(x,y+.032,z+s*.154),.008,'64655d',sides=6)
        for x in [1.58,2.87,4.12,5.39,6.42]:
            q.box(x,y*.5,z,.052,y,.056,steel,METAL)
            q.box(x,.03,z+.15,.062,.058,.488,steel,METAL)
            q.box(x,y-.047,z+.15,.061,.047,.488,steel,METAL)
            if j>0:
                q.rod((x,y-.105,z+.28),(x,.048,z+.076),.019,steel,sides=5)
            q.rod((x,.065,z),(x,.041,z),.047,black,sides=5)
    for x in [1.37,6.63]:
        q.rod((x,0,-2.61),(x,3,-2.61),.034,silver)
        q.rod((x,0,-2.61),(x,.22,-2.61),.062,steel)
        q.rod((x,2.956,-2.61),(x,3.024,-2.61),.046,'978a68')
    q.box(4,2.57,-2.6,5.28,.616,.04,red,FABRIC)
    for sign in [-1,1]:
        q.rod((1.36,2.57+sign*.282,-2.579),(6.635,2.57+sign*.282,-2.579),.008,'db7352',FABRIC,5)
    # Telescoping tripod with independent sleeves, screw locks, hinges and rubber feet.
    q.start((4,0,2.36))
    for j in range(3):
        a=tau*j/3+.32
        def leg(t):
            r=.49*(1.-t)+.043
            return (r*cos(a),t*1.236,r*sin(a))
        for lo,hi,r,c in [(0,.033,.023,black),(.033,.42,.012,silver),(.407,.442,.021,black),(.442,.74,.015,'838687'),(.732,.766,.022,black),(.766,.99,.018,'3e4346'),(.979,1.02,.023,black)]:
            q.rod(leg(lo),leg(hi),r,c,METAL,8)
        q.rod((0,.727,0),leg(.476),.006,silver,sides=6)
        for t in [.432,.752]:
            x,y,z=leg(t)
            q.box(x+.017*cos(a),y-.014,z+.017*sin(a),.019,.036,.021,black,METAL,-a)
    for lo,hi,r,c in [(.723,1.414,.018,silver),(.7,.753,.036,black),(1.205,1.293,.056,black),(1.254,1.278,.0565,'4b4d49'),(1.316,1.424,.021,steel),(1.407,1.458,.044,black),(1.45,1.462,.046,'963d26'),(1.462,1.493,.052,black)]:
        q.rod((0,lo,0),(0,hi,0),r,c,METAL,12)
    q.rod((0,1.453,0),(.081,1.34,.227),.008,silver)
    q.rod((.081,1.34,.227),(.122,1.282,.344),.016,'292c30',sides=9)
    q.slab(0,1.494,0,.124,.019,.088,steel,METAL,.011,.002)
    # DSLR of the school newspaper. Rubber eyecup, fixed rear panel and d-pad.
    q.slab(.003,1.56,0,.199,.12,.079,black,METAL,.018,.005)
    q.slab(.002,1.561,.029,.198,.039,.119,'303336',PAINT,.011,.003,(pi/2,0,0))
    q.slab(.079,1.557,-.021,.055,.114,.099,'202528',PAINT,.02,.006)
    q.slab(.001,1.628,-.002,.079,.056,.089,'26292b',METAL,.013,.005)
    q.slab(.001,1.655,-.017,.061,.007,.04,steel,METAL,.004,.001)
    q.slab(.001,1.632,-.043,.063,.01,.017,ivory,PAINT,.003,.002,(pi/2,0,0))
    q.slab(0,1.612,.048,.051,.024,.032,'111518',PAINT,.009,.002,(pi/2,0,0))
    q.box(0,1.612,.061,.028,.016,.005,'505f63',METAL)
    q.box(0,1.611,.064,.024,.013,.002,'203847',METAL)
    q.slab(-.013,1.551,.05,.112,.009,.081,'161a1b',METAL,.005,.001,(pi/2,0,0))
    q.box(-.013,1.551,.055,.103,.069,.002,'32464b',METAL)
    q.box(-.013,1.574,.0563,.102,.001,.0005,'63736a')
    for x in [-.081,.083]:
        for j in range(4):
            z=.04 if j==0 else .049
            y=1.517+j*.025
            q.rod((x,y,z),(x,y,.053),.0053,'595b5c',sides=10)
            q.box(x,y,.0535,.004,.0014,.0007,ivory)
        q.rod((x,1.613,-.006),(x,1.63,-.006),.018,black,sides=14)
        q.rod((x,1.626,-.006),(x,1.629,-.006),.0185,steel,sides=14)
        q.box(x,1.63,-.016,.002,.001,.009,ivory)
    for z,r,c in [(.052,.014,'55595a'),(.053,.011,'171d20'),(.054,.005,'606263')]:
        q.rod((.061,1.546,.048),(.061,1.546,z),r,c,sides=14)
    for x,c in [(.058,'c2b493'),(.067,'9b3324')]:
        q.rod((x,1.519,.048),(x,1.519,.053),.003,c,sides=8)
    q.rod((.073,1.6,-.04),(.073,1.614,-.044),.009,silver,sides=12)
    for z,depth,r,c in [(-.024,.023,.055,silver),(-.046,.029,.057,black),(-.075,.006,.0575,red),(-.081,.067,.054,'323437'),(-.087,.041,.056,'1d2224'),(-.15,.018,.057,black),(-.168,.003,.047,'1d393f'),(-.171,.004,.033,'172132')]:
        q.rod((0,1.56,z),(0,1.56,z-depth),r,c,METAL,20)
    # Two strips of fabric stitched together, swinging clear of the handle.
    for x in [-.103,.103]:
        q.rod((x*.9,1.594,.0),(x*1.05,1.594,.0),.006,silver)
    strap=[(-.103,1.589,.0),(-.129,1.505,.008),(-.117,1.372,.041),(-.102,1.271,.059),(-.058,1.231,.07),(.0,1.244,.056),(.067,1.317,.036),(.118,1.47,.014),(.103,1.589,.0)]
    for j,(dz,col,w) in enumerate([(0,'252b2f',.016),(.002,'b54927',.009)]):
        pts=[]
        for i,a in enumerate(strap):
            d=(V(strap[min(i+1,len(strap)-1)])-V(strap[max(i-1,0)])).normalized()
            side=d.cross(V((0,0,1))).normalized()
            for s in [-1,1]: pts.append(V(a)+side*w*.5*s+V((0,0,dz)))
        q.add(pts,[(i,i+1,i+3,i+2) for i in range(0,len(pts)-2,2)],col,FABRIC)
    q.finish()

def reuse(q,m,at,turn):
    # The original stroke colours are on corners, with a single colour per face.
    q.start(at,turn)
    n=len(q.v)
    for a in m.vertices:
        v=a.co
        x,y,z=q.transform@V((v.x,v.z,-v.y))
        q.v.append((x,-z,y))
    ink=m.color_attributes['Paint'].data
    finish=m.uv_layers['Finish'].data
    for face in m.polygons:
        c=ink[face.loop_start].color
        tint=tuple(c[j]*.706+[.053,.044,.034][j] for j in range(3))+(1.,)
        q.f.append(tuple(n+i for i in face.vertices))
        q.shades.append(tint)
        q.tags.append(int(finish[face.loop_start].uv.x*10.))
        q.smooth.append(face.use_smooth)

def final_desk():
    with bpy.data.libraries.load(str(HERE/'Classroom06.blend'),link=False) as (src,dst):
        dst.meshes=['Deskmate','Companion','AshDesk','OakChair']
    table,chair,spare,old=dst.meshes
    q=Part('LastDesk')
    rng=Random(3721)
    reuse(q,table,(47.205,.005,.11),0)
    reuse(q,table,(47.895,.005,.11),0)
    reuse(q,chair,(47.212,0,.691),-.188)
    # Pale rectangles and flecks in the varnish left by old labels.
    for x in [47.205,47.895]:
        q.start((x,.801,0.11))
        q.box(.217,.0,.182,.111,.0005,.042,'d2b789',PAPER)
        for j in range(19):
            q.box(rng.uniform(.16,.277),.0004,rng.uniform(.157,.209),rng.uniform(.005,.021),.0004,.004,'a8855e',WOOD,rng.uniform(-.45,.78))
        for j in range(27):
            q.box(rng.uniform(-.28,.28),.00025,rng.uniform(-.201,.194),rng.uniform(.003,.04),.0003,rng.uniform(.0006,.0022),rng.choice(['c9a074','9b724f','866648']),WOOD,rng.uniform(-.96,.54))
    for x,z,a in [(52.81,3.025,.18),(52.573,3.866,-.11),(51.19,3.312,.207),(50.112,3.697,-.38),(52.633,-4.,.18)]:
        for s in [-.345,.345]: reuse(q,spare,(x+s*cos(a),0,z-s*sin(a)),a)
    reuse(q,old,(52.267,0,-3.311),-.291)
    reuse(q,old,(51.794,0,-3.673),-.756)
    q.start()
    # Vacant shoe marks of all the missing rows, retained in the dust.
    for i in range(6):
        for x in [47.55,50.,52.45]:
            if x==47.55 and i==2:continue
            for dx in [-.614,-.076,.076,.614]:
                for dz in [-.18,.18]:
                    q.box(x+dx,.005,-2.65+1.38*i+dz,.059,.002,.061,'504c41',ROAD)
    for k in range(43):
        x=rng.uniform(48,53.15);z=rng.uniform(-4,4)
        q.box(x,.008,z,rng.uniform(.082,.249),.006,rng.uniform(.053,.28),rng.choice(['c7b799','bdb190','937650']),PAPER,rng.uniform(0,pi))
    for k in range(9):
        q.box(53.53,.08,-2.3+k*.423,.226,.136,.366,'887660',WALL,rng.uniform(-.62,.62))
    # Fallen red scarf in the far corner, folded around the leg of an upturned stool.
    q.start((51.37,0,3.73),.23)
    q.slab(0,.016,.11,.151,.029,.294,"87382b",FABRIC,.02,.003,.66)
    q.add([(-.14,.019,.197),(-.41,.024,.137),(-.089,.021,.07)],[(0,1,2)],"783127",FABRIC)
    empty_room(q)
    q.finish()

def empty_room(q):
    """Only traces of the notice board, clock and the class list remain in June."""
    q.start((50,0,0))
    chalk="c7c0a8"
    trim="666347"
    rng=Random(409)
    for x in [-2.45,0,2.45]:
        q.box(x,3.588,0,.025,.033,9.86,"988d73",METAL)
        for z in [-2,2]:
            q.box(x,3.563,z,.137,.04,.094,"89816e",METAL)
    for z in [-1.75,1.75]:
        q.box(0,3.45,z,8,.287,.212,"bfb79d",WALL)
    # A clock-sized ghost. A cord is still hanging on the bare nail.
    q.rod((0,2.984,-4.924),(0,2.984,-4.903),.274,"d5cdb6",WALL,36)
    q.rod((0,3.202,-4.918),(0,3.202,-4.867),.011,"503e32")
    q.pipe([(.0,3.21,-4.863),(.08,3.102,-4.901),(.071,2.861,-4.89),(.0,2.8,-4.88)],.0037,"8e7762",FABRIC)
    for sign in [-1,1]:
        x=sign*3.22
        q.box(x,2.02,-4.906,.797,1.16,.026,"d4c9ad",WALL)
        for s in [-1,1]:
            for h in [1.517,2.53]:
                q.box(x+.337*s,h,-4.887,.088,.091,.011,"98856b",PAPER,(0,0,-s*.34))
        q.box(x,2.531,-4.861,.61,.047,.025,"948566",WOOD)
    # Old patch of blackboard paint where the last row put the date.
    q.box(.07,1.999,4.894,4.807,1.509,.082,"71735e",WALL)
    q.box(.098,2.041,4.848,4.728,1.398,.012,"8f8f79",WALL)
    for i in range(26):
        x=rng.uniform(-2.17,2.07)
        q.box(x,rng.choice([1.426,2.672])+rng.uniform(-.022,.019),4.829,rng.uniform(.021,.135),.033,.008,rng.choice(["a4a385","c0b888","6f7164"]),PAPER,(0,0,rng.uniform(-.23,.3)))
    for x in [-3.42,-2.98,-.89,1.39,3.28]:
        y=2.958+rng.uniform(-.03,.03)
        q.rod((x,y,4.923),(x,y,4.849),.0084,"665643")
    for i in range(3):
        x=[-.69,.012,.94][i]
        q.box(x,1.828,4.828,.345,.452,.009,"c8bfa7",PAPER,(0,0,[-.042,.0,-.061][i]))
        for j in range(10):
            q.box(x,1.711+j*.028,4.821,rng.uniform(.105,.261),.008,.003,"7b7564",PAPER)
        q.box(x,1.997,4.819,.18,.023,.006,"8d5950",PAPER)
    # The corridor lights are off. The wired glass has gone brown.
    for z in [-3.952,3.871]:
        q.box(3.836,1.23,z,.133,2.455,1.208,"493e31",WOOD)
        q.box(3.749,1.207,z,.062,2.361,1.086,"807353",WOOD)
        for j in range(5):
            q.box(3.713,.54,z-.37+.184*j,.029,.812,.171,"716445",WOOD)
        for side in [-1,1]:
            q.box(3.754,1.369,z+.602*side,.213,2.736,.116,"67573f",WOOD)
            q.box(3.706,1.681,z+.209*side,.04,1.052,.358,"363932",PAINT)
            q.box(3.699,2.636,z+.237*side,.055,.375,.401,"535444",PAINT)
        for y in [.967,1.667,2.311,2.91]:
            q.box(3.678,y,z,.081,.075,1.137,"746146",WOOD)
        q.rod((3.59,1.06,z+.41),(3.718,1.06,z+.41),.026,"3d342b")
        q.rod((3.587,1.06,z+.24),(3.587,1.06,z+.432),.022,"998363")
    # Corridor windows, several panes covered with yellowed newspaper.
    for i in range(9):
        z=-2.576+.644*i
        q.box(3.875,2.198,z,.108,1.413,.606,["50544c","343630","444941"][i%3],PAINT)
        q.box(3.811,2.194,z+.316,.11,1.43,.066,"797863",METAL)
        if i in [2,3,6]:
            q.box(3.78,1.997,z,.019,.941,.58,"a69874",PAPER,(.029*(4-i),0,0))
            for j in range(12):
                for s in [-.127,.127]:
                    q.box(3.766,1.612+.059*j,z+s,.007,.014,rng.uniform(.134,.212),"736b57",PAPER)
    for y in [1.48,2.496,2.934]:
        q.box(3.771,y,0,.118,.069,5.986,"817c64",METAL)
    for z in [-4.19,-1.803,.603,2.984]:
        for y in [1.738,2.167]:
            q.box(-3.881,y,z,.126,.04,.067,"595647",METAL)
            q.rod((-3.813,y,z),(-3.813,y,z+.105),.022,"625846",METAL,8)
    # Curtain clips, a torn strip and two plant-pot rings on the sill.
    q.rod((-3.819,2.966,-4.841),(-3.819,2.966,4.841),.016,"524f40")
    for i in range(13):
        z=rng.choice([-2.88,2.36])+rng.uniform(-.49,.49)
        q.pipe([(-3.814+.034*cos(k*tau/12),2.95+.043*sin(k*tau/12),z) for k in range(12)],.005,"756448",METAL,6,True)
    for z in [-2.91,.71,4.31]:
        q.pipe([(-3.915+.085*cos(k*tau/24),1.112,z+.085*sin(k*tau/24)) for k in range(23)],.0026,"7a6751",PAINT,6)
    q.box(-3.891,1.131,.726,.028,.041,.079,"955d44",PAINT,.42)
    # The removed wall clock in the carton below, face down.
    q.rod((-1.381,.015,-4.285),(-1.381,.086,-4.285),.273,"433b32",WOOD,32)
    q.rod((-1.381,.084,-4.285),(-1.381,.092,-4.285),.254,"978767",WOOD,32)
    q.box(-1.381,.104,-4.285,.076,.043,.057,"403a34",PAINT,.283)
    for z in [-4.606,-3.944]:q.box(-1.382,.091,z,.703,.18,.014,"8c6a49",PAPER)
    for x in [-1.731,-1.031]:q.box(x,.091,-4.275,.014,.18,.66,"987454",PAPER)
    q.box(-1.382,.158,-3.79,.694,.014,.323,"b19665",PAPER,(.146,0,0))
    q.start()

def regulator():
    """One clay Bakelite switch for both classrooms. The dial is a separate pivot."""
    p=Part("WallPlate")
    p.slab(0,0,0,.179,.037,.191,"6b5440",WOOD,.009,.003,(pi*.5,0,0))
    p.slab(0,0,.022,.143,.023,.152,"d0bb90",PAINT,.018,.006,(pi*.5,0,0))
    for s in [-1,1]:
        for t in [-1,1]:
            p.rod((s*.076,t*.081,.017),(s*.076,t*.081,.023),.005,"41392b",METAL)
    for i in range(11):
        a=-1.745+i*.349
        for r in [.056]:
            p.rod((sin(a)*r,cos(a)*r,.034),(sin(a)*(r+.008),cos(a)*(r+.008),.034),.00193,"8a6143" if i!=10 else "a23d2e",PAINT)
    p.rod((0,0,.032),(0,0,.045),.044,"4c3b2e",PAINT,24,.039)
    p.finish()
    p=Part("Bakelite")
    p.rod((0,0,.043),(0,0,.067),.032,"2a261d",PAINT,24,.028)
    p.slab(0,.003,.071,.029,.018,.058,"433831",PAINT,.006,.004,(pi*.5,0,0))
    p.box(0,.023,.081,.007,.014,.002,"f1d2a4",PAINT)
    p.finish()
