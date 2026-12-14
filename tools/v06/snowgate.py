"""The back gate at dusk. Blender 4.5.3, metric, origin is centre of lane."""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
import cycles_2014
clear()
rand=Random(121214)
u=rand.uniform
choose=rand.choice
cream='e3d5ac';red='8e4735';iron='343943';rubber='242833';lamp='ffcc77'
ice='d3dfeb';darkice='a8b2c5'; lightice='dce6ed'
def grounds():
    q=Part('Snow')
    q.box(0,-.19,0,39,.365,37,'b8c6d6',ROAD)
    # Windblown edge along each wall, a path with a slightly darker pressed core.
    for s in [-1,1]:
        pts=[];fs=[]
        for i in range(42):
            z=-7.5+i*.38
            r=u(.58,1.272)
            for d,y in [(0.,.0),(r*.294,.016),(r*.642,.081),(r*.782,.176),(r,.229),(r*1.48,.21)]:
                pts.append((s*(4.828-r+d),y*(1.1+u(-.13,.32)),z))
            if i>0:
                for j in range(5):
                    k=(i-1)*6+j
                    fs.append((k,k+6,k+7,k+1))
        q.add(pts,fs,ice,ROAD,True)
        for x in [.64,1.44]:
            q.pipe([(s*x+.08*sin(k*.76),-.022,-7+k*.47) for k in range(33)],.026,'929fac',ROAD,6)
    # Scuffed oval boot prints with a separate heel, sunk into the packed snow.
    for i in range(22):
        t=i/21
        q.start((.57+.683*t+(-.122 if i%2 else .122),0,-5.652+t*10.675),-.16 if i%2 else .11)
        for d,h,w in [(0,.154,.104),(.096,.062,.086)]:
            q.slab(0,-.004,d,w,.006,h,'929eac',ROAD,.032,.001,steps=2)
            for j in range(2):
                q.box(0,.0,d-.017+.026*j,w*.8,.002,.008,'aab6c3',ROAD,.14)
        if i%5==0:
            q.box(.013,-.003,-.139,.1,.008,.076,'a9b6c3',ROAD,-.19)
    q.start()
    # Pavement across the street, overhead wires, long factory wall.
    for i in range(38):
        q.box(i-18.6,.102,-9.126,.995,.192,.24,'818695',ROAD)
        q.slab(i-18.6,.202,-9.119,.991,.032,.216,ice,ROAD,.02,0,steps=1)
    q.box(0,.011,-12.55,38,.298,6.51,'9ba5b2',ROAD)
    for x in [-8,6]:
        q.rod((x,0,-9.49),(x,8.84,-9.49),.108,'625c56',WALL,9,.081)
        for h in [5.36,7.65,8.431]:
            q.box(x,h,-9.49,.172,.09,2.147,'444148',METAL)
            for s in [-1,1]:
                q.pipe([(x+k*1.,h+.09-.52*sin(k*pi/14),-9.49+.826*s) for k in range(-13,23)],.013,'212735',METAL,5)
    q.finish()
