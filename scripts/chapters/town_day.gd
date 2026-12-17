extends RefCounted
# The three-wheeler waits. Nothing on the street is a prerequisite for catching it.
const Street=preload("res://scripts/world/town_lane.gd")
const P=Street.P
const TARGETS={
	"longstreet":[P+Street.STOP,"问小满逛够了没","街东头的三轮还等着。还有两条路通后院，粮站门洞和馍房。",2.39],
	"town_bowl":[P+Vector3(-10.37,.937,-2.785),"挪一挪青花碗","",2.443],
	"town_vat":[P+Vector3(-6.491,1.073,-2.711),"辨一辨豆腐上的印子","",2.423],
	"town_steam":[P+Vector3(-12.163,1.168,-5.262),"等锅边的雾散一散","",2.516],
	"town_bench":[P+Vector3(-7.341,.527,.497),"找找以前那个豁口","",2.158],
	"town_mould":[P+Street.BOARD,"借个木头模子","",2.278],
	"town_tray":[P+Vector3(.289,.994,-3.213),"听听铁皮盘子","",2.442],
	"town_oven":[P+Vector3(-3.665,1.146,-5.346),"看炉膛里那一点亮","",2.538],
	"town_board":[P+Street.BLACKBOARD,"念一念小黑板","",2.192],
	"town_cactus":[P+Vector3(9.546,1.252,-2.63),"数仙人掌上的花","",2.072],
	"town_crate":[P+Vector3(3.681,.769,-1.71),"看看泡沫箱里结了什么","",2.313],
	"town_doctor":[P+Vector3(6.546,1.022,-6.422),"和大夫打招呼","",2.647],
	"town_drawers":[P+Vector3(8.38,1.485,-7.434),"沿着柜子念下去","",2.63],
	"town_flags":[P+Vector3(4.228,1.346,-7.924),"蹲到锦旗下面","",2.566],
	"town_wait":[P+Vector3(4.122,.55,-5.156),"坐到那条长凳的最里面","",2.393]}
