extends RefCounted
# A second walk across the same bridge. The bus is the only exit. The
# driver waits, regardless of what the player has done with the afternoon.
const Table=preload("res://scripts/world/after_sun.gd")
const P=preload("res://scripts/world/bean_walk.gd").P
const TARGETS={
	"homebus":[P+Vector3(-2.713,2.14,14.586),"坐上回县城的班车","过桥，找车前的黄字。长凳上有行李，翻翻还能回镇上、过会或去后山。",3.218],
	"husk_seeds":[P+Table.CENTRE,"和小满抠葵花籽","",1.879],
	"husk_pipe":[P+Vector3(-3.373,.408,-7.951),"听听卸下来的烟囱","",2.108],
	"husk_grate":[P+Table.HEARTH,"挨着炉子闻一闻","",1.844],
	"husk_sheet":[P+Table.SILL,"读一读报纸上的字","",2.352],
	"husk_dial":[P+Vector3(-7.118,.652,-8.285),"拨一下奶奶家的电话","",2.171],
	"husk_heads":[P+Vector3(-9.827,1.561,-4.407),"看看向日葵转过来没有","",2.377],
	"husk_step":[P+Vector3(-2.387,.136,-5.408),"在门口站一会儿","",2.391],
	"husk_crate":[P+Table.SHUTTER,"这筐杏捎给谁","",2.189],
	"husk_ledge":[P+Vector3(-1.759,.974,3.041),"趴在栏杆上看水","",2.165]}
const LINES={
	"husk_seeds":["奶奶|棚底下挂了快一年。从外圈先抠。","陈小满|这张脸是谁画的？","远然|我妹。家里什么东西都逃不过她。","陈小满|给她也留一张。别照着报纸画，自己想。","!husk_game"],
	"husk_after":["陈小满|给我张纸，垫一下。还有铅笔。","远然|她拿铅笔横过去，在纸上轻轻一蹭。没籽的地方就空着。","陈小满|行了。就这一张。",
		["夹你画夹里吧，别蹭花了。","给我奶奶留个样儿。","husk_her","husk_home"]],
	"husk_her":["!husk_her","陈小满|我还想拿一把生的。","奶奶|那你把手摊开。","远然|奶奶把她的手当秤。左边一把，右边又添了两粒。","!husk_back","陈小满|左边种我家。右边种我姥姥家。","远然|不是搬了？","陈小满|搬呀。先拿罐头盒子种着。"],
	"husk_home":["!husk_home","奶奶|给我吧。放这儿。","远然|她把那张纸推到相框背后，抽出来一张黄得发脆的。","陈小满|你妹抠的？","奶奶|这个是他爸。小时候没这么大的盘子，他拿笊篱拓的。","!husk_back","远然|另一面是张请假条。我奶奶不让看。"],
	"husk_pipe":["!husk_knock","陈小满|黑的。","远然|你朝那头举起来，对着天。","陈小满|还是黑的。","远然|哦，你拿的是拐弯的那截。","陈小满|你蹲下。","远然|我一低头，小满的眼睛在圆圈里亮了一下。","陈小满|这回呢？","远然|你别眨。"],
	"husk_grate":["!husk_close","远然|三圈。最大的一圈揭掉是炒菜，第二圈坐水，最小的热八宝粥。","陈小满|那半个馍呢？","远然|我姑以前后半夜下班，到家能吃上口热的。","陈小满|她都多少年不回来啦。","远然|奶奶说她只要瞅见边上那块儿空着，就想往上放。","!husk_back"],
	"husk_sheet":["远然|南瓜籽都揭下来了，一根黄丝丝还把报纸粘在窗台上。","陈小满|今天有雨。","远然|哪儿？天好着呢。","陈小满|我念报纸。今天，本县多云有阵雨。","远然|我抬起窗台上那块砖。底下的日期是前年。"],
	"husk_dial":["!husk_ring","远然|她把零拨到头，跟着它往回走。","陈小满|以前我妈一出门，我就守在电话旁边。","远然|等她打回来？","陈小满|我往她单位打。拨盘一转到底，她正好走到楼梯口。","陈小满|十回不到，她就下楼了。","远然|你们住几楼？","陈小满|一楼。","远然|……","陈小满|她总得回来看我几趟。"],
	"husk_heads":["远然|日头都到墙后头了，怎么还往西边看。","陈小满|咱俩站在这儿，它当然不动。","远然|我往门边走。","陈小满|远然。","远然|嗯？","陈小满|我发现有个人，一喊他就转回来。","!north_turn"],
	"husk_step":["远然|每回坐车走，奶奶都送到这个门口。","陈小满|这儿看不见站牌啊。","远然|她说能看见。","陈小满|矮一点。再矮一点。","远然|我弯下腰，差不多是奶奶站着的高度。","陈小满|你看。","!husk_low","远然|从树枝底下，正能看见一小块车窗。","!husk_back"],
	"husk_crate":["!husk_peek","售票员|别提那个底。拿笸箩托着。","远然|姑姑让人捎的？","售票员|你奶奶给县里捎的。","陈小满|写的远万平。","远然|我爸。","售票员|那你俩自己捎吧。对了，她给了两份钱。","陈小满|还捎啥了？","售票员|这上头，让我给留两个挨着的座儿。","!husk_back"],
	"husk_ledge":["陈小满|你看桥底下。那一块一块的亮的。","远然|上庙会前这儿能蹲一排小孩。谁先从那块石头跳到这块，就先吃供桌上的水果。","陈小满|你吃到过么？","远然|大人把水果都切开分好了。","陈小满|你赢过没？","远然|没。"],
	"homebus":["!husk_board","售票员|谁把杏核搁座位上啦？","陈小满|这儿没人。","远然|小满坐到了过道这头。她把占座的书包拿开。","陈小满|让你坐里边。","远然|你坐着吧。","陈小满|你坐这儿，给你奶奶招手。","!husk_window","!husk_roll","!north_september"]}

