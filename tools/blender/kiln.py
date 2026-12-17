"""The back of a borrowed bakery. The oven is open to the night before
Mid-Autumn. Slide one shelf at a time and turn a six-cake tin on its rails.
Y up in metres. Keep the two shelf heights paired with oven_shift.gd.
"""
from town_strip import *
from north_window import cup, lathe, thermos

case="65736a"
edge="929986"
soot="302b2a"
brass="b98a54"
bare="424844"
iron="464540"
cream="d4bf93"
dough="dcc48c"
coal="46342c"

def pastry(p,x,y,z,w=.074,h=.049,pattern=0):
    # A twenty-fluted metal die leaves a crown and a raised, broken stroke
    # round the stamp. Raw colour goes darker in the game material.
    moon(p,x,y,z,w,h,"e5b775","edcd91",True)
    for i in range(10):
        a=tau*(i+.5)/10
        p.rod((x+w*.655*sin(a),y+h-.003,z+w*.655*cos(a)),(x+w*.735*sin(a+.104),y+h,z+w*.735*cos(a+.104)),.0023,dough,PAINT,4)
    colors=["dab77a","e9cb92","d7b173"]
    for i in range(5+pattern):
        a=tau*i/(5+pattern)
        b=a+.38
        p.pipe([(x,y+h+.001,z),(x+w*.4*sin(a),y+h+.002,z+w*.4*cos(a)),(x+w*.49*sin(b),y+h+.003,z+w*.49*cos(b)),(x+w*.39*sin(b+.16),y+h+.002,z+w*.39*cos(b+.16)),(x,y+h+.002,z)],.0031,colors[i%3],PAINT,5)
    rod(p,x,y+h,z,w*.095,.0036,"c9a976",WOOD,7)

def ovens():
    p=Part("BorrowedOven")
    base=-1.184
    p.start((base,0,-4.864))
    for s in [-1,1]:
        for k in [-1,1]:
            p.slab(.953*s,.149,-.561+.412*k,.104,.297,.092,bare,METAL)
            p.rod((.953*s,.065,-.561+.412*k-.061),(.953*s,.065,-.561+.412*k+.061),.066,black,METAL,11)
    p.slab(.162,.541,-.623,2.368,.703,1.262,case,METAL,.038,.012)
    p.slab(.162,1.927,-.623,2.368,.393,1.262,case,METAL,.04,.013)
    for y in [.551,1.917]:
        p.slab(0,y,.034,1.846,.34,.088,bare,METAL,.034)
        p.slab(0,y,.086,1.724,.227,.022,soot,METAL,.019)
        for n in range(7):p.box(0,y-.09+.031*n,.098,1.572,.013,.013,"604c3b",METAL)
        p.rod((-.812,y+.136,.127),(.812,y+.136,.127),.029,dark,WOOD,11)
        for s in [-1,1]:
            p.rod((.777*s,y+.137,.093),(.777*s,y+.137,.143),.032,edge,METAL,8)
    p.box(0,1.31,-1.056,2.05,.901,.392,soot,METAL)
    for s in [-1,1]:
        p.slab(.943*s,1.316,-.569,.138,.958,1.174,case,METAL,.012)
    p.slab(1.162,1.191,-.584,.391,1.831,1.218,case,METAL,.027)
    p.slab(1.155,1.23,.04,.282,1.632,.026,"374741",PAINT,.022)
    for j in range(4):
        y=.653+j*.382
        p.rod((1.15,y,.051),(1.15,y,.072),.082,cream,METAL,24)
        p.rod((1.15,y,.071),(1.15,y,.118),.061,soot,PAINT,14)
        p.slab(1.15,y,.122,.03,.119,.019,black,PAINT,.009,.001,(0,0,-.36*j))
        p.rod((1.055,y+.107,.05),(1.055,y+.107,.072),.019,"c15927" if j in (1,2) else "7b3827",LAMP)
        for m in range(4):p.box(1.113+.032*m,y+.107,.062,.024,.031,.012,cream,PAPER)
    for y in [.894,1.301,1.709]:
        p.box(0,y,-.449,1.784,.034,.928,"5d4d3e",METAL)
        p.slab(0,y,.032,1.951,.043,.046,edge,METAL,.009)
        for z in [-.788,-.682,-.576,-.47,-.364,-.258,-.152]:
            p.rod((-.882,y+.036,z),(.882,y+.036,z),.022,"695744",METAL,10)
            for s in [-1,1]:
                p.rod((s*.84,y-.068,z),(s*.863,y-.068,z),.028,"c4b8a0",PAINT,9)
        for j in range(12):
            p.box(-.787+.144*j,y,.057,.007,.015,.005,soot,METAL)
    # Fold-down door and stay chains. Lower panel stays level as a rest.
    for s in [-1,1]:
        p.pipe([(.937*s,1.61,.018),(.916*s,1.206,.314),(.917*s,.852,.69)],.0093,edge,METAL,5)
        p.box(.906*s,.861,.433,.037,.046,.801,bare,METAL)
    p.slab(0,.837,.446,1.869,.061,.811,iron,METAL,.02)
    p.box(0,.869,.422,1.691,.012,.636,"494641",PAINT)
    p.rod((-.709,.812,.919),(.709,.812,.919),.031,dark,WOOD,12)
    for j in [-1,1]:
        p.rod((j*.665,.828,.852),(j*.665,.812,.924),.027,edge,METAL,9)
    for k in range(2):
        for i in range(4):
            p.slab(-.357+k*.79,2.143+.037*i,-.555,.683,.031,.724,["535957","777773"][i%2],METAL,.013)
    p.finish()
    for i,mount in enumerate([.966,1.373]):
        q=Part("Quartz"+str(i))
        for z in [-.788,-.576,-.364,-.152]:
            q.rod((-.827,.253,z),(.827,.253,z),.012,"e08343",LAMP,9)
        q.finish((base,mount,-4.864))
        q=Part("Rack"+str(i))
        q.slab(0,0,0,.857,.024,.485,"786756",METAL,.014)
        for s in [-1,1]:
            q.box(.418*s,.021,0,.017,.031,.474,"a69373",METAL)
            q.box(0,.021,.234*s,.832,.037,.016,"ad9570",METAL)
            q.rod((-.163,.011,.26*s),(.163,.011,.26*s),.013,coal,WOOD)
            for t in [-.14,.14]:q.rod((t,.014,.226*s),(t,.014,.255*s),.015,edge,METAL)
        for m in range(73):
            q.box(u(-.393,.393),.0126,u(-.204,.204),u(.006,.017),.001,.006,pick([shade,black,sand,oil]),PAINT,u(0,pi))
        q.finish((base,mount,-5.231))
        for k in range(6):
            q=Part("Baking"+str(i*6+k))
            pastry(q,0,0,0,.094,.073,i)
            q.finish((base+.251*(k%3-1),mount+.012,-5.231+(.111 if k>2 else -.111)))

