extends RefCounted
# A shoulder camera borrowed from the county wedding studio, summer 2001.
# Only the game viewport is recorded. No system camera, microphone, or network.
const Street=preload("res://scripts/world/village.gd")
const Reel=preload("res://scripts/play/three_seconds.gd")
const P=Street.P
const TARGETS={
	"village":[P+Vector3(-2.197,1.214,-5.39),"试试奶奶家的锁","过小铁桥，找左手那扇木门。钥匙挂在门檐下。",2.687],
	"apricot":[P+Vector3(-1.609,1.57,-15.833),"问小满要不要上坡","巷子最里头有块木牌。先上坡也行。赶车前还能回来，掀帘进北屋。",2.767],
	"hill":[P+Street.VIEW+Vector3(.112,.646,.063),"挨着她坐一会儿","上完石阶朝右拐。长凳上放着两瓶沙棘汁。",2.45],
	"noon_bus":[P+Vector3(-2.87,2.898,9.535),"看看几点往回走","",3.44],
	"parcel_shop":[P+Vector3(6.708,1.279,15.272),"替奶奶捎个包袱","",2.902],
	"ice_box":[P+Vector3(6.637,.84,9.577),"拉开冰柜门","",2.34],
	"screen_pay":[P+Vector3(7.44,1.6,11.064),"翻翻门上的赊账本","",2.183],
	"shoal":[P+Vector3(4.568,.181,7.349),"用竹筛子捞鱼","",2.964],
	"river_rail":[P+Vector3(-1.766,1.032,4.441),"碰一碰铁栏杆","",2.47],
	"clinic":[P+Vector3(2.277,1.458,-1.477),"认一认通知上的笔迹","",2.382],
	"red_loop":[P+Vector3(-1.983,2.376,-4.211),"摘下红绳上的钥匙","",2.186],
	"wrong_address":[P+Vector3(2.321,1.172,-7.349),"敲隔壁的门","",2.34],
	"shells":[P+Vector3(-5.787,.051,-5.42),"和黄黄踩镰豆","",2.712],
	"sunshower":[P+Street.GARDEN,"捏住水管口","",2.536],
	"sprouts":[P+Vector3(-9.848,1.599,-4.398),"向日葵朝着哪边","",2.364],
	"bucket":[P+Vector3(-11.71,.511,-1.875),"铲斗里盛着什么","",3.277],
	"fruit":[P+Vector3(-4.588,1.711,-2.579),"树上的杏","",2.32],
	"video_call":[P+Vector3(-7.113,.61,-8.322),"接起小凳上的电话","",2.416],
	"summer_window":[P+Vector3(-6.653,1.674,-9.614),"看一眼冬天贴的窗花","",2.219],
	"screen_door":[P+Vector3(-8.772,1.259,-9.643),"看看纱门后的划痕","",2.273],
	"baked_potato":[P+Vector3(-5.191,.636,-9.058),"找盆底下扣着的东西","",2.161],
	"turnout":[P+Vector3(-1.46,6.411,-29.136),"扶一下小满","",2.416],
	"incense":[P+Vector3(.0,10.871,-45.143),"看一眼香灰","",2.365],
	"birds_eye":[P+Vector3(-5.065,10.582,-39.204),"从高处认一认我家","",2.712],
	"carved":[P+Vector3(7.069,11.034,-42.182),"树干背面的箭头","",2.288]}
