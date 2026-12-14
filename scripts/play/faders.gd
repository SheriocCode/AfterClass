extends RefCounted
# Three real console faders, the corresponding sound buses and moving VU needles.
const NAME=["示范带","窗外","分机"]
const QUOTE=[
	["班主任｜这段去年交过。","王杰｜快听，第五十六秒。","……咕。"],
	["有人在台阶上掸雨。球砸着水泥了。","远处有人笑。另一声笑来得晚一些。","李佳｜留个边儿，我也要坐。"],
	["喂？爸，你别跑！我刚下课。","田昊父亲｜这都几点了，还下课呢。","田昊｜真没上课，你听……"]]
const WIRE=Color("ffeead")
const LOW=-6.604
const HEIGHT=.25
const PRESETS={"quiet":[.81,0.,0.],"live":[0.,.88,0.],"blend":[.53,.67,0.],"phone":[0.,.21,.82],"empty":[0.,0.,0.]}
var values=[]
var index=0
var held=false
var hold_step=0.
var elapsed=0.
var rolling=0.
var saved=[]
var highlighted=Vector2.ZERO
var selected=""
var relay=false
var answer=0
var phone_warn=false
var strength=0.
var touched=0.
var lamp

func begin(g):
	elapsed=0.
	held=false
	rolling=0.
	relay=false
	answer=0
	selected=""
	hold_step=0.
	phone_warn=false
	lamp=g.west.lamp_bank[1]
	saved=[]
	for i in 3:saved.append(g.west.nodes["MixKey"+str(i)].position)
	values=g.read.get("west_levels",[.692,0.,0.]).duplicate()
	if values.size()!=3:values=[.692,0.,0.]
	index=values.find(values.max())
	g.hold_view(g.west.CENTER+Vector3(0,.077,-6.035),g.west.CENTER+Vector3(0.,.913,-6.798),48.)
	g.snd.fx("key",-14,1.298)
	place(g)
	touched=0.

func end(g):
	held=false
	lamp.light_color=Color("b9e5d9")
	lamp.light_energy=.861
	for i in 3:
		var part=g.west.nodes["MixKey"+str(i)]
		part.position=saved[i]
		if g.read.has("west_levels"):part.position.z=LOW-HEIGHT*g.read.west_levels[i]

func cancel_press():
	held=false
	hold_step=0.

func beds():
	var out=[]
	for i in 3:
		# Natural crossfade, complete silence at the bottom stop.
		out.append(-80. if values[i]<.018 else -9.8+linear_to_db(values[i]))
	return out

func version():
	if values[2]>.122:return "phone"
	if values[1]>.203 and values[0]>.203:return "blend"
	if maxf(values[0],values[1])<.095:return "empty"
	return "quiet" if values[0]>values[1] else "live"

func set_value(g,n,value):
	index=n
	var old=values[n]
	var v=clampf(value,0.,1.)
	values[n]=v
	if absf(v-old)>.005:
		touched=elapsed
		if (v==1. or v==0.):g.snd.fx("tick",-15,.953+n*.14)
	place(g)

func point(g,screen):
	var dir=g.eye.project_ray_normal(screen)
	if dir.y>=-.01:return Vector2.ZERO
	var p=g.eye.project_ray_origin(screen)-g.west.CENTER
	var at=p+dir*((.986-p.y)/dir.y)
	return Vector2(at.x,(LOW-at.z)/HEIGHT)

func interrogate(g):
	held=false
	if version()=="phone":
		relay=true
		answer=0
		g.snd.fx("ring",-18,.782)
	else:roll(g)

func roll(g):
	rolling=.001
	relay=false
	held=false
	selected=version()
	g.snd.fx("key",-13,.818)

func input(g,ev,key,click):
	if rolling>0.:return
	if relay:
		if key in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_W,KEY_S]:answer=1-answer
		if ev is InputEventMouse:
			var at=ev.position
			if Rect2(g.ui.size*.5+Vector2(-410,215),Vector2(820,123)).has_point(at):
				answer=1 if at.x>g.ui.size.x*.5 else 0
			elif click:return
		if key in [KEY_1,KEY_2]:answer=key-KEY_1
		if click or key in [KEY_1,KEY_2,KEY_E,KEY_SPACE,KEY_ENTER]:
			phone_warn=true
			if answer==0:set_value(g,2,0.)
			roll(g)
		return
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		index=posmod(index+(1 if key in [KEY_RIGHT,KEY_D] else -1),3)
		g.snd.fx("tick",-17,.827+index*.12)
	if key in [KEY_1,KEY_2,KEY_3]:index=key-KEY_1
	if key in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
		set_value(g,index,values[index]+(.18 if key in [KEY_UP,KEY_W] else -.18))
		hold_step=.186
	if key in [KEY_HOME]:set_value(g,index,1.)
	if key in [KEY_0,KEY_END]:set_value(g,index,0.)
	if key in [KEY_E,KEY_SPACE,KEY_ENTER]:
		interrogate(g)
		return
	if ev is InputEventMouse:
		var p=point(g,ev.position)
		if ev is InputEventMouseButton:
			if click and absf(p.x)<.453 and p.y>-.27 and p.y<1.29:
				index=clampi(roundi(p.x/.287)+1,0,2)
				held=true
			elif click and button(g.ui).has_point(ev.position):
				interrogate(g)
				return
			elif ev.button_index==MOUSE_BUTTON_LEFT:held=false
			elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
				set_value(g,index,values[index]+(.092 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -.092))
		if held:set_value(g,index,p.y)

