extends SceneTree
var g
var photos=false

func _initialize():call_deferred("run")

func wait_frames(n):
	for i in n:await process_frame

func snap(id):
	if not photos:return
	await wait_frames(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("SHOT ",id)

func tap(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code
		e.pressed=down
		g._input(e)

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix="user://afterclass06_test_ink_%d_"%OS.get_process_id()
	g.saves.preview(g,"slip")
	var u=g.ui
	var r=g.report
	g.pending="extension"
	g.play_lines("slip")
	await wait_frames(25)
	assert(r.strokes.stage==0 and r.surname.text.contains("远"))
	await snap("ink_name")
	for i in 4:tap(KEY_E)
	assert(r.strokes.stage==1 and not r.surname.text.contains("远"))
	await snap("ink_empty")
	for i in 8:
		if not r.strokes:break
		tap(KEY_E)
	assert(not r.strokes and g.phase=="extension")
	g.play_lines("rush")
	tap(KEY_E)
	tap(KEY_E)
	await wait_frames(24)
	assert(r.strokes.stage==2)
	await snap("ink_far")
	for i in 3:tap(KEY_E)
	await wait_frames(13)
	assert(r.strokes.stage==3 and r.strokes.stroke<1.)
	tap(KEY_ESCAPE)
	var progress=r.strokes.stroke
	await wait_frames(7)
	assert(paused and r.strokes.stroke==progress)
	tap(KEY_ESCAPE)
	await wait_frames(48)
	assert(not paused and not r.strokes.is_processing() and r.strokes.stroke==1.)
	await snap("ink_joined")
	tap(KEY_E)
	assert(not r.strokes)
	for i in 167:
		if not g.locked:break
		await process_frame
	assert(not g.locked)
	# Return to the drawing much later. Neither way of signing changes a pixel
	# of the Saturday original, even if we skip the entire writing animation.
	var art=g.saturday.sketch
	art.build(g)
	art.suggest(true)
	art.sign_page(g)
	var original=g.read.charcoal.duplicate()
	g.saves.preview(g,"exhibit")
	g.play_lines("exhibit")
	await snap("ink_wall")
	for i in 15:
		if u.caption=="":break
		tap(KEY_E)
	assert(not g.spring.exhibit.visible)
	var size=root.size
	for which in [1,0]:
		if photos:root.size=Vector2i(960,720) if which else size
		g.bob=not which
		u.large=bool(which)
		g.play_lines("stapler")
		for i in 20:
			if u.caption.contains("校刊"):break
			tap(KEY_E)
		var page=g.spring.held
		assert(page and page.paper==g.spring.paper.albedo_texture)
		await wait_frames(25)
		if not which:await snap("ink_offer")
		if photos:
			var face=g.eye.unproject_position(g.girl.global_position+Vector3.UP*1.16)
			assert(face.x>root.get_visible_rect().size.x*.622)
		tap(KEY_E)
		tap(KEY_E)
		await wait_frames(30)
		tap(KEY_E)
		assert(u.options.size()==2 and page.stage==0 and page.close==1.)
		if photos:
			var edge=g.eye.unproject_position(page.to_global(Vector3(.208,-.08,0.)))
			var girl=g.eye.unproject_position(g.girl.global_position+Vector3.UP*1.16)
			assert(girl.x-edge.x>root.get_visible_rect().size.x*.094)
		g.choose(which)
		assert(g.read.has("byline")==(not bool(which)))
		if which:
			await snap("ink_pair")
			for i in 4:tap(KEY_E)
			assert(page.stage==0)
		else:
			tap(KEY_E)
			assert(page.stage==1)
			await wait_frames(43)
			await snap("ink_side")
			tap(KEY_E)
			tap(KEY_E)
			await wait_frames(43)
			assert(page.stage==2 and page.stroke==1.)
			await snap("ink_both")
			tap(KEY_E)
		tap(KEY_E)
		assert(not g.spring.held and not page.visible and g.read.charcoal==original)
	g.play_lines("stapler")
	for i in 17:
		if u.options.size():break
		tap(KEY_E)
	g.choose(0)
	for i in 5:tap(KEY_E)
	assert(not g.spring.held and g.read.charcoal==original)
	print("INK_NAMES_PASS three hands, two bylines, unaltered original")
	await g.shutdown()
