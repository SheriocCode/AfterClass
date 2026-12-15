"""Seventh row. A low, very heavy folding chair, one unattended blue sleeve,
an industrial flip counter and an unoccupied mark on the asphalt.
Local front is +Z. The origin for each library item is at floor height.
"""
import sys
from pathlib import Path
from math import sin,cos,tau,pi
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

rng=Random(37048)
clear()
IRON='36554f'
EDGE='779483'
WEAR='a86d44'
BLACK='2b322f'
BROWN='80362a'
RUSSET='b34f35'
HONEY='c88658'
IVORY='e3d5af'
GOLD='be884c'
# The chair is adult-size at the threshold, child-size among the scaled rows.
q=Part('Overtime')
for i in [-1,1]:
    x=.234*i
    rail=[(x,.021,.233),(x,.328,-.051),(x,.504,-.199),(x,.534,-.208),
          (x,.599,-.211),(x,.877,-.246),(x*.972,.928,-.254),(x*.751,.949,-.254)]
    q.pipe(rail,.0144,IRON,METAL,10)
    outside=.206*i
    q.rod((outside,.023,-.224),(outside,.405,.142),.014,IRON,METAL,10)
    for X,z,d in [(outside,-.224,1),(x,.233,-1)]:
        if i==1 and z>0:
            q.rod((X,.011,z+.002),(X,.024,z),.013,WEAR,METAL,9)
            continue
        q.rod((X,.013,z),(X,.052,z+d*.034),.0191,BLACK,METAL,9)
        q.slab(X,.007,z,.037,.014,.041,'30342f',METAL,.007,.0013)
    q.rod((x,.406,-.191),(x,.406,.178),.0126,IRON,METAL,8)
    for y,z in [(.409,.144),(.409,-.117),(.264,.005),(.825,-.24)]:
        q.rod((.19*i,y,z),(.253*i,y,z),.013,'93907d',METAL,10)
        q.rod((.251*i,y,z),(.258*i,y,z),.0094,GOLD,METAL,6)
    q.rod((x,.296,.047),(x,.392,.148),.0091,WEAR,METAL,6)
    for j in range(13):
        a=rng.uniform(.12,.86)
        y=.023+.291*a
        z=.231-.264*a
        q.rod((x+.0125*i,y,z),(x+.0125*i,y+.008,z-.0075),.0031,rng.choice([WEAR,EDGE,'5e4737']),METAL,4)
q.rod((-.179,.949,-.254),(.179,.949,-.254),.0144,IRON,METAL,10)
for y,z,w in [(.123,-.126,.203),(.083,.172,.235),(.408,-.191,.234),(.408,.174,.234)]:
    q.rod((-w,y,z),(w,y,z),.0121,IRON,METAL,9)
# A battered varnished seat, curled into a shallow bowl at the back.
for j in range(6):
    z=-.176+j*.071
    q.slab(0,.428+abs(2.4-j)*.0011,z,.445,.024,.069,rng.choice([BROWN,'8b3729','963e2c','883d30']),WOOD,.009,.004)
    for i in [-1,1]:
        q.rod((i*.197,.437,z),(i*.197,.444,z),.0051,'98714d',METAL,7)
    for n in range(5):
        q.box(rng.uniform(-.191,.2),.442+abs(2.4-j)*.0011,z+rng.uniform(-.023,.023),rng.uniform(.009,.046),.00094,.00272,WEAR,WOOD,rng.uniform(-.21,.24))
# A flexible bent plywood back board.
for side in [-1,1]:
    def seatbone(x,y):
        return (x,y,-.238-.045*(y-.801)+.58*x*x+side*.009)
    verts=[seatbone(-.228+.456*i/18,.655+j*.238) for j in range(2) for i in range(19)]
    q.add(verts,[(i,i+1,i+20,i+19) for i in range(18)],RUSSET,WOOD,True)
for y in [.655,.894]:
    q.pipe([(x,y,-.238-.045*(y-.801)+.58*x*x) for x in [-.228+i*.019 for i in range(25)]],.009,'883f2c',WOOD,7)
for i in [-1,1]:
    for y in [.699,.851]:
        q.rod((.2*i,y,-.253),(.2*i,y,-.199),.0096,WEAR,METAL,8)
    for n in range(12):
        x=rng.uniform(-.203,.19)
        y=rng.uniform(.67,.883)
        z=-.238-.045*(y-.801)+.58*x*x+i*.00974
        q.box(x,y,z,.016+rng.random()*.023,.0018,.0023,rng.choice([HONEY,'a54631']),WOOD,-1.16*x)
    # Pencil card is legible from either side. Type is supplied in Godot.
    z=-.24+i*.039
    q.slab(0,.775,z,.362,.009,.121,IVORY,PAPER,.006,.0015,(pi/2,0,0))
    for x in [-.167,.167]:
        q.rod((x,.775,z-.01),(x,.775,z+.01),.0063,GOLD,METAL,9)
# Pale flat tie and brass key left by the night shift.
q.pipe([(.142,.912,-.212),(.151,.955,-.239),(.16,.958,-.28),(.18,.838,-.303),(.189,.553,-.279),(.184,.525,-.287)],.00378,'b1844c',FABRIC,6)
q.pipe([(.186+.026*cos(a*tau/18),.511+.026*sin(a*tau/18),-.288) for a in range(18)],.0028,'c5af7e',METAL,6,True)
for i in range(2):
    q.start((.181+i*.012,.487,-.289+i*.007),(.16,0.,-.34+i*.46))
    q.slab(0.,-.019,0,.028,.006,.035,GOLD,METAL,.009,.0015,(pi/2,0,0))
    q.box(0.,-.057,0,.009,.0068*8,.005,GOLD,METAL)
    for j in range(4):
        q.box(.006,-.058-j*.007,0,.009+rng.uniform(.0,.013),.005,.005,GOLD,METAL)
