extends "res://tests/byway.gd"
const Day=preload("res://scripts/chapters/before_snow.gd")
const P=Day.P
var site
var mitt
var yarn
var visited=[]

func walk(x,z):
	await driver.walk(P.x+x,z)

func inside():
	site=g.porter.land
	mitt=g.porter.hands
	yarn=g.porter.wool
	assert(g.phase=="gatehouse" and site.root.is_visible_in_tree())
	assert(site.now and site.loops.size()==12 and site.fingers.size()==7)
	assert(site.cord and g.girl.visible and not g.room.visible and not g.dad.visible)
	assert(not g.focusing and not g.ui.tape_choice and Day.valid(g.read))

func restore():
	var saved=g.saves.read_page("gatehouse")
	assert(saved and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	await skip(21)
	inside()
	assert(saved.read==g.read)

func open(id):
	aim(id,g.player.position)
	assert(id in g.offered())
	if id not in visited:visited.append(id)
	tap(KEY_E)
	await talk()

func answer():
	assert(u.options.size()==2)
	tap(KEY_2 if other else KEY_1)
	await talk()

func notes():
	tap(KEY_B)
	var book=u.journal
	assert(paused and book.opened)
	for id in ["register","wool"]:
		var j=0
		while j<book.entries.size() and book.entries[j][5]!=id:j+=1
		assert(j<book.entries.size())
		book.select(j)
		await frames(13)
		await snap("wait_"+id)
		tap(KEY_F)
		await frames(28)
		await snap("wait_back_"+id)
		tap(KEY_F)
		await frames(28)
	tap(KEY_ESCAPE)
	assert(not book.opened and not paused)

func east():
	tap(KEY_N)
	assert(paused and u.atlas.near.active and u.atlas.near.slots.size()==Day.TARGETS.size())
	await snap("wait_plan")
	tap(KEY_ESCAPE)
	assert(not paused)
	await walk(2.482,1.031)
	await open("porter_phone")
	await walk(2.394,.214)
	await open("porter_cubby")
	await open("porter_log")
	assert(site.entries[1].text=="吴秋兰")
	aim("porter_log",g.player.position)
	tap(KEY_E)
	await snap("wait_name")
	await talk()
	await walk(2.453,-.548)
	await open("porter_gift")
	await open("porter_stove")
	await walk(.121,-1.404)
	await open("porter_steps")

func hang():
	await walk(-.287,-1.26)
	await walk(-1.702,-1.275)
	await open("porter_pegs")
	assert(u.game==mitt)
	await skip(27)
	assert(mitt.selected==0)
	await snap("wait_mittens")
	mouse(mitt.pos[0])
	mouse(mitt.pos[0],false)
	assert(mitt.lifted==0)
	tap(KEY_2)
	tap(KEY_E)
	assert(mitt.flipped[0] and mitt.flipped[1] and mitt.tying<0)
	await skip(28)
	await snap("wait_turn")
	tap(KEY_ESCAPE)
	await frames()
	assert(paused)
	tap(KEY_ESCAPE)
	assert(not paused and u.game==mitt and not mitt.helping)
	tap(KEY_X)
	assert(u.game==mitt and mitt.lifted==-1)
	tap(KEY_4)
	tap(KEY_E)
	tap(KEY_E)
	assert(mitt.tying<0 and mitt.lifted==-1)
	tap(KEY_2)
	tap(KEY_E)
	tap(KEY_5)
	tap(KEY_E)
	assert(mitt.tying==2)
	await skip(63)
	assert(g.read.porter_pairs==[2] and not site.fingers[1].visible)
	tap(KEY_X)
	assert(not u.game and not g.read.has("porter_pegs"))
	await restore()
	assert(g.read.porter_pairs==[2] and not site.fingers[1].visible and site.entries[1].text=="吴秋兰")
	await walk(-.583,-1.235)
	await walk(-1.511,-1.273)
	await open("porter_pegs")
	assert(mitt.placed==[2])
	if other:
		tap(KEY_SPACE)
		for j in 342:
			if mitt.spare:break
			await physics_frame
	else:
		for pair in [[0,5],[2,6]]:
			await skip(9)
			for i in pair:
				mouse(mitt.pos[i])
				mouse(mitt.pos[i],false)
			assert(mitt.tying!=-1)
			await skip(61)
	assert(mitt.spare)
	await skip(22)
	await snap("wait_red")
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2 if other else KEY_1)
	await snap("wait_mug" if other else "wait_hook")
	await talk()
	assert(Day.valid(g.read) and g.read.porter_spare==("bag" if other else "nail"))
	assert(site.fingers[3].visible!=other and site.parts.HotWater.visible==other)
	await open("porter_boot")
	await walk(-2.937,-1.52)
	await open("porter_pump")
	await open("porter_girl")
	await walk(-1.011,-1.068)
	await walk(-.974,1.462)
	await walk(-2.153,1.44)

