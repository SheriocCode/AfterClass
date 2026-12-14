"""Furniture and touchable surfaces for the three rooms in WestWing06."""
from forms import *
import random
R=random.Random(41)
dark='41382d'
walnut='825538'
honey='a4754e'
shadow='202f31'
teal='42655f'
page='e2d4a8'
cream='c4c1a5'
metal='716b59'
ochre='bd8e4f'
red='9e3c30'
spines=['ac8b5e','bc9d6b','445a61','79473d','456b61','997861','7d3e31','878259','656249','48556a','a7a078','b89e73','c1bb8d','506665','854934','4b5952']
def table(q,x,z,w,d,cloth=False):
    q.slab(x,.779,z,w,.078,d,honey,WOOD,.032,.012)
    if cloth:q.slab(x,.822,z,w-.064,.011,d-.066,teal,FABRIC,.018,.002)
    for s in [-1,1]:
        for n in [-1,1]:q.box(x+s*(w*.5-.1),.375,z+n*(d*.5-.091),.094,.75,.081,walnut,WOOD)
        q.box(x,.668,z+s*(d*.5-.082),w-.184,.159,.054,walnut,WOOD)
        q.box(x+s*(w*.5-.09),.675,z,.078,.158,d-.153,walnut,WOOD)
        q.box(x+s*(w*.5-.09),.198,z,.068,.078,d-.154,walnut,WOOD)
def chair(q,x,z,turn):
    q.start((x,0,z),turn)
    for s in [-1.,1.]:
        q.pipe([(s*.211,.034,-.177),(s*.211,.421,-.181),(s*.211,.445,-.147),(s*.211,.438,.184),(s*.211,.031,.216)],.024,teal,METAL,7)
        q.rod((s*.191,.411,.172),(s*.195,.88,.218),.021,teal,METAL,7)
    q.slab(0,.466,0,.49,.043,.449,walnut,WOOD,.022,.003)
    q.slab(0,.797,.196,.476,.04,.204,honey,WOOD,.016,.006,rot=(-1.657,0,0))
    q.start()
def book(q,x,y,z,w,d,angle=0,c='854c3b'):
    q.box(x,y+.012,z,w,.027,d,c,PAPER,angle)
    q.box(x,y+.014,z,w+.003,.018,d-.009,page,PAPER,angle)
    q.box(x,y+.027,z-.028,w*.569,.002,.042,'d8b681',PAPER,angle)
def fan_and_lights(q,x,light='f5e5b9'):
    q.rod((x,3.52,-5.832),(x,2.874,-5.832),.033,'464f4d')
    q.rod((x,3.49,-5.832),(x,3.356,-5.832),.167,metal,METAL,10,.084)
    q.rod((x,2.96,-5.832),(x,2.841,-5.832),.166,teal,METAL,12,.133)
    for j in range(3):
        a=tau*j/3
        q.slab(x+.594*cos(a),2.913,-5.832-.594*sin(a),1.039,.032,.193,'637b6f',METAL,.091,.004,rot=(.149,a,.05))
    for s in [-1,1]:
        for r in [-1,1]:
            a=x+s*2.766;b=-6.+r*1.886
            for k in [-.532,.532]:q.rod((a+k,3.485,b),(a+k,3.164,b),.012,shadow)
            q.box(a,3.109,b,1.431,.093,.295,cream,METAL)
            for t in [-1,1]:q.rod((a-.628,3.03,b+t*.066),(a+.628,3.03,b+t*.066),.031,light,LAMP,9)