const LINES={
	"town_arrive":["!town_day","远然|下山碰上我姑父往镇上拉货。车斗里有两把小板凳。","陈小满|你还挺照顾我。给我挑了个高的。","远然|那你咋还站着？",
		"陈小满|你回头看一眼。","远然|长街上有个小板凳，四条腿朝天。","姑父|丢不了。他们都认得。回去给我捎上啊。","!town_free"],
	"town_bench":["远然|那条长凳我在底下钻过。坐上去的人，一人发一个号码。","陈小满|你坐底下怎么发？","远然|写好了，粘人鞋底上。","陈小满|哦。你这么小就让人家排队。",
		"远然|有一阵子，全镇人都晓得谁买豆腐插队。我奶奶排第一个，天天第一个。","陈小满|你奶奶怕你在底下挨踩吧。"],
	"town_bowl":["远然|小时候我踮着脚，只够得着这只碗。","陈小满|碗底一圈蓝的。你看，白的快往下掉了。","!town_drip"],
	"town_vat":["陈小满|水底下这块，怎么跟你穿的秋衣一个花？","远然|拿大块纱布裹着压，压完了留的。","陈小满|你不是说领我来看卤水吗？","远然|你问。","师傅|早上四点半，来得及。",
		"远然|我问了他十年，十年都没起来过。","陈小满|那算了。你们河湾的鸡也还没起来呢。"],
	"town_steam":["师傅|往旁边站站，一会儿该看不见你俩了。","远然|一大股热气过来。小满还真没了。","陈小满|我在这儿。","远然|我知道。","陈小满|知道还在这儿乱抓。","远然|她把我抓住的那点袖子往前送了送。"],
	"town_mould":["婶子|试炉子的面，俩人一人一团。花样在案板上。","陈小满|我也能来？","婶子|你给我看牢他。去年他把面塞把儿眼里，拿筷子掏了一下午。","!town_press"],
	"town_tray":["!town_tin","陈小满|这音儿，跟我们家一模一样。","远然|你妈也做月饼？","陈小满|我妈原来做。那年中秋，她借人家一个炉子，烤了四十多斤。","远然|这么多，卖了多少？",
		"陈小满|叫她拿去还人情了。后来有人来家里坐，桌上还是她那包，红绳没拆。","远然|怎么认出来的？","陈小满|绳子是我系的。把蝴蝶结系在底下，等人来夸我。"],
	"town_oven":["婶子|那俩黑的，特意留的，别给我扔了。","远然|她儿子上初一，爱吃糊边。","陈小满|我爸也爱吃糊的。家里有一回摊饼，我一翻身，看见他把我那张换了。","远然|又拿好的给你了？","陈小满|嗯。我也爱吃糊边。"],
	"town_crate":["远然|老大夫的菜种在装冰棍的箱子里。搬个家，整块地都能带走。","陈小满|我姥姥也拿这个种过南瓜。",
		"远然|结了几个？","陈小满|零个。楼底下卖馒头的说她那根藤爬到房顶，把他家电视挡得没台了。","远然|她信了？","陈小满|她就等他找上来。后来我们天天有剩馒头拿。"],
	"town_board":["陈小满|星期三休息。底下那一行字谁加的？","远然|他闺女。以前一到礼拜三，老有人去她学校找。","陈小满|有事去家里找。","远然|过两天他又嫌家里忙，叫我替他擦了。下个礼拜三，字又有了。"],
	"town_wait":["远然|这条凳子从前不靠墙。坐到最里面，脚碰不着地。","陈小满|谁带你来的？",
		"远然|奶奶。她说当时抱着我，挨家的借，凑足二百块钱才坐上车。说是有条狗追我。","陈小满|你还记得那条狗吗？",
		"远然|一点都想不起来。我记得有只大白鹅，一路追到桥底下。我跑丢了一只凉鞋。","陈小满|那先记鹅。狗那一段，回去问问奶奶。"],
	"town_flags":["远然|有一面比别的矮半截儿。金穗子，叫谁编成麻花了。","陈小满|你蹲下。还得再低点儿。","陈小满|二年级。有个礼拜三，我妈来接我。从这儿往外瞅，你看能不能认出来。","!town_low","!town_shoes","!town_now",
		"远然|怎么一个人穿了两样鞋？","陈小满|后街积水，我妈跟她们车间的阿姨就一双胶靴。两个人分了。","远然|那还得湿一只。","陈小满|那边墙根儿有一溜砖。布鞋踩砖，胶靴踩水。",
		"远然|你呢？","陈小满|我在当间。她俩一人拽我一只胳膊，数到三，嗖。","陈小满|我小时候，巴不得那条街再长一点儿。","远然|她把门槛底下几块砖指给我看。",["你踩砖。我从底下扶你。","咱俩也数到三，一起往下跳。","town_brick","town_water"]],
	"town_brick":["!town_steady","陈小满|你扶着点儿。砖松了。","远然|我伸了一根指头过去。她攥着，倒着走。","远然|走完那几块儿，她蹲下来，把最远的那块往我跟前挪了挪。","陈小满|换你。"],
	"town_water":["!town_wet","远然|一、二……","陈小满|三！","远然|她抢了半拍。我的裤子上多了个泥点儿。","陈小满|你给我也来一下。","远然|我在她鞋边上蹭了蹭。她说不行，要一样高。"],
	"town_drawers":["远然|陈皮。桔梗。黄芪。","陈小满|陈皮，陈小满。","远然|哪格？","陈小满|不在了。她小时候老在这儿给人搭手，有一格专门放作业。","远然|你来过？","陈小满|我要说我见过你，你信不信？"],
	"town_doctor":["老大夫|小满，抽屉拉不开了。","陈小满|您往上托着使劲儿。","!town_draw","远然|他从里头拈出一枚铁皮书签。上头写着陈小满，二年级。","老大夫|我说怎么老卡呢。","远然|你俩……",
		"陈小满|我妈从前接活儿，来回得倒两趟车。下了学我就上这儿等。","远然|等到几点？","陈小满|没钟。等到这条街上隔着门喊，最后一锅豆腐啦。","远然|早知道我上里头来玩。","陈小满|你来过。你奶奶进来找你，你就蹲人家凳子底下。","!town_known"],
	"town_cactus":["!town_detail","远然|一朵，两朵。第三朵怎么有个别针。","陈小满|那朵是布的。我给缝的。","远然|这么高兴？","陈小满|我说等它开花，我妈就来接我。大夫说它快十年没开了。","陈小满|后来我妈来了。她走到门口，隔着一院子冲我喊，你看，开了吧。",
		["我站到门口。小满，你看。","替她把歪了的别针别好。","town_across","town_pin"]],
	"town_across":["!town_calls","远然|小满，你看，开了吧。","陈小满|哎！","远然|隔壁装车的、扫地的、扒蒜的，全扭头过来看。","陈小满|再喊一声。我刚才答应早了。","远然|小满。","陈小满|哎。","!town_return"],
	"town_pin":["!town_quiet","远然|别针锈住了，我拿指甲拨了半天。","陈小满|别动。","远然|她伸手，在我拇指上轻轻一弹。一根黄色的小刺落到鞋面上。","陈小满|你看，底下是我妈给锁的边。","远然|线头在里面，掀开那一瓣才看得见。","!town_return"],
	"longstreet":["姑父|凳子给送回来了。走不走？",["往回走吧。","再等我俩一会儿。","town_leave","town_stroll"]],
	"town_stroll":["!town_again","姑父|不急，我去给三轮灌口气。","陈小满|刚才咱们走哪边儿了？"],
	"town_leave":["!town_home","陈小满|等下，你别坐那把。","远然|我刚才看了，没摔坏。","陈小满|我想坐那把。颠过那道沟的时候，看得见院儿里。",
		"远然|车斗里多了个搪瓷缸子，满满一缸肥皂沫。","姑父|你妹妹交待的。铁丝给你拧好了，一人一个。","!town_cart","!town_bubbles",
		"陈小满|我小时候使劲儿吹，怎么也吹不出这么大。","远然|坐回来的时候，我姑父就逗我。他说我一吹，车就往前跑。","陈小满|你信啦？","远然|过了桥一直是上坡。回回吹得我眼前发黑。",
		"姑父|前头有个坎儿，俩手扶好。","!town_then"]}
