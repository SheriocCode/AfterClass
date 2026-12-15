extends RefCounted
# May 31st 2002. An ordinary trip to the end of the hall, and a second trip
# back to a door that remembers letting you out. Stopping is an available verb.
const HERE=Vector3(580.,0.,0.)
const READ=Vector3(-.981,1.29,10.041)
const PANE=Vector3(1.947,1.66,.502)
const TABLE=Vector3(-.043,.948,-10.232)
const TARGETS={
	"bags":[HERE+TABLE,"领透明考试袋","走到倒计时牌下，长桌上还压着一个透明袋",2.362],
	"swipe":[HERE+READ,"把出门卡插进去","另一头是东楼梯，铁门右手支着一台铁皮打卡钟",2.22],
	"walkout":[HERE+READ,"从东楼梯下去","可以径直出门。也可以在黄号码布旁边停下来，听听响声。",2.22],
	"tapglass":[HERE+PANE,"敲敲这扇窗","",2.27],
	"bib":[HERE+Vector3(1.866,1.83,1.468),"认认运动会号码布","",2.169],
	"kettle":[HERE+Vector3(-1.071,1.336,2.451),"看看水房的留言","",1.873],
	"latepaper":[HERE+Vector3(1.796,1.78,-4.259),"读交班本","",1.948],
	"lastnight":[HERE+Vector3(1.794,1.782,11.086),"瞧瞧出门条","",2.08]}
const ORDER={"stapler":"bags","bags":"swipe","swipe":"walkout","walkout":"camera"}
const LINES={
	"bags":["!on_bag","周远|两根笔。一块橡皮。两支削好的铅笔。笔尖套着一截吸管。",
		"周远|标签上用蓝笔写着我名字。那个「远」，最后一捺拖到了背面。",
		"李佳|她说一筐四十八份，就你那个最费墨。","周远|谁写的？",
		"李佳|没看出来？那我可得告诉她。","!bag_taken","值班老师|走读生从东楼梯下。把卡打了，别让家里跟着等。"],
	"swipe":["!at_machine","!reject","打卡钟|周远。二十一点四十七分，已离校。","周远|我还没出去呢。",
		"打卡钟|请勿重复离校。","!again_day","校内广播|高三三班，应到四十八，已离校四十九。",
		"校内广播|请最后一位同学留下，等数字对上。","!window_sound","周远|这两下，我听过。"],
	"walkout":["!at_machine","!return_card","!night_exit","!photo_day"],
	"tapglass":["!at_glass","!signal","!glass_answer","!back_window"],
	"bib":["王杰|你看别针的背面。","周远|校运会。高二三班，三十七号。",
		"王杰|接力我掉了棒，连人带棒摔到隔壁道。你俩把我从煤渣里刨出来。",
		"周远|咱学校明明是塑胶的。","王杰|是吗？怎么我老记着，有人给我从手心里扒煤渣。"],
	"kettle":["纸条|最后走的人，把蓝壶灌满。","纸条背面|你每回都给灌到塞不上。少半口，留点气。",
		"周远|这是我头一回见有人把暖壶叫得跟个人似的。","田昊|你们通校的哪知道。冬天它搁我脚头，跟我睡一宿。"],
	"latepaper":["交班本|高三最后一次调座位，原则上按学生身高。","铅笔字|从九月到现在，我长了十一排。","红笔字|明早去校医室重新量。","铅笔字|老师你真的看这本啊。"],
	"lastnight":["出门条|事由，回家取备用眼镜。","王杰|我爸怕高考那两天出岔子，又给我配了一副。",
		"周远|那你怎么还戴旧的？","王杰|我爸给验的光。一戴黑板上就有两个倒计时。"]
}

