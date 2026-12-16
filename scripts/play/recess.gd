extends RefCounted
# The ten-minute break. Nobody has to play in a prescribed order.
const Ink=preload("res://scripts/ui/paper_ink.gd")
const READINGS={
	"face":["远然|您等谁？","男人|等我儿子。你放学的时候，能不能让他先走？",
		"远然|他叫什么？","男人|远然。远处的远。",
		"远然|水里的我歪了歪头。那人也跟着歪了一下。","男人|他要是跟同学一块儿，你就别叫他了。",
		"远然|我往旁边让了一步，他才把椅子给折起来。"],
	"permit":["值周组|本周试行文明课间。每班上交一段现场录音，十分钟，无剪接。",
		"值周组|评优班级可优先使用西楼球台。","远然|要赢一张球台，得先证明我们没人打球。"],
	"complaint":["李佳|老师，评比那张表有一栏印错了。","班主任|哪一栏？","李佳|「无人走动」。我挨班去查，算谁班的人？",
		"班主任|哎。你先在自己班那格里，替我扣一分。","李佳|她当着我的面，把那一分拿红笔圈了起来。"],
	"score":["借阅室便条|十月十三日。十二点四十，请把我叫醒。椅子不用搬，书给我留着。",
		"陈小满|她早上四点半起来给她妈包馄饨。坐头班七路，能从头睡到尾。",
		"远然|我总以为李佳不让我们说话，是想拿那面红旗。",
		"李佳|也想拿。旗子挂西边，下午正好挡脸。"],
	"rack":["旧书|《桥梁画法》，缺第十二页。","铅笔字|十二页在下一本里。图太长，借我一点纸。",
		"陈小满|我们俩合作过第一张画，你真不记得？","远然|那本书续借了三回。画到河对面，才发现桥墩忘了留。"],
	"reel":["纸套|县第一中学，静校示范带。录制地点，西楼走廊。","王杰|我们班拿了三回第一。听见没有？",
		"远然|听见什么？","王杰|第五十六秒，老田的肚子响了。三回都在第五十六秒。",
		"王杰|别笑了，隔壁班照着咱们的样子，撤了两张球台。"],
	"request":["点歌单|能帮我录一下咱学校下课的声音吗？收尾那一声要留全。",
		"点歌单|我爸问起来，我说每回打电话都是课间。其实我在走廊等他回拨，晚读都上了一半。",
		"点歌单|他在工地脚手架上。你老跟他说迟了两分钟，他下回就跑着下来了。"],
	"print":["校刊批注|这张不登。","远然|王杰拿纸把照片右下角糊上了。",
		"王杰|李佳不想让班里人知道她妈在哪儿摆摊。","远然|你给她妈也拍了一张？",
		"王杰|嗯。她说再洗两张，摊上招工用。别登校刊就行。"],
	"tap":["远然|水龙头坏了。拧到底，楼上有人问，咸了没？","父亲|咸了就多下点面。锅里那点油别给我省。",
		"远然|厂里拆水管那晚，我爸值班。拿两头的弯管当电话，教我下了碗面。",
		"远然|我没告诉他，我早就把挂面掰短了。一根一根地问。"],
	"slate":["校报|征文。请写一件受人帮助的小事。写清时间、地点、人物。",
		"蓝笔字|饭卡多了六十块钱。卖饭的阿姨说，咱学校绿豆粥降价了，补以前的差额。",
		"红笔字|六十块？那你得喝三百碗。","蓝笔字|是啊。所以我没交这篇。"],
	"classified":["王杰|我爸填的报纸编辑，我妈填的医学院。我在最上面添了一行，想去修眼镜。",
		"远然|冲着你叔叔那家店去的？","王杰|我喜欢那两片玻璃往前一翻，人突然能看清那么远。","王杰|这有什么不好意思跟他们讲的。","王杰|……你先替我练一遍。"]
}
var mode=""
var sheet=""
var previous=[]
var stage=null
var holding=false
var note_time=0.
var action_name=""
var units={}
func build(g,parent,nodes):
	stage=parent
	units=nodes
func reset(g):
	previous.clear()
	mode=""
	holding=false
func beds(g):
	if mode=="mix" and instrument: return instrument.beds()
	match g.read.get("west_mix",""):
		"quiet":return [-15.,-62.,-64.]
		"live":return [-59.,-13.,-62.]
		"blend":return [-18.,-16.,-63.]
		"phone":return [-48.,-48.,-17.]
		"empty":return [-80.,-80.,-80.]
		_:return [-42.,-55.,-62.]
func echo(g):
	match g.read.get("west_mix",""):
		"quiet":return "李佳睡到第一遍预备铃。桌上那本书，翻到了桥的另一头。"
		"live":return "院墙外，有人拿搪瓷缸跟着球声，一下一下敲。"
		"blend":return "红旗遮住了西晒。窗子开着，球落在远处。"
		"phone":return "工地的电话响了两声。这一回，接起来的是个孩子。"
		"empty":return "一盒空白带。盒脊上，工工整整写着每个人的名字。"
	if g.read.has("west_card"):return "借书卡上有十分钟，至今没催我们还。"
	if g.read.has("west_proof"):return "看过这张相片的人，都说记得那天下午的雨。"
	return ""
