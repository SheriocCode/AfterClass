extends RefCounted
# All negatives belong to one visit. Leaving the room never spends a frame.
const Site=preload("res://scripts/world/xiangyang.gd")
const Roll=preload("res://scripts/play/proof_roll.gd")
const Wet=preload("res://scripts/play/develop.gd")
const P=Site.P
const TARGETS={
	"studio":[P+Site.BAG,"扣好机包，回去","摄影机搁在进门左手的长柜台上。试光的话，往蓝布前的三脚架那儿走。",1.994],
	"photo_form":[P+Vector3(-3.217,.968,2.231),"吹干收片单上的字","",1.623],
	"photo_negative":[P+Vector3(-3.22,1.016,1.137),"朝窗户举一下底片","",1.786],
	"photo_film":[P+Vector3(-3.297,1.393,.542),"扶一下风扇","",1.867],
	"photo_sack":[P+Vector3(2.467,.701,4.019),"掂掂书包","",1.989],
	"photo_mirror":[P+Vector3(4.883,1.067,2.381),"借梳子用用","",1.848],
	"photo_date":[P+Vector3(2.43,1.533,1.192),"翻翻挂历","",1.782],
	"photo_wall":[P+Vector3(1.371,1.799,-.554),"看看那只相框","",2.044],
	"photo_potato":[P+Site.FIRST,"蹲下来看看模特儿","",1.789],
	"photo_camera":[P+Site.LENS,"趴到取景器上","蓝布前面有架照相机。",1.916],
	"photo_strip":[P+Vector3(5.202,2.118,-1.268),"看最边上那一条","",1.744],
	"photo_head":[P+Vector3(2.426,1.342,-3.959),"把脸凑到放大机底下","",1.99],
	"photo_shelf":[P+Vector3(3.231,1.018,-3.905),"看看信封上写着谁","",1.756],
	"photo_clock":[P+Vector3(3.937,1.64,-4.326),"数一下秒针","",1.81],
	"photo_drain":[P+Vector3(4.945,1.127,-4.036),"在水龙头底下洗手","",1.943],
	"photo_tray":[P+Site.TRAY,"托住盘子","挂历旁边有帘子，绕两个弯，红灯底下就是洗相片的盘子。",1.939],
	"photo_clip":[P+Site.RACK,"捏开木头夹子","暗房靠墙拉了根绳儿，绳上夹着刚洗的相片。",1.875]}
