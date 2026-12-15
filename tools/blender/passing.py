"""The other side of the last bus. A playable sixty-metre stretch of shops,
apartments and white roadside fence. +X is forward in the window."""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from lanes import tricycle, locust, road_bike, stop, barrier
clear()
rng=Random(739)
WHITE='bbb7a2'
INK='353d42'
FRAME='848679'
ACCENT='993d2b'
RUST='765643'
ASPHALT='474b4a'
TILE='8c8478'
PAVEMENT='999482'
q=Part("Asphalt")
q.box(37,-.129,-6,124,.176,13.7,ASPHALT,ROAD)
for n in range(25):
    q.box(-19.82+4.716*n,-.036,-3.42,2.78,.008,.148,'b5b197',ROAD)
q.box(38,-.034,-4.94,122,.007,.103,'bdab78',ROAD)
q.box(37,-.016,-9.56,119,.253,6.65,TILE,ROAD)
q.box(37,.135,-8.567,119,.063,4.688,PAVEMENT,ROAD)
for k in range(108):
    q.box(k*1.034-18,.046,-6.213,1.03,.25,.211,rng.choice(['918776','998c7c','a6987e']),WALL)
    if k%6==0:q.box(k*1.034-18,.166,-8,.018,.003,4.40,'615e59',ROAD)
for i in range(168):
    q.box(-17+i*.637,.167,-6.915,.629,.006,.43,rng.choice(['b99850','b79761','ae945e']),ROAD)
q.finish()
# Long apartments behind low shopfronts. Who is home varies from room to room.
q=Part('WaterTanks')
for k in range(10):
    x=-29+k*14.
    h=rng.uniform(13.,33.)
    w=rng.uniform(14.,24.)
    z=-rng.uniform(23.,36.)
    c=rng.choice(['635e5d','676458','5c625d'])
    q.box(x,h*.5,z,w,h,6.,c,WALL)
    q.box(x,h-.022,z,w+.8,.421,6.7,INK,WALL)
    for i in range(9):
        for j in range(6):
            q.box(x+(j-2.5)*w*.138,h-i*2.67-1.68,z+3.053,1.38,1.49,.05,rng.choice(['424751','353b43','343f4b','313943','a99771']),WALL)
    q.box(x+3.33,h+.4,z,4.,1.21,4.3,c,WALL)
    q.rod((x-3.1,h,z+3),(x-3.1,h+2.12,z+3),.112,INK,METAL,5,.076)
q.finish()

def flat(q,x,y,c,behind,idx):
    # Inset glazing, deep aluminium ledges and different levels of open windows.
    z=behind
    q.box(x,y,z,2.364,1.835,.082,'8d8b79',WALL)
    q.box(x,y-.94,z+.104,2.576,.094,.25,'827967',WALL)
    lit=rng.random()>.812
    for j in [-1,0,1]:
        pos=x+.748*j
        q.box(pos,y,z+.05,.693,1.684,.075,rng.choice(['ad955c','ddbc77','bebe9c']) if lit else rng.choice(['283638','404749','434744']),LAMP if lit else PAINT)
        q.box(pos,y+.461,z+.095,.7,.038,.042,'9d9c8b',METAL)
    if idx%3==0:
        for off in [-.81,-.26]:
            q.box(x,y+off,z+.177,2.59,.032,.046,'495051',METAL)
        for j in range(9):
            q.box(x+(j-4)*.305,y-.544,z+.189,.027,.701,.024,'505458',METAL)
    if idx%5==1:
        q.box(x+1.507,y-.255,z+.177,.677,.587,.571,'a29f8d',METAL)
        q.rod((x+1.455,y-.273,z+.444),(x+1.455,y-.273,z+.495),.203,'5c615d',METAL,9)
        q.pipe([(x+1.514,y-.4,z+.042),(x+1.619,y-.634,z+.04),(x+1.62,y-.92,z+.17),(x+.594,y-1.052,z+.047)],.031,'c4b799',n=5)
    if idx%6==4:
        q.rod((x-1.623,y+.103,z+.243),(x+1.631,y+.022,z+.246),.009,INK,METAL,5)
        for j in range(3):
            q.box(x-1+j*.668,y-.258,z+.253,.595,.719,.008,rng.choice(['526472','b6a28b','854431','b2b896']),FABRIC,(.083,0,-.04+j*.025))