def gate():
    q=Part('Gate')
    for s in [-1,1]:
        x=s*3.904
        q.slab(x,.206,-6.812,1.176,.412,1.184,'77574a',WALL,.046,.014)
        q.box(x,1.895,-6.812,1.014,3.145,1.012,'693e32',WALL)
        for k in range(22):
            y=.439+.139*k
            for j in range(3):
                width=(.282,.452,.282)[j] if k%2==0 else (.399,.322,.295)[j]
                dx=(.5-width*.5) if j==2 else (-.5+width*.5 if j==0 else (0 if k%2==0 else .048))
                q.box(x+dx,y,-6.29,width-.006,.131,.041,choose(['804635','8e503c','794436','96543d']),WALL)
        q.slab(x,1.862,-6.24,.583,.063,2.745,'d4c094' if s==1 else '664338',WALL,.027,.004,(pi/2,0,0))
        for i in [-1,1]:
            for y in [.6,3.102]:
                q.rod((x+i*.214,y,-6.221),(x+i*.214,y,-6.197),.012,'665041',sides=6)
        if s<0:
            q.box(x,1.655,-6.174,.553,.786,.031,cream,PAPER,(0,0,-.043))
            q.box(x,1.957,-6.159,.551,.157,.016,red,PAPER,(0,0,-.043))
            for i in range(8):q.box(x,1.811-.061*i,-6.149,u(.275,.46),.008,.003,'584634',PAPER,(0,0,-.043))
        for y,w,h,c in [(3.434,1.094,.127,'a28f77'),(3.56,1.191,.132,'7f6b5b'),(3.669,1.204,.105,lightice)]:
            q.slab(x,y,-6.812,w,h,w,c,WALL if y<3.6 else ROAD,.044,.021)
        q.rod((x,3.682,-6.812),(x,3.884,-6.812),.094,iron)
        q.rod((x,3.8,-6.812),(x,4.119,-6.812),.164,'edbd7d',LAMP,12)
        q.slab(x,4.147,-6.812,.412,.071,.412,lightice,ROAD,.074,.014)
        # Open folding gate and fence with a thin snow cap.
        for k in range(6):
            z=-6.913+.153*k
            dx=s*(3.118+.176*(k%2))
            q.rod((dx,.11,z),(dx,1.823,z),.027,iron)
            q.rod((dx,.226,z),(dx-.149*s,1.58,z+.134),.016,'685a45',sides=6)
            q.rod((dx,1.58,z),(dx-.149*s,.226,z+.134),.016,'685a45',sides=6)
        for y in [.11,1.594]:q.box(x-.768*s,y,-6.54,.247,.051,1.112,'414446',METAL)
        q.box(x-.768*s,1.863,-6.54,.232,.044,1.073,ice,ROAD)
        for i in range(4):
            z=-4.68+3.3*i
            q.box(5*s,1.026,z-1.64,.547,2.037,.483,'784438',WALL)
            q.slab(5*s,2.134,z-1.64,.62,.181,.562,ice,ROAD,.043,.026)
            q.box(5*s,.411,z,.463,.844,3.25,'834839',WALL)
            q.slab(5*s,.866,z,.502,.078,3.28,lightice,ROAD,.02,.007)
            for y in [1.02,1.86]:q.box(5*s,y,z,.086,.054,3.28,iron,METAL)
            for j in range(12):
                dz=z-1.34+j*.244
                q.rod((5*s,.876,dz),(5*s,2.017,dz),.017,iron,sides=6)
                q.rod((5*s,2.017,dz),(5*s,2.106,dz),.034,iron,METAL,5,.002)
        for i in range(4):
            x=s*(4.35+3.48*(i+.5))
            q.box(x,.477,-6.82,3.49,.966,.451,'774537',WALL)
            q.box(x,.981,-6.82,3.491,.05,.481,ice,ROAD)
            q.box(x+1.58*s,1.173,-6.82,.483,2.35,.516,'804234',WALL)
            q.box(x+1.58*s,2.38,-6.82,.511,.11,.553,ice,ROAD)
            for j in range(13):q.box(x-1.54+.23*j,1.56,-6.82,.033,1.12,.044,iron,METAL)
            q.box(x,1.98,-6.82,3.49,.07,.075,iron,METAL)
    q.box(0,1.77,6.99,11,3.55,.326,'b0a190',WALL)
    q.box(0,.676,6.781,11,1.353,.134,'43605c',WALL)
    q.slab(0,1.13,6.591,2.741,.286,2.263,'684b32',WOOD,.018,.002,(pi/2,0,0))
    for x in [-.651,.651]:
        q.box(x,1.552,6.435,1.18,1.267,.045,'282c31',METAL)
        q.box(x,1.568,6.409,.043,1.235,.03,'765238',WOOD)
    q.finish()

