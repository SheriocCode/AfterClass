extends RefCounted
# Cupped palms form a shelter in the current. The two outcomes depend on
# how long the hands stay together after the fish settles. No progress bar.
const River=preload("res://scripts/world/water_lane.gd")
const P=River.P
const WRIST=Vector3(-3.127,.014,-3.925)
const CAMERA=Vector3(-3.139,.387,-3.766)
const AT=Vector3(-3.126,.026,-3.987)
const ANIMALS=River.PALMS
var site
var pose=[]
var closed=false
var raised=.0
var willing=.0
var followed=.0
var elapsed=.0
var beat=.0
var hover=.0
var reaction=""
var state=""
var help=false
var quiet=false
var grace=.0

static func rest(river):
	river.flow.set_shader_parameter("minnow",Vector3.ZERO)
	for id in ANIMALS:river.parts[id].hide()
	for pair in river.shoal:pair[0].show()

func begin(g):
	site=g.creek.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	state="cold"
	reaction=""
	elapsed=.0
	hover=.0
	raised=.0
	willing=.0
	followed=.0
	beat=.0
	help=false
	closed=false
	grace=.0
	quiet=false
	for id in ANIMALS:site.parts[id].show()
	for pair in site.shoal:pair[0].hide()
	g.ui.game=self
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.dot=false
	g.hold_view(P+CAMERA-Vector3.UP*1.58,P+AT,38.4)
	g.snd.fx("paddle",-18.,.712)
	display(.0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	# A pause or audio adjustment must not choose on the player's behalf.
	closed=false
	help=false
	quiet=state=="here" or state=="come"

func finish(g,write):
	rest(site)
	if write:
		if not g.read.has("creek_touch"):g.read["creek_touch"]=reaction
		g.timeline=g.story["creek_"+reaction].duplicate()
	else:
		if not g.read.has("creek_touch"):g.read.erase("creek_fish")
		g.timeline=[]
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	state=""
	pose.clear()
	site=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func show_end(g,id):
	reaction=id
	state="away"
	followed=.0
	g.snd.fx("paddle",-14.,1.114 if id=="sleeve" else .833)
	site.ripple(AT)

func input(g,e,k,click):
	var let_go=e is InputEventKey and not e.pressed and e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER]
	let_go=let_go or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed)
	var touch=k in [KEY_SPACE,KEY_E,KEY_ENTER] or click
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		finish(g,state=="away")
		return
	if state=="away":
		if (touch or k==KEY_F) and followed>.55:finish(g,true)
		return
	if k==KEY_F:
		quiet=false
		help=true
		grace=.0
	elif touch:
		quiet=false
		closed=true
		help=false
		grace=.0
	elif let_go and closed:
		closed=false
		if state=="here":show_end(g,"through")
		else:grace=.496

func display(dt):
	var a=smoothstep(.0,.906,elapsed)
	var hold=smoothstep(.0,1.,raised)
	var gone=smoothstep(.031,.78,followed)
	var tremble=sin(beat*2.)*.002 if state=="here" else .0
	for s in [-1,1]:
		var palm=site.parts.PalmLeft if s<0 else site.parts.PalmRight
		var offset=.0226*(1.-hold)+.009*(1.-a)
		var lift=.018*(1.-a)+.002*sin(3.24*elapsed+s)+tremble
		if state=="away":
			if s>0 and reaction=="sleeve":
				var shake=smoothstep(.13,.29,followed)*(1.-smoothstep(.472,.92,followed))
				lift+=.035*shake
				offset+=.011*sin(38.*followed)*shake
			elif reaction=="through":offset+=.021*gone
		palm.position=WRIST+Vector3(s*(.03683+offset),lift,.076*(1.-a)+.006*s)
		palm.rotation=Vector3(.074+.083*hold,.066*s*(1.-hold),s*(.093+.146*hold))
	var fish=site.parts.LittleFish
	var tail=site.parts.SmallTail
	var within=smoothstep(.03,1.38,willing)
	var x=.037*sin(elapsed*3.08)*(1.-within)
	var z=lerpf(-.205,-.042,within)
	var y=.0117+.00227*sin(beat*.612)+within*.0125
	var yaw=-1.497+.356*sin(beat*.32)+.182*sin(beat*.976)
	yaw=lerp_angle(yaw,-2.64+.147*sin(beat*.307),within*within)
	if state=="away":
		if reaction=="through":
			x-=.168*gone
			z+=.039*sin(gone*PI)
			yaw=lerp_angle(yaw,-3.067,gone*2. if gone<.5 else 1.)
		else:
			x+=.055*gone
			z+=.189*gone
			y+=.014*gone
			yaw=-1.342+.231*sin(11.*gone)
	else:
		x+=.008*sin(beat*.224)
		z+=.006*cos(beat*.247)
	fish.position=WRIST+Vector3(x,y,z)
	fish.rotation.y=yaw
	fish.rotation.z=.048*sin(beat)
	fish.visible=state!="away" or gone<.722
	tail.visible=fish.visible
	tail.position=fish.position+fish.basis*Vector3(-.026,.0,.0)
	tail.rotation.y=yaw+.674*sin(beat*1.37)
	site.flow.set_shader_parameter("minnow",Vector3(fish.position.x,fish.position.z,1.-gone))
	if dt>.0 and state=="away" and followed>.362 and followed-dt<=.362:site.ripple(fish.position)

func step(g,dt):
	elapsed+=dt
	beat+=dt*(31.7 if state=="away" else 16.4)
	grace=move_toward(grace,.0,dt)
	if not quiet and state!="away":
		raised=move_toward(raised,1. if closed or help or grace>.0 else .0,dt*1.53)
		if raised>.96:
			willing+=dt
			if willing>1.38 and state!="here":
				state="here"
				site.ripple(AT)
				g.snd.fx("paddle",-22.,1.375)
			elif state!="here":state="come"
		else:
			willing=move_toward(willing,.0,dt*1.487)
			state="cold"
		if state=="here":
			hover+=dt
			if hover>=2.311:show_end(g,"sleeve")
	if state=="away":
		followed+=dt
		if followed>=1.361:
			finish(g,true)
			return
	display(dt)

func draw(u):
	var h=u.size.y
	var w=u.size.x
	if state=="away":return
	var words="按住空格或鼠标，慢慢把两只手拢起来。"
	if state=="here":words="……它来了。松手让它过去，或是再等一等。"
	elif raised>.17:words="别动。"
	if quiet:words="按住空格或鼠标接着等，松手让它过去。"
	u.draw_texture_rect(u.grad,Rect2(0,h-159.,w,161.),false,Color(1.,1.,1.,.866))
	u.press.print_ink(u,words,Vector2(w*.5,h-81.),25 if u.large else 23,Color("f4eaca"),u.press.hand,1,3,w*.909)
	u.press.print_ink(u,"F   搁稳双手         X   上岸",Vector2(w*.5,h-37.),20 if u.large else 18,Color("d7e0d3"),u.press.hand,1,3,w*.9)
