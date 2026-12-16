"""Three o'clock. Walk across the existing street, through the tunnel
or through the flour shop to the chalk court. Y is up in scene coordinates.
"""
import sys
from pathlib import Path
from random import Random
from math import sqrt
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import lathe, plant, thermos, wire, brass_ring
from town_strip import table, bench, window, ceiling, gable, sack, flake
from lanes import road_bike, locust

r=Random(2001072615)
u,pick=r.uniform,r.choice
blue="465e6a"
cream="d9ccaf"
pine="815c3b"
twine="746143"
iron="393f3c"
ochre="aa7e47"
red="995043"
dust="9e927e"
green="4b6a61"
card="ddcc9f"
chalk="e9dfc3"
bundles=["b59464","8e643d","a77f54","c9a16f","be915e"]
laundry=["e1cfaf","dadac5","748285","9e6e68","77826c","414a6a"]
X=5.382
Z=20.037
Y=.429
A=7.891

def hang(p,x,y,z,w,h,colour):
    p.box(x,y-h*.5,z,w,h,.024,colour,FABRIC)
    for j in range(3):
        p.box(x+(-.445+.403*j)*w,y-h*.512,z+.013,.038,h*.969,.038,colour,FABRIC)
    for s in [-1,1]:p.box(x+s*w*.431,y,z,.035,.107,.043,pine,WOOD,(.082,0,.094*s))
    p.box(x,y-h*.878,z+.02,w,.023,.035,cream,FABRIC)

def ribbon(p,x,y,z,w,h,a=.0,colour=red):
    p.box(x,y,z,w,h,.009,colour,PAPER,(0,0,a))
    for j in range(6):
        p.box(x+.012*sin(j*4.67)-a*(j-2.5)*h*.136,y+(j-2.5)*h*.136,z+.006,.072,.033,.01,"62352c",PAPER,(0,0,.526*cos(j*2.113)))

def house(p,x,z,w,d,paint):
    p.box(x,2.884,z,w,5.769,d,paint,WALL)
    p.box(x,.317,z,w+.033,.625,d+.034,"605e59",WALL)
    gable(p,x,z,w,d,5.764,True)
    p.box(x,2.863,z,w+.166,.161,d+.317,"a59b82",WALL)
    p.box(x,5.746,z,w+.326,.19,d+.487,"787161",WALL)

def railing(p,x,y,z,w):
    p.rod((x-w*.5,y,z),(x+w*.5,y,z),.022,green,METAL)
    p.rod((x-w*.5,y-.536,z),(x+w*.5,y-.536,z),.017,blue,METAL)
    for i in range(17):
        a=x+w*(i/16-.5)
        p.rod((a,y-.801,z),(a,y,z),.018 if i%4==0 else .009,blue,METAL,6)

