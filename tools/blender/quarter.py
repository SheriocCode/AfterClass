"""The west-facing view of Class Three, in four seasons. Exterior-only scenery.
No texture cards. Geometry is scaled for the window and the in-game camera.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(225)
wall=['997d68','938277','96725f','9b816c','ad9580','867469']
cream='b6aa8e'
lintel='a59b83'
stain='806553'
frame='9b9c87'
ground=-5.922
def apartment(p,x,z,n,floors,color,detailed=True):
    # All distances along Z. Project out onto the school lane (+X).
    spacing=2.735
    w=spacing*n
    h=2.85*floors+.51
    y=ground+h
    p.start((x,0,z))
    p.box(-3.1,y-h/2,0,6.2,h,w,color,WALL)
    p.box(-3.1,y+.011,0,6.61,.202,w+.34,'b6aa94',WALL)
    p.box(.034,y-.167,0,.171,.223,w,'7a6458',WALL)
    if detailed:
        for s in [-1,1]:
            p.box(.076,y-h/2,s*(w/2-.066),.151,h,.185,cream,WALL)
            p.rod((.196,ground,s*(w/2-.203)),(.196,y-.15,s*(w/2-.203)),.072,'918f7d',METAL,6)
        for f in range(floors):
            p.box(.021,y-f*2.85-.07,0,.073,.087,w,'b29a88',WALL)
    for k in range(n):
        q=(k+.5)*spacing-w/2
        if detailed:
            for j in range(2):
                if rng.random()<.6:
                    p.box(-.45-j*1.59,y+.87,q,.22,1.65,.285,'6d5646',WALL)
                    p.box(-.45-j*1.59,y+1.664,q,.348,.121,.387,'514c44',METAL)
            if k%3==1:
                # Rooftop water heaters, at slightly different heights.
                p.rod((-2.53,y+1.17,q-.88),(-2.53,y+1.17,q+.88),.24,'aeb1a4',METAL,10)
                p.box(-1.86,y+.647,q,1.62,.075,1.73,'405059',METAL,(0,0,-.558))
                for i in range(9):
                    p.box(-1.87,y+.674,q-.761+i*.191,1.58,.036,.067,'506972',METAL,(0,0,-.558))
                for s in [-1,1]:p.box(-2.588,y+.583,q+s*.62,.059,1.073,.043,stain,METAL)
        for f in range(floors):
            wy=y-f*2.85-1.731
            lit=(k==2 and f==1 and z<0) or (f==2 and k==1 and z>0)
            shade='956e45' if lit else rng.choice(['364749','526364','405255','444c4a','57605c','5b6060'])
            if not detailed:
                p.box(.017,wy,q,.107,1.624,1.568,shade,WALL)
                p.box(.079,wy,q,.047,1.664,.066,lintel,WALL)
                continue
            bay=k%4==1
            side=1.118 if bay else .22
            width=2.228 if bay else rng.choice([1.53,1.53,1.38])
            if bay:
                p.box(.466,wy-.274,q,.964,2.51,width+.076,'998777',WALL)
                p.box(.488,wy-1.226,q,1.196,.174,width+.249,'bca78f',WALL)
                p.box(.488,wy+.909,q,1.197,.119,width+.225,'ad9a86',WALL)
                p.box(.514,wy,q,1.061,1.626,width+.123,'56645d',WALL)
            p.box(side-.086,wy,q,.221,1.729,width+.126,'625449',WALL)
            p.box(side+.032,wy,q,.052,1.583,width,shade,LAMP if lit else PAINT)
            if lit or rng.random()<.53:
                cloth=rng.choice(['b0a58f','796962','887d6b','917154','8c9585','827063'])
                p.box(side+.066,wy-.156,q-width*.277,.033,1.17,width*.362,cloth,FABRIC)
            for i in range(4 if bay else 3):
                p.box(side+.091,wy,q+(i/(3 if bay else 2)-.5)*width,.065,1.726,.052,frame,METAL)
            for off in [-.795,.391,.802]:
                p.box(side+.092,wy+off,q,.057,.065,width+.072,frame,METAL)
            p.box(side+.071,wy-.909,q,.43,.088,width+.24,lintel,WALL)
            if f<3 and rng.random()<.542:
                for j in range(5):
                    p.rod((side+.186,wy-.845,q+(j-2)*.277),(side+.186,wy+.077,q+(j-2)*.277),.015,'403d35',METAL,4)
                p.box(side+.186,wy+.041,q,.032,.051,width+.074,'694f43',METAL)
            if k%2==0 and rng.random()<.51:
                p.box(.254,wy-.49,q+1.078,.441,.51,.66,'aaa28d',METAL)
                p.rod((.45,wy-.496,q+1.121),(.513,wy-.496,q+1.121),.194,'5a5b50',METAL,8)
                for t in range(4):
                    p.box(.525,wy-.635+t*.089,q+1.117,.028,.032,.371,'8c8a78',METAL)
            if f<3 and k in [1,2,4] and rng.random()<.51:
                # Old woollen blankets hanging from a washing line.
                dx=side+.647
                for s in [-1,1]:p.box(side+.341,wy-.329,q+s*.812,.737,.042,.062,stain,METAL)
                p.box(dx,wy-.323,q,.055,.054,1.829,'675648',METAL)
                width=rng.uniform(.463,1.004)
                cloth=rng.choice(['9b776b','3c5555','415363','bdb197','974735'])
                p.box(dx+.022,wy-.814,q+.097,.064,.985,width,cloth,FABRIC,(0,0,.06))
                for i in [0,1]:p.box(dx+.079,wy-1.17+.085*i,q+.097,.04,.039,width,'c0ad89',FABRIC)
    p.start()
def blocks():
    p=Part('FamilyHousing')
    apartment(p,-17.9,-8.22,5,4,wall[0])
    apartment(p,-19.275,8.793,5,5,wall[1])
    apartment(p,-30.45,-23.9,10,6,wall[3],False)
    apartment(p,-31.6,3.44,9,6,wall[4],False)
    apartment(p,-29.334,30.,8,6,wall[2],False)
    # An opening in the two blocks, a worn running track and thin roofs below.
    p.box(-17.,ground-.166,0,34,.329,70,'868579',ROAD)
    p.box(-8.,ground+.005,0,3.96,.027,56,'995b45',ROAD)
    for j in range(5):p.box(-9.96+j*.982,ground+.026,0,.039,.027,56.,'cbbda5',PAPER)
    for z in [-16.7,9.6]:
        p.box(-14.,ground+1.21,z,3.95,2.42,12.17,wall[4],WALL)
        p.box(-14.,ground+2.514,z,4.35,.139,12.331,'426366',METAL,(0,0,-.043))
    p.box(-15.,ground+1.56,0,.441,3.131,52.,wall[4],WALL)
    p.box(-15.,ground+3.116,0,.498,.148,52.,wall[0],WALL)
    for j in range(-6,7):p.box(-15.,ground+1.689,j*4.1,.587,3.385,.32,wall[0],WALL)
    # Long horizontal silhouette behind the alley. The side hills are faded by in-engine fog.
    for k in range(3):
        trail=[]
        for j in range(41):
            z=-60.+3.*j
            x=-42.-k*5.
            h=5.5+k*2.83+2.42*cos(.23*j+k)+1.84*cos(.29*j+k*1.65)+rng.uniform(-.49,.93)
            trail.extend([(x,ground,z),(x,h,z)])
        p.add(trail,[(i,i+1,i+3,i+2) for i in range(0,80,2)],['757766','757a70','7c857e'][k],WALL)
    p.finish()

def wiring():
    p=Part('WireStaves')
    for z in [-8.65,5.51]:
        p.rod((-7.3,ground,z),(-7.3,5.63,z),.139,'807a68',WALL,7,.095)
        for h in [4.58,5.14]:
            p.box(-7.3,h,z,2.371,.093,.101,'493f32',METAL)
            for j in range(4):
                x=-8.286+j*.665
                for n in range(2):p.rod((x,h+.052+n*.08,z),(x,h+.129+n*.08,z),.083,'a5a188',PAINT,6,.043)
        p.box(-7.284,3.124,z,.421,.411,.51,'615a4f',METAL)
    for k in range(5):
        x=-8.283+k*.665 if k<4 else -7.214
        h=5.283 if k<4 else 3.113
        for start,stop in [(-24.,-8.65),(-8.65,5.51),(5.51,24.)]:
            def arc(i):
                t=i/11.
                return (x+.04*sin(t*pi),h-sin(pi*t)*(.44+k*.047),start+t*(stop-start))
            p.pipe([arc(i) for i in range(12)],.014 if k<4 else .025,'373939',METAL,4)
    # Two magpies at the walk-up. White shoulders, wedge-shaped tails.
    for z in [-1.12,-.72,2.33]:
        a=1 if z<0 else -1
        t=sin(pi*(z+8.65)/14.16)
        p.start((-7.214+.04*t,3.127-.628*t,z))
        for i in [-1,1]:
            p.rod((.018*i,0,0),(.018*i,.069,.011),.005,'393130',METAL,4)
        p.rod((0,.047,0),(0,.139,.04*a),.043,'293738',PAINT,6,.064)
        p.rod((0,.139,.04*a),(0,.177,.069*a),.056,'2b3233',PAINT,7,.037)
        p.rod((0,.142,.044*a),(0,.135,.158*a),.022,'383535',PAINT,5,.002)
        p.rod((0,.089,-.022*a),(0,.065,-.186*a),.036,'303e44',PAINT,5,.011)
        p.rod((.043,.091,0),(.047,.126,.011),.025,'bcbaa3',PAINT,6,.019)
    p.finish()

def trees():
    b=Part("SchoolPoplars")
    layers=[Part('ShadeOutside'),Part('CopperLeaves'),Part('LastBranch')]
    for n,(x,z,h,scale) in enumerate([(-8.7,-9.73,13.2,.956),(-11.01,-6.101,12.61,1.125),(-9.69,-3.968,10.953,.958),
                                       (-10.421,.484,12.713,1.128),(-8.894,3.331,10.842,.886),(-10.27,7.153,13.91,1.053),
                                       (-12.73,10.464,12.593,.926),(-12.24,13.741,11.475,.97),(-12.127,-15.388,12.417,.884)]):
        slant=V((rng.uniform(-.675,.438),0,rng.uniform(-.572,.721)))
        def at(s):
            return V((x+.124*cos(s*7.02),ground+h*s,z+.102*sin(s*10.+n)))+slant*s
        # Limewash and a small seam at the bottom are visible when you lean in.
        b.pipe([at(f) for f in [0,.109,.328,.511,.702,.858,1.]],[.173,.159,.13,.099,.081,.052,.016],'625b49',WOOD,6)
        b.rod(at(0),at(.109),.183,'d0c6ae',WALL,7,.164)
        for j in range(17):
            s=.284+j*.037+rng.uniform(-.017,.018)
            a=n*2.034+j*2.376
            fwd=V((cos(a),0,sin(a)))
            left=V((-sin(a),0,cos(a)))
            up=V((0,1,0))
            unit=rng.uniform(.71,1.26)*(1.13-.74*max(.0,(s-.563)*2.22))*scale
            start=at(s)
            elbow=start+(fwd*.77+up*.67)*unit
            tip=elbow+fwd*.415*unit+up*rng.uniform(.92,1.683)*unit
            b.pipe([start,elbow,tip],[.034,.027,.012],'605644',WOOD,4)
            for t in [-1,0,1]:
                base=elbow.lerp(tip,.756 if t==0 else rng.uniform(-.14,.38))
                peak=base+left*t*unit*rng.uniform(.21,.647)+up*unit*(1.07 if not t else .743)+fwd*unit*rng.uniform(.04,.36)
                b.pipe([base,peak],[.013,.004],'5a5348',WOOD,3)
                # Each twig carries a clump with two sides of different brightness.
                # Layered so October can already have a few gaps, and November just a remnant.
                layer=rng.choices(layers,weights=[3,6,1])[0]
                for q in range(rng.randint(13,20)):
                    aa=rng.uniform(-pi,pi)
                    reach=rng.uniform(.017,.495)*unit
                    y=rng.uniform(-.472,.372)*unit
                    centre=peak+V((reach*cos(aa),y,reach*sin(aa)))
                    a=rng.uniform(-pi,pi)
                    r=rng.uniform(.64,1.22)
                    along=V((.135*cos(a),rng.uniform(-.133,.085),.146*sin(a)))*r
                    across=V((-.109*sin(a),rng.uniform(-.046,.097),.109*cos(a)))*r
                    hue=rng.choice(['a4aa71','969e62','c0b56f','808a50']) if y>.093 else rng.choice(['6e7847','69794c','7c8d4d','5b653f','99a164','6c793d'])
                    curl=up*rng.uniform(.018,.066)
                    layer.add([centre+along,centre+across+curl,centre-along,centre-across+curl],
                              [(0,1,2),(0,2,3)],hue,FOLIAGE)
    b.finish()
    for p in layers:p.finish()
blocks()
wiring()
trees()
output('Quarter06',(-3.8,1.773,1.02),(-15.2,1.59,-1.6))
