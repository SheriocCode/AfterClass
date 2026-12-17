extends RefCounted
# The player can go straight to the blackboard. The callbacks depend on
# work actually laid down in the room, not on how many objects were opened.
const Shop=preload("res://scripts/world/market.gd")
const Work=Shop.Work
const P=Shop.HERE
const TARGETS={
	"noontable":[P+Shop.BOARD,"跟小满把牌子挂出去","门边的小黑板。挂出去之前，凳子还能挪，布兜也能拆了重缝。",2.28],
	"sit_four":[P+Vector3(.0,.627,.457),"帮四个孩子摆凳子","",2.512],
	"stitching":[P+Shop.NEEDLE+Vector3(.047,.08,.0),"试一脚缝纫机","",2.388],
	"counting":[P+Shop.ABA,"拨一拨红珠子","",2.39],
	"fifth_bowl":[P+Vector3(1.275,.424,-2.616),"把小碗翻过来","",2.066],
	"shift_book":[P+Vector3(3.773,1.731,1.833),"念念食品站的值班表","",2.378],
	"lunch_tin":[P+Vector3(-2.368,1.117,2.564),"掂掂这摞饭盒","",2.184],
	"mending":[P+Vector3(-3.814,1.871,-1.952),"看看挂历后面","",2.246],
	"latch":[P+Vector3(-.841,1.428,-3.024),"扶一下响个不停的窗扇","",2.151],
	"little_apron":[P+Vector3(2.461,1.623,2.894),"翻翻最小的围裙","",2.298],
	"her_hands":[P+Vector3(-1.47,1.278,-1.997),"问她在量什么","",1.898],
	"reopen":[P+Vector3(-.573,.715,-1.18),"翻开北窗底下的本子","靠北窗头一排，左手那一摞是这些年的签到本。",2.271],
	"seam_today":[P+Vector3(.608,.383,.831),"顺着红线摸一遍","",1.988],
	"seats_today":[P+Vector3(.152,.704,.254),"看看他们现在坐哪儿","",2.373],
	"sign_today":[P+Shop.BOARD,"看看这块牌子","",2.281],
	"beads_today":[P+Shop.ABA,"听听柜子那头","",2.267],
	"window_today":[P+Vector3(-1.149,1.416,-3.083),"看看早市散了没","",2.321]}
