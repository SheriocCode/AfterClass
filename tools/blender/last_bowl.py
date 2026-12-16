"""January, after the paste and scissors have been put away.
All pieces are in metres in the living room's frame, y up.
"""
from pathlib import Path
from math import sqrt
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import lathe, brass_ring, thermos, cup
from town_strip import table
rng=Random(200101232358)
u,pick=rng.uniform,rng.choice
wine='692d21'
red='923c28'
rust='a04430'
ink='46382f'
pine='895939'
lemon='ead592'
cream='e9dbb9'
dough='dbc69b'
porcelain='e1d9c6'
blue='375570'
night='28292a'
sugar='ebc685'
amber='b87731'
braid='8d6939'
gloss='a5744d'
honey='c18948'
wrappers=['bc5038','b68c36','5b8972','995052','9a6638','803847','667e8b','dfab54']
cloth='8f3630'
D=(-.504,0,.049)
Y=.735
tray=(D[0]-.24,Y+.006,D[2]+.177)
plate=(2.494,.793,.158)

def platework(p,x,y,z,r=.136,deep=.054,c=porcelain,edge=blue):
    lathe(p,x,y,z,[(0,.012),(0,r*.52),(.006,r*.54),(.009,r*.51),
        (deep*.81,r*.931),(deep,r),(deep+.005,r*.961),(deep-.002,r*.941),
        (.017,r*.52),(.013,0)],c,PAINT,24)
    brass_ring(p,(x,y+deep+.002,z),r*.991,.003,edge,PAINT,32)
    brass_ring(p,(x,y+.016,z),r*.48,.0016,edge,PAINT,26)

