"""The threshold at No.12, high summer. Same TV, kang and paste table
as on New Year's Eve. The reference point is the screen door looking north,
coordinates relative to the top of the stone step. Metres, Y up.
"""
from pathlib import Path
import sys
from math import sqrt
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from north_window import lathe, brass_ring, plant, cup, thermos, wire
from seeds import oval, blade
from town_strip import flake, pumpkin
import winter_room as january
g=Random(20010726)
u=g.uniform
pick=g.choice
umber="755138"
pine="90674b"
ash="3e3932"
coal="292c29"
blue="324451"
clay="815338"
cream="e0d3ad"
pale="c8ba9e"
straw="b48e59"
brass="b69052"
pearl="e1daba"
sea="65827a"
iron="59594d"
husk="68533e"
reed="ac905b"
rose="9f4537"
green="375b4b"
def ring(p,x,y,z,r,c=ash,t=.006,n=22,tag=METAL):
    brass_ring(p,(x,y,z),r,t,c,tag,n)

def bowl(p,x,y,z,r,color=cream,rim=blue):
    lathe(p,x,y,z,[(0,.44*r),(.081*r,.445*r),(.128*r,.563*r),(.34*r,.824*r),(.79*r,r),
                  (.814*r,.932*r),(.361*r,.741*r),(.192*r,.413*r),(.163*r,.0001)],color,PAINT,24)
    ring(p,x,y+.795*r,z,r,rim,.037*r,24,PAINT)
    ring(p,x,y+.116*r,z,r*.482,rim,.027*r,21,PAINT)

def barrel(p,x,y,z,r,c):
    lathe(p,x,y,z,[(0,r*.62),(r*.079,r*.738),(r*.86,r),(r*1.21,r*.933),
                  (r*1.56,r*.784),(r*1.636,r*.821),(r*1.651,r*.73),(r*1.51,r*.711),
                  (r*1.04,r*.86),(r*.17,r*.612),(r*.11,0)],c,PAINT,31)
    for k in range(3):
        ring(p,x,y+(1.46+.08*k)*r,z,(.84-.03*k)*r,"6b4d36",r*.032)
    for side in [-1,1]:
        a=r*side
        p.pipe([(x+.936*a,y+r*.94,z),(x+1.174*a,y+r*.94,z),(x+1.174*a,y+r*1.244,z),(x+.918*a,y+r*1.244,z)],r*.057,husk,PAINT,8)

