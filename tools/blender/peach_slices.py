"""Table under the grapevine. Bowls, fruit and spoons are separate movable
pieces. The origin of a peach is the centre of its cut face, in metres.
"""
from forms import *
from north_window import lathe,brass_ring
from seeds import oval
from random import Random
rng=Random(1959)
u,pick=rng.uniform,rng.choice
iron='54554c'
elm='835137'
handle='687278'
lip='244569'
cream='e3d9bc'
salt='d6cea6'
sugar='c99741'

def slice_of_peach(index,where,angle):
    p=Part('Fruit'+str(index))
    p.start((0.,.0,.0),angle)
    # The flat cut face and the smaller hollow left by the kernel have
    # different colours. A blush clings to the narrow end of the peach.
    rows=15;bands=14
    pts=[];faces=[];tones=[]
    colour=['f49e19','f5b329','ee8e17','f2a31c','e1a02a','e68d11','efba36'][index]
    for i in range(rows):
        a=(i/(rows-1)-.5)*2.872
        f=.119+.881*cos(a)
        x=.056*sin(a)
        for j in range(bands):
            b=tau*j/bands
            y=sin(b)*.027*f
            z=.023*f*cos(b)+.014*cos(a*1.8)
            if y>0:y=y*.304-.005*max(0.,cos(a*2.0))*(1+cos(b))
            pts.append((x,y,z))
            if not i: continue
            c=(i-1)*bands+j;d=(i-1)*bands+(j+1)%bands
            faces.append((c,c+bands,d+bands,d))
            if j in (2,3,4,5):
                tint='c96522' if i>9 and j==2 else 'ffca55' if j==5 else 'ffb637' if i<7 else 'ffc047'
            else:tint='d47916' if i==13 else colour
            tones.append(linear(tint))
    faces.extend([tuple(range(bands-1,-1,-1)),tuple(range(len(pts)-bands,len(pts)))])
    p.add(pts,faces,colour,PAINT,True)
    p.shades[:len(tones)]=tones
    for j in range(4):
        x=-.022+.015*j
        p.rod((x,.004,.011),(x+.005,.006,.004),.0016,'f8ab36' if index!=5 else 'd57c1e',PAINT,4,.0005)
    p.finish(where)

def spoon(name,x,y,z,mirror):
    p=Part(name)
    p.start((.0,.0,.0),mirror*.54)
    # Short one has a flower on the handle, long one used to stir tea.
    length=.204 if mirror==-1 else .247
    a=[(0,.0,.0),(.0,.006,.024),(.0,.009,.037),(.0,.022,.05),(.0,.05,.102),(.0,.074,length)]
    p.pipe(a,.006,handle,METAL)
    p.slab(.0,.062,(length+.104)*.5,.02,.004,length-.088,'acb0a5',METAL,.009,.001,(-.022/(length-.083),0,0))
    oval(p,(0,.0,-.006),(.025,.009,.034),'aeb9b7',METAL,n=15,h=5)
    oval(p,(.0,.004,-.005),(.02,.006,.03),'737f84',METAL,n=15,h=5)
    oval(p,(.0,.074,length),(.013,.003,.014),'aaada7',METAL,n=10,h=4)
    if mirror==-1:
        for i in range(6):
            oval(p,(.006*cos(i*tau/6),.0765,length+.006*sin(i*tau/6)),(.0026,.0009,.0027),'565e5a',METAL,n=6,h=3)
    p.finish((x,y,z))

