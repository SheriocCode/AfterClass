extends RefCounted
const Yard=preload("res://scripts/world/coach_yard.gd")
const Case=preload("res://scripts/play/bag_tiles.gd")
const Mail=preload("res://scripts/play/local_stamps.gd")
const P=Yard.P
const ARRIVE={"meet":["sendoff","coach_morning"],"mail":["mailbox","coach_post"]}
const TARGETS={
	"sendoff":[P+Vector3(3.042,1.357,-3.519),"把相片递给小满，送她上车","二号站台，走到车门边。想帮忙装箱，先去行李台。",2.898],
	"pack_bag":[P+Yard.TABLE+Vector3(.0,.196,.0),"帮小满把画夹装进箱子","",2.116],
	"teastall":[P+Vector3(5.257,1.144,2.61),"敲敲锅沿，挑一只蛋","",2.122],
	"mailbox":[P+Vector3(-2.739,1.159,1.841),"把照片投进邮筒","绿邮筒就在柜台右手。想多捎点东西，先去秤上称称。",1.768],
	"weigh":[P+Yard.POST+Vector3(.0,.111,.0),"借用邮局的秤，挑几张邮票","",1.933],
	"coach_seat":[P+Vector3(1.311,.591,5.44),"念念椅子上的留言","",1.878],
	"coach_notice":[P+Vector3(-6.492,1.804,1.198),"读夹在价目表里的信","",1.891]}
const LINES={
	"pack_bag":["陈小满|我妈说，先收我自己的。她的东西就两件，哪儿都能塞。",
		"远然|拿出来一看，足足摆了半桌子。",
		"陈小满|画夹跟外套得装进去。多出来的，我在车上抱着。","!coach_pack"],
	"teastall":["摊主|红铅笔画一圈的是煮了两回的。给你挑哪个？",
		["颜色浅的。","入味的。","pale_egg","dark_egg"]],
	"pale_egg":["!coach_pale","摊主|拿手里转一圈，磕中间。","远然|我照着磕了一下。热气扑上来，什么都看不清了。"],
	"dark_egg":["!coach_dark","摊主|当心啊，咸。","远然|老头又递过来个塑料袋。袋子底下，两片西瓜挨着冻在一块儿。"],
	"coach_seat":["远然|长椅背上钉着四块三合板。第一块上拿圆珠笔写着，妈，我到省城再给你打电话。",
		"远然|第二块有人回，到了就去睡，别打，贵。",
		"远然|第三块上抄了个区号。第四块字都重了，得把手掌贴上去，才摸得出来是个好。"],
	"coach_notice":["代办员|不是死信。地址写得可全了，北巷口第三盏灯底下。",
		"远然|那怎么还压在这儿？","代办员|他今儿才来柜上说，那头装了两盏新的。你看，这不正给改着呢。"],
	"weigh":["代办员|本县六毛，过了二十克再加六毛。图案自己挑，你看哪张像她就贴哪张。",
		"远然|我把那两张照片放上去。红针过去了，又往回让了一点儿。",
		"代办员|别怕，还装得下。","!coach_weigh"],
	"sendoff":["!coach_board","陈小满|你往后退一点，再退一点。","远然|够了吧？",
		"陈小满|嗯，就这儿。洗出来那张相片，你就站这么远。",
		"远然|我把照片递给她。她把第二张翻到背面，拿指甲盖儿在空白处按了个窝。",
		"陈小满|你站这儿。","!coach_roll",
		"远然|车开出去，门边儿的玻璃在我眼前晃了一下。我跟她重在同一扇窗上。",
		"!adult_day","远然|四年后。门卫推开小窗，问我吃了没有。我回头，校门口卖茶叶蛋的摊子还在。"],
	"mailbox":["远然|我把信推到一半。铁皮里头响了一声。",
		"代办员|松手。它底下有个斜坡。","!coach_drop",
		"远然|从我松手到它落地，够说一句挺长的话。我光顾着听了。",
		"!adult_day","远然|四年后。门卫还没听完我报的地址，就从窗户里递出一封信。"]}
