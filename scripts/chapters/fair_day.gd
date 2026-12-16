extends RefCounted
# Time on the bench and the walk to the shop meet at the sound of a lid.
# Nothing at the fair is a ticket for admission to the next day.
const Hill=preload("res://scripts/world/stone_path.gd")
const P=Hill.P
const TARGETS={
	"oldfair":[P+Vector3(.683,3.969,-21.637),"提上奶奶的红提篮","从桥洞穿过去，沿着土坡进山门。奶奶的篮子在正中间的供桌上。",2.397],
	"fair_rope":[P+Vector3(-1.22,.067,7.724),"捡起半截跳绳","",2.309],
	"fair_hang":[P+Vector3(.58,3.636,6.603),"仰头看桥沿儿","",4.153],
	"fair_sugar":[P+Vector3(1.71,.35,6.816),"看那瓶黄桃","",2.154],
	"fair_buns":[P+Vector3(-4.338,.353,6.732),"挨个数一遍馍馍","",2.166],
	"fair_red":[P+Vector3(-2.745,.23,3.111),"看提手上系的布条","",2.293],
	"fair_shoes":[P+Vector3(-5.12,.08,2.23),"并一并布鞋","",2.36],
	"fair_cane":[P+Vector3(-3.884,.875,.508),"举起那根拐棍","",2.196],
	"fair_kite":[P+Vector3(2.421,.083,1.369),"从风筝底下抽出线","",2.352],
	"fair_pole":[P+Hill.POLE-Vector3.UP*.147,"帮柱叔挂篮子","",2.758],
	"fair_gate":[P+Vector3(1.47,4.89,-11.713),"数数灯笼底下的穗","",3.832],
	"fair_sand":[P+Hill.BRONZE+Vector3.UP*1.716,"瞧一眼鼎里的沙","",2.561],
	"fair_tree":[P+Vector3(5.31,4.677,-16.69),"树杈上有双鞋","",3.584],
	"fair_light":[P+Hill.TIN+Vector3.UP*.028,"拿铁盒盖接太阳","",2.415],
	"fair_millet":[P+Vector3(-.605,3.967,-21.702),"踮起脚尖瞧小香炉","",2.227],
	"fair_seat":[P+Vector3(-2.115,2.857,-20.49),"挨着奶奶跪一下","",2.11]}
