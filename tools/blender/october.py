"""A child's October, seen from the edge of the field. The stream,
potato rows and the three lines of hills share the horizon below the sycamores.
Run from Blender. Coordinates and pivots are in scripts/world/terrace.gd.
"""
from pathlib import Path
from random import Random
from math import sqrt
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import blade,oval
from hillside import quilt
from north_window import thermos
from lanes import road_bike,tricycle
from town_strip import sack,bench,bowl
rng=Random(19941009)
u=rng.uniform
pick=rng.choice
soil=["947654","937453","937554","92704f","927350","987959","967457"]
clod=["967353","805b40","9f744f","8b6340","a57550"]
leaf=["6b7341","7f7b45","9e7a3c","656436","827442","af823e"]
hay=["b89159","bf9955","a8804b","c19a64"]
stone=["897767","746652","675743","948374","635b4f","746656"]
sand="bb9363"
earth="805c41"
green="62743c"
coal="403a33"
jacket="675d4e"
heart="f1c979"
twig="5e422d"
cream="e1cd98"
tint="b76b37"
bladegrey="646653"
main=(-3.61,0.,1.644)
fire=(-7.555,0.,-4.655)
berry=(4.478,.0,-3.184)
cart=(1.43,.0,-8.378)
def poplar(p,x,y,z,size=1.,fine=True):
    # Light falls through the gaps down the middle. Leave some branches bare.
    p.start((x,y,z),u(-.4,.4))
    crown=V((u(-.455,.455),size*u(6.37,8.41),u(-.44,.358)))
    trunk=[(0,-.25,0),(-.11,size*1.43,.046),(.129,size*3.76,.076),crown]
    p.pipe(trunk,[.255*size,.187*size,.102*size,.04*size],pick(["534838","493d2c","5e5441"]),WOOD,8)
    for i in range(11 if fine else 7):
        k=i/(11 if fine else 7)
        a=i*2.387+z
        h=crown.y*(.26+.731*k)
        w=size*u(.61,1.64)*(1.-k*.57)
        n=V((w*cos(a),h+size*u(.78,1.6),w*sin(a)))
        m=V((n.x*.52,h+.11,n.z*.47))
        p.pipe([(.0,h-.39*size,.0),m,n],[.067*size,.043*size,.016*size],"514132",WOOD,5)
        for j in range(3 if fine else 1):
            off=V((u(-.42,.42),u(-.03,1.),u(-.42,.42)))*size
            if fine:p.rod(n-V((0,.196,.0)),n+off,.021*size,twig,WOOD,5,.008)
            oval(p,off+n,(.566*size,.811*size,.512*size),pick(leaf),FOLIAGE,n=7,h=4,rough=.45,smooth=False)
            if fine:
                for b in range(6):
                    a=2.398*b+i
                    spot=off+n+size*V((.451*cos(a),.441*sin(a*1.414),.441*sin(a)))
                    oval(p,spot,(.263*size,.302*size,.293*size),pick(leaf),FOLIAGE,n=5,h=3,rough=.285,smooth=False)
    p.start()

