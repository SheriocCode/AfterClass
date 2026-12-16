extends RefCounted
# The two decisions are independent. A reader who starts with breakfast
# can sign for the fish even if nobody named the cat in that reading.
const Ink=preload("res://scripts/play/ink_game.gd")
const Receipt=preload("res://scripts/play/paw_game.gd")
const Rule=Ink.Rule
const Cat=Receipt.Cat
const LINE_VARIANTS={
	"sign":["周远|我在存根上照着抄了一遍。%s。",Rule.NAMES],
	"call":["周远|「%s」。我一叫它，它真扭头了。",Rule.NAMES],
	"share":["赵小满|给%s一条。还有一条呢？",Rule.NAMES],
	"recognize":["周远|%s。",Rule.NAMES]}
const TARGETS={
	"calico":[Cat.SCHOOL+Vector3(.042,.186,-.112),"把稿费递给猫","",2.348],
	"porchcat":[Cat.HOME+Vector3(.038,.211,-.123),"在空箱子上敲两下","",2.305]}
const LINES={
	"grid_play":["赵小满|我用红的。横一下竖一下都行，斜的耍赖。","!grid_paper"],
	"grid_skip":["周远|咱俩起得再好，它听不懂啊。","!paw_name"],
	"ink_end":["赵小满|走吧，先把前头那行字擦了。作文老师改主意了，题目明天现出。","!release"],
	"calico":["李佳|校刊发了。你看看我们班那篇。","周远|印出来就一条鱼啊？",
		"李佳|底下还有一行。","校刊|我的理想，明天也有。",
		"周远|谁添的？","李佳|赵小满。你倒过来读，它还有个泡儿。",
		"李佳|来，这是它的稿费。真鱼让后厨留着呢。拿纸折的这条敲两下，你试试。","!paw_chit"],
	"porchcat":["!cat_bend","!knock_twice","周远|右耳朵缺一小块，没错。",
		{"cat_hit":"门卫|小伙子，快把你袖子抽出来。一会儿睡实了。"},"!cat_back"]}
const NAMES=[
	["周远|星期天！","李佳|叫谁呢？","周远|以后早晨在它跟前喊一声星期天，就不用上操了。","赵小满|好主意。先去问问它能不能替我跑。"],
	["赵小满|加餐！","李佳|哪儿领？","赵小满|看看，得起这种人一喊就往跟前凑的名儿。","周远|你也挺好叫的。","赵小满|怎么叫？","周远|小满。","赵小满|……嗯。"],
	["李佳|星期天加餐。你俩署名一行占不下啊。","周远|分两行？","赵小满|不分。字号改小点，我把尾巴挪过去。"],
	["赵小满|那你见了它就敲两声，让它自己按个印。","周远|你刚把暗号教给我。","赵小满|你俩也好认，它听见了先动耳朵。"]]
const TEASERS=[
	"赵小满|你那天一喊星期天，后排几个真把书包收拾了。",
	"赵小满|早上有人喊加餐，我头一个冲到食堂。你给人说说，别在窗口叫。",
	"赵小满|咱们那两行署名，给排成菜谱了。",
	"赵小满|你敲两声，我就知道是你。它来要饭没耐心，敲三声。"]
const RECEIVED=[
	["周远|它在我名字上留了个梅花。","李佳|你请客。","周远|我请，我请。","李佳|不算我的啊。窗边那位也要。"],
	["赵小满|喂，周远。","周远|我没动。它自己按的。","赵小满|又没说你。我是说，咱俩签字怎么比它慢那么多？"],
	["李佳|本人亲领。头一回见着腕子上没戴表的作家。","周远|手背上还有半截粉笔灰。","李佳|昨天跟你们值日，你忘了？"]]
const AFTER=[
	["赵小满|蓝笔还你。","周远|你把爪印描我手背上干吗？","赵小满|替人领了稿费，得给人留张条。"],
	["赵小满|我把那张领条拿回家，我妈说，我小时候也这么按过。","周远|按哪儿了？",
	"赵小满|她考上夜大的报名表。她抱着我交表，柜台那么高。","周远|后来呢？",
	"赵小满|她往底下补了个「同意」。值班的人收了。"],
	["赵小满|我妈问我猫怎么没填家庭住址。","周远|一食堂。","赵小满|写了。李佳在底下给它补了个具体的。三号窗口往南三块砖。"]]
