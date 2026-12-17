"""Things the two children can point to on the landings of the old block.

The drawing on the enamel, the punched ticket and the writing on the
paper plane are coloured geometry. No outside illustrations or type.
"""
from math import sin, cos, tau, pi
from random import Random
from forms import Part, V, rotation, WOOD, PAINT, FABRIC, WALL, METAL, ROAD, PAPER, FOLIAGE, LAMP
from north_window import lathe
from seeds import oval

rng = Random(170201)
pink = 'b64834'
red = '8e392d'
ochre = 'cb833b'
ink = '373435'
brick = '884731'
navy = '38566a'
sky = '689593'
ivory = 'e1d7b7'
enameled = 'e3dbbe'
wood = '8d633c'
metal = '605953'
snow = 'd9dfe0'


def circle(p, centre, radius, width, colour, material, n=32):
    x, y, z = centre
    p.pipe([(x + radius*sin(tau*i/n), y, z + radius*cos(tau*i/n))
            for i in range(n)], width, colour, material, 6, True)


def print_carp(p):
    # Coordinates in millimetres, from the centre of the white basin.
    def dab(x, y, w, h, c, level, angle=.0):
        oval(p, (x/1000, .009 + level*.00042, -y/1000),
             (w/1000, .00029, h/1000), c, PAINT, angle, 18, 4)
    def stroke(pts,r,c,layer):
        p.pipe([(x/1000,.009+layer*.00042,-y/1000) for x,y in pts],
               r/1000,c,PAINT,5)
    # Waves, a lotus, and the red carp turned to the left.
    for side in [-1,1]:
        for i in range(3):
            x = 53*side
            y = -57 - 8*i
            stroke([(x-16,y),(x-12,y+4),(x-5,y+3),(x,y),
                    (x+12,y-2),(x+20,y+4)],1.5,sky,1)
        for i in range(3):
            dab(side*(69+i*9),37+7*i,7,12,pink,1,.68*side)
        dab(84*side,25,15,6,'527963',2,side*.48)
        stroke([(69*side,34),(73*side,12),(76*side,9)],1,'376965',2)
    dab(57,-14,32,11,red,1,.457)
    dab(81,-3,31,12,pink,2,.62)
    dab(83,-23,25,9,ochre,2,-.42)
    dab(13,5,41,10,pink,2,.0)
    dab(-14,-21,70,30,red,3,.061)
    dab(-19,-24,63,27,pink,4,.031)
    dab(-43,-39,32,5,ochre,5,-.013)
    dab(-73,-23,18,7,pink,6,.0)
    for j in range(3):
        for i in range(6):
            x = -28 + 13*i - 6*(j%2)
            y = -8 - 10*j
            stroke([(x,y+5),(x+3,y+2),(x+4,y-1),(x,y-5)],.93,'e6a343',7)
    dab(-63,-17,10,10,ivory,7)
    dab(-65,-17,6,6,ink,8)
    dab(-66,-14,1.9,1.9,ivory,9)
    stroke([(-48,-7),(-45,-19),(-47,-27),(-53,-34)],1.2,'773520',7)
    stroke([(-76,-28),(-94,-31),(-101,-25),(-97,-21)],1.2,red,7)
    dab(-9,-42,27,8,red,8,-.623)
    for i in range(3):
        dab(-97+6*i,-9+11*i,2.4,2.4,sky,1)
    # Two children hold on to the same fin.
    for s in [-1,1]:
        x = 24*s-4
        y = 37 if s==1 else 33
        dye = navy if s>0 else pink
        dab(x+4,3,19,7,navy if s<0 else red,7,-.068)
        dab(x-6,-4,6,16,'e7ac79',8,.34)
        dab(x-11,-17,9,4,ink,9,.044)
        dab(x,15,17,17,dye,9,-.21)
        dab(x-11,12,5,14,'eaba87',10,-.51)
        dab(x,y+7,17,17,ink,9)
        for side in [-1,1]:
            dab(x+13*side,y+18,6,6,ink,10)
            dab(x+14*side,y+14,5,2,pink,11)
        dab(x-2,y+3,15,13,'f1c99a',10)
        for a in [-1,1]:
            dab(x-4+6*a,y+4,1.63,1.6,ink,11)
            dab(x-4+9*a,y-1,2.7,1.5,'ce7457',11)
        stroke([(x-6,y-2),(x-3,y-4),(x,y-3)],.86,red,11)
        dab(x+4,y-14,6,4,ochre,11)


