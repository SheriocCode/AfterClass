"""Market classroom, county high school, May 2001 and a second visit in 2006.
Metres. Positive z is the kitchen (south). Keep the pins of the crank, needle,
demonstration beads and classroom stools local. No rendered backdrop.
"""
from pathlib import Path
import sys
from random import Random
from math import sqrt,atan2
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval,blade
from lanes import locust,road_bike,tricycle
import treadle

R=Random(20010501)
u=R.uniform
pick=R.choice
WALNUT='604432'
MAPLE='966440'
GLAZE='3c695f'
INK='273337'
TOFU='d2c8aa'
PORCELAIN='d7d4bd'
IRON='37433f'
BRASS='bd9041'
VERM='a03627'
MOSS='59705b'

def brass_ring(p,where,radius,r,c,tag=METAL,n=26):
    x,h,z=where
    p.pipe([(x+radius*cos(j*tau/n),h,z+radius*sin(j*tau/n)) for j in range(n)],r,c,tag,6,True)

def lathe(p,x,y,z,levels,c,tag=PAINT,n=22):
    pts=[]; faces=[]
    for k,(h,r) in enumerate(levels):
        for j in range(n):
            a=tau*j/n
            pts.append((x+r*sin(a),y+h,z+r*cos(a)))
            if k:
                f=(k-1)*n+j
                g=(k-1)*n+(j+1)%n
                faces.append((f,g,g+n,f+n))
    p.add(pts,faces,c,tag,True)

def cup(p,x,h,z,color=PORCELAIN,rim='284e67',handle=True):
    lathe(p,x,h,z,[(0,.001),(0,.044),(.006,.05),(.094,.05),(.098,.052),(.101,.048),(.011,.047),(.009,.001)],color)
    brass_ring(p,(x,h+.1,z),.051,.003,rim)
    if handle:p.pipe([(x+.048+.032*sin(pi*j/12),h+.057+.029*cos(pi*j/12),z) for j in range(13)],.005,rim)

def flower(p,x,y,z,c,r=.008):
    for j in range(5):
        a=j*tau/5
        oval(p,(x+sin(a)*r,y+cos(a)*r,z),(r*.68,r*.83,r*.36),c,PAINT,(0,0,-a),6,4)
    oval(p,(x,y,z+.002),(r*.65,r*.65,r*.3),'d7b365',PAINT,0,6,3)

def thermos(p,x,y,z,c):
    lathe(p,x,y,z,[(0,.076),(.021,.085),(.283,.084),(.328,.047),(.35,.04)],c)
    for h in [.012,.274]:brass_ring(p,(x,y+h,z),.083,.005,'786344')
    lathe(p,x,y,z,[(.346,.048),(.392,.048),(.397,.037),(.397,.001)],'bdb7a2',METAL)
    p.pipe([(x+.073,y+.251,z),(x+.134,y+.256,z),(x+.144,y+.095,z),(x+.075,y+.102,z)],.012,'62412b')
    for a in [-1.,1.]:
        flower(p,x+a*.021,y+.163+a*.021,z+.081,'e2b490',.016)
        p.rod((x-.005,y+.064,z+.085),(x+a*.018,y+.142+a*.021,z+.085),.002,'43654f')

def plant(p,x,h,z,r=.118):
    lathe(p,x,h,z,[(0,r*.65),(r*1.02,r*.96),(r*1.14,r),(r*1.14,.001)],'90492c',WALL)
    brass_ring(p,(x,h+r,z),r,.009,'af6944',WALL)
    p.rod((x,h+r*1.15,z),(x,h+r*1.19,z),r*.86,'453428',WALL,18)
    for j in range(21):
        blade(p,(x,h+r*1.172,z),u(0,tau),u(.012,.042),r*u(.6,2.31),u(.09,.332),u(-.083,.33),pick(['546734','859451','627440','4f7139']))

def stripwall(p,x,z,w,top=3.33):
    p.box(x,top*.5,z,w,top,.18,'bfb598',WALL)
    p.box(x,.574,z+.093,w,1.148,.02,'719081',WALL)
    p.box(x,1.125,z+.111,w,.033,.018,'446a5a',PAINT)
    p.box(x,.08,z+.113,w,.16,.03,'515349',WALL)
    for j in range(round(w*13)):
        xx=x+u(-.455,.455)*w
        y=pick([u(.172,.397),u(.21,1.13),u(1.086,1.137)])
        p.box(xx,y,z+.122,u(.001,.022),u(.003,.009),.002,pick(['b8ad8a','a7ab8f','6a715b']),WALL,(0,0,u(-.41,.41)))

