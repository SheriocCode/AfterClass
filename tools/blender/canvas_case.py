"""Pieces laid on the old paper label of the station table.
Objects are modelled around their bottom centres, in metres.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from coach_station import *

def luggage():
    p=Part('Case')
    sand='9e8056'
    check='886c50'
    p.slab(0,.031,0,.841,.052,.534,leather,FABRIC,.064,.009)
    p.slab(0,.056,0,.813,.011,.508,'a88b60',FABRIC,.046,.002)
    # A woven lining, worn to pale stripes where the schoolbooks used to sit.
    for j in range(5):
        for k in range(3):
            x=(j-2)*.151
            z=(k-1)*.151
            p.slab(x,.061,z,.1496,.002,.1489,['b59b77','aa8762'][(j+k)%2],FABRIC,.006,.0002)
            for s in [-1,1]:
                p.box(x+s*.061,.0623,z,.0014,.00034,.146,sand,FABRIC)
                p.box(x,.0627,z+s*.061,.146,.00042,.0014,check,FABRIC)
    for side in [-1,1]:
        z=side*.248
        p.box(0,.108,z,.763,.112,.025,leather,FABRIC)
        p.box(0,.151,z,.79,.018,.026,'9d6846',FABRIC)
        p.box(.397*side,.103,.0,.035,.116,.469,leather,FABRIC)
        p.box(.396*side,.155,0,.037,.016,.462,'8f5939',FABRIC)
        for d in [-1,1]:
            p.rod((side*.382,.032,d*.232),(side*.382,.165,d*.232),.031,brass,METAL,12)
            p.rod((side*.382,.126,d*.268),(side*.382,.126,d*.276),.0069,steel,METAL,9)
            p.box(d*.246,.084,z+side*.019,.046,.076,.03,brass,METAL)
            p.box(d*.246,.119,z+side*.034,.029,.043,.009,steel)
        p.rod((side*.079,.106,.268),(side*.079,.106,.303),.013,brass,METAL)
        for i in range(28):
            p.box(-.344+i*.025,.118,z+side*.01271,.012,.002,.001,'c3955b',FABRIC)
    p.pipe([(-.083,.106,.286),(-.071,.106,.322),(-.043,.106,.332),(.041,.106,.333),(.068,.106,.323),(.083,.106,.29)],.014,darkwood,FABRIC,10)
    p.finish()
    p=Part('Cover')
    p.slab(.0,.048,.25,.843,.097,.531,leather,FABRIC,.057,.013)
    p.slab(.0,-.001,.25,.787,.011,.462,'bda27b',FABRIC,.028,.002)
    for d in [-1,1]:
        p.box(.246*d,-.013,.25,.033,.01,.474,'805139',FABRIC)
        p.box(.246*d,.109,.253,.043,.026,.496,'5e3d2f',FABRIC)
        p.box(.246*d,.035,.51,.044,.16,.033,leather,FABRIC)
        p.box(.246*d,-.011,.522,.051,.057,.026,brass,METAL)
        for z in [.039,.468]:
            p.box(.247*d,-.019,z,.062,.009,.029,'916244',FABRIC)
        for i in range(6):
            p.rod((.247*d,.115,.286+i*.031),(.247*d,.125,.286+i*.031),.004,black,PAINT,9)
    for j in range(14):
        p.box(-.342+j*.052,-.008,.098,.048,.004,.009,'8a6c51',FABRIC)
    p.slab(.0,-.014,.318,.354,.008,.167,cream,PAPER,.006,.002)
    p.slab(.148,.101,.328,.127,.009,.088,cream,PAPER,.005,.001,-.259)
    p.box(-.069,.105,.087,.12,.009,.035,'b14231',PAPER,.196)
    p.finish((.0,.162,-.25))

def album():
    p=Part('Album')
    p.slab(0,.015,.0,.423,.029,.278,'5b4835',PAPER,.013,.003)
    for j in range(9):
        p.slab(.003,.032+j*.0039,.0,.414,.003,.269,pick([paper,cream,'bfa57c']),PAPER,.003,.001,u(-.017,.013))
    p.slab(.0,.073,.0,.432,.016,.283,'936847',WOOD,.008,.002)
    p.slab(-.031,.081,.0,.301,.006,.206,'cbb891',PAPER,.004,.0004,.066)
    p.box(-.182,.043,.0,.049,.078,.291,darkwood,FABRIC)
    for k in [-1,1]:
        x=k*.158
        p.box(x,.091,.0,.019,.01,.295,'474436',FABRIC)
        p.box(x,.051,-.143,.019,.083,.009,'474436',FABRIC)
        p.box(x,.051,.144,.019,.083,.009,'474436',FABRIC)
    for x in [-.116,-.098,-.083]:p.rod((x,.085,-.044),(x+.009,.086,.047),.0035,iron,PAINT,6)
    p.box(-.048,.086,.059,.188,.001,.004,'996047',PAINT,.071)
    p.finish()
    p=Part('Coat')
    # Folded blue shirt, the collar is stitched on the shorter arm of the L.
    blue='45576b'
    p.slab(-.0755,.039,0,.14,.077,.289,blue,FABRIC,.028,.017)
    p.slab(.022,.041,-.0755,.225,.082,.141,'495b72',FABRIC,.026,.018)
    p.slab(.0,.083,-.0755,.267,.024,.121,'4d6077',FABRIC,.012,.009)
    p.slab(-.0755,.081,.037,.109,.026,.184,'41546b',FABRIC,.015,.011)
    for x in [-.128,-.115]:
        p.box(x,.092,.031,.007,.004,.181,'b0b8b3',FABRIC)
    for j in range(3):
        p.rod((-.039,.094,-.035+j*.057),(-.039,.097,-.035+j*.057),.008,'bfc1aa',PAINT,11)
    p.add([[.002,.097,-.114],[.083,.096,-.117],[.042,.097,-.044]],[(0,1,2)],milk,FABRIC)
    p.add([[.083,.096,-.117],[.128,.097,-.105],[.091,.097,-.052]],[(0,1,2)],milk,FABRIC)
    for k in range(4):
        p.rod((.002+k*.027,.095,-.041),(.015+k*.027,.095,-.05),.0018,bluegrey,FABRIC,5)
    p.finish()
    p=Part('Cloth')
    for j in range(4):
        tone=['adb6a0','efe5c3','557d73','cad1b6'][j]
        p.slab(.001*j,.015+.024*j,.002*j,.265,.029,.125,tone,FABRIC,.018,.01,.017*j)
    for x in [-.097,-.081,.076,.089,.098]:
        p.box(x,.103,.006,.005,.004,.116,'578e86',FABRIC,.033)
    flower(p,-.027,.104,.022,'b45248',.014)
    flower(p,.015,.105,-.01,brick,.016)
    p.finish()

def breakfast():
    p=Part("Eggs")
    for k in [-1,1]:
        p.start((k*.071,0.,0.),.038*k)
        p.slab(.0,.009,0,.132,.018,.129,'ad8a58',PAPER,.007,.003)
        for d in [-1,1]:
            p.box(.0,.041,d*.061,.129,.081,.008,'ae8a5d',PAPER,(.08*d,0,0))
            p.box(d*.064,.047,.0,.004,.084,.119,'c89f67',PAPER,(0,0,-.079*d))
            p.box(.002,.07,d*.067,.125,.029,.009,'d1b07b',PAPER)
        for i,(x,z) in enumerate([(-.029,-.024),(.025,-.028),(.002,.024)]):
            center=(x,.053+.009*i,z)
            oval(p,center,(.028,.043,.029),pick(['b06d32','965830','ba7d47']),PAINT,(.0,u(-.26,.63),u(-.167,.153)),n=15,h=9)
            p.pipe([(x-.014,.088+i*.007,z-.007),(x-.003,.095+i*.008,z-.005),(x+.003,.095+i*.008,z+.006),(x+.01,.088+i*.008,z+.008)],.0014,'63391f',PAINT)
        p.pipe([(-.061,.058,.026),(-.064,.101,.026),(.043,.105,.034),(.061,.104,.035),(.064,.046,.035)],.003,'d6b77d',FABRIC,6)
    p.finish()
    p=Part("LunchTin")
    p.slab(0,.04,.0,.257,.081,.132,'899690',METAL,.039,.009)
    p.slab(0,.081,0,.268,.036,.14,'a4b2a7',METAL,.036,.011)
    p.slab(0,.1,.0,.241,.012,.114,'aebeb3',METAL,.032,.006)
    p.slab(0,.107,.0,.211,.006,.089,'8c9c94',METAL,.024,.002)
    p.slab(.014,.111,.001,.172,.004,.078,'9caba0',METAL,.022,.001)
    for d in [-1,1]:
        p.box(.0,.079,.069*d,.054,.039,.013,iron,METAL)
        p.box(.0,.088,.078*d,.042,.018,.007,steel,METAL)
    # Elastic from the cuffs holds the lid on.
    p.box(.05,.115,.0,.013,.004,.139,'9c4940',FABRIC)
    for d in [-1,1]:p.box(.05,.067,d*.07,.013,.101,.005,'9c4940',FABRIC)
    p.finish()
    p=Part("PencilTin")
    p.slab(.0,.038,0,.263,.071,.116,'2d515a',METAL,.019,.009)
    p.slab(.0,.077,.0,.267,.03,.119,'3b626b',METAL,.014,.004)
    p.slab(.0,.094,.0,.245,.004,.096,'a6aa95',PAPER,.006,.001)
    for k in range(4):
        x=-.083+k*.054
        p.slab(x,.098,.0,.026,.002,.054,'426e77',PAINT,.003,.0003)
        for h in range(3):p.box(x,.0995,.013-h*.011,.018,.001,.005,cream)
    p.rod((-.121,.101,.037),(.122,.101,.037),.003,brick)
    p.box(-.006,.103,.0,.011,.007,.121,'d79660',FABRIC)
    p.finish()

if __name__=='__main__':
    clear()
    luggage()
    album()
    breakfast()
    output("CanvasCase07",(.023,1.238,.303),(.0,.046,-.033))