def beyond():
    q=Part('Houses')
    for i in range(5):
        x=-28.+i*13.7
        z=-18.-u(0,1.4)
        q.box(x,5.7,z,13.576,11.396,6.22,'635d61',WALL)
        q.box(x,11.43,z,13.799,.116,6.57,lightice,ROAD)
        for floor in range(4):
            y=1.369+2.759*floor
            for j in range(6):
                dx=x-5.66+2.239*j
                for s in [-1,1]:
                    lit=rand.random()<.23
                    q.box(dx+s*.361,y,z+3.154,.692,1.484,.056,choose(['dfa960','b88d63','d3ccaa']) if lit else choose(['252a34','36404b','293440']),LAMP if lit else PAINT)
                q.box(dx,y+.282,z+3.181,1.504,.05,.049,'78736f',METAL)
                q.box(dx,y-.785,z+3.218,1.577,.104,.215,'797370',WALL)
                q.box(dx,y-.724,z+3.218,1.554,.044,.206,ice,ROAD)
                if rand.random()<.24:
                    q.box(dx+.383,y-1.08,z+3.297,.772,.458,.357,'918c82',METAL)
                    q.rod((dx+.503,y-1.08,z+3.47),(dx+.503,y-1.08,z+3.51),.169,'5e6165',sides=9)
            for j in [-6.292,2.113]:q.rod((x+j,.22,z+3.258),(x+j,11.38,z+3.258),.062,'625e5d',sides=6)
    for x,z in [(-8.9,-6.3),(5.1,-3.1),(-5.81,-.172),(-2.67,-10.13),(6.49,-12.1),(8.7,2.28)]:
        q.start((x,0,z),u(0,6.28))
        q.pipe([(0,0,0),(.06,1.44,.094),(.26,3.2,.23),(.19,4.629,.27),(.36,6.3,.39),(.48,7.8,.51)],[.168,.151,.127,.085,.059,.019],'3e3736',WOOD,8)
        for j in range(8):
            v=V((.21,u(2.28,5.293),.26))
            d=V((u(-1.597,1.597),u(.82,2.22),u(-1.645,1.645)))
            a=v+d
            q.rod(v,a,.061,'413632',WOOD,7,.022)
            for k in range(4):
                b=a+V((u(-.898,.895),u(.62,1.823),u(-.962,.75)))
                q.rod(a-.25*d,b,.027,'3e3335',WOOD,5,.008)
                q.rod(b.lerp(a,.21),b+V((.16,.14,.27)),.009,'362f31',WOOD,4,.003)
    q.finish()

def office():
    q=Part("Lodge")
    q.start((.372,.158,-11.88))
    q.box(0,1.542,0,3.608,3.08,2.854,'8a7565',WALL)
    q.box(0,.548,0,3.641,1.078,2.915,'425551',WALL)
    q.box(0,1.06,1.449,3.647,.12,.119,'394643',WALL)
    q.box(0,3.212,0,4.062,.27,3.207,'786456',WOOD)
    q.slab(0,3.395,0,4.091,.136,3.242,lightice,ROAD,.078,.041)
    q.slab(-.25,2.726,1.458,1.097,.043,.323,'6d3224',METAL,.021,.004,(pi/2,0,0))
    q.slab(-.25,2.97,1.548,1.412,.057,.173,'efe8bd',LAMP,.028,.009)
    q.box(-.54,1.791,1.454,2.208,1.264,.094,'51433d',WOOD)
    for j in range(4):
        x=-1.328+j*.522
        q.box(x,1.77,1.514,.473,1.117,.043,choose(['c9813d','d69252','c29971']),LAMP)
        for d in [-.156,.157]:
            q.rod((x+d,1.196,1.607),(x+d,2.409,1.607),.014,'55473c',sides=6)
    for y in [1.28,1.96,2.192]: q.box(-.54,y,1.607,2.218,.037,.036,'4c443e',METAL)
    q.box(-.54,1.107,1.592,2.41,.112,.422,'705646',WOOD)
    q.box(-.54,1.187,1.592,2.396,.055,.412,lightice,ROAD)
    q.slab(1.108,1.25,1.473,1.085,.118,2.451,'49372f',WOOD,.021,.009,(pi/2,0,0))
    q.box(1.108,1.775,1.537,.911,1.108,.024,'986d44',LAMP)
    q.box(1.108,1.811,1.555,.017,1.146,.03,'665541',WOOD)
    q.box(1.108,1.971,1.555,.922,.027,.034,'695741',WOOD)
    q.box(1.108,.639,1.556,.814,.942,.037,'583b30',WOOD)
    q.box(1.109,1.744,1.577,.42,.42,.021,red,PAPER,(0,0,.785))
    q.rod((.704,1.156,1.526),(.704,1.156,1.646),.043,'c09d5b')
    q.rod((-1.268,3.252,0),(-1.268,4.188,0),.097,'5b514b')
    q.rod((-1.268,4.11,0),(-1.268,4.245,0),.126,lightice)
    for j in range(3):
        q.slab(1.129,.022-.076*j,1.62+.194*j,1.473,.147,.716,'6a655f',WALL,.022,.007)
    # Thermos and a stack of registers silhouetted against the lamp.
    q.rod((-.953,1.214,1.674),(-.953,1.551,1.674),.083,'7f2621')
    q.rod((-.953,1.55,1.674),(-.953,1.636,1.674),.084,'9c8667',METAL,10,.041)
    q.rod((-.953,1.627,1.674),(-.953,1.693,1.674),.048,'b4965f')
    for i in range(3):
        q.box(.19,1.228+.036*i,1.651,.326,.034,.237,'998c72',PAPER,-.071*i)
    q.finish()

