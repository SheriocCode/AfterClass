"""The December parents' meeting seen from the gate.
The school can be recognised through either side of the corner window.
Unit axes x, height, z. Keep aisles open around the backs of the chairs.
"""
from math import pi,tau,sin,cos
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import lathe, wire, thermos, brass_ring, cup, plant
from town_strip import table, bench
import wool

rng=Random(20001215)
u,pick=rng.uniform,rng.choice
chalk='c6c2a5'
tea='a49873'
plaster='aea78a'
green='426658'
edge='364f47'
jade='5c816e'
floor='7d7465'
earth='493b34'
coal='2c2926'
walnut='694432'
pine='855237'
new='af7a4a'
brass='bc954c'
bone='dad1b0'
dull='a6a28e'
ink='29383d'
red='9b3a2c'
paper='e0cca4'
snow='acb3c2'
slate='536375'
glass='42596a'
stove='372c2a'
# Three foundations are separate because the doors and windows have reveals.
def panes(p,w):
    p.box(0,.43,0,w,.86,.19,green,WALL)
    p.box(0,2.924,0,w,.54,.19,plaster,WALL)
    p.box(0,2.703,.102,w+.071,.043,.039,tea,WALL)
    p.box(0,.862,.045,w+.123,.09,.377,'99927c',WALL)
    for i in range(9):
        x=(i/8-.5)*(w-.073)
        c='554e36' if i%2 else '403e2f'
        p.box(x,1.776,0,.046 if i%2 else .078,1.79,.088 if i%2 else .123,c,WOOD)
        if i%2==0:
            p.box(x+.023,1.74,.064,.019,1.708,.025,'927856',WOOD)
            p.box(x,1.33,.078,.025,.098,.016,'5c543d',METAL)
            p.box(x+.013,1.383,.082,.083,.011,.032,'41382b',METAL)
        if i<8:
            p.box(x+w/16,1.19,.006,w/8-.04,.521,.026,'675f48',WOOD)
            p.box(x+w/16,1.191,.02,w/8-.073,.477,.024,'4e513e',WOOD)
    for h in [.914,1.473,2.233,2.616]:
        p.box(0,h,0,w,.067,.121,'4d4530',WOOD)
        p.box(0,h+.023,.069,w,.014,.026,'8e7454',WOOD)
    # Leave enough clear glass at eye height, frost is a transparent overlay.
    for h in [1.49,2.234]:
        p.box(0,h,.069,w,.009,.05,'bead84',WALL)
    for x in [-w*.43,w*.43]:
        p.box(x,2.368,.071,.183,.12,.003,'bf7944',PAPER,-.063)
        p.box(x,2.37,.074,.138,.071,.004,'b04834',PAPER)
    p.box(0,.103,.112,w,.198,.036,earth,WOOD)
    p.box(0,.24,.106,w,.012,.036,edge,PAINT)

def solid(p,w):
    p.box(0,1.57,0,w,3.17,.198,plaster,WALL)
    p.box(0,.647,.098,w,1.297,.021,green,WALL)
    p.box(0,.074,.119,w,.148,.032,earth,WOOD)
    p.box(0,1.282,.114,w,.031,.016,edge)
    p.box(0,1.235,.111,w,.009,.019,jade)
    p.box(0,2.876,.118,w,.084,.044,'877859',WOOD)
    for _ in range(int(w*6)):
        x=u(-.47,.47)*w; y=u(.093,1.235)
        p.box(x,y,.111,u(.012,.119),u(.008,.035),.003,pick([jade,'516c5d','536956']),WALL,(0.,0.,u(-.38,.48)))

