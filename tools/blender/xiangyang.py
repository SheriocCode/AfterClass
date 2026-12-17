"""Xiangyang, the county photographer's shop in July, in metres.

+Z is the old bus street. The customer looks north towards the blue roll.
The turn behind the burgundy curtain is a physical light trap. Keep all
walking clearances in sync with scripts/world/xiangyang.gd.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from north_window import cup,plant,lathe,thermos,wire
from seeds import oval
from bicycles import complete
from contact_print import make as make_darkroom
from studio_lamp import make as make_seat

rng=Random(20010726)
u,pick=rng.uniform,rng.choice
jade='597768'
spruce='40584c'
milk='dacdac'
dust='bca885'
oak='805439'
pine='593c2b'
paper='e1dac2'
rust='9d4431'
brick='944831'
velvet='793830'
black='2b2b2b'
cloth='d2c7ac'
steel='778683'
putty=['b9b199','c1baa0','b9b497','c7bba6','bfba9d']

def trim(p,x,z,w,ry=0,shade=jade):
    p.start((x,0,z),ry)
    p.box(0,1.62,0,w,3.31,.126,pick(putty),WALL)
    p.box(0,.518,.063,w,1.049,.012,shade,WALL)
    for y,h,c in [(.08,.15,pine),(1.019,.022,spruce),(1.075,.007,oak),(2.849,.055,dust)]:
        p.box(0,y,.076,w,h,.021,c,WOOD)
    for i in range(int(31*w)):
        dx=u(-w*.49,w*.49)
        y=u(.213,1.029)
        p.box(dx,y,.071,u(.011,.076),u(.003,.026),.002,pick(['536958','82886b','817963']),WALL,(0,0,u(-.52,.52)))

def ceiling(p):
    p.start()
    p.box(.07,3.322,0,10.983,.111,9.52,'c7c3ad',WALL)
    p.box(.07,3.152,1.203,10.963,.321,.263,'c1bfa7',WALL)
    p.box(.07,3.211,-2.837,10.963,.174,.219,'c1bfa7',WALL)
    for x,z in [(-3.489,2.63),(-1.273,-.841),(2.948,2.671)]:
        p.start((x,0,z))
        for s in [-1,1]:
            p.rod((.446*s,3.254,0),(.446*s,2.939,0),.005,black)
            p.box(s*.643,2.847,0,.045,.101,.114,milk)
            p.rod((-.638,2.832,.037*s),(.638,2.832,.037*s),.0148,'cdd9cd',LAMP,12)
        p.slab(0,2.917,0,1.357,.086,.188,'c0c2b1',METAL)
    p.start()
    p.pipe([(-3.668,2.701,-4.521),(-3.668,3.227,-4.521),(-3.668,3.234,2.632)],.008,black)
    wire(p,(-3.668,3.148,2.632),(-3.548,2.931,2.632),.071,.006)
    for z in [-4.442,-4.246]:
        p.rod((-5.111,2.923,z),(1.469,2.923,z),.017,black)
    # The decorative drape is in three scallops.
    for i in range(3):
        x=-4+i*2.178
        q=[]
        for k in range(25):
            t=k/24
            h=sin(t*pi)**.78
            q+= [(x+2.174*t-1.087,3.19,-4.046),(x+2.174*t-1.087,2.92-.279*h,-4.029+.064*cos(k*pi*.5))]
        p.add(q,[(j,j+1,j+3,j+2) for j in range(0,48,2)],'863e3a',FABRIC)
        p.pipe(q[1::2],.008,'c1a463',FABRIC)
        for n in range(0,17):
            a=int(24*n/16)
            b=V(q[2*a+1])
            p.rod(b,b-V((0,.04,.005)),.005,'b08b4e',FABRIC,6,.009)
    p.start()

def shop():
    p=Part('Xiangyang')
    p.box(.086,-.075,.032,10.943,.123,9.251,'84796b',ROAD)
    for i in range(18):
        for j in range(15):
            x=-5.075+.606*i
            z=-4.248+.605*j
            c=pick(['a59f89','9d9985','a39d87','a09b84']) if (i+j)%2 else pick(['a7a28f','aba493','a4a08b','b0a790'])
            if x>1.5 and z<1.04:c='57564f'
            p.box(x,-.012,z,.602,.023,.601,c,ROAD)
            for h in range(3):
                p.box(x+u(-.23,.23),.0003,z+u(-.25,.25),u(.013,.068),.001,.004,'8c846e' if c!='57564f' else '686257',ROAD,u(-.6,.6))
    trim(p,-5.342,0,9.26,pi*.5)
    trim(p,5.511,2.819,3.65,-pi*.5)
    trim(p,-1.888,-4.568,6.884)
    trim(p,1.515,-1.765,5.657,-pi*.5)
    trim(p,2.596,1.046,2.258)
    trim(p,5.358,1.046,.414)
    ceiling(p)
    p.start()
    # Recessed inner face of the shopfront, with a central door.
    for x,w in [(-3.124,4.48),(3.573,3.893)]:
        p.box(x,.357,4.622,w,.73,.176,spruce,WALL)
        p.box(x,.751,4.579,w+.055,.081,.365,oak,WOOD)
        p.box(x,2.99,4.622,w,.566,.189,pick(putty),WALL)
        for j in range(5):
            a=x+(j/4.-.5)*w
            p.box(a,1.764,4.615,.095,2.067,.128,'38574f',WOOD)
            p.box(a,1.749,4.546,.048,2.04,.011,'748472',WOOD)
        for y in [.832,2.298,2.72]:
            p.box(x,y,4.622,w,.074,.151,spruce,WOOD)
        p.rod((x-w*.5,1.145,4.516),(x+w*.5,1.145,4.516),.017,'ae8d61')
    p.box(.378,2.983,4.617,2.482,.626,.184,jade,WALL)
    for x in [-.82,.378,1.576]:
        p.box(x,1.378,4.622,.094,2.756,.134,spruce,WOOD)
        p.box(x,2.309,4.623,1.206,.08,.126,spruce,WOOD)
    for x in [-.225,.978]:
        p.box(x,.289,4.619,1.12,.56,.118,jade,WOOD)
        for j in range(6):p.box(x+(j-2.5)*.169,.322,4.548,.14,.335,.028,spruce,WOOD)
        p.box(x,.62,4.622,1.135,.083,.128,spruce,WOOD)
        a=x+(.453 if x<0 else -.455)
        p.pipe([(a,.992,4.556),(a,.992,4.466),(a,1.354,4.466),(a,1.354,4.556)],.025,'a98147')
    p.box(.338,.008,4.067,2.391,.012,.873,'833a2e',FABRIC)
    for i in range(69):
        p.box(-.813+.034*i,.016,4.061,.008,.004,.772,'914737',FABRIC)
    p.box(-.231,1.751,4.506,.629,.286,.034,'ae4935',WOOD,(0,0,.074))
    p.pipe([(-.509,1.863,4.535),(-.213,2.278,4.529),(.018,1.888,4.535)],.006,black)
    # Yellowed sticky film. Only a row remains across the top panes.
    for i in range(4):
        for x in [-4.814+i*1.122,2.093+i*.978]:
            p.box(x,2.482,4.617,.697,.208,.004,'b8a772',PAPER)
    p.finish()

def layout(p,x,z,width,height=1.06,depth=.372):
    p.start((x,0,z),pi*.5)
    for s in [-1,1]:
        p.box((width*.5-.035)*s,height*.5,0,.07,height,depth,pine,WOOD)
    p.box(0,.08,0,width,.089,depth,oak,WOOD)
    p.box(0,height*.5,-depth*.459,width,height,.026,'67503d',WOOD)
    p.slab(0,height,0,width+.031,.077,depth+.021,'965f43',WOOD,.015)
    for h in range(1,3):
        p.box(0,height*h/3,0,width,.034,depth,oak,WOOD)

def counter():
    p=Part('UnderGlass')
    layout(p,-4.873,2.141,4.157,2.61,.741)
    # Folders, each drawer holds a different school or factory.
    for k in range(5):
        for j in range(2):
            a=(k-2.)*.796
            p.slab(a,.494+(j-.5)*.354,.262,.769,.334,.239,pick([oak,pine,'905841']),WOOD)
            p.slab(a,.482+(j-.5)*.354,.394,.195,.109,.026,'92794b',METAL)
            p.box(a,.482+(j-.5)*.354,.409,.171,.082,.009,paper,PAPER)
            p.rod((a,.562+(j-.5)*.354,.371),(a,.562+(j-.5)*.354,.482),.022,'3a3431')
    for i in range(26):
        a=(i-12.5)*.151
        h=u(.22,.49)
        p.box(a,.891+h*.5,.133,.124,h,.411,pick([dust,'6f7570',black,'89623c',milk]),PAPER)
        p.box(a,1.067,.34,.092,.184,.01,paper,PAPER)
        for j in range(3):
            p.box(a,1.114-j*.031,.348,u(.021,.074),.004,.002,pine)
        if i%3==0:p.box(a,.955,.351,.119,.035,.003,velvet)
    for x in [-1.913,-.538,.933,1.823]:
        p.box(x,1.743,0,.049,1.712,.694,oak,WOOD)
    for j in range(8):
        a=(j-3.5)*.473
        if j%3==1:
            lathe(p,a,1.774,.03,[(0,.141),(.088,.137),(.34,.118),(.381,.086),(.46,.076)],spruce,METAL)
        else:
            for i in range(rng.randint(4,8)):
                p.slab(a+u(-.016,.016),1.812+i*.081,.085,.418,.079,.411,pick(['834333','896340',black,'626350']),PAPER,.008,.003,u(-.07,.07))
    p.start()
    # The camera is returned over the east end of this counter.
    p.slab(-3.323,.348,2.226,.887,.656,3.868,'714b32',WOOD)
    p.box(-3.323,.672,2.226,.909,.034,3.867,paper,PAPER)
    p.box(-3.323,.922,2.226,.941,.013,3.899,'7e8981')
    for s in [-1,1]:
        p.box(-3.323+s*.444,.928,2.226,.043,.075,3.916,pine,WOOD)
        p.box(-3.323,.931,2.226+s*1.93,.902,.065,.043,oak,WOOD)
        for j in range(5):
            p.box(-3.323+s*.433,.799,.308+.966*j,.057,.251,.047,oak,WOOD)
        for i in range(3):p.box(-2.876,.101+i*.031,2.226,.012,.009,3.822,dust,WOOD)
    for j in range(32):
        z=.456+j*.113
        for i in range(2):
            if rng.random()<.138:continue
            c=pick([rust,'b28738','59716a','ba6935','b9a13a'])
            p.box(-3.017,.732+.092*i,z,.128,.084,.103,c,PAPER)
            p.box(-2.952,.724+.092*i,z,.004,.045,.095,pick([milk,black]),PAPER)
    # Padded tape bag with two straps, delivery slip, metal catches and a lens cap.
    p.start((-3.234,.947,2.963),.286)
    for y,h,w,d,c in [(.165,.315,.389,.574,black),(.324,.059,.415,.59,spruce),(.364,.042,.423,.596,'404640')]:
        p.slab(0,y,0,w,h,d,c,FABRIC,.047,.011)
    for s in [-1,1]:
        p.box(0,.398,s*.203,.397,.019,.043,pine,FABRIC)
        p.box(.202,.247,s*.203,.014,.276,.05,'835935',FABRIC)
        p.slab(.218,.264,s*.203,.026,.056,.071,'a78b5e',METAL)
    p.pipe([(-.043,.4,-.177),(-.043,.483,-.129),(-.043,.493,.13),(-.043,.4,.178)],.019,black,FABRIC)
    p.start((-3.267,.942,2.238),-.116)
    for j in range(3):
        p.box(.0,.002*j,.00,.398,.0018,.288,pick([dust,paper,'b6857b']),PAPER,u(-.081,.076))
    p.box(0,.007,0,.411,.002,.29,paper,PAPER)
    for j in range(6):p.box(.0,.009,(j-2.21)*.043,.39,.001,.002,'95655a')
    for j in range(4):p.box(.006+(j-1.5)*.11,.009,.006,.002,.001,.259,'95655a')
    p.rod((-.081,.017,.193),(.124,.017,.183),.006,'345763')
    lathe(p,.242,.006,.018,[(0,.044),(.016,.046),(.017,.031),(.014,.031)],black,METAL)
    # Shallow bowls and cut negative sleeves.
    p.start((-3.24,.952,1.124),.116)
    for j in range(6):
        p.box(.0,.006*j,.0,.336,.0057,.455,pick([dust,'bf986c',paper]),PAPER,u(-.12,.071))
    p.box(.0,.038,.0,.336,.004,.455,milk,PAPER)
    for k in range(4):
        p.box(-.126+k*.084,.041,.0,.064,.001,.418,'533a2b')
        for j in range(5):p.box(-.126+k*.084,.042,(j-2)*.078,.047,.001,.067,pick(['787460','643d2b','6b624a']))
    p.slab(0,.025,-.434,.322,.048,.241,'883827',METAL)
    for i in range(7):
        x=u(-.131,.125);z=u(-.524,-.35)
        lathe(p,x,.046,z,[(.0,.028),(.017,.028),(.021,.021),(.025,.018),(.054,.018)],black,METAL,14)
    p.start()
    thermos(p,-4.182,0,3.964,'957542')
    cup(p,-3.236,.945,3.731)
    plant(p,-3.111,.811,4.49)
    plant(p,-1.577,.811,4.481,.146)
    p.finish()

def waiting():
    p=Part('InTheMirror')
    # The long upholstered bench. One place on it stays warm.
    p.start((3.348,.0,4.067),pi)
    for s in [-1,1]:
        for j in [-1,1]:p.box(1.146*s,.201,j*.206,.041,.424,.044,black,METAL)
        p.pipe([(1.258*s,.37,.251),(1.258*s,.574,.2),(1.258*s,.598,-.18),(1.258*s,.362,-.233)],.016,steel)
    p.box(0,.341,0,2.47,.078,.567,pine,WOOD)
    for i in range(3):
        p.slab((i-1)*.805,.423,.0,.792,.126,.558,velvet,FABRIC,.058,.033)
        p.slab((i-1)*.805,.715,-.265,.792,.535,.132,'774433',FABRIC,.053,.024,(-.101,0,0))
    # School satchel and pictures left to dry; nothing clickable is in a drawer.
    p.start((2.489,.485,4.047),.426)
    p.slab(0,.152,.0,.41,.311,.194,jade,FABRIC,.055,.012)
    p.slab(0,.244,-.034,.421,.167,.199,spruce,FABRIC,.027)
    p.pipe([(-.181,.201,-.085),(-.298,.101,-.24),(-.321,-.278,-.338),(-.178,-.358,-.384),(-.133,-.089,-.306),(.181,.19,-.115)],.014,spruce,FABRIC)
    for s in [-1,1]:p.box(.136*s,.161,-.143,.026,.099,.01,'a3854e',METAL)
    p.start()
    for i in range(9):
        p.box(4.133,.487+.003*i,4.084,.319,.003,.241,pick([dust,cloth,paper]),PAPER,u(-.15,.237))
    # Comb in the window, crossed brown clips, cheap powder box.
    p.start((5.069,0,2.621),-pi/2)
    p.box(0,.456,-.069,1.487,.887,.646,pine,WOOD)
    p.slab(0,.948,-.031,1.577,.087,.736,oak,WOOD)
    p.slab(0,1.784,-.311,1.374,1.574,.073,'663e2e',WOOD)
    p.box(0,1.786,-.262,1.211,1.443,.031,'718583',METAL)
    p.box(.292,1.202,-.212,.271,.298,.016,paper,PAPER,(.115,0,-.112))
    for j in range(5):
        p.box(.285,1.119+.032*j,-.19,.227,.004,.003,brick)
    for s in [-1,1]:
        for j in range(5):
            y=1.213+.273*j
            p.rod((.653*s,y,-.255),(.653*s,y,-.198),.042,steel)
            oval(p,(.653*s,y,-.174),(.051,.049,.061),'dec791',LAMP)
    p.slab(-.206,1.002,.139,.237,.024,.043,brick,PAINT,.019)
    for k in range(26):
        a=-.314+.0087*k
        p.rod((a,1.002,.141),(a,1.002,.222),.0027,'913021')
    cup(p,-.504,.993,-.042)
    for i in range(7):p.rod((-.521,.998,-.04),(-.503+u(-.119,.119),1.261,-.031+u(-.089,.098)),.005,pick([milk,oak,pine]))
    for i in range(3):
        lathe(p,.284+.077*i,.99,.146-.098*i,[(0,.071),(.082,.072),(.087,.065)],pick([paper,'c59375',jade]),PAINT)
    p.finish()

def workroom():
    # The strip of wall that faces the street is hung by hand; the studio
    # swaps the left portrait when the player brings a print to the counter.
    p=Part('PhotoWall')
    for i,(x,y,z,ry,w,h) in enumerate([
        (1.401,1.743,.317,-pi*.5,.771,.959),(1.401,1.779,-.554,-pi*.5,.615,.764),
        (1.392,1.925,-1.429,-pi*.5,.847,.477),(-5.184,1.893,-1.536,pi*.5,1.652,1.227),
        (-5.184,1.496,-3.029,pi*.5,.837,1.022),(-5.184,1.603,-3.986,pi*.5,.647,.882)
    ]):
        p.start((x,y,z),ry)
        p.slab(0,0,-.033,w+.102,h+.093,.043,oak,WOOD,.016)
        p.box(0,0,-.012,w+.048,h+.043,.011,'b99453',METAL)
        p.box(0,0,0,w,h,.015,milk,PAPER)
        for k in [-1,1]:p.rod((k*.36*w,h*.482,-.026),(0,h*.731,-.061),.004,black)
        if i in [0,2,3,4]:
            # Painted stage flats and wedding backdrops. No image planes.
            p.box(0,.025,.011,.87*w,.82*h,.004,pick(['70938f','668787','729299']))
            p.rod((-.183*w,.204*h,.017),(-.183*w,.204*h,.019),min(w,h)*.079,'dba760',PAPER,26)
            for row in range(3):
                pts=[(-w*.434+x0*.0868*w,h*(u(-.136,.119)-.116*row),.022+row*.003) for x0 in range(11)]
                pts.extend([(.434*w,-h*.354,.022+row*.003),(-.434*w,-h*.354,.022+row*.003)])
                faces=[]
                for j in range(10):
                    pts.append((pts[j][0],-h*.354,pts[j][2]))
                    pts.append((pts[j+1][0],-h*.354,pts[j][2]))
                    faces.append((j,j+1,len(pts)-1,len(pts)-2))
                p.add(pts,faces,['a8ad8c','66826e','365b56'][row],PAPER)
            for j in range(4):
                dx=w*(.318-.054*j)
                p.rod((dx,-h*.295,.038),(dx,h*u(-.113,.184),.038),.012,'244743',FOLIAGE,8,.001)
            p.box(-w*.233,-h*.17,.033,w*.178,h*.133,.006,milk,WALL)
            p.box(-w*.233,-h*.106,.042,w*.207,h*.033,.006,velvet,WOOD)
            for j in [-1,0,1]:p.box(-w*(.233+.048*j),-h*.165,.043,.027*w,.055*h,.004,spruce)
        if i==5:
            p.box(0,0,.012,w*.84,h*.871,.008,'557776')
            for j in range(3):
                for k in range(4):
                    x=(j-1)*.154;y=(k-1.5)*.171
                    p.box(x,y,.021,.132,.159,.007,paper)
                    p.box(x,y,.029,.119,.144,.008,pick(['567488','516d82','99443b']))
                    # Passport example silhouettes.
                    oval(p,(x,y-.052,.036),(.051,.021,.004),spruce)
                    oval(p,(x,y+.01,.037),(.031,.048,.004),'393431')
    p.start((-4.523,0,-1.136))
    p.slab(0,.448,.0,.731,.111,.943,oak,WOOD)
    for d in [-1,1]:
        p.box(-.328,.584,.343*d,.084,1.152,.066,pine,WOOD)
        p.box(.298,.267,.343*d,.084,.528,.073,pine,WOOD)
    for j in range(4):
        p.box(-.328,.624+.137*j,0,.083,.076,.764,oak,WOOD)
    plant(p,-.011,.504,.0,.188)
    p.start((-4.325,0,-3.187))
    for i in range(2):
        p.slab(.0,.29+.568*i,.0,1.065,.576,.732,'8e6244',WOOD)
        for a in [-1,1]:
            p.box(.404*a,.29+.565*i,.0,.046,.589,.747,steel,METAL)
            p.box(.532,.291+.571*i,.232*a,.036,.077,.147,steel,METAL)
        p.box(.537,.291+.571*i,.0,.012,.274,.299,milk,PAPER)
    # The head of a small oscillating fan stands on the print counter.
    p.start((-3.331,.955,.522))
    p.slab(0,.019,0,.296,.054,.316,spruce,METAL)
    p.rod((0,0,0),(0,.443,0),.037,jade,METAL)
    for i in range(3):p.box(.093,.056,.057*(i-1),.066,.014,.033,brick if i==0 else milk)
    p.finish()
    p=Part('FanCage')
    for i in range(28):
        a=tau*i/28
        p.pipe([(.059*sin(a),.059*cos(a),0),(.173*sin(a),.173*cos(a),.058),(.221*sin(a),.221*cos(a),.126),(.163*sin(a),.163*cos(a),.197),(.043*sin(a),.043*cos(a),.206)],.002,steel)
    for d,rad in [(.117,.218),(.131,.22),(.193,.168)]:
        p.pipe([(rad*sin(tau*i/44),rad*cos(tau*i/44),d) for i in range(44)],.005,spruce,METAL,6,True)
    p.rod((0,0,-.14),(0,0,.054),.084,spruce)
    p.rod((0,0,.18),(0,0,.214),.049,milk,METAL,21)
    p.finish((-3.331,1.432,.522))
    p=Part('FanWheel')
    for i in range(3):
        a=tau*i/3
        oval(p,(.103*sin(a),.103*cos(a),.12),(.059,.093,.009),'647a65',METAL,(.314,0,-a+.145),n=12,h=6)
    p.finish((-3.331,1.432,.522))

def street():
    p=Part('Storefront')
    p.box(0,-.106,9.441,58.8,.112,6.221,'786e60',ROAD)
    for j in range(66):
        for s,z in [(1,5.596),(-1,13.288)]:
            x=(j-32)*.665
            p.box(x,-.047,z,.659,.091,2.179,pick(['ac9c81','a89b85','968c79']),ROAD)
            p.box(x,-.008,z+s*.998,.664,.133,.19,'8d806c',ROAD)
    for j in range(7):
        x=5.227*(j-3)
        p.start((x,.0,14.6),pi)
        p.box(0,3.19,-3.002,5.199,6.371,6.12,pick(putty),WALL)
        p.box(0,1.422,.008,5.068,2.876,.214,pick([jade,oak,pine]),WALL)
        p.box(0,2.734,.126,5.219,.588,.126,pick([brick,spruce,'836044']),WOOD)
        for k in range(4):
            a=1.162*(k-1.5)
            for y in [.314,3.628]:
                p.box(a,y+.796,.128,1.054,1.627,.132,'526563',METAL)
                p.box(a,y+.796,.204,.058,1.634,.018,dust,WOOD)
                p.box(a,y+1.105,.205,1.039,.061,.016,paper,WOOD)
            p.box(a-.501,1.249,.214,.063,2.187,.053,dust,WOOD)
        for h in range(18):p.box((h-8.5)*.281,2.292,.684,.28,.047,1.03,paper if h%2 else brick,FABRIC,(-.23,0,0))
        p.box(0,6.381,-2.898,5.411,.104,6.932,'71533b',WALL)
        for h in range(6):
            p.box(-1.42+.542*h,2.723,.194,.403,u(.094,.306),.002,pick([milk,milk,dust]))
    p.start()
    for i in [-1,1]:
        x=i*6.202
        p.rod((x,0,12.771),(x,8.781,12.771),.144,'67533f',WOOD,9,.084)
        for z in [-.334,.0,.334]:
            p.box(x,7.887,12.777,.112,.106,1.451,pine,WOOD)
            p.rod((x,7.936,12.779+z),(x,8.066,12.779+z),.056,paper)
    for j in range(5):wire(p,(-6.21,8.034,12.324+j*.175),(6.214,8.044,12.343+j*.16),u(.43,1.312),.013)
    for x,z,s in [(2.911,5.969,.708),(-3.401,6.218,-.46),(1.233,13.441,1.493),(-1.257,13.559,-1.635)]:
        p.start((x,0,z),s)
        complete(p,x>0,pick([jade,black,steel]))
    p.start()
    for x,z in [(-2.736,12.669),(2.612,6.437),(6.193,12.566),(-6.974,6.479)]:
        p.rod((x,0,z),(x+.212,4.561,z),.185,'67533b',WOOD,10,.1)
        for j in range(4):
            end=V((x+u(-1.4,1.35),u(3.119,5.716),z+u(-.881,.71)))
            p.rod((x+.117,2.06,z),end,.069,pine,WOOD,8,.015)
            for i in range(6):
                loc=end+V((u(-1.173,1.171),u(-.561,.959),u(-.861,.813)))
                oval(p,loc,(u(.648,1.325),u(.449,.912),.859),pick(['596640','68723e','7b763f','425332']),FOLIAGE,n=8,h=4,rough=.212,smooth=False)
    p.finish()

def wang_jie():
    # Last year's sample has been turned to face the wall. His sister
    # kept a question on the back to ask him every summer.
    p=Part('SampleVerso')
    p.start((0.,0.,0.),-pi*.5)
    p.slab(0,.0,0,.561,.696,.004,'c6b494',PAPER,.011,.001)
    p.slab(.001,.001,.003,.557,.692,.003,'dac9a6',PAPER,.011,.001)
    p.box(.0,.186,.005,.417,.002,.001,'a57054',PAPER,(.0,.0,-.012))
    p.box(-.164,.228,.005,.068,.049,.002,'aa5440',PAPER,(.0,.0,.133))
    for j in range(4):
        p.box(.0,.091-.094*j,.005,.413,.0017,.001,'9f8864',PAPER,(0,0,.002))
    for j in range(11):
        p.box(u(-.13,.13),-.263+u(-.06,.06),.005,u(.01,.029),.001,.003,'c5b48e',PAPER,(.0,.0,u(-.25,.12)))
    for i,(a,b) in enumerate([(-1,1),(1,1),(1,-1),(-1,-1)]):
        # The diagonal tab curls from its inner end. Its pivot belongs
        # to a separate strip so one folded corner can survive a save.
        clip=Part('Gummed'+str(i))
        clip.start((0,0,0),-pi*.5)
        clip.transform=clip.transform@rotation((0,0,-a*b*.78)).to_4x4()
        clip.slab(.0,.0,.0,.164,.042,.003,pick(['c3ac7a','b49e71','bfa46f']),PAPER,.003,.0006)
        for j in range(13):
            clip.box(u(-.061,.061),u(-.02,.02),.002,u(.005,.041),.001,.0007,pick(['cba96f','d1b77c','a98c52']),PAPER)
        clip.box(.0,-.013,.002,.151,.003,.0008,'b69958',PAPER)
        clip.box(.068,.0,.006,.026,.041,.002,'dec590',PAPER,(0,-.295,0))
        clip.finish((1.361,1.779+b*.311,-.554+a*.244))
    p.finish((1.379,1.779,-.554))
    # A three-legged folding stool beside the register.
    p=Part('StepStool')
    p.start((0.,0.,0.),.185)
    p.slab(0,.477,0,.497,.04,.327,'866144',WOOD,.023,.005)
    for i in [-1,1]:
        for j in [-1,1]:
            p.rod((i*.202,0,j*.141),(i*.155,.465,-j*.124),.017,'43554f',METAL)
            p.rod((i*.209,.0,j*.142),(i*.198,.05,j*.111),.023,'453933',METAL)
        if i>0:p.rod((-.185,.216,.0),(.185,.216,.0),.009,'475957',METAL)
        p.rod((i*.164,.449,.114),(i*.164,.449,-.115),.023,'6c492b',WOOD)
        p.box(.0,.498,.147*i,.449,.002,.006,'9d7350',WOOD)
    p.finish((.969,.0,-.568))

if __name__=='__main__':
    clear()
    shop()
    counter()
    waiting()
    workroom()
    street()
    make_seat()
    make_darkroom()
    wang_jie()
    output('Xiangyang08',(.233,1.681,3.206),(-1.034,1.312,-2.859))
