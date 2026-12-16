extends RefCounted
# The yard seen through the window in January is the one you enter in July.
const Paper=preload("res://scripts/play/rosette.gd")
const HERE=Vector3(2300.,0.,0.)
const PANE=Vector3(.10375,1.458,-2.314)
const TARGETS={
	"snowcut":[HERE+Vector3(-.511,.806,.122),"拿起剪子","方桌上有一沓红纸。",2.036],
	"nightline":[HERE+Vector3(.699,.929,-1.954),"接电话","铃响了。窗台下有一部红电话。",1.966],
	"firelight":[HERE+Vector3(2.339,1.241,-2.241),"开门，给奶奶搭把手","院里亮了。拉开贴福字的那扇木门。",1.926],
	"eve_glue":[HERE+Vector3(-2.352,1.113,-1.477),"捞一捞锅刷子","",2.027],
	"eve_envelope":[HERE+Vector3(-2.378,.778,.577),"摸摸枕头下面","",2.138],
	"eve_sweet":[HERE+Vector3(-1.776,.862,.965),"剥块糖","",1.617],
	"eve_clock":[HERE+Vector3(.908,1.679,2.187),"撕一页日历","",1.643],
	"eve_dinner":[HERE+Vector3(2.526,.918,.21),"数数盖帘上的饺子","",1.841],
	"eve_tv":[HERE+Vector3(-.063,.846,1.645),"调一调天线","",1.966],
	"eve_glass":[HERE+PANE,"往院里看","",1.972]}
const LINES={
	"snowcut":["奶奶|红的那面朝里，先叠两下。","远然|低头那一下，剪子的尖从我手心滑过去。","奶奶|哎，再斜着来一下。这不就八层了么。","!eve_cut"],
	"eve_rest":["奶奶|给我把剪子合上啊。"],
	"eve_hung":["!eve_press","奶奶|别拿手掌摁。隔张报纸。","远然|手指头蘸了点儿水，玻璃上多了半行印反的体育新闻。","!eve_ring","远然|谁啊？","奶奶|找你的。说是你们班三十六号。","!eve_free"],
	"nightline":["!eve_lift","电话那头|三十七？我都快把你家电话打坏了。记一下。","电话那头|初六返校改初四，退了五名以上的，家长也来一趟。",
		"远然|大年下的，谁记得自己退了几名。","电话那头|我这儿有。你后头王杰，退六个。下一个你通知。","远然|他留的是他们村小卖部的电话。",
		"电话那头|哦。那你让人给写张条，别到他那儿断了。","!eve_tv_on","电视里|向所有还守在电话机旁的家长，拜年。","远然|听筒里那个人在看春晚。可奶奶家的台，怎么在点名？","!eve_roll",
		"电视里|请收到通知的家长，放下手里的筷子。","远然|字幕换过去了。就剩「远然家长」四个字，跟钉死在上头似的。","!eve_dial",
		"小卖部|喂？……王杰啊？他跟他爸出门照相去了。","小卖部|你说。给他夹账本儿里，他妹妹一会儿来买醋。",
		["初四返校。退了六名，叫他爸也来。","初四返校。再给我回个电话。","eve_write","eve_call"]],
	"eve_write":["!eve_written","小卖部|你等会儿，我这圆珠笔冻住了。","小卖部|六名……六名用不用拿红的写？","远然|不用。给他对折一下吧。","!eve_fire"],
	"eve_call":["!eve_private","小卖部|怎么回话，还打到你家？","远然|嗯。就说找远然，响两声我就接。","小卖部|行，你在跟前等着啊。","!eve_fire"],
	"firelight":["!eve_coals","奶奶|给我扶着点儿门。手上都是面。","远然|堂屋里的电视，挨家挨户念着名字。","奶奶|给咱们也拜了没？","远然|拜了。咱家排第三十七。","!yard_dark"],
	"eve_glue":["奶奶|还烫着呢。你搅两下。","远然|竹篾上头，两道铁丝。底下秃得一边高一边低。","奶奶|你把那头短的朝里。炕上坐着刷，年年往这边使劲。","远然|我试了试，短的那边正好贴住锅底。"],
	"eve_envelope":["远然|压岁钱。上面写着，小然收。","奶奶|别摸了，你姑捎的。","远然|今年也不回来？","奶奶|人家给三天假。坐车得四天。","远然|我把信封翻了个面。姑把单位新宿舍的电话号码也写来了。"],
	"eve_sweet":["远然|咬开一块薄饼，里头粘着块软糖。","奶奶|你姑说你爱吃，给你寄了一箱。","远然|我几岁的时候说的呀。","奶奶|你姑还在这院里住的时候。"],
	"eve_clock":["远然|我撕早了。想把二十三号塞回去，那道铁丝怎么也穿不回原来的孔。","奶奶|给我。","远然|她把今天压在了明天底下，让我去拿糨糊。"],
	"eve_dinner":["远然|有一个饺子撑开了口。","奶奶|这个留给我。","远然|另起一锅？","奶奶|煮一锅。谁碗里有两个饺子皮，谁就欠我一个。"],
	"eve_tv":["奶奶|别松手。对，就这样。","远然|我站在柜子边上，捏着一段天线。","电视里|让我们倒数。十，九，八，七……","远然|这还没吃晚饭呢！","奶奶|那是去年的。你去年站这头，跟今年换了个手。"],
	"eve_glass":["远然|煤缝里夹着一张黄纸。我每年都想知道上面写了什么。","奶奶|你写的呀。","远然|我写的？","奶奶|年年找你要一张废卷子。你专拣没判的给我。"]}
