"""A child's eye line under the lowest row of pennants, facing the wet yard.
The three pairs walk on the negative-Z axis towards the bent brass hook.
Independent knees, heels, cuffs and cords. Visible surfaces in metres.
"""
from pathlib import Path
import sys
from math import sqrt
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from north_window import lathe, brass_ring, plant
from lanes import road_bike
from town_strip import bench, masonry, flake, pumpkin
r=Random(306)
u=r.uniform
pick=r.choice
brass="ca954d"
rope="dfa452"
oak="624534"
shadow="3f332b"
wet="718083"
dry="8d7762"
milk="e2d5ab"
wall="b3a584"
dark="332e2c"
def courtyard():
    p=Part("ClinicFloor")
    p.box(0,-.079,-1,9,.107,12,"514b41",WALL)
    for j in range(12):
        for i in range(-6,6):
            x=(i+(j%2)*.49)*.638
            z=1.-j*.443
            p.slab(x,-.021,z,.636,.041,.441,pick(["877967","827767","7f7564","7e7564"]),WALL,.004,.001,steps=1)
    for s in [-1,1]:
        for i in range(3):
            x=s*(.98+i*.418)
            p.box(x,.828,-3.52,.421,1.81,.17,wall,WALL)
            p.box(x,.337,-3.42,.423,.675,.058,"536459",WALL)
            p.box(x,.055,-3.377,.423,.11,.062,shadow,WOOD)
        p.box(s*.781,.97,-3.461,.11,2.01,.274,oak,WOOD)
        p.box(s*2.02,.92,-1.,.224,2.12,5.18,wall,WALL)
        p.box(s*1.9,.337,-1.,.066,.675,5.18,"546553",WALL)
        p.box(s*1.889,.055,-1.,.075,.11,5.18,shadow,WOOD)
        p.box(s*1.857,.672,-1.,.04,.047,5.18,oak,WOOD)
        flake(p,s*1.286,.362,-3.389,.863,.591,16,["948b76","867966","796959"])
        p.box(s*.715,.979,-3.51,.045,2.,.054,"8c6947",WOOD)
        p.box(s*.876,.033,-3.16,.19,.066,.263,"876649",WOOD,.42*s)
        p.start((s*.707,0,-3.57),s*1.83)
        p.box(s*.356,.876,0,.71,1.74,.065,"5b4b3e",WOOD)
        for i in range(3):
            p.box(s*(.132+i*.207),.43,.045,.187,.643,.024,"745242",WOOD)
        p.box(s*.364,.87,.061,.69,.105,.041,oak,WOOD)
        p.start()
        # Short seats either side of the door leave the child's view clear.
        p.start((s*1.31,0,-1.617),pi*.5+s*.052)
        bench(p,0,0,1.939)
        p.start()
    p.box(0,.018,-3.494,1.492,.037,.201,"96704c",WOOD)
    # Irregular footprints on stone, darkened from the outside in.
    for j in range(7):
        x=(-1)**j*.116+u(-.049,.046)
        z=-3.29+j*.355
        a=u(-.325,.246)
        p.start((x,0,z),a)
        for k in range(4):
            oval(p,(0,.00074,.022*k),(.044,.0008,.013),"5e6056",WALL,n=7,h=3,rough=.13)
        oval(p,(0,.00074,-.063),(.035,.0008,.029),"605f53",WALL,n=8,h=3,rough=.13)
        p.start()
    # A pan catches drips and a broken umbrella leans against the bench.
    lathe(p,.752,0,-1.035,[(0,.117),(.029,.143),(.121,.196),(.131,.206),(.134,.19),(.099,.181),(.04,.12),(.038,.0)],"c3bc95",PAINT,24)
    brass_ring(p,(.752,.131,-1.035),.201,.0081,"414d5c",PAINT,28)
    p.rod((.752,.057,-1.035),(.752,.081,-1.035),.168,"879994",PAINT,26)
    p.start((-.838,.008,-1.657),(.2,0,.501))
    p.rod((0,0,0),(0,.691,0),.009,wet,METAL)
    p.pipe([(0,.677,0),(0,.832,0),(.011,.853,0),(.034,.859,0),(.049,.847,0),(.054,.803,0)],.018,"8c5436",WOOD)
    for i in range(10):
        a=tau*i/10
        p.rod((0,.101,0),(cos(a)*.047,.572,sin(a)*.047),.014,pick(["79593a","ab7141","9b583e"]),FABRIC,6,.035)
    brass_ring(p,(0,.361,0),.054,.016,oak,FABRIC)
    p.start()
    for i in range(3):pumpkin(p,-1.01-.235*i,-2.94,u(.123,.157),pick(["ab7432","606436","b59249"]))
    p.finish()
    p=Part("BlueOutside")
    p.box(0,-.154,-6.685,12,.151,6.195,wet,ROAD)
    for i in range(4):
        for j in range(3):
            p.slab(-.726+j*.717,-.058,-3.981-.751*i,.688,.047,.725,pick(["7f8985","98a19a","99a49e"]),WALL,.03,.005,u(-.024,.024))
    for j in range(37):
        oval(p,(u(-1.37,1.37),-.0341,u(-6.4,-3.73)),(u(.078,.368),.003,u(.011,.119)),pick(["abbab0","a0aaa2","b3c2b9"]),WALL,n=9,h=3,rough=.21)
    masonry(p,0,-6.919,6,1.09,tones=["717978","747f7c","707b7b","657572"])
    p.box(0,1.481,-6.927,6,.846,.192,"c3c4b1",WALL)
    for i in range(3):plant(p,-.654+i*.403,-.034,-6.245,.134)
    road_bike(p,(-.741,-.017,-4.904),.219)
    p.start()
    p.finish()

