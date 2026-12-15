"""After-image behind a classroom slate. Imported parts are local, metre scale.
The watch face and the eraser live in the same world as the folded check slip.
The far yard is an actual perspective set seen through the three chalk holes.
"""
from pathlib import Path
from random import Random
from math import tau,pi,sin,cos,sqrt
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
clear()
r=Random(20200925)
brass='c69b58'
cream='efdcb1'
rim='a4a593'
metal='536665'
denim='2a414c'
jade='62817b'
red='a3372c'

# The faded mint plastic strap has one cracked keeper. Three raised indexes
# on the white dial catch the same light as the clock above the blackboard.
q=Part('LendWatch')
for sign in [-1,1]:
    for dx in [-.0112,.0112]:
        q.rod((dx,sign*.011,.0),(dx*.94,sign*.019,.0),.00176,rim,METAL,10)
    q.rod((-.0114,sign*.0174,.0),(.0114,sign*.0174,.0),.00091,brass,METAL,8)
    q.slab(0,sign*.044,-.0022,.0185,.00364,.056,'60877e',FABRIC,.0021,.00065,(pi*.5+sign*.088,0.,.0))
    for i in range(19):
        z=-.0001-i*.00022
        y=sign*(.02+i*.00243)
        q.box(0,y,z,.017,.0009,.0004,'9db3a2' if i%2==0 else '74988a',FABRIC)
        if i%4==2 and sign<0:q.rod((0,y,z),(0,y,z+.00055),.00116,'28443f',FABRIC,9)
    for x in [-.0085,.0085]:
        q.rod((x,sign*.0186,.00058),(x,sign*.068,-.00342),.00046,'adc7ad',FABRIC,6)
q.rod((.0155,.0002,.0004),(.0201,.0002,.0004),.0025,'ba9e75',METAL,12)
for j in range(6):
    x=.01797+j*.00043
    q.rod((x,0,.0004),(x+.00021,0,.0004),.00259,'e0c69b',METAL,10)
q.slab(.0,.023,.00056,.0209,.0035,.0041,'35544e',METAL,.00081,.00041,(pi*.5,.0,-.049))
for i in range(3):
    q.box(.0039+i*.001,.023,.00239,.00031,.0045,.00011,brass,METAL,(.0,.0,-.365))
for j in [-1,1]:
    q.box(.0101*j,.058,.00033,.0012,.011,.00176,brass,METAL)
q.rod((-.01,.064,.0003),(.01,.064,.0003),.00081,cream,METAL,8)
q.rod((.0,.053,.0004),(.0,.064,.0004),.00061,metal,METAL,7)
for rad,depth,col in [(.0176,.00305,rim),(.01675,.00386,'d4c4a3'),(.01575,.00421,'738f83'),(.01481,.00445,'e7dbb7')]:
    q.rod((0,0,-.00156 if rad>.017 else depth-.001),(0,0,depth),rad,col,METAL if rad>.0156 else PAPER,52)
for j in range(60):
    a=j*tau/60
    b=.01249 if j%5==0 else .0139
    q.rod((cos(a)*b,sin(a)*b,.00458),(cos(a)*.01444,sin(a)*.01444,.00458),.000366 if j%5==0 else .000153,'41544d',PAINT,5)
for a,b,w,c in [(tau*5.82/12,.00855,.00059,'263b43'),(tau*7/12,.01222,.00044,'284344'),(tau*3.3/12,.011,.000194,'bc4436')]:
    q.rod((.0015*cos(a),.0015*sin(a),.00467),(-b*cos(a),-b*sin(a),.00483),w,c,PAINT,8)
q.rod((.0,.0,.00473),(.0,.0,.00511),.00102,brass,METAL,14)
for j in range(13):
    a=r.uniform(0.,tau)
    x,y=.01402*cos(a),.01402*sin(a)
    q.rod((x,y,.0049),(x-.00087,y+.001,.0049),.000062,'fbf8df',PAPER,4)
