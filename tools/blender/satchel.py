"""Loose items carried in the jacket. Units millimetres, local +Y is the face.
Use one independently centred Blender mesh per prop so the player can turn
it over. Date, title and the player's one saved line are typeset in Godot.
"""
import sys
from pathlib import Path
from math import sqrt,exp
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from oxide import done,ring,arc,peg
from random import Random

clear()
r=Random(137)
pick=r.choice
u=r.uniform
PINE='29514a'
SKY='417185'
WOOL='303946'
MILK='d9cbab'
PINK='af5346'
GREY='778381'
INK='31303a'
RED='a23c34'
OCHRE='c09652'
OXIDE='462724'
WOVEN=14
STARCH=11
WORN=13

def textile():
    p=Part('Jacket')
    def height(x,z):
        d=(z+x*.17+6)/330
        return -23+1.38*sin(49*d)+2.7*sin(26*d+x*.062)+2.43*cos(x*.074)*sin(z*.087)+2.*sin(.091*x+z*.017)+.37*sin(141*d)
    steps=65;w=370
    v=[];fs=[]
    for j in range(steps):
        for i in range(steps):
            x=(-.5+i/(steps-1))*w;z=(-.5+j/(steps-1))*w
            v.append((x,height(x,z),z))
            n=j*steps+i
            if i*j:fs.append((n-steps-1,n-1,n,n-steps))
    p.add(v,fs,'333c4a',WOVEN,True)
    # A worn white double stripe. At lower right the seam follows the edge
    # of an open pocket. Stitches vary in length and were lost in two places.
    for a,b,color in [(65,76,'b7b499'),(81,92,'b9b79f')]:
        v=[];fs=[]
        for j in range(steps):
            z=-168+j*5
            for x in [a,b]:
                i=x+.662*z+3.*sin(.055*z)
                v.append((i,height(i,z)+.49,z))
            n=len(v)
            if j:fs.append((n-4,n-2,n-1,n-3))
        p.add(v,fs,color,WOVEN,True)
    for n in [-1,1]:
        line=[]
        for j in range(83):
            x=-134+3.6*j
            z=66.+x*.258+.51*sin(.072*x)+n*4
            h=height(x,z)
            line.append((x,h+1.16,z))
            if j and j%2 and j not in [21,55,17,59]:
                p.pipe([(x-2,h+2.52,z+.68*n),(x+.46,h+2.55,z+.754*n)],.155,'83877e',WOVEN,4)
            if n==1 and j%2:p.slab(x,h+1.75,z-3.92,4.18,2.01,4.12,'4d4e50',WOVEN,.81,.38,-.251)
        p.pipe(line,1.531,'24313c',WOVEN,6)
    done(p)

def slip():
    p=Part('Ride')
    p.slab(0,0,0,83.,.44,36.,'d9c6a2',STARCH,.79,.074)
    for i in range(17):
        for x in [-41.45,41.45]:
            if i==4 and x<0:continue
            z=-16.+i*2.
            side=-1 if x<0 else 1
            p.add([(x,.184,z-.97),(x+side*u(.5,1.319),.216,z-.13),(x,.18,z+1.119)],[(0,1,2)],'ccbc93',STARCH)
    for s in [-1,1]:
        p.box(0,.229,s*16.5,80,.085,.341,RED,PAPER)
        p.box(s*39.82,.231,0,.344,.082,33,RED,PAPER)
        p.box(0,-.23,s*15.397,79,.072,.231,'75878b',PAPER)
    p.box(-6,.35,-5.41,67,.115,.369,'934139',PAPER)
    p.box(-5.,.375,11.19,66,.083,.347,'934139',PAPER)
    p.box(-16.,.387,2.992,.334,.064,16,'96443d',PAPER)
    for j in range(12):
        p.box(25.92,.376,-15+j*2.61,.35,.114,1.532,RED,PAPER)
    for j in [1,5,7]:
        ring(p,-36+j*4,-14.53,.419,.017,.926,.717,'54372d',PAPER,9)
    p.rod((-26.73,.226,9.287),(-26.73,.339,9.279),2.75,'665845',STARCH,12)
    p.box(-13.781,.321,0,.159,.035,31,'ae9776',PAPER,-.008)
    p.box(-13.532,.329,0,.086,.033,31,'e7d7b0',PAPER,-.008)
    done(p)
