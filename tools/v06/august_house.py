"""The two households and the present-day parcel shop. Metres, Y up."""
from seeds import *
def ridges(p,w,depth,y,base,trim):
    # Terracotta facing and overlapping round tile ends.
    a=.231; h=depth*.235
    p.box(0,y+h*.52,-depth,w,h,2*depth,base,WALL)
    for s in [-1,1]:
        p.box(0,y+h*.5,-depth+s*depth*.5,w+.41,.159,depth*1.155,trim,WALL,(a*s,0,0))
        p.box(0,y-.108,-depth+s*(depth+.154),w+.519,.102,.105,"675143",WOOD)
        for i in range(int(w/.25)+2):
            x=-w*.5+i*.25-.143
            p.rod((x,y+h+.051,-depth),(x,y+.044,-depth+s*(depth+.232)),.077,trim,WALL,6)
    p.rod((-w*.5-.306,y+h+.119,-depth),(w*.5+.306,y+h+.119,-depth),.134,trim,WALL,9)

def brick(p,x,y,z,w,h,d,back="85604b"):
    # Mortar highlights are broken up along the foot of the wall.
    p.box(x,y+h*.5,z,w,h,d,back,WALL)
    for i in range(int(h/.104)):
        p.box(x,y+(i+.5)*.104,z+d*.5+.002,w,.009,.005,'ad9580',ROAD)
        for j in range(int(w/.296)-1):
            k=x-w*.5+(j+1)*.296+.145*(i%2)
            if rng.random()<.194:
                p.box(k,y+(i+1)*.104,z+d*.5+.006,.243,.092,.013,pick(['944e3e','966347','ac7b59','78483d','a77861']),WALL)
            elif rng.random()<.536:
                p.box(k+.139,y+(i+1)*.104,z+d*.5+.003,.011,.096,.009,'b29277',ROAD)
def pane(p,x,y,z,w,h,n=3):
    p.box(x,y,z,w+.085,h+.092,.074,'625853',METAL)
    p.box(x,y,z+.039,w,h,.023,'354c55',METAL)
    for j in range(n+1):p.box(x-w*.5+w*j/n,y,z+.078,.042,h+.052,.056,'c7c7b9',METAL)
    for v in [-h*.5,h*.22,h*.5]:p.box(x,y+v,z+.084,w+.054,.054,.06,'d6d8c9',METAL)
    for i in range(n):
        a=x-w*.5+w*(i+.5)/n
        p.box(a,y+h*.352,z+.061,w/n-.039,h*.229,.012,'667984',METAL)
        if i==0 or i==n-1:
            p.box(a+.087*(1 if i else -1),y-h*.154,z+.067,w/n*.54,h*.66,.014,'95837a' if i else 'b49185',FABRIC)
    p.box(x,y-h*.5-.065,z+.151,w+.265,.083,.306,'b6b3a5',WALL)
def solar(p,x,y,z):
    p.rod((x-1.28,y+.714,z),(x+1.28,y+.714,z),.234,'babfc1',METAL,14)
    for s in [-1,1]:
        p.pipe([(x+s*1.104,y-.532,z+.018),(x+s*1.104,y+.691,z),(x+s*1.104,y-.521,z+1.606)],.045,"733e3a",METAL)
    for i in range(17):
        a=x-1.05+i*.129
        p.rod((a,y+.608,z+.06),(a,y-.483,z+1.594),.047,'263b52',METAL,7)
    p.rod((x-1.26,y-.49,z+1.56),(x+1.26,y-.49,z+1.56),.084,'804731',METAL,9)
    p.rod((x-1.258,y+.708,z),(x-1.17,y+.708,z),.24,'8e433c',METAL,13)
def step_stool(p,x,z):
    p.slab(x,.339,z,.434,.059,.319,'ac7040',WOOD)
    for s in [-1,1]:
        p.box(x+s*.149,.159,z,.047,.339,.269,'8d5532',WOOD,(0,0,.13*s))
    p.box(x,.211,z,.352,.073,.043,'c18153',WOOD)

