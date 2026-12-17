extends RefCounted
# Orders the household remembers: the evening return and the morning visit
# share one courtyard. The gate is always available from the inside.
const Site=preload("res://scripts/world/peach_yard.gd")
const Bowls=preload("res://scripts/play/peach_bowls.gd")
const P=Site.P
const TARGETS={
	"peachyard":[P+Vector3(-1.269,1.366,4.326),"跟小满道别，掩上院门","从里面掩门，左边门柱上还有一半春联。",1.829],
	"peach_notice":[P+Vector3(2.223,1.546,4.786),"念门牌","",1.937],
	"peach_curtain":[P+Site.FLY,"学一声收土豆的","门帘子后面有个人在笑。",2.029],
	"peach_wash":[P+Vector3(-4.162,1.319,.489),"从晾衣绳底下过去","",1.909],
	"peach_well":[P+Vector3(-3.754,1.132,-2.692),"拿脸盆接水","",1.743],
	"peach_mug":[P+Site.MUG+Vector3.UP*.051,"端走搪瓷缸子","水池旁边，朝院里开的那扇窗。",2.038],
	"peach_album":[P+Site.WINDOW,"翻开窗台上的小本儿","窗台上压着她妈那本相册。",1.7],
	"peach_bowls":[P+Site.TABLE+Vector3.UP*.089,"分黄桃","葡萄架底下有两碗黄桃。搪瓷缸子落在窗台上了。",2.187],
	"peach_jar":[P+Vector3(1.017,.879,-1.037),"拧上铁盖子","桌边有只罐头瓶子。",1.798],
	"peach_pole":[P+Vector3(1.507,2.197,2.091),"够一下葡萄","",1.912],
	"peach_seed":[P+Vector3(3.893,.684,2.911),"拨开西红柿秧子","",1.934],
	"peach_case":[P+Site.CASE,"翻翻车后座拆下来的箱子","",1.968],
	"peach_bike":[P+Site.BIKE,"蹭掉车座上的水","",1.839],
	"peach_rope":[P+Vector3(.844,1.464,-3.907),"拉一下灯绳","",1.932]}
