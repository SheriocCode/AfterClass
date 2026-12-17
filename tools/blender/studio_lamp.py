"""Camera, umbrellas and the two sitters for the county studio.
The lectern, pair of potatoes, paper collar and reflector have separate
pivots. The player's photograph is the rendered space between them.
"""
from forms import *
from random import Random
from north_window import lathe,wire,plant
from seeds import oval,blade
from spring_pane import loop
from math import sqrt

r=Random(19721)
u,choose=r.uniform,r.choice
ink='242524'
felt='343435'
metal='77817f'
silk='d7cfae'
paper='dcd8bf'
red='923830'
wood='714a32'
rubber='201d1a'
dull='ad8854'
blue='3e637e'
plum='794439'
X=-1.048
Z=-2.854
H=.923

def curtains():
    p=Part('BlueRoll')
    p.start((X,0,-3.714))
    for a in [-1,1]:
        p.rod((a*1.246,0,0),(a*1.246,2.763,0),.024,metal)
        for j in range(3):
            t=tau*j/3
            p.rod((a*1.246,.437,0),(a*(1.246+.319*sin(t)),.026,.316*cos(t)),.02,ink)
    for h,z,c in [(2.624,-.111,plum),(2.804,.0,blue),(2.941,.106,'cbcbb1')]:
        p.rod((-1.304,h,z),(1.304,h,z),.06,c,FABRIC,18)
        for k in [-1,1]:p.rod((1.277*k,h,z),(k*1.369,h,z),.041,dull,METAL)
    p.finish()
    # Eliminate a flat horizon on the tabletop: one continuous roll.
    p=Part('SweptCloth')
    pts=[]
    faces=[]
    expo=34
    row=[(2.779,.031),(2.651,.03),(2.33,.036),(1.913,.061),(1.688,.09),(1.483,.136),(1.364,.188)]
    for j in range(13):
        a=pi*.5*j/12
        row.append((1.231-.309*sin(a),.566-.308*cos(a)))
    row.extend([(.922,.752),(.922,1.16),(.907,1.206),(.848,1.22),(.182,1.241)])
    w=len(row)
    for n in range(expo+1):
        x=n/expo-.5
        for j,(y,z) in enumerate(row):
            wave=.034*cos(44*x)+.02*cos(113*x)+.011*sin(81*x)
            pts.append((x*(2.396-.974*min(j/18.,1.)),y+.14*wave if j>21 else y,z+wave*min(abs(y-.922)*1.6,1.)))
            if j*n:
                k=n*w+j
                faces.append((k-1,k,k-w,k-w-1))
    p.add(pts,faces,blue,FABRIC,True)
    p.finish((X,0,-3.714))
    p=Part('SittingBox')
    p.start((X,0,Z))
    for i in [-1,1]:
        for k in [-1,1]:p.rod((i*.514,.035,.311*k),(i*.482,.883,.269*k),.041,wood,WOOD)
        p.box(i*.487,.817,.0,.071,.138,.577,wood,WOOD)
    p.slab(0,.867,0,1.361,.07,.666,'a0724a',WOOD,.017,.006)
    p.slab(0,.884,0,1.369,.011,.684,dull,METAL)
    p.finish()
    # To the side, a chipped stool and the rest of the sack.
    p=Part('OneJin')
    p.start((-1.994,.0,-2.394),-.118)
    for j in range(4):
        t=tau*j*.25
        p.rod((.243*cos(t),.0,.243*sin(t)),(.196*cos(t),.433,.196*sin(t)),.028,'733b27',WOOD)
    lathe(p,0,0,0,[(.39,.241),(.412,.255),(.446,.253),(.462,.242)],'863b2d',WOOD,29)
    lathe(p,0,.461,0,[(0,.134),(.066,.191),(.168,.204),(.225,.178),(.226,.167),(.202,.128)],'94734a',FABRIC,19)
    for j in range(13):
        t=j*2.4; rad=.144*sqrt(j/13)
        oval(p,(rad*cos(t),u(.674,.712),rad*sin(t)),(.069,.052,.044),choose(['b79259','bd9359','a07c51']),PAINT,u(-2.,2.),n=12,h=7,rough=.046)
    for j in range(12):
        a=j*pi/6
        p.pipe([(.19*cos(a-.142),.548,.19*sin(a-.142)),(.219*cos(a),.644,.219*sin(a)),(.187*cos(a+.142),.712,.187*sin(a+.142))],.003,'c7a562',FABRIC)
    p.finish()

