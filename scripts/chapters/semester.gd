extends RefCounted
# The long route shares the winter sequence and its four outcomes.
const Fan=preload("res://scripts/world/last_room.gd")
const TARGETS={
 "fall_switch":Fan.TARGETS.fall_switch,
 "last_switch":Fan.TARGETS.last_switch,
 "bus":[Vector3(97.53,1.51,-.94),"看末班车时间","站棚右边的红色站牌上有时刻表",2.1],
 "notice":[Vector3(104.2,1.49,-4.57),"读校门上的通知","右边铁门上贴了一张白纸",2.45],
 "newmate":[Vector3(-2.1,1.14,.55),"把书包放下","靠窗第三排，那个女生把旁边的书包挪开了",2.22],
 "looseleaf":[Vector3(-1.577,.023,-.128),"捡起掉出来的画","书包底下掉了张纸。低头看看就在过道上",2.24],
 "duty":[Vector3(0,1.93,4.79),"掀开征文的一角","后黑板上新贴的征文卷边了",2.5],
 "rank":[Vector3(0,1.59,-4.7),"找自己的名字","到讲台前看看月考排名",2.64],
 "findname":[Vector3(-2.47,1.04,.12),"认出自己的座位","两下敲桌声，从窗边第三排传来",2.03],
 "ride":[Vector3(99.43,.84,-1.48),"试试车座","站棚旁停着一辆绿自行车",2.25],
 "snack":[Vector3(102.95,1.16,-1.16),"把烤冷面分开","马路边的红白摊子还冒着热气",2.3],
 "camera":[Vector3(104,1.56,2.36),"从取景框里看","校门前，三脚架上的相机还没收",2.14],
 "goodbye":[Vector3(102.02,1.46,-.48),"站到小满旁边","合影台左手边是小满。站牌旁还支着一个旧书摊。",2.24],
 "lastdesk":[Vector3(147.55,.82,.11),"摸一摸桌缝","窗边第三排只剩下一张双人桌",2.24],
 "lastglass":[Vector3(146.08,1.59,1.817),"朝玻璃呵一口气","回到那扇窗前，暖气片已经凉了",2.26]
}
const LINES={
 "bus":["站牌|明日起，县中站往西挪三百米。",
 "王杰|远然，你家还在厂子后头吧？","王杰|听说明儿拆楼。帮我拍张咱教室的照片吧。","王杰|没人在也行。",
 "远然|我搬走四年了。他还当我家离学校就隔一堵墙。"],
 "notice":["施工告知书|旧教学楼将于明晨封闭。今晚八点前，校友可入校取回私人物品。",
 "远然|门卫大爷问我哪班的。","远然|我说，高二三班。","门卫|你倒是说哪一届啊。",
 "!bell_back","班主任|远然！你倒是说，想坐哪儿？",
 "!newmate_day","班主任|靠窗第三排还有个空，先坐过去。"],
 "newmate":["陈小满|书包给我。我把钩子让给你。","远然|那你挂哪儿？",
 "陈小满|我这个得搁地上。底下都破了，一挂起来就……","!drop"],
 "looseleaf":["!inspect_drawing","远然|这张画，也是你掉的？",
 "陈小满|嗯。我画楼下那一排车呢。","远然|这辆怎么没车座？",
 "陈小满|让人偷了呗。你看，车主拿个塑料袋往上绑呢。","远然|……那是我爸。","陈小满|啊。",
 "陈小满|那你等会儿。我把他画高点。","!taller","远然|她拿橡皮擦了半天，把我爸旁边那个人也擦掉了。","!pass_back",
 "陈小满|你叫什么？我给你把值日排上。","远然|远然。你呢？","陈小满|陈小满。写在你旁边了。"],
 "duty":["!corner","远然|你们家猫长这样？","陈小满|学校食堂那只。它是咱班第一个交征文的。",
 "远然|题目是《我的理想》。","陈小满|它想每天吃鱼。我想每个礼拜六去画室。",
 "远然|老书店背后那家？","陈小满|对，后街口拐进去。上回我背画夹，公交车门关了，夹子还在外头。",
 "远然|我骑车送你去吧。","陈小满|你爸同意把塑料袋借我坐了？","远然|车座早修好了。",
 "!beside","!knock_twice","陈小满|以后放学我敲两下，你就等我。我得先把粉笔盒送办公室去。",
 "远然|那要是我先敲呢？","陈小满|那我等你呗。",
 "李佳|陈小满，退你一篇啊。","远然|不是说画得好也能登吗？","李佳|你们连猫叫什么都没写，稿费记谁头上？",
 "陈小满|远然，背面有上回没下完的格子。谁围得多谁起名。","远然|那我叫它星期天。","陈小满|我叫它加餐。",
 ["蓝笔归我。","给它空着，让它自己签。","grid_play","grid_skip"]],
 "rank":["远然|三十七。上次二十九。","班主任|退步的同学站一下，我们找找原因。",
 "!ranks","校内广播|请第三十七名的家长，在第三十七名的名字上签字。",
 "远然|……老师，我名字呢？","校内广播|本次考试，应到四十八人。实到四十八人。",
 "校内广播|远然同学，查无此人。","校内广播|请第三十七名回到自己的座位。","后排|给。倒扣着往后传，别给人念啊。","!knock_twice","远然|谁在敲桌子？两下。又是两下。"],
 "findname":["!unrank","陈小满|远然。远然！你站讲台前半天了。","远然|小满，你还记得我上次考第几吗？",
 {"dont_remember":"陈小满|不记得。"},"校内广播|请第三十七名同学，马上到高二年级组。",
 "陈小满|别去。等他叫你名字。","远然|她把我校服的袖口攥得皱巴巴的。",
 "班主任|远然！听见没有？","!staff_day","班主任|把门掩上。窗户开着，风把成绩条都吹散了。"],
 "snack":["摊主|葱花香菜都要吧？","陈小满|一半不要葱。","远然|你怎么知道？",
 "陈小满|你每回吃馄饨，都得先把葱贴碗边上围一圈。","!paper",
 {"last_piece":"远然|她把最后一块推给我。我也没吃。"},"陈小满|你车后座硌得慌，下回垫本书吧。",
 "远然|下回是什么时候？","陈小满|十二月十六。你拿笔记着。","!paper",
 "远然|我从书包里摸出一张旧车票。","陈小满|这么小一张，背面还能写什么？",
 ["我在日期底下写了「等我」。","我写了「九点」，又画了两条小鱼。","promise","fish"]],
 "promise":["陈小满|写反了吧？每回都是你等我。","远然|字写得不好看，我想拿回来重写。她攥在手里不给。","!ticket_home"],
 "fish":["!fish",{"cat_wish":"陈小满|这个我知道，咱班那只猫的理想。"},"远然|她把车票夹进了画本。","!ticket_home"],
 "ticket_home":["远然|十二月十四号，我爸把松了的后座卸了，说第二天下班前焊好。",
 "远然|第二天开家长会。","!winter_day"],
 "camera":["王杰|拍完了！远然，帮我给空台子也拍一张，校刊要用。","远然|取景框左边，还有个人在等。","!countdown",
 "王杰|你按的哪个？怎么灯还在闪？","远然|坏了。连着按了个延时的。","陈小满|远然，快过来。别光给我一个人照。"],
 "goodbye":["陈小满|班里那张发下来，帮我领一下。七月一考完，我就走了。",
 "远然|去哪儿？",{"after_exams":"陈小满|去省城。考完跟我妈去趟画室，把落下的东西搬回来。"},
 {"still_drawing":"远然|你还画画吗？"},"陈小满|画啊。我妈现在逢人就把我那张分数条拿出来。说美术也算分的。",
 "!photo_reply","!turn_gate","远然|我们都没问，该寄到哪里。","!june_day",
 "远然|六月二十八，星期五。我跟陈小满道完别的第十七天。",
 "远然|上晚自习，陈小满在桌底下踢了我一脚。","陈小满|你踩着我伞了。",
 "广播|各班值日生，请立即清理黑板。请勿留下姓名、标记。","李佳|我才把那句写上去。"],
 "lastdesk":["远然|两张椅子，剩一张。挂书包的钩子倒还在。","!under_desk","!paper",
 "!look_print",
 "远然|桌缝里有张硬纸片。","纸片|七路。县中至老书店。学生票，伍角。",
 "!ticket_back","远然|旁边又多了两个人，推着一辆自行车上坡。","远然|她把我画得比她高半头。",
 {"old_pane":"远然|窗边那块玻璃居然还没换。"}],
 "lastglass":["!trace","远然|我把手掌贴上去，玻璃凉得有点疼。","!knock_twice","!answer_group",
 {"anyone":"门卫|还有人吗？"},"远然|……没了。","远然|师傅，等我一下。","!end"]
}
var street
var blocks={}
var labels={}
var board=[]
var calendar={}
var autumn=preload("res://scripts/chapters/autumn.gd").new()
var scores
var desks
var seats=[]
var ticket
var echo_time=0.
var rush
var grade
var world
var keylight
var cold_lamp
var motor
var summer=Fan.new()
var stamp=preload("res://scripts/world/desk_print.gd").new()
var gate_copy=[]
var register
var names="陈晨 林飞 赵岩 马宁 吕晓 何静 薛宁 周松 许昕 田静 邓莉 蒋涛 李佳 方方 伍平 杜岚 钟倩 王杰 董亮 贺馨 陆正 周平 陈欣 曹奇 郑慧 田昊 马成 于嘉 朱丽 秦夏 石雷 万敏 章雨 姚华 陶森 吴薇 远然 陈科 乔丹 李想 陈小满 张宁 冯伟 程航 高兴 徐立 林星 杨涵".split(" ")
var station
var base_sun
func build(g):
	world=g.room
	base_sun=world.sun.rotation
	for child in world.get_children():
		if child is Label3D and child.position.z < -4.65 and abs(child.position.x)<2.3 and child.position.y<2.69: board.append(child)
		if child is Label3D and child.text in ["冬 日 来 信","十二月    12","12","星期五"]:
			calendar[child.text]=child
	grade=world.pivot(Vector3.ZERO)
	for i in 6:
		world.box((i-2.5)*.55,1.73,-4.674,.508,.754,.013,"e7ddbd",grade)
		var row=""
		for j in 8:
			var k=i*8+j+1
			row+=str(k).pad_zeros(2)+"   "+names[k-1]+"\n"
		world.ink(row,(i-2.5)*.55,1.71,-4.661,.057,"352f2b",0,0,grade)
	grade.hide()
	scores=world.pivot(Vector3.ZERO)
	for j in 7:
		world.box((j-3)*.685,1.807,-4.64,.676,1.286,.018,"d7d4bd",scores)
		world.ink("第 37 名\n".repeat(6),(j-3)*.685,1.83,-4.623,.13,"832521",0,0,scores)
	scores.hide()
	seats.clear()
	for row in world.PLAN.size():
		for col in world.SEATS.size():
			var span=.59 if col in [2,3,4] else .656
			seats.append(Transform3D(Basis.from_scale(Vector3(span,.775,1.)),world.seat_position(row,col)+Vector3.UP*1.138))
	desks=world.name_row(seats,world.plate_material("第 37 名"),world)
	desks.hide()
	autumn.build(world)
	street=world.load_set("EastGate06")
	if not street: return
	g.add_child(street)
	street.position.x=100
	for id in ["Road","Cables","TeachingBlock","PlaneTrees","JuneLeaves","PavementDetails","Bicycle","Cart","BusShelter","PhotoDay","Closure","Ruins","LastDesk","Ticket"]:
		blocks[id]=street.find_child(id,true,false)
		assert(blocks[id]!=null)
		labels[id]=world.pivot(Vector3.ZERO,street)
	print("EAST_GATE_OK ",blocks.size())
	summer.install(g,street,labels.Ruins)
	stamp.install(g,labels.LastDesk)
	add_signs()
	world.box(-2.463,1.123,-.929,.58,.117,.006,"d5c8a9",labels.Closure,Vector3(0,0,.067))
	for side in [-1,1]:
		world.box(-2.463+side*.268,1.152+.018*side,-.924,.111,.041,.004,"b8a278",labels.Closure,Vector3(0,0,-side*.74))
	placard("Closure","明起西移三百米",-2.463,1.123,-.92,.062,"812d25").rotation.z=.067
	ticket=world.ink("七 路     伍 角",47.78,.808,-.01,.016,"642817",PI,-PI/2,labels.Ticket)
	ticket.shaded=false
	rush=world.pivot(Vector3(-8,1.17,3.75),street)
	for dx in [-.83,.83]: world.lamp(dx,0,0,2.9,"ffe8ab",6.4,rush)
	for b in [[100,-.1,0,25,.18,10],[100,1,-4.95,25,2,.22],[100,1,4.94,25,2,.2],[95.91,1,-2.45,4.46,2,1.09],[97.53,1,-1.08,.45,2,.24],[93.78,1,-1.08,.17,2,.24],[99.38,1,-3.8,.33,2,.33],[108.7,1,-2.3,.6,2,.6],[150,-.1,0,8,.2,10],[147.55,.42,.11,1.38,.85,.54],[147.21,.45,.73,.48,.91,.49],[152,1,3.92,4.1,2,2.12]]:
		world.solid(b[0],b[1],b[2],b[3],b[4],b[5])
	for side in [-1,1]:
		world.solid(100+side*10,1,0,.4,2,12)
		world.solid(150+side*3.8,1,0,.36,2,10)
		world.solid(150,1,side*4.7,8,2,.4)
	labels["snack_hit"]=[world.solid(103,1,-1.6,1.84,2,1.),world.solid(99.59,.6,-1.53,1.94,1.2,.48)]
	labels["photo_hit"]=[world.solid(104,.5,-1.56,5.36,1.06,1.56),world.solid(104,.81,2.36,.59,1.62,.59)]
	keylight=world.lamp(-3.81,2.44,-1.65,1.83,"ffe7ad",4.7,street)
	cold_lamp=world.lamp(4.18,3.46,-3.42,1.49,"ffe2b3",5.,street)
	station=world.lamp(-.62,5,-.48,2.17,"ffaf60",8.,street)