const AT_HOME=["shells","sunshower","sprouts","bucket","fruit","video_call","summer_window","screen_door","baked_potato"]
const REPEAT=["shells","sunshower","shoal"]
const LINES={
	"summer_window":["陈小满|站着别动。你脸上开了朵花。","远然|都晒成粉的了。",
		"陈小满|我也会剪。剪完展开才知道，呀，剪成八张了。","远然|拿根线串起来呗。","陈小满|就是嘛。我家到现在还挂着那八条鱼。",
		"远然|我学她，把眼睛凑过去。玻璃那头，奶奶拿一双筷子，在我们俩中间比了比。"],
	"summer_text":["!north_msg","远然|七月二十六。王杰说有个活，得我去一趟学校。","远然|门房玻璃上贴了半张稿纸。",
		"暑假启事|照相馆替学校录校庆带子。愿意带我们去你家看看的，找高三年级李佳。",
		"远然|下面好多人写着愿意。去掉练笔的，还剩俩。","陈小满|排第二的，抬一下头。","!north_meet",
		"远然|你怎么在这儿？","陈小满|我排第一呀。","远然|人家不是让签名吗，你写个「远然」干吗？",
		"陈小满|那你拿手指头擦了吧。铅笔。","远然|算了，我手脏。",{"shallow":"陈小满|你说那条能挽起裤腿走过去的河，真有啊？"},
		"远然|这么沉的机器，王杰肯让你背出来？","陈小满|他爸肯。让我替他捎壶醋。","陈小满|一盘带子，前头全是人家结婚的。剩半分钟，拍一回数三下。",
		"陈小满|我先去的姥姥家，她家那条街全改成车库了。站了一早上，三秒都没拍出来。",
		"远然|那你想拍什么？","陈小满|你那条河。","陈小满|我跟我妈说了，五点四十坐末班回来。你去不去？",
		["今天就走。我给奶奶打个电话。","今天得跟我爸送货。礼拜天行吗？","same_bus","at_work"]],
	"same_bus":["远然|门房大爷把电话推给我。一块钱，话别太多。","奶奶|来几个？","远然|就两个。","奶奶|哦。那我再洗六个。",
		"远然|奶奶接着说了好一阵。大爷扭过头去，在报纸上找上个月的彩票号。","!village_day",
		"陈小满|远然！你别光顾着跟司机说话，镜头盖落座上了！","远然|我去追。","陈小满|我给你拿了。在你书包带上系着呢。",
		"陈小满|桥这边，你想从哪儿拍起？","!north_tip"],
	"at_work":["!north_stay","远然|她把镜头盖在手指上绕了好几圈。","陈小满|那就礼拜天。今儿我先去拍我姥姥家的车库。",
		"远然|有张货单，收货人写的是向阳照相馆。傍晚六点，小满坐在箱子上，一遍一遍地倒带。",
		"陈小满|来。正缺一个人听。","远然|她姥姥在画外头报了个菜名。她听了三遍，没听清。",
		"陈小满|听出来没？","远然|过油肉。","陈小满|那你抽空给我补一顿吧。",
		"父亲|小然，借人家根圆珠笔。","远然|我爸把送货单翻过来，描了条道。桥上画了一辆很小的车。",
		"父亲|礼拜天那趟不走大路。要搁原来等车那儿，光能听个响。",
		"陈小满|叔，我拿这个去。您交啥？","父亲|给我那张蓝的。垫底下那张。",
		"!village_day","远然|礼拜天早晨，桥头风大。她把我爸画的路夹在头发上了。",
		"陈小满|我差点没认出来。","远然|桥啊？","陈小满|你啊。你还有件红衣裳。","!north_tip"],
	"noon_bus":["站牌|县汽车站，河湾。末班 17:40。","远然|售票员说把回去的钱留好，别买了冰棍。","陈小满|我是看这儿。",
		"陈小满|你以前每周日就从这个站走？","远然|小学那会儿。","陈小满|那我知道奶奶家是哪一家了。",
		"远然|你知道啥？","陈小满|从门口能看见你上车的那一家。"],
	"parcel_shop":["店主|小然？替你奶奶把这包捎走。你姑托班车带来的。","远然|这上面可没写我奶奶。","店主|你再念念。",
		"远然|收件人，黄黄。","陈小满|谁呀？","店主|有个小子，托他姑拿做剩下的雨布给狗缝了四只鞋。",
		"陈小满|好啊远然。你说鞋样是给你妹妹描的？","!north_parcel"],
	"ice_box":["店主|两根绿豆的？","远然|嗯。","陈小满|要一个双棒，掰开就行。","远然|你不吃绿豆的？",
		"陈小满|里头有三包冻饺子，你往下掏掏。","远然|我找着了。掰歪了，哪半给你？",
		["这边大。拿稳点。","我从小就吃短的那半。","long_half","little_half"]],
	"long_half":["陈小满|大的要化得慢一点。","远然|我说呢，你还剩那么长。","陈小满|我在等你吃完。帮我把这个头咬掉。","!north_ice"],
	"little_half":["陈小满|我不信。","远然|你看，刚好四口。","陈小满|你再说一遍。","远然|刚好四口？",
		"陈小满|我录下了。回去给你妹妹听听，问她是不是真的。","!north_short"],
	"screen_pay":["店主|把那张整的装起来。三毛钱还用找？","远然|那先记我奶奶账上。","陈小满|这两页怎么都是他呀？",
		"店主|他奶奶说，小孩买冰棍，一天一根。","远然|有一阵我妹不在家，我拿她的名字也买。","店主|这我还用你教？你看看背面。",
		"陈小满|然然两根。妹妹存一根。","远然|你笑什么？","陈小满|没。第一次听人这么叫你。"],
	"shoal":["陈小满|谁把漏勺搁河边呢？","远然|我的。小时候拿回去，奶奶说我把鱼汤全漏了。","陈小满|青石头边上！动了，看见没？","!north_fish"],
	"river_rail":["!north_rail","远然|以前的桥只到我这儿。","陈小满|你站直了，再比一次。","远然|奇怪，还是到这儿。","陈小满|桥也长高了。",
		"远然|河对岸有个穿蓝校服的小孩，踮着脚，正够这根栏杆。","陈小满|你在冲谁摆手？"],
	"clinic":["远然|周三休息。三年级我把脚崴了，背我的大爷说，挑得真准。","陈小满|这是你写的？",
		"远然|以前大夫让我写个大的，我就照药盒上的字描。","陈小满|跟你在黑板报上写的「三」一样，中间那横格外短。","远然|你别告诉奶奶。"],
	"red_loop":["远然|我摸了半天。","陈小满|往左。还往左。","远然|你来过我家？",
		"陈小满|你奶奶嗓门那么大，我站在门房外头都听见了。你那会儿忙着往我这边看。","!north_key"],
	"wrong_address":["远然|奶奶，开门！","陈小满|你喊早了。","远然|……她家以前确实在右边。",
		"陈小满|你以前是从坡上往下走的吧。","远然|我还以为我记错了。","陈小满|记错了也没啥。我到现在还把我姥姥家的门画反。","!mill_unlock","远然|还没来得及敲第二下，门开了。","奶奶|门又没锁。自己进！"],
	"village":["!north_unlock","!north_open","远然|黄黄！怎么还认得我？","陈小满|它闻的是你手里的袋子。",
		"远然|奶奶在隔壁压面。她把电话机从窗户里牵出来了。线不够长，板凳下头垫着两块砖。","陈小满|别急着去坡上。你当我来这儿就是来交作业啊？",
		"远然|那你来干什么？","陈小满|来你家玩啊。","!north_yard"],
	"shells":["陈小满|这一地，踩了不要紧吧？","远然|我小时候磨磨蹭蹭不回屋，奶奶就把豆荚铺开，哪里响，人就在哪儿。",
		"陈小满|那我能藏哪儿去？","远然|站着别动。黄黄，找她！","!north_beans"],
	"sunshower":["远然|这截水管你别小看。天气好，我拿它架过一座桥。","陈小满|要我站哪边？","远然|背朝太阳。机子拿高点儿。","!north_hose"],
	"sprouts":["陈小满|我问过生物老师，向日葵晚上怎么转回去。","远然|她咋说？","陈小满|说先记住这题考什么。",
		"远然|那你问我？","陈小满|别回头。咱俩装成往外走。","!north_turn"],
	"bucket":["远然|原来我爷爷开挖机。铲斗舍不得卖，翻过来搁院里接雨水。",
		"陈小满|要不就拍它？上头还有个我。","远然|那是倒影。","陈小满|我当然知道。我得站在哪儿，才能把你也装进去？"],
	"fruit":["远然|小时候在这儿掰杏吃，我和我妹一人一半。","陈小满|核呢？",
		"远然|谁赢了谁拿走，去跟邻居家的小孩换卡。","陈小满|我还以为你要说，埋下去，长成了旁边那棵树。",
		"远然|那棵是我爷爷赶集买的。回来就一根棍儿，我奶奶差点拿它去钩窗帘。"],
	"video_call":["!north_call","奶奶|是我。我在隔壁压面。小满来了没有？",{"know_name":"远然|……您咋知道她叫啥？"},
		"陈小满|奶奶好。","奶奶|哎，小满好。让他给你拿个碗。我张着两手的面粉，电话是叫人给我举着的。",
		{"meal_plan":"奶奶|他昨天就问我，家里万一来个叫小满的同学，该做啥饭。"},{"meal_guess":"陈小满|他昨天就知道我要来？"},
		["我想过。没敢问你。","奶奶，电话里头有杂音。","yesterday","signal_bad"]],
	"yesterday":["!north_secret","陈小满|那你早点问啊。","远然|早多少？","陈小满|早一天。昨天我把你家号码背了一下午，也没敢拨。"],
	"signal_bad":["奶奶|啥杂音？你姑父切黄瓜呢。","陈小满|奶奶，我听得清。您说，我把他支出去。"],
	"screen_door":["远然|门上划的，上面的是我，下面的是我妹。","陈小满|最底下这道？","远然|我奶奶说我小时候长得慢。","陈小满|下面写着黄黄。"],
	"baked_potato":["远然|山药蛋还烫着。","陈小满|我给你剥皮，你给我照亮。","远然|大白天还要照亮？",
		"陈小满|拿脸盆把太阳反过来。你没给土豆拍过证件照啊？","远然|后来向阳照相馆的样片里，还真有张土豆。蓝底。",
		"远然|听她的，把旁边那颗也拍上就好了。"],
	"apricot":["陈小满|坡上能看见村里所有的房顶？","远然|能。路有点长。","陈小满|那你走慢点，我还想说会儿话。","!north_steps"],
	"turnout":["远然|脚给崴了？","陈小满|没有，想试试。","远然|试什么？",
		"陈小满|我一说等一下，你会不会又往前跑，假装听不见。","远然|那天你真叫我了？","陈小满|嗯。家长会散场，楼道里。",
		"远然|……等一下。","陈小满|我又没走。","远然|那只手，我是不是还可以再牵一下？",
		"陈小满|先说好，手心里全是土豆皮。","!north_hand"],
	"incense":["远然|我爷爷每年都要来这儿。","陈小满|求啥？","远然|头一年说让我考上，第二年说让我妹妹也考上。",
		"陈小满|第三年？","远然|第三年求我别给他乱调电视。"],
	"birds_eye":["陈小满|有两棵杏树那家，对不对？","远然|你再数数。","陈小满|一、二、三……四？",
		"远然|隔壁也长了两棵。","陈小满|怎么每一家的院子里都有个你，坐在台阶上写作业？","!north_eaves",
		"远然|我走到哪儿，哪座屋里就有人把台灯按灭。"],
	"carved":["远然|树上那半根箭头是我刻的。","陈小满|指着你家？","远然|镇上的班车。小时候我一门心思想走。",
		"陈小满|你现在呢？","远然|现在？先看看车走了没。","陈小满|还有半个钟头。"],
	"hill":["!north_sit","陈小满|沙棘的，酸。别一下子喝完。","远然|你还没说，你姥姥那儿原来是啥样呢。",
		"陈小满|楼底下有个铁门，每天下午三点，往外推一车刚出锅的馒头。",
		"陈小满|有一回姥姥领我去买馒头，在那儿等了老半天。门就没开。",
		"远然|改成车库了？","陈小满|后来问我妈。我妈说那时候，这底下已经是车库了。",
		"远然|……",{"bread":"陈小满|幸亏没拍。我连解说词都想好了。现在您看到的，就是我姥姥家楼下的馒头铺。"},
		"远然|我都能看见那个门了。","陈小满|对吧。你说咱交的这个，过两年我会不会也记错？",
		["那就让以后的你来问我。","你小时候闻见的那股味儿，总是真的。","ask_later","flour"]],
	"ask_later":["!north_remind","陈小满|行。你先考考我。","远然|我家第几号？","陈小满|十二。你借给我的作文选上写着呢。",
		"远然|这个我可没跟你说过。","陈小满|……小点儿声，录着呢。","!north_edit"],
	"flour":["陈小满|也可能是我饿了。","远然|你兜里那俩土豆呢？","陈小满|吃了一个。剩下那个，给司机大叔，他还没吃饭。",
		"陈小满|来，带子倒回去。咱挑一段。","!north_edit"]
}

