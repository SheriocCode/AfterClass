extends RefCounted
# The two exposures are taken from the same world and lens. One extra layer
# contains the person who did not appear on the contact print.
var photo
var material
var figures
var cameras=[]
var surfaces=[]
var seconds=0.
var elapsed=0.
var holding=false
var helped=0.
var stop=false
var option=0
var wet=0.
var doubled=false
var saved={}
var heard=false
var pinned=false
var shutter=false

func build(g):
	var w=g.west
	if DisplayServer.get_name()=="headless":return
	figures=g.room.pivot(Vector3(-10.73,0,-.36),w.root)
	for item in [g.room.module("AshChair",Vector3.ZERO,figures,Vector3(0,PI*.5,0)),
			g.room.module("Visitor1",Vector3(0,-.059,0),figures,Vector3(0,-PI*.314,0))]:
		item.layers=8
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var badge=g.room.ink("周   远",-.343,.914,.372,.085,"eedfc5",-.87,0,figures)
	badge.font=g.ui.press.hand
	badge.shaded=false
	badge.layers=8
	for mask in [1,1|8]:
		var vp=SubViewport.new()
		vp.size=Vector2i(702,468)
		vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
		vp.gui_disable_input=true
		w.root.add_child(vp)
		var camera=Camera3D.new()
		camera.cull_mask=mask
		camera.fov=48.5
		camera.far=44.
		camera.environment=g.room.env.duplicate()
		camera.environment.ambient_light_color=Color("c1d9df")
		camera.environment.ambient_light_energy=.421
		camera.environment.fog_light_color=Color("ced8cb")
		camera.environment.fog_density=.029
		vp.add_child(camera)
		camera.current=true
		camera.global_position=w.CENTER+Vector3(-13.694,1.491,.86)
		camera.look_at(w.CENTER+Vector3(-10.531,1.18,-.674))
		surfaces.append(vp)
		cameras.append(camera)
	material=ShaderMaterial.new()
	material.shader=preload("res://shaders/develop.gdshader")
	material.set_shader_parameter("room",surfaces[0].get_texture())
	material.set_shader_parameter("figure",surfaces[1].get_texture())
	material.set_shader_parameter("grain",g.room.grain_map)
	photo=MeshInstance3D.new()
	photo.mesh=QuadMesh.new()
	photo.mesh.size=Vector2(.58,.394)
	photo.material_override=material
	photo.position=Vector3(10.8,.932,-6.81)
	photo.rotation.x=-PI*.5
	photo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.root.add_child(photo)

func begin(g):
	seconds=0.
	elapsed=0.
	holding=false
	helped=0.
	stop=false
	option=0
	wet=0.
	doubled=false
	pinned=false
	heard=false
	shutter=false
	if not photo:build(g)
	for vp in surfaces:vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	saved={"proof":g.read.get("west_proof",""),"pin":g.read.get("west_pin",false)}
	g.hold_view(g.west.CENTER+Vector3(10.8,.056,-6.481),g.west.CENTER+Vector3(10.8,.937,-6.788),45.8)
	g.snd.fx("slide",-16,.784)
	refresh()

func end(g):
	if not pinned:
		seconds=5.7 if saved.proof=="double" else (2.994 if saved.proof=="clear" else 0.)
		doubled=saved.proof=="double"
		wet=1. if seconds>0. else 0.
		refresh()
	holding=false
	helped=0.

func cancel_press():
	holding=false
	helped=0.

func develop(g):
	helped=0.
	doubled=seconds>=4.27
	holding=false
	stop=true
	option=0
	shutter=true
	g.snd.fx("paper",-14,.611)

func refresh():
	if not material:return
	material.set_shader_parameter("seconds",seconds)
	material.set_shader_parameter("frame_time",elapsed)
	material.set_shader_parameter("dry",wet)

func step(g,dt):
	elapsed+=dt
	if not stop and (holding or helped>0.):
		seconds=minf(6.86,seconds+dt)
		if seconds>=2.12 and not shutter:
			shutter=true
			g.snd.fx("tick",-10,.794)
		if seconds>=3.87 and not heard:
			heard=true
			g.snd.fx("chair",-12,.66)
		if seconds>=6.86 or (helped>0. and seconds>=helped):
			develop(g)
	if stop:
		wet=minf(1.,wet+dt*2.53)
		# Resolve exactly to the print that will be kept, even if the release
		# fell on the thin line between the two latent images.
		seconds=lerpf(seconds,5.361 if doubled else 2.741,1.-exp(-dt*8.36))
	refresh()

func choice(u,i):
	return Rect2(Vector2(u.size.x*.5+(-415. if i==0 else 12.),u.size.y-147),Vector2(403,72))