def school():
    p=Part('Daily')
    p.slab(0,0,0,89.,.838,56.,'c8bf9f',STARCH,1.618,.216)
    for s in [-1,1]:
        p.box(0,.515,s*25,82,.113,.516,PINE,PAPER)
        p.box(s*41.435,.534,0,.581,.121,50.31,PINE,PAPER)
    p.box(0,.563,-13.,82.71,.118,.552,PINE,PAPER)
    p.box(0,.548,-12.,82.71,.134,.312,PINE,PAPER)
    for j in range(3):
        p.box(.24,.556,-5.+j*8.5,64,.077,.093,'6b806e',PAPER)
    for x,z in [(19.3,13.31),(-23,16.71)]:
        for i in range(2):ring(p,x,z,.704,.16,9.+i,8.77+i,'9c422e',PAPER,27)
    p.box(-35,.771,14.,11.416,.077,1.58,'7e876c',STARCH,.337)
    p.box(3.37,.49,-.101,.258,.082,46,'938e72',PAPER,.0461)
    for j in range(3):p.box(-3,-.497,-14+j*11,67,.12,.183,PINE,PAPER)
    done(p)
    p=Part('Meal')
    p.slab(0,0,0,85.6,1.263,54.,'b5b497',WORN,2.917,.391)
    p.box(0,.708,-18,84.419,.163,11.282,'476d5b',PAINT)
    p.box(0,.746,18.4,84.555,.205,.342,PINE,PAPER)
    p.box(-5,.759,6,51,.201,.449,'637c65',PAINT)
    for j in range(21):
        x=-36.+j*3.167
        p.box(x,-.71,-16,u(1.778,3.121),.152,9.28,'373733',PAINT)
    p.slab(4,-.78,5.3,66,.447,13.84,'dfcfac',STARCH,.529,.067,.026)
    p.rod((35,.708,10),(35,.89,10),2.735,'3d5354',PAINT,20)
    done(p)

def stationery():
    p=Part('Stub')
    p.rod((-41.,0,0),(-37.4,0,0),.314,'323035',PAINT,7,.882)
    p.rod((-37.4,0,0),(-25.7,0,0),.892,'d2a96e',WOOD,7,4.248)
    p.rod((-25.778,0,0),(7.1,0,0),4.25,'93402e',WOOD,6)
    p.box(-10.83,3.892,-.125,21.309,.153,2.831,'ce9451',PAPER)
    p.rod((6,0,0),(37.,0,0),3.99,'788c84',PAINT,10,3.623)
    for j in range(11):
        x=.799+j*1.063
        p.rod((x,0,0),(x+1.261,0,0),u(4.372,4.615),pick(['b4ac8f','9d9785','b3b096','b4ad94']),FABRIC,9)
    p.rod((34.13,0,0),(40.154,0,0),3.972,'293e66',PAINT,12,3.692)
    for j in range(9):
        p.box(u(-24,-19),u(3.221,3.764),1,.91,.391,u(.42,1.869),'d8b582',WOOD)
    done(p)
    p=Part('Chalk')
    for x,z,ang,c,s in [(-3.,0,-.069,'e4ddbd',23),(7,-9,.196,'bb826d',14),(4,9,.153,'d8c582',16)]:
        p.start((x,0,z),ang)
        p.rod((-s,0,0),(s,0,0),4.591,c,PAPER,11,3.685)
        p.rod((s,0,0),(s+3.1,0,0),3.659,c,PAPER,11,2.039)
    p.start((5,0,0),-.034)
    for j in range(4):
        x=2*j-4
        p.pipe([(x,5,-8),(x+1.3,4,-13),(x+.6,1,-14.373),(x+1,-3,-13),(x,-4.7,-10),(x,-4.7,8),(x-.541,-3,13),(x,1,14.37),(x,3,13),(x+.01,5,10)],.719,pick(['927035','ba9245']),FABRIC,5,True)
    done(p)
    p=Part('Rubber')
    p.slab(.0,0,0,37.7,10.83,16.12,'b5a095',FABRIC,3.47,2.2,.0,5)
    p.slab(2.6,0,0,22.108,11.25,16.453,'486476',STARCH,.382,.167,.0)
    p.box(2.6,5.748,0,20,.146,12.883,'abaf9e',STARCH)
    for j in range(9):
        p.box(-16.+u(-.791,.263),5.,u(-4,4),u(.277,1.14),.173,u(.721,3.14),'66554b',FABRIC,u(0,.27))
    p.slab(5,-5.718,.0,11.697,.44,11.271,'a64636',PAINT,.79,.13,.066)
    done(p)

