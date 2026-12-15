"""Small FM receiver from the classroom listening tests.
The UI uses the same control centres. The front surface is z=0.
"""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rand=Random(710)
u=rand.uniform
pick=rand.choice
S=.00025
def v(x,y,z=0):return (x*S,-y*S,z*S)
def face(p,x,y,z,w,h,d,c,r=4.,kind=PAINT,b=1.4,a=0):
    p.slab(*v(x,y,z),w*S,d*S,h*S,c,kind,r*S,b*S,(pi*.5,0,a),steps=6 if r>10 else 3)
def mark(p,x,y,z,w,h,d,c,kind=PAINT,a=0):
    p.box(*v(x,y,z),w*S,h*S,d*S,c,kind,(0,0,a))
def disc(p,x,y,z,r,c,h=2.,tag=PAINT,r2=None,n=56):
    p.rod(v(x,y,z),v(x,y,z+h),r*S,c,tag,n,r2*S if r2 else r*S)
def horizontal(p,x,y,z,a,b,w,c,tag=PAINT,r=.75):
    face(p,x,y,z,a,b,w,c,r,tag,.35)
    for i in range(int(a/27)):
        xj=x+u(-a*.452,a*.449)
        mark(p,xj,y+u(-.37,.24),z+w*.5+.072,u(1,a*.047),u(.11,.34),.11,pick(['696b60','bcac87','c0b9a3']),tag)
cream='bfb79f'; grey='596058'; brown='847057'; ink='21292a'
deep='152426'; tin='737669'; warm='d2b479'; russet='9b4434'
def casing():
    p=Part('TuningCase')
    face(p,0,3,-109,798,445,79,'424740',33,b=14.)
    face(p,0,.7,-76,802,448,8,'242c2b',36,b=2.5)
    face(p,0,.1,-67.,806,453,8,'99937d',36,METAL,2.)
    face(p,0,0,-62.,806,452,5,'484e42',35,b=1.)
    face(p,0,0,-27.,803,447,65,'8c9078',35,b=9.)
    face(p,0,0,-22.,798,443,59,cream,32,b=6.)
    for y in [-207,209]:horizontal(p,0,y,8,724,2.3,1.7,'7d7a6b')
    face(p,0,-86.,10.,712,143,14,'7e765f',13,METAL,3.)
    face(p,0,-86.,13.,704,138,11,'40423a',12,b=3.)
    face(p,0,-86.,15.,693,127,8,ink,10,b=2.)
    face(p,0,-86.,17.,680,117,5,deep,8,b=1.)
    for sx in [-1,1]:
        for sy in [-1,1]:
            x=371*sx
            y=190*sy
            disc(p,x,y,7.4,8.56,'8e866e',1.6)
            disc(p,x,y,9,6.47,'3b433e',.9)
            disc(p,x,y,10.,4.91,'838172',2.1,METAL,r2=4.38,n=16)
            a=u(0,1.57)
            for angle in [a,a+pi*.5]:mark(p,x,y,12.5,7.3,1.42,1,'343931',METAL,angle)
    for j in range(81):
        x=-320+j*8
        h=6.8 if j%5 else 17.
        mark(p,x,-39.-.5*h,20.4,1.36 if j%5 else 2.01,h,1.3,'c8b991',PAPER)
    for j in [786,834,888,937,986,1042]:
        x=(j-760)*2-320
        disc(p,x,-58,20.1,2.45,'cb804d',1.64,PAPER,n=13)
    # Metal pickup scale and the upper retaining wire.
    for y in [-128,-33]:
        horizontal(p,0,y,20.5,648,1.15,1.93,'716b58')
    p.rod(v(-326,-92,20.1),v(325,-92,20.1),.3*S,'455350',METAL)
    disc(p,320,-182,7.,10.,'675941',4.,PAINT)
    disc(p,320,-182,10.,7.13,'512f24',3.4,METAL,5.78)
    p.finish()
    p=Part('EyeLight')
    disc(p,0,0,12.,5.3,'eaa14a',2.1,LAMP,r2=4.9,n=18)
    p.finish(v(320,-182))
    p=Part('Needle')
    mark(p,0,-58,24.3,2.41,43.,3.,'e06536',LAMP)
    p.add([v(-7,-33,25),v(7,-33,25),v(0,-44,25)],[(0,1,2)],'ea6636',LAMP)
    p.finish()