def blue_rim(p,x,z,i):
    # Rings of chipped enamel, a small transfer, and a still surface of syrup.
    lathe(p,x,0,z,[(0,.001),(0,.084),(.007,.084),(.017,.094),(.031,.113),(.063,.144),(.099,.158),(.103,.159),(.11,.154),(.099,.15),(.061,.139),(.039,.115),(.023,.092),(.012,.079),(.012,.001)],cream if not i else 'd5d6bd',PAINT,42)
    brass_ring(p,(x,.106,z),.157,.0056,lip if not i else '245457',METAL,42)
    brass_ring(p,(x,.094,z),.157,.0017,'473c37',METAL,42)
    brass_ring(p,(x,.021,z),.102,.0019,lip,METAL,32)
    for k in range(7):
        a=.726+k*1.032+i
        oval(p,(x+.157*cos(a),.11,z+.157*sin(a)),(.008,.0028,.004),pick(['443a39','bcae8f']),METAL,-a,n=6,h=4)
    for k in range(3):
        a=.275+k*2.1+i
        for j in range(6):
            t=tau*j/6
            b=a+.089*sin(t);r=.139+.008*cos(t)
            oval(p,(x+r*sin(b),.056+.011*cos(t),z+r*cos(b)),(.008,.007,.005),'b14d38' if not i else '477f75',PAINT,b,n=8,h=4)
        oval(p,(x+.142*sin(a),.058,z+.142*cos(a)),(.006,.007,.005),'d3a538',PAINT,a,n=7,h=4)
    lathe(p,x,0,z,[(.043,.001),(.043,.116),(.072,.144),(.079,.143),(.075,.123),(.075,.001)],'cf9b47',PAINT,38)
    for j in range(9):
        a=u(.0,tau)
        oval(p,(x+.133*sin(a),.077,z+.133*cos(a)),(.006,.0012,.0031),'e7c475',PAINT,a,n=6,h=4)

def jar():
    p=Part('Preserves')
    lathe(p,0,0,0,[(0,.001),(.002,.079),(.013,.085),(.176,.084),(.19,.074),(.197,.062),(.216,.062),(.222,.063),(.224,.058),(.209,.057),(.194,.057),(.167,.079),(.014,.078),(.015,.001)],'a6ae83',PAINT,38)
    for h,r in [(.013,.084),(.036,.084),(.14,.084),(.174,.083),(.211,.064),(.217,.064),(.221,.063)]:
        brass_ring(p,(0,h,0),r,.0026,'ced0ae',PAINT,34)
    lathe(p,0,0,0,[(.036,.085),(.143,.085)],'ecd491',PAPER,35)
    for h,c,w in [(.036,'ad3e26',.01),(.046,'8b2f1f',.0025),(.135,'9c331f',.008),(.128,'38604d',.003)]:
        lathe(p,0,0,0,[(h,.0855),(h+w,.0855)],c,PAPER,35)
    for i in [-1,1]:
        a=i*1.11
        p.start((.086*sin(a),.082,.086*cos(a)),a)
        for j in [-1,1]:
            oval(p,(.012*j,-.004,-.001),(.021,.027,.004),'d37618' if j==1 else 'eda221',PAPER,(0.,0.,-.31*j))
            oval(p,(-.019*j,.024,-.002),(.023,.008,.003),'46623b',PAPER,(0.,0.,-.426*j))
    p.start()
    lathe(p,0,0,0,[(.029,.077),(.052,.076),(.052,.001)],'d6ab60',PAINT,26)
    p.finish((1.028,.744,-1.027))
    p=Part('BottleCap')
    lathe(p,.0,.0,.0,[(0,.001),(.0,.069),(.01,.069),(.013,.066),(.004,.066),(.003,.001)],'a83924',METAL,40)
    brass_ring(p,(.0,.011,.0),.067,.002,'c5a352',METAL,36)
    p.finish((1.047,.744,-.833))

def legs(p,w,d,h):
    for i in [-1,1]:
        x=i*w*.374
        for s in [-1,1]:
            z=s*d*.38
            p.rod((x,.023,z),(x+s*.032,h-.047,-z),.018,'31483f',METAL)
            p.rod((x,.0,z),(x,.039,z),.023,'362f2b',METAL)
            p.rod((x+.057,.48*h,0),(x-.046,.48*h,0),.009,'93927d')
        p.rod((-w*.374,.162*h,.248*d*i),(w*.374,.162*h,.248*d*i),.012,'716850',METAL)
        p.rod((-w*.418,h-.047,.378*d*i),(w*.418,h-.047,.378*d*i),.018,'384b42',METAL)

