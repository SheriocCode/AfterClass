extends RefCounted
# Motor windings and the one loose screw. The click is triggered by
# angular distance, so switching the fan off lets the last turn coast.
static func prepare(s):
	var dice=RandomNumberGenerator.new()
	dice.seed=370
	var air=.0
	var hiss=.0
	for bearing in [true,false]:
		var count=int(s.RATE*(.24 if bearing else 3.))
		var b=PackedByteArray()
		b.resize(count*2)
		for i in count:
			var t=i/float(s.RATE)
			var w=t*TAU
			var v=.0
			var n=dice.randf_range(-1.,1.)
			air=lerpf(air,n,.061)
			hiss=lerpf(hiss,air,.027)
			if bearing:
				for touch in [0.,.032]:
					var hit=t-touch
					if hit>=.0:
						var ring=.36*sin(568.*w)+.21*sin(729.*w)+.094*sin(1179.*w)
						v+=(ring*exp(-42.*hit)+.88*air*exp(-90.*hit))*(.3 if touch else 1.)
			else:
				var wind=.88+.12*cos(2.*w)
				v=wind*(.96*hiss+.33*air+.068*sin(w*99.)+.086*sin(w*50.))
			b.encode_s16(i*2,int(clampf(v,-.986,.986)*32767.))
		var clip=AudioStreamWAV.new()
		clip.mix_rate=s.RATE
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.data=b
		if not bearing:
			clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
			clip.loop_end=count
		s.bank["bearing" if bearing else "fan_spin"]=clip
