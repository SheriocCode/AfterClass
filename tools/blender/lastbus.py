"""Route 7, one last call. Full-scale body, separate leaves and glass for boarding.
The bus points along -X. Its right side (-Z) is the kerb."""
from pathlib import Path
from math import pi
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forms import *
clear()
green='387171'; light='d3d3b7'; teal='224447'; orange='dba13f'
steel='737f81'; rubber='292e2b'; grey='90948c'; ivory='e0d8bc'; dark='384343'
p=Part('LineSeven')
glass=Part('Windows')
# Antislip flooring, aluminium centre strip and yellow nosing.
p.slab(0,.346,0,10.36,.264,2.42,teal,METAL,.19,.034,steps=5)
p.slab(0,.485,0,10.125,.106,2.324,"615f55",ROAD,.146,.023)
p.box(0,.541,0,9.886,.008,1.236,'596360',ROAD)
for s in [-1,1]:
    p.box(.053,.548,.382*s,9.681,.007,.014,'999783',METAL)
    p.box(.03,.549,.426*s,9.658,.008,.027,'b69c56',PAINT)
for i in range(16):
    p.box(i*.591-4.318,.548,0,.004,.006,.739,'606966',METAL)
for j in range(5):
    p.box(1.175,.551,-.966-.047*j,1.325,.012,.023,"d2a346",PAINT)
# Two-tone body and rounded roof.
p.slab(0,2.87,0,10.29,.295,2.481,'c8d2be',METAL,.255,.083,steps=6)
p.slab(-.813,3.049,0,3.957,.18,1.889,'a0afa6',METAL,.213,.047)
for i in range(2):
    x=.112-i*1.89
    p.rod((x,3.116,0),(x,3.166,0),.623,steel,METAL,24)
    for j in range(13):
        z=(j-6)*.081
        p.box(x,3.17,z,2*(.614**2-z*z)**.5,.016,.031,'424c48',METAL)
