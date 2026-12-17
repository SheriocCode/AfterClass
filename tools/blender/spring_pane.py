"""Spring through one short length of stovepipe. Metres, +Y up, child at
(0, 1.065, 0). Reuses the colour and light model of the playable July village.
The handheld pipe is exported at the eye. The other pivots stay in the yard.
"""
import sys
from random import Random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

rng=Random(1387)
u=rng.uniform
choose=rng.choice
red="a34d36"
iron="454748"
pine="695442"
earth="96765d"
cloth="d1c8a7"
ink="333a3e"
porcelain="dfdbc2"
tiles=["535153","555353","484649","615956","565257"]
stave=["745748","805b45","704e42","79553f"]
brick=["ad7a5c","906656","845e4e","936b51","b88064","aa755d"]
rock=["95846f","8e806c","9d907f","968573","a89985","837260"]

def loop(p,centre,a,b,r,c,tag=METAL,n=26):
    p.pipe([V(centre)+V(a)*cos(i*tau/n)+V(b)*sin(i*tau/n) for i in range(n)],r,c,tag,6,True)

def blob(p,at,s,c,tag=PAINT,rot=0,n=10,m=7):
    verts=[]; faces=[]
    mat=rotation(rot)
    for j in range(m+1):
        a=(j/m-.5)*pi
        for i in range(n):
            b=tau*i/n
            v=(s[0]*cos(a)*cos(b),s[1]*sin(a),s[2]*cos(a)*sin(b))
            verts.append(V(at)+mat@V(v))
            if j:
                k=(j-1)*n+i
                o=(j-1)*n+(i+1)%n
                faces.append((k,k+n,o+n,o))
    p.add(verts,faces,c,tag,True)

def ground():
    p=Part("DustRoad")
    p.box(0,-.085,-5.,38,.16,32,"ac9578",ROAD)
    for i in range(280):
        x=u(-7,7); z=u(-8,-.5)
        w=u(.02,.106)
        p.slab(x,u(-.009,.0),z,w,u(.008,.022),w*.58,choose(rock),ROAD,.012,.0,u(-1.3,1.3),1)
    for j in range(11):
        for i in range(4):
            p.slab(.579*i-.883+min(4,j)*.248+u(-.043,.04),-.008,-1.1-.618*j,
                   u(.488,.564),u(.049,.073),u(.532,.584),choose(rock),ROAD,.036,.01,u(-.045,.045),1)
    for j in range(4):
        p.slab(-.859,-.178-j*.042,-.233-.234*j,6.99,.663,.238,choose(rock),ROAD,.024,.003)
    for i in range(48):
        x=choose([-1,1])*u(1.44,6.9); z=u(-6.93,-1.24)
        for j in range(6):
            p.rod((x,0,z),(x+u(-.084,.084),u(.044,.162),z+u(-.06,.06)),.008,choose(["90914e","908d50","827946"]),FOLIAGE,4,.0004)
    p.finish()

def lintel(p,x,y,z,length):
    p.box(x,y-.124,z,length,.133,.706,"4e3b32",WOOD)
    p.box(x,y-.007,z,length+.11,.094,.84,tiles[2],ROAD)
    k=int(length/.141)
    for j in range(k):
        xx=x-length*.5+length*(j+.5)/k
        p.rod((xx,y+.121,z-.418),(xx,y+.024,z+.463),.053,choose(tiles),ROAD,7)
        if j%2==1:
            p.box(xx,y-.171,z+.196,.086,.084,.529,choose(stave),WOOD)
    p.box(x,y+.135,z-.392,length+.202,.131,.175,tiles[4],ROAD)

