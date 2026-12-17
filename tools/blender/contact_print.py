"""Red room for black-and-white proof prints, behind the county counter.
A physical return wall hides the direct sun. The tray rotates on the
table edge and the hinged timer arm is independent of its housing.
"""
from forms import *
from random import Random
from north_window import lathe,wire
from seeds import oval
rng=Random(17731)
u,pick=rng.uniform,rng.choice
oak='774c33'
ivory='c7baa0'
paper='dedbc5'
brick='6e3330'
steel='87877c'
case='424645'
soot='282829'
tile=['7f8277','777c73','7b8077','71796c']
TX=4.068
TZ=-3.94
LEVEL=.912

def shell():
    p=Part('RedRoom')
    for x,z,w,turn in [(3.531,-4.557,4.068,.0),(1.556,-1.73,5.583,pi/2),(5.49,-1.72,5.629,-pi/2),(4.402,-.426,2.25,pi)]:
        p.start((x,.0,z),turn)
        p.box(0,1.624,0,w,3.26,.154,'53554a',WALL)
        p.box(0,.962,.069,w,1.941,.033,'646658',WALL)
        p.box(0,1.919,.076,w,.039,.043,'49483c',WOOD)
        for i in range(int(w/.244)):
            for j in range(4):p.box((i+.5)*.244-w*.489,.989+.244*j,.087,.239,.239,.011,pick(tile))
    p.start()
    p.box(3.533,3.196,-1.777,4.077,.12,5.63,'54524c',WALL)
    p.box(3.481,2.842,.971,4.162,.851,.143,oak,WOOD)
    p.rod((1.606,2.484,1.134),(5.413,2.484,1.134),.022,soot)
    # Pleated cotton curtains are tied just far enough apart to step through.
    for side in [-1,1]:
        pts=[]
        faces=[]
        for i in range(22):
            a=i/21
            for j in range(13):
                t=j/12
                y=.084+t*2.418
                x=4.464+side*(.431+.551*a+.178*sin(t*pi)-.416*t**5)
                if side==1:x-=.137
                z=1.147+(.078+.016*cos(t*7))*sin(i*1.816-.51*t)+.12*sin(t*5.7)
                pts.append((x,y,z))
                if i*j:
                    l=13*i+j
                    faces.append((l-14,l-1,l,l-13))
        p.add(pts,faces,'682934',FABRIC,True)
        a=4.403+side*.855
        p.box(a,.982,1.142,.517,.099,.273,'9e6841',FABRIC,(0,0,side*.213))
    p.start((3.529,0,-3.965))
    p.box(0,.445,0,3.711,.852,.954,'50392b',WOOD)
    p.slab(0,.845,0,3.759,.071,1.023,'817966',METAL)
    p.box(0,.921,-.491,3.767,.167,.072,steel,METAL)
    for j in range(5):
        x=.727*(j-2)
        p.box(x,.451,.476,.694,.762,.047,oak,WOOD)
        p.box(x,.693,.511,.159,.034,.073,'b18c57',METAL)
    p.start()
    p.box(2.867,2.189,-4.324,2.182,.038,.271,'634333',WOOD)
    for j in range(11):
        x=1.988+.169*j
        y=2.217
        h=u(.142,.282)
        lathe(p,x,y,-4.361,[(0,.061),(.027,.07),(.7*h,.068),(.772*h,.033),(h,.033),(h+.013,.036)],pick(['4f3828','73614b','5b5443']),PAINT,12)
        p.rod((x,y+h,-4.361),(x,y+h+.033,-4.361),.038,soot)
        p.box(x,y+h*.432,-4.291,.081,h*.37,.009,ivory,PAPER)
    # Open rack and clips. The last two are waiting for a wet print.
    for y in [1.737,2.193]:
        p.rod((5.283,y,-3.768),(5.283,y,-.595),.005,steel)
        for i in range(10):
            z=-3.596+.303*i
            if y<2. and -2.868<z< -1.889:continue
            p.box(5.259,y-.137,-.001+z,.006,.297,.222,ivory,PAPER,(.0,-.07,.057))
            p.box(5.25,y-.131,z,.006,.241,.189,pick(['4f504d','414a4a','61564a']),PAPER,(.0,-.07,.057))
            for j in [-1,1]:p.box(5.28+j*.01,y+.009,z,.019,.074,.024,'9e7642',WOOD,(.03,0,j*.174))
    for z in [-2.514,-2.366]:
        for j in [-1,1]:p.box(5.24+j*.009,1.742,z,.021,.098,.029,'c28a54',WOOD,(.06,0,j*.177))
    # Coloured glass in a metal safelight over the wet side.
    p.rod((4.824,3.13,-3.332),(4.824,2.037,-3.332),.022,soot)
    lathe(p,4.824,2.018,-3.332,[(0,.159),(.021,.173),(.134,.099),(.212,.074),(.248,.047)],soot,METAL)
    lathe(p,4.824,1.986,-3.332,[(0,.126),(.035,.14)],'c23924',LAMP)
    p.rod((3.934,1.631,-4.47),(3.934,1.631,-4.351),.167,'252723',METAL,29)
    p.rod((3.934,1.631,-4.361),(3.934,1.631,-4.344),.152,'beae8d',PAPER,36)
    for i in range(30):
        a=tau*i/30
        p.box(3.934+.131*sin(a),1.631+.131*cos(a),-4.337,.007,.025 if i%5==0 else .014,.006,soot,PAINT,(0,0,-a))
    p.finish()
    p=Part('ProofTimer')
    p.box(0,.055,0,.008,.136,.005,'823325',METAL)
    p.rod((0,0,-.013),(0,0,.02),.017,soot)
    p.finish((3.934,1.631,-4.326))

