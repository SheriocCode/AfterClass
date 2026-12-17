extends RefCounted
# These memories can come in either order. The bench, the hill and the
# doorstep are entrances to a conversation. None is a test of recollection.
const Land=preload("res://scripts/world/water_lane.gd")
const Leaf=preload("res://scripts/play/willow_leaf.gd")
const P=Land.P
const HOUSE=preload("res://scripts/world/bean_walk.gd").P
const TOWN=preload("res://scripts/world/town_lane.gd").P
const SEAT=Vector3(4.733,.0,-5.935)
const TARGETS={
	"town_sandal":[TOWN+Vector3(4.654,.084,-5.472),"低头找那只凉鞋   ·   去鹅巷","",2.283],
	"creek_gran":[HOUSE+Vector3(-2.197,2.082,-6.167),"朝院里喊一声奶奶","",2.608],
	"waterlane":[P+Vector3(.52,.858,11.671),"推开门，回到诊所","身后门上系着红绳。往里走能看见一条小溪。",2.469],
	"creek_brick":[P+Vector3(-.578,.11,8.624),"看看砖上刻的什么","",1.722],
	"creek_feed":[P+Vector3(1.756,.452,7.619),"掐把菜叶扔进石槽","",1.931],
	"creek_blue":[P+Vector3(-1.19,1.046,4.044),"贴着床单听一听","",1.586],
	"creek_earth":[P+Vector3(2.572,.973,2.111),"看屋顶上的草","",1.912],
	"creek_fish":[P+Vector3(-3.102,.131,-4.037),"把手伸进两块石头中间","",2.141],
	"creek_leafboat":[P+Vector3(4.401,.187,-4.709),"借三块石头，给柳叶引路","",2.823],
	"creek_pump":[P+Vector3(7.852,.763,-3.039),"顺着水往上找","",2.269],
	"creek_linen":[P+Vector3(-6.417,.397,-7.312),"翻翻盆里的衣裳","",2.197],
	"creek_white":[P+Land.DOG,"蹲下看看那条白狗","",2.266],
	"creek_bell":[P+Vector3(4.996,.398,-9.668),"碰一碰那只铃铛","",1.967],
	"creek_trees":[P+Vector3(-1.38,1.47,-7.845),"靠着树干抬头","",1.921],
	"creek_hill":[P+Vector3(.231,.611,-11.647),"数一数上山的台阶","",2.355]}
