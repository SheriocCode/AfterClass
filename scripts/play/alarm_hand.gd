extends RefCounted
# Two tests on a real bench. Release together, compare the passage of
# the weights, choose the alarm on the three pins. No timed button press.
const Shop=preload("res://scripts/world/watch_shop.gd")
const Beat=Shop.Beat
const STEP=Beat.MIDDLE
const WHITE=Color("eee5ca")
const BLUE=Color("c0dfd0")
const GOLD=Color("f3c079")
const HAND=Color("222521")
var shop
var rest=[]
var slot=0
var attempts=0
var hand=false
var measuring=false
var passed=false
var ready=false
var duration=.0
var alarm=0
var dial=false
var dragging=false
var pointer=Vector2(-2.,-2.)
var testing=.0
var undo=[]
var chimes=.0

func begin(g,where):
	shop=where
	rest=[g.player.transform,g.eye.transform,g.eye.fov,g.focusing,g.girl.visible]
	g.ui.game=self
	g.girl.hide()
	g.ui.dot=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	slot=0
	alarm=0
	attempts=0
	hand=false
	passed=false
	measuring=false
	tested_clear()
	dial=false
	cancel_press()
	pointer=Vector2(-2.,-2.)
	chimes=.0
	undo=[]
	bench(g)
	trial(g)

func bench(g):
	g.hold_view(Shop.HERE+Vector3(.0,-.204,.278),Shop.HERE+Vector3(.0,1.266,-1.076),45.9)
	shop.parts.Alarm.rotation.z=-.27*PI
	shop.plate.text="待  调"

func cancel_press():
	dragging=false

func tested_clear():
	duration=.0
	ready=false
	testing=.0

func trial(g):
	if dial or passed:return
	testing=.0
	duration=.0
	attempts+=1
	measuring=true
	shop.set_pair(.0,STEP,slot)
	g.snd.fx("pin",-18.,.72)

func change(g,n,save=true):
	if dial or passed or n==slot:return
	if save:undo.append(slot)
	slot=clampi(n,0,Beat.SLOTS-1)
	hand=false
	trial(g)

func set_alarm(g,new_value):
	var n=clampi(new_value,-15,15)
	if n==alarm:return
	alarm=n
	shop.ring_at(alarm)
	g.snd.fx("pin",-22.,1.14 if n in Beat.TIMES else 1.69)

func close(g,keep):
	cancel_press()
	if keep:g.read.watch_time=alarm
	else:g.pending="watchdesk"
	g.ui.game=null
	g.ui.dot=true
	g.player.transform=rest[0]
	g.eye.transform=rest[1]
	g.eye.fov=rest[2]
	g.focusing=rest[3]
	g.girl.visible=rest[4]
	rest.clear()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if keep:
		shop.plate.text="取  走"
		g.play_lines("bell_unhook")
	else:
		shop.plate.text="等  取"
		shop.parts.Alarm.rotation.z=-.27*PI
		g.ui.tip("再试试，或者撩起门帘回去。",3.5)
		g.advance()

func choose_time(g):
	dial=true
	ready=false
	cancel_press()
	g.snd.fx("pin",-19.,1.215)
	g.hold_view(Shop.HERE+Vector3(.303,-.03,-.096),Shop.HERE+Vector3(.303,1.49,-1.06),37.2)
	alarm=0
	shop.ring_at(alarm)
	shop.plate.text="待  取"

func step(g,dt):
	chimes=maxf(0.,chimes-dt)
	if ready:
		testing+=dt
		if testing>1.05:choose_time(g)
	if not measuring and not passed:
		shop.set_pair(duration,STEP,slot)
		return
	var prev=duration
	duration+=dt
	shop.set_pair(duration,STEP,slot)
	for n in 2:
		var which=slot if n else STEP
		var beat=Beat.passed(duration,which)
		if Beat.passed(prev,which)!=beat:
			var db=(-24. if dial else -12.) if n==0 else (-27. if dial else -14.)
			g.snd.fx("lo_tick" if n==0 else "hi_tick",db,1. if beat%2 else .886)
	if measuring and Beat.enough(duration,slot):
		measuring=false
		testing=.0
		if Beat.compare_beats(slot)==0:
			passed=true
			ready=true
			shop.plate.text="合  拍"
			g.snd.fx("pin",-16.,1.327)
		else:shop.plate.text="快  了" if slot<STEP else "慢  了"