def token():
    p=Part('Change')
    p.rod((0,-.783,0),(0,.783,0),10.16,'b5aa87',METAL,42)
    for s in [-1,1]:
        ring(p,0,0,.871*s-.094,.24,10.23,9.438,'a49773',METAL,48)
        for j in range(25):
            a=j*tau/25.
            peg(p,8.888*sin(a),.84*s,8.888*cos(a),.263,'786645')
        for i in [-1,1]:
            for j in range(7):
                a=(j-3)*.296
                p.box(i*(4.1+2.5*cos(a)),.833*s,6.847*sin(a),.481,.173,1.235,'796a4b',METAL,.265*i+a+.466)
    done(p)
    p=Part('Cap')
    # Wavy stamped rim, alternating lands on the skirt, perished cork liner.
    v=[];fs=[]
    for j in range(42):
        a=tau*j/42
        for radius,h in [(14.079+j%2*1.548,-3.219),(13.888+j%2*.956,1.839),(12.6,3.029),(11.78,3.385)]:
            v.append((radius*cos(a),h,radius*sin(a)))
        for k in range(3):
            x=j*4+k;y=((j+1)%42)*4+k
            fs.append([x,x+1,y+1,y])
    fs.append([i*4+3 for i in reversed(range(42))])
    p.add(v,fs,'355973',PAINT)
    ring(p,0,0,3.399,.126,10.74,10.031,'c9bb86',PAINT)
    pts=[(0,3.612,0)]
    for i in range(10):
        a=.2+tau*i/10
        pts.append((sin(a)*(3.3 if i%2 else 8.41),3.6,-cos(a)*(3.3 if i%2 else 8.41)))
    p.add(pts,[(0,j+1,(j+1)%10+1) for j in range(10)],'d7c48b',PAINT)
    p.rod((0,.65,0),(0,2.476,0),13.34,'ab916a',STARCH,31)
    ring(p,0,0,.438,.894,13.871,11.216,'6e634c',METAL)
    for j in range(26):
        a=u(0,tau)
        p.box(12.737*sin(a),3.096,12.737*cos(a),.373,.125,u(.152,1.13),'8d8472',METAL,a)
    done(p)

def key():
    p=Part('Key')
    ring(p,-14,.0,-1.17,2.36,9.477,5.183,'978058',METAL,32)
    p.slab(6,0,0,27.152,2.36,5.421,'b39b71',METAL,.56,.22)
    p.slab(-4.881,0,.0,2.11,2.583,9.74,'b4a174',METAL,.73,.27)
    p.box(8,1.21,-.36,23,.194,1.,'766446',METAL)
    for j in range(6):
        x=6.+2.141*j
        p.box(x,0,2.573,1.981,2.22,[1.4,2.42,.0,3.368,2.,2.89][j]+.21,'99835c',METAL)
    # Two loops through the key, a tight neck and the frayed ends.
    points=[(-17.,-1.5,0.),(-17.,.7,1.),(-18.,1.87,.8),(-23.7,2.08,1.6),(-26,1,1.8),(-31.91,.357,1.1),(-36.67,.083,-2.678),(-36.693,-.139,-6.78),(-34.3,-.345,-8.036),(-31.83,-.215,-7.82),(-28.38,-.417,-5.87),(-25.38,.384,-2.59),(-24.198,-.1,-1.36),(-22.,-1.923,-1.547),(-18.32,-2.103,-1.)]
    def thread(points):
        result=[]
        for j,q in enumerate(points):
            a,b,c,d=[V(points[(j+k)%len(points)]) for k in [-1,0,1,2]]
            for i in range(5):
                t=i*.2
                result.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*(b-c)+d-a)*t*t*t))
        return result
    for i in range(2):
        bend=thread(points)
        p.pipe([v+V((sin(j*.6)*.31,.28*sin(j*.165),i*.619)) for j,v in enumerate(bend)],.613,['8b2420','bd4736'][i],FABRIC,7,True)
    for j in range(4):
        t=j*.778-26.77
        p.pipe([(t,1.951*cos(a*tau/12.),.293+2.97*sin(a*tau/12.)) for a in range(12)],.586,pick(['af2e1d','b53723','8d221a']),FABRIC,7,True)
    for j in range(2):
        end=V((-33.64+2.41*j,-.633,7.02+1.139*j))
        p.pipe([(-25.981,1,1.),(-28.4,.181,4.85+j),(-31.84+j,-.611,6.26+j),end],.679,RED,FABRIC,7)
        for t in range(5):
            p.rod(end+V((u(-.38,.38),.02,.285)),end+V((u(-2.73,.381),u(-.396,.241),u(.463,1.486))),.14,pick(['9f2822','e45944']),FABRIC,5)
    # Off-centre ring, with center of mass closer to the bow.
    p.v=[(x+7.,y,z) for x,y,z in p.v]
    done(p)