for h in [-1,1]:
    q.pipe([(.007*h,.027,.002),(.0085*h,.027,-.004),(-.005*h,.027,-.004),(-.008*h,.027,.002),(.003*h,.027,.0026)],.00077,'9b3e2c',FABRIC,6)
    q.pipe([(.004*h,.027,.003),(.009*h,.024,.0038),(.012*h,.016,.0043)],.00073,'9b3e2c',FABRIC,6)
q.finish((-.188,.24,.083))

# Duty paper. The witness wrote hard enough for the top page to emboss
# the second one. The names and the reverse writing are printed in Godot.
q=Part('SlipClamp')
q.slab(0,.012,.0,.232,.012,.305,'70513d',WOOD,.011,.002)
q.slab(.0,.019,.0,.223,.003,.297,'875436',WOOD,.011,.00076)
for i in range(6):
    q.slab(.0,.021+.00067*i,.001,.2,.00066,.278,r.choice(['ddd0af','dacba1','bea988']),PAPER,.001,.00013,r.uniform(-.043,.014))
q.box(.0,.0255,.004,.204,.0013,.274,'e8dfbd',PAPER)
for x in [-.074,-.013,.043]:
    q.box(x,.02625,.019,.00062,.0001,.167,'a55841',PAPER)
for i in range(8):
    q.box(0,.02623,-.064+i*.024,.174,.00011,.00076,'a55841',PAPER)
for x in [-.087,.087]:
    q.box(x,.02624,.02,.00064,.00013,.17,'99432e',PAPER)
for i in [-1,1]:
    q.box(.0,.02623,-.093+i*.0017,.175,.00016,.00071,'97452f',PAPER)
q.slab(0,.027,-.135,.079,.008,.024,metal,METAL,.002,.00055)
q.slab(0,.0314,-.127,.064,.004,.012,rim,METAL,.002,.00053)
for x in [-.032,.032]:
    q.rod((x,.0345,-.134),(x,.0303,-.134),.0029,'957952',METAL,10)
q.pipe([(-.021,.03,-.118),(-.024,.053,-.144),(-.02,.054,-.15),(.02,.054,-.15),(.024,.053,-.144),(.021,.03,-.118)],.00113,'b9aa8a',METAL,7)
for j in range(19):
    x=r.uniform(-.094,.092)
    z=r.uniform(-.119,.135)
    q.box(x,.02626,z,r.uniform(.0005,.0019),.00014,r.uniform(.0002,.0009),'b3a988',PAPER,r.uniform(-.8,1.3))
q.finish()
q=Part('PinkEnd')
q.slab(0,.009,0,.049,.018,.025,'cf9d85',FABRIC,.005,.0015)
q.slab(-.006,.009,.0,.03,.019,.026,'2d6267',PAPER,.002,.0007)
for j in range(3):
    q.box(-.013+j*.0023,.01868,0,.001,.0003,.023,cream,PAPER)
q.box(-.00081,.01872,.0,.0022,.00036,.023,'a84436',PAPER)
for i in range(14):
    q.box(.0171+r.uniform(-.006,.004),.0181,r.uniform(-.009,.009),.00046,.0003,r.uniform(.00062,.004),'725a51',FABRIC,r.uniform(.1,1.5))
q.finish((.154,.031,-.017))
q=Part('ReportHook')
# Blue chalk box and a bent spring pen on the lectern.
q.slab(.0,.019,-.047,.09,.037,.057,'98462f',PAPER,.003,.00014)
q.box(.0,.04,-.047,.087,.006,.052,'cdc9aa',PAPER)
for j in range(5):
    for k in range(8):
        q.rod((-.036+k*.0101,.039,-.066+j*.0096),(-.036+k*.0101,r.uniform(.044,.054),-.066+j*.0096),.0043,r.choice(['efbe79','e4dac7','bcd9ca','f7eac4','f0d9ce']),PAPER,7)