func knobs(g,pixel):
	var origin=g.eye.project_ray_origin(pixel)-Shop.HERE
	var direction=g.eye.project_ray_normal(pixel)
	if absf(direction.z)<.001:return Vector2(88.,88.)
	var point=origin+direction*((Shop.DIAL.z-origin.z)/direction.z)
	return Vector2(point.x-Shop.DIAL.x,point.y-Shop.DIAL.y)

func on_hand(g,pos):
	var v=knobs(g,pos)
	if dial:
		if not dragging and (v.length()>.263 or v.y<-.065):return
		if v.length()<.034:return
		dragging=true
		var minutes=roundi(atan2(v.x,maxf(.0,v.y))*60./TAU)
		if absi(minutes)<=1:minutes=0
		elif absi(minutes)>=14:minutes=15*signi(minutes)
		set_alarm(g,minutes)
	elif not passed:
		if not dragging and (absf(v.x)>.203 or v.y>-.233 or v.y<-.628):return
		dragging=true
		var d=Vector2(v.x,v.y+Shop.DIAL.y-Beat.HEIGHT).length()
		change(g,clampi(roundi((d-Beat.BAR)/Beat.STEP)+STEP,0,Beat.SLOTS-1))

func controls():
	if dial:return [[KEY_LEFT,"←   早一刻"],[KEY_RIGHT,"→   迟一刻"],[KEY_SPACE,"空格   试铃"],[KEY_E,"E   挂回去" if alarm in Beat.TIMES else "E   贴准红点"],[KEY_X,"X   放下"]]
	if passed:return [[KEY_E,"E   定饭点"],[KEY_X,"X   放下"]]
	var menu=[[KEY_UP,"↑   往上"],[KEY_DOWN,"↓   往下"],[KEY_SPACE,"空格   重试"]]
	if not undo.is_empty():menu.append([KEY_Z,"Z   退回"])
	menu.append_array([[KEY_F,"F   她来调"],[KEY_X,"X   放下"]])
	return menu

func seat(u,i,n):
	var span=minf(float(n)*212.,u.size.x-36.)
	return Rect2(u.size.x*.5+span*(float(i)/n-.5),u.size.y-60.,span/n,55.)

func hit(u,pos):
	var row=controls()
	for i in row.size():
		if seat(u,i,row.size()).has_point(pos):return i
	return -1

func input(g,ev,k,click):
	if ev is InputEventMouse:
		pointer=ev.position
		var over=hit(g.ui,pointer)
		if click and over>=0:k=controls()[over][0]
		elif ev is InputEventMouseButton:
			if not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:cancel_press()
			if not ev.pressed:return
			match ev.button_index:
				MOUSE_BUTTON_WHEEL_UP:k=KEY_UP
				MOUSE_BUTTON_WHEEL_DOWN:k=KEY_DOWN
				MOUSE_BUTTON_RIGHT:k=KEY_Z
				MOUSE_BUTTON_LEFT:on_hand(g,pointer)
		elif dragging:on_hand(g,pointer)
	if not k:return
	if k==KEY_X:
		close(g,false)
		return
	if dial:
		match k:
			KEY_LEFT,KEY_A:set_alarm(g,-15 if alarm<=0 else 0)
			KEY_RIGHT,KEY_D:set_alarm(g,15 if alarm>=0 else 0)
			KEY_S,KEY_DOWN:set_alarm(g,alarm+1)
			KEY_W,KEY_UP:set_alarm(g,alarm-1)
			KEY_Z,KEY_R,KEY_BACKSPACE:set_alarm(g,0)
			KEY_F,KEY_SPACE:
				if chimes<=.0:
					g.snd.fx("mess_bell" if alarm<=0 else "late_bell",-16.,1.-alarm*.005)
					chimes=1.36
			KEY_ENTER,KEY_KP_ENTER,KEY_E:
				if alarm in Beat.TIMES:close(g,true)
				else:set_alarm(g,roundi(alarm/15.)*15)
	elif ready:
		if k in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:choose_time(g)
	elif not passed:
		match k:
			KEY_UP,KEY_W:change(g,maxi(0,slot-1))
			KEY_DOWN,KEY_S:change(g,mini(6,slot+1))
			KEY_Z,KEY_BACKSPACE:
				if undo.size():change(g,undo.pop_back(),false)
			KEY_E,KEY_R,KEY_SPACE,KEY_ENTER:trial(g)
			KEY_F:
				if slot!=STEP:change(g,STEP)
				elif not measuring:trial(g)
				hand=true

