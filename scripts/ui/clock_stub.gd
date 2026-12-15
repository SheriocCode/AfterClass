extends RefCounted
# The meal time on the stub is a record, not a second opportunity to edit.
const Beat=preload("res://scripts/play/pendulum.gd")
const Bell=preload("res://scripts/audio/clockwork.gd")
const Blue=Color("33566c")
const Ink=Color("24564f")
const Rust=Color("a13b2e")
const NOTES=[
	["一件蓝褂子搭上窗台。","那天我多了十六只钟的活。"],
	["吴姨叫了声爸。","我手里那双筷子也没分开。"],
	["她拿碗挡住脸。","我第一次见她吃得比我还慢。"]]
const RESPONSES=[
	["车间的条子","修表师傅缺个帮手。","我闺女说她有空。","别让她知道我说的。"],
	["赵师傅","替我看看她那边。","一到晌午尽喝面汤，","劝她也多吃两口。"],
	["两个慢的","那天咱俩吃完，","我到后头去洗碗。","你又洗了一遍。"]]
var speaker
var at=-1.

static func back(r):
	if r.has("pouch_tag") and not r.has("noon_voice"):
		return ["领表单的背面","画长的那条是我。","短的那个呢？","还差一公分。"]
	if not r.has("noon_voice"):return ["小满的字","三毛钱先欠着。","钥匙交给周师傅，","下礼拜天来取。"]
	return RESPONSES[Beat.index(r)]

static func note(r):
	var i=Beat.index(r)
	if not r.has("noon_voice"):return ["发条钥匙在我手里。","挂完小黑板，等着听饭铃。"]
	return NOTES[i]

func ring(g,r):
	if at>=.0:
		stop()
		return
	Bell.prepare(g.snd)
	if not is_instance_valid(speaker):
		speaker=AudioStreamPlayer.new()
		speaker.process_mode=Node.PROCESS_MODE_ALWAYS
		g.ui.add_child(speaker)
	speaker.stream=g.snd.bank.mess_bell if r.watch_time<=0 else g.snd.bank.late_bell
	speaker.volume_db=-14.
	speaker.pitch_scale=1.-r.watch_time*.005
	at=.0
	if AudioServer.get_driver_name()!="Dummy":speaker.play()

func step(dt):
	if at<.0:return
	at+=dt
	if at>2.1:stop()

func stop():
	if is_instance_valid(speaker):speaker.stop()
	at=-1.

func label(u,p,s,c,z):
	u.press.print_ink(u,s,p,z,c,u.press.hand,1,0,204.)

func draw(u,r):
	var i=Beat.index(r)
	var p=Vector2(-98.,-6.)
	# Pencil compass line, a red alarm needle and the small missing key.
	for d in [101.,105.]:
		u.draw_arc(p,d,-.16,TAU-.09,56,Color(Ink,.71),1.7,true)
	for n in 60:
		var axis=Vector2(sin(n*TAU/60.),-cos(n*TAU/60.))
		u.draw_line(p+axis*(84. if n%5==0 else 93.),p+axis*97.,Ink,2.3 if n%5==0 else .99,true)
		if n%15==0:label(u,p+axis*66.+Vector2(0,8),str(12 if n==0 else n/5),Ink,25)
	u.draw_line(p,p+Vector2(-26,-41),Blue,4.,true)
	u.draw_line(p,p+Vector2(-61,42),Blue,3.,true)
	var a=r.watch_time*TAU/60.
	var arrow=Vector2(sin(a),-cos(a))
	var swing=.052*sin(at*22.)*exp(-at*2.) if at>=0. else .0
	var tip=p+arrow.rotated(swing)*93.
	u.draw_line(p-arrow*17.,tip,Rust,3.,true)
	u.draw_circle(tip,7.,Rust,false,2.43,true)
	u.draw_circle(p,6.36,Blue,true,-1.,true)
	for edge in [-1.,1.]:
		u.draw_arc(Vector2(-103.+edge*10.,109.),11.22,.02,TAU,16,Blue,2.,true)
		u.draw_line(Vector2(-103+edge*3.56,114.),Vector2(-103+edge*3.56,135.),Blue,2.,true)
	if at>=.0:
		for k in 2:
			var t=at-k*(.173 if i!=2 else .429)
			if t>=.0 and t<1.:u.draw_arc(p,112.+t*37.,-.79,.314,22,Color(Rust,1.-t),2.63,true)
	var left=Vector2(112.,-93.)
	label(u,left,"赵 记 钟 表",Ink,28)
	u.draw_line(left+Vector2(-90,12),left+Vector2(85,13),Ink,1.5,true)
	u.draw_line(left+Vector2(-90,16),left+Vector2(85,17),Ink,.93,true)
	label(u,left+Vector2(-3,61),"取钟人   赵小满",Blue,24)
	label(u,left+Vector2(-8,104),"试铃    "+Beat.DIAL[i],Blue,24)
	label(u,left+Vector2(-1,147),"修 理 费    叁角",Blue,23)
	u.draw_circle(Vector2(142,92),39.,Rust,false,2.25,true)
	u.draw_circle(Vector2(142,92),35.54,Rust,false,1.09,true)
	label(u,Vector2(141,101),"已取",Rust,25)
