"""North campus breakfast hall. Godot Y-up in metres, from the south lobby looking north.
Run with Blender 4.5 LTS -b --factory-startup --python-exit-code 1 -P tools/blender/canteen.py.
"""
from pathlib import Path
import random,math,sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
from messware import cabinets, bowls, seating, serving

clear()
rng=random.Random(711)
tiled=['80a99e','94b1a2','9ebab0','7ca49a','87ac9e','8eaca4']
alum='a9b4a9'
enamel='436962'
iron='435456'
white='ede2c8'
warm='ffe2a0'
wall='cecbb4'
paint='38645d'
black='253033'
frame='315b57'
red='a74732'
q=Part('Terrazzo')
q.box(0,-.2,.71,20.8,.383,18.17,'898f87',ROAD)
for i in range(26):
    for j in range(22):
        x=-10.24+.8*i+.4
        z=-8.+.8*j+.4
        c=rng.choice(['a9ada1','acb1a4','a6afa5','bbb8a9','aab4a7'])
        if i in (1,24) or j in (2,19):c='70877b'
        q.box(x,-.009,z,.795,.018,.796,c,ROAD)
q.box(0,-.034,9.737,21,.068,.33,'88958d',ROAD)
q.finish()
q=Part('CanteenHall')
q.box(0,4.549,.92,20.8,.21,18.11,'c8c9b7',WALL)
for x in [-9.81,-5.,0.,5.,9.81]:
    q.box(x,4.183,.8,.423,.68,17.744,'c5c3b3',WALL)
    q.box(x,3.846,.8,.464,.05,17.744,'e4dcc4')
for z in [-7.5,-3.953,.86,5.7,9.46]:
    q.box(0,4.272,z,20.5,.367,.36,'c8c7b3',WALL)
    q.rod((-9.79,4.031,z+.21),(9.91,4.031,z+.21),.042,'9b674d',METAL)
    for x in [-9.83,9.83]:
        q.box(x,2.16,z,.53,4.495,.55,'bcbea6',WALL)
for x in [-4.115,4.115]:
    for z in [.74,5.813]:
        q.box(x,2.105,z,.471,4.343,.473,'dfd7bf',WALL)
        q.box(x,.74,z,.51,1.48,.517,'7aa89f')
        for y in [.21,.421,.632,.843,1.054,1.265,1.479]:q.box(x,y,z,.516,.012,.524,'9abfb1')
        q.box(x,1.503,z,.543,.074,.545,enamel)
        q.box(x,.071,z,.557,.142,.548,'465e57',ROAD)
        q.box(x,2.552,z+.244,.314,.624,.046,red)
        q.box(x,2.55,z-.245,.314,.624,.046,'325d55')
        q.rod((x,3.732,z),(x,3.656,z+.481),.057,iron)
        q.box(x,3.637,z+.45,.611,.023,.33,iron)
        q.box(x,3.363,z+.467,.548,.536,.184,'424947')
        for i in range(12):
            q.box(x,3.186+i*.03,z+.572,.467,.014,.014,'888d81')
# Cool glass and warm outside on the whole western side.
for side in [-1,1]:
    x=10.212*side
    q.box(x,.49,.82,.34,1.,17.478,'98a89d',WALL)
    q.box(x,3.99,.82,.34,.934,17.478,'d4ceba',WALL)
    q.box(9.94*side,.958,.82,.37,.094,17.483,'d9cdb0',ROAD)
    q.box(10.001*side,.081,.82,.14,.162,17.543,'4e6f67',METAL)
    q.box(9.934*side,1.064,.82,.032,.088,17.523,frame,METAL)
    for i in range(26):
        z=-7.667+i*.671
        q.box(x-.188*side,2.261,z,.114,2.569,.056,'3b605b',METAL)
    for y in (1.712,2.81,3.49):
        q.box(x-.188*side,y,.82,.124,.074,17.533,'476661',METAL)
        q.box(x-.259*side,y+.038,.82,.029,.019,17.52,alum,METAL)
    for j in range(6):
        zz=-6.4+j*2.688
        q.rod(((x-.22*side),1.964,zz),((x-.22*side),2.192,zz),.015,iron)
        q.box(x-.237*side,2.07,zz,.06,.172,.027,iron)
for z in [-6.88,-4.5,-2.121,.236,2.62,5.012,7.43,9.494]:
    q.box(-9.891,2.17,z,.281,4.322,.121,wall,WALL)
    q.box(-9.872,1.,z,.312,1.824,.167,'7a9a8d',WALL)
for zz in [-4.91,.215,4.97]:
    for i in range(26):
        z=zz+i*.108-.974
        q.box(-9.78,.476,z,.23,.701,.083,'b8b5a3',METAL)
        q.box(-9.65,.452,z,.013,.498,.044,'989b91',METAL)
    for y in [.167,.773]:
        q.rod((-9.762,y,zz-1.12),(-9.762,y,zz+1.866),.057,'8e9185')