var land=Street.new()
var games=preload("res://scripts/play/river_day.gd").new()
var film=Reel.new()
var sounds=preload("res://scripts/audio/field_record.gd").new()
var running=false
var echo=.0
var last_zone=""
var skip_tips=.0

func july(g):
	if not g.snd.bank.has("ping"):g.snd.bank["ping"]=sounds.bake("ping")
	g.spring.mark.hide()
	g.term.scene(g,"ride")
	g.term.blocks.JuneLeaves.show()
	g.term.motor.light_energy=.634
	g.term.motor.light_color=Color("fff2d4")
	g.girl.carry(false)
	g.girl.hide()
	g.ui.date_card="七    暑假    ·    2001 年 7 月 26 日"
	g.ui.date_time=3.9
	g.hold_view(Vector3(100.153,.0,1.474),Vector3(100.661,.48,-.261),57.)

func enter(g,id):
	running=true
	last_zone=""
	echo=.0
	g.read["north_fare"]=true
	if id!="village":g.read["village"]=true
	if id=="hill":g.read["apricot"]=true
	land.enter(g,id)
	var paper=preload("res://scripts/play/rosette.gd")
	if not land.root.has_node("PaperInJuly"):
		paper.mount(land.root,Vector3(-6.653,1.674,-9.614),g.read.get("eve_paper",paper.GRANDMA),.452,true)
	games.beans.build(g)
	games.hose.build(g)
	for j in 3:games.hose.patch[j].visible=(g.read.get("north_water",0)&(1<<j))!=0
	sounds.enter(g)
	skip_tips=2.434
	g.ui.tip({"village":"桥右边有个筛子。   F   拍三秒","apricot":"牵牛花旁有扇小门。   F   拍三秒","hill":"长凳边能挑片子。   F   再拍一段","homebus":"院里有葵花盘和半副牌。过桥看长凳上的行李，还能折回三处。"}[id],5.871)
	if id=="homebus":g.late_summer.land.lay_out(g)

