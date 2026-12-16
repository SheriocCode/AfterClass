extends RefCounted
# Listen from behind the lowest flag. A heel can answer before a voice.
# No wrong callers. X discards the whole attempt, including partial taps.
const Set=preload("res://scripts/world/tassels.gd")
const CREAM=Color("f6e5c6")
const COLD=Color("c8d7d1")
const RIM=Color("e3b179")
const CALL=[KEY_E,KEY_ENTER,KEY_KP_ENTER]
const LEFT=[KEY_A,KEY_LEFT]
const RIGHT=[KEY_D,KEY_RIGHT]
const KEEP={"brick":"她把砖往我这边拨了一点。","water":"我俩脚上都有一块泥。"}
const REPLY=[
	["师傅|嘘。这一锅给你留着呢。","师傅|妈可不长胡子啊。你看桶，来拿碗。"],
	["阿姨|小满，躲好。待会儿咱俩吓她一跳。","阿姨|嗯，哎！先叫我两声也行。"],
	["吴秋兰|大夫，我来取双小鞋。有个小姑娘在里头。","吴秋兰|哎。过来，看看妈哪只脚长高了。"]]
const SOUND=[["咯吱","咯吱"],["嗒","咯吱"],["咯吱","嗒"]]
const DETAIL=[
	["两只都是泥。","搪瓷桶上，两道蓝。"],
	["鞋带打了俩结。","胶靴，黄边儿的。"],
	["也是黄边儿的。","我缝上去的那朵花。"]]
var land=Set.new()
var index=0
var calls=0
var time=.0
var current=.0
var phase=""
var point=Vector2.ZERO
var voice=""
var side=.0
var lean=.0
var from=.0
var edge=.0
var echo=.0
var cue=-1
var next=.0
var asked=false

static func valid(r):
	if r.has("town_steps")!=r.has("town_heels"):return false
	if not r.has("town_steps"):return not r.has("town_flags")
	return r.town_steps in KEEP and r.town_heels is int and r.town_heels>=0 and r.town_heels<8 and r.get("town_flags") is bool and r.town_flags

func begin(g):
	index=0
	calls=0
	time=.0
	side=.0
	lean=.0
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	start(g)

func start(g):
	phase="come"
	current=.0
	next=.0
	voice=""
	asked=false
	cue=-1
	edge=.0
	echo=.0
	land.visitor(index)
	step(g,.0)

func cancel_press():
	side=.0

func listen(g,sign):
	if side!=sign:land.nudge=.894
	side=sign
	if phase!="listen":return
	cue=0 if sign<.0 else 1
	edge=time+.925
	echo=time+.257
	from=time
	g.snd.fx("knock",-23.,1.63 if cue else 1.43)

func answer(g,call):
	if phase=="come":
		asked=true
		if call:calls|=1<<index
		else:calls&=~(1<<index)
		return
	phase="answer"
	asked=false
	edge=.0
	echo=.0
	if call:
		calls|=1<<index
		g.ui.remember("陈小满","妈！")
	voice=REPLY[index][int(call)]
	var s=voice.split("|",false,1)
	g.ui.remember(s[0],s[1])
	next=time+.298
	if index==0:g.snd.fx("tin",-18.,.785)
	if index==2:g.snd.fx("chair",-18.,.934)

func input(g,e,k,click):
	if k==KEY_X or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g,false)
		return
	if phase=="answer":
		if time<next:return
		if k in CALL or click or k in [KEY_F,KEY_SPACE]:
			if index==2:
				finish(g,true)
				return
			index+=1
			start(g)
		return
	if k in LEFT:listen(g,-1.)
	if k in RIGHT:listen(g,1.)
	if e is InputEventMouseMotion:
		var x=e.position.x/g.ui.size.x
		var hint=-1. if x<.368 else (1. if x>.632 else .0)
		if hint!=side:
			if hint!=.0:listen(g,hint)
			else:side=.0
	if k in CALL or click:answer(g,true)
	elif k in [KEY_F,KEY_SPACE]:answer(g,false)

func step(g,dt):
	current+=dt
	time+=dt
	lean=lerpf(lean,side,1.-exp(-dt*5.91))
	land.move(g,index,current,time,lean,dt)
	if phase=="come" and current>=3.229:
		phase="listen"
		if asked:answer(g,(calls&(1<<index))!=0)
	if phase=="listen" and echo>.0 and time>=echo:
		echo=.0
		g.snd.fx("paddle" if SOUND[index][cue]=="咯吱" else "step",-15.4,.846 if cue==1 else 1.083)
	if phase=="listen" and cue>=0 and edge>time:
		var j="Shoe%d%d"%[index,cue]
		var a=clampf((time-from-.245)/.33,.0,1.)
		land.parts[j].rotate_x(sin(PI*a)*.153)
		land.parts[j].position.y+=.024*sin(PI*a)
		point=g.eye.unproject_position(land.parts[j].global_position+Vector3(.115*signf(cue-.5),.093,.102))

func finish(g,keep):
	g.ui.game=null
	phase=""
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not keep:
		g.read.erase("town_flags")
		g.timeline=["!town_now","陈小满|腿蹲麻了？那咱俩歇会儿。"]
	else:
		g.read["town_heels"]=calls
		if calls&1:g.timeline.insert(1,"陈小满|打那以后，豆腐坊那个叔叔一见我就捏着嗓子答应。")
		if calls&2:g.timeline.insert(1,"陈小满|那个应声的阿姨，比我妈小好几岁。我妈叫她小师傅。")
		if not calls:g.timeline.insert(1,"陈小满|我没吭气。她也钻进来了。蹲在我边上跟我一块儿等。")
		elif (calls&4)==0:g.timeline.insert(1,"陈小满|等真见了她，我又不喊了。我想看她能找我多长时间。")
		else:g.timeline.insert(1,"陈小满|那朵花缝歪了。她每回都先伸那只脚进门。")
	g.advance()

func draw(u):
	var x=u.size.x*.5
	var y=u.size.y
	var d=u.press
	u.draw_texture_rect(u.grad,Rect2(0.,y-179.,x*2.,180.),false)
	var line=""
	var hint="左右探头     E  叫声妈     F  再等等     X  先站起来"
	if phase=="come":
		line=["星期三。    大夫歇着，门给我留着。","有人往门槛上磕了磕鞋。","这回，脚步换过来了。"][index]
		if asked:hint="等她走近了叫一声。" if calls&(1<<index) else "再等一会儿。"
	elif phase=="listen":
		if cue>=0:line=DETAIL[index][cue]
		else:line=["一只桶碰了门框。","一轻，一重。","我缝的那朵小红花，哪儿去了？"][index]
		hint="A  D  敲敲两边凳腿     E  叫声妈     F  藏好     X  先站起来"
		if cue>=0 and edge>time and echo<=.0:
			d.print_ink(u,SOUND[index][cue],point,21,RIM,d.hand,1,2)
	elif phase=="answer":
		line=voice.replace("|","     ")
		hint="E   回到小满身边" if index==2 else "E   接着等"
	d.print_ink(u,line,Vector2(x,y-81),27 if u.large else 25,CREAM,d.hand,1,2,1.875*x)
	d.print_ink(u,hint,Vector2(x,y-32),22 if u.large else 19,COLD,d.hand,1,2,1.871*x)
