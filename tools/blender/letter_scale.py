"""Mechanical dial, tilting envelope tray, four loose perforated stamps,
three small enclosures and the handback countermark. The post clerk operates
the date stamp when the player gives them the letter.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from coach_station import *

def scales():
    p=Part('Balance')
    p.slab(0,.012,.0,.399,.026,.448,iron,METAL,.059,.008)
    p.slab(0,.026,.0,.375,.033,.42,post,PAINT,.052,.009)
    p.slab(.0,.055,-.132,.298,.069,.113,bottle,PAINT,.025,.013)
    p.slab(.0,.037,.076,.287,.046,.226,lagoon,PAINT,.033,.009)
    for d in [-1.,1.]:
        for z in [-.172,.168]:p.rod((d*.149,.031,z),(d*.149,.061,z),.009,chrome)
    p.slab(.0,.078,-.191,.166,.086,.052,bottle,PAINT,.015,.006)
    p.rod((0,.065,-.185),(0,.123,-.19),.043,iron,METAL,18)
    p.start((.0,.157,-.169),(-.981,0,0))
    p.rod((0,0,-.052),(0,0,.001),.113,bottle,PAINT,49)
    hoop(p,(0.,0,.002),.107,.007,brass,METAL,52)
    hoop(p,(0.,0,.004),.098,.0025,darkwood,METAL,52)
    p.rod((0,0,.001),(0,0,.005),.098,cream,PAPER,51)
    for j in range(41):
        a=(-1.+j/20.)*1.98
        q=sin(a);k=cos(a)
        r=.074 if j%5==0 else .084
        c=brick if j>20 else iron
        p.rod((q*r,k*r,.0059),(q*.093,k*.093,.0059),.0015 if j%5==0 else .00066,c,PAINT,6)
    p.rod((0,0,.013),(0,0,.021),.008,brass,METAL,18)
    p.rod((0,0,.021),(0,0,.022),.003,soot,PAINT,9)
    p.start()
    p.rod((0,.04,.078),(0,.095,.078),.046,steel)
    p.finish()
    p=Part('RedHand')
    p.add([(-.004,-.023,0),(-.001,.084,0),(.001,.084,0),(.004,-.023,0)],[(0,1,2,3)],brick)
    p.finish()
    p=Part('TrayPlate')
    p.slab(0,.0,0,.393,.014,.238,chrome,METAL,.021,.004)
    p.slab(0,.008,.0,.374,.004,.224,'737967',PAINT,.017,.001)
    for d in [-1,1]:p.box(.191*d,.011,0,.008,.018,.178,chrome)
    p.finish()
    p=Part('Letter')
    p.slab(.0,.003,.0,.331,.006,.202,'ccb489',PAPER,.007,.001)
    p.slab(.0,.006,.0,.326,.003,.197,'e8d8b3',PAPER,.003,.0004)
    for i in range(6):
        x=-.14+i*.0216
        for d in [-1.,1.]:
            p.box(x+.0085*d,.008,-.074,.001,.0003,.021,brick,PAPER)
            p.box(x,.008,-.074+.011*d,.018,.0003,.001,brick,PAPER)
    for k in range(3):
        p.box(.0,.0079,-.009+k*.043,.292,.00028,.00069,'95785f',PAPER)
    p.finish()
    p=Part("Postmark")
    lathe(p,0.,.0,.0,[(.0,.039),(.018,.039),(.022,.041),(.025,.04),(.043,.025),(.057,.014),(.104,.019),(.126,.031),(.136,.029),(.154,0)],'663d29',WOOD,24)
    p.rod((0,.0,0),(0,.018,0),.04,iron,METAL,28)
    brass_ring(p,(0,.019,0),.041,.002,brass)
    p.finish()

def extras():
    p=Part('ThinPaper')
    p.slab(.0,.003,.0,.237,.006,.117,'adc4bc',PAPER,.006,.001,-.037)
    p.slab(.0,.008,.0,.229,.005,.11,'d2d0b5',PAPER,.005,.001,.023)
    p.box(-.071,.011,.004,.002,.001,.092,brick,PAPER)
    for z in range(6):p.box(0,.0111,-.043+.017*z,.213,.0004,.001,'74918a',PAPER)
    p.pipe([(-.106,.013,-.043),(-.104,.013,.016),(-.083,.013,.034),(-.073,.013,.026)],.002,navy,PAINT,7)
    p.finish()
    p=Part('News')
    for i in range(4):
        p.slab(.0,.003+i*.004,.0,.224,.005,.111,'d5c8ae',PAPER,.004,.0005,u(-.066,.066))
    for i in range(7):
        p.box(-.055,.0185,-.041+i*.012,.093,.0006,.003,'625a46',PAPER)
        p.box(-.04,.0185,-.037+i*.012,.06,.0006,.001,'6c674d',PAPER)
    p.box(.001,.0185,.0,.002,.0005,.094,brick,PAPER)
    p.box(.058,.0185,-.026,.074,.0006,.017,brick,PAPER)
    p.finish()
    p=Part('Schedule')
    p.slab(.0,.009,.0,.221,.018,.112,cream,PAPER,.008,.002)
    p.slab(.0,.019,.0,.226,.004,.117,'56776d',PAPER,.007,.001)
    p.box(-.055,.023,.004,.073,.002,.053,'c1b289',PAPER)
    p.box(-.055,.025,.0,.063,.0008,.017,bottle,PAPER)
    for i in range(4):p.box(-.071+i*.012,.026,.0,.002,.001,.017,cream,PAPER)
    for x in [-.074,-.036]:p.rod((x,.023,.028),(x,.027,.028),.009,soot,PAINT,10)
    p.box(.006,.024,.0,.001,.0008,.088,'abb098',PAPER)
    p.finish()

def stamps():
    for j,name in enumerate(['Sparrow','Blossom','Tower','Bridge']):
        ink=[brick,green,navy,'ac682f'][j]
        p=Part(name)
        p.slab(0.,.003,.0,.094,.006,.099,cream,PAPER,.002,.0009)
        for i in range(10):
            for d in [-1,1]:
                p.rod((d*.046,.003,-.043+i*.0096),(d*.046,.006,-.043+i*.0096),.004,cream,PAPER,8)
                p.rod((-.043+i*.0096,.003,d*.048),(-.043+i*.0096,.006,d*.048),.004,cream,PAPER,8)
        p.box(.0,.006,.0,.082,.001,.087,ink,PAPER)
        p.box(.0,.007,.0,.079,.001,.083,milk,PAPER)
        p.box(.0,.008,-.011,.073,.001,.056,ink,PAPER)
        if j==0:
            for w,z in [(.027,-.014),(.014,-.024)]:
                p.pipe([(-w,.01,z-.009),(-w*.56,.01,z-.007),(.0,.01,z+.005),(w*.4,.01,z-.008),(w,.01,z-.013)],.0018,milk,PAINT,7)
            p.rod((-.031,.011,.004),(.029,.011,.009),.0016,paper)
        elif j==1:
            p.pipe([(-.026,.009,.014),(.017,.009,-.025),(.026,.009,-.028)],.0019,milk,PAINT,6)
            flower(p,.012,.012,-.021,'e9c589',.0084)
            flower(p,-.015,.013,-.011,'e8e2cb',.0078)
        elif j==2:
            for i in range(4):
                z=.004-i*.01
                p.box(.002,.009,z,.044-i*.008,.001,.004,paper,PAPER)
                p.box(.002,.009,z-.005,.029-i*.005,.001,.009,cream,PAPER)
            p.box(.002,.009,-.031,.002,.001,.015,cream)
        else:
            for r in [.027,.033]:
                p.pipe([(r*cos(a*pi/14),.01,.005-r*sin(a*pi/14)) for a in range(15)],.0016,cream,PAINT,6)
            for z in [.006,.011]:p.box(.0,.009,z,.065,.001,.002,milk)
        p.finish()

if __name__=='__main__':
    clear()
    scales()
    stamps()
    extras()
    output('LetterScale07',(.12,.77,.394),(.0,.087,.0))
