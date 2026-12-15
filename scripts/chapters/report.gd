extends RefCounted
# The staff room is a place on the walk. The same phone and folders appear behind
# the first impossible window, but the extension has become a class rank.
const CENTER=Vector3(260.,0.,0.)
const PHONE=Vector3(2.123,.803,-1.294)
const TARGETS={
	"slip":[Vector3(258.772,.813,-1.201),"拿走自己的成绩条","左边窗下那张办公桌，红笔旁边压着一张小纸条",2.19],
	"extension":[Vector3(262.123,.922,-1.294),"给机修车间打电话","去右边桌上的绿色电话机旁，分机写在便签上",1.883]
}
const ORDER={"findname":"slip","slip":"extension","extension":"ride"}
const LINES={
	"slip":["!show_slip","班主任|你上次二十九，这次三十七。差在哪儿，自己说说。",
	"周远|英语卷子背面还有篇阅读，我没翻过去。",
	"班主任|这个我看得出来。我问你，最近心思都在哪儿？",
	"周远|……","!name_missing","周远|老师，这儿怎么没我名字？",
	"班主任|我知道是你。","班主任|给家里打个电话。四点半以前，让家长来一趟。",
	"周远|我爸在厂里，出来得请假。","班主任|去我桌上打吧。上回留过号，你自己找找。","!pocket"],
	"extension":["!dial","厂总机|机修二班，找谁？","周远|麻烦帮我叫一下……",
	"!pickup","父亲|小远？","周远|爸，你咋知道是我？",
	"父亲|就你，打个电话还得先吸一口气。","父亲|怎么了？",
	["我这回考了第三十七。","爸，你吃上饭没？","thirtyseven","lunch"]],
	"thirtyseven":["父亲|上回不还……","周远|老师让你四点半以前来签个字。",
	"父亲|我找人替会儿。","周远|爸，要不我再去问问……","!receiver_down"],
	"lunch":["!rice","父亲|吃了。","周远|我还没问你吃的啥呢。","父亲|……包子。搁暖气上，一会儿就热。",
	"周远|老师让你四点半以前来签个字。","父亲|知道了。我把包子揣上。","!receiver_down"],
	"rush":["!hang_up","周远|四点二十七，他跑进来，胳膊上还套着蓝袖头。",
	"班主任|您别急，喘口气。从这儿签，家长签名。","!signed","班主任|这儿得签您自己的名。您把孩子名字写上了。",
	"父亲|哎。我重写一张。","班主任|没事，挨着写吧。","!rewrite","周远|他拿手蹭了蹭，想蹭掉钢笔水。",
	"!pocket","!dismissal","赵小满|干吗一直吹那张纸啊？","周远|我爸把我俩的名字签一块儿了，墨还没干。",
	"赵小满|夹我画本里吧。吸点墨，正好给我那棵树添两片叶子。",
	"赵小满|你爸还没走呢。光在楼下捏车闸，就捏了八回。","周远|这么远你都能认出他来？",
	"赵小满|你俩等人的时候，一只手都插在那个根本没有兜儿的地方。",
	"周远|我什么时候等过人了？","赵小满|对。每天都是我等你。",
	"赵小满|哎，明天九点，七路站牌底下。你可别装忘了。","!saturday_day",
	"赵小满|你真骑来了啊。你先别坐，车座上有露水。"]
}
var office
var slip
var surname
var student_name
var parent_name
var smear
var base
var receiver
var cable
var keypad=[]
var lcd
var dialing=false
var number=""
var active_key=-1
var glow
var desk_paper
var slip_holder

func tag(w,msg,at,sz,color,parent,flat=false):
	var t=w.ink(msg,at.x,at.y,at.z,sz,color,0,-PI*.5 if flat else 0.,parent)
	t.shaded=false
	return t

