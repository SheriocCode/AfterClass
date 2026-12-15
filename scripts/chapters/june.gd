extends RefCounted
# Before July exams the same room has become an examination hall.
const Here=Vector3(2100.,0.,0.)
var china=preload("res://scripts/world/borrowed_bowl.gd").new()
const Face=preload("res://scripts/play/slate_face.gd")
const TARGETS={
	"blackrag":[Here+Vector3(.084,1.591,-4.7),"接过湿抹布","前黑板底下搭着块带红边的抹布。",2.27],
	"raincheck":[Here+Vector3(4.832,.417,-3.683),"拎起水桶，去倒水","黑板右边的门开着。可以在窗边再坐一会儿，也可以拎桶下楼。",2.24],
	"june_window":[Here+Vector3(-2.713,1.192,.487),"和她再坐一会儿","",1.738],
	"june_cards":[Here+Vector3(-2.579,.819,.013),"写个通信地址","",1.608],
	"june_books":[Here+Vector3(-3.166,1.121,3.881),"看看谁还没来拿书","",1.831],
	"june_left":[Here+Vector3(-3.277,1.888,-4.713),"看考场安排","",1.862],
	"june_rear":[Here+Vector3(.053,1.594,4.665),"凑近听一听","",2.007],
	"june_drip":[Here+Vector3(4.611,.672,-1.044),"撑一下她的伞","",1.758]}
const LINES={
	"blackrag":["李佳|你拿抹布蘸点水，干擦他们说有印儿。","赵小满|留一句给我吧。","周远|留胳膊上？","赵小满|这张描图纸。趁粉笔末没干，按一下。","!pass_rag"],
	"dry_first":["赵小满|再绞绞。你看，水顺着胳膊往下流呢。"],
	"wet_reply":["!chalk_echo","广播|第三考场。检查墙面、桌面、桌斗。","广播|确认无个人物品后，方可离开。","!grow_forms","赵小满|周远。你看我桌上。","周远|有块牌子……你那儿看不见？","赵小满|连课桌缝里的自动铅都给我抠走了。咱俩坐了两年呢。"],
	"raincheck":["周远|楼道里，一桶水从一头提到另一头。","周远|我故意没倒干净。上来的时候，桶就不乱晃。","!adult_day","门卫|小伙子，最后一间了。拿完把灯关上。"],
	"june_window":["!come_back","赵小满|你看，窗子朝哪儿？","周远|操场。","赵小满|北边。北窗好，早上画个石膏鼻子，画到下午，阴影还在这儿。","周远|开个铺子就画鼻子？",
		{"plan":"赵小满|一半给我妈，开个小饭桌。她做饭，我教画画。"},"赵小满|有时候她上完夜班，还得骑车送我去上课。我俩谁都撑不住。","周远|那我去干点儿什么啊？","赵小满|你还真的来呀。","周远|小满把一块橡皮从那头慢慢推过来。",{"loose_window":"赵小满|你先来给我修修窗子吧。把这块儿垫底下，看还响不响。"},"!stand_again"],
	"june_cards":["周远|同学录最后一栏，二十年后想在哪里见面。","赵小满|我写了学校。他们嫌我偷懒。","周远|那我跟你写一样的。","赵小满|这样，你写学校，我写几点。","周远|她拿蓝笔在我的「县中」后面，写了个「第二节下课」。"],
	"june_books":["周远|好多书搁在后头，说是留给下届。","李佳|二楼那个学妹还专门找我要错题本。","周远|你给了？","李佳|我说等我考完。要考得不好，人家凭什么照着我错一遍。","周远|书架下边，铅笔写着她的考号。后头又添了「借，九月还」。"],
	"june_left":["考场安排|第一排从门口起，单人、单桌、单行。","周远|三号位和四号位隔着条过道，各有各的一套卷。","李佳|哎，明年新生一来，还得有人把这些桌子往一块儿拼呢。"],
	"june_rear":["周远|隔壁在对英语答案。","隔壁|一，B。二，A。三，B。四，C。","隔壁|五，留在县里。六，厂里子弟。七，家里同意。","周远|我贴着墙，等第八题。","隔壁|第八题没印全。不计分。"],
	"june_drip":["周远|三把伞都在漏雨。","赵小满|朱老师刚才走，问我要不要一起。","周远|那你怎么不跟她走？","赵小满|因为第四把伞在你书包里啊。"]}
