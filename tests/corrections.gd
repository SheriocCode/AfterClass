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
		j.advance(.36)
		await snap("pg_"+str(j.entries[i][5]))
	j.close(g)
	print("JOURNAL_PASS")
	await g.shutdown()
func snap(tag):
	for j in 6:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+tag+".png")
