extends RefCounted
# Late October: two pupils share a keyboard. The second stop is a hard
# checkpoint, so a player can put down the game before answering in public.
const Lab=preload("res://scripts/world/terminal_room.gd")
const Way=preload("res://scripts/play/two_doors.gd")
const Register=preload("res://scripts/play/blank_form.gd")
const P=Lab.HERE
const TARGETS={
	"terminal":[P+Lab.SPOT+Lab.GLASS,"挤到小满旁边","右手边，从黑板数第三排，中间那台。别的屏幕上都只有一行字。",2.237],
	"send_17":[P+Lab.DECK,"跟小满商量怎么演示","从中间过道往前走。老师桌上，两排方按键。",2.076],
	"lab_retry":[P+Lab.SPOT+Lab.GLASS,"再走一次那两条路","",2.114],
	"lab_shoes":[P+Vector3(1.489,1.114,5.219),"看看鞋套上的名字","",2.247],
	"lab_log":[P+Vector3(-1.371,.981,-4.469),"翻前两次的上机记录","",2.325],
	"lab_print":[P+Vector3(1.342,1.316,-4.656),"撕下两边的纸条","",2.072],
	"lab_clock":[P+Vector3(4.178,2.477,-5.561),"看看墙上的挂钟","",2.971],
	"lab_leaf":[P+Vector3(-4.807,1.53,-1.747),"把那片槐树叶拿进来","",2.684],
	"lab_names":[P+Vector3(-1.012,1.151,3.056),"看看别人那台","",2.367]}
const LINES={
	"lab_intro":["微机老师|鞋套进门就穿上。上回落下一副，名字没写全，叫……一个走之。",
		"王杰|周远，你的吧？","周远|怎么就不能是赵小满的？","赵小满|你把我姓写一遍试试。",
		"微机老师|两个人一台，十分钟一换。十七号，一会儿上来给大伙儿演示。"],
	"terminal":["!lab_zoom","周远|别人都在打那四个箭头。我们这台倒好，桌面上有两家开着灯。",
		"赵小满|老师让咱们自己换练习里的小图标。我昨天留了一节课。","周远|怎么有俩小人？",
		"赵小满|就一副方向键。你摁一下，她俩就一起走。碰着墙的那个会等你。",
		"赵小满|红头绳去吃饭，蓝头绳去修表铺。走到哪家算哪家。","!lab_unzoom","!lab_walk","!lab_steps",
		"周远|我怎么还扎着小辫儿啊？","赵小满|谁说有你了？","赵小满|两个都是我。",
		"周远|……啊？","赵小满|我爸只会扎一根。礼拜天他刚给我扎好，过条马路，我妈就拆了重梳。",
		"周远|你爸在修表铺？","赵小满|白天在车间，晚上帮我爷爷看铺。分开住以后，夜班那礼拜我上我妈那边。",
		"周远|你来回搬东西？","赵小满|原来就两样。语文书，牙刷。后来我弄了两套。",
		"!lab_dark","微机老师|十七号，带着盘过来。","周远|一屋子的屏幕上，打出来同一张表。","!lab_form",
		"屏幕|家庭住址。","屏幕|只可填一处。","微机老师|年级组借咱们打张样表。试试，字都留得下吧？","!lab_paperwork",
		"!lab_rows","赵小满|我画的时候，两边都写了门牌号。","周远|你要是不想放，咱就不放。",
		"赵小满|等会儿。你陪我到前头去一下。","!lab_lift"],
	"lab_retry":["赵小满|先前那回就擦了啊。","!lab_retry_keys"],
	"lab_shoes":["周远|蓝布上拿线缝了个走之。","赵小满|你妈还没缝完？","周远|她说把「元」缝上去，谁都知道是我的。弄丢了还得点名。",
		"赵小满|倒也是。去年我丢了一条秋裤，升旗的时候广播找了我三天。"],
	"lab_log":["周远|使用情况，正常。使用情况，正常。使用情况……",
		"赵小满|往左看。","周远|十七号，上个星期四，李佳。故障，左右不分。","赵小满|她替我试走了一回。回来给我画了两只鞋，一左一右。"],
	"lab_print":["!lab_paper","周远|王杰把打印纸两边带孔的纸条叠成了个弹簧。","王杰|你扯一头，我扯一头。",
		"周远|一直扯到第三排，才从中间断开。","王杰|短的那个写上机报告。拿来，我看看。"],
	"lab_clock":["周远|两点一刻。它怎么没有秒针？","赵小满|有。红的，倒着转，躲在分针后面。",
		"周远|我踮起脚。","赵小满|骗你的。上礼拜五就停了。","赵小满|我爷爷修过两回，它一挂回学校就不走了。"],
	"lab_leaf":["周远|窗缝里卡着一片叶子。我往里一拽，外头那棵树也跟着动了一下。",
		"赵小满|给我。夹软盘套里，回头照它画。","周远|你画的树不是挺像的？","赵小满|那是鸡毛掸子。我照门后头画的。"],
	"lab_names":["周远|十六号、十八号、二十号，我看了一圈。","周远|所有的表都从「家庭住址」重新开始。","!lab_look",
		"屏幕|只可填一处。","周远|还有一张没打完的样表。","!lab_paperwork","!lab_back"],
	"send_17":["!lab_desk","微机老师|十七号，你们谁讲？","周远|小满把盘搁在演示键边上。圆珠笔在「回家」两个字下面划了两道。",
		"赵小满|那两个门牌，我想只留给你看。可我也有点儿想让大伙儿看看我画的窗户。",
		"赵小满|还有一点儿怕往前面站。","!lab_terms",
		["这张留着。我上去打方向键。","你挑一页。我跟你一块儿讲。","lab_keep","lab_give"]],
	"lab_keep":["!lab_private","周远|老师，我给大伙儿演示一下怎么把光标移到最下面。","微机老师|行。你们往前坐点儿，看清他按哪个键。",
		"周远|我打了满满一屏幕的「下」。最后一排笑起来，一直笑到下课。",
		"赵小满|周远，手。","周远|她把软盘从我右边袖口推进去。","赵小满|你放好。明天画哪一家，咱俩在底下商量。","!lab_end"],
	"lab_give":["!lab_given","周远|我攥着讲台边沿问了一句，看清了吗？","王杰|后面看不清！","赵小满|你不是也怕吗？这会儿怎么喊得比他还响。",
		"周远|她往我这儿站了站。我把演示键让开。","!lab_screen","!lab_end"],
	"lab_close":["!lab_daylight","周远|我俩回座位关机。她的鞋套和我的拴在一块儿，谁先起身谁就得摔一跤。",
		"赵小满|别动，咱俩一起。","!dawn_day","课代表|周远，把早读那张卷子传过来。快，老师来了。"]}
