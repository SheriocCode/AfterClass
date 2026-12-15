extends RefCounted
# Side street on the return ride. The sign above the door is always an exit.
const Keys=preload("res://scripts/audio/tin_keys.gd")
const HERE=Vector3(1900.,0.,0.)
const TARGETS={
	"dub":[HERE+Vector3(.0,1.081,-1.237),"按几下电子琴","双卡录音机下面有架琴。想走就推开玻璃门。",2.09],
	"dub_gate":[HERE+Vector3(.388,1.39,3.358),"推门去冷面摊","进来的玻璃门，背面挂着「往外推」。",2.17],
	"dub_card":[HERE+Vector3(2.606,1.614,1.659),"认认借碟单上的字","",1.76],
	"dub_film":[HERE+Vector3(2.412,1.309,-1.111),"看看电视在放什么","",1.901],
	"dub_shelf":[HERE+Vector3(-2.816,1.327,.345),"把磁带抽出来","",1.91],
	"dub_leaf":[HERE+Vector3(-1.627,1.037,-1.329),"翻翻一块钱一张的歌纸","",1.75]}
const ORDER={"dub":"dub_gate","dub_gate":"snack"}
const LINES={
	"turn_in":["!dub_day","门铃|叮咚。欢迎光临。","周远|那我这回算过了几家？","赵小满|这家不能算，人家不理头。","周远|那你怎么还拽着我衣裳？","赵小满|你进来看一眼，这儿还有个能响的。"],
	"dub":["赵小满|我三年级在这儿学过一个暑假。","周远|那时候也卖磁带？","赵小满|那会儿是粮店。老板娘教琴，就把琴架在米袋子上。","赵小满|她拿粉笔在我手背上写了个右，省得我老分不清。","周远|那现在还会吗？","赵小满|分左右？","周远|弹琴。","赵小满|会一半。你有另一只手呢。","!dub_keys"],
	"ink_label":["周远|录音机啪地一响。这盘到头了。","!dub_listen",
		"赵小满|你看这盒上，写的是十一月十一。","周远|嗯，四根筷子。","赵小满|你在最前面那两根下面，添两个轱辘。","周远|怎么就前两根？","赵小满|后两根，推着走呢。"],
	"hang_on":["赵小满|喂，别一挪就把电源碰了。"],
	"dub_gate":["门铃|叮咚。欢迎光临。","周远|出来也欢迎啊。","赵小满|嗯，他家这门儿分不清里外。","!later","!bell_reply","周远|喏，冷面摊还在。","赵小满|我上回问过，半份也给你打一个蛋。"],
	"dub_card":["借碟簿|《小蝌蚪找妈妈》。借，九月三日。还，十月七日。","周远|这字我认识，年级组的。写个还字也打个钩。","赵小满|他女儿在我妈那儿学过一个月珠心算。","周远|那他们家也得交五块押金啊。","赵小满|下边儿写了。拿工作证押的。"],
	"dub_shelf":["周远|一排《高中英语》，中间一盘写着《河湾》。",
		"赵小满|我姥爷那年给我妈录的。告诉她后墙豁了个口子，回来得带谁家瓦匠。","周远|不能打电话？",
		"赵小满|这么说吧，每回听见「先搁下锄头」，我妈就知道还有半面呢。","周远|他自己跟自己说？","赵小满|跟我说。我就在旁边玩儿胶泥。"],
	"dub_film":["周远|电视上接着台给人录婚礼的摄像机，机子就搁在架子上。","赵小满|别看我。你看后边。","!dub_trial"],
	"trial_stop":["赵小满|老板，您这台还录着呢？","周远|他把耳机摘下来一个，指指架子。","店主|你帮我看看，里头带子还在不？","周远|放带子的地方敞着。"],
	"trial_end":["赵小满|老板，这上头是几月几号？","店主|谁家订的摄像就打谁家的日子。我先调好，省得忘了。","周远|十二月十五号。","赵小满|哦，订到十二月了啊。","周远|出门的时候，我在门槛上蹭了两下。像给人让路。"],
	"dub_leaf":["周远|歌纸都穿在一根铁丝上。一个歌名，底下三个填词的。","赵小满|你看最后这句。","歌纸|我骑着你的车，我有了你的身高。","周远|这个像你写的。","赵小满|字是我的。这句是李佳的，她自己不敢拿来。","周远|一张卖一块，你们分多少？","赵小满|有个错别字，老板说这页归我们俩了。"]}
