"""The two households and the county post room in 2001. Metres, Y up."""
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
def roof(p,x,h,z):
    # A crooked TV aerial and its lead instead of a bank of glass tubes.
    p.rod((x,h-1.35,z),(x+.067,h+1.771,z),.027,"554c42",METAL)
    p.rod((x-.739,h+1.799,z-.423),(x+.831,h+1.707,z+.401),.019,"776950",METAL)
    for i in range(8):
        q=i/7.;a=x-.701+1.423*q;b=z-.399+.772*q
        r=.611-.299*q
        p.rod((a-.5*r,h+1.797-.098*q,b+r),(a+.5*r,h+1.797-.098*q,b-r),.012,"8c8978",METAL,6)
    p.pipe([(x-.158,h+.276,z),(x-.074,h+1.647,z),(x-.511,h+1.706,z-.259)],.013,"372d29",METAL)
    p.pipe([(x-1.49,h-.652,z-.48),(x+.028,h+1.189,z),(x+1.54,h-.753,z+.417)],.009,"726550",METAL)

def granny_phone(p):
    # Two cracked bricks, a red landline, spiral cord, curled paper under its foot.
    step_stool(p,1.103,1.519)
    for j in range(2):
        p.box(1.103,.371+.051*j,1.493,.233,.048,.159,"8f513c" if j else "b5674b",WALL,-.017*j)
    p.box(1.034,.446,1.506,.099,.002,.135,"e6e0cd",PAPER,-.22)
    p.slab(1.113,.467,1.509,.219,.052,.181,"872d20",PAINT,.013,.006)
    p.slab(1.113,.493,1.506,.217,.029,.179,"b03b30",PAINT,.013,.006,(.104,0,0))
    for a in range(4):
        for b in range(3):
            p.box(1.091+b*.027,.516-.003*a,1.489+a*.025,.021,.008,.017,"e9ddbb",PAINT,(.111,0,0))
    p.box(1.119,.523,1.46,.079,.004,.025,'e4d4a4',PAPER,(.104,0,0))
    p.box(1.12,.526,1.461,.054,.002,.006,'58483b',PAINT,(.104,0,0))
    p.pipe([(.981,.532,1.434),(1.03,.569,1.424),(1.144,.563,1.416),(1.208,.549,1.411),(1.239,.534,1.413)],.019,'ad321f',PAINT,10)
    for a in [1.007,1.222]:p.slab(a,.534,1.422,.057,.051,.066,'962d20',PAINT,.017,.005)
    turns=[(.969,.528,1.438)]
    for i in range(90):
        f=i/89.; t=f*18*pi
        turns.append((.868+.089*(1.-f)**3+.009*cos(t),.52-.263*f+.009*sin(t),1.453+.102*f))
    turns += [(.856,.239,1.642),(.873,.29,1.71),(.981,.385,1.696),(1.082,.449,1.594)]
    p.pipe(turns,.0039,"453e35",PAINT,5)
    p.pipe([(1.227,.466,1.489),(1.388,.061,1.459),(1.521,.044,1.19),(1.543,.247,.916),(1.569,.287,.351),(1.562,1.131,.258),(1.561,1.197,.1)],.008,"303235",PAINT)