def door():
    # Face +X. The moving wings own their handle, faded pasted couplet and studs.
    p=Part('Lintel').start((-2.435,0,-5.39),pi/2)
    for s in [-1,1]:
        p.box(s*1.235,1.33,0,.41,2.66,.704,'7a5d48',WALL)
        p.box(s*1.235,.232,0,.46,.464,.764,'948e7b',ROAD)
        p.box(s*1.235,1.426,.367,.208,1.79,.009,'a03624',PAPER)
        p.box(s*1.235,2.455,0,.51,.097,.854,'595242',WALL)
        p.box(s*1.235,2.617,.051,.664,.128,.927,'74604e',WOOD)
    p.box(0,2.42,0,2.59,.481,.35,'634536',WOOD)
    p.box(0,2.448,.217,1.723,.235,.012,'943327',PAPER)
    p.box(.773,2.086,.231,.63,.253,.029,'225472',METAL)
    p.box(0,2.821,0,3.383,.303,1.094,'4e4742',WOOD)
    p.box(0,2.997,0,3.596,.117,1.385,'545453',WALL)
    for i in range(-11,12):
        p.rod((i*.152,3.13,-.639),(i*.152,3.026,.736),.072,'686660',WALL,7)
    p.box(0,3.166,-.579,3.639,.134,.145,'675f56',WALL)
    # Red cotton loop and spare key under the left eave.
    p.pipe([(-1.189,2.486,.421),(-1.158,2.366,.441),(-1.213,2.339,.446),(-1.189,2.486,.421)],.009,'cd4031',FABRIC)
    p.rod((-1.182,2.339,.455),(-1.197,2.226,.465),.011,'c5b284',METAL)
    p.finish()
    for s,title in [(-1,"SouthWing"),(1,"NorthWing")]:
        p=Part(title)
        for j in range(7):
            u=-s*(.079+.1451*j)
            p.box(u,1.08,.0,.144,2.128,.091,pick(['7d4b33','754131','804631','834631','71422d']),WOOD)
        for v in [.261,1.069,1.964]:
            p.box(-s*.518,v,0,1.006,.126,.148,'523f34',WOOD)
            for i in range(6):
                u=-s*(.107+i*.163)
                p.rod((u,v,.062),(u,v,.094),.018,'423936',METAL)
        p.box(-s*.605,1.468,.052,.453,.453,.008,'ad4025',PAPER,(0,0,pi*.25))
        p.rod((-s*.857,1.202,.049),(-s*.857,1.202,.096),.082,'3b3730',METAL,11)
        p.pipe([(-s*.857+.08*cos(i*tau/14),1.136+.08*sin(i*tau/14),.113) for i in range(14)],.011,"342f2b",METAL,7,True)
        p.finish((-2.427,0,-5.39-s*1.021))
    p=Part("Rust").start((0,0,0),pi/2)
    p.box(0,1.024,.095,.676,.068,.038,'443c2e',METAL)
    p.pipe([(.006,.99,.157),(.006,1.071,.147),(-.056,1.084,.15),(-.055,.982,.146)],.009,'6a5c4b',METAL)
    p.slab(-.024,.963,.152,.116,.091,.06,'8b633a',METAL,.009)
    p.finish((-2.427,0,-5.39))

