"""The ride back from the long street. The rear of the cargo bed, the two
stools, wind-worn blue paint, luggage and soap wands are seen from arm's
length. Road coordinates match tailboard.gd. Unroll the same turning
twice, once under the rear wheel and once under the dog's four feet.
"""
from pathlib import Path
from random import Random
from math import atan
import sys
sys.path.insert(0,str(Path(__file__).parent))

from forms import *
from seeds import oval, blade, huang
from lanes import locust, road_bike, tricycle
from north_window import wire, brass_ring, lathe
from town_strip import gable, window, rod, bench, plant, cactus, flake
from town_strip import wood, oil, ash, milk, red, log, sand, peel
rng=Random(200107264)
u=rng.uniform
pick=rng.choice

def smooth(a,b,t):
    k=min(1., max(0.,(t-a)/(b-a)))
    return k*k*(3.-2.*k)

def bend(z):return 8.75*smooth(5.,31.,z)-4.2*smooth(71.,99.,z)
def angle(z):return atan((bend(z+.25)-bend(z-.25))*2.)

def patch(p,x,z,w,d,c,n):
    # The tar repairs have no visible back or underside.
    pts=[]
    for i in range(n):
        a=(i+u(-.17,.17))*tau/n
        k=u(.76,1.18)
        pts.append((x+w*k*sin(a),.005,z+d*k*cos(a)))
    p.add(pts,[tuple(range(n))],c,ROAD)

def road():
    p=Part("OldFord")
    # The grain patches are irregular, flush repairs in the road.
    for j in range(-30,63):
        a=j*2.; b=a+2.
        for side in [-1,1]:
            w=3.12
            for x,r,h,col in [(0,w,.0,"8d867b"),(w,.415,-.008,"a09580"),(w+.415,14.76,-.097,"968164")]:
                if r>10. and 42<=a<70:continue
                pts=[(bend(z)+side*off,h,z) for z,off in [(a,x),(b,x),(b,x+r),(a,x+r)]]
                p.add(pts,[(0,1,2,3) if side==1 else (3,2,1,0)],col,ROAD)
            if rng.random()<.46:
                z=u(a,b)
                x=bend(z)+side*u(.37,2.55)
                patch(p,x,z,u(.174,.524),u(.136,.851),pick(["77756e","857f78","91877d","79746d"]),9)
            for i in range(5):
                z=u(a,b)
                x=bend(z)+side*u(2.69,3.48)
                patch(p,x,z,u(.014,.067),u(.028,.129),pick(["b0a186","9b8d7d","928675","c0ad8b"]),5)
    for z in [13.,38.,41.93,48.513,55.875,62.16,69.89,78.,87.]:
        p.start((bend(z),.003,z),angle(z))
        p.box(0.,0.,0.,5.88,.009,.037,"645a50",ROAD)
        p.box(0.,.002,.041,5.89,.011,.033,"b8aa8f",ROAD)
    p.start()
    for s in [1,-1]:
        x=8.75+s*3.178
        p.box(x,.029,56.,.51,.194,28.12,"968c79",WALL)
        for j in range(15):
            z=42.+2*j
            p.box(x,.481,z,.233,.943,.241,"bcb499",WALL)
            p.slab(x,.991,z,.296,.078,.307,"a79e87",WALL,.029,.017)
            p.box(x-s*.121,.648,z,.009,.227,.102,"934735" if j%3==0 else "d7c897",PAINT)
            p.box(x,.287,z,.288,.378,.28,"aca08c",WALL)
            if j==14:continue
            p.box(x,.844,z+1,.145,.152,1.819,"b7ae94",WALL)
            p.box(x,.286,z+1,.142,.147,1.819,"aca18a",WALL)
            for k in range(3):
                p.box(x,.528,z+.513+.499*k,.096,.453,.097,"c5ba9e",WALL)
        for z in [34.,38.,73.,77.,81.]:
            x=bend(z)+s*3.206
            p.box(x,.346,z,.204,.776,.191,"ccc6ab",WALL)
            p.box(x,.572,z,.205,.14,.195,"a34e36",PAINT)
    p.box(8.75,-.191,56.,6.922,.378,28.16,"756e5d",WALL)
    p.box(8.75,-2.913,56.,263.,.103,48.821,"627f79",ROAD)
    for j in range(638):
        x=u(-69,87)
        z=u(37.,75.)
        p.box(x,-2.855,z,u(.118,1.601),.01,.075,pick(["93a096","77948a","d6c895"]),ROAD,u(-.12,.12))
    for s in [-1,1]:
        for j in range(8):
            z=56.+s*(15.38+j*4.7)
            p.box(.0,-3.187,z,249.,5.958,4.72,"847653",ROAD)
    p.finish()

