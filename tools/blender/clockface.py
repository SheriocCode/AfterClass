"""Same rivets, hands and grain stamp on both sides of the street."""
from forms import *
from random import Random
pick = Random(1105).choice
INK='233131'
BRASS='927043'
GOLD='c99a4e'
RED='a43a26'
REAM='cbbd99'
TAN='c4a471'
SNOW='d8c9a7'

def wheel(p,x,y,z,r,d,c,tag=METAL,n=28):
    p.rod((x,y,z-d*.5),(x,y,z+d*.5),r,c,tag,n)

def hoop(p,x,y,z,r,b,c,tag=METAL,n=40):
    p.pipe([(x+sin(tau*i/n)*r,y+cos(tau*i/n)*r,z) for i in range(n)],b,c,tag,6,True)

def finger(name,x,y,z,length,w,c,tail,point=False):
    p=Part(name)
    p.box(0,(length-tail)/2,0,w,length+tail,.004,c,METAL)
    wheel(p,0,0,0,w*1.16,.006,c,METAL,12)
    if point:
        p.box(0,length-.013,.0002,.024,.024,.004,c,METAL,(0,0,.785))
        wheel(p,0,length-.013,.0024,.006,.002,'f1e5bd',PAPER,10)
        hoop(p,0,-.041,0,.0123,.0024,c,METAL,18)
    else:
        p.rod((0,.016,0),(0,length*.85,0),w*.829,c,METAL,7,w*.435)
    p.finish((x,y,z))

def scale(p,x,y,z,r,case,large=False):
    # The enamel face is recessed below the old rolled bezel.
    for i,(size,d,c) in enumerate([(1.0,-.059,INK),(.987,-.039,case),(.945,-.016,case),
                                      (.906,-.011,BRASS),(.878,-.007,INK),(.853,0,'d4c39a' if large else pick([REAM,'cbc6ad','dfcca1','c1b48d']))]):
        wheel(p,x,y,z+d*r/.205,r*size,r*(.103 if i<4 else .033),c,WOOD if i<3 else PAINT,48 if large else 24)
    if large:
        hoop(p,x,y,z-.004,r*.898,.0035,TAN)
        hoop(p,x,y,z+.004,r*.639,.0013,'86734f',PAPER)
    for j in range(60 if large else 12):
        big=not large or j%5==0
        a=tau*j/(60 if large else 12)
        k=r*(.754 if big else .79)
        p.box(x+sin(a)*k,y+cos(a)*k,z+.004,r*(.024 if big else .0085),
              r*(.131 if big else .056),.0025,RED if j==0 and large else INK,PAINT,(0,0,-a))
    if large:
        for k in [-1,1]:
            wheel(p,x+.122*k,y,z+.007,.003,.003,BRASS,METAL,8)
        for dx,h,w in [(.0,.075,.028),(.0,.071,.033),(.0,.067,.036)]:
            p.box(x+dx,y+h,z+.006,w,.001,.001,RED,PAPER)
        # Original motif stamped below the axle: a silo, grain heads to either side.
        for j in [-1,1]:
            for k in range(4):
                p.box(x+j*(.011+.004*k),y-.049+.003*k,z+.005,.014,.0022,.001,BRASS,METAL,(0,0,.582*j))
        p.box(x,y-.043,z+.005,.012,.014,.001,BRASS,METAL)
        p.box(x,y-.038,z+.005,.011,.011,.001,BRASS,METAL,(0,0,pi/4))

def movement(p,x,y,z,hour,minute,alarm,green=True):
    if green:
        for j in [-1,0,1]:
            dx=x+j*.215
            yy=y+(.216 if j==0 else .0)
            wheel(p,dx,yy,z-.068,.027,.021,BRASS)
            wheel(p,dx,yy,z-.054,.017,.011,RED)
            wheel(p,dx,yy,z-.043,.0061,.012,SNOW,METAL,10)
    scale(p,x,y,z,.205,'325c56' if green else 'ae854b',True)
    finger(hour,x,y,z+.015,.094,.009,INK,.014)
    finger(minute,x,y,z+.024,.142,.0064,INK,.019)
    wheel(p,x,y,z+.037,.013,.015,'995136')
    wheel(p,x,y,z+.047,.008,.008,GOLD)
    if green:finger(alarm,x,y,z+.031,.161,.0035,RED,.034,True)
    else:finger(alarm,x,y,z+.031,.153,.0026,RED,.025)