var root
var nodes={}
var glow=[]
var lit=[]
var lamps=[]
var room_lights=[]
var people=[]
var sheets=[]
var semester
var machine
var badge
var register
var on_bag
var glass
var scanner
var clock=0.
var dark=false
var saved_at=[]
var taps=0
var striking=0.
var beat=0.
var last=-1.
var right=false
var memo=0.
var times=0
var silence=0.
var message=""
var echo_time=0.
var stepped={}
var local_noise=0.
var rattle=0.
var call_lamp
var running=false
var reflex
var reflect_camera
var floor_mat
var prev_camera=Transform3D.IDENTITY
var prev_lights=0

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("LateStudy06")
	g.add_child(root)
	root.position=HERE
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for item in root.find_children("*","MeshInstance3D",true,false):
		nodes[item.name]=item
		if item.name!="Stone":item.layers=3
	var pane=ShaderMaterial.new()
	pane.shader=preload("res://shaders/nightglass.gdshader")
	pane.set_shader_parameter("dust",w.grain_map)
	glass=nodes.WiredGlass
	glass.material_override=pane
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(7):
		lamps.append(nodes["TwinLamp"+str(i)])
		lit.append(w.lamp(.0,2.846,3.129*(i-3),1.106,"d7ecc5" if i%3 else "f3cb91",3.846,root))
		glow.append(0.)
	for i in range(3):
		room_lights.append(w.lamp(4.841,2.418,(i-1)*7.666,1.072,"cff5dd",6.66,root))
		var z=7.666*(i-1)
		printed(g,"高三（"+["二","三","四"][i]+"）班",1.721,2.88,z-2.854,.105,"f2dda1",-PI*.5).font=g.ui.press.sign
		printed(g,"值日安排",1.702,2.071,z-3.744,.052,"68452b",-PI*.5)
		printed(g,"晚自习值周",1.792,2.112,z+3.427,.059,"fff2cc",-PI*.5)
		printed(g,["周五  交接记录\n\n调座位  1 份\n\n桌椅  四十八套","无故缺席  零\n\n新领考试袋\n\n检查  铅笔","团员档案\n\n清点  就绪\n下楼请关灯"][i],1.79,1.613,z+3.427,.051,"443a27",-PI*.5).font=g.ui.press.hand
		printed(g,"距高考还有  37  天",6.716,2.076,z-3.564,.241,"dccd8d")
		printed(g,"5 月 31 日    星期五",6.261,1.616,z-3.565,.155,"e6dfbe")
		# Each of the three rooms has its own bank of seats and paper stacks.
		desks(g,z,i)
	for z in [-6.64,6.65]:
		printed(g,"安 全 出 口   →",0.,2.903,z+.053,.1,"f1ffe5").font=g.ui.press.sign
		printed(g,"←   东 楼 梯",0.,2.903,z-.053,.1,"f1ffe5",PI).font=g.ui.press.sign
		w.lamp(0,2.771,z,.417,"9febaf",2.696,root)
	semester=printed(g,"距 高 考 还 有   0 3 7   天",0,2.601,-11.093,.246,"ff744a")
	semester.font=g.ui.press.sign
	call_lamp=w.lamp(0.,2.445,-10.669,1.072,"f34b25",3.607,root)
	printed(g,"高 三 （ 3 ） 班",0,1.868,-11.197,.117,"fee6af")
	printed(g,"考试用品    按名领取\n\n通校的同学别落下",0,1.547,-11.196,.086,"f4e9bb").font=g.ui.press.hand
	printed(g,"考试袋",-.163,.949,-10.583,.034,"693824")
	printed(g,"正 常 饮 水",-.974,1.474,2.435,.065,"eef6dc",-PI*.5)
	printed(g,"3 7",1.854,1.829,1.469,.163,"6a2a23",-PI*.5).font=g.ui.press.sign
	printed(g,"东 楼 梯   ↑",.0,2.781,11.151,.169,"d9ffe6",PI).font=g.ui.press.sign
	printed(g,"通 校 生\n请 插 卡",-.982,.695,10.079,.054,"74382c",PI).font=g.ui.press.sign
	printed(g,"临 时 出 门 条\n\n高 三 （3） 班\n\n王   杰\n\n备用眼镜",1.56,1.67,11.186,.057,"564a32",PI)
	machine=printed(g,"请 插 卡",-.981,1.229,10.028,.044,"d9ffe5",PI)
	machine.font=g.ui.press.sign
	scanner=w.lamp(-.938,1.42,9.729,.672,"6aeeab",1.965,root)
	for z in [-9.,-.2,8.]:
		w.lamp(-1.683,2.047,z,.452,"7eb9e2",4.283,root)
	on_bag=printed(g,"周  远",-.072,.902,-10.319,.025,"292f49",.0,-PI*.5)
	on_bag.font=g.ui.press.hand
	badge=nodes.CardPass
	var nameplate=w.ink("周 远",0,.006,.014,.016,"172f41",PI,-PI*.5,badge)
	nameplate.shaded=false
	nameplate.font=g.ui.press.hand
	w.ink("通 校 证",0,.006,.045,.016,"faf4c9",PI,-PI*.5,badge).shaded=false
	badge.hide()
	# Readable chalk tallies on glass. Only visible after the corridor goes dark.
	for i in range(2):
		var m=printed(g,"丨" if not i else "、",1.884,1.712,.593-i*.18,.235 if not i else .256,"f8efbc",-PI*.5)
		m.font=g.ui.press.hand
		m.rotation.x=-.044+i*.092
		sheets.append(m)
	register=printed(g,"",1.878,1.506,.497,.071,"ffdc8f",-PI*.5)
	register.font=g.ui.press.hand
	setup_floor(g)
	for data in [[-1.989,0,.18,24.],[1.912,0.,.179,24.],[0.,-10.397,3.91,1.31],[0.,11.277,4.167,.39],[-.986,10.251,.573,.653],[-1.425,2.441,1.021,1.567],[-1.389,4.322,.568,1.126]]:
		w.solid(HERE.x+data[0],1.,data[1],data[2],2.26,data[3])
	for a in [[-1.548,5.714],[-1.376,-7.652],[-1.492,-2.926],[1.531,6.18],[1.566,-5.345]]:
		w.solid(HERE.x+a[0],.372,a[1],.54,.743,.56)
	print("LATE_STUDY_READY ",nodes.size())