def folded_collar(p):
    # A scrap of ruled exercise paper, still doubled along the old fold.
    for s in (-1,1):
        def v(x,y,z):
            return V((s*x,y,z))
        a,b,c,d,e=[v(*point) for point in (
            (.001,.053,.069),(.061,.081,.035),(.076,.067,.031),
            (.036,.026,.065),(.042,.060,.061))]
        p.add([a,b,c,d,e],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],paper,PAPER)
        p.shades[-4:]=[linear(t) for t in ['e4dcc7','c6bda9','e9dfc8','d6d0bd']]
        p.pipe([b,c,d,a],.00064,'b8a98c',PAPER,5)
        # Traces of the ruled side. Keep the red margin on one half only.
        for j,t in enumerate((.21,.64)):
            p.pipe([a.lerp(d,t)+v(0,0,.00054),e.lerp(d,t)+v(0,0,.00054),
                    c.lerp(d,t)+v(0,0,.00054)],.00034,'96a5a1',PAPER,4)
        if s<0:
            p.pipe([e.lerp(c,.62)+v(0,0,.00054),d.lerp(c,.65)+v(0,0,.00054)],
                   .00047,'bf8062',PAPER,4)
    # Creased red paper. One long side and one tucked under the fold.
    p.add([(-.006,.047,.075),(.007,.046,.075),(.014,.015,.071),
           (.006,.008,.072),(-.006,.016,.070),(.005,.018,.076),(.0,.045,.077)],
          [(0,6,5,4),(6,1,2,5),(2,3,5),(5,3,4)],red,PAPER)
    p.shades[-4:]=[linear(t) for t in ['ad4533','89342c','823729','a03f32']]
    p.add([(-.013,.058,.070),(.012,.059,.072),(.007,.044,.075),
           (-.006,.045,.075),(-.004,.052,.080),(.006,.053,.079)],
          [(0,1,5,4),(4,5,2,3),(0,4,3),(5,1,2)],red,PAPER)
    p.shades[-4:]=[linear(t) for t in ['bf5c41','a63e30','8b382d','783326']]

def paper_sunflower(p):
    # The little wire flower is pinned to the sitter. An outdoor FOLIAGE
    # finish would let a breeze from the bus move the entire stem through the air.
    p.pipe([(.009,.109,-.013),(.013,.157,-.015),(.025,.186,-.019),
            (.042,.209,-.008)],.0021,'596438',PAPER)
    blade(p,(.017,.166,-.015),-.15,.006,.025,.009,.012,'758348',PAPER)
    blade(p,(.021,.178,-.018),pi-.29,.004,.017,.007,.009,'899257',PAPER)
    # Two staggered layers, raised creases and one petal cut too short.
    mid=V((.042,.212,-.007))
    for layer in (0,1):
        for i in range(13):
            a=tau*(i+layer*.48)/13+.051*sin(2.6*i)
            along=V((sin(a),cos(a),0))
            across=V((cos(a),-sin(a),0))
            length=.037+.002*sin(i*5.)-.005*layer
            if i==4 and not layer:length-=.006
            def tip(r,w,z):
                return mid+along*r+across*w+V((0,0,z+layer*.002))
            p.add([tip(.008,0,.0),tip(.018,-.004,-.0005),
                   tip(.023,.0005,.0027),tip(.019,.005,.0),
                   tip(length-.006,-.004,.002),tip(length,.001,.005),
                   tip(length-.006,.004,.001)],
                  [(0,1,2),(0,2,3),(1,4,2),(4,5,2),(2,5,6),(2,6,3)],
                  'ecc04d' if layer else 'd49329',PAPER)
            p.shades[-6:]=[linear(t) for t in
                (['b86c26','c67e29','dda034','ebb544','f2c759','db9b2b'] if layer
                 else ['9f6223','a5611b','c78527','de9c35','d49731','b77220'])]
    oval(p,mid+V((0,0,.003)),(.014,.014,.0055),'713921',PAPER,n=16,h=6)
    for j in range(21):
        r=.0115*sqrt((j+.5)/21.)
        oval(p,mid+V((r*sin(j*2.4),r*cos(j*2.4),.008-r*.17)),
             (.0015,.0015,.0009),'a8672c' if j%3 else '512916',PAPER,n=5,h=3)

