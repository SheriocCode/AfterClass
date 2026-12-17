extends RefCounted
# There is no compulsory round of chores. Look up from the table and
# the snowman, the gate and the coal stack are right where you left them.
const Court=preload("res://scripts/world/snow_court.gd")
const P=Court.P
const TARGETS={
	"northyard":[P+Vector3(2.17,1.286,-2.647),"进堂屋，去奶奶那儿","院里还能玩。想进去就推挂福字的木门，剪纸前还能出来。",1.921],
	"yardmeal":[P+Vector3(2.22,1.322,-2.614),"抖干净鞋底的雪，回屋过年","大烩菜在西窗下。吃饱了就从福字门回屋守岁。",1.919],
	"yard_again":[P+Vector3(2.349,1.259,-2.278),"先去院里透口气","",1.823],
	"yard_gate":[P+Court.GATE,"贴门上的对联","",2.452],
	"yard_pot":[P+Court.BRUSH,"把锅刷子立起来","",1.898],
	"yard_mittens":[P+Vector3(-7.189,1.812,-7.059),"捏一下手套","",1.919],
	"yard_man":[P+Court.MAN+Vector3.UP*.63,"在石板头儿滚雪人","",2.119],
	"yard_play":[P+Vector3(6.012,.686,-7.366),"喊妹妹出来打雪仗","",3.582],
	"yard_coal":[P+Court.OVEN+Vector3.UP*.458,"跟父亲搭旺火","",2.039],
	"yard_shovel":[P+Vector3(4.435,1.091,-9.145),"挪挪铁锹","",1.989],
	"yard_roof":[P+Vector3(3.92,2.719,-3.392),"够屋檐上的冰溜子","",2.26],
	"yard_tree":[P+Vector3(-2.177,1.162,-4.483),"低头穿过杏树","",1.722],
	"yard_grandpa":[P+Vector3(-5.11,1.09,-6.163),"跟爷爷比比个头","",1.948],
	"yard_cob":[P+Vector3(-6.844,2.331,-2.969),"掰个玉米粒","",2.118],
	"yard_spark":[P+Court.CUP,"雪垛上那两根电光棒","",2.283],
	"yard_stew":[P+Court.PAN,"给家里盛三碗菜","",1.884],
	"yard_juice":[P+Vector3(-4.27,1.167,-3.402),"拧开沙棘汁","",1.731],
	"yard_bright":[P+Court.OVEN+Vector3.UP*1.074,"烘手","",2.227],
	"yard_shadow":[P+Vector3(-2.749,2.059,-8.86),"去爷爷背上看灯","",2.191],
	"yard_number":[P+Vector3(-2.609,1.446,-9.212),"念门牌号","",1.609],
	"yard_supper":[P+Vector3(-1.805,1.525,-3.031),"隔窗听几句","",1.975]}
