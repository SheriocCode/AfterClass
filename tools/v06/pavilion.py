"""The shelter by the cinder track. One continuous site, three different school bells.
Local -Z runs along the eaves. The green ceramic caps are separate from the roof shell.
"""
import sys,random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from cycles_2014 import cycle,wheel
rng=random.Random(101714)
uni=rng.uniform
clear()
jade='456759';dark='283f39';post='a9402d';gold='e3ae5c';ivory='d8ceaf'
def band(q,x,z,y,d,c,rad=.124,n=12):
    q.rod((x,y-d*.5,z),(x,y+d*.5,z),rad,c,PAINT,n)
def bench(q,x,z,l):
    for i in range(3):
        q.slab(x+.14*(i-1),.449,z,.136,.062,l,['824838','8f4b34','884431'][i],WOOD,.009,.006,steps=1)
    for s in [-1,1]:
        q.box(x,.21,z+s*(l*.5-.19),.316,.42,.206,'a29e88',WALL)
        for i in range(3): band(q,x+.14*(i-1),z+s*(l*.5-.19),.482,.004,'564839',.009,6)
    for k in range(16):
        q.box(x+uni(-.18,.18),.4805,z+uni(-1.22,1.22),.004,.001,uni(.02,.144),'b89166',WOOD,uni(-.31,.31))
q=Part('LongPavilion')
q.box(0,-.073,-4.8,3.78,.146,16.56,'a09984',WALL)
for i in range(6):
    z=3.2-3.2*i
    for s in [-1,1]:
        x=1.608*s
        q.slab(x,.077,z,.388,.154,.388,'827f74',WALL,.04,.017,steps=2)
        band(q,x,z,.203,.111,'a29f8a',.169)
        band(q,x,z,.239,.083,'74766b',.158)
        band(q,x,z,1.459,2.392,post,.129,16)
        for y,h,r,c in [(.33,.098,.136,'662921'),(.397,.021,.134,gold),(2.216,.04,.132,'d08c38'),(2.268,.067,.134,'24665d'),(2.366,.139,.156,'85342a'),(2.438,.03,.165,gold)]:
            band(q,x,z,y,h,c,r)
        # Dou and projecting timber arms.
        for y,w,h,d,c in [(2.514,.385,.139,.335,dark),(2.623,.828,.094,.244,post),(2.713,.281,.132,.867,jade),(2.784,1.07,.109,.215,post),(2.93,.227,.196,.91,dark)]:
            q.box(x,y,z,w,h,d,c,WOOD)
        for j in [-1,1]:
            q.box(x+j*.306,2.691,z,.126,.123,.246,'346857',WOOD,(0,0,j*.27))
            q.box(x,2.79,z+j*.307,.266,.115,.15,post,WOOD,(-j*.29,0,0))
        for j in range(5):
            y=uni(.47,1.86)
            a=uni(-pi,pi)
            q.box(x+.1282*sin(a),y,z+.1282*cos(a),uni(.006,.024),uni(.021,.17),.004,'804432',WOOD,a)
        if i==5:continue
        if (s,i) not in [(-1,0),(1,0),(1,1),(-1,3),(1,4)]:bench(q,x,z-1.6,2.894)
        q.box(x,2.594,z-1.6,.166,.26,3.23,'345e59',WOOD)
        for y in [2.469,2.716]:
            q.box(x,y,z-1.6,.174,.041,3.22,'ad5635',WOOD)
            q.box(x,y-.007,z-1.6,.179,.01,3.201,gold)
        for side in [-1,1]:
            for j in [-1,1]:
                q.box(x+side*.089,2.574,z-1.6,.013,.128,.128,gold,PAINT,(pi/4,0,0))
                q.box(x+side*.089,2.593,z-1.6+.714*j,.012,.013,1.042,'d6984c')
                q.box(x,2.356,z-1.6+j*1.223,.098,.151,.727,'8e3825',WOOD,(-j*.433,0,0))
    q.box(0,2.871,z,3.69,.215,.218,'94402d',WOOD)
    q.box(0,2.807,z,3.67,.024,.235,'ca9152',PAINT)
    for s in [-1,1]:
        q.rod((.0,3.48,z),(2.12*s,2.862,z),.095,'623124',WOOD)
        q.box(s*.436,3.057,z,.113,.31,.129,post,WOOD)
    if i in [0,5]:
        q.box(0,2.715,z,.961,.395,.309,'6b3423',WOOD)
        q.box(0,2.715,z,.895,.317,.324,dark,WOOD)
        for y in [2.568,2.862]:q.box(0,y,z,.891,.014,.327,gold)