const LINES={
	"may_first":["!shop_day","陈小满|你站在鱼摊那儿别动。往地上没水的地方看。",
		"远然|五一那天，菜市场的门都朝我开着。最里头有间屋子，窗台上摆了三盆蒜。",
		"陈小满|我妈怕我耽误你学习。跟她说，你是来拿饭盒的。",
		"吴秋兰|拿饭盒的小伙子，进来把两张桌子抬一下！","陈小满|完了。早知道说借根针了。",
		"!shop_arrive",{"hold_box":"陈小满|三个摊，四个小的。帮我看看，怎么坐合适？"},"陈小满|我想空出北窗底下正当中那块儿。你看那儿的光。"],
	"her_hands":["远然|左手食指上画了两道杠。",
		"陈小满|我一拃，是十五公分。使劲这么一撑，十六。","远然|嗯。我比你长这么一点。",
		"陈小满|……你别动。","远然|她把两只手的虎口对齐，拿铅笔在我手腕上也划了道线。","陈小满|长一公分。以后再量，记着往回扣。"],
	"sit_four":["陈小满|小琴她哥来接人，只在门口招一下手。牛牛的胳膊肘得往左拐。",
		"陈小满|这俩得坐一块儿，合看一本书。嗯，姓董，董大冬、董小冬。","!shop_chairs"],
	"leave_seats":["!shop_check"],
	"stitching":["陈小满|小时候我坐底下踩，我妈在上头缝。总说我着急。",
		"远然|画了两条线，走哪条？","陈小满|顺着蓝的，右兜装筷子。沿黄的走，左边就宽，能平放一张画。",
		"远然|那我缝歪了呢？","陈小满|你缝缝看。","!shop_sew"],
	"seam_page":["远然|我把校刊那一页抽出来，往兜里一放。两个角都没折。","陈小满|哎呀。","远然|怎么？","陈小满|早有这么个地方，咱俩还换什么抽屉。"],
	"seam_spoons":["吴秋兰|四双正好。谁来得早，谁拿头一双。","陈小满|筷子尖冲上，戳坏了兜还得找你。","远然|那我常来看看。","陈小满|……行。"],
	"seam_fold":["远然|两边差不多宽。试了试，纸得折两道，筷子得少一根。","陈小满|那就装我的。","远然|里头掉出来好几张叠成三角的纸。我认识最下面那张。"],
	"counting":["陈小满|我妈拿这个教过珠心算。红珠子让人摸得都露出木头来了。",
		"吴秋兰|小伙子，今儿这里几个孩子？给我拨个数，我好下面。","!shop_beads"],
	"bead_five":["!shop_five","吴秋兰|对了。小满的那份，给她挑到蓝边碗里。",
		"陈小满|我都这么大了。","吴秋兰|你长到我这么大，也回来吃。","远然|小满低下头，替我把红珠子拨回去。拨了两回，还是五。"],
	"bead_four":["吴秋兰|四碗。行，你再给我拿只小的。","陈小满|我俩吃一碗就行。","远然|那我先把香菜挑出来。","陈小满|给我呀。怎么跟我妈一样。"],
	"bead_other":["吴秋兰|这是要把门口排队买肉的也喊进来？","陈小满|他把外头那几只猫也算了。","远然|她凑近一点，一粒一粒教我往回拨。"],
	"fifth_bowl":["!shop_bowl","远然|碗底下用钉子錾了个「满」。沿儿上有个小豁口。",
		"!shop_right","陈小满|四岁磕的。我姥姥一指，我就搁那儿喝。现在一端起来，还先转半圈。",
		"!shop_turn","远然|我把豁口转过去。","!shop_back","远然|她拿起来，又给转回来了。","!shop_free"],
	"shift_book":["远然|午后，吴秋兰。晚班，王素梅。门窗，陈小满。",
		"陈小满|原来是食品站的账房。下班早的来帮夜班的接孩子。我妈上夜班，王姨替她接我。",
		"远然|那你妈怎么又卖肉？","陈小满|食堂改包给个人了。早上站柜台，晚上还得回来给第二拨人留饭。",
		"陈小满|有个夏天我想她了，就把窗户全打开。她查到最后一扇，准得进来。"],
	"lunch_tin":["远然|五层饭盒，一掂，最上面那层沉甸甸的。","吴秋兰|小满，谁让你往里头塞石头的？",
		"陈小满|妈，你打开再说。","吴秋兰|……这不还是石头嘛。","陈小满|我头一回给人家画招牌，拿钱买的砚台。她练字用。"],
	"mending":["远然|挂历底下，几块砖是新的。",
		"陈小满|我姥爷让人来补的。他担心我妈记不住，拿录音机给她说了四十五分钟。",
		"远然|我贴着听了听。","陈小满|听出什么了？","远然|关火。","吴秋兰|小满！面汤漫出来了！"],
	"latch":["远然|窗框松了。风一来，跟有人拿勺子敲碗似的。","陈小满|我妈说听久了就听不见了。","远然|真行？","陈小满|不行。"],
	"little_apron":["远然|小围裙的下沿，接了两截不同颜色的布。",
		"陈小满|大人总说小孩长得快，不值得重新做。一直往底下接。","远然|那这道红的是哪一年？",
		"陈小满|我上三年级。我妈说，门口算到第三根电线杆，我一个人就敢去学琴了。"],
	"noontable":["!shop_ask","吴秋兰|明儿就要往外挂。先商量好，写上去就有人来问。",
		"陈小满|我就想礼拜天借张桌子。上午俩钟头，来画画的不用掏钱。",
		"吴秋兰|人家真送来四个小的，你一个人带得过来？还得给人往摊上送饭。",
		"远然|粉笔在我手里。她伸出手，等着我。",
		["我也来。礼拜天我有空。","小满，给。你想怎么写？","help_out","give_chalk"]],
	"help_out":["!shop_help"],
	"give_chalk":["!shop_chalk"],
	"plan_teach":["陈小满|你先坐窗跟前，让我看看。","远然|我坐下来，膝盖比桌子还高。",
		"陈小满|行。你当头一个模特。","吴秋兰|模特可不管饭啊。",
		"远然|第二个礼拜天，四个小孩画了我八只耳朵。她说都挺像，攒一块儿，够听一辈子。","!shop_july"],
	"plan_carry":["陈小满|你看，窗底下也坐着人。画板没地儿搁。",
		"吴秋兰|你俩先帮我送一圈。","远然|一人提一摞，走到最远那家，提梁把手勒红了。",
		"陈小满|饭盒搁膝盖上。你看，这不就是块画板？","远然|打那以后，她画一个摊主，我给底下写人家一天吆喝得最多的那句。","!shop_july"],
	"plan_post":["陈小满|我不带。就在这儿挂个兜。","远然|小满写了四行。画一张，放进去。下星期来，换一张。",
		"吴秋兰|那你给谁换？","陈小满|我也想好了。","远然|她把粉笔递还给我。这回，我接住了。","!shop_july"],
	"plan_nap":["陈小满|我改主意了。妈，你先别忙。","远然|她写，星期日午后一时至二时，歇晌。",
		"吴秋兰|花一上午挂块不做买卖的牌。","!clock_nap","!shop_july"],
	"hold_chalk":["!shop_stubs","远然|我刚要把那几个粉笔头扔了。小满把碗往我这头一推。",
		"陈小满|放这儿。没考完呢。","远然|这个还拿来装饭吗？","陈小满|它去年就磕通了。跟我妈要的，来搁粉笔。谁扔谁天天倒垃圾。",
		"远然|碗沿上粘着一圈胶布。我把剩下的白粉笔拣出来，沿着缺口排了半圈。","!shop_release"],
	"offer_return":["!shop_find","门卫|对了，姓远？有个蓝边碗，刚从你们旧柜子里翻出来。","远然|还有半截粉笔，粘在那圈旧胶布上。",
			"远然|打从搬走，我就没往菜市场那边拐过。",
			["明天去旧菜站，把碗还了。","拜托门卫顺路捎给她。","again_market","skip_market"]],
	"again_market":["远然|第二天下午五点，我跟门卫借了辆车。车座还是有点儿高。","!shop_later","远然|早市早就散了。北窗里留着一盏灯。"],
	"skip_market":["!shop_send","远然|门卫问，要给人捎句话吗？","远然|我想了想，请他把碗沿儿上那点胶带揭了。她知道那儿有个豁口。","!end"],
	"sign_today":["远然|牌子的字重新漆过。粉笔写的那四个角，没舍得擦。"],
	"seats_today":["远然|地上有两排凳子腿磨出来的白印。","!shop_roll"],
	"seam_today":["远然|兜口换过一圈布。我一摸，底下那排针脚还在。","!shop_fabric"],
	"beads_today":["远然|有一粒红珠子不大听使唤。","!shop_rattle","屋里的人|五碗，香菜搁小碟里。","远然|隔着门帘，我也不知道该管她叫王姨，还是吴姨。"],
	"window_today":["远然|从这儿往外看，鱼摊跟前的地还湿着。","!shop_glue"],
	"reopen":["!shop_today","远然|最后一页光写了个日子。右下角，压着一把小钥匙。","纸条|六点半，来人换班。愿意等，就在底下留个名字。",
		["我把车推了进来。","明早我来替半天。","stay_here","come_later"]],
	"stay_here":["!shop_wait"],
	"come_later":["!shop_pass","远然|我写下手机号，把明早八点圈了起来。",
		"远然|第二天七点半，手机响了。","陈小满|你出门了没？","远然|嗯。","陈小满|那你站在鱼摊那儿别动。往地上没水的地方看。","!end"]}
