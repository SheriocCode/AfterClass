extends RefCounted
# September, after the dormitory puppet show. All stations are optional.
# The sweets at the door are from the last batch. No order is required.
const Site=preload("res://scripts/world/oven_shift.gd")
const Oven=preload("res://scripts/play/two_tins.gd")
const Twine=preload("res://scripts/play/red_twine.gd")
const Share=preload("res://scripts/play/one_kernel.gd")
const P=Site.P
const LINE_VARIANTS={"mould":["远然|夏天挑的那一个，上头有%s。",preload("res://scripts/play/shops.gd").MOTIF]}
const TARGETS={
	"moonoven":[P+Site.CART,"问姑父捎给谁","回县城的三轮在路上。出门以后左手边，车上有只红暖壶。",2.437],
	"batch_phone":[P+Site.BIKE,"认认把儿上的饭盒","",2.163],
	"batch_ledger":[P+Vector3(-1.79,1.784,.283),"看看新贴的纸","",1.952],
	"batch_hook":[P+Vector3(.21,2.856,.322),"念一遍招牌","",4.19],
	"batch_crumb":[P+Site.TEA,"和小满掰一个","",2.134],
	"batch_two":[P+Vector3(3.422,1.028,.932),"暖壶边有几个盖儿","",1.746],
	"batch_towel":[P+Vector3(-2.126,.45,.435),"看看板凳底下","",2.195],
	"batch_stamps":[P+Vector3(-1.928,.936,-3.413),"夏天那四个木头模子","",2.178],
	"batch_dough":[P+Vector3(-2.185,1.071,-2.68),"把面上的手印比一比","",1.931],
	"batch_turn":[P+Site.FIRE,"拉一盘出来看看","",2.358],
	"batch_seeds":[P+Vector3(-1.95,1.091,-2.062),"五仁到底是哪五样","",1.938],
	"batch_pump":[P+Site.PRESS,"替婶子压个花儿","",2.103],
	"batch_ticket":[P+Vector3(2.823,.857,-.894),"翻到没领的那一页","",1.951],
	"batch_team":[P+Vector3(2.707,2.511,-6.382),"找找十六号","",3.046],
	"batch_weight":[P+Vector3(3.869,1.132,-.946),"秤上多了一点","",1.957],
	"batch_wrapping":[P+Site.Paper.C+Vector3.UP*.074,"拽住油纸的一个角","",2.307],
	"batch_flour":[P+Vector3(3.548,.239,-4.312),"蹲下看面口袋","",1.888],
	"batch_tins":[P+Vector3(2.281,.931,-5.617),"数数烤坏的","",2.212]}
