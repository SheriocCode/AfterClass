"""Classroom, Room 203. Blender 4.5 LTS. Store modules at real size for assembly in Godot."""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(7103)
iron="384d4b"; worn="69746a"; shoe="282f2e"; nick='ccb284'
def table(name,placement,wood,hero=False):
    p=Part(name)
    shelf=.687 if hero else .585
    depth=.752-shelf
    # A familiar yellow varnished school desk. Recessed pencil tray, rounded corners, oak veneer.
    p.slab(0,.771,0,.681,.049,.476,wood,WOOD,.022,.006,steps=4 if hero else 2)
    p.box(0,.736,.197,.629,.025,.027,'795132',WOOD)
    p.box(0,shelf+depth*.5,-.194,.625,depth,.025,'694531',WOOD)
    p.box(0,shelf-.008,0,.625,.022,.415,'865236',WOOD)
    p.box(0,shelf-.008,.211,.626,.023,.009,'98633e',WOOD)
    for s in [-1,1]:
        p.box(.3*s,shelf+depth*.5,0,.028,depth,.412,'975c39',WOOD)
        x=.273*s
        p.box(x,.368,0,.035,.675,.054,iron,METAL)
        p.box(x,.035,0,.039,.037,.401,iron,METAL)
        p.box(x,.351,.001,.042,.132,.063,"465953",METAL)
        for j in [-1,1]:p.box(x,.027,j*.193,.044,.05,.056,shoe)
        if hero:
            for dy in [-.104,-.074,-.044]:
                p.rod((x,.34+dy,.026),(x,.34+dy,.03),.005,shoe,sides=6)
            for dy in [-.03,.045]:
                p.rod((x,.353+dy,.031),(x,.353+dy,.041),.009,worn,sides=6)
            for z in [-.17,.17]:
                p.rod((.318*s,.711,z),(.312*s,.711,z),.007,'745b41',sides=8)
            for z in [-.095,.118]:
                p.rod((x,.123,0),(x,.05,z),.013,iron,sides=6)
        # Bent wire satchel hook. The same shape is left in the empty school.
        x=.322*s
        p.pipe([(x,.742,.12),(x,.667,.12),(x,.63,.12),(x+.009*s,.617,.12),(x+.024*s,.621,.12),(x+.027*s,.644,.12)],.005,'696054',METAL,6 if hero else 4)
        p.box(x,.708,.12,.019,.053,.034,iron,METAL)
    p.box(0,.183,-.018,.548,.023,.021,iron,METAL)
    p.box(0,.768,.237,.63,.005,.0015,"9a653f",WOOD)
    p.slab(0,.7958,-.217,.268,.0018,.019,'795234',WOOD,.009,0,steps=2)
    p.box(0,.7969,-.217,.233,.001,.007,'92643e',WOOD)
    if hero:
        for j in range(20):
            t=rng.uniform(-.275,.275)
            p.box(t,.7957,rng.uniform(-.19,.19),rng.uniform(.008,.066),.0004,rng.uniform(.0005,.002),rng.choice(['956539','bb8b56','936a42']),WOOD,rng.uniform(-.61,.48))
        for j in range(7):
            p.box(rng.uniform(-.305,.302),.787,.2377,rng.uniform(.012,.051),.006,.001,nick,WOOD)
        for x in [-.26,.26]:
            for z in [-.17,.17]:
                p.rod((x,.794,z),(x,.7966,z),.006,'655843',sides=8)
                p.box(x,.7968,z,.008,.0006,.0013,'2e2b28',METAL,.37*x)
    p.finish(placement)
