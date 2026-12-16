"""An older bridge, the rock maze and the courtyard on market day.
The flat in the river valley and the temple court share a ten-metre
ramp. World axes are Godot's metres as in scripts/world/stone_path.gd.
"""
from pathlib import Path
import sys
from random import Random
from math import sqrt, exp
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import blade, oval
from hillside import quilt, distant
from town_strip import sack, bowl, moon
from winter_room import glaze, ring

rng=Random(940523)
u=rng.uniform
pick=rng.choice
rust='854833'
vermilion='9d4031'
gold='c69253'
raw='c9a46e'
earth=['b7a17d','aa9571','b39e7e','af9a7b','b69f7b']
roof=['464641','4d4d44','525047','474947']
red=['a84a39','833b31','9b3427','984e38']
ash=['b4aa8f','a59c86','9d9782','9d8c79']
grey=['827769','8a806d','827c70','70715f']
bark=['524433','4a4231','594736']
leaf=['6e7e46','829055','54613c','717d3f','6a8248','96a85b','435940']
# Keep these stand-alone objects as the source of the capsule bounds.
ROCKS=[
    (-4.74,9.17,1.51,1.71,1.02),(-2.61,8.38,.99,1.27,1.25),
    (-1.932,5.53,1.12,1.576,1.07),(-4.336,4.52,.82,.902,1.065),
    (-5.985,5.219,.91,1.632,1.324),(-5.543,1.97,1.031,1.106,.827),
    (-2.324,1.624,1.343,1.227,1.101),(-4.026,-1.089,1.213,1.466,.889),
    (-1.56,-1.396,.776,.704,.854),(2.116,8.535,1.064,1.343,1.357),
    (4.885,8.177,.952,.889,.853),(6.688,6.876,1.118,1.611,1.017),
    (5.736,3.079,1.009,.916,1.04),(2.229,-.224,1.028,1.006,.716),
    (5.632,-1.006,1.165,1.937,.935),(7.846,-1.566,1.086,1.421,.751)]
Y=2.7

def level(z):
    return max(.0,min(1.,(-z-2)/10))*Y

def column(p,x,y,z,r,h,tone,mat=WOOD,k=11,cap=None):
    p.rod((x,y,z),(x,y+h,z),r,tone,mat,k,cap)

def shadow(p,x,y,z,rx,rz,c='78654e'):
    pts=[(x+rx*sin(i*pi/8),y,z+rz*cos(i*pi/8)) for i in range(16)]
    p.add(pts,[tuple(range(16))],c,ROAD)

def boulder(p,x,y,z,w,h,d,fine=False):
    p.start((x,y,z),u(-.18,.18))
    n=10 if fine else 7
    rings=[(.116,-.314),(.96,-.061),(1.,.323),(.887,.738),(.471,.974),(.01,1.026)]
    cols=pick([ash,grey,grey])
    a0=u(-.29,.26)
    pts=[]
    edges=[u(.82,1.053) for i in range(n)]
    for k,(r,t) in enumerate(rings):
        top=[]
        for i in range(n):
            a=tau*i/n+a0+.096*(k%2)
            b=r*edges[i]*u(.943,1.047)
            top.append((w*sin(a)*b+h*.071*t,h*(t+u(-.054,.054)),d*cos(a)*b))
        if k>0:
            for j in range(n):
                e=(j+1)%n
                p.add([bottom[j],bottom[e],top[e],top[j]],[(0,1,2),(0,2,3)],pick(cols if k<4 else ash),ROAD)
        bottom=top
        pts.append(top)
    p.add(bottom,[tuple(range(n))],pick(ash),ROAD)
    if fine:
        for i in range(12):
            a=u(-.088,6.19)
            r=u(.18,.519)
            oval(p,(r*w*cos(a)+h*.072,h*u(.962,1.015),r*d*sin(a)),(.103,.018,.129),pick(['828254','8b8954','a8a077']),ROAD,n=6,h=3,rough=.25,smooth=False)
    p.start()

def banks():
    distant()
    p=Part("PathUp")
    rows=[]
    for j in range(-15,38):
        z=-j
        row=[]
        for i in range(-7,14):
            x=i if i!=-7 else -6.54
            far=max(0,abs(x)-5)*(.13 if x>0 else 0.)
            y=level(z)+far*max(0.,min(1.,(-z-2)*.27))*max(0.,min(1.,(z+12)*.26))
            row.append((x+u(-.14,.14),y+u(-.013,-.003),z))
        rows.append(row)
    quilt(p,rows,earth)
    # Loose treads half swallowed by summer grass.
    for i in range(24):
        z=-2.15-i*.419
        x=.379*sin(i*.302)
        p.slab(x,level(z)-.058,z,u(2.388,3.316),.113,.307,pick(ash),ROAD,.058,.019,(.204,u(-.044,.044),u(-.006,.011)))
    for i in range(645):
        x=u(-6.41,8.33)
        z=u(-12.,10.77)
        a=u(0,tau)
        s=u(.031,.174)
        if -12.<z<-2. and abs(x)<1.673:continue
        p.add([(x,level(z)+.003,z),(x+s*cos(a),level(z)-.014,z+s*sin(a)),(x-s*sin(a),level(z)+.006,z+s*cos(a))],[(0,2,1)],pick(['988763','bfab84','bdae8f','c9b38d']),ROAD)
    for j in range(59):
        z=14-j*.811
        p.box(-6.436,level(z)-.415,z,.553,.812+u(.0,.123),.81,pick(grey),WALL,u(-.182,.182))
    p.box(-9.826,-.343,-7.86,6.72,.114,54.45,'618385',ROAD)
    for i in range(173):
        z=u(-23,16)
        p.box(u(-12.31,-6.65),-.282,z,.016,.011,u(.104,.973),pick(['a8b9a5','9baa94','748b82','97a38c']),PAINT,u(-.092,.176))
    p.box(-23,.868,-5.,20.66,2.749,47.55,'988461',WALL)
    p.box(18.84,.808,-3.,14.77,2.637,48.,'857854',WALL)
    for j in range(87):
        x=pick([-1,1])
        z=u(-36.,21.)
        boulder(p,(-13.1 if x<0 else 11.9)+u(-1.,1.),-.62,z,u(.88,2.18),u(1.71,3.14)+level(z),u(.7,2.949))
    for j in range(45):
        x=u(-12.5,-6.81)
        z=u(-18,16)
        if z<-.5:x-=.468
        r=u(.17,.78)
        boulder(p,x,-.51,z,r,u(.278,.737),r*1.4)
    for j in range(29):
        boulder(p,-11+j*.981,-.419,12.81+u(-.28,.653),u(.561,1.454),u(.89,2.36),u(.521,1.318))
    p.finish()
    for j,(x,z,w,h,d) in enumerate(ROCKS):
        p=Part("OldStone%02d"%j)
        boulder(p,.0,.0,.0,w,h,d,True)
        p.finish((x,0,z))