const LINES={
	"batch_first":["陈小满|你站那儿别动。","远然|怎么了？","陈小满|我隔老远看见车灯里头两条腿，一跑一跑的。原来还有个人。",
		"远然|放一天半的假。姑父往镇上拉面，回去的时候捎月饼。我搭他的车来接小满。",
		"婶子|小满，最后两盘我给你搭进去了啊。","陈小满|我妈和了面，把油给落了。上车以后想起来，让人从车窗给我扔了一瓶。",
		"远然|你接住了？","陈小满|差点儿。你闻我袖子。","姑父|别催她。门口那块是上炉的，饿了就掰。"],
	"batch_phone":["远然|车把上套个饭盒。凹下去一块，刚好容下大拇指。","陈小满|我们家也有一个，铁皮盖儿。",
		"陈小满|我爸上早班，下了班搁换衣裳的窗台上。我妈去上中班，就从那儿拿。","远然|拿个空饭盒？",
		"陈小满|嗯。有时候里头有纸条，写几号交电费。","远然|就没写过别的？","陈小满|有。去年的纸还粘着呢。我拿指甲抠了半天，上面写着，气门芯。"],
	"batch_ledger":["远然|都八月十四了，还有人赶得上？","婶子|刚过桥那个，你猜他来干啥。","陈小满|他来借个秤，把几家拎的都称了一遍。","婶子|他娘装的。多出来那二两，非说是袋子重。"],
	"batch_hook":["远然|河、湾、月、饼、铺。","陈小满|你少了半个字。往铺字后头找。","远然|一道白，斜着的。","陈小满|原来叫河湾月饼小铺。写完小字，地方不够了。"],
	"batch_crumb":["陈小满|烫。隔着纸。","远然|我这边儿有一颗仁，给你掰过去？","陈小满|别松手就行。","!batch_split"],
	"batch_crack":["远然|我俩手上全是油。","陈小满|你帮我把刘海儿吹起来。","远然|我一口气下去，先把她手里的纸吹跑了。"],
	"batch_two":["远然|你用哪个盖儿？","陈小满|里头那个。外头这个得给你姑父留着。","远然|那我呢？","陈小满|里头那个你先用嘛。"],
	"batch_towel":["远然|板凳底下有人画了两道。","陈小满|小时候我给家里人占座。妈到这儿，爸到这儿。","远然|中间那点儿你坐得下？","陈小满|我坐腿上。中间那个是笸箩。"],
	"batch_stamps":["陈小满|你来挑。要个什么花儿？","远然|最大的。","婶子|花儿大的皮就厚。给你挑馅儿大的。"],
	"batch_dough":["远然|我把手掌往上一比，长了一个指头。","陈小满|往这儿挪一点。","远然|她刚拿手背摁了个小拳头印。两个一碰，面就弹回去了。"],
	"batch_turn":["婶子|下头那盘火小。往外一拉就不吃火了。","陈小满|我妈爱吃软的。给她留几块浅的。","远然|你呢？","陈小满|跟我爸一样。等边上快糊了再拿。","!batch_wait"],
	"batch_baked":["婶子|香不香？","陈小满|刚才在路上还能闻见。待久了，反倒闻不出来了。","远然|我站她旁边。她那只袖子还是香的。"],
	"batch_seeds":["远然|我数出六样。","陈小满|你再数。","远然|五样。","陈小满|嗯。第六样是我刚扔进去的花生米。"],
	"batch_pump":["婶子|那四个都退休了。现在用这个。","!batch_down","远然|呲儿。花就出来了。","陈小满|你再听。","!batch_up","远然|过了好一阵，墙角那根管子也叹了口气。","!batch_back"],
	"batch_ticket":["远然|秋兰。捎。一提。","陈小满|往前翻。","远然|去年是两提。前年……","陈小满|去年我妈写了个二，想给我姥姥也捎一提。我姥姥在外头找人给她带了一提。",
		"远然|那还剩多少？","陈小满|一共三个纸包，在家摆了一溜儿。亲戚来一个，我就赶紧护住一个。","远然|一个人护得住三个？","陈小满|后来我姥姥拿铅笔，挨个写的我的名儿。"],
	"batch_team":["陈小满|十六号还没来？","婶子|早来啦。这张留给他儿子画画。","远然|画啥？","婶子|他爸上班的样子。","陈小满|画出来了？","婶子|一大堆火星子，底下两只鞋。"],
	"batch_weight":["远然|我把盘里的纸袋子拿下来。秤上还多了半两。","陈小满|你看她的手。","婶子|谁的手？","陈小满|您小指头还勾在秤盘上呢。","婶子|哎哟。白搭进去多少。你俩别嚷嚷。"],
	"batch_wrapping":["婶子|这一提你们家自己的。饼放凉了，拿两边的纸对着包。","陈小满|红线给我留长点儿。","远然|又想系个什么？","陈小满|蝴蝶。","!batch_wrap"],
	"batch_tied":["远然|小满把手指头从结里抽了出来。中间留下个小洞。","陈小满|就这么着。能穿根铅笔。"],
	"batch_flour":["远然|面口袋都翻过来用了。","陈小满|这行字是倒的。你拿根粉笔给我。","!batch_chalk","远然|明天夜里，谁回来看见一袋面上写着中秋快乐，千万别告诉他是谁写的。","!batch_back"],
	"batch_tins":["远然|边儿掉在盘里一小块。","婶子|放那儿，不许捡。","陈小满|给你儿子留着？","婶子|那小子从暑假就去他奶奶家了。","远然|她拿指头蘸了一点糖渣，放进自己嘴里。"],
	"moonoven":["姑父|走吧。小满，这一提给你捎哪儿？","陈小满|我爸下班，我妈上班，就在换衣裳的窗台底下错过去。","远然|给他们搁窗台上？",
		"陈小满|行。我把家里那两个名字都写上。","远然|那少一个。","陈小满|我？","远然|我掏出铅笔。她拿手托着那包月饼，等我写。",
		["写陈小满，送到她自己手上。","写三个人，放在换班的窗台。","batch_me","batch_them"]],
	"batch_me":["!batch_her","远然|陈小满，收。","陈小满|等一等。","远然|我写错了？","陈小满|你去那头，叫一下我的名字。让我走过去取。",
		"!batch_road","远然|我抱着那一提，真往桥那边走了几十步。","远然|陈小满——","陈小满|来了。","远然|她跑起来了。","!batch_waiting"],
	"batch_them":["!batch_all","远然|我把她的名字添在最底下。","陈小满|写大一点儿。上头两个都不戴眼镜。","远然|还写啥？",
		"陈小满|中间留个空，写上，等我。","!batch_road","远然|这会儿去，来得及吗？","陈小满|来得及。我给他们俩都报早了五分钟。","远然|她把红暖壶搁腿中间，两只手搭在纸包上。","!batch_waiting"],
	"batch_home":["陈小满|过节好，远然。","远然|我都等到车拐过弯儿了，才也喊了一声。","!batch_fold"],
	"batch_flat":["!loft_day"]}