const YEARS=[
	["门卫|这箱子我明儿带家去。还有个周远，年年欠它一条鱼。","周远|师傅，今儿那条我给它补上。"],
	["门卫|它原来还有个学生，每学期寄幅画来。","周远|您还留着？",
	"门卫|到处贴。你看看，三号窗口后头那排小鱼。就这几天要拆，刚都揭回来。"],
	["门卫|历年校刊，就它年年接着交稿。","周远|还是那条鱼？","门卫|嗐。去年都画上锅了。"]]
var game=Ink.new()
var slip=Receipt.new()
var school=Cat.new()
var home=Cat.new()
var pose=[]
var nudged=false

func table(g):
	if g.phase=="breakfast":
		school.clear(g,false,Rule.title(g.read),g.read.get("paw_mark",-1))
		nudged=g.read.has("calico")
	else:school.leave()
	if g.phase in ["lastdesk","lastglass"] and g.read.has("paw_mark"):
		home.clear(g,true,Rule.title(g.read),-1)
	else:home.leave()

func offer(g,items):
	if g.phase=="breakfast" and not g.read.has("paw_mark"):items.append("calico")
	if g.phase in ["lastdesk","lastglass"] and g.read.has("paw_mark") and not g.read.has("porchcat"):items.append("porchcat")

func tick(g,dt):
	if g.phase=="breakfast" and g.ui.game!=slip:
		school.tick(g,dt)
		if not nudged and g.ui.caption=="" and not g.ui.game and not g.focusing and g.eye.global_position.distance_to(Cat.SCHOOL)<3.86:
			g.meal.say_near(g,"李佳","三号窗口旁边。别踩着了，它在那儿等稿费呢。")
			nudged=true
	elif g.phase in ["lastdesk","lastglass"]:home.tick(g,dt)

func name_cat(g,winner,record=[]):
	g.read.fish_by=winner
	if winner<Rule.PAW:g.read.fish_grid=record
	else:g.read.erase("fish_grid")
	g.timeline=NAMES[winner]+g.story.ink_end+g.timeline

func event(g,cmd):
	match cmd:
		"grid_paper":
			game.start(g)
			return true
		"paw_name":name_cat(g,Rule.PAW)
		"paw_chit":
			slip.start(g,school)
			return true
		"cat_bend":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			g.hold_view(Cat.HOME+Vector3(-.28,-1.19,-.927),Cat.HOME+Vector3(.0,.133,-.042),33.)
			home.wake()
		"cat_back":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.focusing=false
	return false

func reply(g,index):
	if index<0:return ["李佳|纸搁这儿了，想好了再来。"]
	var signed=RECEIVED[index].duplicate()
	if g.read.has("fish_by"):
		var title=Rule.title(g.read)
		if title!="":signed.append(LINE_VARIANTS.sign[0]%title)
		else:signed.append("周远|署名栏里，我给它描了四个小圆。")
	return signed

func recall(g,id):
	var j=g.read.get("fish_by",-1)
	var mark=g.read.get("paw_mark",-1)
	var title=Rule.title(g.read)
	match id:
		"calico":
			if g.meal.carrying:g.meal.tray.hide()
			g.ui.bike_talk=.0
			if title!="":g.timeline.push_front(LINE_VARIANTS.call[0]%title)
		"findname":
			if j>=0:
				var n=g.scenario.anchor(g.timeline,"dont_remember")+1
				g.timeline.insert(n,TEASERS[j])
		"fish":
			if title!="":
				var p=g.scenario.anchor(g.timeline,"cat_wish")+1
				g.timeline.insert(p,LINE_VARIANTS.share[0]%title)
				g.timeline.insert(p+1,"周远|给它画画的那个人。")
		"snack":
			if mark>=0:
				var p=g.scenario.anchor(g.timeline,"last_piece")
				g.timeline=g.timeline.slice(0,p)+AFTER[mark]+g.timeline.slice(p)
		"lastdesk":
			if mark>=0 and not g.read.has("porchcat"):g.timeline.insert(1,"周远|后墙根的空箱子里，传来一阵打呼噜的声音。")
		"porchcat":
			if mark<0:return
			var p=g.scenario.anchor(g.timeline,"cat_hit")
			g.timeline=g.timeline.slice(0,p)+YEARS[mark]+g.timeline.slice(p)
			if title!="":g.timeline.insert(p,LINE_VARIANTS.recognize[0]%title)
