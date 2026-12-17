"""The blue polythene rows and small domestic objects in the apricot grove."""
from seeds import *
H=3.412
CX=-35.167
CZ=-10.768

def hoop(t,x,sag=.0):
    return (x,H+.818+(1.741-sag)*cos(t),CZ+2.153*sin(t))

def house():
    p=Part("RepairedHoops")
    film=Part("BlueStrip")
    # Handmade unequal spans with lighter patches on the folded seams.
    for i in range(9):
        x=CX-3.74+i*.935
        p.pipe([(x,H-.056,CZ-2.153)]+[hoop(j*pi/28,x) for j in range(-14,15)]+[(x,H-.056,CZ+2.153)],.034,'867956',WOOD,8)
        for s in [-1,1]:
            p.box(x,H+.146,CZ+s*2.168,.178,.328,.194,'6e6456',ROAD)
            p.pipe([(x-.016,H+.747,CZ+s*2.175),(x+.015,H+.723,CZ+s*2.109),(x-.027,H+.673,CZ+s*2.163),(x+.03,H+.616,CZ+s*2.199)],.012,'bf9359',WOOD,4)
        if i==8:continue
        for j in range(-14,14):
            if j>=10 and 2<=i<6:continue
            row=[]
            for k in range(6):
                u=x+.187*k
                d=.056*sin(k*pi/5)
                row.append([hoop(t*pi/28,u,d+.014) for t in [j,j+1]])
                if k==0:continue
                film.add(row[-2]+row[-1][::-1],[(0,1,2),(2,3,0)],pick(['508397','508299','50869b','568699','54869b','4f8199']),FABRIC)
        for s in [-1,1]:
            upper=1.472 if s==1 and 2<=i<6 else .781
            # The sheet is rolled up on the south side above the waist rail.
            if upper>1.:
                p.rod((x,H+1.564,CZ+1.959),(x+.944,H+1.564,CZ+1.959),.094,'5d8da3',FABRIC,11)
                p.rod((x+.31,H+1.568,CZ+1.96),(x+.36,H+1.568,CZ+1.96),.101,'9e7c4e',FABRIC,11)
            else:
                film.box(x+.466,H+.41,CZ+s*2.177,.946,.82,.012,'456779',FABRIC)
    for t in [-.97,.0,.97]:
        p.rod(hoop(t,CX-3.81,.057),hoop(t,CX+3.81,.057),.025,'c4ad75',WOOD)
    for s in [-1,1]:
        p.rod((CX-3.8,H+.712,CZ+2.131*s),(CX+3.87,H+.712,CZ+2.131*s),.032,'7c6846',WOOD)
        p.rod((CX-3.773,H+.101,CZ+2.131*s),(CX+3.802,H+.101,CZ+2.131*s),.053,'877754',WOOD)
        x=CX+s*3.773
        for side in [-1,1]:
            v=CZ+side*.862
            p.rod((x,H,v),(x,H+2.369,v),.053,'937956',WOOD)
            for j in range(5):
                z=CZ+side*(.869+.255*j)
                a=1.720*sqrt(max(.0,1.-((z-CZ)/2.153)**2))
                b=1.719*sqrt(max(.0,1.-((z+.255*side-CZ)/2.153)**2))
                film.add([(x,H,z),(x,H+.821+a,z),(x,H+.821+b,z+.255*side),(x,H,z+.255*side)],[(0,1,2),(0,2,3)],pick(['59889c','477a8d','4c8799']),FABRIC)
            p.box(x,H+1.878,side*.904+CZ,.014,.398,.095,'924737',PAPER)
        p.rod((x,H+2.169,CZ-.946),(x,H+2.169,CZ+.946),.062,'705635',WOOD)
        film.box(x,H+2.294,CZ,.039,.327,1.781,'5a879d',FABRIC)
        p.rod((x,H+2.091,CZ-.917),(x,H+2.091,CZ+.917),.073,'7496a9',FABRIC,11)
    p.finish()
    film.finish()
    p=Part("SummerRows")
    p.start((CX,H,CZ))
    # Two raised beds flanking the walked strip. A trussed vine at one end.
    for s in [-1,1]:
        p.box(0,.128,1.455*s,7.528,.264,1.164,'624b35',ROAD)
        for i in range(21):
            x=-3.614+i*.361
            p.box(x,.105,s*.873,.34,.22,.192,pick(['915540','894f3b','924d41','81483e']),ROAD,R(-.016,.016))
            for j in range(2):
                z=s*(1.161+j*.534)+R(-.09,.09)
                high=R(.228,.396)
                for k in range(11):
                    a=2.407*k
                    green=pick(['839346','809332','5b772e','869348','4e6a3e','6c7f39'])
                    blade(p,(x,.244,z),a,.057,R(.154,.288),high*.711,R(.043,high),green)
                if j and i%4==1:
                    for k in range(5):
                        a=tau*k/5
                        blade(p,(x,.494,z),a,.064,.109,.057,.046,'e1b13f')
                if j and i%3==0:
                    oval(p,(x-.082,.421,z),(.187,.104,.156),pick(['cb802e','a08834','798841']),PAINT,R(0,tau),9,4,.141,False)
    for i in range(8):
        x=R(-3,3)
        p.box(x,.004,R(-.792,.792),.64,.018,.26,'afa073',ROAD,.113)
    p.rod((-.882,.113,-1.04),(-1.16,1.294,-1.081),.027,'9c7b47',WOOD)
    p.slab(-1.16,1.284,-1.051,.411,.184,.054,'ad996f',WOOD,.015,.004,-.079)
    p.pipe([(-3.564,.32,-1.119),(-3.221,.08,-.496),(-3.154,.038,.001),(-2.958,.075,.66),(-2.771,.182,.848),(-2.011,.26,1.098),(-1.711,.247,1.364)],.029,'526351',METAL)
    p.finish()
    p=Part("WindBell")
    p.rod((0,.44,0),(0,.034,0),.007,'d6c294',FABRIC,6)
    for i in range(9):
        a=i*tau/9
        p.rod((.097*cos(a),.104,.097*sin(a)),(.126*cos(a),-.084,.126*sin(a)),.043,'817145',METAL,7)
    p.rod((0,.118,0),(0,.086,0),.119,'a2975e',METAL,14)
    p.rod((0,.126,0),(0,-.221,0),.009,'997440',WOOD,6)
    p.box(0,-.32,0,.135,.281,.012,'a14630',PAPER,-.432)
    p.finish((CX+2.091,H+1.971,CZ-1.139))

