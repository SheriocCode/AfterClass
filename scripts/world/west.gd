extends RefCounted
# One compact after-school incident. The player can leave and come back between
# any two encounters, without advancing the underlying class or moving its actors.
const CENTER=Vector3(420,0,0)
const DOORS=[
	[Vector3(-2.69,0.,8.32),Vector3(.265,1.236,-1.44)],
	[Vector3(-10.797,0.,-.87),Vector3(-10.86,1.149,-6.74)],
	[Vector3(.052,0.,-.815),Vector3(.005,1.092,-6.697)],
	[Vector3(10.744,0.,-.839),Vector3(10.882,1.327,-6.69)],
	[Vector3(9.491,0.,8.692),Vector3(10.8,.866,6.39)],
	[Vector3(-6.201,0.,6.71),Vector3(-9.387,.861,5.779)]]
const OBJECTS={
	"exit":[Vector3(0,1.617,10.32),"从雨棚回去",2.37],
	"card":[Vector3(-10.812,1.024,-6.691),"翻开课间借阅簿",2.41],
	"score":[Vector3(-14.411,.86,-5.391),"看枕过的那一页",2.16],
	"rack":[Vector3(-6.21,1.48,-5.952),"读书脊上的小字",1.924],
	"mix":[Vector3(.0,1.073,-6.753),"试试播音台",2.55],
	"reel":[Vector3(-1.046,1.025,-6.922),"听磁带盒里的东西",1.948],
	"request":[Vector3(4.22,.94,-5.324),"抽一张点歌单",2.16],
	"proof":[Vector3(10.8,1.042,-6.795),"洗一张课间照",2.36],
	"print":[Vector3(13.993,1.952,-6.129),"辨认晾着的合影",2.192],
	"permit":[Vector3(-5.4,1.792,-1.613),"读蓝纸通知",2.12],
	"complaint":[Vector3(5.4,1.792,-1.613),"看检查表背面",2.12],
	"rally":[Vector3(10.8,.883,6.752),"陪他打几个球",2.41],
	"tap":[Vector3(-12.84,1.093,4.296),"听水管里的声音",2.511],
	"umbrella":[Vector3(-8.566,.668,5.939),"借把黄伞",2.113],
	"slate":[Vector3(-8.434,1.554,10.257),"念一下黑板报",2.152],
	"classified":[Vector3(8.621,1.554,10.257),"看看填错的志愿表",2.152]}
