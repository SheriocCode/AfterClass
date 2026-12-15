"""Plant and animal studies for the summer visit, pivoted about their feet.
Small mesh prototypes here are instanced by the village and its activities.
"""
from forms import *
from random import Random
from math import sqrt
rng=Random(810)
R=rng.uniform
pick=rng.choice

def oval(p,where,size,tone,finish=PAINT,rot=0,n=9,h=5,rough=0.,smooth=True):
    # Six-sided irregular boulders, clusters of leaves and a dog's black nose
    # can share the same ring construction. Radius, not diameter.
    mat=rotation(rot);c=V(where)
    pts=[c+mat@V((0,-size[1],0))]
    faces=[]
    for j in range(1,h):
        b=pi*(j/h-.5)
        for i in range(n):
            a=tau*(i+.26*(j%2))/n
            d=1.+(R(-rough,rough) if rough else 0.)
            pts.append(c+mat@V((cos(a)*cos(b)*size[0]*d,sin(b)*size[1]*(d+1)*.5,sin(a)*cos(b)*size[2]*d)))
            u=1+n*(j-1)+i
            v=1+n*(j-1)+(i+1)%n
            if j==1:faces.append((0,u,v))
            else:faces.append((u-n,u,v,v-n))
            if j==h-1:faces.append((v,u,1+n*(h-1)))
    pts.append(c+mat@V((0,size[1],0)))
    p.add(pts,faces,tone,finish,smooth)

def blade(p,c,a,w,d,rise,tip,tone,tag=FOLIAGE):
    # Curved blades with a folded midrib; no cardboard planes.
    q=V(c); m=V((cos(a)*d,0,sin(a)*d)); n=V((-sin(a)*w,0,cos(a)*w))
    b=q+m*.52+V((0,rise,0))
    p.add([q,b+n,b+V((0,w*.42,0)),b-n,q+m+V((0,tip,0))],[(0,1,2),(0,2,3),(2,1,4),(3,2,4)],tone,tag)
def bushes():
    for name in ['Reed','Roadside','BankGrass','Stonecrop']:
        p=Part(name)
        for i in range(21 if name!='Stonecrop' else 9):
            k=1. if name=='Reed' else .64 if name=='BankGrass' else .32
            x,z=R(-.3,.3),R(-.21,.21)
            h=k*R(.44,1.12)
            c=pick(['89913c','989a47','777e38','555c2b','b8ad5c','868640'])
            if name=='Stonecrop':c=pick(['b79648','cbc17e','a19b50','9a8841'])
            blade(p,(x,-.02,z),R(0,tau),R(.012,.038),k*R(.06,.38),h*.773,h,c)
            if name=='Reed' and i%6==0:
                p.rod((x,0,z),(x+.079,h,z),.007,'897e3a',FOLIAGE,5)
                p.rod((x+.079,h,z),(x+.124,h+.143,z),.021,'775136',FOLIAGE,6,.015)
        p.finish()
    # Sunflower heads pivot independently when the view turns away from the field.
    p=Part("Mirasol")
    p.pipe([(0,0,0),(-.034,.76,.022),(0,1.383,.063),(0,1.638,.142)],[.022,.021,.018,.014],"6d783b",WOOD,7)
    for i in range(8):
        y=.257+i*.157
        blade(p,(-.014,y,.02),i*2.4,.117,.33,R(.035,.112),R(-.196,-.058),pick(["5c7130","667d3c","868e3d","72813b"]))
    p.finish()
    p=Part("TurningSun")
    oval(p,(0,.013,-.028),(.196,.195,.076),"777929",FOLIAGE,0,12)
    for i in range(29):
        a=tau*i/29
        pts=[]
        for r,off,b in [(.122,0,.029),(.215,-.135,.069),(.199,0,.101),(R(.247,.325),R(-.14,.14),R(.006,.124)),(.217,.142,.048)]:
            pts.append((r*cos(a+off),r*sin(a+off),b))
        p.add(pts,[(0,1,2),(0,2,4),(1,3,2),(2,3,4)],pick(["e79e23","ffcc36","edb438","d48c19","e5b02d"]),FOLIAGE)
    oval(p,(0,0,.06),(.174,.183,.061),"714a21",FOLIAGE,0,14)
    oval(p,(0,0,.084),(.133,.148,.053),"412f21",FOLIAGE,0,14)
    for i in range(42):
        a=2.39996*i; r=.166*sqrt(i/42)
        p.rod((r*cos(a),r*sin(a),.091),(r*cos(a),r*sin(a),.139-r*.137),.01,pick(["322921","af7e37","6c4824"]),FOLIAGE,5,.006)
    p.finish()
    p=Part("Grain")
    p.rod((.036,0,0),(-.069,2.08,-.021),.025,'91a043',WOOD,6,.008)
    for j in range(10):
        blade(p,(0,.352+j*.16,0),j*pi+.47*R(-1,1),.072,.642,R(.18,.43),R(-.28,.13),pick(['728632','a0ab53','647733','7f903d']))
    for h in (1,1.33):
        p.rod((0,h,0),(.11,h+.224,.061),.062,"a1a252",FOLIAGE,7,.039)
    for i in range(5):p.rod((-.056,2.,-.022),(-.051+R(-.123,.123),R(2.23,2.39),R(-.094,.094)),.011,'d3bb78',FOLIAGE,4,.006)
    p.finish()

