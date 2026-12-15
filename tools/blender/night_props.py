"""Exam bags, cupboard glass, thermos flasks and a senior building reader."""
from forms import *
import random
rng=random.Random(729)
pick=rng.choice
u=rng.uniform
edge='bab595'; brown='854e2e'; chestnut='693719'; iron='515b59'; dark='262d32'
cream='ece0b9'; blue='56828b'; maroon='992f31'; steel='a6aaa2'
def pen(p,x,y,z,a,c):
    p.rod((x,y,z),(x+.142*sin(a),y,z-.142*cos(a)),.0061,c,METAL,8)
    p.rod((x,y,z),(x+.021*sin(a),y,z-.021*cos(a)),.0065,'4d5f60',METAL,8)
    p.rod((x+.119*sin(a),y,z-.119*cos(a)),(x+.137*sin(a),y,z-.137*cos(a)),.0065,steel,METAL,8)
def admit(q):
    q.slab(0,.014,0,.154,.004,.091,'f1e3c3',PAPER,.003,.0005)
    q.box(-.056,.016,.004,.034,.001,.038,'677d94',PAPER)
    q.box(0,.017,-.03,.145,.001,.003,'82352b',PAPER)
    q.box(.007,.017,-.036,.066,.001,.004,'772c24',PAPER)
    for i in range(5):
        q.box(.018,.017,-.018+.012*i,.087,.001,.002,'636767',PAPER)
        q.box(.017,.017,-.015+.012*i,.099,.001,.0005,'74918f',PAPER)
    q.rod((-.038,.017,.021),(-.038,.018,.021),.01,'ad3c34',PAPER,12)
    q.rod((-.038,.018,.021),(-.038,.019,.021),.008,'dac4a4',PAPER,12)
    q.box(-.038,.019,.021,.011,.001,.002,'ad3c35',PAPER)
def pencilbag(q):
    q.slab(0,.0,.0,.251,.016,.177,'d7d0aa',FABRIC,.015,.003)
    for s in [-1,1]:q.box(.121*s,.006,.0,.006,.008,.172,blue)
    q.box(0,.007,-.082,.249,.012,.012,'458ba2')
    for j in range(26):q.box(-.118+.009*j,.011,-.081,.002,.003,.011,edge)
    q.slab(.104,.013,-.079,.028,.005,.014,steel,METAL,.004,.001)
    q.slab(-.028,.011,-.023,.123,.002,.064,'faf0cd',PAPER,.004,.0006)
    q.box(.01,.012,.048,.167,.005,.029,'97bbe4',METAL,(0,.107,0))
    for k in range(14):q.box(-.051+k*.009,.015,.035-k*.001,.00065,.001,.009 if k%5 else .016,dark)
    q.slab(.079,.02,-.015,.036,.025,.06,'c85839',FABRIC,.003,.0009)
    q.box(.079,.032,-.016,.032,.002,.036,'efeacc')
    pen(q,-.066,.02,.02,1.638,'3c3940')