def enlarger():
    p=Part('PrintHead')
    p.start((2.413,.898,-3.974))
    p.slab(0,0,0,.979,.047,.769,'ab8f6a',WOOD,.022,.006)
    p.slab(0,.04,.067,.55,.028,.423,soot,METAL)
    p.box(.0,.057,.066,.419,.011,.348,paper,PAPER)
    for x in [-.172,.172]:p.box(x,.063,.067,.026,.007,.373,steel,METAL)
    for z in [-.085,.214]:p.box(.0,.069,z,.421,.011,.026,ivory,METAL)
    p.slab(0,.076,-.316,.242,.117,.194,case,METAL)
    p.rod((0,.091,-.316),(0,1.326,-.316),.037,steel,METAL)
    for j in range(51):p.box(.038,.088+.023*j,-.312,.006,.007,.026,case,METAL)
    p.pipe([(.272,.082,-.33),(.247,.628,-.23),(.173,1.112,-.29),(.018,1.295,.0)],.01,soot)
    p.box(.0,.862,-.182,.125,.155,.322,case,METAL)
    p.slab(.0,.744,.031,.338,.072,.322,case,METAL)
    p.slab(.0,.78,.024,.429,.013,.33,steel,METAL)
    for j in range(8):p.slab(.0,.545+.022*j,.032,.178+.016*j,.022,.183+.016*j,soot if j%2 else case,FABRIC)
    lathe(p,0,.794,.031,[(0,.155),(.279,.156),(.357,.136),(.391,.074),(.42,.046)],case,METAL)
    lathe(p,0,.49,.03,[(.0,.057),(.033,.063),(.047,.054),(.069,.082)],soot,METAL)
    for i in range(14):p.box(-.098+i*.015,1.083,.169,.006,.051,.028,soot,METAL)
    for s in [-1,1]:
        p.rod((s*.162,.637,.007),(s*.213,.637,.007),.046,soot)
        p.rod((s*.075,.869,-.306),(s*.129,.869,-.306),.063,soot)
    for i in range(14):
        z=.027*i-.163
        p.box(.337,.024,z,.067,.003,.025,'713e29')
        p.box(.337,.027,z,.05,.002,.022,'483c31')
    p.finish()

def developing_tray():
    # Origin is shared by the print, the fluid plane and the rim.
    p=Part('DevelopingTray')
    p.slab(0,-.003,0,.746,.029,.576,'887961',PAINT,.036,.011)
    for j in range(12):p.slab((j-5.5)*.055,.012,0,.023,.005,.471,'948974',PAINT,.008)
    for s in [-1,1]:
        p.box(.354*s,.043,.0,.032,.103,.561,'ab7854',PAINT,(0.,0.,-.092*s))
        p.box(.0,.043,.269*s,.711,.103,.032,'af7b58',PAINT,(.092*s,0.,0.))
        p.slab(.358*s,.095,.0,.042,.014,.598,'c69864',PAINT)
        p.slab(.0,.095,.274*s,.699,.014,.044,'ce9b65',PAINT)
        p.slab(.389*s,.091,.0,.062,.022,.154,'c79669',PAINT)
    p.finish((TX,LEVEL,TZ))
    p=Part('Tongs')
    p.start((3.294,.903,-4.041),.162)
    for i in range(2):p.slab(0,.022*i,0,.397,.021,.486,ivory,PAINT)
    p.box(0,.035,0,.339,.005,.398,paper,PAPER)
    for i in [-1,1]:
        p.pipe([(.395*i,0,-.146),(.383*i,.044,.094),(.382*i,.042,.154),(.349*i,.043,.246)],.009,steel)
        p.box(.353*i,.044,.239,.021,.02,.049,brick)
    p.start((4.965,.91,-3.933))
    p.pipe([(.014,.078,-.37),(.014,.448,-.37),(.014,.488,-.324),(.014,.471,-.027),(.014,.388,-.012)],.018,steel)
    for s in [-1,1]:
        p.rod((.081*s,.0,-.37),(.081*s,.14,-.37),.021,steel)
        p.box(.081*s,.148,-.37,.084,.026,.031,pick([brick,ivory]))
    for i in range(9):p.box(-.018,.001,-.142+.04*i,.397,.008,.024,soot,METAL)
    p.finish()

def make():
    shell()
    enlarger()
    developing_tray()