def shell():
    p=Part('OldPlaster')
    p.box(0,-.139,0,8.63,.24,6.23,earth,WALL)
    for i in range(10):
        for j in range(7):
            p.box(-3.852+i*.856,-.036,-2.641+j*.879,.851,.072,.874,pick(['857d6f','83786a','827769','807565','7c746a']),WALL)
    p.box(0,3.19,0,8.72,.17,6.21,'897e69',WALL)
    for z in [-2.814,-1.506,.0,1.51,2.812]:
        p.box(0,3.041,z,8.39,.187,.166,'5d4533',WOOD)
    # 8.48 by 6.10. The back wall has a high row of school windows.
    panes(p.start((-.934,.0,-3.05)),5.178)
    solid(p.start((-3.881,0.,-3.05)),.718)
    solid(p.start((2.948,0.,-3.05)),2.584)
    panes(p.start((-4.24,.0,-.328),pi*.5),3.376)
    solid(p.start((-4.24,.0,-2.536),pi*.5),1.041)
    solid(p.start((-4.24,.0,2.208),pi*.5),1.696)
    solid(p.start((4.24,.0,0),-pi*.5),6.195)
    solid(p.start((0.,.0,3.05),pi),8.498)
    # The door. Old cotton draught excluder and a dim frosted pane.
    p.start((1.442,0,3.05),pi)
    p.box(0,1.175,.132,1.34,2.35,.094,earth,WOOD)
    p.box(0,1.12,.196,1.164,2.24,.049,'69482e',WOOD)
    for h in [.348,.872]:
        p.box(0,h,.226,.944,.462,.036,walnut,WOOD)
        p.box(0,h,.25,.884,.395,.044,pine,WOOD)
    p.box(0,1.65,.221,.946,.849,.021,glass,PAINT)
    for t in range(-1,2):p.box(t*.306,1.655,.245,.033,.852,.052,walnut,WOOD)
    p.box(.0,1.787,.246,.99,.041,.056,walnut,WOOD)
    p.box(-.493,1.045,.252,.084,.174,.063,'5b4933',METAL)
    p.rod((-.503,1.089,.302),(-.345,1.082,.326),.022,brass,METAL)
    # A brass hook beside the door handle.
    p.box(-.62,1.526,.203,.051,.078,.071,walnut,WOOD)
    p.pipe([(-.62,1.526,.213),(-.62,1.52,.282),(-.62,1.537,.305),(-.62,1.56,.302)],.009,brass,METAL,7)
    p.box(.0,.084,.292,1.152,.126,.107,'595254',FABRIC)
    p.box(.0,2.581,.147,.924,.222,.051,green)
    p.box(.0,2.578,.176,.889,.191,.012,bone)
    p.start()
    # Tin pipe and two light fittings, each with a braided cable.
    for x,z,h in [(-1.673,-1.226,2.471),(2.271,.844,2.54)]:
        p.rod((x,h+.081,z),(x,3.107,z),.009,coal,METAL)
        p.rod((x,h+.094,z),(x,h+.177,z),.037,'443927',METAL)
        lathe(p,x,h,z,[(.0,.184),(.012,.187),(.087,.07),(.109,.051)],edge,METAL,18)
        lathe(p,x,h,z,[(0,.175),(.021,.141),(.07,.076)],bone,PAINT,18)
        oval(p,(x,h-.019,z),(.048,.069,.048),'ffc78c',LAMP,0,10,6)
    p.pipe([(-1.68,3.068,-1.226),(-1.68,3.068,.0),(2.271,3.074,.0),(2.271,3.074,.871)],.012,ink,METAL)
    wire(p,(-3.64,2.832,2.867),(-.098,2.803,2.851),.233)
    p.finish()