const LINES={
	"peach_first":["陈小满|来，靠里头走。外边那块砖两头翘。","远然|你怎么知道我要踩它？","陈小满|我每回都踩。"],
	"peach_same":["陈小满|我妈刚下班。你敲，别叫阿姨。","远然|那叫啥？","陈小满|你喊，收土豆的。","远然|她先跑进去了。门帘儿打在门框上，还没落稳，院里就有两个人在笑。"],
	"peach_next":["!syrup_bike","远然|第二天一早，小满骑车追到我家门口，塞给我一个纸叠的小三角。打开来，是个白领子。","陈小满|我妈让给你捎的。叫你穿着这件儿来。","远然|我换了双鞋，回来她已经把车头调过去了。","!syrup_back","陈小满|上来呀。","远然|我坐后头？","陈小满|你在前头骑，我可不知道你往哪儿拐。","远然|到她家门口，我还攥着那个白领子。折角都湿了。"],
	"peach_empty":["陈小满|相机还了，袋子可没还。","远然|奶奶说要连袋子给你。","陈小满|我是叫你帮我提到院里。你把手松一下，绳子都勒进去了。"],
	"peach_notice":["远然|六号的六，底下一撇少了一半。","陈小满|有一回我给我妈寄了封信，故意照这个写。","远然|寄哪儿去了？","陈小满|搁门缝儿里了。邮递员拿铅笔给我补了一撇。"],
	"peach_curtain":["远然|收……","吴秋兰|价钱呢？","远然|门缝里伸出来一只沾着水的手，顺手把我衬衫后头的领子翻好。","吴秋兰|你爸像你这么大的时候，门都不敢敲。","陈小满|妈！","吴秋兰|我跟我闺女说话，你脸红啥？","陈小满|你都看见了？","吴秋兰|我耳朵又不背。","陈小满|我说相片。","吴秋兰|噢。这个啊。拿过来，夹在我那本儿里。","!syrup_home"],
	"peach_wash":["远然|短袖衫中间搭了条湿毛巾。一阵风，两个袖子抱了个空。","陈小满|往边儿上躲。","远然|晚了。","陈小满|我给你看。","远然|她往前走了一步，另一个袖子在她脸上贴出个一模一样的方块儿。"],
	"peach_well":["吴秋兰|先别放。你把那个把手拧回去一丁点儿。","远然|这么点儿能接满么？","吴秋兰|你们数学书上那题怎么说的？","陈小满|甲管一小时注满，乙管两小时放光。","吴秋兰|甲管别动。找块肥皂把乙管堵上。","远然|小满从窗台上摸了一小块儿，真给堵上了。"],
	"peach_mug":["!syrup_close","远然|杯把儿上磕了个口，缠着一圈白线。","陈小满|缠的那一头你别抠。小时候我拴了根绳儿，搁床头，怕她上班走了不知道。","远然|有用吗？","陈小满|早上一睁眼，我妈端着缸子坐我床边儿上，瞌睡得直点头。","!syrup_mug","陈小满|拿过去吧。她说不吃，水是要喝的。"],
	"peach_album":["!syrup_look","陈小满|从后头翻。前头有我没穿鞋的。","远然|第一页贴的是她妈妈的学员证。塑料皮底下，压着半张算术纸。","吴秋兰|我上课她也要上。上了半学期，问我为什么不给她发作业。","陈小满|我妈吃了饭，抄两遍题，一人一份。","远然|那张纸上的字还不如你现在写得齐。","陈小满|那是我妈的。","吴秋兰|你给这页写个名儿吧。我写了好几回，嫌丑，都擦了。",
		["写「秋兰同学」。","叫小满写「我妈」。","peach_school","peach_mum"]],
	"peach_school":["!syrup_school","远然|我刚写了个秋，她伸手按在我食指上。","吴秋兰|同学的学，最后那一横你少带出去点儿。","陈小满|不是嫌丑？","吴秋兰|他替我写呢。我得管管。","!syrup_back"],
	"peach_mum":["!syrup_mum","陈小满|那得留一块地方。","远然|她写了个「我」，把铅笔递给我。","远然|这字我写，合适吗？","吴秋兰|合适呀。我小时候替全村儿写过多少个爹。","!syrup_back"],
	"peach_bowls":["陈小满|蓝沿儿是我的。你那把勺子长，替我够一下。","!syrup_table"],
	"peach_apron":["远然|我捞起挨着核儿的那块，红心朝上，搁进缸子。","陈小满|你怎么知道她爱吃这块？","远然|你刚才自己说的。","陈小满|……我说我。","吴秋兰|给。","远然|她妈拿勺子压着那块儿，一直压到小满嘴边。"],
	"peach_cup":["吴秋兰|哎哟，我也有。","远然|小满替她拢着袖口，端着缸子看她喝了一口。","陈小满|行了。","吴秋兰|怎么就行了？","陈小满|白线那头松了。我再缠两圈。"],
	"peach_her":["陈小满|怎么我多一块？","远然|你碗底儿厚。","陈小满|是么。","远然|她把两个碗调了个个儿，就着我的勺子喝了一口。","陈小满|现在呢？"],
	"peach_me":["陈小满|你先吃。","远然|我低头挑了半天，把最小的一块放她碗里。","陈小满|你怎么知道我吃不了一大块儿？","远然|上回你把个小西红柿咬了三口。","陈小满|……你上回都在干吗呀？"],
	"peach_jar":["远然|我把铁盖子拧紧。小满试了两下，给拧松了半圈。","陈小满|你回去跟王杰说，熄了灯往里灌半瓶水，拿个手电从底下照。","远然|会怎么样？","陈小满|你先试。别说是我教的。","!syrup_jar"],
	"peach_pole":["陈小满|够着了？","远然|嗯。","陈小满|上头有没有一串拿红线绑了？","远然|……","陈小满|舌头伸出来我看看。","远然|她自己也伸出半截儿，两个人的舌头尖，都涩得发白。"],
	"peach_seed":["远然|泡沫箱子上还印着大虾。","陈小满|我妈每天回来点一遍。昨儿是十一个。","远然|十个。","陈小满|瞎说。","远然|她把我右手掰开。","陈小满|我就知道。你拿袖子擦擦再吃。"],
	"peach_case":["远然|修理摊敲下来的旧车铃、红头绳，还有一截油笔管。","陈小满|你听。","远然|她把笔管搁嘴里一吹，车铃响了。","陈小满|再听。","远然|巷口有人跟着摁了一下。","吴秋兰|闺女，收摊了。你俩把东西归回去。"],
	"peach_bike":["陈小满|别拿手抹。","远然|那你给我找块布？","陈小满|你坐上去，蹭两下。","远然|……","陈小满|咱俩刚来那会儿，是我坐的。"],
	"peach_rope":["!syrup_lamp","远然|灯一开，玻璃上站着两个人。","陈小满|我给你让个地方。","远然|我都没动。玻璃上她的肩膀，倒是往我这边挪了半寸。"],
	"peachyard":["陈小满|门不用锁。","远然|我扳过来一扇。","陈小满|再扳开一点儿。我妈得从里头看见你拐弯。","!syrup_out"]}

