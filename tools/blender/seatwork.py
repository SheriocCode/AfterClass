"""Small studies on 2000 classroom desks. Units are metres. Each arrangement
shares a single material and is instanced in a few different places in Godot."""
from pathlib import Path
import sys
from random import Random
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
rng=Random(91022)
blue='445575'
graphite='3b4243'
alum='b5b5a9'
carmine='ad4838'

def volume(p,x,y,z,a,ink,w=.182,d=.242,h=.019,forms=False,split=False):
    p.start((x,y,z),a)
    paper=rng.choice(['d7c9a5','dad2bd','bebab3','e5d6ba'])
    p.box(.001,h*.48,0,w-.002,h*.9,d-.004,paper,PAPER)
    p.box(0,h-.001,0,w,.002,d,ink,PAPER)
    p.box(-w*.5,.5*h,0,.003,h,d,ink,PAPER)
    if split:p.box(.004,h*.55,.0006,w-.005,.001,d+.0003,'b8ae94',PAPER)
    if forms:
        p.box(-w*.33,h+.0002,0,.004,.0004,d-.004,'576d67',PAPER)
        p.box(.016,h+.0004,-d*.22,w*.46,.00055,.029,'d9cca6',PAPER)
        for j in range(2):
            p.box(.017-.006*j,h+.0009,-d*.234+.009*j,w*.34-.009*j,.00024,.0035,blue,PAPER)
        p.box(.02,h+.0003,d*.233,w*.41,.0006,.0024,graphite,PAPER)
    return h+y

def pile(p,x,z,n,colors,offset=.013,w=.183,d=.237):
    y=0.
    for j in range(n):
        y=volume(p,x+rng.uniform(-offset,offset),y,z+rng.uniform(-offset,offset),
                 rng.uniform(-.105,.096),colors[j%len(colors)],w*(.97+.015*(j%3)),d-.004*j,
                 rng.uniform(.012,.023),j==n-1,(j+n)%4==2)
    return y

def pen(p,x,y,z,a,col,short=False):
    p.start((x,y,z),a)
    start=-.051 if short else -.076
    p.rod((start,.005,0),(.034,.005,0),.0046,col,PAINT,6)
    p.rod((start,.005,0),(start-.016,.005,0),.0046,'bf9667' if short else '9f9a89',METAL,6,.0012)
    p.rod((.034,.005,0),(.058,.005,0),.0054,graphite if short else col,METAL,6)
    if not short:
        p.box(.031,.011,.001,.045,.0018,.002,alum,METAL)
        p.box(.05,.009,.001,.005,.006,.002,alum,METAL)

def case(p,x,y,z,angle,col,scale=.98):
    p.start((x,y,z),angle)
    p.slab(0,.018,0,.214*scale,.036,.078,col,FABRIC,.026,.008,steps=1)
    p.box(0,.036,0,.181*scale,.002,.006,graphite,METAL)
    p.box(.01,.0376,0,.16*scale,.001,.0027,'b0a17f',METAL)
    p.box(.056,.04,0,.014,.006,.009,'8e8870',METAL)
    p.box(.073,.039,.003,.027,.002,.006,'c0aa86',METAL,.22)
    p.box(-.028,.0363,.019,.052,.0008,.014,'d5c887',FABRIC)
    p.box(-.036,.037,.019,.026,.0007,.003,'784d31',FABRIC)

def flask(p,x,z,col,grip,lid,short=False):
    p.start((x,0,z))
    h=.153 if short else .217
    for y0,y1,r0,r1,c in [(0,.006,.036,.04,graphite),(.006,.019,.04,.04,grip),
                         (.019,h-.057,.04,.04,col),(h-.057,h-.05,.04,.037,col),
                         (h-.05,h-.038,.037,.036,alum),(h-.038,h-.033,.04,.04,grip),
                         (h-.033,h-.004,.04,.039,lid),(h-.004,h,.039,.035,lid)]:
        p.rod((0,y0,0),(0,y1,0),r0,c,PAINT if y0!=h-.05 else METAL,9,r1)
    p.box(.025,h-.022,.028,.021,.019,.01,grip,PAINT,.86)
    if not short:
        p.pipe([(-.033,h-.006,.005),(-.019,h+.028,.005),(.021,h+.026,.005),(.033,h-.005,.005)],.004,lid,PAINT,5)
        p.box(.011,.087,.036,.027,.05,.006,'ddd1ab',PAPER,.31)
        p.box(.012,.091,.040,.019,.009,.003,'b05c3a',PAPER,.31)

