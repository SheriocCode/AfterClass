extends RefCounted
# The last day in the factory flat. The girl is visiting her grandmother.
# The other flat, from the story of the telephone, is her mother's.
const Site=preload("res://scripts/world/half_storey.gd")
const Tune=Site.Tune
const Reply=preload("res://scripts/chapters/spring_reply.gd")
const P=Site.P
const TARGETS={
	"halfstorey":[P+Site.BIKE,"和小满推车出院子","出了门洞，左边车库前面是她的绿自行车。",2.472],
	"loft_pear":[P+Site.PAN+Vector3.UP*.131,"捞一个冻梨","",1.987],
	"loft_fan":[P+Vector3(7.779,7.167,3.57),"拨一下扇叶","",1.779],
	"loft_bed":[P+Vector3(2.846,6.7,4.221),"找褥子底下的东西","",1.872],
	"loft_two":[P+Vector3(7.121,7.713,-.597),"摸摸晾着的校服","",2.914],
	"loft_tower":[P+Vector3(4.934,7.966,-1.89),"隔窗找水塔","",2.183],
	"loft_case":[P+Vector3(5.168,6.542,4.174),"把画夹垫在底下","",2.173],
	"loft_spoon":[P+Vector3(-.296,6.886,1.557),"拿扶手上的小勺","",1.69],
	"loft_meter":[P+Vector3(-1.862,7.74,3.927),"电表上夹着什么","",2.059],
	"loft_strip":[P+Vector3(-1.946,5.649,-3.081),"比一下个子","",1.554],
	"loft_book":[P+Site.PAPER,"摊开小人书","",1.864],
	"loft_sill":[P+Vector3(1.39,5.228,-3.612),"掀开花盆底下的布","",1.653],
	"loft_hook":[P+Vector3(-1.687,3.322,2.065),"数数王姨家的拖鞋","",1.771],
	"loft_sign":[P+Vector3(.719,4.827,4.769),"看看墙上那个贰","",2.102],
	"loft_bun":[P+Vector3(1.438,1.779,-3.797),"往上一提竹篮","",2.047],
	"loft_roof":[P+Vector3(-.943,2.879,-4.35),"踩高一点看屋顶","",2.29],
	"loft_mail":[P+Vector3(-1.225,1.705,4.475),"信箱里塞着半张纸","",1.844],
	"loft_yard_bake":[P+Vector3(-2.73,.939,8.842),"等笼屉冒汽","",2.291],
	"loft_yard_door":[P+Vector3(5.831,1.298,8.119),"听听卷帘门后面","",2.165]}
