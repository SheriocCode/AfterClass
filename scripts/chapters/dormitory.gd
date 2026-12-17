extends RefCounted
# A self-contained detour on a Friday night. The door works even if the player
# never touches the lamp. Everything can be left exactly as it was found.
const PORT=["桥洞底下","他家门口"]
const LINE_VARIANTS={"ticket":["远然|袋里还夹了张电影票。终点，%s。",PORT]}
const Seat=preload("res://scripts/world/seat_ticket.gd")
const HERE=Vector3(712.,0.,0.)
const TABLE=Vector3(.296,.819,-2.24)
const STOOL=Vector3(.164,0,-.837)
const TARGETS={
	"dorm_ticket":[HERE+TABLE+Vector3(0,.083,.012),"给小满留个座儿","",2.36],
	"jar_light":[HERE+Vector3(1.788,.984,.007),"把手电抵到玻璃瓶底下","寝室镜子下面有个旧罐头瓶。",1.879],
	"dorm":[HERE+Vector3(-.074,1.329,3.628),"下楼等爸爸","去三〇六门口。也可以再待一会儿，窗前有人搭了个小戏台。",2.27],
	"theatre":[HERE+Vector3(.369,1.349,-2.641),"坐下来放一场电影","",2.97],
	"bottle":[HERE+Vector3(1.853,1.168,-.327),"给暖壶换个地方","",1.96],
	"bedfoot":[HERE+Vector3(-1.365,.489,.845),"放在田昊床脚","",1.95],
	"parcel":[HERE+Vector3(-1.238,2.096,2.915),"看箱子上的地址","",1.94],
	"toprail":[HERE+Vector3(-1.32,1.827,-.625),"摸摸上铺的床栏","",1.869],
	"barsoap":[HERE+Vector3(2.301,1.621,-.681),"照一下镜子","",1.67],
	"uniform":[HERE+Vector3(-1.391,1.964,-2.763),"摸摸校服干了没","",2.162]}
const LINES={
	"dorm_ticket":["!ticket306","田昊|你给她写的几排？","远然|第三排。靠窗。","田昊|满打满算就俩凳子，哪来的第三排？","远然|你坐上铺去。","!desk306"],
	"jar_light":["远然|我拧开铁盖儿，放了半瓶水。里头好像还有点甜味。","王杰|别喝。我早上拿它泡的眼镜。","远然|你不戴眼镜啊？","王杰|对呀。","田昊|远然，你那副。","远然|……","王杰|来来来，先把灯关上。","!glass306"],
	"jar_borrow":["田昊|腾个瓶子。","王杰|我刷牙呢。","远然|王杰把牙刷往耳朵上一别，倒掉半缸水。","田昊|看上头。就顶棚上那团渍，你晃一下。","!glass306"],
	"jar_yard":["田昊|你看，我娘给我搭的短袖。","远然|你画这么小，回去了还穿得上？","田昊|念初中那会儿我娘来陪读，我磨了她半天，想买件带领儿的。","王杰|不是说住在你姑家吗？","田昊|嗯。她给我姑看孩子。表弟在院里喊一声妈，俩人一块儿答应。","田昊|那件短袖我姑给买的。买了件大号的，叫我穿完了留着给他。"],
	"jar_bus":["王杰|哎，开到哪儿了？","远然|县中，下一站……","田昊|甭报了，整条街都淹了。","远然|停电那天，我头一回听王杰喊我家那一站。","王杰|电池没了我给你换。今天我来开，谁也不用下。"],
	"jar_whale":["王杰|原来你每天抬头看它。","田昊|我一咳嗽，它就动一下。","远然|你别咳了。","田昊|我没咳。","远然|王杰把手电倒过来。鲸往窗外游了半截，尾巴还在寝室里。"],
	"theatre":["远然|那不是我的美术作业吗？","田昊|边儿。人家剪的是边儿。","远然|她连这个都留？",
		"田昊|她说你知道怎么演。船得送到右边，开灯试试。","!film306"],
	"bottle":["远然|我给你灌满了。","田昊|别，倒回去一口。","远然|你怕沉啊？","田昊|一会儿你就知道了。","!lift306"],
	"bedfoot":["!warm306","远然|塞子突然跳了一下。","田昊|哎，这一下，昨晚上打我脚心了。","远然|我把塞子松了松，给它留了一条缝。"],
	"parcel":["远然|纸箱上写着学校、楼号、寝室号。连上铺下铺都写上了。","田昊|我妈搁村里寄的。头一回寄包裹，怕给我送错了。",
		"远然|有一行叫雨洇了。","田昊|哦，那行是「你把秋裤穿上」。"],
	"toprail":["远然|一溜缺口，早上划一道？","田昊|哪儿呀。王杰那回半夜翻身，铁床响，磨的。","王杰|我掉下去过一次。","远然|疼吗？",
		"王杰|不疼。第二天起来，宿舍每个人都给我讲了一遍我是怎么掉下去的。"],
	"barsoap":["远然|镜子右下角，有人用牙膏写了个「不」。","田昊|去年的学长，写了「不许复读」。","远然|剩下的呢？","田昊|他今年自己来擦的。"],
	"uniform":["远然|袖子干了，兜里还是湿的。","田昊|我妈上个月缝的，左边比右边深。","远然|掏出个两毛的硬币。","田昊|两枚一毛的。别给我整出个两毛的硬币。"],
	"dorm":["!wait306","!ding306","父亲|远然——","远然|爸，我在这儿！","父亲|行了，人家六楼的都探头了。",
		"!leave306","!batch_day"]}