def fringes():
    # The worn reverse of three heavy velvet flags. Each loop has a pin,
    # a seam and a little twist. The short central cord hangs loose.
    for idx,(x,y,z,dy,c) in enumerate([(-.436,.327,.062,.092,"833528"),(.422,.344,.074,-.076,"87322e"),(-.013,.349,0,.034,"93332b")]):
        p=Part("Velvet%d"%idx)
        def place(i,h=0,d=.0):
            return (i,abs(i)*.168+i*dy+h,.011*cos(40*i+.755*idx)+.006*sin(71*i)+d+.069*i)
        for i in range(51):
            a=-.259+i*.0102
            b=a+.0102
            p.add([place(a),place(b),place(b,.527),place(a,.527)],[(0,1,2,3),(3,2,1,0)],c,FABRIC,True)
        for h,th,col in [(.003,.005,brass),(.013,.002,"b78039"),(.042,.0015,rope),(.056,.002,"b88642")]:
            p.pipe([place(-.254+i*.01,h,.004) for i in range(52)],th,col,FABRIC,5)
        for j in range(16):
            a=-.248+.031*j
            p.pipe([place(a,.034,.004),place(a+.008,.022,.004),place(a+.016,.034,.004),place(a+.024,.022,.004),place(a+.031,.034,.004)],.0017,brass,FABRIC,5)
        p.finish((x,y,z))
        for group in range(4):
            q=Part("Knot%d%d"%(idx,group))
            ox=-.252+group*.126+.061
            for j in range(10):
                a=ox-.057+j*.0125
                l=u(.041,.064)+(.031 if j==4 and group==1 else .0)
                xx,yy,zz=place(a,0,.0)
                xx-=ox
                dz=u(-.012,.012)
                dx=u(-.01,.01)
                q.rod((xx,yy,zz),(xx+dx,yy-l,zz+dz),u(.0019,.0032),pick(["d59547","b17938","e2af5d","b78544"]),FABRIC,5,.004)
                q.rod((xx,yy-.006,zz),(xx+dx*.25,yy-.016,zz+dz*.26),.0042,"ae6934",FABRIC,5)
                if j in [4,9]:
                    for k in range(3):
                        q.rod((xx+dx,yy-l,zz+dz),(xx+dx+u(-.008,.008),yy-l-u(.004,.023),zz+dz+u(-.009,.009)),.0013,"c18a46",FABRIC,4,.00053)
            q.finish((x+ox,y,z))

def shoe(p,s,boot,ink,mark):
    # A pressed rubber sole, vamp, heel, toe and a stitched repair.
    p.slab(0,.011,.04,.097,.021,.246,"302e28" if boot else "c4b186",PAINT,.048,.003,steps=6)
    p.slab(0,.024,.04,.098,.013,.246,"a99054" if boot else ink,PAINT,.047,.002,steps=6)
    for j in range(9):
        p.box(0,.012,j*.014+.007,.096,.009,.006,"252826" if boot else "b6a27e",PAINT)
    oval(p,(0,.045,.057),(.049,.031,.104),ink,PAINT if boot else FABRIC,n=18,h=8)
    oval(p,(0,.069,-.009),(.044,.051,.073),ink,PAINT if boot else FABRIC,n=14,h=6)
    if boot:
        lathe(p,0,.047,-.012,[(0,.041),(.053,.048),(.098,.049),(.179,.063),(.24,.071),(.258,.073),(.26,.064),(.19,.056)],ink,PAINT,16)
        brass_ring(p,(0,.303,-.012),.069,.006,"ba934c",PAINT,18)
        brass_ring(p,(0,.096,-.012),.047,.003,"333837",PAINT,18)
        for i in range(4):
            p.rod((-.019,.105+.037*i,.041),(.018,.105+.037*i,.041),.0029,"596054",PAINT)
        for j in range(19):
            a=u(0,tau)
            oval(p,(cos(a)*.045,u(.054,.137),-.008+sin(a)*.044),(u(.002,.011),u(.003,.009),.006),pick(["7e653b","765531","947246"]),ROAD,n=6,h=3)
        p.slab(0,.214,.053,.046,.061,.007,"b39254",PAINT,.004,.001)
        p.slab(0,.214,.059,.032,.047,.007,"4b564b",PAINT,.003,.001)
    else:
        # Patched red five-petalled flower on mum's old blue shoes.
        p.pipe([(.044*cos(a),.073+.022*sin(a),-.008+.057*sin(a)) for a in [tau*k/20 for k in range(20)]],.003,"80765a",FABRIC,6,True)
        p.pipe([(-.044,.079,.019),(-.035,.093,.019),(0,.115,.024),(.036,.091,.019),(.045,.079,.019)],.008,ink,FABRIC,5)
        oval(p,(-s*.042,.087,.018),(.007,.008,.008),"d4b575",METAL,n=8,h=4)
        if mark:
            for i in range(5):
                a=tau*i/5
                oval(p,(cos(a)*.014,.071+.003*sin(a),.099-sin(a)*.013),(.008,.006,.009),"db643e",FABRIC,n=8,h=4)
            oval(p,(0,.074,.099),(.007,.005,.007),"f8cd66",FABRIC,n=7,h=3)
        else:
            for j in range(3):p.rod((-.025,.073,.056+j*.015),(.025,.073,.056+j*.015),.0041,"e6d9ba",FABRIC)
        p.rod((0,.082,0),(0,.216,-.007),.032,"a69c7e",FABRIC,13,.039)

