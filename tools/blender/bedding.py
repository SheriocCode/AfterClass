"""Hand-sewn details of the school dorm. All coordinates local to a bed.
Each quilt is a continuous piece of soft geometry with a tucked seam."""
from forms import *
from random import Random
from math import exp, atan2, sqrt
r=Random(30657)
STEEL='516968'
MILK='d3cdb4'

def cloth_grid(q,cols,rows,fn,col,tag=FABRIC,reverse=False):
    points=[fn(i/cols,j/rows) for j in range(rows+1) for i in range(cols+1)]
    tris=[]
    n=cols+1
    for j in range(rows):
        for i in range(cols):
            a=j*n+i
            tris.append((a,a+1,a+n+1,a+n) if not reverse else (a,a+n,a+n+1,a+1))
    q.add(points,tris,col,tag,True)

def padded(q,x,y,z,w,h,d,col,seed,fold=.028,curl=.08):
    # Capped super-ellipsoid. The side seam sinks in where the blanket folds.
    def arc(a):
        return (-1. if a<0 else 1.)*abs(a)**.35
    def v(u,t):
        a=tau*u; b=(t-.5)*pi
        xx=arc(cos(a))*arc(cos(b))
        zz=arc(sin(a))*arc(cos(b))
        yy=arc(sin(b))
        rumple=(sin(zz*8.7+xx*3.+.6*sin(zz*5.1+seed)+seed)*.45+
                sin(zz*17.+xx*2.4-1.51*sin(xx*2.+seed))*.18+
                sin(xx*5.3+zz*1.262+seed)*.48)
        lift=(1.-zz*zz)*.6+sin(xx*2.5+seed)*.34
        return (x+xx*w*.5+rumple*fold*.35,y+h*yy*.5+rumple*fold+lift*curl,z+zz*d*.5+rumple*fold*.61)
    cloth_grid(q,42,18,v,col,reverse=True)
    q.pipe([v(j/58,.505) for j in range(58)],.0032,'9e9f92',FABRIC,n=4,closed=True)

def quilt(q,y,seed):
    col,bar,edge=[('697680','88959b','536677'),('687265','7f8d79','525e54'),
        ('8e5550','ba7770','794946'),('677e89','91a5a0','526b7a'),
        ('958255','bfa26b','796741'),('485973','738197','434a61')][seed]
    pillow=['b7bba5','bcb6a1','beada0','d4cbb3','a6ad9d','92a4ae'][seed]
    q.slab(0,y-.033,0,.876,.082,1.931,'9ca298',FABRIC,.05,.014,0,3)
    padded(q,.02,y+.072,.716,.629,.133,.372,pillow,seed+.569,.017,.037)
    for j in range(2):
        q.pipe([(-.303+.033*j,y+.074,.69),(-.29+.033*j,y+.123,.608),
                (-.278+.033*j,y+.161,.668),(-.262+.033*j,y+.154,.772),(-.254+.033*j,y+.113,.866)],.004,bar,FABRIC,4)
    if seed in [1,4]:
        for i in range(3):
            padded(q,.037*i-.049,y+.055+i*.096,-.651+.009*i,.621,.101,.531,col if i!=1 else bar,seed+i,.009,.011)
        q.pipe([(-.212,y+.303,-.835),(.113,y+.314,-.839),(.313,y+.282,-.819),(.332,y+.179,-.788)],.007,edge,FABRIC)
        return
    # An arm's length of the duvet slides over the inner edge of the bed.
    hang= [ .326,.13,.208,.107,.17,.354 ][seed]
    zoff=[-.198,0.,-.246,-.14,0.,-.21][seed]
    def v(u,t):
        spill=max(0.,(u-.845)/.155)
        z=zoff+(t-.5)*1.405+.013*sin(9.*u+4.*t+seed)+.026*cos(5.*u+seed)
        x=-.417+.872*min(u/.845,1.)+.032*sin(spill*pi*.85)+.008*cos(z*19.+u*3.+seed)
        yy=y+.047+.019*sin(z*7.+x*9.+seed)+.06*exp(-((z+.451-.2*x)**2)*7.)
        yy+=.018*cos(z*18.+x+sin(seed+8.*x))+.037*sin(7.*x+seed)*cos(6.*z)
        yy+=.036*exp(-86*(x+.29)**2)+.064*exp(-74*(z-.28-.14*x)**2)
        yy-=spill**.82*(hang+.071*sin(5.*z+seed))
        return x,yy,z
    cloth_grid(q,23,33,v,col,reverse=True)
    for i in range(2):
        for t in [.041,.935]:
            q.pipe([v(j/24,t+.024*i) for j in range(25)],.007-i*.003,bar,FABRIC,4)
    if seed in [3,2]:
        for t in [.19,.33,.47,.61,.75]:
            q.pipe([v(j/24,t) for j in range(25)],.003,bar,FABRIC,4)
        for u in [.091,.36,.63,.88,.975]:
            q.pipe([v(u,j/32) for j in range(33)],.003,bar,FABRIC,4)
    q.pipe([v(1.,j/32) for j in range(33)],.011,edge,FABRIC,n=6)

