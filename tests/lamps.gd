extends SceneTree
const Game=preload("res://scripts/main.gd")
const Glow=preload("res://scripts/chapters/small_light.gd")
const Rule=Glow.Rule
const PREFIX="user://afterclass06_test_illuminate_"
var g
var u
var day
var table
var hardware=DisplayServer.get_name()!="headless"

func _initialize():call_deferred("test")

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	day=g.projector
	table=day.game

func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	g._input(e)

func mouse(point,down=true):
	var e=InputEventMouseButton.new()
	e.position=point
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g._input(e)

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/lantern_"+tag+".png")==OK)

func aim(id,pos):
	g.place(pos,g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Aim "+id+": "+str(g.active))

func tap(k):
	key(k)
	key(k,false)

func talk():
	for j in 74:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		tap(KEY_E)
	assert(false,"Unending dialogue")

func skip(n):
	for j in n:await physics_frame

func rules():
	var total=0
	var routes=0
	for j in 3:
		var found=[]
		for bits in Rule.count(j):
			total+=1
			var light=Rule.ray(j,bits)
			assert(light.path.size()<=2+4*Rule.OBJECTS[j].size() and not light.closed)
			if light.end>=0 and not light.end in found:found.append(light.end)
			for goal in Rule.END[j].size():
				var now=bits
				for i in 9:
					if Rule.ray(j,now).end==goal:break
					var move=Rule.help(j,now,goal)
					assert(move>=0 and move<Rule.OBJECTS[j].size()+int(j==2))
					now=Rule.turn(now,move)
				assert(Rule.ray(j,now).end==goal)
				routes+=1
		assert(found.size()==Rule.END[j].size())
	for marks in [null,0,[],{},["1",0,0],[true,1,1],[0,12,-1],[0,12,64],[0,12,26],[1,12,24]]:
		assert(Rule.picked({"glass_path":marks})==-1)
	assert(Rule.picked({})==-1)
	print("GLASS_SOLVER ",total," layouts, ",routes," solutions")

func wait_beam():
	for k in 240:
		if table.settled:return
		await physics_frame
	assert(false,"Beam did not settle")

func pick(i):
	var q=Rule.xy(Rule.OBJECTS[table.page][i])
	var glass=day.rig
	var p=glass.image(g,q)
	assert(p.x>=0 and p.y>=0 and p.x<u.size.x and p.y<u.size.y)
	assert(glass.point(g,p).distance_to(q)<.05)
	var old=table.bits
	mouse(p)
	mouse(p,false)
	assert(table.bits==Rule.turn(old,i))

func begin():
	assert("lantern" in g.offered())
	aim("lantern",Vector3(1.31,.0,-1.829))
	tap(KEY_E)
	await talk()
	assert(u.game==table and day.rig.lamp_on)
	await wait_beam()

func cover(photograph):
	await begin()
	assert(table.path.end==-1 and table.undo.is_empty())
	if photograph:await snap("first")
	pick(0)
	await wait_beam()
	assert(table.path.end==0)
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_Z)
	assert(table.bits==0)
	tap(KEY_ESCAPE)
	assert(not paused)
	tap(KEY_E)
	assert(table.page==1)
	tap(KEY_3)
	tap(KEY_Z)
	assert(table.bits==Rule.OPEN[1])
	tap(KEY_H)
	tap(KEY_H)
	await wait_beam()
	assert(table.path.end==0)
	if photograph:await snap("stairs")
	tap(KEY_E)
	await skip(88)
	assert(table.accuse>1. and not table.pulled)
	if photograph:await snap("cover")

func reopen():
	g.free()
	await frames(2)
	spawn()
	g.saves.preview(g,"podium")
	u.side_trip=false