def houses():
    for sign in [-1,1]:
        for j,z in enumerate([-41.,-33.,-24.,-15.,-6.,3.,12.,21.,30.,83.,92.,101.,111.]):
            if j in [0,4,7,9]:p=Part("Shop%s_%02d"%("East" if sign>0 else "West",j))
            a=angle(z)
            p.start((bend(z)+sign*(7.74 if z in [12.,21.] else 6.66),-.123,z),a-sign*pi/2)
            h=pick([3.188,3.413,5.486,3.054,3.688])
            col=pick(peel)
            p.box(0,h*.5,-1.54,8.893,h,6.85,col,WALL)
            p.box(0,.596,1.898,9.,1.179,.053,pick(["705853","826552","67796d","7f6a57"]),WALL)
            p.box(0,1.16,1.934,9.009,.066,.093,ash,WALL)
            gable(p,0,-1.54,8.98,6.9,h,True)
            flake(p,0.,.72,1.936,8.75,.762,24,["765340","815d48","87705a","776a55"])
            flake(p,0.,1.72,1.893,8.72,.87,13,peel)
            if j in [3,5,6,8,9]:
                for k in range(2):
                    p.rod((-4.17+k*.198,.069,2.151),(-4.17+k*.198,h,2.151),.055,oil,METAL,9)
                    p.rod((-4.17+k*.198,.01,2.151),(-4.17+k*.198,.663,2.151),.064,ash,WALL,9)
                p.box(-3.972,1.939,2.218,.329,.428,.135,"5d695f",METAL)
                p.box(-3.972,2.012,2.296,.231,.125,.038,oil,METAL)
            if j%3==0:
                p.rod((-3.752,h-.077,1.377),(-3.557,h+2.64,1.439),.024,oil,METAL)
                for k in range(6):
                    zz=1.+k*.206
                    p.rod((-4.071+.056*k,h+2.515,zz),(-3.034-.056*k,h+2.515,zz),.011,ash,METAL)
                p.rod((-3.557,h+2.515,.922),(-3.557,h+2.515,2.226),.019,ash,METAL)
            for i in [-1,1]:
                window(p,2.681*i,1.829,1.922,2.232,1.462,5)
                if h>4.:window(p,i*2.168,4.234,1.937,2.601,1.481,6)
            for k in [-1,1]:
                p.box(.544*k,1.376,1.962,1.069,2.632,.133,pick([log,"544c38","555d57","86523d"]),WOOD)
                p.box(1.232*k,1.463,2.013,.181,1.764,.029,red,PAPER)
                p.box(.187*k,1.306,2.045,.09,.138,.041,ash,METAL)
            for i in range(2):p.box(0,.201+i*.164,2.114,2.446,.198,1.136-i*.476,ash,WALL)
            if (j*sign)%4 in [0,2]:
                for k in range(15):
                    col=pick(["8f4839","944938"]) if k%2 else "d2c8ab"
                    x=-3.137+.448*k
                    p.box(x,2.924,2.698,.45,.077,1.853,col,FABRIC,(.151,0,0))
                    p.box(x,2.717,3.611,.45,.159,.035,col,FABRIC)
                p.rod((-3.342,2.828,3.602),(3.346,2.827,3.604),.032,oil,METAL,7)
            else:
                p.box(0,2.884,2.152,3.714,.151,1.173,ash,WALL)
                for k in range(rng.randrange(3,6)):
                    p.box(u(1.749,3.749),u(.716,1.04),1.943,u(.18,.354),u(.24,.51),.012,pick(["d4c9a7","bfb697","c5704c"]),PAPER,(0,0,u(-.11,.112)))
            if j%3!=1:bench(p,-2.548,2.456,1.742)
            if j%3==1:plant(p,1.93,.1,2.615,.185)
            if j==5 and sign==1:
                p.box(2.56,.478,2.468,.659,.912,.583,wood,WOOD)
                cactus(p,2.56,.926,2.468,1.4)
                # The cloth flower has a separate hinge in the walking scene.
                # Place that hinge in the coordinate frame of this storefront.
                bloom=bpy.data.objects["ClothFlower"]
                x1,y1,z1=p.transform@V((2.56-.162*1.4,.926+.554*1.4,2.468+.041*1.4))
                bloom.location=(x1,-z1,y1)
                bloom.rotation_euler.z=a-sign*pi/2
            p.start()
            if j%3:road_bike(p,(bend(z)+sign*3.892,-.038,z-.41),1.416+u(-.32,.27))
            if j in [3,6,8,12]:p.finish()
    p=Part("DistantWalls")
    for i in [-1,1]:
        for z in [-19.,6.,22.,92.]:
            for k in range(3):
                x=bend(z)+i*u(11.,24.5)
                d=z+k*6.
                h=u(3.26,7.145)
                p.box(x,h*.5-.67,d,9.1,h+1.134,6.121,pick(peel),WALL)
                gable(p,x,d,9.2,6.1,h,True)
    p.finish()

