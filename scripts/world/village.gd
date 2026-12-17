extends RefCounted
# North Lane is continuous from the lay-by to the hill. The player follows
# a ramp beneath the visible stair treads. Neither the girl nor the dog teleports
# between interactions; both use the same narrow crossing and garden entrance.
const P=Vector3(1710.,0.,0.)
const VIEW=Vector3(4.738,9.91,-40.578)
const FISH=Vector3(4.87,-.614,5.543)
const GARDEN=Vector3(-8.381,.05,-5.879)
const MODULES="TileHouse Porcelain Shed Reed BankGrass Stonecrop Roadside Mirasol TurningSun Grain RiverPoplar Apricot BridgeAsh Shell Rice Oxblood Jade Husk Minnow"
const TURN=Vector3(-2.43,0.,-5.393)
var root
var pieces={}
var sun
var sky
var surface
var material
var gate
var stair
var before
var petals=[]
var shoal=[]
var time=0.
var opened=.0
var unlocked=false
var in_story=false
var dusk=0.
var dog
var paws=[]
var dog_speed=.0
var dog_steps=.0
var destination_labels=[]
var supper=preload("res://scripts/world/after_sun.gd").new()
const Bank=preload("res://scripts/world/high_bank.gd")
var bank=Bank.new()
const Blue=preload("res://scripts/world/blue_room.gd")
var blue=Blue.new()
var beds=preload("res://scripts/world/bean_walk.gd").new()
var mill=preload("res://scripts/world/mill_yard.gd").new()
var blessing
var companion=preload("res://scripts/world/footpath.gd").new()
var rng=RandomNumberGenerator.new()

static func height(z,x=.0):
	return maxf(maxf(clampf((-17.-z)*.45,.0,9.9),Blue.rise(x,z)),Bank.height(x,z))

func wall(w,x,z,width,depth,h=.94):
	return w.solid(P.x+x,2.41,z,width,5.24+h*2,depth)

func roads(w):
	# Outside bounds and the bridge. All playable edges have visible counterparts.
	wall(w,0.,16.91,16.,.168)
	wall(w,-2.934,12.114,.16,9.385)
	wall(w,7.729,12.22,.187,9.461)
	wall(w,6.997,9.58,1.161,2.243)
	wall(w,7.146,15.399,1.192,3.562)
	wall(w,5.149,14.831,.767,1.928)
	wall(w,3.662,7.013,4.059,.169)
	wall(w,6.964,7.251,2.852,.347)
	wall(w,-2.421,7.572,1.386,.26)
	for s in [-1,1]:
		wall(w,1.745*s,4.475,.097,6.379)
		wall(w,2.168*s,1.443,.928,.174)
	wall(w,2.404,-2.483,.234,7.738)
	wall(w,2.404,-12.642,.234,8.632)
	wall(w,1.919,-4.612,.606,.941)
	wall(w,-1.936,.845,.232,.223)
	wall(w,-1.918,-9.814,.243,.231)
	wall(w,-1.617,-15.976,.667,.167)
	# Outside wall, hinged gate, stoop, tools, the tree and the vegetable furrows.
	wall(w,-2.43,-1.447,.427,5.893)
	wall(w,-2.43,-11.877,.431,11.034)
	gate=wall(w,-2.43,-5.391,.177,2.118)
	for side in [-1,1]:wall(w,-3.016,-5.39+side*.982,1.12,.119)
	wall(w,-9.604,-.535,5.038,.303)
	wall(w,-3.932,-.535,3.218,.303)
	wall(w,-10.037,-8.943,1.557,.298)
	wall(w,-4.989,-8.943,6.278,.298)
	wall(w,-10.784,-7.571,.442,2.697)
	wall(w,-10.784,-2.51,.442,3.559)
	wall(w,-4.575,-2.491,.441,.519)
	wall(w,-9.562,-1.276,1.023,1.343)
	wall(w,-5.431,-8.245,.227,.25)
	wall(w,-7.127,-8.343,.527,.349)
	# The hill can be descended all the way back to the stream until the film is sent.
	stair=wall(w,.04,-17.036,4.972,.074)
	for s in [-1,1]:
		wall(w,1.528*s,-27.961,.119,22.359,12.)
		wall(w,6.262*s,-39.151,9.34,.352,12.)
		wall(w,9.937*s,-43.672,.12,10.196,12.)
	wall(w,0.,-47.463,22.,.176,12.)
	wall(w,0.,-45.117,1.36,1.199,12.)
	wall(w,4.718,-40.578,2.859,.614,12.)
	wall(w,7.097,-42.09,.481,.529,12.)
	wall(w,-4.987,-43.469,.49,.469,12.)

