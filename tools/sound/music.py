"""After Class / six short cues for an empty school and an FM listening test.
Run with Blender's Python and numpy. No MIDI files or recorded samples.
"""
from pathlib import Path
import wave
import numpy as np

RATE = 24000
TAU = np.pi * 2
ROOT = Path(__file__).resolve().parents[2]
DST = ROOT / 'assets' / 'music'
rng = np.random.default_rng(20220527)
def clock(n):
    return np.arange(n) / RATE

def colored(n, width):
    a = rng.standard_normal(n + width)
    c = np.cumsum(a)
    return (c[width:] - c[:-width]) / np.sqrt(width)

def felt(f, t, length, velocity):
    # Coupled strings at unison. Higher partials die with the hammer contact.
    stretch = .000053 + .000057 * (f / 470)**1.8
    decay = (f / 294.)**.41
    phase = TAU * f * (t + .00027 * (1 - np.exp(-t * 16)))
    y = np.zeros(len(t))
    for k, amount in enumerate([.97, .47, .24, .23, .126, .074, .032, .045, .019, .011, .009], 1):
        b = k * np.sqrt(1 + k * k * stretch)
        if f * b > 9400:break
        u = phase * b + .23 * k
        detune = t * TAU * (.17 + f * .00109) * b**.826
        pair = .74 * np.sin(u) + .26 * np.sin(u + detune)
        short = np.exp(-t * (decay * (.746 + k**1.75 * .242)))
        long = np.exp(-t * (decay * (.44 + .16 * k)))
        y += pair * amount * (.68 * short + .32 * long) * (1 - (1-velocity) * .034*k)
    # Loose hammers, bridge resonance and a short bloom in a neighbouring string.
    zing = np.sin(phase*3.005) + .55*np.sin(phase*5.011+.68)
    y += .069 * zing * np.exp(-t*3.4) * np.sin(15*t+.84)
    hammer = (.093 * colored(len(t), 5) + .265 * colored(len(t), 44))
    hammer += .146*np.sin(TAU*107*t) + .08*np.sin(TAU*711*t+.34)
    y += .025*colored(len(t), 22)*np.exp(-19.*t)
    y += .054 * np.sin(phase * 1.999 + 1.84) * np.exp(-t*1.13)
    y += .044 * np.sin(phase * 1.497 + .58) * np.exp(-t*.741)
    y = y * (1 - np.exp(-t * 296))**2 + hammer * np.exp(-t * 74)
    return y * np.exp(-np.maximum(t - length, 0) * 5.14)

def wire(f,t,length,velocity):
    y = np.zeros(len(t))
    for j,a in enumerate([.85, .32, .13, .046, .076, .021],1):
        ph = f*j*(1. + j*j*.00041) * (t + .00061*(1 - np.exp(-8.*t)))
        y += a*np.cos(TAU*ph)*np.exp(-t*(.78+j*j*.55))
    y += colored(len(t),5)*.184*np.exp(-t*82.)
    y *= 1. - np.exp(-t*554)
    return y*np.exp(-np.maximum(t-length, 0)*6.)

def air(f,t,length,velocity):
    # A slightly leaky melodica key.
    breath = colored(len(t),114)
    vibr = np.minimum(t * 1.7,1.) * (.00308*np.sin(30.44*t) + .00113*np.sin(27.1*t + 1))
    a = TAU * f / RATE * np.cumsum(1. + vibr - .013*np.exp(-17.*t) + .0022*breath)
    y = .59*np.sin(a) + .192*np.sin(2*a + .28) + .137*np.sin(a*3) + .023*np.sin(a*5)
    leak = .021 * colored(len(t),9) + .019*breath
    y = (y + leak)*(1. + .026*breath + .091*np.sin(5.14*t))*np.minimum(1.,t/.118)**1.5
    return y*np.exp(-np.maximum(t-length,0)*10.)*np.exp(-.195*t)