const LINES={
	"photo_first":["王杰|给带上门。里面有人。","远然|师傅，摄像机给您放哪儿？","王杰|再叫一声。","陈小满|王师傅。","王杰|哎。柜台上吧。醋给我。",
		"远然|人呢？","王杰|蓝布跟前坐着呢。刚从你奶奶给的网兜里挑的。","陈小满|你搁下，那个芽儿不能掐。我给它折个领子。",
		"王杰|三脚架调好了。帮我试试光？你俩急着走，就把机包扣上。"],
	"photo_form":["远然|好几张粘一块儿了。","王杰|别揭！第二联你得拿走，没那张不给取带子。","陈小满|那这一联给谁？","王杰|以前给我妹。她拿去垫在田字格底下，写一遍生字，交两份。"],
	"photo_negative":["陈小满|白头发。","远然|那是我？","王杰|你看你前桌齐刘海儿，脑门子上跟下了雪似的。","陈小满|你站那儿别动。","远然|她把一小格底片贴在我眼镜上。","陈小满|差不多吧。老了也认得出来。"],
	"photo_film":["王杰|它一转到门口就不回来了。","远然|我在它脑袋上拍了一下。","陈小满|过来啦，过来啦。","王杰|别急。它有时候是过来看看，然后又朝门口吹。"],
	"photo_sack":["远然|奶奶说就搁两个。","陈小满|嗯，两把。","远然|里头压着个鼓鼓囊囊的手绢。解开来，还是一把。","陈小满|有一把说了，得叫我妈拿回去发芽。"],
	"photo_mirror":["陈小满|头发翘了。","远然|哪儿？","陈小满|我说我的。","远然|我把梳子递给她。她往梳子上哈了口气，捋了两下我的头发。","陈小满|现在就剩我了。"],
	"photo_date":["远然|挂历每一页上，都有个圈。","王杰|我妹画的。给她拍照那天，才准她撕一页。","远然|那怎么都翻到八月了？","王杰|她昨天一口气撕了半个月。我又给夹回去的。"],
	"photo_wall":["王杰|原来这儿挂我。门脸儿上还有张大的。","远然|几岁？","王杰|去年冬天。","远然|噢。","王杰|你笑什么？","远然|我知道了。县中报到那天，排我前头那人管你叫『一寸两块』。","王杰|我在这儿坐到十七了。今年该换个人了。"],
	"photo_potato":["陈小满|左边这个像你。","远然|哪儿像？","陈小满|刨的时候，锄头碰了一下。","远然|……","陈小满|你摸摸你右边的眉毛，也是缺一截儿。"],
	"photo_camera":["王杰|我爸一换灯泡就拿我试光。幼儿园还行，升高中以后还叫我坐这儿。","王杰|这回给他挑个新的，能往橱窗里挂。","陈小满|远然，把你奶奶的搪瓷盆递我。咱俩给它补点儿光。","!sample_shoot"],
	"photo_fourth":["!sample_friends","王杰|中间再搁个我都行。","远然|我把书包往她那边挪了挪。","陈小满|人也过来呀。",
		"!sample_closer","王杰|好。看我。","王杰|咔嚓。","陈小满|……你拿嘴照的呀？","王杰|嗯。这张不挂橱窗。","陈小满|那给我洗两张。","!sample_back"],
	"photo_strip":["远然|一条上头全是医院的白大褂。","王杰|仔细看领口，最底下那位。","远然|这不你爸么。","王杰|拍了一早上，少一张凑不满一版。人家把衣裳给他披上了。"],
	"photo_head":["远然|这么点儿一张，能放多大？","王杰|你把底下那块白板往下撂。","陈小满|够了，王杰。","远然|白板上有个特别大的拇指印。小满把自己的拇指按在那一个里头，只够填一个小圈儿。"],
	"photo_shelf":["远然|信封上写着远万平。","王杰|你爸没跟你说？他来加洗了两张。","远然|哪回的？","王杰|就上回你妹妹在前头蹲着，你一手摁住她两只耳朵，又怕她听不见笑的那回。","远然|我说了半天茄子，她扭过来冲我嚷，说她想吃西红柿。"],
	"photo_clock":["王杰|别盯着看，它一会儿自己就响了。","远然|我闭着眼，数了十下。","陈小满|九。","远然|十。","陈小满|九。","远然|她又把表针往回拨了一格。"],
	"photo_drain":["陈小满|手伸过来。","远然|我洗过了。","陈小满|你翻过来。","远然|她拿指甲在我虎口上刮了一下，蹭下来一点儿蓝。","陈小满|没跑。奶奶那脸盆掉漆了。"],
	"photo_tray":["王杰|捏着两头，让水在上头走一走。别把指头伸进去。","!sample_bath"],
	"photo_clip":["!sample_look","王杰|我爸能拿底片放张彩的。蓝底，换我下来，行么？","陈小满|黑白这张先给我。","远然|干吗用？",
		"陈小满|我妈有个小本儿，一年贴我一张寸照。上学，转学，街上办个借书证，她都多洗一张。","远然|今年给她贴个山药蛋？",
		"陈小满|给她猜是哪年。","王杰|来个人给我扶一下凳子？我去把玻璃上那张大的揭下来。",
		["小满，等等我。一块儿拿给阿姨看。","小满先走吧。王杰，凳子我给你扶。","photo_knock","photo_stay"]],
	"photo_knock":["!sample_door","陈小满|你陪我回去？那你站我跟前。","远然|行。","陈小满|门口那一段，你走我后头，院里头老太太全得跟出来看。","王杰|那你俩去吧。我妹来接我了。","陈小满|我把相片夹书里。你把机包扣好了，咱就走。"],
	"photo_stay":["!sample_glass","王杰|我妹妹在底下扶，光顾着仰着头看我。她一踮脚，凳子也跟着踮脚。","陈小满|那你也给我留一张。我先走了。","远然|明天上哪儿给你？","陈小满|你还能找不着我？","王杰|先帮我把柜台上那个包扣上，别踩着带子。"],
	"studio":["远然|扣子下头压着根绳儿。我把镜头盖拽出来，拴好。","!sample_leave"],
	"photo_later":["!sample_frame","王杰|你走那天，我妹搬了个小板凳过来。","远然|你还得让她替你扶着？","王杰|她自己往上一站，隔着玻璃看外头。说你俩走路，影子就一条腿。","远然|你听她瞎说。","王杰|这不，她没顾上填我的同学录。今儿写好了，你给揭开，帮我填一行。","!sample_paste"],
	"photo_steps":["!sample_frame","王杰|往左，你往左一点儿。","远然|我往左挪了挪凳子。","王杰|我说你脑袋。玻璃上反着你，我老以为我相片还在。","远然|相片翻了个面儿，背朝外。","王杰|我妹拿我当同学录使。每回拉我填一行，填完拿胶布粘起来。","!sample_paste"],
	"photo_straight":["王杰|还粘。","远然|再粘回去？","王杰|粘背面。","远然|王杰在白边上写了仨小字。","王杰|『我下班』。","!syrup_arrive"],
	"photo_lean":["王杰|左边儿低。","远然|要不，换你下来瞧一眼。","王杰|……就这么着吧。","远然|他下了凳子，往左歪了歪脖子。","王杰|正好。写上，『我下班』。","!syrup_arrive"]}

