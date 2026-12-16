extends SceneTree
const Game=preload("res://scripts/main.gd")
const Rule=preload("res://scripts/play/grid_fish.gd")
const PREFIX="user://afterclass06_test_fish_"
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
	day=g.magazine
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
	assert(root.get_texture().get_image().save_png("res://.test/cat_"+tag+".png")==OK)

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

const SOLVE=[[1,15,2,4,14,3,8],[1,2,3],[1,15,2,4,3,8]]
func idle():
	for i in 708:
		if table.writing<0 and (table.rules.used==Rule.ALL or not table.rules.turn):return
		await physics_frame
	assert(false,"Ink jam")

func finger(p,delta):
	var e=InputEventMouseMotion.new()
	e.position=p
	e.relative=delta
	g._input(e)

func mouse_edge(n,drag):
	var board=table.rig
	var ends=Rule.dots(n)
	if drag:
		var a=board.image(g,table.Leaf.pt(ends[0]))
		var b=board.image(g,table.Leaf.pt(ends[1]))
		mouse(a)
		assert(table.anchor==ends[0])
		finger(b,b-a)
		mouse(b,false)
	else:
		var p=board.image(g,table.Leaf.centre(n))
		mouse(p)
		mouse(p,false)
	assert(table.writing==n)

func reach(id):
	match id:
		"duty":aim("duty",Vector3(1.15,.0,3.39))
		"calico":aim("calico",Vector3(684.064,.0,-1.283))
		"porchcat":aim("porchcat",Vector3(149.274,.0,2.619))
	tap(KEY_E)
	await talk()

func play(n):
	g.saves.preview(g,"duty")
	u.side_trip=false
	await reach("duty")
	assert(u.options.size()==2)
	if n==Rule.PAW:tap(KEY_DOWN)
	tap(KEY_E)
	await talk()
	if n!=Rule.PAW:
		assert(table==u.game and table.rules.order.is_empty())
		if not n:
			await snap("paper")
			tap(KEY_F)
			assert(table.rules.opening==1)
			await idle()
			assert(table.rules.order.size()>=1)
			for k in 5:tap(KEY_F)
			assert(table.rules.opening==0 and table.rules.layout==0)
			tap(KEY_H)
			assert(table.focus==table.help and table.rules.available(table.focus))
			tap(KEY_SPACE)
			await skip(8)
			await snap("tip")
			tap(KEY_ESCAPE)
			assert(paused)
			tap(KEY_X)
			assert(table==u.game)
			tap(KEY_ESCAPE)
			tap(KEY_Z)
			assert(table.rules.order.is_empty())
			mouse_edge(1,true)
			await idle()
			assert(table.rules.order.size()>1)
			tap(KEY_Z)
			assert(table.rules.order.is_empty())
		var step=0
		for i in SOLVE[n]:
			assert(table.rules.available(i))
			if n==1:
				for t in 18:
					if table.focus==i:break
					tap(KEY_TAB)
				assert(table.focus==i)
				tap(KEY_SPACE)
			else:mouse_edge(i,step%2==1)
			await idle()
			step+=1
			if n==0 and step==4:await snap("half")
		assert(table.rules.prize()==n and not table.rules.order.is_empty())
		if n==2:await snap("draw")
		if n==0:await snap("sunday")
		tap(KEY_E)
		await talk()
	assert(g.phase=="erase" and not g.focusing)
	assert(g.read.fish_by==n and table.rules.valid(g.read))
	assert(g.read.has("fish_grid")==(n!=Rule.PAW))
	g.timeline=g.story.findname.duplicate(true)
	day.recall(g,"findname")
	assert(day.TEASERS[n] in g.timeline)
	g.timeline=[]
	tap(KEY_B)
	var journal=u.journal
	var tag=journal.entries.map(func(e):return e[5]).find("byline")
	assert(tag>=0)
	journal.select(tag)
	if n==0:
		tap(KEY_R)
		await skip(72)
		assert(journal.fish_page.watch.order.size() in [2,3])
		await snap("notebook")
		await skip(301)
		assert(journal.fish_page.watch.record()==g.read.fish_grid)
		await snap("replay")
	if n==Rule.PAW:await snap("alone")
	tap(KEY_F)
	await skip(17)
	if n==2:await snap("back")
	tap(KEY_B)
	assert(not journal.opened)
	print("CAT_NAME ",n)