def cloths(p):
    # Draped striped towels, a fly-swatter and the clothesline.
    p.rod((-5.533,2.491,.554),(-1.69,2.632,.52),.013,'8b7041',FABRIC)
    p.pipe([(-5.484,2.496,.111),(-5.533,2.491,.554)],.031,"4e3d29")
    p.pipe([(-1.71,2.624,.131),(-1.69,2.632,.52)],.029,"4f3f35")
    for j,c in enumerate(['9baab0','cbb587','aab595']):
        x=-5.11+j*.592;y=2.506+j*.021
        p.box(x,y-.386,.568,.447,.77,.028,c,FABRIC,(.109,0,.03))
        for k in range(2):
            p.box(x+.012,y-.689+.027*k,.621,.446,.013,.018,'8b6359',FABRIC,(.109,0,.03))
            p.box(x-.16+k*.321,y,.55,.026,.089,.038,'9b7353',WOOD)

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
    # Break the south wall at the old sunflower path, facing the river.
    for x,z,w in [(-10.67,-.494,7.056),(-3.788,-.494,3.298)]:
        p.start((x,0,z),pi if z> -1 else 0)
        brick(p,0,0,0,w,2.243,.258)
        p.box(0,2.26,0,w+.018,.082,.328,'676157',WALL)
    # A real opening at the west end of the yard for the iron orchard gate.
    for s,z,w in [(-1,-2.156,3.426),(-1,-8.686,3.854),(1,-8.21,3.937),(1,-2.381,3.823)]:
        p.start((-14.016 if s>0 else -2.44,0,z),pi/2*s)
        brick(p,0,0,0,w,2.103,.293)
        p.box(0,2.117,0,w+.08,.135,.375,'6f6459',WALL)
        if s==-1:p.box(0,1.285,-.162,w,1.175,.061,'baae94',WALL)
    # Window glass, the half-open screen door and a crooked aerial.
    p.start((-8.212,0,-9.83))
    # The front room is entered without a cut. Frames and fanlights
    # remain at the original coordinates, including the paper fish.
    for sign in [-1,1]:
        p.box(sign*5.71,1.613,-2.514,.178,3.32,5.038,'ad997a',WALL)
    p.box(0,1.613,-4.931,11.606,3.32,.193,'b79e84',WALL)
    p.box(0,2.983,.0,11.606,.611,.195,'c3b696',WALL)
    for l,r in [(-5.8,-1.228),(.122,5.8)]:
        brick(p,(l+r)/2,0,.089,r-l,.679,.217)
        p.box((l+r)/2,.842,.034,r-l,.321,.157,'cfc0a6',WALL)
    for l,r in [(-5.8,-5.084),(-2.29,-1.228),(.122,.731),(2.98,3.506),(4.951,5.8)]:
        p.box((l+r)/2,1.839,.048,r-l,1.726,.175,'cfc0a6',WALL)
    p.box(0,.088,.432,11.37,.172,.983,'a3a193',ROAD)
    p.box(0,.198,.42,11.39,.074,.961,'c6ba9e',ROAD)
    p.box(-.528,.066,1.108,2.588,.137,.419,'948873',ROAD)
    for x,w in [(-3.687,2.808),(1.848,2.31),(4.228,1.507)]:
        n=2 if w<1.6 else 4
        for j in range(n+1):
            p.box(x-w*.5+w*j/n,1.824,.07,.051,1.716,.262,'bfbcb0',METAL)
        for y in [.997,2.246,2.65]:p.box(x,y,.075,w+.062,.057,.29,'cfc7b7',METAL)
        for i in range(n):
            a=x-w*.5+w*(i+.5)/n
            p.box(a,2.454,.072,w/n-.035,.36,.029,'667984',METAL)
        p.box(x,.939,.052,w+.139,.097,.473,'b6b3a5',WALL)
    p.box(-.553,2.671,.144,1.578,.187,.237,'65402d',WOOD)
    for s in [-1,1]:
        p.box(-.553+s*.721,1.413,.048,.094,2.335,.576,'864c37',WOOD)
        p.box(-.562+s*.911,1.508,.153,.137,1.945,.015,'b54934',PAPER)
        # The mesh screen is tied back against the jambs. The thread
        # curtain in BlueRoom08 parts as either walker crosses.
        p.box(-.553+s*.737,1.412,-.349,.749,2.291,.046,'403d33',FABRIC,s*1.701)
        p.box(-.553+s*.796,1.352,-.712,.056,2.266,.065,'73543b',WOOD)
        for y in [.293,1.226,2.541]:
            p.box(-.553+s*.743,y,-.34,.748,.055,.067,'765741',WOOD,s*1.706)
    p.box(-.552,2.835,.159,1.671,.179,.026,'bd4932',PAPER)
    p.box(0,3.095,.256,11.948,.187,.743,'67483a',WOOD)
    ridges(p,11.787,2.95,3.239,'a18770','595854')
    roof(p,2.11,4.291,-2.235)
    for j in range(12):
        a=2.4+.111*j
        p.box(a,1.657,.264,.027,1.167,.067,'a2a89a',METAL)
    cloths(p)
    granny_phone(p)
    # Loose fabric shoes, preserves in jars and an enamel washbasin.
    for s in [-1,1]:
        p.slab(-1.537+.12*s,.269,.612,.112,.075,.273,'353640',FABRIC,.05,.02,.122*s)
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
        if -6.37<-8.55+.234*i<-4.184:continue
        p.box(-10.596,R(.016,.058),-8.55+.234*i,.16,.215,.219,pick(['986045','854d3b','a45e46']),ROAD,R(-.043,.046))
    # Teepees of climbing beans with violet flowers, and squash with amber bells.
    for i in range(5):
        if i in (2,3):continue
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
    p.rod((-11.201,1.781,-8.39),(-11.832,1.781,-6.472),.033,'99683c',WOOD)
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
    # Dog-eared account book hanging by a wire.
    p.box(-1.389,1.642,.36,.342,.438,.063,'5a3424',WOOD)
    p.box(-1.389,1.64,.401,.298,.372,.041,'b3a266',PAPER,.016)
    p.box(-1.389,1.635,.424,.279,.36,.01,'dfcdad',PAPER)
    for j in range(12):
        p.box(-1.389,1.496+j*.024,.433,.271,.002,.005,'876e57',PAPER)
        if j not in [3,6,10]:
            p.box(-1.461,1.506+j*.024,.436,R(.077,.107),.003,.005,'3c4252',PAPER)
            p.box(-1.326,1.506+j*.024,.435,R(.02,.058),.007,.003,'685456',PAPER)
    p.box(-1.307,1.621,.429,.002,.341,.013,'8b4d46',PAPER)
    p.rod((-1.399,1.797,.381),(-1.389,1.797,.447),.012,'564b3d')
    p.pipe([(-1.399,1.811,.443),(-1.454,1.913,.439),(-1.603,1.803,.443),(-1.579,1.599,.441)],.004,'5a4938')
    p.rod((-1.579,1.601,.441),(-1.54,1.497,.436),.008,'a54e49',WOOD,6)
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
            roof(p,-1.27,6.592,-3.8)
        elif j==0:
            ridges(p,9.634,3.269,y+.101,shade,'595453')
        else:
            p.box(0,y+.116,-3.121,9.789,.206,7.016,'386d7b',METAL,(.022,0,0))
        p.finish()

