"""The door the goose guards and a passage into the shade.
Walkable metres follow scripts/world/water_lane.gd, +Y up, water moving west.
The floating willow leaves have pivots at their stems.
"""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import blade, oval
from north_window import wire, plant, lathe, brass_ring
from town_strip import window, gable, sack
from october import goose
from palms import child, minnow
from stone_fair import boulder

rng=Random(19940717)
pick=rng.choice
u=rng.uniform
ash=['625443','72634d','826f55','6a5a48','7e6b50']
sand=['b9986c','c4a176','b29168','b99266','c7a477','c4a179']
greys=['87928b','747e75','848e82','607467','525b51','66665c']
palest=['b4b177','93a360','90a055','9aab64']
mid=['647441','758148','728844','5f713e','596e3c']
darks=['435633','354a26','48572f','566339','455c3b','41573a']
cord='9c804c'
pine='8e6041'
dark='352e25'
glow='dfc487'
slate='454640'
tile='615e51'
bank='8a7b5d'
pale='f3e5c4'
rust='b24d36'
pump='3f6864'
blue='4c7081'

def crack(p,x,y,z,h):
    for i in range(6):
        x0,y0=x,y
        y-=h*u(.1,.2)
        x+=h*u(-.089,.099)
        p.rod((x0,y0,z),(x,y,z),u(.006,.015),pick(ash),WALL,4)
        if i%2:
            p.rod((x,y,z),(x+h*.097,y+h*.077,z),.009,pick(ash),WALL,4,.001)

def house(p,where,rot,w,h,ruined=False):
    p.start(where,rot)
    p.box(.0,h*.492,-2.148,w,h+.121,4.294,pick(sand),WALL)
    p.box(.0,.194,.016,w,.422,.12,'736653',WALL)
    for i in range(2):
        x=-w*.5
        while x<w*.5-.083:
            width=min(u(.193,.687),w*.5-x)
            p.box(x+.5*width,.136+i*.181,.078,width-.01,.164,.107,pick(ash),WALL,(.0,.0,u(-.049,.049)))
            x+=width
    for j in range(2,int(h/.239)):
        y=.118+.239*j
        for k in range(2 if not ruined else 7):
            x=u(-w*.43,w*.43)
            p.box(x,y,.0,u(.173,.472),u(.16,.227),u(.017,.047),pick(sand),WALL,(0,0,u(-.058,.058)))
    for i in range(13 if ruined else 4):crack(p,u(-w*.43,w*.43),u(.94,h),.023,u(.35,.99))
    p.box(.0,h-.124,-.096,w+.274,.137,.432,pick(ash),WOOD)
    for j in range(1,int(w/.244)):
        p.rod((-.5*w+.244*j,h-.043,-.046),(-.5*w+.244*j,h-.061,u(.297,.364)),.068,pick(ash),WOOD,7)
    if ruined:
        for i in range(22):
            p.box(u(-w*.47,w*.47),h+.004,.048,u(.319,.497),u(.033,.153),.377,pick(sand),ROAD,.068)
        for i in range(5):
            p.rod((-3.2+i*1.08,.014,u(.492,.773)),(-3.08+i*1.125,h-.147,.117),u(.045,.067),pick(ash),WOOD,7)
        for j in range(97):
            x,z=u(-.5*w,.5*w),u(-.259,.056)
            s=u(.1,.465)
            for i in range(4):
                blade(p,(x,h+.038,z),u(.0,tau),.026,u(.13,.343),s*.85,u(-.17,s),pick(mid+palest))
    else:gable(p,.0,-2.154,w,4.334,h)
    top=min(h-.236,2.057)
    x=-.259*w
    p.box(x,top*.5,.041,1.331,top,.172,dark,WOOD)
    for i in range(8):
        xx=x+(i-3.5)*.143
        p.box(xx,top*.5,.131,.137,top-.133,.03,pick(ash) if ruined else pick(['693b2f','834137','804333']),WOOD)
    for side in [-1,1]:
        p.box(x+side*.624,top*.5,.175,.106,top,.119,pine,WOOD)
        p.box(x+side*.646,.124,.194,.284,.245,.299,pick(greys),ROAD)
        if not ruined:p.box(x+side*.617,1.238,.243,.109,1.298,.017,rust,PAPER)
        p.pipe([(x+side*.148+.077*sin(tau*k/14),.987+.077*cos(tau*k/14),.191) for k in range(14)],.014,dark,METAL,6,True)
    p.box(x,top+.01,.132,1.713,.133,.454,pine,WOOD)
    p.slab(x,.051,.346,1.531,.124,.503,pick(ash),ROAD,.05,.011)
    if ruined:
        p.box(w*.168,h*.587,.055,w*.173,.787,.084,'251f1a',WOOD)
        for i in range(4):
            p.box(w*(.12+.032*i),h*.587,.109,.035,.803,.051,pine,WOOD,(0,0,u(-.061,.061)))
    else:
        window(p,.206*w,1.411,.025,w*.421,1.187,5)
        for i in range(4):plant(p,w*.079+i*.481,.063,.316,u(.143,.248))
    p.start()