def cast_iron():
    p=Part('HotPipe')
    for y in [.221,.827]:
        p.rod((-3.741,y,-2.681),(.864,y,-2.681),.036,'82795f',METAL)
        for x in [-2.848,-.45,.69]:
            p.rod((x-.04,y,-2.681),(x+.04,y,-2.681),.054,'77654b',METAL)
    for x in [-2.674+j*.101 for j in range(20)]:
        p.slab(x,.513,-2.671,.073,.703,.255,'b1a783',METAL,.035,.022)
        p.box(x,.491,-2.536,.027,.536,.022,'a09778',METAL)
        p.box(x,.48,-2.522,.006,.398,.006,'c6b58d',METAL)
    p.rod((-.413,.82,-2.68),(-.413,1.045,-2.68),.029,brass,METAL)
    brass_ring(p,(-.413,1.043,-2.681),.089,.008,red)
    p.box(-.413,1.043,-2.681,.176,.008,.02,red,METAL,.53)
    p.box(-.413,1.043,-2.681,.02,.008,.176,red,METAL,.53)
    p.start((2.951,0,-1.952),-.212)
    p.slab(0,.021,0,.887,.043,.861,'5f5c53',METAL,.03,.008)
    for i in [-1,1]:
        for j in [-1,1]:
            p.rod((.114*i,.19,.114*j),(.173*i,.032,.173*j),.032,stove,METAL)
    lathe(p,0,.116,0,[(0,.219),(.063,.235),(.548,.202),(.617,.261),(.633,.266),(.633,.001)],'443832',METAL,24)
    for h in [.199,.573,.691]:brass_ring(p,(0,h,0),.221,.015,coal)
    p.slab(0,.329,.226,.265,.171,.052,'271e1c',METAL,.009)
    for x in [-.071,-.028,.021,.07]:p.box(x,.324,.254,.014,.099,.012,'e16b32',LAMP)
    p.rod((-.244,.406,.265),(.058,.406,.265),.012,coal,METAL)
    p.pipe([(.0,.609,-.19),(.0,.72,-.315),(.0,2.57,-.315),(.0,2.64,-.44),(.0,2.64,-1.327)],.093,'483d37',METAL,16)
    for h in [.764,1.483,2.21]:brass_ring(p,(0,h,-.315),.094,.008,'554943')
    # A kettle with a folded wire handle and a soldered spout.
    lathe(p,0,.74,0,[(.0,.167),(.028,.202),(.147,.187),(.199,.116),(.207,.104),(.219,.088),(.227,.0)],'909289',METAL,20)
    p.pipe([(-.149,.82,.036),(-.232,.886,.055),(-.283,.999,.073),(-.311,1.,.08)],.036,'878779',METAL,12)
    p.pipe([(.144*cos(i*pi/18),.922+.196*sin(i*pi/18),0.) for i in range(19)],.006,'605847',METAL)
    p.rod((-.078,1.112,0),(.071,1.115,0),.015,coal,WOOD)
    p.rod((0,.955,0),(0,.994,0),.021,walnut,METAL)
    p.start((3.763,0,-2.14))
    lathe(p,0,0,0,[(.0,.127),(.292,.172),(.328,.18),(.321,.16),(.04,.118)],'736859',METAL,14)
    for j in range(16):
        oval(p,(.113*sin(j),.242+.006*j,.091*cos(j*7)),(.061,.054,.048),pick(['322f2b','2c2525','463f39']),METAL,u(0.,6.),6,4,.083)
    p.finish()

def sheet(p,x,y,z,w,h,c,turn=0.,lines=8):
    p.box(x,y,z,w,.004,h,c,PAPER,turn)
    for j in range(lines):
        a=(j/(lines-.6)-.45)*h*.889
        p.box(x+a*sin(turn),y+.0025,z+a*cos(turn),w*u(.62,.92),.001,.0025,ink,PAPER,turn)