var root
var nodes={}
var hidden=[]
var return_state={}
var paused_sounds=[]
var lights=[]
var puddle=ShaderMaterial.new()
var mirror
var reflection
var drizzle
var streams=[]
var canopy
var held_umbrella=false
var active=false
var title_walk=false
var station=""
var here=0.
var chime=6.
var first_arrival=true
var since_step=0.
var ping_time=0.
var last_reflect=Transform3D.IDENTITY
var medal
var lettering
var exposure
var intro=false
var wet=false
var focus_state=[]
var book=preload("res://scripts/play/recess.gd").new()

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("WestWing06")
	g.add_child(root)
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	root.position=CENTER
	for item in root.find_children("*","MeshInstance3D",true,false):
		nodes[item.name]=item
		if not item.name in ["Flagstones","Mosaic","RainMirror"]:item.layers=3
	var pane=ShaderMaterial.new()
	pane.shader=preload("res://shaders/nightglass.gdshader")
	pane.set_shader_parameter("dust",w.grain_map)
	nodes.GlassWest.material_override=pane
	nodes.GlassWest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodes.RainLeaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var foliage=ShaderMaterial.new()
	foliage.shader=preload("res://shaders/locust.gdshader")
	foliage.set_shader_parameter("grain_map",w.grain_map)
	nodes.RainLeaves.material_override=foliage
	# Two bookcase bays share their geometry across the whole reading room.
	for k in range(2):
		var shelf=nodes["Stacks"+str(k)]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=shelf.mesh
		mm.instance_count=7
		for i in range(3):
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(-14.767+1.582*(2*i+k),0,-9.441)))
		for i in range(4):
			var right=i>=2
			mm.set_instance_transform(i+3,Transform3D(Basis(Vector3.UP,-PI*.5 if right else PI*.5),Vector3(-5.91 if right else -15.69,0,-8.17+(2*(i%2)+k)*1.562)))
		var many=MultiMeshInstance3D.new()
		many.multimesh=mm
		many.material_override=w.enamel
		many.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(many)
		shelf.hide()
	for x in [-16.2,-5.4,5.4,16.2]: block(g,x,-6.,.28,8.03)
	for i in 7:block(g,(i-3)*5.4,1.16,.43,.433)
	for x in [-10.8,0.,10.8]:
		for s in [-1,1]:
			block(g,x+3.064*s,-2.07,4.749,.453)
		block(g,x,-6.887,2.792 if x<0 else 3.515,1.123)
	for x in [-15.72,-5.9]:block(g,x,-5.833,.54,6.35)
	for x in [-14.41,-7.19]:block(g,x,-5.317,2.359,1.985)
	for x in [-2.14,2.14]:block(g,x,-8.81,1.566,.817)
	for x in [-4.324,4.324]:block(g,x,-5.592,1.649,1.986)
	for x in [7.09,14.51]:block(g,x,-7.51,1.937,1.085)
	for x in [7.42,14.385]:block(g,x,-6.14,3.656,.093)
	for b in [[0,-9.64,33.,.51],[0,10.56,36.,.458],[16.79,4.,.464,14.],[ -16.79,4.,.464,14.],
		[-12.312,4.227,4.3,.963],[-8.542,5.937,1.62,.94],[10.8,6.211,1.622,2.777],
		[14.094,6.198,2.,.538],[-6.81,8.283,2.,.538],[6.463,8.186,2.,.538],
		[-4.666,4.123,1.407,1.407],[4.683,4.129,1.407,1.407],[14.381,8.721,1.497,1.497],[-14.823,9.056,1.497,1.497]]:block(g,b[0],b[1],b[2],b[3])
	for x in [-14.718,-7.366]:
		for z in [3.636,7.882]:block(g,x,z,.181,.181)
	for x in [-1.772,1.772]:block(g,x,10.081,1.58,.545)
	var moon=w.sun.duplicate()
	moon.light_color=Color("a5c9ec")
	moon.light_energy=.458
	recess_moon=moon
	moon.directional_shadow_max_distance=36.
	root.add_child(moon)
	moon.look_at(moon.global_position+Vector3(.521,-.82,-.712))
	for i in 3:
		var x=(i-1)*10.8
		var color=["ffcf99","b9e5d9","ff5140"][i]
		for dx in [-2.484,2.484]:
			lights.append(w.lamp(x+dx,2.87,-5.79,1.029 if i!=2 else 1.339,color,5.169,root))
		lamp_bank.append(w.lamp(x,2.095,-6.978,1.73 if i==2 else .861,"ff4520" if i==2 else color,3.487,root))
		hall_lights.append(w.lamp(x,2.856,-.085,.901,"edda9f",5.383,root))
		var name=["阅 览 室","广 播 站","暗    房"][i]
		var l=w.ink("10"+str(i+1)+"    "+name,x,3.066,-1.62,.223,"ffeaa7",0,0,root)
		l.font=g.ui.press.sign
		l.shaded=false
		l.layers=3
		signs.append(l)
	for x in [-5.4,5.4]:
		w.lamp(x,2.572,-1.271,.595,"ffdfa9",3.219,root)
		w.ink("课 间 值 日\n────────\n楼道   静声\n走廊   慢行\n值周组" if x<0 else "检 查 记 录\n────────\n三  班    优\n二  班    良\n西  楼    ？",x,1.793,-1.627,.098,"46372b",0,0,root).font=g.ui.press.hand
	for x in [-2.34,2.34]:w.lamp(x,2.579,9.562,1.135,"ffca86",4.169,root)
	w.lamp(-11.,2.226,5.738,1.125,"95cdcd",4.584,root)
	w.lamp(-11.236,1.091,-6.651,.591,"ffc176",1.742,root)
	w.lamp(10.32,2.216,-3.565,.54,"ed3022",4.338,root)
	w.ink("县第一中学    ·    校 园 广 播 站",0,2.245,-9.561,.231,"ffe1a2",0,0,root).font=g.ui.press.sign
	w.ink("图 书 借 还",-10.8,.429,-6.274,.114,"f6d990",0,0,root)
	w.ink("冲 洗 中     请 勿 开 灯",10.78,1.858,-9.702,.155,"f8c498",0,0,root)
	w.ink("回    教    学    楼",.0,2.836,9.385,.215,"ffe8b3",PI,0,root).shaded=false
	w.ink("水  房     借  伞  处",-11.049,2.579,8.229,.201,"f0dca8",0,0,root).font=g.ui.press.sign
	w.ink("借  伞  处",-11.049,2.578,8.101,.19,"f0dca8",PI,0,root)
	for i in 3:w.ink(["示 范","现 场","电 话"][i],(i-1)*.287,.939,-6.542,.028,"f3daad",0,-PI*.5,root).shaded=false
	medal=w.ink("西楼流动红旗    第二周",0,.487,-6.332,.098,"fddda2",0,0,root)
	lettering=w.ink("闭 馆",-10.81,1.63,-9.112,.207,"eacd91",0,0,root)
	canopy=nodes.OpenUmbrella
	canopy.hide()
	canopy.reparent(g.eye)
	canopy.layers=1
	canopy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key in ["rain","hiss","yardbed","carrier"]:
		if not g.snd.bank.has(key):g.snd.bank[key]=g.snd.synth(key)
		streams.append(g.snd.loop(key,-64.))
	book.build(g,root,nodes)
	hidden_class(g)
	water(g)
	print("WEST_READY ",nodes.size())