var land=Site.new()
var camera=Roll.new()
var wet=Wet.new()
var paste=Site.Paste.new()
var pose=[]

static func valid(read):
	return Roll.valid(read) and Site.Paste.valid(read)

func picture(item,gray):
	return Roll.texture(item,gray)

func offer(g,ids):
	if g.phase!="studio" or not land.running:return
	for id in TARGETS:
		if id=="studio":continue
		if id=="photo_clip" and not g.read.has("photo_keep"):continue
		if not g.read.has(id) or id in ["photo_camera","photo_tray","photo_clip","photo_wall"]:ids.append(id)

func next_spot(g):
	if not g.read.has("photo_roll"):return "photo_camera"
	if not g.read.has("photo_keep"):return "photo_tray"
	if not g.read.has("photo_given"):return "photo_clip"
	return "studio"

func before(g,spot):
	if spot=="photo_wall" and not g.read.has("photo_pasted"):
		if not g.read.has("photo_given"):return next_spot(g)
		if g.read.photo_for=="glass" or not g.read.has("peach_out"):return "studio"
	if spot in ["photo_tray","photo_clip"] and not g.read.has("photo_roll"):return "photo_camera"
	if spot=="photo_clip" and not g.read.has("photo_keep"):return "photo_tray"
	return spot

func guide(g):
	var pouch=g.ui.pocket
	var target=pouch.pin.get("beyond","")
	if target not in ["photo_clip","photo_tray","photo_wall"]:return
	var spot=before(g,target)
	if pouch.pin.tag==spot:return
	pouch.flag(g,g.spots[spot][0],pouch.pin.name,spot)
	if spot!=target:pouch.pin["beyond"]=target

func hint(g):
	var spot=next_spot(g)
	if spot=="studio" and g.read.get("photo_for")=="door" and g.read.has("peach_out") and not g.read.has("photo_pasted"):return "上回走得急。相框背后，王杰还藏着几个字儿。"
	if spot=="studio":return "扣上进门左手柜台上的黑机包，就能走了。"
	return TARGETS[spot][2]+"    赶时间也能直接还机包。"

func arrive(g):
	land.enter(g)
	Roll.sit(g,g.read.get("photo_pose",Roll.START))
	land.hang(g)
	land.hero=g.read.get("photo_for","")!="glass"
	land.tick(g,.0)

