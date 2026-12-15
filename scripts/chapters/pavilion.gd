extends RefCounted
# The 2000 playground and the primary school share a track. A flip of the same
# cassette changes the attendance sheet, never the listener's position.
const CENTER=Vector3(310,0,0)
const STONE=Vector3(309.597,.83,-1.56)
const START=Vector3(306.63,0,-7.40)
const TARGETS={
	"soda":[Vector3(314.93,1.19,4.463),"要两瓶桔子汽水","到小卖部去，红篷子下的窗口还开着",2.24],
	"caps":[Vector3(309.615,.937,-1.503),"跟小满弹瓶盖","长亭下，第一张石桌上有两个瓶盖",2.12],
	"player":[Vector3(309.597,.945,-1.55),"拿起随身听","顺着长亭往里走，石桌上传来倒带声",2.24],
	"satchel":[Vector3(306.606,.22,-7.69),"翻开书包上的姓名牌","按 F 换到 B 面，沿着脚印找到起跑线上的书包",2.19],
	"answer":[Vector3(305.04,1.554,-7.42),"替他答到","站到小鞋印的最前头，按 F 换到 A 面，看点名牌",2.66]
}
const ORDER={"erase":"soda","soda":"caps","caps":"proof","home":"player","player":"satchel","satchel":"answer","answer":"roll"}
const LINES={
	"soda":["!counter","小卖部阿姨|要哪样的？","周远|来两瓶桔子的。都起开。","小卖部阿姨|喝完送回来啊。空瓶要收两毛钱一个。",
	"周远|阿姨，盖儿也给我吧。","小卖部阿姨|哟，还玩呢。你上小学那阵儿，天天来捡。","!cut_to_table","赵小满|周远！这边！我画好线啦。"],
	"caps":["!bench","赵小满|学校以前是个小学？","周远|嗯。那阵儿操场还是煤渣的。跑一圈，白鞋变黑鞋。",
	"赵小满|我看他们在这儿弹的。红的归我，蓝的归你。","!lid_view","赵小满|这一道是校门。你得停在门口。过了，算迟到。",
	"周远|你的都过了。","赵小满|哪有。你蹲下看，我这儿还沾着一点粉笔灰呢。","!flick",
	"!bench","周远|擦掉重来。","赵小满|不许擦。今后只要压着线，就算到了。",
	"周远|那我明天可得跟值周老师说一声。","赵小满|你明天还来吗？","周远|明天星期六。",
	"赵小满|我知道。","周远|……来。","赵小满|那明天我请。","!leave_cap",
	"周远|十月份剩下的两个星期六，我们把她攒的一把瓶盖全输给了小学生。","!dawn_day",
	"课代表|周远，把早读那张卷子传过来。快，老师来了。"],
	"player":["!cassette","周远|这是我爸那台随身听。后盖掉了，电池上缠着胶布。",
	"周远|一面写着家长会。另一面，标签底下还透着个「早」字。",
	"校内广播|二年三班，按学号报到。","周远|高二？","校内广播|请各班检查红领巾。","!turn_over"],
	"satchel":["!child_bag","周远|二年三班，周远。那个远字，我把走之写了两遍。",
	"周远|八岁那年，我爸头一回值夜班。早上我在门房等他给我签字。","门卫|来了，来了！你快跑。叔替你拿着书包！",
	"周远|我跑到白线上，刚好打铃。","值周生|你，出来。去长亭底下站着。","周远|后来早读点名，隔着整个操场，我喊了三遍。","!small_foot",
	"小时候的周远|……老师，我在这儿呢。"],
	"answer":["!listen_line","校内广播|第三十六号。","远处的声音|到。","校内广播|第三十七号，周远。","!reply",
	"周远|到。","校内广播|……","!call_child","小时候的周远|到！","周远|第二声比我响。","!yard",
	"校内广播|周远家长，第七排，靠过道。请不要占用其他家长的座位。"]
}
var ground
var part={}
var day
var light
var signpost
var tint
var penlight
var worklight
var tape
var deck=preload("res://scripts/play/deck.gd").new()
var shop_tags
var band=0
var night=false
var lamp_timer=0.
var on_line=false
var lids=preload("res://scripts/play/lids.gd").new()
func make(g):
	if ground: return
	var w=g.room
	ground=w.load_set("Pavilion06")
	g.add_child(ground)
	ground.position=CENTER
	for item in ground.find_children("*","MeshInstance3D",true,false):
		part[item.name]=item
	var autumn=ShaderMaterial.new()
	autumn.shader=preload("res://shaders/locust.gdshader")
	autumn.set_shader_parameter("grain_map",w.grain_map)
	part.October.material_override=autumn
	w.ink("周 远",0,.121,.125,.033,"302725",0,0,part.JuniorSatchel)
	day=w.pivot(Vector3.ZERO,ground)
	for d in [[-3.79,-4.85],[3.77,-7.36],[3.68,-.38],[-3.65,6.27]]:
		w.solid(310.+d[0],1.,d[1],.64,2.,.64)
	for x in [-1.608,1.608]:
		for k in 6:
			var z=3.2-k*3.2
			w.solid(310+x,1.,z,.321,2.,.321)
			if (x<0 and k in [1,2,4]) or (x>0 and k in [2,3]):
				w.solid(310+x,.23,z-1.6,.416,.46,2.874)
	for b in [[0,-.114,-1.2,16.,.212,32.],[-6.13,1,-1.,.122,2.,27.],[6.08,1,-.8,.12,2.,26.],[0,1,10.2,17.,2.,.15],[0,1,-12.48,17.,2.,.18],[5.765,1,4.13,1.882,2.,4.84],[5.28,.334,2.15,1.81,.67,.573],[5.28,.334,6.11,1.81,.67,.573],[-.403,.413,-1.56,1.382,.827,.914],[5.449,.51,8.1,2.342,1.03,1.98],[-4.96,1,-7.45,.261,2.,.242]]:
		w.solid(310+b[0],b[1],b[2],b[3],b[4],b[5])
	for d in [[-3.84,-9.736],[3.87,-2.34],[-3.845,2.155],[3.645,-11.762]]:
		w.solid(310+d[0],1.,d[1],.14,2.,.14)
	for x in [-1.,1.]:
		w.ink("长    亭",0,2.717,-4.8+8.168*x,.218,"ffe6a3",0 if x>0 else PI,0,ground)
	shop_tags=w.pivot(Vector3.ZERO,ground)
	w.ink("小  卖  部",4.679,3.072,4.13,.314,"ffeabd",-PI*.5,0,shop_tags)
	for d in [-1,1]: w.ink("冷\n饮" if d<0 else "文\n具",5.369,1.704,4.13+1.906*d,.316,"ffe6bb",-PI*.5,0,shop_tags)
	w.ink("桔子汽水   伍角\n\n空瓶退还   贰角",5.118,1.186,4.464,.058,"4d3323",-PI*.5,0,shop_tags)
	w.ink("团 结    勤 奋    求 实    进 取",.0,12.75,-25.121,1.092,"b5432b",0,0,ground)
	w.ink("2004",-.318,.8299,-1.231,.021,"5c4d34",.037,-PI*.5,day)
	for i in [-1.,1.]:
		w.ink("桔",-.403+(-.423 if i>0 else -.503),.903,-1.56+(-.168 if i>0 else -.028),.022,"963923",.0,.0,day)
	for k in 6: w.ink(str(k+1),-6.989-k*1.094,.017,-6.77,.698,"e3d7b7",0,-PI*.5,ground)
	light=w.sun.duplicate()
	ground.add_child(light)
	light.directional_shadow_max_distance=38
	worklight=w.lamp(.74,1.773,-.953,.472,"ffe6ad",2.911,day)
	signpost=w.ink("",-4.96,1.506,-7.421,.112,"962e25",0,0,ground)
	penlight=w.lamp(-4.252,2.585,-6.781,.68,"ffe6ad",3.915,ground)
	penlight.shadow_enabled=false
	tint=w.pivot(Vector3.ZERO,ground)
	for d in [[-3.84,-9.736],[3.87,-2.34],[-3.845,2.155],[3.645,-11.762]]:
		var bulb=w.box(d[0],4.559,d[1]+.563,.302,.031,.494,"edffff",tint)
		bulb.material_override=w.light_mat
		w.lamp(d[0],4.42,d[1]+.563,1.92,"bddefb",7.6,tint)
	w.lamp(0.,2.53,-1.61,.793,"96bfea",4.71,tint)
	w.lamp(-3.76,.71,-7.55,.38,"e5bb78",1.991,tint)
	w.lamp(4.524,2.173,4.265,1.591,"d8c189",3.13,tint)
	make_tape(g)
	lids.install(g,part.BlueLid,part.RedLid)
	print("PAVILION_OK ",part.size())