var root
var running=false
var nodes={}
var kettle
var kept
var projector
var cold
var doorway
var elapsed=0.
var next_bell=14.
var sound
var after=false
var boat
var bounce
var stub
var desk_view=[]
var water=preload("res://scripts/play/jar_light.gd").new()
var ferry=preload("res://scripts/play/ferry.gd").new()
var view
var mural
var sheet
var sleep_time=0.
var carried=false

func wall(w,at,size):
	var pt=at+HERE
	w.solid(pt.x,pt.y,pt.z,size.x,size.y,size.z)

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Dorm306")
	g.add_child(root)
	root.position=HERE
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for m in root.find_children("*","MeshInstance3D",true,false):nodes[m.name]=m
	Seat.load_pieces(w)
	boat=w.module("PaperFerry",TABLE,root,Vector3(0,-.113,0))
	stub=Seat.fold(g,boat)
	boat.hide()
	# A little light bounced off the loose sheets under the reading lamp.
	bounce=w.lamp(.371,1.165,-1.99,.259,"ffdaaa",.679,root)
	bounce.omni_attenuation=1.07
	bounce.light_specular=0.
	bounce.hide()
	wall(w,Vector3(0,-.088,0),Vector3(5,.176,7.772))
	for i in [-1,1]:
		wall(w,Vector3(i*2.434,1.59,0),Vector3(.166,3.5,7.524))
		wall(w,Vector3(0,1.6,i*3.697),Vector3(5.,3.42,.163))
		wall(w,Vector3(1.547*i,1.,3.246),Vector3(1.365,2.1,.788))
		wall(w,Vector3(i*1.828,1.13,1.479),Vector3(1.067,2.2,2.112))
		wall(w,Vector3(-.503 if i<0 else .971,.287,-1.638),Vector3(.417,.57,.431))
	wall(w,Vector3(-1.825,1.13,-.715),Vector3(1.057,2.2,2.118))
	wall(w,Vector3(2.021,.682,-.623),Vector3(.769,1.367,1.717))
	wall(w,Vector3(.318,1.123,-2.481),Vector3(2.326,2.25,.941))
	wall(w,Vector3(0,1.512,-3.096),Vector3(5.,3.2,.596))
	wall(w,Vector3(-1.83,1.119,-2.266),Vector3(1.27,2.31,1.423))
	for i in [-1,1]:
		for k in 3:
			for j in 2:
				var word=w.ink(str((1 if i<0 else 4)+k)+("  上" if j>0 else "  下"),1.565*i+(1-k)*.435,.748+j*.945,2.837,.027,"4e5953",PI,0,root)
				word.font=g.ui.press.hand
	w.ink("高 三　 3 0 6",-.021,2.54,3.62,.091,"6d3426",PI,0,root).font=g.ui.press.narrow
	w.ink("值 日",.296,1.5,3.647,.038,"604331",PI,0,root).font=g.ui.press.hand
	w.ink("不",2.31,1.492,-.518,.081,"b1bada",-PI*.5,-.089,root).font=g.ui.press.hand
	# Two mixed temperatures. The reading lamp only lights the surface below
	# the sheet. The projection has a separate diffuse response and no bloom.
	cold=w.lamp(-1.083,2.233,-2.622,.836,"93b4cb",5.901,root)
	cold.light_specular=0.
	cold.omni_attenuation=.874
	w.lamp(.796,2.546,1.88,.581,"87a1c3",4.31,root).light_specular=.045
	w.lamp(-1.323,1.354,.378,.148,"b1a288",1.862,root).light_specular=.012
	doorway=w.lamp(.041,2.142,3.174,.948,"f49759",3.354,root)
	doorway.light_specular=.067
	projector=w.lamp(.338,1.182,-2.521,.56,"ffb972",2.981,root)
	projector.light_specular=.074
	# Damp window with real geometry and a view of the opposite building.
	var glass=MeshInstance3D.new()
	glass.mesh=QuadMesh.new()
	glass.mesh.size=Vector2(3.38,1.976)
	transparent_window(glass,w)
	root.add_child(glass)
	glass.position=Vector3(0,1.839,-3.711)
	kettle=nodes.Kettle
	kept=kettle.transform
	if not g.snd.bank.has("rain"):g.snd.bank.rain=g.snd.synth("rain")
	sound=g.snd.loop("rain",-26)
	sound.stop()
	sound.pitch_scale=.816
	picture(g)
	water.install(g,self)
	root.hide()
	print("DORM_306_OK ",nodes.size())

