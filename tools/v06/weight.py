"""East gate, June 2022. A borrowed folding table, bent umbrella and a
second-hand 2 kg spring scale. Geometry in metres, front toward Godot +Z.
Only Tray, Needle, dial graduations and the three stitched books move."""
from pathlib import Path
from math import pi,sin,cos,tau
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from bundles import parcel, crate, hessian, exercise, chair, canopy
clear()
rng=Random(220606)
SEA='285f58'
LIP='689589'
DARK='383e39'
EDGE='948b76'
IVORY='e4dabf'
IRON='484742'
RED='ae3724'
RUST='794f38'
x0=-.315
y0=1.009
z0=.211
q=Part("Beech")
# A patched school ping-pong table. Each board has its own varnish.
for n in range(6):
    z=.154*(n-2.5)
    q.slab(0,.748+sin(n*16)*.0003,z,2.02,.052,.1535,rng.choice(['8d613d','89603c','8c6743','8c6144']),WOOD,.006,.002,0,2)
    for j in range(19):
        x=rng.uniform(-.94,.94)
        d=rng.uniform(.008,.131)
        zz=z+rng.uniform(-.069,.069)
        q.add([(x-d*.3,.775,zz),(x+.34*d,.775,zz-.0016),(x+.66*d,.775,zz+.0015)],[(0,1,2)],rng.choice(['b09466','906d50','583e31']),WOOD)
    for side in [-.917,.917]:
        q.rod((side,.771,z),(side,.7755,z),.0056,IRON,METAL,7)
for k in [-1,1]:
    q.box(.943*k,.689,0,.054,.088,.862,'674a35',WOOD)
    q.box(0,.686,.379*k,1.91,.083,.048,'614536',WOOD)
    for side in [-1,1]:
        x=side*.768
        a=(x+.114*side,.012,k*.379)
        b=(x-.126*side,.705,k*.371)
        q.rod(a,b,.022,'484e48',METAL,9)
        q.rod(a,(x+.096*side,.079,k*.379),.0247,'313a38')
        q.slab(x-.09*side,.69,k*.371,.296,.009,.098,IRON,METAL,.018,.003)
        q.rod((x-.21*side,.712,.376*k),(x,.331,.375*k),.0121,IRON)
        q.rod((x+.043*side,.186,.374*k),(x+.043*side,.186,.001*k),.013,IRON)
        q.box(.962*side,.711,.38*k,.064,.144,.063,'887c62',METAL)
        q.rod((.962*side,.68,.381*k),(1.*side,.68,.381*k),.0092,IRON,METAL,8)
# Cardboard scavenged from a carton. Delta-shaped flaps and split corrugation.
q.start((.319,.563,.480),(.057,.013,-.041))
q.box(0,0,0,.798,.39,.008,'b89b65',PAPER)
q.box(.029,0,.0041,.061,.388,.001,'a5885a',PAPER)
q.box(.067,0,.0042,.003,.388,.001,'c5af78',PAPER)
for j in range(65):
    q.box(j*.0121-.388,-.195,.0,.005,rng.uniform(.002,.011),.0067,'694c34',PAPER)
for x in [-.34,.342]:
    q.pipe([(x,.172,0),(x*.91,.258,-.039),(x*.88,.261,-.145)],.0037,'756344',FABRIC,5)
    q.rod((x,.172,.003),(x,.172,.0055),.008,'493d32',PAPER,8)
q.start()
# Twine, a blue pen with bite marks, shears and a heavy rubber date stamp.
for k in range(14):
    q.rod((.738,.778+k*.006,-.224),(.738,.784+k*.006,-.224),.061+.0023*sin(k*6.951),'b49963' if k%2 else '9b8456',FABRIC,19)
