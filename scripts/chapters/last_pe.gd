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
const LINES={
	"invite":["远然|小满，你想去哪儿上学？","陈小满|坐火车去的地方。","远然|具体点儿。",
		"陈小满|十一点发车，早晨六点到，我能在车上睡一宿。",
		"远然|太远了吧。","陈小满|嗯。我妈一坐火车就晕。","远然|你不想让她送？",
		"陈小满|我想让她送到站台。然后，我自己找一次车厢。"],
	"racquet":["远然|拍把上缠的胶布，昨天还在王杰脚后跟上。","陈小满|新的！我看着他拆的。","远然|……那你跟我换一把。"],
	"shuttle":["远然|左边，树杈子上。看见没？","陈小满|上头还有个白的。","远然|你眼真尖。",
		"陈小满|那个也是我打的。跟李佳。高一。"],
	"oldbib":["远然|三十七。我校服上还有四个眼儿。","王杰|哪来的四个？","远然|号码布四个角啊。",
		"王杰|你后来给她扶号码布，拿自己左下角那只，把你俩别一块儿了。忘啦？"],
	"signout":["登记簿|四月七号。高三三班，借球拍两副，实还三副。","远然|还多了？","体育老师|报废好几年的了。有俩小子给我接上个擀面杖，使得还挺顺手。"],
	"folding":["远然|高三年级，模拟志愿……","陈小满|拿吧。正反印到同一面上了，班长让我垫球筒。",
		"远然|谁的先落，谁去跟老师说球的事。","陈小满|行。你先。",
		"远然|你耍赖呢？","陈小满|我数一二三。","!throw"],
	"stand":["!outcome","体育老师|几班的？","远然|三班。","体育老师|就知道。年年都有人给这棵树续俩球。",
		"陈小满|老师，明天还能借吗？","体育老师|明天没体育课了。","陈小满|我说的是放学以后。",
		"体育老师|……来早点。五点四十我就锁门了。","!senior_day",
		"值班老师|住校的先回宿舍。通校的同学领完考试袋，赶紧回。",
		"王杰|远然，你那份在倒计时底下，别按号拿。有人给你写名字了。"]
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
				"train","water","north":g.timeline=["陈小满|老师，球让我给打树上了。","远然|我打的！她就发了个球。"]+g.timeline
				"grass","seat":g.timeline=["远然|球是我打树上的。","体育老师|那她怎么比你早来认错了？","陈小满|我怕他给您买一筒。"]+g.timeline
				_:g.timeline=["远然|老师，球还在学校，能算还了吗？"]+g.timeline
	return false

func landing(g):
	var place=g.read.flight
	if g.read.sortie>1:
		if place=="water" and g.read.has("loft_exit"):
			g.timeline=["陈小满|飞过了。三楼，再往下一层半。"]
			return
		g.timeline=["陈小满|"+{"water":"这回，飞我姥姥家去了。","north":"那栋楼后面，我还真没去过。","train":"帮我看看，靠窗还有座没？","grass":"这个近，我捡。","seat":"好嘛，又回去上课了。"}[place]]
		return
	var response={
		"water":["远然|我看见你姥姥家的水塔了。","陈小满|那你替我看看，她晾衣服没？","远然|两件。一件蓝的，一件绿的。","陈小满|……那是我两套校服。"],
		"north":["陈小满|你说，北墙外头到底是啥？","远然|还是咱学校。","陈小满|这么大？","远然|我看见咱俩了。站在对面，有个人手里还拿着一张纸。"],
		"train":["远然|上车了。","陈小满|几号车厢？","远然|三号车，三十七号。","陈小满|那是靠窗的吗？","远然|你看看就知道了。"],
		"grass":["远然|我这个没飞多远。","陈小满|我也没扔。","远然|那黄的……","陈小满|黄的在我手里呀。刚才你跑出去捡，我还以为你反悔了。"],
		"seat":["远然|落我桌上了。","陈小满|你说什么？","远然|三班，窗边，第三排。","陈小满|……操场上就咱们俩呀。"]}[place]
	if place=="water" and g.read.has("loft_exit"):
		response=["远然|过水塔了。三楼还有人晾校服。","陈小满|你看得清？","远然|一件蓝的，一件绿的。","陈小满|绿的在你身上。你低头看看。"]
		if g.read.has("loft_two"):
			response+=["远然|袖口那儿，一点蓝墨水。","陈小满|我洗了三遍。你还挑。"]
	if g.read.alongside:response+=["远然|你那架跟我飞了好远。","陈小满|我从小就这么折。是你老爱跟我学。"]
	g.timeline=response+["远然|后来下去捡，球网兜着两架纸飞机。","远然|黄的。两架都是。"]

func recall(g,id):
	match id:
		"folding":
			if g.read.has("flight"):g.timeline=["陈小满|再来。谁捡着谁的，谁拿回去。","!throw"]
		"racquet":
			match g.read.get("town_reply",""):
				"pin":g.timeline+=["陈小满|你别动，袖口又扎线头了。比那盆仙人掌还扎人。","远然|她低着头，借我的拍子缠走了那根线。"]
				"call":g.timeline+=["远然|小满，你看，开了吧。","陈小满|你学我妈那句，怎么连口音都像。","远然|我是说胶布又开了。"]
		"shuttle":
			if g.read.get("husk_to")=="her" and g.read.has("loft_exit"):
				g.timeline+=["陈小满|我跟李佳打过赌。那俩球掉下来以前，你给我的瓜子能发芽。","远然|搬家那天我怎么没看见那两个花盆？","陈小满|我妈头趟就给带走了。你猜猜拿什么装的？","远然|黄桃罐头。","陈小满|又是她告诉你的？"]
			elif g.read.get("husk_to")=="her":
				g.timeline+=["陈小满|我跟李佳打了个赌。那俩球掉下来以前，你家的向日葵就能长到这么高。","远然|出了？","陈小满|两盆全出了。我妈说搬家的时候，请你来抬上车。"]
		"oldbib":field.pieces.OldNumber.hide()
		"bib":
			if g.read.has("oldbib"):g.timeline.push_front("远然|西看台那张号码布上，果然只剩仨别针。")
		"bags":
			match g.read.get("flight",""):
				"seat":g.timeline.insert(2,"远然|橡皮上蹭了一条红线，像是从那张志愿表上印下来的。")
				"water":g.timeline.insert(2,"远然|纸条的背面有个水塔。底下晾着三件校服。多出来那件袖口打了个结。")
		"camera":
			match g.read.get("flight",""):
				"train":g.timeline.push_front("陈小满|我查了。三十七号挨着过道。你连这个也蒙我。")
				"north":g.timeline.push_front("王杰|看见没，北墙后头还有俩人没来。喂，拍照啦！")
				"grass":g.timeline.push_front("陈小满|你给我拿一下这个。上回你捡回来那架，没压坏吧？")