# The four things a passenger might keep on her knees. In 2006 their use
# has changed and the mother is the one who keeps some of them.
const ON_KNEES=[
	["陈小满|小心，刚拆了一半。","远然|毛巾上的陈字剩个东。","陈小满|我妈下礼拜去新食堂试工，给她改回吴。厂里头一直管她叫小陈家的。","远然|我帮你捏着线头。","陈小满|等一下。咱俩先把这两个字并排摆一回。"],
	["陈小满|给我留一个不剥的。","远然|给你妈的？","陈小满|往前坐两排的是我妈的师傅。她俩一个车间干了十一年，见了面还问，你上哪儿去呀。","陈小满|一会儿我就说，阿姨，这个得借你膝盖上磕一下。"],
	["远然|饭盒里怎么一点儿动静都没有？","陈小满|你开开。","远然|一张夜大的结业证，衬在她妈剪下来的秋衣袖子里。","陈小满|我给她买了个证书夹，她嫌那个拿手上显摆。饭盒就能显摆了。"],
	["陈小满|我得用这个数一数。","远然|数过了，铅笔四根。","陈小满|数你。拿一根竖起来，对着车窗。刚开车你有这么高，到拐弯还有一点点。","远然|你别先把脑袋探出来啊。","陈小满|用不着。我坐你这边儿。"]]
const AFTER_RIDE=[
	"远然|她给我寄过一条洗过的蓝毛巾。绣着吴秋兰。翻个面，背后是我的「远」，那个走之拖得老长，够坐两个人。",
	"远然|打那儿以后，她妈跟那位师傅伙着开的早点摊，吃早点能碰上她俩斗嘴。一个嫌蛋太咸，一个坚持得煮两回。",
	"远然|有年元旦在车站碰见吴姨。她把自己的新工作证装进塑料皮，还专门拿出来，叫我瞅瞅相片歪没歪。",
	"远然|她给我寄来四个远然。第一个一支铅笔高，第四个只剩一粒铅笔灰。最大的那个，脚边有两个影子。"]
const ENCLOSED=[
	"远然|描图纸上，她把合照里每个人的鞋都勾了一遍。空出来的两只，是留给我的。",
	"远然|校刊空白处多了一串小脚印，末尾是她写的，退稿请退到食堂后门。",
	"远然|她把七路车的时刻表往后接了一截。最后两站，一个是我下班的地方，一个是她住的院子。"]
const POSTAGE=[
	"陈小满|麻雀这张翅膀上有个白点，你挑的？我拿笔给它点了个眼。",
	"陈小满|我拆槐花那张的时候，用上了我妈泡邮票的茶缸。她说，弄湿一整张信封的，跟她年轻时候一个样。",
	"陈小满|这座塔总算画正了。你给我画过五座，五座全往右歪。",
	"陈小满|桥最底下那孔，你得拿放大镜看。里边有个钓鱼的人，那是我爷爷。"]
var yard=Yard.new()
var bag=preload("res://scripts/play/case_game.gd").new()
var letter=preload("res://scripts/play/post_game.gd").new()
var running=false
var early=false
var roll=-1.
var dropping=false

static func valid(r):
	for key in ["pack_bag","weigh","teastall"]:
		if r.has(key) and (not r[key] is bool or not r[key]):return false
	if r.has("rain_reply") and r.rain_reply not in ["meet","mail"]:return false
	if r.has("coach_case")!=r.has("pack_bag") or r.has("coach_letter")!=r.has("weigh"):return false
	if r.has("coach_egg")!=r.has("teastall"):return false
	if r.has("coach_egg") and r.coach_egg not in ["pale","dark"]:return false
	if r.has("coach_case"):
		if r.has("coach_letter") or r.get("rain_reply","meet")!="meet":return false
		if not Case.new().valid(r.coach_case):return false
	if r.has("coach_letter"):
		if r.get("rain_reply","mail")!="mail":return false
		if not Mail.valid(r.coach_letter):return false
	return true

func enter(g,id):
	g.drizzle.leave(g)
	g.june.leave(g)
	g.late=true
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.ui.band=""
	g.ui.tape_choice=false
	early=id=="sendoff"
	g.ui.date_card="七月十日    ·    清早五点四十" if early else "七月一日    ·    下午四点一刻"
	g.ui.date_time=3.877
	running=true
	roll=-1.
	dropping=false
	yard.enter(g,early)
	bag.setup(g,yard,early)
	letter.setup(g,yard,not early)
	if early:bag.present(g.read.get("coach_case",[]),false)
	else:letter.present(g.read.get("coach_letter",[]),false)