def tree(name):
    p=Part(name); tall=name=='RiverPoplar'
    twig='59543a' if tall else '513d2e'
    scale=1. if tall else .63
    p.pipe([(0,-.21,0),(.06,.65,0),(-.05,1.55,.088),(.12,3.1*scale,-.049),(.06,5.55*scale,.13),(-.28,8.18*scale,.055)],[.27,.206,.158,.135,.095,.027],twig,WOOD,9)
    for i in range(6):
        a=i*tau/6
        p.rod((0,.402,0),(.42*cos(a),-.056,.42*sin(a)),.149,twig,WOOD,6,.062)
    for i in range(16):
        a=2.4*i
        b=(1.713+i*.337)*scale
        r=R(.47,1.19) if tall else R(1.42,2.09)
        pt=V((r*cos(a),b+R(.75,1.58)*scale,r*sin(a)))
        bend=V((pt.x*.41,b+.147,pt.z*.45))
        p.pipe([(0,b,.03),bend,pt],[.082,.052,.03],twig,WOOD,6)
        for j in range(3):
            v=pt+V((R(-.6,.6),R(.21,1.117),R(-.657,.61)))
            p.rod(pt,v,.034,twig,WOOD,5,.009)
            tint=pick(['496438','5f7732','83943f','354c2d','72833f','798f36','566b33','96a545'])
            w=R(.55,1.04) if tall else R(.655,1.213)
            oval(p,v,(w,w*1.57 if tall else w*.76,w*.87),tint,FOLIAGE,a,7,4,.313,False)
            for k in range(14):
                angle=R(0,tau)
                blade(p,v+V((cos(angle)*w*.734,w*R(-.72,.776),sin(angle)*w*.73)),angle+R(-.57,.57),R(.047,.174),R(.25,.545),R(-.067,.184),R(-.23,.15),tint)
            if name=="Apricot" and i<8:
                for k in range(4):
                    oval(p,v+V((R(-.534,.49),-w*R(.52,.945),R(-.439,.486))),(.048,.052,.046),pick(['d49836','d69245','b56b28','e9ae48']),FOLIAGE,0,6,3)
    p.finish()

def beans():
    p=Part("Shell")
    for i in range(2):
        a=i*pi
        p.pipe([(-.146,.004,-.025),(-.081,.017,-.011),(0,.018,.01),(.081,.014,.008),(.132,.011,-.006),(.151,.006,-.027)],[.004,.018,.026,.024,.014,.002],'b68245' if i else 'd1a665',WOOD,6)
        if not i:p.start((.004,.015,.006),.014)
    p.finish()
    p=Part("Husk")
    for s in (-1,1):
        p.start((.01,.002,s*.079),s*.341)
        p.pipe([(-.129,.01,-.017*s),(-.071,.006,0),(0,.011,0),(.087,.021,.012*s),(.136,.009,-.013*s)],[.003,.009,.013,.012,.003],'cfad66',WOOD,5)
    p.finish()
    for name,c in [('Oxblood','914138'),('Jade','98a570'),('Rice','f6dfab')]:
        p=Part(name)
        oval(p,(0,.015,0),(.024,.014,.018),c,PAPER,0,8,4)
        p.rod((-.006,.028,-.002),(.006,.028,.003),.003,'d9ba91',PAPER,5)
        p.finish()

def shoal():
    p=Part("Minnow")
    oval(p,(0,0,.011),(.018,.028,.087),'526259',METAL,0,8)
    oval(p,(0,-.01,.024),(.016,.024,.067),'adb68b',METAL,0,8)
    for s in (-1,1):
        oval(p,(s*.014,.007,.057),(.004,.006,.006),'222825',METAL,0,5,3)
        p.add([(0,0,.026),(.042*s,-.026,-.017),(0,-.004,-.014)],[(0,1,2)],'a88853',PAPER)
    p.add([(0,0,.013),(0,.042,-.011),(0,.021,-.044),(0,0,-.049),(0,-.029,-.116),(0,-.001,-.1),(0,.027,-.119)],[(0,1,2),(3,4,5),(3,5,6)],'ac7843',PAPER)
    p.finish()
    p=Part("Hoop")
    def ring(r,y):
        return [(cos(tau*i/42)*r,y,sin(tau*i/42)*r) for i in range(42)]
    p.pipe(ring(.166,0),.008,'986a3d',METAL,7,True)
    p.pipe(ring(.155,-.01),.003,'c6bc92',FABRIC,6,True)
    for i in range(16):
        a=tau*i/16
        p.pipe([(cos(a)*.158,-.005,sin(a)*.158),(cos(a)*.123,-.072,sin(a)*.123),(0,-.111,0)],.0018,'eee3cb',FABRIC,4)
    for d in range(1,4):p.pipe(ring(.15-d*.027,-.03*d),.0019,'e1d7b9',FABRIC,4,True)
    p.rod((0,0,.161),(.281,.413,1.46),.013,'b6864d',WOOD,10,.023)
    for i in range(3):p.rod((.006*i,.009*i,.16+.0277*i),(.006*(i+1),.009*(i+1),.177+.0277*i),.016,'793a20',METAL,9)
    p.finish()