def basin():
    home = (1.466,4.977,-3.526)
    p = Part('CarpBasin')
    p.start(home,-1.19)
    lathe(p,0,0,0,[(0,.001),(0,.136),(.008,.155),(.021,.165),(.079,.195),
                  (.098,.207),(.1,.218),(.108,.218),(.109,.202),(.099,.199),
                  (.071,.186),(.014,.154),(.008,.131),(.008,.001)],enameled,METAL,56)
    for r,y,w in [(.217,.104,.006),(.2,.105,.0023),(.126,.008,.002)]:
        circle(p,(0,y,0),r,w,navy,METAL,56)
    print_carp(p)
    # Enamel missing along the lip. The same dark red rust shows in the crack.
    for a in [-1.,-.94,-.89,1.713,2.187,2.223,.36]:
        oval(p,(.217*sin(a),.106,.217*cos(a)),(.013,.006,.007),
             '744632',METAL,a,8,5,.12)
    p.pipe([(-.147,.021,.053),(-.128,.015,.026),(-.121,.012,.022),(-.11,.01,.01)],
           .0012,brick,METAL,5)
    for s in [-1,1]:
        for i in range(3):
            x,z = s*(.134 if i!=1 else .156), (i-1)*.076
            oval(p,(x,.021,z),(.033,.016,.039),'4e3523',ROAD,n=11,h=6,rough=.169)
            oval(p,(x,.036,z),(.024,.043,.027),'d1b678',FOLIAGE,(0.,.0,-s*.1))
            p.rod((x,.042,z),(x,.118,z),.014,ivory,FOLIAGE,8,.009)
            for k in range(4):
                h=rng.uniform(.206,.352)
                dx, dz = s*rng.uniform(-.015,.063), rng.uniform(-.072,.07)
                c = rng.choice(['679048','4f713f','8d9b50','395f35'])
                a = (x+dx*.21,.148,z+dz*.34)
                b = (x+dx*.66,h-.033,z+dz*.81)
                p.rod((x,.075,z),a,.007,'a9b073',FOLIAGE,6,.006)
                p.rod(a,b,.007,c,FOLIAGE,7,.005)
                p.rod(b,(x+dx,h,z+dz),.005,c,FOLIAGE,6,.0008)
    p.finish()
    p = Part('ButtonCloth')
    p.start(rot=-1.211)
    def fold(x,z):
        return (x,.006*cos(64*x+.83*z)+.004*sin(43*z)+.005*abs(x*6),z)
    for i in range(26):
        for j in range(20):
            x0,x1 = (i-13)*.009,(i-12)*.009
            z0,z1 = (j-10)*.017,(j-9)*.017
            c = ['70877d','899789','95a48f','b9bba1'][(i%6<2)+2*(j%4<1)]
            p.add([fold(x0,z0),fold(x1,z0),fold(x1,z1),fold(x0,z1)],
                  [(3,2,1,0)],c,FABRIC)
    for x in [-.095,.095]:
        for z in [-.147,.147]:
            y=fold(x,z)[1]
            p.rod((x,y,z),(x,y+.005,z),.012,'935734',WOOD,12)
            for s in [-1,1]:
                p.rod((x+s*.004,y+.005,z),(x+s*.004,y+.006,z),.002,'442b23',WOOD,6)
    p.finish((home[0],home[1]+.096,home[2]))


def sparrow(n,place,angle):
    p = Part('Sparrow'+str(n))
    p.start(rot=angle)
    # Forward is +Z. Winter down, cocked tail, black bib, two bars on the wing.
    oval(p,(0,.065,0),(.056,.057,.08),'825941',FOLIAGE,(-.4,.0,.0),12,8)
    oval(p,(0,.06,.022),(.051,.053,.063),'c2ac88',FOLIAGE,(-.43,.0,.0),12,8)
    oval(p,(0,.119,.051),(.042,.04,.043),'7a4930',FOLIAGE,(.18,.0,.0),13,9)
    oval(p,(0,.104,.057),(.041,.033,.041),'d5c5a5',FOLIAGE,0,12,7)
    oval(p,(0,.086,.084),(.021,.022,.013),'3e3025',FOLIAGE)
    p.rod((0,.115,.084),(0,.109,.119),.013,'45372b',FOLIAGE,6,.001)
    for side in [-1,1]:
        oval(p,(side*.038,.103,.06),(.008,.012,.011),ink,FOLIAGE)
        oval(p,(side*.031,.124,.08),(.005,.005,.005),'242420',FOLIAGE)
        oval(p,(side*.033,.126,.082),(.002,.002,.002),ivory,FOLIAGE)
        oval(p,(side*.047,.071,-.024),(.018,.035,.067),'53372b',FOLIAGE,
             (-.38,-side*.108,.0),11,7)
        for k in range(3):
            z = -.026*k
            y = .089-.012*k
            p.rod((side*.06,y,z),(side*.057,y-.033,z+.012),
                  .003,'cfa978' if k!=1 else '92623d',FOLIAGE,5)
        p.rod((.015*side,.052,-.006),(.02*side,.008,.0),.003,'916041',FOLIAGE)
        for k in [-1,0,1]:
            p.rod((.02*side,.008,0.),(.02*side+k*.008,.005,.024),.002,'59402c',FOLIAGE,5)
        p.rod((.013*side,.045,-.053),(.016*side,.046,-.164),.018,'584532',FOLIAGE,6,.0067)
    p.finish(place)


