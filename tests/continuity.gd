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

func run():
	g=App.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.preview(g,"duty")
	g.ui.side_trip=false
	g.saves.prefix="user://afterclass06_test_listen_"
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
	g.ui.who="赵小满"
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
	print("CONTINUITY_PASS ",count," phases ",sections," sections ",frames_seen," samples ",minimum," to ",highest)
	s.stop()
	AudioServer.remove_bus(index)
	await g.shutdown()
