"""The same street as in TownStrip08, after the market has folded up.
Shop is shifted east 2.56 m, the summer worktable now against the west wall.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from moon_packets import *
rng.seed(20010930)

def shop():
    p=Part("BorrowedShop")
    storefront(p,.919,7.31,"b5a07f",-.036,red)
    # Moonlight catches several of the small glass panes from inside.
    for x,w,n in [(-1.937,1.416,3),(2.828,3.189,5)]:
        p.box(x,1.66,-.138,w,1.518,.062,log,WOOD)
        p.box(x,1.64,-.178,w-.071,1.422,.032,"40555d",PAINT)
        for i in range(n+1):
            p.box(x+(i/n-.5)*w,1.657,-.216,.057,1.475,.065,dark,WOOD)
        for i in range(n):
            xx=x+((i+.5)/n-.5)*w
            p.box(xx,2.136,-.199,w/n-.055,.331,.008,pick(["4b626a","657b79","596569","685957"]),PAINT)
        for i in (-.7,.31,.71):p.box(x,1.662+i,-.227,w,.049,.082,dark,WOOD)
        p.box(x,.897,-.245,w+.072,.098,.332,shade,WOOD)
    # Cracked white tiles above a band of oil paint.
    for side in [-1,1]:
        x=.919+3.548*side
        for i in range(21):
            for j in range(4):
                p.box(x,.137+j*.283,-.32-i*.294,.064,.278,.289,pick(["657269","73796b","57706a","65736a","616d62"]),WALL)
        for z in (-1.518,-3.482,-5.771):
            p.box(x,2.064,z,.084,1.877,.156,dark,WOOD)
        p.box(x,1.162,-3.168,.098,.091,6.1,edge,WOOD)
    for i in range(18):
        for j in range(16):
            p.box(-2.465+.396*i,-.009,-.191-.405*j,.392,.036,.401,pick(["71645b","70635a","756a5e","695f55","75685d"]),WALL)
    for j in range(76):
        x=u(-1.81,3.719)
        z=u(-6.01,-.353)
        p.box(x,.0098,z,u(.009,.073),.001,u(.003,.016),pick(["786e66","897e6f","675949","8b7c67"]),WALL,u(-pi,pi))
    flake(p,2.369,1.837,-6.477,3.743,1.247,50,peel)
    p.box(2.961,2.158,-6.377,2.291,.113,.206,log,WOOD)
    for i in range(9):
        x=2.083+.218*i
        p.rod((x,2.153,-6.312),(x,1.977,-6.206),.012,bare,METAL)
        rod(p,x,1.719,-6.18,.021,.271,sand,WOOD,7)
        p.slab(x,1.646,-6.183,.181,.211,.079,pick([wood,"a96f47",log]),WOOD,.035,.007,(0,0,u(-.08,.08)))
        p.rod((x,1.646,-6.182),(x,1.646,-6.129),.068,dark,WOOD,9)
    table(p,3.058,-5.738,2.449,1.217,.82,log,"8e9184")
    # Yesterday's chips are in the left tray. The two right slots are
    # occupied only after the player's actual trays leave the oven.
    p.slab(2.28,.838,-5.716,.706,.036,.996,bare,METAL,.017)
    for j in range(8):
        xx=2.28-.198+.192*(j%3)
        zz=-6.069+.262*(j//3)
        moon(p,xx,.859,zz,.093,.069,pick(["8c542d","86471d","73492c"]),"c3854c")
    for z in (-5.44,-6.016):
        for k in (-1,1):p.slab(3.451+k*.276,.837,z,.054,.034,.492,wood,WOOD,.005)
    for j in range(12):
        p.box(u(3.,3.793),.821,u(-6.013,-5.317),u(.009,.119),.001,.005,case,WOOD,u(-.321,.321))
    # Left workbench, its summer mould and two hand-patched flour bags.
    table(p,-2.024,-2.658,1.123,2.318,.826,case,"ad906e")
    p.slab(-2.049,.862,-2.748,1.013,.081,1.945,"bb9160",WOOD,.037)
    for i in range(44):
        p.box(u(-2.51,-1.571),.903,u(-3.588,-1.866),u(.002,.011),.0009,u(.004,.069),pick(["e9daba","ab895e"]),PAPER,u(-pi,pi))
    oval(p,(-2.194,.974,-2.681),(.261,.162,.449),"d6b677",h=9,n=17,rough=.125)
    for i in range(3):
        oval(p,(-1.69,.953,-2.872+.245*i),(.088,.064,.107),pick(["e4bf7f","d6b37e"]),h=6,n=11,rough=.062)
    lathe(p,-1.954,.904,-2.064,[(0,.149),(.19,.225),(.191,.197),(.051,.159)],"597271",METAL,31)
    rod(p,-1.954,1.057,-2.064,.207,.011,"904c31",PAINT,18)
    for i in range(66):
        r=u(0,.17)
        a=u(-pi,pi)
        oval(p,(-1.954+r*cos(a),1.074+u(0,.017),-2.064+r*sin(a)),(.017,.014,.026),pick(["ddbf7c","815437","753b25","b48257","a97043","b99a58","69905e","bc473d"]),n=5,h=3)
    for j in range(4):
        p.slab(-2.323+j*.226,.938,-3.412,.216,.062,.197,log,WOOD,.042)
        rod(p,-2.323+j*.226,.969,-3.412,.074,.007,shade,PAINT,13)
        p.rod((-2.323+j*.226,.938,-3.432),(-2.313+j*.226,.951,-3.68),.03,wood,WOOD)
    for i in range(3):sack(p,4.073-i*.525,.022,-4.563)
    # A recycled label on a returned sack. A piece of tailor's chalk.
    p.box(3.548,.254,-4.329,.331,.168,.012,"756452",FABRIC)
    p.rod((3.327,.019,-4.164),(3.403,.018,-4.152),.011,"dfcda9",PAINT,7)
    basket(p,-2.342,.014,-1.053,.201)
    p.box(3.579,2.057,-6.212,.051,.046,.053,bare,METAL)
    p.finish()

def stall():
    p=Part("CountingTable")
    table(p,3.257,-.716,2.337,.772,.83,log,"90745b")
    for a in range(3):
        for i in range(1+a):parcel(p,2.402+a*.401,.832+i*.118,-.622+u(-.02,.02),pick([thin,paper,roll]),i+a)
    # Balance and odd weights in the gap. A crease in the price sheet.
    p.slab(3.881,.889,-.751,.533,.115,.491,"305752",METAL,.059)
    p.slab(3.872,1.02,-.712,.446,.214,.357,"64847b",METAL,.081)
    p.rod((3.872,1.057,-.862),(3.872,1.057,-.93),.178,"dacfaf",PAINT,31)
    for i in range(27):
        a=tau*i/27
        p.rod((3.872+sin(a)*.139,1.057+cos(a)*.139,-.938),(3.872+sin(a)*.165,1.057+cos(a)*.165,-.938),.0029,soot,METAL,4)
    p.rod((3.872,1.057,-.942),(3.958,1.136,-.942),.006,red,PAINT,6)
    rod(p,3.872,1.177,-.733,.041,.078,edge,METAL)
    p.slab(3.872,1.26,-.737,.546,.028,.411,edge,METAL)
    for i in range(3):rod(p,3.426,.834,-.941+i*.142,.05,.034+.041*i,bare,METAL,9)
    p.slab(2.594,.836,-.96,.538,.009,.229,milk,PAPER)
    for j in range(11):
        p.box(2.584,.843,-1.054+.018*j,.469,.002,.0018,inkblue,PAINT)
    p.box(2.712,.843,-.958,.002,.002,.221,rose,PAINT)
    p.rod((2.417,.85,-1.024),(2.61,.85,-.917),.009,"405f6a",PAINT,7)
    p.finish()

def lane():
    p=Part("AfterMarket")
    p.box(0,-.083,3.851,36,.124,8.894,"54524d",ROAD)
    for i in range(49):
        for j in range(3):
            p.slab(i*.597-13,.0,.359+.426*j,.589,.022,.414,pick(["796d5e","756e62","6b655c","675f57"]),ROAD,.011)
    for k in range(7):
        x=-6.117+2.179*k
        p.box(x,-.009,1.628,2.038,.008,.097,"514c46",ROAD)
        for i in range(9):p.box(x+.117*i,.0,1.689,.093,.006,.162,"3d3c38",ROAD)
    for i in range(364):
        x,z=u(-7.682,9.711),u(.215,6.395)
        p.box(x,.004 if z>1.62 else .013,z,u(.013,.101),.002,u(.008,.029),pick(["806242","574936","423e36","8b7542","6e614f"]),ROAD,u(-pi,pi))
    # Town clinic, beancurd room and little winter-shuttered fronts.
    for x,c,w in [(-6.48,"979582",7.426),(9.053,"a99375",9.065),(-13.89,"a6816f",7.392),(16.195,"b1a487",5.123)]:
        p.box(x,1.492,-3.418,w-.02,3.022,6.695,c,WALL)
        masonry(p,x,-.084,w,.712)
        p.box(x,2.596,.013,w-.136,.479,.116,shade,WOOD)
        for s in [-1,1]:
            window(p,x+s*w*.29,1.641,.031,w*.271,1.229,3)
        for j in range(19):p.box(x-.978+j*.109,1.157,.042,.101,2.336,.135,pick(["604732","6e5138","735239","684a36"]),WOOD)
        gable(p,x,-3.413,w,6.832,3.01)
    for x in [-7.1,5.344]:
        locust(p,(x,0,.729),1137 if x<0 else 1286)
        for j in range(3):
            sack(p,x+.849-.54*j,.017,1.065)
    road_bike(p,(-3.459,.006,.762),-.195)
    p.start((-3.459,.006,.762),-.195)
    p.slab(.276,.867,.238,.279,.126,.174,"889891",METAL,.027,.004)
    p.slab(.276,.929,.238,.286,.026,.182,"a9b4aa",METAL,.03,.004)
    p.slab(.276,.932,.327,.108,.019,.012,"6d827c",METAL,.005)
    for x in [.165,.387]:
        p.pipe([(x,.965,.308),(x,.812,.322),(x,.794,.237),(x,.818,.151),(x,.942,.149),(.276,1.167,.143),(.276,1.165,.176),(x,.965,.308)],.006,"ad6047",FABRIC,6)
    for k in range(13):
        p.box(.164+k*.016,.855+.009*sin(k),.325,.012,.002,.002,"607370",METAL)
    p.start()
    road_bike(p,(-4.621,.012,1.364),.127)
    for x in [-4.939,4.18]:
        rod(p,x,0,1.614,.117,6.587,"5d5950",WALL,12,.08)
        p.box(x,5.984,1.612,.194,.129,1.176,log,WOOD)
        for j in range(3):rod(p,x,5.998,1.162+j*.406,.053,.174,"909489",PAINT,8)
    for i in range(3):
        wire(p,(-4.939,6.144,1.162+i*.406),(4.18,6.144,1.162+i*.406),.343+i*.125,.012)
        wire(p,(4.18,6.144,1.162+i*.406),(14.187,5.021,1.162+i*.406),.652,.009)
        wire(p,(-17.969,5.319,1.162+i*.406),(-4.939,6.144,1.162+i*.406),.92,.011)
    tricycle(p,(4.842,0,4.317),-.226,1)
    p.start((4.842,0,4.317),-.226)
    for i in range(3):
        for j in range(2):parcel(p,-.516+.359*i,.608+.121*j,-.24,thin,i*3+j)
    # Red paper under the name, visible from below the canvas.
    p.box(-.516,.847,-.238,.329,.008,.212,"974730",PAPER)
    for i in range(11):
        p.box(-.658+i*.028,.852,-.239,.004,.002,.192,"b46446",PAPER)
    thermos(p,-.026,.621,.278,red)
    p.start()
    # A thermos, a plate and a stool by the neighbour's window.
    table(p,2.652,1.,2.057,.821,.825,log,"826544")
    p.slab(2.637,.83,1.032,.715,.009,.559,thin,PAPER,.011,.002,.016)
    for s in [-1,1]:p.box(2.637+s*.281,.836,1.032,.007,.001,.498,"cf9867",PAPER)
    for j in range(64):
        p.box(u(2.342,2.927),.837,u(.817,1.268),.007,.002,u(.002,.011),pick([wood,sand,"b7754b"]),PAPER,u(-pi,pi))
    cup(p,3.294,.83,1.123)
    thermos(p,3.481,.83,.84,red)
    basket(p,2.004,.834,1.029,.198)
    bench(p,2.601,.343,1.781)
    bench(p,-2.014,.413,1.546)
    for a in [-.257,.302]:
        p.pipe([(-2.014+a,.306,.503),(-1.996+a,.366,.503),(-2.007+a,.413,.503)],.007,"d4bf91",PAINT,5)
        p.rod((-1.989+a,.41,.566),(-1.997+a,.452,.566),.005,"decc9d",PAINT,5)
    p.pipe([(3.209,2.734,.321),(3.271,2.808,.319),(3.309,2.909,.319)],.012,"cfba9b",PAINT,6)
    # South of the road, the heaps of brick at the grain station.
    for i in range(7):
        x=-12.681+4.377*i
        p.box(x,1.62,11.04,4.377,3.24,5.189,pick(peel),WALL)
        p.start((x,0,8.574),pi)
        window(p,.0,1.596,.162,2.916,1.24,5)
        p.box(.0,.374,.164,4.308,.743,.213,"534b44",WALL)
        p.start()
        gable(p,x,11.04,4.394,5.307,3.21,True)
        for k in range(2):
            x1=x-.96+1.293*k
            p.slab(x1,1.828,8.306,.525,.447,.017,pick(["857554","947348","ad8e59","d79c58"]),LAMP if k==0 and i%2==0 else PAINT,.007)
    for i in range(5):locust(p,(-8.776+4.969*i,0.,7.873),1615+i)
    for i in range(23):
        a=tau*i/23
        oval(p,(cos(a)*u(51.,67.),-6.,sin(a)*u(54.,74.)),(u(12,21),u(12,22),u(13,25)),pick(["373e4a","434c53","43504c","50554f"]),ROAD,h=6,n=13,rough=.114)
    p.finish()

if __name__=="__main__":
    clear()
    shop()
    ovens()
    pump()
    wrapper()
    broken()
    stall()
    lane()
    output("OvenShift08",(.317,1.547,2.976),(.218,1.197,-3.47))