def packets():
    q=Part("Packets")
    q.slab(0,.818,-10.324,3.236,.097,1.114,'a67643',WOOD,.067,.012)
    for x in [-1.379,1.379]:
        for k in [-1,1]:
            q.box(x,.386,-10.324+k*.386,.091,.772,.083,brown,WOOD)
            q.box(x,.04,-10.324+k*.386,.112,.087,.102,iron,METAL)
        q.box(x,.273,-10.324,.078,.091,.846,chestnut,WOOD)
    q.box(.0,.673,-10.324,2.749,.222,.06,chestnut,WOOD)
    # Stacks of semi-opaque pencil cases with a green and a blue zip.
    for x,z,n in [(-1.293,-10.51,4),(-.981,-10.479,7),(-.674,-10.378,3),(.86,-10.636,2),(1.245,-10.47,6),(1.171,-10.143,4)]:
        for i in range(n):
            q.start((x+u(-.017,.018),.878+i*.026,z+u(-.021,.024)),u(-.136,.122))
            if i==n-1:pencilbag(q)
            else:
                q.slab(0,.001,0,.251,.026,.177,'beb591',FABRIC,.014,.004)
                q.box(0,.0,.081,.249,.013,.014,pick(['459393','4b788b','91744a']))
    q.start((-.88,.869,-10.017),-.35)
    admit(q)
    q.start((-.78,.892,-10.057),.28)
    admit(q)
    q.start()
    # Home room registration clipboard.
    q.slab(.559,.881,-10.241,.373,.027,.469,'693a26',WOOD,.021,.006)
    q.slab(.559,.897,-10.241,.321,.006,.427,'e4dab8',PAPER,.004,.002)
    for j in range(18):
        q.box(.559,.901,-10.373+j*.019,.298,.0009,.0009,'6b8276',PAPER)
    for i in range(5):q.box(.414+i*.073,.901,-10.211,.0007,.001,.321,'737f61')
    q.box(.557,.904,-10.451,.162,.015,.026,iron,METAL)
    q.box(.557,.921,-10.457,.11,.011,.027,steel,METAL)
    pen(q,.804,.878,-10.116,-.21,'243668')
    # Individual allocation marker with folded-back card.
    for i in [-1,1]:
        q.box(-.163,.948,-10.638+i*.022,.301,.166,.005,'ded2ae',PAPER,(-i*.267,0,0))
    q.box(-.134,.869,-10.241,.581,.004,.481,'5a816e',FABRIC)
    q.start((-.31,.878,-10.129),.22)
    admit(q)
    q.finish()
    q=Part("MyBundle")
    pencilbag(q)
    q.finish((-.044,.888,-10.297))
def reader():
    q=Part("CardMachine")
    x=-.981;z=10.276
    q.start((x,0,z),pi)
    q.slab(0,.047,0,.555,.094,.596,'535c56',METAL,.067,.009)
    q.slab(0,.551,0,.396,.958,.324,'889592',METAL,.052,.014)
    q.slab(0,.96,0,.418,.115,.361,iron,METAL,.046,.007)
    q.slab(0,1.184,0,.489,.368,.428,'3d5250',METAL,.059,.01)
    q.slab(0,1.17,.199,.427,.074,.31,'233233',METAL,.035,.007,(pi/2,0,0))
    q.box(0,1.227,.237,.343,.114,.005,'214d49',METAL)
    q.box(0,1.088,.238,.238,.016,.007,'121417')
    # Metal card throat & key lever of a retired factory time clock.
    q.box(0,1.369,.008,.427,.017,.35,'96865e',METAL)
    q.box(0,1.382,.011,.165,.009,.074,'2b2823')
    q.box(0,1.388,.019,.122,.003,.018,'131415')
    for i in [-1,1]:
        q.box(.071*i,1.415,.016,.014,.082,.071,steel,METAL)
        q.rod((i*.171,1.17,.21),(i*.171,1.17,.242),.019,'84745b',METAL,10)
    q.box(0,1.409,-.005,.121,.059,.014,'514d48',METAL)
    q.box(.149,1.426,0,.057,.093,.062,iron,METAL)
    q.rod((.157,1.469,.0),(.201,1.482,.192),.012,'8d6741',METAL,8)
    q.rod((.201,1.482,.192),(.223,1.491,.256),.024,'26211b',PAINT,9)
    for i in range(16):q.box(-.14+.019*i,.934,.185,.009,.051,.011,'253436')
    q.box(0,.696,.168,.249,.278,.019,'9a372d',PAINT)
    q.box(0,.694,.179,.239,.259,.002,cream,PAPER)
    for s in [-1,1]:
        q.box(s*.108,1.029,.237,.037,.015,.005,'ff7759' if s==-1 else '80ffbc',LAMP)
        q.pipe([(s*.194,.023,.022),(s*.304,.023,-.092),(s*.334,.023,-.267),(s*.515,.023,-.644),(s*.716,.023,-.814)],.014,dark)
    q.finish()
    q=Part("CardPass")
    q.slab(0,0,0,.109,.008,.165,'557670',FABRIC,.009,.002)
    q.slab(0,.004,0,.097,.001,.132,'d9d6b7',PAPER,.004,.0004)
    q.box(0,.0048,.046,.096,.0007,.038,'28716b')
    q.rod((-.029,.004,-.01),(-.029,.006,-.01),.012,'a23c29',PAINT,10)
    for i in range(4):
        q.box(.013,.0051,-.047+i*.009,.043,.0006,.001,'7d7363',PAPER)
        for s in [-1,1]:q.rod((s*.046,.004,-.059+.011*i),(s*.046,.0056,-.059+.011*i),.0025,'725442',PAPER,7)
    q.finish()
