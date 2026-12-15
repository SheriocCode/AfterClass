"""Watercourse, high path and the view back over the valley."""
from seeds import *
from math import exp
def quilt(p,rows,tones,tag=ROAD):
    lo=0
    for j,row in enumerate(rows):
        if j:
            for i in range(1,len(row)):
                a,b,c,d=rows[j-1][i-1],rows[j-1][i],row[i],row[i-1]
                # Rows go from near to far (-z). Winding is corrected for banks.
                f=[(0,1,2),(2,3,0)] if rng.random()<.53 else [(3,0,1),(1,2,3)]
                if (V(b)-V(a)).cross(V(c)-V(b)).y<0:f=[tuple(reversed(t)) for t in f]
                p.add([a,b,c,d],f,pick(tones),tag)
def distant():
    p=Part("AugustRidges")
    # Folded foothills, three silhouettes. Ensure the view from the hill still
    # has a visible valley floor instead of the underside of a sky sphere.
    for k,(dist,tint) in enumerate([(87,'737749'),(154,'646c55'),(236,'505973')]):
        sections=96
        def ring(s):
            out=[]
            for i in range(sections):
                a=tau*i/sections
                h=dist*(.126+.051*k+.036*cos(3*a-1.)+.023*sin(a*11.1+k*3.54)+.028*cos(a*6.1-1.173*k)+.008*sin(a*31.))
                d=dist*(.45+s*.55)+3.146*cos(7*a+.212*s)+4.552*sin(5*a+k*3.43)
                out.append((d*cos(a),h*s+(1.-s)*(-4.12)+R(-1.11,1.42),d*sin(a)-12))
            return out+out[:1]
        rows=[ring(k/4) for k in range(5)]
        quilt(p,rows,[tint,tint,['6e6c4c','5d674e','535e74'][k]])
    p.box(0,-1.683,0,204,1,213,'979051',ROAD)
    p.finish()

def watercourse():
    p=Part("Valley")
    for s in [-1,1]:
        rows=[]
        for h,w in [(0,66.),(.027,17.04),(-.034,4.471),(-.047,2.68),(-.24,2.386),(-.623,2.031),(-.884,1.643)]:
            row=[]
            for i in range(-24,25):
                x=i*2.932
                t=min(1.,max(0.,(abs(x)-8.)/8.))
                drift=t*(.138*x+1.82*sin(x*.247))
                z=4.468+w*s+drift+R(-.27,.29)*t
                if s<0 and z< -16:z=max(z,-16.682)
                row.append((x,h-.08+R(-.04,.05)*t,z))
            if s<0 and w>=17 and len(rows)>0:continue
            rows.append(row)
        quilt(p,rows,['908342','a0975b','827d49','9b955a','979354'])
    p.box(0,-1.108,4.427,166,.372,29.84,'68694a',ROAD)
    # Along the bank, stepped slate and fluvial stones. The fishing area at
    # (4.82, 5.5) has an open patch between the two flat stones.
    for s in [-1,1]:
        for i in range(198):
            x=R(-19.1,23.39);d=R(.97,2.486)
            if x>3.24 and x<6.27 and s>0 and d<1.85:continue
            r=R(.107,.442)
            oval(p,(x,-.868+.302*(d-.74)+R(-.114,.189),4.468+d*s+R(-.281,.06)),(r,.53*r,r*.826),pick(["857962","646052","867962","736753","786d5a","54574a"]),ROAD,R(0,tau),6,4,.174,False)
    for x,y,z,rad in [(3.775,-.539,5.474,.528),(5.914,-.471,5.112,.492),(5.923,-.526,6.142,.457),(3.939,-.623,6.433,.284),(4.116,-.607,4.702,.432),(4.88,-.548,4.578,.279)]:
        oval(p,(x,y,z),(rad,.293,rad*.648),'69675c',ROAD,.26,8,4,.139,False)
    for j in range(121):
        r=R(.017,.118)
        oval(p,(R(3.838,5.901),-.918,R(4.61,6.464)),(r,r*.68,r*.757),pick(['a09578','545646','787c5d','afa678','535549','918b62']),ROAD,R(0,tau),6,3,.236,False)
    # River ribbon UV used by the water shader, again with the same bend as
    # the banks. The water level is constant across the entire reach.
    p.finish()
    p=Part('WaterRibbon')
    rows=[]
    for s in [-1,1]:
        row=[]
        for i in range(-24,25):
            x=i*2.932
            t=min(1.,max(0.,(abs(x)-8.)/8.))
            row.append((x,-.468,4.468+s*2.495+t*(.138*x+1.82*sin(x*.247))))
        rows.append(row)
    quilt(p,rows,['79988a'])
    p.finish()