const AFTER={
	"teach":["远然|从那年五月往后，礼拜天的签到本上常有个歪歪的「远」。",
		"远然|我只来了七次。剩下的，董小冬说，画过的人也算来过。","远然|他替我签了三年。"],
	"carry":["远然|打开签到本，掉出来一叠饭票。","饭票背面|鱼摊，不要尾巴。布头摊，最后两尺。修鞋摊，明天一定。",
		"远然|一面是她画的人，一面是我写的字。单单最后一个没写完。"],
	"post":["远然|第五本里夹着画。我抽出一张。街对面，从修表铺里往外看。",
		"远然|每个人都说画他的人长什么样。她把这些人一个一个画回来。最后一张，画的是一只没跟上车的手。"],
	"nap":["远然|每一页都空着同一个钟头。","吴秋兰的字|小满两点上班。如有提前叫醒的，罚洗碗。","远然|底下是我写的。罚过了。"],
	"guest":["远然|这是食品站的旧账房。墙上那架教小孩的算盘，漆快掉光了。","远然|签到本第一页，四个孩子，五只碗。有一只碗底下，錾了个「满」。"]}
const TONIGHT={
	"teach":["陈小满|董老师，模特到了。","男孩|还收钱吗？","远然|不收。","陈小满|以前年轻，不要钱。现在得管饭了。"],
	"carry":["陈小满|修鞋摊。明天一定。","远然|补好。","陈小满|写完吧。现在他家卖早点了。","远然|那你明天吃什么？"],
	"post":["陈小满|换一张。","远然|我没带画。","陈小满|那就坐好，我画你。下回再跟你收。","远然|她从兜里摸出一段没削的铅笔，坐在了我对面。"],
	"nap":["陈小满|刚醒。","远然|现在还歇那一晌？","陈小满|我妈交班，回回提早一刻钟来替我。她都知道。"],
	"guest":["陈小满|你怎么找来的？","远然|我记得那几盆蒜。","陈小满|那是水仙。","远然|我知道。"]}

