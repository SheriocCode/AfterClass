extends "res://tests/byway.gd"
# Real title -> independent blue book -> two short in-game exposures.
# Exercise both displays and the print route without touching user://相册.
const Notes=preload("res://scripts/chapters/riverside_notes.gd")
const Wide=preload("res://scripts/world/after_sun.gd")
const Blue=preload("res://scripts/world/blue_room.gd")

func stamp_book():
	# A deliberately crowded book. The player shouldn't have to fill all
	# the rooms before the first page appears. Overflow gets another leaf.
	var trace=PackedByteArray()
	trace.resize(Wide.AMOUNT)
	for j in trace.size():
		if j%7==3 or j%13==0:trace[j]=1
	g.read.merge({
		"lane_reply":"wait","lane_beats":[0,311,268,697],"yard_pastes":3,"yard_word":"peace","yard_roll":10,"yard_hat":"knit","yard_shadow":true,
		"tile_clock":true,"tile_elbow":true,"tile_speed":2,"tile_fan":true,"tile_first":"rim","tile_foam":true,
		"tile_seeds":true,"tile_coin":"white","tile_noodles":true,"tile_hat":true,"tile_bed":true,"tile_tv":true,
		"patch_note":"post","patch_taps":1,"patch_curl":2,"fair_keep":"nap","fair_spots":2,"field_hot":2,"field_half":"him",
		"town_steps":"brick","town_heels":2,"town_flags":true,"town_reply":"call","town_breeze":"wake",
		"husk_to":"her","husk_trace":trace,"husk_wave":"both",
		"north_cut":"second","north_muted":true,"north_alone":true},true)
	g.saves.save(g)
	g.read["tile_flour"]=true
	g.saves.remember_walk(g)
	var saved=g.saves.read_page("apricot").read
	assert(saved.get("husk_trace")==trace and saved.lane_beats==g.read.lane_beats)
	assert(saved.yard_roll==10 and saved.field_half=="him" and saved.tile_coin=="white" and saved.tile_flour)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(4)
	assert(g.phase=="apricot" and g.north.running)
	assert(Notes.make({})[0].key=="empty" and Notes.make({"tile_clock":true}).size()==1)
	for i in 2:
		if i==0:g.place(Blue.ORIGIN+Vector3(.2,.0,-1.512),Blue.ORIGIN+Vector3(3.541,.991,-2.321))
		else:g.place(g.north.P+Vector3(-8.214,.0,-5.479),g.north.P+Vector3(-8.609,1.189,-9.884))
		await skip(16)
		g.north.film.take(g,"window" if not i else "second")
		await skip(190)
	stamp_book()
	var digest=hash(g.read)
	tap(KEY_J)
	tap(KEY_F)
	var book=family.sketch
	assert(paused and family.letters and book.leaves.size()==8)
	assert(book.leaves.all(func(entry):return entry.rows and entry.rows.size()<=Notes.N))
	assert(book.taps(family))
	tap(KEY_Z)
	await frames(7)
	await snap("album_winter")
	for i in 2:tap(KEY_RIGHT)
	assert(book.page==2 and book.current_leaf()=="kitchen")
	await frames(18)
	await snap("album_bowl")
	if hardware:
		assert(book.frames.size()==15 and book.clip_names[book.film_slot]=="second")
		var starting=book.photo
		tap(KEY_Z)
		await frames(16)
		assert(book.playing and book.photo!=starting)
		mouse(book.fit(u)*book.PLAY.get_center())
		assert(not book.playing)
		var old=book.film_slot
		mouse(book.fit(u)*book.CUT.get_center())
		assert(book.film_slot!=old)
		tap(KEY_TAB)
		assert(book.film_slot==old)
		tap(KEY_P)
		tap(KEY_C)
		assert(book.printing and family.cover==0)
		await frames(17)
		var first=book.last_print
		assert(first.begins_with("res://.test/回北巷_蓝皮本_") and FileAccess.file_exists(first))
		assert(Image.load_from_file(first).get_size()==Vector2i(1280,720))
		print("ALBUM_PNG ",first)
		root.size=Vector2i(1024,768)
		await frames(7)
		mouse(book.fit(u)*book.KEEP.get_center())
		await frames(17)
		assert(book.last_print!=first and Image.load_from_file(book.last_print).get_size()==Vector2i(1024,576))
		root.size=Vector2i(1280,720)
		await frames(7)
	mouse(book.fit(u)*book.NEXT.get_center())
	assert(book.page==3 and book.current_leaf()=="kitchen")
	await frames(17)
	await snap("album_summer")
	for j in 4:tap(KEY_D)
	assert(book.current_leaf()=="bus" and book.print_card)
	await frames(16)
	await snap("album_bus")
	tap(KEY_C)
	assert(book.leaves.size()==1 and book.current_leaf()=="empty" and book.frames.is_empty() and not book.print_card)
	tap(KEY_C)
	assert(book.leaves.size()==8 and book.page==7 and book.current_leaf()=="bus" and book.print_card)
	mouse(book.fit(u)*book.NEXT.get_center())
	assert(book.page==0)
	mouse(book.fit(u)*book.PREV.get_center())
	assert(book.page==7)
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	assert(not paused and not family.opened and book.frames.is_empty() and not book.photo and not book.print_card)
	assert(hash(g.read)==digest)
	print("RIVER_ALBUM_PASS 8 leaves, two shorts, two covers, memory unchanged")
	await g.shutdown()
