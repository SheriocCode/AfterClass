"""Under the painted tin sign opposite the lunch room. The two movements,
their weights and the alarm pin are all meshes in Godot coordinates (metres).
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from clockface import wheel,hoop,finger,scale,movement
from north_window import cup,thermos,plant,wire,lathe
from seeds import oval
from lanes import locust,road_bike,tricycle

rng=Random(9237)
u=rng.uniform
pick=rng.choice
INK='233131'
WOODEN='6d4931'
WARM='985d37'
LEAF='325c56'
TAN='c4a471'
BUTTER='e9d7a9'
REAM='cbbd99'
GOLD='c99a4e'
RED='a43a26'
RUST='6f301f'
BRASS='927043'
iron='3a413e'
SNOW='d8c9a7'
LENGTH=.247
PIVOT=1.324
AXIS=-1.052
LEVEL=1.531
CENTER=.303

def soft(p,x,y,z,w,h,d,c,tag=WOOD,r=.022,b=.004):
    p.slab(x,y,z,w,d,h,c,tag,r,b,(pi/2,0,0),3)

def cog(name,x,y,z,r,teeth,spokes):
    p=Part(name)
    hoop(p,0,0,0,r-.003,.0063,BRASS,METAL,teeth*2)
    hoop(p,0,0,.0031,r-.003,.00236,GOLD,METAL,teeth*2)
    for i in range(teeth):
        a=i*tau/teeth
        p.box(sin(a)*r,cos(a)*r,0,r*2.76/teeth,.013,.008,GOLD,METAL,(0,0,-a))
    for i in range(spokes):
        a=i*tau/spokes
        p.box(sin(a)*r*.46,cos(a)*r*.46,0,.0076,r*.92,.0074,GOLD,METAL,(0,0,-a))
    wheel(p,0,0,0,.017,.016,BRASS)
    wheel(p,0,0,.0083,.0081,.0061,iron,METAL,10)
    p.box(.0,.0,.012,.012,.0021,.001,'bcad86',METAL,(0,0,.27))
    p.finish((x,y,z))

def regulator():
    p=Part('Brackets')
    for i in [-1,1]:
        x=i*CENTER
        p.slab(x,.9,-1.225,.491,.048,.319,'624631',WOOD,.024,.004)
        soft(p,x,1.246,-1.345,.424,.688,.082,'47352b',WOOD,.056)
        soft(p,x,1.123,-1.286,.379,.362,.028,'2b302c' if i>0 else '233835')
        p.box(x,.96,-1.255,.33,.012,.074,WOODEN,WOOD)
        for j in [-1,1]:
            p.rod((x+j*.197,.92,-1.208),(x+j*.197,1.427,-1.208),.017,'896345',WOOD)
            for yy in [.962,1.238,1.31]:
                p.rod((x+j*.197,yy,-1.208),(x+j*.197,yy+.013,-1.208),.022,BRASS)
        p.box(x,1.342,-1.167,.37,.084,.108,'423628',WOOD)
        p.box(x,PIVOT+.013,-1.121,.063,.068,.114,BRASS,METAL)
        if i<0:
            soft(p,x,LEVEL-.003,-1.204,.441,.435,.172,'562e25',WOOD,.047)
            soft(p,x,LEVEL-.003,-1.114,.421,.417,.027,'885038',WOOD,.046)
        movement(p,x,LEVEL,-1.055,'Clock' if i>0 else 'RegHour',
                 'Minute' if i>0 else 'RegMinute','Alarm' if i>0 else 'Stop',i>0)
        # The two rods swing about their own hinge, isolated from the chains.
        rod=Part('Stick' if i>0 else 'Leader')
        rod.box(.0,-.166,0,.011,.332,.01,TAN if i>0 else BRASS,METAL)
        rod.box(-.003,-.151,.0051,.003,.293,.003,BRASS,METAL)
        rod.box(.0,-.328,0,.016,.021,.017,BRASS,METAL)
        wheel(rod,0,.0,0,.017,.022,iron)
        wheel(rod,0,.0,.01,.011,.012,GOLD)
        rod.finish((x,PIVOT,AXIS))
        bob=Part('Weight' if i>0 else 'Master')
        wheel(bob,0,0,.0,.052,.019,BRASS)
        wheel(bob,0,0,.009,.046,.013,GOLD if i>0 else '81a79b')
        wheel(bob,0,0,.014,.037,.011,'b78436' if i>0 else LEAF)
        hoop(bob,0,0,.02,.026,.0018,'e2c783' if i>0 else '97b3aa',METAL,24)
        wheel(bob,0,0,.023,.012,.009,TAN,METAL,16)
        bob.box(0,0,.028,.015,.0024,.003,iron,METAL,(0,0,.31))
        bob.rod((0,-.063,0),(0,-.051,0),.013,TAN)
        bob.finish((x,PIVOT-(.173 if i>0 else LENGTH),AXIS+.021))
        for k in range(7):
            y=PIVOT-(.173+k*.0246666667)
            if i>0:
                p.box(x+.148,y,-1.259,.039 if k in [0,6] else .024,.003,.004,TAN,METAL)
        for j in range(2):
            p.rod((x-.131+.007*j,1.314,-1.188),(x-.131+.007*j,1.031-.038*j,-1.188),.0016,TAN)
        wheel(p,x-.133,1.041,-1.188,.021,.022,BRASS)
    p.finish()
    for i in [-1,1]:
        c='Right' if i>0 else 'Left'
        cog(c+'Gear',i*CENTER+.056,1.246,-1.218,.069,20,6)
        cog(c+'Flier',i*CENTER-.052,1.236,-1.218,.039,12,5)
        cog(c+'Barrel',i*CENTER-.036,1.14,-1.197,.057,17,5)

def strikes():
    p=Part('Clocks')
    old=Part('Owners')
    school=Part('AllDue')
    # Three generations hang side by side. The school one has no pendulum.
    for k in range(19):
        j=k%8
        if k<16:
            x=(j-3.49)*.619+u(-.051,.051)
            y=(2.713 if k<8 else 1.709)+u(-.036,.036)
            z=-2.704
            if k==8:x=-2.149
        else:
            x=-2.191+(k-16)*.524
            y= .718+u(-.028,.028)
            z=-2.695
        size=.193+u(-.029,.017)
        tone=pick(['62341f','74513e','783c2e','855238',LEAF,'523226','846644'])
        kind=k%4 if k<16 else 1
        if kind in (0,2):
            base=y-.592
            soft(p,x,y-.093,z-.044,.458,.684,.152,tone,WOOD,.064)
            soft(p,x,y-.343,z-.044,.39,.493,.151,tone,WOOD,.03)
            soft(p,x,y-.341,z+.032,.294,.342,.03,'221e1b',WOOD,.038)
            p.slab(x,base,z-.028,.453,.046,.226,'402a21',WOOD,.016,.006)
            p.slab(x,base+.055,z-.042,.408,.032,.19,WARM,WOOD,.007,.003)
            if kind==0:
                p.box(x,y+.232,z-.041,.503,.044,.225,'412921',WOOD)
                wheel(p,x,y+.24,z-.043,.086,.182,tone,WOOD,16)
                wheel(p,x,y+.24,z+.054,.036,.031,'452c21',WOOD,12)
            else:
                p.rod((x-.184,y+.171,z),(x+.184,y+.171,z),.062,tone,WOOD,12)
            shaft=Part('Hinge%d'%k)
            shaft.box(0,-.118,0,.017,.235,.014,TAN,METAL)
            wheel(shaft,.0,-.211,0,.059,.014,BRASS)
            wheel(shaft,.0,-.211,.009,.046,.013,GOLD)
            wheel(shaft,.0,-.211,.018,.019,.014,TAN)
            shaft.finish((x,y-.211,z+.086))
        elif kind==1:
            soft(p,x,y,z-.037,.463,.447,.186,tone,WOOD,.071)
            soft(p,x,y,z+.036,.447,.421,.058,'966648',WOOD,.071)
        if k==15:
            x=2.162
            y=1.672
            size=.228
            tone='33594e'
        z+=.136
        scale(p,x,y,z,size,tone)
        # A second set of hands on the wall at the stopped school clock's time.
        mins=855 if k==15 else pick([717,720,729,658,687,692,701,702,704,718,603,139])
        for length,a,b in [(.681,tau*mins/60,.005),(.462,tau*mins/720,.007)]:
            old.rod((x,y,z+.009),(x+sin(a)*size*length,y+cos(a)*size*length,z+.009),b,INK,PAINT,7)
        for length,a,b in [(.732,pi/2,.007),(.525,tau*135/720,.01)]:
            school.rod((x,y,z+.009),(x+sin(a)*size*length,y+cos(a)*size*length,z+.009),b,RUST,PAINT,7)
        wheel(p,x,y,z+.016,.014,.011,RED,METAL,9)
        if k==15:
            # The red second hand that no one could ever see in class.
            finger('SchoolRed',x,y,z+.018,.159,.0025,RED,.025)
        if k in [0,5,10,12,15,17]:
            dx=x+.166
            dy=y-.289
            p.pipe([(x+.139,y-.112,z-.028),(dx-.018,dy+.107,z+.011),(dx+.018,dy+.107,z+.011),(x+.139,y-.112,z-.029)],.0015,'884022',FABRIC,5)
            p.box(dx,dy+.063,z+.011,.089,.131,.003,REAM if k!=15 else 'd59b77',PAPER,(0,0,.113))
            for m in range(4):p.box(dx,dy+.022+.017*m,z+.013,u(.036,.073),.005,.001,'7d6041',PAPER,(0,0,.113))
        if k in [1,14]:
            hoop(p,x+.165,y-.192,z-.023,.024,.006,BRASS)
            p.box(x+.154,y-.251,z-.024,.013,.096,.017,BRASS,METAL)
    p.finish()
    old.finish()
    school.finish()

def shell():
    p=Part('CornerShop')
    p.box(0,-.138,0,6.65,.259,6.082,'544f45',ROAD)
    for i in range(13):
        for j in range(12):
            p.box((i-6)*.506,-.043,(j-5.5)*.506,.503,.081,.503,pick(['867b69','958671','978774','908374','8f8270','8c7f6c']),WALL)
    for j in range(13):
        x=(j-6)*.507
        p.box(x,3.404,0,.504,.085,6.069,pick(['b2a587','b7aa92','b1a78f']),WALL)
    # Side and back walls, two coats of lime over boards.
    for pos,yaw,wid in [((0,0,-2.91),0,6.724),((-3.21,0,0),pi/2,5.99),((3.21,0,0),-pi/2,5.99)]:
        p.start(pos,yaw)
        p.box(0,1.736,0,wid,3.561,.19,'b7ab91',WALL)
        p.box(0,.71,.094,wid,1.421,.027,'658175',WALL)
        for h,d,c in [(.093,.181,'4b4a38'),(1.411,.036,'335649'),(1.474,.009,'986947'),(3.277,.193,'63402a')]:
            p.box(0,h,.116,wid,d,.086,c,WOOD)
        for j in range(16):
            x=u(-2.67,2.71)
            p.box(x,.34+u(-.176,.9),.109,u(.013,.081),u(.011,.293),.001,'758a79',WALL)
        for j in [-1,1]:
            p.box(j*(wid*.5-.334),1.624,.114,.159,3.607,.153,'684834',WOOD)
    p.start()
    for m in range(3):
        z=(m-1)*2.627
        p.box(0,3.184,z,6.348,.182,.158,'553927',WOOD)
        p.box(0,3.092,z,6.338,.038,.173,'694d32',WOOD)
    p.box(.0,2.993,2.942,6.52,.834,.226,'988664',WALL)
    p.box(.0,2.533,2.907,6.29,.187,.257,'583321',WOOD)
    p.box(.0,2.396,2.73,6.29,.131,.232,LEAF,METAL)
    for i in range(3):
        p.box(0,2.306-.05*i,2.774,6.269,.036,.092,'436b5d',METAL)
        p.box(0,2.29-.05*i,2.766,6.269,.012,.104,'314d46',METAL)
    p.box(-.646,.461,2.991,5.164,.929,.213,'654128',WOOD)
    p.box(-.658,.448,2.852,4.783,.621,.031,'412f23',WOOD)
    for i in range(14):
        p.box(-3.013+i*.36,.47,2.824,.347,.579,.047,pick(['77523b','704934','795039','775134']),WOOD)
    p.box(-.633,.934,2.738,5.191,.063,.655,'82583b',WOOD)
    for x in [-3.063,-1.839,-.565,.669,1.91,3.069]:
        p.box(x,1.273,2.879,.126,2.564,.144,'523822',WOOD)
        p.box(x,1.573,2.678,.036,1.781,.05,'805633',WOOD)
        for i in [-1,1]:
            p.rod((x+i*.068,.846,2.925),(x+i*.068,2.357,2.925),.013,iron)
    for x in [-2.458,-1.186,.071,1.263]:
        p.box(x,1.621,2.896,.038,1.447,.076,'654932',WOOD)
    for h,d in [(.984,.065),(1.927,.061),(2.39,.052)]:
        p.box(-.637,h,2.891,4.962,d,.112,'583623',WOOD)
    for i in range(22):
        x=2.503+(i-10.5)*.047
        end=.339+.51*sin(pi*i/21)+u(-.084,.104)
        for j in range(9):
            v=j/8
            p.rod((x,2.305-(2.305-end)*v,2.849),(x,2.292-(2.305-end)*v,2.843),.021,pick(['853129','344e49','9f7142']))
            if j<8:p.rod((x,2.3-(2.305-end)*v,2.844),(x,2.3-(2.305-end)*(v+.125),2.844),.009,'ac8c5e',WOOD,6)
    # Customers lean on the counter. The front door has a green pull cord.
    p.pipe([(1.909,2.472,2.59),(1.962,2.062,2.513),(1.952,1.649,2.521)],.007,LEAF,FABRIC)
    p.box(1.954,1.615,2.521,.031,.089,.033,RED,WOOD)
    for x in [-1.64,.95]:
        p.box(x,3.072,1.279,.033,.349,.033,iron,METAL)
    p.box(-.345,2.873,1.279,2.778,.054,.144,'56483b',METAL)
    for i in [-1,1]:
        p.rod((-.89,2.829,1.279+.031*i),(.38,2.829,1.279+.031*i),.022,'c4b898',PAINT)
    # Ledge, window radio, three cans of onions in opposite windows.
    for i,c in enumerate(['78503b','b4a16c','905441']):plant(p,-2.634+.373*i,.967,2.603,.113+i*.006)
    cup(p,1.254,.965,2.63,'9fbbad',LEAF)
    thermos(p,1.558,.965,2.716,RED)
    p.box(.378,1.155,2.604,.483,.353,.211,'443525',WOOD)
    p.box(.378,1.142,2.489,.433,.273,.024,'9b754e',WOOD)
    for i in range(14):p.box(.248+i*.013,1.151,2.466,.007,.23,.028,iron,WOOD)
    p.box(.561,1.194,2.467,.153,.1,.029,INK,WOOD)
    p.box(.557,1.184,2.449,.124,.003,.01,TAN,METAL)
    p.box(.553,1.184,2.444,.006,.072,.013,RED,PAINT)
    for j in [0,1]:wheel(p,.528+j*.064,1.076,2.45,.027,.038,INK)
    p.pipe([(.351,1.327,2.631),(.558,1.519,2.618),(.972,1.853,2.598)],.005,'ae9a77')
    p.finish()

def bench():
    p=Part('WorkBench')
    for x in [-1.392,1.392]:
        for z in [-1.516,-.679]:
            p.box(x,.418,z,.109,.866,.116,WOODEN,WOOD)
            p.box(x,.083,z,.115,.133,.124,'43362a',WOOD)
        p.box(x,.304,-1.081,.075,.119,.844,WARM,WOOD)
        p.box(x*.819,.701,-1.086,.615,.194,.806,'794525',WOOD)
        p.box(x*.819,.708,-.665,.583,.169,.046,'855636',WOOD)
        p.rod((x*.819,.702,-.616),(x*.819,.702,-.653),.037,'412c24',METAL,12)
    p.box(.0,.705,-1.369,2.75,.142,.231,WOODEN,WOOD)
    p.box(.0,.246,-1.524,2.691,.105,.075,'553425',WOOD)
    p.box(.0,.735,-.686,1.746,.116,.067,'6d4a33',WOOD)
    for j in range(4):p.slab(.0,.836,-1.528+.273*j,3.088,.079,.271,pick(['916143','905638','966744']),WOOD,.007,.003)
    p.box(.0,.856,-.565,3.09,.041,.024,'a17347',WOOD)
    p.box(.0,.878,-.81,1.792,.004,.452,'355849',FABRIC)
    p.box(.0,.881,-.805,1.747,.003,.422,'396052',FABRIC)
    for i in range(27):
        x=u(-1.263,1.303)
        for j in range(3):
            p.box(x+u(.0,.093),.877,u(-1.461,-.612),u(.018,.097),.001,.0017,'624129',WOOD,u(-.421,.544))
    # Green metal shade, chipped lip, twin wires clamped to the bench.
    p.rod((-.986,.873,-1.381),(-.986,.922,-1.381),.149,LEAF,METAL,24)
    for k in [-1,1]:
        p.pipe([(-.97+.024*k,.92,-1.385),(-1.082+.024*k,1.644,-1.336),
                (-.671+.02*k,1.937,-.837)],.012,iron,METAL)
    for x,y,z in [(-.967,.967,-1.385),(-1.081,1.645,-1.336),(-.677,1.926,-.839)]:
        wheel(p,x,y,z,.05,.083,LEAF)
        wheel(p,x,y,z+.045,.025,.022,TAN)
    p.pipe([(-.965,.923,-1.323),(-1.039,1.536,-1.234),(-1.106,1.612,-1.241),
        (-.934,1.74,-1.099),(-.584,1.934,-.78)],.005,'2b231c',FABRIC)
    p.start((-.621,1.906,-.82),(.23,.123,.441))
    lathe(p,0,-.15,0,[(0,.162),(.039,.146),(.113,.077),(.135,.04),(.18,.038),(.18,.002)],'38634d',METAL)
    p.rod((0,-.153,0),(0,-.141,0),.162,GOLD,METAL,28)
    p.rod((0,-.154,0),(0,-.143,0),.154,'efe2ba',PAINT,28)
    oval(p,(0,-.147,0),(.041,.042,.036),'ffecc1',LAMP)
    p.start()
    # Rubber blower, eyeglass, small vials, dismantled watch, tweezers.
    oval(p,(-1.18,.926,-.763),(.086,.051,.052),RED,FABRIC,.7,13,7)
    p.rod((-1.129,.927,-.79),(-1.009,.918,-.901),.021,'965745',PAINT,10,.006)
    lathe(p,-.714,.88,-.745,[(0,.045),(.014,.044),(.061,.028),(.063,.032),(.074,.032),(.074,.024),(.061,.021)],INK,METAL)
    p.rod((-.714,.942,-.745),(-.714,.945,-.745),.024,'5f806d',METAL)
    for j in range(6):
        x=.721+.089*(j%3)
        z=-1.445+.093*(j//3)
        p.rod((x,.878,z),(x,.978,z),.037,pick(['813923','b8c1a2','6c7860','c6ac7e']),METAL,12)
        p.rod((x,.902,z),(x,.954,z),.038,REAM,PAPER,12)
        p.rod((x,.972,z),(x,.997,z),.029,RED,METAL,12)
    for i in range(5):
        x=-.546+.042*i
        p.rod((x,.893,-.639),(x+.016,.891,-.725),.012,pick([RED,INK,TAN]),WOOD)
        p.rod((x+.016,.891,-.725),(x+.032,.89,-.804),.004,'b4ae94')
    for i in [-1,1]:
        p.rod((.297+i*.011,.896,-.619),(.381+i*.017,.896,-.719),.004,TAN)
        p.rod((.381+i*.017,.896,-.719),(.445+i*.004,.896,-.751),.004,'cabb89')
    for j in range(3):
        x=-.201+.113*j
        p.box(x,.888,-.771,.032,.01,.219,'623821',FABRIC)
        p.rod((x,.89,-.771),(x,.905,-.771),.039,BRASS,METAL,24)
        p.rod((x,.903,-.771),(x,.908,-.771),.035,pick([BUTTER,INK,RED]),METAL,18)
        p.box(x,.909,-.771,.002,.003,.046,TAN,METAL,u(.152,1.91))
        for k in range(4):p.box(x,.8936,-.833+.042*k,.006,.001,.006,INK)
    p.slab(.735,.9,-.734,.227,.038,.198,'613420',WOOD,.021,.004)
    p.box(.734,.921,-.734,.21,.015,.17,'c6b794',PAPER)
    for j in range(46):
        x=.649+u(.002,.167)
        z=-.8+u(.0,.14)
        p.rod((x,.923,z),(x,.934,z),u(.003,.01),pick([iron,GOLD,BRASS,INK]),METAL,8)
    # A rectangular factory punch card box and stubs.
    p.slab(1.268,.968,-1.302,.427,.184,.364,LEAF,METAL,.036,.01,-.104)
    for j in range(21):
        p.box(1.275+u(-.024,.024),1.089+u(-.032,.038),-1.445+j*.014,.359,.159,.009,pick(['c8b395','b99268','cecbaf']),PAPER,(-.173,-.104,u(-.043,.036)))
    p.box(1.266,1.225,-1.37,.313,.142,.006,'cfb48a',PAPER)
    p.box(1.262,1.272,-1.365,.304,.003,.002,RED,PAPER)
    for j in range(3):p.box(1.262,1.249-j*.029,-1.365,.304,.002,.002,WARM,PAPER)
    # Old envelopes tied with thin blue hair bands and a child's watch.
    for k in range(6):
        p.box(1.182,.886+.007*k,-.782,.368,.006,.221,pick([REAM,BUTTER,'bba377']),PAPER,u(-.191,.048))
    for i in [-1,1]:p.box(1.176+i*.114,.929,-.784,.012,.011,.255,'324856' if i>0 else RED,FABRIC,.069*i)
    cup(p,-1.36,.874,-1.316,'ced2bc','535744')
    for k in range(7):
        p.rod((-1.36,.9,-1.317),(-1.36+u(-.066,.062),1.16+u(-.036,.036),-1.326+u(-.053,.052)),.007,pick([GOLD,RED,WARM,LEAF]),WOOD,6)
    p.finish()

def cabinets():
    p=Part('Slips')
    # Twenty-one shallow drawers with odd lost property. The robe closes
    # the passage upwards to the flat.
    p.start((-2.858,.0,-.132),pi/2)
    p.box(.0,.474,.0,3.731,.954,.532,'593620',WOOD)
    for i in range(7):
        for j in range(3):
            x=(i-3)*.514
            y=.194+.295*j
            dz=.27
            c=pick(['795439','72472a','7b5134','6c5239','775131'])
            p.box(x,y,dz,.496,.281,.047,c,WOOD)
            p.box(x,y+.036,dz+.025,.174,.071,.031,BRASS,METAL)
            p.box(x,y+.036,dz+.043,.153,.056,.008,REAM,PAPER)
            for k in range(3):p.box(x-.054+.038*k,y+.037,dz+.048,.027,.019,.003,WOODEN,PAPER,u(-.11,.1))
            p.pipe([(x-.066,y-.053,dz+.018),(x-.063,y-.053,dz+.077),(x+.063,y-.053,dz+.077),(x+.066,y-.053,dz+.018)],.009,BRASS)
    p.box(0,.978,.006,3.823,.062,.601,'9a6034',WOOD)
    for j in range(2):
        y=1.731+.516*j
        p.box(-.6,y,-.087,2.352,.028,.384,pick([WOODEN,WARM]),WOOD)
        for i in range(7):
            x=-1.61+.327*i
            if i==1 and not j:continue
            h=u(.114,.331)
            w=u(.187,.304)
            p.box(x,y+h*.5+.016,-.083,w,h,.298,pick(['64756a','b48755','864532','7f7d58','886037']),PAPER)
            p.box(x,y+h+.023,-.083,w+.01,.032,.318,'564533',PAPER)
            p.box(x,y+h*.61,.07,.141,.061,.01,REAM,PAPER)
    for i in range(4):
        x=-1.638+.687*i
        p.pipe([(x,1.46,-.212),(x,1.718,.053),(x,1.719,-.212)],.017,iron)
    for i in range(12):
        x=.945+.454*sin(i*15.6)
        y=1.896+.496*cos(i*3.632)
        p.rod((x,y,-.243),(x,y,-.158),.01,BRASS)
        hoop(p,x,y-.045,-.15,.041,.005,TAN)
        p.box(x,y-.161,-.166,.042,.196,.012,pick([RED,WARM,WOODEN,LEAF]),FABRIC)
        wheel(p,x,y-.182,-.148,.045,.036,GOLD)
        wheel(p,x,y-.182,-.126,.038,.009,BUTTER)
        p.box(x,y-.178,-.121,.003,.053,.002,INK,METAL,(0,0,u(0,pi)))
    # Old wood-cased table radio alarm clocks being collected.
    for i in range(3):
        x=-1.429+i*.498
        soft(p,x,1.181,.084,.323,.274,.178,[RUST,LEAF,WOODEN][i],WOOD,.088)
        scale(p,x,1.195,.228,.121,BRASS)
        for k in [-1,1]:
            p.box(x+k*.097,1.037,.067,.035,.055,.079,BRASS,METAL)
            oval(p,(x+k*.104,1.334,.096),(.055,.041,.065),TAN,METAL)
        p.rod((x,1.198,.241),(x+.04,1.251,.241),.004,INK)
        p.rod((x,1.198,.241),(x-.073,1.167,.241),.004,INK)
    for k in range(6):
        p.box(1.038,1.022+k*.032,.0,.41,.032,.319,pick([REAM,LEAF,RED,WOODEN]),PAPER,u(-.198,.335))
    plant(p,1.573,1.008,.0)
    p.start((3.029,.0,.474),-pi/2)
    p.box(.823,1.22,-.035,1.315,2.559,.196,WOODEN,WOOD)
    for i in range(19):
        x=.214+i*.066
        p.box(x,1.271,.156+.056*cos(i*2.57),.08,2.249,.099,pick(['244a43','375d52','3e6059','385a4e']),FABRIC)
        p.box(x,.419,.217+.056*cos(i*2.57),.08,.073,.018,'88784b',FABRIC)
    p.rod((.042,2.436,.181),(1.594,2.436,.181),.032,WOODEN,WOOD)
    p.box(-.761,1.928,.016,1.42,1.24,.068,'8a6241',WOOD)
    for j in range(3):
        for i in range(6):
            x=-1.304+.223*i
            y=1.685+.319*j
            p.rod((x,y,.0),(x,y,.181),.009,'433829')
            p.pipe([(x,y,.168),(x,y-.084,.147),(x+.038,y-.083,.153)],.003,BRASS)
            p.box(x,y-.171,.14,.158,.183,.011,pick([REAM,'d4a775','c49e76','bc8762']),PAPER,(0,0,u(-.097,.18)))
            p.box(x,y-.13,.148,.094,.021,.004,'8b4533',PAPER)
            for k in range(3):p.box(x,y-.159-.031*k,.134+.016,.133,.005,.003,WOODEN,PAPER)
    p.box(-1.613,.468,.273,.753,.918,.611,'705034',WOOD)
    p.box(-1.607,.945,.271,.829,.042,.667,'845437',WOOD)
    p.box(-1.601,.571,.581,.636,.231,.033,'866546',WOOD)
    p.box(-1.612,.590,.613,.081,.057,.043,GOLD,METAL)
    p.rod((-1.663,.964,.239),(-1.663,1.381,.239),.176,'8c3224',PAINT,15,.164)
    p.rod((-1.663,1.375,.239),(-1.663,1.427,.239),.194,REAM,PAINT)
    for k in range(3):p.rod((-1.663,1.039+k*.114,.239),(-1.663,1.049+k*.114,.239),.18,'c2a277',METAL)
    p.finish()

def remember():
    # A folded drying rack, a small sign turned to face the classroom,
    # and a pencilled figure on the other side of a brown envelope.
    p=Part('Washing')
    for j in range(5):
        p.box(-1.642+j*.179,1.86+u(-.069,.021),2.097,.165,.168,.017,pick(['665851',LEAF,'7b5d47','843325']),FABRIC)
        p.box(-1.694+j*.179,1.774,2.097,.08,.085,.022,'393b31',FABRIC)
    for k in range(7):
        p.box(-1.834+k*.174,1.986,2.1,.021,.071,.028,TAN,WOOD)
    p.finish()
    p=Part('Drawing')
    p.box(-.829,1.178,2.364,.41,.237,.019,'ddcead',PAPER,(0,0,-.035))
    p.box(-.633,1.048,2.364,.034,.197,.028,WOODEN,WOOD)
    p.box(-1.003,1.048,2.364,.036,.192,.028,WOODEN,WOOD)
    for i in range(2):
        x=-.917+.196*i
        wheel(p,x,1.188,2.349,.036,.016,INK)
        wheel(p,x,1.186,2.341,.026,.015,REAM)
        p.box(x,1.134,2.34,.067,.06,.011,RED if i else LEAF,PAPER)
        for j in [-1,1]:
            p.box(x+j*.026,1.09,2.341,.011,.042,.011,INK,PAPER,(0,0,.27*j))
    p.finish()
    p=Part('Notes')
    p.box(-.956,1.081,2.582,.365,.217,.025,'cda269',PAPER,(0,0,.074))
    p.box(-.95,1.169,2.567,.319,.008,.008,RED,PAPER,(0,0,.074))
    for k in range(4):
        p.box(-.97,1.129-.034*k,2.566,.269,.005,.006,'845643',PAPER,(0,0,.074))
    p.finish()

def opposite():
    p=Part('Opposite')
    p.box(0,-.168,8.15,32.,.116,12.682,'8b8574',ROAD)
    p.box(0,-.081,3.717,10.57,.169,1.435,'ada390',WALL)
    p.box(0,-.077,10.87,27.243,.113,2.101,'c5b592',WALL)
    for j in [-1,1]:
        for i in range(4):
            x=j*(4.526+i*2.539)+3.424
            p.box(x,2.854,12.849,2.519,6.25,2.013,pick(['a98871','a68864','907758']),WALL)
            p.box(x,1.278,11.744,2.131,2.623,.163,pick(['5d6157','6a6453','455658']),METAL)
            p.box(x,3.069,11.728,2.547,.558,.316,'96785b',WOOD)
            p.box(x,2.735,11.137,2.53,.05,1.615,pick([LEAF,RED,'77533a']),FABRIC,(.326,0,0))
            p.box(x,4.624,11.795,1.383,1.411,.068,'394848',METAL)
            p.box(x,4.624,11.733,.074,1.418,.09,'78634a',WOOD)
    # Street coordinate +x in the kitchen is -x here.
    p.box(3.424,3.369,13.632,7.614,6.931,3.732,'b99b76',WALL)
    p.box(3.424,.891,11.689,7.639,1.73,.119,'975639',WALL)
    p.box(3.424,2.997,11.644,7.659,.568,.332,'c1b597',WALL)
    for j in range(4):
        x=1.19+1.504*j
        p.box(x,1.452,11.561,1.37,1.975,.047,'29403a',WALL)
        for k in [-1,0,1]:p.box(x+k*.674,1.473,11.501,.051,2.067,.103,'a17d4b',WOOD)
        for y in [.62,1.731,2.438]:p.box(x,y,11.464,1.388,.047,.152,'956c3a',WOOD)
        p.box(x,4.686,11.699,1.277,1.698,.144,'384f4a',WOOD)
        p.box(x,4.686,11.616,.083,1.732,.073,'936d54',WOOD)
    p.box(3.411,2.655,10.872,7.913,.082,1.422,'924536',FABRIC,(.154,0,0))
    p.box(3.411,2.48,10.167,7.915,.151,.068,'7a3026',FABRIC)
    for i in range(4):
        x=-8.47+3.669*i
        p.box(x,.577,10.144,2.754,1.114,.708,WOODEN,WOOD)
        for j in range(24):oval(p,(x+u(-1.221,1.247),1.145+u(.0,.115),10.119+u(-.236,.253)),(.113,.102,.106),pick(['c48a3c','9a5d29','718436']),FOLIAGE,0,6,4)
    for j in range(3):locust(p,(-6.642+4.712*j,-.118,7.364+j*.136),4+j)
    tricycle(p,(2.91,-.117,9.14),2.883,0)
    for j in range(3):road_bike(p,(-3.126+j*3.326,-.116,6.555),j*.68+.06)
    p.start()
    for j in range(4):wire(p,(-7.,4.212+j*.332,7.145),(9.,4.816+j*.301,8.093),1.121)
    p.rod((-2.16,-.107,4.576),(-2.211,5.722,4.576),.128,'938b7a',WALL,11,.088)
    p.finish()

if __name__=='__main__':
    clear()
    shell()
    strikes()
    cabinets()
    bench()
    regulator()
    remember()
    opposite()
    output("Watchmaker07",(.387,1.58,2.115),(-.037,1.352,-1.059))
