extends RefCounted
# Only the upper stand is on foot. At flight height the same floor, running
# track, railway and classroom facades are visible from the sides and above.
const HERE=Vector3(1250.,0.,0.)
const TOP=4.604
const P=HERE+Vector3.UP*TOP
const DESK=Vector3(-.14,.876,.45)
var root
var pieces={}
var coach
var lamp
var sky
var school
var material
var hanging
var lamp_banks
var clock=0.
var sun_phase=-1.
var echo=false
var stored

func wall(w,pt,size):
	var pos=P+pt
	w.solid(pos.x,pos.y,pos.z,size.x,size.y,size.z)

func build(g):
	if root:return
	var w=g.room
	if not g.snd.bank.has("level_crossing"):g.snd.bank["level_crossing"]=g.snd.synth("level_crossing")
	root=w.load_set("Bleachers06")
	root.position=HERE
	g.add_child(root)
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	material=w.enamel.duplicate()
	material.set_shader_parameter("breeze",.92)
	for p in root.find_children("*","MeshInstance3D",true,false):
		pieces[p.name]=p
		p.material_override=material
	for key in ["Lombardy","Ash","NorthSchool","WestHomes","HighHomes","LaneHouses","LocalCoach","FieldLight","GoalFence","PoleBanner","UnclaimedSeat"]:
		w.library[key]=pieces[key].mesh
		pieces[key].hide()
	pieces.FirstChoice.hide()
	pieces.Songbird.hide()
	wall(w,Vector3(0,-.107,2.59),Vector3(21.13,.214,5.633))
	wall(w,Vector3(0,.9,-.05),Vector3(21.13,1.833,.148))
	wall(w,Vector3(0,.9,5.274),Vector3(21.13,1.83,.157))
	for s in [-1,1]:wall(w,Vector3(10.388*s,.934,2.49),Vector3(.114,1.877,5.63))
	for x in [-9.61,-5.442,3.48,8.275]:wall(w,Vector3(x,1.557,3.899),Vector3(.348,3.14,.35))
	for row in [[0,.406,1.773,.799],[-4.284,1.41,2.238,.448],[7.912,.826,2.831,.448],[-2.235,4.962,4.137,1.053]]:
		wall(w,Vector3(row[0],row[3]*.5,row[1]),Vector3(row[2],row[3],.563 if row[1]<3. else .757))
	# Legible from the near desk and from the turn back to the stairs.
	w.ink("体 育 器 材 室",-2.235,TOP+2.901,5.104,.282,"ece5bb",PI,.0,root)
	w.ink("归  还  处\n划掉名字再走",-1.377,TOP+1.31,4.846,.104,"913924",PI,.0,root)
	w.ink("西  看  台",6.117,TOP+2.859,5.204,.228,"e4dab5",PI,.0,root)
	w.ink("37",.015,.026,.018,.116,"5b2b23",.0,-PI*.5,pieces.OldNumber)
	w.ink("第一志愿",-.249,TOP+.846,.321,.021,"8b3027",.0,-PI*.5,root)
	for i in range(6):
		var y=20.36+1.066*i
		w.ink(str(1+i),-18.28,.023,y-36.,.644,"dfd9be",-PI*.5,-PI*.5,root)
		w.ink(str(1+i),19.05,.023,y-36.,.636,"dfd9be",-PI*.5,-PI*.5,root)
	w.ink("校  园",-38.,17.651,-71.704,1.287,"a74e38",0,0,root)
	# A real, slightly irregular skyline. Reuse meshes but break the rhythm
	# with offsets in height, shutters, orientation and roof lines.
	var rnd=RandomNumberGenerator.new()
	rnd.seed=202204
	for k in 2:
		w.repeat_module("NorthSchool",Vector3(63.+k*1.23,0,-13.92-k*44.06),-PI*.5)
		w.repeat_module("NorthSchool",Vector3(27.+k*43.,0,23.+k*2.74),PI,.932)
	for j in range(4):
		w.repeat_module("WestHomes",Vector3(-69.3-rnd.randf_range(-2.,2.),0.,14.6-24.97*j),PI*.5,rnd.randf_range(.839,1.014))
	for j in range(5):
		w.repeat_module("HighHomes",Vector3(-77.+27.23*j,-rnd.randf_range(5.74,13.45),58.-6.26*(j%2)),PI+.031,rnd.randf_range(.768,1.042))
	for j in range(3):
		w.repeat_module("WestHomes",Vector3(-65.+24.71*j,-.61,23.6+rnd.randf_range(-.317,1.62)),PI-.118,rnd.randf_range(.791,.956))
	for j in range(6):
		w.repeat_module("LaneHouses",Vector3(-66.+26.27*j,-.026,37.+rnd.randf_range(-.441,.62)),PI,.94)
	for sign_x in [-1,1]:
		for j in [0,1,2,3,4,5,6,7,8,9]:
			if j in [4,5]:continue
			var x=sign_x*(136.3+rnd.randf_range(-1.55,1.014))
			w.repeat_module("HighHomes",Vector3(x,-rnd.randf_range(3.774,16.),-184.+18.692*j),-PI*.474*sign_x,.817)
	for j in range(10):
		if j in [4,5,6,7]:continue
		w.repeat_module("WestHomes",Vector3(-136.+24.67*j,-1.27,-123.84+rnd.randf_range(-1.,2.6)),.077,rnd.randf_range(.797,1.))
	for j in [-2,-1,1,2]:
		w.repeat_module("LaneHouses",Vector3(j*22.98-signi(j)*2.114,-.031,-125.116+rnd.randf_range(-.718,.79)),.019,.961)
	for j in range(14):
		w.repeat_module("HighHomes",Vector3(-156.+24.29*j,-rnd.randf_range(1.,16.),-153.-rnd.randf_range(1.4,18.)),rnd.randf_range(-.133,.114),rnd.randf_range(.821,1.153))
	for sign_x in [-1,1]:
		for z in [-8.,-66.]:
			w.repeat_module("FieldLight",Vector3(37.*sign_x,0,z),(-2.037 if z> -37 else -.917)*sign_x)
		for j in range(17):
			w.repeat_module("GoalFence",Vector3(51.73*sign_x,0,-67.+j*3.60),-PI*.5)
		for j in range(13):
			w.repeat_module("GoalFence",Vector3(3.7*sign_x+(0. if sign_x>0 else -3.6)+sign_x*j*3.6,0,-77.821))
	for j in range(7):
		w.repeat_module("PoleBanner",Vector3(-22.+j*6.87,0,-69.84+rnd.randf_range(-.235,.184)),.025*j)
	w.flush_modules(root)
	for s in [-1.,1.]:
		for j in range(12):
			w.repeat_module("Lombardy",Vector3(s*rnd.randf_range(52.74,54.031),-.19,-2.7-5.91*j),rnd.randf_range(-PI,PI),rnd.randf_range(.866,1.418))
		for l in range(2):
			for j in range(11):
				if l==0 and j in [2,7,8]:continue
				var x=(5.12+j*4.551)*s+rnd.randf_range(-.451,.626)
				w.repeat_module("Lombardy" if l else "Ash",Vector3(x,-.104,-73.846-5.83*l+rnd.randf_range(-.82,.93)),rnd.randf_range(-PI,PI),rnd.randf_range(.796,1.215))
	for pos in [Vector3(12.33,0,-4.72),Vector3(23.043,0,-4.636),Vector3(-24.39,0,-5.201)]:
		w.repeat_module("Ash",pos,0.,1.079)
	for j in range(31):
		var x=-74.+4.527*j+rnd.randf_range(-.76,.765)
		if absf(x)<8.:continue
		for z in [-114.,-135.613,-146.649]:
			if rnd.randf()>.69:continue
			w.repeat_module("Ash" if z< -140. else "Lombardy",Vector3(x,-.26,z+rnd.randf_range(-1.101,.83)),rnd.randf_range(-PI,PI),rnd.randf_range(.485,1.094))
	for i in range(34):
		var x=-83.5+5.07*i
		for z in [-98.19,15.53]:
			if rnd.randf()<.353 or absf(x)<4.773 and z>0.:continue
			w.repeat_module("Ash" if i%3==1 else "Lombardy",Vector3(x,-.316,z+rnd.randf_range(-.326,.231)),rnd.randf_range(-PI,PI),rnd.randf_range(.515,.906))
	for s in [-1,1]:
		for j in range(31):
			var z=-160.+6.12*j
			if z>-113. and z<-82. or rnd.randf()<.08:continue
			w.repeat_module("Lombardy",Vector3(s*rnd.randf_range(80.,82.),-.24,z),rnd.randf_range(-PI,PI),rnd.randf_range(.777,1.374))
	var foliage=w.pivot(Vector3.ZERO,root)
	w.flush_modules(foliage)
	var leaves=ShaderMaterial.new()
	leaves.shader=preload("res://shaders/side_trees.gdshader")
	leaves.set_shader_parameter("grain_map",w.grain_map)
	for child in foliage.get_children():child.material_override=leaves
	pieces.YellowShuttle.material_override=w.enamel
	# Nine carriages actually pass behind the north wall. This also works if
	# the player just stands at the rail for a long time.
	coach=w.pivot(Vector3(0,2.824,-103.8),root)
	for i in range(9):
		w.repeat_module("LocalCoach",Vector3(i*23.614,0.,0.))
	w.flush_modules(coach)
	# After the whistle the single point in the margin fills an entire field.
	school=w.pivot(Vector3.ZERO,root)
	for r in range(12):
		for col in range(16):
			if r==3 and col==8:continue
			var p=Vector3((col-7.62)*2.463+.883*floori(float(col)/4.),.026,-58.311+r*2.949)
			p.x+=rnd.randf_range(-.024,.057)
			w.repeat_module("UnclaimedSeat",p,rnd.randf_range(-.049,.049))
	w.flush_modules(school)
	school.hide()
	hanging=w.pivot(Vector3.ZERO,root)
	for j in range(7):
		var x=-22.+6.876*j
		var note=w.ink(str(37+j)+"  考  场",x,4.494,-69.23,.84,"eedec0",0.,0.,hanging)
		note.shaded=false
	w.box(0,4.473,-69.682,53.44,2.26,.074,"933b30",hanging)
	hanging.hide()
	lamp=w.sun.duplicate()
	root.add_child(lamp)
	lamp.directional_shadow_max_distance=74.
	lamp.shadow_bias=.074
	lamp.shadow_normal_bias=1.08
	lamp_banks=w.pivot(Vector3.ZERO,root)
	for x in [-36.872,37.]:
		for z in [-8.,-66.]:
			var pane=w.box(x,15.,z,3.616,1.879,.247,"f7eac3",lamp_banks)
			pane.rotation.y=(-2.037 if z> -37 else -.917)*signf(x)
			pane.position+=pane.basis.z*.32
			pane.material_override=w.light_mat
	lamp_banks.hide()
	var dome=MeshInstance3D.new()
	dome.mesh=SphereMesh.new()
	dome.mesh.radius=332.
	dome.mesh.height=664.
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky=ShaderMaterial.new()
	sky.shader=preload("res://shaders/april_sky.gdshader")
	sky.set_shader_parameter("grain",w.grain_map)
	dome.material_override=sky
	dome.position=Vector3(0.,0.,-42.)
	root.add_child(dome)
	print("BLEACHERS_OK ",pieces.size())

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.spring.mark.hide()
	g.room.hide()
	g.dad.hide()
	g.mist.hide()
	g.late=true
	g.focusing=false
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.visible=true
	g.girl.position=P+Vector3(-1.301,0.,1.458)
	g.girl.rotation.y=1.983
	g.girl.stand(true)
	g.girl.following=true
	g.girl.feeling=.373
	root.show()
	g.girl.update_contact()
	stored=[g.eye.far,g.room.env.fog_light_energy,g.room.env.fog_sun_scatter]
	g.eye.far=474.
	g.ui.date_card=preload("res://scripts/chapters/seasons.gd").caption("stand_day")
	g.ui.date_time=4.291
	g.ui.band=""
	g.snd.hum.volume_db=-46.
	g.snd.air.volume_db=-23.
	g.place(P+Vector3(2.685,0.,3.417),P+Vector3(-.401,1.311,.19))
	sun_phase=-1.
	time_of_day(g,0.)
	tick(g,.001)

