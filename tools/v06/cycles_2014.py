"""The same green carrier from the first dry Saturday to the final snowfall.
All wheel centres and crank mounts are authored in metres, front along -Z.
"""
from forms import *
chrome="a6a496"; steel="444d4b"; tire="23252b"; enamel="236452"; coral="8a2c21"
def wheel(q,z=0.,hero=True):
    n=32 if hero else 18
    for r,w,c in [(.324,.021,tire),(.299,.011,chrome)]:
        q.pipe([(0,.344+r*cos(tau*k/n),z+r*sin(tau*k/n)) for k in range(n)],w,c,METAL,8 if hero else 5,True)
    for j in range(24 if hero else 10):
        a=tau*j/(24 if hero else 10)
        q.rod((.031*(-1)**j,.344+.018*cos(a+.51),z+.018*sin(a+.51)),(0,.344+.296*cos(a),z+.296*sin(a)),.00138,chrome,sides=4)
    q.rod((-.064,.344,z),(.064,.344,z),.024,steel,sides=10)
    if hero:
        for s in [-1,1]:
            q.rod((s*.029,.344,z),(s*.041,.344,z),.035,chrome,sides=10)
            q.rod((s*.06,.344,z),(s*.071,.344,z),.015,chrome,sides=6)
        for a in [0.,pi]:
            y=.344+.238*cos(a);t=z+.238*sin(a)
            q.slab(0,y,t,.013,.031,.058,'cf7730',PAINT,.005,.001)
            q.box(0,y,t,.016,.009,.048,'e69d51')
        q.rod((0,.324,z+.297),(0,.324,z+.26),.003,tire,sides=6)

def cycle(q,hero=True,park=True,green=enamel):
    # Low, curved steel frame and swept-back handlebar.
    q.pipe([(0,.341,.572),(0,.768,.162),(0,.759,-.343),(0,.294,.026),(0,.341,.572)],.017,green,METAL)
    q.rod((0,.314,.025),(0,.867,.2),.023,green)
    q.rod((0,.645,-.379),(0,.886,-.305),.029,green)
    q.rod((0,.853,-.316),(0,.955,-.291),.016,chrome)
    q.pipe([(0,.94,-.294),(0,.972,-.31),(0,.978,-.406)],.014,chrome)
    q.rod((-.051,.978,-.402),(.051,.978,-.402),.02,steel)
    for s in [-1,1]:
        q.pipe([(0,.978,-.402),(s*.099,.978,-.402),(s*.16,1.024,-.392),(s*.195,1.045,-.369),(s*.336,1.045,-.324)],.013,chrome)
        q.rod((s*.204,1.045,-.367),(s*.325,1.045,-.327),.021,'322d27',sides=11)
        q.rod((s*.312,1.045,-.331),(s*.321,1.045,-.328),.022,chrome)
        q.rod((s*.175,1.04,-.385),(s*.207,1.045,-.374),.022,steel)
        q.pipe([(s*.189,1.04,-.387),(s*.221,1.045,-.441),(s*.31,1.045,-.396)],.007,chrome,METAL,6)
        q.pipe([(s*.05,.34,-.558),(s*.05,.441,-.482),(s*.039,.643,-.383),(s*.008,.681,-.364)],.014,green,METAL)
        q.pipe([(0,.763,.171),(s*.054,.341,.572),(s*.043,.294,.026)],.011,green,METAL,6)
        # Mudguards and braces. The rear carrier has two polished patches from the weld.
        q.pipe([(0,.344+.359*cos(k*.151),s*.565+.359*sin(k*.151)) for k in range(-6,10)],.016,green,METAL,6)
        q.pipe([(s*.092,.739,.756),(s*.053,.341,.572),(s*.095,.739,.36)],.008,steel,METAL,6)
        q.rod((s*.086,.738,.664),(s*.042,.731,.153),.006,steel,sides=6)
        if hero:
            q.pipe([(s*.193,1.043,-.414),(s*.177,.984,-.451),(s*.088,.903,-.487),(s*.059,.795,-.478),(s*.036,.703,-.413)],.003,'313136',METAL,5)
            q.rod((s*.153,1.04,-.374),(s*.153,1.09,-.374),.011,steel,sides=7)
    # Curved, worn saddle and rack.
    q.slab(0,.889,.204,.185,.048,.171,'503125',PAINT,.065,.013)
    q.slab(0,.888,.116,.088,.036,.157,'59392d',PAINT,.031,.01)
    for j in [-1,1]:q.rod((j*.067,.811,.245),(j*.067,.87,.245),.011,chrome)
    q.pipe([(-.103,.742,.369),(-.103,.742,.741),(-.089,.742,.769),(.089,.742,.769),(.103,.742,.741),(.103,.742,.354),(.081,.742,.335),(-.081,.742,.335)],.011,steel,METAL,7,True)
    for z in [.388,.498,.611,.716]:
        q.rod((-.104,.74,z),(.104,.74,z),.008,chrome,sides=6)
    for s in [-1,1]:
        q.rod((s*.04,.743,.339),(s*.04,.743,.765),.008,steel,sides=6)
        if hero:q.rod((s*.103,.742,.446),(s*.103,.742,.489),.013,'817a64',sides=8)
    q.box(0,.711,.774,.085,.042,.026,coral,METAL)
    q.box(0,.71,.788,.062,.021,.006,'b4462b',PAINT)
    if park:q.rod((-.064,.31,.254),(-.282,.006,.378),.01,steel)
    if not hero:
        q.box(0,.796,-.572,.315,.149,.297,'414642',METAL)
        return
    # Chain ring, pedal reflectors, trough, braze joints, basket and thumb bell.
    q.pipe([(.063,.297+.12*sin(tau*k/24),.03+.12*cos(tau*k/24)) for k in range(24)],.009,chrome,METAL,6,True)
    q.rod((-.075,.297,.03),(.084,.297,.03),.034,steel,sides=12)
    for y,z in [(.417,.031),(.177,.031),(.297,-.083),(.297,.147)]:
        q.rod((.062,.297,.03),(.062,y,z),.007,chrome,sides=6)
    for j in [-1,1]:
        q.rod((.063,.297+j*.117,.028),(.063,.344+j*.029,.573),.005,'353738',sides=5)
        q.rod((.08*j,.297,.03),(.08*j,.297-.113*j,.03+.132*j),.012,chrome)
        q.slab(.13*j,.297-.113*j,.03+.134*j,.112,.025,.061,tire,PAINT,.008,.002)
        q.box(.187*j,.297-.113*j,.03+.134*j,.004,.012,.048,'c58d34')
        q.pipe([(.139*j,.729,-.703),(.057*j,.34,-.558),(.13*j,.729,-.513)],.007,steel,METAL,6)
    q.rod((.159,1.041,-.38),(.159,1.072,-.38),.036,steel,sides=12)
    q.rod((.159,1.072,-.38),(.159,1.094,-.38),.036,chrome,METAL,15,.016)
    q.rod((.159,1.094,-.38),(.159,1.098,-.38),.006,steel,sides=8)
    for y in [.723,.886,.926]:
        w=.158+.093*(y-.723)
        q.pipe([(-w,y,-.613-w),(w,y,-.613-w),(w,y,-.613+w),(-w,y,-.613+w)],.006,steel,METAL,6,True)
    for t in range(12):
        u=t/5.5-1.
        for j in [-1,1]:
            q.rod((j*.158,.723,-.613+.158*u),(j*.177,.926,-.613+.177*u),.002,steel,sides=4)
            q.rod((u*.158,.723,-.613+.158*j),(u*.177,.926,-.613+.177*j),.002,steel,sides=4)
    for k in range(7):
        q.rod((-.143+.047*k,.72,-.77),(-.143+.047*k,.72,-.455),.003,steel,sides=4)
    q.box(0,.821,-.783,.127,.061,.016,'434b48',METAL)
    q.box(0,.821,-.792,.117,.051,.002,'d6bf89',PAINT)
    q.box(0,.827,-.793,.091,.008,.002,'74523e',PAINT)