# Springing eaves. Profile is concave, corners turn upward.
def top(x,z):return 2.966+.684*pow(max(0,1-abs(x)/2.29),1.72)+.083*max(0,abs(z+4.8)-7.2)**2*(abs(x)/2.3)**2
for s in [-1,1]:
    for x in [.334,.87,1.51,2.06]:
        q.rod((s*x,top(x,-5)-.116,3.82),(s*x,top(x,-5)-.116,-13.42),.066,'783b2b',WOOD)
    for k in range(29):
        z=3.62-.604*k
        q.pipe([(s*x,top(x,z)-.063,z) for x in [0,.662,1.373,2.247]],.054,'9c4630',WOOD,6)
    pos=[3.872,3.43,2.442,-12.042,-13.03,-13.472]
    for i in range(6):
        for j in range(len(pos)-1):
            pts=[(x*s,top(x,z),z) for x,z in [(.38*i,pos[j]),(.38*(i+1),pos[j]),(.38*(i+1),pos[j+1]),(.38*i,pos[j+1])]]
            q.add(pts,[(0,1,2,3)] if s>0 else [(3,2,1,0)],'324d46',WALL)
    for i in range(93):
        z=3.86-i*.18835
        c=rng.choice(['487468','457063','567f6e','4b7064'])
        q.pipe([(x*s,top(x,z),z) for x in [0,.78,1.58,2.294]],.062,c,PAINT,5)
        q.rod((2.257*s,top(2.292,z),z),(2.316*s,top(2.292,z),z),.075,c,PAINT,8)
    for z in [-13.448,3.848]:
        q.pipe([(s*x,top(x,z)+.049,z) for x in [0,.464,.898,1.63,2.22,2.42]],.088,jade,PAINT,8)
q.box(0,3.648,-4.8,.255,.222,17.38,'527466',WALL)
q.rod((0,3.805,-13.51),(0,3.805,3.91),.127,jade,PAINT)
for z,sgn in [(3.84,1),(-13.44,-1)]:
    q.pipe([(0,3.796,z-.52*sgn),(0,3.89,z-.18*sgn),(0,4.10,z+.046*sgn),(0,4.31,z+.097*sgn)],[.161,.16,.119,.032],jade,n=8)
for i in range(22):
    q.box(0,.0005,3.4-.77*i,3.79,.001,.008,'67665a')
for x in [-1.32,-.53,.27,1.07]:
    q.box(x,.0006,-4.806,.007,.001,16.54,'7e7a6d')
q.finish()

# A concrete ping-pong table was cut short and tiled over to make a chess table.
q=Part('StoneGame')
q.slab(0,.773,0,1.382,.108,.913,'bab4a1',WALL,.047,.012)
q.slab(0,.816,0,1.354,.023,.888,'948f7e',WALL,.042,.006)
for s in [-1,1]:
    q.slab(s*.454,.369,0,.183,.732,.614,'887d6e',WALL,.037,.009,steps=2)
q.box(0,.277,0,.809,.148,.161,'9b8e81',WALL)
for s in [-1,1]:
    q.box(0,.8275,s*.418,1.231,.001,.005,'c5b99b')
    q.box(s*.615,.8275,0,.005,.001,.84,'c5b99b')
