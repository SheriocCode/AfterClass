extends RefCounted
# The section of pipe and everything moving in the aperture are meshes.
# Keeping a view reads one square from the game's own rendered viewport.
const Story=preload("res://scripts/world/spring_pane.gd")
const Reply=preload("res://scripts/chapters/spring_reply.gd")
const Knock=preload("res://scripts/audio/pipe_voice.gd")
const INK=Color("faedd1")
const TEAL=Color("bdcfbe")
const SIZE=256
const PRESS=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]
const TITLES=["一双左手","脸盆底下","房脊上","挂了一春天","下中班","纸飞机","筒里的风"]
const SAID=[
	"两只大拇指，朝的是同一边。",
	"瓢还在转。底下的鱼是画的。",
	"它连身都懒得翻，光换了条腿。",
	"风筝下头，多了一根红布条。",
	"我妈的车铃，按两下才响。",
	"白纸的背面，还写着我的分数。",
	"捂住一头，风也跟着小了。"]
const TALK=[
	["远然|爸，你拿错了！两只左手。","父亲|右手的旧得快。","远然|他把一只翻过来，手心儿上，写着我的名儿。","父亲|小的归你。过来，咱俩试试。","远然|我的大拇指刚好够着他大拇指的根儿。"],
	["远然|那两条金鱼，我喂了一个春天。","父亲|又拿馍喂的？","远然|嗯。都是沉到水底下，它俩才吃。","父亲|我说怎么天天早上，洗完脸，一搓耳朵一手馍渣儿。","远然|他往那两条鱼跟前又捏了一点儿。"],
	["远然|屋上那只黄的，我叫它东东。","父亲|上月跑了。","远然|我把筒子往旁边一挪。他顺着我给他留的那一小条缝看了半天。","父亲|喂。","远然|嗯？","父亲|东东。","远然|我爸一直说他不会学猫叫。"],
	["远然|爸，风筝还挂着呢。","父亲|梯子不够。","远然|我没让你给我拿下来。咱们明年就知道，这棵树长了多高。","父亲|那它要是掉了呢？","远然|我爸在树杈底下，比着我的个子，拿手指甲掐了道印儿。"],
	["远然|我妈回来了？","父亲|你瞅见饭盒了？","远然|正中间的小格，准有个煎鸡蛋。","父亲|嘘。","远然|她回来总先睡一会儿。我和我爸一人一只手，把饭盒儿上那根皮条慢慢往外松。","父亲|你当心，别打着车铃。"],
	["远然|折完了，我的名字分两边，远在这边，然在那边。","父亲|松手啊。","远然|它往前一栽，一头扎他鞋面上。","父亲|到了。","远然|我撕下来一条，写上他的名字。让他也往我这儿飞一趟。"],
	["远然|空的。","父亲|再看看。","远然|还是空的。","父亲|好。","远然|我把炉筒子给他。他蹲到我旁边，把眼睛对准我刚才看的那一头。","父亲|哟，白天也看得见月亮。","远然|我调了个个儿，往那头一瞧。明明是我爸的指甲盖儿。"]]
const WITH_HER=[
	"小时候我也戴过两只左手。写字倒没耽误。",
	"我家那只脸盆，两个小孩儿骑一条大鲤鱼。",
	"东东。你爸这么叫的？再学一遍，我听听。",
	"明年开春，你记得叫我过来看那道印儿。",
	"下回我把车也骑来。你坐后面，替我把书包抱紧啊。",
	"你爸叫远万平？三个字，好折。平字单搁这边，飞得稳。",
	"下回来我姥姥家，我也给你看个白天的月亮。"]
var land=Story.new()
var pose=[]
var hits=[]
var keys={}
var aim_at=Vector2.ZERO
var peek=false
var open=.0
var gap=.0
var heard=-1
var change=.0
var posed=false
var saving=false
var taking=false
var since=.0
var pending=-1
var move_to=-1
var mark=-1