def extras():
    q=Part("AlongTheRail")
    for x,z in [(-1.548,5.714),(-1.376,-7.652),(-1.492,-2.926),(1.531,6.18),(1.566,-5.345)]:
        q.start((x,0,z))
        q.rod((0,.06,0),(0,.612,0),.213,'975c44',WALL,12,.301)
        q.rod((0,.569,0),(0,.682,0),.327,'ab7051',WALL,12,.334)
        q.rod((0,.682,0),(0,.688,0),.289,'514537',ROAD,12)
        for i in range(10):
            a=i*2.399
            pts=[]
            x0=u(.058,.254)
            b=V((x0*cos(a),.68,x0*sin(a)))
            tip=b+V((.168*cos(a),u(.374,.968),.168*sin(a)))
            q.rod(b,tip,.006,'5e814e',FOLIAGE,5,.002)
            for j in range(7):
                t=.114+j*.133
                alpha=a+.31+j*2.3857
                p=b.lerp(tip,t)
                v=V((cos(alpha),0,sin(alpha)))
                y=v*u(.14,.272)+V((0,u(-.068,.178),0))
                w=V((sin(alpha),0,-cos(alpha)))*u(.024,.068)
                m=p+.57*y+V((0,.054,0))
                q.add([p,m+w,p+y,m-w,m+V((0,.019,0))],[(0,1,4),(1,2,4),(4,2,3),(0,4,3)],pick(['466146','486633','496644','879344','4c7060']),FOLIAGE)
    # Water station with a tray, a hose and Thermos flasks.
    q.start((-1.367,0,2.44),pi*.5)
    q.slab(0,.55,0,1.414,1.1,.628,'6f8381',METAL,.071,.014)
    q.box(0,1.392,-.174,1.382,.61,.264,'a8aea4',METAL)
    q.box(0,.943,.346,1.347,.165,.411,'424e53',METAL)
    q.box(0,1.047,.275,1.271,.04,.484,'738074',METAL)
    for k in range(31):q.box(-.597+k*.0396,1.069,.29,.017,.004,.341,'2e4446',METAL)
    for x in [-.453,0,.453]:
        q.pipe([(x,1.382,-.05),(x,1.382,.176),(x,1.282,.176)],.02,'a4baaf')
        q.box(x,1.421,.112,.046,.057,.119,maroon,METAL)
    q.box(0,1.556,-.026,.633,.121,.056,'24424a',METAL)
    q.box(.127,1.559,.009,.284,.072,.02,'b7451f',LAMP)
    for i in range(3):
        x=-2.146+.338*i
        for a,b,r,c in [(0,.107,.097,dark),(.1,.414,.098,['29676d','983727','dfba76'][i]),(.412,.466,.073,'8c9a83'),(.45,.512,.056,brown)]:
            q.rod((x,a,0),(x,b,0),r,c,PAINT,12)
        q.pipe([(x,.394,.067),(x,.394,.142),(x,.177,.142),(x,.14,.073)],.014,cream)
    # A yellow sports bib and four safety pins taped to the classroom pane.
    q.start((1.872,1.83,1.469),-pi*.5)
    q.slab(0,0,0,.324,.012,.231,'c6a44d',FABRIC,.012,.002,(pi*.5,0,0))
    for x in [-.129,.129]:
        for h in [-.092,.092]:
            q.rod((x-.013,h,.011),(x+.015,h+.012,.011),.002,steel,METAL,5)
            q.box(x+.012,h+.011,.012,.006,.007,.008,steel,METAL)
    q.finish()
