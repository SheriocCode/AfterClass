extends RefCounted
# An idle childhood game in the window. The imaginary runner is projected
# from the actual top rail and the same eight reflectors seen from the bus.
const Line=preload("res://scripts/world/conductor.gd")
const Ink=preload("res://scripts/play/pencil_kid.gd")
const PACE=3.89
const SPLIT=26.12
const SLOW=34.58
const END=Line.FINISH
const RAIL=Line.TRACK
const PLAYER=-.864
const GRAVITY=13.97
var lane
var old=[]
var live=false
var moving=false
var preview=.0
var elapsed=0.
var distance=0.
var pace=.0
var jump=.0
var dy=.0
var marks=[]
var next=0
var recover=0.
var assisted=false
var holding=false
var buffer=.0
var follow=.0
var gone=false
var waited=false
var at_end=false
var slow_time=.0
var settle=.0
var foot_timer=.0
var spot
var unit=1.
var ash=[]
var steps=0
var num=0

func begin(g):
	live=true
	moving=false
	lane=g.last_bus.lane
	old=[g.player.transform,g.eye.transform,g.eye.fov,g.room.env.ambient_light_energy,g.room.env.fog_density,g.term.motor.light_energy,
		g.room.env.fog_light_color,g.room.env.ambient_light_color,g.snd.air.volume_db,g.last_bus.hum.volume_db]
	lane.arrive()
	lane.travel(0.)
	preview=0.
	elapsed=0.
	at_end=false
	settle=0.
	distance=0.
	pace=.0
	jump=0.
	dy=0.
	marks=[]
	next=0
	recover=0.
	assisted=false
	holding=false
	buffer=0.
	follow=0.
	gone=false
	waited=false
	slow_time=0.
	foot_timer=0.
	steps=0
	num=0
	ash.clear()
	g.ui.game=self
	g.ui.bike_talk=0.
	g.ui.date_time=0.
	g.ui.hint_time=0.
	g.ui.action=""
	g.room.env.fog_density=.0141
	g.room.env.fog_light_color=Color("839197")
	g.term.motor.light_energy=.47
	g.room.env.ambient_light_color=Color("dad7be")
	g.room.env.ambient_light_energy=.583
	g.hold_view(Line.SEAT+Vector3(0,.245,.374),Line.SEAT+Vector3(0,1.605,6.),57.)
	g.snd.fx("chair",-16,1.267)
	g.snd.air.volume_db=-28.
	g.last_bus.hum.volume_db=-23.
	measure(g)

func measure(g):
	var at=lane.root.to_global(RAIL+Vector3(distance,0.,0.))
	spot=g.eye.unproject_position(at)
	unit=spot.distance_to(g.eye.unproject_position(at+Vector3.UP))

func cancel_press():
	holding=false
	buffer=0.

func input(g,e,k,click):
	if not live:return
	if k in [KEY_F,KEY_C]:
		finish(g,at_end)
		return
	if at_end:
		if click or k in [KEY_SPACE,KEY_E,KEY_ENTER]:finish(g,true)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:holding=e.pressed
	if e is InputEventKey and e.keycode in [KEY_S,KEY_DOWN]:holding=e.pressed
	if k==KEY_E:assisted=not assisted
	if click or k in [KEY_SPACE,KEY_W,KEY_UP,KEY_ENTER,KEY_E]:
		if moving:
			if k!=KEY_E:buffer=.17
		else:
			moving=true
			g.snd.fx("tick",-13,.842)
			g.snd.fx("engine",-17,.774)

func leap(g):
	buffer=0.
	dy=5.34
	recover=0.
	g.snd.fx("pencil",-14,1.17 if steps%2 else 1.31)
	var x=distance+PLAYER
	if marks.size()<44:marks.append(snappedf(x,.025))

func land(g,fall):
	if fall:
		g.snd.fx("flick",-13,.697)
		recover=.264
	else:g.snd.fx("step",-18,1.341)
	var x=distance+PLAYER
	for j in 5:
		ash.append([Vector2(x,.007),Vector2(-.047-j*.27,.619+.314*sin(j*3.983)),.0])

func chase(g,dt):
	var reach=distance+PLAYER
	# The other child only appears in the second stretch. Their satchel
	# catches at a post. Slowing down here can bring the two drawings together.
	if distance>16. and not gone:
		if distance<SPLIT:follow=lerpf(3.7,.793,smoothstep(16.,SPLIT,distance))
		elif distance<SLOW:follow=.793
		elif waited:follow=move_toward(follow,-.633,dt*.892)
		else:
			slow_time+=dt
			if slow_time<.68:follow+=pace*dt*.567
			elif holding:follow-=dt*2.38
			elif slow_time>4.12:follow+=dt*2.29
			else:follow+=dt*.203
			if follow<.92 and holding:
				waited=true
				g.snd.fx("note",-15,1.265)
			elif follow>3.89:
				gone=true
				g.snd.fx("tick",-21,.619)
	if next<Line.POSTS.size():
		var diff=Line.POSTS[next]-reach
		if assisted and diff<maxf(.41,.334*pace) and diff>0. and jump<.01:buffer=.22
		if diff<=.0:
			if jump>=.441:
				num+=1
				g.snd.fx("tin",-26,1.032+next*.081)
			else:
				dy=1.713
				land(g,true)
			next+=1
	if buffer>0.:
		if jump<=.002 and dy<=.01:leap(g)
		else:buffer-=dt
	if dy!=0. or jump>0.:
		jump+=dt*dy-.5*dt*dt*GRAVITY
		dy-=dt*GRAVITY
		if jump<=0.:
			jump=0.
			if dy< -3.:land(g,false)
			dy=0.
	recover=maxf(0.,recover-dt)
	for a in ash:
		a[0]+=a[1]*dt
		a[1].y-=dt*3.31
		a[2]+=dt
	while not ash.is_empty() and ash[0][2]>.38:ash.pop_front()
	foot_timer-=pace*dt
	if foot_timer<0.:
		if jump<.02:g.snd.fx("tick",-25,.783+(steps%3)*.116)
		steps+=1
		foot_timer+=.929

