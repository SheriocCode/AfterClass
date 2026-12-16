extends "res://tests/town.gd"
const Chalk=preload("res://scripts/play/chalk_houses.gd")
const Lift=preload("res://scripts/play/rope_basket.gd")
const SITE={
	"south_shutter":[-4.734,8.324],"south_times":[2.267,8.423],"south_stamp":[7.412,8.67],
	"south_wall":[.113,12.941],"south_buns":[5.248,11.646],"south_rabbit":[8.127,11.801],
	"south_flour":[3.814,13.21],"south_bench":[6.398,13.898],"south_tree":[7.125,17.869],
	"south_basin":[-6.249,17.716],"south_pocket":[-3.289,17.532],"south_bike":[-3.311,19.066],
	"south_chalk":[.184,18.337],"south_basket":[5.453,18.316]}
var south
var yard
var hop
var lift

func spawn():
	super()
	g.saves.prefix="user://afterclass06_test_hop_"
	south=g.town.south
	yard=south.land
	hop=south.hop
	lift=south.lift

func properties():
	for n in range(1,9):
		var path=Chalk.itinerary(n)
		var run=[]
		for j in path.size():
			var step=path[j]
			assert(Chalk.valid({"town_stone":{"tile":n,"feet":run}}))
			if step[0] in [0,1,3,5]:assert(n not in Chalk.NUMBERS[step[0]])
			var pass_count=0
			for k in [-1,0,1]:
				if not Chalk.legal(step,k):continue
				pass_count+=1
				var feet=Chalk.landing(step,k)
				for pos in feet:assert(pos.distance_to(Chalk.square(n))>.229)
			assert(pass_count==1 or (pass_count==2 and step[1]==0))
			run.append(1 if step[1]==0 else (0 if step[1]==2 else step[1]))
		assert(not Chalk.valid({"town_stone":{"tile":n,"feet":run}}))
		assert(Chalk.valid({"town_hop":n,"town_lead":"left","town_help":false}))
	assert(not Chalk.valid({"town_stone":{"tile":2,"feet":[0]}}))
	assert(not Chalk.valid({"town_stone":{"tile":0,"feet":[]}}))
	assert(not Lift.valid({"town_baskets":[2,2]}))
	assert(not Lift.valid({"town_baskets":[]}))
	var Clippings=preload("res://scripts/chapters/riverside_notes.gd")
	assert(not Clippings.make({}).any(func(leaf):return leaf.key=="mill"))
	for i in [2,3]:
		var spread=Clippings.make({"town_baskets":[i]})
		assert(spread.any(func(leaf):return leaf.key=="mill" and "还开着" in leaf.rows[0]))
	assert(not Lift.valid({"town_baskets":[2,3],"town_delivery":12}))
	assert(not Lift.valid({"town_baskets":[3],"town_delivery":"wait"}))

func inspect(id,show=""):
	print("FLOUR ",id)
	var at=SITE[id]
	var place=day.P+Vector3(at[0],.0,at[1])
	g.place(place,g.spots[id][0])
	await skip(7)
	assert(id in g.offered())
	aim(id,g.player.position)
	tap(KEY_E)
	if show!="":
		await skip(14)
		await snap(show)
	if id=="south_rabbit":
		for i in 3:tap(KEY_E)
		assert(g.focusing and "还真有" in u.caption)
		await snap("ear")
	await talk()

func panorama(name,pos,look):
	g.place(day.P+pos,day.P+look)
	await skip(19)
	await snap(name)

