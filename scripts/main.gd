extends Node3D
const Father=preload("res://scripts/actors/father.gd")
const Story=preload("res://scripts/chapters/story.gd")
var room=preload("res://scripts/world/court.gd").new()
var ui=preload("res://scripts/ui/hud.gd").new()
var snd=preload("res://scripts/audio/sound.gd").new()
var score=preload("res://scripts/audio/score.gd").new()
var mist=preload("res://scripts/play/mist.gd").new()
var girl=preload("res://scripts/actors/xiaoman.gd").new()
var dad=Father.new()
var player:=CharacterBody3D.new()
var eye:=Camera3D.new()
var phase="bus"
var term=preload("res://scripts/chapters/semester.gd").new()
var notebook=preload("res://scripts/play/notebook.gd").new()
var report=preload("res://scripts/chapters/report.gd").new()
var park=preload("res://scripts/chapters/pavilion.gd").new()
var morning=preload("res://scripts/chapters/morning.gd").new()
var results=preload("res://scripts/chapters/face_down.gd").new()
var magazine=preload("res://scripts/chapters/cat_essay.gd").new()
var projector=preload("res://scripts/chapters/small_light.gd").new()
var route_form=preload("res://scripts/play/walk_form.gd").new()
var lab=preload("res://scripts/chapters/computer_class.gd").new()
var clocks=preload("res://scripts/chapters/clock_street.gd").new()
var market=preload("res://scripts/chapters/market_day.gd").new()
var yard=preload("res://scripts/chapters/snow_day.gd").new()
var porter=preload("res://scripts/chapters/before_snow.gd").new()
var reunion=preload("res://scripts/chapters/last_bowl.gd").new()
var eve=preload("res://scripts/chapters/eve.gd").new()
var folio=preload("res://scripts/chapters/students_ticket.gd").new()
var station=preload("res://scripts/chapters/first_coach.gd").new()
var drizzle=preload("res://scripts/chapters/rain_walk.gd").new()
var june=preload("res://scripts/chapters/june.gd").new()
var booth=preload("res://scripts/chapters/booth.gd").new()
var saturday=preload("res://scripts/chapters/saturday.gd").new()
var spring=preload("res://scripts/chapters/afterward.gd").new()
var touch=preload("res://scripts/world/practical.gd").new()
var handset=preload("res://scripts/world/last_call.gd").new()
var last_bus=preload("res://scripts/chapters/line_7.gd").new()
var graduation=preload("res://scripts/chapters/graduation.gd").new()
var resale=preload("res://scripts/chapters/resale.gd").new()
var afterphoto=preload("res://scripts/chapters/afterimage.gd").new()
var snow=preload("res://scripts/chapters/snow_walk.gd").new()
var saves=preload("res://scripts/bookmarks.gd").new()
var origin
var west=preload("res://scripts/world/west.gd").new()
var night=preload("res://scripts/chapters/night_study.gd").new()
var peach=preload("res://scripts/chapters/two_spoons.gd").new()
var studio=preload("res://scripts/chapters/one_inch.gd").new()
var batch=preload("res://scripts/chapters/borrowed_oven.gd").new()
var loft=preload("res://scripts/chapters/second_landing.gd").new()
var dorm=preload("res://scripts/chapters/dormitory.gd").new()
var pe=preload("res://scripts/chapters/last_pe.gd").new()
var fair=preload("res://scripts/chapters/fair_day.gd").new()
var field=preload("res://scripts/chapters/field_day.gd").new()
var beans=preload("res://scripts/chapters/first_milk.gd").new()
var creek=preload("res://scripts/chapters/creek_day.gd").new()
var town=preload("res://scripts/chapters/town_day.gd").new()
var mill=preload("res://scripts/chapters/noodle_day.gd").new()
var parcels=preload("res://scripts/chapters/before_boarding.gd").new()
var supper=preload("res://scripts/chapters/sundown.gd").new()
var late_summer=preload("res://scripts/chapters/late_summer.gd").new()
var pantry=preload("res://scripts/chapters/blue_day.gd").new()
var orchard=preload("res://scripts/chapters/behind_gate.gd").new()
var garden=preload("res://scripts/chapters/garden.gd").new()
var north=preload("res://scripts/chapters/north_lane.gd").new()
var visitor=preload("res://scripts/chapters/visiting.gd").new()
var sunny=preload("res://scripts/chapters/watch.gd").new()
var meal=preload("res://scripts/chapters/refectory.gd").new()
var notices=preload("res://scripts/play/backboard.gd").new()
var timeline=[]
var branches=[]
var scenario=preload("res://scripts/chapters/scenario.gd").new()
var story={}
var next={}
var spots={}
var active=""
var pending=""
var locked=false
var focusing=false
var step=0.0
var foot=0.
var ticks=0.
var idle=0.
var testing=false
var activity_cursor=Input.MOUSE_MODE_CAPTURED
var preview_save=false
var read={}
var late=false
const Memory=preload("res://scripts/play/memory.gd")
var praised=false
var heard=false

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit=false
	scenario.load_chapters()
	story=scenario.lines
	spots=scenario.points
	next=scenario.next
	add_child(room)
	room.build()
	room.add_child(mist)
	mist.prep(self)
	add_child(snd)
	add_child(girl)
	girl.make(room)
	add_child(dad)
	dad.make(room,true)
	dad.gift=room.pivot(Vector3(-.23,.98,.23),dad)
	room.module("SweetPotato",Vector3.ZERO,dad.gift)
	dad.gift.hide()
	dad.visible=false
	girl.position=Vector3(-2.1,0,.575)
	girl.rotation.y=PI
	dad.position=Vector3(-2.78,0,.575)
	dad.rotation.y=PI
	dad.following=false
	add_child(player)
	var collider=CollisionShape3D.new()
	var body=CapsuleShape3D.new()
	body.radius=.183
	body.height=1.65
	collider.shape=body
	collider.position.y=.825
	player.add_child(collider)
	player.add_child(eye)
	eye.near=.038
	eye.far=98.0
	eye.fov=66
	eye.current=true
	place(Vector3(1.19,0,3.14),Vector3(-1.25,1,-1))
	var canvas=CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(ui)
	ui.init(room)
	ui.faces=[girl,dad]+room.copies
	ui.journal.prepare(ui,snd.bank["paper"])
	setup_late()
	if girl.rig: girl.rig.tin=room.tin
	term.build(self)
	snow.build(self)
	spring.build(self)
	notices.build(self)
	term.scene(self,"bus")
	if not preview_save: last_bus.install(self)
	testing="--route" in OS.get_cmdline_user_args() or "--shots" in OS.get_cmdline_user_args() or "--check-saves" in OS.get_cmdline_user_args()
	saves.scan(self,testing or "--photos" in OS.get_cmdline_user_args() or "--west" in OS.get_cmdline_user_args())
	score.prepare(self)
	for child in [room,girl,dad,snd]: child.process_mode=Node.PROCESS_MODE_PAUSABLE
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if preview_save: return
	if "--check-saves" in OS.get_cmdline_user_args():
		await preload("res://tests/chapters.gd").new().run(self)
		return
	if "--route" in OS.get_cmdline_user_args():
		testing=true
		await preload("res://tests/route.gd").new().run(self)
	elif "--shots" in OS.get_cmdline_user_args():
		testing=true
		await preload("res://tests/walk.gd").new().run(self)

func place(at,look):
	player.position=at
	eye.position.x=0.
	eye.rotation.y=0.
	eye.rotation.z=0.
	player.velocity=Vector3.ZERO
	var rel=look-(at+Vector3.UP*1.58)
	player.rotation.y=atan2(-rel.x,-rel.z)
	eye.position.y=1.58
	eye.rotation.x=atan2(rel.y,Vector2(rel.x,rel.z).length())

func can_browse():
	return not ui.title and not ui.paused and not locked and (ui.caption=="" or ui.final) and not ui.game and not report.dialing and not mist.open and not saturday.sketch.drawing and not saturday.mounted and not snow.tying and not graduation.aiming and touch.mode==""

