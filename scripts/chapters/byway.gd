extends RefCounted
# The family cut has its own dialogue and book. It shares the real spaces,
# hand work and later memories with the school story.
var spoon=preload("res://scripts/play/kitchen_beat.gd").new()
const LINES={
	"lane_ring":["!eve_press","奶奶|拿报纸隔一下。好了，别管那个角儿了。","远然|玻璃上留下半行体育新闻。倒着念，咱们赢了。","!eve_ring","妹妹|哥，哥！三声就停，姑姑打来的！","!eve_free"],
	"lane_line":["!eve_lift","远然|姑？","姑姑|你等下。","远然|听筒里有个女的冲她喊，去打水吗？","姑姑|去！给我留着桶啊！","姑姑|你们吃上没？","远然|还得等。奶奶又在剁馅。","姑姑|我就知道。咣咣咣，停两下，再咣一下。","远然|这也听得见？","姑姑|没听见。小时候挨着厨房睡，床头上那块玻璃，跟着一块儿响。","姑姑|你奶奶忙吧？我也没啥事。",
		["我把电话送过去。","姑，你先别挂。","lane_ladle","lane_knock"]],
	"lane_ladle":["!lane_give","远然|线刚好够拉到门口。我奶奶两手都是面，我就替她举着。","奶奶|回不来就好好吃饭。","姑姑|妈，宿舍刚才包饺子，我捏不出你那个边儿了。","奶奶|大拇指压住，食指往回，轻轻带那么一下。","远然|我奶奶对着空气，捏了一排饺子。","姑姑|慢点儿。再来一遍。","!eve_fire","!lane_song"],
	"lane_knock":["!lane_wait","远然|我把听筒搁在糖盘边上。妹妹悄悄递了根筷子过来。","!lane_tap","姑姑|等会儿，我把电话搬灶跟前去。","远然|听筒里一阵乱响。有人剁馅，有人往盆里摔面团，还有人问那桶水到底打不打。","姑姑|离得近不近？","远然|跟在一间屋似的。","!eve_fire","!lane_song"],
	"lane_open":["!eve_coals","奶奶|给我扶着门。你姑说一会儿电视上有她。","远然|她哪有工夫上电视。","奶奶|我把眼镜都找好了。","!yard_dark"],
	"lane_supper":["爷爷|低下头，柜子上那几颗珠珠一碰就掉。","!lane_time","奶奶|窗花翘边了。给我拿双筷子。","远然|她爬上炕，拿筷子头又蘸了一点儿凉糨糊。","远然|我手举着报纸，站在底下。下一回放假，那张报纸还在原来的地方。","!july_day","!north_summer"],
	"lane_end":["陈小满|奶奶还在那儿吗？","远然|刚才让站牌挡了一下。","陈小满|你往我这边靠。","远然|小满把半边窗帘扽开。那一小块地方，连树都退到后头去了。","陈小满|我妈每次都让我先走。走到拐角，我站住数五下，再跑回去。","远然|她走了没？","陈小满|嗯。走到我跟前来了。","远然|售票员过来，把我的腿往里推了推。","售票员|脚底下有东西，回家别忘了拿啊。","!lane_put"]}
const ENTRIES=["northyard","snowcut","nightline","firelight","yardmeal","midnight","village","apricot","hill","oldfair","longstreet","beanmorning","waterlane","backhill","homebus","halfstorey","moonoven","studio","peachyard","dorm"]
const CHAPTER={"eve_hung":"lane_ring","nightline":"lane_line","firelight":"lane_open","midnight":"lane_supper"}

static func round_trip():
	var trip=ENTRIES.duplicate()
	trip.erase("halfstorey")
	trip.erase("moonoven")
	trip.erase("studio")
	trip.erase("peachyard")
	trip.erase("dorm")
	return trip

const Words=preload("res://scripts/chapters/word_from_home.gd")

static func valid(r):
	if not Words.valid(r):return false
	if not preload("res://scripts/play/kitchen_beat.gd").valid(r):return false
	if r.get("lane_reply","give") not in ["give","wait"]:return false
	var visits=r.get("lane_visits",[])
	if not visits is Array or visits.size()>ENTRIES.size():return false
	for item in visits:
		if item not in ENTRIES:return false
	return r.get("lane_round",false) is bool