const FIRST={
	"lend":["周远|我把键盘推过去。她左手一个指头，右手一个指头，敲得我眼花。"],
	"bowl":["周远|先开的门里，有人在往碗里舀面。","赵小满|这边会有人来敲锅盖。叫我呢。"],
	"clock":["周远|先亮的是修表铺。","赵小满|看见窗户上那道缝没？我躲楼上写作业，往下能看见谁来取表。"],
	"home":["周远|两盏灯都亮了。","赵小满|凑近点，你看，这边倒个影，还能照见对面的窗户。"],
	"gate":["赵小满|先到的别往里走，今天查迟到。","周远|那我等会儿。","赵小满|你还挺自觉，知道有人等你。"],
	"bell":["赵小满|哎！","周远|两只脚同时碰到校门槛。小满把我的手按在那个键上，没让我松开。","赵小满|先让我看看。我走了半节课都没碰上过。"]}
const SHOW={
	"pair":["赵小满|这张叫《两个人上学》。我画的。这条路是他走的。","周远|她只放了早上的那一页。","李佳|明天能不能往左边添个摊儿？我每天都在那儿买饼。",
		"微机老师|下礼拜，谁还有想往里头添的，自己拿张纸先画好。"],
	"windows":["赵小满|这是从我家窗户，往对面看。","周远|她把两边的房子都擦掉了，只剩下窗子，中间搭着一根晾衣绳。",
		"王杰|咋把衣服晾到马路中间了？","赵小满|那是过年的灯。你再往后看。","周远|全班安静下来。最后一盏小灯，亮了。"]}
const WORKSHOP={
	"private":"赵小满|你藏的那张盘，周日给我吧。那天他白班，趁他没回来，给他家窗台上加盆蒜。",
	"windows":"赵小满|我给我爸说全班都知道他窗户朝哪边了。他赶紧问我，那双袜子收没收。",
	"pair":"赵小满|他说上学那条路里少画了个人。我问他谁呀。他说他天天在铺子门口目送我，我怎么没给画上。"}
var room=Lab.new()
var sample=Register.new()
var game=preload("res://scripts/play/home_keys.gd").new()
var running=false
var pose=[]
var seconds=.0

func enter(g,id):
	var alarm=id=="send_17"
	running=true
	g.park.exit(g)
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.late=true
	g.focusing=false
	g.girl.show()
	g.girl.following=false
	g.girl.position=P+Lab.SPOT+Vector3(.306,.0,.665)
	g.girl.rotation.y=-2.884
	g.girl.stand(false)
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.update_contact()
	g.girl.feeling=.417
	g.ui.band=""
	g.ui.tape_choice=false
	g.ui.date_card="二    十七号机    ·    十月三十日"
	g.ui.date_time=3.8
	room.enter(g,alarm)
	preload("res://scripts/audio/computer_keys.gd").prepare(g.snd)
	g.snd.air.volume_db=-30.
	g.snd.hum.volume_db=-26.
	g.place(P+Lab.STEPS if alarm else P+Lab.FRONT,P+Vector3(.21,1.314,-2.838) if alarm else P+Vector3(.536,1.254,-1.298))
	seconds=0.
	if alarm:stand_up(g)
	g.snd.fx("cap_key",-14.,.8)

