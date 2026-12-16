extends "res://tests/hilltop.gd"
# Both orderings. Actual mouse drags and interrupted progress survive a restart.
const Path=preload("res://scripts/world/upland.gd")
const NAMES={
	"field_gap":Vector2(-9.216,2.551),
	"field_wind":Vector2(-18.525,4.868),
	"field_roofs":Vector2(-34.139,4.835),
	"field_moss":Vector2(-35.974,2.341),
	"field_glass":Vector2(-36.531,1.839),
	"field_bough":Vector2(-39.893,-.517),
	"field_fruit":Vector2(-37.946,2.293)}
var peeler

func land_on(x,z,at):
	g.place(day.P+Vector3(x,Path.height(x),z),day.P+at+Vector3.UP*(1.58-lane.HEIGHT))
	g.eye.position.y=lane.HEIGHT
	await skip(6)

func stop(id):
	assert(id in g.offered(),"Not offered "+id)
	var here=NAMES[id]
	await land_on(here.x,here.y,g.spots[id][0]-day.P)
	g.update_target()
	assert(g.active==id,"Looking for "+id+" found "+g.active)
	tap(KEY_E)
	await talk()

func drag(v):
	var event=InputEventMouseMotion.new()
	event.position=peeler.sight+v
	event.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(event)

func go():
	spawn()
	g.saves.prefix="user://afterclass06_test_petals_"
	g.saves.preview(g,"backhill")
	u.side_trip=false
	peeler=day.upper.game
	await skip(21)

func hand():
	await stop("field_fruit")
	assert(g.focusing and u.game==peeler)
	await skip(23)
	await snap("citrus")
	mouse(peeler.sight)
	drag(Vector2(2,84))
	await skip(8)
	assert(peeler.held and peeler.curl>.137)
	tap(KEY_ESCAPE)
	assert(paused and not peeler.held)
	await frames()
	tap(KEY_ESCAPE)
	mouse(peeler.sight,false)
	assert(not paused and peeler.mask==0)
	mouse(peeler.sight)
	drag(Vector2(31,225))
	mouse(peeler.sight,false)
	await skip(42)
	assert(peeler.mask==1)
	tap(KEY_LEFT)
	await skip(23)
	assert(peeler.which==7)
	tap(KEY_SPACE)
	await skip(23)
	tap(KEY_RIGHT)
	await skip(26)
	tap(KEY_E)
	await skip(28)
	await snap("three")
	tap(KEY_X)
	await talk()
	assert(not g.focusing and not u.game and not g.read.has("field_fruit"))
	assert(g.read.field_petals==133 and not g.read.has("field_name"))
	var page=g.saves.read_page("backhill")
	assert(page.read.field_petals==133)
	g.free()
	await process_frame
	spawn()
	g.saves.prefix="user://afterclass06_test_petals_"
	g.saves.pages=[page]
	g.saves.resume(g)
	peeler=day.upper.game
	await frames(5)
	assert(lane.up.peel[7].rotation.x>1.42)
	await stop("field_fruit")
	assert(peeler.mask==133)
	for k in 5:
		tap(KEY_E)
		await skip(19)
	assert(peeler.opened and peeler.mask==255)
	await skip(83)
	await snap("blossom")
	mouse(peeler.sight)
	mouse(peeler.sight,false)
	await talk()
	assert(u.options.size()==2 and not u.game)
	tap(KEY_1)
	await talk()
	assert(g.read.field_name=="call" and not g.read.has("field_help") and "field_fruit" not in g.offered())
	assert(peeler.valid(g.read))
	var b=g.saves.read_page("backhill")
	assert(b.read.field_name=="call" and b.read.field_petals==255)
	var answer=day.upper.after(g.read)
	assert(g.read.field_shared and answer.any(func(line):return line.contains("耳朵")))
	g.phase="homebus"
	g.timeline=[]
	day.upper.callback(g,"homebus")
	assert(g.timeline.has("!field_told"))
	day.upper.event(g,"told")
	g.timeline=[]
	day.upper.callback(g,"homebus")
	assert(g.timeline.is_empty() and peeler.valid(g.read))
	check_later("平儿")

func check_later(word):
	g.timeline=["!under_desk"]
	day.upper.recall(g,"lastdesk")
	assert(g.timeline.any(func(line):return line.contains(word)) and g.timeline.back()=="!under_desk")
	g.timeline=[]

func help():
	await stop("field_fruit")
	tap(KEY_F)
	await skip(252)
	assert(peeler.opened and g.read.field_help and peeler.mask==255)
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2)
	await talk()
	assert(peeler.valid(g.read) and g.read.field_name=="pocket")
	await stop("field_glass")
	assert(u.history.any(func(line):return line[1].begins_with("平儿跟然然")))
	check_later("利息")

func test():
	root.size=Vector2i(1280,720)
	await go()
	for bad in [{"field_petals":-1},{"field_petals":256},{"field_name":"call"},{"field_petals":255,"field_name":"other"},{"field_whisper":true},{"field_help":true}]:
		assert(not peeler.valid(bad))
	assert(peeler.valid({}))
	await land_on(-6.076,3.611,Vector3(-13.937,1.811,2.804))
	await snap("gap")
	await stop("field_gap")
	await land_on(-13.216,2.936,Vector3(-19.472,3.337,4.937))
	await snap("climb")
	await stop("field_wind")
	await land_on(-29.07,2.663,Vector3(-38.61,6.677,1.133))
	await snap("arrival")
	await land_on(-33.609,2.485,Vector3(-7.721,1.986,-3.977))
	await skip(487)
	await snap("pathback")
	await stop("field_roofs")
	await stop("field_moss")
	await stop("field_glass")
	await stop("field_bough")
	await land_on(-36.196,3.493,Vector3(-38.431,7.069,.664))
	await skip(374)
	var toward=lane.up.waypoint(g.player.position,day.TARGETS.backhill[0])-day.P
	assert(toward.x> -33. and toward.x< -31. and absf(toward.z-2.823)<.1)
	assert(g.current_clue().contains("两道弯"))
	assert(lane.up.step>31. and g.dad.position.distance_to(day.P+Path.DAD_UP)<.01)
	await snap("under_tree")
	tap(KEY_N)
	assert(u.atlas.near.active)
	await frames()
	await snap("upper_map")
	tap(KEY_ESCAPE)
	await hand()
	g.free()
	await process_frame
	await go()
	await help()
	print("PETALS_PASS 7 places, 8 pieces, a restart and two answers")
	await g.shutdown()
