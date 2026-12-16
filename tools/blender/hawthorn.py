"""The other side of October's potato field. The ridge has no portals.
Cross-sections, tree roots and low walls match upland.gd. The mandarin
sits on a folded handkerchief, each piece of skin has its own hinge.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import blade,oval
from hillside import quilt
from october import poplar,grass,stone,soil,leaf,hay
r=Random(19951008)
u,one=r.uniform,r.choice
h=6.24
# Each rest on the climb coincides with a bend.
trail=[(-10.76,0.,2.873),(-14.,.945,2.873),(-19.,2.47,5.17),(-24.,4.01,1.26),(-29.,5.55,2.78),(-32.,h,2.814)]
dirt=["a88359","ae8b5e","a68258","a5865f","ab885c"]
bank=["928157","938155","957f52","998455","9d8658","8f7c52"]
chalk=["b69c75","be9a6d","ba9872","aa885c"]
moss=["747344","6f7344","7f865f","7a7b55"]
tint="514633"
cloth=(-37.982,h+.352,.989)
fruit=(-37.986,h+.432,1.025)
def at(x):
    for (a,b,c),(i,j,k) in zip(trail,trail[1:]):
        if x>=i:
            t=max(0.,(a-x)/(a-i))
            return b+(j-b)*t,c+(k-c)*t
    return h,2.814

def footpath():
    p=Part("TwoBends")
    bed=[];dips=[[],[]];strip=[]
    for i in range(87):
        x=max(-32.,-10.76-i*.248)
        y,z=at(x)
        ls=(-1.82,-1.11,-.69,-.33,0,.34,.81,1.15,1.82)
        bed.append([(x,y+u(-.015,.011),z+d+(u(-.07,.07) if abs(d)<1.55 else .0)) for d in ls])
        centre=.29*sin(x*1.37)+.23*cos(x*.56)
        strip.append([(x,y+.014+u(.0,.009),z+centre+d+u(-.11,.11)) for d in (-.62,-.233,.18,.625)])
        for j,side in enumerate([-1,1]):
            bank_height=(.96+.37*sin(x*1.112)) if j==0 else -.351
            points=[(x,y-.076,z+side*1.512),(x,y+bank_height*.159,z+side*1.848)]
            for k in range(7):
                drop=bank_height*(k+1)**.9 if k<3 else bank_height*1.7-1.451*(k-3)
                points.append((x,y+drop+u(-.183,.204),z+side*(2.255+k*(1.19 if not j else 1.55)+u(-.15,.165))))
            points.append((x,-6.,z+side*21))
            dips[j].append(points)
            if i%2==0:
                oval(p,(x,y-.058,z+side*u(1.46,1.88)),(u(.243,.47),u(.146,.44) if not j else u(.084,.299),u(.174,.39)),one(stone),ROAD,n=7,h=4,rough=.248,smooth=False)
            if i%3 or not j:
                grass(p,(x,y-.046,z+side*u(1.17,1.69)))
            if i in [9,10,15,19,42,43,44,45,46,47,55,65,71,72,80,82]:
                # Curled sunflower stems and the last empty husks.
                for j0 in range(4):
                    a=(2.4*j0+x)*side
                    b=V((x+u(-.13,.13),y-.044,z+side*u(1.22,1.576)))
                    c=b+V((.087*cos(a),u(.41,.89),.123*sin(a)))
                    p.rod(b,c,.008,one(hay),WOOD,5,.004)
                    for k in range(4):blade(p,b.lerp(c,.16*k+.17),a+2.391*k,.028,.254,.123,-.091,one(leaf+hay))
                    p.rod(c,c+V((.041,.149,.042)),.019,one(hay),FOLIAGE,5,.016)
        for j in range(4):
            a=z+u(-1.38,1.34)
            if j%2:
                oval(p,(x,y+.025,a),(u(.018,.081),u(.007,.038),u(.021,.076)),one(chalk+stone),ROAD,n=5,h=3,rough=.21,smooth=False)
            else:blade(p,(x,y+.049,a),u(.0,6.283),.027,.107,.02,.021,one(hay+leaf))
    quilt(p,bed,soil);quilt(p,strip,dirt)
    for bank_rows in dips:quilt(p,bank_rows,bank)
    p.finish()

def plateau():
    p=Part("OctoberWind")
    rows=[]
    for i in range(43):
        x=-32.-i*.29
        row=[]
        for j in range(58):
            z=-6.96+j*.29
            dist=max(0.,-x-41.,-z-4.,z-7.8)
            y=h+u(-.014,.014)-.452*dist**2
            row.append((x,y,z))
            if dist<.7 and i>1:
                if (z>7.1 or z< -3.33 or x< -40.1 or (x> -33. and abs(z-2.814)>1.81)) and j%2==1:
                    grass(p,(x,y,z))
                elif not (x< -36.31 and x> -39.83 and -.7<z<1.77) and r.random()<.053:
                    a=u(-3.,3.)
                    oval(p,(x,h+.006,z),(.094,.024,.052),one(moss),ROAD,rot=a,n=6,h=3,rough=.21)
                elif r.random()<.055:
                    blade(p,(x,y+.02,z),u(-3.,3.),.052,.134,.065,.015,one(hay))
        rows.append(row)
    quilt(p,rows,bank)
    for s in [-1,1]:
        quilt(p,[[pt if j==0 else (pt[0],-8.,pt[2]+s*5.) for pt in [row[0 if s<0 else -1] for row in rows]] for j in [0,1]],bank)
    # Under the path facing the valley, ochre loess eases into terraces.
    for i in range(53):
        x,z=(-32.,-6.92+i*.318)
        if abs(z-2.814)<1.797:continue
        p.box(x-.01,h-5.077,z,.33,10.,.399,one(bank),ROAD)
        oval(p,(x-.035,h-.028,z),(.358,.255,.297),one(bank+stone),ROAD,n=6,h=4,rough=.158,smooth=False)
    for i in range(6):
        x=-31.8+i*1.847
        for z in [-4.82,9.655]:
            if i and z>0:continue
            oval(p,(x,h-1.958-i*.575,z),(2.243,1.956,4.221),one(bank),ROAD,n=11,h=7,rough=.126,smooth=False)
    for j in range(59):
        z=-5.+j*.24
        if j%2:grass(p,(-41.07,h-.12,z))
        oval(p,(-41.19,h-.246,z),(.48,u(.367,.772),.483),one(soil),ROAD,n=7,h=5,rough=.196,smooth=False)
    # A single old tree. The trunk leans out; the crown hangs over the stone.
    p.start((-39.699,h-.26,-2.31),-.49)
    trunk=[(.0,-.47,.0),(.29,.65,.12),(.371,1.75,.166),(.731,2.63,.369),(.716,3.431,.461)]
    p.pipe(trunk,[.437,.348,.322,.26,.217],"5b4a32",WOOD,10)
    for k in range(7):
        a=k*2.439
        end=V((1.74*cos(a),u(-.11,.312),1.444*sin(a)))
        p.pipe([trunk[1],(.754*cos(a),.331,.766*sin(a)),end],[.214,.117,.018],"5a4937",WOOD)
    for k in range(12):
        a=k*2.4
        t=V(trunk[2+k%3])
        b=t+V((u(1.1,2.29)*cos(a)+.245,u(.74,2.566),u(1.121,2.236)*sin(a)))
        p.pipe([t,t.lerp(b,.541)+V((.188,.131,-.226)),b],[.173,.102,.04],"564936",WOOD)
        for j in range(5):
            c=b+V((cos(2.31*j+a)*u(.63,1.876),u(.32,1.875),sin(2.311*j+a)*u(.652,1.61)))
            p.rod(b,c,.043,tint,WOOD,6,.009)
            if j<4:oval(p,c,(u(.61,1.266),u(.324,.713),u(.706,1.247)),one(leaf+hay[:1]),FOLIAGE,n=8,h=5,rough=.19,smooth=False)
            for q in range(17):
                blade(p,c+V((u(-.71,.71),u(-.658,.095),u(-.61,.78))),u(0,6.),.081,.232,.131,u(-.23,.149),one(leaf+hay))
    p.start()
    for x,y,z,s in [(-38.,h,-1.628,1.),(-41.75,h-1.,5.,1.78),(-35.,h-.272,-4.382,.725),(-40.514,h-.102,7.,.82)]:
        oval(p,(x,y-.263,z),(1.634*s,1.223*s,1.478*s),one(soil),ROAD,n=18,h=9,rough=.098,smooth=False)
    for i in range(33):
        a=u(.0,tau)
        c=cos(a)*u(.182,1.475)
        b=sin(a)*1.242
        grass(p,(-38.+c,h+.66-.315*(c*c+b*b),-1.628+b))
    # Quiet green patches. Along the downhill edge the soil covers the bottom of the slab.
    p.slab(-38.12,h+.453,-.109,.736,.945,.173,"6b6559",ROAD,.05,.015,(-.118,-.034,.023))
    p.slab(-38.13,h+.471,.008,.633,.686,.029,"857c69",ROAD,.015,.01,(-.118,-.034,.023))
    for k in range(3):
        for j in range([4,6,4][k]):
            p.box(-38.129+(k-1)*.14,h+.671-j*.068,.036+(.24-j*.068)*.119,.024,.041,.003,"706452",ROAD,(-.116,0,.025))
    p.slab(-38.,h+.114,.702,1.432,.448,1.094,"827965",ROAD,.072,.018,(.011,-.019,.0))
    for i in range(49):
        x=-38.+u(-1.639,1.631)
        z=u(.159,2.)
        if abs(x+38)<.58 and z<1.:continue
        oval(p,(x,h+.018,z),(u(.032,.221),.019,u(.091,.175)),one(moss),ROAD,n=6,h=3,rough=.232,smooth=False)
    p.finish()

def still_life():
    p=Part("Offerings")
    p.slab(*cloth,.469,.014,.431,"cfc3a8",FABRIC,.02,.003,.12)
    for j in range(2):
        p.box(-37.795-j*.022,h+.36,.962,.006,.001,.419,"806354",FABRIC,.115)
        p.box(-38.,h+.36,.806+j*.021,.432,.001,.004,"948976",FABRIC,.116)
    # A thin, hexagonal glass and fruit in syrup. A wet ring under the lid.
    for x,z,a,b,colors in [(-37.623,.648,.057,.139,["93745a","815741","b5a686"]),(-38.441,.606,.092,.21,["64705a","b18536","cdac65"])]:
        p.rod((x,h+.344,z),(x,h+.354,z),a*.812,"859384",METAL,12)
        p.rod((x,h+.354,z),(x,h+b+.296,z),a*.791,colors[1],PAINT,12,a)
        p.rod((x,h+b+.296,z),(x,h+b+.341,z),a,colors[2],METAL,12,a*.956)
        p.rod((x,h+b+.34,z),(x,h+b+.343,z),a*.839,colors[0],PAINT,12)
        p.pipe([(x+cos(i*tau/12)*a*.96,h+.34+b,z+sin(i*tau/12)*a*.96) for i in range(12)],.005,"ded9bc",PAINT,5,True)
        p.rod((x-a*.271,h+.374,z+a*.812),(x-a*.306,h+.317+b,z+a*.922),.0041,"d4bd86",PAINT,5)
    p.rod((-38.429,h+.349,.892),(-38.429,h+.362,.892),.093,"92743e",METAL,14)
    p.rod((-38.429,h+.362,.892),(-38.429,h+.364,.892),.075,"5b5734",METAL,14)
    oval(p,(-38.12,h+.423,.518),(.085,.082,.086),"b44930",PAINT,n=13,h=9)
    p.rod((-38.12,h+.491,.517),(-38.135,h+.537,.493),.005,tint,WOOD)
    p.finish()

def mandarin():
    # The axis for each flap runs tangent to the base of the fruit.
    amax=pi/8
    def at(phi,yaw,radius):
        return V((sin(yaw)*cos(phi)*radius,sin(phi)*radius*.887,cos(yaw)*cos(phi)*radius))
    def draw_skin(p,radius,col,inside):
        pts=[];faces=[]
        for j in range(17):
            for i in range(9):
                yaw=amax*(i/4.-1)
                phi=-1.282+j*2.913/16
                q=at(phi,yaw,radius*(1.+.008*sin(j*2.3+i*1.15)))
                if j==16:q.y-=.0039
                pts.append(q-pivot)
                if not i or not j:continue
                k=9*j+i
                ids=(k-10,k-9,k,k-1)
                faces.append(ids[::-1] if inside else ids)
        p.add(pts,faces,col,PAINT,True)
        return pts
    pivot=V((0,-.067,.019))
    for i in range(8):
        p=Part("Rind"+str(i))
        outside=draw_skin(p,.0825,one(["ce681c","d57424","d97927","d77822"]),False)
        inside=draw_skin(p,.077,"e8c481",True)
        ring=list(range(9))+[j*9+8 for j in range(1,17)]+list(range(151,143,-1))+[j*9 for j in range(15,0,-1)]
        for a,b in zip(ring,ring[1:]+ring[:1]):
            p.add([outside[b],outside[a],inside[a],inside[b]],[(0,1,2,3)],"efc377",PAINT)
        for j in range(68):
            yaw=u(-amax*.985,amax*.985)
            phi=u(-1.23,1.311)
            pt=at(phi,yaw,.08299)-pivot
            oval(p,pt,(.00086,.000793,.00087),one(["eca239","b95b21","ea923d"]),PAINT,n=4,h=2,smooth=False)
        # Author in the assembled pose for Blender inspection.
        o=p.finish(V(fruit)+rotation(i*tau/8)@pivot)
        o.rotation_euler.z=i*tau/8
    p=Part("Pulp")
    for i in range(8):
        a=tau*i/8
        pts=[];faces=[]
        for j in range(17):
            phi=(j-8)*1.563/8.
            for k in range(9):
                d=(k-4)/4.
                new=at(phi,a+d*amax*.992,.0753-.003*(abs(d)**4))
                pts.append(new)
                if j==0 or k==0:continue
                q=j*9+k
                faces.append((q-10,q-9,q,q-1))
        p.add(pts,faces,one(["f3aa43","e8a041","f1b14c"]),PAINT,True)
        for j in [0,8]:
            p.pipe([pts[9*k+j] for k in range(17)],.00136,"f5d68e",PAINT,5)
        for j in range(13):
            t=u(-1.29,.816);b=a+u(-.31,.31)
            d=[at(t+.069*k,b+sin(k*.769)*.014,.07581) for k in range(r.randint(2,6))]
            p.pipe(d,.000485,"f3c379",PAINT,4)
    oval(p,(.0,.062,.0),(.008,.006,.008),"efd5a7",n=8,h=4)
    p.finish(fruit)

if __name__=="__main__":
    clear()
    footpath()
    plateau()
    still_life()
    mandarin()
    output("Hawthorn08",(-34.811,h+1.447,4.014),(-37.99,h+.625,.212))