def fabric(p,x,h,z,w,d,c,n=24):
    def at(k,l):
        a=k/n
        return (x+w*a+.009*sin(l+3*a),h-d*l-.022*sin(a*19+l*2),z+.056*sin(a*9*pi+.36*l)+.014*l)
    for k in range(n):
        for i in range(8):
            p.add([at(k,i/8),at(k+1,i/8),at(k+1,(i+1)/8),at(k,(i+1)/8)],[(0,3,2,1)],c if i!=7 else '73473f',FABRIC,True)
    for j in range(8):p.rod((x+w*j/7,h,z),(x+w*j/7,h+.107,z),.011,c,FABRIC,6)

def building():
    p=Part("NorthBay")
    # floor, north wall between the door and the window
    p.box(0,-.058,.052,8.069,.115,6.834,'797569',WALL)
    for j in range(-5,6):
        for i in range(-5,5):
            x=j*.74;z=i*.714+.36
            p.box(x,-.009,z,.737,.024,.711,pick(['918a76','928e7d','898577','8c8876','968d7d']),WALL)
    for j in range(710):
        p.box(u(-3.84,3.84),.004,u(-3.13,3.22),u(.002,.018),.001,u(.002,.026),pick(['69665b','796954','b9ad90','a1a08c']),WALL,u(0,pi))
    for x,w in [(-3.81,.46),(1.521,1.39),(3.64,.69)]:stripwall(p,x,-3.212,w)
    p.box(-1.38,.388,-3.212,4.414,.776,.192,'719081',WALL)
    p.box(-1.38,.79,-3.177,4.55,.075,.379,'a39987',WALL)
    p.box(-1.38,.837,-3.112,4.496,.032,.263,'86654c',WOOD)
    p.box(-.1,3.021,-3.223,8.093,.625,.214,'c8bea0',WALL)
    p.box(2.763,2.591,-3.213,1.127,.342,.21,'bab292',WALL)
    p.start((-3.968,0,.03),pi/2)
    stripwall(p,0,0,6.71)
    p.start((3.968,0,.03),-pi/2)
    stripwall(p,0,0,6.71)
    p.start((0,0,3.352),pi)
    stripwall(p,0,0,7.945)
    p.start()
    p.box(.0,3.382,.125,8.1,.148,6.936,'b5ad98',WALL)
    # exposed rafters with the old cream paint
    for z in [-2.68,.17,2.92]:
        p.box(0,3.202,z,7.942,.24,.129,'8a7960',WOOD)
        p.box(0,3.195,z+.072,7.938,.166,.024,'a7977b',WOOD)
    for x in [-3.14,-1.87,-.58,.71,2.,3.29]:
        p.box(x,3.264,0,.086,.11,6.62,'9b8f79',WOOD)
    # water-stained four-leaf windows. The high panes are pivoted outward.
    pine='35584e'
    for j in range(5):p.box(-3.58+j*1.1,1.789,-3.169,.082,1.918,.119,pine,WOOD)
    for y in [.87,1.927,2.688]:p.box(-1.38,y,-3.164,4.423,.075,.121,pine,WOOD)
    for j in range(4):
        x=-3.03+j*1.1
        for s in [-1,1]:
            p.box(x+s*.479,1.392,-3.141,.039,1.01,.084,'526858',WOOD)
            p.box(x+s*.467,1.904,-3.081,.047,.108,.009,'584436',METAL)
        p.box(x,1.394,-3.151,.028,1.008,.049,'4b6352',WOOD)
        p.box(x,1.44,-3.147,.971,.025,.038,'4c6756',WOOD)
        p.box(x,2.319,-3.142,.032,.723,.061,pine,WOOD)
        if j in [1,3]:
            p.box(x,2.099,-3.364,.948,.021,.474,pine,WOOD,(-.162,0,0))
            for k in [-1.,1.]:p.rod((x+k*.441,2.031,-3.144),(x+k*.441,2.144,-3.546),.01,'473f33')
        for k in range(8):
            p.box(x+u(-.487,.487),u(.853,.888),-3.101,u(.002,.076),.009,.003,'876f53',WOOD)
    for x in [-3.244,-.937,.477]:plant(p,x,.856,-3.07,u(.065,.11))
    p.rod((-3.813,2.784,-2.975),(1.153,2.784,-2.975),.019,IRON)
    fabric(p,-3.708,2.714,-2.95,.576,1.868,'806057')
    fabric(p,.393,2.714,-2.934,.636,1.906,'795450')
    for x in [2.206,3.317]:p.box(x,1.228,-3.166,.096,2.487,.138,'4f4232',WOOD)
    p.box(2.76,2.404,-3.161,1.182,.11,.148,'544437',WOOD)
    p.start((3.273,.005,-3.123),-.47)
    for x in [-.995,-.039]:p.box(x,1.17,0,.092,2.34,.073,'496458',WOOD)
    for y in [.14,.989,2.263]:p.box(-.523,y,0,1.04,.13,.08,'436050',WOOD)
    for j in range(8):p.box(-.89+j*.105,.548,-.001,.104,.812,.038,'5b7566',WOOD)
    p.box(-.516,1.639,.0,.034,1.183,.032,'436050',WOOD)
    p.box(-.512,1.709,.0,.89,.035,.036,'436050',WOOD)
    p.rod((-.885,1.01,.0),(-.885,1.01,.112),.021,'857656')
    oval(p,(-.885,1.01,.12),(.042,.042,.036),'937d54',METAL)
    p.start()
    # Signboard left of the door with its strings and chalk ledge.
    p.pipe([(1.113,1.993,-3.044),(1.503,2.285,-3.039),(1.913,1.993,-3.044)],.005,'c9ba94',FABRIC)
    p.rod((1.513,2.287,-3.097),(1.513,2.287,-3.014),.012,'5e5847')
    p.slab(1.557,1.63,-3.055,.99,.054,.784,'915f37',WOOD,.031,.006,(pi/2,0,-.023))
    p.slab(1.557,1.63,-3.02,.922,.019,.71,'25463c',WOOD,.022,.004,(pi/2,0,-.023))
    p.box(1.557,1.218,-2.972,1.047,.039,.17,'875735',WOOD)
    for j in range(4):
        x=1.167+.121*j
        p.rod((x,1.247,-2.945),(x+u(.042,.1),1.248,-2.96),.009,pick([TOFU,'c1a65d','c48278']))
    p.box(.0,1.609,3.184,2.001,2.945,.084,'43382e',WOOD)
    for x in [-.833,.0,.833]:
        p.box(x,1.358,3.085,.106,2.707,.074,'516755',WOOD)
    p.box(.0,2.604,3.081,1.776,.11,.117,'63735d',WOOD)
    fabric(p,-.827,2.487,3.013,.818,2.284,'627875')
    fabric(p,.054,2.49,2.99,.784,2.275,'71857c')
    p.finish()

