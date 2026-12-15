"""Bakelite readers, plastic stools, breakfast trays and three dishes for the hall."""
from forms import *
from math import sqrt
import math
polish='c2c9c1'
iron='5d6966'
black='243237'
tile='9ab6a0'
red='ad412e'
def vessel(q,x,y,z,sections,tags,n=24,finish=METAL):
    pts=[];faces=[]
    for h,r in sections:
        pts.extend((x+cos(i*tau/n)*r,y+h,z-sin(i*tau/n)*r) for i in range(n))
    for k in range(len(sections)-1):
        p=pts[n*k:n*k+n*2]
        fs=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
        q.add(p,fs,tags[k%len(tags)],finish,True)
def dinner(q,x,y,z,s=.112,empty=True):
    vessel(q,x,y,z,[(0,s*.517),(.012,s*.561),(.056,s*.926),(.086,s),(.095,s*1.021),(.099,s*.963),(.066,s*.872),(.021,s*.498),(.021,.001)],['565f57','a4afaa','858f89','ced4cc','f1e6cf','818f89','c3c8b8','919d93'],32)
    if empty:q.rod((x,y+.019,z),(x,y+.0213,z),s*.51,'9ca29d',METAL,16)
def flavor(q,rng,key,y=0):
    for i in range(20):
        a=tau*i/20
        r=.081*sqrt(rng.random())
        c=rng.choice((['8c4424','d76e35','e9be78'] if key!=1 else ['956944','dfcb8c'])+['3d692d','789e44','bc502b'])
        q.box(cos(a)*r,y+.0014,-sin(a)*r,rng.uniform(.005,.011),.004,rng.uniform(.004,.017),c,PAINT,a)
def bun(q,x,y,z,c='eacb92',r=.045):
    vessel(q,x,y,z,[(0,r*.81),(.018,r*.95),(.037,r),(.054,r*.872),(.064,r*.674),(.069,r*.398),(.072,.0001)],['e6c391','f4d7ab',c,c,c,c],12,PAINT)
    for i in range(7):
        a=i*tau/7
        q.rod((x+cos(a)*r*.33,y+.067,z+sin(a)*r*.33),(x+cos(a)*r*.768,y+.058,z+sin(a)*r*.768),.0027,'dabd87',PAINT,6)
def cake(q,x,y,z,rng,r=.061):
    vessel(q,x,y,z,[(0,r*.94),(.011,r),(.019,r*.92),(.022,r*.687),(.021,.0003)],['bc7f40','e3a248','e2b061','edbc71'],18,PAINT)
    for i in range(21):
        a=rng.random()*tau
        t=r*sqrt(rng.random())*.91
        q.box(x+cos(a)*t,y+.0225,z+sin(a)*t,rng.uniform(.003,.013),.0028,rng.uniform(.002,.01),rng.choice(['8b4c25','b25d2c','bd7528','e59d37','deb65f']),PAINT,a)
def jar(q,x,y,z,tone):
    vessel(q,x,y,z,[(0,.031),(.011,.041),(.094,.043),(.124,.034),(.154,.025),(.175,.023),(.178,.001)],['552e20','6b3520','68371f','824429',tone,tone],12)
    q.rod((x,y+.033,z),(x,y+.087,z),.044,'e0c08b',PAPER,14)
    q.box(x,y+.064,z+.043,.046,.037,.002,'a43b23',PAPER)
    q.rod((x,y+.159,z),(x+.034,y+.182,z),.009,tone,PAINT,8,.008)
def cabinet_led(q,x):
    q.rod((x,1.,-5.411),(x,1.365,-5.411),.047,iron,METAL,10)
    q.slab(x,1.013,-5.411,.326,.055,.297,'274547',PAINT,.032)
    q.slab(x,1.309,-5.392,.394,.297,.164,'33655f',PAINT,.025,.005)
    q.slab(x,1.311,-5.291,.365,.264,.09,'656e56',METAL,.018,.005)
    q.box(x,1.354,-5.241,.327,.133,.021,'1c2724')
    q.box(x,1.217,-5.252,.254,.086,.049,'a8c8b1')
    q.box(x,1.224,-5.214,.18,.047,.025,'46726a')
    for i in range(4):
        q.rod((x+.081,1.221,-5.199),(x+.081,1.218,-5.19),.0083,'ffc76d',LAMP)
        q.box(x+.112-i*.019,1.129,-5.387,.01,.014,.019,'26312d')
    q.slab(x,1.045,-5.254,.274,.016,.191,'182d2a',PAINT,.021)
    q.slab(x,1.055,-5.254,.23,.009,.154,'d3c9a8',PAINT,.017)
