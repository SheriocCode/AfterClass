"""Senior building after evening study. The glass corridor is 23 m long.
All real geometry in metres. Z=-11.5 is the exam-supply table, +11.5 is the
lift lobby card reader. No baked lettering or borrowed architectural models.
"""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from night_props import packets, reader, extras
clear()
r=Random(52722)
u=r.uniform
pick=r.choice
wall='d7d1b9'; blue='36736e'; edge='bcc1ae'; black='28323a'; rust='96452f'
rail='59656b'; white='f4efd0'; ochre='cc9958'; brick='a5725b'; navy='313e4a'
def floor():
    q=Part("Stone")
    q.box(0,-.13,0,4.18,.226,23.21,'69635c',ROAD)
    for i in range(5):
        for j in range(29):
            q.box((i-2)*.8,-.022,(j-14)*.7991,.794,.044,.7931,pick(['968d7d','9c9380','968e80','948777','968a77']),ROAD)
    for s in [-1,1]:
        q.box(s*1.774,.001,0,.13,.003,23.165,'5c6261',ROAD)
        q.box(s*1.674,.001,0,.02,.003,23.165,'725443',ROAD)
    for j in range(-6,7):
        q.box(-1.288,.002,j*1.83,.042,.003,.351,'cfbb81')
    q.finish()
