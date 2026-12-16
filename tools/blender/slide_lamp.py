"""County high school, 2000. Folding classroom overhead projector, a
dented sheet-metal case with a removable glass plate. +Z faces the pupil.
Positions of the separate roller, curtain and optics are set at runtime.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from forms import *

shell='7c9588'
faded='9ba591'
trim='3b5352'
inside='282f2e'
ebony='202628'
tin='8d9183'
nickel='bdc0ac'
card='e0d9b8'
rust='994630'
felt='414036'
brass='ae894d'
flint='345357'

def casing():
    p=Part('Epidiascope')
    for x in (-.16,.16):
        for z in (-.125,.125):
            p.rod((x,.001,z),(x,.016,z),.018,ebony,PAINT,10,.021)
    p.slab(0,.023,0,.414,.017,.359,trim,METAL,.013)
    p.slab(0,.094,0,.411,.13,.354,shell,METAL,.014)
    p.slab(0,.145,0,.414,.042,.358,faded,METAL,.014)
    p.slab(0,.165,0,.421,.009,.362,inside,METAL,.011)
    p.slab(0,.171,0,.421,.009,.362,faded,METAL,.011)
    p.slab(.016,.178,0,.299,.012,.302,trim,METAL,.008)
    p.slab(.016,.183,0,.282,.006,.285,'969785',PAINT,.004)
    for a in [-1,1]:
        p.box(.2057*a,.086,.009,.0023,.073,.214,inside)
        for i in range(16):
            p.box(.207*a,.087,i*.013-.089,.0048,.074,.0051,shell,METAL,.184)
        for b in [-1,1]:
            p.box(.206*a,.087,.009+.111*b,.003,.079,.009,shell,METAL)
            for y in [.056,.119]:
                p.rod((.206*a,y,b*.153),(.209*a,y,b*.153),.004,tin)
    # Vent grille. Two independent rocker switches for fan and lamp.
    for j in range(14):
        p.slab(-.169+j*.011,.084,.1773,.005,.0017,.061,inside,PAINT,.002,.0003,(pi/2,0,0))
    p.slab(.113,.086,.178,.143,.004,.061,trim,METAL,.005,.001,(pi/2,0,0))
    for k,col in enumerate([rust,ebony]):
        x=.076+.037*k
        p.box(x,.084,.183,.026,.014,.038,inside,PAINT,(pi*.5,0,0))
        p.slab(x,.084,.187,.02,.015,.031,col,PAINT,.004,.001,(1.32,0,0))
        p.box(x,.092,.196,.002,.007,.001,card)
    for r,c,z in [(.009,inside,.185),(.0063,brass,.187)]:
        p.rod((.156,.086,.179),(.156,.086,z),r,c,PAINT,12)
    # Ceramic asset tag, twin paper tape repairs and retractable handle.
    p.slab(.0,.087,.178,.058,.003,.023,card,PAPER,.001,.0005,(pi/2,0.,.035))
    for j in range(2):
        p.box(-.003,.092-j*.009,.1798,.038-j*.009,.0015,.0005,rust)
    for x in [-.088,.088]:
        p.box(x,.032,.179,.03,.023,.009,tin,METAL)
        p.rod((x,.032,.183),(x,.025,.202),.0036,inside)
    p.rod((-.09,.025,.202),(.09,.025,.202),.006,tin)
    p.slab(0,.025,.202,.138,.024,.021,ebony,PAINT,.009)
    # Metal carrier, rack, knurled thumb wheel and felt bump stops.
    p.slab(-.171,.192,-.06,.052,.035,.078,trim,METAL,.005)
    p.box(-.171,.418,-.06,.027,.446,.024,tin,METAL)
    p.box(-.171,.414,-.047,.013,.412,.003,inside)
    for j in range(26):
        p.box(-.171,.432+j*.007,-.043,.014,.002,.004,brass)
    p.slab(-.171,.649,-.06,.034,.018,.034,ebony,PAINT,.004)
    p.slab(-.171,.554,-.06,.045,.1,.049,trim,METAL,.005)
    p.rod((-.214,.55,-.034),(-.126,.55,-.034),.033,inside,METAL,18)
    p.rod((-.218,.55,-.034),(-.211,.55,-.034),.025,nickel,METAL,18)
    for i in range(23):
        a=i*tau/23
        p.rod((-.214,.55+.033*cos(a),-.034+.033*sin(a)),(-.192,.55+.033*cos(a),-.034+.033*sin(a)),.0021,felt,PAINT,5)
    p.slab(-.095,.536,-.052,.143,.037,.03,faded,METAL,.006)
    p.slab(-.056,.536,-.03,.055,.044,.073,faded,METAL,.008)
    for y,r,h,c in [(.47,.044,.018,inside),(.489,.052,.006,brass),(.496,.053,.039,ebony),
                    (.531,.063,.017,shell),(.548,.052,.013,inside),(.56,.046,.004,flint)]:
        p.rod((.016,y,.0),(.016,y+h,.0),r,c,METAL,28)
    p.rod((.016,.464,0),(.016,.47,0),.037,flint,METAL,24,.042)
    for i in [-1,1]:
        p.slab(.016+.064*i,.557,.005,.012,.056,.093,trim,METAL,.004)
        p.rod((.016+i*.069,.574,.046),(.016+i*.077,.574,.046),.011,brass,METAL,10)
    # Forward-folded mirror cover, glass, crimped corners.
    p.start((.016,.616,.004),(-.859,0.,0.))
    p.slab(0,0,0,.148,.015,.151,shell,METAL,.009)
    p.slab(0,-.009,0,.135,.005,.137,ebony,PAINT,.004)
    p.slab(0,-.012,0,.123,.003,.129,'aeb5a4',METAL,.003)
    for x in [-.063,.063]:
        p.box(x,-.014,.0,.006,.004,.084,tin,METAL)
    p.slab(0,.008,-.011,.085,.002,.028,trim,PAINT,.002)
    p.start()
    p.slab(-.174,.177,.072,.039,.003,.108,card,PAPER,.001,.0004,.036)
    for k in range(3):
        p.box(-.174,.179,.054+.015*k,.029,.001,.0012,trim)
    p.box(.192,.179,.117,.027,.005,.063,brass,PAPER,-.139)
    p.pipe([(.17,.061,-.156),(.217,.048,-.187),(.26,.011,-.186),(.301,-.12,-.196),
            (.298,-.482,-.19),(.326,-.736,-.248),(.454,-.779,-.342),(.601,-.78,-.318),
            (.586,-.778,-.234),(.438,-.781,-.225),(.417,-.78,-.297),(.563,-.782,-.362),
            (.813,-.783,-.25),(1.277,-.785,-.339),(1.296,-.786,-.897),(1.191,-.786,-1.548)],.005,inside,PAINT)
    p.finish()

def roller():
    p=Part('RollBlind')
    p.rod((-1.425,0,0),(1.425,0,0),.039,'757c6b',METAL,12)
    p.box(0,-.004,.031,2.824,.018,.035,trim)
    for x in [-1.394,1.394]:
        p.box(x,0,-.063,.044,.059,.213,tin,METAL)
        p.box(x,.008,-.164,.072,.135,.014,trim,METAL)
        p.rod((x,0,0),(x+(.028 if x>0 else -.028),0,0),.046,inside,PAINT,12)
    p.finish()
    p=Part('CanvasEdge')
    for x in [-1,1]:
        p.box(x*1.348,0.,-.01,.045,1.541,.017,ebony,FABRIC)
        p.box(x*1.338,0.,0.,.0014,1.497,.0015,tin,FABRIC)
        p.box(0,x*.758,-.01,2.67,.052,.015,ebony,FABRIC)
        p.box(0,x*.751,0.,2.66,.0014,.0015,tin,FABRIC)
    p.rod((-1.39,-.788,-.004),(1.39,-.788,-.004),.018,trim,METAL,10)
    p.pipe([(-.062,-.79,.0),(-.015,-.871,.006),(.02,-.873,.004),(.069,-.79,.0)],.0025,tin,FABRIC)
    p.rod((.0,-.875,.0),(-.003,-.943,.012),.007,brass)
    p.finish()

if __name__=='__main__':
    clear()
    casing()
    roller()
    output('SlideLamp07',(.608,.771,.782),(0.,.325,.0))