var land=Site.new()
var bake=Oven.new()
var tie=Twine.new()
var halves=Share.new()
var pose=[]

static func valid(r):
	var last=r.get("batch_at",0)
	if not last is int or last<0 or last>=Site.START.size():return false
	if r.get("batch_for","") not in ["","me","them"]:return false
	return Oven.valid(r) and Twine.valid(r) and Share.valid(r)

func offer(g,ids):
	if g.phase!="moonoven" or not land.running:return
	for id in TARGETS:
		if id=="moonoven":continue
		if id=="batch_turn" and g.read.has("batch_gold"):continue
		if id=="batch_wrapping" and g.read.has("batch_knot"):continue
		if id=="batch_crumb" and g.read.has("batch_piece"):continue
		if not g.read.has(id) or id in ["batch_pump","batch_turn","batch_wrapping","batch_crumb"]:ids.append(id)

func recall(g,id):
	var r=g.read
	match id:
		"dorm":
			g.timeline+=g.story.batch_first.duplicate()
		"batch_turn":
			if r.has("batch_oven"):g.timeline=["陈小满|我给你关了。还照刚才那样摆着。","!batch_wait"]
			elif r.has("town_oven"):g.timeline[2]="远然|还爱吃你爸给你挑出去的糊边儿？"
		"batch_team":
			if r.has("pouch_laces"):
				g.timeline=["陈小满|你刚才给谁系的呀？","婶子|十六号呀。他儿子画的。","远然|那一大堆是啥？","婶子|火星子。等下了夜班，他爸爸顺路带回去。"]
		"batch_ticket":
			if r.has("town_tray"):g.timeline.insert(2,"远然|这就是你说的，一包饼出去绕一大圈，又回来了？")
		"batch_wrapping":
			if r.has("batch_paper"):g.timeline=["陈小满|夹子还在。你扶好了我再撒手。","!batch_wrap"]
			elif r.has("town_tray"):g.timeline[2]="远然|还藏在底下，等着人夸？"
		"batch_stamps":
			if r.has("town_cake"):
				var motif=LINE_VARIANTS.mould[1][r.town_cake]
				g.timeline=[LINE_VARIANTS.mould[0]%motif,"婶子|你们前脚走，我后脚就给它搁房梁上了。","陈小满|咋又拿下来了？","婶子|有个孩子从早上起就守着问，您家卖不卖木头？"]
		"batch_baked":
			var verdict=Oven.result(r.batch_gold)
			if verdict=="both":
				g.timeline+=["陈小满|这盘我跟我爸分。给我妈留另一盘。","远然|你不看就知道？","陈小满|嗯。你往出拉的时候，我摸了一下。"]
			elif verdict=="dark":
				g.timeline+=["陈小满|这一炉，全是我跟我爸爱吃的。","远然|那你妈呢？","陈小满|泡牛奶。早上不让她拧煤气了，我给她热。"]
			else:
				g.timeline+=["远然|都还软着。","陈小满|正好，给我姥姥多装两块。","远然|那你爸呢？","陈小满|他都等了一个夏天了。明儿给他搁锅上焙焙。"]
		"batch_tied":
			g.timeline+=["陈小满|底下好。拎回家，第一件事得把它倒过来。"] if r.batch_knot=="bottom" else ["陈小满|好看。隔条街就看得见。"]
		"batch_crack":
			if r.batch_piece=="hers":g.timeline.push_front("陈小满|你怎么知道我就爱掰开先抠这颗核桃？")
			elif r.batch_piece=="mine":g.timeline.push_front("远然|我正要往嘴里放。小满一摊手，我又退了回来。")
			else:g.timeline.push_front("陈小满|先吃半块。掉在纸上那颗最后分。")
		"batch_me":
			if r.get("batch_knot")=="bottom":g.timeline.insert(g.timeline.size()-1,"远然|她跑得急，接过去第一件事，还是翻过来看了看底下。")
			if r.get("town_reply")=="call":g.timeline.insert(g.timeline.size()-1,"陈小满|比上回喊得响多了。")
		"batch_them":
			if r.get("batch_piece")=="paper":g.timeline.insert(g.timeline.size()-1,"远然|我手里捏着一小包折了四道的纸。核桃仁，谁也没舍得吃。")
		"loft_bed":
			if r.get("batch_for")=="me":g.timeline+=["远然|小满，信箱还用吗？","陈小满|那张写着陈小满收的纸，我姥姥把名字剪下来，糊在我柜子上了。","陈小满|现在谁回家拿袜子，先得管我叫一声。"]
			elif r.get("batch_for")=="them":g.timeline+=["远然|中秋那天，你赶上没？","陈小满|我到的时候，窗台上摆着三个月饼。","远然|凉了吧？","陈小满|没凉。饭盒里那张条儿上，我爸又给我提前了五分钟。"]
		"loft_bun":
			if r.get("batch_for")=="me":g.timeline.append("陈小满|你叫一声试试。那天你喊得我一路上都能听见。")
		"loft_pear":
			if r.get("batch_for")=="them" and not r.has("loft_keel"):g.timeline.insert(1,"陈小满|这回我写真的点儿了。你看我妈，提前一个钟头就来了。")