var scissors=preload("res://scripts/play/shears.gd").new()
var root
var pieces={}
var running=false
var paper
var bulbs=[]
var sun
var bulb
var cold
var fire
var glow
var preview
var tv=[]
var smokes=[]
var flare=[]
var receiver
var pose=[]
var elapsed=.0
var dusk=.0
var lit=false
var ringing=false
var interval=.0
var intrusion=false
var dim=.0
var off_hook=false
var crackling
var bank_fire
var opening=false
var opened=.0

func barrier(w,x,z,width,depth):
	w.solid(HERE.x+x,1.429,z,width,2.954,depth)

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Eve06")
	g.add_child(root)
	root.position=HERE
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):pieces[part.name]=part
	receiver=pieces.EveReceiver.position
	for part in [pieces.SugarTin,pieces.SugarStick,pieces.SugarCord]:part.hide()
	bank_fire=w.enamel.duplicate()
	pieces.FrostYard.material_override=bank_fire
	w.solid(HERE.x,-.085,0.,6.62,.17,5.11)
	for s in [-1,1]:
		barrier(w,3.219*s,.0,.249,5.199)
		barrier(w,.0,2.453*s,6.79,.267)
	barrier(w,-2.257,1.155,1.655,2.295)
	barrier(w,-2.358,-1.477,1.201,1.312)
	barrier(w,.137,2.035,1.984,.683)
	barrier(w,2.529,.217,.883,1.342)
	barrier(w,-.506,.047,1.593,1.025)
	barrier(w,.742,-1.926,.686,.56)
	barrier(w,-.185,-2.285,2.498,.486)
	var d=g.ui.press
	for i in 2:
		var verse=["平安二字值千金","和顺一门添百福"][i]
		for j in 7:
			w.ink(verse[j],1.374+i*1.712,2.144-j*.257,-2.293,.106,"292220",0,0,root).font=d.hand
	w.ink("四    季    平    安",2.232,2.711,-2.302,.106,"30221c",0,0,root).font=d.hand
	var fortune=w.ink("福",-.343,1.809,.172,.306,"302323",0,0,pieces.EveEast)
	fortune.font=d.hand
	fortune.rotation.z=PI
	w.ink("2 0 0 1    一 月",.91,1.828,2.188,.039,"7e3022",PI,0,root)
	w.ink("23",.91,1.68,2.187,.203,"963222",PI,0,root).font=d.narrow
	w.ink("腊月廿九   除夕",.91,1.492,2.187,.042,"4b3624",PI,0,root)
	# Numerals are actual print on the inclined keys. Keep the uneven
	# wear around the 0 and the 7, the two keys used to ring the county.
	for a in 4:
		for b in 3:
			var n=a*3+b
			var digit="123456789*0#"[n]
			var colour="80684f" if n in [6,10] else "443636"
			w.ink(digit,.698+.029*(b-1),.8953-.00255*a,-1.915+.025*a,.0164,colour,0,-PI*.5+.111,root).font=g.ui.press.mono
	w.ink("H    ·    821",.698,.904,-1.943,.0089,"eadab5",0,-PI*.5+.104,root).font=g.ui.press.mono
	w.ink("三  班",.936,.822,-2.021,.026,"564d3a",-.11,-PI*.5,root)
	w.ink("37    38",.938,.821,-1.964,.022,"433742",-.11,-PI*.5,root)
	make_screen(w,d)
	sun=w.sun.duplicate()
	root.add_child(sun)
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.light_color=Color("ffdfaa")
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=7.982
	sun.shadow_normal_bias=.263
	sun.shadow_bias=.036
	sun.look_at(sun.global_position+Vector3(-.223,-.275,1.),Vector3.UP)
	bulb=w.lamp(.042,2.238,.021,.746,"ffcf93",5.068,root)
	w.lamp(-2.228,1.937,-1.243,.344,"f8a760",2.477,root)
	cold=w.lamp(-.438,1.613,-2.18,.71,"c6dae5",3.628,root)
	glow=w.lamp(-.072,.887,1.506,.317,"b5dcca",1.777,root)
	fire=w.lamp(1.147,1.401,-4.46,0.,"ff893a",4.833,root)
	for p in [Vector3(1.307,2.147,-2.681),Vector3(-1.819,2.216,-2.713),Vector3(-2.743,2.03,-8.476),Vector3(2.624,2.036,-8.438)]:
		bulbs.append(w.lamp(p.x,p.y,p.z,.0,"ff602e",1.963,root))
	motes(Vector3(-2.358,1.044,-1.477),0,42,Vector2(.197,.291))
	motes(Vector3(-.55,.031,-5.916),1,468,Vector2(.015,.021))
	motes(Vector3(1.136,.102,-5.269),2,119,Vector2(.011,.026))
	motes(Vector3(1.136,.102,-5.269),3,56,Vector2(.181,.385))
	root.hide()

