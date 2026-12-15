"""North stands, a borrowed pair of racquets and one school seen from a paper plane.
Local ground is Y=0; the small PE counter is at the rear of the 4.6 m landing.
Repeated high school wings, street trees and coaches are instanced by the game.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
clear()
rng=Random(40437)
u=rng.uniform
ch=rng.choice
stone='aa9d84'
chalk='edddbe'
post='38675c'
paint='65827a'
oxide='a74931'
ink='334343'
rail='2e5349'
rise=4.60
def arc(p,x,y,z,r,b,c,a=0,end=tau,n=46,tag=PAINT):
    for j in range(n):
        k=a+(end-a)*(j+.5)/n
        p.box(x+cos(k)*r,y,z+sin(k)*r,b,.005,r*(end-a)*1.011/n,c,tag,-k)

def landing():
    p=Part('UpperStand')
    p.box(0,2.26,4.09,21.16,4.52,8.82,'b1aa91',WALL)
    p.slab(0,4.535,4.0,21.65,.125,9.02,'97968a',WALL,.026,.014)
    for j in range(4):
        for i in range(17):
            p.box((i-8)*1.251,4.59,j*1.497+.296,1.244,.026,1.49,ch(['c0b39c','beb59f','bcb098','c6bba4']),WALL)
    p.start((0,rise,0))
    for j in range(6):
        p.box(0,-4.272+j*.352,-5.815+j*.974,21.36,.656+j*.704,.966,'aca590',WALL)
        p.box(0,-3.938+j*.704,-5.815+j*.974,21.39,.044,1.012,'dad2ba',WALL)
    # Roof slab and the open central overlook.
    p.box(-1.1,1.946,6.89,19.11,4.024,2.902,'d3c09e',WALL)
    p.box(-1.126,.544,5.42,19.075,1.091,.153,'798777',WALL)
    p.box(-1.1,1.113,5.457,19.11,.053,.188,post)
    for j in range(3):
        p.box(-1.1,.073+.079*j,5.317,19.115,.077,.083,['6a6456','8f8f7e','9e9e88'][j],WALL)
    p.box(0,3.477,5.931,21.785,.241,4.822,'c3bda4',WALL)
    p.box(0,3.476,3.517,21.753,.117,.039,'a35332')
    for x in [-9.61,-5.442,3.48,8.275]:
        p.box(x,1.678,3.899,.326,3.386,.314,'ccc0a2',WALL)
        p.box(x,.534,3.899,.341,1.081,.331,'7c8c7d',WALL)
        p.box(x,1.113,3.899,.351,.045,.336,post)
        p.box(x,.098,3.899,.355,.186,.349,'8d8673')
    for x in [-8.16,1.957,6.075]:
        door=x!=1.957
        y=1.26 if door else 1.843
        h=2.52 if door else 1.385
        w=1.84 if door else 2.13
        p.box(x,y,5.283,w,h,.11,'354948')
        for side in [-1.,1.]:
            p.box(x+side*w*.25,y,5.223,w*.475,h-.084,.042,'526666',WOOD)
            p.box(x+side*w*.25,1.775,5.194,w*.386,.844,.024,'394748' if x<1 else '526061')
            for d in [-1.,1.]:
                p.box(x+side*w*.25+d*w*.113,1.775,5.179,.034,.873,.042,'b2b49d',METAL)
            if door:
                p.box(x+side*.114,1.023,5.131,.082,.223,.068,'967442',METAL)
                p.rod((x+side*.11,1.042,5.146),(x+side*.257,1.042,5.045),.02,'bf9c54')
                p.box(x+side*.46,.56,5.188,.691,.754,.027,'435f58',WOOD)
        p.box(x,2.359,5.183,w-.148,.218,.041,'a7ad98',METAL)
    # The return hatch, rolled up as far as the worn numeral and padlock.
    p.box(-2.235,1.73,5.267,3.882,1.85,.227,'645c4b',WOOD)
    p.box(-2.235,1.67,5.146,3.61,1.63,.131,'292b26')
    for i in range(5):
        p.box(-2.235,2.476-.111*i,5.041,3.682,.096,.112,'66786d',METAL)
        p.box(-2.235,2.46-.111*i,4.977,3.682,.013,.011,'adb09a',METAL)
    for x in [-3.951,-2.007,-.498]:
        p.box(x,1.409,5.047,.067,1.252,.118,'849288',METAL)
    for i in range(5):
        p.box(-3.739+i*.259,1.243+u(-.023,.066),5.017,.214,.452,.209,ch(['973c33','a47733','405450']),PAPER)
        p.box(-3.744+i*.259,1.293,4.906,.18,.052,.01,'e8d9aa')
    p.slab(-2.235,.992,4.957,4.134,.112,.739,'856246',WOOD,.024,.017)
    p.box(-2.235,.477,5.164,3.956,.952,.312,'627963',WOOD)
    for i in range(17):
        p.box(-4.086+i*.232,.479,4.999,.014,.941,.022,'495c50',WOOD)
    p.box(-2.235,2.919,5.258,3.274,.513,.18,'ddd1ad')
    p.box(-2.235,2.919,5.144,3.241,.458,.066,post)
    p.slab(-3.311,1.061,4.92,.313,.035,.378,'aa8261',WOOD,.014,.007,.226)
    for i in range(2):
        p.slab(-3.307,1.083+.01*i,4.924,.285,.009,.343,'e8ddbc',PAPER,.002,0,.19+i*.051)
    for i in range(10):p.box(-3.37+.0063*i,1.098,4.796+.029*i,.245,.0013,.0013,'717769',PAPER,.235)
    p.rod((-3.372,1.11,4.80),(-3.222,1.11,4.93),.006,'2a5244',PAINT)
    p.box(-1.377,1.303,4.906,1.003,.497,.082,'3e584d')
    p.box(-1.377,1.303,4.859,.945,.442,.014,'ddcead',PAPER)
    p.box(6.117,2.851,5.275,1.757,.391,.121,'36615b')
    # Real fencing fixed to the curb, rust and chips accumulated at each joint.
    for x in [-10.397,10.397]:
        for j in range(11):
            p.rod((x,0,j*.54),(x,1.062,j*.54),.023,post)
        p.rod((x,1.062,.016),(x,1.062,5.53),.04,post)
    p.box(0,.085,-.126,21.218,.199,.348,'a39e85',WALL)
    for j in range(13):
        x=(j-6)*1.735
        p.slab(x,.199,-.017,.196,.043,.138,'646a5c',METAL)
        p.rod((x,.192,-.017),(x,1.062,-.017),.041,rail,METAL,11)
        for y in [.181,.752,1.012]:p.rod((x,y,-.017),(x,y+.033,-.017),.046,ch(['886646','476b5e']))
    for y,r in [(.269,.019),(.746,.026),(1.062,.042)]:
        p.rod((-10.434,y,-.017),(10.434,y,-.017),r,post,METAL,13)
    for j in range(72):
        x=(j-36)*.289
        p.rod((x,.274,-.017),(x,.749,-.017),.0115,'547562',METAL,5)
    for i in range(43):
        x=u(-10.366,10.2)
        p.rod((x,1.062,-.017),(x+u(.02,.071),1.062,-.017),.0426,ch(['687761','63755d','9d8057']),METAL,12)
    # Sorting desk, two battered stools and stacks of copied paper.
    for x,z,width in [(0.,.412,1.763),(-4.284,1.41,2.211),(7.912,.826,2.814)]:
        bench=1 if x else 0
        y=.442 if bench else .78
        for sx in [-1,1]:
            rx=x+sx*(width*.5-.166)
            for sz in [-1,1]:
                rz=z+sz*.20
                p.box(rx,y*.5,rz,.057,y,.055,rail,METAL)
                p.box(rx,.036,rz,.07,.067,.067,ink)
            p.box(rx,y*.4,z,.037,.037,.461,rail,METAL)
        p.box(x,y*.4,z,width-.358,.039,.037,rail,METAL)
        for j in range(4):
            p.slab(x,y-.021,z+(j-1.5)*.142,width,.042,.136,ch(['b78b5a','946c47','ad7f51']),WOOD,.008,.003,steps=2)
        for j in range(29):
            p.slab(x+u(-width*.448,width*.448),y+.0003,z+u(-.269,.268),u(.012,.19),.0007,u(.001,.004),ch(['d4ae7a','805839','b47f57']),WOOD,.002,0,u(-.047,.051),1)
    for x,z in [(-4.944,1.43),(.592,.332),(8.262,.83)]:
        h=.781 if x==.592 else .443
        p.rod((x,h,z),(x,h+.171,z),.035,'879594',METAL,12)
        p.rod((x,h+.06,z),(x,h+.137,z),.036,'bb4436',PAPER,12)
        p.rod((x,h+.17,z),(x,h+.206,z),.034,'a99f7e',METAL,12,.016)
        p.rod((x,h+.205,z),(x,h+.229,z),.014,'a2392e',PAINT,10)
    for j in range(5):
        p.start((-.218+u(-.062,.1),rise+.787+j*.011,.418+u(-.065,.064)),u(-.47,.324))
        p.slab(0,0,0,.223,.011,.309,'dbcea9' if j<4 else 'f0e7cc',PAPER,.002,.001)
        for line in range(6):p.box(0,.0061,.024*line-.038,.192,.0008,.0015,'838877',PAPER)
        for dx in [-.096,-.068,.019,.095]:p.box(dx,.0062,.022,.0013,.0008,.12,'818372',PAPER)
        p.box(0,.0063,-.093,.077,.0008,.006,'a75942',PAPER)
    p.start((0,rise,0))
    # Upright battered speaker horns.
    for x in [-7.07,9.446]:
        p.rod((x,.15,-.236),(x,4.68,-.236),.051,'575443',METAL)
        for side in [-1,1]:
            a=V((x,4.158,-.231))
            v=V((side*.48,.02,-.31))
            p.rod(a,a+v*.32,.105,ink)
            p.rod(a+v*.32,a+v,.08,'aea692',METAL,14,.288)
            p.rod(a+v,a+v*1.007,.279,'3a453f',METAL,14)
            p.rod(a+v,a+v*1.151,.057,'aaa791',METAL)
    p.finish()
    # A hand strung pair. The missing shuttlecock is caught in a branch.
    r=Part('GymKit')
    for x,z,a,c in [(-4.68,1.382,-.215,'ab4231'),(-4.278,1.39,.263,'27525b')]:
        r.start((x,rise+.456+(.02 if a>0 else 0),z),a)
        def point(t):return (.145*cos(t),0,.103*sin(t))
        r.pipe([point(j*tau/28) for j in range(28)],.006,c,PAINT,6,True)
        for j in range(-8,9):
            y=.103*j/9.
            b=.145*(1.-(j/9.)**2)**.5
            r.rod((-b,0,y),(b,0,y),.00073,'cfcab5',PAPER,3)
        for j in range(-10,11):
            b=.103*(1.-(j/11.)**2)**.5
            r.rod((.145*j/11.,0,-b),(.145*j/11.,0,b),.00079,'e0cf9b',PAPER,3)
        r.rod((.141,0,0),(.426,0,0),.0046,'cbbfa2')
        r.rod((.375,0,0),(.547,0,0),.013,ink,FABRIC,10,.017)
        for j in range(11):
            r.rod((.38+.015*j,0,0),(.383+.015*j,0,0),.0136+.00034*j,c,FABRIC)
    r.finish()
    a=Part('OldNumber')
    a.start((7.16,5.058,.871),-.183)
    a.slab(0,0,0,.273,.028,.205,'e6c591',PAPER,.011,.005)
    a.slab(.013,.018,.013,.231,.012,.188,'b76839',PAPER,.007,.004)
    a.rod((-.11,.028,-.065),(-.067,.028,-.061),.0015,'585440')
    a.finish()

def field():
    p=Part('LaneLines')
    p.box(0,-.292,-45,360,.446,370,'827f62',ROAD)
    p.box(0,-.12,-32,146,.22,91,'a9a48d',ROAD)
    # Local curves join the straights tangentially on both sides.
    p.start((0,0,-36))
    def bend(r0,r1,y,color,tag):
        for side in [-1,1]:
            pts=[]
            for j in range(69):
                t=side*j*pi/68.
                for r in [r0,r1]:pts.append((side*22.5+sin(t)*r,y,cos(t)*r))
            p.add(pts,[(i,i+1,i+3,i+2) if side>0 else (i+2,i+3,i+1,i) for i in range(0,136,2)],color,tag)
            p.box(0,y-.002,side*(r1+r0)*.5,45,.004,r1-r0,color,tag)
    bend(.001,26.493,-.001,'804730',ROAD)
    for j in range(6):
        r=19.83+1.067*j
        bend(r,r+1.069,.002+j*.00027,ch(['b76247','b15a3f','b1553d','b86249']),ROAD)
    for j in range(7):
        r=19.83+1.067*j
        bend(r-.028,r+.028,.006,'eadabd',PAINT)
    bend(19.436,19.786,.012,'d4be9a',WALL)
    bend(19.186,19.442,.005,'454c42',ROAD)
    bend(.001,19.191,.008,'577349',ROAD)
    for j in range(22):
        x=-36.75+3.5*j
        half=18.3 if abs(x)<23. else ((18.6**2-(abs(x)-20.75)**2)**.5-.72)
        p.box(x,.011,0,3.5,.005,2*half,'507344' if j%2 else '5f743f',ROAD)
    for side in [-1,1]:
        p.box(0,.019,17.8*side,60.86,.004,.079,chalk)
        p.box(30.39*side,.019,0,.084,.004,35.62,chalk)
        p.box(22.34*side,.019,0,.084,.004,21.4,chalk)
        p.box(26.354,.019,side*10.671,8.12,.004,.081,chalk)
        p.box(-26.354,.019,side*10.671,8.12,.004,.081,chalk)
        p.rod((24.536*side,.019,0),(24.536*side,.024,0),.137,chalk)
        p.box(27.58*side,.019,0,.076,.004,10.54,chalk)
        for end in [-1,1]:
            p.box(28.97*side,.019,5.232*end,2.84,.004,.077,chalk)
        for s in [-1,1]:
            x=30.48*side
            z=s*2.821
            p.pipe([(x,0,z),(x,2.23,z),(x+1.136*side,.1,z),(x,.1,z)],.067,'f1e3c2')
        p.rod((x,2.24,-2.88),(x,2.24,2.88),.066,'f4e6c6')
        for j in range(21):
            z=-2.7+j*.271
            p.rod((x,2.231,z),(x+side*1.13,.12,z),.011,'ddd1ad',FABRIC,3)
    p.box(0,.019,0,.074,.004,35.62,chalk)
    arc(p,0,.02,0,5.93,.081,chalk)
    p.rod((0,.02,0),(0,.024,0),.191,chalk)
    for x in [-17.2,20.1]:
        p.box(x,.01,23.05,.068,.004,6.38,'e8dcbc')
    for j in range(6):
        for x in range(-16,21,2):
            p.box(x,.011,20.36+1.066*j,.061,.003,.243,'dec89f')
        for side in [-1.,1.]:
            a=(j*.104+1.11)*side
            r=20.36+1.066*j
            p.box(22.5*side+sin(a)*r,.01,cos(a)*r,.09,.006,1.,'e6cb93',PAINT,a)
    # Flag base with brass cleats and floodlights.
    p.start()
    p.slab(-15.17,.244,-5.53,4.9,.469,2.471,'a76d54',WALL,.021,.017)
    for i in range(3):
        x=-15.172+(i-1)*1.339
        high=13.259 if i==1 else 11.79
        p.rod((x,.356,-5.53),(x,high,-5.53),.087,'aca995',METAL,10,.037)
        p.rod((x,high,-5.53),(x,high+.123,-5.53),.093,'bf8c40',METAL,10,.046)
        p.rod((x+.073,.39,-5.516),(x+.088,high,-5.516),.006,'8b855c',FABRIC,4)
    p.finish()
    p=Part('SideStand')
    for s in [-1,1]:
        for j in range(7):
            x=s*23.441
            p.box(x,.324+j*.347,-6.257+j*.974,25.49,.648+j*.694,.976,'a99c83',WALL)
            p.box(x,.662+j*.694,-6.257+j*.974,25.53,.051,.981,'d9d0b5',WALL)
            for i in range(27):
                if 11<=i<=13 or u(0,1)<.019:continue
                xx=x+.897*(i-13)
                c=ch(['977660','974f39','ac5435']) if s==1 else ch(['64796a','516f67','68887e'])
                p.slab(xx,.762+.694*j,-6.224+.974*j,.688,.131,.419,c,r=.044,b=.026,steps=1)
                p.box(xx,.914+.694*j,-6.013+.974*j,.675,.323,.054,c,PAINT,(-.159,0,0))
        p.box(x,2.397,2.856,25.44,4.805,4.897,stone,WALL)
    p.finish()
    p=Part('FieldLight')
    p.rod((0,0,0),(0,15,0),.189,'77776b',METAL,8,.095)
    p.box(0,15,0,3.738,1.982,.177,ink)
    for j in range(2):
        for i in range(4):
            p.box((i-1.5)*.892,15+j*.866-.436,.176,.797,.69,.156,'d5d6bc')
    p.finish()
    p=Part('GoalFence')
    p.box(0,1.,0,.095,2.057,.095,rail)
    for y in [.12,1.981]:p.box(1.8,y,0,3.6,.038,.05,post)
    for j in range(12):
        x=.15+j*.296
        p.box(x,1.01,0,.024,1.886,.018,paint)
    p.finish()
    p=Part('PoleBanner')
    p.rod((0,0,0),(0,6.607,0),.033,'686c59')
    p.rod((-.23,6.498,0),(1.584,6.498,0),.016,'a9b199')
    pts=[]
    for j in range(9):
        for i in range(6):
            pts.append((.042+i*.287+sin(j*.79)*.056,6.43-j*.464,-.13*cos(i*1.22+j*.96)))
    p.add(pts,[(m,m+6,m+7,m+1) for j in range(8) for i in range(5) for m in [6*j+i]],'ae412a',FOLIAGE)
    p.finish()
    p=Part('SignalRed')
    pts=[]
    for i in range(16):
        for j in range(5):
            pts.append((i*.207,1.861-j*.457-i*.026,.216*sin(.672*i+j*.471)))
    p.add(pts,[(m,m+1,m+6,m+5) for i in range(15) for j in range(4) for m in [5*i+j]],'ba3726',FOLIAGE)
    p.finish((-15.09,11.27,-5.53))

def far_end():
    p=Part('NorthSchool')
    p.box(0,8.827,0,43.516,17.654,11.,'cdbb96',WALL)
    p.box(0,.527,5.644,44.,1.054,.478,'a19373',WALL)
    for y in range(5):
        h=3.489*y
        p.box(0,.592+h,6.543,43.442,1.176,.12,'a98865',WALL)
        p.box(0,1.193+h,6.543,43.728,.128,.225,'c6bfa3',WALL)
        p.box(0,3.337+h,6.166,44.025,.148,1.596,'e2cfac',WALL)
        for j in range(12):
            x=(j-5.5)*3.534
            p.box(x,1.89+h,5.54,3.019,2.134,.13,'414e50')
            p.box(x,2.233+h,5.631,3.021,.077,.057,'7d958d')
            for s in range(3):
                p.box(x+.752*(s-1),1.967+h,5.645,.062,2.093,.065,'8d9990')
            if u(0,1)>.824:p.box(x,1.84+h,5.697,1.01,1.482,.065,'91876a')
            p.box(x+1.75,1.733+h,6.491,.279,3.43,.34,'d9c5a1',WALL)
    for x in [-16.74,13.468]:
        p.box(x,9.442,6.412,5.098,18.884,3.442,'a77654',WALL)
        p.box(x,10.067,8.197,3.28,14.71,.23,'546362')
        for j in range(14):p.box(x,3.333+j*1.037,8.34,3.304,.064,.121,'998d6d')
        p.box(x,18.83,6.341,5.612,.211,4.237,'f2deab',WALL)
    p.box(0,17.678,0.,44.24,.294,13.812,'ddc29f',WALL)
    p.finish()
    p=Part('WestHomes')
    p.box(0,8.731,0,22.44,17.462,9.434,'c5b396',WALL)
    p.box(0,17.467,0,22.847,.492,10.32,'8a6350',WALL)
    for side in [-1,1]:
        for j in range(6):
            y=j*2.849+.475
            p.box(0,y-.264,4.824*side,22.45,.307,.328,'957960',WALL)
            for k in range(8):
                x=(k-3.5)*2.698
                c=ch(['405150','686854','465458','9e9570'])
                p.box(x,y+1.033,side*4.799,1.68,1.56,.172,c)
                p.box(x-.315,y+1.033,side*4.902,.086,1.571,.093,'c7b996')
                if k in [1,2,5,6]:
                    p.box(x,y+.312,side*5.011,2.717,.821,.847,'9d785f',WALL)
                    if side>0 and k in [2,6]:
                        p.box(x,y+1.031,side*5.454,.992,.571,.024,ch(['577679','a35d44','cbc393','664b54']),FABRIC)
    for x in [-10.966,10.966]:
        p.box(x,8.604,0,1.127,17.208,9.721,'9b6650',WALL)
    for i in range(3):
        x=7.231*(i-1)
        p.box(x,18.017,2.173,2.36,.156,2.078,'465659',METAL,(-.516,0,0))
        p.rod((x-1.19,18.64,3.022),(x+1.19,18.64,3.022),.217,'bba77f')
        p.box(x,18.668,-2.032,1.22,2.314,1.344,'94725d',WALL)
    p.finish()
    p=Part('HighHomes')
    p.box(0,15.849,0,19.28,31.698,11.237,'a09073',WALL)
    for i in range(11):
        for j in range(6):
            x=(j-2.5)*3.012
            p.box(x,1.662+i*2.841,5.739,2.011,1.512,.445,ch(['585b4c','465452','626052']))
        p.box(0,.468+i*2.841,5.892,19.88,.411,.333,'d0c09a',WALL)
    # Roof clutter, recessed stairs and glazed loggias. Some in use, some closed up.
    for side in [-1,1]:
        x=9.64*side
        p.box(x,16.314,-2.793,.39,32.627,3.24,'956950',WALL)
        p.box(x,15.708,3.817,.157,31.416,1.39,'b58a69',WALL)
        for i in range(11):
            p.box(x,1.589+i*2.839,.762,.227,1.183,1.637,'445050')
        p.box(side*6.219,32.103,.23,2.518,1.21,1.574,'ae947c',WALL)
    for x in [-6.044,5.968]:
        for j in range(11):
            y=1.661+j*2.84
            p.box(x,y-.471,6.178,5.794,.636,.724,'b59d7a',WALL)
            p.box(x,y-.81,6.231,5.882,.085,.859,'ead4a5',WALL)
            p.box(x+2.743,y-.128,6.041,.198,2.41,.609,'bfaa89',WALL)
            p.box(x-2.669,y-.032,6.041,.198,2.567,.609,'b09c78',WALL)
            p.box(x,y+.571,6.017,.062,1.319,.138,'cbc7ad',METAL)
            if u(0,1)<.31:
                p.box(x+u(-1.,1.),y+.441,6.357,1.776,1.089,.029,ch(['5f7874','b99c73','874a4a','57728c']),FABRIC)
    p.box(.0,32.753,-2.09,5.18,2.381,6.35,'a78667',WALL)
    p.box(.0,34.071,-2.083,5.46,.266,6.624,'ded0ad',WALL)
    for j in range(6):
        p.rod((-8.64+j*2.91,31.67,-3.),(-8.64+j*2.91,32.799,-3.),.292,'bcaa8c')
    p.finish()
    p=Part('LaneHouses')
    # Old yards with pitched roof ridges and fruit trees below the railway.
    for s in [-1,1]:
        x=6.03*s
        p.box(x,.155,0,11.93,.254,15.31,'a49b82',ROAD)
        p.box(x,1.527,-3.861,10.947,3.115,6.245,ch(['95624d','ae7750','b0856d']),WALL)
        for side in [-1,1]:
            p.box(x,3.657,-3.861+1.738*side,11.163,.193,3.994,'5c5c5a' if s==1 else '835a48',WALL,(.339*side,0,0))
            p.box(x,3.24,-3.861+2.929*side,11.414,.081,1.104,'434d4d',WALL,(.286*side,0,0))
            p.box(x+5.674*side,1.114,2.177,.224,2.228,10.864,'ab7d55',WALL)
            p.box(x+2.84*side,1.003,7.42,5.53,2.006,.194,'897059',WALL)
            for j in range(12):
                p.box(x+1.068*j-5.783,3.751,-3.861+1.721*side,.05,.054,3.884,'726d64',WALL,(.339*side,0,0))
        p.box(x,4.338,-3.86,11.513,.162,.211,'514c46')
        p.box(x,.943,-.681,1.475,1.886,.201,'443c34',WOOD)
        p.box(x-3.77,3.656,-2.428,.484,2.28,.566,'875038',WALL)
        for dx in [-3.,3.]:
            p.box(x+dx,1.674,-.696,2.56,1.326,.322,'56635f')
            p.box(x+dx,1.661,-.53,.089,1.377,.141,'bebf9d')
        p.box(x+3.906,1.433,4.61,2.842,3.141,5.579,'a38465',WALL)
        p.box(x+3.91,3.126,4.57,3.11,.166,5.761,'476877',METAL,(.0,0,.112))
        p.box(x-.24,2.437,7.,2.734,.266,1.117,'665c4b')
        p.box(x-.24,1.157,7.,2.041,2.314,.231,'953831',WOOD)
        p.box(x+1.264,1.913,1.826,2.61,.044,.801,'996a56')
    p.finish()
    p=Part('WestCourts')
    p.box(0,.012,-130.1,17.73,.101,44.,'696f6e',ROAD)
    p.box(0,.019,-141.61,292,.101,9.437,'70716b',ROAD)
    p.box(-39,.079,-110.567,262,.13,3.911,'777871',ROAD)
    p.box(.0,.12,-139.677,270,.016,.117,'e7ca72')
    for i in range(24):
        p.box((i-12)*5.58,.122,-143.34,2.803,.026,.159,'d9d6af')
    for x in [-6.72,6.72]:
        p.box(x, .175,-122.,.111,.037,28.,'e9e1ae')
        for i in range(6):
            p.box(x*.5+(i-3)*1.063,.146,-135.1,.572,.048,2.126,'d4ccae')
    for i in range(19):
        x=(i%10)*15.86-74.+u(-1.643,1.64)
        z=ch([-143.6,-139.81]) if i<10 else -110.565
        p.box(x,.76,z,3.866,1.223,1.677,ch(['537073','9d4c40','ac9983','d6d7c6','574f4e']),METAL)
        p.box(x+.281,1.553,z,2.38,.664,1.561,'504d41')
        for dx in [-1.18,1.24]:
            p.rod((x+dx,.443,z-.91),(x+dx,.443,z+.91),.349,'373735',ROAD)
    for x in range(-62,65,14):
        p.rod((x,.084,-135.71),(x,7.915,-135.71),.101,'635e55')
        p.box(x,7.539,-135.71,2.828,.179,.212,'56554c')
        for dz in [0.,1.8]:
            p.pipe([(x+1.75*j,7.714-.672*sin(j*pi/8),-135.71+dz) for j in range(9)],.033,'424235',METAL,4)
    p.finish()
    # The ballasted rail bank and its wire spans.
    p=Part('NorthWall')
    p.box(0,1.17,-82.12,214,2.47,.386,'915841',WALL)
    p.box(0,2.395,-82.12,214,.191,.67,'a39a82',WALL)
    p.box(0,1.34,-103.8,374,2.79,10.873,'676250',ROAD)
    p.box(0,2.746,-103.8,374,.16,10.943,'a8a28b',ROAD)
    p.box(0,-.044,-91.,372,.076,16.46,'8a8875',ROAD)
    p.box(0,.011,-89.,372,.018,13.45,'646865',ROAD)
    for j in range(35):p.box(j*5.11-93,.025,-89.,2.61,.011,.142,'d8c48e')
    for j in range(49):
        p.box(j*4.42-105,1.348,-82.019,.464,2.768,.737,'b18663',WALL)
    for s in [-1.,1.]:
        p.box(0,2.89,-103.8+1.01*s,374,.142,.118,'6b6053',METAL)
    for i in range(12):
        x=-110.5+21.*i
        p.rod((x,1,-100.81),(x,11.846,-100.811),.197,'76725f')
        p.box(x,10.542,-102.619,.098,.139,4.472,'595649')
        p.rod((x,9.039,-100.802),(x,10.468,-104.629),.084,'717569')
        for y,z in [(10.661,-103.47),(10.931,-101.07)]:
            pts=[(x+21.*s/8,y-.289*sin(pi*s/8),z) for s in range(9)]
            p.pipe(pts,.032,'443e33',METAL,4)
    p.finish()
    p=Part('LocalCoach')
    p.slab(0,2.194,0,22.775,3.581,3.21,'33534d',METAL,.336,.154)
    p.box(0,1.84,1.62,22.671,.185,.043,'ddad48')
    p.box(0,3.49,1.62,22.671,.065,.043,'d0ad57')
    p.slab(0,4.013,0,22.86,.37,3.243,'8c887b',METAL,.336,.157)
    p.box(0,.698,0,23.55,.283,2.786,'333735')
    for i in range(12):
        x=(i-5.5)*1.553
        p.box(x,2.7,1.64,1.233,1.192,.056,'98876a',METAL)
        p.box(x,2.7,1.671,1.148,1.093,.019,ch(['514f43','a58f5d','736a55','465559','9c926f']))
        p.box(x,2.76,1.692,1.186,.054,.016,'6a736b')
    for s in [-1,1]:
        p.box(11.482*s,2.312,0,.555,2.911,2.476,'303333')
        p.box(s*10.34,2.382,1.63,1.023,3.175,.135,'3e5140',METAL)
        p.box(s*10.34,2.811,1.714,.733,.873,.056,'7c8a72')
        p.box(s*8.,.51,0,3.895,.38,2.412,'2d302e')
        for dx in [-1.1,1.1]:p.rod((s*8.+dx,.443,-1.063),(s*8.+dx,.443,1.063),.452,'343536')
    p.finish()
    p=Part('WaterWorks')
    for y,h,r0,r1,tone in [(0,14.2,2.06,1.51,'996149'),(14.18,1.78,1.48,3.94,'ad9879'),(15.928,3.375,3.895,3.956,'cbb996'),(19.3,.288,4.,4.,'764e3b'),(19.563,1.02,4.17,2.058,'988771')]:
        p.rod((0,y,0),(0,y+h,0),r0,tone,WALL,24,r1)
    for j in range(20):
        p.box(0,.556+j*.743,1.994-.0272*j,.627,.051,.19,'655543')
    p.finish((-38.,0,-75.682))
    p=Part('SpineOfHills')
    for j in range(3):
        pts=[]
        r=184+32*j
        for i in range(101):
            a=tau*i/100
            h=21+5.84*j+u(-4.46,4.71)+8.281*sin(8*a+j*2)+5.559*cos(15*a-j)
            x=r*sin(a);z=r*cos(a)-44
            pts.extend([(x,-4,z),(x,h,z)])
        p.add(pts,[(i,i+1,i+3,i+2) for i in range(0,200,2)],['4f5952','6a7464','768078'][j],WALL)
    p.finish()

def crossing():
    """Two spans leave both the north road and the local line open beneath.
    Draw the horizon along the tracks as well as across them. The camera on
    the white paper can turn round almost 180 degrees above the northern wall.
    """
    p=Part('Overpass')
    for x in (-92.5,95.):
        # A through street across the junction. Older stained, stepped supports.
        p.box(x,13.79,-90.,12.86,1.416,219.,'8a8878',WALL)
        p.box(x,14.515,-90.,13.296,.21,219.,'555d5b',ROAD)
        p.box(x,14.65,-90.,.133,.037,219.,'dac18b')
        for s in (-1,1):
            p.box(x+s*6.43,15.074,-90.,.388,.906,219.,'b3a383',WALL)
            p.box(x+s*6.44,15.697,-90.,.168,.146,219.,'525855')
            for j in range(38):
                z=15.-j*5.71
                p.box(x+s*3.04,14.654,z,.144,.042,3.06,'d4d2b6')
                p.box(x+s*6.44,15.527,z,.127,.347,.165,'515551')
            for j in range(9):
                z=8.-j*23.744
                xx=x+s*6.35
                p.rod((xx,15.324,z),(xx,20.376,z),.104,'454c48')
                p.box(xx-.88*s,20.379,z,1.98,.128,.171,'6e7065')
                p.slab(xx-1.923*s,20.391,z,.875,.214,.419,'b6ad82',r=.03,b=.028,steps=1)
        for z in [-179.,-152.,-132.,-116.,-97.,-78.,-57.,-34.,-12.,9.]:
            p.box(x,12.671,z,11.336,.938,2.098,'8a8170',WALL)
            for s in (-1,1):
                p.box(x+s*3.969,6.156,z,1.574,12.412,1.951,'797a69',WALL)
                p.box(x+s*3.969,11.574,z,1.983,1.433,2.054,'8c8876',WALL)
        for z in [-65.,-76.,-127.,-168.]:
            xx=x+ch([-4.3,-1.43,1.47,4.4])
            p.box(xx,15.253,z,1.691,1.199,4.161,ch(['763a31','435a5a','927954','d0c695']),METAL)
            p.box(xx,15.85,z,1.522,.616,2.471,'464d50')
    p.finish()
    # For the reverse angle, a distant grain yard and saw-tooth workshop roofs.
    p=Part('NorthGranary')
    for s in (-1,1):
        x=123.8*s
        for j in range(5):
            z=-70.11-4.964*j
            p.rod((x,0,z),(x,13.415,z),2.263,'a29379',WALL,11)
            p.rod((x,13.41,z),(x,14.846,z),2.286,'74614e',WALL,11,1.37)
        p.box(x,14.639,-80.,1.577,1.051,24.301,'91745d',WALL)
        p.box(x+3.493*s,10.615,-81.,5.68,21.23,7.161,'a6835b',WALL)
        p.box(x+3.66*s,21.274,-81.,6.14,.619,7.844,'a59477',WALL)
        p.rod((x,0,-136.),(x,31.,-136.),2.263,'96563e',WALL,11,1.111)
        for j in range(3):
            p.rod((x,30.-3.1*j,-136.),(x,29.-3.1*j,-136.),1.19+j*.128,'d6c6a4',WALL,11)
        p.box(x,3.834,-120.83,31.84,7.671,15.598,'976a52',WALL)
        for j in range(4):
            xx=x+(j-1.5)*7.913
            p.box(xx,8.55,-120.86,8.493,.538,16.129,'5d7171',METAL,(.0,.0,-.27*s))
            p.box(xx-3.189*s,8.374,-120.86,.275,2.216,15.831,'827e6c')
            for i in range(3):p.box(xx+2.016*(i-1),4.46,-112.938,1.87,2.822,.326,'475759')
    p.finish()
    # Road markings, waiting cars and a small bus on its way back to school.
    p=Part('AfterSchoolBus')
    for idx,(x,z) in enumerate([(-61.,-87.672),(-53.,-87.672),(-9.,-90.59),(22.,-90.683),(64.,-87.676)]):
        color=ch(['736b59','49575b','cfc4aa','844234'])
        wide=idx==1
        length=8.162 if wide else 3.966
        p.slab(x,1.643 if wide else .746,z,length,2.816 if wide else 1.104,2.211 if wide else 1.73,'5f8e83' if wide else color,METAL,.176,.109)
        if wide:
            p.box(x,3.039,z,7.998,.143,2.11,'beb79a',WALL)
            for s in (-1,1):
                p.box(x,1.39,z+s*1.111,8.001,.224,.083,'c6b372')
                for j in range(7):p.box(x+(j-3)*1.124,2.201,z+s*1.117,1.019,1.024,.037,'3d4c4d')
                p.box(x+s*4.083,2.167,z,.068,1.151,1.996,'555d58')
                p.box(x+s*4.092,2.736,z,.072,.288,.938,'d6c995')
                p.box(x+s*4.147,2.745,z,.044,.157,.091,'933f27')
        else:
            p.slab(x+.111,1.357,z,2.26,.637,1.568,'415457',METAL,.145,.127)
            p.box(x+.069,1.682,z,1.766,.062,1.462,color,METAL)
        for s in [-1,1]:
            p.rod((x+s*length*.325,.418,z-1.111),(x+s*length*.325,.418,z+1.111),.443 if wide else .356,'262f2e',ROAD)
    # Heat runs on an old brick wall, seen behind the water tower.
    for j in range(84):
        x=-122.+j*2.947
        p.box(x,.094,-96.372,2.947,.184,.421,'574f3f' if j%2 else 'b09162',WALL)
        if j%3==2:p.box(x,1.031,-97.585,.231,2.062,.256,'8a7d65',WALL)
    p.box(0,2.119,-97.585,244.,.366,.468,'806551',WALL)
    p.box(0,1.68,-97.585,244.,.134,.236,'6d5847',WALL)
    p.finish()

def shade():
    for i in range(2):
        p=Part('Lombardy' if i==0 else 'Ash')
        tree=12.731 if i==0 else 8.82
        p.pipe([(0.,0.,0.),(-.019,1.313,.089),(.064,3.43,.024),(.219,6.28,.42),(.421,tree,.031)],[.224,.189,.139,.081,.016],'5c533b',WOOD,7)
        p.rod((0,0,0),(-.02,1.287,.09),.228,'d1ccad',WALL,7,.195)
        layers=22 if i==0 else 28
        for j in range(layers):
            h=2.344+j*(tree*.73/layers)+u(-.24,.116)
            t=h/tree
            angle=j*2.39
            fwd=V((sin(angle),0,cos(angle)))
            a=V((t*.281,h,.095+t*.106))
            r=(1.57 if i==0 else 2.75)*(.993 if j<layers-6 else .627)*u(.662,1.291)
            b=a+fwd*r*.54+V((0,.793,0))
            d=a+fwd*r+V((0,1.86 if i==0 else 1.393,0))
            p.pipe([a,b,d],[.065,.032,.007],'5e523f',WOOD,4)
            for n in range(7 if not i else 10):
                at=b.lerp(d,u(-.25,1.12))+V((u(-.397,.369),u(-.45,.721),u(-.309,.407)))
                e=u(.457,.717) if not i else u(.54,.818)
                m=u(0,tau)
                along=V((cos(m),u(-.61,.61),sin(m)))*e
                up=V((u(-.286,.246),u(.425,1.582),u(-.264,.247)))*e
                hue=ch(['58693c','54613c','425c33','758048','626c44','83884c','495838'])
                p.add([at-along,at+up,at+along,at-up,at+fwd*.338],[(k,4,(k+1)%4) for k in range(4)],hue,FOLIAGE)
        p.finish()
    # The one branch a player can actually reach needs individual leaves.
    near=Part('StandAsh')
    near.start((-6.65,0,-2.45))
    stem_line=[V(p) for p in [(0,0,0),(.113,2.284,.15),(.283,4.17,.018),(.382,6.827,.64),(.919,8.348,.926),(.429,10.261,.464)]]
    near.pipe(stem_line,[.242,.221,.168,.131,.074,.012],'594f42',WOOD,9)
    up=V((0,1,0))
    for j in range(31):
        y=.191*j+3.713
        hi=next(k for k in range(1,len(stem_line)) if stem_line[k].y>=y)
        v1,v2=stem_line[hi-1:hi+1]
        a=v1.lerp(v2,(y-v1.y)/(v2.y-v1.y))
        b=j*2.383
        direct=V((cos(b),0,sin(b)))
        across=V((sin(b),0,-cos(b)))
        reach=u(1.58,3.381)*(.817 if j>22 else 1.)
        mid=a+direct*reach*.48+up*u(.301,.602)
        end=a+direct*reach+up*u(.205,1.25)
        if end.z>1.85 and end.x>-.78:end.z=1.61
        near.pipe([a,mid,end],[.053,.029,.006],'5f5745',WOOD,5)
        for r in range(7):
            s=-1 if r%2 else 1
            base=mid.lerp(end,r*.158)
            crown=base+across*(s*u(.321,.651))+direct*u(.314,.658)+up*u(-.302,.598)
            near.pipe([base,crown],[.011,.002],'67583c',WOOD,3)
            for k in range(26):
                c=base.lerp(crown,u(.24,1.11))
                c+=V((u(-.231,.238),u(-.212,.181),u(-.157,.213)))
                if c.z>1.79 and c.x>-.384:continue
                if (c-V((1.404,7.142,1.33))).length<.547:continue
                ang=u(0,tau)
                scale=u(.63,1.254)
                stem=V((cos(ang),u(-1.16,.965),sin(ang)))*.129*scale
                vein=V((-sin(ang),u(-.75,.761),cos(ang)))*.052*scale
                root=c+stem*.37+up*.026
                near.add([c,root+vein,c+stem,root-vein],[(0,1,2),(0,2,3)],ch(['778949','425f34','809654','948d43','9a9f4f','536c32','67824e','536737']),FOLIAGE)
    near.finish()
    p=Part('SideBranch')
    b=V((-5.406,7.173,-1.253))
    p.pipe([b,(-5.146,7.176,-.896),(-4.831,7.146,-.849)],[.018,.01,.004],'6a5938',WOOD,5)
    p.pipe([(-6.64,2.91,-2.491),(-6.368,6.609,-1.821),b,(-5.009,7.69,-.798)], [.136,.089,.045,.008],'585844',WOOD)
    for j in range(19):
        d=b+V((u(.262,.909),u(-.542,.963),u(.14,.599)))
        p.rod(b,d,.012,'644a36',WOOD,4,.003)
        for k in range(7):
            pt=b.lerp(d,u(.571,1.11))
            e=V((u(.069,.141),u(-.127,.141),u(-.128,.126)))
            s=e.orthogonal().normalized()*.056
            p.add([pt,pt+e*.5-s,pt+e,pt+e*.5+s],[(0,1,2,3)],ch(['91a251','879643','687438','849049']),FOLIAGE)
    p.finish()
    p=Part('YellowShuttle')
    p.start((0.,0.,0.),(-.801,.63,.761))
    p.transform=p.transform@Matrix.Scale(1.285,4)
    p.rod((0,-.009,0),(0,.024,0),.0129,'f8ddaa',PAPER,12,.016)
    p.rod((0,.009,0),(0,.017,0),.016,'bc3c2a',PAPER,12)
    for j in range(16):
        a=j*tau/16
        r=V((cos(a),0,sin(a)))
        s=V((-sin(a),0,cos(a)))
        y=V((0,1,0))
        base=y*.021+r*.011
        tip=y*u(.074,.087)+r*.036
        p.rod(base,tip,.001,'ded19a',PAPER,3)
        p.add([base.lerp(tip,.51),tip-s*.007,tip+y*.007,tip+s*.008],[(0,1,2,3)],'fff884',PAPER)
    p.finish((-5.151,7.155,-.882))

def glider():
    # All creases run to the dart's tip. The two wings have separate faces
    # so the registration lines and pencil strokes stay on the rigid panels.
    for name,tint,tip in [('FirstChoice','f6e9c6','be5137'),('Songbird','ffca41','296669')]:
        p=Part(name)
        for s in [-1,1]:
            def vertex(w,l,y=.0001):
                return ((.00053+.113*w)*s,y+.013*w,-.17+.303*l)
            a=vertex(0,0)
            b=vertex(1,1)
            c=vertex(0,1)
            for sign_y in [-1,1]:
                d=sign_y*.00076
                p.add([vertex(0,0,d),vertex(1,1,d),vertex(0,1,d)],[(0,1,2) if s*sign_y==-1 else (0,2,1)],tint,PAPER)
            p.add([a,c,(.00051*s,-.042,.106),(.00051*s,-.01,-.128)],[(0,1,2,3)],'ac9669',PAPER)
            p.add([vertex(0,.026,.0013),vertex(.065,.883,.0013),vertex(.22,.809,.0013)],[(0,1,2)],'e2cb99',PAPER)
            for j in range(7):
                t=.532+j*.069
                q=[vertex(dx*(t+h),t+h,.0018) for dx,h in [(.12,0),(.89,0),(.89,.006),(.12,.006)]]
                p.add(q,[(0,1,2,3)],'77908a' if j else tip,PAPER)
            p.add([vertex(w,l,.002) for w,l in [(.712,.717),(.857,.86),(.852,.968),(.734,.933)]],[(0,1,2,3)],tip,PAPER)
            for j in range(8):
                r=u(.015,.063)
                t=.35+j*.078
                p.add([vertex(w,l,.002) for w,l in [(.056,t),(.056+r,t+.003),(.057+r,t+.021),(.055,t+.012)]],[(0,1,2,3)],'4a5050',PAPER)
        p.finish()
    p=Part('UnclaimedSeat')
    for s in [-1.,1.]:
        for a in [-1.,1.]:
            p.box(.247*s,.356,.162*a,.039,.714,.037,ink,METAL)
        p.box(.241*s,.522,0,.056,.033,.415,ink,METAL)
        p.box(.19*s,.398,.509,.032,.766,.036,ink,METAL)
        p.box(.19*s,.22,.257,.029,.452,.033,ink,METAL)
    p.box(0,.378,.54,.464,.042,.379,'8b6747',WOOD)
    p.box(0,.756,.699,.481,.16,.036,'877056',WOOD)
    p.box(0,.724,0,.613,.053,.448,'a9895b',WOOD)
    p.box(0,.647,-.188,.574,.114,.024,'8f734f',WOOD)
    p.box(.024,.753,.013,.206,.007,.306,'f8eac3',PAPER,.079)
    p.finish()
landing()
field()
far_end()
shade()
crossing()
glider()
output('Bleachers06',(2.088,6.132,3.193),(-2.451,5.317,-1.845))
