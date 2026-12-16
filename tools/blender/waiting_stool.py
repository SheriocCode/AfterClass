"""The three things on the bench at the end of the bridge.
All three can be lifted. Coordinates in the file are local to the bench.
"""
from pathlib import Path
from random import Random
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from seeds import oval
from stone_fair import carry
from town_strip import moon
from flour_yard import puff
from october import spud

rng=Random(1704)
u,choose=rng.uniform,rng.choice
ocher="9b744e"
timber=["8b5c3d","835134","7e593c","9a714e"]
worn=["ac8762","a27858","72452a","956242"]
red="9d4335"
pale="d4c4a0"
ink="4d4a3e"
navy="4a5958"
thread="a37848"
TOP=.456
DROP=[(.0,TOP,.565),(.018,TOP,.005),(-.012,TOP,-.571)]

def bench():
    p=Part("BridgeSeat")
    for z in [-.699,.703]:
        for s in [-1,1]:
            p.rod((s*.204,.0,z*1.04),(s*.155,.416,z),.041,choose(timber),WOOD,5,.052)
            p.rod((s*.204,.0,z*1.04),(s*.203,.041,z*1.037),.046,"614231",WOOD,5,.046)
        for h in [.138,.362]:
            p.slab(.0,h,z,.433,.051,.057,choose(timber),WOOD,.006,.004)
    p.box(.0,.161,.0,.062,.057,1.547,timber[2],WOOD)
    for s in [-1,1]:
        p.box(s*.148,.357,.0,.048,.096,1.612,choose(timber),WOOD)
    for j in range(3):
        x=(j-1)*.163
        p.slab(x,.431,.0,.159,.05,1.822,choose(timber),WOOD,.013,.006)
        for k in range(21):
            p.slab(x+u(-.072,.072),.4562,u(-.843,.843),u(.002,.006),.0008,u(.035,.129),choose(worn),WOOD,.001,.0001,u(-.032,.029))
        for z in [-.703,.7]:
            p.rod((x,.451,z),(x,.458,z),.005,"47362d",METAL,8)
    for j in range(11):
        p.box(.246,.43,u(-.8,.8),.0016,.008,u(.026,.065),choose(worn),WOOD)
    # Faded paint, a child's initials scratched out with a nail.
    for j in range(14):
        a=u(-.206,.075)
        p.rod((.247,.438,a),(.248,.421,a+u(-.012,.01)),.0016,pale,WOOD,4)
    # Shade the join with the paving. Three separate little patches follow
    # the parcels so no black square is left on the seat when lifted.
    oval(p,(-.022,.001,.021),(.268,.002,.962),"817463",ROAD,n=22,h=4)
    p.finish()
    for i,spot in enumerate(DROP):
        p=Part("BenchShadow"+str(i))
        oval(p,(.0,.001,.0),[(.171,.002,.166),(.199,.002,.225),(.209,.002,.242)][i],"68462e",WOOD,n=21,h=3)
        p.finish(spot)

def red_handle():
    p=Part("Bundle0").start((.0,.0,.0),1.348)
    carry(p,.224,"ae4332","bun",True)
    # The rag on the handle has a little V-shaped tear. Two frayed threads.
    p.rod((-.096,.325,.088),(-.135,.253,.124),.013,"933522",FABRIC,7,.005)
    p.rod((-.096,.325,.088),(-.109,.247,.103),.013,"ad4736",FABRIC,7,.009)
    p.rod((-.109,.247,.103),(-.112,.239,.103),.001,pale,FABRIC,4)
    p.finish(DROP[0])

def parcel():
    p=Part("Bundle1").start((.0,.0,.0),-.136)
    p.slab(.0,.063,.0,.357,.125,.403,"ceae77",PAPER,.018,.015)
    for s in [-1,1]:
        # Stiff folded triangles, darker where the grease comes through.
        p.add([(-.156,.114,s*.202),(.159,.115,s*.202),(.0,.018,s*.205)],[(0,1,2)],"b28e60",PAPER)
        p.box(.041,.127,.0,.081,.003,.395,"b18956",PAPER)
        p.box(.0,.127,.134*s,.334,.003,.024,red,PAPER)
    p.slab(.0,.13,.0,.281,.006,.268,"ddc691",PAPER,.01,.002)
    p.slab(.0,.136,-.008,.274,.003,.256,"a14a31",PAPER,.036,.001)
    p.slab(.0,.14,-.008,.262,.003,.241,"e2c789",PAPER,.033,.001)
    for j in [-1,1]:
        p.pipe([(s*.18,y,j*.124) for s,y in [[-1,.002],[-1,.114],[-.966,.142],[.96,.142],[1,.116],[1,.002]]],.0041,"956436",FABRIC,8)
    p.pipe([(.0,y,s*.205) for s,y in [[-1,.0],[-1,.13],[1,.13],[1,.0]]],.004,"876139",FABRIC,6)
    p.rod((0,.143,-.203),(.0,.143,.204),.004,"a67b43",FABRIC,7)
    p.pipe([(.0,.144,-.121),(.055,.162,-.158),(.063,.147,-.146),(.0,.144,-.121),(-.023,.17,-.18),(-.044,.144,-.146),(.0,.145,-.121),(.091,.158,-.191)],.0048,"905f37",FABRIC,6)
    moon(p,-.026,.144,-.024,.092,.059,detail=True)
    p.start((.058,.143,.114),1.354)
    puff(p,.0,.0,.0,"e4d2b2",True)
    p.finish(DROP[1])

def sleeve():
    p=Part("Bundle2").start((.0,.0,.0),.074)
    # Indigo work coat beneath two potatoes wrapped in the local paper.
    for j,c in enumerate(["354549","465658","4a5754"]):
        p.slab(.018*j-.013,.035+j*.053,.0,.397-j*.016,.069,.456-j*.009,c,FABRIC,.048,.028,.03*j)
    p.slab(-.046,.181,-.064,.253,.021,.251,"c1b399",PAPER,.006,.003,.073)
    for j in range(14):
        x=-.146+j*.014
        for k in range(3):
            p.box(x,.192,-.14+k*.071,.003 if j>1 else .006,.001,u(.031,.069),ink,PAPER)
    p.start()
    spud(p,(-.068,.232,-.102),.059,.138,False,True)
    spud(p,(-.037,.224,.005),.049,-.376,False,True)
    p.start()
    p.slab(.074,.173,.103,.212,.098,.172,"3e494d",FABRIC,.04,.022,-.163)
    p.slab(.149,.199,.131,.122,.069,.156,navy,FABRIC,.026,.016,-.154)
    for j in range(9):
        p.box(.114-.002*j,.235,.069+j*.014,.0013,.002,.008,"9a936f",FABRIC)
    for k in [-1,0,1]:
        p.rod((.147+.007*k,.232,.116),(.157+.006*k,.233,.136),.002,"a39270",FABRIC,6)
    x,z=.162,.132
    p.rod((x,.231,z),(x,.239,z),.016,"9c774b",PAINT,14)
    for a in range(4):p.rod((x+.005*sin(a*1.57),.239,z+.005*cos(a*1.57)),(x+.005*sin(a*1.57),.241,z+.005*cos(a*1.57)),.0018,"342e25",PAINT,6)
    p.finish(DROP[2])

if __name__=="__main__":
    clear()
    bench()
    red_handle()
    parcel()
    sleeve()
    output("ParcelSeat08",(1.244,1.376,.059),(.0,.644,.023))
