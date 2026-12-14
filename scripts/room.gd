extends "res://scripts/stage.gd"
var env := Environment.new()
var sun := DirectionalLight3D.new()
var tubes := []
var pages := ["dfd8bd","e6ddce","c7d6cb","efdcbd","efe7d5","bdbfc4"]
var covers := ["396270","994937","356566","425579","958b67","588982","8b7163"]
var book
var orange
var shadow_mat := ShaderMaterial.new()
var snow
var clock_hand
var hour_hand
var window_fill
var barrier

func build():
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("ffe6ae")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c4d4ca")
	env.ambient_light_energy = 0.39
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.010
	env.fog_light_color = Color("bdb295")
	env.fog_sun_scatter = 0.085
	add_child(sun)
	sun.look_at(Vector3(1,-.39,.63),Vector3.UP)
	sun.light_energy = 1.21
	sun.light_color = Color("ffdbab")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 24
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.24
	sun.light_angular_distance = 1.0
	for i in [-1,1]:
		tubes.append(lamp(0,2.84,i*2.4,0.29,"ffefd6",6.4))
	shadow_mat.shader = Shader.new()
	shadow_mat.shader.code = """shader_type spatial;
	render_mode unshaded,depth_draw_never;
	void fragment(){
		vec2 q = abs(UV*2.-1.);
		ALBEDO=vec3(.014,.008,.01);
		ALPHA=.61*(1.-smoothstep(.18,1.1,length(q)));
	}"""
	shell_room()
	for row in 6:
		for x in [-2.45,0,2.45]:
			pair(x,-2.65+row*1.38,row==2 and x<0)
	board()
	exterior()
	batch()

func shell_room():
	box(1.4,-.13,0,11.2,.24,10,"565750")
	solid(1.4,-.13,0,11.2,.24,10)
	for ix in range(-5,9):
		for iz in range(-6,6):
			box(ix*.80+.4,-.015,iz*.84+.42,.797,.024,.837,pick(["908c7d","999586","949081","969286"]))
	box(1.4,3.67,0,11.2,.24,10,"ebe4d4")
	for i in [-1,1]:
		var z = i*5
		box(0,1.8,z,8,3.6,.16,"e4dbbf")
		box(0,.68,z-i*.1,8,1.36,.06,"518378")
		box(0,1.36,z-i*.1,8,.04,.08,"27564d")
		box(0,.09,z-i*.1,8,.18,.1,"363a36")
		solid(0,1.8,z,8,3.6,.26)
		for a in [-2.5,0,2.5]:
			box(a,3.36,i*2.6,.038,.41,.038,"534937")
			box(a,3.12,i*2.6,1.52,.095,.22,"89897e")
			for dz in [-.066,.066]:
				var f = box(a,3.055,i*2.6+dz,1.41,.037,.043,"ffffff",self)
				f.material_override = light_mat
	for side in [-1,1]:
		var x = side*4
		box(x,3.32,0,.18,.5,10,"ded6be")
		var len_z = 10 if side < 0 else 8.25
		var z0 = 0 if side < 0 else .875
		box(x,.55,z0,.18,1.10,len_z,"588a7e")
		box(x,.08,z0,.24,.16,len_z,"36463f")
		box(x,1.1,z0,.32,.065,len_z,"aeaa91")
		solid(x,1.7,z0,.23,3.4,len_z)
		for j in 4:
			var z = z0+(j-1.5)*len_z/4
			var width = len_z/4
			for dz in [-.5,0,.5]:
				box(x,2.1,z+width*dz,.105,2,.049,"4a5951")
			for y in [1.17,2.63,3.04]:
				box(x,y,z,.11,.06,width,"4a5951")
			if side>0:
				box(x,2.85,z,.13,.39,width,"e0d6c1")
				continue
			box(x,2.1,z-width/2,.21,2,.23,"ded8be")
			for k in 9:
				var rz = z-width*.44+k*.034
				box(-3.8,2.04,rz,.05+abs(sin(k))*.08,2.29,.041,pick(["68948d","a0bbb0","619188","acc3ae"]),null,Vector3(-.046,0,0))
			for k in 18:
				var rz = z-.72+k*.085
				box(-3.74,.52,rz,.215,.72,.053,"cbbfaa")
				box(-3.70,.52,rz,.17,.57,.066,"e1d6c1")
			for y in [.23,.81]:
				box(-3.76,y,z,.15,.09,2.5,"b8ad93")
			solid(-3.73,.45,z,.28,.9,1.55)
	box(4,2.79,-4.1,.17,.62,1.7,"ddd1b9")
	for z in [-4.87,-3.3]:
		box(4,1.26,z,.23,2.52,.1,"69472e")
	box(4,2.47,-4.1,.23,.1,1.62,"69472e")
	barrier = solid(4,1,-4.1,.16,2,1.57)
	# Open classroom door
	box(3.29,1.16,-4.81,1.34,2.32,.09,"905837")
	for y in [.65,1.68]:
		box(3.29,y,-4.75,1.1,.75,.03,"754328")
	oval(2.78,1.04,-4.68,.095,.095,.1,"cca856")
	box(6.83,1.8,0,.3,3.6,10,"e1decd")
	solid(6.83,1.8,0,.3,3.6,10)
	box(6.66,.66,0,.07,1.32,10,"48756c")
	for i in [-1,1]:
		if i==1: continue
		solid(5.43,1.8,i*5,3,3.6,.18)
		box(5.43,1.8,i*5,3,3.6,.18,"e0dac2")
	ink("高二 · 三班",4.11,2.79,-4.08,.18,"202724",PI/2)
	orange = pivot(Vector3(-3.74,.87,1.55))
	for k in 8:
		var a = k*TAU/8
		oval(.044*sin(a),.02,.044*cos(a),.038,.032,.073,"ff8126",orange,Vector3(0,a,0))
	oval(0,.056,.16,.108,.098,.108,"fa821a",orange)
	oval(0,.104,.16,.019,.009,.019,"536733",orange)

