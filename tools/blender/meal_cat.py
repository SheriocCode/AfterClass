"""The unscheduled contributor to the school magazine. All points Y up,
the cat looks along +Z. Head, lids, paw, ear tips and tail have independent
local origins. A baked vertex palette follows the volumes, not the UVs.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from math import exp

S=Random(20001013)
u=S.uniform
ivory='e8dcc0'
cream='d7c4a0'
shade='bc9776'
chin='f4e9cf'
honey='d09656'
gold='b2733e'
ochre='9c5b33'
umber='74432e'
ebony='392e2a'
tip='5f3930'
brown='583830'
nose='b67564'
rose='ca8d81'
olive='9b9d69'
leaf='b9ba86'
black='1f2523'
whisk='e7dfc1'
K=FABRIC

def rings(p,path,paint,n=32,sub=3):
    """A smooth profile from bottom to top, with an uneven forehead blaze."""
    def mix(q,i):
        z=min(i,len(path)-2)
        t=q-z
        r=[]
        for a,b,c,d in zip(path[max(0,z-1)],path[z],path[z+1],path[min(len(path)-1,z+2)]):
            r.append(b+.5*t*(c-a+t*(2.*a-5.*b+4.*c-d+t*(3.*(b-c)+d-a))))
        return r
    pts=[];faces=[]
    size=(len(path)-1)*sub+1
    for j in range(size):
        cx,y,cz,w,d=mix(j/sub,j//sub)
        for i in range(n):
            a=tau*(i+0.09*sin(j*1.26))/n
            pts.append(V((cx+max(w,.0001)*sin(a),y,cz+max(d,.0001)*cos(a))))
            if j:
                h=j*n+i
                k=j*n+(i+1)%n
                faces.append((h-n,k-n,k,h))
    faces += [tuple(reversed(range(n))),tuple(range(len(pts)-n,len(pts)))]
    p.add(pts,faces,ivory,K,True)
    k=len(p.shades)-len(faces)
    for i,f in enumerate(faces):
        point=sum((pts[v] for v in f),V())/len(f)
        p.shades[k+i]=linear(paint(*point))

def sweep(p,path,radii,colors,n=12,b=1.,tag=K):
    pts=[];fs=[]
    guide=V((0,1,0))
    for j,v in enumerate(path):
        d=(V(path[min(j+1,len(path)-1)])-V(path[max(j-1,0)])).normalized()
        if abs(guide.dot(d))>.96:guide=V((1,0,0))
        r=d.cross(guide).normalized()
        guide=r.cross(d).normalized()
        for i in range(n):
            a=tau*i/n
            pts.append(V(v)+radii[j]*(r*cos(a)+guide*b*sin(a)))
            if j:
                h=j*n+i;q=j*n+(i+1)%n
                fs.append((h-n,h,q,q-n))
    fs+=[tuple(range(n)),tuple(reversed(range(len(pts)-n,len(pts))))]
    p.add(pts,fs,colors[0],tag,True)
    for t in range(len(path)-1):
        for z in range(n):
            p.shades[-len(fs)+t*n+z]=linear(colors[min(t,len(colors)-1)])

def face_color(x,y,z):
    q=abs(x)
    if z>0:
        if y<-.018-.016*sin(41*x+.49) or q<.008-.164*y+.012*exp(-((y+.032)/.023)**2)+.0024*sin(y*98):
            return ivory if y>-.061 else cream
        if abs(y+.011-(q-.057)*.47)<.004 and q>.062:return umber
        if (q>.059 and z>.008 and abs(y+.029-(q-.053)*.59)<.0028):return gold
        for a in [.012,.028,.051]:
            if y>.024+a*.18 and abs(q-(a+(.047-y)*.211))<.004+(.4*y-.012)*.19:return ochre
        if .012<y<.026 and q<.06:return honey
    if y<-.057:return cream
    if z<-.014 and cos(x*119.-y*24.)>.43:return ochre
    return gold if x<-.004 else honey

HEAD=(-.042,.218,.097)
def face():
    p=Part('Tabby')
    rings(p,[(0,-.078,.026,.014,.021),(0,-.068,.027,.047,.039),
             (0,-.05,.015,.076,.062),(0,-.026,.005,.094,.076),
             (0,-.005,0,.091,.074),(0,.017,-.007,.084,.079),
             (0,.04,-.009,.074,.073),(0,.057,-.012,.056,.055),
             (0,.065,-.014,.029,.034),(0,.069,-.014,.006,.008)],face_color,56,3)
    for s in [-1,1]:
        # Broad cheek pads, whisker follicles and a white chin.
        oval(p,(s*.024,-.032,.076),(.031,.023,.021),chin,K,(0,-.09*s,-.15*s),18,9)
        for k in range(6):
            x=.023+.008*(k%3)
            y=-.027-.007*(k//3)-.003*(k%2)
            oval(p,(x*s,y,.097-.0025*(k%3)),(.0014,.0014,.001),shade,K,n=7,h=4)
        for i in range(4):
            pts=[]
            for k in range(7):
                t=k/6.
                pts.append((s*(.031+t*(.106+i*.007)), -.025-.004*i+(.041-.015*i)*t-.022*t*t, .091+.011*t-.026*t*t-.002*i))
            sweep(p,pts,[.00082,.00079,.00076,.00066,.00056,.00043,.00019],[whisk],5)
        for i in range(2):
            p.rod((s*(.048+i*.012),.018,.049),(s*(.085+i*.02),.063,.052),.00086,cream,K,5,.0002)
        p.pipe([(0,-.035,.097),(s*.004,-.043,.097),(s*.014,-.047,.093),
                (s*.022,-.047,.091),(s*.032,-.044,.089)],.00121,tip,K,7)
        # Almond corners stay in place when the eyelid rolls down.
        p.pipe([(s*.019,.001,.077),(s*.04,.0004,.069),(s*.061,.006,.055)],.00194,ebony,K,6)
    oval(p,(0,-.05,.079),(.024,.013,.015),ivory,K,n=16,h=8)
    rings(p,[(0,-.031,.097,.002,.003),(0,-.023,.098,.009,.005),
             (0,-.016,.096,.014,.004),(0,-.0145,.095,.006,.003)],lambda x,y,z:nose if y>-.022 else tip,19)
    p.pipe([(0,-.027,.099),(0,-.035,.097),(0,-.041,.095)],.00145,ebony,K)
    for s in (-1,1):
        p.rod((s*.005,-.02,.102),(s*.011,-.018,.099),.00173,brown,K)
        # A broken edge at the top of the right ear is recognizable in 2006.
        a=s*.048
        for k in range(7):
            x=a+s*(.008+k*.0042)
            y=-.04+k*.004
            z=.057-k*.004
            p.rod((x,y,z),(x+s*.021,y-.016,z-.011),.006,ivory if k<4 else honey,K,6,.0004)
    p.finish(HEAD)
    for s in (-1,1):
        ear(s)
        eye(s)

def ear(s):
    p=Part('LeftEar' if s<0 else 'RightEar')
    def point(x,y,z):return V((x*s,y,z))
    outer=[point(-.033,-.011,.021),point(-.024,.014,.018),point(-.009,.031,.015),point(.012,.046,.009),
           point(.032,.058,.002),point(.037,.057,.0),point(.04,.048,-.002),point(.042,.022,.001),
           point(.039,-.005,.008),point(.034,-.024,.014)]
    if s<0:outer[7:7]=[point(.041,.038,-.002),point(.032,.034,.002),point(.041,.031,-.001)]
    mid=point(.013,.012,-.003)
    inner=[v.lerp(mid,.21)+V((0,0,.002)) for v in outer]
    back=point(.008,.0,-.031)
    for i,a in enumerate(outer):
        k=(i+1)%len(outer)
        b=outer[k]
        p.add([a,b,inner[k],inner[i]],[(0,1,2,3)],honey if i<4 else ochre,K)
        p.add([inner[i],inner[k],mid],[(0,1,2)],rose if i not in [4,5,6] else nose,K)
        p.add([b,a,back],[(0,1,2)],gold,K)
    for j in range(7):
        p.rod(point(-.021+j*.008,-.007,.016),point(.002+.005*j,.012+.001*j,.009),.0037,cream,K,5,.00018)
    p.finish((s*.052,.037,-.02))

def eye(s):
    p=Part('LeftLid' if s<0 else 'RightLid')
    p.start((0,0,0),(.0,.487*s,.084*s))
    # Horizontally elongated, deeper above the lid line.
    for depth,w,h,col in [(0.,.0224,.0162,brown),(.0011,.0207,.0137,black),(.0021,.0185,.0124,olive),(.0031,.0146,.0118,leaf)]:
        oval(p,(.0,.0003,depth),(w,h,.0042),col,K,n=16,h=8)
    oval(p,(-s*.001,-.0008,.0066),(.0055,.0119,.0028),black,K,n=14,h=8)
    oval(p,(-.005,.0048,.0095),(.0032,.0023,.0014),'e8e2ba',PAPER,n=9,h=6)
    oval(p,(.002,.0019,.0097),(.0013,.0012,.001),'c8bc92',PAPER,n=7,h=5)
    p.finish((s*.039,.0029,.066))

def coat(x,y,z):
    if z>.082 or y<.041:return cream if y<.033 else ivory
    if z>.041 and x<-.018:return cream
    k=z+.052*sin(y*13.-2.)-.018*sin(x*19)
    if sin(73.*k)>.44 and y>.068:return ochre
    return gold if y>.14 else honey

def body():
    p=Part('Loaf')
    rings(p,[(.056,.012,-.046,.092,.117),(.022,.027,-.042,.148,.174),
             (.017,.066,-.046,.166,.196),(.022,.113,-.039,.16,.168),
             (.028,.158,-.052,.147,.158),(.032,.193,-.054,.124,.134),
             (.035,.213,-.077,.081,.098),(.03,.224,-.092,.033,.047),
             (.027,.23,-.094,.012,.02)],coat,54)
    oval(p,(-.04,.152,.062),(.085,.092,.079),ivory,K,(0,0,-.19),27,13)
    oval(p,(.133,.084,-.09),(.067,.078,.109),gold,K,(.08,-.146,.174),23,10)
    # Half a stripe peeks through at the front of the haunch.
    for i in range(3):
        x=.12+.021*i
        sweep(p,[(x,.15,-.092),(x+.018,.126,-.032),(x+.019,.089,-.011),(x+.011,.068,-.019)],[.002,.009,.006,.001],[ochre],7)
    p.finish()
    p=Part('HindFoot')
    oval(p,(.132,.033,.021),(.058,.03,.088),cream,K,(0,.174,.05),16,8)
    p.finish()
    # Forelegs rotate and foreshorten from the elbows, not the centre of the animal.
    for side in [-1,1]:
        p=Part('Catch' if side<0 else 'Rest')
        sweep(p,[(0,.0,0),(-.001,-.021,.018),(.0,-.05,.041),(.0,-.063,.082),
                 (.0,-.064,.104),(.0,-.069,.132),(.0,-.066,.144)],
              [.026,.036,.034,.03,.026,.024,.023],[honey,gold,ivory,cream,ivory,ivory],13)
        oval(p,(0,-.065,.136),(.035,.026,.036),ivory,K,n=17,h=9)
        for j in range(3):
            x=(j-1)*.0187
            oval(p,(x,-.072,.159+.006*(j%2)),(.0127,.0175,.0156),chin,K,n=11,h=7)
            if j<2:p.rod((x+.0087,-.066,.174),(x+.0087,-.078,.173),.00081,shade,K,5,.00132)
        p.finish((-.09 if side<0 else .019,.091,.047 if side<0 else .031))
    p=Part('Brush')
    sweep(p,[(.084,.087,-.182),(.164,.071,-.176),(.202,.049,-.127),(.227,.034,-.053),
             (.23,.032,.012),(.222,.032,.052),(.202,.032,.104),(.18,.035,.134),
             (.146,.031,.156),(.123,.031,.163)],
          [.037,.036,.034,.033,.031,.03,.031,.031,.028,.027],
          [gold,ochre,honey,ochre,gold,ochre,honey,umber,honey],12)
    p.finish()
    p=Part('BrushEnd')
    sweep(p,[(.017,0,-.005),(.0,0,0),(-.022,.0,.007),(-.052,.004,.012),(-.076,.016,.011),(-.086,.022,.011)],
          [.024,.028,.027,.022,.015,.003],[honey,umber,cream,ivory,ivory],12)
    p.finish((.128,.032,.163))

def crate():
    # Crate with a board laid across it, a repurposed apron and an open
    # corrugated box shielding the radiator side. Top of the wood at Y=0.
    p=Part('SoapBox')
    pine='976846';wood='795038';balsa='b38955';tea='858c80'
    for x in [-.273,.273]:
        for z in [-.163,.163]:
            p.box(x,-.232,z,.051,.46,.052,wood,WOOD)
            p.box(x,-.441,z,.056,.029,.056,ebony,METAL)
    for j in range(4):
        for d in [-1,1]:
            y=-.135-j*.082
            p.box(0,y,.203*d,.651,.074,.015,[wood,pine,balsa,pine][j],WOOD,(.0,.0,u(-.005,.005)))
            p.box(.314*d,y,0,.019,.069,.379,pine,WOOD)
            for x in [-.273,.273]:
                p.rod((x,y,.204*d),(x,y,.215*d),.0043,tip,METAL,8)
    p.box(0,-.055,0,.715,.066,.479,'47605a',WOOD)
    p.box(-.074,-.083,.246,.261,.062,.009,cream,PAPER,(0,0,.027))
    for x in [-.35,.35]:
        p.box(x,-.203,.351,.038,.391,.065,pine,WOOD,(-.213,0,0))
        p.rod((x,-.043,.343),(x,-.043,.369),.0065,brown,METAL)
    for j in range(6):
        p.slab(.006,-.013,-.274+.124*j,.967,.025,.124-[.003,.001,.004][j%3],
               [pine,wood,pine,pine,wood,pine][j],WOOD,.004,.001)
    for k in range(27):
        x=u(-.418,.35)
        z=u(.241,.399)
        p.rod((x,.00011,z),(x+u(.007,.057),.00031,z+u(-.003,.003)),.0009,wood if k%4 else balsa,WOOD,4)
    for i in [-1,1]:
        p.box(i*.359,.065,-.058,.009,.149,.422,'b78d5c',PAPER)
        p.box(i*.359,.143,-.061,.011,.005,.416,'e0bf8a',PAPER)
        p.box(i*.351,.053,-.117,.012,.107,.294,'9c733b',PAPER)
    p.box(.0,.151,-.27,.725,.321,.017,'ac8256',PAPER)
    p.box(.03,.235,-.259,.147,.147,.006,'8b6341',PAPER)
    p.box(.014,.215,-.255,.205,.117,.006,'bfa169',PAPER,(0,0,.04))
    p.box(.061,.238,-.248,.045,.119,.007,'a68251',PAPER,(.02,0,.116))
    for a in (-.321,.321):p.box(a,.205,-.26,.06,.222,.018,'c19b67',PAPER)
    p.slab(0,.004,-.032,.683,.019,.409,tea,FABRIC,.018)
    for x in [-.326,-.308,.292,.31]:
        p.box(x,.014,-.019,.009,.001,.369,'506456',FABRIC)
    for i in range(19):
        x=.269+u(-.013,.011)
        z=.124-i*.0189
        p.rod((x,.014,z),(x+.014,.014,z+.003),.00117,ivory,FABRIC,5)
    # Lid was taped back upright, then cut down to clear her chin.
    p.slab(-.039,.305,-.277,.773,.009,.085,'ac875d',PAPER,.005,.001,(.4,0,.043))
    p.finish()

def paper():
    p=Part('Chit')
    p.slab(0.,.0,0.,.336,.002,.133,'e9dbaf',PAPER,.002,.00037)
    for z in [-.059,-.02,.051]:
        p.box(0.,.0012,z,.316,.0004,.00071,'965041',PAPER)
    for x in [-.158,-.052,.052,.158]:
        p.box(x,.0012,.015,.00076,.0004,.071,'965041',PAPER)
    p.box(-.071,.002,-.055,.048,.001,.023,'cea768',PAPER,-.129)
    p.finish()
    p=Part('LittleFish')
    # Folded triangular tail, chocolate foil shining through the lips.
    a=[(0,.006,.029),(.024,.004,.019),(.046,.005,-.002),(.019,.006,-.025),(-.022,.003,-.031),
       (-.066,.003,.0),(-.028,.002,.021)]
    for i,c in enumerate(['bb6338','be6237','d18e5c','af5f39','c87751','e5bd7a','d58e4e']):
        p.add([a[i],a[(i+1)%7],(.0,.023,.0)],[(0,1,2)],c,PAPER)
    p.add([a[5],(-.087,.013,.024),(-.077,.018,-.003),(-.087,.014,-.032)],[(0,1,2),(0,2,3)],'b85e31',PAPER)
    p.rod((.026,.012,.003),(.026,.016,.004),.0055,black,PAPER,9)
    p.finish()

def writer():
    # Loose exercise sheet viewed upright at +Z (upper hinge). Opening a
    # second viewport over just the centre leaves the hardware in the room.
    clear()
    p=Part('WritingBlock')
    p.slab(0,0,-.016,.603,.022,.396,'34443e',FABRIC,.013,.003,(pi/2,0,0))
    p.slab(.008,.001,-.0046,.581,.005,.381,'a19e81',PAPER,.004,.001,(pi/2,0,.016))
    p.slab(.0,-.002,-.002,.581,.002,.38,'cdbe99',PAPER,.004,.001,(pi/2,0,-.019))
    for x in [-.247,.226]:
        p.rod((x,.198,.013),(x,.179,.01),.004,'8d7549',METAL,8)
        p.rod((x-.021,.183,.01),(x+.021,.183,.01),.0052,'4d534c',METAL,9)
        p.box(x,.169,.005,.04,.029,.005,'403e34',METAL,(.0,.0,-.013))
        p.box(x,.166,.008,.034,.003,.002,'9b925f',METAL)
    p.finish()
    for i,c in enumerate(['313d51','963d2c']):
        p=Part('BlueInk' if not i else 'RedInk')
        p.rod((.0,.0,.0),(.0,.0,.006),.001,ebony,METAL,7,.0021)
        p.rod((0.,0.,.006),(.0,.0,.031),.0025,'a58354',METAL,8,.0048)
        p.rod((0.,0.,.031),(.0,.0,.116),.0056,c,PAINT,10,.0064)
        p.rod((0.,0.,.064),(.0,.0,.071),.00577,'bcac82',METAL,10)
        p.rod((0.,0.,.116),(.0,.0,.155),.0073,c,PAINT,10,.0061)
        p.rod((0.,0.,.152),(.0,.0,.155),.0064,'ac935e',METAL,10)
        p.box(.0,.007,.131,.0032,.001,.042,'cbb488',METAL)
        p.finish()
    output('DeskPens07',(0.09,.02,.702),(0.,0.,0.))

if __name__=='__main__':
    clear()
    body()
    face()
    crate()
    paper()
    output('MealCat07',(-.029,.428,.791),(0.,.146,.058))
    writer()