def towel(p,where,tone,w,h):
    # At a child's height the washing is a very long fence.
    p.start(where)
    for j in range(2):
        mesh=[]
        for i in range(19):
            for y in [0,.028,.07,h-.108,h-.085,h-.062,h-.041,h]:
                z=(i/18.-.5)*w
                n=sin(z*17.+y*.42)
                x=.039*n+.016*sin(z*28.)+.008+j*.026
                mesh.append((x,.004-y+.018*sin(z*7.8)-.022*cos(z*3.1),z))
            if not i:continue
            b=(i-1)*8
            for k in range(7):
                a=b+k
                p.add([mesh[a],mesh[a+1],mesh[a+9],mesh[a+8]],[(0,1,2),(2,3,0)],pale if k in [4,6] else tone,FABRIC)
    for s in [1,-1]:
        p.box(.023,.014,w*s*.427,.072,.163,.034,pine,WOOD,(s*.112,.039,.124))
        p.box(.045,.015,w*s*.427,.043,.02,.034,tile,METAL)
    p.start()

def tub(p,x,y,z,r,h):
    lathe(p,x,y,z,[(0,r*.771),(h*.96,r),(h,r*.982),(h*.97,r*.921),(.04,r*.763)],'745341',WOOD,18)
    for k in range(18):
        a=k*tau/18
        p.rod((x+r*.773*sin(a),y,z+r*.773*cos(a)),(x+r*sin(a),y+h,z+r*cos(a)),.012,dark,WOOD,4)
    for t in [.219,.815]:brass_ring(p,(x,y+h*t,z),r*(.777+t*.23),.017,slate,METAL,18)

def rosette(p,x,y,z,size):
    for k in range(10):
        a=k*2.41
        blade(p,(x,y,z),a,.08*size,(.196-.011*k)*size,.081*size, (.101+k*.013)*size,pick(mid+palest))
    oval(p,(x,y+.155*size,z),(.06*size,.078*size,.06*size),pick(palest),FOLIAGE,n=7,h=4)