def dining():
    p=Part("PineDesks")
    for z in [-1.15,.45]:
        p.slab(0,.584,z,2.164,.067,.694,'78442d',WOOD,.025,.009)
        for i in range(4):
            p.slab(0,.624,z+(i-1.5)*.17,2.18,.018,.169,pick(['a97347','a87548','9f6e47']),WOOD,.008,.002)
        for s in [-1,1]:
            p.box(.003,.514,z+s*.291,1.985,.082,.033,'70452d',WOOD)
            p.box(s*.96,.498,z,.041,.102,.644,'77462b',WOOD)
            p.box(s*.98,.176,z,.032,.043,.567,'83442f',WOOD)
            for t in [-1,1]:
                p.slab(.98*s,.292,z+.268*t,.071,.54,.077,WALNUT,WOOD)
                p.slab(.98*s,.038,z+.268*t,.075,.071,.081,'4d4137',WOOD)
                p.box(.98*s,.628,z+t*.284,.114,.012,.101,'875932',WOOD)
                p.rod((s*.976,.632,z+t*.28),(s*.976,.636,z+t*.28),.006,'626057')
        p.box(0,.176,z-.114,1.99,.048,.037,'63422a',WOOD)
        for s in [-.346,.345]:
            p.box(s,.634,z,.005,.002,.661,'d9c089',PAPER)
        for j in range(80):
            x=u(-1.,.94);za=z+u(-.317,.31)
            p.box(x,.634,za,u(.006,.061),.001,.002,pick(['c29164','825035','996639']),WOOD,u(-.18,.18))
        for j in range(3):
            x=(j-1)*.7
            p.slab(x,.636,z-.243,.289,.003,.093,'ceb383',PAPER,.007,.001,u(-.026,.026))
            p.box(x-.091,.638,z-.241,.022,.002,.066,'bb6542',PAPER)
    p.finish()
    # One little stool and one enamel bowl for each child, never parented to the table.
    for i,c in enumerate(['b44c37','46746a','b88e4d','536e84']):
        p=Part("LowSeat"+str(i))
        p.slab(0,.342,0,.367,.042,.297,c,WOOD,.024,.005)
        p.box(0,.315,-.01,.325,.023,.242,'62492e',WOOD)
        for a in [-1.,1.]:
            p.box(a*.132,.124,0,.02,.039,.226,'75482b',WOOD)
            p.box(0,.19,a*.104,.271,.038,.021,c,WOOD)
            for b in [-1.,1.]:
                p.slab(a*.137,.162,b*.108,.04,.32,.049,c,WOOD,.005,.002,(-.043*b,0,.106*a))
                p.slab(a*.151,.021,b*.114,.04,.033,.047,'544b41',WOOD,.004,.001)
                p.rod((a*.121,.361,b*.106),(a*.121,.365,b*.106),.006,'866144')
        for j in range(18):
            p.box(u(-.155,.16),.364,u(-.138,.122),u(.003,.034),.002,.002,pick(['a78954','54382b']),WOOD,u(-.2,.2))
        p.slab(.006,.366,.054,.198,.004,.062,'d9c9a2',PAPER,.005,.001,.02)
        p.finish()
        p=Part("Box"+str(i))
        lathe(p,0,0,0,[(0,.002),(.004,.059),(.022,.061),(.041,.091),(.076,.101),(.09,.109),(.093,.1),(.073,.094),(.034,.073),(.03,.001)],PORCELAIN)
        brass_ring(p,(0,.09,0),.105,.006,c)
        brass_ring(p,(0,.073,0),.098,.002,c)
        flower(p,0,.056,.095,c,.009)
        for a in [-1,1]:
            p.rod((.16+.008*a,.007,.158),(.151+a*.011,.007,-.081),.0048,'7a472d',WOOD,7,.0027)
            p.rod((.16+.008*a,.007,.154),(.158+.008*a,.007,.105),.005,c,WOOD,7)
        p.finish()

