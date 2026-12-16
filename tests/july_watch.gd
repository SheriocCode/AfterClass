extends "res://tests/sundown.gd"
# Physical route coverage lives in route.gd. These tests visit every object
# separately so their view, save format and optional exits stay testable.
const CHECK="user://afterclass06_test_julylamp_"
const Cards=preload("res://scripts/play/card_pairs.gd")
const Dawn=preload("res://scripts/play/keep_watch.gd")
const VISIT={
	"shade_deck":[-4.283,-3.991],"shade_exit":[-3.985,-5.501],"shade_cards":[-5.048,-4.192],
	"shade_switch":[-5.052,-4.726],"shade_bean":[-6.674,-3.564],"shade_radio":[-6.244,-7.473],
	"shade_husk":[-4.763,-6.608],"shade_water":[-5.072,-6.853],"shade_mat":[-6.118,-2.012],
	"shade_wind":[-8.545,-6.167],"shade_doze":[-4.283,-3.991],"shade_cot":[-7.768,-3.254],
	"shade_tile":[-8.176,-12.505],"shade_grain":[-10.69,-11.514]}
var story
var lamp
var cards
var watch
var endings={}
var explored={}

func spawn():
	super()
	g.saves.prefix=CHECK
	story=g.late_summer
	lamp=story.land
	cards=story.cards
	watch=story.watch

func branches(start,depth=0):
	assert(depth<=15)
	assert(Cards.valid_deal(start))
	var key_id=[start.asking,start.streak,start.mine.has(0),start.hers.has(0)]
	for k in 5:key_id.append(k+1 in start.past)
	if explored.has(str(key_id)):return
	explored[str(key_id)]=true
	for j in (start.hers if start.asking else start.mine).size():
		var v=Cards.new()
		v.deal({"husk_hands":start})
		if not v.can(v.available()[j]):continue
		v.choose=j
		v.transfer()
		if v.outcome=="":
			branches(v.state(),depth+1)
			continue
		assert(v.history.size()==5 and (v.mine==[0] or v.hers==[0]))
		endings[v.outcome]=true

func schema():
	var first=Cards.new()
	first.deal({})
	branches(first.state())
	assert(endings.size()==2)
	var bad=first.state()
	bad.mine[2]=bad.mine[1]
	assert(not Cards.valid({"husk_hands":bad}))
	assert(not Cards.valid({"husk_guard":"she","husk_hands":first.state()}))
	assert(not Cards.valid({"husk_pip":3}))
	assert(not Dawn.valid({"husk_watch":"roof","husk_time":-1}))
	assert(not Dawn.valid({"husk_word":"both"}))
	assert(not Dawn.valid({"husk_watch":"sleep","husk_time":8,"husk_shot":[]}))
	assert(Dawn.watch_time(568)=="05:36" and Dawn.watch_time(232)=="00:00")

func examine(id):
	print("NIGHT ",id)
	var p=VISIT[id]
	var at=day.P+Vector3(p[0],.235 if p[1]< -9.9 else .0,p[1])
	g.place(at,g.spots[id][0])
	await skip(5)
	assert(id in g.offered(),"Missing "+id)
	aim(id,g.player.position)
	tap(KEY_E)
	await talk()

func restore():
	var page=g.saves.read_page("homebus")
	assert(page and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[page]
	g.saves.resume(g)
	await skip(12)
	assert(g.north.running and g.phase=="homebus" and lamp.active and lamp.root.visible)
	assert(g.read.get("husk_dark")==true and not g.north.land.gate.disabled)
	assert("homebus" not in g.offered())

func handover(zero):
	assert(cards.stage=="pick")
	for j in cards.available().size():
		if (cards.available()[cards.choose]==0)==zero:break
		tap(KEY_RIGHT)
	assert((cards.available()[cards.choose]==0)==zero)
	tap(KEY_E)
	assert(cards.stage=="open")
	await skip(34)
	if zero:await snap("lamp")
	for j in 5:
		if cards.stage=="open":tap(KEY_E)
	await skip(35)

func deal():
	await examine("shade_cards")
	assert(u.game==cards and cards.stage=="pick")
	await skip(15)
	await snap("hands")
	await handover(true)
	assert(cards.stage=="pick" and cards.streak==1)
	await snap("mine")
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_ESCAPE)
	var plan=cards.state()
	tap(KEY_X)
	await talk()
	assert(not u.game and g.read.husk_hands==plan)
	await restore()
	await examine("shade_cards")
	assert(cards.state()==plan)
	await handover(true)
	assert(cards.streak==2)
	for j in 5:await handover(false)
	assert(cards.stage=="done" and cards.outcome=="she")
	await skip(19)
	await snap("last")
	tap(KEY_E)
	await talk()
	assert("shade_cards" not in g.offered() and g.read.husk_guard=="she" and not g.read.has("husk_hands"))
	assert(g.saves.read_page("homebus").read.husk_guard=="she")