def tuber(k):
    p=Part('FirstSitter' if not k else 'SecondSitter')
    # The white seam from digging and the purple eyes belong to this particular potato.
    p.start((0,0,0))
    n=44
    h=27
    shape=V((.072,.099,.062) if not k else (.064,.077,.056))
    base=V((0,shape.y*.941,.0))
    def at(a,b,extra=0.):
        s=cos(a)
        q=V((sin(b)*s,sin(a),cos(b)*s))
        d=1.+.035*sin(q.y*7+k)+.041*q.z+.053*q.x*q.y+.016*cos(7*b+2*a)*s+.009*sin(17*a+13*b)*s
        v=q*shape*(d+extra)+base
        v.x+=.011*q.y*q.y-.005
        v.y=max(-.002,v.y)
        return v
    verts=[]
    faces=[]
    colours=[]
    for j in range(h+1):
        for i in range(n):
            b=tau*i/n
            a=(j/h-.5)*pi
            v=at(a,b)
            verts.append(v)
            if j:
                m=(j-1)*n+i
                t=(j-1)*n+(i+1)%n
                faces.append((m,t,t+n,m+n))
                tones=['b88952','b2814b','b3844e','bf8e57','b8844f'] if k==0 else ['ba8356','c58d5e','c38952','c58d64','cd925f']
                colours.append(linear(choose(tones)))
    p.add(verts,faces,colours[0],PAINT,True)
    p.shades[-len(faces):]=colours
    for j in range(128):
        a=u(-1.07,1.371)
        b=u(-pi,pi)
        rad=u(.00021,.00094)
        if j%17==0:
            rad=u(.0021,.0036)
            oval(p,at(a,b,.002),(rad*1.24,rad*.63,rad*1.23),'99613c',n=8,h=4)
        oval(p,at(a,b,.009),(rad,rad*.79,rad),choose(['88562e','835032','8c673f','805335']),n=6,h=4)
    if not k:
        # V-shaped hoe nick crosses the upper right shoulder.
        for i in range(12):
            a=.54+.056*i
            b=1.07-.044*i
            pts=[at(a,b-.06,.027),at(a,b+.063,.025),at(a+.058,b+.013,.029),at(a+.058,b-.111,.022)]
            p.add(pts,[(0,1,2,3)],'d4ae71')
        for angle in [-.81,.66]:
            for j in range(4):
                a=angle+.027*j
                oval(p,at(a*.21,a,.011),(.0027,.0021,.0029),'5a3b24')
    else:
        for a,b,c in [(.005,-.014,'ac7b59'),(-.019,.005,'ab775e'),(.019,.0,'ae6f56')]:
            p.pipe([(a,.146,b),(a+.004,.164,b),(a+.008,.167,b+.007),(a+.005,.172,b+.018)],.0022,c,FABRIC)
    p.finish((X-.039 if not k else X+.144,H,Z if not k else Z-.013))
    if not k:
        q=Part('PaperCollar')
        folded_collar(q)
        q.finish((X-.039,H,Z))
    else:
        q=Part('SunflowerStem')
        paper_sunflower(q)
        q.finish((X+.144,H,Z-.013))

def rig(p,ht,legs):
    for j in range(3):
        a=.32+tau*j/3
        def to(d,y):return (d*cos(a),y,d*sin(a))
        p.rod(to(legs,.029),to(.021,ht*.632),.019,ink)
        p.rod(to(legs,.031),to(legs*.647,ht*.244),.015,metal)
        p.rod(to(legs,.011),to(legs*.914,.127),.024,rubber)
        p.rod((0,ht*.298,0),to(legs*.69,ht*.209),.008,metal)
    p.rod((0,ht*.269,0),(0,ht,0),.026,metal)
    for y in [.492,.609,.764,.975]:p.rod((0,ht*y,0),(0,ht*y+.038,0),.037,ink)
    p.rod((0,ht*.76,0),(.068,ht*.765,0),.012,dull)
    p.box(.064,ht*.765,0,.013,.011,.067,rubber)