for i in range(176):
    x=uni(-.638,.638);z=uni(-.398,.399)
    u=uni(.001,.007);v=uni(.001,.005)
    q.add([(x,.828,z),(x+u,.828,z-v),(x-u,.828,z-v*1.8)],[(0,1,2)],rng.choice(['7b786e','c3bda4','676664','a9a58e']),WALL)
for i in range(20):
    q.box(uni(-.619,.605),.8284,uni(-.395,.394),.0016,.0006,uni(.014,.063),'6f6b61',WOOD,uni(-1,1))
q.finish((-.403,0,-1.56))
q=Part('WhiteChalk')
for z,span in [(-.167,.333),(.211,.087)]:
    for i in range(4):
        q.box(.027,.829+i*.00021,z+uni(-.008,.008),span*2*uni(.84,1.03),.0009,.0066,'eee8cf',PAPER,uni(-.018,.013))
    for i in range(36):
        q.box(.026+uni(-1.,1.)*span,.8307,z+uni(-.016,.016),uni(.003,.013),.00064,uni(.001,.003),'ebe4d0',PAPER,uni(-.75,.75))
q.rod((.48,.835,.044),(.504,.835,.108),.0057,'faf1d4',PAPER,9,.0047)
q.finish((-.403,0,-1.56))

def soda(q,x,y,z,open_top=False,s=1.):
    c='65847a';b='865422'
    profile=[(0.,.026),( .009,.03),(.044,.031),(.055,.028),(.098,.028),(.11,.03),(.133,.029),(.153,.023),(.166,.016),(.192,.012),(.205,.012),(.208,.014),(.215,.014)]
    n=12
    for k,((lo,a),(hi,b)) in enumerate(zip(profile,profile[1:])):
        color= ['41483b','976124','575848','dcd09b','bc6c21','b37022','b36927','c9852f','d8913a',c,'839a83','56695c'][k]
        pts=[(x+s*r*cos(j*tau/n),y+s*h,z+s*r*sin(j*tau/n)) for h,r in [(lo,a),(hi,b)] for j in range(n)]
        q.add(pts,[(j,j+n,n+(j+1)%n,(j+1)%n) for j in range(n)],color,METAL,True)
    if open_top:
        q.rod((x,y+.202,z),(x,y+.214,z),.011,'35483b',METAL,10)
        for h,r in [(.013,.031),(.046,.031),(.075,.029),(.116,.0302),(.145,.0265),(.206,.0135)]:
            q.pipe([(x+r*cos(j*tau/14),y+h,z+r*sin(j*tau/14)) for j in range(14)],.0014,'aeae79' if h!=.075 else 'a9381b',METAL,4,True)
        q.pipe([(x,y+.177,z),(x+.02,y+.239,z+.006),(x+.046,y+.251,z+.019)],.0037,'ece4b4',PAPER,6)
    else:q.rod((x,y+.214,z),(x,y+.222,z),.015,'bc4224',METAL,8)
q=Part('OrangeTwins')
for x,z in [(-.423,-.197),(-.503,-.057)]:
    soda(q,x,.828,z,True)
    for j in range(3):
        r=uni(.03,.043)
        q.pipe([(x+r*cos(a*.35),.829,z+r*sin(a*.35)) for a in range(j*5,j*5+5)],.0012,'736f5e',METAL,3)
