"""Street-level fixtures for the Saturday ride, in the wall frame of the shop.
+Z points out of the shop. The two barber poles deliberately have different paint.
"""
from random import Random
from forms import *

random = Random(7135)
pick=random.choice
u=random.uniform
steel='414a49'
iron='495654'
trim='dfcda6'
brick='a4523d'
board='44675f'
grip='393834'
balsa='a37a51'

def entrance(p):
    # Under a three-storey building, one gate shut against either wall.
    for s in [-1,1]:
        x=s*2.599
        p.box(x,1.476,-3.67,.807,3.46,7.4,'9e8063',WALL)
        p.box(x,1.568,.08,.841,3.15,.284,'9e7355',WALL)
        p.box(x,.557,.252,.84,1.242,.127,'6b6654',WALL)
        for i in range(18):p.box(x,1.271+i*.105,.23,.765,.011,.024,'815743',WALL)
        p.box(2.183*s,.697,-3.67,.083,1.222,7.323,'3d7166',PAINT)
        for h in [.336,1.089,2.451]:
            p.box(2.105*s,h,-1.433,.04,.054,3.054,iron,METAL)
        for i in range(13):p.box(2.105*s,1.398,-2.889+i*.243,.041,2.233,.038,steel,METAL)
        p.box(2.092*s,.672,-1.447,.036,.893,2.936,'3a594e',METAL)
        for i in range(7):
            p.box(2.061*s,.692,-2.729+i*.43,.042,.793,.057,'527365',METAL)
        # Direction marks on the gate returns.
        for i in range(3):
            p.box(2.036*s,.828,-1.821+i*.238,.022,.514,.115,trim if i%2 else brick,PAINT,(.216,0,0))
        p.box(x,2.435,.287,.634,.541,.044,'2e5964' if s>0 else '5d513a')
        p.box(x,1.806,.277,.457,.552,.041,'dad2b8',PAPER,(0,0,-.071*s))
        for j in range(7):p.box(x,1.601+.057*j,.303,.381 if j<6 else .19,.012,.013,brick if j==6 else '71685c')
        p.rod((1.95*s,3.,-7.4),(1.95*s,3.,.14),.078,'8a7b62')
    p.box(0,3.152,-3.677,5.94,.258,7.321,'665c47',WALL)
    p.box(0,2.95,.151,6.047,.702,.39,'255751',METAL)
    p.box(0,3.336,.091,6.12,.144,.983,'beb89a',WALL)
    for h in [2.674,3.211]:p.box(0,h,.358,5.86,.017,.014,'c7b587')
    for z in [-1.4,-6.2]:
        p.slab(.0,2.998,z,1.386,.102,.433,'8a886e',METAL,.046,.012)
        p.box(0,2.928,z,1.177,.076,.25,'b4c8ad',LAMP)
    for i in range(13):
        p.box(0,.072,-.381-.575*i,4.417,.061,.564,pick(['7d7b6b','78786b','726e5d']),ROAD)
    # Blue enamel sign pointing into a smaller lane.
    p.rod((2.369,3.811,.06),(2.369,3.811,2.266),.038,iron)
    p.rod((2.369,4.574,.042),(2.369,3.811,1.438),.022,iron)
    p.box(2.369,3.369,1.374,.093,.968,1.593,trim)
    p.box(2.369,3.369,1.374,.125,.884,1.524,'2f607b')

    gate_store(p)