def steps():
    p=Part('GoatTrack')
    # Top is 22 m north and 9.90 m higher than the turn at the alley.
    for j in range(66):
        z=-17.-(j+.5)/3.
        x=R(-.017,.017)
        y=(j+1)*.15
        for i in [-1,1]:
            p.box(x+i*.749,y-.113,z,1.493,.219,.349,pick(['9d937e','898473','a2967b','948f7b','8e8470']),ROAD,(0,R(-.009,.009),0))
        if j%7==0:
            for i in [-1,1]:
                x=i*1.517
                p.box(x,y+.39,z,.141,1.157,.141,'65655b',WALL)
                p.box(x,y+.994,z,.194,.137,.182,'888575',WALL)
                oval(p,(x,y+1.061,z),(.099,.136,.101),'81755f',ROAD,0,7,4)
                for h in [.356,.846]:
                    l=min(7,65.49-j)
                    p.rod((x,y+h,z),(x,y+h+.15*l,z-l/3),.043,'7e4a33',WOOD)
    rows=[]
    for j in range(12):
        row=[]
        for i in range(-13,14):
            x=(i*.592 if abs(i)<3 else 1.295*(abs(i)-2)**1.685*(1 if i>0 else -1))
            y=10.*j/11
            q=(1.-smoothstep(2.,37.,abs(x)))
            h=q*y-.48+R(-.337,.29)+max(0.,sin(j*.276))*R(0.,1.1)*min(abs(x)*.113,1.)
            row.append((x,h,-17.-j*2))
        rows.append(row)
    quilt(p,rows,['7c773e','786a40','8c7e4e','978b4e','767945'])
    for j in range(17):
        row=[]
        for i in range(-13,14):
            x=i*2.44
            y=(1.-smoothstep(11.,34.,abs(x)))*(1.-smoothstep(5.,17.,j))*9.79
            row.append((x,y+R(-.638,.048),-39.-j*2.42))
        rows.append(row)
    quilt(p,rows,['716a42','677441','838447','838248'])
    p.box(0,9.632,-45.972,20.52,.518,14.039,'aa977c',ROAD)
    for j in range(12):
        for i in range(13):
            x=-9.424+i*1.569
            z=-39.544-j*1.129
            p.box(x,9.882+R(-.004,.004),z,1.554,.041,1.119,pick(['aca38f','b5a587','afa285','a59880']),ROAD,.004)
    for s in [-1,1]:
        p.box(s*5.926,10.189,-39.174,8.569,.62,.409,'837d6c',WALL)
        p.box(s*5.926,10.517,-39.174,8.557,.114,.482,'a59882',ROAD)
        p.box(s*10.061,10.301,-45.909,.341,.801,13.613,'777567',WALL)
    p.finish()

def smoothstep(a,b,v):
    v=max(0,min(1,(v-a)/(b-a)))
    return v*v*(3-2*v)