q.rod((-9.648,.157,-7.),(-9.648,.157,9.614),.035,'865543')
# Hall's east exit and return bay, a bakelite clock at the far end.
for x,z,angle,length in [(9.845,5.527,-pi*.5,8.198),(9.845,-5.33,-pi*.5,4.702),(.0,9.616,pi,20.24),(.0,-7.622,0.,20.5)]:
    q.start((x,0,z),angle)
    q.box(0,2.249,0,length,4.498,.28,wall,WALL)
    q.box(0,.765,.165,length,1.534,.063,'598577')
    num=round(length/.357)
    for t in range(num):
        for j in range(4):q.box((t+.5-num*.5)*(length/num),.251+j*.35,.208,length/num-.008,.344,.024,rng.choice(tiled))
    q.box(0,1.519,.213,length,.097,.04,enamel)
    q.box(0,.06,.203,length,.12,.08,iron)
q.start()
# Recess exit behind the door leaves for cool daylight.
q.box(10.568,2.18,-.835,.294,4.466,4.535,'587c7c')
q.box(9.831,3.885,-.839,.29,1.501,4.603,wall,WALL)
q.box(9.571,2.69,-.831,.356,.46,4.839,paint)
for z in [-1.98,.286]:
    q.box(9.693,1.246,z,.119,2.489,2.225,'24615d')
    q.box(9.61,1.576,z,.056,1.516,1.896,'a2bbc1')
    q.box(9.568,1.611,z,.032,.088,1.92,'617b78',METAL)
    for zz in [-.767,.767]:
        q.box(9.548,1.52,z+zz,.047,1.412,.025,'dcd1b7',METAL)
    q.box(9.613,.492,z,.051,.525,1.89,'92a8a1',METAL)
    q.box(9.568,1.391,z,.067,.193,1.899,'9e4726')
    q.box(9.552,.154,z,.067,.081,2.07,alum,METAL)
    off=.779 if z<0 else -.779
    q.pipe([(9.54,.912,z+off),(9.417,.94,z+off),(9.417,1.398,z+off),(9.54,1.421,z+off)],.033,iron)
for z in [-3.056,1.441,-.825]:
    q.box(9.641,1.26,z,.317,2.524,.092,'3b605f')
q.box(9.4,3.247,-.81,.188,.334,1.341,'288063',LAMP)
q.box(9.298,3.233,-.81,.036,.253,1.24,'205349')
for z in [-3.53,1.947]:
    q.box(9.563,2.22,z,.033,.92,.577,'ddd8bf',PAPER)
    q.box(9.54,2.571,z,.028,.197,.562,'a74d3d',PAPER)
q.box(0,3.087,9.382,12.834,.764,.124,'a23826',FABRIC)
q.box(7.576,2.176,9.379,2.296,1.042,.157,'bc9464',WOOD)
q.box(7.574,2.164,9.28,2.187,.946,.071,'355755')
for k in range(5):
    q.box(6.739+.421*k,2.121,9.228,.35,.683,.012,rng.choice(['e7d7aa','d7d0b3','eac598']),PAPER)
for x in [-8.34,-6.237]:
    q.box(x,1.291,9.087,.856,2.539,.452,'3f625e',METAL)
    q.box(x,1.471,8.79,.746,1.803,.172,'243638')
    for i in range(16):
        q.box(x,.743+i*.092,8.697,.624,.044,.026,'77968c')
    q.box(x,.357,8.71,.577,.203,.07,'818d82')
q.finish()
q=Part("SteelRoof")
for z in [-5.05,-2.051,.932,3.801,6.748,8.866]:
    for ix,x in enumerate([-7.62,-2.536,2.537,7.624]):
        for s in [-1,1]:
            q.rod((x+.45*s,4.411,z),(x+.45*s,3.557,z),.009,'464d48')
        q.box(x,3.51,z,1.332,.079,.29,'65716e',METAL)
        q.box(x,3.462,z,1.303,.038,.297,'d4dad0',METAL)
        for zz in [-.089,.089]:
            q.rod((x-.588,3.433,z+zz),(x+.588,3.433,z+zz),.024,'d5e6d5' if ix%2 else 'e2e5cb',LAMP,8)
            for v in [-.61,.61]:q.box(x+v,3.429,z+zz,.047,.071,.06,iron)
for z in [-.747,2.328,7.893]:
    for x in [-5.,0.,5.]:
        q.rod((x,3.943,z),(x,3.262,z),.022,'556865')
        q.rod((x,3.241,z),(x,3.376,z),.116,'586865',METAL,16,.059)
        for i in range(3):
            a=tau*i/3+.8
            q.slab(x+.427*cos(a),3.228,z-.427*sin(a),.734,.022,.142,'616a64',METAL,.039,.005,a)