def library():
    # One bay is repeated inside Godot. A book spine is a single front with a
    # top and a stripe at the call number; there are no hidden interior pages.
    for variant in range(2):
        q=Part('Stacks'+str(variant))
        q.box(0,1.119,-.173,1.491,2.238,.06,walnut,WOOD)
        for s in [-1.,1.]:q.box(s*.73,1.095,0,.068,2.193,.492,honey,WOOD)
        for j in range(7):
            y=.125+j*.349
            q.box(0,y,0,1.537,.052,.495,honey,WOOD)
            if j==6:break
            x=-.694
            while x<.624:
                w=R.uniform(.038,.094)
                if x+w>.711:break
                h=R.uniform(.218,.309)
                a=y+.028;b=a+h
                d=R.uniform(.102,.201)
                c=R.choice(spines)
                q.add([(x,a,d),(x+w-.003,a,d),(x+w-.003,b,d),(x,b,d),
                        (x,a,-.132),(x+w-.003,a,-.132),(x+w-.003,b,-.132),(x,b,-.132)],
                      [(0,1,2,3),(0,3,7,4),(1,5,6,2)],c,PAPER)
                q.add([(x,b,d),(x+w-.003,b,d),(x+w-.003,b,-.132),(x,b,-.132)],[(0,1,2,3)],cream,PAPER)
                if R.random()>.1:
                    for y0,dy,tone in [(.032,.037,'dccfae'),(h-.057,.011,'deb46f')]:
                        q.add([(x,a+y0,d+.001),(x+w-.003,a+y0,d+.001),(x+w-.003,a+y0+dy,d+.001),(x,a+y0+dy,d+.001)],[(0,1,2,3)],tone,PAPER)
                x+=w
        q.box(0,2.034,.24,.289,.091,.039,metal,METAL)
        q.finish((-14.+variant*1.619,0,-9.33))
    q=Part("Circulation")
    fan_and_lights(q,-10.8,'ffc683')
    table(q,-10.8,-6.86,2.77,.998,True)
    q.box(-10.8,.412,-6.44,2.577,.717,.091,walnut,WOOD)
    for i in range(20):q.box(-12.032+i*.129,.403,-6.379,.099,.629,.034,honey,WOOD)
    q.box(-10.8,.433,-6.329,.861,.275,.056,'405654',WOOD)
    for x in [-14.41,-7.19]:
        table(q,x,-5.327,2.355,.909)
        for s in [-1,1]:
            for t in [-1,1]:
                chair(q,x+s*.524,-5.327+t*.743,0 if t>0 else pi)
                for j in range(R.randint(1,4)):book(q,x+s*.619,.82+j*.029,-5.327+t*.209,.19,.242,R.uniform(-.273,.223),R.choice(spines))
    # Card catalogue drawers plus the circulation ledger.
    for x,n in [(-11.784,3),(-9.809,3)]:
        for s in range(n):
            for j in range(3):
                a=x+.178*(s-1);h=.885+j*.112;z=-6.918+(.14 if s==2 and j==1 else 0.)
                q.box(a,h,z,.172,.108,.363,honey,WOOD)
                q.box(a,h,z+.181,.117,.058,.007,metal,METAL)
                q.box(a,h+.005,z+.189,.099,.031,.008,page,PAPER)
                q.box(a,h-.031,z+.194,.059,.013,.025,ochre,METAL)
    q.slab(-10.847,.84,-6.752,.388,.023,.314,walnut,FABRIC,.013,.003)
    q.slab(-10.842,.854,-6.752,.366,.018,.298,page,PAPER,.005,.002)
    for j in range(11):q.box(-10.822,.8638,-6.842+j*.021,.303,.0003,.0009,'767260',PAPER)
    for j in range(4):q.box(-10.946+j*.076,.8637,-6.737,.00091,.00041,.228,'776a53',PAPER)
    q.slab(-10.393,.845,-6.737,.193,.041,.106,'662620',METAL,.017,.004)
    q.slab(-10.393,.869,-6.737,.171,.011,.088,'9d3020',FABRIC,.017,.001)
    q.slab(-10.393,.834,-6.852,.193,.013,.106,'b6b6a8',METAL,.017,.003)
    # Green banker's lamp.
    q.rod((-11.343,.828,-6.718),(-11.343,.859,-6.718),.115,'7e623c',METAL,14,.094)
    q.pipe([(-11.343,.856,-6.718),(-11.343,1.17,-6.718),(-11.34,1.215,-6.681),(-11.277,1.217,-6.65)],.014,'ae8c52',METAL,9)
    q.rod((-11.391,1.197,-6.594),(-11.061,1.197,-6.594),.078,'155e46',METAL,18)
    q.rod((-11.374,1.137,-6.598),(-11.078,1.137,-6.598),.038,'ffe09f',LAMP,10)
    q.pipe([(-11.062,1.174,-6.596),(-11.02,1.148,-6.596),(-11.02,1.021,-6.596)],.0035,'cd9f55',METAL,6)
    # A canvas-bound book and a sleeping student's outline left on the wood.
    q.slab(-14.411,.831,-5.395,.376,.021,.326,'7c986b',FABRIC,.02,.004,.061)
    for j in [-1.,1.]:
        q.box(-14.408+j*.087,.847,-5.39,.165,.018,.303,'eee5c4',PAPER,.061)
    q.finish()
    q=Part("LoanSeal")
    q.slab(0,.009,0,.092,.017,.039,'681c19',FABRIC,.006,.002)
    q.slab(0,.028,0,.103,.028,.046,walnut,WOOD,.008,.003)
    q.rod((0,.036,0),(0,.082,0),.021,walnut,WOOD,14,.012)
    q.rod((0,.082,0),(0,.111,0),.012,'9a582a',WOOD,14,.024)
    q.rod((0,.111,0),(0,.125,0),.024,'9a582a',WOOD,14,.021)
    q.rod((0,.125,0),(0,.129,0),.021,ochre,METAL,14,.014)
    q.finish((-10.495,.83,-6.54))
