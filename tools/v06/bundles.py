"""Book bindings, woven sacks and other folding things at the school gate."""
from forms import *
from random import Random
rng=Random(67014)
pal=['43655b','384666','ac5644','a3895b','c4b28a','676f71','878b82','994834','6e8490','844738','5a554e']

def exercise(i,bg,rib,t,origin):
    # Ready to lie flat or face the camera. Local +X points to the fore edge,
    # +Y to the top of the page and +Z out of the cover.
    p=Part('Volume'+str(i))
    p.box(0,0,-.5*t,.221,.307,.002,bg,PAPER)
    p.box(.0004,0,0,.217,.302,t-.0018,'ded0ae',PAPER)
    for j in range(14):
        z=t*((j+1)/15.-.5)
        p.box(.109,0,z,.0008,.301,.00077,rng.choice(['c7b288','e9dfc4','c7c09d']),PAPER)
        p.box(.0004,-.1512,z,.217,.001,.00067,rng.choice(['96866e','b3a183','efe1c5']),PAPER)
    p.rod((-.11,-.154,0),(-.11,.154,0),t*.5+.0005,bg if i!=1 else rib,FABRIC,16)
    for y in [.116,.131,-.099]:
        p.rod((-.11,y,0),(-.11,y+.003,0),t*.5+.00083,rib,FABRIC,16)
    p.box(.002,0,.499*t,.215,.301,.001,'eaddbd',PAPER)
    for j in range([3,1,4][i]):
        p.box(.114,.116-j*.051,.28*t-j*.004,.023,.029,.0008,['c7973a','989371','a7503f','739da3'][j],PAPER)
    node=p.finish(origin)
    node.rotation_euler=(-pi/2,0,0)
    p=Part('Cover'+str(i))
    p.box(.109,.0,0,.22,.307,.0017,bg,PAPER)
    p.box(.011,0,.0008,.004,.303,.0011,rib,FABRIC)
    p.box(.003,0,0,.005,.307,.003,bg,FABRIC)
    p.box(.111,0,-.001,.212,.299,.0007,'c5bf9f',PAPER)
    # A folded corner, dog-eared and rubbed bare.
    p.add([(.217,-.151,.001),(.218,-.132,.001),(.196,-.151,.001)],[(0,1,2)],'c7bd99',PAPER)
    node=p.finish((origin[0]-.11,origin[1]+.5*t+.002,origin[2]))
    node.rotation_euler=(-pi/2,0,0)

def parcel(q,p,yaw,n,w,d):
    for k in range(n):
        q.start((p[0]+rng.uniform(-.008,.008),p[1]+.016+k*.0324,p[2]+rng.uniform(-.009,.009)),yaw+rng.uniform(-.043,.043))
        width=w*rng.uniform(.917,1.033)
        depth=d*rng.uniform(.94,1.022)
        c=rng.choice(pal)
        q.box(.0,0,0,width,.03,depth,rng.choice(['c3b694','cdbe99','ab9c79','d8cbad']),PAPER)
        q.box(0,.0153,0,width+.004,.002,depth+.004,c,PAPER)
        q.box(0,0,depth*.501,width,.032,.004,c,PAPER)
        for j in range(2):
            q.box(width*(j-.5)*.74,0,depth*.5+.003,.005,.032,.0015,'cdb484',PAPER)
        q.box(.008,.002,depth*.5+.003,.091,.006,.002,'d1c5a7',PAPER)
        if k==n-1:
            q.box(0,.01655,-depth*.24,width*.646,.0007,.029,'a59d85',PAPER)
            q.box(0,.017,-depth*.24,width*.49,.001,.011,c,PAPER)
    q.start(p,yaw)
    h=.0324*n
    for x in [-.091,.09]:
        for shift in [0,.0046]:
            r=.5*d+.014+shift
            q.pipe([(x+.007,.006,-r),(x,h+.006,-r),(x+.003,h+.008,r),(x+.005,.0,r),(x+.007,.006,-r)],.00239,'d4bb87',FABRIC,5,True)
    for k in range(2):
        q.pipe([(-.091,h+.006,.045),(-.096,h+.045,.065-.041*k),(-.059,h+.009,.015-k*.047)],.00232,'cdb581',FABRIC,5)
    q.start()

def crate(q,p,yaw):
    q.start(p,yaw)
    for a in [-1,1]:
        q.box(.28*a,.152,0,.005,.305,.388,'72563b',PAPER)
        q.box(0,.152,a*.193,.56,.304,.006,'9b7c52',PAPER)
        q.box(.0,.161,a*.198,.048,.30,.004,'b89d6c',PAPER)
        q.box(.314*a,.36,0,.153,.007,.38,'99784c',PAPER,(0,0,.88*a))
        q.box(0,.314,.264*a,.551,.006,.142,'af9465',PAPER,(-a*.14,0,0))
    q.box(-.107,.126,.202,.211,.101,.003,'cdc2a3',PAPER)
    for j in range(25):q.box(-.157+.0045*j,.119,.204,rng.uniform(.00055,.005),.047,.001,'4d4b45',PAPER)
    for i in range(12):
        q.box(-.237+i*.043,.16,.018,.04,rng.uniform(.298,.412),.224,rng.choice(pal),PAPER,(0,0,.117))
    q.start()

