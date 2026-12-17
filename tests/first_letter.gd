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
	g.saves.preview(g,"bus")
	var u=g.ui
	var m=g.handset
	g.place(Vector3(98.05,0,.258),g.spots.bus[0])
	await wait_frames(10)
	assert(g.phase=="bus" and not m.body)
	g.pending="notice"
	g.play_lines("bus")
	assert(u.who=="站牌")
	await snap("county_change")
	tap(KEY_E)
	await wait_frames(39)
	assert(m.raised and is_equal_approx(m.lift,1.) and m.body.visible)
	await snap("county_letter")
	tap(KEY_ESCAPE)
	var fixed=m.age
	await wait_frames(12)
	assert(paused and is_equal_approx(m.age,fixed))
	tap(KEY_ESCAPE)
	tap(KEY_E)
	assert(not paused and u.caption.contains("咱教室"))
	var msg=""
	for i in range(1,5):msg+=m.display[i].text
	assert(msg==u.caption and u.history.back()[1]==msg)
	await snap("county_class")
	tap(KEY_F10)
	tap(KEY_F7)
	assert(u.large and not g.bob)
	var small=root.size
	if photos:root.size=Vector2i(960,720)
	tap(KEY_E)
	await wait_frames(35)
	await snap("county_empty")
	if photos:root.size=small
	tap(KEY_E)
	await wait_frames(25)
	assert(not m.body.visible and not m.raised)
	tap(KEY_E)
	assert(g.phase=="notice" and not g.locked and u.caption=="")
	g.place(Vector3(104.2,0,-3.48),g.spots.notice[0])
	g.pending="newmate"
	g.play_lines("notice")
	assert(g.term.gate_copy.size()==2 and u.who=="施工告知书")
	await snap("paper_notice")
	for i in 4:tap(KEY_E)
	var gate=g.term.register
	assert(gate and gate.names.size()==48 and gate.names[16]=="" and gate.names[17]=="陈小满")
	assert(u.who=="班主任" and g.phase=="notice" and not g.locked)
	await wait_frames(10)
	tap(KEY_ESCAPE)
	var old=gate.seconds
	await wait_frames(19)
	assert(paused and is_equal_approx(gate.seconds,old))
	tap(KEY_ESCAPE)
	await snap("paper_passing")
	await wait_frames(64)
	assert(g.term.gate_copy[0].modulate.a==0.)
	await snap("paper_room")
	tap(KEY_E)
	await wait_frames(17)
	assert(not g.term.register and g.term.gate_copy[0].modulate.a==1. and u.who=="班主任" and g.room.visible)
	tap(KEY_E)
	assert(g.phase=="newmate")
	await snap("paper_third_row")
	g.saves.preview(g,"newmate")
	tap(KEY_I)
	await wait_frames(16)
	assert(paused and u.pocket.opened and u.pocket.prop.name=="Rubber")
	assert(m.body.find_child("Cabinet",true,false) and not m.body.visible)
	await snap("county_rubber")
	tap(KEY_ESCAPE)
	assert(not paused and not u.pocket.opened)
	g.saves.preview(g,"lastdesk")
	g.set_phase("lastglass",false)
	g.place(Vector3(146.9,0,1.65),g.spots.lastglass[0])
	for send in ["","me","class"]:
		if send!="":g.read.recent_to=send
		g.timeline=["!answer_group","门卫|还有人吗？"]
		g.advance()
		await wait_frames(36)
		if send=="class":
			assert(not m.body.visible and u.caption.contains("同学录"))
		else:
			assert(m.raised and u.who=="王杰" and m.display[0].text.contains("19:53"))
			if send=="":await snap("phone_return")
		while u.who!="门卫":
			tap(KEY_E)
			assert(not g.locked and u.caption!="")
			if send=="class":assert(not m.raised)
			elif u.who=="王杰":assert(m.raised)
			elif u.who=="远然" and u.caption in ["进了。没拍。","嗯。","你押的哪边？"]:
				assert(m.raised and m.display[0].text.contains("已发送"))
			else:assert(not m.raised)
			if send=="me" and u.caption=="我输了。":await snap("county_bet")
		await wait_frames(23)
		assert(not m.body.visible)
	print("FIRST_LETTER_PASS 2 stops, 3 answers")
	await g.shutdown()