q.rod((.738,.859,-.224),(.738,.863,-.224),.033,'b29a72',PAPER,16)
q.rod((.738,.862,-.224),(.738,.8637,-.224),.024,'574f42',PAPER,16)
q.pipe([(.755,.787,-.17),(.834,.78,-.114),(.872,.778,-.066),(.855,.777,.027),(.724,.777,.055),(.698,.777,.091),(.825,.779,.123),(.862,.777,.177),(.887,.775,.422),(.89,.772,.458),(.89,.705,.47),(.877,.657,.474)],.00266,'c2a56f',FABRIC,5)
q.start((.665,.784,.212),.31)
q.rod((0,.0,-.079),(0,0,.072),.0058,'24395c',PAINT,9)
q.rod((0,.0,.072),(0,0,.084),.006,'b6b083',METAL,8,.0015)
q.rod((0,.0,-.064),(0,0,-.039),.007,'49463d',METAL,8)
q.box(.0,.007,-.045,.003,.002,.047,'bcb995',METAL)
q.start((.552,.779,.282),.15)
q.slab(.0,0,0,.121,.009,.084,'a0412b',PAPER,.004,.002)
q.slab(.0,.006,0,.117,.004,.079,'f0e3cc',PAPER,.004,.001)
for j in range(5):q.box(0,.0083,-.029+j*.012,.102,.00042,.0012,'8e9883',PAPER)
q.start((.755,.781,.246),-.19)
q.slab(.0,.003,0,.071,.014,.042,'303634',PAPER,.006,.002)
q.slab(.0,.014,0,.073,.008,.044,'8a5637',WOOD,.006,.002)
q.rod((0,.018,0),(0,.053,0),.016,'53302a',WOOD,10,.010)
q.rod((0,.053,0),(0,.071,0),.010,'53302a',WOOD,10,.022)
q.rod((0,.071,0),(0,.082,0),.022,'53302a',WOOD,10,.016)
q.start()
q.finish()
# The worn enameled base, its loading column and front bezel.
q=Part("CommonWealth")
q.start((x0,0,0))
for s in [-1,1]:
    for t in [-1,1]:
        q.rod((s*.135,.773,.13*t),(s*.135,.802,.13*t),.019,DARK,PAINT,10)
q.slab(0,.806,0,.374,.026,.335,DARK,METAL,.047,.005)
q.slab(0,.831,0,.36,.044,.322,SEA,METAL,.047,.006)
q.slab(0,.856,0,.314,.012,.3,LIP,METAL,.034,.004)
q.slab(0,1.005,-.062,.249,.323,.175,SEA,METAL,.046,.007)
q.slab(0,1.152,-.062,.212,.069,.207,LIP,METAL,.024,.012)
q.slab(0,1.18,-.032,.165,.062,.126,DARK,METAL,.021,.009)
q.rod((0,1.164,0),(0,1.241,0),.031,'9b9b89',METAL,12)
# Radial strata for the cast shell and folded nickel bezel.
def plate(z,z2,rad,rad2,c,finish=METAL):
    q.rod((0,y0,z),(0,y0,z2),rad,c,finish,72,rad2)
plate(-.05,.036,.12,.181,SEA)
plate(.035,.059,.181,.19,SEA)
plate(.057,.128,.19,.194,SEA)
plate(.127,.17,.194,.195,LIP)
plate(.169,.184,.197,.199,DARK)
plate(.183,.199,.199,.194,'a29679')
plate(.198,.207,.194,.187,'bfb799')
plate(.206,.209,.187,.180,'544f43')
plate(.208,.211,.181,.18,IVORY,PAPER)
for k in range(9):
    a=k*tau/9.+.091
    x=.191*cos(a)
    y=y0+.191*sin(a)
    q.rod((x,y,.19),(x,y,.2066),.0035,DARK,METAL,7)
    q.rod((x,y,.2065),(x,y,.2075),.0024,'aaa68d',METAL,7)
for j in range(27):
    a=rng.uniform(.11,6.01)
    r=rng.uniform(.182,.192)
    q.box(sin(a)*r,y0+cos(a)*r,.2072,rng.uniform(.001,.003),rng.uniform(.002,.011),.0004,RUST,METAL,(0,0,-a))
# Open-wing trademark. Offset so it stays clear of the lower numerals.
for k in [-1,1]:
    q.add([(.0,y0+.055,.2118),(.017*k,y0+.065,.2118),(.024*k,y0+.081,.2118),(.009*k,y0+.075,.2118)],[(0,1,2,3)],SEA)
