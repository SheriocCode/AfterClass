"""The near side of Eve06. Winter yard within hearing range of the landline.
Reuses the same door, apricot, window lamp, freezer light and standing coals.
All movable parts pivot at their point of use. No plates or photographic textures.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from winter_room import ring,glaze,ELM,CEDAR,BIRCH,BONE,RED,JADE,INK,clay

rng=Random(20230123)
u=rng.uniform
pick=rng.choice
FROST='c4c8c5'
SNOW='cfd0c6'
ice=[FROST,SNOW,'c1c2b7','b9c1bf','abb5ba']
plank=['785044','6a493c','785442','6b453a','714637','694336']
soot=['302c2d','282320','383636','453632']
def lump(p,x,y,z,width,h,d,c,tag=ROAD,m=9,n=14,var=.035):
    """Settled snow or a root vegetable with a slightly flatter underside."""
    pts=[];faces=[]
    for j in range(m+1):
        b=pi*(j/m-.5)
        for i in range(n):
            a=tau*i/n+sin(j*1.01)*.073
            f=1.+u(-var,var)
            radius=cos(b)*f
            pts.append((x+width*radius*sin(a),y+h*sin(b)*(.932 if j==0 or j==m else f),z+d*radius*cos(a)))
            if j:
                b0=(j-1)*n+i;b1=(j-1)*n+(i+1)%n
                faces.append([b0,b1,b1+n,b0+n])
    p.add(pts,faces,c,tag,True)

def lintel(p,x,y,z,w):
    p.box(x,y,z,w,.214,.477,'5c4032',WOOD)
    p.box(x,y+.127,z,w+.164,.103,.664,'474748',WALL)
    p.box(x,y+.241,z,w+.153,.134,.717,'b2bfbc',ROAD)
    for t in range(int(w/.14)):
        X=x-w*.5+t*.14+.084
        p.rod((X,y+.162,z-.344),(X,y+.114,z+.388),.059,'4b4542',WALL,8)
        p.rod((X,y+.229,z-.337),(X,y+.187,z+.38),.06,pick(ice),ROAD,8)
        if t%5==1:
            p.rod((X,y+.164,z+.35),(X,y-u(.022,.155),z+.359),.022,'a9bfc4',ROAD,7,.003)

def roof():
    p=Part('LittleRooms')
    for k in [-1,1]:
        x=5.716*k
        p.box(x,1.49,.098,4.914,3.078,5.34,'a79880',WALL)
        p.box(x,.281,-2.592,4.872,.61,.073,'73635b',WALL)
        for i in range(17):
            dx=x-2.222+.275*i
            p.box(dx,.112,-2.636,.264,.143,.037,pick(clay),WALL)
        for j in range(30):
            dx=x+u(-2.251,2.37)
            p.box(dx,u(.631,.898),-2.585,u(.041,.32),u(.031,.092),.051,pick(['938574','817465','978774']),WALL)
        # Blue trim, caked putty, warm light in three of the small panes.
        for m in range(2):
            X=x-.883+1.769*m
            p.box(X,1.642,-2.606,1.603,1.737,.052,'3f3831',WOOD)
            p.box(X,1.642,-2.653,1.459,1.608,.057,'5a6765',WOOD)
            for i in range(3):
                for j in range(3):
                    col=pick(['87694d','765743','755843','89644d','96764f']) if k<0 else pick(['344447','39454a','424c4b','474a49'])
                    p.box(X-.469+.468*i,1.133+.512*j,-2.684,.429,.47,.023,col,PAINT)
            p.box(X,.781,-2.689,1.776,.071,.223,'73523a',WOOD)
            p.slab(X,.849,-2.739,1.788,.068,.138,SNOW,ROAD,.027,.013)
        p.box(3.234*k,1.49,-2.611,.156,3.063,.218,'654538',WOOD)
    p.box(0,2.937,-2.828,16.25,.207,.721,'533933',WOOD)
    p.box(0,2.893,-3.197,16.254,.098,.113,'81573a',WOOD)
    p.box(0,3.423,-1.583,16.497,.131,3.818,'5b5349',WALL,(-.234,0,0))
    p.box(0,3.529,-1.583,16.535,.132,3.861,'c3c4be',ROAD,(-.234,0,0))
    for i in range(116):
        x=-8.078+i*.141
        p.rod((x,2.988,-3.535),(x,3.16,-2.68),.063,'625953',WALL,10)
        p.rod((x,3.07,-3.554),(x,3.227,-2.72),.056,pick(ice),ROAD,10)
        if i%3==0:p.box(x,2.919,-3.033,.084,.091,.73,pick(plank),WOOD,(-.224,0,0))
        if i%17 in [3,6,7,8,12]:
            p.rod((x,3.032,-3.479),(x+u(-.013,.017),u(2.617,2.97),-3.509),u(.017,.052),'b7c7c7',ROAD,8,.002)
    # Tapered icicles above the frame, flaky red paper on the front of the house.
    p.box(-.181,.692,-2.664,2.421,.095,.227,'756451',ROAD)
    p.slab(-.172,.752,-2.701,2.445,.058,.127,SNOW,ROAD,.022,.008)
    p.box(2.226,.013,-2.671,1.914,.071,.406,'796551',ROAD)
    for s in [-1,1]:
        p.box(2.232+s*.844,1.319,-2.616,.181,2.399,.028,'95342b',PAPER,(0,0,s*.006))
        for i in range(25):
            p.box(2.218+s*.848+u(-.086,.083),u(.17,2.39),-2.634,.016,.043,.006,pick(['a94531','8f3129']),PAPER,(.019,.043,u(-.2,.2)))
    p.box(2.236,2.695,-2.601,1.613,.212,.058,'ad3828',PAPER)
    # Kitchen stoop. Strings of dry corn and peppers under the lintel.
    for i in range(8):
        X=-7.254+i*.491
        p.rod((X,2.913,-2.907),(X,2.055,-2.898),.007,'a98661',FABRIC)
        for j in range(11):
            a=i+j*2.24
            x=X+.069*cos(a);y=2.615-.056*j;z=-2.905+.057*sin(a)
            c=pick(['952a23','b53d23','922d1a','a03f28']) if i%3 else pick(['b1843d','b7894c','b7924d'])
            p.rod((X,y+.062,-2.898),(x,y,z),.006,'867036',WOOD,6)
            p.pipe([(x,y,z),(x+.026*cos(a),y-.044,z+.04*sin(a)),(x+.059*cos(a),y-.192,z+.07*sin(a))],[.024,.045,.009 if i%3 else .026],c,PAPER,8)
    p.finish()

def outer_gate():
    p=Part('SnowGate')
    gx=-4.125
    for s in [-1,1]:
        p.box(7.88*s,1.128,-6.032,.312,2.286,6.791,'836854',WALL)
        p.box(7.88*s,2.336,-6.032,.419,.156,6.85,SNOW,ROAD)
        for j in range(13):
            for i in range(9):
                p.box(7.721*s,.13+.206*i,-9.217+j*.516+.253*(i%2),.046,.192,.488,pick(clay),WALL)
        for j in range(3):
            p.box(7.662*s,1.2,-8.939+2.6*j,.172,2.409,.373,'6f5547',WALL)
            p.box(7.664*s,2.411,-8.939+2.6*j,.328,.116,.447,FROST,ROAD)
        p.box(gx+s*.984,1.235,-9.014,.328,2.525,.345,'5e4737',WOOD)
        p.box(gx+s*.984,1.298,-8.806,.257,2.114,.086,'634032',WOOD)
        p.box(gx+s*.416,1.128,-9.046,.809,2.282,.124,'48312e',WOOD)
        for j in range(6):
            p.box(gx+s*(.069+.137*j),1.108,-8.942,.132,2.23,.11,pick(plank),WOOD)
        for y in [.271,1.974]:
            p.box(gx+s*.419,y,-8.877,.812,.14,.067,'594132',WOOD)
            for j in range(4):
                x=gx+s*(.14+j*.182)
                p.rod((x,y,-8.865),(x,y,-8.825),.023,'493e36',METAL)
        p.box(gx+s*.182,1.301,-8.847,.153,.149,.079,'51463a',METAL,(0,0,pi/4))
        p.rod((gx+s*.182,1.306,-8.832),(gx+s*.182,1.306,-8.748),.025,'514233',METAL)
        p.start((gx+s*.182,1.233,-8.756),(pi/2,0,0))
        ring(p,0,0,0,.079,'90713f',.011,METAL,16)
        p.start()
        p.box(gx+s*.967,.195,-8.892,.389,.461,.41,'6e5951',WALL)
        p.slab(gx+s*.955,.426,-8.812,.433,.069,.353,SNOW,ROAD,.052,.022)
        for j in range(12):
            X=gx+s*.987+u(-.093,.084)
            p.box(X,u(.576,2.272),-8.758,u(.031,.067),u(.034,.153),.005,pick(['9c5143','9a5948','b87762','9d614e']),PAPER,(0,0,u(-.15,.15)))
    p.box(gx,2.491,-8.965,2.132,.415,.347,'684034',WOOD)
    p.box(gx,2.476,-8.759,1.353,.263,.101,'654336',WOOD)
    lintel(p,gx,2.818,-8.977,2.876)
    # A faded number plaque and last year's nails.
    p.box(-2.624,1.378,-9.311,.38,.253,.087,'305060',PAINT)
    p.box(-2.624,1.378,-9.265,.351,.219,.006,'bbbfae',PAINT)
    p.box(-2.624,1.378,-9.257,.339,.207,.008,'355965',PAINT)
    p.rod((-2.745,2.716,-9.368),(-2.745,2.716,-8.886),.031,ELM,WOOD)
    p.rod((2.624,2.742,-9.644),(2.624,2.742,-8.866),.034,ELM,WOOD)
    p.rod((2.624,2.182,-9.526),(2.624,2.742,-9.526),.031,ELM,WOOD)
    p.finish()
    for i in range(3):
        horizontal=i==2
        x=gx+[.984,-.984,0][i];y=2.478 if horizontal else 1.394;z=-8.694 if horizontal else -8.746
        for prefix in ['Rice','Verse']:
            p=Part(prefix+str(i))
            w=1.296 if horizontal else .226;h=.237 if horizontal else 1.808
            p.box(0,0,0,w,h,.004,'d5c4a2' if prefix=='Rice' else 'c43626',PAPER)
            for j in range(18):
                if horizontal:
                    X=u(-w*.48,w*.48);Y=u(-h*.47,h*.47)
                else:
                    X=u(-w*.46,w*.46);Y=u(-h*.49,h*.49)
                p.box(X,Y,.0025,.017,.029,.001,'e5ceaa' if prefix=='Rice' else pick(['b33429','bd3021','c73925']),PAPER,(0,0,u(-.43,.51)))
            p.finish((x,y,z))

def drifts():
    p=Part('FrostLines')
    # Wind has swept the path clear around the coals and door.
    for j in range(44):
        s=1 if j%2 else -1
        x=u(-7.431,7.437);z=-6+s*3.103
        if s<0 and -5.41<x<-2.712 or s>0 and .936<x<3.41:continue
        lump(p,x,-.071,z,u(.314,.891),u(.116,.289),u(.371,.589),pick(ice),ROAD,5,9)
    for i in range(18):
        lump(p,7.531 if i%2 else -7.507,-.048,u(-9.111,-3.112),u(.315,.61),u(.146,.37),u(.392,.746),pick(ice),ROAD,5,9)
    for x,z in [(-2.17,-4.53),(4.36,-7.85),(-5.0,-6.18)]:
        lump(p,x,-.019,z,.637,.186,.552,'bcc6c5',ROAD,6,13)
    for j in range(17):
        x=-4.242+j*.392
        z=-8.772+j*.302
        t=.131*(1-2*(j%2))
        p.slab(x+t,-.049,z-t,.128,.014,.213,pick(['8f9189','939994','969e9f']),ROAD,.057,.002,u(.75,.99))
        p.slab(x+t-.113,-.048,z-t-.124,.126,.014,.087,'97978d',ROAD,.041,.002,.839)
    for i in range(135):
        x=u(-7.63,7.65);z=u(-9.2,-2.91)
        c=pick(['9e4232','8f4636','8b7468','817061','79716c','978267'])
        p.box(x,-.037,z,u(.021,.061),.011,.029,c,PAPER,(u(-.314,.271),u(0,pi),.094))
    # An old gap in a wall for looking into the lane. A blue basin put away upside down.
    for j in range(9):
        p.box(-7.06+j*.037,.719,-5.326+j*.104,.117,1.582,.116,pick(plank),WOOD,(.136,-.14,u(.176,.351)))
    glaze(p,-6.914,.078,-5.97,[(0,.273),(.018,.273),(.11,.19),(.151,.143)],'778781',PAINT,16)
    lump(p,-6.924,.223,-5.97,.21,.056,.185,SNOW,ROAD,5,9)
    # Rusty clothesline and frozen mittens on the wall.
    p.pipe([(-7.465,2.293,-5.249),(-7.329,2.051,-6.062),(-7.278,1.954,-7.154),(-7.386,2.01,-8.154),(-7.511,2.284,-9.181)],.009,'694c37',FABRIC,8)
    for j in range(2):
        z=-6.938-j*.327
        p.slab(-7.287,1.812,z,.071,.266,.151,'794942',FABRIC,.036,.026,(-.136,0,.018))
        p.slab(-7.22,1.834,z+.091,.051,.114,.074,'7c4539',FABRIC,.02,.018,(-.415,0,-.182))
        p.box(-7.294,1.94,z-.018,.084,.103,.02,'bc925f',WOOD,(.084,.02,.156))
        for i in range(3):p.box(-7.246,1.876-.019*i,z-.009,.012,.009,.124,'ad976c',FABRIC,(-.112,0,0))
    p.finish()

def trestle(p,x,z,w,h,d):
    p.start((x,0,z))
    for s in [-1,1]:
        for t in [-1,1]:
            p.box(s*(w*.5-.147),h*.46,t*(d*.5-.076),.073,h+.038,.073,ELM,WOOD,(t*.021,0,s*.054))
        p.box(s*(w*.5-.147),h*.19,0,.048,.049,d-.047,'6e4331',WOOD)
        p.box(0,h-.137,s*(d*.5-.085),w-.205,.134,.045,'714939',WOOD)
    p.box(0,h*.19,0,w-.173,.052,.041,CEDAR,WOOD)
    p.slab(0,h-.037,0,w,.068,d,CEDAR,WOOD,.023,.004)
    for j in range(5):p.slab(0,h-.012,d*(j-2)*.198,w,.026,d*.198,pick(['9b694d','9d7151','976b46','916346']),WOOD,.009,.004)
def gluepot():
    p=Part("PastePot")
    trestle(p,-6.16,-8.501,1.354,.722,.667)
    glaze(p,.14,.722,0,[(0,.108),(.053,.161),(.205,.231),(.239,.244),(.244,.229),(.176,.197),(.082,.147)],'4b4541',METAL,28)
    ring(p,.14,.966,0,.245,'322e29',.009)
    for s in [-1,1]:
        p.pipe([(.14+.213*s,.916,-.062),(.14+.283*s,.952,-.069),(.14+.283*s,.969,.062),(.14+.206*s,.918,.061)],.013,'544c44',METAL)
    glaze(p,.14,.894,0,[(0,.205),(.025,.208),(.027,.187)],'d8cfb7',FABRIC,28)
    for i in range(11):
        a=i*.638
        r=u(.116,.219)
        lump(p,.14+r*sin(a),.919,r*cos(a),.031,.011,.019,pick(['e6dec7','c9baa0']),FABRIC,4,6)
    for j in range(3):
        x=-.419+j*.073
        p.rod((x,.775,-.216),(x-.015,.775,.176),.051,'b64231',PAPER,16)
        p.rod((x-.015,.775,.176),(x-.015,.775,.177),.027,'7c211b',PAPER,16)
    p.box(-.366,.779,-.022,.279,.116,.076,'b4905f',FABRIC)
    for j in range(24):
        p.slab(u(-.269,.339),.728,u(.215,.297),.028,.008,.022,pick(['deccb1','c0b49c','d4c7a4']),PAPER,.007,.002,.092)
    p.finish()
    p=Part("PasteBamboo")
    # Local origin is the contact point of the worn end. Lean in the pot until picked up.
    for i in range(87):
        x=u(-.065,.065);z=u(-.046,.053)
        y=.028+x*.405+u(-.006,.006)
        p.rod((x,y,z),(x*.461,.453+u(-.009,.006),z*.525),.006,pick(['c7a167','b5894d','cdaf6a','dab678']),WOOD,5,.004)
        p.rod((x,y,z),(x*.913,y+.057+u(.0,.042),z*.937),.007,'d2c4a8',PAPER,5,.005)
    for i in range(2):
        for j in range(4):ring(p,0,.251+.078*i+j*.008,.0,.058-.007*i,'635d53',.004,METAL,15)
    p.finish((-6.055,.897,-8.513))

def dinner():
    p=Part("CourtyardFeast")
    trestle(p,-5.221,-3.472,2.308,.761,.904)
    # Stew. Keep the centre open for the individual layers and the ladle.
    cx=.297
    glaze(p,cx,.763,0,[(0,.174),(.038,.209),(.137,.265),(.279,.323),(.307,.334),(.306,.313),(.128,.247),(.042,.174)],'393538',METAL,30)
    ring(p,cx,1.071,.0,.337,'584c47',.011)
    for s in [-1,1]:
        p.pipe([(cx+s*.286,1.013,-.101),(cx+s*.402,1.048,-.087),(cx+s*.406,1.084,.083),(cx+s*.286,1.011,.094)],.017,'322e30',METAL,8)
    glaze(p,cx,.832,0,[(0,.174),(.079,.244),(.117,.263)],'976037',PAINT)
    for i in range(57):
        a=tau*i*.618
        r=u(.01,.259)
        x=cx+r*sin(a);z=r*cos(a)
        c=pick(['b28147','a67642','b88947','c69f5d','88732e','a6994a'])
        p.slab(x,u(.943,.984),z,u(.025,.054),.022,u(.019,.058),c,PAPER,.009,.005,(.21,a,.32))
    for i in range(16):
        a=u(0,tau)
        x=cx+.219*sin(a);z=.217*cos(a)
        p.pipe([(x,.959,z),(x+.018,.993,z+.026),(x+.036,.969,z+.047)],.006,'c7a669',PAPER,6)
    # Three mismatched enamel bowls. The one with a chip is for the person holding it.
    for j,(x,z) in enumerate([(-.376,-.183),(-.792,-.176),(-.614,.191)]):
        glaze(p,x,.765,z,[(0,.061),(.021,.077),(.064,.112),(.128,.139),(.133,.132),(.071,.106),(.043,.062)],'d7cba9',PAINT)
        ring(p,x,.896,z,.137,['2b4c62','87312d','33585c'][j],.007,METAL)
        ring(p,x,.806,z,.093,'8a674c',.003)
        for i in range(7):
            a=tau*i/7
            p.box(x+.115*sin(a),.845,z+.116*cos(a),.027,.024,.009,['666d63','8a3f37','39565c'][j],PAPER,(.346,a,.41))
        if j==1:p.box(x-.031,.897,z-.13,.027,.013,.012,'604133',METAL,.343)
    for i in range(4):
        x=-1.031+i*.021
        p.rod((x,.774,.063),(x+.114,.774,.341),.005,'76432b',WOOD,7)
    # Lidded jug of sea buckthorn. Ribbed glass, faded jute cord and a swinging handle.
    glaze(p,.941,.767,.114,[(0,.123),(.029,.133),(.302,.141),(.366,.123),(.406,.086)],'b47429',PAINT,17)
    ring(p,.941,1.092,.114,.135,'92592a',.009)
    ring(p,.941,1.148,.114,.108,'755638',.009)
    p.rod((.941,1.169,.114),(.941,1.192,.114),.086,'994331',PAINT,14)
    p.pipe([(.804,1.118,.114),(.834,1.281,.115),(1.052,1.281,.115),(1.079,1.114,.114)],.009,'714733',WOOD)
    for i in range(4):
        x=.771+i*.091
        glaze(p,x,.765,-.225,[(0,.028),(.077,.041),(.091,.039),(.02,.025)],'b7b18f',PAINT,13)
    p.finish()
    p=Part("EveLadle")
    glaze(p,0,0,0,[(0,.013),(.017,.047),(.053,.073),(.063,.066),(.023,.04)],'736859',METAL,18)
    p.pipe([(0,.047,.066),(.0,.122,.145),(.0,.203,.351),(.0,.299,.487)],.013,'7b7269',METAL)
    p.rod((0,.207,.359),(0,.331,.536),.026,'714332',WOOD,9)
    p.finish((-4.911,.953,-3.471))
    for i,what in enumerate(['Roots','Curds','Greens','Slices']):
        p=Part('Stew'+what)
        for j in range(12):
            a=j*2.399
            d=.193*(j/11)**.5
            X=sin(a)*d;Z=cos(a)*d;y=.011*cos(j*2.9)+u(-.004,.012)
            if i==0:lump(p,X,y,Z,.055,.026,.042,pick(['c09355','cc9958','be8e47']),PAPER,5,7)
            elif i==1:p.slab(X,y,Z,.071,.041,.058,pick(['d9b988','d6b988','c79557']),PAPER,.009,.005,(u(-.22,.18),a,u(-.346,.276)))
            elif i==2:
                for k in range(3):
                    p.box(X+.035*cos(a)*k,y+.008*k,Z-.035*sin(a)*k,.041,.017,.058,pick(['b2b570','99a350','b3a267']) if k else 'ccc797',PAPER,(.06,a,.216*k-.09))
            else:
                if j%3==0:continue
                p.slab(X,y,Z,.092,.011,.04,'a36042',PAPER,.005,.003,(.142,a,.116))
                p.slab(X,y+.008,Z,.093,.015,.022,'deb782',PAPER,.007,.004,(.242,a,.041))
        p.finish((-4.924,.965+i*.028,-3.472))

def snowman():
    x,z=-1.06,-7.656
    p=Part("SnowBody")
    lump(p,0,0,0,.503,.455,.467,'c8c9c4',ROAD,16,21)
    p.finish((x,.367,z))
    p=Part("SnowHead")
    lump(p,0,0,0,.314,.294,.313,'d1d0c5',ROAD,13,19)
    p.finish((x,1.013,z))
    p=Part("TwigArms")
    for s in [-1,1]:
        p.pipe([(s*.343,.536,.0),(s*.663,.602,.0),(s*.913,.823,.026)],[.035,.024,.012],'584238',WOOD)
        p.rod((s*.792,.704,.011),(s*.784,.891,-.035),.012,'644030',WOOD,6,.007)
        p.rod((s*.817,.743,.018),(s*.977,.752,.009),.012,'644030',WOOD,6,.004)
        lump(p,s*.116,1.075,.282,.034,.038,.028,'312a28',WALL,5,7,.18)
    for j in range(6):
        X=j*.048-.122
        lump(p,X,.894+2*X*X,.274-X*X,.023,.017,.021,pick(soot),ROAD,4,6,.15)
    p.rod((0,1.001,.263),(-.026,.981,.513),.047,'bd642c',WOOD,10,.007)
    for j in range(3):lump(p,-.018,.318+.132*j,.479-j*.019,.044,.046,.033,'493934',ROAD,5,7,.16)
    for k in range(4):ring(p,0,.735+k*.033,0,.327-.02*k,'9d322d' if k<3 else '7b2923',.039,FABRIC,27)
    p.pipe([(.23,.824,.168),(.336,.716,.247),(.371,.613,.291),(.411,.481,.291),(.411,.429,.322)],[.064,.071,.081,.08,.071],'9c352c',FABRIC,10)
    for j in range(9):
        p.rod((.347+j*.016,.439,.322),(.344+j*.016,u(.321,.39),.331),.006,'93302a',FABRIC,6)
    p.finish((x,0,z))
    p=Part("PailHat")
    glaze(p,0,.0,.0,[(0,.249),(.071,.228),(.292,.166),(.318,.152)],'3f615f',METAL,17)
    for i in range(2):ring(p,0,.014+.173*i,0,.25-.052*i,'7e8073',.011)
    p.pipe([(.221,.073,0),(.301,.097,-.046),(.295,.299,-.083),(.076,.453,-.139),(-.201,.401,-.089),(-.302,.223,0),(-.218,.088,0)],.011,'655449',METAL)
    lump(p,.01,.307,.01,.169,.047,.162,SNOW,ROAD,6,9)
    p.finish((x,1.194,z))
    p=Part('SistersCap')
    glaze(p,0,0,0,[(0,.241),(.076,.246),(.178,.198),(.209,.138),(.261,.046)],'9b4239',FABRIC,23)
    for k in range(6):ring(p,0,k*.013,.0,.249,'bead7b' if k in [1,2] else '84362e',.014,FABRIC,28)
    for j in range(25):
        a=tau*j/25
        p.pipe([(.24*sin(a),.079,.24*cos(a)),(.196*sin(a),.173,.196*cos(a)),(.047*sin(a+.21),.258,.047*cos(a+.21))],.008,'82322b',FABRIC,5)
    lump(p,0,.303,0,.074,.077,.074,'caaf7f',FABRIC,6,11,.14)
    p.finish((x,1.196,z))
    p=Part('Snowbank')
    for j in range(13):
        X=4.826+.201*j
        lump(p,X,.26+.046*sin(j*4.1),-7.59+u(-.086,.062),.287,.42,.319,pick(ice),ROAD,7,11)
    for j in range(14):
        X=4.65+.162*j
        lump(p,X,.032,-7.189+u(-.211,.225),.286,.245,.269,pick(ice),ROAD,6,9)
    for j in range(4):
        X=5.688+.178*j
        lump(p,X,.046,-4.135+u(-.046,.062),.091,.093,.087,pick(ice),ROAD,6,9)
    p.finish()
    p=Part("Thaw")
    lump(p,0,0,0,.096,.092,.091,'e0ded3',ROAD,8,11)
    p.finish((5.94,.11,-4.18))
    p=Part('Decoy')
    p.rod((0,-.615,0),(0,.117,0),.019,'8b5b3a',WOOD,9)
    p.box(.023,-.055,.004,.307,.022,.039,'775139',WOOD)
    glaze(p,0,0,0,[(0,.174),(.099,.163),(.139,.124),(.181,.059)],'9d4136',FABRIC,19)
    for j in range(4):ring(p,0,j*.017,.0,.176,'bead7b' if j%3 else '88362e',.014,FABRIC,26)
    lump(p,0,.203,0,.058,.058,.061,'c9ac79',FABRIC,6,9,.11)
    p.finish((5.997,.745,-7.982))

def coal_basket():
    p=Part("CoalHod")
    p.start((.694,0,-6.411),.219)
    glaze(p,0,0,0,[(0,.153),(.213,.258),(.323,.258),(.326,.232),(.106,.168)],'996a39',WOOD,18)
    for j in range(22):
        a=tau*j/22
        p.rod((.172*sin(a),.011,.172*cos(a)),(.262*sin(a),.335,.262*cos(a)),.013,'62452f',WOOD)
    for j in range(11):ring(p,0,.062+.026*j,0,min(.264,.193+j*.012),'a8834d' if j%2 else '8e663e',.012,WOOD,20)
    for s in [-1,1]:
        p.pipe([(.253*s,.289,.08),(.281*s,.421,.075),(.282*s,.42,-.078),(.253*s,.29,-.081)],.02,'74503b',WOOD)
    for j in range(18):
        d=u(.024,.174);a=u(0,tau)
        p.slab(d*sin(a),.337+u(-.058,.046),d*cos(a),.112,.127,.103,pick(soot),ROAD,.036,.029,(u(0,.52),a,u(0,.71)))
    p.finish()
    p=Part("CoalBlock")
    p.slab(.0,.0,.0,.154,.133,.166,'302e2e',ROAD,.025,.017,(.171,.101,.242))
    p.finish((.676,.489,-6.427))

def wool():
    p=Part('KnittedPalm')
    # At rest the heel of a cotton mitten supports the ball, fingers curl towards it.
    lump(p,.017,-.064,.024,.064,.043,.079,'3d5354',FABRIC,9,14)
    lump(p,.011,-.041,-.035,.065,.039,.043,'385051',FABRIC,8,14)
    lump(p,-.049,-.025,.031,.025,.034,.047,'4c6461',FABRIC,8,12)
    for s in range(4):
        x=.012+.003*s;y=-.079-.008*s;z=.067+.012*s
        p.rod((x,y,z),(x,y-.008,z+.014),.063,'9e754f' if s==2 else '38494a',FABRIC,15)
    p.rod((.025,-.109,.109),(.064,-.249,.237),.074,'323740',FABRIC,17,.088)
    for j in range(3):
        p.rod((.088,-.111+j*.009,.113+j*.007),(.141,-.238+j*.009,.238+j*.007),.005,'77776e' if j!=1 else '364049',FABRIC,7)
    p.finish((6.0,1.123,-4.231))
    # Close foreground during the brief ride. A mended cap, grey temple, corduroy collar.
    p=Part('GrandpasBack')
    p.slab(0,-.231,0,.571,.183,.223,'3b4140',FABRIC,.104,.051,(.015,-.036,.051))
    for j in range(31):
        x=-.243+.016*j
        p.rod((x,-.278,.112),(x+.011,-.154-.037*abs(x),.099),.002,'464d4c',FABRIC,5)
    lump(p,.0,-.128,0,.14,.084,.118,'4d453c',FABRIC)
    lump(p,.0,-.029,0,.104,.112,.115,'695046',FABRIC)
    for s in [-1,1]:
        lump(p,s*.1,-.034,-.006,.014,.027,.013,'925f4a',PAINT,9,12)
    for i in range(76):
        a=(i/75-.5)*3.6
        x=sin(a)*.106
        z=cos(a)*.119
        p.rod((x,.011,z),(x*.869,u(-.097,-.066),z*.901),.005,pick(['483e36','695c51','867863','9e957d','746962']),FABRIC,5,.002)
    glaze(p,0,0,0,[(-.016,.119),(.033,.124),(.062,.123),(.092,.098),(.111,.031)],'363a3a',FABRIC,24)
    for n in range(4):
        ring(p,0,-.011+.009*n,.0,.123,'5b5349' if n==0 else '464848',.006,FABRIC,28)
    for i in range(13):
        a=(i/12.-.5)*3.196
        p.pipe([(.122*sin(a),.014,.122*cos(a)),(.121*sin(a),.067,.121*cos(a)),(.093*sin(a),.096,.093*cos(a)),(.018*sin(a),.113,.018*cos(a))],
               .0018,'4d4c48',FABRIC,5)
    p.rod((0,.108,0),(0,.117,0),.019,'514f4a',FABRIC,9)
    p.slab(.032,.019,.125,.056,.029,.005,'57514a',FABRIC,.002,.001,.256)
    for j in range(9):p.box(.014+j*.004,.014,.133-j*.0009,.001,.012,.002,'8b7558',FABRIC,(0,.179,-.095))
    p.finish((-2.339,1.697,-6.719))

def sparks():
    # The snowball fort is still there. The red hat has gone inside, and a
    # chipped enamel tooth mug holds the two sticks the children saved.
    p=Part('SnowCup')
    ivory='d8d0aa'
    blue='304c50'
    ring_colour='8c3630'
    p.slab(0,-.02,.0,.414,.073,.31,'958169',WOOD,.013,.004,(.0,.164,.0))
    glaze(p,0,0,0,[(.004,.064),(.018,.078),(.159,.081),(.164,.075),(.021,.07)],ivory,PAINT,22)
    for h,c,r in [(.016,blue,.076),(.147,blue,.08),(.166,blue,.081)]:
        ring(p,0,h,0,r,c,.0047,PAINT,24)
    p.pipe([(-.073,.128,.0),(-.125,.135,.0),(-.151,.108,.0),(-.151,.065,.0),(-.133,.045,.0),(-.071,.059,.0)],.011,blue,METAL,8)
    for i in range(5):
        a=.146+tau*i/5
        lump(p,.021*cos(a),.089+.021*sin(a),.078,.012,.013,.003,ring_colour,PAINT,6,8)
    lump(p,0,.089,.081,.011,.011,.003,'d69e53',PAINT,5,8)
    for i in range(5):
        a=-.413+.179*i
        p.rod((sin(a)*.079,.046,cos(a)*.079),(sin(a+.116)*.079,.058,cos(a+.116)*.079),.004,blue,PAINT,6)
    p.box(.0,.178,.0,.081,.264,.025,'9c3425',PAPER,(.15,-.184,.137))
    for i in range(3):
        p.box(-.01-i*.003,.215+.026*i,.026+.004*i,.057,.003,.005,'ddb878',PAPER,(0,0,.123))
    for i in [-1,1]:
        p.rod((.02*i,.029,-.013),(.091*i,.308,-.041),.0025,'5f5850',METAL,6)
        p.rod((.091*i,.308,-.041),(.128*i,.449+.011*i,-.056),.0065,'aaa48f',WALL,8)
    p.finish((5.921,.752,-7.539))
    # The camera follows the tip of the wire. Two cuffs give the hands
    # different silhouettes. The small one has a yellow darn on the thumb.
    for i in range(2):
        p=Part(['EmberBlue','EmberRed'][i])
        wool=['3a5356','993e30'][i]
        palm=['556767','b55142'][i]
        hem=['303c48','734333'][i]
        for j in range(15):
            y=-.205+j*.0093
            p.rod((.0,y,.0),(.0,y+.0093,.0),.004+u(0,.0018),'888279' if j<12 else '948369',WALL,7)
        p.rod((0,-.081,0),(0,.001,0),.0022,'393b38',METAL,6)
        p.rod((0,-.262,0),(0,-.198,0),.0026,'535558',METAL,6)
        # Long padded upper sleeve. The elbow stays below the image even
        # when a stroke touches the sky at the upper edge of a 4:3 view.
        s=1 if not i else -1
        p.pipe([(.017,-.266,.019),(.02,-.329,.053),(.023,-.358,.072),
                (.027,-.393,.087),(.024,-.418,.107),(.019,-.465,.121),
                (.034,-.541,.16),(.052*s,-.63,.191),(.097*s,-.814,.321)],
               [.056,.067,.074,.071,.076,.079,.082,.093,.105],hem,FABRIC,21)
        for j in [0,1]:
            y=-.369-.056*j
            p.pipe([(-.032,y,.137+j*.033),(-.011,y+.011,.146+j*.035),(.056,y-.007,.138+j*.037)],
                   [.001,.003,.001],'414a51' if i==0 else '7e4c3c',FABRIC,6)
        lump(p,.008,-.245,.001,.048,.056,.042,wool,FABRIC,10,18)
        for j in range(3):
            lump(p,-.021,-.216-j*.017,-.014,.029,.014,.024,palm,FABRIC,7,11)
        lump(p,-.016,-.232,.022,.028,.018,.018,palm,FABRIC,9,13)
        p.rod((.011,-.251,.022),(-.012,-.233,.024),.019,palm,FABRIC,10)
        for j in range(5):
            p.rod((-.032+j*.004,-.226,.037),(-.026+j*.004,-.239,.039),.0014,'dfb15a' if i else '9a9584',FABRIC,6)
            y=-.267-j*.007
            p.rod((.015,y,.021+.004*j),(.015,y-.011,.025+.004*j),.059 if j!=4 else .062,palm if j==1 else wool,FABRIC,14)
        for j in range(2):
            p.rod((.018,-.311-j*.009,.044+j*.005),(.019,-.316-j*.009,.047+j*.005),.066,ivory if j==0 else wool,FABRIC,14)
        p.finish((5.92,1.5,-7.539))

def main():
    clear()
    roof()
    outer_gate()
    drifts()
    gluepot()
    dinner()
    snowman()
    coal_basket()
    wool()
    sparks()
    output('SnowCourt08',(2.373,1.423,-3.496),(-1.633,1.241,-7.241))

if __name__=='__main__':main()
