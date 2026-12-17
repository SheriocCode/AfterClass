"""A child's cupped hands, pivots at the heel of the palm. Y up.
Fingers taper and curve independently, the little fingers touch first.
All coordinates in metres. Only in view between the two green stones.
"""
from forms import *
from seeds import oval

def child(side):
    p=Part('PalmRight' if side>0 else 'PalmLeft')
    flesh='d1a184'
    finger='dca98c'
    line='b77c63'
    nail='e8c4a6'
    def sweep(rows,c,tag=PAINT,n=16,square=.881):
        points=[]
        faces=[]
        for i,(x,y,z,w,h,arch) in enumerate(rows):
            for j in range(n):
                a=tau*j/n
                u=(1 if cos(a)>0 else -1)*abs(cos(a))**square
                v=(1 if sin(a)>0 else -1)*abs(sin(a))**square
                points.append((side*(x+w*u),y+h*v+arch*u*u,z))
                if i:
                    q=(i-1)*n+j
                    r=(i-1)*n+(j+1)%n
                    faces.append((q,q+n,r+n,r))
        faces.extend([tuple(range(n)),tuple(reversed(range(len(points)-n,len(points))))])
        if side==-1:faces=[f[::-1] for f in faces]
        p.add(points,faces,c,tag,True)
    # Wrist, thenar and hypothenar pads and curved metacarpal arc.
    sweep([(.019,.036,.12,.029,.023,0),(.012,.023,.081,.025,.022,0),(.008,.009,.045,.023,.017,0),
           (.004,-.001,.009,.022,.016,.002),(.001,-.005,-.004,.026,.016,.004),(.002,-.009,-.022,.035,.016,.006),
           (.001,-.011,-.036,.035,.014,.008),(-.001,-.01,-.055,.034,.013,.007),
           (-.001,-.008,-.064,.033,.012,.007),(.0,-.006,-.071,.032,.008,.005),(.0,-.005,-.076,.024,.005,.004)],flesh)
    for i in range(4):
        x=[-.0261,-.0106,.006,.0225][i]
        tip=[-.106,-.124,-.131,-.121][i]
        r=[.0072,.0085,.0087,.0083][i]
        drop=(.001-.001*i)
        section=[]
        for k,z in enumerate([-.055,-.065,-.073,-.084,-.101,-.109,-.119,-.124,-.129,-.131]):
            f=(-.055-z)/.076
            y=drop+.0055*(x/.026)**2-.008+.014*f+.013*f*f
            a=x+.0035*(i-1)*f
            w=r*[1.036,1.113,1.07,.985,1.,.89,.856,.802,.55,.26][k]
            section.append((a,y,-.055+(tip+.055)*f,w,w*.94,.0))
        sweep(section,finger if i in [0,3] else 'd7a081',n=12)
        for step in [3,5]:
            a,y,z,w,h,_=section[step]
            p.pipe([(side*(a-w*.73),y+.71*h,z-.0003),(side*a,y+h,z),(side*(a+w*.73),y+h*.71,z+.0004)],.00039,line,PAINT,4)
    # Thumb pad and a sliver of nail seen along the outside edge.
    sweep([(.013,-.002,-.002,.011,.012,0),(.021,.002,-.012,.014,.015,.002),(.028,.005,-.023,.015,.015,.003),
           (.037,.013,-.033,.012,.013,.0),(.043,.019,-.043,.01,.012,.0),(.047,.025,-.051,.009,.011,.0),
           (.05,.03,-.058,.009,.01,.0),(.051,.031,-.065,.006,.008,.0),(.051,.031,-.068,.002,.003,.0)],finger)
    oval(p,(side*.0558,.0373,-.057),(.0038,.0014,.0056),nail,PAINT,(.24,side*.13,side*-.678),10,4)
    for path in [[(-.023,.008,-.049),(-.009,.003,-.045),(.019,.007,-.047)],
                 [(.019,.009,-.037),(.009,.006,-.031),(.008,.01,-.016)],
                 [(-.024,.009,-.033),(-.016,.007,-.028),(.001,.006,-.026)]]:
        p.pipe([(side*x,y,z) for x,y,z in path],.00053,line,PAINT,5)
    for j in range(2):
        p.pipe([(side*a,.0164+.003*j-.001*abs(a*41),.011+.007*j+a*.135) for a in [-.013,.0,.017]],.00044,line,PAINT,5)
    # The cuff has been folded up twice but will still get wet.
    sweep([(.077,.117,.373,.051,.05,0),(.043,.067,.218,.044,.037,.0),(.026,.04,.139,.039,.042,.0),
           (.024,.038,.124,.045,.043,0),(.019,.035,.113,.041,.038,0),(.016,.031,.091,.034,.031,0)],'5b8283',FABRIC)
    sweep([(.024,.038,.132,.044,.046,0),(.024,.039,.121,.048,.046,0),(.019,.034,.109,.042,.04,0),
           (.018,.032,.096,.041,.038,0),(.014,.03,.082,.044,.042,.0),
           (.012,.028,.074,.039,.036,0),(.012,.026,.073,.03,.028,.0)],'afb89d',FABRIC)
    for i in range(2):
        z=.084+.009*i
        sweep([(.015,.029,z+.005,.044,.042,.0),(.015,.029,z,.044,.043,0)],'697c71',FABRIC)
    p.finish((-3.132+.032*side,.0,-3.924))

def minnow():
    p=Part("LittleFish")
    oval(p,(.0,.0,.0),(.033,.0086,.0079),'656149',PAINT,(.0,.0,-.011),12,7)
    oval(p,(.004,.005,.0),(.025,.005,.007),'4b594e',PAINT,n=10,h=5)
    for s in [-1,1]:
        oval(p,(.022,.004,.005*s),(.0027,.0027,.0026),'d7bf79',PAINT,n=8,h=6)
        oval(p,(.022,.005,.006*s),(.0019,.0019,.0019),'1f2421',PAINT,n=7,h=5)
        p.rod((.014,.001,.008*s),(-.019,.001,.006*s),.00081,'beac79',PAINT,4,.00046)
        p.add([(.008,.003,.006*s),(.007,.002,.005*s),(-.004,.0,.016*s),(.0,.002,.016*s)],[(0,1,2),(0,2,3)],'9e924e')
    p.add([(-.011,.007,.0),(-.007,.014,.001),(.008,.009,.0)],[(0,1,2)],'645e3d')
    p.finish((-3.131,.034,-3.993))
    p=Part("SmallTail")
    p.add([(.005,.004,0),(.005,-.004,.0),(-.017,-.011,.0),(-.012,.002,0),(-.016,.012,.0)],
          [(0,1,3),(1,2,3),(0,3,4)],'827642')
    p.rod((.0,.0,.0),(-.011,.0,.0),.0038,'69512f',PAINT,7,.001)
    p.finish((-3.158,.034,-3.993))