def alley():
    p=Part('EarthDoors')
    house(p,(-1.382,.0,12.328),pi,7.342,2.594)
    # A low door back to the waiting room, an old red shoe cord on the latch.
    p.start((.52,.0,11.776),pi)
    p.box(0,1.,.0,1.67,2.088,.103,dark,WOOD)
    for k in range(9):
        p.box((k-4)*.164,.947,.057,.158,1.916,.076,pick(ash),WOOD)
    for s in [1,-1]:
        p.box(.797*s,1.036,.034,.135,2.232,.249,pine,WOOD)
        p.box(.0,1.+s*.691,.109,1.52,.113,.071,pine,WOOD)
        p.rod((s*.637,.978,.14),(s*.663,.978,.189),.054,tile,METAL)
    p.box(0,2.071,.0,2.11,.091,.53,slate,ROAD)
    oval(p,(.639,.975,.193),(.047,.052,.04),rust,FABRIC)
    for s in [-1,1]:
        p.pipe([(.642,.947,.182),(.632+s*.031,.866,.198),(.566+s*.071,.708,.204),(.611+s*.091,.678,.211)],.016,rust,FABRIC)
    p.start()
    house(p,(-3.363,.0,4.027),pi*.5,6.931,2.678)
    house(p,(-2.534,.0,9.827),pi*.5,5.116,2.614)
    house(p,(2.795,.0,4.287),-pi*.5,7.557,2.291,True)
    house(p,(2.643,.0,10.329),-pi*.5,4.353,2.734)
    for s in [-1,1]:
        x=2.047*s
        p.rod((x,.0,8.111),(x+.103*s,5.747,8.07),.086,pick(ash),WOOD,8,.054)
        for k in range(2):wire(p,(x+1.24*k,4.401+.31*k,8.07),(x+1.513*k,4.34+.509*k,-7.),.631)
        wire(p,(x,4.513,8.),(x+9.*s,4.828,13.),.78)
    p.finish()
    p=Part('Washday')
    for z in [2.513,6.754]:
        p.rod((-1.225,.0,z),(-1.193,2.421,z-.02),.046,pine,WOOD,10,.033)
        p.rod((-1.191,1.826,z),(-3.16,1.975,z),.012,cord,FABRIC)
    wire(p,(-1.209,1.878,1.576),(-1.209,1.893,7.462),.137,.019)
    for z,tone,w,h in [(2.981,'bfcbbd',.713,1.367),(4.011,blue,1.172,1.542),(5.115,'587890',.879,1.271),(6.046,'b1bb98',.763,1.06)]:
        towel(p,(-1.213,1.787,z),tone,w,h)
    for x,z in [(-1.713,7.948),(-1.976,8.417)]:sack(p,x,.0,z)
    tub(p,-1.759,.026,9.312,.334,.486)
    # Greens and a low stone trough against the tumble-down wall.
    for x,z in [(1.773,7.606),(2.147,7.242)]:
        r=.269
        tub(p,x,.0,z,r,.296)
        for i in range(5):
            rosette(p,x+.163*cos(i*2.39),u(.221,.294),z+.178*sin(i*2.39),.938)
    x,z=1.853,4.533
    p.slab(x,.152,z,.715,.326,1.526,'797866',ROAD,.122,.03)
    p.slab(x,.323,z,.598,.038,1.394,'413e2e',ROAD,.152,.012)
    for k in [-1,1]:
        p.box(x+k*.317,.339,z,.067,.112,1.232,'878572',ROAD)
        p.box(x,.333,z+k*.666,.506,.121,.091,'737763',ROAD)
        p.box(x,.38,z+k*.181,.17,.065,.056,'637640',FOLIAGE,k*.541)
    p.finish()
    p=Part('FreshGreens')
    for j in range(8):rosette(p,u(-.198,.198),u(.0,.05),u(-.344,.347),u(.7,1.093))
    p.finish((x,.329,z))
    p=Part('SquareBrick')
    p.slab(0,.036,0,.628,.108,.632,tile,ROAD,.027,.007)
    for i in range(8):
        a=pi*.25*i
        for j in range(3):
            for k in [-1,1]:
                t=(j*.046+.119)
                r=t*.179
                p.box(t*cos(a)-k*r*sin(a),.09,t*sin(a)+k*r*cos(a),.012,.006,r*(1.39+.16*((j+i)%2)),pick(ash+greys),ROAD,-a)
    p.rod((0,.088,0),(0,.097,0),.075,'403f38',ROAD,8)
    brass_ring(p,(0,.09,0),.263,.005,'93856d',ROAD,28)
    p.finish((-.578,0,8.624))

