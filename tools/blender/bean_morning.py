"""Half past four. Two rooms behind the paper windows and the street before dawn.
Keep the jambs, vat centres and the height of the alarm in sync with world/bean_house.gd.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from town_strip import *
from hours import wind_up
from october import basket
rng.seed(19920704)
tin="67675c"
umber="5a4436"
pearl="d9cfb1"
jade="537269"
newspaper="c4b999"
fade="726957"
bean="ba9456"
night="3b4947"

def paper_windows(p):
    # The shop has seen several winters. Whole new panes alongside small patches.
    for side in [-1,1]:
        x=2.41*side
        masonry(p,x,0,2.841,.809)
        p.box(x,.884,0,2.87,.081,.367,umber,WOOD)
        p.box(x,2.719,0,2.87,.881,.27,"b6a683",WALL)
        for j in range(6):
            p.box(x+(j-2.5)*.545,1.613,0,.049,1.419,.089,log,WOOD)
        for y in [.94,1.835,2.284]:
            p.box(x,y,0,2.81,.067,.11,wood,WOOD)
        for j in range(5):
            xx=x+(j-2)*.545
            if side<0 or j!=1:
                p.box(xx,2.056,0,.504,.385,.011,pick([newspaper,"b7b697","bfb898"]),PAPER)
            if (side,j) in [(1,0),(1,1),(-1,3)]:continue
            if j==2:
                # Broken pane mended halfway up, triangular missing piece.
                p.add([(xx-.25,.966,0),(xx+.25,.966,0),(xx+.25,1.671,0),(xx-.037,1.378,.002),(xx-.25,1.43,0)],
                    [(0,1,3,4),(1,2,3)],"bcac8e",PAPER)
                p.box(xx-.177,1.729,0,.14,.152,.009,"526265",PAINT)
            else:p.box(xx,1.384,.0,.51,.843,.013,pick([newspaper,"afae97","c9c2a9"]),PAPER)
            for k in range(3):
                y=u(1.03,1.336)
                c=pick(["cebd99",fade,"a09073"])
                p.box(xx+u(-.172,.172),y,-.009,u(.043,.107),u(.029,.128),.004,c,PAPER,(0,0,u(-.29,.248)))
        # Shutters unhooked and folded out to the side
        p.box(3.895*side,1.542,0,.274,3.184,.451,umber,WOOD)
        p.box(1.002*side,1.586,0,.173,3.241,.359,log,WOOD)
        p.box(.992*side,.126,.03,.249,.265,.381,shade,WALL)
        p.start((.975*side,0,-.051),side*.096)
        for n in range(5):
            p.box(.018*side,1.097,-.16-.164*n,.073,2.14,.161,pick([wood,log,umber]),WOOD)
        for y in [.281,1.268,1.929]:
            p.box(-.036*side,y,-.486,.074,.097,.874,log,WOOD)
        p.box(-.08*side,1.198,-.749,.057,.053,.23,tin,METAL)
        p.start()
    p.box(0,2.74,0,2.105,.937,.265,shade,WALL)
    p.box(0,2.215,0,2.319,.189,.323,dark,WOOD)
    p.box(0,2.613,.156,3.121,.564,.079,umber,WOOD)
    p.box(0,2.613,.213,2.976,.446,.047,"c8b992",WOOD)
    # Small blue cloth on the sill. A sleeping dragonfly.
    p.slab(2.669,.943,-.07,.319,.057,.199,"59727c",FABRIC,.035,.009)
    p.box(2.602,.912,-.186,.171,.134,.016,"576e75",FABRIC,(-.071,0,0))
    p.box(2.602,.867,-.192,.169,.008,.009,pearl,FABRIC)
    p.rod((1.634,1.244,.017),(1.644,1.316,.029),.004,"685d42",WOOD)
    for j in [-1,1]:
        oval(p,(1.64,1.308,.018),(.068,.006,.003),"bdbb98",PAINT,(0,0,.231*j),9,4)

def shell():
    p=Part("Workroom")
    p.box(0,-.108,-5.374,8.136,.18,11.3,"615d53",ROAD)
    for i in range(12):
        for j in range(16):
            x=(i-5.5)*.657
            z=.265-(j+.5)*.677
            p.box(x,-.018,z,.653,.034,.673,pick(["716c5d","797360","6c685b","777461","736d5d"]),ROAD)
    paper_windows(p)
    for s in [-1,1]:
        p.box(s*4.,1.626,-5.36,.214,3.28,10.684,wall,WALL)
        p.box(s*3.94,.475,-5.36,.184,.97,10.684,"6a7463",WALL)
        p.box(s*3.844,.968,-5.36,.031,.043,10.684,"46554b",WOOD)
        p.box(s*3.846,.079,-5.36,.041,.145,10.684,shade,WALL)
        p.box(s*2.494,1.523,-6.592,3.12,3.178,.214,"bbac92",WALL)
        p.box(s*2.494,.448,-6.592,3.12,.953,.264,"607364",WALL)
        p.box(s*.893,1.221,-6.592,.14,2.421,.299,dark,WOOD)
        p.box(s*2.766,1.141,-6.43,.111,2.282,.121,log,WOOD)
        p.box(s*2.639,1.354,-6.393,2.384,.051,.061,wood,WOOD)
        for i in range(21):
            p.box(s*3.837,u(.108,.877),u(-10.5,-.45),.012,u(.017,.088),u(.044,.193),pick([shade,"8a8975","576356"]),WALL)
    p.box(0,2.681,-6.592,2.31,.873,.211,wall,WALL)
    p.box(0,2.262,-6.592,2.267,.136,.287,dark,WOOD)
    p.box(0,1.521,-10.649,8.1,3.202,.246,"b1a78b",WALL)
    p.box(0,.383,-10.496,8.09,.77,.101,"616e5e",WALL)
    window(p,-1.479,1.565,-10.472,3.491,1.261,n=6)
    for i in range(5):
        j=i-.8
        p.box(-2.582+.623*j,2.029,-10.394,.485,.184,.021,"98a7a6",PAPER)
    # Purlins, smoke-blackened rafters, two uneven cords
    p.box(0,3.214,-5.38,8.23,.141,10.883,"564c3e",WOOD)
    for i in range(25):p.box(.33*(i-12),3.08,-5.353,.071,.144,10.895,pick([dark,umber,"4e4235"]),WOOD)
    for z in [.1,-2.937,-6.426,-9.819]:
        p.box(0,2.928,z,8.164,.232,.207,dark,WOOD)
        for s in [-1,1]:
            p.rod((s*3.836,1.945,z),(s*3.087,2.944,z),.069,log,WOOD,8)
    for x,y,z in [(-1.414,2.349,-2.716),(1.117,2.314,-5.487),(-.807,2.173,-8.146)]:
        wire(p,(x,2.516,z),(x-1.137,2.996,z+.511),.088)
        ceiling(p,x,z,y)
    p.finish()

def frame():
    x,z=-1.986,-2.677
    p=Part("Ties")
    table(p,x,z,2.669,1.106,.579)
    p.slab(x,.613,z,2.473,.07,.832,sand,WOOD,.032,.009)
    for s in [-1,1]:
        p.box(x,.694,z+s*.386,2.419,.129,.031,wood,WOOD)
        p.box(x+s*1.171,1.229,z,.128,2.438,.139,log,WOOD)
        p.box(x+s*1.171,.106,z,.229,.249,.219,shade,WALL)
        p.rod((x+s*1.171,2.012,z),(x+s*.767,2.439,z),.036,wood,WOOD,7)
    p.box(x,2.485,z,2.779,.137,.135,dark,WOOD)
    p.box(x,2.429,z,.121,.171,.09,ink,METAL)
    for j in range(8):
        p.box(x-1.03+j*.293,.609,z+.481,.154,.024,.146,log,WOOD)
    for j in range(18):
        k=rng.randrange(3)
        xx=x+[-.703,.619,-.476][k]+u(-.189,.237)
        zz=z+u(-.314,.326)
        oval(p,(xx,.657,zz),(.014,.0089,.011),bean,PAINT,(0,u(-1.,1.),0),7,4)
    bowl(p,x-.868,.65,z-.013,1.331)
    p.finish()
    muslin(x,z)

def work():
    p=Part("Press")
    for i in range(3):
        x=3.357
        z=-7.422-i*1.013
        vat(p,x,z,c=["41382f","413e36","4e4538"][i],s=1.173)
        rod(p,x,.761,z,.38,.021,"665c42",PAINT,22)
        if i==0:
            lid=Part("JarLid")
            rod(lid,0,.0,0,.46,.041,"8c6641",WOOD,16)
            lid.box(0,.059,0,.382,.063,.044,wood,WOOD)
            for j in range(-2,3):
                lid.box(0,.041,j*.128,.879-abs(j)*.074,.003,.008,log,WOOD)
            lid.finish((x,.902,z))
            p.slab(x-.064,.78,z,.29,.103,.249,powder,PAINT,.021,.007)
        else:
            for j in range(4):
                xx=x+.239*(j%2-.5)
                zz=z+.239*(j//2-.5)
                p.slab(xx,.844,zz,.232,.154,.232,powder,PAINT,.012,.007)
                if j==2 and i==1:continue
                for n in range(17):
                    p.box(xx-.099+n*.0123,.9216,zz,.0012,.0008,.211,"decba9",FABRIC,.004*sin(n/1.785))
                    if n%2:p.box(xx,.922,zz-.098+n*.0122,.205,.0008,.0017,"e2cfac",FABRIC,.008*cos(n/3.))
    bench(p,2.297,-.636,1.177)
    table(p,2.377,-5.523,2.847,1.274,.764)
    for i in range(5):p.box(2.404,.797+i*.045,-5.481,1.362,.043,.863,sand if i%2 else wood,WOOD)
    wind_up(p,(1.398,.765,-5.152),-.126,270)
    cup(p,3.432,.766,-5.201)
    thermos(p,3.39,.765,-5.629,rose)
    p.slab(2.433,1.069,-5.461,1.284,.206,.812,"efe2bf",FABRIC,.022,.007)
    for i in range(21):
        p.box(2.431,.976+i*.0095,-5.87,1.251,.002,.002,"c6b18f",FABRIC)
    p.box(2.424,1.226,-5.469,1.36,.101,.834,log,WOOD)
    for j in range(2):
        x=2.09+j*.66
        oval(p,(x,1.381,-5.49),(.286,.147,.311),shade,ROAD,(0,u(-.2,.2),0),11,7,.161)
    for z in [-4.949,-5.991]:
        p.box(2.434,.938,z,1.445,.12,.078,log,WOOD)
    # The clean folded cloth drying over a crossbar.
    for j in range(3):
        x=1.62+j*.67
        p.rod((x,1.381,-6.373),(x,1.446,-6.191),.011,ink)
        p.box(x,1.19,-6.153,.348,.472,.032,pick([pearl,"647c75","b37154"]),FABRIC)
    p.finish()

def fire():
    p=Part("EarlyPot")
    p.box(-3.0,.381,-5.357,1.657,.762,1.729,"626156",WALL)
    for i in range(5):
        for j in range(6):
            p.box(-3.716+.289*i,.062+.126*j,-4.496,.278,.12,.038,pick(["827768","7a6553","6f5a4c"]),WALL)
    for j in range(10):p.box(-3.714+.166*j,.773,-5.345,.161,.056,1.795,"b3ac98",WALL)
    p.box(-3.243,.257,-4.445,.733,.415,.057,black,METAL)
    p.box(-3.278,.219,-4.403,.456,.216,.069,"a54b27",LAMP)
    for j in range(7):
        p.rod((-3.485+j*.058,.08,-4.332),(-3.485+j*.058,.349,-4.332),.011,dark,METAL,5)
    rod(p,-3.59,.81,-6.004,.109,4.463,tin,METAL)
    lathe(p,-2.941,.796,-5.233,[(0,.456),(.168,.713),(.177,.668),(.041,.452)],"343535",METAL,28)
    pool=Part("Stew")
    rod(pool,0,-.022,0,.622,.022,"f4deb2",PAINT,44)
    pool.finish((-2.941,.918,-5.233))
    for i in range(32):
        a=i*tau/32
        oval(p,(-2.941+.579*sin(a),.919,-5.233+.579*cos(a)),(.06,.013,.051),pick(["eee3c5","ffefcb"]),PAINT,n=6,h=3)
    # A chipped wooden scoop, two circling ripples
    scoop=Part("Dipper")
    scoop.rod((.06,0,-.003),(.595,.404,.337),.027,sand,WOOD,10)
    oval(scoop,(.054,.021,-.04),(.131,.027,.087),wood,WOOD,(0,-.44,0),14,6)
    scoop.finish((-2.941,.918,-5.233))
    p.box(-1.61,.283,-5.97,.911,.56,.619,log,WOOD)
    for j in range(7):
        p.box(-1.609,.586+.064*(j%2),-6.279+.098*j,1.052,.061,.106,wood,WOOD,u(-.12,.1))
    for i in range(4):sack(p,-1.295-u(.0,.407),.0,-4.826-.203*i)
    # Long low bench for children, well away from the stove.
    table(p,2.682,-2.567,2.218,1.401,.583,umber,"966840")
    for i in range(5):p.slab(2.681,.591,-3.107+.268*i,2.244,.038,.264,pick(["a4754d","a07752","a4784d"]),WOOD,.014,.003)
    for j in range(22):
        p.box(u(1.729,3.321),.6105,u(-3.154,-1.917),u(.032,.206),.001,.005,pick([log,wood,sand]),WOOD,u(-.07,.07))
    x,z=2.247,-2.498
    # Cold enamel basin with an irregular red line and places the enamel wore through.
    lathe(p,x,.613,z,[(0,.191),(.019,.235),(.092,.278),(.158,.329),(.159,.302),(.046,.235)],"d9d6b9",PAINT,38)
    for h,r in [(.145,.323),(.158,.324),(.087,.277)]:brass_ring(p,(x,.613+h,z),r,.006,red,PAINT,38)
    for k in range(7):
        a=u(-pi,pi)
        oval(p,(x+.321*sin(a),.776,z+.321*cos(a)),(.012,.004,.009),ash,PAINT,n=7,h=4)
    rod(p,x,.741,z,.299,.007,"e1c791",PAINT,43)
    bowl(p,3.169,.614,-2.183,1.48,"a38042")
    cup(p,3.449,.614,-2.714)
    for j in range(9):
        p.rod((3.449+u(-.03,.03),.66,-2.714),(3.421+u(-.073,.107),.871,-2.741+u(-.036,.041)),.005,wood,WOOD)
    # A stool with a missing corner and a child's satchel.
    bench(p,3.256,-1.473,.825)
    p.slab(3.357,.537,-1.46,.417,.129,.27,"59583d",FABRIC,.042,.012)
    p.slab(3.338,.606,-1.436,.303,.032,.247,"656345",FABRIC,.026,.008)
    p.box(3.246,.618,-1.449,.123,.018,.074,pearl,PAPER)
    p.pipe([(3.191,.562,-1.447),(3.082,.572,-1.578),(3.022,.442,-1.652),(2.981,.226,-1.662),(3.116,.16,-1.67),(3.512,.442,-1.671),(3.525,.535,-1.495)],.014,"3d493e",FABRIC)
    p.finish()
    p=Part("Bamboo")
    p.rod((0,0,-.312),(0,0,.508),.009,sand,WOOD,11,.013)
    for j in [0,.26,.365,.396]:p.rod((0,0,j),(0,0,j+.008),.013,wood,WOOD,10)
    p.finish((2.073,.791,-2.5))
    # Skin with creases front and back. The vertex shader keeps the same mesh while lifting.
    p=Part("CurdSkin")
    n=44
    pts=[]
    fs=[]
    for i in range(n+1):
        for j in range(n+1):
            q=(i/n-.5)*2.
            a=(j/n-.5)*2.
            z=.286*q*(1.-.5*a*a)**.5
            x=.286*a*(1.-.5*q*q)**.5
            pts.append((x,.002+u(-.0009,.0009),z))
            v=i*(n+1)+j
            if i*j:fs.append((v-n-2,v-1,v,v-n-1))
    p.add(pts,fs,"f5d898",FABRIC,True)
    p.finish((2.247,.75,-2.498))

def back_room():
    p=Part("Cot")
    table(p,-3.076,-8.664,1.397,2.432,.418,log,wood)
    p.slab(-3.058,.464,-8.688,1.358,.125,2.339,"7f856e",FABRIC,.082,.016)
    p.slab(-2.974,.586,-9.472,.922,.153,.462,"b9ab83",FABRIC,.117,.032,-.105)
    for x in [-3.342,-3.379,-2.623]:
        p.slab(x,.666,-9.473,.018,.008,.334,rose,FABRIC,.004,.001,-.11)
    # Soft cotton falling to the floor, last night’s clothes still tucked beneath it.
    p.slab(-2.979,.597,-8.372,1.228,.186,1.421,"455b64",FABRIC,.154,.031,.071)
    nx,nz=27,19
    pts=[]
    faces=[]
    for i in range(nx+1):
        q=i/nx
        for j in range(nz+1):
            a=j/nz
            t=max(.0,q-.747)
            x=-3.707+1.749*min(q,.744)+.128*(1.-cos(6.194*t))+.033*cos(a*19+q*13.)
            z=-9.143+a*1.514+.054*sin(q*29.)+.083*cos(q*5.)
            y=.691+.036*cos(a*19.+q*13.)+.013*sin(a*28.-q*17.)-.442*(1.-cos(6.194*t))+.043*sin(pi*q)
            pts.append((x,y,z))
            v=i*(nz+1)+j
            if i*j:faces.append((v-nz-2,v-nz-1,v,v-1))
    p.add(pts,faces,"577684",FABRIC,True)
    for a in [1,3,10,16,17]:
        p.pipe(pts[a::nz+1],.006,"a7b1a0",FABRIC,5)
    for k in range(1,24,3):p.pipe(pts[(nz+1)*k:(nz+1)*(k+1)],.003,"879791",FABRIC,5)
    for i in [-1,1]:sandal(p,(-1.911+i*.143,.023,-8.74+i*.101),1.124+i*.281)
    # One child's exercise book and the embroidered plastic watch band.
    table(p,-1.249,-9.895,1.468,.882,.707)
    for j in range(3):
        p.slab(-1.338,.722+j*.032,-9.846,.432,.032,.378,"c9bd9e",PAPER,.009,.002,-.04*j)
    p.box(-1.342,.809,-9.837,.406,.008,.358,"b39559",PAPER,-.067)
    p.box(-1.341,.816,-9.923,.211,.006,.066,"e7dfbe",PAPER,-.067)
    for k in range(2):p.box(-1.36,.821,-9.822+k*.042,.176,.004,.003,"56443c",PAPER,-.067)
    p.rod((-1.629,.719,-9.601),(-1.746,.719,-9.834),.009,rose,WOOD,6)
    cup(p,-.833,.714,-9.878)
    plant(p,-.916,.962,-10.239,.107)
    p.box(-2.806,1.505,-10.315,.8,.722,.06,"536856",WOOD)
    p.box(-2.806,1.524,-10.276,.712,.617,.032,"c9b88f",PAPER)
    # A folding screen with a striped towel.
    for i in [0,1]:
        x=1.297+i*.718
        p.box(x,1.167,-10.14,.71,2.298,.319,log,WOOD)
        p.box(x,1.23,-9.973,.617,2.151,.043,wood,WOOD)
        p.box(1.651+(i-.5)*.153,1.163,-9.918,.044,.156,.066,"897146",METAL)
    p.box(1.836,1.677,-9.859,.361,.848,.034,jade,FABRIC)
    for k in range(3):p.box(1.836,1.306+k*.031,-9.839,.359,.012,.012,pearl,FABRIC)
    p.finish()

def street_view():
    p=Part("BeforeSun")
    p.box(0,-.138,4.025,42,.236,9.01,"6c7168",ROAD)
    for j in range(3):
        for i in range(30):
            x=i*.895-12.78
            p.box(x,-.035,.315+.535*j,.888,.05,.523,pick(["7a7b6f","686b66","666d64"]),ROAD)
    for j in range(17):
        p.box((j-8)*1.157,.031,5.998,1.126,.074,.245,"777369",WALL)
    for j in range(56):
        x=u(-7.,8.)
        z=u(1.889,5.41)
        oval(p,(x,-.029,z),(u(.058,.684),.011,u(.059,.189)),pick(["565957","515450","5f645c"]),ROAD,(0,u(-.151,.173),0),7,3,.27)
    for s in [-1,1]:
        x=7.728*s
        p.box(x,1.521,-2.973,7.667,3.147,6.499,"857a69",WALL)
        window(p,6.169*s,1.368,.309,2.163,1.586)
        gable(p,x,-2.973,7.798,6.583,3.1,True)
        plant(p,4.127*s,0,.967,.293)
        vat(p,5.323*s,.851,c="675946")
        # Concrete post with ceramic insulators and bundled wires.
        x=7.526*s
        rod(p,x,0,4.051,.18,7.836,"575d59",WALL,9,.101)
        for y in [6.693,7.388]:
            p.box(x,y,4.051,.137,.103,1.507,night,METAL)
            for d in [-.582,0,.582]:
                rod(p,x,y,4.051+d,.066,.211,"938b73",PAINT,7)
                if s==-1:wire(p,(x,y+.188,4.051+d),(-x,y+.188,4.051+d),.639+.045*d)
        wire(p,(x,5.972,4.),(1.389*s,3.066,0),.986)
    # Opposite shopfronts. One window lit. Two aprons hung out to dry.
    for j in range(-2,3):
        x=j*5.09+1.428
        p.box(x,1.514,9.57,5.029,3.027,5.511,pick(["887e6b","817765","ada183"]),WALL)
        gable(p,x,9.57,5.073,5.66,3.04,True)
        p.start((x,0,6.748),pi)
        masonry(p,0,0,5.016,.633)
        window(p,1.185,1.433,0,1.988,1.581)
        if j==0:
            for i in range(3):
                p.box(.432+i*.503,1.246,.062,.449,.902,.018,"bf8947",LAMP)
        p.box(-1.161,1.157,.112,1.788,2.393,.173,night,WOOD)
        for i in range(8):
            p.box(-1.911+i*.214,1.093,.236,.205,2.158,.082,pick(["4a564c","49524b","435147"]),WOOD)
        p.box(-1.164,1.224,.293,1.723,.077,.046,dark,WOOD)
        p.box(.01,2.665,.182,4.63,.593,.216,"697467",WOOD)
        p.start()
    locust(p,(-5.367,0,4.823),818)
    locust(p,(6.789,0,4.984),726)
    for s in [-1,1]:
        tricycle(p,(9.767*s,.002,3.72),s*.214,1,False)
        p.box(10.258*s,2.23,2.714,.86,4.53,6.392,"766653",WALL)
        p.box(17.719*s,2.666,9.398,10.26,5.491,8.013,"816854",WALL)
    for i in range(21):
        a=tau*i/21.
        oval(p,(cos(a)*u(49,63),-5.,sin(a)*u(47,65)),(u(12,28),u(11,21),u(12,22)),pick(["435553","465b54","45605c"]),ROAD,n=10,h=5,rough=.158)
    for j in range(8):
        x=6.63*j-25
        p.box(x,4.,21.468,5.986,u(7.1,11.1),6.437,pick(["6a685c","726c62","615f5a"]),WALL)
    for x in [1.617,3.611,5.931]:
        rod(p,x,0,17.817,.287,u(10.74,15.98),tin,METAL,8,.168)
    p.finish()
    p=Part("Rim")
    # A narrow bent wire parcel tray with a folded blanket instead of a cushion.
    road_bike(p,(0,0,0),0)
    p.slab(-.501,.774,0,.375,.126,.213,"9d5842",FABRIC,.056,.018)
    for x in [-.568,-.454]:p.box(x,.841,0,.028,.006,.214,pearl,FABRIC)
    basket(p,.584,.831,.0,.196)
    for j in range(4):
        oval(p,(.611+u(-.046,.044),.951,.076-j*.039),(.086,.054,.032),pick([pearl,"c0a173"]),PAINT,n=9,h=5)
    p.finish((-1.982,0,1.085))
    p=Part("Delivery")
    for i in range(3):
        p.box(0,.161+i*.339,0,1.064,.312,.812,wood,WOOD)
        for j in range(3):
            p.box(0,.059+i*.339+j*.106,.421,1.034,.092,.024,sand,WOOD)
        for s in [-1,1]:
            p.box(.474*s,.161+i*.339,.419,.066,.308,.053,log,WOOD)
    basket(p,.107,1.029,.036,.369)
    p.finish((2.708,0,.875))
    p=Part("Hook")
    p.rod((-5.392,1.077,4.776),(-5.111,1.079,4.587),.009,tin,METAL,8)
    p.rod((-5.111,1.079,4.587),(-5.081,1.125,4.561),.008,tin,METAL,8)
    p.pipe([(-5.174,.907,4.623),(-5.129,1.117,4.599),(-5.052,.938,4.541)],.005,sand,FABRIC)
    for i in range(2):
        for j in range(9):
            a=j/8.
            xx=-5.133+.034*i+.013*sin(a*8.)
            yy=.938-.282*a
            oval(p,(xx,yy,4.553+.018*sin(a*5.)),(.027,.046,.025),pick(["b27638","c18335","c38747"]),PAINT,n=6,h=4)
    p.finish()
    # Uneven leaves, the centre vein follows the material over the sill.
    p=Part("WhistleLeaves")
    for i in range(5):
        x=(i-2)*.123
        tips=[]
        def centre(a):
            z=.133-a*(.282+.018*i)
            y=.026-max(0.,-z-.028)*.79+.021*sin(pi*a)+.005*i
            return V((x+.019*sin(3.116*a+.874*i),y,z))
        p.rod(centre(-.1),centre(.123),.003,"bdc687",WOOD,5)
        for j in range(19):
            a=j/18
            k=centre(a)
            w=(sin(pi*a)**.839)*(.052-.003*i)
            step=u(-.006,.006)
            tips.append(k)
            if j:
                p.add([last,lt,tuple(k+V((w,-.011+step,.0))),k],[(0,1,2,3)],pick(["84a159","94ad62","a1b965"]),FABRIC)
                p.add([last,k,tuple(k+V((-w,-.007-step,.0))),rt],[(0,1,2,3)],pick(["627d42","819950","77924b"]),FABRIC)
                if j%3==0 and j<16:
                    for s in [-1,1]:p.rod(centre(a-.056),k+V((s*w*.881,-.003,-.008)),.0012,"b2bc76",WOOD,4)
            last=k
            lt=k+V((w,-.011+step,.0))
            rt=k+V((-w,-.007-step,.0))
        p.pipe(tips,.0026,"ced793",WOOD,5)
    p.finish((1.861,.931,-.167))

if __name__=="__main__":
    clear()
    shell()
    frame()
    work()
    fire()
    back_room()
    street_view()
    output("BeanMorning08",(.553,1.16,-9.096),(-.391,1.367,-3.533))