func stand_up(g):
	g.girl.position=P+Vector3(-.951,.0,-3.495)
	g.girl.rotation.y=.644
	g.girl.feeling=-.28
	g.girl.stand(true)
	g.girl.update_contact()

func leave(g):
	if not running:return
	back(g)
	running=false
	room.leave(g)
	g.girl.stand(true)

func tick(g,dt):
	room.tick(g,dt)
	seconds+=dt
	if seconds>4.54 and not g.ui.game:
		seconds=0.
		g.snd.fx("cap_key",-25.,.872+randf()*.243,P+Vector3(-1.524,.832,-2.017))

func offer(g,candidates):
	for id in ["lab_shoes","lab_log","lab_print","lab_clock","lab_leaf"]:
		if not g.read.has(id):candidates.append(id)
	if g.phase=="send_17":
		if not g.read.has("lab_names"):candidates.append("lab_names")
		candidates.append("lab_retry")

func hold(g,at,look,fov):
	if pose.is_empty():pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.hold_view(P+at,P+look,fov)

func back(g):
	if pose.is_empty():return
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.focusing=false
	pose=[]

func event(g,cmd):
	match cmd:
		"lab_arrive":
			g.play_lines("lab_intro")
			return true
		"lab_zoom":
			hold(g,Lab.SPOT+Vector3(-.132,-.296,.803),Lab.SPOT+Lab.GLASS,37.)
			g.girl.hide()
		"lab_retry_keys","lab_walk":
			room.switch(g,"idle")
			game.begin(g,room,cmd=="lab_retry_keys")
			return true
		"lab_steps":g.timeline=FIRST[Way.result(g.read)]+g.timeline
		"lab_dark":
			room.switch(g,"form")
			g.snd.fx("relay",-11.,.738)
			g.girl.feeling=-.34
		"lab_form","lab_look":
			var glass=Vector3(-1.011,1.151,3.057) if cmd=="lab_look" else Vector3(1.011,1.151,1.227)
			hold(g,glass+Vector3(.028,-1.556,.522),glass-Vector3.UP*.033,38.)
			g.snd.fx("cap_key",-19.,1.01)
		"lab_rows":
			hold(g,Vector3(.029,.0,4.487),Vector3(-.08,1.165,-.935),63.)
			g.snd.fx("relay",-18.,1.142)
		"lab_unzoom","lab_lift","lab_back":
			back(g)
			if cmd=="lab_lift":stand_up(g)
		"lab_paperwork":
			sample.begin(g,room)
			return true
		"lab_paper":g.snd.fx("paper",-13.,1.135)
		"lab_desk":
			hold(g,Vector3(.638,.0,-3.761),Lab.DECK,52.)
			g.snd.fx("slide",-18.,.935)
		"lab_terms":
			g.timeline.push_front("周远|她把第二天上学那页调了出来。两边的门牌都留在上一页。" if Way.result(g.read) in ["gate","bell"] else "周远|她试着用一张白纸遮住门牌，量了量，只露出两扇小窗。")
		"lab_private":
			g.read.lab_copy="keep"
			g.snd.fx("relay",-18.,.936)
			room.switch(g,"private")
			back(g)
			hold(g,Vector3(-.411,-.321,-4.021),Lab.MASTER+Lab.GLASS,46.)
		"lab_given":g.read.lab_copy="give"
		"lab_screen":
			var cut=Way.screen(g.read)
			g.timeline=SHOW[cut]+g.timeline
			room.switch(g,cut)
			g.snd.fx("shared_bell",-17.,.82)
			hold(g,Lab.SPOT+Vector3(-.127,-.297,.789),Lab.SPOT+Lab.GLASS,34.)
		"lab_end":
			back(g)
			g.play_lines("lab_close")
			return true
		"lab_daylight":
			hold(g,Lab.FRONT,Vector3(1.117,1.295,-1.583),61.)
			g.snd.fx("bell",-19.,.875)
			g.girl.position=P+Lab.SPOT+Vector3(.231,.0,1.164)
			g.girl.rotation.y=-.727
			g.girl.update_contact()
	return false

func recall(g,id):
	var r=g.read
	if not r.has("lab_copy"):return
	var cut=Way.screen(r)
	if id=="girl":
		var at=g.scenario.anchor(g.timeline,"workshop")
		if at>=0:
			var news=WORKSHOP[cut]
			g.timeline.insert(at+1,news)
	if id=="book" and r.has("lab_space"):
		var at=g.scenario.anchor(g.timeline,"twice")
		if at>=0:
			var answer=Register.DECEMBER[Register.answer(r)]
			g.timeline=g.timeline.slice(0,at+1)+answer+g.timeline.slice(at+1)