q.finish((-.403,0,-1.56))
for k,col in enumerate(['294680','bf3921']):
    q=Part(['BlueLid','RedLid'][k])
    n=42
    profile=[(0.,.0175,.0016),(.004,.016,.00076),(.007,.0146,0)]
    v=[((r+(j%2)*off)*cos(tau*j/n),h,(r+(j%2)*off)*sin(tau*j/n)) for h,r,off in profile for j in range(n)]
    q.add(v,[(k*n+j,(k+1)*n+j,(k+1)*n+(j+1)%n,k*n+(j+1)%n) for j in range(n) for k in [0,1]],col,METAL)
    for h,r,c in [(.007,.015,'c4985b'),(.00735,.0138,col),(.00765,.0104,'ffe4a7'),(.00794,.0088,col)]:
        q.rod((0,h-.00031,0),(0,h,0),r,c,METAL,21)
    q.add([((.007 if j%2==0 else .0036)*cos(pi*.1+j*tau/10),.00835,(.007 if j%2==0 else .0036)*sin(pi*.1+j*tau/10)) for j in range(10)],[tuple(reversed(range(10)))],'fbdf8d',METAL)
    q.finish((-.415+.1*k,.832,-1.353-.376*k))
# Canteen service window faces -X. Front edge at (4.91, 4.13).
q=Part('TuckShop')
q.start((5.57,0,4.13),-pi/2)
q.box(0,1.37,-1.12,4.62,2.74,2.186,'d9c7a7',WALL)
q.box(0,.426,.036,4.78,.851,.266,'5e8a78',WALL)
q.box(0,2.745,-.77,4.84,.153,3.167,'615747',METAL)
q.slab(0,.928,.362,4.727,.143,.694,'a19a83',WALL,.018,.011,steps=2)
for x in [-2.33,-1.494,1.494,2.33]:
    q.box(x,1.69,.099,.114,1.971,.32,'3c6a5b',WOOD)
for s in [-1,1]:
    q.box(s*1.906,1.693,.121,.703,1.36,.135,'af4834',WOOD)
    for y in [1.088,2.294]:q.box(s*1.906,y,.191,.61,.024,.013,'f0ca70')
q.box(0,1.654,.021,2.875,1.287,.023,'352e2a',WALL)
for i in range(9):
    x=.297*(i-4)
    q.box(x,1.707,.056,.038,1.369,.056,'452e20',WOOD)
    for j in range(4):
        n=rng.randint(2,4)
        for h in range(n):
            c=rng.choice(['a03c24','af7724','968361','446947','354935','94402f','acac84'])
            q.box(x-.119+.25*(h+.4)/n,1.116+.298*j,.092,.226/n,uni(.104,.188),.09,c,PAPER)
for y in range(5):
    q.box(0,1.019+y*.298,.108,2.866,.024,.205,'6e4329',WOOD)
for x in [-1.18,-.19,.875]:
    q.box(x,1.267,.331,.043,.564,.045,'326253',WOOD)
q.box(-.81,1.537,.317,1.291,.051,.205,'4d725c',WOOD)
for x in [-.275,-.419,-.648,-.792,-.939,-1.078]:
    # Peanut jars with bright painted lids.
    q.rod((x,1,.462),(x,1.211,.462),.066,'aa8648',PAINT,10)
    q.rod((x,1.202,.462),(x,1.229,.462),.068,'ad2d20',METAL,10)
    q.box(x,1.098,.528,.067,.055,.004,'e7d9a6',PAPER)
for i in range(6):
    soda(q,.934+.079*i,1.,.522)
for x in [-.63,.66]:
    q.rod((x,2.473,.076),(x,2.112,1.084),.014,'624235')
    q.rod((x,1.963,.124),(x,2.112,1.084),.016,'724731')
for i in range(18):
    x=(i-8.5)*.253
    c='a83a27' if i%3!=0 else 'ddc797'
    q.box(x,2.354,.579,.254,.041,1.161,c,FABRIC,(.331,0,0))
    q.box(x,2.077,1.124,.254,.199,.026,c,FABRIC)
    q.rod((x-.126,1.988,1.119),(x+.126,1.988,1.119),.026,c,FABRIC,6)
q.box(0,3.072,.832,2.414,.512,.09,'b43c2b',METAL)
for x in [-.86,.86]:q.box(x,2.861,.772,.048,.372,.057,'59493c',METAL)
for y in [2.854,3.289]:
    q.box(0,y,.88,2.339,.011,.009,'e3c77f')
