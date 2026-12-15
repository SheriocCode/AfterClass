extends RefCounted
# A second, life-size sunlit yard seen through a five-metre blackboard.
# All room objects remain in the original scene. Never share its collision
# world, environment or camera with the outdoors seen through the slate.
const EXTENT=Vector2(4.924,1.346)
const MIDDLE=Vector3(.0,1.811,-4.694)
const DESK=Vector3(-2.728,.812,.152)
const PAD=Vector3(-.042,1.092,-3.863)
var root
var board
var matte
var yard
var sun
var view
var sky
var flyer=[]
var strap
var glow
var pad
var paper
var eraser
var notes=[]
var rubber=[]
var dry=[]
var log_title
var plaque
var unseen

func create(g):
	if root:return
	var w=g.room
	w.kit("Sunspot06")
	root=w.pivot(Vector3.ZERO)
	strap=w.module("LendWatch",DESK,root,Vector3(-1.57,.38,-.053))
	glow=w.lamp(.02,-.011,.082,.236,"ffda8f",.398,strap)
	glow.light_specular=.041
	pad=w.module("SlipClamp",PAD,root,Vector3(0.,-.107,0.))
	w.module("ReportHook",PAD+Vector3(-.293,.009,.221),root)
	eraser=w.module("PinkEnd",Vector3(.073,.027,.11),pad,Vector3(.0,-.413,.0))
	# The slip faces upward. Every pen-stroke is a physical object that
	# can be read at an angle when the rubber removes the graphite.
	var sign=g.ui.press.sign
	log_title=w.ink("眼保健操检查记录",.0,.02664,-.105,.0158,"8b382b",0,-PI/2,pad)
	log_title.font=g.ui.press.header
	w.ink("九月廿二日     高二 · 三班",.0,.02665,-.079,.0095,"333b3a",0,-PI/2,pad).font=g.ui.pen
	for k in 6:
		w.ink(str(k+1),-.0806,.0266,-.0273+.024*k,.0081,"8e4531",0.,-PI/2,pad).font=sign
	for row in [["序",-.0806],["睁眼学生姓名",-.0435],["次  数",.014],["备  注",.065]]:
		w.ink(row[0],row[1],.0266,-.052,.00788,"8c3529",0.,-PI/2,pad).font=g.ui.press.header
	w.ink("检查人签字",-.056,.0266,.123,.0097,"863d2c",.0,-PI/2,pad).font=g.ui.press.header
	w.ink("李佳",-.018,.0266,.121,.013,"344e65",.071,-PI/2,pad).font=g.ui.pen
	notes.clear()
	for k in 2:
		var written=w.ink("周远"[k],-.054+.0184*k,.02686,-.0297+.005*k,.0197,"373836",-.066+k*.195,-PI/2,pad)
		written.font=g.ui.pen
		notes.append(written)
	# A pressure mark only visible when a classmate tips the clip to the sun.
	unseen=w.ink("赵 小 满",-.043,.02676,-.004,.01325,"817c61",-.032,-PI/2,pad)
	unseen.font=g.ui.pen
	for j in 32:
		var bit=w.box(.0,.0269,.0,.00038+(j%4)*.00035,.00057,.00084,"675846" if j%3 else "be806b",pad)
		bit.rotation.y=float(j)*1.876
		rubber.append(bit)
	plaque=w.ink("值  周",-.318,1.144,-3.591,.074,"482f1e",0.,-.175,root)
	var base=w.box(-.318,1.142,-3.605,.241,.103,.023,"e2d3a5",root,Vector3(-.175,0.,0.))
	base.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paper=w.lamp(-.066,1.704,-3.587,.278,"ffe2b0",1.138,root)
	paper.light_specular=.02
	board=MeshInstance3D.new()
	board.mesh=QuadMesh.new()
	board.mesh.size=EXTENT
	board.position=MIDDLE
	board.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	matte=ShaderMaterial.new()
	matte.shader=preload("res://shaders/swallow.gdshader")
	matte.set_shader_parameter("grain_map",w.grain_map)
	board.material_override=matte
	root.add_child(board)
	board.hide()
	for x in [-1.62,-1.09,-.54,.0,.56,1.08,1.64]:
		var t=w.ink("眼保健操第二节"[trace_index(x)],x,2.053,-4.675,.333,"e4dbb4",0.,0.,root)
		t.font=g.ui.pen
		t.rotation.z=.018*sin(6.83*x)
		t.shaded=false
		dry.append(t)
	var words=w.ink("请 闭 上 双 眼",.068,1.568,-4.676,.169,"f2d492",.0,.0,root)
	words.font=g.ui.pen
	words.shaded=false
	dry.append(words)
	reset_paper(false)

func trace_index(x):
	return roundi(x/.546)+3

func reset_paper(there):
	for line in notes:line.visible=there
	for bit in rubber:bit.hide()
	unseen.hide()