def wood():
    p=Part("Reunion").start(D)
    for s in [-1,1]:
        for k in [-1,1]:p.rod((s*.447,.004,.391*k),(s*.368,.654,k*.332),.044,'664434',WOOD,9,.061)
        p.rod((-.411,.153,s*.376),(.411,.153,s*.376),.02,'704330',WOOD,8)
        p.box(0,.597,.317*s,.784,.096,.078,'614332',WOOD)
    lathe(p,0,0,0,[(.623,.002),(.641,.742),(.676,.77),(.696,.783),(.718,.786),(.731,.772),(.735,0)],wine,WOOD,54)
    brass_ring(p,(0,.696,0),.778,.011,'a15335',WOOD,57)
    brass_ring(p,(0,.734,0),.708,.006,'a76440',WOOD,48)
    for k in range(75):
        a=u(-pi,pi);r=u(.28,.77)
        p.box(cos(a)*r,.736,sin(a)*r,u(.017,.073),.001,.0016,pick(['8b462b','7a3526','945237']),WOOD,u(-.32,.28))
    # The remaining stew, with the cabbage in the middle, pale tofu below.
    x=.155;z=-.113
    lathe(p,x,Y,z,[(.0,.0),(.008,.111),(.13,.191),(.157,.196),(.164,.191),(.155,.171),(.097,.146)],'4b3125',PAINT,28)
    for s in [-1,1]:
        p.pipe([(x+s*.17,Y+.117,z-.063),(x+s*.232,Y+.122,z-.054),(x+s*.232,Y+.122,z+.067),(x+s*.17,Y+.114,z+.064)],.012,ink)
    p.rod((x,Y+.091,z),(x,Y+.136,z),.164,'b17538',PAINT,26)
    for i in range(45):
        a=u(-pi,pi);r=u(.0,.146)
        p.slab(x+r*sin(a),Y+u(.126,.156),z+r*cos(a),u(.039,.076),u(.018,.039),u(.028,.057),pick(['c67e38','dac078','d6b064','a35a36','aab15c','e7cb7e']),PAINT,.007,.003,(u(-.24,.296),a,u(-.12,.291)),2)
    for i in range(5):
        p.slab(x-.076+.034*i,Y+.19,z-.053+.012*i,.039,.016,.121,'c88862',PAINT,.006,.003,(.098,.365,-.183))
        p.box(x-.088+.034*i,Y+.199,z-.052+.012*i,.011,.004,.116,'dda677',PAINT,(.088,.365,-.143))
    # Peanuts, thin slices of pressed bean curd and the last two pieces of cold meat.
    for k,(x,z) in enumerate([(-.227,-.253),(.187,.289),(.441,.029)]):
        platework(p,x,Y,z,.124,.029)
        for j in range(32 if k==0 else 9):
            a=u(-pi,pi);d=u(.019,.081)
            if k==0:
                oval(p,(x+d*cos(a),Y+.033+.021*u(0,1),z+d*sin(a)),(.011,.01,.02),pick(['b46332','b77139','db9046']),PAINT,a,n=6,h=4)
            else:
                p.slab(x+d*cos(a),Y+.038+j*.002,z+d*sin(a),.083,.011,.031,pick([lemon,cream,sugar]) if k==1 else pick(['c19462','a86140','96583b']),PAINT,.006,.003,(.18*sin(a),a,.15))
    for x,z,a in [(-.558,-.129,.23),(-.018,-.575,-.034),(.438,-.338,-.16),(.536,.254,.1),(.094,.564,.031),(-.303,.527,.671)]:
        platework(p,x,Y,z,.099,.087,porcelain,'475d68')
        brass_ring(p,(x,Y+.073,z),.092,.0024,'335a74',PAINT,22)
        p.rod((x,Y+.03,z),(x,Y+.043,z),.066,pick(['a4663b','d7ae6f','eac391']),PAINT,19)
        for s in [-1,1]:
            offset=V((.014*s,.0,.0))
            at=V((x,Y+.099,z+.013*s))
            axis=V((.147*cos(a),.009,-.147*sin(a)))
            p.rod(at-axis-offset,at+axis,.0047,pine,WOOD,7,.003)
    # Distinct orange and green tumblers. An enamel lid keeps a place for the aunt.
    for x,z,c in [(-.425,-.381,'d39043'),(.206,-.499,'b8c17e'),(-.117,.587,'db8128'),(.356,.421,'cc862f')]:
        lathe(p,x,Y,z,[(0,.002),(0,.032),(.127,.039),(.129,.036),(.019,.031)],'bdab82',PAINT,12)
        brass_ring(p,(x,Y+.125,z),.038,.002,cream)
        p.rod((x,Y+.063,z),(x,Y+.111,z),.036,c,PAINT,12)
    platework(p,-.013,Y,-.327,.078,.03,cream,'566b63')
    p.rod((-.013,Y+.047,-.327),(-.013,Y+.058,-.327),.078,'96afa5',PAINT,16)
    p.rod((-.013,Y+.05,-.327),(-.013,Y+.085,-.327),.023,blue,PAINT,14)
    p.finish()

def sweet(p,i):
    # Centre each item for turning it in the light.
    c=wrappers[i]
    if i==0:
        p.slab(0,0,0,.089,.021,.043,'c47842',PAINT,.008,.002)
        for s in [-1,1]:
            p.slab(0,s*.012,.0,.101,.007,.052,'e1c592',PAINT,.009,.002)
            p.box(s*.031,.017,.0,.002,.001,.043,'cca275',PAPER)
    if i in [1,3,6]:
        p.slab(0,0,0,.062,.038,.034,c,PAPER,.009,.002)
        p.slab(0,.0,.0,.027,.039,.036,cream,PAPER,.004,.002)
        for j in range(3):
            p.slab(-.007+j*.005,.021,0,.002,.001,.02,c,PAPER,.001,.0004)
        for s in [-1,1]:
            p.rod((s*.025,0,0),(s*.036,0,0),.012,c,PAPER,6,.007)
            p.rod((s*.036,0,0),(s*.054,0,.0),.006,c,PAPER,6,.018)
            p.rod((s*.034,0,0),(s*.038,0,.0),.008,lemon,PAPER,6)
    if i==2:
        for k in range(3):
            a=-.022+.021*k
            oval(p,(a,0,0),(.013,.022,.026),['a5793b','d89037','bb5834'][k],PAINT,n=7,h=5,rough=.101)
    if i==4:
        oval(p,(0,0,0),(.031,.031,.03),'a36536',PAINT,n=12,h=7,rough=.079)
        for k in range(29):
            a=k*2.4;y=k/14.-1.
            r=sqrt(max(0.,.985-y*y))
            oval(p,(.031*r*cos(a),y*.03,.031*r*sin(a)),(.0024,.0034,.006),cream,PAPER,a,n=4,h=3)
    if i==5:
        p.rod((0,-.021,0),(0,.018,0),.031,'b5533d',PAINT,9,.028)
        p.rod((0,.016,0),(0,.023,0),.035,'e8b46a',PAPER,8)
        p.rod((0,.022,0),(0,.024,0),.019,'b95242',PAPER,8)
    if i==7:
        for j in [-1,1]:
            oval(p,(.015*j,0,0),(.023,.027,.021),'ba8246',PAINT,n=8,h=4,rough=.12)
        p.rod((-.046,.0,.0),(.043,.0,.0),.006,'714227',WOOD)
        for j in range(7):
            a=tau*j/7.
            p.rod((-.021,.02*sin(a),.02*cos(a)),(.019,.021*sin(a),.02*cos(a)),.0035,'9c6030',WOOD)