func build(g):
	if root:return
	var w=g.room
	rng.seed=20210726
	root=w.load_set("NorthLane06")
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	g.add_child(root)
	material=w.enamel.duplicate()
	material.set_shader_parameter("breeze",.453)
	for p in root.find_children("*","MeshInstance3D",true,false):
		pieces[p.name]=p
		p.material_override=material
	for id in MODULES.split(" "):
		w.library[id]=pieces[id].mesh
		pieces[id].hide()
	pieces.Hoop.hide()
	dog=w.pivot(Vector3(-6.482,.024,-4.777),root)
	for key in ["Yellow","Puppy","Plume","PawRight","PawLeft","HindLeft","HindRight"]:
		var part=pieces[key]
		part.reparent(dog,false)
		if key.begins_with("Paw") or key.begins_with("Hind"):paws.append(part)
	dog.rotation.y=1.646
	surface=ShaderMaterial.new()
	surface.shader=preload("res://shaders/shallows.gdshader")
	surface.set_shader_parameter("grain",w.grain_map)
	pieces.WaterRibbon.material_override=surface
	pieces.WaterRibbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var scales=ShaderMaterial.new()
	scales.shader=preload("res://shaders/scales.gdshader")
	for i in range(10):
		var fish=w.module("Minnow",FISH,root)
		fish.scale=Vector3.ONE*rng.randf_range(.951,1.518)
		fish.material_override=scales
		shoal.append(fish)
	roads(w)
	plant(w)
	lettering(w)
	# Use a local dome and light so a trip through the west building can
	# restore both the outdoor light and the original interior when it returns.
	sun=w.sun.duplicate()
	sun.directional_shadow_max_distance=58.2
	sun.shadow_bias=.064
	sun.shadow_normal_bias=.867
	root.add_child(sun)
	var dome=MeshInstance3D.new()
	dome.mesh=SphereMesh.new()
	dome.mesh.radius=318.
	dome.mesh.height=636.
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky=ShaderMaterial.new()
	sky.shader=preload("res://shaders/midsummer.gdshader")
	sky.set_shader_parameter("grain",w.grain_map)
	dome.material_override=sky
	dome.position=Vector3(0.,0.,-18.)
	root.add_child(dome)
	print("NORTH_LANE_OK ",pieces.size()," plants=",petals.size())

func scatter(w,id,x,y,z,small,large):
	w.repeat_module(id,Vector3(x,y,z),rng.randf_range(-PI,PI),rng.randf_range(small,large),rng.randf_range(.83,1.16))

func crop(w,x,z,s,a):
	var at=Vector3(x,.042,z)
	var stem=w.module("Mirasol",at,root,Vector3(0,a,0))
	stem.material_override=material
	stem.scale=Vector3.ONE*s
	var head=w.module("TurningSun",at+stem.basis*Vector3(0,1.638,.142),root,Vector3(.281,a,0))
	head.scale=Vector3.ONE*s
	head.material_override=material
	petals.append([head,a])

func group(w):
	var branch=w.pivot(Vector3.ZERO,root)
	w.flush_modules(branch)
	for part in branch.get_children():
		part.material_override=material
		if part.name in ["Grain","Stonecrop","Reed","Roadside","BankGrass"]:
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.visibility_range_end=43.
			part.visibility_range_end_margin=4.