def house():
    door()
    p=Part("YardWalls")
    p.box(-8.27,-.105,-5.227,11.87,.204,9.504,'b1a18a',ROAD)
    for z in [-10.18,-.494]:
        p.start((-8.173,0,z),pi if z> -1 else 0)
        brick(p,0,0,0,12.05,2.243,.258)
        p.box(0,2.26,0,12.068,.082,.328,'676157',WALL)
    for s,z,w in [(-1,-2.156,3.426),(-1,-8.686,3.854),(1,-5.324,9.709)]:
        p.start((-14.016 if s>0 else -2.44,0,z),pi/2*s)
        brick(p,0,0,0,w,2.103,.293)
        p.box(0,2.117,0,w+.08,.135,.375,'6f6459',WALL)
        if s==-1:p.box(0,1.285,-.162,w,1.175,.061,'baae94',WALL)
    # Window glass, the half-open screen door and a roof-mounted heater.
    p.start((-8.212,0,-9.83))
    p.box(0,1.613,-2.514,11.606,3.32,5.026,'b79e84',WALL)
    brick(p,0,.0,.089,11.522,.679,.217)
    for k in range(5):p.box(0,.777+k*.528,.057,11.515,.512,.126,'d0c4a9',WALL)
    p.box(0,.088,.432,11.37,.172,.983,'a3a193',ROAD)
    p.box(0,.198,.42,11.39,.074,.961,'c6ba9e',ROAD)
    p.box(-.528,.066,1.108,2.588,.137,.419,'948873',ROAD)
    for x,w in [(-3.687,2.808),(1.848,2.31),(4.228,1.507)]:pane(p,x,1.824,.144,w,1.685,2 if w<1.6 else 4)
    p.box(-.564,1.513,.119,1.676,2.54,.21,'4e3f37',WOOD)
    p.box(-.563,1.415,.232,1.332,2.341,.019,'212829',FABRIC)
    for s in [-1,1]:
        p.box(-.553+s*.72,1.413,.276,.093,2.335,.087,'964735',WOOD)
        p.box(-.562+s*.911,1.508,.153,.137,1.945,.015,'b54934',PAPER)
        p.box(-.551+s*.295,1.439,.294,.501,2.209,.044,'766c5c',FABRIC,(0,.224*s,.052*s))
    p.box(-.552,2.835,.159,1.671,.179,.026,'bd4932',PAPER)
    p.box(0,3.095,.256,11.948,.187,.743,'67483a',WOOD)
    ridges(p,11.787,2.95,3.239,'a18770','595854')
    solar(p,2.11,4.291,-2.235)
    for j in range(12):
        a=2.4+.111*j
        p.box(a,1.657,.264,.027,1.167,.067,'a2a89a',METAL)
    p.box(-4.316,2.751,.562,1.176,.629,.682,'d1c5a4',METAL)
    p.rod((-4.51,2.771,.901),(-4.51,2.771,.931),.239,'59605a',METAL,15)
    for i in range(-2,3):
        p.box(-4.51,2.771+.082*i,.941,.453,.014,.016,'bbb59f',METAL)
    p.pipe([(-3.791,2.83,.702),(-3.23,2.761,.363),(-3.021,1.115,.296),(-3.141,.315,.274)],.039,'a59d86',METAL)
    step_stool(p,1.103,1.519)
    p.box(1.168,.404,1.51,.128,.015,.187,'252d32',METAL,.22)
    p.box(1.168,.412,1.51,.113,.003,.16,'497580',LAMP,.22)
    # Loose fabric shoes, preserves in jars and an enamel washbasin.
    for s in [-1,1]:
        p.slab(-.817+.12*s,.269,.612,.112,.075,.273,'353640',FABRIC,.05,.02,.122*s)
    for i in range(4):
        a=-4.65+.315*i
        p.rod((a,.239,.586),(a,.511,.586),.124,'855530',PAINT,10,.089)
        p.rod((a,.497,.586),(a,.549,.586),.099,'945133',FABRIC,10)
    p.rod((3.031,.241,.741),(3.031,.391,.741),.163,'efe1c4',METAL,17,.249)
    p.rod((3.031,.381,.741),(3.031,.412,.741),.251,'a03d32',METAL,17)
    p.rod((3.031,.41,.741),(3.031,.417,.741),.235,'88998d',METAL,17)
    p.finish()

def garden():
    p=Part('KitchenGarden')
    p.box(-12.226,.045,-5.21,3.284,.12,6.98,'694d39',ROAD)
    for i in range(30):
        p.box(-10.596,R(.016,.058),-8.55+.234*i,.16,.215,.219,pick(['986045','854d3b','a45e46']),ROAD,R(-.043,.046))
    # Teepees of climbing beans with violet flowers, and squash with amber bells.
    for i in range(5):
        x=-11.33-i*.218;z=-7.926+i*1.128
        for s in [-1,1]:
            p.rod((x+s*.57,.033,z),(x-s*.14,2.157,z+.09),.03,"af8656",WOOD,7,.017)
            pts=[]
            for j in range(14):
                y=.11+j*.14
                pt=V((x+s*(.575-.323*y)+.053*cos(j*2),y,z+.073*sin(j*2)))
                pts.append(pt)
                blade(p,pt,2.4*j,.102,.246,.093,.011,pick(['7e8c47','637842','819142','92a447']))
                if j%3==0:p.rod(pt,(pt.x+.035,y-.173,pt.z+.006),.014,'8c994f',FOLIAGE,6,.007)
            p.pipe(pts,.01,'859152',FOLIAGE,5)
        for j in range(11):
            a=R(0,tau)
            v=V((-11.328+.379*cos(a),R(.206,.669),z+.677*sin(a)))
            p.rod((-11.362,.069,z),v,.014,'899335',FOLIAGE,6)
            blade(p,v,a,.189,.387,.096,-.11,pick(['778333','70823a','577038','818d46']))
        for j in range(3):
            oval(p,(-11.087+R(-.27,.149),.256,z+R(-.46,.452)),(.178,.142,.157),pick(['bc7131','eda72f','989337']),PAINT,0,10,5,.09)
    p.rod((-11.201,1.781,-8.39),(-12.286,1.781,-2.792),.033,'99683c',WOOD)
    # Old excavator bucket turned upright, still holding rain.
    p.start((-12.126,0,-1.697),.727)
    for j in range(6):
        a=j*pi*.106
        p.box(0,.611-.514*sin(a),-.232+.553*(1.-cos(a)),1.453,.321,.136,'995c2a',METAL,(a,0,0))
    for s in [-1,1]:
        p.box(s*.681,.416,.123,.119,.577,.75,'91572e',METAL)
        p.rod((s*.459,.567,-.364),(s*.459,.567,-.18),.149,'674137',METAL,11)
    for j in range(6):p.box(.61-.236*j,.206,.772,.141,.16,.496,'794e39',METAL,(-.38,0,0))
    p.box(0,.235,.314,1.21,.023,.692,'728985',METAL)
    p.start()
    # Coil from a brick tap beside the window down to the vegetable patch.
    p.rod((-5.43,0,-8.227),(-5.43,.79,-8.227),.054,'b0aca0',METAL,11)
    p.rod((-5.43,.801,-8.227),(-5.43,.801,-8.012),.046,'94835b',METAL,9)
    p.rod((-5.517,.884,-8.127),(-5.338,.884,-8.127),.019,'ab412d',METAL)
    p.pipe([(-5.43,.801,-8.04),(-5.43,.713,-7.949),(-5.48,.132,-7.9),(-5.43,.032,-7.84),(-5.301,.028,-7.786),(-4.43,.028,-7.533),(-4.49,.028,-7.017),(-4.803,.028,-6.653),(-5.13,.026,-6.528),(-6.53,.027,-6.984),(-7.941,.021,-6.83),(-8.499,.021,-6.54)],.024,'568988',PAINT,8)
    for j in range(3):
        p.pipe([(-8.421+.369*cos(i*tau/22),.032+j*.041,-6.174+.372*sin(i*tau/22)) for i in range(22)],.023,'518780',PAINT,9,True)
    p.pipe([(-8.197,.124,-5.886),(-7.987,.079,-5.653),(-8.173,.039,-5.434),(-8.684,.027,-5.42)],.024,'56817e',PAINT,9)
    p.finish()