const BOTH=["yard_man","yard_gate","yard_pot","yard_mittens","yard_cob","yard_juice","yard_tree","yard_grandpa","yard_roof","yard_shovel","yard_number"]
const DAY=["yard_play","yard_coal"]
const NIGHT=["yard_spark","yard_stew","yard_bright","yard_shadow","yard_supper"]
const LINES={
	"northyard":["!yard_enter","!eve_day","奶奶|又不动了。拿剪子来。","远然|我妈说的啊，谁问名次她跟谁急。","奶奶|谁问你啦。那纸拿过来，好好一张红纸快让你抠烂了。"],
	"yard_again":["奶奶|把门带上。把你妹妹帽子给她找着啊。","!yard_back"],
	"yard_gate":["爷爷|你认得上联么？","远然|您攥得太紧，那头让我看一眼。","爷爷|我也认不得。人家写的时候，给我卷着记号了。","!yard_paste"],
	"yard_pot":["远然|我把锅刷子插在锅正中，慢慢松开手。","奶奶|倒了没？","远然|没倒。","奶奶|那就是熬稠了。水舀上来点儿。","远然|她往锅里加了半瓢水。我再插，怎么也立不住了。"],
	"yard_mittens":["远然|我在绳上找到两只冻硬的手套。","妹妹|你摸，指头一根比一根短。","远然|这俩都是左手的啊。","妹妹|对呀。你洗的时候说，右手的还要写作业呢。"],
	"yard_play":["妹妹|哥！你站屋檐下去。","远然|你倒挑了个有墙的地方。","妹妹|就打帽子啊。","!yard_toss"],
	"yard_man":["妹妹|这儿，刚才扫院子我专门叫爷爷给绕开了。","!yard_man"],
	"yard_coal":["远然|妈把大块的都留住了，搁煤篓底下。","父亲|你给挑两块一样高的。中间空上。","!yard_build"],
	"yard_shovel":["爷爷|别往外扫。咱门外刚扫完。","远然|那往哪儿扫？","爷爷|扫到杏树根儿底下去，咱家这场雪得自己留下。"],
	"yard_roof":["远然|我一掰，哗啦啦，整根落在袖筒里。","妹妹|哎！你别往人家灶前站！","远然|屋檐上短了一块。我在那儿站着等了十来分钟，真又长出一点。"],
	"yard_tree":["远然|小时候从这儿跑过去，两手伸老高，才刚能够着。","远然|今年一转身，额头上就挨了一下。","爷爷|我锯了它？","远然|我比划了半天。","远然|算了。下回回来，我就知道在哪儿低头了。"],
	"yard_grandpa":["爷爷|脚后跟别往起提。","远然|十厘米。","爷爷|怎么比去年还矮了一截。","远然|去年正月，也有这么厚的雪？","爷爷|去年我给你记的鞋底。","远然|电杆上有两道浅白印。我爷爷那道，确实低了。"],
	"yard_cob":["奶奶|你掰它干什么？","远然|我妹下跳棋少个黄的。","奶奶|从底下拧，拿尖的，能站得住。","妹妹|哥，红的也少一个。","远然|那边那串辣椒你想都别想。"],
	"yard_spark":["远然|谁把电光棒插我漱口缸里了？","妹妹|你慢点，碰掉一根算你的。","远然|画个啥？","妹妹|一人一笔。你画错了我再想。","!yard_write"],
	"yard_stew":["奶奶|别光看上头那几片儿。勺子伸到底，底下有土豆，还有冻豆腐。","远然|奶奶，你用哪个碗？","奶奶|都行。绿边儿的。","!yard_serve"],
	"yard_juice":["妹妹|让你拧盖，谁让你先喝了。","远然|你看桶上这道印儿，到印儿就停。","妹妹|那是你去年画的。今年姑不回来。","远然|妹妹把印儿往下划了一点。给门口卖瓜子的也倒了一杯。"],
	"yard_bright":["远然|我的棉裤烤得发烫。手背还凉。","父亲|搓一下。","远然|他把我的手合在他两只手中间，上下错了两下。","父亲|这样搓。","远然|爸，你手也凉啊。"],
	"yard_shadow":["爷爷|你往上攀点儿。别拽着我耳朵。","!yard_small","远然|我怎么又趴在爷爷背上。","远然|我都比他高出去半个头了。","爷爷|灯亮了没？","!yard_rise","远然|半个。","爷爷|怎么还半个。","远然|你脑袋挡着半个。","!yard_bend","远然|他把脑袋往旁边偏了偏。我没动。","!yard_stand","远然|我睡着以前看见的东西，一直都是半个。"],
	"yard_number":["远然|十二。再往过是十四。","爷爷|嗯。","远然|那十三呢？","爷爷|就咱家对面呀。","远然|我愣了一下。对面那家门锁了好些年了。我都快把它当成一截墙了。"],
	"yard_supper":["姑姑|妈，能看见我了吗？","奶奶|看见了。穿红的。","远然|我顺着手指头看过去。","奶奶|你姑说她厂里排了个舞，县台放的。","姑姑|妈，那是上一个节目。我们是给后头搬台阶的。","奶奶|那我再往后看。"],
	"yardmeal":["妹妹|哎，在门槛上蹭两下，里边儿刚擦的。","!yard_clock","!feast_reenter","!feast_day","远然|桌子换了块圆面。坐不下的人，把碗搁在掌心里。","奶奶|都困成啥样了。再夹一只就去睡吧。"]}