func leave(g):
	if not running:return
	running=false
	roll=-1.
	yard.leave(g)

func offer(g,candidates):
	for id in ["teastall","coach_notice","coach_seat","pack_bag" if early else "weigh"]:
		if not g.read.has(id):candidates.append(id)

func tick(g,dt):
	yard.tick(dt)

# Keep the close-up in the normal pausable game layer. A second click
# during the toss must not reopen the same door or post the letter twice.
func draw(_u):pass
func input(_g,_ev,_key,_click):pass
func cancel_press():pass

func step(g,dt):
	if roll<.0:return
	roll+=dt
	if dropping:letter.drop(g,roll)
	else:yard.drive(g,roll)
	if roll>(1.243 if dropping else 1.517):
		roll=-1.
		g.ui.game=null
		g.ui.dot=true
		if dropping:g.snd.fx("paper",-11.,.764)
		g.advance()

func event(g,cmd):
	match cmd:
		"coach_board":yard.board(g)
		"coach_pack":
			bag.begin(g)
			return true
		"coach_weigh":
			letter.begin(g)
			return true
		"coach_pale":g.read.coach_egg="pale"
		"coach_dark":g.read.coach_egg="dark"
		"coach_roll","coach_drop":
			g.ui.game=self
			g.ui.dot=false
			dropping=cmd=="coach_drop"
			roll=.0
			if dropping:
				g.snd.fx("paper",-13.,1.273)
				letter.drop(g,.0)
			else:
				bag.root.hide()
				g.snd.fx("key",-10.,.626)
				yard.drive(g,.0)
			return true
		_:push_error("Unknown station cue "+cmd)
	return false

func contents(data):
	var list=[]
	for n in ENCLOSED.size():
		if data[0]&(1<<n):list.append(ENCLOSED[n])
	if list.is_empty():list.append("远然|信封里只有两张照片，她就把信封整个儿拆开，反过来，写了满满一面。")
	return list

func recall(g,id):
	var r=g.read
	var egg=r.get("coach_egg","")
	if id=="sendoff":
		var before=[]
		if egg=="pale":before=["陈小满|你把眼镜摘一下。","远然|她像撕贴纸一样，帮我从镜片上揭掉了一小片蛋壳。"]
		if egg=="dark":before=["陈小满|西瓜分不开？","远然|咱俩一人咬一头。","陈小满|就你办法多。"]
		if not r.has("coach_case"):before.append("陈小满|我跟我妈把箱子捆上了。绳儿打了个死结，今儿晚上有活干了。")
		g.timeline=g.timeline.slice(0,1)+before+g.timeline.slice(1)
	if id=="mailbox":
		var before=[]
		if egg!="":before.append("远然|信封角上沾了一点油。我用手绢往外擦，擦出个小太阳。")
		if not r.has("coach_letter"):before.append("远然|我接过柜上贴好的信。六角钱，两张照片，别的没夹。")
		g.timeline=before+g.timeline
	if id=="lastdesk":
		var before=[]
		if r.has("coach_case"):before.append(AFTER_RIDE[bag.rules.lap(r.coach_case)-2])
		if r.has("coach_letter"):
			before=contents(r.coach_letter)
			before.push_front("远然|小满把头一封回信写在一张练习纸上。最后两行拐到格子外头去了。")
			before.append(POSTAGE[r.coach_letter[1][0]])
		if before:g.timeline=g.timeline.slice(0,1)+before+g.timeline.slice(1)
	if id=="lastglass" and r.has("pouch_sit"):
		var cut=g.scenario.anchor(g.timeline,"anyone")
		if cut!=-1:g.timeline.insert(cut,"远然|坐回去才想起来，我妈在长途电话里从来不说到了。她敲两下话筒，等我挂掉再打来。")
	elif id=="lastglass" and r.has("coach_seat"):
		var at=g.scenario.anchor(g.timeline,"anyone")
		if at!=-1:g.timeline.insert(at,"远然|在校门口给我妈打电话，说到了。这次她先挂，我一直等到话筒里嘟的一声。")
