"""The familiar three-bay classroom on June 28, after the group photo.
Combine this authored June fit-out with the reusable window and desk meshes.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
re=Random(628)
pick=re.choice
u=re.uniform
oak="95613d";green="50776d";cap="34433f";ash="343735";plaster="cdc1a5";old="b0a283"
bronze="ad8b54";ivory="dfd2ac";ink="35586b";frame="50635c";paper="c9c19f"
def walls():
    m=Part("AfterPhoto")
    m.box(0,-.131,0,8.413,.241,10.245,'504c42',ROAD)
    m.box(0,3.637,.0,8.31,.194,10.249,'c1b6a0',WALL)
    for i in range(10):
        for j in range(12):
            x=(i-4.5)*.799
            z=(j-5.5)*.839
            m.box(x,-.014,z,.796,.026,.835,pick(["968775","8e8172","8f8377","867e71"]),ROAD)
            for k in range(4):
                m.box(x+u(-.331,.337),.0001,z+u(-.34,.34),.003,.0002,u(.062,.222),pick(["695d4d","746858","a69b7c"]),ROAD,u(-1.,1.))
    for s in [-1,1]:
        z=5*s
        m.box(0,1.762,z,8.291,3.586,.161,plaster,WALL)
        m.box(0,.68,z-s*.094,8.03,1.361,.062,green,WALL)
        m.box(0,1.359,z-s*.094,8.025,.041,.08,cap,WALL)
        m.box(0,.087,z-s*.095,8.021,.168,.107,'3b4943',WALL)
    m.box(-4.,3.329,0,.199,.489,10.,plaster,WALL)
    m.box(-4.,.551,0,.184,1.102,10.,green,WALL)
    m.box(-4.,1.097,0,.317,.053,10.,'a59c82',WALL)
    m.box(-4.,.081,0,.239,.147,10.,cap,WALL)
    m.box(4,3.18,0,.186,.741,10.,plaster,WALL)
    m.box(4,.562,.896,.185,1.149,8.166,green,WALL)
    m.box(4,.081,.896,.246,.173,8.166,cap,WALL)
    m.box(4,1.171,.896,.287,.072,8.166,'9b9480',WALL)
    for j in range(5):
        z0=-3.19+2.02*j
        m.box(4.,1.954,z0,.165,1.852,.133,frame,WOOD)
        if j==4:break
        m.box(4.,2.461,z0+1.01,.081,.066,2.046,frame,WOOD)
        for k in range(1,4):
            m.box(4.,1.961,z0+.505*k,.082,1.608,.049,frame,WOOD)
        # Upper panes, frosted lower glass with a few small clear ones.
        for k in range(4):
            if j==0 or k==0 or k==3:
                m.box(4.004,1.81,z0+.253+.505*k,.028,1.283,.47,pick(['606c62','6b796e','63756e']),PAINT)
    m.box(3.962,2.743,-3.962,.174,.372,1.793,green,WALL)
    m.box(3.975,1.39,-4.887,.207,2.773,.175,frame,WOOD)
    m.box(3.972,1.39,-3.193,.181,2.774,.127,frame,WOOD)
    m.box(3.973,2.553,-4.041,.221,.172,1.683,frame,WOOD)
    m.box(3.854,2.796,-3.999,.063,.239,.576,'2d5552',METAL)
    # The open door rests against the hallway, beyond it another, quieter classroom.
    m.start((4.,0,-4.832),1.319)
    m.box(0,1.251,.641,.103,2.418,1.26,'34574f',WOOD)
    for s in [-1,1]:
        m.box(.061*s,1.682,.638,.026,1.174,.973,'515d56',PAINT)
        m.box(.092*s,1.682,.638,.04,.055,1.058,frame,WOOD)
        m.box(.082*s,.615,.638,.041,.627,.943,green,WOOD)
        m.rod((0,.943,1.151),(.154*s,.943,1.151),.027,bronze)
        m.rod((.139*s,.943,1.15),(.139*s,.943,1.),.018,bronze)
    m.start()
    m.box(5.744,-.124,.11,3.471,.222,35.,'686658',ROAD)
    m.box(5.733,3.647,.11,3.469,.171,35.,'a09880',WALL)
    m.box(7.176,.532,.11,.3,1.042,35.,'526359',WALL)
    m.box(7.176,1.087,.11,.414,.112,35.,'b2ab8e',WALL)
    for j in range(9):
        m.box(7.12,2.2,(j-4)*3.47,.374,2.71,.43,'c6bd9e',WALL)
    for i in range(8):
        x=11.+i*.771
        m.rod((x,-4,-9.4),(x,2.593,-9.4),.073,'544634')
        for j in range(6):
            y=1.+j*.743
            m.rod((x,y,-9.4),(x+.227,y+1.63,-8.77),.981,pick(["485c45","59644a","4c5e42"]),FOLIAGE,8,.36)
    for x in [-19.693,21.026]:
        m.box(x,1.31,0,5.335,15.174,38.124,'9b846f',WALL)
        for y in range(-6,9,3):
            for j in range(14):
                z0=2.7*(j-6)
                xw=x+(2.772 if x<0 else -2.772)
                m.box(xw,y,z0,.263,1.821,1.943,pick(['43575b','52605d','586c73','46484a']),PAINT)
                m.box(xw,y-.918,z0,.624,.136,2.22,plaster,WALL)
                m.box(xw,y+.416,z0,.364,.066,1.942,old,METAL)
                m.box(xw,y,z0,.367,1.954,.061,old,METAL)
    for j in range(8):
        x=u(-12.,-7.46)
        z=u(-8.8,7.42)
        m.rod((x,-4.,z),(x,1.774,z),.103,'484231',WOOD,9,.083)
        for k in range(7):
            a=tau*k/7
            pt=(x+1.114*cos(a),u(1.14,2.433),z+1.19*sin(a))
            m.rod((x,-1.74,z),pt,.054,'635640',WOOD,7,.027)
            m.rod(pt,(pt[0]+.361,pt[1]+1.783,pt[2]+.251),1.168,pick(['45583c','40543f','566647','555c37']),FOLIAGE,7,.743)
    m.finish()
def writing():
    p=Part('Slate')
    p.box(0,1.736,-4.828,5.432,1.974,.102,'264744',WOOD)
    p.box(0,1.73,-4.761,5.267,1.863,.031,'23443f',WALL)
    for s in [-1,1]:
        x=s*2.689
        p.box(x,1.738,-4.763,.082,2.002,.073,'82593d',WOOD)
        for y in [.772,2.679]:
            p.box(x,y,-4.719,.064,.072,.016,bronze,METAL)
        p.box(0,1.733+s*.963,-4.766,5.41,.08,.088,'836343',WOOD)
    p.slab(.0,.712,-4.696,5.561,.055,.353,'825d3e',WOOD,.012,.003)
    p.box(0,.753,-4.53,5.527,.042,.028,oak,WOOD)
    for k in range(28):
        x=u(-2.573,2.492)
        z=u(-4.726,-4.585)
        p.rod((x,.747,z),(x+u(.011,.057),.747,z+u(-.021,.021)),.006,pick(['bad8a9','c29d9e','d2c5a1','e8dec7']),PAPER,8)
    p.box(-2.219,.779,-4.596,.137,.079,.071,'794431',PAPER)
    p.box(-2.219,.82,-4.596,.125,.014,.064,'cbc2a4',PAPER)
    p.box(1.248,.789,-4.641,.182,.089,.127,'445247',FABRIC)
    p.box(1.248,.849,-4.641,.193,.037,.129,'845c48',WOOD)
    for x in [-3.273,3.271]:
        p.box(x,1.756,-4.841,.843,1.276,.083,'496262',WOOD)
        p.box(x,1.759,-4.782,.781,1.193,.04,'af9974',WALL)
        if x>0:
            p.box(x,1.971,-4.748,.543,.714,.061,'c0ac81',PAPER)
            p.box(x,2.273,-4.708,.521,.09,.026,'9c4a35',PAPER)
            for i in range(3):
                p.rod((x-.184+i*.183,2.352,-4.855),(x-.184+i*.183,2.352,-4.667),.019,bronze)
        else:
            p.box(x,1.835,-4.75,.598,.894,.034,'e4d9b5',PAPER,(0.,0.,.017))
            for y in range(12):p.box(x,1.478+y*.051,-4.726,.458,.006,.007,'8a8373')
    for r,c,z in [(.313,'353f3a',-4.825),(.275,'d1ceba',-4.772)]:
        p.rod((0,3.139,-4.906),(0,3.139,z),r,c,PAINT,48)
    for j in range(12):
        a=j*pi/6.
        p.box(.236*cos(a),3.139+.236*sin(a),-4.753,.031,.009,.026,ash,PAINT,(0.,0.,a))
    p.rod((0,3.139,-4.732),(-.104,3.05,-4.732),.014,ash)
    p.rod((0,3.139,-4.733),(.17,3.033,-4.733),.009,ash)
    # No podium left in the room. Only its bright, unscuffed footprint.
    p.box(.0,.001,-4.111,2.371,.006,.639,'afa184',ROAD)
    for k in range(163):
        x=u(-3.344,3.294)
        z=u(-4.737,-4.038)
        p.box(x,.006,z,u(.001,.023),.008,.016,pick(['ded9ad','bfb997','c8bd97','a49571']),PAPER,u(0.,tau))
    p.finish()

def lamps():
    p=Part("JuneBays")
    for x in [-2.463,0,2.463]:
        for z in [-2.553,2.53]:
            for s in [-1,1]:
                p.rod((x+s*.493,3.162,z),(x+s*.493,3.562,z),.011,'554838',METAL,7)
            p.slab(x,3.117,z,1.532,.088,.234,'989781',METAL,.023,.008)
            for s in [-1,1]:
                p.rod((x-.687,3.046,z+s*.057),(x+.687,3.046,z+s*.057),.024,'d5d8bd' if x==0 and z<0 else 'bbb9a7',LAMP if x==0 and z<0 else PAINT,11)
    p.box(0,1.776,4.771,5.213,1.658,.147,'1e423a',WALL)
    for j in [-1,1]:
        p.box(j*2.587,1.782,4.69,.082,1.714,.062,oak,WOOD)
        p.box(0,1.774+j*.802,4.689,5.203,.082,.07,oak,WOOD)
        for x in [-1.92,-.79,.19,1.332,1.993]:
            p.box(x,1.765+j*.668,4.688,.088,.019,.006,'acc0a0',PAPER,(0.,0.,u(-.204,.11)))
    for j in range(26):
        x=u(-2.333,2.363)
        y=u(1.061,2.321)
        p.box(x,y,4.692,u(.028,.182),.019,.005,'4c6a57',WALL,(0.,0.,u(-.372,.542)))
    for i in range(3):
        x=(i-1)*2.579
        p.box(x,2.907,4.743,1.883,.568,.031,'975042',FABRIC)
    p.box(3.446,3.004,4.718,.449,.491,.393,'624730',WOOD)
    p.box(3.446,3.004,4.513,.377,.381,.049,'292e2a',PAINT)
    for j in range(10):p.box(3.446,2.846+.036*j,4.473,.391,.012,.03,oak,WOOD)
    p.pipe([(3.53,3.11,4.66),(3.86,3.271,4.532),(3.921,3.172,-4.8),(3.53,3.04,-4.842)],.015,'3f4b44')
    p.finish()
    for j in range(2):
        p=Part("SummerFan"+str(j))
        p.rod((0,0,0),(0,.619,0),.014,'5a5244')
        p.rod((0,-.096,0),(0,.018,0),.12,'40564e',METAL,22)
        for k in range(3):
            p.start((0.,0.,0.),tau*k/3)
            p.slab(.354,-.048,0,.573,.016,.142,'5c655a',METAL,.033,.005,(-.109,0,0),2)
        p.finish(((-1)**j*1.116,2.981,(-1)**j*1.286))

def bucket():
    p=Part("OldBucket")
    for c,h,r in [(green,.012,.134),('e0d8b6',.029,.145),(green,.308,.202),('b9d2b1',.319,.209)]:
        p.rod((0,h,.0),(0,h+.017,.0),r,c,METAL,27)
    p.rod((0,.017,.0),(0,.31,.0),.138,'d0c7a3',METAL,27,.199)
    p.rod((0,.336,0),(0,.339,0),.186,'606960',PAINT,28)
    p.pipe([(.201*cos(t*pi/19),.242+.227*sin(t*pi/19),.031*sin(t*pi/19)) for t in range(20)],.006,cap)
    p.pipe([(.201*cos(t*pi/19),.242+.227*sin(t*pi/19),.031*sin(t*pi/19)) for t in range(8,13)],.016,oak,WOOD)
    for i in range(7):
        p.rod((0,.112+i*.02,.166+i*.004),(0,.112+i*.02,.173+i*.004),.045 if i in [1,5] else .027,'8c4432',PAINT,10)
    p.finish((4.835,.0,-3.691))
    p=Part("RedRag")
    # Rumpled washcloth with woven border; hangs a little below the brush.
    for i in range(17):
        x=(i-8)*.019
        d=.016*cos(5.161*i)
        p.box(x,-.043+u(-.016,.023),d,.021,.221+u(-.017,.026),.028,pick(['97795c','ae8667','bd987c','a77861']),FABRIC,(.113,u(-.124,.122),-.05))
        for j in range(2):
            p.box(x+.005,-.119+j*.021+.004*cos(i),.026+d,.023,.011,.017,'944f41',FABRIC,(-.061,.015,-.104))
    p.finish((1.452,.729,-4.371))
    p=Part('RagBack')
    p.slab(.0,0,.0,.282,.151,.093,'654733',WOOD,.017,.007)
    p.slab(.0,0,-.038,.31,.173,.042,'633e31',FABRIC,.008,.001)
    p.finish()
def leaving():
    p=Part("NewNotices")
    for i in range(6):
        y=.211+i*.364
        p.rod((-3.171,y+.178,3.911),(-3.171,y+.178,4.811),.013,cap)
        p.slab(-3.189,y,4.317,.712,.035,.819,oak,WOOD,.025,.006)
        for k in range(4):
            p.box(-3.217+u(-.042,.036),y+.054+.067*k,4.247,.589,.066,.663,pick([ash,paper,ivory,'a6855b','a28f74']),PAPER,u(-.085,.073))
        for k in range(2):
            p.box(-3.223+k*.251,y+.142,3.865,.024,.273,.033,'76563e',WOOD)
    for s in [-1,1]:
        for t in [-1,1]:
            p.box(-3.167+s*.336,1.142,4.302+t*.395,.042,2.27,.044,frame,METAL)
    # Three abandoned umbrellas and a rubber wash basin in the corridor.
    for i in range(3):
        x=4.667+.209*i
        z=-1.251+i*.357
        p.rod((x,.017,z),(x-.37,.886,z),.011,cap)
        p.pipe([(x-.37-.085*(1.-cos(t*pi/9)),.88+.07*sin(t*pi/9),z) for t in range(10)],.012,oak,WOOD)
        p.rod((x-.063,.153,z),(x-.29,.697,z),.029,pick(['295660','814b3f','696b79']),FABRIC,12,.083)
    p.rod((5.765,.0,-1.207),(5.765,.154,-1.207),.22,'803a34',PAINT,19,.301)
    p.rod((5.765,.154,-1.207),(5.765,.161,-1.207),.282,'545449',PAINT,19)
    # The same window desk, but with pins, a broad nib and a stack of address slips.
    x=-2.689
    z=.019
    for j in range(6):
        p.box(x+.103,.796+j*.0017,z-.017,.249,.0016,.164,pick(['cdb594','ccc6a6','fbebca']),PAPER,u(-.171,.063))
    p.rod((x-.217,.802,z-.079),(x-.104,.802,z+.041),.006,'374b67',PAINT,9)
    for i in range(4):
        p.box(x+.073,.808,z-.055+.021*i,.161,.001,.0012,'ad9566')
    p.finish()
    p=Part("ExamTag")
    p.box(0,.002,.131,.179,.003,.079,'ddcda1',PAPER)
    p.box(0,.004,.128,.169,.001,.068,'b7a785',PAPER)
    p.box(0,.005,.128,.163,.001,.063,'d4c197',PAPER)
    p.finish()
    p=Part("Hollow")
    p.slab(0,.479,0,.068,.721,.048,ash,METAL,.006,.002)
    p.box(0,.997,0,.647,.342,.021,'beaf8d',PAPER)
    p.box(0,.997,.014,.611,.316,.009,'d7c9ab',PAPER)
    p.finish()
walls()
lamps()
writing()
bucket()
leaving()
output("DrySlate06",(1.32,1.486,3.839),(0.,1.397,-4.466))