func plant(w):
	w.repeat_module("Apricot",Vector3(-4.575,-.032,-2.491),.21,.944)
	w.repeat_module("Apricot",Vector3(-9.561,.0,-1.269),-.371,1.167)
	for k in range(7):
		if k in [2,3,4]:continue
		crop(w,-9.912+.22*sin(1.625*k),-2.577-.871*k,rng.randf_range(.948,1.425),rng.randf_range(.946,2.095))
	for k in range(7):
		crop(w,[-3.32,-4.013,-4.826,-7.432,-7.986,-8.553,-9.109][k],-1.087,rng.randf_range(.82,1.422),rng.randf_range(1.831,3.204))
	for k in range(14):
		crop(w,7.338+.512*cos(k*2.334),1.747-.266*k,rng.randf_range(.811,1.232),rng.randf_range(-1.829,-.531))
	# Tall stalks alternate with a low cultivated strip on the opposite bank.
	for j in range(7):
		for i in range(23):
			scatter(w,"Grain",2.934+.461*i+.085*sin(i),-.08,1.297-.553*j,.834,1.128)
	w.repeat_module("Porcelain",Vector3(11.51,-.134,-8.361),-PI*.5)
	w.repeat_module("Shed",Vector3(4.56,-.119,-18.882),-PI*.5)
	w.repeat_module("TileHouse",Vector3(-11.342,-.228,12.066),PI*.5)
	w.repeat_module("Shed",Vector3(-7.33,-.217,-16.513),.031)
	w.repeat_module("BridgeAsh",Vector3(-2.982,-.151,1.028),.8,1.029)
	w.repeat_module("RiverPoplar",Vector3(8.107,-.098,7.464),.583,1.032)
	w.repeat_module("RiverPoplar",Vector3(-4.923,-.083,7.317),.27,.841)
	for j in range(92):
		var side=1. if j%2 else -1.
		var x=rng.randf_range(-14.,16.)
		if absf(x)<1.95 or (x>1.63 and x<6.627 and side>0):continue
		scatter(w,"Reed" if j%4 else "BankGrass",x,-.354,4.465+side*rng.randf_range(2.109,2.71),.511,1.11)
	group(w)
	for s in [-1,1]:
		for i in range(26):
			var z=-16.134+.666*i
			if s<0 and z> -6.66 and z< -4.1:continue
			if s>0 and absf(z+7.341)<1.07:continue
			scatter(w,"Stonecrop",s*rng.randf_range(2.06,2.391),.023,z,.668,1.327)
		for i in range(47):
			var z=-17.159-rng.randf_range(.0,21.947)
			var x=rng.randf_range(1.524,4.129)
			scatter(w,"BankGrass" if i%3 else "Roadside",x*s,height(z)-.224,z,.747,1.452)
		for z in [-17.542,-25.34,-34.78]:
			scatter(w,"RiverPoplar" if s>0 else "BridgeAsh",s*rng.randf_range(6.449,9.16),height(z)-.709,z,.482,.918)
	w.repeat_module("BridgeAsh",Vector3(7.097,9.88,-42.09),.073,1.39)
	w.repeat_module("RiverPoplar",Vector3(-4.987,9.88,-43.469),2.27,1.257)
	group(w)
	# Vary the lots, orientation, street width and tree line at the edge of the village.
	for i in range(3):
		for j in range(8):
			var x=(j-3.5)*11.617
			var z=22.4+i*10.94+rng.randf_range(.0,2.519)
			w.repeat_module(["Shed","Porcelain","TileHouse"][(j+i*2)%3],Vector3(x,-.293,z),PI+rng.randf_range(-.109,.114),rng.randf_range(.871,1.083))
			if j%2==0 or i==0:scatter(w,"RiverPoplar",x+4.441,-.21,z-.77,.829,1.341)
		group(w)
	for s in [-1,1]:
		for i in range(6):
			if s<0 and i<3:continue
			var x=s*(17.227+11.01*(i%3))
			var z=-4.526 if i<3 else 16.56
			z+=rng.randf_range(-1.05,1.05)
			w.repeat_module("TileHouse" if i%2 else "Porcelain",Vector3(x,-.237,z),.073 if i<3 else PI-.052,.974)
			scatter(w,"BridgeAsh",x+3.,-.273,z+1.523,.928,1.419)
		for j in range(6 if s>0 else 0):
			scatter(w,"RiverPoplar",s*rng.randf_range(13.779,19.749),-.347,rng.randf_range(-12.241,1.024),.91,1.434)
		group(w)

