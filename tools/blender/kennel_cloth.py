"""A worn indigo quilt, same stitches in the two recollections.
Local zero is the middle of the underside. The old side faces +Z.
"""
from math import sin,cos,tau
from forms import FABRIC
from seeds import oval

def cover(p,age=False):
    denim='52676d' if age else '365371'
    edge='7c958f' if age else '7492a5'
    thread='dbb699' if age else 'fbe7bd'
    p.slab(.0,.021,0,.709,.055,.54,denim,FABRIC,.059,.012,.043)
    for j in range(5):
        x=(j-2)*.133
        oval(p,(x,.041,.0),(.093,.0245,.261),denim,FABRIC,(.02,.04,.0),13,7)
        for k in range(12):
            z=(k-5.5)*.036
            x1=x+.058+.045*z
            p.rod((x1,.061-z*z*.201,z),(x1+.001,.061-z*z*.201,z+.0162),.00152,edge,FABRIC,4)
    for side in [-1,1]:
        p.pipe([(.335*side+.024*f,.051+.003*sin(11*f),.233*f-.009*side) for f in [-1,-.63,.0,.57,1]],.014,edge,FABRIC)
    p.pipe([(-.334,.042,.245),(-.232,.051,.265),(-.053,.044,.271),(.18,.041,.257),(.318,.039,.242)],.018,edge,FABRIC)
    for j in range(17):
        oval(p,(-.286+j*.006,.045+.006*sin(j*1.8),.269),(.014,.012,.012),thread,FABRIC,0,6,4)
    # Embroidered flower with one petal too short and two loose running stitches.
    tint='ad463d' if age else 'c1392c'
    for j in range(5):
        a=tau*j/5+.246
        r=.024 if j==3 else .033
        x,z=.158+r*sin(a),.164+r*cos(a)
        oval(p,(x,.064-.011*cos(a),z),(.021,.009,r),tint,FABRIC,(.212,a,0.),10,5)
        p.rod((x,.072-.011*cos(a),z),(x+r*.64*sin(a),.071-.015*cos(a),z+r*.64*cos(a)),.0019,'ec9162',FABRIC,4)
    oval(p,(.158,.072,.164),(.018,.008,.018),'f5b444',FABRIC,0,11,5)
    p.pipe([(.166,.071,.168),(.192,.069,.136),(.243,.069,.122),(.261,.062,.132)],.0026,tint,FABRIC,5)
    p.rod((.268,.058,.138),(.279,.063,.14),.0025,tint,FABRIC,5)
