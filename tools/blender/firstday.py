"""Autumn objects. The broken schoolbag, loose drawing, noticeboard and winter fruit.
All placed for inspection in Blender. Runtime anchors on the strap, corner and heater.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
# Cross-sections perpendicular to X. A broad gusset on one side and a collapsed zip at the top.
def schoolbag(name,body,welt,loc,hero=False):
    p=Part(name)
    def shell(pts,c,n):
        v=[];fs=[]
        for x,cy,ry,rz in pts:
            for i in range(n):
                def squircle(v):return abs(v)**.62*(1 if v>=0 else -1)
                a=tau*i/n
                u=squircle(cos(a))
                z=squircle(sin(a))
                v.append((x+.004*cos(a*3),cy+ry*u,rz*z*(1.-.11*u)))
        for i in range(len(pts)-1):
            for j in range(n):
                k=i*n+j
                h=i*n+(j+1)%n
                fs.append((k,h,h+n,k+n))
        fs+=[tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))]
        p.add(v,fs,c,FABRIC,True)
        return v
    n=28 if hero else 12
    rings=[(.019,-.27,.18,.128),(.034,-.271,.201,.143),(.078,-.269,.213,.156),(.131,-.284,.19,.146),(.152,-.285,.17,.124)]
    edge=shell(rings,body,n)
    for s in [-1,1]:
        if hero:
            p.pipe([(.027,-.119,s*.066),(.009,-.108,s*.097),(.003,-.158,s*.125),(.004,-.329,s*.136),(.023,-.4,s*.138),(.062,-.422,s*.134)],.011,welt,FABRIC,7)
    p.pipe([(.055,-.109,-.063),(.016,-.026,-.022),(.005,-.003,-.012),(.005,.003,.008),(.019,-.019,.033),(.061,-.108,.06)],.008,body,FABRIC,n=6)
    p.pipe(edge[n*2:n*3],.0032,'252b33',FABRIC,5,True)
    if hero:
        p.pipe(edge[n*3:n*4],.0027,welt,FABRIC,5,True)
        for i in range(9):
            p.box(.078,edge[2*n+i][1]+.001,edge[2*n+i][2],.009,.002,.004,'979b93',METAL)
        p.rod((.082,-.105,.104),(.086,-.15,.117),.004,'929787')
        p.slab(.087,-.163,.123,.011,.023,.01,'4e5755',METAL,.004,.001)
    shell([(.135,-.345,.093,.125),(.164,-.342,.098,.122),(.191,-.347,.08,.104)],'444e5e' if hero else welt,n)
    p.box(.193,-.298,0,.006,.014,.189,welt,FABRIC)
    p.box(.193,-.313,0,.005,.004,.186,'b7b29a',FABRIC)
    if hero:
        p.slab(.154,-.194,0,.074,.006,.106,'cfc3a0',FABRIC,.009,.001,(0,0,-pi/2),2)
        p.slab(.158,-.194,0,.063,.004,.094,'713b33',FABRIC,.009,.001,(0,0,-pi/2),2)
        p.rod((.16,-.192,.001),(.162,-.192,.001),.023,'e2c77d',sides=16)
        p.rod((.162,-.192,-.007),(.164,-.192,-.007),.018,'683e37',sides=12)
        for i in range(7):
            p.box(.196,-.389,-.066+i*.011,.001,.009,.007,'a89e88',FABRIC)
        p.box(.084,-.478,-.046,.065,.008,.138,'212833',FABRIC)
        for i in range(5):
            p.pipe([(.116,-.469,-.012-i*.021),(.105,-.481,-.021-i*.021),(.085,-.488,-.015-i*.021)],.0014,'b6b9b6',FABRIC,4)
        p.slab(.123,-.351,-.145,.069,.112,.037,'354654',FABRIC,.011,.003)
        p.rod((.115,-.342,-.146),(.115,-.251,-.146),.025,'69969b',sides=12)
        p.rod((.115,-.251,-.146),(.115,-.218,-.146),.026,'beb394',sides=12)
        p.rod((.115,-.219,-.146),(.115,-.214,-.146),.019,'487575',sides=12)
        p.pipe([(.178,-.27,-.073),(.19,-.284,-.08),(.199,-.31,-.082),(.207,-.319,-.089)],.003,'c8b996',METAL,6)
        p.rod((.208,-.322,-.089),(.209,-.352,-.09),.006,'a1442d',FABRIC,sides=7,r2=.003)
    p.finish(loc)
schoolbag('BrokenStrap','2c4152','8a9b93',(-.6,.664,-.21),True)
schoolbag('RedBag','653b41','936152',(-.6,.664,.175))
schoolbag('OliveBag','3e5348','60746b',(-.6,.664,.545))

def blank(p,w,h,c,depth,ruled=False):
    # Slightly curled corners and dog-ear, flat writing field.
    x=w*.5;y=h*.5
    p.add([(-x,-y,0),(x-.021,-y,0),(x,-y+.023,0),(x,y,0),(-x,y,0)],[(0,1,2,3,4)],c,PAPER)
    if depth:
        p.add([(x-.021,-y,0),(x,-y+.023,0),(x-.006,-y+.006,depth)],[(0,2,1)],'e6d3a3',PAPER)
    if ruled:
        for i in range(17):
            p.box(0,-y+.033+i*(h-.11)/16,.0005,w-.038,.00085,.0004,'c08b6c',PAPER)
        p.box(0,y-.067,.0005,w-.035,.003,.0004,'b65d50',PAPER)
        p.box(-x+.036,-.019,.0007,.001,h-.101,.0003,'c5876c',PAPER)
p=Part('DrawingPaper')
blank(p,.296,.208,'e8dfc2',.008)
for i in range(13):
    p.box(-.14,-.089+i*.0149,.0004,.004,.006,.0006,'98896d',PAPER)
    p.box(-.147,-.089+i*.0149,.0004,.002,.006,.0005,'b8ab92',PAPER)
p.box(-.131,0,.0005,.0007,.203,.0003,'baa989',PAPER)
p.finish((.07,.54,.2))
p=Part('CanteenEssay')
blank(p,.412,.508,'e5daba',.025,True)
for s in [-1,1]:
    p.rod((.166*s,.239,0),(.166*s,.239,.012),.01,'5e4730',sides=10,r2=.007)
    p.rod((.166*s,.239,.011),(.166*s,.239,.017),.008,'a82c21',sides=10)
p.add([(-.204,-.125,.001),(-.17,-.155,.001),(-.202,-.185,.019)],[(0,1,2)],'e6d3a9',PAPER)
p.finish((.045,.451,-.352))
p=Part('LiftingPage')
p.start((-.151,-.235,0))
blank(p,.358,.518,'e7d8b6',.019,True)
for k in range(12):
    for i in range(7 if k%5 else 5):
        p.box(-.108+i*.038,.157-k*.025,.00084,.021+.011*cos(i*k),.004,.0006,'887a62',PAPER)
p.rod((.151,.235,.001),(.151,.235,.013),.01,'7a4731',sides=10)
p.rod((.151,.235,.011),(.151,.235,.021),.01,'a82c22',sides=10)
p.finish((.734,.687,-.321))

def grid(p,s,t,point,c,flip=False):
    v=[point(j/s,i/t) for i in range(t+1) for j in range(s+1)]
    f=[]
    for i in range(t):
        for j in range(s):
            a=i*(s+1)+j
            face=(a,a+1,a+s+2,a+s+1)
            f.append(tuple(reversed(face)) if flip else face)
    p.add(v,f,c,PAPER,True)
p=Part("Mandarin")
def rind(u,v):
    a=tau*u
    t=pi*(v-.5)
    r=cos(t)*.047*(1.+.023*cos(11.*a)+.04*sin(2.*t))
    return (cos(a)*r,.041+.041*sin(t)-.0026*(abs(sin(t))**12),sin(a)*r)
grid(p,33,14,rind,"e9801f",True)
p.rod((0,.078,0),(-.003,.084,.001),.007,'586431',sides=6,r2=.0022)
p.add([(0,.08,0),(-.018,.092,-.009),(-.036,.089,-.026),(-.015,.087,-.021),(-.012,.09,-.013)],
      [(0,1,4),(1,2,4),(2,3,4),(3,0,4)],'556734',FOLIAGE)
p.finish((.27,0,.16))

p=Part("CitrusHalf")
for j in range(5):
    def juice(u,v):
        a=(u*.95+j)*tau/10
        t=pi*(v-.5)
        r=.041*cos(t)
        return (.98*cos(a)*r,.036+.0347*sin(t),sin(a)*r)
    grid(p,5,9,juice,'fa9d34' if j%2 else 'ffab48',True)
    for s in [0,1]:
        grid(p,1,9,lambda u,v:(juice(s,v)[0]*u,juice(s,v)[1],juice(s,v)[2]*u),'f3b566',s==1)
        p.pipe([juice(s,i/9) for i in range(10)],.00095,'ffdf97',PAPER,4)
    if j in [0,4]:
        for i in range(-2,3):
            a=(.95 if j==4 else 0.)*tau/10+j*tau/10
            p.rod((0,.036,0),(.034*cos(i*.51)*cos(a),.036+.032*sin(i*.51),.034*cos(i*.51)*sin(a)),.00065,'ffe0a9',PAPER,4)
p.finish((.27,0,.34))

p=Part("OrangeRind")
for i in range(6):
    def strip(u,v):
        t=v*pi*.95
        a=tau*(i+.84*u+.023*sin(5*t+i))/6
        r=.005+v*.081
        y=.012+.0035*cos(a*2.)-.011*sin(t)+.009*sin(i+1)*v*v
        return (cos(a)*r,y+.008*v*(2.*u-1.)**2,sin(a)*r)
    grid(p,4,6,strip,'ead8a4')
    grid(p,4,6,lambda u,v:V(strip(u,v))-V((0,.004,0)),'e0751a',True)
    p.pipe([V(strip(0.,j/6))-V((0,.002,0)) for j in range(7)],.0023,'f8932c',PAPER,4)
    p.pipe([V(strip(j/4,1.))-V((0,.002,0)) for j in range(5)],.0026,'d77927',PAPER,4)
p.finish((.25,0,.53))
output("FirstDay06",(1.55,1.32,1.69),(0,.393,0))
