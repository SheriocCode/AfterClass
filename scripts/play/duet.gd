extends RefCounted
# The white and black keys in the room are also the controls. Intersect two
# key planes so an accidental cannot be clicked through to a natural.
const Keys=preload("res://scripts/audio/tin_keys.gd")
const IVORY=[KEY_A,KEY_S,KEY_D,KEY_F,KEY_G,KEY_H,KEY_J,KEY_K]
var spools=[]
var keys={}
var flashing={}
var demo=false
var cursor=-1
var stage=0
var answer=[]
var head=Keys.new()
var offset=Vector3.ZERO
var previous
var positions=[]
var ready=false

func connect_keys(m,here):
	offset=here
	for j in 8:
		var n=Keys.SCALE[j]
		keys[n]=m["Ivory"+str(j)]
		if j in [0,1,3,4,5]:keys[n+1]=m["Ebony"+str(j)]
	for j in 2:spools.append(m["Spindle"+str(j)])

func begin(g):
	previous=[g.player.position,g.player.rotation.y,g.eye.rotation.x,g.eye.fov]
	g.ui.game=self
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.ui.hint_time=0.
	g.ui.date_time=0.
	g.hold_view(offset+Vector3(.0,.075,-.603),offset+Vector3(.0,1.026,-1.315),50.5)
	g.ui.dot=false
	g.snd.fx("key",-17,.94)
	answer=[]
	cursor=-1
	demo=false
	ready=false
	stage=0
	reset_keys()
	head.play(g,Keys.CALL)
	cache(g)

func cache(g):
	positions=[]
	for i in 8:
		positions.append(g.eye.unproject_position(offset+Vector3((i-3.5)*.052,1.095,-1.187)))
func point(g,p):
	var origin=g.eye.project_ray_origin(p)-offset
	var ray=g.eye.project_ray_normal(p)
	if ray.y>=-.01:return -1
	var dark=origin+ray*((1.1285-origin.y)/ray.y)
	if dark.z>=-1.405 and dark.z<=-1.21:
		for i in [0,1,3,4,5]:
			if absf(dark.x-(i-3)*.052)<=.016:return Keys.SCALE[i]+1
	var light=origin+ray*((1.0915-origin.y)/ray.y)
	if light.z>=-1.405 and light.z<=-1.088 and absf(light.x)<.208:
		return Keys.SCALE[clampi(floori(light.x/.052+4.),0,7)]
	return -1

func reset_keys():
	flashing.clear()
	for n in keys:keys[n].rotation.x=0.
func cancel_press():
	cursor=-1
func light(n):
	if n>=0:flashing[n]=.248

func input(g,ev,key,click):
	if ev is InputEventMouseMotion:cursor=point(g,ev.position)
	if key==KEY_C:
		close(g,false)
		return
	if key==KEY_R:
		stage=0
		head.play(g,Keys.CALL)
		return
	if key==KEY_BACKSPACE or (ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT):
		head.stop()
		if answer.size():answer.pop_back()
		stage=1
		demo=false
		ready=false
		g.snd.fx("tick",-21,.86)
		return
	if key==KEY_TAB:
		answer=Keys.ANSWER.duplicate()
		demo=true
		run_mix(g)
		return
	if key in [KEY_E,KEY_ENTER]:
		if stage==2 or (ready and answer.size()==8):
			close(g,true)
		elif answer.is_empty():
			answer=Keys.ANSWER.duplicate()
			demo=true
			run_mix(g)
		else:run_mix(g)
		return
	var n=-2
	if key in IVORY:n=Keys.SCALE[IVORY.find(key)]
	elif key>=KEY_1 and key<=KEY_8:n=Keys.SCALE[key-KEY_1]
	elif key in [KEY_W,KEY_T,KEY_Y,KEY_U]:n={KEY_W:1,KEY_T:6,KEY_Y:8,KEY_U:10}[key]
	elif key==KEY_SPACE:n=-1
	elif click:n=point(g,ev.position)
	if click and n<0:return
	if n< -1:return
	if answer.size()==8:
		answer=[]
		demo=false
		ready=false
	head.stop()
	stage=1
	answer.append(n)
	g.snd.fx("tick",-27.,1.4 if n>=0 else .7)
	Keys.strike(g,n)
	light(n)
	if answer.size()==8:run_mix(g)