func title_event(ev,key,click):
	if click and ui.press.service_row(ui).has_point(ev.position):
		pause_game(true)
		ui.pass_card.reverse=true
		ui.pass_card.position=1.
		return
	if ui.sleeve.respond(self,ev,key,click):return
	if key in [KEY_DOWN,KEY_UP,KEY_S,KEY_W]:
		ui.press.title_move(ui,1 if key in [KEY_DOWN,KEY_S] else -1)
		return
	var selection=-1
	if click:
		for i in ui.press.cover_items(ui):
			if ui.press.row(ui,i).has_point(ev.position):selection=i
	if key in [KEY_SPACE,KEY_E]:selection=maxi(ui.press.cursor,0)
	if key==KEY_ENTER:
		selection=ui.press.cursor if ui.press.cursor>=0 else (1 if not saves.pages.is_empty() else 0)
	if key in [KEY_M,KEY_TAB,KEY_G]:selection=2
	if key==KEY_J:selection=3
	if key==KEY_X:selection=4
	match selection:
		0:
			ui.title=false
			last_bus.begin(self)
			if not testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		1:
			if not saves.pages.is_empty():saves.resume(self)
		2:
			ui.atlas.open(self)
			if key==KEY_G:ui.atlas.page(self,3)
		3:ui.home.open(self)
		4:go_west(0)

func go_west(target):
	if locked:return
	if ui.title:
		if not last_bus.body:last_bus.install(self)
		ui.title=false
		ui.side_trip=true
		west.title_walk=true
	west.enter(self,target)
	if not testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

# Selected chapters play in their own scene. Keep the real scene in memory
# so even an unsaved spot, drawing and dialogue history can be restored.
func revisit_chapter(ch,where="",snapshot={},from_backup=false,invite=""):
	if locked:return
	locked=true
	ui.hint_time=0.
	open_preview.call_deferred(ch,where,snapshot,from_backup,invite)

func open_preview(ch,where="",snapshot={},from_backup=false,invite=""):
	var tree=get_tree()
	var swapped=get_script().new()
	swapped.preview_save=true
	var old=ui.side_trip and (snapshot.is_empty() or origin!=null)
	swapped.origin=origin if old else self
	origin=null
	var baseline=tree.current_scene==self
	score.hand_off(self,swapped.score)
	tree.root.remove_child(self)
	if old:queue_free()
	tree.root.add_child(swapped)
	if baseline:tree.current_scene=swapped
	swapped.testing=testing
	swapped.score.copy_preferences(self,swapped)
	swapped.ui.can_return=swapped.origin!=null
	if swapped.origin and swapped.origin.ui.home.active:swapped.saves.prefix=swapped.origin.saves.prefix
	if snapshot.is_empty():
		swapped.saves.preview(swapped,ui.CONTENTS[ch][0] if where=="" else where)
		if swapped.ui.can_return:swapped.ui.tip("选读    ·    退格键可回到刚才的位置",5.)
	else:
		swapped.saves.restore_data(swapped,snapshot,true)
		var head="借用备份" if from_backup else "当时的书签"
		swapped.ui.tip(head+"    ·    选读不改档    ·    退格返回",6.)
	if invite!="":swapped.ui.atlas.invites.lead(swapped,invite,from_backup)

func resume_preview():
	if not origin:return
	var tree=get_tree()
	tree.paused=false
	var saved=origin
	origin=null
	var current=tree.current_scene==self
	score.hand_off(self,saved.score)
	tree.root.remove_child(self)
	tree.root.add_child(saved)
	saved.score.settle(saved)
	if current:tree.current_scene=saved
	saved.eye.make_current()
	saved.score.copy_preferences(self,saved)
	saved.locked=false
	saved.ui.tip("回到刚才的位置",3.)
	saved.pause_game(false)
	if saved.ui.final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if saved.west.active:saved.west.reflect(saved,true)
	saved.snd.fx("paper",-14,.871)
	queue_free()

func drop_preview():
	if is_instance_valid(origin):
		origin.drop_preview()
		origin.free()
		origin=null

func _input(ev):
	var key=ev.keycode if ev is InputEventKey and ev.pressed and not ev.echo else 0
	var click=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT
	if ui.home.opened and key!=KEY_F11:
		ui.home.input(self,ev,key,click)
		return
	if key==KEY_J and not ui.title and not ui.final and not ui.side_trip and not west.active and not ui.pocket.opened and not ui.album and not ui.log_open and not ui.journal.opened:
		if can_browse():
			ui.home.open(self)
			return
	if ui.pocket.opened and key!=KEY_F11:
		ui.pocket.input(self,ev,key,click)
		return
	if ui.paused and not ui.album and not ui.log_open and not ui.journal.opened and not ui.final:
		key=ui.pass_card.respond(self,ev,key,click)
		if key==-1:return
	if key==KEY_F8 and not locked and not ui.final and not ui.album and not ui.log_open and not ui.journal.opened:
		pause_game(true)
		ui.pass_card.tuner.open(self,ui.title)
		return
	if key==KEY_F11:
		var w=get_window()
		w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	if key==KEY_F6:
		memory_mode=not memory_mode
		score.store_settings(self)
		if not ui.paused:ui.tip("旧镜头已"+("开启" if memory_mode else "关闭"),2.)
		return
	if key==KEY_F10:
		ui.large=not ui.large
		score.store_settings(self)
		if not ui.paused:ui.tip("对白换成大字了" if ui.large else "对白换回小字了",2.)
		return
	if key==KEY_F9:
		ui.dim_flash=not ui.dim_flash
		score.store_settings(self)
		if not ui.paused:ui.tip("减少闪光已"+("开启" if ui.dim_flash else "关闭"),2.)
		return
	if key==KEY_F7:
		bob=not bob
		score.store_settings(self)
		if not ui.paused:ui.tip("走路晃动已"+("开启" if bob else "关闭"),2.)
		return
	if key in [KEY_MINUS,KEY_EQUAL,KEY_KP_ADD,KEY_KP_SUBTRACT]:
		sens=clampf(sens+(-.1 if key in [KEY_MINUS,KEY_KP_SUBTRACT] else .1),.3,2.2)
		score.store_settings(self)
		if not ui.paused:ui.tip("鼠标灵敏度  "+str(roundi(sens*100))+"%",2.)
		return
	if ui.album:
		ui.album_input(self,ev,key,click)
		return
	if ui.journal.opened:
		ui.journal.input(self,ev,key,click)
		return
	if ui.log_open:
		ui.replay.input(self,ev,key,click)
		return
	if ui.final:
		key=ui.stack.event(self,ev,key,click)
		if key<0:return
	if key==KEY_BACKSPACE and origin and (can_browse() or ui.paused) and not report.dialing:
		resume_preview.call_deferred()
		return
	if (key in [KEY_M,KEY_G] or (key==KEY_N and not ui.final and not focusing)) and can_browse():
		ui.atlas.open(self)
		if key==KEY_G:ui.atlas.page(self,3)
		if key==KEY_N:ui.atlas.page(self,4)
		return
	if key==KEY_X and can_browse():
		if west.active:west.leave(self)
		else:go_west(0)
		return
	if key==KEY_F4 and not ui.title:
		ui.pocket.change_mode(self)
		return
	if ui.pocket.skim(self,ev):return
	if key==KEY_I and can_browse() and not ui.final:
		ui.pocket.open(self)
		return
	if ui.exchange and not ui.paused and not locked and (key==KEY_R or (ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT)):
		ui.exchange.tap(self)
		return
	if key==KEY_R and not ui.title and not ui.paused and not ui.final and ui.pocket.act(self):return
	if key==KEY_B and can_browse():
		ui.journal.open(self)
		return
	if not ui.paused and key==KEY_TAB and not ui.title and not locked and not ui.final and not report.dialing and not mist.open and not saturday.sketch.drawing and not snow.tying and not graduation.aiming and touch.mode=="" and not ui.game:
		ui.replay.open(self)
		return
	if ui.paused or ui.final:
		if key==KEY_Q: shutdown()
		if key==KEY_R:
			get_tree().paused=false
			drop_preview()
			get_tree().change_scene_to_file("res://scenes/main.tscn")
		if key==KEY_ESCAPE and ui.paused: pause_game(false)
		return
	if key==KEY_ESCAPE:
		pause_game(true)
		if ui.title:
			ui.pass_card.reverse=true
			ui.pass_card.position=1.
		return
	if locked: return
	if ui.game:
		ui.game.input(self,ev,key,click)
		return
	if focusing and not west.active and loft.land.running and loft.land.odds.adjust(ev,key):return
	if key==KEY_F and can_browse() and not west.active and loft.land.running and read.has("loft_spoon"):
		loft.pick(self)
		saves.remember_walk(self)
		return
	if key==KEY_F and can_browse() and visitor.waiting_for(self):
		visitor.shortcut(self)
		return
	if key==KEY_F and north.running and not late_summer.land.active and not west.active and can_browse():
		north.frame(self)
		return
	if key==KEY_F and not west.active and phase=="stop" and can_browse():
		last_bus.play_window(self)
		return
	if key==KEY_F and can_browse() and not west.active and active==results.TAG:
		results.start(self,true)
		return
	if key==KEY_F and afterphoto.allowed(self):
		afterphoto.begin(self)
		return
	if not west.active and key==KEY_F and room.landing.ready_for_door(self):
		room.landing.begin(self)
		return
	if not west.active and key==KEY_F and phase in ["satchel","answer"] and ui.caption=="":
		park.swap(self,1-park.band)
		return
	if report.dialing:
		report.controls(self,ev,key,click)
		return
	if notebook.current>=0 and notebook.browse(self,key,ev): return
	if snow.tying:
		snow.input(ev,key)
		return
	if graduation.aiming:
		graduation.input(self,ev,key,click)
		return
	if touch.mode!="":
		touch.input(self,ev,key)
		return
	if saturday.mounted:
		saturday.controls(self,ev,key,click)
		return
	if saturday.sketch.drawing:
		saturday.sketch.input(self,ev,key)
		return
	if mist.open:
		mist.event(ev,key)
		return
	if ui.title:
		title_event(ev,key,click)
		return
	if ui.options.size()>0 and ev is InputEventMouse:
		var index=ui.option_at(ev.position)
		if index>=0:
			ui.reply.pick(self,index)
			if click: choose(index)
		return
	if ev is InputEventMouseMotion and not focusing:
		var scale_fac=sens*.0019*eye.fov/66.
		player.rotate_y(-ev.relative.x*scale_fac)
		eye.rotation.x=clampf(eye.rotation.x-ev.relative.y*scale_fac,-1.35,1.35)
	if key==KEY_H and ui.caption=="":
		guide()
		ui.asked=true
		return
	if ui.options.size()>0:
		if key in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:ui.reply.pick(self,1-ui.picked)
		if key in [KEY_1,KEY_2]:
			choose(key-KEY_1)
			return
	if click or key in [KEY_E,KEY_SPACE,KEY_ENTER]:
		use()