def steel():
    p=Part("UnderTheRail")
    # The old road on two piers. Feet, baskets and elbows hang over the edge.
    p.box(-1.04,3.979,4.813,31.714,.219,3.432,'aca190',ROAD)
    for j in range(4):
        p.box(-1.0,3.729,3.389+.874*j,30.996,.479,.193,'5b493c',METAL)
    for x in [-15.23,-3.587,7.949,14.62]:
        for i in range(2):
            z=3.819+i*1.987
            p.box(x,1.393,z,.627,4.314,.715,'938775',WALL)
            for j in range(7):
                p.box(x,1.343+u(-1.27,1.497),z,.633,u(.016,.15),.724,pick(grey),WALL)
        p.box(x,3.367,4.787,.873,.37,3.617,'9d927f',WALL)
    for s in [-1,1]:
        z=4.813+s*1.625
        for j in range(29):
            x=-15.817+j*1.065
            p.box(x,4.278,z,.053,.631,.063,'534941',METAL)
            p.box(x,4.023,z,.164,.139,.153,'784a3a',METAL)
            if j%3==0:
                p.box(x,3.797,z,.123,.262,.118,'725040',METAL)
            if j>=28:continue
            for h in [4.205,4.562]:
                p.rod((x,h,z),(x+1.069,h,z),.029,'4a4942',METAL,7)
        p.box(-1.,3.962,z+.092*s,30.439,.063,.075,'864f37',METAL)
    for j in range(26):
        p.box(-15.041+j*1.117,3.643,4.862,.103,.221,3.214,pick(bark),WOOD)
    # A long length of twisted cloth caught between the piers.
    for j in range(2):
        way=[]
        for i in range(33):
            k=i/32
            way.append((-3.571+11.52*k,3.421-(.511+j*.196)*sin(k*pi),3.232+.169*j))
        p.pipe(way,.016 if j==0 else .01,'534430',METAL,6)
    # Short cloth tabs; the same coarse red knot turns up on a basket.
    for i in range(11):
        x=-3.49+i*.091
        p.pipe([(x,3.406-.074*i*.18,3.225),(x+.013,3.264-.068*i*.22,3.227),(x+.046,3.221-u(.1,.48),3.173)],.027,pick(red+[raw]),FABRIC,4)
    p.finish()

def roof_tiles(p,bx,by,bz,w,d,angle=.0):
    p.start((bx,by,bz),angle)
    p.box(0,-.121,0,w+.131,.296,d-.244,'64432b',WOOD)
    for s in [-1,1]:
        p.box(0,-.339,s*(d*.5-.094),w,.161,.193,'6e3922',WOOD)
        p.box(0,-.376,s*(d*.5-.011),w,.045,.068,'bc8a4a',WOOD)
        n=int(w/.196)
        for k in range(n+1):
            x=(k/n-.5)*w
            rise=max(0,abs(x)-w*.297)**2*1.12/(w*.63)
            pts=[(x,.022+rise,s*d*.5),(x,.196+rise*.61,s*d*.365),(x,.524+rise*.28,s*d*.183),(x,d*.207,.037*s)]
            p.pipe(pts,.115,pick(roof),ROAD,7)
            p.rod((x,-.201+rise,s*(d*.5-.416)),(x,.009+rise,s*(d*.5+.016)),.076,'6f513a',WOOD,7)
            p.rod((x,.029+rise,s*(d*.5-.009)),(x,.029+rise,s*(d*.5+.056)),.079,'9c8362',ROAD,8)
        for i in range(3):
            p.box(0,d*.204+i*.144,.0,w+.156,.167,.526-.094*i,'464e4b',ROAD)
        x=s*w*.5
        p.pipe([(x-.228*s,d*.207,.0),(x+.206*s,d*.208+.386,.0),(x+.312*s,d*.208+.704,.0),(x+.193*s,d*.208+.853,.0)],
               [.299,.277,.148,.056],'4d4c43',ROAD,7)
    p.start()

