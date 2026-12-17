"""The tying table and the cut cake. Hinge axes are the four creases
around the stack, and the paper goes with the string when it is turned over.
"""
from kiln import *
from october import basket

CEN=(3.189,.848,-2.627)
twine="a33b27"
thin="d7b98a"
paper="b69364"
leaf="c9a778"
plate="a4aa96"
roll="e0bd85"

def parcel(p,x,y,z,tone=thin,n=0):
    p.slab(x,y+.052,z,.33,.103,.251,tone,PAPER,.018)
    for a in [-1,1]:
        p.box(x+a*.051,y+.103,z,.084,.002,.231,paper,PAPER,(0,a*.009,0))
        p.box(x+a*.101,y+.102,z,.046,.003,.232,"d8b882",PAPER)
    p.box(x+.004,y+.107,z,.167,.002,.228,["8c4632","cf9765","c37749","a36d4e"][n%4],PAPER)
    for d in [0,1]:
        w=.167 if d else .128
        p.pipe([(x+u*d,y+v,z+u*(1-d)) for u,v in [(-w,.002),(-w,.106),(w,.111),(w,.002),(-w,.002)]],.004,twine,FABRIC,6)
    bow(p,x,y+.116,z)

def bow(p,x,y,z):
    for s in [-1,1]:
        p.pipe([(x+s*a,y+b,z+c*s) for a,b,c in [(0,.0,.0),(.038,.012,.023),(.079,.012,.019),(.077,.009,-.011),(.063,.004,-.021),(.024,.001,-.015),(.0,.004,.0),(.034,.005,.034),(.061,.002,.056),(.118,.001,.076)]],.0033,twine,FABRIC,6)
    oval(p,(x,y+.008,z),(.013,.012,.008),"93291d",n=7,h=4)

def wrapper():
    p=Part("TyingTable")
    table(p,3.349,-2.632,2.121,1.36,.841,log,"966642")
    for i in range(9):
        p.box(3.351,.842,-3.254+i*.158,2.099,.004,.151,pick(["966845","8b623c","94613f"]),WOOD)
    for i in range(134):
        p.box(u(2.35,4.35),.845,u(-3.18,-1.966),u(.016,.124),.0009,u(.002,.006),pick(["a76d4f","bd8c59","795236"]),WOOD,u(-.119,.112))
    for i in range(21):
        p.slab(4.086+u(-.009,.009),.852+.004*i,-2.811+u(-.014,.014),.465,.003,.711,pick([thin,paper,roll,leaf]),PAPER,.004,.001,.02*i-.141)
    rod(p,2.503,.848,-3.136,.091,.168,wood)
    for i in range(24):
        brass_ring(p,(2.503,.862+i*.0056,-3.136),.073,.006,pick([twine,"b24129","b35032"]),FABRIC,22)
    for y in [.851,1.012]:rod(p,2.503,y,-3.136,.089,.014,"cab792",WOOD,20)
    for i in range(3):
        p.slab(4.107,.943+.0014*i,-2.773,.169,.001,.284,["b24d2c","c7854d","ad4d2e"][i],PAPER,.001,.0002,.212-.107*i)
    for s in [-1,1]:
        brass_ring(p,(4.014+s*.031,.853,-2.182),.03,.006,"343535",METAL,15)
        p.rod((4.019+s*.022,.854,-2.184),(4.223,.852,-2.287+s*.019),.006,bare,METAL,6)
    for i in range(9):
        p.box(2.425,.846,-2.401+i*.035,.069 if i%4==0 else .033,.003,.008,"472e27",WOOD)
    p.finish()
    p=Part("ParcelCore")
    p.slab(0,.003,0,.368,.006,.369,leaf,PAPER,.005)
    for i in [-1,1]:
        for k in [-1,1]:pastry(p,.089*i,.009,.09*k,.086,.073,int(k>0))
    for i in range(43):
        x=u(-.174,.174)
        z=u(-.174,.174)
        if abs(x)>.033 and abs(z)>.033:continue
        oval(p,(x,.019,z),(.004,.005,.007),pick(["aa6346","e0b268","ad5532"]),n=5,h=3)
    p.finish(CEN)
    for n in range(4):
        w=.183 if n<2 else .182
        h=.087+n*.0018
        p=Part("FoldWall"+str(n))
        p.box(0,.000,0,2*w,.002,h,thin if n%2 else leaf,PAPER)
        for s in [-1,1]:
            p.box(s*(w-.03),.001,.001,.041,.001,.061,paper if n%2 else "b79567",PAPER,.373*s)
        p.finish(CEN)
        p=Part("FoldWing"+str(n))
        z=.107
        p.box(0,.0,0,2*w,.0015,z*2,thin if n<2 else "d2ac75",PAPER)
        for j in range(22):
            a=u(-.154,.154)
            b=u(-.106,.106)
            p.box(a,-.0011,b,u(.008,.042),.0005,u(.001,.003),pick(["dab98d","c09763"]),PAPER,u(-.241,.119))
        p.box(0,-.0019,z-.012,2*w-.003,.0009,.005,"c4a06a",PAPER)
        p.finish(CEN)
    p=Part("ParcelTicket")
    p.slab(0,0,0,.218,.0017,.299,"a24934",PAPER,.006,.0003,.015)
    for s in [-1,1]:
        for n in [0,1]:
            p.box(0,.001,s*(.138-.003*n),.201,.001,.0013,"cb8752",PAPER)
            p.box(s*(.099-.003*n),.001,.0,.0013,.001,.277,"cb8752",PAPER)
    # A printed moon behind a bent reed, with a pair of windows in the water.
    rod(p,0,.001,-.035,.066,.001,"dbad60",PAPER,30)
    for i in range(5):
        p.box(-.028,.003,-.036+.009*i,.137,.001,.004,"a84b32",PAPER)
    for i in range(3):
        p.box(.013,.003,.04+i*.011,.161-i*.03,.001,.004,"ddaa5d",PAPER)
    for i in range(6):
        x=-.061+.024*i
        p.box(x,.004,.104,.019,.001,.003,"d3a363",PAPER)
    p.finish(CEN)
    p=Part("LittleKnot")
    bow(p,0,0,0)
    p.finish(CEN)