def counter():
    p=Part("CoalStove")
    p.start((-2.431,.004,2.811),pi)
    for i in [-.73,0,.73]:
        p.box(i,.397,0,.725,.78,.553,'694634',WOOD)
        p.box(i,.437,.28,.684,.636,.047,'936141',WOOD)
        p.box(i,.401,.312,.517,.393,.01,'7d523a',WOOD)
        p.box(i,.685,.326,.162,.031,.032,IRON,METAL)
    p.slab(0,.81,.004,2.32,.055,.674,'996842',WOOD)
    thermos(p,-.883,.84,-.023,'a02b26')
    thermos(p,-.64,.84,.035,'478478')
    for j in range(5):
        x=j*.258-.378
        shade=['7b3528','aca893','948973','918769','3b6666'][j]
        for k in range(3):
            y=.838+.084*k
            p.rod((x,y,0),(x,y+.084,0),.111,shade,METAL,18)
            brass_ring(p,(x,y+.081,0),.111,.006,'c1b89c')
        p.pipe([(x-.103,1.089,0),(x-.103,1.162,0),(x+.102,1.162,0),(x+.101,1.089,0)],.005,IRON)
        p.box(x,1.007,.112,.081,.052,.005,'e6dcc0',PAPER)
    cup(p,.918,.84,.146)
    p.box(0,1.84,-.237,2.024,.992,.056,'766349',WOOD)
    for s in [-1.,1.]:
        p.box(0,1.826+.244*s,-.095,2.113,.046,.32,'8c6446',WOOD)
    for j in range(8):
        x=j*.246-.869
        h=2.093 if j%2 else 1.606
        if j in [1,6]:
            p.rod((x,h,-.145),(x,h+.177,-.14),.082,'7b5336',WOOD,11)
            for i in range(19):
                p.rod((x+u(-.04,.04),h+.14,-.125),(x+u(-.11,.105),h+u(.32,.423),u(-.191,.015)),.005,pick([MAPLE,'ab7a4b']),WOOD,6)
        else:
            lathe(p,x,h,-.13,[(0,.054),(.07,.091),(.183,.08),(.199,.054),(.213,.052)],pick(['983f29','514736','824234','655b42','705338']))
            p.rod((x,h+.215,-.13),(x,h+.244,-.13),.066,'7b4e35',WOOD,11)
            p.box(x,h+.126,-.042,.068,.065,.001,'b14c39',PAPER,(0,0,.785))
    p.start((-3.594,0,.366),pi/2)
    p.box(0,.354,0,1.867,.703,.528,'aea181',WALL)
    # White square tiles with worn edges above the wash tub.
    for j in range(10):
        for a in range(4):
            p.box((j-4.5)*.19,.71+a*.19,-.246,.187,.188,.027,pick(['dbd6bc','cac6b1','d8cfba']),WALL)
    p.slab(0,.694,.034,1.936,.06,.603,'cfc4b1',WALL)
    p.pipe([(-.456,.74,-.152),(-.456,1.082,-.152),(-.456,1.085,.021),(-.456,1.036,.021)],.017,'8a8377',METAL)
    p.rod((-.524,1.108,-.15),(-.39,1.108,-.15),.008,'6f4637')
    lathe(p,-.47,.725,.04,[(0,.004),(0,.164),(.103,.217),(.161,.236),(.156,.224),(.011,.157),(.012,.005)],PORCELAIN)
    brass_ring(p,(-.47,.877,.04),.232,.009,'395468')
    p.rod((.327,.729,.05),(.327,.793,.05),.207,'91623f',WOOD,24)
    p.pipe([(.59,1.27,-.203),(.59,1.313,.022),(.922,1.313,.022),(.922,1.27,-.203)],.008,IRON)
    fabric(p,.614,1.294,.028,.269,.426,'adb6a1')
    for j in range(4):
        cup(p,.071+j*.139,.728,-.128,pick(['c6c2ac','8ca7a2','b4b8b0']),pick([VERM,'313745']))
    p.start()
    # Short side counter for the demonstration abacus.
    p.box(3.49,.384,-.371,.632,.752,2.01,'594233',WOOD)
    p.slab(3.507,.775,-.371,.796,.056,2.156,'835336',WOOD,.025,.009)
    for z in [-1.08,-.373,.334]:
        p.box(3.171,.351,z,.043,.602,.62,'8c5b3d',WOOD)
        p.box(3.135,.364,z,.013,.403,.439,'9f6e49',WOOD)
        p.rod((3.176,.61,z),(3.102,.61,z),.024,'564532')
    cup(p,3.37,.805,.389)
    for i in range(3):
        p.slab(3.281,.814+i*.021,-1.174,.252,.021,.268,pick(['897557','b39769','afac82']),PAPER,.006,.002,u(-.13,.23))
    p.rod((3.146,.858,-1.1),(3.352,.86,-1.214),.006,'294238')
    p.rod((3.139,.859,-1.094),(3.161,.859,-1.108),.006,'cabe92')
    p.slab(3.832,1.741,1.796,1.617,.065,1.047,'806041',WOOD,.019,.005,(pi/2,-pi/2,0))
    p.box(3.79,1.731,1.799,.024,.92,1.517,'29473b',WOOD)
    for j in range(7):
        p.box(3.775,1.94-j*.081,1.806,.002,.002,1.328,'cfb68a',PAPER)
    p.finish()