def glass(f,t,length,velocity):
    ph = TAU*f*t
    y = .54*np.sin(ph) + .28*np.sin(ph*2.004) + .16*np.sin(ph*3.986) + .13*np.sin(ph*.994)
    y += .27*np.sin(ph*1.4984)+.031*colored(len(t),151)
    y *= (1-np.exp(-t*2.3))**2 * (.87+.19*np.cos(t*4.17))
    return y*np.exp(-np.maximum(t-length,0)*1.96)

def square(f,t,length,velocity):
    # Worn public-address horn, two paths across the yard.
    ph = TAU*f*(t+.00038*np.sin(9.*t)) + np.sin(t *3.)*.83
    y = (.52*np.sin(ph) + .28*np.sin(ph*2) + .17*np.sin(ph*3) + .17*np.sin(ph*.9799))
    y *= np.minimum(1.,t*29.) * np.exp(-1.9*t)
    return np.tanh(y*1.72)*np.exp(-np.maximum(t-length,0)*15.)

class Score:
    def __init__(self, name,bpm,beats,space=.27,shiver=.4):
        self.name=name
        self.dt=60./bpm
        self.space=space
        self.shiver=shiver
        self.n=int(RATE * (beats*self.dt + 3.65))
        self.stereo=np.zeros((self.n,2))

    def at(self,b):
        return self.dt*b + .038*np.sin(.64*b) + .026*np.sin(1.61*b+.31) + .29
    def put(self,when,y,level,pan):
        n=int(when*RATE)
        m=min(self.n-n,len(y))
        if m<2: return
        self.stereo[n:n+m,:] += y[:m,None] * level * np.sqrt([.5-pan*.5,.5+pan*.5])
    def note(self,beat,midi,duration=2,volume=1.,voice=felt,pan=0.,backwards=False):
        f=440.*2**((midi-69)/12.)
        length=duration*self.dt
        t=clock(int((length+(2.42 if voice==glass else 1.28))*RATE))
        y=voice(f,t,length,volume)
        y*=np.minimum(1.,t*120)*np.minimum(1.,(t[-1]-t)*9.)
        if backwards:y=y[::-1]
        self.put(self.at(beat)+rng.uniform(-.018,.019),y,volume*rng.uniform(.95,1.03),pan)
    def line(self,events,level=1.,voice=felt,pan=.16,offset=0,transpose=0):
        for b,n,*tail in events:
            duration,level2=(tail+[1.,1.])[:2]
            self.note(b+offset,n+transpose,duration,level*level2,voice,pan+rng.uniform(-.08,.08))
    def pedal(self,b,notes,duration=3.56,volume=.32,voice=felt):
        for i,n in enumerate(notes):
            self.note(b+.052*i,n,duration-.052*i,volume*(1. if not i else .693),voice,-.42+i*.131)
    def hall(self,mono):
        out=[]
        for side in range(2):
            n=int(RATE*2.57)
            t=clock(n)
            kernel=(colored(n,12)*.57+colored(n,4)*.4+.09*colored(n,2))*np.exp(-t*3.26)
            kernel[:923+side*96]=0.
            kernel*=.454/np.linalg.norm(kernel)
            for f,a in zip([.0193,.031,.063,.117,.191,.326,.479],[.31,.27,.23,.18,.129,.075,.051]):
                kernel[round(RATE*(f+rng.uniform(.001,.014)))]+=a
            m=1<<(self.n+n-1).bit_length()
            out.append(np.fft.irfft(np.fft.rfft(mono,m)*np.fft.rfft(kernel,m),m)[:self.n])
        return np.stack(out,axis=1)
    def write(self):
        y=self.stereo
        y+=self.hall(np.mean(y,axis=1))*self.space
        a=np.arange(self.n)
        t=a/RATE
        # One tape transport, common to both tracks. Never independent pitch jitter.
        drift=RATE*self.shiver*(.00076*np.sin(2.397*t) + .000094*np.sin(12.13*t) + .000026*np.sin(47.1*t+.6))
        for j in range(2):
            y[:,j]=np.interp(a+drift,a,y[:,j])
        edge=np.minimum(1.,t*6.)*np.minimum(1.,(t[-1]-t)*.414)**2
        y*=edge[:,None]
        # Gentle saturation of key transients; target -20.5 dB rms, 3 dB true-peak headroom.
        y=np.tanh(y*.15/np.mean(y*y)**.5)*.686
        path=DST/(self.name+'.wav')
        with wave.open(str(path),'wb') as p:
            p.setparams((2,2,RATE,0,'NONE','NONE'))
            p.writeframes(np.round(y * 32767).astype('<i2').tobytes())
        print(self.name,round(t[-1],2),'s  RMS',round(10*np.log10(np.mean(y*y)),2),'peak', round(np.max(abs(y)),4))