def chair(name,placement,wood,hero=False):
    p=Part(name)
    y=.413 if hero else .444
    p.slab(0,y,0,.453,.034,.329,wood,WOOD,.042,.006,steps=5 if hero else 2)
    p.box(0,y-.027,.002,.418,.023,.043,iron,METAL)
    for s in [-1,1]:
        x=.183*s
        p.box(x,y*.5+.009,0,.029,y-.044,.036,iron,METAL)
        p.box(x,.027,0,.034,.033,.329,iron,METAL)
        for j in [-1,1]:p.box(x,.023,j*.158,.041,.043,.041,shoe)
        p.box(x,y-.033,-.008,.028,.024,.277,iron,METAL)
        p.pipe([(x,y-.092,.0),(x,y-.047,.116),(x,y-.026,.148),(x,y+.013,.152),(x,.687,.174),(x,.83,.196)],.0145,iron,METAL,8 if hero else 5)
        p.rod((x,.818,.194),(x,.835,.197),.0154,shoe,sides=7)
    # Bowed backrest instead of a flat cube. A pale line appears where the laminate has chipped.
    n=10 if hero else 6
    pts=[]
    for i in range(n+1):
        a=2*i/n-1
        edge=.014 if i in [0,n] else 0.
        for dy,dz in [(-.076+edge,-.014),(.079-edge,-.014),(.079-edge,.014),(-.076+edge,.014)]:
            pts.append((a*.235,.781+dy+.007*cos(a*pi),.18-.036*a*a+dz+dy*.15))
    fs=[(0,1,2,3),tuple(reversed([4*n+i for i in range(4)]))]
    for j in range(n):
        for i in range(4):
            a=4*j+i;b=4*j+(i+1)%4
            fs.append((a,a+4,b+4,b))
    p.add(pts,[tuple(reversed(f)) for f in fs],wood,WOOD)
    for s in [-1,1]:
        p.rod((s*.183,.787,.139),(s*.183,.787,.204),.009,'756c5d',sides=8 if hero else 5)
        if hero:
            p.rod((s*.183,.73,.132),(s*.183,.73,.196),.007,'514636',sides=6)
            for z in [-.111,.104]:
                p.rod((s*.183,y+.016,z),(s*.183,y+.018,z),.006,worn,sides=7)
    p.finish(placement)

table("Deskmate",(-2.105,0,.11),"bf8b56",True)
chair("Companion",(-2.105,0,.585),"b47b45",True)
table("OakDesk",(-2.795,0,.11),"ae743e")
chair("OakChair",(-2.795,0,.585),"bd8450")
table("AshDesk",(-2.105,0,-1.27),"bb8751")
chair("AshChair",(-2.105,0,-.795),"ab7544")
def window():
    # Main sliding mullions sit just behind the play surface for the frost drawing.
    p=Part('WindowBay')
    trim='485952'; bright='748071'
    p.box(.012,2.09,-1.25,.253,2.02,.214,'e3d8c0',WALL)
    for y in [1.163,2.636,3.035]:
        p.box(0,y,0,.112,.067,2.39,trim,METAL)
        p.box(.062,y-.021,0,.014,.019,2.38,bright,METAL)
    for z in [-1.138,-.026,.026,1.14]:
        p.box(.003,2.099,z,.088,1.843,.049,trim,METAL)
        p.box(.047,2.099,z,.018,1.848,.01,bright,METAL)
    p.slab(.113,1.117,0,.253,.04,2.481,'b9ad98',WALL,.011,.005)
    p.box(.058,1.82,-.026,.013,.19,.039,iron,METAL)
    p.pipe([(.062,1.871,-.026),(.116,1.878,-.026),(.124,1.856,-.026),(.124,1.783,-.026),(.102,1.771,-.026)],.009,worn,METAL,7)
    for z in [-.066,.071]:
        p.rod((.06,1.807,z),(.085,1.807,z),.009,'8f8b7f',sides=6)
    p.rod((.267,3.104,-1.25),(.267,3.104,1.25),.014,"6b7065")
    for z in [-1.188,-.25,.68]:
        p.rod((.043,3.141,z),(.281,3.11,z),.011,"636258",sides=7)
    p.finish((-4,0,1.25))
    # A pleated curtain. Gradual spreading, seam sewn around the scalloped bottom.
    p=Part('Pleats')
    n=42;m=13
    def drape(i,h):
        u=i/n
        a=u*5.5*tau+h*.17
        x=.287+.044*sin(a)+.009*sin(2*a+1.3)+.043*h*h*sin(1.74*u+1.75*h)
        y=3.074-h*(2.144+.013*sin(a+.44)+.018*sin(u*6.4)+.027*u)
        z=-1.16+u*(.338+.176*h**1.38)-.045*h*h-.051*(h*.8+.2)*sin(pi*h)
        return x,y,z
    for i in range(n):
        for j in range(m):
            start=j/m
            end=(j+1)/m
            shade=linear('8daf9f') if 1<=i<=n-2 else linear('6e9386')
            strength=.854+.218*sin((i+.5)/n*tau*5.5+start*.17)
            shade=tuple(v*strength for v in shade[:3])+(1.,)
            p.add([drape(i,start),drape(i,end),drape(i+1,end),drape(i+1,start)],[(0,3,2,1)],shade,FABRIC,True)
        for y,c in [(.03,'c1c8a9'),(.977,'b3bfa1'),(.985,'578475')]:
            x0,y0,z0=drape(i,y);x1,y1,z1=drape(i+1,y)
            p.add([(x0+.004,y0,z0),(x1+.004,y1,z1),(x1+.004,y1-.008,z1),(x0+.004,y0-.008,z0)],[(0,1,2,3)],c,FABRIC)
    for i in range(7):
        z=-1.154+i*.054
        p.pipe([(.267+.024*cos(k*tau/10),3.106+.033*sin(k*tau/10),z) for k in range(10)],.004,'b1a98b',METAL,5,True)
        p.box(.289,3.065,z,.017,.043,.018,'67756c',METAL)
    p.finish((-4,0,1.25))
    p=Part('Radiator')
    # Rounded cast sections and a handwheel in dark red enamel.
    for i in range(18):
        z=(i-8.5)*.085
        p.slab(0,.52,z,.212,.054,.689,'ccc0a9',METAL,.043,.008,(pi/2,0,0),2)
        p.slab(.011,.518,z,.198,.064,.507,'d9d0b6',METAL,.054,.005,(pi/2,0,0),2)
        p.box(.113,.517,z,.007,.466,.026,'cdc1a7',METAL)
    for y in [.23,.805]:
        p.rod((0,y,-.765),(0,y,.755),.059,'a69984',sides=10)
        for s in [-1,1]:
            p.rod((0,y,.74*s),(0,y,.783*s),.054,'8c867a',sides=6)
            p.rod((0,y,.783*s),(-.04,y,.84*s),.035,'ad9e84')
    for s in [-1,1]:
        p.box(0,.089,s*.552,.105,.178,.063,'ab9f88',METAL)
        p.slab(0,.019,s*.552,.171,.032,.102,'918572',METAL,.032,.004,steps=2)
    p.rod((-.039,.805,-.891),(.08,.843,-.891),.018,'6d6a5c')
    p.pipe([(.086,.845+.052*cos(j*tau/12),-.891+.052*sin(j*tau/12)) for j in range(12)],.009,'974123',METAL,5,True)
    for j in range(3):
        p.rod((.077,.842,-.891),(.085,.845+.05*cos(j*tau/3),-.891+.05*sin(j*tau/3)),.007,'883529',sides=5)
    p.finish((-3.74,0,1.25))