func run_mix(g):
	while answer.size()<8:answer.append(-1)
	head.play(g,Keys.CALL+answer)
	head.left=.34
	stage=2
	ready=true
	g.snd.fx("tin",-22,.75)

func step(g,dt):
	cache(g)
	light(head.tick(g,dt))
	if head.tape.is_empty() and stage==0:stage=1
	if not head.tape.is_empty():
		for spool in spools:spool.rotation.z+=dt*4.3
	for n in keys:
		var amount=maxf(flashing.get(n,0.)-dt,0.)
		flashing[n]=amount
		var rise=clampf(amount*13.,0.,1.) if amount>0 else (.274 if cursor==n else 0.)
		keys[n].rotation.x=lerpf(keys[n].rotation.x,rise*(.052 if n in Keys.SCALE else .084),1.-exp(-dt*47.))

func close(g,keep):
	g.ui.game=null
	g.ui.dot=true
	g.focusing=false
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.player.position=previous[0]
	g.player.rotation.y=previous[1]
	g.eye.rotation.x=previous[2]
	g.eye.fov=previous[3]
	head.stop()
	reset_keys()
	g.snd.fx("key",-18,.8)
	if keep:
		g.read.duet=answer.duplicate()
		g.read.duet_by_her=demo
		g.pending="dub_gate"
		g.play_lines("ink_label")
	else:
		if not g.read.has("duet"):g.read.erase("dub")
		g.pending="dub_gate" if g.read.has("duet") else "dub"
		g.play_lines("hang_on")

func draw(u):
	var d=u.press
	var h=u.size.y
	var mid=u.size.x*.5
	var milk=d.CHALK
	var amber=Color("f9cf90")
	u.draw_texture_rect(u.grad,Rect2(0,h-286,u.size.x,286),false)
	for i in positions.size():
		var shift=flashing.get(Keys.SCALE[i],0.)
		d.print_ink(u,"ASDFGHJK"[i],positions[i]+Vector2(0.,7.+minf(1.,shift*14.)*7.),21,Color("392b24"),d.narrow,1)
	var caption="小满先弹。听她怎么收尾。"
	if stage==1:caption="接着她往下弹。慢慢想，录好八拍再一起听。"
	if stage==2:caption="两个人的声音，都在这一面了。" if head.tape.is_empty() else "磁带还在转。"
	d.print_ink(u,caption,Vector2(mid,h-160),27,milk,d.hand,1,2)
	for i in 16:
		var strip=Keys.CALL if i<8 else answer
		var pos=Vector2(mid+(i-7.5)*39+(-23. if i<8 else 23.),h-106)
		var at=i%8
		var note="·"
		if at<strip.size():note=Keys.NAMES[strip[at]] if strip[at]>=0 else "—"
		var now=i==head.slot or (stage==1 and i==8+answer.size())
		d.print_ink(u,note,pos,25,amber if now else Color(milk,.67 if i<8 else .96),d.hand,1,1)
		if now:d.rule(u,pos+Vector2(-9.,9.),pos+Vector2(10,9.),amber,1.88)
	d.print_ink(u,"小满",Vector2(mid-381.,h-107),22,milk,d.hand,2,1)
	d.print_ink(u,"远然",Vector2(mid+381.,h-107),22,milk,d.hand,0,1)
	var guide="点琴键或按 A S D F G H J K      空格 留一拍      退格 撤回      R 再听      Tab 小满代弹      C 起身"
	if stage==2:guide="E 留下这一版      重新按琴键再弹一遍      退格 撤回      C 起身"
	elif not answer.is_empty():guide="琴键  1 — 8      空格 留一拍      退格 撤回      R 再听      E 合起来听      C 起身"
	d.print_ink(u,guide,Vector2(mid,h-42),21,milk,d.narrow,1,1,u.size.x*.91)