var window=preload("res://scripts/play/second_row.gd").new()
var game=preload("res://scripts/play/seed_face.gd").new()
var pose=[]

func offer(g,ids):
	if g.phase!="homebus":return
	var here=g.player.position-P
	for key in TARGETS:
		if key=="homebus" or key in g.read:continue
		if key in ["husk_heads","husk_dial","husk_pipe","husk_grate","husk_seeds","husk_sheet"] and here.x> -2.76:continue
		if key=="husk_heads" and not g.read.has("sprouts"):continue
		if key=="husk_dial" and not g.read.has("video_call"):continue
		ids.append(key)

func recall(g,id):
	var r=g.read
	match id:
		"homebus":
			var extra=[]
			if r.has("husk_crate"):g.timeline[1]="售票员|那两个挨着的，第二排。杏先给我。"
			match r.get("grove_game"):
				"both":extra+=["陈小满|红的蓝的你收好。车我可停你家院里了啊。","远然|哪天有人擦黑板，我就有点担心我们家院子。"]
				"red":extra+=["陈小满|到家了，记着给门外那颗蓝的开门。"]
				"blue":extra+=["远然|我把手指头弯成一个圈，红的也进来了。"]
				"far":extra+=["陈小满|这俩还在井边上磨蹭啊。把我画的那辆车借给它俩。"]
			if r.has("husk_step"):extra+=["远然|我也把腰弯下去，手贴在玻璃上。门口，红衣裳底下露出一小截白边。是奶奶的围裙。"]
			if r.has("patch_knot"):extra+=["陈小满|再往下一点。白的。咱们俩拽的那一根。"]
			elif r.get("patch_note","")=="post":extra+=["陈小满|你妹的名字怎么写？趁车还没开，我再描一遍。"]
			if r.get("husk_to","")=="her":extra+=["远然|车开出去挺远了，她两只手还攥着。"]
			if r.has("town_cake"):extra+=["陈小满|你把月饼拿过去。刚才一过桥，五仁掉出来一颗。"]
			var cut=g.timeline.find("!husk_window")
			g.timeline=g.timeline.slice(0,cut)+extra+g.timeline.slice(cut)
		"husk_sheet":
			if r.get("husk_to","")=="her":g.timeline.push_front("陈小满|别拿错。写了小满的那包是生的。")
		"husk_heads":
			if r.has("patch_glory"):g.timeline.push_front("陈小满|牵牛花倒是早睡了。")
		"husk_step":
			if r.has("noon_bus"):g.timeline.push_front("陈小满|你看，我早说那是你奶奶家。")
		"husk_crate":
			if r.get("grove_share")=="sis":g.timeline.insert(3,"陈小满|有眼儿的那个我分开装了。领子上的三，你怎么跟你妹交代？")
			elif r.get("grove_share")=="ours":g.timeline.insert(3,"陈小满|你拿这头。哎，你手还是甜的。刚才洗没洗啊？")
			elif r.has("fruit"):g.timeline.insert(3,"陈小满|这个熟透了的，咱俩一人一半。核带给你妹妹。")
		"sendoff":
			if r.has("husk_wave"):
				var lines={"both":"陈小满|等会儿我自己能推得动。你就在那儿。两只手都给我空着啊。","me":"陈小满|哎，刚才抱箱子的时候还没看见。你一着急，手就攥紧了。","shut":"陈小满|要是看不清，你还擦个圆的。我在这边也擦一个。"}
				g.timeline.insert(g.timeline.find("!coach_roll"),lines[r.husk_wave])
		"lastglass":
			var at=g.timeline.find("!answer_group")
			if at>=0 and r.has("husk_to"):
				g.timeline.insert(at,"远然|她搬家那天两盆花没请我抬。照片里，黄桃罐头坐在她妈自行车的大梁上。" if r.husk_to=="her" else "远然|奶奶把相框擦得透亮。看得见玻璃底下叠了三张纸，打头的是我爸那只笊篱。")

func focus(g,at,look,fov):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.north.land.dog.visible]
	g.girl.hide()
	g.north.land.dog.hide()
	g.hold_view(P+at-Vector3.UP*1.58,P+look,fov)

func event(g,id):
	match id:
		"game":
			game.begin(g)
			return true
		"home","her":
			g.read["husk_to"]=id
			g.north.land.supper.restore(g.read)
			focus(g,Vector3(-5.732,1.413,-8.743),Vector3(-5.618,1.119,-9.471),48.)
		"ring":g.snd.fx("ringing",-17.,.908)
		"knock":g.snd.fx("ash_pipe",-16.,.819)
		"low":
			g.ui.date_time=.0
			focus(g,Vector3(-.209,1.244,-5.168),Vector3(-3.978,1.827,13.334),17.)
		"close":focus(g,Vector3(-3.961,1.282,-8.335),Table.HEARTH,47.)
		"peek":focus(g,Vector3(-1.781,1.246,12.922),Table.SHUTTER,54.)
		"back":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.girl.visible=pose[3]
			g.north.land.dog.visible=pose[4]
			g.focusing=false
			pose.clear()
		"board":
			g.ui.date_time=.0
			g.snd.fx("door",-15.,.82)
			window.board(g)
		"window","roll":
			window.start(g,id=="roll")
			return true
	return false