def desk():
    p=Part('KeepersDesk').start((3.642,0,.286),-.5*pi)
    table(p,0,0,2.286,.914,.811,walnut,pine)
    p.box(-.362,.815,.018,1.255,.006,.73,'51634f',FABRIC)
    p.box(.694,.437,.021,.664,.667,.778,'5c4232',WOOD)
    for i in range(3):
        y=.221+.211*i
        p.box(.702,y,.422,.624,.197,.044,'71492f',WOOD)
        p.box(.702,y,.453,.136,.043,.025,'483a27',METAL)
        p.box(.702,y,.471,.078,.025,.012,'a78b55',METAL)
    for j in range(14):p.box(u(-1.,1.),.814,u(-.338,.41),u(.022,.121),.001,.003,walnut,WOOD,u(.1,1.2))
    # Ten pages showing through the ribbon binding of the visitors' book.
    p.slab(-.226,.831,.134,.485,.02,.347,'384f4b',FABRIC,.014,.002,-.138)
    for i in range(4):p.box(-.22,.842+.002*i,.134,.473,.002,.329,pick([paper,bone,'c1ba97']),PAPER,-.143+.017*i)
    for j in range(10):
        y=-.011+.032*j
        p.box(-.22,.852,y,.432,.002,.0012,'927859',PAPER,-.089)
    for dx in [-.216,-.077,.059,.214]:
        p.box(-.22+dx,.852,.132+dx*.089,.0016,.002,.289,'955c44',PAPER,-.089)
    p.rod((-.467,.862,.33),(-.354,.864,.224),.006,'252e3b',PAINT)
    p.rod((-.478,.861,.342),(-.465,.862,.328),.0005,dull,METAL,7,.005)
    # Traffic of hand written numbers tucked behind the desk pad.
    for i in range(6):sheet(p,.149,.822+i*.0024,-.193,.192,.151,pick([paper,tea]),u(-.207,.093),4)
    cup(p,-.553,.817,-.218)
    for _ in range(8):
        p.rod((-.554,.842,-.219),(-.558+u(-.067,.082),1.053+u(-.01,.03),-.218+u(-.038,.05)),.0043,pick([red,walnut,'35425f',new]),PAINT,7)
    # A black dial phone.
    x=.647; y=.818; z=.109
    p.slab(x,y+.033,z,.28,.066,.216,coal,PAINT,.037,.009)
    p.slab(x,y+.073,z-.013,.257,.071,.182,'272325',PAINT,.044,.009)
    p.rod((x,y+.105,z+.014),(x,y+.119,z+.014),.077,'99896c',METAL,22)
    p.rod((x,y+.117,z+.014),(x,y+.121,z+.014),.033,'dfcdaa',PAPER,20)
    for j in range(10):
        a=j*.55
        dx=.056*sin(a); dz=.056*cos(a)
        p.rod((x+dx,y+.118,z+.014+dz),(x+dx,y+.121,z+.014+dz),.0097,'44372c',PAINT,7)
    for s in [-1,1]:
        p.rod((x+.12*s,y+.096,z-.087),(x+.12*s,y+.185,z-.087),.044,coal,PAINT,13,.033)
    p.slab(.647,1.012,.022,.286,.035,.048,'1c1917',PAINT,.019,.004)
    p.pipe([(.798,.992,.022),(.91,.962,.106),(.953,.857,.181),(.87,.838,.304),(.716,.838,.322),(.761,.849,.202)],.005,ink,FABRIC)
    thermos(p,.931,.812,-.217,red)
    # One sweet potato and last Friday's newspaper.
    sheet(p,-.786,.822,.15,.388,.401,'c1b68e',.11,19)
    p.box(-.804,.826,.004,.342,.003,.04,'b8a988',PAPER,.11)
    oval(p,(-.827,.883,.165),(.121,.061,.053),'9f4724',PAINT,(.0,-.534,.12),13,6,.083)
    oval(p,(-.761,.925,.203),(.043,.023,.044),'efac37',PAINT,.4,9,4,.063)
    oval(p,(-.906,.847,.083),(.069,.036,.035),'673520',PAINT,(0.,-.524,-.286),8,4,.083)
    for j in range(24):
        q=u(-.1,.125)
        oval(p,(-.816+q,.935+q*.12-.41*q*q,.161+q*.56+u(-.023,.019)),(.008,.003,.006),pick([walnut,red,'cd7029']),PAINT,u(0.,6.),5,3)
    # Small cubbies. Letters are backed by offset geometry, labels by Godot.
    p.start((4.114,0,.232),-pi*.5)
    p.box(0,1.937,0,2.156,1.242,.044,earth,WOOD)
    for j in range(8):p.box(0,1.351+j*.168,.111,2.233,.024,.228,pine,WOOD)
    for i in range(6):
        dx=(i-2.5)*.429
        p.box(dx,1.932,.108,.024,1.17,.221,walnut,WOOD)
        if i==5:continue
        for j in range(7):
            if (i,j) in [(0,3),(3,4),(3,5),(1,1),(4,0),(2,1)]:continue
            x=dx+.213; y=2.369-.168*j
            if (i,j)==(2,6):
                p.box(x,y+.046,.111,.327,.071,.208,'8d502e',PAPER,-.118)
                p.box(x,y+.046,.111,.013,.078,.212,'d6a868',FABRIC,-.118)
                p.box(x+.033,y+.104,.247,.179,.09,.009,paper,PAPER,(0,0,.167))
                continue
            for k in range(rng.randint(1,6)):
                p.box(x+u(-.033,.027),y+.016+.012*k,.127+u(-.016,.053),u(.168,.331),.012,.184,pick([bone,paper,'c6ae8c','907759']),PAPER,u(-.193,.148))
            if j%3==1:
                p.box(x-.106,y+.073,.087,.096,.067,.163,pick([jade,'bac0ac',red]),PAPER)
    p.box(0,2.683,.019,1.724,.149,.022,'e0d2a7',PAPER)
    p.finish()