q.rod((0,y0,.2116),(0,y0,.218),.014,DARK,METAL,18)
q.rod((0,y0,.2179),(0,y0,.2214),.0101,'bb8c57',METAL,18)
q.rod((0,y0,.2211),(0,y0,.2219),.004,'514332',METAL,16)
q.finish()
for name,total,main,color in [('GramMarks',80,5,SEA),('Seats',48,4,'7c150f')]:
    q=Part(name)
    for k in range(total):
        a=k*tau/total
        major=k%main==0
        rad=.1615 if major else .166
        q.box(.0+sin(a)*rad,y0+cos(a)*rad,z0+.00041,.00277 if major else .00147,.022 if major else .011,.0006,RED if major and k%(main*2)==0 else color,PAPER,(0,0,-a))
    q.finish((x0,0,0) if name=='GramMarks' else (x0,0,-.012))
q=Part("Needle")
q.add([(-.0037,.071,0),(-.0005,.173,0),(.0026,.082,0),(.0055,-.046,0),(-.0055,-.046,0)],[(4,3,2,1,0)],'bb2f1c')
q.rod((0,-.045,-.002),(0,-.045,.001),.0099,'a52c1c',METAL,16)
q.finish((x0,y0,.2155))
q=Part("Tray")
q.slab(0,-.021,0,.26,.028,.226,DARK,METAL,.044,.003)
q.slab(0,-.0075,0,.467,.014,.337,'8a9085',METAL,.041,.004)
q.slab(0,-.0013,0,.459,.005,.333,'b7b6a1',METAL,.041,.001)
for side in [-1,1]:
    q.slab(side*.216,.006,0,.009,.014,.274,'8d9086',METAL,.004,.001)
    q.slab(side*.218,.0145,0,.009,.005,.276,'b0b19a',METAL,.004,.001)
for i in range(10):q.box((i-4.5)*.037,.001,0,.002,.001,.263,'abaab0',METAL)
q.finish((x0,1.245,0))
# Printed flyleaves and cover art are on the GPU so they can echo earlier choices.
for i,(bg,rib,t) in enumerate([('305454','bf864c',.039),('b27b51','92392c',.031),('465874','b26b51',.024)]):
    exercise(i,bg,rib,t,(.202+i*.008,.775+sum([.039,.031,.024][:i])+i*.004+t*.5,.086))
q=Part("LastDay")
canopy(q,(-.801,0,-.318))
chair(q,(.459,0,-.763))
parcel(q,(-.632,.774,-.133),-.11,7,.302,.222)
parcel(q,(-.677,1.005,-.091),.171,5,.269,.202)
parcel(q,(.411,.774,-.198),-.24,5,.219,.171)
parcel(q,(.429,.955,-.224),-.103,3,.255,.167)
parcel(q,(-1.196,0,.187),.206,8,.303,.218)
parcel(q,(-1.214,.26,.174),-.188,8,.28,.212)
parcel(q,(-1.237,.524,.173),.29,5,.248,.172)
parcel(q,(-.615,0,.396),-.121,6,.3,.201)
parcel(q,(-.574,.197,.384),.018,7,.278,.217)
crate(q,(.852,.002,.393),.227)
hessian(q,(-1.21,0,-.428),-.098,16)
hessian(q,(1.23,.0,-.358),.201,47)
# Tall hand-lettered sign on an old crate. Folding legs double as handles.
q.start((-.751,1.43,.182),(-.166,-.036,.049))
q.box(0,0,0,.413,.387,.012,'bc945d',PAPER)
q.box(-.194,.01,.0067,.008,.356,.002,'9b794d',PAPER)
q.box(.018,.032,.0066,.398,.007,.001,'a47c50',PAPER)
for i in range(2):
    x=(i-.5)*.274
    q.box(x,-.241,-.018,.022,.712,.027,'776048',WOOD)
    q.box(x,-.611,-.062,.037,.024,.244,'544333',WOOD)
    q.rod((x,.142,.003),(x,.142,.01),.006,DARK,METAL,9)
q.start()
q.finish()
output('ByWeight',(.877,1.624,2.693),(-.027,1.01,.081))