window()
def front():
    p=Part("Rostrum")
    for x in [-.722,.722]:
        p.slab(x,.521,0,.073,1.026,.622,'805039',WOOD,.011,.005)
        for s in [-1,1]:
            p.box(x,.511,s*.29,.108,1.011,.077,'885033',WOOD)
            p.slab(x,.048,s*.29,.131,.079,.105,'523623',WOOD,.016,.006)
    p.slab(0,1.059,0,1.74,.078,.78,"aa6c3f",WOOD,.031,.012)
    p.slab(0,1.031,0,1.742,.009,.783,"cf9f74",WOOD,.028,.002)
    p.slab(0,1.114,-.354,1.588,.04,.031,"8f5534",WOOD,.01,.004)
    p.box(0,.959,.31,1.51,.128,.042,"73452c",WOOD)
    p.box(0,.518,.278,1.45,.778,.055,"74462d",WOOD)
    for x in [-.453,0,.453]:
        p.slab(x,.511,.309,.421,.018,.669,'9b6039',WOOD,.017,.003,(pi/2,0,0))
        p.slab(x,.511,.321,.387,.017,.628,'81472c',WOOD,.022,.005,(pi/2,0,0))
    for y in [.161,.886]:
        p.box(0,y,.317,1.434,.031,.051,'85502f',WOOD)
        p.box(0,y+.015,.341,1.432,.008,.01,'ae7548',WOOD)
    p.box(0,.691,-.019,1.436,.027,.552,'955e3a',WOOD)
    for x in [-.448,0,.448]:
        p.box(x,.853,-.277,.431,.23,.039,'96633e',WOOD)
        p.pipe([(x-.064,.853,-.292),(x-.051,.853,-.328),(x+.051,.853,-.328),(x+.064,.853,-.292)],.007,'5c5849')
    p.finish((0,0,-3.88))
    p=Part("BoardTrim")
    p.slab(0,1.82,-4.82,5.14,.124,1.53,"69533a",WOOD,.039,.01,(pi/2,0,0))
    for s in [-1,1]:
        p.box(0,1.82+s*.729,-4.741,5.121,.042,.049,'89663c',WOOD)
        p.box(0,1.82+s*.753,-4.739,5.13,.008,.061,'b5915b',WOOD)
        p.box(s*2.536,1.82,-4.744,.057,1.49,.049,'8c6e42',WOOD)
        for y in [1.09,2.548]:
            p.slab(s*2.514,y,-4.706,.113,.014,.04,"989586",METAL,.007,.002,(pi/2,0,0))
            p.rod((s*2.54,y,-4.703),(s*2.54,y,-4.696),.006,'5b594e',sides=6)
    p.slab(0,1.08,-4.67,5.134,.036,.162,"aea592",METAL,.018,.006)
    p.box(0,1.107,-4.599,5.109,.024,.013,'8c8878',METAL)
    for i in range(39):
        x=rng.uniform(-2.42,2.42)
        if (x>-.0 and x<1.) or -1.86<x<-1.21: continue
        z=rng.uniform(-4.684,-4.619)
        p.rod((x,1.108,z),(x+rng.uniform(.018,.077),1.107,z+rng.uniform(-.021,.022)),.008,rng.choice(['f6eee0','d6cbb7','d5a19b','f8edd6','ffe099']),PAPER,6,.006)
    p.finish()
    p=Part("Fan")
    for y,h,r,t,c in [(-.083,.037,.069,.103,'696a57'),(-.046,.018,.103,.134,'797a67'),(-.028,.059,.134,.134,'90907a'),(.031,.021,.132,.107,'716957')]:
        p.rod((0,y,0),(0,y+h,0),r,c,METAL,24,t)
    for i in range(3):
        a=i*tau/3
        p.start((0,0,0),a)
        p.slab(.404,.009,0,.572,.013,.137,'85846a',METAL,.039,.002,(.094,0,0))
        p.box(.18,0,0,.16,.025,.066,'6e6b57',METAL)
        for x in [.187,.231]:p.rod((x,-.021,0),(x,-.01,0),.007,'454538',sides=6)
    p.finish((1.23,3.017,0))
    p=Part("FanStem")
    p.rod((0,3.08,0),(0,3.492,0),.016,'676551')
    p.rod((0,3.405,0),(0,3.532,0),.021,'716f59',sides=14,r2=.093)
    p.rod((0,3.524,0),(0,3.554,0),.105,'8a876f',sides=16)
    p.rod((0,3.058,0),(0,3.14,0),.062,'777963',sides=12,r2=.037)
    p.finish((1.23,0,0))