def page(p,x,z,a,form=True,c='ded4bc',y=0):
    p.start((x,y,z),a)
    p.box(0,.0013,0,.191,.002,.261,c,PAPER)
    # Ruling and ticks share the sheet's local axes, even if it was turned.
    def dash(x,z,w,d,ink):
        p.add([(x+i*w,.00255,z+j*d) for i,j in [(-.5,-.5),(-.5,.5),(.5,.5),(.5,-.5)]],[(0,1,2,3)],ink,PAPER)
    dash(0,-.094,.164,.002,'ad6057')
    if abs(a)>.001:dash(-.012,-.11,.052,.006,'716050')
    if form:
        dash(-.064,.009,.001,.202,'c08c76')
        for j in range(10):
            t=-.073+j*.019
            dash(0,t,.167,.001,'9eada3')
            if j in [4,7,8,9]:continue
            dash(-.023,t-.005,.063+rng.uniform(-.013,.021),.004,'798389')
            dash(.035,t-.005,.027,.003,'62656a')
        dash(.069,-.114,.019,.011,'b55b43')
    else:
        for j in range(4):
            dash(-.036,.051*j-.064,.08,.004,'72786c')
            dash(.029,.051*j-.064,.046,.003,'6a7065')
            dash(-.023,.051*j-.053,.098,.002,'72827e')
    return y+.003

def cassette(p,x,z,a):
    # Two reels under a cream language-lab label. A loose end pokes past the case.
    p.start((x,.002,z),a)
    p.slab(0,.005,.0,.103,.011,.065,'41474c',PAINT,.003,.001)
    p.box(0,.011,.0,.094,.001,.046,'d2cba6',PAPER)
    p.box(0,.0116,-.016,.09,.001,.007,'ac4336',PAPER)
    p.slab(0,.012,.0,.071,.0015,.018,'454340',PAINT,.005,.0004)
    for i in [-1,1]:
        p.rod((i*.021,.012,-.001),(i*.021,.014,-.001),.0076,'c7c3a9',PAINT,9)
        p.rod((i*.021,.014,-.001),(i*.021,.0145,-.001),.0046,'343638',PAINT,6)
        p.rod((i*.045,.01,.027),(i*.045,.012,.027),.0019,'918875',METAL,7)
    p.box(0,.012,.017,.061,.002,.002,'576463',PAPER)
    p.box(0,.011,.028,.071,.003,.009,'212829')
    p.pipe([(-.026,.007,.033),(-.036,.006,.046),(-.042,.001,.063),(-.064,.001,.067),(-.076,.001,.058),(-.065,.001,.047),(-.032,.001,.052),(.024,.006,.033)],.0015,'5b2d1f',FABRIC,4)
    p.start((x-.015,.001,z-.096),a-.112)
    p.slab(0,.008,0,.111,.016,.069,'969c91',PAINT,.003,.001)
    p.box(0,.015,0,.102,.004,.063,'cfc7a3',PAPER)
    for n in range(8):p.box(-.034+.01*n,.018,-.009,.006,.001,.009,'4c6671')
    p.box(.003,.018,.016,.093,.001,.007,'84362b')

def triangle(p,x,z,rot):
    p.start((x,.0068,z),rot)
    p.add([(-.086,0,-.053),(-.086,0,.053),(.09,0,.053),(-.07,0,-.027),(-.07,0,.039),(.042,0,.039)],
          [(0,1,4,3),(1,2,5,4),(2,0,3,5)],'a2a89b',PAINT)
    for i in range(19):
        p.box(-.078+i*.008,.0008,.049,.001,.001,.007 if i%5==0 else .004,'4d6568',PAINT)

# Each desk has its own balance of vertical clutter and empty space.
def language():
    p=Part('LanguageNotes')
    pile(p,-.179,-.076,4,['4d6d69','a99f75','974d3e','536e70'])
    page(p,.062,.047,.06)
    pen(p,.121,.004,.088,1.42,blue)
    case(p,-.16,0,.131,-.13,'3d5153')
    p.finish((-1.11,.796,0))

def maths():
    p=Part('LooseProof')
    page(p,-.036,-.005,.175,False,c='cfc5af')
    page(p,-.002,.014,-.093,c='d4ceb3',y=.003)
    triangle(p,-.028,.041,-.247)
    pen(p,.146,.001,-.03,1.142,'9f4736',True)
    flask(p,-.22,-.109,'637482','314746','444747')
    p.finish((-.372,.796,0))

def afternoon():
    p=Part('LateReturn')
    pile(p,.129,-.046,1,['b7a472'],.012,.207,.277)
    cassette(p,-.122,.052,-.313)
    pen(p,.137,.001,.152,.104,graphite)
    p.finish((.368,.796,0))

def stacked():
    p=Part('ExamStack')
    h=pile(p,-.141,-.064,7,['344f60','947449','556253','934333','a09456'])
    page(p,.137,.049,-.138,False,c='d8d6c6')
    p.start((-.123,h,-.062),-.068)
    for i in range(3):
        p.box(.072,h*(-.2-.225*i),-.05+.055*i,.09,.002,.036,['c78149','a5af6e','c97360'][i],PAPER)
    p.box(.006,.006,-.051,.058,.011,.022,'d7c4a3',PAPER)
    p.box(.012,.006,-.051,.033,.012,.023,blue,PAPER)
    pen(p,.089,.004,-.02,-1.165,'313c4a')
    p.finish((1.11,.796,0))