const LINES={
	"town_sandal":["!creek_bench","陈小满|底下还拴了只鞋。谁的？","远然|这么小，我那时候穿这个号。","陈小满|绿色的？","远然|洗出来是绿的。平时跟路一个颜色。","!creek_stand","!creek_day","奶奶|躲我后头。它有娃呢。"],
	"waterlane":["!creek_back","陈小满|袜子上全是灰。","远然|我往外钻的时候，她拿手垫了一下凳子沿。"],
	"creek_brick":["奶奶|别踩！","远然|我收回脚。上头是个圈。圈里又套了个圈，旁边一根根小短棍。","远然|奶奶，这上头写的啥？","奶奶|你爷爷也认不得。往旁边挪一下，我得过去。","远然|她提着一篮子鸡蛋，绕了一个大弯。"],
	"creek_feed":["远然|我撇了片烂叶子，半路叫风吹回来了。","!creek_greens","远然|第二把正好落在槽里。三只小的飞快地往那边跑，走到跟前，又不知道该怎么上去。"],
	"creek_blue":["!creek_peep","远然|床单上有个新补丁，隔着它，跟前的土墙都蓝了。","远然|有两只脚，停在离我半步远的地方。","远然|另几双小脚，哒哒哒哒。"],
	"creek_earth":["远然|屋顶上长那么多草，浇水的人怎么上去？","奶奶|有梯子嘛。","远然|你看见了？","奶奶|下雨的时候你到外头看看。","远然|后来下雨，我就想往她跟前跑。让她快出来指给我看。"],
	"creek_fish":["远然|把手放在一高一低两块石头中间。","!creek_dip"],
	"creek_through":["远然|我把手一松，它从小指头缝里挤了过去。","远然|等我把手拢上，它又逆着水，游到原来的地方。","远然|上学填表，第一次见着特长那一栏。我填了两个字，放鱼。"],
	"creek_sleeve":["远然|一、二……嘶，钻到袖口里了。","奶奶|叫你挽两道！","远然|挽了！","远然|上学填表，第一次见着特长那一栏。我填了两个字，捞鱼。"],
	"creek_leafboat":["远然|两片绿的直往下游跑。黄的叫石头绊住了。","!creek_float","远然|芦苇根儿底下，打了个转儿。",["再拨一下，让它往下游漂。","捞起来，夹在小人书里。","creek_send","creek_keep"]],
	"creek_send":["!creek_send","远然|再往下是大河浦。过了大河浦呢？","奶奶|不知道。","远然|我回头想问别人。往身后一看，还是我奶奶。"],
	"creek_keep":["!creek_keep","远然|第二天，两页粘到一起揭不开了。","远然|那人还在半空里。翻一页，已经当了皇上。"],
	"creek_pump":["远然|管子底下没水。","奶奶|你拿瓢舀点儿，先从上头灌。","远然|我问的是这条河，水是从哪儿出来的。","奶奶|……","远然|奶奶？","奶奶|我也正想呢。"],
	"creek_linen":["远然|我爸的秋裤。膝盖上两块补丁，一块深，一块浅。","奶奶|来，拽住一头，咱们拧一拧。","远然|奶奶松开手，我抱着裤腿，在原地跟着转了一圈。"],
	"creek_white":["!creek_sleep","远然|树根底下睡着条白狗，左耳朵立着，右耳朵耷拉着。","远然|家里有一条，白白。后来家里只剩下黄黄。",["白白。","先蹲一会儿，别吵它。","creek_call","creek_wait"]],
	"creek_call":["!creek_call","远然|它抬了抬脑袋。我赶紧回头。","远然|奶奶没瞧见。","远然|我偷偷又叫了一遍。这回，它连耳朵都没动。","!creek_stand"],
	"creek_wait":["!creek_wait","远然|它喘一下，我跟着喘一下。","远然|一只小虫从它的前爪上翻过去。","远然|脚麻了。站起来，才发现我一直在挠自己的手背。","!creek_stand"],
	"creek_bell":["!creek_bell","远然|原来是根线挂着个铃。我还以为是狗脖子上的。","奶奶|你看那头。","远然|线穿过树杈，一直通到一只旧鱼竿上。"],
	"creek_trees":["!creek_up","远然|从树底下看，树顶的一根小枝子，跟手背上这根青筋一样。","!creek_answer","远然|有两只鸟在说话。听见好几回。一只也找不着。","!creek_stand"],
	"creek_hill":["远然|四级。再上去是土坡。","奶奶|你几岁啦？","远然|六岁。","奶奶|我才垒了四层，怎么一眨眼就六岁啦。","远然|我爬了两步，又下来。把多出来的两岁蹦给她看。"],
	"creek_gran":["远然|奶奶。","奶奶|哎。","远然|有件事，刚才忘了问。","奶奶|你等等。","远然|里头先是系围裙的声音。过了一会儿，门上头冒出来两根手指头，给我把门扶住了。",
		["那二百块钱，头一家跟谁借的？","白白走那天，我在家吗？","creek_borrow","creek_sold"]],
	"creek_borrow":["!creek_borrow","奶奶|你五婶。","远然|我小时候这么吓人？","奶奶|那会儿你已经睡着了。我背着你挨家敲，敲到你五婶开门，跟我说，大娘，怎么又回来了？","远然|找了她两回？","奶奶|巷子里黑。我绕了一圈，又敲到人家门上了。","陈小满|那后来钱够了？","奶奶|够。你五婶把鞋钱给了。她那年穿我的鞋。"],
	"creek_sold":["!creek_sold","奶奶|上学去了。来人给了一百块，我就卖了。","远然|你说它跟着那辆红车跑了。","奶奶|车是红的。","远然|我俩在门口站了有一阵。","奶奶|你回来，趴在那儿，往马路上撒了一长串馒头渣。","远然|我还以为只撒到大门口。","奶奶|拐了两道弯。我拿个扫帚跟到天黑。"]}

var land=Land.new()
var game=Leaf.new()
var hands=preload("res://scripts/play/cupped.gd").new()
var pose=[]

