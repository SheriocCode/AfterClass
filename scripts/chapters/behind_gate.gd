extends RefCounted
# No chapter change at the iron gate. The walk from the kitchen garden is
# available on the way up, on the way back, or after looking in the luggage.
const Bank=preload("res://scripts/world/high_bank.gd")
const P=Bank.P
const TARGETS={
	"grove_exit":[P+Vector3(-14.319,1.041,-4.346),"站在铁门口朝家看","",1.733],
	"grove_latch":[P+Bank.MOUTH,"把铁门扳开","",2.189],
	"grove_crate":[P+Vector3(-15.241,.962,-8.058),"看看木箱上写着哪儿","",2.073],
	"grove_coat":[P+Bank.COAT,"借件校服兜杏","",1.959],
	"grove_cut":[P+Vector3(-19.05,1.748,-7.783),"念一念树上的字","",2.075],
	"grove_slab":[P+Bank.SLAB,"蹲下弹一盘杏核","",2.05],
	"grove_path":[P+Vector3(-25.939,2.373,-4.996),"扯一根狗尾巴草","",2.295],
	"grove_chair":[P+Bank.SEAT,"看椅子上的小纸片","",2.06],
	"grove_cup":[P+Bank.CUP,"挪一挪接水的缸子","",2.132],
	"grove_bell":[P+Bank.RIBBON,"拨一下风铃","",2.118],
	"grove_sign":[P+Bank.SIGN,"问问第三垄长的什么","",2.139]}
const LINES={
	"grove_exit":["远然|我站在大门口，朝我们家看了一回。","陈小满|你奶奶看见你了。","远然|她转过身去，朝屋里喊，看样子又煮了一锅。"],
	"grove_latch":["陈小满|是往回扳还是往前推？","远然|右下角踢一下。","!grove_open","陈小满|你家这道门，我家床底下那个抽屉，找的一个木匠。","远然|铁的。","陈小满|那也得踢。"],
	"grove_crate":["陈小满|县中。怎么哪儿都有咱们学校？","远然|去年食堂卖黄瓜，连筐借走的。到暑假才还。","陈小满|这筐是我搬过的。","远然|那么多筐。","陈小满|我把回形针别在把儿上了。你摸。","!grove_tin","远然|在。我还想呢，筐上长这么凉一个刺儿。"],
	"grove_cut":["远然|大老老不在。你上树就上吧。","陈小满|那我扶着你。","远然|我也够得着了。","陈小满|给我指指，你那回爬多高？","远然|她把手一点点往下挪，挪到那个树杈上，我还没喊停。"],
	"grove_path":["陈小满|做个小兔儿，你拿着。","远然|三只耳朵。","陈小满|那个是它尾巴。","远然|那我一直提着它后腿啊。","陈小满|怪不得它不跟你走。"],
	"grove_chair":["远然|我小时候拿杏核跟人换画片，从这儿一直换到代销点。","陈小满|怎么还有价格？","远然|别信。我妹写的。交换，三颗。摸摸，一颗。","陈小满|那要是光看呢？","远然|她坐这儿，眼睛一闭，说，你刚才已经看了一回了。"],
	"grove_sign":["陈小满|第三垄。","远然|种的水萝卜。","陈小满|你再看看？","远然|那就是生菜。","陈小满|我问谁让你写的第三垄。","远然|大老老眼睛不好，挨个写上，好叫我拔。","陈小满|你从哪头数？","远然|完了。"],
	"grove_cup":["!grove_tin","远然|小时候缸子搁这儿，接满一杯，就端给这棵杏树。","陈小满|等得住？","远然|那会儿怎么等得住。回去了，第二天早晨就让人浇上了。","陈小满|给它挪一点儿。水打在缸子把上了。","!grove_drip"],
	"grove_soil":["远然|水没进土里，先把树底下那圈土的颜色改了。","陈小满|再给它搁回去。明儿一早，又是一缸。"],
	"grove_bell":["!grove_bell","陈小满|下课。","远然|外头下雨了，改自习。","!grove_bell","陈小满|放暑假！","远然|你跟我说说，咱现在放的是什么？"],
	"grove_coat":["远然|谁把校服落树上了？","陈小满|你翻一下领子。","远然|远然。高一（三）班。","陈小满|那就好办了。我来摇。你把下摆往前兜，盯着晃的那颗。","!grove_shake"],
	"grove_take":["远然|她从袖窿里摸出最后那颗，鸟偷吃了一口。","陈小满|这颗朝阳，肯定是最甜的。",["给我妹留着。她专挑带眼儿的。","掰开尝尝。咱俩一人一半。","grove_sis","grove_ours"]],
	"grove_sis":["!grove_sis","陈小满|那我得给她打个结。","远然|你从哪儿拽的线？","陈小满|现成的。你抖开衣领瞧瞧。","远然|高一（三）班。那个三，没了。"],
	"grove_ours":["!grove_ours","远然|我照着杏上的那条缝一拧，一大一小。","陈小满|我吃有眼的这半。","远然|那半边只剩皮了。","陈小满|知道甜就行了。","远然|她又从我手上拿走大半个。"],
	"grove_more":["陈小满|这兜送食堂去。","远然|你把领子也送去啊？","陈小满|那他们到明年就把你还回来了。"],
	"grove_slab":["陈小满|蓝的给你，红的给我。瓶盖算井，绕着走。","远然|我妹的规矩，一人弹三下，谁近谁赢。","陈小满|今天按我的。咱俩都进院儿，才算赢。","!grove_play"],
	"grove_score":["远然|我把石台上的两颗杏核收起来。","陈小满|借我用一下粉笔。","远然|她在我妹画的小房子旁边，又画了个方框。","陈小满|这儿给我放车。"],
	"grove_replay":["远然|咱俩再玩几盘，妹妹的粉笔就快画完了。","陈小满|还有一截，在瓶盖底下。"]}
