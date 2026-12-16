"""North Lane, lunar New Year's Eve 2001, in the room behind July's red phone.
Run in Blender 4.5. Metres, Y up as in the rest of this set.
The projection of the paper is made by the actual open window and sun.
"""
import sys
from pathlib import Path
from random import Random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *

rng=Random(20010123)
pick=rng.choice
u=rng.uniform
BIRCH='ae8253'
ELM='74503c'
CEDAR='503829'
RED='bc3026'
COAL='241f22'
JADE='3d594f'
BONE='d3c5a4'
INK='293840'
clay=['805844','956149','834738','7d4635','775340','a86857']
def ring(p,x,y,z,r,c,t=.006,tag=METAL,n=24):
    p.pipe([(x+r*sin(i*tau/n),y,z+r*cos(i*tau/n)) for i in range(n)],t,c,tag,6,True)
def glaze(p,x,y,z,steps,c,tag=PAINT,n=24):
    """Closed ceramic, iron or fruit profile."""
    pts=[];fs=[]
    for j,(h,r) in enumerate(steps):
        for i in range(n):
            pts.append((x+sin(i*tau/n)*r,y+h,z+cos(i*tau/n)*r))
            if j:
                a=(j-1)*n+i;b=(j-1)*n+(i+1)%n
                fs.append([a,b,b+n,a+n])
    fs.append(list(reversed(range(n))))
    fs.append(list(range(len(pts)-n,len(pts))))
    p.add(pts,fs,c,tag,True)
def pickled(p,x,y,z,color):
    glaze(p,x,y,z,[(0,.046),(.015,.055),(.128,.054),(.142,.046),(.155,.042)],color,PAINT,12)
    p.rod((x,y+.148,z),(x,y+.163,z),.046,'985335',METAL,12)
    for i in range(3):
        a=i*tau/3-.1
        p.box(x+.052*sin(a),y+.064,z+.052*cos(a),.066,.043,.005,'e4d699',PAPER,a)
def switch(p,x,y,z):
    p.slab(x,y,z,.091,.036,.084,"cab79b",PAINT,.009,.004,(pi/2,0,0))
    p.box(x,y,z+.022,.036,.054,.014,'85705c',METAL,(.165,0,0))
