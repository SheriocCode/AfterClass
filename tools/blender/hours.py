"""The dented wind-up clock. Positive Z faces the player. Origin below the feet."""
from forms import *
from seeds import oval
from north_window import lathe

def wind_up(p,at,turn=0,minutes=870):
    p.start(at,turn)
    oak,face,body,rim,printc="876743","e4d5b0","9c4638","a77f51","3e352e"
    y=.146
    # The minute hand is real geometry. The faded red hand points at 4:30 in both years.
    def disk(z0,z1,r,c,kind=METAL):
        p.rod((0,y,z0),(0,y,z1),r,c,kind,32)
    disk(-.055,.035,.119,body)
    disk(-.05,-.042,.12,oak)
    disk(.035,.047,.118,rim)
    disk(.047,.049,.108,printc)
    disk(.049,.05,.101,face,PAPER)
    for j in range(60):
        major=j%5==0
        a=j*tau/60.
        lo=.077 if major else .092
        p.rod((lo*sin(a),y+lo*cos(a),.051),(.097*sin(a),y+.097*cos(a),.051),
              .0033 if major else .00076,printc,PAINT,5)
        if j%15==0:p.rod((.064*sin(a),y+.064*cos(a),.051),(.064*sin(a),y+.064*cos(a),.053),.004,rim,PAINT)
    for v,a,z,r,c in [(.089,4.5/12.,.053,.00184,"b1422e"),(.083,minutes/60.,.056,.0028,printc),(.061,minutes/720.,.06,.004,printc)]:
        p.rod((-.013*sin(a*tau),y-.013*cos(a*tau),z),(v*sin(a*tau),y+v*cos(a*tau),z),r,c,METAL,7,.001)
    disk(.058,.068,.008,rim)
    p.slab(0,.073,.051,.037,.008,.002,"996139",PAPER,.002,.0005)
    for side in [-1,1]:
        x=side*.073
        p.rod((x,.006,.016),(x*.69,.076,.0),.007,rim,METAL,8,.011)
        p.rod((x,.002,.016),(x,.011,.016),.013,printc,METAL,8)
        p.rod((x*.64,.235,0),(x,.308,0),.005,oak)
        oval(p,(x,.282,0),(.059,.031,.051),body,METAL,(0,0,-side*.41),16,6)
        p.rod((x*.17,.289,.022),(x*1.62,.244,.022),.005,rim,METAL)
    p.rod((0,.238,0),(0,.303,0),.005,printc)
    p.box(.004,.276,.003,.036,.015,.016,rim,METAL)
    p.pipe([(.054*cos(pi*t/12),.298+.043*sin(pi*t/12),-.011) for t in range(13)],.004,oak,METAL,5)
    p.start()
