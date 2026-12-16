extends RefCounted
# A stop between dinner and going to sleep. Both books stop here, but
# the voices on the phone and the day outside the window are different.
const Room=preload("res://scripts/world/new_year_table.gd")
const Sugar=preload("res://scripts/play/night_table.gd")
const LINE_VARIANTS={
	"tuck":["远然|睡着了，她还攥着那份%s。我把她胳膊往被窝里掖了掖。",Sugar.NAMES],
	"swap":["远然|我今年正月在讲台底下，还给你塞过一张%s的糖纸。",Sugar.NAMES],
	"save":["远然|过年我也给我姑留了个%s，一直在铁盒里。",Sugar.NAMES]}
const H=Room.H
const TARGETS={
	"midnight":[H+Vector3(-2.04,1.046,1.624),"挤一挤，在炕头睡下","沿电视柜走到炕边。夜里还能从福字门回院子。",1.82],
	"feast_out":[H+Vector3(2.302,1.281,-2.264),"再出去烤会儿手","",1.84],
	"feast_treat":[H+Room.TRAY+Vector3.UP*.078,"掀开八格糖盘","",1.936],
	"feast_bowl":[H+Room.PLATE+Vector3.UP*.042,"拿筷子试试哪只沉","",1.993],
	"feast_leave":[H+Vector3(1.493,.467,1.632),"门边的铝饭盒","",1.814],
	"feast_ring":[H+Vector3(.719,.924,-1.929),"把听筒轻轻搁回去","",1.811],
	"feast_glass":[H+Vector3(-.649,1.529,-2.309),"给窗花呵口气","",1.826],
	"feast_stool":[H+Vector3(-.364,.822,-.272),"揭开小碗上的搪瓷盖","",1.608],
	"feast_shell":[H+Vector3(-.324,.084,1.506),"往一堆拢拢瓜子皮","",1.767],
	"feast_news":[H+Vector3(-.061,1.047,1.642),"看看是几点的重播","",1.529],
	"feast_drink":[H+Vector3(-.949,.844,-.327),"举一下玻璃杯","",1.68],
	"feast_fire":[H+Vector3(-2.418,1.037,-1.478),"听听锅里还剩几个","",1.792]}
