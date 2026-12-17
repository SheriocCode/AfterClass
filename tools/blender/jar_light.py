"""September. A corrugated tin torch, a repurposed fruit jar and the chalk
that can still be seen in raking light on the ceiling above the six bunks.
See wavering.gdshader for the moving reflection. World units are metres.
"""
from forms import *
from north_window import lathe,brass_ring
from seeds import oval
from random import Random
g=Random(306)
u,pick=g.uniform,g.choice
silver='979d90'
steel='687676'
blank='dfd9bb'
gold='c4842c'
iron='394449'
ink='42534f'
rust='894235'

def glass():
    p=Part('FruitGlass')
    lathe(p,0,.0,0,[(.0,.003),(.0,.079),(.015,.085),(.17,.084),(.19,.077),(.205,.064),(.22,.064),(.224,.059),(.211,.057),(.185,.070),(.162,.078),(.021,.078),(.016,.006)],'94b2a9',PAINT,30)
    p.finish((1.79,.877,.007))
    p=Part('FruitLabel')
    for h,r in [(.014,.084),(.038,.084),(.146,.084),(.174,.083),(.207,.064),(.216,.064),(.222,.063)]:
        brass_ring(p,(0,h,0),r,.0022,'afbaaa',PAINT,32)
    # Most of the paper label has already soaked off. Fingers of old
    # glue on the front and a torn strip of the little red orchard.
    p.start((0,.0,0.),-1.053)
    for j in range(-13,14):
        a=j*.129
        x=.085*sin(a);z=.085*cos(a)
        top=u(.09,.149) if j>6 else u(.102,.115)
        base=u(.036,.074) if j>=0 else u(.018,.042)
        if j<-10:top*=.66
        p.box(x,(base+top)*.5,z,.0114,top-base,.003,'d8c790',PAPER,a)
        if abs(j)<10:p.box(x*1.027,.103,z*1.027,.0115,.006,.002,rust,PAPER,a)
        if j<-1:p.box(x*1.027,.056,z*1.027,.0114,.007,.002,gold,PAPER,a)
    p.start((-.049,.072,.067),-.66)
    oval(p,(0.,0.,0.),(.022,.023,.003),'d58422',PAPER)
    oval(p,(-.012,.025,.001),(.018,.006,.003),'416856',PAPER,(0.,0.,-.371))
    p.finish((1.79,.877,.007))
    p=Part('BottleWater')
    lathe(p,.0,.0,.0,[(0,.001),(.0,.073),(.003,.077),(.084,.077),(.086,.075),(.082,.001)],'718e92',PAINT,28)
    p.finish((1.79,.893,.007))
    p=Part('TinLid')
    lathe(p,0.,0.,0.,[(.0,.001),(.0,.07),(.015,.071),(.016,.067),(.004,.067),(.003,.001)],'9b3c31',METAL,40)
    brass_ring(p,(.0,.013,.0),.069,.002,'ba914f',METAL,36)
    p.finish((2.047,.876,-.137))

def torch():
    p=Part('HeadLamp')
    # Head up along local Y. The pivot is at the face of the glass.
    lathe(p,0,.0,0,[(-.231,.001),(-.231,.023),(-.224,.026),(-.211,.027),(-.21,.024),(-.064,.025),(-.049,.028),(-.029,.042),(-.008,.043),(-.003,.042),(-.001,.039),(-.002,.035),(-.023,.009)],silver,METAL,24)
    for h,r in [(-.223,.027),(-.215,.027),(-.196,.025),(-.109,.025),(-.063,.025),(-.054,.0275),(-.025,.042),(-.014,.043),(-.007,.042)]:
        brass_ring(p,(0,h,0),r,.00194,pick([silver,steel,'566367']),METAL,22)
    for i in range(16):
        a=i*tau/16.
        p.rod((.0255*cos(a),-.193,.0255*sin(a)),(.0255*cos(a),-.113,.0255*sin(a)),.0012,steel,METAL,5)
    lathe(p,0,.0,0,[(-.095,.0255),(-.069,.026)],'965e33',PAINT,24)
    oval(p,(.0,-.013,.0),(.011,.009,.011),'bda968')
    p.box(0,-.085,.027,.018,.036,.007,steel,METAL)
    p.slab(.0,-.089,.032,.011,.02,.006,'893728',PAINT,.002,.001)
    p.pipe([(-.003,-.224,.006),(-.018,-.233,.029),(-.013,-.243,.063),(.019,-.248,.084),(.038,-.241,.061),(.031,-.228,.021),(.0,-.222,.003)],.003,'7a5035',FABRIC,6)
    light=p.finish((1.793,.926,-.747))
    light.rotation_euler[0]=-pi*.5

