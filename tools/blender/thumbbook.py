"""Loose leaves cut from a bus employee's route book.
Use Godot metres. The top surface belongs to the live pen-and-ink page.
"""
from math import cos, sin, pi
from pathlib import Path
from random import Random
import sys
sys.path.insert(0, str(Path(__file__).parent))
from forms import Part, PAPER, METAL, FABRIC, PAINT, WOOD, clear, output

def leaves():
    p=Part("Tickets")
    # The top sheet covers a 252 by 144 mm patch. The board overhangs on the
    # left so the drawing still aligns when the punched leaves lift.
    p.slab(-.011,.0021,0,.281,.0042,.152,'633e2e',PAPER,.004,.0009)
    p.slab(-.011,.0041,0,.279,.0014,.151,'785640',PAPER,.003,.0004)
    rng=Random(995)
    for i in range(23):
        dx=rng.uniform(-.0008,.0009)
        depth=rng.uniform(.1438,.1457)
        p.slab(-.008+dx,.0050+i*.00051,0,.268,.0005,depth,rng.choice(['b49c78','d5c8a4','c6b58e','cfbc8e']),PAPER,.0018,.00006,rng.uniform(-.006,.006),2)
    # Cloth tape on a battered spine. Two broken staples pierce the binding.
    p.slab(-.138,.0118,0,.024,.018,.147,'6c857e',FABRIC,.003,.0016)
    p.slab(-.141,.0208,0,.008,.0006,.1442,'60756c',FABRIC,.001,.0001)
    for i in range(83):
        p.box(-.135,.02142,-.071+i*.00171,.016,.00012,.00015,'7b9586',FABRIC)
    for k in [-1,1]:
        z=k*.049
        p.start((-.136,.02157,z),-.094*k)
        p.pipe([(-.003,-.008,-.008),(-.003,.0001,-.008),(.002,.001,.0),(.003,.0006,.009),(.003,-.007,.009)],.0006,'898575',METAL)
        for j in [-1,1]:
            p.rod((.003*j,-.00032,.008*j),(.003*j,.00006,.008*j),.00127,'34291e',PAPER)
    # Back cover folded and slipped beneath the writing pad.
    p.start((.004,.00012,.002),.04)
    p.slab(0,.001,0,.254,.002,.154,'894c39',PAPER,.0023,.00035)
    p.finish()

def pencil():
    p=Part("TwoB")
    p.start((-.009,.00446,.103),-.154)
    p.rod((-.083,0,0),(.018,0,0),.00458,'ca8b30',PAINT,6)
    for i in [-1,1]:
        p.rod((-.079,0,i*.00403),(.014,0,i*.00403),.00053,'924326',PAINT,5)
    p.rod((.018,0,0),(.032,0,0),.00458,'e2b079',WOOD,6,.00094)
    p.rod((.032,0,0),(.036,0,0),.00094,'242931',PAINT,8,.00009)
    p.rod((-.083,0,0),(-.055,0,0),.00471,'235946',PAINT,6)
    p.rod((-.057,0,0),(-.055,0,0),.00496,'c8a966',METAL,6)
    # A rubber strip placed around the pencil instead of a new eraser.
    p.rod((-.081,0,0),(-.073,0,0),.00503,'b67b52',FABRIC,8)
    for i in range(6):
        p.rod((-.081+i*.00144,0,0),(-.0805+i*.00144,0,0),.0053,'ddae72',FABRIC,8)
    p.start((.102,.0,.1),.196)
    p.slab(0,.0043,0,.031,.0086,.017,'bbc4ac',FABRIC,.0025,.0012)
    p.slab(-.005,.00446,0,.016,.0091,.0177,'bf5941',PAPER,.001,.00029)
    for i in [-1,1]:p.box(-.005+i*.005,.00956,0,.00071,.00032,.0165,'f8e6c1',PAPER)
    # Curls and fine graphite crumbs by the right thumb.
    rng=Random(203)
    p.start()
    for j in range(3):
        x=rng.uniform(.046,.076)
        z=rng.uniform(.09,.107)
        line=[(x+.0058*cos(i*.32),.0006+.00041*i,z+.0046*sin(i*.32)) for i in range(13)]
        p.pipe(line,.00075,'c8914d',WOOD,5)
        p.pipe([(x,y+.00062,z) for x,y,z in line],.00026,'935923',PAINT,5)
    for j in range(32):
        p.box(rng.uniform(.024,.097),.00019,rng.uniform(.082,.118),rng.uniform(.0006,.0026),.00038,rng.uniform(.00014,.00043),'393334',PAINT,rng.uniform(-1.,1.))
    p.finish()

if __name__=='__main__':
    clear()
    leaves()
    pencil()
    output("TicketBook07",(.023,.293,.154),(.0,.01,.012))