const LINES={
	"fair_arrive":["远然|一、二……","陈小满|哪有你这么数的，二才刚出来，一还没走呢。","远然|我小时候跟他们玩藏猫猫，一直要数到一百。",
		"远然|有一回我在桥底下，老老实实数完了。","!fair_day","远然|九十九。一百！","远然|石头后面，一个人也没有。",
		"奶奶|然然，上来呀！大伙儿都进山门了！","远然|奶奶！","远然|这一声喊出去了。从石头后头，站起来七八个奶奶。","!fair_hello"],
	"fair_rope":["远然|一个把手还在，木头磨得净光。","妹妹|别捡！","远然|你在哪儿？","妹妹|你数你的！","远然|绳子动了一下，给石头慢慢地吃进去了。"],
	"fair_hang":["远然|桥沿底下有两只脚。一只在晃，一只不动。","远然|我蹦起来，想拽他裤脚。","!fair_clunk","远然|一粒石子儿落到水里。","爷爷|你再跳我看看。","远然|他把一只脚伸得老长。","爷爷|长了。去年还差这么一拃。"],
	"fair_sugar":["远然|给罐头瓶子穿了个网兜。提一提，黄桃慢悠悠翻个个儿。","奶奶|空瓶子要不要？","远然|盖儿也要。","奶奶|上回留了八个。你拿走一个。还剩几个？","远然|八个。","奶奶|嗯。又给人家送回来了。"],
	"fair_buns":["远然|六个。","奶奶|九个。","远然|我摸了。底下没了。","奶奶|你张嘴。","远然|她手指在我两边腮帮子上各点了一下。","远然|还有一个呢？","奶奶|我不张。"],
	"fair_red":["远然|刚才还看见她拎着这个。","奶奶|那是你二奶奶的，鹅黄的。咱家的红。","远然|洗得都快一个色儿了。","奶奶|我那个有个豁。","远然|她每年洗完，都拿剪子再剪个豁。"],
	"fair_shoes":["远然|两只鞋，都是左脚的。","奶奶|晒晒。右脚还没干呢。","远然|我怕她忘了，拿手指头在沙地上写了一个左。","奶奶|你写个右。人家走过来看，正好配一双。"],
	"fair_cane":["远然|谁的棍子？","奶奶|高点儿，给我看看把儿。","远然|我把那块红布举过头顶。","奶奶|我的！昨天还跟你爷数落半天，怪他给我当柴烧了。","远然|那你回去跟他说一声。","奶奶|你也跟他说一声。","!fair_take"],
	"fair_kite":["远然|我的风筝翅膀裂了道缝。","妹妹|怪不得。","远然|怪不得什么？","妹妹|我趴在这边，能瞧见你闭眼没。","远然|你不是躲石头后头吗？","妹妹|我搬了四回家。"],
	"fair_pole":["远然|扁担一头高，一头低。刚想再搁个馍，柱叔拦住了。","远然|他不说话。把罐头往中间推了一点，撒手，叫我看。","远然|这一头还沉？","远然|他笑，伸出两根手指。","!fair_hangup"],
	"fair_balanced":["远然|挂住了。竹子轻轻一弹，俩篮子一块儿晃。","远然|柱叔还是举着那两根手指。","远然|我想了想，拿两根指头跟他勾了一下。","远然|他把肩膀让给我一半。我俩往前挪了一步。也就一步。"],
	"fair_twice":["远然|我跟他比了个二。分两趟？","远然|柱叔点点头。先把苹果卸了，往我手里塞了一个。","远然|我给你看着。","远然|我还没吃到核儿，就看见他又下来了。两手背在后头，慢慢悠悠的。"],
	"fair_gate":["远然|这边的穗穗比那边短，像我刚剪完的头。","奶奶|谁给你剪的？","远然|我妈。","奶奶|你爸的也是？","远然|嗯。","奶奶|难怪他这两天老戴帽子。","!fair_bell"],
	"fair_sand":["远然|院里的大香，一只手攥不住。灰要掉了。我屏住气。","奶奶|哎，干啥？","远然|一截灰落进沙子里。","远然|没听见响。","奶奶|你鼻子里头响得跟拉风箱一样，还想听哪个。"],
	"fair_tree":["远然|树杈上有人睡着了。","妹妹|上去吗？","远然|上去了没地方躺。","妹妹|咱俩上去坐着，等他醒啊。","远然|我俩都不会爬树。在底下，也等了一阵。"],
	"fair_light":["妹妹|你看，树把太阳漏下来了。","远然|地下都是小圆点。一个大点儿落在我脚面上。","妹妹|快拿那个盖儿接着。","!fair_catch"],
	"fair_choose":["远然|我拿手捂着盖儿。指头一挪，里头还是亮的。",
		["盖儿扣紧了，递给妹妹。","留在树底下，等他睡醒。","fair_share","fair_stay"]],
	"fair_share":["!fair_gift","妹妹|我还想分给你。","远然|我把盖儿掀开一条缝。","妹妹|哎，你拿自己的，别把我的放跑了。","远然|我摊开手心，让她先挑。"],
	"fair_stay":["!fair_nap","远然|等他一睁眼，刚好。","妹妹|万一人家睡到晚上呢？","远然|那更得给他留了。","远然|我俩把盖儿往树根跟前挪了挪。"],
	"fair_millet":["远然|里头是黄的。一粒一粒，小米。","奶奶|看见了？","远然|我老以为也是沙。","奶奶|你拿过来，我给你拍了。","远然|一拍才晓得，袖口里还存了小半个河滩。"],
	"fair_seat":["远然|中间那个垫子最高。膝盖一挨，往下陷，跟旁边两个一样高。","奶奶|嗯，嗯，好。","远然|你跟谁说话呢？","奶奶|想说谁家小狗找不着了。","远然|那你说好干啥？","奶奶|我正想着呢，底下伸过来个舌头，舔了我一口。"],
	"oldfair":["远然|提手上，红布剪了个豁。就是它。","奶奶|好了，提上。","远然|他们还藏着呢。","奶奶|你看桌子底下。","远然|七八双脚尖儿，挨着脚尖儿。","远然|我蹲下去。我能不能也藏一会儿？",
		"妹妹|行。那得有人找。","!fair_later","陈小满|三。","远然|你多长时间才数一个？","陈小满|看你什么时候睁眼。","!fair_town"]}
var land=Hill.new()
var game=preload("res://scripts/play/sun_basket.gd").new()
var ttl=.0
var last=""