func make_tape(g):
	tape=deck.build(g,ground)
	tape.position=Vector3(-.403,.85,-1.56)
	tape.rotation.y=-.135
	g.room.lamp(-.083,.177,-.048,.38,"ffcf89",.367,tape)

func enter(g,dream):
	make(g)
	var w=g.room
	g.last_bus.off()
	g.term.street.hide()
	g.spring.mark.hide()
	g.dad.hide()
	for n in w.copies:n.hide()
	w.hide()
	g.late=true
	night=dream
	on_line=false
	ground.show()
	g.girl.visible=not night
	g.girl.hold_item=""
	g.girl.carry(false)
	g.girl.position=CENTER+Vector3(-.139,0,-2.326)
	g.girl.rotation.y=-.14
	g.girl.stand(true)
	g.girl.following=true
	g.girl.update_contact()
	day.visible=not night
	tape.visible=night
	part.BlueLid.visible=not night
	part.RedLid.visible=not night
	part.OrangeTwins.visible=not night
	part.WhiteChalk.visible=not night
	w.enamel.set_shader_parameter("breeze",.68)
	g.ui.date_time=4.
	g.ui.date_card="六    第七排     ·    夜间早读" if night else "二    值日生     ·    17:06"
	g.ui.lens.set_shader_parameter("fright",.24 if night else 0.)
	g.ui.lens.set_shader_parameter("cold",.68 if night else 0.)
	g.snd.air.volume_db=-18 if night else -23
	g.snd.hum.volume_db=-31 if night else -60
	if night:
		g.place(CENTER+Vector3(-.308,0,3.753),STONE)
		g.snd.fx("rewind",-8,.625,STONE)
		swap(g,0,false)
	else:
		g.place(CENTER+Vector3(2.416,0,7.798),CENTER+Vector3(-.581,1.749,-1.86))
		part.AttendancePole.hide()
		signpost.hide()
		tint.hide()
		part.Arrival.hide()
		part.JuniorSatchel.hide()
		penlight.hide()
		light.light_color=Color("ffba72")
		light.light_energy=1.17
		light.look_at(light.global_position+Vector3(.923,-.247,.494),Vector3.UP)
		w.env.ambient_light_color=Color("ddd0b1")
		w.env.ambient_light_energy=.457
		w.env.background_color=Color("ffdeb2")
		w.env.fog_light_color=Color("dfbd94")
		w.env.fog_density=.015
		w.env.fog_sun_scatter=.038
		lids.restart()
		g.snd.fx("ring",-17,1.12,CENTER+Vector3(.474,1.,6.97))
