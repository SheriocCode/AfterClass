extends RefCounted
# Two short physical actions. The hand and spindle are real meshes in their room.
const SLATE=Vector2(4.985,1.399)
var mode=""
var held=false
var helping=false
var timer=0.
var store_pose
var eraser
var mask_node
var mask
var map
var path_start=null
var sweep=0.
var strikes={}
var sounds=0.
var cassette
var left
var right
var pen
var winding=0.
var tick=0
var hum
var told=false
var finish_time=-1.
var dot_mark
var needle

func open(g,kind):
	mode=kind
	held=false
	helping=false
	finish_time=-1.
	timer=0.
	g.ui.hands=true
	g.ui.dot=false
	g.ui.touch_voice=""
	g.ui.touch_name=""
	g.ui.touch_line=""
	g.ui.touch_time=0.
	store_pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.focusing=true
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if kind=="board": chalk(g)
	elif kind=="tape": tape(g)

func leave(g):
	var last=mode
	if last=="board":
		mask_node.queue_free()
		eraser.queue_free()
		g.term.set_board("","","值日生\n────\n陈小满\n远 然")
		g.snd.fx("knock",-16,1.72)
	elif last=="tape":
		hum.stop()
		hum.queue_free()
		cassette.queue_free()
		g.room.recorder.show()
		g.room.tape_light.hide()
		g.snd.fx("tin",-13,.96)
	g.player.transform=store_pose[0]
	g.eye.transform=store_pose[1]
	g.eye.fov=store_pose[2]
	g.focusing=false
	mode=""
	g.ui.hands=false
	g.ui.dot=true
	g.ui.touch_voice=""
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func voice(g,speaker,words,seconds=2.44):
	g.ui.touch_voice=words
	g.ui.touch_name=speaker
	g.ui.touch_time=seconds
	g.ui.remember(speaker,words)

func chalk(g):
	g.ui.touch_line="按住左键擦去作文题     E  让小满一起擦"
	g.hold_view(Vector3(0,0,-2.064),Vector3(0,1.833,-4.71),62.)
	eraser=g.room.module("Felt",Vector3(-1.43,1.558,-4.658),g.room)
	eraser.rotation.z=.13
	mask=Image.create(1024,288,false,Image.FORMAT_L8)
	map=ImageTexture.create_from_image(mask)
	mask_node=MeshInstance3D.new()
	mask_node.name="WipedChalk"
	mask_node.mesh=QuadMesh.new()
	mask_node.mesh.size=SLATE
	mask_node.position=Vector3(0,1.82,-4.697)
	mask_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var surface=ShaderMaterial.new()
	surface.shader=preload("res://shaders/board.gdshader")
	surface.set_shader_parameter("marks",map)
	surface.set_shader_parameter("dust",g.room.grain_map)
	surface.render_priority=4
	mask_node.material_override=surface
	g.room.add_child(mask_node)
	sweep=0.
	strikes.clear()
	path_start=null
	sounds=0.
	g.snd.fx("paper",-19,.58)

func wipe(c):
	var x=roundi(1024*(.5+c.x/SLATE.x))
	var y=roundi(288*(.5-c.y/SLATE.y))
	var area=Rect2i(0,0,1024,288)
	var rect=Rect2i(x-38,y-22,76,44).intersection(area)
	if not rect.has_area(): return
	mask.fill_rect(rect,Color.WHITE)
	if c.y>-.43 and c.y<.29 and absf(c.x)<1.4:
		strikes[Vector2i(int((c.x+1.4)*5),int((c.y+.43)*5))]=true

func move_eraser(g,local):
	local.x=clampf(local.x,-2.318,2.308)
	local.y=clampf(local.y,-.597,.604)
	eraser.position=mask_node.position+Vector3(local.x,local.y,.029)
	eraser.rotation.z=.104*sin(local.x*3.37+local.y)
	if path_start!=null:
		var d=path_start.distance_to(local)
		sweep+=d
		sounds+=d
		var n=mini(int(d/.048)+1,150)
		for j in n: wipe(path_start.lerp(local,float(j)/n))
	path_start=local
	wipe(local)
	map.update(mask)
	if sounds>.575:
		sounds=0.
		g.snd.fx("pencil",-15,.57+randf()*.152)
	if sweep>1.2 and not told:
		told=true
		voice(g,"陈小满","右边那两个名字，留着啊。")
	if strikes.size()>=30 and not helping:
		helping=true
		timer=0.
		g.read["wiped"]=true