static func valid(r):
	if not Leaf.valid(r):return false
	if r.get("creek_touch","through") not in ["through","sleeve"]:return false
	if r.get("creek_at","") not in ["","creek","bank","dog","stones","leaf"]:return false
	if r.get("creek_way","wait") not in Land.TRACKS:return false
	if r.get("creek_cross","wet") not in ["dry","wet"]:return false
	if r.get("creek_dog","call") not in ["call","wait"]:return false
	if r.get("creek_leaf","send") not in ["send","keep"]:return false
	if r.get("creek_first","sold") not in ["sold","borrow"]:return false
	for key in ["creek_boat","creek_borrow","creek_sold","creek_feed"]:
		if not r.get(key,false) is bool:return false
	return true

static func waiting(r):
	return (r.has("town_wait") or r.has("town_sandal") or r.has("creek_white") or r.has("field_shoe")) and not (r.has("creek_borrow") and r.has("creek_sold"))

func offer(g,ids):
	if g.phase=="longstreet":
		ids.append("town_sandal")
	elif g.phase=="homebus":
		if waiting(g.read):ids.append("creek_gran")
	elif g.phase=="waterlane" and land.running:
		for key in TARGETS:
			if key in ["town_sandal","creek_gran","waterlane"]:continue
			if key in ["creek_leafboat","creek_fish","creek_trees"] or not g.read.has(key):ids.append(key)

func scene(g,go):
	if go:
		g.town.leave(g)
		land.enter(g,true)
	else:
		land.leave(g)
		g.read.erase("creek_at")
		g.town.enter(g)
		g.ui.hint_time=.0
		g.ui.date_time=.0
		g.place(TOWN+SEAT,TOWN+Vector3(5.823,1.244,-5.172))
		g.town.lane.companion.start(g,TOWN,Vector3(5.871,.0,-5.234))
		g.girl.rotation.y=-2.034
		g.town.delay=6.077