func exit(g):
	if ground:
		ground.hide()
		g.ui.band=""
		g.room.show()
		g.room.env.fog_sun_scatter=.085
		g.room.enamel.set_shader_parameter("breeze",0.)
func swap(g,new_band,manual=true):
	band=new_band
	var old=band==1
	var env=g.room.env
	signpost.show()
	part.AttendancePole.show()
	part.Arrival.visible=old
	part.JuniorSatchel.visible=old and not g.read.has("satchel")
	signpost.text="二（三）班\n应到    37" if old else "缺   席\n周   远"
	part.October.visible=old
	part.BikesUnderAwning.visible=not old
	part.TuckShop.visible=not old
	shop_tags.visible=not old
	tint.visible=not old
	penlight.visible=not old
	light.light_color=Color("ffcf9e" if old else "7d9ae0")
	light.light_energy=1.37 if old else .241
	light.look_at(light.global_position+Vector3(-.959,-.311,.277),Vector3.UP)
	env.ambient_light_color=Color("bab795" if old else "92b4dd")
	env.ambient_light_energy=.505 if old else .314
	env.background_color=Color("ffe7b4" if old else "35446d")
	env.fog_light_color=Color("c7ad8a" if old else "455976")
	env.fog_density=.048 if old else .061
	g.ui.lens.set_shader_parameter("fright",.174 if old else .48)
	g.ui.lens.set_shader_parameter("cold",.043 if old else .72)
	g.snd.air.volume_db=-28 if old else -15
	g.snd.hum.volume_db=-48 if old else -30
	if manual:
		g.snd.fx("rewind",-14,2.2 if old else 1.687)
		g.ui.flash=.24
		g.ui.band="B 面     早 读    1992    07:10" if old else "A 面     家长会    2000    00:37"
		g.ui.band_time=3.4
		g.ui.hint_time=0
		g.update_target()
		if g.phase=="answer" and not old and not can_answer(g): g.guide()
