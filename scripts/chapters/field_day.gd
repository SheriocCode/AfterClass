extends RefCounted
# The ride back lasts one sentence for Xiaoman. Farther down the slope
# the child can spend as long as he likes, without a quota or a bell.
const Hill=preload("res://scripts/world/terrace.gd")
const P=Hill.P
const TARGETS={
	"backhill":[P+Hill.CART+Vector3(-.389,.778,.579),"把外套挂回车帮","想回去就找搭着爸爸外套的三轮。灰堆在左手边，沙棘长在水旁。",2.358],
	"field_furrow":[P+Hill.ROW+Vector3.UP*.192,"从秧子底下往外刨","",2.479],
	"field_coals":[P+Hill.ASH+Vector3.UP*.286,"蹲到火堆边","",2.588],
	"field_berry":[P+Hill.BERRY+Vector3.UP*.914,"尝一颗醋溜溜","",2.112],
	"field_shoe":[P+Vector3(8.715,.143,2.482),"找回那只凉鞋","",2.356],
	"field_corn":[P+Vector3(4.765,1.097,4.675),"钻到玉米秆旁边","",2.528],
	"field_bag":[P+Vector3(-7.177,.689,.734),"看麻袋背面的字","",2.465],
	"field_cycle":[P+Vector3(-1.861,.843,-8.746),"够一下车座","",2.281],
	"field_dad":[P+Hill.DAD+Vector3.UP*1.219,"挨着爸爸坐","",2.811],
	"field_paper":[P+Vector3(-8.695,.424,-4.642),"打开那个纸包","",2.101],
	"field_cup":[P+Vector3(-6.712,.814,-6.553),"拿壶盖盛一口水","",2.183],
	"field_hamlet":[P+Vector3(6.973,1.437,-9.791),"隔着石头墙指一指","",2.859]}
