extends RefCounted
const Ground=preload("res://scripts/world/sports_day.gd")
const P=Ground.P
const TARGETS={
	"stand":[P+Vector3(-1.331,1.321,4.827),"把拍子还回去","身后能还拍子。小满在栏杆边折纸。",2.286],
	"folding":[P+Ground.DESK,"抽一张填错的表","",2.126],
	"invite":[P+Vector3(-1.3,1.323,1.438),"问她想去哪儿","",2.198],
	"racquet":[P+Vector3(-4.332,.503,1.442),"看拍子上的胶布","",2.071],
	"shuttle":[P+Vector3(-5.151,2.551,-.882),"找着那只黄球了","",3.05],
	"oldbib":[P+Vector3(7.171,.524,.871),"捡起号码布","",1.954],
	"signout":[P+Vector3(-3.376,1.119,4.884),"翻前几页借用登记","",1.93]}
const ORDER={"stand":"bags"}
const LINES={
	"invite":["周远|小满，你想去哪儿上学？","赵小满|坐火车去的地方。","周远|具体点儿。",
		"赵小满|十一点发车，早晨六点到，我能在车上睡一宿。",
		"周远|太远了吧。","赵小满|嗯。我妈一坐火车就晕。","周远|你不想让她送？",
		"赵小满|我想让她送到站台。然后，我自己找一次车厢。"],
	"racquet":["周远|拍把上缠的胶布，昨天还在王杰脚后跟上。","赵小满|新的！我看着他拆的。","周远|……那你跟我换一把。"],
	"shuttle":["周远|左边，树杈子上。看见没？","赵小满|上头还有个白的。","周远|你眼真尖。",
		"赵小满|那个也是我打的。跟李佳。高一。"],
	"oldbib":["周远|三十七。我校服上还有四个眼儿。","王杰|哪来的四个？","周远|号码布四个角啊。",
		"王杰|你后来给她扶号码布，拿自己左下角那只，把你俩别一块儿了。忘啦？"],
	"signout":["登记簿|四月七号。高三三班，借球拍两副，实还三副。","周远|还多了？","体育老师|报废好几年的了。有俩小子给我接上个擀面杖，使得还挺顺手。"],
	"folding":["周远|高三年级，模拟志愿……","赵小满|拿吧。正反印到同一面上了，班长让我垫球筒。",
		"周远|谁的先落，谁去跟老师说球的事。","赵小满|行。你先。",
		"周远|你耍赖呢？","赵小满|我数一二三。","!throw"],
	"stand":["!outcome","体育老师|几班的？","周远|三班。","体育老师|就知道。年年都有人给这棵树续俩球。",
		"赵小满|老师，明天还能借吗？","体育老师|明天没体育课了。","赵小满|我说的是放学以后。",
		"体育老师|……来早点。五点四十我就锁门了。","!senior_day",
		"值班老师|住校的先回宿舍。通校的同学领完考试袋，赶紧回。",
		"王杰|周远，你那份在倒计时底下，别按号拿。有人给你写名字了。"]
}
var field=Ground.new()
var game=preload("res://scripts/play/paper_flight.gd").new()
var running=false

func enter(g):
	running=true
	field.enter(g)
	field.pieces.OldNumber.visible=not g.read.has("oldbib")

func leave(g):
	if not running:return
	running=false
	field.leave(g)

func offer(g,ids):
	if not running or g.phase!="stand":return
	for k in TARGETS:
		if k!="stand" and (k=="folding" or not g.read.has(k)):ids.append(k)

func event(g,cmd):
	match cmd:
		"throw":
			game.begin(g,field)
			return true
		"outcome":
			match g.read.get("flight",""):
				"train","water","north":g.timeline=["赵小满|老师，球让我给打树上了。","周远|我打的！她就发了个球。"]+g.timeline
				"grass","seat":g.timeline=["周远|球是我打树上的。","体育老师|那她怎么比你早来认错了？","赵小满|我怕他给您买一筒。"]+g.timeline
				_:g.timeline=["周远|老师，球还在学校，能算还了吗？"]+g.timeline
	return false

func landing(g):
	var place=g.read.flight
	if g.read.sortie>1:
		g.timeline=["赵小满|"+{"water":"这回，飞我姥姥家去了。","north":"那栋楼后面，我还真没去过。","train":"帮我看看，靠窗还有座没？","grass":"这个近，我捡。","seat":"好嘛，又回去上课了。"}[place]]
		return
	var response={
		"water":["周远|我看见你姥姥家的水塔了。","赵小满|那你替我看看，她晾衣服没？","周远|两件。一件蓝的，一件绿的。","赵小满|……那是我两套校服。"],
		"north":["赵小满|你说，北墙外头到底是啥？","周远|还是咱学校。","赵小满|这么大？","周远|我看见咱俩了。站在对面，有个人手里还拿着一张纸。"],
		"train":["周远|上车了。","赵小满|几号车厢？","周远|三号车，三十七号。","赵小满|那是靠窗的吗？","周远|你看看就知道了。"],
		"grass":["周远|我这个没飞多远。","赵小满|我也没扔。","周远|那黄的……","赵小满|黄的在我手里呀。刚才你跑出去捡，我还以为你反悔了。"],
		"seat":["周远|落我桌上了。","赵小满|你说什么？","周远|三班，窗边，第三排。","赵小满|……操场上就咱们俩呀。"]}[place]
	if g.read.alongside:response+=["周远|你那架跟我飞了好远。","赵小满|我从小就这么折。是你老爱跟我学。"]
	g.timeline=response+["周远|后来下去捡，球网兜着两架纸飞机。","周远|黄的。两架都是。"]

func recall(g,id):
	match id:
		"folding":
			if g.read.has("flight"):g.timeline=["赵小满|再来。谁捡着谁的，谁拿回去。","!throw"]
		"oldbib":field.pieces.OldNumber.hide()
		"bib":
			if g.read.has("oldbib"):g.timeline.push_front("周远|西看台那张号码布上，果然只剩仨别针。")
		"bags":
			match g.read.get("flight",""):
				"seat":g.timeline.insert(2,"周远|橡皮上蹭了一条红线，像是从那张志愿表上印下来的。")
				"water":g.timeline.insert(2,"周远|纸条的背面有个水塔。底下晾着三件校服。多出来那件袖口打了个结。")
		"camera":
			match g.read.get("flight",""):
				"train":g.timeline.push_front("赵小满|我查了。三十七号挨着过道。你连这个也蒙我。")
				"north":g.timeline.push_front("王杰|看见没，北墙后头还有俩人没来。喂，拍照啦！")
				"grass":g.timeline.push_front("赵小满|你给我拿一下这个。上回你捡回来那架，没压坏吧？")