func block(g,x,z,width,depth):
	g.room.solid(CENTER.x+x,1.031,z,width,2.164,depth)

func water(g):
	var w=g.room
	puddle.shader=preload("res://shaders/rainmirror.gdshader")
	puddle.set_shader_parameter("dust",w.grain_map)
	var pool=nodes.RainMirror
	pool.material_override=puddle
	pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if DisplayServer.get_name()=="headless":return
	mirror=SubViewport.new()
	mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
	mirror.gui_disable_input=true
	mirror.size=Vector2i(512,288)
	root.add_child(mirror)
	reflection=Camera3D.new()
	reflection.cull_mask=2|4
	reflection.far=62.
	mirror.add_child(reflection)
	reflection.current=true
	puddle.set_shader_parameter("sky",mirror.get_texture())
	drizzle=CPUParticles3D.new()
	drizzle.amount=1188
	drizzle.lifetime=.549
	drizzle.preprocess=.48
	drizzle.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	drizzle.emission_box_extents=Vector3(16.491,.48,4.3)
	drizzle.initial_velocity_min=10.
	drizzle.initial_velocity_max=13.
	drizzle.direction=Vector3(.091,-1,.027)
	drizzle.gravity=Vector3(.79,-5.,.37)
	drizzle.spread=1.78
	var rain=BoxMesh.new()
	rain.size=Vector3(.006,.197,.004)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color("bed5d84e")
	rain.material=mat
	drizzle.mesh=rain
	drizzle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(drizzle)
	drizzle.position=Vector3(-.54,5.866,5.993)