def counting():
    p=Part("Abacus")
    c='763021'
    p.box(.0,.0,-.073,1.613,.855,.044,'543926',WOOD)
    p.box(0,.0,-.044,1.524,.763,.009,'af8c56',WOOD)
    for s in [-1,1]:
        p.slab(.788*s,0,.0,.043,.884,.131,c,WOOD,.008,.003)
        p.slab(.0,.411*s,.0,1.54,.056,.125,c,WOOD,.011,.005)
        for j in [-1,1]:
            p.box(.748*j,.412*s,.069,.12,.056,.008,'977247',METAL)
            p.rod((.734*j,.41*s,.073),(.734*j,.41*s,.081),.009,'d7c090')
        p.pipe([(.596*s,-.343,0),(.596*s,-.573,-.115),(.596*s,-.573,.124),(.596*s,-.358,.0)],.019,MAPLE,WOOD)
    p.box(0,.143,.011,1.527,.042,.122,'874932',WOOD)
    for i in range(7):
        x=(i-3)*.211
        p.rod((x,-.399,.0),(x,.397,.0),.014,'d9bc86',WOOD,9)
        if i%3==0:p.rod((x,.142,.071),(x,.142,.079),.008,'e7dcb1')
        # One bead above, four below. Three columns on each side are fixed.
        for j in range(5):
            h=.331 if j==4 else -.339+.086*j
            q=p if i!=3 else Part("Counting"+str(j))
            if q!=p:h=0.
            oval(q,(x,h,0),(.079,.042,.078),['683525','542e20','382923','ad4324','432e23','422926','694131'][i],WOOD,0,18,8)
            brass_ring(q,(x,h,.0),.076,.002,'ac7443',WOOD,22)
            if q!=p:q.finish()
    p.finish()

def wire(p,a,b,sag,r=.009):
    a=V(a);b=V(b)
    p.pipe([a.lerp(b,j/18)-V((0,sag*4*j/18*(1-j/18),0)) for j in range(19)],r,'232a2a',METAL,6)