def hull():
    q=Part("Walkway")
    panes=Part("WiredGlass")
    q.box(.0,3.61,.0,4.37,.205,23.237,wall,WALL)
    q.box(0,3.491,0,4.116,.071,23.174,'c9c3a8',WALL)
    for n in range(-9,10):
        q.box(0,3.452,n*1.203,4.05,.007,.021,'a1957d',METAL)
    for x in [-1.21,-.62,.62,1.21]:
        q.box(x,3.448,0,.011,.003,23.079,'bcb39b')
    for i in range(9):
        z=(i-4)*2.884
        if i%2==0:
            q.box(0,3.371,z,4.069,.173,.246,wall,WALL)
            q.box(-1.998,1.709,z,.267,3.423,.347,wall,WALL)
            q.box(-1.993,.54,z,.291,1.082,.349,blue,WALL)
        q.box(-1.992,2.274,z,.094,2.179,.101,rail,METAL)
    # City side. Aluminium sliding windows, thick sills and powder-coated rails.
    q.box(-2.073,.484,0,.179,.978,23.221,blue,WALL)
    q.box(-2.049,3.318,0,.166,.283,23.246,wall,WALL)
    q.box(-1.982,.993,0,.411,.082,23.19,'b6af92',ROAD)
    for n in range(8):
        z=(n-3.5)*2.884
        for j in range(3):
            a=z+(j-1)*.957
            q.box(-2.023,2.117,a+.463,.104,2.179,.047,'a9b3b0',METAL)
            for y in [1.072,2.696,3.16]:
                q.box(-2.037,y,a,.122,.057,.965,rail,METAL)
            panes.box(-2.058,2.914,a,.016,.356,.878,'5d7275')
            if (j+n)%4!=0:
                panes.box(-2.059,1.882,a,.014,1.553,.889,'5d7275')
                q.box(-1.992,1.874,a-.431,.046,1.62,.039,edge,METAL)
                q.box(-1.963,1.419,a-.426,.045,.134,.032,black,METAL)
        for k in range(6):
            a=z+(k-2.5)*.456
            q.rod((-1.783,.169,a),(-1.783,1.193,a),.014,edge,METAL)
        q.box(-1.784,1.2,z,.051,.043,2.883,edge,METAL)
        for y in [.19,.723]:
            q.box(-1.785,y,z,.038,.034,2.879,edge,METAL)
    for s in [-1.,1.]:
        q.box(s*1.978,.063,0,.113,.147,23.226,'30423d',ROAD)
        q.box(s*1.869,3.276,0,.043,.089,23.224,'a5a587',METAL)
    # Three teaching rooms seen through the inner glass.
    q.box(6.,-.131,0,8.24,.25,23.256,'8d8a79',ROAD)
    q.box(6.,3.661,0,8.23,.3,23.253,wall,WALL)
    q.box(10.,1.725,0,.212,3.6,23.219,'b09e80',WALL)
    q.box(9.897,.635,0,.123,1.284,23.23,blue,WALL)
    for n in range(4):
        z=(n-1.5)*7.666
        q.box(6.,1.74,z,8.16,3.542,.173,wall,WALL)
        q.box(6.,.659,z,8.18,1.318,.201,blue,WALL)
        if n>2:continue
        q.box(6.12,1.783,z+.166,5.756,1.574,.142,'916346',WOOD)
        q.box(6.12,1.783,z+.243,5.621,1.459,.033,'1b423b',WALL)
        q.box(6.23,1.029,z+.301,5.726,.071,.184,edge,METAL)
        for j in range(11):
            q.box(6.455+u(-.83,.46),1.085,z+.317,.067,.017,.018,pick(['dcad64',wall,'9c6264']),PAINT,(0,u(-.26,.28),0))
        for k in range(3):
            z0=z+1.102+2.569*k
            q.box(9.806,2.073,z0,.071,1.793,2.25,'526476',METAL)
            q.box(9.75,2.092,z0,.072,1.822,.062,edge,METAL)
            q.box(9.738,2.559,z0,.087,.056,2.231,edge,METAL)
            for x in [3.7,8.126]:
                q.box(x,3.128,z0,1.386,.057,.285,'576261',METAL)
                q.box(x,3.064,z0,1.26,.059,.18,'7e847a',METAL)
                for a in [-.45,.45]:
                    q.rod((x+a,3.147,z0),(x+a,3.56,z0),.011,black)
        # A dated wood door with a wired upper panel and a peep window.
        z0=z+.979
        for x,d in [(.905,1.862),(7.248,.937)]:
            q.box(2.068,1.731,z+x,.196,3.491,d,wall,WALL)
            q.box(1.959,.543,z+x,.076,1.101,d,blue,WALL)
        # Wall split around the classroom glazing.
        p=z+4.307
        q.box(1.942,1.723,z0,.243,2.697,1.446,'664330',WOOD)
        q.box(1.821,1.473,z0,.041,2.232,1.267,'996c48',WOOD)
        for a in [-.38,.38]:
            q.box(1.777,.569,z0+a,.051,.899,.351,'80583b',WOOD)
        q.box(1.789,1.777,z0,.034,.944,.923,'334949')
        q.box(1.766,1.772,z0,.039,1.047,.045,'8d6044',WOOD)
        q.box(1.766,2.103,z0,.039,.034,.922,'805137',WOOD)
        q.box(1.746,1.113,z0+.515,.027,.197,.071,rail,METAL)
        q.rod((1.734,1.141,z0+.515),(1.639,1.141,z0+.515),.026,'b99d69')
        q.rod((1.639,1.141,z0+.515),(1.639,1.141,z0+.36),.019,'ab9d78')
        q.box(1.774,2.878,z0,.077,.336,.797,'304e56',METAL)
        q.box(1.794,.061,z0,.071,.133,1.334,'5a382b',WOOD)
        q.box(1.772,1.695,z0-.891,.052,1.138,.416,'82664b',WOOD)
        q.box(1.736,1.698,z0-.89,.022,1.062,.364,'ece4c3',PAPER)
        for j in range(22):q.box(1.722,1.328+j*.033,z0-.891,.01,.003,.314,'786c53',PAPER)
        # Frames and a sill with a broad opening through to each classroom.
        q.box(2.037,.543,p,.166,1.108,5.014,blue,WALL)
        q.box(2.041,3.131,p,.172,.829,5.01,wall,WALL)
        q.box(1.967,1.068,p,.332,.082,5.24,'bfbaa4',ROAD)
        for j in range(6):
            q.box(1.963,1.907,p+(j-2.5)*1.004,.128,1.736,.063,'72624c',WOOD)
        for y in [1.146,2.309,2.716]:
            q.box(1.958,y,p,.127,.067,5.06,'756047',WOOD)
        for j in range(5):
            k=p+(j-2)*1.004
            panes.box(2.02,1.935,k,.018,1.583,.936,'55666d')
            if j%2==0:
                q.box(1.917,1.693,k+.443,.032,1.086,.039,'a29576',METAL)
                q.box(1.899,1.621,k+.442,.024,.123,.027,black,METAL)
            if j==4:
                q.box(1.879,1.923,k,.019,.451,.324,'ede5c7',PAPER,(.088,0,0))
                for a in range(8):q.box(1.868,1.813+a*.029,k,.006,.004,.28,'827755')
        q.box(1.882,1.679,z+7.26,.081,1.234,.614,'55655a',METAL)
        q.box(1.836,1.684,z+7.26,.028,1.095,.523,'ebdbad',PAPER)
        q.box(1.814,2.117,z+7.26,.019,.192,.496,'963e30')
    q.finish();panes.finish()
