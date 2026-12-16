extends RefCounted
# Access is by the red gate only. Stepping out of this yard does not
# advance the afternoon, open the wooden lock or spend a piece of film.
const Yard=preload("res://scripts/world/mill_yard.gd")
const P=Yard.ORIGIN
const TARGETS={
	"mill_press":[P+Yard.HANDLE+Vector3(-.116,.013,.247),"接一下摇把","",2.217],
	"mill_pool":[P+Yard.WATER,"水盆里什么东西动了","",2.115],
	"mill_bar":[P+Vector3(5.489,1.428,-11.844),"辘轳上缠了几圈","",2.383],
	"mill_feed":[P+Vector3(6.754,.27,-5.985),"撮几粒米","",2.146],
	"mill_straw":[P+Yard.NEST,"草窝里还热着","",2.139],
	"mill_halter":[P+Vector3(5.745,1.37,-4.191),"马嚼子还在","",2.136],
	"mill_squash":[P+Vector3(3.337,.741,-11.068),"把瓜翻个身","",2.083],
	"mill_tag":[P+Vector3(8.263,1.675,-11.73),"竹竿上的木牌","",2.025],
	"mill_towel":[P+Vector3(9.27,1.448,-4.276),"找块干毛巾","",2.311],
	"mill_cup":[P+Vector3(9.464,.896,-6.286),"盛半缸子凉白开","",1.911],
	"mill_flour":[P+Vector3(9.476,.843,-8.394),"面板上的手印","",1.859]}
const LINES={
	"mill_press":["远然|我伸手就去拧桌底下的螺丝。","陈小满|你拆它干嘛？","远然|以前给我安在小板凳上，我坐地上摇。","陈小满|你站着够得着不？","远然|……你接好了。","!mill_wind",
		"陈小满|散了一桌子短的，归谁？",["给我妹。她专等这点儿。","给我吧。你别松手。","mill_kid","mill_two"]],
	"mill_kid":["!mill_kid","妹妹|你才专等这点儿呢。","远然|我跟前一只手，攥了最后那把，跑了。","陈小满|她说不吃，怎么又拿走了？","远然|攒着。一会儿她煮一小锅，头一碗端给我。","妹妹|窗户底下说话，屋里可听得清清楚楚。"],
	"mill_two":["!mill_two","陈小满|松不了，你捏着我袖子。","远然|啊。","陈小满|我数三下咱俩一块儿放。","远然|一。","陈小满|二。","远然|我的手背上落了两滴水。她刚洗的手。","陈小满|……三。"],
	"mill_pool":["陈小满|你拿勺子搅什么呢？","远然|有个逗号，倒着游。","陈小满|你挡着点儿亮，给我看看。","!mill_skim",
		"陈小满|两根须子，比身子都长。","远然|我的手好酸。",["小满，手借我垫一下。","别动，我去喊我妹。","mill_hold","mill_run"]],
	"mill_hold":["!mill_hold","远然|她把手伸过来，手心朝上。我慢慢儿把手腕搁上去。","陈小满|你金镯子呢？","远然|嗯？","陈小满|我姥姥看手相，都得先管人要个金镯子。","远然|我拿勺柄在她腕子上绕了一圈。","陈小满|……行。算你给了。"],
	"mill_run":["!mill_run","妹妹|哪儿？","陈小满|在你哥说的那个豁豁底下。","远然|她俩挤在盆边，我给她们挡着太阳。","妹妹|哥。","远然|嗯。","妹妹|你背上那个蓝线头，我给你拽了啊。","陈小满|哎别！","远然|那件短袖的下摆，一直散到我进县城。"],
	"mill_bar":["远然|十圈。","陈小满|我数的九圈。","远然|水管子从井里牵出来以后，辘轳就不使了。我站这儿数过一暑假。","陈小满|那根绳子呢？","远然|我又数了一遍。确实是九圈。","陈小满|还一圈拴毛巾了吧。"],
	"mill_feed":["!mill_feed","远然|咕咕咕咕。","陈小满|你小时候也是这么叫它？","远然|我哪敢呀。","陈小满|怕它啄你？","远然|我爸听见我学它，就过来把我拎到鸡窝里头，说你俩睡一块儿。","陈小满|你别动。小的找你来了。","!mill_stand"],
	"mill_straw":["远然|鸡把自己的蛋吃了。有一回我跟我奶奶说，肯定是它饿了。","陈小满|那你喂过它没有？","远然|喂了两粒。我还给它抱走一个，搁棉被底下，想替它孵。","陈小满|哪床被子？","远然|棉花露在外头，蓝底儿的，缝了一朵歪歪扭扭的小红花。"],
	"mill_halter":["远然|那会儿这一长溜都是马圈。","陈小满|你还会骑马？","远然|见过一回尾巴。","陈小满|尾巴？","远然|我妈捂着我的眼睛。我从她小指头底下，看见尾巴这么一扫。","陈小满|我头一回看电影也只看见这么宽。","远然|你妈也捂你？","陈小满|我自己捂的。手早都酸了，前排一个哥哥说，别怕，片子放完了。"],
	"mill_squash":["陈小满|翻过来瞅瞅。","远然|瓜底下一小片白的。","陈小满|长好了给它翻个个儿。下回再来，俩面儿都能晒黄。","远然|我给它挪了个地方。底下压着一只扁得不能再扁的铅笔盒。","陈小满|上头写的谁？","远然|……好像我爸。"],
	"mill_tag":["远然|楼下，远家，东屋。","陈小满|楼下是哪儿？","远然|从前村里只有他家盖二层。他大哥住楼上，他住楼下。","陈小满|那后来呢？","远然|楼下搬到县城，住五层。","陈小满|面也给他留着呀。","远然|楼上说他晚上回来。"],
	"mill_towel":["陈小满|你管这叫干的？","远然|一拧，水顺我胳膊肘往下淌。","陈小满|那根绳子上搭了三块。","远然|红的肯定干了。","陈小满|你找块儿干的，怎么还得拿脸一块一块试？"],
	"mill_cup":["陈小满|一人半缸子。","远然|怎么又是这个。","陈小满|缺了一小块儿。","远然|我那年拿它扣蚂蚱。倒过来使劲拍，磕的。","陈小满|那你喝这边。","远然|她把缺口转到自己那边，嘴挨着把手，一口一口抿。"],
	"mill_flour":["陈小满|按一下。","远然|白的地方，五根手指头黑乎乎的。","陈小满|你小指这么短啊。","远然|比你长吧。","陈小满|手给我。","远然|她没有伸手比。在我指头上沾了点面粉，给印子补了一截。"]}

