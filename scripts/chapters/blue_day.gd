extends RefCounted
# Step across the threshold any time before boarding. These interactions
# all finish where the player stood. No dialogue here ever moves the clock.
const Blue=preload("res://scripts/world/blue_room.gd")
const O=Blue.ORIGIN
const TARGETS={
	"tile_bowl":[O+Blue.POT+Vector3.UP*.119,"揭开锅盖，蒸碗鸡蛋羹","",2.076],
	"tile_crock":[O+Blue.PAN+Vector3.UP*.648,"往大缸里吹口气","",2.011],
	"tile_fan":[O+Blue.CAGE,"按一下电扇","",1.966],
	"tile_seeds":[O+Vector3(2.716,.813,-2.461),"揭一片粘在报纸上的籽","",1.833],
	"tile_jar":[O+Vector3(-2.666,1.857,-4.437),"念瓶子上的小字","",1.991],
	"tile_clock":[O+Vector3(.749,1.663,-4.55),"看看奶奶画圈的日子","",1.851],
	"tile_tv":[O+Vector3(2.309,.965,-4.08),"试着按一下换台键","",1.878],
	"tile_bed":[O+Vector3(4.12,.868,-3.48),"在凉席上摁个手印","",2.164],
	"tile_noodles":[O+Vector3(-2.091,.535,-.636),"摇一摇纸箱","",1.872],
	"tile_elbow":[O+Vector3(4.948,2.233,-.661),"抬头，透过炉筒子看一眼","",2.216],
	"tile_hat":[O+Vector3(-4.836,1.722,-1.92),"看帽檐儿里面","",2.047]}
const LINES={
	"tile_bowl":["奶奶|就剩一个鸡蛋。你俩吃不吃？","远然|够了。兑点儿水，能蒸这么满。","陈小满|你小时候就爱拿手比这么大？","!tile_stir"],
	"tile_crock":["陈小满|你家缸底下怎么还有两扇窗户。","远然|你往中间吹，底下有东西。","!tile_breath"],
	"tile_fan":["!tile_air","陈小满|啊——啊——啊——","远然|你头一回来我家，能不能别对着我家电扇唱了。","陈小满|我在听这个颤音。你家这台慢。"],
	"tile_seeds":["!tile_paper","陈小满|我撕坏了。","远然|哪儿？","陈小满|南瓜籽儿倒是好好的。底下这个找人的，把他电话撕走两位。","远然|你把籽儿翻过来。","陈小满|……三，八。快给我拿支笔。","!tile_walk"],
	"tile_jar":["!tile_red","陈小满|这是豇豆，这是豆角……这也是豆角。","远然|前头俩写的谁种的，第三个是我奶奶写的。","陈小满|「拿走」。","远然|装不下就给我妈打电话，回去提两罐。","陈小满|我拎得动。","奶奶|那你给我捎个信儿，叫她下礼拜过来。回回来屋里就剩个空架子，人也留不住。","!tile_walk"],
	"tile_clock":["陈小满|十七这天，你们家有事儿？","远然|我奶奶每个月都圈十七。","奶奶|镇上赶集。","远然|可赶集是阴历啊。","奶奶|圈对了你还给我往回打电话？"],
	"tile_tv":["!tile_knob","陈小满|电视也带锁？","远然|这不是锁，我爸塞的纸。下面那个键老往里掉。","陈小满|那换台呢？","远然|按上头那个。","陈小满|想看刚才那个怎么办？","远然|再按二十七回。"],
	"tile_bed":["陈小满|给你看，我手心这个格子。","远然|中午要是趴着睡，下午一整个第一节课脸上都是。","陈小满|我趴着睡还有一行字。","远然|什么字？","陈小满|语文。脸上是反的，同桌照着抄一遍才认出来。"],
	"tile_noodles":["!tile_rattle","陈小满|有一袋儿没动过，剩下的怎么全是渣？","远然|我俩小时候，在袋上开个小口，蘸着料吃。大的我妹舍不得咬。","陈小满|她把大的吃了，剩下渣？","远然|她拿去坐车。那时候我家车窗关不严，一到大路上她就得眯着眼吃。","妹妹|……哥，我听着呢。","妹妹|是你一上车就晕。我在你边上敢吧唧嘴么？"],
	"tile_elbow":["远然|天刚一暖和，奶奶就拿白纸把被子盖住。","陈小满|怕落灰？","远然|拆下来四截。我爸双手扶着，我在底下接。","陈小满|你有那么高？","远然|接灰。我把白纸两边往里折。","陈小满|明年你还接不接？","远然|明年我就能扶上头那截了。","陈小满|那你手上这一截呢？","远然|我拿它看的第一眼，是我爸的一双手套。两只都是左手。","!tile_scope"],
	"tile_hat":["陈小满|帽子里还藏了个字。","远然|你瞅瞅，毛笔写的。","陈小满|平。","远然|我爸说他下地第一天，回来头上顶着个大两圈的。","陈小满|他戴错了？","远然|村里还有个万平。两个人都说自己没戴错，一块儿晒了一天。"]}
var game=preload("res://scripts/play/custard.gd").new()
var spring=preload("res://scripts/play/cold_pipe.gd").new()
var pose=[]

func offer(g,ids):
	if not g.north.land.unlocked or not Blue.inside(g.player.position):return
	for key in TARGETS:
		if key in ["tile_fan","tile_elbow"] or not g.read.has(key):ids.append(key)

