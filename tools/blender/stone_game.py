"""Pitted fruit, the folded coat, and the two distinct kernels on the doorstep."""
from seeds import *

def fruit(name,tone,mark):
    p=Part(name)
    oval(p,(0,0,0),(.052,.055,.049),tone,PAINT,0,13,8,.026)
    p.pipe([(.049*sin(i*.23),.054*cos(i*.23),.003) for i in range(14)],.0016,'a45829',PAINT,5)
    p.rod((0,.049,0),(-.011,.074,.006),.005,'6b5028',WOOD,6,.003)
    if mark==1:blade(p,(-.011,.066,.005),.87,.019,.077,.021,-.008,'5d793d')
    if mark==2:oval(p,(.033,.013,.03),(.008,.02,.014),'894422',PAINT,-.771,7,4)
    p.finish()

def kernel(name,mark):
    p=Part(name)
    oval(p,(0,0,0),(.0159,.0098,.0239),'ab6a3e',WOOD,.0,14,9,.071)
    p.pipe([(.0162*cos(i*tau/21),0,.0241*sin(i*tau/21)) for i in range(21)],.00134,'d09657',WOOD,5,True)
    for s in [-1,1]:
        for i in range(8):
            x=R(.002,.013)*s
            z=R(-.014,.012)
            y=.00993*sqrt(max(.07,1.-(x/.016)**2-(z/.024)**2))
            p.rod((x,y,z),(x*.87,y+.00041,z+.0032),.00077,'714426',WOOD,4)
    # A dab of school ink to tell them apart.
    oval(p,(0,.0093,-.001),(.0079,.00146,.0132),mark,PAINT,-.13,10,4,.062)
    p.rod((-.004,.01086,.002),(.002,.01086,.005),.00124,'f8dbad',PAPER,4)
    p.rod((.002,.01086,.005),(.003,.01086,-.005),.00114,'f8dbad',PAPER,4)
    p.finish()

def grip(side):
    # The wrist pivots around the outside seam. Thumb on top of the hem, four
    # bent fingers underneath. The player's elbows remain outside the close-up.
    p=Part('HoldLeft' if side>0 else 'HoldRight')
    def point(x,y,z):
        return (x,y,z*side)
    skin='d09c73'
    inside='ba815a'
    nail='e0ad8e'
    p.pipe([point(.924,-.471,.082),point(.643,-.402,.149),point(.391,-.192,.146),point(.184,-.076,.104),point(.086,-.043,.058)],[.142,.128,.116,.108,.074],'545a63',FABRIC,14)
    for i in range(2):
        dz=.026*i
        p.pipe([point(.927,-.352,.103+dz),point(.623,-.269,.163+dz),point(.427,-.083,.147+dz),point(.212,.019,.128+dz),point(.172,.029,.102+dz)],.009,'d6caad',FABRIC,7)
    p.rod(point(.182,-.064,.096),point(.111,-.052,.066),.084,'3a4655',FABRIC,17,.067)
    p.rod(point(.129,-.058,.077),point(.032,-.035,.019),.047,skin,PAINT,13,.038)
    oval(p,point(.021,-.018,.024),(.063,.046,.046),skin,PAINT,(.0,-side*.41,.246),16,8,.021)
    oval(p,point(-.019,-.036,.016),(.066,.026,.057),skin,PAINT,.0,15,7,.012)
    for j in range(4):
        x=-.067+.029*j
        y=-.021-.006*j
        z=-.069+abs(j-1.4)*.007
        r=.0147-j*.0006
        p.pipe([point(x,y,.03),point(x-.016,y-.003,z*.26),point(x-.021,y+.006,z*.762),point(x-.017,y+.027,z)],[r*1.12,r,r*.94,r*.86],inside,PAINT,11)
        oval(p,point(x-.017,y+.027,z),(r*.806,r*.967,r*.819),skin,PAINT,.0,9,5,.01)
        p.pipe([point(x,y+.003,.041),point(x-.016,y+.014,.018),point(x-.017,y+.02,.004)],r*.832,skin,PAINT,10)
    p.pipe([point(.059,-.009,.039),point(.021,.017,.016),point(-.038,.022,-.029),point(-.064,.013,-.05)],[.036,.027,.021,.018],skin,PAINT,14)
    oval(p,point(-.065,.013,-.049),(.019,.016,.018),skin,PAINT,.0,12,7,.01)
    oval(p,point(-.058,.029,-.046),(.019,.004,.012),nail,PAINT,(.0,-.54*side,.16),10,5)
    p.finish()