const LINES={
	"field_jump":["远然|前轱辘过去了。","陈小满|你往上抬一下脚。","远然|后轱辘还没过去。","!field_day",
		"父亲|把脚抬一下。","远然|他一抖衣裳，撒了一地土。把我从车上抱下来。","父亲|然然，去捡点儿小的。咱俩先烤着吃。","远然|我站好，扶了一把车。手刚够着车沿。","!field_start"],
	"field_furrow":["远然|一锄头下去。半个土豆跟着飞出去，剩下半个，切口平平的，往外冒水。","父亲|锄头给我。你顺着蔓儿摸一摸，挨根那儿还有。","!field_dig"],
	"field_bag":["远然|袋口缝着一截白布条。我的名字。","父亲|点点，一共几袋？","远然|四袋都是我的？","父亲|嗯，两袋交书钱，一袋订奶，一袋归我。",
		"远然|那你干吗写我的名？","父亲|我媳妇查账。","远然|他把袋子翻过来。那面印着，县里第一届职工篮球赛，第三名。"],
	"field_cycle":["远然|跳了两下，屁股还是碰不着。我爸托了我一把。","父亲|等你自己骑得了，就让你去镇上给我买东西。","远然|买什么？","父亲|你妈让我想想有什么想买的。","远然|他想了半天，要了一条新车链。","父亲|你先去。等我想到别的，给你打个电话。","远然|你往哪儿打？","父亲|也是。"],
	"field_berry":["远然|最上头那颗透亮。摘下来，先给爸爸。","父亲|你吃。","远然|咬破皮，酸得脚趾头全蜷起来了。","父亲|好吃吧。","远然|他早就知道。大人管这东西叫沙棘，村里孩子管它叫醋溜溜。",
		"远然|我又挑了一颗透亮的，跑下山去找我妹。","!field_sour"],
	"field_shoe":["远然|它在石头缝里，带子断了一头。","父亲|还有一只呢？","远然|鹅叼走了。","父亲|它穿那么小的鞋？","远然|我低头看。一只脚上是泥，一只脚上是鞋。","!field_pair"],
	"field_corn":["远然|我把胳膊张开，叫风从袖筒里钻过去。","妹妹|你身后粘的什么？","远然|一个带小刺的草球。她摘下来，往我后背上又按了一个。",
		"妹妹|别动。","远然|第三个，第四个。","妹妹|好了。你是恐龙了。"],
	"field_paper":["远然|一张裁剩下的旧报纸，三角形。尖儿上湿了一块。","父亲|搁指头上蘸一点。","远然|黄的是咸的，黑的嚼两下能嚼响。","父亲|你妈炒的。她说她不来。","远然|可她连我俩会在哪块石头上吃都知道。"],
	"field_cup":["父亲|烫。先晾着。","远然|两只手捧着，盖子里有一片叶子。","父亲|捞出来。","远然|等它靠岸。","父亲|那得等到啥时候。","远然|他拿手在我背后一扇。小船靠岸了。"],
	"field_hamlet":["父亲|咱家哪一个？","远然|烟囱高的。","父亲|那个是澡堂。","远然|有烟的。","父亲|那是豆腐坊。","远然|我认了七八家。","父亲|算你说对了。","远然|可我指的地方明明是块空地。","父亲|你看见你妈了没，拎个饭盒，过了那块地就到家了。"],
	"field_dad":["父亲|挨我近点儿，给你腾开了。","远然|这片儿地以后也写我的名字吗？","父亲|放不下。你写个然字，底下四个点得占四垄。","远然|你给我起的。","父亲|你妈挑的。我就想了个平。","远然|你叫远万平。","父亲|哦，对。这个用过了。",
		"远然|我爸那年几岁呢。","远然|我记得他两只鞋的颜色不太一样。那个问了，他说是洗掉的。年纪倒没问。"],
	"field_coals":["父亲|带皮烤。外头那一层归我。","远然|你爱吃糊的？","父亲|我爱听你掰开那一下。","!field_bake"],
	"field_share":["远然|轻轻一挤，皮裂了。里面亮得像打了个小灯泡。",["把冒热气的那半递过去。","把大的那半包给妹妹。","field_hands","field_sister"]],
	"field_hands":["!field_first","远然|我爸腾不出手。我把那半个递到他嘴边。","父亲|你等一等。这儿，有个眼儿。","远然|他歪着脖子咬了一口。","父亲|看，你名字那个点儿。","远然|他把皮咬走了。手其实一直有空。"],
	"field_sister":["!field_last","远然|够她吃了。","父亲|搁这儿。","远然|他摘下帽子，倒过来，兜住我包的这半个。","远然|结果太阳落下去以前，我自己就给吃了。","父亲|我看见了。","远然|爸爸把帽子给我看。里头又放了半个。"],
	"backhill":["远然|袖口有两个扣眼。一边一个，偏偏只剩下一粒扣子。","!field_later","!after_field",
		"远然|汽车一直没颠。","陈小满|你快把脚放下来，悬半天了。","远然|我还以为后轱辘没过沟。","陈小满|过了。都到桥上了。","!field_letter","姑父|我去还车。你俩过了桥，才是回县的车。","陈小满|还有会儿。你家那几棵向日葵，我想再去看看。"]}
var upper=preload("res://scripts/chapters/upper_path.gd").new()
var land=Hill.new()
var game=preload("res://scripts/play/field_play.gd").new()
var zone=""
var ttl=0.

func enter(g):
	land.enter(g)
	upper.enter()
	zone=""
	ttl=4.8

func leave(g):land.leave(g)

func offer(g,ids):
	if not land.running or g.phase!="backhill":return
	for key in TARGETS:
		if key=="backhill":continue
		if key=="field_furrow" and g.read.get("field_loam",0)!=4095:ids.append(key)
		elif key=="field_coals" and not g.read.has("field_hot"):ids.append(key)
		elif not g.read.has(key):ids.append(key)
	upper.offer(g,ids)