def low_roof():
    p = Part('TracksInSnow')
    # The nearest landing is only a metre and a half above the courtyard.
    # Keep the little bakehouse below its eye line.
    y = 2.658
    p.box(-1.107,1.25,-8.361,6.145,2.5,3.969,'946d50',WALL)
    p.box(-1.126,2.543,-8.361,6.335,.121,4.214,'807e6d',ROAD)
    p.box(-1.128,2.629,-8.361,6.343,.057,4.237,snow,ROAD)
    p.box(-1.117,2.479,-6.188,6.363,.078,.108,'75695b',METAL)
    for k in range(52):
        x = rng.uniform(-4.17,1.948)
        p.rod((x,2.582,-6.181),(x,2.456-rng.uniform(.061,.367),-6.174),
              .013,rng.choice(['a5b8b9','c9d4d2']),METAL,6,.001)
    p.start((-.042,y,-7.738))
    for i in range(11):
        h=.037+i*.074
        p.box(.0,h,.0,.37,.074,.37,'aa9075',WALL)
        for s in [-1,1]:
            for t in [-1,1]:
                a,b = (.096*s,.146*t) if i%2 else (.146*s,.096*t)
                w,d = (.188,.09) if i%2 else (.09,.188)
                p.box(a,h,b,w,.068,d,rng.choice(['975b42','764532','744e39','8e5338']),WALL)
    p.box(0,.833,0,.462,.07,.463,'837368',WALL)
    p.rod((0,.868,0),(0,1.35,.018),.113,metal,METAL,16)
    p.rod((0,1.351,.018),(0,1.414,.018),.21,'433832',METAL,12,.023)
    for i in range(8):
        angle=i*tau/8
        oval(p,(.28*sin(angle),-.022,.291*cos(angle)),(.2,.034,.191),
             '939e9c',ROAD,n=13,h=6)
    # Little pool of melted snow, hard white edge, a few flecks of soot.
    oval(p,(-.369,.002,.373),(.34,.016,.218),'707c7b',METAL,.09,24,5,.073)
    oval(p,(-.362,.013,.376),(.308,.011,.187),'89a4ab',METAL,.09,24,6,.05)
    for i in range(31):
        a=i*tau/31
        x,z=-.369+.33*sin(a),.373+.212*cos(a)
        oval(p,(x,.014,z),(.036,.021,.027),snow,ROAD,n=6,h=4,rough=.181)
    for i in range(8):
        x,z=rng.uniform(-.485,-.272),rng.uniform(.258,.46)
        p.box(x,.025,z,rng.uniform(.028,.079),.002,.005,'bdc8c8')
    for k in range(30):
        a=tau*(k+rng.uniform(-.22,.19))/30
        x = -.502+(.768+rng.uniform(-.074,.084))*sin(a)
        z = .556+(.595+rng.uniform(-.079,.093))*cos(a)
        for s in [-1,1]:
            # Each toe diverges from a common heel. Alternate the print axis.
            t=a+.096*s+rng.uniform(-.172,.211)
            x0=x+.023*s*cos(t)
            z0=z+.024*s*sin(t)
            for i in [-1,0,1,2]:
                q=t+i*.624 if i!=2 else t+pi
                length=.038 if i!=2 else .021
                p.rod((x0,.001,z0),(x0+cos(q)*length,.001,z0-sin(q)*length),
                      .0059,'727778',ROAD,4,.0028)
    p.finish()
    locs = [(-.863,y,-6.69),(-.101,y,-7.103),(-1.307,y,-7.484)]
    for i,at in enumerate(locs):
        sparrow(i,at,[2.701,-2.412,1.037][i])