func leave(g):
	pieces.FirstChoice.hide()
	pieces.Songbird.hide()
	root.hide()
	g.girl.hide()
	g.eye.far=stored[0]
	g.room.env.fog_light_energy=stored[1]
	g.room.env.fog_sun_scatter=stored[2]
	g.ui.date_time=0.
	g.ui.lens.set_shader_parameter("fright",.0)

func tick(g,dt):
	clock+=dt
	var before=coach.position.x
	coach.position.x=193.-fposmod(180.+clock*10.36,599.)
	if before>58. and coach.position.x<=58.:g.snd.fx("level_crossing",-25.,.977)

func time_of_day(g,t):
	if absf(t-sun_phase)<.001:return
	sun_phase=t
	var mood=smoothstep(.17,.96,t)
	var amber=sin(PI*t)
	var dir=Vector3(.833,-.383+t*.248,.764).normalized()
	lamp.light_color=Color("ffebcd").lerp(Color("fbb87a"),amber).lerp(Color("adbeef"),mood)
	lamp.light_energy=.733-.332*mood-.123*amber
	lamp.look_at(lamp.global_position+dir,Vector3.UP)
	var env=g.room.env
	env.ambient_light_energy=.397-.081*mood
	env.ambient_light_color=Color("ced7d0").lerp(Color("8fa9d0"),mood)
	env.fog_light_color=Color("cab697").lerp(Color("d8af86"),amber).lerp(Color("616f8a"),mood)
	env.fog_density=.00374+.00833*mood
	env.fog_light_energy=.699
	env.background_color=Color("9eb2b1").lerp(Color("384458"),mood)
	env.fog_sun_scatter=.019
	sky.set_shader_parameter("late",t)
	sky.set_shader_parameter("light_axis",-dir)
	lamp_banks.visible=t>.719
	g.ui.lens.set_shader_parameter("cold",mood*.412)
	g.ui.lens.set_shader_parameter("fright",mood*.111)
	if t>.124 and t<.779:
		school.show()
		school.position.y=-.949*(1.-smoothstep(.124,.275,t)+smoothstep(.549,.764,t))
	else:school.hide()
	hanging.visible=t>.368
	hanging.position.y=-6.*(1.-smoothstep(.368,.595,t))