def wheel():
    p=Part('FruitBox')
    lathe(p,0,0,0,[(0,.001),(0,.181),(.017,.218),(.072,.234),(.078,.228),(.071,.222),(.014,.214),(.013,.0)],'782d1d',PAINT,40)
    brass_ring(p,(0,.073,0),.229,.006,'b9853c',METAL,40)
    p.rod((0,.013,0),(0,.07,0),.069,'a04429',PAINT,16)
    brass_ring(p,(0,.071,0),.068,.0048,'c48d49',WOOD)
    oval(p,(0,.081,0),(.024,.02,.024),lemon,PAINT)
    for i in range(8):
        a=i*pi/4+pi/8
        p.box(.143*sin(a),.042,.143*cos(a),.006,.063,.16,'975232',WOOD,a)
    p.finish(tray)
    for i in range(8):
        a=i*pi/4
        p=Part('Sweet'+str(i))
        sweet(p,i)
        p.finish((tray[0]+.144*sin(a),tray[1]+.076,tray[2]+.144*cos(a)))
        p=Part('Remains'+str(i))
        if i in [2,4,7]:
            for j in [-1,1]:
                for k in range(2):
                    p.start((.169*sin(a+.173*j)+.016*k,.031,.169*cos(a+.173*j)+.028*k),u(-pi,pi))
                    sweet(p,i)
        else:
            for j in [-1,1]:
                p.start((.176*sin(a+j*.151),.028,.176*cos(a+j*.151)),a-j*.096)
                sweet(p,i)
        p.finish(tray)

def pleat(p,c,broken=False):
    # Taper the belly and let the two ends of the seam curl forward.
    pts=[];faces=[]
    for j in range(13):
        t=(j-6)/6
        y=.002+.005*t*t
        z=.015*t*t-.003
        w=.027*sqrt(1.02-t*t)
        for k in range(10):
            a=k*tau/10.
            pts.append((t*.052,y+w*cos(a)*.776,z+sin(a)*w))
            if j>0:
                k1=(k+1)%10
                v=10*(j-1)
                faces.append((v+k,v+k1,v+10+k1,v+10+k))
    p.add(pts,faces,c,PAINT,True)
    for j in range(10):
        t=(j-4.5)/4.5
        h=.013+.008*(1.-t*t)
        gap=.008 if broken and j in [4,5] else .0
        for s in [-1,1]:
            p.slab(t*.047,h,.014*t*t+.0037*s+gap*s,.012,.024-.009*t*t,.0065,'ecdfb8',PAINT,.0021,.002,
                (-s*.171,.382*t+.16*sin(j*4.1),-t*.124),2)
    if broken:
        oval(p,(0,.023,0),(.011,.007,.008),'805029',PAINT,n=7,h=4,rough=.14)