func enter(g):
	land.enter(g)
	last=""
	ttl=5.

func leave(g):land.leave(g)

func offer(g,ids):
	if not land.running or g.phase!="oldfair":return
	for id in TARGETS:
		if id!="oldfair" and not g.read.has(id):ids.append(id)

func recall(g,id):
	var r=g.read
	match id:
		"fair_light":
			if r.has("fair_tree"):g.timeline.insert(1,"远然|树上的人翻了个身。一动，底下全动。")
		"fair_seat":
			if r.has("fair_cane"):g.timeline.insert(1,"远然|奶奶把拐杖放在我旁边。我得跪得比它直。")
		"town_steam":
			if r.get("fair_keep")=="nap":
				g.timeline+=["陈小满|我小时候在柜台底下睡过一下午。妈收了钱就搁在我身上。","远然|也睡得着？","陈小满|快收摊的时候，身上沉甸甸的，我就知道今天能吃顿好的。"]
		"town_bench":
			if r.has("fair_load"):g.timeline+=["陈小满|那个人比二，有没有可能是让你往里挪两格？","远然|也可能。等他过来，咱俩问他。"]
		"husk_step":
			if r.has("fair_cane"):g.timeline.push_front("远然|奶奶跟我说，已经跟爷爷讲了。拐棍是她搁下的。爷爷说，哪年的事了？")
		"homebus":
			if r.get("fair_keep")=="sis":g.timeline=["妹妹|哥，把手给我。","远然|她把两只手扣在我手背上。","妹妹|好了，上车再看。","陈小满|怎么什么也没有？","远然|你得等树从车窗外头过去。"]+g.timeline
		"sendoff":
			if r.get("fair_keep")=="nap":g.timeline.push_front("远然|小满说，车开起来，她就能像小时候那样睡一下午。")
		"lastglass":
			var pos=g.timeline.find("!answer_group")
			if pos<0:return
			if r.has("fair_spots"):g.timeline.insert(pos,"远然|教室里一桌子的小圆点儿。我朝上摊开手，等风把它们吹到我手里。")
			if r.has("fair_load"):g.timeline.insert(pos,"远然|后来我问过柱叔。那两根手指，是要我帮他把袖子往上卷两道。")

func event(g,id):
	match id:
		"hello":g.ui.tip("奶奶    上来的时候慢点跑，红提篮在当间儿那张桌上。",5.8)
		"take":land.reset(g.read)
		"bell":g.snd.fx("valleybell",-13.,.921)
		"clunk":g.snd.fx("stone_skip",-11.,1.176)
		"hangup","catch":
			game.begin(g,id)
			return true
		"gift","nap":
			g.read["fair_light"]=true
			g.read["fair_spots"]=game.caught.size()
			g.read["fair_keep"]="sis" if id=="gift" else "nap"
			land.reset(g.read)
		"later":
			if g.read.has("fair_rope"):g.timeline.push_front("远然|妹妹从布帘底下递出来半截绳。过了一会儿，绳头也叫我拿进去了。")
			g.snd.fx("valleybell",-16.,1.119)
		"town":
			var more=[]
			if g.read.has("fair_light"):more=["远然|你手里攥的啥？","陈小满|没啥。","远然|她松开手，大拇指按出来的白印子上，有个晃悠悠的亮点儿。"]
			g.timeline=more+g.story.town_arrive.duplicate(true)+g.timeline
	return false

func tick(g,dt):
	land.tick(g,dt)
	if g.focusing or g.ui.caption!="" or g.ui.game:return
	ttl=maxf(.0,ttl-dt)
	if ttl>0.:return
	var p=g.player.position-P
	var note=""
	if p.z>-.3 and p.x< -1.76 and not g.read.has("fair_cane"):note="奶奶    就在石头堆里找找，有个缠红布的棍子。"
	elif p.distance_to(Hill.POLE)<4.456 and not g.read.has("fair_pole"):note="远然    咦，柱叔比了个二。"
	elif p.z< -6.77 and p.z> -12.:note="妹妹    你藏好了没有呀！"
	elif p.distance_to(Hill.TIN)<4.966 and not g.read.has("fair_light"):note="妹妹    脚往旁边挪一挪，踩着我的太阳了。"
	if note!="" and note!=last:
		last=note
		ttl=7.1
		g.ui.tip(note,4.3)