def lintel(p,x,y,z):
    column(p,x,y,z,.158,3.178,vermilion,WOOD,14,.141)
    glaze(p,x,y,z,[(0,.245),(.13,.248),(.172,.192),(.254,.216),(.314,.178)],'908774',ROAD,12)
    for j in range(4):
        p.box(x,y+2.476+j*.19,z,.322+j*.24,.173,.428+j*.258,pick(['435d51','5c3c25','92502a']),WOOD)
        p.box(x,y+2.582+j*.19,z,.34+j*.225,.023,.449+j*.27,'c79955',WOOD)
    for s in [-1,1]:
        for j in range(2):
            p.rod((x+s*.089,y+2.261+j*.247,z),(x+s*(.856+.177*j),y+2.97,z),.078,'86432c',WOOD,6,.052)

def lantern(p,x,y,z,s):
    column(p,x,y+.248*s,z,.009*s,.511*s,'573828',WOOD,5)
    glaze(p,x,y,z,[(-.276*s,.147*s),(-.211*s,.244*s),(0,.303*s),(.179*s,.257*s),(.267*s,.138*s)],'b4422b',PAPER,22)
    for i in range(12):
        a=tau*i/12
        p.pipe([(x+cos(a)*r*s,y+h*s,z+sin(a)*r*s) for h,r in [(-.249,.181),(-.12,.277),(0,.307),(.169,.264),(.251,.159)]],.0048*s,'c25c35',WOOD,4)
    for i in [-1,1]:ring(p,x,y+.259*s*i,z,.159*s,'ca8f4e',.017*s,METAL,15)
    for j in range(13):
        column(p,x+u(-.067,.067)*s,y-.562*s,z+u(-.067,.067)*s,.011*s,u(.252,.306)*s,pick(red),FABRIC,4)

def enclosure():
    p=Part('RedGate')
    for j in range(16):
        for k in range(12):
            z=-12.9-j*.72
            x=(k-5.5)*1.148
            p.box(x,Y-.064,z,1.133,.125,.703,pick(['9c927e','998b75','a59a86','ad9e85']),ROAD)
    # A sunken threshold can be stepped over even when looking straight up.
    p.box(.0,Y+.037,-12.871,4.087,.078,.275,'76502e',WOOD)
    for s in [-1,1]:
        p.box(5.232*s,Y+.972,-12.793,6.382,2.047,.461,pick(red),WALL)
        p.box(5.232*s,Y+2.039,-12.793,6.513,.144,.643,'535849',ROAD)
        p.box(5.232*s,Y+.214,-12.731,6.393,.447,.557,'6c655c',WALL)
        p.box(6.588*s,Y+1.205,-18.529,.337,2.479,11.338,'995342',WALL)
        p.box(6.588*s,Y+2.483,-18.529,.572,.177,11.567,'4c5549',WALL)
        for j in range(36):
            p.box(6.588*s,Y+2.62,-23.834+j*.298,.661,.124,.194,pick(roof),ROAD)
        for j in range(24):
            x=s*u(2.168,8.33)
            p.box(x,Y+u(.396,1.866),-12.559,u(.11,.47),u(.021,.095),.012,pick(['994833','955238','994333','a0523c']),WALL)
        lintel(p,2.029*s,Y,-12.847)
        p.start((s*1.984,Y,-12.874),-s*1.352)
        for j in range(8):p.box(-s*(.107+j*.211),1.367,.0,.202,2.668,.121,pick(['702b22','813020','73362a']),WOOD)
        for y in [.247,1.272,2.419]:
            p.box(-s*.84,y,-.093,1.679,.077,.164,'814534',WOOD)
            for j in range(5):oval(p,(-s*(.178+.303*j),y,.067),(.043,.043,.025),'c3944c',METAL,n=7,h=3)
        p.start()
        lantern(p,1.491*s,Y+2.16,-13.839,.849)
        lantern(p,1.488*s,Y+2.196,-11.752,.848)
    p.box(0,Y+2.778,-12.832,4.44,.491,.493,'7e3021',WOOD)
    p.box(0,Y+2.971,-12.515,2.381,.664,.121,'3d3c30',WOOD)
    for s in [-1,1]:p.box(0,Y+2.97+s*.28,-12.446,2.28,.03,.021,'bd8e43',METAL)
    roof_tiles(p,0,Y+3.391,-12.812,5.99,3.04)
    p.finish()
    p=Part('SummerHall')
    p.box(0,Y+.116,-25.446,14.043,.264,6.752,'776e61',ROAD)
    p.box(0,Y+.307,-25.846,13.931,.161,6.692,'97856c',ROAD)
    p.box(0,Y+1.92,-28.294,13.811,3.732,.281,'7f3529',WALL)
    for side in [-1,1]:
        p.box(6.62*side,Y+2.087,-25.362,.32,3.421,5.867,'903928',WALL)
        p.box(4.743*side,Y+2.211,-23.561,3.921,3.612,.264,'55392d',WOOD)
        for j in range(13):
            x=side*(2.98+j*.266)
            p.box(x,Y+2.197,-23.374,.075,3.418,.157,'946241',WOOD)
        for j in range(7):
            p.box(4.733*side,Y+1.276+j*.319,-23.306,3.967,.041,.072,'855135',WOOD)
    for j in range(-3,4):
        if j==0:continue
        x=j*2.123
        lintel(p,x,Y+.33,-22.86)
        lantern(p,x-.672 if j>0 else x+.672,Y+2.743,-22.388,.895)
    p.box(0,Y+3.478,-22.897,13.383,.352,.451,'974f30',WOOD)
    p.box(0,Y+3.565,-22.614,2.556,.609,.211,'3c392a',WOOD)
    roof_tiles(p,.0,Y+3.959,-25.342,15.213,7.127)
    # Silhouette beyond the three yellow cushions. The top of the
    # gilded head is hidden by the beam at the child's height.
    p.box(0,Y+.6,-26.435,4.728,.571,2.088,'563627',WOOD)
    for i in [-1,0,1]:
        x=i*1.445
        y=Y+1.453 if i==0 else Y+1.159
        for a,b in [(.18,.78),(.35,.67),(.46,.694)]:column(p,x,y-.623+a,-26.447,b,.124,'926136',WOOD,16)
        oval(p,(x,y,-26.447),(.743,.411,.536),'a56d2e',PAINT)
        oval(p,(x,y+.493,-26.512),(.519,.833,.343),'b67c3f',PAINT)
        oval(p,(x,y+1.258,-26.508),(.362,.418,.358),'c19553',PAINT, n=11,h=7)
        oval(p,(x,y+1.501,-26.517),(.375,.213,.362),'5b4029',PAINT,n=10,h=6)
        oval(p,(x,y+1.684,-26.52),(.172,.161,.167),'755435',PAINT)
        for s in [-1,1]:
            p.pipe([(x+s*.36,y+.841,-26.49),(x+s*.531,y+.404,-26.224),(x+s*.176,y+.331,-25.971)],.133,'af753c',PAINT,9)
            oval(p,(x+s*.154,y+.366,-25.968),(.163,.081,.112),'cda25d',PAINT)
            p.rod((x+s*.034,y+1.298,-26.16),(x+s*.198,y+1.308,-26.198),.012,'73542d',WOOD,5)
            oval(p,(x+s*.354,y+1.192,-26.472),(.075,.179,.066),'be8d48',PAINT)
        oval(p,(x,y+1.243,-26.142),(.063,.074,.042),'b1884e',PAINT,n=7,h=4)
        ring(p,x,y-.079,-26.49,.67,'bd8d5a',.013,METAL)
    p.finish()