def soundroom():
    q=Part("ControlRoom")
    fan_and_lights(q,0.,'d9efda')
    table(q,0,-6.886,3.182,1.064,True)
    q.box(0,.473,-6.446,2.833,.521,.093,'534035',WOOD)
    for j in range(12):q.box(-1.21+j*.22,.479,-6.389,.106,.453,.063,'836046',WOOD)
    for a in [-2.14,2.14]:
        table(q,a,-8.8,1.56,.742)
        for r in range(2):
            k=a+(-.37 if r==0 else .37)
            q.box(k,1.153,-8.78,.64,.66,.397,'3b3631',WOOD)
            q.box(k,1.153,-8.57,.594,.616,.031,'806953',WOOD)
            for y,b in [(1.025,.158),(1.317,.082)]:
                for i,c in enumerate([metal,shadow,'545952','141c1f']):
                    z=-8.548+i*.023
                    q.rod((k,y,z),(k,y,z+.02),[1.,.919,.81,.47][i]*b,c,METAL,15)
    for side in [-1,1]:
        for j in range(12):
            x=side*(5.261-.06)
            z=-9.47+j*.597
            q.box(x,1.881,z,.097,1.74,.536,'6c7463',FABRIC)
            for c in range(5):q.box(x-side*.055,1.889,z+(c-2)*.107,.087,1.712,.044,'495750',FABRIC)
        table(q,side*4.324,-5.599,1.268,1.961)
        chair(q,side*3.194,-5.592,-side*pi*.5)
        for k in range(6):
            for i in range(2):
                for j in range(R.randrange(1,4)):
                    x=side*(4.117+i*.45);y=.849+j*.048;z=-4.998-k*.219
                    q.box(x,y,z,.348,.045,.201,R.choice(spines),PAPER)
                    q.box(x,y+.021,z,.201,.006,.137,page,PAPER)
    # Reel-to-reel deck, cable snakes and condenser microphone.
    q.slab(-1.01,.881,-6.88,.692,.122,.531,'493e32',WOOD,.039,.013)
    q.slab(-1.01,.948,-6.88,.65,.018,.505,'a2987c',METAL,.028,.004)
    for x in [-1.147,-.865]:
        for i,c in enumerate([shadow,'554438',cream]):
            q.rod((x,.959+i*.013,-6.955),(x,.973+i*.013,-6.955),[.128,.098,.126][i],c,METAL,23)
        for j in range(3):
            a=j*tau/3
            q.rod((x+.077*cos(a),.998,-6.955+.077*sin(a)),(x+.077*cos(a),.999,-6.955+.077*sin(a)),.033,'64594a',METAL,10)
        q.rod((x,.996,-6.955),(x,1.022,-6.955),.015,metal,METAL,9)
    for i in range(6):q.slab(-1.21+i*.068,.973,-6.708,.058,.043,.066,red if i==0 else shadow,METAL,.006,.003)
    q.rod((.873,.828,-6.75),(.873,.851,-6.75),.137,metal,METAL,17,.09)
    q.pipe([(.873,.846,-6.75),(.873,1.157,-6.75),(.844,1.203,-6.743),(.712,1.222,-6.689)],.017,shadow,METAL,9)
    q.rod((.716,1.222,-6.689),(.614,1.22,-6.615),.028,'4f584f',METAL,12,.039)
    q.rod((.626,1.221,-6.626),(.539,1.22,-6.539),.059,'8d8d7c',METAL,12,.052)
    for i in range(6):
        t=i*.013
        q.rod((.621-t,1.221,-6.621+t),(.619-t,1.221,-6.619+t),.061,shadow,METAL,12)
    q.pipe([(.867,.836,-6.75),(1.023,.839,-6.831),(1.089,.836,-7.129),(.928,.837,-7.426),(.928,.369,-7.457),(-1.21,.42,-7.495),(-1.212,.841,-7.429),(-1.2,.874,-7.094)],.009,shadow)
    # Board face is flat. Three separate sliders have their travel in local Z.
    q.slab(0,.875,-6.807,.984,.094,.637,shadow,METAL,.02,.011)
    q.slab(0,.925,-6.807,.961,.022,.618,'526363',METAL,.018,.005)
    for s in [-1,1]:
        q.slab(s*.491,.907,-6.807,.037,.132,.652,'773529',WOOD,.014,.008)
        q.slab(s*.192,.943,-7.012,.286,.021,.147,'243430',METAL,.008,.003)
        q.slab(s*.192,.953,-7.012,.258,.0079,.124,'ffd782',LAMP,.008,.001)
        for k in range(19):
            a=k*.105-.94
            q.box(s*.192+.111*sin(a),.9575,-6.951-.101*cos(a),.0037,.002,.021 if k%3==0 else .011,red if k>14 else shadow,PAINT,-a)
    for i,x in enumerate([-.287,0,.287]):
        q.box(x,.936,-6.729,.025,.004,.28,shadow,METAL)
        for j in range(15):
            for s in [-1,1]:q.box(x+s*.048,.937,-6.854+j*.018,.028 if j%2==0 else .012,.002,.0046,page,PAINT)
        for s in [-1.,1.]:
            a=x+s*.089
            q.rod((a,.937,-6.904),(a,.968,-6.904),.028,shadow,METAL,11)
            q.box(a,.971,-6.919,.005,.007,.022,page,PAINT)
        m=Part('MixKey'+str(i))
        m.slab(0,0,0,.098,.04,.056,[cream,red,'ddad58'][i],METAL,.012,.004)
        m.box(0,.0205,0,.084,.003,.005,'372d24',METAL)
        for s in [-.018,.018]:m.box(0,.021,s,.071,.003,.003,'b58f67',METAL)
        m.finish((x,.965,-6.604))
    for j,x in enumerate([-.192,.192]):
        q.box(.422*(-1 if j==0 else 1),.944,-7.025,.049,.015,.05,'ffa739' if j else 'ec4130',LAMP)
        m=Part('Meter'+str(j))
        m.box(0,0,-.051,.004,.002,.116,'57342b',METAL)
        m.finish((x,.961,-6.963))
    # Station name, tape boxes and script rack.
    q.box(0,2.256,-9.663,3.26,.631,.156,'723c2d',WOOD)
    q.slab(1.292,.849,-6.74,.328,.042,.438,page,PAPER,.009,.004,-.173)
    q.start((1.292,.873,-6.74),-.173)
    for j in range(10):q.box(0,0,-.083+j*.024,.23,.002,.002,'635645',PAINT)
    q.finish()