signs=['275850','97432d','335062','a07336','27464b','9e3b2c','294f5d','3b694d','823a24','375761','306763','8b3826']
for section in range(3):
    q=Part("Arcade"+str(section))
    for k in range(section*4,section*4+4):
        x=-8.75+k*7.956
        q.start((x,0,-9.894))
        c=signs[k]
        floors=[1,3,4,4,2,4,3,3,2,3,3,4][k]
        h=floors*2.746+4.07
        if k!=6:
            coat=rng.choice(['ab9f8b','908b80','c1a584','898678','b5ac97'])
            q.box(0,h*.5,-3.571,7.938,h,6.98,coat,WALL)
            q.box(0,h-.017,-3.39,8.094,.248,7.35,'827463',WALL)
            q.box(0,h+.117,-3.39,8.235,.089,7.42,'7f7d70',WALL)
            q.box(0,3.901,-2.96,8.1,.183,6.69,'847d6d',WALL)
            for i in range(floors):
                for j in range(2):
                    flat(q,(j-.5)*3.512,5.336+2.751*i,coat,-.044,k+i*2+j)
            q.box(3.923,h*.5,.02,.069,h,.101,'6c6e64',METAL)
            q.box(0,1.485,.015,7.953,2.6,.13,'4f5150',WALL)
            q.box(0,.162,.41,7.87,.258,.932,'847c68',ROAD)
            q.box(-1.3,.27,.89,1.91,.172,.55,'797365',ROAD)
            q.box(0,3.343,.323,7.906,1.017,.352,c,METAL)
            q.box(0,2.828,.306,7.91,.069,.505,'938a78',METAL)
            q.box(0,3.829,.274,7.932,.086,.515,'9fa090',METAL)
            for j in [-2,0,2]:
                q.box(j,2.816,.597,1.74,.037,.067,'d7b97c',LAMP)
            if k in (2,9):
                q.box(.0,1.555,.215,7.822,2.535,.261,'727366',METAL)
                for m in range(16):q.box(.0,.416+m*.149,.356,7.795,.019,.026,'535a58',METAL)
                q.box(.0,.482,.36,.21,.185,.074,'443e35',METAL)
            else:
                for j in range(6):
                    at=(j-2.5)*1.241
                    q.box(at,1.564,.103,1.187,2.424,.073,'a28557' if k%4==1 else '374649',LAMP if k%4==1 else PAINT)
                    q.box(at,1.224,.208,1.206,.172,.028,c)
                    q.box(at,2.19,.201,1.253,.036,.077,FRAME,METAL)
                    q.box(at+.611,1.53,.174,.056,2.57,.093,WHITE,METAL)
                    if j in [2,3]:
                        xx=at+(.451 if j==2 else -.451)
                        q.pipe([(xx,.87,.224),(xx,.927,.321),(xx,1.524,.321),(xx,1.564,.223)],.024,WHITE,METAL,6)
                    else:
                        q.box(at,.621,.246,1.121,.469,.068,'4a4b46')
                        for y in range(5):
                            q.box(at,.785+y*.244,.202,.982,.044,.093,'63594b',WOOD)
                            for m in range(5):
                                q.box(at+(m-2)*.194,.88+.244*y,.169,.175,rng.uniform(.071,.188),.058,rng.choice(['726343','79594a','8c5c33','6c674b','66543b','5b5657']),PAPER)
                for dx in [-3.793,3.793]:
                    q.box(dx,1.50,.272,.26,2.572,.129,rng.choice(['a69e96','958773','aea18d']),WALL)
                    if k%3==0:
                        q.box(dx,1.459,.348,.174,1.73,.008,'943322',PAPER)
                if k in [0,1,4,7,10]:
                    for j in range(21):
                        w=(j-10)*.366
                        hue=c if j%2 or k==4 else 'b1a488'
                        q.box(w,2.578,.946,.366,.036,1.406,hue,FABRIC,(.314,0,0))
                        q.box(w,2.253,1.613,.365,.238,.02,hue,FABRIC)
                        if j%5==0:q.rod((w,2.14,.282),(w,2.354,1.616),.014,FRAME,METAL,6)
                if k%2==0:
                    q.box(2.4,.776,1.133,1.827,1.124,1.035,'a8a594',METAL)
                    q.box(2.4,.806,1.656,1.679,.819,.016,'745443' if k%4==0 else '426975',PAINT)
                    q.box(2.4,1.347,1.157,1.877,.106,1.036,'958970',METAL)
                    q.box(2.4,1.401,1.157,.026,.063,1.028,'524b41',METAL)
        else:
            # Halfway through the journey is a gap between buildings, a floodlit yard.
            for i in [-1,1]:
                q.box(i*3.033,1.51,0,.816,3.18,.83,'b6aa95',WALL)
                q.box(i*3.02,3.159,0,.964,.177,.989,'928774',WALL)
                q.slab(i*3.006,3.344,.0,.518,.261,.52,'e0c690',LAMP,.25,.065)
            for j in range(3):
                q.box(.0,.56+j*.621,.0,5.334,.051,.058,'415456',METAL)
            for j in range(27):q.box(-2.631+.2*j,1.,0,.024,1.822,.027,'40575c',METAL)
            q.box(.0,3.,-8.235,9.284,6.,1.723,'a89d84',WALL)
            for i in range(2):
                for j in range(6):
                    q.box((j-2.5)*1.281,1.831+i*2.344,-7.078,.933,1.691,.541,'384749')
            q.box(0,3.05,-7.276,9.218,.377,1.255,'904730',PAPER)
        q.start()
    q.finish()

