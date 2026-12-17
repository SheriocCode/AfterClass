"""远然刚参加工作时用的旧直板机。模型单位 mm，输出米，原点在听筒和数字键之间。"""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

clear()
rng=Random(379)
def front(x,y,z,w,h,d,c,t=PAINT,r=2.,b=.27,n=5):
    q.slab(x,y,z,w,d,h,c,t,r,b,(pi*.5,0,0),n)

def export():
    q.v=[(x/1000,y/1000,z/1000) for x,y,z in q.v]
    q.finish()

q=Part("Cabinet")
# Two shells separated by a thin brown gasket. Sides worn smooth by a pocket.
front(0,0,-4.8,47.2,109,11,"69675f",PAINT,9,2,7)
front(0,0,.1,47.6,109.4,2.4,"353334",PAINT,9,.5)
front(0,0,2.2,48.1,110.1,4.8,"9a9489",PAINT,9.15,.72)
front(0,0,5.08,47.5,109.7,4.7,"c2b7a2",METAL,9,1.32,9)
front(0,18.9,7.55,44.13,67.83,2.34,"534f48",PAINT,8,.73,8)
front(0,18.9,7.94,43.28,66.96,2.16,"2d3030",PAINT,7.6,.74,8)
# Louvres and a soft charcoal inset around the display.
for i in range(-2,3):
    front(i*2.53,47.32,9.08,1.31,2.86-.173*i*i,.32,"747368",PAINT,.625,.078)
    front(i*2.53,47.55,9.23,1.08,2.44-.173*i*i,.32,"151616",PAINT,.532,.081)
front(0,23.69,9.19,40.6,36.33,.75,"1d1e1b",PAINT,2.2,.24)
front(0,23.63,9.68,38.55,34.67,.61,"787e57",PAINT,1.62,.14)
front(0,23.54,10.04,37.2,33.45,.39,"b4b776",LAMP,1.12,.11)
for side in [-1,1]:
    for j in range(2):
        front(side*23.83,20+j*10,1.06,2.41,9.7,4.12,"585750",PAINT,.82,.72)
    for i in range(7):
        x=side*(21.75+rng.random()*.63)
        y=rng.uniform(-43,40)
        q.rod((x,y,7.429),(x+side*.112,y+rng.uniform(.57,1.64),7.429),.116,"6d655a",METAL,5)
# D-pad, two softkeys, dial and cancel.
front(0,-4,9.37,16.86,16.33,1.24,"171717",PAINT,7,.43,7)
front(0,-4,10.27,15.87,15.6,1.83,"b0a693",METAL,6.7,.65,7)
front(0,-4,11.28,9.76,9.35,1.16,"534e46",PAINT,4.2,.45)
front(0,-4,11.87,8.49,7.92,.93,"7a7567",PAINT,3.92,.32)
for side in [-1,1]:
    front(side*14.64,-.26,9.44,11,6.05,1.7,"6b6964",PAINT,2.9,.68)
    front(side*14.64,-.16,10.29,5.24,.70,.3,"e9debd",PAINT,.35,.09)
    front(side*14.74,-8.25,9.44,10.45,6.24,1.7,"444749",PAINT,2.91,.64)
    x,y=side*14.72,-8.12
    q.pipe([(x-2.43,y-.59,10.4),(x-2,y+.3,10.4),(x-1.5,y+.68,10.4),(x+1.55,y+.68,10.4),
            (x+2,y+.36,10.4),(x+2.43,y-.59,10.4)],.58,"89a76d" if side<0 else "b4533e")
    for i in range(4):
        q.rod((side*23,-15.44-3*i,-3),(side*23.4,-15.44-3*i,-3),.533,"292722")
for row in range(4):
    for col in [-1,0,1]:
        x=col*13.26
        y=-19.51-row*8.44-col*col*.55
        front(x,y,7.4,12.67,7.48,1.46,"454239",PAINT,3.65,.36)
        front(x,y,8.2,11.96,6.84,2.08,"9d9689",PAINT,3.33,.57)
        front(x,y,9.18,10.78,5.84,.84,"bdb6a3" if (row,col)!=(1,0) else "aeaa94",PAINT,2.93,.33)
        if row==1 and col==0:
            for j in [-1,1]:front(x+3.76*j,y,9.68,.5,1.85,.24,"534c3e",PAINT,.24,.08)
front(.0,-50.5,7.6,2.2,.93,.42,"494538",PAINT,.43,.12)
export()

