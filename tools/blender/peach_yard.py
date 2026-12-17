"""Wu Qiulan's rented room in the county, late July 2001. Metres in game space.
No photographs in the environment file. The book in the window accepts
a picture that has actually been developed in the photographer's shop.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from north_window import wire,cup,thermos,plant,lathe,brass_ring
from seeds import oval
from bicycles import complete
from peach_slices import supper,students

rng=Random(20010729)
u,pick=rng.uniform,rng.choice
ochre='9d664d'
ash='695444'
elm='77523d'
ginger='9b703d'
wax='bbb59b'
dust='aba388'
rind='665335'
pale='d6c8a4'
mint='637f6e'
pin='384439'
iron='44453c'
wood='674536'
milk='ded5b7'
wine='953a2c'
red='ac4232'
green='4f6955'
slate='555656'
sand=['a66d51','9a6549','925843','98604d','985d47','885b48']
tin=['6b6960','717169','66655e','706d62','6c6a65']
stain=['65665c','5e6259','61655c','6a6c62']
lime=['aba892','b3b39d','b9b499','a5a79a','9e9e83']

def battered(p,w,h,s=.0,face=.081,mortar=False):
    # Local positive Z looks onto the courtyard.
    p.box(0,h*.5+s,0,w,h,.159,'836451' if mortar else 'aea988',WALL)
    if mortar:
        n=max(3,round(w/.335))
        step=w/n
        for i in range(round(h/.111)):
            count=n+(i%2)
            for j in range(count):
                short=count>n and j in [0,count-1]
                at=(j-.5*(count-1))*step
                if short:at+=step*(.25 if j==0 else -.25)
                p.box(at,.056+i*.111+s,.072,step*(.5 if short else 1.)-.011,.101,.038,pick(sand),WALL)
    else:
        p.box(0,s+.447,face,w,.894,.018,'839084',WALL)
        p.box(0,s+.889,face+.009,w,.032,.029,'657968',WALL)
        p.box(0,s+.083,face+.009,w,.164,.048,'65655c',ROAD)
        for i in range(round(23*w)):
            x=u(-.475,.475)*w
            y=pick([u(.06,.22),u(.26,.831),u(.804,.936),u(.92,h*.978)])+s
            c=pick(lime) if y>.912+s else pick(['717d69','6f7667','a4a185','8c9072'])
            p.box(x,y,face+.009,.012+u(.009,.089),u(.012,.068),.006,c,WALL,(.0,.0,u(-.185,.185)))
    p.box(0,h+s+.025,.0,w+.072,.068,.297,'645a4e',WALL)
    n=round(w/.213)
    for j in range(n):p.box((j-.5*(n-1))*w/n,h+s+.077,.0,w/n-.014,.046,.309,pick(tin),WALL)

def sidewalk():
    p=Part('YardSurface')
    p.box(0,-.102,.61,11.9,.154,13.77,'797468',ROAD)
    # Cast concrete laid one afternoon at a time, the gaps follow the drain.
    for x in range(9):
        for z in range(9):
            a,b=(x-4)*1.12,(z-4)*1.066
            c=pick(['838174','888573','818073','7f7c6d','7c7a6e'])
            p.box(a,-.035,b,1.114,.069,1.061,c,ROAD)
            for k in range(5):
                ox=u(-.49,.49);oz=u(-.49,.49)
                p.box(a+ox,.0004,b+oz,u(.018,.075),.002,u(.013,.032),pick(stain),ROAD,u(-2.,2.))
            if rng.random()<.183:
                p.pipe([(a-.426+i*.068,.001,b+.29*sin(i*.351+1)+u(-.04,.04)) for i in range(12)],.0039,'504f45',ROAD,4)
    for s in [-1,1]:
        p.box(4.371*s,.017,0,.165,.052,9.063,'6c6657',ROAD)
        for i in range(24):p.box(4.39*s,.036,4.423-i*.375,.24,.047,.357,'777365',ROAD)
    for j in range(5):
        for i in range(29):p.box(-8.483+i*.617,-.034,5.106+j*.587,.61,.069,.578,pick(['857b67','938571','a09379']),ROAD)
    p.box(0,.028,4.707,2.63,.054,.306,'897967',ROAD)
    p.box(0,.032,-4.129,9.745,.061,1.072,'827b69',ROAD)
    for i in range(26):p.box(-4.788+i*.382,.076,-3.562,.372,.061,.232,pick(tin),ROAD)
    p.finish()


def window(p,x,z,rot=0.,w=2.63,room=False,c='436267'):
    p.start((x,.0,z),rot)
    p.box(0,1.704,.111,w+.156,1.651,.137,'766048',WOOD)
    p.box(0,1.704,.174,w,1.56,.074,'263f43',METAL)
    for i in range(4):
        a=w*(i-1.5)*.25
        for j,(y,h) in enumerate([(1.487,1.044),(2.245,.354)]):
            p.box(a,y,.205,w*.25-.043,h,.024,c if j==0 else '6c8380',LAMP if room and j==0 else PAINT)
            if j==0:
                for k in range(8):
                    at=a+(k-3.5)*(w*.25-.071)/8.
                    p.box(at,1.5+u(-.014,.013),.223,(w*.25-.07)/8.,1.041,.011,pick(['cbb98d','c3af83','bcad89','bfaf89']) if room else pick(['687d77','707f74','777f75']),FABRIC)
                p.box(a,1.329,.232,w*.245,.023,.011,'a99876' if room else '485c58',FABRIC)
    for j in range(5):
        at=(j/4.-.5)*w
        p.box(at,1.706,.241,.061,1.604,.059,'497361',WOOD)
        p.box(at-.014,1.751,.273,.014,1.401,.006,'81937c',WOOD)
    for y in [.936,2.046,2.451]:
        p.box(0,y,.252,w+.066,.058,.092,'537460',WOOD)
    p.slab(0,.846,.239,w+.39,.102,.56,'817560',ROAD,.027)
    p.box(0,2.552,.201,w+.395,.144,.432,'c3b193',WALL)
    if not room:
        for i in [-1,1]:plant(p,w*.306*i,.897,.368,.112)
        return
    p.box(.038,1.98,.269,.141,.033,.022,'816742',METAL)
    p.box(.038,2.016,.286,.035,.108,.018,'78603d',METAL)
    for j in range(16):
        a=u(-.422,.422)*w
        p.box(a,.923,.325,.007,u(.011,.028),.01,'ac9f80',WOOD)

def doorway(p):
    p.start((.124,.049,-4.311))
    p.box(0,1.212,.09,1.617,2.497,.198,wood,WOOD)
    p.box(0,1.224,.168,1.433,2.326,.184,'a58550',LAMP)
    # Cotton fly curtain. Strips are slightly displaced by the breeze.
    for i in range(27):
        a=(i-13)*.051
        tone=pick(['b99162','c59365','c19768','ad875b']) if i%5 else '9e714f'
        h=2.289-u(.0,.083)
        arr=[]
        for k in range(9):
            phase=k/8.
            dx=.106*phase**2*sin(.356*i)+.015*sin(k*1.4+i*.33)
            dz=.047*phase*cos(k*.47+i*.33)
            for j in [-1,1]:arr.append((a+.023*j+dx,2.329-h*phase,.312+dz))
        p.add(arr,[(j,j+1,j+3,j+2) for j in range(0,16,2)],tone,FABRIC,True)
    for s in [-1,1]:
        p.box(s*.742,1.168,.262,.127,2.456,.198,'516354',WOOD)
        p.box(s*.864,1.261,.162,.131,1.925,.021,'944537',PAPER,(0,0,s*.012))
    p.box(0,2.464,.231,1.692,.179,.317,'6f6046',WOOD)
    p.box(0,2.644,.17,.84,.162,.016,'9f4234',PAPER,(0,0,.022))
    p.box(1.126,2.222,.164,.324,.209,.023,'34526a',METAL)
    for s in [-1,1]:
        p.box(1.126,2.222+.094*s,.178,.32,.008,.005,wax,PAINT)
        p.box(1.126+.156*s,2.222,.178,.008,.191,.005,wax,PAINT)
    p.rod((0,2.986,.554),(0,2.58,.568),.007,iron)
    lathe(p,0.,2.481,.558,[(0,.166),(.014,.161),(.051,.077),(.072,.046),(.131,.033)],'56614e',METAL,19)
    oval(p,(0.,2.454,.558),(.043,.061,.043),'ffe2b0',LAMP)
    p.rod((.718,2.594,.381),(.718,1.454,.381),.004,dust)
    p.rod((.718,1.45,.381),(.718,1.375,.381),.011,wine,WOOD)
    p.box(0,.069,.553,1.41,.029,.519,'90422e',FABRIC)
    for z in [.327,.775]:p.box(0,.086,z,1.3,.005,.016,'a05a41',FABRIC)

def bungalow():
    p=Part('QiulanHome')
    p.start((0,.0,-4.413))
    battered(p,10.29,3.253)
    p.box(0,1.45,-2.467,10.3,2.9,4.612,'8a6f58',WALL)
    # Tiles, brick ends and the old half-round steel rain pipe.
    for j in range(67):
        x=(j-33)*.161
        c=pick(['545b58','535551','5c625a','575e5b'])
        p.rod((x,3.276,.767),(x,4.332,-2.214),.106,c,ROAD,8)
        p.rod((x,4.332,-2.214),(x,3.111,-5.126),.106,c,ROAD,8)
        p.rod((x,3.269,.74),(x,3.261,.81),.089,'48514c',ROAD,8)
        p.rod((x,3.261,.812),(x,3.252,.821),.061,'303b36',ROAD,8)
    for y,z in [(3.148,.572),(3.064,.317),(3.014,.247)]:
        p.box(0,y,z,10.701,.093,.313,pick(tin),WALL)
    for i in range(19):p.box((i-9)*.541,3.008,.437,.078,.127,.652,elm,WOOD)
    p.rod((-5.442,4.421,-2.197),(5.441,4.421,-2.197),.17,slate,ROAD,12)
    p.pipe([(-5.29,3.18,.765),(-4.44,3.154,.765),(4.715,3.094,.781),(4.747,.389,.776),(4.737,.237,1.07)],.061,'67736e',METAL,12)
    for i in range(5):p.box(4.75,.477+i*.541,.527,.131,.035,.586,slate,METAL)
    p.start()
    window(p,-2.377,-4.396,0.,2.813,True,'b99c71')
    window(p,2.886,-4.403,0.,2.311)
    doorway(p)
    p.finish()

def entrance():
    p=Part('Neighbours')
    for x in [-4.224,4.224]:
        p.start((x,0,4.621),pi)
        battered(p,5.928,2.029,mortar=True)
        p.start((x,0,-7.033))
        p.box(0,.583,.0,6.,1.249,.189,elm,WOOD)
    for i in [-1,1]:
        p.start((i*4.965,0,.153),i*-pi*.5)
        battered(p,9.176,2.402 if i<0 else 2.082,mortar=i>0)
        if i<0:
            window(p,-4.957,-1.844,pi*.5,2.569)
            p.box(1.465,.654,.132,1.042,.852,.181,'5e6859',WOOD)
            p.start((-4.938,0,.0),pi*.5)
            for x in range(21):p.box((x-10)*.434,2.492,.312,.417,.064,.998,pick(tin),METAL,(-.065,0,0))
        p.start()
        a=i*1.272
        p.box(a,1.286,4.645,.433,2.593,.577,'886145',WALL)
        for k in range(23):p.box(a,.047+k*.111,4.651,.459,.104,.601,pick(sand),WALL)
        p.box(a,2.572,4.673,.494,.088,.653,slate,WALL)
        p.box(a,1.343,4.971,.183,1.94,.009,wine,PAPER,(.0,.0,i*.015))
        p.box(a,1.343,4.332,.19,1.949,.009,'984234',PAPER,(.0,.0,-i*.019))
        angle=-i*.381
        p.start((a,.0,4.584),angle)
        # Doors both left ajar to allow a clear way in and out.
        x=-.197*i
        for k in range(9):p.box(x,1.096,-.066-k*.111,.098,2.169,.108,pick(['426157','486052','546557']),WOOD)
        for y in [.119,.961,2.052]:
            p.box(x,y,-.508,.182,.138,1.013,'37493d',WOOD)
            for k in range(6):p.rod((x-.11,y,-.093-.153*k),(x+.11,y,-.093-.153*k),.016,rind,METAL)
        p.box(x,.997,-.983,.214,.303,.049,iron,METAL)
    p.start()
    p.box(0,2.572,4.642,3.399,.224,.914,'4e5149',WALL)
    p.box(0,2.447,4.642,2.772,.126,.483,'664b35',WOOD)
    for j in range(19):
        x=(j-9)*.173
        p.rod((x,2.681,4.139),(x,2.84,4.61),.113,slate,ROAD)
        p.rod((x,2.84,4.61),(x,2.681,5.153),.113,slate,ROAD)
    p.box(.0,2.532,5.114,.983,.181,.017,'a63d31',PAPER)
    p.box(2.236,1.52,4.755,.621,.306,.05,'2e5573',METAL)
    p.finish()


def leaves(p,base,a,r):
    # Broad vine leaves with three shallow lobes and a central vein.
    a0=V(base)
    right=V((cos(a),u(-.327,.37),sin(a)))*r
    up=V((-sin(a),u(-.91,.261),cos(a)))*r
    tip=a0+up*.957
    pts=[a0+V((0,.017,0))]
    for x,y in [(0,-.379),(.277,-.724),(.591,-.651),(.634,-.313),(.936,.06),(.663,.2),(.712,.561),(.313,.572),(.0,.963),(-.296,.571),(-.674,.468),(-.64,.188),(-.953,.053),(-.761,-.22),(-.617,-.55),(-.231,-.687)]:
        pts.append(a0+right*x+up*y+V((0,u(-.073,.055)*r,0)))
    p.add(pts,[(0,i+1,(i+1)%16+1) for i in range(16)],pick(['526637','5b703b','4b6b39','7c813c','768745','788244','53753d','57713f','486433']),FOLIAGE,True)
    if r>.122:p.rod(a0,tip,.0027,'8d9053',FOLIAGE,4)

def arbor():
    p=Part('GrapeStakes')
    for x,z,a in [(.653,2.074,.072),(4.312,2.004,-.054),(4.324,-3.003,-.072),(.648,-3.027,.013)]:
        p.rod((x,.0,z),(x+a,2.79,z+.056),.044,elm,WOOD,8,.038)
        for h in [2.362,2.634]:
            p.rod((x+a*.95,h,z+.049),(x+a*.95,h+.037,z+.049),.06,ginger,WOOD)
    for x in [.188,1.288,2.287,3.353,4.222]:
        p.rod((x,2.543,2.283),(x,2.461,-3.348),.036,pick([wood,elm]),WOOD,7)
    for j in range(13):
        z=2.075-.41*j
        p.rod((-.135,2.57,z),(4.464,2.493,z-.034),.027,elm,WOOD,6)
        for x in [.184,2.297,4.241]:
            p.pipe([(x-.056,2.581,z+.046),(x-.024,2.441,z-.041),(x+.034,2.472,z-.06),(x+.051,2.586,z+.049),(x-.049,2.599,z+.047)],.006,'786347',FABRIC)
    p.pipe([(4.161,.0,-2.921),(4.243,.587,-2.913),(4.241,1.097,-2.884),(4.176,1.558,-2.879),(4.228,2.294,-2.937),(3.813,2.513,-2.815)],.061,ash,WOOD)
    for i in range(13):
        at=V((4.194,2.391,-2.911))
        end=V((u(.14,3.79),u(2.577,2.717),2.071 if i<7 else u(-2.588,.884)))
        p.pipe([at.lerp(end,j/13.)+V((.065*sin(.3*j*i),.141*sin(j*.261),.086*cos(j*.776))) for j in range(14)],u(.012,.029),wood,WOOD,6)
    p.finish()
    p=Part('Canopy')
    bunches=[(.527,-1.891),(2.209,-2.983),(3.723,-1.086),(4.067,1.34),(1.484,2.093),(.317,1.89)]
    for n in range(45):
        x,z=pick(bunches) if n<16 else (u(.035,4.232),u(-3.309,1.994))
        for j in range(rng.randint(8,18)):
            a=u(-pi,pi);radius=u(.0,.66)
            at=(x+radius*cos(a),u(2.437,2.748),z+radius*sin(a))
            leaves(p,at,a,u(.122,.261))
            if j==2:
                p.pipe([at,(at[0]+.087,2.417,at[2]),(at[0]+.147,2.241,at[2]+.038)],.004,'566032',FOLIAGE)
                leaves(p,(at[0]+.154,2.223,at[2]+.04),a,u(.081,.166))
    for x,z in bunches:
        p.rod((x,2.51,z),(x+.027,2.161,z),.006,'6c7c44',FOLIAGE,6)
        for k in range(5):
            for j in range(7-k):
                a=tau*j/(7-k)+.53*k;r=.059-.011*k
                oval(p,(x+.026+r*cos(a),2.346-k*.041+u(-.013,.013),z+r*sin(a)),(.029,.032,.029),pick(['79753a','727b39','607d44','586931','8d904a','77624d']),FOLIAGE,n=6,h=4)
    p.finish((0,0,0))

def hanging():
    p=Part('InTheBreeze')
    wire(p,(-4.779,2.323,-3.28),(-3.723,2.277,3.761),.222,.007)
    for x,z,w,h,c in [(-4.504,-1.419,.539,1.314,'45706a'),(-4.434,-.671,.723,.793,'b9c7ab'),(-4.267,.341,.812,1.287,'697883'),(-4.13,1.133,.491,.951,'c48961'),(-3.931,2.131,1.178,1.421,'c3bca6')]:
        pts=[];faces=[]
        for j in range(19):
            f=j/18.
            a=(f-.5)*w
            y=2.323-.222*sin((z+3.28+a)*pi/7.041)
            for i in range(11):
                t=i/10.
                dx=sin(a*26.1)*.041+sin(a*32+.34*t)*.018+.14*t*t+.088*sin(t*2.818+a)*t
                pts.append((x+.161*a+dx,y-h*t+.021*sin(a*19.)*t,z+a+.056*t*t))
                if i and j:
                    k=j*11+i
                    faces.append((k-1,k,k-11,k-12))
        p.add(pts,faces,c,FABRIC,True)
        p.shades[-len(faces):]=[linear('82614d' if (i%10 in [7,9] and w<.541) or i%10==9 and w>.82 else c) for i in range(len(faces))]
        for a in [-.389*w,.411*w]:
            y=2.323-.222*sin((z+3.28+a)*pi/7.041)
            p.box(x+.13*a,y,z+a,.039,.094,.027,'c0914f',WOOD,(.02,-.12,.03))
    p.finish()

def things():
    p=Part('SummerThings')
    p.start((-3.371,.0,2.544),1.482)
    complete(p,True,'57886c')
    p.start((-2.147,.0,2.951),-.22)
    p.box(0,.144,.0,.45,.279,.318,'94764c',WOOD)
    p.box(0,.268,.0,.437,.042,.364,'b2a078',WOOD)
    p.box(.0,.301,.0,.358,.056,.279,mint,FABRIC)
    p.pipe([(-.082,.278,-.109),(.309,.153,-.12),(.302,.036,.082),(.142,.27,.105)],.022,'49755d',FABRIC)
    p.start()
    # Concrete washstand with a chipped enamel basin.
    x=-3.741;z=-2.708
    for a in [-.38,.38]:p.box(x+a,.438,z,.183,.898,.733,'77684c',ROAD)
    p.box(x,.841,z,1.223,.097,.958,'978971',ROAD)
    lathe(p,x,.876,z,[(0,.174),(.147,.249),(.161,.27),(.177,.254),(.156,.239),(.029,.169),(.014,.001)],'c8c3a4',PAINT,28)
    brass_ring(p,(x,1.044,z),.259,.009,'355a68')
    p.pipe([(x-.36,.0,z-.417),(x-.351,1.318,z-.417),(x-.357,1.366,z-.402),(x-.173,1.37,z-.244),(x-.172,1.3,z-.242)],.023,'627063',METAL)
    p.box(x-.238,1.437,z-.292,.161,.019,.03,'9e513c',METAL)
    p.rod((x-.242,1.374,z-.293),(x-.242,1.438,z-.293),.011,elm)
    p.box(x+.477,.92,z+.108,.241,.058,.154,'66867f',PAINT)
    p.slab(x+.47,.961,z+.124,.116,.033,.086,'c98466',PAINT)
    lathe(p,-3.232,0,-2.418,[(0,.17),(.344,.221),(.351,.233),(.361,.207),(.036,.149),(.034,.004)],'687670',METAL)
    # A lone blue enamel mug on a tiled windowsill, just out of the way.
    mug=Part('OldMug')
    cup(mug,0,.0,.0,'b3c5b8')
    mug.finish((-3.449,.897,-4.034))
    cup(p,1.951,.897,-4.033,'c3b090')
    thermos(p,.937,.126,-3.652,'8c2e21')
    p.start((3.912,.0,2.921))
    for s in [-1,1]:
        p.slab(.0,.201,s*.353,.896,.375,.617,'b9b8a1',ROAD,.026)
        p.box(.0,.408,s*.353,.793,.034,.518,'483a27',ROAD)
        for i in range(6):
            a=u(-.36,.36);z=s*.352+u(-.194,.194)
            for j in range(7):leaves(p,(a+u(-.112,.112),u(.502,.682),z+u(-.08,.08)),u(.0,tau),u(.036,.099))
            p.rod((a,.42,z),(a+.016,.734,z-.035),.008,'4f6e34',FOLIAGE)
            if i in [0,2,4]:oval(p,(a+.081,.481,z),(.077,.068,.071),pick(['af542b','b34728','757938']),FOLIAGE)
    p.start()
    for i in range(6):plant(p,-2.977+.304*i,.0,-3.401,u(.096,.131))
    for x,z in [(2.312,4.01),(3.087,4.123),(4.183,-2.152),(4.156,-2.681),(-1.643,4.11),(-2.264,4.21)]:plant(p,x,0.,z,.226)
    # Fallen leaves stick to the concrete after a shower.
    for i in range(116):
        x=u(-4.115,4.267);z=u(-3.263,4.369)
        if x<-.352 and i%3:continue
        s=u(.031,.073);a=u(-pi,pi)
        p.start((x,u(.001,.006),z),a)
        p.add([(-s,0.,0.),(-.3*s,.003,.5*s),(s,.007,0.),(-.22*s,.005,-.5*s)],[(0,1,2,3)],pick(['605f3f','797645','72683d','656342','88704b']),FOLIAGE)
    p.finish()


def beyond():
    p=Part('OutsideTheDoor')
    # The back lane ends at a little newsstand. Rooflines separate it
    # from the factory water tower two streets away.
    p.box(0,-.18,9.942,68.,.253,5.079,'69695f',ROAD)
    for j in range(7):
        x=(j-3)*5.32
        p.start((x,.0,10.811),pi)
        h=u(2.116,2.617)
        p.box(0,h*.5,0,5.339,h,1.083,pick(sand),WALL)
        p.box(0,h+.037,.59,5.315,.131,.321,slate,ROAD)
        for k in range(16):p.box((k-7.5)*.33,h+.114,.59,.323,.048,.394,pick(tin),ROAD)
        for k in range(6):
            y=u(.94,1.747)
            p.box(u(-2.078,2.074),y,.55,u(.154,.334),u(.189,.467),.005,pick(['c1aa7f','9a7855','b86e51','bc9564']),PAPER,(0.,0.,u(-.174,.192)))
        if j%2:
            p.box(.0,.996,.657,1.72,2.007,.178,'514537',WOOD)
            for x in [-1,1]:p.box(.436*x,1.916,.754,.763,.066,.031,wax,WOOD)
            p.box(.0,1.002,.756,1.613,1.715,.034,pick(['4b675c','874934','4c5449']),WOOD)
    p.start()
    for i,x in enumerate([-13.814,-1.687,10.142]):
        z=8.84
        p.rod((x,.0,z),(x,6.24,z),.106,'6b6c63',WALL,12,.081)
        for a in [5.292,6.068]:
            p.box(x,a,z,.112,.11,1.812,ash,WOOD)
            for j in range(4):
                b=z+(j-1.5)*.534
                p.rod((x,a,b),(x,a+.194,b),.047,'526562',METAL)
                p.rod((x,a+.119,b),(x,a+.148,b),.081,'6f8280',METAL)
                if i>0:wire(p,(x,a+.142,b),([-13.814,-1.687][i-1],a+.142,b),.521+.116*j,.013)
        if i==1:
            p.pipe([(x,4.73,z),(x,4.942,z-.197),(x,4.933,z-1.135),(x,4.785,z-1.529)],.043,iron)
            oval(p,(x,4.754,z-1.566),(.151,.113,.294),'a39879',METAL)
            oval(p,(x,4.675,z-1.567),(.124,.071,.24),'f7d68e',LAMP)
            p.box(x,1.582,z-.121,.359,.671,.086,'b09468',PAPER,(.0,-.136,.03))
    for i,(x,z) in enumerate([(-7.391,-2.763),(7.282,-3.391),(-3.464,-9.258),(5.784,-9.22),(6.046,7.624),(-8.87,8.938),(-8.338,-9.556)]):
        h=u(2.513,4.341)
        p.rod((x,0,z),(x+.423,h,z),.192,'503d2e',WOOD,9,.112)
        for j in range(6):
            a=tau*j/6.
            above=V((x+u(-.491,.564),h+u(1.285,3.462),z))+V((1.158*cos(a),0,1.684*sin(a)))
            p.rod((x+.423,h,z),above,.101,wood,WOOD,7,.033)
            for m in range(6):
                pos=above+V((u(-.884,.988),u(-.455,.897),u(-1.191,.871)))
                oval(p,pos,(u(.646,1.421),u(.692,1.354),u(.776,1.36)),pick(['475438','64773e','525d40','466245','79814a','4e633d']),FOLIAGE,n=7,h=4,rough=.273,smooth=False)
    # A block of flats along the horizon and one small satellite aerial.
    p.start((-2.993,.0,-18.692))
    p.box(0,5.511,0,12.48,10.91,5.429,'887261',WALL)
    for j in range(4):
        for i in range(6):
            p.box((i-2.5)*2.065,1.678+j*2.734,2.727,1.204,1.529,.061,pick(['506669','424e52','566161','ab966c']),WALL)
            p.box((i-2.5)*2.065,.897+j*2.734,2.732,1.44,.104,.194,'b69979',WALL)
    p.box(0,11.041,0,12.812,.293,5.78,'5f605b',WALL)
    p.start((6.983,0,-23.744))
    lathe(p,0.,0.,0.,[(0,1.799),(11.963,1.128),(13.,2.73),(15.732,2.731),(16.317,.049)],'947b69',WALL,25)
    for h in [13.15,15.666]:brass_ring(p,(.0,h,.0),2.748,.105,'705f52',METAL,26)
    p.rod((.7,13,.0),(.7,17.891,.0),.031,iron)
    p.start((-3.871,.0,-4.986))
    p.rod((0,1.,.0),(0,6.336,.0),.029,slate)
    p.rod((-.811,6.287,.014),(.817,6.314,.013),.013,slate)
    for j in range(10):
        w=.337 if j else .724
        p.rod((-.711+j*.16,6.307,-w),(-.711+j*.16,6.307,w),.011,'8b8d83')
    # A kink at either end of the lane hides the seam with the sky.
    p.start()
    p.box(.0,-.183,5.964,71.,.252,3.641,'756f62',ROAD)
    for s in [-1,1]:
        p.box(s*13.745,1.296,4.169,13.201,2.761,.917,'825644',WALL)
        p.box(s*13.745,2.685,4.482,13.228,.173,.498,'494a48',ROAD)
        p.box(s*21.309,2.151,6.341,2.212,4.496,8.291,'90664f',WALL)
        p.box(s*17.956,1.449,8.92,5.308,2.979,2.612,'98654e',WALL)
        p.box(s*17.956,2.931,8.92,5.746,.185,2.947,'4d5048',ROAD)
        p.box(s*10.381,1.04,4.695,1.782,2.091,.169,'595041',WOOD)
        p.box(s*10.381,2.146,4.806,1.967,.163,.653,'766e59',METAL)
        p.box(s*10.381,1.057,4.793,1.61,1.95,.031,'456054',WOOD)
        for i in range(6):
            x=s*(8.671+i*1.613)
            p.box(x,.227,4.775,1.272,.485,.341,'9f7660',WALL)
            for j in range(5):
                a=(x+u(-.467,.467),u(.453,.641),4.819+u(-.072,.07))
                oval(p,a,(u(.094,.246),u(.182,.426),.182),pick(['6e7845','717947','797c33','495932']),FOLIAGE,n=7,h=4)
        # Stacks of crates under a former soda stand physically narrow the passage.
        for i in range(4):
            x=s*(7.899+.485*i)
            for j in range(3+i%2):
                z=6.84-.34*i
                p.box(x,.161+.355*j,z,.453,.332,.721,pick(['826345','937251','66523f']),WOOD)
                for k in [-1,1]:
                    p.box(x+.223*k,.154+.355*j,z,.038,.309,.524,'503930',WOOD)
                    p.box(x+.21*k,.245+.355*j,z,.071,.061,.765,'997654',WOOD)
                p.box(x,.27+.355*j,z-.368,.426,.021,.026,'c39968',WOOD)
    p.start((-14.381,.0,.236))
    p.box(.0,2.342,.0,9.27,4.98,5.14,'806c61',WALL)
    for i in range(8):
        p.box((i-3.5)*1.11,3.919,2.592,.891,1.336,.041,'567272',METAL)
        p.box((i-3.5)*1.11,3.919,2.622,.043,1.341,.041,'958563',WOOD)
    p.box(.0,4.854,.0,9.51,.186,5.532,'595854',METAL)
    p.finish()

if __name__=='__main__':
    clear()
    sidewalk()
    bungalow()
    entrance()
    arbor()
    hanging()
    things()
    beyond()
    supper()
    students()
    output('PeachYard08',(.373,1.547,3.499),(.081,1.307,-3.783))