def darkroom():
    q=Part("PhotoLab")
    table(q,10.8,-6.883,3.49,1.17)
    # Three separate developer trays, each with raised rolled edges.
    for i,x in enumerate([9.847,10.8,11.753]):
        q.slab(x,.867,-6.81,.814,.097,.59,['632c20','4d5954','363c3e'][i],PAINT,.063,.02)
        q.slab(x,.917,-6.81,.74,.006,.527,'2e2923',METAL,.034,.001)
        for s in [-1.,1.]:
            q.slab(x+s*.387,.931,-6.81,.036,.083,.538,'808073',METAL,.017,.009)
            q.slab(x,.931,-6.81+s*.279,.768,.083,.04,'76786b',METAL,.014,.008)
        if i==1:
            q.slab(x,.925,-6.81,.584,.007,.399,'ebdbbc',PAPER,.006,.001)
            continue
        for j in range(2):
            q.slab(x+j*.036,.926+j*.01,-6.81,.43,.007,.281,'796657',PAPER,.004,.001,-.051+j*.17)
            q.box(x+j*.036,.934+j*.01,-6.81,.386,.004,.236,'36332b',PAPER,-.051+j*.17)
    # Enlarger and a ducted ventilation hood.
    q.box(10.8,.865,-7.335,.591,.093,.226,shadow,METAL)
    q.rod((10.8,.891,-7.318),(10.8,2.144,-7.318),.037,cream,METAL,9)
    q.box(10.8,1.996,-7.06,.127,.089,.644,dark,METAL)
    q.slab(10.8,2.067,-6.816,.391,.237,.342,'534e3e',METAL,.043,.012)
    q.rod((10.8,1.827,-6.81),(10.8,1.958,-6.81),.124,shadow,METAL,12,.156)
    for j in range(5):
        q.rod((10.8,1.693+j*.029,-6.81),(10.8,1.722+j*.029,-6.81),.111,metal if j%2==0 else shadow,METAL,12)
    q.rod((10.8,1.689,-6.81),(10.8,1.691,-6.81),.088,'ffc8a1',LAMP,12)
    for x in [7.09,14.51]:
        table(q,x,-7.513,1.921,1.061,True)
        for i in range(6):
            t=x-.71+i*.281
            for z in [-7.743,-7.394]:
                h=.987+R.random()*.148
                q.rod((t,.829,z),(t,h,z),.084,'493021',METAL,9)
                q.rod((t,h,z),(t,h+.045,z),.084,'4a3021',METAL,9,.044)
                q.rod((t,h+.045,z),(t,h+.076,z),.049,dark,METAL,8)
                q.rod((t,.846,z),(t,h-.018,z),.085,R.choice(['d4cea8','926b48','a04b41']),PAPER,9)
        q.rod((x,3.494,-5.478),(x,2.339,-5.478),.021,shadow,METAL,7)
        q.rod((x,2.221,-5.478),(x,2.39,-5.478),.249,'553730',METAL,12,.11)
        q.rod((x,2.144,-5.478),(x,2.239,-5.478),.119,'ff301d',LAMP,12)
    for j in range(2):
        for x0,x1 in [(5.54,9.32),(12.717,15.984)]:
            line=[(x0+(x1-x0)*i/18,2.326-.66*j-.153*sin(pi*i/18.),-6.14) for i in range(19)]
            q.pipe(line,.008,'836848',FABRIC,5)
            for k in range(7):
                if R.random()<.12:continue
                idx=2+k*2
                x,y,z=line[idx]
                q.start((x,y,z),(0.,0.,R.uniform(-.088,.088)))
                q.box(0,-.125,0,.289,.256,.009,'cfb688',PAPER)
                q.box(0,-.125,.007,.241,.218,.007,'4d4037',PAPER)
                for l in range(4):q.box(-.093+.062*l,-.146,.011,.043,.109,.003,'786554',PAPER)
                q.box(-.081,0,.009,.026,.101,.046,honey,WOOD)
                q.start()
    q.box(10.78,1.851,-9.771,2.414,.564,.069,'5a261f',PAINT)
    q.finish()
def inside_rooms():
    library()
    soundroom()
    darkroom()