def room():
    p=Part('WinterRoom')
    # South elevation viewed from inside, opposite July's YardWalls pane no. 2.
    p.box(0,-.085,0,6.59,.162,5.12,"685b52",ROAD)
    for j in range(10):
        for i in range(13):
            x=-3.+i*.5
            z=-2.25+j*.5
            p.box(x,-.009,z,.498,.018,.498,pick(['938575','9f9180','998a76','a99b87','9c8b79']),ROAD)
    p.box(.0,3.053,0,6.5,.14,5.15,'c6b292',WALL)
    for s in [-1,1]:
        p.box(s*3.216,1.5,0,.207,3.1,4.927,'c5b89f',WALL)
        p.box(s*3.108,.457,0,.022,.932,4.87,'858d74',WALL)
        p.box(s*3.084,.952,0,.024,.043,4.87,JADE,WOOD)
        p.box(s*3.093,.069,0,.059,.139,4.87,'4b453d',WOOD)
    p.start((0,0,2.465),pi)
    for x,w in [(-2.888,.51),(.842,4.951)]:
        p.box(x,1.5,0,w,3.093,.226,'c1b399',WALL)
        p.box(x,.484,.121,w,.958,.034,'878d73',WALL)
        p.box(x,.959,.134,w,.058,.063,JADE,WOOD)
        p.box(x,.069,.14,w,.136,.076,CEDAR,WOOD)
    p.box(-2.11,2.676,0,1.301,.832,.272,"c6b69b",WALL)
    p.box(-2.112,1.179,-.525,1.374,2.4,.097,'251922',FABRIC)
    for x in [-2.662,-1.598]:p.box(x,1.129,.117,.092,2.312,.134,ELM,WOOD)
    p.rod((-2.851,2.218,.193),(-1.398,2.218,.193),.019,'5c5347',METAL)
    # Thick, split quilt at the kitchen threshold.
    for j in range(14):
        x=-2.741+j*.094
        c=['70443c','5e3434','724138','75433a'][j%4]
        p.box(x,1.127,.146+.043*sin(j*1.67),.127,2.122,.057,c,FABRIC,sin(j*1.78)*.23)
        for y in [2.035,.865,.292]:
            p.box(x,y,.184+.043*sin(j*1.67),.117,.026,.042,'bd8c65',FABRIC)
        p.box(x,2.195,.177,.026,.061,.048,'544733',METAL)
    p.box(-2.126,2.293,.168,1.306,.105,.177,ELM,WOOD)
    p.start()
    p.box(-.786,.335,-2.456,4.754,.683,.246,'bab09a',WALL)
    p.box(-.786,2.737,-2.456,4.754,.685,.246,'c5bca7',WALL)
    for x,w in [(-2.246,1.821),(1.27,.601),(3.026,.265)]:
        p.box(x,1.518,-2.456,w,1.786,.249,'bfb397',WALL)
    p.box(2.23,2.803,-2.434,1.566,.513,.221,'bfaf96',WALL)
    # Hinged leaves. Keep the pasted square on one panel so the paper never floats.
    for j in [-1,1]:
        leaf=Part('EveEast' if j>0 else 'EveWest')
        h=-j*.343
        leaf.box(h,1.267,0,.685,2.514,.095,'482f28',WOOD)
        leaf.box(h,1.262,.071,.646,2.489,.062,'774035',WOOD)
        for side in [-1,1]:
            for y in [.658,1.818]:
                leaf.box(h,y,.102*side,.549,1.044,.032,'57322a',WOOD)
                leaf.box(h,y,.124*side,.484,.946,.042,'724036',WOOD)
            for y in [.144,1.214,2.364]:
                leaf.rod((0,y-.083,.066*side),(0,y+.081,.066*side),.016,'463e32',METAL)
                leaf.box(-j*.061,y,.048*side,.115,.048,.014,'473f32',METAL)
                for a in [.03,.091]:
                    leaf.rod((-j*a,y,.053*side),(-j*a,y,.061*side),.009,'827366',METAL)
            leaf.rod((-j*.603,1.097,.13*side),(-j*.603,1.097,.179*side),.031,'46332a',METAL)
            leaf.box(-j*.589,1.112,.118*side,.087,.165,.017,'6a5e46',METAL)
            for a in range(16):
                def at(i):
                    return (-j*.603+.071*sin(i*pi/8),1.025+.071*cos(i*pi/8),(.18+.013*sin(i*pi/16))*side)
                leaf.rod(at(a),at(a+1),.009,'4a433a',METAL,8)
        if j>0:leaf.box(h,1.809,.16,.373,.374,.012,'af3526',PAPER,(0,0,pi/4))
        leaf.finish((2.23+j*.686,0.,-2.452))
        p.box(2.23+j*.737,1.273,-2.339,.098,2.553,.097,ELM,WOOD)
        p.box(2.23+j*.856,1.374,-2.315,.122,1.835,.029,'ac3329',PAPER)
    p.box(2.23,2.56,-2.343,1.565,.138,.116,'724e40',WOOD)
    p.box(2.23,2.711,-2.327,1.494,.136,.027,RED,PAPER)
    p.box(2.23,.038,-2.438,1.57,.077,.246,'6d5740',WOOD)
    p.box(2.23,.007,-2.929,1.77,.062,.813,'8e8071',ROAD)
    p.box(2.225,.044,-3.19,1.627,.011,.113,'afa588',ROAD)
    p.box(2.29,.039,-1.761,1.209,.039,.649,'533e38',FABRIC)
    for j in range(32):
        p.box(1.74+j*.036,.062,-1.761,.016,.007,.616,"695545",FABRIC)
    # Keep four actual openings. The sun has to pass through paper and mullions.
    for j in range(5):
        x=-1.34+j*.5775
        p.box(x,1.582,-2.396,.051,1.759,.164,'a4a288',METAL)
        p.box(x,1.582,-2.312,.03,1.758,.005,'e0d8bb',METAL)
    for y in [.739,1.954,2.425]:
        p.box(-.184,y,-2.39,2.379,.066,.159,'cdc8ad',METAL)
    p.box(-.187,.678,-2.272,2.547,.108,.513,'dfd7ba',WALL)
    p.box(-.183,.588,-2.232,2.582,.072,.414,'a49275',WALL)
    p.rod((-1.715,2.629,-2.16),(1.48,2.629,-2.16),.021,ELM,WOOD,9)
    for side in [-1,1]:
        for j in range(7):
            x=-.184+side*(.877+j*.074)
            z=-2.201+.061*cos(j*2.46+side)
            r=(j-3)*.014
            p.box(x,1.594,z,.13,1.986,.069,['6a7772','607572','466262'][j%3],FABRIC,(0,r*7,-r))
            for y in [.843,2.27]:
                p.box(x+(y-1.594)*r,y,z+.04,.12,.052,.049,'b4ab8b',FABRIC,(0,r*5,0))
            p.box(x,2.602,-2.173,.028,.084,.083,'736650',WOOD)
    p.box(-1.326,1.493,-2.062,.421,.072,.133,ELM,FABRIC)
    p.box(1.027,1.5,-2.062,.468,.072,.133,ELM,FABRIC)
    # Bare bulb, cloth wire, porcelain switch, a single repaired plaster seam.
    for x in [-2.9,-1.4,.047,1.51,2.932]:
        p.box(x,2.92,0,.152,.216,4.893,'6c513d',WOOD)
    for z in [-1.86,1.86]:p.box(0,2.758,z,6.176,.148,.156,ELM,WOOD)
    p.pipe([(1.333,1.21,-2.312),(1.333,2.746,-2.312),(.046,2.793,-2.313),(.046,2.77,.034)],.009,'817660',METAL)
    switch(p,1.329,1.246,-2.294)
    p.pipe([(.048,2.946,.0),(.05,2.456,.0),(.044,2.422,.0)],.007,'333226',METAL)
    glaze(p,.044,2.296,0,[(0,.02),(.038,.054),(.067,.053),(.128,.026)],'ffe6a3',LAMP,14)
    glaze(p,.044,2.419,0,[(0,.029),(.034,.026),(.055,.031)],'604337',METAL,12)
    glaze(p,.044,2.422,0,[(0,.169),(.008,.171),(.041,.066),(.044,.036)],'436354',PAINT,24)
    ring(p,.044,2.424,.0,.171,BONE)
    for i in range(81):
        x=u(-2.827,2.76)
        z=u(-2.266,2.27)
        if abs(x)<.92 and abs(z)<.91:continue
        if i%4:p.box(x,.003,z,u(.004,.012),.002,.027,pick([ELM,'79513a',COAL,'be9a70']),WOOD,u(-3,3))
        else:p.box(x,.005,z,.031,.004,.036,pick([RED,"903023"]),PAPER,u(-2,3))
    for i in range(37):
        x=u(-3.071,-.751)
        p.box(x,u(2.13,2.839),2.345,u(.041,.144),.018,.012,'b5a58c',WALL)
    p.finish()

def tea(p,x,y,z,diameter=1.):
    k=diameter
    glaze(p,x,y,z,[(a*k,r*k) for a,r in [(0,.042),(.007,.049),(.054,.082),(.063,.091),(.064,.081),(.009,.044)]],BONE,PAINT,16)
    ring(p,x,y+.062*k,z,.089*k,'274057',.004*k)
    ring(p,x,y+.041*k,z,.071*k,'3a5873',.003*k)
def thermos(p,x,y,z,color):
    glaze(p,x,y,z,[(0,.069),(.028,.079),(.296,.079),(.322,.069),(.363,.037)],color,PAINT,16)
    for i in range(11):
        a=tau*i/11.
        p.rod((x+.077*sin(a),y+.062,z+.077*cos(a)),(x+.077*sin(a),y+.276,z+.077*cos(a)),.003,'b49764',METAL,5)
    ring(p,x,y+.296,z,.077,'a89167')
    p.rod((x,y+.364,z),(x,y+.416,z),.041,'d4ad74',METAL,10)
    p.pipe([(x+.064,y+.302,z),(x+.12,y+.286,z),(x+.117,y+.182,z),(x+.071,y+.081,z)],.014,color,PAINT)
