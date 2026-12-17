extends RefCounted
# Only pixels from the gameplay viewport ever enter this photograph.
const PRINT_W=540
const PRINT_H=360
const LENS=Vector3(104.,0.,2.164)
var aiming=false
var offset=Vector2.ZERO
var saved_position=Vector3.ZERO
var on_desk:Node3D
var picture:ImageTexture

# The camera is still on the tripod when the player comes round from behind
# it. Stay on the same side of the rail. Don't cross the benches or Xiaoman.
const Seat=preload("res://scripts/world/seat_ticket.gd")
const SIDE=Vector3(101.429,0,-.451)
const RED=Vector3(103.931,1.586,2.309)
const TARGETS={
	"gate_boat":[Vector3(103.284,.601,-1.503),"碰碰那只纸船","",2.194],
	"gate_jar":[Vector3(104.59,.611,-1.526),"看一眼罐头瓶","",2.194],
	"gate_passes":[Vector3(105.826,.556,-1.536),"把通校证收起来","",2.194]}
const THINGS={
	"gate_boat":["PaperFerry","ferry_port"],
	"gate_jar":["OldGlass","jar_seen"],
	"gate_passes":["ExamBag","walkout"]}
const LINES={
	"photo_timer":["!shutter",{"real_shutter":"陈小满|……刚才是不是又拍了一张？"},"!from_lens","远然|嗯。",{"second_copy":"陈小满|那张也给我留着。"}],
	"gate_boat":["远然|田昊偏要给它拍一张毕业照。"],
	"gate_jar":["陈小满|听说这瓶子也上过电影了？"],
	"gate_passes":["远然|塑料皮让太阳晒软了。"]}
var planks
var parts={}
var stub
var indicator
var kept_view=[]

func dress(g):
	if not planks:
		Seat.load_pieces(g.room)
		planks=g.room.pivot(Vector3.ZERO,g.term.labels.PhotoDay)
		for k in THINGS:
			var item=g.room.module(THINGS[k][0],Vector3.ZERO,planks)
			parts[k]=item
			item.global_position=TARGETS[k][0]
			item.position.y=.505
		stub=Seat.fold(g,parts.gate_boat)
		indicator=g.room.module("Delayed",Vector3.ZERO,planks)
		indicator.global_position=RED
		var filament=StandardMaterial3D.new()
		filament.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		filament.albedo_color=Color("ff814b")
		indicator.material_override=filament
		indicator.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	indicator.hide()
	stub.visible=g.read.has("dorm_ticket")
	for k in THINGS:
		parts[k].visible=g.read.has(THINGS[k][1]) and not (k=="gate_passes" and g.read.has(k))
	refresh(g)

func refresh(g):
	if not planks:return
	g.spots.goodbye=g.term.TARGETS.goodbye.duplicate()
	if g.read.has("photo_timer"):
		g.spots.goodbye[1]="问问小满，考完去哪儿"
		g.spots.goodbye[2]="等在合影台边的小满还抱着画夹。"
		g.girl.rotation.y=-.41
	if g.read.has("gate_passes"):parts.gate_passes.hide()

func offer(g,points):
	if g.phase!="goodbye" or not g.read.has("photo_timer"):return
	for key in THINGS:
		if parts[key].visible and not g.read.has(key):points.append(key)

func answer(g,id):
	if id=="goodbye" and not g.read.has("photo_timer"):
		g.pending="goodbye"
		g.read.photo_timer=true
		g.play_lines("photo_timer")
		return true
	if id not in THINGS:return false
	kept_view=[g.eye.transform,g.eye.fov]
	var obj=parts[id].global_position
	var lift=.113 if id=="gate_jar" else (.082 if id=="gate_boat" else .056)
	g.focusing=true
	g.eye.look_at_from_position(obj+Vector3(-.062,.326,.453),obj+Vector3(0,lift,0),Vector3.UP)
	g.eye.fov=31.5 if id=="gate_jar" else 37.
	g.snd.fx("paper" if id!="gate_jar" else "tin",-19.,1.07,obj)
	g.pending=g.phase
	g.read[id]=true
	g.play_lines(id)
	return true

func finish(g):
	if kept_view:
		g.eye.transform=kept_view[0]
		g.eye.fov=kept_view[1]
		kept_view=[]
		g.focusing=false
	refresh(g)

func start(g):
	g.locked=true
	g.ui.dot=false
	g.girl.following=false
	g.girl.rotation.y=.595
	g.snd.fx("step",-17,.91)
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.tween_property(g.ui,"fade",1.,.14)
	t.tween_callback(func():
		g.hold_view(SIDE,SIDE+Vector3(.68,1.451,.242),68.)
		g.snd.fx("step",-18,1.01)
		indicator.show())
	t.tween_property(g.ui,"fade",.0,.225)
	t.tween_callback(func():g.snd.fx("tick",-14,1.19,RED))
	t.tween_interval(.51)
	t.tween_callback(func():g.snd.fx("tick",-12,1.24,RED))
	t.tween_interval(.23)
	await t.finished
	indicator.hide()
	g.snd.fx("tin",-5,1.74,RED)
	if not g.ui.dim_flash:g.ui.flash=.31
	g.locked=false
	g.ui.dot=true
	g.advance()

