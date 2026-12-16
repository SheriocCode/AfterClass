"""The other side of the red gate. World coordinates match NorthLane06.
The rollers, dough, leaves and little hen all have separate pivots.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval, blade
from north_window import lathe, cup, brass_ring, wire, thermos, plant
from town_strip import table, bench
from august_house import brick

rnd=Random(7262001)
u,pick=rnd.uniform,rnd.choice
iron='474942'
ink='433931'
tin='818580'
red='883b2e'
sky='4d7680'
cream='e2dbc1'
almond='b39062'
straw='d2ac63'
clay='98654d'
pine='826044'
willow='69513a'
blue='345661'
enamel='d6d4b6'
towel='7d9c93'
flour='ebdcb6'
reed=['ae8956','d2b575','c39f63','85603a','a98054']
peel=['61302a','963b2d','734031','a14435','562f2c']
stairs=['8d7861','928671','9b8d79','9d8e7e','a2886b','938572']
gate=-7.341
press=(9.647,0,-7.41)
shaft=(.0,1.093,.07)
pail=(5.716,.469,-10.482)

def door():
    for s,name in [(-1,'RedLeafN'),(1,'RedLeafS')]:
        p=Part(name)
        p.box(.0,1.059,-s*.494,.073,2.074,.986,red,METAL)
        for k in range(5):
            z=-s*(.107+.194*k)
            p.box(.0,1.058,z,.098,2.03,.023,'a04c37',METAL)
            for j in range(6):
                p.box(-.038,u(.108,1.946),z+.081*u(-1,1),.009,u(.032,.166),u(.015,.081),pick(peel),METAL)
        for z in [-s*.954,-s*.044]:
            p.box(0,1.069,z,.107,2.083,.076,'723426',METAL)
        for y in [.078,1.113,2.053]:
            p.box(.0,y,-s*.497,.127,.084,.985,'73392b',METAL)
            p.rod((.0,y-.073,0),(.0,y+.084,0),.033,iron,METAL)
            for z in [-s*.12,-s*.862]:
                p.rod((-.076,y,z),(.075,y,z),.015,iron,METAL)
        p.box(-.066,1.111,-s*.846,.033,.179,.127,iron,METAL)
        p.pipe([(-.097,1.112+.09*cos(t*tau/17),-s*(.846+.076*sin(t*tau/17))) for t in range(17)],.013,'8d7551',METAL,7,True)
        p.rod((-.132,1.19,-s*.846),(-.017,1.19,-s*.846),.019,iron)
        p.finish((2.402,.0,gate+s*.994))
    p=Part('Threshold')
    p.box(2.45,.007,gate,.586,.053,2.15,'9d9683',ROAD)
    for s in [-1,1]:
        z=gate+1.143*s
        p.box(2.542,1.079,z,.53,2.152,.295,'74574a',WALL)
        for k in range(10):p.box(2.273,.14+.207*k,z,.028,.013,.292,'b19a80',WALL)
        p.box(2.253,1.175,z,.023,1.646,.176,'b94429',PAPER)
        for q in range(4):p.box(2.243,.401+.507*q,z-.083,.012,.028,.027,'8e3929',PAPER,(.352*q,0,0))
        p.box(2.543,2.14,z,.654,.142,.442,'62594d',WALL)
    p.box(2.354,1.804,gate+1.553,.231,.248,.298,'917057',WOOD)
    p.box(2.229,1.804,gate+1.553,.021,.239,.308,'305466',METAL)
    for s in [-1,1]:
        p.box(2.215,1.804+s*.108,gate+1.553,.006,.006,.282,cream,METAL)
        p.box(2.215,1.804,gate+1.553+s*.142,.006,.218,.006,cream,METAL)
    p.box(2.528,2.24,gate,.592,.219,2.573,willow,WOOD)
    p.box(2.541,2.38,gate,.912,.15,2.943,'605e53',WALL)
    for k in range(22):p.rod((2.03,2.37,gate-1.35+k*.128),(3.03,2.39,gate-1.35+k*.128),.065,'6c6656',WALL)
    p.finish()

def courtyard():
    p=Part('Paving')
    p.box(7.037,-.111,-8.218,8.985,.218,9.44,'97836a',ROAD)
    for j in range(20):
        for i in range(14):
            x=2.835+i*.615+(j%2)*.305
            z=-3.88-j*.45
            if (z< -9.169 and x<4.223) or (z> -5.804 and x<7.135):continue
            p.box(x,u(-.025,-.018),z,.599,.047,.441,pick(stairs),ROAD,(0,u(-.013,.013),0))
    for j in range(133):
        x=u(3.011,11.139)
        z=u(-12.438,-3.833)
        if 4.9<x<8.72 and -9.585<z< -6.881:continue
        p.slab(x,.01,z,u(.027,.122),.011,u(.015,.062),pick(reed if z> -6.318 else stairs),ROAD,.007,.002,u(-pi,pi),1)
    for z,angle in [(-3.549,pi),(-12.824,0.)]:
        p.start((6.97,0,z),angle)
        brick(p,0,0,0,8.823,1.819,.247,'8b6047')
        p.box(0,1.859,.0,8.929,.138,.372,'675f56',WALL)
        for i in range(34):
            p.box(-4.211+i*.251,1.939,0,.24,.066,.379,pick(['74574a','796357','7c6552']),WALL)
    p.start()
    # A low awning against the existing porcelain tiled building.
    for z in [-5.289,-9.86]:
        p.rod((8.759,.0,z),(8.759,2.656,z),.071,willow,WOOD)
        p.rod((8.759,2.542,z),(11.425,2.997,z),.069,willow,WOOD)
        p.rod((8.779,2.05,z),(9.457,2.654,z),.053,pine,WOOD)
        p.rod((8.759,.0,z),(8.759,.31,z),.134,'766856',ROAD)
    p.rod((8.776,2.58,-5.084),(8.776,2.58,-10.096),.091,willow,WOOD)
    for k in range(17):
        z=-5.19-k*.296
        p.box(9.93,2.856,z,3.235,.048,.293,pick(['8c835d','988e6c','a19475','978663']),WOOD,(0,0,.163))
        p.rod((8.333,2.599,z),(11.573,3.138,z),.034,'867852',WOOD)
    wire(p,(5.029,3.331,-12.608),(10.734,2.953,-7.639),.327)
    wire(p,(10.793,2.964,-7.861),(4.463,3.011,-3.943),.426)
    p.rod((10.041,2.808,-7.263),(10.041,2.253,-7.263),.009,ink,METAL)
    lathe(p,10.041,2.231,-7.263,[(0,.177),(.052,.064),(.133,.043),(.163,.039)],blue,METAL)
    oval(p,(10.041,2.2,-7.263),(.062,.069,.062),'ead694',LAMP)
    p.box(11.295,1.901,-7.397,.026,.276,1.056,'c5b391',PAPER)
    p.box(11.299,1.899,-7.397,.02,.296,1.097,willow,WOOD)
    p.finish()

def mill():
    # Cast body with a walnut handle. Local +x points south down the table.
    p=Part('Sieve').start(press,-pi/2)
    table(p,0,.0,2.81,.917,.747,'74492f','ad8155')
    for k in range(4):p.box(.0,.748,.176*k-.345,2.81,.009,.005,'895a39',WOOD)
    for s in [-1,1]:
        p.slab(.224*s,.785,.0,.12,.068,.44,blue,METAL,.032,.007)
        p.box(.207*s,.922,-.048,.056,.246,.239,sky,METAL)
        for y in [1.083,1.102]:
            p.rod((.164*s,y,.031),(.257*s,y,.031),.153,blue,METAL,24)
        p.rod((.243*s,1.094,.071),(.277*s,1.094,.071),.063,'9d7951',METAL,16)
        p.rod((.225*s,1.075,-.039),(.267*s,1.075,-.039),.039,'887767',METAL,12)
        p.rod((.207*s,1.094,-.22),(.207*s,1.094,.228),.021,iron,METAL)
        p.rod((.207*s,1.094,-.256),(.207*s,1.094,-.217),.036,tin,METAL,11)
        for i in [-1,1]:
            p.rod((.235*s,.808,.156*i),(.235*s,.837,.156*i),.019,iron,METAL,6)
    for z in [-.055,.07]:
        p.rod((-.184,1.093,z),(.19,1.093,z),.062,'978e7b',METAL,24)
    for k in range(18):
        p.rod((-.159+.018*k,1.093,.07),(-.149+.018*k,1.093,.07),.068,'b3ab92',METAL,16)
    p.rod((-.246,.917,-.118),(.23,.917,-.118),.017,iron,METAL)
    p.slab(0,.763,.097,.378,.021,.623,'c6ac77',WOOD,.036,.004)
    p.box(0,.996,.044,.346,.028,.044,'cbc5ae',METAL)
    lathe(p,-.558,.753,-.023,[(0,.107),(.041,.137),(.131,.181),(.14,.18),(.131,.168),(.009,.098)],cream,PAINT,24)
    brass_ring(p,(-.558,.886,-.023),.178,.007,blue)
    oval(p,(-.558,.846,-.023),(.158,.068,.158),'f4e6c4',PAPER,n=15,rough=.04)
    p.rod((-.69,.861,.058),(-.799,1.059,.157),.014,pine,WOOD)
    p.slab(-.902,.765,.218,.665,.032,.389,'ba996c',WOOD,.031)
    for i in range(3):
        p.slab(-.98+.02*i,.796+.031*i,.216,.382,.033,.157,flour,PAINT,.031,.008,.061*i)
    p.rod((-.957,.792,-.41),(-1.081,.792,-.006),.031,pine,WOOD,12)
    for i in range(46):
        x=u(-1.136,.372)
        z=u(-.304,.398)
        p.box(x,.754,z,u(.005,.067),.01,u(.006,.026),pick(['dfc997','ceb789','d2bb8f']),PAPER,u(-pi,pi))
    thermos(p,1.147,.751,-.243,'a44e40')
    cup(p,1.198,.754,.197,enamel)
    cup(p,1.04,.754,.135,'97aba2')
    p.slab(.831,.758,.0,.196,.015,.621,'cec49e',FABRIC,.009)
    for k in range(3):p.box(.759+.014*k,.77,.0,.007,.006,.593,sky,FABRIC)
    p.finish()
    p=Part('WoodenCrank').start((0,0,0),-pi/2)
    p.rod((.249,0,0),(.307,0,0),.033,'775b3f',METAL,10)
    p.rod((.301,0,0),(.362,.171,-.012),.021,tin,METAL,8)
    p.rod((.351,.175,-.012),(.54,.175,-.012),.014,iron,METAL,8)
    p.rod((.385,.175,-.012),(.512,.175,-.012),.029,'b67940',WOOD,15,.031)
    for x in [.384,.511]:
        p.rod((x,.175,-.012),(x+.009,.175,-.012),.031,'624533',WOOD,12)
    p.finish((press[0]-shaft[2],shaft[1],press[2]))
    p=Part('DoughSheet')
    p.slab(0,.175,0,.025,.35,.306,flour,PAINT,.012,.004)
    p.finish((press[0]-.006,1.131,press[2]))
    p=Part('Silk')
    for i in range(18):
        k=(i-8.5)*.017
        q=u(.271,.301)
        p.pipe([(-.046*t-.013*sin(t*6+i),-q*t,k*(1.+t*.066)) for t in [0,.32,.65,1]],.0067,pick([flour,'e3ca92','eddbb3','e7cea0']),PAPER,5)
    p.finish((press[0],1.076,press[2]))

def clothesline():
    p=Part('FlouredRack')
    for x in [7.451,10.966]:
        for s in [-1,1]:
            p.rod((x,.02,-11.764+.522*s),(x,1.647,-11.764-.049*s),.043,willow,WOOD)
        p.rod((x,.832,-11.964),(x,.832,-11.564),.034,almond,WOOD)
        p.rod((x,.019,-11.764),(x+(.676 if x<9 else -.676),1.478,-11.764),.027,pine,WOOD)
    p.rod((7.192,1.557,-11.764),(11.243,1.557,-11.764),.038,almond,WOOD,11)
    for x,y,z,colour in [(7.678,1.532,-11.698,cream),(10.747,1.513,-11.688,towel)]:
        p.box(x,y-.225,z,.243,.559,.024,colour,FABRIC)
        for k in range(3):p.box(x,y-.437+.021*k,z+.014,.243,.008,.011,red,FABRIC)
        p.box(x,y+.049,z,.04,.127,.053,pine,WOOD)
    for i in range(3):
        x=8.264+i*.939
        p.box(x,1.713,-11.764,.29,.178,.019,willow,WOOD)
        p.rod((x,1.64,-11.781),(x,1.534,-11.781),.013,almond,WOOD)
    p.finish()
    for i in range(3):
        p=Part('Sheaf'+str(i))
        for j in range(26):
            x=(j-12.5)*.028
            k=u(-.009,.009)
            h=u(.564,.834)
            p.pipe([(x+u(-.029,.029),-h,.049+k),(x,-.242,.052+k),(x,.012,.045+k),(x,.051,0),
                    (x,.023,-.048+k),(x+.024,-h*.94,-.068+k)],.009,pick([flour,'ebd397','ebdbb7','e2c894']),PAPER,5)
        p.finish((8.302+i*.926,1.565,-11.764))

def well():
    p=Part('YardWell').start((5.677,0,-11.824))
    lathe(p,0,0,0,[(0,.623),(.45,.601),(.488,.678),(.6,.678),(.615,.486),(-.064,.46)],'756c58',ROAD,24)
    for k in range(15):
        a=tau*k/15.
        p.box(sin(a)*.57,.603,cos(a)*.57,.233,.136,.254,pick(stairs),ROAD,a)
    # Half the cover was used to keep the bright wash tub off the ground.
    for i in range(6):
        p.box(0,.707,.079+i*.093,.936-i*.062,.066,.09,pick([pine,'8b7353','656454']),WOOD)
    p.rod((0,-.019,0),(0,.022,0),.544,'284034',ROAD,22)
    for s in [-1,1]:
        p.rod((.881*s,0,0),(.881*s,2.219,0),.084,willow,WOOD)
        p.rod((.881*s,1.635,0),(.394*s,2.193,0),.051,pine,WOOD)
    p.rod((-1.171,1.541,0),(1.042,1.541,0),.092,pine,WOOD,12)
    p.rod((-1.193,1.548,.0),(-1.193,1.294,-.188),.021,iron,METAL)
    p.rod((-1.206,1.294,-.188),(-1.452,1.294,-.188),.031,pine,WOOD)
    for j in range(9):
        p.rod((-.138+.033*j,1.542,0),(-.108+.033*j,1.542,0),.121,pick(reed),FABRIC,12)
    p.rod((.136,1.538,-.117),(.136,.029,-.117),.014,'a08050',FABRIC)
    p.box(0,2.274,0,2.433,.106,1.332,'5c6862',METAL,(-.12,0,0))
    for j in range(13):
        p.rod((-1.165+j*.19,2.226,-.654),(-1.165+j*.19,2.389,.661),.032,'6a7066',METAL)
    p.pipe([(-.208,.1,-.212),(-.285,.848,-.159),(-.496,.991,-.066),(-.763,.901,.232),
            (-.809,.094,.638),(-.794,.041,1.022),(-.55,.04,1.389),(-.37,.357,1.414),
            (-.342,.742,1.332),(-.254,.796,1.295),(-.156,.793,1.306),(-.119,.751,1.306)],.029,'2e322e',PAINT)
    p.rod((-.213,.781,1.289),(-.204,.804,1.329),.05,iron,METAL)
    p.box(-.219,.837,1.323,.141,.038,.053,red,METAL,.45)
    p.start()
    table(p,pail[0],pail[2],.833,.677,pail[1],'6c5034','876648')
    p.start(pail)
    lathe(p,0,0,0,[(0,.175),(.021,.211),(.055,.221),(.145,.282),(.156,.311),(.169,.309),(.173,.296),(.161,.288),(.15,.271),(.039,.205),(.009,.2),(.009,0)],enamel,PAINT,48)
    brass_ring(p,(0,.171,0),.302,.011,blue,METAL,48)
    brass_ring(p,(0,.117,0),.269,.007,'7d9288',METAL,36)
    for i in range(4):
        a=.47+i*1.571
        p.rod((.302*sin(a),.168,.302*cos(a)),(.304*sin(a+.113),.165,.304*cos(a+.113)),.011,'775c46',METAL,6)
    p.rod((0,.016,0),(0,.103,0),.238,'98b4a4',PAINT,44)
    p.start((3.384,.034,-11.273))
    p.box(.01,.154,0,1.19,.315,2.381,'645641',ROAD)
    for s in [-1,1]:p.box(s*.588,.241,0,.099,.441,2.476,'917661',WALL)
    for z in [-1.178,.0,1.173]:p.box(0,.204,z,1.217,.399,.11,'806358',WALL)
    p.rod((.512,0.,-.782),(.512,3.42,-1.339),.051,willow,WOOD)
    for i in range(19):
        x=u(-.406,.45); z=u(-1.02,1.056)
        for k in range(7):
            blade(p,(x,.282,z),u(-pi,pi),u(.042,.117),u(.138,.36),u(.117,.377),u(.059,.24),pick(['5b703c','6c812f','788543','809249','556435']))
        if i%3==0:oval(p,(x+.085,.417,z+.1),(.146,.138,.161),'d29646',PAINT,n=10,rough=.13)
    p.finish()

def stable():
    p=Part('WheatBed').start((4.998,.0,-4.093),pi)
    p.box(0,.184,0,3.742,.328,.78,pine,WOOD)
    for s in [-1,1]:
        p.box(s*1.892,.878,-.132,.147,1.89,1.027,'86604b',WALL)
        p.rod((s*1.853,0,1.125),(s*1.853,2.427,1.125),.075,'675039',WOOD)
        p.rod((s*1.853,.53,.017),(s*1.853,.58,1.145),.063,pine,WOOD)
        p.rod((s*1.853,1.004,.017),(s*1.853,.957,1.145),.067,pine,WOOD)
        p.rod((s*1.853,2.469,-.711),(s*1.853,2.318,1.683),.096,willow,WOOD)
    p.rod((-1.992,2.314,1.157),(1.992,2.314,1.157),.079,willow,WOOD)
    for i in range(14):
        p.box(-1.967+i*.303,2.449,.41,.3,.114,2.439,pick(['64685a','676153','746958','736a60']),WOOD,(.077,0,0))
    for x in [-1.54,-1.22,-.95,-.394,.722,1.016,1.343,1.594]:
        p.rod((x,.306,-.156),(x,2.48,-.156),.044,'70573b',WOOD)
    for x in [-1.367,-.767,-.119,.556,1.214]:
        oval(p,(x,.44,0),(.5,.218,u(.308,.435)),pick(reed),WOOD,n=8,h=4,rough=.186)
    for i in range(201):
        x=u(-1.617,1.617)
        y=u(.42,.693)
        z=u(.22,.44)
        p.rod((x,y,z),(x+u(-.31,.32),y+u(-.161,.129),z+u(.02,.111)),u(.004,.015),pick(reed),WOOD,4)
    for i in range(78):
        x=u(-1.583,1.53)
        z=u(.49,1.895)
        p.rod((x,.012,z),(x+u(-.213,.265),.017,z+u(-.095,.111)),.009,pick(reed),WOOD,4)
    # A folded leather harness and an iron tie ring.
    for s in [-1,1]:
        p.pipe([(-.789+.091*s+.248*cos(a*tau/19),1.407+.469*sin(a*tau/19),.082) for a in range(19)],.035,'543729',WOOD,8,True)
    p.box(-.796,1.8,.016,.097,.144,.258,willow,WOOD)
    p.rod((1.856,1.201,1.12),(1.843,1.205,1.282),.017,iron,METAL)
    p.pipe([(1.849+.093*sin(t*tau/14),1.118+.091*cos(t*tau/14),1.243) for t in range(14)],.014,iron,METAL,6,True)
    p.rod((1.361,2.376,-.148),(1.246,3.028,.014),.062,willow,WOOD)
    p.start((4.407,.558,-4.528))
    lathe(p,0,0,0,[(-.043,.18),(.102,.336),(.114,.288),(.031,.13),(.028,.0)],'a47f44',WOOD)
    for k in range(6):brass_ring(p,(0,.108-u(.0,.046),0),u(.235,.35),.016,pick(reed),WOOD,16)
    for x,z in [(-.097,.036),(.0,-.067),(.094,.027)]:
        oval(p,(x,.096,z),(.049,.071,.047),'e6cb96',PAINT,(0,0,.574),n=11,h=6)
    p.start((6.781,.0,-5.991))
    lathe(p,.0,0,.0,[(0,.132),(.081,.163),(.284,.153),(.302,.141),(.271,.126),(.045,.12)],blue,METAL)
    oval(p,(.0,.267,.0),(.136,.042,.136),'d1ac60',PAPER,n=10)
    brass_ring(p,(0,.298,0),.148,.009,ink)
    for k in range(21):
        x=u(-.21,.196)
        oval(p,(x,.018,u(-.244,.263)),(.011,.009,.021),pick(reed),PAINT,n=5,h=3)
    p.finish()

def poultry():
    p=Part('WheatHen')
    oval(p,(0,.219,0),(.134,.145,.196),'b47c3e',PAINT,n=14,h=8)
    for s in [-1,1]:
        oval(p,(s*.083,.214,-.053),(.071,.097,.154),'864027',PAINT,(-.138,.157*s,0),n=11,h=5)
        for k in range(4):
            oval(p,(s*(.126-.011*k),.167+k*.032,-.096),(.027,.025,.084),pick(reed),PAINT,(-.421,.117*s,0),n=7,h=4)
    for k in range(7):
        oval(p,((k-3)*.026,.327,-.151),(.028,.048,.135),pick(['382d22','454136','593728']),PAINT,(.817,.201*(k-3),0),n=8,h=4)
    p.finish((5.219,.0,-5.497))
    p=Part('Crown')
    oval(p,(0,.052,.001),(.084,.131,.087),'c88843',PAINT,(.411,0,0),n=12,h=6)
    oval(p,(0,.148,.057),(.068,.08,.078),'cd8a43',PAINT,n=12,h=6)
    for s in [-1,1]:
        oval(p,(s*.059,.166,.085),(.014,.012,.012),'211c10')
        oval(p,(s*.064,.17,.091),(.006,.004,.005),cream)
        oval(p,(s*.023,.082,.137),(.015,.034,.019),'9a3921')
    p.rod((0,.139,.104),(0,.126,.191),.028,'d99e39',PAINT,7,.004)
    for i in range(3):
        oval(p,(0,.215,.011+.035*i),(.013,.04+.008*i,.024),'b63a23',PAINT,(-.328,0,0))
    p.finish((5.219,.274,-5.351))
    for s,name in [(-1,"FootL"),(1,"FootR")]:
        p=Part(name)
        p.rod((0,.158,-.018),(0,.021,.009),.011,'b68334',PAINT)
        for k in [-1,0,1]:
            p.rod((0,.023,.009),(.031*k,.011,.069),.007,'b98a36',PAINT,6,.004)
        p.finish((5.219+s*.061,0,-5.497))
    p=Part('Pullet')
    oval(p,(0,.073,0),(.059,.061,.081),'deab52',PAINT,n=12,h=7)
    oval(p,(0,.13,.062),(.043,.046,.043),'f3d37b',PAINT,n=10,h=6)
    for s in [-1,1]:
        oval(p,(s*.036,.132,.087),(.008,.009,.008),ink)
        p.rod((s*.02,.058,0),(s*.021,.009,.0),.006,'b38335',PAINT)
    p.rod((0,.122,.091),(0,.117,.125),.013,'ba7230',PAINT,7,.002)
    p.finish((5.016,.0,-5.711))
    p=Part('Handful')
    for k in range(40):
        x=u(-.116,.125); z=u(-.087,.088)
        oval(p,(x,.021,z),(.012,.009,.019),pick([cream,straw,'e7be74']),PAPER,n=5,h=3)
    p.finish((5.513,0,-6.126))

def pool():
    # The body is slightly curved. The antennae break up the reflection.
    p=Part('GlassShrimp')
    for i in range(6):
        f=i/6
        oval(p,(.003*f*f,0,.016-.006*i),(.0058-.003*f,.0048-.002*f,.0095-.006*f),'657561' if i%2 else '829783',PAINT,.18*f,n=8,h=5)
        if i>0:
            for s in [-1,1]:
                p.rod((.003*s,.0,.015-.006*i),(.008*s,-.003,.01-.006*i),.0007,'536253',PAINT,5,.00042)
    for s in [-1,1]:
        oval(p,(.004*s,.003,.02),(.0016,.0015,.0017),'34342e')
        p.pipe([(.002*s,.002,.021),(.006*s,.001,.031),(.014*s,.002,.038)],.00053,'445444',PAINT,4)
        oval(p,(.002+s*.002,0,-.019),(.0023,.0018,.005),'72816c',PAINT,-s*.392)
    p.finish((pail[0],pail[1]+.11,pail[2]))
    p=Part('SlottedSpoon')
    lathe(p,0,0,0,[(.0,.0),(.001,.032),(.01,.052),(.022,.062),(.023,.06),(.011,.05),(.004,.03),(.004,0)],'dad2a9',PAINT,32)
    brass_ring(p,(0,.022,0),.061,.0018,'557584',METAL,32)
    for k in range(7):
        a=tau*k/7
        p.rod((.022*sin(a),.002,.022*cos(a)),(.022*sin(a),.005,.022*cos(a)),.0028,'718a82',PAINT,6)
    p.pipe([(.031,.014,.035),(.057,.038,.079),(.229,.094,.298)],.007,'716657',METAL)
    p.rod((.092,.047,.123),(.248,.096,.324),.014,'8d633d',WOOD,10,.019)
    p.finish((pail[0]+.145,pail[1]+.109,pail[2]-.068))
    p=Part('Rings')
    brass_ring(p,(0,0,0),.1,.00161,'dce2c8',PAPER,40)
    brass_ring(p,(0,0,0),.078,.00112,'bbcfbc',PAPER,40)
    p.finish((pail[0],pail[1]+.11,pail[2]))
    p=Part('WellWater')
    p.rod((0,-.001,0),(0,.0,0),.241,'93ac99',PAINT,48)
    p.finish((pail[0],pail[1]+.105,pail[2]))
    p=Part('InWater')
    for i in range(7):
        z=u(-.17,.17); x=u(-.107,.11)
        p.rod((x,.0,z),(x+.033,.0,z+.01),.00244,'969457',PAPER,5,.0013)
    for k in range(8):
        a=.76*k+.23
        p.rod((.222*sin(a),0,.222*cos(a)),(.222*sin(a+.055),.001,.222*cos(a+.055)),.0011,'cfd7bf',PAPER,6)
    p.finish((pail[0],pail[1]+.104,pail[2]))

def sour():
    p=Part('Laundry')
    p.start((9.633,0,-4.221),pi)
    bench(p,.0,.0,2.664)
    for s in [-1,1]:
        x=s*.994
        p.rod((x,0,0),(x,2.145,.019),.049,pine,WOOD)
    p.rod((-1.581,2.162,.0),(1.357,2.178,.0),.039,pine,WOOD)
    for i,c in enumerate([sky,'af5c44',enamel]):
        x=-.73+.632*i
        for j in range(8):
            p.box(x+.064*j,1.609+.013*cos(1.482*j),.044+.016*sin(2.367*j),.068,1.199,.038,c,FABRIC,(.022,.13*cos(j*1.34),0))
            p.box(x+.064*j,1.077+.013*cos(1.482*j),.079+.016*sin(2.367*j),.067,.033,.015,'bdac88',FABRIC)
        for j in range(2):p.box(x+j*.381,2.21,.041,.035,.123,.049,almond,WOOD,.178)
    for i in range(3):
        plant(p,-.821+i*.863,.467,.071,u(.103,.161))
    p.finish()

if __name__=='__main__':
    clear()
    door()
    courtyard()
    mill()
    clothesline()
    well()
    stable()
    poultry()
    pool()
    sour()
    output("MillYard08",(3.681,1.55,-7.303),(8.753,1.101,-8.094))