def gate_store(p):
    # What you see through the gate: the blinds, the open door, a handcart.
    p.box(0,-.001,-11.871,20,.213,9.013,'918676',ROAD)
    for s in [-1,1]:
        p.box(s*5.97,1.924,-10.873,3.09,4.1,7.241,'9d876c',WALL)
        p.box(s*4.033,.241,-11.293,1.573,.274,7.49,'7d7462',WALL)
        p.box(s*4.432,3.68,-10.981,1.288,.292,7.815,'635f50',WALL)
        p.rod((s*4.157,.213,-9.03),(s*4.157,3.486,-9.03),.066,steel)
        p.rod((s*4.157,.213,-13.09),(s*4.157,3.486,-13.09),.066,steel)
    p.box(0,2.534,-15.37,14.361,5.21,1.395,'a38d68',WALL)
    for i in range(11):
        h=4.614+i*.105
        p.box(0,h,-14.626,11.076,.018,.078,'b79976',WALL)
    p.box(0,3.654,-14.211,10.594,.721,.533,'46675b',METAL)
    for h in [3.329,3.957]:p.box(0,h,-13.923,10.408,.022,.026,'e2c688')
    p.box(0,3.224,-14.183,10.741,.116,1.381,'d3c8ac',WALL)
    p.box(0,.302,-13.923,7.527,.441,1.349,'8e8974',WALL)
    p.box(0,.184,-13.135,7.615,.205,.479,'989680',WALL)
    p.box(0,1.821,-14.518,6.725,2.631,.234,'233e40',WALL)
    for i in range(8):
        x=.83*(i-3.5)
        p.box(x,1.653,-14.375,.817,2.384,.091,pick(['445d5a','3e5048','253839']))
        p.box(x,.794,-14.233,.815,.589,.171,board)
        p.box(x,2.571,-14.277,.806,.084,.126,iron,METAL)
        for s in [-1,1]:p.box(x+.413*s,1.816,-14.28,.055,2.639,.095,iron,METAL)
        if i in [0,1,5,6]:
            for k in range(7):p.box(x+.111*(k-3),1.896,-14.142,.108,1.428,.041,pick(['757c64','827a5f','818870']),FABRIC)
        elif i in [2,4]:
            for k in range(2):
                p.box(x,1.494+.52*k,-14.186,.373,.482,.027,brick if k else trim,PAPER,(0,0,.063))
                for r in range(4):p.box(x,1.362+.079*r+.52*k,-14.163,.274,.03,.014,trim if k else board)
    p.box(-.552,1.622,-14.076,.066,.595,.072,'b49878')
    for i in range(25):
        x=(i-12)*.328
        c=brick if i%3 else 'd1b48b'
        p.box(x,2.937,-13.712,.329,.057,1.722,c,FABRIC,(.267,0,0))
        p.box(x,2.612,-12.886,.33,.194,.036,c,FABRIC)
    for x in [-3.46,3.46]:
        p.rod((x,.472,-12.881),(x,2.721,-12.881),.025,iron)
        for i in range(4):
            y=2.264-i*.464
            p.rod((x,y,-12.744),(x,y+.314,-12.744),.261,'aa4325',FABRIC,12,.183)
            p.rod((x,y-.098,-12.744),(x,y+.036,-12.744),.106,'b88638',PAINT,9)
    p.pipe([(-4.313,4.431,-11.67),(-1.776,3.932,-11.258),(1.926,3.768,-11.543),(4.133,4.49,-10.187)],.012,'343736')
    for x in [-2.183,-1.207,1.286]:
        for k in range(4):
            p.box(x,.256+k*.259,-11.738,.796,.249,.692,pick([balsa,'40584d','527970']),WOOD)
            for r in range(3):p.box(x,.173+k*.259+.082*r,-11.384,.721,.023,.024,'72523f',WOOD)
    for i in range(342):
        x=u(-3.621,3.611)
        z=u(-12.496,-7.431)
        p.box(x,.112,z,.079,.009,.043,pick(['ad6939','bf9941','cca852','917144']),PAPER,(0,u(0,3.141),0))

def chair(p,x,z):
    for side in [-1,1]:
        for s in [-1,1]:p.rod((x+.184*s,0,z+.19*side),(x+.137*s,.448,z+.143*side),.027,balsa,WOOD,6)
    p.slab(x,.455,z,.419,.064,.413,'866143',WOOD,.025,.007,steps=1)

def barber(p,s):
    x=2.01
    # Sun-faded porcelain, aluminium end caps, perforated pressed shade.
    for h in [.594,2.265]:
        p.box(x,h,.531,.216,.139,.923,iron,METAL)
    for h in [.432,2.154]:
        p.rod((x,h,.992),(x,h+.227,.992),.166,trim if s>0 else brick,METAL,16)
        for t in [0,.161]:
            p.rod((x,h+t,.992),(x,h+.067+t,.992),.181,steel,METAL,16)
    pole=Part('FrontPole' if s>0 else 'OldPole')
    pole.rod((0,0,0),(0,1.504,0),.158,'e0cdb8',METAL,28)
    # Keep the origin in local space for an animated helical stripe in Godot.
    pole.finish(tuple(p.transform@V((x,.654,.992))))
    for i in range(2):chair(p,-2.06+i*.668,.986)
    p.box(-2.15,1.531,.173,.739,.98,.054,'ddc190',PAPER)
    for k in range(5):
        p.box(-2.477+k*.156,1.553,.204,.033,.884,.013,'917854')
    p.box(2.02,3.595,.75,.138,1.113,1.18,trim)
    p.box(2.02,3.595,.75,.163,1.033,1.092,brick if s>0 else board)
    p.box(-1.226,.527,1.511,.771,.979,.039,'815536',WOOD,(-.131,0,0))
    p.box(-1.226,.542,1.548,.656,.848,.024,'2e4744',WALL,(-.131,0,0))
    p.box(-1.226,.467,1.216,.767,.938,.041,'73462f',WOOD,(.432,0,0))

