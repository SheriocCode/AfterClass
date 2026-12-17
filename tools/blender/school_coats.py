"""The clothes drying behind the door in the factory apartment.

Each jacket swings from one hook. The green pocket and both cuffs use
the same local frame as the clothes rail in half_storey.gd. +Z is front.
"""
from math import cos, sin, pi, tau
from forms import Part, FABRIC, METAL, WOOD, V, linear
from seeds import oval

DYES = [
    ('50786f', '395951', 'd3cbb0', '2c403f', '81a093'),
    ('303951', '212e41', 'dad6c6', '19232f', '67768a')]
PIVOTS = [(6.813, 8.226, -.92), (7.196, 8.226, -.266)]
ANGLES = [-1.115, -.928]
STITCH = 'd4b680'


def surface(p, point, count, bands, seams, closed=True):
    """Rows run from the collar to the hem. Sew stripes in the same mesh."""
    vertices = []
    faces = {}
    stride = count if closed else count + 1
    for j in range(bands + 1):
        for i in range(stride):
            vertices.append(point(j, i))
        if j == 0:
            continue
        for i in range(count):
            a = (j - 1) * stride + i
            b = (j - 1) * stride + (i + 1) % stride
            faces.setdefault(seams(j - 1, i), []).append((a, a + stride, b + stride, b))
    if closed:
        faces[seams(0, 0)].append(tuple(range(count)))
        faces[seams(bands - 1, 0)].append(tuple(reversed(range(count * bands, count * (bands + 1)))))
    # Share normals at the boundary of a woven stripe.
    start = len(p.shades)
    p.add(vertices, [q for dye in faces for q in faces[dye]], next(iter(faces)), FABRIC, True)
    p.shades[start:] = [linear(dye) for dye in faces for _ in faces[dye]]


def rail(p):
    p.start()
    mid = V(PIVOTS[0])
    axis = (V(PIVOTS[1]) - mid).normalized()
    a, b = mid - axis * .582, V(PIVOTS[1]) + axis * .707
    # A bamboo pole hangs from two loops of wire knotted around ceiling hooks.
    p.rod(a, b, .016, '97734b', WOOD, 11, .014)
    for step in [.097, .419, .716, 1.015, 1.362, 1.708, 1.937]:
        q = a + axis * step
        p.rod(q, q + axis * .012, .017, '675332', WOOD)
        p.rod(q + axis * .003, q + axis * .009, .0174, 'be9a5a', WOOD)
    for q in [a + axis * .09, b - axis * .089]:
        x, y, z = q
        p.box(x, 8.847, z, .12, .058, .106, '57493d', WOOD)
        p.rod((x, 8.835, z), (x, 8.761, z), .007, '484539')
        p.pipe([(x - .016, 8.772, z), (x - .017, y + .075, z),
                (x - .026, y, z + .012), (x, y - .027, z),
                (x + .026, y, z - .012), (x + .017, y + .08, z),
                (x, 8.776, z)], .0042, '594e42', METAL, 5)
        for i in range(3):
            p.rod((x - .018, y + .071 + i * .008, z),
                  (x + .019, y + .071 + i * .008, z), .005, '805837', METAL)
    for q in [b - axis * .471, b - axis * .345, a + axis * .243]:
        # Unmatched washing pegs left on the pole.
        for s in [-1, 1]:
            p.box(q.x + .015 * s, q.y + .025, q.z, .014, .087, .019,
                  'a68554', WOOD, (0, 0, .057 * s))
        p.box(q.x, q.y + .028, q.z, .052, .011, .023, '4a5148', METAL)