func reflect(g,force=false):
	if not mirror:return
	var t=g.eye.global_transform
	if not force:
		if t.origin.z<-.09 and t.basis.z.z>-.33:return
		if last_reflect.is_equal_approx(t) and is_equal_approx(reflection.fov,g.eye.fov):return
	last_reflect=t
	var dim=g.ui.size
	mirror.size=Vector2i(clampi(roundi(288.*dim.x/dim.y),212,748),288)
	var b=t.basis
	var flip=Vector3(1,-1,1)
	reflection.global_transform=Transform3D(Basis(b.x*flip,-b.y*flip,b.z*flip),t.origin*flip)
	reflection.fov=g.eye.fov
	mirror.render_target_update_mode=SubViewport.UPDATE_ONCE

func nearest(g):
	var at=g.player.position-CENTER
	if at.z<1.67:return clampi(roundi(at.x/10.8)+2,1,3)
	if at.x<-5.:return 5
	if at.x>5.:return 4
	return 0

# The camera sees a normal corridor. Its mirror sees a parent's waiting area.
# Layer 4 belongs exclusively to the water and layer 8 to the negative in the lab.
var visitors=[]
var lamp_bank=[]
var hall_lights=[]
var signs=[]
var ghost_count=0
var held_for=0.
var recess_moon
var whisper=false

func hidden_class(g):
	var w=g.room
	var shadow=StandardMaterial3D.new()
	shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_color=Color("202531")
	for j in 15:
		var x=(j-7)*1.032-.924
		var n=w.pivot(Vector3(x,0.,2.838+cos(.45*j)*.22),root)
		for obj in [w.module("Visitor"+str(j%3),Vector3(0,-.042,0),n),w.module("AshChair",Vector3.ZERO,n,Vector3(0,PI,0))]:
			obj.layers=4
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			obj.material_override=shadow
		var badge=w.ink("远然家长" if j==7 else "旁 听",0,.897,.489,.089,"f3ebc7",0,0,n)
		badge.font=g.ui.press.sign
		badge.shaded=false
		badge.layers=4
		n.visible=false
		n.rotation.y=-x*.069
		visitors.append(n)

func census(g):
	var v=g.read
	if v.has("west_face"):return 0
	if v.get("west_mix") in ["empty","quiet"]:return 15
	if v.get("west_proof")=="double":return 7
	if v.has("west_rally") or v.has("west_mix"):return 1
	return 0

func manifestation(g):
	var amount=census(g)
	for j in visitors.size():
		visitors[j].visible=absi(j-7)<=floori((amount-1)*.5)
	for j in 3:
		signs[j].text="10"+str(j+1)+"    "+["阅 览 室","广 播 站","暗    房"][j]
	if amount>6:signs[1].text="0 3 7    家 长 席"
	if amount!=ghost_count:
		ghost_count=amount
		whisper=false
		held_for=0.
		reflect(g,true)

func local_light(g):
	var at=g.player.position-CENTER
	var red=smoothstep(5.54,7.35,at.x)*smoothstep(1.58,3.98,-at.z)
	var shock=0.
	if ghost_count>0:
		shock=smoothstep(1.12,5.,at.z)*(.35 if ghost_count==1 else 1.)
	var env=g.room.env
	env.ambient_light_color=Color("adc8ca").lerp(Color("ea613f"),red)
	env.ambient_light_energy=lerpf(.272-.11*shock,.142,red)
	env.fog_light_color=Color("788f92").lerp(Color("5b1915"),red)
	env.fog_light_energy=.591-.31*red-.174*shock
	env.fog_density=.019+shock*.016
	env.background_color=Color("7f989b").darkened(shock*.54)
	recess_moon.light_energy=lerpf(.434-.263*shock,.082,red)
	g.ui.lens.set_shader_parameter("cold",.538-.506*red+.248*shock)
	g.ui.lens.set_shader_parameter("fright",.076+.118*red+.288*shock)
	for j in hall_lights.size():
		hall_lights[j].light_energy=lerpf(.931,.058,smoothstep(.27*j,.27*j+.59,held_for) if ghost_count>6 else .0)
	if shock>.27 and not whisper and not g.focusing:
		whisper=true
		g.snd.fx("chair",-14,.746,CENTER+Vector3(0.,.32,.25))
		g.ui.bike_speaker="校内广播" if ghost_count>1 else "远然"
		g.ui.pedal_text="旁听的家长，请朝水面看。孩子就在里面。" if ghost_count>1 else "广播站门口，什么时候放了把椅子？"
		g.ui.remember(g.ui.bike_speaker,g.ui.pedal_text)
		g.ui.bike_talk=4.23
	if shock>.12:held_for+=g.get_physics_process_delta_time()