func return_glance(g):
	g.locked=true
	var start_angle=g.player.rotation.y
	var target=g.eye.global_position.direction_to(g.spots.goodbye[0])
	var direction=atan2(-target.x,-target.z)
	var turn=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	turn.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn.tween_property(g.girl,"rotation:y",-.41,.58)
	if g.bob:
		turn.parallel().tween_method(func(t):g.player.rotation.y=lerp_angle(start_angle,direction,t),.0,1.,.55)
		turn.parallel().tween_property(g.eye,"rotation:x",asin(target.y),.55)
	else:
		g.place(SIDE,g.spots.goodbye[0])
	await turn.finished
	g.girl.following=true
	g.focusing=false
	g.locked=false
	g.advance()

func across(g):
	g.locked=true
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.tween_property(g.ui,"fade",1.,.235)
	t.tween_callback(func():
		g.girl.rotation.y=.29
		g.hold_view(Vector3(102.766,0,4.36),Vector3(102.24,1.378,-.48),39.)
		g.snd.fx("step",-16,.91))
	t.tween_property(g.ui,"fade",0.,.38)
	await t.finished
	g.locked=false
	g.advance()

func begin(g):
	saved_position=g.player.position
	g.hold_view(LENS,Vector3(102.02,1.24,-.48),33.)
	g.ui.finder=true
	g.ui.dot=false
	g.ui.date_time=0.
	g.snd.fx("tick",-11,.81)
	aiming=true
	# Leave a little space where the second person should have been.
	offset=Vector2(-.137,-.115)
	compose(g)

func compose(g):
	# Keep her within the actual print, even in a narrow window.
	var coverage=g.ui.film_rect().size.y/maxf(1.,g.ui.size.y)
	var span=tan(deg_to_rad(g.eye.fov*.5))*coverage
	offset.x=clampf(offset.x,-span*1.17,span*1.17)
	offset.y=clampf(offset.y,-.035-span*.66,-.035+span*.34)
	g.player.rotation.y=atan2(1.98,2.644)+offset.x
	g.eye.rotation.x=offset.y
	g.ui.focal=roundi(24./(span*2.))

func step(g,dt):
	var move=Vector2(float(Input.is_physical_key_pressed(KEY_A))-float(Input.is_physical_key_pressed(KEY_D)),
		float(Input.is_physical_key_pressed(KEY_W))-float(Input.is_physical_key_pressed(KEY_S)))
	offset+=move*dt*.318
	compose(g)

func input(g,ev,key,click):
	if click or key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		develop(g)
		return
	if ev is InputEventMouseMotion:
		offset-=ev.relative*.00073*g.sens
	var button=ev.button_index if ev is InputEventMouseButton and ev.pressed else 0
	if key in [KEY_C,KEY_UP] or button==MOUSE_BUTTON_WHEEL_UP: g.eye.fov=maxf(20.,g.eye.fov-3.)
	if key in [KEY_V,KEY_DOWN] or button==MOUSE_BUTTON_WHEEL_DOWN: g.eye.fov=minf(48.,g.eye.fov+3.)
	compose(g)

func develop(g):
	g.locked=true
	aiming=false
	g.ui.finder=false
	g.ui.visible=false
	g.snd.fx("tin",-13,1.17)
	# Wait for a clean frame without the finder, captions or controls.
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var frame=g.get_viewport().get_texture().get_image()
		if frame and not frame.is_empty():
			var crop=g.ui.film_rect()
			var scale=Vector2(frame.get_size())/g.ui.size
			var print_img=frame.get_region(Rect2i(Vector2i(crop.position*scale),Vector2i(crop.size*scale)))
			print_img.resize(PRINT_W,PRINT_H,Image.INTERPOLATE_LANCZOS)
			print_img.convert(Image.FORMAT_RGB8)
			g.read["class_print"]=print_img.get_data()
			g.read["focal"]=g.ui.focal
	g.ui.visible=true
	g.ui.flash=.57
	g.ui.dot=true
	g.place(saved_position,Vector3(102.02,1.37,-.48))
	g.eye.fov=57.
	g.locked=false
	g.focusing=false
	g.advance()

func set_print(g):
	var data=g.read.get("class_print")
	if not data is PackedByteArray or data.size()!=PRINT_W*PRINT_H*3: return
	var im=Image.create_from_data(PRINT_W,PRINT_H,false,Image.FORMAT_RGB8,data)
	picture=ImageTexture.create_from_image(im)
	var w=g.room
	on_desk=w.pivot(Vector3(47.391,.803,.092),g.term.labels.Ticket)
	on_desk.rotation.y=PI-.106
	w.box(0,0,0,.19,.002,.143,"f8eacc",on_desk)
	var card=MeshInstance3D.new()
	card.mesh=QuadMesh.new()
	card.mesh.size=Vector2(.177,.118)
	card.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on_desk.add_child(card)
	card.rotation.x=-PI*.5
	card.position=Vector3(0,.0018,-.006)
	var emulsion=StandardMaterial3D.new()
	emulsion.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	emulsion.albedo_texture=picture
	emulsion.albedo_color=Color("faebd1")
	card.material_override=emulsion
	var byline="远 陈 然 满" if g.read.has("byline") else ("筷 子" if g.read.has("stapler") else "高 三 （ 三 ） 班")
	w.ink("2002 . 6      县中东门       "+byline,.0,.0021,.061,.00665,"473729",0,-PI*.5,on_desk).shaded=false
	print("PRINT_OK ",data.size())

func reveal(g):
	if not on_desk: return
	g.snd.fx("paper",-11,.77)
	g.hold_view(Vector3(147.398,0,-.369),Vector3(147.391,.791,.086),16.)
	g.timeline.push_front("远然|那两张照片一直叠在一起。底下那张，背面一栏地址还是空的。")
	g.timeline.push_front("远然|王杰那天要一张空台子。我洗了两张，都有她。")