def jacket(j):
    p = Part(['GreenJacket', 'BlueJacket'][j])
    p.start(rot=ANGLES[j])
    cloth, rib, tape, dark, thread = DYES[j]
    p.pipe([(.004, -.145, -.012), (0, -.032, 0)] +
           [(.001, .024 * sin(tau * t / 15), -.025 * cos(tau * t / 15))
            for t in range(-3, 9)], .0045, '695b49', METAL, 6)
    p.pipe([(-.192, -.234, -.012), (-.164, -.197, -.016), (-.038, -.137, -.018),
            (.034, -.134, -.018), (.166, -.196, -.016), (.193, -.224, -.012)],
           .014, '8f4d30', WOOD, 7)
    # Drop, half width, half thickness, front/back drift, fold depth.
    rows = [(.144,.079,.034,.0,.002), (.159,.142,.048,.0,.004),
            (.181,.192,.054,.0,.007), (.207,.219,.062,.003,.009),
            (.229,.221,.064,.003,.01), (.245,.222,.064,.004,.011),
            (.267,.223,.064,.004,.011), (.27,.222,.064,.004,.011),
            (.279,.22,.065,.003,.012), (.324,.218,.068,.003,.013),
            (.416,.21,.071,.007,.017), (.507,.205,.068,.009,.019),
            (.621,.215,.073,.015,.018), (.673,.214,.078,.016,.014),
            (.687,.217,.08,.013,.015), (.715,.203,.074,.009,.012),
            (.727,.19,.067,.008,.008), (.73,.188,.066,.008,.007),
            (.758,.185,.066,.009,.006), (.769,.187,.067,.01,.005),
            (.782,.185,.065,.011,.005)]
    def point(k, i):
        y, w, h, z, fold = rows[k]
        a = tau * i / 48
        x = sin(a)
        wave = sin(a * 7 + 2 * y + j) * .64 + sin(a * 11 - 4 * y + j) * .36
        b = .014 * y * sin(x * 5 + y * 2 + j) + .011 * x * (j * 2 - 1)
        return (w * x + .017 * (y - .3) * (1 - 2 * j),
                -y * (1 - j * .034) + b, z + cos(a) * (h + fold * wave))
    def seam(k, i):
        if k in [5, 6, 8] and (not j or k != 8):
            return tape
        if k in [4, 16] or k == 7 and not j:
            return dark
        if k >= 17:
            return thread if j and k == 18 else rib
        return cloth
    # Neck is recessed into the standing collar. A small unzipped triangle
    # shows the facing, with both collar tabs folded outwards.
    surface(p, point, 48, len(rows) - 1, seam)
    oval(p, (0, -.138, -.002), (.086, .017, .046), dark, FABRIC, n=19)
    for s in [-1, 1]:
        patch = [(.0, -.148, .06), (.061, -.143, .066), (.105, -.178, .058),
                 (.011, -.222, .073), (.0, -.233, .076)]
        def panel(pts, dye):
            seq = tuple(range(len(pts)))
            p.add([(x*s, y, z) for x,y,z in pts],
                  [seq if s < 0 else seq[::-1]], dye, FABRIC)
        panel(patch, dark)
        panel([(.0,-.145,.072),(.03,-.168,.078),(.002,-.238,.089)], tape)
        pts = [(.009,-.12,.048),(.076,-.104,.043),(.116,-.169,.067),
               (.077,-.207,.083),(.041,-.161,.079)]
        panel(pts, rib)
        p.pipe([(x*s, y, z) for x,y,z in pts + pts[:1]], .0037, thread, FABRIC, 6)
        p.pipe([(.082*s, -.112, .034), (.077*s, -.106, .0), (.066*s, -.109, -.043),
                (.0, -.108, -.049)], .023, rib, FABRIC)
        p.pipe([(.004*s, -.244, .09), (.037*s, -.172, .084), (.015*s, -.119, .051)],
               .003, tape, FABRIC, 5)
        # A slit slopes into each pocket. Match the seams to the folded body.
        slot = [(x*s,y + j*.02,z) for x,y,z in
                [(.157,-.49,.086),(.138,-.538,.09),(.112,-.606,.098),(.09,-.661,.103)]]
        # Facing is pressed flat against the cloth on one side of the zip.
        for a,b in zip(slot,slot[1:]):
            base = [a,b,(b[0],b[1],.029),(a[0],a[1],.029)]
            p.add(base,[(0,1,2,3) if s>0 else (3,2,1,0)],cloth,FABRIC)
        p.pipe(slot, .012, rib, FABRIC, 7)
        p.pipe([(x, y, z + .009) for x,y,z in slot], .0047, dark, FABRIC, 6)
        p.pipe([(x + s*.009,y,z+.01) for x,y,z in slot], .0034, thread, FABRIC, 5)
        for t in [slot[0], slot[-1]]:
            p.box(t[0], t[1], t[2]+.01, .027,.006,.006,thread,FABRIC,(0,0,-s*.314))
        sleeve(p, s, j)
    teeth = [V(point(i, 0)) for i in range(5, len(rows))]
    p.pipe([v + V((.0, .0, .006)) for v in teeth], .007, dark, FABRIC, 7)
    p.pipe([v + V((.0, .0, .013)) for v in teeth], .0026, 'acaa93', METAL, 5)
    tip = teeth[0] + V((.0, .0, .018))
    p.box(*tip, .017, .018, .009, '968576', METAL)
    p.rod(tip,tip + V((.012,-.032,.01)),.005,'c2b89b',METAL)
    if j:
        p.box(.104,-.294,.073,.061,.035,.006,'914334',FABRIC,(0,.13,-.092))
        for i in range(3):
            p.box(.086+i*.012,-.288,.08,.006,.006,.003,STITCH,FABRIC,(0,0,.72))
    else:
        for x,y,r in [(-.118,-.266,.026),(-.099,-.259,.012),(-.151,-.274,.006),
                      (-.134,-.248,.004),(-.093,-.282,.006),(-.114,-.291,.008)]:
            oval(p,(x,y,.059), (r,.686*r,.006), '273951', FABRIC,(0,-.19,.19),10,4,.13)
    p.finish(PIVOTS[j])