const RUB=[
	["李佳|要是我嗓子破了音，你也在底下唱大点儿。","周远|后来每次听那首歌，有个字我都故意早进半拍。"],
	["周远|田昊要拿这张纸贴在闹钟上。我给他比量了一下，正好能遮住六点。","田昊|再往右搁点儿，七点也给我盖上。"],
	["周远|王杰说他爸拍了十几年全家福，没在一张上头站过。","赵小满|你去给他拍。他爸再躲，你就让他扶架子。"],
	["赵小满|我这两扇窗子，怎么一扇高一扇低。","周远|这张纸给你。拿回家照着改。","赵小满|你拿着。我自己会画。"]]
const RETURN=[
	"周远|纸上还留着一个唱字。李佳，跟你说一声，这回我可不替你唱了。",
	"周远|玻璃里有只闹钟。田昊还欠自己一个翻身觉。",
	"周远|前天我去王杰家洗照片，门上贴了张全家福。他爸一手扶着架子，另一只手不知往哪儿放。",
	"周远|手一拿开，玻璃上有两扇小窗。这一次，我没把高的那扇擦掉。"]
var duster=preload("res://scripts/play/duster.gd").new()
var root
var nodes={}
var notices=[]
var running=false
var sky
var tube
var rain
var seat
var weather
var time=0.
var reveal=0.
var drip=0.
var family=false
var cool=0.

func barrier(w,x,z,width,depth):
	w.solid(Here.x+x,1.243,z,width,2.54,depth)

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("DrySlate06")
	g.add_child(root)
	root.position=Here
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):nodes[part.name]=part
	w.solid(Here.x+1.46,-.082,0,11.21,.164,10.178)
	for s in [-1,1]:barrier(w,1.461,4.87*s,11.27,.286)
	barrier(w,-3.873,0,.452,10)
	barrier(w,3.978,.878,.348,8.163)
	barrier(w,4.612,-4.652,1.291,.464)
	barrier(w,7.019,0,.198,10.437)
	barrier(w,-3.189,4.323,.69,.84)
	barrier(w,4.79,-.931,.71,.987)
	barrier(w,5.759,-1.209,.526,.549)
	barrier(w,4.835,-3.692,.332,.336)
	barrier(w,0,-4.699,5.536,.359)
	for j in 4:
		for id in ["WindowBay","Pleats","Radiator"]:w.module(id,Vector3(-3.74 if id=="Radiator" else -4.,0,(j-1.5)*2.5),root)
	var d=g.ui.press
	w.ink("第三考场",-3.272,2.15,-4.711,.086,"703e31",0,0,root)
	w.ink("六月     星期五",3.27,2.263,-4.683,.056,"ead5a6",0,0,root)
	w.ink("28",3.27,1.991,-4.681,.291,"94372e",0,0,root).font=d.narrow
	w.ink("距高考  九天",3.27,1.746,-4.681,.066,"533325",0,0,root)
	w.ink("高 三   三 班",3.814,2.793,-3.998,.068,"e9dec2",-PI*.5,0,root)
	w.ink("通 信 地 址",-2.581,.812,-.047,.021,"394344",.017,-PI*.5,root)
	for j in 3:w.ink(["沉 着","细 心","守 时"][j],(1-j)*2.579,2.901,4.689,.293,"e8ce9f",PI,0,root)
	w.ink("请 把 属 于 你 的 东 西 带 走",0,1.829,4.677,.194,"d3d7ba",PI,0,root).font=d.hand
	for i in range(5):
		var x=(i-2)*1.3445
		for j in range(6):
			var at=Vector3(x,0,(j-2)*1.183+.019)
			var code=(4-i)*6+(j if i%2==0 else 5-j)+1
			var wood="Ash" if (i+j*5)%3==0 else "Oak"
			w.module(wood+"Desk",at,root)
			w.module(wood+"Chair",at+Vector3(.0,.0,.456),root,Vector3(.0,sin(code*3.11)*.073,.0))
			barrier(w,x,at.z+.231,.667,.913)
			if not (i==0 and j==2):
				var tag=nodes.ExamTag.duplicate()
				root.add_child(tag)
				tag.position=at+Vector3.UP*.795
				w.ink("03   %02d"%code,0,.012,.129,.034,"382823",.0,-PI*.5,tag).font=d.narrow
			var flag=nodes.Hollow.duplicate()
			root.add_child(flag)
			flag.position=at+Vector3(.0,.699,.065)
			flag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var label=w.ink("服从调剂",.0,.997,.024,.117,"773327",0,0,flag)
			label.shaded=false
			notices.append([flag,label,flag.position,1.097+.153*j+.043*i])
			flag.hide()
	nodes.Hollow.hide()
	nodes.ExamTag.hide()
	duster.mount(g,root,nodes,Here)
	sky=w.sun.duplicate()
	root.add_child(sky)
	sky.light_color=Color("b4c7d5")
	sky.light_energy=.64
	sky.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sky.directional_shadow_max_distance=26.
	sky.look_at(Here+Vector3(1.,-.359,.27),Vector3.UP)
	tube=w.lamp(.0,2.924,-2.647,1.088,"dde7cf",5.959,root)
	w.lamp(-2.922,2.63,.447,.867,"b9d9e1",5.272,root)
	w.lamp(5.364,2.627,-3.12,1.13,"bcdfeb",5.637,root)
	w.lamp(.739,2.263,3.448,.497,"ffc795",4.379,root)
	rainfall(root)
	root.hide()

