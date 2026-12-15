extends RefCounted
# Fixed-step glider. x is the cross-field coordinate and z is negative downwind.
# The folds adjust sink and bank, wind is a function of place, not frame rate.
const TRAIL=35
const FAR=102.
const OUTCOMES=["grass","seat","water","north","train"]
const NAMES={"grass":"塑胶跑道","seat":"第三排","water":"水塔","north":"北墙外","train":"绿皮车"}
var p:=Vector3.ZERO
var v:=Vector3.ZERO
var bank=0.
var age=0.
var wind=0.
var trim=0.
var out=""
var compass=0
var path=[]
var guide:=Vector3.ZERO
var close_by=0.
var together=false
var landed=0.
var arrival=Vector3.ZERO
var coast=[]
var elapsed=0.
var duration=0.
var destination=""
var cleared=false

func reset(fold):
	p=Vector3(.12,6.126,.054)
	v=Vector3(fold*.71,1.73,-7.41)
	age=0.
	trim=fold
	out=""
	compass=0
	bank=0.
	path=[]
	landed=0.
	arrival=Vector3.ZERO
	coast.clear()
	elapsed=0.
	duration=0.
	destination=""
	cleared=false
	together=false
	close_by=0.
	guide=Vector3(-.713,6.219,-.13)

func advance(dt,lean,rise,follow):
	if out!="":
		landed+=dt
		return
	if not coast.is_empty():
		glide_in(dt)
		return
	var d=-p.z
	age+=dt
	# The other plane passes first. Its two banking turns are a way through
	# the rising air near the turf and again near the north end of the track.
	var lead=clampf(.08+d*.34,.08,3.12)
	var where=Vector3(-1.47-2.53*sin(d*.132)+1.194*sin(d*.287),6.49+.237*d+.73*sin(d*.138),-d-lead-.91)
	if d<6.:where.y=6.216+d*.272
	guide=guide.lerp(where,1.-exp(-dt*7.))
	var command=clampf(lean,-1.,1.)
	var draft=clampf(rise,-1.,1.)
	if follow:
		command=clampf((guide.x+1.455-p.x-v.x*.447)*.711,-1.,1.)
		draft=clampf((guide.y-.16-p.y-v.y*.31)*.713+.872,-.2,1.)
	# Two planes in company can catch the same thermal.
	if d>8. and absf(guide.x-p.x)<3.42 and absf(guide.y-p.y)<2.74:
		close_by+=dt
		if close_by>1.846:together=true
	if d>=65. and compass==0:compass=1 if p.x>=9.53 else (-1 if p.x<=-9.53 else 2)
	var wall=smoothstep(20.,27.6,absf(p.x))
	command=lerpf(command,-signf(p.x)*.53,wall)
	bank=lerpf(bank,command,1.-exp(-dt*5.11))
	wind=sin(d*.318+.17)*.526+cos(d*.134+1.218)*.322
	var uplift=maxf(0.,1.-absf((d-14.)/7.4))*1.347+maxf(0.,1.-absf((d-45.)/13.))*2.124
	var fwd=6.343-.614*draft-.181*absf(bank)
	# Approximate the fast damping of the vertical velocity of folded paper
	# as it approaches trim. A gentle updraft is available on the straights.
	var sink=-1.534-.258*absf(bank)+draft*3.239+uplift+.203*sin(age*1.76)
	var pull=1.-smoothstep(24.,29.,p.y)
	if sink>.0:sink*=pull
	if d>52. and p.y>2.8 and draft>0.:sink+=.646*pull
	v.x=lerpf(v.x,3.981*bank+wind+.428*trim,1.-exp(-dt*3.05))
	v.y=lerpf(v.y,sink,1.-exp(-dt*2.394))
	v.z=lerpf(v.z,-fwd,1.-exp(-dt*2.428))
	p+=v*dt
	d=-p.z
	sample_path()
	if p.y<=.072:
		p.y=.072
		out="grass"
		path.append(Vector2(p.x,d))
	elif d>=FAR:
		out="north" if compass==2 else ("water" if compass<0 else "train")
		path.append(Vector2(p.x,d))
	elif d>=63.:
		# Low paper folds back with the eddy in front of the trees. Once
		# over their tops a gust catches it, clear of the wires even in a dive.
		if not cleared and p.y<11.8:
			var runout=clampf((p.y-.072)*.664,.046,2.117)
			var toward=Vector3(p.x+v.x*runout*.234,.072,p.z-runout)
			start_landing(toward,"grass",clampf((p.y-.072)*.231+.277,.18,3.1))
		else:
			cleared=true
			var floor_y=11.8+5.*smoothstep(63.,73.,d)
			if p.y<floor_y:
				p.y=floor_y
				v.y=maxf(.0,v.y)
	elif d>24. and d<55.71 and absf(p.x)<20.3 and p.y<1.79 and p.y>1.275 and v.y<-.32 and not follow:
		# Match the physical desk two or three metres ahead and ease into
		# it once. Repeating a lerp on z at every frame made short hops.
		var duration_s=clampf((p.y-.831)/maxf(.828,-v.y)+.14,.385,1.192)
		var approach=clampf(-v.z*duration_s*.742,1.116,4.042)
		var row=clampi(roundi((58.311-d-approach)/2.949),0,11)
		var col=clampi(roundi((p.x+v.x*duration_s*.437+18.77)/2.636),0,15)
		if row==3 and col==8:col=7
		var seat=Vector3((col-7.62)*2.463+.883*floori(float(col)/4.),.831,-58.311+row*2.949)
		start_landing(seat,"seat",maxf(duration_s,p.distance_to(seat)*.156))

func sample_path():
	if path.size()<TRAIL and -p.z>=path.size()*3.:path.append(Vector2(p.x,-p.z))

func start_landing(pos,where,seconds):
	arrival=pos
	destination=where
	duration=seconds
	elapsed=0.
	var control_a=p+v*minf(.269,duration/3.)
	control_a.y=clampf(control_a.y,arrival.y,p.y+.184)
	var control_b=arrival+Vector3(-.041*v.x,.031,.183)
	if where=="grass":
		control_a.z=maxf(-65.748,control_a.z)
		control_b.y+=.278*(p.y-arrival.y)
	coast=[p,control_a,control_b]

func glide_in(dt):
	elapsed+=dt
	age+=dt
	var t=minf(1.,elapsed/duration)
	var prev=p
	p=coast[0].bezier_interpolate(coast[1],coast[2],arrival,t)
	v=(p-prev)/maxf(.00001,dt)
	bank*=exp(-4.*dt)
	sample_path()
	if t>=1.:
		p=arrival
		out=destination
		path.append(Vector2(p.x,-p.z))

func phase():
	return .877*smoothstep(9.,68.,-p.z)*(1.-.691*smoothstep(63.,95.,-p.z))