func pause_game(on):
	if not on and ui.pass_card.tuner.active:ui.pass_card.tuner.close(self)
	if on and ui.paused:ui.pass_card.tuner.velocity=0
	if on and not ui.paused:
		# A game may use both modes, e.g. aiming the camera then examining
		# the picture. Keep the mode it actually chose when interrupted.
		activity_cursor=Input.mouse_mode
		ui.pass_card.open(self)
	ui.paused=on
	if on and ui.game: ui.game.cancel_press()
	if on and mist.open:mist.held=false
	if on or ui.title or testing:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	elif ui.game:
		Input.mouse_mode=activity_cursor
	elif report.dialing or touch.mode!="" or mist.open or saturday.sketch.drawing or not ui.options.is_empty():
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	get_tree().paused=on
	# Godot resumes all pausable streams here, including sounds that were
	# intentionally paused when the player walked into the other building.
	if not on and west.active:
		for p in west.paused_sounds:
			if is_instance_valid(p) and p.playing:p.stream_paused=true

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): shutdown()
	# An isolated movie or a suspended original scene owns no keyboard.
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and is_processing_input() and not ui.home.opened and not testing and not ui.title and not ui.final and not ui.album and not ui.log_open and not ui.journal.opened:
		pause_game(true)

func _physics_process(dt):
	if ui.paused and ui.pass_card.tuner.active:ui.pass_card.tuner.tick(self,dt)
	score.step(self,dt)
	if ui.log_open:ui.replay.motor(self,dt)
	if not get_tree().paused:handset.tick(self,dt)
	if get_tree().paused or locked or report.dialing or mist.open or saturday.sketch.drawing or ui.title or ui.final: return
	if phase=="stop" and not ui.game:last_bus.lane.coast(self,dt)
	term.summer.step(self,dt)
	if spring.rows.waiting:spring.rows.step(self,dt)
	if term.stamp.showing:term.stamp.tick(self,dt)
	if term.stamp.lid.moving and term.stamp.lid.tick(dt):advance()
	if not west.active:magazine.tick(self,dt)
	if not west.active:booth.tick(self,dt)
	if june.running and not west.active:june.tick(self,dt)
	if (drizzle.running or drizzle.returning) and not west.active:drizzle.tick(self,dt)
	if station.running and not west.active:station.tick(self,dt)
	if porter.land.now and not west.active:porter.land.tick(self,dt)
	if eve.running and not west.active:
		eve.tick(self,dt)
		yard.tick(self,dt)
	if market.running and not west.active:market.tick(self,dt)
	if clocks.running and not west.active:clocks.tick(self,dt)
	if lab.running and not west.active:lab.tick(self,dt)
	if not west.active:visitor.tick(self,dt)
	if beans.land.running and not west.active:beans.land.tick(self,dt)
	if creek.land.running and not west.active:creek.land.tick(self,dt)
	if peach.land.running and not west.active:peach.land.tick(self,dt)
	if studio.land.running and not west.active:studio.land.tick(self,dt)
	if batch.land.running and not west.active:batch.land.tick(self,dt)
	if loft.land.running and not west.active:loft.land.step_light(self,dt)
	if town.lane.entered and not west.active:town.tick(self,dt)
	if fair.land.running and not west.active:fair.tick(self,dt)
	if field.land.running and not west.active:field.tick(self,dt)
	if north.running and ui.game and ui.game!=pantry.spring:north.tick(self,dt)
	if west.active and ui.game:west.around(self,dt)
	if ui.game:
		ui.game.step(self,dt)
		return
	if snow.tying:
		snow.bind_seat(self,dt)
		return
	if graduation.aiming:
		graduation.step(self,dt)
		return
	if touch.mode!="":
		touch.step(self,dt)
		return
	if saturday.mounted:
		saturday.pedal(self,dt)
		return
	var walk=Vector3.ZERO
	if ui.caption=="" and not focusing:
		walk.x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		walk.z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
	var zoom=Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_physical_key_pressed(KEY_C)
	var target_fov=43. if ui.offering else (eye.fov if focusing else (37. if zoom else 66.))
	eye.fov=lerpf(eye.fov,target_fov,1-exp(-dt*11))
	var speed=1.06 if zoom else (1.33 if snow.rolling else 2.33)
	if meal.running and meal.carrying and not west.active:speed=.991 if meal.steady() else 2.19
	var dir=player.basis*walk.normalized()*speed
	player.velocity=player.velocity.move_toward(dir,dt*16.)
	if not focusing: player.move_and_slide()
	var motion=0. if focusing else player.get_position_delta().length()
	step+=motion
	foot+=motion
	if foot>.78:
		foot=0
		if not (creek.land.running and not west.active and creek.land.foot(self)):
			snd.fx("snowstep" if (room.gate_group.visible or (eve.running and yard.land.outdoors)) and not west.active else "step",-13,randf_range(.88,1.13))
	# A close-up has its own height even when the scene is seen as a child.
	if not focusing:
		var viewpoint=field.land.HEIGHT if field.land.running and not west.active else 1.58
		if fair.land.running and not west.active:viewpoint=fair.land.EYE
		if beans.land.running and not west.active:viewpoint=beans.land.EYE
		if creek.land.running and not west.active:viewpoint=creek.land.height(self)
		eye.position.y=lerpf(eye.position.y,viewpoint+(sin(step*8)*minf(.012,motion*.5) if bob else 0.),.25)
	if west.active:
		west.around(self,dt)
		ui.pocket.tick(self,dt)
		return
	if night.running:night.walk(self,dt)
	if sunny.running:sunny.step(self,dt)
	if dorm.running:dorm.walk(self,dt)
	if loft.land.running:loft.land.walk(self)
	if pe.running:pe.field.tick(self,dt)
	if north.running:north.tick(self,dt)
	resale.walk(self,dt)
	room.landing.record(self,motion,dt)
	if meal.running:meal.advance(self,dt)
	if phase=="player" and focusing and park.tape and park.tape.visible:park.deck.turn(-dt*5.62)
	ticks+=dt
	if ticks>=1:
		ticks-=1
		snd.fx("tick",-23,1.0,Vector3(0,2.9,-4.77))
	if ui.caption!="" or focusing:
		ui.pocket.visible=false
		return
	visitor.step(self,dt,motion)
	if snow.rolling: snow.walk(self,dt)
	idle+=dt
	if idle>=32 and idle-dt<32 and active=="" and not ui.game and ui.hint_time<=0. and ui.caption=="" and not west.active:
		ui.tip("H    想想刚才的事",3.75)
	update_target()
	ui.pocket.tick(self,dt)
	ambience(dt)