func recall(g,id):
	upper.recall(g,id)
	var r=g.read
	match id:
		"field_furrow":
			if r.get("field_loam",0)!=0:g.timeline=["!field_dig"]
		"field_coals":
			if r.get("field_loam",0)&game.ROOTS:
				g.timeline.push_front("父亲|你刨出来那两个小的，一块儿搁进去了。")
		"field_shoe":
			if r.has("town_wait"):g.timeline.push_front("远然|记起来了，就是这双。脚后跟画了个小鸭子。")
		"field_cup":
			if r.has("field_sour"):g.timeline.insert(1,"远然|爸爸，你也吃一颗。吃完再喝，水都是甜的。")
		"theatre":
			if r.has("field_cup"):g.timeline+=["远然|我朝床单吹了一口气。","田昊|你干啥呢？","远然|让它靠岸。"]
		"lastglass":
			var i=g.timeline.find("!answer_group")
			if i<0:return
			if r.get("field_half")=="him":g.timeline.insert(i,"远然|来以前爸爸给我剥了个土豆。眼多的那一面，他还是自己咬走。")
			if r.get("field_half")=="her":g.timeline.insert(i,"远然|我妹问我记不记得，回回带土豆给她，回回都只有半个。")
			if r.has("field_dad"):g.timeline.insert(i,"远然|这一次我问了。爸，咱俩在山上烤山药蛋那年，你多大？他说，你现在多大？")
			if r.get("field_loam",0)&game.MARBLE:g.timeline.insert(i,"远然|窗台上，玻璃球从这头慢慢滚到那头。还是爷爷教我的法子，这窗台是斜的。")

func event(g,id):
	match id:
		"peel","soft","whole","told":return upper.event(g,id)
		"start":g.ui.tip("爸爸在火堆边。过了两棵杨树，还能往山上走。   N   看看附近",5.)
		"dig","bake":
			game.begin(g,id)
			return true
		"sour":g.read["field_sour"]=true
		"pair":g.snd.fx("paddle",-18.,1.382)
		"first":g.read["field_half"]="him"
		"last":g.read["field_half"]="her"
		"later":
			if g.read.get("field_loam",0)&game.MARBLE:
				g.timeline.push_front("远然|我拿那颗玻璃球往里一塞。口袋底下还有一个洞。")
			if g.read.has("field_corn"):g.timeline.push_front("妹妹|恐龙！你尾巴呢？")
		"letter":
			var answer=upper.after(g.read)
			if g.read.has("field_dad"):
				answer+=["远然|你晓不晓得你妈多大？","陈小满|十七。","远然|跟你一样大？","陈小满|她有张照片梳两根辫子，后头写着十七。我一想她，我就想到那张。"]
			if g.read.get("field_loam",0)&game.MARBLE:
				answer+=["陈小满|你兜漏了。","远然|小满递过来一颗蓝玻璃球。","陈小满|什么宝贝呀？滚到沟里我还下去给你找了一趟。"]
			if g.read.has("field_sour"):answer+=["远然|小满，你喝完沙棘汁，有没有喝口凉白开？","陈小满|嗯。甜的。"]
			if g.read.has("field_shoe") and g.read.has("town_wait"):answer+=["远然|我把那只鞋的事讲给她听。","陈小满|我就说吧。先记鹅。"]
			g.timeline=answer+g.timeline
	return false

func tick(g,dt):
	land.tick(g,dt)
	upper.tick(g)
	if g.focusing or g.ui.caption!="" or g.ui.game:return
	ttl=maxf(.0,ttl-dt)
	if ttl>.0:return
	var p=g.player.position-P
	var next=""
	if p.distance_to(Hill.ROW)<3.682 and not g.read.has("field_furrow"):next="父亲    见着那几片黄叶儿没？从底下往上翻。"
	elif p.distance_to(Hill.BERRY)<3.13 and not g.read.has("field_berry"):next="远然    奶奶不让我拿白毛巾。说一挤，洗不出来。"
	elif p.distance_to(Hill.ASH)<3.92 and not g.read.has("field_coals"):next="父亲    小的那几个，皮都鼓起来了。"
	if next!="" and next!=zone:
		zone=next
		ttl=7.4
		g.ui.tip(zone,4.)