def speaker():
    p=Part('Netting')
    face(p,-192,86.,9.,321,179,7.,'99967f',17)
    face(p,-192,86.,11.,316,174,6.,'555d54',15)
    face(p,-192,86.,13.,311,169,4.,'232c2b',13)
    for i in range(84):
        x=-337.921+i*3.462
        mark(p,x,85.,15.,.749,156,1.14,'4a514c',FABRIC)
    for i in range(13):
        y=10+i*12.56
        edge=max(0.,abs(6-i)-4)
        col=pick(['818675','787d70','898e7b'])
        horizontal(p,-191.65,y,19.,312.-5*edge,6.9,9.7,col,METAL,2.)
        mark(p,-191.66,y-2.341,24.,307.-5*edge,.62,1.47,'aea48c',METAL)
    for j in [0,1,2]:
        x=-337+j*26.
        mark(p,x,183,8.43,22,4.48,1.5,['9f483a','bd8945','677a69'][j])
    for j in range(242):
        x=u(-386,375)
        y=pick([u(192,203),u(-209,-192),u(-15,-7)])
        mark(p,x,y,8.,u(.842,7.5),u(.273,.844),.684,pick(['9b977e','988e77','cec5ab','c3b99e']),PAINT,u(-.57,.406))
    # A thumb-worn patch between the two knobs. No printed image files.
    for i in range(80):
        a=u(-1.8,.4)
        r=u(89.,107.)
        mark(p,253-r*cos(a),72-r*sin(a),7.92,u(1.,6.4),u(.51,1.246),.61,pick(['96957c','aca084','b69d83']),PAINT,-a)
    p.finish()
def controls():
    p=Part('RockSwitch')
    face(p,52,35,8.,99.,29.,7.,'7e7764',6)
    face(p,52,35,12.,95.,24.,7.,'383b32',5)
    for j in range(23):
        mark(p,10+3.91*j,35,15.9,1.33,18.95,.73,'4d5244')
    for x,y,r in [(51,110,36.),(257,76,69.)]:
        disc(p,x,y,7.,r+9.,'777769',3.)
        disc(p,x,y,9.,r+5.,'333b37',8.,METAL,r+5.)
        count=36 if r>40 else 11
        for i in range(count):
            a=i*tau/count if r>40 else -3.93+i*.47124
            l=r*1.203+3.
            z=8.48
            mark(p,x+cos(a)*l,y+sin(a)*l,z,7.89 if r>40 and i%3==0 else 4.68,1.88,1.82,'595440' if i else '91432a',PAINT,-a)
    p.finish()
    p=Part('SwitchTab')
    face(p,0,0,22.,41,25,13.,'784832',5,b=2.)
    face(p,0,0,30.,39.,24.,7.,'bb683e',4,b=2.)
    for j in range(6):
        mark(p,(j-2.5)*5.,0,34.,1.4,17,1.94,'763e2a')
    p.finish(v(31,35))
    for name,x,y,r in [('Selector',257,76,69.),('Loudness',51,110,36.)]:
        p=Part(name)
        disc(p,0,0,10.,r+3.,'343732',19.,PAINT,r+2)
        disc(p,0,0,27.,r+1.,'999485',6.,METAL,r)
        for j in range(45 if r>40 else 27):
            a=tau*j/(45 if r>40 else 27)
            mark(p,r*cos(a),r*sin(a),31.3,3.2,2.208,10.,'6d675c',PAINT,-a)
        disc(p,0,0,33.,r-3.,'3f443f',11.,PAINT,r-5.)
        disc(p,0,0,44.,r-8.,'666e65',3.,PAINT,r-8.9)
        disc(p,0,0,46.,r-11.,'494e48',5.,PAINT,r-12.)
        if r>40:
            for j in range(10):
                a=j*tau/10.
                disc(p,36*cos(a),36*sin(a),50.8,7.4,'303532',1.,PAINT,n=13)
            disc(p,0,0,50,16,'807862',6.,METAL,13.)
            disc(p,0,0,56,12.5,'999681',2.,METAL,12.)
        mark(p,r*.716,0.,53.2,r*.474,5.5,3.,'df9b5b',PAPER)
        p.finish(v(x,y))
def cable():
    p=Part('Retractable')
    p.rod(v(175,-208,-90),v(175,-246,-90),16*S,'6e6d60',METAL,19)
    p.rod(v(175,-236,-101),v(175,-236,-74),13*S,'60594d',METAL,21)
    for j in range(4):
        n=7.-1.27*j
        x=177+j*32.
        y=-239.-j*104.
        p.rod(v(x,y,-88),v(x+34,y-109,-88),n*S,'999e8f',METAL,11)
        p.rod(v(x+32,y-101,-88),v(x+34,y-109,-88),(n+.81)*S,'3f4744',METAL,12)
    p.rod(v(-296,-218,-42),v(-296,-229,-42),22*S,'92856d',METAL,18)
    p.rod(v(-296,-228,-42),v(-296,-268,-42),15*S,'252c2b',PAINT,18)
    for j in range(6):
        p.rod(v(-296,-268+j*6,-42),v(-296,-271+j*6,-42),16*S,'363c35',PAINT,16)
    p.pipe([v(-296-124*sin(t*pi*.886)+58*sin(t*pi*2.45),-265-432*t,-43.-23*t) for t in [j/84 for j in range(85)]],5*S,'222826',FABRIC,10)
    p.finish()
casing()
speaker()
controls()
cable()
output("Receiver06",(-.03,.101,.28),(0.,.034,0.))
