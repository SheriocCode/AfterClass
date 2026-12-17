"""A blue-rimmed enamel pan. Three pears and eight fingers of ice.
Local origin of each shell is the centre of the fruit on the kitchen sill.
"""
from math import sqrt
from random import Random
from forms import *
from seeds import oval
from north_window import lathe, brass_ring

def fruit(n,shade):
    p=Part('Pear'+str(n))
    rng=Random(308+n)
    outline=[(-.054,.001),(-.059,.014),(-.056,.027),(-.042,.046),
             (-.029,.052),(-.01,.053),(.008,.047),(.026,.036),(.044,.022),
             (.049,.016),(.046,.006),(.045,.001)]
    lathe(p,0,0,0,outline,shade,PAINT,24)
    for j in range(170):
        a=rng.uniform(0,tau)
        i=rng.randrange(2,len(outline)-3)
        y,r=outline[i]
        h,s=outline[i+1]
        l=rng.random()
        v=(1-l)*r+l*s
        y=y*(1-l)+l*h
        oval(p,(v*sin(a),y,v*cos(a)),(.001,.0011,.001),rng.choice(['be8646','946042','543524','845135']),PAINT,n=5,h=2)
    p.pipe([(0,.044,0),(.006,.065,.003),(.013,.071,.001)],.0027,'594128',WOOD)
    p.rod((-.008,.046,.011),(.003,.06,.001),.0019,'876639',WOOD)
    if n==0:
        p.add([(.008,.068,.003),(.02,.078,.003),(.039,.079,.009),(.024,.069,.013)],[(0,1,2,3)],'887832',PAINT)
    elif n==1:
        p.rod((.002,.061,.003),(-.019,.074,-.003),.0016,'69533b',WOOD)
    else:
        p.pipe([(.038,-.044,.025),(.041,-.035,.031),(.041,-.026,.032),(.048,-.017,.022)],.001,'d5a467',PAINT)
    p.finish((3.986+(n-1)*.13,7.,-1.451))

def glaze(i):
    p=Part("IcePetal"+str(i))
    depths=[(-.058,.006),(-.055,.032),(-.042,.049),(-.024,.057),(-.006,.057),(.013,.049),(.032,.036),(.05,.019),(.052,.01)]
    # The two sides of a crack share a profile. Same curve at 0 and 8.
    rng=Random(i+12)
    def edge(n,j):
        return tau*(n+.175*sin(1.93*j+(n%8)*32.23))/8
    def point(n,j,k,th=.0):
        y,r=depths[j]
        a=edge(n,j)+k*(edge(n+1,j)-edge(n,j))
        return ((r+th)*cos(a),y,(r+th)*sin(a))
    pts=[]
    faces=[]
    for j in range(len(depths)):
        for k in range(6):
            pts.append(point(i,j,k*.2))
            if k*j:
                a=6*j+k
                faces.append((a-7,a-1,a,a-6))
    p.add(pts,faces,'b3cbcb',PAINT,True)
    p.pipe([point(i,j,.006,.0003) for j in range(len(depths))],.00109,'f3efcf',PAINT,4)
    for j in range(8):
        k=rng.uniform(.06,.9)
        p.rod(point(i,j,k),point(i,j+1,k-.03),.00056,'d6e6df',PAINT,4,.00019)
    p.finish((3.986,7.,-1.451))

def make():
    p=Part('OldPan')
    lathe(p,0.,0.,0.,[(0.,.001),(.004,.154),(.011,.16),(.102,.218),(.117,.221),(.121,.214),
          (.025,.159),(.011,.001)],'e8dbbd',PAINT,48)
    for y,r in [(.025,.173),(.094,.213),(.118,.223)]:
        brass_ring(p,(0,y,0),r,.0061,'30526c',PAINT,48)
    for j in range(6):
        a=tau*j/6
        p.rod((.178*cos(a),.04,.178*sin(a)),(.187*cos(a),.059,.187*sin(a)),.012,'954731',PAINT,7)
    p.finish((3.986,6.866,-1.451))
    p=Part('PearWater')
    p.rod((0,.079,0),(0,.104,0),.211,'98aeaa',PAINT,48)
    p.finish((3.986,6.866,-1.451))
    for i,c in enumerate(['996738','604131','845233']):fruit(i,c)
    for i in range(8):glaze(i)