func make_screen(w,d):
	var screen=MeshInstance3D.new()
	screen.mesh=QuadMesh.new()
	screen.mesh.size=Vector2(.451,.333)
	root.add_child(screen)
	screen.rotation.y=PI
	screen.position=Vector3(-.062,.841,1.643)
	preview=ShaderMaterial.new()
	preview.shader=preload("res://shaders/television.gdshader")
	screen.material_override=preview
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 3:
		var label=w.ink("",0,.084-i*.083,.006,.046,"ffeed1",0,0,screen)
		label.font=d.hand if i==1 else w.serif
		label.shaded=false
		tv.append(label)
	broadcast(["县 有 线 台","恭 贺 新 春","二〇〇一年"])

func broadcast(lines):
	for i in 3:tv[i].text=lines[i]

func motes(at,kind,count,size):
	var mist=MultiMeshInstance3D.new()
	root.add_child(mist)
	mist.position=at
	var group=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.use_custom_data=true
	var plane=QuadMesh.new()
	plane.size=size
	group.mesh=plane
	group.instance_count=count
	var rand=RandomNumberGenerator.new()
	rand.seed=12300+kind
	for i in count:
		var x=rand.randf()
		var y=rand.randf()
		var z=rand.randf()
		var place=Vector3.ZERO
		if kind==1:place=Vector3((x-.5)*9.,.0,(z-.5)*6.497)
		elif kind>1:
			var radius=.532-y*.421+rand.randf_range(-.047,.044)
			place=Vector3(cos(x*TAU)*radius,y*1.319,sin(x*TAU)*radius)
		else:place=Vector3((x-.5)*.335,.0,(z-.5)*.307)
		group.set_instance_transform(i,Transform3D(Basis.IDENTITY,place))
		group.set_instance_custom_data(i,Color(rand.randf(),rand.randf(),rand.randf()))
	mist.multimesh=group
	mist.custom_aabb=AABB(Vector3(-6.,-1.,-4.),Vector3(12.,8.,8.))
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/embers.gdshader")
	mat.set_shader_parameter("kind",kind)
	mist.material_override=mat
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smokes.append(mat)
	if kind>1:flare.append(mist)

