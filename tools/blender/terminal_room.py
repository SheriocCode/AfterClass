"""Computer period, October 2000. The pupil terminals are instanced by the game.
Door and air vents face the corridor. Small hardware and desk sizes are in
metres. Keep the rear bench, teacher and glass coordinates with terminal_room.gd.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from lanes import locust
from north_window import wire,plant,cup,thermos
from random import Random
import cathode
R=Random(20001030)
u=R.uniform
pick=R.choice
PLASTER='cdc9b3'
TILE='989888'
GREEN='668675'
LEAF='506b5f'
EDGES='455850'
WOOD0='6c5237'
WOOD1='947049'
COAT='ab9c77'
BRASS='b89759'
RED='934133'
TOOL='383c38'
PAPER0='c5bb99'
STEEL='656862'
MILK='ccc8ab'
ON='eed99e'
AFT='554435'

def wall(p,x,z,w,h=3.756):
    p.box(x,h*.5,z,w,h,.172,PLASTER,WALL)
    p.box(x,.641,z+.087,w,1.282,.009,GREEN,WALL)
    p.box(x,1.286,z+.094,w,.034,.014,LEAF,PAINT)
    p.box(x,.079,z+.101,w,.157,.029,'404b42',WALL)
    p.box(x,.126,z+.118,w,.026,.018,'928467',WOOD)
    for i in range(round(13*w)):
        a=x+u(-w*.491,w*.491)
        h=u(.092,1.215)
        p.box(a,h,z+.094,u(.004,.064),u(.002,.008),.001,pick(['7b9282','788775','6a8270','596955']),WALL,(0,0,u(-.214,.22)))

def pane(p,x):
    for h in [1.096,2.495,3.247]:p.box(x,h,0,2.63,.059,.119,EDGES,METAL)
    for j in range(5):
        xp=x+(j-2)*.648
        p.box(xp,2.154,0,.054,2.219,.094,'708174',METAL)
        if j<4:
            p.box(xp+.324,1.801,.004,.644,.028,.064,LEAF,METAL)
            p.box(xp+.312,2.868,-.037,.597,.673,.049,'4c6158',METAL)
            for h in [2.618,2.763,2.909,3.056]:
                p.box(xp+.304,h,-.004,.553,.134,.013,'879080',METAL,(.623,0,0))
    for j in [-1,1]:
        p.box(x+j*.692,1.63,.063,.018,.159,.089,'646456',METAL)
        p.rod((x+j*.692,1.67,.109),(x+j*.582,1.67,.119),.011,'382d25',METAL)
    p.slab(x,1.018,.046,2.817,.083,.417,'9c977c',WALL,.014,.005)
    p.box(x,.949,.033,2.817,.062,.339,'ada585',WALL)
    # One heater and a connecting pipe under each opening.
    for j in range(17):
        p.slab(x+(j-8)*.112,.484,.164,.087,.586,.145,'9b9c85',METAL,.019,.007)
    for h in [.264,.714]:
        p.rod((x-1.35,h,.166),(x+1.35,h,.166),.027,'757964',METAL)
        p.rod((x-.921,h,.166),(x+.998,h,.166),.067,'828874',METAL)

def curtain(p,x,w,z,color,h=2.382):
    def at(i,k):
        t=i/32.; a=t*tau*6.134
        g=k/13.
        return (x+t*w+.031*cos(2.*g+i*.154)+.067*g*g+.038*sin(a*.17)*g,
                3.325-g*(h+.033*sin(i*.491+.024*k)+.028*t),
                z+.067*sin(a+g*.715)+.088*g*g+.044*sin(4.*t+3.*g))
    for i in range(32):
        for k in range(13):
            c='837256' if k==0 or k==12 or i in [0,31] else color
            if k==1 or k==11:c='947d50'
            p.add([at(i,k),at(i+1,k),at(i+1,k+1),at(i,k+1)],[(0,3,2,1)],c,FABRIC)
    for j in range(9):
        xp=x+j*w/8
        p.pipe([(xp,3.296,z),(xp,3.435,z-.022),(xp+.017,3.435,z+.039),(xp+.018,3.307,z+.026)],.01,'705b33',METAL,5)

def shell():
    p=Part("Lab")
    p.box(0.,-.076,0.,10.32,.128,11.81,'575654',WALL)
    for i in range(17):
        for j in range(19):
            x=(i-8)*.606;z=(j-9)*.603
            c=pick(['898b80','85877e','82857c','888980','908e82'])
            p.box(x,-.013,z,.603,.029,.6,c,PAINT)
            for k in range(4):
                px=x+u(-.294,.294);pz=z+u(-.298,.294)
                p.box(px,.002,pz,.003,.001,u(.006,.041),pick(['606255','a7a18e','8e8d7c']),PAINT,u(-.81,.731))
    p.box(0,3.827,0,10.43,.196,11.92,'bbb799',WALL)
    wall(p,0,-5.735,10.26)
    p.start((0,0,5.699),pi)
    wall(p,0,0,10.2)
    p.start((-5.036,0,0),pi/2)
    p.box(.0,3.482,0,11.58,.514,.181,PLASTER,WALL)
    p.box(.0,.51,0,11.58,1.02,.182,GREEN,WALL)
    p.box(.0,.056,.094,11.58,.117,.042,'44493f',WALL)
    p.rod((-5.693,3.406,.178),(5.684,3.406,.179),.016,AFT,METAL)
    for j in range(5):
        x=(j-2)*2.717
        wall(p,x,0,.142 if j in [1,2,3] else .469)
    for j in range(4):
        x=(j-1.5)*2.717
        pane(p,x)
        curtain(p,x-1.298,.52 if j%2 else .827,.241,pick(['796341','806b46','745936']))
        curtain(p,x+.925,.422,.226,'75603f',2.596)
    for j in [0,2,3]:plant(p,(j-1.5)*2.717+.382,1.069,.145,.102)
    p.start((5.021,0,.0),-pi/2)
    wall(p,0,0,11.58)
    for x in [-4.312,4.386]:
        p.slab(x,1.238,.146,1.114,2.467,.077,'4d6458',WOOD)
        for i in [-1.,1.]:
            p.box(x+i*.591,1.238,.142,.086,2.483,.151,'4c5344',WOOD)
        p.box(x,2.473,.147,1.241,.094,.153,'4c5344',WOOD)
        p.box(x,1.786,.189,.86,1.041,.031,'364744',METAL)
        for j in [-1.,1.]:
            p.box(x+j*.42,1.787,.22,.025,1.048,.06,'82734e',WOOD)
            p.box(x,1.79+.517*j,.221,.866,.035,.058,'82734e',WOOD)
        p.box(x,.638,.189,.864,.892,.021,'536b5d',WOOD)
        p.box(x,1.894,.21,.818,.036,.018,'434e42',WOOD)
        p.rod((x-.469,1.097,.194),(x-.469,1.097,.251),.019,BRASS)
        p.rod((x-.48,1.097,.264),(x-.301,1.097,.264),.018,'7d704c')
        p.box(x,2.768,.114,.719,.208,.046,'a49571',WOOD)
    for x in [-2.471,-.834,.818,2.476]:
        p.box(x,2.941,.114,1.626,.681,.036,'65756b',METAL)
        for i in range(4):
            p.box(x-.605+i*.404,2.94,.148,.363,.591,.03,'40565a',PAINT)
            p.box(x-.613+i*.404,3.194,.171,.343,.076,.017,'8c8c79',PAINT)
    p.start()
    p.box(.0,1.943,-5.595,5.977,1.884,.132,'906747',WOOD)
    p.box(0.,1.937,-5.526,5.846,1.764,.032,'284f49',PAINT)
    for i in [-1.,1.]:
        p.box(i*1.454,1.938,-5.498,.036,1.761,.037,'3b5f56',WOOD)
    p.box(0,1.031,-5.474,6.141,.096,.264,'805239',WOOD)
    for i in range(21):
        x=u(-2.93,2.927)
        p.rod((x,1.086,-5.439),(x+u(.011,.073),1.086,-5.466),.0074,pick(['c5a274','ebdfc2','b75f55']))
    for j in range(49):
        p.box(u(-2.71,2.702),u(1.19,2.764),-5.506,u(.016,.34),u(.001,.009),.003,pick(['3b5c53','486158']),PAINT,(0,0,u(-.17,.13)))
    p.slab(.0,3.221,-5.514,4.814,.452,.067,'85372d',FABRIC)
    for s in [-1.,1.]:
        p.box(s*3.512,2.551,-5.476,.364,.531,.25,'66655b',METAL)
        p.box(s*3.512,2.532,-5.345,.332,.463,.012,'4d4b3f',METAL)
        for k in range(21):p.box(s*3.511,2.333+k*.02,-5.329,.311,.006,.015,'777063',METAL)
    p.finish()

def fixtures():
    p=Part("Lamps")
    for j in [-3.922,.0,3.934]:
        p.box(0,3.586,j,9.987,.36,.188,'b7ab91',WALL)
        p.box(0,3.42,j,10.017,.046,.191,'a79f8e',WALL)
    for x in [-3.241,.0,3.241]:
        p.box(x,3.697,0,.067,.064,11.46,'948e73',PAINT)
        for j in [-4.446,-1.66,1.445,4.101]:
            y=3.241
            for side in [-1.,1.]:
                p.rod((x+side*.574,3.74,j),(x+side*.574,y,j),.0054,TOOL)
                p.box(x+.582*side,y-.056,j,.037,.113,.191,'8a8671',METAL)
                p.rod((x-.571,y-.086,j+.052*side),(x+.576,y-.086,j+.052*side),.0147,MILK if x==0 and j>0 else 'ceceb0',LAMP if j==-4.446 or j>4. else PAINT,10)
            p.slab(x,y,j,1.257,.047,.205,'998e76',METAL,.014,.004)
    for i in [-1.,1.]:
        p.rod((i*1.645,3.743,.311),(i*1.645,3.148,.311),.02,'726d59')
    for i in range(5):
        p.pipe([(4.718,.119,-4.528),(4.789,.122,-3.983),(4.832,.125,4.792),(4.569,.116,5.44),(-4.626,.087,5.454)],.0062,'3a392f',FABRIC)
    p.finish()
    p=Part("Paddles")
    p.rod((0,.042,0),(0,-.074,0),.115,'74745f',METAL,20,.082)
    p.rod((0,-.073,0),(0,-.092,0),.044,BRASS,METAL,18)
    for j in range(3):
        p.start((0,0,0),tau*j/3)
        p.slab(-.038,-.006,.334,.136,.012,.611,'46584e',METAL,.052,.002,(.018,-.226,.082))
        p.slab(.042,.002,.126,.075,.018,.138,'4a5041',METAL,.016,.003)
    p.finish()

def benches():
    p=Part('Bench')
    # A three-place melamine workbench with wood-coloured edging. Trestle
    # legs and the shared mains cable reach the wall as a single unit.
    p.slab(0,.721,.043,3.802,.047,.947,'665443',WOOD,.013,.004)
    p.slab(0,.741,.043,3.8,.012,.939,'aaad99',PAINT,.014,.002)
    p.slab(0,.716,.516,3.791,.024,.013,'89653b',WOOD)
    p.box(0,.464,-.35,3.717,.479,.024,'826842',WOOD)
    p.box(0,.579,.288,3.703,.099,.028,'674d30',WOOD)
    for j in range(4):
        x=(j-1.5)*1.24
        for s in [-1.,1.]:
            p.box(x,.38,s*.337+.021,.042,.721,.053,'65645c',METAL)
            p.box(x,.029,s*.337+.021,.054,.058,.062,'343a31',METAL)
        p.box(x,.132,.01,.031,.037,.753,'686957',METAL)
    for j in range(3):
        x=(j-1.)*1.267
        p.slab(x-.383,.749,.067,.097,.004,.168,'d1c199',PAPER,.006,.001,-.088)
        for k in range(6):p.box(x-.39+.001*k,.752,.109-.019*k,.066,.0008,.0009,RED,PAINT,-.09)
        p.box(x-.399,.749,.374,.128,.004,.088,'c2b698',PAPER,-.055)
        p.box(x-.398,.752,.352,.117,.001,.005,RED,PAINT,-.055)
        p.box(x+.197,.642,-.436,.37,.054,.086,'a0907d',PAINT)
        for k in range(3):
            shade=['767266','7e7968','6e6c5b'][k]
            dx=x+(.088+k*.107)
            p.box(dx,.64,-.471,.064,.061,.046,TOOL,PAINT)
            p.pipe([(dx,.661,-.493),(x+.125,.767,-.481),(x+.119,.808,-.381),(x+.11,.817,-.25)],.007,shade,FABRIC)
            p.pipe([(dx,.641,-.491),(dx-.012,.543,-.468),(x-.22,.415,-.466),(x-.482,.321,-.464),(x-.579,.152,-.458)],.007,TOOL,FABRIC)
    p.finish()
    p=Part("LabStool")
    p.slab(0,.429,.0,.348,.032,.323,'6e5537',WOOD,.019,.006)
    for k in range(3):p.slab(0,.446,(k-1)*.106,.346,.012,.102,pick(['886542','9c7144','926a3d']),WOOD,.009,.002)
    for s in [-1.,1.]:
        for d in [-1.,1.]:
            p.slab(.132*s,.214,.116*d,.042,.415,.043,'724f33',WOOD,.008,.002,(-.063*d,0,.061*s))
            p.rod((.13*s,.448,.117*d),(.13*s,.455,.117*d),.004,BRASS)
        p.box(.134*s,.114,.0,.037,.057,.282,'61472e',WOOD)
        p.box(.0,.226,s*.121,.302,.031,.034,'835a34',WOOD)
    p.finish()

def podium():
    p=Part("MasterDesk")
    p.start((0,.0,-4.666))
    p.slab(.0,.826,0.,3.855,.086,.966,'865e3d',WOOD,.027,.005)
    p.slab(.0,.866,0.,3.866,.02,.969,'887450',WOOD,.018,.003)
    for j in [-1.,1.]:
        x=j*1.516
        p.box(x,.409,.0,.744,.792,.834,'6c502e',WOOD)
        for i in range(3):
            p.box(x,.163+i*.252,.434,.714,.243,.058,'926340',WOOD)
            p.box(x,.184+i*.252,.482,.147,.029,.057,'4f3e30',METAL)
        for s in [-1.,1.]:
            p.box(x+.338*s,.019,.32,.057,.042,.095,TOOL,PAINT)
    p.start()
    p.box(.0,.532,-4.362,2.572,.467,.056,'795633',WOOD)
    p.box(.0,.546,-4.316,1.272,.267,.017,'967549',WOOD)
    cup(p,-.811,.882,-4.33,'c8bd9f')
    thermos(p,-1.711,.875,-4.884,RED)
    # Printer and fanfold stationery at the right corner of the desk.
    p.start((1.334,.876,-4.71),-.145)
    p.slab(0,.166,0,.69,.323,.34,'a09571',PAINT,.042,.008)
    p.slab(0,.239,.093,.68,.264,.312,'c3bc99',PAINT,.03,.012)
    p.box(0,.327,.176,.527,.106,.175,'394541',PAINT)
    p.rod((-.341,.311,.021),(.348,.311,.021),.053,'354441',PAINT,18)
    p.rod((.347,.311,.021),(.38,.311,.021),.034,'a49d87',PAINT,15)
    p.box(.288,.359,.235,.038,.021,.061,'535b54',PAINT)
    for j in range(2):p.box(.29,.37,.224+.018*j,.019,.007,.008,'ae945e',PAINT)
    p.slab(0,.421,.049,.36,.015,.422,'c9bf9f',PAPER,.006,.001,(1.47,0,0))
    for s in [-1,1]:
        for i in range(14):
            h=.311+i*.022
            p.rod((.163*s,h,.10-(h-.313)*.1),(.163*s,h,.052-(h-.313)*.1),.005,'76603d',PAPER,7)
    for j in range(8):p.box(.007,.592-j*.023,.064-j*.0003,.21+u(-.056,.063),.004,.003,'847660',PAPER)
    p.start()
    # The actual control panel is separate from the CRT, with two rows of
    # individually illuminated selection keys.
    p.slab(.443,.932,-4.426,.587,.102,.341,'364b48',METAL,.023,.006)
    p.slab(.443,.987,-4.426,.572,.02,.316,'59716b',METAL,.016,.004)
    for j in range(2):
        for i in range(12):
            x=.441+(i-5.5)*.044
            p.slab(x,1.013,-4.415+j*.058,.033,.026,.035,'cfba93' if i<9 else 'a8674c',PAINT,.004,.001)
    for i in range(6):
        p.slab(.198+i*.046,1.015,-4.512,.028,.023,.032,'b3ad92',PAINT,.004,.001)
    p.slab(.553,1.012,-4.496,.246,.017,.045,TOOL,PAINT,.005,.002)
    p.slab(-1.378,.924,-4.457,.366,.098,.279,'6b4632',PAPER,.008,.003,.074)
    p.box(-1.376,.975,-4.457,.35,.006,.263,'d1c6a9',PAPER,.074)
    for i in range(8):
        p.box(-1.373,.979,-4.535+.025*i,.297,.001,.001,'9c6648',PAINT,.074)
    for i in range(2):p.rod((-.989,.883,-4.48+i*.028),(-1.148,.883,-4.423+i*.04),.005,RED if i==0 else '28374c')
    p.finish()

def room_props():
    # Two long pigeon-hole racks at the back. Bring your own shoe covers.
    p=Part('RearWall')
    p.start((0,0,5.291),pi)
    for k in [-1.,1.]:
        x=2.59*k
        p.box(x,.532,-.196,2.751,1.063,.037,'554735',WOOD)
        for i in range(5):
            p.box(x,.041+.257*i,.018,2.745,.024,.454,'876a47',WOOD)
        for i in range(7):p.box(x+(i-3)*.454,.536,.021,.027,1.064,.414,'725139',WOOD)
        for i in range(24):
            px=x+(i%6-2.5)*.454
            py=.054+.257*(i//6)
            p.box(px,py-.013,.246,.1,.019,.002,PAPER0,PAPER)
            for j in range(2):p.box(px-.018+j*.023,py-.013,.248,.006,.012,.002,'594635',PAPER)
            if R.random()<.44:continue
            c=pick(['504637','665141','b9b197','575957','4d5462','cec9ab'])
            for s in [-1,1]:
                sx=px+s*.079+u(-.012,.016)
                z=.035+u(-.036,.041)
                p.slab(sx,py+.016,z,.121,.033,.289,'a39e84' if c!='b9b197' else '834939',PAINT,.057,.006)
                p.slab(sx,py+.047,z,.115,.057,.28,c,FABRIC,.055,.018)
                oval(p,(sx,py+.069,z-.039),(.061,.053,.091),c,FABRIC)
                p.slab(sx,py+.127,z-.066,.085,.019,.098,'433d31',FABRIC,.035,.005)
                for i in range(3):p.rod((sx-.043,py+.109-i*.011,z+i*.019),(sx+.043,py+.107-i*.011,z+i*.019),.0031,'d4c9ab',FABRIC,6)
    p.box(0,1.787,-.181,1.771,.972,.086,'765735',WOOD)
    p.box(0,1.787,-.13,1.695,.897,.039,'767767',FABRIC)
    for i in range(9):
        x=-.631+i*.157+u(-.03,.03)
        y=u(1.522,2.187)
        p.box(x,y-.086,-.104+i*.003,.228,.28,.004,pick(['baa480','b8ab86','d9c7a4']),PAPER,(0,0,u(-.17,.17)))
        p.rod((x,y,-.085),(x,y,-.074),.0091,RED)
    p.slab(.0,2.762,-.18,3.741,.441,.042,LEAF,WOOD)
    # Pair of elasticated cloth covers on the rack under the last notice.
    for i in range(2):
        x=-1.563+i*.183;z=.088+.043*i
        p.slab(x,1.099,z,.146,.066,.256,'3b4553',FABRIC,.065,.017,.17)
        oval(p,(x,1.123,z),(.067,.034,.086),'76777c',FABRIC)
        oval(p,(x,1.137,z),(.051,.024,.064),'413f3a',FABRIC)
        p.pipe([(x+.027,1.124,z+.042),(x-.04,1.123,.265),(x-.027,1.042,.261),(x-.015,.986,.269)],.004,'b1a88f',FABRIC)
    for i in range(8):
        p.box(1.737+i*.046,1.218,.018,.042,.274,.171,pick(['855448','706149','b29b77','c0b089','6d7b6a']),PAPER,(0,0,.066*(i-6)))
    plant(p,3.236,1.083,0,.148)
    p.start()
    # Sidewall: parts shelves with punched cards and disks in paper sleeves.
    p.start((4.63,0,.01),-pi/2)
    p.slab(0,.712,0.,1.641,1.411,.45,'6b6e5c',METAL)
    for i in [-1,1]:
        p.slab(i*.411,.679,.226,.781,1.271,.033,'848575',METAL)
        p.box(i*.069,.671,.249,.039,.149,.04,TOOL,METAL)
        for j in range(5):p.box(i*.398,1.041+j*.039,.25,.495,.024,.026,'626759',METAL)
    p.box(.095,1.514,-.024,.414,.179,.302,'957851',PAPER)
    for i in range(13):p.box(-.089+i*.031,1.607+u(0,.035),-.024,.03,.181,.245,pick(['534234','946244','c2bc9e','935748']),PAPER)
    for i in range(14):p.box(-.457,1.427+.009*i,.039,.353,.009,.219,pick(['a8997e','c9bf98','817265']),PAPER,u(-.21,.21))
    p.box(.063,2.175,-.244,.89,.93,.013,PAPER0,PAPER)
    for j in range(22):p.box(.069,1.813+j*.033,-.232,.811,.003,.006,'968361',PAPER)
    p.start()
    p.finish()
    p=Part("Floppy")
    p.slab(0,.002,.0,.092,.0035,.094,'364955',PAINT,.004,.0009)
    p.box(.003,.0039,-.027,.047,.001,.036,'969680',METAL)
    p.box(.015,.0045,-.026,.011,.001,.031,'1d2625',METAL)
    p.box(-.0,.0045,.015,.078,.001,.048,'d2c49b',PAPER)
    for i in range(4):p.box(-.0,.0053,.003+i*.011,.074,.0008,.0022 if i==0 else .0007,'a46550' if i==0 else '7b796a',PAPER)
    for s in [1.,-1.]:p.box(s*.041,.004,.041,.004,.001,.007,TOOL)
    p.finish()
    p=Part("HalfMoon")
    p.rod((0,0,.0),(0,0,.019),.263,'683f2e',WOOD,39)
    p.rod((0,0,.021),(0,0,.023),.238,PAPER0,PAPER,39)
    for j in range(60):
        a=j*tau/60
        p.box(.211*sin(a),.211*cos(a),.027,.008 if j%5 else .017,.017 if j%5 else .034,.004,'433e31',PAINT,(0,0,-a))
    p.rod((.0,.0,.031),(.073,.106,.032),.013,'433e32',PAINT)
    p.rod((.0,.0,.041),(.183,.001,.042),.008,'483b30',PAINT)
    p.rod((.0,.0,.041),(.0,.0,.048),.019,'9e482f',METAL)
    p.finish()

def outside():
    # This is upstairs. The last warm squares of the blocks opposite match
    # the two lit windows in the children's program.
    p=Part("Opposite")
    p.box(-11.,-3.871,0.,27.,.13,71.,'786b53',ROAD)
    p.box(-11.,-3.776,0.,2.571,.081,69.,'847961',ROAD)
    for k in range(4):
        z=(k-1.5)*13.449
        p.start((-19.+u(-.9,.85),-3.831,z),pi/2)
        floors=pick([3,4])
        p.box(.0,floors*1.52,-2.,13.292,floors*3.04,4.,pick(['937462','ab876b','b4a58a','9b7d63']),WALL)
        for n in range(floors):
            for j in range(6):
                x=(j-2.5)*2.158
                h=n*3.04+1.831
                p.box(x,h,.076,1.676,1.777,.2,'706550',METAL)
                p.box(x,h,.18,1.515,1.582,.037,pick(['354644','48534e','676460','afa377']),PAINT)
                for i in [-.272,.272]:p.box(x+i,h,.218,.035,1.623,.074,'7d755e',METAL)
                p.box(x,h+.27,.204,1.581,.037,.04,'6b634f',METAL)
                p.box(x,h-.859,.19,1.707,.078,.292,'afa18b',WALL)
                if (j+n+k)%3==1:
                    p.rod((x-.769,h-.083,.746),(x+.717,h-.083,.746),.029,'574735')
                    for q in range(3):
                        p.box(x-.393+.379*q,h-.451,.735,.332,.736,.045,pick(['7a5848','a19483','454d4b']),FABRIC)
        p.box(.0,floors*3.04+.03,-1.818,13.362,.121,4.783,'766d5d',WALL)
    for j in range(8):locust(p,(-8.+u(-1.,.668),-3.826,(j-3.51)*3.768),27+j)
    p.start()
    for j in range(3):
        z=-9.36+j*9.541
        p.rod((-12.,-3.852,z),(-12.,4.211,z),.161,'7f7f6d',WALL,10,.087)
        p.box(-12.,3.952,z,2.311,.081,.092,'6e5842',WOOD)
        if j==2:break
        for i in range(3):wire(p,(-12.712+i*.653,3.967,z),(-12.712+i*.653,3.967,z+9.541),.239)
    p.finish()

if __name__=='__main__':
    clear()
    shell()
    fixtures()
    benches()
    podium()
    room_props()
    outside()
    cathode.build()
    output("TerminalRoom07",(.113,1.58,4.55),(.0,1.5,-3.24))