func satchel(_x,_z,_c):
	pass

func pair(x:float,z:float,special:bool):
	solid(x,.42,z+.17,1.35,.84,.86)
	shade(x,.001,z+.25,2.4,1.78)
	for side in [-1,1]:
		var dx = x+side*.345
		var c = pick(wood)
		box(dx,.768,z,.681,.055,.476,c)
		box(dx,.68,z-.192,.623,.14,.028,"704128")
		var shelf_y=.687 if special else .585
		box(dx,shelf_y,z,.618,.025,.38,"795233")
		for i in [-1,1]:
			box(dx+i*.302,.677,z,.026,.176,.405,"8b5d38")
			box(dx+i*.28,.31,z,.032,.595,.053,"344542")
			box(dx+i*.28,.035,z,.044,.055,.415,"334240")
			box(dx+i*.22,.24,z+.475,.031,.44,.032,"454d44")
			box(dx+i*.22,.026,z+.475,.038,.049,.345,"353d3b")
			box(dx+i*.22,.624,z+.607,.025,.429,.03,"384944")
		box(dx,.413 if special else .444,z+.475,.46,.045,.33,c)
		box(dx,.782,z+.61,.485,.17,.033,c)
		box(dx,.76,z+.63,.44,.01,.004,"9e6838")
		box(dx,shelf_y+(.018 if special else .045),z+.01,.4,.01 if special else .06,.32,pick(pages))
		for i in rand.randi_range(0,7) if not special else 2:
			var y = .81+i*.026
			var bx = dx+rand.randf_range(-.027,.027)-.147
			if special: bx=dx-.228
			var width=.183 if special else .233
			box(bx,y,z-.095,width,.024,.22,pick(pages))
			box(bx,y+.013,z-.095,width+.003,.004,.221,pick(covers))
		box(dx+.127,.8,z+.007,.228,.005,.307,pick(pages),null,Vector3(0,rand.randf_range(-.15,.15),0))
		for i in 7:
			box(dx+.127,.803,z-.07+i*.023,.171,.001,.002,"8c9796")
		box(dx+.19,.809,z+.083,.152,.011,.012,pick(covers),null,Vector3(0,.38,0))
		if rand.randf() < .31 and not special:
			tube(Vector3(dx+.26,.8,z-.16),Vector3(dx+.26,1.025,z-.16),.071,pick(covers))
			box(dx+.26,1.032,z-.16,.068,.023,.069,"a7b3ad")
		if special:
			ink("赵小满" if side==1 else "周 远",dx,.805,z-.104,.036,"252c37",0,-PI/2)
		elif rand.randf() < .55:
			var coat = pick(["384460","2b3e50","643841","354147","364b50"])
			satchel(dx,z,coat)
	if special:
		book = pivot(Vector3(x+.36,.823,z+.025))
		box(0,0,0,.236,.023,.302,"3b4e58",book)
		box(0,.004,0,.228,.016,.297,"dbc199",book)
		box(0,.016,0,.235,.004,.302,"963f32",book)
		box(-.1,.02,0,.02,.005,.30,"562f29",book)
		ink("速 写",0,.021,-.05,.036,"fff3d9",0,-PI/2,book)

func shade(x,y,z,w,d):
	var node := MeshInstance3D.new()
	node.mesh = PlaneMesh.new()
	node.material_override = shadow_mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.scale = Vector3(w/2,1,d/2)
	node.position = Vector3(x,y,z)
	add_child(node)
	return node