func enter(g,id):
	build(g)
	running=true
	g.late=true
	g.focusing=false
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.girl.hide()
	g.dad.hide()
	root.show()
	g.place(HERE+Vector3(.336,0.,1.282),HERE+Vector3(-.375,1.026,-1.531))
	for cue in ["paste","snip","coals"]:
		if not g.snd.bank.has(cue):g.snd.bank[cue]=g.snd.synth(cue)
	if not is_instance_valid(crackling) or crackling.is_queued_for_deletion():crackling=g.snd.loop("coals",-72.)
	crackling.volume_db=-72.
	g.snd.hum.volume_db=-41.
	g.snd.air.volume_db=-29.
	g.ui.date_time=4.12
	g.ui.date_card="北巷    ·    2001 年 1 月 23 日    除夕"
	g.ui.band=""
	g.room.enamel.set_shader_parameter("breeze",.0)
	var env=g.room.env
	env.ambient_light_color=Color("bec7d8")
	env.fog_density=.026
	elapsed=.0
	dim=.0
	off_hook=false
	hang()
	intrusion=false
	ringing=id=="nightline"
	interval=.179
	opening=false
	opened=.0
	lit=id in ["firelight","yardmeal","midnight"]
	dusk=1. if lit else .0
	broadcast(["县 有 线 台","恭 贺 新 春","二〇〇一年"])
	pieces.FoldBlank.visible=id in ["northyard","snowcut"]
	if not pieces.FoldBlank.visible:
		mount(g,g.read.get("eve_paper",Paper.GRANDMA))
		if lit:g.place(HERE+Vector3(.732,.0,-.938),HERE+Vector3(1.224,1.533,-2.318))
		else:g.place(HERE+Vector3(.618,.0,.377),HERE+Vector3(.46,1.249,-2.236))
	g.yard.land.dress(g,id)
	g.reunion.land.set_out(g,id)
	tick(g,.0)
	g.yard.tick(g,.0)

func mount(g,code):
	if is_instance_valid(paper):paper.queue_free()
	paper=Paper.mount(root,PANE,code)
	g.snd.fx("paper",-17.,.724)

func leave(g):
	if not running:return
	running=false
	g.yard.land.outdoors=false
	g.reunion.land.set_out(g,"")
	if is_instance_valid(crackling):crackling.queue_free()
	root.hide()
	g.ui.lens.set_shader_parameter("cold",.0)
	g.ui.lens.set_shader_parameter("fright",.0)

func offer(g,candidates):
	for id in ["eve_glue","eve_envelope","eve_sweet","eve_clock","eve_dinner","eve_tv","eve_glass"]:
		if not g.read.has(id):candidates.append(id)

func hold(g,at,look,fov):
	if pose.is_empty():pose=[g.player.position,g.player.rotation.y,g.eye.rotation.x,g.eye.fov]
	g.hold_view(HERE+at,HERE+look,fov)

func free_view(g):
	if pose.is_empty():return
	g.focusing=false
	g.player.position=pose[0]
	g.player.rotation.y=pose[1]
	g.eye.rotation.x=pose[2]
	g.eye.fov=pose[3]
	pose.clear()

func event(g,cmd):
	match cmd:
		"eve_cut":
			scissors.begin(g)
			return true
		"eve_press":hold(g,Vector3(-.453,-.063,-1.066),PANE+Vector3(.096,-.037,0.),51.)
		"eve_free":free_view(g)
		"eve_ring":
			ringing=true
			interval=.0
			hold(g,Vector3(.323,-.097,-.953),Vector3(.521,1.179,-2.116),58.)
		"eve_lift":
			ringing=false
			off_hook=true
			hang()
			g.snd.fx("key",-20.,1.126)
			hold(g,Vector3(.696,-.275,-1.126),Vector3(.733,.926,-1.938),39.1)
		"eve_tv_on":
			intrusion=true
			broadcast(["捧 起 电 话","给 您 拜 年","远 然 家 长"])
			g.snd.fx("buzz",-21.,.794)
			hold(g,Vector3(.165,-.271,.689),Vector3(-.043,.921,1.641),37.5)
		"eve_roll":
			broadcast(["高 二 三 班","还 差 一 户","王 杰 家 长"])
			g.snd.fx("bell",-19.,.602)
		"eve_dial":
			hold(g,Vector3(.549,-.144,-.954),Vector3(.747,.888,-1.896),41.)
			g.snd.fx("line",-23.,.977)
		"eve_private","eve_written":
			g.read.eve_message="note" if cmd=="eve_written" else "call"
		"eve_fire":
			intrusion=false
			lit=true
			off_hook=false
			hang()
			broadcast(["县 有 线 台","恭 贺 新 春","初 四 见"])
			g.snd.fx("knock",-19.,1.243)
			free_view(g)
		"eve_coals":
			g.snd.fx("door",-19.,.91)
			opening=true
			hold(g,Vector3(2.326,-.154,-1.592),Vector3(1.431,1.312,-5.561),53.)
		"eve_later":
			g.focusing=false
			pose.clear()
			if g.read.get("eve_message","note")=="call":
				g.timeline=["远然|晚上十点，电话响了半声。我把筷子都扔了。","王杰|喂。是我。你家也吃饺子？","远然|你怎么知道？","王杰|你奶奶在喊你捡筷子。"]+g.timeline
			else:
				g.timeline=["远然|初四那天，王杰他爸最早到校。","远然|带了三脚架，让我们给没来得及照全家福的同学腾点儿地方。"]+g.timeline
	return false

