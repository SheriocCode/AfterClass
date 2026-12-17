extends SceneTree
# Record only a private in-engine bus fed by the two decks. An advancing
# playback pointer alone cannot detect a silent or disconnected music bus.
const App=preload("res://scripts/main.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
var g
var s
var index
var tap_only
var sections=0
var highest=0.
var minimum=1.
var frames_seen=0
func _initialize():call_deferred("run")
func key(code):
	for state in [true,false]:
		var e=InputEventKey.new()
		e.pressed=state
		e.keycode=code
		current_scene._input(e)
func frames(n):
	for i in n:await physics_frame

func part(label,seconds=.381,continuity=true):
	var deck=s.deck[s.slot]
	var from=deck.get_playback_position()
	var which=deck.stream
	tap_only.clear_buffer()
	var stop=Time.get_ticks_msec()+int(seconds*1000.)
	while Time.get_ticks_msec()<stop:
		await process_frame
		assert(deck.playing and not deck.stream_paused)
		if continuity:assert(s.deck[s.slot]==deck and deck.stream==which)
	var block=tap_only.get_buffer(tap_only.get_frames_available())
	assert(block.size()>AudioServer.get_mix_rate()*seconds*.38)
	var energy=0.
	var peak=0.
	for p in block:
		var power=p.length_squared()
		energy+=power
		peak=maxf(peak,power)
	var rms=sqrt(energy/(2*block.size()))
	var now=deck.get_playback_position()
	if continuity:assert(now>from+.024)
	print("METER ",label," ",which.get_length()," ",from," -> ",now," rms ",rms," bytes ",block.size()*8)
	assert(rms>.000014 and peak<1.94)
	frames_seen+=block.size()
	highest=maxf(highest,rms)
	minimum=minf(minimum,rms)
	sections+=1

func read_to_gap(app):
	for i in 21:
		while app.locked:await physics_frame
		if app.ui.caption=="" or app.ui.game:return
		assert(app.ui.options.is_empty())
		key(KEY_E)
		await frames(1)
	assert(false,"No more pages expected")

func try_album():
	var carried=s.deck.duplicate()
	key(KEY_J)
	assert(paused and g.ui.home.opened)
	await part("river_map")
	key(KEY_8)
	key(KEY_E)
	await frames(168)
	var visit=current_scene
	s=visit.score
	assert(visit!=g and visit.origin==g and visit.phase=="longstreet" and visit.saves.prefix==g.saves.prefix+"bei_")
	assert(s.deck==carried and s.last=="village7" and not s.can_write)
	var mark=s.deck[s.slot]
	mark.seek(7.)
	await frames(8)
	await part("street")
	visit.place(visit.beans.TOWN+Vector3(-8.216,0.,-3.736),visit.spots.town_alarm[0])
	await frames(6)
	assert(visit.active=="town_alarm")
	key(KEY_E)
	await read_to_gap(visit)
	assert(visit.phase=="beanmorning")
	await part("alarm")
	visit.place(visit.beans.P+Vector3(1.819,.0,-1.36),visit.spots.bean_songbook[0]+Vector3.UP*(1.58-visit.beans.land.EYE))
	visit.eye.position.y=visit.beans.land.EYE
	await frames(5)
	assert(visit.active=="bean_songbook")
	key(KEY_E)
	await read_to_gap(visit)
	assert(visit.ui.game==visit.beans.leaves)
	key(KEY_1)
	key(KEY_5)
	key(KEY_ESCAPE)
	assert(paused and visit.ui.paused)
	await part("paused_whistle")
	key(KEY_ESCAPE)
	key(KEY_E)
	await part("two_leaves")
	for i in 365:
		if not visit.ui.game:break
		await physics_frame
	await read_to_gap(visit)
	assert(not visit.ui.game and visit.read.bean_song.size()==2)
	key(KEY_J)
	key(KEY_F)
	assert(visit.ui.home.letters and visit.ui.home.sketch.current_leaf()=="dawn")
	key(KEY_X)
	await part("mothers_answer")
	assert(s.deck[s.slot]==mark)
	key(KEY_ESCAPE)
	# Come in at the original viewing height, move the camera to the
	# child's eye, take a frame and play back its knocks without changing deck.
	key(KEY_5)
	key(KEY_E)
	await frames(38)
	visit=current_scene
	s=visit.score
	assert(visit.phase=="apricot" and s.deck==carried and s.deck[s.slot]==mark)
	visit.place(visit.north.land.Blue.ORIGIN+Vector3(3.309,.0,-1.218),visit.spots.tile_elbow[0])
	await frames(7)
	assert(visit.active=="tile_elbow")
	key(KEY_E)
	await read_to_gap(visit)
	assert(visit.ui.game==visit.pantry.spring)
	key(KEY_F)
	key(KEY_SPACE)
	await part("pipe_open")
	key(KEY_TAB)
	key(KEY_TAB)
	key(KEY_TAB)
	await part("pipe_turn",.562)
	key(KEY_SPACE)
	key(KEY_E)
	await part("pipe_keep",.588)
	await read_to_gap(visit)
	assert(visit.read.has("pipe_print") and visit.read.pipe_taps.size()==2)
	key(KEY_J)
	key(KEY_F)
	assert(visit.ui.home.sketch.current_leaf()=="tube")
	key(KEY_X)
	await part("pipe_echo")
	assert(s.deck[s.slot]==mark)
	key(KEY_ESCAPE)
	key(KEY_Y)
	key(KEY_E)
	await frames(37)
	visit=current_scene
	s=visit.score
	assert(visit.phase=="moonoven" and s.deck==carried and s.deck[s.slot]==mark)
	await read_to_gap(visit)
	visit.place(visit.batch.P+Vector3(-.69,0.,-3.243),visit.spots.batch_turn[0])
	await frames(6)
	assert(visit.active=="batch_turn")
	key(KEY_E)
	await read_to_gap(visit)
	assert(visit.ui.game==visit.batch.bake)
	key(KEY_F)
	await part("stove")
	key(KEY_ESCAPE)
	assert(paused and not visit.batch.bake.assisting)
	await part("stove_pause")
	key(KEY_ESCAPE)
	key(KEY_X)
	await frames(6)
	assert(visit.read.has("batch_oven") and not visit.ui.game)
	key(KEY_J)
	key(KEY_H)
	await part("folded_tins")
	key(KEY_E)
	await frames(5)
	assert(not paused and visit.ui.pocket.pin.tag=="batch_turn" and s.deck[s.slot]==mark)
	key(KEY_BACKSPACE)
	await frames(176)
	assert(current_scene==g and g.phase=="girl" and not paused)
	s=g.score
	assert(s.deck==carried and s.track==3)
	await part("back_from_town")

func run():
	g=App.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.preview(g,"duty")
	g.ui.side_trip=false
	g.saves.prefix="user://afterclass06_test_listen_%s_%s_"%[OS.get_process_id(),Time.get_ticks_usec()]
	s=g.score
	assert(s.allowed and not s.can_write)
	index=AudioServer.bus_count
	AudioServer.add_bus(index)
	AudioServer.set_bus_name(index,"AfterClassScoreTest")
	tap_only=AudioEffectCapture.new()
	tap_only.buffer_length=3.
	AudioServer.add_bus_effect(index,tap_only)
	for p in s.deck:p.bus="AfterClassScoreTest"
	var count=0
	for ch in Book.CHAPTERS:
		for id in ch.split(" "):
			g.phase=id
			assert(s.scenes.has(id))
			var tracks=s.station(s.program(g))
			assert(tracks.size()>=2)
			for i in tracks:assert(i>=0 and i<s.ALL.size())
			count+=1
	for i in s.ALL.size():
		var clip=s.wave(i)
		assert(clip.loop_mode==AudioStreamWAV.LOOP_FORWARD and clip.loop_end>720000)
	g.phase="duty"
	await frames(60)
	var mark=s.deck[s.slot]
	mark.seek(9.3)
	await part("desk")
	for a in [[KEY_M,"map"],[KEY_B,"journal"],[KEY_I,"pocket"],[KEY_G,"town"],[KEY_N,"around"],[KEY_TAB,"history"],[KEY_ESCAPE,"escape"]]:
		key(a[0])
		assert(paused)
		await part(a[1])
		key(KEY_ESCAPE)
		assert(not paused)
	g.ui.who="陈小满"
	g.ui.caption="慢点儿，我跟不上了。"
	g.phase="erase"
	g.snd.fx("key")
	await part("line")
	g.ui.caption=""
	g.phase="caps"
	await part("hands")
	key(KEY_X)
	assert(g.west.active)
	await part("inside")
	key(KEY_X)
	await part("outside")
	assert(not g.west.active)
	assert(s.deck[s.slot]==mark)
	key(KEY_M)
	key(KEY_2)
	key(KEY_ENTER)
	await frames(12)
	assert(g!=current_scene and mark in current_scene.score.deck)
	s=current_scene.score
	await part("preview")
	key(KEY_BACKSPACE)
	await frames(12)
	assert(current_scene==g)
	s=g.score
	await part("return")
	assert(mark==s.deck[s.slot])
	var prev=mark.stream
	mark.seek(prev.get_length()-s.TAIL-.154)
	await frames(36)
	assert(s.deck[s.slot]!=mark and s.deck[s.slot].playing and mark.playing)
	await part("overlap",.787,false)
	await frames(351)
	assert(not mark.playing and s.deck[s.slot].playing)
	await part("continuation")
	g.phase="girl"
	await frames(12)
	assert(s.track==3 and s.deck[0].playing and s.deck[1].playing)
	await part("transition",.676,false)
	await frames(160)
	await part("alone")
	key(KEY_F8)
	await frames(31)
	assert(s.receiver_trim==1. and s.listener.playing)
	key(KEY_F8)
	key(KEY_ESCAPE)
	await frames(47)
	assert(not paused and s.receiver_trim==0.)
	await part("after_tuner")
	s.score_on=false
	await frames(36)
	assert(not s.deck[0].playing and not s.deck[1].playing)
	s.score_on=true
	await frames(62)
	assert(s.track==3)
	await try_album()
	print("CONTINUITY_PASS ",count," phases ",sections," sections ",frames_seen," samples ",minimum," to ",highest)
	assert(s.source(s.slot))
	await g.shutdown()
	assert(not g.is_physics_processing() and not s.source(0) and not s.source(1))
	AudioServer.remove_bus(index)
	print("SILENT_EXIT two decks")