var shop=Shop.new()
var table=preload("res://scripts/play/market_table.gd").new()
var running=false
var adult=false
var rest=[]
var found=preload("res://scripts/world/borrowed_bowl.gd").new()
var rattles=4.

func look(g,place,at,fov):
	rest=[g.player.transform,g.eye.transform,g.eye.fov,g.focusing]
	g.hold_view(place,at,fov)

func release(g):
	if rest.is_empty():return
	g.player.transform=rest[0]
	g.eye.transform=rest[1]
	g.eye.fov=rest[2]
	g.focusing=rest[3]
	rest=[]

func enter(g,later):
	adult=later
	if found.node:found.node.hide()
	running=true
	g.late=true
	g.focusing=false
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.girl.visible=not later
	g.girl.position=P+Vector3(-1.483,.0,-2.135)
	g.girl.rotation.y=.574
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.following=false
	g.girl.update_contact()
	g.girl.feeling=.294
	g.ui.band=""
	g.ui.date_card="旧菜站    ·    2006 年 6 月" if later else "第五只碗    ·    2001 年 5 月 1 日"
	g.ui.date_time=4.07
	g.ui.tape_choice=false
	shop.enter(g,later)
	preload("res://scripts/audio/kitchen.gd").prepare(g.snd)
	rattles=4.717
	g.snd.air.volume_db=-31.
	g.snd.hum.volume_db=-41.
	g.place(P+Vector3(.903,.0,2.581),P+Vector3(-.438,1.064,-1.284))
	g.snd.fx("bowl_edge",-19.,.824)
	g.ui.tip("门边的牌子，字又描过一遍。" if later else "门口挂着小黑板。抬头看看，钟怎么不走了？",4.3)

func leave(g):
	if not running:return
	g.room.enamel.set_shader_parameter("breeze",.0)
	running=false
	shop.leave()

func tick(g,dt):
	shop.slide(dt)
	shop.display_note(g.read)
	if g.ui.game or g.read.has("pouch_wedge"):return
	rattles-=dt
	if rattles<.0:
		rattles=8.338
		g.snd.fx("green_bead",-21.,.674,TARGETS.latch[0])
		g.snd.fx("pipe",-31.,1.547,TARGETS.latch[0])

func offer(g,candidates):
	if adult:
		for k in ["seats_today","sign_today","beads_today","window_today","seam_today"]:
			if k=="seam_today" and not g.read.has("noon_stitch"):continue
			if not g.read.has(k):candidates.append(k)
		return
	for k in ["sit_four","counting","stitching"]:candidates.append(k)
	for k in ["fifth_bowl","shift_book","lunch_tin","mending","latch","little_apron","her_hands"]:
		if not g.read.has(k):candidates.append(k)

func seat_reply(r):
	var layout=r.noon_seats
	var check=Work.needs(layout)
	var words=[]
	if r.has("noon_rank"):words.append("远然|那一会儿，我真以为来这儿吃饭也要带上成绩单。")
	if check[0]:words.append("陈小满|小琴在这儿正好。她哥招手的时候，饭也快凉了。")
	elif not check[1]:words.append("陈小满|牛牛和小琴一会儿又要抢着洗碗。谁洗谁就不用坐这儿。")
	else:words.append("陈小满|她哥一会儿来，帮小琴看一眼门。")
	if check[2]:words.append("远然|小冬看得慢。大冬先从最后一页往前看，两个人正好碰上。")
	elif check[1]:words.append("陈小满|牛牛左边没人，这回胳膊肘能搁上去了。书我给他们轮着翻。")
	else:words.append("陈小满|等他们来，叫他们自己再摆一遍。")
	if Work.free_window(layout):words.append("陈小满|真给我留了？我以为你没听见。")
	else:words.append("陈小满|窗底下是"+Work.NAMES[layout.find(1)]+"。行，我先不把画板拿出来了。")
	return words