# Blank receipt between a chipped coin plate and cold bottles.
q.box(.334,1.177,.405,.612,.347,.06,'695842',WOOD)
q.box(.334,1.177,.438,.592,.333,.009,'e6d7b6',PAPER)
q.rod((.376,1.001,.597),(.376,1.014,.597),.089,'90988d',METAL,16)
for d in range(4):
    q.rod((.352+.023*d,1.014,.594),(.352+.023*d,1.017,.594),.011,'bdb596',METAL,7)
for x in [-1.978,1.981]:
    for j in range(2):
        y=j*.311
        for i in range(5):
            q.box(x,y+.041+i*.061,.922,.537,.039,.421,'993524' if j else '426b57',METAL)
        for s in [-1,1]:
            q.box(x+s*.24,y+.143,1.111,.05,.295,.051,'804233')
        if j:
            for k in range(5):
                for t in range(4):
                    a=x+.088*(k-2);b=.913+.084*(t-1.5)
                    q.rod((a,.552,b),(a,.635,b),.03,'385246',METAL,6,.014)
                    q.rod((a,.635,b),(a,.669,b),.014,'446053',METAL,6)
q.finish()
# Sports grounds with a cinder track, outer sweep, packed lanes and a start mark.
q=Part('PlayingField')
q.box(0,-.152,-1.1,91,.285,88,'887d69',ROAD)
q.box(-9.76,-.012,-2.,6.88,.017,45.,'954d38',ROAD)
q.box(-3.98,-.015,-2.,4.68,.017,44.98,'a89880',ROAD)
q.box(-23.152,-.031,-2.,19.93,.061,45.03,'82905d',ROAD)
for k in range(7):
    x=-6.44-k*1.094
    q.box(x,-.002,-2.,.046,.003,45.,'dfd7b6',ROAD)
    if k==6:continue
    for d in [-1,1]:
        for j in range(14):
            pts=[(-21.43+(14.99-t*1.094)*cos(i*pi/28),-.003-d*.00048,-2.+d*(22.5+(14.99-t*1.094)*sin(i*pi/28))) for t,i in [(k,j),(k+1,j),(k+1,j+1),(k,j+1)]]
            q.add(pts,[(0,1,2,3)] if d>0 else [(3,2,1,0)],'914b36',ROAD)
            q.rod(pts[0],pts[3],.033,'dfd3a9',ROAD,5)
    for z in [-16.2,-7.4,10.22]:
        q.box(x-.547,-.001,z,.992,.002,.076,'c6b392',ROAD)
for i in range(170):
    x=uni(-6.38,5.72);z=uni(-17.1,12.)
    if abs(x)<1.908:continue
    q.box(x,-.005,z,uni(.022,.131),.002,uni(.005,.016),rng.choice(['857765','b6a993','746652']),ROAD,uni(0,pi))
# Rails segment the running lanes from the walkway. Opening for the runner at z -7.4.
for i in range(17):
    z=10.624-1.533*i
    if -8.15<z<-5.31:continue
    q.rod((-6.07,0,z),(-6.07,.683,z),.035,'4c7770')
    if i<16 and not (-8.15<z-1.533<-5.31):
        for y in [.278,.643]:
            q.rod((-6.07,y,z),(-6.07,y,z-1.56),.023,'567561',METAL,7)
for i in range(42):
    q.box(-5.838,-.001,10.925-.64*i,.116,.02,.634,'8e846f',WALL)
# Court
q.box(14.,-.024,-6.81,18.,.033,16.274,'737d6b',ROAD)
for i in [-1,1]:
    q.box(14,0,-6.81+i*7.873,17.57,.006,.073,ivory)
    q.box(14+8.65*i,0,-6.81,.073,.006,15.81,ivory)