func transparent_window(glass,w):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/nightglass.gdshader")
	mat.set_shader_parameter("dust",w.grain_map)
	glass.material_override=mat
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func picture(g):
	sheet=ShaderMaterial.new()
	sheet.shader=preload("res://shaders/pillowcase.gdshader")
	sheet.set_shader_parameter("dust",g.room.grain_map)
	nodes.Bedsheet.material_override=sheet
	if DisplayServer.get_name()=="headless":return
	mural=preload("res://scripts/play/river.gd").new()
	view=SubViewport.new()
	view.size=Vector2i(1248,762)
	view.disable_3d=true
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(view)
	view.add_child(mural)
	mural.typeface=g.ui.press.hand
	mural.narrow=g.ui.press.narrow
	sheet.set_shader_parameter("film",view.get_texture())

func refresh(g):
	boat.visible=after and not ferry.on
	bounce.visible=boat.visible
	if not view:return
	if g.west.active or not running:
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	mural.scenario=ferry.on
	mural.t=elapsed
	mural.port=g.read.get("ferry_port","")
	mural.chalk=g.read.has("byline")
	if ferry.on:
		mural.fish=ferry.fish
		mural.boat=ferry.boat
		mural.heading=ferry.facing
		mural.dip=ferry.flick
		mural.black=ferry.dark
		mural.approach=ferry.beam
		mural.inspection=ferry.inspection
		mural.ally=ferry.ally
		mural.drift=ferry.angle
		mural.lightning=minf(.038,ferry.lightning) if g.ui.dim_flash else ferry.lightning
		mural.got_there=ferry.arrived
		mural.waves=ferry.waves
		mural.to_port=ferry.port
		mural.awake=ferry.uncovered
	mural.queue_redraw()
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	var light=1.-ferry.dark*.951 if ferry.on else .88
	sheet.set_shader_parameter("bulb",light)
	sheet.set_shader_parameter("tick",elapsed)
	sheet.set_shader_parameter("storm",mural.lightning if ferry.on else 0.)
	projector.light_energy=.368*light
	cold.light_energy=lerpf(.443,.861,light)
	doorway.light_energy=.889+(ferry.beam*.97 if ferry.on else .067*sin(elapsed*2.8))

func move_flask(g):
	carried=g.read.has("bottle") and not g.read.has("bedfoot")
	if carried:
		if kettle.get_parent()!=g.eye:kettle.reparent(g.eye,false)
		kettle.position=Vector3(.318,-.588,-.559)
		kettle.rotation=Vector3(.068,.511,.114)
	else:
		if kettle.get_parent()!=root:kettle.reparent(root,false)
		kettle.transform=kept
		if g.read.has("bedfoot"):
			kettle.position=Vector3(-1.65,.472,.738)
			kettle.rotation.y=.25