def supper():
    x=1.674;z=-.781;h=.744
    p=Part('SupperTable')
    p.start((x,.0,z))
    legs(p,1.771,1.128,h)
    p.slab(0,h-.024,0,1.771,.045,1.128,elm,WOOD,.046,.006)
    for k in range(8):
        d=-.4935+.141*k
        p.slab(0,h-.004,d,1.764,.008,.140,pick(['906046','88573c','975d3c','9f6740','945c43']),WOOD,.021,.0012)
        for j in range(12):
            a=u(-.812,.813)
            p.box(a,h+.00032,d+u(-.056,.056),u(.032,.139),.00041,.002,pick(['a47854','925939','805033']),WOOD,u(-.027,.027))
    for k in range(9):
        x1=u(-.71,.71);z1=u(-.49,.49)
        for j in range(10):
            a=.48*j
            p.box(x1+.071*sin(a),h+.00065,z1+.071*cos(a),.035,.00051,.003,'745437',WOOD,a)
    p.start((x,h,z))
    for j in range(2):blue_rim(p,(-1 if j==0 else 1)*.302,.0,j)
    for x1,z1,angle,w in [(2.07,.374,-.064,1.11),(1.21,-1.836,.094,.65),(.349,-.956,-1.34,.69)]:
        p.start((x1,0,z1),angle)
        legs(p,w,.33,.411)
        for i in [-1,1]:
            p.slab(0,.397,.081*i,w,.034,.157,'9c6b46' if i==1 else '865537',WOOD,.016,.004)
            for j in [-1,1]:p.rod((w*.393*j,.412,.081*i),(w*.393*j,.416,.081*i),.007,iron)
    p.finish()
    jar()
    for i,(dish,a,b,angle) in enumerate([(-1,-.068,-.034,-1.04),(-1,.049,-.061,-.29),(-1,.004,.041,.43),(1,-.063,.035,1.36),(1,.032,.055,-.35),(1,.056,-.048,-1.25),(1,-.043,-.057,-.46)]):
        slice_of_peach(i,(x+dish*.302+a,h+.089,z+b),angle)
    for s in [-1,1]:spoon('SmallSpoon' if s<0 else 'TeaSpoon',x+s*.371,h+.077,z+.097,s)

def students():
    p=Part('WindowShelf')
    p.start((-2.074,.0,-3.889))
    for x in [-.528,.528]:
        p.box(x,.974,-.031,.044,.215,.056,elm,WOOD)
        p.rod((x,.914,-.052),(x,1.061,.395),.015,'665b42')
        p.box(x,.957,-.233,.046,.181,.445,elm,WOOD)
    p.slab(0,1.071,0,1.297,.038,.869,'85624b',WOOD)
    p.box(.0,1.082,.43,1.221,.016,.008,'aa8a60',WOOD)
    # Schoolbooks, a rubber and a striped pencil used as the bookmark.
    for k in range(5):
        p.start((-2.489+u(-.026,.025),1.09+k*.018,-3.871+u(-.021,.021)),u(-.257,.262))
        p.slab(.0,.009,.0,.219,.018,.287,'dbd3bb',PAPER,.009,.003)
        p.slab(.0,.018,.0,.226,.002,.293,['355452','873f31','596881','636a4e','718f84'][k],PAPER,.005,.0005)
        p.slab(-.109,.009,.0,.009,.02,.292,'494d4d',PAPER,.003,.001)
        if k==4:
            p.box(.0,.0195,-.036,.169,.001,.039,salt,PAPER)
            p.box(.0,.0195,.091,.123,.001,.022,salt,PAPER)
            p.slab(.04,.029,.06,.055,.021,.029,'cdaf87',PAINT,.005,.002,.539)
    p.start((-1.924,1.09,-3.758),.0)
    p.slab(.0,.007,.0,.622,.014,.42,'6b392b',FABRIC,.012,.003)
    for i in [-1,1]:
        x=.151*i
        p.slab(x,.023,.0,.294,.018,.396,'a89372',PAPER,.009,.0017)
        p.slab(x,.034,.0,.294,.004,.392,'c3b397',PAPER,.008,.001)
        p.rod((x+.117*i,.036,-.179),(x+.117*i,.036,.179),.0015,'865940',PAPER)
        for j in [-1,1]:p.rod((x-.117,.036,j*.179),(x+.117,.036,j*.179),.0015,'865940',PAPER)
    for i in range(8):p.pipe([(-.011,.031,.042*i-.161),(-.006,.044,.042*i-.161),(.006,.044,.042*i-.161),(.011,.031,.042*i-.161)],.0025,'66584a',METAL)
    p.rod((.333,.004,-.006),(.426,.004,.147),.004,'4c745c',WOOD,8)
    p.rod((.426,.004,.147),(.433,.004,.159),.004,salt,WOOD,8,.0005)
    p.rod((.333,.004,-.006),(.326,.004,-.017),.0048,'a35b45',WOOD)
    p.finish()