func shoot():
	await examine("shade_cot")
	assert(u.game==watch and watch.phase=="look")
	await skip(24)
	await snap("flowers")
	key(KEY_SPACE)
	await skip(26)
	tap(KEY_ESCAPE)
	assert(paused and not watch.pressed)
	var t=watch.when
	key(KEY_SPACE,false)
	tap(KEY_ESCAPE)
	await skip(17)
	assert(t==watch.when)
	mouse(u.size*Vector2(.939,.547))
	await skip(42)
	assert(watch.spot==1)
	await snap("moon")
	tap(KEY_E)
	await skip(32)
	tap(KEY_X)
	await talk()
	assert(not u.game and "shade_cot" in g.offered() and not g.read.has("husk_shot"))
	await examine("shade_cot")
	tap(KEY_LEFT)
	assert(watch.spot==2)
	await skip(46)
	await snap("sitter")
	tap(KEY_E)
	await skip(221)
	assert(watch.phase=="review")
	tap(KEY_R)
	assert(watch.phase=="look" and watch.tape.packet.is_empty())
	tap(KEY_RIGHT)
	key(KEY_SPACE)
	await skip(328)
	key(KEY_SPACE,false)
	tap(KEY_E)
	await skip(113)
	await snap("sunup")
	await skip(103)
	assert(watch.phase=="review")
	await snap("dawn")
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	g.choose(1)
	await talk()
	assert(g.read.husk_word=="ours" and g.read.husk_watch=="flowers")
	if hardware:assert(g.read.husk_shot.size()==15)
	await restore()
	if hardware:
		assert(g.read.husk_shot.size()==15)
		assert(not g.read.get("north_reel",{}).has("imagined") and g.read.get("north_cut")!="imagined")
		u.stack.collect(g)
		assert(u.stack.dreamed.size()==15 and u.stack.pages.any(func(page):return page.key=="imagined"))
		tap(KEY_B)
		assert(u.journal.opened and u.journal.clippings.imagined.size()==15)
		tap(KEY_ESCAPE)
		assert(not paused)
	assert(lamp.hours>.8 and "shade_cot" not in g.offered() and "shade_cards" not in g.offered())

func gate():
	await examine("shade_exit")
	await skip(18)
	assert(g.phase=="homebus" and not lamp.active and not g.read.husk_dark and lamp.parts.DeckChair.visible)
	assert(not lamp.walkman.playing and not lamp.crickets.playing and not lamp.motor.playing)
	assert(not g.north.land.in_story and g.north.land.gate.disabled and "homebus" in g.offered())
	assert(g.saves.read_page("homebus").read.get("husk_dark")==false)

func test():
	schema()
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"homebus")
	u.side_trip=false
	await skip(27)
	g.place(day.P+Vector3(-1.659,.0,-3.701),g.spots.shade_deck[0])
	g.update_target()
	assert(g.active!="shade_deck")
	g.place(day.P+Vector3(-4.853,.0,-5.405),g.spots.shade_deck[0])
	await snap("deck")
	await examine("shade_deck")
	assert(lamp.active and g.read.husk_dark)
	await skip(31)
	await snap("yard")
	tap(KEY_F)
	assert(not g.ui.game)
	tap(KEY_N)
	await frames()
	assert(u.album and u.atlas.near.active)
	await snap("evening_map")
	tap(KEY_ESCAPE)
	await examine("shade_switch")
	await skip(36)
	assert(g.read.husk_unlit and lamp.exposure<.1)
	await snap("switch")
	await examine("shade_switch")
	await examine("shade_radio")
	assert(g.read.husk_tune)
	await examine("shade_radio")
	assert(not g.read.husk_tune)
	for id in ["shade_husk","shade_bean","shade_water","shade_mat","shade_grain","shade_tile","shade_wind","shade_doze"]:
		await examine(id)
	await deal()
	await shoot()
	await gate()
	await examine("shade_deck")
	assert(lamp.active and "shade_cot" not in g.offered())
	await gate()
	g.free()
	await process_frame
	spawn()
	g.saves.preview(g,"homebus")
	u.side_trip=false
	await skip(12)
	await examine("shade_deck")
	await examine("shade_cards")
	tap(KEY_F)
	await talk()
	assert(g.read.husk_guard=="both")
	await examine("shade_cot")
	tap(KEY_F)
	await skip(245)
	await talk()
	assert(g.read.husk_watch=="sleep" and not g.read.has("husk_word") and not g.read.has("husk_shot"))
	await gate()
	print("JULY_WATCH_PASS ",VISIT.size()," objects, ",explored.size()," deals, ",endings.size()," winners, sleep, reshoot, resume, gate")
	await g.shutdown()