func september(g,inside=false):
	g.pending="dorm"
	g.timeline=g.story["september"].duplicate(true)
	g.studio.recall(g,"september")
	if g.read.has("north_cut"):
		var c=g.read.north_cut
		var letter="放录像那会儿，你俩笑啥呢？全班跟着乐。"
		if g.read.get("north_alone",false):letter="你交的那段，咋全是等红灯的车？你不是回村了？"
		elif g.read.north_muted:letter="李佳说你那一段没声儿，她拧了两回电视。"
		elif c=="minnows":letter="你那条鱼一出来，班主任叫我按个暂停，非说是他养的。"
		elif c=="shells":letter="黄黄的片子上次没放完。隔壁班看了，问它学号多少。"
		g.timeline.insert(2,"王杰|"+letter)
	if inside:g.timeline.pop_front()
	g.advance()

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.dad.hide()
	g.girl.hide()
	g.mist.hide()
	root.show()
	g.late=true
	running=true
	g.focusing=false
	elapsed=0.
	sleep_time=0.
	after=g.read.has("ferry_port")
	if g.snd.audible:sound.play()
	g.ui.date_card="三〇六    ·    2001 年 9 月 21 日"
	g.ui.date_time=4.32
	g.ui.band=""
	g.snd.hum.volume_db=-38.
	g.snd.air.volume_db=-30.
	var env=g.room.env
	env.ambient_light_energy=.274
	env.ambient_light_color=Color("8195b5")
	env.fog_density=.013
	env.fog_light_color=Color("475663")
	env.background_color=Color("25314a")
	g.ui.lens.set_shader_parameter("cold",.364)
	g.ui.lens.set_shader_parameter("fright",0.)
	stub.visible=g.read.has("dorm_ticket")
	# A finished screening still belongs beside the sheet. Starting on the
	# threshold speaks Tian Hao's part before the player even moves.
	if after and not g.read.has("wetwindow"):
		g.place(HERE+STOOL,HERE+Vector3(.334,1.43,-2.682) if stub.visible else TARGETS.dorm_ticket[0])
	else:
		g.place(HERE+Vector3(-.128,0,2.896),HERE+Vector3(.244,1.374,-2.481))
	move_flask(g)
	water.set_jar(g)
	refresh(g)

func leave(g):
	if not running:return
	running=false
	if kettle.get_parent()!=root:kettle.reparent(root,false)
	kettle.transform=kept
	carried=false
	sound.stop()
	if view:view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.hide()
	g.ui.bike_talk=0.
	g.ui.date_time=0.

func walk(g,dt):
	elapsed+=dt
	if carried:
		kettle.visible=not ferry.on
		kettle.rotation.z=.136+sin(g.step*8.3)*.076*minf(1.,g.player.velocity.length())
	sleep_time-=dt
	if sleep_time<0.:
		sleep_time=.097
		refresh(g)
	next_bell-=dt
	if next_bell<0.:
		next_bell=18.78
		g.snd.fx("ring",-24,1.162,HERE+Vector3(.426,1.864,-3.964))
	if g.ui.caption!="" or g.focusing:return
	if after and not g.read.has("wetwindow") and g.player.position.z>1.61:
		g.read["wetwindow"]=true
		if g.read.has("dorm_ticket"):g.night.cue_voice(g,"田昊","哎，别把她那张票弄掉了。")
		else:g.night.cue_voice(g,"田昊","远然，周末把船带给她。跟她说座儿满了。")
		g.saves.save(g)

func offer(g,ids):
	if g.phase!="dorm":return
	for k in TARGETS:
		if k=="dorm" or (k=="bedfoot" and not carried) or (k=="dorm_ticket" and not after):continue
		if k=="jar_light":ids.append(k)
		elif k=="theatre" and not g.read.has("ferry_port"):ids.append(k)
		elif k!="theatre" and not g.read.has(k):ids.append(k)

func paper_first(g):
	# From the stool, look up to pay for the screening, down to reserve
	# a place. The same screen direction should never buy both tickets.
	if not after or not boat.visible:return false
	var paper=g.eye.global_position.direction_to(TARGETS.dorm_ticket[0])
	var film=g.eye.global_position.direction_to(TARGETS.theatre[0])
	return -g.eye.global_basis.z.dot(paper-film)>.002

func insert_ticket(g):
	g.locked=true
	g.ui.dot=false
	g.focusing=true
	desk_view=[g.eye.transform,g.eye.fov]
	var base=boat.global_position
	g.eye.look_at_from_position(base+Vector3(.028,.256,.416),base+Vector3(0,.084,0),Vector3.UP)
	g.eye.fov=37.
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.tween_interval(.25)
	t.tween_callback(func():
		g.snd.fx("paper",-15.,1.18,base)
		stub.position=Seat.INSERT+Vector3(.058,.192,.051)
		stub.show())
	t.tween_property(stub,"position",Seat.INSERT,.369).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(.32)
	await t.finished
	g.locked=false
	g.ui.dot=true
	g.advance()