def endcaps():
    q=Part("Lobby")
    for s in [-1.,1.]:
        q.start((0,0,s*11.44),pi if s==1 else 0.)
        q.box(0,1.758,-.059,4.19,3.613,.296,wall,WALL)
        q.box(0,.678,.058,4.19,1.366,.154,blue,WALL)
        q.box(0,.052,.144,4.19,.117,.055,black,ROAD)
        for k in [-1.,1.]:
            q.box(k*1.724,2.468,.147,.208,.098,.132,'8b7754',METAL)
            q.box(k*1.72,2.451,.213,.196,.09,.05,'454731',METAL)
            q.rod((k*1.73,2.339,.178),(k*1.73,2.34,.26),.054,black)
        if s<0:
            q.slab(0,2.615,.224,3.746,.186,.693,'623a34',METAL,.035,.012,(pi/2,0,0))
            q.box(0,2.617,.321,3.64,.55,.019,'19191b',METAL)
            for j in range(26):
                q.box(0,2.373+j*.0195,.336,3.55,.003,.009,'3e2424')
            q.box(0,1.627,.167,2.814,.967,.079,'9d7951',WOOD)
            q.box(0,1.628,.211,2.754,.872,.021,'486861',WALL)
            for k in [-1,1]:
                for j in range(2):
                    q.box(k*(.861+.344*j),1.58,.228,.32,.58,.012,'e2d7bd',PAPER)
                    for i in range(8):q.box(k*(.861+.344*j),1.433+i*.044,.236,.27,.006,.005,'7e7c61')
        else:
            q.box(0,1.263,.167,2.402,2.528,.183,'416064',METAL)
            for j in [-1,1]:
                x=j*.554
                q.box(x,1.251,.256,1.022,2.334,.073,'8b988d',METAL)
                q.box(x,1.522,.303,.869,1.456,.037,'324346',METAL)
                for k in range(6):q.box(x-.365+k*.146,1.533,.34,.018,1.473,.02,'739088',METAL)
                for y in [.184,.801,2.286]:q.box(x,y,.341,.956,.059,.038,'616963',METAL)
                q.rod((j*.156,.828,.433),(j*.156,1.409,.433),.02,'bba477',METAL,10)
                for y in [.862,1.368]:
                    q.rod((j*.156,y,.344),(j*.156,y,.433),.02,'bba477',METAL,10)
            q.box(0,2.782,.176,1.188,.374,.137,'354448',METAL)
            q.box(0,2.782,.252,1.122,.312,.051,'519266',LAMP)
        q.box(-1.56,1.654,.164,.568,.926,.063,'7a6b53',METAL)
        q.box(-1.56,1.66,.213,.511,.839,.036,'eae0bf',PAPER)
        # Small square PA speaker on the transom.
        q.box(1.511,2.638,.248,.443,.487,.314,'866846',WOOD)
        q.box(1.51,2.637,.421,.389,.432,.079,'353739',FABRIC)
        for i in range(11):q.box(1.51,2.444+.038*i,.466,.387,.008,.017,'92805b',METAL)
    q.finish()