func leave(g):
	if not running:return
	if g.supper.window.in_seat:g.supper.window.leave(g)
	g.late_summer.land.pack(g)
	land.leave(g)
	sounds.leave()
	film.cancel()
	film.shots.clear()
	running=false

func offer(g,ids):
	if not running:return
	var p=g.player.position-P
	for key in TARGETS:
		if key in ["village","apricot","hill"]:continue
		if key not in REPEAT and g.read.has(key):continue
		if key=="red_loop" and land.unlocked:continue
		if key in AT_HOME and (not land.unlocked or p.x> -2.81):continue
		if key=="shoal" and (p.z<6.88 or p.x<1.89):continue
		if key in ["turnout","birds_eye","incense","carved"] and g.phase not in ["hill","homebus"]:continue
		ids.append(key)

func frame(g):
	g.pending=g.phase
	g.timeline=[]
	g.active=""
	games.begin(g,"lens")

func recall(g,id):
	match id:
		"village":
			if g.read.has("parcel_shop"):g.timeline.insert(4,"陈小满|还真给它买了四只。先说好，这回你自己给它穿。")
			else:g.timeline[3]="陈小满|它对谁都这么摇尾巴吗？"
		"shoal","shells","sunshower":
			if g.read.has("north_again_"+id):g.timeline=[g.timeline.back()]
			g.read["north_again_"+id]=true
		"hill":
			if g.read.has("north_shift"):
				g.timeline[g.scenario.anchor(g.timeline,"bread")]="陈小满|我拍了那扇门。回家我姥姥就指着它说，这儿以前卖馒头。"
		"video_call":
			if g.read.has("north_shift"):
				g.timeline[g.scenario.anchor(g.timeline,"meal_plan")]="奶奶|放假前就跟我打听，家里要是来了个叫小满的同学，该做啥饭。"
				g.timeline[g.scenario.anchor(g.timeline,"meal_guess")]="陈小满|放假前就算准我要来啦？"
		"yesterday":
			if g.read.has("north_shift"):g.timeline[-1]="陈小满|放假前啊。那会儿我老想跟你说话，还得先把练习册翻到有空白的地方。"
		"river_rail":
			if g.read.has("north_shift"):
				g.timeline+=["陈小满|你爸把桥画得这么窄，我还以为得挨着过。","远然|……咱俩怎么还挨着？","陈小满|你往那头走走。别走那么远。"]
		"theatre":
			if g.read.get("north_fish",0)>0:g.timeline.insert(2,"远然|她把鱼尾巴剪了个小豁口。桥底那条小的，就缺这么一块。")
			elif g.read.has("north_shift"):g.timeline.insert(2,"远然|那扇卷帘门我也见过。她后来把车库那张样片给我了。")
		"invite":
			if g.read.has("north_hand"):g.timeline+=["远然|上车前你说一声等一下。","陈小满|你还真记得。","远然|这一回我来叫你。"]
		"swipe":
			if g.read.has("north_duet"):g.timeline.append("远然|一声轻，一声重。黄黄踩开豆荚的那两下。")
		"camera":
			if g.read.has("north_secret"):g.timeline.push_front("陈小满|你奶奶托你妹妹问我，考完去不去。你怎么还没学会提前一天问？")
		"goodbye":
			if g.read.has("north_fare"):
				var line=["陈小满|那盘小带子还在你那儿吧？","远然|在。","陈小满|少倒两回。你听着好好的，我都能听见它绞带子。"]
				if g.read.has("north_hand"):line=["陈小满|等一下。","远然|我停下来。她的手在我手上搭了一秒，又把一颗杏核塞给了我。","陈小满|给你妹妹，别让她再输了。"]
				elif g.read.has("north_bow"):line=["远然|你袖口怎么又湿了？","陈小满|我洗了个手。你看，又想往你那边拽我袖子。"]
				var cut=g.timeline.find("!photo_reply")
				if cut>=0:g.timeline=g.timeline.slice(0,cut)+line+g.timeline.slice(cut)
		"lastglass":
			if g.read.has("north_cut"):
				var story=last_three(g)
				var i=g.timeline.find("!answer_group")
				if i>=0:g.timeline=g.timeline.slice(0,i)+story+g.timeline.slice(i)
			elif g.read.has("north_shift"):
				g.timeline.insert(2,"远然|我走到那家车库前头才想起来，欠小满那顿过油肉，到今天还没补。")