for x,z,az in [(.004,.016,.018),(.043,.041,.19),(-.026,.076,-.12)]:
    q.rod((x-.013,.005,z),(x+.017,.005,z+.03*az),.005,cream,PAPER,9)
q.start((.129,0.,-.02),.29)
q.rod((0.,.01,-.064),(.0,.01,.054),.0062,'833b34',METAL,12)
q.rod((0.,.01,-.033),(.0,.01,.033),.0064,'eacc94',WOOD,10)
q.rod((0.,.01,.054),(.0,.01,.072),.0058,'bc9a69',METAL,8,.0008)
q.finish((-.24,0.,0.))

# The sports ground. Built at life size to take a small lateral camera move.
q=Part('SecondCourt')
q.box(.0,-.132,-14.,64,.254,53.,'a35840',ROAD)
for k in range(-18,18):
    q.box(.0,.003,k*1.55,57,.009,.013,'945741',ROAD)
for x in [-25.,-19.,-9.,9.,19.,25.]:
    q.box(x,-.001,-13.,.074,.015,50.,'ddd4a8',PAPER)
q.box(.0,.001,-16.39,48,.012,.091,cream,PAPER)
for x in [-8.2,6.2]:
    q.start((x,0.,-7.33))
    for h in [-1,1]:
        q.box(h*2.52,.006,3.023,.051,.009,6.084,cream,PAPER)
    for y in [6.14,.091]:
        q.box(.0,.006,y,5.071,.008,.051,cream,PAPER)
    q.pipe([(6.81*cos(j*pi/24),.016,.102+6.81*sin(j*pi/24)) for j in range(25)],.023,cream,PAPER,4)
q.start()
# A dinged raised curb behind the half court.
q.box(-.31,.093,-15.97,64,.207,.442,'867562',WALL)
q.box(0.,.083,-21.11,66,.188,10.11,'b4a684',ROAD)
for z in [-16.31,-17.24,-18.16,-19.08,-20.]:
    for k in range(-14,15):
        q.box(k*2.151,.18,z,2.135,.07,.895,r.choice(['a7947e','948877','a49a86','aaa088']),WALL)
for z in [-20.4,-26.4]:
    for x in range(-24,25,2):
        q.box(x,1.167,z,.071,2.26,.071,'465854',METAL)
        for j in range(9):q.box(x+.215*j,1.194,z,.018,2.027,.018,'51615d',METAL)
    for y in [.491,1.948,2.17]:
        q.box(.0,y,z,50,.052,.052,'566660',METAL)
for k in range(210):
    x=r.uniform(-18,18)
    z=r.uniform(-12,-2)
    q.box(x,.007,z,r.uniform(.021,.13),.009,r.uniform(.016,.035),r.choice(['c58c4b','825838','ae7a37','ddba63','8a582e']),PAPER,r.uniform(-1.5,1.5))
q.finish()
q=Part('OldHoop')
# No glass. The old white backboard has a wooden frame and red tape on the upright.
for x in [-.31,.31]:
    q.rod((x,.114,.0),(x,2.55,-.374),.071,'355d55',METAL,10)
    q.rod((x,2.55,-.374),(x,3.16,1.03),.074,'366057',METAL,10)
    q.rod((x,2.555,-.368),(x,3.61,1.011),.037,'618377',METAL,8)
    q.rod((x,1.43,-.191),(x,2.99,.609),.036,'32574e',METAL,8)
    q.box(x,.121,0,.34,.252,.56,'776753',WALL)
    q.rod((x,1.18,-.155),(x,1.27,-.167),.072,'a84a40',PAPER,10)
for y in [.54,1.706,2.5]:
    q.rod((-.325,y,-.14*y),(.325,y,-.14*y),.029,'42655a',METAL,8)