const LINES={
	"midnight":["爷爷|往你妹妹跟前挤挤。","远然|耳朵一挨着枕头，沙沙的。","妹妹|你别使劲，压岁钱叫你枕皱了。","!eve_later","!spring_day","李佳|远然，后黑板上还有张画。你去把它取下来吧。"],
	"feast_out":["远然|门口那三双棉鞋，从大到小排得整整齐齐。","妹妹|快出去，冷风钻我被子里了。","!yard_dark"],
	"feast_treat":["妹妹|你给我拿一个。","远然|你自己过来挑。","妹妹|我过来还剩一个，不够分了。","!feast_tin"],
	"feast_bowl":["奶奶|第三锅。这回你夹。","远然|哪一只里头有？","奶奶|捏的时候手里还攥着，一眨眼扔哪儿了，我也说不清。","妹妹|你拿筷子尖，碰它肚子。","!feast_try",
		"远然|我把那一枚捡出来，拿纸裹了两层。",["塞妹妹枕头底下。","爷爷，压岁钱。","feast_hide","feast_return"]],
	"feast_hide":["!feast_hide","妹妹|哥，你的枕头在那边。","远然|给你的。","妹妹|那我给你的怎么办。","远然|你给我啥了？","妹妹|你等会儿。我还没睡着呢。"],
	"feast_return":["!feast_return","爷爷|多少？","远然|你自己摸。","爷爷|那我再给你添一个。","远然|压岁钱还有往回找的？","爷爷|孙子给的第一回。一个花了，留哪个？"],
	"feast_leave":["!feast_box","远然|皮筋缠了两圈。底下压着张纸。爷爷把头锅里最齐整的几个，全搁里头了。","远然|明儿谁上县城？","爷爷|初二有车。","远然|初二上午姑姑还上班呢。","爷爷|我知道。你姑不在家的头一年，我给她留了一锅。","远然|吃了吗？","爷爷|回来的时候都开春了。","!feast_up",
		["盖上吧，我给写个字儿。","咱现在吃，给姑打个电话。","feast_note","feast_join"]],
	"feast_note":["!feast_note","远然|我在纸上写着，给姑。","爷爷|记着点儿，去年饭盒都让人拿跑了。","远然|给姑，饭盒捎回来。","爷爷|嗯。再加俩字。","远然|爷爷用食指头，蘸了一点儿水，在桌上比划。","远然|你也。"],
	"feast_join":["!feast_join","远然|姑，我们替你吃了啊。","姑姑|快吃。我听听咱爸在不在旁边。","远然|爷爷，叫你。","爷爷|吃饭呢。","姑姑|我这儿一整层楼，一说过年都说吃饺子。我说我爸吃饺子，一咬一口，先把馅掏出来。","爷爷|胡说。","远然|他把空皮儿叠起来，又塞了回去。"],
	"feast_ring":["!feast_phone","远然|还热着呢。","父亲|我今天路过小卖部。那个戴眼镜的小伙，纸上写几句话，看一眼，拨一个数。","远然|那个是王杰。","父亲|他打完了我才敢进去。","远然|爸，你偏在门口站着干啥？","父亲|怕他打听你考多少分。问我，我也不知道。","!feast_up"],
	"feast_glass":["!feast_window","远然|哪一块玻璃上哈气，哪一块就看不清人。","妹妹|来个人你就擦一下。","远然|外面过了三个人。围巾、帽子，脸全埋在里头。","妹妹|都认得吗？","远然|当中那个，走路抖肩膀，你看着。","父亲|开门。两手都占着呢。","!feast_up"],
	"feast_stool":["远然|扣碗底下有一筷子白菜，饺子倒没有。","奶奶|捞着了？","远然|谁的？","奶奶|我的。再端一兜子出来，谁都顾不上吃。我就把我爱吃的先扣起来。"],
	"feast_shell":["远然|我拿脚把瓜子皮往一堆扫。妹妹递我一只拖鞋。","妹妹|还有花生皮。","远然|你不会下炕来扫？","妹妹|你刚才起来，脚底下粘了个钢镚儿。","远然|我赶紧把脚抬起来。","妹妹|哈哈，哥你还真看！"],
	"feast_news":["远然|奶奶干什么都先抬头，看一眼电视。","远然|快了，快了。","奶奶|他们这都换了几身衣裳了，咋还不给人家歇一会儿。"],
	"feast_drink":["远然|玻璃杯互相挨一下。","父亲|你这杯也给我倒一口。","远然|你不嫌酸啊。","父亲|咱俩小时候喝的才酸呢。","远然|咱俩？","父亲|嗯。你坐我肩上。我喝完了，仰头给你。"],
	"feast_fire":["奶奶|你听着。","远然|咕……咚。","奶奶|里头没了，水还响。","远然|那怎么还不关火？","奶奶|你爷爷听见灶上没声，就问我明儿早饭吃啥。"]}

var land=Room.new()
var game=Sugar.new()
var pose=[]

func offer(g,ids):
	if g.phase!="midnight":return
	for id in TARGETS:
		if id=="midnight":continue
		if id=="feast_out" or id=="feast_treat" or not g.read.has(id):ids.append(id)

func event(g,id):
	match id:
		"tin","try":
			game.begin(g,id)
			return true
		"box","phone","window":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			match id:
				"box":land.hold(g,Vector3(1.424,1.169,1.098),Vector3(1.526,.374,1.606),43.)
				"phone":land.hold(g,Vector3(.283,1.34,-1.212),Vector3(.7,.861,-1.918),42.)
				"window":land.hold(g,Vector3(-.612,1.622,-1.248),Vector3(-.33,1.471,-2.29),63.)
		"up":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.focusing=false
			pose.clear()
		"hide","return":g.read["feast_luck"]=id
		"note","join":
			g.read["feast_lunch"]=id
			land.letter(g.read)
		"reenter":g.read["feast_home"]=true
	return false

