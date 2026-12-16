extends RefCounted
const Paper=preload("res://scripts/world/match_paper.gd")
const Leaf=Paper.Leaf
const Rule=Leaf.Rules
const GOLD=Color("f7d593")
const LIGHT=Color("f4e8ce")
const MINT=Color("c2d8c7")
const DURATION=.266
var rig=Paper.new()
var rules=Rule.new()
var ai=.0
var focus=1
var anchor=-1
var pen_tip=Vector2.ZERO
var fraction=.0
var help=-1
var writing=-1
var caption=""
var timer=.0
var dirty=false
var clock=.0

func start(g):
	rig.start(g)
	g.ui.game=self
	g.ui.dot=false
	g.ui.hint_time=.0
	g.ui.action=""
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	begin(g,0,0)
	rig.refresh(self)

func say(s):
	caption=s
	timer=1.85

func begin(g,sheet,first):
	cancel_press()
	rules.reset(sheet,first)
	writing=-1
	fraction=.0
	focus=first_blank()
	help=-1
	timer=.0
	ai=.78
	g.snd.fx("paper",-13.,1.083)
	dirty=true

func first_blank():
	for i in Rule.COUNT:
		if rules.available(i):return i
	return -1

func cancel_press():
	if anchor>=0:dirty=true
	anchor=-1

func close(g,winner):
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.snd.fx("paper",-13.,.713)
	rig.stop(g)
	g.magazine.name_cat(g,winner,rules.record())
	g.advance()

func stroke(g,edge):
	if not rules.available(edge):return
	writing=edge
	help=-1
	timer=.0
	fraction=.0
	g.snd.fx("pencil",-13.,.719 if not rules.turn else .963)
	dirty=true
	rig.drive(self)

func placed(g):
	var side=rules.turn
	var gained=rules.stroke(writing)
	writing=-1
	if gained>0:
		g.snd.fx("flick",-19.,1.11 if not side else 1.31)
		if gained==2:say(["远然    这条线，两边都算我的。","陈小满    哎，一窝俩。"][side])
		else:say(["陈小满    你接着。别把鱼画到我家来。","陈小满    这儿挤得下，再画一只。"][side])
	if not rules.available(focus):focus=first_blank()
	ai=.63+float(gained)*.15
	dirty=true

func step(g,dt):
	var last=clock
	clock+=dt
	timer-=dt
	rig.aim(g)
	if writing>=0:
		fraction=minf(1.,fraction+dt/DURATION)
		if fraction>=1.:placed(g)
		else:dirty=dirty or int(clock*36.)!=int(last*36.)
	elif rules.turn and rules.prize()<0:
		ai-=dt
		if ai<=.0:stroke(g,rules.best_reply(rules.used))
	rig.drive(self)
	if dirty:
		rig.refresh(self)
		dirty=false

func hit_dot(p):
	for i in 12:
		if Leaf.pt(i).distance_to(p)<=42.:return i
	return -1

func hit_edge(p):
	var closest=-1
	var length=44.
	for i in Rule.COUNT:
		if not rules.available(i):continue
		var ends=Rule.dots(i)
		var near=Geometry2D.get_closest_point_to_segment(p,Leaf.pt(ends[0]),Leaf.pt(ends[1]))
		if near.distance_to(p)<length:
			length=near.distance_to(p)
			closest=i
	return closest

func move_cursor(dir):
	if focus<0:return
	var p=Leaf.centre(focus)
	var best=INF
	var ahead=-1
	var wrap=-1
	var back=INF
	for i in Rule.COUNT:
		if i==focus or not rules.available(i):continue
		var delta=Leaf.centre(i)-p
		var steps=dir.dot(delta)
		var lateral=absf(dir.cross(delta))
		var score=delta.length()+lateral*.879
		if steps>1. and score<best:
			best=score
			ahead=i
		score=steps+lateral*2.
		if steps<1. and score<back:
			back=score
			wrap=i
	if ahead>=0:focus=ahead
	elif wrap>=0:focus=wrap
	dirty=true