def objects():
    p=Part("Shadows")
    # Two lamps and ceramic tube sockets. No distant screen lights.
    for x,z in [(-.727,-.676),(2.104,1.763)]:
        y=2.81
        p.rod((x,y,z),(x,3.321,z),.006,'312721')
        lathe(p,x,y,z,[(-.106,.17),(-.073,.172),(.023,.052),(.067,.04),(.067,.001)],'547166',METAL)
        oval(p,(x,y-.13,z),(.054,.067,.054),'ffedc6',LAMP)
    for side in [-1.,1.]:
        x=-2.428+side*.478
        p.rod((x,2.516,-2.584),(x,3.275,-2.584),.005,INK)
    p.box(-2.428,2.524,-2.584,1.218,.064,.108,'a79e80',METAL)
    p.rod((-2.984,2.475,-2.58),(-1.864,2.475,-2.58),.018,'f6f6df',LAMP,10)
    # Clock over the door to the alley.
    for r,z,c in [(.205,-3.075,INK),(.18,-3.023,'cfbc96')]:
        p.rod((2.728,2.814,-3.136),(2.728,2.814,z),r,c,WOOD,32)
    for j in range(12):
        a=tau*j/12
        p.rod((2.728+.155*cos(a),2.814+.155*sin(a),-3.019),(2.728+.138*cos(a),2.814+.138*sin(a),-3.019),.004,INK)
    for label,dz,length,width in [("SmallHand",-3.012,.102,.008),("LargeHand",-3.002,.139,.005)]:
        hand=Part(label)
        hand.rod((0,-.014,0),(0,length,0),width,'41281e')
        hand.finish((2.728,2.814,dz))
    p.rod((2.728,2.814,-3.01),(2.728,2.814,-2.99),.016,'7b4838')
    # fifth stool, flask case, small folding stool legs, wall repairs
    p.slab(1.275,.341,-2.612,.394,.048,.326,'986440',WOOD,.012,.005,.26)
    for i in [-1,1]:
        p.rod((1.245+i*.15,.33,-2.745),(1.294-i*.161,.02,-2.488),.019,'784228',WOOD)
        p.rod((1.291+i*.146,.33,-2.516),(1.242-i*.145,.02,-2.746),.019,'784228',WOOD)
    # The bowl on the stool lives in BlueBowl07, also used during exams.
    p.start((2.413,.0,3.062),pi)
    p.box(.0,1.964,-.032,1.618,.166,.058,'755439',WOOD)
    for j in range(5):
        x=(j-2)*.323
        p.rod((x,1.984,-.014),(x,2.019,.126),.011,IRON)
        if j==1:continue
        p.pipe([(x-.081,1.823,.093),(x,2.021,.11),(x+.098,1.833,.119)],.008,'afa37a',FABRIC)
        fabric(p,x-.137,1.816,.133,.317,.628+.122*(j%3),['526163','745c42','c0ab84','453a47','574b35'][j])
    p.start((-3.873,.0,-1.856),pi/2)
    for i in range(13):
        row=pick([0,1,2,3,4])
        x=u(-.74,.566)
        y=1.842+row*.073
        p.box(x,y,.004,.186,.069,.016,pick(['9a6246','915236','956247','94634a']),WALL)
    p.box(-.106,1.612,.022,.721,.987,.009,'c9b996',PAPER,(0,0,-.032))
    for j in range(4):
        p.box(-.174+j*.106,1.967,.031,.043,.017,.008,'9d4e40',PAINT)
    p.start()
    # Paper, the chalk bag and a low primary school satchel under the board
    p.slab(3.288,.181,1.468,.441,.363,.225,'837752',FABRIC,.043,.014,-.33)
    p.slab(3.239,.161,1.582,.346,.181,.074,'645d39',FABRIC,.028,.007,-.33)
    p.pipe([(3.138,.315,1.421),(3.166,.404,1.422),(3.327,.423,1.456),(3.372,.314,1.488)],.016,'494027',FABRIC)
    p.box(3.227,.181,1.626,.149,.083,.014,TOFU,PAPER,-.33)
    p.finish()

