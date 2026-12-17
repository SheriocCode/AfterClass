extends RefCounted
# One summer photograph can make an old object in the winter flat worth
# looking at again. Opening the album, or pinning it, never spends the line.
const WHERE={
	"cuff":["loft_two","晾着的校服","三楼，摸摸校服左兜。","她那只左手套，刚好给我。"],
	"basin":["loft_sill","窗台下头","二楼半，找找那条鱼。","那条大鲤鱼，驮着葱。"],
	"cat":["loft_roof","屋顶那圈脚印","一楼半，踮脚往房上看。","又有一个人说她不会学猫叫。"],
	"kite":["loft_strip","记个子的墙","二楼半，带支铅笔来。","墙上那道印儿，有两个人宽。"],
	"wheel":["loft_yard_door","卷帘门","在楼底下等我妈回来。","那天轮到她妈先吃。"],
	"bird":["loft_mail","三〇二的信箱","进楼先往信箱里瞅一眼。","小满把自己的姓折在正中间。"],
	"wind":["loft_meter","墙上的电表","上三楼，我藏了个月亮。","一张车票，白天的月亮。"]}
const LINES={
	"cuff":["!loft_pocket","陈小满|左边兜里还有一样东西。","!loft_pull","远然|又是一只左手套。","陈小满|戴上试试。","!loft_wear","远然|那你呢？","陈小满|我习惯右手捏闸。你左手扶车把。","!loft_other","远然|她把右手举起来，五个指尖都打过补丁，跟我左手的一模一样。","!loft_lower"],
	"basin":["陈小满|再抬高一点儿。你看，花盆底下。","远然|骑鲤鱼的那俩小孩儿？","陈小满|盆漏了。我妈拿来种葱。我小时候还怕那根儿扎着他们。","远然|怪不得中间空出来一大片。","陈小满|嗯。给他俩留条道儿。"],
	"cat":["陈小满|东东。","!loft_call","远然|她把手拢在嘴边，冲着瓦檐学了一声。","!loft_echo","远然|半晌，有人隔着一层楼，原样学了回来。","远然|你姥姥？","陈小满|嘘。她也说她不会。"],
	"kite":["陈小满|杏树上，你爸掐的那道印儿，还找得着吗？","远然|找得着。去年刚到这儿。","远然|我在她耳朵旁比画了一下。","陈小满|你背过去。靠着我。","!loft_join","远然|她用铅笔杆抵着我俩的头，把刚画的那条线，往我这边又续了一截。"],
	"wheel":["!loft_meal","远然|她把车筐里的饭盒接过去。皮条慢慢往外松，没碰响铃。","吴秋兰|给你俩留的。","陈小满|妈，你张嘴。","!loft_taste","远然|她夹了一筷子鸡蛋，手在底下接着。她妈没腾出手，就着车把咬了一口。","!loft_back"],
	"bird":["!loft_letter","远然|她踮脚够了半天。信封卡在箱子顶上了。上头写着远方。她向我借来折了架飞机。","!loft_folded","陈小满|歪。你这名儿一边轻。","!loft_surname","远然|她拿笔在折缝正当中写了个陈字。","陈小满|你到楼梯那头去，胳膊张开。","!loft_send","远然|飞机停在第二级。她自个儿跑了过来。","!loft_back"],
	"wind":["陈小满|门关上，别挡着玻璃。","!loft_ticket","远然|她从电表后头抽出张车票，抵住窗户。","陈小满|夏天那趟车。你睡着了，售票员打了两个挨着的孔。","!loft_shade","远然|两个光点落在手背上。她拿一粒圆扣子盖住一个，慢慢地挪。半个月亮，一弯月牙。","陈小满|你爸那个得剪指甲。这个不用。","!loft_back"]}

# A first exposure from the early 0.8 builds stays at the top level.
# Every other leaf contains only its own photograph, rhythm and reply.
# Records are referenced directly here so a reply reaches the right leaf.
static func shots(r):
	if not r.has("pipe_kept"):return []
	return [r]+r.get("pipe_earlier",[])

static func find_shot(r,key):
	for shot in shots(r):
		if shot.pipe_kept==key:return shot
	return {}

static func at_place(r,id):
	if id=="" or not id.begins_with("loft_"):return {}
	for shot in shots(r):
		if WHERE[shot.pipe_kept][0]==id:return shot
	return {}

static func done(r,id):
	return at_place(r,id).has("pipe_later")

static func pending(r,key):
	return waiting(find_shot(r,key))!=""

static func waiting(r):
	if r.has("pipe_later"):return ""
	return WHERE[r.pipe_kept][0] if WHERE.has(r.get("pipe_kept","")) else ""

static func valid(r,shot=null):
	if shot==null:shot=r
	if not shot.has("pipe_later"):return true
	var view=shot.get("pipe_kept","")
	return WHERE.has(view) and shot.pipe_later is String and shot.pipe_later==WHERE[view][0] and r.get(shot.pipe_later) is bool and r.get(shot.pipe_later,false)

static func point(g,key=""):
	var shot=find_shot(g.read,key) if key!="" else g.read
	var id=waiting(shot)
	if id=="" or g.phase!="halfstorey" or not g.loft.land.running:return
	var here=WHERE[shot.pipe_kept]
	g.ui.pocket.ensure(g)
	g.ui.pocket.flag(g,g.spots[id][0],here[1],id)
	g.ui.tip(here[2],6.7)

static func recall(g,id):
	if g.phase!="halfstorey":return
	var shot=at_place(g.read,id)
	if shot.is_empty() or waiting(shot)=="":return
	var picked=shot.pipe_kept
	shot["pipe_later"]=id
	# Stay up on tiptoe until the person below answers.
	var at=g.timeline.find("!loft_back")
	if at<0:g.timeline+=LINES[picked]
	else:g.timeline=g.timeline.slice(0,at)+LINES[picked]+g.timeline.slice(at)
