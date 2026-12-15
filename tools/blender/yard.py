"""Model the family door once. It is the same door in the upstairs corridor and in the yard.
Compact reusable geometry for the rows of chairs, lamps and ceremonial signs.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(141212)
steel='34383d'
iron='28272d'
worn='584f4a'
brass='96714b'
def chair():
    q=Part("MeetingSeat")
    q.slab(0,.443,0,.545,.036,.47,'916440',WOOD,.039,0,steps=2)
    # Bent, slightly tapered ply back, with a chipped top edge.
    for s in [-1,1]:
        x=.208*s
        q.pipe([(s*.227,.009,.211),(x,.434,.174),(x,.745,.197),(x,.963,.231)],.019,steel,METAL,6)
        q.rod((s*.225,.007,-.199),(x,.428,-.17),.019,steel,sides=6)
        q.box(x,.224,0,.025,.025,.367,steel,METAL)
        q.box(x,.396,0,.032,.045,.391,worn,METAL)
        for z in [-.199,.206]:
            q.box(.226*s,.019,z,.045,.037,.044,iron,METAL)
        q.rod((x,.888,.193),(x,.889,.247),.011,brass,sides=6)
    q.rod((-.211,.37,-.179),(.211,.37,-.179),.013,steel,sides=5)
    q.rod((-.211,.398,.173),(.211,.398,.173),.016,steel,sides=5)
    verts=[]
    faces=[]
    for i in range(9):
        t=(i-4)*.25
        for y,z in [(.784,-.018),(1.,-.018),(1.,.018),(.784,.018)]:
            h=y-.016*t*t
            if i in (0,8): h+=.022 if y<.8 else -.026
            verts.append((t*.288,h,.231-.039*t*t+(h-.89)*.184+z))
        if i<8:
            for j in range(4):
                a=i*4+j;b=i*4+(j+1)%4
                faces.append((a,b,b+4,a+4))
    q.add(verts,faces+[(3,2,1,0),(32,33,34,35)],'925e3f',WOOD)
    q.finish((-1.79,0,0))

    q=Part("SundayCoat")
    # An empty uniform draped over the bentwood back. No human silhouette.
    ribs=[(.639,.253,.226),(.768,.259,.245),(.926,.26,.221),(1.01,.192,.212),
          (1.048,.137,.17),(1.012,.09,.151),(.914,.073,.167),(.767,.06,.161)]
    for c in range(7):
        pts=[]
        for k,(y,z,w) in enumerate(ribs):
            u=(c-3)/3.
            pts.append((w*u,y-.053*u*u+.012*sin(c*6.3+k*3.5),z+.037-.022*u*u+.017*sin(c*9.25+k*.21)))
        if c:
            q.add(left+pts,[(i,i+1,i+9,i+8) for i in range(7)],'273755' if c%3 else '26334c',FABRIC,True)
        left=pts
    for s in [-1,1]:
        q.pipe([(.115*s,1.001,.211),(.195*s,.96,.219),(.229*s,.811,.214),(.254*s,.646,.212),(.226*s,.563,.227)],[.064,.069,.057,.062,.044],'283958',FABRIC,6)
        for j in [-.012,.012]:
            q.pipe([(.148*s+j,.996,.26),(.183*s+j,.931,.28),(.211*s+j,.804,.265),(.24*s+j,.639,.268),(.215*s+j,.574,.274)],.0065,'b0aca0',FABRIC,4)
        q.pipe([(.13*s,.893,.304),(0,.889,.316)],.018,'c8baa4',FABRIC,4)
    q.finish((-1.79,0,0))

def furniture():
    q=Part("CourtyardLight")
    q.rod((0,0,0),(0,5.02,0),.065,'3a3e42',METAL,10,.043)
    q.rod((0,.034,0),(0,.494,0),.113,'454649',METAL,10,.086)
    for y,r in [(.016,.14),(.47,.092),(4.92,.055)]:q.rod((0,y,0),(0,y+.049,0),r,'595953')
    q.pipe([(0,4.9,0),(0,5.05,0),(.055,5.18,0),(.146,5.237,0),(.522,5.26,0)],.044,steel,METAL,8)
    q.slab(.57,5.246,0,.59,.117,.244,'4c4c51',METAL,.092,.02,-.002)
    q.slab(.604,5.175,0,.428,.06,.195,'e3e9f6',LAMP,.073,.02)
    for j in range(3):q.box(.4+.21*j,5.141,0,.012,.011,.191,'57606b',METAL)
    q.finish((-6.7,0,-2.4))
    # The shader uses the local space of the two faces as a paper coordinate.
    q=Part("NamePost")
    q.rod((0,-.682,0),(0,-.127,0),.009,'49423b',sides=6)
    q.box(0,0,.001,.82,.257,.021,'ede2c5',PAPER)
    q.box(0,.131,.001,.823,.007,.023,'8b7a63',WOOD)
    q.finish((0,1.19,0))
    q=Part("SeventhStand")
    q.slab(0,.039,0,.457,.064,.39,steel,METAL,.035,.009)
    q.rod((0,.068,0),(0,.947,0),.038,'484844',METAL,10)
    q.rod((0,.057,0),(0,.196,0),.077,'585453',METAL,10,.049)
    q.slab(0,.948,0,.538,.061,.387,'613e2b',WOOD,.022,.005)
    q.slab(0,.978,0,.642,.043,.443,'a37748',WOOD,.025,.006)
    q.slab(0,1.002,0,.33,.005,.25,'d9c59a',PAPER,.005,.0)
    q.box(0,1.0055,0,.32,.002,.243,'efe2c4',PAPER)
    for z in [-.096,.096]:q.box(0,1.007,z,.297,.0008,.001,'ac8061')
    for k in range(4):
        q.box(-.111+k*.011,1.007,-.086,.006,.0007,.008,'b76b45')
    q.finish((-1.31,0,-.14))

    q=Part("SigningTable")
    q.slab(0,.831,0,1.62,.094,.786,'986a40',WOOD,.022,.011)
    q.slab(0,.866,0,1.623,.009,.79,'b88a58',WOOD,.021,.001)
    q.box(0,.675,0,1.48,.238,.693,'744933',WOOD)
    for s in [-1,1]:
        x=.72*s
        q.box(x,.326,0,.088,.621,.468,'46423f',METAL)
        q.slab(x,.048,0,.115,.096,.773,'3f3d3e',METAL,.029,.005)
        q.slab(.349*s,.676,.359,.685,.025,.201,'91603d',WOOD,.012,.004,(pi/2,0,0))
        q.pipe([(.27*s,.683,.373),(.27*s,.682,.411),(.431*s,.682,.411),(.431*s,.682,.373)],.009,brass)
    q.box(0,.248,.034,1.4,.12,.018,'764e36',WOOD)
    # Folded place-card support, thin carbon pack, vermilion inkpad and uncapped pen.
    q.slab(0,.889,.042,.709,.024,.238,'574841',WOOD,.01,.002)
    for s in [-1,1]:q.box(0,1.033,.03+s*.036,.665,.289,.009,'e2c399',PAPER,(-.25*s,0,0))
    q.slab(.564,.905,.034,.183,.048,.26,'862e2a',PAINT,.017,.005,.09)
    q.slab(.564,.931,.034,.156,.012,.226,'b03120',PAINT,.015,.001,.09)
    for j in range(8):
        q.box(-.524,.88+.004*j,.111,.288,.004,.196,'e0d6b7' if j%2 else 'b4ab8b',PAPER,.013*j)
    for j in range(6):q.box(-.538,.912,.036+.028*j,.212,.001,.001,'92634c')
    q.rod((.433,.887,.224),(.514,.887,.345),.008,'1f262a')
    q.rod((.423,.887,.208),(.433,.887,.224),.002,brass,METAL,7,.008)
    q.finish((0,0,-3.2))

def home():
    q=Part("Flat402")
    # All dimensions here are courtyard scale. Face of the casing at z=.4.
    walnut='62322b'
    lacquer='79382d'
    q.box(0,5.18,-.12,6.41,10.36,.73,'281f22',WOOD)
    for s in [-1,1]:
        x=s*3.059
        q.slab(x,5.221,.217,.339,10.44,.349,'52312b',WOOD,.043,.01)
        q.box(x+s*.108,5.224,.394,.051,10.429,.038,'704637',WOOD)
        q.box(x-s*.125,5.107,.395,.064,10.194,.035,'805338',WOOD)
        for y in [.371,3.58,6.821,9.92]:
            q.rod((x,y,.331),(x,y,.4),.028,brass,sides=9)
    q.box(0,10.344,.223,6.545,.319,.399,'58322b',WOOD)
    q.box(0,10.52,.239,6.68,.086,.452,'7a5040',WOOD)
    q.box(-.031,5.104,.266,5.72,10.042,.213,lacquer,WOOD)
    # Routered profile and brass inlay in the two inset leaves.
    for y in [2.537,7.793]:
        q.slab(0,y,.392,4.881,.102,4.089,'512921',WOOD,.097,.029,(pi/2,0,0))
        q.slab(0,y,.445,4.638,.116,3.876,walnut,WOOD,.077,.033,(pi/2,0,0))
        q.slab(0,y,.503,4.375,.093,3.608,'72342d',WOOD,.055,.02,(pi/2,0,0))
        for s in [-1,1]:
            q.box(s*2.252,y,.52,.036,3.723,.046,'946247',METAL)
            q.box(0,y+s*1.857,.52,4.548,.034,.046,'946247',METAL)
    # Ring escutcheon, key opening, backplate, handle and hinge pins.
    for z,r,c in [(.593,.17,brass),(.63,.134,'483839'),(.656,.079,'1f222b')]:
        q.rod((0,6.372,.548),(0,6.372,z),r,c,METAL,16)
    for y in [1.142,4.013,8.62]:
        q.rod((2.826,y,.429),(2.826,y+.76,.429),.084,'71533d',METAL,10)
        for j in range(3):
            q.box(2.69 if j%2 else 2.976,y+.116+j*.243,.406,.24,.235,.074,brass,METAL)
            q.rod((2.69 if j%2 else 2.976,y+.116+j*.243,.43),(2.69 if j%2 else 2.976,y+.116+j*.243,.45),.024,'463d33',METAL,6)
    q.slab(-2.031,4.809,.491,.52,.295,1.326,'735138',METAL,.124,.039,(pi/2,0,0))
    q.slab(-2.031,4.809,.642,.425,.069,1.205,'99754f',METAL,.122,.019,(pi/2,0,0))
    for y in [4.313,5.321]:
        q.rod((-2.031,y,.671),(-2.031,y,.682),.025,'4f4038',sides=7)
    for a,b,r,c in [(.652,.725,.13,'bc955e'),(.725,.794,.076,'63513e'),(.794,.845,.177,'957546')]:
        q.rod((-2.03,4.968,a),(-2.03,4.968,b),r,c,sides=16)
    q.pipe([(-2.031,4.968,.84),(-1.972,4.98,.916),(-1.801,4.991,.953),(-1.461,5.001,.948),(-1.361,5.015,.899)],.075,'ac8654',METAL,10)
    q.rod((-2.031,4.56,.677),(-2.031,4.56,.711),.095,'59412d',sides=12)
    q.box(-2.031,4.56,.715,.013,.123,.01,'251d20')
    # A second, paler red diamond under this year's slightly crooked one.
    q.slab(.017,8.073,.567,1.815,.027,1.82,'99392b',PAPER,.021,.0,(pi/2,.0,pi*.25+.063))
    q.slab(0,8.127,.602,1.784,.02,1.784,'b12f1d',PAPER,.013,.0,(pi/2,.0,pi*.25))
    around=[(0,9.318,.618),(-1.187,8.127,.618),(0,6.939,.618),(1.187,8.127,.618)]
    q.pipe(around,.018,'d39953',PAPER,4,True)
    for x,y,z in around:
        q.box(x*.92,(y-8.127)*.92+8.127,z+.001,.128,.128,.009,'d19855',PAPER,(0,0,.785))
    for j in range(44):
        s=rng.choice([-1,1])
        y=rng.uniform(.115,3.233)
        q.box(s*rng.uniform(2.537,2.815),y,.378,.13*rng.uniform(.13,1.),rng.uniform(.01,.074),.012,'a15d35',WOOD,(0,0,rng.uniform(-.24,.24)))
    for x in [-2.674,-2.786]:
        q.box(x,4.768,.389,.036,2.73,.028,'915138',WOOD)
    q.finish((0,0,-8.0))

chair()
furniture()
home()
output('Yard06',(4.2,2.56,5.61),(-.73,1.86,-3.212))