def lamps():
    q=Part("Conduit")
    for i in range(-3,4):
        z=3.129*i
        q.box(0,3.183,z,.519,.16,1.725,'929582',METAL)
        q.box(0,3.099,z,.487,.06,1.715,'515453',METAL)
        p=Part('TwinLamp'+str(i+3))
        for k in [-1.,1.]:
            q.rod((0,3.166,z+k*.557),(0,3.554,z+k*.557),.021,black)
            q.box(0,3.031,z+k*.763,.384,.113,.085,edge,METAL)
            p.rod((.127*k,3.032,z-.782),(.127*k,3.032,z+.782),.037,'e5edc8',LAMP,10)
            q.rod((.126*k,3.039,z-.782),(.126*k,3.039,z+.782),.028,'6b7871',PAINT,8)
        p.finish()
        for x in [-1.706,1.724]:
            q.box(x,3.373,z,.09,.153,.167,'a8a88a',METAL)
            q.box(x,3.366,z,.06,.079,.242,'706f5f',METAL)
    for z in [-6.64,6.65]:
        for x in [-.471,.471]:
            q.rod((x,3.45,z),(x,2.978,z),.009,rail)
        q.slab(0,2.901,z,1.214,.083,.301,rail,METAL,.028,.006,(pi/2,0,0))
        q.box(0,2.901,z,1.173,.251,.093,'41795f',LAMP)
    for x in [-1.708,1.724]:q.rod((x,3.367,-11.43),(x,3.367,11.43),.038,'925b42')
    q.finish()
def outside():
    q=Part("SouthYard")
    q.box(-19.,-10.67,0,44.32,.347,78.,'293f43',ROAD)
    for i in range(6):q.box(-8.5-i*.91,-10.485,0,.055,.012,75.,'a9af95')
    for k in [-1,1]:
        q.box(-16.14,-10.435,k*9.36,.035,.036,3.862,'998461')
    # Opposite dormitory. Light through the glass, dark at the stairs.
    for j in range(6):
        y0=j*3.28-10.67
        q.box(-30.056,y0+1.64,0,10.,3.241,69.,'967d65',WALL)
        q.box(-30.,y0,0,10.561,.245,69.352,'c0a07e',WALL)
        for k in range(26):
            z=(k-12.5)*2.644
            c=pick(['455865','fae6a0','bdc9a8','a18b69','414956','768589','b48659','354350'])
            q.box(-24.994,y0+1.64,z,.073,1.935,2.028,c,PAINT if k%6==3 else LAMP)
            for s in [-1,1]:
                q.box(-24.911,y0+1.66,z+s*.339,.071,1.993,.04,black)
            q.box(-24.91,y0+2.21,z,.072,.052,2.06,black)
            if k%4==j%4:
                q.box(-24.8,y0+.657,z+.3,.432,.69,1.079,'a6ac97',METAL)
                for h in range(5):q.box(-24.554,y0+.455+h*.085,z+.3,.05,.036,.938,rail,METAL)
        if j==5:q.box(-30.,y0+3.351,0,10.944,.366,70.32,'665d50',WALL)
    for z in range(-30,31,8):
        q.rod((-16.77,-10.58,z),(-16.77,-2.18,z),.076,rail,METAL,9,.05)
        q.pipe([(-16.77,-2.18,z),(-16.723,-2.071,z),(-16.55,-1.984,z),(-15.4,-1.942,z)],.061,rail)
        q.box(-15.26,-1.946,z,.837,.173,.361,black,METAL)
        q.box(-15.24,-2.039,z,.729,.061,.274,'ffdb84',LAMP)
    q.finish()
    # Thin-leaved poplars near the yard wall.
    q=Part("LatePoplars")
    for i in range(13):
        x=u(-21.345,-17.294)
        z=(i-6)*4.39
        top=u(-1.261,5.456)
        q.rod((x,-10.5,z),(x+.283,top,z+.254),.197,'594d3d',WOOD,8,.032)
        q.rod((x,-10.51,z),(x+.038,-9.,z+.017),.206,wall,PAINT,8,.19)
        for b in range(8):
            a=b*2.37
            y=top-.667*b
            t=V((x+.24,y-2.43,z+.219))
            end=V((x+.281+cos(a)*1.28,y,z+.28+sin(a)*1.245))
            q.rod(t,end,.071,'4f483c',WOOD,5,.015)
            for k in range(41):
                p=end+V((u(-1.417,1.417),u(-1.26,1.26),u(-1.2,1.2)))
                v=V((u(-.24,.242),u(-.193,.184),u(-.268,.27)))
                w=V((u(-.265,.218),u(-.17,.159),u(-.18,.169)))
                q.add([p-v,p+w,p+v,p-w],[(0,1,2),(2,3,0)],pick(['395842','314939','606a41','616a47','516049']),FOLIAGE)
    q.finish()
floor()
hull()
endcaps()
lamps()
outside()
packets()
reader()
extras()
output('LateStudy06',(-.81,1.61,8.613),(.173,1.422,-7.75))