func guide():
	idle=0.
	if west.active:
		west.hint(self)
		return
	if meal.running:
		meal.guide(self)
		return
	if visitor.waiting_for(self):
		visitor.help(self)
		return
	if ui.tape_choice:
		ui.tip("前面是签字的桌子。身后第二排，录音机还亮着。",6.)
		return
	ui.tip(current_clue(),6.)

func current_clue():
	if peach.land.running:return peach.hint(self)
	if studio.land.running:return studio.hint(self)
	if loft.land.running:return loft.land.hint(self)
	if beans.land.running:return beans.land.hint(self)
	if creek.land.running:return creek.land.hint(self)
	if town.lane.entered and player.position.z>10.08:return "穿过门洞或馍房回大街。背对门洞，往右手边走就有三轮。"
	if late_summer.land.active:return "珠帘外是小桌，桌子旁边就是院门。开门能回到下午。" if north.land.Blue.inside(player.position) else late_summer.TARGETS.shade_exit[2]
	if field.land.running and player.position.x<field.P.x-10.64:return "石头墙那头是土豆地。顺着两道弯下去，车还停在地头。"
	if north.running and orchard.uphill(self):return orchard.hint(self)
	if north.running and mill.Yard.inside(player.position):return "从原来的红铁门出去。巷子对面，木门是奶奶家。"
	if north.running and north.land.Blue.inside(player.position):return "从珠帘回院里，顺着巷子往坡上走。" if phase=="apricot" else "珠帘外面是院子，沿原路回木桥。"
	if read.get("husk_again","")==phase and phase in parcels.CLUE:return parcels.CLUE[phase]
	if phase in ["lastdesk","lastglass"] and not read.has("recent_to"):return spots[phase][2]+"   ·   F 举起相机"
	if phase=="sendoff" and read.has("coach_case"):return "箱子扣好了。把照片送到二号站台的车门边。"
	if phase=="mailbox" and read.has("coach_letter"):return "信贴好了。绿邮筒在柜台右手边。"
	if phase=="blink" and read.has("sunspot"):return "有人动了讲台上的检查表。"
	if phase=="findname":return results.tip()
	if night.running:return night.clue(self)
	if meal.running:return meal.clue()
	if phase=="satchel" and park.band==1: return "从长亭出来，沿白鞋印走，看看起跑线上的书包"
	if phase=="answer":
		if park.can_answer(self): return "留在白线上，按 F 换回 A 面" if park.band else "按 E，替他答到"
		return "脚要踩在白线上。跟着地上的小鞋印走" if park.band else "按 F 回到有脚印的早晨，站上白线"
	return spots[phase][2]

func offered():
	var candidates=[phase]
	projector.offer(self,candidates)
	magazine.offer(self,candidates)
	folio.offer(self,candidates)
	if phase in ["duty","erase"] and not read.has("pouch_route"):candidates.append("walkform")
	if phase=="stop":candidates.append("seatglass")
	if phase in ["newmate","looseleaf"]:candidates.append("fall_switch")
	if phase in ["lastdesk","lastglass"]:candidates.append("last_switch")
	if night.running:night.offer(self,candidates)
	if dorm.running:dorm.offer(self,candidates)
	if peach.land.running:peach.offer(self,candidates)
	if studio.land.running:studio.offer(self,candidates)
	if batch.land.running:batch.offer(self,candidates)
	if loft.land.running:loft.offer(self,candidates)
	if pe.running:pe.offer(self,candidates)
	if north.running:
		north.offer(self,candidates)
		garden.offer(self,candidates)
		orchard.offer(self,candidates)
		pantry.offer(self,candidates)
		mill.offer(self,candidates)
		supper.offer(self,candidates)
		parcels.offer(self,candidates)
	if town.lane.entered or creek.land.running or north.running:creek.offer(self,candidates)
	if town.lane.entered or beans.land.running:beans.offer(self,candidates)
	if town.lane.entered:town.offer(self,candidates)
	if fair.land.running:fair.offer(self,candidates)
	if field.land.running:field.offer(self,candidates)
	if booth.running:booth.offer(self,candidates)
	if june.running:june.offer(self,candidates)
	if june.running or drizzle.running:drizzle.offer(self,candidates)
	if station.running:station.offer(self,candidates)
	if eve.running:
		if phase=="midnight":reunion.offer(self,candidates)
		elif not yard.land.outdoors:eve.offer(self,candidates)
		yard.offer(self,candidates)
	if phase=="gatehouse":porter.offer(self,candidates)
	if market.running:market.offer(self,candidates)
	if market.running or clocks.running:clocks.offer(self,candidates)
	if lab.running:lab.offer(self,candidates)
	if sunny.running:sunny.offer(self,candidates)
	resale.offer(self,candidates)
	graduation.offer(self,candidates)
	results.candidate(self,candidates)
	if meal.running:meal.offer(self,candidates)
	notices.offer(self,candidates)
	if not park.allowed(self): candidates.clear()
	if phase in ["saddle","gate"] and not snow.stopped: candidates.clear()
	if phase=="receipt" and not heard: candidates.append("rewind")
	if not late:
		for k in Story.EXTRAS:
			if spots.has(k) and not read.has(k) and (k!="seat" or phase=="girl"): candidates.append(k)
	if north.running:late_summer.offer(self,candidates)
	return candidates

func update_target():
	active=""
	if saturday.mounted or saturday.sketch.drawing:
		ui.action=""
		return
	var candidates=offered()
	var best=-1.
	for k in candidates:
		if peach.land.running and not peach.land.visible(player.position-peach.P,k):continue
		if studio.land.running and not studio.land.approached(player.position-studio.P,k):continue
		if batch.land.running and not batch.land.approached(player.position-batch.P,k):continue
		if loft.land.running and not loft.land.approached(player.position-loft.P,k):continue
		if beans.land.running and not beans.land.visible(player.position-beans.P,k):continue
		if town.lane.entered and not town.visible_from(self,k):continue
		if north.running and not north.land.blue.through(self,k):continue
		if north.running and not mill.visible_from(self,k):continue
		if north.running and k in orchard.TARGETS and (k in ["grove_sign","grove_bell"])!=orchard.Bank.in_house(player.position-north.P):continue
		if k=="shade_deck" and player.position.x>north.P.x-2.76:continue
		if k=="dorm_ticket" and not dorm.paper_first(self):continue
		var data=spots[k]
		var diff=data[0]-eye.global_position
		var alignment=-eye.global_basis.z.dot(diff.normalized())
		var safety=.78 if k in ["girl","door","podium","window","father","exit","roll","rewind"] else .90
		if diff.length()<=data[3] and alignment>safety and alignment>best and (k!="door" or player.position.x>2.1):
			best=alignment
			active=k
			if k==phase and not phase in ["lastdesk","podium","oldfair","gatehouse"]: break
	if phase=="answer" and park.allowed(self): active=phase
	ui.action=spots[active][1] if active!="" else ""
	if active in term.Fan.TARGETS:ui.action="" if ui.bike_talk>0. else term.summer.action()
	if meal.running and active in meal.TARGETS:ui.action=meal.action(active)
	if active!="" and active==read.get("husk_again",""):ui.action=parcels.ACTION[active]
	if active=="home" and not read.has("doorstep"):ui.action="拧门把手      F   凑近猫眼"
	visitor.action(self)
	ui.guide=Vector2.ZERO
	if meal.running:
		meal.direct(self)
		return
	if ui.hint_time>0 and ui.hint==current_clue() and active!=phase:
		if (phase=="satchel" and park.band==0) or (phase=="answer" and (park.band==0 or park.can_answer(self))):return
		var dest=park.START+Vector3.UP*.082 if phase=="answer" else spots[phase][0]
		if late_summer.land.active:dest=spots.shade_exit[0]
		if north.running and north.land.Blue.inside(player.position):dest=north.land.Blue.ORIGIN+Vector3(.0,1.442,.336)
		if north.running and mill.Yard.inside(player.position):dest=north.P+mill.Yard.GATE
		if north.running and orchard.uphill(self):dest=orchard.guide(self,dest)
		if field.land.running:dest=field.land.up.waypoint(player.position,dest)
		if town.lane.entered:dest=town.south.waypoint(self,dest)
		if beans.land.running:dest=beans.land.cross(self,dest)
		if creek.land.running:dest=creek.land.back_way(self,dest)
		if peach.land.running:dest=peach.land.route(player.position-peach.P,spots[peach.next_spot(self)][0])
		if studio.land.running:dest=studio.land.route(player.position-studio.P,spots[studio.next_spot(self)][0])
		if batch.land.running:dest=batch.land.route(player.position-batch.P,dest)
		if loft.land.running:dest=loft.land.route(player.position-loft.P,dest)
		var local=eye.to_local(dest)
		ui.guide=Vector2(local.x,-local.y) if local.z<0 else Vector2(signf(local.x) if local.x!=0 else 1.,0)