func recall(g,id):
	var r=g.read
	if id=="eve_glue":g.snd.fx("paste",-9.,1.122,TARGETS.eve_glue[0])
	if id=="theatre" and r.has("summer_window"):
		g.timeline.insert(1,"远然|鱼肚子底下，还留着半个跟我们家窗花一样的口子。")
	if id=="dorm" and r.has("eve_message"):
		var words=["王杰|我过年那会儿给你打电话，在小卖部门口练了好几遍。","远然|练什么？","王杰|我以为你要说分班了。练怎么跟人打听，你分哪班去了。"]
		if r.eve_message=="note":
			words=["王杰|过年那阵子，我妹到哪儿都跟人说，我哥考了个第六。","远然|小卖部那张条儿？","王杰|嗯。大伙儿都夸我。我爸听了一冬天，一次也没给纠正过来。"]
		g.timeline=words+g.timeline
	if id=="eve_hung" and r.get("eve_petals",0)<3:
		g.timeline.insert(1,"奶奶|剪得少也好。太阳一晒，碎花样最先掉。")
	if id=="summer_window" and r.has("eve_paper"):
		if r.eve_paper==Paper.GRANDMA:g.timeline.insert(2,"远然|这个样子，是我奶奶给我打的。")
		elif r.eve_paper==Paper.LEAF:g.timeline.insert(2,"远然|奶奶让我留宽点儿。就这朵没掉。")
		else:g.timeline.insert(2,"远然|我剪了"+str(r.get("eve_petals",9-r.eve_paper.count(0)))+"处。其他那几瓣都是跟着出来的。")
	if id=="june_window" and r.has("summer_window"):
		var slot=g.scenario.anchor(g.timeline,"loose_window")
		if slot>=0:g.timeline.insert(slot,"陈小满|我说的那间屋，窗花我可剪不来。过年还得上你家去。")

func hang():
	pieces.EveReceiver.visible=not off_hook
	pieces.LongCord.visible=off_hook
	pieces.ShortCord.visible=not off_hook

func tick(g,dt):
	elapsed+=dt
	dusk=move_toward(dusk,1. if lit or intrusion else .0,dt*.516)
	dim=move_toward(dim,1. if intrusion else .0,dt*.915)
	var t=elapsed
	var flicker=sin(t*4.27)*.12+sin(t*7.91)*.068 if g.bob else 0.
	var env=g.room.env
	env.background_color=Color("dbcbb9").lerp(Color("334569"),dusk)
	env.fog_light_color=Color("bda998").lerp(Color("404868"),dusk)
	env.ambient_light_energy=.409-.157*dusk-dim*.116
	g.ui.lens.set_shader_parameter("cold",.028+dim*.474)
	g.ui.lens.set_shader_parameter("fright",.129*dim)
	sun.light_energy=1.59-1.42*dusk
	bulb.light_energy=.617+.632*dusk-dim*1.061
	cold.light_energy=.586-.438*dusk
	glow.light_energy=.143+dim*(.575+flicker)
	bank_fire.set_shader_parameter("cinders",dusk*(.909+flicker) if lit else 0.)
	fire.light_energy=(3.63+flicker*1.872)*dusk if lit else 0.
	for lamp in bulbs:lamp.light_energy=dusk*.613
	for mat in smokes:mat.set_shader_parameter("seconds",t)
	for plume in flare:plume.visible=lit
	preview.set_shader_parameter("seconds",t)
	preview.set_shader_parameter("relay",dim)
	if ringing:
		interval-=dt
		if interval<=.0:
			interval=5.291
			g.snd.fx("ring",-14.,.867,TARGETS.nightline[0])
	if lit and is_instance_valid(crackling):crackling.volume_db=move_toward(crackling.volume_db,-37.+opened*20.,dt*(73. if opening else 19.))
	if g.ui.game==g.ui.home.story.spoon:return
	var bell=.004 if ringing and interval>4.23 and g.bob else .0
	pieces.EveReceiver.position=receiver+Vector3(.0,absf(sin(t*57.36))*bell,.0)
	hang()
	if opening:opened=move_toward(opened,1.,dt*(1.14 if g.bob else 5.))
	pieces.EveEast.rotation.y=-1.862*smoothstep(.0,.754,opened)
	pieces.EveWest.rotation.y=1.84*smoothstep(.136,1.,opened)
