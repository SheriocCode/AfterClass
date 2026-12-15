extends RefCounted
# Any unclaimed desk can start a column. The two familiar seats still
# advance the main scene immediately, even if the other papers are untouched.
const TAG="pass_backwards"
const SEAT_NAMES=["田昊","李佳","王杰"]
const ASIDE=["别给我念。我认得我奶奶写的字。","有我那张没？折上啊，我自己看。","周远，替我接一下。张老师要把它念出来了。"]
const OPENED=[
	["周远|「奶奶」两个字划了。田桂香，写了三遍。","田昊|她说，写奶奶，老师还能挨个问是谁奶奶？"],
	["周远|面和得比我软。","李佳|我妈说，不能回回都写已阅，叫老师看出她净抄别人的。"],
	["王杰|看了？","周远|你爸开的是照相馆啊。","王杰|我在作文里给他开了个相……","周远|相亲馆？","王杰|都让你别念了。"]]
const CLOSED=[
	["田昊|哎，最底下那道折，我自己来。","周远|他折得特别慢，像是里头夹了张钱。"],
	["李佳|谢谢啊。","周远|她用书挡着，低头看。看着看着就笑了。"],
	["王杰|谢了，下回你那张我也帮你按住。","周远|他把那张纸揣在了胸前的口袋里。"]]
const DURATION=1.69
var display
var running=false
var focus=-1
var index=-1
var group=0
var passing=0
var read_mask=0
var mode=""
var holding=false
var press=0.
var elapsed=0.
var delay=[]
var heard=0
var fold
var open=false
var looked=false
var original=66.
var pitch=0.
var aim=0.

static func bank(k):
	return 0 if k%8<2 else (1 if k%8<5 else 2)

func begin_scene(g):
	running=true
	focus=-1
	display=g.term.desks.multimesh
	passing=g.read.get("covered",0)
	read_mask=g.read.get("opened",0)
	g.spots[TAG]=[Vector3.ZERO,"按住，倒扣着传    ·    F  请后排帮忙","",2.136]
	set_rest(g)

func finish_scene(g):
	running=false
	if fold:
		fold.queue_free()
		fold=null
	focus=-1
	g.spots.erase(TAG)
	display=null

func tip():
	if passing==0:return "靠窗第三排是我的。别的桌上，也有写给家长的纸。"
	return "第三排有两声敲桌子的动静。"

func covered(k):
	if k==16:return false
	if k==17:return passing==7
	return (passing&(1<<bank(k)))!=0

func set_rest(g):
	for k in 48:
		var down=covered(k)
		display.set_instance_custom_data(k,Color(0.,1. if down else 0.,0.,1.))
	var n=int(passing&1!=0)+int(passing&2!=0)+int(passing&4!=0)
	for i in g.room.tubes.size():
		g.room.tubes[i].light_energy=.18+.152*n
	g.ui.lens.set_shader_parameter("fright",.64-.125*n)

func candidate(g,items):
	focus=-1
	if not running or g.phase!="findname" or g.west.active or passing==7:return
	var ray=-g.eye.global_basis.z
	var best=-1.
	var hit=Vector3.ZERO
	for k in 48:
		if k in [16,17] or passing&(1<<bank(k)):continue
		var point=g.term.seats[k].origin
		var difference=point-g.eye.global_position
		var dist=difference.length()
		if dist>2.135:continue
		var place=difference.dot(ray)
		if place<=0.:continue
		var miss=(difference-place*ray).length()
		if miss>minf(.298,.234*dist):continue
		var score=1.-miss-.041*dist
		if score>best:
			best=score
			focus=k
			hit=point
	if focus<0:return
	g.spots[TAG][0]=hit
	items.append(TAG)

func start(g,auto_pass=false):
	if focus<0 or not running or g.west.active:return
	index=focus
	group=bank(index)
	original=g.eye.fov
	pitch=g.eye.rotation.x
	# Do not turn the player around. A small tilt lets them watch the following rows.
	aim=clampf(pitch*.62,-.41,-.13)
	mode="press"
	holding=true
	assist=auto_pass
	elapsed=0.
	heard=-1
	press=.038
	looked=false
	open=false
	delay.clear()
	var reach=0.
	var start_at=g.term.seats[index].origin
	for k in 48:
		var d=g.term.seats[k].origin.distance_to(start_at)
		delay.append(d)
		if bank(k)==group and k not in [16,17]:reach=maxf(reach,d)
	for k in 48:delay[k]=.73*delay[k]/maxf(.51,reach)
	g.ui.game=self
	g.ui.hint_time=0.
	g.ui.guide=Vector2.ZERO
	g.ui.action=""
	g.player.velocity=Vector3.ZERO
	g.snd.fx("knock",-13,1.42,start_at)

var assist=false
func cancel_press():
	assist=false
	holding=false

func input(g,ev,key,click):
	var mouse=ev is InputEventMouseButton
	var let_go=(mouse and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT) or (ev is InputEventKey and not ev.pressed and ev.keycode in [KEY_E,KEY_ENTER,KEY_SPACE])
	if mode=="press":
		if key==KEY_C:abort(g)
		elif key==KEY_F:
			assist=true
			holding=true
		elif let_go and not assist:holding=false
		elif click or key in [KEY_SPACE,KEY_E,KEY_ENTER]:holding=true
	elif mode=="letter" and elapsed>.27:
		if key==KEY_F or (mouse and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT):
			open=not open
			g.snd.fx("paper",-14,1.41 if open else .97)
		elif click or key in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_C]:
			mode="away"
			elapsed=0.
			g.snd.fx("slide",-16,1.27)