var root
var nodes={}
var keys=preload("res://scripts/play/duet.gd").new()
var memory=Keys.new()
var running=false
var tv_text
var trial=preload("res://scripts/play/trial.gd").new()
var elapsed=0.
var caption=""

func wall(w,x,z,a,b):
	w.solid(HERE.x+x,1.26,z,a,2.62,b)

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Cassette06")
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	g.add_child(root)
	root.position=HERE
	for m in root.find_children("*","MeshInstance3D",true,false):nodes[m.name]=m
	keys.connect_keys(nodes,HERE)
	Keys.load_keys(g)
	w.solid(HERE.x,-.085,0,6.63,.17,7.043)
	wall(w,.0,3.476,6.806,.163)
	wall(w,.0,-2.841,6.806,.76)
	for s in [-1,1]:wall(w,3.264*s,.0,.227,7.211)
	wall(w,-2.985,.459,.527,3.374)
	wall(w,-.997,-1.582,4.086,1.177)
	wall(w,2.974,1.586,.697,2.674)
	wall(w,2.816,-1.366,.842,1.847)
	wall(w,1.719,-2.302,2.199,.458)
	wall(w,-2.441,2.811,1.227,.687)
	wall(w,1.355,-.332,.207,.177)
	var d=g.ui.press
	w.ink("向  外  推",.414,2.247,3.405,.066,"ecd79f",PI,0,root)
	w.ink("代 录 磁 带     ·     租 碟",-.885,2.931,3.375,.161,"e7cc9d",PI,0,root)
	w.ink("轻 音 乐       戏 曲       外 语       校 园 歌 曲",-1.084,2.959,-3.474,.133,"553628",0,0,root)
	w.ink("借  碟  簿",2.616,1.91,1.663,.069,"763d2d",-PI/2,0,root)
	w.ink("姓 名     借 出      归 还\n\n李 ×      9.3       10.7\n\n押    工 作 证",2.611,1.575,1.666,.035,"343937",-PI/2,0,root)
	w.ink("小 朋 友 用 琴 请 洗 手",-.822,.538,-1.035,.079,"ead1a4",0,0,root).font=d.hand
	w.ink("一 元 一 张",-1.841,.766,-1.034,.084,"ffdb9e",0,0,root).font=d.hand
	w.ink("河  湾",-2.777,1.304,.345,.063,"dcccab",PI/2,0,root)
	w.ink("11 月 11 日",-.788,.943,-1.581,.015,"5a4635",.139,-PI/2,root).font=d.hand
	var led=w.ink("03    1  1  1  1",.005,1.101,-1.515,.014,"fa8867",0,-PI/2,root)
	led.font=d.mono
	led.shaded=false
	trial.build(g,root,nodes,HERE)
	tv_text=w.ink("试 机   16 47",2.395,1.579,-1.242,.047,"fff5b9",-PI/2,0,root)
	tv_text.font=d.narrow
	tv_text.layers=1<<(trial.TUBE-1)
	tv_text.shaded=false
	# A static set of curtains breaks the one outdoor key into stripes.
	var sun=w.sun.duplicate()
	root.add_child(sun)
	sun.directional_shadow_max_distance=24.
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.look_at(HERE+Vector3(-.255,-.528,-1.),Vector3.UP)
	sun.light_color=Color("ffcb89")
	sun.light_energy=.71
	sun.shadow_bias=.041
	w.lamp(-1.641,2.612,-1.417,.79,"f9e7be",4.747,root)
	w.lamp(.344,2.365,.522,.42,"f9d9ae",5.,root)
	w.lamp(2.186,1.371,-1.1,.218,"9ed4d6",2.676,root)
	root.hide()
	print("CASSETTE_OK ",nodes.size())