func sees_parent(g):
	if not ghost_count:return false
	# Reflect the head position across the water, and reject angles through a wall.
	var at=g.eye.global_position-CENTER
	if at.z<5.19 or absf(at.x)>6.04:return false
	var diff=Vector3(-.924,-1.14,2.618)-at
	return -g.eye.global_basis.z.dot(diff.normalized())>.949

func environment(g):
	var env=g.room.env
	env.background_color=Color("789395")
	env.fog_light_color=Color("8eaaa7")
	env.ambient_light_color=Color("adc8ca")
	env.fog_density=.026
	env.fog_sun_scatter=.021
	env.ambient_light_energy=.384
	g.room.enamel.set_shader_parameter("breeze",.811)
	g.ui.lens.set_shader_parameter("cold",.498)
	g.ui.lens.set_shader_parameter("fright",.096)
	g.snd.air.volume_db=-28.
	g.snd.hum.volume_db=-42.
	g.ui.band=""
	g.ui.date_time=4.
	g.ui.date_card="西楼雨廊    ·    课间十分钟"
	g.ui.journal_tip=5.
	g.ui.action=""
	g.ui.guide=Vector2.ZERO
	g.ui.tape_choice=false
	g.ui.bike_talk=0.
	g.ui.dot=true

func enter(g,target):
	if not active:
		build(g)
		hidden.clear()
		paused_sounds.clear()
		# Keep every other set exactly as we found it. Keep the source room's
		# collisions in its own part of the world and restore its light rig on exit.
		for child in g.get_children():
			if child is Node3D and child!=g.player and child!=root and child.visible:
				hidden.append(child)
				child.hide()
		for child in g.snd.get_children():
			if child not in streams and child.playing and not child.stream_paused:
				paused_sounds.append(child)
				child.stream_paused=true
		return_state={"at":g.player.transform,"camera":g.eye.transform,"angle":g.eye.fov,
			"env":{},"ui":{},"cold":g.ui.lens.get_shader_parameter("cold"),"fright":g.ui.lens.get_shader_parameter("fright"),
			"air":g.snd.air.volume_db,"hum":g.snd.hum.volume_db,"breeze":g.room.enamel.get_shader_parameter("breeze")}
		return_state["mask"]=g.eye.cull_mask
		g.eye.cull_mask=1
		for key in ["background_color","fog_density","ambient_light_color","ambient_light_energy","fog_light_color","fog_light_energy","fog_sun_scatter"]:
			return_state.env[key]=g.room.env.get(key)
		for key in ["dot","date_time","date_card","journal_tip","hint","hint_time","band","band_time","bike_talk","bike_speaker","pedal_text","tape_choice","final","epilogue","fade"]:
			return_state.ui[key]=g.ui.get(key)
		g.ui.final=false
		g.ui.fade=0.
		g.ui.west=true
		active=true
		if g.dorm.running and g.dorm.carried:g.dorm.kettle.hide()
		root.show()
		if drizzle:drizzle.emitting=true
		if AudioServer.get_driver_name()!="Dummy":
			for s in streams:
				if not s.playing:s.play()
		held_umbrella=g.read.get("west_open",false)==true
		here=0.
		chime=9.
		environment(g)
		paint(g)
		first_arrival=not g.read.has("west_visit")
		g.read["west_visit"]=true
		book.reset(g)
	g.active=""
	g.focusing=false
	g.place(CENTER+DOORS[target][0],CENTER+DOORS[target][1])
	local_light(g)
	g.eye.fov=66.
	g.ui.hint_time=0.
	g.ui.action=""
	reflect(g,true)
	g.snd.fx("door",-17,.864)
	if first_arrival:
		first_arrival=false
		intro=true
		g.ui.tip("M 看平面图。按 X 回标题，西楼的记录会带进新故事。" if title_walk else "雨停前，随便走走。按 M 看平面图，按 X 原路返回。",6.4)
	else:g.ui.tip("X   从西楼回去",3.)
	g.ui.journal_tip=5.
	target_now(g)
	print("WEST_ENTER ",target," FROM ",g.phase)