def corner():
    p=Part('SentryCorner')
    bench(p,-1.951,2.47,2.62)
    p.box(-1.957,.762,2.625,2.651,.228,.064,'6c442e',WOOD)
    for x in [-.921,-2.912]:p.box(x,.611,2.624,.049,.529,.042,walnut,WOOD)
    for i in range(8):
        p.slab(-2.815,.483+i*.021,2.5,.371,.021,.276,pick([paper,'b6a47e','8d9a90']),PAPER,.016,.002,u(-.14,.14))
    p.start((-1.466,.471,2.447),-.193)
    p.slab(0,.178,0,.382,.353,.164,'445149',FABRIC,.041)
    for x in [-.08,.08]:
        p.box(x,.176,-.071,.029,.269,.037,'8a7954',FABRIC)
        p.box(x,.136,-.103,.034,.046,.012,'97845e',METAL)
    p.pipe([(-.08,.324,0.),(-.066,.399,0.),(.065,.403,0.),(.079,.321,0.)],.009,'483d2f',FABRIC)
    p.start((-.957,0,2.946),pi)
    p.box(.0,1.846,.071,1.004,.736,.036,'74533e',WOOD)
    p.box(.0,1.846,.092,.924,.68,.014,'344844',PAINT)
    for i in range(3):
        j=(i-1)*.299
        p.box(j,1.821,.103,.26,.452,.003,pick(['c7b993',bone,paper]),PAPER,(0.,0.,u(-.057,.052)))
        p.box(j,2.06,.111,.019,.019,.012,red,METAL)
        for k in range(8):
            p.box(j,1.938-k*.042,.109,.206,.004,.002,pick([walnut,'968368']),PAPER)
    p.start((-2.658,0.,2.944),pi)
    p.rod((0,2.102,0),(0,2.102,.083),.254,'643e2e',WOOD,32)
    p.rod((0,2.102,.082),(0,2.102,.097),.23,bone,PAPER,32)
    for i in range(12):
        a=i*pi/6
        p.box(.199*sin(a),2.102+.199*cos(a),.099,.011,.041,.009,coal,METAL,(0,0,-a))
    p.rod((0,2.102,.101),(.015,1.962,.101),.008,coal,METAL)
    p.rod((0,2.102,.103),(-.164,2.155,.103),.005,ink,METAL)
    hand=Part('SecondsNeedle')
    hand.rod((.0,-.024,.0),(.0,.174,.0),.0035,red,METAL)
    hand.rod((.0,.0,-.006),(.0,.0,.009),.014,brass,METAL)
    hand.finish((-2.658,2.102,2.835))
    # A box for the outgoing paper, right at the exit.
    p.start((.343,0.,2.92),pi)
    p.box(0,1.284,.081,.493,.596,.152,red,PAINT)
    p.box(0,1.467,.168,.411,.044,.026,'332421',METAL)
    p.box(0,1.502,.182,.441,.019,.071,'a94a2f',METAL)
    p.box(0,1.309,.168,.315,.116,.012,bone,PAPER)
    p.box(0,1.072,.158,.456,.025,.016,'753123',METAL)
    p.box(.137,1.128,.167,.058,.054,.018,brass,METAL)
    p.box(.137,1.128,.18,.016,.032,.022,coal,METAL)
    # A jacket by the alcove and an umbrella pail.
    p.start((3.089,0.,2.732),pi)
    lathe(p,0,0,0,[(0,.132),(.334,.16),(.334,.149),(.018,.123),(.018,.001)],'537573',METAL,19)
    for i,c in enumerate([edge,'6c3841',ink]):
        dx=(i-1)*.128
        p.rod((.0,.163,0),(dx,.74,dx*.73),.021,c,FABRIC,10,.067)
        p.rod((dx,.74,dx*.73),(dx*.98,.824,dx*.73),.011,coal,METAL)
        p.pipe([(dx+.044*(1.-cos(pi*j/7)),.824+.043*sin(pi*j/7),dx*.73) for j in range(8)],.012,'866344',WOOD,7)
    p.box(.02,1.923,-.111,1.381,.092,.12,walnut,WOOD)
    for k in [-.52,-.22,.173,.47]:
        p.rod((k,1.92,-.12),(k,2.023,.068),.015,brass,METAL)
    p.box(.44,1.667,.036,.269,.59,.049,'bda085',FABRIC,(.04,.077,.134))
    for i in [-1,1]:
        p.box(.44+i*.071,1.43,.084,.023,.093,.009,'7e4e40',FABRIC)
    # Metal pot on the sill, an exercise book and pump.
    p.start()
    plant(p,.878,.918,-2.948,.11)
    cup(p,1.26,.914,-2.963,'be955b',walnut)
    p.box(-3.877,.026,-2.44,.237,.049,.087,coal,METAL)
    p.rod((-3.876,.026,-2.44),(-3.888,.717,-2.42),.039,'495743',METAL)
    p.rod((-3.888,.717,-2.42),(-3.889,.949,-2.42),.016,'ab9b78',METAL)
    p.rod((-4.013,.95,-2.42),(-3.76,.95,-2.42),.017,'82532b',WOOD)
    p.pipe([(-3.846,.094,-2.434),(-3.779,.326,-2.4),(-3.817,.91,-2.41),(-3.997,.901,-2.46),(-4.012,.219,-2.46)],.009,ink,METAL)
    p.finish()