def mug_hand():
    # Right by the handle in the close view. Arm along the left edge, four
    # fingers curling into the loop, index pad visible above the chipped enamel.
    p=Part('PourHand')
    skin='ca9271'
    p.pipe([(.751,-.246,.689),(.514,-.215,.503),(.276,-.138,.273),(.125,-.071,.147),(.067,-.048,.094)],[.129,.119,.102,.086,.069],'46516a',FABRIC,14)
    for a in [0,.03]:
        p.pipe([(.746,-.127,.699+a),(.487,-.107,.521+a),(.269,-.038,.301+a),(.12,.014,.162+a)],.011,'bfbba0',FABRIC,7)
    p.rod((.143,-.071,.155),(.074,-.04,.093),.078,'35414e',FABRIC,14,.062)
    p.rod((.105,-.054,.11),(.017,.0,.027),.046,skin,PAINT,16,.039)
    oval(p,(.009,.0,.031),(.041,.057,.038),skin,PAINT,.249,17,10)
    for j in range(4):
        y=.037-.022*j
        v=.0126-.0005*j
        p.pipe([(-.005,y,.044),(-.032,y,.018),(-.029,y,-.019),(-.011,y,-.029),(.012,y,-.027)],[v*1.451,v*1.086,v,v*.994,v*.934],'c88e68',PAINT,12)
        oval(p,(.014,y,-.023),(.014,v,v*.959),'d99f7b',PAINT,.0,9,5,.01)
    p.pipe([(.025,-.002,.045),(.037,.041,.02),(.019,.061,-.007),(.003,.062,-.044)],[.029,.023,.019,.016],'d39b7c',PAINT,14)
    oval(p,(.006,.059,-.041),(.017,.017,.02),'d6a47d',PAINT,.0,12,6)
    oval(p,(.015,.073,-.041),(.011,.004,.015),'e5b88e',PAINT,(.11,-.16,-.47),10,5)
    p.finish()

