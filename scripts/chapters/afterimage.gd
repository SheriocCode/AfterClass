extends RefCounted
# A photograph for class 3. The furnished and vacated rooms already coexist
# 150 metres apart. Match the screen's angular extent to the handheld glass
# and copy the player's transform. Both views use real geometry and parallax.
const OLD=Vector3(150,0,0)
const SIZE=Vector2i(768,432)
const FILE_SIZE=Vector2i(560,315)
const GLASS=Rect2(-426.,-239.625,852.,479.25)
const FIRST=Rect2(-548,276,373,70)
const SECOND=Rect2(-156,276,341,70)
const AGAIN=Rect2(208,276,322,70)
const INK=Color("f8edcf")
const GOLD=Color("ffd07b")
const GREEN=Color("c5e7ce")
const MARKS={
	"desk":Vector3(-2.451,.875,.138),"fog":Vector3(-3.9,1.706,1.808),
	"board":Vector3(-.182,1.947,-4.703),"paper":Vector3(.16,1.815,4.706),
	"door":Vector3(3.924,1.633,-3.92),"rail":Vector3(3.941,1.86,.427),
	"fan":preload("res://scripts/world/last_room.gd").MOTORS[0]}
const TITLE={"desk":"第三排","fog":"靠窗","board":"讲台","paper":"后墙","door":"前门","rail":"楼道","fan":"电扇","free":"三班"}
var feed
var camera
var original
var texture
var old=true
var frozen=false
var saved
var fade=0.
var confirm=0
var place=""
var age=0.
var pulse=0.
var pushing=false
var tick=0.

static func photo(r):
	var raw=r.get("recent_pixels")
	if not raw is PackedByteArray or raw.size()!=FILE_SIZE.x*FILE_SIZE.y*3:return null
	return ImageTexture.create_from_image(Image.create_from_data(FILE_SIZE.x,FILE_SIZE.y,false,Image.FORMAT_RGB8,raw))

func setup(g):
	if feed or DisplayServer.get_name()=="headless":return
	feed=SubViewport.new()
	feed.size=SIZE
	feed.gui_disable_input=true
	feed.world_3d=g.get_viewport().world_3d
	feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
	feed.msaa_3d=Viewport.MSAA_DISABLED
	g.add_child(feed)
	camera=Camera3D.new()
	camera.near=.032
	camera.far=36.
	camera.current=true
	feed.add_child(camera)
	original=g.room.env.duplicate()
	original.ambient_light_color=Color("e4dfc9")
	original.ambient_light_energy=.61
	original.fog_density=.017
	original.fog_light_color=Color("dbb891")
	original.background_color=Color("fce9c5")

func allowed(g):
	return g.phase in ["lastdesk","lastglass"] and g.can_browse() and not g.focusing and not g.ui.final and not g.west.active and not g.read.has("recent_to")

func begin(g):
	setup(g)
	g.ui.game=self
	g.ui.hint_time=0.
	g.ui.action=""
	g.ui.date_time=0.
	g.ui.guide=Vector2.ZERO
	g.player.velocity=Vector3.ZERO
	g.focusing=true
	age=0.
	fade=1.
	tick=.29
	confirm=0
	old=true
	frozen=false
	texture=null
	pushing=false
	g.eye.fov=68.
	saved=[g.room.visible,g.room.sun.visible,g.room.fan_setting,g.room.month]
	g.room.set_month(10)
	g.room.sun.hide()
	g.room.show()
	g.room.fan_setting=.467
	g.term.page_date("十月","13","星期五","我 的 理 想")
	g.term.set_board("明 天 交 作 文","《 我 的 理 想 》    不 少 于 八 百 字","值日生\n────\n陈小满\n远 然")
	if feed:feed.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	g.snd.fx("tin",-20,1.28)
	align(g)

func align(g):
	# Use the game-mode camera at x=150 (June) or x=0 (October).
	if not camera:return
	camera.global_transform=g.eye.global_transform
	if old:camera.global_position-=OLD
	camera.environment=original if old else null
	camera.fov=rad_to_deg(2.*atan(tan(deg_to_rad(g.eye.fov*.5))*GLASS.size.y/g.ui.size.y))

func cancel_press():pass

func step(g,dt):
	age+=dt
	if pushing:return
	tick-=dt
	fade=move_toward(fade,0.,dt*3.35)
	if frozen:return
	var dir=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0.,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	g.player.velocity=g.player.velocity.move_toward(g.player.basis*dir.normalized()*1.432,dt*12.)
	g.player.move_and_slide()
	var motion=g.player.get_position_delta().length()
	pulse+=motion
	if pulse>.726:
		g.snd.fx("step",-15,1.148)
		pulse=0.
	g.eye.position.y=lerpf(g.eye.position.y,1.58,.22)
	align(g)