func input(g,ev,key,click):
	if key==KEY_X:
		close(g,Rule.PAW)
		return
	if key==KEY_F:
		begin(g,(rules.layout+1)%Rule.SHEETS.size() if rules.opening else rules.layout,1-rules.opening)
		say("陈小满    我来开头。你可别让我啊。" if rules.opening else "陈小满    翻一页。该你了。")
		return
	if key in [KEY_Z,KEY_BACKSPACE] or (ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT):
		cancel_press()
		if writing>=0 and not rules.turn:
			focus=writing
		elif rules.undo():
			focus=first_blank()
		else:
			say("远然    我还没落笔。")
			return
		writing=-1
		help=-1
		dirty=true
		g.snd.fx("paper",-17.,1.313)
		say("陈小满    我刚才没看见。")
		return
	if rules.prize()>=0:
		if key in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or click:close(g,rules.prize())
		return
	if writing>=0 or rules.turn:return
	if key==KEY_H:
		help=rules.guide(rules.used,rules.turn)[1]
		focus=help
		say("远然    要是这条线给她，接下来她会画哪儿？")
		dirty=true
	elif key in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]:stroke(g,focus)
	elif key in [KEY_TAB,KEY_LEFT,KEY_A,KEY_D,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
		cancel_press()
		match key:
			KEY_A,KEY_LEFT:move_cursor(Vector2.LEFT)
			KEY_D,KEY_RIGHT:move_cursor(Vector2.RIGHT)
			KEY_W,KEY_UP:move_cursor(Vector2.UP)
			KEY_S,KEY_DOWN:move_cursor(Vector2.DOWN)
			KEY_TAB:
				for j in range(1,Rule.COUNT+1):
					var i=posmod(focus+j,Rule.COUNT)
					if rules.available(i):
						focus=i
						dirty=true
						break
	elif ev is InputEventMouse:
		var p=rig.point(g,ev.position)
		var j=hit_dot(p)
		if click and j>=0:
			pen_tip=p
			anchor=j
			dirty=true
		elif anchor>=0:
			pen_tip=p.clamp(Vector2.ZERO,Leaf.SIZE)
			var edge=Rule.between(anchor,j)
			if rules.available(edge):focus=edge
			if ev is InputEventMouseButton and not ev.pressed:
				cancel_press()
				if rules.available(edge):stroke(g,edge)
				else:say("陈小满    两点挨着才行，画过的线也不能再画。")
			dirty=true
		else:
			var edge=hit_edge(p)
			if edge>=0 and j<0:
				if focus!=edge:dirty=true
				focus=edge
				if click:stroke(g,edge)
			elif click:say("陈小满    找两个挨着的点，往中间摁。")

func draw(u):
	var line="陈小满    两点间画一条。谁封上最后一边，谁就多画一次。"
	var keys="点空边或拖两点    方向键选    空格画    H 想想    Z 悔棋    F 换先手重开    X 留给猫"
	if rules.order.size()>1:line="远然    我围的多叫星期天，她围的多叫加餐。"
	if rules.turn:line="陈小满    让我看看……"
	if timer>.0:line=caption
	if rules.prize()>=0:
		var title=Rule.NAMES[rules.prize()]
		line="陈小满    "+["行，我给它画个红日历。","你念大声点。让打饭的师傅也听见。","念快点儿。星期天加餐，听着跟真的似的。"][rules.prize()]
		keys="E 写上「"+title+"」    Z 再想想    F 换先手重开    X 留给猫"
	var y=u.size.y
	var foot=minf(y*.148,111.)
	var fs=clampi(int((u.size.x-44.)/maxf(1.,keys.length()*.827)),15,22 if u.large else 19)
	u.draw_texture_rect(u.grad,Rect2(0,y-foot-64.,u.size.x,foot+64.),false,Color(1,1,1,.935))
	u.say(line,Vector2(u.size.x*.5,y-foot*.563),clampi(floori(y*.035),20,30 if u.large else 26),GOLD if rules.prize()>=0 else LIGHT,1,true)
	u.say(keys,Vector2(u.size.x*.5,y-foot*.155),fs,MINT)
