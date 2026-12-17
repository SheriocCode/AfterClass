"""The street between the bridge and the last stop. Coordinates in metres,
Y up. Gouged brick plinths, limewash, beamed ceilings. Nothing baked to an
image. Keep mounts in sync with scripts/world/town_lane.gd.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval, blade
from hours import wind_up
from north_window import wire, thermos, cup, plant, brass_ring, lathe
from lanes import road_bike, tricycle, locust
rng=Random(20010729)
u=rng.uniform
pick=rng.choice
ash="686662"
dark="392f29"
log="73503c"
wood="956441"
sand="bc966e"
milk="e5ddbd"
oil="47453b"
black="252829"
sage="627563"
ink="374142"
cloth="c4ac88"
inkblue="37616b"
wall="b4a887"
rose="ab4936"
red="85342b"
gold="c1893c"
shade="70604c"
tile="454943"
powder="f3e3ba"
roof=["56554c","665d50","544e47","615448","574f4a","554e43"]
terra=["9b6c59","8c5e50","976653","a3725f","7c5448"]
greens=["4c643a","577044","384d32","617a49"]
peel=["b39b71","a7936e","b3a185","978667","c5b48d"]
def rod(p,x,y,z,r,h,c,tag=WOOD,n=10,r2=None):
    p.rod((x,y,z),(x,y+h,z),r,c,tag,n,r2)
def flake(p,x,y,z,w,h,n,c):
    for _ in range(n):
        xx=x+u(-.45,.45)*w
        yy=y+u(-.45,.45)*h
        dx=u(.016,.065)*w
        dy=u(.027,.126)*h
        p.add([(xx,yy,z),(xx+dx,yy+dy*.17,z),(xx+.87*dx,yy+dy,z),(xx+dx*.243,yy+dy*.717,z)],[(0,1,2,3)],pick(c),WALL)
def masonry(p,x,z,w,h,level=0,tones=terra):
    p.box(x,level+h/2,z,w,h,.192,"797064",WALL)
    row=int(h/.103+.9)
    for j in range(row):
        s=x-w*.5
        a=s
        while a<x+.499*w:
            d=min(x+w*.5-a,.131 if j%2 and a==s else .285)
            p.box(a+d/2,level+(j+.5)*h/row,z+.097,max(.003,d-.012),h/row-.012,u(.011,.032),pick(tones),WALL)
            a+=d
def gable(p,x,z,w,d,top=3.22,bg=False):
    height=.183*d
    for s in [-1,1]:
        y=top+.51*height
        p.box(x,y,z+s*d*.253,w+.87,.113,.537*d+1.08,tile,ROAD,(s*.351,0,0))
        if not bg:
            for j in range(int((w+.76)/.18)):
                a=x-w/2-.329+j*.18
                p.rod((a,top+height+.045,z),(a,top-.124,z+s*(d/2+.5)),.059,pick(roof),ROAD,6)
            for j in range(1,10):
                t=.103*j
                p.box(x,top+height+.037-t*(height+.176),z+s*t*(d*.5+.51),w+.86,.023,.039,pick(roof),ROAD)
        p.box(x,top-.114,z+s*(d*.5+.412),w+.945,.139,.186,dark,WOOD)
    p.box(x,top+height+.12,z,w+1.127,.288,.33,ash,WALL)
    for s in [-1,1]:
        p.box(x+s*(w*.48+.27),top+height+.178,z,.44,.27,.433,pick(roof),WALL,(-.08,0,-s*.21))
        p.add([(x+s*w*.5,top,z-d*.5),(x+s*w*.5,top,z+d*.5),(x+s*w*.5,top+height,z)],[(0,1,2)],shade,WALL)
def window(p,x,y,z,w,h,n=4,c=log):
    p.box(x,y,z,w+.089,h+.093,.105,c,WOOD)
    p.box(x,y,z+.054,w,h,.023,pick(["536762","34433f","425149","536160"]),PAINT)
    p.box(x,y-h*.5-.048,z+.045,w+.217,.093,.247,shade,WALL)
    for i in range(n+1):
        p.box(x-w*.5+w*i/n,y,z+.077,.041,h,.061,c,WOOD)
    for t in [-.47,.204,.475]:
        p.box(x,y+h*t,z+.072,w,.033,.063,c,WOOD)
    for _ in range(3):
        i=rng.randrange(n)
        xx=x+((i+.5)/n-.5)*w
        p.box(xx,y+h*.339,z+.071,w/n-.053,.207*h,.007,pick(["7e887a","516866","777869","50645e"]),PAPER)
def ceiling(p,x,z,y):
    rod(p,x,y+.03,z,.012,.719,black,METAL)
    lathe(p,x,y,z,[(0,.215),(.016,.22),(.104,.061),(.16,.051)],"41564f",PAINT,12)
    oval(p,(x,y-.035,z),(.065,.097,.065),"e5bd78",LAMP,n=8,h=4)
def table(p,x,z,w,d,h,c=log,cap=wood):
    for k in [-1,1]:
        for j in [-1,1]:
            p.box(x+k*(w/2-.061),h*.5,z+j*(d/2-.064),.084,h-.044,.08,c,WOOD)
        p.box(x,h-.097,z+k*(d/2-.081),w-.126,.142,.043,c,WOOD)
        p.box(x+k*(w/2-.071),.207,z,.055,.09,d-.105,c,WOOD)
    p.box(x,h-.033,z,w,.066,d,cap,WOOD)
def sandal(p,at,turn):
    # The pair is separated in time. See ShoesOff in october.py.
    p.start(at,turn)
    p.slab(.0,.0,.0,.116,.046,.236,"897453",PAINT,.053,.011)
    p.slab(.0,.017,.0,.117,.021,.234,"739681",PAINT,.051,.009)
    for z in [-.038,.018,.068]:
        p.pipe([(-.054,.023,z),(-.048,.067,z),(.0,.083,z),(.044,.071,z),(.058,.021,z)],.012,"aac096",PAINT,6)
    p.pipe([(-.043,.051,-.041),(-.047,.073,-.092),(.0,.079,-.108),(.044,.075,-.101),(.037,.07,-.035)],.012,"779987",PAINT,6)
    p.box(-.049,.068,-.043,.014,.022,.036,"b57537",METAL)
    p.start()

def bench(p,x,z,w=1.52):
    table(p,x,z,w,.304,.462,log,"8c6340")
    for i in [-1,1]:
        for j in [-1,1]:rod(p,x+i*(w/2-.143),.458,z+.076*j,.012,.008,ash,METAL,6)
def vat(p,x,z,y=.0,c="3d352d",s=1.):
    levels=[(h*s,r*s) for h,r in [(0,.245),(.052,.268),(.512,.362),(.655,.348),(.692,.379),(.741,.374),(.745,.345),(.726,.326),(.684,.322),(.393,.311)]]
    lathe(p,x,y,z,levels,c,PAINT,16)
    for h,r in [(.091,.279),(.486,.359),(.598,.36),(.701,.38)]:
        brass_ring(p,(x,y+h*s,z),r*s,.009*s,oil,METAL,16)
    rod(p,x,y+.509*s,z,.318*s,.018*s,"34342c",PAINT,16)
def bowl(p,x,y,z,s=1.,what=milk):
    lathe(p,x,y,z,[(0,.05*s),(.022*s,.052*s),(.068*s,.101*s),(.098*s,.109*s),(.103*s,.095*s),(.049*s,.087*s)],milk,PAINT,18)
    brass_ring(p,(x,y+.1*s,z),.102*s,.006*s,"344b52",PAINT,18)
    rod(p,x,y+.069*s,z,.093*s,.006*s,what,PAINT,18)
def storefront(p,x,w,c,door,sign):
    d=6.7
    z=-3.31
    p.box(x,-.048,z,w,.11,d,"695f55",WALL)
    p.box(x,1.608,-6.61,w,3.216,.238,c,WALL)
    p.box(x,.521,-6.477,w,1.046,.063,shade,WALL)
    window(p,x-1.32,1.94,-6.443,2.19,1.451,c=dark)
    p.box(x,3.21,z,w,.132,d,"725843",WOOD)
    for i in range(8):p.box(x-w/2+.395+i*(w-.79)/7,3.055,z,.113,.209,d+.197,dark,WOOD)
    for a in [-1,1]:
        xx=x+a*w/2
        p.box(xx,1.628,z,.17,3.241,d,c,WALL)
        p.box(xx-a*.088,.507,z,.032,1.02,d,pick(["6f6458","64584c"]),WALL)
        start,end=sorted([xx,door+a*1.115])
        mid=(start+end)*.5
        length=end-start
        p.box(mid,1.58,-.03,length,3.218,.186,c,WALL)
        masonry(p,mid,-.009,length,.624)
        window(p,mid,1.7,.075,length-.356,1.66,4 if length>2 else 3)
        p.box(door+a*1.096,1.288,.037,.139,2.589,.27,dark,WOOD)
        p.box(door+a*1.197,1.441,.118,.163,1.337,.032,red,PAPER,(0,0,a*.005))
        for j in range(9):p.box(door+a*1.194,.872+j*.143,.139,u(.061,.1),.047,.015,oil,PAINT,(0,0,u(-.82,.74)))
        p.box(door+a*1.056,1.174,-.658,.071,2.341,1.443,log,WOOD,(0,u(-.048,.045),0))
    p.box(x,2.812,.157,w-.325,.689,.196,dark,WOOD)
    p.box(x,2.823,.277,w-.459,.608,.061,sign,WOOD)
    for j in [-1,1]:p.box(x,2.821+j*.254,.316,w-.578,.016,.011,sand,WOOD)
    gable(p,x,z,w,d)
    ceiling(p,x+.05,-2.778,2.37)
    ceiling(p,x-1.97,-4.913,2.31)
def sack(p,x,y,z):
    oval(p,(x,y+.21,z),(.237,.295,.224),pick(["937957","ac8859","85704e"]),FABRIC,n=8,h=5,rough=.072)
    rod(p,x,y+.391,z,.115,.129,cloth,FABRIC,9,.041)
    brass_ring(p,(x,y+.452,z),.089,.013,"694d37",FABRIC,12)

def muslin(x0=-10.37,z0=-2.785):
    # Four corner ties sag towards one wet point under the cantilever.
    p=Part("CheeseCloth")
    for a in [-1,1]:
        p.rod((-.526,-.124,a*.422),(.526,-.124,a*.422),.022,wood,WOOD)
        for b in [-1,1]:
            p.rod((.024*b,-.02,.023*a),(.492*b,-.129,.422*a),.009,"897053",FABRIC,5)
            p.rod((.493*b,-.124,.421*a),(.493*b,-.124,-.421*a),.015,wood,WOOD,6)
            rod(p,.48*b,-.177,.413*a,.048,.058,sand,FABRIC,7,.034)
    n=12
    for side in range(4):
        def grid(i,j):
            q=i/n*2.-1.
            t=(j/n)
            a=(.479+.019*cos(q*19.))*q
            sag=1.-q*q
            x=a*t
            z=(.422-.063*sag+.013*cos(q*29.+t))*t
            y=-1.182+(.967-.37*sag)*t**1.91+.049*t+.01*sin(t*7.-q*9.)*t
            if side%2:x,z=z/.422*.48,-a*.862*t
            if side>1:x,z=-x,-z
            return x,y,z
        pts=[grid(i,j) for j in range(n+1) for i in range(n+1)]
        fs=[]
        for j in range(n):
            for i in range(n):
                a=j*(n+1)+i
                fs.append((a,a+1,a+n+2,a+n+1))
        p.add(pts,fs,"d4c9a9",FABRIC,True)
        p.pipe([grid(i,n) for i in range(n+1)],.009,sand,FABRIC,5)
        for i in [2,4,10]:
            p.pipe([grid(i,j) for j in range(3,n+1)],.005,"eddfbf",FABRIC,5)
    rod(p,0,-.761,0,.361,.065,"ded0a3",PAINT,22,.39)
    p.finish((x0,2.387,z0))
    p=Part("BlueChina")
    lathe(p,0,0,0,[(0,.063),(.018,.067),(.024,.071),(.056,.121),(.107,.146),(.131,.148),(.137,.14),(.098,.13),(.042,.075),(.036,.001)],"d8d6c2",PAINT,26)
    for h,r in [(.13,.146),(.104,.145),(.031,.081)]:brass_ring(p,(0,h,0),r,.004,inkblue,PAINT,26)
    for i in range(9):
        a=i*tau/9
        x,z=.13*sin(a),.13*cos(a)
        for b in [-.5,.5]:
            p.rod((x,.067,z),(x+.018*sin(a+b),.092,z+.018*cos(a+b)),.006,"43597a",PAINT,6,.009)
    p.finish((x0,.649,z0))
    p=Part("MilkInside")
    rod(p,0,-.008,0,.135,.008,powder,PAINT,28)
    p.finish((x0,.718,z0))

def bean_house():
    p=Part("BeanHouse")
    storefront(p,-9.462,7.55,"baae94",-9.38,"d4c39a")
    for x in [-11.492,-9.248]:
        p.box(x,1.257,-2.785,.136,2.495,.139,log,WOOD)
        p.box(x,.146,-2.785,.278,.24,.429,shade,WALL)
        p.rod((x+.0,2.062,-2.79),(x+(.397 if x<-10 else -.397),2.491,-2.785),.041,wood,WOOD)
    p.box(-10.37,2.509,-2.785,2.79,.139,.146,dark,WOOD)
    p.box(-10.37,2.429,-2.785,.121,.171,.09,ink,METAL)
    table(p,-10.37,-2.785,2.178,1.086,.579)
    p.slab(-10.37,.613,-2.785,1.977,.07,.754,sand,WOOD,.032,.008)
    for side in [-1,1]:
        p.box(-10.37,.656,-2.785+side*.36,1.974,.043,.031,wood,WOOD)
        for i in range(8):
            p.box(-11.14+i*.224,.604,-2.785+side*.427,.187,.017,.204,log,WOOD)
    for i in range(19):
        a=u(-.815,.81)
        p.box(-10.37+a,.6486,-2.785+u(-.283,.283),u(.028,.14),.001,.006,pick([wood,"9c764e","c3a583"]),WOOD,u(-.164,.164))
    # Woven imprint in pressed curds in two vats along the right-hand wall.
    for i in range(3):
        x=-6.498
        z=-1.496-i*1.215
        vat(p,x,z,c=["41382f","383536","534136"][i],s=1.446)
        rod(p,x,.857,z,.476,.026,"665c42",PAINT,22)
        for j in range(3 if i!=1 else 4):
            xx=x+.297*(j%2-.5)
            zz=z+.297*(j//2-.5)
            p.slab(xx,.94,zz,.28,.165,.28,powder,PAINT,.016,.008)
            for n in range(14):
                p.box(xx-.117+n*.018,1.023,zz,.002,.001,.261,"dccca5",FABRIC)
                if n%2:p.box(xx,1.0235,zz-.117+n*.018,.255,.001,.003,"e0cfa9",FABRIC)
    table(p,-7.43,-5.5,2.866,1.257,.76)
    for i in range(6):
        p.box(-7.308,.801+.053*i,-5.517,1.272,.046,.763,wood if i%2 else sand,WOOD)
    wind_up(p,(-8.248,.762,-5.145),.176,16*60+11)
    cup(p,-6.291,.763,-5.333)
    thermos(p,-6.291,.762,-5.699,rose)
    for j in range(5):sack(p,-8.823-j*.563,.0,-5.935)
    # Raised plaster stove and worn ladle.
    p.box(-12.21,.39,-5.331,1.662,.793,1.57,ash,WALL)
    p.box(-12.21,.331,-4.542,.65,.421,.045,black,METAL)
    p.box(-12.21,.294,-4.511,.426,.129,.015,"9c4e2d",LAMP)
    rod(p,-12.456,.812,-5.918,.158,4.231,"4f4b43",METAL,12)
    lathe(p,-12.21,.785,-5.261,[(0,.557),(.107,.685),(.109,.617),(.037,.513)],"323937",METAL,32)
    rod(p,-12.21,.817,-5.261,.579,.015,milk,PAINT,27)
    p.rod((-12.434,.857,-5.484),(-11.637,1.166,-4.745),.024,sand,WOOD,10)
    p.finish()
    muslin()

def moon(p,x,y,z,r=.088,h=.059,c="bf742e",top="d49b4d",detail=False):
    n=40 if detail else 20
    pts=[]
    faces=[]
    for k,(a,t) in enumerate([(0,.94),(.23,1.),(.806,.99),(1.,.894)]):
        for i in range(n):
            q=tau*i/n
            radius=r*t*(1. if i%2 else .901)
            pts.append((x+sin(q)*radius,y+a*h,z+cos(q)*radius))
            if k:
                l=(k-1)*n+i
                b=(k-1)*n+(i+1)%n
                faces.append((l,b,b+n,l+n))
    p.add(pts,faces,c,PAINT)
    rod(p,x,y+.91*h,z,r*.812,h*.09,top,PAINT,24 if detail else 10)
    if detail:
        for m in [.62,.73]:
            brass_ring(p,(x,y+h,z),m*r,.003,"975429",PAINT,32)
    else:
        rod(p,x,y+h,z,.43*r,.002,c,PAINT,6)
def cakes():
    p=Part("IronTrays")
    storefront(p,-1.641,7.31,"b5a07f",-2.596,red)
    table(p,-2.56,-2.912,3.199,1.147,.799,"47504e","8e9184")
    p.slab(-2.56,.836,-2.812,1.711,.071,.831,"bc8c5e",WOOD,.04,.011)
    for i in range(62):
        x,z=u(-3.245,-1.852),u(-3.155,-2.489)
        p.box(x,.872,z,u(.01,.065),.0018,.006,pick(["ceb085","b49767","f3e1b6"]),PAPER,u(-1.,1.))
    bowl(p,-3.753,.799,-2.897,2.13,"9d5b31")
    for j in range(28):
        x,z=u(-.14,.14),u(-.14,.14)
        oval(p,(-3.753+x,.966+u(-.004,.02),-2.897+z),(.031,.026,.018),pick([sand,"d4aa66","633432","93703c","b05935"]),n=6,h=3)
    oval(p,(-1.429,.863,-2.82),(.229,.079,.177),"dcc38d",h=6,rough=.09)
    p.rod((-1.669,.849,-3.149),(-1.066,.849,-3.22),.054,wood,WOOD,10)
    # The same test press as outside. Four molds on the table, the fifth moves.
    for i in range(4):
        x=-3.12+.374*i
        p.slab(x,.897,-3.064,.261,.048,.223,log,WOOD,.057,.009)
        rod(p,x,.919,-3.064,.082,.009,shade,PAINT,13)
        p.rod((x,.894,-3.1),(x,.9,-3.317),.036,wood,WOOD)
    # Oven, controls and display trays.
    p.box(-3.582,1.105,-5.709,2.512,2.2,1.353,"6f746f",METAL)
    for i in range(4):
        y=.42+.464*i
        p.slab(-3.692,y,-4.991,1.947,.386,.147,"353d3c",METAL,.05,.019)
        p.box(-3.701,y,-4.912,1.743,.266,.009,"493533",PAINT)
        for j in range(6):p.box(-3.701,y-.077+.03*j,-4.905,1.567,.013,.01,"905437" if i<3 else "5c4941",PAINT)
        p.rod((-4.682,y+.126,-4.834),(-2.719,y+.126,-4.834),.039,dark,WOOD,8)
        for k in range(2):
            p.rod((-2.514,y+k*.173,-5.04),(-2.514,y+k*.173,-4.942),.061,red if k else black,PAINT,9)
    table(p,.591,-3.36,1.492,4.334,.795,ash,ink)
    for j in range(3):
        z=-4.722+j*1.3
        p.slab(.637,.823,z,1.221,.054,1.12,"777565",METAL,.043,.012)
        for a in range(5):
            for b in range(5 if j!=2 else 3):
                moon(p,.203+.211*a,.857,z+.207*(b-2),.089,.063)
    for j in range(4):sack(p,-.463+j*.55,.0,-5.946)
    p.finish()
    p=Part("Dough")
    oval(p,(0,.052,.0),(.143,.101,.141),"e1c78e",n=18,h=8,rough=.028)
    p.finish((-2.56,.873,-2.631))
    p=Part("MoonPress")
    p.slab(0,.042,0,.391,.087,.391,log,WOOD,.111,.014)
    rod(p,0,.079,0,.105,.116,wood,WOOD,16,.064)
    p.rod((-.172,.192,0),(.172,.192,0),.044,"8d4c32",WOOD,14)
    p.finish((-2.56,1.043,-2.631))
    p=Part("NewCake")
    moon(p,0,0,0,.171,.099,detail=True)
    p.finish((-2.56,.874,-2.631))

def cactus(p,x,y,z,s=1.):
    lathe(p,x,y,z,[(0,.116*s),(.21*s,.16*s),(.215*s,.18*s),(.24*s,.18*s),(.244*s,.15*s)],"995f44",WALL,14)
    rod(p,x,y+.198*s,z,.152*s,.028*s,oil,WALL,12)
    for dx,dy,dz,w,h,a in [(.0,.35,.0,.087,.161,-.09),(.115,.51,-.044,.076,.132,-.726),(-.102,.494,.0,.071,.126,.712),(.204,.647,-.037,.054,.101,-.322),(-.012,.642,-.012,.064,.127,.105)]:
        at=V((x+dx*s,y+dy*s,z+dz*s))
        oval(p,at,(w*s,h*s,.039*s),"62804a" if h>.14 else "719051",FOLIAGE,(0,0,a),n=9,h=6)
        for i in range(4):
            for side in [-1,1]:
                pt=at+rotation((.0,.0,a))@V((side*w*.431*s,(i-1.5)*h*.432*s,.029*s))
                p.rod(pt,pt+V((.004*s,.008*s,.009*s)),.005*s,"d0be76",PAINT,5,.002*s)
    # Two living flowers, then a third sewn from a coat lining.
    for i,j in [(.232,.736),(-.021,.749)]:
        for m in range(9):
            a=m*tau/9
            oval(p,(x+(i+.031*sin(a))*s,y+(j+.032*cos(a))*s,z+.003*s),(.019*s,.033*s,.019*s),pick(["c06236","e78c52"]),FOLIAGE,(.3,.0,-a),n=7,h=4)
        oval(p,(x+i*s,y+j*s,z+.016*s),(.028*s,.026*s,.027*s),"ecb656",PAINT,n=8,h=4)
    q=Part("ClothFlower")
    for m in range(6):
        a=m*tau/6
        oval(q,(.035*sin(a),.071+.035*cos(a),.014),(.028,.037,.008),pick(["c05247","b24a34","b55441"]),FABRIC,(.0,.0,-a),n=9,h=4,rough=.074)
        for j in range(3):
            b=a-.246+j*.211
            q.rod((.058*sin(b),.071+.058*cos(b),.022),(.058*sin(b+.11),.071+.058*cos(b+.11),.022),.0014,"f7c58a",FABRIC,5)
    oval(q,(0,.071,.028),(.019,.018,.009),"e0b067",FABRIC,h=4)
    q.pipe([(-.014,.028,.027),(-.006,-.038,.029),(.004,-.042,.029),(.008,.026,.029)],.0031,"c8bca4",METAL)
    q.box(-.002,.027,.027,.027,.014,.009,"72604a",METAL)
    q.finish((x-.162*s,y+.554*s,z+.041*s))
def pumpkin(p,x,z,s=.22,c="a4833a"):
    for j in range(9):
        a=j*tau/9
        oval(p,(x+s*.481*sin(a),s*.642,z+s*.481*cos(a)),(s*.432,s*.653,s*.421),c,FOLIAGE,n=6,h=4)
    p.rod((x,s*1.11,z),(x+.044,s*1.535,z),.022,"666532",WOOD,6,.014)
def clinic():
    p=Part("Wednesday")
    # Open courtyard. A gate and a paper notice board set back from the road.
    p.box(7.125,-.055,-4.275,8.36,.128,8.44,"8e7b66",ROAD)
    for x,w in [(4.096,2.583),(9.703,3.352)]:
        p.box(x,.967,.07,w,1.973,.251,wall,WALL)
        flake(p,x,1.297,.213,w,1.131,22,peel)
        masonry(p,x,.119,w,.841)
        p.box(x,1.943,.127,w+.148,.195,.421,ash,WALL)
        for j in range(round(w/.185)):p.box(x-w/2+.111+.184*j,2.057,.117,.173,.061,.472,pick(roof),ROAD,(.129,0,0))
    for s in [-1,1]:
        p.box(6.726+s*4.141,1.015,-4.229,.252,2.11,8.853,wall,WALL)
        p.box(6.726+s*4.127,2.039,-4.229,.349,.177,8.931,ash,WALL)
        p.box(6.726+s*1.38,1.264,.0,.364,2.562,.384,wood,WOOD)
        p.box(6.726+s*1.38,.348,.0,.509,.712,.491,ash,ROAD)
        p.box(6.726+s*1.38,1.318,.211,.221,1.014,.049,red,PAPER)
    p.box(6.726,2.632,.0,3.79,.324,1.356,log,WOOD)
    p.box(6.726,2.673,.697,1.974,.498,.07,"553b32",WOOD)
    gable(p,6.726,.0,3.615,1.421,2.927)
    for x in [5.35,8.072]:
        rod(p,x,2.291,.691,.012,.411,black,METAL,6)
        oval(p,(x,2.094,.691),(.224,.254,.22),"ac4232",PAPER,n=13,h=7)
        for side in [-1,1]:rod(p,x,2.081+.224*side,.691,.108,.053,log,WOOD)
        rod(p,x,1.68,.691,.024,.168,gold,FABRIC,8)
    x=6.739
    p.box(x,1.653,-8.391,8.154,3.385,.326,"7a694f",WALL)
    p.box(x,3.311,-6.192,8.233,.149,4.571,log,WOOD)
    gable(p,x,-6.29,8.122,4.409,3.393)
    for s in [-1,1]:
        p.box(x+s*4.047,1.624,-6.233,.207,3.341,4.461,"ac9b7a",WALL)
        m=x+s*2.71
        p.box(m,1.591,-4.118,2.794,3.206,.244,"bfad85",WALL)
        window(p,m,1.672,-3.948,2.461,1.548,c="745842")
        masonry(p,m,-4.047,2.795,.604)
        p.box(x+s*1.346,1.377,-4.,.174,2.741,.318,dark,WOOD)
    p.box(x,2.975,-4.,2.711,.623,.263,dark,WOOD)
    ceiling(p,6.603,-6.617,2.511)
    # Label drawers. A handful left ajar, each with a brass pull.
    x=8.631
    p.box(x,1.463,-7.824,3.867,2.894,.558,dark,WOOD)
    for j in range(8):
        for k in range(7):
            xx=x+(j-3.5)*.464
            yy=.221+.384*k
            z=-7.476+(.181 if (j,k) in [(1,2),(4,3),(6,0),(2,5)] else .0)
            p.box(xx,yy,z-.122,.449,.358,.325,pick(["724935","855939","8e5e40","79513d"]),WOOD)
            p.box(xx,yy+.055,z+.046,.24,.111,.02,"c1a671",PAPER)
            p.rod((xx-.061,yy-.062,z+.048),(xx+.061,yy-.062,z+.048),.018,gold,METAL,6)
    # Pennants overlap, as gifts accumulated on the wall.
    for i in range(7):
        x=3.113+i*.56
        h=[2.48,2.62,2.13,2.33,2.47,2.51,2.74][i]
        z=-8.126+i*.068
        height=1.781 if i==2 else 1.478
        hue=pick([red,"922f2a","993c2a"])
        p.box(x,h-height/2,z,.686,height,.018,hue,FABRIC)
        p.rod((x-.398,h,z),(x+.398,h,z),.017,gold,WOOD)
        for j in [-1,1]:p.box(x+.31*j,h-height/2,z+.015,.017,height-.024,.01,gold,FABRIC)
        for j in range(2):p.box(x,h-height+.014+j*.056,z+.015,.622,.01,.01,gold,FABRIC)
        for j in range(33):
            a=x-.325+j*.02
            b=h-height
            if i==2 and 12<=j<=21:
                p.pipe([(a,b,z),(x+.029*sin(j),b-.044,z+.013),(x+.021*cos(j),b-.063,z+.028),(x+.012*sin(j),b-.09,z+.057),(a-.021,b-.143,z+.072)],.006,gold,FABRIC,4)
            else:p.rod((a,b,z),(a+.008*cos(j),b-u(.062,.096),z+.009*sin(j)),.006,gold,FABRIC,4,.009)
    table(p,6.558,-6.467,2.469,.856,.837,log,"7f4831")
    thermos(p,5.671,.84,-6.554,red)
    cup(p,6.017,.84,-6.223)
    for i in range(7):
        p.box(6.514,.842+i*.009,-6.46,.224,.009,.306,pick([milk,"b2aa86"]),PAPER,u(-.171,.049))
    for i in range(3):
        p.slab(7.274,.856+.043*i,-6.52,.337,.044,.211,"b28b55",PAPER,.021,.004)
    for j in range(2):p.box(7.194+j*.143,.968,-6.52,.005,.005,.213,red,FABRIC)
    bench(p,4.12,-5.137,1.774)
    # Leave the toe out in the half-light, clear of the player's feet.
    sandal(p,(4.654,.035,-5.472),2.76)
    p.box(4.642,.311,-5.226,.143,.009,.073,"e1c99f",PAPER)
    p.pipe([(4.68,.33,-5.23),(4.672,.103,-5.236),(4.598,.046,-5.319),(4.655,.082,-5.398)],.005,"b85c40",FABRIC,6)
    bench(p,9.274,-4.979,1.857)
    table(p,8.97,-2.583,2.078,.827,.747)
    cactus(p,9.535,.749,-2.638,.942)
    p.box(8.597,1.139,-2.623,1.027,.78,.08,log,WOOD)
    p.box(8.597,1.139,-2.574,.957,.711,.036,"283b37",PAINT)
    p.box(8.597,.779,-2.521,.957,.036,.118,wood,WOOD)
    p.box(8.687,.806,-2.502,.067,.013,.013,milk,PAPER,.246)
    # Foam boxes, cucumbers, tomatoes, pumpkins and a spill of coal.
    for j in range(3):
        x=3.514
        z=-.76-j*1.037
        p.slab(x,.172,z,.66,.303,.87,"ccc5a6",FABRIC,.031,.016)
        p.box(x,.324,z,.594,.017,.817,dark,ROAD)
        rod(p,x,.33,z,.019,1.581,wood,WOOD,6)
        for k in range(16):
            a=k*2.399+j*.53
            y=.383+k*.078
            blade(p,(x,y,z),a,.103,.387,.119,.045,pick(greens))
            if k%3==0:
                oval(p,(x+cos(a)*.191,y,z+sin(a)*.181),(.033,.121,.035) if j else (.078,.063,.076),pick(greens) if j else pick([rose,"bd6842"]),FOLIAGE,n=7,h=4)
    for j in range(4):pumpkin(p,4.162+j*.32,-3.272,u(.147,.226),pick(["ab873d","54633f"]))
    for j in range(44):oval(p,(u(9.906,10.562),u(.053,.401),u(-1.621,-.311)),(.166,.181,.18),pick(["292b29","363838","454849"]),ROAD,n=5,h=3,rough=.211,smooth=False)
    p.finish()

def street():
    p=Part("TheLongStreet")
    p.box(0,-.149,2.484,167,.246,26.991,"817662",ROAD)
    p.box(0,-.06,4.813,158,.118,6.164,"67665e",ROAD)
    for z in [.881,8.749]:
        for i in range(66):
            x=-25+i*.816
            p.box(x,-.057,z,.805,.111,1.733,pick(["958e7e","877e6c","887c67","908471"]),ROAD)
    for i in range(27):
        x=-34.72+i*2.816
        p.box(x,.003,4.572,1.441,.007,.073,"b8a972",ROAD)
    for i in range(190):
        p.box(u(-17.,17.),.005,u(1.857,7.671),u(.063,.654),.003,u(.012,.096),pick(["636057","77715f","706b5f","615d57"]),ROAD,u(-.22,.21))
    # Bridge approaches. Only a few spans belong to the playable street.
    for s in [-1,1]:
        for z in [1.873,7.56]:
            for j in range(15):
                x=(14.427+j*1.73)*s
                p.box(x,.715,z,.278,1.544,.247,"979185",WALL)
                p.box(x,1.462,z,.318,.121,.312,shade,WALL)
                for h in [.282,.898,1.341]:
                    p.rod((x,h,z),(x+1.732*s,h,z),.061,inkblue,METAL,8)
        for i in range(8):
            x=s*(16.437+6.202*i)
            h=u(2.741,5.477)
            p.box(x,h/2,-4.11,6.149,h,6.741,pick(peel),WALL)
            gable(p,x,-4.11,6.149,6.741,h,True)
            window(p,x-1.222,1.516,-.712,2.409,1.336)
            p.box(x+1.452,1.14,-.719,1.782,2.32,.1,pick([ink,sage,wood]),WOOD)
    # The opening faces the grain dormitory and the passage in FlourYard08.
    for i in range(-5,6):
        if i in (-1,0,1):continue
        x=i*6.02+.662
        h=u(3.,5.917)
        p.box(x,h/2,13.021,5.973,h,5.89,pick(peel),WALL)
        gable(p,x,13.021,5.981,5.891,h,True)
        p.start((x,0,10.067),pi)
        for k in [-1,1]:window(p,k*1.768,1.469,.0,1.744,1.387)
        p.box(0,1.164,.055,1.433,2.332,.123,pick([ink,sage,wood]),WOOD)
        if h>4.337:window(p,0,3.461,.0,4.157,1.278,n=8)
        if i%2:
            for j in range(14):
                p.box(-2.606+.4*j,2.512,.862,.406,.066,2.07,red if j%2 else milk,FABRIC,(.198,0,0))
                p.box(-2.606+.4*j,2.214,1.857,.406,.218,.029,red if j%2 else milk,FABRIC)
        p.start()
    for i,x in enumerate([-22.3,-13.814,-5.52,2.42,11.708,21.861,37.981]):
        z=1.093
        rod(p,x,.0,z,.156,7.671,"746f60",WALL,9,.083)
        rod(p,x,.001,z,.162,.946,"a9a488",WALL,9,.158)
        for y in [5.715,6.926]:
            p.box(x,y,z,.081,.116,2.43,oil,METAL)
            for d in [-.93,-.28,.8]:
                rod(p,x,y+.06,z+d,.072,.25,"82765d",PAINT,8)
                if i:wire(p,(last,y+.28,z+d),(x,y+.28,z+d),u(.287,.596))
        p.box(x,2.12,z+.118,.181,.615,.035,pick([milk,sage,red]),PAPER)
        if i in [1,4]:
            p.rod((x,4.61,z),(x,5.208,z+1.65),.038,ash,METAL,9)
            p.slab(x,5.198,z+1.641,.412,.128,.763,"51616a",METAL,.137,.036)
            p.slab(x,5.119,z+1.641,.333,.051,.645,"cab483",PAINT,.112,.021)
        last=x
    for i,x in enumerate([-21.679,-14.477,-6.486,1.551,12.824,26.082]):
        locust(p,(x,.0,u(.694,1.44)),135+i)
    for i in range(9):
        x=-19.673+5.274*i
        if -8.<x<9.:continue
        locust(p,(x,0,u(8.,8.732)),25+i)
        road_bike(p,(x+1.351,.0,8.719),u(-.285,.246))
    tricycle(p,(11.746,.0,3.093),-.219,1)
    p.start((11.746,.0,3.093),-.219)
    for i in range(3):sack(p,-.703+i*.395,.604,-.238)
    p.box(-.423,.66,.27,.914,.131,.381,wood,WOOD)
    p.start()
    bench(p,-7.341,.497,1.671)
    bench(p,.483,.471,1.924)
    road_bike(p,(-11.627,.0,.606),-.075)
    road_bike(p,(-4.815,.0,.487),.172)
    for x,z in [(-.534,.71),(1.782,.317),(-13.029,.469)]:plant(p,x,.0,z,.226)
    for i in range(26):
        a=tau*i/26
        oval(p,(cos(a)*u(58,79),-6.,sin(a)*u(49,61)),(u(13,31),u(12,25),u(14,24)),pick(["48594f","616958","455c52","5c7063"]),ROAD,h=6,n=12,rough=.135)
    for i in range(7):
        p.box(i*8-24,2.97,-15,6.28,6.1,6.12,pick(peel),WALL)
        gable(p,i*8-24,-15,6.289,6.158,6.,True)
    p.finish()

if __name__=="__main__":
    clear()
    street()
    clinic()
    cakes()
    bean_house()
    output("TownStrip08",(-13.18,1.541,4.849),(-6.9,1.402,1.296))