func desks(g,z,i):
	var w=g.room
	var rng=RandomNumberGenerator.new()
	rng.seed=3214+i
	for kind in ["AshDesk","AshChair","Visitor0","Visitor2"]:
		var man=kind.begins_with("Visitor")
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=w.library[kind]
		mm.instance_count=15 if man else 30
		for j in mm.instance_count:
			var slot=j*2+(1 if kind=="Visitor2" else 0) if man else j
			var at=Vector3(3.152+(slot%6)*1.127,0.,z-1.958+floori(slot/6.)*1.112)
			if kind!="AshDesk":at.z+=.512
			var facing=0.
			if man:
				facing=-PI*.5+atan2(z-at.z,at.x-1.89)
				at.y=-.072
			elif kind=="AshChair":facing=rng.randf_range(-.13,.13)
			mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,facing),at))
		var set=MultiMeshInstance3D.new()
		set.multimesh=mm
		set.material_override=w.enamel
		set.layers=3
		set.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(set)
		if man:
			set.hide()
			people.append(set)

func printed(g,msg,x,y,z,h,c,yaw=0.,pitch=0.):
	var board=g.room.ink(msg,x,y,z,h,c,yaw,pitch,root)
	board.shaded=false
	board.layers=3
	return board

func setup_floor(g):
	if DisplayServer.get_name()=="headless":return
	reflex=SubViewport.new()
	reflex.gui_disable_input=true
	reflex.render_target_update_mode=SubViewport.UPDATE_DISABLED
	reflex.size=Vector2i(401,226)
	root.add_child(reflex)
	reflect_camera=Camera3D.new()
	reflect_camera.cull_mask=2
	reflect_camera.far=43.
	reflex.add_child(reflect_camera)
	reflect_camera.current=true
	floor_mat=ShaderMaterial.new()
	floor_mat.shader=preload("res://shaders/stone.gdshader")
	floor_mat.set_shader_parameter("view",reflex.get_texture())
	floor_mat.set_shader_parameter("grain",g.room.grain_map)
	nodes.Stone.material_override=floor_mat