def residue():
    p=Part('FlakedWhitewash')
    # Hairline cracks and a poorly washed-off badminton mark where a
    # shoe was thrown at a mosquito. Silhouettes are drawn in chalk below.
    for j in range(205):
        x=u(-2.374,2.374);z=u(-3.527,3.527)
        radius=pick([.164,.117,.064,.057,.031,.019])
        a=u(.0,tau)
        p.start((x,3.2553,z),a)
        pts=[]
        for k in range(9):
            b=k*tau/9.
            r=radius*u(.517,1.03)
            pts.append((cos(b)*r,.0,sin(b)*r*.531))
        p.add(pts,[tuple(range(9))],pick(['a3a491','969884','939582','b2b19f','84887e','a29d83','a5a691']),WALL)
    for x,z in [(-2.338,.758),(1.256,1.52),(-1.209,-.931),(-.159,2.113)]:
        p.start((x,3.253,z))
        dx=u(.038,.078);dy=u(-.064,.064)
        p.pipe([(i*dx,.0,i*dy+u(-.036,.036)) for i in range(27)],.0031,'716e68',WALL,4)
    p.finish()

def chalk():
    # Places only a kid on the top bunk would think to put a map.
    # Coordinates are in the ceiling plane (x,z), with +z towards the door.
    for n,(x,z) in enumerate([(-1.093,.52),(-.416,-.379),(.953,.319)]):
        p=Part(['YardShirt','BedBus','BlueWhale'][n])
        def line(coords,r=.008,c='c1bd90'):
            p.pipe([(a,u(-.0015,.0015),b) for a,b in coords],r,c,PAPER,5)
        def loop(a,b,r,n=21,col='d9cdaa'):
            line([(a+r*cos(i*tau/n),b+r*sin(i*tau/n)) for i in range(n+1)],.006,col)
        if n==0:
            line([(-.357,.131),(-.29,.125),(-.158,.088),(.056,.075),(.21,.105),(.327,.168)])
            line([(-.171,.096),(-.178,-.146),(.087,-.159),(.078,.083)])
            line([(-.156,.077),(-.154,-.116),(.065,-.13),(.064,.071)],.0049,'8cafa8')
            line([(.144,.091),(.144,-.052),(.243,-.041),(.234,.115)])
            line([(-.25,.14),(-.244,-.013),(-.313,-.017)])
            for a in [-.145,.066,.157,.205]:line([(a,.137),(a+.005,.055)],.009)
        if n==1:
            line([(-.317,-.092),(-.303,.124),(-.282,.149),(.236,.147),(.306,.081),(.318,-.102),(-.317,-.092)])
            line([(-.293,.011),(.3,.006),(.25,.115),(-.288,.112),(-.293,.011)],.006)
            for a in [-.224,-.134,-.016,.091,.181]:line([(a,.103),(a-.003,.018)],.005)
            for a in [-.201,.21]:loop(a,-.103,.057)
            line([(-.107,.201),(.057,.196),(.002,.157)],.007)
            line([(-.122,-.029),(.127,-.033)],.009,'ae7156')
        if n==2:
            line([(-.357,.12),(-.337,.043),(-.256,-.018),(-.187,.003),(-.053,.088),(.11,.113),(.229,.101),(.312,.062),(.348,.002),(.341,-.093),(.201,-.15),(.093,-.158),(-.037,-.13),(-.141,-.089),(-.237,-.059),(-.341,-.08),(-.398,-.047),(-.352,-.025),(-.313,-.01),(-.35,.063),(-.357,.12)])
            loop(.231,.009,.019,12)
            line([(.243,-.072),(.279,-.077),(.351,-.046)],.006)
            line([(.108,.122),(.106,.178),(.149,.236),(.189,.23)],.006)
            line([(.091,.139),(.073,.187),(.04,.202),(.017,.211)],.006)
            line([(.065,-.06),(-.053,-.134),(-.096,-.182),(.069,-.112)],.006)
        p.finish((x,3.237,z))

def make():
    glass()
    torch()
    residue()
    chalk()