def warmer():
    # Small mitten slipped around a mug. Thumb and embroidered snowflake.
    p=Part('HotWater')
    cup(p,0,.008,0,'d1c6ac','263841')
    p.rod((.0,.052,.0),(.0,.055,.0),.047,'958971',PAINT,17)
    lathe(p,0.,0.,0.,[(.0,.018),(.007,.052),(.021,.058),(.06,.056),(.073,.059),(.07,.051),(.0,.048)],'982f25',FABRIC,22)
    for j in range(3):
        brass_ring(p,(0,.073-.006*j,0.),.058,.0027,'c99d6d' if j==1 else '95342c')
    for j in range(4):
        v=j*pi/4
        x,y=.017*cos(v),.017*sin(v)
        p.rod((x,.035+y,-.058),(-x,.035-y,-.058),.00184,'d9b586',FABRIC,5)
    oval(p,(-.066,.037,-.016),(.016,.035,.017),'9d3027',FABRIC,(.0,.0,-.52),10,7)
    p.finish((-1.808,.478,2.443))

def outdoors():
    # The room faces the school. The low brick wall and bicycle shed
    # mask the end of the snow without closing the winter sky.
    p=Part('FirstSnow')
    p.box(-1,-.244,-12.,64.,.21,54.,snow,WALL)
    for wing in range(2):
        p.start((0,.0,-21.) if wing==0 else (-19,.0,-4.),0 if wing==0 else pi*.5)
        p.box(.0,6.384,-2.,46.,13.,4.,'777f83',WALL)
        for i in range(4):
            h=i*3.236
            p.box(.0,h,.83,46.3,.414,2.08,'889296',WALL)
            p.box(.0,h+1.085,1.67,46.2,.114,.071,'22343d',METAL)
            p.box(.0,h+1.141,1.678,46.2,.037,.109,snow,WALL)
            for j in range(-6,7):
                x=j*3.531
                p.box(x+1.755,h+1.62,1.675,.32,3.254,.302,'78858d',WALL)
                p.box(x,h+1.711,.084,2.755,1.672,.187,glass,WALL)
                if (i==1 or i==0) and (j+wing)%5 not in (0,4):
                    p.box(x,h+1.708,.185,2.702,1.62,.02,pick(['b49868','b9ab83','d3b575']),LAMP)
                for k in range(-2,3):p.box(x+k*.668,h+1.732,.233,.065,1.71,.08,'3e4649',METAL)
                p.box(x,h+1.986,.255,2.721,.07,.073,'334445',METAL)
                for k in range(-3,4):p.box(x+k*.416,h+.651,1.688,.039,.863,.069,'2f3b40',METAL)
        p.box(.0,13.,.526,46.,.38,3.53,'98a0a1',WALL)
    p.start()
    for x,z in [(-7.81,-10.418),(7.595,-7.882),(-10.113,4.821)]:
        p.rod((x,-.166,z),(x,4.937,z),.067,'313a41',METAL,7,.042)
        p.rod((x,4.748,z),(x+.61,5.081,z),.035,'303940',METAL)
        p.slab(x+.68,5.044,z,.531,.096,.307,ink,METAL,.047,.019)
        p.box(x+.732,4.981,z,.297,.063,.203,'f6ca8e',LAMP)
    for h in [3.414,3.663]:
        for i in [-1,1]:
            x=-7.901
            wire(p,(x,h,9.),(x-.267,h,-7.-.082*i),.762,.012)
            wire(p,(x-.267,h,-7.),(21.,h,-7.-.082*i),.945,.012)
    for i in range(2):
        z=-7.081 if i==0 else 9.016
        p.rod((-8.162,-.15,z),(-8.162,3.986,z),.124,'625c4e',WOOD,8,.071)
        p.box(-8.16,3.472,z,.963,.086,.111,'534a43',WOOD)
    # Wheel rims are only 16-sided in the distance.
    p.start((-10.85,0,-2.),pi*.5)
    for i in range(19):
        z=u(-.09,.167)
        x=i*.657-6.
        for k in [-1,1]:
            j=z+.536*k
            p.pipe([(x+.43*k*.211,.273+.347*sin(a*pi/8),j+.347*cos(a*pi/8)) for a in range(16)],.023,ink,METAL,6,True)
            p.rod((x,1.06,j-.14),(x+.091*k,.273,j),.022,'3f4c53',METAL)
            p.rod((x+.09*k,.273,j),(x,.282,z),.015,earth,METAL)
        p.rod((x,1.04,z-.59),(x,.333,z),.014,pick([walnut,earth,ink]),METAL)
        p.box(x,.969,z+.202,.189,.093,.283,earth,FABRIC)
        p.box(x,1.013,z+.202,.182,.034,.271,snow,WALL)
        p.box(x,1.058,z-.59,.518,.047,.071,ink,METAL)
    for j in [-1,1]:
        for i in range(-2,3):
            p.rod((i*3.12,-.13,j*1.238),(i*3.12,2.331+j*.071,j*1.238),.057,edge,METAL)
    p.box(0,2.368,0,13.28,.099,3.601,edge,METAL,(-.048,0,0))
    p.box(0,2.434,0,13.29,.064,3.595,snow,WALL,(-.048,0,0))
    p.finish()