const LINES={
	"loft_first":["陈小满|上来吧。门开着呢。","远然|元旦，老厂放了半天假。我把车停在她姥姥家楼下。",
		"陈小满|对面门上也贴着福。你怎么找着的？","远然|闻见梨味儿了。",
		"陈小满|冻得梆硬的，还能有味儿？","远然|你妈在底下告诉我的。她还说，你们今天搬家。",
		"陈小满|嗯。姥姥往后住我们家。我妈跟她猜拳，谁赢谁睡外头。","远然|外边那屋大？","陈小满|有人半夜起来，先冻醒外边那个。她俩都想睡外头。",
		"陈小满|窗根那一盆，吃多少捞多少。走的时候帮我带上二楼半的书。"],
	"loft_pear":["远然|咱俩当时说的，一人一半吧。","陈小满|那你知道该挑哪个了。","!loft_cold"],
	"loft_bite":["远然|我使了把劲儿，拔下梨把。","陈小满|别挤，先嘬一口。",
		"远然|她也凑过来，咬住另一边。牙一碰，我们俩都以为咬着核儿了。"],
	"loft_fan":["远然|箱子口都捆好了，电扇还在外边。","陈小满|二挡卡住了。搬运的说这个不要了吧。","远然|你怎么说？","陈小满|我要二挡干吗？我有一挡，还有三挡呢。","远然|她把插头上的两片铜，掰到一样齐，用手绢包了。"],
	"loft_bed":["远然|一沓小票，全是二分钱买的？","陈小满|厂门口有个公用电话，旁边一摞小纸片。我拿回来练字。","远然|兰、兰、兰。","陈小满|再翻。","远然|请准吴秋兰同志提前一小时下班。","陈小满|盖的章是半个土豆。那会儿我还不知道得交到哪儿去。"],
	"loft_two":["远然|我认识那件绿的。你上回把墨水洒上去，半天不敢站起来。","陈小满|洗了三遍，发现是后头那人的。","远然|我的？","陈小满|你看你看，这才认出来。"],
	"loft_tower":["!loft_high","远然|塔上头有几个字。","陈小满|一车间。我小时候以为我妈在上头上班。","远然|那得爬多老高。","陈小满|她骑车往那边一拐，我就往上看。风吹得眼睛疼，也没看见她上梯子。","!loft_back"],
	"loft_case":["远然|你那么宝贝的画夹，垫汤盆？","陈小满|今天这夹子里，一张画也没有。","远然|真卖完啦？","陈小满|都送了。楼上楼下，一家留一张。不认识的，我敲门自个儿先说我是谁。","远然|我们家没分着。","陈小满|往下走半层。有一样专门给你留的。"],
	"loft_meter":["远然|有一小截铅笔，刚够两根手指头捏。","陈小满|谁家交了电费，给谁画个勾。","远然|三〇二空着。","陈小满|这一趟是我来收的。勾画在自己手上，洗了。"],
	"loft_spoon":["陈小满|小时候怕黑，我姥姥给我个勺。","远然|敲两下声控灯？","陈小满|压根就没装声控。铁栏杆一响，她就出来接我了。","!loft_pickup"],
	"loft_strip":["!loft_growth","远然|小满，七岁。八岁。快九岁。","陈小满|快九岁那条，是头上扎了个冲天辫。","远然|我给你量量现在。","陈小满|你把笔拿低点儿。","!loft_write","远然|她踮着脚，从我手底下站直。我在墙上写，快十八岁。","!loft_back"],
	"loft_sill":["远然|这一方布，四个角上都缝了扣子。","!loft_cloth","陈小满|一扣就是个书包。","远然|你背过？","陈小满|姥姥背过。四个扣子我给缝的。里头揣上两罐酱，她下棋前来这儿卖一趟。","!loft_back"],
	"loft_book":["远然|二楼半还真有一家。抽屉都安上了。","陈小满|进门自己拿凳子。","远然|哪儿有凳子？","陈小满|最上头一层台阶。","远然|抽屉里两本小人书，封皮一样。","陈小满|一本我的，一本咱俩的。你补几张，别都赖我。","!loft_comic"],
	"loft_done":["远然|她把四个书角在桌子上磕磕齐。","陈小满|这回，你往后翻。","远然|最后一张纸，比别的薄。隔着纸，两个人的脸叠在一块儿。"],
	"loft_hook":["远然|她家有几口人？","陈小满|两口。","远然|六双拖鞋。","陈小满|王姨管全楼人剪头发。轮到我，她就接根线，把电视往门口一搬。我转到哪边，她跟着我转。"],
	"loft_sign":["远然|二上头那横怎么补了三遍？","陈小满|隔壁那小孩上二年级了。","远然|教他大写？","陈小满|他就想把这层改成三楼。这样我姥姥能搬到他家对门。"],
	"loft_bun":["陈小满|六个。你拿一个，剩下掰开叫我妈数。","远然|钱往哪儿搁？","陈小满|篮子底下，有块布。","远然|她揭开布，等了半天，先出来的是根毛衣针。","陈小满|……原来她把这当针线笸箩了。"],
	"loft_roof":["!loft_low","陈小满|看见没？屋顶上那一圈。","远然|脚印？","陈小满|刚下雪的时候，一排麻雀。从那头走到这头。就为了喝烟囱边那口化了的水。","远然|有只老往回跑。","陈小满|那只我认得。","!loft_back"],
	"loft_mail":["远然|三〇二。有封信上写着二楼半。","陈小满|我们班王杰。","远然|他给你写信？","陈小满|试试看能不能寄到。给你也写了一封。","远然|怎么没收到。","陈小满|你的他光写了个「远方」。"],
	"loft_yard_bake":["远然|大爷，您原来在这一片卖过馒头没？","卖馍的|我原来上早班。轮到你姨下夜班，她帮我捎回来。","陈小满|大爷，是我。","卖馍的|你俩往边上站站。你看你俩把热气挡的，楼上都看不见我了。","远然|小满把我拽到一边，自己又往前挪了半步。"],
	"loft_yard_door":["!loft_roll","远然|铁皮门那头，屋里落了一样东西。","陈小满|我从前听见这个，就背起书包往楼下跑。","远然|钥匙响？","陈小满|我妈把车往墙上一靠。左边那个脚蹬子老掉。","!loft_rattle","陈小满|这回是她。"],
	"halfstorey":["吴秋兰|小满，水池底下那块儿砖给我扒拉出来。","远然|屋里还有东西？","陈小满|我小时候够不着水龙头，垫着洗手的。","吴秋兰|别给人家留个绊脚的。","远然|我拎着空暖壶，把自行车扶正。","陈小满|车给我。你也没戴手套。",["我跑一趟，给你取下来。","咱俩一块儿回去。","loft_alone","loft_pair"]],
	"loft_alone":["!loft_alone","远然|我一步跨两级，跑到三楼才想起来，我也不知道是哪块。","陈小满|窗根底下长的那块！","!loft_south","远然|我打开窗，往下看。","陈小满|你把窗开这么大干吗，冷不冷！","远然|我冲她摇了摇手，摇了好半天。她笑得往后退了一步。","陈小满|早知道你上去，我就站远点儿。","!loft_later"],
	"loft_pair":["!loft_pair","远然|我们俩一人拿一头，抬到二楼半。","陈小满|我歇会儿。","远然|砖有多重。","陈小满|你管呢。","远然|歇到第二回有人上楼，她把手往我这头挪了一寸。","陈小满|暖和点儿没？","!loft_later"],
	"loft_spring":["!stand_day","体育老师|高三体委，拍子交西看台。下礼拜开始，这节课给你们自己用。","陈小满|远然，咱们一共借了多少个？","远然|一副拍。","陈小满|我问的球。","远然|……最后那一个，挂树上了。","陈小满|还剩两分钟。哎，看桌上。敢不敢跟我比比？"],
	"loft_there":["远然|元旦刚过，收到两张明信片。","远然|一张寄给我，一张写着远方。都是小满画的。","陈小满|咱们换个地方写，省得你下回找不着。","!loft_fold"]}