static func valid(r):
	if not Reply.valid(r):return false
	if r.has("pipe_print"):
		if not r.has("pipe_kept") or not r.pipe_print is PackedByteArray or r.pipe_print.size()!=SIZE*SIZE*3:return false
	if r.has("pipe_pose"):
		if r.has("pipe_kept") or r.has("tile_elbow") or not r.pipe_pose is Vector2:return false
		if not r.pipe_pose.is_finite() or absf(r.pipe_pose.x)>Story.LIMIT.x or absf(r.pipe_pose.y)>Story.LIMIT.y:return false
	if r.has("pipe_kept"):
		if not r.get("tile_elbow") is bool or not r.get("tile_elbow",false) or not r.pipe_kept is String or r.pipe_kept not in Story.THINGS:return false
	if r.has("pipe_pose") or r.has("pipe_kept"):return Knock.valid(r.get("pipe_taps"))
	return not r.has("pipe_taps")

static func glimpse(r):
	if not r.has("pipe_print"):return null
	var frame=Image.create_from_data(SIZE,SIZE,false,Image.FORMAT_RGB8,r.pipe_print)
	return ImageTexture.create_from_image(frame)

func begin(g):
	land.enter(g)
	pose=[g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	g.girl.hide()
	g.focusing=true
	g.ui.game=self
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.dot=false
	cancel_press()
	Knock.prepare(g.snd)
	posed=g.read.has("pipe_pose")
	aim_at=g.read.get("pipe_pose",Vector2(.0,3.67))
	hits=g.read.get("pipe_taps",[]).duplicate(true)
	gap=2.
	peek=false
	heard=-1
	open=.0
	change=.0
	saving=false
	taking=false
	since=.0
	pending=-1
	mark=-1
	land.advance(.0)
	land.point(g,aim_at,open)
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func cancel_press():
	keys.clear()
	move_to=-1

func steer(v):
	move_to=-1
	aim_at=(aim_at+v).clamp(-Story.LIMIT,Story.LIMIT)
	posed=true

func rap(g):
	if gap<.07:return
	var hit=land.nearest(aim_at)
	hits.append([hit,0 if hits.is_empty() else clampi(roundi(gap*1000.),70,1320)])
	if hits.size()>Knock.LIMIT:
		hits.pop_front()
		hits[0][1]=0
	gap=.0
	heard=hit
	change=2.171
	land.tap(hit)
	Knock.tap(g.snd,hit)

func input(g,e,k,click):
	if saving:return
	if e is InputEventKey and e.keycode in PRESS:
		if e.pressed and not e.echo:
			keys[e.keycode]=true
			move_to=-1
		elif not e.pressed:keys.erase(e.keycode)
		return
	if e is InputEventMouseMotion:
		if e.relative.length_squared()>.0:steer(Vector2(e.relative.x,-e.relative.y)*g.sens*(.081 if peek else .064))
		return
	if k==KEY_X:
		finish(g,false)
	elif k==KEY_R:
		cancel_press()
		hits.clear()
		aim_at=Vector2(.0,3.67)
		change=.0
		gap=2.
		heard=-1
		g.snd.fx("paper",-17.,.91)
	elif k==KEY_F or e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
		peek=not peek
	elif k==KEY_TAB:
		mark=posmod((0 if mark<0 and e.shift_pressed else mark)+(-1 if e.shift_pressed else 1),land.marks.size())
		move_to=mark
		posed=true
		keys.clear()
	elif k==KEY_SPACE or click:
		rap(g)
	elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		cancel_press()
		peek=false
		saving=true
		since=.0
		pending=land.nearest(aim_at)

func axis(a,b,c,d):
	return float(keys.has(a) or keys.has(b))-float(keys.has(c) or keys.has(d))

func step(g,dt):
	gap+=dt
	change=maxf(.0,change-dt)
	if not saving:
		var dir=Vector2(axis(KEY_RIGHT,KEY_D,KEY_LEFT,KEY_A),axis(KEY_UP,KEY_W,KEY_DOWN,KEY_S))
		if dir.length_squared()>.0:steer(dir.normalized()*dt*(55. if peek else 39.))
		if move_to>=0:
			aim_at=aim_at.move_toward(land.marks[move_to],dt*93.)
			if aim_at.distance_squared_to(land.marks[move_to])<.0001:move_to=-1
	land.advance(dt)
	open=move_toward(open,1. if peek else .0,dt*3.8)
	land.point(g,aim_at,smoothstep(.0,1.,open))
	if saving and not taking and open==.0:
		since+=dt
		if since>.127:
			taking=true
			capture(g)

func capture(g):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		if not is_instance_valid(g) or not g.is_inside_tree() or g.ui.game!=self:return
		if g.ui.paused or g.ui.pass_card.tuner.active or g.get_tree().paused:
			taking=false
			return
		var image=g.get_viewport().get_texture().get_image()
		if image and not image.is_empty():
			var w=image.get_width()
			var h=image.get_height()
			var edge=mini(w,roundi(h*.786))
			var cut=image.get_region(Rect2i((w-edge)/2,(h-edge)/2,edge,edge))
			cut.resize(SIZE,SIZE,Image.INTERPOLATE_LANCZOS)
			cut.convert(Image.FORMAT_RGB8)
			g.read["pipe_print"]=cut.get_data()
	finish(g,true)

func finish(g,kept):
	cancel_press()
	saving=false
	taking=false
	land.put_away(g)
	g.eye.transform=pose[0]
	g.eye.fov=pose[1]
	g.girl.visible=pose[2]
	g.ui.dot=pose[3]
	g.ui.game=null
	g.focusing=false
	pose.clear()
	if kept:
		g.read.erase("pipe_pose")
		g.read["pipe_kept"]=Story.THINGS[pending]
		g.read["pipe_taps"]=hits.duplicate(true)
		g.timeline=TALK[pending].duplicate()+["陈小满|"+WITH_HER[pending]]
		if g.read.has("husk_pipe") and not hits.is_empty():
			g.timeline+=["!tile_answer","远然|刚才棚里那一截响的，就是这个。","陈小满|我敲早了？","远然|没。我那时候就听见了。"]
	else:
		g.read.erase("tile_elbow")
		if posed or not hits.is_empty():
			g.read["pipe_pose"]=aim_at
			g.read["pipe_taps"]=hits.duplicate(true)
		g.timeline=[]
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	if saving:return
	var width=u.size.x
	var base=u.size.y
	var x=width*.5
	var s=clampf(base/760.,.686,1.438)
	var text="父亲    你往哪儿敲，我就往哪儿看。"
	if peek:text="远然    拿远了，院子又一下子变大了。"
	elif change>.0:text=SAID[heard]
	elif land.clock>5.15:text=""
	var info="鼠标或方向键 转一转     空格 敲一下     F "+("举起来" if peek else "放低")+"     E 留这一眼     X 搁下"
	if change>.0 and gap<.8:
		var beat=gap/.8
		u.draw_arc(Vector2(x,base*.5),base*(.338+beat*.019),-2.071,-1.071,48,Color(INK,.49*(1.-beat)),2.32*s,true)
	u.draw_texture_rect(u.grad,Rect2(0,base-137*s,width,138*s),false,Color(1.,1.,1.,.86))
	var y=base-32*s
	u.press.print_ink(u,text,Vector2(x,y-45*s),28 if u.large else 25,INK,u.press.hand,1,3,width*.897)
	u.press.print_ink(u,info,Vector2(x,y),24 if u.large else 21,TEAL,u.press.hand,1,3,width*.902)
	if land.clock<6.84 or peek:
		var small="Tab  顺着声儿找     R  重新敲"
		u.press.print_ink(u,small,Vector2(width-42*s,50*s),22 if u.large else 19,INK,u.press.hand,2,2,width*.51)
