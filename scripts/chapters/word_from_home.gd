extends RefCounted
# Passing along a word is optional. Reading the map leaves no mark.
# An entry only earns its reply when the player walks up and speaks.
const Corners=preload("res://scripts/chapters/paper_corners.gd")
const WORDS={
	"throw":["妹妹","哥，出门戴帽子啊。戴个高的。",
		"远然|我把棉帽子顶上捏起来一点儿。",
		"妹妹|再高点儿，挡住你的眼。"],
	"couplet":["爷爷","来门口，给我腾出一只手。",
		"远然|我接过刷子。爷爷两只手还抱着门框。",
		"爷爷|先挠一下，这边耳朵。"],
	"ember":["妹妹","哥，借你漱口缸使一下。明早还。",
		"远然|我顺着墙根找。雪地上三个蓝圈儿，越印越浅。",
		"妹妹|我把水倒干净了！"],
	"scoop":["奶奶","西窗底下，找只豁口小的碗。",
		"远然|一只碗豁在左边，一只豁在右边。",
		"奶奶|你把它转过来。"],
	"eight":["妹妹","你来数数，我怎么总少一块？",
		"远然|你脸那儿怎么鼓着？",
		"妹妹|那个我数过啦。"],
	"steel":["奶奶","第三锅，筷子先别搁下。",
		"远然|我爷爷的筷子搭在碗边上，尖儿都朝着我。",
		"爷爷|等你半天了。"],
	"shoal":["陈小满","石头后头好像有个小的。你轻点。",
		"远然|小满拿手给我挡着光。她把指头分开一点，又并上。",
		"陈小满|看见了没？在我两根指头中间。"],
	"handmill":["陈小满","十二号姓远。十三号也姓远？",
		"远然|我站在桌子跟前，看看底下，还是那俩螺丝眼儿。",
		"陈小满|看来你们家地盘不小呀。"],
	"comma":["陈小满","对门那盆水，刚才自己动了一下。",
		"远然|她在盆边上蹲了半天，鞋带都浸湿了。",
		"陈小满|嘘。"],
	"shirt":["陈小满","你出了校门就脱的那件衣服呢？",
		"远然|我往树底下指。她把书包卸下来，先给我背上。",
		"陈小满|背好啊，待会儿还得腾出手来。"],
	"ninety":["陈小满","坡上谁还没关水？我坐这儿都听见了。",
		"远然|我顺着水管摸了半天。蓝棚子后面，草湿了一小片。",
		"陈小满|你听，刚才那声。"],
	"coldtube":["父亲","给你留了一截直的。拿什么跟我换？",
		"远然|我掏出半根粉笔。爸在砖头背面画了个圆，往我眼跟前举。",
		"父亲|一样大。归你了。"],
	"airholes":["奶奶","蓝碗给我拿出来，平底的。",
		"远然|我从碗摞里抽出来。上头印着四个字，三好学生。",
		"奶奶|你爸的。全村发，他也有。"],
	"cans":["陈小满","黄桃一人一个罐头。勺子用完了么？",
		"远然|我把最后半片挑给她。她拿指甲在罐底上刮了一下。",
		"陈小满|你那头，响没响？"],
	"balance":["奶奶","咱家的红提篮，帮柱叔扶着点儿。",
		"远然|篮子底儿露着半个字。认得那个远，我就扒拉过来。",
		"奶奶|慢点，先看叔叔的手。"],
	"glints":["妹妹","树底下，拿个有边儿的盖子来。",
		"远然|我一路攥着盖儿。张开手，掌心一排小牙印。",
		"妹妹|凉不凉？"],
	"wake":["陈小满","豆腐坊那只红闹钟，我给它垫过袜子。",
		"远然|你嫌吵？",
		"陈小满|它一响就往桌子边儿上走。"],
	"ducklings":["奶奶","诊所长凳底下，替我瞧瞧有只鞋没。",
		"远然|凳子底下有一道白印子。往年鞋尖够不着地，就踢这儿。",
		"陈小满|你再往里看。"],
	"tassel":["陈小满","那面锦旗，帮我找根红毛线。",
		"远然|金线里夹了一根红的。跟我棉背心上那种一样粗。",
		"陈小满|从这根往上找。"],
	"houses":["陈小满","我书包侧兜，摸着一块瓦没？",
		"远然|我在白线外头蹭了蹭鞋底。她也蹭了蹭。",
		"陈小满|还记得头一脚迈哪条腿？"],
	"hoist":["楼上","底下那俩，红布掉了没有？",
		"远然|一角儿挂到了窗户钩上。小满踮脚一够，正好。",
		"陈小满|接住了！"],
	"curd":["王姨","小满，筷子扁的那头朝下拿。",
		"陈小满|我那双筷子有一根干净，一根上头粘着个黄豆瓣。",
		"王姨|咬下来就是了。"],
	"sill":["王姨","窗户跟前捡片大点儿的，叫你妈。",
		"陈小满|大叶子上有个虫眼。我拿手指头捂住。",
		"王姨|你咋知道要捂？"],
	"whitepaw":["奶奶","过了水就轻点走，别把它弄醒。",
		"远然|我先脱鞋，提在手里。想了想，把两个鞋底贴上了。",
		"远然|这样走路就不打脚后跟。"],
	"willow":["妹妹","哥，那片黄的，帮我看它漂哪儿去。",
		"远然|妹妹没跟过来。她蹲在上游，一片接一片往水里扔。",
		"妹妹|绿的不算啊！"],
	"palms":["奶奶","手上还热不热？去石头那儿凉一凉。",
		"远然|我把小拇指伸进去，再添上一根。",
		"远然|水一下子凉到了胳膊弯。"],
	"petals":["父亲","把我那件工装拿来，兜里有橘子。",
		"远然|橘子搁哪边了？",
		"父亲|一边一个。往一边搁，坠得慌。"],
	"split":["父亲","过来闻闻，咱俩谁的先熟？",
		"远然|我说我那个。爸爸拿树枝把两边的灰拨了一下。",
		"父亲|那你再闻闻。"],
	"cards":["陈小满","躺椅你坐。那半副牌给我留着。",
		"远然|牌放在椅背上。一只手把牌拿走，那只手又回来按住了椅背。",
		"陈小满|慢点往后靠。"],
	"seedface":["奶奶","把报纸反过来，那一面还有用。",
		"远然|怎么有两张纸叠着？",
		"奶奶|去年垫的。揭不下来的你就留着。"],
	"walnut":["陈小满","门口等我，咱俩分一块。",
		"远然|我把手往衣裳上擦了两下。她手里有两张一样大的油纸。",
		"陈小满|摊开。"],
	"oneinch":["王杰","谁愿意替我上几天班？包饭。",
		"远然|饭呢？","王杰|带饭来的，就你身后那两位。"],
	"hotiron":["婶子","站门口的，隔着玻璃给我认个色儿。",
		"远然|我把手拢在眼睛旁边。里头也有个人把手拢起来。",
		"陈小满|你往边儿上挪挪，我也看看。"],
	"frozen":["陈小满","三楼窗台上那三个，认一个。",
		"远然|头一个。等下，最后一个。",
		"陈小满|你怎么挑个梨都得改答案。"],
	"little":["陈小满","二楼半的抽屉。你拉的时候往上抬点。",
		"远然|我一抬，抽屉整个儿出来了。",
		"陈小满|好，桌子也有了。"]
}