q.box(0,3.501,1.099,1.83,1.179,.083,'e9dabc',WOOD)
for w,h,y,z,thick in [(1.814,1.163,3.501,1.146,.057),(.624,.484,3.286,1.161,.046)]:
    for i in [-1,1]:
        q.box(i*w*.5,y,z,thick,h,.027,'325348',METAL)
        q.box(0,y+i*h*.5,z,w+thick,thick,.027,'325348',METAL)
for k in range(32):
    q.box(r.uniform(-.85,.85),r.uniform(3.101,4.),1.147,r.uniform(.007,.088),.013,.012,'baa98b',WOOD,.0)
q.box(0.,3.01,1.204,.165,.081,.19,red,METAL)
q.pipe([(.231*cos(k*tau/22),3.048,1.511+.231*sin(k*tau/22)) for k in range(22)],.018,'ae4424',METAL,8,True)
for k in range(11):
    for j in [-1,1]:
        points=[]
        for n in range(5):
            a=k*tau/11+j*n*pi/11
            rad=.226-.019*n
            points.append((rad*cos(a)+n*.013,3.038-n*.103,1.511+rad*sin(a)))
        q.pipe(points,.0058,cream,PAPER,4)
q.finish((5.37,0,-4.019))
q=Part('StandShade')
for j in range(7):
    q.rod((-7+j*2.3,.13,-.03),(-7+j*2.3,3.11,-.053),.069,'456567',METAL,8)
    q.rod((-7+j*2.3,.13,2.51),(-7+j*2.3,2.69,2.51),.063,'456567',METAL,8)
for j in range(84):
    q.box(-7.6+j*.196,2.94,.911,.219,.106+j%2*.069,4.51,r.choice(['60766d','799088','59766f','63766d']),METAL,(.166,.0,.0))
q.box(.4,2.613,3.11,16.737,.217,.113,'304e49',METAL)
q.box(.0,1.11,-.33,16.,1.83,.097,'797763',WOOD)
for k in range(26):
    q.start((-5.6+k*.461,0,.01),r.uniform(-.361,.235))
    cx=r.uniform(.62,.98)
    q.pipe([(.0,.568+.31*sin(j*tau/11),.724+cx+.31*cos(j*tau/11)) for j in range(11)],.037,'3d3830',METAL,6,True)
    q.rod((0,.59,.184+cx),(.0,.61,.745+cx),.079,'373732',METAL,6)
    q.rod((.0,.61,.725+cx),(.0,.962,.445+cx),.035,r.choice(['3a4643','753529','77452d','345865']),METAL,6)
    q.rod((-.229,1.247,.58+cx),(.229,1.247,.58+cx),.033,'383f38',METAL,5)
    q.rod((0.,.58,.691+cx),(0.,1.247,.58+cx),.026,'676355',METAL,6)
    q.box(.0,1.06,.931+cx,.41,.315,.293,'574e3e',METAL)
q.finish((-12.12,0,-19.484))

