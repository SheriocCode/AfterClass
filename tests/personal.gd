extends SceneTree
# Read a real checkpoint from three map modes without resuming the campaign.
const Game=preload("res://scripts/main.gd")
var PREFIX="user://afterclass06_test_map_clip_%s_%s_"%[OS.get_process_id(),Time.get_ticks_usec()]
var g
var u
var a
func _initialize():call_deferred("run")

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	current_scene._input(e)

func press(p):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=current_scene.ui.atlas.takeoff(current_scene.ui)*p
	e.pressed=true
	current_scene._input(e)

func frames(n=5):
	for j in n:await process_frame

func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 11:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	a=u.atlas

func run():
	spawn()
	g.saves.preview(g,"snowcut")
	u.side_trip=false
	u.history=[["奶奶","听，外头卖糖的来了。"]]
	g.read.underline=u.history[0].duplicate()
	g.read.eve_paper=[2,1,2,3,0,3,1,3,0]
	g.read.eve_petals=7
	g.read.pouch_packet=true
	g.read.snowcut=true
	g.saves.save(g)
	g.set_phase("nightline")
	g.saves.save(g)
	g.read.eve_message="call"
	g.set_phase("firelight")
	assert(g.saves.written==["snowcut","nightline","firelight"])
	var file=PREFIX+"nightline.dat"
	var digest=FileAccess.get_sha256(file)
	g.read.underline=["远然","等我一会儿。"]
	g.read.eve_paper=[1,0,0,0,0,0,0,0,0]
	g.read.eve_petals=1
	var start=g.player.transform
	key(KEY_G)
	assert(a.county.active and a.selected_id(u)=="firelight")
	key(KEY_UP)
	assert(a.selected_id(u)=="nightline")
	await snap("personal_town")
	key(KEY_R)
	await frames()
	var m=current_scene
	assert(m!=g and m.origin==g and m.ui.can_return and m.ui.side_trip and m.eve.running and m.phase=="nightline")
	assert(m.read.eve_petals==7 and m.eve.ringing and m.ui.history==u.history and not m.read.has("eve_message"))
	assert(m.read.pouch_packet and m.ui.replay.picked==u.history[0] and m.eve.paper.visible)
	await snap("personal_window")
	m.saves.prefix=PREFIX
	m.read.eve_paper[0]=0
	m.ui.history[0][1]="这行字只在选读里。"
	m.saves.save(m)
	m.saves.remember_walk(m)
	assert(FileAccess.get_sha256(file)==digest and u.history[0][1].begins_with("听") and g.read.eve_paper[0]==1)
	key(KEY_M)
	key(KEY_TAB)
	assert(m.ui.atlas.thread and m.ui.atlas.selected_id(m.ui)=="nightline","The portrait must keep the phone call under the pencil")
	key(KEY_LEFT)
	key(KEY_RIGHT)
	for j in 2:key(KEY_DOWN)
	assert(m.ui.atlas.selected_id(m.ui)=="nightline" and "nightline" in m.ui.atlas.saved)
	await snap("personal_people")
	press(a.REPLAY.get_center())
	await frames()
	assert(current_scene!=m and current_scene.origin==g and current_scene.phase=="nightline" and current_scene.read.eve_paper[0]==2)
	key(KEY_BACKSPACE)
	await frames()
	assert(current_scene==g and start.is_equal_approx(g.player.transform) and not paused and not g.locked and not u.side_trip)
	key(KEY_M)
	key(KEY_7)
	for i in a.nearest_stop(u,"snowcut"):key(KEY_DOWN)
	assert(a.selected_id(u)=="snowcut")
	await snap("personal_seven")
	key(KEY_E)
	await frames()
	assert(current_scene!=g and current_scene.phase=="snowcut" and not current_scene.read.has("pouch_packet"))
	key(KEY_BACKSPACE)
	await frames()
	assert(g.read.pouch_packet and FileAccess.get_sha256(file)==digest)
	g.free()
	await frames(3)
	spawn()
	g.saves.pages=[{"id":"nightline","time":1.}]
	g.saves.index=0
	key(KEY_G)
	assert(a.county.active and a.selected_id(u)=="nightline" and a.county.home==9)
	key(KEY_G)
	assert(a.selected_id(u)=="snowcut")
	key(KEY_G)
	assert(a.selected_id(u)=="nightline")
	key(KEY_R)
	await frames()
	assert(current_scene!=g and current_scene.origin==g and current_scene.phase=="nightline")
	key(KEY_BACKSPACE)
	await frames()
	assert(current_scene==g and u.title and not paused and not u.album)
	var f=FileAccess.open(file,FileAccess.WRITE)
	f.store_8(7)
	f.close()
	key(KEY_G)
	assert(a.selected_id(u)=="nightline")
	key(KEY_R)
	await frames()
	assert(current_scene!=g and current_scene.ui.hint.contains("备份") and FileAccess.get_file_as_bytes(file).size()==1)
	key(KEY_BACKSPACE)
	await frames()
	assert(g==current_scene and u.title)
	print("MAP_CLIP_PASS title 3 modes, 2 cut patterns, history and safe fallback")
	await g.shutdown()
