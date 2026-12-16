"""Street-side pieces for the rear window of No. 7."""
from forms import *
from random import Random
CLOUD='aaa987'
DARK='32383c'
TEAL='315453'
BRICK='88362d'
TUBE='887e72'
def wheel(q,r,x,y,z,hub=TEAL):
    n=18
    pts=[(x+r*cos(i*tau/n),y+r*sin(i*tau/n),z) for i in range(n)]
    q.pipe(pts,.033,DARK,METAL,5,True)
    q.pipe([(x+(r-.039)*cos(i*tau/n),y+(r-.039)*sin(i*tau/n),z) for i in range(n)],.013,'949081',METAL,4,True)
    q.rod((x,y,z-.046),(x,y,z+.054),.071,hub,METAL,7)
    for j in range(0,n,2):
        q.rod((x,y,z),pts[j],.0056,TUBE,METAL,4)

def road_bike(q,p,yaw):
    q.start(p,yaw)
    for i in [-1,1]:
        wheel(q,.304,.524*i,.33,0)
    for segment in [[(-.524,.33,0),(-.197,.793,0),(-.036,.261,0),(-.524,.33,0)],
        [(-.036,.261,.0),(.382,.716,0)],[(-.197,.793,.0),(.382,.716,0)],
        [(.524,.33,0),(.343,.881,0),(.389,1.093,0),(.27,1.148,0)]]:
        q.pipe(segment,.022,'455956',METAL,6)
    q.rod((.276,1.148,-.176),(.276,1.148,.176),.014,'b2ad9b',METAL,6)
    q.slab(-.206,.847,0,.224,.079,.15,'593931',PAINT,.062,.016,steps=2)
    q.slab(-.498,.696,.0,.436,.038,.169,TEAL,METAL,.046,.009)
    q.rod((-.52,.342,0),(-.719,.686,0),.011,TEAL,METAL,5)
    q.rod((-.074,.269,-.093),(-.074,.269,.103),.089,TEAL,METAL,11)
    q.start()

def tricycle(q,p,yaw,i,canopy=True):
    q.start(p,yaw)
    color=['456163','354e62','75493d','6a7649'][i%4]
    for k in [-1,1]:
        wheel(q,.23,-.528,.25,.53*k)
        q.box(-.318,.747,.519*k,1.384,.315,.032,color,METAL)
        q.box(-.332,.928,.542*k,1.438,.084,.045,CLOUD,METAL)
        for j in range(6):q.box(-.942+.237*j,.733,.539*k,.043,.311,.021,color,METAL)
        if canopy:
            q.rod((-.938,.871,.481*k),(-.892,1.609,.481*k),.022,DARK,METAL,6)
            q.rod((.313,.871,.481*k),(.272,1.609,.481*k),.022,DARK,METAL,6)
        q.box(-.869,.987,.472*k,.184,.112,.038,BRICK)
    if canopy:
        q.slab(-.328,1.683,0,1.676,.114,1.184,'8e4e3b' if i%2 else '37676b',FABRIC,.12,.032,steps=2)
        for j in range(10):q.box(-.92+j*.133,1.58,.551,.136,.135,.039,CLOUD if j%2 else '854632',FABRIC)
    else:
        for end in [-1.,.354]:
            q.box(end,.743,0,.047,.312,1.036,color,METAL)
            q.box(end,.928,0,.055,.077,1.043,DARK,METAL)
        for side in [1,-1]:
            q.slab(.864,1.186,side*.288,.091,.068,.182,DARK,PAINT,.026,.01)
            q.pipe([(.524,.482,0),(.527,.481,side*.185),(.618,.193,side*.189)],.018,DARK,METAL,6)
            q.box(.638,.196,.212*side,.108,.026,.106,DARK,PAINT)
            q.rod((.553,.715,side*.111),(.797,.931,side*.043),.019,color,METAL,7)
            q.box(-.539,.507,.528*side,.73,.047,.241,color,METAL,rot=(0,0,.045))
        q.pipe([(.555,.554,-.263),(.733,.685,.0),(.818,1.095,.0)],.021,color,METAL,6)
    wheel(q,.224,.896,.264,0)
    q.slab(-.126,.471,0,1.978,.247,1.,color,METAL,.18,.052,steps=2)
    q.box(.521,.734,0,.16,.548,.267,color)
    q.slab(.525,.99,.0,.42,.112,.383,DARK,PAINT,.084,.028,steps=2)
    q.rod((.903,.244,0),(.834,1.178,.0),.036,'6c7679',METAL,7)
    q.rod((.858,1.194,-.272),(.868,1.19,.272),.026,DARK,METAL,7)
    q.rod((.834,1.,0),(.931,1.,0),.092,'b9b099',METAL,8)
    q.start()