def winter():
    p=Part('Twigs')
    for j in range(12):
        x,z=u(-13.,11.),u(-16.462,-13.113)
        if j<4:x,z=[(-3.46,-5.78),(2.183,-8.36),(-6.112,2.691),(-6.02,-3.812)][j]
        p.start((x,-.136,z))
        top=u(3.94,7.449)
        p.rod((0,0,0),(.096,top,-.117),.151,earth,WOOD,8,.063)
        p.rod((0,.02,0),(.018,1.082,-.021),.156,'9ca59d',WALL,8,.141)
        for i in range(11):
            a=tau*i/11+u(-.186,.174)
            l=u(.597,1.681)
            y=u(1.631,top*.975)
            dx=sin(a)*l; dz=cos(a)*l
            p.rod((.06,y,-.061),(dx,y+1.45,dz),.046,earth,WOOD,5,.017)
            p.rod((dx*.47,y+.718,dz*.47),(dx*.76,y+2.062,dz*.74),.019,earth,WOOD,5,.004)
            p.rod((dx,y+1.45,dz),(dx*1.47,y+2.62,dz*1.19),.017,earth,WOOD,5,.005)
        for i in range(5):
            oval(p,(u(-.25,.25),.021,u(-.21,.21)),(.51,.098,.424),'cad0ce',WALL,u(.0,6.),7,3,.16)
    p.start()
    # A rough track of shoes leading to the porch.
    for j in range(29):
        h=2.164+j*.416
        x=1.69+sin(h*.579)*.671+(-.117 if j%2 else .117)
        p.box(x,-.135,-h,.092,.009,.21,'73818c',ROAD,-.3*cos(h*.579))
    p.finish()