func event(g,id):
	match id:
		"summer":g.play_lines("summer_text");return true
		"meet":
			g.girl.position=Vector3(100.139,.0,-.723)
			g.girl.rotation.y=.423
			g.girl.stand(true)
			g.girl.show()
			g.hold_view(Vector3(101.184,.0,1.461),g.girl.position+Vector3.UP*1.39,43.)
		"msg":g.snd.fx("paper",-15.)
		"call":g.snd.fx("ringing",-13.,.96)
		"stay":g.read["north_shift"]=true
		"parcel":g.snd.fx("paper",-16.)
		"ice","short":g.read["north_ice"]=id
		"key":g.snd.fx("key",-18.,1.063)
		"secret":g.read["north_secret"]=true
		"remind":g.read["north_remind"]=true
		"hand":g.read["north_hand"]=true
		"tip":g.ui.tip("桥右边，竹筛子还在。  F   扛起摄像机",6.7)
		"eaves":
			echo=6.14
			g.snd.fx("ringing",-21.,.711)
			g.read["north_shadow"]=true
		"rail":
			g.snd.fx("tin",-19.,.723)
			g.snd.fx("chime",-19.,.821)
		"turn":
			g.read["turn_home"]=true
			g.snd.fx("paper",-21.,.634)
		"unlock":
			g.snd.fx("key",-14.,.89)
			if not g.read.has("red_loop"):
				g.timeline=["远然|我往左手的门檐底下一摸。","陈小满|钥匙真在那儿啊。","远然|红绳都没换过。"]+g.timeline
		"open":
			land.unlocked=true
			g.snd.fx("door",-16.,.92)
			g.snd.fx("huang",-16.,.967,P+Street.TURN)
			g.place(P+Vector3(-.663,0,-5.37),P+Vector3(-5.1,.774,-5.375))
		"yard":
			g.ui.tip("后门通菜地，珠帘后面是北屋。想上坡，出院左拐。",6.)
		"steps":
			land.stair.set_deferred("disabled",true)
			g.place(P+Vector3(-.456,.0,-15.716),P+Vector3(.0,4.418,-21.842))
			g.ui.tip("快到半坡时，可以停下来等等小满。",5.75)
		"sit":
			land.companion.start(g,P,Vector3(3.19,9.9,-40.14))
			g.hold_view(P+Vector3(4.805,9.78,-41.811),P+Vector3(2.924,11.14,-39.822),49.)
			g.snd.fx("tin",-24.,.792)
		"fish","beans","hose","edit","wait","replay":
			games.begin(g,id)
			return true
		"september":
			g.pending="dorm"
			g.timeline=g.story["september"].duplicate(true)
			if g.read.has("north_cut"):
				var c=g.read.north_cut
				var letter="放录像那会儿，你俩笑啥呢？全班跟着乐。"
				if g.read.get("north_alone",false):letter="你交的那段，咋全是等红灯的车？你不是回村了？"
				elif g.read.north_muted:letter="李佳说你那一段没声儿，她拧了两回电视。"
				elif c=="minnows":letter="你那条鱼一出来，班主任叫我按个暂停，非说是他养的。"
				elif c=="shells":letter="黄黄的片子上次没放完。隔壁班看了，问它学号多少。"
				g.timeline.insert(2,"王杰|"+letter)
			g.advance()
			return true
	return false

