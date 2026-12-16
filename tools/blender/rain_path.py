"""June 28, 2002. The dry landing, the instrument made of three pans
and the last 27 metres before the east gate, in Godot coordinates.
The umbrella's grip is the pivot. Only one of the ribs was re-sewn.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from lanes import road_bike,locust
from north_window import brass_ring,lathe,wire,plant,thermos,cup,flower
from seeds import oval,blade
rng=Random(20020628)
u=rng.uniform
pick=rng.choice
cream='ddd3b6'
stucco='b4b4a2'
bottle='315856'
slate='35464a'
ash='384044'
shade='252f31'
mint='65837b'
board='725740'
rim='284059'
ink='273741'
verm='97473d'
brick='703e36'
iron='4d5450'
silver='90918c'
brass='a17d4a'
black='242c2b'
lit='f7dda2'
wet='435462'

def cloth(p,tint,width=1.,fancy=True):
    # Radii are sewn around an octagonal pattern. The panel edges
    # gather toward each seam, and bow down in between the ribs.
    ribs=8
    def pt(i,t,u):
        a=(i+.5+u)*tau/ribs
        r=width*t*(.849-.058*sin(pi*u))
        return V((r*cos(a),1.119-.268*t**1.77-.027*t*sin(pi*u),r*sin(a)))
    n=7 if fancy else 3
    m=5 if fancy else 2
    for i in range(ribs):
        vs=[];fs=[]
        for j in range(m+1):
            for k in range(n+1):
                vs.append(pt(i,.015+.985*j/m,k/n))
                if j and k:
                    a=j*(n+1)+k
                    fs.append((a-1,a,a-n-1,a-n-2))
        p.add(vs,fs,tint[i%len(tint)],FABRIC,True)
        edge=[pt(i,1.,k/n) for k in range(n+1)]
        p.pipe(edge,.0042,'d4bfa0' if fancy else ink,FABRIC,5)
        if not fancy:continue
        tip=edge[0]
        p.pipe([pt(i,.03+j*.097,0)-V((0,.008,0)) for j in range(11)],.0053,iron,METAL,6)
        p.pipe([pt(i,.938,k/n) for k in range(n+1)],.0026,'d2c0a4',FABRIC,5)
        p.rod((0,.888,0),pt(i,.53,0)-V((0,.009,0)),.0042,'91816a',METAL,6)
        p.rod(tip,tip+V((tip.x*.043,-.025,tip.z*.043)),.0074,brass)
        if i==5:
            for j in range(11):
                r=.71+j*.016
                p.rod(pt(i,r,.038)-V((0,.007,0)),pt(i-1,r+.009,.954)-V((0,.008,0)),.0021,'d18a57',FABRIC,5)
            # A sewn-in name strip under the umbrella.
            tab=[pt(i,.81,.23),pt(i,.81,.68),pt(i,.93,.65),pt(i,.93,.24)]
            p.add([v-V((0,.009,0)) for v in tab],[(0,1,2,3)],'b4a988',FABRIC)
        if i in (4,6):
            for k in range(1,4):
                c=pt(i,.73+k*.023,.46+.13*k)
                c.y-=.012
                oval(p,c,(.007,.005,.006),'b7b6a8',PAPER,n=6,h=3)
    p.rod((0,1.101,0),(0,1.205,0),.019,black,PAINT,10,.011)
    p.rod((0,.022,0),(0,1.118,0),.012,iron)
    if fancy:
        lathe(p,0,0,0,[(.84,.014),(.86,.022),(.886,.019),(.89,.026),(.894,.026),(.898,.012)],silver,METAL)
        lathe(p,0,0,0,[(.24,.012),(.26,.018),(.268,.019),(.27,.012)],silver)
        p.pipe([(0,.106,0),(0,-.08,0)]+[(-.07+.07*cos(i*pi/12),-.081-.07*sin(i*pi/12),0) for i in range(1,13)],.024,board,WOOD,9)
        for y in [.097,.078,.069]:brass_ring(p,(0,y,0),.024,.003,'977854',METAL,14)
        p.rod((0,.542,0),(0,.637,0),.016,'837e6c',METAL)

def umbrellas():
    p=Part('SharedRoof')
    cloth(p,['633940','78433d','914e42','87514b'])
    p.finish((0,1.109,-.334))
    p=Part('AbsentRoof')
    cloth(p,['273442','2e3e4d'],.791,False)
    p.box(0,.536,.04,.064,1.072,.058,ink)
    p.box(0,.627,.08,.426,.149,.014,'e5d2a5',PAPER)
    p.box(0,.606,.091,.366,.004,.009,'8b312b',PAPER)
    for s in [-1,1]:p.box(s*.14,.025,.0,.356,.047,.071,iron)
    p.finish((-3,0,-19))
    p=Part('PocketBrolly')
    p.rod((0,.028,0),(0,1.035,0),.012,iron)
    for k in range(8):
        a=tau*k/8.
        v=V((cos(a),0,sin(a)))
        p.rod(v*.006+V((0,.108,0)),v*.066+V((0,.858,0)),.015,'763c35' if k%2 else verm,FABRIC,7,.033)
        p.rod(v*.066+V((0,.854,0)),v*.07+V((0,.889,0)),.007,brass)
    p.pipe([(0,.863,0),(0,1.035,0)]+[(-.071+.071*cos(i*pi/12),1.035+.073*sin(i*pi/12),0) for i in range(1,13)]+[(-.142,.996,0)],.021,'926035',WOOD,10)
    p.rod((0,.435,0),(0,.49,0),.071,brick,FABRIC)
    p.rod((0,.865,0),(0,.889,0),.022,brass)
    p.box(.005,.455,.075,.018,.024,.009,'e7e0bd',PAPER)
    p.box(.0,.802,.078,.094,.057,.011,'ccbc9b',FABRIC,(0,.0,.17))
    p.finish((.58,.012,1.091))

def glass(p,x,y,z,w,h,ray=False,tone=None):
    col=tone if tone else ('af945f' if ray else pick(['394948','404e51','364349']))
    p.box(x,y,z,w,h,.055,col,LAMP if ray else PAINT)
    for f in [-1,1]:
        p.box(x+w*.49*f,y,z+.045,.052,h+.094,.073,iron,METAL)
        p.box(x,y+h*.505*f,z+.041,w,.068,.07,mint,WOOD)
    p.box(x,y+h*.257,z+.044,w,.044,.077,slate,METAL)
    p.box(x,y,z+.048,.052,h,.074,iron,METAL)
    if ray:
        p.box(x+.11,y+.16,z+.034,.643,.026,.018,'fff2cf',LAMP)
        p.box(x-.22,y-.13,z+.035,.312,h*.728,.026,'766542',FABRIC)
    p.box(x,y-h*.5-.041,z+.068,w+.158,.11,.281,'aca691',WALL)

def bench(p,x,z,w):
    for k in range(5):
        p.slab(x,.456,z-.165+k*.081,w-.033*k,.042,.074,pick(['724934','78523b','906647']),WOOD,.009,.003)
    for s in [-1,1]:
        p.box(x+s*w*.396,.406,z,.074,.061,.424,bottle,METAL)
        for t in [-1,1]:
            p.rod((x+s*w*.393,.001,z+.204*t),(x+s*w*.39,.424,z+.124*t),.027,iron)
            p.rod((x+s*w*.41,.024,z+.201*t),(x+s*w*.4,.076,z+.195*t),.035,black)

def landing():
    p=Part('CoveredSteps')
    p.box(.0,-.11,3.27,10.102,.211,6.614,'828681',ROAD)
    p.box(.0,1.86,6.526,11.412,3.79,.286,stucco,WALL)
    for i in [-1,1]:
        p.box(i*5.,1.915,3.323,.345,3.935,6.811,stucco,WALL)
        p.box(i*4.813,.674,3.318,.041,1.411,6.794,mint,WALL)
        for j in range(3):
            x=i*(.824+1.445*j)
            glass(p,x,1.674,6.332,1.3,1.39,j==2)
        for j in [3.363,5.257]:
            p.box(i*2.514,3.08,j,1.864,.122,.366,iron)
            p.rod((i*1.729,2.993,j),(i*3.299,2.993,j),.038,'e0e1bf',LAMP,8)
        p.box(i*3.659,.655,2.985,2.204,1.319,1.364,mint,WALL)
        p.box(i*3.676,1.329,2.971,2.304,.081,1.461,'a1a491',WOOD)
        p.box(i*3.78,1.97,3.21,2.349,1.178,.127,'6a7d70',PAINT)
        for k in range(5):
            p.box(i*(3.051+.39*k),1.845,3.141,.018,1.233,.026,iron)
        p.box(i*3.753,1.806,3.11,1.613,.537,.046,'937851',PAPER)
        p.box(i*4.681,.507,.63,.516,1.027,1.36,slate,WOOD)
        p.box(i*3.632,.729,.64,1.417,1.443,.216,'537265',WOOD)
        glass(p,i*3.631,2.119,.669,1.279,1.224)
        p.box(i*2.688,1.619,.448,.572,3.226,.615,'92947f',WALL)
        p.box(i*2.688,.775,.448,.59,1.534,.639,bottle,WALL)
        p.box(i*2.688,1.549,.448,.6,.07,.644,cream,PAINT)
        for j in range(5):
            p.box(i*2.674,.167+j*.211,.107,.579,.008,.026,'294339',METAL)
        p.box(i*2.11,1.51,-.431,.103,3.108,1.958,bottle,WOOD)
        p.box(i*2.061,2.081,-.493,.044,1.478,1.734,'526363',PAINT)
        for z in [-1.234,-.415,.22]:
            p.box(i*1.998,2.085,z,.074,1.489,.051,iron)
        p.rod((i*1.955,1.029,-.879),(i*1.956,1.337,-.879),.021,'b9ad82')
    p.box(0,3.32,2.65,11.181,.288,8.282,'81857a',WALL)
    p.box(0,3.06,.258,10.527,.403,.453,'878d7e',WALL)
    for j in range(15):
        p.box(u(-3.8,3.8),.003,u(.4,1.8),u(.058,.134),.005,u(.123,.217),'57615d',WALL,u(-.286,.736))
    bench(p,1.49,1.187,1.54)
    for j in range(4):
        p.box(1.61,.486+j*.049,1.167,.254,.044,.324,pick([cream,verm,slate,bottle]),PAPER,u(-.4,.4))
    p.box(-1.247,.976,.883,.835,.075,.519,board,WOOD)
    p.box(-1.247,.496,.938,.71,.946,.362,bottle,WOOD)
    p.box(-1.247,1.03,.888,.46,.044,.352,cream,PAPER,.085)
    for j in range(9):p.box(-1.25,1.053,.773+.031*j,.421,.002,.004,'8f9c86',PAPER,.085)
    p.rod((-1.19,1.066,.786),(-1.1,1.066,.957),.008,'354e6a',PAINT)
    plant(p,-2.823,1.384,2.889)
    cup(p,2.959,1.385,2.684,cream)
    thermos(p,3.949,1.379,2.613,'805240')
    p.finish()

def playground():
    p=Part('RainPaving')
    p.box(0,-.084,-14.556,9.615,.164,29.136,'6f7776',ROAD)
    p.finish()
    p=Part('Runoff')
    p.box(0,-.25,-12.,100,.326,90,'3d504d',ROAD)
    for i in [-1,1]:
        for j in range(19):
            z=-.811-1.53*j
            p.box(i*3.842,.015,z,.223,.151,1.489,'75796e',ROAD)
            p.box(i*5.392,.004,z,2.799,.164,1.518,pick(['43574c','3c533b','485b48']),FOLIAGE)
        for z in (-5,-15.6,-24.5):
            for n in range(16):
                p.box(i*3.542,.006,z+.061*n,.299,.014,.026,iron,METAL)
            for k in [-1,1]:
                p.box(i*3.538+k*.158,.006,z+.457,.026,.014,1.012,iron,METAL)
        for j in range(132):
            x=4.39+u(-.382,.442)
            z=-u(.31,28.61)
            if i==1 and -15.6<z<-7.:continue
            for n in range(3):
                p.rod((i*x,.085,z),(i*x+u(-.23,.22),u(.145,.507),z+u(-.23,.23)),.024,pick(['355136','4a6043','254b38']),FOLIAGE,4,.003)
        for j in range(124):
            x=u(.04,3.3)*i
            z=-u(1.6,27.7)
            r=u(-1.5,1.5)
            p.box(x,.007,z,u(.025,.084),.003,u(.042,.172),pick(['605e34','464f24','39432d','656848']),FOLIAGE,r)
        for j,z in enumerate([-3.65,-9.1,-15.79,-21.28,-26.49]):
            if i==1 and j in (1,2):continue
            locust(p,(i*4.978,0,z),17*j+i+8)
    p.finish()

def buildings():
    p=Part("CountyNight")
    # Classroom block. The recessed walkway is crossed by thick pale columns.
    p.start((-12,0,-10.2),pi/2)
    p.box(0,6.245,-1.863,39.41,12.65,3.664,'9ba294',WALL)
    for floor in range(4):
        y=.132+floor*3.075
        p.box(0,y,1.193,40.21,.32,3.159,'959e91',WALL)
        p.box(0,y+.5,-.01,40.,.968,.068,mint,WALL)
        for j in range(-10,11):
            x=j*1.874
            glass(p,x,y+1.63,.047,1.542,1.554,(floor*13+j*2)%7 in [1,3,4])
            if j%2==0:p.box(x-.853,y+1.5,2.098,.326,3.1,.322,'a3a790',WALL)
            if floor:
                p.box(x,y+.704,2.188,1.872,.788,.141,'456367',WALL)
                p.box(x,y+1.103,2.195,1.889,.073,.342,'b4b6a0',WALL)
            if j%4==1:p.box(x,y+2.77,.687,1.13,.096,.098,'b5ad85',LAMP)
    p.box(0,12.5,1.04,40.321,.544,4.1,'666e62',WALL)
    for j in range(3):
        p.start((19.+u(-4,4),0,-1.4-j*14.),-pi/2)
        p.box(0,4.714,-1.683,13.803,9.463,3.46,'786d5a',WALL)
        p.box(0,9.554,-1.676,14.406,.228,4.04,'5c5448',WALL)
        for k in range(3):
            for h in range(5):
                x=-5.3+2.636*h
                glass(p,x,1.64+k*3.068,.116,1.743,1.508,h==k or j==h)
                p.box(x-.886,k*3.068+1.682,.263,.088,1.831,.146,'70463a',WALL)
    p.start()
    for i in range(12):
        p.box(-6.3+i*1.045,1.22,6.024,.095,2.441,.106,slate,METAL)
    p.finish()
    # Bicycle hut, opposite the tapped buckets.
    p=Part('RainCycles')
    for j in range(8):
        road_bike(p,(-6.093,.041,-5.521-1.194*j),u(-.19,.49))
    p.start()
    for j in range(7):
        road_bike(p,(5.724,.045,-18.635-j*.894),u(2.72,3.35))
    p.start()
    for x,z in [(-6.041,-9.428),(6.21,-21.821)]:
        p.box(x,2.417,z,3.65,.089,10.191,'46574f',METAL,(0.,.0,.063))
        for j in range(39):p.box(x,2.447,z-5.+j*.262,3.741,.065,.065,'656a5b',METAL,(.0,.0,.063))
        for j in range(5):
            for s in (-1,1):
                p.rod((x+s*1.579,.081,z-4.925+2.463*j),(x+s*1.559,2.422+.082*s,z-4.925+2.463*j),.039,'4d665f')
    p.finish()

def phone_house():
    p=Part('HouseOfThree')
    # Local x looks down the path. The three instruments are in world space.
    p.start((4.17,0,-11.573),-pi/2)
    p.box(0,1.633,-1.68,6.358,3.296,3.37,'ac9877',WALL)
    p.box(0,.554,.005,6.36,1.109,.026,'6b7660',WALL)
    p.box(0,3.27,-1.58,6.696,.247,4.023,'6a5644',WALL)
    for i in [-1,1]:
        p.box(i*3.077,1.62,-.107,.231,3.283,3.694,'825343',WALL)
        glass(p,i*1.805,1.872,.038,1.889,1.5,i==1)
        for j in range(12):
            p.box(i*1.8+.148*(j-5.5),1.836,.136,.017,1.497,.043,iron,METAL)
    p.box(.0,1.34,.03,1.223,2.621,.071,'494a38',WOOD)
    p.box(.0,1.166,.078,1.079,2.315,.035,'39524a',WOOD)
    for y in [.578,1.661]:
        p.box(0,y,.141,.894,.89,.016,'55553c' if y>.66 else bottle,WOOD)
    p.rod((.368,.906,.143),(.368,1.211,.14),.027,'977a4f')
    p.box(0,2.546,.157,1.279,.353,.086,cream,WOOD)
    p.box(0,2.874,1.414,6.763,.102,3.017,'35524f',FABRIC,(.137,0,0))
    for j in range(27):
        p.box(-3.253+j*.25,2.601,2.859,.247,.236,.077,'416764' if j%2 else '777b61',FABRIC)
    for x in [-3.234,3.234]:
        p.rod((x,0,2.678),(x,2.718,2.678),.049,iron)
        p.rod((x,1.749,2.678),(x,2.795,1.88),.032,iron)
    p.box(0,2.759,1.4,1.615,.076,.194,iron)
    p.box(0,2.711,1.4,1.512,.045,.112,'fff6d7',LAMP)
    p.box(0,.06,1.39,6.843,.134,2.92,'8a887b',ROAD)
    for j in range(5):p.box(-2.6+1.229*j,.126,1.35,.009,.005,2.57,'726e60',ROAD)
    bench(p,1.862,.623,1.893)
    plant(p,2.681,.479,.64,.133)
    thermos(p,1.529,.486,.643,'814030')
    for j in range(9):
        x=-2.03+u(-.361,.326)
        z=.739+u(-.147,.317)
        p.rod((x,.139,z),(x+u(-.154,.161),1.293+u(-.127,.104),z+.064),.016,board)
        p.rod((x,.119,z),(x,.443,z),.094,'77653a',FABRIC,10,.042)
    p.start()
    # A pipe with worn red cotton indicators for each drip.
    p.pipe([(3.867,2.57,-9.239),(2.48,2.412,-9.239),(2.48,2.412,-13.993),(2.47,2.165,-13.993)],.043,'505f57',METAL,10)
    for i in range(3):
        z=-12.504+i*.94
        p.rod((2.48,2.392,z),(2.48,2.213-i*.091,z),.036,'796040')
        p.rod((2.48,2.201-i*.091,z),(2.48,2.254-i*.091,z),.045,'93724a')
        p.pipe([(2.48,2.303,z),(2.493,2.053,z+.054),(2.434,2.01,z-.002)],.011,verm,FABRIC)
    p.finish()
    for i in range(3):
        z=-12.504+i*.94
        p=Part('Pan'+str(i))
        r=[.25,.351,.226][i]
        h=[.29,.145,.412][i]
        base=['963d36','d1c8a2','3b686e'][i]
        lining=['caad85','e1d9c2','8da299'][i]
        lathe(p,0,0,0,[(.001,r*.73),(.013,r*.834),(.062,r*.869),(h-.026,r*.987),(h-.018,r)],base,PAINT,36)
        lathe(p,0,0,0,[(h-.018,r),(h-.009,r*1.035),(h,r),(h-.003,r*.971),(.039,r*.839)],lining,PAINT,36)
        brass_ring(p,(0,h,0),r,.009,rim,METAL,36)
        brass_ring(p,(0,h*.58,0),r*.929,.006,lining,PAINT,32)
        p.rod((0,.032,0),(0,h-.042,0),r*.858,'465f63',PAINT,36,r*.958)
        if i!=1:
            a=1 if i else -1
            p.pipe([(r*sin(j*pi/18)*a,h-.035+.147*sin(j*pi/18),cos(j*pi/18)*r) for j in range(19)],.007,iron)
            p.rod((r*a,h+.105,-.078),(r*a,h+.105,.078),.018,board,WOOD)
            for z1 in [-.99,.99]:oval(p,(0,h-.032,z1*r),(.03,.026,.014),iron,PAINT)
        if i==1:
            for s in [-1,1]:
                for j in range(4):
                    a=s*1.53+j*.113
                    oval(p,(sin(a)*(r-.007),.086,cos(a)*(r-.006)),(.008,.018,.02),'a54e42',PAINT,n=7,h=3)
        p.finish((2.48,.134,z))

def county_gate():
    p=Part("OpenEast")
    for s in [-1,1]:
        p.box(s*8.28,1.332,-29.59,12.585,2.665,.36,'884f41',WALL)
        for j in range(11):
            p.box(s*8.24,.087+j*.224,-29.388,12.633,.012,.023,'584741',WALL)
        p.box(s*8.184,2.691,-29.61,12.673,.109,.616,'918675',WALL)
        p.box(s*2.696,1.825,-29.224,1.16,3.651,1.06,'a4987c',WALL)
        p.box(s*2.697,3.658,-29.241,1.33,.246,1.396,slate,WALL)
        p.box(s*2.698,3.844,-29.209,1.112,.176,1.146,iron,WALL)
        p.box(s*2.697,2.082,-28.666,.58,2.573,.065,'d5bc8d',WOOD)
        oval(p,(s*2.702,4.244,-29.209),(.302,.341,.294),lit,LAMP,n=15,h=7)
        p.start((s*2.12,0,-29.63),s*2.44)
        for j in range(17):
            x=s*.124*j
            tip=1.9+.35*sin(j*.17)
            p.rod((x,.113,0),(x,tip,0),.019,'3e4b47')
            p.rod((x,tip,0),(x,tip+.131,0),.039,'3b4738',METAL,7,.001)
        for y in [.14,.427,1.929]:p.box(.981*s,y,0,2.04,.047,.056,bottle,METAL)
        p.start()
        # Lamps cast elongated warm pools onto the wet ground.
        for j,z in enumerate([-4.203,-16.421,-25.35]):
            if s==1 and j==0:continue
            x=3.431*s
            p.rod((x,.02,z),(x,4.17,z),.079,iron,METAL,10,.048)
            p.rod((x,.01,z),(x,.642,z),.133,ink)
            p.pipe([(x,4.1,z),(x,4.442,z),(x-.21*s,4.605,z),(x-.747*s,4.61,z)],.041,iron)
            oval(p,(x-.829*s,4.61,z),(.378,.136,.188),slate,PAINT,n=11,h=5)
            oval(p,(x-.83*s,4.534,z),(.31,.097,.16),'f4e1b7',LAMP,n=10,h=5)
            p.box(x,.874,z,.163,.127,.165,'a5976a')
    # A paper-covered board stands at the end of the yard.
    for x in [-2.68,.0,2.71]:
        p.rod((x,.061,-27.926),(x,3.61,-27.926),.046,iron)
    p.box(0,3.436,-27.926,5.914,.72,.104,'853d34',FABRIC)
    for q in [-2.89,2.89]:p.box(q,3.433,-27.86,.049,.758,.05,cream,WOOD)
    for z in [-3.8,-15.2,-27.2,-40.]:
        for s in [-1,1]:
            x=5.91*s
            p.rod((x,.1,z),(x,6.219,z),.123,'5a5946',WALL,9,.074)
            p.box(x,5.707,z,1.201,.074,.071,iron)
            if z<-4.:
                for i in [-.36,.17]:wire(p,(x+i,5.641,z),(x+i,5.641,z+11.713),.714+i*.252)
        wire(p,(-5.91,5.573,z),(5.91,5.984,z+.385),.514)
    # Last stop across the road. A row of unlit homes and a TV glow.
    p.box(.0,-.11,-34.52,84,.179,9.196,'4d5155',ROAD)
    for j in range(7):
        x=(j-3)*5.428
        p.box(x,3.45,-42.315,5.372,6.923,3.2,pick(['736553','716e61','515f59','5a5451']),WALL)
        for i in range(2):
            glass(p,x-1.316+i*2.531,4.59,-40.619,1.83,2.016,(i+j)%5==0)
            glass(p,x-1.316+i*2.531,1.89,-40.619,1.92,1.866,i==j)
    bench(p,.447,-38.,3.58)
    p.box(.0,2.931,-38.,5.927,.133,2.328,bottle,METAL)
    for x in [-2.624,2.624]:
        p.rod((x,.0,-38.285),(x,2.864,-38.285),.054,bottle)
    p.box(2.248,2.041,-37.487,.585,1.274,.075,cream,PAINT)
    p.finish()

clear()
landing()
umbrellas()
playground()
buildings()
phone_house()
county_gate()
output("RainPath07",(.045,1.743,.014),(.41,1.335,-17.))