def far_tree(p,x,y,z,s):
    b=(x+u(-.42,.42),y+4.*s,z)
    p.rod((x,y,z),b,.168*s,log,WOOD,7,.061*s)
    for j in range(6):
        d=V(b)+V((u(-.703,.703),u(-.428,3.172),u(-.647,.647)))*s
        oval(p,d,(.864*s,1.844*s,.848*s),pick(["6a7440","555d37","445c3b","617547","657745"]),FOLIAGE,u(.0,tau),6,4,.182)

def place_tree(cache,form,pos,seed,angle,size):
    # One shared mesh per silhouette. Culling still happens per tree.
    if form not in cache:
        p=Part(form)
        if form.startswith("RoadTree"):locust(p,(0.,0.,0.),seed)
        else:far_tree(p,0.,0.,0.,1.)
        obj=p.finish()
        cache[form]=obj
    else:
        obj=cache[form].copy()
        bpy.context.collection.objects.link(obj)
    x,y,z=pos
    obj.location=(x,-z,y)
    obj.rotation_euler.z=angle
    obj.scale=(size,size,size)

def outside():
    cache={}
    for i in [-1,1]:
        for z in [-15.,-.4,9.8,19.,29.8,35.,77.,89.,98.]:
            place_tree(cache,"RoadTree"+str(int(z+i)%4),(bend(z)+3.65*i,-.138,z+u(-.926,.926)),rng.randrange(1500),u(0.,tau),u(.941,1.09))
        for j in range(19):
            z=u(27.,41.) if j<11 else u(72.,81.)
            place_tree(cache,"FarTree"+str(j%5),(bend(z)+i*u(6.8,35.),-.148,z),0,u(0.,tau),u(.818,1.426))
        for j in range(32):
            z=56.+pick([-1.,1.])*u(17.,27.)
            place_tree(cache,"FarTree"+str(j%5),(i*u(31.,79.),-.243,z),0,u(0.,tau),u(.841,1.34))
        for j in range(301):
            if j in [0,159]:p=Part("Maize%s_%03d"%("East" if i>0 else "West",j))
            z=u(32,41.95) if j<159 else u(70.02,78.691)
            x=bend(z)+i*u(3.752,8.71)
            h=u(1.2,2.182)
            p.rod((x,-.141,z),(x,h,z),.025,"a6a164",FOLIAGE,4,.011)
            for k in range(6):
                a=k*2.128+.661*j
                blade(p,(x,.383+h*.119*k,z),a,.093,u(.433,.8),.261,u(-.18,.281),pick(["63693a","777d39","616c3c","909448","405f35"]))
            if j in [158,300]:p.finish()
    p=Part("Hills")
    for i in range(38):
        a=tau*i/38
        oval(p,(sin(a)*u(88,132),-10.,36.+cos(a)*u(109,152)),(u(18.,41.),u(17.,42.),u(21.,34.)),pick(["46564f","56615c","404f47","556256"]),ROAD,u(.0,.9),12,7,.183)
    p.finish()
    p=Part("Wires")
    # Painted metal signs hung across the line of sight, including the
    # one high enough for someone on the taller stool to read.
    for i,(side,z) in enumerate([(1,1.49),(-1,-1.83),(-1,-10.45),(1,-14.381),(-1,9.049),(1,18.21),(-1,24.516),(1,85.)]):
        x=bend(z)+side*3.326
        col="a14b35" if i in [1,5] else "c8bda0" if i%3==0 else "416667"
        p.slab(x,2.404,z,.81,1.723,.096,col,METAL,.027,.01)
        for dx in [-.368,.368]:
            p.box(x+dx,2.404,z+.052,.026,1.691,.011,"664735",WOOD)
        for h in [1.594,3.217]:
            p.box(x, h,z+.046,.723,.034,.009,"654835",WOOD)
            p.box(x+side*1.256,h,z-.073,2.684,.062,.073,oil,METAL)
            for dx in [-.303,.303]:
                p.rod((x+dx,h,z+.036),(x+dx,h,z+.075),.02,ash,METAL)
        flake(p,x,2.36,z+.054,.663,1.367,7,["9d9478","8b7961"] if i in [0,3,6] else ["756147","815d46"])
    for x,z,s in [(-3.926,3.939,-1.),(3.905,-6.916,1.),(4.81,27.,-1.)]:
        p.start((x,0.,z),-s*pi/2)
        for i in range(2):
            p.box(i*.81,.491,0,.782,.993,.542,"436260",METAL)
            p.box(i*.81,1.,0,.798,.067,.581,"bfb8a1",METAL)
            p.box(i*.81,.599,.278,.659,.3,.028,"b3ad93",PAPER)
            p.box(i*.81,.728,.301,.66,.039,.02,"8b4137",PAINT)
        p.rod((.34,0,-.42),(.34,2.636,-.42),.03,ash,METAL)
        for k in range(12):
            p.start((x,2.633,z),k*tau/12.)
            p.add([(0,0,0),(1.488,-.553,.407),(1.488,-.553,-.407)],[(0,1,2)],"a34a3d" if k%2 else "d4bd8f",FABRIC)
        p.start()
    for i in [-1,1]:
        prev=None
        for j,z in enumerate([-38.,-22.,-5.,8.,23.,38.,73.,85.,101.]):
            x=bend(z)+3.482*i
            rod(p,x,-.2,z,.139,7.892,"867e6d",WALL,9,.078)
            rod(p,x,-.05,z,.145,1.342,"b5ac8f",WALL,9,.141)
            for y in [6.14,7.177]:
                p.box(x,y,z,1.922,.087,.074,oil,METAL)
                for d in [-.91,-.373,.14,.814]:
                    rod(p,x+d,y,z,.065,.216,"8b6e4b",PAINT,7)
                    if prev:wire(p,(prev[0]+d,y+.226,prev[1]),(x+d,y+.226,z),u(.281,.836))
            if j%2:
                p.pipe([(x,4.7,z),(x,5.141,z),(x-i*.646,5.414,z),(x-i*1.432,5.652,z)],.045,oil,METAL)
                p.slab(x-i*1.434,5.607,z,.743,.132,.333,"4b594c",METAL,.144,.027)
                p.slab(x-i*1.434,5.529,z,.695,.034,.303,"ccbf95",PAINT,.119,.016)
            if i<0 and j==6:
                p.box(x,2.274,z,1.771,.634,.095,"4e6959",METAL)
                p.box(x,2.531,z+.049,1.732,.018,.006,milk,PAPER)
                p.box(x,2.017,z+.049,1.732,.018,.006,milk,PAPER)
            prev=(x,z)
    p.finish()