# A visit to the afternoon garden can also start from the return coach.
# Keep the visit list literal even when two addresses share the same yard.
static func close_by(visits,p):
	if p.entry in visits:return true
	if p.entry=="village" and "apricot" in visits:return true
	return p.entry in ["apricot","village"] and "homebus" in visits

static func valid(r):
	if not r.get("lane_visits",[]) is Array:return false
	var taken=r.get("lane_notes",[])
	if not taken is Array or taken.size()>WORDS.size():return false
	var seen={}
	for id in taken:
		if not id is String or not WORDS.has(id) or seen.has(id):return false
		if not close_by(r.get("lane_visits",[]),Corners.Trail.find(id)):return false
		seen[id]=true
	return true

static func left(r,p):
	if p.entry not in r.get("lane_visits",[]):return false
	if r.has(p.when) or r.has(p.spot) or p.id in r.get("lane_notes",[]):return false
	return not Corners.left(r,p.id)

static func waiting(r):
	var out=[]
	for id in WORDS:
		var p=Corners.Trail.find(id)
		if left(r,p):out.append(p)
	return out

# Store only a stable identifier. All displayed lines come from this table.
static func leaf(id):
	var p=Corners.Trail.find(id)
	var words=WORDS[id]
	var rows=[words[0]+"捎来的话", "「"+words[1]+"」",""]
	for j in [2,3]:
		rows.append(words[j].get_slice("|",0)+"　"+words[j].get_slice("|",1))
	return {"key":"post","post":id,"writer":"陈小满" if p.entry=="beanmorning" else "远然","title":"捎句话","sub":p.where,"rows":rows,"sketch":id,"aside":p.title}

# Reaching an object unaided slips the same exchange into the album.
# Only an invitation we chose to follow adds lines to the live scene.
static var street={}
static func address(spot):
	if street.is_empty():
		for id in WORDS:
			var p=Corners.Trail.find(id)
			street[p.spot]=p
	return street.get(spot,{})

static func answer(g,id,expected):
	var p=address(id)
	if p.is_empty() or not close_by(g.read.get("lane_visits",[]),p):return false
	var called=expected.get("id","")==p.id
	if p.id in g.read.get("lane_notes",[]):return called
	if not g.read.has("lane_notes"):g.read["lane_notes"]=[]
	g.read.lane_notes.append(p.id)
	if called:
		var lines=WORDS[p.id]
		g.timeline=[lines[2],lines[3]]+g.timeline
	return called