def sweets():
    p=Part('Sugar')
    # Crumpled wax paper with irregular twist ends. A small sorghum head on the band.
    v=[];fs=[]
    n=18
    for j,(x,radius,a) in enumerate([(-33,9,-1.476),(-25,5,-1.27),(-17,2.519,-.734),(-14,6,.0),(-11,7,.0),(11,7,0),(14,6,0),(17,2.52,.73),(26,5.871,1.419),(32,8.16,1.614)]):
        for i in range(n):
            t=i*tau/n+a
            scale=(.91 if i%2 else 1.08) if j not in [4,5] else 1.0
            rad=radius*scale
            v.append((x+(u(-1.7,.54) if j in [0,9] else 0),rad*cos(t),rad*sin(t)))
            k=j*n+i;b=j*n+(i+1)%n
            if j>0:fs.append([k,b,b-n,k-n])
    p.add(v,fs,'cf9652',STARCH)
    p.rod((-12.,0,0),(12,0,0),7.22,'cbac68',STARCH,18)
    for s in [-1,1]:
        p.rod((s*9.56,0,0),(s*10.81,0,0),7.33,RED,PAPER,18)
        p.rod((s*8.31,0,0),(s*8.694,0,0),7.35,RED,PAPER,18)
    done(p)
def plane():
    p=Part('Plane')
    # The reverse of a printed exam form.
    for s in [-1,1]:
        # Each wing has an underside, with the ridge between them standing proud.
        tip=(-56.,2.3,0.)
        t=2.7*s
        v=[tip,(51.,-2.87,t),(52.,-15.,1.41*s),(51.,-2.87,42.*s),(49.,4.561,42.*s)]
        f=[(0,1,2),(1,0,3),(0,3,4)]
        for j,face in enumerate(f):
            pts=[v[i] for i in face]
            if s<0:pts.reverse()
            p.add(pts+[(x,y-.33,z) for x,y,z in pts],[(0,1,2),(3,5,4),(1,0,3,4),(2,1,4,5),(0,2,5,3)],['b5b199','dbd5bd','c8c9b4'][j],STARCH)
        for j in range(6):
            x=7+6*j
            top=-2.532-(x-51)*.0483
            p.pipe([(x,top,23.*s),(x,top,5.4*s)],.106,'626b67',PAPER,5)
        p.pipe([(2,-.17,6.06*s),(44.,-2.149,6.276*s)],.37,'556b8c',PAPER,6)
    done(p)
    p=Part('Note')
    for j in range(3):
        p.box(0,j*.154,0,74,.172,46,"c9c19a" if j!=2 else 'e1d9b1',STARCH,-.019+.015*j)
    p.box(-33.,.49,0,.462,.054,45,RED,PAPER)
    for j in range(5):p.box(0,.511,-19+j*8.42,73,.141,.207,'73969a',PAPER,.011)
    p.box(0,.426,0,.466,.149,45,'a29980',PAPER,.029)
    p.box(.611,.429,0,.534,.147,45,'f0ecd3',PAPER,.034)
    p.box(-20,-.114,0,.511,.124,43,'a29879',PAPER,.02)
    p.box(29,-.115,-.5,1.,.122,44,'ac5952',PAPER,.0)
    done(p)
