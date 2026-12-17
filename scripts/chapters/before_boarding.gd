extends RefCounted
# This is a visit within the current run. A ticket from the title or the
# map is separate. Never replace, rewind or copy a user's main book here.
const Parcel=preload("res://scripts/play/pick_luggage.gd")
const P=preload("res://scripts/world/bean_walk.gd").P
const LINE_VARIANTS={"tell":["陈小满|你再跟我讲一遍%s的事儿吧。",["那只兔子","你爸爸缝扣子","过会"]]}
const TARGETS={
	"husk_bench":[P+Parcel.FOOT+Vector3(.0,.649,.0),"翻翻行李，还能往回走","",2.398]}
const LINES={
	"husk_bench":["陈小满|你奶奶跟我姥姥一样。","远然|怎么了？","陈小满|我光带了两本书出门，回来没有一根手指头是空的。","远然|咱俩换换手。","陈小满|先放这儿吧。还早呢。","!parcel_look"],
	"parcel_oldfair":["陈小满|你怎么一眼就认出这是你奶奶的？","远然|这儿有个三角豁。","陈小满|哪儿？","远然|我掀开那块红布。底下有一双泥脚，别的孩子都跑远了，我还站在桥底下。","!parcel_fair"],
	"parcel_longstreet":["陈小满|开开看看。","远然|不是刚看过吗？","陈小满|他捏的那俩耳朵，左边那个不见了。","远然|你把嘴张开。","陈小满|……","远然|把线头一扽，街边那间铺子的门帘就响了。","!parcel_street"],
	"parcel_backhill":["远然|上个月我爸还说衣服找不着了。","陈小满|你摸摸袖口。","远然|有个硬疙瘩。是我妈缝在里头的一粒扣子。","父亲|又把手缩回去了？把袖子挽起来呀。","!parcel_hill"],
	"parcel_found":["奶奶|你给我提着。","远然|我那会儿得两手提。奶奶，你把它装这么满干啥？","奶奶|一会儿送你上车。","远然|我一撒手，提篮就松松地套在我胳膊上。","!parcel_home","陈小满|在呢。我一撒手你就接住了。"],
	"parcel_lift":["姑父|赶时间不？你妹妹给你们留了两根铁丝圈。",["直接送我俩到桥头吧。","先绕一圈，我们吹泡泡。","parcel_tied","parcel_detour"]],
	"parcel_detour":["姑父|两把凳子，你俩一人一把。往边儿上挪挪。","陈小满|快看，你家黄黄！","!town_cart","!town_bubbles"],
	"parcel_tied":["姑父|送你俩到桥头啊。","远然|线头怎么又开了。","陈小满|你一根手指摁在这儿，别动。","!parcel_home","远然|小满把线绕了两道，两截儿都捏在手里。一拉，打了个活扣。"],
	"parcel_sewn":["父亲|找着没？","远然|你甭担心。我妈把那粒缝到里头了。","父亲|看把你能的。","!parcel_home","远然|指甲顺着袖口那条线摸过去，针脚弯弯扭扭。","陈小满|怎么了？","远然|是我爸缝的。我刚才还说是我妈。"],
	"parcel_third":["陈小满|给我留根小拇指。","远然|怎么着，你还要再拿一样？","陈小满|拐过弯你就知道了。","远然|两本书都夹在她胳膊底下。她腾出根指头来，我俩在车站上钩着手指站了一会儿。"]}
const BACK={"oldfair":"parcel_found","longstreet":"parcel_tied","backhill":"parcel_sewn"}
const ACTION={"oldfair":"提上红篮，回到桥头","longstreet":"坐三轮回桥头","backhill":"取下外套，回到桥头"}
const CLUE={"oldfair":"供桌上有个红提篮。提起来，又回到桥头。","longstreet":"去街东头找三轮。东西捎齐了，直接回桥头。","backhill":"去找地头的三轮车。摸到袖口，就回到了桥头。"}

static func valid(r,id):
	if not r.get("husk_checked",false) is bool:return false
	var home="longstreet" if id in ["waterlane","beanmorning"] else id
	if r.has("husk_again") and (r.husk_again!=home or home not in Parcel.PLACES):return false
	var got=r.get("husk_stories",[])
	if not got is Array or got.size()>3:return false
	for where in got:
		if where not in Parcel.PLACES or got.count(where)!=1:return false
	return true