def pairs():
    for i in range(3):
        for k,s in enumerate([-1,1]):
            boot=(i==0 or i==1 and k==1 or i==2 and k==0)
            p=Part("Shoe%d%d"%(i,k))
            ink=("3e493c" if i else "635343") if boot else ("3e4a59" if i==2 else "815344")
            shoe(p,s,boot,ink,i==2)
            p.finish()
            p=Part("Leg%d%d"%(i,k))
            cloth=["56473a","7b6553","4b515a"][i]
            y=.245 if boot else .167
            shape=[(0,.047),(.054,.053),(.089,.057),(.103,.075),(.12,.058),(.163,.072)] if boot else [(0,.086),(.034,.089),(.073,.083),(.113,.087),(.226,.078)]
            lathe(p,0,y,-.009,shape+[(.276,.079),(.398,.094),(.627,.098),(.883,.106),(1.112,.122)],cloth,FABRIC,14)
            if not boot:
                lathe(p,0,y,-.009,[(0,.088),(.007,.09),(.043,.093),(.048,.087)],"736354" if i==1 else "666963",FABRIC,14)
                brass_ring(p,(0,y+.039,-.009),.091,.0032,"b19872",FABRIC,16)
            p.finish()
        p=Part("Coat%d"%i)
        oval(p,(0,.972,0),(.212,.311,.123),["96765a","914e3c","636956"][i],FABRIC,n=12,h=6)
        p.finish()
        if i==0:
            p=Part("SoyPail")
            # An enamel pail, two blue rings. The visitor puts it down.
            lathe(p,0,0,0,[(0,.089),(.024,.093),(.212,.123),(.223,.126),(.233,.128),(.233,.122),(.226,.119),(.208,.116),(.21,.0)],"ccc6a6",PAINT,18)
            for y,rad in [(.224,.127),(.164,.118),(.148,.115),(.012,.093)]:brass_ring(p,(0,y,0),rad,.004,"3b5479",PAINT,18)
            p.pipe([(.134*cos(t),.202+.19*sin(t),0.) for t in [pi*j/19 for j in range(20)]],.0056,"87877c",METAL,6)
            p.rod((-.046,.391,0),(.046,.391,0),.0134,oak,WOOD)
            p.finish()
            p=Part("PailHand")
            skin="a27858"
            oval(p,(.008,.424,.006),(.054,.043,.036),skin,PAINT,n=12,h=7)
            for j in range(4):
                x=-.024+.019*j
                bend=.011*abs(j-1.5)
                p.pipe([(x,.435,.014),(x,.399+bend*.3,.025),(x,.378+bend*.26,.017),(x,.373+bend*.19,-.002),(x,.377,-.014)],.0096,skin,PAINT,7)
                oval(p,(x,.396+bend*.3,.024),(.0092,.014,.011),"a77d59",PAINT,n=7,h=4)
            p.pipe([(-.036,.446,-.002),(-.054,.41,.0),(-.047,.393,.014),(-.022,.389,.021)],.013,"b88965",PAINT,8)
            p.rod((0,.432,0),(-.016,.573,.008),.036,"a67b58",PAINT,12,.05)
            p.rod((-.014,.512,.003),(-.064,.85,-.021),.061,"585a4e",FABRIC,13,.079)
            p.rod((-.008,.487,.006),(-.017,.552,.006),.06,"76725d",FABRIC,12,.065)
            p.rod((-.017,.531,.004),(-.018,.54,.005),.066,"978563",FABRIC,12,.066)
            p.rod((-.025,.635,.0),(-.108,1.06,-.023),.076,"5f5e51",FABRIC,12,.089)
            p.finish()

if __name__=="__main__":
    clear()
    courtyard()
    fringes()
    pairs()
    output("Tassels08",(.011,.213,.771),(-.043,.251,-2.35))