for s in [-1,1]:
    z=-6.78+6.16*s
    for j in [-1,1]:
        q.rod((10+j*.274,.026,z+s*.915),(10+j*.274,3.14,z+s*.915),.065,'355f53',METAL)
        q.rod((10+j*.274,2.32,z+s*.914),(10+j*.274,3.08,z),.041,'3c6760')
        q.rod((10+j*.274,3.123,z+s*.914),(10+j*.274,3.96,z),.039,'3c6760')
    q.box(10,3.53,z,1.837,1.207,.078,'d1c9ab',WOOD)
    for j in [-1,1]:
        q.box(10+j*.319,3.292,z-s*.045,.046,.499,.016,'8b473b')
        q.box(10,3.292+j*.231,z-s*.045,.686,.044,.016,'8b473b')
    q.pipe([(10+.236*cos(tau*i/18),3.052,z-s*.302+.236*sin(tau*i/18)) for i in range(18)],.019,'b13722',METAL,6,True)
    for i in range(11):
        a=tau*i/11
        q.pipe([(10+.22*cos(a),3.046,z-s*.302+.22*sin(a)),(10+.133*cos(a+.25),2.82,z-s*.302+.133*sin(a+.25)),(10+.147*cos(a),2.675,z-s*.302+.147*sin(a))],.004,'d8d1ad',FABRIC,3)
q.finish()
q=Part('NorthBlock')
for off,rot,n in [((0,0,-25.61),0,13),((27.07,0,1.28),-pi*.5,12),((-18.12,0,19.94),pi,8)]:
    q.start(off,rot)
    w=n*3.98
    q.box(0,6.941,-3.14,w,13.884,6.28,'b9aa88',WALL)
    q.box(0,13.881,-3.14,w+.51,.29,7.244,'cdc7ac',WALL)
    q.box(w*.21,14.61,-3.631,5.,1.32,4.7,'96896e',WALL)
    for k in range(4):
        y=k*3.411
        q.box(0,y+1.886,.029,w-.84,1.952,.079,'414e4a')
        q.box(0,y+.769,.11,w,.116,.311,'e3daba')
        q.box(0,y+2.231,.112,w-.87,.067,.076,'999c87')
        q.box(0,y+3.347,.111,w,.097,.256,'ab5d3f')
        for j in range(n):
            x=3.98*(j-n*.5+.5)
            for dx in [-.841,0,.841]:
                q.box(x+dx,y+1.886,.074,.081,1.962,.145,'989a83')
            q.box(x+1.711,y+1.736,.066,.813,3.426,.282,'cfbea0',WALL)
            if rng.random()<.148:
                q.box(x-.411,y+1.772,.087,.757,1.218,.034,'bdab79',LAMP)
q.finish()
q=Part('WireAndBell')
for x in [-4.899,4.889]:
    for z in [-14.67,10.828]:
        q.rod((x,0,z),(x,6.486,z),.13,'918473',WALL,9,.067)
        q.box(x,5.963,z,1.839,.091,.087,'47443d',METAL)
        for dx in [-.73,0,.73]:
            band(q,x+dx,z,6.1,.162,'c1b792',.063,6)
            if z>0:
                q.pipe([(x+dx,6.125-1.086*sin(pi*j/12),z-25.498*j/12) for j in range(13)],.008,'373435',METAL,4)
        # Old-fashioned flared school broadcast horns.
        for s in [-1,1]:
            q.rod((x,5.14,z),(x+.57*s,4.974,z),.061,'808a80',METAL,12,.264)
            q.rod((x+.57*s,4.974,z),(x+.594*s,4.964,z),.224,'3e443e',METAL,12)
            q.rod((x+.591*s,4.964,z),(x+.618*s,4.955,z),.068,'b19f83',METAL,9)
for x,z in [(-3.84,-9.736),(3.87,-2.34),(-3.845,2.155),(3.645,-11.762)]:
    q.rod((x,0,z),(x,4.477,z),.069,'66685d',METAL,8,.038)
    q.pipe([(x,4.432,z),(x,4.598,z+.151),(x,4.632,z+.45)],.035,'626a62',METAL,7)
    q.box(x,4.62,z+.563,.319,.113,.602,'5f6c69',METAL)
