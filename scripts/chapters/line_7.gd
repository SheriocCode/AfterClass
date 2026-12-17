extends RefCounted
const TARGETS={
	"seatglass":[Vector3(102.911,1.272,4.687),"坐下看车窗","",1.98],
	"stop":[Vector3(100.466,1.558,3.051),"按下红色下车铃","沿车厢往前，后门边黄杆上有个红色的按钮",2.16],
	"alight":[Vector3(101.18,1.358,2.57),"下车","右手边是敞开的车门，往校门口看",2.336]
}
const LINES={
	"seatglass":["!play_window"],
	"stop":["!request_stop","车内报站|县中，到了。请下车的乘客从后门下车。","远然|我上学那会儿，这个铃就是坏的。","司机|哎，后面那个。县中下不下？",
		"远然|下。","!open_bus","司机|今儿最后一趟。明儿绕行了。"],
	"alight":["!step_out"]
}
const CENTER=Vector3(100,0,3.77)
var body:Node3D
var windows=[]
var doors=[]
var clips=[]
var led
var line
var rolling
var siding
var ping
var overhead
var hum
var lane=preload("res://scripts/world/conductor.gd").new()
var race=preload("res://scripts/play/rail_race.gd").new()


func install(g):
	var w=g.room
	body=w.load_set("Line7")
	g.add_child(body)
	body.process_mode=Node.PROCESS_MODE_PAUSABLE
	body.position=CENTER
	siding=w.solid(CENTER.x,1.385,CENTER.z,10.446,2.77,2.487)
	siding.disabled=true
	var glass=ShaderMaterial.new()
	glass.shader=preload("res://shaders/nightglass.gdshader")
	glass.set_shader_parameter("dust",w.grain_map)
	for key in ["Windows","LeafGlass0","LeafGlass1"]:
		var pane=body.find_child(key,true,false)
		pane.material_override=glass
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		windows.append(pane)
	for i in 2:
		var door=body.find_child("Door"+str(i),true,false)
		windows[i+1].reparent(door)
		doors.append(door)
	w.ink("请  勿  倚  靠",0,1.068,.064,.082,"9a3b28",0,0,doors[0])
	w.ink("小  心  台  阶",0,1.068,.064,.082,"9a3b28",0,0,doors[1])
	led=w.ink("7 路    ·    县 中",.126,2.388,.0,.174,"ff8d55",PI/2,0,body)
	led.shaded=false
	led.font=w.sans
	line=w.ink("终点站    老 书 店",-3.376,2.378,0,.164,"ff8c54",PI/2,0,body)
	line.shaded=false
	overhead=w.ink("请 提 前 按 铃",1.175,2.474,-1.023,.151,"eee0ab",0,0,body)
	w.ink("下 车 铃",.422,1.736,-.716,.051,"fff0be",PI/2,0,body).shaded=false
	w.ink("7     县中    老书店",-5.232,2.439,0,.175,"ff945a",-PI/2,0,body).shaded=false
	w.ink("7    路",5.234,2.433,0,.18,"ffa562",PI/2,0,body).shaded=false
	w.ink("7  路    汽 车 总 站   —   县 中   —   老 书 店",-1.836,2.645,-1.245,.101,"fff1be",PI,0,body).shaded=false
	for s in [-1.,1.]:
		w.ink("A · 03157",5.206*s,.578,.0,.099,"43392d",s*PI/2,0,body)
		w.ink("爱 心 专 座",-1.139,1.931,s*1.164,.112,"ffce81",-s*PI/2,0,body).shaded=false
		w.ink("请为有需要的乘客让座",-1.139,1.776,s*1.164,.065,"ffedc8",-s*PI/2,0,body).shaded=false
		w.ink("紧急出口",3.358,2.359,s*1.159,.072,"ffcf9a",-s*PI/2,0,body).shaded=false
		w.ink("县 客 运 公 司",-1.567,.836,1.246*s,.156,"fff0ce",0 if s>0 else PI,0,body)
	for x in [-3.967,-1.893,.056,2.061,4.202]:
		w.lamp(x,2.421,0,.693,"ffd59c" if x<1. else "ffdeb0",3.411,body)
	for side in [-1,1]:
		w.lamp(-5.297,.81,side*.744,2.91,"fff2b8",5.6,body)
	w.lamp(.231,2.26,.15,.55,"ff621d",1.4,body)
	ping=w.lamp(.52,1.568,-.651,.46,"ff3720",.66,body)
	hum=g.snd.loop("idle",-30.)
	# Inside the moving vehicle, the passenger is constrained to the aisle and step.
	for span in [[.934,1.01,1.322,.092],[.437,-.882,.155,.527],[-2.079,0.,.134,2.356],[4.73,0.,.146,2.29],
			[1.364,.849,6.971,.728],[-.96,-.84,2.751,.712],[3.305,-.882,2.794,.897],[1.102,-1.124,2.046,.151]]:
		clips.append(w.solid(CENTER.x+span[0],1.333,CENTER.z+span[1],span[2],2.438,span[3]))
	g.place(Vector3(103.778,.554,3.758),Vector3(99.136,1.69,3.972))
	lane.before_departure(g)
	g.ui.lens.set_shader_parameter("cold",.24)
	g.phase="stop"
	g.pending="stop"
	g.ui.date_time=0.
	print("LINE7_OK")

