"""Seven gloves over the hot pipe, and a skein on two repurposed chairs.
+Z is the side the boy sees. The origin of each glove is its clothes peg.
"""
from math import cos, sin, pi, tau
from random import Random
from forms import Part, WOOD, FABRIC, METAL, PAPER
from seeds import oval

# Entry = kind, thumb side, tilt. Single red mitten, three different pairs.
# Preserve order with scripts/play/spare_mitten.gd.
HANDS=[(0,-1,-.12),(2,1,.07),(1,1,-.063),(3,1,.162),
       (2,-1,-.176),(0,1,.091),(1,-1,.088)]
FIBRES=[('27425b','5b8396','cfd4b5'),('957858','b79c69','f7d593'),
        ('405149','72816a','dcc39d'),('95362f','b34a3b','ecd29b')]
RACK=(-1.707,1.68,-2.596)
cord='9b4030'
fluff='c57555'
brown='58382a'
amber='905330'

def glove(p,kind,side):
    # Ribbing, fold line, then a flattened loft. Shape the fingertips
    # separately on the labour gloves.
    main,pale,warm=FIBRES[kind]
    loops=[(.0,.036,.014),(.014,.04,.017),(.045,.038,.014),(.053,.044,.016),
           (.088,.051,.019),(.139,.055,.023)]
    if kind in [0,3]:loops.extend([(.182,.054,.021),(.207,.045,.017),(.222,.025,.012),(.227,.004,.004)])
    else:loops.extend([(.157,.051,.022),(.166,.039,.016),(.17,.004,.004)])
    verts=[]; faces=[]
    n=14
    for j,(s,u,v) in enumerate(loops):
        for i in range(n):
            a=tau*i/n
            verts.append((u*sin(a)+.002*sin(s*19),-s,v*cos(a)+.003*cos(13*s)))
            if j:
                l=(j-1)*n+i; k=(j-1)*n+(i+1)%n
                faces.append((l,l+n,k+n,k))
    faces.extend([tuple(range(n)),tuple(range(len(verts)-1,len(verts)-n-1,-1))])
    p.add(verts,faces,main,FABRIC,True)
    for x in range(-3,4):
        z=.0195-.00062*x*x
        p.rod((x*.009,-.003,z),(x*.009,-.041,z-.002),.002,pale,FABRIC,5)
    if kind in [1,2]:
        for j,len_ in enumerate([.081,.095,.086,.061]):
            x=side*(.037-j*.024)
            oval(p,(x,-.141-len_*.5,-.001),(.014,len_*.5,.013),
                 main,FABRIC,(.042,0,side*(1.5-j)*.084),8,6,.024)
            if kind==1:
                p.rod((x-.005,-.141-len_*.7,.011),(x+.005,-.142-len_*.7,.011),.0014,pale,FABRIC,5)
    oval(p,(side*.058,-.114,.011),(.019,.049,.018),main,
         FABRIC,(0,.0,side*.56),9,6,.02)
    p.pipe([(side*.047,-.072,.016),(side*.046,-.09,.022),
            (side*.036,-.115,.026),(side*.026,-.123,.021)],.0017,pale,FABRIC,5)
    for j in range(1+(kind%3)):
        v=-.049-.009*j
        p.pipe([(.042*sin(tau*i/15),v,.0174*cos(tau*i/15)+.002) for i in range(15)],
               .0025,warm if j%2==0 else pale,FABRIC,5,True)
    if kind==3:
        for a in range(4):
            x=.033*cos(pi*a/4.); y=.034*sin(pi*a/4.)
            p.rod((-x,-.143-y,.022),(x,-.143+y,.022),.0021,warm,FABRIC,5)
        for i in range(5):
            p.box((i-2)*.015,-.187,.0195-.0016*(i-2)**2,.006,.006,.001,warm,FABRIC,(0,0,.67))
    if kind==0:
        for k in range(-2,3):
            x=k*.016
            z=.0231-.0013*k*k
            p.pipe([(x-.009,-.138,z),(x,-.117,z+.0003),(x+.009,-.138,z)],.0027,pale,FABRIC,5)
            p.pipe([(x-.009,-.156,z),(x,-.135,z),(x+.009,-.156,z)],.003,warm,FABRIC,5)
    if kind==1:
        oval(p,(side*.014,-.122,.022),(.021,.026,.0026),brown,FABRIC,0,9,4)
        for j in range(8):
            a=j*tau/8
            x=side*.014+.018*sin(a); y=-.122+.023*cos(a)
            p.box(x,y,.025,.005,.002,.001,warm,FABRIC,(0,0,-a))
    if kind==2:
        for i in [-1,1]:
            for j in range(3):
                x=.02*i; y=-.091-j*.025
                p.pipe([(x,y,.021),(x+.011,y-.011,.019),(x,y-.022,.022),
                        (x-.011,y-.011,.021),(x,y,.021)],.0023,pale if i==-1 else warm,FABRIC,5)
    # One mark on the inside shared by the pair.
    for j in range(kind+1):
        x=(j-.5*kind)*.012
        p.rod((x-.002,-.12,-.021),(x+.002,-.142,-.023),.0028,warm,FABRIC,6)