def village_shop():
    # Sheltered store at the stop, faces west. A parcel shelf should look in use.
    p=Part("OneShop").start((7.87,0,12.463),-pi/2)
    p.box(0,1.829,-3.62,9.861,3.742,7.27,'ddd5bf',WALL)
    for i in range(7):p.box(0,.089+i*.146,.031,9.859,.137,.075,'a97255',WALL)
    pane(p,-3.023,1.659,.121,2.951,1.863,4)
    for s in [-1,1]:
        p.box(s*.607,1.36,.086,1.163,2.712,.138,'3b4751',METAL)
        p.box(s*.108,1.22,.227,.054,.79,.084,'c2b997',METAL)
    for x in [-1.203,.0,1.201]:p.box(x,1.371,.129,.043,2.767,.088,'c6c6b9',METAL)
    p.box(0,3.248,.175,10.13,1.071,.354,'1f585a',METAL)
    p.box(0,3.841,.179,10.276,.118,.682,'8b8980',METAL)
    p.box(0,2.615,.892,9.981,.043,1.835,'904037',FABRIC,(.132,0,0))
    for i in range(12):
        p.box(-4.694+.809*i,2.634,.894,.407,.032,1.838,'d5c8a8',FABRIC,(.132,0,0))
    # The awning slopes down to the front trim above the freezer.
    p.box(0,2.484,1.791,10.06,.232,.078,'913c30',METAL)
    for s in [-1,1]:p.rod((s*4.677,0,1.673),(s*4.677,2.55,1.673),.041,'797267',METAL)
    p.slab(-2.959,.447,.906,2.026,.874,.896,'b3c7c3',METAL,.05,.02)
    p.slab(-2.959,.896,.906,2.054,.076,.951,'e0d9c6',METAL)
    for s in [-1,1]:p.slab(-2.959+.481*s,.931,.906,.917,.021,.827,'638388',METAL)
    p.box(-2.959,.486,1.369,1.997,.657,.023,'af4839',METAL)
    p.rod((-2.253,.491,1.384),(-2.253,.491,1.396),.209,'eadfc1',PAPER,20)
    for s in [-1,1]:
        p.box(2.983+s*1.539,1.14,.793,.049,2.284,.85,'36484a',METAL)
    for j in range(4):
        p.box(2.983,.151+.55*j,.784,3.077,.041,.862,'426064',METAL)
        u=1.526
        while u<4.21:
            w=min(4.463-u,R(.284,.792))
            h=R(.194,.476);d=R(.251,.669);a=u+w*.5
            p.box(a,.182+.55*j+h*.5,.839,w,h,d,pick(['b58c60','c9b493','9f7c57','546169','e3d6ac']),PAPER)
            p.box(a,.182+.55*j+h*.5,.837,.071,h+.007,d+.009,'a78050',PAPER)
            p.box(a+.035,.182+.55*j+h*.57,.85+d*.5,.163,.086,.007,'f0e4cd',PAPER)
            u+=w+R(.019,.12)
    p.box(2.985,2.266,.849,3.13,.345,.421,'285479',METAL)
    # Simple printed payment sign, intentionally no scannable code.
    p.box(-1.389,1.643,.36,.329,.462,.064,'30695a',METAL)
    p.box(-1.389,1.654,.396,.241,.248,.011,'e6e4cf',PAPER)
    for j in range(6):
        for i in range(6):
            if rng.random()<.58:p.box(-1.486+i*.039,1.557+.039*j,.404,.038,.038,.01,'37433a',PAPER)
    p.finish()