var land=Court.new()
var light=preload("res://scripts/play/light_writing.gd").new()
var game=preload("res://scripts/play/winter_hands.gd").new()
var pose=[]
var heard={}
var hint=.0

func offer(g,ids):
	var r=g.read
	if not land.outdoors:
		if g.phase=="snowcut":ids.append("yard_again")
		return
	for id in BOTH+(NIGHT if land.meal else DAY):
		if id=="yard_gate" and not r.has("yard_word"):ids.append(id)
		elif id=="yard_man" and not r.has("yard_hat"):ids.append(id)
		elif id=="yard_stew" and r.get("yard_bowls",[]).size()<3:ids.append(id)
		elif id=="yard_coal" and r.get("yard_rows",0)<3:ids.append(id)
		elif not r.has(id):ids.append(id)

func tick(g,dt):
	land.tick(g,dt)
	if not land.outdoors or g.ui.game or g.ui.caption!="" or g.focusing:return
	hint=maxf(hint-dt,.0)
	if hint>.0 or g.ui.hint_time>.0:return
	var p=g.player.position-P
	var which=""
	var words=""
	if land.meal and p.x>2.64 and not g.read.has("yard_spark"):
		which="sparks"
		words="妹妹    哥，打雪仗那地方，咱俩一人一根。"
	elif not land.meal and p.x>3.66 and not g.read.has("yard_play"):
		which="play"
		words="妹妹    哥！我都把雪球攥好了。"
	elif p.x< -3.362 and p.z< -6.331 and not g.read.has("yard_word"):
		which="gate"
		words="爷爷    你过来看看，这个贴哪头儿？"
	elif land.meal and p.x< -2.686 and not g.read.has("yard_stew"):
		which="stew"
		words="奶奶    掀开盖子，给我留一勺汤啊。"
	if words!="" and not heard.has(which):
		heard[which]=true
		hint=6.113
		g.ui.tip(words,3.619)

func event(g,id):
	match id:
		"write":
			light.begin(g)
			return true
		"man","toss","paste","serve","build":
			game.begin(g,id)
			return true
		"enter":
			if g.read.get("yard_again",false):
				g.timeline=["!eve_day","奶奶|手先在我袖子里暖一暖。"]
			elif g.read.get("yard_rows",0) in [1,2]:
				g.timeline.push_front("父亲|剩下的归我。你跟你奶奶说一声，别找卷子了。")
		"peek":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			g.hold_view(P+Vector3(.427,-.111,-1.015),P+Vector3(-.501,1.216,-6.336),52.)
		"small":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			g.hold_view(P+Vector3(-2.263,-.591,-6.738),P+Vector3(-2.721,2.019,-8.955),52.)
		"rise":
			g.hold_view(P+Vector3(-2.126,.194,-6.372),P+Vector3(-2.774,2.047,-8.913),47.)
			land.parts.GrandpasBack.show()
			land.tick(g,.0)
		"bend":land.ride=true
		"stand":
			land.parts.GrandpasBack.hide()
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.focusing=false
			pose.clear()
		"clock":
			var warm=[]
			if g.read.has("yard_hat"):
				warm+=["妹妹|帽子让它戴一晚上吧，明儿我早起。"] if g.read.yard_hat=="knit" else ["妹妹|爷爷问水桶哪儿去了。","远然|就说在外头接雪。"]
			if g.read.has("yard_supper"):
				warm+=["远然|后来我才知道，我姑那晚一直没挂。","远然|我奶奶把听筒搁在糖盘子里，冲着灶屋。"]
			if g.read.has("yard_shadow"):warm+=["爷爷|你怎么老往一边歪？","远然|给你腾点儿地方看灯。"]
			g.timeline=warm+g.timeline
	return false