def post_cycle():
    p=Part("Delivery")
    frame="2f4943"
    for z in [-.546,.546]:
        for rr,r,c in [(.332,.023,'262625'),(.308,.01,'969388')]:
            pts=[(0,.35+rr*sin(i*tau/32),z+rr*cos(i*tau/32)) for i in range(32)]
            p.pipe(pts,r,c,METAL,7,True)
        for j in range(18):
            t=j*tau/18
            p.rod(((-1)**j*.033,.35,z),(0,.35+.305*sin(t),z+.305*cos(t)),.0035,'898579',METAL,5)
        p.rod((-.066,.35,z),(.066,.35,z),.031,'7d7365',METAL,9)
        for sign in [-1,1]:
            end=(sign*.042,.35,z)
            top=(0,.951,-.216) if z<0 else (.0,.83,.437)
            p.rod(end,top,.014,frame)
            if z<0:p.rod(end,(0,.35,-.041),.013,frame)
    p.pipe([(.0,.961,-.217),(0,.356,-.041),(.0,.831,.437),(.0,.904,.417),(0,.901,-.204)],.021,frame)
    p.pipe([(.0,.9,.414),(.0,1.062,.375),(.0,1.12,.449)],.017,'aea48d')
    p.pipe([(-.326,1.171,.18),(-.287,1.16,.39),(0,1.12,.449),(.271,1.16,.39),(.309,1.172,.18)],.018,"aba69c")
    p.slab(0,.968,-.186,.212,.067,.273,'352c23',FABRIC,.067,.014)
    p.rod((-.11,.35,-.041),(.11,.35,-.041),.038,'5b564a')
    for s in [-1,1]:
        p.rod((s*.11,.35,-.041),(s*.11,.22 if s<0 else .48,-.041),.011,'786d60')
        p.box(s*.152,.22 if s<0 else .48,-.041,.102,.026,.067,'37312a',METAL)
        p.rod((s*.12,.73,-.689),(s*.064,.334,-.546),.009,frame)
        p.slab(s*.156,.608,-.548,.191,.33,.452,'485640',FABRIC,.035,.016)
        p.slab(s*.159,.737,-.546,.202,.103,.471,'5b6d53',FABRIC,.031,.011)
        p.box(s*.264,.684,-.547,.012,.179,.042,'685239',FABRIC)
        p.box(s*.268,.66,-.546,.02,.027,.05,'af8759',METAL)
        p.box(s*.144,.746,-.532,.03,.032,.48,frame,METAL)
    p.rod((.01,.341,-.104),(-.211,.013,-.217),.012,'615348')
    p.box(0,.837,-.567,.212,.143,.43,'b5a388',PAPER)
    for z in [-.416,-.686]:p.box(0,.844,z,.219,.147,.017,'775b3a',FABRIC)
    p.finish((5.177,0,15.191))

def houses():
    little_homes(); village_shop();post_cycle()
    house(); garden()