func paint(g):
	if not active:return
	lettering.text=["阅 览 中","午 休 中","外 借 中","留  言"][clampi(int(g.read.get("west_card",0)),0,3)]
	var version=g.read.get("west_mix","")
	medal.text={"":"西楼流动红旗    第二周","quiet":"示 范 录 音    ·    封 存","live":"现场收音     ·     正在放送","phone":"内线接通     ·     等候接听","empty":"空带     ·     10  分钟","blend":"远近场     ·     双声道"}.get(version,"课间试音")
	for i in lights.size():
		var n=1.339 if i>3 else 1.029
		if i<2 and g.read.get("west_card")==1:n=.404
		lights[i].light_energy=n
	manifestation(g)

func leave(g):
	if not active or g.ui.game or g.ui.caption!="":return
	active=false
	for n in hidden:
		if is_instance_valid(n):n.show()
	hidden.clear()
	for s in streams:s.stop()
	for s in paused_sounds:
		if is_instance_valid(s):s.stream_paused=false
	paused_sounds.clear()
	root.hide()
	if drizzle:drizzle.emitting=false
	if mirror:mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
	canopy.hide()
	for key in return_state.env:g.room.env.set(key,return_state.env[key])
	for key in return_state.ui:g.ui.set(key,return_state.ui[key])
	g.room.enamel.set_shader_parameter("breeze",return_state.breeze)
	g.ui.lens.set_shader_parameter("cold",return_state.cold)
	g.ui.lens.set_shader_parameter("fright",return_state.fright)
	g.snd.air.volume_db=return_state.air
	g.snd.hum.volume_db=return_state.hum
	g.player.transform=return_state.at
	g.player.velocity=Vector3.ZERO
	g.eye.transform=return_state.camera
	g.eye.fov=return_state.angle
	g.eye.cull_mask=return_state.mask
	g.ui.west=false
	if g.dorm.running and g.dorm.carried:g.dorm.kettle.show()
	g.notices.update(g)
	g.focusing=false
	g.ui.postscript=book.echo(g)
	if g.ui.final:g.ui.stack.collect(g,false)
	if title_walk:
		title_walk=false
		g.ui.title=true
		g.ui.side_trip=false
		g.ui.rain_note=true
		g.ui.press.cursor=0
		g.ui.press.nav_key=false
		g.ui.press.seen_mouse=g.ui.get_local_mouse_position()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if g.ui.title or g.ui.final or g.testing else Input.MOUSE_MODE_CAPTURED
	g.snd.fx("paper",-13,.78)
	g.idle=0.
	if not g.ui.title and not g.ui.final:g.update_target()
	if not g.ui.title:g.saves.remember_walk(g)
	print("WEST_EXIT ",g.phase)

