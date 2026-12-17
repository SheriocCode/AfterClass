extends RefCounted
# The bell on the lunch-room wall and the doorway in the repair shop are
# optional exits. Both return to the same unfinished table and preserve it.
const Shop=preload("res://scripts/world/watch_shop.gd")
const Beat=Shop.Beat
const Market=preload("res://scripts/world/market.gd")
const Door=preload("res://scripts/play/two_doors.gd")
const Sound=preload("res://scripts/audio/clockwork.gd")
const HERE=Shop.HERE
const CLOCK=Market.HERE+Vector3(2.728,2.814,-2.996)
const TARGETS={
	"take_watch":[CLOCK,"送门上的钟去对街","",2.74],
	"watchdesk":[HERE+Shop.DECK,"把两只摆放在一起试试","工作台上，右边那只绿钟。或者从右手边的珠帘回去。",2.371],
	"clock_door":[HERE+Vector3(2.497,1.56,2.814),"先把钟挂回菜站","",2.497],
	"clock_radio":[HERE+Vector3(.426,1.193,2.454),"转一下收音机的拨轮","",1.859],
	"clock_rack":[HERE+Vector3(-2.215,1.67,-1.127),"数数没人取的表","",2.136],
	"clock_school":[HERE+Vector3(2.16,1.672,-2.556),"读这只绿钟的修理单","",2.618],
	"clock_cards":[HERE+Vector3(1.294,1.198,-1.121),"看看夹在饭票里的纸片","",1.752],
	"clock_other":[HERE+Vector3(-.958,1.251,2.27),"从她这边往外看","",2.093],
	"clock_tag":[HERE+Vector3(2.891,1.852,-.329),"找找写着小满的那张","",2.046],
	"clock_then":[CLOCK,"看看这根红针","",2.749]}