func rainfall(place):
	weather=ShaderMaterial.new()
	weather.shader=preload("res://shaders/showers.gdshader")
	var rand=RandomNumberGenerator.new()
	rand.seed=628
	for side in [-1,1]:
		var drops=MultiMeshInstance3D.new()
		place.add_child(drops)
		drops.position=Vector3(-7.597 if side<0 else 10.563,1.,0.)
		var set_of_drops=MultiMesh.new()
		set_of_drops.transform_format=MultiMesh.TRANSFORM_3D
		set_of_drops.use_custom_data=true
		var streak=QuadMesh.new()
		streak.size=Vector2(.012,.242)
		set_of_drops.mesh=streak
		set_of_drops.instance_count=1348
		for i in set_of_drops.instance_count:
			var position=Vector3(rand.randf_range(-3.,3.),-1.,rand.randf_range(-9.,9.))
			set_of_drops.set_instance_transform(i,Transform3D(Basis(Vector3.UP,PI*.5).rotated(Vector3.RIGHT,.056),position))
			set_of_drops.set_instance_custom_data(i,Color(rand.randf(),0.,rand.randf()))
		drops.multimesh=set_of_drops
		drops.custom_aabb=AABB(Vector3(-4.,-9.,-11.),Vector3(8.,18.,22.))
		drops.material_override=weather
		drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func enter(g,id):
	build(g)
	root.show()
	if g.read.has("noon_voice"):china.put(g,root,Vector3(-1.358,.743,-4.636),true,true)
	elif china.node:china.node.hide()
	running=true
	g.late=true
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.girl.show()
	g.girl.stand(false)
	g.girl.hold_item=""
	g.girl.carry(false)
	g.girl.following=true
	g.girl.feeling=.186
	g.girl.position=Here+Vector3(-2.689,0.,.477)
	g.girl.rotation.y=PI
	g.girl.update_contact()
	g.place(Here+Vector3(.676,0.,1.42),Here+Vector3(-.319,1.531,-4.668))
	g.ui.date_time=4.37
	g.ui.date_card="六月二十八    ·    晚自习"
	g.ui.band=""
	g.snd.hum.volume_db=-32.
	g.snd.air.volume_db=-28.
	if not g.snd.bank.has("rain"):g.snd.bank.rain=g.snd.synth("rain")
	if not is_instance_valid(rain):rain=g.snd.loop("rain",-24.)
	rain.pitch_scale=.873
	g.room.enamel.set_shader_parameter("breeze",.918)
	var env=g.room.env
	env.ambient_light_color=Color("bfd3de")
	env.background_color=Color("8cabb4")
	env.fog_light_color=Color("6d9598")
	env.fog_density=.024
	env.ambient_light_energy=.387
	family=id=="raincheck" and not g.read.has("june_window")
	reveal=2.784 if family else 0.
	cool=1. if family else .0
	time=0.
	drip=.9
	duster.settle(g.read.get("slate_keep",3) if id=="raincheck" else -1)
	if id=="raincheck":
		g.read.slate_keep=g.read.get("slate_keep",3)
		g.place(Here+Vector3(.143,0.,-3.696),Here+Vector3(-1.224,1.493,1.32))
	tick(g,.0)

