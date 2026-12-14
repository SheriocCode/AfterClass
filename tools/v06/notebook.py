"""The open red notebook and first-person grip. +Z faces the reader. Blender 4.5."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()

b=Part('RedBinding')
def upright(p,x,y,z,w,h,d,c,tag=PAPER,r=.005,b=.0006):
    p.slab(x,y,z,w,d,h,c,tag,r,b,(pi/2,0,0))
upright(b,0,0,-.023,.241,.306,.006,'803e36',FABRIC,.009,.001)
upright(b,0,0,-.021,.236,.303,.003,'b06d53',FABRIC)
upright(b,0,0,-.0111,.23,.296,.019,'d5c9a6')
for k in range(11):
    b.box(.1152,0,-.019+k*.0016,.0008,.282,.0005,['b4a17b','c5b48c','ecdfc1'][k%3])
    b.box(.002,-.1482,-.019+k*.0016,.211,.0006,.0005,'b0976c')
upright(b,-.109,0,-.013,.024,.306,.031,'73332f',FABRIC,.009,.002)
upright(b,-.101,0,.001,.007,.295,.005,'b97e5b',FABRIC,.002,.001)
for j in range(8):
    y=.129-.036*j
    b.pipe([(-.092,y,-.009),(-.093,y,.005),(-.095,y,.009),(-.104,y,.011),(-.123,y,.011),(-.128,y,.008),(-.128,y,-.026),(-.124,y,-.03),(-.104,y,-.03)],
         .00145,'826e53',METAL,7)
    b.rod((-.095,y,.0009),(-.095,y,.003),.0029,'6e563d',sides=9)
for y in [-.142,.142]:
    b.box(.111,y,-.019,.015,.014,.005,'ae7546',METAL)
    b.box(-.111,y,.004,.014,.013,.005,'c39b63',METAL)
b.finish((0,.402,0))

p=Part("TurnSheet")
# Offset along the rings. The actual blank sheet is child of a moving page hinge.
upright(p,.1047,0,0,.214,.295,.0018,'e9ddbc',PAPER,.004,.00034)
for i in range(8):
    p.rod((.002,.129-i*.036,0),(.002,.129-i*.036,.001),.0027,'8f7955',sides=8)
p.box(.013,0,.001,.0006,.286,.0002,'ceb993',PAPER)
p.add([(.191,-.146,.001),(.211,-.128,.001),(.192,-.128,.005)],[(0,1,2)],'dfc99b',PAPER)
for k in range(7):
    p.box(.052+k*.019,.105,.001,.018,.0004,.0001,'baa97c',PAPER)
p.finish((-.097,.402,.001))

# Rings following wrist and finger axes rather than capsules joined with visible beads.
def hand():
    p=Part('Grip')
    def sweep(path,tint,n=14,flat=1.,axis=(0,0,1),seam=False):
        v=[];f=[]
        side=V(axis).normalized()
        for i,(x,y,z,wide,thick) in enumerate(path):
            c=V((x,y,z))
            a=V(path[max(0,i-1)][:3])
            b=V(path[min(len(path)-1,i+1)][:3])
            tangent=(b-a).normalized()
            side=(side-tangent*tangent.dot(side)).normalized()
            cross=side.cross(tangent).normalized()
            for j in range(n):
                def squ(v):return abs(v)**flat*(-1 if v<0 else 1)
                ang=tau*j/n
                v.append(c+wide*cross*squ(cos(ang))+thick*side*squ(sin(ang)))
                if i<len(path)-1:
                    j1=i*n+j;j2=i*n+(j+1)%n
                    f.append((j1,j2,j2+n,j1+n))
        f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
        p.add(v,f,tint,FABRIC if seam else PAINT,True)
        return v
    skin='ba8b71'
    palm=[(.064,-.088,.041,.031,.024),(.043,-.045,.006,.028,.021),(.029,-.023,-.012,.029,.021),(.016,-.009,-.027,.036,.019),(.001,.005,-.039,.037,.016),(-.017,.024,-.046,.034,.011),(-.028,.033,-.041,.028,.008)]
    sweep(palm,skin,18,.8)
    for i in range(4):
        c=V((-.032+i*.014,.015+i*.011,-.043))
        r=.0097-i*.00056
        path=[]
        for dx,dy,z,scale in [(0,0,-.044,1.),(-.016,.009,-.045,1.06),(-.029,.021,-.042,1.),(-.036,.029,-.036,.89),(-.039,.036,-.035,.93),(-.04,.041,-.036,.69),(-.041,.043,-.036,.24)]:
            path.append((c.x+dx,c.y+dy-i*.003,z,r*scale,r*scale*.96))
        sweep(path,skin,10)
    thumb=[(.041,-.024,-.003,.017,.014),(.029,-.004,.001,.021,.016),(.017,.012,.008,.017,.015),(.006,.027,.012,.0125,.011),
           (-.005,.037,.013,.0124,.0108),(-.012,.0425,.0125,.012,.010),(-.021,.0495,.012,.0116,.0097),(-.025,.052,.011,.0095,.0083),
           (-.028,.054,.011,.006,.006),(-.030,.055,.011,.0023,.0023)]
    sweep(thumb,'ca9b7f',16,.85)
    # A curved thumbnail; the thumb pad meets the page just above the corner.
    v=[];f=[]
    for k in range(5):
        for j in range(7):
            u=(j/3.-1.)
            v.append(V((-.016-.00193*k,.045+.00152*k,.0225-.0033*u*u-.00066*k))+V((.0045,.0055,0))*(u*(1.-.29*abs(k-2)/2)))
            if j<6 and k<4:
                a=7*k+j
                f.append((a,a+1,a+8,a+7))
    p.add(v,f,'dbaf97',PAINT,True)
    p.pipe([(.003,.031,.021),(.006,.032,.022),(.009,.036,.02)],.00038,'b3826d',PAINT,4)
    cuff=[(.035,-.055,.012,.03,.021),(.038,-.057,.013,.034,.025),(.051,-.08,.033,.035,.027),(.059,-.091,.042,.037,.028)]
    sweep(cuff,'2a3446',20,.88,seam=True)
    for i in range(6):
        u=(i+1)/7.
        p.pipe([(.036+u*.021-.018,-.056-u*.035,.014+u*.027+.015),(.035+u*.023,-.05-u*.035,.012+u*.022+.022),(.035+u*.023+.015,-.047-u*.035,.012+u*.024+.022)],.00066,'485062',FABRIC,5)
    v=sweep([(.056,-.082,.037,.04,.033),(.063,-.088,.039,.048,.041),(.073,-.105,.046,.051,.042),(.087,-.116,.056,.046,.044),(.111,-.156,.084,.054,.048),(.181,-.25,.129,.069,.058)],'263349',20,.91,seam=True)
    for i in [3,4,7,8]:
        p.pipe([v[j*20+i] for j in range(6)],.0037,'e0d9c6',FABRIC,n=6)
    p.finish((.114,.261,.0))
hand()
output('Notebook06',(.52,.58,.94),(.064,.329,0))