func uphill(g):
	return not g.late_summer.land.active and Bank.here(g.player.position-P)

func hint(g):
	var p=g.player.position-P
	if not g.read.has("grove_latch"):return "两架豆角中间，铁门搭着个插销。"
	if Bank.in_house(p):return "往亮处走。蓝棚两头的帘子都卷上去了。"
	return "顺着土路往下，穿过两棵杏树，走铁门回院里。"

func guide(g,to):
	return P+Bank.waypoint(g.player.position-P,to-P)

func aside(at):
	if Bank.in_house(at):return ["cover","陈小满    快过来，伸开手。连手指尖都蓝了。"]
	if at.x< -38.:return ["dry","远然    我只走到过这棵树。再往里，我也不认路。"]
	if at.x< -29.6:return ["high","陈小满    谁在这儿坐着呢？椅子还是热的。"]
	if at.x< -21.74:return ["bend","陈小满    往里还有条路。你等会儿，我把裤腿放下。"]
	if at.x< -14.16:return ["low","陈小满    杏子把衣服染黄了，谁帮你洗？"]
	return ["iron","远然    钥匙不用找。门又卡住了。"]

func offer(g,ids):
	if g.late_summer.land.active or not g.north.land.unlocked:return
	if not g.read.has("grove_latch"):
		ids.append("grove_latch")
		return
	if not uphill(g):
		ids.append("grove_exit")
		return
	for key in TARGETS:
		if key=="grove_latch" or (g.read.has(key) and key not in ["grove_bell","grove_exit","grove_slab","grove_coat"]):continue
		ids.append(key)

var jug=preload("res://scripts/play/waiting_water.gd").new()
var pose=[]
var pits=preload("res://scripts/play/apricot_stones.gd").new()
const Rules=preload("res://scripts/play/stone_rules.gd")
var coat=preload("res://scripts/play/catch_apricots.gd").new()

