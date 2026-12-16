"""Summer in the courtyard after the trip to town.
The board, flue, shells, sieve and flower head are in NorthLane06 coordinates.
The loose seed mesh is planted and removed individually in Godot.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from seeds import *
from winter_room import ring,glaze
WOOD_GRAIN=['965c36','996d46','986140','9d6440']
IRON=['554b41','52493e','5a4a40','615242']
ORIGIN=(-3.288,0,-7.308)

def pan():
    p=Part('Flue').start(ORIGIN,-pi/2)
    x=-1.179
    # A patched stove, half bricks underneath, soot and three iron lids.
    for s in [-1,1]:
        for k in [-1,1]:
            p.slab(x+s*.207,.081,k*.211,.207,.149,.273,'87452e',WALL,.01,.006,.063*k*s)
            p.rod((x+s*.25,.151,k*.232),(x+s*.194,.413,k*.194),.027,'3f3e37',METAL)
    glaze(p,x,.261,0,[(0,.31),(.087,.302),(.103,.278),(.419,.295),(.466,.346)],'554537',METAL,16)
    for top in [.307,.661,.692]:
        ring(p,x,top,0,.312,'393637',.012,METAL)
    p.box(x,.472,.291,.326,.202,.05,'342d29',METAL)
    p.slab(x,.471,.332,.291,.159,.052,'59483a',METAL,.016,.008)
    for k in [-1,0,1]:p.rod((x+k*.053,.468,.359),(x+k*.053,.468,.37),.02,'151714',METAL)
    p.box(x+.082,.564,.367,.254,.022,.033,'332e2a',METAL,.281)
    p.slab(x,.733,.0,.833,.047,.734,'413736',METAL,.047,.01)
    for i in range(3):
        v=.305-i*.058
        p.rod((x,.748+.008*i,.052),(x,.769+.008*i,.052),v,'514843',METAL,29)
        ring(p,x,.77+.008*i,.052,v-.012,'282627',.007,METAL,32)
    # A steel tool, bread browning by the edge and two unopened tins.
    p.pipe([(x+.4,.802,.367),(x+.274,.802,.343),(x+.022,.781,.342),(x-.024,.781,.33),(x-.028,.781,.308)],.006,'928879',METAL)
    oval(p,(x-.221,.838,.154),(.119,.069,.113),'d3b982',PAINT,(.034,.127,-.321),13,7,.04)
    for k in range(18):
        a=tau*k/18
        oval(p,(x-.221+.089*sin(a),.86,.154+.08*cos(a)),(.009,.008,.013),'b56d30',PAPER,0,6,4)
    for k in range(2):
        q=x+.017+.127*k;z=.046+.055*k
        glaze(p,q,.791,z,[(0,.055),(.136,.055),(.137,.052),(.133,.049)],'937b5c',METAL,15)
        ring(p,q,.929,z,.056,'c6b9a4',.004)
        glaze(p,q,.797,z,[(0,.056),(.119,.056),(.119,.055),(.0,.055)],['8e3623','ad6930'][k],PAPER,17)
        for h in [.808,.826,.905]:ring(p,q,h,z,.056,'cfb975',.003,PAPER,19)
        ring(p,q,.934,z,.014,'342f2b',.002)
    # Extra pipe sections from the room, set out for cleaning.
    for i in range(3):
        z=-.291+i*.216
        glaze(p,x+.548,.012,z,[(0,.093),(.556-.09*i,.095),(.557-.09*i,.09),(.003,.088)],pick(IRON),METAL,17)
        for h in [.071,.496-.09*i]:ring(p,x+.548,h,z,.095,'8a6241',.005,METAL,17)
        p.rod((x+.548,.403-.09*i,z),(x+.548,.411-.09*i,z),.088,'211e1d',PAINT,17)
    p.pipe([(x,.749,-.237),(x,1.417,-.242),(x,1.586,-.238),(x,1.696,-.291),(x,1.719,-.439),(x,1.719,-.731)],.097,'685646',METAL,16)
    for y in [.788,1.107,1.422,1.573]:
        ring(p,x,y,-.239,.098,'8d725d',.008,METAL,17)
    p.finish()
    # Half a newspaper on the table. The two columns are ink strokes.
    p=Part('SeedPaper').start(ORIGIN,-pi/2)
    for i in [-1,1]:
        for s in [-1,1]:
            p.box(.083+i*.521,.373,s*.352,.063,.744,.078,pick(WOOD_GRAIN),WOOD)
        p.box(.083,.654,.348*i,1.162,.101,.056,pick(WOOD_GRAIN),WOOD)
        p.box(.083+i*.505,.266,0,.048,.072,.761,'705338',WOOD)
    for j in range(6):
        p.box(.083,.744,-.382+j*.153,1.217,.067,.152,pick(WOOD_GRAIN),WOOD)
    p.slab(-.084,.788,.038,.731,.012,.583,'c8b798',PAPER,.007,.004,.032)
    p.slab(-.084,.799,.031,.742,.011,.587,'d4c6a9',PAPER,.006,.004,-.091)
    for n in range(4):
        for j in range(46):
            xx=-.366+n*.178
            zz=-.197+j*.0106
            length=R(.127,.159) if j%12!=0 else .048
            p.box(xx,.806,zz,length,.001,.0018,'888170',PAPER,.009)
    for i in range(3):p.box(-.353,.808,.17+i*.022,.136,.002,.013,'77756b',PAPER)
    for i in range(3):
        p.slab(.496,.789+i*.009,-.288,.271,.011,.171,pick(['be9f72','cec4a6','c0b183']),PAPER,.004,.003,i*.067)
    # A home-mended enameled bowl. Inside are pumpkin seeds from the window.
    x=.437;z=.093
    glaze(p,x,.779,z,[(0,.089),(.112,.163),(.119,.157),(.012,.083)],'e2d6b6',PAINT,27)
    ring(p,x,.896,z,.163,'46767d',.007,PAINT,29)
    for a in [.372,2.325,5.687,5.739,5.792]:
        oval(p,(x+.163*sin(a),.895,z+.163*cos(a)),(.011,.008,.008),'4b3b30',METAL,0,6,4)
    for j in range(38):
        a=tau*j*.382
        v=.073*sqrt(j/38)
        oval(p,(x+sin(a)*v,.799+R(.0,.008),z+cos(a)*v),(.009,.003,.017),pick(['dccba0','ede0bd','d9c292']),PAPER,R(0.,pi),8,4)
    for i in range(27):
        u=R(-.493,.274)
        oval(p,(u,.816,.294+R(-.02,.073)),(.006,.004,.012),'ddc999',PAPER,R(.0,pi),8,4)
    p.finish()

def sunflower():
    p=Part('SeedPlate').start(ORIGIN,-pi/2)
    x=-.104;z=.047
    # A low dome, with the stalk removed and pale fibres between the seeds.
    glaze(p,x,.812,z,[(.0,.105),(.028,.229),(.044,.249),(.055,.219),(.062,.176),(.071,.083),(.073,.004)],'c29455',PAINT,39)
    for k in range(27):
        a=k*tau/27.
        blade(p,(x+.217*sin(a),.84,z+.217*cos(a)),pi/2-a+.319,.034,.072,.03,-.017,pick(['696b33','857b38','757138','956f30']))
        oval(p,(x+.232*sin(a),.87,z+.232*cos(a)),(.025,.016,.026),'ae7337',WALL,0,6,4)
    for j in range(271):
        f=(j+.4)/271
        a=j*2.399963
        r=.217*sqrt(f)
        oval(p,(x+r*sin(a),.885-.019*f,z+r*cos(a)),(.009,.002,.01),pick(['cc9d52','c68737','e4bc69','8f602c','ddaf60']),PAPER,a,6,3)
    p.finish()
    # Whole, striped, slightly curved black seeds with a narrow tip.
    for number in range(3):
        p=Part("HuskBrown"+str(number))
        w=R(.84,1.026)
        body=['252728','322c27','42392e'][number]
        oval(p,(.0,.0,.0),(.0081*w,.0064,.0117),body,PAINT,.0,8,5)
        oval(p,(.0,.0001,.007),(.0053*w,.0047,.0078),body,PAINT,.0,7,4)
        for s in [-1,1]:
            p.pipe([(s*.002,-.0,-.011),(s*.004*w,.0057,-.004),(s*.003*w,.0053,.004),(s*.001,.003,.012)],.00065,['c29d6f','d3b490','b5a483'][number],PAPER,4)
        p.finish()
    # Folded newspapers and a brick. The top of the sill is .958.
    p=Part("OldNews")
    for j in range(5):
        p.slab(-6.166+.009*sin(j*4),.964+j*.012,-9.498,.706+j*.014,.012,.254+.01*j,'b1a186' if j%2 else 'b9ae96',PAPER,.003,.002,.019*cos(j*5))
    for n in range(4):
        for j in range(20):
            p.box(-6.45+.182*n,1.019,-9.602+.0117*j,.151 if j>2 else .084,.0017,.0031 if j else .009,'766f65',PAPER)
    p.slab(-6.523,1.068,-9.462,.164,.099,.235,'995b42',WALL,.008,.005,-.113)
    for i in range(18):
        oval(p,(-6.281+.198*cos(i*7.281),1.022,-9.474+.098*sin(i*2.81)),(.005,.003,.011),'cbb67d',PAPER,.683*i,7,4)
    p.finish()

    # A picture frame and the open school folder carry the same rubbing.
    for name,timber in [('OldPhoto','834323'),('Pressboard','435453')]:
        p=Part(name)
        p.slab(-5.513,1.186,-9.517,.391,.443,.026,timber,WOOD,.005,.003)
        p.box(-5.513,1.186,-9.497,.365,.407,.018,'c8b892',PAPER)
        if name=='OldPhoto':
            for s in [-1,1]:
                p.slab(-5.513+s*.184,1.186,-9.481,.022,.449,.018,'834323',WOOD,.006,.003)
                p.slab(-5.513,1.186+s*.214,-9.481,.371,.022,.018,'834323',WOOD,.005,.003)
            p.box(-5.513,1.115,-9.558,.067,.306,.022,'64402a',WOOD,(.275,0,0))
        else:
            p.box(-5.513,1.398,-9.479,.114,.038,.021,'756c65',METAL)
            for s in [-1,1]:
                p.box(-5.513+s*.151,1.186,-9.484,.009,.433,.012,'885331',FABRIC)
            p.box(-5.17,1.161,-9.534,.297,.388,.016,'4c625f',FABRIC)
            p.box(-5.17,1.168,-9.517,.248,.317,.014,'aa9f7e',PAPER)
        p.finish()
    p=Part("ParcelOnSill")
    p.slab(-6.103,1.03,-9.477,.577,.022,.255,'c5a579',PAPER,.007,.003,-.1614)
    p.slab(-6.045,1.052,-9.477,.347,.025,.261,'b98d49',PAPER,.007,.002,.279)
    p.box(-6.052,1.071,-9.444,.018,.012,.269,'aa3b27',PAPER)
    p.finish()

def stop():
    p=Part("SummerFare").start((-2.641,0.,13.371),pi/2)
    p.slab(0,.114,0,.756,.226,.626,'885a2c',WOOD,.012,.007)
    for s in [-1,1]:
        for k in range(5):
            p.box(-.319+k*.159,.12,s*.318,.142,.174,.021,pick(WOOD_GRAIN),WOOD)
        p.box(0,.23,.274*s,.825,.048,.092,pick(WOOD_GRAIN),WOOD)
    # A round wicker pannier of apricots, two blue cloth parcels waiting to go back to the county seat.
    glaze(p,0,.215,0,[(0,.209),(.269,.318),(.281,.313),(.039,.177)],'a27943',WOOD,23)
    for i in range(17):
        ring(p,0,.228+i*.016,0,.218+i*.0067,pick(['b38d51','907147','ac864b']),.008,WOOD,27)
    for j in range(45):
        a=j*2.399963;f=(j/45)**.5
        oval(p,(.253*f*sin(a),.503+(1-f)*.123,.253*f*cos(a)),(.041,.044,.043),pick(['c6873f','d48f35','d39547','cb7134','c5a04c']),PAINT,0,9,6,.031)
        if j%5==0:blade(p,(.248*f*sin(a),.519+(1-f)*.119,.251*f*cos(a)),a,.029,.113,.042,.014,'777739')
    for x,z in [(-.813,-.318),(.787,-.494)]:
        p.slab(x,.279,z,.524,.528,.563,'49585c',FABRIC,.103,.069)
        for k in range(4):p.box(x+k*.088-.14,.287,z+.281,.067,.268,.004,'697677',FABRIC)
        for i in [-1,1]:
            p.pipe([(x+i*.154,.038,z+.26),(x+i*.154,.439,z+.265),(x+i*.157,.546,z+.146),(x+i*.155,.55,z-.156)],.019,'795c40',FABRIC)
        p.pipe([(x-.154,.55,z),(x-.119,.631,z),(x+.113,.627,z),(x+.154,.55,z)],.015,'503d32',WOOD)
    p.finish()

def grandma():
    # Only visible from the second row of the coach, almost 20m away.
    x=-.209
    z=-5.194
    p=Part("AtTheGate")
    tr='453d3e'
    blouse='9d392d'
    skin='bb815c'
    for s in [-1,1]:
        p.rod((s*.074,.729,0),(s*.113,.084,s*.05),.099,tr,FABRIC,10,.062)
        oval(p,(s*.116,.056,.038+s*.05),(.067,.048,.132),'312826',FABRIC)
        oval(p,(s*.116,.029,.044+s*.05),(.072,.029,.136),'6a5641',FABRIC)
    oval(p,(0.,.968,-.023),(.204,.365,.179),blouse,FABRIC)
    p.rod((0.,.691,-.013),(.0,.963,-.007),.228,blouse,FABRIC,12,.169)
    p.slab(.0,.841,.185,.323,.394,.013,'c2bfab',FABRIC,.024,.004)
    for a in [-1,1]:
        p.pipe([(a*.142,1.226,.043),(a*.085,1.232,.104),(.044,1.121,.142)],.023,'dfbab0',FABRIC)
    for j in range(4):
        oval(p,(.043,1.087-j*.111,.154),(.01,.01,.01),'d2bfa1')
    p.rod((-.155,1.18,-.04),(-.278,.948,.051),.094,blouse,FABRIC,10,.065)
    p.rod((-.278,.948,.051),(-.241,.738,.048),.066,blouse,FABRIC)
    oval(p,(-.241,.694,.051),(.041,.078,.037),skin)
    p.rod((.119,1.144,-.043),(.366,1.109,.092),.093,blouse,FABRIC,10,.069)
    p.rod((.0,1.191,.027),(.0,1.351,.076),.069,skin)
    oval(p,(.0,1.37,.084),(.108,.147,.123),skin)
    oval(p,(.0,1.421,.017),(.123,.133,.132),'403633',FABRIC,0,12,9)
    oval(p,(0.,1.416,-.102),(.087,.083,.098),'665d53',FABRIC)
    for s in [-1,1]:
        oval(p,(s*.042,1.389,.193),(.012,.006,.004),'503325')
        p.pipe([(s*.109,1.397,.11),(s*.089,1.47,.157),(.012,1.503,.124)],.013,'aaa190',FABRIC)
    p.finish((x,0,z))
    p=Part("GrandmaCuff")
    p.rod((0,0,0),(.033,.237,.045),.069,blouse,FABRIC,11,.047)
    p.rod((.033,.237,.045),(.036,.253,.05),.049,'dfa371',FABRIC)
    oval(p,(.041,.306,.053),(.044,.068,.026),skin)
    for j in range(4):
        p.rod((.012+.019*j,.333,.057),(-.005+.028*j,.396+.007*cos(j),.071),.009,skin,PAINT,6,.007)
    p.rod((0.,.276,.05),(-.037,.338,.081),.014,skin,PAINT,6,.011)
    p.finish((x+.359,1.112,z+.081))

def coach():
    # The inside of the last bus. The exterior is put aside for this shot.
    mid=(-4.456,1.894,13.283)
    iron='383d39'
    rim='918e78'
    trim='5c7675'
    p=Part("LastRow")
    p.box(0,-.681,.0,3.56,.484,.061,trim,METAL)
    p.box(0,-.412,.026,3.56,.083,.112,'708381',METAL)
    p.box(0,-.383,.027,3.56,.025,.137,iron,METAL)
    p.box(0,.669,0,3.56,.353,.138,trim,METAL)
    for i in [-1,1]:
        p.box(i*.624,.0,0,.066,1.19,.061,iron,METAL)
        p.box(i*.625,.0,.039,.042,1.145,.023,trim,METAL)
        for x in [-1,1]:
            p.box(i*.645+.046*x,.0,.041,.011,1.078,.012,rim,METAL)
        p.box(.0,.465*i+.065,.034,3.641,.026,.043,rim,METAL)
    p.box(.0,.286,.012,3.681,.028,.016,'232827',METAL)
    p.box(.0,.309,.023,3.631,.021,.019,rim,METAL)
    for xx in [-.551,.577]:
        for yy in [-.384,.304]:p.rod((xx,yy,.051),(xx,yy,.058),.012,'504b41',METAL,9)
    # A faded blue curtain held back by a piece of white cotton.
    for s in [-1,1]:
        for j in range(7):
            x=s*(.52+.045*j)
            points=[]
            for k in range(14):
                f=k/13
                xx=x+s*sin(pi*f)*(.072+.011*j)
                if s>0:xx+=.064
                points.append((xx, .493-f*.925,.138+.026*sin(j*2.97)+.052*f))
            shade=['49605e','34444c','506d70'][j%3]
            p.pipe(points,.041,shade,FABRIC,7)
            for i in [2,4]:
                p.pipe([(a+.02*s,b,c+.034) for a,b,c in points[i:i+3]],.0028,'908873',FABRIC,5)
        p.box(.861*s+.031,.066,.2,.422,.035,.031,'a99779',FABRIC,(.0,.0,.083*s))
    p.finish(mid)
    p=Part("LuggageRack")
    p.rod((-.881,.394,.312),(.886,.394,.312),.015,'a39173',METAL,11)
    for n in range(6):
        x=-.377+n*.078
        p.rod((x,.39,.31),(x,.265,.319),.006,iron,METAL)
    p.slab(.0,-.518,.202,1.849,.231,.192,'506563',FABRIC,.047,.01)
    p.box(.0,-.411,.214,1.855,.013,.196,'273738',FABRIC)
    p.finish(mid)
    p=Part("WindowLatch")
    p.box(.226,-.042,.06,.032,.694,.024,rim,METAL)
    p.box(.241,-.042,.036,.021,.694,.026,'272f2e',METAL)
    p.box(.22,-.123,.083,.051,.168,.033,'1c3232',METAL)
    p.box(.235,-.113,.103,.023,.131,.019,'566260',METAL)
    p.box(.226,.28,.026,1.637,.013,.023,'575a52',METAL)
    p.finish(mid)

def main():
    clear()
    rng.seed(726132)
    pan()
    sunflower()
    stop()
    grandma()
    coach()
    output("Husk08",(-4.673,1.895,-7.611),(-3.288,.938,-7.308))

if __name__=="__main__":main()