def main_room():
    # At the door the cement is two handbreadths above the courtyard.
    p=Part("JulyPlaster")
    p.box(.55,-.112,-2.414,11.51,.194,4.939,ash,ROAD)
    for j in range(10):
        for i in range(23):
            p.box(-4.82+i*.493,-.012,-.243-j*.49,.49,.024,.487,pick(["95806a","9c8c77","907e6c","9d8d78","a08f79"]),ROAD)
    p.box(.552,2.873,-2.495,11.566,.148,5.195,"c8bcaa",WALL)
    for j in range(8):
        p.box(-4.487+j*1.455,2.738,-2.361,.131,.151,4.811,umber,WOOD)
    # Lime at shoulder height, lower oil paint going green in patches.
    for x,z,a,w in [(.566,-4.786,0,11.316),(-5.014,-2.381,pi/2,4.76),(6.138,-2.381,-pi/2,4.76)]:
        p.start((x,0,z),a)
        p.box(0,1.401,0,w,2.803,.064,"c8bca4",WALL)
        p.box(0,.436,.043,w,.881,.031,"758676",WALL)
        p.box(0,.858,.063,w,.038,.029,"385447",WOOD)
        p.box(0,.063,.064,w,.129,.059,"574f3e",WOOD)
        flake(p,0,1.847,.033,w,1.852,24,["beac92","b8aa92","cdbb9f"])
        flake(p,0,.395,.061,w,.644,24,["7d866d","7b7d6c","697565"])
    p.start()
    for a,b in [(-5.01,-.7),(.7,6.163)]:
        p.box((a+b)*.5,.354,-.043,b-a,.699,.061,"748270",WALL)
        p.box((a+b)*.5,.699,-.062,b-a,.046,.064,"547063",WOOD)
        p.box((a+b)*.5,.071,-.087,b-a,.136,.044,"57503d",WOOD)
    # Narrow partition with the screen on the other side of the doorway.
    for z,d in [(-3.811,1.911),(-.681,1.341)]:
        p.box(-1.078,1.397,z,.121,2.817,d,"b7a88b",WALL)
        p.box(-1.078,.457,z,.179,.886,d,"6f816c",WALL)
        p.box(-1.078,.062,z,.188,.129,d,ash,WOOD)
    p.box(-1.078,2.532,-2.1,.201,.651,1.549,"9b886b",WOOD)
    for z in [-2.861,-1.358]:p.box(-1.078,1.115,z,.206,2.282,.116,umber,WOOD)
    # Pencil marks on the door jamb. Sleeves brush the painted wood.
    for j,y in enumerate([.382,.911,.992,1.139,1.243,1.419,1.566]):
        p.box(-.705,y,.339,.08,.0067,.01,coal if j%2 else cream,PAPER,(0,0,u(-.051,.083)))
    # Split string shade, with beads knotted in pairs.
    p.rod((-.709,2.302,.066),(.704,2.302,.066),.024,pine,WOOD,9)
    p.finish()
    for j in range(12):
        strand=Part("String%02d"%j)
        x=-.599+.109*j
        h=1.971-.097*sin(j*.891)
        for b in range(2):
            c=pick(["779379","427158","b99e58","ad6650"])
            strand.rod((b*.048,.0,.0),(b*.048,-h,.0),.0029,husk,FABRIC,4)
            for k in range(27):
                a=-.035-h*k/27
                cc=c if k%9 not in [1,2] else cream
                strand.rod((b*.048,a,.0),(b*.048,a-.058,.0),.0056,cc,PAINT,6,.0064)
            oval(strand,(b*.048,-h,.0),(.011,.022,.011),rose,PAINT,n=6,h=4)
        strand.finish((x,2.284,.048+u(-.016,.016)))
    p=Part("Fluorescent")
    for i in [-1,1]:
        p.rod((1.83+.391*i,2.711,-2.554),(1.83+.391*i,2.486,-2.554),.0043,coal,METAL)
    p.box(1.83,2.486,-2.554,1.294,.072,.118,"8a8670",METAL)
    p.rod((1.229,2.431,-2.554),(2.431,2.431,-2.554),.0245,"dad5b6",PAINT,12)
    for x in [1.207,2.444]:p.box(x,2.438,-2.554,.048,.069,.083,"66685c",PAINT)
    # Wire trailing to a white pull switch.
    p.pipe([(.776,2.63,-.209),(.776,2.639,-2.554),(1.819,2.631,-2.561),(1.819,2.484,-2.559)],.009,ash,METAL,6)
    p.rod((.778,2.194,-.091),(.778,1.41,-.106),.0037,cream,FABRIC,5)
    p.rod((.777,1.438,-.106),(.777,1.356,-.106),.01,rose,PAINT,7,.015)
    p.finish()

def from_january():
    january.bed()
    january.tv(calendar=False)
    # The east jamb is winter local +2.11 X, looking the other way.
    # Use one definition of each piece of furniture. Season-specific
    # cushions, papers and gestures live in this file.
    for name in ["Kang","WinterCabinet"]:
        obj=bpy.data.objects[name]
        obj.rotation_euler.z=pi
        obj.location=(2.112,2.412,0.)
        obj.name="Summer"+name

def paper(p,x,y,z,w,d,color,rot=0):
    p.slab(x,y,z,w,.003,d,color,PAPER,.007,.0003,rot,1)
    for j in range(4):
        for i in range(8):
            dx=(j-1.5)*w*.223
            dz=(i-2.81)*d*.082
            p.box(x+cos(rot)*dx+sin(rot)*dz,y+.002,-sin(rot)*dx+cos(rot)*dz+z,w*u(.12,.194),.002,d*.018,"6f6850",PAPER,rot)
    p.box(x-sin(rot)*d*.353,y+.002,z-cos(rot)*d*.353,.812*w,.002,.081*d,"554b38",PAPER,rot)