var pose=[]
var game=preload("res://scripts/play/kitchen_yard.gd").new()

static func valid(r):
	var count=r.get("mill_sets",0)
	if typeof(count) not in [TYPE_INT,TYPE_FLOAT] or count<0 or count>3 or int(count)!=count:return false
	if r.get("mill_share","") not in ["","kid","two"] or r.get("mill_seen","") not in ["","hold","run"]:return false
	if r.has("mill_share") and (count!=3 or not r.has("mill_press")):return false
	if r.has("mill_seen") and not r.has("mill_pool"):return false
	if r.has("mill_fed") and not r.mill_fed is bool:return false
	for id in TARGETS:
		if r.has(id) and not r[id] is bool:return false
	return not r.has("mill_fold") or r.mill_fold is bool

func offer(g,ids):
	if g.late_summer.land.active or not g.read.has("wrong_address"):return
	for id in TARGETS:
		if id=="mill_feed" or not g.read.has(id):ids.append(id)

func visible_from(g,id):
	if id in TARGETS:return Yard.inside(g.player.position)
	return not Yard.inside(g.player.position)

func event(g,id):
	match id:
		"unlock":
			g.north.land.mill.requested=true
			g.snd.fx("door",-19.,1.19,P+Yard.GATE)
		"wind","skim":
			game.begin(g,id)
			return true
		"kid","two":g.read["mill_share"]=id
		"hold","run":g.read["mill_seen"]=id
		"feed":
			pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
			g.girl.hide()
			g.hold_view(P+Vector3(4.29,.779,-7.607)-Vector3.UP*1.58,P+Vector3(5.408,.268,-5.829),41.)
			g.north.land.mill.fed=10.
			g.snd.fx("paper",-16.,1.245)
		"stand":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.girl.visible=pose[3]
			pose.clear()
			g.focusing=false
	return false

