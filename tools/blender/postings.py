"""Curl the four notices on the back board. Lettering is printed by the game."""
from pathlib import Path
import sys, math
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
clear()
q=Part("PinsAndPaper")
ink=['974737','2d655b','b3452e','336370']
for j,u in enumerate([-2.10,-1.39,1.39,2.10]):
    q.start((u,1.94,4.782),pi)
    paint=ink[j]
    q.box(0.,-.011,.0002,.566,.856,.003,'69584a')
    q.box(.006,0.,.002,.561,.844,.0016,'ddd2ad',PAPER,(0.,0.,-.027))
    q.box(0.,.004,.003,.552,.828,.0014,['efe7c9','f4e7c3','e8d39d','efead0'][j],PAPER)
    for v in [-.24,.24]:q.box(v,.011,.00394,.00137,.763,.00021,paint,PAPER)
    q.box(0,.291,.0041,.49,.143,.00056,paint,PAPER)
    for x in [-.199,.209]:
        q.rod((x,.396,.001),(x,.396,.016),.007,'69604c',METAL,10,.0126)
        q.rod((x,.396,.016),(x,.396,.021),.0126,paint,PAINT,11,.0085)
    for v in [.194,.185,-.342,-.351]:q.box(0,v,.0044,.485,.003,.00043,paint,PAPER)
    for i in range(5):q.box(0,.107-.081*i,.0044,.423,.0023,.00032,'a1a790',PAPER)
    # A curled, stepped lower edge and torn-off stub.
    for i in range(7):
        t=i/7
        pos=V((-.17+.059*j,-.304,.009))
        v=V((0,-.037*cos(t*2),.037*sin(t*2)))
        if i==0:org=pos
        q.box(*(org+.5*v),.145,.039,.003,'dab971' if j%2 else 'b8cab5',PAPER,(-t*2.,0,0))
        org=org+v
    q.box(-.166,.386,.003,.086,.037,.0032,'b59252',PAPER,(0,0,.051))
    q.box(.172,.382,.003,.076,.047,.0032,'d8b365',PAPER,(0,0,-.31))
    if j==2:
        q.box(.13,-.228,.007,.218,.137,.0014,'e5bd42',FABRIC,(0,0,.03))
    if j==1:
        q.box(-.121,-.223,.006,.209,.111,.004,'415969',PAINT,(0,0,.0))
        q.box(-.121,-.241,.009,.205,.023,.003,'ded5b3',PAINT)
        q.rod((-.209,-.184,.012),(-.211,-.184,.024),.009,'cb6141',PAINT)
    if j==0:
        q.box(.127,-.228,.011,.195,.155,.002,'ede8d6',PAPER,(0,0,.034))
        q.box(.127,-.218,.013,.172,.116,.003,'466160',PAPER,(0,0,.034))
        for k in range(9):
            q.box(.054+k*.018,-.231,.014,.012,.041,.002,'819e91' if k%3 else '233640')
            q.rod((.054+k*.018,-.2,.014),(.054+k*.018,-.2,.017),.00756,'c8b786',PAPER,9)
q.finish()
output('Bulletins06',(1.59,1.93,3.416),(1.56,1.89,4.78))