def pump():
    # An old pneumatic press with air hose, stitched belt and tin guards.
    x,y,z=.949,.82,-5.548
    p=Part("OldPump")
    table(p,x,z,1.572,1.377,y,ink,"9d9683")
    p.start((x,y,z))
    p.slab(0,.032,.088,.566,.055,.679,"546e65",METAL,.083)
    for s in [-1,1]:
        rod(p,.21*s,.041,-.044,.025,.692,"aaa995",METAL)
        rod(p,.21*s,.047,-.044,.058,.126,"37635e",METAL)
    p.slab(0,.675,.036,.56,.113,.43,"4b7669",METAL,.034)
    rod(p,0,.672,.139,.108,.25,case,METAL,21)
    rod(p,0,.913,.139,.121,.04,brass,METAL,19)
    rod(p,0,.065,.171,.158,.052,edge,METAL,21)
    p.pipe([(0,.918,.139),(-.32,1.018,.069),(-.409,.771,.1),(-.435,.297,.003),(-.508,-.038,-.21),(-.603,-.44,-.512),(-.516,-.696,-.906),(-1.215,-.717,-.915)],.019,"423b32",PAINT,7)
    for i in range(4):
        p.rod((-.613,.081,-.35+.22*i),(-.599,.081,-.27+.22*i),.082,brass,METAL,10)
    p.slab(.357,.128,.353,.159,.121,.168,ink,METAL)
    rod(p,.357,.195,.353,.051,.043,red,PAINT,14)
    p.finish()
    p=Part("StampHead")
    rod(p,0,.07,0,.042,.528,"979d95",METAL)
    rod(p,0,0,0,.136,.127,"947956",METAL,20)
    for m in [0,.085,.114]:brass_ring(p,(0,m,0),.135,.007,"c5aa75")
    p.finish((x,1.225,z+.171))
    p=Part("PumpCake")
    pastry(p,0,0,0,.103,.074,1)
    p.finish((x,y+.119,z+.171))