func recall(g,id):
	var r=g.read
	if id=="eve_tv" and g.phase=="snowcut" and not r.has("yard_hush"):
		g.timeline.append_array(["奶奶|节目还早。你先关小点，院里有人喊呢。","远然|我把音量拧到头。现在光听见屋檐滴水。"])
		r["yard_hush"]=true
	if id=="nightline" and r.get("yard_hush",false):
		var at=g.timeline.find("!eve_tv_on")
		var end=g.timeline.find("!eve_dial")
		g.timeline=g.timeline.slice(0,at)+["远然|我看了眼电视，几个人在台上咧嘴笑。刚才把声儿拧没了。","奶奶|要是让你写字儿就把手擦干，别洇了。","远然|奶奶，他妹妹比他小好几岁。","奶奶|那你就挑他妹妹也能听的话说。"]+g.timeline.slice(end)
	if id=="firelight" and r.get("yard_hush",false):
		g.timeline=["!eve_coals","奶奶|你先开，手上都是面。","远然|电视上有人拿着话筒挨个问，谁也没出声。","奶奶|桌上有碗，去把菜盛了。","!yard_dark"]
	if id=="eve_glass" and r.get("yard_rows",0)==3:
		g.timeline=["远然|我爸的工资条还在煤缝里。","奶奶|今年他舍得啦。","远然|奶奶，您从前也跟他要卷子？","奶奶|他那点儿分，回回没走到家就撕成船了。"]
	if id=="eve_glass" and r.has("yard_hat"):
		g.timeline.push_front("妹妹|它朝里看呢。把窗花剪稀点儿。")
	if id=="eve_glass":g.timeline=["!yard_peek"]+g.timeline+["!yard_stand"]
	if id=="yard_bright" and r.get("yard_rows",0)==3:
		g.timeline+=["远然|黄纸都烧完了，还剩一小条白边。","父亲|唉，又忘了跟你妈说这个月给补了两天班。"]
	if id=="yard_number" and r.has("yard_word"):
		g.timeline+=["远然|那两个字从翻出来的纸角上透过来，一反我又不认得了。"] if r.yard_word=="family" else ["爷爷|那你也给对面念一遍。","远然|出入平安！"]
	if id=="summer_window" and r.has("yard_hat"):
		g.timeline+=["陈小满|你妹妹说这一块地，到开春才舍得扫。","远然|一个雪人。","陈小满|哦，原来是他。她说她有两个哥，一个比一个怕热。"]
	if id=="feast_glass" and r.has("yard_glow"):
		g.timeline.insert(1,"妹妹|我给你留个干净地方，再把那一笔写一遍。" if r.yard_glow[0] else "妹妹|玻璃上有两盏灯。院里那个是真的，这个是咱们的。")
	if id=="summer_window" and r.has("yard_glow"):
		if r.yard_glow[0]:
			g.timeline+=["陈小满|日历上画了好几个圈儿。","妹妹|小的那些是他信上说能回来。","远然|今天这个呢？","妹妹|这个是你回来了。"]
		else:
			g.timeline+=["陈小满|你家院里哪来个拐弯的灯笼？","远然|我妹妹画的。","妹妹|底下那条弯弯是他画的。","远然|还没擦呢？","妹妹|擦了。我天天往上画一遍。"]
	if id=="town_steam" and r.get("yard_bowls",[]).has(1):
		g.timeline+=["远然|我爷爷吃这个，专挑有眼儿的。","陈小满|那得等下雪了，冻上一宿。"]
	if id=="field_dad" and r.has("yard_shadow"):
		g.timeline+=["远然|我只知道，在我爷爷跟前，我爸也能坐在车帮上晃腿。"]