def yard():
    p=Part("OldBrick")
    for s in [-1,1]:
        x=1.29+s*5.59
        p.box(x,.92,-7.69,9.084,1.84,.372,"b59a78",WALL)
        lintel(p,x,1.93,-7.69,9.084)
        for j in range(7):
            for k in range(26):
                a=x-4.212+.324*k+.159*(j%2)
                if j<2 or sin(a*2.16)>(j-3)*.372:
                    p.box(a,.063+j*.118,-7.494,.313,.111,.05,choose(brick),WALL)
        p.box(1.29+s*1.044,1.371,-7.53,.398,2.742,.642,"a47a5a",WALL)
        for j in range(23):
            x=1.29+s*1.044
            p.box(x,.058+j*.117,-7.188,.402,.111,.055,choose(brick),WALL)
    p.box(1.29,2.416,-7.45,1.776,.664,.502,"7e4539",WOOD)
    lintel(p,1.29,2.711,-7.49,2.935)
    p.box(1.29,.119,-7.28,2.15,.222,.659,"8e7a63",ROAD)
    for s in [-1,1]:
        p.start((1.29+s*.898,0,-7.346),.79 if s<0 else -.08)
        for j in range(6):
            p.box(-s*(.075+j*.146),1.212,.0,.143,1.999,.09,choose(["76403a","773e34","8b4638"]),WOOD)
        for j in [.395,1.222,2.083]:
            p.box(-s*.436,j,.06,.881,.125,.063,"793e30",WOOD)
        p.box(-s*.436,1.559,.056,.398,.398,.009,"b8462e",PAPER,(.0,.0,pi*.25))
        p.slab(-s*.737,1.105,.069,.158,.197,.072,"3e4140",METAL,.028)
        loop(p,(-s*.737,1.023,.118),(.074,0,0),(0,.082,0),.012,"756249")
        p.start()
    for j in range(5):
        p.start((-6.177,0,1-j*1.994),1.427)
        p.box(.0,.931,0.,2.054,1.862,.285,"b09779",WALL)
        lintel(p,0,1.938,0,2.02)
    p.start()
    # Mud-plastered west room. One partly open casement. The cat perches above it.
    p.box(-3.327,1.326,-7.558,6.32,2.653,1.988,"b1a082",WALL)
    for j in range(17):
        p.rod((-6.38+.37*j,2.429,-6.911),(-6.38+.37*j,2.569,-5.99),.054,choose(stave),WOOD,7)
    p.box(-3.327,2.779,-7.179,6.624,.177,2.46,tiles[1],ROAD,(-.21,.0,.0))
    for j in range(49):
        x=-6.56+j*.133
        p.rod((x,3.133,-8.363),(x,2.676,-5.922),.073,choose(tiles),ROAD,8,.061)
        p.rod((x,2.7,-5.98),(x,2.667,-5.831),.067,choose(tiles),ROAD,8,.078)
    p.box(-3.327,3.178,-8.35,6.718,.219,.25,tiles[0],ROAD)
    p.box(-3.327,2.51,-6.152,6.576,.127,.176,pine,WOOD)
    for x in [-5.911,-2.531,-.454]:
        p.rod((x,.01,-6.224),(x,2.583,-6.224),.086,"733f30",WOOD,9,.072)
        p.rod((x,.01,-6.224),(x,.26,-6.224),.133,"776e63",ROAD,9,.11)
    for x in [-4.388,-1.539]:
        p.box(x,1.511,-6.55,1.637,1.399,.104,"414e48",WOOD)
        p.box(x,.8,-6.481,1.858,.119,.291,choose(rock),WALL)
        for i in range(4):
            for j in range(2):
                p.box(x+.397*(i-1.5),1.499+(j-.5)*.633,-6.486,.352,.574,.018,choose(["605d52","7d795f","666f6b","424c49"]),WALL)
        for i in range(5):
            p.box(x+.399*(i-2),1.527,-6.457,.044,1.366,.091,pine,WOOD)
        for h in [.882,1.498,2.163]:
            p.box(x,h,-6.431,1.63,.048,.092,pine,WOOD)
    p.box(-2.988,1.062,-6.546,.998,2.124,.102,"4b3f34",WOOD)
    p.box(-2.988,.979,-6.481,.864,1.649,.033,"6f5444",WOOD)
    p.rod((-2.723,.960,-6.46),(-2.723,.96,-6.394),.048,"958357",METAL)
    for k in range(3):
        p.slab(-2.992,.023+k*.079,-5.997-.154*k,1.48,.095,.673,choose(rock),ROAD,.025)
    p.pipe([(-5.475,2.144,-6.463),(-5.475,2.135,-5.686),(-5.475,3.7,-5.686)],.099,iron,METAL)
    p.rod((-5.475,3.806,-5.686),(-5.475,3.923,-5.686),.201,"5b5752",METAL,10,.013)
    p.start((6.,0.,-2.595),-1.468)
    p.box(.0,1.082,.0,10.053,2.16,.322,"b7a07d",WALL)
    lintel(p,0.,2.223,.0,10.05)
    for i in range(7):
        p.box(i*.993-3.33,.934,.22,.133,1.843,.117,choose(stave),WOOD,(0,.0,.108*u(-1,1)))
    p.finish()