def carry(p,r,tie,what,detail=False):
    # Five spokes show between the cane bands even at a distance.
    for i in range(10 if detail else 7):
        total=10 if detail else 7
        k=i/(total-1)
        n=30 if detail else 17
        pts=[]
        for j in range(n):
            a=tau*j/n
            size=r*(.722+.266*k)*(1. if (i+j)%2 else .963)
            pts.append((size*cos(a),r*(.048+.686*k),size*sin(a)))
        p.pipe(pts,.042*r,pick(['c49155','d3aa71','b87c46','a47941']),WOOD,5,True)
    for j in range(22 if detail else 14):
        a=tau*j/(22 if detail else 14)
        p.rod((r*.716*cos(a),.012,r*.716*sin(a)),(r*.994*cos(a),r*.753,r*.994*sin(a)),r*.024,'89633f',WOOD,5)
    column(p,.0,.0,.0,r*.724,r*.084,'8c6035',WOOD,20)
    ring(p,0,r*.76,0,r,'815635',r*.053,WOOD)
    p.pipe([(r*cos(pi*i/19),r*(.74+1.139*sin(pi*i/19)),.0) for i in range(20)],r*.044,raw,WOOD,6)
    p.pipe([(-.06,r*1.863,.0),(.0,r*1.899,.0),(.046,r*1.879,.0),(.067,r*1.58,.021)],r*.062,tie,FABRIC,6)
    for j in range(2):
        p.pipe([(-.016,r*1.861,.0),(-.076,r*1.611,.052),(-.11,r*(1.323-j*.171),.087+j*.016)],.011,tie,FABRIC,5)
    if what=='apple':
        for j in range(14):
            a=j*2.399
            t=r*.774*sqrt(j/14)
            z=t*sin(a);x=t*cos(a)
            y=r*.951-t*.489
            oval(p,(x,y,z),(.065,.064,.063),pick(['af3f27','bd5027','dda342','c57829']),PAINT,n=8,h=5,rough=.039)
            p.rod((x,y+.047,z),(x+.01,y+.078,z+.008),.003,bark[0],WOOD,4)
    elif what=='can':
        oval(p,(0,.071,0),(.188,.059,.137),'b1b4a0',FABRIC)
        for j in [-1,1]:
            x=j*.087
            glaze(p,x,.085,.0,[(0,.074),(.14,.073),(.161,.059),(.19,.059)],'c68432',PAINT,15)
            column(p,x,.111,.0,.074,.066,'d35c34' if j>0 else 'debc83',PAPER,15)
            column(p,x,.28,.0,.067,.019,'b58d53',METAL,17)
            ring(p,x,.3,0,.058,'ebbd7d',.006,METAL,17)
    elif what=='bun':
        for j in range(6):
            s=j*2.373
            t=r*.736*sqrt(j/6)
            oval(p,(t*cos(s),r*.91-t*.38,t*sin(s)),(r*.354,r*.274,r*.348),'e1c28c',PAPER,n=7,h=4,rough=.063)