# Dormitory block, stepped corridor, two mismatched roofs and shaded windows.
q=Part('CourtRange')
for centre,depth,n,length in [(19.45,-33.54,4,12),(-27.,-47.11,4,11),(-42.,-32.,5,4)]:
    w=length*3.305
    q.box(centre,n*1.523,depth-4.,w,n*3.046,7.87,'c9966e',WALL)
    q.box(centre,.936,depth,w,1.83,.197,'8a927a',WALL)
    for i in range(n):
        y=.24+i*3.037
        q.box(centre,y-.051,depth+.637,w+.211,.24,1.927,'d4be92',WALL)
        q.box(centre,y+.507,depth+1.425,w,.962,.135,'d79d74',WALL)
        q.box(centre,y+1.031,depth+1.425,w,.081,.159,'f5d59b',WALL)
        for j in range(length):
            x=centre+3.305*(j-.5*(length-1))
            q.box(x-1.54,y+1.57,depth+1.394,.268,3.139,.413,'e4c296',WALL)
            q.box(x,y+1.626,depth,2.395,1.916,.153,r.choice(['334b52','354447','4f4b48','3a535a']),METAL)
            q.box(x,y+2.142,depth+.127,2.428,.079,.087,'997e61',METAL)
            for offset in [-.44,.44]:
                q.box(x+offset,y+1.64,depth+.128,.076,1.923,.081,'cbac7c',METAL)
            if r.random()<.26:
                q.box(x+.833,y+2.019,depth+.203,.727,1.14,.05,'fbd898',PAPER,-.034)
            if r.random()<.17:
                q.box(x+.271,y+.696,depth+1.618,r.uniform(.57,1.532),.797,.067,r.choice(['664536','b85735','718d86','446365','c2b28d']),FABRIC)
    q.box(centre,n*3.037+.23,depth+.651,w+.57,.33,2.761,'d5ae82',WALL)
    q.box(centre,n*3.037+.514,depth-1.236,w+.38,.547,4.658,'a96042',ROAD)
    q.box(centre,n*3.037+.938,depth,w,.171,.24,'99674c',METAL)
    for i in range(9):
        x=r.uniform(-w*.467,w*.469)+centre
        q.rod((x,n*3.037,-.263+depth),(x,n*3.037+1.587,-.263+depth),.041,metal,METAL,5)
    x=centre-w*.365
    q.box(x,n*3.037+.369,depth-1.091,4.11,3.029,6.44,'a26e52',WALL)
    q.box(x,n*3.037+2.02,depth-1.091,4.644,.276,7.04,'b76e52',WALL)
q.finish()
q=Part('Ridge')
for layer in range(3):
    z=-77.+layer*5.1
    prev=0
    col=['a2958c','786e69','635e5a'][layer]
    for i in range(148):
        x=-90+i*1.25
        h=13.-layer*2.11+2.169*sin(.111*x-.713*layer)+2.42*cos(.197*x-.921*layer)+.611*sin(.49*x)+r.uniform(-.691,.671)
        q.add([(x-1.272,-2,z),(x,-2,z),(x,h,z),(x-1.272,prev,z)],[(0,1,2,3)],col,WALL)
        prev=h
# Neighbourhood boiler plant in the gap between the two school buildings.
for i in range(23):
    x=r.uniform(-28,9)
    z=r.uniform(-60,-53)
    h=r.uniform(2.34,5.862)
    q.box(x,h*.5,z,r.uniform(2.3,5.81),h,3.84,r.choice(['94795f','886f55','c1a177']),WALL)
for x,h in [(-11.27,14.4),(-13.362,9.58)]:
    for k in range(8):
        y=k*h/8
        rr=.57-.224*y/h
        q.rod((x,y,-54),(x,y+h/8,-54),rr,'95462e' if k%2 else 'c5a780',WALL,10,rr-.028)
    q.rod((x,h,-54),(x,h+.176,-54),.396,'564838',METAL,9)
q.finish()
q=Part('WireframeYard')
for x in [-16.07,2.15,24.472]:
    q.rod((x,0,-13.88),(x,7.112,-13.88),.117,'756753',WALL,9,.084)
    for j in [-1,1]:
        q.box(x,6.61+.309*j,-13.88,1.78,.091,.116,'574539',METAL)
        for m in [-1,1]:
            q.rod((x+m*.675,6.611+.309*j,-13.88),(x+m*.675,6.815+.309*j,-13.88),.065,'57534d',METAL,7)
    for y in [2.5,4.51,4.84,5.51]:q.rod((x,y,-13.88),(x,y+.069,-13.88),.121,'443a2e',METAL,7)
for a,b in [(-39.,-16.07),(-16.07,2.15),(2.15,24.472)]:
    for j in range(4):
        y=7.097-j*.167
        amp=.562+.371*j
        q.pipe([(a+(b-a)*k/19+(-1)**j*.674,y-amp*sin(k*pi/19),-13.913+.25*j) for k in range(20)],.014,'3b423d',METAL,4)