func stamp(n):
	g.saves.preview(g,"breakfast")
	u.side_trip=false
	var table2=day.slip
	var cat=day.school
	assert(cat.root.is_visible_in_tree() and "calico" in g.offered())
	if not n:
		aim("millet",Vector3(685.822,.0,-4.13))
		tap(KEY_E)
		await talk()
		assert(g.meal.carrying)
		aim("calico",Vector3(684.115,.0,-1.341))
		await snap("tray")
		await reach("calico")
		assert(not g.meal.tray.visible)
		tap(KEY_X)
		await talk()
		assert("calico" in g.offered() and not g.focusing and g.meal.tray.visible and not g.read.has("paw_mark"))
	if n==1:
		aim("calico",Vector3(684.755,.0,-1.357))
		await skip(46)
		await snap("world")
	await reach("calico")
	assert(table2==u.game and g.focusing)
	await skip(37)
	if n==0:
		await snap("first")
		tap(KEY_F)
		await skip(96)
		assert(table2.stamped==1 and cat.trace.visible)
		tap(KEY_Z)
		await skip(6)
		assert(table2.stamped==-1 and not cat.trace.visible)
		var p=g.eye.unproject_position(cat.parts.Chit.global_position)
		var target=g.eye.unproject_position(cat.parts.Chit.global_position+Vector3.LEFT*.103)
		mouse(p)
		finger(target,target-p)
		mouse(target,false)
		assert(table2.choice==0)
		tap(KEY_ESCAPE)
		assert(paused)
		tap(KEY_F)
		tap(KEY_ESCAPE)
		assert(not paused and table2.elapsed<.0)
		var q=g.eye.unproject_position(cat.parts.LittleFish.global_position)
		for j in 2:
			mouse(q)
			mouse(q,false)
			await skip(7)
		await snap("reach")
	elif n==1:
		tap(KEY_SPACE)
		await skip(13)
		tap(KEY_SPACE)
	else:
		tap(KEY_3)
		await skip(22)
		tap(KEY_F)
	await skip(108)
	assert(cat.trace.visible and table2.stamped==n)
	if n==1:await snap("paid")
	if n==2:await snap("author")
	tap(KEY_E)
	await talk()
	assert(not u.game and not g.focusing and g.read.paw_mark==n and not "calico" in g.offered())
	if not n:assert(g.meal.carrying and g.meal.tray.visible)
	g.timeline=g.story.snack.duplicate(true)
	day.recall(g,"snack")
	assert(day.AFTER[n][0] in g.timeline)
	g.timeline=[]
	if n==1:
		tap(KEY_B)
		var j=u.journal
		j.select(j.entries.map(func(e):return e[5]).find("receipt_cat"))
		await skip(19)
		await snap("receipt")
		tap(KEY_F)
		await skip(21)
		await snap("mother")
		tap(KEY_B)
	print("FISH_CHIT ",n)

func revisit(n):
	g.meal.leave(g)
	g.saves.preview(g,"lastdesk")
	u.side_trip=false
	assert(day.home.root.is_visible_in_tree() and "porchcat" in g.offered())
	aim("porchcat",Vector3(149.391,.0,2.648))
	if n==2:await snap("box")
	tap(KEY_E)
	assert(g.focusing and day.YEARS[n][0] in g.timeline)
	if n==1:await snap("last")
	await talk()
	assert(not g.focusing and g.read.porchcat and "porchcat" not in g.offered())
	print("CAT_LAST ",n)

func test():
	root.size=Vector2i(1280,720)
	for j in 5:
		spawn()
		if j<4:await play(j)
		if j<3 or j==4:
			var index=j%3
			if j==4:assert(not g.read.has("fish_by"))
			await stamp(index)
			await revisit(index)
		if j<4:
			g.free()
			await frames(2)
	print("CAT_PASS Four bylines, three paw prints, blank page, ink replay, loaded tray, 2006")
	await g.shutdown()