func use():
	if locked: return
	if ui.asked and active!="":ui.hint_time=0.
	if ui.caption=="" and not ui.pocket.pin.is_empty() and ui.pocket.pin.use=="" and ui.pocket.pin.tag==(west.station if west.active else active):ui.pocket.arrive(self)
	if ui.options.size()>0:
		choose(ui.picked)
	elif ui.caption!="":
		advance()
	elif west.active:west.use(self)
	elif visitor.interact(self):return
	elif phase=="goodbye" and graduation.answer(self,active):return
	elif active=="walkform":ui.pocket.act(self,"route")
	elif active==results.TAG:results.start(self)
	elif active in term.Fan.TARGETS:term.summer.use(self)
	elif active in notices.IDS:notices.use(self,active)
	elif meal.running and active in meal.TARGETS:meal.use(self,active)
	elif active!="":
		read[active]=true
		pending=next.get(active,phase)
		play_lines(active)

func play_lines(id):
	timeline=story[id].duplicate(true)
	notices.recall(self,id)
	meal.recall(self,id)
	room.landing.recall(self,id)
	dorm.recall(self,id)
	pe.recall(self,id)
	north.recall(self,id)
	garden.recall(self,id)
	orchard.recall(self,id)
	pantry.recall(self,id)
	supper.recall(self,id)
	late_summer.recall(self,id)
	town.recall(self,id)
	town.south.recall(self,id)
	fair.recall(self,id)
	field.recall(self,id)
	booth.recall(self,id)
	june.recall(self,id)
	station.recall(self,id)
	drizzle.recall(self,id)
	eve.recall(self,id)
	yard.recall(self,id)
	if ui.home.active:ui.home.story.recall(self,id)
	market.recall(self,id)
	clocks.recall(self,id)
	lab.recall(self,id)
	projector.recall(self,id)
	magazine.recall(self,id)
	folio.recall(self,id)
	resale.recall(self,id)
	last_bus.recall(self,id)
	visitor.recall(self,id)
	sunny.recall(self,id)
	results.recall(self,id)
	ui.pocket.Notes.echo(self,id)
	mill.recall(self,id)
	reunion.recall(self,id)
	parcels.recall(self,id)
	creek.recall(self,id)
	beans.recall(self,id)
	loft.recall(self,id)
	batch.recall(self,id)
	studio.recall(self,id)
	peach.recall(self,id)
	if id=="gate_passes" and read.has("walkout"):
		var exchange=["陈小满|你那天都走到楼梯口了，又站那儿等我。","远然|有那么明显？","陈小满|嗯。下回也这么明显点儿。"] if read.has("returned_signal") else ["陈小满|发考试袋那天，怎么没再回一下头？","远然|你也在？","陈小满|嗯。回来拿我那支蓝笔。"]
		if read.has("returned_signal") and read.has("extension"):
			exchange=["陈小满|你那天站楼梯口，又在摸校服的侧缝。","远然|这回真有兜儿。","陈小满|那你在里面装什么了？","远然|两张通校证。你的和我的。"]
		timeline+=exchange
	if id=="lastdesk" and read.has("bags"):
		timeline.insert(1,"远然|包里那张通校证，是我自己的。我都毕业四年了，照片上还穿着长袖校服。" if read.has("unanswered") else "远然|我找了半天，在当年那个考试袋里找到一把钥匙。名字早蹭没了，最后那一捺还在。")
	if id=="receipt" or id=="rewind":
		ui.tape_choice=false
		room.tape_light.visible=false
		if id=="receipt" and not heard: timeline.push_front("校内广播|核对完毕。原带可以洗掉了。")
	if id=="tin" and heard:
		timeline=timeline.slice(0,4)+story["heard_tin"]
	if id=="tell" and heard:
		timeline[1]="远然|第三张也给我看过。她连纸条上写的什么都没画。"
		timeline[3]="父亲|……你在门口说到第二张，就不往下说了。"
		timeline[4]="远然|我怕你问我纸条上写的什么。"
	porter.recall(self,id)
	if ui.home.active:ui.home.arrive(self,id)
	ui.hint_time=0.
	ui.guide=Vector2.ZERO
	ui.action=""
	active=""
	advance()

func choose(i):
	var to=branches[i]
	ui.remember(ui.who,ui.options[i])
	if not testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	ui.options=[]
	play_lines(to)

func advance():
	# A second tap may finish the movement, but must not skip her line.
	if ui.pocket.slide_lid and term.stamp.lid.slide(self):return
	if term.stamp.lid.moving:term.stamp.lid.tick(1.)
	handset.lower()
	girl.speaking=false
	dad.speaking=false
	for double in room.copies: double.speaking=false
	ui.caption=""
	ui.who=""
	while timeline.size()>0:
		var row=timeline.pop_front()
		if row is Array:
			assert(timeline.is_empty(),"Unreachable lines following a choice in "+phase+" / "+str(timeline))
			ui.options=row.slice(0,2)
			ui.reply.since=0.
			snd.fx("paper",-17,1.27)
			branches=row.slice(2,4)
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			ui.picked=0
			ui.who="陈小满" if phase=="beanmorning" else "远然"
			ui.caption="……"
			return
		if row.begins_with("!"):
			if cue(row.substr(1)): return
			continue
		var words=row.split("|")
		ui.who=words[0]
		ui.caption=words[1]
		handset.listen(self)
		ui.remember(ui.who,ui.caption)
		girl.speaking=ui.who=="陈小满"
		if ui.pocket.talking:term.stamp.listen(self)
		dad.speaking=ui.who=="父亲" and phase not in ["four","five"]
		if phase in ["four","five"]:room.copies[0 if phase=="four" else 1].speaking=ui.who=="父亲"
		return
	if ui.pocket.talking:ui.pocket.finish(self)
	elif west.active:west.book.finish(self)
	else:set_phase(pending)

func set_phase(id,write=true):
	phase=id
	if id=="studio":studio.guide(self)
	if id=="goodbye":graduation.finish(self)
	ui.home.visit(self,id)
	term.stamp.sync(self)
	route_form.table(self)
	projector.table(self)
	magazine.table(self)
	folio.game.table(self)
	if id=="erase" and not read.has("pouch_route"):ui.tip("讲台上还压着两张路线表。",4.4)
	if id=="receipt":visitor.start(self)
	held=0.
	match id:
		"newmate","proof","girl":girl.feeling=.11
		"duty","erase","looseleaf","soda","caps","ride","study","snack","podium":girl.feeling=.51
		"drawer","orange","book","camera":girl.feeling=.274
		"door","findname":girl.feeling=-.34
		"return","tin":girl.feeling=-.94
		"exhibit","stapler","goodbye":girl.feeling=.046
	if id in ["door","window","return","father"]:dad.feeling=-.416 if id!="father" else -.091
	if id=="home" and not read.has("doorstep"):ui.tip(room.landing.HINT,6.9)
	if id=="raincheck" and june.running:
		drizzle.yard.pin(self,june.root)
		ui.tip("门旁的红伞还靠着墙。",5.2)
	if id=="lastdesk" and not read.has("recent_to"):ui.tip("王杰还等着照片。   F   举起相机",7.5)
	if id=="receipt" and not heard: ui.tape_choice=true
	if id=="receipt" and heard: snd.fx("knock",-6,.82,spots["receipt"][0])
	if id=="door":
		dad.show()
		dad.stand(true)
		dad.position=Vector3(4.31,0,-4.14)
		dad.rotation.y=-1.18
		dad.following=true
	ui.turning=false
	idle=0.
	update_target()
	if write: saves.save(self)