q.finish()
# Honey locusts. Divide leaves, trunks and shadows into different light passes.
q=Part('Locusts')
leaves=Part('October')
canopy=random.Random(417)
def crown(p,r):
    c=rng.choice(['9e9e56','928f43','ad7d38','9e883c','a89e55','8c893b','8c8543','b78941'])
    v=[]
    for a,d in [(-.85,.35),(-.49,.83),(.14,1.),(.67,.65),(.8,.18)]:
        for j in range(6):
            k=tau*j/6.+.391*a
            v.append(p+r*V((cos(k)*d*uni(.84,1.182),a*.676+uni(-.178,.178),sin(k)*d*uni(.72,1.19))))
    for j in range(4):
        shade=['594d2e','736938',c,c][j]
        leaves.add(v[j*6:j*6+12],[(k,k+6,(k+1)%6+6,(k+1)%6) for k in range(6)],shade,FOLIAGE)
    leaves.add(v[-6:],[tuple(reversed(range(6)))],c,FOLIAGE)
    for j in range(5):
        a,b=v[j+6],v[j+12]
        w=p+(a.lerp(b,.62)-p)*1.491
        leaves.add([a,b,w+V((.137,0,.12)),w+V((-.118,-.21,0))],[(0,1,2,3)],rng.choice([c,'888744','c3994d']),FOLIAGE)
        for t in range(8):
            node=w.lerp(p,canopy.uniform(.06,.34))+V(tuple(canopy.uniform(-.23,.23)*r for _ in range(3)))
            vx=V((.131*canopy.uniform(.5,1.5),.036,-.038))
            vy=V((.076,canopy.uniform(.026,.154),-.072))
            leaves.add([node-vx,node+vy,node+vx,node-vy],[(0,1,2,3)],canopy.choice([c,'878741','a38b4d','b89952']),FOLIAGE)
for i,(x,z) in enumerate([(-3.789,-4.851),(3.772,-7.357),(3.681,-.384),(-3.647,6.27),(-3.674,-13.48),(3.79,-14.59),(-4.555,12.79),(-5.415,-18.27),(19.29,-8.87),(20.664,-.887),(17.771,9.572),(-20.667,11.),(-23.17,-13.1)]):
    n=5 if i<6 else 3
    root=V((x,0,z));ct=root+V((uni(-.27,.27),uni(2.31,3.17),uni(-.3,.3)))
    q.pipe([root,root+V((.064,.42,0)),root.lerp(ct,.58),ct],[.289,.194,.179,.151],'5d5244',WOOD,8)
    q.pipe([root,root+V((.064,.425,0)),root.lerp(ct,.40)],[.295,.198,.193],'d6d1b9',WALL,8)
    for j in range(n):
        a=j*tau/n+.72
        tip=ct+V((1.3*cos(a),uni(1.58,2.973),1.35*sin(a)))
        lower=ct.lerp(tip,.49)+V((.49*cos(a),-.36,.29*sin(a)))
        q.pipe([ct,lower,tip],[.12,.09,.037],'544839',WOOD,6)
        for k in range(3):
            b=a+1.75*(k-1)
            end=tip+V((1.49*cos(b),uni(.35,1.65),1.67*sin(b)))
            q.pipe([lower.lerp(tip,.47),tip.lerp(end,.5)-V((0,.29,0)),end],[.065,.043,.018],'4e483a',WOOD,5)
            crown(end,uni(1.02,1.864))
            if i<6:
                split=tip.lerp(end,.647)+V((.74*sin(b),-.732,.74*cos(b)))
                q.rod(tip,split,.041,'554634',WOOD,5,.009)
                crown(split,uni(.48,1.049))
    if i<6:
        for j in range(8):
            a=j*tau/8.
            q.box(x+.512*cos(a),.047,z+.512*sin(a),.094,.116,.419,'938776',WALL,-a)