func enter(g):
	build(g)
	g.saturday.exit_road(g)
	g.term.street.hide()
	g.last_bus.off()
	g.room.hide()
	g.dad.hide()
	g.mist.hide()
	root.show()
	g.girl.visible=true
	g.girl.carry(true)
	g.girl.stand(true)
	g.girl.following=true
	g.girl.position=HERE+Vector3(1.354,0,-.333)
	g.girl.rotation.y=-.876
	g.girl.feeling=.327
	g.girl.update_contact()
	g.place(HERE+Vector3(.442,0,2.594),HERE+Vector3(-.062,1.149,-1.294))
	trial.show_count(1)
	running=true
	g.late=true
	g.ui.date_card="后街音像    ·    十一月十一"
	g.ui.date_time=3.75
	g.ui.band=""
	g.ui.bike_help=0.
	g.ui.bike_talk=0.
	g.snd.hum.volume_db=-33.
	g.snd.air.volume_db=-28.
	var env=g.room.env
	env.ambient_light_color=Color("dfc8a1")
	env.ambient_light_energy=.363
	env.fog_density=.009
	env.fog_light_color=Color("ac956c")
	env.background_color=Color("dcc199")
	g.snd.fx("chime",-13,.966)
	g.ui.lens.set_shader_parameter("cold",.046)

func exit(g):
	if not running:return
	trial.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.hide()
	running=false
	g.girl.following=true
	g.ui.lens.set_shader_parameter("cold",0.)

func offer(g,candidates):
	if g.phase=="dub_gate":candidates.append("dub")
	else:candidates.append("dub_gate")
	for id in ["dub_card","dub_shelf","dub_leaf","dub_film"]:
		if not g.read.has(id):candidates.append(id)

func tick(g,dt):
	if not memory.tape.is_empty():memory.tick(g,dt)
	if not running:return
	elapsed+=dt
	trial.refresh(g,dt)
	var name="试 机    16 47" if trial.count<3 else "家 长 会    12 15"
	if caption!=name:
		caption=name
		tv_text.text=name
	tv_text.modulate.a=.84+.053*sin(elapsed*5.8)

func event(g,cmd):
	match cmd:
		"dub_trial":
			trial.begin(g)
			return true
		"dub_keys":
			keys.begin(g)
			return true
		"dub_listen":
			if g.read.get("duet_by_her",false):
				g.timeline.push_front("赵小满|你最后这一声按太响了。")
				g.timeline.push_front("周远|我也没全靠你啊。录音键是我按的。")
			elif g.read.duet==Keys.CALL:
				g.timeline.push_front("赵小满|我中间手滑了一下，你怎么连这儿都跟着滑了一下。")
			elif g.read.duet.count(-1)==8:
				g.timeline.push_front("赵小满|你光录了我翻谱子的声儿。")
			elif g.read.duet[-1]>g.read.duet[0]:
				g.timeline.push_front("赵小满|你这句，最后还想接着往上走。跟你骑车一样。")
			else:g.timeline.push_front("赵小满|你最后两下收得真快。我还等着呢。")
		"dub_echo":
			memory.play(g,Keys.CALL+g.read.duet,true)
	return false

func recall(g,id):
	if id=="roll" and g.read.has("trial_row"):g.timeline.push_front("周远|最后一排的三把椅子，我从音像店的电视里见过。")
	if id=="dub_gate" and g.read.has("dub_shelf"):
		g.timeline.push_front("赵小满|你哪天有空来我家？我给你认认那堵墙。")
	if id=="dub" and g.read.has("duet"):g.timeline=["赵小满|要不要换一版？","!dub_keys"]
	if id=="dub" and g.read.has("dub_leaf"):g.timeline.push_front("赵小满|别笑。实在记不住谱子，编句词也行。")
	if id=="lastdesk" and g.read.has("duet"):
		g.timeline=g.timeline.slice(0,1)+["!dub_echo","周远|手指搭在桌沿上，还能弹到十一月十一那盘磁带的末尾。",
			"周远|我故意空下来的地方，这回连她翻谱子的声音也有。" if g.read.duet.count(-1)==8 else "周远|她叠起两根手指，敲在我这边。最后一下是我的。"]+g.timeline.slice(1)