func input(g,ev,key,click):
	if stop:
		if key==KEY_R:
			begin(g)
			return
		if key in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:option=1-option
		if key in [KEY_1,KEY_2]:option=key-KEY_1
		if ev is InputEventMouse:
			for i in 2:
				if choice(g.ui,i).has_point(ev.position):
					option=i
					if click:keep(g)
					return
		if key in [KEY_1,KEY_2,KEY_ENTER,KEY_E]:keep(g)
		return
	if key in [KEY_E,KEY_ENTER]:
		helped=2.75 if seconds<2.21 else 5.512
		return
	if key==KEY_SPACE or click:
		helped=0.
		holding=true
	if (ev is InputEventKey and ev.keycode==KEY_SPACE and not ev.pressed) or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and not ev.pressed):
		if not holding:return
		holding=false
		if seconds>=2.12:develop(g)

func keep(g):
	pinned=true
	g.read.west_proof="double" if doubled else "clear"
	g.read.west_pin=option==1
	g.read.west_negative=PackedByteArray()
	if surfaces.size()==2 and option==0:
		var image=surfaces[1 if doubled else 0].get_texture().get_image()
		if image and image.get_size()==Vector2i(702,468):
			image.convert(Image.FORMAT_L8)
			g.read.west_negative=image.get_data()
	seconds=5.361 if doubled else 2.741
	wet=1.
	refresh()
	var lines=[]
	if doubled:
		lines=["周远|窗户底下坐着一个家长。","王杰|我拍的时候他没来。你放大看，那牌子上写的是你。"]
		if option==0:lines+=["周远|我把相片倒扣在桌上。","王杰|他在这儿等了多久了？","周远|我也不知道。我以前只从教室里往外看。"]
		else:lines+=["王杰|交上去不到两节课，人就来了。","周远|谁？","王杰|门卫。说家长只登记了进校，缺一张出门条。"]
	else:
		lines=["周远|空的。王杰，你是不是把那张洗坏了？"]
		if option==1:lines+=["王杰|隔天照片就挂在评比栏。","李佳|真会挑时候。那是跑操，谁还能在楼里。"]
		else:lines+=["王杰|我回去把那天剩下的半卷也冲了。","王杰|找着了！她妈往馄饨锅里舀汤那张，还挺清楚。"]
	g.west.book.complete(g,lines)

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	var rose=Color("f6bd90")
	var top=Vector2(66,76)
	d.print_ink(u,"西楼  /  第 37 张",top,27,d.CHALK,d.hand,0,2)
	d.print_ink(u,"暗房计时",top+Vector2(0,38),19,rose,d.narrow,0,1)
	u.draw_texture_rect(u.grad,Rect2(0,h-225,u.size.x,227),false)
	if stop:
		for i in 2:
			var at=choice(u,i).get_center()
			var c=rose if option==i else d.CHALK
			d.print_ink(u,["1   夹进自己的本子","2   交给值周老师"][i],at+Vector2(0,10),28,c,d.hand,1,1)
			if i==option:d.rule(u,at+Vector2(-141,25),at+Vector2(148,21),rose,1.74)
		d.print_ink(u,"左右选    E  确定     R  重洗     C  放回",Vector2(x,h-40),21,d.CHALK,d.narrow,1)
		return
	var dial=Vector2(u.size.x-144.,157)
	u.draw_circle(dial,78,Color("311918be"))
	u.draw_arc(dial,74.,0.,TAU,64,Color(rose,.82),1.47,true)
	for j in range(35):
		var a=Vector2.UP.rotated(j*TAU/35)
		d.rule(u,dial+a*64,dial+a*(50 if j%5==0 else 58),rose,2.4 if j%5==0 else 1.25)
	u.draw_arc(dial,70.,TAU*2.12/7-PI*.5,TAU*3.22/7-PI*.5,17,d.MINT,4.,true)
	d.rule(u,dial,dial+Vector2.UP.rotated(seconds*TAU/7)*65.,Color("ff805b"),3.)
	u.draw_circle(dial,4.,rose)
	d.print_ink(u,"%.1f  秒"%seconds,dial+Vector2(0,119),26,rose,d.hand,1,1)
	var hint="按住，图像会慢慢出来。两秒后松手定影。"
	if seconds>=1.64:hint="能看清了。再多等一会儿呢？"
	if seconds>=3.52:hint="窗底下……有人把椅子搬过来了。"
	if seconds>=4.848:hint="他一直坐着。"
	d.print_ink(u,hint,Vector2(x,h-97),28,d.CHALK,d.hand,1,2)
	d.print_ink(u,"按住左键或空格   显影      E   帮我把握时间      C   放回",Vector2(x,h-43),22,rose,d.narrow,1)
