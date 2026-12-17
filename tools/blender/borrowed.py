"""Window seat. The eraser in the player's pocket, turned rubber stamp.
Coordinates in mm about the contact point, +Y above the varnish. Rebuild
from the full-size prop so the pressed face, wear and sleeve agree.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

clear()
with bpy.data.libraries.load(str(HERE/'Pocket06.blend'),link=False) as (src,dst):
    assert 'Rubber' in src.meshes
    dst.meshes=['Rubber']

block=bpy.data.objects.new('BorrowRubber',dst.meshes[0])
bpy.context.scene.collection.objects.link(block)
block.location=(-.005,0,.00596)
block.data.name='BorrowRubber'
q=Part('Pressed')
skin='ba896b'
lit='c29273'
cuticle='b9876d'
nail='d9aa8f'

def shape(rows,c,normal=(0,1,0),sides=20,cloth=False):
    """Transport one elliptical section along each segment of a digit."""
    pts=[]
    triangles=[]
    up=V(normal)
    for j,row in enumerate(rows):
        p=V(row[:3])
        t=(V(rows[min(j+1,len(rows)-1)][:3])-V(rows[max(0,j-1)][:3])).normalized()
        up=(up-t*t.dot(up)).normalized()
        side=up.cross(t)
        for k in range(sides):
            a=tau*k/sides
            pts.append(p+side*(row[3]*cos(a))+up*(row[4]*sin(a)))
            if j:
                k0=(j-1)*sides+k
                k1=(j-1)*sides+(k+1)%sides
                triangles.append((k0,k1,k1+sides,k0+sides))
    triangles.extend([tuple(reversed(range(sides))),tuple(range(len(pts)-sides,len(pts)))])
    q.add(pts,triangles,c,FABRIC if cloth else PAINT,True)

# A relaxed tripod grip. Palm and sleeve continue past the near right edge.
shape([(155,73,61,26,20),(114,54,42,27,21),(92,46,28,35,22),
       (74,44,16,40,22),(60,41,6,40,19),(49,39,-1,36,15),
       (45,36,-4,30,12),(40,32,-11,17,10)],skin)
shape([(214,95,86,39,35),(125,56,48,37,33),(115,53,42,35,29),
       (112,52,41,34,27),(105,51,37,32,26)],'353844',cloth=True)
shape([(118,54,44,35,30),(110,52,40,34,28),(106,50,38,33,28),
       (102,49,36,32,26)],'40424b',cloth=True)

# The middle finger curls under the index. Its pad rests behind the far edge.
for j in range(3):
    x=(0,15,26)[j]
    z=(-13,-30,-39)[j]
    y=(0,4,6)[j]
    r=(1.,.91,.79)[j]
    shape([(60+2*j,38,z+8,11*r,12*r),(44+x*.42,36+y,z+1,10*r,11*r),
       (29+x*.8,31+y,z-4,8.7*r,9*r),(21+x,25+y,z-5,8.7*r,9.5*r),
       (17+x,15+y,z-4,7.9*r,8.3*r),(13+x,10+y,z-2,7.45*r,7.26*r),
       (9+x,8.2+y,z-1.1,6.3*r,6.2*r),(4+x,7.3+y,z-1,5.31*r,5.4*r),
       (2+x,7.3+y,z-1,3.67*r,4.*r),(.8+x,7.3+y,z-1,1.8*r,2.2*r)],
        ('b78568','aa775e','aa715a')[j],(0,.1,1))
# Thumb, from the thenar pad to the corner of the label.
shape([(80,37,35,17,16),(62,30,31,16,15),(50,23,27,14,13.3),
       (37,17,23,12.8,12.84),(31,15,21,12,11.2),(25,14,19,11.7,11.65),
       (19,13.1,17.2,10.7,11.4),(12,12.9,16.8,10.1,10.38),
       (5,11.8,15.8,9.41,9.81),(-.2,10.1,15.67,8.48,8.76),
       (-4.2,10.2,15.16,6.3,6.43),(-6.1,10.42,14.94,3.3,3.75),
       (-6.79,10.5,14.8,1.08,1.11)],skin)
shape([(13,19.01,24.71,3.42,.49),(11,18.7,24.84,5.62,.88),
       (5,17.7,23.56,6.51,1.09),(.0,16.2,22.29,6.06,1.06),
       (-2.5,15.2,21.19,5.02,.87),(-3.31,14.8,20.92,3.12,.73)],nail,(0,.64,.75),14)
# Index fingertip spreads slightly against the sleeve. The nail stays convex.
shape([(64,41,17,10.7,12.2),(50,42,11,10.52,11.3),(38,39,6.1,9.32,10.8),
       (29,35,2.33,9.2,9.4),(24,32.3,.66,9.38,9.57),
       (18,28,-.3,8.43,8.6),(10,23.44,-.52,7.89,8.14),
       (5,21.19,-.63,8.03,8.24),(-1.31,20.10,-.79,7.86,8.21),
       (-6.74,19.57,-.82,7.35,7.67),(-10.4,19.4,-.8,6.5,6.75),
       (-12.75,19.37,-.78,4.84,5.18),(-14,19.4,-.78,3.3,3.46),
       (-14.63,19.6,-.74,1.16,1.39)],lit)
shape([(1.25,27.42,-1.1,2.31,.46),(.3,27.49,-1.22,4.57,.94),
       (-2.72,27.1,-1.12,5.75,1.17),(-6.7,26.48,-1.06,5.75,1.13),
       (-10.63,25.18,-1.02,5.32,1.19),(-12.3,24.23,-.91,4.46,1.08),
       (-12.9,23.7,-.89,2.98,.93)],nail)
shape([(-10.61,25.78,-1.,4.77,.57),(-11.86,25.06,-1.02,4.43,.53),
       (-12.64,24.55,-1.,3.21,.4)],'e5c3a5')
for i in range(2):
    x=7.31+i*1.4
    y=30.29+i*.63
    q.pipe([(x,y-1.2,-5),(x-.53,y,-2.1),(x-.35,y+.05,.22),(x,y-.74,3.19)],.162,cuticle,PAINT)
# A fleck of stamp ink on his finger.
q.rod((-6.29,22.61,5.49),(-6.32,22.85,5.82),.53,'894131',PAINT,7)
q.v=[(x*.001,y*.001,z*.001) for x,y,z in q.v]
q.finish()
output('InkPress06',(.06,.091,.127),(.024,.019,0))