q.start()
# Blue canvas sleeve. The cuff has a seam, a button and a zig-zag mend.
q.start((-.005,0.,.0))
def cloth(t,h):
    a=t*tau
    z=-.148+.402*h
    mid=-.062+.032*cos(h*5.)
    r=.155-.071*h+.016*sin(h*10)+.009*sin(8*a+23*h)
    return mid+r*cos(a),.514+(.049+.008*sin(5*a+19*h)-.018*h)*sin(a)-.041*h**7,z
points=[cloth(j/28,i/24) for i in range(25) for j in range(28)]
faces=[]
for i in range(24):
    for j in range(28):
        k=i*28+j
        l=i*28+(j+1)%28
        faces.append((k,l,l+28,k+28))
q.add(points,faces,'374c63',FABRIC,True)
for h in [.83,.854,.95,.975]:
    q.pipe([cloth(j/28,h) for j in range(28)],.0026,'668091',FABRIC,5,True)
for t in [.118,.394]:
    q.pipe([cloth(t,i/27.) for i in range(28)],.00195,'718293',FABRIC,5)
q.add(points[-28:],[tuple(range(28))],'232734',FABRIC,False)
p=V(cloth(.251,.926))
q.rod(p,p+V((0,.006,0)),.013,'b0ae88',METAL,12)
q.start()
q.finish()
# A warm ivory industrial counter. The flaps are separately hinged by Godot.
q=Part('Attendance')
for side in [-1,1]:
    x=side*1.165
    q.rod((x,0,0),(x,2.996,0),.058,IRON,METAL,10)
    q.slab(x,.056,0,.324,.112,1.162,IRON,METAL,.06,.013)
    for z in [-.39,.39]:
        q.rod((x,.07,z),(x,.615,0),.026,'456058',METAL,7)
        q.box(x,.043,z,.371,.084,.162,BLACK,METAL)
    for h in [.36,.562,1.28]:
        q.rod((x,h,0),(x,h+.08,0),.061,'813926',METAL,9)
q.rod((-1.16,.508,0),(1.16,.508,0),.043,IRON,METAL,9)
q.slab(0,2.206,0,3.041,.247,1.432,IRON,METAL,.079,.021,(pi/2,0,0))
q.slab(0,2.206,.125,2.93,.025,1.332,'bdbc9c',METAL,.047,.009,(pi/2,0,0))
q.slab(0,2.727,.144,2.966,.015,.338,'802d23',METAL,.014,.003,(pi/2,0,0))
q.box(0,2.982,.114,3.263,.112,.635,'3c524b',METAL,(.117,0.,0.))
q.box(.0,2.89,.31,2.716,.043,.047,'ffe6ac',LAMP)
for x in [-1.091,-.571,.571,1.091]:
    q.slab(x,1.988,.146,.49,.045,.791,BLACK,METAL,.028,.004,(pi/2,0,0))
    for a in [-1,1]:
        q.box(x+a*.224,1.99,.197,.053,.113,.032,'806b4e',METAL)
        q.rod((x+a*.198,1.99,.195),(x+a*.247,1.99,.195),.027,'b6ab91',METAL,6)
for y in [1.557,2.507,2.841]:
    for x in [-1.417,1.417]:
        q.rod((x,y,.141),(x,y,.161),.022,'716847',METAL,7)
for j in range(78):
    x=rng.uniform(-1.377,1.389)
    q.box(x,1.566+rng.uniform(-.017,.017),.141,rng.uniform(.003,.044),rng.uniform(.003,.017),.002,rng.choice(['856855','7f5743','b79e76']),METAL,.0)
q.finish((2.,0.,-1.89))
# Folded three times, the attendance slip is just thick enough to
# bring the short front foot off the ground. Placed only at row seven.
q=Part('Wedge')
for j in range(8):
    q.slab(.234+.0015*(j%4),.001+j*.00137,.229,.124,.00154,.052,'efdfa9' if j%2 else 'bdad7c',PAPER,.001,.0,.24+j*.018)
for j in range(3):
    q.box(.194,.0114,.236+.005*j,.024,.00087,.0016,'973927',PAPER,.294)
q.finish((1.,0.,1.53))
q=Part('CountTile')
q.slab(0,0,0,.417,.02,.699,'2d3433',METAL,.027,.006,(pi/2,0,0))
q.box(0.,0.,.012,.421,.011,.011,'948872',METAL)
q.finish((2.,1.992,-1.704))
# Ragged chalk boxes. Leave a couple of gaps where the shoes came through.
q=Part('Unclaimed')
for direction in range(4):
    q.start((0,.0,0),pi*.5*direction)
    for j in range(16):
        w=.91/16
        if direction==0 and j in [4,5,10]:continue
        x=-.455+(j+.5)*w
        q.box(x,.005,.45+rng.uniform(-.006,.006),w+.003,.0041,rng.uniform(.014,.027),rng.choice(['dacba8','948f77','bbc2ab']),PAPER,rng.uniform(-.098,.091))
        q.box(x,.0054,.427+rng.uniform(-.008,.008),w*.66,.003,.0039,'b1aa8c',PAPER,rng.uniform(-.2,.27))
for i in [-1,1]:
    q.start()
    for j in range(2):
        q.slab(.211*i,.005,(j-.5)*.46,.069,.009,.078,'d8c89d',PAPER,.023,0.)
q.finish((-1.,0.,.06))
output('Borrowed06',(-.39,1.65,2.83),(.17,.514,0))