var land=Site.new()
var pear=preload("res://scripts/play/thaw.gd").new()
var tale=preload("res://scripts/play/borrow.gd").new()
var pose=[]
var echo

static func valid(r):
	if not (r.get("loft_at",0) is int and r.get("loft_at",0) in range(7)):return false
	if not Tune.valid(r.get("loft_rhythm",[])):return false
	if r.get("loft_exit","alone") not in ["alone","pair"]:return false
	if not r.get("loft_carry",false) is bool:return false
	if r.get("loft_carry",false) and not r.has("loft_spoon"):return false
	if not preload("res://scripts/play/thaw.gd").valid(r):return false
	return preload("res://scripts/play/borrow.gd").valid(r)

func offer(g,ids):
	if g.phase!="halfstorey" or not land.running:return
	var return_to=Reply.shots(g.read).map(Reply.waiting)
	for id in TARGETS:
		if id=="halfstorey" or id=="loft_spoon" and g.read.has(id):continue
		if id=="loft_pear" and g.read.has("loft_ate"):continue
		if id in return_to or id not in g.read or id in ["loft_book","loft_pear","loft_tower","loft_roof","loft_yard_door"]:ids.append(id)

func recall(g,id):
	var r=g.read
	match id:
		"batch_flat","loft_first":
			if id=="batch_flat":g.timeline+=g.story.loft_first.duplicate()
			var here=g.timeline.size()-g.story.loft_first.size()+2
			if r.get("batch_for")=="me":
				g.timeline.insert(here,"陈小满|远然——收！")
				g.timeline.insert(here+1,"远然|三楼伸出一只手，攥着冻梨。她把中秋那天我的腔调学得一模一样。")
			elif r.get("batch_for")=="them":
				g.timeline.insert(here,"远然|她妈擦着车座，叫我先上楼。车筐里三个饭盒摞得老高，一人一个。")
				g.timeline.insert(here+1,"吴秋兰|上去跟小满说一声，这回可得等我。")
			if r.has("patch_note"):
				g.timeline.insert(here,"远然|我想起罐头盒子中间那根线。刚好够从这儿垂到一楼。")
		"loft_pear":
			if r.has("loft_keel"):g.timeline=["陈小满|还是你刚才那个。","!loft_cold"]
			elif not r.has("orange"):g.timeline[0]="远然|我能吃半个吗？"
		"loft_bite":
			var plate=[
				["陈小满|挑个带叶的。你跟我姥姥一样，看它叶子好看。","远然|这个算我送你一朵花。","陈小满|行。冬天的。"],
				["陈小满|最黑的留到最后，化出来最甜。","远然|我给你留一半。","陈小满|你嘴都没松，怎么留？"],
				["陈小满|这个磕过。一碰就出水。","远然|我去拿个碗。","陈小满|拿杯子。那个缺了一小块儿的。"]]
			g.timeline=plate[r.loft_ate]+g.timeline
		"loft_fan":
			if r.get("tile_speed")==1:g.timeline.insert(1,"远然|我凑过去拉个长音。小满立刻接上了，跟夏天一个调。")
		"loft_tower":
			if r.has("loft_bed"):g.timeline.insert(g.timeline.size()-2,"远然|你写给车间的假条，打算叫风筝捎上去？")
		"loft_case":
			if r.has("loft_page"):g.timeline[-1]="陈小满|哎，你刚才在二楼半看的那本，给谁的？"
		"loft_book":
			if r.has("loft_page"):g.timeline=["陈小满|我给你按住这边。你翻。","!loft_comic"]
			elif r.has("loft_draft"):g.timeline=["陈小满|上回翻到哪儿了？","!loft_comic"]
			elif r.get("creek_leaf")=="keep":
				g.timeline.insert(4,"远然|翻到那一片柳叶的地方，正好缺了中间那本。")
				g.timeline.insert(5,"陈小满|我画在你手心里那几个小人，你给它们洗掉了没？" if r.has("husk_ledge") else "陈小满|我给你补上了。")
		"loft_done":
			if Reply.done(r,"loft_sill"):g.timeline.append("远然|我把纸朝亮处一立，才看清他俩骑的是条大鲤鱼。")
			var middle=[
				["陈小满|他要提着馒头往上爬，手里还怎么拿伞？","远然|衣裳借给馒头披。"],
				["陈小满|你把这盏灯画得跟一颗梨似的。","远然|我按上头那只画的。"]]
			g.timeline=g.timeline.slice(0,1)+middle[r.loft_page[1]]+g.timeline.slice(1)
		"loft_bun":
			if r.has("town_delivery"):g.timeline+=["远然|卖馍的从哪儿上来？","陈小满|你听。","远然|篮子沿头上有六个深浅不一的小印。指甲盖大。"]
		"loft_yard_bake":
			if r.has("loft_bun"):g.timeline.insert(2,"远然|那馍是您给搁在篮子里的吗？")
			if r.get("north_shift",false):g.timeline.push_front("陈小满|你给我拍的那扇门，开了。")
		"halfstorey":
			if Reply.done(r,"loft_two"):
				g.timeline[-2]="陈小满|你左边，我右边。咱俩把车把分了。"
				g.timeline.insert(g.timeline.size()-1,"远然|空着的那两只手，刚好一人揣一个兜。")
			if r.has("pouch_shorter"):g.timeline.insert(3,"陈小满|你四岁半，我五岁。那两道杠怎么办，也给人家擦了？")
			elif Reply.done(r,"loft_strip"):g.timeline.insert(3,"陈小满|哎，墙上那一横，有没有法子也揭下来？")
			if r.has("loft_mail"):g.timeline.insert(1,"吴秋兰|你同学那个远方，是不是这孩子？")
			if r.has("loft_ate"):
				g.timeline.insert(g.timeline.size()-3 if Reply.done(r,"loft_two") else g.timeline.size()-1,"远然|她手背上沾了一小点梨汁。我也是。")
		"loft_pair":
			if Reply.done(r,"loft_two"):
				g.timeline[1]="远然|怕弄脏手套，我俩都拿光着的手去抬。这么别扭着走到二楼半。"
				g.timeline[-3]="远然|第二回有人上楼，她才把手套摘下来，给我垫在手底下。"
			if r.has("loft_page"):g.timeline.insert(g.timeline.size()-3,"远然|我看见抽屉还开着。这回谁也没提那本书。")
		"loft_alone":
			if Reply.done(r,"loft_two"):
				g.timeline[-3]="远然|我朝楼下举起左手。车棚边上，那只补过五个指头的右手也举了起来。"
				g.timeline.insert(g.timeline.size()-3,"!loft_wave")
			if r.get("loft_rhythm",[]).size()>2:g.timeline.insert(2,"远然|刚一停，那几声还追在我后头。")
		"folding":
			if Reply.done(r,"loft_mail") and not r.has("flight"):
				g.timeline.insert(2,"远然|中间那道折痕，照旧？")
				g.timeline.insert(3,"陈小满|嗯。写正点。上次才飞了两级台阶。")
			if r.has("loft_tower") and not r.has("flight"):
				g.timeline.insert(1,"远然|水塔跟前还有没有地方晾衣裳？")
				g.timeline.insert(2,"陈小满|你要能从这儿飞到那儿，自己看一眼。")
		"bags":
			if r.get("loft_rhythm",[]).size()>5:g.timeline+=["远然|铁栏杆轻轻响了两声。我把手揣在衣兜里。","远然|不是我敲的。"]
		"goodbye":
			if r.has("loft_page"):
				var i=g.scenario.anchor(g.timeline,"still_drawing")
				if i>=0:
					var reply="陈小满|借书要登记。你都借了快半年了。" if r.loft_page[2]==1 else "陈小满|你没看见？那人晾衣服，后头还有半扇窗。"
					g.timeline=g.timeline.slice(0,i)+["远然|《借一天》那本，什么时候出下册？",reply]+g.timeline.slice(i)
		"mailbox":
			if Reply.done(r,"loft_mail"):g.timeline.insert(1,"远然|收信人那栏，我从当中的陈字看起。往左看看，往右看看。")
			elif r.has("loft_mail"):g.timeline.insert(1,"远然|这次可不能只写远方。门牌号，收信人，我一个一个念过来。")
		"sendoff":
			if Reply.done(r,"loft_meter"):
				g.timeline.insert(g.timeline.find("!adult_day"),"远然|车玻璃上，她举着一小片纸。两个挨着的光点，一个一闪一闪，一个一直亮着。")
			if r.get("loft_exit")=="pair":g.timeline.insert(g.timeline.find("!coach_roll"),"陈小满|停，你把手往我这头挪一点儿。嗯。这样看得见。")
			elif r.get("loft_exit")=="alone":g.timeline.insert(g.timeline.find("!coach_roll"),"陈小满|还记得你从三楼冲我招手吗？这回我站远点儿了。")

	Reply.recall(g,id)