def cord(p,a,b,r=.009):
    a=V(a);b=V(b)
    p.rod(a,b,r,"b19972",FABRIC,7)
    for i in range(12):
        p.rod(a.lerp(b,i/12.),a.lerp(b,(i+.37)/12.),r*1.095,"aa8c63",FABRIC,6)

def luggage():
    bl="3e5960"
    edge="586c69"
    p=Part("CargoBed")
    tricycle(p,(0,0,0),-pi/2,1,False)
    for j in range(7):
        x=-.45+j*.15
        p.box(x,.608,-.32,.146,.024,1.29,pick(["71543f","6c503b","7e5a43"]),WOOD)
    p.box(0,.744,-.964,1.011,.317,.024,bl,METAL)
    for i in [-1,1]:
        p.box(0,.761+i*.069,-.947,.941,.042,.016,edge,METAL)
        for j in [-1,0,1]:
            p.box(.307*i,.751+j*.063,-.939,.042,.069,.034,bl,METAL)
            p.rod((.306*i,.747+j*.064,-.919),(.306*i,.746+j*.064,-.915),.01,oil,METAL,8)
        p.box(.512*i,.972,-.286,.052,.028,1.387,edge,METAL)
        for j in range(3):
            p.box(i*.491,.782,-.884+j*.456,.033,.339,.066,bl,METAL)
        p.rod((.474*i,.835,-.906),(.474*i,1.825,-.906),.017,"394d4c",METAL,10)
        p.rod((.474*i,1.821,-.906),(.474*i,1.816,.427),.017,"394d4c",METAL,10)
        p.box(i*.518,1.711,-.287,.011,.274,1.798,"7a3a2e",FABRIC)
        for j in range(14):
            p.box(i*.526,1.625,-1.012+j*.114,.015,.13,.117,"bfa689" if j%2==0 else "984e3a",FABRIC)
        # A pair of straight, inherited stools, of unequal height.
        h=.366 if i>0 else .255
        z=.133
        p.slab(i*.234,h+.635,z,.337,.045,.262,"99683e",WOOD,.044,.006)
        for side in [-1,1]:
            for d in [-1,1]:
                x=i*.234+d*.112
                p.rod((x+d*.02,.615,z+side*.104),(x,h+.652,z+side*.077),.024,log,WOOD,8)
            p.rod((i*.234+side*.112,.751,z-.098),(i*.234+side*.112,.751,z+.098),.021,wood,WOOD,7)
        for j in range(4):
            p.pipe([(i*.472,.961+.119*j,-.921),(i*.481,.968+.119*j,-.891),(i*.465,.969+.119*j,-.889),(i*.458,.957+.119*j,-.918)],.006,sand,FABRIC,6,True)
    p.slab(0.,1.861,-.309,1.232,.055,1.766,"703b33",FABRIC,.071,.012)
    p.rod((-.474,1.813,-.905),(.474,1.813,-.905),.02,oil,METAL,10)
    p.slab(.0,.926,-.968,1.06,.048,.079,edge,METAL,.016,.004)
    for i in range(53):
        x=u(-.48,.48)
        p.box(x,.951,-.974+u(-.032,.037),u(.008,.04),.001,u(.002,.01),pick(["794831","8c6140","83715a"]),METAL,u(-.107,.112))
    for i in range(21):
        p.box(u(-.452,.45),u(.656,.886),-.949,u(.006,.046),.007,.008,"724a39",METAL)
    # A sack of seed potatoes. Seam twine is tied to the rail.
    oval(p,(-.279,.799,-.674),(.254,.285,.306),"9c8056",FABRIC,(.05,.033,.153),16,8,.064)
    p.rod((-.308,.911,-.634),(-.342,1.107,-.691),.184,"a6895d",FABRIC,12,.064)
    p.rod((-.342,1.107,-.691),(-.337,1.173,-.689),.067,"b69b69",FABRIC,14,.127)
    brass_ring(p,(-.342,1.103,-.691),.078,.013,"806744",FABRIC)
    for z in [-.661,-.722]:cord(p,(-.361,1.1,z),(-.479,.939,z+.218))
    for i in range(8):
        a=i*tau/8
        oval(p,(-.338+.079*cos(a),1.164,-.686+.07*sin(a)),(.042,.048,.042),pick(["765139","a37642","876740"]),ROAD,u(-1,1),7,4,.09)
    p.box(.242,.794,-.771,.367,.347,.256,log,WOOD)
    for n in range(4):
        p.box(.24,.665+.077*n,-.644,.411,.072,.026,pick(["966c43","826243","9f754d"]),WOOD)
    for i in [1,-1]:p.box(.237+i*.181,.8,-.622,.062,.381,.022,wood,WOOD)
    p.finish()
    p=Part("WarmPacket")
    p.slab(.274,1.027,-.774,.296,.099,.208,"d4b17a",PAPER,.024,.008,rot=-.07)
    p.slab(.274,1.079,-.774,.139,.009,.181,"a24835",PAPER,.006,.002,rot=-.07)
    for i in [1,-1]:
        p.box(.274+i*.086,1.084,-.774,.004,.006,.213,"bfa470",FABRIC)
    p.box(.274,1.086,-.774,.308,.005,.007,"e2c499",FABRIC)
    p.finish()
    p=Part("Steady")
    # Enamel tin filled with lather.
    lathe(p,.097,.607,-.521,[(0,.134),(.132,.159),(.154,.175),(.155,.169),(.133,.152),(.03,.131)],"d9d6bb",PAINT)
    brass_ring(p,(.097,.764,-.521),.175,.007,"30586c")
    rod(p,.097,.738,-.521,.15,.006,"809481",PAINT,18)
    for i in range(99):
        a=u(.0,tau); r=u(.102,.141)
        oval(p,(.097+cos(a)*r,.742,-.521+sin(a)*r),(.017,u(.003,.019),.015),pick(["b8c3b7","cbcbb4","d9d5c1"]),PAINT,0,6,3)
    p.finish()
    for name,k,col in [("Pink",1,"b74539"),("Pear",-1,"517463")]:
        p=Part(name)
        # Made out of a thin loop of curtain wire wrapped in bright insulation.
        p.pipe([(.048*cos(a*tau/40),.048*sin(a*tau/40),0) for a in range(40)],.0033,col,PAINT,7,True)
        p.pipe([(.044*cos(a*tau/40),.044*sin(a*tau/40),0) for a in range(40)],.0016,"bdac77",METAL,6,True)
        for i in range(22):
            a=i*tau/22
            oval(p,(.047*cos(a),.047*sin(a),.0),(.0028,.0043,.004),"c3b688",METAL,0,6,3)
        p.pipe([(.0,-.047,.0),(k*.006,-.065,.0),(.0,-.122,.021),(.0,-.285,.119),(.0,-.442,.229)],.0048,col,PAINT,8)
        p.rod((0,-.139,.03),(0,-.401,.204),.013,"b89664",WOOD,9,.016)
        for j in range(13):
            w=j*.021
            p.rod((0,-.14-w,.031+w*.665),(0,-.152-w,.039+w*.665),.0148,col,FABRIC,9,.015)
        p.finish()
    p=Part("CookingString")
    p.pipe([(-.477,1.79,-.909),(-.431,1.756,-.903),(-.472,1.679,-.904)],.009,sand,FABRIC,7)
    p.finish()
    p=Part("BlueBow")
    for k in [-1,1]:
        c="819691" if k==1 else "677c79"
        p.pipe([(0,0,0),(k*.011,-.061,.004),(-k*.006,-.151,.017),(k*.018,-.208,.009)],.014,c,FABRIC,6)
    p.finish((-.469,1.691,-.903))

if __name__=="__main__":
    clear()
    road()
    houses()
    outside()
    luggage()
    huang()
    output("Tailboard08",(.0,1.53,4.38),(.0,.684,.0))
