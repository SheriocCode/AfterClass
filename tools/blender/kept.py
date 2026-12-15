"""Small story props. Blender 4.5. Local origin is at the attachment point on each object."""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(41)
gold='c5a66c'; iron='4a4e46'; red='953e30'; teal='2a5e61'; cream='ead7ad'
def tin():
    p=Part("MintTin")
    for y,h,w,d,r,c in [(-.035,.004,.192,.124,.015,'ac9c7d'),(-.031,.006,.189,.123,.015,'c8ae7c'),(.001,.062,.189,.122,.015,teal),
            (.021,.002,.191,.125,.016,gold),(.025,.004,.193,.126,.016,'ae8a59'),(.033,.014,.196,.128,.017,'dbbf8c'),
            (.04,.003,.186,.119,.014,gold),(.042,.002,.179,.113,.012,teal),(.0435,.0015,.17,.104,.011,cream)]:
        p.slab(0,y,0,w,h,d,c,METAL,r,min(.002,h*.35),steps=6)
    for s in [-1,1]:
        p.box(s*.068,.04465,0,.001,.0005,.072,red)
        p.box(0,.04465,s*.036,.137,.0005,.001,red)
        p.box(0,.009,s*.0614,.159,.002,.0006,'d2b178')
        for t in [-1,1]:
            p.rod((s*.068,.0442,t*.036),(s*.068,.0451,t*.036),.0023,red,sides=10)
            p.rod((s*.068,.0451,t*.036),(s*.068,.0453,t*.036),.001,cream,sides=7)
        for j in range(6):
            a=j*tau/6
            p.slab(s*.075+.004*cos(a),.0447,.004*sin(a),.007,.0006,.0028,teal,PAINT,.0012,0,-a,2)
    p.box(.046,.028,-.0645,.019,.023,.0011,'9f4c37',PAPER)
    p.box(.046,.041,-.057,.019,.0011,.015,'a2573f',PAPER)
    for j in range(15):
        p.box(rng.uniform(-.071,.071),rng.uniform(-.022,.021),-.0613,rng.uniform(.001,.005),.0008,.0005,'a3946d')
    p.finish((.234,.038,.119))
def sketchbook():
    p=Part("RedSketchbook")
    p.slab(0,-.011,0,.239,.005,.305,'744038',FABRIC,.011,.001)
    p.slab(0,.002,0,.231,.021,.298,'dac7a3',PAPER,.006,.001)
    for i in range(8):
        p.box(.004,-.008+i*.0026,-.149,.211,.0006,.001,'b19977')
        p.box(.115,-.008+i*.0026,0,.001,.0006,.287,'b19977')
    p.slab(0,.015,0,.241,.005,.306,'97443b',FABRIC,.012,.001)
    p.slab(-.109,.003,0,.025,.033,.306,'632f2d',FABRIC,.007,.005)
    for x in [-.094,.111]:p.box(x,.01775,0,.001,.0007,.288,'ac865e',FABRIC)
    for s in [-1,1]:
        p.box(.008,.0177,.142*s,.208,.0008,.001,'bfa375')
        p.slab(.079,.018,.142*s,.023,.0012,.016,'c7ab72',METAL,.005,.0003,steps=2)
        p.box(-.075,.018,.135*s,.054,.001,.017,'bda97d',PAPER,.237*s)
    p.slab(.008,.018,-.046,.136,.001,.068,'7d332c',FABRIC,.009,.0002)
    for i in range(8):
        p.pipe([(-.095,.019,-.134+i*.036),(-.123,.021,-.134+i*.036),(-.126,-.013,-.134+i*.036),(-.106,-.015,-.134+i*.036)],.0011,'8e7b5c',METAL,5)
    p.finish((-.037,.014,.12))
def eraser():
    p=Part("Felt")
    p.slab(0,0,.032,.376,.046,.158,'6d4930',WOOD,.017,.007,(pi/2,0,0))
    p.slab(0,0,.065,.344,.029,.127,'ad7749',WOOD,.025,.006,(pi/2,0,0))
    p.slab(0,0,.082,.261,.009,.079,'875732',WOOD,.021,.003,(pi/2,0,0))
    for s in [-1,1]:
        p.rod((.147*s,0,.074),(.147*s,0,.084),.009,iron)
    for j in range(11):
        p.slab(0,(j-5)*.014,.003,.353,.053,.013,rng.choice(['3c4941','35453e','64604f']),FABRIC,.005,.003,(pi/2,0,0),2)
    for x in [-.157,-.137,.135]:
        p.box(x,.011,.08,.013,.066,.001,'cfa271',WOOD,.038)
    p.finish((.029,.091,-.091))
def returned():
    p=Part("Pinboard")
    # Thin hardboard with small brass pins, cord and a dated work label.
    p.slab(0,0,0,.924,.021,.693,'8f6741',WOOD,.024,.003,(pi/2,0,0))
    p.slab(0,0,.013,.904,.01,.674,'bf9b69',PAPER,.011,.001,(pi/2,0,0))
    p.slab(.015,.034,.021,.802,.006,.563,'e8d8b8',PAPER,.008,.001,(pi/2,0,0))
    p.slab(-.004,.016,.026,.785,.004,.553,'efe0c0',PAPER,.007,.001,(pi/2,0,0))
    p.slab(.173,-.302,.022,.391,.005,.067,'dfc99e',PAPER,.007,.001,(pi/2,0,0))
    for s in [-1,1]:
        p.pipe([(.412*s,.313,.029),(.194*s,.433,0),(0,.455,0)],.004,'9d7549',FABRIC,6)
        p.slab(s*.316,.288,.031,.054,.01,.078,'d6c495',PAPER,.003,.001,(pi/2,0,s*.218),1)
        for x,y in [(.417,.309),(.414,-.302),(.319,.272)]:
            p.rod((s*x,y,.015),(s*x,y,.045),.009,'a65539',sides=10,r2=.013)
    p.finish((-.625,.38,-.02))