def stove():
    p=Part('Kitchen')
    p.start((-2.358,0,-1.477))
    for x in [-.471,.471]:
        p.box(x,.341,0,.111,.677,1.25,'97614a',WALL)
    p.slab(0,.692,0,1.201,.116,1.31,'5e5550',ROAD,.091,.021)
    for j in range(6):
        z=-.534+j*.193
        for n in range(4):p.box(.527,.091+.158*n,z,.031,.152,.193,'906044',WALL)
    p.box(0,.333,.375,1.047,.672,.463,'745342',WALL)
    p.box(0,.32,.624,.421,.527,.061,'403c34',METAL)
    p.box(0,.337,.662,.332,.182,.018,'211f20',METAL)
    for j in range(5):
        p.box((j-2)*.065,.306,.676,.019,.087,.015,'dd6024',LAMP)
        p.box((j-2)*.065,.354,.676,.013,.084,.016,'a0391e',LAMP)
    p.box(.052,.211,.683,.428,.032,.026,'51463d',METAL)
    for s in [-1,1]:
        p.rod((-.398,.652,-.471),(-.396,2.77,-.471),.081,'685849',METAL,12)
        ring(p,-.396,1.654+s*.676,-.471,.083,'634234',.013)
    glaze(p,.007,.709,.064,[(0,.172),(.049,.234),(.158,.332),(.193,.384),(.208,.388),(.213,.353),(.083,.194)],'272829',METAL)
    ring(p,.007,.917,.064,.374,'615d52',.009)
    for s in [-1,1]:
        p.pipe([(.366*s,.906,-.03),(.444*s,.966,-.027),(.451*s,.967,.127),(.371*s,.923,.132)],.016,'333433',METAL)
    p.rod((.007,.859,.064),(.007,.889,.064),.308,'dfd9bf',PAINT,32)
    for i in range(42):
        a=u(0,tau)
        r=u(.021,.284)
        x=.007+r*sin(a);z=.064+r*cos(a)
        p.rod((x,.883,z),(x,u(.889,.901),z),u(.003,.019),'eee9cd',PAINT,6,.005)
    # The old bamboo brush is bound with two turns of iron wire. The end is worn diagonally.
    for i in range(63):
        x=u(-.044,.04);z=u(-.04,.041)
        p.rod((-.071+x,.902+x*.295+u(-.033,.004),.04+z),(-.31+x*.731,1.313+u(-.012,.018),-.123+z*.761),
              .0063,pick(['ceb271','c19960','a47948','b8884e']),WOOD,5,.005)
    for t in [.659,.698]:
        p.rod((-.071-t*.239,.881+t*.432,.04-t*.163),(-.076-t*.239,.891+t*.432,.037-t*.163),.054,'777472',METAL,14)
    tea(p,.407,.752,.465)
    p.rod((.407,.777,.465),(.407,.804,.465),.061,"dfd6ba",PAINT,14)
    for j in [-1,1]:
        p.box(.483,.767,j*.115-.354,.034,.036,.285,'a8855e',WOOD,-.051)
    p.start()
    # Empty tins on the windowsill and a basin of sprouting garlic.
    for j in range(3):pickled(p,-.955+j*.131,.736,-2.197,['ac6737','7f392b','c99454'][j])
    tea(p,.186,.729,-2.203,1.414)
    for i in range(19):
        x=u(.105,.264);z=u(-2.253,-2.14)
        p.pipe([(x,.785,z),(x,.833,z),(x+u(-.062,.057),u(.909,1.144),z+.056)],[.013,.012,.001],pick(['87a557','649449','7e9142']),PAINT,5)
    for j in range(4):
        x=-1.547+j*.194
        p.rod((x,.007,-2.184),(x,.238,-2.184),.083,'242424',WALL,10)
        for i in range(6):
            a=tau*i/6
            dx=x+sin(a)*.045;z=-2.184+.045*cos(a)
            p.rod((dx,.238,z),(dx,.24,z),.012,'131518',WALL,6)
    p.finish()