def distant():
    p=Part("Loess")
    for depth in range(3):
        z=-22.-26.*depth
        r=choose(["819081","747f68","868974"]) if depth==0 else ["8e9e8b","738a86","849b98"][depth]
        prev=(-190.,1.,z)
        for k in range(34):
            x=-183.+k*11.9
            y=1.7+depth*3.662+(.64+depth*1.1)*sin(x*.179+.6*depth)+u(.1,1.9)
            pt=(x,y,z+u(-4.,3.2))
            p.add([(prev[0],-3.,prev[2]),(x,-3.,pt[2]),pt,prev],[(0,1,2,3)],r,WALL)
            prev=pt
    for j in range(21):
        x=u(-20.,23.)
        z=u(-19.31,-12.89)
        h=u(1.99,3.712)
        p.box(x,h*.5,z,2.666,h,2.25,choose(["afa18b","947965","b9a98c","a29982"]),WALL)
        p.box(x,h,z,2.856,.209,2.369,choose(tiles),ROAD)
        p.box(x+1.,h+.463,z,.294,1.133,.302,choose(brick),ROAD)
    crown=Random(309)
    for j in range(46):
        x=u(-33.,34.); z=u(-29.,-11.2)
        h=u(4.84,8.766)
        p.rod((x,0.,z),(x+.271,h,z),.144,"655b48",WOOD,6,.031)
        tone=choose(["636b52","757b62","808658","646e58"])
        lean=u(-.11,.11)
        # New leaves on the poplars. Every twig starts on a branch.
        for i in range(10):
            t=.453+i*.053
            a=i*2.413+lean*9.
            radius=(1.19-t)*crown.uniform(1.13,1.97)
            if h*t<2.83: continue
            fork=V((x+.271*(t-.168),(t-.168)*h,z))
            tip=V((x+.271*t+radius*cos(a)+lean,h*(t+.036),z+radius*sin(a)))
            p.rod(fork,tip,.051,"5c5445",WOOD,5,.012)
            for k in range(4):
                angle=a+1.48*(k%2*2-1)+.02*j
                length=crown.uniform(.279,.615)
                joint=fork.lerp(tip,.41+.19*k)
                end=joint+V((length*cos(angle),length*crown.uniform(.8,1.93),length*sin(angle)))
                p.rod(joint,end,.024,"655748",WOOD,4,.008)
                # Angular tufts, with small buds in the gaps above them.
                for n in range(4):
                    c=joint.lerp(end,.39+.199*n)
                    r=crown.uniform(.07,.182) if n<3 else .065
                    d=V((r,0,.14*r))
                    w=V((cos(a)*r*.54,r*.61,r*.55))
                    up=V((lean*r,1.46*r,-r*.31))
                    p.add([c+up,c+d,c+w,c-d,c-w,c-up],
                          [(0,2,1),(0,3,2),(0,4,3),(0,1,4),(5,1,2),(5,2,3),(5,3,4),(5,4,1)],
                          crown.choice([tone,"6c7658","82875e","80835e"]),FABRIC,True)
    poles=[(-9,-10.,6.8),(3.214,-10.637,5.754),(12,-8.,5.311)]
    for x,z,h in poles:
        p.rod((x,.0,z),(x,h,z),.149,"78746b",ROAD,10,.086)
        p.box(x,h-.267,z,1.624,.114,.101,iron,METAL)
        for i in [-1,0,1]:
            p.rod((x+i*.735,h-.267,z),(x+i*.735,h-.04,z),.061,"abb2aa",PAINT,6)
    for i in [-1,0,1]:
        for (x,z,h),(xx,zz,hh) in zip(poles,poles[1:]):
            span=[]
            for j in range(13):
                t=j/12.
                span.append((x+(xx-x)*t+i*.735,h+(hh-h)*t-.065-(1.89+.2*i)*t*(1-t),z+(zz-z)*t))
            p.pipe(span,.009,ink,METAL,4)
    p.finish()