front()
def folder():
    # A well-used cloth-bound drawing folder with a tied cord, paint tests and masking tape.
    p=Part('Portfolio')
    for s in [-1,1]:
        p.slab(0,0,s*.013,.304,.008,.393,'4a645a',FABRIC,.012,.002,(pi/2,0,0))
    p.slab(.005,0,0,.277,.016,.367,'ddd0a5',PAPER,.004,.001,(pi/2,0,0))
    p.slab(-.143,0,0,.026,.039,.395,'744233',FABRIC,.006,.001,(pi/2,0,0))
    for x in [-.113,.121]:
        p.box(x,0,.018,.011,.39,.003,'354640',FABRIC)
        for s in [-1,1]:
            p.slab(x,s*.16,.02,.021,.003,.036,'ae9268',METAL,.005,.001,(pi/2,0,0))
    p.box(.033,.122,.018,.12,.071,.002,'e2d2a8',PAPER)
    for i in range(3):p.box(.033,.101+.017*i,.02,.094,.0011,.001,'978569',PAPER)
    for j,c in enumerate(['d7a047','b7523c','ded7b7','457a73']):
        p.rod((.029+.017*j,-.135,.017),(.029+.017*j,-.135,.02),.007,c,PAINT,7)
    p.pipe([(-.04,.177,.017),(-.052,.224,.017),(-.035,.235,.017),(.048,.235,.017),(.063,.227,.017),(.057,.178,.017)],.004,'6b6044',FABRIC,7)
    p.finish((.53,1.304,-3.86))
folder()
output("Classroom06",(.26,1.81,2.18),(-2.218,1.2,-.88))
