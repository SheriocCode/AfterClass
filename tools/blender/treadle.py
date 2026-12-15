"""Treadle and flywheel with local pivots. The animated thread passes
under the foot at (-.173, .014, .028) relative to the table surface.
"""
from math import atan2
from forms import *
from seeds import oval

BRASS='bc904e'
GILT='ca9e54'
BONE='d9ceac'
STEEL='9f9d88'
CAST='262927'
BLACK='21282b'
WALNUT='875934'
DARK='583620'
RED='ac4136'
BASE=(-2.448,.756,-2.184)
def loc(x,y,z):
    return (BASE[0]+x,BASE[1]+y,BASE[2]+z)

def hoop(p,x,y,z,r,t,c,n=36):
    p.pipe([(x,y+r*cos(tau*i/n),z+r*sin(tau*i/n)) for i in range(n)],t,c,METAL,8,True)

def painted(p,x,y,z,w,h,c):
    p.pipe([(x+w*sin(tau*i/26),y+h*cos(tau*i/26),z) for i in range(26)],.0012,c,PAINT,5,True)

def decal(p,x,y,z,r):
    for i in range(8):
        a=i*tau/8
        oval(p,(x+.75*r*sin(a),y+.75*r*cos(a),z),(r*.146,r*.407,.0013),GILT,PAINT,(0,0,-a),7,4)
    oval(p,(x,y,z),(r*.465,r*.465,.0014),BRASS,METAL,0,12,5)
    oval(p,(x,y,z+.0011),(r*.317,r*.317,.0013),'91462a',PAINT,0,12,5)