func place(g):
	for i in 3:
		var part=g.west.nodes["MixKey"+str(i)]
		part.position.z=LOW-HEIGHT*values[i]
		if i==index:highlighted=g.eye.unproject_position(part.global_position+Vector3.UP*.021)
	for j in range(2):
		var feed=values[1]*.63+values[j*2]*.75+.12*values[2-j*2]
		var v=clampf((.0 if version()!="empty" else .11)+feed*(.738+.136*sin(elapsed*12.62+j)+.244*sin(elapsed*29.13+j*2)+.06*cos(elapsed*47.1)),0.,1.)
		var m=g.west.nodes["Meter"+str(j)]
		m.rotation.y=lerpf(m.rotation.y,.929-v*1.862,.233)
	strength=clampf(values[0]+values[1]+values[2],0.,1.)

func step(g,dt):
	elapsed+=dt
	hold_step-=dt
	if rolling<.0001 and not relay and hold_step<=0.:
		var inc=float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))-float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))
		if inc:set_value(g,index,values[index]+inc*dt*1.286)
	place(g)
	if rolling>0.:
		rolling+=dt
		lamp.light_color=Color("ff7744")
		lamp.light_energy=.851+.11*sin(rolling*7.82)
		if rolling>=2.15:submit(g)

func submit(g):
	g.snd.fx("key",-12,.89)
	g.read.west_mix=selected
	g.read.west_levels=values.duplicate()
	var reply={
	"quiet":["校内广播|示范班，高二三班。","王杰|球台钥匙归咱们了。","周远|谁保管？","王杰|锁抽屉里。拿出来玩扣分。"],
	"live":["校内广播|三班，录音不合要求。请重新上交。","李佳|我听见了。球掉地上的时候，是不是还有人敲了两下？","王杰|球掉花池里了。她隔着窗拿拖把，给勾出来的。"],
	"blend":["王杰|第五十六秒，老田的肚子叫了。","李佳|第五十七秒呢？","王杰|有人问他吃馍不。","周远|剪不掉了。两句话叠一块儿了。"],
	"empty":["校内广播|高二三班，安静十分钟。满分。","周远|录音的两个轮子都没转。","王杰|那它是怎么知道……","校内广播|请未发出声音的同学，依次到院子里认领家长。"],
	"phone":["整栋西楼|爸，你别跑！我刚下课。","田昊|那天我在楼下，自己都听见了。","王杰|我把它洗掉。","田昊|我爸唱的那几句还在吗？那个给我留着。"]}
	var lines=reply[selected]
	if phone_warn and answer==0:
		g.read.west_cut=true
		lines=["王杰|留着这头的话，话筒那头听得见咱们。","田昊父亲|喂？田昊？","周远|叔，您慢慢下来。我在这儿等。"]+lines
	if selected=="live" and g.read.get("west_card")==1:lines.append("李佳|我睡得挺好，真的。你们一停下来，我才以为要打铃了。")
	g.west.book.complete(g,lines)

func button(u):return Rect2(Vector2(u.size.x*.5+421,u.size.y-139),Vector2(222,82))

func draw(u):
	var d=u.press
	var h=u.size.y
	var m=u.size.x*.5
	var p=Vector2(m,h-104)
	var k=values.find(values.max())
	if values[index]>.11 and elapsed-touched<1.53:k=index
	var tone=[d.CHALK,Color("f4a685"),Color("ffd77e")][k]
	
	var top=Vector2(80,72)
	d.print_ink(u,"西楼试音",top,31,d.CHALK,d.sign,0,1)
	d.print_ink(u,"高二三班   ·   课间录音",top+Vector2(0,37),21,d.MINT,d.hand,0,1)
	u.draw_texture_rect(u.grad,Rect2(0,h-229,u.size.x,230),false)
	if relay:
		u.draw_rect(Rect2(0,0,u.size.x,h),Color("05152171"))
		d.print_ink(u,"这一路接着田昊爸爸，录进去全楼都听得见。",p-Vector2(0,64),27,d.CHALK,d.hand,1,1)
		for j in 2:
			var at=p+Vector2(-200 if j==0 else 200,1)
			var c=d.OCHRE if j==answer else d.CHALK
			d.print_ink(u,["1    切到耳机，再录","2    一起录进去"][j],at,30,c,d.hand,1)
			if j==answer:d.rule(u,at+Vector2(-145,17),at+Vector2(145,11),c,2.12)
		d.print_ink(u,"左右选择     E  确认     C  离开",p+Vector2(0,62),21,d.MINT,d.narrow,1)
		return
	if rolling>0.:
		d.print_ink(u,"录音中",p,28,Color("ffb193"),d.sign,1)
		d.rule(u,p+Vector2(-177,32),p+Vector2(177,32),Color("867963"),2.)
		d.rule(u,p+Vector2(-177,32),p+Vector2(-177+354.*rolling/2.15,32),WIRE,4.)
		u.draw_circle(p+Vector2(-66,-8),7.,Color("e84930"))
	else:
		var cap=QUOTE[k][int(elapsed/2.436)%3] if strength>.088 else "推子全关了。表针怎么还在动？"
		d.print_ink(u,cap,p,27,tone,d.hand,1,1,820)
		d.print_ink(u,"拖推子     A D  换路     W S  调音     0  拉到底     C  离开",p+Vector2(0,56),21,d.MINT,d.narrow,1)
		var s=button(u).get_center()
		u.draw_circle(s-Vector2(59,8),8.,Color("eb6943"))
		d.print_ink(u,"E   录下",s+Vector2(15,0),30,d.CHALK,d.sign,1)
		for j in [-1,1]:
			var at=highlighted+Vector2(j*81,0)
			u.draw_polyline(PackedVector2Array([at+Vector2(j*12,-8),at,at+Vector2(j*12,8)]),WIRE,2.35,true)
		d.print_ink(u,NAME[index]+"  "+str(roundi(values[index]*100)),Vector2(u.size.x-81,74),27,WIRE,d.hand,2,1)