func build(g):
	var w=g.room
	office=w.pivot(CENTER,g)
	office.name="StaffRoom_November14"
	office.process_mode=Node.PROCESS_MODE_PAUSABLE
	w.module("StaffRoom",Vector3.ZERO,office)
	for i in 4:
		w.repeat_module("Radiator",Vector3(-3.989,0,-2.798+i*1.866))
	for x in [-3.54,-2.61,2.718,3.662]:
		w.repeat_module("StaffFiles",Vector3(x,0,-3.414))
	for a in [[-1.6,-1.417],[2.026,-1.417],[-2.043,1.436],[1.978,1.436]]:
		var x=a[0]
		var z=a[1]
		var rear=z>0.
		w.repeat_module("StaffTable",Vector3(x,0,z),PI if rear else 0.)
		w.repeat_module("Bentwood",Vector3(x-.22,0,z+(.785 if rear else -.838)),.24 if rear else PI+.245)
		if x<0.: w.repeat_module("GradeBooks",Vector3(x,0,z),PI if rear else 0.)
		if rear:w.repeat_module("StaffPC",Vector3(x+(.733 if x<0 else -.166),.802,z+.223),3.22)
		w.solid(260+x,.553,z,1.65,1.107,.838)
		w.solid(260+x-.22,.463,z+(.785 if rear else -.838),.534,.937,.534)
	w.flush_modules(office)
	for s in [-1,1]:
		w.solid(260+4.095*s,1.576,0,.192,3.152,7.612)
		w.solid(260,1.576,3.695*s,8.62,3.152,.267)
		w.solid(260+s*3.199,1.,-3.462,2.046,2.,.879)
	for j in 4:w.solid(256.031,.464,-2.798+j*1.866,.294,.94,1.53)
	w.solid(260,-.101,0,8.427,.2,7.548)
	var door=tag(w,"高 二 年 级 组",Vector3(0,2.542,3.641),.094,"f0e9ce",office)
	door.rotation.y=PI
	tag(w,"请 任 课 老 师 核 对 成 绩",Vector3(.045,2.519,-3.535),.146,"efe9cc",office)
	tag(w,"十 一 月",Vector3(2.019,2.502,-3.592),.098,"f5eccf",office)
	tag(w,"10",Vector3(2.019,2.127,-3.599),.329,"88342a",office)
	tag(w,"星  期  五",Vector3(2.019,1.831,-3.6),.066,"353c39",office)
	for i in 11:tag(w,str(i+1)+" 班",Vector3(-1.201+i*.252,2.231,-3.517),.04,"f2dcc2",office)
	var sun=w.sun.duplicate()
	office.add_child(sun)
	sun.look_at(CENTER+Vector3(1,-.291,.787),Vector3.UP)
	sun.light_color=Color("ffcb84")
	sun.light_energy=1.252
	for i in [-1,1]:w.lamp(2.03*i,2.931,-1.313,.486,"b7d3d6",4.5,office)
	glow=w.lamp(-1.337,1.49,-1.678,.09,"ccdbe2",2.63,office)
	setup_slip(g)
	setup_phone(g)
	office.hide()

func setup_slip(g):
	var w=g.room
	desk_paper=w.module("Slip",Vector3(-1.222,.809,-1.188),office,Vector3(-PI*.5,-.13,0))
	slip_holder=w.pivot(Vector3(.071,.011,-.432),g.eye)
	slip_holder.rotation=Vector3(-.089,-.158,.054)
	slip=w.module("Slip",Vector3.ZERO,slip_holder)
	slip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hand=w.module("Grip",Vector3(.141,-.072,.0),slip_holder)
	hand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tag(w,"县第一中学   十一月月考",Vector3(-.072,.051,.0015),.0124,"22291e",slip)
	surname=tag(w,"高二三班   周 远",Vector3(.066,.051,.002),.0121,"202a25",slip)
	var cols=["语文","数学","英语","合计","名次"]
	# The word 'name' is the only thing that moves. The columns stay put.
	for j in 5:
		var x=-.1088+.0544*j
		var s=tag(w,cols[j],Vector3(x,.022,.0014),.0111,"364838",slip)
		s.font=w.sans
		var v=tag(w,["103","94","72","269","37"][j],Vector3(x,.0008,.0017),.0143,"962f24" if j==4 else "323432",slip)
		v.font=w.sans
	tag(w,"家长签字",Vector3(-.09,-.032,.0016),.0121,"344534",slip)
	tag(w,"──────────────",Vector3(.03,-.051,.0017),.012,"526450",slip)
	student_name=tag(w,"周  远",Vector3(-.021,-.032,.0022),.022,"192f52",slip)
	student_name.rotation.z=.143
	# The second signature uses just a shared surname and a tight, running hand.
	parent_name=tag(w,"周 建 平",Vector3(.055,-.033,.003),.019,"233f63",slip)
	parent_name.rotation.z=.09
	smear=w.pivot(Vector3(-.023,-.032,.002),slip)
	for i in 6:
		var striation=w.box(-.007+i*.001,-.006+i*.0014,.0,.058-i*.003,.00052,.0001,"485c73",smear,Vector3(0,0,.237))
		striation.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	slip_holder.hide()