func one(n):
	await cover(n==0)
	if n==0:
		var from=day.rig.image(g,Vector2(916,280))
		mouse(from)
		var e=InputEventMouseMotion.new()
		e.position=from-Vector2(72,0)
		g._input(e)
		assert(table.dragging and table.lift>0.)
		tap(KEY_ESCAPE)
		tap(KEY_ESCAPE)
		assert(not table.dragging and table.lift==.0)
		mouse(from)
		e.position=day.rig.image(g,Vector2(118,287))
		g._input(e)
		assert(table.pulled)
		mouse(e.position,false)
	else:tap(KEY_F)
	await skip(30)
	assert(table.page==2 and table.accuse<.0)
	if n==0 and hardware:
		for s in [Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)]:
			root.size=s
			await frames(16)
			for i in 5:
				pick(i)
				tap(KEY_Z)
				assert(table.bits==Rule.OPEN[2])
			await wait_beam()
			await snap("size"+str(s.x))
	if n==0:tap(KEY_2)
	else:
		tap(KEY_1)
		tap(KEY_3)
		if n==1:
			tap(KEY_4)
			tap(KEY_5)
		else:
			mouse(day.rig.image(g,table.Ink.TAB.get_center()))
			assert(Rule.chip(2,table.bits))
	await wait_beam()
	assert(table.path.end==n)
	await snap("landing"+str(n))
	if n==0:mouse(day.rig.image(g,Rule.xy(Rule.END[2][n])))
	else:tap(KEY_E)
	assert(table.finish==n)
	tap(KEY_X)
	await skip(68)
	assert(u.game==null and not day.rig.lamp_on)
	await talk()
	assert(g.phase=="podium" and "lantern" not in g.offered())
	var saved=g.saves.read_page("podium")
	assert(not saved.is_empty() and Rule.picked(saved.read)==n)
	assert(saved.read.glass_path==g.read.glass_path)
	g.free()
	await frames(3)
	spawn()
	g.saves.restore_data(g,saved,true)
	assert(g.phase=="podium" and "lantern" not in g.offered())
	assert(not day.rig.bulb.visible and not day.rig.note.visible and not day.rig.cloth.visible)
	tap(KEY_B)
	var journal=u.journal
	assert(journal.opened and journal.entries[journal.cursor][5]=="lamp")
	tap(KEY_R)
	await skip(81)
	assert(journal.lamp_page.t>0.)
	if n==1:await snap("remember")
	await skip(268)
	if n==1:await snap("memory")
	tap(KEY_R)
	assert(journal.lamp_page.t<0.)
	tap(KEY_F)
	await skip(22)
	assert(journal.folded_back)
	if n==1:await snap("writing")
	tap(KEY_B)
	assert(not paused)
	aim("podium",Vector3(-1.24,.0,-3.73))
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_E)
	await talk()
	assert(g.phase=="door" and "lantern" not in g.offered())
	for k in ["window","return","may_first","window_today"]:
		g.timeline=g.story[k].duplicate(true)
		day.recall(g,k)
		assert(g.timeline.has({"window":"远然|爸伸进我的抽屉。","return":Glow.MEETING[n][0],"may_first":Glow.IN_MAY[n][0],"window_today":Glow.IN_JUNE[n][0]}[k]))

func test():
	rules()
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"podium")
	u.side_trip=false
	assert(day.rig.node.is_visible_in_tree() and day.rig.note.visible)
	aim("lantern",Vector3(1.23,.0,-1.936))
	await frames(19)
	await snap("front")
	tap(KEY_N)
	await frames(17)
	await snap("near")
	tap(KEY_ESCAPE)
	await begin()
	tap(KEY_X)
	await talk()
	assert(g.phase=="podium" and not g.read.has("lantern") and not g.read.has("glass_path"))
	assert(day.rig.note.visible and "lantern" in g.offered() and not g.focusing)
	await cover(false)
	tap(KEY_X)
	await talk()
	assert("lantern" in g.offered() and not day.rig.cloth.visible)
	for j in 3:
		await one(j)
		if j<2:await reopen()
	print("GLASS_PASS 82 layouts, three lanterns, options, withdrawal, pause, callbacks, restored")
	await g.shutdown()
