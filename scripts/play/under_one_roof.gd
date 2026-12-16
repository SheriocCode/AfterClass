extends RefCounted
# Input, stride and diegetic call / response. Wet sleeves and the phrase
# are committed together only when the player answers at the school gate.
const Yard=preload("res://scripts/world/rain_path.gd")
const Drops=Yard.WALK
const Pans=preload("res://scripts/audio/pans.gd")
const P=Yard.P
const WHITE=Color("eee6cc")
const PALE=Color("bbd4c7")
const GOLD=Color("eac389")
const STRIP=["红","白","青"]
const ROAD=0
const TURN=1
const LISTEN=2
const PLAY=3
const ECHO=4
const AGAIN=5
const BACK=6
var yard
var keys={}
var notes=[]
var route=[]
var marks=[]
var hand=false
var together=false
var point=.0
var lean=.34
var target=.34
var speed=.0
var step_at=.34
var mode=0
var wait=.0
var at_shelter=false
var clock=.0
var where=.0
var view
var loop=0
var beat=.0
var now=-1
var pulse=.0
var hover=-1
var slots=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]

func begin(g,room):
	yard=room
	g.ui.game=self
	g.ui.dot=false
	g.ui.date_time=.0
	g.focusing=true
	g.eye.fov=71.7
	cancel_press()
	mode=ROAD
	step_at=.34
	point=.0
	lean=.356
	target=lean
	wait=.0
	clock=.0
	speed=.0
	at_shelter=false
	hand=false
	together=false
	notes=[]
	route=[]
	marks=[]
	pulse=.0
	hover=-1
	g.snd.fx("paper",-13.,.616)
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	move(g,.0)

func cancel_press():
	keys.clear()

func pointer():
	return mode in [LISTEN,PLAY,ECHO,AGAIN]

func is_down(a,b):
	return keys.has(a) or keys.has(b)

func move(g,dt):
	var walking=is_down(KEY_W,KEY_UP) or together
	var braking=is_down(KEY_S,KEY_DOWN)
	speed=move_toward(speed,1.407 if walking and not braking else .0,dt*4.726)
	var old=point
	point=minf(Drops.GATE,point+speed*dt)
	var sideways=int(is_down(KEY_D,KEY_RIGHT))-int(is_down(KEY_A,KEY_LEFT))
	if sideways!=0:
		target=clampf(target+.792*dt*sideways,-.139,.846)
		hand=false
	if hand:target=Drops.beside(point)*.5-Drops.breeze(point)
	var previous=lean
	lean=move_toward(lean,target,dt*1.752)
	Drops.pass_posts(route,old,point,previous,lean)
	if point>=step_at:
		step_at+=.608
		g.snd.fx("step",-19.,1.159 if route.size()%2 else .976)
	if old<15.897 and point>=15.897:g.snd.fx("bell",-22.,.667)
	yard.under(g,Drops.beside(point),point,lean,hand)
	g.girl.stride=speed*.682
	var heave=sin(point*9.332)*speed*.007 if g.bob else .0
	var glance=smoothstep(5.1,8.6,point)*(1.-smoothstep(10.92,13.49,point))
	g.player.position=P+Vector3(.0,heave,-point)
	g.eye.position.y=1.58
	g.player.rotation.y=-.167-glance*.526
	g.eye.rotation.x=-.063-glance*.116
	if point==Drops.GATE:
		finish(g,true)
		return
	if not at_shelter and Drops.cover(point) and speed<.18:
		wait+=dt
		if wait>=.615:turn(g)
	else:wait=.0

func turn(g):
	at_shelter=true
	together=false
	cancel_press()
	speed=.0
	mode=TURN
	where=point
	clock=.0
	view=[g.player.rotation.y,g.eye.rotation.x,g.eye.fov]
	yard.parts.SharedRoof.hide()
	g.girl.stride=.0
	g.girl.rotation.y=-PI*.5
	g.girl.position=P+Vector3(.751,.0,-Drops.SHELTER-1.969)
	g.girl.following=true
	g.girl.update_contact()