# 下班车。前五拍是车厢报站的三个音。归程没有第一个和弦的根音。
def terminus():
    s=Score("Terminus",68,56,.476,.58)
    s.line([(0,74,1.85,.72),(.92,69,.86,.51),(2,71,3.46,.73),(5.5,64,2.7,.46)],voice=felt)
    for b,ch in [(3,[43,50,59]),(8,[40,47,55]),(12,[36,43,50,59]),(16,[38,45,55]),(20,[43,50,59]),(24,[35,42,50]),(28,[36,43,52]),(32,[45,52,59]),(36,[38,45,52]),(40,[40,47,55]),(44,[36,43,50]),(48,[38,45,54])]:
        s.pedal(b,ch,4.23,.4)
    s.line([(8.03,67,1.63),(9.68,69,.52,.8),(10.21,71,1.77),(12.05,66,3.32),(15.63,64,.56,.49),(16.2,62,3.78),
        (20.04,74,2.67),(21.5,69,.72,.66),(22.17,71,2.66,.85),(25.42,66,1.6,.64),(27.33,67,.71,.56),
        (28.06,64,3.8),(30.86,62,1.7,.74),(32.14,60,3.7),(33.64,62,2.84,.54),
        (35.93,64,1.88,.74),(38.11,66,1.89,.81),(40.02,67,4.1), (44.11,71,1.43,.66),(45.58,69,2.08,.47),
        (47.94,62,3.,.61),(51.77,59,3.05,.64),(52.11,62,4.,.46),(52.48,69,2.,.38)],.699)
    s.line([(5,55,2.8),(10.51,59,1.54),(12,55,2.8),(14.67,54,1.81),(22,62,2.17),(25,59,3.52),(30,55,2.3),(33,57,2.),(35.23,55,2.97),(38.07,54,2.32),(40.4,52,3.),(44.04,55,3.),(48,57,3.)],.185,air,-.37)
    s.line([(3,31,4),(27.87,36,4.11),(36,38,3.1),(40,40,3.18),(51.67,50,2.52)],.12,glass,.45)
    s.write()

# 两个瓶盖。答句比问句短半拍，像球打到不同的半边桌。
def soda():
    s=Score("TwoCaps",98,64,.24,.17)
    for b,ch in [(0,[43,50,59,62]),(4,[40,47,55,62]),(8,[36,43,52,59]),(12,[38,45,54,64]),(16,[43,50,59,64]),(20,[35,42,50,57]),(24,[36,43,52,59]),(28,[38,45,55,59]),(32,[40,47,55,62]),(36,[45,52,55,60]),(40,[36,43,52,59]),(44,[38,45,54,62]),(48,[43,50,59,62]),(52,[40,47,55,62]),(56,[36,43,52,59]),(60,[43,50,57,62])]:
        s.note(b,ch[0],2.5,.414,wire,-.17)
        for j,k in enumerate([1,2,3,2,1]):
            s.note(b+[.7,1.,1.63,2.674,3.21][j],ch[k],1.1,.257+.018*j,wire,-.4)
    call=[(1.44,62,.55,.691),(2.12,67,1.2),(3.52,69,.5),(4.,71,2.2),(6.75,69,.432,.612),(7.35,67,.476,.7),(8.,64,2.34),(10.51,67,.72),(11.5,64,.49),(12.21,62,2.61,.786)]
    s.line(call,.85)
    s.line([(16,74,1.18),(17.52,69,.498),(18.08,71,1.94),(20.5,66,.433,.78),(21.081,67,1.03),(22.45,62,.55,.721),(23.57,64,1.62),(25.5,67,1.59),(27.19,69,1.35),(29.04,66,2.)],.62,air)
    s.line([(32,64,2.4),(34.,59,1.42,.59),(35.61,62,1.34),(37.,64,2.34),(40,67,2.6),(42.46,64,1.32),(44.13,66,1.4),(46.6,69,1.26)],.831)
    s.line(call,.57,air,.17,48)
    s.line([(16,62,3),(20,59,3),(24,55,3),(28,57,3),(47,62,2.7),(48,67,2.8),(54,59,2.1),(56,52,2.25),(60,47,2.17)],.22)
    s.write()