const LINES={
	"take_watch":["远然|她妈妈从门后递给我一根长竹竿。顶头绑了个叉子。",
		"吴秋兰|建国，帮我把这个……哎呀，叫错人了。","陈小满|叫我爸呢。原来他来干这个活儿。",
		"吴秋兰|这么高个子，不用白不用。小满，带他去对面，让你爷爷把饭铃也给试试。",
		"远然|我摘下来，隔着校服贴着肚子。走一步，里头响两下。","!clock_day",
		"陈爷爷|小满，把你妈那只挂到架上。","陈小满|来，盖住底下的名字，猜猜哪只是我们家的。",
		"远然|绿的。分针有点弯。","陈小满|你怎么知道？",
		"远然|刚才从墙上往下取，我弄弯的。","陈小满|……爷爷，收他双份。"],
	"watchdesk":["陈爷爷|左边这只，我每天听广播对过的。小满，你松手。他来。",
		"陈小满|黄铜片往下捋，摆得就慢。你调一次，我就在旁边记一回。",
		"陈爷爷|调好再拨那根红的。今天还没定几点喊小满吃饭呢。","!clock_test"],
	"clock_door":["远然|今天我先不动了。","陈小满|也行。等会儿我拿筷子敲碗。","!clock_back"],
	"bell_unhook":["陈爷爷|三毛钱。","陈小满|修个钟，亲孙女还收钱？",
		"陈爷爷|他修的，给他呀。","远然|她翻了半天，往我手心里塞了个暖烘烘的东西。","!clock_back",
		"远然|是她攥了一路的发条钥匙。","陈小满|就这一把。下礼拜天，还得来。"],
	"clock_radio":["收音机|各位听众……","!clock_pips","陈小满|这台收音机，别的地方全收不清。一到报时特响。",
		"远然|她把耳朵贴上去，我靠在窗框左边。","陈小满|你也在等那一声长的？","远然|嗯。",
		"远然|电线杆上一只麻雀看了我们半天，替它叫了一声。"],
	"clock_rack":["远然|都修好了，怎么没人拿？","陈小满|最左边那块，来过一个阿姨。跟我爷爷说再等几天。",
		"陈小满|她上夜班，小孩儿在这儿写作业。每次她回来，都隔着玻璃问一句，修好没？",
		"远然|你爷爷怎么说？","陈小满|急什么。明天还得来。"],
	"clock_cards":["远然|五一。十一点四十换围裙。十一点四十五交班。十二点……",
		"陈小满|我爸下午班，十二点厂车就得走。这是他给自己排的。",
		"远然|交什么班？","陈小满|换他盯着，别让我妈净喝那点儿煮面水。她在案板底下藏个碗，以为我们谁都不知道。"],
	"clock_tag":["远然|这张怎么夹着两根皮筋？","陈小满|原来我爸不敢给我梳头。把这绳儿套在手脖子上，练了一晚上。",
		"陈小满|隔天非得给我扎。越扎越高。出门我摸了摸，两边眼角都给吊起来了。",
		"远然|我拿手比了一下。","陈小满|就是你这样。一脸想哭，嘴还得咧着笑。"],
	"clock_other":["远然|玻璃里有两层窗户。左边的我和右边的小满都站在她妈妈身后。"],
	"clock_school":["远然|县中，机房。送修人那一栏，写着陈小满。","陈小满|查过三回了，在铺子里走得好好的。",
		"陈小满|你等着看，红的要过去了。","!clock_same","校内广播|现在是下午两点一刻。请各班对表。",
		"校内广播|现在是下午两点一刻。","远然|那一墙钟，连一声错开的都没了。",
		"陈爷爷|满，别摁住它。","!clock_loose","陈小满|……我哪儿够得着。"],
	"clock_then":["!clock_peek","远然|红针还在。那把小钥匙，挂在钟底下。","!clock_listen","!clock_out"],
	"nap_new":["远然|碗都洗净了，里间还一点动静也没有。","陈小满|嘘。她睡着了。",
		"远然|小满把发条钥匙从我手心拿走了。我以为她又要拨针。","陈小满|帮我压住这张纸。开着窗，老飞。"],
	"nap_old":["远然|阿姨回去盛了一锅面。我们吃完，她还没从里间出来。",
		"陈小满|嘘。她睡着了。","远然|小满把墙上的钟摘下来，拿到街对面去了一趟。我问她干什么。","陈小满|让修表的拨慢了一刻。"]}
const WINDOWS={
	"private":["远然|两盆蒜中间硬挤着一只洋铁罐头盒。","陈小满|软盘上先种的。那时候怕他嫌我把窗台挤满了。",
		"陈小满|我爸拿回家，翻来覆去地看。过了三天，把这盒午餐肉吃了。"],
	"windows":["远然|原来，他那两只袜子还没收。","陈小满|我爸说，你们班都知道了，干脆晾这儿吧。还透气。",
		"远然|我赶紧把两只脚藏到了柜台底下。","陈小满|晚了。你也是一只灰的，一只蓝的。"],
	"pair":["远然|窗台上多了个人，画在信封背面。两手背在身后。","陈小满|这回有他了。",
		"远然|你爸有那么窄的肩膀？","陈小满|我爸在左边。右边那个，除了你谁上学还往回看三回？"],
	"":["陈小满|小时候两边都想去。我爷爷把这扇玻璃擦干净，说，你看，走两步不到，就都见着了。"]}
const SALE=[
	["远然|饭铃头一声还没停，一件蓝褂子就搭上了窗台。","小满爸爸|师傅，怎么个价？",
		"陈小满|三毛。","小满爸爸|行，下回车间那十六块全拿来给他修。",
		"远然|他挑了一筷子面。她把碗往我这边推了推。","陈小满|我跟你说吧，他一紧张就爱瞎许愿。","小满爸爸|满。下回还带他来。"],
	["远然|窗户一齐推开。她妈妈举着擀面杖，老爷子举着放大镜。",
		"吴秋兰|爸，您吃没？","陈爷爷|等你先吃。","远然|小满手里那双筷子，半天没分开。",
		"陈小满|我老以为，只有我还得两边都喊。"],
	["远然|一刻钟前只剩下我俩。她把面夹断，拿筷子在碗底下画了个圈。",
		"陈小满|你吃这么慢，是不是从小就这样？","远然|也就最近。","陈小满|我也是。",
		"远然|饭铃响了。她拿碗挡着嘴，我只看得见两只眼睛。","陈小满|你笑什么。你先吃完的，一会儿要等我。"]]
