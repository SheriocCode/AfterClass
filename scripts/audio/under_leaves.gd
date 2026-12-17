extends RefCounted
# Cloth, the two pits on a slab, drops hitting enamel and the repaired chime.
const Notes=preload("res://scripts/audio/banister.gd")

static func bank(snd):
	if snd.bank.has("apron"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=58731
	for k in ["apron","kernel","mug_drip","old_chime"]:
		var data=PackedByteArray()
		var span=1.617 if k=="old_chime" else .536
		var n=roundi(Notes.RATE*span)
		data.resize(n*2)
		var low=.0
		var body=.0
		for j in n:
			var t=j/float(Notes.RATE)
			var a=t*TAU
			var noise=rng.randf_range(-1.,1.)
			low+=.244*(noise-low)
			body+=.061*(low-body)
			var s=.0
			match k:
				"apron":
					s=(.629*sin((116.-t*338.)*a)+.176*sin(a*194.3))*exp(-29.*t)
					s+=.68*body*exp(-13.*t)+.193*low*exp(-16.*absf(t-.102))
				"kernel":
					s=(.445*sin(a*1473.)+.237*sin(a*2730.)+.437*noise)*exp(-148.*t)
					s+=(.347*sin(a*636.)+.271*sin(a*737.))*exp(-51.*t)
					if t>.052:s+=.111*(noise+sin(a*1787.))*exp(-92.*(t-.052))
				"mug_drip":
					s=(.576*sin(a*(572.+3049.*t))+.267*low)*exp(-54.*t)
					s+=(.232*sin(a*1109.)+.137*sin(a*2435.))*exp(-11.*t)
				"old_chime":
					for i in 4:
						var q=t-[.0,.121,.176,.417][i]
						if q<.0:continue
						var u=q*TAU*[976.,1106.,735.,1099.][i]
						var wood=.4*sin(u)+.117*sin(u*2.756)+.074*sin(u*4.42)
						s+=wood*(1.-.172*i)*exp(-4.631*q)*smoothstep(.0,.004,q)
			s*=smoothstep(.0,.00086,t)*(1.-smoothstep(span*.79,span-.002,t))
			data.encode_s16(j*2,clampi(roundi(s*28176.),-32766,32766))
		snd.bank[k]=Notes.wave(data)
