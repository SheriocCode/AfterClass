extends RefCounted
# Walk in from both sides of the road, through the flour shop or by the
# narrow gate. Nothing here advances the clock or books a seat on the cart.
const Yard=preload("res://scripts/world/flour_yard.gd")
const Chalk=preload("res://scripts/play/chalk_houses.gd")
const Lift=preload("res://scripts/play/rope_basket.gd")
const LINE_VARIANTS={
	"again":["远然|这回捎给%s。",["三楼","二楼"]],
	"seat":["陈小满|%s号的，回去坐我旁边。你还欠我半间屋。",Chalk.LABELS],
	"hop":["远然|我拿%s脚在门槛上跳了一下。小满也跟着跳。",["左","右"]]}
const P=Yard.P
const TARGETS={
	"south_shutter":[P+Vector3(-4.902,1.686,9.82),"听卷帘门里头的动静","",2.419],
	"south_times":[P+Vector3(2.397,1.371,9.889),"看一眼几点出锅","",2.14],
	"south_wall":[P+Vector3(-1.276,1.465,12.713),"拼门洞里剩下的半张纸","",1.932],
	"south_stamp":[P+Vector3(7.629,1.152,9.961),"翻过来看看，盖的什么章","",2.233],
	"south_buns":[P+Vector3(5.876,1.294,12.887),"等雾散开数一屉馍","",2.197],
	"south_rabbit":[P+Vector3(8.117,1.026,12.91),"替那只兔子找找眼睛","",2.176],
	"south_flour":[P+Vector3(2.313,.658,13.377),"捏一把袋子上的白面","",2.112],
	"south_bench":[P+Vector3(6.687,.498,14.824),"坐在后门等一等","",1.992],
	"south_chalk":[P+Yard.STONE,"扔瓦片，跟小满跳房子","",2.816],
	"south_basin":[P+Vector3(-7.184,.907,16.872),"从水泥池沿底下往上看","",2.31],
	"south_bike":[P+Vector3(-3.541,.936,20.349),"认一认后架上那条带子","",1.986],
	"south_pocket":[P+Vector3(-3.394,.48,16.334),"捡起半截粉笔","",1.994],
	"south_basket":[P+Vector3(5.376,.875,20.036),"把馍篮子送上楼","",2.326],
	"south_tree":[P+Vector3(8.17,1.265,18.211),"掸掉她肩上的小虫","",2.152]}
