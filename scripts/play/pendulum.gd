extends RefCounted
# The two bobs are always let go from the same side. Long beat = less
# angular speed. Position, sound and the chalk traces use this one clock.
const HEIGHT=1.324
const BAR=.247
const SLOTS=7
const MIDDLE=3
const STEP=.02466666667
const TIMES=[-15,0,15]
const FACE=["十一点三刻","十二点整","十二点一刻"]
const DIAL=["11:45","12:00","12:15"]
const SEAT=["留一筷子","两扇窗","两个吃慢的"]
const WORDS=["赶在换班前，爸能过来端一碗。","两扇窗一开，我妈在那头，我爷在这头。","等摊散了，就剩咱俩。面可就坨了。"]
const SWINGS=5

static func length_m(slot):
	return BAR+STEP*(slot-MIDDLE)

static func omega(slot):
	return sqrt(9.80665/length_m(slot))

static func sweep(t,slot):
	return .306*cos(t*omega(slot))

static func passed(t,slot):
	return maxi(0,floori((omega(slot)*t+PI*.5)/PI))

static func enough(t,slot):
	return passed(t,MIDDLE)>=SWINGS and passed(t,slot)>=SWINGS

static func compare_beats(slot):
	return int(signf(omega(slot)-omega(MIDDLE)))

static func index(r):
	return TIMES.find(r.get("watch_time",99))

static func valid(r):
	if not r.has("watch_time"):return true
	return r.watch_time is int and r.watch_time in TIMES