func lettering(w):
	for line in [
		["河  湾  村",-3.011,3.364,9.58,.251,"ffedce",.0],
		["县 乡 班 车\n县汽车站   17:40",-3.011,2.794,9.578,.136,"173648",.0],
		["河  湾  村",-3.011,3.364,9.368,.251,"ffedce",PI],
		["回 县 城\n末班   17:40",-3.011,2.794,9.359,.141,"3f463f",PI],
		["县汽车站  —  河湾",-2.664,2.341,14.51,.177,"edcc96",PI/2],
		["客 运   6 3 1",-2.68,.486,14.481,.071,"423925",PI/2],
		["桥 头 小 卖 部        公 用 电 话",7.502,3.243,12.453,.463,"f1dcaf",-PI/2],
		["代 捎 包 裹",6.801,2.249,15.436,.226,"eee7d2",-PI/2],
		["冰    棍",6.478,.532,9.367,.285,"fbe9b9",-PI/2],
		["北巷 12 号",-2.169,2.097,-6.171,.087,"f5e9c9",PI/2],
		["出    入    平    安",-2.196,2.457,-5.39,.141,"efc472",PI/2],
		["四\n季\n平\n安\n福\n满\n门",-2.043,1.429,-4.151,.146,"f4cb77",PI/2],
		["一\n帆\n风\n顺\n年\n年\n好",-2.043,1.429,-6.625,.146,"f3c278",PI/2],
		["社  庙    ↑",-1.599,1.689,-15.794,.201,"eadcbb",.0],
		["看  好  小  狗",-1.553,1.259,-15.731,.107,"eadcbb",.0],
		["风   调   雨   顺",0.,13.753,-47.188,.358,"debe75",.0],
		["村 卫 生 室\n周三休息",2.277,1.456,-2.64,.128,"594435",-PI/2],
		["暑期出诊\n每晚七点",2.277,1.461,-1.432,.128,"71362b",-PI/2],
		["收 旧 彩 电\n联系小卖部",2.277,1.449,-.22,.127,"365953",-PI/2],
		["前方台阶     车辆绕行",2.304,1.512,-13.253,.29,"7b412f",-PI/2],
		["当心有电",1.534,1.182,-4.62,.093,"3e402d",-PI/2]]:
		var text=w.ink(line[0],line[1],line[2],line[3],line[4],line[5],line[6],.0,root)
		if line[0].begins_with("县汽车站") or line[0].begins_with("客 运"):destination_labels.append(text)
		if line[0].begins_with("出    入"):blessing=text
	for s in [-1,1]:
		var wing=pieces.SouthWing if s<0 else pieces.NorthWing
		w.ink("福",-s*.605,1.462,.066,.322,"ebbd6b",.0,.0,wing)

func daylight(g,amount):
	dusk=clampf(amount,0.,1.)
	var direction=Vector3(-.894,-.955+.731*dusk,-.432-.102*dusk).normalized()
	sun.look_at(sun.global_position+direction,Vector3.UP)
	sun.light_color=Color("fff1cf").lerp(Color("ffb366"),dusk)
	sun.light_energy=lerpf(.604,.573,dusk)
	sky.set_shader_parameter("light_axis",-direction)
	sky.set_shader_parameter("evening",dusk)
	surface.set_shader_parameter("dusk",dusk)
	var env=g.room.env
	env.ambient_light_energy=.44-.046*dusk
	env.ambient_light_color=Color("d4dae1").lerp(Color("b8bdde"),dusk)
	env.fog_light_color=Color("c4cdc2").lerp(Color("eebc90"),dusk)
	env.fog_density=.00464+.00037*dusk
	env.fog_light_energy=.786
	env.background_color=Color("80abbb")
	env.fog_sun_scatter=.079

func hinge(t):
	opened=t
	var swing=smoothstep(.0,1.,t)
	pieces.SouthWing.rotation.y=PI*.5+1.526*swing
	pieces.NorthWing.rotation.y=PI*.5-1.533*swing
	pieces.Rust.visible=t<.025
	gate.set_deferred("disabled",t>.61)

func enter(g,id):
	build(g)
	beds.enter(g,self)
	bank.enter(g,self)
	blue.enter(g,self)
	mill.build(g,self)
	mill.reset(g)
	blessing.text="阖    家    欢    乐" if g.read.get("yard_word","peace")=="family" else "出    入    平    安"
	g.last_bus.off()
	g.term.street.hide()
	g.spring.mark.hide()
	g.room.hide()
	g.dad.hide()
	g.mist.hide()
	g.late=true
	g.focusing=false
	root.show()
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.stand(true)
	g.girl.show()
	g.girl.feeling=.27
	g.girl.following=true
	before=[g.eye.far,g.room.env.fog_light_energy,g.room.env.fog_sun_scatter]
	g.eye.far=491.
	g.ui.date_card="七    北巷    ·    2001 年 7 月 %d 日"%(29 if g.read.has("north_shift") else 26)
	g.ui.date_time=4.17
	g.ui.band=""
	g.ui.journal_tip=0.
	g.snd.hum.volume_db=-54.
	g.snd.air.volume_db=-24.
	g.ui.lens.set_shader_parameter("cold",.03)
	g.ui.lens.set_shader_parameter("fright",.0)
	unlocked=id!="village"
	hinge(1. if unlocked else 0.)
	stair.set_deferred("disabled",id in ["hill","homebus"])
	match id:
		"village":
			g.place(P+Vector3(.738,0,14.871),P+Vector3(-1.46,1.227,7.243))
			companion.start(g,P,Vector3(-.943,.0,11.977))
			daylight(g,.037)
		"apricot":
			g.place(P+Vector3(-3.376,0,-5.452),P+Vector3(-8.87,.997,-5.414))
			companion.start(g,P,Vector3(-5.515,.0,-7.076))
			daylight(g,.288)
		"hill":
			g.place(P+Vector3(.035,9.9,-40.437),P+Vector3(5.731,10.26,-39.776))
			companion.start(g,P,Vector3(3.198,9.9,-39.893))
			daylight(g,.932)
		"homebus":
			supper.enter(g,self)
			g.ui.date_card="回县城    ·    7 月 %d 日    17:17"%(29 if g.read.has("north_shift") else 26)
			g.place(P+Vector3(-.531,.0,-5.359),P+Vector3(-5.32,1.24,-6.496))
			companion.start(g,P,Vector3(.708,.0,-4.613))
			daylight(g,.835)
	g.girl.update_contact()
	tick(g,.001)
	schooling(0.)