func event(g,id):
	match id:
		"scope":
			spring.begin(g)
			return true
		"answer":
			spring.Knock.repeat(g.snd,g.read.get("pipe_taps",[]),true)
		"stir","breath":
			game.begin(g,id)
			return true
		"air":
			g.read["tile_speed"]=(g.read.get("tile_speed",0)+1)%3
			g.snd.fx("tinlid",-18.,.793)
		"knob":g.snd.fx("tinlid",-24.,1.336)
		"rattle":g.snd.fx("paper",-13.,.726)
		"paper","red":
			pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
			g.girl.hide()
			if id=="paper":g.hold_view(O+Vector3(2.753,1.357,-2.044)-Vector3.UP*1.58,TARGETS.tile_seeds[0],42.)
			else:g.hold_view(O+Vector3(-2.453,1.67,-3.537)-Vector3.UP*1.58,TARGETS.tile_jar[0],43.)
		"walk":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.girl.visible=pose[3]
			g.focusing=false
			pose.clear()
	return false

# She is pressing noodles next door when the gate opens. Any of
# four indoor exchanges or a request for melon seeds brings her
# across the back yard. A late phone call has to acknowledge that.
func come_in(g):
	if g.phase=="homebus" or g.read.has("tile_flour"):return
	g.read["tile_flour"]=true
	var first="奶奶|没拿稳，手上这点面全给你抹头上了。"
	var second="陈小满|奶奶，您快洗手。我给您接着。"
	if g.read.has("video_call"):
		first="奶奶|是小满吧。听筒那头听着还小呢，怎么比我还高？"
		second="陈小满|刚才那会儿我蹲着接的。"
	g.timeline=["远然|后门响了一下。奶奶端着一笸箩面条，两边胳膊全白了。",first,second]+g.timeline

func recall(g,id):
	var r=g.read
	var first=r.get("tile_first","")
	match id:
		"video_call":
			if r.has("tile_flour") or g.phase=="homebus":
				g.timeline[1]="奶奶|是我。我又过来压了一回面。小满还在边上没？"
				g.timeline[g.scenario.anchor(g.timeline,"know_name")]="远然|刚才都没顾上问，您咋知道她叫啥？"
				g.timeline[4]="奶奶|小满啊，他没告诉你吧。我给你说个事。"
		"tile_fan":
			match r.get("tile_speed",-1):
				0:g.timeline=["!tile_air","陈小满|调到一。你先唱，我等它摇过来。"]
				1:g.timeline=["!tile_air","陈小满|二挡，和我姥姥家的一个调。"]
				2:g.timeline=["!tile_air","远然|停了。","陈小满|等会儿，你把头偏过去一点儿。","远然|她看着我。","陈小满|我想看它最后冲着谁停。"]
		"tile_elbow":
			if r.has("pipe_pose") or r.has("pipe_draft"):g.timeline=["远然|这一截，我还没看完。","!tile_scope"]
			elif r.has("pipe_kept"):g.timeline=["!tile_scope"]
		"tile_seeds":
			if r.get("tile_speed",0)>0:g.timeline.insert(1,"远然|我得拿胳膊肘压着，电扇往这儿一转，整版的新闻都要跑。")
		"tile_bowl":
			if r.has("patch_light") and r.patch_light:
				g.timeline.insert(1,"陈小满|你们家那只鸡蛋，有一个黑点儿。")
				g.timeline.insert(2,"奶奶|哎呀，连这个也跟你说了？那一冬天他都跟我要带眼睛的。")
			elif r.has("patch_crate"):
				g.timeline.insert(1,"陈小满|奶奶，这个是从哪儿拿的？")
				g.timeline.insert(2,"奶奶|跟后院儿换的。放心，狗窝里那个谁也没动。")
		"patch_crate":
			if first!="":g.timeline.insert(7,"陈小满|我刚吃的时候你怎么不说！")
		"town_vat":
			if r.has("tile_coin"):
				g.timeline.push_front("陈小满|这家底下连一个钢镚儿都没有。")
				g.timeline.push_front("陈小满|这么大的缸。你等我看一眼。")
		"husk_sheet":
			if r.has("tile_seeds"):g.timeline.append("陈小满|还好，最后两位是三八。我差一点儿就替人家把这张带回县里了。")
		"husk_pipe":
			if r.has("pipe_kept"):
				if not r.pipe_taps.is_empty():g.timeline+=["!tile_answer","远然|她朝拐弯儿那截敲。敲到停下来的地方，又等了那么一下。","远然|你跟谁学的？","陈小满|刚才你坐在台阶上，手还在膝盖上点呢。"]
				else:g.timeline+=["陈小满|刚才你看见的，是不是也就这么大？","远然|她两根指头从筒口移过来，在我眼眶上轻轻比了一下。"]
			if r.has("tile_elbow"):g.timeline.insert(1,"远然|旧的炉筒子拆成四截，放在棚里。屋里那根是后来换的。")
		"husk_crate":
			if r.get("tile_coin","")=="white":g.timeline.push_front("陈小满|零钱别往车窗缝里塞。我看见你干什么了。")
		"sendoff":
			if not spring.Reply.find_shot(r,"wheel").is_empty():g.timeline.insert(1,"陈小满|我妈下中班回来，有时候跟你妈一样，也给我留个煎蛋。")
			if first=="rim":g.timeline.insert(1,"陈小满|我妈问过几回，你们家蛋羹上那些小洞到底怎么蒸的。我给她搅了半小时，胳膊都快掉了。")
			elif first=="middle":g.timeline.insert(1,"陈小满|昨天我给我妈蒸了碗鸡蛋，偷吃了中间那一勺。她看见了，就说我最近胃口好。")
	if id in ["tile_bowl","tile_jar","tile_clock","tile_elbow"]:come_in(g)