func subject(g):
	var near=1.
	var best="free"
	var spread=tan(deg_to_rad(g.eye.fov*.5))*GLASS.size.y/g.ui.size.y
	for n in MARKS:
		var look=g.eye.to_local(OLD+MARKS[n])
		if look.z>=-.087:continue
		var score=Vector2(look.x*GLASS.size.y/GLASS.size.x,look.y).length()/(-look.z*spread)
		if score<near:
			best=n
			near=score
	return best

func expose(g):
	if pushing:return
	pushing=true
	g.player.velocity=Vector3.ZERO
	place=subject(g)
	align(g)
	if feed:
		await RenderingServer.frame_post_draw
		if not is_instance_valid(g) or not g.is_inside_tree():return
		var shot=feed.get_texture().get_image()
		if not shot or shot.is_empty():
			pushing=false
			return
		shot.resize(FILE_SIZE.x,FILE_SIZE.y,Image.INTERPOLATE_LANCZOS)
		shot.convert(Image.FORMAT_RGB8)
		texture=ImageTexture.create_from_image(shot)
		feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.snd.fx("key",-16,1.43)
	tick=.39
	pushing=false
	frozen=true
	confirm=0
	# The exposure can finish one frame after Esc.
	if g.ui.paused:g.activity_cursor=Input.MOUSE_MODE_VISIBLE
	elif not g.testing:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func again(g):
	frozen=false
	texture=null
	tick=.184
	fade=.641
	if feed:feed.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func finish(g,index):
	if feed:feed.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.room.visible=saved[0]
	g.room.sun.visible=saved[1]
	g.room.fan_setting=saved[2]
	g.room.set_month(saved[3])
	g.ui.game=null
	g.focusing=false
	g.eye.fov=66.
	g.player.velocity=Vector3.ZERO
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if index>=0:
		# There is no network action. These are choices in the fiction.
		g.read.recent_to="class" if index==0 else "me"
		g.read.recent_era=2000 if old else 2006
		g.read.recent_frame=place
		if texture:g.read.recent_pixels=texture.get_image().get_data()
		g.saves.remember_walk(g)
		g.ui.tip("洗出来，给三班留一张。" if index==0 else "我把这张照片留给了自己。",4.3)
		g.snd.fx("charge" if g.snd.bank.has("charge") else "tick",-17,.819)
	texture=null
	g.update_target()

func input(g,ev,k,click):
	if pushing:return
	if k in [KEY_F,KEY_C]:
		finish(g,-1)
		return
	var right=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT
	if frozen:
		if right or k==KEY_R:
			again(g)
			return
		if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			confirm=posmod(confirm+(1 if k in [KEY_D,KEY_RIGHT] else -1),3)
		if k in [KEY_1,KEY_2]:finish(g,k-KEY_1)
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:
			if confirm==2:again(g)
			else:finish(g,confirm)
		elif ev is InputEventMouse:
			var q=ev.position-g.ui.size*.5
			for i in 3:
				if [FIRST,SECOND,AGAIN][i].has_point(q):
					confirm=i
					if click:
						if i==2:again(g)
						else:finish(g,i)
					break
		return
	if ev is InputEventMouseMotion:
		g.player.rotate_y(-ev.relative.x*.001327*g.sens)
		g.eye.rotation.x=clampf(g.eye.rotation.x-ev.relative.y*.001327*g.sens,-1.288,1.26)
		align(g)
	if right or k==KEY_R:
		old=not old
		fade=1.
		tick=.234
		align(g)
		g.snd.fx("tick",-14,.766 if old else 1.116)
	elif click or k in [KEY_E,KEY_SPACE,KEY_ENTER]:expose(g)

func echo(g):
	var destination=g.read.get("recent_to","")
	var era=g.read.get("recent_era",2006)
	var subject_id=g.read.get("recent_frame","free")
	var same=g.read.has("fan_tip") and g.read.has("fan_quiet")
	var old_switch=["王杰|电扇还磕不磕？","远然|听了三圈。二挡不磕。"] if same else []
	if destination=="":
		return g.handset.thread(["王杰|你进去了没？","远然|进了。没拍。","王杰|也好。拍一张够他们开一遍同学会。"]+
			(old_switch if same else ["王杰|哎，我那会儿到底坐第几排？"]))+([] if same else ["远然|他那学期一共坐了六个地方。我也记不清了。"])
	if destination=="me":
		return g.handset.thread(["王杰|你进去了没？","远然|嗯。","王杰|那就行。他们打赌你找不着门。","远然|你押的哪边？","王杰|我输了。"]+old_switch)+["远然|我把照片塞进邮册。硬币、烟标、邮票。又多了样收藏。"]
	var lines=["远然|那晚回到家，拨号拨了三次。总算把照片贴到了班级同学录上。"]
	if era==2000:
		lines+=["王杰|你等会儿。你从哪儿翻出来的老照片？",
			"远然|刚拍的啊。","王杰|……那把风扇还转着呢？"]
	match subject_id:
		"desk":
			lines+=["李佳|靠窗那张，抽屉底下是不是还有我粘的计算器说明书？",
				"远然|用记号笔写了六个字。","李佳|「关声音，按两次」。"]
		"board":
			lines+=["王杰|谁记得那块黑板擦往哪儿一拍就能掉一堆灰？",
				"陈小满|左下。","远然|名字边上还是那只黄猫。隔了四年，左耳朵上又添了一颗星。"]
		"fog":
			lines+=["李佳|咱们班玻璃上，冬天老有一辆车。","王杰|我天天擦，第二天又有。","远然|我俩轮着画的。"]
		"paper":
			lines+=["王杰|猫呢？","李佳|贴征文那次，把猫耳朵盖住了。","远然|我找到猫了。门背后，伸着爪子呢。"]
		"door","rail":
			lines+=["李佳|那天换座，我压着门，你来来回回走了三趟。","远然|桌子抬不动。","李佳|空手。"]
		"fan":
			lines+=["王杰|夏天那扇叶一转，隔壁班都能听见。","李佳|它不响我还睡不着。"]
		_:
			lines+=["王杰|有谁一进门就知道自己坐哪儿的？","远然|屏幕上冒出来一串位置。好几个人坐的都是同一张椅子。"]
	if same and subject_id!="fan":lines+=old_switch
	return lines

