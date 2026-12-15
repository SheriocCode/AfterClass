"""A copied exercise, carbon duplicates, pencil lead and a resin school pen."""
from pathlib import Path
import sys,random
sys.path.insert(0,str(Path(__file__).parent))
from forms import *
clear()
rng=random.Random(37)
q=Part("UnendingForms")
for i in range(17):
    q.start((rng.uniform(-.004,.004),.813+i*.0021,rng.uniform(-.005,.005)),rng.uniform(-.026,.026))
    q.box(0,0,0,.255,.002,.344,rng.choice(['dacfae','f0e4bf','dbcfac','e6d6b0']),PAPER)
q.start()
q.box(0,.849,0,.259,.002,.344,'e5dabc',PAPER,-.018)
for i in range(15):
    q.box(.005,.8502,.141-i*.012,.209,.0002,.0008,'868980',PAPER,.017)
for z in [-.061,-.065,-.123]:
    q.box(0,.8503,z,.206,.0004,.0017,'525856',PAPER,.017)
for i in range(3):
    q.box(.067*(i-1),.8503,-.114,.055,.00043,.001,'48504d',PAPER,.017)
    q.rod((-.112,.85,.136*(i-1)),(-.112,.8507,.136*(i-1)),.0031,'9b885f',PAPER,6)
q.start((.069,.859,-.097))
q.rod((0,-.009,0),(0,-.001,0),.019,'304676',METAL,16,.016)
q.rod((0,-.001,0),(0,0,0),.011,'ecd08a',METAL,16)
q.rod((0,0,0),(0,.00053,0),.008,'304676',METAL,16)
q.start((-.035,.857,.066),-.178)
for a,b,r,c in [(-.086,-.076,.00061,'454744'),(-.076,-.067,.0024,'8a753a'),(-.067,.034,.0052,'363845'),(.034,.036,.0058,'c2a779'),(.036,.076,.006,'4e5662')]:
    q.rod((a,0,0),(b,0,0),r,c,METAL,9)
q.box(.05,.006,0,.046,.0013,.0036,'c99d72',METAL)
q.finish()
output('Practice06',(.16,1.282,.287),(0,.849,-.02))