for side in [-1,1]:
    sections=[(-5.096,5.096)] if side>0 else [(-5.096,.437),(1.913,5.096)]
    for l,h in sections:
        center=(l+h)*.5
        for y,k,c in [(.661,.667,green),(1.004,.085,'529a86'),(1.124,.17,ivory),(1.223,.036,'a76240')]:
            p.box(center,y,1.186*side,h-l,k,.091,c,METAL)
        p.box(center,.847,1.137*side,h-l,.754,.029,"b2b3a3",METAL)
        p.box(center,1.232,1.159*side,h-l,.044,.14,rubber,PAINT)
        p.box(center,1.224,1.107*side,h-l,.051,.067,steel,METAL)
        p.box(center,.574,1.113*side,h-l,.064,.04,teal)
        p.rod((l,1.384,side*1.064),(h,1.384,side*1.064),.018,steel,sides=8)
        slots=round((h-l)/1.48)
        for i in range(slots):
            span=(h-l)/slots
            x=l+(i+.5)*span
            for j in [-.5,.5]:
                p.box(x+j*span,1.899,side*1.179,.079,1.459,.091,rubber)
                p.box(x+j*span,1.905,side*1.119,.048,1.441,.063,'b7b5a7',METAL)
            # A thin sliding pane and top ventilator
            p.box(x,2.15,side*1.184,span,.041,.081,rubber)
            p.box(x,2.148,side*1.132,span,.023,.027,steel,METAL)
            p.box(x+.198,2.365,side*1.172,.047,.444,.078,dark)
            p.box(x+.198,2.212,side*1.119,.069,.093,.048,grey,METAL)
            p.box(x,2.551,side*1.152,span,.067,.087,teal)
            glass.box(x,1.877,side*1.201,span-.056,1.351,.008,'88a2a5')
            for dz in [1.256*side,1.104*side]:
                p.box(x+.07,.743,dz,.587,.105,.014,light,PAINT)
    p.box(0,2.641,1.183*side,10.213,.18,.108,green,METAL)
    p.slab(0,2.67,1.052*side,9.948,.187,.269,"bcc2b0",METAL,.031,.011)
    p.rod((-4.933,2.485,side*.634),(4.896,2.485,side*.634),.021,orange,sides=10)
    p.rod((-4.648,2.719,side*.273),(4.829,2.719,side*.273),.012,grey,sides=7)
    for x in [-3.86,-1.733,.375,2.466,4.172]:
        p.box(x,2.648,.777*side,.099,.104,.117,steel,METAL)
        p.rod((x,2.668,.774*side),(x,2.485,.634*side),.016,steel)
        p.rod((x,2.482,.634*side),(x,2.495,side*.589),.026,teal)
    for i in range(9):
        x=-3.372+i*.936
        p.box(x,2.643,.927*side,.712,.158,.134,ivory,PAINT,(.64*side,0,0))
        for j in range(8):p.box(x-.28+j*.078,2.618,.87*side,.038,.083,.024,steel,METAL,(.64*side,0,0))
    # Front and back lamp clusters, emergency panels
    x=side*5.092
    p.slab(x,.793,0,.181,.882,2.319,green,METAL,.084,.022)
    p.slab(x,1.113,0,.189,.298,2.334,light,METAL,.084,.024)
    p.slab(x,2.622,0,.172,.244,2.307,green,METAL,.068,.021)
    p.slab(x+side*.063,.34,0,.18,.154,2.391,'343a36',METAL,.061,.023)
    for t in [-1,1]:
        p.box(x,1.872,t*1.132,.161,1.337,.166,teal)
        p.slab(x+side*.098,.798,t*.84,.032,.235,.469,teal,METAL,.013,.007)
        for j in range(2):
            p.rod((x+side*.114,.789,t*(.744+j*.192)),(x+side*.147,.789,t*(.744+j*.192)),.081,
                ('f6dfac' if j==0 else 'd7822a') if side<0 else '983322',LAMP,16)
        for z in [.41,.9]:
            p.rod((x+side*.045,2.652,t*z),(x+side*.105,2.652,t*z),.04,'ffa960',LAMP,10)
        p.rod((x,1.26,t*1.01),(x,2.515,t*1.01),.036,steel)
    glass.box(x,1.878,0,.012,1.287,2.158,'88a2a5')
    p.box(x+side*.104,.583,0,.016,.148,.57,'bd9d49',METAL)
    for j in range(5):p.box(x+side*.1,.77+.059*j,0,.029,.026,1.07,teal)
    p.box(x,2.433,0,.253,.321,1.524,'192c2c')
for s in [-1,1]:
    # Swept rearview mirrors and paired windshield wipers
    p.pipe([(-5.04,2.409,s*1.169),(-5.278,2.458,s*1.43),(-5.495,2.45,s*1.435),(-5.526,2.204,s*1.437)],.019,dark)
    p.slab(-5.51,2.048,s*1.435,.083,.431,.217,'2b3732',METAL,.036,.009)
    p.box(-5.467,2.048,s*1.435,.011,.369,.179,'899c9e')
    p.rod((-5.124,1.209,.56*s),(-5.128,1.937,.28*s),.012,rubber)
    p.rod((-5.131,1.41,.418*s),(-5.131,2.244,.192*s),.017,dark)
    for x in [-3.169,3.328]:
        # Wheel housings and sunken hubs
        z=1.075*s
        p.slab(x,.618,z,.981,.436,.568,'43554b',METAL,.172,.044)
        p.rod((x,.437,.917*s),(x,.437,1.267*s),.418,rubber,PAINT,28)
        p.rod((x,.437,1.271*s),(x,.437,1.29*s),.284,'858984',METAL,24)
        p.rod((x,.437,1.29*s),(x,.437,1.307*s),.216,teal,METAL,20)
        p.rod((x,.437,1.303*s),(x,.437,1.339*s),.13,steel,METAL,14,.092)
        for j in range(8):
            a=j*pi/4
            p.rod((x+.16*sin(a),.437+.16*cos(a),1.293*s),(x+.16*sin(a),.437+.16*cos(a),1.334*s),.021,light,sides=6)