def underfoot():
    p=Part('Gravel')
    # Ridges on a straw mat. Some snow came inside.
    p.start((1.425,.0,2.364),-.041)
    p.slab(0,.011,0,1.362,.014,.706,'745032',FABRIC,.021,.004)
    for j in range(27):
        z=(j-13)*.024
        p.box(.0,.019,z,u(1.302,1.361),.009,.013,pick(['855934','714732','694434','8b653e']),FABRIC)
    for i in [-1,1]:
        for j in range(2):p.box(i*(.58+.029*j),.024,0,.011,.004,.688,'644632',FABRIC)
    p.start()
    for i in range(12):
        x,z=1.457-.182*i+.117*(1 if i%2 else -1),1.961-.266*i
        p.slab(x,.001,z,.082,.002,.113,'655d50',ROAD,.035,0,.52+.139*(i%2))
        p.slab(x+.079,.001,z+.101,.069,.002,.059,'696154',ROAD,.029,0,.41)
        for j in range(6 if i<6 else 3):
            p.box(x+u(-.074,.174),.003,z+u(-.021,.152),u(.005,.031),.003,u(.009,.026),pick(['665a4b','887965','b1a88f']),ROAD,u(-.18,.18))
    # An assortment of old rubber overshoes left under the hot pipe.
    for i,x in enumerate([-2.614,-2.446,-1.484,-1.33,-1.16]):
        p.start((x,.001,u(-2.376,-2.165)),u(-.42,.42))
        p.slab(.0,.014,.0,.118,.027,.271,coal,FABRIC,.05,.008)
        p.slab(.0,.06,-.017,.112,.079,.199,'4d4338',FABRIC,.045,.011)
        oval(p,(0,.045,.068),(.055,.036,.064),'52473b',FABRIC,0,9,4)
        lathe(p,0,.084,-.055,[(.0,.058),(.059,.062),(.064,.061),(.064,.047),(.008,.04)],'544436',FABRIC,13)
        lathe(p,0,.133,-.055,[(.0,.063),(.016,.064),(.016,.04),(.006,.043)],pick(['c0ad83','a48e68']),FABRIC,13)
        p.rod((.0,.1,-.055),(.0,.119,-.055),.047,'291e1a',FABRIC,14)
    p.start((-4.086,0,1.983),pi*.5)
    # Tattered union calendar with a thick torn top and a pocket for chalk.
    p.box(0,1.893,0,.682,.951,.033,'8a3729',WOOD)
    p.box(0,1.794,.035,.618,.724,.047,'cbb88f',PAPER)
    p.box(0,2.114,.066,.62,.027,.018,'8d6741',WOOD)
    p.box(.0,1.57,.065,.492,.02,.012,'995644',PAPER)
    for j in range(3):
        p.box(-.27,1.5+j*.043,.063,.029,.022,.007,red,PAPER)
    p.start()
    # The short post between the windows carries a green frosted light switch.
    p.box(-3.792,1.461,-2.934,.146,.217,.077,'524637',WOOD)
    p.box(-3.793,1.467,-2.876,.114,.144,.064,'b7a57e',PAINT)
    p.box(-3.793,1.469,-2.83,.074,.081,.03,'dad6c4',PAINT,(-.119,.0,.0))
    p.rod((-3.803,1.46,-2.932),(-3.803,2.934,-2.932),.012,'4a4534',METAL)
    # A basket of books, some already mended. A ribbon holds the oldest one.
    p.start((-3.627,.0,2.132),.329)
    p.box(0.,.18,.0,.441,.347,.367,'8b613a',WOOD)
    for k in range(7):
        for j in [-1,1]:
            p.box(0.,.027+k*.05,.184*j,.466,.043,.015,pick([new,'aa7244']),WOOD)
    for j in range(8):
        p.box((j-3.5)*.046,.32,.0,.04,u(.186,.236),.298,pick([walnut,red,tea,paper,edge]),PAPER,(u(-.3,.21),0.,0.))
    p.pipe([(-.24,.291,.0),(-.239,.456,.0),(-.1,.626,.0),(.106,.62,.0),(.242,.475,.0),(.239,.274,.0)],.019,'916139',WOOD)
    p.finish()

if __name__=='__main__':
    clear()
    shell()
    cast_iron()
    desk()
    corner()
    underfoot()
    outdoors()
    winter()
    wool.make()
    warmer()
    output('Porter08',(1.489,1.599,1.965),(-.938,1.21,-1.487))
