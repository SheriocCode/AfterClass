"""The landing at 402, seen from a school corridor. Front of the door is -Z.
Wall plumbing and door furniture are actual geometry. Peephole includes its
eccentric brass ring. The pupil's shoes leave one incomplete print.
"""
from pathlib import Path
import random,sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
clear()
rng=random.Random(402)
cream='e3d8b4'
iron='555d57'
green='345750'
ox='6b3024'
black='232b29'
knob='b68948'
ver='b42d21'
def square(x,y,z,w,h,d,c,tag=PAINT,a=0):
    p.box(x,y,z,w,h,d,c,tag,(0,0,a))
def hoop(x,y,z,r,t,c,n=24):
    p.pipe([(x+r*cos(tau*j/n),y+r*sin(tau*j/n),z) for j in range(n)],t,c,METAL,6,True)
def screw(x,y,z,r=.006):
    p.rod((x,y,z+.008),(x,y,z-.002),r,iron,METAL,9)
    square(x,y,z-.0024,r*1.39,r*.22,.001,black,METAL,-.634)
def rim(x,y,z,w,h,k,shade,depth=.012):
    for s in [-1,1]:
        square(x+s*w*.5,y,z,k,h+k,depth,shade,METAL)
        square(x,y+s*h*.5,z,w,k,depth,shade,METAL)
# Concrete reveal covers the false end wall, patchy oil-painted dado.
p=Part("Landing")
square(0,1.728,.106,2.524,3.458,.08,'b1aa94',WALL)
square(0,.576,.057,2.51,1.152,.028,'536c5b',WALL)
square(0,1.161,.046,2.513,.016,.032,'425548',WALL)
square(0,.061,.041,2.514,.12,.057,'3c423b',WALL)
square(0,1.125,.028,1.212,2.25,.162,'4b332d',WOOD)
rim(0,1.131,-.061,1.208,2.274,.069,'733b2c',.071)
rim(0,1.097,-.095,1.126,2.213,.018,'93614a',.022)
rim(0,1.077,-.085,1.079,2.164,.014,'211d1b',.021)
square(.474,1.089,-.058,.113,2.106,.002,'fed08a',LAMP)
frame=p
p=Part('UnitDoor').start((.541,0,.096))
square(0,1.094,-.081,1.063,2.129,.034,ox,WOOD)
frame.box(0,.023,-.025,1.092,.011,.112,'f0af65',LAMP)
# Six pressed panels and folds in the sheet metal.
for x in [-.216,.216]:
    for y,h in [(.344,.39),(.798,.328),(1.572,.871)]:
        rim(x,y,-.097,.358,h,.034,'51261c',.019)
        rim(x,y,-.107,.355,h,.012,'976040',.011)
        rim(x,y,-.099,.298,h-.063,.016,'8b4b36',.008)
        square(x,y,-.097,.27,h-.093,.012,'773526',WOOD)
for y in [.177,1.041,1.954]:
    p.rod((-.541,y-.091,-.102),(-.541,y+.087,-.102),.021,'473832',METAL,12)
    for s in [-1,1]:p.rod((-.541,y+s*.054,-.102),(-.541,y+s*.071,-.102),.023,knob,METAL,12)
# Deliberately low peephole and a much more conspicuous paper blessing.
for i,(r,c) in enumerate([(.041,'452925'),(.037,knob),(.027,'8c642d'),(.018,'252924'),(.011,'122124')]):
    p.rod((0,1.476,-.094-i*.012),(0,1.476,-.111-i*.012),r,c,METAL,24)
hoop(0,1.476,-.139,.023,.003,'c89648')
p.rod((.005,1.483,-.157),(.005,1.483,-.16),.0034,'eadead',LAMP,9)
square(.004,1.812,-.123,.321,.321,.005,'bd261b',PAPER,.758)
square(.004,1.812,-.126,.285,.285,.003,'e4a849',PAPER,.758)
square(.004,1.812,-.129,.276,.276,.002,'aa1915',PAPER,.758)
for x,y in [(.194,1.808),(-.204,1.818),(.01,2.017),(-.003,1.611)]:
    square(x,y,-.131,.066,.019,.002,'bb7751',PAPER,-.1)
square(.454,1.032,-.108,.094,.308,.035,'8a744c',METAL)
rim(.454,1.032,-.131,.084,.286,.006,'c6a36f',.008)
for y in [.917,1.096]:
    p.rod((.454,y,-.115),(.454,y,-.163),.035,'998262',METAL,18)
    hoop(.454,y,-.164,.029,.003,'be995a')
square(.454,.917,-.166,.009,.031,.003,black,METAL)
lever=Part("BronzeLever").start((-.454,-1.097,.155))
lever.pipe([(.454,1.097,-.15),(.454,1.097,-.194),(.432,1.097,-.202),(.287,1.097,-.206)],.017,'ba996a',METAL,12)
lever.finish((.454,1.097,-.155))
for x,y in [(.454,.898),(.454,1.158)]:screw(x,y,-.132)
p.finish((-.541,0,-.096))
p=frame
# Dust mat, scraped by a pair of slippers.
p.slab(.019,.002,-.428,1.01,.009,.536,'844034',FABRIC,.044,.003,.041)
for i in range(11):
    p.box(.019,.0068,-.65+i*.044,.91,.0025,.017,'9a5140',FABRIC,.041)