p.finish()
glass.finish()
STRAP=9  # swinging strap and hand loop, about the same hinge in enamel.gdshader
p=Part("Cabin")
# Draw a bent seat shell, dark base, cushion rib and hand loop. Forward is -X.
def seat(x,z,c):
    p.start((x,0,z))
    p.box(0,.768,0,.083,.47,.111,steel,METAL)
    p.box(.044,.559,0,.269,.039,.159,dark)
    p.slab(.01,.956,0,.437,.072,.429,teal,METAL,.064,.021,steps=2)
    p.slab(.0,1.002,0,.438,.065,.425,c,PAINT,.071,.022,steps=3)
    # Loose curve where the pelvis rests
    p.slab(.208,1.277,0,.42,.057,.585,c,PAINT,.059,.017,(pi/2,1.57,-.133),3)
    p.slab(.258,1.293,0,.36,.016,.479,c,PAINT,.047,.006,(pi/2,1.57,-.133),3)
    p.pipe([(.232,1.518,-.111),(.266,1.614,-.099),(.27,1.631,-.08),(.27,1.631,.079),(.266,1.614,.103),(.232,1.519,.111)],.014,orange,METAL,8)
    for j in [-1,1]:
        p.rod((.184,1.017,.176*j),(.218,1.249,.167*j),.014,dark,sides=6)
    p.box(.279,1.422,0,.011,.044,.184,light,PAINT,(0,0,-.12))
    p.box(.288,1.422,0,.011,.021,.137,teal,PAINT,(0,0,-.12))
for s in [-1,1]:
    for j in range(10):
        x=-3.012+j*.807
        if s<0 and -.14<x<2.31: continue
        c=['357879','3f7774','507e7c','477979'][j%4]
        if j in [2,3]:c='ae5443'
        if j>=7:
            for dz in [.584,.99]: seat(x,dz*s,c)
        else: seat(x,.889*s,c)
    p.start()
    for x in [-2.55,-.866,2.419,4.051]:
        z=(.539 if x<1.7 else .443)*s
        p.pipe([(x,.543,z),(x,2.389,z),(x,2.452,z+.02*s),(x,2.49,.634*s)],.0195,orange,METAL,10)
        for h in [.594,1.132,2.334]:
            p.rod((x,h-.039,z),(x,h+.027,z),.0257,teal,sides=8)
    for i in range(13):
        x=-3.47+i*.581
        p.box(x,2.391,s*.635,.034,.197,.012,'333e3d',STRAP,(0,0,.054*sin(i)))
        p.rod((x-.023,2.485,s*.635),(x+.023,2.485,s*.635),.029,dark)
        p.pipe([(x,2.296,s*.634),(x-.069,2.191,s*.634),(x-.07,2.176,s*.634),(x-.059,2.159,s*.634),(x+.058,2.159,s*.634),(x+.074,2.178,s*.634),(x+.069,2.194,s*.634)],.0125,orange,STRAP,8,True)
# Hub doors have a yellow pole with the red request button.
p.start()
p.rod((.385,.543,-.714),(.385,2.676,-.714),.026,orange)
p.pipe([(.39,.699,-1.1),(.39,1.441,-1.1),(.39,1.52,-1.013),(.39,1.523,-.743),(.39,1.519,-.535),(.39,1.478,-.489),(.39,.561,-.489)],.022,orange,METAL,9)
p.box(.392,1.031,-.809,.034,.767,.617,'83968c')
p.slab(.391,1.521,-.718,.116,.237,.173,'e4b447',PAINT,.037,.012)
p.rod((.433,1.547,-.711),(.464,1.547,-.711),.063,'9d3021',PAINT,18)
p.rod((.465,1.547,-.711),(.471,1.547,-.711),.051,'d8422b',PAINT,18)
p.box(.381,1.736,-.716,.075,.125,.331,'22625d',METAL)
for x in [-2.47,3.744,1.561,-.358]:
    p.slab(x,2.692,0,1.51,.061,.304,'57655d',METAL,.039,.012)
    for j in [-1,1]:p.rod((x-.696,2.651,.091*j),(x+.696,2.651,.091*j),.024,'f0e7bf',LAMP,10)