def bunk(q,x,z,side,idx):
    q.start((x,0,z),pi if side<0 else 0.)
    for i in [-1,1]:
        for j in [-1,1]:
            a=.461*i; b=.997*j
            q.box(a,1.074,b,.041,2.14,.039,STEEL,METAL)
            q.box(a,.046,b,.048,.074,.049,'364544')
            q.slab(a,2.157,b,.046,.016,.049,'283133',r=.005,steps=2)
            for h in [.364,1.624]:
                q.box(a,h,b,.049,.085,.051,'617476',METAL)
                q.rod((a+.028*i,h,b),(a+.033*i,h,b),.009,'857e67',METAL,6)
        for h in [.362,.587,1.622,1.953,2.112]:
            q.box(0,h,.998*i,.932,.036,.036,STEEL,METAL)
        for j in [-1,0,1]:
            q.rod((j*.234,1.616,i*.999),(j*.234,1.955,i*.999),.0115,'516563')
        for h in [.364,1.622]:
            q.box(.454*i,h,0,.04,.066,2.,STEEL,METAL)
    for h in [.374,1.633]:
        q.box(0,h,0,.861,.025,1.93,'776249',WOOD)
        for j in range(6):
            q.box(.474,h+.017,r.uniform(-.92,.93),.003,.006,r.uniform(.017,.132),'9f9b78',METAL)
    q.pipe([(.463,1.628,-.403),(.463,1.89,-.403),(.463,1.924,-.39),(.463,1.947,-.355),
            (.463,1.947,.817),(.463,1.927,.857),(.463,1.881,.874),(.463,1.62,.874)],.0174,'71867d',n=8)
    for j in [-.125,.142,.409,.673]:
        q.rod((.461,1.629,j),(.461,1.93,j),.0096,STEEL)
    for j in [-.81,-.494]:
        q.pipe([(.478,1.636,j),(.527,1.58,j),(.587,.481,j),(.576,.416,j),(.466,.339,j)],.017,'5e7674')
    for j in range(4):
        y=.565+.275*j
        a=.589-.052*(y-.48)
        q.box(a,y,-.65,.062,.026,.312,'697c79',METAL)
        q.box(a,y+.014,-.65,.053,.002,.302,'948a66')
    quilt(q,.473,idx*2)
    quilt(q,1.733,idx*2+1)
    # Scratched locker, canvas holdall, towel over a rail.
    q.slab(-.035,.164,-.061,.845,.289,.839,['554e41','566472','634e42'][idx],FABRIC,.034,.009,.037*(1-idx))
    q.box(.391,.196,-.04,.023,.12,.27,'494235',WOOD)
    q.pipe([(.408,.203,-.121),(.448,.198,-.12),(.455,.184,-.096),(.455,.184,.025),(.443,.186,.048),(.407,.199,.05)],.009,'ad996b')
    q.box(.401,.241,-.246,.008,.062,.093,MILK,PAPER)
    q.box(.401,.256,-.247,.009,.008,.071,'985545',PAPER)
    if idx!=2:
        def v(s,t):return (.491+.013*sin(s*22+t*3)+.005*cos(41*s-3*t),1.967-t*(.541+.028*sin(s*6+1))+.012*cos(s*15),.242+s*.391-.018*t)
        cloth_grid(q,23,9,v,('ba9166','688783')[idx],reverse=False)
        for i in [.829,.889]:q.pipe([v(j/21,i) for j in range(22)],.0046,'d6c9ab',FABRIC,4)
    # Tape wrapped around the bottom rung and a pair of kicked-off slippers.
    for j in range(2):
        q.start((x+side*(.535+.102*j),0,z+.534-.266*j),side*(.534+j*.58)+idx*.571)
        q.slab(0,.028,0,.109,.029,.286,['445b73','907658','445757'][idx],r=.049,b=.008,rot=-.06)
        q.pipe([(-.05,.04,-.031),(-.048,.09,-.033),(-.021,.106,-.039),(.026,.106,-.04),(.049,.089,-.036),(.049,.04,-.033)],.019,'84958d',FABRIC)
    q.start()

def hanger(q,x,y,z,turn,col,step):
    q.start((x,y,z),turn)
    q.pipe([(0,-.088,0),(.014,-.057,0),(.038,-.032,0),(.034,.009,0),(.007,.027,0),(-.021,.019,0),(-.034,-.009,0),(-.027,-.033,0)],.0043,'948668')
    q.pipe([(-.224,-.18,0),(-.212,-.153,0),(0,-.083,0),(.219,-.152,0),(.226,-.177,0),(.192,-.187,0),(-.224,-.18,0)],.0057,'987949')
    def torso(u,t):
        a=u*tau
        w=.221+.014*cos(t*7+step)
        creases=.013*cos(a*11.-t*2.4)+.005*sin(a*19.+t*5.+step)
        return (cos(a)*w+t*.019,-.113-.643*t-.064*abs(cos(a))*(1.-t)+.014*cos(9.*u),sin(a)*(.057+creases)+creases)
    cloth_grid(q,36,11,torso,col)
    for s in [-1,1]:
        def arm(u,t):
            a=tau*u
            return (s*(.199+.078*sin(2.34*t)+cos(a)*(.061-.023*t)), -.156-.547*t+.026*sin(t*16.+step),sin(a)*(.066-.023*t)+.017*cos(9.*t+step)+.033*s*t)
        cloth_grid(q,14,14,arm,col)
        q.pipe([arm(.0 if s>0 else .98,j/18) for j in range(19)],.0063,'baad90',FABRIC,5)
    q.start()
