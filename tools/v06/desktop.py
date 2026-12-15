"""June 2006. Looking straight down at the desk.
The print stack on the right belongs to the player, its contents are supplied
by Godot. The camera gate is 696 x 391.5 mm. All modelling in metres.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

clear()
rng=Random(61022)
MILK='ede2c5'
INK='232827'
GOLD='d5974e'
NAVY='375276'
BRICK='993d32'
PINE='285756'
q=Part('Desk')

def ring(q,x,y,z,r,wire,c,n=42):
    q.pipe([(x+r*cos(tau*i/n),y,z+r*sin(tau*i/n)) for i in range(n)],wire,c,METAL,6,True)

def vertical(q,x,y,z,r,h,c,n=28,top=None,tag=METAL):
    q.rod((x,y,z),(x,y+h,z),r,c,tag,n,top)

q.slab(0,-.016,0,1.172,.03,.564,'6b4a34',WOOD,.013,.0024)
for i,(z,d) in enumerate([(-.206,.149),(-.062,.138),(.080,.146),(.217,.127)]):
    q.slab(0,-.006,z,1.168,.012,d-.00072,['916748','9f7350','956747','9e6f48'][i],WOOD,.004,.00065)
for i in range(119):
    x=rng.uniform(-.434,.394)
    z=rng.uniform(-.234,.212)
    a=rng.uniform(-.43,.49)
    if i%9==0: a+=1.272
    q.start((x,.00006,z),a)
    w=rng.uniform(.002,.051)
    q.add([(0,0,0),(w*.33,0,-.00021),(w*.64,0,0),(w,0,.00016),(w*.54,0,.00029)],
      [(4,3,2,1,0)],rng.choice(['66422b','c29860','644831','785437']),WOOD)
q.start()
for x,z in [(-.293,-.099),(.315,-.101),(-.296,.126),(.312,.128)]:
    vertical(q,x,.00024,z,.0055,.00053,'5c4131')
    vertical(q,x,.00054,z,.00445,.00074,'898378')
    q.box(x,.00136,z,.001,.00031,.008,'46342c',METAL,rng.random()*3.)
# Incised tally. The second game ended before they had a chance to keep score.
for i in range(3):
    q.start((-.04+i*.0168,.00028,-.176+i*.0012),.094)
    for j,(x,z,w,a) in enumerate([(0,0,.013,.018),(.001,.006,.012,1.60),(.003,.005,.005,.067),(-.004,.009,.008,1.5),(.0003,.012,.014,-.068)]):
        if i==2 and j>1:break
        q.box(x,.0,z,w,.00017,.00073,'4e3528',WOOD,a)
        q.box(x,-.00004,z+.00037,w,.00015,.00047,'d39b66',WOOD,a)
q.start()
q.finish()

def pencil(q,x,y,z,length,a,c,stub=False):
    q.start((x,y,z),a)
    q.rod((0,0,0),(length-.015,0,0),.0038,c,WOOD,6)
    for j in range(6):
        t=tau*(j+.5)/6
        y0,z0=cos(t)*.00331,sin(t)*.00331
        q.rod((.001,y0,z0),(length-.015,y0,z0),.00048,'e7c470',WOOD,5)
    q.rod((length-.015,0,0),(length-.002,0,0),.0038,'e2b778',WOOD,7,.00086)
    q.rod((length-.002,0,0),(length,0,0),.00086,INK,METAL,7,.00014)
    if not stub:
        q.rod((-.005,0,0),(.006,0,0),.00391,'afa999',METAL,14)
        for d in [-.004,-.003,.003,.004]:
            q.rod((d,0,0),(d+.00058,0,0),.00424,'747065',METAL,14)
        q.rod((-.011,0,0),(-.005,0,0),.00354,'b7675a',FABRIC,10)
    else:q.rod((-.00065,0,0),(.0005,0,0),.0039,'dab988',WOOD,6)
    q.start()

# Two crown caps from the pavilion. Crimped sheet metal, not plain cylinders.
def cap(q,x,z,c,rotation):
    q.start((x,0,z),rotation)
    layer=[]
    faces=[]
    n=84
    for j,(y,rad,k) in enumerate([(.0003,.0152,.0009),(.0041,.0143,.00072),(.0067,.0139,.00018),(.007,.0127,0.)]):
        for i in range(n):
            a=tau*i/n
            r=rad+k*cos(a*21)
            layer.append((r*cos(a),y+(k*.24)*cos(a*21),r*sin(a)))
            if j:
                u=n*j+i
                v=n*j+(i+1)%n
                faces.append((u-n,u,v,v-n))
    q.add(layer,faces,c,METAL,False)
    vertical(q,0,.0057,0,.013,.0014,c)
    ring(q,0,.00715,0,.01146,.00053,'e2bb68')
    ring(q,0,.00722,0,.00873,.00026,MILK)
    points=[]
    for i in range(10):
        a=tau*i/10-.38
        r=.0074 if i%2==0 else .00357
        points.append((r*cos(a),.0073,r*sin(a)))
    q.add(points,[tuple(reversed(range(10)))],MILK,PAPER)
    q.start()

q=Part('Caps')
cap(q,-.066,-.13,BRICK,.26)
cap(q,-.0238,-.1235,NAVY,.76)
q.finish()
q=Part('Pencils')
pencil(q,-.0475,-.0003+.0042,.125,.136,1.184,'a83128')
pencil(q,-.0143,.0042,.119,.074,1.323,PINE,True)
# Small shavings left by the handheld sharpener.
for i in range(19):
    x,z=rng.uniform(-.058,-.023),rng.uniform(-.036,.038)
    a=rng.uniform(-2.,2.)
    q.start((x,.00042,z),a)
    if i%4==0:
        pts=[]
        for j in range(9):
            b=j*.22
            pts.extend([(.002*cos(b),.00042*sin(b*4.),.002*sin(b)),(.009*cos(b),.002+.0015*sin(b*3),.009*sin(b))])
        q.add(pts,[(k,k+1,k+3,k+2) for k in range(0,16,2)],'cf9e5a',WOOD,True)
        q.pipe(pts[1::2],.00049,'993936',WOOD,5)
    else:q.rod((0,0,0),(.0014,.00011,.001),.00056,'353638',METAL,4)
q.start()
q.finish()

q=Part('PencilBox')
origin=(.185,.0,-.221)
tilt=-.213
q.start(origin,tilt)
q.slab(0,.009,0,.206,.018,.079,'315a59',METAL,.012,.002)
q.slab(0,.019,0,.2068,.003,.0793,'a69e7a',METAL,.012,.001)
q.slab(0,.0208,0,.2019,.001,.0755,'e1ca95',METAL,.011,.00052)
q.slab(0,.0215,0,.198,.001,.072,'2e615b',METAL,.011,.00041)
q.slab(0,.0238,.037,.031,.009,.0059,'606d62',METAL,.003,.0009)
q.slab(0,.0265,.039,.026,.005,.005,'d5bd91',METAL,.0017,.0004)
# Silk-screened bicycle on the lid.
for x in [-.064,-.025]:
    ring(q,x,.02227,.006,.012,.00091,MILK)
    for i in range(11):
        a=i*tau/11
        q.rod((x,.02229,.006),(x+.0114*cos(a),.02229,.006+.0114*sin(a)),.00021,'bbbea2',METAL,4)
for row in [[(-.064,.006),(-.049,-.012),(-.042,.007),(-.064,.006)],[(-.025,.006),(-.033,-.018),(-.027,-.024)],[(-.049,-.012),(-.033,-.014),(-.042,.007)],[(-.054,-.013),(-.044,-.014)]]:
    q.pipe([(a,.02242,b) for a,b in row],.00113,'e7ba69',METAL,6)
for k in range(7):
    x=.047+k*.0068
    q.box(x,.02234,.011,.003,.0001,.032,'d4a461',PAPER,.54)
for k in range(37):
    x=rng.uniform(-.09,.09)
    z=rng.choice([-.033,.033])
    q.box(x,.02249,z,.0021,.00012,.00073,'927956',PAPER,rng.uniform(-.7,.89))
q.start()
q.finish()

q=Part('Measure')
q.start((.205,0,.187),.193)
q.slab(0,.0016,0,.22,.003,.029,'c8ac7d',WOOD,.0013,.00057)
for i in range(201):
    d=.009 if i%10==0 else (.006 if i%5==0 else .0031)
    q.box(i*.001-.1,.0032,-.0144+d*.5,.00033,.00021,d,'4b3c32',PAPER)
    if i%10==0:q.box(i*.001-.1,.0032,.0034,.00147,.00021,.00141,'793d2f',PAPER,.66)
q.start()
q.finish()

q=Part('Erase')
q.start((.33,0,.098),-.327)
q.slab(0,.0065,0,.049,.013,.0237,'bdad92',FABRIC,.0042,.0026)
q.slab(-.0043,.0066,0,.031,.0138,.0241,'394e66',PAPER,.00164,.00043)
q.box(-.0043,.01357,.0031,.0308,.00016,.0091,'c5d5bf',PAPER)
for i in range(4):
    q.box(-.012+i*.0035,.01379,.0031,.00121,.0002,.008,'8d3728',PAPER,.32)
for i in range(19):
    q.box(.0219+rng.uniform(-.0015,.0015),.01278,rng.uniform(-.0085,.0085),rng.uniform(.001,.003),.00038,.00071,'716553',FABRIC,.211)
q.start()
q.finish()

q=Part('Paperclip')
for x,z,a,c in [(-.136,-.197,.524,'c48f4d'),(-.117,-.168,-.809,'97998d'),(.314,-.096,.701,'bd7934')]:
    q.start((x,.00098,z),a)
    pts=[(-.0037,0,.003)]
    for j in range(13):pts.append((-.0037*cos(pi*j/12),.00041,-.011-.0037*sin(pi*j/12)))
    for j in range(13):pts.append((.00069+.003*cos(pi*j/12),.00055,.011+.003*sin(pi*j/12)))
    for j in range(13):pts.append((-.0002-.0022*cos(pi*j/12),.00017,-.009-.0022*sin(pi*j/12)))
    pts.append((.0023,.00011,.007))
    q.pipe(pts,.00052,c,METAL,6)
q.start()
q.finish()
output("ReturnDesk06",(.091,.57,.072),(0,.0,0))
