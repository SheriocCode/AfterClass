extends "res://tests/byway.gd"
# All trips leave and re-enter the same book. In the town stop the
# player quits on the second step, closes the game and returns later.
const P=preload("res://scripts/world/village.gd").P
const Notes=preload("res://scripts/chapters/before_boarding.gd")
var bench
var x=P.x

func inspect():
	await driver.walk(x-.79,10.454)
	aim("husk_bench",g.player.position)
	if not g.read.has("husk_checked"):await snap("left_luggage")
	tap(KEY_E)
	await talk()
	await skip(26)
	bench=g.north.land.supper.bench
	assert(u.game==bench and g.focusing and not g.girl.visible)
	for j in 3:
		var at=bench.aim(g,j)
		assert(u.get_rect().has_point(at))
		if j:assert(bench.aim(g,j-1).x<at.x)
	assert(bench.parts[bench.current].position.y>.501)

func board(to,mouse_only=false):
	await inspect()
	var i=bench.PLACES.find(to)
	if mouse_only:
		if i==bench.current:tap(KEY_LEFT)
		mouse(bench.aim(g,i))
		mouse(bench.aim(g,i),false)
	else:tap(KEY_1+i)
	await skip(23)
	assert(bench.current==i and bench.face=="")
	await snap(to+"_on_bench")
	tap(KEY_ESCAPE)
	var pos=bench.parts[i].position
	await frames(4)
	assert(paused and pos==bench.parts[i].position)
	tap(KEY_ESCAPE)
	if mouse_only:
		mouse(bench.aim(g,i))
		mouse(bench.aim(g,i),false)
	else:tap(KEY_E)
	await skip(33)
	await talk()
	assert(not g.locked and not u.game and g.phase==to)
	assert(g.read.husk_again==to)
	assert(not g.north.running and not g.focusing and not bench.host)
	assert(g.saves.read_page(to).read.husk_again==to)
	assert(g.current_clue()==Notes.CLUE[to])
	print("BENCH_OFF ",to)

func return_to_stop(id):
	aim(id,g.player.position)
	assert(u.action==Notes.ACTION[id])
	if id=="longstreet":
		tap(KEY_E)
		await talk()
		assert(u.options.size()==2)
		tap(KEY_1 if g.read.has("town_stone") else KEY_2)
		await talk()
		if not g.read.has("town_stone"):
			assert(u.game==g.town.ride)
			tap(KEY_F)
			await skip(150)
			tap(KEY_X)
			await talk()
			assert(g.read.town_breeze=="pair" and not g.town.ride.road.on_road)
	else:await driver.interact(id)
	await skip(8)
	assert(g.phase=="homebus" and g.north.running and g.girl.visible and not g.focusing)
	assert(not g.town.lane.entered and not g.field.land.running and not g.fair.land.running)
	assert(not g.read.has("husk_again") and id in g.read.husk_stories)
	assert(g.saves.read_page("homebus").read.husk_stories==g.read.husk_stories)
	assert(g.player.position.distance_to(P+Vector3(-.652,0,10.684))<.237)
	assert("husk_bench" in g.offered() and "homebus" in g.offered())
	print("BENCH_BACK ",g.read.husk_stories)

func visit_fair():
	await board("oldfair",true)
	var m=g.fair.P.x
	await driver.walk(m,6.826)
	await driver.interact("fair_hang")
	await driver.walk(m,-1.613)
	await driver.walk(m+.083,-10.519)
	await driver.walk(m,-14.94)
	await driver.walk(m+.609,-19.756)
	await return_to_stop("oldfair")
	assert(g.read.fair_hang and not g.read.has("town_breeze"))

func visit_hill():
	await board("backhill")
	var m=g.field.P.x
	await driver.walk(m+1.847,2.499)
	await driver.walk(m+7.574,2.517)
	await driver.interact("field_shoe")
	await driver.walk(m+4.559,-1.687)
	await driver.walk(m+1.789,-1.708)
	await driver.walk(m+.825,-6.557)
	await return_to_stop("backhill")
	assert(g.read.field_goose and g.read.town_breeze=="pair")