const SHOP=["south_buns","south_flour","south_rabbit","south_bench"]
const OUT=["south_shutter","south_times","south_stamp"]
const LINES={
	"south_shutter":["!south_clang","远然|谁家孩子拿石头子儿顺着铁皮一道一道地往下划。","陈小满|是我。","远然|你还人家。不然他又该急了。","陈小满|你听。","!south_clang","陈小满|这声儿我就学不来。我在语文课上比画了一节课。","远然|多咱？","陈小满|你转过来问我是不是手疼那次。"],
	"south_times":["远然|早上六点一锅。下午三点一锅。","陈小满|怪不得过道里头这么多人。","远然|哪儿有人？","陈小满|把脚抬起来。","远然|地上几双小孩的鞋印，白的，一直跑到后面去了。"],
	"south_wall":["远然|印着姓名和住址那半截，被人抠去了。","陈小满|还剩什么？","远然|能住校。能上夜班。能吃苦。","陈小满|……我妈也写过这个。","远然|你见过？","陈小满|她在吃苦前头写了个特别。我写的。我说多俩字儿能多给点钱。","远然|后来呢？","陈小满|我妈把我送到我姥姥家，走了俩月。"],
	"south_stamp":["馍房大爷|拿几斤面？","远然|我看看票。这张背面还印着个圆章。","馍房大爷|拿过来我瞧瞧。","馍房大爷|……这张可老啦。好几年没见着这个姓了。","远然|他把那张展平了，拿茶缸压住，换了几张新的出来。","馍房大爷|你俩拿这几个叠着玩儿。"],
	"south_buns":["!south_fog","陈小满|你快数。","远然|边上一圈九个，中间三个。","陈小满|我一回能吃两。你呢？","远然|一个半。","陈小满|那你得往里头搁点儿东西。","远然|你搁啥？","陈小满|刚才路上起那阵风，灌了一口土。","!south_unfold"],
	"south_rabbit":["!south_eyes","陈小满|红豆摁进去了，等蒸熟了就出来了。","远然|这一个，左边儿没摁。","陈小满|你蹲到它那头。","!south_other","远然|……还真有一颗。","陈小满|我小时候净咬耳朵。剩下的冻一冬天，谁都不肯给它热。","!south_unfold"],
	"south_flour":["远然|一捏，手指头上头全是白的。","陈小满|给我一点儿。","远然|你拿它做什么？","陈小满|等会儿你就知道了。"],
	"south_bench":["!south_wait","陈小满|远然，门洞那头有个小孩儿在喊我。","远然|喊的什么？","陈小满|不走了。今儿说好了不走了。","远然|也许是喊他妈呢。","陈小满|嗯。我也在过道里这么喊过。","陈小满|喊到后来，二楼冲下来个阿姨。","远然|去追你妈了？","陈小满|说他们家孩子刚睡着。能不能上她家哭去，关上门哭。","!south_unfold","陈小满|她家可好玩了，有个篮子，拴着根绳，买馍都不用下楼。"],
	"south_pocket":["远然|我兜里这半截你扔的？","陈小满|你老拿粉笔头在我桌上画窗户，我给你攒着。","远然|那块地方是我的。","陈小满|那你下次画个大点儿的，过了线我也能用。"],
	"south_basin":["陈小满|快来看！","远然|这上头种了一圈儿葱。盆底下……","陈小满|金鱼尾巴。","远然|少了一半。","陈小满|旧缸打碎了，爷爷砌水池的时候给砌在底下了。","远然|你咋知道？","陈小满|你家旧碗不是也拿来砌院墙吗？好看的那面都朝里。"],
	"south_bike":["远然|这条老松紧带，我爸车后头也有一条。","陈小满|停电了，你蹬后轮，让那个灯亮。我给你扶着车。","远然|得多快啊？","陈小满|你还真没蹬过？咱学校打气筒旁边就有这么一辆。","远然|你带我去。","陈小满|开学以后你来早一点儿。"],
	"south_tree":["陈小满|掉了吗？","远然|你往左，我的左。","陈小满|你都站我旁边了，还有几个左？","远然|她往左迈了一小步。","陈小满|好了没？","远然|嗯。","陈小满|那你还揪着我这块布干啥。"],
	"south_chalk":["陈小满|有个屋顶的。你们小时候也画这个吗？","远然|还缺块瓦。","陈小满|给你。","远然|你从哪儿掏出来的？","陈小满|刚从门洞捡的，底下还有俩蓝花。","陈小满|瓦片扔进哪家，就别踩人家的地。回来才准捡。","!south_game"],
	"south_ink":["陈小满|你家分给我半间，行不行？","远然|拿什么换？","陈小满|炕头给你，炕梢归我。","远然|连炕都是我的，哪头儿不都得归我？","陈小满|……我还有一朵蓝花。","远然|她把瓦片翻过来。底下剩的那朵缺一瓣。"],
	"south_basket":["楼上|门口跳房子那俩，帮忙拉一下！","远然|一篮子，盖块红布。","陈小满|二楼和三楼都要。窗户边上停一下，有人拿。","远然|两家怎么分？","陈小满|反正有一只兔子，咱给它挑个人家。","!south_hoist"],
	"south_floor2":["陈小满|红糖包了两层报纸。","远然|三楼还没捎呢。","陈小满|记着。下回拉高点儿。"],
	"south_floor3":["远然|她还送了根顶针……","陈小满|那是个布做的针插。你别扎着。","远然|二楼呢？","陈小满|再帮一趟呗。"],
	"south_both":["远然|针插压着那包红糖。一只布做的石榴。","陈小满|我也让姥姥在窗台上装过一个。","远然|装篮子？","陈小满|嗯。绳子往下放，刚好到楼底下那扇卷帘门。","陈小满|我记得下面有人喊，熟了啊。再往上拉，里面就有六个热的。","远然|……卖馍的是推着车来的吧。","陈小满|兴许。也兴许我姥姥在楼梯上搁进去的。",
		["我下去买。你坐窗台上等着。","我陪你等。咱俩看着底下。","south_ahead","south_together"]],
	"south_ahead":["!south_run","陈小满|那你得多跑几趟。","远然|六个不够？","陈小满|我姥姥放下来的篮子就这么大。","远然|小满两只手圈了个圆，我把拳头搁进去，还余两指宽。","陈小满|晚上回去我问问她去。"],
	"south_together":["!south_stay","陈小满|那他要是一直不过来呢？","远然|你看那张记账单背面。","陈小满|……你拿我铅笔干啥？","远然|我把门画下来，给她留了块地方。","陈小满|小车我来。","远然|她画了四个轱辘，怕万一从这条街开走，还能从那头推回来。"]}