def table():
    p=Part("SunlitTable")
    p.start((2.616,0,-2.461))
    for s in [-1,1]:
        for j in [-1,1]:
            p.box(.699*j,.384,.397*s,.074,.762,.073,pine,WOOD,(j*.014,0,.043*j))
            p.box(j*.666,.156,s*.013,.047,.056,.837,umber,WOOD)
        p.box(0,.673,.386*s,1.376,.112,.059,umber,WOOD)
        p.slab(0,.651,s*.45,.874,.136,.066,'916244',WOOD,.006,.005)
        p.rod((0,.66,.478*s),(0,.66,.51*s),.016,'ab8254',METAL)
    p.slab(0,.771,0,1.647,.047,.982,"986442",WOOD,.036,.009)
    for i in range(22):
        p.box(u(-.571,.561),.795,u(-.447,.447),u(.02,.17),.0014,.002,"755238",WOOD,u(-.411,.44))
    paper(p,.137,.797,.023,.754,.502,"c7b693",.109)
    for k in range(74):
        x=u(-.176,.361)
        z=u(-.153,.143)
        a=u(-pi,pi)
        oval(p,(x,.806+u(0,.005),z),(.0069,.0034,.0159),pick(["d3be9a","e4ce93","dbc29c","e2ceab"]),PAPER,a,n=6,h=3)
        if k%8==0:
            p.pipe([(x,.807,z),(x+.015,.809,z+.023),(x+.063,.812,z+.019)],.0032,"bd742b",FABRIC,4)
    bowl(p,-.487,.796,-.255,.126,"e4d4b1",blue)
    for i in range(14):
        oval(p,(-.487+u(-.083,.083),.853+u(0,.019),-.255+u(-.058,.058)),(.007,.004,.016),cream,PAPER,u(-2,2),n=6,h=3)
    cup(p,-.577,.795,.206)
    for k in range(3):
        oval(p,(.664,.854,.27-k*.161),(.08,.071,.079),pick(["b75338","b59d63","af6841"]),FOLIAGE,n=9,h=5,rough=.062)
        for j in range(5):blade(p,(.66,.916,.27-k*.161),1.248*j,.003,.055,.026,-.019,green)
    p.start()
    for h in [0.,.084,.175,.247]:
        p.slab(1.074,.106+h,-4.215,.432,.082,.353,pick(["995f47","b1946a","c79969","684b38"]),PAPER,.019,.007)
    p.finish()

