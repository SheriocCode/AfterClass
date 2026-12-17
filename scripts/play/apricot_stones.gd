extends RefCounted
# Click a destination on the slab, or choose a bearing and strength. The
# younger sister's "well" and the two pits are all at their actual positions.
const Bank=preload("res://scripts/world/high_bank.gd")
const Rules=preload("res://scripts/play/stone_rules.gd")
const CENTER=Bank.P+Bank.SLAB
const WAIT=.746
var rules=Rules.new()
var eye
var stones=[]
var moves=[]
var trail=[]
var shot=Vector2.ZERO
var clock=.0
var due=.0
var timer=.0
var keys={}
var helper=false
var replay=false

func begin(g):
	eye=g.eye
	var fit=maxf(1.,1.531*g.ui.size.y/g.ui.size.x)
	g.orchard.focus(g,CENTER+Vector3(.0,1.118*fit,.383*fit),CENTER+Vector3(0.,.0,.061),41.)
	g.ui.game=self
	var parts=g.north.land.bank.pieces
	stones=[parts.HalfStone0,parts.HalfStone1]
	for s in stones:s.show()
	replay=g.read.has("grove_game")
	moves=g.read.get("grove_round",[]).duplicate()
	rules.rebuild(moves)
	timer=.0
	clock=.0
	keys.clear()
	next_turn()
	pose()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	keys.clear()

func finish(g):
	if rules.moving:rules.settle()
	if rules.result()=="both":
		while moves.size()<Rules.TURNS:moves.append(Vector2.ZERO)
	for s in stones:s.hide()
	stones.clear()
	eye=null
	g.orchard.back(g)
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if moves.size()==Rules.TURNS:
		g.read.erase("grove_round")
		if not replay:
			g.read["grove_moves"]=moves.duplicate()
			g.read["grove_game"]=rules.result()
			g.read["grove_slab"]=true
		g.play_lines("grove_replay" if replay else "grove_score")
	else:
		if not moves.is_empty():g.read["grove_round"]=moves.duplicate()
		else:g.read.erase("grove_round")
		if not replay:g.read.erase("grove_slab")
		g.timeline=[]
		g.advance()

func pose():
	for i in 2:
		stones[i].position=Bank.SLAB+Vector3(rules.p[i].x,.0128,rules.p[i].y)
		stones[i].rotation.y=rules.theta[i]

func next_turn():
	due=WAIT
	helper=false
	if moves.size()>=Rules.TURNS or rules.result()=="both":return
	var i=moves.size()%2
	if i==1:
		shot=rules.help(1)
	elif Rules.home(rules.p[0]):shot=Vector2.ZERO
	else:
		shot=Rules.aim(rules.p[0],Rules.END)
		if moves.is_empty():shot=shot.rotated(-.213)
	set_aim(shot)

func set_aim(value):
	shot=value.limit_length(Rules.LIMIT)
	trail=rules.trail(moves.size()%2,shot)

func start(g):
	var i=moves.size()%2
	cancel_press()
	g.snd.fx("kernel",-16. if shot.length()>.1 else -27.,1.174 if i==0 else .918)
	moves.append(shot)
	rules.shoot(i,shot)
	due=.0

func marker(v):
	return eye.unproject_position(CENTER+Vector3(v.x,.017,v.y))

func at(pos):
	var ray=eye.project_ray_normal(pos)
	var rel=eye.project_ray_origin(pos)-CENTER
	if ray.y>=-.001:return null
	var q=rel+ray*((.017-rel.y)/ray.y)
	if absf(q.x)>.553 or absf(q.z)>.326:return null
	return Vector2(q.x,q.z)

func adjust(key,t):
	match key:
		KEY_LEFT,KEY_A,KEY_D,KEY_RIGHT:
			if shot.length()<.012:shot=Vector2(.251,.0)
			shot=shot.rotated(t*(1. if key in [KEY_D,KEY_RIGHT] else -1.))
		_:
			var n=shot.normalized() if shot.length()>.011 else Vector2.RIGHT
			shot=n*clampf(shot.length()+t*(.666 if key in [KEY_W,KEY_UP] else -.666),.015,Rules.LIMIT)
	set_aim(shot)