var land=Yard.new()
var hop=Chalk.new()
var lift=Lift.new()
var focus=[]
var last=.0
var shown={}

static func valid(r):
	return Lift.valid(r) and Chalk.valid(r)

func offer(g,ids):
	if g.phase!="longstreet":return
	for k in TARGETS:
		if k=="south_basket" and g.read.get("town_baskets",[]).size()==2:continue
		if k=="south_chalk" and g.read.has("town_hop"):continue
		if not g.read.has(k):ids.append(k)

func visible_from(g,key):
	var p=g.player.position-P
	if key not in TARGETS:return true
	if key in OUT:return p.z<10.013
	if key in SHOP:return p.x>1.887 and p.z>10.218 and p.z<15.68
	if key=="south_wall":return p.z>9.89 and p.z<15.811 and p.x> -1.401 and p.x<1.566
	return p.z>15.913

func recall(g,id):
	var r=g.read
	match id:
		"south_chalk":
			if r.has("town_stone"):g.timeline=["陈小满|鞋印还在，接着上回那一脚啊。","!south_game"]
		"south_basket":
			if r.has("town_baskets"):g.timeline=[LINE_VARIANTS.again[0]%("三楼" if 2 in r.town_baskets else "二楼"),"!south_hoist"]
			elif not r.has("town_hop"):g.timeline[0]="楼上|底下穿校服那俩！搭把手，拉一下！"
			if r.has("south_bench"):g.timeline.push_front("陈小满|你看，我说的篮子。")
		"south_tree":
			if r.has("south_flour"):g.timeline+=["远然|我把手松开。她手指头在我肩膀上挨了一下。","陈小满|这下好了，咱俩一人一个白手印。"]
		"south_wall":
			if r.has("town_steps"):g.timeline+=["远然|她把掌心在裤缝上蹭了蹭。","陈小满|这么大的墙，我也就记得我妈那双鞋。"]
		"south_ink":
			if r.has("south_pocket"):g.timeline+=["远然|好。我拿那半截粉笔，把她那半间也画上了。"]
		"south_both":
			if r.has("north_shift"):g.timeline.insert(3,"远然|礼拜四你给我看的那扇？")
		"town_leave":
			var k=g.timeline.find("!town_cart")
			if k<0:return
			if r.has("town_hop"):
				var n=Chalk.LABELS[r.town_hop]
				g.timeline.insert(k,LINE_VARIANTS.seat[0]%n)
			if r.get("town_delivery")=="wait":g.timeline.insert(k,"远然|画了车的那张纸，她叠了四折，藏在手心。")
			if r.get("town_delivery")=="ahead":g.timeline.insert(k,"陈小满|等会儿我翻窗户，先把篮子吊下去，你就跑。")
		"husk_step":
			if r.has("town_hop"):g.timeline.insert(0,LINE_VARIANTS.hop[0]%("左" if r.town_lead=="left" else "右"))
		"shade_bean":
			if r.has("south_rabbit"):g.timeline.insert(2,"远然|给兔子当眼睛？")
		"shade_keep":
			if r.has("town_delivery"):g.timeline.insert(g.timeline.size()-1,"陈小满|那扇窗我也想拍一小段。")
		"sendoff":
			if r.get("town_delivery")=="ahead":g.timeline.push_front("远然|我把刚买的馒头塞给她。一个。她两只手圈了个圆，一回只能搁下一个。")
			elif r.get("town_delivery")=="wait":g.timeline.push_front("远然|四个轱辘的馒头车，我们一笔一笔画到这一站。")
		"mailbox":
			if r.has("town_hop"):g.timeline.push_front("远然|信末又加了一行。放假了回来跳一回，我家还给你空着半间。")
		"lastglass":
			if r.has("town_delivery"):
				var cut=g.timeline.find("!answer_group")
				if cut>=0:g.timeline.insert(cut,"远然|从门口跑到二楼，我手还圈着一个馒头那么大。" if r.town_delivery=="ahead" else "远然|车库前头有人吆喝。我在二楼看了好一会儿。是个卖凉粉的。")