def table():
    p=Part('PasteTable')
    p.start((-.506,0,.047))
    for s in [-1,1]:
        for j in [-1,1]:
            p.box(.699*j,.384,.397*s,.074,.762,.073,ELM,WOOD,(j*.014,0,.043*j))
        p.box(.686*s,.162,0,.042,.063,.854,ELM,WOOD)
        p.box(.686*s,.661,0,.056,.107,.845,CEDAR,WOOD)
        p.box(0,.673,.386*s,1.376,.112,.059,ELM,WOOD)
        p.slab(0,.651,s*.45,.874,.136,.066,'916244',WOOD,.006,.005)
        p.rod((0,.66,.478*s),(0,.66,.51*s),.016,'934a2b',METAL)
        p.pipe([(-.059,.651,.507*s),(-.034,.612,.513*s),(.034,.612,.513*s),(.059,.651,.507*s)],.0049,'b68942',METAL)
    p.box(0,.173,0,1.376,.048,.042,'795138',WOOD)
    p.slab(0,.747,0,1.599,.074,1.026,'9c6947',WOOD,.04,.013)
    p.box(0,.787,0,1.557,.007,.985,'87573a',WOOD)
    for j in range(15):
        x=u(-.71,-.285);z=u(-.42,.386)
        p.box(x,.792,z,.003,.001,u(.016,.18),'a57753',WOOD,u(-.5,.5))
    # Red paper, cotton string, a brush dipped in paste, scissors, and a sticky lid.
    for j in range(4):
        p.box(.517,.796+j*.003,-.17,.234,.003,.52,pick(['982b29','ac2728','c43b29']),PAPER,-.17+.04*j)
    for j in range(9):
        p.box(.604+u(-.126,.078),.812,u(-.347,.041),.175,.002,.026,pick([RED,'cc513b']),PAPER,u(-1.7,1.394))
    for j in range(29):
        x=u(-.34,.335);z=u(-.245,.172)
        p.box(x,.794,z,u(.017,.051),.002,u(.006,.015),'e2cead',PAPER,u(-.7,.7))
    for s in [-1,1]:
        p.start((-.952,.794,.216),.57)
        p.box(s*.015,.005,.016,.021,.009,.195,'85837c',METAL,-.205*s)
        p.rod((s*.036,.007,.071),(s*.012,.007,-.003),.01,'232b2d',METAL)
        ring(p,s*.045,.01,.094,.035,'2a2928',.009,PAINT,15)
        p.rod((0,.008,.0),(0,.016,0),.012,'d7bc85',METAL)
    p.start((-.506,0,.047))
    tea(p,-.581,.794,-.291,1.28)
    p.rod((-.581,.842,-.291),(-.581,.855,-.291),.098,'e2d8bd',PAINT,19)
    p.box(-.516,.868,-.224,.056,.023,.12,'b79159',FABRIC,(-.239,.341,.088))
    p.rod((-.488,.902,-.17),(-.369,.967,-.031),.022,'332924',WOOD,6,.016)
    ring(p,-.631,.801,-.041,.066,'975f39',.004)
    for i in range(7):
        x=u(.495,.71);z=u(.172,.36)
        p.rod((x,.797,z),(x,.802,z),.019,'caa55e' if i==2 else '877c66',METAL,10)
    p.finish()
    p=Part("FoldBlank")
    for j in range(4):
        p.box(-.513,.799+j*.0014,.124,.542,.001,.54,'c33427' if j==3 else "aa2825",PAPER,.072-.034*j)
    p.finish()
def phone():
    # The same phone is outside on two bricks in the summer.
    p=Part('EveBell')
    p.start((.742,0,-1.926))
    for s in [-1,1]:
        for t in [-1,1]:p.box(.256*s,.397,.188*t,.056,.793,.046,ELM,WOOD,(.047*t,0,-.041*s))
        p.box(0,.225,.187*s,.506,.041,.037,'634130',WOOD)
    p.slab(0,.773,0,.681,.058,.551,'8c664c',WOOD,.041,.012)
    p.slab(0,.624,.021,.554,.196,.425,BIRCH,WOOD,.022,.01)
    p.slab(0,.624,.242,.497,.141,.037,'92664b',WOOD,.024,.012)
    p.rod((0,.611,.257),(0,.611,.289),.017,'a38952',METAL)
    p.box(.192,.809,-.031,.158,.009,.212,'d9caab',PAPER,-.11)
    p.start((.698,.806,-1.899))
    p.slab(0,.031,0,.239,.052,.192,"8a271e",PAINT,.016,.006)
    p.slab(0,.057,.002,.236,.034,.186,"b03428",PAINT,.012,.005,(.104,0,0))
    for a in range(4):
        for b in range(3):
            x=(b-1)*.029;z=-.016+a*.025
            p.box(x,.081-a*.00255,z,.023,.012,.019,"dbd3be" if a!=3 else 'bb9162',PAINT,(.111,0,0))
    p.box(0,.088,-.045,.077,.007,.026,"e7dcc0",PAPER,(.104,0,0))
    p.box(0,.093,-.044,.05,.003,.008,'514b35',PAINT,(.104,0,0))
    for s in [-1,1]:
        p.slab(.089*s,.093,-.071,.054,.041,.047,'a72922',PAINT,.009,.004)
        p.rod((.09*s,.109,-.067),(.09*s,.127,-.067),.014,'492c24',PAINT)
    p.pipe([(.089,.027,-.075),(.167,.01,-.128),(.201,.023,-.315),(.128,.04,-.389),(.026,.482,-.426)],.006,'575241',PAINT)
    p.pipe([(-.111,.024,-.058),(-.168,.017,-.072),(-.192,.02,.013)],.005,'802b23',PAINT)
    p.pipe([(-.19+.013*sin(j*.856),.022+.007*cos(j*.856),.011+j*.00115) for j in range(131)],.003,'b03b2b',PAINT,5)
    p.finish()
    p=Part("ShortCord")
    p.pipe([(-.19,.027,.159),(-.217,.051,.126),(-.212,.041,-.098),(-.135,.128,-.115)],.005,'982b22',PAINT)
    p.finish((.698,.806,-1.899))
    p=Part("LongCord")
    p.pipe([(-.19,.027,.159),(-.203,.044,.184),(-.26,.17,.372),(-.417,.36,.641),(-.626,.583,1.047),(-.732,.78,1.216)],.005,'a12c24',PAINT)
    p.finish((.698,.806,-1.899))
    p=Part("EveReceiver")
    p.pipe([(-.125,0,0),(-.098,.039,-.004),(-.068,.047,-.002),(.068,.047,-.002),(.096,.039,-.004),(.123,0,.004)],.019,'b83629',PAINT,12)
    for s in [-1,1]:
        glaze(p,.121*s,0.,0.,[(-.013,.035),(.018,.036),(.031,.022)],'a63129',PAINT,12)
        ring(p,.121*s,-.014,0.,.028,'751e19',.00141,PAINT,19)
        for j in range(9):
            a=j*tau/9
            p.rod((.121*s+.017*cos(a),-.0148,.017*sin(a)),(.121*s+.017*cos(a),-.0129,.017*sin(a)),.00237,'57221e',PAINT,6)
    p.finish((.698,.921,-1.972))