func recall(g,id):
	var r=g.read
	match id:
		"town_sandal":
			if r.has("waterlane"):
				g.timeline=["陈小满|线还在这儿。我替你捏住凳子腿，你再钻一回。","!creek_day"]
			elif r.has("town_wait"):
				g.timeline[1]="陈小满|远然。你丢的那只，是这个样子吗？"
				g.timeline[2]="远然|比这只还小点儿。"
			elif r.has("field_shoe"):
				g.timeline[2]="远然|跟我爸在河边捡的那只一样。连带子都断在一处。"
		"waterlane":
			if r.has("creek_way"):
				var remark={"wait":"陈小满|你站了好久。","hurry":"陈小满|右脚伸那么远，差点儿绊着大夫。","food":"陈小满|这只手怎么还抓着呢？","cloth":"陈小满|你肩膀上还有根蓝线。"}
				g.timeline[1]=remark[r.creek_way]
			if r.get("creek_leaf")=="keep":
				g.timeline+=["远然|你小时候有没有缺了两页的小人书？","陈小满|连上连下两本，偏缺中间那本。","远然|那你怎么看的？","陈小满|下回你上我家来。我给它补上了。"]
			if r.has("creek_dog"):
				g.timeline+=["远然|树底下那条白的，听见我喊它了。" if r.creek_dog=="call" else "远然|我想起来那条狗的耳朵了。一只立着，一只趴着。","陈小满|你刚才想叫它什么？","远然|白白。"]
				if not r.has("creek_sold"):g.timeline.append("陈小满|回去的时候，咱在你奶奶家门口停一下。")
		"creek_leafboat":
			if r.has("creek_slats"):g.timeline.pop_front()
			r["creek_at"]="leaf"
		"creek_fish":r["creek_at"]="stones"
		"creek_white":r["creek_at"]="dog"
		"creek_gran":
			if r.has("creek_borrow"):g.timeline=["远然|还有一件。","远然|白白走的那天，我在家吗？"]+g.story.creek_sold
			elif r.has("creek_sold"):g.timeline=["远然|奶奶，你头一家跟谁借的钱？"]+g.story.creek_borrow
			else:
				if not r.has("town_wait"):g.timeline[2]="远然|你老说那年狗咬我，连夜给我借二百块钱去县城。我怎么光记得有只鹅。"
				if not r.has("creek_dog") and not r.has("patch_crate"):g.timeline.insert(3,"远然|还有白白。我养过一条白狗，后来也不见了。")
		"town_wait":
			if r.has("creek_sold"):
				g.timeline[5]="陈小满|嗯，白白是坐红车走的。鹅呢？"
				g.timeline.insert(6,"远然|还在那儿吧。带着三只小的。")
			elif r.has("creek_way"):
				g.timeline[5]="陈小满|嗯，鹅我知道。你跟我说了三遍，小的有三只。"
		"field_shoe":
			if r.get("creek_way")=="hurry":
				g.timeline.insert(g.timeline.find("!field_pair"),"远然|丢的时候是右脚。捞上来的，怎么也是右脚？")
			elif r.has("creek_way"):
				g.timeline.insert(g.timeline.find("!field_pair"),"远然|这双鞋我跑丢过好几回。每回都得赖它。")
		"husk_ledge":
			if r.get("creek_leaf")=="send":
				g.timeline+=["远然|那片黄的！","陈小满|哪片？","远然|上头有道口子，像剪子剪的。","陈小满|我追到那边去，你在这儿看着。","远然|她在桥上飞跑。有那么两三秒，我和小时候的水一块儿赶上她。"]
			elif r.get("creek_leaf")=="keep":
				g.timeline+=["陈小满|你把手摊开。","远然|她在我手心里画了一排小人。头一个从桥上跳下去，最后一个，身上穿着龙袍。"]
		"homebus":
			if r.has("creek_first"):
				var at=g.timeline.find("!husk_window")
				if at<0:return
				var answer=["陈小满|你奶奶扫干净了吗？","远然|马路上不知道。墙根儿底下，第二天还剩两小排。"] if r.creek_first=="sold" else ["陈小满|刚才我又问了。","远然|问什么了？","陈小满|你奶奶欠了多久。她说第二天就还了。穿一双鞋的事儿，她俩穿了一个夏天。"]
				g.timeline=g.timeline.slice(0,at)+answer+g.timeline.slice(at)
		"june_cards":
			if r.get("creek_touch")=="through":
				g.timeline+=["陈小满|特长。我替你填？","远然|写放鱼吧。","陈小满|我知道。","远然|她在两个字当间挤了个小小的「学」，变成了放学鱼。","陈小满|那条鱼也得上学。"]
			if r.get("creek_touch")=="sleeve":
				g.timeline+=["陈小满|特长，捞鱼。","远然|你还记得。","陈小满|你自己讲的。怎么把它请出来的？","远然|我把袖子一甩，掉下去一串水珠。","陈小满|那我加一句，擅长空手洗衣服。"]
		"lastglass":
			if r.get("creek_leaf")=="keep":
				var at=g.timeline.find("!answer_group")
				if at>=0:g.timeline.insert(at,"远然|她给我画过一本小人书。最末一页，那人把龙袍一脱，洗了两下，晾在我家巷子里。")

func focus(g,from,at,fov):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(from-Vector3.UP*1.58,at,fov)

func event(g,id):
	match id:
		"bench":focus(g,TOWN+Vector3(5.229,.886,-6.311),TOWN+Vector3(4.5,.299,-5.357),44.)
		"sleep":focus(g,P+Vector3(4.059,.657,-7.731),P+Land.DOG,42.)
		"up":focus(g,P+Vector3(-1.819,.864,-7.174),P+Vector3(-.071,6.464,-6.062),71.)
		"stand":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.girl.visible=pose[3]
			g.focusing=false
			pose.clear()
		"greens":
			land.refresh(g.read)
			g.snd.fx("creek_peep",-12.,1.116,P+Land.GOOSE)
		"peep":g.snd.fx("creek_peep",-14.,1.038,P+land.flock.position)
		"bell":g.snd.fx("creek_bell",-15.,1.,g.spots.creek_bell[0])
		"answer":g.snd.fx("creek_finch",-12.,1.157,P+Land.CANOPY[1])
		"dip":
			hands.begin(g)
			return true
		"float":
			game.begin(g)
			return true
		"call","wait":g.read["creek_dog"]=id
		"keep","send":
			g.read["creek_leaf"]=id
			land.parts.Boat0.hide()
			g.snd.fx("paddle",-14.,1.174)
		"borrow","sold":
			if not g.read.has("creek_first"):g.read["creek_first"]=id
			g.read["creek_"+id]=true
	return false