def pole():
    p=Part("OnlyOneShoulder")
    x=3.194;z=4.776
    p.start((x,0,z))
    # The village balance hangs off a stake. Neither foot blocks the hook.
    for j in [-1,1]:
        p.rod((0,0,-.214+j*.361),(0,1.35,-.198),.071,'734628',WOOD,7,.049)
        p.box(j*.571,.14,-.153,1.129,.076,.326,'75472b',WOOD,.052*j)
        p.box(j*.941,.076,-.146,.196,.152,.338,'65412c',WOOD)
    p.rod((0,1.339,-.312),(0,1.339,.089),.033,'554432',METAL)
    p.pipe([(.0,.076,-.146),(-.024,.791,-.159),(0,1.27,-.163)],.009,raw,WOOD,4)
    for j in range(7):p.box(0,1.139+j*.026,-.198,.111,.011,.142,'b08e5b',WOOD)
    p.finish()
    p=Part('Pole')
    pts=[]
    for k in range(27):
        n=(k-13)/13.
        pts.append((n*1.34,-.067*n*n,.0))
    p.pipe(pts,[.049-abs(q-13)*.0014 for q in range(27)],'b88749',WOOD,9)
    for s in [1,-1]:
        for j in range(4,10):
            x1=j*.126*s
            p.box(x1,-.067*(x1/1.34)**2,.0,.013,.089,.081,'624529',WOOD)
        p.rod((s*1.13,-.045,.0),(s*1.149,.049,.0),.019,'683a22',WOOD,6)
        for j in range(3):p.box(s*(1.223+.02*j),-.056,0,.016,.084,.081,pick(red),FABRIC)
    column(p,.0,.011,.0,.034,.099,pick(red),FABRIC,8)
    p.finish((x,1.339,z))
    for m,s in enumerate([-1,1]):
        p=Part(['RedLoad','BlueLoad'][m])
        col=['bc4932','46657d'][m]
        for j in [-1,1]:
            p.pipe([(0,.016,.0),(.061*j,-.148,.0),(.0,-.378,.006),(.001,-.61,.0)],.0118,raw,WOOD,6)
        p.pipe([(.0,-.523,.0),(.0,-.576,.0),(.0,-.618,.027),(.0,-.61,.051),(.0,-.588,.058)],.014,'6f5037',METAL,6)
        for j in range(3):
            p.box(.0,-.034*j,.0,.055,.037,.112,col,FABRIC)
        p.start((.0,-1.113,0),-.035*s)
        carry(p,.273,col,'can' if s<0 else 'apple',True)
        p.finish((x+s*1.008,1.296,z))

def furniture():
    p=Part("Offering")
    for j in [-1,0,1]:
        x=j*2.115
        p.box(x,Y+.951,-21.782,1.981,.11,.881,'844627',WOOD)
        p.box(x,Y+.924,-21.335,2.016,.058,.028,'b97b43',WOOD)
        for side in [-1,1]:
            for direction in [-1,1]:
                p.box(x+side*.82,Y+.43,-21.782+.331*direction,.09,.884,.083,'68331f',WOOD)
            p.box(x+side*.82,Y+.267,-21.782,.052,.093,.73,'562b1f',WOOD)
        p.box(x,Y+.751,-21.444,1.749,.281,.067,'6f371f',WOOD)
        for i in range(14):
            p.box(x-.773+i*.118,Y+.757,-21.398,.041,.18,.02,'ba8744',WOOD,(0.,0.,.555 if i%2 else -.55))
        for i in range(3):
            a=x-.613+.623*i
            b=Y+1.006
            z=-21.702+u(-.12,.077)
            what=(3*j+i)%5
            if what==0:
                glaze(p,a,b,z,[(.0,.152),(.075,.184),(.221,.207),(.242,.174),(.27,.219),(.277,.198),(.204,.167)],'755740',METAL)
                column(p,a,b+.224,z,.192,.022,'d8a94c',PAPER,20)
                for k in range(80):
                    r=u(.013,.182)
                    p.box(a+cos(k*2.397)*r,b+.246,z+sin(k*2.397)*r,.008,.011,.007,pick(['e4bd6c','d4ad57']),PAPER,u(0,pi))
                for k in range(5):
                    t=a+k*.019-.041
                    p.rod((t,b+.231,z),(t-.007*k,b+.719+.031*k,z+.024*k),.005,'a6462c',WOOD,5)
            elif what==1:
                for k in range(3):
                    c=a+.153*(k-1)
                    glaze(p,c,b,z,[(0,.066),(.16,.073),(.2,.056),(.222,.058),(.223,.052),(.171,.055)],'ba7a29',PAINT,16)
                    ring(p,c,b+.219,z,.055,'e0be85',.005,PAINT,16)
                    column(p,c,b+.022,z,.076,.105,['bf3830','a89034','bd552e'][k],PAPER,16)
                    column(p,c,b+.067,z,.0765,.031,'d7c28b',PAPER,16)
                    column(p,c,b,z+.17,.062,.016,'aa844a',METAL)
            elif what==2:
                bowl(p,a,b,z,1.733,'af7745')
                for k in range(4):moon(p,a,b+.134+.051*k,z,.09,.053)
            else:
                glaze(p,a,b,z,[(0,.092),(.051,.206),(.066,.211),(.056,.164)],'dfd8bc',PAINT,20)
                for k in range(5):
                    c=(a+cos(k*1.571)*.104*(k!=4),b+.118+.082*(k==4),z+sin(k*1.571)*.104*(k!=4))
                    oval(p,c,(.076,.067,.072),pick(['b94a24','a5451f','cf8f42']) if what==3 else 'e4d1ae',PAINT,n=8,h=5,rough=.067)
        z=-20.493
        column(p,x,Y,z,.406,.104+(.082 if j==0 else .0),'a1692a',FABRIC,24)
        oval(p,(x,Y+.102+(.082 if j==0 else .0),z),(.412,.071,.424),'c49240',FABRIC,n=16,h=5)
        ring(p,x,Y+.094+(.082 if j==0 else .0),z,.401,'ae5d2d',.012,FABRIC,24)
    p.start((.669,Y+1.011,-21.723),.179)
    carry(p,.269,'963830','bun')
    p.start()
    p.finish()
    p=Part("OldBronze")
    p.start((-2.16,Y,-17.854))
    glaze(p,0,.628,0,[(0,.36),(.074,.49),(.227,.568),(.448,.516),(.494,.599),(.539,.621),(.571,.533),(.421,.491)],"63533a",METAL)
    column(p,.0,1.107,.0,.531,.017,'9c927a',ROAD,32)
    for i in range(3):
        a=tau*i/3
        p.rod((.387*cos(a),0,.377*sin(a)),(.298*cos(a),.788,.251*sin(a)),.076,'594635',METAL,9,.101)
    for i in [-1,1]:
        p.pipe([(i*.462,.804,.0),(i*.709,.884,.0),(i*.768,1.31,.0),(i*.671,1.357,.0),(i*.626,1.079,.0)],.042,'514132',METAL)
    for i in range(5):
        x=.271*cos(i*1.25);z=.267*sin(i*1.25)
        column(p,x,1.11,z,.046,.511+.368*sin(i),'91512c',WOOD)
        column(p,x,1.602+.368*sin(i),z,.049,.036,'c4b7a0',ROAD)
    for j in range(45):
        x=u(-.389,.344); z=u(-.243,.211)
        p.rod((x,1.113,z),(x+u(-.096,.062),1.124+u(.053,.288),z+u(-.034,.068)),.007,pick(['bf4f30','d4973b','b65d39']),WOOD,5)
    p.finish()

