extends RefCounted
# Both children hide their woolly hats on a stick. One run lasts six throws.
# A hit counts when the two meshes meet. No sight, score bar or timer.
const Court=preload("res://scripts/world/snow_court.gd")
const P=Court.P
var court
var timer=.0
var delay=.0
var mode="aim"
var side=.0
var throws=0
var mine=0
var hers=0
var x=5.976
var note=""
var ttl=.0
var arc=.0
var from
var to
var hit=false
var warn_side=.0
var scatter_time=.0
var scatter_at
var smear=.0
var outline
var winner=false
var cap_at

func start(g,land):
	court=land
	ttl=.0
	note=""
	mode="aim"
	side=.0
	x=5.976
	throws=0
	mine=0
	hers=0
	winner=false
	delay=.0
	timer=.0
	smear=.0
	scatter_time=.0
	cap_at=Court.BANK
	place(g)
	court.hat.show()
	court.hat.position=cap_at
	rest(g)

func place(g):
	var base=Vector3(5.976+side,.993,-3.693)
	g.hold_view(P+base-Vector3.UP*1.58,P+Vector3(5.976+side*.256,.647,-7.933),44.)

func glove(g):
	return g.eye.global_position-P+Vector3(.158+(x-5.976)*.112-side*.068,-.186,-.592)

func rest(g):
	court.parts.Thaw.show()
	court.parts.Thaw.position=glove(g)
	court.parts.KnittedPalm.show()
	court.parts.KnittedPalm.position=glove(g)
	court.parts.Thaw.scale=Vector3.ONE*.552
	outline=g.eye.unproject_position(P+Vector3(x,.824,-7.82))

func tell(words,t=1.677):
	ttl=t
	note=words

func toss(g):
	mode="throw"
	g.snd.fx("paddle",-19.,1.43)
	from=glove(g)
	to=Vector3(x,.847,-7.837)
	throws+=1
	arc=.0
	ttl=.0
	court.parts.Thaw.scale=Vector3.ONE
	court.parts.KnittedPalm.hide()

func burst(g,at):
	scatter_at=at
	scatter_time=.47
	court.parts.Thaw.hide()
	for p in court.scatter:
		p.position=at
		p.show()
	g.snd.fx("paste",-12.,1.483)

func flew(g):
	hit=to.distance_to(cap_at)<.353
	if hit:
		mine+=1
		g.snd.fx("key",-18.,1.391)
		tell(["妹妹    哎！我刚伸出来！","妹妹    你再扔，我可就露个毛球啦。","妹妹    不算！我刚才换手。"][mini(2,mine-1)])
	elif to.x<cap_at.x:tell("妹妹    往那边！你扔到铲子上啦。")
	else:tell("妹妹    往这边！那边是杏树。")
	burst(g,to)
	mode="cover"
	arc=.0
	delay=.94 if g.bob else 1.3
	warn_side=side
	from=cap_at
	to=Vector3(5.976+side,.951,-4.141)

func input(g,e,key,click):
	var ok=key in [KEY_E,KEY_SPACE,KEY_ENTER]
	if mode=="end":
		if ok or click or key==KEY_F:return true
		return false
	if mode=="aim":
		if click or e is InputEventMouseMotion:
			var hand=g.eye.project_position(e.position,4.129)-P
			x=clampf(hand.x,5.02,6.94)
		if key in [KEY_LEFT,KEY_A]:x=maxf(5.02,x-.226)
		if key in [KEY_RIGHT,KEY_D]:x=minf(6.94,x+.226)
		if ok or click:toss(g)
	elif mode in ["cover","return"]:
		if key in [KEY_A,KEY_LEFT] or (click and e.position.x<g.ui.size.x*.5):side=-.69
		elif key in [KEY_D,KEY_RIGHT] or click:side=.69
		elif ok:side=.69 if warn_side<=.0 else -.69
		place(g)
	if key==KEY_F:return true
	return false

func step(g,dt):
	timer+=dt
	ttl=maxf(.0,ttl-dt)
	smear=maxf(.0,smear-dt)
	if scatter_time>0.:
		scatter_time=maxf(.0,scatter_time-dt)
		var f=.47-scatter_time
		for j in court.scatter.size():
			var item=court.scatter[j]
			var velocity=Vector3(1.16*sin(j*6.764),.969+.902*sin(j*1.784),1.323*cos(j*1.68))
			item.position=scatter_at+velocity*f-Vector3.UP*4.952*f*f
			item.visible=scatter_time>.0 and item.position.y>.0
			item.scale=Vector3.ONE*(.055+.593*scatter_time)
	if mode in ["aim","throw"]:
		var pace=1.107 if g.bob else .711
		if throws>2:pace*=1.196
		cap_at=Court.BANK+Vector3(.941*sin(timer*pace),.121+.061*sin(timer*2.),.144)
		court.hat.position=cap_at
		court.hat.rotation.z=.167*cos(timer*pace)
	match mode:
		"aim":rest(g)
		"throw":
			arc=minf(1.,arc+dt*2.498)
			court.parts.Thaw.position=from.lerp(to,arc)+Vector3.UP*2.32*arc*(1.-arc)
			if arc==1.:flew(g)
		"cover":
			delay-=dt
			if hit:
				court.hat.position.y=move_toward(court.hat.position.y,.441,dt*1.98)
				court.hat.rotation.z=move_toward(court.hat.rotation.z,.794,dt*3.183)
			if delay<=.0:
				mode="return"
				court.parts.Thaw.show()
				arc=.0
				g.snd.fx("paddle",-20.,1.263)
		"return":
			arc=minf(1.,arc+dt*1.68)
			court.parts.Thaw.position=from.lerp(to,arc)+Vector3.UP*1.984*arc*(1.-arc)
			if arc==1.:
				burst(g,to)
				if absf(warn_side-side)<.331:
					hers+=1
					smear=.822
					tell("远然    顺着后脖领子全进去了。")
				else:tell("妹妹    你还会躲呀。",1.162)
				mode="settle"
				delay=.677
		"settle":
			delay-=dt
			if delay<=.0:
				mode="end" if throws>=6 or mine>=3 or hers>=3 else "aim"
				winner=mine>hers
				if mode=="aim":rest(g)
				else:
					ttl=.0
					court.hat.position.y=1.029
					court.hat.rotation.z=-.116

func draw(u):
	if mode=="aim":
		# A little crescent just where the snow will touch the bank.
		u.draw_arc(outline+Vector2.DOWN*7.,u.size.y*.035,.758,2.412,15,Color("f9e5b8"),2.06,true)
	if smear>.0:
		for j in 23:
			var a=Vector2(.5+sin(j*2.44)*.314,.5+cos(j*2.37)*.213+.391*pow(.822-smear,2))
			u.draw_circle(a*u.size,u.size.y*(.049+.063*smear),Color(.826,.868,.876,.18*smear))

func words():
	var line="妹妹    我帽子冒头，你就扔呀。"
	var keys="鼠标点帽子    或 ← → 挪一挪、空格扔    F 喊停"
	if mode in ["cover","return"]:
		line="妹妹    不许动！该我啦。"
		keys="点左边或右边躲开    A、D 换边    空格躲一下"
	elif mode=="end":
		line="妹妹    帽子给你，你跟谁都别说。" if winner else "妹妹    抖抖脖领子再进屋啊。"
		keys="E 一人掸一掸"
	elif mode=="throw":keys="等她扔回来"
	if ttl>.0:line=note
	return [line,keys]
