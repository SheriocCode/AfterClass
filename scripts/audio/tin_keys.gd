extends RefCounted
# A tiny two-voice instrument. Each pitched voice is resampled from one struck
# tine. Replay stores a sequence of steps, never audio or key events.
const RATE=22050
const CALL=[0,4,7,9,-1,7,4,-1]
const ANSWER=[2,4,2,-1,0,-1,7,0]
const SCALE=[0,2,4,5,7,9,11,12]
const NAMES=["1","1#","2","2#","3","4","4#","5","5#","6","6#","7","高1"]
const PERIOD=.346
var tape=[]
var slot=-1
var left=0.
var echo=false

static func valid(r):
	if not r.has("duet"):return true
	if not r.duet is Array or r.duet.size()!=8:return false
	for n in r.duet:
		if not n is int or n< -1 or n>12:return false
	return true

static func voice(distant=false):
	var count=int(RATE*1.695)
	var raw=PackedByteArray()
	raw.resize(count*2)
	for i in count:
		var sec=i/float(RATE)
		var x=TAU*293.665*sec+.107*sin(32.51*sec)
		var strike=sin(x)*.553+sin(x*2.004+.15)*.121+sin(2.996*x)*.056
		var ping=sin(x*3.977+.3)*.158*exp(-sec*11.)+.112*sin(x*6.6)*exp(-sec*53.)
		var soft=sin(x)*.329+.217*sin(x*1.0026)+.13*sin(x*2.012+.04)
		var sample=lerpf(strike+ping,soft,.82 if distant else .051)
		var env=minf(1.,sec*126.)*exp(-sec*(2.49 if distant else 3.86))*minf(1.,(count-i)/1600.)
		raw.encode_s16(i*2,int(30301.*sample*env))
	var wave=AudioStreamWAV.new()
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate=RATE
	wave.data=raw
	return wave

static func load_keys(g):
	if g.snd.bank.has("tine"):return
	g.snd.bank.tine=voice()
	g.snd.bank.rerecord=voice(true)

static func strike(g,n,song=false,db=-9.3):
	if n<0:return
	load_keys(g)
	g.snd.fx("rerecord" if song else "tine",db,pow(2.,n/12.))

func play(g,notes,older=false):
	load_keys(g)
	tape=notes.duplicate()
	left=.093
	slot=-1
	echo=older

func stop():
	tape=[]
	slot=-1

func tick(g,dt):
	if tape.is_empty():return -1
	left-=dt
	if left>0:return -1
	left+=PERIOD
	slot+=1
	if slot>=tape.size():
		stop()
		return -1
	var n=tape[slot]
	if slot%4==0:
		# A quiet bass through the left speaker.
		strike(g,12 if slot in [0,12] else 7,true,-25.)
		g.snd.fx("rerecord",-18.6,.5 if slot in [0,12] else .37458)
	strike(g,n,echo or slot<8)
	return n