static func glance(r,i):
	match i:
		0:
			if not r.has("fair_keep"):return "树底下还有几块太阳。"
			if not r.has("fair_load"):return "扁担一头沉，搁肩上直打转。"
			return "那块红布，边儿上少了个角。"
		1:
			if r.has("creek_slats") and not r.has("creek_leaf"):return "那片柳叶还绊在石头中间。"
			if r.has("town_vat") and not r.has("town_alarm"):return "买豆腐的人都走了。还有只小红钟在走。"
			if r.has("town_wait") and not r.has("town_sandal"):return "长凳底下，谁丢了只鞋？"
			if r.has("town_stone"):return "她还记得你跳到哪儿了。"
			if r.get("town_baskets",[]).size()==1:return "还有一扇窗在等。"
			if not r.has("town_delivery"):return "对街馍房后面还有个院子。"
			if not r.has("town_steps"):return "诊所里最矮的锦旗后头，有人在等妈妈。"
			return "纸还好好的，线头散了。"
		_:
			if r.has("field_petals") and not r.has("field_name"):return "橘子还剩下几瓣。"
			if not r.has("field_name"):return "过了两棵杨树还能往上走。"
			if not r.has("field_half"):return "土豆还埋在热灰里。"
			return "袖口里藏着一粒扣子。"

func offer(g,ids):
	if g.phase=="homebus":ids.append("husk_bench")

func recall(g,id):
	var r=g.read
	var key=r.get("husk_again","")
	if key!="" and g.phase==key and (id==key or id in ["parcel_tied","parcel_detour"]):
		# The normal exits are still the way out. A second ride must not
		# force a second trip through two more chapters to reach this bench.
		g.pending="homebus"
		if id=="longstreet" and not r.has("town_breeze"):
			g.timeline=g.story.parcel_lift.duplicate(true)
			return
		var extra=g.timeline if id=="parcel_detour" else []
		g.timeline=g.story[BACK[key]].duplicate(true)
		if key=="longstreet":
			if r.has("town_delivery"):
				g.timeline.insert(1,"陈小满|瞧，楼上那扇窗还没关呢。" if r.town_delivery=="wait" else "陈小满|你还真跑了一趟。")
			if extra:g.timeline=extra+g.timeline.slice(1)
		elif id=="oldfair" and r.has("fair_cane"):
			g.timeline.insert(1,"远然|我让奶奶拿着那根拐杖。她说你等会儿，我先找个东西把它拴住。")
		if key not in r.get("husk_stories",[]) and r.get("husk_stories",[]).size()==2:g.timeline+=g.story.parcel_third.duplicate(true)
		return
	match id:
		"husk_bench":
			if r.has("husk_checked"):g.timeline=["!parcel_look"]
		"homebus":
			var cut=g.timeline.find("!husk_window")
			if cut<0:return
			var got=r.get("husk_stories",[])
			if got.size()==3:g.timeline.insert(cut,"远然|车身猛地一歪，手分开了。我俩谁也没往过道那头看，伸手又钩上了。")
			elif got:g.timeline.insert(cut,LINE_VARIANTS.tell[0]%LINE_VARIANTS.tell[1][{"longstreet":0,"backhill":1,"oldfair":2}[got[-1]]])
		"lastdesk":
			if r.get("husk_stories",[]).size()==3:g.timeline.insert(1,"远然|我把小拇指从车票底下抽出来，伸手勾了勾桌底下挂书包的铁钩。")

func event(g,id):
	match id:
		"look":
			g.read.husk_checked=true
			g.north.land.supper.bench.begin(g)
			return true
		"fair","street","hill":
			g.pending={"fair":"oldfair","street":"longstreet","hill":"backhill"}[id]
			g.transition("parcel_out")
			return true
		"home":
			g.transition("parcel_in")
			return true
	return false

func scene(g,going):
	if going:
		g.north.leave(g)
		g.read.husk_again=g.pending
		match g.pending:
			"oldfair":g.fair.enter(g)
			"longstreet":g.town.enter(g)
			"backhill":g.field.enter(g)
		g.ui.tip(CLUE[g.pending],6.2)
	else:
		var id=g.read.husk_again
		match id:
			"oldfair":g.fair.leave(g)
			"longstreet":g.town.leave(g)
			"backhill":g.field.leave(g)
		g.read.erase("husk_again")
		if not g.read.has("husk_stories"):g.read.husk_stories=[]
		if id not in g.read.husk_stories:g.read.husk_stories.append(id)
		g.north.enter(g,"homebus")
		g.place(P+Vector3(-.652,.0,10.684),P+Vector3(-2.521,1.292,12.219))
		g.north.land.companion.start(g,P,Vector3(.557,.0,11.807))
		g.ui.tip("还在桥头。要回县城，走到车前看黄字。",4.7)