def shrine():
    p=Part("CourtyardAbove").start((0,9.895,-48.517))
    for j in range(3):p.box(0,.083+j*.15,-2,12.591-.447*j,.181,6.301-.41*j,'948677',ROAD)
    p.box(0,2.128,-2.687,10.478,3.421,4.561,'a7583e',WALL)
    p.box(0,2.018,-.34,5.327,3.264,.231,'442c27',WOOD)
    for i in range(-3,4):
        x=i*1.733
        p.rod((x,.451,.439),(x,3.739,.439),.162,'863b2b',WOOD,12,.134)
        p.rod((x,.453,.439),(x,.697,.439),.219,'817563',ROAD,10)
        for j in range(3):p.box(x,3.216+j*.218,.461,.39+j*.277,.184,.61+.257*j,'795539' if j%2 else '3d6459',WOOD)
        if i in [-1,0,1]:
            for j in range(6):
                a=x+(j-2.5)*.26
                p.box(a,1.897,-.166,.069,2.717,.094,'9b553a',WOOD)
            for j in range(6):p.box(x,1.682+j*.222,-.093,1.402,.042,.052,'8e5732',WOOD)
    p.box(0,3.83,-2.111,11.716,.398,6.599,'77422b',WOOD)
    p.box(0,3.638,1.223,11.641,.149,.12,'385347',WOOD)
    p.box(0,3.839,1.239,2.211,.552,.131,'423634',WOOD)
    for s in (-1,1):
        for j in range(59):
            x=(j-29)*.227
            rise=max(0,abs(x)-4.566)**2*.19
            pts=[(x,4.012+rise,1.55 if s>0 else -5.813),(x,4.14+rise*.774,-2.13+s*2.372),(x,4.567+rise*.46,-2.13+s*1.173),(x,5.264+rise*.23,-2.13)]
            p.pipe(pts,.145,'525552',WALL,7)
        for i in range(4):
            x=s*(5.966+.33*i)
            if i:
                p.rod((s*(x*s-.33),5.341+.125*(i-1)**2,-2.13),(x,5.328+.125*i*i,-2.13),.218,'615e49',WALL,7,.161)
            oval(p,(x,5.328+.125*i*i,-2.13),(.232,.267,.22),'695d45',WALL,0,7,4)
    p.rod((-6.966,5.34,-2.13),(6.966,5.34,-2.13),.226,'776450',WALL,9)
    for s in [-1,1]:
        p.rod((s*2.546,3.727,.739),(s*2.546,3.149,.739),.009,'61261e',FABRIC)
        oval(p,(s*2.546,2.947,.739),(.254,.307,.242),'b3341e',FABRIC,0,14)
        p.rod((s*2.546,2.632,.739),(s*2.546,2.373,.739),.034,'c27933',FABRIC)
    # Iron incense burner and ashes. The two mates sit by the poplar, not facing the hall.
    p.start((0,9.901,-45.129))
    for i in range(3):
        a=tau*i/3
        p.rod((.45*cos(a),0,.45*sin(a)),(.312*cos(a),.51,.312*sin(a)),.074,'4e493b',METAL)
    oval(p,(0,.596,0),(.519,.351,.519),'565342',METAL,0,15,6)
    p.rod((0,.787,0),(0,.929,0),.494,'665c45',METAL,18,.554)
    p.rod((0,.927,0),(0,.938,0),.479,'c1a783',ROAD,18)
    for j in range(16):
        x,z=R(-.307,.302),R(-.279,.284)
        p.rod((x,.937,z),(x+.087*z,R(.956,1.251),z-.066*x),.008,'963c29',WOOD,4)
    for s in [-1,1]:
        p.pipe([(s*.433,.593,0),(s*.618,.654,0),(s*.627,1.083,0),(s*.527,1.097,0),(s*.501,.876,0)],.043,'584d37',METAL)
    p.start((4.738,9.904,-40.578),pi)
    p.box(0,.447,0,2.813,.112,.557,'81725d',WOOD)
    for i in [-1,1]:
        p.box(i*.961,.205,0,.287,.411,.436,'807a6a',ROAD)
    # Two open bottles and the vacant third seat.
    for i in [-1,1]:
        p.rod((i*.111,.506,.117),(i*.111,.684,.117),.047,'db8736',PAINT,11,.038)
        p.rod((i*.111,.683,.117),(i*.111,.726,.117),.039,'c3772e',PAINT,11,.016)
        p.rod((i*.111,.55,.117),(i*.111,.634,.117),.049,'dac994',PAPER,11)
    p.slab(-.448,.51,-.022,.184,.018,.093,'283339',METAL,.013,.003,-.381)
    p.slab(-.448,.52,-.022,.168,.003,.086,'51666a',LAMP,.01,.001,-.381)
    p.finish()
def topography():
    distant();watercourse();steps();shrine()
