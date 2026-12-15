"""Saturday sketch class and music shop turnoff in the county town, Nov 11, 2000."""
from pathlib import Path
from random import Random
from math import atan
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
from backstreet import barber, hotfood, produce, entrance, bookstall
clear()
rng=Random(714)
pick=rng.choice
u=rng.uniform
def ground(z): return min(2.34,.052*max(0,z+17))
asphalt='666768'; trim='e0d3be'; red='9c3f34'; pine='376b66'; iron='354642'
slate='535e62'; blue='396882'; yellow='e8b85d'
def road():
    p=Part("WillowRoad")
    for z0,z1,slope in [(-27,-17,0),(-17,28,.052),(28,50,0)]:
        z=(z0+z1)*.5
        length=(z1-z0)*(1+slope*slope)**.5
        p.start((0,ground(z),z),(-atan(slope),0,0))
        p.box(0,-.107,0,39,.202,length+.035,asphalt,ROAD)
        p.box(0,-.006,0,7.95,.012,length,'686863',ROAD)
        for s in [-1,1]:
            p.box(s*9,.007,0,9.63,.128,length+.015,'a39c8a',ROAD)
            p.box(s*3.51,.003,0,.09,.004,length,'b8b393',PAINT)
            p.box(s*4.075,.011,0,.208,.18,length,'b0ae9d',WALL)
            for j in range(int(length)):
                p.box(s*4.095,.093,j-length*.5,.207,.017,.964,pick(['c4bcad','bfb5a6','b7ae9e']),WALL)
            for j in range(int(length//4)):
                x=3.82*s
                dz=j*4-length*.5+.57
                p.box(x,.005,dz,.265,.01,.479,'252b2c')
                for k in range(7):p.box(x,.013,dz-.19+.063*k,.261,.016,.023,slate,METAL)
    p.start()
    for j in range(14):
        z=-15+j*3.36
        p.box(0,ground(z)+.004,z,.109,.004,1.62,'d6b978',PAINT,(-atan(.052),0,0))
    for i in range(-6,7):
        p.box(i*.561,.002,-18.45,.28,.006,1.52,'c3bfae',PAINT)
        p.box(i*.561,2.343,30.7,.28,.006,1.52,'b7b09f',PAINT)
    # Tawny piles collect in the gutter, the wind scatters a few into the lane.
    for s in [-1,1]:
        for j in range(720):
            z=u(-23,32)
            x=(3.92-u(.06,.83)**2)*s if j%7 else s*u(.06,3.51)
            y=.012+ground(z)
            a=u(0,tau)
            w=V((.071*cos(a),.001,.071*sin(a)))
            h=V((-.035*sin(a),.001,.035*cos(a)))
            t=V((x,y,z))
            p.add([t+w,t+h,t-w,t-h],[(0,3,2,1)],pick(['ab7538','8e542b','cf9034','865723','a18242','a87143']),PAPER)
    # Rusted school boundary and bakery deflecting the view at the crest.
    for i in range(-9,10):
        p.box(2.09*i,3.65,37.16,2.08,2.62,.32,'b89479',WALL)
        p.box(2.09*i,5.008,37.16,2.09,.139,.476,'777363',WALL)
        p.box(2.09*i-1,3.714,37.16,.24,2.781,.51,'aa7355',WALL)
    for i in range(4):
        p.box(1,3.47+i*3.08,43.05,32,2.962,6.4,'b9ab96',WALL)
        for j in range(10):
            x=j*3.1-12.9
            p.box(x,3.73+i*3.08,39.84,2.52,1.87,.071,slate)
            for s in [-1,1]:p.box(x+.44*s,3.73+i*3.08,39.788,.048,1.87,.069,trim)
        p.box(1,4.979+i*3.08,43.05,32.34,.192,6.81,'e2d9b8',WALL)
    p.finish()
road()
def tree():
    p=Part("PlaneTrees")
    q=Part("Autumn")
    for s in [-1,1]:
        for j in range(9):
            z=-21.6+j*7.23+(.82 if s>0 else -.14)
            if s<0 and j==5:z+=2.73
            x=s*u(4.44,4.87)
            y=ground(z)+.072
            origin=V((x,y,z))
            p.start(origin)
            p.box(0,.057,0,.817,.112,.89,'a99478',WALL)
            p.box(0,.112,0,.689,.013,.73,'544537',ROAD)
            bark=pick(['57473a','554c42','635447'])
            p.rod((0,0,0),(.035,1.06,.02),.222,'c7c4aa',WALL,9,.176)
            p.rod((.035,1.06,.02),(.044,1.144,.026),.178,'973f30',PAINT,9,.175)
            top=V((u(-.26,.25),u(2.32,2.86),u(-.18,.18)))
            p.rod((.044,1.131,.026),top,.176,bark,WOOD,9,.152)
            for b in range(5):
                a=1.26*b+u(-.4,.4)
                t=top+V((cos(a)*u(.53,1.17),u(.95,2.55),sin(a)*u(.57,1.21)))
                p.rod(top,t,.094,bark,WOOD,6,.056)
                for k in range(3):
                    angle=a+u(-.66,.86)
                    end=t+V((cos(angle)*u(1.,2.34),u(1.21,2.7),sin(angle)*u(1.,2.51)))
                    p.rod(t,end,.053,bark,WOOD,5,.016)
                    p.rod(t.lerp(end,.58),t.lerp(end,.61)+V((u(-.94,.91),u(.51,1.25),u(-.75,.7))),.025,bark,WOOD,4,.006)
                    # Uneven patches of foliage, a few bare branches already.
                    for n in range(39 if b!=3 else 12):
                        center=origin+t.lerp(end,u(.42,1.1))+V((u(-.88,.88),u(-.63,.77),u(-1.1,1.1)))
                        a0=u(0,tau)
                        w=V((cos(a0),u(-.44,.44),sin(a0)))*u(.124,.417)
                        h=V((-sin(a0),u(-.91,.8),cos(a0)))*u(.071,.231)
                        c=pick(['bd8436','c89f4a','8c7638','84692d','987137','c59948','9d8036','8c8b42','a9984b'])
                        q.add([center+w,center+h,center-w,center-h+V((0,.048,0))],[(0,1,2),(0,2,3)],c,FOLIAGE)
    p.finish()
    q.finish()
tree()
def utilities():
    p=Part("Lines")
    for s in [-1,1]:
        for i in range(5):
            z=i*14-24.19
            x=5.562*s
            y=ground(z)+.05
            p.start((x,y,z))
            p.rod((0,0,0),(.012,9.17,0),.147,'928b78',WALL,9,.077)
            for k in range(6):
                p.rod((0,.09+k*.166,0),(0,.255+k*.166,0),.15-k*.0012,iron if k%2 else 'd6ab43',sides=9)
            for h in [7.96,8.84]:
                p.box(0,h,0,2.36,.112,.092,iron,METAL)
                for k in [-1,-.65,.65,1]:
                    p.rod((k,h,0),(k,h+.177,0),.048,trim,PAINT,6)
                    if i<4:
                        pts=[]
                        for d in range(10):
                            t=d/9
                            pts.append((k,h+.134+(ground(z+14)-ground(z))*t-.614*sin(pi*t),14*t))
                        p.pipe(pts,.014,iron,METAL,4)
            p.pipe([(0,5.23,0),(-.26*s,5.58,0),(-2.55*s,5.832,0)],.044,iron,METAL,7)
            p.slab(-2.41*s,5.77,0,.688,.109,.293,"566561",METAL,.123,.023,steps=3)
            p.slab(-2.41*s,5.714,0,.572,.045,.231,"e8ded1",PAINT,.1,.015,steps=3)
            if i in (1,2,4):
                for k in range(2):
                    p.pipe([(0,7.3+k*.13,0),(-2.8*s,6.78+k*.13,0),(-5.562*s,6.62+k*.13,0),(-8.36*s,6.79+k*.13,0),(-11.124*s,7.3+k*.13,0)],.017,iron,METAL,5)
    p.finish()
utilities()

def shops():
    # Six-metre bays, all storefronts face the road (+local Z). A residential floor rhythm above.
    p=Part("Shopfronts")
    q=Part("BehindShops")
    awnings=['9d4438','4f797a','a55c39','537360','3a607a','925242','367777','804036','596c73','966d35']
    for s in [-1,1]:
        for j in range(10):
            z=-21+j*6.0
            x=s*7.65
            y=ground(z)+.08
            p.start((x,y,z),-s*pi/2)
            q.start((x,y,z),-s*pi/2)
            levels=pick([2,3,4,4,5])
            plaster=pick(['baa991','b48a6f','c2b6a7','ac987f','b3b099','b6a18b'])
            color=awnings[(j+(3 if s>0 else 0))%10]
            if s==-1 and j==6:
                entrance(p)
            else:
                p.box(0,1.473,-3.71,5.998,3.52,7.358,plaster,WALL)
                p.box(0,.061,.129,5.902,.283,.702,'96928a',WALL)
                p.box(0,1.433,.017,5.374,2.18,.062,pick(['465354','3b4746','5b676a','363837']))
                for k in range(-2,3):
                    p.box(k*1.314,1.404,.063,.064,2.37,.074,'ddd2ad',METAL)
                    p.box(k*1.314,.526,.074,1.309,.598,.038,'727c69',METAL)
                p.box(0,2.042,.073,5.31,.042,.059,'c9bfad',METAL)
                p.box(0,1.324,.099,1.373,2.064,.049,pine,METAL)
                p.box(0,1.411,.134,1.192,1.666,.035,'303a3b')
                p.box(0,1.845,.159,1.233,.053,.018,'afa787')
                p.rod((.468,.891,.21),(.468,1.286,.21),.016,trim)
                for k in [-1,1]:
                    p.box(k*2.868,1.502,.019,.246,3.181,.228,'cdc3a9',WALL)
                p.slab(0,2.873,.191,5.747,.154,.727,color,METAL,.023,.009,(pi/2,0,0))
                for h in [2.556,3.184]:p.box(0,h,.27,5.68,.023,.017,'d3c486',METAL)
                if j%3!=2:
                    for k in range(15):
                        tone=color if k%2==0 or j%2 else 'e1cc95'
                        p.box((k-7)*.367,2.391,.507,.369,.026,1.08,tone,FABRIC,(.24,0,0))
                        p.box((k-7)*.367,2.181,1.025,.369,.166,.036,tone,FABRIC)
                if j%3==1 and not (s>0 and j==4):
                    # Roller shutter and spring barrel
                    p.box(1.708,1.336,.155,1.937,2.27,.083,'64776c',METAL)
                    for k in range(25):
                        p.box(1.708,.28+k*.087,.203,1.936,.015,.018,'849389',METAL)
                if (j%4==1 or j==6) and not (s<0 and j==5):
                    # Small freezers advertising ice cream, enamel edge and fluted grille.
                    p.slab(-1.609,.567,.865,1.369,.835,.679,'e2d7bf',METAL,.034,.006)
                    p.slab(-1.609,.989,.865,1.39,.044,.713,color,METAL,.027,.005)
                    p.box(-1.609,.617,1.207,1.294,.393,.011,color)
                    for k in range(11): p.box(-2.099+.064*k,.315,1.211,.039,.099,.01,'8a877d')
                if (s,j) in [(-1,5),(1,4)]:barber(p,s)
                if (s,j) in [(1,1),(1,6),(-1,2),(1,8)]:hotfood(p,s,j)
                if (s,j)==(-1,3):bookstall(p)
                if (s,j)==(1,0):produce(p,((x,y,z),-s*pi/2))
            for l in range(levels):
                cy=3.292+l*2.955
                q.box(0,cy+1.44,-3.708,5.996,2.98,7.44,plaster,WALL)
                q.box(0,cy,.126,6,.154,.558,'d1c8ad',WALL)
                q.rod((2.751,cy,.117),(2.751,cy+2.971,.117),.052,'7c786b',sides=6)
                for slot in [-1,1]:
                    cx=1.384*slot
                    tint=pick(['3e535c','576565','5a6563','495455','536367','454a49'])
                    q.box(cx,cy+1.491,.046,2.194,1.828,.117,tint)
                    for k in [-1,0,1]:
                        q.box(cx+k*.705,cy+1.491,.114,.059,1.89,.046,'ddd2b6',METAL)
                    for k in [.588,1.874,2.378]:q.box(cx,cy+k,.118,2.236,.053,.092,'d5ccb6',METAL)
                    if (l+j+slot)%3==0:
                        q.box(cx+.253,cy+.441,.297,.872,.516,.396,'c8c2af',METAL)
                        q.rod((cx+.148,cy+.441,.476),(cx+.148,cy+.441,.503),.189,'656863',METAL,12)
                        for k in range(5):q.box(cx+.146,cy+.321+k*.055,.509,.332,.014,.009,'bab6a3',METAL)
                    elif j%3==2 or l%3==1:
                        q.box(cx,cy+.309,.543,2.53,.186,1.18,'c7bba4',WALL)
                        q.box(cx,cy+.676,1.067,2.507,.612,.092,'a0785f',WALL)
                        q.box(cx,cy+1.123,1.08,2.533,.061,.067,iron,METAL)
                        for k in [-1.,-.5,0,.5,1.]:q.box(cx+k,cy+1.018,1.078,.033,.23,.033,iron,METAL)
                        if l%2==0:
                            q.rod((cx-1,cy+2.23,.763),(cx+1,cy+2.13,.763),.009,iron,sides=4)
                            for k in range(3):
                                q.box(cx-.578+.526*k,cy+1.785,.752,.464,.784,.034,pick(['7e3d3a','e9dcc5','7a8e8d','528697','655858']),FABRIC,(.046,0,.065))
            height=levels*2.955+3.285
            q.box(0,height+.18,-3.492,6.2,.398,8.423,'ccc5af',WALL)
            q.box(0,height+.672,-.186,5.996,.642,.284,plaster,WALL)
            if j%2==1:
                q.rod((-.491,height,-.842),(-.491,height+2.7,-.842),.029,iron)
                q.rod((-1.294,height+2.486,-.842),(.235,height+2.486,-.842),.017,iron)
                for k in range(6):
                    q.rod((-1.144+k*.22,height+2.483,-1.175),(-1.144+k*.22,height+2.483,-.514),.01,iron,sides=4)
    p.finish()
    q.finish()
shops()

def building():
    p=Part("QiyiStudio")
    cream='e3d8b9'; ochre='c68b52'; blue='477d87'; mint='86a697'
    # Street workshop with a glazed vestibule and a tiled plinth.
    p.box(0,-.14,-30.24,22,.263,18.221,'998f7d',ROAD)
    for i in range(16):
        for j in range(6):
            x=(i-7.5)*.97
            p.box(x,-.015,-21.16-j*.972,.967,.026,.969,pick(['afa492','b4aa95','aca392']),ROAD)
    for s in [-1,1]:
        p.box(s*11,2.151,-26.88,6.182,4.314,.41,'9b9c80',WALL)
        p.box(s*11,4.358,-26.88,6.27,.167,.57,'ded1ad',WALL)
        p.box(s*4.85,2.042,-26.99,6.36,4.116,.306,cream,WALL)
        p.box(s*4.85,.613,-26.793,6.36,1.203,.095,blue,WALL)
        p.box(s*4.85,1.248,-26.716,6.36,.081,.136,'d4b279',WALL)
        for x in [2.06,7.67]:
            p.box(s*x,2.12,-26.674,.493,4.256,.58,blue,WALL)
            for h in [.152,4.015]:
                p.slab(s*x,h,-26.674,.652,.287,.767,cream,WALL,.03,.009)
        for j in range(2):
            x=s*(3.632+j*2.482)
            p.box(x,2.432,-26.795,2.168,1.964,.174,'4e6869')
            for k in range(4):p.box(x+(k-1.5)*.697,2.435,-26.672,.062,2.011,.097,cream,METAL)
            for h in [1.455,2.883,3.412]:p.box(x,h,-26.676,2.152,.067,.092,cream,METAL)
        # Folded-open wood and glazed panel doors with push plates and kick plates
        x=1.452*s
        p.box(x,1.469,-26.22,.092,2.934,1.517,'855237',WOOD)
        for z in [-25.867,-26.598]:
            p.box(x-s*.04,1.854,z,.073,1.668,.626,'475754',METAL)
            p.box(x-s*.04,.581,z,.074,.611,.621,'684229',WOOD)
        p.box(x-s*.064,.175,-26.22,.055,.166,1.437,'a99c6e',METAL)
        p.rod((x-s*.162,.912,-25.645),(x-s*.162,1.519,-25.645),.025,'c49158')
        for h in [.961,1.459]:
            p.rod((x-s*.162,h,-25.645),(x,h,-25.645),.019,'c49158')
        p.box(s*1.555,1.82,-26.936,.209,3.664,.33,'793d31',WOOD)
        p.box(s*3.89,.264,-24.037,1.286,.523,1.104,'ae6b4d',WALL)
        p.slab(s*3.89,.519,-24.037,1.373,.117,1.182,'e2c396',WALL,.043,.015)
        p.box(s*3.89,.592,-24.037,1.225,.036,1.028,'5a4835',ROAD)
        for j in range(133):
            root=V((s*3.89+u(-.55,.55),.6,-24.04+u(-.461,.461)))
            d=V((u(-.115,.115),u(.12,.46),u(-.124,.124)))
            p.add([root,root+d*.56+V((.058,0,0)),root+d,root+d*.57-V((.048,0,0))],[(0,1,2),(0,2,3)],pick(['7c8c51','577753','73733b','926d30','697442']),FOLIAGE)
    p.box(0,3.525,-26.987,3.3,1.092,.342,'5c8b83',METAL)
    for i in range(-3,4):
        p.box(i*.447,3.494,-26.762,.409,.836,.112,'c4bf95')
    p.box(0,2.987,-26.918,3.31,.16,.439,'763f31',WOOD)
    # A converted street-level unit. New folded sheet metal over the old lintel.
    p.box(0,4.183,-26.312,16.46,.22,1.854,'c3b39b',WALL)
    p.box(0,4.166,-25.362,16.53,.137,.065,'8c6651',METAL)
    for i in range(-5,6):
        p.rod((i*1.452,4.04,-25.48),(i*1.452,3.566,-26.717),.031,slate)
    p.box(0,5.249,-26.85,16.09,1.988,.583,'243f46',METAL)
    p.box(0,6.274,-26.877,16.356,.141,.92,'ae8362',WALL)
    for i in range(-62,63):
        p.box(i*.128,5.253,-26.54,.032,1.924,.047,'324f53',METAL)
    for x in (-7.93,-4.097,4.097,7.93):
        p.box(x,5.265,-26.45,.046,1.736,.085,'a28561',METAL)
    for h in (4.359,6.148):
        p.box(0,h,-26.462,15.86,.034,.048,'b69466',METAL)
    for x in range(-7,8,2):
        p.rod((x,6.353,-26.84),(x,6.564,-25.756),.019,iron)
        p.box(x,6.509,-25.756,.325,.212,.092,'434645',METAL,(-.79,0,0))
        p.box(x,6.437,-25.836,.275,.179,.018,'ede3bb',PAINT,(-.79,0,0))
    # The former neighbourhood machine shop is now a drawing class under flats.
    p.box(0,10.65,-33.41,19.,12.67,12.39,'ba8a6c',WALL)
    for j in range(4):
        y0=6.383+2.667*j
        p.box(0,y0,-27.193,19.,.179,.229,'c0a386',WALL)
        for i in range(-4,5):
            x=i*2.074
            y=y0+1.289
            c=pick(['5a6060','5e6463','425254','546064','596e6e'])
            p.box(x,y,-27.184,1.62,1.672,.105,c)
            for t in [-.8,0,.8]:
                p.box(x+t,y,-27.095,.061,1.755,.13,'d8cfb9',METAL)
            for t in [-.83,.348,.83]:
                p.box(x,y+t,-27.089,1.691,.061,.13,'d8cfb9',METAL)
            p.box(x,y-.872,-27.009,1.807,.091,.412,'d7bf9b',WALL)
            if i%3==1:
                p.box(x,y-.568,-26.943,1.895,.624,.467,'6c6057',METAL)
                p.box(x,y-.561,-26.701,1.775,.458,.017,'c6c1a8',PAINT)
                p.box(x,y+.061,-26.811,1.897,.026,.026,'514e4c',METAL)
                for h in [-.82,-.55,-.27,0,.27,.55,.82]:
                    p.rod((x+h,y-.261,-26.811),(x+h,y+.061,-26.811),.014,'514e4c')
                for h in [-.556,.32]:
                    p.rod((x+h,y-.262,-26.875),(x+h,y-.087,-26.875),.072,'954c39',PAINT,7,.109)
                    for m in range(9):
                        p.rod((x+h,y-.081,-26.875),(x+h+u(-.176,.173),y+u(-.02,.242),-26.875+u(-.1,.1)),.042,'626332',FOLIAGE,5,.005)
            if (i+j)%4==0:
                # AC compressor, angled brackets and visible hose, common above side shops.
                p.slab(x+.23,y-.938,-26.797,.907,.535,.37,'c5bfa9',METAL,.037,.01,(pi/2,0,0))
                p.box(x+.262,y-.949,-26.509,.901,.551,.322,'c1bdaa',METAL)
                p.rod((x+.155,y-.949,-26.384),(x+.155,y-.949,-26.335),.228,'4a5551',METAL,24)
                for k in range(-5,6):
                    dy=k*.041
                    w=(.219**2-dy**2)**.5*2
                    p.box(x+.155,y-.949+dy,-26.322,w,.012,.023,'b7b69f',METAL)
                p.pipe([(x+.709,y-.99,-26.461),(x+.925,y-.976,-26.586),(x+.938,y-.644,-26.92),(x+.841,y-.536,-27.204)],.031,'efdfb3')
    p.box(0,17.032,-33.324,19.6,.388,13.483,'c8b295',WALL)
    for s in [-1,1]:
        x=s*8.51
        p.rod((x,.062,-26.954),(x,16.92,-26.954),.07,'b8aca1')
        for h in range(1,16,3):p.rod((x,h,-26.954),(x,h+.071,-26.954),.082,iron)
    # Utility lines cross the street independently and sag at different heights.
    for z,h in [(-22.54,8.286),(-22.23,8.033),(-20.82,7.84),(-18.94,8.533)]:
        drop=u(.34,.681)
        p.pipe([(i*.714,h+drop*((i/11)**2-1)+.027*i,z-.15*i) for i in range(-11,12)],.012,iron,METAL,5)
    # A small street number and a taped 2020 distancing notice on the jamb.
    p.slab(-2.045,2.387,-26.354,.461,.082,.324,'2c5f88',PAINT,.037,.008,(pi/2,0,0))
    p.box(2.06,1.708,-26.361,.37,.529,.054,'f2ead5',PAPER)
    p.box(2.06,1.864,-26.323,.37,.149,.04,'8f3629',PAPER)
    for j in range(2):
        for k in [-1,1]:
            p.box(2.06+k*.123,1.714+(.245-j*.486),-26.33,.107,.051,.016,'bbad93',PAPER,(0,0,k*.189))
    # Leaning lightbox with charcoal exercises outside the entrance.
    for x in [2.74,3.56]:
        p.pipe([(x,.03,-26.08),(x,1.713,-26.281),(x,.03,-26.589)],.025,'795238')
    p.slab(3.15,1.043,-26.163,.871,.071,1.08,'bc8957',WOOD,.03,.01,(pi*.54,0,0))
    p.box(3.15,1.043,-26.105,.784,.999,.018,'ead9ac',PAPER,(-.125,0,0))
    # Enrolment board under the overhang
    p.slab(-3.162,1.612,-25.492,1.535,.14,1.18,'376f68',METAL,.048,.01,(pi/2,0,0))
    p.slab(-3.162,1.621,-25.415,1.398,.019,1.049,'ebdfbd',PAPER,.015,.003,(pi/2,0,0))
    p.box(-3.162,1.958,-25.395,1.389,.263,.014,'a44533')
    for x in [-3.781,-2.531]:
        p.rod((x,.015,-25.492),(x,1.046,-25.492),.039,pine)
        p.slab(x,.041,-25.492,.132,.07,.714,pine,METAL,.039,.01)
    # A place to lock the bike
    for j in range(6):
        x=2.322+j*.418
        p.pipe([(x,.02,-25.784),(x,.424,-25.784),(x,.485,-25.722),(x,.485,-25.612),(x,.424,-25.551),(x,.021,-25.551)],.017,iron)
    p.box(3.376,.062,-25.677,2.332,.081,.403,"8f8f7d",METAL)
    p.finish()
building()

def easel(p,x,z,angle=0,hero=False):
    p.start((x,0,z),angle)
    h=1.371
    for s in [-1,1]:
        p.rod((s*.304,.006,.133),(s*.079,1.873,-.176),.027,'946035',WOOD,6)
        p.rod((s*.31,.008,.135),(s*.306,.058,.128),.031,iron,sides=6)
        p.rod((s*.236,.562,.063),(0,.486,-.392),.004,slate,sides=4)
        p.rod((s*.135,1.573,-.142),(0,1.761,-.172),.016,'955e37',WOOD,6)
    p.rod((0,.038,-.542),(0,1.804,-.081),.033,'a67744',WOOD,6)
    p.box(0,.551,.036,.505,.048,.029,'a66839',WOOD)
    p.box(0,1.783,-.099,.301,.052,.037,'b0834b',WOOD)
    p.box(0,1.814,-.066,.066,.067,.037,'584635',METAL)
    p.slab(0,h,0,.787,.041,.607,pick(['945432','a16839','95542e']),WOOD,.027,.003,(pi/2,0,0))
    p.slab(0,h,.023,.751,.007,.572,'bc8b5c',WOOD,.012,.002,(pi/2,0,0))
    p.slab(0,h,.029,.623,.004,.439,'f5e7c4',PAPER,.008,.001,(pi/2,0,0))
    p.slab(0,1.047,.032,.842,.056,.162,'9c673d',WOOD,.021,.006)
    p.box(0,1.088,.105,.838,.032,.014,'b47b4b',WOOD)
    for s in [-1,1]:
        p.slab(s*.259,1.589,.039,.083,.018,.052,'384648',METAL,.005,.001,(pi/2,0,0),2)
        p.pipe([(s*.279,1.617,.047),(s*.276,1.649,.051),(s*.245,1.649,.051),(s*.238,1.614,.047)],.003,iron,METAL,5)
    for i in range(3):
        ax=.145*i-.174
        p.rod((ax,1.083,.057+.012*i),(ax+.152,1.083,.057+.012*i),.006,pick(['843933','494c45','e3a43c']),WOOD,6)
    if not hero:
        # Different charcoal studies: apple, jug, box and stone. Marks are real strokes on paper.
        for X,Y,R in [(-.092,1.364,.118),(.098,1.34,.074)]:
            for k in range(2):
                p.pipe([(X+u(.91,1.08)*R*cos(j*tau/15),Y+u(.84,1.06)*R*sin(j*tau/15),.032) for j in range(15)],.0012,'686052',PAPER,4,True)
            for j in range(7):
                p.rod((X-R*.87+j*.125*R,Y-R*.07-j*.095*R,.032),(X+R*.012+j*.078*R,Y-R*.91,.032),.0015,'797467',PAPER,4)
            p.rod((X,Y+R,.032),(X+.027,Y+R+.041,.032),.003,'625d4c',PAPER,4)
        p.rod((-.24,1.249,.032),(.224,1.236,.032),.0016,'63584a',PAPER,4)
def studio():
    p=Part("Studio")
    ochre='b07a46'
    p.box(0,-.111,-32.74,16.17,.197,11.73,'665b4e',ROAD)
    for i in range(-12,12):
        for j in range(4):
            x=(i+.5)*.656
            z=-28.412-j*2.887
            p.box(x,-.037,z,.653,.067,2.882,pick(['986a46','a4724a','a77746','9f724d']),WOOD)
    p.box(0,4.268,-32.763,16.12,.287,11.834,'e2d5bd',WALL)
    p.box(0,2.093,-38.461,16.118,4.186,.27,'ece2c4',WALL)
    for y,h,c in [(.652,1.301,'719d84'),(1.295,.071,'467068'),(.115,.222,'4e5045')]:
        p.box(0,y,-38.304,16,h,.064,c,WALL)
    for s in [-1,1]:
        x=7.94*s
        for y,h,c in [(.574,1.151,'72988a'),(1.167,.102,'cdc9af'),(.108,.205,'465047'),(3.737,.864,'e5dabc')]:
            p.box(x,y,-32.74,.27,h,11.653,c,WALL)
        for k in range(4):
            z=-28.473-2.796*k
            p.box(x,2.224,z+1.39,.317,2.297,.332,'c7ba9c',WALL)
            for dz in [-1.209,0,1.209]:p.box(x,2.24,z+dz,.109,2.181,.063,pine,METAL)
            for y in [1.235,2.886,3.267]:p.box(x,y,z,.112,.066,2.502,pine,METAL)
            for h in [3.924]:p.box(0,h,z,16,.422,.232,'d8cbb0',WALL)
    for i in range(3):
        z=-28.989-i*3.536
        for x in [-4.747,-.4,4.732]:
            for dx in [-.513,.513]:p.rod((x+dx,3.677,z),(x+dx,4.17,z),.008,iron,sides=5)
            p.slab(x,3.651,z,1.486,.088,.249,'8b8d7e',METAL,.021,.004)
            for dz in [-.067,.067]:p.rod((x-.674,3.594,z+dz),(x+.674,3.594,z+dz),.022,'f2e8ca',PAINT,8)
    p.box(-1.019,2.002,-38.242,5.644,1.82,.134,'7b5234',WOOD)
    p.box(-1.019,2.002,-38.158,5.512,1.686,.061,'22544a')
    p.box(-1.014,1.127,-38.051,5.599,.047,.191,ochre,WOOD)
    for s in [-1,1]:
        for j in range(3):
            x=4.761*s+.793*j
            p.box(x,2.41,-38.31,.72,1.085,.052,'c5ad7d',WOOD)
            p.box(x,2.41,-38.261,.626,.986,.039,'dfcead',PAPER)
            p.rod((x,2.437,-38.22),(x,2.437,-38.214),.194,pick(['81785e','c98347','726758','969680']),PAPER,9)
    # Long workbench and the still life at the far end
    p.slab(-.93,.904,-36.799,3.091,.066,1.037,'ac7543',WOOD,.048,.009)
    for s in [-1,1]:
        for t in [-1,1]:p.box(-.93+s*1.4,.43,-36.799+t*.39,.067,.877,.078,'794f33',WOOD)
    p.box(-1.177,.939,-36.701,1.574,.026,.918,'596e72',FABRIC)
    p.box(-1.177,.64,-36.241,1.574,.607,.027,'596e72',FABRIC)
    p.box(-1.396,1.154,-36.817,.396,.39,.396,'dfd7bf',WALL,.26)
    for j in range(7):
        x=-1.95+j*.309
        z=-36.49+u(-.104,.071)
        c=pick(['ac4526','ce6a22','e2af28'])
        for y,h,r,r2 in [(.956,.029,.043,.072),(.985,.052,.072,.077),(1.037,.056,.077,.027)]:
            p.rod((x,y,z),(x,y+h,z),r,c,PAINT,10,r2)
        p.rod((x,1.093,z),(x+.017,1.129,z),.006,iron,sides=5)
    for y1,y2,r1,r2 in [(.94,1.134,.151,.22),(1.134,1.346,.22,.166),(1.346,1.482,.166,.074),(1.482,1.623,.074,.098)]:
        p.rod((-.417,y1,-36.778),(-.417,y2,-36.778),r1,'9eb3ab',PAINT,18,r2)
    # The nondescript caretaker's booth with green card index, pigeonholes, kettle and newspapers.
    p.box(5.431,1.964,-31.161,4.789,3.96,.239,'d2bd94',WALL)
    p.box(5.334,1.842,-30.996,4.286,1.97,.105,'3d564d')
    for k in range(6):
        for j in range(4):
            x=4.66+k*.454
            y=1.496+.257*j
            p.box(x,y,-30.859,.426,.213,.193,'896647',WOOD)
            p.box(x,y,-30.754,.227,.081,.031,trim,PAPER)
            p.box(x,y-.056,-30.73,.087,.021,.036,'60472e')
    p.box(5.462,.545,-30.669,4.823,1.1,.824,'516d5d',WOOD)
    p.slab(5.462,1.101,-30.668,5.039,.077,1.025,'845332',WOOD,.05,.009)
    for j in range(18):
        p.box(4.855,1.146+j*.008,-30.521,.467,.007,.613,pick(['ccc4af','e5d8b6','bab5a9']),PAPER,u(-.056,.076))
    p.rod((3.725,1.143,-30.637),(3.725,1.521,-30.637),.099,'973f32',PAINT,18)
    p.rod((3.725,1.521,-30.637),(3.725,1.618,-30.637),.105,trim,PAINT,18,.07)
    p.rod((3.725,1.618,-30.637),(3.725,1.678,-30.637),.071,iron,METAL,16)
    p.pipe([(3.77,1.229,-30.637),(3.883,1.232,-30.637),(3.895,1.46,-30.637),(3.77,1.469,-30.637)],.016,red)
    for j in range(3):
        p.box(5.924+j*.46,1.383,-30.581,.31,.467,.244,pick(['835442','cca574','437169']),PAPER)
    p.box(5.373,3.256,-31.021,2.28,.567,.092,'2d6663',WOOD)
    p.finish()
    p=Part("Boards")
    for i,(x,z,a) in enumerate([(-4.013,-30.74,-.325),(-5.721,-32.723,-.536),(-3.44,-33.689,-.194),(-2.166,-35.044,.082),(1.26,-35.14,.235),(3.346,-33.281,.421),(5.335,-34.82,.567)]):
        easel(p,x,z,a)
        p.start((x,0,z),a)
        for s in [-1,1]:
            for t in [-1,1]:p.rod((.166*s,.02,.91+.166*t),(.13*s,.46,.91+.13*t),.021,iron,sides=6)
        p.rod((0,.439,.91),(0,.48,.91),.216,'9a6137',WOOD,14)
    p.finish()
    p=Part("DrawingBoard")
    easel(p,0,-32.5,0,True)
    p.finish()
    # Walls beyond the high strip windows, with staggered schoolhouse lights and leafless trees
    p=Part("Playground")
    for s in [-1,1]:
        p.box(23*s,3.02,-33.22,3.23,6.26,23.145,'aea292',WALL)
        for j in range(7):
            for k in range(2):p.box(21.36*s,1.442+k*3.25,-42+j*3.05,.128,1.943,2.712,'73746a')
        for j in range(5):
            x=(11+u(.68,5.55))*s
            z=-27.36-j*3.12
            p.rod((x,-.26,z),(x+.13,4.24,z),.14,'71634e',WOOD,8,.096)
            for i in range(9):
                a=V((x+.126,u(1.58,4.09),z))
                b=a+V((u(-1.3,1.35),u(1.36,2.56),u(-1.48,1.26)))
                p.rod(a,b,.044,'67523a',WOOD,5,.023)
                p.rod(b,b+V((u(-.7,.66),1.14,u(-.85,.84))),.024,'64523a',WOOD,4,.007)
    p.finish()
studio()

def rider_hand(p,s):
    # Both hands sit on the real grip axis, including 16° backsweep and 5° upsweep.
    p.start((s*.251,1.074,.072),(0,-.288*s,.085*s))
    skin='c39276'; palm='bc8769'; joint='b77e66'; knuckle='ca9376'
    def sleeve(curve,kind,lines=False):
        n=24
        v=[];f=[]
        for i,(x,y,z,rx,ry) in enumerate(curve):
            tangent=V(curve[min(i+1,len(curve)-1)][:3])-V(curve[max(i-1,0)][:3])
            tangent.normalize()
            across=V((1,0,0))
            across=(across-tangent.dot(across)*tangent).normalized()
            up=tangent.cross(across).normalized()
            for j in range(n):
                a=j*tau/n
                factor=1.+(.032*sin(j*1.3+i*.81)+.027*cos(j*2.21-i*.57) if lines else 0.)
                v.append(V((x,y,z))+factor*(across*(rx*cos(a))+up*(ry*sin(a))))
        for i in range(len(curve)-1):
            for j in range(n):
                a=i*n+j;b=i*n+(j+1)%n
                f.append((a,b,b+n,a+n))
        f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
        index=len(p.f)
        p.add(v,f,kind,FABRIC if lines else PAINT,True)
        if lines:
            for i in range(len(curve)-1):
                for j in range(n):
                    shade=None
                    if i<2: shade='2d3340' if j%2 else '41424a'
                    elif j in ([7,9] if s<0 else [2,4]): shade='d4d2bf'
                    elif i in [3,6,8]:shade='283041'
                    if shade:p.shades[index+i*n+j]=linear(shade)
    sleeve([(.0,.022,-.008,.036,.009),(.0,.026,.003,.044,.013),(.0,.027,.018,.046,.016),(-.004*s,.022,.038,.044,.02),
        (.001*s,.014,.059,.041,.024),(.008*s,.006,.077,.034,.026),(.013*s,.001,.102,.031,.027),(.023*s,-.009,.139,.032,.029)],skin)
    for i in range(4):
        x=s*(-.0318+.0213*i)
        y=-.0014*max(0,i-1)
        z=(.001 if i==0 else -.002)+.0034*max(0,i-1)
        r=[.011,.0112,.0105,.0093][i]
        p.pipe([(x,y+.026,.018),(x,y+.029,.008),(x,y+.027,-.005+z),(x+.001*s,y+.019,z-.019),
            (x+.001*s,y+.004,z-.027),(x,y-.009,z-.026),(x-s*.003,y-.021,z-.016),(x-.003*s,y-.023,z-.006)],
            [r*1.17,r*1.16,r*1.09,r,r*.975,r*.928,r*.86,r*.57],knuckle if i in (0,1) else skin,PAINT,10)
    p.pipe([(-.018*s,.015,.061),(-.032*s,.013,.049),(-.04*s,.008,.039),(-.048*s,-.006,.028),
            (-.047*s,-.02,.012),(-.04*s,-.028,.001),(-.034*s,-.028,-.006)], [.019,.018,.016,.014,.012,.011,.007],palm,PAINT,10)
    sleeve([(.012*s,.003,.086,.036,.03),(.017*s,.002,.093,.038,.033),(.024*s,-.007,.123,.039,.033),
        (.026*s,-.008,.127,.048,.042),(.031*s,-.009,.134,.058,.05),(.038*s,-.013,.15,.061,.055),
        (.039*s,-.029,.177,.056,.049),(.061*s,-.033,.209,.069,.059),(.063*s,-.049,.224,.066,.059),
        (.084*s,-.057,.258,.07,.061),(.096*s,-.072,.293,.065,.057),(.111*s,-.091,.351,.072,.066),
        (.13*s,-.11,.389,.073,.073),(.139*s,-.127,.493,.076,.076)],'323c55',True)
    for t in [.09,.118]:
        p.pipe([((.019+.036*cos(j*tau/24))*s,.034*sin(j*tau/24),t+.003*sin(j*tau/24)) for j in range(24)],.00135,'555353',FABRIC,4,True)
    p.start()
def school_supplies():
    p=Part('PaintRoom')
    # Low shelves of drawing boards, dog-eared paper, and two brush tins by the tall window.
    for s in [-1,1]:
        p.start((s*7.326,0,-34.135),-s*pi*.5)
        for h in [.117,.499,.831]:
            p.slab(0,h,0,4.574,.047,.598,'8e5c3d',WOOD,.021,.003)
        for x in [-2.19,-1.113,.051,1.13,2.19]:
            p.box(x,.436,0,.045,.834,.576,'754727',WOOD)
        p.box(0,.462,-.283,4.445,.693,.047,'764931',WOOD)
        for j in range(4):
            width=u(.36,.75)
            for k in range(rng.randint(2,7)):
                p.box((j%4-1.5)*1.086,.159+k*.027,0,width,.025,u(.39,.541),pick(['b08c58','86482e','76522e','c69a70','947146']),WOOD,u(-.052,.051))
        for k in range(8):
            x=-1.95+k*.541
            for j in range(rng.randint(1,5)):
                p.box(x,.538+j*.048,0,.413,.043,.393,pick(['ccbda9','e1ceb5','ad9067','ded0ac']),PAPER,u(-.061,.066))
            if k%3!=1:
                p.rod((x,.853,0),(x,1.045,0),.093,pick(['815334','536655','547187','984127']),METAL,12,.102)
                for j in range(11):
                    a=j*2.4
                    tip=V((x+.153*cos(a),u(1.149,1.235),.152*sin(a)))
                    p.rod((x,.914,0),tip,.006,pick(['a36e45','e1bd8c','69432c','4a4836']),WOOD,5)
                    p.rod(tip,tip+V((.022*cos(a),.049,.022*sin(a))),.011,'463933',PAINT,5,.003)
            else:
                for n in range(6):
                    p.rod((x-.169,.875+.023*n,.077),(x+.169,.875+.023*n,.077),.023,'e8d5b7',PAPER,9)
    p.start()
    for j in range(13):
        x=rng.choice([-5.68,2.936])+u(-.71,.612)
        z=rng.choice([-32.795,-34.431])
        p.slab(x,.001,z,u(.155,.242),.003,u(.23,.361),pick(['ccb897','e8d9bc','bea575']),PAPER,.01,0,u(-.73,.842),1)
    p.finish()
school_supplies()
def handlebar():
    p=Part("Cycle")
    green='237265'; chrome='adb4a9'; grip='483d32'
    # Pivot at the steering tube, camera about .45 m behind it. Brake cables run to the fork.
    p.rod((0,.378,0),(0,.842,0),.027,green,METAL,12)
    p.rod((0,.755,0),(0,1.045,0),.018,chrome,METAL,12)
    for y in [.813,.836,.905,1.016]:p.rod((0,y,0),(0,y+.012,0),.027,iron,METAL,12)
    p.pipe([(-.297,1.079,.088),(-.201,1.069,.056),(-.094,1.021,.022),(0,1.019,.018),(.094,1.021,.022),(.201,1.069,.056),(.297,1.079,.088)],.013,chrome,METAL,12)
    for s in [-1,1]:
        p.rod((s*.305,1.079,.089),(s*.197,1.069,.056),.018,grip,PAINT,12,.019)
        for k in range(9):
            j=k/9
            a=V((s*(.302-.104*j),1.079-.01*j,.089-.033*j))
            p.rod(a,a+V((-.004*s,0,-.001)),.0194,'635044',PAINT,10)
        p.rod((s*.316,1.079,.092),(s*.303,1.079,.089),.02,'241f1b',PAINT,12)
        p.rod((s*.197,1.069,.056),(s*.184,1.063,.053),.023,iron,METAL,12)
        p.pipe([(.182*s,1.062,.061),(.19*s,1.031,.005),(.249*s,1.036,-.001),(.289*s,1.044,.024)],.006,chrome,METAL,8)
        p.pipe([(.186*s,1.047,.031),(.133*s,1.012,-.056),(.06*s,.955,-.083),(s*-.043,.854,-.095),(-.065*s,.723,-.071),(-.023*s,.59,-.019)],.0038,"202726",METAL,6)
        p.rod((s*.041,.364,0),(s*.019,.766,0),.014,green,METAL,8)
        p.rod((s*.047,.36,0),(s*.099,.65,-.217),.005,chrome,METAL,6)
        p.rod((s*.013,.776,-.014),(s*.097,.765,-.184),.006,chrome,METAL,6)
    # Thumb bell, clamp, enamel band
    p.rod((-.123,1.008,.031),(-.123,1.083,.031),.011,iron,sides=9)
    for y,h,r,r2,c in [(1.067,.012,.037,.037,iron),(1.079,.013,.037,.036,chrome),(1.092,.011,.036,.028,chrome),(1.103,.006,.028,.014,chrome),(1.109,.004,.014,.007,'aba16b')]:
        p.rod((-.123,y,.031),(-.123,y+h,.031),r,c,METAL,16,r2)
    p.rod((-.123,1.071,.041),(-.177,1.071,.099),.004,iron)
    p.slab(-.173,1.074,.096,.028,.01,.018,"2a3032",METAL,.005,.001,-.263)
    p.slab(0,1.023,.019,.054,.052,.058,iron,METAL,.008,.003)
    p.rod((0,1.046,.017),(0,1.056,.017),.012,chrome,METAL,6)
    # Basket with old school satchel inside. Silver edging glints when steering.
    for y,w,d,r in [(.665,.162,.103,.006),(.723,.171,.109,.002),(.77,.18,.115,.002),(.82,.187,.12,.002),(.873,.196,.126,.005)]:
        p.pipe([(w,y,-.233-d),(w,y,-.233+d),(-w,y,-.233+d),(-w,y,-.233-d)],r,iron,METAL,6,True)
    for s in [-1,1]:
        for j in range(-6,7):p.rod((j*.026,.665,-.233+s*.103),(j*.032,.873,-.233+s*.126),.0021,iron,METAL,4)
        for j in range(-3,4):p.rod((s*.162,.665,-.233+j*.027),(s*.196,.873,-.233+j*.035),.002,iron,METAL,4)
    p.slab(.002,.712,-.227,.311,.091,.175,'424b5b',FABRIC,.028,.016,.023)
    p.slab(-.016,.761,-.235,.22,.04,.174,'4a5463',FABRIC,.019,.009,-.07)
    p.pipe([(-.071,.77,-.213),(-.063,.832,-.203),(-.041,.841,-.191),(.063,.842,-.202),(.084,.815,-.202),(.091,.763,-.203)],.008,'262f3c',FABRIC)
    p.slab(-.005,.787,-.28,.252,.013,.097,"d5b888",PAPER,.003,.001,.087)
    p.box(.038,.795,-.265,.095,.002,.013,'97534b',PAPER,.087)
    p.pipe([(.0,.36+.331*cos(tau*k/32),.331*sin(tau*k/32)) for k in range(32)],.021,'242528',PAINT,8,True)
    p.pipe([(.0,.36+.362*cos(.18+k*.112),.362*sin(.18+k*.112)) for k in range(-9,12)],.022,green,METAL,7)
    for s in [-1,1]:rider_hand(p,s)
    p.finish((.61,2.33,27.807))
handlebar()
output("Saturday06",(1.6,1.65,-11.9),(-.49,2.67,-26))