def horizon():
    p=Part("DistantHarvest")
    for j,(d,y,palette) in enumerate([(58,4.,["797047","706a44","766d48"]),(107,21.,["827666","887c67","7f7563"]),(206,44.,["676e74","636e74","667077"])]):
        n=142
        def section(k):
            pts=[]
            for i in range(n+1):
                a=tau*i/n
                r=d*(k*.256+.61+.078*sin(4*a+k*.37+.233*j)+.041*sin(a*8.))
                wave=(.066*cos(5*a+j*1.23)-.031*sin(12*a-k*.56)+.011*cos(29*a+.77*k))
                hill=(y+wave*d)
                if j==0:hill-=.01*d
                pts.append((r*cos(a),[-13.5,hill*.34-3.,hill,hill-3.][k],r*sin(a)))
            return pts
        quilt(p,[section(k) for k in range(4)],palette)
    # Orchard, house roofs and pale stubble terraces in the low ground.
    for i in range(43):
        a=i*2.399
        x,z=cos(a)*u(18.,48.),sin(a)*u(20.,47.)
        p.start((x,-4.65,z),a)
        for j in range(5):
            w=u(3.71,9.25);y=.457*j
            p.box(.0,y,-j*2.351,w,1.244,3.52,pick(["ab8854","a28f58","877842","837249","8b7049"]),ROAD)
    p.start()
    for i in range(18):
        x,z=6.85+(i%5)*5.723+u(-1.1,1.1),-18.747-(i//5)*5.334
        h=u(.67,2.42)
        p.box(x,h-1.53,z,4.81,3.132,3.67,pick(["a88e74","9a755e","ad8667","a38f6c"]),WALL)
        for side in [-1,1]:
            p.box(x,h+.447,z+side*.935,5.364,.236,2.43,pick(["504942","615548","715a4c"]),WALL,(side*.471,0,0))
        for j in [-1,1]:
            p.box(x+j*1.143,h-1.08,z+1.849,1.199,1.196,.037,"433f37",WOOD)
        p.box(x+1.516,h+1.,z-.548,.346,1.722,.431,"774c37",WALL)
        if i%3==0:poplar(p,x-2.49,h-2.45,z+1.433,.756,False)
    # Fine wires across the valley. One stationary bird.
    for j in range(6):
        x,z=-22.3+j*11.,-10.5-j*1.55
        p.rod((x,-2.6,z),(x,4.585,z),.133,"746752",WALL,9,.091)
        p.box(x,4.32,z,.164,.161,1.41,"60513b",WOOD)
        for k in [-.583,0.,.583]:
            p.rod((x,4.368,z+k),(x,4.611,z+k),.058,"9d9983",PAINT)
            if j:
                p.pipe([(x-11*t/10,4.61-.41*sin(pi*t/10),z+k+1.55*t/10) for t in range(11)],.013,"332f2b",METAL,5)
    oval(p,(-.3,4.78,-13.63),(.135,.105,.07),"393730",rot=(0,0,.48))
    oval(p,(-.207,4.844,-13.61),(.065,.059,.052),"393730")
    p.finish()

def wall(p,x,y,z,n,step,turn=0.):
    p.start((x,y,z),turn)
    for j in range(n):
        if x==-10.773 and 20<=j<=24:continue  # Gap below the hill path.
        d=u(.238,.513)
        for k in range(2):
            oval(p,(j*step+k*.113,d*(.7+k*1.19)-.126,u(-.16,.16)),(step*.721,d*.831,d*1.07),pick(stone),ROAD,rot=(u(-.18,.18),u(-.22,.22),u(-.13,.13)),n=6,h=4,rough=.24,smooth=False)
    p.start()

def grass(p,at):
    c=V(at)
    for j in range(7):
        a=2.391*j+u(-.17,.17)
        r=u(.078,.268)
        blade(p,c,a,u(.014,.032),r,r*.69,u(.045,.376),pick(hay+leaf))

def ground():
    p=Part("FootOfTheHill")
    p.box(-1.,-.253,.0,20.21,.496,21.182,"896845",ROAD)
    for j in range(3):
        for k in range(2):
            a=-14.+7.794*j
            b=-11.+11.*k
            rows=[]
            for z in range(17):
                row=[]
                for x in range(15):
                    jiggle=.206 if x!=0 and x!=14 else .0
                    dz=.256 if z!=0 and z!=16 else .0
                    left=a+.556714*x+u(-jiggle,jiggle)
                    top=b+z*.6875+u(-dz,dz)
                    row.append((left,u(-.023,.023),top))
                rows.append(row)
            quilt(p,rows,soil)
    # Footpaths between fields. A pebble edge instead of a painted line.
    for i in range(1331):
        x=u(-10.91,9.1)
        z=u(-10.53,10.94)
        tone=pick(stone+hay+clod)
        if i%4:
            r=u(.023,.102)
            p.add([(x,.024,z),(x-.01,.025,z+.016),(x+.31*r,.024,z+.464*r),(x+.63*r,.022,z+.003)],[(0,1,2,3)],tone,ROAD)
        elif i%8:
            oval(p,(x,.013,z),(u(.021,.11),u(.013,.057),u(.021,.125)),tone,ROAD,n=5,h=3,rough=.376,smooth=False)
        elif abs(x-1.22)>1.64 and not (-4.816<x< -2.47 and .254<z<3.199):grass(p,(x,0,z))
    wall(p,-10.909,0.,-9.92,18,.558)
    wall(p,3.344,0.,-9.916,13,.494)
    wall(p,-10.89,0.,10.007,36,.553)
    wall(p,-10.773,0.,-9.68,34,.57,-pi/2)
    for x,z,s in [(-11.15,-8.84,1.031),(-10.872,-5.173,.82),(-10.996,1.356,1.16),(-11.335,4.427,.763),(-2.96,9.819,.964),(.762,10.035,1.14),(8.251,9.925,.85),(9.034,6.678,1.08),(8.87,-6.766,1.273),(-1.227,-9.777,1.2),(5.92,-10.004,.983)]:
        poplar(p,x,.0,z,s)
    for j in range(41):
        x,z=(-14.-u(.0,7.91),u(-13.,15.)) if j%2 else (u(-12.69,16.81),u(12.,24.))
        if x<=-14. and abs(z-2.8)<6.8:z=-7.8 if z<2.8 else 13.2
        oval(p,(x,-1.549,z),(u(2.89,5.31),u(2.1,4.83),u(2.333,4.266)),pick(leaf+hay),ROAD,n=9,h=5,rough=.117)
    p.finish()

def spud(p,pos,s,turn=0.,baked=False,fine=False):
    p.start(pos,turn)
    tone=pick(["997043","ad7840","bc844c","b67d44","c39250"]) if not baked else "49392d"
    oval(p,(0,0,0),(1.31*s,.857*s,.967*s),tone,PAINT,n=13 if fine else 7,h=7 if fine else 4,rough=.114)
    if fine:
        for j in range(21):
            a=2.397*j
            t=u(-1.31,1.31)
            point=(1.288*s*sin(a)*cos(t),.847*s*sin(t),.95*s*cos(a)*cos(t))
            oval(p,point,(s*.116,s*.061,s*.113),pick(["5d4028","755234","a56932"]) if not baked else pick(["241f1b","31302a","b38856"]),n=6,h=3)
    p.start()

def basket(p,x,y,z,r):
    # Split cane rim with overlapping double weave.
    at=V((x,y,z))
    for k in range(14):
        pts=[]
        for j in range(36):
            outer=1. if (k+j)%2 else .975
            a=tau*j/36
            pts.append(at+r*V(((.736+.017*k)*cos(a)*outer,.041*k,(.736+.017*k)*sin(a)*outer)))
        p.pipe(pts,.023*r,pick(["bc8b50","cb9c61","a47841"]),WOOD,5,True)
    for j in range(36):
        a=tau*j/36
        p.rod(at+V((.684*cos(a),-.018,.684*sin(a)))*r,at+V((.97*cos(a),.56,.97*sin(a)))*r,.018*r,"916a3c",WOOD,5)
    p.rod(at,at+V((0,r*.09,.0)),.749*r,"80603b",WOOD,24)
    p.pipe([at+V((.946*cos(pi*k/19),.523+1.039*sin(pi*k/19),.013))*r for k in range(20)],.042*r,sand,WOOD,7)

def harvest():
    p=Part("HandDug")
    for patch in range(9):
        z=4.691+.521*patch
        rows=[]
        for k in range(5):
            pts=[(-9.92+i*.473+.185*sin(patch+i*2.34),u(.0,.052)+min(1.,i*.41,(21.-i)*.46)*.153*sin(k*pi/4),z+k*.129+.042*sin(i*.81)) for i in range(22)]
            rows.append(pts)
        quilt(p,rows,clod)
        for i in range(12):
            x=-9.58+i*.784
            if patch<3 and i%4!=0:
                spud(p,(x,.151,z+.267),u(.04,.087),u(.0,3.))
            else:
                for j in range(3):
                    a=2.4*j
                    top=V((x+u(-.16,.16),u(.283,.567),z+.259+u(-.13,.13)))
                    p.rod((x,.09,z+.246),top,.013,pick(hay),WOOD,5,.006)
                    for k in range(3):
                        blade(p,top,2.39*k+a,.053,.139,.075,-.053,pick(leaf+hay))
    for i in range(4):
        sack(p,-6.536-.332*i,.02,.767-.395*(i%2))
    basket(p,-5.074,.031,.975,.474)
    for j in range(35):
        a=j*2.394
        r=.316*sqrt(j/35)
        spud(p,(-5.074+r*sin(a),.333-r*.291,.975+r*cos(a)),u(.047,.08),u(0.,3.14))
    # Freshly lifted vines. The centre is left open for twelve separate clods.
    p.start(main)
    for d in [-1,1]:
        for j in range(14):
            c=V((d*u(.57,.904),.034,u(-.372,.374)))
            p.rod(c,c+V((d*.433,.044,.239)),.012,pick(leaf),FOLIAGE,5,.006)
            for k in range(4):blade(p,c,k*2.4+d,.058,.136,.05,u(.014,.101),pick(leaf+hay))
    oval(p,(0,-.038,0),(.835,.084,.585),"61492f",ROAD,n=24,h=8,rough=.066)
    edge=Random(41)
    for j in range(97):
        a=2.394*j
        c=(.746*cos(a),edge.uniform(.013,.041),.474*sin(a))
        oval(p,c,(edge.uniform(.059,.152),edge.uniform(.041,.117),edge.uniform(.067,.146)),edge.choice(clod),ROAD,n=7,h=4,rough=.311,smooth=False)
    for i in range(82):
        x=edge.uniform(-.69,.69)
        z=edge.uniform(-.49,.49)
        oval(p,(x,.036,z),(.043,.026,.058),edge.choice(["704e35","78543a","82573b","765037"]),ROAD,n=6,h=4,rough=.261,smooth=False)
    p.start()
    p.finish()
    for i in range(12):
        x=(i%4-1.5)*.277
        z=(i//4-1.)*.242
        base=(main[0]+x+.025*sin(4.31*i),.036,main[2]+z+.025*cos(i*1.442))
        p=Part("Loam%02d"%i)
        for j in range(12):
            oval(p,(u(-.097,.097),u(.084,.123),u(-.073,.073)),(u(.059,.113),u(.065,.112),u(.046,.107)),pick(clod),ROAD,n=6,h=4,rough=.168,smooth=False)
        oval(p,(.0,.058,.0),(.226,.15,.203),pick(clod),ROAD,n=10,h=5,rough=.19,smooth=False)
        for j in range(12):
            a=2.394*j
            c=(.128*cos(a),u(.065,.166),.107*sin(a))
            oval(p,c,(u(.044,.097),u(.052,.108),u(.036,.083)),pick(clod),ROAD,n=6,h=4,rough=.234,smooth=False)
        # One bent plant stem for every clump bearing fruit, two faint
        # stem runners on the neighbours instead of a number above it.
        if i in [1,4,7,10]:
            end=V((u(-.064,.058),.343,u(-.054,.059)))
            p.pipe([(.0,.164,0),(.019,.248,-.03),end],[.016,.014,.009],"95814a",WOOD,6)
            for k in range(3):blade(p,end,k*2.358+i,.033,.106,.019,-.031,pick(leaf))
        elif i in [3,5,8,11]:
            p.pipe([(-.06,.192,-.06),(.022,.244,.01),(.099,.194,.031)],.006,"ae905a",WOOD,5)
        p.finish(base)
        p=Part("Under%02d"%i)
        if i in [1,4,7,10]:
            spud(p,(.016,.071,.0),.077,i*.27,fine=True)
            spud(p,(-.065,.051,-.062),.046,-.72,fine=True)
        else:
            for j in range(4):
                oval(p,(u(-.093,.084),.027,u(-.083,.085)),(.024,.022,.029),pick(clod+stone),ROAD,n=6,h=3,rough=.237,smooth=False)
            if i==2:
                # A glass marble, once lost in the furrow.
                oval(p,(-.01,.067,.044),(.038,.038,.038),"44888c",PAINT,n=11,h=7)
                oval(p,(.0,.098,.044),(.008,.006,.018),"e9d196",PAINT,n=8,h=4)
                oval(p,(-.031,.087,.058),(.006,.006,.006),"ffebce",PAINT,n=6,h=4)
        p.finish(base)

def camp():
    p=Part("AshRing")
    p.start(fire)
    oval(p,(.0,.019,.0),(.781,.103,.689),"5a4733",ROAD,n=21,h=6,rough=.075)
    for j in range(19):
        a=tau*j/19
        oval(p,(.699*cos(a),u(.047,.13),.596*sin(a)),(u(.147,.229),u(.106,.194),.137),pick(stone),ROAD,rot=(u(-.17,.17),-a+1.43,u(-.11,.14)),n=8,h=4,rough=.229,smooth=False)
    for i in range(231):
        a=i*2.394
        r=.56*sqrt(i/231)
        coalcolor=pick(["433a34","706255","4c423d","83796b","9a8877","7f7568"])
        glow=i%9==0
        oval(p,(r*sin(a),.115+(1.-r/.56)*.039,.81*r*cos(a)),(u(.025,.096),u(.017,.053),u(.021,.087)),pick(["ec7b39","ca542c","aa4021"]) if glow else coalcolor,LAMP if glow else ROAD,n=6,h=4,rough=.213,smooth=False)
    for i in range(8):
        x=-.453+i*.128
        p.rod((x,.089,-.286),(x*.72,.148,.232),.031,coal,WOOD,6)
    p.start()
    for j in range(17):
        x,z=-9.69+j*.026,-5.463+j*.052
        p.rod((x,.051+u(.0,.13),z),(x+.98,.36,z-.491),u(.023,.071),twig,WOOD,7)
    bench(p,-7.187,-6.58,1.763)
    # Enamel cups, a sheet of newspaper and an unopened paper cone.
    thermos(p,-6.72,.469,-6.519,"717b62")
    bowl(p,-7.381,.461,-6.573,1.56,"cbb68f")
    p.slab(-8.794,.214,-4.617,1.104,.23,.619,pick(stone),ROAD,.102,.052,.282)
    p.box(-8.651,.341,-4.671,.474,.019,.39,"c4b290",PAPER,.249)
    p.rod((-8.672,.366,-4.724),(-8.754,.479,-4.789),.068,"9a794f",PAPER,7,.008)
    p.finish()
    for j in range(3):
        p=Part("Baked"+str(j))
        spud(p,(0.,.0,.0),.113,.0,True,True)
        p.finish((fire[0]+.303*(j-1),.259,fire[2]+(.106 if j==1 else -.042)))
    # Two separate halves. The broken faces have real volume and grains.
    for k in [-1,1]:
        p=Part("HalfLeft" if k<0 else "HalfRight")
        oval(p,(.031*k,0,0),(.093,.091,.102),"59402e",PAINT,n=16,h=9,rough=.108)
        oval(p,(-.032*k,.028,.0),(.047,.081,.099),heart,PAINT,n=16,h=9,rough=.116)
        for j in range(57):
            a=j*2.394;r=.082*sqrt(j/59)
            oval(p,((-.075+r*.283)*k,.028+.87*r*sin(a),r*cos(a)),(.016,.013,.013),pick(["e6b765","eac071","f9d785","f2c576"]),n=6,h=4,rough=.28)
        p.finish((fire[0]+.126*k,.313,fire[2]+.278))

def shrub(p,origin,s,fine=False):
    p.start(origin)
    for b in range(10):
        a=b*2.398
        top=V((cos(a)*u(.18,.789),u(.805,1.541),sin(a)*u(.18,.786)))*s
        bottom=V((u(-.079,.079),-.05,u(-.078,.078)))
        mid=V((top.x*.64,top.y*.464,top.z*.69))
        p.pipe([bottom,mid,top],[.027,.018,.006],pick(["695038","52422e","5c482e"]),WOOD,6)
        for j in range(7):
            pos=mid.lerp(top,j/7.)
            yaw=a+j*2.395
            off=pos+V((.127*cos(yaw),.181,.13*sin(yaw)))*s
            p.rod(pos,off,.0068*s,"80613d",WOOD,5,.0021*s)
            for k in range(4 if fine else 2):
                tint=pick(["758055","849059","a89b5c","536436","959455"])
                blade(p,off,yaw+.878*k,.023*s,.158*s,u(-.034,.037)*s,u(-.06,.065)*s,tint)
            if j<5:
                for m in range(5 if fine else 2):
                    pt=off.lerp(pos,.62-.12*(m%3))+V((cos(a+m*2.4),.266,sin(a+m*2.4)))*.027*s
                    oval(p,pt,(.025*s,.031*s,.024*s),pick(["c66d1e","e28f26","ea9d38","d97621","bc6122"]),FOLIAGE,n=6,h=4 if fine else 3)
                    if fine:
                        p.rod(pt+V((.0,.025*s,.0)),pt+V((.0,.036*s,.0)),.006*s,"49351c",WOOD,5,.002*s)
    p.start()

def hedges():
    p=Part("SourBerry")
    shrub(p,berry,1.,True)
    for j in range(4):shrub(p,(4.87+.414*j,.0,-4.422-.845*j),u(.783,1.073))
    for j in range(23):
        x=u(3.79,5.15)
        z=u(-2.599,-2.373)
        oval(p,(x,.033,z),(.024,.029,.024),pick(["c66d1e","e28f26"]),n=6,h=3)
    # A small white towel, with two embroidered bars.
    p.slab(3.74,.092,-2.673,.597,.083,.365,"9b917b",ROAD,.05,.016,.16)
    p.slab(3.731,.153,-2.707,.441,.038,.263,"c6ba9b",FABRIC,.021,.008,.37)
    for i in [-1,1]:p.box(3.73+i*.128,.175,-2.703-i*.045,.012,.006,.237,"658581",FABRIC,.37)
    p.finish()

def water():
    p=Part("ShoesOff")
    p.box(10.742,-.311,0.,3.875,.355,28.558,"718676",ROAD)
    for side in [1,-1]:
        for i in range(48):
            z=-13.+i*.571
            x=10.977+side*(1.736+.329*cos(.572*z))
            oval(p,(x,u(-.251,-.093),z),(.49,u(.213,.492),.654),pick(stone),ROAD,n=7,h=4,rough=.168,smooth=False)
            if i%2==1:
                for k in range(11):
                    p.rod((x,.02,z),(x+u(-.223,.197),u(.3,.971),z+u(-.241,.323)),.018,pick(leaf),FOLIAGE,5,.002)
    for i in range(146):
        x,z=u(9.63,12.9),u(-10.8,9.35)
        p.box(x,-.121,z,u(.013,.04),.007,u(.159,.795),pick(["859789","9da99d","667e75","879789"]),PAINT,u(-.213,.211))
    for j in range(5):
        x=9.59+j*.635
        z=1.749+.144*sin(1.73*j)
        oval(p,(x,-.113,z),(.419,.2,.331),pick(stone),ROAD,n=8,h=4,rough=.138,smooth=False)
    for j in range(18):oval(p,(14.837,-.349,-12.+1.46*j),(2.2,1.863,2.182),pick(leaf+hay),ROAD,n=7,h=5,rough=.129)
    # A single child's sandal. No matching shoe on this bank.
    p.start((8.712,.065,2.477),-.61)
    p.slab(.0,.0,.0,.116,.046,.236,"897453",PAINT,.053,.011)
    p.slab(.0,.017,.0,.117,.021,.234,"739681",PAINT,.051,.009)
    for z in [-.038,.018,.068]:
        p.pipe([(-.054,.023,z),(-.048,.067,z),(.0,.083,z),(.044,.071,z),(.058,.021,z)],.012,"aac096",PAINT,6)
    p.pipe([(-.043,.051,-.041),(-.047,.073,-.092),(.0,.079,-.108),(.044,.075,-.101),(.037,.07,-.035)],.012,"779987",PAINT,6)
    p.box(-.049,.068,-.043,.014,.022,.036,"b57537",METAL)
    p.start()
    p.finish()

def goose():
    # The body rides just over the legs. Feet and neck have separate pivots.
    p=Part("Gander")
    ivory="e5dcc6"
    warm="cdc2a3"
    orange="c77331"
    oval(p,(0,.292,.016),(.149,.146,.306),ivory,rot=(-.094,0,0),n=16,h=9)
    oval(p,(0,.309,-.217),(.112,.087,.201),warm,rot=(.28,0,0),n=12,h=6)
    for side in [-1,1]:
        oval(p,(side*.098,.329,-.087),(.064,.091,.215),warm,rot=(.18,0,0),n=13,h=7)
        for j in range(8):
            oval(p,(side*(.125+.009*sin(j)),.291+j*.012,-.154+j*.021),(.029,.032,.135),pick([ivory,"daceb4","dfd9c9"]),rot=(.321,-.053*side,0),n=8,h=4)
    p.finish((7.54,0.,.219))
    p=Part("GanderHead")
    p.pipe([(.0,-.042,.0),(.0,.039,.058),(.0,.142,.097),(.0,.276,.081),(.0,.35,.101)],[.105,.094,.063,.045,.061],ivory,PAINT,12)
    oval(p,(0,.181,.05),(.057,.193,.044),warm,rot=(.0,.0,.0),n=9,h=7)
    oval(p,(0,.369,.126),(.073,.082,.112),ivory,n=12,h=8)
    oval(p,(0,.369,.223),(.049,.045,.051),"cc7832",n=10,h=6)
    oval(p,(0,.344,.256),(.044,.029,.091),orange,rot=(.134,0,.0),n=12,h=6)
    oval(p,(0,.328,.249),(.041,.012,.083),"8a4420",n=9,h=5)
    for side in [-1,1]:
        oval(p,(.065*side,.389,.154),(.011,.014,.014),"342519",n=9,h=5)
        oval(p,(.075*side,.395,.157),(.003,.004,.004),"f1e9cb",n=6,h=3)
    p.finish((7.54,.326,.385))
    for side in [-1,1]:
        p=Part("GooseL" if side<0 else "GooseR")
        p.rod((.0,.0,.0),(.0,-.19,.023),.017,orange,PAINT,8)
        p.add([(0,-.18,.0),(-.063,-.205,.125),(.0,-.205,.154),(.063,-.205,.125)],[(0,1,2,3)],orange)
        for x in [-.066,0.,.066]:
            p.rod((0,-.192,.012),(x,-.202,.151-abs(x)*.39),.011,orange,PAINT,6,.004)
        p.finish((7.54+side*.068,.214,.219))

def road():
    p=Part("BackFromTheField")
    tricycle(p,cart,-.039,0,False)
    p.start(cart,-.039)
    for j in range(6):sack(p,.094-.413*(j%3),.618+u(-.019,.031),-.238+(j//3)*.485)
    p.start()
    road_bike(p,(-1.848,.0,-8.79),-.244)
    p.start()
    # A coat with a broken button over a pushcart rail.
    p.box(1.06,.83,-7.877,.572,.064,.234,"414d59",FABRIC)
    p.box(1.021,.607,-7.796,.548,.463,.083,"464c58",FABRIC,(.066,.07,-.099))
    for j in range(6):p.box(.747+j*.087,.523,-7.744,.011,.282,.017,"3d4552",FABRIC,(.0,.0,-.101))
    p.rod((.793,.736,-7.701),(.793,.736,-7.691),.021,"806e51",PAINT,9)
    # Standing stalks warm the edge of the field.
    for i in range(104):
        x=u(3.477,6.843)
        z=u(4.431,9.528)
        h=u(1.021,1.975)
        p.rod((x,.0,z),(x+.065,h,z),.02,pick(hay),WOOD,6,.016)
        for j in range(6):
            y=h*(.116*j+.19)
            a=2.392*j+i
            blade(p,(x+.038,y,z),a,.051,.473,.097,-.219,pick(hay+leaf))
        for j in range(4):
            a=j*2.392
            p.rod((x+.065,h,z),(x+.092+.136*cos(a),h+u(.151,.279),z+.187*sin(a)),.009,pick(hay),WOOD,5,.002)
    p.finish()
if __name__=="__main__":
    clear()
    horizon()
    ground()
    harvest()
    camp()
    hedges()
    water()
    goose()
    road()
    output("October08",(.991,1.219,7.44),(-3.67,.471,-1.477))