func placard(id,words,x,y,z,height,color):
	var tag=world.ink(words,x,y,z,height,color,0,0,labels[id])
	tag.shaded=false
	if id=="Closure" and x>0.:gate_copy.append(tag)
	return tag

func add_signs():
	placard("BusShelter","县 中    ·    东 口",-4.09,2.61,-.798,.215,"fff1ca")
	placard("BusShelter","县客运公司      乘 车 示 意 图",-4.09,2.122,-2.716,.117,"f6edcc")
	for i in 3:placard("BusShelter",["12","7","23"][i],-5.899,1.212+.323*i,-2.691,.092,"283e38")
	placard("BusShelter","7  路",-2.47,1.894,-.924,.166,"ffedcb")
	placard("BusShelter","县    中",-2.47,1.637,-.93,.101,"352d23")
	for k in 3:
		placard("BusShelter",["往  老书店","首班   05:40","末班   19:30"][k],-2.47,1.495-.107*k,-.936,.064,"30281f")
	placard("Road","县\n第\n一\n中\n学",1.26,1.98,-4.38,.324,"362e27")
	placard("Road","东\n门",7.14,1.98,-4.38,.287,"362e27")
	placard("Closure","施 工 告 知 书",4.2,1.9,-4.559,.093,"ffebce")
	placard("Closure","旧教学楼拆除工程\n\n明日起封闭施工\n\n二〇〇六年六月",4.2,1.397,-4.561,.094,"413b33")
	placard("Cart","烤  冷  面",3,1.827,-1.37,.17,"ffe6b9")
	placard("Cart","鸡蛋  ·  火腿    三元一份",3,.67,-1.163,.109,"802e1a")
	placard("PhotoDay","县 第 一 中 学    二 〇 〇 二 届 毕 业 留 念",4,2.57,-2.565,.223,"f9dfad")
	placard("Ruins","今 天 谁 值 日",49.52,1.91,-4.687,.194,"99a48d")