func setup_phone(g):
	var w=g.room
	base=w.pivot(PHONE,office)
	w.module("PhoneDesk",Vector3.ZERO,base)
	w.module("OfficePhone",Vector3.ZERO,base)
	receiver=w.module("Receiver",Vector3.ZERO,base)
	for i in 12:
		var button=w.module("DialCap",Vector3(.004+i%3*.045,.071,-.013+floori(i/3.)*.032),base)
		var t=tag(w,"123456789*0#".substr(i,1),Vector3(0,.0067,0),.017,"22312e",button,true)
		t.font=w.sans
		keypad.append(button)
	lcd=tag(w,"16  05",Vector3(.044,.07,-.074),.022,"1a392b",base,true)
	lcd.font=w.sans
	tag(w,"机 修 二 班",Vector3(-.288,.04,-.048),.023,"313743",base,true).rotation.y=.077
	tag(w,"分 机",Vector3(-.287,.04,-.009),.018,"41453e",base,true).rotation.y=.089
	tag(w,"0 3 7",Vector3(-.289,.04,.043),.039,"783525",base,true).rotation.y=.059
	tag(w,"总  机",Vector3(-.527,.175,-.048),.028,"ceceb4",base)
	cable=w.pivot(Vector3.ZERO,base)
	var old=Vector3(.054,.014,.196)
	for k in 8:
		var d=k/7.
		var pos=Vector3(.055-d*.15,.016+pow(d,2)*.073,.196-.07*d+.012*sin(d*PI))
		if k>0:w.tube(old,pos,.0055,"274941",cable)
		old=pos

func enter(g):
	if not office: build(g)
	g.last_bus.off()
	g.room.visible=false
	g.term.street.hide()
	g.girl.hide()
	g.dad.hide()
	g.ui.date_card="三    月考    ·    高二年级组"
	g.ui.date_time=4.
	office.show()
	var w=g.room
	w.env.fog_density=.014
	w.env.background_color=Color("ffe4b3")
	w.env.fog_light_color=Color("ac9876")
	w.env.ambient_light_color=Color("acc9d6")
	w.env.ambient_light_energy=.389
	g.ui.lens.set_shader_parameter("cold",.19)
	g.ui.lens.set_shader_parameter("fright",0.)
	g.snd.hum.volume_db=-32
	g.snd.air.volume_db=-25
	g.place(CENTER+Vector3(0,0,3.18),CENTER+Vector3(-1.33,1.051,-1.236))
	g.snd.fx("door",-12,.734)
	g.late=true

func dismiss(g):
	office.hide()
	g.term.scene(g,"newmate")
	g.term.page_date("十一月","10","星期五","我 的 理 想")
	g.term.set_board("晚 自 习 照 常","试 卷 订 正     家 长 签 字","值日生\n────\n王  杰\n李  佳")
	g.ui.date_card="三    月考    ·    放学"
	g.ui.date_time=3.41
	g.room.fan_setting=0.
	g.room.enamel.set_shader_parameter("breeze",.15)
	g.room.glass.set_shader_parameter("dusk",.53)
	g.room.sun.light_color=Color("ffba75")
	g.room.sun.look_at(Vector3(1.,-.248,.403),Vector3.UP)
	g.room.env.ambient_light_color=Color("9aadc3")
	g.room.env.ambient_light_energy=.412
	g.hold_view(Vector3(-1.305,0,-.467),Vector3(-2.101,1.071,.57),43.)
	g.snd.fx("chair",-13,.812)
 
func dial(g):
	dialing=true
	g.ui.dial=true
	g.ui.dial_again=false
	g.ui.dot=false
	g.hold_view(CENTER+Vector3(1.996,0,-.826),CENTER+PHONE+Vector3(-.127,.061,.011),26.)
	g.snd.fx("tin",-12,1.24)
	receiver.hide()
	cable.hide()
	number=""
	lcd.text="— — —"
	active_key=-1
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func over(g,point):
	var best=9999.
	var which=-1
	for i in keypad.size():
		var d=g.eye.unproject_position(keypad[i].global_position).distance_to(point)
		if d<best:
			which=i
			best=d
	var dist=g.eye.unproject_position(keypad[0].global_position).distance_to(g.eye.unproject_position(keypad[1].global_position))
	return which if best<dist*.516 else -1

