extends RefCounted
const Play=preload("res://scripts/play/wait_light.gd")
const Rule=Play.Rule
const HERE=Play.Projector.BODY+Vector3(.01,.337,.0)
const TARGETS={"lantern":[HERE,"替小满试试投影仪","",2.148]}
const LINES={
	"lantern":[
		"周远|赵老师，这一张《谁来接》，也给家长看啊？",
		"赵小满|不给。你蹲下点儿，挡住了。",
		"周远|这一排房子……食品站？",
		"赵小满|嗯。我上小学那会儿，我妈在这儿上夜班。",
		"赵小满|有回停电，王姨家在二楼。她拿块碎镜子，把手电的光引到楼梯上。",
		"周远|这你也能画？",
		"赵小满|我画了九回。你帮我试试，转转那几块小镜子。","!glass_show"]}
const FIND=[
	["赵小满|我妈坐那儿，左手垫张报纸，右手打算盘。","周远|怕把桌子磨坏？",
	"赵小满|怕我趴她胳膊上睡着，口水流到账本上。","赵小满|照一下就行了。等她抬头，我领她下班。"],
	["赵小满|门卫大爷就为我打过一个电话。","周远|打给你妈？",
	"赵小满|打给王姨，说你快下来吧，有个小的非要上来给你交电费。","周远|多少钱？","赵小满|两个鸡蛋。我自己煮的，搁兜里捂了一路。"],
	["赵小满|走，先去车棚。","周远|你妈车子呢？","赵小满|你别看车，看地上，仔细看。",
	"周远|……一溜铃铛。","赵小满|小时候脚够不着镫，就蹲那儿拿半截砖画。王姨每天下楼都得捏一回。"]]
const THANKS=[
	["周远|我写完作业，要不也去接你？","赵小满|你可别。你走到车棚就开始喊我名字了。",
	"周远|那我拿手电晃一下。","赵小满|两下。一下是楼下收废纸的。"],
	["周远|我要去收，怎么也得一个咸的一个白的。","赵小满|知道了。明早别去食堂。","周远|真的啊？",
	"赵小满|嗯。吃完了得替我剥一个。"],
	["赵小满|周远，捏一个。","周远|……叮铃。","赵小满|哎。","周远|哎什么？",
	"赵小满|回去的路上你骑前头，有时候就这么喊我一声。"]]
const MEETING=[
	["小满妈妈|这几张透明的呢？是食品站吧。","赵小满|妈，你看得出来啊。",
	"小满妈妈|那颗袖扣，你嫌硌脸，闹着让我拆了。还在针线盒里。"],
	["小满妈妈|这上头写的王素梅，你王姨？","赵小满|嗯。她前天问我，明年还带不带孩子。",
	"小满妈妈|咱回去给她拨个电话。你自己跟她讲。"],
	["小满妈妈|这片子给我一张。","赵小满|那块有裂缝，划手。","小满妈妈|我看见了。你小时候画个车铃，非给它添个尾巴。"]]
const IN_MAY=[
	["赵小满|等一下。","周远|她从账本里抽出一张报纸，叠了四折，塞进我左边袖子。",
	"周远|谁流口水啊？","赵小满|昨儿晚自习谁把半张听写都洇了？"],
	["吴秋兰|王素梅托我给你俩带个话。一个咸的一个白的，算上利息，一人俩。","周远|这话你也给她说了？",
	"赵小满|鸡蛋的事儿我说了。谁给谁剥的，我没说。"],
	["周远|还没等我捏车闸，里头先叮铃了一声。","赵小满|再捏一个。","周远|……叮铃。","吴秋兰|大早上的，院里进来几辆车了这是。"]]
const IN_JUNE=[
	["周远|灯绳让人接长了一截。我轻轻拽两下。","周远|楼下收废纸的抬头看，摆了摆手。他也记得。"],
	["周远|门房的内线表上，王素梅的名字挪到了最前头。","周远|后头括号里写着，放学先往这儿打。"],
	["周远|地上那串车铃还在。小的那几个是用粉笔描的，刚让人按了几下。","周远|我在最右边画了个小尾巴。"]]
var game=Play.new()
var rig=Play.Projector.new()

func table(g):
	rig.table(g)
	if g.phase=="podium" and Rule.picked(g.read)<0 and not g.read.has("lantern"):
		g.ui.tip("赵小满    第一排那台投影仪，替我试试呗。",5.3)

func offer(g,spots):
	if g.phase=="podium" and Rule.picked(g.read)<0:spots.append("lantern")

func after(outcome):
	return FIND[outcome]+THANKS[outcome]+["周远|我把那张画还给她。","赵小满|你给我拿一下，我手心全是汗。"]

func recall(g,id):
	var j=Rule.picked(g.read)
	if j<0:return
	match id:
		"window":
			var n=g.scenario.anchor(g.timeline,"read_marks")
			g.timeline=g.timeline.slice(0,n)+["小满妈妈|周师傅，麻烦您把那几张透明的递一下。夹在他手边。","周远|爸伸进我的抽屉。"]+g.timeline.slice(n)
		"return":
			var n=g.scenario.anchor(g.timeline,"keep_book")
			g.timeline=g.timeline.slice(0,n)+MEETING[j]+g.timeline.slice(n)
		"may_first":
			var n=g.scenario.anchor(g.timeline,"hold_box")
			g.timeline=g.timeline.slice(0,n)+IN_MAY[j]+g.timeline.slice(n)
		"window_today":
			g.timeline=IN_JUNE[j]+g.timeline