def huang():
    # Neutral gait looks along +Z. Pivots at shoulders, hips, atlas and tail.
    tan='c48543';back='ac682f';chest='f4d6a3';brown='6b3727'
    p=Part('Yellow')
    oval(p,(0,.394,-.019),(.137,.153,.31),tan,FABRIC,(-.055,0,0),13,7)
    oval(p,(0,.478,-.035),(.112,.093,.271),back,FABRIC,0,12)
    oval(p,(0,.319,.095),(.111,.124,.176),chest,FABRIC,0,10)
    oval(p,(0,.508,.198),(.145,.196,.145),tan,FABRIC,(.49,0,0),13,7)
    oval(p,(0,.457,.249),(.112,.179,.11),chest,FABRIC,(.292,0,0),12,6)
    p.rod((0,.564,.216),(0,.612,.243),.151,"95392b",FABRIC,19,.141)
    p.rod((0,.554,.363),(0,.554,.38),.026,'e5ad4a',METAL,12)
    for s in [-1,1]:
        for i in range(4):
            p.rod((s*.094,.591-.021*i,.221),(s*(.137+.009*i),.557-.039*i,.143),.037,tan,FABRIC,6,.004)
    p.finish()
    p=Part("Puppy")
    oval(p,(0,.017,.057),(.157,.151,.155),tan,FABRIC,0,15,8)
    oval(p,(0,-.04,.116),(.156,.107,.107),chest,FABRIC,0,13)
    oval(p,(0,-.099,.186),(.061,.042,.096),'492e27',FABRIC,0,10)
    oval(p,(0,-.029,.193),(.082,.065,.116),'ffe3bb',FABRIC,(.037,0,0),13,6)
    oval(p,(0,-.119,.239),(.04,.021,.074),'bd6861',PAPER,(.17,0,0),10)
    oval(p,(0,-.001,.211),(.062,.043,.082),tan,FABRIC,0,10)
    oval(p,(0,-.006,.286),(.048,.033,.039),'2d2722',PAINT,0,11,6)
    oval(p,(-.01,.013,.305),(.018,.007,.011),'897e72',METAL,0,6,3)
    for s in [-1,1]:
        oval(p,(s*.072,.03,.182),(.024,.026,.021),'352520',PAINT,0,11,6)
        oval(p,(s*.068,.038,.201),(.006,.006,.006),'f6efdc',PAPER,0,6,4)
        oval(p,(s*.083,.068,.163),(.031,.016,.019),'e8bb7b',FABRIC,0,8)
        for i in range(3):
            oval(p,(s*(.062-i*.004),-.043+.014*i,.237+.017*i),(.004,.004,.004),brown,FABRIC,0,5,3)
        a=(s*.081,.109,.054); b=(s*.16,.056,.009); c=(s*.172,.266,-.027)
        p.add([a,b,c,(s*.117,.115,-.048),(s*.133,.094,.078)],[(0,2,3),(1,3,2),(4,1,2),(0,4,2),(3,1,0),(1,4,0)],back,FABRIC,True)
        p.add([(s*.11,.121,.06),(s*.151,.098,.059),(s*.166,.228,.003)],[(0,1,2)],'774730',FABRIC)
    p.finish((0,.649,.258))
    for s,suffix in [(-1,"Left"),(1,"Right")]:
        for fore,name in [(True,'Paw'),(False,'Hind')]:
            p=Part(name+suffix)
            oval(p,(0,-.075,0),(.058,.126,.065 if fore else .084),tan,FABRIC,(.031 if fore else -.275,0,0),9)
            a=(0,-.148,0 if fore else .035);b=(0,-.264,-.006 if fore else -.058)
            p.rod(a,b,.046,tan,FABRIC,8,.029)
            p.rod(b,(0,-.359,.007),.028,chest,FABRIC,8,.031)
            oval(p,(0,-.379,.019),(.041,.029,.064),chest,FABRIC,0,8,5)
            p.finish((s*.094,.405,.155 if fore else -.201))
    p=Part("Plume")
    p.pipe([(0,0,0),(.014,.074,-.076),(.023,.182,-.087),(.005,.274,-.066),(-.04,.343,.027),(-.088,.318,.107),(-.084,.261,.125)],[.039,.037,.046,.052,.045,.042,.014],tan,FABRIC,10)
    p.rod((-.088,.318,.107),(-.084,.239,.118),.043,chest,FABRIC,9,.006)
    p.finish((0,.474,-.257))

def studies():
    bushes()
    for species in ['RiverPoplar','Apricot','BridgeAsh']:tree(species)
    shoal();beans();huang()