def lens():
    p=Part('FilmCamera')
    p.start((X,0,-.662))
    rig(p,1.066,.477)
    p.rod((-.073,1.002,0),(.073,1.002,0),.05,ink)
    p.pipe([(-.063,1.,0),(-.098,.992,.071),(-.219,.884,.248)],.008,metal)
    p.rod((-.214,.884,.248),(-.27,.837,.334),.021,rubber)
    p.slab(0,1.061,0,.14,.017,.131,ink,METAL,.016)
    p.slab(0,1.124,0,.207,.109,.093,ink,PAINT,.026,.004)
    p.slab(0,1.176,.0,.212,.023,.09,metal,METAL)
    p.slab(0,1.12,.045,.149,.088,.019,rubber,FABRIC)
    p.box(0,1.124,.056,.061,.048,.007,dull,METAL)
    p.box(0,1.124,.06,.049,.042,.003,'734e32',PAPER)
    p.slab(.083,1.123,-.008,.067,.114,.126,rubber,PAINT,.025)
    p.slab(.0,1.193,.0,.071,.036,.061,ink,METAL)
    p.slab(.0,1.211,.0,.044,.006,.042,metal,METAL)
    for s in [-1,1]:
        lathe(p,.069*s,1.183,0,[(.0,.026),(.013,.026),(.021,.024),(.024,.018)],ink,METAL,19)
        for i in range(17):
            t=i*tau/17
            p.box(.069*s+.026*cos(t),1.197,.026*sin(t),.0016,.012,.0021,'64605a',METAL)
    p.rod((.073,1.174,-.033),(.073,1.195,-.033),.012,red,METAL)
    for y,z,a,b,d,c in [(1.181,0,.027,.075,.021,rubber),(1.181,.071,.018,.077,.011,metal),(1.13,-.019,.051,-.133,.051,ink),
            (1.13,-.073,.054,-.079,.054,dull),(1.13,-.105,.053,-.158,.059,rubber),(1.13,-.155,.043,-.161,.043,'324848')]:
        p.rod((0,y,z),(0,y,b),a,c,METAL,31,d)
    p.pipe([(-.081,1.16,0),(-.109,1.059,.089),(-.077,.781,.136),(.102,.74,.091),(.127,1.034,.081),(.097,1.159,.0)],.011,red,FABRIC)
    p.finish()

def light():
    # Warm umbrella with a wire spine for each rib, and a cooler fill on a hinge.
    for k in range(2):
        s=1 if k==1 else -1
        tilt=.534 if k else .351
        yaw=-s*2.188
        pivot=(X+s*1.468,0,-1.728 if not k else -2.032)
        p=Part('MainLamp' if k==0 else 'BounceStand')
        p.start(pivot)
        ht=1.721 if not k else 1.372
        rig(p,ht,.408)
        wire(p,(0,ht,0),(.179,.023,.278),.229,.008)
        p.slab(.166,.039,.314,.203,.056,.11,silk,METAL)
        p.start((pivot[0],ht,pivot[2]),(.0,yaw,0))
        p.rod((-.119,0,0),(.118,0,0),.046,dull)
        for a in [-1,1]:
            p.rod((a*.095,0,0),(a*.095,.171,0),.019,ink)
        p.finish()
        p=Part('PhotoBrolly' if not k else 'EnamelBounce')
        p.start((.0,0,.0),(.21 if not k else .07,0,0))
        pts=[]
        faces=[]
        dyes=[]
        spokes=10
        width=.581 if not k else .314
        def point(i,j):
            a=tau*i/(spokes*3)
            t=j/6
            d=width*t
            z=(.332 if not k else .098)*t*t+(.0 if not i%3 else .014*t)
            return (d*cos(a),d*sin(a),z)
        for i in range(spokes*3):
            for j in range(7):
                pts.append(point(i,j))
                if j:
                    a=i*7+j
                    b=((i+1)%(spokes*3))*7+j
                    faces.append((a-1,a,b,b-1))
                    dyes.append(choose(['d7ceb4','d2c5a4','d6caab']) if not k else paper)
            if i%3==0:
                p.pipe([point(i,j) for j in range(7)],.004,metal,METAL)
                if not k:p.rod(point(i,4),(0,0,.369),.004,metal)
        p.add(pts,faces,dyes[0],FABRIC,True)
        p.shades[-len(faces):]=[linear(c) for c in dyes]
        loop(p,(0,0,.332 if not k else .098),(width,0,0),(0,width,0),.008 if not k else .013,ink if not k else '436356',METAL,40)
        p.rod((0,0,-.12),(0,0,.013),.039,ink)
        if not k:
            p.rod((0,0,-.092),(0,0,.448),.014,metal)
            p.rod((0,0,.306),(0,0,.588),.081,ink,METAL,27,.073)
            p.rod((0,0,.278),(0,0,.314),.087,'e7daaa',LAMP,27)
            p.box(0,.056,.601,.081,.06,.044,ink)
            p.pipe([(0,.02,.619),(.08,.02,.63),(.116,-.243,.705),(.029,-.866,.576),(.0,-1.336,.316)],.008,ink)
        obj=p.finish((pivot[0],ht+.16,pivot[2]))
        obj.rotation_euler[2]=yaw
    p=Part('SittingMat')
    for j in range(4):
        p.box(-1.11,.006+.001*j,-1.918,2.931-.053*j,.003,.8-.033*j,'7f493b' if j%2 else 'ac9169',FABRIC)
    p.finish()

def make():
    curtains()
    for i in range(2):tuber(i)
    lens()
    light()
