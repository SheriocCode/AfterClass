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
	var byline="周 赵 远 满" if g.read.has("byline") else ("筷 子" if g.read.has("stapler") else "高 三 （ 三 ） 班")
	w.ink("2002 . 6      县中东门       "+byline,.0,.0021,.061,.00665,"473729",0,-PI*.5,on_desk).shaded=false
	print("PRINT_OK ",data.size())

func reveal(g):
	if not on_desk: return
	g.snd.fx("paper",-11,.77)
	g.hold_view(Vector3(147.398,0,-.369),Vector3(147.391,.791,.086),16.)
	g.timeline.push_front("周远|那两张照片一直叠在一起。底下那张，背面一栏地址还是空的。")
	g.timeline.push_front("周远|王杰那天要一张空台子。我洗了两张，都有她。")
