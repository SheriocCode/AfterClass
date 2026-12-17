"""A kitchen garden on the river side of North Lane's south wall.
Coordinate origin and the ground height are shared with NorthLane06.
Produce, corn-husk ties and wet prints are three-dimensional.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from seeds import *
from winter_room import ring,glaze
from kennel_cloth import cover

olive=['798840','506836','758747','61753a','637d44','779048']
straw=['c0a065','af844e','a88a5d','927747']
cane=['847048','9a783e','826939','94774b']
earth=['6b533e','88664a','72503b','886144','675243']

def arch():
    p=Part('BeanWalk')
    p.box(-7.606,-.088,.711,8.842,.162,2.462,'937856',ROAD)
    # The packed path is bounded by a line of bricks and the river itself.
    for i in range(52):
        x=-11.783+.163*i
        p.box(x,-.032,.437,.166,.064,R(.399,.653),pick(['a68a66','a18b6a','b59a76']),ROAD,R(-.037,.037))
        for j in range(3):
            p.slab(x+R(-.093,.091),.002,R(-.273,.98),R(.019,.047),R(.01,.022),R(.032,.081),pick(earth),ROAD,.009,.003,R(0,pi))
        p.box(x,.055,1.072,.159,.119,.221,pick(['9c674e','804c35','a86a49','8c5b45']),WALL,(R(-.095,.13),R(-.043,.069),R(-.058,.048)))
    p.box(-7.632,.048,1.463,8.71,.155,.653,'644738',ROAD)
    for i in range(235):
        x=R(-11.85,-3.571)
        if abs(x+8.681)<.389:x-=.677
        oval(p,(x,R(.097,.129),R(1.14,1.803)),(R(.047,.127),R(.036,.102),R(.061,.134)),pick(earth),ROAD,0,6,3,.143,False)
    for i in range(8):
        x=-11.751+1.174*i
        p.rod((x,0,1.841),(x+R(-.063,.066),1.167,1.933),.039,pick(cane),WOOD,8,.032)
        for j in range(4):
            a=.286+.179*j
            ring(p,x,a,1.849+a*.061,.038,'867353',.006,WOOD,7)
    for i in range(3):
        p.pipe([(-11.739+.583*j,.311+i*.366-.056*(j%2),1.878+.017*i) for j in range(15)],.016,'756044',WOOD)
    for x in [-11.819,-3.523]:
        for i in range(11):
            z=-.196+i*.191
            p.rod((x,0,z),(x+R(-.035,.076),R(.8,1.113),z+.043),.06,pick(cane),WOOD,7,.044)
        p.rod((x,.47,-.223),(x,.548,1.891),.037,'89633a',WOOD)
    for s in [-1,1]:
        x=-6.293+s*.857
        p.box(x,1.006,-.467,.159,2.043,.151,'654839',WOOD)
        p.box(x,.199,-.494,.27,.418,.279,'745039',WALL)
        for j in range(4):
            p.box(x,.106+j*.095,-.683,.061,.029,.273,'907049',WOOD,.193*s)
    p.box(-6.293,2.142,-.482,1.914,.229,.341,'70523c',WOOD)
    p.box(-6.293,2.267,-.491,1.971,.131,.44,'47382b',WOOD)
    for i in range(5):
        p.box(-7.143,1.004+i*.176,-.142,.115,.083,.697,pick(cane),WOOD,.079)
    # A flattened flour bag hangs from the gate post.
    p.slab(-5.359,.842,-.815,.309,.476,.053,'ac9974',FABRIC,.018,.013,(.08,.076,.067))
    for i in range(4):
        p.box(-5.36,.718+.033*i,-.848,.301,.012,.007,'705445',FABRIC,(.0,.083,.058))
    p.pipe([(-5.466,.996,-.837),(-5.512,1.206,-.786),(-5.392,1.313,-.764),(-5.27,1.029,-.818)],.013,'cbb484',FABRIC)
    p.finish()

def heart(p,x,y,z,d,a,shade):
    c=V((x,y,z))
    m=V((sin(a),0,cos(a)))
    n=V((cos(a),0,-sin(a)))
    points=[c]
    faces=[]
    for i in range(13):
        k=tau*i/13
        r=1.-.68*cos(k)
        tip=.081 if i in (6,7) else .0
        v=c+m*(.43-.38*r*cos(k))*d+n*(sin(k)*.419*d)
        v.y+=d*(.18*cos(k)-.144*r-tip)
        points.append(v)
        if i:faces.append((0,i,i+1))
    faces.append((0,13,1))
    p.add(points,faces,shade,FOLIAGE,True)
    p.rod(c,points[7],.003,'93a25f',FOLIAGE,5,.001)

def trumpet(p,loc,rot,color):
    # Flared, five-lobed bell. Tinted throat with fine star veins.
    p.start(loc,rot)
    vertices=[];faces=[];n=15
    for j,(z,r) in enumerate([(0,.005),(.036,.011),(.053,.026),(.067,.046),(.069,.052)]):
        for i in range(n):
            a=tau*i/n
            radius=r*(1.+.137*cos(5*a))
            vertices.append((radius*sin(a),radius*cos(a),z+.073*r*sin(5*a)))
            if j:
                a0=(j-1)*n+i
                b0=(j-1)*n+(i+1)%n
                faces.append((a0,b0,b0+n,a0+n))
    p.add(vertices,faces,color,FABRIC,True)
    p.rod((0,0,.023),(0,0,.049),.006,'e2d7bd',PAPER,10,.015)
    p.rod((0,0,.05),(0,0,.053),.003,'eed4a5',PAPER)
    for j in range(5):
        a=tau*j/5
        p.pipe([(0,0,.046),(.024*sin(a),.024*cos(a),.055),(.051*sin(a),.051*cos(a),.071)],[.0028,.002,.0006],'d5b7c3',FABRIC,5)
    p.start()

def bindweed():
    p=Part('DayFlowers')
    for k in range(7):
        x=-7.094-.326*k
        z=-.721-.04*(k%2)
        p.rod((x,.019,z),(x+.017,2.311,z-.096),.012,'957955',WOOD,6)
        stem=[]
        for j in range(28):
            a=j*1.093+k*1.24
            y=.119+j*.072
            point=V((x+.039*sin(a),y,z-y*.048+.041*cos(a)))
            stem.append(point)
            q=point+V((.107*sin(a),.043,-.102+.06*cos(a)))
            p.rod(point,q,.004,'6b854d',FOLIAGE,5)
            if j%4 or k%3:
                heart(p,*q,R(.089,.187),pi+R(-1.394,1.28),pick(olive))
            if j%7==k%7 or j in [16,22]:
                trumpet(p,q,(R(.042,.565),pi+R(-.956,.836),R(0,pi)),pick(['7760a3','744d9b','914f98','a4659b','675aaa','99619c']))
        p.pipe(stem,.006,'557342',FOLIAGE,6)
    p.pipe([(-6.884,.638,-.772),(-6.991,1.89,-.816),(-7.213,2.188,-.734),(-6.632,2.23,-.732),(-5.62,2.071,-.724)],.008,'577743',FOLIAGE)
    for i in range(17):
        x=-7.06+i*.084;y=2.089+.065*sin(i*.931)
        heart(p,x,y,-.739,R(.093,.144),pi+R(-.844,1.287),pick(olive))
        if i%3==0:trumpet(p,(x,y,-.812),(.19,pi+.44*sin(i),.156),'86629e')
    p.finish()

def cucumber(p,i):
    # All three hang by a single stem. A twist detaches the chosen one.
    color=['435e32','517c3b','829547'][i]
    height=[.267,.359,.341][i]
    curve=[-.037,.108,-.078][i]
    pts=[]
    for j in range(10):
        t=j/9.
        pts.append(V((t*t*curve,-height*t,.048*sin(t*3.1))))
    p.pipe(pts,[.008,.019,.027,.029,.03,.031,.033,.036,.029,.016],color,PAINT,11)
    oval(p,pts[-1],(.016,.014,.017),color,FOLIAGE,0,9,5)
    for j in range(44):
        k=R(1.,7.923);a=R(.0,tau)
        q=pts[int(k)].lerp(pts[int(k)+1],k%1)
        r=.016+.006*k-.00049*k*k
        oval(p,q+V((cos(a),0,sin(a)))*r,(.0029,.0039,.0029),'a8a658',PAPER,0,5,3)
    if i==0:
        for k in range(5):blade(p,pts[-1],k*tau/5,.009,.022,-.009,-.014,'e4b54c')
    else:p.rod(pts[-1],pts[-1]+V((.004,-.026,.001)),.005,'b57733',WOOD,6,.002)

def red(p,i):
    for n in range(5):
        a=tau*n/5.
        x=.021*sin(a);z=.021*cos(a)
        oval(p,(x,-.091,z),(.061,.073,.063),['bcb454','be452f','c8774a'][i],PAINT,0,11,9,.027)
        blade(p,(0,-.018,0),a,.012,.052,.004,-.02,'5d7736')
    p.rod((0,.0,0),(0,-.024,0),.005,'778f3f',FOLIAGE,6)
    if i==1:
        for k in range(4):
            a=.004*k
            p.rod((a-.031,-.067,-.074),(a-.027,-.071,-.078),.0024,'e1ae70',PAPER,6)

def leaf_ball(p,i):
    # Individual folded leaves. A pale rib forks towards the outer rim.
    s=[.92,1.087,.814][i]
    oval(p,(0,.106*s,0),(.144*s,.148*s,.149*s),'97ad68',FOLIAGE,0,14,9,.065)
    for j in range(18):
        a=j*2.399
        c=V((sin(a),0,cos(a)))
        v=V((cos(a),0,-sin(a)))
        t=j/17.
        pts=[]
        faces=[]
        for k in range(6):
            q=k/5.
            r=sin(q*2.831+.341)*(.138+t*.034)+(.117*(1.-t)**2)*q*q
            y=s*(.009+.244*q+.066*sin(q*2.47)-t*.039*(q**3)-(.11*(1.-t))*(q**2))
            width=sin(pi*q*.97)**.554*.101+.013
            for m in range(7):
                b=m/3.-1.
                pos=c*(r*s-b*b*.014)+v*width*s*b+V((0,y-.023*b*b+.012*cos(4.51*k+2.*m),0))
                pts.append(pos)
                if k and m:
                    o=k*7+m
                    faces.append((o-8,o-1,o,o-7))
        color=pick(['718948','668048','607941','768c4f']) if j<9 else pick(['9ca865','93a65f','829a59'])
        p.add(pts,faces,color,FOLIAGE,True)
        p.pipe([pts[k*7+3]+c*.004 for k in range(5)],[.006,.006,.005,.003,.002],'b2bd7a',FOLIAGE,5)
        if j%2:
            for m in [-2,2]:
                p.rod(pts[17]+c*.004,pts[24+m]+c*.004,.003,'9aab67',FOLIAGE,5,.001)

def crops():
    p=Part('RiverTrellis')
    p.rod((-11.78,1.927,1.438),(-8.261,1.919,1.471),.023,'ac8a54',WOOD,9)
    for s in [-1,1]:
        x=-9.986+1.32*s
        for z in [1.114,1.722]:
            p.rod((x,0,z),(x+.087*s,2.055,1.465),.022,'9f7945',WOOD,8,.017)
    for i,x in enumerate([-9.451,-10.013,-10.696]):
        y=[1.061,1.343,1.126][i]
        p.rod((x,.013,1.571),(x+.012,1.934,1.484),.008,'a08b5b',FABRIC)
        for height in [.513,1.002,1.579,1.904]:ring(p,x,height,1.524,.051,'b3a170',.008,FABRIC,9)
        points=[]
        for j in range(23):
            a=j*1.126+i*.181
            q=V((x+.063*cos(a),.066+j*.083,1.502+.066*sin(a)))
            points.append(q)
            b=q+V((.091*cos(a),R(.029,.127),.07*sin(a)))
            p.rod(q,b,.008,'5d7a3c',FOLIAGE,5)
            heart(p,*b,R(.124,.217),a,pick(olive))
            if j%4==0:
                for k in range(5):blade(p,b,k*tau/5,.012,.046,.017,.026,'eac05a')
                p.pipe([q+V((.167*cos(a)+.033*cos(m*1.042),m*.006,.029*sin(m*1.042))) for m in range(14)],.0028,'799941',FOLIAGE,5)
        p.pipe(points,.009,'59733a',FOLIAGE,6)
        p.pipe([(x+.016,y+.039,1.474),(x-.027,y+.061,1.211),(x,y,1.068)],.009,'7b9547',FOLIAGE,6)
        h=Part('Curl'+str(i));cucumber(h,i);h.finish((x,y,1.067))
    for i,x in enumerate([-6.717,-7.336,-7.901]):
        y=[.574,.837,.669][i]
        p.rod((x,.0,1.583),(x+.06,1.289,1.629),.02,'927446',WOOD,7)
        p.pipe([(x,.106,1.402),(x+.068,.724,1.422),(x,1.043,1.56),(x+.063,1.184,1.681)],.014,'647f3b',FOLIAGE,7)
        for j in range(12):
            a=j*2.391
            q=V((x,.234+.079*j,1.491))
            n=q+V((.312*cos(a),R(.054,.213),.218*sin(a)))
            p.rod(q,n,.007,'5a7734',FOLIAGE,6,.004)
            for k in range(6):
                m=q.lerp(n,.337+k*.131)
                blade(p,m,a+.987*(1-2*(k%2)),.041,.117,.036,.052-.023*(k%2),pick(olive))
            if j in (4,7,8):
                p.rod(n,n-V((0,.07,0)),.004,'567432',FOLIAGE,5)
                oval(p,n-V((0,.102,0)),(.049,.049,.049),pick(['98a34e','c17142','b8ab50']),PAINT,0,10,7)
        p.pipe([(x+.061,y+.049,1.446),(x,y+.089,1.218),(x,y,1.051)],.007,'577436',FOLIAGE)
        h=Part('LoveApple'+str(i));red(h,i);h.finish((x,y,1.051))
        leaf=Part('Shade'+str(i))
        leaf.rod((0,0,0),(.086,-.162,-.172),.005,'698047',FOLIAGE)
        for j in range(5):
            blade(leaf,(j*.019,-.04*j,-.036*j),-.59+(-1 if j%2 else 1)*1.427,.051,.156,.01,-.101,pick(olive))
        leaf.finish((x-.043,y+.117,1.063))
    for i,x in enumerate([-4.084,-4.629,-5.181]):
        z=1.386+.054*(i%2)
        for j in range(8):
            a=j*tau/8.+i*.47
            blade(p,(x,.146,z),a,.121,.309,.073,.122,pick(['5e7c3e','69814a','5b7746']))
        h=Part('Wrapped'+str(i))
        leaf_ball(h,i)
        h.finish((x,.136,z))
    p.finish()

def pack_basket():
    p=Part('WillowBasket')
    p.start((-8.681,.093,1.266))
    glaze(p,0,0,0,[(0,.207),(.139,.31),(.242,.338),(.238,.324),(.011,.191)],'976435',WOOD,25)
    for i in range(16):
        ring(p,0,.012+.016*i,0,.226+.087*min(1,i*.096)+.033*i/16,pick(straw),.009,WOOD,29)
    ring(p,0,.248,0,.347,'835531',.017,WOOD,33)
    for j in range(22):
        a=tau*j/22
        p.pipe([(.211*cos(a),.017,.211*sin(a)),(.315*cos(a),.142,.315*sin(a)),(.349*cos(a),.242,.349*sin(a))],.009,'9a753e',WOOD,6)
    for j in range(3):
        z=.197+j*.009
        p.pipe([(-.241,.222,z),(-.233,.439,z),(-.116,.541,z),(.028,.569,z),(.218,.483,z),(.284,.211,z)],.012,'a7834d',WOOD)
    # Flat slats, pages from a school notebook and the torn edge.
    p.rod((0,.002,0),(0,.023,0),.216,'936037',WOOD,24)
    for k in range(5):
        p.box((k-2)*.081,.026,0,.079,.012,.298-.037*abs(2-k),'aa794d',WOOD)
    p.slab(.0,.051,.006,.314,.018,.291,'c8b996',PAPER,.004,.003,-.113)
    for k in range(8):p.box(.0,.061,-.095+.028*k,.231,.002,.002,'7a7d75',PAPER,-.085)
    for k in range(15):
        p.box(-.103+.014*k,.062,.014*int(k/3)-.057,.01,.002,.012,'595962',PAPER,-.071)
    # Folded paper wrapping and a rubber band.
    p.slab(-.142,.066,-.036,.175,.039,.177,'c7b896',PAPER,.012,.007,(.016,-.135,.247))
    p.box(-.124,.088,-.056,.12,.013,.086,'e2d4b7',PAPER,(.015,.195,.134))
    ring(p,.079,.054,-.023,.073,'844933',.0035,FABRIC,18)
    p.finish()
    p=Part('Handkerchief')
    p.slab(0,.0,.0,.197,.017,.161,'838f9e',FABRIC,.015,.004)
    for i in range(4):p.box(-.056+i*.017,.01,0,.006,.003,.156,'c5c5b9',FABRIC)
    p.finish((-8.541,.328,1.166))
    p=Part('BrownPacket')
    for j in range(3):
        p.slab(0,.009*j,0,.174,.009,.134,'c1b595',PAPER,.004,.002,j*.053)
    p.box(.0,.028,.0,.019,.005,.146,'9b5130',FABRIC)
    p.finish((-8.554,.334,1.217))

def boxes():
    p=Part('EggNest')
    p.start((-3.383,.013,-2.024),-.061)
    # A crate with the front slat removed for the old dog.
    p.box(0,.033,0,.914,.072,.799,'77492e',WOOD)
    for j in range(4):
        for s in [-1,1]:p.box(s*.426,.149+.134*j,0,.065,.113,.764,'905a39',WOOD)
        p.box(0,.147+.134*j,.358,.862,.115,.047,'855335',WOOD)
    for i in range(8):p.box(0,.648,-.334+i*.099,.964,.052,.098,pick(['8a5a36','765034','86542f']),WOOD)
    for j in range(85):
        p.rod((R(-.314,.303),R(.057,.129),R(-.248,.249)),(R(-.348,.341),R(.056,.127),R(-.228,.294)),.007,pick(straw),FOLIAGE,5)
    p.box(0,.132,-.351,.873,.106,.041,'80603d',WOOD)
    p.start((-3.383,.132,-2.024),pi-.061)
    cover(p,True)
    p.start((-3.383,.013,-2.024),-.061)
    oval(p,(.031,.214,-.172),(.037,.051,.039),'d4b899',PAINT,(.871,.0,.055),12,9)
    p.box(.011,.681,-.125,.554,.021,.281,'807558',FABRIC,(.012,.021,.054))
    ring(p,-.079,.706,-.124,.097,'483633',.009,FABRIC,20)
    for j in range(4):
        p.box(-.144+j*.038,.719,-.136,.022,.009,.019,'9a7b50',METAL)
    p.start()
    # Two tins on fruit crates, each with a hole for the thread.
    p.start((-11.462,0.,.237))
    p.box(0,.271,0,.506,.527,.512,'8d5935',WOOD)
    for i in range(5):p.box(-.211+.105*i,.537,.0,.095,.026,.508,'ab7a54',WOOD)
    p.start()
    p.finish()
    p=Part('TelephoneLine')
    p.start((-11.462,0.,.237))
    p.pipe([(-.136,.558,0),(-.163,.561,-.137),(-.178,.557,-.236),(-.133,.423,-.271),(.048,.359,-.277),(.121,.524,-.268),(.139,.557,-.218),(.112,.557,.013)],.004,'685636',FABRIC,7)
    for j in range(3):ring(p,.128,.557+j*.003,-.144,.056+j*.008,'917444',.0028,FABRIC,19)
    p.finish()
    for i in range(2):
        h=Part('PeachTin'+str(i))
        glaze(h,0,0,0,[(0,.084),(.168,.087),(.169,.081),(.006,.079)],'958e7f',METAL,24)
        ring(h,0,.169,0,.086,'a3856a',.004)
        ring(h,0,.006,0,.086,'887355',.004)
        for k in [1,2,3,13,14,15]:
            ring(h,0,.01*k,0,.086,'8f8574',.0013)
        for k in range(2):ring(h,0,.007,0,.041+k*.013,'746455',.002,METAL,19)
        h.rod((0,-.002,0),(0,.012,0),.007,'403325',METAL,8)
        h.pipe([(.0,.003,.0),(.0,.016,.008),(.015,.018,.017),(.022,.014,.006),(.006,.017,.0),(.003,.014,-.03)],.0032,'87775e',FABRIC,7)
        tint=['9f3f29','6a7755'][i]
        # Printed paper peels at one side, with a peach on the unlettered half.
        for j in range(31):
            a=tau*(j-4)/32.
            y=.039 if j<29 else .049+.019*(j-29)
            h.start((.087*sin(a),0,.087*cos(a)),a)
            h.box(0,(y+.134)*.5,.0,.0178,.134-y,.002,'b8a174',PAPER)
            h.box(0,(y+.129)*.5,.001,.0179,.128-y,.002,tint,PAPER)
            h.box(0,.128,.002,.0179,.002,.001,'e6cb89',PAPER)
        h.start()
        for s in [-1,1]:oval(h,(.072,.083,.042+s*.011),(.009,.029,.022),'dd9938',PAPER,(.12*s,-.446,.0),10,6)
        h.slab(.071,.112,.042,.019,.009,.022,'556433',PAPER,.003,.002,.3)
        h.finish((-11.578+i*.221,.554,.237))

def main():
    clear()
    rng.seed(2001072906)
    arch()
    bindweed()
    crops()
    pack_basket()
    boxes()
    output('Garden08',(-6.347,1.521,-1.678),(-6.702,1.144,1.271))

if __name__=='__main__':main()
