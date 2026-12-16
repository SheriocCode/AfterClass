"""A night the two students make up together. Everything shares the
NorthLane06 courtyard. Script pivots are in scripts/world/july_lamp.gd.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from winter_room import ring,glaze
from august_house import step_stool

r=Random(2001072902)
u,one=r.uniform,r.choice
willow=['c8a563','b79854','b18d4b','a08a52']
reed=['b0986e','baa577','998652','c9ae76']
blue='414d54'
wire='323735'
copper='8b613b'
green='466954'
red='9f3f2e'
cream='e2d0a1'
soot='443c33'
T=(-6.471,.678,-4.786)

def folded():
    # This chair is visible before and after the imaginary night.
    p=Part("DeckChair").start((-3.067,0,-3.595),-1.443)
    for side in [-1,1]:
        x=.292*side
        p.pipe([(x,.044,-.402),(x,.054,-.488),(x,1.139,-.488),(x,1.138,-.42)],.017,'537a70',METAL)
        for a,b in [((x,1.184,-.451),(x,.029,.031)),((x,.029,-.52),(x,.667,.176)),((x,.67,-.396),(x,.669,.163)),((x,.468,-.379),(x,.454,.263)),((x,.047,.213),(x,.456,.248))]:
            p.rod(a,b,.023,'597d70',METAL)
        for z in [-.52,.031,.232]:p.rod((x,.0,z),(x,.062,z),.032,soot,PAINT)
        p.slab(x,.697,-.117,.079,.037,.631,copper,WOOD,.036,.006)
        for y,z in [(.684,-.14),(.451,.236),(.194,-.011)]:p.rod((x,y,z),(x+side*.042,y,z),.014,"ad8939")
    for i in range(19):
        x=-.26+i*.029
        tone=["9a7235","c99957","9c6437","a0402f","d0af7c","ceae7b","cdae81","446355","d1b768","c59346"][i%10]
        p.box(x,.789,-.288,.032,.795,.027,tone,FABRIC,(.441,0,0))
        p.box(x,.466,-.033,.032,.026,.576,tone,FABRIC)
    p.slab(0,.996,-.329,.478,.175,.079,"b2ae97",FABRIC,.03,.012,(.441,0,0))
    for z in [-.465,.262]:p.rod((-.284,.476,z),(.284,.476,z),.021,"62583c")
    # The newspaper has been folded around an old deck.
    p.slab(-.013,.494,.153,.232,.018,.147,"d1c49a",PAPER,.012,.004,-.157)
    for i in range(11):p.box(-.085+i*.014,.5038,.137,.003,.001,.078,'645c54',PAPER,-.149)
    p.slab(-.039,.522,.134,.081,.038,.118,"ebe1c8",PAPER,.008,.001,-.329)
    p.slab(-.039,.542,.134,.073,.002,.109,"9e4331",PAPER,.006,0,-.329)
    p.box(-.039,.545,.134,.008,.002,.127,'996b41',FABRIC,-.328)
    # Thin round fan tied at the handle.
    p.rod((.102,.483,.038),(.089,.662,.351),.012,'966032',WOOD,8)
    oval(p,(.081,.716,.42),(.146,.018,.165),'c7a464',FABRIC,rot=(-.512,.041,-.062),n=22,h=6)
    for j in range(14):
        a=(j-6.5)*.197
        pt=(.081+sin(a)*.142,.737+cos(a)*.084,.41+cos(a)*.131)
        p.rod((.091,.65,.292),pt,.0017,one(willow),WOOD,5)
    p.finish()

def cloth():
    p=Part("SummerTable").start(T)
    p.slab(0,-.029,0,1.386,.058,1.061,'865836',WOOD,.036,.006)
    for j in [-1,1]:
        p.box(.0,-.114,j*.421,1.143,.122,.045,'67442a',WOOD)
        p.box(.598*j,-.114,.0,.054,.119,.765,'794728',WOOD)
        for k in [-1,1]:
            p.rod((.616*j,.011-T[1],.386*k),(.578*j,-.039,.422*k),.042,'764626',WOOD,8,.052)
    p.start()
    step_stool(p,T[0],T[2]-.893)
    p.start(T)
    # Washed gingham. Paper wraps around the chipped corner.
    p.slab(-.015,.003,.017,1.271,.005,.937,'5b706d',FABRIC,.016,.001)
    for x in [-.608,.564]:p.box(x,.0059,0,.012,.0009,.916,'9f9b72',FABRIC)
    for z in [-.401,.422]:p.box(-.005,.0061,z,1.199,.001,.014,'a5a074',FABRIC)
    for j in range(19):p.box(0,.0064,-.382+j*.041,1.181,.001,.0012,'768375',FABRIC)
    for j in range(28):p.box(-.579+j*.041,.0065,0,.00124,.001,.801,'738079',FABRIC)
    # A few plates of soybeans and a saucer of sunflower husks.
    for j,(x,z) in enumerate([(-.482,-.249),(.47,.264)]):
        glaze(p,x,.007,z,[(0,.061),(.019,.088),(.041,.11),(.05,.11),(.054,.107),(.039,.099),(.016,.071)],'bcb998',PAINT,16)
        ring(p,x,.059,z,.108,'344c5c',.003,PAINT)
        for i in range(51):
            a=2.4*i
            radius=.084*(i/51.)**.5
            b=V((x+cos(a)*radius,u(.042,.054)+.018*(1-radius*9.2),z+sin(a)*radius))
            if not j:oval(p,b,(.009,.007,.008),one(["794a2f","7d4b23","ac6b2c","b0874a"]),n=6,h=4,rough=.116)
            else:
                oval(p,b,(.005,.003,.014),one(["4c4131","574a38","a98d69","493827"]),n=7,h=4,rot=(.147,a,.42))
                p.rod(b+V((-.012*sin(a),.002,-.012*cos(a))),b+V((.011*sin(a),.002,.011*cos(a))),.0011,"c2b08a",PAINT,5)
    for i in range(14):
        x=one([-1.,1.])*u(.413,.553)
        z=u(-.369,.361)
        if x*z>.055:continue
        oval(p,(x,.011,z),(.0054,.0041,.0149),one(["605342","b39973","4f493e"]),n=6,h=4,rot=u(-pi,pi))
    # A palm at the side of the table leaves a wet circular print.
    ring(p,-.427,.0067,.236,.068,"435c57",.003,PAINT)
    p.finish()

def line_of_lamps():
    p=Part("LampRope")
    # Two slack spans catch the moving moon in the gap over the kitchen.
    for x in [-19.726,1.855]:
        p.rod((x,0,-13.894),(x,8.223,-13.894),.118,"75685b",WOOD,10,.081)
        p.box(x,7.975,-13.894,.117,.112,1.122,"645850",WOOD)
        for s in [-1,1]:
            p.rod((x,7.89,-13.894+s*.384),(x,8.163,-13.894+s*.384),.043,cream,PAINT)
    for s in [-1,1]:
        cable=[]
        for j in range(41):
            a=j/40
            cable.append((-19.726+21.581*a,8.129-(1.01+.043*s)*4*a*(1-a),-13.894+s*.384))
        p.pipe(cable,.015,wire,METAL,6)
    for x in [-8.904,-6.46,-5.667]:
        p.rod((x,2.762,-9.499),(x,3.154,-9.499),.011,wire)
    p.pipe([(-5.84,3.02,-9.718),(-6.096,2.859,-7.253),(-6.448,2.793,-4.756),(-6.798,2.937,-2.528),(-7.349,2.292,-.545)],.0095,wire,METAL,6)
    p.rod((-6.448,2.798,-4.756),(-6.448,2.329,-4.752),.009,wire,METAL)
    p.pipe([(-6.458,2.611,-4.752),(-6.537,2.492,-4.733),(-6.442,2.338,-4.749)],.007,wire)
    p.pipe([(-6.397,2.899,-4.798),(-4.469,2.456,-4.433),(-2.854,2.138,-5.041),(-2.731,1.623,-4.657)],.009,"4c4a39")
    # Metal shade and a long porcelain pull.
    glaze(p,-6.448,2.32,-4.752,[(0.,.043),(.019,.067),(.051,.033),(.165,.018)],wire,METAL)
    glaze(p,-6.448,2.242,-4.752,[(0,.19),(.016,.186),(.103,.053)],'2d625b',METAL)
    p.pipe([(-6.319,2.254,-4.753),(-6.219,2.19,-4.676),(-6.11,1.813,-4.601)],.0037,cream,FABRIC)
    oval(p,(-6.11,1.799,-4.601),(.023,.061,.023),'e7d8b9',PAINT,n=9,h=6)
    p.finish()
    p=Part("Porcelain")
    oval(p,(-6.448,2.185,-4.752),(.073,.086,.073),"f0c472",LAMP,n=12,h=8)
    p.finish()
    p=Part("ReedScreen").start((-6.281,.0,-.516))
    p.box(0,1.019,.0,1.816,2.069,.033,"957546",FABRIC)
    for i in range(145):p.box(-.9+i*.0125,1.,-.021,.0117,2.+.028*sin(19.*i),.014,one(reed),WOOD)
    for i in range(8):p.box(0,.155+.237*i,-.027,1.828,.018,.012,"554738",FABRIC)
    for y in [.016,1.996]:p.rod((-.95,y,-.034),(.95,y,-.034),.029,"755636",WOOD)
    p.finish()

def stars_and_moon():
    p=Part("WickerBed").start((-7.925,0,-1.986),0)
    # Low woven cot with a washed cotton pillow and a towel at its foot.
    for s in [-1,1]:
        p.rod((-1.,.413,s*.381),(1.,.413,s*.381),.024,green)
        p.rod((s*.979,.413,-.384),(s*.979,.413,.384),.022,green)
        for j in [-1,1]:
            p.rod((s*.641,.042,.352*j),(s*.88,.408,.362*j),.022,'648574')
            p.rod((s*.713,.413,.354*j),(s*.95,.035,.346*j),.022,green)
    p.slab(.0,.414,.0,1.943,.023,.732,'a7814b',WOOD,.018,.004)
    for i in range(89):
        x=-.94+i*.0213
        p.box(x,.432,0,.02,.015,.704,one(reed),WOOD)
    for j in range(7):p.box(.0,.436,(j-3)*.102,1.935,.014,.009,one(['846c44','9b7753']),FABRIC)
    p.slab(-.648,.499,.0,.363,.148,.64,'64827f',FABRIC,.062,.041,-.069)
    for x in [-.642,-.604]:p.box(x,.575,.0,.014,.003,.593,'a0b5a5',FABRIC,-.063)
    p.slab(.628,.491,-.061,.636,.124,.503,'8f5048',FABRIC,.063,.027,.192)
    p.slab(.664,.58,-.055,.564,.081,.487,'975347',FABRIC,.054,.029,.151)
    for k in range(14):
        a=u(-.202,.148)
        b=u(-.184,.192)
        for j in range(5):oval(p,(.67+a+.013*cos(j*1.26),.622,-.055+b+.013*sin(j*1.26)),(.009,.002,.009),'dbab74',FABRIC,n=5,h=3)
    p.finish()
    p=Part('WindowMoon')
    # A battery radio on the heater sill. Its dial is an arc of gold foil.
    p.start((-6.437,1.072,-9.378),-.218)
    p.slab(.0,.166,.0,.538,.322,.143,"564637",WOOD,.025,.005)
    p.slab(.0,.18,.075,.507,.254,.025,"2e3634",METAL,.011,.003)
    for j in range(14):p.box(-.121,.08+j*.014,.094,.209,.006,.012,"7d7463",METAL)
    for j in range(19):p.box(-.224+j*.011,.181,.094,.002,.21,.008,"827361",METAL)
    p.box(.126,.239,.096,.19,.065,.014,'b88e46')
    for j in range(17):p.box(.046+j*.0098,.25,.106,.001,.027 if j%4==0 else .013,.004,'513d2d')
    for x in [.074,.173]:
        p.rod((x,.129,.088),(x,.129,.126),.041,cream,METAL,14)
        p.rod((x,.129,.126),(x,.129,.132),.036,soot,PAINT,14)
    p.pipe([(-.191,.306,.0),(-.187,.394,.0),(.168,.394,.0),(.168,.306,.0)],.011,wire)
    p.rod((-.234,.301,.0),(-.392,.936,.0),.006,'a39981')
    p.finish()
    p=Part('ByTheDoor')
    # Hurricane lamp and a white enamel pail; old work gloves drape the rim.
    p.start((-4.428,.0,-7.981),.373)
    glaze(p,.0,.0,.0,[(0,.138),(.06,.162),(.283,.191),(.29,.198),(.309,.191),(.283,.178),(.033,.132)],'63827b',METAL)
    ring(p,.0,.309,.0,.191,'d3b786',.012)
    p.rod((.0,.227,.0),(.0,.235,.0),.174,'435d63',METAL,18)
    p.pipe([(.185*cos(j*pi/19.),.262+.232*sin(j*pi/19.),.044*sin(j*pi/19.)) for j in range(20)],.007,'84684c')
    for j in range(2):
        x=-.084+.15*j
        z=.17
        p.slab(x,.286,z,.131,.083,.142,"b6aa8a",FABRIC,.027,.007,(1.419,.09,-.04))
        for i in range(4):p.rod((x+(i-1.5)*.026,.27,z+.019),(x+(i-1.5)*.026,.184+abs(i-1)*.012,z+.032),.014,'aea68d',FABRIC,6)
    p.finish()

def card(k,extra=False):
    # Card faces use tiny geometric marks. Nothing is printed to a screen plane.
    red_ink='983026'
    dark_ink='24292b'
    tone=dark_ink if extra else red_ink
    p=Part("Card%s%s"%(k,"B" if extra else "A"))
    p.slab(0,0,0,.097,.00256,.143,'ece1bf',PAPER,.007,.0002)
    p.slab(0,-.00149,0,.088,.00048,.134,'8e332f',PAPER,.005,.0)
    for s in [-1,1]:
        p.box(s*.039,-.00185,0,.0014,.00025,.121,'cf9272',PAPER)
        p.box(0,-.00185,s*.061,.077,.00025,.0014,'cf9272',PAPER)
    # Slightly irregular two-colour block-printed back. Every back is identical.
    for j in range(-3,4):
        for i in range(-2,3):
            x=i*.0155
            z=j*.016
            p.box(x,-.001812,z,.0076,.0004,.00764,"c37b5b",PAPER,.778)
    p.box(0,-.002,0,.027,.00025,.027,"bc7450",PAPER,.781)
    p.box(0,-.0022,0,.019,.00031,.019,"91362b",PAPER,.79)
    # Hand-drawn card ranks, with a lantern in place of a joker.
    def stroke(v,ink,thick=.00104):
        p.pipe([(x,.00192,z) for x,z in v],thick,ink,PAPER,5)
    def mark(x,z,s):
        if not k:
            for y in [-.83,.86]:
                p.box(x,.0021,z+y*s,s*1.44,.0005,.231*s,"9c4028",PAPER)
            oval(p,(x,.0023,z),(s,.00086,.873*s),"ae472a",PAPER,n=16,h=4)
            for a in [0.,.51,-.51]:stroke([(x+s*a*.67,z-.801*s),(x+s*a,z),(x+s*a*.67,z+.819*s)],'e2ae4f',s*.042)
            stroke([(x-.25*s,z+1.09*s),(x-.25*s,z+1.369*s)],"aa3b23",s*.081)
            stroke([(x+.25*s,z+1.09*s),(x+.25*s,z+1.436*s)],"aa3b23",s*.081)
            return
        if extra:
            p.box(x,.002,z+.44*s,.372*s,.0007,1.147*s,tone,PAPER)
            for a in [(-.586,.053),(.586,.053),(0,-.54)]:
                oval(p,(x+a[0]*s,.002,z+a[1]*s),(.544*s,.000914,.558*s),tone,PAPER,n=10,h=4)
        else:
            for t in [-1,1]:
                oval(p,(x+t*.416*s,.002,z-.431*s),(.603*s,.00091,.568*s),tone,PAPER,n=10,h=4)
            p.add([(x-s,.002,-.36*s+z),(x+s,.002,-.36*s+z),(x,.002,1.13*s+z)],[(0,2,1)],tone,PAPER)
    digits=[None,[(-.89,.98),(-.141,-1.),(.179,-1.),(.91,1.),(.641,.355),(-.634,.342)],
        [(-.8,-.592),(-.428,-.96),(.314,-1.),(.747,-.68),(.611,-.159),(-.862,.964),(.714,.969)],
        [(-.823,-.79),(-.206,-1.),(.513,-.808),(.662,-.435),(.281,-.061),(-.189,.0),(.488,.101),(.716,.519),(.432,.898),(-.264,1.),(-.825,.771)],
        [(.369,1.),(.369,-1.),(-.931,.43),(.841,.43)],
        [(.694,-.933),(-.566,-.939),(-.629,-.149),(.21,-.239),(.773,.173),(.774,.611),(.341,.958),(-.513,.874),(-.808,.679)]]
    for sign_ in [-1,1]:
        p.start((.036*sign_,.0,.056*sign_),0 if sign_==-1 else pi)
        if k:
            stroke([(x*.0061,y*.0082) for x,y in digits[k]],tone,.00132)
            mark(.0,.019,.0051)
        else:mark(0,0,.0069)
    p.start()
    positions=[[(.0,.0)],[(.0,.0)],[(0.,-.026),(0.,.026)],
        [(0.,-.034),(0.,0.),(0.,.034)],[(-.018,-.031),(.018,-.031),(-.018,.031),(.018,.031)],
        [(-.018,-.031),(.018,-.031),(-.018,.031),(.018,.031),(0.,0.)]]
    for x,z in positions[k]:mark(x,z,.026 if not k else (.022 if k==1 else .011))
    p.finish((T[0]+(k-2.5)*.118,T[1]+.012,T[2]+(.16 if extra else -.16)))

if __name__=="__main__":
    clear()
    folded()
    cloth()
    line_of_lamps()
    stars_and_moon()
    for k in range(6):
        card(k)
        if k:card(k,True)
    output("CoolNight08",(-3.91,1.454,-2.388),(-6.768,.752,-5.292))