def produce(p,left):
    p.start(left[0],left[1])
    for k in range(3):
        x=1.385-k*1.186
        z=1.39-.274*k
        for j in range(1+k%2):
            p.box(x,.209+j*.389,z,1.061,.374,.768,board if k%2 else balsa,WOOD)
            for i in range(4):
                p.box(x,.058+.079*i+j*.389,z+.389,.963,.044,.029,pick(['916743','735437','ac7941']),WOOD)
        for i in range(15):
            xx=x+(i%5-2)*.171
            zz=z+(i//5-1)*.191
            at=.427+.389*(k%2)
            c=pick([['d4bb6d','c4b776','bf904f'],['ad4b2b','af6d2f','b85634'],['749452','a2ac54','576d3e']][k])
            p.rod((xx,at-.046,zz),(xx+.027,at+.051,zz),.087,c,PAINT,6,.069)
            p.rod((xx+.027,at+.051,zz),(xx+.043,at+.085,zz),.069,c,PAINT,6,.028)
        p.box(x,.529+(k%2)*.428,z+.39,.302,.132,.018,'d3b880',PAPER,(0,0,.121))
    p.rod((-2.611,.0,1.41),(-2.611,3.097,1.41),.029,'536050')
    for k in range(14):
        tone='ad4a38' if k%2==0 else 'c9b38d'
        x=-2.417+.372*k
        p.box(x,2.319,1.75,.374,.06,2.043,tone,FABRIC,(.231,0,0))
        p.box(x,1.998,2.739,.375,.233,.037,tone,FABRIC)
    for x in [-2.477,2.499]:
        p.rod((x,0,2.496),(x,2.182,2.496),.027,iron)

def hotfood(p,s,j):
    # A batter stall, nested steamers and metal cake lids.
    c='567263' if j==6 else 'a04c31'
    p.slab(1.438,.497,1.097,1.841,.936,.799,c,METAL,.038,.017)
    p.box(1.438,.634,1.529,1.571,.392,.073,'d0b173')
    p.slab(1.438,.987,1.097,1.945,.071,.906,'bcac8c',METAL,.029,.012)
    for k in range(2):
        x=1.+k*.784
        for n in range(2+k):
            p.rod((x,1.036+.126*n,1.121),(x,1.152+.126*n,1.121),.31,balsa,WOOD,12)
            p.rod((x,1.031+.126*n,1.121),(x,1.061+.126*n,1.121),.328,'b7904b',WOOD,12)
        p.rod((x,1.287+.126*k,1.121),(x,1.402+.126*k,1.121),.323,'a28a59',WOOD,12,.088)
    for t in [-1.,1.]:
        p.rod((1.402+t*.878,.94,1.51),(1.402+t*.878,2.06,1.51),.027,'8d8d72')
    p.slab(1.418,2.042,1.197,1.936,.106,.975,'846b47',WOOD,.038,.009)
    for k in range(6):
        p.box(-2.319,.426+.169*k,.146,.637,.151,.051,'b5aa80')
    chair(p,-1.893,1.295)

def bookstall(p):
    for i in range(2):
        x=1.674-3.351*i
        p.box(x,.557,.929,1.426,1.114,.68,'674833',WOOD)
        for k in range(3):
            y=.453+k*.326
            p.box(x,y-.071,1.309,1.335,.418,.184,'5c4231')
            p.box(x,y-.138,1.398,1.402,.064,.187,'975f37',WOOD)
            for n in range(6):
                c=pick(['b26c4b','96775a','a9a367','546c65','376478','74805b'])
                p.box(x+.213*(n-2.5),y,1.489,.207,.275,.052,c,PAPER,(-.276,0,.013*n))
                p.box(x+.213*(n-2.5),y+.054,1.526,.167,.049,.008,trim,PAPER,(-.276,0,0))
        for n in range(5):
            p.box(x+u(-.141,.141),1.152+.064*n,.896,.512,.058,.339,pick(['c2855a','ccaa5a','987a5b']),PAPER,u(-.17,.17))