# Short loop of red string, tied around an old schoolbag zip.
q=Part("String")
q.pipe([(-20,48,-1),(-25,52,-2),(-32,51,-5),(-35,39,-6),(-33,27,-8),(-29,22,-9)],.69,"763827",FABRIC)
q.pipe([(-20,48,-1),(-26,51,-2),(-30,49,-4),(-32,39,-8),(-29,22,-9)],.64,"a14834",FABRIC)
for y in range(22,25):
    q.rod((-29.5,y,-10.52),(-29.5,y,-7.9),1.61,"a8462e",FABRIC)
q.rod((-29,22,-9),(-27,5,-9),2.11,"8f4132",FABRIC,9,3.38)
export()

# Left palm, fingertips on the right edge of the phone, thumb above the keypad.
# Elliptic sweeps run from the wrist to a taper. Tangents follow each knuckle.
def bend(path,c,tag=PAINT,n=14):
    pts=[];fs=[]
    centers=[V(p[:3]) for p in path]
    for i,p in enumerate(centers):
        d=(centers[min(i+1,len(centers)-1)]-centers[max(0,i-1)]).normalized()
        a=V((0,0,1)).cross(d).normalized()
        b=d.cross(a)
        for k in range(n):
            t=tau*k/n
            pts.append(p+a*(cos(t)*path[i][3])+b*(sin(t)*path[i][4]))
            if i:
                u=(i-1)*n+k;v=(i-1)*n+(k+1)%n
                fs.append((u,v,v+n,u+n))
    fs.extend([tuple(reversed(range(n))),tuple(range(len(pts)-n,len(pts)))])
    q.add(pts,fs,c,tag,True)
q=Part("Grip")
bend([(-35,-100,-16,18,9),(-25,-75,-14,22,13),(-17,-55,-14,26,17),(-14,-39,-16,28,17),
      (-14,-17,-19,25,14),(-12,0,-19,18,11),(-10,10,-19,8,5)],"bc8966")
for i,(x,y,w) in enumerate([(25,16,8.8),(26,-2,8.7),(25.7,-19,8.28),(23,-35.3,7.35)]):
    # Fingers wrap around from behind. Transverse sections are kept vertical.
    pts=[];fs=[]
    fingers=[(-10,y-12,-21,w+1),(11,y-7,-18,w),(22,y-5,-14,w),(x+4.6,y-2,-8,w*.94),
             (x+5.2,y,1,w*.91),(x+3,y+1,7,w*.77),(x+.3,y+1,9.74,w*.51),(x-.88,y+1,10.56,w*.24)]
    for j,p in enumerate(fingers):
        ctr=V(p[:3])
        d=V(fingers[min(j+1,7)][:3])-V(fingers[max(j-1,0)][:3])
        a=V((0,1,0));b=d.cross(a).normalized()
        for k in range(14):
            t=tau*k/14
            pts.append(ctr+a*(p[3]*cos(t))+b*(p[3]*.83*sin(t)))
            if j:
                u=(j-1)*14+k;v=(j-1)*14+(k+1)%14
                fs.append((u,v,v+14,u+14))
    fs.extend([tuple(reversed(range(14))),tuple(range(len(pts)-14,len(pts)))])
    q.add(pts,fs,["c99573","c28b69","b98264","af7d60"][i],PAINT,True)
bend([(-17,-62,-7,14,14),(-27,-48,-3,14.37,15),(-35,-33,3,12.76,12),(-34,-24,9,11,10),
       (-30,-15,13,10.16,9.29),(-26.5,-9,15.42,9.6,8.84),(-22,-4.82,15.76,9.33,8.14),(-19,-1.3,15.68,8.74,7.8),
       (-16,.55,15,6.52,6.83),(-14,1.94,14,3.46,3.62),(-13.3,2.52,13.5,1.1,1.8)],"d09b78",PAINT,22)
# Worn thumbnail, a ridge and the creases across the joint.
q.start((-20.67,-3.24,23.4),(.082,.3,-.824))
front(0,0,0,10.83,12.66,1.81,"e1b393",PAINT,4.28,.86)
front(0,5.5,.34,6.03,.93,.71,"ebcaa8",PAINT,.42,.21)
for i in range(2):
    q.pipe([(-3.83,-9.99-i,1),(-1.43,-9-i*.82,1.24),(1.81,-8.85-i*.82,1.3),(4,-9-i,1.05)],.17,"aa775d",PAINT)
q.start()
bend([(-73,-173,-18,36,28),(-46,-103,-14,31,25),(-33,-79,-9,30,23),(-30,-73,-7,31,24),
      (-27,-68,-6,29,22),(-26,-62,-4,26,20),(-25,-61,-5,23,18)],"51493e",FABRIC,22)
bend([(-33,-80,-9,30.4,23.3),(-32,-77,-8,31.2,24),(-31,-76,-8,30.9,23.5)],"7c715f",FABRIC,22)
export()
output("Handset06",(.04,.073,.202),(-.009,-.006,0))