def locust(q,p,seed):
    rng=Random(seed+71)
    x=rng.uniform(-.22,.22)
    y=rng.uniform(2.12,2.983)
    q.start(p)
    q.rod((0,0,0),(x,y,0),.192,'463931',WOOD,7,.105)
    q.rod((0,0,0),(x/y,1.,0),.198,'aaa890',WALL,7,.166)
    for i in range(6):
        a=V((x,y,.0))
        b=V((x+rng.uniform(-1.39,1.434),y+rng.uniform(.547,1.735),rng.uniform(-.762,.453)))
        q.rod(a,b,.105,'3d3832',WOOD,6,.037)
        for j in range(4):
            c=b+V((rng.uniform(-1.7,1.73),rng.uniform(-.1,1.21),rng.uniform(-.81,.852)))
            q.rod(b,c,.037,'3e3a35',WOOD,5,.011)
            for k in range(29):
                p1=c+V((rng.uniform(-.856,.856),rng.uniform(-.57,.59),rng.uniform(-.66,.831)))
                u=V((rng.uniform(.058,.223),rng.uniform(-.07,.171),.083))
                v=V((rng.uniform(-.075,.103),-.247,rng.uniform(-.131,.141)))
                q.add([p1-u,p1+v,p1+u,p1-v],[(0,1,2,3)],rng.choice(['293f34','334a3d','354535','46563d','3d5533']),FOLIAGE)
    q.start()

def stop(q,x):
    q.start((x,0,-6.462))
    q.rod((0,.139,.0),(0,3.071,0),.044,'556666',METAL,8)
    q.box(0,1.914,0,.793,1.609,.104,TEAL,METAL)
    q.box(0,1.769,.054,.739,1.266,.013,'b5b696',PAPER)
    q.box(0,2.512,.057,.727,.264,.019,BRICK)
    for i in range(4):
        q.box(-.253,1.296+i*.308,.072,.138,.148,.008,TEAL)
        for j in range(3):
            q.box(.058,1.227+i*.308+.063*j,.068,.44,.031,.005,'847465')
    q.rod((0,3.,-.038),(0,3.,.063),.346,TEAL,METAL,19)
    q.rod((0,3.,.062),(0,3.,.072),.303,'b3b19a',METAL,19)
    q.rod((0,3.,.071),(0,3.,.081),.257,TEAL,METAL,19)
    q.start()

def barrier(q,p,i):
    q.start(p)
    white='b8b9a4' if i%2 else 'abae9e'
    q.slab(0,.082,0,.288,.199,.46,TEAL,ROAD,.047,.007,steps=2)
    q.box(0,.588,0,.092,.961,.094,white,METAL)
    q.box(0,1.094,0,.121,.087,.114,'8a9387',METAL)
    q.box(0,.93,.052,.058,.172,.013,'c68324')
    for k in range(12):
        x=.168+.175*k
        q.box(x,.572,.0,.023,.747,.024,'898f85',METAL)
    q.box(1.142,.207,0,2.231,.055,.062,white,METAL)
    q.box(1.142,.969,0,2.263,.067,.065,white,METAL)
    q.start()