func reflect(g,force=false):
	if not reflex:return
	var pose=g.eye.global_transform
	if not force and pose.is_equal_approx(prev_camera) and is_equal_approx(reflect_camera.fov,g.eye.fov) and clock<local_noise+.28:return
	local_noise=clock
	prev_camera=pose
	var n=Vector3(1,-1,1)
	var b=pose.basis
	reflect_camera.global_transform=Transform3D(Basis(b.x*n,-b.y*n,b.z*n),pose.origin*n)
	reflect_camera.fov=g.eye.fov
	var dims=g.ui.size
	reflex.size=Vector2i(clampi(roundi(226*dims.x/dims.y),241,662),226)
	reflex.render_target_update_mode=SubViewport.UPDATE_ONCE

func enter(g,location):
	build(g)
	var w=g.room
	running=true
	clock=0.
	stepped.clear()
	rattle=0.
	g.late=true
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.dad.hide()
	g.girl.hide()
	g.mist.hide()
	root.show()
	on_bag.visible=location=="bags"
	nodes.MyBundle.visible=on_bag.visible
	badge.hide()
	g.focusing=false
	dark=location=="walkout"
	var done=g.read.has("returned_signal")
	semester.text="距 高 考 还 有   0 3 7   天" if not dark else ("高 三 三 班   共   0 4 8   人" if done else "实 到   0 4 8     离 校   0 4 9")
	machine.text="请 插 卡" if not dark else ("请 通 行" if done else "已 离 校")
	scanner.light_color=Color("ff7836" if dark and not done else "79fec4")
	machine.modulate=Color("ff9160" if dark and not done else "d2ffe5")
	call_lamp.light_color=Color("fb3f23" if dark else "ff9f55")
	# Only the senior building is active. The other sets retain their lighting.
	w.env.ambient_light_energy=.218 if dark and not done else .297
	w.env.ambient_light_color=Color("7784b5" if dark and not done else "8b9cbe")
	w.env.fog_density=.028 if dark and not done else .018
	w.env.fog_light_color=Color("4a586b" if dark else "716a7d")
	w.env.background_color=Color("19223e" if dark else "364465")
	g.ui.lens.set_shader_parameter("cold",.782 if dark else .389)
	g.ui.lens.set_shader_parameter("fright",.4 if dark and not done else .071)
	g.snd.air.volume_db=-23. if not dark else -35.
	g.snd.hum.volume_db=-29.
	g.ui.band=""
	g.ui.journal_tip=0.
	g.ui.date_card="七    晚自习    ·    2002 年 5 月 31 日" if not dark else "七    晚自习    ·    21:47"
	g.ui.date_time=4.412
	if location=="bags":g.place(HERE+Vector3(-.467,0.,9.214),HERE+Vector3(.364,1.356,-6.05))
	else:g.place(HERE+Vector3(.037,0.,-8.829),HERE+Vector3(-.22,1.342,8.364))
	g.eye.fov=66.
	silence=0.
	for n in people:n.hide()
	var enabled=not done and dark
	for m in sheets:m.visible=enabled
	register.visible=enabled
	register.text="还差一个人。"
	for j in 7:
		glow[j]=0. if enabled and j%2==1 else 1.
		lamps[j].visible=glow[j]>.5
		lit[j].light_energy=glow[j]*.968
	for j in 3:room_lights[j].light_energy=.144 if dark else .942
	if enabled:room_lights[1].light_energy=1.245
	reflect(g,true)
	g.snd.fx("key" if dark else "chime",-14,.526 if dark else .87)

func leave(g):
	if not running:return
	running=false
	root.hide()
	if reflex:reflex.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.room.env.fog_density=.012
	g.ui.bike_talk=0.
	g.ui.band=""
	g.ui.lens.set_shader_parameter("darken",1.)