def hot():
    p=Part('WarmingTable').start((2.509,0,.176))
    table(p,0,0,.916,1.277,.731,'715339','95663d')
    p.slab(0,.735,.017,.902,.012,1.262,'cbb281',FABRIC,.033)
    for s in [-1,1]:
        for i in range(3):p.box(0,.744,.017+s*(.607-i*.013),.902,.004,.006,red,FABRIC)
    platework(p,-.015,.742,-.018,.251,.064)
    for k in range(14):
        a=tau*k/14.
        p.rod((-.015+.218*sin(a),.796,-.018+.218*cos(a)),(-.015+.241*sin(a),.806,-.018+.241*cos(a)),.006,'39576b',PAINT,6)
    platework(p,.141,.743,-.424,.111,.038,cream,'8b342b')
    p.rod((.141,.762,-.424),(.141,.771,-.424),.089,'482521',PAINT,20)
    thermos(p,.291,.745,.461,'973727')
    cup(p,.092,.746,.441,'b1c9bd')
    for j in [-1,1]:
        p.rod((-.399,.751,.08+j*.014),(-.347,.751,.383+j*.01),.005,pine,WOOD,7,.003)
    for j in range(10):
        oval(p,(u(-.305,-.087),.754,u(-.545,-.36)),(.01,.009,.017),pick([cream,lemon,'eadcb7']),PAINT,n=6,h=4)
    for k in range(3):
        x=-.168-.046*k
        p.slab(x,.756+k*.008,.416,.117,.014,.096,'b64532',PAPER,.003,.001,.234*k)
        p.box(x,.766+k*.008,.414,.029,.002,.029,'da983e',PAPER,.721)
    p.finish()
    for i in range(8):
        a=i*pi/4
        p=Part('Pleat'+str(i)).start((0,0,0),a)
        pleat(p,pick(['ded3b0','e1ceab','dfcca2','e4d3ac']),i==5)
        p.finish((plate[0]+.157*sin(a),plate[1],plate[2]+.157*cos(a)))
    p=Part('LuckyCoin')
    p.rod((0,-.002,0),(0,.002,0),.0168,'bf9247',METAL,24)
    brass_ring(p,(0,.002,0),.0143,.0012,'efd492',METAL)
    p.box(0,.0027,0,.0018,.001,.016,cream,METAL,.098)
    p.box(0,.003,.007,.009,.001,.002,lemon,METAL)
    p.finish((plate[0]+.022,plate[1]-.03,plate[2]))
    for j,s in enumerate([-1,1]):
        p=Part('Stick'+str(j))
        p.rod((0,0,0),(0,.197,.219),.00314,'80502e',WOOD,8,.0062)
        for k in range(3):
            h=.714+k*.027
            p.rod((0,.197*h,.219*h),(0,.197*(h+.018),.219*(h+.018)),.00625,'c7a265',WOOD,8)
        p.finish((plate[0]+.019*s,plate[1]+.03,plate[2]-.015))

def shadows():
    p=Part('Sleepless')
    p.start((-.569,0,1.952))
    for i in range(42):
        x=u(-.603,.7)
        z=u(-.557,-.234)
        p.slab(x,.017,z,.013,.005,.028,pick(['85634e','dcc489','837159','a8835c','bf9b58']),PAPER,.003,.0008,u(-pi,pi),1)
    p.start((.137,.0,1.479))
    for i in range(11):
        p.box(u(-.394,.626),.01,u(-.403,.034),.027,.002,.049,pick(['df9b48','ac8946','9a3c21']),PAPER,(.087,u(-pi,pi),0))
    # A packed train lunch next to the seat kept for a late telephone call.
    p.start((1.526,.0,1.643),pi)
    table(p,0,0,.58,.412,.38,'793d25','a2623d')
    p.slab(.0,.409,.0,.302,.062,.169,'8c9994',METAL,.039,.004,.38)
    p.slab(.0,.447,.0,.317,.021,.186,'b6b8a6',METAL,.033,.005,.379)
    p.box(-.047,.459,.009,.04,.009,.184,red,FABRIC,.383)
    p.slab(.038,.464,-.017,.123,.007,.081,lemon,PAPER,.006,.002,.177)
    p.finish()

if __name__=='__main__':
    clear()
    wood()
    wheel()
    hot()
    shadows()
    output("Midnight08",(1.41,1.861,1.324),(-.44,.613,-.119))