func recall(g,id):
	var r=g.read
	match id:
		"photo_first":
			if r.get("opened",0)&4:g.timeline.insert(3,"远然|门脸儿上『照相』俩字刚刷的？我替你看了，没少。")
			if r.has("baked_potato"):g.timeline.insert(g.timeline.size()-1,"陈小满|你瞧，这颗也一只眼睁着，一只眼闭着。")
		"photo_form":
			if r.has("north_shift"):g.timeline=["远然|我爸那张货单还在柜台底下。","王杰|你看仔细喽，他给你画的那辆小汽车，蓝联上头印下来了。","陈小满|我这辆开到桥头了。他那辆呢？","远然|还在桥头。","陈小满|我说呢，你爸在等你。"]
		"photo_camera":
			if r.has("photo_pose"):g.timeline=["!sample_shoot"]
			elif r.has("photo_wall"):g.timeline=g.timeline.slice(2)
		"photo_tray":
			if not r.has("photo_roll"):g.timeline=["王杰|你把盘子晃洒了我也变不出相片儿来。","王杰|外头蓝布跟前那架相机，替我试试光。"]
			elif r.has("photo_keep") or r.photo_roll[r.photo_pick].soak!=Vector2.ZERO:g.timeline=["!sample_bath"]
		"photo_wall":
			if r.get("photo_for")=="glass" and not r.has("photo_pasted"):g.timeline=["!sample_frame","王杰|先把机包扣好。待会儿你站这儿，我上凳子。","!sample_back"]
			elif r.get("photo_for")=="door" and not r.has("photo_pasted"):
				if r.has("peach_out"):g.timeline=["!sample_frame","!sample_paste"] if r.has("photo_tabs") else g.story.photo_later.duplicate(true)
				else:g.timeline=["!sample_frame","王杰|你先送她。我妹每年让我在背后写一行字，回头你来，我给你看。","!sample_back"]
			elif r.has("photo_given"):g.timeline=["!sample_frame","远然|走到门外头再回头看，一眼就看见了。","王杰|你看右边儿。那儿有我的字。","!sample_back"]
		"photo_clip":
			if r.has("photo_given"):g.timeline=["!sample_look","远然|底下的水滴在我鞋尖上。","王杰|还得一会儿。给你夹在硬纸板里？","!sample_back"]
		"studio":
			if r.get("photo_for")=="glass" and not r.has("photo_pasted"):
				g.timeline=["!sample_frame","!sample_paste"] if r.has("photo_tabs") else g.story.photo_steps.duplicate(true)
			elif r.has("photo_given"):return
			elif r.has("photo_keep"):g.timeline.push_front("陈小满|那张先夹在绳子上吧。下回我来拿。")
			elif r.has("photo_roll"):g.timeline.push_front("王杰|我给你把片号记下了。什么时候想洗了，过来就是。")
		"september":
			if r.get("photo_for")=="glass":g.timeline.append("王杰|下午我爸不在，我妹站门口揽客。问人家要照多大，她说，一斤的还是半斤的？")
			if r.has("peach_jar") and not r.has("jar_seen"):g.timeline.append("王杰|小满给咱留的罐头瓶在镜子底下。上回你照出水纹了？教教我。")
			elif not r.has("jar_seen"):g.timeline.append("田昊|你也能演。镜子底下有个玻璃瓶，拿手电往底下一抵。")
		"photo_timer":
			if r.get("photo_spoken",false):
				# Her words are the same. This time a real shutter answers them.
				var clicked=g.scenario.anchor(g.timeline,"real_shutter")
				var prints=g.scenario.anchor(g.timeline,"second_copy")
				if clicked>=0:g.timeline[clicked]="陈小满|……这声咔嚓，是相机自己响的？"
				if prints>=0:g.timeline[prints]="陈小满|那给我洗两张。"
		"camera":
			if not r.has("photo_spoken") and r.has("photo_given") and r.photo_roll[r.photo_given].pose[0]:
				g.timeline.push_front("陈小满|空了咱俩也去照一张。跟那俩山药蛋一样。肩膀挨着肩膀。")

func peek(g,from,at,fov):
	if pose.is_empty():pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	Roll.show(g,from,at,fov)

func back(g):
	if not pose.is_empty():Roll.pose_back(g,pose)
	if land.shoulders>=.0:
		g.read["photo_spoken"]=true
		land.shoulders=-1.
		Roll.sit(g,g.read.get("photo_pose",Roll.START))
	land.white.light_energy=.0

func event(g,id):
	match id:
		"day":
			g.north.leave(g)
			arrive(g)
			g.pending="studio"
			g.timeline=g.story.photo_first.duplicate(true)
			recall(g,"photo_first")
		"shoot":
			camera.begin(g)
			return true
		"friends":
			land.shoulders=.0
			land.pair()
			peek(g,Vector3(-1.048,1.124,-1.677),Vector3(-1.048,.978,-2.854),29.4)
		"closer":
			land.shoulders=.001
			g.snd.fx("paper",-24.,.87)
		"paste":
			paste.begin(g)
			return true
		"bath":
			wet.begin(g)
			return true
		"look":
			peek(g,Vector3(4.693,1.59,-2.566),Site.RACK,46.)
			land.white.light_energy=1.927
		"door","glass":
			back(g)
			g.read["photo_for"]=id
			g.read["photo_given"]=g.read.photo_keep
			g.read["photo_at"]=2
			land.hero=id=="door"
			land.hang(g)
		"frame":
			peek(g,Vector3(.262,1.715,-.289),Vector3(1.376,1.791,-.556),47.)
		"back":back(g)
		"leave":
			back(g)
			if g.ui.home.active and (not g.read.has("photo_given") or g.read.has("peach_out")):
				g.pending="studio"
				g.saves.save(g)
				g.ui.home.open(g,true)
				return true
			g.timeline=["!syrup_arrive"]
	return false
