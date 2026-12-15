"""The old sixteen-inch seats in the county computer room.
Keep the face convex and the keyboard deck in real units. All names with an
axis are instanced with the same origins in terminal_room.gd.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from random import Random
from seeds import oval

R=Random(37)
BONE='c1b798'
CREAM='cfc8ae'
DULL='aa9e80'
NECK='8f866e'
RUBBER='393833'
DARK='272b29'
SCREEN='1c3031'
GREY='848070'
GREEN='365a55'
BOX='aca68d'
LIGHT='dcd8be'
DESK=.747
CTR=1.151
PANEL=.137

def casing(p):
    # Rear taper, seams around the casing. Three rows of vents, metal cable stays.
    p.slab(0,DESK+.016,-.052,.45,.031,.417,'796e58',METAL,.017,.006)
    p.slab(0,DESK+.079,-.052,.465,.113,.437,BONE,PAINT,.011,.005)
    p.slab(0,DESK+.079,.159,.458,.108,.03,CREAM,PAINT,.008,.003)
    p.box(0,DESK+.081,.175,.431,.082,.005,'beb396',PAINT)
    p.box(-.125,DESK+.086,.181,.169,.064,.012,BOX,PAINT)
    for j in range(9):
        x=-.191+.0089*j
        p.box(x,DESK+.08,.188,.003,.032,.001,'706651',METAL)
    for j in range(2):
        y=DESK+.073+j*.024
        p.box(.117,y,.181,.158,.02,.01,'a49a85',PAINT)
        p.box(.117,y,.188,.155,.018,.005,BONE,PAINT)
    p.box(.116,DESK+.072,.191,.111,.007,.002,'292a27',METAL)
    p.box(.045,DESK+.071,.192,.009,.003,.002,'92a857',LAMP)
    p.box(.169,DESK+.066,.193,.023,.006,.003,'dbcbb7',PAINT)
    p.rod((-.065,DESK+.083,.186),(-.065,DESK+.083,.195),.015,'777466',PAINT,14)
    p.rod((-.065,DESK+.083,.196),(-.065,DESK+.083,.2),.012,'526563',PAINT,14)
    for j in range(3):
        p.box(-.058+.019*j,DESK+.111,.189,.009,.004,.001,['69893f','a69c54','4e5643'][j],LAMP if j==0 else PAINT)
    p.box(.2,DESK+.11,.19,.013,.022,.003,'465f74',PAPER)
    p.rod((0,DESK+.135,-.057),(0,DESK+.154,-.057),.163,BOX,PAINT,22,.122)
    p.rod((0,DESK+.151,-.042),(0,DESK+.188,-.042),.095,NECK,PAINT,18,.077)
    p.slab(0,CTR,-.12,.348,.327,.321,'9d927a',PAINT,.053,.014)
    p.slab(0,CTR,-.058,.411,.361,.213,'b1a788',PAINT,.035,.009)
    p.slab(0,CTR,.03,.418,.365,.137,'a69d83',PAINT,.029,.009)
    p.slab(0,CTR,.06,.417,.364,.09,BONE,PAINT,.024,.006)
    p.slab(0,CTR-.015,.092,.438,.037,.395,CREAM,PAINT,.043,.007,(pi/2,0,0))
    p.slab(0,CTR-.015,.107,.435,.017,.392,'ccc2a2',PAINT,.039,.006,(pi/2,0,0))
    # Beaded bevel holding the dark glass. The actual raster is at PANEL.
    for sz in range(4):
        w=.395-.010*sz
        h=.305-.009*sz
        d=.112+.004*sz
        p.slab(0,CTR,d,w,.011,h,['b4ad92','847d67','645d4e','3b3931'][sz],PAINT,.028-sz*.003,.002,(pi/2,0,0))
    p.slab(0,CTR,.128,.354,.007,.267,SCREEN,PAINT,.018,.002,(pi/2,0,0))
    p.box(-.114,CTR-.167,.117,.072,.016,.005,'97927c',PAINT)
    for j in range(4):p.box(-.139+.01*j,CTR-.167,.121,.004,.012,.002,'56594f',PAINT,(0,0,-.465))
    for j in range(8):
        p.box(-.025+.014*j,CTR-.171,.118,.007,.007,.003,'928969',PAINT)
        p.box(-.025+.014*j,CTR-.17,.121,.006,.005,.003,'d5c7ab',PAINT)
    p.box(.143,CTR-.168,.116,.063,.022,.005,NECK,PAINT)
    p.box(.155,CTR-.168,.121,.03,.016,.009,'9c937e',PAINT)
    p.rod((.125,CTR-.169,.118),(.125,CTR-.169,.122),.003,'afce6d',LAMP,8)
    for s in [-1.,1.]:
        for j in range(18):
            y=CTR+.115-j*.011
            p.box(s*.206,y,-.075,.001,.004,.119,'6a6351',PAINT)
            p.box(s*.174,y,-.214,.001,.004,.082,'655e4d',PAINT)
        for j in range(14):
            p.box((.043+.009*j)*s,CTR+.1808,-.075,.004,.001,.11,'625a4b',PAINT)
    for i in range(5):
        p.box(-.095+.032*i,CTR-.047,-.282,.023,.014,.003,NECK,PAINT)
        for j in range(2):p.box(-.101+.032*i+.012*j,CTR-.046,-.286,.003,.007,.003,'393736',METAL)
    p.pipe([(.069,CTR-.04,-.28),(.092,CTR-.05,-.375),(.133,.846,-.358),(.172,.694,-.37),(.159,.637,-.246)],.007,'666052',FABRIC)
    p.pipe([(-.034,CTR-.06,-.281),(-.087,CTR-.052,-.36),(-.18,.917,-.335),(-.143,.8,-.275)],.009,'282c2a',FABRIC)

def keys(p,details=False):
    p.start((.009,DESK,-.004))
    x=-.056; z=.309
    p.slab(x,.016,z,.451,.031,.166,'9e947e',PAINT,.013,.004,.032)
    p.slab(x,.022,z,.451,.026,.165,'c7bf9e',PAINT,.013,.005,.032)
    p.box(x-.06,.035,z,.309,.004,.112,'6e6455',PAINT,.032)
    p.box(x+.12,.035,z,.038,.004,.106,'796f5a',PAINT,.032)
    p.box(x+.174,.035,z,.063,.004,.106,'796f5a',PAINT,.032)
    def key(x1,z1,w,d,c):
        y=.04-(z1-z)*.068
        x2=x1+(z1-z)*.032;z2=z1-(x1-x)*.032
        if details:
            p.slab(x2,y,z2,w,.012,d,c,PAINT,.002,.001,.032,1)
            p.box(x2-.0016,y+.0063,z2-.0018,.004,.0005,.0013,'6f6b5f',PAINT,.032)
        else:p.box(x2,y,z2,w,.012,d,c,PAINT,.032)
    for i in range(16):
        key(x-.198+i*.0195,z-.06,.017,.013,BOX if i%4==0 else CREAM)
    for j in range(5):
        a=z-.033+j*.019
        for i in range(16):
            if j==4 and 3<=i<11:
                if i==3:key(x-.074,a,.15,.017,CREAM)
                continue
            x1=x-.206+i*.019+j*.0013
            key(x1,a,.0172,.0175,R.choice([BONE,CREAM,LIGHT,'d5c7a2']) if i not in [0,15] and j!=4 else 'afa48b')
        for i in range(3):
            if j==2 or (j==3 and i!=1):continue
            key(x+.105+i*.017,a,.015,.017,CREAM if j<3 else 'ac9b7e')
        for i in range(4):
            key(x+.157+i*.017,a,.015,.017,CREAM if j and i<3 else 'a49982')
    p.pipe([(-.24,.027,.261),(-.303,.014,.151),(-.26,.009,.056),(-.316,.009,-.2),(-.213,.066,-.277)],.003,'807966',FABRIC)
    p.slab(.315,.005,.254,.206,.009,.215,'38474b',FABRIC,.016,.002,-.111)
    oval(p,(.324,.029,.242),(.035,.026,.051),'aca182',PAINT,.114,14,7)
    for i in range(2):
        p.slab(.31+.027*i,.047,.218,.024,.011,.039,'cac2a5',PAINT,.007,.003,(.29,.097,0))
    p.pipe([(.317,.023,.197),(.271,.038,.127),(.323,.021,.071),(.367,.028,-.086),(.286,.01,-.232),(.131,.073,-.311)],.003,'7f765e',FABRIC)
    p.start()

def build():
    p=Part('Carrel')
    casing(p)
    keys(p)
    p.finish()
    p=Part('PartnerKeys')
    keys(p,True)
    p.finish()
    p=Part('PartnerGlass')
    casing(p)
    p.finish()
