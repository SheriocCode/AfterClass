"""The three storeys on the back of a noodle shop, New Year's Day 2002.
Metres, Godot orientation. North windows at negative Z. Each sloping rail
has nine posts per flight, spaced one tread apart. Keep the post centres
and landing ends paired with scripts/world/half_storey.gd.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import lathe, cup, plant, thermos, brass_ring, wire
from bicycles import complete
from october import basket
import pear_ice
import school_coats
import winter_landing

rand=Random(20020101)
u,pick=rand.uniform,rand.choice
cream='ddd4af'
lime='cbc6ab'
white='efe6ca'
oak='704439'
dark='342d29'
brown='493932'
enamel='597767'
slate='35504d'
teal='567570'
fog='bbc7c7'
grey='807e6d'
red='9c3d2c'
rust='784132'
slip='969380'
brick='826050'
umber='513528'
bud='698550'
iron='494c41'
snow='d6dbde'
paper='e4d6ad'
black='25272a'
light='e8bb6c'
brass='b68b4d'
blue='52738a'
cotton='c1b99b'
wall=['c5c1a0','cbc4a9','c4bea1','c3bca6']
jade=['5e8572','597b6c','637d6a','657965']
tile=['817973','807e73','89877a','807e74','807c73']
R=1.49
TREAD=.3

def plaster(p,w,h,coats=True,waist=1.08):
    # Panel facing the viewer, painted both sides. Patch edges are deliberately uneven.
    if not coats:
        p.box(0,h/2,0,w,h,.183,cream,WALL)
        return
    p.box(0,waist*.5,0,w,waist,.184,pick(jade),WALL)
    p.box(0,(h+waist)*.5,0,w,h-waist,.184,pick(wall),WALL)
    p.box(0,.086,.093,w,.173,.042,'444745',ROAD)
    p.box(0,waist+.009,0,w,.026,.191,'364d41',WALL)
    p.box(0,waist+.046,0,w,.008,.191,'7c8f7a',WALL)
    for i in range(round(w*6.4)):
        x=u(-.468,.468)*w
        y=u(.176,waist+.034)
        if i%4==1:y=u(waist+.144,h-.18)
        r=u(.011,.082)
        c=pick([grey,'9e926d','938668','867466','a99d80',lime] if i%3 else jade)
        if y>waist:c=pick(['bfb798','a89a78','a8a68e','b9b696'])
        vertices=[(x+r*u(.66,1.12)*sin(a*tau/8),y+r*u(.329,1.626)*cos(a*tau/8),.0938) for a in range(8)]
        p.add(vertices,[tuple(reversed(range(8)))],c,WALL)
        p.box(x-r*.84,y+.017,.094,r*.271,r*.211,.002,c,WALL)
    if w>1.5:
        x=u(-.32,.31)*w
        p.pipe([(x-.091,h-.015,.093),(x,h-.221,.093),(x-.047,h-.287,.093),(x+.026,h-.358,.093),(x-.033,h-.611,.093)],.0029,'887968',WALL,4)

def oldglass(p,w,h,n,jamb=oak,bars=False):
    p.box(0,-.041,.004,w+.113,.081,.427,'9c917b',WALL)
    p.box(0,-.023,.181,w+.123,.047,.081,cream,WALL)
    for i in range(n+1):
        x=(i/n-.5)*w
        t=.089 if i%2==0 else .044
        p.box(x,h*.5,0,t,h,.119,jamb,WOOD)
        p.box(x+t*.26,h*.5,.052,t*.27,h,.047,'9c7050',WOOD)
        if i in [0,n]:
            p.box(x,h*.5,.086,.09,h,.041,'76533a',WOOD)
        elif i%2==0:
            p.box(x,h*.451,.081,.062,.118,.02,iron,METAL)
            p.box(x-.027,h*.453,.102,.126,.014,.021,brass,METAL)
            p.rod((x,h*.458,.107),(x,h*.458,.128),.013,brown)
    for y in [.03,h*.685,h-.036]:
        p.box(0,y,0,w,.071,.135,jamb,WOOD)
        p.box(0,y+.026,.051,w,.014,.06,'a07856',WOOD)
    if bars:
        for x in range(15):
            p.box((x/14-.5)*w,h*.5,-.19,.014,h+.058,.014,'3f4648',METAL)
        for a in [-1,1]:
            p.box(0,h*(.5+a*.158),-.191,w,.017,.017,'3e423e',METAL)
    # Putty, a line of melt, the top of the outside sill.
    p.box(0,.002,-.222,w,.045,.313,snow)
    for j in range(n):
        x=w*((j+.5)/n-.5)
        p.box(x,.073,-.019,w/n-.062,.012,.066,cream,PAINT)
        if j%2:
            p.box(x,h*.682,.064,w/n-.03,.005,.02,'b19b78',PAINT)

def grey_floor(p,w,d,count=4):
    p.box(0,-.098,0,w,.162,d,'9c9684',WALL)
    for i in range(count):
        dz=d/count
        z=d*((i+.5)/count-.5)
        p.box(.0,-.01,z,w,.019,dz-.002,pick(tile),ROAD)
        if i==0 or i==count-1:p.box(0,.002,z,w,.004,.027,'646151',ROAD)
    for s in [-1,1]:
        p.box((w*.5-.18)*s,.001,0,.021,.005,d,'605e57',ROAD)

def door(p,open_leaf=False,paint=oak,w=.984,number=False):
    for s in [-1,1]:
        p.box(s*(w/2+.025),1.104,.0,.094,2.208,.235,paint,WOOD)
        p.box(s*(w/2+.077),1.12,.117,.093,2.26,.043,'926447',WOOD)
        p.box(s*(w/2+.009),1.24,.124,.01,1.56,.018,umber,WOOD)
    p.box(0,2.186,.0,w+.19,.086,.246,paint,WOOD)
    p.box(0,2.238,.106,w+.267,.08,.062,'996744',WOOD)
    p.box(0,.022,.0,w+.086,.044,.23,brown,WOOD)
    if open_leaf:return
    p.box(0,1.073,0,w-.009,2.14,.066,paint,WOOD)
    for base,h in [(.129,.584),(.796,.39),(1.261,.744)]:
        for s in [-1,1]:
            p.box(w*.22*s,base+h*.5,.038,w*.377,h,.016,'9f6c47',WOOD)
            p.box(w*.22*s,base+h*.5,.046,w*.364,h-.024,.016,'4d372d',WOOD)
            p.box(w*.22*s,base+h*.5,.057,w*.309,h-.082,.012,paint,WOOD)
    p.box(w*.387,.959,.048,.083,.251,.034,'302f29',METAL)
    p.rod((w*.387,1.018,.06),(w*.387,1.018,.123),.015,brass)
    p.rod((w*.387,1.018,.122),(w*.26,1.018,.122),.017,'ae8948')
    p.box(0,1.571,.065,.32,.32,.014,red,PAPER,(0,0,.7854))
    for x in [-.149,.149]:
        p.box(x,1.571,.074,.035,.011,.002,'d1b078',PAPER)
    if number:
        p.slab(.0,2.315,.119,.338,.026,.157,'224753',METAL,r=.028,rot=(pi/2,0,0))
    # The door has been measured in string, two pieces of tape remain.
    for j in range(4):
        p.box(.6,1.082+j*.103,.142,.053,.009,.002,cream,PAPER,(0.,0.,u(-.3,.3)))

def hall():
    p=Part("OldBlock")
    for j in range(3):
        y=2*R*j
        p.start((0,y,3.16));grey_floor(p,4.146,3.62)
        for side in [-1,1]:
            angle=-side*pi*.5
            # South landing, across from the apartment.
            p.start((side*2.058,y,2.008),angle);plaster(p,1.328,2*R)
            p.start((side*2.058,y,4.34),angle);plaster(p,1.276,2*R)
            p.start((side*2.058,y,3.187),angle)
            p.box(0,2.586,0,1.083,.8,.184,pick(wall),WALL)
            door(p,j==2 and side==1,pick([brown,'694134','645149','694635']),number=True)
            # Sloping strip of wall along the runs, never a diagonal seam through the landing.
            p.start((side*2.058,y,0),angle)
            p.box(0,R,0,2.712,2*R,.184,pick(wall),WALL)
            if (side<0 and j==0) or (side>0 and j==2):
                p.box(0,.584,.009,2.714,1.167,.184,pick(wall),WALL)
            if j<2:
                p.start((0,0,0))
                t=y+(.0 if side>0 else R)
                x=side*1.963
                p.box(x,t+R*.5+.491,0,.021,1.123,3.122,pick(jade),WALL,(side*.5043,0,0))
                for k in range(9):
                    yy=t+R*(k+1)/9
                    z=side*(1.2-.3*k)

                    p.box(x-.008*side,yy+.054,z,.029,.141,.305,'555551',ROAD)
                p.rod((x-.009*side,t+1.13,side*1.35),(x-.009*side,t+R+1.13,-side*1.35),.014,'527264',WALL,4)
        if j==2:
            # The neighbour opens this casement for large things on moving
            # day. It faces the bicycle and the garages, not the stairwell.
            for s in [-1,1]:
                p.start((s*1.613,y,4.882),pi);plaster(p,.894,2*R)
            p.start((0,y,4.882),pi);plaster(p,2.342,.908,False)
            p.box(0,2.778,0,2.36,.424,.211,lime,WALL)
            p.start((0,y+.908,4.882),pi)
            oldglass(p,2.368,1.671,1,'685641')
            # Side-hung halves with the stained white paint rubbed away by
            # the latch. Keep the centre clear for the downward view.
            for s in [-1,1]:
                p.start((s*1.11,y+.952,4.902),-pi*.5-s*.23)
                p.box(.565,.817,0,1.121,1.585,.068,'6b7774',WALL)
                p.box(.565,.663,0,1.033,1.161,.079,'748b90')
                p.box(.565,1.416,0,1.033,.246,.079,'8f9997')
                for j in range(3):
                    p.box((.024,.553,1.106)[j],.81,0,.043,1.573,.089,cream,WOOD)
                for a in (.057,1.257,1.567):
                    p.box(.565,a,0,1.122,.053,.094,cream,WOOD)
                p.box(1.086,.634,.063*s,.038,.196,.067,iron,METAL)
                p.box(1.044,.688,.117*s,.126,.029,.066,brass,METAL)
            p.start()
            p.box(.0,6.862,5.109,2.452,.024,.193,snow,ROAD)
        elif j==1:
            p.start((0,y,4.882),pi);plaster(p,4.111,2*R)
        else:
            for s in [-1,1]:
                p.start((s*1.509,0,4.882),pi);plaster(p,1.149,2*R)
            p.start()
            p.box(0,2.671,4.88,1.91,.622,.196,cream,WALL)
            p.box(0,2.35,4.881,2.073,.139,.233,teal,WOOD)
            for s in [-1,1]:
                p.box(s*.922,1.184,4.91,.128,2.383,.306,teal,WOOD)
                p.start((s*1.205,0,5.284),s*1.079)
                p.box(.0,.574,.0,.891,1.146,.098,'436860',WOOD)
                p.box(0,1.613,0,.893,1.143,.051,'394e47',WOOD)
                for i in range(3):p.box((i-1)*.239,1.716,.036,.175,.806,.016,'697f80')
                for i in range(5):p.box((i-2)*.162,.604,.057,.126,.878,.018,slate,WOOD)
                p.box(-s*.277,1.097,0,.086,.26,.173,black,METAL)
                p.start()
    p.start()
    p.box(0,8.957,.259,4.167,.164,9.532,'b8b194',WALL)
    for i in range(2):
        y=R*(1+2*i)
        p.start((0,y,-2.908));grey_floor(p,4.128,3.116)
        for s in [-1,1]:
            p.start((s*2.058,y,-2.867),-s*pi/2);plaster(p,3.086,R*2)
            p.start((s*1.76,y,-4.385));plaster(p,.61,R*2)
        p.start((0,y,-4.385));plaster(p,2.91,.87,False)
        p.box(0,2.828,.0,2.945,.311,.186,pick(wall),WALL)
        p.start((0,y+.866,-4.385));oldglass(p,2.929,1.824,6)
    p.start()
    p.box(0,.737,-4.398,4.166,R,.215,slate,WALL)
    p.box(0,8.179,-4.395,4.166,1.483,.216,lime,WALL)
    for s in [-1,1]:
        p.box(2.062*s,8.198,-2.901,.18,1.54,3.141,lime,WALL)
        p.box(2.061*s,.741,-2.901,.186,1.51,3.15,cream,WALL)
    p.finish()

def steps():
    p=Part('ConcreteFlights')
    for flight in range(4):
        s=1 if flight%2==0 else -1
        y=flight*R
        p.box(s*1.031,y+R*.5-.113,0,1.878,.222,3.103,'928d7f',WALL,(s*.5043,.0,.0))
        for j in range(9):
            z=s*(1.2-.3*j)
            yy=y+R*(j+1)/9
            p.box(s*1.031,yy-.128,z,1.877,.235,.313,'69695e',ROAD)
            p.box(s*1.031,yy-.023,z+s*.006,1.883,.046,.322,pick(tile),ROAD)
            p.box(s*1.031,yy-.018,z+s*.163,1.883,.033,.016,'a49f8a',ROAD)
            for k in range(3):
                p.box(s*1.038,yy+.001,z+s*(.111-.011*k),1.765,.003,.005,'565349',ROAD)
            for i in range(4):
                p.box(s*u(.26,1.83),yy-.013,z+s*.172,u(.019,.094),u(.003,.017),.002,'6a6c68',WALL)
        p.box(s*.113,y+R*.5+.072,0,.075,.146,3.098,'5f605b',ROAD,(s*.5043,.0,.0))
    p.finish()
    p=Part('LacqueredRail')
    # The top end of each rail comes round the well. One varnished piece.
    for flight in range(4):
        s=1 if flight%2==0 else -1
        y=flight*R
        a=V((s*.164,y+.994,s*1.35))
        b=V((s*.164,y+R+.994,-s*1.35))
        p.rod(a,b,.049,oak,WOOD,12)
        p.rod(a+V((0,.042,0)),b+V((0,.042,0)),.007,'aa7446',WOOD)
        for offset in [-.062,-.664]:
            p.box(.164*s,y+R*.5+.994+offset,0,.047,.032,3.083,'3a4d44',METAL,(s*.5043,.0,.0))
        for j in range(9):
            z=s*(1.2-.3*j)
            yy=y+R*(j+1)/9
            p.box(.164*s,yy+.054,z,.078,.092,.085,'3d4642',METAL)
            p.box(.164*s,yy+.103,z,.063,.031,.068,iron,METAL)
            post=Part('Bar%02d'%(flight*9+j))
            thick=.027 if j%3 else .032
            post.box(.0,.0,.0,thick,.836,thick,pick(['334840','314644','415247','384739']),METAL)
            post.box(.0,.131,.0,thick+.002,.219,thick+.002,pick([iron,'524732','695541']),METAL)
            for i in range(6):
                post.box(.0,u(-.159,.277),0,thick+.0037,.007,thick+.0037,'766853',METAL)
            post.finish((s*.164,yy+.474,z))
            if j in [2,5,8]:
                p.pipe([(s*.164,yy+.533+.107*sin(tau*i/4),z+.106*cos(tau*i/4)) for i in range(4)],.008,'445952',METAL,6,True)
        if flight==0:
            p.rod((s*.164,.0,s*1.356),a,.05,slate)
            oval(p,a,(.062,.074,.063),oak,WOOD)
        if flight<3:
            for h,r,c in [(0,.049,oak),(-.062,.021,slate),(-.664,.017,iron)]:
                p.pipe([(s*.164*cos(pi*j/12),b.y+h,-s*(1.35+.164*sin(pi*j/12))) for j in range(13)],r,c,WOOD if not h else METAL,10)
            for x in [-.145,.0,.145]:
                p.box(x,b.y-.542,-s*1.426,.032,1.096,.036,iron,METAL)
    # Close the unused flight at each end of the stair.
    for s,y in [(-1,0),(1,4*R)]:
        for j in range(11):
            p.box((.164+.176*j)*s,y+.452,1.35,.029,.933,.031,slate,METAL)
        p.box(.874*s,y+.955,1.35,2.087,.082,.082,oak,WOOD)
        p.box(.967*s,y+.271,1.35,1.973,.035,.035,slate,METAL)
    p.finish()
    s=Part('LittleSpoon')
    s.rod((.0,.0,.0),(.0,.011,-.169),.0066,grey,METAL,8,.0037)
    s.box(.0,-.001,-.024,.015,.011,.093,red,WOOD)
    s.box(0,.0,-.059,.018,.013,.006,brass,METAL)
    oval(s,(.0,.011,-.193),(.0224,.0088,.0375),'afa68c',METAL,(.081,.0,.0),13,6)
    oval(s,(.0,.016,-.194),(.019,.005,.032),grey,METAL,(.082,0.,0.),13,6)
    s.finish((-.225,6.904,1.297))

def parcel(p,w,h,d,strap=True):
    p.box(0,h*.5,0,w,h,d,pick(['836043','947447','a47b53']),PAPER)
    p.box(0,h-.024,0,w+.007,.044,d+.009,'bc935e',PAPER)
    p.box(0,h,.0,w+.005,.009,.012,'554431',PAPER)
    if strap:
        for s in [-1,1]:
            p.box(w*.351*s,h*.5,0,.034,h+.017,d+.022,'a3a886',FABRIC)
        p.box(.0,h*.591,d*.5+.006,.179,.112,.003,paper,PAPER)
        for j in range(5):p.box(u(-.012,.012),h*.59+.037-j*.016,d*.5+.009,u(.071,.121),.003,.003,'63554b',PAPER)

def cartons(p):
    for x,y,z,w,h,d,a in [(1.464,2.98,4.217,.725,.463,.577,-.19),(1.421,3.442,4.19,.632,.351,.464,.12),
            (-1.591,5.96,4.16,.681,.416,.688,.184),(-1.608,6.386,4.127,.479,.357,.536,-.018),
            (2.738,5.96,.247,.811,.513,.618,1.588),(2.839,6.479,.288,.485,.428,.61,1.436),
            (4.927,5.96,4.292,.767,.492,.672,.103),(5.84,5.96,4.211,.672,.637,.61,-.201),
            (4.9,6.466,4.219,.612,.257,.508,-.119),(5.511,.0,6.497,.78,.55,.687,.232)]:
        p.start((x,y,z),a)
        parcel(p,w,h,d)

def fan(p,x,y,z):
    p.start((x,y,z),-.578)
    p.slab(0,.043,0,.328,.068,.219,teal,PAINT,.051)
    p.rod((0.,.072,0.),(0.,.468,-.039),.046,'568c83')
    p.rod((0,.475,-.136),(0,.475,.018),.099,teal)
    p.rod((0,.475,.019),(0,.475,.142),.051,white)
    for i in range(3):
        a=tau*i/3
        oval(p,(.122*cos(a),.475+.122*sin(a),.036),(.099,.064,.012),'6b9c94',PAINT,(.241,.074,a-.623),n=11)
    for j in range(6):
        p.pipe([(.039*(j+1)*cos(tau*i/26),.475+.039*(j+1)*sin(tau*i/26),.124-.0016*j**2) for i in range(26)],.0029,'aba890',METAL,5,True)
    for j in range(20):
        a=tau*j/20
        p.pipe([(.235*cos(a),.475+.235*sin(a),-.001),(.232*cos(a),.475+.232*sin(a),.087),(.054*cos(a),.475+.054*sin(a),.132)],.0019,'928e76',METAL,4)
    p.rod((0,.475,.132),(0,.475,.149),.044,red)
    for i in range(4):p.box((i-1.5)*.041,.079,.067,.033,.019,.022,white if i else red)

def side_stories():
    p=Part('Corners')
    cartons(p)
    # One milk cupboard, a salvaged row of bells and wire from three other flats.
    p.start()
    for j in range(3):
        y=2*R*j
        for s in [-1,1]:
            x=1.838*s
            p.rod((x,y+2.652,4.682),(x,y+2.72,1.351),.013,'423f35')
            for i in range(4):
                p.pipe([(x,y+2.654,4.3),(x,y+2.314-i*.041,4.298),(1.91*s,y+2.269-i*.041,3.867),
                        (1.913*s,y+1.54,3.861+i*.029)],.005,dark,METAL,5)
            p.box(1.899*s,y+1.72,3.94,.089,.427,.312,iron,METAL)
            p.box(1.843*s,y+1.717,3.94,.034,.366,.275,slate,METAL)
            p.box(1.823*s,y+1.806,3.94,.018,.129,.237,brown,METAL)
            p.box(1.812*s,y+1.806,3.94,.018,.068,.17,slip,METAL)
            for i in range(4):
                p.box(1.802*s,y+1.814,3.889+i*.036,.009,.043,.026,black,METAL)
        p.box(-1.661,y+.012,3.17,.528,.022,.732,'684b3d',FABRIC)
        for k in range(7):
            p.box(-1.666,y+.024,3.17+(k-3)*.089,.481,.002,.039,'aa754f',FABRIC)
    for j in range(2):
        for k in range(3):
            p.box((k-1)*.418-1.227,1.377+.398*j,4.656,.403,.389,.254,'446353',METAL)
            p.box((k-1)*.418-1.227,1.377+.398*j,4.514,.388,.365,.044,'53746e',METAL)
            p.box((k-1)*.418-1.227,1.438+.398*j,4.489,.227,.031,.013,'31342c',METAL)
    for q in range(4):
        p.box(-1.19+q*.037,1.537+q*.008,4.466,.177,.157,.003,pick([paper,lime,cotton]),PAPER,(-.382,.05,q*.161))
    p.start((-1.733,2.98,4.332),-.98)
    p.box(0,.354,0,.453,.715,.401,'7c5833',WOOD)
    for j in range(3):
        p.box(0,.119+.231*j,-.163,.427,.204,.093,'b38f56',WOOD)
        p.box(0,.119+.231*j,-.213,.224,.066,.017,umber,WOOD)
    p.start()
    # A low pan on an iron shoe rack at 201. Outside the flat it stays cold.
    for j in range(3):
        p.box(-1.742,3.021+j*.159,2.127,.353,.044,.809,slate,METAL)
        for i in [-1,1]:
            oval(p,(-1.7,3.101+j*.159,2.107+i*.083),(.147,.066,.063),pick([brick,dark,'4a4e4d']),FABRIC,(0,0,.154))
    for z in [1.732,2.513]:
        p.box(-1.654,3.148,z,.023,.418,.025,slate,METAL)
    for i in range(5):
        y=[.0,R,2*R,3*R,4*R][i]
        z=3.139 if i%2==0 else -2.561
        drop=1.842 if i==3 else .377
        y+=2.74
        if i==3:y+=1.49
        p.box(.0,y+.019,z,.175,.076,.176,iron,METAL)
        p.rod((0,y,z),(0,y-drop,z),.009,black,METAL)
        p.rod((0,y-drop+.076,z),(0,y-drop-.027,z),.038,cream)
        oval(p,(0,y-drop-.074,z),(.063,.083,.063),light,LAMP,n=12,h=6)
    p.finish()

def piano(p,x,z,w,ytop,depth):
    p.slab(x,ytop-.023,z,w,.046,depth,oak,WOOD,.027,.007)
    p.box(x,ytop-.081,z,w-.062,.121,depth-.042,'885338',WOOD)
    p.box(x,ytop-.098,z+depth*.5-.022,w-.096,.086,.045,'996447',WOOD)
    p.rod((x,ytop-.095,z+depth*.5),(x,ytop-.095,z+depth*.5+.022),.015,brass)
    for s in [-1,1]:
        for k in [-1,1]:
            p.box(x+(w*.5-.056)*s,ytop*.5-.05,z+k*(depth*.5-.072),.063,ytop-.099,.061,umber,WOOD)
        p.box(x+(w*.5-.064)*s,.183,z,.031,.067,depth-.143,brown,WOOD)

def magazine(p,x,h,z,col,rot=.0):
    for j in [-1,1]:p.box(x,h+.011*j,z,.227,.0019,.152,col,PAPER,rot)
    p.box(x,h,z,.223,.021,.145,'e0cca1',PAPER,rot)
    p.box(x-.11*cos(rot),h,z+.11*sin(rot),.009,.021,.152,col,PAPER,rot)
    p.box(x-.051*cos(rot),h+.013,z+.051*sin(rot),.058,.001,.126,paper,PAPER,rot)

def halfway():
    p=Part("HalfWindow")
    p.start((0,3*R,0))
    piano(p,-.644,-3.883,1.538,.767,.546)
    # The old school desk, three torn corners and the copybook spine.
    for i in range(35):
        p.box(u(-1.383,.066),.7688,u(-4.1,-3.645),u(.013,.121),.002,.004,pick([brown,'a4734d']),WOOD,u(-.43,.538))
    for i in range(4):magazine(p,-1.177+.015*i,.783+.026*i,-3.926,pick([slate,red,blue,brick]),u(.1,.35))
    p.box(-.678,.779,-3.889,.442,.019,.341,'916c48',PAPER,-.043)
    for j in range(3):
        p.box(-.66,.79+j*.003,-3.886,.421,.003,.32,'c69e70' if j==0 else paper,PAPER,u(-.02,.15))
    p.rod((-.301,.774,-3.771),(-.254,.774,-3.987),.0068,red,WOOD)
    p.rod((-.254,.774,-3.987),(-.251,.774,-4.007),.0066,'e1af73',WOOD,7,.0008)
    p.rod((-.173,.775,-3.741),(.019,.775,-3.708),.008,blue,WOOD,6)
    cup(p,-.063,.768,-4.023,cream)
    for i in range(6):
        p.rod((-.063,.81,-4.022),(-.063+u(-.066,.066),u(.941,1.061),-4.022+u(-.072,.071)),.006,pick([oak,red,blue,cream,iron]),WOOD,6)
    # The first pencil marks are at a toddler’s height.
    for i in range(13):
        p.box(-1.954,.631+i*.071,-3.417,.006,.009,u(.038,.27),pick([grey,iron,umber]),PAINT,(u(-.12,.09),0,0))
    p.start((1.486,3*R,-3.518),-1.29)
    p.box(.0,.238,0,.797,.48,.479,'7e673e',WOOD)
    p.box(.0,.484,0,.827,.041,.504,'91633b',WOOD)
    for s in [-1,1]:
        p.box(.31*s,.247,.001,.025,.501,.512,slate,METAL)
        p.box(.263*s,.464,.266,.064,.096,.018,brown,METAL)
    p.start((0,R,0))
    basket(p,1.424,.04,-3.764,.43)
    for j in range(6):
        x=1.404+.189*cos(tau*j/6)
        z=-3.762+.181*sin(tau*j/6)
        oval(p,(x,.179,z),(.123,.092,.12),'ead1ac',FABRIC,n=9)
    p.pipe([(1.107,.266,-3.778),(1.139,.48,-3.773),(1.356,.595,-3.76),(1.652,.512,-3.762),(1.777,.241,-3.77)],.018,'ad8042',WOOD)
    p.pipe([(1.38,.59,-3.767),(1.382,.88,-4.173),(1.374,.99,-4.239),(1.399,1.111,-4.318),(1.287,1.332,-4.419)],.009,cotton,FABRIC)
    for i in range(4):
        for j in range(4):
            p.rod((-1.679+i*.177,.053+j*.17,-3.611),(-1.705+i*.177,.056+j*.17,-4.241),.092,pick([dark,'534538','604c40']),WOOD)
    p.box(-1.462,.756,-3.928,.907,.091,.692,oak,WOOD)
    p.start()
    for y in [1.49,4.47]:
        for x in [1.596,1.664]:
            p.rod((x,y-.24,-4.223),(x,y+3.102,-4.223),.032,'5c4c42')
            for k in range(4):
                p.rod((x,y+.63+.697*k,-4.223),(x,y+.77+.697*k,-4.223),.041,'7d675c',METAL)
    # Twisted cable along the top rail ends in a little speaker.
    for j in range(2):
        p.pipe([(-1.879,7.447,2.013),(-1.934,7.171,1.311),(-1.926,7.127,-1.268),(-1.927,6.307,-2.813-j*.016),
            (-1.921,6.344,-3.553-j*.018),(-1.915,6.107,-3.671)],.0075,brown,METAL)
    p.finish()
    p=Part("StoryBook")
    for j in range(6):magazine(p,0,j*.0022-.014,.0,'7b5541' if j<5 else 'a94932',-.07)
    for x in [-.026,.021,.062]:
        p.box(x,.011,.0,.034,.002,.117,pick(['775538',brass,'f6cf7d']),PAPER,-.07)
    p.finish((-.654,5.293,-3.881))

def flat():
    p=Part('LanRoom')
    y=4*R
    p.start((5.204,y,1.498));grey_floor(p,6.282,6.966,14)
    p.box(0,2.981,0,6.47,.144,7.1,'cdc2aa',WALL)
    p.start((5.202,y,4.883),pi);plaster(p,6.398,R*2)
    p.start((8.32,y,1.478),-pi/2);plaster(p,6.926,R*2)
    p.start((2.055,y,-1.661),pi/2);plaster(p,.688,R*2)
    for x,w in [(2.547,1.05),(5.528,.814),(7.982,.851)]:
        p.start((x,y,-1.915));plaster(p,w,2*R)
    for x,w in [(4.112,2.141),(6.764,1.649)]:
        p.start((x,y,-1.915));plaster(p,w,.912,False)
        p.box(0,2.744,.0,w,.466,.197,lime,WALL)
        p.start((x,y+.909,-1.915));oldglass(p,w,1.642,4 if w>1.96 else 3,brown)
    # The partial wall still carries a strip of wallpaper behind the bed.
    p.start((5.44,y,-1.192),-.5*pi);plaster(p,1.553,R*2)
    p.start((5.44,y,1.397),-.5*pi);plaster(p,.504,R*2)
    p.start((7.833,y,1.546),pi);plaster(p,.813,R*2)
    p.start((5.44,y,1.29))
    p.box(0,2.722,-.866,.21,.491,2.164,lime,WALL)
    p.start((5.44,y,.409),-.5*pi);door(p,True,w=1.489)
    p.start((0,y,0))
    p.pipe([(2.196,2.244,4.614),(2.217,2.211,4.057),(2.204,2.347,2.769),(2.18,2.111,1.253),(2.167,2.191,-1.765)],.008,'7f6041',FABRIC)
    for j in range(7):
        z=4.004-j*.788
        if 2.24<z<3.89:continue
        if z>3.88:z+=.18
        # Small gouaches for the neighbours, in the order she painted them.
        x=2.118
        p.box(x,1.792,z,.012,.602,.443,'d8ccb1',PAPER,(u(-.06,.05),0.,0.))
        p.box(x+.014,1.816,z,.006,.449,.361,pick(['889e99','b2aa89','93aaa8','5f7c78']),PAPER)
        if j%2:
            p.box(x+.019,1.71,z,.005,.222,.311,'b8996d',PAPER)
            p.box(x+.023,1.786,z-.04,.005,.018,.161,umber,PAPER)
            for k in range(4):
                p.box(x+.024,1.719,z-.131+k*.068,.006,.067,.044,iron,PAPER)
            oval(p,(x+.026,1.955,z+.021),(.004,.034,.033),red,PAPER,n=8)
        else:
            # A tower, a clothes line and the black roofs below it.
            p.box(x+.021,1.616,z,.005,.061,.332,teal,PAPER)
            p.box(x+.023,1.768,z+.061,.004,.262,.061,'745344',PAPER)
            p.box(x+.026,1.913,z+.061,.004,.069,.133,brick,PAPER)
            p.box(x+.031,1.781,z,.006,.007,.342,brown,PAPER,(.181,0,0))
            p.box(x+.036,1.738,z-.061,.007,.087,.062,cream,PAPER)
        p.box(x+.023,2.13,z,.048,.136,.027,oak,WOOD)
        p.rod((x,2.087,z-.325),(x,2.087,z+.33),.0054,slate,FABRIC)
    # Leave the doorway free. The cord spans the frame at lintel level.
    p.box(4.113,.419,-1.448,2.044,.837,.683,'7f623f',WOOD)
    p.box(4.113,.871,-1.44,2.132,.068,.741,slip,ROAD)
    for j in range(9):
        p.box(3.173+j*.231,.424,-1.097,.218,.756,.026,pick(['7a583a','81634a','885c39']),WOOD)
    for x in [3.321,4.282,4.606,4.891]:
        p.box(x,.624,-1.069,.047,.08,.024,brass,METAL)
    for x in [3.302,3.396,4.751]:
        p.rod((x,.905,-1.514),(x,.941,-1.514),.048,'8c6955',WOOD)
    p.pipe([(3.447,.016,-1.792),(3.447,1.255,-1.795),(3.733,1.255,-1.796),(3.739,1.255,-1.508),(3.739,1.208,-1.508)],.019,'60665d',METAL)
    p.rod((3.447,1.105,-1.768),(3.447,1.105,-1.732),.051,'986653')
    p.rod((3.373,1.107,-1.722),(3.519,1.107,-1.722),.012,brass)
    thermos(p,4.841,.905,-1.514,'a3442d')
    cup(p,4.711,.906,-1.229,cream)
    plant(p,3.211,.958,-1.508,.118)
    for j in range(13):
        p.box(7.011+.093*(j-6),.428,-1.719,.073,.684,.161,'ccc1a7',METAL)
    for h in [.148,.614]:
        p.rod((6.378,h,-1.711),(8.26,h,-1.711),.027,'b4ad94')
    school_coats.make(p)
    p.start((7.929,y,2.976),-1.571)
    piano(p,.0,.0,2.335,.737,.628)
    fan(p,7.782,y+.737,3.584)
    p.start((7.634,y,2.573),-1.22)
    for j in range(4):magazine(p,.0,.753+j*.023,.0,pick([oak,blue,slate,iron]),u(-.193,.162))
    p.start((0,y,0))
    # The low daybed and a rolled striped quilt.
    p.box(3.367,.287,4.204,1.856,.455,.983,brown,WOOD)
    p.slab(3.363,.546,4.202,1.861,.116,1.016,'927566',FABRIC,.072,.011)
    p.box(3.322,.611,4.469,1.633,.024,.399,'65848c',FABRIC)
    p.rod((2.689,.79,3.797),(2.689,.79,4.676),.198,'6f857e',FABRIC,18)
    for j in range(8):
        p.rod((2.689,.79,3.847+j*.104),(2.689,.79,3.875+j*.104),.203,'bdb398',FABRIC,18)
    for x,z in [(6.328,3.276),(3.883,.645)]:
        p.rod((x,2.911,z),(x,2.372,z),.007,black)
        lathe(p,x,2.243,z,[(.0,.176),(.031,.193),(.09,.063),(.167,.051)],'456556',METAL)
        oval(p,(x,2.246,z),(.063,.083,.066),'ffd086',LAMP)
    p.finish()

def willow(p,base,size):
    # Winter, the long shoots hang bare. No alpha planes.
    a=V(base)
    v=a+V((u(-.24,.43),2.7,u(-.099,.45)))*size
    p.rod(a,v,.169*size,'614938',WOOD,8,.124*size)
    for i in range(6):
        ang=tau*i/6+u(-.24,.27)
        v1=v+V((cos(ang),u(1.43,3.32),sin(ang)))*size
        p.rod(v,v1,.096*size,'523f32',WOOD,6,.052*size)
        for k in range(4):
            phi=ang+u(-1.082,1.18)
            v2=v1+V((cos(phi)*u(.26,1.372),u(1.0,2.2),sin(phi)*u(.3,1.5)))*size
            p.rod(v1,v2,.044*size,'604a36',WOOD,6,.018*size)
            for j in range(4):
                t=phi+u(-1.,1.)
                v3=v2+V((cos(t),u(-.47,1.21),sin(t)))*size
                p.rod(v2,v3,.017*size,'664e3c',WOOD,5,.006*size)
                for m in range(2):
                    v4=v3+V((u(-.4,.4),u(-1.48,.935),u(-.451,.471)))*size
                    p.rod(v3,v4,.008*size,'695234',WOOD,4,.003*size)

def water_tower(p):
    p.start((5.76,0,-24.87))
    lathe(p,0,0,0,[(0,1.866),(.373,1.86),(.418,1.622),(11.66,1.088),(12.714,2.791),(12.769,2.89),
        (15.668,2.893),(15.725,3.032),(15.879,3.041),(16.29,.051)],'8d7362',WALL,32)
    for y in [.22,.85,3.072,7.033,11.133,12.909,15.56]:brass_ring(p,(0,y,0),2.914 if y>11.5 else 1.712-.047*y,.059,'635a4c',METAL,36)
    for i in range(3):
        p.box(-.1,14.121+i*.087,2.897,2.7,.039,.037,'e8d2bc',PAINT)
    for x in [-.196,.217]:p.rod((x,1.021,1.93),(x,11.899,1.978),.028,'393027')
    for i in range(34):p.rod((-.228,1.257+.313*i,1.976),(.239,1.257+.313*i,1.976),.023,'423938')
    lathe(p,0,0,0,[(15.919,3.101),(16.378,.001)],snow,ROAD,32)
    p.rod((0,15.384,0),(0,17.616,0),.042,iron,METAL)

def blocks(p,n):
    w=n*2.46
    p.box(0,6.014,-3.177,w,12.03,6.355,'997560',WALL)
    p.box(0,12.051,-3.214,w+.246,.16,6.83,snow,ROAD)
    for j in range(4):
        h=3.004*j
        p.box(0,h+.18,.008,w,.16,.14,'875744',WALL)
        for i in range(n):
            x=(i-(n-1)*.5)*2.46
            p.box(x,h+1.567,.023,1.643,1.784,.081,'bfa885',WALL)
            p.box(x,h+1.576,.073,1.483,1.68,.03,pick(['455156','b79867','4d595a','70604a','354346']),LAMP if rand.random()<.081 else PAINT)
            for yy in [.718,1.833,2.447]:p.box(x,h+yy,.102,1.684,.072,.081,paper,WOOD)
            for xx in [-.31,.34]:p.box(x+xx,h+1.571,.101,.068,1.739,.082,cream,WOOD)
            if i%3==2:
                p.box(x,h+.357,.536,2.001,.783,.776,'967767',WALL)
                p.box(x,h+.749,.536,2.09,.044,.854,snow,WALL)
                if rand.random()<.45:p.box(x+.083,h+.683,.969,1.04,.832,.057,pick([blue,red,teal,brown]),FABRIC)
    for x in range(4):p.box(u(-.389,.42)*w,12.574,-u(.689,5.174),.461,1.304,.604,'5f4937',WALL)

def yard():
    p=Part('NorthWaterTower')
    water_tower(p)
    for x,z,a,n in [(-12.871,-20.978,.061,8),(21.691,-22.,-.575,9),(-12.388,-9.827,1.457,9),(9.312,-41.79,.18,12),
         (-13.,21.227,3.012,12),(9.419,26.34,3.061,9),(14.474,11.707,-1.609,7)]:
        p.start((x,u(-.34,.66),z),a);blocks(p,n)
    p.start()
    p.box(0,-.074,0,133.1,.098,94.41,snow,ROAD)
    for x,z in [(-6.2,-10.2),(2.931,-11.017),(10.821,-9.811),(-7.903,13.784),(5.428,11.594)]:
        willow(p,(x,0,z),u(1.,1.771))
    for x,z in [(-5.811,-13.423),(9.167,-13.964),(-7.105,8.574),(7.281,9.7)]:
        p.rod((x,0,z),(x,9.,z),.119,'73685a',ROAD,9,.073)
        for k in range(2):p.box(x,8.549-k*.42,z,1.863,.113,.217,iron,METAL)
    for k in [-1,0,1]:
        wire(p,(-5.811+.74*k,8.72,-13.423),(9.167+.74*k,8.72,-13.964),.779,.017)
        wire(p,(-7.105+.68*k,8.677,8.574),(7.281+.68*k,8.677,9.7),.534,.015)
        wire(p,(7.281+.68*k,8.677,9.7),(9.167+.74*k,8.72,-13.964),1.152,.019)
    # Window at one and a half looks onto the open air, not into the wall.
    p.start()
    for x in [7.617,-8.453]:
        p.box(x,2.186,-9.829,7.872,4.372,5.126,'886642',WALL)
        p.box(x,4.4,-9.829,8.141,.14,5.334,snow,ROAD)
    p.finish()

def outside():
    p=Part('FactoryYard')
    # The open door, with a high glazed canopy.
    for s in [-1,1]:
        for n in range(3):
            p.start((s*5.47,n*2.98,4.882),.0)
            if s==1 and n==2:continue
            p.box(0,1.49,-.041,6.823,3.,.178,pick(['906f54','92694b','8c664d']),WALL)
            for k in [-1,1]:
                p.box(k*1.327,1.548,.053,1.741,1.716,.126,paper,WALL)
                p.box(k*1.327,1.534,.118,1.603,1.583,.073,pick(['455457','495454','9e8b64']))
                for j in [-1,1]:p.box(k*1.327+j*.317,1.524,.169,.043,1.602,.036,lime,WOOD)
                p.box(k*1.327,1.817,.176,1.668,.055,.046,paper,WOOD)
                p.box(k*1.327,.757,.176,1.855,.069,.381,snow,ROAD)
            p.box(0,.195,.121,6.821,.391,.211,'6a594b',ROAD)
        p.start()
        p.box(s*6.14,2.816,5.186,.102,5.641,.118,grey,METAL)
        p.box(s*6.06,.467,5.218,.251,.933,.261,'5a5750',METAL)
        p.box(s*4.667,2.602,6.442,6.248,.213,3.427,'6d6253',WALL)
        p.box(s*4.667,2.732,6.442,6.421,.068,3.678,snow,ROAD)
        p.box(s*4.744,1.251,6.438,6.209,2.52,3.012,brick,WALL)
        for i in range(2):
            x=s*(3.241+2.994*i)
            gate = Part('MothersGate') if s > 0 and i == 1 else p
            gate.box(x,1.127,7.976,2.663,2.178,.129,'433e35',METAL)
            c=['416466','696a5a','84533a','5e6b58'][i+(s+1)]
            for n in range(28):
                gate.box(x,2.053-.072*n,8.046,2.578,.063,.044,c,METAL,(.144,.0,.0))
            for t in [-.982,.981]:
                gate.box(x+t,.251,8.079,.082,.117,.045,dark,METAL)
                gate.box(x+t,.28,8.092,.046,.031,.072,brass,METAL)
            if gate is not p:gate.finish()
            p.box(x,2.247,8.095,2.879,.29,.293,'644c37',METAL)
            p.box(x,2.402,8.112,2.911,.026,.338,snow,ROAD)
    p.box(0,2.646,5.347,3.334,.192,.844,grey,WALL)
    p.box(0,2.761,5.342,3.366,.061,.896,snow,ROAD)
    p.box(0,2.021,14.833,25.,4.042,.264,brick,WALL)
    for i in range(14):
        p.box((i-6)*2.245,1.491,14.681,2.097,2.89,.114,pick(['6a644f','746856','717465','795948']),METAL)
    p.box(0,4.132,14.75,26.,.193,.67,snow,ROAD)
    p.box(0,-.027,8.661,13.9,.046,8.51,'746758',ROAD)
    for j in range(121):
        x=u(-6.7,6.7)
        z=u(8.419,13.884)
        if j%7==0:x=u(-1.288,1.288);z=u(4.912,7.734)
        if abs(x)<.9 and z<11.621 and rand.random()<.879:continue
        r=u(.106,.662)
        oval(p,(x,.002,z),(r,.007,u(.065,.546)),pick([snow,'bbc3c0','a3a5a2','a3a59a']),ROAD,n=8,h=2,rough=.062,smooth=False)
    for x in [-6.804,6.711]:
        for j in range(3):
            p.box(x,.881,9.099+j*1.378,.065,1.761,1.36,'6a6856',METAL)
            for k in range(9):p.box(x,.885,8.461+j*1.378+.156*k,.087,1.771,.023,grey,METAL)
    p.start((2.917,0.,9.417),-1.461);complete(p,True,'395e53')
    p.start((3.804,.0,8.644),.812);complete(p,False,'434f57')
    p.start((-5.1,.0,8.774),-.718);complete(p,False,'6a4737')
    p.start((-4.62,.0,9.201),-.822);complete(p,False,'2e3938')
    p.start()
    # On the left, where the baking wagon leaves its tracks.
    for s in [-1,1]:
        z=9.788+.291*s
        p.box(-3.561,.011,z,4.737,.006,.051,'594735',ROAD,-.118)
    p.start((-2.834,.0,8.815),-.154)
    p.box(0,.397,0,1.428,.054,.741,oak,WOOD)
    for k in range(4):
        p.box(0,.467+k*.12,.0,1.326,.116,.701,pick([oak,'916547','90653e']),WOOD)
        p.box(0,.49+k*.12,.0,1.35,.026,.73,grey,METAL)
    p.box(0,.931,0,1.44,.118,.781,'b6a887',FABRIC)
    p.pipe([(-.88,.012,0.),(-.88,.463,.0),(-.763,.714,0.),(-.623,.657,0.)],.029,iron,METAL)
    for s in [-1,1]:
        p.pipe([(.418,.207+.193*cos(tau*i/24),.414*s+.193*sin(tau*i/24)) for i in range(24)],.02,black,METAL,6,True)
        p.box(.418,.214,.408*s,.044,.426,.042,iron,METAL)
    p.finish()

if __name__=='__main__':
    clear()
    hall()
    steps()
    side_stories()
    halfway()
    flat()
    yard()
    outside()
    winter_landing.make()
    pear_ice.make()
    output('HalfStorey08',(-.639,7.538,2.308),(-.49,5.764,-3.871))