var lane=Street.new()
var south=preload("res://scripts/chapters/three_oclock.gd").new()
var flags=preload("res://scripts/play/pennants.gd").new()
var ride=preload("res://scripts/play/slipstream.gd").new()
var game=preload("res://scripts/play/shops.gd").new()
var hinted={}
var pose=[]
var delay=.0

func enter(g):
	lane.enter(g)
	south.land.enter(g)
	south.shown.clear()
	south.last=3.3
	delay=4.6
	hinted.clear()
	game.table(g)
	g.ui.tip("对街门洞通着个院子。    N   看看附近    东头有回去的三轮。",6.4)

func leave(g):
	flags.land.leave(g)
	ride.road.put_down(g)
	lane.leave(g)

func offer(g,ids):
	if g.phase!="longstreet" or not lane.entered:return
	south.offer(g,ids)
	for key in TARGETS:
		if key=="longstreet":continue
		if key in ["town_mould","town_bowl"] or not g.read.has(key):ids.append(key)

func visible_from(g,key):
	if key in south.TARGETS:return south.visible_from(g,key)
	if key=="town_alarm":return lane.entered and g.player.position.z< -2.63
	if key=="town_sandal":return lane.entered and g.player.position.z< -4.679
	if not lane.entered or not TARGETS.has(key):return true
	var p=g.player.position-P
	if key in ["longstreet","town_bench"]:return p.z>.0
	if key in ["town_doctor","town_wait","town_drawers","town_flags"]:return p.z< -4.
	if key in ["town_board","town_cactus","town_crate"]:return p.z<.13 and p.z> -4.04
	return p.z<.01

func recall(g,id):
	var r=g.read
	match id:
		"town_mould":
			if r.has("town_cake"):g.timeline=["婶子|再挑个花儿？前头的也还没上炉，随你换。","!town_press"]
		"town_bowl":
			if r.has("town_music"):g.timeline=["!town_drip"]
		"town_board":
			if r.has("clinic"):g.timeline.push_front("陈小满|果然，那个「三」。你不用躲。村口那张我还没告诉奶奶。")
		"town_wait":
			if r.has("town_doctor"):g.timeline+=["远然|你就坐这儿？","陈小满|嗯。脚悬着，够不到地。你在底下给我画了一双鞋。"]
		"town_doctor":
			if r.has("town_drawers"):g.timeline[5]="远然|还真有你的抽屉。"
			if r.has("town_bench"):g.timeline.insert(g.timeline.size()-1,"陈小满|我低头一瞧，左脚第八，右脚第九。你说我两只鞋不是一家的。")
		"town_bench":
			if r.has("town_doctor"):g.timeline+=["陈小满|两张纸我拿回去都洗烂了。八跟九，分给我俩脚丫的。","远然|……你真排过？"]
		"goodbye":
			if r.has("town_reply"):
				var idx=g.timeline.find("!photo_reply")
				if idx<0:return
				var echo=["远然|我站到门对面。小满！","陈小满|哎！","远然|这回答应得正好。"] if r.town_reply=="call" else ["远然|书摊上那朵布花，线头也藏在最底下。","陈小满|过几天你还去镇上吗？给我带个话。花我看了，开得挺好。"]
				g.timeline=g.timeline.slice(0,idx)+echo+g.timeline.slice(idx)
		"husk_ledge":
			if r.has("town_breeze"):
				g.timeline+=["陈小满|刚才黄黄从哪儿上来的？","远然|我领你看。","陈小满|咱俩就别钻了。你看那一小块儿，玉米叶子还在动。"]
		"rain_join":
			if r.has("town_steps"):
				var memory=["远然|她拿伞尖把水底下一块碎砖拨了拨。","陈小满|我先扶你。上回你答应的。"] if r.town_steps=="brick" else ["陈小满|先说好，这次谁也不许抢着数三。","远然|我把裤腿卷到膝盖。她也卷，非得比我高一指头。"]
				g.timeline+=memory
		"town_flags":
			if r.has("town_doctor"):g.timeline[2]="陈小满|我把作业搁抽屉里那年。有个礼拜三，我妈来接我，你替我认认。"
		"husk_step":
			if r.has("town_steps"):
				g.timeline.push_front("陈小满|慢点，门口有块砖会动。我扶你。" if r.town_steps=="brick" else "远然|她抬起裤腿。回来的时候，两个泥点儿已经是一个颜色了。")
		"swipe":
			if r.get("town_breeze")=="pair":g.timeline.insert(1,"陈小满|你妹妹那两个圈儿借我用两天。我妈说一个泡里头再装一个，得拿给她亲眼看看。")
		"lastglass":
			if r.has("town_cake"):
				var i=g.timeline.find("!answer_group")
				if i>=0:g.timeline.insert(i,game.LATER[r.town_cake])

