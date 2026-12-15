extends SceneTree
const Duster=preload("res://scripts/play/duster.gd")
const Here=preload("res://scripts/chapters/june.gd").Here
var g
var pen
func _initialize():call_deferred("run")
func tap(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=down
	g._input(e)
func place(x,z,id):
	g.place(Here+Vector3(x,0,z),g.spots[id][0])
	g.update_target()
	assert(g.active==id,"%s / %s"%[id,g.active])
func skip():
	while g.ui.caption!="":tap(KEY_E)
func mouse(x,y,down=-1):
	var p=Here+Duster.CENTER+Vector3((x-.5)*Duster.SIZE.x,(.5-y)*Duster.SIZE.y,.0)
	var e
	if down<0:e=InputEventMouseMotion.new()
	else:
		e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down==1
	e.position=g.eye.unproject_position(p)
	g._input(e)
func snap(name,count=11):
	for j in count:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.saves.restore(g,"blackrag")
	g.ui.date_time=0.
	var june=g.june
	pen=june.duster
	await snap("june_door")
	place(.045,-3.327,"blackrag")
	g.use()
	skip()
	assert(g.ui.game==pen)
	await snap("last_words")
	mouse(.064,.26,1)
	mouse(.408,.288)
	await snap("erasing",3)
	assert(pen.contact and not pen.wet[0]==0)
	tap(KEY_ESCAPE)
	assert(not pen.contact and paused)
	tap(KEY_ESCAPE)
	tap(KEY_BACKSPACE)
	assert(pen.wet[0]==0 and pen.left.size()==4)
	tap(KEY_C)
	skip()
	assert(g.phase=="blackrag" and not g.read.has("blackrag") and not g.ui.game)
	for j in 4:
		g.update_target()
		g.use()
		skip()
		assert(g.ui.game==pen)
		if j==0:
			mouse(.531,.399)
			tap(KEY_SPACE)
			tap(KEY_RIGHT)
			for k in 48:await physics_frame
			tap(KEY_RIGHT,false)
			tap(KEY_SPACE,false)
			assert(pen.wet[1]>346)
			tap(KEY_R)
			for i in [1,2,3]:
				var pt=pen.Face.TARGETS[i]
				mouse(pt.x-.181,pt.y-.073,1)
				mouse(pt.x+.181,pt.y-.073)
				mouse(pt.x-.181,pt.y+.057)
				mouse(pt.x+.181,pt.y+.057)
				mouse(pt.x+.181,pt.y+.057,0)
				await physics_frame
			await snap("carbon_manuscript")
		else:
			var p=pen.Face.TARGETS[j]
			mouse(p.x,p.y)
			tap(KEY_E)
			for k in 324:
				if pen.help.is_empty():break
				await physics_frame
		assert(pen.left==[j],"wanted %d, left %s wet %s"%[j,str(pen.left),str(pen.wet)])
		tap(KEY_E)
		skip()
		assert(g.read.slate_keep==j and g.phase=="raincheck" and june.family)
		if j==3:break
		for k in ["slate_keep","blackrag"]:g.read.erase(k)
		g.saves.restore(g,"blackrag")
		place(.093,-3.274,"blackrag")
	g.place(Here+Vector3(.67,0,-3.825),Here+Vector3(-.16,1.447,.24))
	g.ui.date_time=0.
	await snap("parents_answers",166)
	assert(june.notices[16][0].visible)
	for extra in [["june_drip",5.635,-2.058],["june_left",-3.023,-3.448],["june_rear",-.541,3.968],["june_books",-2.151,4.041],["june_cards",-2.027,-.325],["june_window",-2.032,.484]]:
		place(extra[1],extra[2],extra[0])
		await snap(extra[0])
		g.use()
		if extra[0]=="june_window":await snap("sit_again",96)
		skip()
	assert(not june.family and g.read.has("june_cards") and g.read.has("june_window"))
	g.place(Here+Vector3(.67,0,-3.825),Here+Vector3(-.16,1.447,.24))
	await snap("june_wait",117)
	for n in june.notices:assert(not n[0].visible)
	place(4.295,-2.48,"raincheck")
	g.use()
	skip()
	while g.locked:await physics_frame
	skip()
	assert(g.phase=="lastdesk" and not june.running)
	g.play_lines("lastglass")
	assert(g.timeline.has(june.RETURN[3]))
	print("WET_SLATE_PASS 4 letters, six desks, crossfade, recollection")
	await g.shutdown()
