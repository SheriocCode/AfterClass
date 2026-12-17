"""The old stable through the eyes of a five year old. Godot metres.
Model at floor level. Keep the egg, body, neck, feet and the dog's eyelids
as separate local pivots for the live interaction. No captured backgrounds.
"""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import brass_ring,lathe

rng=Random(9283)
pick,u=rng.choice,rng.uniform
elm=['755338','745137','68472f','6d4b38','7d5c42','8a6542']
clay=['9c7150','8d664b','7b5742','936444','a5764d','90674b']
hay=['cf9f52','996d39','bc9347','d1ae5d','b68e50','e1bd73','efe4a1']
straw='b38548'
bark='513c2a'
old='533823'
iron='463832'
moss='4f6a61'

def splint(p,x,y,z,a,long=.23,r=.004,c=None):
    dy=u(.006,.024)
    p.start((x,y,z),a)
    p.pipe([(-long*.52,.006,0),(-.018,dy,0),(long*.21,.49*dy,-.003),(long*.49,.002,.016)],
        [r*.65,r,r,r*.38],c or pick(hay),FOLIAGE,4)
    p.start()

def shell():
    p=Part('OldStable')
    # Back wall, mortar, fallen mud plaster and rare courses of blue brick.
    p.box(.0,-.071,.0,6.94,.142,7.57,'937150',ROAD)
    p.box(.0,1.53,-1.51,5.85,3.15,.21,'906c51',WALL)
    for course in range(18):
        x=-2.98-.172*(course%2)
        bottom=.137*course
        while x<2.9:
            w=u(.294,.462)
            c=pick(clay) if course>1 else pick(['655955','63574d','695549','646056'])
            p.box(x+w*.5,bottom+.066,-1.424+u(0,.009),w-.008,.13,.143,c,WALL,(u(-.013,.013),0,u(-.013,.013)))
            x+=w
    for x in [-2.37,-.956,.69,2.17]:
        p.rod((x,-.028,-1.23),(x+.019,2.84,-1.19),.095,pick(elm),WOOD,11,.076)
        p.rod((x,-.03,-1.23),(x,.216,-1.23),.137,'695947',WALL,8,.123)
        p.rod((x,1.54,-1.23),(x+.623,2.211,-1.23),.058,old,WOOD,6)
    for y in [.358,1.262,2.213]:
        p.box(-.54,y,-1.154,3.24,.089,.092,old,WOOD,(0,.008,.016))
    # The yard light gets in through alternate planks and the open stall.
    p.box(-2.42,1.28,.8,.218,2.75,4.42,'805d4a',WALL)
    for x in [2.362]:
        for z in [-1.03,1.73,3.14]:
            p.rod((x,0,z),(x,2.64,z+.041),.096,old,WOOD,9,.084)
        for y in [.72,1.76,2.32]:
            p.box(x+.054,y,.68,.117,.107,4.44,old,WOOD)
        for i in range(21):
            z=i*.211-1.32
            if 2<=i<=7:continue
            p.box(x,1.22,z,.081,2.47,u(.151,.201),pick(elm),WOOD,(u(-.024,.021),0,0))
        p.box(x,.164,-.384,.091,.319,1.36,'643d25',WOOD)
        p.box(x,2.216,-.384,.091,.516,1.36,'83553c',WOOD)
    for i in range(9):
        p.box(-.022,2.51,-1.23+i*.533,5.02,.119,.144,pick(elm),WOOD)
    p.box(.0,2.651,.7,5.22,.112,4.62,bark,WOOD)
    # Patches of dust on the packed earth. No decals or photograph textures.
    for i in range(411):
        x,z=u(-2.21,2.25),u(-1.2,2.42)
        if i%3==0:
            oval(p,(x,-.004,z),(u(.006,.047),u(.006,.016),u(.006,.027)),pick(['5f4833','b79061','775640','785337']),ROAD,u(0,tau),6,3,.22,False)
        else:splint(p,x,.0,z,u(0,tau),u(.046,.244),.0022)
    p.finish()