func set_board(title,sub,duty):
	for text in board:
		if text.position.x>1.5: text.text=duty
		elif text.position.y>1.8: text.text=title
		else: text.text=sub

func page_date(month,day,weekday,headline):
	for k in calendar:
		calendar[k].text={"冬 日 来 信":headline,"十二月    12":month,"12":day,"星期五":weekday}[k]

func scene(g,id):
	g.spring.rows.leave(g)
	if is_instance_valid(register):
		register.remove()
		register=null
	g.last_bus.off()
	g.ui.date_card=preload("res://scripts/chapters/seasons.gd").arrival(id)
	g.ui.date_time=4.
	var road=id in ["bus","ride","camera","lastdesk"]
	street.visible=road
	world.visible=not road
	g.girl.visible=id in ["newmate","duty","ride","girl","camera"]
	g.girl.following=true
	g.girl.hold_item="book" if id=="girl" else ""
	g.dad.hide()
	g.late=id!="girl"
	world.book.visible=id=="girl"
	world.orange.visible=id=="girl"
	grade.visible=id=="rank"
	scores.hide()
	autumn.arrange(id)
	if not road:world.set_month({"newmate":9,"duty":10,"rank":11}.get(id,12))
	if id=="girl": world.arrange_fruit(false)
	g.ui.lens.set_shader_parameter("fright",0.)
	g.ui.lens.set_shader_parameter("cold",.0)
	g.snd.air.volume_db=-22
	g.snd.hum.volume_db=-39
	world.env.ambient_light_energy=.44
	world.env.ambient_light_color=Color("d2d4c6")
	world.env.background_color=Color("ffeace")
	world.env.fog_light_color=Color("b2b8ac")
	world.env.fog_density=.012
	world.sun.rotation=base_sun
	world.fan_setting=0.
	summer.enter(g,id)
	g.girl.carry(id in ["ride","camera"])
	world.enamel.set_shader_parameter("breeze",.86 if id in ["camera","newmate","duty","bus"] else 0.)
	world.sun.light_color=Color("ffdbab")
	world.sun.light_energy=1.21
	world.glass.set_shader_parameter("dusk",0.)
	for light in world.tubes: light.light_energy=.29
	keylight.visible=id=="bus"
	cold_lamp.visible=id=="bus"
	station.visible=id=="bus"
	rush.hide()
	desks.hide()
	for part in blocks:
		var on=(id=="lastdesk")==(part in ["Ruins","LastDesk","Ticket"])
		if part=="JuneLeaves": on=id in ["bus","camera"]
		if part in ["Cart","Bicycle"]: on=id=="ride"
		if part=="PhotoDay": on=id=="camera"
		if part=="Closure": on=id=="bus"
		blocks[part].visible=on
		labels[part].visible=on
	for hit in labels.snack_hit: hit.set_deferred("disabled",id!="ride")
	for hit in labels.photo_hit: hit.set_deferred("disabled",id!="camera")
	if motor==null:
		motor=world.sun.duplicate()
		street.add_child(motor)
		motor.directional_shadow_max_distance=46
	motor.look_at(motor.global_position+Vector3(.84,-.72,-.35),Vector3.UP)
	motor.light_color=Color("ffdfac")
	g.resale.stand.show_at(g,id=="camera")
	g.last_bus.lane.present(g,id in ["bus","ride","camera"])
	motor.light_energy=.79
	match id:
		"bus":
			motor.light_energy=.23
			motor.light_color=Color("a1bdff")
			world.env.background_color=Color("566582")
			world.env.fog_light_color=Color("515c73")
			world.env.fog_density=.043
			world.env.ambient_light_color=Color("98adc8")
			world.env.ambient_light_energy=.42
			g.ui.lens.set_shader_parameter("cold",.56)
			g.place(Vector3(100.15,0,3.76),Vector3(97.76,1.51,-1.17))
		"newmate":
			page_date("九月","01","星期五","新 学 期")
			set_board("新 学 期   新 气 象","高 二 （ 三 ） 班    二 〇 〇 〇 年 九 月","值日生\n────\n陈小满\n＿＿＿")
			world.sun.light_color=Color("fff1cf")
			g.girl.position=Vector3(-2.1,0,.575)
			g.girl.rotation.y=PI
			g.girl.stand(false)
			g.place(Vector3(1.21,0,-.42),Vector3(-2.13,1.16,.5))
		"duty":
			page_date("十月","13","星期五","我 的 理 想")
			set_board("明 天 交 作 文","《 我 的 理 想 》    不 少 于 八 百 字","值日生\n────\n陈小满\n远 然")
			g.girl.position=Vector3(-.96,0,4.23)
			g.girl.rotation.y=2.37
			g.girl.stand(true)
			world.sun.light_color=Color("ffb575")
			world.sun.look_at(Vector3(1,-.22,.46),Vector3.UP)
			g.place(Vector3(1.21,0,2.39),Vector3(-.36,1.6,4.57))
		"rank":
			page_date("十一月","10","星期五","我 的 理 想")
			set_board("","","月 考\n────\n家长\n签字")
			world.sun.light_energy=.19
			world.env.ambient_light_color=Color("a9bac4")
			world.glass.set_shader_parameter("dusk",.76)
			g.ui.lens.set_shader_parameter("cold",.74)
			for light in world.tubes: light.light_energy=.99
			g.place(Vector3(-1.21,0,-.42),Vector3(0,1.61,-4.71))
		"ride":
			g.girl.position=Vector3(98.91,0,-.57)
			g.girl.rotation.y=.73
			g.girl.stand(true)
			g.place(Vector3(100.07,0,1.73),Vector3(99,1.04,-1.32))
		"girl":
			page_date("十二月","15","星期五","冬 日 来 信")
			set_board("欢 迎 各 位 家 长","高 二 （ 三 ） 班       ·       二〇〇〇年十二月","值日生\n────\n王  杰\n李  佳")
			g.girl.position=Vector3(-2.1,0,.575)
			g.girl.rotation.y=PI
			g.girl.stand(false)
			g.place(Vector3(1.19,0,3.14),Vector3(-1.25,1,-1))
		"camera":
			g.girl.position=Vector3(102.02,0,-.48)
			g.girl.rotation.y=.55
			g.girl.stand(true)
			g.place(Vector3(103.47,0,4.32),Vector3(104,1.68,-.21))
			motor.light_energy=.71
			world.env.fog_density=.012
			g.graduation.dress(g)
		"lastdesk":
			world.env.fog_sun_scatter=.014
			g.graduation.set_print(g)
			# Same sightline as the teacher pointing out the empty chair six years earlier.
			g.place(Fan.THEN+Vector3(1.21,0,-.42),Fan.THEN+Vector3(-2.13,1.16,.5))
			motor.look_at(motor.global_position+Vector3(1,-.34,.48),Vector3.UP)
			motor.light_energy=.93
			motor.light_color=Color("ffd2a1")
			world.env.fog_density=.016
			world.env.background_color=Color("edb98d")
			world.env.fog_light_color=Color("b49879")
			world.env.ambient_light_color=Color("a4b8c1")
			world.env.ambient_light_energy=.33
			g.mist.hide()
			g.snd.air.volume_db=-17
			g.snd.hum.volume_db=-59