func event(g,cmd):
	match cmd:
		"shop_entry":
			g.play_lines("may_first")
			return true
		"shop_arrive":
			if g.read.has("dub_shelf"):g.timeline.push_front("陈小满|答应你看那堵墙的。喏，新砖底下是旧的。")
		"shop_chairs","shop_beads","shop_sew":
			table.begin(g,shop,cmd.trim_prefix("shop_"))
			return true
		"shop_check":g.timeline=seat_reply(g.read)
		"shop_five":g.snd.fx("bowl_edge",-16.,.983)
		"shop_bowl":
			look(g,P+Vector3(1.515,-.402,-1.736),P+Vector3(1.266,.503,-2.572),29.)
			shop.fifth.tilt(true)
			g.snd.fx("bowl_edge",-16.,.863)
		"shop_right":shop.fifth.tilt(false)
		"shop_turn":shop.fifth.face=2.81
		"shop_back":shop.fifth.face=.0
		"shop_stubs":
			var bowl=g.june.china.node.global_position
			look(g,bowl+Vector3(.25,-.919,.752),bowl+Vector3.UP*.04,31.)
			g.snd.fx("tin",-20.,1.28)
		"shop_find":
			g.mist.hide()
			var edge=Vector3(147.127,.807,-.024)
			found.put(g,g,edge,true,true)
			g.hold_view(edge+Vector3(.141,-.926,-.592),edge+Vector3.UP*.042,36.)
			g.snd.fx("tin",-18.,.924)
		"shop_free","shop_release":release(g)
		"shop_ask":
			g.snd.fx("pencil",-14.,.726)
			g.hold_view(P+Vector3(1.844,0.,-1.443),P+Shop.BOARD,49.)
		"shop_help","shop_chalk":
			g.read.noon_voice="help" if cmd=="shop_help" else "chalk"
			var how=Work.result(g.read)
			shop.sign.text=Work.LABEL[how]
			shop.chalk.text=Work.NOTICE[how]
			g.girl.rotation.y=1.184
			g.hold_view(P+Vector3(.117,0.,-1.891),g.girl.position+Vector3.UP*1.304,44.)
			g.play_lines("plan_"+how)
			return true
		"shop_july":
			g.play_lines("after_may")
			return true
		"shop_send":g.read.noon_after="send"
		"shop_pass":
			g.read.noon_after="pass"
			if g.read.has("pouch_market_note"):g.timeline.insert(2,"陈小满|你留的电话我看见了。打了第一个号，白班说厂子不归他们管了。")
		"shop_roll":
			if g.read.has("noon_seats"):
				var plan=g.read.noon_seats
				if Work.free_window(plan):g.timeline.append("远然|北窗正当中多了一道宽印。给画架挪的。")
				else:g.timeline.append("远然|"+Work.NAMES[plan.find(1)]+"原来坐这里。我的笔搁进桌上那道沟里，自己滚了一寸。")
				if Work.needs(plan)[2]:g.timeline.append("远然|大冬小冬那本书，叶子都翻毛了。")
			else:g.timeline.append("远然|四个孩子的名字还在。")
		"shop_fabric":
			g.timeline.append({"page":"远然|里面放了四页纸，平平整整。","spoons":"远然|筷子比我记得的长了。","fold":"远然|那几个三角还在。我没往外拿。"}[Work.pocket(g.read)])
		"shop_rattle":
			g.snd.fx("green_bead",-11.,1.17)
			if g.read.get("noon_count")==5:g.timeline.push_front("远然|还是五。")
		"shop_glue":
			if g.read.has("pouch_wedge"):g.timeline.append("远然|有块橡皮硬得跟砖一样。窗框一落，把「借」字留了一半在木头上。")
		"shop_today":
			g.hold_view(P+Vector3(-1.592,.0,-.748),TARGETS.reopen[0],46.)
			g.timeline=AFTER[Work.result(g.read)]+g.timeline
		"shop_wait":
			g.read.noon_after="stay"
			shop.from_open=.01
			g.snd.fx("door",-14.,.847)
			g.hold_view(P+Vector3(1.477,.0,-1.231),P+Vector3(-1.351,1.366,-2.948),54.)
			g.timeline=["远然|有人在外头，把车铃揿了两声。"]+TONIGHT[Work.result(g.read)]
			if g.read.has("pouch_market_note"):
				g.timeline.insert(1,"陈小满|给，你的纸条。头一个号前面得添个三。")
				g.timeline.insert(2,"远然|都这么多年了。")
				g.timeline.insert(3,"陈小满|我打过。")
			if g.read.has("her_hands"):g.timeline+=["陈小满|手伸出来。","远然|我把手贴到那条线底下。","陈小满|还是长一公分。"]
			else:g.timeline+=["远然|风把窗子推开了一条缝。她从外面往里推，我从里面往外推。"]
			g.timeline+=g.clocks.later(g.read)
			g.timeline.append("!end")
		_:push_error("Unknown market cue "+cmd)
	return false