# Blue enamel house number with relief border.
square(0,2.474,.024,.413,.209,.056,'203e54',METAL)
rim(0,2.474,-.005,.391,.186,.009,'e6debc',.005)
for x in [-.178,.178]:screw(x,2.474,-.01)
# Upstairs pipes. Marks left by bills and stickers show through the repaint.
for x in [.992,1.104,-1.166]:
    p.rod((x,0,-.028),(x,3.249,-.028),.037,'8c8873',METAL,10)
    for y in [.246,1.136,2.044,2.82]:
        p.rod((x,y,-.028),(x,y+.047,-.028),.046,'685f4c',METAL,12)
p.pipe([(1.104,1.217,-.035),(1.104,1.217,-.121),(.991,1.217,-.121),(.991,1.217,-.033)],.023,iron,METAL,8)
hoop(1.104,1.213,-.153,.082,.011,'9f4332',14)
for i in range(4):
    p.rod((1.104,1.217,-.15),(1.104+.079*cos(i*pi/2),1.217+.079*sin(i*pi/2),-.15),.006,'943327',METAL,6)
for x in [-.996,-.854,-.735]:
    p.rod((x,1.54,.005),(x,3.197,.005),.013,'706f5e')
square(-.869,1.739,.004,.441,.824,.151,'667a6e',METAL)
rim(-.869,1.739,-.077,.419,.795,.018,'9f9c7c',.014)
for j in range(3):
    y=1.49+.246*j
    square(-.872,y,-.085,.296,.177,.049,'485353',METAL)
    square(-.919,y,-.109,.164,.139,.018,'cdc6a7',METAL)
    square(-.919,y+.017,-.12,.128,.055,.011,'28312f',METAL)
    for k in range(5):
        square(-.962+k*.021,y+.019,-.128,.012,.028,.005,'e6cdac' if k<4 else '9a3a2a',METAL)
    square(-.773,y+.012,-.12,.039,.053,.019,'caaf82',METAL)
    square(-.773,y-.046,-.118,.023,.016,.017,'d25125',LAMP)
for i in range(76):
    x=rng.choice([-1,1])*rng.uniform(.66,1.213)
    d=rng.uniform(.01,.052)
    y=rng.uniform(.3,1.626)
    square(x,y,.040-i*.0001,d,d*.61,.001,rng.choice(['a6a287','968c70','b2ae9b','857f76']),PAPER,rng.uniform(-.31,.31))
for x,y,ang,c in [(.789,1.744,.07,'cad1ae'),(-.821,1.,-.064,'c9c5aa'),(.802,.734,.081,'9f6442')]:
    square(x,y,.019,.238,.296,.013,c,PAPER,ang)
    square(x,y+.139,.008,.088,.022,.003,'c3a36b',PAPER,-ang)
# Sensor ceiling light and worn switch.
square(.746,1.317,.016,.123,.123,.052,'dcd3b2')
square(.746,1.317,-.018,.085,.073,.023,'b3b39f')
p.rod((.754,1.339,-.03),(.754,1.339,-.034),.007,'e28d47',LAMP,9)
p.rod((0,3.033,.047),(0,3.033,-.109),.146,iron,METAL,24)
hoop(0,3.033,-.1,.138,.019,black)
p.finish()
p=Part('LandingGlass')
p.rod((0,3.033,-.11),(0,3.033,-.17),.121,'ffe4b2',LAMP,24,.08)
p.finish()
# Dusty print of a child's right trainer. The worn line across the heel is broken.
p=Part('Sole')
for x,z,w,d,h in [(0,.066,.065,.063,.002),(.008,.023,.052,.037,.002),(.003,-.031,.079,.065,.002),(0,-.076,.072,.032,.002)]:
    p.slab(x,.002,z,w,h,d,'343232',PAPER,.022,.0005,.062)
for j in range(8):
    for k in [-1,1]:
        if (k<0 and j in [5,6]):continue
        p.box(k*.014,.0037,-.076+j*.021,.029,.00086,.0048,'817765',PAPER,-.34*k)
p.finish()
# The sign in the peephole is painted on actual paper hanging on a chair.
p=Part('ChildSlip')
square(0,.0,0,.352,.218,.006,cream,PAPER)
for j in range(4):square(0,-.025-j*.021,.0039,.294,.0011,.00065,'825a4e',PAPER)
for x in [-.12,.12]:
    p.pipe([(x,.097,.008),(x,.137,-.021),(x,.152,-.096),(x,.088,-.121)],.0029,iron,METAL,6)
p.finish()
output('Landing06',(-.33,1.44,-2.86),(0,1.48,-.13))