func ticket_sketch():
	# Pencil lines in the plane of the old bus ticket, seen from the aisle.
	var sketch=world.pivot(Vector3(47.78,.809,-.01),labels.Ticket)
	var ink=world.paint("323d4a")
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var lines=[
		[[-12,8],[-12,22],[-5,17],[6,17],[12,22],[13,9],[9,3],[0,2],[-8,3],[-12,8]],
		[[-7,11],[-5,11]],[[5,11],[7,11]],[[-3,7],[1,6],[5,7],[8,9],[6,5],[3,6]],
		[[-7,7],[-16,9]],[[-6,6],[-15,4]],[[8,7],[16,9]],[[8,6],[15,4]]]
	for offset in [0,26]:
		lines.append([[-22+offset,-11],[-15+offset,-6],[-9+offset,-6],[-4+offset,-10],[-9+offset,-14],[-15+offset,-14],[-22+offset,-11],[-26+offset,-7],[-26+offset,-15],[-22+offset,-11]])
		lines.append([[-9+offset,-10],[-8+offset,-10]])
	for path in lines:
		for i in range(1,path.size()):
			var a=path[i-1]
			var b=path[i]
			world.tube(Vector3(-.029-a[0]*.001,0,a[1]*.001),Vector3(-.029-b[0]*.001,0,b[1]*.001),.0016,"323d4a",sketch)