def cabinets(q,x,j,rng):
    q.start((x,0,0))
    q.box(0,.472,-5.748,5.669,.913,.902,tile)
    for i in range(16):
        for k in range(3):
            q.box((i-7.5)*.351,.217+k*.271,-5.291,.345,.265,.021,rng.choice(['d7d5bd','d0d9c2','b9ceb9','d4d1b7']))
    q.box(0,.054,-5.285,5.677,.113,.054,'576b60')
    q.box(0,.914,-5.771,5.68,.134,1.275,iron,METAL)
    q.box(0,.98,-5.728,5.68,.05,1.327,polish,METAL)
    q.box(0,1.008,-5.09,5.672,.019,.061,'e0dbbd',METAL)
    q.box(0,3.77,-5.968,5.68,1.412,.926,'a5bdb0')
    for t in [-2.796,2.796]:
        q.box(t,2.011,-5.896,.075,2.037,.621,'7e9287',METAL)
        q.box(t,2.145,-5.524,.072,1.97,.034,'d4ddc6',METAL)
    for t in [-1.325,1.325]:
        q.box(t,2.365,-5.845,.056,1.444,.086,'adbcac',METAL)
        for i in range(2):q.box(t,1.592+.073*i,-5.873,2.81,.053,.182,polish,METAL)
    q.box(0.,2.733,-5.794,5.5,.931,.427,iron,METAL)
    q.box(0.,2.759,-5.536,5.383,.816,.113,red if j!=1 else '346462')
    for v in [-1,1]:
        q.box(0,2.759+v*.375,-5.466,5.328,.026,.021,'d4b080')
        q.box(v*2.612,2.723,-5.472,.029,.757,.043,'eddba3')
    q.box(-1.943,2.741,-5.418,.987,.586,.113,'e4dfbd')
    q.box(0.,2.217,-5.921,5.617,.158,.341,iron,METAL)
    q.box(0.,2.189,-5.738,5.143,.057,.067,'fff4be',LAMP)
    for i in range(15):
        q.box(-2.5+i*.353,3.631,-5.469,.323,.263,.113,'c2d0bd')
    for k in range(4):
        xc=-1.89+k*1.257
        q.box(xc,1.86,-5.814,1.087,.392,.049,'263939')
        q.box(xc,1.863,-5.788,1.023,.344,.011,'e0d6b0')
        q.box(xc+.294,1.867,-5.778,.015,.303,.009,red)
    q.box(0,.829,-7.025,5.342,.971,.654,'98a89f',METAL)
    q.box(0,1.291,-7.015,5.321,.132,.761,'79857c',METAL)
    q.box(0,2.146,-7.295,5.157,.124,.327,'bee3dc',METAL)
    for i in range(14):
        xc=-2.389+i*.345
        if i%3:
            for it in range(i%4+2):q.rod((xc,2.23+.049*it,-7.288),(xc,2.285+.049*it,-7.288),.074,'899996',METAL,9,.124)
        else:
            q.rod((xc,2.191,-7.271),(xc,2.44,-7.271),.109,'cfb48c',METAL,12)
            q.rod((xc,2.434,-7.271),(xc,2.5,-7.271),.12,'9d3d24',PAINT,12)
    for i in range(6):
        xc=-2.21+i*.894
        q.rod((xc,1.322,-6.943),(xc,1.721,-6.943),.278,'798788',METAL,22,.296)
        q.rod((xc,1.701,-6.943),(xc,1.745,-6.943),.31,polish,METAL,22)
        q.rod((xc,1.745,-6.943),(xc,1.832,-6.943),.299,'abbaaf',METAL,20,.074)
        q.rod((xc,1.83,-6.943),(xc,1.896,-6.943),.052,iron,METAL,10)
    cabinet_led(q,.559)
    for xc in [-2.186,-1.063,.087,1.314,2.235]:
        if xc<-.5 or xc>1.451:
            q.slab(xc,1.082,-5.832,.866,.157,.538,'839090',METAL,.036)
            q.slab(xc,1.153,-5.832,.883,.047,.55,'bfc5b8',METAL,.023)
            q.slab(xc,1.176,-5.832,.806,.03,.489,'a97541',PAINT,.019)
            for i in range(15):
                u=xc-.302+.151*(i%5)
                v=-6.+(i//5)*.16
                if j==2:bun(q,u,1.184,v,r=.061)
                elif j==0:
                    q.rod((u,1.173,v),(u,1.219,v),.07,'e2ad56',PAINT,9,.061)
                    if i%3==0:q.rod((u,1.213,v),(u,1.249,v),.058,'d89443',PAINT,9,.071)
                else:
                    q.box(u,1.199,v,.147,.041,.157,rng.choice(['d4c993','fbe8af','daba8f']),PAINT,.039)
        elif xc<.5:
            q.rod((xc,1.008,-5.843),(xc,1.326,-5.843),.334,'7f8d8b',METAL,24,.371)
            q.rod((xc,1.326,-5.843),(xc,1.357,-5.843),.384,polish,METAL,24)
            q.rod((xc,1.357,-5.843),(xc,1.362,-5.843),.352,'dab26a',METAL,23)
            q.rod((xc-.16,1.343,-5.951),(xc-.4,1.658,-6.026),.014,'9c8f78',METAL,7)
        else:
            for a in range(3):
                for i in range(6+a%2):
                    q.rod((xc-.277+.261*a,1.+i*.05,-5.512),(xc-.277+.261*a,1.123+i*.05,-5.512),.062,'a7b1a6',METAL,15,.118)
    q.box(1.723,.65,-5.263,.998,.346,.047,'28524c')
    q.box(-1.763,.515,-5.221,.65,.478,.036,'e3d093',PAPER)
    q.box(-1.763,.654,-5.198,.611,.123,.027,'a85537',PAPER)
def seating(rng):
    # Asset names are stable because the game instances the inexpensive background kits.
    q=Part("SchoolDining")
    for x in [-.481,.481]:
        q.box(x,.369,0,.072,.746,.061,iron,METAL)
        q.box(x,.321,0,.056,.059,1.664,'516467',METAL)
        q.box(x,.184,0,.47,.038,.048,'a39d88',METAL)
        for j in [-1,1]:
            z=.759*j
            q.rod((x,0,z),(x,.416,z),.038,'6d7b76',METAL,8)
            q.rod((x,0,z),(x,.05,z),.057,'2b3332',PAINT,9)
            q.rod((x,.408,z),(x,.446,z),.174,'2f6868',PAINT,14,.198)
            q.rod((x,.441,z),(x,.465,z),.198,'4a9092',PAINT,14,.178)
            q.rod((x,.465,z),(x,.469,z),.131,'58949d',PAINT,14,.113)
    q.box(0,.43,0,1.066,.047,.046,'7c8880',METAL)
    q.slab(0,.726,0,1.721,.048,.848,iron,METAL,.067,.017)
    q.slab(0,.765,0,1.736,.051,.861,'b2c4b2',METAL,.052,.009)
    q.slab(0,.784,0,1.703,.018,.828,'d3d7bd',PAINT,.052,.003)
    for side in [-1,1]:
        q.box(.721*side,.802,0,.082,.012,.138,'e3cb90',PAPER,.014)
        q.box(.721*side,.812,0,.053,.004,.012,'ad4f31',PAPER,.014)
    q.box(.024,.894,0,.029,.212,.282,'b18b5d',WOOD)
    jar(q,-.135,.802,-.001,'b4492e')
    q.finish()
    q=Part("BlueWall")
    # Reusable transparent isolation dividers (fritted, lit separately in Godot).
    q.box(0,1.034,0,1.524,.452,.009,'a4bbb0')
    q.finish()
    q=Part("DoorFrame")
    q.box(0,1.262,0,1.535,.022,.021,'b0b693',PAINT)
    for x in [-.746,.746]:
        q.box(x,1.036,0,.012,.451,.015,'769e93',PAINT)
        q.box(x,.813,0,.087,.034,.11,'347c75',PAINT)
    for j in range(6):
        q.box(-.516+.189*j,1.188,0,.087,.032,.016,'d9c685',PAINT)
    q.finish()
    q=Part("WaitingBreakfast")
    q.slab(0,.012,0,.457,.023,.302,'7d8d89',METAL,.036)
    dinner(q,-.061,.021,-.01,.106)
    for i in range(2):q.rod((.086+.021*i,.029,-.114),(.097+.017*i,.036,.106),.0051,'957751',WOOD,6)
    q.finish()
    q=Part("LongBottle")
    q.rod((0,.011,0),(0,.23,0),.055,'377f7c',METAL,16)
    q.rod((0,.217,0),(0,.239,0),.058,polish,METAL,16,.044)
    q.rod((0,.234,0),(0,.277,0),.05,'536968',PAINT,16)
    q.rod((0,.23,0),(0,.244,0),.05,'243736',PAINT,16)
    q.box(0,.128,.054,.052,.078,.004,'e0cfab',PAPER)
    q.box(0,.147,.058,.031,.025,.004,'a44631',PAPER)
    q.finish()
def bowls(rng):
    q=Part("ServingDish")
    q.slab(0,.012,0,.478,.022,.329,'496d71',PAINT,.037)
    q.slab(0,.023,0,.483,.013,.334,'87b2a7',PAINT,.04)
    q.slab(0,.031,0,.454,.01,.308,'579693',PAINT,.034)
    q.slab(0,.038,0,.435,.008,.29,'82b2a8',PAINT,.027)
    for s in [-1,1]:
        q.slab(.15*s,.045,.133,.091,.005,.006,'c7c9a2',PAINT,.002,.001)
    dinner(q,-.098,.041,-.023,.114)
    vessel(q,.104,.04,-.029,[(0,.069),(.02,.087),(.025,.093),(.029,.094),(.023,.089),(.011,.074),(.009,.003)],['a9ac99','f3e1b8','3f667c','8c9275','dfd3b1','eee0bd'],26,PAINT)
    for k in range(2):
        q.rod((-.116,.047,.102+.011*k),(.166,.048,.1+.013*k),.0038,'bc9464',WOOD,10,.0051)
        q.rod((.122,.048,.1+.013*k),(.146,.048,.1+.013*k),.00524,'ab542f',PAINT,9)
    q.finish()
    for i in range(3):
        q=Part('Share'+str(i))
        if i==0:cake(q,.111,.051,-.017,rng,.084)
        if i==1:
            for j in range(5):
                u=.136+j*.008
                q.rod((u-.057,.057+j*.012,-.018),(u-.047,.077+j*.012,-.046),.047,'945b32',PAINT,12,.043)
        if i==2:bun(q,.102,.051,-.027,'ecd8a6',.073)
        q.finish()
        q=Part('Porridge'+str(i))
        # Use a real, moving meniscus so it can tip without leaving a rigid disc over the bowl.
        q.rod((0,-.028,0),(0.,0.,0.),.085,['e3b367','e7cb91','debc5c'][i],PAINT,48,.103)
        if i==1:
            for j in range(8):
                z=.058*rng.uniform(-1,1)
                x=rng.uniform(-.043,.044)
                q.slab(x,.002,z,.057,.007,.032,'f1d6a6',PAINT,.013,.002,rng.uniform(-1,1))
        if i!=2:flavor(q,rng,i)
        else:
            for j in range(45):
                a=rng.uniform(0,tau)
                t=rng.uniform(0,.098)
                q.rod((t*cos(a),0,t*sin(a)),(t*cos(a),.003,t*sin(a)),.0028,'f4d28a',PAINT,5)
        q.finish((-.098,.126,-.023))
    q=Part('GreenCard')
    q.slab(.181,.048,.04,.088,.004,.057,'f1dab5',PAPER,.003,.00072,.174)
    q.box(.178,.0503,.022,.087,.001,.012,'2b6a5f',PAPER,.174)
    q.box(.207,.0503,.037,.024,.001,.029,'92482c',PAPER,.174)
    q.finish()
    # A found meal card. Front printed with a ruled signature strip, the
    # frayed bits of white tape on the reverse form a weekday budget.
    q=Part('OtherCard')
    q.slab(0,0,0,.088,.0031,.057,'efe4c3',PAPER,.0038,.00063)
    q.box(0,.00163,-.0121,.087,.00023,.019,'285f5e',PAPER)
    q.box(0,.00163,.018,.086,.00024,.00057,'398078',PAPER)
    for j in range(6):
        q.rod((-.03+.002*j,.00148,.0038),(-.03+.002*j,.00183,.0038),.0014,'c67253',PAPER,7)
    q.box(.033,-.00163,0,.012,.00022,.053,'4b4542',PAPER)
    for j in range(3):
        q.box(-.005,-.00177,(j-1)*.0142,.056,.0004,.0132,'fff5de',PAPER,[.053,-.034,.023][j])
        for i in range(6):
            q.box(-.033,-.00178,(j-1)*.0142+.002*i-.005,.001+i*.00019,.00032,.002,'f5e6c7',PAPER)
    q.finish()
    q=Part('Spilled')
    for j in range(23):
        x=rng.uniform(-.151,.017)
        z=rng.uniform(.09,.131)
        q.rod((x,.043,z),(x,.044,z),rng.uniform(.0021,.0114),'eac670',PAINT,8)
    q.finish()
def serving(rng):
    q=Part('BreakfastProps')
    # Chosen seats and empty sleeves are identifiable across a steam-filled room.
    q.start((-7.039,.805,.445),-.215)
    for j in range(3):
        q.box(0,j*.026,0,.213,.021,.284,'e5dcc4',PAPER)
        q.box(0,j*.026+.012,0,.215,.004,.284,['446f76','977758','a78542'][j])
    q.box(.021,.069,.024,.138,.006,.212,'eee3bc',PAPER,.101)
    q.rod((-.082,.078,-.1),(.067,.079,-.029),.0064,'43473c',PAINT,8)
    for i in range(4):q.box(-.022,.073,.011+.016*i,.051,.002,.003,'394856',PAPER,.101)
    q.box(-.014,.083,.096,.067,.008,.011,'ffbf3f',METAL,.31)
    q.box(-.024,.086,.067,.048,.003,.004,'ed932e',METAL,.306)
    q.start((1.259,.799,3.525),.14)
    for i in range(2):q.slab(-.068+i*.015,.01+i*.012,.019,.206,.011,.279,'e2d1b2',PAPER,.007,.001,i*.04)
    q.slab(-.06,.029,.022,.072,.006,.114,'b26c31',PAINT,.012,.003,-.14)
    for i in range(3):q.box(-.061,.034,.026+i*.009,.052,.004,.004,'463729',PAPER,-.14)
    jar(q,.177,0,-.023,'d7b155')
    q.start((-2.45,.8,6.495),.02)
    for j in range(3):
        q.slab(.091+.02*j,.021+.014*j,-.015,.284,.012,.236,'e6d4ab',PAPER,.007,.001,-.046*j)
    q.box(.148,.052,-.071,.143,.002,.034,'b4463b',PAPER,-.095)
    for j in range(11):q.box(.089,.053,-.034+j*.011,.204,.002,.0021,'978466',PAPER,-.095)
    q.rod((.138,.064,-.097),(.173,.065,.077),.007,'aa3421',PAINT,9)
    q.start()
    # Four conspicuous schoolbags hang from stools.
    for x,z in [(-6.93,1.43),(.89,4.423),(-2.82,7.425),(6.53,7.423)]:
        q.start((x,0,z),rng.uniform(-.2,.24))
        q.slab(0,.674,.041,.319,.434,.18,'263748',FABRIC,.048,.031)
        q.slab(0,.613,.126,.288,.231,.082,'324756',FABRIC,.034,.03)
        q.box(0,.614,.168,.282,.014,.008,'d1c8a2')
        q.slab(.066,.825,.136,.101,.045,.008,'c0a981',PAPER,.005,.002)
        for s in [-1.,1.]:
            q.pipe([(.101*s,.842,-.029),(.112*s,.87,-.14),(.143*s,.542,-.27),(.134*s,.373,-.138),(.106*s,.532,-.027)],.021,'18282e',FABRIC)
        q.pipe([(-.052,.876,.047),(-.032,.935,.047),(.032,.935,.047),(.052,.877,.047)],.01,'232e38')
    q.finish()