static func valid(r):
	for key in ["grove_water","grove_jug"]:
		if r.has(key) and (not r[key] is int or r[key]<1 or r[key]>Bank.COUNT):return false
	if r.has("grove_water") and r.has("grove_jug"):return false
	if r.has("grove_round") and not Rules.valid(r.grove_round,false):return false
	if r.has("grove_game")!=r.has("grove_moves"):return false
	if r.has("grove_moves"):
		if not Rules.valid(r.grove_moves,true):return false
		var check=Rules.new()
		check.rebuild(r.grove_moves)
		if check.result()!=r.grove_game:return false
	if r.get("grove_share","sis") not in ["sis","ours"]:return false
	if r.has("grove_share") and not r.has("grove_yield"):return false
	for key in ["grove_yield","grove_catch"]:
		if not r.has(key):continue
		if not r[key] is Array:return false
		if key=="grove_yield" and r[key].size()!=5:return false
		if key=="grove_catch" and (r[key].is_empty() or r[key].size()>4):return false
		for landed in r[key]:
			if not landed is bool:return false
	return true

func focus(g,from,at,fov):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(from-Vector3.UP*1.58,at,fov)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.dot=false

func back(g):
	if pose.is_empty():return
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.ui.dot=true
	g.focusing=false
	g.north.skip_tips=3.258
	pose.clear()

func recall(g,id):
	var r=g.read
	match id:
		"grove_cup":
			if r.has("grove_jug"):g.timeline=["陈小满|咦，还在呢。","!grove_drip"]
		"grove_soil":
			if r.grove_water==Bank.COUNT:g.timeline+=["远然|山后边不知道还有多少棵树。","陈小满|先别数了。回家吃饭。"]
			elif r.grove_water>=3:g.timeline.insert(1,"陈小满|现在我睡在上铺，早晨听见底下叮当一声，就知道谁脸盆摞倒了。")
		"bean_drip":
			if r.get("grove_water",0)==Bank.COUNT:g.timeline+=["陈小满|九十九。","吴秋兰|一百！","陈小满|她老抢我最后一下。"]
		"grove_slab":
			if r.has("grove_round"):g.timeline=["陈小满|红的是我，蓝的是你。你走到这儿了。","!grove_play"]
			elif r.has("grove_game"):g.timeline=["陈小满|车先挪走。再来一回。","!grove_play"]
		"grove_score":
			match r.grove_game:
				"both":g.timeline.push_front("陈小满|都进来了。把门闩上。")
				"blue":g.timeline.push_front("陈小满|你在院里喊一声，我找不着门了。")
				"red":g.timeline.push_front("陈小满|远然，饭快凉了。")
				"far":g.timeline.push_front("远然|一个在墙根儿，一个还在井边。再给咱俩放半天假吧。")
		"grove_coat":
			if r.has("grove_catch"):g.timeline=["陈小满|歇好了？还剩%s颗。"%["五","四","三","两","一"][r.grove_catch.size()],"!grove_shake"]
			elif r.has("grove_share"):g.timeline=["陈小满|袖子打个结。上回有一颗从袖子里漏了。","!grove_shake"]
		"grove_take":
			if not r.grove_yield[-1]:g.timeline[0]="远然|她到草里拨了两下，捡起鸟啄的那颗，掸了掸。"
			if r.grove_yield.count(true)==5:g.timeline.push_front("陈小满|五个！有个我还用肘弯儿救了一下。")
			elif r.grove_yield.count(true)==0:g.timeline.push_front("远然|我们俩一个往东，一个往西。最后还得蹲草里捡。")
		"grove_chair":
			if r.get("grove_share")=="sis":g.timeline+=["陈小满|一颗杏连皮带核，能看几眼？","远然|熟人，算咱俩一人一眼。"]
		"turnout":
			if r.get("grove_share")=="ours":g.timeline.insert(g.timeline.find("!north_hand"),"远然|还有半个杏的汁儿。手指头分开的时候，两只手都黏了一下。")
		"fruit":
			if r.has("grove_latch"):return
			g.timeline+=["陈小满|后头那两棵呢？","远然|走。得从豆角架中间穿过去。铁门有点卡。"]

func event(g,id):
	match id:
		"open":
			g.north.land.bank.turning=true
			g.snd.fx("tin",-12,.581)
		"tin":g.snd.fx("tin",-17,1.26)
		"bell":g.snd.fx("old_chime",-13.,1.06)
		"drip":
			jug.begin(g)
			return true
		"play":
			pits.begin(g)
			return true
		"shake":
			coat.begin(g)
			return true
		"sis","ours":g.read["grove_share"]=id
	return false