func event(g,cmd):
	match cmd:
		"ticket306":
			insert_ticket(g)
			return true
		"desk306":
			g.eye.transform=desk_view[0]
			g.eye.fov=desk_view[1]
			desk_view=[]
			g.focusing=false
		"lift306","warm306":
			move_flask(g)
			g.snd.fx("tin",-13,.742,kettle.global_position)
			if carried:g.ui.tip("田昊在左手靠门的下铺。",5.)
		"glass306":
			water.begin(g)
			return true
		"film306":
			ferry.begin(g)
			return true
		"wait306":
			if carried:
				g.read["bedfoot"]=true
				move_flask(g)
				g.timeline.push_front("远然|临走，我把壶搁在他床脚。隔着被子试了试，不烫。")
		"ding306":g.snd.fx("ring",-12,1.1)
		"leave306":
			if g.ui.home.active:
				g.read["jar_downstairs"]=true
				g.pending="dorm"
				g.timeline.clear()
				g.saves.save(g)
				g.ui.home.open(g,true)
				return true
			leave(g)
	return false

func recall(g,id):
	if id=="theatre":
		var r=g.read
		if r.has("film_paused"):
			g.timeline=["田昊|再给他们来一遍？","!film306"]
			return
		# Keep the two boys' question and answer together, even with a full
		# summer. The room is empty of classmates from the girls' dorm.
		var marks=[]
		if r.get("north_fish",0)>0:
			marks.append("远然|她把鱼尾巴剪了个小豁口。桥底那条小的，就缺这么一块。")
		elif r.has("north_shift"):
			marks.append("远然|鱼后头是那扇卷帘门。她把车库那张样片给剪了。")
		if r.has("summer_window"):
			marks.append("远然|鱼肚子底下，还留着半个跟我们家窗花一样的口子。")
		if r.has("patch_sound"):
			marks+=["田昊|底下还有字。道具，要一颗卷心菜。","远然|……拿搪瓷缸子敲三下吧。轻点儿。"]
		if r.has("creek_touch"):
			marks.append("远然|我拿两个小拇指头一碰，灯前面就有了两块青石。")
		g.timeline=g.timeline.slice(0,3)+marks+g.timeline.slice(3)
	if id=="bags" and g.read.has("ferry_port"):
		var end=PORT[0] if g.read.ferry_port=="bridge" else PORT[1]
		g.timeline.insert(2,LINE_VARIANTS.ticket[0]%end)
	if id=="kettle" and g.read.has("bedfoot"):
		g.timeline=["田昊|这壶还记得你。","远然|上回顶你脚心那个？","田昊|嗯。我妈给它换了个塞子。还是跳。"]
	if id=="gate_boat" and g.read.has("ferry_port"):
		var lines=["陈小满|上次你说寝室的座儿满了。王杰说，其实一共就俩人。","远然|他光数了下铺，上铺还有俩。"] if g.read.has("wetwindow") else ["陈小满|那条鱼，你后来还演过吗？","远然|就一场。下雨那天。"]
		if g.read.has("dorm_ticket"):
			lines=["陈小满|你给我留的那个座儿，我坐过了。","远然|你上我们寝室去了？","陈小满|三排靠窗。你们下楼做操那天。","陈小满|那块玻璃上有个泡。隔着它看，操场上有两个你。"]
		if g.read.get("ferry_hidden")==true:lines+=["陈小满|你关了灯以后，鱼肚子上是不是还有点亮？","远然|嗯。","陈小满|那一小块，剪的是我旧闹钟的指针。"]
		else:lines+=["远然|查寝的也看了。","陈小满|那她收票了没？","远然|她给了块水果糖。"]
		g.timeline+=lines
	if id=="jar_light":
		if g.read.has("jar_mask"):g.timeline=["!glass306"]
		elif not g.read.has("peach_jar"):g.timeline=LINES.jar_borrow.duplicate()
		elif g.read.has("photo_pasted"):g.timeline.insert(1,"远然|放电影的，来。借个光。")
	if id=="gate_jar" and g.read.has("jar_seen"):
		var back={
			"yard":["陈小满|衣裳后来干了没？","远然|干了。上铺那小子拿电扇吹了一晚上，给吹到你家绳上去了。"],
			"bus":["陈小满|县中，下一站？","远然|咱俩再坐一站。","陈小满|再坐一站就得走着回来。","远然|嗯。","陈小满|那好。"],
			"whale":["陈小满|王杰说你们宿舍在四楼。","远然|三楼。","陈小满|怪不得。我站在食堂门口盯着四楼，等了半天也没等到那条鲸。"]}
		g.timeline+=back[g.read.jar_seen]