func event(g,id):
	match id:
		"game":
			hop.begin(g)
			return true
		"hoist":
			lift.begin(g)
			return true
		"run":g.read["town_delivery"]="ahead"
		"stay":g.read["town_delivery"]="wait"
		"clang":g.snd.fx("slide",-17.,.717)
		"fog","eyes","wait":
			focus=[g.player.transform,g.eye.transform,g.eye.fov]
			g.girl.hide()
			if id=="fog":
				land.heat=1.764
				g.snd.fx("steam_lid",-13.,.875)
				g.hold_view(P+Vector3(5.426,.447,11.971),P+Vector3(5.886,1.21,12.918),44.)
			elif id=="eyes":g.hold_view(P+Vector3(7.523,-.115,12.326),P+Vector3(8.076,1.034,12.917),36.)
			else:g.hold_view(P+Vector3(6.519,-.436,14.836),P+Vector3(3.753,1.282,16.744),58.)
		"other":
			g.snd.fx("paper",-21.,.88)
			g.hold_view(P+Vector3(8.184,-.416,13.726),P+Vector3(7.984,.963,12.935),35.)
		"unfold":
			g.player.transform=focus[0]
			g.eye.transform=focus[1]
			g.eye.fov=focus[2]
			g.focusing=false
			g.girl.show()
			focus.clear()
	return false

func tick(g,dt):
	land.tick(g,dt)
	if g.focusing or g.ui.game or g.ui.caption!="":return
	last=move_toward(last,.0,dt)
	if last>.0:return
	var p=g.player.position-P
	var hint=""
	if p.z>15.913:
		if p.x>3.88:hint="楼上    同学！把篮子往上拉一下！" if g.read.get("town_baskets",[]).size()<2 else ""
		elif not g.read.has("town_hop"):hint="陈小满    当心脚底下。他们刚画的房子。"
	elif p.z>10.11 and p.x<1.6:hint="陈小满    ……有点像。那边也有这么个过道。"
	elif p.z>10.11:hint="陈小满    借我条手绢。闻见味儿了。"
	elif p.z>5.973 and p.x<6.:hint="陈小满    这头卖馍。你瞅，卷帘门都一样。"
	if hint=="" or shown.has(hint):return
	shown[hint]=true
	last=5.637
	g.ui.tip(hint,4.37)

func waypoint(g,dest):
	var p=g.player.position-P
	if p.z>15.94:
		if p.x>2.08:return P+Vector3(4.015,1.436,15.861)
		return P+Vector3(.148,1.621,15.57)
	if p.z>9.698:
		if p.x>5.29:return P+Vector3(4.184,1.312,p.z)
		return P+Vector3(4.035 if p.x>1.738 else .137,1.477,9.421)
	return dest