def tree(p,x,y,z,h,detail=True):
    a0=u(.0,tau)
    rad=u(.113,.247)*h*.126
    top=V((x+.45*cos(a0),y+h,z+.45*sin(a0)))
    base=V((x,y,z))
    bole=pick(['4e463d','686050','5e5540','776a52','5c5744'])
    p.pipe([base+V((0,-.226,0)),base+V((.0,h*.3,.0)),top.lerp(base,.4),top],[rad*1.14,rad,rad*.721,rad*.287],bole,WOOD,8)
    if detail:
        for k in range(9):
            a=a0+k*2.47
            p.rod(base+V((cos(a)*rad*.68,rad*1.877,sin(a)*rad*.68)),base+V((cos(a)*rad*3.79,.0,sin(a)*rad*3.79)),rad*.397,bole,WOOD,5,.012)
    for j in range(10 if detail else 6):
        a=a0+j*2.41
        t=j*.071+.318
        start=base.lerp(top,t)
        vector=V((cos(a)*h*(.29-.171*t),h*u(.11,.268),sin(a)*h*(.29-.171*t)))
        end=start+vector
        middle=start.lerp(end,.47)-V((.0,.093,.0))
        p.pipe([start,middle,end],[rad*.35,rad*.21,.019],bole,WOOD,6)
        for k in range(3 if detail else 1):
            add=V((u(-.716,.716),u(-.081,.77),u(-.675,.675)))
            loc=end+add*(h*.133)
            if detail:p.rod(middle,loc,.025,bole,WOOD,5,.009)
            oval(p,loc,(.711,.863,.77),pick(darks+mid),FOLIAGE,n=6,h=4,rough=.371,smooth=False)
            if detail:
                for b in range(5 if j<4 else 3):
                    a=2.399*b+j+add.y
                    pos=loc+V((.594*cos(a),.634*sin(a*.51),.599*sin(a)))
                    oval(p,pos,(.343,.276,.336),pick(mid+darks if j<4 else mid+palest),FOLIAGE,n=5,h=3,rough=.234,smooth=False)
                if j<4:
                    for b in range(12):
                        a=2.381*b+k
                        pos=loc+V((.703*cos(a),u(-.762,-.485),.626*sin(a)))
                        blade(p,pos,a,.079,.307,.074,-.111,pick(mid+palest))

def willow(p,x,z):
    # Thin wind-blown strands, front and back. Leave the stepping stones clear.
    root=V((x,0,z))
    pole=root+V((1.631,4.054,-.432))
    p.pipe([root+V((0,-.183,0)),root+V((.451,1.217,-.07)),root+V((.773,2.021,-.329)),pole],[.417,.315,.229,.112],'443e31',WOOD,9)
    for j in range(12):
        a=j*2.39
        end=pole+V((3.039*cos(a),u(.27,2.21),3.097*sin(a)))
        mid=pole.lerp(end,.61)+V((.0,.643,.0))
        p.pipe([pole-V((.21,.383,.0)),mid,end],[.139,.071,.021],'4b4531',WOOD,6)
        for k in range(7):
            spot=end.lerp(mid,u(.0,1.27))+V((u(-.94,.781),u(-.319,.49),u(-.82,.81)))
            oval(p,spot,(.79,.581,.86),pick(midgreens),FOLIAGE,n=6,h=4,rough=.401,smooth=False)
            last=spot
            fall=u(.142,.394)
            tilt=u(-.051,.052)
            for leaf in range(9):
                pt=last+V((.047+.051*sin(leaf*.691+k),-fall,tilt))
                p.rod(last,pt,.014,pick(darks),FOLIAGE,4,.008)
                blade(p,pt,a+leaf*3.31,.039,.136,-.055,-.241,pick(midgreens))
                last=pt