def worktop():
    p=Part('Tabletop')
    p.slab(.0,-.026,.0,1.522,.051,.639,'9c673d',WOOD,.042,.008)
    p.slab(.0,-.041,.0,1.516,.009,.641,'68402b',WOOD,.039,.004)
    for i in [-1.,1.]:
        for j in range(3):
            p.slab(i*.54,-.075-j*.083,0,.283,.081,.488,'6b4228',WOOD,.014,.004)
            p.slab(i*.54,-.075-j*.083,.239,.237,.068,.031,'855435',WOOD,.008,.003)
            p.rod((i*.54,-.075-j*.083,.24),(i*.54,-.075-j*.083,.281),.013,CAST)
            oval(p,(i*.54,-.075-j*.083,.282),(.02,.02,.012),BRASS,METAL,0,9,5)
        p.slab(i*.386,-.01,0,.038,.018,.611,DARK,WOOD)
        for j in [-1,1]:
            p.slab(i*.384,.002,.153*j,.024,.003,.096,'92794a',METAL,.005,.0009)
            p.rod((i*.384,.002,.153*j),(i*.384,.005,.153*j),.004,BLACK)
    p.slab(.0,.003,-.01,.698,.01,.364,'56301c',WOOD,.062,.003)
    p.slab(-.021,.007,.0,.549,.008,.251,CAST,METAL,.046,.002)
    p.slab(-.021,.011,.0,.522,.002,.23,'a06c39',METAL,.037,.0006)
    p.slab(-.021,.012,.0,.513,.002,.221,'1d2525',METAL,.033,.0006)
    p.slab(-.181,.014,.022,.187,.004,.158,'78796f',METAL,.037,.001)
    p.slab(-.166,.016,.026,.053,.002,.085,'494f4e',METAL,.009,.0008)
    for x in [-.184,-.172,-.166,-.161]:
        p.box(x,.018,.034,.002,.001,.047,BLACK)
    for i in range(7):
        x=i*.048-.086
        p.box(x,.015,.074,.022,.001,.003,GILT)
    # ruler imprinted in the varnish
    for k in range(67):
        p.box(.013*k-.241,.001,.258,.0009,.001,.028 if k%5==0 else .012,'5a3d2b',WOOD)
    # enamel tin of buttons with a cloth tomato pincushion
    for i,c in enumerate(['425355','887448','a3956e','40615b']):
        x=.508+i%2*.065;z=.07-(i//2)*.055
        p.rod((x,.0,z),(x,.034,z),.027,c,WOOD,14)
        p.rod((x,.003,z),(x,.03,z),.028,['d7ae70','7e2b23','57615c','a7977e'][i],FABRIC,22)
        p.rod((x,.034,z),(x,.037,z),.022,'b98f5e',WOOD,16)
        p.rod((x,.037,z),(x,.0375,z),.008,BLACK)
    oval(p,(.554,.034,.175),(.062,.041,.049),'882d25',FABRIC,0,16,8)
    for i in range(8):
        a=tau*i/8
        t=(.554+.041*cos(a),.087+.029*abs(sin(2*a)),.174+.033*sin(a))
        p.rod((.554,.028,.175),t,.001,STEEL,METAL,5)
        oval(p,t,(.004,.004,.004),[RED,BONE,BRASS][i%3],METAL,0,7,5)
    # Folded calico and a leather yard tape, discoloured at the folds
    for j in range(3):
        p.slab(-.553,.014+j*.024,-.046,.244,.031,.382,['5f6f6c','a39370','7c493e'][j],FABRIC,.019,.01,.112-j*.069)
    points=[(-.431,.086,.09),(-.446,.088,.063),(-.487,.087,.069),(-.481,.09,.122),(-.467,.062,.241),(-.49,.012,.299),(-.494,-.019,.342),(-.471,-.19,.338)]
    for j in range(len(points)-1):
        x=V((.011,0,0));a=V(points[j]);b=V(points[j+1])
        p.add([a-x,a+x,b+x,b-x],[(0,1,2,3)],'d6ad5f',FABRIC)
        for k in range(5):
            t=a.lerp(b,k/5.)
            p.rod(t-x,t+x*.266,.00075,'50472f',FABRIC,4)
    p.finish(BASE)

def head():
    p=Part("BlackArm")
    # Cross sections follow the curved cast post and the overhanging arm.
    path=[(.156,.009,.069,.074),(.156,.027,.069,.072),(.157,.039,.059,.063),(.161,.092,.053,.057),
          (.160,.134,.049,.052),(.153,.163,.05,.051),(.139,.183,.05,.047),(.118,.201,.047,.046),
          (.09,.21,.043,.045),(.061,.212,.04,.043),(.006,.212,.038,.041),(-.103,.212,.039,.041),
          (-.132,.211,.044,.043),(-.145,.209,.043,.043)]
    n=20;v=[];f=[]
    for j,(x,y,r,t) in enumerate(path):
        x0,y0=path[max(j-1,0)][:2];x1,y1=path[min(j+1,len(path)-1)][:2]
        a=atan2(y1-y0,x1-x0)
        for i in range(n):
            a0=tau*i/n
            v.append((x+sin(a)*r*cos(a0),y-cos(a)*r*cos(a0),t*sin(a0)))
            if j:
                l=(j-1)*n+i;m=(j-1)*n+(i+1)%n
                f.append((l,m,m+n,l+n))
    p.add(v,f,BLACK,METAL,True)
    p.slab(-.174,.19,0,.077,.127,.097,BLACK,METAL,.03,.009)
    p.slab(-.182,.19,.046,.067,.112,.014,'656657',METAL,.018,.005)
    p.rod((-.171,.117,.028),(-.171,.264,.028),.013,STEEL,METAL,15)
    p.rod((-.171,.254,.028),(-.171,.271,.028),.021,'555750',METAL,18)
    for i in range(13):
        a=i*.0038-.205
        p.rod((a,.17,.056),(a,.207,.056),.0008,'ada48c',METAL,4)
    p.rod((-.193,.032,.014),(-.193,.152,.014),.004,STEEL)
    p.pipe([(-.194,.041,.014),(-.194,.036,.024),(-.189,.025,.063),(-.182,.026,.065),(-.181,.029,.048)],.0035,STEEL)
    p.rod((-.131,.183,.009),(-.131,.183,.075),.015,'a79672',METAL,18)
    p.rod((-.131,.183,.058),(-.131,.183,.075),.022,'494441',METAL,18)
    p.rod((-.131,.183,.072),(-.131,.183,.079),.017,'827c67',METAL,18)
    p.rod((-.131,.183,.078),(-.131,.183,.085),.005,CAST)
    decal(p,.139,.17,.051,.022)
    painted(p,.139,.17,.051,.026,.03,GILT)
    for y in [.196,.227]:
        p.rod((-.101,y,.039),(.077,y,.042),.00194,GILT)
    for x in [-.084,-.056,-.028,.0,.028,.056]:decal(p,x,.212,.041,.008)
    p.slab(.135,.081,.056,.052,.087,.009,'7b6446',METAL,.005,.003)
    p.slab(.135,.084,.064,.01,.059,.011,'181d1e',METAL,.004,.002)
    p.rod((.135,.09,.061),(.135,.091,.097),.009,STEEL)
    for i in range(7):p.box(.115,.059+i*.008,.063,.012,.001,.005,STEEL)
    p.rod((.126,.216,0),(.251,.216,0),.031,BLACK,METAL,20)
    p.rod((.114,.222,0),(.114,.334,0),.0038,'b0ac93')
    for h in [.26,.317]:p.rod((.114,h,0),(.114,h+.005,0),.021,'b49663',WOOD,18)
    p.rod((.114,.264,0),(.114,.317,0),.017,RED,FABRIC,18)
    for j in range(10):
        p.rod((.114,.265+j*.005,0),(.114,.267+j*.005,0),.0173,'ba5c43',FABRIC,22)
    p.rod((-.099,.237,0),(-.099,.276,.025),.003,STEEL)
    p.pipe([(.114,.296,.016),(-.099,.274,.025),(-.146,.197,.076),(-.129,.166,.079),(-.111,.185,.069),(-.169,.273,.056),(-.174,.142,.072),(-.173,.04,.028)],.00094,RED,FABRIC,5)
    p.finish(BASE)
    p=Part("SilverPin")
    p.rod((0,0,0),(0,.092,0),.0041,'b5b39a',METAL,14)
    p.rod((0,-.034,0),(0,0,0),.0012,STEEL,METAL,8)
    p.rod((-.017,.011,0),(.008,.011,0),.008,'9d9d84')
    p.finish(loc(-.173,.067,.028))
    p=Part("HandWheel")
    for x in [-.009,0,.009]:
        hoop(p,x,.0,.0,.086,.007,BLACK,44)
    hoop(p,.014,.0,.0,.085,.0036,'b3a389',36)
    p.rod((-.033,0,0),(.027,0,0),.025,CAST,METAL,18)
    p.rod((.026,0,0),(.044,0,0),.019,'786044',METAL,16)
    for i in range(6):
        a=i*tau/6
        p.rod((0,0,0),(0,.083*cos(a),.083*sin(a)),.006,BLACK,METAL,8,.004)
    p.finish(loc(.256,.216,0))

def pedestal():
    p=Part('Skirts')
    for s in [-1,1]:
        x=s*.348
        for j in [-1,1]:
            p.rod((x,-.711,.235*j),(x,-.051,.146*j),.019,CAST,METAL,10,.013)
            p.rod((x,-.711,.234*j),(x,-.711,.056*j),.013,CAST)
            p.rod((x-.021,-.719,.214*j),(x+.019,-.719,.214*j),.036,BLACK,METAL,14)
            p.rod((x,-.351,.191*j),(x,-.077,-.044*j),.009,BLACK)
        for h in [-.171,-.553,-.621]:
            p.rod((x,h,-.204),(x,h,.204),.013,CAST)
        hoop(p,x,-.406,0,.123,.012,BLACK,22)
        for a in range(9):
            b=tau*a/9;p.rod((x,-.403,0),(x,-.403+.13*cos(b),.13*sin(b)),.006,CAST)
    p.rod((-.349,-.434,0),(.348,-.434,0),.02,CAST)
    p.rod((-.349,-.62,.074),(.348,-.62,.074),.012,CAST)
    for j in [-1,1]:
        p.rod((.256,-.388,.166*j),(.256,.216,.084*j),.004,'604431',FABRIC)
    p.finish(BASE)
    p=Part("BeltWheel")
    for i in range(8):
        b=tau*i/8
        p.rod((.0,0,.0),(.0,.166*cos(b),.166*sin(b)),.0065,CAST)
    hoop(p,0.,0.,0.,.166,.014,CAST,44)
    p.rod((-.06,.0,0),(.021,0,0),.03,BLACK)
    p.rod((-.028,0,.094),(-.018,0,0),.01,BLACK)
    p.finish(loc(.256,-.409,0.))
    p=Part("Pedal")
    p.slab(-.076,.0,0,.407,.024,.291,CAST,METAL,.053,.004)
    for i in range(13):
        p.box(-.245+.028*i,.014,0,.007,.008,.246,CAST,METAL)
    p.finish(loc(0.,-.619,.072))

def build():
    worktop()
    head()
    pedestal()