def stove():
    # Three loose rings, chimney elbow, trivet and a half toasted bun.
    p=Part("WarmRings")
    p.start((4.492,0,-1.018))
    p.slab(.0,.083,.0,1.287,.165,1.167,"6f5d48",WALL,.043,.009)
    for j in range(6):
        for i in range(6):
            p.box(-.478+.192*i,.206+.092*j,-.541,.186,.086,.105,pick(["995c44","83513e","915c44","945d45"]),WALL)
    p.box(0,.414,0,1.138,.597,1.048,"6c5640",WALL)
    p.box(.0,.429,-.602,.443,.497,.034,"39332e",METAL)
    p.box(.0,.42,-.631,.364,.38,.041,"58473a",METAL)
    p.box(.0,.322,-.654,.227,.096,.017,"2d2020",METAL)
    for k in range(6):p.box(.1-.039*k,.317,-.667,.014,.065,.014,"dc622b" if k%3 else "b55d36",LAMP)
    p.rod((.133,.553,-.691),(.271,.553,-.694),.015,husk,METAL)
    p.slab(0,.759,0,1.339,.103,1.219,"49473c",METAL,.091,.022)
    p.slab(0,.816,0,1.289,.021,1.189,"3f3e37",METAL,.089,.006)
    for k in range(3):
        rad=.261+.069*k
        lathe(p,0,.828,0,[(0,rad-.066),(.016,rad-.065),(.021,rad-.058),(.021,rad),(.0,rad)],pick(["33322b","554d42","494639"]),METAL,40)
    p.pipe([(.454,.789,.363),(.454,2.137,.363),(.461,2.231,.363),(.512,2.298,.363),(.612,2.328,.363),(1.66,2.331,.363)],.081,iron,METAL,15)
    for y in [.918,1.576,2.066]:ring(p,.454,y,.363,.083,husk,.014)
    p.rod((.841,2.331,.363),(.879,2.331,.363),.092,husk,METAL,15)
    # Enamel steamer. Everything up to the lid can be seen from above.
    lathe(p,0,.839,0,[(0,.149),(.018,.196),(.035,.243),(.105,.25),(.143,.263),(.147,.264),(.151,.242),(.071,.231),(.062,.0)],"59564b",METAL,43)
    for i in [-1,1]:
        p.pipe([(i*.236,.932,.074),(i*.327,.943,.077),(i*.331,.956,.05),(i*.331,.956,-.053),(i*.327,.943,-.076),(i*.236,.932,-.068)],.012,ash,METAL,8)
    ring(p,0,.98,0,.251,"989076",.01,44)
    for j in range(-8,9):
        gap=sqrt(.231**2-(j*.026)**2)
        p.box(j*.026,.932,0,.019,.011,2.*gap,"93744c" if j%3 else "856c4c",WOOD)
    p.rod((0,.903,0),(0,.921,0),.227,"687373",PAINT,34)
    # Inside lower diameter supports either the batter or the finished, raised surface.
    lathe(p,0,.941,0,[(0,.081),(.015,.085),(.016,.115),(.041,.132),(.114,.147),(.118,.133),(.032,.121),(.018,.003)],cream,PAINT,47)
    ring(p,0,1.057,0,.144,blue,.004,48,PAINT)
    ring(p,0,1.039,0,.144,blue,.0025,48,PAINT)
    ring(p,0,1.039,0,.133,"5d7792",.0017,43,PAINT)
    ring(p,0,.961,0,.116,blue,.004,36,PAINT)
    for j in range(14):
        a=j*tau/14
        for d in [-1,1]:
            oval(p,(cos(a+.031*d)*.14,1.019,sin(a+.031*d)*.14),(.007,.011,.007),"365978",PAINT,n=6,h=4)
    p.rod((.469,.834,-.211),(.461,.981,-.211),.056,"9d4f38",METAL,19)
    for y in [.84,.97]:ring(p,.469,y,-.211,.056,"a99b78")
    p.rod((.471,.977,-.209),(.471,.982,-.209),.052,iron,METAL,17)
    oval(p,(-.464,.873,.21),(.11,.058,.078),"c2a170",FABRIC,n=11,h=6)
    oval(p,(-.471,.876,.168),(.086,.044,.045),"a58059",FABRIC,n=10,h=5)
    p.rod((-.514,.869,-.406),(-.469,.937,-.082),.009,umber,WOOD,7,.013)
    p.start()
    p.finish()
    lid=Part("Steamer")
    lathe(lid,0,0,0,[(0,.262),(.012,.263),(.023,.248),(.042,.239),(.104,.129),(.117,.071),(.117,.001)],"878679",METAL,43)
    ring(lid,0,.033,.0,.244,"716f60")
    ring(lid,0,.106,.0,.119,"908f7c",.003)
    lid.pipe([(-.058,.107,0),(-.055,.153,0),(-.041,.161,0),(.048,.161,0),(.051,.148,0),(.057,.11,0)],.009,ash,METAL,8)
    lid.rod((-.044,.161,0),(.044,.161,0),.017,umber,WOOD,11)
    lid.finish()
    p=Part("WhiskPair")
    for d in [-1,1]:
        p.rod((d*.009,0,0),(d*.012,.306,.036),.0037,"bc8a59",WOOD,8,.0059)
        for i in range(3):p.rod((d*.012,.266+i*.009,.031),(d*.012,.27+i*.009,.032),.0062,rose,PAINT,9)
    p.finish()
    p=Part("GrannySpoon")
    oval(p,(0,0,0),(.031,.009,.045),"e8dfbd",PAINT,n=19,h=6)
    p.pipe([(.03*sin(j*tau/22),.004,.043*cos(j*tau/22)) for j in range(22)],.0018,blue,PAINT,6,True)
    p.pipe([(0,0,.031),(0,.011,.05),(0,.052,.101),(0,.081,.178),(0,.079,.19)],.009,"ddd5bc",PAINT,10)
    oval(p,(0,.078,.184),(.013,.006,.021),"dfd6bd",PAINT,n=10,h=4)
    p.finish()
    q=Part("Spoonful")
    oval(q,(0,.011,0),(.027,.013,.037),"edd178",PAINT,n=13,h=5,rough=.06)
    for i in range(11):oval(q,(u(-.017,.017),.021,u(-.023,.025)),(.003,.001,.004),pick(["946137","c39454"]),PAINT,n=5,h=3)
    q.finish()