def new_year_tin():
    # A repurposed round tin, six dividers, ridged lid rim. The caller
    # taps the lip with a bamboo chopstick. Geometry pivots at the tip.
    p=Part("SugarTin")
    x=.946; y=.805; z=-1.818
    carmine='a33629'
    brass='daaf61'
    glaze(p,0,0,0,[(0,.108),(.003,.118),(.049,.122),(.05,.116),(.008,.11)],carmine,PAINT,48)
    for h,r,t in [(.003,.115,.002),(.045,.12,.002),(.049,.12,.003),(.016,.119,.0017)]:
        ring(p,0,h,0,r,brass,t,METAL,48)
    for j in range(22):
        a=tau*j/22
        p.start((.119*sin(a),.031,.119*cos(a)),a)
        p.slab(0,0,0,.012,.011,.002,brass,PAINT,.004,.001,(0.,0.,.71))
    local=Random(21891)
    for j in range(6):
        a=tau*j/6
        p.start((0,0,0),a)
        p.box(0,.031,.069,.003,.035,.096,'c87240',PAINT)
        p.box(0,.05,.069,.003,.003,.092,brass,METAL)
        for k in range(8 if j%2 else 10):
            b=a+local.uniform(.2,.846)
            r=local.uniform(.039,.091)
            p.start((r*sin(b),.022+.008*(k%3),r*cos(b)),(local.uniform(-.29,.29),b+local.uniform(.88,2.4),local.uniform(-.18,.18)))
            c=local.choice([['c99d65','b9825a'],['ae4534','cf3929'],['404038','352e2a'],
                            ['bda479','e1c794'],['bc8a42','d6a552'],['689187','488d80']][j])
            if j%2:
                p.slab(0,0,0,.029,.018,.015,c,PAPER,.004,.002)
                p.box(0,.008,0,.011,.002,.016,'e9c784',PAPER)
                for s in [-1,1]:
                    p.box(s*.016,.0,0,.003,.016,.017,'e5ca88',PAPER)
                    p.box(s*.009,.009,0,.002,.002,.016,'f0dec9',PAPER)
            else:
                p.rod((0,0,-.012),(.0,.002,.009),.006,c,PAINT,7,.003)
                p.rod((0,.005,-.01),(0,.006,.009),.001,'e2c28a',PAINT,4)
    p.start()
    glaze(p,0,.017,0,[(0,.024),(.037,.025),(.039,.022)],carmine,PAINT,20)
    ring(p,0,.057,0,.021,brass,.002,METAL)
    ring(p,0,.058,0,.008,'d89439',.004,METAL,10)
    p.finish((x,y,z))
    p=Part("SugarStick")
    p.rod((0,0,0),(0,0,.239),.00242,'d7ba82',WOOD,10,.0048)
    for b,h,c in [(.155,.062,'943224'),(.176,.004,brass),(.201,.003,brass),(.214,.005,brass)]:
        p.rod((0,0,b),(0,0,b+h),.00496,c,PAINT,10)
    p.finish((x,.858,z))
    # The telephone is set on its back so the earpiece faces the ceiling.
    p=Part("SugarCord")
    p.pipe([(.508,.833,-1.74),(.477,.815,-1.728),(.474,.812,-1.686),(.536,.821,-1.683),(.54,.853,-1.706)],.0038,'a3322b',PAINT,7)
    p.finish()

def quilt(p,x,y,z,sx,sz,h,c,edge):
    # A soft edge with tucked corners and slight lumps in the batting.
    pts=[];fs=[]
    n,m=13,15
    for j in range(m):
        u1=2*j/(m-1)-1
        for i in range(n):
            t=2*i/(n-1)-1
            over=abs(t)**8+abs(u1)**8
            vx=t*(1-.043*abs(u1)**8)
            vz=u1*(1-.047*abs(t)**8)
            cy=1.-.333*over+.046*sin(vx*9.-vz*3.)+.03*cos(vx*14.-vz*5.)
            pts.append((x+vx*sx*.5,y+h*cy,z+vz*sz*.5))
            if i and j:
                m0=j*n+i
                fs.append((m0-n-1,m0-1,m0,m0-n))
    p.add(pts,fs,c,FABRIC,True)
    rim=list(range(n))+[i*n+n-1 for i in range(1,m)]+list(range(n*m-2,n*m-n-1,-1))+[j*n for j in range(m-2,0,-1)]
    p.pipe([pts[i] for i in rim],.009,edge,FABRIC,5,True)
    for j,i in enumerate(rim):
        a=pts[i];b=pts[rim[j-1]]
        p.add([a,b,(b[0],y,b[2]),(a[0],y,a[2])],[(0,1,2,3)],edge,FABRIC,True)
    for j in [1,4,9,13]:
        p.pipe([(pts[j*n+i][0],pts[j*n+i][1]+.006,pts[j*n+i][2]) for i in range(n)],.006,edge,FABRIC,5)

def sweets(p,x,y,z):
    glaze(p,x,y,z,[(0,.079),(.05,.154),(.069,.163),(.078,.153),(.026,.077)],'80603c',WOOD,18)
    for j in range(35):
        a=tau*j*.618
        t=(j/35)**.5
        vx=x+.121*t*cos(a)
        vz=z+.121*t*sin(a)
        p.slab(vx,y+.108-.049*t*t+u(-.007,.007),vz,.057,u(.026,.037),.032,pick(['be5333','c05228','af3022','bca36d','d29a4a','b1aa8f','ac6632']),PAPER,.008,.005,(u(-.41,.51),u(-3.1,3.),u(-.32,.38)))
    for j in range(4):
        t=j*.029
        p.box(x+.036+t,y+.011,z+.181,.08,.017,.026,'d8ad49' if j==2 else 'be8e47',PAPER,.364+j*.43)