func good_take(g):
	var clip=g.read.north_cut
	var result=[]
	if g.read.north_alone:
		result=["远然|这一段我舍不得给他们看。","陈小满|我也是。回城给你拍个红灯，三秒多得是。",
			"远然|那你呢？","陈小满|拍我姥姥。让她站在车库门口，说说她非要我带走的那袋馍。"]
	elif g.read.north_muted:
		result=["陈小满|为什么关了声音？","远然|你把我的小名喊进去了。","陈小满|那我只好私下里叫了。","远然|你小点儿声。","陈小满|然然。"]
	else:
		result=["陈小满|李佳要是问，交的是谁家的地方，怎么有两个人的声音？","远然|这道题我不会。","陈小满|那我就说，半路捡了一个。",
			"远然|你能不能把我说得稍微好一点？","陈小满|捡了个能帮我扛一路机器的。"]
	if clip=="ridge" and g.ui.home.active:
		result+=["陈小满|怎么有两下铃？","远然|我妹回去跟奶奶说，有人借了她的小车。","陈小满|她要收租子吗？","远然|她要你把铃铛安回去。"]
	elif clip=="ridge":
		result+=["远然|不对。咱们上坡的时候，有打上课铃吗？","陈小满|你再听。",
			"!north_eaves","校内广播|远然同学，请把录像带交到讲台。","远然|我拨小了一格。","校内广播|不要调小音量。"]
	result+=["陈小满|走吧。得下去了。","远然|我把手往长凳上一撑。","陈小满|再等一会儿。","远然|多久？","陈小满|三秒。","!north_wait"]
	result+=g.story["fair_arrive"].duplicate(true)
	return result