def game_objects():
    mug_hand()
    for s in [-1,1]:grip(s)
    p=Part("GardenStep")
    p.start((-19.453,.262,-5.357))
    p.box(0,.089,0,1.109,.17,.686,'83705c',ROAD)
    p.slab(0,.207,0,1.13,.086,.711,'bd9e7b',ROAD,.041,.011)
    for i in range(173):
        x=R(-.526,.522)
        z=R(-.316,.316)
        p.box(x,.2502,z,R(.002,.016),.0005,R(.001,.004),pick(['a98564','baa17c','c5ae8a']),ROAD,R(-.087,.091))
    for i in range(6):
        x,z=pick([(-.514,R(-.29,.29)),(.49,R(-.287,.293))])
        p.box(x,.251,z,.041,.001,.003,'c0b89e',PAPER,.654)
    p.box(.018,.254,-.299,.067,.006,.024,'774033',PAPER,.133)
    p.rod((-.252,.26,-.312),(-.161,.26,-.304),.008,'e2dab4',PAPER)
    # The chalked edge is an old window bead, level enough for two stones.
    for a in [-1.,1.]:
        p.box(.0,.256,a*.305,1.074,.011,.011,'835a3d',WOOD)
        p.box(a*.538,.256,.0,.012,.011,.621,'846347',WOOD)
    # One upside-down soda cap. Its crimped rim is the wall of a tiny well.
    p.rod((-.054,.252,.078),(-.054,.268,.078),.046,'6a4235',METAL,28)
    for i in range(24):
        w=i*tau/24
        p.box(-.054+.046*cos(w),.26,.078+.046*sin(w),.009,.019,.008,'a5793d',METAL,-w)
    p.rod((-.054,.268,.078),(-.054,.271,.078),.039,'bd4924',METAL,24)
    p.rod((-.054,.270,.078),(-.054,.274,.078),.029,'eecc90',METAL,24)
    for i in range(5):
        a=i*tau/5
        p.rod((-.054,.274,.078),(-.054+.023*cos(a),.274,.078+.023*sin(a)),.004,'a4341f',PAINT,6)
    # A house and a chalk yard, as drawn by the younger sister.
    def chalk(seq,color='ead4ad',radius=.0023):
        for i in range(len(seq)-1):
            a=V(seq[i])
            b=V(seq[i+1])
            mid=a.lerp(b,.43)+V((R(-.002,.002),R(-.003,.003)))
            p.pipe([(q.x,.2523,q.y) for q in (a,mid,b)],radius,color,PAPER,5)
    chalk([(.212,-.209),(.318,-.277),(.431,-.213),(.407,-.212),(.41,-.127),(.358,-.136),(.358,-.196),(.308,-.196),(.308,-.14),(.237,-.14),(.239,-.21),(.212,-.209)])
    chalk([(.247,-.211),(.412,-.211)],'96544b')
    chalk([(.251,-.188),(.277,-.188),(.277,-.164),(.251,-.164),(.251,-.188)],radius=.0016)
    chalk([(.321+.119*cos(j*.19),-.046+.119*sin(j*.19)) for j in range(-3,30)],'f9e8c3',.0038)
    chalk([(.297,-.01),(.334,-.009),(.336,.017),(.295,.016),(.297,-.01)],'deca98',.0016)
    chalk([(-.239,-.191),(-.205,-.158),(-.159,-.193)],'835e48')
    chalk([(-.296,-.214),(-.268,-.198),(-.237,-.22)],'835e48')
    for k in range(4):
        u=k*.068-.211
        chalk([(u,.198+R(-.018,.018)),(u+.018,.241),(u+.033,.224)],'606845')
    for j in range(146):
        a=R(.0,tau)
        d=.12+R(-.008,.008)
        p.box(.321+d*cos(a),.251,-.046+d*sin(a),.0021,.0012,.0031,'e6d3ae',PAPER,R(-.0,3.))
    p.finish()
    for i,c in enumerate(['e39633','efac4a','c88032']):
        fruit("SplitGold"+str(i),c,i)
    for i,c in enumerate(['2c5264','ae3c26']):
        kernel("HalfStone"+str(i),c)
    # The spare jacket hangs on a bark hook before being stretched out flat.
    p=Part("SecondJacket")
    p.start((-17.24,1.407,-2.951),.641)
    p.rod((.07,-.117,0),(.16,.367,.087),.033,'735334',WOOD)
    p.box(-.031,.186,.027,.317,.209,.287,'3a4659',FABRIC,(0,.0,.03))
    for s in [-1,1]:
        p.slab(.032,-.141,.104*s,.382,.76,.151,'3a4158',FABRIC,.062,.022,(.14*s,.018,.049))
        p.pipe([(.043,.192,.156*s),(.083,.075,.207*s),(.161,-.134,.251*s),(.169,-.376,.257*s)],[.132,.129,.103,.077],'3f4c63',FABRIC,10)
        for j in range(2):
            p.pipe([(.089+j*.037,.171,.282*s),(.107+j*.04,.061,.328*s),(.169+j*.042,-.148,.344*s),(.184+j*.032,-.351,.326*s)],.012,'d7cdba',FABRIC,5)
        p.rod((.169,-.355,.257*s),(.18,-.448,.258*s),.081,'34364c',FABRIC,9)
    p.finish()