func loop():
	await open("porter_yarn")
	assert(u.game==yarn and yarn.n==0)
	await skip(22)
	await snap("wait_yarn")
	mouse(yarn.center+Vector2(78,0))
	for i in range(1,38):
		var e=InputEventMouseMotion.new()
		e.position=yarn.center+Vector2.from_angle(.21*i)*78.
		g._input(e)
		await physics_frame
	mouse(yarn.center,false)
	await skip(28)
	assert(yarn.n==1 and not site.loops[0].visible)
	key(KEY_E)
	await skip(158)
	assert(yarn.n==3 and yarn.side==-1)
	tap(KEY_D)
	assert(yarn.side==-1)
	await snap("wait_pull")
	tap(KEY_ESCAPE)
	assert(paused and not yarn.holding)
	key(KEY_E,false)
	tap(KEY_ESCAPE)
	tap(KEY_X)
	assert(not u.game and g.read.porter_loops==3 and not g.read.has("porter_yarn"))
	await restore()
	await walk(-2.234,1.495)
	await open("porter_yarn")
	assert(u.game==yarn and yarn.n==3 and yarn.side==-1)
	if other:tap(KEY_F)
	else:key(KEY_E)
	for i in 1210:
		if not u.game:break
		if not other and yarn.side:
			if yarn.n==3:
				mouse(yarn.post)
				mouse(yarn.post,false)
			else:tap(KEY_D if yarn.side>0 else KEY_A)
		if i==285:await snap("wait_later")
		await physics_frame
	key(KEY_E,false)
	assert(not u.game and g.read.porter_loops==12 and not g.focusing)
	await talk()
	await answer()
	assert(g.read.porter_thread==("pencil" if other else "sleeve"))
	assert(site.heat.all(func(t):return not t.visible))
	await open("porter_card")
	await open("porter_clock")
	await open("porter_satchel")
	await walk(.423,1.47)
	await open("porter_box")
	await answer()
	assert(g.wish==(2 if other else 1) and not u.form)
	await notes()

func goodbye():
	await restore()
	assert(g.wish==(2 if other else 1))
	assert("porter_log" in g.offered() and g.offered().size()==2)
	assert(visited.size()==Day.TARGETS.size()-1)
	await walk(1.466,1.751)
	await open("gatehouse")
	await answer()
	await skip(21)
	assert(g.phase=="return" and g.dad.visible and not site.now)
	assert(not site.root.visible and g.room.visible and not g.read.has("player"))
	assert(g.heard!=other and not g.read.has("rewind"))
	assert(g.read.porter_asked==("hush" if other else "hear"))
	assert(g.saves.read_page("return").read==g.read and Day.valid(g.read))
	await driver.walk(5.41,-3.6)
	await open("return")
	assert(g.phase=="tin" and g.girl.visible)
	assert(u.history.any(func(s):return s[1].contains("第二张，我在修笔"))!=other)

func test():
	root.size=Vector2i(1280,720)
	for bad in [{"porter_pairs":4},{"porter_pairs":[1,1]},{"porter_pairs":[1,2,3]},{"porter_loops":-1},{"porter_loops":13},{"porter_thread":"sleeve"},{"porter_spare":"nail"},{"porter_signed":"谁"},{"porter_pegs":0},{"porter_asked":"a"}]:
		assert(not Day.valid(bad))
	spawn()
	g.saves.preview(g,"gatehouse")
	u.side_trip=false
	g.saves.save(g)
	await skip(31)
	inside()
	await east()
	await hang()
	await loop()
	await goodbye()
	print("WAIT_PASS ",other," ",visited.size()," places")
	await g.shutdown()