# 谁的自行车。起脚要早一点，后座的旋律才会跟上来。
def backseat():
    s=Score("Backseat",83,60,.33,.43)
    for b,ch in enumerate([[38,45,54],[33,40,52],[35,42,50],[31,38,47],[40,47,55],[33,40,49],[38,45,52],[42,49,57],[43,50,59],[38,45,54],[40,47,59],[33,40,50],[35,42,54],[42,49,57],[43,50,59],[40,47,55],[38,45,52],[33,40,50],[43,50,59],[38,45,54]]):
        s.note(b*3,ch[0],2.85,.39,felt,-.36)
        s.line([(b*3+.63,ch[1],2.2),(b*3+1.54,ch[2],1.38),(b*3+2.47,ch[1],1.44,.513)],.28,wire,-.185)
    a=[(2.49,62,.58),(3.1,64,1.1),(4.63,66,.49),(5.09,69,2.28),(7.52,71,.487),(8.07,69,2.42),
       (10.,66,.79),(11.05,64,.989),(12.12,62,2.348),(15.,61,2.816),(18.23,62,2.67,.67)]
    s.line(a,.675)
    s.line([(22.51,69,.48),(23.23,71,.66),(24.17,74,2.14),(26.65,71,.58),(27.5,69,1.68),(29.46,66,.62),(30.22,67,2.),(32.66,66,.48),(33.27,62,1.24),(34.68,64,1.071),(36.12,66,2.1)],.543,air)
    s.line(a,.477,air,.235,36)
    s.line([(32.01,59,2.2),(35.72,57,2.37),(39.13,54,2.42),(42.46,50,2.56),(45.3,55,2.41),(49.1,57,2.07),(52,55,1.69),(54.03,59,3.),(57.,57,2.512),(57.625,64,2.),(58.1,66,2.)],.46)
    s.write()

# 无人缺席。避免持续铺满，给实际的脚步与钥匙声留出位置。
def vacant():
    s=Score("Vacant",60,44,.546,1.91)
    for b,notes in [(0,[31,38.091]),(7,[32,38.11]),(15,[31,37.92]),(21,[28,35.32]),(26,[27,34]),(35,[31,38.04])]:
        s.pedal(b,notes,5.17,.27,glass)
    for b,pan,n in [(1,-.54,74),(3,.48,69),(5,-.39,70.17),(7,.27,70.11),(16,.18,62),(17.9,-.32,57),(19.73,.42,58.1),(29,-.51,74),(31,.16,73.1),(34,.58,72),(37,-.35,71)]:
        s.note(b,n,.84,.086,square,pan)
        s.note(b+.15,n-12,.964,.136,felt,-pan,True)
    for b,n in [(4.5,50),(8,53),(9.81,45.11),(13,43),(19.19,42),(23,37),(27.12,45),(30,43),(32.9,42),(38,50),(42,38)]:
        s.note(b,n,2.7,.19,glass,.13)
    for b in [6.1,6.69,7.24,7.82,12.84,13.39,24.,24.56,25.12,25.68,26.24,28,28.54,29.1,29.67,30.24,30.8,31.36,38.1,38.67]:
        t=clock(RATE)
        y=(.28*colored(len(t),98)+.53*np.sin(TAU*t*(66.-79.*t)))*np.exp(-17.*t)*np.minimum(1.,t*115.)
        s.put(b,y,.31,rng.uniform(-.61,.61))
    s.write()