func leave(g):
	if not running:return
	running=false
	if is_instance_valid(rain):rain.queue_free()
	root.hide()
	g.ui.lens.set_shader_parameter("cold",.0)
	g.ui.lens.set_shader_parameter("fright",.0)

func offer(g,candidates):
	for id in ["june_left","june_books","june_cards","june_drip","june_rear"]:
		if not g.read.has(id):candidates.append(id)
	if g.phase=="raincheck" and not g.read.has("june_window"):candidates.append("june_window")

func event(g,cmd):
	match cmd:
		"pass_rag":
			duster.begin(g)
			return true
		"grow_forms":
			family=true
			reveal=.0
			g.snd.fx("chair",-18,.617,Here+Vector3(-2.679,1.,.017))
		"come_back":
			family=false
			seat=[g.player.position,g.player.rotation.y,g.eye.rotation.x]
			# A few minutes side by side in an aisle which used to fit two desks.
			g.hold_view(Here+Vector3(-1.813,-.295,.718),Here+Vector3(-2.736,1.163,-.046),59.2)
			g.snd.fx("bell",-24,.818,Here+Vector3(-4.93,0.,-1.13))
		"stand_again":
			g.focusing=false
			g.player.position=seat[0]
			g.player.rotation.y=seat[1]
			g.eye.rotation.x=seat[2]
		"chalk_echo":
			g.timeline=RUB[g.read.slate_keep]+g.timeline
	return false

func tick(g,dt):
	time+=dt
	for i in 2:nodes["SummerFan"+str(i)].rotation.y+=dt*(4.789 if i==0 else 2.737)
	weather.set_shader_parameter("seconds",time)
	var rested=g.read.has("june_window")
	weather.set_shader_parameter("rain",.217 if rested else 1.)
	if is_instance_valid(rain):rain.volume_db=move_toward(rain.volume_db,-38. if rested else -24.,dt*4.9)
	if rested and g.focusing and g.ui.caption!="":
		g.eye.position.y=1.569
		g.player.position.y=-.295
	drip-=dt
	if drip<=0.:
		drip=1.903+.552*sin(time)
		g.snd.fx("pipe",-24,1.27+sin(.618*time)*.191,Here+Vector3(5.732,.147,-1.178))
	reveal=move_toward(reveal,3.12 if family else 0.,dt*(1. if family else 2.236))
	cool=move_toward(cool,1. if family else 0.,dt*.754)
	sky.light_energy=.68-.46*cool
	tube.light_energy=1.217-cool*.62
	g.ui.lens.set_shader_parameter("fright",cool*.117)
	g.ui.lens.set_shader_parameter("cold",.119+cool*.577)
	if reveal==0. and family==false:
		if notices[0][0].visible:
			for info in notices:info[0].hide()
		return
	for info in notices:
		var flag=info[0]
		var t=smoothstep(info[3],info[3]+.627,reveal)
		flag.visible=t>.06
		if not flag.visible:continue
		var path=g.eye.global_position-flag.global_position
		flag.rotation.y=atan2(path.x,path.z)
		flag.position.y=info[2].y-.911*(1.-t)
		flag.scale.y=t

func recall(g,id):
	if id=="raincheck":
		if g.read.has("june_window"):
			g.timeline.push_front("周远|她在后头喊「周远」。我回头，她把伞扔给我。")
		if g.read.has("june_drip"):g.timeline.push_front("赵小满|明天别带。搁窗台晾着，周一我收。")
	if id=="june_window" and g.read.has("june_cards"):
		g.timeline.insert(1,"赵小满|你记牢了啊。第二节下课，别跟着人家做操去了。")
	if id=="lastglass" and g.read.has("slate_keep"):
		g.timeline.insert(2,RETURN[g.read.slate_keep])
		if g.read.has("june_window"):
			g.timeline.insert(3,"周远|窗框下面那块橡皮，还真得靠它。这扇窗一点也不响。")
		if g.read.has("june_cards"):
			var cut=g.scenario.anchor(g.timeline,"anyone")
			if cut>=0:g.timeline.insert(cut,"周远|还有十六年。我们约的第二节下课，得上哪儿去等？")