def blossoms():
    p=Part("FirstLeaves")
    for j in range(14):
        x=rng.uniform(-15.6,-6.1)
        z=rng.uniform(-9,9)
        y=rng.uniform(1.21,4.71)
        for k in range(14):
            center=V((x+rng.uniform(-1.52,1.48),y+rng.uniform(-1.63,1.534),z+rng.uniform(-1.21,1.34)))
            for n in range(14):
                t=center+V((rng.uniform(-.528,.532),rng.uniform(-.48,.48),rng.uniform(-.57,.57)))
                a=rng.uniform(0,tau)
                u=V((.157*cos(a),rng.uniform(-.126,.132),.176*sin(a)))
                w=V((-.074*sin(a),rng.uniform(-.086,.073),.087*cos(a)))
                p.add([t+u,t+w,t-u,t-w+V((0,.046,0))],[(0,1,2),(0,2,3)],rng.choice(['6a8248','748c4d','66844d','b7b676','97a15d','d4cda1']),FOLIAGE)
    p.finish()
tin()
sketchbook()
eraser()
returned()
blossoms()
def tape():
    # Compact cassette shell, reels and a pencil stub, separate for manual winding.
    p=Part("TapeCase")
    for z,d,c in [(0,.012,'333333'),(.006,.0018,'554e45'),(.007,.0012,'302d2a')]:
        p.slab(0,0,z,.109,d,.068,c,PAINT,.004,.00044,(pi/2,0,0),4)
    p.slab(0,.0038,.00792,.097,.0008,.049,'dfc794',PAPER,.004,.0002,(pi/2,0,0),4)
    for h,c in [(.0238,'a43b2c'),(.021,'c37538'),(-.0167,'366a72'),(-.0189,'a23e2e')]:
        p.box(0,h,.0085,.094,.0019,.00028,c)
    p.slab(0,.0018,.00849,.068,.0009,.0264,'392f29',METAL,.012,.00025,(pi/2,0,0),6)
    p.slab(0,.0018,.009,.031,.0004,.019,'756556',PAINT,.006,.00009,(pi/2,0,0),4)
    for s in [-1,1]:
        p.rod((s*.0213,.0018,.0085),(s*.0213,.0018,.0097),.0122,'302726',sides=28)
        p.rod((s*.0213,.0018,.0097),(s*.0213,.0018,.0098),.0108,'756253',sides=28)
        for t in [-1,1]:
            x=.05*s
            y=.0295*t
            p.rod((x,y,.00721),(x,y,.008),.00173,'837a66',sides=10)
            for a in [.677,2.248]:
                p.box(x,y,.00807,.00249,.00039,.00021,'242325',METAL,(0,0,a))
        for x in [.023,.015]:
            p.rod((s*x,-.0275,.0081),(s*x,-.0275,.00973),.0023,'1d1c19',sides=16)
        p.box(.043*s,.005,.00844,.006,.006,.00031,'a43b30')
        for i in range(9):p.box(s*.052,.012-i*.0025,.0079,.003,.0012,.00094,'45433d')
    p.box(0,-.0274,.0081,.07,.0116,.0017,'49433d')
    p.box(0,-.0251,.0091,.0233,.0058,.00042,'9d8a61',METAL)
    for i in range(-4,5):
        p.box(i*.00266,.0018,.00932,.00026,.0018 if i%2 else .003,.00022,'ded3af')
    p.finish((0,.103,.196))
    p=Part("Spindle")
    p.rod((0,0,0),(0,0,.001),.0097,'362d28',sides=28)
    p.rod((0,0,.001),(0,0,.0015),.0079,'d4c9a8',sides=24)
    p.rod((0,0,.0015),(0,0,.002),.0062,'211d1a',sides=24)
    for j in range(6):
        a=j*tau/6
        p.box(.00556*cos(a),.00556*sin(a),.002,.0025,.0018,.00072,'e8dabb',PAINT,(0,0,a))
    p.box(0,.0078,.002,.0018,.004,.00053,'356b90')
    p.finish((-.0213,.1048,.206))
    p=Part("TapePencil")
    p.rod((0,0,.0002),(0,0,.049),.0049,'c99a46',WOOD,6)
    p.rod((0,0,.046),(0,0,.05),.00493,'bdb195',METAL,12)
    p.rod((0,0,.05),(0,0,.053),.00476,'743434',FABRIC,10)
    p.rod((0,0,.052),(0,0,.054),.00457,'a04b38',FABRIC,12)
    p.box(.001,-.0042,.042,.0018,.00063,.0061,'345172')
    p.finish((-.0213,.1048,.209))
tape()
output('Kept06',(.24,.64,1.086),(-.172,.252,.117))