def wheel(p,x,y,z):
    p.rod((x,y,z-.078),(x,y,z+.08),.029,iron)
    loop(p,(x,y,z),(.346,0,0),(0,.346,0),.023,"363536",ROAD,36)
    loop(p,(x,y,z),(.318,0,0),(0,.318,0),.012,"868479",METAL,36)
    for j in range(21):
        a=j*tau/21
        p.rod((x,y,z+.046*(-1)**j),(x+.323*cos(a),y+.323*sin(a),z),.00277,"999389",METAL,4)

def cycle():
    p=Part("Carrier")
    wheel(p,.594,.361,0)
    for a,b in [((-.592,.356,.0),(-.195,.333,.0)),((-.592,.356,.0),(-.244,.824,.0)),((-.195,.333,.0),(-.254,.856,.0)),((-.245,.789,.0),(.422,.759,.0)),((.431,.759,.0),(-.195,.333,.0)),((.417,.901,0),(.569,.399,0)),((-.58,.37,.021),(-.769,.8,.02)),((-.574,.378,.0),(-.451,.766,.0)),((-.19,.333,0),(-.243,.016,.16))]:
        p.rod(a,b,.022,"335350",METAL,8)
    p.pipe([(.77,.643,.0),(.595,.746,.0),(.304,.608,.0)],.026,"344848",METAL)
    p.pipe([(.437,.85,.0),(.391,1.047,.0),(.404,1.052,.229),(.312,1.075,.309)],.016,"a69b84",METAL)
    p.rod((.312,1.075,.309),(.207,1.075,.309),.023,ink)
    p.pipe([(.391,1.047,.0),(.42,1.048,-.212),(.216,1.068,-.319)],.016,"a69b84",METAL)
    p.slab(-.261,.885,0.,.249,.081,.186,"513932",FABRIC,.05,.01)
    p.slab(-.622,.799,0.,.413,.053,.206,"393a36",METAL,.037,.008)
    p.rod((-.194,.338,.061),(-.112,.484,.121),.014,iron)
    p.box(-.112,.491,.141,.091,.019,.092,ink)
    loop(p,(-.184,.336,.067),(.119,0,0),(0,.118,0),.012,iron)
    # Square lunch tins strapped to the rack with old inner tube.
    for j in range(3):
        p.slab(-.637,.879+j*.066,0.,.267,.065,.179,("adc2b1" if j<2 else "bfc3ae"),PAINT,.021,.008)
        p.slab(-.637,.908+j*.066,0.,.273,.012,.183,"315053",METAL,.021)
    for a in [-.691,-.565]:p.box(a,.946,.096,.022,.25,.012,"5d4336",FABRIC)
    p.pipe([(-.69,1.051,0.),(-.671,1.088,0.),(-.599,1.088,0.),(-.569,1.051,.0)],.008,iron)
    p.finish((3.301,0.,-4.267))
    p=Part("FreeWheel")
    wheel(p,0.,0.,0.)
    p.slab(-.11,.19,.018,.093,.026,.022,"be6241",PAPER)
    p.finish((2.709,.363,-4.267))
    p=Part("Bell")
    blob(p,(0,.0,0),(.059,.038,.059),"aa9461",METAL)
    p.rod((-.064,-.009,.02),(.011,.016,-.012),.011,ink)
    p.finish((.367+3.301,1.103,-4.093))