def pantry():
    p=Part("SideRoom")
    # The west room where the older grain jars have lasted three generations.
    p.start((-3.056,0,-4.278))
    p.box(0,.424,0,3.381,.837,.753,"7e593e",WOOD)
    p.box(0,.853,.033,3.477,.083,.932,"9c7555",WOOD)
    for i in range(6):
        x=-1.374+.551*i
        p.slab(x,.414,.395,.523,.692,.052,sea if i%2 else "647b68",WOOD,.013,.005)
        p.box(x,.404,.428,.441,.569,.014,"738372",WOOD)
        p.rod((x,.568,.416),(x,.568,.472),.019,brass,METAL)
        p.rod((x-.056,.568,.47),(x+.056,.568,.47),.017,brass,METAL)
    for j in range(3):
        p.box(0,1.191+j*.493,-.201,3.11,.043,.372,umber,WOOD)
        for i in [-1,1]:
            p.box(i*1.14,1.087+j*.493,-.24,.064,.186,.139,umber,WOOD)
    for k in range(8):
        for h in range(1+k%4):bowl(p,-1.211+.342*k,1.216+h*.028,-.159,u(.105,.137),pick([pale,cream,pearl]),pick([rose,blue]))
    for i in range(7):
        x=-1.232+i*.304
        y=1.714
        lathe(p,x,y,-.164,[(0,.067),(.009,.081),(.173,.081),(.197,.063),(.224,.063)],pick(["753b27","b78e4e","80663d","7e4837","526150"]),PAINT,14)
        p.rod((x,y+.2,-.164),(x,y+.231,-.164),.073,rose if i%2 else "998158",METAL,12)
        p.box(x,y+.096,-.085,.112,.064,.003,"d2b995",PAPER)
    p.box(1.073,1.843,-.176,.49,.245,.216,reed,PAPER)
    thermos(p,-1.317,.896,.163,rose)
    cup(p,-.966,.896,.243)
    cup(p,-.733,.896,.163,pearl,green)
    barrel(p,.874,.895,.125,.171,"513923")
    for j in range(7):
        p.rod((.866+u(-.04,.04),1.026,.122),(.887+u(-.062,.062),u(1.334,1.432),u(.052,.206)),.006,reed,WOOD,6)
    p.start()
    barrel(p,-4.228,.009,-1.711,.478,"41372c")
    barrel(p,-4.362,.009,-2.911,.365,"75503b")
    for j in range(2):
        r=.285-j*.037
        ring(p,-4.36,.633,-2.914,r,pine,.021)
        p.rod((-4.361,.596,-2.915),(-4.361,.627,-2.915),r,"988059",WOOD,24)
    for j in range(9):
        h=.017*j
        p.slab(-2.096,.204+h,-.666,.577,.03,.487,pick(["967348","c19367","bf956e"]),PAPER,.009,.003,u(-.043,.044),steps=1)
    p.slab(-2.088,.106,-.671,.591,.2,.521,"876743",PAPER,.009,.004,.012)
    for k in range(6):
        p.slab(-2.248+.291*(k%2),.386+.081*(k//2),-.641,.242,.088,.293,"bc6940" if k%2 else "cda757",PAPER,.031,.011,u(-.116,.116))
    for i in range(2):
        p.box(-3.195,.429+.127*i,-.569,.694,.132,.344,umber,WOOD)
    p.box(-3.183,.198,-.579,.753,.396,.347,"685238",WOOD)
    for j in range(3):pumpkin(p,-3.439+j*.298,-.942,.144,pick(["65703a","b78e45","ca843d"]))
    p.finish()
    # The jar is shallow enough to see the old coins. The water surface
    # bends their light when touched. Gold outside ring, white inside.
    p=Part("ScatteredChange")
    for k in range(6):
        a=tau*(k+.216)/6
        d=[.134,.241,.217,.147,.193,.234][k]
        x=cos(a)*d
        z=sin(a)*d
        c="c49c4a" if k in [0,2,3] else "aaa996"
        p.rod((x,.078,z),(x,.086,z),.028,c,METAL,18)
        ring(p,x,.086,z,.024,c,.002,16)
        for j in range(8):
            q=j*tau/8.
            oval(p,(x+.018*sin(q),.087,z+.018*cos(q)),(.0027,.0013,.0032),"736348",METAL,n=5,h=3)
    p.finish((-4.228,.009,-1.711))

def fan():
    p=Part("FanBack")
    p.start((-.351,0,-4.331))
    # Fold-out stool standing below the window, dusty desk fan with a cage.
    p.slab(0,.57,0,.733,.061,.546,pine,WOOD,.032,.013)
    for x in [-.281,.281]:
        for z in [-.209,.209]:
            p.box(x,.268,z,.048,.513,.056,umber,WOOD)
    p.slab(0,.643,0,.399,.087,.327,"647771",PAINT,.084,.021)
    p.box(0,.71,-.081,.145,.167,.23,sea,PAINT)
    for j in range(4):
        p.box(-.081+.056*j,.692,.096,.038,.042,.073,"873f2f" if not j else cream,PAINT)
    p.rod((0,.762,-.083),(0,1.045,-.089),.046,iron,METAL,12)
    p.pipe([(.062,.643,-.11),(.254,.614,-.183),(.358,.547,-.201),(.429,.057,-.181),(.469,.018,-.233),(.539,.022,-.326),(.551,.361,-.368)],.006,ash,FABRIC)
    p.finish()
    p=Part("SwingCage")
    p.rod((0,0,-.111),(0,0,.101),.084,green,PAINT,16)
    p.rod((0,0,.146),(0,0,.206),.043,sea,PAINT,17)
    p.rod((0,0,.206),(0,0,.224),.034,brass,METAL,17)
    for j in range(29):
        a=j*tau/29
        p.pipe([(sin(a)*rad,cos(a)*rad,h) for h,rad in [(.207,.04),(.191,.179),(.168,.241),(.11,.25),(.063,.245),(.014,.219),(.003,.044)]],.0027,"878975",METAL,5)
    for z,rad in [(.117,.252),(.207,.052),(.182,.214)]:
        p.pipe([(sin(q*tau/36)*rad,cos(q*tau/36)*rad,z) for q in range(36)],.0046,green,METAL,6,True)
    p.finish()
    p=Part("ThreeBlades")
    for j in range(3):
        a=tau*j/3
        oval(p,(cos(a)*.13,sin(a)*.13,0),(.112,.062,.016),"486761",METAL,(.26,0,a-.275),n=12,h=5)
    p.finish()
    p=Part("SootAndSummer")
    # Stuffed sacks tucked near the bed, calendar, stool and hanging straw hat.
    for j in range(3):
        x=5.641
        z=-1.446+.426*j
        oval(p,(x,.346,z),(.238,.363,.228),pick(["9e855d","a1896b","857356"]),FABRIC,n=12,h=5,rough=.076)
        p.rod((x,.617,z),(x,.749,z),.047,straw,FABRIC,9,.082)
        ring(p,x,.661,z,.053,rose,.009)
    p.box(.749,1.67,-4.612,.611,.933,.043,"79674e",WOOD)
    p.box(.749,1.664,-4.581,.58,.88,.027,"dfd3b1",PAPER)
    p.box(.749,2.042,-4.559,.591,.147,.027,"984332",PAPER)
    for j in range(6):p.box(.749,1.279+j*.084,-4.565,.512,.004,.009,"968258",PAPER)
    for i in range(8):p.box(.492+.0735*i,1.483,-4.566,.004,.408,.009,"a29375",PAPER)
    # Woven summer hat on the wall. Bundles of dried chilli.
    p.start((-4.929,1.735,-1.933),(0,0,-pi/2))
    lathe(p,0,0,0,[(0,.226),(.022,.254),(.031,.213),(.036,.124),(.121,.119),(.15,.094),(.162,.004)],reed,FABRIC,24)
    for i in range(9):ring(p,0,.023,0,.126+i*.015,straw,.0038,20,FABRIC)
    ring(p,0,.069,0,.12,rose,.009,24,FABRIC)
    p.start()
    for x in [-4.491,-4.206]:
        p.rod((x,1.716,-.289),(x,2.656,-.291),.0043,reed,FABRIC,4)
        for k in range(38):
            a=2.4*k
            y=1.661+.018*k
            p.rod((x+.021*sin(a),y,-.289+.021*cos(a)),(x+.106*sin(a),y-.079,-.289+.074*cos(a)),.022,pick(["9f3e25","834124","aa5133","a63821"]),FABRIC,6,.0036)
    p.finish()
    p=Part("CurtainTies")
    for x,w in [(-3.134,2.814),(2.401,2.309),(4.781,1.591)]:
        p.rod((x-w/2-.105,2.486,-.134),(x+w/2+.105,2.486,-.134),.014,umber,WOOD)
        for s in [-1,1]:
            for j in range(14):
                a=x+s*(w*.5-j*w*.014)
                z=-.17+.044*cos(j*1.349)
                c=pick(["aa836c","a17c64","ac8b74","b48e78"])
                # Outside, the older towel still hangs on the west line.
                p.box(a,1.55,z,w*.018,1.819,.028,c,FABRIC,.283*sin(j))
                for h in [.73,.797,2.263]:p.box(a,h,z-.019,w*.018,.022,.028,cream,FABRIC,.283*sin(j))
    p.finish()

if __name__=="__main__":
    clear()
    main_room()
    from_january()
    table()
    stove()
    pantry()
    fan()
    output("BlueRoom08",(.067,1.563,.898),(1.734,.98,-2.587))