def bed():
    p=Part('Kang')
    p.start((-2.263,0,1.155))
    p.box(0,.308,0,1.661,.634,2.304,'7b6151',WALL)
    for i in range(4):
        for j in range(9):
            p.box(.832,.092+.145*i,-1.058+j*.257,.023,.132,.249,pick(clay),WALL)
    p.box(.0,.621,.0,1.735,.111,2.391,ELM,WOOD)
    p.box(.0,.678,.0,1.671,.032,2.302,'b79262',FABRIC)
    for j in range(97):
        p.box(.0,.701,-1.099+.0227*j,1.618,.011,.018,pick(['baa57e','ac8e63','ad895a','a0815c']),FABRIC)
    p.slab(.0,.702,.0,1.644,.02,2.224,'bea880',FABRIC,.02,.002)
    for j in range(9):
        p.box(.0,.714,-1.04+.26*j,1.619,.003,.011,'895635',FABRIC)
    quilt(p,-.116,.72,.291,1.31,1.137,.168,'7b4234','bd8b5f')
    quilt(p,-.039,.868,.216,1.27,1.119,.136,'a95c49','d3a06b')
    quilt(p,-.327,.972,.522,.609,.536,.128,'d8c8a4','b99879')
    quilt(p,-.42,.722,-.678,.597,.446,.181,'626f72','9da49e')
    # An end of a paper packet is still visible under the pillow.
    p.box(-.111,.739,-.577,.164,.04,.102,RED,PAPER,-.207)
    p.box(-.061,.76,-.594,.012,.008,.105,'c7a863',PAPER,-.207)
    p.slab(.183,.732,-.596,.267,.027,.191,'747662',PAPER,.004,.002,.224)
    p.slab(.181,.747,-.598,.253,.009,.178,'dac7a2',PAPER,.004,.001,.238)
    p.slab(.192,.751,-.596,.259,.005,.179,'8e5241',PAPER,.004,.001,.251)
    sweets(p,.489,.711,-.193)
    p.start()
    # A pair of well repaired house shoes and an old umbrella.
    for s in [-1,1]:
        p.start((-1.231,0.,1.346+.117*s),-1.46+s*.048)
        p.slab(.0,.016,0,.125,.034,.227,'4a3425',FABRIC,.052,.004)
        p.slab(.0,.037,.011,.106,.014,.218,'be9867',FABRIC,.037,.007)
        p.slab(.0,.049,.043,.124,.087,.142,'6a4041',FABRIC,.047,.034)
        p.slab(.0,.067,-.009,.116,.052,.03,'d0af82',FABRIC,.014,.009)
    p.start()
    p.rod((-3.057,.0,-.086),(-2.99,1.181,-.248),.019,INK,METAL)
    p.rod((-3.049,.055,-.089),(-2.999,.819,-.2),.028,'293e4a',FABRIC,12,.08)
    p.finish()

def pasteboard(p,x,y,z,w,h):
    p.box(x,y,z,w+.037,h+.041,.043,'60402b',WOOD)
    p.box(x,y,z-.025,w,h,.021,'decda8',PAPER)

def tv(calendar=True):
    p=Part('WinterCabinet')
    p.start((.137,0.,2.035))
    p.slab(0,.53,0,1.981,.108,.576,'694432',WOOD,.012,.006)
    p.box(0,.287,.0,1.89,.482,.506,'51362a',WOOD)
    for i in [-1,0,1]:
        p.box(i*.615,.301,-.256,.594,.429,.038,'754937',WOOD)
        p.box(i*.615,.308,-.276,.523,.357,.029,'603824',WOOD)
        p.box(i*.615,.413,-.303,.127,.031,.04,'937853',METAL)
    p.slab(-.093,.842,-.047,.76,.519,.458,'413937',PAINT,.046,.019)
    p.slab(-.093,.834,-.288,.739,.491,.071,'27272a',PAINT,.039,.011)
    p.slab(-.199,.841,-.349,.474,.064,.372,'363c3d',PAINT,.051,.026,(pi/2,0,0))
    p.slab(-.199,.841,-.379,.46,.017,.345,'4e5551',PAINT,.027,.007,(pi/2,0,0))
    for j in range(21):p.box(.145,1.048-j*.014,-.336,.141,.006,.013,'161b1d',METAL)
    for i in range(6):
        x=.052+i*.036
        p.box(x,.681,-.336,.026,.036,.035,'8b7c6c' if i<5 else '7b3328',METAL)
    p.rod((.144,.814,-.354),(.144,.814,-.382),.042,'867b6e',METAL,14)
    p.box(.144,.816,-.381,.012,.046,.008,INK,METAL,(0,0,.416))
    # Antenna, v-shaped, with steel eyelets. The snow has just covered two channels.
    p.slab(-.112,1.117,.057,.254,.058,.192,INK,PAINT,.059,.022)
    for s in [-1,1]:
        p.rod((-.12+.049*s,1.131,.054),(.514*s-.09,1.68-.162*s,.089),.007,'867f73',METAL,8,.004)
        p.rod((.513*s-.09,1.68-.162*s,.089),(.528*s-.09,1.709-.162*s,.09),.009,'201d24',METAL)
    for i in range(7):
        p.slab(.573,.598+i*.025,.0,.351,.023,.216,pick(['bfac89','8e8c71','604338','b8bfb2','957454']),PAPER,.013,.003,u(-.076,.118))
    for i in range(4):
        p.slab(.613,.756+i*.023,-.05,.118,.022,.078,pick(['605148','745439',INK,COAL]),PAINT,.006,.002,u(-.086,.2))
    thermos(p,-.774,.584,-.046,'853832')
    p.start()
    # Red tear-off calendar, a faint school portrait and an old wall clock.
    if calendar:
        p.slab(.911,1.721,2.316,.454,.078,.664,'962f24',WOOD,.033,.007,(pi/2,0,0))
        p.box(.914,1.652,2.255,.389,.488,.083,'b99063',PAPER)
        for i in range(5):p.box(.912+u(-.007,.01),1.656+u(-.009,.012),2.208-.003*i,.392,.451,.004,'d8c8a6',PAPER)
        p.rod((.912,1.905,2.256),(.912,1.895,2.209),.019,'978157',METAL,12)
    p.rod((-1.497,1.9,2.339),(-1.497,1.9,2.24),.248,ELM,WOOD,36)
    p.rod((-1.497,1.9,2.246),(-1.497,1.9,2.228),.222,'c4b895',PAPER,40)
    for j in range(12):
        a=j*pi/6
        p.box(-1.497+.201*sin(a),1.9+.201*cos(a),2.221,.01,.035,.01,COAL,METAL,(0,0,-a))
    p.rod((-1.497,1.9,2.219),(-1.389,1.856,2.216),.009,COAL,METAL)
    p.rod((-1.497,1.9,2.218),(-1.608,1.819,2.218),.006,COAL,METAL)
    for j in [0,1,2]:
        x=-2.094-.341*j
        pasteboard(p,x,1.791,2.315,.295,.452)
        p.box(x,1.822,2.277,.258,.34,.012,'8a7965',PAPER)
        p.box(x,1.874,2.261,.102,.105,.023,'483331',PAPER)
        p.slab(x,1.801,2.257,.111,.018,.106,'c89970',PAPER,.043,.007,(pi/2,0,0))
        p.slab(x,1.711,2.254,.194,.026,.095,'455159',PAPER,.038,.006,(pi/2,0,0))
    p.finish()



