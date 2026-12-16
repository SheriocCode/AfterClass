extends SceneTree
# Listen for orphaned loops after the modal pause and a suspended game preview.
var g
func _initialize():call_deferred("run")
func frames(n):
	for j in n:await physics_frame
func check():
	g.pause_game(true)
	await frames(5)
	g.pause_game(false)
	await frames(6)

func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	for kind in ["chain","buzz"]:
		var effect=g.snd.single(kind)
		assert(effect==g.snd.single(kind) and effect.loop_mode==AudioStreamWAV.LOOP_DISABLED)
		assert(g.snd.bank[kind].loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(g.snd.single("step")==g.snd.bank.step)
	g.saves.preview(g,"duty")
	await frames(22)
	var s=g.score
	assert(s.allowed and s.deck[s.slot].playing)
	g.go_west(2)
	await frames(12)
	print("CROSS_A ",s.deck[s.slot].stream_paused," ",g.snd.air.stream_paused)
	await check()
	print("CROSS_B ",s.deck[s.slot].stream_paused," ",g.snd.air.stream_paused)
	assert(s.deck[s.slot].playing and not s.deck[s.slot].stream_paused)
	assert(not g.snd.air.playing or g.snd.air.stream_paused)
	g.west.leave(g)
	await frames(12)
	await check()
	print("LEAVE_RAIN ",g.west.streams[0].playing," ",g.west.streams[0].stream_paused)
	for p in g.west.streams:assert(not p.playing or p.stream_paused)
	assert(s.deck[s.slot].playing and not s.deck[s.slot].stream_paused)
	assert(not g.snd.air.stream_paused and g.snd.air.playing)
	g.saves.preview(g,"breakfast")
	await frames(11)
	assert(g.meal.streams[0].playing)
	g.go_west(0)
	await frames(11)
	await check()
	assert(g.meal.streams[0].stream_paused)
	g.west.leave(g)
	await frames(11)
	assert(g.meal.streams[0].playing and not g.meal.streams[0].stream_paused)
	g.meal.leave(g)
	g.saves.preview(g,"dorm")
	await frames(13)
	await check()
	assert(not g.meal.streams[0].playing or g.meal.streams[0].stream_paused)
	assert(g.dorm.sound.playing and not g.dorm.sound.stream_paused)
	g.dorm.leave(g)
	await frames(3)
	assert(not g.dorm.sound.playing)
	print("SOUNDSTAGE_PASS")
	await g.shutdown()