# A continuous pale rail in front of the road. Gaps are deliberate. The little
# figure can use the next bus stop to get back on its feet.
q=Part("Dividers")
for i in range(53):
    barrier(q,(-15.96+2.28*i,0,-5.82),i)
q.finish()
q=Part("Persimmons")
for i in [0,1,2,5,7,8,10,11]:
    locust(q,(-6.064+i*7.91,.178,-6.698),i)
q.finish()
q=Part("Bells")
for i in [-1,1,4,7,11]:
    road_bike(q,(-6.562+i*7.946,.164,-7.466),.088*i)
for i in [2,5,8,10]:
    tricycle(q,(-7.613+i*7.943,.166,-7.646),(-.143 if i%2 else pi+.089),i)
for x in [-11.,18.25,53.,81.07]:
    stop(q,x)
q.finish()
q=Part("Leads")
# Sag of the wire depends on the insulator and the length between two poles.
for k in range(8):
    x=k*15.82-17.
    q.rod((x,.172,-6.636),(x,8.964,-6.642),.151,'686358',WALL,9,.087)
    q.rod((x,.269,-6.64),(x,1.238,-6.645),.156,'aa762e',METAL,9,.15)
    for y in [.42,.74,1.06]:q.rod((x,y,-6.64),(x,y+.12,-6.64),.16,INK,METAL,8,.155)
    for y in [6.442,7.802,8.662]:
        q.box(x,y,-6.63,.083,.088,2.209,INK,METAL)
        for i in range(4):
            z=(i-1.5)*.622-6.63
            q.rod((x,y,z),(x,y+.24,z),.044,'474e4d',METAL,6)
            if k<7:
                sag=rng.uniform(.29,1.28)
                q.pipe([(x+15.82*j/10,y+.222-4*j*(10-j)*.01*sag,z) for j in range(11)],.0166,'2d3438',METAL,4)
    if k%2:
        q.pipe([(x,4.5,-6.63),(x-.037,5.457,-6.61),(x-.053,5.661,-6.223),(x-.06,5.74,-5.39)],.039,'727874',METAL,6)
        q.slab(x,5.746,-5.212,.456,.163,1.078,'7a8478',METAL,.18,.035)
        q.slab(x,5.636,-5.166,.401,.087,.95,'f4ce96',LAMP,.15,.021)
q.finish()
output('BusWindow06',(12.202,2.55,.974),(5.61,1.804,-7.084))