func ambient(g,dt):
	if not night:return
	if g.phase=="answer" and band==1 and not g.ui.caption:
		var within=can_answer(g)
		if within and not on_line:
			g.snd.fx("step",-14,.782)
			g.guide()
		elif not within and on_line:
			g.ui.hint_time=0.
		on_line=within
	if tape.visible:deck.turn(-dt*5.62)
	lamp_timer+=dt
	penlight.light_energy=.847+(.082 if sin(lamp_timer*22)>.47 else 0.)
	if lamp_timer>4.86:
		lamp_timer=0.
		if g.phase=="player":g.snd.fx("rewind",-12,.537,STONE)
		else:
			g.snd.fx("knock",-14 if band else -9,.971 if band else .613,START+Vector3.UP)
func can_answer(g):
	var delta=g.player.position-START
	return absf(delta.x)<1.37 and absf(delta.z)<.52
func allowed(g):
	if g.phase=="satchel": return band==1
	if g.phase=="answer": return band==0 and can_answer(g)
	return true
func event(g,cmd):
	match cmd:
		"counter":
			g.hold_view(CENTER+Vector3(3.846,0,4.131),CENTER+Vector3(5.16,1.19,4.409),41.)
			g.snd.fx("tin",-13,1.56)
		"cut_to_table":
			g.place(CENTER+Vector3(3.874,0,4.13),STONE+Vector3.UP*.407)
			g.focusing=false
			g.eye.fov=62.
			g.snd.fx("ring",-17,1.764,STONE)
		"bench":
			g.hold_view(CENTER+Vector3(-.664,0,-.598),CENTER+Vector3(-.154,1.243,-2.254),42.)
		"lid_view":
			lids.look(g)
		"flick":
			lids.begin(g)
			return true
		"leave_cap":
			g.girl.feeling=.868
			g.snd.fx("tin",-11,1.46)
			part.BlueLid.hide()
			g.read["cap"]=true
		"cassette":
			g.hold_view(CENTER+Vector3(-.383,-.387,-1.327),STONE+Vector3(0,.025,.029),31.5)
			g.snd.fx("tin",-13,.58)
		"turn_over":
			g.focusing=false
			g.eye.fov=66.
			tape.hide()
			g.ui.band="A 面     家长会    2000    00:37"
			g.ui.band_time=3.
			g.place(CENTER+Vector3(.793,0,-1.217),START+Vector3.UP)
			g.ui.tip("F    翻到 B 面，找回那个早晨",6.)
		"child_bag":
			g.hold_view(CENTER+Vector3(-3.461,-.927,-7.026),START+Vector3(0,.173,-.257),43.)
			g.snd.fx("paper",-9)
		"small_foot":
			g.eye.fov=54.
			g.focusing=false
			part.JuniorSatchel.hide()
			g.place(CENTER+Vector3(-3.397,0,-6.346),START+Vector3(-.56,.32,0))
			g.ui.tip("往前一步，站在白线上，按 F 换回 A 面",9.)
		"listen_line":
			g.ui.band=""
			g.hold_view(CENTER+Vector3(-3.981,0,-6.151),CENTER+Vector3(-4.949,1.442,-7.402),47.)
			g.snd.fx("bell",-20,.516)
		"reply":
			lids.knock(g,signpost)
			return true
		"call_child":
			g.snd.fx("knock",-9,1.334)
			signpost.text="实 到   37\n缺 席     0"
			g.read["called"]=true
		"down_the_hill":
			if g.read.has("called"):
					g.timeline=["周远|爸，小学那回我在门房等你，你去给我签字，还记得吗？","父亲|我给你签了。你鞋边蹭了一圈白。","周远|那天点名，老师记我没来。","父亲|……那我签的到校时间，怎么没给算上？"]+g.timeline
		"under_desk":
			if g.read.has("cap"): g.timeline.push_front("周远|手往桌板底下一摸，粘着个蓝瓶盖。那点粉笔灰，一碰就掉了。")
	return false