def reading():
    p=Part('Vocabulary')
    y=volume(p,-.03,0,.009,-.117,'c39f78',.163,.21,.032,True)
    p.start((-.03,y,.009),-.117)
    for s in [-1,1]:
        p.box(.08*s,-.014,.059,.02,.009,.011,'9a784c',PAPER)
    # A folded pair of near-sighted glasses on the closed book.
    for s in [-1,1]:
        uv=[(s*.033+.027*cos(i*tau/9),.006,.017*sin(i*tau/9)) for i in range(9)]
        p.pipe(uv,.0022,graphite,METAL,4,True)
        p.rod((s*.058,.006,-.006),(-s*.044,.016,.009),.0018,'645031',METAL,4)
    p.box(0,.006,0,.016,.004,.003,graphite,METAL)
    case(p,.171,.0,.033,-1.584,'955e56',.92)
    p.finish((-1.11,.796,.63))

def quiet():
    p=Part('WarmWater')
    flask(p,.19,-.123,'994730','52332a','c3aba0',True)
    pen(p,-.047,.001,-.14,.07,'946040',True)
    p.start((-.211,0,.11),-.32)
    p.slab(0,.006,0,.083,.012,.097,'c2ac6c',PAPER,.003,0,steps=1)
    p.box(0,.0128,0,.084,.001,.099,'e5d798',PAPER)
    for i in range(3):p.box(-.005,.0135,-.028+.011*i,.046-i*.007,.0007,.0028,'5d6f77',PAPER)
    p.finish((-.372,.796,.63))

def english():
    p=Part('OpenReader')
    p.start((.077,0,.01),.108)
    p.box(0,.002,0,.339,.004,.247,'844136',PAPER)
    for s in [-1,1]:
        p.box(.082*s,.009,0,.164,.014,.243,'bfaf93',PAPER)
        q=[(.003,-.005),(.026,.006),(.061,.01),(.136,.003),(.165,0)]
        for i in range(4):
            pts=[(s*q[j][0],q[j][1]+.0177,z) for j,z in [(i,-.121),(i,.121),(i+1,.121),(i+1,-.121)]]
            p.add(pts,[(0,1,2,3) if s>0 else (3,2,1,0)],'dacdaf',PAPER)
            if i!=2:continue
            for j in range(16):
                z=-.086+.011*j
                x0=.061;x1=x0+rng.uniform(.035,.072)
                pts=[(s*x,.03-(x-.05)*.094,z+dz) for x,dz in [(x0,0),(x0,.0027),(x1,.0027),(x1,0)]]
                p.add(pts,[(0,1,2,3)],'7e7c69' if j%7 else 'a3493a',PAPER)
    case(p,-.194,0,-.067,1.27,'697357',.93)
    pen(p,-.142,0,.151,.13,blue)
    p.finish((.368,.796,.63))

def index():
    p=Part('LibraryLoan')
    h=pile(p,.128,-.069,2,['779387','4f6265'],.004)
    p.start((.14,h,-.015),.106)
    p.slab(0,.001,0,.09,.002,.056,'d4b991',PAPER,.004,0,steps=1)
    p.box(-.026,.0022,0,.022,.0005,.033,'754d48',PAPER)
    for i in range(3):p.box(.012,.0023,-.014+.009*i,.043,.0006,.0023,graphite,PAPER)
    page(p,-.128,-.002,-.209,False)
    pen(p,-.163,.004,.01,-1.33,'274544')
    p.finish((1.11,.796,.63))

def desk_pair(name,slot,first):
    p=Part(name)
    # Keep the top margin clear for the name and the centre clear for story props.
    pile(p,-.224,-.077,2,['405568','99774a' if first else '657f6a'],.004,.166,.218)
    page(p,.093,.027,0,first,'d0ccb7' if first else 'ded3ba')
    pen(p,.179,.004,.092,.36 if first else -.31,'617860' if first else '844031',not first)
    p.start((-.209,.002,.103),.07)
    if first:
        p.box(.003,.008,.015,.042,.014,.025,'d5c9ae',PAPER)
        p.box(.008,.008,.015,.027,.0147,.026,'5a8390',PAPER)
    else:
        for j in range(4):p.rod((-.028,.001,.004*j),(.041,.001,.004*j),.001,'7f7261',PAPER,4)
        p.box(.047,.002,.001,.015,.002,.035,'c7a964',PAPER,.17)
    p.finish((slot,.796,1.3))

language()
maths()
afternoon()
stacked()
reading()
quiet()
english()
index()
desk_pair('ZhousNotes',-.372,True)
desk_pair('ZhaosNotes',.368,False)
output("Seatwork06",(.9,2.,2.44),(0,.78,.578))