func use(g,key):
	var w=g.west
	previous=[g.player.transform,g.eye.transform,g.eye.fov]
	sheet=key
	g.ui.hint_time=0.
	g.ui.guide=Vector2.ZERO
	g.ui.action=""
	g.ui.dot=false
	g.focusing=true
	w.canopy.hide()
	if key in READINGS:
		g.snd.fx("paper",-15,1.139)
		var lines=READINGS[key].duplicate(true)
		if key=="complaint" and g.read.has("west_rally"):lines.append("李佳|球拍借你。你要是也去记人，记着把自己名字填进去啊。")
		if key=="permit" and g.read.get("west_mix")=="live":lines.append("值周组|三班申请放弃今年的评比，保留课间活动。")
		if key=="print" and g.read.has("west_proof"):lines.append("王杰|同样一张照片，给谁看、不给谁看，是两回事。")
		if key=="face":g.snd.fx("chair",-14,.92)
		if key=="tap":g.snd.fx("pipe",-10,.841)
		if key=="reel":g.snd.fx("rewind",-12,.897)
		g.read["west_"+key]=true
		say(g,lines)
		return
	if key=="umbrella":
		w.held_umbrella=not w.held_umbrella
		g.read.west_open=w.held_umbrella
		var first=not g.read.has("west_umbrella")
		g.read.west_umbrella=true
		g.snd.fx("paper",-11,.581)
		if first:
			say(g,["借伞簿|借伞请留姓名。带回一位没带伞的同学，也可不写。","远然|黄伞的柄上缠了两种毛线。","陈小满|今天你打。上回我打，你那个肩膀老往外挪。","远然|你那头不也湿了？","陈小满|我那是故意的。"])
		else:say(g,["远然|"+("伞还是歪的。" if w.held_umbrella else "我把黄伞还到红伞和蓝伞中间。")])
		return
	activity(g,key)
func say(g,lines):
	g.timeline=lines.duplicate(true)
	g.advance()
func finish(g):
	if next_act!="":
		begin(g)
		return
	if not previous.is_empty():
		g.player.transform=previous[0]
		g.eye.transform=previous[1]
		g.eye.fov=previous[2]
	previous.clear()
	g.player.velocity=Vector3.ZERO
	g.focusing=false
	g.ui.dot=true
	g.ui.action=""
	g.ui.who=""
	g.ui.caption=""
	g.west.paint(g)
	g.saves.remember_walk(g)
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.west.target_now(g)
# A scene can end immediately, lead into a small physical action, or give
# a short coda. Always put the player back exactly where they were standing.
var instruments={
	"card":preload("res://scripts/play/loan.gd").new(),
	"mix":preload("res://scripts/play/faders.gd").new(),
	"proof":preload("res://scripts/play/contact_sheet.gd").new(),
	"rally":preload("res://scripts/play/volley.gd").new()
}
var next_act=""
var instrument
var mouse=Vector2(-100,-100)
func activity(g,key):
	next_act=key
	var first=not g.read.has("west_"+key)
	var lines=[]
	match key:
		"card":
			lines=["李佳|借书证给我。","远然|我没想借书。","李佳|我知道。你说你要借什么。","远然|……能借十分钟吗？",
				"李佳|能。找个空格，盖在你想去的地方。名字我来写。"]
			if g.read.has("west_score"):lines[0]="李佳|你说话小点，别把我给吵醒了。把借书证给我。"
		"mix":
			lines=["王杰|嘘。试机。值周老师要一段现场的。","远然|哪个是现场？",
				"王杰|从左往右，示范带，窗外，值班室电话。最后那个一推上去，整栋楼都能听见。",
				"王杰|你听听。交哪一段，你定。"]
			if g.read.has("west_request"):lines[2]="王杰|中间是窗外。右边接着那个等他爸回电话的。推上去整栋楼都听得见。"
		"proof":
			lines=["王杰|主任要一张课间没人出教室的照片。我洗出来三张，都退回来了。","远然|怎么，拍着谁了？",
				"王杰|你先别给主任。帮我看看靠着阅览室那扇窗。"]
			if g.read.has("west_print"):lines.append("王杰|还是老规矩，拍到的人先看。")
		"rally":
			lines=["墙那边|你接，不用数。","远然|球台对面，搁着一只空饭盒。","墙那边|赶紧的，离打铃还早呢。"]
	if first:say(g,lines)
	else:begin(g)

func begin(g):
	mode=next_act
	next_act=""
	instrument=instruments[mode]
	g.ui.game=self
	g.ui.action=""
	g.ui.caption=""
	g.ui.dot=false
	g.ui.journal_tip=0.
	g.ui.date_time=0.
	g.focusing=true
	g.player.velocity=Vector3.ZERO
	holding=false
	mouse=Vector2(-100,-100)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	instrument.begin(g)

func complete(g,lines=[]):
	if mode=="":return
	instrument.end(g)
	g.ui.game=null
	mode=""
	instrument=null
	g.west.paint(g)
	holding=false
	g.focusing=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	say(g,lines)

func cancel_press():
	holding=false
	if instrument:instrument.cancel_press()

func step(g,dt):
	if instrument:instrument.step(g,dt)
func input(g,ev,key,click):
	if ev is InputEventMouse:mouse=ev.position
	if key==KEY_C:
		complete(g)
		return
	if instrument:instrument.input(g,ev,key,click)
func draw(u):
	if instrument:instrument.draw(u)