func recall(g,id):
	var r=g.read
	var share=r.get("mill_share","")
	var seen=r.get("mill_seen","")
	match id:
		"wrong_address":
			if g.north.land.unlocked:
				g.timeline=["远然|奶奶？","陈小满|我还当你真记错门了。","远然|有一回我在这头喊，隔着条巷子，奶奶在那头应我。","陈小满|你在家，我也在家。","!mill_unlock","远然|门闩没插。吱呀一声，两扇都往里让了。"]
			if r.has("yard_number"):
				var k=g.timeline.find("!mill_unlock")
				g.timeline=g.timeline.slice(0,k)+["陈小满|十三。上头还有个小蓝牌牌。","远然|过年我还问我爷爷，对门怎么老锁着。","奶奶|今儿楼下要回来！","远然|我抬头看了眼二楼。楼上楼下都没见人。"]+g.timeline.slice(k)
		"mill_tag":
			if r.has("yard_number"):g.timeline.append("陈小满|原来你奶奶是在替他收面。人还没回来，先把门打开了。")
		"mill_press":
			if r.get("mill_sets",0)>0:g.timeline=g.timeline.slice(g.timeline.find("!mill_wind"))
			elif r.has("tile_flour") or g.phase=="homebus":
				g.timeline.push_front("陈小满|奶奶压的面都端走了。你还想吃啊？")
			elif r.has("video_call"):g.timeline.push_front("奶奶|这把你俩压，我接着打个电话。")
		"mill_feed":
			if r.has("mill_fed"):g.timeline=["!mill_feed","陈小满|咕咕咕咕。","远然|它还真听你的。","!mill_stand"]
			r["mill_fed"]=true
		"mill_towel":
			if r.has("mill_bar"):g.timeline.append("陈小满|对了。这绳子刚好够绕一圈。")
		"mill_straw":
			if r.has("patch_crate"):g.timeline.append("陈小满|白白那床啊！现在还在黄黄的窝里呢。")
		"patch_crate":
			if r.has("mill_straw"):g.timeline.append("陈小满|黄黄，那朵小红花呢？让我看看。")
		"mill_cup":
			if seen!="":g.timeline.insert(1,"远然|我迎着亮瞅了半天。")
		"village":
			if share!="":
				for k in g.timeline.size():
					if g.timeline[k] is String and g.timeline[k].begins_with("远然|奶奶在隔壁压面"):
						g.timeline[k]="远然|她还在隔壁收拾。电话机从窗户牵出来，搁在板凳上。"
		"video_call":
			if share!="" and not r.has("tile_flour") and g.phase!="homebus":
				g.timeline[1]="奶奶|小满还在边上吗？那三把面我都给你俩收好了。"
				g.timeline[g.scenario.anchor(g.timeline,"know_name")]="远然|奶奶，刚才光让您看着摇了，都没顾得上问，您咋知道她叫啥？"
		"tile_bowl":
			if share=="kid":g.timeline.insert(g.timeline.find("!tile_stir"),"妹妹|鸡蛋给他俩吃。我那点儿短面头，给我留着。")
			if share=="two":g.timeline.insert(g.timeline.find("!tile_stir"),"陈小满|我得站远点儿，我这边袖子一会儿沾面，一会儿沾鸡蛋。")
		"tile_noodles":
			if share=="kid":g.timeline.append("妹妹|以后咱俩换换。你吃渣，我吃长的。今儿那碗给你留着。")
		"husk_step":
			if seen=="run":g.timeline.append("陈小满|你过来，我把线头打个结。就这么弯着腰，别直起来。")
		"sendoff":
			if seen=="hold":g.timeline.insert(1,"陈小满|我那镯子，到现在你也没给我补上。")
		"lastglass":
			var k=g.timeline.find("!answer_group")
			if k>=0 and share=="two":g.timeline.insert(k,"远然|我伸手去收柜子顶上的面板。没人喊三，我还在底下托了好一会儿。")
			elif k>=0 and share=="kid":g.timeline.insert(k,"远然|我妹来电话问，要长的还是短的。她说短的得自己切，压面机早就搬走了。")
