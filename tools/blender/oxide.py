"""A pencil stub, a cassette and the unpainted half of a school desk.
Blender 4.5. Dimensions below are mm. The winding hubs stay independent
so archive playback turns real parts and transfers the oxide ribbon.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

clear()
r=Random(31)
u=r.uniform
pick=r.choice
GUM='c3b99a'
SOOT='312e2a'
BRASS='816c4c'
TEA='292525'
RUST='873f34'
MDF='967250'
GALV='474143'
BACK=9
RIBBON=10
LABEL=11
BOARD=12
IVORY=13
def done(p,at=(0,0,0)):
    p.v=[(x*.001,y*.001,z*.001) for x,y,z in p.v]
    return p.finish(tuple(k*.001 for k in at))
def ring(p,x,z,y,h,o,i,c,mat=PAINT,n=40):
    pts=[];fs=[]
    for j in range(n):
        a=j*tau/n
        for radius,b in [(o,0),(o,h),(i,h),(i,0)]:
            pts.append((x+radius*cos(a),y+b,z+radius*sin(a)))
        for k in range(4):
            j2=(j+1)%n
            fs.append([j*4+k,j*4+(k+1)%4,j2*4+(k+1)%4,j2*4+k])
    p.add(pts,fs,c,mat)
def peg(p,x,y,z,ra,c):
    p.rod((x,y-.055,z),(x,y+.059,z),ra,c,METAL,12)
def arc(p,x,z,y,start,end,rad,c=SOOT,t=.15):
    p.pipe([(x+rad*cos(start+(end-start)*i/29),y,z+rad*sin(start+(end-start)*i/29)) for i in range(30)],t,c,METAL,4)

def furniture():
    p=Part('DoubleDesk')
    # Warped boards. A groove cut in the front board for a pencil.
    for j,(z,d) in enumerate([(-201,135),(-70,126),(56,125),(190,142),(312,99)]):
        p.slab(0,-14,z,596,27.8,d,['8a6a4e','9c795a','a07b55','976f49','906b4d'][j],BOARD,1.7,1.1)
        for i in range(44):
            x=u(-222,199);q=z+u(.047-.47,.47)*d
            p.box(x,-.037,q,u(8,57),.14,u(.34,.71),pick(['775641','b58b5e','563c2f']),BOARD,u(-.027,.054))
        for x in [-174,141]:
            peg(p,x,.045,z+8,2.77,'50402f')
            peg(p,x,.099,z+8,2.392,'655b46')
            p.box(x,.176,z+8,3.928,.055,.55,'402e25',METAL,.7*j)
    for j in range(129):
        x=u(-121,157)
        z=u(-118,102)
        p.box(x,.114,z,u(.094,.308),.075,u(.99,14.73),pick(['a88663','644431','73543c']),PAINT,u(-2,2))
    for s in [-1,1]:
        p.slab(127*s,.16,-118,188,.19,9,'5e4531',PAINT,4.478,.03)
        p.slab(127*s,.26,-119,181,.08,6.8,'735336',PAINT,3.12,.012)
    # Broken ring stain and two scratched tally groups.
    arc(p,48,32,.183,.645,3.271,31.16,'77563b',.429)
    arc(p,48,32,.166,2.423,3.837,30.22,'815f45',.36)
    arc(p,48,32,.172,-2.026,-.783,31.151,'96704c',.57)
    for off in [0,12]:
        for a,b in [((-28,55),(-21,55)),((-24,56),(-24,64)),((-28,59),(-28,63)),((-24,58),(-20,58)),((-29,64),(-20,64))]:
            p.pipe([(a[0]+off,.18,a[1]+.071*off),(b[0]+off,.18,b[1]+.071*off)],.124,'452e28',PAINT,4)
    # A soft-covered exercise book hanging out of frame. Hand-ruled margin.
    p.start((-111,0,-76),-.255)
    p.box(0,2.064,0,126,4.122,181,'817359',PAPER)
    for j in range(9):
        p.box(u(-.638,1.085),3.14+j*.206,u(-.8,.71),126,.194,181,pick(['e3d3ae','c9c5a8','d2bf9c']),PAPER,u(-.016,.007))
    p.box(0,5.1,0,127,.38,182,'517064',FABRIC)
    p.box(-.3,5.342,0,119,.19,176,'779083',PAPER)
    for j in range(2):
        p.box(57.-2*j,5.596,0,.45,.139,171,'2d4e49',PAPER)
        p.box(0,5.619,85.-2*j,114,.129,.41,'395851',PAPER)
    for j in range(5):
        p.box(5,5.656,j*12+7,81,.119,.35,'3f5a4e',PAPER)
    p.start()
    # Used pink eraser and pencil shavings below the date.
    p.start((26,1,-63),.363)
    p.slab(0,4,0,37,8,17,'a48575',FABRIC,2,1.3)
    p.slab(5,4,0,24,8.4,17.66,'6e6261',PAPER,1.3,.88)
    p.box(7,8.3,0,15,.37,14,'af9b78',PAPER)
    p.box(7,8.527,1.4,9,.102,3,'73443d',PAINT)
    p.box(7,8.58,-3.,9,.122,.52,'595a4d',PAINT)
    p.start()
    for j in range(38):
        x=u(-59,52);z=u(-72,-38)
        if abs(x-25)<29:continue
        p.box(x,.712,z,.664,.681,u(.4,2.14),pick(['908071','322d28','745c47']),PAINT,u(-2,2))
    for j in range(3):
        x=u(4,23)
        z=u(-45,-39)
        a=u(-1.47,2)
        pts=[(x,1.,z)]
        for n in range(13):
            b=a+n*.147
            pts.append((x+6.45*cos(b),.517+2.62*(n/12.-.29)**2,z+6.45*sin(b)))
        p.add(pts,[(0,j,j+1) for j in range(1,13)],'c79c62',WOOD)
        p.pipe(pts[1:],.338,'783529',PAINT,5)
    done(p)
def shell():
    p=Part('TapedOver')
    p.slab(0,3.77,0,100.35,6.47,63.4,'282827',BACK,2.09,.65)
    p.slab(0,6.714,0,100.67,1.71,63.84,'373633',BACK,2.44,.474)
    p.box(0,7.758,.115,76.593,1.932,31.68,'1e1b1d',BACK)
    # Broad frame around the transparent section. No lit dials, controls or metal trim.
    for s in [-1,1]:
        p.slab(0,9.464,23.925*s,100.076,2.644,15.676,'393736',BACK,1.954,.56)
        p.slab(43.863*s,9.517,0,12.318,2.405,36.296,'393736',BACK,.944,.393)
        for j in range(9):
            p.box(0,10.852,s*(29.91-j*.226),88,.122,.112,'292928',PAINT)
        for n in range(2):
            z=27.912*(2*n-1)
            x=46.389*s
            p.rod((x,10.72,z),(x,10.968,z),2.164,'242122',PAINT,20)
            peg(p,x,11.039,z,1.386,'7e7869')
            for a in [0,pi/2]:p.box(x,11.153,z,2.181,.11,.424,'382d28',METAL,.735*s+a-.316*n)
    # Inner sheet visible only around the reel windows.
    p.slab(0,8.61,-.48,77.6,.78,33.02,'483b34',BACK,.795,.118)
    p.slab(0,10.071,.455,16.782,1.578,33.04,'332d2b',BACK,.731,.09)
    # Off-white adhesive label. Old writing is crossed out, one end has peeled back.
    p.slab(-.418,10.922,-21.589,82.285,.381,13.882,'c9baa0',LABEL,.972,.04,-.017)
    for j in range(2):
        p.box(.075,11.163,-17.466-j*9.222,79.217,.061,.226,'816157',PAPER,-.017)
    p.box(-32,11.202,-21.89,.246,.085,10.74,'94604b',PAPER,-.017)
    p.box(25.749,11.262,-20.73,20.172,.074,.522,'71514a',PAPER,-.028)
    p.box(25.749,11.19,-21.033,19.751,.067,.344,'7c554e',PAPER,.102)
    p.add([(-41.5,11.19,-29.22),(-37.195,11.24,-29.167),(-41.53,11.24,-24.85),(-39.116,12.892,-26.24)],[(1,2,3)],'dfcdae',PAPER)
    # Trapezoid, fixing holes and the ends of both guide rollers.
    p.add([(-38.4,10.82,31.67),(38.48,10.82,31.67),(35.68,10.82,21.31),(-35.68,10.82,21.31),(-38.4,12.35,31.63),(38.48,12.35,31.63),(35.68,12.35,21.31),(-35.68,12.35,21.31)],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],'413f3e',BACK)
    for s in [-1,1]:
        p.box(0,10.873,17.122+s*.694,81.19,.144,.645,'855143' if s<0 else 'a07654',PAPER)
        for x,y,z,ra in [(11.54,12.43,25.765,1.92),(20.47,12.42,23.871,1.614),(32.64,12.43,27.762,2.543),(42.76,10.88,20.41,1.288)]:
            x*=s
            peg(p,x,y,z,ra,'19191a')
            ring(p,x,z,y,.154,ra,ra-.3,'524e43')
        for j in range(3):p.box(42.04*s,10.929,7.415+j*1.105,7.62,.196,.54,'2a2929',BACK)
    for j in range(22):
        p.box(-5.678+.542*j,12.428,25.604,.225,.109,5.231,'342f2d',BACK)
    for j in range(7):
        p.box(.0,11.012,-9.1+j*3.223,5.852 if j%2==1 else 2.352,.263,.174,'917b5f',BACK)
    for j in [-1,1]:p.box(4.02*j,11.008,.416,.331,.399,25.784,'181617',BACK)
    done(p)
def reels():
    for id,s in enumerate([-1,1]):
        pos=(21.205*s,0,.0)
        p=Part("Wrap"+str(id))
        p.rod((0,9.113,0),(0,10.299,0),16.318,'342724',RIBBON,56)
        ring(p,0,0,10.282,.13,16.31,15.867,'574137',RIBBON,48)
        done(p,pos)
        p=Part('Hub'+str(id))
        ring(p,0,0,9.724,1.157,9.529,8.051,'a9a387',IVORY,36)
        ring(p,0,0,10.388,.766,8.732,5.996,'b6af95',IVORY,36)
        for j in range(6):
            a=j*pi/3
            p.box(5.662*sin(a),10.628,5.662*cos(a),1.893,1.016,2.634,'d8d0b5',IVORY,a)
            a+=.33
            peg(p,7.41*sin(a),11.223,7.41*cos(a),.704,'807764')
        p.box(-.2,11.175,8.491,3.775,.224,1.948,'863f2d',PAINT)
        done(p,pos)
def stub():
    p=Part("HalfPencil")
    p.start((0,0,0),(.063,.0,-.066))
    p.rod((0,7,0),(0,44,0),4.51,'924838',WOOD,6)
    # Two uneven strips of paint remain on a sharpened hexagonal pencil.
    p.rod((0,16,0),(0,16.7,0),4.571,'b88951',WOOD,6)
    p.rod((0,17.15,0),(0,17.49,0),4.563,'b88951',WOOD,6)
    for j in range(6):
        a=tau*j/6
        p.box(4.*sin(a),30.46,4.*cos(a),2.775,23.42,.118,'634533' if j%2 else 'a34032',WOOD,a)
    p.rod((0,43.5,0),(0,53.,0),4.501,'d2ab71',WOOD,6,1.211)
    p.rod((0,52.8,0),(0,56.,0),1.173,'322f32',METAL,6,.522)
    for n in range(14):
        x=u(-1.169,1.068);z=3.921
        p.box(x,u(23.98,43.47),z,.763,u(.3,1.691),.271,'c18f53',WOOD)
    done(p,(21.205,0,.0))
def sleeve():
    p=Part('PaperSleeve')
    p.start((6,.281,1),-.342)
    p.slab(0,.072,0,108,.431,73.3,'c8bb98',LABEL,1,.052)
    p.box(0,.296,-27.4,107,.097,14.972,'735349',PAPER)
    p.box(0,.319,28.888,106,.069,1.026,'966052',PAPER)
    for j in range(10):
        p.box(0,.298,-15.6+j*4.497,104,.081,.179,'86796a',PAPER)
    p.slab(0,.317,38.39,108,.504,4.926,'96725d',PAPER,.39,.05)
    done(p)
    # Loose handwritten date slip tucked under the book. Dog-eared.
    p=Part('ExtraSlip')
    p.start((-58,5.68,-51),-.134)
    p.box(.0,.02,0,39,.097,21,'c9be9d',PAPER)
    for i in range(4):p.box(.0,.088,-5+i*4,38,.04,.139,'7e8e7f',PAPER)
    p.box(0,.09,-8.277,38,.037,.243,'9a5752',PAPER)
    done(p)
if __name__=="__main__":
    furniture()
    sleeve()
    shell()
    reels()
    stub()
    output("Oxide06",(.031,.156,.163),(.0,.011,.0))