func cue(cmd):
	if cmd.begins_with("porter_"):return porter.event(self,cmd.trim_prefix("porter_"))
	if cmd.begins_with("lane_"):return ui.home.story.event(self,cmd.trim_prefix("lane_"))
	if cmd in ["shop_day","shop_later","clock_day","clock_back","rain_day","coach_morning","coach_post"]:
		transition(cmd)
		return true
	if cmd.begins_with("lab_") and cmd!="lab_day":return lab.event(self,cmd)
	if cmd.begins_with("coach_"):return station.event(self,cmd)
	if cmd.begins_with("rain_"):return drizzle.event(self,cmd)
	if cmd.begins_with("clock_"):return clocks.event(self,cmd)
	if cmd.begins_with("shop_"):return market.event(self,cmd)
	if cmd in ["grid_paper","paw_name","paw_chit","cat_bend","cat_back"]:return magazine.event(self,cmd)
	if cmd=="glass_show":
		projector.game.start(self,projector.rig)
		return true
	if cmd=="route_form":
		route_form.begin(self)
		return true
	if cmd.begins_with("feast_") and cmd!="feast_day":return reunion.event(self,cmd.trim_prefix("feast_"))
	if cmd in ["yard_day","yard_back","yard_dark","feast_day"]:transition(cmd);return true
	if cmd.begins_with("yard_"):return yard.event(self,cmd.trim_prefix("yard_"))
	if cmd.begins_with("eve_") and cmd!="eve_day":return eve.event(self,cmd)
	if cmd in ["pass_rag","grow_forms","come_back","stand_again","chalk_echo"]:return june.event(self,cmd)
	if cmd in ["dub_keys","dub_trial","dub_echo","dub_listen"]:return booth.event(self,cmd)
	if cmd in ["batch_day","loft_day"]:
		transition(cmd)
		return true
	if cmd.begins_with("syrup_"):return peach.event(self,cmd.trim_prefix("syrup_"))
	if cmd.begins_with("sample_"):return studio.event(self,cmd.trim_prefix("sample_"))
	if cmd.begins_with("batch_"):return batch.event(self,cmd.trim_prefix("batch_"))
	if cmd.begins_with("loft_"):return loft.event(self,cmd.trim_prefix("loft_"))
	if cmd in ["bean_day","bean_back","creek_day","creek_back","town_day","town_cart","town_low","town_now","field_day","after_field","fair_day"]:transition(cmd);return true
	if cmd.begins_with("fair_"):return fair.event(self,cmd.trim_prefix("fair_"))
	if cmd.begins_with("field_"):return field.event(self,cmd.trim_prefix("field_"))
	if cmd.begins_with("south_"):return town.south.event(self,cmd.trim_prefix("south_"))
	if cmd.begins_with("bean_"):return beans.event(self,cmd.trim_prefix("bean_"))
	if cmd.begins_with("creek_"):return creek.event(self,cmd.trim_prefix("creek_"))
	if cmd.begins_with("town_"):return town.event(self,cmd.trim_prefix("town_"))
	if cmd.begins_with("shade_"):return late_summer.event(self,cmd.trim_prefix("shade_"))
	if cmd.begins_with("parcel_"):return parcels.event(self,cmd.trim_prefix("parcel_"))
	if cmd.begins_with("husk_"):return supper.event(self,cmd.trim_prefix("husk_"))
	if cmd.begins_with("mill_"):return mill.event(self,cmd.trim_prefix("mill_"))
	if cmd.begins_with("tile_"):return pantry.event(self,cmd.trim_prefix("tile_"))
	if cmd.begins_with("grove_"):return orchard.event(self,cmd.trim_prefix("grove_"))
	if cmd.begins_with("patch_"):return garden.event(self,cmd.trim_prefix("patch_"))
	if cmd.begins_with("north_"):return north.event(self,cmd.trim_prefix("north_"))
	match cmd:
		"watch_glass","look_sheet":return sunny.event(self,cmd)
		"leaf_begin":
			folio.game.begin(self)
			return true
		"count_board":
			visitor.show_board(self)
			return true
		"count_step":visitor.hear_step(self)
		"also_here":visitor.next_value(self,9)
		"on_scale":
			resale.scales.begin(self)
			return true
		"answer_group":timeline=afterphoto.echo(self)+timeline
		"put_back":notices.restore(self)
		"latch":room.landing.turn(self,false)
		"punch_meal","lift_meal","settle_meal","food_back","flip_meal_card":return meal.event(self,cmd)
		"lift306","warm306","film306","glass306","wait306","ding306","leave306","ticket306","desk306":return dorm.event(self,cmd)
		"throw","outcome":return pe.event(self,cmd)
		"senior_day","again_day","breakfast_day","dorm_day","stand_day","village_day","july_day","dub_day","june_day","eve_day":
			transition(cmd)
			return true
		"on_bag","bag_taken","at_machine","reject","window_sound","at_glass","signal","glass_answer","back_window","return_card","night_exit":
			return night.event(self,cmd)
		"counter","cut_to_table","bench","lid_view","flick","leave_cap","cassette","turn_over","child_bag","small_foot","listen_line","reply","call_child","down_the_hill","under_desk":
			return park.event(self,cmd)
		"sit_exam","exercise","few": return morning.event(self,cmd)
		"play_window","request_stop","open_bus","step_out": return last_bus.event(self,cmd)
		"show_slip","name_missing","pocket","dial","pickup","receiver_down","hang_up","signed","rewrite","rice","remember_call":
			return report.event(self,cmd)
		"dismissal","staff_day":
			transition(cmd)
			return true
		"praise": praised=true
		"broadcast":
			room.stub.hide()
			room.call_names(snd)
			room.face_cards(player.position)
			ui.lens.set_shader_parameter("fright",.68)
			snd.fx("bell",-10,.82)
		"splice":
			timeline=Memory.splice(praised)+timeline
			snd.fx("tick",-9,.5)
		"reverse":
			ui.lens.set_shader_parameter("fright",.30)
			room.tape_light.show()
			snd.fx("rewind",-4,.85,spots["rewind"][0])
			snd.fx("knock",-4,.67,spots["rewind"][0])
		"spindle":
			touch.open(self,"tape")
			return true
		"wipe","faint","seen","old_study","unpin","close_seat","staple","one_more","pass_sketch","read_corner","both_names","surname_row","finish_names","last_period","last_bell":
			return spring.event(self,cmd)
		"playback":
			heard=true
			room.called=false
			for row in room.roll_cards: row.hide()
			snd.fx("rewind",-8)
			ui.lens.set_shader_parameter("fright",.06)
			room.env.fog_light_color=Color("947d6d")
			room.env.ambient_light_color=Color("e7cba6")
			room.env.ambient_light_energy=.48
		"testify":
			timeline=story["witness" if heard else "deny"]+timeline
		"pencil":
			snd.fx("paper",-13,.88)
			hold_view(Vector3(-2.08,0,-.414),room.stub.global_position,37.)
		"two_rows":spring.rows.hear(self)
		"put_pencil":spring.rows.put_away(self)
		"afterword":
			timeline=Memory.afterword(heard,truth)+timeline
		"clean":
			room.orange.hide()
			snd.fx("paper")
		"mist","revisit":
			mist.enter(cmd=="revisit")
			return true
		"paper": snd.fx("paper")
		"page0","page1","page2":
			ui.turning=cmd!="page0"
			return notebook.open(self,int(cmd.right(1)))
		"take":
			notebook.close(self)
			ui.turning=false
			room.book.visible=false
			girl.hold_item = ""
			snd.fx("paper")
		"stash":
			room.book.position=Vector3(-2.77,.722,.15)
			room.book.visible=true
			snd.fx("paper")
		"peel":
			room.arrange_fruit(true,true)
			hold_view(Vector3(-3.37,0,1.122),Vector3(-3.74,.876,1.547),28.)
			snd.fx("paper",-8,.81)
		"focus":
			focusing=true
			place(Vector3(-.1,0,-3.19),Vector3(-2.78,1.16,.58))
		"release": focusing=false
		"key": snd.fx("key",-5,1.0,Vector3(4.4,1,-4))
		"join":
			play_lines("join")
			return true
		_:
			return late_cue(cmd)
	return false

var truth=false
var pulse=0.0
var wish=0
var yard_row=-1
var memory_mode=true
var bob=true
var sens=1.0
var held=0.
var dad_collider

func setup_late():
	room.expand()
	room.dress()
	room.assembly()
	dad_collider=room.solid(31.27,.9,-3.72,.6,1.8,.54)