func resume():
	var data=g.saves.read_page("longstreet")
	assert(data and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[data]
	g.saves.resume(g)
	await skip(9)
	assert(g.phase=="longstreet" and day.lane.entered)

func play_chalk():
	await inspect("south_chalk")
	assert(u.game==hop)
	for n in range(1,9):
		# Read the actual pen strokes in the exported GLB, not a second copy of the table.
		var ink=yard.parts["ChalkNumber"+str(n)]
		var world=ink.to_global(ink.get_aabb().get_center())
		assert(world.distance_to(yard.P+Chalk.square(n))<.064)
		assert(g.eye.unproject_position(world).distance_to(hop.pick[n-1])<10.)
	for i in [2,5]:assert(hop.pick[i].x<hop.pick[i+1].x)
	tap(KEY_4)
	await skip(23)
	await snap("houses")
	assert(hop.tile==4)
	tap(KEY_E)
	await skip(44)
	tap(KEY_SPACE)
	assert(hop.mode=="wait" and hop.slight>0.)
	tap(KEY_R)
	mouse(hop.pick[2])
	mouse(hop.pick[2],false)
	assert(hop.tile==3 and hop.mode=="throw")
	await skip(44)
	tap(KEY_A)
	await skip(15)
	tap(KEY_ESCAPE)
	assert(paused)
	var pose=yard.slippers[0].position
	await frames(8)
	assert(pose==yard.slippers[0].position)
	tap(KEY_ESCAPE)
	await skip(22)
	tap(KEY_D)
	await skip(46)
	assert(hop.feet==[-1,1])
	tap(KEY_X)
	await talk()
	assert(g.read.town_stone.feet==[-1,1] and not u.game)
	await resume()
	assert(g.read.town_stone.tile==3)
	await inspect("south_chalk")
	assert(hop.feet==[-1,1])
	tap(KEY_A)
	assert(hop.mode=="wait" and hop.slight>0.)
	await snap("foot")
	for j in 14:
		if hop.mode=="done":break
		var s=hop.path[hop.feet.size()][1]
		tap(KEY_SPACE if s==2 else (KEY_RIGHT if s==1 else KEY_LEFT))
		await skip(39)
	assert(hop.mode=="done")
	tap(KEY_E)
	await talk()
	assert(g.read.town_hop==3 and g.read.town_lead=="left" and not g.read.town_help)
	assert(not g.read.has("town_stone") and not u.game and "south_chalk" not in g.offered())
	assert(g.ui.history.any(func(row):return "把她那半间" in row[1]))

func send():
	await inspect("south_basket")
	assert(u.game==lift)
	await skip(17)
	await snap("rope")
	key(KEY_W)
	await skip(56)
	tap(KEY_ESCAPE)
	var at=lift.height
	assert(paused and at>1.61)
	key(KEY_W,false)
	tap(KEY_ESCAPE)
	await skip(12)
	assert(at==lift.height)
	tap(KEY_3)
	await skip(171)
	assert(lift.seen==[3] and lift.waiting==3)
	await snap("upstairs")
	await skip(198)
	tap(KEY_R)
	await skip(228)
	await talk()
	assert(g.read.town_baskets==[3] and not g.read.has("town_delivery"))
	await resume()
	assert(yard.bags[1].visible and not yard.bags[0].visible)
	await inspect("south_basket")
	tap(KEY_2)
	await skip(158)
	await snap("sugar")
	for j in 480:
		if not u.game:break
		await physics_frame
	await talk()
	assert(u.options.size()==2 and g.read.town_baskets==[3,2])
	tap(KEY_2)
	await talk()
	assert(g.read.town_delivery=="wait" and "south_basket" not in g.offered())
	assert(yard.bags.all(func(piece):return piece.visible))
	assert(g.saves.read_page("longstreet").read.town_delivery=="wait")
	await resume()
	assert(g.read.town_hop==3 and g.read.town_delivery=="wait" and not "south_basket" in g.offered())

func test():
	properties()
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"longstreet")
	u.side_trip=false
	await skip(34)
	assert(yard.root.is_visible_in_tree())
	await panorama("mill",Vector3(-4.461,.0,3.297),Vector3(.643,2.113,10.671))
	await panorama("arch",Vector3(.423,.0,8.063),Vector3(-.214,1.669,13.588))
	await panorama("kitchen",Vector3(3.509,.0,11.163),Vector3(6.771,1.105,13.63))
	await panorama("porch",Vector3(.349,.0,15.332),Vector3(1.17,2.587,20.246))
	await panorama("lane",Vector3(1.31,.0,18.74),Vector3(-4.157,.82,18.361))
	tap(KEY_N)
	await frames(8)
	assert(u.album and u.atlas.near.active)
	var n=u.atlas.near
	assert(n.slots[0].id.begins_with("south_"))
	for mark in SITE:assert(n.slots.any(func(slot):return mark==slot.id))
	for mark in POS:assert(n.slots.any(func(slot):return mark==slot.id))
	for i in n.slots.size():
		assert(n.LEFT.grow(24.).has_point(n.slots[i].pin))
		for j in i:assert(n.slots[i].pin.distance_to(n.slots[j].pin)>=24.)
	await snap("district")
	tap(KEY_ESCAPE)
	for id in SITE:
		if id in ["south_chalk","south_basket"]:continue
		var tag={"south_buns":"steam","south_rabbit":"rabbit","south_bench":"shop_stool"}.get(id,"")
		await inspect(id,tag)
		assert(not u.game and g.read.has(id) and not g.focusing and g.girl.visible)
	await play_chalk()
	await send()
	await play("longstreet")
	tap(KEY_2)
	await talk()
	assert(g.phase=="longstreet" and not g.ui.game and not g.read.has("longstreet"))
	g.free()
	await process_frame
	spawn()
	g.saves.preview(g,"longstreet")
	await skip(16)
	await inspect("south_chalk")
	tap(KEY_8)
	tap(KEY_F)
	await skip(526)
	await talk()
	assert(g.read.town_hop==8 and g.read.town_help)
	await inspect("south_basket")
	tap(KEY_F)
	for j in 1033:
		if not u.game:break
		await physics_frame
	await talk()
	assert(u.options.size()==2)
	tap(KEY_1)
	await talk()
	assert(g.read.town_delivery=="ahead" and g.read.town_baskets==[2,3])
	print("FLOUR_PASS ",SITE.size()," places, both windows, 8 tile paths, return, resume and assist")
	await g.shutdown()
