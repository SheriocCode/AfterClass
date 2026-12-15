extends SceneTree
const Notes=preload("res://scripts/audio/tin_keys.gd")
var g
func _initialize():call_deferred("run")
func tap(n):
	var e=InputEventKey.new()
	e.keycode=n
	e.pressed=true
	g._input(e)
func click(p):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.position=p
	e.button_index=MOUSE_BUTTON_LEFT
	g._input(e)
func snap(name,n=14):
	for j in n:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.stage_scene("uphill_day")
	var r=g.saturday
	r.travelled=17.
	r.pace=3.
	r.pedal(g,1./60.)
	await snap("turn_at_barbers")
	tap(KEY_F)
	assert(r.to_shop)
	tap(KEY_F)
	assert(not r.to_shop)
	tap(KEY_E)
	tap(KEY_F)
	r.travelled=30.5
	while r.turn<3.:await physics_frame
	await snap("turn_in",2)
	while r.turn<8.:await physics_frame
	await snap("through_gate",2)
	while r.mounted or g.locked:await physics_frame
	await snap("turn_bell")
	while g.ui.caption!="":tap(KEY_E)
	var b=g.booth
	var p=b.keys
	assert(b.running and g.phase=="dub" and b.nodes.Ivory3.visible)
	var pos=b.HERE
	g.ui.date_time=0.
	await snap("backstreet")
	for item in [["dub_shelf",-.21,1.91],["dub_card",1.621,.886],["dub_film",1.565,.027],["dub_gate",1.,-.605]]:
		g.place(pos+Vector3(item[1],0,item[2]),g.spots[item[0]][0])
		await snap(item[0])
	g.place(pos+Vector3(1.53,0,-1.037),g.spots.dub_film[0])
	g.update_target()
	assert(g.active=="dub_film")
	g.use()
	while g.ui.caption!="":tap(KEY_E)
	var tv=b.trial
	assert(g.ui.game==tv and not g.eye.get_cull_mask_value(tv.GUEST))
	await snap("monitor_one",37)
	for j in 2:
		tap(KEY_SPACE)
		await snap("look_back_"+str(j),53)
		tap(KEY_RIGHT)
		await snap("extra_seat_"+str(j),59)
	assert(g.read.trial_row and tv.count==3)
	tap(KEY_E)
	while g.ui.caption!="":tap(KEY_E)
	g.place(pos+Vector3(.1,0,-.023),g.spots.dub[0])
	g.update_target()
	g.use()
	while g.ui.caption!="":tap(KEY_E)
	assert(g.ui.game==p)
	await snap("keys_call",62)
	tap(KEY_ESCAPE)
	var before=p.head.left
	await snap("keys_pause")
	assert(p.head.left==before)
	tap(KEY_ESCAPE)
	assert(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
	tap(KEY_C)
	tap(KEY_E)
	assert(g.phase=="dub" and not g.read.has("duet"))
	g.update_target()
	g.use()
	while g.ui.caption!="":tap(KEY_E)
	await snap("duet_start",238)
	for j in 8:
		var point=g.eye.unproject_position(pos+Vector3((j-3.5)*.052,1.0915,-1.187))
		assert(p.point(g,point)==Notes.SCALE[j])
		click(point)
		assert(p.answer[j]==Notes.SCALE[j])
		for i in 5:await physics_frame
	for j in 3:tap(KEY_BACKSPACE)
	click(g.eye.unproject_position(pos+Vector3(.052,1.1285,-1.294)))
	tap(KEY_SPACE)
	tap(KEY_K)
	assert(p.answer==[0,2,4,5,7,8,-1,12] and p.ready and Notes.valid({"duet":p.answer}))
	await snap("duet_take",199)
	tap(KEY_E)
	assert(g.ui.game==null and g.read.duet==[0,2,4,5,7,8,-1,12])
	while g.ui.caption!="":tap(KEY_E)
	g.update_target()
	assert(g.active=="dub")
	g.use()
	while g.ui.caption!="":tap(KEY_E)
	tap(KEY_TAB)
	tap(KEY_E)
	while g.ui.caption!="":tap(KEY_E)
	assert(g.phase=="dub_gate" and g.read.duet==Notes.ANSWER)
	g.play_lines("lastdesk")
	tap(KEY_E)
	assert(b.memory.tape==Notes.CALL+Notes.ANSWER)
	assert(not Notes.valid({"duet":[0]}) and not Notes.valid({"duet":[1,2,3,4,5,6,7,13]}))
	print("PIANO_PASS 13 keys, cancel, take, overdub, echo")
	await g.shutdown()
