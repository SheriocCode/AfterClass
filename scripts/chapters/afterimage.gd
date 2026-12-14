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
	"fan":Vector3(-1.81,3.109,.471)}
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
	g.ui.journal_tip=0.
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
	g.term.page_date("十月","16","星期五","我 的 理 想")
	g.term.set_board("明 天 交 作 文","《 我 的 理 想 》    不 少 于 八 百 字","值日生\n────\n赵小满\n周 远")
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
	if not g.testing and not g.ui.paused:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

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
		g.read.recent_era=2020 if old else 2026
		g.read.recent_frame=place
		if texture:g.read.recent_pixels=texture.get_image().get_data()
		g.saves.remember_walk(g)
		g.ui.tip("三班同学群  ·  王杰正在输入……" if index==0 else "我把这张照片留给了自己。",4.3)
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
				if [FIRST,SECOND,AGAIN][i].has_point(q) or (click and i==confirm and q.distance_to(Vector2(473,0))<=37.):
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
	var era=g.read.get("recent_era",2026)
	var subject_id=g.read.get("recent_frame","free")
	if destination=="":
		return ["王杰|算了啊，别拍了。你一发过来，他们又得开一遍同学会。",
			"周远|我就在输入框里打了两个字。到了。"]
	if destination=="me":
		return ["王杰|你进去了没？","周远|嗯。","王杰|够了，不用拍了，大家在猜你还认不认得路。","周远|我把那张照片加进了收藏。"]
	var lines=["三班同学群|你发了一张照片。"]
	if era==2020:
		lines+=["王杰|你等会儿。你从哪儿翻出来的老照片？",
			"周远|刚拍的啊。","王杰|……那把风扇还转着呢？"]
	match subject_id:
		"desk":
			lines+=["李佳|靠窗那张，抽屉底下是不是还有我粘的计算器说明书？",
				"周远|用记号笔写了六个字。","李佳|「关声音，按两次」。"]
		"board":
			lines+=["王杰|谁记得那块黑板擦往哪儿一拍就能掉一堆灰？",
				"赵小满|左下。","周远|班群里弹出一只黄猫的头像。隔了四年，还是那张。"]
		"fog":
			lines+=["李佳|咱们班玻璃上，冬天老有一辆车。","王杰|我天天擦，第二天又有。","周远|我俩轮着画的。"]
		"paper":
			lines+=["王杰|猫呢？","李佳|贴征文那次，把猫耳朵盖住了。","周远|我找到猫了。门背后，伸着爪子呢。"]
		"door","rail":
			lines+=["李佳|那天换座，我压着门，你来来回回走了三趟。","周远|桌子抬不动。","李佳|空手。"]
		"fan":
			lines+=["王杰|夏天那扇叶一转，隔壁班都能听见。","李佳|它不响我还睡不着。"]
		_:
			lines+=["王杰|有谁一进门就知道自己坐哪儿的？","周远|屏幕上冒出来一串位置。好几个人坐的都是同一张椅子。"]
	return lines

func box(u,rect,c,r=9):
	u.pass_card.cardrect(u,rect,c,r)

func readout(u,text,p,size,ink,font=null,crop=0):
	u.press.print_ink(u,text,p,size,ink,font if font else u.press.hand,1,1,crop)

func draw(u):
	var d=u.press
	var base=u.size*.5
	var lift=59.*exp(-age*15.)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.64,u.size.x,u.size.y*.36),false)
	u.draw_set_transform(base+Vector2(0,lift))
	var ink=Color("151d20")
	var glass=Color("151f25")
	# A cheap bumper case. Gold paint left around the buttons.
	box(u,Rect2(-521,-245,1052,528),Color("000e1696"),64)
	for x in [-362,-253,228]:
		box(u,Rect2(x,-269,92,16),Color("8f8c76"),8)
	box(u,Rect2(-534,-263,1068,538),Color("102127"),64)
	box(u,Rect2(-534,-266,1068,530),Color("878770"),63)
	box(u,Rect2(-531,-265,1062,526),Color("b2a88e"),62)
	box(u,Rect2(-527,-261,1054,518),Color("283034"),59)
	box(u,Rect2(-521,-257,1042,510),Color("0b1014"),57)
	box(u,Rect2(-512,-251,1024,497),glass,52)
	var c=Vector2(473,0)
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
	var y="2020.10.16" if old else "2026.06"
	d.print_ink(u,y,Vector2(-395,-194),22,INK,d.mono,0,2)
	var stamp="高 二 三 班" if old else "旧 教 学 楼"
	d.print_ink(u,stamp,Vector2(-396,-158),21,INK,d.hand,0,2)
	var w=Color("f8ffdf")
	d.box(u,Vector2(353,-213),Vector2(43,17),w,1.6)
	d.box(u,Vector2(397,-208),Vector2(3,7),w)
	d.box(u,Vector2(356,-210),Vector2(11,11),Color("f2a572"))
	# The fitted glass has a crack on the bezel, away from the subject.
	for side in [-1,1]:
		var crack=Vector2(453*side,218)
		for j in 3:
			var n=crack+Vector2((23.-j*14.)*side,-15*j)
			d.rule(u,crack,n,Color("d6d2b85b"),1.2)
			d.rule(u,n,n+Vector2(33*side,-7.*j),Color("dee2d137"),1.)
	u.draw_circle(Vector2(-481,-104),14.,Color("070d12"),true,-1.,true)
	u.draw_circle(Vector2(-482,-106),7.,Color("213542"),true,-1.,true)
	u.draw_circle(Vector2(-484,-108),2.,Color("769090"))
	box(u,Rect2(-485,-71,7,142),ink)
	for j in 16:d.rule(u,Vector2(-485,j*9-70),Vector2(-479,j*9-67),Color("061419"),1.8)
	var circle=Color("fbf3e1")
	u.draw_arc(c,35.,0.,TAU,64,circle,3.6,true)
	u.draw_circle(c,28.,circle if not frozen else GREEN,true,-1.,true)
	if frozen:u.draw_polyline(PackedVector2Array([c+Vector2(-14,-2),c+Vector2(-4,9),c+Vector2(15,-10)]),ink,4.,true)
	else:u.draw_circle(c,20.,Color("e6e5d4"),true,-1.,true)
	u.draw_set_transform(base+Vector2(473,-114+lift),PI*.5)
	readout(u,"实况" if not frozen else "预览",Vector2(0,9),21,GOLD,d.narrow)
	u.draw_set_transform(base+Vector2(473,117+lift),PI*.5)
	readout(u,"1 ×",Vector2(0,9),21,INK,d.mono)
	u.draw_set_transform(base)
	if frozen:
		for i in 3:
			var area=[FIRST,SECOND,AGAIN][i]
			var p=area.get_center()
			var col=GOLD if i==confirm else INK
			readout(u,["1    发到三班同学群","2    留给自己","R    重拍"][i],p+Vector2(0,9),26,col)
			if i==confirm:d.rule(u,p+Vector2(-68,23),p+Vector2(71,21),GOLD,1.54)
		readout(u,"F    放下手机        这张照片拍的是   ·   "+TITLE.get(place,"三班"),Vector2(0,396),22,GREEN,d.narrow)
	else:
		readout(u,"E    拍一张             右键 / R    换个年份             F    收起来",Vector2(0,343),25,INK)
		readout(u,"王杰    「老楼还在吗？给群里拍一张呗。」",Vector2(0,398),23,GREEN)
	u.draw_set_transform(Vector2.ZERO)