# 撕下来的一页。中段的空白刻意保留。
def winter():
    s=Score("FirstSnow",58,37,.53,.69)
    s.line([(0,55,3.36),(2.14,62,1.17),(3.67,64,1.77),(5.56,59,2.68),
            (9.,57,2.15),(11.,55,1.41),(12.69,54,1.78),(15.36,50,3.92),
            (21,55,2.46),(23.16,62,1.47),(24.69,64,2.52),(27.68,67,1.73),
            (29,62,2.),(31.08,59,2.83),(34.,62,2.7,.614)],.672)
    for b,ch in [(0,[43,50]),(4,[40,47]),(9,[38,47]),(13,[35,42]),(16,[38,45]),(21,[36,43]),(25,[40,47]),(29,[38,45]),(32,[43,50])]:
        s.pedal(b,ch,3.6,.389)
    s.line([(5.,67,3.),(10.,66,3.),(15.1,62,1.72),(21,64,3.56),(26,59,2.),(30,57,3.2),(34.,55,1.)],.123,glass,-.59)
    s.write()

# 放学以后。毕业照的快门在前，空出来的第一小节归蝉声。
def still_here():
    s=Score("OpenGate",72,72,.389,.312)
    for b,ch in enumerate([[36,43,52,59],[38,45,55,62],[35,42,50,57],[40,47,55,62],[45,52,55,60],[38,45,54,64],[43,50,59,62],[43,50,57,64],
                            [36,43,50,59],[38,45,54,62],[35,42,50,57],[40,47,55,59],[36,43,52,59],[38,45,55,62],[43,50,59,62],[36,43,52,59],[43,50,59,62]]):
        j=b*4+4
        s.note(j,ch[0],3.58,.446,felt,-.3)
        s.note(j+.497,ch[1],2.8,.344,felt,-.32)
        s.note(j+.936,ch[2],2.4,.328,felt,-.3)
        s.note(j+1.54,ch[3],2.17,.266,felt,-.27)
        if 5<b<15:
            s.note(j+2.42,ch[1],1.41,.21,wire,.5)
            s.note(j+3.18,ch[2],1.34,.282,wire,.517)
    a=[(3.47,62,.56,.65),(4.1,64,2.54),(6.73,67,.43,.73),(7.37,71,.72,.81),(8.18,69,2.21),(10.58,67,.58,.66),(11.57,66,1.643),(13.51,62,1.44),(15.67,64,3.514),
        (19.39,62,.517,.693),(20.03,60,1.427),(21.68,62,.46),(22.15,64,2.041),(24.66,66,2.041),(26.7,69,1.36),(28.21,67,3.63)]
    s.line(a,.814)
    s.line(a,.579,air,.24,32)
    s.line([(28,59,3.88),(32,57,2.),(34.44,62,1.64),(36.,64,2.56),(39.,59,.872),(40.,62,1.46),(42.,57,1.78),(44.,54,2.21),(46.53,59,1.116),(48.07,55,3.),(52.173,52,2.87),(55.54,55,1.774),(57.5,54,2.87)],.48)
    s.line([(27.31,43,3.36),(35.76,48,3.36),(40,50,2.47),(46.,47,3.1),(51.56,48,3.42),(55.74,50,3.3),(60.,43,3.)],.166,glass,-.54)
    s.line([(62.61,74,1.842),(64.,69,1.64,.819),(65.43,71,2.18),(67.58,62,1.43,.635),(68.33,67,4.01,.714)],.653)
    s.write()

if __name__=='__main__':
    for song in [terminus,soda,backseat,vacant,winter,still_here]:
        song()