const JUNE=[
	["远然|旁边钉着一张收条。车间送到旧钟一十六只。","陈小满的字|交学徒远然，长期欠修。",
		"远然|最底下一行换了个人写。","小满爸爸的字|他还上学呢。不催。"],
	["远然|对面还有一个钟。隔着马路，那两根针都直直地冲着十二。",
		"远然|窗框边上的漆掉了一条。有人年年把它往外推，推到这儿就停。"],
	["远然|大伙儿的饭点早改到十一点半了。她把这根单独留下了。",
		"陈小满的字|吃得慢的那一桌，留到一刻。","远然|那个「桌」字，她悄悄改成了「个」。"]]
const PHOTO=["陈小满|别往窗户那边看了。我爸今天赶不来，叫我替他来学徒那儿催个工。","陈小满|你站我这边。我妈跟爷爷各拿一张，别又只洗一张。","陈小满|你别又一口一口把汽水喝一下午。我今天不赶车。"]
const WAIT=[
	["陈小满|早点来呀。我爸倒班，等到十一点四十五才走。","远然|他那个活儿，我还接得着吗？","陈小满|一共十六只。你自己挑。"],
	["陈小满|爷爷说他今天看见你了。","远然|他还在铺子里？","陈小满|在呢。你把窗推开，叫一声，报个钟点。"],
	["陈小满|面要是坨了，你还吃吗？","远然|这回我能坐到几点？","陈小满|你上回等我的那一刻，连本带利，慢慢吃。"]]

var room=Shop.new()
var game=preload("res://scripts/play/alarm_hand.gd").new()
var running=false
var beat=0
var memory=[]
var delay=.0

func enter(g):
	g.market.leave(g)
	running=true
	g.late=true
	g.focusing=false
	g.room.hide()
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.dad.hide()
	g.girl.show()
	g.girl.position=HERE+Vector3(-1.47,.0,.353)
	g.girl.rotation.y=1.17
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.following=false
	g.girl.feeling=.422
	g.girl.update_contact()
	g.ui.band=""
	g.ui.date_card="对街    ·    陈记钟表"
	g.ui.date_time=3.802
	g.ui.tape_choice=false
	room.enter(g)
	Sound.prepare(g.snd)
	delay=.26
	beat=0
	g.snd.air.volume_db=-33.
	g.snd.hum.volume_db=-42.
	g.place(HERE+Shop.START,HERE+Shop.DECK)
	g.snd.fx("pin",-14.,.833)
	g.ui.tip("架上两只钟。柜台那头还挂着修理单。",4.1)

func leave(g):
	running=false
	room.leave(g)
	g.market.enter(g,false)
	g.ui.date_time=.0
	g.place(Market.HERE+Vector3(1.82,.0,-1.622),Market.HERE+Market.BOARD)
	g.ui.tip("凳子和布兜还在。想好了，去挂小黑板。",4.5)

func tick(g,dt):
	room.tick(dt)
	if g.ui.game!=null:return
	if not room.same:room.set_pair(room.elapsed,Beat.MIDDLE,0)
	delay-=dt
	if delay>.0:return
	beat+=1
	if room.same:
		g.snd.fx("lo_tick",-9.,.59)
		g.snd.fx("hi_tick",-16.,.569)
		delay+=.627
	else:
		var tt=beat%4
		var k=[0,3,5,1][tt]
		g.snd.fx("lo_tick" if tt%2 else "hi_tick",-24.,[.937,.851,1.076,.685][tt],room.hinges[k].global_position)
		delay+=[.263,.247,.153,.487][tt]