def enamel():
    p=Part("WashDay")
    for i in [-1,1]:
        for j in [-1,1]:
            p.rod((i*.262,.008,j*.199),(i*.158,.476,j*.141),.032,pine,WOOD,7)
        p.rod((i*.212,.226,-.139),(i*.212,.226,.139),.016,pine,WOOD)
        p.rod((.218,.187,i*.17),(-.218,.187,i*.17),.017,pine,WOOD)
    p.slab(0,.447,0,.638,.092,.472,"804738",WOOD,.02,.004)
    p.rod((0,.493,.0),(0,.724,.0),.238,"c4d6c8",PAINT,34,.356)
    loop(p,(0,.713,0),(.359,0,0),(0,0,.36),.018,"326264",METAL,41)
    loop(p,(0,.568,0),(.278,0,0),(0,0,.278),.006,"315456",PAINT)
    p.rod((0,.723,.0),(0,.727,.0),.343,"7c9696",METAL,32)
    for i in [-1,1]:
        blob(p,(i*.049,.612,.307),(.061,.031,.009),red,PAINT,(-.5,0.,i*.374))
    p.pipe([(.21,.743,.0),(.249,.756,.077),(.268,.768,.219),(.281,.516,.271),(.229,.289,.279)],.059,"afa583",FABRIC,8)
    p.finish((-2.349,0,-2.974))
    p=Part("Ladle")
    p.rod((.021,.019,.0),(-.221,.242,-.054),.021,"795333",WOOD)
    blob(p,(.064,.001,.0),(.114,.025,.081),"af7337",WOOD)
    p.finish((-2.355,.738,-2.949))
    p=Part("Ripple")
    loop(p,(0,.0,0),(.294,0,0),(0,0,.294),.005,"cad3c7",PAINT,32)
    p.finish((-2.349,.738,-2.974))

def laundry():
    p=Part("CrossLine")
    for x in [-4.793,5.07]:
        p.rod((x,.038,-4.113),(x,2.659,-4.113),.036,pine,WOOD,8,.02)
    def height(x):return 2.03+.407*((x-.082)/5.)**2
    p.pipe([(k, height(k),-4.107) for k in range(-5,6)],.007,"595449",FABRIC,5)
    p.finish()
    for name,x,w,h,c in [("Sheet",-1.369,1.207,1.5,"b3a68a"),("Towel",1.174,.374,.713,"647980"),("Cloth",1.728,.666,1.09,"d2c7a9")]:
        p=Part(name)
        p.start((-x,-height(x),4.107))
        for j in range(32):
            a=x+w*(j/32-.5); b=a+w/32
            def col(t,y):
                return (t+.052*y+.154*y*y*(sin(x*2.)+.2),height(t)-h*y*(1.+.033*sin(5.64*t)+.016*cos(17.*t)),-4.106+.017*sin(24*t-1.26*y)+.034*sin(12*t+.9*y)+.124*y*y)
            hems=[0.,.13,.33,.61,.837,.87,.91,.923,.971,.986,1.]
            for k,(q,v) in enumerate(zip(hems,hems[1:])):
                stripe=k in (4,6,8)
                dye=("945948" if w>.6 else "c3bda4") if stripe else c
                p.add([col(a,q),col(a,v),col(b,v),col(b,q)],[(0,1,2,3)],dye,FABRIC)
            if j in [1,30]:
                p.box(a,height(a),-4.068,.038,.133,.047,pine,WOOD,(0.,.0,.06))
        p.finish((x,height(x),-4.107))
    p=Part("MissingRight")
    for offset in [-.203,.137]:
        y=-.277 if offset<0 else -.154
        p.box(offset,.0,.016,.044,.149,.046,"ba9163",WOOD)
        p.box(offset,y*.5,.0,.022,-y,.023,"56564c",FABRIC)
        p.slab(offset,y-.054,.0,.16,.082,.116,"6e8071",FABRIC,.031)
        for j in range(3):p.box(offset,y-.022-j*.026,.06,.16,.007,.009,cloth,FABRIC)
        blob(p,(offset,y-.174,0),(.099,.151,.052),cloth,FABRIC)
        blob(p,(offset+.102,y-.159,.018),(.043,.089,.044),cloth,FABRIC,(0.,.0,.514))
        for j in range(4):
            a=offset+(j-1.5)*.044
            p.rod((a,y-.252,.0),(a+.017,y-.389+.012*(j-1)**2,.0),.024,cloth,FABRIC,7,.021)
            if j==1:p.rod((a+.012,y-.351,0),(a+.017,y-.389,0),.023,"74846d",FABRIC,8)
    p.finish((.032,2.04,-4.097))