p.box(-3.483,2.388,.0,.137,.444,2.118,'384d49',METAL)
p.slab(-3.402,2.382,0,.047,.288,1.931,'1a2522',PAINT,.015,.006)
p.box(.038,2.385,.01,.103,.424,2.113,teal,METAL)
p.slab(.098,2.388,0,.043,.329,1.924,'2b2923',PAINT,.017,.003)
p.rod((.032,2.548,.977),(.032,2.712,.977),.017,steel)
p.rod((.032,2.548,-.977),(.032,2.712,-.977),.017,steel)
p.box(1.206,2.481,-1.117,1.628,.261,.151,teal,METAL)
# Ticket reader, driver console, wheel, barrier.
p.slab(-4.761,1.075,.388,.532,.74,1.314,'455250',PAINT,.06,.019)
p.slab(-4.421,1.198,.592,.247,.282,.78,'3d4646',PAINT,.041,.011)
p.rod((-4.547,.757,.612),(-4.21,1.373,.612),.048,steel)
p.pipe([(-4.19+.176*cos(i*tau/24),1.372-.101*cos(i*tau/24),.612+.203*sin(i*tau/24)) for i in range(24)],.016,rubber,PAINT,8,True)
for j in range(3):
    a=j*tau/3
    p.rod((-4.191,1.372,.612),(-4.19+.176*cos(a),1.372-.101*cos(a),.612+.203*sin(a)),.028,dark,sides=6)
p.box(-3.525,1.18,.642,.103,1.211,.92,'415554')
p.box(-3.525,1.954,.642,.062,.437,.92,'4e615f')
p.rod((-3.23,.553,-.163),(-3.23,1.585,-.163),.027,orange,METAL,10)
p.slab(-3.21,1.631,-.164,.174,.314,.26,'be4d35',PAINT,.042,.013)
p.box(-3.117,1.684,-.164,.012,.124,.201,'363c37')
p.slab(-3.886,1.059,-.118,.387,1.032,.302,'38736f',METAL,.033,.01)
p.box(-3.886,1.584,-.118,.182,.023,.034,rubber)
seat(-3.863,.615,'38433e')
p.finish()
# Sliding leaves with separate tinted glazing.
for i in range(2):
    p=Part('Door'+str(i))
    q=Part('LeafGlass'+str(i))
    p.box(0,.816,0,.737,.712,.076,green,METAL)
    p.box(0,1.074,.048,.733,.16,.021,ivory,PAINT)
    p.box(0,2.429,0,.735,.302,.074,teal,METAL)
    for j in [-1,1]:
        p.box(j*.327,1.498,0,.073,1.968,.076,teal,METAL)
        p.box(j*.364,1.49,0,.009,2.021,.09,rubber)
        p.box(j*.315,.862,.036,.027,.623,.016,grey,METAL)
    p.box(0,.558,.043,.699,.089,.029,steel,METAL)
    p.box(0,1.179,.005,.618,.058,.068,dark)
    p.box(0,2.266,.005,.619,.051,.068,dark)
    q.box(0,1.719,.005,.615,1.079,.011,'6a8b91')
    p.rod((-.31,1.442,.036),(.31,1.442,.036),.02,orange,sides=10)
    loc=(.806+i*.738,0,-1.19)
    p.finish(loc)
    q.finish(loc)
output("Line7",(3.477,2.026,0),(-.51,1.727,-.312))