func cue_voice(g,speaker,phrase,duration=3.882):
	g.ui.bike_talk=duration
	g.ui.bike_speaker=speaker
	g.ui.pedal_text=phrase
	g.ui.remember(speaker,phrase)

func walk(g,dt):
	if not running or g.west.active:return
	clock+=dt
	var z=g.player.position.z
	var movable=not g.focusing and g.ui.caption=="" and not g.locked and not g.ui.game
	var normal=not dark or g.read.has("returned_signal")
	var stopped=g.player.velocity.length()<.134
	var in_middle=absf(z-.5)<2.932 and movable
	if in_middle and stopped and not normal:silence=minf(silence+dt,4.)
	elif movable:silence=0.
	if dark and not normal and movable:
		if z> -4.931 and not stepped.has(0):
			stepped[0]=true
			g.snd.fx("chair",-9,.717,HERE+Vector3(3.11,.566,.082))
			cue_voice(g,"值班老师","谁还在三班？麻烦把灯关一下。")
		if z>-1.94 and not stepped.has(1):
			stepped[1]=true
			window_pair(g)
			cue_voice(g,"三班后窗","咚。咚。",2.368)
		if z>4.243 and not stepped.has(2):
			stepped[2]=true
			g.snd.fx("key",-11,.56,HERE+PANE)
			cue_voice(g,"周远","我一走，三班的灯又亮了。")
		if silence>.746 and not stepped.has(3):
			stepped[3]=true
			g.snd.fx("flick",-13,.684)
			cue_voice(g,"周远","窗上有一长一短两道印。",3.)
		if z>7.043 and not stepped.has(4):
			stepped[4]=true
			cue_voice(g,"校内广播","下一位，周远。下一位，周远。")
	if rattle>0.:
		rattle-=dt
		if rattle<=0.:g.snd.fx("knock",-9,1.384,HERE+PANE)
	var display=0
	for j in 7:
		var distance=z-3.129*(j-3)
		var on=normal or (distance<1.27 and (j%2==0 or distance> -1.371))
		if not normal and absf(z-.5)<3.26 and silence>.492 and absi(j-3)<=1:on=false
		if not normal and g.ui.game==self:on=false
		if not g.ui.game and not normal and j==5 and distance<0. and distance> -7.:
			on=sin(clock*4.317)>.151
		glow[j]=lerpf(glow[j],1. if on else .018,1.-exp(-dt*8.703))
		if lamps[j].visible!=on:
			lamps[j].visible=on
			if absf(distance)<3.946:g.snd.fx("flick",-17,.762+.054*j,HERE+Vector3(0,3.,(j-3)*3.129))
		lit[j].light_energy=glow[j]*(.866 if j%3==0 else 1.156)
		display+=int(on)<<j
	var arise=not normal and (absf(z-.5)<3.987 or g.ui.game==self)
	for i in people.size():
		people[i].visible=arise and i in [2,3] and (not g.ui.game or taps<1)
	if arise:display+=128
	if dark:
		var night=(.167+.054*sin(clock*2.818)) if not arise else 1.119
		room_lights[1].light_energy=lerpf(room_lights[1].light_energy,1.611 if normal else night,1.-exp(-dt*4.77))
		g.ui.lens.set_shader_parameter("fright",.088 if normal else (.619 if arise else .319))
		register.modulate=Color("f4c88f",clampf(.09+silence,0.,1.))
	reflect(g,prev_lights!=display)
	prev_lights=display

func window_pair(g):
	g.snd.fx("knock",-11,1.13,HERE+PANE)
	rattle=.422

func offer(g,ids):
	if not running:return
	for id in ["bib","kettle","latepaper","lastnight"]:
		if not g.read.has(id):ids.append(id)
	if g.phase=="walkout" and not g.read.has("returned_signal"):
		ids.push_front("tapglass")