def outside():
    p=Part("SideMarket")
    p.box(0,-.185,-10.,29.1,.105,14.,'807967',ROAD)
    p.box(0,-.082,-4.,10.,.135,1.871,'a99d82',WALL)
    for k in range(12):
        x=(k-5.5)*1.687
        p.box(x,2.87,-13.152,1.681,6.242,1.579,pick(['957865','a28772','a48e73']),WALL)
        p.box(x,1.247,-12.295,1.325,2.619,.084,pick(['574f41','5d6f5c','42534e','6a5044']),METAL)
        for j in range(12):
            p.box(x,.12+.191*j,-12.233,1.294,.028,.063,'6d6d59',METAL)
        p.box(x,3.12,-12.034,1.692,.52,.277,'aeaa8d',WOOD)
        p.box(x,2.646,-11.477,1.69,.055,1.881,pick(['884033','783630','725531','526959']),FABRIC,(-.251,0,0))
        p.box(x,2.37,-10.556,1.691,.124,.044,'775533',FABRIC)
        p.box(x,4.498,-12.329,1.154,1.406,.086,'364444',METAL)
        for a in [-.48,0,.48]:
            p.box(x+a,4.498,-12.24,.039,1.421,.038,'827a66',METAL)
        p.box(x,4.751,-12.244,1.131,.036,.043,'827a66',METAL)
        p.box(x,5.966,-12.515,1.69,.144,2.021,'595446',WALL)
    for j in range(4):locust(p,(-5.8+4.362*j,-.156,-7.571+j*.195),j)
    for j in range(3):road_bike(p,(-4.921+j*3.812,-.122,-6.882),.422-.876*j)
    tricycle(p,(.57,-.121,-9.151),-.265,0)
    tricycle(p,(6.573,-.121,-8.283),.263,1)
    p.start()
    p.finish()
    p=Part("BeforeNoon")
    for j in range(8):
        x=-5.716+j*1.282
        p.box(x,.512,-10.912,1.159,1.306,.625,'866344',WOOD)
        for k in range(26):
            oval(p,(x+u(-.521,.523),1.182+u(0,.16),-10.89+u(-.31,.31)),(.085,.079,.077),pick(['a54b2a','a78b45','7e8b46','4d712f']) if j%2 else pick(['b3a969','95a853','4f652e']),FOLIAGE,0,6,4)
    p.finish()
    p=Part("SupplyLines")
    p.rod((-3.688,-.109,-6.123),(-3.762,6.64,-6.123),.112,'8c8273',WALL,12,.082)
    for i in range(5):wire(p,(-3.742,4.81+i*.273,-6.166),(12.,4.52+.332*i,-8.),1.17)
    for i in range(3):wire(p,(-14.,3.82+i*.417,-9.),(-3.742,4.81+i*.273,-6.166),1.36)
    p.finish()

