"""Walk-home slips on the left corner of the rostrum.
One drawing unit on the two forms = .30 mm. The crease is along the top.
The same mesh is used for the distant prop and the moving close-up.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(1037)
U=rng.uniform
S=.0003
def v(x,y,h):
    return ((x-500)*S,h*S,(y-384)*S)
def block(p,x,y,h,w,l,b,col,tag=PAPER,r=1.5,turn=0):
    p.slab(*v(x,y,h),w*S,b*S,l*S,col,tag,r*S,min(b*.27,r*.51)*S,turn,3)
def mark(p,x,y,h,w,l,colour,tag=PAPER,angle=0):
    p.box(*v(x,y,h),w*S,.48*S,l*S,colour,tag,angle)
def sheet(name,bottom,hue,curl,skew):
    p=Part(name)
    vertices=[]; faces=[]
    nx=34; ny=26
    for j in range(ny+1):
        for i in range(nx+1):
            x=-3.+1006.*i/nx
            y=16.+735.*j/ny
            # A tiny bend next to the staple and a dog-eared, lifted corner.
            fold=max(0.,(x+y-1551.)/202.)
            h=bottom+curl*fold*fold+1.2*sin(y*.021+x*.003)*sin(pi*i/nx)
            h+=.6*cos(y*.034)*min(1.,(x/700.)**2)
            if j==ny or not j:y+=U(-1.15,1.15)
            vertices.append(v(x+skew*(y-320.)-.8*fold,y,h))
            if i and j:
                k=j*(nx+1)+i
                faces.append((k-nx-2,k-1,k,k-nx-1))
    p.add(vertices,faces,hue,PAPER,True)
    p.finish()
def carbon():
    p=Part("Transfer")
    block(p,511,389,18.6,1020.,737.,.88,'26334e',PAPER,1.1)
    for j in range(60):
        x=U(5,1014)
        y=rng.choice([U(27.,52.),U(713.,755.)])
        mark(p,x,y,19.21,U(3.,11.),U(.3,1.6),'3d4560',PAPER,U(-.24,.294))
    block(p,1032,503,18.63,46.,119.,1.21,'2f4266',PAPER,7.)
    for j in [-7.,0.,7.]:
        mark(p,1035.+j,501.,19.75,1.85,80.,'607086')
    p.finish()
def stack():
    p=Part("TallyPile")
    block(p,492,385,3.6,1049,789,7.,'806043',WOOD,17.,-.005)
    for i in range(9):
        block(p,504+U(-4.,5.),386.+U(-3,4),7.45+i*.748,1014.,748.,.76,rng.choice(['b9ab89','d4c5a4','d0c7ad','b4a587']),PAPER,2.,U(-.03,.029))
    p.finish()
    # The folded brass foot and the two spring handles of the clip.
    p=Part("Hinged")
    for x in [105,863]:
        block(p,x,14.,24.9,84.,39.,4.,'42413b',METAL,4.22)
        block(p,x,6.,30.2,83.,24.,8.,'5e6058',METAL,5.)
        block(p,x,18.,34.,83.,8.,5.,'838275',METAL)
        for dx in [-23.,23.]:
            p.rod(v(x+dx,15.,36.3),v(x+dx,15.,37.6),3.*S,'565445',METAL,15)
        pts=[v(x+dx,y,z) for dx,y,z in [(-34,6,30),(-24,5,40),(-21,-22,48),(-14,-37,52),(-8,-38,52),(8,-38,52),(14,-37,52),(21,-22,48),(24,5,40),(34,6,30)]]
        p.pipe(pts,1.6*S,'a49c86',METAL,8)
    p.finish()
def pen():
    # Cap and nib as separate components. A little ink on a stainless nib.
    p=Part("InkBottle")
    x,y=1136,117
    block(p,x,y,49,126,116,97,'1e3032',PAINT,20.)
    block(p,x,y,91.,119,114,33,'2e4344',PAINT,27.)
    p.rod(v(x,y,98),v(x,y,128),37*S,'223434',METAL,34,35*S)
    p.rod(v(x,y,117),v(x,y,140),44*S,'293338',PAINT,42)
    for i in range(38):
        t=i*tau/38
        mark(p,x+41*cos(t),y+41*sin(t),140,7,2.4,'45463d',PAINT,-t)
    block(p,x,y+59,47,107,2,57,'beb290',PAPER)
    block(p,x,y+61,54,85,1.42,21,'3e5058',PAPER)
    p.finish()
    p=Part("BlueNib")
    def ring(a,b,th,co,kind,other):
        p.rod(v(a,842,20),v(b,842,20),th*S,co,kind,23,other*S)
    ring(503,762,17,'344553',PAINT,18.)
    ring(554,563,18,'81775d',METAL,18.)
    ring(756,763,19,'6a6c64',METAL,19.)
    ring(763,838,16,'222c2c',PAINT,12.)
    ring(828,881,11,'ac9d70',METAL,1.6)
    ring(871,885,2.1,'1e2335',METAL,.71)
    ring(354,495,21,'2a393c',PAINT,22.)
    ring(486,491,22.6,'81775d',METAL,22.6)
    block(p,405,845,41,83,9,3,'9d8a65',METAL,2.)
    p.finish()
def rostrum():
    p=Part("RostrumClose")
    for j in range(5):
        y=-411.+j*381.
        block(p,436,y,-44.,2096,378.,88,rng.choice(['865533','905f39','a36739']),WOOD,5.)
        for i in range(62):
            mark(p,U(-581,1501),y+U(-180,180),.18,U(5,128),U(.331,2.245),rng.choice(["8d613b","8f623a","b07a50","70452e"]),WOOD,U(-.09,.09))
    for i in range(149):
        x=U(-268,1352)
        y=rng.choice([U(777,873),U(-94,-19)])
        mark(p,x,y,.468,U(1.,8.3),U(.279,3.28),'cdbea1',PAPER,U(-1.,1.))
    for i in range(4):
        x=1115.+29*i
        p.rod(v(x,763,10),v(x+U(-20,67),U(609,713),10),10.*S,rng.choice(['c4b59c','cdbf99','ccb796','b07f78']),PAPER,13,8.5*S)
    p.finish()
rostrum()
stack()
sheet("OfficeCopy",15.61,"c4bf9f",.15,.002)
carbon()
sheet("OwnCopy",21.8,"d4c5a7",9.,-.0025)
pen()
output("WalkForm06",(.024,.319,.147),(.004,.0,.0))
