"""Rain court, sinks, trees, loan umbrellas and regulation table, in metres."""
from forms import *
import random
R=random.Random(56)
green='30655e'
red='ae4532'
grey='a7a28b'
cream='e3dab7'
dark='323534'
iron='607574'
def pingpong():
    q=Part("BlueTable")
    q.slab(10.8,.707,6.211,1.525,.106,2.74,'35676e',WALL,.023,.006)
    for s in [-1.,1.]:
        q.box(10.8,.762,6.211+s*1.355,1.51,.004,.024,cream,PAINT)
        q.box(10.8+s*.749,.762,6.211,.024,.004,2.713,cream,PAINT)
        q.box(10.8,.343,6.211+s*.877,1.115,.685,.217,grey,WALL)
        q.box(10.8,.126,6.211+s*.877,1.276,.251,.369,'77776c',WALL)
        q.box(10.8+s*.793,.793,6.211,.038,.279,.037,green,METAL)
        q.box(10.8+s*.775,.709,6.211,.109,.051,.044,dark,METAL)
    q.box(10.8,.761,6.211,.008,.004,2.706,cream,PAINT)
    for j in range(59):q.rod((10.02+j*.027,.763,6.211),(10.02+j*.027,.909,6.211),.0029,dark,FABRIC,4)
    for j in range(7):q.rod((9.992,.76+j*.024,6.211),(11.608,.76+j*.024,6.211),.0036,dark,FABRIC,4)
    q.box(10.8,.911,6.211,1.603,.015,.012,cream,FABRIC)
    # Three second-hand school benches.
    for a,b in [(14.094,6.198),(-6.81,8.283),(6.463,8.186)]:
        for s in [-1,1]:q.box(a+s*.683,.234,b,.161,.471,.414,'8a8c79',WALL)
        for j in range(4):q.slab(a,.465,b-.188+j*.122,1.981,.061,.109,'916544',WOOD,.008,.003)
    q.finish()
    q=Part("Blade")
    for y,r,c in [(-.012,.094,'2b2826'),(-.005,.096,'b78554'),(.002,.093,'a03529')]:
        q.rod((0,y,-.018),(0,y+.007,-.018),r,c,FABRIC,22)
    q.slab(0,.0,.112,.043,.037,.169,'a98053',WOOD,.022,.007)
    q.box(0,.019,.122,.016,.002,.133,'522c22',WOOD)
    q.finish((10.942,.783,7.216))