def sleeve(p,s,j):
    cloth, rib, tape, dark, thread = DYES[j]
    # Loose folds at the elbow, then the weight of the cuff pulls them in.
    rows = [(.174,.169,.025,.023,0),(.199,.192,.052,.052,0),
            (.235,.208,.062,.062,0),(.267,.214,.069,.068,-.004),
            (.325,.224,.068,.064,-.009),(.416,.241,.059,.057,-.013),
            (.461,.246,.061,.06,-.016),(.484,.247,.065,.064,-.011),
            (.497,.246,.056,.054,-.002),(.52,.247,.061,.057,.008),
            (.62,.255,.058,.054,.025),(.679,.258,.054,.056,.032),
            (.723,.255,.061,.058,.047),(.733,.253,.052,.052,.052),
            (.747,.248,.055,.054,.06),(.771,.244,.037,.038,.068),
            (.774,.244,.037,.036,.068),(.821,.238,.035,.033,.073),
            (.827,.238,.035,.033,.073)]
    def point(k, i):
        t,x,w,d,z = rows[k]
        a = tau*i/28 + s*.17
        wrinkle = .0036*cos(a*6 + t*12)
        hand = s*(x+.025*t*(j-.5)+.036*t*t*s)
        return (hand+(w+wrinkle)*sin(a),-t*(1.-j*.034)+s*.008*cos(11*t+2*a),
                z+.064*t*t*s+(d+wrinkle)*cos(a))
    def seam(k,i):
        if k>=15:
            return rib if k!=15 else dark
        if (i if s>0 else 27-i) in [2,3,5]:
            return tape
        if (i if s>0 else 27-i) == 4:
            return rib
        return cloth
    surface(p, point, 28, len(rows)-1, seam)
    for i in range(0,28,2):
        p.rod(point(16,i),point(17,i),.0013,cloth,FABRIC,4)

def darn(p, x, y, z, radius, dye, angle):
    # Five short patches of a different wool, uneven running stitch below.
    oval(p, (x,y,z), (radius,.0125,radius*.918), dye, FABRIC,
         (.126,0,angle), 10, 7, .016)
    for i in range(5):
        a = (i-2)*.49
        x0 = x + radius*sin(a)
        z0 = z + (radius+.0007)*cos(a)*.858
        p.rod((x0-.001, y-.009, z0), (x0+.001, y-.003, z0),
              .00084, '795c3f', FABRIC, 4)
        p.rod((x0-.001, y+.002, z0), (x0+.0007, y+.004, z0),
              .00071, 'd4bb82', FABRIC, 4)