func recall(g,id):
	var r=g.read
	var how=Work.result(r)
	if id=="sit_four" and r.has("noon_seats"):g.timeline=["陈小满|董家兄弟可说了，让他俩坐一块儿。","!shop_chairs"]
	if id=="counting" and r.has("noon_count"):g.timeline=["吴秋兰|再给我报一遍。刚才抽油烟机响，没听清。","!shop_beads"]
	if id=="stitching" and r.has("noon_stitch"):g.timeline=["陈小满|顺着原先那根线拆就行。","!shop_sew"]
	if id=="bead_other":
		var n=int(r.get("noon_count",0))
		if n<4:g.timeline=["吴秋兰|留这点儿哪够吃？","陈小满|他怕咱家面不够，给你省着呢。","远然|她从我手底下挤进来，拇指往上一抬。"]
		elif n==6:g.timeline=["陈小满|四个孩子，还有……我。第六个是谁啊？","远然|来拿饭盒那个。","吴秋兰|行，你俩都把手洗洗。"]
	if how=="guest":return
	match id:
		"summer_text":
			var extra={"teach":"陈小满|小冬问我，暑假还画不画耳朵。借你们家河用用，给他换个题。",
				"carry":"陈小满|今天不用送饭。摊上都说，看见咱俩一块儿来，就知道面又坨了。",
				"post":"陈小满|袋子里那张河，是你放的吧？画得也太窄了，铅笔一横就架了座桥。",
				"nap":"陈小满|我妈说她礼拜天补过觉了，让我出去撒一天欢。"}[how]
			var place=g.scenario.anchor(g.timeline,"shallow")
			if place>=0:g.timeline.insert(place,extra)
		"at_work":
			if how=="carry":g.timeline.insert(2,"陈小满|送饭改送货了？那我今儿替你把招牌也拍了。")
		"video_call":
			if r.get("noon_count")==5:g.timeline.push_back("陈小满|奶奶，我也算一个。跟他们一桌就行。")
		"dorm":
			if how=="post":g.timeline.push_front("王杰|袋子里那条鱼我拿来演一晚上。你跟小满说一声。")
			if r.get("noon_rank",false):g.timeline.push_front("远然|王杰摆了四只缸子。我的那只，底下还写着三十七。")
		"goodbye":
			var end={"teach":"陈小满|这回耳朵都露出来了。记着给董老师也洗一张。",
				"carry":"陈小满|那一摞饭票我钉成一本了。你那几句吆喝，等我回来看还听不听得见。",
				"post":"陈小满|照完了放进老地方，左边那个兜。咱俩一人一张。",
				"nap":"陈小满|中午有一刻钟我谁也没喊，就在里屋坐着看她睡。"}[how]
			g.timeline.insert(g.scenario.anchor(g.timeline,"after_exams")+1,end)
		"blackrag":g.timeline=LINES.hold_chalk+g.timeline
		"june_window":
			var pos=g.scenario.anchor(g.timeline,"plan")
			if pos>=0:
				g.timeline[pos]={"teach":"陈小满|菜站那张桌子做大一点。我妈看饭，我教画，省得你老弓着腿。",
					"carry":"陈小满|这回买一张长桌。把咱俩那一摞招牌摆开，还能空一半出来教小孩。",
					"post":"陈小满|我妈看着饭，我教画。谁能来就来，来不了，就把画搁兜里。",
					"nap":"陈小满|还按小黑板上写的，下午两点才开门。我教画，早上她睡她的。"}[how]
			if r.has("pouch_wedge"):
				g.timeline[g.scenario.anchor(g.timeline,"loose_window")]="陈小满|上回你垫的那块儿还挺好使。这块儿，留着垫下一扇。"
		"lastglass":
			var tail=g.timeline.find("!end")
			if tail<0:return
			g.timeline.remove_at(tail)
			g.timeline+=LINES.offer_return