func last_three(g):
	var clip=g.read.north_cut
	var line={
		"minnows":"她笑的时候镜头一直在抖。放到最后一格，水面下还有一条小的。",
		"rainbow":"水管快从我手里脱开了。画面最下面，她伸了只手过来帮我。",
		"shells":"画面里两只白鞋，一条摇个不停的尾巴。第三秒，四只脚一起跳了起来。",
		"ridge":"有人在点名。光从屋顶上挪过去，只有奶奶的窗户还亮着。",
		"window":"我忘了那时候怎么会在这儿站那么久。她倒是很有耐心，一直等我拍完。",
		"second":"我想不起来第一遍拍了什么。第二遍，镜头刚转过去，车就来了。"}[clip]
	var intro="录像带的纸套是反着折的。小满写了两个字，别抄。" if g.read.north_alone else "前几天王杰把旧录像转到光盘上。片尾有三秒钟，是我跟小满交的。"
	var result=["远然|"+intro,"!north_replay","远然|"+line]
	if g.read.has("north_shift"):
		result+=["远然|送货单上那辆车，到我生日那天，多了个人。","远然|我一翻面，角落写着，祝你长得跟你爸画的桥一样高。"]
	if g.read.has("north_remind"):result+=["远然|我答应过的。她要是哪天问起，我就说，十二号。门开着。"]
	return result