midgreens=mid+palest
def woods():
    p=Part('HighCanopy')
    for x,z,h in [(-3.951,-.177,8.201),(-7.349,-1.,8.73),(3.987,-.514,9.956),(7.716,-1.975,9.293),
                  (-8.788,-7.162,7.325),(-4.016,-9.053,8.129),(-1.413,-7.813,8.466),(2.956,-10.763,9.398),
                  (5.298,-9.784,9.021),(8.587,-7.626,9.54),(-9.824,-10.67,7.86)]:
        tree(p,x,0,z,h)
    willow(p,-6.628,-1.651)
    p.finish()
    p=Part('BehindTheBanks')
    for j in range(36):
        a=j*2.396
        x,z=u(11.354,18.721)*cos(a),u(12.327,18.571)*sin(a)
        if abs(z+4.724)<1.873:continue
        tree(p,x,-.073,z,u(5.,10.),False)
    for i in range(44):
        a=2.393*i
        x,z=21.*cos(a),21.*sin(a)
        oval(p,(x,-3.7,z),(u(3.,9.),u(6.9,15.3),u(4.,9.)),pick(['455944','56644d','6f7753','456150']),ROAD,n=7,h=5,rough=.169,smooth=False)
        oval(p,(x*2.13,-2.411,z*2.73),(26.443,u(12.,26.),19.976),pick(['63745f','576955','4b6053','566557']),ROAD,n=12,h=8,rough=.129,smooth=False)
    # Low terraces capture the uphill bend just beyond reach.
    p.box(.0,.614,-18.,35.,1.356,11.45,bank,ROAD)
    for j in range(37):
        x=-14.+.759*j
        steps=abs(x-.28)<1.17
        z=-12.477+.179*cos(x*1.231)
        for k in range(4):
            oval(p,(x,.158+.319*k,z+(.368*(3-k) if steps else .075)),(.613,.288,.529),pick(ash),ROAD,n=6,h=4,rough=.202,smooth=False)
        if not steps:
            oval(p,(x,1.434,z),(.546,u(.337,1.146),.685),pick(mid+darks),FOLIAGE,n=6,h=4,rough=.344,smooth=False)
    p.finish()

