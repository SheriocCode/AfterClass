"""Irrigated strips and terraces beyond the orchard, seen from the hoop house."""
from seeds import *
from hillside import quilt

def ribbon(x):
    return 4.468+min(1.,max(0.,(-x-8.)/8.))*(.138*x+1.82*sin(.247*x))

def land():
    p=Part("SouthFields")
    # On the far side of the water, strips separated by paths a foot wide.
    for i in range(8):
        x0=-55.47+i*4.744
        j_end=3 if i<6 else 2
        for j in range(j_end):
            x=x0+.151
            z=5.41+j*4.214
            tone=pick(["7c7a3d","748247","999551","a08744","b2994e","766b38"])
            p.box(x,-.071,z,4.347,.211,3.828,tone,ROAD)
            for k in range(9):
                y=.099 if (i+j)%4 else .339
                p.rod((x-2.027,y-.201,z-1.667+k*.413),(x+2.021,y-.19,z-1.647+k*.413),.212,pick([tone,'748345','85873f','8e8e4c','839052']),FOLIAGE,6)
        # A stand of poplars at the corner of the fields.
        for k in range(1+i%4):
            x=x0+2.358+R(-.142,.133)
            z=3.84+k*2.783+R(.2,1.)
            high=R(3.8,7.95)
            p.rod((x,-.104,z),(x+.138,high*.654,z),.111,'5a4a39',WOOD,5,.054)
            for j in range(3):
                shade=pick(['5d753e','777f3f','7a924f','728a42','75833b'])
                oval(p,(x+.424*sin(j*3.7),high*(.524+.173*j),z+.33*cos(j*2)),(R(.516,.943),high*R(.22,.35),R(.614,.82)),shade,FOLIAGE,.0,6,4,.313,False)
    for i in range(226):
        x=R(-55.,-17.924)
        z=ribbon(x)+R(2.04,2.802)
        high=R(.25,1.187)
        for j in range(5):
            blade(p,(x,-.482,z),R(-pi,pi),R(.03,.085),R(.129,.433),high*.731,high*R(.69,1.535),pick(['6b763e','677838','829553','ada248','8c9c49']))
        if i%3==0:
            oval(p,(x,-.338,z-.334),(.39,.256,.231),pick(['665e47','79654a','7f684e','937951']),ROAD,R(.0,3.14),6,3,.23,False)
    p.finish()

def ridge():
    p=Part("RidgeLines")
    # A few contour strips. No vertical triangles under the walkable trail.
    for j in range(5):
        h=2.912+j*1.716
        rows=[]
        for n,a in enumerate([(-1.315,-2.48),(0,0),(4.186,.007),(4.542,-.05)]):
            row=[]
            for i in range(17):
                z=-33.771+i*1.997
                u=-47.38-j*4.2+1.036*cos(.319*z+j*.75)+.45*sin(.694*z)
                x=u-a[0]
                y=h+a[1]+.115*sin(.381*z)
                row.append((x,y,z))
                if n==1:
                    for k in range(3):
                        oval(p,(x+.108,y-.29,z-1.347+k*.679),(.331,.468,.473),pick(['847344','695935','9c8358','79673b']),ROAD,.0,5,3,.225,False)
                    if i>0 and i%3==j%3:
                        oval(p,(x-1.107,y+.649,z),(.99,1.377,1.486),pick(['72853e','63723e','7d8b4e','849141']),FOLIAGE,.0,7,4,.226,False)
            rows.append(row)
        quilt(p,rows,['838844','878847','918d46','867d41','818048'])
    # Wires follow the rise in the ground. Small porcelain bobbins sit at the
    # top of each crossbar, the second pole leans toward the river.
    old=[]
    for i in range(5):
        x=-48.964-2.84*i
        z=7.711-i*12.241
        y=[4.181,8.914,10.44,12.288,13.68][i]
        p.rod((x+.363,-.416,z),(x,y+.468,z),.121,'706551',WOOD,7,.075)
        p.box(x,y,z,2.37,.084,.091,'594934',WOOD)
        line=[]
        for j in range(3):
            a=x-.971+j*.978
            b=y+(.213 if j!=1 else .676)
            p.rod((a,b-.218,z),(a,b,z),.048,'d2c39b',METAL,6)
            p.rod((a,b-.053,z),(a,b-.01,z),.095,'ac9574',METAL,6)
            now=V((a,b,z))
            if old:
                points=[old[j].lerp(now,k/13)+V((.017,-.71*sin(k*pi/13),0)) for k in range(14)]
                p.pipe(points,.017,'3b342a',METAL,4)
            line.append(now)
        old=line
    p.finish()

def notebook():
    # A torn price list, a clipped-on wire and a few pack-in picture cards.
    p=Part("PriceOfLooking")
    p.start((-32.258,3.412,-5.348),-.192)
    p.box(.0,.914,-.151,.299,.174,.011,'dac698',PAPER,(.0,.0,-.058))
    p.box(-.052,.999,-.141,.12,.052,.012,'9f9472',PAPER,(.0,.0,-.12))
    p.start((-32.246,3.412,-5.241),.176)
    for i in range(4):
        a=tau*i/4
        p.box(.094*cos(a),.507,.058*sin(a),.181 if i%2 else .005,.004,.005 if i%2 else .111,'894030',PAPER)
    oval(p,(.037,.51,.0),(.044,.004,.044),'a93d22',PAPER,.0,11,3)
    p.box(.034,.513,.0,.032,.004,.053,'d59947',PAPER,.428)
    p.box(-.059,.51,.0,.042,.005,.081,'596860',PAPER)
    p.start((-32.258,3.412,-5.348),-.192)
    for k in range(5):
        oval(p,(R(-.184,.191),.451,R(-.129,-.037)),(.025,.012,.014),'903f24',WOOD,R(.0,4.),6,3)
    p.start((-15.23,.841,-7.818))
    p.pipe([(.181,.034,.039),(.194,.049,.062),(.21,.054,.047),(.19,.117,.036),(.156,.119,.038),(.143,.114,.046),(.167,.032,.057)],.004,'615045',METAL,7)
    p.start((-19.152,1.737,-7.745))
    for i in range(5):
        p.rod((-.051,-.02+i*.027,.004),(.019,.027*i,.003),.0047,'b79664',WOOD,5)
    p.finish()

def backdrop():
    land()
    ridge()
    notebook()