func new_yard(g):
	if yard:return
	# Do not allocate the second render target for a player who simply
	# returns the check sheet. Stop updating the moment the game is covered.
	if DisplayServer.get_name()=="headless":return
	yard=SubViewport.new()
	yard.size=Vector2i(1056,300)
	yard.own_world_3d=true
	yard.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(yard)
	var outdoors=Node3D.new()
	yard.add_child(outdoors)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("ffdc95")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c7d8f0")
	env.ambient_light_energy=.427
	env.fog_enabled=true
	env.fog_light_color=Color("d2b995")
	env.fog_light_energy=.793
	env.fog_density=.00429
	env.fog_sun_scatter=.027
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	view=Camera3D.new()
	view.near=.17
	view.far=148.
	view.fov=24.4
	view.current=true
	view.environment=env
	outdoors.add_child(view)
	sun=DirectionalLight3D.new()
	outdoors.add_child(sun)
	sun.light_color=Color("ffd89c")
	sun.light_energy=1.21
	sun.look_at(Vector3(.845,-.398,.26),Vector3.UP)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=35.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var strip=MeshInstance3D.new()
	strip.position=Vector3(0,19.,-102.)
	strip.mesh=QuadMesh.new()
	strip.mesh.size=Vector2(291.,86.)
	strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky=ShaderMaterial.new()
	sky.shader=preload("res://shaders/noon.gdshader")
	sky.set_shader_parameter("sky_noise",g.room.grain_map)
	strip.material_override=sky
	outdoors.add_child(strip)
	for model in ["SecondCourt","CourtRange","Ridge","WireframeYard"]:g.room.module(model,Vector3.ZERO,outdoors)
	g.room.module("StandShade",Vector3(-12.12,0,-19.484),outdoors)
	g.room.module("OldHoop",Vector3(5.37,0,-4.019),outdoors,Vector3(.0,-.22,.0))
	g.room.module("OldHoop",Vector3(-8.96,0,-9.01),outdoors,Vector3(.0,1.133,.0))
	for info in [[-12.63,-6.72,1.34],[-11.07,-6.8,.86],[-13.22,-11.29,1.02],[-7.69,-15.435,.957],[-4.89,-15.99,1.042],[8.99,-14.568,1.111],[11.666,-15.54,.84],[12.92,-16.06,1.273],[14.006,-14.772,1.088],[10.39,-5.067,1.26],[11.47,-6.834,1.455],[-15.19,-22.266,1.475],[-16.77,-24.658,1.784]]:
		var o=g.room.module("AutumnPoplar",Vector3(info[0],.0,info[1]),outdoors)
		o.rotation.y=info[0]*3.79
		o.scale=Vector3(1.244,1.,1.273)*info[2]
	for i in 6:
		var nest=g.room.pivot(Vector3.ZERO,outdoors)
		g.room.module("SwiftBody",Vector3.ZERO,nest)
		var left=g.room.module("SwiftLeft",Vector3(.0,.0,.0),nest)
		var right=g.room.module("SwiftRight",Vector3(.0,.0,.0),nest)
		nest.scale=Vector3.ONE*(1.37 if i==5 else .969)
		flyer.append([nest,[left,right]])
	matte.set_shader_parameter("yard",yard.get_texture())
	matte.set_shader_parameter("ready",1.)

func wake(g):
	new_yard(g)
	if yard:yard.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	board.show()
	strap.reparent(g.eye,false)
	strap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strap.scale=Vector3.ONE*1.073
	for t in dry:t.hide()

func put_down():
	if yard:yard.render_target_update_mode=SubViewport.UPDATE_DISABLED
	strap.reparent(root,false)
	strap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	strap.position=DESK
	strap.rotation=Vector3(-1.57,.38,-.053)
	strap.scale=Vector3.ONE
	for t in dry:t.show()
	board.hide()

func leave():
	if not root:return
	root.hide()
	matte.set_shader_parameter("yard",null)
	if yard:
		yard.queue_free()
		yard=null
		view=null
		flyer.clear()

func parallax(aim,t,slow,run):
	if not view:return
	var head=aim*(.067 if slow else .324)
	view.position=Vector3(-.62+head.x,2.44-head.y*.589,11.68)
	view.look_at(Vector3(.236+head.x*.58,3.742-head.y*.48,-17.976),Vector3.UP)
	sky.set_shader_parameter("tick",t)
	for j in flyer.size():
		var f=flyer[j]
		var x=fposmod(t*3.71+j*1.87+8.,34.)-17.
		var beat=.253+.576*sin(t*12.53+j*3.3)
		if j==5:
			# The loose net has just missed the swift at the end of a dive.
			f[0].visible=run>1.1 and run<4.42
			var a=run-2.615
			f[0].position=Vector3(4.881-a*6.81,3.215+1.663*a*a,-2.008-a*.76)
			f[0].rotation=Vector3(clampf(-a*.43,-.64,.64),-1.682,.227+sin(3.1*a)*.39)
			beat=.39+sin(t*15.166)*.724
		else:
			f[0].position=Vector3(x,6.748+sin(t*.734-2.*j)*.79+j*.233,-11.6-1.27*j)
			f[0].rotation.y=1.56+.158*cos(t*.86-.53*j)
		f[1][0].rotation.z=-beat
		f[1][1].rotation.z=beat

func light(aim,t,shut,progress,locked):
	var pitch=.038+.132*aim.y
	strap.rotation=Vector3(pitch,.157-.107*aim.x,-1.374+aim.y*.143)
	strap.position=Vector3(.125+aim.x*.0032,-.054-.002*aim.y+.00063*sin(t*2.03),-.352)
	glow.light_energy=.052+progress*.073+.012*cos(t*1.627)
	matte.set_shader_parameter("tick",t)
	matte.set_shader_parameter("shut",shut)
	matte.set_shader_parameter("dot_pos",aim)
	matte.set_shader_parameter("throb",progress)
	matte.set_shader_parameter("caught",locked)