def mended(p, side):
    wool = 'cbbd98'
    def row(x,y,z,r,h,d,dye):
        oval(p, (x,y,z), (r,h,d), dye, FABRIC,n=15,h=7,rough=.018)
    row(0,.068,-.002,.049,.062,.022,wool)
    row(0,.096,.001,.05,.035,.02,wool)
    for i in range(3):
        x=(i-1)*.021
        p.pipe([(x-.006,.102,.02-.0038*abs(i)),(x,.097,.021-.0038*abs(i)),
                (x+.006,.102,.02-.0038*abs(i))],.001,'af9874',FABRIC,5)
    for i, (x,y,k) in enumerate([(.034,.18,.145),(.011,.197,.004),
                                    (-.012,.184,-.086),(-.034,.165,-.199)]):
        # Flattened finger tubes. Tips curve away from the knuckles.
        a = .0127 if i<3 else .0117
        x *= side
        k *= side
        height = y-.105
        def finger(j, n):
            t = [0., .41, .58, .72, .97, 1.][j]
            w = a*[1.07,1.,1.02,.96,.872,.828][j]
            return (x + w*sin(-tau*n/10) + k*height*t,
                    .105 + height*t, .001 + w*cos(tau*n/10)-.011*t*t)
        surface(p,finger,10,5,lambda j, i:wool)
        for t in [.48,.534]:
            p.pipe([(x+k*height*t+a*sin(b),.105+height*t+.0017*cos(b),.001+a*cos(b)-.011*t*t)
                    for b in [-.956,-.4,0.,.4,.956]],.00066,'b19d77',FABRIC,4)
        darn(p,x+k*height,y,-.009,a*.969,['587365','ba8656','946043','577266'][i],k)
    oval(p,(.049*side,.077,-.006),(.017,.043,.017),wool,FABRIC,
         (.038,.0,-side*.623),11,7,.014)
    darn(p,.072*side,.108,-.007,.014,'975943',-.59*side)
    for j in range(3):
        p.pipe([(side*(x+j*.009),y,z) for x,y,z in
                [(.025,.06,.02),(.018,.072,.022),(.014,.088,.023),(.014,.101,.021)]],
               .0012, 'af9874', FABRIC, 5)
    # The green band turns over, exposing a red darn on the inside.
    p.rod((0,-.009,0),(0,.041,0),.035,'536c60',FABRIC,16,.036)
    for i in range(21):
        x = .035*sin(tau*i/21)
        z = .035*cos(tau*i/21)
        p.rod((x,-.008,z),(x,.036,z),.0022,'698174',FABRIC,5)
    for i,c in enumerate(['d9ca9b','904135','c8b992']):
        y = .018+.006*i
        p.rod((0,y,0),(0,y+.005,0),.0378,c,FABRIC,20)


def pair():
    p = Part('PocketGlove')
    # A bit of cuff peeping out of the wearer's left pocket.
    mended(p,1)
    p.finish(PIVOTS[0])
    p = Part('PocketLining')
    p.start(rot=ANGLES[0])
    # The pocket bulges over the fingertips.
    oval(p,(.071,-.593,.079),(.083,.093,.029),DYES[0][0],FABRIC,(.156,-.271,-.306),15,8)
    p.pipe([(.16,-.496,.093),(.136,-.548,.122),(.111,-.611,.123),(.09,-.66,.109)],
           .009,'3c6259',FABRIC)
    p.finish(PIVOTS[0])
    for name,side in [('PatchLeft',1),('PatchRight',-1)]:
        p = Part(name)
        mended(p,side)
        # Keep the other end off the bottom edge of the close shot.
        c = '3e524c' if side>0 else '303950'
        def point(j,n):
            d,w = [(0.,.04),(.04,.044),(.046,.054),(.061,.053),(.086,.062),
                   (.126,.059),(.207,.072),(.497,.084)][j]
            a = tau*n/20
            w += .0023*sin(7*a+13*d)
            return (-side*.37*d + w*sin(a),-d-.005,.066*d+w*cos(a))
        surface(p,point,20,7,lambda j,i:'222d32' if j==0 else c)
        p.finish((7.+side*.13,6.448,-.86))


def make(p):
    mitten = Part("MendedRight")
    mended(mitten,-1)
    mitten.finish((7.214,6.411,-.925))
    rail(p)
    for j in range(2):
        jacket(j)
    pair()