def roofcat():
    p=Part("EavesCat")
    c="a9693e"
    blob(p,(.0,.127,0.),(.361,.166,.144),c,FABRIC)
    blob(p,(.246,.158,.021),(.104,.184,.129),cloth,FABRIC,(.0,.0,.11))
    for i in range(3):
        p.rod((-.054-.096*i,.286,.026),(-.012-.094*i,.138,.129),.029,"754730",FABRIC,8,.009)
    p.finish((-3.69,2.748,-5.961))
    for i,name in [(-1,"CatPawL"),(1,"CatPawR")]:
        p=Part(name)
        blob(p,(.0,-.108,.0),(.049,.147,.056),porcelain,FABRIC)
        blob(p,(.0,-.208,.025),(.05,.054,.071),cloth,FABRIC)
        p.finish((-3.47+i*.069,2.869,-5.829))
    p=Part("CatGlance")
    blob(p,(.0,.0,.0),(.154,.127,.134),c,FABRIC)
    for s in [-1,1]:
        p.rod((s*.081,.048,-.016),(s*.132,.186,-.029),.066,c,FABRIC,5,.007)
        blob(p,(s*.043,-.04,.088),(.059,.05,.05),porcelain,FABRIC)
        blob(p,(s*.064,.019,.12),(.017,.013,.01),"28291e",PAINT)
        for i in range(2):
            p.rod((s*.066,-.032,.127),(s*.2,-.071+i*.052,.134),.002,cloth,FABRIC,4)
    blob(p,(.0,-.031,.142),(.019,.013,.008),ink,PAINT)
    p.finish((-3.429,3.055,-5.906))
    p=Part("CatTail")
    p.pipe([(0,0,0),(-.141,.019,.113),(-.213,-.1,.246),(-.181,-.27,.259),(-.104,-.327,.263)],.038,c,FABRIC)
    p.rod((-.134,-.305,.261),(-.057,-.319,.264),.038,cloth,FABRIC,9,.021)
    p.finish((-3.968,2.864,-6.004))

def apricot():
    p=Part("Blossom")
    for base in [(4.851,.0,-5.798),(-5.418,0,-3.177),(1.368,0,-9.157)]:
        x,y,z=base
        old=V(base)
        m=.85 if x<2. else 1.
        for j in range(6):
            ctr=V((x+.18*sin(j),.722*m*(j+1),z+.163*cos(j)))
            p.rod(old,ctr,.168-.021*j,"585245",WOOD,8,.151-.021*j)
            old=ctr
            if j<1:continue
            for s in [-1,1]:
                a=ctr
                for k in range(4):
                    b=a+V((s*u(.294,.71),u(.231,.66),u(-.5,.46)))
                    p.rod(a,b,.064-.014*k,"625248",WOOD,7,.045-.012*k)
                    for q in range(4):
                        e=a.lerp(b,u(.1,1.))
                        h=e+V((u(-.26,.28),u(.05,.49),u(-.214,.225)))
                        p.rod(e,h,.011,pine,WOOD,5,.004)
                        if u(0,1)<.69:
                            for l in range(3):
                                bud=h+V((u(-.066,.052),u(-.031,.056),u(-.045,.056)))
                                blob(p,bud,(.058,.035,.054),choose(["e8d4bb","e8d4bb","d2bfa7","d8b596","d5c4a3"]),PAPER,(0,u(0,4),u(-1,1)),5,3)
                    a=b
    p.finish()
    # Two ends of a snapped kite spar, hung up on a branch.
    p=Part("PaperKite")
    a=(.024,.42,0);b=(-.324,.048,0);d=(.346,.051,0);c=(.034,-.501,0)
    p.add([a,b,c,d],[(0,1,2)],"bc5437",PAPER)
    p.add([a,b,c,d],[(0,2,3)],"d8a957",PAPER)
    for i,j in [(a,c),(b,d)]:p.rod(i,j,.009,"ae874e",WOOD)
    for s in [-1,1]:
        blob(p,(s*.112,.109,.008),(.052,.064,.005),cloth,PAPER)
        blob(p,(s*.102,.093,.014),(.023,.026,.006),ink,PAPER)
        p.pipe([(0.,-.486,0.),(s*.116,-.638,.035),(s*.087,-.837,.088),(s*.15,-1.051,.147)],.023,red,FABRIC,5)
    p.finish((3.614,3.966,-5.472))

