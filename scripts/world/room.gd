extends "res://scripts/world/stage.gd"
var env := Environment.new()
var sun := DirectionalLight3D.new()
var tubes := []
var pages := ["dfd8bd","e6ddce","c7d6cb","efdcbd","efe7d5","bdbfc4"]
var covers := ["396270","994937","356566","425579","958b67","588982","8b7163"]
var book
var orange
var fruit
var halves
var rind
var shadow_mat := ShaderMaterial.new()
var snow
var clock_hand
var hour_hand
var window_fill
var chalk_greeting=[]
var barrier
var fans:=[]
var fan_speed:=0.
var fan_setting:=0.

func _process(dt):
	if not is_visible_in_tree(): return
	fan_speed=move_toward(fan_speed,fan_setting,dt*1.75)
	if fan_speed>0.:
		for i in fans.size(): fans[i].rotate_y(dt*fan_speed*(1.09 if i else 1.))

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
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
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
	kit("Classroom06")
	kit("Seatwork06")
	kit("Kept06")
	kit("FirstDay06")
	kit("Notebook06")
	kit("Faculty06")
	kit("Evening06")
	kit("Yard06")
	kit("Snowgate06")
	shell_room()
	arrange_class()
	flush_modules(self)
	board()
	batch()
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
			if side<0:
				repeat_module("WindowBay",Vector3(-4,0,z))
				repeat_module("Pleats",Vector3(-4,0,z))
				repeat_module("Radiator",Vector3(-3.74,0,z))
				solid(-3.73,.45,z,.28,.9,1.55)
				continue
			for dz in [-.5,0,.5]:
				box(x,2.1,z+width*dz,.105,2,.049,"4a5951")
			for y in [1.17,2.63,3.04]:
				box(x,y,z,.11,.06,width,"4a5951")
			box(x,2.85,z,.13,.39,width,"e0d6c1")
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
	orange=pivot(Vector3(-3.74,.865,1.55))
	fruit=module("Mandarin",Vector3(0,0,.099),orange)
	rind=module("OrangeRind",Vector3(0,.006,.083),orange)
	halves=pivot(Vector3.ZERO,orange)
	module("CitrusHalf",Vector3(.013,0,-.059),halves,Vector3(0,.118,0))
	module("CitrusHalf",Vector3(-.007,0,-.076),halves,Vector3(0,PI+.038,0))
	arrange_fruit(false)

func arrange_fruit(peeled:bool,sharing=false):
	fruit.visible=not peeled
	rind.visible=peeled
	halves.visible=sharing

func satchel(x,z,c,side):
	var type="RedBag" if c in ["643841","2b3e50"] else "OliveBag"
	repeat_module(type,Vector3(x+side*.334,.625,z+.12),PI if side<0 else 0.,.89)

# Three banks share the two through aisles. Every phase reads the same
# positions, including the class register, the visitors and the floating 37s.
const SEATS=[-2.795,-2.105,-.608,0.,.608,2.105,2.795,3.485]
const DESKS=["LanguageNotes","LooseProof","LateReturn","ExamStack","Vocabulary","WarmWater","OpenReader","LibraryLoan","ZhousNotes","ZhaosNotes"]
const PLAN=[
	[0,3,7,4,-1, 1,0,5],
	[4,5,2,0, 1, 3,6,2],
	[8,9,6,3, 5, 7,1,4],
	[7,2,0,1, 4,-1,3,6],
	[1,6,4,5, 7, 0,2,3],
	[5,0,3,2, 6, 4,7,-1]]
const REACHED=[5,9,10,16,17,25,36]

func seat_position(row,col):
	var depth=0. if (row*8+col) in REACHED else sin(col*7.4-row*3.44)*.021
	return Vector3(SEATS[col],0.,-2.65+row*1.38+depth)

func chair_position(row,col):
	var v=seat_position(row,col)
	if row*8+col in REACHED: return v+Vector3(0,0,.473)
	return v+Vector3(sin(2.783*(row*8+col))*.037,0,.427+.059*sin(row*3.669+col*2.1))

func arrange_class():
	for row in PLAN.size():
		for group in [[0,1],[2,4],[5,7]]:
			var first=group[0]
			var last=group[1]
			var width=SEATS[last]-SEATS[first]+(.584 if first==2 else .667)
			var x=(SEATS[first]+SEATS[last])*.5
			var z=-2.65+row*1.38
			solid(x,.42,z+.17,width,.84,.86)
			shade(x,.001,z+.25,width+.87,1.61)
			for col in range(first,last+1):
				set_seat(row,col)