func done():
	return not rules.moving and (moves.size()>=Rules.TURNS or rules.result()=="both")

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g)
		return
	if e is InputEventKey and not e.pressed:keys.erase(e.keycode)
	if rules.moving or done() or moves.size()%2==1:return
	if k==KEY_R and moves.size()>=2:
		moves.resize(moves.size()-2)
		rules.rebuild(moves)
		cancel_press()
		pose()
		next_turn()
		return
	if k==KEY_F:
		cancel_press()
		helper=true
		set_aim(rules.help(0))
		return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
		start(g)
		return
	if k in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		helper=false
		adjust(k,.057)
		keys[k]=clock
	if click or (e is InputEventMouseMotion and not helper and keys.is_empty()):
		var q=at(e.position)
		if q==null:return
		set_aim(Rules.aim(rules.p[0],q))
		if click:start(g)

func step(g,dt):
	clock+=dt
	if rules.moving:
		timer+=dt
		while timer>=Rules.STEP and rules.moving:
			timer-=Rules.STEP
			rules.step()
			if rules.hit>.041:g.snd.fx("kernel",-21.+9.*minf(1.,rules.hit),1.021+.263*rules.hit)
		pose()
		if not rules.moving:
			timer=.0
			next_turn()
		return
	due-=dt
	if done():
		if due<=.0:finish(g)
	elif moves.size()%2:
		if due<=.0:start(g)
	else:
		for key in keys:
			if clock-keys[key]>.19:adjust(key,dt*1.515)

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var c=Color("ffedc9")
	var text=""
	var help="点石台落点，或左右调方向、上下调力气   空格  弹    F  帮我瞄"+("    R  悔一步" if moves.size()>=2 else "")+"    X  留着"
	if done():
		text={"both":"都回来了。","blue":"我的蓝点儿到了。","red":"她的红点儿先到了。","far":"都还在外头呢。"}[rules.result()]
		help=""
	elif rules.moving:
		text="等等，还滚呢。"
	elif moves.size()%2==1:
		text="小满在瞄。" if shot.length()>.01 else "陈小满    我在门里等你。"
		help="X   留到下回"
	else:
		if moves.size()==0:text="一人三下。绕过汽水瓶盖，把两颗杏核都送进白圈。"
		elif Rules.home(rules.p[0]):text="我到家了。空格等小满，也能再弹一下。"
		elif helper:text="陈小满    就朝这个方向。按空格。"
		else:text="轮到你了。"+("还有两下。" if moves.size()==2 else "最后一下。")
	if not done() and not rules.moving:
		var me=moves.size()%2
		var now=marker(rules.p[me])
		var size=marker(rules.p[me]+Vector2(.042,.0)).distance_to(now)
		var hue=Color("90d2e7") if me==0 else Color("ffb283")
		var mark=Color("433830d7")
		u.draw_arc(now,size+.1*size*sin(clock*4.),-.91,4.337,25,mark,3.48,true)
		u.draw_arc(now,size+.1*size*sin(clock*4.),-.91,4.337,25,hue,1.862,true)
		if shot.length()>.011:
			for i in range(1,trail.size()-1):
				var p=marker(trail[i])
				u.draw_circle(p,maxf(1.1,size*.092)+1.1,mark)
				u.draw_circle(p,maxf(1.1,size*.092),c)
			var end=marker(trail.back())
			u.draw_arc(end,size*.395,.0,TAU,20,mark,3.5,true)
			u.draw_arc(end,size*.395,.0,TAU,20,hue,1.873,true)
		for i in 3:
			var point=marker(Vector2(-.512+.04*i,-.316))
			var ink=Color("704333") if 2*i+me<moves.size() else Color("fce7b9")
			u.reply.pencil(u,point+Vector2(-3,5),point+Vector2(2,-4),ink,2.4)
	u.draw_texture_rect(u.grad,Rect2(.0,h-149.,w,151.),false,Color(1.,1.,1.,.88))
	u.press.print_ink(u,text,Vector2(w*.5,h-69.),27 if u.large else 24,c,u.press.hand,1,3,w*.91)
	u.press.print_ink(u,help,Vector2(w*.5,h-27.),22 if u.large else 20,Color("e7e8d8"),u.press.hand,1,3,w*.95)
