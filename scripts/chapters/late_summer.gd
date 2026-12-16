extends RefCounted
# An evening made up in the shade, during the same twenty-three minutes
# at the bus stop. The two students know which parts they are inventing.
const Village=preload("res://scripts/world/village.gd")
const Lamp=preload("res://scripts/world/july_lamp.gd")
const Cards=preload("res://scripts/play/card_pairs.gd")
const Dawn=preload("res://scripts/play/keep_watch.gd")
const P=Village.P
const TARGETS={
	"shade_deck":[P+Lamp.CHAIR,"和小满在躺椅边编一个晚上","",2.174],
	"shade_exit":[P+Lamp.GATE,"把门拉开，回到赶车前","拉灯绳旁边是院门。门一开就还是下午。",2.581],
	"shade_cards":[P+Lamp.Table+Vector3(.0,.075,.164),"摸一手牌，抽对儿","",2.311],
	"shade_switch":[P+Lamp.SWITCH,"拉一下灯绳","",2.006],
	"shade_bean":[P+Lamp.Table+Vector3(-.47,.071,-.236),"挑一颗裂了口的大豆","",1.904],
	"shade_radio":[P+Lamp.RADIO,"转一下收音机","",2.221],
	"shade_water":[P+Vector3(-4.419,.249,-7.988),"看水桶里的天","",1.991],
	"shade_mat":[P+Vector3(-6.373,1.161,-.539),"看苇席上的针脚","",2.136],
	"shade_husk":[P+Vector3(-3.429,.909,-7.417),"分一把炒瓜子","",2.144],
	"shade_wind":[P+Vector3(-9.838,1.938,-6.122),"跟她换一把蒲扇","",2.384],
	"shade_cot":[P+Lamp.BED,"躺在凉床上，守一夜向日葵","",2.267],
	"shade_doze":[P+Lamp.CHAIR,"拿起椅子上那张报纸","",1.966],
	"shade_tile":[Village.Blue.ORIGIN+Vector3(.542,1.386,-4.415),"翻翻明年的挂历","",2.267],
	"shade_grain":[Village.Blue.ORIGIN+Vector3(-2.081,.547,-.661),"听听纸箱里面","",1.791]}