func target_now(g):
	var nearest_score=-.01
	var local=g.eye.global_position-CENTER
	station=""
	for key in OBJECTS:
		var data=OBJECTS[key]
		var d=data[0]-local
		if d.length()>data[2]:continue
		var score=-g.eye.global_basis.z.dot(d.normalized())
		if score<(.73 if key in ["exit","rally"] else .822):continue
		score-=d.length()*.089
		if score>nearest_score:
			nearest_score=score
			station=key
	g.ui.guide=Vector2.ZERO
	if station=="" and sees_parent(g):station="face"
	g.ui.action="" if station=="" else ("问水里的人在等谁" if station=="face" else OBJECTS[station][1])
	if station=="umbrella" and held_umbrella:g.ui.action="把借来的伞还回去"
	if station=="exit" and return_state.ui.final:g.ui.action="回到片尾"
	if station=="exit" and title_walk:g.ui.action="带上西楼的记录，回到标题"
	if station!="":g.idle=0.

func around(g,dt):
	here+=dt
	local_light(g)
	chime-=dt
	var pos=g.player.position-CENTER
	var outside=pos.z>1.51
	var covered=outside and pos.x>-15. and pos.x<-7. and pos.z<8.15 and pos.z>3.25
	canopy.visible=held_umbrella and outside and not covered and not g.focusing and not g.ui.game
	if canopy.visible:
		canopy.position=Vector3(.23+.011*cos(g.step*6.),.02+sin(g.step*6.)*.008,-.31)
		canopy.rotation=Vector3(.087-g.eye.rotation.x*.36,.67,-.043)
	reflect(g)
	var console=book.mode=="mix"
	var sound=book.beds(g)
	var ring=-9. if outside else (-15. if pos.z>-2. else -22.)
	if covered or canopy.visible:ring-=5.
	var strength=1. if console else (1.-smoothstep(1.,18.,pos.distance_to(Vector3(0.,0.,-6.887))))
	for i in 4:
		var db=ring if not i else lerpf(-48.,sound[i-1],strength)
		if console and not i:db-=8.
		streams[i].volume_db=lerpf(streams[i].volume_db,db,1.-exp(-dt*5.73))
	if chime<0. and not g.ui.game and g.ui.caption=="":
		chime=12.47
		if pos.z>-.87:
			g.snd.fx("paddle",-13,.927,CENTER+OBJECTS.rally[0])
			ping_time=.57
		elif pos.x>5.:
			g.snd.fx("pipe",-16,.63,CENTER+OBJECTS.proof[0])
		else:
			g.snd.fx("rewind",-15,.892,CENTER+OBJECTS.reel[0])
	if ping_time>0.:
		ping_time-=dt
		if ping_time<=0.:g.snd.fx("paddle",-12,1.213,CENTER+OBJECTS.rally[0]-Vector3.FORWARD*1.031)
	if not console:
		for j in 2:nodes["Meter"+str(j)].rotation.y=.52+.13*sin(here*(9.+j*1.5))
	if intro and here>5.61 and not g.ui.game and g.ui.caption=="":
		intro=false
		g.ui.bike_speaker="校内广播"
		g.ui.pedal_text="课间抽查。请各班交一段安静的录音。"
		g.ui.bike_talk=4.13
		g.ui.remember(g.ui.bike_speaker,g.ui.pedal_text)
	if not g.ui.game and g.ui.caption=="" and not g.focusing:
		target_now(g)

func hint(g):
	if ghost_count>0 and nearest(g)==0:
		g.ui.tip("从雨棚朝广播站门口的倒影看。有人一直坐着。",6.)
		return
	g.ui.tip(["门上挂着蓝牌。雨棚通往原处，按 X 也能直接回去","台灯下压着借书单，靠窗桌上摊着一本书","播音台有三路声音。旁边的卷盘和点歌单也能看","红灯下放着显影盘，右手边晾着一排相片","绕到球台短边，球拍在靠院门的一头","黄伞放在架子中间。水龙头还在响"][nearest(g)],6.)
func use(g):
	if station=="exit":leave(g)
	elif station!="":
		intro=false
		g.ui.bike_talk=0.
		book.use(g,station)