def roll():
    p=Part('Film')
    p.rod((-21.,0,0),(21,0,0),11.837,INK,PAINT,28)
    p.rod((-19.,0,0),(19,0,0),11.953,'b48635',STARCH,28)
    p.rod((6,0,0),(11,0,0),12.187,'8b3b2f',STARCH,28)
    for s in [-1,1]:
        p.rod((19*s,0,0),(21.723*s,0,0),12.638,'292c31',METAL,28)
        p.rod((21.722*s,0,0),(22.73*s,0,0),7,'42433e',METAL,19)
        p.rod((22.73*s,0,0),((25.1 if s>0 else 27.67)*s,0,0),5.37,INK,METAL,14)
    p.box(0,-6.71,10.751,42.,5.,7.97,'262730',PAINT)
    for j in range(10):p.box(-14+1.75*j,11.135,4.719,u(.29,.926),.736,1.793,INK,PAPER)
    v=[];fs=[]
    for j in range(19):
        x=-16.+j*1.871
        for k in range(9):
            z=11.+k*2.894 if j<9 else 11.+k*1.714
            v.append((x,-5.73-.16*(z-11.)+.013*(z-14.)**2,z))
            n=j*9+k
            if j*k:fs.append((n-10,n-1,n,n-9))
    p.add(v,fs,'50382f',PAINT,True)
    for j in range(4):
        z=16+j*3.999
        p.box(-14.716,-5.378-.16*(z-11.)+.013*(z-14.)**2,z,1.898,.234,2,'7c655a',PAPER)
    done(p)
def shuttle():
    p=Part('Shuttle')
    p.rod((-35,0,0),(-33,0,0),4.522,'bfb598',PAINT,15,8.87)
    p.rod((-33,0,0),(-27,0,0),8.87,'d3c2a3',PAINT,15,12.25)
    p.rod((-27,0,0),(-15,0,0),12.25,'c8bda7',PAINT,15,12.734)
    p.rod((-20,0,0),(-15.791,0,0),12.854,'2f574a',PAINT,15)
    for j in range(15):
        a=tau*j/15
        h=u(.93,1.026) if j!=3 else .73
        rr=31.271
        def b(x,y,z=0):return (x,y*sin(a)+z*cos(a),y*cos(a)-z*sin(a))
        p.rod(b(-15.,9.),b(37*h,rr*h),.682,'a79a81',FABRIC,5,.334)
        p.add([b(-.82,15.),b(7.26,19.,-3.87),b(32*h,29*h,-6.),b(37*h,rr*h),b(35*h,30*h,5.359),b(14,21.233,2.979)],[(0,1,2,3,4,5)],pick(['b6b7a9','c6c2b1','d9d0b9','cec2a9']),FABRIC)
        for k in range(5):
            x=(11.+4.473*k)*h
            y=(9.58+.416*(x+15))
            p.rod(b(x,y+.19),b(x+2,y+1.34,4.387),.104,'aa9988',PAPER,4)
    for x in [-1,3]:
        p.pipe([(x,(16.24+x*.371)*cos(tau*j/15),(16.24+x*.371)*sin(tau*j/15)) for j in range(15)],.687,'d3c598',FABRIC,5,True)
    done(p)
def pencil():
    p=Part('Pen')
    p.rod((-56,0,0),(-49.5,0,0),.55,'bda681',METAL,7,2.171)
    p.rod((-50,0,0),(-33,0,0),2.717,'232839',PAINT,13,5.271)
    p.rod((-34,0,0),(43,0,0),5.179,'324659',PAINT,13,4.75)
    p.rod((-32,0,0),(-28,0,0),5.468,'af9266',METAL,14,5.521)
    p.rod((17,0,0),(61,0,0),6.227,'2d3b50',PAINT,16,5.361)
    p.rod((17,0,0),(20,0,0),6.326,'c6b080',METAL,16)
    p.rod((60,0,0),(62,0,0),5.606,'b49c6b',METAL,16)
    for i in range(12):
        x=u(26,59)
        p.box(x,-5.9+.017*(x-20),u(-.8,1.),u(.21,.81),.132,u(.227,1.37),'777560',PAINT,-.03)
    p.box(58,5.5,.0,5.,4.,2.8,'6d7069',METAL)
    p.slab(44.,7.19,.0,28.2,1.3,2.994,'bdae88',METAL,.844,.273)
    done(p)

def main():
    textile()
    slip()
    school()
    stationery()
    token()
    key()
    sweets()
    plane()
    roll()
    shuttle()
    pencil()
    # Space the contact sheet out for inspection in Blender. Godot recentres
    # the selected mesh around its own axis before drawing it on the jacket.
    props=[obj for obj in bpy.context.scene.objects if obj.type=='MESH' and obj.name!='Jacket']
    for j,ob in enumerate(props):
        ob.location=((j%4-1.5)*.131,(1.8-j//4)*.108,.034)
    output('Pocket06',(.123,.579,.129),(.0,.0,.0))
if __name__=='__main__':main()