def gloves():
    p=Part('RackLine')
    x,y,z=RACK
    p.rod((x-.812,y,z),(x+.821,y,z),.004,'b19365',FABRIC)
    for dx in [-.812,.821]:
        p.rod((x+dx,y,-2.99),(x+dx,y,z+.04),.009,'4a4132',METAL)
        p.rod((x+dx,y-.256,-2.99),(x+dx,y,z-.038),.008,'483d2a',METAL)
    for j,(kind,side,a) in enumerate(HANDS):
        xx=x+(j-3)*.213
        p.box(xx,y+.004,z+.023,.019,.061,.015,'bc844a',WOOD,(.12,.0,-a*.5))
        p.box(xx,y+.004,z-.019,.019,.061,.015,amber,WOOD,(-.12,.0,-a*.5))
        p.box(xx,y+.006,z,.021,.011,.061,'7a6048',METAL)
        g=Part('Glove'+str(j)).start((0,0,0),(0,0,a))
        glove(g,kind,side)
        g.finish((xx,y-.006,z+.003))
    p.finish()

def chair(p):
    for s in [-1,1]:
        for r in [-1,1]:
            p.box(.178*s,.229,.179*r,.034,.458,.035,brown,WOOD,(r*-.071,.0,.062*s))
        p.box(.174*s,.253,0,.026,.032,.36,amber,WOOD)
        p.box(.173*s,.654,-.189,.04,.511,.044,brown,WOOD,(-.077,.0,.0))
    for j in [-1,0,1]:
        p.slab(0,.453,.139*j,.428,.033,.135,amber,WOOD,.009,.002)
    for h in [.691,.821]:
        p.slab(0,h,-.202,.41,.087,.035,amber,WOOD,.014,.003)
    p.box(0,.421,.124,.378,.05,.027,brown,WOOD)

def ball(p,r,c,d,n=12):
    oval(p,(0,0,0),(r,.925*r,r),c,FABRIC,0,14,9,.031)
    for j in range(n):
        u=tau*j/n
        pts=[]
        for i in range(23):
            a=tau*i/23.
            v=u+.13*cos(a*3+j)
            pts.append((r*cos(a)*cos(v),r*.918*sin(a),r*cos(a)*sin(v)))
        p.pipe(pts,r*.028,d if j%3 else c,FABRIC,4,True)

def wind():
    rng=Random(781)
    p=Part('Knitting')
    for s in [-1,1]:
        p.start((-2.276+s*.542,0.,.414),s*pi*.5)
        chair(p)
    # A box of buttons on the first seat. A ripped cardigan across the other.
    p.start((-1.74,.474,.426),-.351)
    p.slab(0,.026,0,.256,.041,.18,'a08748',METAL,.025,.001)
    p.slab(0,.046,0,.236,.007,.168,'705839',METAL,.026,.002)
    for j in range(22):
        x=rng.uniform(-.102,.102); z=rng.uniform(-.059,.059)
        p.rod((x,.049,z),(x,.058+.00023*j,z),rng.uniform(.009,.014),
              rng.choice(['375357','251f1b','aa6533','d4bb8d']),PAPER,9)
    p.start((-2.853,.476,.403),.193)
    for j in range(4):
        p.slab(.0,.016+j*.034,.0,.341,.043,.281,'80433b' if j%2 else '6b3532',FABRIC,.049,.006,.031*j)
    for j in range(7):
        p.box(-.116+j*.009,.142,.013,.004,.007,.22,'9b5143',FABRIC)
    for i in [-1,1]:
        p.rod((.029,.144,.091),(.167+.05*i,.17,-.141),.003,'af9074',WOOD)
    p.finish()
    for i in range(12):
        loop=Part('Hank'+str(i))
        yy=i*.005+.006*sin(2.537*i)
        pts=[]
        for j in range(54):
            a=tau*j/54
            x=.383*abs(sin(a))**.268*(1 if sin(a)>=0 else -1)
            z=.221*abs(cos(a))**.268*(1 if cos(a)>=0 else -1)
            pts.append((x,yy-.088*cos(a)**4+.004*cos(3.*a+i),z))
        loop.pipe(pts,.0047,cord if i%3 else fluff,FABRIC,6,True)
        loop.finish((-2.276,.723,.414))
    p=Part('WoolBall')
    ball(p,.113,cord,fluff,21)
    p.finish((-2.276,.671,1.14))

def make():
    gloves()
    wind()
