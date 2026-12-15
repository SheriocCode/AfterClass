"""Models for the continuous free-roam west wing. Open fronts and real doorways.
The printed plan, the camera collisions and the shell use 10.8 m classroom bays.
Blender 4.5. Run west.py to rebuild the set. No external resources.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
import random
from math import exp
from west_rooms import inside_rooms
from west_yard import yard_props
clear()
rng=random.Random(1989)
blue='447074'
plaster='d2c9ab'
lintel='84a098'
black='333b3c'
wood='614739'
metal='566360'
glow='f8df9a'
def ground():
    f=Part("Flagstones")
    # Varying aggregate, drainage channels and non-overlapping joints.
    f.box(0,-.161,0,35,.298,22,'586568',ROAD)
    for i in range(24):
        for j in range(6):
            x=(i-11.5)*1.405
            z=2.27+j*1.524
            f.box(x,-.022,z,1.396,.036,1.514,rng.choice(['88938f','819392','838d8b','868f8d','7a8c89','81908c']),ROAD)
    f.box(0,-.015,1.666,33.41,.018,.302,'394b50',METAL)
    for j in [-1,1]:
        f.box(j*16.63,-.014,3.3,.212,.015,14.3,'465651',ROAD)
    for i in range(160):
        f.box((i-79.5)*.205,-.001,1.663,.104,.015,.298,'536465',METAL)
    f.finish()
    q=Part("RainMirror")
    for x,z,a,b in [(-4,6.8,2.9,1.38),(-.68,5.131,4.411,2.061),(4.,7.,1.4,.83),
                    (5.52,3.107,2.9,.898),(-8.656,2.597,2.06,.581),(-13.38,8.285,1.904,.987),
                    (11.788,7.516,.62,2.147),(-2.267,2.382,2.384,.57),(1.921,8.39,.603,.168),
                    (-4.81,8.24,.981,.254),(-5.281,9.21,.618,.279),(14.113,3.123,1.71,.291)]:
        points=[(x,.0005,z)]
        for k in range(48):
            n=k*tau/48
            r=1.+.086*cos(n*7)+rng.uniform(-.049,.053)+.14*sin(n*3)
            points.append((x+r*a*cos(n),.0005,z-b*r*sin(n)))
        q.add(points,[(0,i+1,(i+1)%48+1) for i in range(48)],'7c9a99',METAL)
    q.finish()
    f=Part("Mosaic")
    f.box(0,-.084,-4.237,33.6,.158,11.49,'776d5c',ROAD)
    # Terrazzo panels with brass separator strips in the passage.
    for j in range(3):
        for i in range(24):
            f.box((i-11.5)*1.38,-.021,-1.389+j*1.142,1.372,.042,1.134,rng.choice(['aba88e','afac95','afad9c','b2ad98']),ROAD)
    for p in [-10.8,0.,10.8]:
        for j in range(8):
            for i in range(11):
                f.box(p+(i-5)*.977,-.011,-9.43+j*.989,.968,.022,.981,rng.choice(['967256','88735a','966b51','987359']) if p<0 else rng.choice(['827e6d','877e69','8d8875','888675']),WOOD if p<0 else ROAD)
    f.finish()
def room_fronts():
    q=Part("Terrazzo")
    # Long plaster wall, a green dado and chipped skirting.
    def panel(x,z,y,w,d):
        q.box(x,y+1.779,z,w,3.564,d,plaster,WALL)
        q.box(x,y+.648,z,w+.018,1.292,d+.018,'69918a',WALL)
        q.box(x,y+1.314,z,w+.022,.034,d+.026,'577575',PAINT)
        q.box(x,y+.095,z,w+.052,.19,d+.052,'505852',WALL)
    for x in [-16.2,-5.4,5.4,16.2]:panel(x,-5.98,0,.229,8.034)
    for x in [-10.8,0.,10.8]:
        for s in [-1.,1.]:
            panel(x+s*4.991,-2.,0,.699,.271)
            panel(x+s*1.129,-2.,0,.617,.271)
            q.box(x+s*3.04,.449,-2.,3.24,.901,.289,'73958d',WALL)
            q.box(x+s*3.04,.912,-2.,3.312,.077,.411,'b8b39b',WALL)
            q.box(x+s*3.04,.102,-2.,3.29,.198,.323,'525b54',WALL)
        q.box(x,3.184,-2.,10.779,.789,.288,plaster,WALL)
        q.box(x,2.604,-2.,1.826,.417,.288,plaster,WALL)
        q.box(x,3.066,-1.774,1.808,.436,.181,'394b4f',PAINT)
        q.box(x,3.066,-1.661,1.719,.353,.05,'395e71',PAINT)
        for s in [-.796,.796]:
            q.rod((x+s,3.063,-1.637),(x+s,3.063,-1.618),.018,'b59b5b',METAL,7)
        if x>6.:
            panel(x,-9.91,0,10.79,.192)
        else:
            q.box(x,.474,-9.91,10.724,.958,.199,'72988b',WALL)
            q.box(x,.961,-9.91,10.724,.072,.278,'d4c9ab',WALL)
            q.box(x,3.15,-9.91,10.724,.826,.191,plaster,WALL)
            panel(x,-9.91,0,.267,.24)
            for s in [-1.,1.]:panel(x+s*4.934,-9.91,0,.771,.24)
    for i in range(7):
        x=(i-3)*5.4
        q.box(x,1.81,1.164,.341,3.618,.342,plaster,WALL)
        q.box(x,.643,1.164,.361,1.298,.366,'6b9689',WALL)
        q.box(x,.098,1.164,.394,.208,.39,'495e57',WALL)
        q.box(x,3.053,1.164,.433,.106,.417,'a6a595',WALL)
        q.box(x,3.276,1.164,.508,.346,.527,'c4bfa8',WALL)
    q.box(0,3.62,-4.132,33.41,.212,11.925,'cdc6aa',WALL)
    q.box(0,3.38,1.139,33.117,.367,.449,'b5b09c',WALL)
    q.box(0,3.624,1.726,33.511,.301,.139,'9a9a8f',WALL)
    for x in (-13.5,-8.1,-2.7,2.7,8.1,13.5):
        q.box(x,3.261,-.293,1.46,.149,.291,'56615d',METAL)
        for s in [-.072,.072]:
            q.rod((x-.683,3.168,-.293+s),(x+.683,3.168,-.293+s),.033,glow,LAMP,7)
        q.box(x,3.457,-.293,.382,.11,.185,'887b61',METAL)
        q.box(x,3.474,-1.06,.025,.039,1.53,'554b44',METAL)
    q.finish()
    frames=Part("SchoolWindows")
    panes=Part("GlassWest")
    for x in [-10.8,0.,10.8]:
        # Rooms have real depth behind glazing. Old darkroom panes are blocked with black paper.
        for s in [-1.,1.]:
            frames.box(x+s*.789,1.187,-2.,.116,2.395,.34,blue,WOOD)
            frames.box(x+s*.817,1.196,-1.837,.133,2.413,.106,'435c55',WOOD)
            frames.box(x+s*.764,1.962,-1.772,.058,.241,.032,'ab9c73',METAL)
            frames.box(x+s*.767,.271,-1.774,.061,.328,.031,'8d896f',METAL)
            # A leaf folded flat against the classroom side of each door.
            t=x+s*1.151
            frames.box(t,1.123,-2.29,.736,2.243,.072,'507263',WOOD)
            for z in [.254,.824,1.576]:
                frames.box(t,z,-2.333,.579,.394 if z<1 else .846,.04,'354f49',WOOD)
                frames.box(t,z,-2.359,.513,.326 if z<1 else .769,.03,'617c66',WOOD)
            frames.rod((t+s*.28,1.06,-2.331),(t+s*.28,1.06,-2.451),.042,'9b8261',METAL,9)
        frames.box(x,2.374,-1.942,1.652,.131,.357,'435c55',WOOD)
        for z in [-2.,-9.9]:
            if x>6. and z<-3.:continue
            r=1.622 if z>-3 else 2.24
            for s in [-1.,1.]:
                mid=x+s*(3.047 if z>-3 else 2.353)
                for i in range(5):frames.box(mid+r*(i*.5-1.),1.84,z,.066,1.889,.149,blue,METAL)
                for y in [.971,2.322,2.768]:frames.box(mid,y,z,2*r,.063,.162,blue,METAL)
                frames.box(mid,1.237,z,2*r,.032,.171,'7b937a',METAL)
                for i in [-.25,.25]:frames.box(mid+r*i,1.857,z+.082,.122,.045,.052,'a58653',METAL)
                if x>6.:
                    frames.box(mid,1.839,z-.05,2*r,1.789,.024,'2e2928',FABRIC)
                    for j in range(19):
                        frames.box(mid+(j-9)*.166,1.843,z+.012,.096,1.769,.108,rng.choice(['563935','593934','654136']),FABRIC)
                else:panes.box(mid,1.851,z,2*r,1.828,.012,'89a39d',METAL)
    frames.finish()
    panes.finish()
def upper():
    q=Part("Annex")
    for y in [3.714,7.102]:
        q.box(0,y+1.578,-2.12,33.17,3.211,.243,'aeb1a0',WALL)
        q.box(0,y+1.566,-2,32.71,1.878,.089,'3d5459',METAL)
        for k in range(43):
            q.box((k-21)*.775,y+1.566,-1.919,.069,1.959,.092,'5a7473',METAL)
            if k%7==0:q.box((k-21)*.775,y+1.165,-1.86,1.071,2.393,.119,'66817b',WOOD)
        q.box(0,y+2.076,-1.914,32.96,.062,.082,'789589',METAL)
        for i in range(4):
            q.box(0,y+.59+i*.14,1.519,33.4,.048,.048,'648680',METAL)
        q.box(0,y+.24,1.48,33.56,.45,.176,'adb4ad',WALL)
        q.box(0,y+1.09,1.51,33.56,.125,.124,'698581',METAL)
        q.box(0,y+3.249,-3.817,33.67,.269,11.52,'a2a89c',WALL)
        for i in range(13):
            x=(i-6)*2.7
            q.box(x,y+1.642,1.204,.33,3.39,.357,'a8ad9c',WALL)
            q.box(x,y+.749,1.531,.09,1.048,.088,'688678',METAL)
    q.box(0,10.754,-2.87,33.679,.676,9.987,'b7b7a6',WALL)
    q.box(0,11.137,1.995,33.883,.138,.541,'788685',WALL)
    for k in [-15.,-5.4,5.4,15.]:
        q.pipe([(k,.328,1.976),(k,.628,1.635),(k,9.64,1.635),(k,10.361,1.842)],.096,'777e70',METAL,n=9)
        for l in [1.21,2.75,4.2,5.62,7.09,8.42,9.8]:
            q.rod((k,l,1.635),(k,l+.055,1.635),.118,'545f53',METAL)
    q.finish()
    q=Part("SouthWing")
    for side in [-1.,1.]:
        q.start((side*17.36,0,4.05),-side*pi*.5)
        q.box(0,4.02,-.256,14.877,8.062,.448,'b4aa91',WALL)
        q.box(0,.676,.027,14.99,1.38,.178,'749185',WALL)
        for i in range(2):
            for x in [-5.577,-1.859,1.859,5.577]:
                y=1.99+i*3.71
                q.box(x,y,.018,2.976,1.699,.193,'364d51',PAINT)
                q.box(x,y-.852,.19,3.198,.113,.384,'978a6e',WALL)
                for n in range(-2,3):q.box(x+n*.721,y,.155,.076,1.689,.112,'708a7b',METAL)
                for dz in [-.491,.414]:q.box(x,y+dz,.156,2.964,.054,.101,'708a7b',METAL)
                q.box(x,y+1.296,.104,3.719,.134,.357,'858b7e',WALL)
        q.start()
        q.box(side*9.94,1.29,10.65,14.86,2.579,.39,'afa58d',WALL)
        q.box(side*9.94,2.639,10.64,14.91,.16,.58,'748379',WALL)
        q.box(side*2.34,1.668,10.04,.5,3.312,.49,'aba58e',WALL)
        q.box(side*2.34,.268,10.04,.606,.529,.606,'757e6d',WALL)
        q.box(side*2.08,1.26,9.991,.245,2.609,.224,'466364',METAL)
        q.box(side*1.355,1.29,10.36,.572,2.58,.284,'43534f',METAL)
        for i in range(8):
            q.rod((side*(1.135+i*.126),.049,10.26),(side*(1.135+i*.126),2.484,10.26),.022,'466865',METAL,6)
        q.box(side*2.344,2.775,9.765,.189,.456,.17,'ffe0a1',LAMP)
        q.box(side*2.344,3.027,9.765,.265,.089,.213,'516063',METAL)
    q.box(0,3.341,10.047,5.842,.258,1.721,'6d827c',METAL)
    q.box(0,3.573,10.047,5.65,.202,1.55,'aaa597',WALL)
    q.box(0,2.857,9.494,2.98,.554,.182,'376060',METAL)
    for i in range(10):
        x=(i-4.5)*4.308
        n=rng.uniform(6.,16.)
        q.box(x,n*.5,23+rng.uniform(-2.,2.),4.302,n,5.021,'627c7f',WALL)
    for i in range(5):
        pts=[(16.921-j*33.84/24,6.78+i*.19-.139*cos(j*.74)+.014*(j-12)**2,7.977-i*.278) for j in range(25)]
        q.pipe(pts,.026,'323c3e',METAL,5)
    for i in range(7):
        q.box((i-3)*6.853,4.762,-21,6.715,9.53,3.966,'93a59e',WALL)
    q.finish()
def signage():
    q=Part("NoticeRail")
    for x in [-5.4,5.4]:
        z=-1.739
        q.box(x,1.71,z,1.4,1.213,.116,'3d5853',WOOD)
        q.box(x,1.71,z+.052,1.321,1.132,.05,'a5a57a',FABRIC)
        q.box(x,1.785,z+.087,.81,.837,.012,'e0d4a6',PAPER)
        for s in [-1.,1.]:
            for t in [-1.,1.]:
                q.rod((x+s*.358,1.785+t*.373,z+.083),(x+s*.358,1.785+t*.373,z+.106),.014,'8a452b',METAL,6)
        q.box(x+.341,.731,z,.394,.352,.189,'5d746b',METAL)
        q.box(x+.341,.73,z+.11,.301,.211,.052,'872c26',METAL)
    for x in [-8.422,8.621]:
        q.box(x,1.72,10.37,3.57,1.472,.16,'35585b',METAL)
        q.box(x,1.72,10.282,3.409,1.324,.07,'6b826d',WOOD)
        q.box(x,2.537,10.301,3.93,.16,.641,'486968',METAL)
        for i in range(5):
            q.box(x+.623*(i-2),1.684,10.24,.566,.909,.011,rng.choice(['d2b89d','e2dfcd','d2c997']),PAPER)
            for j in range(8):q.box(x+.623*(i-2),1.525+j*.047,10.232,.415,.011,.009,'797362',PAPER)
    q.finish()
ground()
room_fronts()
upper()
signage()
inside_rooms()
yard_props()
output('WestWing06',(-2.708,2.12,12.332),(.573,1.893,-3.54))