const LINES={
	"shade_deck":["陈小满|要是咱俩刚才把车坐过了呢？","远然|车都还没来。","陈小满|那就当它走了。你奶奶留咱俩住一宿。","远然|我奶奶？她得把你往屋里领，让我睡院子。","陈小满|我也要睡院子。","远然|成。你接着往下说。","陈小满|先把院门关了。天黑。","!shade_dark","远然|奶奶刚把桌子擦完，往下一倒，瓜子皮撒了一地。","陈小满|还有盏灯呢？","远然|来电了。","陈小满|哎，远然，咱俩编到天亮，能不能知道向日葵几时转回来？","!shade_tip"],
	"shade_again":["陈小满|讲到哪儿啦？","远然|瓜子皮还没扫。","!shade_dark","!shade_tip"],
	"shade_exit":["陈小满|你听见了吗？","远然|客车在桥那头摁喇叭。","!shade_day","远然|从门缝里照进来的，还是刚才那一道太阳。","陈小满|……我还以为能多住一会儿。"],
	"shade_cards":["陈小满|一人一把，一样大的扔出去。留大王的守上半夜。","远然|大王呢？","陈小满|孩子们嫌它丑，糊了张纸，画了个灯笼。","远然|你打得过我？","陈小满|你还带编输赢的？自己抽。","!shade_play"],
	"shade_she":["远然|桌上还压着一张，背朝上。","陈小满|我的。你去躺着。","远然|你一夜不睡？","陈小满|我妈上中班，我给她留门。往常也得等到一点。","远然|那我一点来换你。"],
	"shade_me":["远然|大王怎么在我这儿？","陈小满|你自己抽的。","远然|那你半夜记着来换我。","陈小满|我得先睡得着。咱俩刚说话，我就想好了后半夜要聊什么。"],
	"shade_both":["远然|没数清，这儿有两张灯笼。","陈小满|那就再洗。","远然|别洗了。椅子往这边儿挪挪。","陈小满|我要靠门那边，风大。"],
	"shade_switch":["!shade_lamp","远然|头一下没拉动，苍蝇还在灯泡上歇着。","陈小满|拉第二下你就轻点儿。有一回，我把我姥姥家墙皮扯下来一块。"],
	"shade_radio":["!shade_tune","远然|奶奶不让在院里开，怕吵着人家。","陈小满|刚刚隔壁把窗推开了。","邻居|开大点儿！"],
	"shade_bean":["远然|棕黄的，裂开一道小黑缝。炒大豆。","陈小满|我妈拿这个凑数。","远然|凑什么数？","陈小满|她教我算数，把豆子排得好好的。我饿。算着算着每一行都不一样多。","远然|她知道？","陈小满|她每回还给自己留一行。","!shade_crack"],
	"shade_husk":["!shade_crack","远然|大人一伸手抓一把。黑乎乎的铁锅端下来，瓜子倒进俩塑料袋儿。","陈小满|这一颗苦的。","远然|吐出来，炒糊啦。","陈小满|你再给我剥一个。","远然|你把手伸开。","陈小满|我张着呢。"],
	"shade_water":["远然|晚上的天搁在水桶里头。我一凑过去，半桶天没了。","陈小满|你帽子摘了。","远然|帽子是你给我编的？","陈小满|你要怕晒，我明早再给你戴上。"],
	"shade_mat":["远然|菜地那头有只羊，总打这个门里挤进来。","陈小满|有人把席子缝过。","远然|我爷爷。白线是新缝的，黑线是去年的。","陈小满|那它今年呢？","远然|去年冬天没了。","陈小满|……那席子怎么还破？","远然|我妹想看隔壁家今年抱来的那只。"],
	"shade_wind":["远然|我爸给扇子钻了个眼儿，拴根绳儿。","陈小满|为啥？","远然|你半夜要热醒了，顺着手腕上的绳儿一捞，就知道谁把扇子拿走了。","陈小满|……这都编得出来。","远然|这个是真的。","!shade_flap"],
	"shade_doze":["远然|我们家拿这张报纸包过好些东西。今天拿它包牌。","陈小满|那边有个名字，跟我妈的一模一样。","远然|哪儿呢？","陈小满|折进去了。你也想让我给你编一条？","远然|明天那张给我留着。"],
	"shade_tile":["陈小满|你把七月份那张先别撕。","远然|这张是去年的。","陈小满|那你往后翻，明年七月咱俩在哪儿？","远然|我拿指甲掐在七月底下，把两张纸掐出一模一样的月牙。","陈小满|以后翻到有口子的那一张，得给我捎个话。"],
	"shade_grain":["远然|吱。","陈小满|有个小东西，拿指甲在里头挠。","远然|嘘。","远然|我俩把纸箱抬到墙角，在下头垫了一本数学练习册。","陈小满|它踩着就能出去。","远然|第二天数学才拿了四十八分。"],
	"shade_cot":["远然|竹条儿床，翻个身咯吱响。","陈小满|你把机子拿过来。","远然|留几秒？","陈小满|三秒。别叫奶奶发现，多的那一晚上咱俩自己留着。","!shade_watch"],
	"shade_sleep":["陈小满|有人悄悄把收音机拧小了。","远然|谁最后关的灯？","陈小满|咱俩谁也不承认睡着了。","远然|可我醒过来，脸上压了半截扇子印。"],
	"shade_keep":["远然|我捏着机子，怕手一松，刚才那一小段就没了。","陈小满|天快亮了。","远然|你没睡呀。",["问她明年七月还来不来。","把录到的三秒倒给她看。","shade_next","shade_here"]],
	"shade_next":["!shade_promise","远然|明年还来这儿吧。","陈小满|明年七月，我妈跟人换班，答应带我回姥姥家。","远然|她家还在？","陈小满|我说的姥姥小时候那个家。她自己也好多年没回去过了。","陈小满|你要想看，借我俩电池。我给你拍。"],
	"shade_here":["!shade_ours","陈小满|你没给别人看吧。","远然|带子还在这儿。","陈小满|那我得给它起个名。","远然|我按着倒带，她从我兜里摸出根铅笔。","陈小满|明天，晴。","远然|那一笔写在我手背上。晴，写成了眼睛的睛。","陈小满|你不说我也知道。给我留着。"]}
var land=Lamp.new()
var cards=Cards.new()
var watch=Dawn.new()
var zone=""
var waiting=.0

static func valid(r):
	if not Cards.valid(r) or not Dawn.valid(r):return false
	for k in ["husk_dark","husk_evening","husk_unlit","husk_tune"]:
		if not r.get(k,false) is bool:return false
	return true

func offer(g,ids):
	if g.phase!="homebus":return
	if not land.active:
		ids.append("shade_deck")
		return
	ids.clear()
	var indoors=g.north.land.Blue.inside(g.player.position)
	for key in TARGETS:
		if key=="shade_deck" or (key in ["shade_tile","shade_grain"])!=indoors:continue
		if key=="shade_cards" and g.read.has("husk_guard"):continue
		if key=="shade_cot" and g.read.has("husk_watch"):continue
		if key in ["shade_exit","shade_cards","shade_cot","shade_radio","shade_switch"] or not g.read.has(key):ids.append(key)
	if indoors:ids.append("screen_door")