def channel():
    p=Part('ShellGravel')
    p.box(.0,-.157,6.95,42.,.343,20.053,'ad9371',ROAD)
    p.box(.0,-.167,-15.18,42.,.361,17.61,'84775a',ROAD)
    p.box(.0,-.32,-4.735,52.,.328,3.823,'426453',ROAD)
    for j in range(520):
        x,z=u(-10.,10.),u(-10.,11.)
        if -6.236<z<-3.154 or (z>1. and abs(x)>2.22):continue
        s=u(.017,.093)
        oval(p,(x,.014,z),(s,.010,s*.704),pick(ash+sand if z>.0 else mid+ash),ROAD,u(.0,3.15),5,2,rough=.297,smooth=False)
    for s in [-1,1]:
        for i in range(84):
            x=-19.+i*.454
            z=-4.733+s*(1.613+.104*cos(.877*x))
            oval(p,(x,-.129,z),(.356,u(.164,.228),.327),pick(greys+ash),ROAD,n=7,h=4,rough=.23,smooth=False)
            if abs(x-.871)<1.22:continue
            for k in range(5):
                oval(p,(x+u(-.169,.191),-.021,z+u(-.227,.214)),(u(.069,.16),u(.044,.087),.113),pick(greys),ROAD,n=5,h=3,rough=.167,smooth=False)
    for i in range(469):
        x,z=u(-10.68,10.68),u(-6.192,-3.213)
        a=u(.046,.192)
        oval(p,(x,-.103,z),(a,u(.052,.098),a*.816),pick(greys+ash),ROAD,rot=u(.0,3.14),n=6,h=3,rough=.261,smooth=False)
    for j in range(6):
        x=.941+.185*sin(j*1.873)
        z=-3.236-.611*j
        oval(p,(x,-.089,z),(.438,.267,.319),pick(['768279','78807a','81837a']),ROAD,n=9,h=5,rough=.118,smooth=False)
        oval(p,(x+.023,.146,z-.012),(.314,.043,.235),pick(['91948a','aea995','92998d']),ROAD,n=9,h=3,rough=.212,smooth=False)
    for i in range(18):
        x=pick([u(-9.,-1.2),u(7.2,10.75)])
        if -4.447<x<-2.225:continue
        z=u(-5.967,-3.353)
        oval(p,(x,-.041,z),(u(.11,.369),u(.153,.271),u(.112,.427)),pick(greys),ROAD,n=8,h=4,rough=.148,smooth=False)
    # Two flat stones close enough for a child's hand, one with a moss rim.
    for x,z,w,h,d in [(-2.661,-3.811,.355,.32,.398),(-3.641,-4.179,.42,.413,.572),(-3.213,-4.927,.388,.226,.37)]:
        boulder(p,x,-.071,z,w,h,d,True)
    for x,z in [(3.794,-4.207),(4.998,-5.237),(2.638,-5.172)]:
        oval(p,(x,.0,z),(.198,.229,.194),pick(greys),ROAD,n=9,h=4,rough=.142,smooth=False)
        oval(p,(x,.198,z),(.106,.036,.089),pick(mid),ROAD,n=7,h=3,rough=.153,smooth=False)
    # A small backwater catches the leaf between two reeds.
    for i in range(7):
        a=pi*(.461+i*.17)
        x,z=2.569+.241*cos(a),-4.27+.227*sin(a)
        oval(p,(x,.0,z),(.089,u(.09,.174),.082),pick(greys),ROAD,n=6,h=3,rough=.124,smooth=False)
        blade(p,(x,.057,z),a,.037,.166,.222,.219,pick(palest))
    p.finish()
    p=Part('WaterGlass')
    p.add([(-24.,.046,-6.417),(-24.,.046,-3.041),(24.,.046,-3.041),(24.,.046,-6.417)],[(0,1,2,3)],'68a597')
    p.finish()
    for j in range(3):
        p=Part('Sluice'+str(j))
        oval(p,(0,.0,.0),(.409,.142,.107),pick(['7a7465','857f62','907b60']),ROAD,n=12,h=5,rough=.113,smooth=False)
        for i in range(3):
            oval(p,(.139-.134*i,.121,.0),(.058,.018,.013),pale,ROAD,(.0,.417,.0),6,3)
        oval(p,(-.289,.088,.0),(.048,.023,.046),'be6e34',ROAD,n=9,h=4)
        p.finish((5.521-1.112*j,.071,-4.725))
    for j in range(3):
        p=Part('Boat'+str(j))
        w,l=[(.049,.243),(.048,.163),(.042,.179)][j]
        a=[(.0,.0,0),(.143*l,.013,w*.791),(l*.474,.024,w),(.812*l,.03,w*.59),(l,.046,0)]
        edge=[(-x,y,z) for x,y,z in a]
        tone=['ffb835','a3bd4f','bd8634'][j]
        for s in [-1,1]:
            for i in range(4):
                x,y,z=edge[i]
                nxt,ny,nz=edge[i+1]
                p.add([(x,.61*y,0),(x,y,s*z),(nxt,ny,s*nz),(nxt,.61*ny,.0)],[(0,1,2),(0,2,3)],tone,FOLIAGE)
        p.pipe([(.044,.013,0),(.0,.01,0),(-l,.031,.0)],.004,pale,WOOD,4)
        if not j:
            for k in [1,2,3]:
                for s in [-1,1]:
                    xx,yy,zz=edge[k]
                    p.rod((xx+.026,.68*yy+.003,0),(xx,yy+.003,.879*zz*s),.0017,'ecda89',WOOD,4,.0007)
            p.pipe([(.05,.016,.0),(-.127,.022,.0),(-l,.041,.0)],.002,'fff1be',PAINT,4)
        p.finish((6.167,.058+j*.013,-4.748))
    # The fish hide individually in moving shadow.
    for j in range(5):
        p=Part('Fry'+str(j))
        s=u(.393,.731)
        oval(p,(.0,.0,.0),(.076*s,.021*s,.017*s),'3d4437',PAINT,n=7,h=4)
        p.add([(-.102*s,.0,.022*s),(-.102*s,.0,-.022*s),(-.043*s,.0,.0)],[(0,1,2)],'444635')
        p.finish((-2.921+.051*j,.011,-3.441-.115*j))