func clue(g):
	if g.phase=="walkout":
		if g.read.has("returned_signal"):return "走到写着东楼梯的铁门，打卡回家。"
		return "你可以直接去东楼梯。也能在三班黄号码布旁边，朝窗上敲两下。"
	return g.spots[g.phase][2]


func swipe(g,accepted):
	machine.text="请 通 行" if accepted else "已 离 校"
	machine.modulate=Color("beffdb" if accepted else "ffab64")
	scanner.light_color=Color("86ffd5" if accepted else "fc4829")
	badge.position=READ+Vector3(.0,.421,.218)
	badge.rotation=Vector3(-PI*.5,0.,.0)
	var drop=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	drop.tween_property(badge,"position:y",READ.y+.132,.22).set_trans(Tween.TRANS_SINE)
	drop.tween_interval(.13)
	drop.tween_property(badge,"position:y",READ.y+.191,.14)
	badge.show()
	g.snd.fx("tick",-7,1.5)
	g.snd.fx("chime" if accepted else "key",-12,1.262 if accepted else .753)
	if not accepted:
		semester.text="在 校 人 数     － 0 0 1"
		g.ui.lens.set_shader_parameter("fright",.608)

func event(g,cmd):
	match cmd:
		"on_bag":
			g.hold_view(HERE+Vector3(-.038,-.147,-9.953),HERE+TABLE,42.)
			g.snd.fx("paper",-10,.86)
		"bag_taken":
			on_bag.hide()
			nodes.MyBundle.hide()
			g.snd.fx("slide",-13,.847)
			g.place(HERE+Vector3(-.021,0,-8.839),HERE+READ)
			g.eye.fov=66.
			g.focusing=false
		"at_machine":
			g.hold_view(HERE+Vector3(-.85,.053,9.364),HERE+Vector3(-.964,1.249,10.115),41.)
		"reject":swipe(g,false)
		"window_sound":window_pair(g)
		"at_glass":
			saved_at=[g.player.transform,g.eye.transform,g.eye.fov]
			g.hold_view(HERE+Vector3(.731,-.057,.419),HERE+PANE,57.)
			g.ui.bike_talk=0.
			g.ui.hint_time=0.
			g.ui.guide=Vector2.ZERO
			silence=2.
			register.text="敲 两 下"
		"signal":
			g.ui.game=self
			g.ui.dot=false
			beat=0.
			taps=0
			times=0
			last=-1.
			right=false
			striking=0.
			memo=-1.
			echo_time=0.
			message=""
			return true
		"glass_answer":
			if right:
				g.read.returned_signal=true
				g.snd.fx("flick",-14,1.231)
				semester.text="在 校    0 0 2"
				register.text="我 在"
				machine.text="请 通 行"
				machine.modulate=Color("c9fff7")
				scanner.light_color=Color("86eead")
				g.room.env.ambient_light_energy=.297
				g.snd.air.volume_db=-22.
				g.ui.lens.set_shader_parameter("cold",.226)
				var response=["赵小满|等会儿，别走。","周远|一扇玻璃隔在中间，她说话声音很小。",
					"赵小满|你是不是一直以为，我换了座就不等你了？",
					"周远|……你一次都没敲过。","赵小满|有一回我故意没敲。想看你会不会自己等。",
					"周远|哪回？","赵小满|我在一楼转了四圈。最后怕你看出来，就跑了。"]
				if g.read.has("west_umbrella"):response.append("周远|你那天打着黄伞。我在修车铺里，一转头就能看见。")
				else:response.append("周远|我在楼下修自行车。师傅问我，同一个胎怎么打了四次气。")
				response+=["赵小满|……那今天你还打气吗？","周远|不打。","赵小满|那等我把灯关了。"]
				g.timeline=response+g.timeline
			else:
				register.text="还差一个人。"
				g.read.erase("tapglass")
		"back_window":
			g.player.transform=saved_at[0]
			g.eye.transform=saved_at[1]
			g.eye.fov=saved_at[2]
			g.focusing=false
			if right:
				g.ui.tip("有人跟你一起走了。",2.6)
			saved_at=[]
		"return_card":
			swipe(g,true)
			if g.read.has("returned_signal"):
				g.timeline=["打卡钟|两人。请依次通行。","周远|小满走在我前头。楼梯灯坏了，她每下一级，就往旁边让半步。",
				"赵小满|周远，考试袋你可别扔。","周远|怎么？","赵小满|上头那个名字，我拿你那支笔练了一晚上。"]+g.timeline
			else:
				g.read["unanswered"]=true
				g.timeline=["打卡钟|实到四十八人。离校四十八人。","周远|走出东门，保安师傅问我怎么不等等另一个。",
					"周远|我把袋子翻过来。多出来的是一张通校证。",
					"周远|上面的我穿着高一新领的校服，袖口一直盖着手背。"]+g.timeline
		"night_exit":g.read["walkout"]=true
	return false