func begin(g):
	lane.board(g)
	g.ui.date_time=3.6
	g.ui.date_card="七路末班车    ·    二〇〇六年    六月"
	g.ui.tip("W A S D    走动         F    靠窗坐一会儿",6.4)
	g.snd.fx("brake",-12,.64)
	g.snd.fx("chime",-15)
	g.ui.remember("车内报站","下一站，县中。")
	g.ui.bike_speaker="车内报站"
	g.ui.pedal_text="下一站，县中。"
	g.ui.bike_talk=3.3

func open(g):
	lane.arrive()
	g.locked=true
	g.ui.dot=false
	overhead.text="请 从 后 门 下 车"
	g.snd.fx("airbrake",-11,.99)
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(g.player,"position",CENTER+Vector3(1.187,.554,.073),.016 if g.testing else .612)
	t.parallel().tween_property(g.player,"rotation:y",0.,.016 if g.testing else .679)
	t.parallel().tween_property(g.eye,"rotation:x",-.197,.016 if g.testing else .679)
	for i in 2:
		t.parallel().tween_property(doors[i],"position",Vector3(.086 if i==0 else 2.272,0,-1.282),.027 if g.testing else 1.096)
	await t.finished
	g.snd.fx("door",-14,1.6)
	g.locked=false
	g.ui.dot=true
	g.advance()

func step_out(g):
	g.locked=true
	g.ui.dot=false
	for part in clips: part.set_deferred("disabled",true)
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	var step_time=.016 if g.testing else .373
	t.tween_method(func(c):g.ui.lens.set_shader_parameter("cold",c),.24,.55,step_time)
	t.parallel().tween_property(g.player,"position",CENTER+Vector3(1.164,.55,-.689),step_time)
	t.parallel().tween_property(g.player,"rotation:y",0.,step_time)
	t.parallel().tween_property(g.eye,"rotation:x",-.37,step_time)
	t.tween_callback(func():g.snd.fx("step",-10,.816))
	t.tween_property(g.player,"position",CENTER+Vector3(1.157,.298,-1.271),step_time)
	t.tween_callback(func():g.snd.fx("step",-9,.89))
	t.tween_property(g.player,"position",CENTER+Vector3(1.12,0.,-1.895),step_time)
	t.parallel().tween_property(g.eye,"rotation:x",-.064,step_time)
	t.parallel().tween_property(g.player,"rotation:y",.742,step_time*1.43)
	t.tween_callback(func():g.snd.fx("step",-12,1.04))
	t.tween_property(g.player,"position",Vector3(100.653,0,1.35),step_time)
	await t.finished
	g.locked=false
	g.ui.dot=true
	g.snd.fx("airbrake",-15,1.15)
	g.snd.fx("engine",-11,.962)
	hum.volume_db=-79
	siding.set_deferred("disabled",false)
	rolling=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	for i in 2:
		if i: rolling.parallel()
		rolling.tween_property(doors[i],"position",Vector3(.806+i*.738,0,-1.19),.792)
	rolling.tween_property(body,"position:x",71.,5.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	rolling.parallel().tween_property(siding,"position:x",71.,5.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	rolling.tween_callback(func():
		siding.set_deferred("disabled",true)
		body.hide())
	g.advance()

func off():
	lane.off()
	if not body: return
	if rolling and rolling.is_running(): rolling.kill()
	siding.set_deferred("disabled",true)
	body.hide()
	for shape in clips: shape.set_deferred("disabled",true)
	hum.stop()


func play_window(g):
	g.read["seatglass"]=true
	g.pending="stop"
	g.play_lines("seatglass")

func recall(g,id):
	if not g.read.has("rail_wait"):return
	if id=="looseleaf":
		var n=g.timeline.find("!pass_back")
		if n>0:
			var chat=["远然|把他旁边那个人也画上呗。","陈小满|画不下。","远然|往后挪点儿。","陈小满|再挪就掉地上了。"]
			if g.read.rail_wait:
				chat=["远然|那个人去哪儿了？","陈小满|等会儿就过来了。","远然|你不是擦了吗？","陈小满|他刚刚跑得太快，我得让他等等我。"]
			g.timeline=g.timeline.slice(0,n)+chat+g.timeline.slice(n)
	if id=="duty":
		var n=g.timeline.find("!beside")
		if n>0:
			var extra=["陈小满|你也在车窗上养小人吗？","远然|什么？","陈小满|我家的只跑栏杆。栏杆一断，它就往前跳。"]
			if g.read.rail_wait:extra+=["远然|你那个背红书包？","陈小满|以前是。现在开线了，我拿黄线缝的。"]
			else:extra+=["远然|要是没跳过去呢？","陈小满|落地了呗。下一个路口再上来。"]
			g.timeline=g.timeline.slice(0,n)+extra+g.timeline.slice(n)

func event(g,cmd):
	match cmd:
		"play_window":
			race.begin(g)
			return true
		"request_stop":
			led.text="前 方 到 站"
			led.modulate=Color("ffc794")
			ping.light_energy=1.38
			g.snd.fx("tin",-11,1.08)
		"open_bus":
			open(g)
			return true
		"step_out":
			step_out(g)
			return true
	return false