def sidebeds():
    p=Part('WildHyssop')
    for s in [-1,1]:
        for j in range(29):
            z=-10.974+.738*j
            if -6.743<z<-2.869:continue
            x=s*u(10.121,10.846)
            oval(p,(x,.274,z),(.839,u(.496,1.629),1.002),pick(mid+darks),FOLIAGE,n=7,h=4,rough=.256,smooth=False)
        for j in range(13):
            x=(3.998+.732*j)*s
            z=u(.041,.532)
            oval(p,(x,.281,z),(.743,u(.731,1.319),.961),pick(darks),FOLIAGE,n=7,h=5,rough=.29,smooth=False)
        for j in range(66):
            x=u(-10.97,10.97)
            z=-4.73+s*u(1.733,2.061)
            if abs(x-.94)<1.29 or abs(x+3.01)<1.04 or abs(x-4.37)<1.13:continue
            for k in range(12):
                a=k*2.391
                height=u(.151,.594)
                blade(p,(x,.021,z),a,.044,u(.112,.39),height*.56, height*abs(cos(1.13*a)),pick(mid+palest))
            if j%5==0:
                for i in range(4):
                    pt=(x+u(-.211,.126),u(.489,.704),z+u(-.178,.127))
                    p.rod((x,.008,z),pt,.008,'75833e',FOLIAGE,5,.004)
                    p.rod(pt,(pt[0],pt[1]+.167,pt[2]),.024,'865037',ROAD,7)
    # A washing board and a scrap of light blue cloth, downriver.
    x,z=-6.716,-7.268
    tub(p,x,.0,z,.461,.317)
    p.start((x+.368,.28,z),(.71,.39,.0))
    p.box(.0,.0,.0,.411,.068,1.012,pine,WOOD)
    for i in range(16):p.box(.0,.042,-.339+.047*i,.343,.016,.023,'ba9262',WOOD)
    p.start()
    for j in range(5):oval(p,(x+.011*j,.241+j*.027,z+.005),(.311,.081,.237),pick([blue,'d4ddce','9cbbbf']),FABRIC,n=8,h=4,rough=.216)
    # The pulley wheel has gone. Nobody winds the rope back up any more.
    x,z=7.963,-3.054
    p.box(x,.096,z,1.097,.21,.721,tile,ROAD)
    lathe(p,x,.197,z,[(.0,.229),(.078,.226),(.087,.139),(.673,.127),(.781,.169),(.892,.176),(.911,.124),(.796,.114)],pump,METAL)
    p.pipe([(x,.76,z),(x-.318,.754,z-.061),(x-.378,.709,z-.078),(x-.391,.649,z-.078)],.053,pump,METAL,9)
    p.rod((x-.287,.97,z),(x+.916,1.398,z),.032,pine,WOOD)
    p.rod((x-.287,.97,z),(x,.691,z),.021,slate,METAL)
    p.box(x+.153,1.017,z,.097,.291,.046,pump,METAL)
    p.finish()

def gosling(n,x,z):
    p=Part('Down'+str(n))
    shade=['dab85a','b49452','d5bc72'][n]
    oval(p,(0,.144,-.013),(.071,.077,.131),shade,n=10,h=6)
    oval(p,(0,.176,.068),(.049,.093,.054),'e4d19a',rot=(.216,0,0),n=8,h=6)
    oval(p,(0,.244,.097),(.061,.061,.068),shade,n=10,h=6)
    for s in [-1,1]:
        oval(p,(s*.049,.253,.129),(.008,.011,.01),dark,n=8,h=5)
        oval(p,(s*.053,.16,-.033),(.032,.051,.079),'ead48c',rot=(.211,0,0))
        p.rod((s*.023,.098,.0),(s*.026,.018,.009),.009,'bb6b27',PAINT,6)
        p.slab(s*.026,.023,.031,.032,.019,.071,'cb7f3f',PAINT,.012,.004)
    oval(p,(.0,.235,.177),(.033,.014,.041),'c47a3d',n=7,h=4)
    p.finish((x,.018,z))