def top_floor(p,x,y,w):
    p.box(x,y+1.411,.013,w,2.822,.292,"b6a286",WALL)
    p.box(x,y-.03,.323,w+.112,.151,1.127,dust,WALL)
    n=int(w//2.16)
    for j in range(n):
        a=x+w*((j+.5)/n-.5)
        window(p,a,y+1.421,.19,1.681,1.521,4,pick([pine,green,blue]))
        plant(p,a+.382,y+.608,.512,.098+.064*r.random())
    railing(p,x,y+.785,.854,w-.17)

def garages():
    p=Part("BlueShutters")
    house(p,-4.902,12.942,6.862,5.744,"a9977c")
    p.start((-4.902,0,10.066),pi)
    for j,c in enumerate(["536e78","557274","566669"]):
        x=2.223*(j-1)
        p.box(x,1.176,.086,2.075,2.32,.146,iron,METAL)
        for i in range(25):
            t=.119+i*.088
            p.box(x,t,.162,1.916,.087,.033,c,METAL)
            p.box(x,t+.037,.197,1.928,.018,.029,pick([c,blue,"495f63"]),METAL)
            if i%3==2:p.box(x+u(-.789,.71),t-.024,.181,u(.043,.266),.009,.023,"845841",PAINT)
        p.box(x,2.397,.124,2.129,.211,.314,green,METAL)
        p.box(x,1.761,.221,.394,.181,.026,"40505a",PAINT)
        p.slab(x,.477,.251,.276,.062,.117,iron,METAL)
        for s in [-1,1]:
            p.box(x+s*.991,1.166,.181,.065,2.299,.102,iron,METAL)
            if j==1:ribbon(p,x+.992*s,1.352,.242,.111,1.526,.016*s)
    top_floor(p,.0,2.926,6.88)
    hang(p,-1.981,3.779,.907,.927,1.277,"9e6059")
    hang(p,-.971,3.777,.919,.962,1.351,cream)
    p.start((-4.902,0,15.851))
    p.box(0.,1.445,0.,6.795,2.89,.104,"ac9c82",WALL)
    p.box(0.,.556,.064,6.798,1.104,.057,"6d7a6d",WALL)
    for j in range(3):
        x=(j-1)*2.179
        window(p,x,1.628,.132,1.697,1.328,5,green)
        window(p,x,4.376,.075,1.728,1.472,4,blue)
    flake(p,-.63,.55,.099,4.,.752,26,["927a61","937856","a88e66"])
    p.start()
    p.rod((-1.611,2.388,12.897),(-1.614,.155,12.887),.064,"645d50",METAL)
    p.finish()

def crossing():
    p=Part("WindTunnel")
    p.start((.113,0,10.065),pi)
    p.box(0.,2.923,-2.81,3.293,.392,5.914,"92856f",WALL)
    top_floor(p,0.,3.03,3.222)
    p.box(.0,4.44,-2.933,3.22,2.802,5.622,"b5a38b",WALL)
    gable(p,0.,-2.935,3.469,5.614,5.763,True)
    p.box(.0,2.642,.251,2.462,.438,.123,green,PAINT)
    for side in [-1,1]:
        x=side*1.542
        p.box(x,1.397,-2.802,.197,2.795,5.795,"a89880",WALL)
        p.box(x,.554,-2.802,.216,1.108,5.814,"6b8276",WALL)
        p.box(x,1.124,-2.802,.219,.048,5.816,blue,PAINT)
        for i in range(21):
            z=u(-5.574,-.17)
            y=u(.812,2.221)
            p.box(x-side*.114,y,z,.015,u(.087,.313),u(.062,.211),pick(["c3b595","b4a38d","aa8c68","8b867e"]),PAPER)
    p.start()
    ceiling(p,.0,13.24,2.197)
    for j in range(6):
        p.box(.011,.005,10.445+.898*j,3.112,.016,.017,"645e55",ROAD)
    for i in range(28):
        p.box(u(-1.336,1.481),.005,u(10.264,15.652),u(.016,.327),.007,.011,"99896c",ROAD,u(-.2,.2))
    p.finish()

def compound():
    p=Part("OldGrainStation")
    p.box(.65,-.098,15.931,18.027,.196,12.648,"8f8778",ROAD)
    for j in range(12):
        x=-7.498+j*1.493
        for k in range(4):
            p.box(x,.001,16.415+k*1.39,1.477,.009,1.372,pick(["958d7c","948979","8d8576","948977"]),ROAD)
    # Room for the hanging delivery basket, balconies are recessed beside it.
    p.box(.649,4.234,24.337,18.726,8.473,5.874,"b4a386",WALL)
    p.box(.656,.404,21.386,18.696,.783,.144,"635951",WALL)
    for j in range(3):
        y=j*2.778
        p.box(.601,y+2.783,21.368,18.924,.098,.26,"938f7c",WALL)
        for k in range(6):
            x=5.382+(k-4)*2.962
            if k in [1,3] and j==0:
                p.box(x,1.124,21.192,1.712,2.255,.304,"513829",WOOD)
                for a in [-.386,.386]:
                    p.box(x+a,1.094,21.022,.692,2.077,.052,green,PAINT)
                    p.box(x+a,1.606,20.986,.552,.886,.023,"333d39",PAPER)
                    for b in [-.226,.0,.226]:p.box(x+a,1.599+b,20.967,.562,.032,.059,green,PAINT)
                    ribbon(p,x+2.363*a,1.386,21.292,.143,1.553)
                continue
            p.start((x,.0,21.366),pi)
            window(p,.0,y+1.458,.0,2.041,1.389,5,pick([pine,green,blue]))
            if j>0:
                p.box(.0,y-.061,.318,2.782,.153,1.106,dust,WALL)
                railing(p,.0,y+.782,.845,2.698)
                if k!=4:
                    if k in [0,2,3]:plant(p,u(-.97,.65),y+.034,.562,.257)
                    if (j+k)%2:hang(p,.433,y+.794,.92,1.141,.994,pick(laundry))
                else:
                    p.box(.0,y+1.331,.106,.787,.954,.046,"bf8658" if j==1 else "65594f",PAPER)
                    p.box(-1.024,y+1.351,.188,.332,.409,.018,blue,PAINT)
            p.start()
    p.box(.684,8.48,24.342,19.571,.264,6.933,"837564",WALL)
    p.rod((X,8.025,21.437),(X,8.025,19.991),.063,pine,METAL)
    p.rod((X,8.001,20.372),(X,7.422,21.352),.043,iron,METAL)
    p.rod((X-.055,A,Z),(X+.057,A,Z),.143,"875533",METAL,12)
    for q in [-1,1]:
        p.box(X+.077*q,7.926,Z,.029,.214,.252,iron,METAL)
    p.pipe([(X,7.898,Z+.095),(X+.459,7.836,20.329),(X+.613,6.186,20.648)],.011,twine,FABRIC,6)
    for sign in [-1,1]:
        x=-8.319 if sign<0 else 9.612
        p.box(x,1.306,18.327,.192,2.657,6.326,"915f49",WALL)
        for j in range(19):
            p.box(x-sign*.098,.066+j*.139,18.204,.022,.012,6.142,"72503e",WALL)
        p.box(x,2.658,18.326,.318,.109,6.33,dust,WALL)
        house(p,x+sign*3.183,18.866,5.808,5.793,"998c75")
    for i in range(12):
        z=16.61+i*.315
        p.box(9.064,.509,z,.76,1.05,u(.23,.354),pick(bundles),WOOD,(u(-.2,.2),0.,0.))
    p.slab(-7.227,.414,16.859,1.212,.78,.853,"786f64",WALL,.081,.023)
    for j in range(4):plant(p,-7.628+.271*j,.813,16.836+.169*cos(3.261*j),.148)
    for i in range(4):
        wire(p,(-8.28,5.517+i*.714,16.211),(9.646,5.768+i*.618,16.673),u(.417,.871))
    bench(p,-3.482,16.336,2.522)
    plant(p,8.581,.021,20.356,.291)
    road_bike(p,(-3.61,.0,20.362),-.04)
    p.start()
    p.finish()
    # A clipped crown over the clothes lines, with a clear view up the hoist.
    crown=Part("CourtyardLocust")
    locust(crown,(0.,0.,0.),1203)
    tree=crown.finish((8.146,0.,18.213))
    tree.scale.x=.69
def puff(p,x,y,z,c="e4d7b3",rabbit=False):
    oval(p,(x,y+.048,z),(.076,.062,.07),c,PAINT,n=13,h=7,rough=.055)
    if rabbit:
        for s in [1,-1]:
            oval(p,(x+.029*s,y+.101,z-.013),(.015,.022,.057),c,PAINT,n=10,h=6)
            oval(p,(x+.029*s,y+.121,z-.024),(.006,.004,.037),"ceb28d",PAINT,n=10,h=5)
            oval(p,(x+.031*s,y+.069,z+.055),(.009,.01,.01),"863828",PAINT,n=8,h=5)
        oval(p,(x,y+.065,z-.066),(.019,.018,.016),c,PAINT,n=9,h=5)
        for s in [-1,1]:
            p.rod((x,y+.051,z+.069),(x+.006*s,y+.046,z+.069),.0018,"a66b4e",PAINT,6)
    else:
        for k in range(3):
            a=k*2.094+1.24
            p.rod((x,y+.111,z),(x+.021*cos(a),y+.107,z+.021*sin(a)),.0026,"b4a487",PAINT,5)

def layers(p,x,y,z,n=3,full=True):
    for j in range(n):
        yy=y+.135*j
        lathe(p,x,yy,z,[(0.,.36),(.108,.361),(.117,.353),(.119,.333),(.096,.332),(.003,.331)],pick(bundles),WOOD,24)
        for v in [.017,.083]:brass_ring(p,(x,yy+v,z),.359,.011,"6c4930",WOOD,22)
        for s in [-1,1]:p.rod((x-.081,yy+.063,z+s*.369),(x+.081,yy+.063,z+s*.369),.027,pine,WOOD)
        for i in range(8):
            a=tau*(i/8+j*.093)
            p.box(x+.363*cos(a),yy+.052,z+.363*sin(a),.022,.099,.022,"8b663b",WOOD)
    y+=.135*(n-1)
    for j in range(13):
        d=.322**2-((j-6)*.049)**2
        p.box(x,.065+y,z+.049*(j-6),2*sqrt(d),.018,.043,pick(bundles),WOOD)
    if full:
        for j in range(9):
            a=tau*j/9
            puff(p,x+.242*cos(a),y+.073,z+.242*sin(a),pick(["d0c6ae","e5d3b2","e2d5bb"]))
        for j in range(3):puff(p,x+.087*cos(tau*j/3),y+.076,z+.087*sin(tau*j/3))

def flour_shop():
    p=Part("Steamer")
    # Two entrances in line. A back way to the housing yard.
    p.box(5.663,3.176,12.951,8.037,.264,5.929,"9c8e74",WALL)
    gable(p,5.682,12.905,8.149,6.063,3.324)
    for s in [-1,1]:
        x=5.641+s*3.847
        p.box(x,1.563,12.965,.249,3.122,5.942,"c4b596",WALL)
        p.box(x,.589,12.965,.278,1.18,5.933,"758d83",WALL)
        p.box(x,1.196,12.965,.282,.064,5.943,"587065",PAINT)
    for z in [10.103,15.786]:
        p.box(2.491,1.548,z,1.284,3.129,.237,"b4a187",WALL)
        p.box(7.134,.532,z,4.802,1.094,.231,"85624c",WALL)
        p.box(7.156,2.748,z,4.817,.856,.248,"b4a187",WALL)
        p.box(3.935,2.784,z,1.684,.711,.207,"b4a187",WALL)
        for x in [3.109,4.857]:p.box(x,1.256,z,.136,2.54,.323,pine,WOOD)
        for j in range(9):
            x=4.943+.554*j
            p.box(x,1.708,z,.043 if j%2==1 else .093,1.341,.114,blue,PAINT)
        for y in [1.131,1.987,2.321]:
            p.box(7.144,y,z,4.581,.047,.076,blue,PAINT)
        for sign in [-1,1]:
            p.box(7.159,1.058,z+sign*.146,4.672,.088,.271,pine,WOOD)
        for i in range(6):
            x=3.357+i*.266
            for j in range(r.randrange(4,11)):
                t=.332+j*.217
                p.box(x+.024*cos(j*1.937),2.418-t/2,z-.148,.216,.162,.026,pick(["858178","928f82","968963"]),FABRIC)
                p.rod((x,2.38,z-.144),(x,2.43-t/2,z-.144),.007,twine,FABRIC)
    for x in [2.49,5.56,8.824]:ceiling(p,x,13.419,2.376)
    p.box(6.032,2.799,9.921,6.13,.63,.096,"6c392d",PAINT)
    p.box(2.382,1.514,9.951,.739,1.132,.044,"364945",PAINT)
    for x in [2.103,2.77]:p.box(x,1.518,9.923,.019,1.088,.024,pine,WOOD)
    # A quiet steamer hisses under the skylight.
    table(p,7.264,12.911,3.921,1.092,.867)
    layers(p,5.886,.861,12.917,3)
    layers(p,6.829,.861,12.916,5,False)
    p.slab(8.277,.891,12.911,1.672,.046,.839,"b1946c",WOOD,.039,.005)
    for i in range(4):
        puff(p,7.647+i*.179,.911,12.717,"ddd1b7",i==0)
        puff(p,7.726+i*.17,.913,12.944,"e2d6bc",True)
    for i in range(51):
        p.box(u(7.584,9.035),.916,u(12.538,13.24),u(.008,.059),.002,u(.008,.052),"daceb0",PAINT,u(-.7,.7))
    p.rod((8.579,.946,13.215),(8.885,.946,12.638),.028,"997451",WOOD)
    for i in range(6):sack(p,2.306,.0,11.273+.677*i)
    p.box(2.241,1.116,13.518,.059,.754,1.498,"87532e",WOOD)
    bench(p,6.664,14.822,2.501)
    table(p,8.866,11.047,.697,1.335,.761)
    thermos(p,8.883,.769,10.756,"a45638")
    p.box(8.826,.823,11.372,.467,.088,.339,"594b38",WOOD)
    for j in range(5):
        p.box(7.52+.079*j,1.095,10.013,.1,.035,.182,pick(["968582","bca687","725b48"]),PAPER,(0,j*.182,.16))
    p.box(7.382,2.887,15.993,3.131,.428,.116,blue,PAINT)
    # Paper records and the spare covers people borrow and return.
    p.box(9.316,1.858,11.434,.021,.839,1.372,"7b5138",WOOD)
    for j in range(5):
        z=10.975+j*.266
        h=u(.327,.632)
        p.box(9.3,2.176-h/2,z,.007,h,.241,pick(["cdbb98","cec8b5","a29e88"]),PAPER,(u(-.044,.047),0,0))
        for k in range(5):
            p.box(9.293,2.114-.045*k,z+.009,.005,.016 if k==0 else .006,u(.081,.202),red if k==0 else "705f51",PAINT)
        p.rod((9.265,2.134,z),(9.318,2.134,z),.012,iron,PAINT)
    p.box(9.107,1.932,13.527,.477,.071,2.177,"895f3b",WOOD)
    for z in [12.697,14.361]:
        p.rod((8.932,1.894,z),(9.331,1.563,z),.023,iron,PAINT)
    for i in range(3):
        z=12.844+i*.672
        p.start((9.113,2.267,z),(.0,.0,-1.317))
        lathe(p,.0,.0,.0,[(0.,.316),(.058,.318),(.081,.036)],pick(bundles),WOOD,28)
        brass_ring(p,(0.,.054,.0),.295,.009,pine,WOOD,26)
        p.rod((0.,.069,-.058),(0.,.147,.0),.022,pine,WOOD)
        p.rod((0.,.147,.0),(0.,.069,.058),.022,pine,WOOD)
        p.start()
    for i in range(4):
        x=7.726+i*.17
        oval(p,(x,.915,12.944),(.077,.003,.073),"937354",WOOD,n=11,h=3)
        oval(p,(x-.079,.915,12.717),(.077,.003,.073),"997957",WOOD,n=12,h=3)
    p.finish()

def hanging_bag():
    p=Part("Wicker")
    lathe(p,.0,0.,.0,[(.0,.211),(.033,.244),(.202,.313),(.208,.302),(.032,.199)],"967044",WOOD,24)
    for i in range(10):
        y=.031+.018*i
        brass_ring(p,(0.,y,.0),.242+y*.362,.014,pick(bundles),WOOD,24)
    for j in range(24):
        a=j*tau/24
        p.rod((.244*cos(a),.0,.244*sin(a)),(.323*cos(a),.224,.323*sin(a)),.012,twine,FABRIC,5)
    brass_ring(p,(.0,.221,.0),.32,.022,ochre,WOOD,26)
    p.pipe([(.31*cos(j*pi/16),.214+.345*sin(j*pi/16),.0) for j in range(17)],.022,pine,WOOD,8)
    for j in range(4):
        p.rod((-.033+.018*j,.512,.0),(-.033+.018*j,.592,.0),.018,iron,METAL,6)
    p.slab(.0,.144,.0,.413,.076,.442,red,FABRIC,.031,.011,.31)
    p.box(.161,.19,-.061,.296,.024,.296,"bc7a62",FABRIC,-.064)
    p.box(.216,.205,-.11,.192,.022,.239,"d1af7f",FABRIC,-.073)
    for j in range(5):
        a=tau*j/5
        puff(p,.161*cos(a),.174,.161*sin(a))
    puff(p,.001,.231,-.078,"f4e2b6",True)
    p.finish((X,Y,Z))
    for i in range(2):
        p=Part("Bundle"+str(i))
        if i==0:
            p.slab(.111,.309,.123,.218,.031,.192,"a17953",PAPER,.028,.004,.237)
            p.box(.111,.327,.124,.026,.008,.198,cream,FABRIC,.237)
            p.box(.105,.327,.131,.227,.009,.019,cream,FABRIC,.237)
        else:
            oval(p,(-.061,.316,.045),(.098,.05,.078),cream,PAINT,n=11,h=5)
            for k in range(8):
                a=tau*k/8
                p.rod((-.061,.316,.045),(-.061+cos(a)*.079,.278,.045+sin(a)*.054),.019,red,FABRIC,5)
            p.rod((-.051,.304,.021),(-.323,.321,.284),.011,"413e3b",METAL)
        p.finish((X,Y,Z))
    for j in [0,1]:
        y=3.613+j*2.778
        p=Part("Apron"+str(j))
        for i in range(8):
            p.box(-.742+i*.174,.0,.0,.182,.799,.034,pick(["d2b88d","d6bd93"] if not j else ["908575","998e80"]),FABRIC)
        p.box(-.151,-.268,-.021,1.353,.029,.022,red if not j else blue,FABRIC)
        p.finish((X,y+.478,20.484))
    p=Part("Crate")
    p.slab(X,.278,Z,.757,.321,.634,pine,WOOD,.054,.012)
    for i in range(3):
        p.box(X,.135+i*.101,Z-.324,.749,.079,.038,pick(bundles),WOOD)
    for s in [-1,1]:p.box(X+s*.278,.287,Z-.338,.063,.298,.036,"9b6238",WOOD)
    p.finish()
# The numbered houses run east to west. The first chalk square has a
# pale chipped edge from the broken porcelain tile the children throw.
FIRST=-1.537
STRIDE=.718
MID=18.439
DIGITS={
    1:[(-.07,.08),(0,.149),(0,-.134)],
    2:[(-.089,.076),(-.056,.14),(.047,.149),(.081,.094),(-.081,-.124),(.086,-.122)],
    3:[(-.068,.136),(.064,.132),(.081,.072),(.026,.025),(-.047,.008),(.067,-.014),(.067,-.096),(.026,-.127),(-.089,-.101)],
    4:[(.055,-.133),(.058,.139),(-.099,-.011),(-.099,-.047),(.108,-.039)],
    5:[(.083,.139),(-.067,.142),(-.069,.009),(.031,.027),(.076,-.017),(.06,-.098),(.017,-.127),(-.089,-.107)],
    6:[(.056,.14),(-.029,.087),(-.086,-.031),(-.063,-.101),(.024,-.131),(.079,-.094),(.083,-.036),(.014,.017),(-.061,-.002)],
    7:[(-.086,.142),(.088,.14),(-.039,-.115)],
    8:[(.062,.042),(.084,.093),(.03,.144),(-.049,.139),(-.081,.086),(-.054,.032),(.064,-.036),(.076,-.091),(.018,-.138),(-.053,-.126),(-.079,-.049),(.072,.046)]}

def hop():
    p=Part("ChalkTown")
    def mark(a,b,w=.011):
        x,z=a
        u0,v=b
        d=sqrt((x-u0)**2+(z-v)**2)
        n=max(1,round(d/.135))
        for k in range(n):
            pts=[(x+(u0-x)*q/n,.012,z+(v-z)*q/n+u(-.002,.002)) for q in [k,k+1]]
            p.rod(pts[0],pts[1],u(.8,1.21)*w,pick(["d5cbaa","dfd6c1","dfd9c2",chalk]),PAINT,6)
    number=0
    for j in range(6):
        x=FIRST-j*STRIDE
        for h in ([-1,1] if j in [2,4] else [0]):
            number+=1
            z=MID-h*.375
            for a in [-1,1]:
                mark((x-.348,z+.361*a),(x+.35,z+.361*a))
                mark((x+.352*a,z-.356),(x+.352*a,z+.356))
            border=p
            p=Part("ChalkNumber"+str(number))
            path=DIGITS[number]
            for p0,p1 in zip(path,path[1:]):
                mark((x-p0[1],z-p0[0]),(x-p1[1],z-p1[0]),.015)
            p.finish()
            p=border
    x=FIRST-STRIDE*5-.357
    for j in range(17):
        a=j*pi/17
        mark((x-.758*sin(a),MID-.713*cos(a)),(x-.758*sin(a+pi/17),MID-.713*cos(a+pi/17)))
    # A child has drawn a chimney and a cat under the roof.
    for a,b in [((-.15,-.242),(-.433,-.201)),((-.433,-.201),(-.343,-.079)),((-.343,-.079),(-.343,.091)),((-.343,.091),(-.455,.183)),((-.455,.183),(-.161,.246)),((-.161,.246),(-.161,-.223))]:
        mark((x+a[0],MID+a[1]),(x+b[0],MID+b[1]))
    for dz in [-.091,.091]:mark((x-.249,MID+dz-.013),(x-.248,MID+dz+.013))
    p.rod((-1.211,.027,19.231),(-1.139,.027,19.246),.02,"eddec5",PAINT,8)
    p.finish()
    p=Part("PorcelainTile")
    p.slab(.0,.011,.0,.143,.022,.137,"d4d0ba",WALL,.032,.004,.213)
    for j in range(3):
        a=tau*j/3.
        oval(p,(.024*cos(a),.022,.025*sin(a)),(.016,.002,.016),blue,PAINT,n=6,h=3)
    brass_ring(p,(0.,.023,0.),.057,.004,"3c6984",PAINT,14)
    p.finish((-.949,.021,MID-.148))
    for j in range(2):
        p=Part("CanvasShoe"+str(j))
        p.slab(.0,.02,.0,.255,.036,.108,"d5c3a3",FABRIC,.054,.007,0.)
        p.slab(.0,.048,.0,.243,.063,.104,blue if j==0 else green,FABRIC,.051,.013,0.)
        p.slab(-.071,.057,.0,.113,.059,.103,"d1c091",PAINT,.047,.015)
        p.slab(.067,.078,.0,.084,.025,.077,iron,FABRIC,.028,.009)
        for k in range(3):p.rod((-.035+k*.018,.087,-.04),(-.038+k*.019,.087,.04),.004,cream,FABRIC)
        p.finish((-.835,.018,MID+.124*(2*j-1)))

if __name__=="__main__":
    clear()
    garages()
    flour_shop()
    crossing()
    compound()
    hanging_bag()
    hop()
    output("FlourYard08",(-2.192,1.616,4.746),(.411,2.661,12.261))