def manger():
    p=Part('Bridle')
    # Hollow trough stands on two crumbling piers and still has the iron rings.
    for x in [-1.665,-.365]:
        for k in range(3):
            p.box(x,.061+.121*k,-.792,.267,.116,.47,pick(clay),WALL,u(-.074,.064))
    for side in [-1,1]:
        p.box(-1.06,.507,-.774+side*.219,1.962,.381,.066,pick(elm),WOOD,(side*.29,0,.014))
        p.box(-1.06,.675,-.774+side*.27,1.986,.061,.101,'966b46',WOOD,(0,.0,.014))
        p.box(-1.06+.92*side,.507,-.77,.059,.388,.538,pick(elm),WOOD)
        for x in [-1.805,-.317]:
            p.box(x,.506,-.487,.058,.399,.047,'583c29',WOOD,(.29,0,.014))
            for t in [-1,1]:p.rod((x,.509+t*.126,-.476+t*.038),(x,.509+t*.126,-.443+t*.038),.013,iron,METAL)
    p.box(-1.06,.347,-.774,1.886,.081,.373,old,WOOD)
    for x in [-1.58,-.566]:
        p.rod((x,.633,-.541),(x,.633,-.361),.014,iron,METAL)
        p.pipe([(x+.071*cos(tau*k/22),.562+.071*sin(tau*k/22),-.386) for k in range(22)],.011,'563e31',METAL,7,True)
    for k in range(4):
        p.pipe([(-1.58+.086*cos(tau*j/24),.349+.235*sin(tau*j/24),-.323+k*.017+.06*cos(tau*j/24)) for j in range(24)],.012,'b48d59',FABRIC,6,True)
    p.pipe([(-1.532,.576,-.386),(-1.59,.426,-.34),(-1.61,.257,-.269),(-1.651,.079,-.144),(-1.631,.013,-.004),(-1.506,.009,.033),(-1.443,.013,.105)],.014,'c19a63',FABRIC,7)
    for j in range(157):
        x=u(-1.932,-.197)
        splint(p,x,.646+u(-.06,.088),u(-.987,-.535),u(0,tau),u(.158,.49),.006)
    for j in range(66):
        x=u(-1.846,-.267)
        p.pipe([(x,.658,-.638),(x+.073,u(.681,.78),-.501),(x+u(-.031,.087),u(.527,.741),u(-.477,-.375))],[.004,.005,.002],pick(hay),FOLIAGE,4)
    for k in range(6):
        a=u(-.6,.48)
        x,z=.278+.107*(k%3),-1.024+u(-.094,.122)
        h=1.279-.29*(k//3)+u(-.072,.092)
        p.pipe([(x,1.317,-1.168),(x,.137+h,z),(x,h,z)],.006,'947441',FABRIC,5)
        oval(p,(x,h,z),(.053,.136,.053),pick(['c98735','b88236','d39032']),FOLIAGE,(.134,a,a*.42),11,6)
        for j in range(5):
            t=tau*j/5
            p.rod((x,h+.078,z),(x+.096*cos(t),h+.193+u(-.047,.023),z+.085*sin(t)),.022,pick(hay),FOLIAGE,4,.002)
    p.finish()

def nesting():
    p=Part('Winnow')
    p.start((-.43,.013,.139))
    wicker='916534'
    lathe(p,0,0,0,[(0,.005),(0,.206),(.009,.21),(.093,.305),(.101,.297),(.059,.242),(.051,.004)],wicker,WOOD,34)
    for j in range(9):
        y=.013+j*.011
        r=.203+y*1.012
        p.pipe([((r+.007*cos(a*17))*sin(a),y,(r+.007*cos(a*17))*cos(a)) for a in (i*tau/68 for i in range(68))],.0059,pick(['98612f','ab8049','875b32']),WOOD,5,True)
    for j in range(34):
        a=tau*j/34
        p.rod((.217*sin(a),.004,.217*cos(a)),(.312*sin(a),.106,.312*cos(a)),.008,'ac844d',WOOD,5)
    brass_ring(p,(0,.106,0),.308,.013,'c59d60',WOOD,41)
    brass_ring(p,(0,.12,0),.301,.008,'815632',WOOD,41)
    p.start()
    for i in range(187):
        a=u(0,tau)
        r=u(.039,.307)
        splint(p,-.43+sin(a)*r,.052+r*.223+u(-.011,.013),.139+cos(a)*r,-a+u(-.52,.52),u(.086,.21),.0036)
    for i in range(125):
        a=u(0,tau)
        r=u(.253,.713)
        splint(p,-.43+sin(a)*r,.002,.139+cos(a)*r,u(-3,3),u(.089,.314),.0032)
    p.finish()
    # Slightly pear shaped, a dry spot of mud on one shoulder.
    p=Part('LittleSun')
    lathe(p,0,0,0,[(-.04,.0001),(-.038,.0102),(-.034,.0165),(-.027,.022),(-.019,.025),(-.01,.0267),(.0,.0263),(.014,.0238),(.024,.0198),(.032,.0144),(.037,.0073),(.0385,.0001)],'f4d1a2',PAPER,32)
    for k in range(42):
        a=u(-1.04,-.15)
        y=u(-.011,.017)
        s=u(.00022,.00141) if k>4 else .0021
        r=.0266-3.76*(y+.005)**2
        oval(p,(r*sin(a),y,r*cos(a)),(s,s*.826,s*.418),pick(['957452','7d5736','674229','bc8856']),ROAD,(0,a,.191),6,4)
    p.finish((-.414,.107,.148))
    p=Part('Rice')
    oval(p,(0,.0034,0),(.0051,.0041,.0124),'f8e3b9',PAPER,(.064,.24,.1),9,5)
    p.finish()

def hen():
    # One old partridge-coloured hen. Wing-root ochres fade into bottle-green
    # secondaries. Head pecks independently; both legs touch down in alternation.
    buff='a94e25'
    dark='442c23'
    p=Part('Chestnut')
    oval(p,(0,.235,-.018),(.179,.15,.237),'7d3823',FABRIC,(.136,0,0),21,10)
    oval(p,(0,.18,.014),(.139,.106,.179),'d78338',FABRIC,(.214,0,0),15,7)
    for s in [-1,1]:
        oval(p,(s*.126,.229,-.089),(.062,.117,.199),buff,FABRIC,(.083,0,0),16,9)
        for i in range(8):
            y=.177+i*.0136
            x=s*(.176-.024*(i-4)**2*.058)
            a=.197+i*.016
            oval(p,(x,y,-.169-i*.005),(.015,.029,.132),pick(['703421','442721','683121','49402c']),FABRIC,(a,-s*.276,-.021),10,5)
            oval(p,(x*1.023,y+.024,-.091-i*.002),(.019,.029,.091),pick(['b15723','87351a','bf692a']),FABRIC,(a,-s*.276,0),9,4)
        oval(p,(s*.069,.147,.002),(.056,.092,.069),'8b4422',FABRIC,(-.139,0,0),11,7)
        for i in range(8):
            oval(p,(s*.173,.245+.029*(i%2),-.121+.023*i),(.023,.043,.029),pick(['b86327','b15222','9e4223']),FABRIC,(.23,.07,-.014),10,6)
    p.finish()
    p=Part('Sickles')
    for i in range(-5,6):
        k=abs(i)
        x=i*.018
        w=.157-.009*k
        tint=['252b28','344237','46352a','312724','3a2b25','6f3e29'][k]
        oval(p,(x,.098-.018*k,-.088),(.026,.057,w),tint,FABRIC,(.788-.117*k,x*2.1,0),11,7)
        p.rod((x*.76,.027,-.018),(x*1.47,.181-.028*k,-.183),.0048,'6e5839',FABRIC,5,.001)
    p.finish()
    p=Part('Hackle')
    oval(p,(0,.081,.031),(.117,.153,.112),'b95823',FABRIC,(.436,0,0),14,8)
    for i in range(29):
        a=i*tau/29
        x,z=.096*cos(a),.035+.093*sin(a)
        oval(p,(x,.058,z),(.018,.099,.018),pick(['e4973e','bd6728','d0812f','a04822']),FABRIC,(.31-.37*sin(a),0,.366*cos(a)),7,5)
        p.rod((x*1.314,-.009,.005+(z-.035)*1.364),(x,.076,z),.0057,pick(['79361a','9e4421','873b1e']),FABRIC,5,.0011)
    p.finish()
    p=Part('Comb')
    oval(p,(0,.007,0),(.069,.076,.086),'cb7029',FABRIC,(.164,0,0),16,8)
    oval(p,(0,.061,-.004),(.019,.029,.079),'ae2f21',FABRIC,(.079,0,0),13,6)
    for k in range(5):
        p.rod((0,.069,-.066+k*.028),(0,.102+.022*sin(pi*k/4),-.079+k*.028),.0184,'c5361f',FABRIC,7,.0046)
    for s in [-1,1]:
        oval(p,(s*.047,-.004,.025),(.029,.044,.052),'c94029',FABRIC,(.09,0,0),10,6)
        oval(p,(s*.046,-.021,.0),(.021,.017,.024),'f6bd60',FABRIC,0,9,5)
        oval(p,(s*.067,.017,.038),(.012,.013,.015),'faac39',PAINT,0,11,6)
        oval(p,(s*.076,.017,.04),(.0059,.0089,.0084),'211919',PAINT,0,11,6)
        oval(p,(s*.081,.021,.044),(.0022,.0022,.0023),'fff2cb',PAPER,0,6,4)
        oval(p,(s*.02,-.051,.054),(.016,.037,.019),'ad291e',FABRIC,(-.11,.04,s*.111),11,6)
    p.rod((0,.004,.052),(0,-.012,.129),.024,'efac3f',PAINT,8,.002)
    p.rod((0,-.018,.058),(0,-.016,.119),.018,'b96227',PAINT,7,.002)
    p.finish()
    for sign,suffix in [(-1,'Left'),(1,'Right')]:
        p=Part('Claw'+suffix)
        p.rod((0,.162,.018),(0,.092,-.026),.016,'b76126',PAINT,7,.012)
        p.rod((0,.094,-.023),(0,.016,0),.011,'cc7c30',PAINT,6,.009)
        for i in range(6):
            a=i*.011
            p.rod((0,.024+a,-a*.272),(0,.028+a,-a*.272),.011,'e9a353',PAINT,6)
        for x,z in [(.03,.052),(.0,.078),(-.03,.049),(0,-.034)]:
            p.rod((0,.014,0),(x,.006,z),.008,'c87a31',PAINT,7,.004)
            p.rod((x,.007,z),(x*1.16,.004,z*1.124),.004,'f0d28c',PAINT,6,.0008)
        p.finish()

def white():
    # The sleeping dog isn't an animation pasted on the kennel. The back
    # breathes, the nearer ear twitches and the eyes open when the egg arrives.
    p=Part('Box')
    p.start((1.012,.011,-.635),-.165)
    p.box(.0,.033,0,.914,.072,.799,'77492e',WOOD)
    for j in range(4):
        for s in [-1,1]:p.box(s*.426,.149+.134*j,0,.065,.113,.764,pick(elm),WOOD)
        p.box(.0,.147+.134*j,-.358,.862,.115,.047,'855335',WOOD)
    for i in range(6):p.box(.0,.648,-.334+i*.099,.964,.052,.098,pick(elm),WOOD)
    p.box(.0,.11,.351,.873,.078,.041,'9a6941',WOOD)
    for s in [-1,1]:
        p.box(s*.42,.362,.377,.068,.612,.059,'935f42',WOOD)
        for j in range(4):
            p.rod((s*.42,.149+.134*j,.391),(s*.42,.149+.134*j,.412),.011,iron,METAL,7,.01)
    p.finish()
    p=Part('BlueQuilt')
    from kennel_cloth import cover
    cover(p)
    p.finish()
    p=Part('Curled')
    ivory='e7d8b9'
    shadow='cabc9d'
    oval(p,(0,.0,0),(.289,.119,.167),ivory,FABRIC,(.015,.078,-.054),18,10)
    oval(p,(.161,-.019,.041),(.121,.103,.169),shadow,FABRIC,(.0,-.361,.086),13,8)
    oval(p,(.164,.009,.042),(.125,.092,.171),ivory,FABRIC,(.0,-.361,.086),13,8)
    p.pipe([(.239,.013,.026),(.286,.028,.118),(.283,.029,.219),(.183,.017,.218),(.119,-.016,.189),(.046,-.039,.211)],[.044,.051,.052,.048,.034,.006],'eadcbe',FABRIC,10)
    for j in range(9):
        a=j*.332
        p.rod((.282,.042,.11+j*.013),(.312+.023*sin(a),.042+.028*cos(a),.137+j*.011),.02,ivory,FABRIC,6,.0025)
    p.finish()
    p=Part('Snout')
    oval(p,(0,.0,0),(.123,.112,.116),ivory,FABRIC,(-.037,.0,.164),16,9)
    oval(p,(0,-.03,.059),(.118,.09,.089),'f7e4bc',FABRIC,0,14,9)
    oval(p,(0,-.056,.128),(.059,.048,.071),'fcecc9',FABRIC,(-.061,0,0),14,7)
    oval(p,(0,-.043,.178),(.035,.025,.024),'382b23',PAINT,(.048,0,0),11,7)
    oval(p,(.011,-.033,.197),(.011,.004,.005),'756658',PAINT,0,7,4)
    for s in [-1,1]:
        for k in range(3):
            oval(p,(s*(.041-.006*k),-.062-.005*k,.168+.005*k),(.003,.0027,.003),bark,PAINT,0,7,4)
        oval(p,(s*.062,.032,.094),(.034,.019,.016),'d8c79f',FABRIC,0,9,5)
    p.finish()
    p=Part('Lashes')
    for s in [-1,1]:
        p.pipe([(s*.027,.009,.144),(s*.039,.002,.139),(s*.055,0,.134),(s*.072,.004,.125),(s*.084,.012,.107)],
               [.001,.0047,.005,.0046,.001], '4b342a',FABRIC,7)
    p.finish()
    p=Part('Eyes')
    for s in [-1,1]:
        oval(p,(s*.056,.007,.127),(.018,.018,.017),'33251b',PAINT,0,9,6)
        oval(p,(s*.055,.013,.142),(.004,.004,.004),'fff3d3',PAPER,0,7,4)
    p.finish()
    for s,key in [(-1,'NearEar'),(1,'FarEar')]:
        p=Part(key)
        oval(p,(s*.034,-.038,-.025),(.038,.078,.061),'caba90',FABRIC,(.361,-s*.624,s*.298),13,7)
        oval(p,(s*.026,-.069,.006),(.023,.059,.038),'deb78d',FABRIC,(.346,-s*.624,s*.159),10,7)
        p.finish()
    p=Part('Bridge')
    oval(p,(-.166,.151,.021),(.12,.113,.14),'d2bd98',FABRIC,(-.054,.02,.06),15,9)
    p.finish()
    p=Part('Paws')
    for x in [-.231,-.106]:
        oval(p,(x,.078,.087),(.052,.073,.078),'e3d1ae',FABRIC,(-.46,0,0),11,7)
        oval(p,(x,.041,.176),(.049,.039,.117),'f3e1bc',FABRIC,(.046,-.166,0),10,6)
        for j in range(3):
            oval(p,(x-.046+.024*j,.034,.258),(.015,.021,.035),'f6e7cb',FABRIC,(0,-.094,0),9,5)
    p.finish()

def doorway():
    p=Part('DoorGap')
    for j in range(26):
        x=-2.321+j*.183
        h=u(1.21,1.49)
        if j in [16,17,18]:h=.857+u(-.073,.038)
        p.box(x,h*.5,3.041,.152,h,.042,pick(elm),WOOD,(0,.0,u(-.023,.023)))
    p.box(0,.904,3.014,4.74,.084,.072,bark,WOOD,(0,0,-.034))
    p.finish()

def palm():
    # Millimetres below the centre of the egg. The wrist and palm share
    # a single loft and the thumb rolls a little way with the shell.
    p=Part('Palm')
    skin='b87952'
    rose='d59066'
    crease='995a40'
    nail='d99770'
    def band(x,y,z,rows,c):
        pts=[]
        faces=[]
        for i,(h,a,b,hx,hz) in enumerate(rows):
            for k in range(20):
                u=tau*k/20.
                pts.append((x+hx+a*sin(u),y+h,z+hz+b*cos(u)))
                if i:
                    ix=(i-1)*20+k
                    jx=(i-1)*20+(k+1)%20
                    faces.append((ix,jx,jx+20,ix+20))
        p.add(pts,faces,c,FABRIC,True)
    band(0,0,0,[(-.327,.046,.037,-.116,.058),(-.147,.029,.021,-.043,.007),
        (-.097,.021,.016,-.026,-.003),(-.079,.024,.016,-.018,-.006),
        (-.062,.03,.016,-.009,-.008),(-.044,.037,.016,-.004,-.012),
        (-.023,.033,.012,-.003,-.017),(-.012,.024,.004,-.001,-.021),
        (-.009,.004,.002,0,-.021)],skin)
    # The first fingertip is behind the egg. The others curl around the front.
    def grip(pts,rs,c,r):
        # Round the phalanges without moving the knuckles or finger pads.
        chain=[V(q) for q in [pts[0]]+pts+[pts[-1]]]
        joints=[];sizes=[]
        for j in range(len(pts)-1):
            a,b,d,e=chain[j:j+4]
            for k in range(5):
                t=k/5.
                joints.append(b+.5*t*((d-a)+t*((2*a-5*b+4*d-e)+t*(3*b-3*d+e-a))))
                sizes.append(rs[j]+(rs[j+1]-rs[j])*t)
        p.pipe(joints+[pts[-1]],sizes+[rs[-1]],c,FABRIC,13)
        oval(p,pts[-1],(rs[-1],rs[-1],rs[-1]),c,FABRIC,0,13,7)
        a,b,d=pts[-1]
        if r is not None:
            oval(p,(a,b-.0002,d+rs[-1]*.931),(rs[-1]*.64,rs[-1]*.62,.00091),nail,FABRIC,(.076,.056,r),13,6)
    grip([(.003,-.024,-.023),(.02,-.008,-.019),(.028,.005,-.011),(.027,.019,-.005),(.02,.024,.001)],
        [.011,.009,.0087,.008,.0072],skin,None)
    grip([(.021,-.036,-.015),(.035,-.025,-.002),(.039,-.009,.006),(.032,-.004,.012),(.024,-.005,.016)],
        [.011,.0092,.0085,.0075,.0069],rose,-.62)
    grip([(.022,-.048,-.009),(.037,-.044,-.001),(.039,-.031,.011),(.03,-.023,.019),(.018,-.022,.021)],
        [.011,.0094,.0081,.0076,.0073],rose,-1.19)
    grip([(.016,-.056,-.012),(.031,-.057,.009),(.032,-.047,.016),(.025,-.041,.021),(.013,-.039,.021)],
        [.009,.0087,.0071,.0063,.006],skin,-1.272)
    for j in range(2):
        y=-.084+j*.003
        p.pipe([(-.032,y,.008),(-.022,y-.002,.009),(-.014,y,.008)],[.00016,.00037,.00014],crease,FABRIC,5)
    p.start((-.039,-.134,.006),(-.201,0,-.371))
    band(0,0,0,[(-.19,.058,.044,0,0),(-.018,.043,.034,0,0),(-.009,.042,.034,0,0),(-.004,.03,.022,0,0),
        (.016,.029,.021,0,0),(.019,.026,.019,0,0),(.018,.018,.013,0,0)],'4b716d')
    for j in range(18):
        a=tau*j/18.
        p.rod((.031*sin(a),-.004,.023*cos(a)),(.028*sin(a),.017,.021*cos(a)),.00124,'3e625e',FABRIC,6)
    p.start()
    p.finish()
    p=Part('Thumb')
    grip([(-.025,-.061,-.004),(-.026,-.043,.003),(-.028,-.029,.014),(-.023,-.017,.023),(-.014,-.006,.0285)],
        [.013,.016,.012,.0105,.0094],rose,.57)
    p.pipe([(-.028,-.022,.022),(-.024,-.023,.028),(-.019,-.024,.029)],[.0002,.00048,.00016],crease,FABRIC,5)
    p.finish()

def road():
    p=Part('BesideThePond')
    p.box(.0,-.186,8.263,26,.336,10.71,'a5a670',ROAD)
    for x,y,z in [(2.926,1.624,9.241),(-1.574,1.741,11.672),(.081,1.527,12.119)]:
        p.box(x,y*.5,z,2.435,y,2.55,'b79670',WALL)
        for sign in [-1,1]:
            p.box(x,y+.254,z+sign*.662,2.76,.087,1.506,'666253',WALL,(sign*.362,0,0))
            for j in range(22):
                p.rod((x-1.319+j*.125,y+.498,z),(x-1.319+j*.125,y+.043,z+sign*1.406),.043,'7e7564',WALL,6)
        p.box(x-.758,y+.286,z+.22,.33,1.221,.316,'b19369',WALL)
    for i in range(3):
        for j in range(6):
            oval(p,(-12+j*5.041,-3.738+i*.231,16.+i*6.36),(7.,4.9+u(.0,1.359),4.541),
                ['8a8c69','889481','8c9c94'][i],ROAD,0,15,7,.21,False)
    for x,z in [(-2.67,5.864),(-.071,6.981),(3.886,5.609),(4.541,6.858)]:
        p.rod((x,-.071,z),(x-.035,4.167,z+.31),.099,'705642',WOOD,7,.031)
        for i in range(14):
            a=u(0,tau)
            y=u(2.714,4.879)
            oval(p,(x+.954*cos(a),y,z+.966*sin(a)),(.764,.669,.621),pick(['697b42','869457','aebb59','748e55']),FOLIAGE,a,9,5,.23,False)
    # A bowed washing line, a pair of socks and a much too big vest.
    p.pipe([(-.084+.543*j,2.082-.283*sin(j*pi/8),6.421) for j in range(9)],.013,'7e6851',FABRIC,6)
    for x in [.363,.573]:
        p.box(x,1.839,6.423,.106,.276,.038,'c2bca3',FABRIC,(.031,.0,.134))
        p.box(x+.063,1.728,6.419,.157,.082,.041,'878c74',FABRIC,(-.064,0,.032))
    p.box(3.69,1.628,6.42,.555,.662,.063,'dbcca2',FABRIC)
    for x in [3.498,3.888]:p.box(x,1.955,6.423,.167,.186,.063,'dbcca2',FABRIC)
    for i in range(47):
        x=u(-2.36,-.481)
        z=u(3.27,4.894)
        h=u(1.33,2.486)
        p.rod((x,0,z),(x,h,z),.012,'8e8446',FOLIAGE,6,.007)
        for k in range(6):
            a=(i+.214*k)*3.17
            oval(p,(x+.082*cos(a),h-.244*k,z+.082*sin(a)),(.153,.039,.104),pick(['84823d','537947','947d39']),FOLIAGE,(.613,a,.262),7,4)
    p.finish()


if __name__=='__main__':
    clear()
    shell()
    manger()
    nesting()
    hen()
    white()
    doorway()
    road()
    palm()
    output('OldStable08',(.092,.972,2.277),(.0,.357,.0))