def blackshoe(p,x,y,z,s=1.):
    oval(p,(x,y+.034*s,z+.047*s),(.061*s,.032*s,.142*s),'b5af9d',FABRIC,n=9,h=4)
    oval(p,(x,y+.069*s,z+.048*s),(.063*s,.053*s,.14*s),'302e29',FABRIC,n=8,h=5)
    p.rod((x-.057*s,y+.106*s,z+.068*s),(x+.057*s,y+.11*s,z+.068*s),.011*s,'554938',FABRIC,6)

def shade_tree():
    p=Part('HighFork')
    x=3.83;z=-17.067
    p.start((x,Y,z))
    p.pipe([(0,-.264,0),(.05,.298,-.093),(.039,1.354,.081),(-.061,1.621,.06),(-.331,2.428,-.133),(-.368,4.561,-.101),(-.874,6.938,.023)], [.711,.496,.408,.447,.268,.321,.163],'4b4030',WOOD,11)
    p.pipe([(.0,1.281,.0),(.45,1.873,.044),(1.079,2.062,-.073),(1.806,2.127,.083),(2.449,3.331,.093),(2.388,5.006,-.31)],[.314,.378,.269,.198,.189,.127],'51412a',WOOD,9)
    p.pipe([(.112,.41,-.12),(-.255,1.428,.161),(-.734,1.732,.32),(-1.273,2.203,.761),(-2.127,4.654,1.362)],[.243,.217,.183,.146,.075],'584935',WOOD,9)
    for i in range(12):
        a=i*2.395
        p.pipe([(.251*cos(a),u(.157,.832),.251*sin(a)),(.663*cos(a),.062,.731*sin(a)),(1.27*cos(a+.046),-.021,1.48*sin(a+.097))],[.162,.092,.037],pick(bark),WOOD,6)
    for j in range(18):
        a=2.396*j
        w=u(2.58,5.52)
        base=V((-.368,3.232+u(.111,2.721),-.101)) if j%3 else V((2.275,3.977,-.15))
        end=V((cos(a)*w,u(5.488,9.682),sin(a)*w))
        mid=(base+end)*.5+V((.348,u(-.7,1.191),.328))
        p.pipe([base,mid,end],[.172,.08,.036],pick(bark),WOOD,7)
        for k in range(5):
            side=end+V((u(-1.25,1.61),u(-1.251,1.398),u(-1.176,1.151)))
            p.rod(mid.lerp(end,u(.117,.76)),side,.042,pick(bark),WOOD,5,.013)
            oval(p,side,(1.221,.807,1.164),pick(leaf),FOLIAGE,n=7,h=4,rough=.31,smooth=False)
            for n in range(8):
                pt=side+V((u(-1.137,1.017),u(-1.032,.258),u(-1.26,1.1)))
                oval(p,pt,(.345,.254,.389),pick(leaf),FOLIAGE,n=5,h=3,rough=.287,smooth=False)
    # A folded jacket and two shoes; the face beyond the fork
    # is always on the other side in this childhood memory.
    p.pipe([(.341,2.176,.048),(.941,2.419,.109),(1.162,2.378,.113)],[.19,.189,.161],'657571',FABRIC,9)
    oval(p,(.347,2.342,.112),(.176,.138,.143),'ae8464',PAINT)
    oval(p,(.378,2.307,.13),(.174,.14,.181),'262520',FABRIC)
    p.pipe([(.482,2.356,.184),(.767,2.299,.287),(.994,2.451,.142)],.057,'72817a',FABRIC)
    for j in [0,1]:
        dx=j*.221
        p.pipe([(1.014,2.447,-.026+j*.184),(1.62-dx,2.641+dx,.043+j*.186),(1.918-dx,2.267,.09+j*.213),(1.94-dx,1.904+j*.182,.154+j*.221)], [.129,.116,.101,.079],'323c43',FABRIC,8)
        blackshoe(p,1.946-dx,1.836+j*.176,.169+j*.221,.971)
    for i in range(22):
        a=u(0,tau)
        width=u(.42,1.77) if i%4 else u(1.96,3.14)
        h=u(2.558,4.444) if i%4 else u(3.41,5.31)
        pt=(width*cos(a),h,width*sin(a))
        p.pipe([pt,(pt[0]+.052,h-.233,pt[2]-.082),(pt[0]-.147,h-u(.456,.811),pt[2]-.196)],.022,pick(red),FABRIC,5)
    p.finish()

