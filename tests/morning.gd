extends SceneTree
var g
var quiz
func _initialize(): call_deferred("run")
func photo(name,n=19):
	for j in n: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
func key(code):
	quiz.input(g,null,code,false)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	quiz=g.morning
	g.stage_scene("dawn_day")
	g.ui.date_time=0.
	await photo("early")
	g.cue("sit_exam")
	await photo("last_sheet")
	g.cue("exercise")
	quiz.age=.3
	await photo("proof")
	key(KEY_SPACE)
	await photo("proof_year")
	key(KEY_SPACE)
	key(KEY_2)
	quiz.step(g,.827)
	key(KEY_SPACE)
	await photo("proof_clock")
	key(KEY_SPACE)
	key(KEY_1)
	quiz.step(g,.827)
	for i in 3:
		key(KEY_1)
		quiz.step(g,1.04)
	quiz.age=.34
	await photo("write_again")
	key(KEY_SPACE)
	await photo("proof_empty")
	key(KEY_SPACE)
	quiz.age=.29
	key(KEY_E)
	await photo("zero")
	print("PROOF_PASS")
	g.ui.game=null
	await g.shutdown()
