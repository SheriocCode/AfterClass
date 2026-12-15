"""Music and video rentals on the right of the two barber shops, Nov 2000.
All printed matter in the set is lettered in 3D by the engine.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(1100)
pick=rng.choice
u=rng.uniform
wood='79563e';dark='473a2c';honey='ad7851';gold='dbbb73';trim='ddd1a7'
iron='384543';blue='376564';black='252729';cloud='a69775'
ink=['3a555c','8e513f','5a4642','c58945','903730','567774','4e4d5b','be965f','403e38','35554b','aaa183','d3bb8c']
dirty=['c3b295','bcaa84','b0a68e','c6b587','aba28a','c7ab81']
def backdrop():
    p=Part("SongRoom")
    p.box(0,3.38,0,6.928,.19,7.389,'98977c',WALL)
    p.box(0,1.639,-3.635,6.938,3.44,.192,'bcb297',WALL)
    p.box(0,2.84,-3.525,6.78,.746,.061,'928e79',WALL)
    for x in [-3.431,3.431]:
        p.box(x,1.612,.019,.221,3.462,7.341,'b6a789',WALL)
        p.box(x,1.016,.021,.251,2.067,7.227,'3c6a63',WALL)
        p.box(x,2.042,.021,.305,.058,7.197,iron,METAL)
        p.box(x,.081,.021,.307,.177,7.184,'3c4847',WALL)
    for z in [-2.819,-.231,2.39]:
        p.box(0,3.174,z,6.702,.302,.326,'aeab94',WALL)
        p.pipe([(3.32,2.986,z),(.012,2.986,z),(0,3.242,z+.164),(0,3.241,z+1.392)],.014,'706547',METAL,5)
    for i in range(17):
        for j in range(18):
            x=(i-8)*.398
            z=(j-8.5)*.398
            p.box(x,-.042,z,.396,.074,.396,pick(['776856','736757','7d6c58','826e5b']) if i in [1,15] or j in [1,16] else pick(['a29578','998971','9c8b71','9b896f']),ROAD)
    for i in range(8):
        x=.83*(i-3.5)
        p.box(x,2.995,3.492,.808,.482,.143,blue,METAL)
        if i!=4:
            p.box(x,.291,3.492,.82,.593,.197,'a09877',WALL)
            p.box(x,.552,3.49,.835,.082,.387,'746754',WALL)
        else:
            p.box(x,.286,3.49,.82,.542,.116,iron,METAL)
            p.box(x,.273,3.49,.737,.453,.142,'3d675e',METAL)
            p.pipe([(x-.227,.843,3.404),(x-.227,.843,3.337),(x-.227,1.511,3.337),(x-.227,1.511,3.404)],.022,gold)
            p.pipe([(x+.231,2.346,3.425),(x,2.598,3.425),(x-.231,2.346,3.425)],.005,trim,METAL,5)
            p.box(x,2.252,3.425,.507,.217,.033,'855037',WOOD,(0,0,.025))
        for y in [2.18,2.743,3.162]:p.box(x,y,3.503,.848,.068,.097,iron,METAL)
        for j in [-1,1]:p.box(x+.413*j,1.642,3.487,.045,3.284,.092,iron,METAL)
        if i in [1,2,6,7]:
            for j in range(6):
                x2=x+.136*(j-2.5)
                h=u(1.7,1.91)
                p.box(x2,2.696-h*.5,3.36+.028*cos(j*2.2),.141,h,.034,'737c61' if j%2 else '68785d',FABRIC,(-.007,.192*cos(j*2.4),0))
                p.box(x2,2.742-h,3.356+.028*cos(j*2.2),.142,.029,.051,'5a6b4d',FABRIC)
    # Acoustic tile, counter, till and its square vegetable-crate stool.
    p.box(-.984,.421,-1.583,3.978,.838,.947,wood,WOOD)
    for i in range(33):
        x=-2.909+i*.12
        p.box(x,.416,-1.109,.109,.781,.057,pick(['80553c','815b40','705038','6b4833']),WOOD)
        p.box(x,.719,-1.064,.007,.009,.005,'ad946d')
    p.box(-.984,.068,-1.588,4.03,.121,1.082,dark,WOOD)
    p.slab(-.984,.886,-1.575,4.117,.102,1.162,'956747',WOOD,.022,.007)
    for x in [-2.9,-1.542,.871]:p.box(x,.449,-1.062,.057,.793,.034,cloud,METAL)
    for x in [-1.667,1.704]:
        z=-1.467
        for dx in [-.376,.376]:p.rod((x+dx,2.814,z),(x+dx,3.271,z),.007,iron)
        p.slab(x,2.781,z,1.277,.103,.224,cloud,METAL,.031,.012)
        for zz in [z-.06,z+.06]:
            p.rod((x-.561,2.708,zz),(x+.561,2.708,zz),.026,'bed3b4' if x<0 else '9b9c82',LAMP if x<0 else PAINT,10)
    # Shelf of wrapped plastic sleeves below the glass counter edge.
    for x,z,ang in [(2.716,-2.7,.68),(-2.69,2.734,-.64),(-2.143,2.936,.11)]:
        p.start((x,0,z),ang)
        for s in [-1,1]:
            for t in [-1,1]:
                p.box(.263*s,.213,.187*t,.049,.432,.045,wood,WOOD)
            for j in range(4):p.box(0,.063+j*.103,.217*s,.631,.079,.043,honey,WOOD)
        for j in range(7):
            p.box(-.228+j*.077,.311,.037,.067,u(.291,.532),.28,pick(ink),PAPER,(0.,0.,u(-.085,.075)))
    p.finish()

def rack(p,loc,yaw,w,n):
    p.start(loc,yaw)
    p.box(0,1.174,0,w,2.347,.227,dark,WOOD)
    for s in [-1,1]:
        p.box(s*w*.495,1.204,.122,.038,2.44,.426,honey,WOOD)
    p.box(0,.322,.182,w,.633,.277,wood,WOOD)
    for j in range(n):
        x=-w*.5+(j+.5)*w/n
        p.box(x,.351,.338,w/n-.028,.454,.039,'8f684d',WOOD)
        p.box(x,.493,.375,.148,.031,.055,iron,METAL)
        p.box(x+w/n*.5,.214,.368,.019,.261,.042,dark,WOOD)
        p.box(x+w/n*.5,1.484,.226,.031,1.806,.181,wood,WOOD)
    for j in range(10):
        y=.631+.193*j
        p.box(0,y,.222,w+.038,.022,.278,wood,WOOD)
        p.box(0,y+.013,.349,w+.031,.029,.02,'a5825b',WOOD)
        if j==9:break
        for i in range(n):
            dx=w/n
            x=-w*.5+i*dx
            if j%4==1 or (i+j)%7==0:
                for k in range(5):
                    xx=x+(.5+k)*dx/5
                    if u(0,1)<.124:continue
                    c=pick(ink)
                    p.box(xx,y+.093,.267,dx*.177,.147,.069,c,PAPER,(-.14,0,0))
                    p.box(xx,y+.148,.294,.086,.019,.016,pick(dirty),PAPER,(-.14,0,0))
                    p.box(xx,y+.071,.315,.092,.043,.013,pick(ink),PAPER,(-.14,0,0))
                continue
            for k in range(16):
                if u(0,1)<.08:continue
                xx=x+(.5+k)*dx/16
                c=pick(ink)
                h=u(.119,.159)
                p.box(xx,y+.016+h*.5,u(.185,.207),dx*.051,h,.192,c,PAPER,(0,0,.032*cos(k)))
                if k%3:p.box(xx,y+.034+h*.536,.309,dx*.042,h*.687,.009,pick(dirty),PAPER)
            p.box(x+.131,y-.018,.371,.164,.074,.012,'d8c5a0',PAPER,(0,0,u(-.087,.079)))
            for k in range(2):p.box(x+.136,y-.036+k*.024,.378,.118 if k else .081,.008,.007,pick(ink),PAPER)
    for j in range(5):
        x=(j-2)*w*.178
        p.box(x,2.581,.032,.257,.338,.043,pick(ink),PAPER,(-.087,0,.081*cos(j)))
        p.box(x,2.501,.059,.243,.072,.028,pick(dirty),PAPER)

def records():
    p=Part("TapeWall")
    rack(p,(-1.108,0,-3.32),0,4.13,6)
    rack(p,(-3.151,0,.449),pi/2,3.329,5)
    rack(p,(3.151,0,1.562),-pi/2,2.624,4)
    p.start()
    # Cardboard checkout display for 1 / 2 / 3-disc VCDs.
    for j in range(5):
        for k in range(4):
            x=-1.987+j*.216+u(-.018,.014)
            y=.941+k*.029
            z=-1.31-u(0.,.133)
            p.slab(x,y,z,.197,.028,.231,pick(ink),PAPER,.013,.003,u(-.04,.043),1)
    p.pipe([(-1.934,1.127,-1.963),(-1.934,1.084,-1.712),(-1.884,.967,-1.652),(-.646,.961,-1.661),(-.538,.965,-1.734)],.008,'343439',PAINT)
    p.finish()

def tape(p,x,y,z,a,c):
    p.start((x,y,z),a)
    p.slab(0,.006,0,.104,.013,.067,c,PAINT,.004,.001)
    p.box(0,.013,0,.096,.001,.043,'cfbe98',PAPER)
    p.box(0,.014,.014,.096,.002,.008,'943d32',PAPER)
    p.box(0,.014,0,.052,.001,.012,'292c2e')
    for s in [-1,1]:
        p.rod((s*.021,.014,0),(s*.021,.016,0),.009,'72624e',PAINT,12)
        p.rod((s*.021,.016,0),(s*.021,.017,0),.006,'38322d',PAINT,12)

def wheel(loc,idx):
    p=Part('Spindle'+str(idx))
    p.rod((0,0,-.01),(0,0,0),.022,'cfc295',PAINT,18)
    p.rod((0,0,0),(0,0,.003),.015,'434941',PAINT,14)
    for k in range(5):
        a=tau*k/5
        p.box(.013*cos(a),.013*sin(a),.003,.008,.008,.002,'e1d8c4')
    p.finish(loc)

def electric():
    # Centre eight white keys still have the paper note names put on by
    # the girl who used to take lessons here. Hinges are their real origins.
    p=Part('HomeOrgan')
    p.start((0,.937,-1.344))
    p.slab(0,.049,0,1.383,.094,.564,'28373c',PAINT,.046,.014)
    p.slab(0,.119,-.158,1.356,.066,.216,'4c595b',PAINT,.025,.009)
    for s in [-1,1]:
        p.slab(.605*s,.107,.084,.158,.071,.371,'313e44',PAINT,.027,.007)
        for i in range(23):p.box(s*.605,.143,-.035+.011*i,.118,.003,.004,'161f23')
        p.slab(.598*s,.148,-.183,.103,.015,.112,black,PAINT,.025,.003)
    p.box(0,.085,.087,1.051,.048,.351,black)
    p.box(0,.134,-.057,1.048,.011,.013,'a93327',FABRIC)
    p.box(.005,.153,-.172,.192,.014,.072,black)
    p.box(.005,.161,-.172,.171,.003,.059,'152a27')
    for i in range(9):
        p.slab(.166+i*.04,.16,-.174,.032,.014,.051,pick(['ab5e31','983b31','357067','aa8851']),PAINT,.004,.002,0,1)
    for i in range(7):
        p.slab(-.452+i*.041,.16,-.169,.031,.014,.037,'272b29',PAINT,.003,.001,0,1)
    for i in range(3):
        p.box(-.482,.154,-.121-.044*i,.059,.009,.028,black)
        p.box(-.488+i*.012,.163,-.121-.044*i,.014,.019,.024,cloud)
    p.pipe([(.616,.038,-.261),(.612,.037,-.311),(.576,.012,-.344),(.519,.008,-.549),(.581,.109,-.624),(.596,.124,-.68)],.006,black)
    p.finish()
    white=['fbefcc','e3d7b9','eddcbb','ede3c8']
    for i in range(-6,14):
        p=Part('Ivory'+str(i) if 0<=i<=7 else 'SideKey'+str(i+10))
        p.slab(0,0,.149,.0494,.047,.297,pick(white),PAINT,.004,.0016,0,2)
        if i in range(8):
            p.box(0,.024,.209,.042,.001,.047,'d9cda7' if i!=4 else 'd3a569',PAPER,(0,.04*cos(i),0))
            p.box(0,.024,.232,.027,.001,.004,'ac886d',PAPER)
        p.finish(((i-3.5)*.052,1.068,-1.395))
        if i%7 not in [2,6] and i!=13:
            p=Part('Ebony'+str(i) if 0<=i<=6 else 'RaisedKey'+str(i+10))
            p.slab(0,0,.091,.031,.035,.182,'232421',PAINT,.005,.002,0,2)
            p.finish(((i-3)*.052,1.111,-1.396))
    p=Part('Boombox')
    p.start((0.,.937,-1.886))
    p.slab(0,.213,0,1.112,.417,.252,'222e31',PAINT,.027,.007)
    p.box(0,.313,.121,.462,.114,.024,'778477')
    p.box(0,.313,.138,.448,.105,.022,'132824')
    for j in range(2):
        for i in range(44):
            p.box((i-21.5)*.0095,.297+j*.047,.151,.002,.022 if i%5==0 else .009,.002,trim)
    p.box(-.116,.309,.153,.005,.091,.002,'c04524')
    for s in [-1,1]:
        x=s*.396
        for r,z,c in [(.15,.142,iron),(.14,.153,'67665a'),(.134,.161,'151d21'),(.111,.166,'30383d'),(.096,.169,'292e32'),(.054,.176,'242625'),(.047,.18,'45443c')]:
            p.rod((x,.211,.113),(x,.211,z),r,c,PAINT,28)
        for j in range(27):
            zz=.181+.001*cos(j)
            p.box(x,.211+(j-13)*.0092,zz,2*(.131**2-((j-13)*.0092)**2)**.5,.004,.003,'191e1d')
        a=.117*s
        p.box(a,.138,.132,.224,.184,.042,'626765')
        p.box(a,.141,.155,.215,.167,.015,'26302c')
        p.box(a,.14,.166,.192,.116,.012,black)
        p.box(a,.14,.174,.177,.077,.009,'b9a982' if s>0 else '837260')
        p.box(a,.148,.182,.141,.037,.006,'202626')
        if s<0:
            for i in [-1,1]:p.rod((a+i*.041,.148,.17),(a+i*.041,.148,.188),.018,trim,PAINT,12)
        for j in range(6):p.box(a+(j-2.5)*.032,.416,.09,.026,.058,.044,'ad3931' if j==0 and s>0 else cloud)
        p.rod((s*.474,.417,0),(s*.474,.526,0),.012,'4d5249')
    p.rod((-.474,.526,0),(.474,.526,0),.018,'454a44')
    p.rod((.508,.367,-.107),(.681,.996,-.186),.006,'9e9d8c')
    p.rod((.176,.248,.18),(.176,.248,.184),.011,'f06037',LAMP,12)
    for i in range(2):wheel((.117+(i-.5)*.085,1.085,-1.7),i)
    for i in range(7):tape(p,.898+u(-.14,.083),.939+i*.014,-1.56+u(-.037,.118),u(-.55,.25),pick(ink))
    for i in range(3):tape(p,-.821+u(-.031,.056),.939+i*.014,-1.241,u(-.25,.32),pick(ink))
    p.finish()
    p=Part("PencilSlip")
    p.start((-.783,.939,-1.512),.139)
    p.box(0,.001,0,.152,.002,.23,'e8d5a1',PAPER)
    for i in range(8):p.box(0,.002,.081-.02*i,.143,.001,.001,blue)
    p.rod((.054,.008,-.091),(.084,.008,.108),.005,'be543f',WOOD,6)
    p.finish()
def tube():
    p=Part("ReturnBin")
    p.start((2.819,0,-1.353),-pi/2)
    p.box(0,.439,0,1.751,.838,.769,honey,WOOD)
    p.box(0,.857,0,1.829,.069,.826,wood,WOOD)
    for i in range(3):
        x=(i-1)*.57
        p.box(x,.423,.398,.528,.715,.062,wood,WOOD)
        p.box(x,.414,.433,.461,.609,.023,dark,WOOD)
        p.box(x,.664,.454,.16,.034,.047,trim,METAL)
    p.slab(.249,1.332,.022,1.058,.84,.674,'2f3332',PAINT,.044,.012)
    p.slab(.249,1.36,.342,.903,.698,.052,'595d52',PAINT,.019,.005)
    p.slab(.249,1.36,.381,.822,.623,.037,'253339',PAINT,.017,.004)
    for x in [-.197,.699]:
        for j in range(56):p.box(x,1.096+j*.009,.383,.03,.004,.009,'171f22')
    p.box(.39,.978,.36,.312,.066,.029,'202420')
    for i in range(5):p.box(.355+i*.036,.978,.388,.026,.022,.032,'676963')
    p.rod((.304,.98,.379),(.304,.98,.398),.011,'c25c39',LAMP,9)
    for j in range(9):
        p.box(-.533,.945+.035*j,.08,.401,.033,.311,pick(ink),PAPER,(0,u(-.03,.03),0))
    p.finish()
    p=Part("RewindNote")
    p.start((2.636,.0,1.667),-pi/2)
    p.box(0,1.647,0,.587,.774,.027,'d3b177',PAPER)
    p.box(0,1.993,.016,.117,.088,.014,'944434',METAL)
    for i in range(6):p.box(0,1.384+.061*i,.014,.483,.003,.003,'824836')
    p.box(0,1.845,.017,.517,.028,.011,'984734')
    p.finish()

def outside():
    p=Part("ThroughGlass")
    for s in [-1,1]:
        p.box(s*3.672,1.968,8.,.715,4.171,10.351,'ad9874',WALL)
        p.box(s*3.263,2.45,8.,.134,.123,10.353,'735039',WOOD)
        p.box(s*3.489,4.063,8.,1.139,.277,10.595,'574a42',WALL)
    p.box(0,-.174,9.,13,.268,12.,'8e846e',ROAD)
    p.box(0,2.415,13.,11.192,4.882,.384,'bda17c',WALL)
    for x in [-2.091,.712,3.51]:
        p.box(x,1.757,12.764,1.874,2.143,.147,'916245')
        p.box(x,1.731,12.666,1.722,2.036,.081,'3e5654')
        for i in range(7):p.box(x+(i-3)*.229,1.733,12.585,.022,2.024,.021,iron)
    for x in [-1.801,.418]:
        p.box(x,1.076,8.49,1.423,2.224,.117,'765c45',WOOD)
        p.box(x,1.131,8.393,1.214,2.114,.094,'664736',WOOD)
        for h in [.385,1.902]:
            p.box(x,h,8.316,1.322,.097,.091,'433a31',METAL)
        p.rod((x,2.458,8.376),(x,2.693,8.376),.29,'8f392a',FABRIC,13,.193)
    p.pipe([(-3.,3.181,7.),(-1.638,2.894,7.066),(.356,2.74,7.012),(3.5,3.411,7.078)],.014,'3d3f3a')
    for i in range(480):
        x=u(-3.734,3.644)
        z=u(3.626,8.7)
        p.box(x,-.036,z,.075,.007,.032,pick(['a36343','b1844a','bb814e','795b35']),PAPER,(0,u(0,3.141),0))
    p.finish()
def witness():
    # Movable school seats seen only inside the CRT viewfinder. Keep all of
    # them out of the player camera and the shadow map, including the name.
    for index in range(3):
        p=Part('Guest'+str(index))
        p.slab(0,.481,0,.681,.037,.498,'9c6943',WOOD,.025,.005)
        p.slab(0,1.096,.181,.689,.246,.043,wood,WOOD,.019,.002)
        for x in [-.262,.262]:
            p.rod((x,0,.213),(x,1.341,.193),.025,iron)
            p.rod((x,0,-.197),(x,.494,-.18),.025,iron)
            p.rod((x,.136,.181),(x,.136,-.183),.017,iron)
        p.rod((0,.496,.056),(0,1.292,.056),.013,iron)
        p.box(0,1.298,.049,.819,.322,.021,'d8cba8',PAPER)
        p.finish()
    # A second-hand camcorder on the shelf. Red tally light.
    p=Part('ShopCam')
    p.start((-.214,2.367,-2.958),-.167)
    p.slab(0,.136,.0,.312,.239,.471,'293337',PAINT,.038,.009)
    p.box(.171,.131,.049,.064,.191,.298,'626a62')
    for j in range(6):
        p.rod((-.062,.137,.196+j*.024),(-.062,.137,.222+j*.024),.082+(j%2)*.007,'272323' if j%2 else '645f53',PAINT,21)
    p.rod((-.062,.137,.238),(-.062,.137,.344),.065,'142225',PAINT,21)
    p.rod((.084,.214,.223),(.084,.214,.249),.019,'d45033',LAMP,9)
    p.box(.121,.263,-.156,.133,.13,.184,'333431')
    p.pipe([(.15,.093,-.243),(.253,.032,-.297),(.563,.023,-.188),(.856,-.232,-.381)],.009,black,PAINT)
    p.finish()

backdrop()
witness()
records()
electric()
tube()
outside()
output("Cassette06",(.64,1.618,2.279),(-.383,1.201,-1.42))
