extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	await process_frame
	g.stage_scene("pavilion_day")
	g.pending="caps"
	g.set_phase("caps",false)
	var j=g.ui.journal
	for kind in j.Back.NOTES:
		var voice=j.Back.note(kind,{})
		assert(voice.size()==4 and not voice.has(""),kind)
	assert(j.Back.note("byline",{})==j.Back.NOTES.byline)
	for i in j.fish_page.NOTES.size():
		assert(j.Back.note("byline",{"fish_by":i})==j.fish_page.NOTES[i])
	for i in j.fish_page.REPLY.size():
		assert(j.Back.note("receipt_cat",{"paw_mark":i})==j.fish_page.REPLY[i])
	assert(j.Back.note("rosette",{"summer_window":true})[0]=="小满")
	assert(j.Back.note("errand",{"eve_message":"call"})!=j.Back.note("errand",{"eve_message":"note"}))
	assert(j.Back.note("knocks",{"book":true})!=j.Back.note("third",{}))
	g.read={"cap":true,"duty":true,"looseleaf":true,"bus":true,"landed":true}
	j.open(g)
	await snap("pg_caps")
	j.close(g)
	g.stage_scene("seek_day")
	g.set_phase("satchel",false)
	g.read["player"]=true
	g.park.swap(g,1)
	j.open(g)
	await snap("pg_tape")
	j.close(g)
	var qa=g.saves.prefix
	g.saves.prefix="user://afterclass06_test_"
	var sample=g.saves.read_page("lastdesk")
	g.saves.prefix=qa
	if not sample.is_empty():g.read=sample.read
	g.heard=true
	g.wish=2
	g.park.exit(g)
	g.term.scene(g,"lastdesk")
	g.set_phase("lastdesk",false)
	j.open(g)
	print("JOURNAL_PAGES ",j.entries.size())
	for i in range(j.entries.size()):
		j.select(i)
		assert(j.Back.note(j.entries[i][5],j.day_read).size()==4)
		j.advance(.36)
		await snap("pg_"+str(j.entries[i][5]))
	j.close(g)
	g.read={"duty":true,"cap":true,"looseleaf":true,"duet":[0,1,2,-1,5,7,12,0],"duet_by_her":false,"june_cards":true,"slate_keep":3,"trial_row":true,"press":true,"rail_wait":true,"walkout":true,"monday":true,"eve_paper":[0,0,1,0,1,2,3,2,1],"eve_message":"note","book":true,"pouch_way":[[10,1],1]}
	g.heard=false
	g.wish=0
	j.open(g)
	assert(not j.reveal and not j.folded_back)
	j.input(g,null,KEY_H,false)
	assert(j.reveal)
	j.input(g,null,KEY_HOME,false)
	assert(j.cursor==0)
	j.input(g,null,KEY_PAGEDOWN,false)
	assert(j.cursor==8 and j.start>0)
	j.input(g,null,KEY_PAGEUP,false)
	assert(j.cursor==0)
	for i in j.entries.size():
		j.select(i)
		j.advance(.51)
		var kind=j.entries[i][5]
		if kind=="duet":
			j.input(g,null,KEY_R,false)
			assert(j.beat>=0)
			j.advance(.48)
			assert(j.beat>0)
		if kind in ["tracing","address","duet","rosette","errand","third","way"]:await snap("leaf_"+kind)
		j.input(g,null,KEY_F,false)
		assert(j.Back.note(kind,j.day_read).size()==4)
		j.advance(.4)
		assert(j.folded_back)
		if kind in ["tracing","trial","rosette","errand","third","way"]:await snap("leaf_back_"+kind)
		j.input(g,null,KEY_F,false)
	j.input(g,null,KEY_ESCAPE,false)
	assert(not paused and j.beat==-1 and not j.opened)
	print("JOURNAL_PASS ",j.Back.NOTES.size()," fixed backs + clips, tracing and branches")
	await g.shutdown()
func snap(tag):
	for j in 6:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+tag+".png")