func event(g,id):
	match id:
		"free":g.ui.tip("街东头有车等着。   N   看看街两边",6.7)
		"drip","press":
			game.begin(g,id)
			return true
		"tin":g.snd.fx("tin",-16.,.783)
		"draw":g.snd.fx("slide",-17.,.636)
		"known":
			if g.read.has("town_music"):
				g.timeline+=["陈小满|你拿那碗磕桌子的时候，我一下就想起来了。","远然|当，当，嗒。","陈小满|当。还有一下呢。"]
		"detail":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			g.girl.hide()
			g.hold_view(P+Vector3(9.502,-.156,-1.911),P+Vector3(9.555,1.345,-2.639),38.)
		"calls":
			g.read["town_reply"]="call"
			g.girl.show()
			lane.companion.start(g,P,Vector3(8.337,.0,-1.473))
			g.hold_view(P+Vector3(6.717,.0,.349),P+Vector3(8.629,1.31,-1.67),47.)
			g.girl.rotation.y=atan2(g.player.position.x-g.girl.position.x,g.player.position.z-g.girl.position.z)
		"return":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.focusing=false
			g.girl.show()
			pose.clear()
		"quiet":g.read["town_reply"]="pin"
		"again":
			g.pending="longstreet"
			g.read.erase("longstreet")
		"shoes":
			flags.begin(g)
			return true
		"steady":
			g.read["town_steps"]="brick"
			g.snd.fx("step",-15.,.772)
		"wet":
			g.read["town_steps"]="water"
			g.snd.fx("paddle",-17.,1.12)
		"bubbles":
			ride.begin(g)
			return true
		"then":g.timeline=g.story.field_jump.duplicate(true)
		"home":
			g.snd.fx("chain",-21.,.773)
			if g.read.has("town_cake"):g.timeline.insert(g.timeline.find("!town_cart"),game.LEAVING[g.read.town_cake])
			if g.read.has("town_wait") and not g.read.has("creek_way"):g.timeline.insert(g.timeline.find("!town_cart"),"远然|那会儿我还在想那只鹅。到底是左脚的鞋，还是右脚的？")
	return false

func tick(g,dt):
	if ride.road.on_road or flags.land.active:return
	lane.tick(g,dt)
	south.tick(g,dt)
	if g.ui.game or g.ui.caption!="" or g.focusing:return
	delay=maxf(.0,delay-dt)
	if delay>.0:return
	var pos=g.player.position-P
	var s=""
	if pos.z< -4.97 and pos.x>3.0 and pos.x<6.8 and not g.read.has("town_sandal"):s="陈小满    左边长凳底下还拴了个什么，你低头。"
	elif pos.x< -5.76 and pos.z< -2.884 and not g.read.has("town_alarm"):s="陈小满    压豆腐的案板上，你看看那根红针。"
	elif pos.x< -5.48 and pos.z<.0:s="陈小满    门口那只碗，你替他接一下。"
	elif pos.x> -5.48 and pos.x<2.4 and pos.z<.2:s="陈小满    你挑一个。下一个我来。"
	elif pos.x>5.4 and pos.z<.34:s="陈小满    还在呀……我还以为冻死了。"
	elif pos.x>9.8 and pos.z>1. and pos.z<6.:s="姑父    凳子我收着了，你俩还逛不逛？"
	if s=="" or hinted.has(s):return
	g.ui.tip(s,3.47)
	hinted[s]=true
	delay=7.2