func offer(g,candidates):
	if running:
		candidates.append("clock_door")
		for id in ["clock_rack","clock_school","clock_radio","clock_cards","clock_other","clock_tag"]:
			if not g.read.has(id):candidates.append(id)
	elif g.market.running:
		if not g.market.adult and not g.read.has("watch_time"):candidates.append("take_watch")
		if g.market.adult and g.read.has("watch_time") and not g.read.has("clock_then"):candidates.append("clock_then")

func event(g,cmd):
	match cmd:
		"clock_test":
			game.begin(g,room)
			return true
		"clock_same":
			memory=[g.player.transform,g.eye.transform,g.eye.fov,g.focusing]
			g.hold_view(HERE+Vector3(-.169,.216,.476),HERE+Vector3(-.113,2.15,-2.593),52.)
			room.sync_wall(g,true)
			room.arm=2.
			delay=.0
			g.snd.fx("relay" if g.snd.bank.has("relay") else "pin",-17.,.716)
		"clock_loose":
			room.sync_wall(g,false)
			g.snd.fx("pin",-17.,.913)
			g.player.transform=memory[0]
			g.eye.transform=memory[1]
			g.eye.fov=memory[2]
			g.focusing=memory[3]
			memory.clear()
		"clock_pips":g.snd.fx("hi_tick",-14.,1.563)
		"clock_peek":
			g.market.look(g,CLOCK+Vector3(.0,-1.686,.874),CLOCK,36.)
		"clock_listen":
			Sound.prepare(g.snd)
			play_ring(g)
			var i=Beat.index(g.read)
			if i>=0:g.timeline=JUNE[i]+g.timeline
		"clock_out":g.market.release(g)
		"clock_strike":
			g.hold_view(CLOCK+Vector3(-.267,-1.871,.993),CLOCK,32.)
			g.market.shop.set_clock(720.+g.read.watch_time)
			play_ring(g)
		"clock_answer":
			g.hold_view(Market.HERE+Vector3(.117,.0,-1.891),g.girl.position+Vector3.UP*1.304,44.)
		"clock_nap":
			g.timeline=(LINES.nap_new if g.read.has("watch_time") else LINES.nap_old)+g.timeline
		_:push_error("Unknown clock cue "+cmd)
	return false

func play_ring(g):
	Sound.prepare(g.snd)
	g.snd.fx("mess_bell" if g.read.watch_time<=0 else "late_bell",-13.,1.-g.read.watch_time*.005)

func recall(g,id):
	var r=g.read
	match id:
		"take_watch":
			if r.has("clock_door"):g.timeline=["远然|赶在饭前，咱再跑一趟？","陈小满|这回你可别再碰那根分针了。","!clock_day"]
			elif r.has("lab_copy"):g.timeline.insert(3,"远然|我在那台电脑里走过这条路。隔着一条街，原来真就走了十几步。")
		"watchdesk":
			if r.has("clock_radio"):g.timeline[0]="陈爷爷|小满，那一声长的来了。咱们两个一块松手。"
		"clock_tag":
			if r.has("pouch_tag"):g.timeline.push_back("陈小满|你看。绑皮筋的这个，也是我。")
		"clock_other":
			g.timeline+=WINDOWS[Door.screen(r)]
		"clock_school":
			if r.has("lab_clock"):g.timeline.insert(1,"远然|这回不用踮脚了。真有根红的，躲在分针后头。")
	var i=Beat.index(r)
	if i<0:return
	if id.begins_with("plan_") and id.trim_prefix("plan_") in g.market.Work.RESULT:
		g.timeline=["!clock_strike",SALE[i][0],"!clock_answer"]+SALE[i].slice(1)+g.timeline
	if id=="camera" and i!=2:g.timeline.push_front(PHOTO[i])
	if id=="goodbye" and i==2:
		var at=g.scenario.anchor(g.timeline,"still_drawing")
		if at>=0:g.timeline.insert(at,PHOTO[i])

func later(r):
	var i=Beat.index(r)
	return WAIT[i].duplicate() if i>=0 else []
