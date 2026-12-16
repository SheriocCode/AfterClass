"""County coach station, July 2002. Godot coordinates, +Y up.
The front windscreens and right-hand door face +X and +Z respectively.
Service counter, baggage stand, pavement, mail slot and wheel pivots match
scripts/world/coach_yard.gd. No textures or fonts are baked into these files.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from lanes import road_bike,locust
from seeds import oval
from north_window import brass_ring,lathe,wire,plant,thermos,cup,flower

rng=Random(200207)
u=rng.uniform
pick=rng.choice
milk='dfd8be'
cream='dad3aa'
chrome='a09d8a'
steel='647071'
road='777771'
warm='85786a'
soot='2f3535'
bottle='285e58'
lagoon='467870'
iron='354744'
rust='7c5543'
brick='8a4438'
coral='b74e33'
green='4d7865'
orange='c67c38'
jade='628a75'
umber='725e4d'
leather='704632'
ash='9d9d8e'
brass='b0894b'
black='1c2223'
navy='243d49'
blue='475876'
bluegrey='5e6a77'
post='245847'
mustard='bd923c'
paper='ebe0bb'
glow='ffdf9e'
tint='394d51'
mist='849287'
darkwood='50372b'

def hoop(p,at,rad,thickness,c,tag=METAL,n=20):
    x,y,z=at
    p.pipe([(x+rad*cos(j*tau/n),y+rad*sin(j*tau/n),z) for j in range(n)],
           thickness,c,tag,8,True)

def sidewheel(name,x,z):
    p=Part(name)
    direction=1 if z>0 else -1
    def layer(a,b,r,c,finish=PAINT):
        p.rod((0,0,direction*a),(0,0,direction*b),r,c,finish,32)
    layer(-.142,.141,.452,black)
    layer(.11,.164,.417,soot)
    layer(.137,.171,.325,iron)
    layer(.165,.19,.274,chrome,METAL)
    layer(.19,.211,.174,steel,METAL)
    layer(.21,.233,.096,black)
    layer(.23,.259,.081,chrome,METAL)
    hoop(p,(0,0,direction*.193),.275,.017,ash)
    for j in range(10):
        for r,a,c in [(.134,.021,chrome),(.21,.029,soot)]:
            xx=r*cos(j*tau/10);yy=r*sin(j*tau/10)
            p.rod((xx,yy,direction*.187),(xx,yy,direction*(.223 if r<.14 else .194)),a,c,METAL,6)
    p.finish((x,.456,z))

def bus():
    p=Part('Coach')
    p.slab(0,.524,0,9.56,.449,2.395,iron,METAL,.193,.043)
    p.slab(0,1.25,0,9.58,1.459,2.442,cream,PAINT,.19,.066)
    p.slab(0,.649,0,9.676,.412,2.509,bottle,PAINT,.22,.042)
    p.slab(0,1.431,0,9.599,.348,2.468,lagoon,PAINT,.181,.011)
    p.slab(.0,1.225,.0,9.613,.057,2.483,coral,PAINT,.17,.006)
    p.slab(.0,1.158,.0,9.612,.027,2.483,orange,PAINT,.17,.004)
    p.slab(.0,2.06,.0,9.453,1.373,2.381,navy,METAL,.258,.08)
    p.slab(.0,2.683,.0,9.461,.271,2.44,cream,PAINT,.327,.068)
    p.slab(.0,2.825,.0,9.243,.163,2.382,milk,PAINT,.392,.075)
    p.slab(-1.45,2.924,0,4.668,.134,1.867,ash,METAL,.239,.041)
    p.slab(2.136,2.948,0,.832,.116,.82,ash,METAL,.092,.032)
    for x in [-3.26,3.26]:
        p.box(x,.367,0,1.25,.34,2.545,soot)
    for s in [-1,1]:
        z=1.227*s
        p.box(-.111,2.585,z,8.932,.033,.041,chrome,METAL)
        p.box(-.111,1.535,z,8.957,.032,.047,chrome,METAL)
        for j in range(9):
            x=-4.021+j*1.014
            if s>0 and j in (7,8):continue
            p.box(x,2.054,z-.008*s,1.027,1.033,.029,black)
            p.slab(x,2.069,z+.009*s,.951,.009,.938,pick(['324c53','3c5357','334852']),METAL,.062,.003,(pi/2,0,0))
            # Soft seat tops and gathered cloth caught behind the glass.
            p.slab(x-.179,1.708,z+.015*s,.431,.009,.212,'4d605b',FABRIC,.051,.002,(pi/2,0,0))
            p.box(x-.179,1.803,z+.021*s,.253,.038,.007,'969889',FABRIC)
            if j not in (3,6,8):
                for i in range(4):
                    p.box(x-.414+i*.039,1.981,z+(.017+i*.001)*s,.047,.729,.007,['667b77','6f7f78','808980','566662'][i],FABRIC,(0,0,(i-1.5)*.013))
            p.box(x,2.352,z+.028*s,.939,.027,.017,steel,METAL)
            p.box(x+.142,2.07,z+.032*s,.024,.932,.02,steel,METAL)
            p.box(x+.156,2.113,z+.045*s,.022,.093,.015,ash,METAL)
            # A thin sliver of reflected roof in a dusty window.
            p.box(x+.067,2.19,z+.016*s,.619,.023,.003,'63787c',PAINT,(0,0,.089))
            p.box(x+.469,2.053,z+.035*s,.038,1.032,.014,soot)
        for x in [-3.26,3.26]:
            p.slab(x,.604,z+.026*s,1.211,.054,.756,iron,PAINT,.337,.018,(pi/2,0,0))
            p.slab(x,.523,z+.051*s,1.107,.042,.787,black,PAINT,.317,.013,(pi/2,0,0))
            pts=[(x+.575*cos(t),.453+.575*sin(t),z+.082*s) for t in [j*pi/16. for j in range(17)]]
            p.pipe(pts,.022,chrome,METAL,8)
        for j in range(4):
            x=-2.039+j*1.201
            if j==3 and s>0:continue
            p.box(x,.789,z+.045*s,1.174,.584,.018,soot)
            p.box(x,.79,z+.058*s,1.142,.553,.021,'3e6b64',PAINT)
            p.slab(x,.963,z+.076*s,.194,.025,.067,soot,PAINT,.021,.004,(pi/2,0,0))
            p.box(x,.971,z+.092*s,.126,.023,.017,ash,METAL)
        for x in [-4.391,-2.126,-.41,1.42,4.403]:
            p.box(x,.638,z+.061*s,.148,.063,.023,orange)
        for i in range(6):p.box(-4.173,.86+i*.051,z+.049*s,.67,.018,.018,iron)
        p.box(4.683,.531,.96*s,.26,.239,.374,soot)
        p.rod((4.798,.546,.93*s),(4.871,.546,.93*s),.104,milk,LAMP,14)
        p.box(-4.793,.884,.98*s,.026,.49,.182,brick)
        p.box(-4.812,.934,.98*s,.019,.08,.154,orange)
        p.box(4.714,2.065,.542*s,.111,.913,1.041,'3a5559',METAL)
        p.rod((4.807,1.596,.231*s),(4.809,1.861,.654*s),.017,black)
        p.rod((4.814,1.719,.357*s),(4.814,2.04,.934*s),.022,black)
    p.box(4.799,1.029,0,.034,.492,1.288,soot)
    for j in range(5):p.box(4.82,.872+.075*j,.0,.023,.031,1.235,steel,METAL)
    p.box(4.86,.491,0,.104,.139,2.326,chrome,METAL)
    p.box(4.94,.546,0,.033,.171,.589,mustard)
    p.box(4.734,2.631,.0,.07,.239,1.409,bottle)
    p.pipe([(4.393,2.583,1.129),(4.652,2.651,1.468),(4.81,2.426,1.525),(4.811,2.132,1.521)],.026,steel,METAL)
    p.slab(4.849,2.223,1.512,.102,.453,.194,iron,PAINT,.04,.024)
    # Folding door is just to the left of the front wheel from the curb.
    p.box(2.113,1.468,1.311,1.032,2.239,.038,soot)
    for x in [1.871,2.36]:
        p.box(x,1.473,1.345,.455,2.122,.036,green)
        for y,h in [(.84,.731),(1.895,1.11)]:
            p.slab(x,y,1.382,.353,.035,h,navy,PAINT,.049,.006,(pi/2,0,0))
            p.box(x-.046,y+.04,1.406,.022,h*.86,.004,'476266',METAL)
    p.box(3.581,1.973,1.226,1.767,1.098,.051,black)
    p.slab(3.58,1.992,1.265,1.69,.028,.936,tint,METAL,.081,.006,(pi/2,0,0))
    p.box(3.134,2.,1.294,.022,.957,.015,steel,METAL)
    p.box(3.745,1.733,1.31,1.272,.269,.04,cream,PAPER)
    p.box(-.372,1.797,1.285,1.562,.294,.036,paper,PAPER,(0,0,-.039))
    p.box(-1.918,1.319,1.261,.823,.203,.032,cream,PAINT)
    for i in range(4):
        sidewheel('CoachWheel'+str(i),[-3.26,3.26][i%2],1.244 if i<2 else -1.244)
    p.finish()

def booth(p):
    # Postal agency faces the benches across the hall.
    p.start((-5.153,0,.148))
    p.box(0,1.486,-.329,3.784,2.961,2.289,green,WALL)
    for x in range(16):
        p.box(-1.726+x*.231,.421,1.005,.228,.84,.051,pick([bottle,post,bottle]),WOOD)
    p.box(0,.406,1,3.761,.86,.221,bottle,WOOD)
    for x in [-1.766,-.994,.961,1.734]:
        p.box(x,1.673,1,.114,1.752,.144,post,WOOD)
        p.box(x+.019,1.648,1.08,.016,1.69,.013,jade,WOOD)
    for x in [-1.357,1.333]:
        p.box(x,1.647,.912,.622,1.467,.041,tint,METAL)
        for d in range(4):
            p.box(x-.239+.154*d,1.65,.981,.018,1.443,.018,iron,METAL)
        p.box(x,1.433,1.005,.619,.061,.069,green,WOOD)
        p.box(x,2.144,1.005,.619,.041,.069,green,WOOD)
        p.box(x,1.804,1.023,.51,.554,.015,paper,PAPER,(0,0,u(-.044,.022)))
        p.box(x,2.063,1.031,.512,.023,.007,brick)
    p.box(0,1.713,.835,1.868,1.899,.018,soot,WOOD)
    p.box(0,2.312,.988,1.926,.128,.104,bottle,WOOD)
    for j in range(9):
        p.box(-.823+j*.205,2.094,.971,.196,.292,.141,green,WOOD)
        p.box(-.823+j*.205,2.088,1.049,.11,.082,.017,cream,PAPER)
    for j in range(5):
        x=-.787+.389*j
        p.box(x,1.773,.977,.385,.301,.118,leather,WOOD)
        p.box(x,1.76,1.049,.336,.24,.03,umber,WOOD)
        p.box(x,1.793,1.089,.123,.071,.006,milk,PAPER)
        p.rod((x,1.708,1.064),(x,1.708,1.109),.023,brass)
    for x in [-.819,-.661,-.50,.57,.713,.862]:p.rod((x,.891,1.129),(x,2.301,1.129),.011,chrome)
    p.box(-.041,1.581,1.128,1.906,.029,.044,ash,METAL)
    p.box(0,2.599,1.046,3.92,.476,.192,post)
    for y in (2.411,2.796):
        p.box(0,y,1.147,3.825,.012,.013,'baa964')
    for k in range(33):
        x=-1.908+k*.119
        fabric='2d6257' if (k//3)%2==0 else 'bdb995'
        p.box(x,2.748,1.426,.12,.03,.916,fabric,FABRIC,(.215,0,0))
        p.box(x,2.598,1.872,.117,.111,.031,fabric,FABRIC)
        p.rod((x-.058,2.555,1.865),(x+.058,2.555,1.862),.023,fabric,FABRIC)
    p.slab(.0,.869,1.395,3.686,.086,.991,'866b53',WOOD,.064,.007)
    p.box(0,.909,1.407,3.428,.011,.893,'577466',FABRIC)
    for i in range(9):p.box(-1.516,.93+i*.008,1.369,.281,.009,.235,pick([milk,cream,paper]),PAPER,u(-.173,.119))
    p.box(-1.359,.943,1.651,.341,.024,.171,brick,PAINT,.235)
    for j in range(4):
        x=1.397+j*.075
        p.rod((x, .918,1.652),(x+.056,.965,1.707),.047,iron)
        p.rod((x+.056,.965,1.707),(x+.145,1.042,1.813),.023,leather,WOOD)
    # Upright posting pillar, with a cast cap and a red enamel plate.
    x=2.414
    z=1.296
    lathe(p,x,.0,z,[(0.,.409),(.091,.402),(.156,.376),(.23,.346),(1.363,.346),
                      (1.41,.382),(1.442,.374),(1.507,.341),(1.604,.24),(1.666,.049),(1.68,0)],post,PAINT,32)
    for y,r in [(.18,.358),(.28,.349),(.961,.35),(1.358,.355),(1.414,.383)]:
        brass_ring(p,(x,y,z),r,.01,'627a55',PAINT)
    p.box(x,1.187,z+.329,.476,.303,.089,green)
    p.box(x,1.157,z+.381,.382,.093,.046,black)
    p.box(x,1.217,z+.446,.441,.033,.177,post,PAINT,(.116,0,0))
    p.box(x,.739,z+.341,.329,.338,.038,cream)
    p.box(x,.758,z+.37,.307,.026,.012,brick)
    p.box(x,.503,z+.353,.292,.078,.019,brick)
    p.start()

def cart(p):
    # Breakfast cart, sacks of tea eggs and a half-open enamel stock pot.
    p.start((5.375,0.,2.76),-.907)
    p.box(0,.594,.0,1.474,.521,.844,lagoon,WOOD)
    for x in [-.627,.627]:
        for z in [-.414,.414]:
            p.rod((x-.07,.223,z),(x+.07,.223,z),.201,black)
            p.rod((x-.076,.223,z),(x+.076,.223,z),.132,steel)
            p.box(x,.406,z,.062,.471,.064,chrome)
        p.rod((x,.843,-.346),(x,2.254,-.346),.027,steel)
    p.slab(.0,.853,.0,1.681,.066,.974,'a79472',WOOD,.042,.008)
    p.slab(.0,.593,.439,1.03,.039,.289,cream,PAPER,.021,.005,(pi/2,.0,-.019))
    for k in range(21):
        c=brick if (k//3)%2 else 'cfbd91'
        p.box(-.96+k*.096,2.096,.066,.095,.042,1.252,c,FABRIC,(.155,0,0))
        p.box(-.96+k*.096,1.933,.677,.095,.145,.028,c,FABRIC)
    p.box(.0,1.763,-.329,1.194,.476,.047,cream,PAPER,(.0,.0,-.012))
    p.box(.0,1.911,-.294,1.158,.018,.012,coral)
    p.rod((-.201,.885,.0),(-.201,.967,.0),.247,black)
    p.rod((-.201,.965,.0),(-.201,1.139,.0),.222,navy,PAINT,27,.251)
    p.rod((-.201,1.113,.0),(-.201,1.136,.0),.24,'3c261c',PAINT,27)
    brass_ring(p,(-.201,1.147,.0),.253,.011,ash)
    for j in range(21):
        a=j*2.393
        r=.217*(j/21)**.53
        oval(p,(-.201+cos(a)*r,1.143,sin(a)*r),(.033,.028,.043),pick(['956137','a9753c','7c542d','975733']),PAINT,u(.0,5.),n=11,h=7)
    p.rod((-.412,1.096,-.092),(-.441,1.179,-.122),.246,'587577',PAINT,21,.132)
    p.rod((-.441,1.179,-.122),(-.469,1.219,-.136),.039,black)
    thermos(p,.474,.891,-.124,brick)
    cup(p,.581,.891,.213,cream)
    for j in range(11):
        p.box(.246,.896+j*.005,.217,.232,.006,.301,'b59a6f',PAPER,u(.05,.21))
    p.start()

def gate(p):
    # Open concourse faces the idling coach. The yellow edge has worn away.
    p.box(0,-.169,0,85.,.167,39.,road,ROAD)
    p.box(.0,-.117,2.18,24.,.224,9.813,'8a9185',ROAD)
    for j in range(20):
        x=-11.358+j*1.199
        for k in range(8):
            z=-2.138+k*1.191
            p.box(x,-.008,z,1.195,.015,1.188,pick(['818780','868b81','8a8e83','818982']),ROAD)
        if j%4!=2:p.box(x,.0021,-2.197,1.176,.002,.069,'ad9663',ROAD)
        for h in range(3):
            p.box(x+(h-1)*.397,-.022,-2.743,.389,.107,.109,'939384',WALL)
    for j in range(101):
        x=u(-9.973,10.04)
        z=u(-2.267,5.684)
        p.box(x,.005,z,u(.024,.126),.002,u(.008,.029),pick(['6b7469','a59f82','766654']),ROAD,u(.0,6.2))
    p.box(-.0,2.24,6.541,22.,4.53,.419,'92958a',WALL)
    p.box(-.0,.633,6.295,22.,1.256,.143,lagoon,WALL)
    for j in range(8):
        x=-9.089+j*2.521
        p.box(x,2.26,6.217,2.427,2.06,.135,iron,METAL)
        for i in range(4):
            xx=x+(i-1.5)*.582
            for y,h in [(2.021,1.401),(2.983,.433)]:
                p.box(xx,y,6.137,.523,h,.031,pick([tint,'4a6164','414f54']),METAL)
                if h>1:p.box(xx,y-.42,6.116,.522,.452,.009,'6f7e76',METAL)
        p.box(x,1.258,6.098,2.438,.105,.41,ash,WALL)
        if j in (1,4,6):
            p.box(x,1.373,6.02,2.429,2.722,.179,bottle,METAL)
            for s in [-1,1]:
                p.box(x+s*.529,1.833,5.915,.924,1.381,.034,tint)
                p.rod((x+s*.125,.887,5.858),(x+s*.125,1.288,5.858),.028,chrome)
                for k in range(5):
                    p.box(x+s*.517,.281+.126*k,5.921,.878,.055,.057,iron,WOOD)
    for x in [-7.824,-1.673,4.26,8.18]:
        for z in [-.933,5.351]:
            p.box(x,2.119,z,.417,4.211,.468,'a8a794',WALL)
            p.box(x,.706,z,.431,1.463,.48,green,WALL)
            p.box(x,.131,z,.462,.268,.536,'3c5857',WALL)
            p.box(x,1.44,z,.451,.049,.494,cream,WALL)
            for j in range(6):
                p.box(x,.261+.173*j,z,.438,.008,.491,'69887d',WALL)
            if z<0:
                p.box(x,2.298,z+.238,.294,.648,.05,bottle)
                p.box(x,2.311,z+.268,.254,.594,.02,cream)
                p.box(x,1.762,z+.242,.257,.262,.023,milk,PAPER,(.0,.0,u(-.156,.094)))
        p.box(x,4.076,2.001,.477,.447,8.84,ash,WALL)
        p.rod((x-.222,2.977,-.69),(x-.223,4.13,-1.696),.086,green)
    p.box(.0,4.317,2.082,23.,.237,9.781,'acaa97',WALL)
    for k in range(15):
        x=-10.667+1.504*k
        p.box(x,4.124,2.242,.083,.142,9.193,steel,METAL)
    for z in (4.89,.773,-1.337):
        p.box(.0,3.921,z,19.918,.066,.093,steel,METAL)
        for x in [-5.712,.713,5.866]:
            p.box(x,3.84,z,1.66,.148,.317,'aca994',PAINT)
            for i in [-1,1]:p.rod((x-.741,3.754,z+i*.073),(x+.719,3.754,z+i*.073),.037,'e7e0b6',LAMP,9)
    for x in [-.668,1.574]:p.rod((x,3.96,-.943),(x,3.551,-.943),.019,steel)
    p.slab(.455,3.219,-.934,2.91,.125,.654,'394e4a',METAL,.067,.009,(pi/2,0,0))
    p.box(.455,3.225,-.865,2.818,.581,.021,bottle)
    p.box(-.329,3.221,-.852,.017,.467,.015,milk)
    # Left-luggage stand and queue rail.
    x=.683
    p.box(x,.757,.0,2.373,.102,1.255,'896843',WOOD)
    p.slab(x,.811,.0,2.314,.014,1.192,'686f57',FABRIC,.024,.002)
    p.slab(x,.611,.647,1.022,.046,.211,green,PAINT,.021,.004,(pi/2,0,0))
    for s in [-1,1]:
        for t in [-1,1]:
            p.box(x+1.073*s,.388,.457*t,.087,.816,.103,iron,METAL)
            p.box(x+1.073*s,.028,.457*t,.148,.044,.152,soot)
        p.box(x,.243,.465*s,2.204,.056,.069,iron,METAL)
    for x in [-9.5,8.2]:
        for j in range(21):
            z=-2.43+j*.416
            p.rod((x,.03,z),(x,1.243,z),.025,green)
        for y in [.18,1.229]:p.rod((x,y,-2.453),(x,y,6.16),.052,iron)
    for a,b in [(-9.48,1.676),(4.312,8.2)]:
        for y in [.176,.912]:p.rod((a,y,-2.439),(b,y,-2.439),.032,iron)
        for j in range(round((b-a)/.331)+1):
            x=a+j*.331
            p.rod((x,.0,-2.439),(x,.922,-2.439),.017,green)
        for x in [a,b]:p.rod((x,.0,-2.439),(x,1.069,-2.439),.052,iron)
    for x in [-6.422,1.028]:
        for j in range(4):
            xx=x+j*.63
            c=['57756c','886244','506466','8e613b'][j]
            p.slab(xx,.466,5.528,.594,.061,.528,c,WOOD,.042,.012)
            p.slab(xx,.826,5.773,.591,.065,.611,c,WOOD,.052,.011,(1.415,0,0))
            p.rod((xx,.039,5.467),(xx,.469,5.467),.052,steel)
            p.box(xx,.062,5.523,.403,.067,.378,soot)
        p.rod((x-.144,.364,5.481),(x+2.047,.364,5.481),.051,steel)
    thermos(p,-6.122,.012,5.04,'904436')
    plant(p,3.981,.0,4.692,.239)
    plant(p,-7.73,.0,4.689,.32)
    plant(p,-7.81,.0,1.863,.211)
    plant(p,7.783,.0,-.528,.279)
    p.start()

def street():
    p=Part('JulySkyline')
    for i in range(20):
        x=-35.2+i*3.74
        h=u(3.78,11.)
        z=u(-24.,-17.)
        p.box(x,h*.5,z,3.74,h,4.934,pick(['9c9b87','908a75','909084','938a79']),WALL)
        p.box(x,h,z,3.918,.216,5.311,'686e68',WALL)
        p.box(x+.2,h+.517,z,.117,1.36,.129,steel,METAL)
        for j in range(int(h/2.42)):
            for k in [0,1]:
                xx=x-.822+1.607*k
                y=1.286+2.283*j
                p.box(xx,y,z+2.51,1.16,1.467,.102,pick([tint,iron,'a7926e',steel]),METAL)
                p.box(xx,y+.126,z+2.583,1.16,.063,.033,ash,METAL)
                p.box(xx,y,z+2.591,.062,1.443,.035,ash,METAL)
    for x in [-19.2,-6.51,6.189,19.453]:
        p.rod((x,-.13,-12.53),(x,6.826,-12.41),.164,'81887e',WALL,12,.082)
        p.box(x,6.532,-12.41,1.55,.112,.121,steel,METAL)
        for k in [-.57,0.,.57]:
            p.rod((x+k,6.59,-12.41),(x+k,6.79,-12.41),.052,milk)
            wire(p,(x+k,6.75,-12.41),(x+k+12.695,6.75,-12.41),1.16+k*.084,.015)
    for s in [-1.,1.]:
        p.box(s*12.118,1.522,1.968,5.311,3.212,8.921,'7b7865',WALL)
        p.box(s*12.118,3.244,1.86,5.79,.24,9.431,brick,WOOD)
    p.box(.0,.756,-13.028,75.,1.756,.289,'947f69',WALL)
    p.box(.0,1.642,-13.028,75.,.144,.363,'615950',WALL)
    for x in range(-20,21,3):
        p.box(x,.794,-12.907,.277,1.919,.37,'956548',WALL)
    for i in range(9):locust(p,(-22.93+i*6.197,-.111,-11.714+u(-.3,.5)),77+i)
    for j in range(4):road_bike(p,(-8.133+j*.724,-.17,-9.623+u(-.25,.1)),u(-.657,-.22))
    for j in range(11):
        x=-52.8+10.24*j
        oval(p,(x,-1.,-33.),(u(9.,16.),u(7.6,16.),u(4.,7.9)),pick(['6b7771','5a706b','657474']),ROAD,n=10,h=6)
    p.finish()

if __name__=='__main__':
    clear()
    bus()
    p=Part('LuggageHall')
    gate(p)
    booth(p)
    cart(p)
    p.finish()
    street()
    output('CountyCoach07',(.249,1.491,5.177),(.6,1.545,-2.49))