def sapling(p,x,y,z,h):
    p.start((x,y,z),u(.0,pi))
    p.pipe([(0,-.166,0),(.032,h*.38,-.032),(-.147,h*.719,.063),(.017,h,.138)],[h*.029,h*.021,h*.011,.016],pick(bark),WOOD,6)
    for k in range(8):
        a=k*2.39
        t=k/8
        b=h*(1.-t*.816)*u(.118,.273)
        q=(b*cos(a),h*(.544+t*.539),b*sin(a))
        p.rod((0,q[1]-.256*h,0),q,.041,pick(bark),WOOD,5,.017)
        oval(p,q,(h*.129,h*.139,h*.137),pick(leaf),FOLIAGE,n=6,h=4,rough=.321,smooth=False)
    p.start()

def landscape():
    p=Part('CicadaBanks')
    for j in range(18):
        z=12.-j*1.756
        sapling(p,u(8.526,10.044),level(z)-.11,z,u(4.6,8.373))
        sapling(p,u(-18.55,-13.64),1.77,z+.624,u(4.51,9.33))
    for j in range(19):
        z=u(9.607,11.981)
        sapling(p,u(-5.747,7.193),-.233,z+2.846,u(5.414,8.822))
    for x,z,h in [(-5.526,6.833,3.267),(2.763,6.175,3.577),(-4.45,-3.373,5.383),(3.647,-5.153,7.721),(-5.18,-14.513,6.497),(5.047,-9.822,6.675),(-6.152,-19.203,6.147),(-5.449,1.002,4.331)]:
        sapling(p,x,level(z),z,h)
    for i in range(230):
        z=u(-12.,10.51)
        x=u(2.43,7.995)
        if i%3:x=-u(2.475,6.684)
        if (x-3.611)**2+(z-4.766)**2<3.4:continue
        if (x+3.631)**2+(z-6.823)**2<1.16:continue
        h=level(z)
        for j in range(8):
            a=2.399*j+z
            c=u(.113,.384)
            blade(p,(x,h-.037,z),a,u(.014,.039),u(.063,.204),c,u(-.242,.128),pick(leaf))
        if i%4==0:
            q=V((x+.094,h+.363,z+.076))
            p.rod((x,h,z),q,.007,'8e8546',FOLIAGE,5)
            p.rod(q,q+V((.064,.124,.034)),.022,'bcab64',FOLIAGE,7,.011)
    # Hillside shoulder, real boundary of the footpath.
    for s in [-1,1]:
        for j in range(8):
            z=-2.882-j*1.287
            x=(3.271+.228*sin(j))*s
            boulder(p,x,level(z)-.42,z,u(.68,1.281),u(.836,1.481),u(.811,1.166))
        for j in range(8):
            p.rod((s*6.42,1.54,-5.571-j*2.188),(s*6.3,1.748,-5.57-j*2.188),.057,'555338',WOOD)
    # The hillside village ends in three chimneys and radio aerials.
    for k in range(7):
        x=-19.816-u(.3,3.21)
        z=13.213-k*6.512
        h=2.891 if k%2 else 3.402
        p.start((x,2.048,z),pi*.5)
        p.box(0,h*.5,0,6.253,h,5.81,pick(['bc8255','b4a68a','ba895b']),WALL)
        p.box(0,h,0,6.434,.217,6.212,'5c5347',WOOD)
        p.box(.0,1.182,2.971,1.186,2.364,.112,'664d3c',WOOD)
        for i in [-1,1]:p.box(1.911*i,1.658,2.983,1.379,1.285,.103,'485254',METAL)
        p.box(1.221,h+.49,-.71,.511,1.133,.512,'815b4a',WALL)
        p.rod((-1,h,2.47),(-1,h+2.41,2.47),.023,'434e47',METAL)
        for j in range(4):p.box(-1.294+j*.193,h+2.348,2.451,.029,.029,1.327-.184*j,'424c42',METAL)
    p.start()
    p.finish()

def elder(p,coat,seated=False,cane=False):
    # Background extras for scale, seen from below or from behind.
    for i in [-1,1]:
        z=.35 if seated else u(-.12,.13)
        p.pipe([(.107*i,.789,0),(.127*i,.385,z),(.13*i,.074,z+.027)], [.139,.104,.073],'34383a',FABRIC,8)
        blackshoe(p,.132*i,0.,z+.037)
    oval(p,(0,.943,.0),(.257,.393,.19),coat,FABRIC,n=9,h=6)
    column(p,0,.746,0,.231,.289,coat,FABRIC,9,.211)
    for j in [-1,1]:
        x=j*.221
        p.pipe([(x,1.121,.0),(x*1.18,.871,.073),(x*.96,.819,.211)],[.083,.071,.061],coat,FABRIC,8)
        oval(p,(x*.989,.811,.237),(.048,.051,.074),'b98863',PAINT,n=7,h=4)
    if cane:
        p.pipe([(.21,0,.337),(.209,.82,.212),(.217,.856,.192),(.221,.814,.145)],.022,'705239',WOOD,7)
    else:
        for i in range(6):
            a=pi*i/5
            p.rod((.199,.829,.26),(.239+sin(a)*.23,.739-cos(a)*.119,.27),.007,'bca97f',WOOD,5)
        oval(p,(.379,.817,.271),(.106,.139,.014),'c9b47d',FABRIC,n=8,h=4)
    oval(p,(0,1.416,.098),(.123,.165,.131),'c8936c',PAINT)
    oval(p,(0,1.463,.051),(.136,.132,.158),pick(['34302e','45423d','645a4c','58534c']),FABRIC,n=8,h=5)
    if cane:oval(p,(0,1.434,-.073),(.078,.071,.091),'655e52',FABRIC)
    column(p,0,1.278,.043,.067,.081,'a27958',FABRIC,8)
    for i in [-1,1]:
        p.rod((.016*i,1.423,.226),(.079*i,1.424,.2),.004,'473127',WOOD,5)
    if not seated:
        for i in range(12):
            a=2.397*i
            oval(p,(.235*cos(a),.791+i*.029,.196*sin(a)),(.023,.018,.021),pick(['dfa961','cd885d','803831']),FABRIC,n=5,h=3)