func leave(g):
	blue.leave()
	supper.leave()
	root.hide()
	g.girl.hide()
	companion.stop(g)
	g.eye.far=before[0]
	g.room.env.fog_light_energy=before[1]
	g.room.env.fog_sun_scatter=before[2]
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.date_time=0.

func schooling(t):
	for i in shoal.size():
		var a=t*(.557+.059*i)+.782*i
		var stretch=.37+.126*(i%4)
		var z=.269+.065*(i%5)
		var fish=shoal[i]
		fish.position=FISH+Vector3(sin(a)*stretch,-.047+.051*sin(1.342*a),z*cos(a+.513*i))
		fish.rotation.y=atan2(stretch*cos(a),-z*sin(a+.513*i))+.083*sin(t*11.6+i)

func run_dog(goal,dt,turn_to,rate=2.42):
	var diff=goal-dog.position
	diff.y=0.
	var dist=diff.length()
	dog_speed=move_toward(dog_speed,minf(rate,maxf(.0,dist-.089)*4.17),dt*6.9)
	if dist>.098:dog.position+=diff.normalized()*minf(dog_speed*dt,dist)
	var look=diff if dist>.214 else turn_to-dog.position
	dog.rotation.y=lerp_angle(dog.rotation.y,atan2(look.x,look.z),1.-exp(-dt*9.84))
	dog_steps+=dt*dog_speed*7.132
	var gait=clampf(dog_speed*.88,.0,1.)
	for i in paws.size():paws[i].rotation.x=sin(dog_steps+([.0,PI,.47,PI+.47][i]))*.611*gait
	pieces.Yellow.rotation.x=sin(dog_steps*2.)*.039*gait
	pieces.Puppy.rotation.y=.167*sin(time*1.647)
	pieces.Puppy.rotation.x=lerpf(.028+.094*cos(time*2.6),.314,gait)
	pieces.Plume.rotation.z=sin(time*(8.3+3.8*gait))*.741
	pieces.Plume.rotation.x=.161*sin(time*3.1)
	dog.position.y=.009+.028*gait*absf(cos(dog_steps))
	material.set_shader_parameter("puppy",Vector2(dog.position.x,dog.position.z))
	return dist

func turn_flowers(g,dt):
	var here=g.player.position-P
	if here.distance_to(GARDEN)>12.:return
	for entry in petals:
		var node=entry[0]
		var look=here-node.position
		var angle=entry[1]
		if g.read.has("turn_home") and (g.eye.global_basis.z.dot(look.normalized())<.228 or not g.eye.is_position_in_frustum(node.global_position)):
			angle=atan2(look.x,look.z)
			node.rotation.y=lerp_angle(node.rotation.y,angle,1.-exp(-dt*5.61))

func tick(g,dt,play=""):
	time+=dt
	material.set_shader_parameter("companion",g.girl.position-P)
	if unlocked and not in_story and opened<1.:hinge(minf(1.,opened+dt*.812))
	if play!="fish":schooling(time)
	if not in_story:turn_flowers(g,dt)
	if supper.root and supper.root.visible:supper.tick(dt,time)
	var foot=g.player.position-P
	blue.move(g,time,dt,dusk)
	mill.tick(g,time,dt)
	if in_story:
		if play=="" and not g.focusing and not g.ui.game:g.player.position.y=height(foot.z,foot.x)
		return
	if play=="" and not g.focusing:
		g.player.position.y=height(foot.z,foot.x)
		companion.walk(g,P,dt)
	bank.tick(g,dt)
	if play!="beans":
		var wait=Vector3(-4.553,0,-5.328) if unlocked else Vector3(-4.169,0,-5.266)
		if unlocked and foot.x< -3.729 and foot.z< -1.067:
			wait=Vector3(clampf(foot.x+.983,-8.917,-4.23),0,clampf(foot.z+.832,-7.603,-3.537))
		if unlocked and foot.x< -3.729 and foot.z>= -1.067:wait=Vector3(-6.414,.0,-1.573)
		run_dog(wait,dt,foot)