def pencil():
    p=Part('MarkingPencil')
    # The end nearest the wall is the pivot.
    p.rod((0,0,0),(.003,0,0),.0007,'252528',WOOD,6,.0013)
    p.rod((.003,0,0),(.016,0,0),.0014,'daa361',WOOD,8,.0046)
    p.rod((.016,0,0),(.155,0,0),.0055,'ac402d',WOOD,6)
    for j in range(3):
        p.rod((.016,.0046*cos(tau*j/3),.0046*sin(tau*j/3)),
              (.155,.0046*cos(tau*j/3),.0046*sin(tau*j/3)),.001,'42302d',WOOD,5)
    p.rod((.154,0,0),(.167,0,0),.006,'a69366',METAL,9)
    p.rod((.167,0,0),(.175,0,0),.0053,'bf7653',FABRIC)
    p.finish((-1.958,6.099,-3.451))
    for i,length in enumerate([.224,.251]):
        p=Part('NewMark'+str(i))
        for k in range(12):
            p.box(.0,rng.uniform(-.001,.001),length*(k+.5)/12,.002,.0038,
                  length/12+.001,'46392d',PAINT,(rng.uniform(-.09,.09),.0,.0))
        p.finish((-1.957,6.099,-3.451+i*.221))



def paper_plane():
    # The strip of composition paper is creased down its middle. The name
    # is written across the two wings by Godot, so it can be read in motion.
    p=Part('FarLetter')
    p.box(0,.0,0,.184,.103,.002,ivory,PAPER)
    p.box(-.071,.036,.0011,.022,.022,.0008,red,PAPER)
    p.box(-.071,.036,.0016,.017,.018,.0006,ochre,PAPER)
    for i in range(6):
        for s in [-1,1]:
            p.box(.007+i*.012+s*.004,.039,.0015,.0007,.011,.0009,red,PAPER)
            p.box(.007+i*.012,.039+s*.005,.0015,.009,.0008,.0009,red,PAPER)
    for i in range(2):
        p.box(.0,-.005-.027*i,.0013,.127,.0009,.001,'b49c82',PAPER)
    p.finish((-1.625,1.827,4.463))
    p=Part('FlyingChen')
    for s in [-1,1]:
        # local nose is -Z. Paper is visible from both sides.
        a=(0,.008,-.161)
        b=(s*.009,.022,.097)
        c=(s*.109,.017,.082)
        d=(s*.006,.011,-.139)
        for tri,dye in [([a,b,c],'dfd3ad' if s>0 else 'eee6ce'),
                        ([a,b,(s*.002,-.027,.092)],'c9ba96'),
                        ([a,d,(s*.033,-.006,.094),(s*.0,-.021,.092)],'d6c8a9')]:
            seq=tuple(range(len(tri)))
            p.add(tri,[seq if s > 0 else seq[::-1]],dye,PAPER)
        for j in range(8):
            v=.12+j*.113
            x=(.108-.01)*v
            z=-.161+.243*v
            h=.008+.009*v
            p.rod((s*x,h+.0004,z),(s*.009*v,h+.005*v+.0004,z),.00051,
                  'bd8272' if j==7 else '8f9e94',PAPER,4)
        p.pipe([a,b,c,a],.0009,'c3b38b',PAPER,4)
    p.finish((1.1,.36,.932))


def ticket():
    p=Part('SummerTicket')
    # Two genuine holes of radius .0094. Each fan joins a circle to a
    # surrounding square. Real scenery and the edge of the button show through.
    base='e6cf9d'
    for x in [-.018,.018]:
        for i in range(32):
            corners=[]
            for radius,j in [(0,i),(1,i),(1,i+1),(0,i+1)]:
                a=tau*j/32
                u,v=cos(a),sin(a)
                r=.018/max(abs(u),abs(v)) if radius else .0094
                corners.append((x+r*u,-.004+r*v,0.))
            p.add(corners,[(0,1,2,3)],base,PAPER)
        p.pipe([(x+.01*cos(tau*i/32),-.004+.01*sin(tau*i/32),.00026)
                for i in range(32)],.00045,'b0844c',PAPER,4,True)
    for s in [-1,1]:
        p.box(.051*s,.0,-.00034,.03,.061,.00068,base,PAPER)
        p.box(.063*s,.0,.00029,.001,.055,.00041,red,PAPER)
        for i in range(2):
            p.box(.0,.027*s+.001*i,.00019,.127,.00047,.0004,red,PAPER)
    p.box(0,.0223,-.00034,.072,.0166,.00068,base,PAPER)
    p.box(0,-.0263,-.00034,.072,.0086,.00068,base,PAPER)
    for i in range(17):
        p.box(.041,i*.0028-.024,.0003,.0007,.0015,.0005,red,PAPER)
    for j in range(6):
        p.box(-.047,-.015+j*.006,.0003,.009,.001,.0005,'99624a',PAPER)
    p.finish((-1.871,7.83,3.787))
    p=Part('CoatButton')
    p.rod((0,0,-.001),(0,0,.001),.012,'613129',FABRIC,24)
    p.pipe([(.011*cos(tau*i/24),.011*sin(tau*i/24),.00147)
            for i in range(24)],.0012,'8e4937',FABRIC,5,True)
    for s in [-1,1]:
        for t in [-1,1]:
            p.rod((s*.003,t*.003,.001),(s*.003,t*.003,.0014),.0016,'381f1d',FABRIC,8)
        p.rod((s*.003,-.003,.0017),(s*.003,.003,.0017),.0006,'c8b890',FABRIC,4)
    p.finish((-1.885,7.836,3.784))