func tick(g,dt):
	if not running or g.west.active:return
	land.tick(g,dt,games.mode)
	film.expose(g,dt)
	sounds.tick(g,land,dt)
	if g.late_summer.land.active:
		g.late_summer.tick(g,dt)
		return
	if echo>.0:
		echo=move_toward(echo,.0,dt)
		g.ui.lens.set_shader_parameter("fright",.39*smoothstep(.0,1.,echo))
	var here=g.player.position-P
	var late=smoothstep(16.1,39.,-here.z)
	var sun=.045+.223*float(land.unlocked)+late*.673
	if land.supper.root and land.supper.root.visible:sun=.835+late*.117
	if absf(land.dusk-sun)>.003:land.daylight(g,move_toward(land.dusk,sun,dt*.189))
	if g.ui.game or g.ui.caption!="" or g.focusing:return
	skip_tips=maxf(.0,skip_tips-dt)
	if skip_tips>0.:return
	var zone=""
	var note=""
	if here.z>7.28 and here.x>1.82 and here.x<5.541 and here.z<11.:
		zone="bank";note="陈小满    石头缝里有鱼！你看，岸边有个筛子。"
	elif here.z<6.362 and here.z>2.27:
		zone="creek";note="陈小满    这么窄啊。我还认真带了双拖鞋。"
	elif land.mill.inside(g.player.position):
		zone="mill";note="陈小满    面案边上空着。我去看看井边那个盆。"
	elif here.x< -3.12 and here.z> -.687:
		zone="beds";note="陈小满    远然，谁把俩罐头盒子拴一块儿了？"
	elif land.Blue.inside(g.player.position):
		if here.x< -10.058:
			zone="side_room";note="陈小满    你过来瞅瞅，缸底下有东西。"
		else:
			zone="blue";note="陈小满    右手边那口锅好像还热着。"
	elif here.x< -3.12 and here.z< -7.36:
		zone="screen";note="陈小满    帘子我给你撩着，你先进。"
	elif here.x< -3.12:
		zone="garden";note="陈小满    低头。你脚底下都响了。"
	elif here.z< -23.412 and here.z> -31.531:
		zone="steps";note="陈小满    远然，等一下。"
	elif here.z< -38.478:
		zone="above";note="陈小满    还有时间。凳子底下有点儿凉快。"
	if zone!="" and zone!=last_zone and not g.read.has("north_hint_"+zone):
		g.read["north_hint_"+zone]=true
		last_zone=zone
		g.ui.tip(note,3.81)
		skip_tips=4.414