func event(g,cmd):
	match cmd:
		"fish": g.read["fish"]=true
		"ticket_home":
			g.play_lines("ticket_home")
			return true
		"ticket_back":
			g.hold_view(Vector3(147.77,0,-.417),Vector3(147.78,.807,-.01))
			ticket.text="九 点" if g.read.has("fish") else "等 我    ·    好"
			if g.read.has("fish"):
				ticket.position.x+=.035
				ticket_sketch()
			g.timeline.push_front("远然|两条鱼旁边，她添了一只猫。嘴角还露着半条鱼尾巴。" if g.read.has("fish") else "远然|我写的「等我」旁边，有个很小的「好」。")
			g.timeline.push_back("!release")
		"unrank":
			g.results.finish_scene(g)
			desks.hide()
			scores.hide()
			g.ui.lens.set_shader_parameter("fright",.0)
			g.girl.position=Vector3(-2.1,0,.575)
			g.girl.rotation.y=PI
			g.girl.stand(false)
			g.girl.show()
			g.snd.fx("chair",-12)
			for light in world.tubes: light.light_energy=.93
		"bell_back":
			g.snd.fx("bell",-13,.73)
			if not register:
				register=preload("res://scripts/world/gate_paper.gd").new()
				labels.Closure.add_child(register)
				register.install(g,names,gate_copy)
		"corner","drop","inspect_drawing","taller","pass_back","beside":
			return autumn.event(g,cmd)
		"knock_twice":
			if g.phase=="lastglass" and not g.mist.open and g.mist.sill.paired:return false
			var location=g.girl.position+Vector3.UP if g.girl.visible else (g.spots.findname[0] if g.phase in ["rank","findname"] else g.player.position+Vector3(1,1,0))
			g.snd.fx("knock",-11,1.78,location)
			var anim=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			anim.tween_interval(.24)
			anim.tween_callback(func():g.snd.fx("knock",-13,1.96,location))
		"ranks":
			scores.show()
			desks.show()
			g.snd.fx("bell",-12,.6)
			g.ui.lens.set_shader_parameter("fright",.64)
			world.env.ambient_light_color=Color("bec99a")
			for light in world.tubes: light.light_energy=.18
			g.results.begin_scene(g)
		"countdown":
			g.graduation.begin(g)
			return true
		"look_print": g.graduation.reveal(g)
		"photo_reply":
			if g.read.has("byline"): g.timeline.push_front("陈小满|校刊上把咱俩印成一个人了。远陈然满，四个字。")
			elif g.read.has("stapler"): g.timeline.push_front("陈小满|咱俩那张画后来登了。编辑真把作者写成筷子了。")
			if g.heard and g.truth:
				g.timeline.push_front("陈小满|你回我的那张纸我还留着。两个字，正好。占了半张纸。")
			elif g.heard:
				g.timeline.push_front("陈小满|那天你在坡底下，我看见你了。骑太快，没刹住。")
			elif g.truth:
				g.timeline.push_front("陈小满|你爸送来的挂历纸，我画到上个月才用完。")
			else:
				g.timeline.push_front("陈小满|后来你车后座修好了吧？我一直忘了问。")
		"shutter":
			g.graduation.start(g)
			return true
		"from_lens":
			g.graduation.return_glance(g)
			return true
		"turn_gate":
			g.graduation.across(g)
			return true
		"trace":
			g.mist.reparent(g)
			g.mist.position=Vector3(146.14,1.877,1.8)
			g.mist.material_override.set_shader_parameter("haze",Color("b4c3c5"))
			g.mist.enter(true)
			return true
		_:
			if cmd.ends_with("_day") or cmd=="later":
				g.transition(cmd)
				return true
	return false