def meal():
    from bicycles import complete
    # A bicycle stowed in the last garage, with the old woven basket.
    p=Part('MothersBike')
    p.start(rot=-1.851)
    complete(p,True,'7c342b')
    p.box(.0,.763,-.613,.315,.067,.311,ivory,FABRIC)
    p.box(.0,.802,-.621,.296,.028,.23,'a36546',FABRIC)
    # The hot thing in the schoolbag is wrapped in an old checked towel.
    for i in range(12):
        p.box(.023*(i-5.5),.817,-.621,.007,.004,.237,'ddae71',FABRIC)
    p.finish((5.752,.0,8.577))
    p=Part('WorkersTin')
    p.slab(.0,.021,.0,.242,.051,.148,'787d77',METAL,.024)
    p.slab(.0,.047,.0,.244,.012,.151,'bbb69e',METAL,.025)
    p.slab(.0,.054,.0,.23,.006,.137,'55605b',METAL,.023)
    for s in [-1,1]:
        p.box(.05*s,.054,0,.005,.015,.136,'b8b6a0',METAL)
        p.box(.123*s,.036,0,.008,.036,.045,metal,METAL)
        p.pipe([(.127*s,.04,-.017),(.135*s,.015,-.017),
                (.135*s,.015,.017),(.127*s,.04,.017)],.002,metal,METAL)
    for i in range(71):
        a=i*2.4
        r=.024*(i/71)**.46
        oval(p,(-.081+r*cos(a),.063+rng.uniform(-.001,.002),2*r*sin(a)),
             (.007,.005,.004),'e1d1aa',FOLIAGE,a,n=6,h=4)
        if i%2:
            p.box(.081+r*cos(a),.065+rng.uniform(0,.007),1.8*r*sin(a),
                  .011,.009,.023,rng.choice(['677539','a07835','ae4826','c59844']),FOLIAGE,a)
    oval(p,(0,.064,0),(.049,.007,.061),'e3d9b8',FOLIAGE,.0,21,6,.12)
    oval(p,(.006,.07,-.011),(.027,.015,.027),'eca138',FOLIAGE,n=16)
    for i in range(25):
        x=rng.uniform(-.041,.042)
        z=rng.choice([-1,1])*rng.uniform(.026,.052)
        p.box(x,.072,z,.002,.002,.006,'678045',FOLIAGE,float(i))
    p.finish((6.341,.816,8.748))
    p=Part('TinLid')
    p.slab(.0,.013,.0,.251,.022,.161,'999c8f',METAL,.025)
    p.slab(.0,.024,.0,.225,.009,.138,'aca892',METAL,.022)
    p.box(.0,.029,.0,.109,.002,.043,'9f9988',METAL)
    for i in [-1,1]:
        p.box(.05*i,.024,0,.009,.018,.136,'3a463f',FABRIC)
    p.finish((6.341,.887,8.748))
    p=Part('FirstMouthful')
    for s in [-1,1]:
        p.rod((.004*s,.0,.0),(.016*s,.084,.244),.0026,'84532d',WOOD,8,.0047)
        p.rod((.016*s,.084,.244),(.017*s,.094,.274),.005,'73342b',WOOD,8)
    oval(p,(.0,.0,.0),(.016,.013,.021),'e9d8ad',FOLIAGE,n=13,h=7,rough=.162)
    oval(p,(.004,.007,.006),(.012,.008,.013),'f0a533',FOLIAGE,n=11)
    p.finish((6.341,.892,8.748))


def make():
    meal()
    ticket()
    paper_plane()
    basin()
    low_roof()
    pencil()