var land=Site.new()
var dishes=Bowls.new()
var pose=[]

static func valid(r):
	if not Bowls.valid(r):return false
	if not r.get("peach_at",0) is int or r.get("peach_at",0) not in [0,1,2,3]:return false
	if r.has("peach_name") and r.peach_name not in ["school","mum"]:return false
	for k in ["peach_dark","peach_jar","peach_out","peach_photo","peach_from","peach_bowls"]:
		if r.has(k) and not r[k] is bool:return false
	if r.has("peach_photo") and not r.has("photo_given"):return false
	return true

func offer(g,ids):
	if g.phase!="peachyard" or not land.running:return
	for k in TARGETS:
		if k=="peachyard":continue
		if not g.read.has(k) or k in ["peach_rope","peach_album","peach_bowls"]:ids.append(k)

func next_spot(g):
	for id in ["peach_curtain","peach_album","peach_bowls","peach_jar"]:
		if id=="peach_bowls":
			if not g.read.has("peach_served"):return id
		elif not g.read.has(id):return id
	return "peachyard"

func hint(g):
	var id=next_spot(g)
	if id=="peach_bowls" and g.read.has("peach_mug"):return "缸子也拿到了，去葡萄架底下分吧。"
	return TARGETS[id][2]

func peek(g,from,at,fov):
	if pose.is_empty():pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	land.alone=true
	g.girl.hide()
	g.ui.dot=false
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.hold_view(P+from-Vector3.UP*1.58,P+at,fov)

func back(g):
	land.alone=false
	if not pose.is_empty():Bowls.Pose.pose_back(g,pose)