func push(g,i):
	var tone="123456789*0#".substr(i,1)
	var cap=keypad[i]
	var spring=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	cap.position.y=.064
	spring.tween_property(cap,"position:y",.071,.135)
	if i in [9,11]:
		number=""
		lcd.text="— — —"
		g.snd.fx("tin",-20,.79)
		return
	g.snd.fx("digit"+tone,-16)
	number+=tone
	lcd.text=number
	if number.length()==3:
		if number=="037":
			connect_call(g)
		else:
			number=""
			lcd.text="重 拨"
			g.snd.fx("pipe",-16,1.52)
			g.ui.dial_again=true

func connect_call(g):
	dialing=false
	g.locked=true
	g.ui.dial=false
	g.ui.dial_again=false
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.tween_interval(.16)
	t.tween_callback(func():
		g.snd.fx("line",-15)
		lcd.text="3 7")
	t.tween_interval(.63 if not g.testing else .12)
	t.tween_callback(func():
		g.locked=false
		g.ui.dot=true
		g.advance())

func auto_dial(g):
	number=""
	g.locked=true
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	for i in [10,2,6]:
		t.tween_callback(push.bind(g,i))
		t.tween_interval(.22)
	
func controls(g,ev,key,click):
	if key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		auto_dial(g)
		return
	if ev is InputEventMouseMotion:
		active_key=over(g,ev.position)
		for i in keypad.size():
			keypad[i].position.y=.073 if active_key==i else .071
		return
	var n=-1
	if click:n=over(g,ev.position)
	if key>=KEY_0 and key<=KEY_9:n=10 if key==KEY_0 else key-KEY_1
	if key>=KEY_KP_0 and key<=KEY_KP_9:n=10 if key==KEY_KP_0 else key-KEY_KP_1
	if key in [KEY_BACKSPACE,KEY_DELETE]:n=9
	if n>=0: push(g,n)

func event(g,cmd):
	match cmd:
		"show_slip","signed":
			var signed_copy=cmd=="signed"
			g.hold_view(CENTER+Vector3(-1.224,0,-.409),CENTER+Vector3(-1.48,1.301,-1.621),42.)
			g.snd.fx("paper",-12)
			if signed_copy:g.snd.fx("step",-9,.739)
			surname.text="高二三班   周 远" if not signed_copy else "高二三班    ＿＿＿"
			parent_name.hide()
			student_name.visible=signed_copy
			smear.hide()
			desk_paper.hide()
			slip_holder.show()
			slip_holder.position.y=-.13
			var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			t.tween_property(slip_holder,"position:y",.015,.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		"rewrite":
			smear.show()
			parent_name.show()
			g.snd.fx("pencil",-11,.8)
		"name_missing":
			surname.text="高二三班    ＿＿＿"
			g.snd.fx("knock",-15,.79)
			g.ui.lens.set_shader_parameter("fright",.41)
			glow.light_energy=.392
		"pocket":
			slip_holder.hide()
			g.focusing=false
			g.ui.lens.set_shader_parameter("fright",0.)
			g.snd.fx("paper",-11,1.129)
			glow.light_energy=.09
			g.place(CENTER+Vector3(-1.199,0,-.367),TARGETS.extension[0])
		"dial":
			dial(g)
			return true
		"pickup":
			g.hold_view(CENTER+Vector3(2.02,0,-.67),CENTER+Vector3(1.121,1.202,-2.29),45.)
			g.snd.fx("slide",-19,.731)
			g.snd.hum.volume_db=-39
		"rice":g.read["asked_lunch"]=true
		"receiver_down":
			g.play_lines("rush")
			return true
		"hang_up":
			receiver.show()
			cable.show()
			lcd.text="16  27"
			g.hold_view(CENTER+Vector3(-1.244,0,-.358),CENTER+Vector3(-2.309,1.038,-1.632),55.)
			g.snd.fx("chair",-13,1.06)
		"remember_call":
			if g.read.has("asked_lunch"):
				g.timeline.push_front("周远|爸，趁热吃。")
				g.timeline.push_front("父亲|上回你给厂里打电话，我没跟你说。包子揣兜里，跑这一路，全压成饼了。")
			elif g.read.has("extension"):
				g.timeline.push_front("父亲|这回记住了。周远是你。签字得签我的。")
				g.timeline.push_front("周远|爸，今天签的是谁的名？")
	return false