func board():
	box(0,1.82,-4.82,5.14,1.53,.124,"69533a")
	box(0,1.82,-4.747,5.02,1.422,.033,"133832")
	box(0,1.08,-4.67,5.11,.036,.158,"aea592")
	ink("欢 迎 各 位 家 长",0,1.93,-4.72,.37)
	ink("高 二 （ 三 ） 班       ·       二〇一四年十二月",0,1.47,-4.72,.107,"fcdda8")
	ink("值日生\n────\n王  杰\n李  佳",2.12,1.88,-4.72,.122)
	ink("静  能  生  慧              勤  能  补  拙",0,2.99,-4.88,.25,"932b1d")
	for i in 16:
		box(rand.randf_range(-2.4,2.4),1.108,-4.65,.065,.019,.021,pick(pages))
	shade(0,.001,-3.88,2.6,1.5)
	box(0,.52,-3.88,1.64,1.04,.68,"835236")
	box(0,1.059,-3.88,1.74,.078,.78,"a86c41")
	box(0,.52,-3.526,1.42,.76,.04,"714027")
	solid(0,.56,-3.88,1.75,1.12,.78)
	box(.3,1.129,-3.8,.32,.06,.282,"ddcfb6")
	box(.3,1.163,-3.8,.328,.011,.286,"97372b")
	for i in [-1,1]:
		box(i*3.19,1.88,-4.884,.77,1.32,.04,"fbefdc")
		box(i*3.19,2.41,-4.85,.75,.22,.018,"9a3629")
		ink("课 程 表" if i==1 else "作 息 时 间",i*3.19,2.41,-4.832,.114)
		for j in 10:
			box(i*3.19,1.31+j*.096,-4.851,.715,.005,.02,"574f44")
			ink("语文   数学   英语   物理" if i==1 else "07 : 10   —   07 : 45",i*3.19,1.355+j*.096,-4.827,.044,"443c35")
	tube(Vector3(0,2.99,-4.89),Vector3(0,2.99,-4.81),.553,"3a342f")
	tube(Vector3(0,2.99,-4.81),Vector3(0,2.99,-4.798),.49,"f0e9d9")
	for i in 12:
		var a = TAU*i/12
		box(sin(a)*.21,2.99+cos(a)*.21,-4.79,.012,.045,.006,"393633",null,Vector3(0,0,-a))
	hour_hand = pivot(Vector3(0,2.99,-4.788))
	hour_hand.rotation.z=.785
	tube(Vector3.ZERO,Vector3(0,-.15,0),.021,"423a35",hour_hand)
	clock_hand = pivot(Vector3(0,2.99,-4.78))
	box(0,-.096,0,.012,.19,.007,"3b3530",clock_hand)
	box(0,1.94,4.86,5.58,1.52,.076,"674932")
	box(0,1.94,4.818,5.5,1.442,.025,"214239")
	ink("冬 日 来 信",0,2.25,4.79,.34,"eff1d3",PI)
	ink("本期板报    赵小满    李佳",0,1.58,4.79,.095,"e2b390",PI)
	for i in [-2.1,-1.39,1.39,2.1]:
		box(i,1.94,4.793,.55,.83,.007,pick(pages))
		for j in 9:
			box(i,1.67+.067*j,4.785,.39,.009,.003,"79715c")

func exterior():
	# Neighbouring workers' housing and bare poplars
	for i in 5:
		var z = -27 + i*12
		var x = -25-rand.randf_range(0,8)
		var h = rand.randf_range(3,10)
		box(x,h-8,z,6,16,11.6,"9e8372")
		box(x,h,z,6.4,.2,12,"f6e3cf")
		for j in 5:
			for k in 5:
				box(x+3.02,h-1.6-j*3,z-4+k*2,.1,1.6,1.32,pick(["40495a","464b51","56616c","f4be79"]))
				box(x+3.05,h-1.6-j*3,z-4+k*2,.14,1.62,.064,"ae9885")
	for i in 12:
		var p = Vector3(-rand.randf_range(9,17),-6,rand.randf_range(-15,16))
		var top = p+Vector3(.3,rand.randf_range(9,14),-.15)
		tube(p,top,.172,"473938")
		for j in 13:
			var a = p.lerp(top,rand.randf_range(.39,.93))
			var b = a+Vector3(rand.randf_range(-1,1),1.26,rand.randf_range(-1.5,1.5))
			tube(a,b,.049,"503d39")
			tube(b,b+Vector3(.1,1.21,.3),.023,"514442")
			tube(b,b+Vector3(.18,.85,-.4),.021,"514442")
	box(-15,-5.9,0,34,.2,62,"d7dbde")