def tube(p,pos,rot,near=.051,far=.313,r=.093):
    p.start(pos,rot)
    # Real open pipe with rolled edges and an overlapping lap seam.
    for j in range(44):
        a=tau*j/44.; b=tau*(j+1)/44.
        h=.00086*sin(5*a)
        faces=lambda z,n,t: ((r+n)*cos(t),(r+n)*sin(t),-z)
        p.add([faces(near,.002,a),faces(far,.002,a),faces(far,.002,b),faces(near,.002,b)],[(0,1,2,3)],choose(["584d41","554f46","594d43"]),METAL)
        p.add([faces(near,h,b),faces(far,h,b),faces(far,h,a),faces(near,h,a)],[(0,1,2,3)],choose(["494441","4b4541","4e4840","4a4541"]),WALL)
    for z,h in [(near,.004),(near+.012,.0013),(far,.003),(far-.009,.001),(near+.046,.0008)]:
        loop(p,(0,0,-z),(r,0,0),(0,r,0),h,"695843" if h>.003 else "655849",METAL,48)
    p.box(r*.576,-r*.803,-(near+far)*.5,.008,.004,far-near,"423a31",METAL,(.0,.0,.635))
    for z in [near+.014,far-.029]:
        blob(p,(r*.57,-r*.785,-z),(.0034,.0034,.0034),"78644f",METAL,n=7,m=4)
    for j in range(103):
        a=u(0,tau);z=u(near+.01,far-.027)
        b=a+u(.013,.228)
        rr=r-u(.0014,.0024)
        p.rod((rr*cos(a),rr*sin(a),-z),(rr*cos(b),rr*sin(b),-z-u(-.008,.016)),u(.00012,.0006),choose(["3a352f","5c5042","6c5c46"]),WALL,3)
    p.start()

def newspapers():
    p=Part("ColdStove")
    for j in range(4):
        p.start((.428-.485*j,.049+j*.002,-2.088+u(-.213,.103)),u(-.31,.27))
        p.box(0.,.0,0.,.559,.003,.402,"cdbea0",PAPER)
        for i in range(4):
            x=.122*i-.189
            for k in range(5):
                p.box(x,.003,.062-.029*k,u(.079,.114),.0018,.007,choose(["958a73","a69b86"]),PAPER)
        p.box(.026,.003,-.129,.423,.001,.033,"9c866e",PAPER)
    p.start()
    tube(p,(-.785,.158,-1.962),(.0,-.92,.0),.0,.584,.096)
    tube(p,(.182,.153,-2.37),(.0,1.631,.0),.0,.489,.096)
    for j in range(76):
        x=u(-.806,.146)
        p.box(x,.065,-2.013+u(-.114,.061),u(.008,.032),.008,u(.007,.029),iron,WALL)
    p.finish()
    p=Part("PaperBird")
    beak=(.0,.056,-.319); t=(0,.019,.252)
    for s in [-1,1]:
        p.add([beak,t,(s*.064,.118,.204),(s*.226,.147,.176),(s*.13,.117,-.042)],
              [(0,1,2),(0,2,3,4)],"efe4c7",PAPER)
        p.rod((s*.138,.148,.194),(s*.067,.094,-.14),.0046,"bc6456",PAPER)
    p.finish((.384,.089,-1.998))
    p=Part("Spyglass")
    tube(p,(0.,0.,0.),0.)
    p.finish((0.,1.065,.0))

if __name__=="__main__":
    clear()
    ground()
    yard()
    distant()
    cycle()
    enamel()
    laundry()
    roofcat()
    apricot()
    newspapers()
    output("SpringPane08",(-.56,1.579,-.211),(.21,1.391,-4.22))