def summer_box():
    p=Part("FruitCrates")
    for i in range(4):
        x,z=(-15.328-.84*(i%2),-8.105)
        p.start((x,.265+.377*(i//2),z),R(-.103,.103))
        for s in [-1,1]:
            for side in [-1,1]:
                p.box(s*.377,.182,.249*side,.044,.361,.037,'896339',WOOD)
            for h in range(3):
                p.box(0,.044+.123*h,s*.253,.832,.102,.022,'b3864c' if h!=1 else 'a87846',WOOD)
                if h<2:p.box(s*.394,.043+.121*h,0,.023,.103,.505,'b17e46',WOOD)
        p.box(0,0,0,.806,.027,.518,'8f6b49',WOOD)
        if i==2:
            for j in range(36):
                oval(p,(R(-.322,.33),R(.11,.246),R(-.191,.19)),(.052,.051,.049),pick(['ce692c','d18428','d19f55']),PAINT,R(0,tau),7,4)
            p.box(.066,.193,.269,.37,.111,.018,'cac3a1',PAPER,(0,.017,.044))
    p.start((-32.258,H,-5.348),-.192)
    # The gardener left a small child's low wooden chair by the road.
    for s in [-1,1]:
        for t in [-1,1]:
            p.box(s*.199,.204,t*.183,.054,.408,.058,'79573c',WOOD)
        p.box(s*.191,.827,-.164,.052,.896,.061,'8c6b46',WOOD,(-.107,0,0))
        p.box(0,.956+.093*s,-.181,.441,.116,.048,'936a40',WOOD)
    p.slab(0,.406,0,.496,.057,.48,'ab784b',WOOD)
    for j in range(3):
        p.box(.032,.461+j*.019,.103,.218,.015,.132,['beae79','783d2d','dcd4ab'][j],PAPER,.184*j)
    p.finish()