func chalk_step(g,dt):
	if not helping: return
	timer+=dt
	var t=minf(4.999,timer*2.64)
	var row=int(t)
	var x=lerpf(-1.634,1.634,fmod(t,1.))
	var y=.314-row*.172
	move_eraser(g,Vector2(x if row%2==0 else -x,y))
	if t>=4.99:
		eraser.position.y=1.192
		g.term.set_board("","","值日生\n────\n陈小满\n远 然")
		mask_node.hide()
		finish_time=.25

func tape(g):
	g.ui.touch_line="按住 A 或左键倒带     滚轮微调     E  自动倒回"
	g.room.recorder.hide()
	g.room.tape_light.show()
	cassette=g.room.pivot(Vector3(61.26,1.014,4.17),g.room.yard)
	cassette.rotation=Vector3(-PI/2+.08,-2.45,0)
	g.room.module("TapeCase",Vector3.ZERO,cassette)
	left=g.room.module("Spindle",Vector3(-.0213,.0018,.00993),cassette)
	right=g.room.module("Spindle",Vector3(.0213,.0018,.00993),cassette)
	pen=g.room.module("TapePencil",Vector3(-.0213,.0018,.0113),cassette)
	g.room.ink("高二（三）班    家长会",0,.0176,.0092,.005,"442f26",0,0,cassette).shaded=false
	g.room.ink("A",-.043,.005,.0092,.0055,"faedcd",0,0,cassette).shaded=false
	g.room.ink("60",.043,.005,.0092,.0044,"faedcd",0,0,cassette).shaded=false
	g.room.ink("原 带    请 勿 洗 掉",0,-.0137,.0091,.0037,"343e4d",0,0,cassette).shaded=false
	dot_mark=g.room.box(-.0092,.002,.00961,.0015,.0137,.00032,"4d81a2",cassette)
	needle=g.room.box(.0112,.002,.00963,.00085,.0127,.00036,"b54732",cassette)
	# This is a stationary insert. Camera pose is restored before testimony resumes.
	var target=cassette.global_position
	var view=target+Basis(Vector3.UP,-2.45)*Vector3(0,.125,.061)
	g.hold_view(view-Vector3.UP*1.58,target,39.)
	g.room.tape_light.get_child(0).light_energy=.612
	hum=g.snd.loop("chain",-38)
	winding=0.
	timer=0.
	tick=0
	g.snd.fx("tin",-16,1.41)

func turn(g,amount):
	winding=clampf(winding+amount,0.,1.)
	left.rotation.z=winding*TAU*4.38
	pen.rotation.z=left.rotation.z
	right.rotation.z=TAU*(2.72*winding+.568*winding*winding)
	needle.position.x=lerpf(.0112,-.0092,winding)
	hum.pitch_scale=.78+sin(winding*9.)*.088+1.23*winding
	if int(winding*26.)>tick:
		tick=int(winding*26.)
		g.snd.fx("tick",-16,1.41+.11*sin(tick*.78))
		if tick==6: voice(g,"录音机","……长……插……",1.06)
		if tick==15: voice(g,"录音机","……还有，上次……",1.26)
	if winding>=.999:
		g.ui.touch_line=""
		g.ui.touch_time=0.
		needle.hide()
		g.snd.fx("knock",-11,1.68)
		hum.volume_db=-63.
		finish_time=.32

func step(g,dt):
	if finish_time>=0.:
		finish_time-=dt
		if finish_time<=0.: leave(g)
		return
	if mode=="board":
		chalk_step(g,dt)
	elif mode=="tape":
		var on=held or helping or Input.is_physical_key_pressed(KEY_A)
		hum.volume_db=-18. if on else -70.
		if on: turn(g,dt*.326)

func input(g,ev,key):
	if finish_time>=0.: return
	if key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		helping=true
		held=false
		path_start=null
		g.ui.touch_line=""
		return
	if helping: return
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			held=ev.pressed
			path_start=null
		elif ev.pressed and mode=="tape" and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			turn(g,.065 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -.041)
	if mode=="board" and held and (ev is InputEventMouseButton or ev is InputEventMouseMotion):
		var dir=g.eye.project_ray_normal(ev.position)
		if absf(dir.z)<.0001: return
		var start=g.eye.global_position
		var pt=mask_node.to_local(start+dir*((mask_node.global_position.z-start.z)/dir.z))
		move_eraser(g,Vector2(pt.x,pt.y))