func readout(u,text,p,size,ink,font=null,crop=0):
	u.press.print_ink(u,text,p,size,ink,font if font else u.press.hand,1,1,crop)

func draw(u):
	var d=u.press
	var base=u.size*.5
	var lift=59.*exp(-age*15.)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.64,u.size.x,u.size.y*.36),false)
	u.draw_set_transform(base+Vector2(0,lift))
	# A 2006 compact camera. The room itself fills the finder. No phone bezel.
	u.draw_rect(Rect2(-base-Vector2(0,lift),u.size),Color("101819cc"))
	for i in 3:u.draw_rect(GLASS.grow(4.+3.*i),Color("020b12a7"),false,3.)
	var t=texture if frozen else (feed.get_texture() if feed else null)
	if t:
		u.draw_texture_rect(t,GLASS,false,Color("eee7d9") if old else Color("dae1df"))
		if not frozen:
			for v in [-1,1]:
				var x=GLASS.size.x*v/6.
				var y=GLASS.size.y*v/6.
				d.rule(u,Vector2(x,GLASS.position.y),Vector2(x,GLASS.end.y),Color("edeede30"),1.1)
				d.rule(u,Vector2(GLASS.position.x,y),Vector2(GLASS.end.x,y),Color("edeede30"),1.1)
			var dist=41.+exp(-maxf(.0,.28-tick)*14.)*27.
			for sign_x in [-1,1]:
				for sign_y in [-1,1]:
					var b=Vector2(sign_x,sign_y)*dist
					u.draw_polyline(PackedVector2Array([b-Vector2(sign_x*16.,0),b,b-Vector2(0,sign_y*16.)]),GOLD,1.96,true)
		if fade>.001:
			u.draw_rect(GLASS,Color(.01,.018,.015,fade*.69))
		if frozen and tick>0.:u.draw_rect(GLASS,Color(.943,.963,.89,tick*(.088 if u.dim_flash else .973)))
	var y="2000.10.13" if old else "2006.06"
	d.print_ink(u,y,Vector2(-395,-194),22,INK,d.mono,0,2)
	var stamp="高 二 三 班" if old else "旧 教 学 楼"
	d.print_ink(u,stamp,Vector2(-396,-158),21,INK,d.hand,0,2)
	var w=Color("d4d2b9")
	readout(u,"PLAY" if frozen else "AUTO",Vector2(353,-193),20,w,d.mono)
	readout(u,"1 / 60      F 2.8",Vector2(-282,211),18,w,d.mono)
	readout(u,"037",Vector2(363,211),19,w,d.mono)
	for a in [-1,1]:
		for b in [-1,1]:
			var pin=GLASS.size*.5*Vector2(a,b)
			u.draw_polyline(PackedVector2Array([pin-Vector2(a*23,0),pin,pin-Vector2(0,b*23)]),w,1.5,true)
	u.draw_set_transform(base)
	if frozen:
		for i in 3:
			var area=[FIRST,SECOND,AGAIN][i]
			var p=area.get_center()
			var col=GOLD if i==confirm else INK
			readout(u,["1    贴在班级同学录上","2    留给自己","R    重拍"][i],p+Vector2(0,9),26,col)
			if i==confirm:d.rule(u,p+Vector2(-68,23),p+Vector2(71,21),GOLD,1.54)
		readout(u,"F    放下相机        这张照片拍的是   ·   "+TITLE.get(place,"三班"),Vector2(0,396),22,GREEN,d.narrow)
	else:
		readout(u,"E    拍一张             右键 / R    换个年份             F    收起来",Vector2(0,343),25,INK)
		readout(u,"王杰    「没人在也行。」",Vector2(0,398),23,GREEN)
	u.draw_set_transform(Vector2.ZERO)