func step(g,dt):
	if not live:return
	preview+=dt
	if not moving:return
	if at_end:
		settle+=dt
		if settle>4.57:finish(g,true)
		return
	elapsed+=dt
	var end_slow=smoothstep(0.,4.,END-distance)
	var want=lerpf(.987,PACE,end_slow)
	if holding and not waited and not gone and distance>=SLOW-.87 and distance<SLOW+19.:want=.79
	pace=move_toward(pace,want,dt*10.14)
	var d=pace*dt
	distance=minf(END,distance+d)
	g.last_bus.hum.pitch_scale=.884+.26*(pace/PACE)
	lane.travel(distance)
	lane.paint.set_shader_parameter("sway",.216*pace/PACE if g.bob else 0.)
	lane.paint.set_shader_parameter("coast",elapsed)
	if g.bob:
		g.eye.rotation.x=old_pitch()+.00166*sin(elapsed*11.839)*pace/PACE
		g.eye.position.y=1.58+.00254*sin(elapsed*8.7)
	measure(g)
	chase(g,dt)
	if distance>=END:
		at_end=true
		pace=0.
		jump=0.
		g.snd.fx("brake",-13,.891)
		g.snd.fx("chime",-15,.898)

func old_pitch():
	return atan2(1.605-1.825,6.-.374)

func finish(g,complete):
	if not live:return
	live=false
	g.ui.game=null
	g.player.transform=old[0]
	g.eye.transform=old[1]
	g.eye.fov=old[2]
	g.room.env.ambient_light_energy=old[3]
	g.room.env.fog_density=old[4]
	g.term.motor.light_energy=old[5]
	g.room.env.fog_light_color=old[6]
	g.room.env.ambient_light_color=old[7]
	g.snd.air.volume_db=old[8]
	g.last_bus.hum.volume_db=old[9]
	g.last_bus.hum.pitch_scale=.921
	g.focusing=false
	lane.arrive()
	g.snd.fx("chair",-16,.72)
	if complete:
		g.read["rail_wait"]=waited
		g.read["rail_marks"]=marks.duplicate()
		g.read["rail_posts"]=num
		if waited:
			g.timeline+=["周远|她先跑到了，在站牌那儿系鞋带。","周远|隔着一块玻璃，我才发现她跟我穿的是一样的鞋。"]
		else:
			g.timeline+=["周远|车停了。后头还有一个，跑到半路就不见了。","司机|你是找谁呢？","周远|没。找站牌。"]
	g.ui.tip("红色下车铃在后门边。",4.56)
	g.advance()

func position_at(dx,y):
	return spot+Vector2(dx,-y)*unit

func print_line(u,txt,x,y,px,c):
	u.press.print_ink(u,txt,Vector2(x,y),px,c,u.press.hand,1,2)

func draw(u):
	if not live:return
	var d=u.press
	var w=u.size.x
	var h=u.size.y
	var moving_amt=clampf(pace/PACE,0.,1.)
	var size=unit*.00956
	for a in ash:
		var p=position_at(a[0].x-distance,a[0].y)
		u.draw_circle(p,1.7,Color(d.OCHRE,1.-a[2]*2.61),true)
	if not gone and distance>16. and follow<3.60:
		var behind=distance+PLAYER-follow
		var hop=0.
		for x in Line.POSTS:
			if x==Line.POSTS[4] and not waited:continue
			var a=absf(x-behind)/1.491
			if a<1.:hop=.962*(1.-a*a)
		var delay=clampf(1.-slow_time*1.4,0.,1.) if slow_time>0. and not waited else 0.
		var rear=position_at(PLAYER-follow,hop)
		Ink.draw(u,rear,size*.966,behind/1.838,hop,moving_amt*.94,true,delay,at_end and waited)
	var at=position_at(PLAYER,jump)
	Ink.draw(u,at,size,distance/1.881,jump,moving_amt,false,clampf(recover/.264,0.,1.))
	u.draw_texture_rect(u.grad,Rect2(0,h-192,w,193),false)
	var note=""
	if not moving:
		note="小时候，我老跟车窗上这个小人比赛。"
	elif distance<12.4:note="红牌子，跳过去。碰着了也接着跑。"
	elif distance>18. and distance<24.:note="今天，后头还有一个。"
	elif distance>=SLOW and not gone and not waited:note="她书包挂住了。"
	elif waited and slow_time<3.8 and distance<SLOW+9.:note="她跟上来了。"
	elif at_end:note="和平街。"
	if note!="":print_line(u,note,w*.5,h-108,29,d.CHALK)
	var hint="空格 / 左键    跑起来        E    帮我跳        C    离开窗边"
	if moving:hint="空格 / 左键    跳        E    "+("自己跳" if assisted else "帮我跳")+"        C    离开窗边"
	if moving and distance>=SLOW-.91 and not gone and not waited:
		hint="按住 S 或右键    等一等          空格    跳          C    离开窗边"
	if at_end:hint="E    起来，准备下车"
	print_line(u,hint,w*.5,h-47,24,d.OCHRE if not gone and not waited and distance>=SLOW else d.MINT)