func recall(g,id):
	var r=g.read
	var tin=r.get("feast_tin",{})
	var luck=r.get("feast_luck","")
	var lunch=r.get("feast_lunch","")
	match id:
		"yardmeal":
			if r.has("feast_home"):
				g.timeline=["!feast_day","妹妹|下回出去，记得给我把鞋摆正啊。"]
		"feast_treat":
			if tin:g.timeline=["!feast_tin"]
		"feast_bowl":
			if r.get("feast_taps",[]):g.timeline=["妹妹|刚才你碰的是哪几个来着？"]+g.timeline.slice(g.timeline.find("!feast_try"))
			elif r.has("eve_dinner"):g.timeline.insert(1,"远然|我欠您一个。我碗里刚才两张皮。")
		"feast_ring":
			if g.ui.home.active:g.timeline=["!feast_phone","远然|奶奶，忙音也得算钱吧？","奶奶|早挂了。","远然|电话底下垫着条毛巾，上头有五个手指印。","奶奶|要过年了，怎么也得洗干净了接你姑电话。","!feast_up"]
		"feast_news":
			if g.ui.home.active:g.timeline=["远然|一直等到字幕上都写了再见，我姑也没出来。","奶奶|等会儿，放完还有一段儿呢。","远然|最后面几排人，举着气球，晃过去了。","奶奶|哦，她今天梳辫子了。","远然|我一声没吭。我姑好些年前就把辫子剪了。"]
		"midnight":
			var after=[]
			if luck=="hide":after=["远然|我睡到半夜，翻身，一颗花生从我枕头下滚出来。","妹妹|嘘。明早再拆。"]
			if luck=="return":after=["爷爷|小然，别动。","远然|两下。指甲盖儿在我枕头底下轻轻地刮了两下。"]
			if tin.has("mei"):after.append(LINE_VARIANTS.tuck[0]%Sugar.NAMES[tin.mei])
			var at=g.timeline.find("!july_day" if g.ui.home.active else "!eve_later")
			g.timeline=g.timeline.slice(0,at)+after+g.timeline.slice(at)
		"yard_shadow":
			if luck=="return":g.timeline.append("爷爷|你给的那个，装在贴心口的兜里了。")
		"parcel_shop":
			if lunch=="note":g.timeline.append("远然|掂量起来有个硬邦邦的方角。两根皮筋，饭盒捎回来了。最末那两个字儿她看见没有？")
			elif lunch=="join":g.timeline.append("远然|饭盒。她给寄了一整套。最小的那个写着专搁空皮儿。")
		"mill_press":
			if luck=="hide" and not r.get("mill_sets",0):g.timeline.push_front("妹妹|今儿你欠我个花生仁。你别装不知道。")
		"mill_halter":
			if luck=="return":g.timeline.append("远然|小时候我爷爷把怀表拴上头。现在贴着那块表，叮当响两声，大小俩钢镚儿。")
		"town_tray":
			if tin.has("me"):g.timeline+=[LINE_VARIANTS.swap[0]%Sugar.NAMES[tin.me],"陈小满|上面写着初四见。我看见那张纸的时候都初五了。"]
		"south_bench":
			if tin.has("aunt"):g.timeline+=[LINE_VARIANTS.save[0]%Sugar.NAMES[tin.aunt],"陈小满|拿回来，糖纸摊平了，贴信封里。"]
		"lastglass":
			var k=g.timeline.find("!answer_group")
			if k>=0 and lunch=="note":g.timeline.insert(k,"远然|后来有一回我姑真回来了。吃完饭，拿着那个铝饭盒，站在灶间问，你俩谁写的那个也。")