func ticks(u,x,y,width):
	# A line in each of their hands, written one stroke as each bob crosses.
	var px=25 if u.large else 22
	var scale=width/3.37
	for j in 2:
		var level=y+49.*j
		var col=GOLD if j else BLUE
		var n=slot if j else STEP
		u.say("我" if j else "她",Vector2(x,level+7.),px,col,1,true)
		var edge=Vector2(x+23.,level)
		var last=edge+Vector2(minf(duration,3.37)*scale,.0)
		u.draw_line(edge,last,HAND,4.,true)
		u.draw_line(edge,last,Color(col,.72),1.7,true)
		for i in mini(6,Beat.passed(duration,n)):
			var t=(PI*.5+i*PI)/Beat.omega(n)
			if t>3.37:break
			var pt=edge+Vector2(t*scale,.0)
			var a=pt+Vector2(-2.,10.)
			var b=pt+Vector2(2.,-11.-(i%2)*2.)
			u.draw_line(a,b,HAND,5.,true)
			u.draw_line(a,b,col,2.6,true)
			if duration-t<.141:u.draw_circle(pt,5.,col)

func draw(u):
	var mid=u.size.x*.5
	var y=u.size.y
	var tall=u.large
	var line=""
	if not dial:
		if passed:line="两行记号对齐了。"
		elif hand:line="她伸出手，按住铜片。现在听。"
		elif not measuring:line="右边快了，把黄铜片往下移。" if slot<STEP else "右边慢了，把黄铜片往上移。"
		elif attempts>1:line="看两行记号，哪只摆先过中线？"
		else:line="让右边的摆跟上她的。上下挪动黄铜片，再听听。"
		var spare=mid-y*.417
		var wide=clampf(spare-86.,113.,203.)
		if spare>143.:ticks(u,(spare-wide)*.36,y*.531,wide)
	else:
		var i=Beat.TIMES.find(alarm)
		line="把红针拨到九、十二或三，挑个喊吃饭的点儿。"
		if i>=0:line=Beat.WORDS[i]
		var mark=Beat.DIAL[i] if i>=0 else "%02d:%02d"%[11 if alarm<0 else 12,posmod(alarm,60)]
		var x=mid+minf(mid*.62,y*.528)
		u.say("饭   铃",Vector2(x,y*.561),27 if tall else 24,WHITE,1,true)
		u.say(mark,Vector2(x,y*.663),58 if tall else 51,GOLD,1,true)
		if chimes>.0:
			var k=.5 if alarm>0 else .233
			for j in 2:
				var dt=1.36-chimes-j*k
				if dt>=.0 and dt<.71:
					u.draw_arc(Vector2(x,y*.695),13.+29.*dt,.1,PI-.1,20,Color(WHITE,1.-dt/.71),2.7,true)
	u.draw_texture_rect(u.grad,Rect2(0,y-163.,u.size.x,163.),false)
	u.say(line,Vector2(mid,y-71.),29 if tall else 25,WHITE,1,true)
	var row=controls()
	for i in row.size():
		var pos=seat(u,i,row.size())
		var col=GOLD if pos.has_point(pointer) or row[i][0]==KEY_E else BLUE
		u.say(row[i][1],Vector2(pos.get_center().x,y-27.),25 if tall else 22,col,1,true)