func focus(g,cam,at,fov):
	if pose.is_empty():pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(P+cam-Vector3.UP*1.58,P+at,fov)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.dot=false

func back(g):
	g.ui.margin_note=""
	if pose.is_empty():return
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.ui.dot=true
	g.focusing=false
	land.earlier=g.player.position-P
	pose.clear()

func pick(g):
	var turn=not g.read.get("loft_carry",false)
	g.read["loft_carry"]=turn
	land.parts.LittleSpoon.visible=not turn
	land.parts.LittleSpoon.transform=land.spoon_rest
	land.pulse=.0
	land.earlier=g.player.position-P
	g.snd.fx("tin",-17.,1.057)
	g.ui.tip("贴着栏杆走，走慢点儿试试。   F   收起小勺" if turn else "F   再拿出小勺",4.171)

func event(g,id):
	match id:
		"pickup":pick(g)
		"cold":
			pear.begin(g)
			return true
		"comic":
			tale.begin(g)
			return true
		"high":focus(g,Vector3(4.388,7.526,-.958),Vector3(5.62,10.183,-19.66),43.)
		"low":focus(g,Vector3(-.737,3.476,-4.136),Vector3(-.565,2.646,-7.31),29.)
		"growth":
			focus(g,Vector3(-1.316,5.936,-3.108),Vector3(-1.954,5.956,-3.191),48.)
			land.odds.view(g,"growth")
		"cloth":
			focus(g,Vector3(1.252,5.605,-3.44),Vector3(1.466,5.022,-3.526),43.)
			land.odds.view(g,"cloth")
		"write","join","call","echo","letter","folded","surname","send","ticket","shade","meal","taste":land.odds.view(g,id)
		"roll":
			land.odds.view(g,id)
			g.snd.fx("tin",-14.,.587,P+Vector3(5.811,1.622,7.983))
		"rattle":
			land.odds.view(g,id)
			g.snd.fx("tin",-19.,1.272,P+Vector3(6.191,.281,7.871))
		"pocket":
			focus(g,Vector3(6.138,7.63,-.381),Vector3(6.762,7.709,-.782),40.)
			land.cuffs(true)
		"pull":land.pulling=true
		"wear":land.lift_hand(g,1)
		"other":land.lift_hand(g,2)
		"lower":
			land.cuffs()
			back(g)
		"back":
			land.odds.reset(g)
			back(g)
		"alone","pair":
			g.read["loft_exit"]=id
			if is_instance_valid(echo):echo.queue_free()
			if id=="alone":
				focus(g,Vector3(-.821,7.557,2.967),Vector3(-.841,5.854,-3.871),61.)
				echo=Tune.repeat(g.snd,g.read.get("loft_rhythm",[]).slice(-9))
			else:focus(g,Vector3(.184,5.811,-2.122),PAPER_FOCUS,57.)
		"south":
			focus(g,Vector3(-.342,7.763,5.036),Vector3(2.181,1.043,10.26),31.6)
			land.yard_view(g)
		"wave":
			land.lift_hand(g,1)
			land.answer(g)
		"later":
			land.end_wave(g)
			land.cuffs()
			back(g)
			g.timeline=g.story["loft_there" if g.ui.home.active else "loft_spring"].duplicate()
		"fold":
			g.pending="halfstorey"
			g.saves.save(g)
			g.ui.home.open(g,true)
			return true
	return false

const PAPER_FOCUS=Vector3(-.656,5.319,-3.804)
