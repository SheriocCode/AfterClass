extends RefCounted
# Three struck vessels. Modes and decay belong to the object. Repeating
# a note never changes the music cue or restarts the rain bed.
const KEYS=["rain_red","rain_white","rain_blue"]
static func prepare(s):
	if s.bank.has(KEYS[0]):return
	var dice=RandomNumberGenerator.new()
	dice.seed=62802
	for j in 3:
		var note=AudioStreamWAV.new()
		var rate=24000
		note.mix_rate=rate
		note.format=AudioStreamWAV.FORMAT_16_BITS
		var hz=[298.,447.,598.][j]
		var release=[6.7,4.24,9.8][j]
		var count=roundi(rate*.977)
		var bytes=PackedByteArray()
		bytes.resize(2*count)
		var last=.0
		for i in count:
			var t=float(i)/rate
			last=last*.268+dice.randf_range(-.65,.65)
			var bell=t*TAU*hz
			var water=TAU*(hz*.9*t+155.*t*t)
			var ring=.407*sin(bell)+.186*sin(bell*1.012)+.215*sin(bell*2.635)*exp(-t*6.)
			ring+=.137*sin(bell*4.472)*exp(-t*21.)+.293*sin(water)*exp(-t*24.)+.337*last*exp(-t*144.)
			var fade=minf(1.,i/43.)*minf(1.,(count-1-i)/431.)
			bytes.encode_s16(i*2,int(28700.*clampf(ring,-1.,1.)*exp(-t*release)*fade))
		note.data=bytes
		s.bank[KEYS[j]]=note

static func strike(s,n,db=-11.):
	prepare(s)
	s.fx(KEYS[n],db,1.)