q.finish()
q=Part('AutumnPoplar')
# Slim vertical crowns with a few dry lobes. Faceted shell and windblown leaves.
q.rod((0,0,.0),(.067,2.196,.042),.159,'6b4d3b',WOOD,9,.094)
q.rod((.0,.071,.0),(.043,1.38,.027),.16,'dad0a0',WALL,9,.126)
q.rod((.067,2.118,.042),(-.031,7.841,.221),.104,'523b2e',WOOD,8,.024)
for k in range(21):
    a=k*tau*.617
    y=2.425+.284*k
    w=r.uniform(.56,.79)*(1.0-.035*k)
    x,z=cos(a)*w,sin(a)*w+.11
    q.rod((0,y-.511,.04),(x,y+.88,z),.033,'4d3f32',WOOD,5,.016)
    points=[(x,y-.254,z),(x*.84,y+1.723,z)]
    for ring in range(2):
        for j in range(7):
            theta=j*tau/7+ring*.47
            rad=r.uniform(.275,.659)
            points.append((x+rad*sin(theta),y+.323+ring*.596+r.uniform(-.21,.22),z+rad*cos(theta)))
    for j in range(7):
        u=2+j
        v=2+(j+1)%7
        q.add([points[a] for a in [0,1,u,v,7+u,7+v]],[(0,3,2),(2,3,5,4),(1,4,5)],r.choice(['778052','6e7741','858039','535e38','939044','424f36']),PAINT)
        m,n,o=points[u]
        for h in range(3):
            cx=m+r.uniform(-.214,.214)
            cy=n+r.uniform(-.252,.193)
            q.add([(cx-.124,cy+.094,o),(cx,cy-.146,o+.073),(cx+.176,cy+.081,o-.167),(cx+.044,cy+.187,o-.085)],[(0,1,2,3)],r.choice(['838641','5b6936','9b9439','a3a74c','a69a42','747630']),FOLIAGE)
q.finish((-8.,0.,-8.))
# Split wings pivot at the shoulders, forked streamers trail the tail.
q=Part('SwiftBody')
night='222e35'
q.rod((0,0,.114),(0,.003,.06),.012,night,PAINT,7,.043)
q.rod((0,.003,.06),(0,0,-.027),.043,night,PAINT,7,.038)
q.rod((0,0,-.027),(0,-.016,-.105),.039,night,PAINT,7,.012)
q.rod((0,.002,.118),(0,.004,.13),.008,'8a5844',PAINT,5,.001)
q.add([(-.033,-.017,-.044),(-.106,-.038,-.228),(0,-.025,-.111),(.106,-.038,-.228),(.033,-.017,-.044)],[(0,1,2),(0,2,4),(2,3,4)],night,PAINT)
q.rod((0,-.035,.061),(0,-.033,-.002),.019,'c98d66',PAINT,7,.011)
q.finish((.02,.31,.02))
for i in [-1,1]:
    q=Part('SwiftLeft' if i<0 else 'SwiftRight')
    q.add([(i*x,y,z) for x,y,z in [
        (.0,.0,.044),(.096,.032,.062),(.169,.035,.039),(.251,.017,.024),(.354,-.065,-.062),(.182,.018,-.043),
        (.135,.026,-.074),(.067,.013,-.065),(.0,.0,-.049),(.134,.032,.006),(.247,.02,-.011)]],
        [(0,1,9),(0,9,7,8),(9,6,7),(1,2,9),(2,3,10,9),(9,10,5,6),(3,4,10),(10,4,5)],'223139',PAINT)
    for j in range(4):
        q.add([(i*.174,.032,-.031),(i*(.316-.037*j),-.051+.009*j,-.076-.006*j),(i*(.214-j*.017),.009,-.032)],[(0,1,2)],'30383d',PAINT)
    q.finish((.02,.31,.02))
output('Sunspot06',(-.62,2.45,11.6),(.24,3.811,-18.))