func recall(g,id):
	var r=g.read
	match id:
		"peach_first":
			if r.has("peach_out"):g.timeline=["陈小满|还是那块砖。下回你记着点儿。"]
			elif r.get("photo_for")=="door":g.timeline+=LINES.peach_same
			elif r.get("photo_for")=="glass":g.timeline=LINES.peach_next.duplicate()
			elif r.has("peach_from"):g.timeline+=LINES.peach_empty
			else:g.timeline.append("陈小满|西红柿是我妈种的。走，领你看看去。")
		"peach_curtain":
			if r.get("photo_for")=="glass":
				g.timeline=["吴秋兰|昨天那位王师傅的凳子扶完了？","远然|那是我同学。","吴秋兰|我知道。门口站了两分钟，不敢敲门的这位也是。","陈小满|妈，给人家看看你的相册。","吴秋兰|窗台上呢。你把耳朵上那支铅笔给他。","!syrup_home"]
			elif not r.has("photo_given"):
				g.timeline=g.timeline.slice(0,5)+["陈小满|你让开点儿，绳儿缠我身上了。","吴秋兰|你俩一人端一碗。别给我把罐头水洒了。","!syrup_home"]
			elif r.has("peach_name"):g.timeline=g.timeline.slice(0,5)+["吴秋兰|本儿你俩收好了？","!syrup_home"]
		"peach_album":
			if r.has("peach_name"):
				g.timeline=["!syrup_look","陈小满|还看？","远然|我看这两个字儿。","陈小满|越看越像我写的了。","!syrup_back"]
			if r.has("photo_given") and not r.has("peach_photo"):
				var item=r.photo_roll[r.photo_given]
				g.timeline.insert(1,"远然|今年那一格，俩山药蛋挤在里头。" if item.pose[0] else "远然|我把一张黑白寸照塞进了今年那一格。")
				g.timeline.insert(2,"吴秋兰|十七岁。边上这个我刚见过。" if item.pose[0] else "吴秋兰|十七岁。怎么不叫边上那位也往里挤挤？")
				g.timeline.insert(3,"吴秋兰|多洗一张，给你姥姥捎去。")
				r["peach_photo"]=true
			elif not r.has("photo_given"):
				g.timeline.insert(1,"远然|今年空着一格。小满把我衬衫上掉下来的扣子塞了进去。")
				g.timeline.insert(2,"陈小满|给你占着。")
			if r.has("bean_call") and not r.has("peach_name"):
				g.timeline.insert(g.timeline.size()-1,"陈小满|你也觉着她像我同学吧？" if r.bean_call=="name" else "陈小满|上回一声妈，三个人答应。你可别写错。")
		"peach_bowls":
			if r.has("peach_portions"):g.timeline=["!syrup_table"]
		"peach_jar":
			if r.has("peach_served") and 2 in r.peach_portions:g.timeline.push_front("吴秋兰|剩下的水，给我也倒点儿。")
		"peach_rope":
			if not r.get("peach_dark",false):g.timeline=["!syrup_lamp","远然|啪。","陈小满|你又拉灭啦。","吴秋兰|绳儿刚接上的，可别再扽折了。"]
		"peachyard":
			if r.get("peach_name")=="school":g.timeline.insert(2,"远然|秋兰同学在门帘儿后头咳了一声。")
			if r.has("peach_jar"):g.timeline.insert(2,"陈小满|铁盖儿拿手绢包一下。走一路，响一路。")
			if r.has("peach_pole"):g.timeline.insert(2,"远然|我回头看她。她又冲我吐了一下舌头。")
			if not r.has("peach_out") and not r.has("peach_bowls"):g.timeline.push_front("陈小满|先走也行。黄桃我给你搁冰箱底下，别忘了来吃。")
		"batch_phone":
			if r.get("peach_name")=="school":g.timeline+=["远然|底下怎么多两道算术题？","陈小满|秋兰同学给我留的。她做一份，我做一份。"]
			elif r.get("peach_name")=="mum":g.timeline+=["远然|那两个字儿还搁你家相册里？","陈小满|我妈拿圆珠笔给过了一遍。你收笔那儿有个拐弯，她也拐了。"]
		"loft_bed":
			if r.has("peach_mug"):g.timeline.append("远然|有张假条卷成个筒，套在半截白棉线上。")
		"goodbye":
			if r.has("peach_album") and not r.has("peach_photo"):
				g.timeline.push_front("陈小满|相册里那颗扣子，换回去吧。你那件衬衫我给你补上。")

func event(g,id):
	var r=g.read
	match id:
		"arrive":
			g.studio.back(g)
			g.studio.land.leave(g)
			if not r.has("peach_out"):r["peach_from"]=true
			land.enter(g)
			g.pending="peachyard"
			g.timeline=LINES.peach_first.duplicate()
			recall(g,"peach_first")
		"bike":peek(g,Vector3(-1.387,1.568,1.58),Site.BIKE,51.)
		"home":
			r["peach_at"]=1
			g.snd.fx("knock",-19.,.832)
		"close":peek(g,Vector3(-3.163,1.213,-3.371),Site.MUG+Vector3.UP*.067,29.)
		"mug":
			back(g)
			land.display(g)
			g.snd.fx("tin",-15.,1.364)
		"look":
			r["peach_at"]=2
			peek(g,Site.WINDOW+Vector3(.0,.546,.261),Site.WINDOW+Vector3(.0,.0,.031),53.)
			g.snd.fx("paper",-21.,.917)
		"school","mum":
			r["peach_name"]=id
			land.display(g)
			g.snd.fx("pencil",-18.,.795)
		"table":
			dishes.begin(g)
			return true
		"jar":
			g.snd.fx("tin",-17.,1.078)
			land.display(g)
		"lamp":
			r["peach_dark"]=not r.get("peach_dark",false)
			g.snd.fx("tick",-12.,1.58)
			land.lights(g)
		"back":back(g)
		"out":
			back(g)
			r["peach_out"]=true
			if g.ui.home.active:
				g.pending="peachyard"
				g.saves.save(g)
				g.ui.home.open(g,true)
				return true
			land.leave(g)
			g.timeline=["!north_september"]
	return false
