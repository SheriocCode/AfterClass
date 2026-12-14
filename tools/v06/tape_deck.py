"""The same portable tape deck appears on the stone table and in the rewind view.
Dress, dial, keys and axial movement are separate objects. Model in millimetres.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

clear()
def part(id):
    return Part(id)
def finish(q,x=0,y=0,z=0):
    obj=q.finish()
    for v in obj.data.vertices:v.co*=.001
    obj.location=(x*.001,-z*.001,y*.001)
    return obj
def ring(q,x,y,z,r,h,c,n=24,kind=PAINT,r2=None):
    q.rod((x,y,z),(x,y+h,z),r,c,kind,n,r2)
def small(q,x,y,z,w,d,h,c,r=1.25,t=PAINT):
    q.slab(x,y,z,w,h,d,c,t,r,min(h*.28,.55),0,4)
def screw(q,x,y,z,a):
    ring(q,x,y,z,1.89,.29,'111914',16)
    ring(q,x,y+.31,z,1.32,.28,'b2ad99',12,METAL)
    q.box(x,y+.607,z,1.89,.162,.33,'273331',METAL,a)
    q.box(x,y+.618,z,1.88,.17,.31,'273331',METAL,a+pi/2)
def front(q,x,y,z,w,h,c):
    q.box(x,y,z,w,h,.239,c)
q=part('ClassDeck')
# Rounded two-colour moulding. The corner feet sit 20mm below the tape.
small(q,0,-12.56,0,149.5,104.6,12.2,'152023',7.2)
small(q,0,-8.51,0,150.52,105.28,3.1,'344c49',7.2)
small(q,0,-6.5,0,149.7,104.9,1.36,'0d191c',7.2)
small(q,0,5.97,0,151,106,23.81,'2d4445',7.51)
small(q,0,16.8,0,151.2,106.3,3.44,'bdac8a',7.3,METAL)
small(q,0,18.42,0,150.2,104.94,2.11,'263b38',7.15)
for z in [-43,43]:
    for x in [-62,62]:ring(q,x,-21.,z,4.45,3.66,'121718',14)
for ix in range(40):
    x=-61.45+ix*3.12
    q.box(x,-1.53,-52.969,1.123,5.822,.536,'151e1f')
# Clay coloured radio dial and analogue scale.
small(q,-5.2,19.54,-39.,125.,16.1,.85,'171e20',1.56)
small(q,-5.2,19.99,-39.,123.,13.6,.66,'635c49',1.45,METAL)
small(q,-5.2,20.383,-39.,121.,12.,.49,'1e2927',1.)
for z in [-42.51,-38.77]:
    q.box(-5.7,20.736,z,117.5,.165,.332,'c3bb97')
for j in range(81):
    h=3.115 if j%4==0 else (2.195 if j%2==0 else 1.112)
    q.box(-62.3+j*1.413,20.768,-42.2+h*.5,.339,.18,h,'ddcba2' if j%4==0 else '9c9f7c')
for j in range(26):q.box(-25.14+j*2.9,20.766,-36.59,1.74,.126,1.521,'fe9745' if j<9 else '556c57')
for j in range(2):screw(q,-70+j*140,19.57,-28.24,.657+j*.411)
for j in range(2):screw(q,-70+j*140,19.57,42,.42+j*.711)
ring(q,64.,19.56,-39.,4.72,.672,'172321')
ring(q,64.,20.19,-39.,3.322,1.358,'b7371f',20,PAINT,2.21)
ring(q,64.,21.54,-39.,2.181,.86,'ff6043',20,LAMP,1.81)
q.box(63.51,22.473,-39.35,1.212,.157,1.112,'ffc697',LAMP)
# Lid with brushed edge, inset dark window and a cream paper label.
small(q,-9.,19.54,4.826,115.8,68.69,2.71,'111a1a',4.)
small(q,-9.,20.956,4.826,113.9,67.,2.14,'aa9574',3.75,METAL)
small(q,-9.,21.81,4.826,111.56,64.22,1.39,'232929',3.)
small(q,-9.,22.42,4.747,101.76,58.24,1.18,'3f3832',3.83)
small(q,-9.,22.86,3.01,98.812,50.71,1.2,'a48a62',2.74)
small(q,-9.,23.39,2.704,97.66,49.43,.73,'ede1bf',2.35,PAPER)
for i in range(3):
    q.box(-9.,23.873,17.773+i*2.53,96.48,.2,2.22,['ae462e','cf6234','e19446'][i],PAPER)
q.box(-9.,23.933,-10.251,95.13,.24,.579,'698384',PAPER)
q.box(-48.6,24.01,-16.399,14.195,.31,9.871,'af4930',PAPER)
q.box(-9.,23.876,-12.419,54.795,.221,.22,'b49e77',PAPER)
small(q,-9.,23.94,3.,82.227,22.5,.79,'ad9c77',8.)
small(q,-9.,24.473,3.,80.585,20.636,.65,'191d1a',7.65)
small(q,-9.,24.933,3.,32.4,10.11,.42,'606359',3.21,METAL)
for x,s in [(-32.1,1),(14.1,-1)]:
    ring(q,x,24.971,3,9.34,.62,'8e8167',40,METAL)
    ring(q,x,25.53,3,8.216,.41,'322c24',36)
    ring(q,x,25.92,3,7.012,.44,'171e1f',32)
    for i in range(6):
        q.box(-9.+s*(9+i*1.31),25.227,3,.531,.16,6.96-.243*i,'36271c',PAINT,-.149*s)
for i in range(11):
    q.box(-20.566+i*2.28,25.278,7,.452,.222,3.282 if i%5==0 else 1.79,'e3c691')
for x in [-53.7,35.7]:
    screw(q,x,23.81,10.,x*.33)
for x in [-53.,35.]:
    ring(q,x,23.78,-6.,2.27,.394,'332f25',16)
for x in [-38.41,20.41]:
    q.rod((x-6.,20.873,-29.86),(x+6.,20.873,-29.86),1.8,'918c7c',METAL,10)
for sign in [-1.,1.]:
    q.box(-9+sign*53,22.63,3.,.47,.246,47.99,'807768')
# Handset speaker grille, painted switch, volume wheel, sockets.
for i in range(25):
    small(q,59.,19.659,-24.391+2.37*i,13.928,1.448,.52,'142021',.465)
    q.box(59.,19.965,-23.75+2.37*i,13.342,.14,.196,'647a70')
for i in range(2):
    small(q,59.,19.77,36.154+i*2.312,14.,1.535,.853,'d37639',.66)
q.rod((74,3.,27.48),(77.2,3.,27.48),11.711,'222629',PAINT,30)
for i in range(36):
    a=tau*i/36.
    q.box(77.2,3.+10.853*cos(a),27.48+10.853*sin(a),1.775,1.123,.927,'a29678',METAL,(a,0,0))
for z in [-33.27,-18.8]:
    q.rod((74,3,z),(77.4,3,z),5.393,'948457',METAL,16)
    q.rod((77.4,3,z),(77.74,3,z),3.3,'161f1d',METAL,12)
for z in [2.187,6.514]:
    q.box(-75.766,-.37,z,1.773,11.8,2.873,'c7793c')
# Thin tape around the battery door. No back plate beneath the AA pair.
for z in [-14.,1.13]:
    q.rod((-46,-15.5,z),(12.,-15.5,z),7.15,'aa582d',PAINT,16)
    q.rod((-.43,-15.5,z),(9.,-15.5,z),7.21,'c5bc97',METAL,16)
q.box(-24,-22.936,-7.3,16.4,.395,44.,'dbb477',PAPER,.131)
# Housing of the genuine push buttons.
small(q,-4.56,17.571,49.13,116.28,14.83,5.736,'162525',2.12)
for i in range(11):
    q.box(61.547+i*.73,6.61,53.18,.31,11.3,.549,'b1af82')
for row in range(2):
    front(q,-4.43,-2.66+row*2.33,53.024,99.,.55,'738576')
for x in [-49.,-22.,5.,32.]:
    front(q,x,5.2,53.2,.612,8.73,'1b2521')
finish(q)
for i in range(4):
    q=part('Key'+str(i))
    small(q,0,0,0,24.516,15.384,7.434,'7a392b' if i==3 else '676d63',1.622)
    small(q,0,3.5,0,23.944,14.44,1.561,'da5934' if i==3 else 'c9c7a5',1.49)
    small(q,0,1.231,7.316,22.7,.942,1.35,'f49c69' if i==3 else 'e4d8b0',.52)
    if i==3:
        q.box(0,4.435,-.137,6.76,.312,6.225,'f5d39e')
    else:
        n=1 if i==1 else 2
        sign=-1 if i==0 else 1
        for j in range(n):
            x=j*6.321-(n-1)*3.161
            pts=[(x+sign*3.012,4.457,0.),(x-sign*2.623,4.457,-3.514),(x-sign*2.623,4.457,3.514)]
            q.add(pts,[(0,1,2) if sign>0 else (0,2,1)],'133a32')
    finish(q,-45.34+i*27.1,21.48,48.88)
for i,x in enumerate([-32.1,14.1]):
    q=part('Wheel'+str(i))
    ring(q,0,0,0,6.68,.562,'e1d5b5',28,PAINT)
    ring(q,0,.54,0,4.26,.723,'272925',28)
    for j in range(6):
        a=tau*j/6
        q.box(3.827*cos(a),1.126,-3.827*sin(a),2.21,.731,1.51,'e6d7b0',PAINT,a)
    q.box(5.21,.71,0,1.667,.223,.797,'c45232')
    finish(q,x,26.43,3.)
q=part('Tune')
q.box(0,0,0,1.136,.853,11.3,'eb542e',LAMP)
q.box(0,.476,3.,2.76,.523,4.1,'ffbc68',LAMP)
finish(q,-15.,21.174,-39.)
q=part('Buds')
def cord(q,points,r,c):
    pts=list(map(V,points))
    points=[]
    for i in range(len(pts)-1):
        p0,p1,p2,p3=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(len(pts)-1,i+2)]
        for j in range(4):
            t=j/4
            points.append(.5*(2*p1+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t*t*t))
    q.pipe(points+[pts[-1]],r,c,PAINT,8)
# The left lead has been spliced once and insulated with tape.
q.rod((76.,3.,-18.8),(88.,3.,-18.8),4.172,'171b1d',PAINT,12)
for j in range(4):q.rod((87+1.676*j,3.,-18.8),(88.17+1.676*j,3.,-18.8),3.842-j*.432,'29302e',PAINT,12)
cord(q,[(92,3,-18.8),(102,-.16,-17.62),(117,-12,-9),(123,-18,-5),(124,-18.6,6),(121,-18.6,22),(110,-18.6,36),(96,-18.6,46),(79,-18.6,67),(60,-18.6,83),(37,-18.6,89),(24,-18.6,88)],1.14,'252928')
for j in range(2):
    cord(q,[(24,-18.6,88),(10.,-18.86,87-j*2),(-8,-18.9,74-j*3),(-32,-18.96,68-j*6),(-66,-19.041,79-j*8),(-88,-19.017,72-j*11),(-99,-18.975,50-j*8),(-102-j*23,-13.53,23.3-j*9)],.865,'212120')
    q.start((-102-j*23,-13.5,22-j*9),-.133+j*.521)
    q.rod((0,0,2.),(0,1,-18.7),2.642,'b7b19b',PAINT,10,3.32)
    q.rod((0,.18,-4),(0,.4,-6.78),2.91,'b44639' if j else '315778',PAINT,10)
    ring(q,0,1,-19.2,4.322,4.,'b2a782',14,PAINT,7.)
    ring(q,0,5,-19.2,7.2,2.5,'342e25',14)
    ring(q,0,7,-19.2,6.64,.92,'948f7f',14)
    for k in range(7):ring(q,cos(k*tau/7)*3.575,7.89,-19.2+sin(k*tau/7)*3.575,.677,.296,'242524',7)
    q.start()
q.rod((-22,-19.58,68.91),(-13.5,-19.58,71.188),1.573,'b39253',PAPER,9)
finish(q)
output('Homeroom06',(.028,.256,.17),(0,.008,0))