func restart_site():
	var name=g.phase
	var prefix=g.saves.prefix
	var book=g.saves.read_page(name)
	assert(book and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.prefix=prefix
	g.saves.pages=[book]
	g.saves.resume(g)
	await skip(20)
	assert(name==g.phase and not u.side_trip)

func visit_shop(first):
	await board("longstreet")
	if first:await restart_site()
	assert(g.town.lane.entered and g.read.husk_again=="longstreet")
	var m=g.town.P.x
	await driver.walk(m-9.416,3.72)
	await driver.walk(m+.107,3.79)
	await driver.walk(m+.103,9.875)
	await driver.walk(m+.117,18.433)
	aim("south_chalk",g.player.position)
	tap(KEY_E)
	await talk()
	var hop=g.town.south.hop
	assert(u.game==hop)
	if first:
		tap(KEY_3)
		tap(KEY_E)
		await skip(48)
		tap(KEY_A)
		await skip(36)
		tap(KEY_X)
		await talk()
		assert(g.read.town_stone.feet==[-1])
	else:
		assert(hop.feet==[-1] and hop.tile==3)
		tap(KEY_F)
		await skip(533)
		await talk()
		assert(g.read.town_hop==3 and not g.read.has("town_stone"))
	await driver.walk(m+.115,8.656)
	await driver.walk(m+.12,4.308)
	await driver.walk(m+9.344,4.515)
	await driver.walk(m+11.164,4.823)
	await return_to_stop("longstreet")
	if first:
		await restart_site()
		assert(g.read.town_stone.feet==[-1])
		await driver.walk(x-.886,8.893)
		assert("跳到哪儿" in Notes.glance(g.read,1))

func trip():
	spawn()
	g.saves.preview(g,"homebus")
	u.side_trip=false
	g.saves.save(g)
	await skip(17)
	assert(g.north.running)
	await driver.walk(x-.846,8.861)
	await inspect()
	await snap("bundles")
	key(KEY_SPACE)
	await skip(49)
	key(KEY_SPACE,false)
	assert(bench.turn[bench.current]>1.)
	tap(KEY_X)
	await talk()
	assert(not u.game and g.girl.visible and not g.read.has("husk_again"))
	await visit_shop(true)
	await visit_fair()
	await visit_shop(false)
	await visit_hill()
	assert(g.read.husk_stories==["longstreet","oldfair","backhill"] and g.read.town_hop==3 and g.read.fair_hang)
	assert(u.history.filter(func(q):return "钩着手指" in q[1]).size()==1)
	await driver.walk(x-.273,12.536)
	await driver.walk(x-1.013,14.806)
	await driver.interact("homebus")
	assert(g.phase=="studio")
	await driver.walk(g.studio.P.x-1.932,2.917)
	await driver.interact("studio")
	assert(g.dorm.running and not g.north.running and u.history.any(func(q):return "伸手又钩上" in q[1]))
	var d=g.saves.read_page("dorm")
	assert(d.read.town_hop==3 and d.read.fair_hang and d.read.field_goose and not d.read.has("husk_again"))
	assert(d.read.husk_stories==g.read.husk_stories)
	var pages=preload("res://scripts/chapters/riverside_notes.gd").make(d.read)
	assert(pages.any(func(page):return page.key=="seat" and page.rows.size()==4))
	assert(pages.back().key=="bus")

func books():
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(9)
	await driver.walk(x-.846,8.861)
	await board("oldfair",true)
	assert(family.active and g.read.lane_visits==["homebus","oldfair"])
	await jump(7)
	assert(family.active and g.town.lane.entered and not g.read.has("husk_again"))
	assert(g.saves.read_page("longstreet") and g.saves.last_page=="longstreet")

func test():
	root.size=Vector2i(1280,720)
	assert(Notes.valid({},"homebus"))
	assert(not Notes.valid({"husk_again":"longstreet"},"homebus"))
	assert(not Notes.valid({"husk_stories":["oldfair","oldfair"]},"homebus"))
	assert(not Notes.valid({"husk_stories":["oldfair","apricot"]},"homebus"))
	if other:await books()
	else:await trip()
	print("PARCEL_PASS ",other," at ",g.phase," ",g.read.get("husk_stories",[]))
	await g.shutdown()
