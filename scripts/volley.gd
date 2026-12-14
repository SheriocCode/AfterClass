extends RefCounted
# A 40 mm ball, a concrete surface, one bounce on the receiving side. A return
# can be prepared before the contact window. No lives, scores or required win.
const MID=Vector3(10.8,0,6.211)
const HAND=1.256
const BOUNCE=.624
const HEIGHT=.784
const G=9.81
const TRACK=[-.042,.314,-.271,.184,-.444,.33,-.118,.292]
var bat
var ball
var shade
var position=Vector3.ZERO
var velocity=Vector3.ZERO
var rest
var before
var bounced=false
var going=false
var over=false
var faults=0
var returns=0
var speed=0.
var age=0.
var clock=0.
var aim=.0
var target=0.
var assist=false
var wait_ball=.0
var swinging=0.
var ready=0.
var incoming=0.
var lead=.0
var line=""
var time_left=0.
var done=false
var cue=Vector2.ZERO
var fired=false
var near_table=false

func build(g):
	bat=g.west.nodes.Blade
	rest=bat.transform
	ball=MeshInstance3D.new()
	ball.mesh=SphereMesh.new()
	ball.mesh.radius=.020
	ball.mesh.height=.040
	ball.mesh.radial_segments=14
	ball.mesh.rings=9
	ball.layers=3
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("ffbd4a")
	mat.emission_enabled=true
	mat.emission=Color("f78c24")
	mat.emission_energy_multiplier=.781
	ball.material_override=mat
	g.west.root.add_child(ball)
	shade=MeshInstance3D.new()
	shade.mesh=QuadMesh.new()
	shade.mesh.size=Vector2(.05,.05)
	shade.rotation.x=-PI*.5
	var m=ShaderMaterial.new()
	m.shader=preload("res://scripts/ball_mark.gdshader")
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.material_override=m
	g.west.root.add_child(shade)

func begin(g):
	if not ball:build(g)
	ball.show()
	faults=0
	returns=0
	assist=false
	over=false
	done=false
	fired=false
	clock=0.
	swinging=0.
	ready=0.
	aim=0.
	target=0.
	before=g.west.chime
	g.west.chime=1800.
	g.hold_view(g.west.CENTER+MID+Vector3(.01,-.044,2.162),g.west.CENTER+MID+Vector3(0.,.926,.18),53.)
	reset(1.12)
	write("球过网，往落点挪。弹起来再接。",3.243)
	animate(g)

func end(g):
	ball.hide()
	shade.hide()
	bat.transform=rest
	g.west.chime=maxf(before,2.)
	ready=0.
	swinging=0.

func write(txt,time):
	line=txt
	time_left=time

func reset(delay):
	wait_ball=delay
	position=Vector3(.023,1.078,-HAND)
	velocity=Vector3.ZERO
	bounced=false
	going=false
	over=false
	ready=0.
	lead=0.

func launch(g,to_player):
	var to=TRACK[returns%TRACK.size()] if to_player else -.58*position.x+.095*cos(returns*4.)
	going=not to_player
	age=0.
	bounced=false
	var side=1. if to_player else -1.
	# At the chosen pace the incoming ball clears the 15.25 cm net.
	var flight=.532-minf(returns,6)*.016
	var d=HAND+BOUNCE
	var vx=(to-position.x)*d/(2.*HAND*flight)
	velocity=Vector3(vx,(HEIGHT-position.y+.5*G*flight*flight)/flight,side*d/flight)
	incoming=to
	speed=flight
	ready=0.
	g.snd.fx("paddle",-10 if to_player else -7,.936 if to_player else 1.084,g.west.CENTER+MID+position)

func cancel_press():
	ready=0.
	swinging=0.

func input(g,ev,key,click):
	if done:return
	if key==KEY_E:
		assist=not assist
		write("先跟着球走，我给你垫几下。" if assist else "换你了。",1.653)
	if key==KEY_ENTER and returns>=3:
		finish(g)
		return
	if ev is InputEventMouseMotion and not assist:
		var ray=g.eye.project_ray_normal(ev.position)
		if ray.z<-.01:
			var origin=g.eye.project_ray_origin(ev.position)-g.west.CENTER-MID
			target=clampf(origin.x+ray.x*(HAND-origin.z)/ray.z,-.683,.683)
	if click or key==KEY_SPACE:
		if ready<=0.:
			ready=.34
			swinging=.28