func set_seat(row,col):
	var v=seat_position(row,col)
	var x=v.x
	var z=v.z
	var key=row*8+col
	var special=key in [16,17]
	var close=special or key==5
	var pale=pick(wood) in ["cd935a","c58c50"]
	var sx=.866 if col in [2,3,4] else 1.
	var angle=0. if key in REACHED else .012*sin(x*12.+3.*z)
	var chair_turn=0. if key in REACHED else sin(x*3.2+z*4.74)*.132
	if key in [11,24,37,45]:chair_turn+=.21
	repeat_module("Deskmate" if close else ("AshDesk" if pale else "OakDesk"),v,angle,1.,sx)
	repeat_module("Companion" if close else ("AshChair" if pale else "OakChair"),chair_position(row,col),chair_turn)
	var item=PLAN[row][col]
	if item>=0:
		var yaw=angle if close else angle+.042*cos(key*7.71)
		repeat_module(DESKS[item],v+Vector3.UP*.796,yaw,1.,sx)
	if special:
		ink("陈小满" if col==1 else "远 然",x+.091,.8002,z-.082,.027,"293342",0,-PI/2)
		if col==1:
			book=pivot(Vector3(x+.015,.823,z+.025))
			module("RedSketchbook",Vector3.ZERO,book)
			ink("速 写",0,.021,-.05,.036,"fff3d9",0,-PI/2,book)
	elif col in [0,1,5] and key in [0,9,13,21,24,33,45]:
		satchel(x,z,"2b3e50" if key%2==0 else "354147",1 if col==1 else -1)
	elif col in [3,6] and key not in [11,19,22]:
		satchel(x,z-.052,"384460" if key%3 else "364b50",1)
	if item>=0 or row%2==1:
		var y=.687 if close else .585
		var thick=.016 if close else rand.randf_range(.022,.081)
		var width=rand.randf_range(.29,.426)
		var base=x+rand.randf_range(-.051,.045)
		box(base,y+thick*.5,z+.01,width,thick,.318,pick(pages))
		box(base,y+thick+.002,z+.019,width+.005,.004,.33,pick(covers))

var shadows:=[]
func shade(x,y,z,w,d):
	shadows.append(Transform3D(Basis.from_scale(Vector3(w/2.,1.,d/2.)),Vector3(x,y,z)))

func batch():
	super.batch()
	if shadows.is_empty(): return
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=PlaneMesh.new()
	mm.instance_count=shadows.size()
	for i in shadows.size(): mm.set_instance_transform(i,shadows[i])
	shadows.clear()
	var batch_shadows:=MultiMeshInstance3D.new()
	batch_shadows.multimesh=mm
	batch_shadows.material_override=shadow_mat
	batch_shadows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch_shadows)

func board():
	module("BoardTrim",Vector3.ZERO,self)
	box(0,1.82,-4.747,5.02,1.422,.033,"133832")
	chalk_greeting.append(ink("欢 迎 各 位 家 长",0,1.93,-4.72,.37))
	chalk_greeting.append(ink("高 二 （ 三 ） 班       ·       二〇〇〇年十二月",0,1.47,-4.72,.107,"fcdda8"))
	ink("值日生\n────\n王  杰\n李  佳",2.12,1.88,-4.72,.122)
	ink("静  能  生  慧              勤  能  补  拙",0,2.99,-4.88,.25,"932b1d")
	shade(0,.001,-3.88,2.6,1.5)
	module("Rostrum",Vector3(0,0,-3.88),self)
	solid(0,.56,-3.88,1.75,1.12,.78)
	box(.3,1.129,-3.8,.32,.06,.282,"ddcfb6")
	box(.3,1.163,-3.8,.328,.011,.286,"97372b")
	for i in [-1,1]:
		box(i*3.19,2.066,-4.884,.77,1.32,.04,"fbefdc")
		box(i*3.19,2.596,-4.85,.75,.22,.018,"9a3629")
		ink("课 程 表" if i==1 else "作 息 时 间",i*3.19,2.596,-4.832,.114)
		var schedule=["周 一   周 二   周 三   周 四   周 五","语文    数学    英语    数学    英语","英语    语文    化学    物理    语文","物理    体育    语文    生物    数学","数学    英语    语文    体育    物理","地理    历史    物理    政治    地理","生物    化学    数学    英语    美术","自习    音乐    政治    化学    班会","值日    值日    值日    值日    值日","晚 自 习      18:30 — 20:50"]
		var times=["早读     07:10 — 07:45","第一节   07:55 — 08:40","第二节   08:50 — 09:35","课间操   09:35 — 10:00","第三节   10:00 — 10:45","第四节   10:55 — 11:40","第五节   13:30 — 14:15","第六节   14:25 — 15:10","第七节   15:25 — 16:10","值日     16:15 — 16:35"]
		for j in 10:
			box(i*3.19,1.496+j*.096,-4.851,.715,.005,.02,"574f44")
			ink(schedule[j] if i==1 else times[j],i*3.19,2.405-j*.096,-4.827,.039,"443c35")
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
	ink("本期板报    陈小满    李佳",0,1.58,4.79,.095,"e2b390",PI)
	# Individual notices are attached after the custom typefaces are available.

var quarter=[]
var month=12
var tree_mat

func exterior():
	# The school lane, wires, rooftop heaters and all three strata of leaves
	# share one Blender source. Walls across the road do not cast on this room.
	kit("Quarter06")
	for item in ["FamilyHousing","WireStaves","SchoolPoplars"]:
		var fixed=module(item,Vector3.ZERO,self)
		if item=="FamilyHousing":fixed.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tree_mat=enamel.duplicate()
	for item in ["ShadeOutside","CopperLeaves","LastBranch"]:
		var branch=module(item,Vector3.ZERO,self)
		branch.material_override=tree_mat
		quarter.append(branch)
	set_month(12)

func set_month(named):
	month=named
	quarter[0].visible=month==9
	quarter[1].visible=month in [4,9,10]
	quarter[2].visible=month!=12
	tree_mat.set_shader_parameter("breeze",.93 if month in [4,9] else 1.62)
	tree_mat.set_shader_parameter("leaf_tint",{
		4:Vector3(1.05,1.2,1.22),9:Vector3(.843,1.07,1.05),
		10:Vector3(1.52,1.121,.692),11:Vector3(1.35,.944,.565)}.get(month,Vector3.ONE))