def little_homes():
    for j,name in enumerate(["TileHouse","Porcelain","Shed"]):
        p=Part(name)
        shade=['a56b4b','c8c8b9','9c845d'][j]
        y=[3.16,5.831,2.825][j]
        p.box(0,y*.5,-3.207,9.498,y,6.415,shade,WALL)
        p.box(0,.306,.028,9.593,.612,.145,'71665d',WALL)
        for k in range(1+int(j==1)):
            for x in [-2.889,2.889]:
                pane(p,x,1.542+2.584*k,.018,2.408,1.518)
        p.box(.0,1.143,.11,1.629,2.296,.154,'573936' if j!=1 else '455761',METAL)
        for a in [-1,1]:
            p.box(.923*a,1.251,.104,.144,1.946,.023,'a5372c',PAPER)
            p.box(.131*a,1.037,.23,.05,.557,.06,'ad8755',METAL)
        p.box(0,2.426,.241,2.184,.093,.629,'615d51',WALL)
        if j==1:
            for i in range(18):
                p.box(i*.513-4.32,2.924,.023,.012,5.661,.009,'9d9d8a',WALL)
            for i in range(15):
                p.box(0,.747+i*.33,.021,9.51,.01,.012,'a7aa9f',WALL)
            p.box(0,5.904,-3.148,9.894,.29,7.36,'776c5c',WALL)
            p.box(0,5.859,.478,9.917,.077,.121,'ba4232',METAL)
            solar(p,-1.27,6.592,-3.8)
        elif j==0:
            ridges(p,9.634,3.269,y+.101,shade,'595453')
        else:
            p.box(0,y+.116,-3.121,9.789,.206,7.016,'386d7b',METAL,(.022,0,0))
        p.finish()

def ebike():
    p=Part("Delivery")
    for z in [-.606,.641]:
        pts=[(0,.271+.252*sin(i*tau/18),z+.252*cos(i*tau/18)) for i in range(18)]
        p.pipe(pts,.051,'272c2b',PAINT,7,True)
        p.rod((-.052,.273,z),(.052,.273,z),.209,'675e56',METAL,15)
        p.rod((-.053,.273,z),(.053,.273,z),.143,'50514a',METAL,15)
        for s in [-1,1]:
            p.rod((s*.072,.264,z),(s*.095,.684,z*.742),.037,'292b2c',METAL)
    p.slab(0,.334,.001,.341,.172,.557,'4b7778',METAL,.09)
    p.slab(0,.536,-.432,.384,.448,.781,'597e7e',METAL,.077)
    p.slab(0,.786,-.407,.446,.114,.766,'2f2a26',FABRIC,.081)
    p.slab(0,.653,.373,.338,.74,.153,'679191',METAL,.051,.009,(-.254,0,0))
    p.slab(0,1.013,.343,.396,.232,.248,'567673',METAL,.058,.011)
    p.rod((0,1.037,.442),(0,1.037,.478),.088,'d1c7ac',METAL,12)
    p.pipe([(-.399,1.116,.174),(-.265,1.117,.321),(.264,1.117,.321),(.404,1.117,.174)],.023,'343c39',METAL)
    for s in [-1,1]:
        p.rod((s*.201,1.062,.316),(s*.331,1.356,.369),.013,'abaea6',METAL)
        oval(p,(s*.346,1.349,.377),(.093,.053,.032),'3d524f',METAL)
    p.box(0,1.022,-.618,.511,.384,.439,'d4b34b',METAL)
    p.box(0,1.204,-.617,.547,.061,.475,'9a7734',METAL)
    p.finish((5.177,0,15.191))

def houses():
    little_homes(); village_shop();ebike()
    house(); garden()