func ambience(dt):
	if not late: return
	held+=dt
	if phase in ["player","satchel","answer"]: park.ambient(self,dt)
	if phase=="findname":
		term.echo_time+=dt
		if term.echo_time>=3.2:
			term.echo_time=0.
			term.event(self,"knock_twice")
	if phase in ["roll","receipt"]:
		room.face_cards(player.position if visitor.placed=="" else visitor.chair.position)
		var row=clampi(int((9.06-player.position.z)/1.64),0,10)
		if row>yard_row:
			yard_row=row
			var pitch=1.16-row*.042
			var at=Vector3(60+(-1 if row%2 else 1)*2.34,.59,8.14-row*1.64)
			snd.fx("chair",-10,pitch,at)
			if row in [3,7,10]: snd.fx("knock",-8,pitch,Vector3(60,1,-14.5))
		room.env.fog_density=lerpf(.032,.047,clampf((player.position.z+10.)/20.,0.,1.))
	if phase in ["four","five","home"]:
		var mix_amount=clampf((player.position.z-2.)/6.,0.,1.)
		room.env.ambient_light_color=Color("9aafd0").lerp(Color("b8b8a0"),mix_amount)
		room.env.ambient_light_energy=.33-.091*mix_amount
		room.env.fog_light_color=Color("566681").lerp(Color("716959"),mix_amount)
		room.env.fog_density=.015+mix_amount*.018
		ui.lens.set_shader_parameter("cold",.66-.56*mix_amount)
		pulse+=dt
		var tension=clampf((player.position.z-1.)/15.,0.,1.)
		ui.lens.set_shader_parameter("fright",tension*.74)
		snd.hum.volume_db=-29.+tension*9.
		room.landing.light(self,dt)
		if pulse>5:
			snd.fx("key",-10,.91,spots[phase][0])
			pulse=0
	if phase in ["window","return","father","roll","monday"] and held>=3. and held-dt<3.:
		snd.fx("key" if phase=="father" else "chair",-10,.84,spots[phase][0])

func dusk():
	late=true
	room.specks.hide()
	room.glass.set_shader_parameter("dusk",1.)
	mist.material_override.set_shader_parameter("haze",Color("8297aa"))
	ui.lens.set_shader_parameter("cold",.66)
	room.env.background_color=Color("405370")
	room.env.fog_light_color=Color("566681")
	room.env.fog_density=.015
	room.env.ambient_light_color=Color("9aafd0")
	room.env.ambient_light_energy=.33
	room.sun.light_color=Color("709cff")
	room.sun.light_energy=.25
	room.light_mat.albedo_color=Color("edf9ff")
	room.clock_hand.rotation.z=-2.95
	room.hour_hand.rotation.z=.52
	for l in room.tubes:
		l.light_color=Color("d4eaff")
		l.light_energy=1.16
	snd.hum.volume_db=-31.
	snd.air.volume_db=-24.

func hold_view(at,look,fov=37):
	focusing=true
	place(at,look)
	eye.fov=fov

func late_cue(cmd):
	match cmd:
		"meeting","cut","yard","alone","outside","leave","end","chair","frost","new_day":
			transition(cmd)
			return true
		"form":
			visitor.end()
			ui.form=true
			ui.reply.form_time=0.
			ui.written=""
			hold_view(Vector3(60,0,-9.009),Vector3(60,1.016,-10.24))
			snd.fx("paper")
		"wish1","wish2":
			wish=1 if cmd=="wish1" else 2
			ui.written="听我把一句话说完。" if wish==1 else "进我屋之前，先敲敲门。"
			ui.reply.signed_time=0.
			snd.fx("paper",-8,.72)
		"recall":
			if wish==1:
				timeline.push_front("父亲|……行。你说完，我再说。")
				timeline.push_front("远然|这回能不能让我把话说完？")
			elif wish==2:
				timeline.push_front("父亲|……知道了。你屋那锁，我也给你修修。")
				timeline.push_front("远然|爸，你以后进我屋，先敲下门行吗？")
		"watch":
			if phase=="window":
				var z=spots[phase][0].z
				hold_view(Vector3(4.54,0,z-.98),Vector3(-2.78,1.26,z+.12))
				dad.watch()
			else: room.flats.observe(self,phase)
		"phone_echo": room.flats.ring(self)
		"room_out": room.flats.dark(self)
		"rustle":
			room.book.position=Vector3(-2.76,.879,.146)
			room.book.rotation.x=-.36
			snd.fx("paper",-5,.89)
		"listen","echo","doornoise":
			focusing=false
			var dest=spots[pending][0]
			snd.fx("door" if cmd=="doornoise" else "key",-6,.87,dest)
			if cmd=="listen":
				for n in room.parents: n.hide()
				for n in room.copies: n.show()
		"knocks":
			snd.fx("knock",-5,.7)
			snd.fx("key",-9,.58)
		"accuse":
			girl.feeling=-.89
			dad.feeling=-.63
			hold_view(Vector3(5.98,0,-3.48),Vector3(4.14,1.45,-3.78))
			girl.show()
			girl.stand(true)
			girl.position=Vector3(3.64,0,-2.92)
			girl.update_contact()
			girl.rotation.y=1.6
			girl.following=false
			room.book.show()
			room.book.position=Vector3(4.59,1.24,-4.08)
			room.book.rotation=Vector3(1.1,.8,0)
			dad.lift=.9
		"silence":
			snd.fx("paper",-5,.71)
			room.book.hide()
			dad.lift=0
		"face":
			hold_view(Vector3(-1.50,0,-.57),Vector3(-2.07,.932,.277),43)
			ui.offering=true
			offer_tin()
		"receive":
			receive_tin()
			return true
		"give":
			girl.feeling=-.496
			snd.fx("chair",-12,1.43)
			girl.following=false
		"truth": truth=true
		"separate","potato","wake":
			if cmd=="potato" and dad.rig:
				dad.feeling=.42 if truth else .241
				dad.offering=true
				dad.gift.show()
				snd.fx("paper",-12,.84)
			play_lines(cmd)
			return true
		"walk": snow.start(self,false)
		"weld","cushion","tie","inspect","again": return snow.event(self,cmd)
		"downhill_day","palace_day","enter_lesson_day","back_foyer_day","uphill_day":
			transition(cmd)
			return true
		"pose","spokes","at_board","draw","after_drawing","show_study","bell_reply","sign_study":
			return saturday.event(self,cmd)
		_: return term.event(self,cmd)
	return false

func offer_tin():
	locked=true
	var t=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.set_trans(Tween.TRANS_SINE)
	t.tween_property(room.tin,"position",Vector3(-2.043,.836,.087),.035 if testing else .78)
	snd.fx("slide",-9)
	await t.finished
	locked=false

func receive_tin():
	locked=true
	ui.offering=false
	girl.hold_item=""
	var t=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.set_trans(Tween.TRANS_SINE)
	# Lift clear of the desk before drawing the box towards the camera.
	t.tween_interval(.02 if testing else .18)
	t.tween_property(room.tin,"position",Vector3(-1.94,1.015,-.014),.02 if testing else .32)
	t.parallel().tween_property(room.tin,"rotation",Vector3(.26,-.26,.09),.02 if testing else .32)
	t.tween_property(room.tin,"position",eye.to_global(Vector3(.11,-.31,-.34)),.02 if testing else .43)
	t.parallel().tween_property(eye,"rotation:x",atan2(1.125-1.58,Vector2(.6,1.11).length()),.02 if testing else .43)
	t.parallel().tween_property(eye,"fov",37.,.02 if testing else .43)
	t.tween_callback(func(): snd.fx("tin",-12))
	await t.finished
	room.tin.hide()
	locked=false
	advance()

func transition(id):
	locked=true
	ui.dot=false
	var echo=id in ["newmate_day","adult_day"]
	var seconds=.015 if testing else (.99 if id=="end" else (.61 if echo else .41))
	var anim=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	anim.tween_property(ui,"fade",1.,seconds)
	await anim.finished
	stage_scene(id)
	if id=="end": return
	var date=preload("res://scripts/chapters/seasons.gd").caption(id)
	if not date.is_empty():
		ui.date_card=date
		ui.date_time=4.28
	if not testing: await get_tree().create_timer(.32,false).timeout
	if id not in ["town_low","town_now"]:eye.fov=66
	anim=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	if echo:anim.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	anim.tween_property(ui,"fade",0.,seconds * (1.57 if echo and not testing else 1.))
	await anim.finished
	ui.dot=true
	locked=false
	advance()