def dozing():
    # Not a palette swap of Huang: curled spine and one flat ear on a forepaw.
    fur='e0d4ac'
    cream='ece2c8'
    tawny='b9a886'
    p=Part('LeftPaw')
    oval(p,(.0,.19,.0),(.411,.145,.223),cream,FABRIC,rot=(.0,-.132,.0),n=16,h=9,rough=.023)
    oval(p,(.279,.185,.08),(.197,.14,.207),fur,FABRIC,n=12,h=6)
    oval(p,(.313,.11,.221),(.125,.095,.177),cream,FABRIC,n=12,h=7)
    p.pipe([(.397,.134,.108),(.454,.093,.282),(.342,.092,.414),(.16,.082,.428),(.039,.06,.346)],[.049,.067,.076,.063,.011],fur,FABRIC,10)
    for s in [-1,1]:
        x=-.224+.122*s
        oval(p,(x,.134,.164),(.074,.087,.155),fur,FABRIC,n=11,h=7)
        oval(p,(x,.083,.289),(.057,.052,.146),cream,FABRIC,n=11,h=5)
        for j in range(3):oval(p,(x+(j-1)*.029,.058,.407),(.018,.026,.042),cream,n=8,h=4)
    p.finish((5.228,.017,-8.963))
    p=Part('HalfAsleep')
    oval(p,(0,.071,.0),(.167,.146,.148),cream,FABRIC,n=16,h=9)
    oval(p,(.0,.007,.142),(.094,.063,.112),fur,FABRIC,n=13,h=8)
    oval(p,(.0,.036,.209),(.044,.027,.039),'40352e',n=10,h=5)
    for s in [-1,1]:
        oval(p,(s*.084,.086,.112),(.018,.019,.019),'483528',n=10,h=6)
        oval(p,(s*.079,.091,.129),(.005,.004,.004),pale,n=7,h=4)
        a=.7 if s==1 else -.17
        oval(p,(s*.136,.169-a*.107,.0),(.073,.131,.063),tawny,FABRIC,(.18,.0,s*(-.29+a)),12,8)
        oval(p,(s*.144,.188-a*.107,.029),(.038,.089,.039),'b7876f',FABRIC,(.046,.0,s*(-.28+a)),9,6)
    p.finish((4.991,.18,-8.719))
    p=Part('HangingCollar')
    p.rod((4.752,.0,-9.748),(4.837,.959,-9.772),.041,pine,WOOD)
    p.pipe([(4.833,.887,-9.769),(4.967,.732,-9.639),(5.001,.501,-9.677),(4.996,.396,-9.668)],.01,cord,WOOD)
    # A repaired fishing pole propped against the fork in the tree.
    p.pipe([(5.148,.032,-10.251),(5.049,1.461,-9.958),(4.457,1.725,-8.133),(3.971,1.462,-6.727)],
           [.027,.019,.011,.004],'96784c',WOOD,7)
    wire(p,(4.832,.88,-9.772),(4.457,1.724,-8.135),.13,.004)
    wire(p,(3.971,1.462,-6.727),(3.801,.061,-6.025),.006,.003)
    oval(p,(3.801,.095,-6.025),(.018,.079,.018),'c26245',PAINT,n=9,h=6)
    p.rod((4.996,.397,-9.668),(4.996,.356,-9.668),.029,'bd8543',METAL,10,.043)
    p.finish()

if __name__=='__main__':
    clear()
    alley()
    channel()
    woods()
    sidebeds()
    dozing()
    for s in [-1,1]:child(s)
    minnow()
    goose()
    for i in range(3):gosling(i,.414+.238*i,4.867-i*.261)
    output('WaterLane08',(-1.252,1.092,-2.168),(1.692,.876,-6.663))