func focus(g,dt):
	clock+=dt
	var k=smoothstep(.0,.843,clock)
	if mode==BACK:k=1.-k
	point=lerpf(where,Drops.SHELTER,k)
	g.player.position=P+Vector3(.486*k,-.169*k,-point)
	g.player.rotation.y=lerpf(view[0],-PI*.5,k)
	g.eye.rotation.x=lerpf(view[1],-.354,k)
	g.eye.fov=lerpf(view[2],50.4,k)
	if clock<.843:return
	clock=.0
	if mode==BACK:
		mode=ROAD
		move(g,.0)
		return
	targets(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	phrase(false)

# The user may change window size or toggle fullscreen mid-phrase.
# Use the same world anchors for the labels, click areas and ripples.
func targets(g):
	for i in 3:
		var p=yard.parts["Pan"+str(i)].global_position+Vector3.UP*(Yard.HEIGHT[i]-.207)
		slots[i]=g.eye.unproject_position(p)

func phrase(ours):
	mode=ECHO if ours else LISTEN
	loop=0
	beat=.45
	marks=[]
	now=-1

func note(g,index,soft=false):
	yard.hit(index)
	Pans.strike(g.snd,index,-13. if soft else -10.)
	now=index
	pulse=.45

func tap(g,index):
	if mode!=PLAY:return
	notes.append(index)
	note(g,index)
	if notes.size()==4:phrase(true)

func go_on(g):
	if notes.size()<4:notes=[]
	mode=BACK
	hover=-1
	clock=.0
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func beat_step(g,dt):
	beat-=dt
	if beat>.0:return
	if loop==4:
		if mode==ECHO:mode=AGAIN
		else:mode=PLAY
		return
	var n=notes[loop] if mode==ECHO else Drops.CALL[loop]
	marks.append(n)
	note(g,n,true)
	beat+=Drops.GAP[loop]
	loop+=1

func step(g,dt):
	pulse=maxf(.0,pulse-dt)
	if pointer():targets(g)
	match mode:
		ROAD:move(g,dt)
		TURN,BACK:focus(g,dt)
		LISTEN,ECHO:beat_step(g,dt)

func finish(g,keep):
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	g.girl.stride=.0
	g.girl.following=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not keep:
		g.read.erase("eaves")
		g.timeline=[]
		g.pending="eaves"
		point=.0
		g.eye.fov=66.
		yard.idle(g)
		g.advance()
		return
	g.girl.position=P+Vector3(.691,.0,-point-.849)
	g.girl.rotation.y=-.72
	g.girl.update_contact()
	g.hold_view(P+Vector3(.249,.0,-point+.557),g.girl.position+Vector3.UP*1.381,51.)
	yard.parts.SharedRoof.position=Vector3(-.431,1.189,-point-.276)
	yard.parts.SharedRoof.rotation=Vector3(.0,.252,-.246)
	g.timeline=Drops.LINE[Drops.sleeves(route)]+g.timeline
	g.advance()

func commit(r,choice):
	r.rain_reply=choice
	r.rain_path=route.duplicate()
	r.rain_beats=notes.duplicate()

func input(g,ev,k,click):
	if ev is InputEventKey and not ev.echo:
		if ev.pressed:keys[ev.keycode]=true
		else:keys.erase(ev.keycode)
	if k==KEY_C:
		finish(g,false)
		return
	if mode==ROAD:
		if k in [KEY_S,KEY_DOWN,KEY_W,KEY_UP]:together=false
		if k==KEY_E:
			together=not together
			hand=together
		if ev is InputEventMouseMotion and absf(ev.relative.x)>.61 and not g.testing:
			target=clampf(target+ev.relative.x*.00248,-.139,.846)
			hand=false
		return
	if not pointer():return
	if ev is InputEventMouse:
		targets(g)
		hover=-1
		for i in 3:
			var label=slots[i]-Vector2(.0,g.ui.size.y*.153+9.)
			if slots[i].distance_to(ev.position)<g.ui.size.y*.157 or label.distance_to(ev.position)<32.:hover=i
		if click and hover!=-1:
			tap(g,hover)
			return
	if k in [KEY_W,KEY_UP]:
		go_on(g)
		return
	if k==KEY_H:
		notes=[]
		phrase(false)
		return
	if k==KEY_E and mode in [LISTEN,PLAY]:
		notes=Drops.CALL.duplicate()
		phrase(true)
		return
	if mode==AGAIN and k in [KEY_Z,KEY_BACKSPACE]:
		mode=PLAY
		notes=[]
		return
	if mode!=PLAY:return
	if k in [KEY_Z,KEY_BACKSPACE] and not notes.is_empty():notes.pop_back()
	if k>=KEY_1 and k<=KEY_3:tap(g,k-KEY_1)

func words():
	if point<3.8:return "赵小满   你拿稳点，别又把我头发卷进去了。"
	if point<7.3:return "赵小满   听见没？收发室门口，拿仨盆接水呢。"
	if point<Drops.DRY_TO and not at_shelter:return "按 S 停在棚下，听她敲盆。" if together else "松开 W，在雨棚下停一下。"
	if point<15.6:return "赵小满   下回我在窗户上这么敲，你就知道是谁了。" if not notes.is_empty() else "周远   雨里那几个白点，怎么越走越多。"
	if point<19.4:return "校内广播   同一把伞下，只准填一个姓名。"
	if point<23.5:return "赵小满   你看。把咱俩的家长都叫来了。"
	return "赵小满   伞给我。我去签。"

func draw(u):
	var mid=u.size.x*.5
	var h=u.size.y
	var line=words()
	var keys_line="按住 W 走     A D 或鼠标左右偏伞     E 让她带路     C 回楼里"
	if together:keys_line="S 停下     A D 自己举伞     E 自己走     C 回楼里"
	if mode==ROAD:
		if not Drops.cover(point):
			var wet=Drops.sign_of_rain(point,lean)
			if wet:
				var p=Vector2(mid+(-1. if wet==1 else 1.)*minf(mid*.71,379.),h-134.)
				u.say("我的左肩" if wet==1 else "她的右肩",p,22 if u.large else 20,PALE,1,true)
				for j in 3:
					var a=p+Vector2(-13.+13.*j,-47.+fmod(32.*yard.clock+5.*j,14.))
					u.draw_line(a,a+Vector2(-1.7,7.),PALE,1.3,true)
	elif not pointer():return
	else:
		line="赵小满   听好啊，认准我敲的是哪个。"
		keys_line="H 再听一遍     E 一起敲     W 接着走     C 回楼里"
		if mode==PLAY:
			line="回她四声。跟她敲一样的，或者自己来一段。"
			keys_line="点盆或按 1 2 3     Z 退一声     H 再听     E 一起敲     W 走"
		if mode==ECHO:line="赵小满   等下，我试试你这个。"
		if mode==AGAIN:
			line="赵小满   一模一样。你刚才还说没听清。" if notes==Drops.CALL else "赵小满   嗯。你的这四声，我也认得了。"
			keys_line="Z 换个敲法     H 再听她敲     W 接着走     C 回楼里"
		if mode!=LISTEN:
			phrase_row(u,mode,notes,marks)
		else:phrase_row(u,mode,marks,[])
		for i in 3:
			var p=slots[i]
			var hue=GOLD if i==hover or (i==now and pulse>.0) else WHITE
			var start=p-Vector2(.0,h*.153)
			u.say(str(i+1),start,29 if u.large else 25,hue,1,true)
			u.draw_arc(start+Vector2(1.,-9.),20.,.198,TAU-.38,25,hue,1.272,true)
			if i==now and pulse>.0:
				var r=(.056+.193*(.45-pulse))*h
				u.draw_arc(p,r,-.193,PI*1.074,48,Color(GOLD,pulse*2.),2.748,true)
	u.draw_texture_rect(u.grad,Rect2(.0,h-177.,u.size.x,177.),false)
	u.say(line,Vector2(mid,h-79.),29 if u.large else 26,GOLD if point>=15.6 and point<19.4 else WHITE,1,true)
	u.say(keys_line,Vector2(mid,h-31.),24 if u.large else 21,PALE,1,true)

func phrase_row(u,part,values,after):
	var mid=u.size.x*.5
	var y=u.size.y*.117
	u.say("小 满" if part==LISTEN else "周 远",Vector2(mid-144.,y),24,WHITE,1,true)
	for i in 4:
		var col=GOLD if (part==LISTEN or part==PLAY) and i==values.size()-1 or (part==ECHO and i==after.size()-1) else WHITE
		var p=Vector2(mid-64.+i*59.,y+sin(2.71*i)*2.72)
		var face=STRIP[values[i]] if i<values.size() else "﹏"
		u.say(face,p,28 if u.large else 25,col,1,true)
		if part==PLAY:u.say(STRIP[Drops.CALL[i]],p+Vector2(0,31),21,PALE,1,true)
	if part==PLAY:u.say("小 满",Vector2(mid-144.,y+32.),20,PALE,1,true)