def later():
    # The log sits on the left desk, with dog ears, a small red cloth spine,
    # a bent paper clip, a scrap used as a bookmark, and several years of ink.
    p=Part("OnSundays")
    p.start((-.603,.635,-1.102),-.039)
    for j in range(5):
        h=.011+j*.018
        a=u(-.18,.155)
        p.slab(.013,h,.022,.323,.018,.261,pick(['ae845b','928863','823b2b','705138']),PAPER,.009,.002,a)
        p.slab(.02,h+.001,.019,.32,.014,.258,'c6b98e',PAPER,.008,.002,a)
    p.box(.091,.011,.165,.029,.004,.106,'823e2c',FABRIC,.039)
    p.slab(.007,.095,.01,.453,.013,.258,'814c34',PAPER,.005,.001)
    for d in [-1,1]:
        x=.113*d
        p.slab(x,.105,.01,.218,.014,.246,'dfd4b1',PAPER,.004,.002)
        p.box(x,.113,-.071,.179,.001,.003,'a75548',PAINT)
        for j in range(8):
            z=-.048+j*.0213
            p.box(x,.113,z,.188,.0008,.0009,'807862',PAINT)
            for i in range(3):
                if j==7 and d>0:break
                px=x-.091+.056*i
                for k in range(R.randint(3,8)):
                    p.box(px+.005*k,.113,z-.009,u(.001,.005),.0014,u(.001,.012),'365164',PAINT,u(-.61,.91))
        p.box(x-.043,.113,.018,.001,.0008,.18,'a06341',PAINT)
    p.rod((.154,.118,.128),(.237,.119,-.014),.005,'6d473b',WOOD,6)
    p.rod((.154,.118,.128),(.143,.119,.147),.005,'c79c68',WOOD,6,.0008)
    p.start()
    cup(p,.869,.636,-1.308)
    for i in range(11):
        p.rod((.869,.667,-1.308),(.869+u(-.075,.081),u(.789,.871),-1.31+u(-.048,.055)),.0048,pick(['546d74','bb4833','c28843','735540','704634']),WOOD,6)
    p.finish()

    # Jobs: the outcome is tangible on the same desk when the player returns.
    p=Part("Drawings")
    p.start((.009,.636,-1.127),-.037)
    for j in range(3):
        p.slab(.0,.005+.006*j,0,.277,.006,.219,'cebe98',PAPER,.007,.001,u(-.27,.227))
    for k in range(8):
        x=(k%4-1.5)*.064; z=(k//4-.5)*.086
        p.start((x+.009,.024,z-1.127),u(-.421,.712))
        path=[(-.012,0,-.012),(-.005,0,-.028),(.009,0,-.031),(.019,0,-.019),(.01,0,.019),(-.0,0,.024),(-.008,0,.019)]
        p.pipe(path,.0014,'785338',PAINT,5)
        p.pipe([(-.001,0,-.017),(.008,0,-.018),(.009,0,-.012),(.0,0,-.003),(.005,0,.004),(-.003,0,.009)],.001,'9b5541',PAINT,5)
    p.finish()

    p=Part("Ration")
    for i,(x,z) in enumerate([(-.037,-1.053),(.158,-1.289),(.276,-1.005)]):
        for j in range(1+i):
            h=.635+.083*j
            lathe(p,x,h,z,[(0,.095),(.016,.106),(.08,.108),(.084,.107),(.084,.002)],['964731','417567','bc995e'][i],METAL)
            brass_ring(p,(x,h+.079,z),.109,.005,'ccc19d')
        p.pipe([(x-.105,h+.053,z),(x-.111,h+.15,z),(x+.111,h+.15,z),(x+.101,h+.049,z)],.005,IRON)
        p.box(x,h+.037,z+.11,.081,.052,.006,TOFU,PAPER)
    p.finish()

    p=Part("Letters")
    p.start((.0,.635,-1.134),.095)
    for i in range(21):
        p.slab(u(-.07,.086),.003*i+.002,u(-.033,.019),.174,.003,.118,pick(['bd9661','ae8960','b8a881','cebf91']),PAPER,.002,.0006,u(-.132,.171))
    p.box(.036,.066,0,.013,.003,.144,'954733',FABRIC,.019)
    for a in range(4):
        p.rod((.224,.006,.111-.023*a),(.192,.008,-.024-.023*a),.007,['903625','415762','63422f','b2863b'][a],WOOD,6)
    p.finish()

    p=Part("Snooze")
    p.start((-.007,.635,-1.154),-.154)
    for i,c in enumerate(['a99677','738d8a','617774']):p.slab(.0,.024+i*.037,0,.277,.044,.207,c,FABRIC,.023,.014,u(-.081,.113))
    p.box(.0,.124,.06,.278,.002,.021,'a37c66',FABRIC)
    cup(p,.239,.0,.037)
    p.finish()

    for i,label in enumerate(['Pages','Pairs','Secrets']):
        p=Part(label)
        if i==0:
            for k in range(4):
                p.slab(-.061,.024+k*.011,-.013-k*.003,.176,.003,.184,['926041','ccb589','d1c3a3','b9987b'][k],PAPER,.006,.001,(pi/2,0,-.042+.062*k))
        if i==1:
            for k in range(8):p.rod((.044+k*.008,-.092,-.012),(.042+k*.012,.152+u(-.013,.017),-.015),.004,'75412c' if k%2 else 'ad784d',WOOD,7,.005)
        if i==2:
            for k in range(4):
                x=(k-1.5)*.061; z=-.009+k*.0009
                p.add([(x-.041,-.03,z),(x+.045,-.03,z),(x+.018,.08+u(-.04,.035),z)],[(0,1,2),(0,2,1)],['cba866','a5a795','dfd0a1','af7b63'][k],PAPER)
        p.finish((.612,.596,.827))

    p=Part("Eraser")
    p.slab(-.966,.916,-3.082,.071,.026,.052,'bf976e',PAINT,.007,.002,.061)
    p.box(-.972,.917,-3.082,.037,.027,.053,'6d897c',PAPER,.061)
    p.finish()
    p=Part("Memo")
    p.slab(1.879,1.868,-3.,.176,.01,.122,'ddd1a7',PAPER,.003,.001,(pi/2,0,-.125))
    p.box(1.89,1.934,-2.99,.059,.026,.007,'bda875',PAPER,(0,0,-.201))
    p.finish()

if __name__=='__main__':
    clear()
    building()
    dining()
    counter()
    counting()
    objects()
    outside()
    later()
    treadle.build()
    output('NorthWindow07',(.928,1.588,2.45),(-.331,1.13,-1.66))