q.finish()
q=Part("NorthCourts")
q.box(-15.,-.17,0,10.,.22,45.,'a19775',ROAD)
q.box(-38.,8.16,.72,8.,16.781,61.,'b6ad95',WALL)
for j in range(5):
    for i in range(19):
        z=-28.08+i*3.025
        q.box(-33.91,1.921+3.216*j,z,.12,1.87,2.221,rng.choice(['60706f','828077','a59f91']))
        for k in range(3):q.box(-33.773,1.956+3.216*j,z+.577*(k-1),.062,1.887,.046,'b7b69e')
        if i%3==1:q.box(-33.539,.989+3.216*j,z,.67,.217,2.71,'bdbbac')
for i in range(19):
    x=-rng.uniform(15.8,25.)
    z=-26.+i*3.062
    top=rng.uniform(6.,13.)
    q.rod((x,-.6,z),(x+.08,top,z),.159,'645a47',WOOD,7,.046)
    for it in range(12):
        y=rng.uniform(1.21,top-.842)
        l=rng.uniform(.241,1.34)
        a=rng.uniform(0,tau)
        end=(x+l*cos(a),y+.62*l,z+l*sin(a))
        q.rod((x,y,z),end,.047,'645941',WOOD,5,.014)
        for t in range(4):
            ax=x+.9*l*cos(a)+rng.uniform(-.451,.488)
            az=z+.9*l*sin(a)+rng.uniform(-.525,.548)
            h=y*.973+l+rng.uniform(-.104,.57)
            q.box(ax,h,az,.4,.23,.494,rng.choice(['8f9149','a3934d','77622e','cc9344','b4a656','b38041']),FOLIAGE,(rng.random(),a,rng.random()))
q.finish()
q=Part("CrimsonBooths")
for j in range(3):
    x=(j-1)*5.68
    cabinets(q,x,j,rng)
q.finish()
q=Part("OtherBooths")
for x in [-9.244,9.245]:
    q.box(x,1.976,-5.905,1.476,3.954,.497,'b0b8a4',WALL)
    q.box(x,1.956,-5.59,1.153,1.794,.15,'966843',WOOD)
    q.box(x,1.956,-5.508,1.057,1.722,.044,'345f54')
    for i in range(5):q.box(x,2.299-i*.241,-5.477,.893,.006,.014,'d6c797')
# Guidance rails for the three window queues preserve the two cross-aisles.
for x in [-8.349,-2.834,2.834,8.319]:
    for z in [-4.992,-2.112]:
        q.rod((x,0,z),(x,.058,z),.132,'363f3c',METAL,12,.115)
        q.rod((x,.026,z),(x,.891,z),.035,'9da4a1',METAL,10)
        q.rod((x,.653,z),(x,.742,z),.038,'a25239',METAL,10)
    q.rod((x,.891,-4.99),(x,.891,-2.112),.037,'a8b1aa')
    q.rod((x,.439,-4.99),(x,.439,-2.112),.029,'8a9896')
    q.box(x,.847,-2.129,.225,.121,.033,'8d4932')
for x in [-5.68,0.,5.68]:
    for i in range(4):
        q.box(x,.001,-4.451+.81*i,1.072,.003,.057,'eaa840',PAPER)
        for j in [-1.,1.]:
            q.slab(x+j*.104,.0027,-4.169+.81*i,.079,.0034,.186,'d29637',PAPER,.036,.0003,j*.194)
            q.slab(x+j*.088,.0027,-4.04+.81*i,.061,.0034,.064,'c58f37',PAPER,.018,.0003,j*.193)
# Return sink. Wet tray rack and flasks to the side.
q.start((9.188,0,5.066),-pi*.5)
q.box(0,.072,0,4.815,.148,.914,'566863',METAL)
q.box(0,.51,0,4.654,.832,.836,'779288',METAL)
q.box(0,.949,0,4.881,.073,1.022,'a0afaf',METAL)
q.box(0,.989,.475,4.85,.082,.044,'d3d0bd',METAL)
q.box(0,1.695,-.33,4.42,1.345,.08,'bad1bf')
q.box(0,2.401,-.33,4.71,.486,.137,'275a56')
for i in range(18):
    q.slab(-1.,1.052+.019*i,0,.391,.022,.306,'98a4a0',METAL,.044)
for i in range(5):
    q.rod((.716+.17*i,.953,.26),(.716+.17*i,1.154,.26),.086,'aeb3a5',METAL,14)
    for j in range(8):
        x=.716+.17*i+rng.uniform(-.041,.041)
        q.rod((x,1.131,.257),(x+rng.uniform(-.079,.079),1.343,.243),.006,'744828',WOOD,6)
for x in [-1.861,-.393,.181,1.804]:
    q.pipe([(x,1.25,-.367),(x,1.37,-.199),(x,1.42,-.03),(x,1.39,.052),(x,1.307,.061)],.024,'bdc4b9')
q.finish()
seating(rng)
bowls(rng)
serving(rng)
output('Breakfast06',(1.26,1.57,4.52),(-2.57,1.36,-5.1))