func cancel_press():
	memo=-1.

func knock(g):
	if right or beat<.44:return
	if taps==1 and beat-last<.147:return
	g.snd.fx("knock",-6,1.236 if taps%2==0 else 1.425)
	striking=.367
	if taps==0:
		last=beat
		taps=1
		register.text="丨"
		return
	var interval=beat-last
	if interval>=.209 and interval<=.784:
		taps=2
		last=beat
		right=true
		register.text="丨 丨"
		# A pair knocked back from the other side of the glass.
		echo_time=.352
		message=""
	else:
		fail_beat(g)

func fail_beat(g):
	last=-1.
	taps=0
	times+=1
	memo=-1.
	register.text="等 一 下"
	message="中间停半拍，像她以前等你的时候。"
	g.snd.fx("chair",-16,.686)
	beat=0.

func input(g,_ev,k,click):
	if right:return
	if k==KEY_C:
		finish(g)
		return
	if k==KEY_E:
		beat=.497
		last=-1.
		taps=0
		memo=.03
		return
	if click or k==KEY_SPACE:
		memo=-1.
		knock(g)

func step(g,dt):
	beat+=dt
	walk(g,dt)
	striking=maxf(0.,striking-dt)
	if not right:
		if memo>=0.:
			memo-=dt
			if memo<0.:
				knock(g)
				if taps==1:memo=.385
		if taps==1 and beat-last>.797:fail_beat(g)
	else:
		if echo_time>0.:
			echo_time-=dt
			if echo_time<=0.:window_pair(g)
		if beat-last>1.468:finish(g)
	if not saved_at.is_empty():
		var t=sin(striking*45.)*striking
		g.eye.position.x=saved_at[1].origin.x+t*.008
		g.eye.fov=57.-.325*t

func finish(g):
	g.ui.game=null
	g.ui.dot=true
	memo=-1.
	g.advance()

func draw(u):
	var d=u.press
	var m=u.size*.5
	var c=Color("ffe9b8")
	if striking>0.:
		for j in range(2):
			var x=Vector2(152 if taps==1 else -167,-16)
			u.draw_arc(m+x,31.+(1.-striking/.367)*67.+j*15.,.0,TAU,72,Color(c,striking*1.36),2.,true)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y-263,u.size.x,265),false)
	var p=Vector2(m.x,u.size.y-123)
	for i in 2:
		var t=p+Vector2((i-.5)*64.,-63)
		var r=15.
		if right or i<taps:u.draw_circle(t,8.,c)
		if taps==1 and not right and i==1:
			r=17.+15.*sin(PI*clampf((beat-last)/.788,0.,1.))
			if beat-last<.209:r=13.
		u.draw_arc(t,r,0.,TAU,44,c,2.1,true)
	d.print_ink(u,"有人在另一边回敲。" if right else (message if message!="" and not taps else "咚，咚。还记得吗？"),p+Vector2(0,17),29,d.CHALK,d.hand,1,1)
	d.print_ink(u,"空格或左键  敲两下       E  跟她的节奏       C  松手",p+Vector2(0,75),22,d.MINT,d.narrow,1)
