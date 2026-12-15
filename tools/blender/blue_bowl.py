"""Xiaoman's chipped bowl, May 2001 -> examination hall -> June 2006.
The rim is nicked in the mesh. Origin sits under the foot ring.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from north_window import flower,brass_ring
from seeds import oval

def body():
    p=Part("BlueEnamel")
    y_r=[(.004,.0002),(.004,.04),(.003,.046),(.0,.047),(.0,.052),
         (.002,.053),(.011,.054),(.015,.055),(.021,.067),(.031,.077),(.044,.089),
         (.063,.099),(.079,.103),(.085,.1075),(.088,.108),(.091,.107),
         (.092,.104),(.091,.101),(.088,.100),(.076,.098),(.055,.091),
         (.039,.081),(.023,.059),(.019,.036),(.018,.0002)]
    def sample(a,h,r):
        diff=abs((a-.491+pi)%tau-pi)
        notch=max(.0,1.-diff/.088)
        offset=notch*max(.0,min(1.,(h-.068)/.014))
        radius=r-offset*.0021
        return (radius*sin(a),h-offset*.008,radius*cos(a))
    n=128
    pts=[sample(tau*j/n,h,r) for h,r in y_r for j in range(n)]
    faces=[];c=[]
    for i in range(1,len(y_r)):
        for j in range(n):
            a=(i-1)*n+j
            b=(i-1)*n+(j+1)%n
            faces.append((a,b,b+n,a+n))
            glaze='e2dbc2' if i<10 else 'e0ddc9'
            if i in (4,5):glaze='beb49a'
            if 13<=i<=18:glaze=['37516d','2a485e','325571','375c74','2c4a66','395265'][i-13]
            if 8<=j<=11 and 13<=i<=18:glaze='846351' if j==11 else 'af9d86'
            c.append(linear(glaze))
    p.add(pts,faces,'ded8c3',PAINT,True)
    p.shades[:]=c
    brass_ring(p,(0,.074,0),.1023,.0012,'3a5b73',PAINT,44)
    brass_ring(p,(0,.066,0),.100,.00077,'99513b',PAINT,44)
    for a in [.13,2.43,4.17]:
        p.start((.0917*sin(a),.048,.0917*cos(a)),(-.501,a,0.))
        flower(p,0,0,.0008,'a43427',.0086)
        for s in [-1,1]:
            p.pipe([(s*.007,-.008,.001),(s*.014,-.012,.000),(s*.029,-.011,-.003)],.00078,'566148',PAINT)
            oval(p,(s*.019,-.01,-.0004),(.006,.0021,.00069),'456b53',PAINT,(0,.214*s,.49*s),6,3)
    p.finish()
    p=Part("Stubs")
    for j,c in enumerate(['f2eece','e1c977','bad0cd','c68273','d9d4be','d3ceba']):
        a=tau*j/6+.17
        p.start((0,0,0),a)
        h=.03+.006*j
        p.rod((-.027,h,.028),(.011+.005*j,h+.002,.004),.007,c,PAINT,8)
        p.rod((.025,h,.033),(.046,h+.007,.021),.0065,c,PAINT,8)
    p.finish()
    p=Part("Protector")
    p.start((0,0,0),.491)
    for x in [-.011,0.,.011]:
        p.box(x,.091,.104,.011,.003,.019,'c4b993',PAPER)
        p.box(x,.083,.113,.011,.017,.001,'cac09a',PAPER,(.19,0.,0.))
        p.box(x,.083,.095,.011,.017,.001,'c1b188',PAPER,(.18,0.,0.))
    p.finish()

if __name__=="__main__":
    clear()
    body()
    output('BlueBowl07',(.21,.19,.33),(0,.037,0))