func step(g,dt):
	time_left-=dt
	clock+=dt
	if done:
		if time_left<.0:finish(g)
		return
	ready=maxf(.0,ready-dt)
	swinging=maxf(.0,swinging-dt)
	if assist:
		target=incoming if not going and wait_ball<=0. else .041
	else:
		var move=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
		if move:target=clampf(target+move*dt*1.963,-.664,.664)
	aim=move_toward(aim,target,dt*3.613)
	if wait_ball>0.:
		wait_ball-=dt
		if wait_ball<=0.:launch(g,true)
		animate(g)
		return
	if not over and bounced and not going and not assist:
		# Extend the seconds around impact for a missed serve. Ball and
		# bounce integrations remain unchanged in simulation time.
		dt*=.73 if faults==0 else .47
	age+=dt
	position+=velocity*dt+Vector3.DOWN*(.5*G*dt*dt)
	velocity.y-=G*dt
	if not over and not bounced and age>=speed:
		var extra=age-speed
		position.y=HEIGHT
		var outgoing=absf(velocity.y+extra*G)*.827
		position.y+=extra*outgoing-.5*G*extra*extra
		velocity.y=outgoing-extra*G
		bounced=true
		g.snd.fx("paddle",-11 if going else -8,1.352,g.west.CENTER+MID+position)
		if returns==2 and not going and not fired:
			fired=true
			g.snd.fx("knock",-9,1.09,g.west.CENTER+MID+Vector3(0.,1.2,-1.84))
	if not over and bounced:
		if going and position.z<=-HAND:
			if returns>=7:
				write("叮——",.85)
				g.snd.fx("bell",-14,.91)
				done=true
				return
			launch(g,true)
		elif not going:
			lead=HAND-position.z
			if assist and lead<.165 and swinging<=0.:swinging=.231
			var reach=.161+minf(faults,3)*.066
			if lead<.124 and lead>-.238 and (assist or ready>0.) and absf(aim-position.x)<reach:
				returns+=1
				swinging=.155
				launch(g,false)
				if returns==2:write("「哎，这回算压线。」",1.61)
				if returns==3:write("没听见他走。怎么那头一个人都没有？",1.94)
				if returns==5:write("「再一板。他还没下班。」",1.83)
			elif lead<-.255:
				over=true
				faults+=1
				write("球从手边溜了。再来。" if faults<2 else "按 E 也能一起接。",1.833)
	if over and (age>1.35 or position.z>2.124):
		reset(.774)
	animate(g)

func animate(g):
	var s=sin(swinging/.28*PI)
	var w=MID+Vector3(aim,1.015+s*.076+cos(clock*3.)*.006,HAND+.145-s*.145)
	bat.position=w
	bat.rotation=Vector3(1.162+s*.294,(aim-.34)*-.413,.928-aim*.32)
	ball.position=MID+position
	shade.visible=absf(position.z)<1.364 and absf(position.x)<.757
	shade.position=MID+Vector3(position.x,.766,position.z)
	shade.scale=Vector3.ONE*(1.+maxf(0.,position.y-HEIGHT)*2.52)
	cue=g.eye.unproject_position(g.west.CENTER+MID+Vector3(incoming,1.03,HAND))
	near_table=not going and bounced and not over

func finish(g):
	g.read.west_rally=maxi(int(g.read.get("west_rally",0)),returns)
	var response=["周远|谁的饭盒？","墙那边|你帮忙捎到门卫吧。我爸拿走，还要给我送晚饭。","周远|饭盒的底儿，刻着个歪七扭八的「远」。"]
	if g.read.get("west_card")==2:
		response=["王杰|看，半张台子怎么就不够用了？","周远|我往他背后看。白墙上有两个圆印，一高一低。","王杰|你没来的时候，我打到墙上，球弹回来，算他接的。"]
	if returns>=7:response.append("周远|下课铃响完，墙里才传出最后一声。")
	g.west.book.complete(g,response)

func draw(u):
	var d=u.press
	var p=Vector2(78,78)
	var h=u.size.y
	d.print_ink(u,"西楼   ·   接一板",p,27,d.CHALK,d.hand,0,1)
	for j in returns:
		var a=p+Vector2(j*19+9,28)
		if j==4:
			d.rule(u,a+Vector2(-84,0),a+Vector2(-2,-11),d.OCHRE,2.71)
		else:d.rule(u,a+Vector2(-13 if j>4 else 0,-8),a+Vector2(-19 if j>4 else -6,12),d.OCHRE,3.3)
	if near_table and not assist:
		for s in [-1,1]:
			var t=cue+Vector2(132*s,0)
			u.draw_polyline(PackedVector2Array([t+Vector2(13*s,-11),t,t+Vector2(13*s,11)]),d.OCHRE,3.,true)
		d.print_ink(u,"接",cue-Vector2(0,121),27,d.OCHRE,d.sign,1,2)
	u.draw_texture_rect(u.grad,Rect2(0,h-148,u.size.x,149),false)
	var tip="鼠标或 A D 挪球拍   左键或空格接球    E  陪打    C  放回"
	if assist:tip="自动接球中    E  换自己打     C  放回"
	if returns>=3:tip+="     回车  下课"
	d.print_ink(u,tip,Vector2(u.size.x*.5,h-40),21,d.CHALK,d.narrow,1,1)
	if time_left>0.:d.print_ink(u,line,Vector2(u.size.x*.5,h-97),27,d.CHALK,d.hand,1,2)