def dinner():
    p=Part('DinnerTray')
    p.start((2.529,0,.217))
    for i in [-1,1]:
        for j in [-1,1]:
            p.box(.354*i,.338,.348*j,.073,.673,.077,ELM,WOOD)
        p.box(.352*i,.226,.0,.064,.045,.773,BIRCH,WOOD)
    p.slab(.0,.658,.0,.881,.128,.881,'7c513d',WOOD,.009,.006)
    p.box(.0,.727,.0,.874,.015,.864,'a69167',FABRIC)
    for j in range(13):
        for i in [-1,1]:
            p.box(.0,.739,i*.341+(j-6)*.008,.874,.002,.003,'984738',FABRIC)
    # Twelve dumplings pinched down the back. One has a split seam.
    glaze(p,.043,.741,-.052,[(0,.121),(.01,.193),(.044,.217),(.049,.213),(.028,.176)],'ccbe98',PAINT,28)
    ring(p,.043,.793,-.052,.209,'373e46',.004)
    for j in range(12):
        a=j*tau/9.
        r=.161 if j<9 else .067
        x=.043+r*sin(a)
        z=-.052+r*cos(a)
        p.slab(x,.797,z,.088,.041,.056,'e1ca95',PAINT,.021,.018,a)
        for i in range(4):
            d=i*.018-.027
            p.slab(x+d*cos(a),.819+.008*cos(d*60),z-d*sin(a),.019,.026,.016,'cdb488',PAINT,.008,.003,a+.216)
    tea(p,-.258,.741,.182)
    tea(p,.067,.741,.292,.94)
    for i in range(4):
        p.rod((-.251,.749,.288+i*.018),(.012,.748,.177+i*.018),.0038,CEDAR,WOOD,8)
    pickled(p,.323,.741,-.306,'3e281d')
    for j in range(4):
        vx=-.311+.066*(j%2);vz=-.266+.069*(j//2)
        glaze(p,vx,.742,vz,[(0,.012),(.025,.04),(.054,.039),(.069,.018)],pick(['b9552f','c56c2d','c9712d','a64a28']),PAINT,11)
        p.rod((vx,.807,vz),(vx,.817,vz),.006,JADE,PAINT)
    p.start((3.079,0,.31),-pi/2)
    # Door to the cupboard, wire drawer pulls and a loose page of last year's calendar.
    p.box(0,1.926,0,.78,.052,.146,ELM,WOOD)
    p.pipe([(-.295,1.72,.047),(-.297,1.911,.035),(.281,1.913,.036),(.303,1.73,.059)],.012,INK,METAL)
    p.box(.0,1.62,.079,.536,.541,.036,'b4a371',FABRIC)
    for j in [-1,1]:
        p.box(.0,1.607+j*.177,.103,.528,.021,.023,'8f4334',FABRIC)
    for j in range(16):
        p.box(-.231+.03*j,1.34,.091,.011,.043,.008,'cca576',FABRIC)
    p.finish()

def apricot(p,x,z,h):
    # Tree in the small courtyard beyond the sill. Knobs catch a strip of snow.
    for i in range(3):
        p.rod((x+i*.048,i*.6,z),(x+.048+i*.048,(i+1)*.6,z+.016),.153-i*.019,'564539',WOOD,9,.138-i*.019)
    for i in range(7):
        a=i*.925
        vx=x+1.433*sin(a)
        vz=z+1.08*cos(a)
        base=V((x+.103,1.314+i*.08,z))
        tip=V((vx,h+u(-.615,.383),vz))
        elbow=(base+tip)*.5+V((u(-.341,.178),-.34,u(-.196,.139)))
        p.pipe([base,elbow,tip],.043,'564335',WOOD,7)
        p.rod(elbow+V((0,.044,.0)),tip+V((0,.055,.0)),.017,'bfc7c0',ROAD)
        for j in range(6):
            start=tip.lerp(elbow,j/6.)
            end=start+V((u(-.789,.797),u(.239,.882),u(-.792,.622)))
            p.rod(start,end,.031,'5a4d40',WOOD,6,.016)
            for k in range(5):
                u1=end.lerp(start,u(.0,.8))
                v=u1+V((u(-.463,.451),u(.113,.628),u(-.423,.417)))
                p.rod(u1,v,.012,'483d36',WOOD,5,.003)

def winter():
    p=Part('FrostYard')
    p.box(0,-.17,-8.,38.,.24,22.,'b0b7b1',ROAD)
    for j in range(6):
        x=-7.14+2.77*j
        p.box(x,1.112,-9.617,2.786,2.233,.421,pick(['8b6550','785548','8b6a5b']),WALL)
        for k in range(10):
            for i in range(4):
                p.box(x+(i-1.5)*.617+u(-.126,.126),.106+.217*k,-9.388,.596,.208,.031,pick(clay),WALL)
        p.box(x,2.215,-9.655,2.792,.059,.569,ELM,WOOD)
        p.box(x,2.297,-9.641,2.768,.096,.698,'d6d5bf',ROAD)
        p.box(x-1.32,1.193,-9.532,.431,2.56,.562,'796553',WALL)
        p.box(x-1.331,2.461,-9.556,.478,.083,.592,'c7d2ca',ROAD)
    for j in range(7):
        x=-11.647+3.424*j
        p.box(x,1.54,-13.313,3.313,3.107,4.041,'796d5d',WALL)
        for s in [-1,1]:
            p.box(x,3.126,-13.31+s*1.178,3.414,.268,2.66,'464a49',ROAD,(s*.324,.0,.0))
            p.box(x,3.267,-13.31+s*1.178,3.414,.085,2.658,'b6bfb7',ROAD,(s*.324,.0,.0))
        if j%2:
            p.box(x+.686,3.764,-13.411,.499,1.35,.488,'6a5342',WALL)
            p.box(x+.686,4.448,-13.411,.587,.072,.589,'343230',METAL)
    for z,r in [(-6.181,.131),(-14.317,.147)]:
        p.rod((-5.,0,z),(-5.191,5.885,z),r,'81756a',ROAD,11,r*.67)
        p.box(-5.173,5.467,z,1.324,.073,.074,'534537',METAL)
        for j in range(3):
            p.pipe([(-5.314,5.491-j*.211,z),(-2.41,5.11-j*.201,z-.199),(.02,4.853-j*.203,z-.38),(4.652,4.68-j*.197,z-.376),(8.391,5.428-j*.195,z)],.012,COAL,METAL)
    for j in range(11):
        x=-.445+.032*j
        z=-2.883-.608*j
        p.slab(x,-.03,z,.789,.032,.572,'908675',ROAD,.051,.005,u(-.067,.076))
    for x,z,h in [(-2.17,-4.53,2.784),(4.36,-7.85,2.693),(-4.006,-14.27,4.91),(1.,-14.,4.22)]:
        apricot(p,x,z,h)
    # A long shovel, shovel tracks and firecracker scraps from next door.
    for t in range(5):
        x=2.237+.503*sin(.863*t)
        z=-3.537-.713*t
        p.box(x,-.04,z,1.526,.033,.83,'a49682',ROAD,u(-.107,.121))
        for k in [0,1]:
            p.slab(x+.238*(1-2*k),-.019,z+.227*(1-2*k),.146,.013,.298,'776956',ROAD,.068,.002,u(-.3,.27))
    for i in range(156):
        x=1.583+u(-1.583,1.414)
        z=-6.429+u(-2.,1.975)
        p.box(x,-.005,z,u(.012,.048),.009,.02,pick(['8e3022','a6422e','a54d2d','674735']),PAPER,u(.0,6.28))
    for joint in [0,1]:
        p.rod((4.547+joint*.16,.0,-9.081),(4.511-joint*.067,1.597,-9.363),.019,'bf915c',WOOD,10)
        if not joint:p.box(4.554,.19,-9.013,.237,.36,.043,'6d7065',METAL,(-.137,.0,.0))
        else:p.box(4.706,.193,-9.034,.342,.39,.134,'a18052',FABRIC,(-.11,-.72,.0))
    # Unlit stacked lumps in the late afternoon. The yellow strip is in the seam.
    for j in range(12):
        if j in (2,6,9):
            p.finish()
            p=Part({2:'CoalBase',6:'CoalBelly',9:'CoalCrown'}[j])
        r=.473-j*.031
        n=round(2*r*pi/u(.155,.188))
        for i in range(n):
            a=tau*(i+.42*(j%2)+u(-.117,.117))/n
            k=r+u(-.022,.022)
            x=1.136+sin(a)*k;z=-5.269+k*cos(a)
            first=len(p.v)
            p.slab(x,.054+j*.123+u(-.009,.008),z,u(.141,.193),u(.128,.165),u(.136,.191),
                   pick(['3c322c','47433e','45403e','322f31','393737','4b4745']),ROAD,u(.024,.053),u(.011,.028),(u(-.236,.211),a+u(-.13,.14),u(-.24,.242)),2)
            # Different fractured faces, even at short viewing distances.
            for l in range(first,len(p.v)):
                vx,vy,vz=p.v[l]
                p.v[l]=(vx+u(-.011,.011),vy+u(-.017,.017),vz+u(-.012,.012))
    p.add([(.968,1.415,-5.169),(1.271,1.412,-5.158),(1.099,1.422,-5.447),
           (1.018,1.563,-5.233),(1.203,1.539,-5.179),(1.093,1.545,-5.361),(1.077,1.672,-5.21)],
          [(0,1,2),(0,3,4,1),(1,4,5),(1,5,2),(2,5,3),(2,3,0),(3,6,4),(4,6,5),(5,6,3)],'493f36',ROAD)
    p.box(1.121,1.052,-4.886,.147,.221,.008,'ba8d4e',PAPER,(.306,.061,-.134))
    p.box(1.137,1.151,-4.847,.139,.076,.006,'d39c54',PAPER,(-.278,.061,-.121))
    p.box(1.109,1.111,-4.845,.082,.076,.005,'b5aa90',PAPER,(.212,.056,.082))
    for j in range(4):
        p.box(1.103,1.085+j*.013,-4.839+j*.002,.064,.003,.002,'6c6860',PAPER,(.212,.056,.088))
    p.finish()
    # Thin suspended dust and tiny snowflakes are added by Godot.
    p=Part("Lanterns")
    for x,z,y in [(1.306,-3.024,2.173),(-1.816,-3.061,2.267),(-2.743,-8.914,2.053),(2.624,-8.914,2.053)]:
        p.rod((x,y,z),(x,y+.788,z),.009,ELM,WOOD,6)
        glaze(p,x,y,z,[(-.222,.067),(-.174,.158),(-.078,.206),(.079,.206),(.167,.147),(.21,.067)],'ba4232',PAPER,24)
        for s in [-1,1]:
            ring(p,x,y+.198*s,z,.086,'99723c')
        for i in range(23):
            p.rod((x,y-.19,z),(x+u(-.047,.047),y-.411,z+u(-.035,.035)),.007,'a43826',FABRIC,5)
    p.finish()

def main():
    clear()
    room()
    table()
    phone()
    new_year_tin()
    stove()
    bed()
    tv()
    dinner()
    winter()
    output('Eve06',(.442,1.583,1.684),(-.311,1.327,-1.137))

if __name__=='__main__':main()
