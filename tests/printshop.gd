extends SceneTree
var g
func _initialize():call_deferred("run")
func frame(id,loops=6):
	for j in loops:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("FRAME ",id)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.locked=true
	g.last_bus.install(g)
	g.ui.resume_label=""
	await frame("front_cover",21)
	g.ui.resume_label="六  夜间点名"
	g.saves.pages=[{"id":"player","time":Time.get_unix_time_from_system(),"history":[]}]
	await frame("front_resume")
	g.ui.press.title_move(g.ui,1)
	await frame("printshop_resume")
	g.ui.press.title_move(g.ui,1)
	await frame("hover_maps")
	g.ui.atlas.sync(g)
	g.ui.album=true
	await frame("route_map")
	g.ui.atlas.campus=true
	await frame("west_map")
	g.ui.atlas.campus=false
	g.ui.album=false
	g.ui.title=false
	g.term.scene(g,"girl")
	g.ui.date_time=5.
	g.ui.journal_tip=5.
	g.ui.action="把画本收起来"
	await frame("intro_day",26)
	g.ui.caption="周远！别擦了，再擦玻璃就要比墙薄了。"
	g.ui.who="赵小满"
	g.ui.date_time=0.
	g.phase="girl"
	for pair in [["车内报站","下一站，和平街。"],["父亲","晚饭吃啥？"],["周远","不用接。"],["父亲","行。我在门房等你。"],["校内广播","请各班检查红领巾。"],["周远","我出不了这个门了。"],["赵小满","等下，我画完这只车轱辘。"],["周远","你把我爸也画上了？"],["赵小满","嗯。他在楼底下捏了八回车闸。"],["周远","你怎么知道他是我爸的？"],["赵小满","你俩等人的时候，一只手都插在那个根本没有兜儿的地方。"],["周远","我今天没等人。"],["赵小满","那等会儿，咱俩一起走吧。"]]:g.ui.remember(pair[0],pair[1])
	await frame("conversation")
	g.ui.who="校内广播"
	g.ui.caption="凌晨零点三十七分，早读正式开始。"
	await frame("announcer")
	g.ui.options=["每次值日，他都主动留下来。","上课总跟旁边那个女生说话。"]
	await frame("fork")
	g.ui.form=true
	g.ui.caption="你希望家长回家后做的第一件事？"
	g.ui.who="家长会回执   /   背面"
	g.ui.options=["听我把一句话说完。","进我屋之前，先敲敲门。"]
	g.ui.picked=1
	await frame("slip_wish")
	g.ui.written=g.ui.options[1]
	g.ui.options=[]
	g.ui.who="周远"
	g.ui.caption="两下就行。我在屋里能听见。"
	await frame("after_sign")
	g.ui.written=""
	g.ui.form=false
	g.ui.options=[]
	g.ui.replay.open(g)
	await frame("recall_log",22)
	g.ui.replay.input(g,null,KEY_UP,false)
	g.ui.replay.input(g,null,KEY_UP,false)
	g.ui.replay.input(g,null,KEY_E,false)
	await frame("chosen",47)
	g.ui.replay.input(g,null,KEY_F,false)
	await frame("tape_b",17)
	g.ui.replay.shut(g)
	g.ui.caption=""
	g.phase="girl"
	g.locked=false
	g.pause_game(true)
	await frame("pause_screen",30)
	g.ui.pass_card.reverse=true
	await frame("pause_back",35)
	g.pause_game(false)
	g.ui.side_trip=true
	g.ui.can_return=true
	g.phase="roll"
	g.pause_game(true)
	await frame("pause_roll",33)
	g.pause_game(false)
	g.locked=true
	g.ui.journal.open(g)
	await frame("kept",26)
	g.ui.journal.close(g)
	g.ui.can_return=false
	g.ui.side_trip=false
	g.heard=true
	g.truth=true
	g.stage_scene("end")
	await frame("fin",67)
	g.ui.stack.turn(g,1)
	await frame("postcard",29)
	g.ui.stack.behind(g)
	await frame("address",36)
	print("PRINTSHOP_OK")
	await g.shutdown()