for i in range(370):
    x,z=uni(-6.21,5.6),uni(-14.578,10.476)
    h=.003 if abs(x)<1.91 else .001
    leaves.start((x,h,z),uni(-pi,pi))
    leaves.add([(-.018,0,.021),(-.025,0,0),(.009,.002,-.074),(.022,0,-.023),(.012,.001,.02)],[(4,3,2,1,0)],rng.choice(['a87c38','c49351','7c6731','d9a247','cab171']),WOOD)
q.finish()
leaves.finish()
q=Part('BikesUnderAwning')
from cycles_2014 import complete
for j in range(4):
    q.start((4.836+.51*j,0.,8.03+.124*(j%2)),-.17+.106*j)
    complete(q,False,['4f6462','674133','243735','aa574c'][j])
q.finish()
# Night side of the cassette. The pole is shared by both dates.
q=Part('AttendancePole')
q.box(0,.052,0,.412,.104,.376,'787869',WALL)
q.rod((0,.092,0),(0,1.758,0),.023,'82745d')
q.box(0,1.511,0,.874,.535,.039,'b2a486',WOOD)
q.box(0,1.511,.021,.854,.512,.006,'ebdfbb',PAPER)
for y in [1.297,1.725]:q.box(0,y,.025,.774,.012,.003,'9f4936')
q.finish((-4.96,0,-7.457))
q=Part('Arrival')
for i in range(54):
    x=uni(-1.42,1.412)
    q.box(x,.0025,uni(-.048,.048),uni(.083,.312),.004,uni(.021,.063),'efeaca',PAPER,uni(-.014,.014))
for i in range(13):
    s=(-1)**i
    q.start((.14*s+.34*sin(i*.251),.002,.052+.354*i),.083*s)
    q.slab(0,0,.047,.063,.001,.048,'5c5250',ROAD,.012,0.,steps=2)
    q.slab(0,0,-.041,.074,.0011,.089,'655752',ROAD,.028,0.,steps=2)
    for j in range(5):
        q.box(0,.001,-.07+.0123*j,.051,.0008,.003,'877765',ROAD,.088)
q.finish((-3.37,0,-7.4))
q=Part('JuniorSatchel')
q.slab(0,.158,0,.273,.316,.153,'28425a',FABRIC,.048,.033)
q.slab(0,.113,.074,.226,.14,.093,'af442f',FABRIC,.027,.013)
q.box(0,.123,.122,.136,.058,.005,'f0dbac',PAPER)
for a in [-1,1]:
    q.box(.146*a,.164,0,.041,.125,.087,'2c445e',FABRIC)
    q.box(.146*a,.224,0,.046,.014,.092,'93492f',FABRIC)
    q.box(.082*a,.116,.124,.013,.041,.004,'f5deaa',PAPER)
q.pipe([(-.121,.276,.068),(-.086,.307,.057),(.086,.307,.057),(.121,.276,.068)],.005,'937147',FABRIC,6)
q.pipe([(.097,.019,.108),(.119,.039,.102),(.124,.141,.09),(.093,.176,.091),(-.092,.176,.091),(-.121,.147,.087),(-.121,.034,.087),(-.096,.017,.106)],.004,'c08848',FABRIC,5)
q.pipe([(-.063,.31,0),(-.048,.359,0),(.044,.362,0),(.059,.306,0)],.013,'99462b',FABRIC)
for s in [-1,1]:
    q.pipe([(.089*s,.287,-.066),(.131*s,.21,-.086),(.148*s,.102,-.124),(.101*s,.02,-.05)],.018,'2a384b',FABRIC,6)
    q.box(s*.09,.213,.082,.031,.173,.011,'85543d',FABRIC)
    q.box(s*.09,.205,.094,.029,.024,.015,'c9a15e',METAL)
q.finish((-3.394,0,-7.702))
output('Pavilion06',(4.21,2.017,8.18),(-.776,1.74,-1.31))