func recall(g,id):
	var r=g.read
	match id:
		"shade_deck":
			if r.has("husk_evening"):g.timeline=g.story.shade_again.duplicate(true)
			elif r.has("sprouts"):g.timeline.push_front("陈小满|我还在想生物老师没说清的那道题。")
		"shade_switch":
			if r.has("husk_unlit"):g.timeline=["!shade_lamp"]
		"shade_radio":
			if r.has("husk_tune"):g.timeline=["!shade_tune"]
		"shade_cards":
			if r.has("husk_hands"):g.timeline=["陈小满|我拿碟子替你压着了，一张都没动。","!shade_play"]
		"shade_cot":
			match r.get("husk_guard",""):
				"me":g.timeline.insert(1,"陈小满|说好你守着，别把我叫醒啊。")
				"she":g.timeline.insert(1,"陈小满|我守了上半夜。下一个时辰，咱俩都别睡。")
				"both":g.timeline.insert(1,"陈小满|两张灯笼，一张挂在你这头，一张在我这头。")
		"shade_exit":
			if r.has("husk_watch"):g.timeline.insert(1,"远然|早上第一班？")
			if r.get("husk_word")=="next":g.timeline+=["远然|电池用完了别扔，机子底下那个口儿能充。","陈小满|……你当真了？"]
			elif r.get("husk_word")=="ours":g.timeline+=["远然|我往手背上看。一个字也没写。","陈小满|你把手伸过来，我再写一遍。"]
		"homebus":
			var cut=g.timeline.find("!husk_board")
			if cut<0:return
			if r.get("husk_watch")=="sleep":g.timeline.insert(cut,"陈小满|上车，谁先睡着了谁等着挨画。")
			elif r.get("husk_watch")=="flowers":g.timeline.insert(cut,"陈小满|上车回头瞅一眼。它们还得等到晚上才肯动。")
			elif r.get("husk_watch")=="chair":g.timeline.insert(cut,"陈小满|说是拿机子看花，拿来拍我，照相费呢？")
			elif r.get("husk_watch")=="roof":g.timeline.insert(cut,"陈小满|这个月亮就咱两个见过。")
		"swipe":
			if r.has("shade_tile"):g.timeline.append("远然|我在书包里摸到一张挂历纸。七月那两个小月牙，正好卡在我的指甲上。")
		"sendoff","mailbox":
			if r.get("husk_word")=="next":g.timeline=["远然|书包底下有两节电池，我把它们拿出来搁在一边。","远然|那天说借给她。回去一翻书包，忘给了。"]+g.timeline
			elif r.get("husk_word")=="ours":g.timeline=["远然|我手背上那个字一早就洗掉了。后来写天气，笔尖老是多拐一下。"]+g.timeline

func event(g,id):
	match id:
		"dark","day":
			g.transition("shade_"+id)
			return true
		"tip":
			waiting=7.
			zone=""
			g.ui.tip("桌边抽一手牌，或去竹床上看一晚。开门就回到下午。",6.)
		"lamp":
			g.read["husk_unlit"]=not g.read.get("husk_unlit",false)
			g.snd.fx("night_click",-12.,1.056)
		"tune":land.tune(g)
		"crack":g.snd.fx("night_seed",-12.,.914)
		"flap":g.snd.fx("night_flap",-11.,.88)
		"play":
			cards.begin(g)
			return true
		"watch":
			watch.begin(g)
			return true
		"promise":g.read["husk_word"]="next"
		"ours":g.read["husk_word"]="ours"
	return false

func tick(g,dt):
	land.advance(g,dt)
	if g.ui.game or g.ui.caption!="" or g.focusing:return
	waiting=move_toward(waiting,.0,dt)
	if waiting>.0:return
	var x=g.player.position-P
	if g.north.land.Blue.inside(g.player.position):
		if zone!="indoors":
			zone="indoors"
			g.ui.tip("陈小满    静悄悄的。我动一下手电筒，你奶奶听不见吧。",4.3)
	elif x.z> -3.549 and not g.read.has("husk_watch"):
		if zone!="bed":
			zone="bed"
			g.ui.tip("远然    最凉快那张床让我妹抢去啦。    陈小满    我让她翻个身。",4.6)
	elif x.distance_to(Lamp.Table)<2.451 and not g.read.has("husk_guard") and zone!="play":
		zone="play"
		g.ui.tip("陈小满    你抓牌。我把瓜子端远点儿。",3.5)
	waiting=5.9
