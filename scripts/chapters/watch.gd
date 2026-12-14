extends RefCounted
# The first afternoon together. The player may hand the form straight
# back, or take the watch to their seat. Both leave the exit usable.
const TARGETS={
	"blink":[Vector3(-.046,1.132,-3.771),"把检查表还给李佳","检查表搁在讲台上。小满在第三排等我。",2.243],
	"ray":[Vector3(-2.693,.932,.099),"坐回去，借她的手表","靠窗第三排，练习册上那块绿表",2.633]}
const ORDER={"looseleaf":"blink","blink":"duty","ray":"blink"}
const INTRO=[
	"!blink_day","校内广播|请同学们坐好。眼保健操，现在开始。",
	"李佳|周远，你帮我盯一会儿。我上水房洗把脸。",
	"周远|她拿半张演算纸堵着鼻子。圆锥曲线还露着一截。",
	"李佳|谁睁眼就记谁。表在讲台上。","赵小满|哎，回你那儿坐。给你看个好玩的。"]
const WATCH=[
	"赵小满|小心表带。断过，我拿头绳接的。",
	"周远|咦，停了？","赵小满|我妈在菜市场剁排骨，震坏了。你把表蒙子冲着黑板，晃一下。",
	"赵小满|闭眼想想，九月还有没有燕子？","!watch_glass"]
const BARE=[
	"周远|我把表翻过去，背对全班站了两分钟。",
	"李佳|有吗？","周远|没看见。","李佳|那正好，省得我找人签字。"]
const LEAVE=[
	"李佳|你咋写的自己？",
	"周远|我没写。笔给你拿到水房去了。",
	"李佳|我妈从单位给我找的复写纸。这是隔着几张印下来的。",
	"赵小满|给我腾个地儿。","周远|她在下一格里，拿指甲盖划了几下。"]
const CLEAN=[
	"周远|背面上，连「远」字的最后一捺都鼓了起来。",
	"周远|这一行是……赵小满？", "赵小满|你练字使那么大劲儿，底下垫三张纸，我都能偷一张。",
	"周远|那你干吗在我底下又签个名？","赵小满|下回写检讨，一人一半。"]
const OUT=[
	"周远|有只燕子，差一点被篮筐兜住。","赵小满|吓死我了。差点儿就两分了。",
	"周远|这几分钟我一直跟她坐在一块儿。","周远|讲台上怎么有削铅笔的声音？"]
const RETURN=["!duty_day","赵小满|你帮我看看，后头那张征文，把猫的耳朵遮没遮住？"]
var scene=preload("res://scripts/world/under_chalk.gd").new()
var mirror=preload("res://scripts/play/glint.gd").new()
var running=false
var time=0.
var called_at_seat=false
var sheet_time=.0

func install(g):
	g.spots.merge(TARGETS)
	g.next.merge(ORDER,true)
	g.story["looseleaf"]=g.story.looseleaf+INTRO
	g.story["blink"]=["!look_sheet"]
	g.story["ray"]=WATCH

func enter(g):
	g.term.scene(g,"newmate")
	g.ui.date_card="九月二十五日    ·    眼操第二节"
	g.term.page_date("九月","25","星期五","秋 天 的 午 后")
	g.term.set_board("","","")
	g.room.fan_setting=2.731
	g.room.sun.light_color=Color("ffdfaa")
	g.room.sun.light_energy=.914
	g.room.sun.look_at(Vector3(1.,-.459,.351),Vector3.UP)
	g.room.env.ambient_light_color=Color("c7d3c9")
	g.room.env.ambient_light_energy=.456
	g.room.clock_hand.rotation.z=2.*PI/3.
	g.room.hour_hand.rotation.z=1.48353
	for light in g.room.tubes:light.light_energy=.134
	scene.create(g)
	scene.root.show()
	scene.reset_paper(g.read.has("sunspot"))
	g.place(Vector3(-1.197,0,-.384),Vector3(-2.545,1.047,.254) if not g.read.has("sunspot") else TARGETS.blink[0])
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.lens.set_shader_parameter("cold",.023)
	g.snd.fx("chime",-19,.878)
	running=true
	time=.0
	called_at_seat=g.read.has("sunspot")
	sheet_time=1.6

func leave(g):
	if not running:return
	running=false
	scene.leave()
	g.room.hour_hand.rotation.z=.785
	g.room.clock_hand.rotation.z=.0
	g.ui.lens.set_shader_parameter("blink",.0)

func event(g,cmd):
	match cmd:
		"watch_glass":
			mirror.begin(g,scene,"light")
			return true
		"look_sheet":
			if g.read.has("sunspot"):
				mirror.begin(g,scene,"sheet")
				return true
			g.read["empty_list"]=true
			g.timeline=BARE+RETURN+g.timeline
	return false

func from_yard(g,saw):
	scene.reset_paper(true)
	g.snd.fx("pencil",-10,.889,scene.PAD)
	g.pending="blink"
	g.timeline=OUT.duplicate()
	if not saw:g.timeline=["赵小满|哎，差一点儿。","周远|什么？","赵小满|……谁让你睁眼那么快。"]+g.timeline.slice(2)
	g.advance()

func collect(g,erased):
	g.read["rubbed"]=erased
	g.pending="duty"
	g.timeline=(CLEAN if erased else LEAVE)+RETURN
	g.snd.fx("paper",-11,1.129)
	g.advance()

func step(g,dt):
	if not running or g.ui.caption!="" or g.focusing:return
	time+=dt
	sheet_time-=dt
	scene.glow.light_energy=.236+.13*pow(maxf(.0,sin(2.51*time)),5.)
	scene.paper.light_energy=.291+.109*sin(2.183*time)
	if sheet_time<0 and not called_at_seat:
		g.snd.fx("note",-17,1.119,scene.DESK)
		called_at_seat=true

func offer(g,ids):
	if not running:return
	if not g.read.has("sunspot"):ids.append("ray")

func recall(g,id):
	if not g.read.has("sunspot"):return
	if id=="duty":
		var after=g.timeline.find("!beside")
		var pair=["周远|你手表呢？","赵小满|让我妈戴走了。","周远|她戴个不走的表干啥？","赵小满|她说，收摊最早也得五点。这么一看，才三点十分，白捡俩钟头。"]
		if after>=0:g.timeline=g.timeline.slice(0,after)+pair+g.timeline.slice(after)
	if id=="monday":
		var mark=g.timeline.find("!afterword")
		var pair=["李佳|眼操那本，这学期换新的了。我给你留了张底。"]
		if g.read.get("rubbed",false):pair+=["周远|那一栏都快叫我擦穿了。","李佳|你冲着亮处看。我把最底下那张撕下来的。"]
		else:pair+=["李佳|你们那天谁都没闭眼。","周远|你咋知道？","李佳|你俩写一格里了，我一个都没记。"]
		if mark>=0:g.timeline=g.timeline.slice(0,mark)+pair+g.timeline.slice(mark)
	if id=="lastglass":
		g.timeline.insert(1,"周远|我把手腕往上一抬。墙上那块光斑，像是比我先到了。")