def washroom():
    q=Part("CloakRoom")
    for x in [-14.718,-7.366]:
        for z in [3.636,7.882]:
            q.box(x,1.348,z,.111,2.699,.111,'456765',METAL)
            q.box(x,.181,z,.242,.361,.242,'858373',WALL)
            q.box(x,2.397,z-.174,.109,.693,.099,'5f7672',METAL,(-.648,0,0))
        q.box(x,2.684,5.691,.129,.172,4.736,'5c817d',METAL)
    for i in range(33):
        q.box(-15.+i*.249,2.809,5.701,.252,.069,5.083,'7f9690' if i%2 else '739189',METAL)
    for z in [3.247,8.138]:q.box(-11.037,2.702,z,8.275,.233,.104,'697c75',METAL)
    q.box(-11.048,2.573,8.189,2.116,.406,.061,green,METAL)
    q.box(-12.307,.398,4.214,4.03,.791,.748,'acac9e',WALL)
    for i in range(17):
        for j in range(7):
            if j==4:continue
            q.box(-14.187+i*.236,.115+j*.232,4.226 if j>=4 else 4.589,.226,.226,.031,R.choice(['c7c8b7','cad0c1','b2c0b1']),WALL)
    q.box(-12.302,.814,4.238,4.138,.062,.854,'5d726d',METAL)
    for z in [3.855,4.628]:q.slab(-12.307,.857,z,4.116,.181,.081,'e2dec1',WALL,.032,.007)
    for x in [-14.347,-10.294]:q.box(x,.867,4.236,.103,.192,.816,cream,WALL)
    q.pipe([(-14.296,.796,4.084),(-14.299,1.092,4.084),(-14.151,1.156,4.084),(-10.192,1.156,4.084),(-10.036,.932,4.084),(-10.036,.036,4.084)],.04,iron,METAL,9)
    for j in range(4):
        x=-13.829+j*.996
        q.pipe([(x,1.156,4.084),(x,1.151,4.321),(x,1.124,4.353),(x,1.056,4.353)],.029,grey,METAL,9)
        q.rod((x,1.151,4.274),(x,1.228,4.274),.024,'818072')
        q.slab(x,1.236,4.274,.116,.026,.054,iron,METAL,.016,.004)
    for z in [5.567,6.27]:
        q.box(-8.555,.509,z,1.448,.089,.122,green,METAL)
        for s in [-1.,1.]:q.box(-8.555+s*.685,.266,z,.063,.568,.063,iron,METAL)
    for k in range(6):q.box(-9.218+k*.271,.511,5.89,.032,.059,.747,green,METAL)
    for j in range(5):
        x=-9.083+j*.267
        q.rod((x,.062,5.899),(x,.789,5.899),.018,R.choice(['977852','4d5e58']),METAL,7)
        q.rod((x,.076,5.899),(x,.673,5.899),.028,['466f66','a8533d','395d7a','cfad69','296860'][j],FABRIC,12,.106)
        q.pipe([(x+.064-.064*cos(k*pi/9),.789+.064*sin(k*pi/9),5.899) for k in range(10)],.016,'61412e',WOOD,6)
        q.rod((x,.449,5.899),(x,.497,5.899),.084,cream,FABRIC,11,.087)
    q.finish()
    q=Part("OpenUmbrella")
    for i in range(10):
        a=i*tau/10;b=a+tau/10
        q.pipe([(.613*t*cos(a),.344-.224*t*t,.613*t*sin(a)) for t in [0,.25,.49,.74,1.]],.0051,dark,METAL,5)
        for k in range(3):
            m=a+(b-a)*k/3;n=m+(b-a)/3
            for j in range(4):
                r=j*.25
                pts=[]
                for u,f in [(m,r),(n,r),(n,r+.25),(m,r+.25)]:
                    pts.append((.619*f*cos(u),.362-.231*f*f,.619*f*sin(u)))
                q.add(pts[1:] if j==0 else pts,[(0,1,2)] if j==0 else [(0,1,2,3)],'af995f' if i%2 else '936b38',FABRIC)
        q.rod((.62*cos(a),.122,.62*sin(a)),(.63*cos(a),.117,.63*sin(a)),.009,cream,METAL,6)
    q.rod((0,-.315,0),(0,.384,0),.009,dark,METAL,8)
    q.rod((0,-.46,0),(0,-.209,0),.019,'b18a58',WOOD,8)
    q.finish((-11.,.556,6.454))
def garden():
    q=Part("Sophora")
    m=Part("RainLeaves")
    for x,z in [(-4.666,4.123),(4.683,4.129),(14.381,8.721),(-14.823,9.056)]:
        q.rod((x,.003,z),(x,.141,z),.886,'918776',WALL,16,.855)
        q.rod((x,.141,z),(x,.151,z),.769,'574c35',ROAD,16)
        q.pipe([(x,0,z),(x+.091,.963,z),(x,1.35,z),(x+.124,2.587,z),(x+.481,4.367,z+.273)],[.298,.234,.221,.159,.074],'584b36',WOOD,10)
        q.pipe([(x,.176,z),(x+.091,.963,z),(x,1.352,z)],[.294,.239,.226],cream,WALL,10)
        for j in range(11):
            a=tau*j/11+.338
            h=R.uniform(2.166,4.125)
            mid=V((x+.711*cos(a),h+.796,z+.711*sin(a)))
            tip=mid+V((1.003*cos(a),R.uniform(.28,1.646),1.003*sin(a)))
            q.pipe([(x+.166,h,z),mid,tip],[.096,.066,.023],'54472f',WOOD,7)
            for i in range(57):
                loc=tip+V((R.uniform(-1.29,1.29),R.uniform(-.517,.719),R.uniform(-1.22,1.22)))
                m.start(loc,(R.uniform(-.96,.869),R.random()*tau,R.uniform(-.88,.84)))
                size=R.uniform(.19,.481)
                m.add([(-size,0,0),(-.407*size,.11,size*.66),(size,0,0),(.27*size,.059,-.746*size)],[(0,1,2),(0,2,3)],R.choice(['486a4b','607147','526642','4b643f','7d8a4b','43674b','8c8e54','5a754b']),FOLIAGE)
    q.finish()
    m.finish()
def yard_props():
    pingpong()
    washroom()
    garden()
