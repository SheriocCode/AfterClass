"""North Lane, midsummer 2001. Entry point for the raw Blender & GLB pair."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from hillside import topography
from august_house import *
def bridge():
    p=Part("LittleIronBridge")
    p.box(0,-.133,4.462,3.647,.261,6.492,'90887a',ROAD)
    for j in range(16):
        p.box(0,-.016,1.436+.4075*j,3.452,.037,.401,pick(['a08f77','9d927f','8f8473']),ROAD)
    for s in [-1,1]:
        x=s*1.756
        p.box(x,-.063,4.469,.183,.362,6.315,'674c3c',METAL)
        for j in range(6):
            z=1.454+j*1.209
            p.box(x,.477,z,.082,1.067,.082,'3c5050',METAL)
            p.box(x,.994,z,.105,.072,.105,'8e5139',METAL)
            if j<5:
                for dy in [-1,1]:
                    p.rod((x,.549-.312*dy,z),(x,.549+.312*dy,z+1.209),.021,'54605a',METAL,6)
        p.rod((x,.997,1.454),(x,.997,7.512),.046,'455254',METAL,10)
        p.rod((x,.205,1.454),(x,.205,7.512),.034,'564840',METAL,8)
        for z in [1.562,7.367]:
            p.box(x,.016,z,.381,1.363,.429,'786756',WALL)
            p.box(x,.734,z,.399,.083,.451,'a69174',WALL)
            p.box(x,.572,z,.403,.116,.438,'ba5942',METAL)
    # Riverside apron, tyre marks, the north alley, and the shop stoop.
    p.box(0,-.108,14.734,16.991,.204,15.003,'ab9f87',ROAD)
    p.box(0,-.103,18.588,98,.206,5.899,'686865',ROAD)
    for i in range(-13,14):
        p.box(3.527*i,.004,18.745,1.61,.01,.107,'c5b684',ROAD)
    p.box(0,.002,16.131,94,.012,.102,'cfc4a3',ROAD)
    p.box(0,-.105,-7.504,4.8,.202,18.977,'a6977a',ROAD)
    for j in range(13):
        p.box(0,-.028,.972-j*1.442,4.114,.057,1.431,pick(['aea38e','b2a68f','b3a790','ac9e87']),ROAD)
        for s in [-1,1]:
            if (s>0 or j not in [4,5]):
                p.box(s*2.203,.032,.972-j*1.442,.292,.13,1.409,'888275',ROAD)
    for x,z in [(.986,-2.874),(-1.36,-9.295),(1.929,12.387)]:
        p.rod((x,0,z),(x,.012,z),.301,'63645e',METAL,16)
        for i in range(5):p.box(x,.016,z+.075*(i-2),.346,.015,.024,'393b37',METAL)
    # Stone perch, a small bamboo wire sieve and a pair of child-size sandals.
    p.box(4.627,-.197,7.259,4.486,.406,.886,'9c8c74',ROAD)
    p.box(4.567,-.384,6.642,4.225,.312,.357,'817667',ROAD)
    for i in [-1,1]:
        p.slab(5.553+.105*i,.049,7.215,.102,.045,.228,'5a9892',PAINT,.037,.009,.26*i)
        p.box(5.574+.105*i,.085,7.176,.099,.057,.079,'649288',PAINT,.26*i)
    p.pipe([(4.752+.168*cos(tau*i/20),.04,7.241+.168*sin(tau*i/20)) for i in range(20)],.011,'bb9058',WOOD,6,True)
    p.rod((4.648,.041,7.37),(4.196,.057,8.332),.021,'956439',WOOD,9)
    for i in range(7):p.rod((4.63+i*.039,.032,7.125),(4.63+i*.039,.032,7.359),.003,'9f9775',FABRIC,4)
    p.finish()

def lanes():
    p=Part("Chisel")
    for n in range(3):
        p.start((2.586,0,-1.429-5.912*n),-pi/2)
        brick(p,0,0,-.019,5.974,1.683,.281,'78503d')
        p.box(0,1.522,.083,5.962,1.011,.187,pick(['b59c7c','c2ab8b','c9ba9f']),WALL)
        p.box(0,2.076,.022,6.033,.154,.468,'645d50',WALL)
        for s in [-1,1]:
            p.box(s*2.747,1.056,.151,.452,2.302,.413,'80614c',WALL)
            p.box(s*2.747,2.25,.151,.527,.141,.523,'6b6453',WALL)
        if n==0:
            p.box(0,1.453,.204,3.906,1.448,.137,'3d625f',METAL)
            for j in range(3):
                p.box(-1.21+1.211*j,1.463,.284,1.104,.997,.019,'dad1ae',PAPER,(0,0,.012*j))
        if n==1:
            p.box(0,1.195,.188,1.963,2.402,.211,'75352b',METAL)
            for j in range(-4,5):p.box(j*.209,1.147,.311,.033,2.158,.042,'943f31',METAL)
            p.box(0,2.425,.204,2.651,.224,.891,'665c4b',WOOD)
        if n==2:
            p.box(0,1.499,.226,4.61,.779,.097,'d8cfb7',PAPER)
    p.start((-2.558,0,-13.543),pi/2)
    brick(p,0,0,0,6.627,2.063,.291,'83533c')
    p.box(0,2.107,0,6.854,.142,.437,'756451',WALL)
    for i in range(18):
        x=-1.878+R(-1.143,1.304)
        p.rod((x,.079,.37),(x+.241,R(.957,1.783),.173),R(.022,.068),'836646',WOOD,7)
    # The turn to the stone steps.
    p.start((-1.69,0,-15.99))
    p.box(0,.992,0,.136,1.986,.149,'73482d',WOOD,(0,0,-.049))
    p.box(.093,1.684,.124,1.231,.398,.089,'775435',WOOD,(0,0,.033))
    p.box(.131,1.267,.173,.988,.281,.086,'836548',WOOD,(0,0,-.046))
    p.start((-3.011,.517,9.467))
    p.rod((0,-.518,0),(0,3.127,0),.066,'607377',METAL)
    p.box(0,2.415,0,1.367,1.254,.143,'226373',METAL)
    for s in [-1,1]:
        p.box(0,2.274,s*.077,1.294,.852,.031,'e0d8ba',PAPER)
        p.box(0,3.103,0,1.472,.098,.476,'494f48',METAL)
    # Small waist-high garbage sort enclosures and power cabinet.
    for i in [-1,1]:
        x=-3.812+i*.381
        p.start((x,0,11.771))
        p.slab(0,.516,0,.659,1.018,.616,'337366' if i<0 else '566474',METAL,.064,.012)
        p.slab(0,1.041,0,.727,.086,.69,'414844',METAL)
        p.box(0,.531,.313,.357,.296,.007,'d9cfb7',PAPER)
    p.start((1.85,0,-4.619))
    p.box(0,.799,0,.542,1.581,.813,'8b958a',METAL)
    p.box(-.286,1.179,0,.04,.327,.563,'d2ba52',METAL)
    for j in range(6):p.box(-.291,.302+j*.048,0,.024,.02,.572,'565957',METAL)
    p.finish()

def wires():
    p=Part("ReturningSwallows")
    pts=[(-4.297,0.,16.865),(-2.643,0.,7.999),(-1.93,0.,.852),(-1.911,0.,-9.845),(-2.172,0.,-16.789),(-18.394,0.,-18.37)]
    for i,pt in enumerate(pts):
        p.start(pt)
        p.rod((0,0,0),(0,7.263,0),.129,'8f8977',ROAD,11,.087)
        p.box(0,6.935,0,1.949,.127,.076,'524c43',METAL)
        for a in [-.857,.875,.25]:
            p.rod((a,6.971,0),(a,7.163,0),.037,'474944',METAL,8)
            for b in [7.11,7.143]:p.rod((a,b,0),(a,b+.024,0),.063,'7c8476',METAL)
        for h in [1.016,1.324]:p.rod((0,h,0),(0,h+.173,0),.146,'dbb242',PAINT,8)
        if i in [1,2,4]:
            p.box(.582,5.312,0,1.281,.054,.068,'697775',METAL)
            p.box(1.07,5.337,0,.649,.087,.321,'b5b5a5',METAL)
            p.box(1.073,5.29,0,.589,.017,.299,'dad8b9',PAPER)
            p.box(.03,5.819,-.214,.927,.079,.689,'2d4861',METAL,(.271,.203,.0))
            p.box(.02,5.619,0,.074,.493,.04,'a7b1aa',METAL)
        # Drop cable to roof, cable loop and street spans.
        p.pipe([(.068+.33*cos(j*tau/26),5.08+.343*sin(j*tau/26),.13) for j in range(26)],.026,'373835',METAL,5,True)
        p.start()
        if i<len(pts)-1:
            for j,x in enumerate([-.857,.875,.25,.062]):
                path=[]
                for n in range(9):
                    t=n/8
                    sag=(.48+.052*j)*sin(pi*t)
                    path.append(V(pt).lerp(V(pts[i+1]),t)+V((x,7.163-sag-(2.32 if j==3 else 0.),0)))
                p.pipe(path,.012 if j<3 else .029,'393c39',METAL,4)
                if j==2 and i==2:
                    for k in [2,3,6]:
                        v=path[k]
                        oval(p,v+V((0,.061,0)),(.089,.069,.057),'252b30',PAPER,0,7,4)
                        p.rod(v,V(v)+V((-.169,.034,.033)),.035,'222929',PAPER,5,.006)
                        oval(p,v+V((.075,.114,0)),(.044,.041,.037),'22292b',PAPER,0,6,3)
    p.finish()

def minibus():
    p=Part("CountyLine").start((-6.27,0,14.513),pi/2)
    p.slab(0,1.552,0,2.431,2.452,6.968,'d0d0b9',METAL,.235,.047)
    p.slab(0,1.893,0,2.45,1.449,6.998,'2c3b42',METAL,.222,.043)
    p.slab(0,.804,0,2.464,.474,7.012,'427981',METAL,.197,.019)
    p.slab(0,2.861,0,2.039,.289,4.914,'b3b19f',METAL,.151,.018)
    for s in [-1,1]:
        x=s*1.241
        for j in range(5):
            p.box(x,1.956,2.55-j*1.247,.032,.986,1.106,'3a5056',METAL)
            p.box(x+.021*s,2.214,2.55-j*1.247,.028,.039,1.106,'253940',METAL)
        p.box(x,.683,0,.026,.069,6.483,'ceae4e',METAL)
        for z in [-2.08,2.11]:
            p.rod((s*1.119,.481,z),(s*1.273,.481,z),.474,'242a2c',PAINT,17)
            p.rod((s*1.263,.481,z),(s*1.306,.481,z),.279,'909284',METAL,15)
            p.rod((s*1.295,.481,z),(s*1.318,.481,z),.133,'535856',METAL,12)
        p.box(s*.889,.768,3.513,.419,.175,.047,'d1cdaf',PAPER)
        p.pipe([(s*1.197,2.269,3.19),(s*1.459,2.344,3.549),(s*1.452,2.134,3.551)],.032,'37454a',METAL)
        p.box(s*1.452,2.032,3.551,.183,.389,.151,'324644',METAL)
    p.box(0,2.339,3.531,1.883,.316,.038,'20302d',METAL)
    # Two panes of bottle-green glass, aluminium seals, slanted wipers.
    for s in [-1,1]:
        p.slab(s*.521,1.686,3.499,1.042,.935,.053,'172a30',METAL,.066,.008)
        p.slab(s*.521,1.691,3.531,.988,.887,.023,'46595b',METAL,.059,.005)
        p.box(s*.521,2.017,3.546,.976,.046,.007,'354849',METAL)
        p.box(s*.521,1.266,3.558,.986,.062,.033,'21343b',METAL)
        # The reflection is interrupted by the centre rail and by the wipers.
        for j in range(4):
            p.box(s*.506,1.699+j*.065,3.546,.941,.047,.006,'4a5e60',METAL,(0,0,-.083))
        p.box(s*1.067,1.724,3.445,.065,1.131,.117,'a6ac9d',METAL)
        for x in [s*.537]:
            p.rod((x-.184,1.293,3.579),(x+.104,1.462,3.594),.013,'272e33',METAL)
            p.rod((x-.34,1.406,3.594),(x+.433,1.501,3.594),.017,'242f32',METAL)
            p.rod((x-.184,1.293,3.577),(x-.184,1.293,3.613),.032,'8d887d',METAL)
        # Head and corner lamps in dark rubber buckets.
        p.slab(s*.887,.782,3.507,.551,.342,.061,'374440',METAL,.069,.008)
        p.slab(s*.824,.793,3.554,.348,.194,.041,'ddd2a0',PAPER,.061,.008)
        for j in range(6):
            p.box(s*(.686+j*.055),.793,3.577,.016,.14,.007,'cbbd92',METAL)
        p.slab(s*1.091,.797,3.532,.117,.196,.081,'b9672e',PAPER,.033,.01)
        p.slab(s*.852,.448,3.462,.676,.148,.169,'586169',METAL,.031,.007)
        for i in [-1,1]:p.rod((s*.831+i*.159,.447,3.545),(s*.831+i*.159,.447,3.564),.017,'9a9b90',METAL)
        p.slab(s*1.477,2.026,3.629,.146,.303,.01,'6b7f7f',METAL,.018,.002)
        # Pair of folding door leaves behind the front wheel.
        for i in [-1,1]:
            z=1.137+i*.231
            p.box(s*1.259,1.502,z,.028,2.104,.454,'395458',METAL)
            p.box(s*1.272,1.817,z,.034,1.263,.372,'28373a',METAL)
            p.box(s*1.279,1.831,z,.035,1.191,.317,'58696a',METAL)
            p.box(s*1.278,.879,z,.036,.521,.338,'63898a',METAL)
            p.box(s*1.281,1.595,z,.041,.044,.344,'243739',METAL)
            p.box(s*1.283,.729,z,.041,.029,.335,'c0a05b',METAL)
        for j in range(5):
            z=2.556-j*1.246
            p.box(s*1.272,2.551,z,.016,.038,1.146,'7a8d85',METAL)
            p.box(s*1.272,1.417,z,.018,.042,1.148,'384448',METAL)
            p.box(s*1.279,1.972,z-.408,.009,1.046,.05,'283d43',METAL)
        for z in [-2.08,2.11]:
            for k in range(6):
                a=tau*k/6
                yy=.482+.188*sin(a)
                zz=z+.188*cos(a)
                p.rod((s*1.287,yy,zz),(s*1.313,yy,zz),.029,'333334',METAL,6)
        p.rod((s*1.047,2.819,2.311),(s*.981,2.936,2.302),.022,'4b534e',METAL,8)
        for z in [-2.572,-1.419,.0,1.419,2.572]:
            p.rod((s*.996,2.811,z),(s*.996,3.192,z),.019,'5a625d',METAL)
        p.rod((s*.996,3.193,2.589),(s*.996,3.193,-2.589),.021,'595e5d',METAL)
    for k in range(4):
        p.slab(0,.841-.061*k,3.528,1.074,.051,.031,'294044',METAL,.013,.004)
        p.box(0,.86-.061*k,3.552,.941,.01,.014,'798686',METAL)
    p.box(0,1.019,3.529,2.218,.041,.046,'ac944b',METAL)
    p.slab(0,.494,3.537,.592,.209,.036,'293639',METAL,.024,.003)
    p.box(.019,.486,3.567,.53,.163,.022,'cda651',METAL)
    p.box(0,2.347,3.56,1.919,.346,.066,'2c342f',METAL)
    p.slab(.111,3.137,-.348,1.356,.502,1.742,'736f5a',FABRIC,.213,.057)
    for z in [-.916,.227]:
        p.pipe([(-.992,2.881,z),(-.661,3.32,z),(-.153,3.401,z),(.691,3.363,z),(.982,3.141,z)],.017,'a58c5d',FABRIC)
    p.finish()

def main():
    clear()
    studies()
    topography()
    houses()
    bridge();lanes();wires();minibus()
    output('NorthLane06',(1.32,1.74,12.614),(-.63,1.755,1.394))

if __name__=='__main__':main()