func step(g,dt):
	elapsed+=dt
	if mode=="press":
		if holding:press=minf(1.,press+dt/DURATION)
		else:press=maxf(0.,press-dt*1.97)
		var breath=smoothstep(0.,.6,press)
		g.eye.fov=lerpf(original,64.,breath)
		g.eye.rotation.x=lerpf(pitch,aim,.63*breath)
		for k in 48:
			if k in [16,17] or bank(k)!=group:continue
			var stage=smoothstep(.0,.266,press-delay[k])
			var flick=sin(stage*PI)*(.62 if k==index else .18)
			display.set_instance_custom_data(k,Color(0.,stage,flick,1.))
		var sound=floori(press*6.4)
		if sound>heard:
			var location=g.room.seat_position(sound%6,[1,3,5][group])
			heard=sound
			g.snd.fx("paper",-16,1.25-.083*heard,location+Vector3.UP)
		if not holding and press<=0.:
			abort(g)
		elif press>=1.:
			mode="letter"
			elapsed=.0
			open=false
			g.snd.fx("paper",-8,.8)
			if not fold:
				fold=preload("res://scripts/world/return_slip.gd").new()
				g.eye.add_child(fold)
			fold.lift_sheet(g,group)
	elif mode=="letter":
		fold.animate(dt,1. if open else .0,minf(1.,elapsed/.36))
		if fold.lift>=.57:looked=true
	elif mode=="away":
		fold.animate(dt,.0,1.-maxf(0.,elapsed-.22)/.38)
		if elapsed>.61:pass_on(g)

func release(g):
	g.eye.fov=original
	g.eye.rotation.x=pitch
	mode=""
	holding=false
	assist=false
	g.ui.game=null
	if fold:fold.hide()
	set_rest(g)
	g.update_target()

func abort(g):
	release(g)
	g.snd.fx("slide",-15,.765)
	g.ui.tip("一松手，名字又立起来了。",3.)

func pass_on(g):
	passing|=1<<group
	if looked:read_mask|=1<<group
	g.read["covered"]=passing
	g.read["opened"]=read_mask
	g.saves.remember_walk(g)
	release(g)
	g.timeline=(OPENED[group] if looked else CLOSED[group]).duplicate()
	g.ui.remember(SEAT_NAMES[group],ASIDE[group])
	if passing==7:
		g.timeline.append("!knock_twice")
		g.timeline.append("周远|第三排，隔壁那张自己扣下去了。我的还立着。")
		g.timeline.append("赵小满|周远。就剩你了。")
	g.pending="findname"
	g.advance()

func draw(u):
	var mid=u.size*.5
	var d=u.press
	var edge=Vector2(mid.x,u.size.y-67)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y-238,u.size.x,238),false)
	if mode=="press":
		d.print_ink(u,"别念出来。",edge-Vector2(0,53),34,d.CHALK,d.hand,1,1)
		d.print_ink(u,"倒扣着往后传        C    松手" if assist else "按住 E 或左键    ·    F 让后排搭把手",edge,24,d.MINT,d.body,1,1)
		for j in 6:
			var at=edge+Vector2(-92+j*33,-27)
			var tip=Vector2(16,0).rotated(-1.38+1.38*smoothstep(.0,1.,press*6.-j))
			d.rule(u,at,at+tip,d.OCHRE,2.96)
	elif mode=="letter":
		d.print_ink(u,SEAT_NAMES[group],edge-Vector2(0,111),25,d.OCHRE,d.hand,1,1)
		d.print_ink(u,ASIDE[group],edge-Vector2(0,60),31,d.CHALK,d.body,1,1)
		d.print_ink(u,"E  传给本人          F / 右键  "+("合上" if open else "掀开折角"),edge,24,d.MINT,d.body,1,1)

func recall(g,id):
	var sealed=g.read.get("covered",0)
	var seen=g.read.get("opened",0)
	if not sealed:return
	if id=="findname":
		var exchange=["周远|我的呢？","赵小满|在我这儿。我没看。","周远|折了几道啊，小这么多？","赵小满|你那会儿一直拿手盖着。我就照着你手心折的。"]
		var at=g.scenario.anchor(g.timeline,"dont_remember")+1
		g.timeline=g.timeline.slice(0,at)+exchange+g.timeline.slice(at)
	if id=="parcel" and sealed&1:
		g.timeline+=["田昊|奶奶这回在下面写了个名字，挺熟吧？" if seen&1 else "田昊|你看底下那个名儿。田桂香，我奶奶。","周远|这是第四遍？" if seen&1 else "周远|写得真齐整。","田昊|她一笔一划教我写字，到头来我以为她不会。"]
	if id=="monday" and sealed&2:
		var after=g.timeline.find("!afterword")
		var line=["李佳|我把你的纸都反扣过来了。","周远|她把我的笔袋也扣过去了。"]
		if not (seen&2):line+=["李佳|上回那张，你猜我妈写了个啥？","李佳|面和得比我软。昨天刚夸完，今儿就叫我四点起来和面。"]
		if after>=0:g.timeline=g.timeline.slice(0,after)+line+g.timeline.slice(after)
	if id=="camera" and sealed&4:
		g.timeline.push_front("王杰|一会儿要是拍着我爸的门面，记得把招牌拍全。别给我省字儿了啊。" if seen&4 else "王杰|单人照我都一张一张扣着发的。最上头那张你的。")
