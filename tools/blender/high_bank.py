"""The narrow track behind number 12 runs along the high bank of the stream.
The ground profile and the woven boundaries match high_bank.gd. The climb,
both landings and the walk through the blue tunnel are continuous with the lane.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from seeds import *
from hillside import quilt
from blue_tunnel import house, summer_box
from stone_game import game_objects
from orchard_edge import backdrop

TRAIL=[(-14.016,-3.082),(-14.016,-2.134),(-21.75,-2.134),(-21.75,-3.864),
       (-25.94,-3.864),(-25.94,-4.991),(-30.46,-4.991),(-30.46,-3.834),
       (-42.406,-3.834),(-42.406,-13.793),(-30.46,-13.793),(-30.46,-8.674),
       (-25.94,-8.674),(-25.94,-7.44),(-21.75,-7.44),(-21.75,-8.733),(-14.016,-8.733)]
LOW=.262
TOP=3.412
def height(x):
    return .125*min(1,max(0,(-x-10.387)/.617))+.137*min(1,max(0,(-x-13.725)/1.216))+3.15*min(1,max(0,(-x-21.75)/8.71))

def center(x):
    return -5.229-.433*min(1,max(0,(-x-17)/4.75))-1.248*min(1,max(0,(-x-22.)/7.49))

def track():
    p=Part("LongBank")
    rows=[]
    clay=['a29164','948053','a18a5f','99845c','927c57','957952']
    # The bank falls away toward the river. On the other side, a patchwork
    # of tiny plots steps towards the ridge. Match height at every grade break.
    for x in [-10.397,-11.004,-12.392,-13.725,-14.941,-17.171,-19.332,-21.75,-23.82,-25.94,-28.392,-30.46,-32.51,-34.621,-36.13,-38.573,-40.884,-42.406,-43.48,-48.1,-54.]:
        far=x< -42.45
        y=height(x)-.014 if not far else 3.392+R(-1.51,.617)
        west=x<=-30.46
        if x>=-13.725:
            row=[(x,y,z) for z in [-6.374,-6.272,-6.175,-5.911,-4.918,-4.738,-4.291,-4.171,-4.139]]
        else:
            first=-8.975 if x> -29. else -14.169
            last=-1.838 if x> -24.21 else -3.616
            row=[(x,-1.286,first-1.195),(x,y-.48,first-.508),(x,y,first),(x,y,(first+center(x))*.5),(x,y,center(x)),(x,y,(last+center(x))*.5),(x,y,last),(x,y-.472,last+.516),(x,-1.513,last+1.895)]
        rows.append(row)
    quilt(p,rows,clay)
    # Scuffed strip down the path and flat stones at slightly different angles.
    for i in range(96):
        x=-10.551-i*.31
        z=center(x)+.22*sin(x*1.3)+.075*cos(x*2.15)
        rise=.348 if -30.46<x<-21.75 else ( .114 if -14.941<x<-13.725 else 0)
        if x> -14.86:continue
        for j in range(6):
            px=x+R(-.191,.18)
            dz=R(-1.137,1.137)
            if -26.6<x< -25.2:dz*=.5
            size=R(.09,.381)
            p.box(px,height(px)-.026,z+dz,size,.038,R(.041,.26),pick(['ac9167','ae9168','ab9267','ad9264','947957']),ROAD,(.0,R(-.066,.066),-rise))
        if rise>.32 and i%2==0:
            for side in [-1,1]:
                q=R(-.27,.23)
                oval(p,(x,height(x)-.021,z+q+side*.312),(.36,.047,.394),pick(['968877','94806c','88735f','aaa18e']),ROAD,(.0,R(-.12,.12),-.33),8,3,.13,False)
    for i in range(339):
        x=R(-42.25,-14.6)
        z=center(x)+R(-1.404,1.404)
        s=R(.013,.075)
        oval(p,(x,height(x),z),(s,.48*s,.67*s),pick(['796143','715e41','baa987','aa9664','87785f']),ROAD,R(0,tau),5,2,.11,False)
    p.finish()

def wild():
    p=Part("MountainMint")
    wood=['8f6c46','6a5135','705537','856442','92784d']
    grass=['758648','70803e','abb354','5f793d','98934d','858f3c','6d803a','918245']
    for i,(a,b) in enumerate(zip(TRAIL,TRAIL[1:])):
        w=V(b)-V(a)
        count=max(1,int(w.length/.98))
        line=[]
        for j in range(count+1):
            x,z=V(a)+w*j/count
            y=height(x)
            high=R(.644,.968) if i not in [7,8] else .644
            if j<count:
                lean=R(-.089,.087)
                p.rod((x,y-.088,z),(x+lean,y+high,z-.023),R(.031,.056),pick(wood),WOOD,6,.026)
                if j%3==0:
                    p.rod((x+lean,y+high-.086,z-.023),(x+lean+.061,y+high+.092,z+.068),.023,pick(wood),WOOD,6,.013)
            line.append((x,y,z))
        for j in range(2):
            p.pipe([(x,y+.255+.293*j+R(-.043,.043),z+.011) for x,y,z in line],.021 if j else .015,pick(wood),WOOD,6)
        for j in range(int(w.length*3.6)):
            x,z=V(a)+w*R(0,1)
            x+=R(-.205,.197)
            z+=R(-.213,.214)
            y=height(x)-.042
            if i==7 and x< -37.3:continue
            s=R(.19,.69)
            for k in range(7):
                angle=k*2.41+R(-.272,.21)
                blade(p,(x,y,z),angle,s*R(.03,.095),s*R(.21,.79),s*.538,s*R(.28,1.23),pick(grass))
            if j%5==0:
                top=(x+.096,y+s*1.039,z-.043)
                p.rod((x,y,z),top,.006,'718043',FOLIAGE,4)
                if j%2:oval(p,top,(.021,.144,.021),'b8a352',FOLIAGE,(0,.21,.39),6,3,.05,False)
                else:
                    for n in range(5):
                        blade(p,top,tau*n/5,.024,.055,.008,.032,pick(['f1d270','ebdab2','d5c595']))
    p.finish()

def gate():
    p=Part("GardenJamb")
    for s in [-1,1]:
        z=-5.267+.995*s
        p.box(-14.011,1.231,z,.405,2.216,.199,'6a5444',ROAD)
        p.box(-14.011,2.335,z,.462,.088,.255,'9d866e',WALL)
        p.box(-13.801,1.114,z,.037,.647,.158,'974838',PAPER)
        for j in range(7):
            p.box(-13.779,.922+j*.066,z,.012,.009,.086,'734331',PAPER,.011)
    p.box(-14.011,2.332,-5.278,.358,.137,2.081,'63503d',WOOD)
    for i in range(16):
        z=-6.38+i*.151
        p.box(-14.002,2.452,z,.657,.075,.154,pick(['5b554a','504d47','595049']),WALL,(0,0,-.152))
        p.rod((-14.295,2.54,z),(-13.676,2.438,z),.045,'68645e',WALL,8)
    p.finish()
    p=Part("OrchardWing")
    # Local Y hinge. The door swings out into the space beside the first tree.
    p.box(0,.965,.876,.067,1.839,1.751,'436565',METAL)
    for z in [.019,.871,1.738]:
        p.box(.04,.951,z,.073,1.845,.051,'344946',METAL)
    for i in range(15):
        z=.075+.115*i
        p.box(.043,.923,z,.04,1.666,.022,'4b6963',METAL)
        for j in range(4):
            h=R(.026,.218)
            p.box(.067,.122+h*.5,z+R(-.014,.018),.008,h,.019,pick(['82503a','794e34','6a4636']),METAL)
    for j in [.083,.862,1.841]:
        p.box(.067,j,.873,.068,.06,1.756,'3f5049',METAL)
        p.box(-.047,j,.873,.039,.073,1.756,'465c5c',METAL)
        for z in [.023,.251,.924,1.478,1.733]:
            oval(p,(.101,j,z),(.013,.021,.021),'978060',METAL,n=7,h=3)
    for h in [.249,1.448]:
        p.rod((0,h,0),(0,h+.179,0),.063,'432e23',METAL)
    p.pipe([(.072,.803,1.487),(.172,.803,1.487),(.172,1.098,1.487),(.072,1.098,1.487)],.017,'92774d',METAL)
    p.box(.142,1.197,1.641,.081,.056,.416,'73533b',METAL)
    p.pipe([(.175,1.064,1.501),(.18,1.052,1.433),(.194,.924,1.411),(.211,.861,1.36)],.012,'b6462c',FABRIC,6)
    p.finish((-14.07,.154,-6.153))

def old_tree(p,at,n):
    x,z=at
    y=height(x)
    p.start((x,y,z),.46*n)
    bark='514033' if n!=2 else '786044'
    # Low split trunk, a long nearly horizontal bough, bark polished by shoes.
    p.pipe([(0,-.08,0),(.052,.46,.026),(-.038,.746,.072),(-.129,1.335,.027),(.058,2.167,-.012),(-.162,3.146,.095)],[.23,.194,.167,.122,.082,.012],bark,WOOD,9)
    for j in range(7):
        a=j*tau/7
        p.pipe([(.05,.34,.05),(.209*cos(a),.084,.212*sin(a)),(.598*cos(a),-.098,.665*sin(a))],[.088,.069,.023],bark,WOOD,7)
    for i in range(11):
        a=i*2.40+n*.334
        d=R(1.498,2.206)
        h=.604+i*.191
        tog=1 if n<2 else .729
        mid=V((.72*cos(a),h+.281,.62*sin(a)))
        end=V((d*cos(a)*tog,h+R(1.414,2.09),d*sin(a)*tog))
        elbow=mid.lerp(end,.56)+V((.1,.184,.012))
        if i==0:mid=V((.529,.882,.062))
        p.pipe([(-.062,h,.045),mid,elbow,end],[.127-.006*i,.085,.043,.019],bark,WOOD,8)
        for j in range(4):
            v=end+V((R(-.61,.59),R(.01,.694),R(-.514,.606)))
            p.rod(elbow,v,.027,bark,WOOD,5,.008)
            if n==2 and rng.random()<.795:continue
            tint=pick(['446534','67853a','6b8137','546930','798839','758839','82974a'])
            r=R(.521,.935)*tog
            oval(p,v,(r,.61*r,.83*r),tint,FOLIAGE,a,7,4,.287,False)
            for k in range(12):
                w=a+k*2.4
                blade(p,v+V((.81*r*cos(w),R(-.4,.34)*r,.78*r*sin(w))),w,.077,.273,.148,R(-.18,.009),tint)
            if n==2 or (j>0 and rng.random()<.744):continue
            q=v-V((-.029,r*.551,.013))
            for k in range(2):
                pt=q+V((k*.108,.0,k*.082))
                p.rod(pt,pt+V((.05,.19,.097)),.007,'957137',WOOD,5)
                oval(p,pt,(.064,.069,.057),pick(['e2a441','e49233','cd7535','ecb04e']),PAINT,R(0,3.),7,4)
    # Weathered lime follows the trunk profile. The top edge has fine
    # brush streaks and gaps where the tree has already outgrown the wash.
    h=[R(.233,.426) for _ in range(34)]
    tones=[['938672','968a70','948468','9a906f','897452'][int(R(.0,4.999))] for _ in range(34)]
    def edge(j,y):
        q=y/.541
        r=.233-.036*q
        return (.052*q+r*cos(j*tau/34),y,.026*q+r*sin(j*tau/34))
    for j in range(34):
        if j in (7,19):continue
        next=(j+1)%34
        pts=[edge(j,.021),edge(next,.021),edge(next,h[next]),edge(j,h[j])]
        p.add(pts,[(0,2,1),(0,3,2)],tones[j],WALL)
        if j%3:
            p.rod(edge(j,.139),edge(j,.234+.121*cos(j*4.1)),.007,'756347',WOOD,4)
    p.pipe([(-.196,.42,-.124),(-.283,.408,.141),(.051,.413,.233),(.245,.41,.037),(.175,.418,-.183),(-.112,.418,-.209)],.016,'754333',FABRIC,6,True)
    p.start()

def hillside():
    p=Part("TwoApricots")
    old_tree(p,(-16.774,-3.13),0)
    old_tree(p,(-19.141,-7.897),1)
    for j in range(45):
        x=pick([-16.79,-19.14])+R(-1.799,1.264)
        z=(-3.291 if x> -17.92 else -7.94)+R(-.682,.766)
        oval(p,(x,LOW+.035,z),(.054,.049,.056),pick(['d18435','dc9337','b17939','e18827']),PAINT,R(0,3.),7,4)
        blade(p,(x-.055,LOW+.017,z),R(0,tau),.035,.128,.054,-.004,'717745')
    # A sloping forked prop, a fruit stained rag and its low stone foot.
    for i in range(6):
        oval(p,(-15.477+.19*cos(i),LOW+.113,-3.39+.176*sin(i)),(.198,.125,.168),'816c58',ROAD,i,6,4,.21,False)
    p.pipe([(-15.467,LOW+.092,-3.338),(-15.576,LOW+.832,-3.352),(-15.82,LOW+1.448,-3.129)],[.043,.039,.019],'876846',WOOD,8)
    p.rod((-15.576,LOW+.832,-3.352),(-15.878,LOW+1.494,-3.538),.033,'937445',WOOD)
    p.finish()
    p=Part("BareApricot")
    old_tree(p,(-40.568,-9.212),2)
    # Old tin cup under the spout and a replaced handle, tied up in cloth.
    p.start((-39.81,TOP,-8.51))
    oval(p,(0,.104,0),(.431,.234,.492),'867767',ROAD,-.26,8,4,.087,False)
    # A hinged tap under the lowest bough. Leave a real opening in its lip.
    p.rod((-1.258,.872,0),(.057,.782,0),.033,'61716a',METAL,10)
    p.rod((-1.258,-.087,0),(-1.258,.893,0),.039,'616f71',METAL)
    p.rod((.057,.794,0),(.057,.701,0),.043,'885937',METAL,12)
    p.rod((.057,.708,0),(.057,.699,0),.032,'2e3028',METAL,12)
    p.rod((-.26,.77,0),(-.26,.892,0),.042,'725c40',METAL,11)
    p.rod((-.379,.893,0),(-.14,.893,0),.021,'944534',METAL,9)
    for j in range(7):
        p.rod((-.142-.019*j,.812+.001*j,0),(-.153-.019*j,.812+.001*j,0),.043,'a8a185',FABRIC,9)
    p.finish()
    p=Part("WhiteMug")
    p.rod((0,-.104,0),(0,-.09,0),.107,'b6b29b',METAL,26)
    ring=[(.101,-.104),(.116,-.09),(.129,.099),(.134,.109),(.121,.114),(.113,.094),(.102,-.09)]
    for n in range(32):
        a,b=n*tau/32,(n+1)*tau/32
        for j in range(len(ring)-1):
            q=[]
            for k,t in [(j,a),(j+1,a),(j+1,b),(j,b)]:
                r,dy=ring[k]
                q.append((r*cos(t),dy,r*sin(t)))
            tone='dcd8bd' if j<2 else ('476464' if j<5 else 'b6aa86')
            if n in (1,2,9,10,11,22) and 1<j<5:tone='834d33'
            p.add(q,[(0,1,2),(2,3,0)],tone,METAL,True)
    p.pipe([(0,.086,.122),(.002,.092,.182),(.009,.074,.207),(.009,-.034,.207),(.003,-.068,.184),(0,-.067,.108)],.014,'b9a57e',METAL)
    p.rod((.008,-.04,.207),(.008,.064,.207),.017,'a74d31',FABRIC,8)
    for n in range(6):
        a=n*tau/6
        oval(p,(.126,.006+.027*sin(a),.027*cos(a)),(.006,.016,.017),'b74625',PAINT,a*.1,7,4)
    oval(p,(.128,.006,.0),(.007,.015,.014),'d49c3d',PAINT,0,7,4)
    p.finish((-39.749,TOP+.431,-8.496))
    p=Part("MugWater")
    p.rod((0,-.004,0),(0,0,0),.111,'638585',PAINT,28)
    p.finish((-39.749,TOP+.49,-8.496))
    p=Part("OneDrop")
    oval(p,(.0,.0,.0),(.012,.021,.012),'8cafab',PAINT,.0,8,5)
    oval(p,(.011,.007,.0),(.004,.007,.004),'f7ecbe',PAINT,.0,6,4)
    p.finish((-39.753,TOP+.68,-8.51))
    p=Part("SplashRing")
    p.pipe([(.066*cos(t*tau/22),.0,.066*sin(t*tau/22)) for t in range(22)],.002,'cec997',PAINT,4,True)
    p.finish((-39.749,TOP+.493,-8.496))

def main():
    clear()
    rng.seed(72181)
    track()
    wild()
    gate()
    hillside()
    house()
    summer_box()
    game_objects()
    backdrop()
    output('HighBank08',(-16.13,1.85,-5.36),(-28.,3.,-6.27))

if __name__=='__main__':main()
