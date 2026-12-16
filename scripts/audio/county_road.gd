extends RefCounted
# The handle slips twice before the old three-wheeler catches. Keep that
# transient out of the loop so the engine can idle and accelerate.
const HZ=22050
const SOUNDS={"flywheel":1.438,"putput":2.4,"bedslap":.284,"wuff":.546,"soap":.137,"whiff":.315}

static func warm(snd):
	if snd.bank.has("putput"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=20010727
	for key in SOUNDS:
		var stream=AudioStreamWAV.new()
		var count=int(HZ*SOUNDS[key])
		var raw=PackedByteArray()
		raw.resize(count*2)
		var lo=.0
		var mid=.0
		var deep=.0
		var phase=.0
		var size=.0
		var brassy=.0
		for i in count:
			var t=i/float(HZ)
			var a=rng.randf_range(-1.,1.)
			lo+=.074*(a-lo)
			mid+=.427*(a-mid)
			deep+=.029*(lo-deep)
			var x=.0
			match key:
				"putput":
					# Nineteen uneven strokes. Exact integer cycles at the join.
					var h=TAU*i/count
					var beat=h*19.+.043*sin(h*4.)
					var dt=fposmod(beat,TAU)
					var pressure=exp(-.863*dt)
					var wobble=.9+.088*sin(h*5.)+.052*sin(h*13.)
					var tone=.243*sin(beat*6.+.158*sin(dt))+.127*sin(beat*11.-.263*cos(dt))+.091*cos(beat*16.+.287*cos(dt))
					var exhaust=pressure*(.234*sin(beat*9.)+.157*sin(beat*20.)+lo*1.12+.18*(mid-lo))
					x=(.41+.39*pressure)*tone*wobble+exhaust+deep*.86+.029*sin(beat*31.)
				"flywheel":
					var stroke=fposmod(t,.487)
					var kick=exp(-18.75*stroke)
					x=kick*(.173*sin(t*2954.)+.152*sin(t*3569.8)+mid*.73)
					if stroke>.167:
						var skid=sin(PI*clampf((stroke-.167)/.301,.0,1.))
						x+=skid*(.083*sin(t*813.4+sin(t*11.66)*18.)+lo*.983+.198*(mid-lo))
					if t>.929:
						var b=t-.929
						phase+=TAU*(4.1+b*7.17)/HZ
						x+=(.6+.4*sin(phase))*(.177*sin(8.*phase)+.156*sin(19.*phase)+.73*lo)
				"bedslap":
					x=exp(-24.*t)*(.337*sin(t*827.)+.414*lo+.19*sin(t*597.)+.184*sin(t*1507.))
					if t>.039:
						x+=exp(-18.*(t-.039))*(mid*.425+.15*sin(t*2396.)+.113*sin(t*3147.))
				"wuff":
					var b=t-.306 if t>.306 else t
					var rise=smoothstep(.0,.043,b)
					var amp=rise*(1.-smoothstep(.055,.239,b))
					var hz=176.+112.*rise-126.*smoothstep(.062,.216,b)+24.*lo
					phase+=TAU*hz/HZ
					var pulse=.44*sin(phase)+.21*sin(phase*2.09)+.13*sin(phase*3.22)
					x=amp*(pulse*(.62+.35*sin(t*94.))+.517*lo+mid*.119)
					if t>.306:x*=.626
				"soap":
					phase+=TAU*(326.+694.*smoothstep(.0,.036,t))/HZ
					x=(sin(phase)*.556+.118*sin(phase*2.)+.224*mid)*exp(-39.*t)
				"whiff":
					size=sin(PI*i/count)
					brassy+=.328*(mid-lo-brassy)
					x=size*size*(.894*lo+.589*brassy+.152*mid)
			var edge=1. if key=="putput" else minf(1.,minf(t,SOUNDS[key]-t)*249.)
			raw.encode_s16(i*2,roundi(32760.*clampf(x*edge,-1.,1.)))
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=HZ
		stream.data=raw
		if key=="putput":
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			stream.loop_end=count
		snd.bank[key]=stream