func focus(g,cam,at,fov):
	if pose.is_empty():pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(P+cam-Vector3.UP*1.58,P+at,fov)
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
	pose.clear()

func event(g,id):
	match id:
		"wait":
			bake.begin(g)
			return true
		"wrap":
			tie.begin(g)
			return true
		"split":
			halves.begin(g)
			return true
		"blue":
			focus(g,Vector3(3.27,2.469,-5.891),Vector3(3.217,2.452,-6.375),45.)
			land.laces.show()
		"chalk":
			focus(g,Vector3(3.52,.498,-3.859),Vector3(3.548,.219,-4.312),43.)
			land.chalk.show()
			g.snd.fx("paper",-20.,1.631)
		"down":
			focus(g,Vector3(.274,1.355,-4.451),Site.PRESS+Vector3.UP*.094,51.)
			g.snd.fx("pump_back",-14.,.91)
			land.compress=1.
		"up":
			g.snd.fx("pump_back",-19.,.63)
			land.compress=.0
		"back":back(g)
		"her","all":
			g.read["batch_for"]="me" if id=="her" else "them"
			land.label(g.read)
			focus(g,Vector3(4.311,1.334,4.254),Site.CART+Vector3.BACK*.035,42.)
			g.snd.fx("greasepaper",-13.,.844)
		"road":
			if g.read.batch_for=="me":focus(g,Vector3(2.936,1.613,3.22),Vector3(-7.576,1.587,2.385),59.)
			else:focus(g,Vector3(-.444,1.588,4.511),Vector3(-1.921,3.152,-.714),62.)
		"waiting":
			back(g)
			g.play_lines("batch_home" if g.ui.home.active else "batch_flat")
			return true
		"fold":
			g.pending="moonoven"
			g.saves.save(g)
			g.ui.home.open(g,true)
			return true
	return false