def chair(q,p):
    q.start(p,-.337)
    for side in [-1,1]:
        q.pipe([(.215*side,0,.191),(.181*side,.343,.161),(.171*side,.38,.115),(.171*side,.4,-.154),(.171*side,.756,-.202)],.018,'414243',METAL,7)
        q.rod((.211*side,.013,-.215),(.17*side,.4,-.144),.017,'595851',METAL,8)
    q.slab(.0,.423,.0,.43,.047,.394,'914e36',WOOD,.036,.006)
    q.box(.0,.711,-.172,.447,.176,.035,'85452b',WOOD,(-.134,0,0))
    q.start()

def hessian(q,p,yaw,seed):
    # A soft, sagging gathered sack with pinched seams. Bands run along
    # the actual weave, not horizontal world coordinates.
    rand=Random(seed)
    q.start(p,yaw)
    n=32
    rings=[(.0,.177),(.023,.237),(.121,.256),(.142,.242),(.269,.263),(.329,.243),(.37,.251),(.491,.238),(.527,.214),(.589,.178),(.623,.127),(.674,.048),(.707,.037),(.791,.104)]
    pts=[]
    for y,r in rings:
        for i in range(n):
            t=tau*i/n
            f=.913+.055*cos(t*4.)+.038*cos(t*7.-y*4)+.07*rand.random()+max(y-.46,.0)*.38*sin(t*11.)
            pts.append((r*cos(t)*f+.099*y,y+rand.uniform(-.014,.01)*min(1.,y*12)+max(y-.707,0)*.49*cos(3*t),r*f*.866*sin(t)+.157*y))
    for k in range(len(rings)-1):
        for j in range(n):
            i=k*n+j
            h=k*n+(j+1)%n
            q.add([pts[i],pts[i+n],pts[h+n],pts[h]],[(0,1,2,3)],('577e72' if seed==16 else 'a46753') if (j%8 in (2,3) or k==3 and j%6==0) else rng.choice(['b1af8b','b5b894','b3ac89']),FABRIC)
    for i in range(2):q.rod((.067,.679+i*.009,.105),(.067,.685+i*.009,.105),.065,'674534',FABRIC,10)
    q.pipe([(.06,.679,.125),(.131,.664,.153),(.121,.634,.213),(.105,.57,.244),(.207,.543,.25)],.0037,'744d37',FABRIC)
    q.start()

def canopy(q,p):
    q.start(p)
    steel='888576'
    q.slab(.0,.042,.0,.409,.092,.41,'726e5d',ROAD,.047,.024)
    q.rod((0,0,0),(0,2.72,0),.023,'7e8479',METAL,11,.015)
    q.rod((0,.237,0),(0,.397,0),.028,'565446',METAL,10)
    q.rod((0,1.72,0),(0,2.402,0),.021,'63665c',METAL,10)
    q.rod((0,2.16,0),(0,2.287,0),.039,'534a41',METAL,9)
    q.start((0,2.619,0),(.034,0,-.043))
    n=12
    def cloth(i,j,r):
        theta=tau*(i+.12)/n
        a=V((sin(theta),0,cos(theta)))
        b=V((sin(theta+tau/n),0,cos(theta+tau/n)))
        d=a.lerp(b,j/8.)
        t=sin(pi*j/8.)
        return d*(r*1.621)+V((0,-.158*r-.322*r*r-.039*t*r+.017*r*cos(i*18.2),0))
    for i in range(n):
        c='235555' if i%2==1 else 'a8b69b'
        if i in [3,9]:c='94432e'
        for k in range(4):
            for j in range(8):
                pts=[cloth(i,j,k*.25),cloth(i,j+1,k*.25),cloth(i,j+1,(k+1)*.25),cloth(i,j,(k+1)*.25)]
                q.add(pts,[(0,2,3)] if k==0 else [(0,1,2,3)],c,FABRIC,True)
        aa=[]
        bb=[]
        for j in range(9):
            pt=cloth(i,j,1.)
            foot=pt-V((0,.092+.044*sin(pi*j/8.)+.006*sin(j*5.626),0))
            aa.append(foot)
            bb.append(pt)
            if j:q.add([bb[-2],pt,foot,aa[-2]],[(0,1,2,3)],c,FABRIC)
        q.pipe(aa,.0058,'c3b998',FABRIC,5)
        q.pipe([cloth(i,0,k*.25)-V((0,.007,0)) for k in range(5)],.0067,steel,METAL,6)
        q.rod((0,-.389,0),cloth(i,0,.5),.0068,steel,METAL,5)
    q.rod((0,-.01,0),(0,.069,0),.039,'653d2f',PAINT,10,.018)
    q.start()