func stage_scene(id):
	if id in ["yard_day","spring_day"]:spring.rows.leave(self)
	focusing=false
	match id:
		"pavilion_day","seek_day": park.enter(self,id=="seek_day")
		"lab_day":lab.enter(self,"terminal")
		"dawn_day":
			lab.leave(self)
			morning.scene(self)
		"breakfast_day":meal.enter(self)
		"clock_day":clocks.enter(self)
		"clock_back":clocks.leave(self)
		"shop_day","shop_later":market.enter(self,id=="shop_later")
		"july_day":
			eve.leave(self)
			market.leave(self)
			north.july(self)
		"village_day":north.enter(self,"village")
		"shade_dark":late_summer.land.arrive(self)
		"shade_day":late_summer.land.clear(self)
		"bean_day","bean_back":beans.scene(self,id=="bean_day")
		"creek_day","creek_back":creek.scene(self,id=="creek_day")
		"town_low":town.flags.land.enter(self)
		"town_now":town.flags.land.leave(self)
		"town_cart":town.ride.road.load_up(self)
		"field_day":
			town.leave(self)
			field.enter(self)
		"parcel_out","parcel_in":parcels.scene(self,id=="parcel_out")
		"after_field":
			field.leave(self)
			north.enter(self,"homebus")
		"fair_day":
			north.leave(self)
			fair.enter(self)
		"town_day":
			fair.leave(self)
			north.leave(self)
			town.enter(self)
		"dub_day":booth.enter(self)
		"june_day":june.enter(self,"blackrag")
		"rain_day":drizzle.enter(self)
		"coach_morning":station.enter(self,"sendoff")
		"coach_post":station.enter(self,"mailbox")
		"yard_day","yard_back":eve.enter(self,"northyard")
		"yard_dark":eve.enter(self,"yardmeal")
		"feast_day":eve.enter(self,"midnight")
		"eve_day":eve.enter(self,"snowcut")
		"dorm_day":
			fair.leave(self)
			field.leave(self)
			town.leave(self)
			north.leave(self)
			dorm.enter(self)
		"blink_day":sunny.enter(self)
		"batch_day":batch.land.enter(self)
		"loft_day":
			batch.land.leave(self)
			loft.land.enter(self)
		"stand_day":
			loft.land.leave(self)
			pe.enter(self)
		"senior_day","again_day":
			pe.leave(self)
			night.enter(self,"bags" if id=="senior_day" else "walkout")
		"newmate_day","duty_day","exam_day","saturday_day","winter_day","photo_day","adult_day":
			if id=="exam_day":
				meal.leave(self)
				morning.dispose(self)
			if id=="photo_day":night.leave(self)
			if id=="adult_day":
				june.leave(self)
				drizzle.leave(self)
				station.leave(self)
			if id=="duty_day":sunny.leave(self)
			var chapter={"newmate_day":"newmate","duty_day":"duty","exam_day":"rank","saturday_day":"ride","winter_day":"girl","photo_day":"camera","adult_day":"lastdesk"}[id]
			spring.mark.hide()
			term.scene(self,chapter)
			# The school bell already started outside the gate. Let the first
			# sound inside be the scrape of a chair. At the return, only air.
			if chapter=="newmate":snd.fx("chair",-19,.965,Vector3(-2.47,.58,.13))
			elif chapter!="lastdesk":snd.fx("bell" if chapter in ["rank","camera"] else "note",-17,.92)
		"downhill_day","palace_day","enter_lesson_day","back_foyer_day","uphill_day":
			saturday.enter(self,id)
		"later":
			booth.exit(self)
			saturday.exit_road(self)
			term.scene(self,"ride")
			ui.date_time=0.
			term.motor.light_color=Color("ffc084")
			term.motor.light_energy=.69
			term.keylight.show()
			girl.position=Vector3(101.73,0,-.62)
			girl.rotation.y=.66
			girl.update_contact()
			place(Vector3(102.5,0,1.18),Vector3(102.61,1.34,-1.07))
			snd.fx("paper",-12)
		"frost":
			room.arrange_fruit(true)
			girl.position=Vector3(-3.47,0,2.63)
			girl.rotation.y=2.72
			girl.stand(true)
			room.window_fill=room.lamp(-2.94,1.86,2.16,.42,"ffe7c9",1.4)
			mist.bicycle()
			mist.show()
			place(Vector3(-2.42,0,.96),Vector3(-3.77,1.51,2.09))
			snd.fx("note",-16,1.19,mist.position)
		"chair":
			snd.fx("chair")
			if is_instance_valid(room.window_fill):room.window_fill.queue_free()
			girl.position=Vector3(-2.78,0,.575)
			girl.rotation.y=PI
			girl.stand(false)
		"porter_day":
			stage_scene("meeting")
			porter.land.enter(self)
		"porter_back":
			porter.land.leave(self)
			stage_scene("cut")
		"meeting":
			room.flats.meeting(room)
			room.landing.clear_hall(self)
			dusk()
			girl.hide()
			dad.stand(false)
			dad.position=Vector3(-2.78,0,.575)
			dad.rotation.y=PI
			dad.following=false
			dad.show()
			for n in room.parents: n.show()
			place(Vector3(5.4,0,-3.96),Vector3(4.12,1.46,.53))
			snd.fx("chair",-13,.77)
		"yard":
			park.exit(self)
			ui.date_card="第七排"
			ui.date_time=4.
			dad.hide()
			room.toggle_yard(true)
			place(Vector3(60,0,10.9),Vector3(60,4.28,-14.78))
			room.env.ambient_light_color=Color("8894d2")
			room.env.ambient_light_energy=.39
			room.env.background_color=Color("6873a2")
			room.env.fog_light_color=Color("414666")
			ui.lens.set_shader_parameter("cold",.72)
			room.env.fog_density=.047
			snd.hum.volume_db=-37
			snd.air.volume_db=-11
			ui.lens.set_shader_parameter("fright",.30)
			snd.fx("chair",-8,.58,Vector3(62,1,6))
		"cut":
			ui.form=false
			room.toggle_yard(false)
			room.landing.clear_hall(self)
			dusk()
			snd.fx("door",-7)
			for n in room.copies: n.hide()
			for l in room.hallway_light: l.light_energy=.93
			snd.hum.volume_db=-33
			room.book.hide()
			ui.lens.set_shader_parameter("fright",0.)
			place(Vector3(5.48,0,3.73),Vector3(4.24,1.53,-3.98))
			dad.show()
			dad.stand(true)
			dad.lift=0
			dad.position=Vector3(4.26,0,-4.23)
			dad.rotation.y=.8
		"alone":
			girl.feeling=-.89
			room.flats.rooms.hide()
			dad.hide()
			girl.hold_item="tin"
			girl.stand(false)
			girl.following=true
			girl.position=Vector3(-2.1,0,.575)
			girl.rotation.y=PI
			room.tin.show()
			room.barrier.set_deferred("disabled",true)
			room.hall_end.set_deferred("disabled",false)
			place(Vector3(3.19,0,-3.64),Vector3(-2.1,1.02,.54))
			room.tubes[0].light_energy=.24
			snd.fx("chair",-15,.78)
		"leave":
			girl.hide()
			snd.fx("door",-19,.96,Vector3(4,1,-4))
			snd.fx("pipe",-19,.78,Vector3(-3.73,1,1.6))
			room.tubes[1].light_energy=.51
		"outside":
			room.switch_gate(true)
			room.sun.light_energy=.13
			dad.show()
			dad.stand(true)
			dad.following=true
			snow.at_gate(self)
			room.env.ambient_light_energy=.48
			room.env.fog_density=.036
			room.env.background_color=Color("24344d")
			room.env.fog_light_color=Color("384368")
			room.flakes.show()
			room.flakes.emitting=true
			snd.air.volume_db=-9
			snd.hum.volume_db=-60
		"spring_day":
			eve.leave(self)
			spring.spring(self)
		"staff_day": report.enter(self)
		"dismissal": report.dismiss(self)
		"new_day":
			term.page_date("十二月","18","星期一","冬 日 来 信")
			ui.date_card=preload("res://scripts/chapters/seasons.gd").caption("new_day")
			ui.date_time=4.
			dad.hide()
			snow.rolling=false
			dad.handle=null
			dad.stride=0.
			room.switch_gate(false)
			room.morning()
			spring.rows.set_out(self)
			mist.hide()
			ui.lens.set_shader_parameter("cold",.18)
			ui.lens.set_shader_parameter("fright",0.)
			place(Vector3(1.21,0,-.42),Vector3(-2.1,1.08,.4))
			snd.fx("bell",-15,1.08)
			snd.air.volume_db=-33
			snd.hum.volume_db=-38
		"end":
			ui.epilogue=Memory.ending(heard,truth)
			ui.postscript=west.book.echo(self)
			ui.final=true
			ui.stack.collect(self)
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			snd.fx("note",-10,.75 if truth else .667)
			locked=false
			return

var closing=false
func shutdown():
	if closing:return
	closing=true
	# The score normally survives paused menus. During the audio drain its
	# next physics tick would interpret a stopped deck as a cue to play.
	set_physics_process(false)
	drop_preview()
	locked=true
	set_process_input(false)
	score.stop()
	for p in find_children("*","AudioStreamPlayer",true,false):p.stop()
	for p in find_children("*","AudioStreamPlayer3D",true,false):p.stop()
	await get_tree().create_timer(.12,true,false,true).timeout
	get_tree().quit()