def rack():
    q=Part('LeanTo')
    q.start((-2.678,0,2.611))
    for x in [-1.805,1.808]:
        for z in [-.947,.954]:
            q.rod((x,0,z),(x,2.356+z*.119,z),.043,iron)
            q.rod((x,0,z),(x,.218,z),.089,'625852')
            q.rod((x,1.772,z),(x-.264*(x/1.805),2.271+z*.12,z),.022,'343338')
        q.rod((x,2.174,-1.123),(x,2.437,1.143),.036,iron)
    for i in [-1,0,1]:
        q.rod((-1.893,2.285+i*.119,i),(1.896,2.285+i*.119,i),.032,'4e514f')
    for i in range(27):
        q.box(-1.932+i*.149,2.323,0,.153,.073,2.362,'5d5b57',METAL,(-.122,0,0))
        q.box(-1.932+i*.149,2.406,0,.154,u(.075,.109),2.366,ice,ROAD,(-.122,0,0))
    q.slab(0,2.058,-1.084,1.328,.046,.271,'384940',METAL,.013,.004,(-pi/2,0,0))
    for j in [-1,1]:q.rod((.48*j,2.124,-1.058),(.48*j,2.235,-1.058),.009,'514d48')
    for i in range(7):
        x=-1.28+i*.434
        q.pipe([(x,.013,-.884),(x,.19,-.884),(x,.298,-.842),(x,.298,-.414),(x,.258,-.384),(x,.008,-.382)],.015,'555753',METAL)
    for z in [-.881,-.383]:q.rod((-1.493,.029,z),(1.533,.029,z),.017,'626865')
    q.finish()

def packet():
    q=Part("SweetPotato")
    q.pipe([(-.038,.024,-.072),(-.026,.023,-.046),(.009,.043,.014),(.037,.056,.062),(.047,.065,.078)],[.024,.044,.049,.039,.016],'8e4126',PAINT,11)
    q.rod((.037,.056,.061),(.048,.067,.079),.037,'de842c',PAINT,10,.028)
    for i in range(27):
        x=u(.022,.059);y=u(.054,.081)
        q.box(x,y,.079,.008,.009,.008,choose(['e39c3a','cc7727','af5624']),PAINT,(u(-.4,.4),u(-.4,.4),0))
    rings=[];faces=[]
    for i in range(20):
        a=tau*i/20
        for j,(r,y) in enumerate([(.04,-.018),(.066,-.004),(.073,.018),(.088,.067)]):
            rings.append((.958*r*cos(a)-.018,y+u(-.012,.012),1.101*r*sin(a)-.014))
            t=i*4+j
            if j<3:faces.append((t,t+1,(t+5)%80,(t+4)%80))
    q.add(rings,faces,'b8905f',PAPER)
    q.finish()

grounds()
gate()
beyond()
office()
rack()
cycles_2014.moving()
packet()
output('Snowgate06',(1.361,1.753,4.981),(.304,1.094,-3.611))