def fair_day():
    p=Part('AtTheFair')
    for j,x in enumerate([-7.12,-5.95,.558,1.613,5.42]):
        p.start((x,3.818,6.358),u(-.31,.414))
        elder(p,['d3c6a7','4a565d','706c58','c4b999','4c5d62'][j],True)
        p.box(0,.636,-.057,.44,.199,.29,'394140',FABRIC)
    for i,x in enumerate([-5.504,-4.843,-4.193,3.64,4.439]):
        p.start((x,Y,-13.803+.271*sin(x)),pi+u(-.587,.596))
        elder(p,['944435','57726e','a75436','47665b','824635'][i],False,i%2)
    for i,(x,y,z,a) in enumerate([(-5.761,0.,8.07,1.97),(-3.516,0.,7.724,2.842),(-2.84,0.,6.282,1.101),(-3.496,.0,2.213,1.977),(5.689,.0,7.605,-1.039),(4.415,0.,-1.037,-1.973)]):
        p.start((x,y,z),a)
        elder(p,['7e3831','af7054','486a6f','8e4c42','7a4034','b75342'][i],False,i%2==0)
    p.start()
    for x,y,z,colour,kind in [(-4.338,.0,6.732,'9a3a2b','bun'),(-2.745,.0,3.111,'c9ad67','apple'),
                           (-2.298,.0,7.24,'ab3932','apple'),(-4.217,Y,-13.188,'b78533','bun'),
                           (1.71,.0,6.816,'3a6683','can'),(-7.973,4.098,5.787,'98374e','bun')]:
        p.start((x,y,z),u(-.351,.817))
        carry(p,.281,colour,kind)
    p.start()
    for j in range(198):
        x=u(-2.13,2.764)
        z=u(-17.523,-11.494)
        p.box(x,level(z)+.006,z,u(.024,.062),.005,u(.017,.087),pick(red+['bc7652','98462f']),PAPER,u(-pi,pi))
    for j in range(31):
        x=u(-3.294,2.522);z=u(-16.373,-12.955)
        p.rod((x,Y+.016,z),(x+.049,Y+.016,z+u(-.061,.069)),.017,'974a2f',PAPER,7)
    # Broken pieces of a skipping rope and two cloth shoes.
    p.start((-4.988,.003,2.248),-.498)
    blackshoe(p,.0,.002,.0,.817)
    p.start((-5.351,.011,2.075),1.02)
    blackshoe(p,.0,.002,.0,.824)
    p.start()
    p.pipe([(-.987,.019,7.782),(-1.472,.034,7.711),(-1.644,.071,7.928),(-1.034,.046,8.119),(-.996,.016,7.689),(-1.316,.016,7.404)],.012,'b55432',FABRIC,6)
    p.rod((-1.316,.016,7.404),(-1.491,.026,7.461),.017,'8a5434',WOOD,7)
    # A small empty tin at the foot of the tree.
    glaze(p,2.147,Y+.004,-15.853,[(0,.175),(.062,.185),(.063,.179),(.013,.169)],'a85431',METAL,24)
    column(p,2.147,Y+.018,-15.853,.177,.009,'b99a67',METAL,24)
    ring(p,2.147,Y+.068,-15.853,.181,'d0b587',.006,METAL,24)
    p.finish()
    p=Part("GlimmerTin")
    glaze(p,0,0,0,[(0,.18),(.019,.185),(.032,.181),(.033,.173),(.018,.169)],"c18a50",METAL,28)
    column(p,0,.018,0,.168,.005,'845b33',METAL,28)
    for r in [.081,.128,.155]:ring(p,0,.023,0,r,'be9c61',.002,METAL,28)
    p.finish((2.143,Y+.063,-15.853))
    # The metal lid can catch a cluster of three circles at once.
    p=Part('PaperKite')
    for i in [-1,1]:
        p.add([(0,0,-.481),(.308*i,.033,-.022),(.0,.053,.328)],[(0,1,2) if i==-1 else (0,2,1)],'923931' if i==-1 else 'd1bd90',PAPER)
    p.rod((-.284,.062,-.01),(.305,.061,-.01),.009,'be9951',WOOD,6)
    p.rod((.0,.06,-.482),(.0,.063,.374),.007,'a9894b',WOOD,6)
    p.pipe([(.0,.073,.315),(-.068,.038,.764),(.157,.027,1.023),(-.042,.032,1.342)],.019,'b14a32',PAPER,4)
    p.finish((2.421,.036,1.369))
    p=Part('CaneFound')
    p.pipe([(0,.012,0),(.024,.262,.076),(.19,.804,.18),(.21,.883,.207),(.334,.869,.227),(.347,.792,.221)],.025,'7e5429',WOOD,8)
    for j in range(6):p.box(.261,.873,.216,.068,.066,.011,'aa3428',FABRIC,(.09,-.113+j*.238,0))
    p.finish((-4.082,.0,.323))

if __name__=="__main__":
    clear()
    banks()
    steel()
    enclosure()
    furniture()
    pole()
    shade_tree()
    landscape()
    fair_day()
    output('StoneFair08',(.153,1.191,9.846),(-1.214,1.771,-.621))