def complete(q,hero=False,green=enamel):
    cycle(q,hero,True,green)
    for z in [-.558,.572]:wheel(q,z,hero)

def moving():
    q=Part('Phoenix')
    cycle(q,True,False)
    q.slab(-.039,.823,-.61,.113,.158,.187,'ad8c66',PAPER,.006,.004,.174)
    q.box(-.031,.913,-.61,.039,.026,.182,'d0a978',PAPER,.174)
    q.finish()
    q=Part('Rim')
    wheel(q,0.,True)
    q.finish((0.,0.,.572))
    q=Part('Foam')
    q.slab(0,.769,.554,.233,.043,.417,'5d584f',FABRIC,.026,.009)
    q.slab(0,.788,.554,.23,.012,.416,'676257',FABRIC,.021,.004)
    for k in range(12):q.box(0,.794,.385+k*.031,.202,.0015,.0025,'514e48',FABRIC)
    for s in [-1,1]:
        for z in [.357,.751]:
            q.rod((s*.093,.777,z),(s*.093,.795,z),.004,chrome,sides=6)
    q.finish()
    for name,z in [('Tuck',.442),('Loop',.682)]:
        q=Part(name)
        q.pipe([(-.113,.717,z),(-.121,.74,z),(-.121,.786,z),(-.104,.799,z),(.104,.799,z),(.121,.783,z),(.123,.746,z),(.105,.716,z),(-.113,.717,z)],.007,'333937',FABRIC,6)
        q.box(-.114,.748,z,.019,.021,.027,chrome,METAL)
        q.pipe([(-.118,.758,z),(-.122,.719,z-.016),(-.11,.687,z-.061)],.005,'414a42',FABRIC,5)
        q.finish()
    q=Part('Racks')
    for i in range(6):
        q.start((-3.75+i*.45,.0,2.59-.22*(i%2)),.052*i-.19)
        complete(q,False,['545859','4b5e56','7f4639','43484b','705655','4c5863'][i])
        q.slab(0,.919,.184,.17,.02,.143,'cdd7e6',ROAD,.042,.005)
    q.finish()