def broken():
    # A torn edge faces the other half. Crumbs, seeds, peanuts and rock sugar
    # are modelled on the interior. Hold both pieces to draw out a strand.
    for side in [-1,1]:
        p=Part("RightBite" if side==1 else "LeftBite")
        n=24
        base=[]
        for i in range(n+1):
            a=pi*i/n
            s=.137 if i%2 else .129
            base.append((side*sin(a)*s,cos(a)*s))
        base.extend([(.008*sin(j*2.7),-.129+.0129*j) for j in range(1,20)])
        for j,(x,z) in enumerate(base):
            x1,z1=base[(j+1)%len(base)]
            for k,(h,h2,s,s2,c) in enumerate([(0,.009,.946,1.,"a35f29"),(.009,.055,1.,1.,"9d5b2e"),(.055,.065,1.,.941,"d28e44")]):
                if j>=n and k==1:c=pick(["916130","915733","995d36","875334"])
                line=[(x*s,h,z*s),(x*s2,h2,z*s2),(x1*s2,h2,z1*s2),(x1*s,h,z1*s)]
                p.add(line,[(0,1,2,3) if side<0 else (3,2,1,0)],c,PAINT)
            p.add([(side*.043,.065,0),(x*.941,.065,z*.941),(x1*.941,.065,z1*.941)],[(0,1,2) if side>0 else (2,1,0)],"cf853b",PAINT)
        for j in range(22):
            z=u(-.113,.113)
            oval(p,(side*.003,u(.017,.046),z),(.013,.008,u(.006,.014)),pick(["e1ab69","b77236","ca7958","e6c491","dd9851","c19b56","69482f"]),n=6,h=4,rough=.134)
        for r in [.108,.093]:
            p.pipe([(sin(a*pi/24)*r*side,.066,cos(a*pi/24)*r) for a in range(25)],.004,"955329",PAINT,6)
        for k in range(4):
            a=pi*(k+.5)/4
            p.pipe([(.018*side,.067,0),(.062*side*sin(a-.283),.068,.062*cos(a-.283)),(.081*side*sin(a),.069,.081*cos(a)),(.062*side*sin(a+.283),.068,.062*cos(a+.283)),(.017*side,.067,0)],.005,"ae6029",PAINT,7)
        p.finish((2.637,.839,1.032))
