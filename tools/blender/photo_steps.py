"""June 2002. Left on the second plank of the class portrait stands.
Local Y up, units in metres. Keep separate origins for the three things
which may never have existed on a particular playthrough.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from forms import *

clear()

def book(q, base, turn, col, width=.203, height=.024, length=.264):
    q.start(base,turn)
    q.slab(0,height/2,0,width,height,length,'d8c9a2',PAPER,.003,.001)
    for i in range(1,4):
        q.box(0,height*i/4,0,width+.0006,.00049,length+.00068,'b4a786',PAPER)
    for y in [.00025,height]:
        q.slab(0,y,0,width+.004,.0019,length+.005,col,PAPER,.004,.0002)
    q.rod((-width*.5,height/2,-length/2),(-width*.5,height/2,length/2),height*.53,col,FABRIC,9)
    q.box(-width*.5+.008,height+.001,0,.0018,.00031,length,'393942',PAPER)
    q.box(.024,height+.0014,-length*.27,.084,.00062,.048,'d8cdac',PAPER)
    for z in [-.012,0,.012]:
        q.box(.024,height+.00181,-length*.27+z,.069,.00031,.00078,'7f633f',PAPER)
    q.box(.065,height*.5,length*.48,.018,.00064,.049,'94392a',FABRIC,.057)

# A creased boat folded out of a page of an exercise book. Both surfaces
# are present along the opening. The triangular middle is not a solid cone.
q=Part('PaperFerry')
book(q,(0,.001,0),-.136,'364559')
book(q,(.018,.027,.009),.053,'8b3930',.183,.014,.241)
q.start((.004,.044,.041),.105)
def fold(a,b,c,col,inside='c4b58c'):
    q.add([a,b,c],[(0,1,2)],col,PAPER)
    q.add([a,b,c],[(2,1,0)],inside,PAPER)
tip=(.005,.089,.001)
for s in [-1,1]:
    a,b=(-.064,.001,s*.036),(.067,.001,s*.035)
    p,r=(-.125,.064,.0),(.132,.061,.0)
    m=(-.002,.038,s*.041)
    fold(a,m,p,'ede0bf')
    fold(b,m,a,'d9cca7')
    fold(b,r,m,'f1e7cb')
    fold((-.056,.007,s*.019),tip,(.055,.005,s*.017),'f4e8c8','c4b587')
    for j in range(3):
        y=.014+j*.008
        q.pipe([(-.054,y+.006,s*(.036+j*.0018)),(-.002,y,s*(.0382+j*.0010)),(.055,y+.006,s*(.037+j*.0014))],.00052,'869389',PAPER,4)
    q.pipe([p,m,r],.00082,'ece2ca',PAPER,5)
q.pipe([(-.056,.007,.019),tip,(.055,.005,.017)],.00096,'e2d7b9',PAPER,5)
q.finish((-.43,0,.0))

# One thin stub, cut from the pink stock on Tian Hao's table. In game it
# travels in the fold of the bow. The writing is set in the notebook hand.
q=Part("SeatStub")
q.box(0,0,0,.112,.058,.00065,'e5b48c',PAPER)
for y in (-.019,.025):
    q.box(0,y,.000439,.105,.0009,.00012,'993b2a',PAPER)
for x in (-.052,.052):
    q.box(x,.003,.00043,.0009,.044,.00012,'993b2a',PAPER)
for n in range(9):
    q.box(.036,.023-.005*n,.00046,.0006,.0021,.00015,'b14c3e',PAPER)
for n in range(3):
    q.box(.044,.017-.008*n,.00048,.009,.0031,.00016,'91372f',PAPER)
q.rod((.045,-.01,.00035),(.045,-.01,.00062),.004,'983d32',PAPER,12)
q.finish((-.432,.095,.067))

# A cloudy preserving jar. The glaze is made of coloured strips, leaving
# the glass dark enough for the old label and a pale tide mark to show.
q=Part('OldGlass')
q.start((-.009,.0,-.009),.085)
for y,h,r,t,col in [
    (.001,.006,.045,.051,'39413e'),(.006,.014,.051,.054,'677365'),
    (.014,.019,.054,.053,'adb29a'),(.019,.026,.053,.053,'59766c'),
    (.026,.068,.053,.053,'495d55'),(.068,.070,.053,.053,'8e9f85'),
    (.070,.143,.053,.052,'667c72'),(.143,.157,.052,.049,'819388'),
    (.157,.168,.049,.039,'a6aa93'),(.168,.177,.039,.039,'57695b'),
    (.177,.182,.039,.043,'513d29'),(.182,.196,.043,.043,'b28a49'),
    (.196,.199,.043,.041,'755832')]:
    q.rod((0,y,0),(0,h,0),r,col,METAL,26,t)
q.rod((0,.199,0),(0,.1997,0),.037,'a07a45',METAL,24)
for n in range(33):
    a=tau*n/33
    q.rod((.043*cos(a),.184,.043*sin(a)),(.043*cos(a),.193,.043*sin(a)),.00054,'775b41',METAL,5)
# Scrap of the original label with two yellow peaches and a leaf.
for n in range(18):
    def border(i):
        a=-1.08+i*.113
        return (.0535*sin(a),.0535*cos(a))
    ax,az=border(n)
    bx,bz=border(n+1)
    lo=.034+(.002 if n%3==0 else .0)
    hi=.104-(.028 if n==0 else (.014 if n==1 else .0))
    for y0,y1,color in [(lo,lo+.008,'a63724'),(lo+.008,hi,'d7bd78'),(hi,hi+.003,'923725')]:
        q.add([(ax,y0,az),(bx,y0,bz),(bx,y1,bz),(ax,y1,az)],[(0,1,2,3)],color,PAPER)
for x,y in [(-.014,.068),(.014,.063)]:
    q.rod((x,y,.048),(x,y,.054),.015,'df8131',PAPER,10,.014)
    q.pipe([(x-.006,y+.009,.055),(x-.011,y+.004,.055)],.0015,'ecd79b',PAPER)
    q.pipe([(x,y+.015,.054),(x+.006,y+.020,.054),(x+.012,y+.019,.054)],.0024,'687342',PAPER)
# A metal torch, with a recessed reflector and string loop.
q.start((.077,.022,.014),.169)
q.rod((0,0,-.072),(0,0,.046),.0164,'554c41',METAL,12)
for j in range(9):
    z=-.065+j*.011
    q.rod((0,0,z),(0,0,z+.002),.0168,'93836d',METAL,12)
q.rod((0,0,.045),(0,0,.065),.017,'8d7962',METAL,16,.021)
q.rod((0,0,.065),(0,0,.079),.021,'b3ae9e',METAL,16)
q.rod((0,0,.079),(0,0,.080),.018,'4e4b3b',METAL,16)
q.rod((0,0,.080),(0,0,.081),.013,'b8b392',METAL,16)
q.rod((0,0,.081),(0,0,.082),.006,'746746',METAL,10)
q.slab(0,.017,.023,.016,.006,.027,'8e3925',PAINT,.003,.001)
q.pipe([(0,0,-.072),(-.012,-.016,-.092),(-.071,-.019,-.112),(-.087,-.018,-.097),(-.026,-.018,-.096),(0,.002,-.072)],.0023,'584135',FABRIC,6)
q.finish()

# The kraft envelope has no screen-facing icon. Its fibre button and
# cotton cord are the same shapes that used to close the examination bag.
q=Part('ExamBag')
q.start((0,.016,0),-.049)
q.slab(0,0,0,.324,.027,.238,'916a40',PAPER,.008,.004)
q.slab(.0,.012,0,.322,.006,.231,'bb8d59',PAPER,.007,.001)
q.slab(-.129,.015,0,.065,.004,.219,'aa7749',PAPER,.012,.0016)
q.slab(.139,.015,0,.041,.0026,.223,'b38651',PAPER,.009,.0009)
q.box(.006,.01555,.0,.213,.00073,.0014,'93673f',PAPER)
for x in [-.124,-.078]:
    for y,h,r,c in [(.016,.021,.014,'7a3323'),(.021,.0218,.010,'b64a2c'),(.022,.023,.0035,'b99568')]:
        q.rod((x,y,.011),(x,h,.011),r,c,PAPER,12)
q.pipe([(-.074,.020,.0),(-.128,.022,.022),(-.138,.022,.011),(-.129,.022,.0),(-.074,.021,.022),(-.065,.021,.012),(-.071,.021,.0),(-.131,.023,-.001),(-.154,.022,.018),(-.188,-.011,.031),(-.197,-.013,.069)],.00135,'d4be86',FABRIC)
for n in range(2):
    q.start((.016+n*.047,.033+n*.004,.006+n*.008),-.33+n*.5)
    q.slab(0,.001,0,.085,.002,.132,'e8dab3',PAPER,.004,.0005)
    ink=['365866','743b37'][n]
    q.box(0,.00245,-.052,.078,.00051,.016,ink,PAPER)
    q.box(-.019,.00245,-.016,.032,.00058,.041,'5d5851',PAPER)
    q.rod((-.019,.00268,-.023),(-.019,.00324,-.023),.009,'b99b79',PAPER,9)
    for j in range(4):
        q.box(.017,.00255,-.034+.011*j,.034,.00042,.001,ink,PAPER)
    for j in range(3):
        q.box(.0,.00261,.023+.011*j,.065,.00051,.001,ink,PAPER)
    q.pipe([(.018+.014*cos(i*tau/19),.0034,.032+.014*sin(i*tau/19)) for i in range(19)],.0011,'994334',PAPER,5,True)
q.finish((.43,0,.0))
# Tiny red bulb to the side of the lens. Runtime controls the colour.
q=Part('Delayed')
q.rod((0,0,.0),(0,0,-.007),.011,'a53d27',LAMP,12,.009)
q.finish((.0,.3,.09))
output('ReturnSteps06',(1.62,1.,1.94),(.01,.0,.0))