func recall(g,id):
	var r=g.read
	if CHAPTER.has(id):g.timeline=g.story[CHAPTER[id]].duplicate(true)
	match id:
		"nightline":
			if r.has("eve_envelope"):
				g.timeline.insert(5,"远然|压岁钱我拿到了。怎么还邮了两张车票？")
				g.timeline.insert(6,"姑姑|订上了，假没批够。我寻思着，怎么也算我往家里走了一趟。")
		"same_bus":
			if r.has("lane_reply"):
				g.timeline.insert(3,"奶奶|找你还书的丫头也来？")
				g.timeline.insert(4,"远然|嗯。你别老这么叫人家。陈小满。")
			r.erase("north_shift")
		"summer_text":
			if r.has("lane_reply"):
				g.timeline.insert(g.timeline.size()-1,"远然|你怎么知道咱们那趟车的点儿？")
				g.timeline.insert(g.timeline.size()-1,"陈小满|那天我找你还书，跟你奶奶在电话里聊了半小时。她说你们家门口一下车就是河。")
		"video_call":
			if r.has("lane_reply"):g.timeline[g.scenario.anchor(g.timeline,"know_name")]="远然|您还记得她呀？"
		"yesterday":
			if r.has("lane_reply") and not r.has("north_shift"):
				g.timeline[-1]="陈小满|我把你奶奶的电话背得比我家的都熟。上回还说还书呢，再打该编什么了？"
		"patch_tins":
			if not r.get("lane_beats",[]).is_empty():
				var cut=g.timeline.find("!patch_double")
				g.timeline=g.timeline.slice(0,cut)+["!lane_copy","陈小满|那刚才那几下呢？","远然|那是我姑。她的意思是，给我留一碗。"]+g.timeline.slice(cut)
			elif r.has("lane_beats"):
				g.timeline.insert(g.timeline.find("!patch_double"),"远然|有时候都不敲，就听。我姑过年打回来，跟我们家一块儿听了半宿。")
		"husk_dial":
			if not r.get("lane_beats",[]).is_empty():g.timeline+=["!lane_copy","陈小满|留着呢。","远然|什么？","陈小满|你那碗。"] if r.has("patch_note") else ["!lane_copy","远然|我跟她学起过年那天，我姑拿筷子敲饭盒的声音。"]
		"husk_grate":
			if r.get("lane_reply","")=="give":
				g.timeline.insert(g.timeline.size()-1,"远然|正月里我姑邮回来一张照片。饭盒里一排饺子，边上摆着她自己的大拇指。")
		"homebus":
			var i=g.timeline.find("!sample_day")
			if i>=0:g.timeline=g.timeline.slice(0,i)+g.story.lane_end.duplicate(true)
			if r.has("husk_crate"):g.timeline.insert(g.timeline.size()-1,"远然|杏筐底下叠了几层报纸。最上头一张，体育新闻缺了半行。")
			if r.has("field_half"):g.timeline.insert(g.timeline.size()-1,"远然|我摸了摸衣袋，想找半张包过土豆的纸。摸到一手铅笔灰。" if r.has("husk_to") else "远然|腿上还有点儿烫。像刚把烤土豆塞进衣兜里。")
			if r.get("town_reply","")=="call":g.timeline.insert(g.timeline.size()-1,"陈小满|远然。不用拿。你喊了我一路了，也让我喊你一声。")
			elif r.get("town_reply","")=="pin":g.timeline.insert(g.timeline.size()-1,"远然|小满把我的手翻过来，凑到亮的地方又看了一眼。")
		"midnight":
			if r.has("yard_supper"):g.timeline.insert(2,"远然|我姑上电视那一小会儿，我奶奶把眼镜摘了。说镜片上全是雾。")
			if r.has("yard_stew"):g.timeline.insert(2,"奶奶|明早拿剩的泡馍。给你姑留的那只碗，擦净了再搁回柜子去。")

func event(g,id):
	match id:
		"give","wait":
			g.read["lane_reply"]=id
			g.read.erase("lane_beats")
			g.read.erase("lane_duet")
		"tap":
			spoon.begin(g)
			return true
		"copy":spoon.Foley.repeat(g.snd,g.read.lane_beats)
		"song":g.eve.broadcast(["县 有 线 台","春 节 晚 会","稍 后 播 出"])
		"time":
			g.pending="village"
			g.eve.pose.clear()
			g.focusing=false
			if g.read.get("lane_reply","")=="wait":g.timeline.push_front("妹妹|哥，吃完啦？那根筷子还在电话边上呢。")
		"put":
			g.read["lane_round"]=true
			g.saves.save(g)
			g.ui.home.open(g,true)
			return true
	return false
