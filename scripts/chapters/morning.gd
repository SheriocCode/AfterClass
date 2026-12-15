extends RefCounted
# The questions are printed on the page. The clues are the real clock and
# chalkboard viewed from the desk. Nothing expires while a clue is visible.
const Paper=preload("res://scripts/ui/paper_ink.gd")
const TARGETS={"proof":[Vector3(-2.697,.87,.134),"坐下来补上最后一页","靠窗第三排，拿起压着蓝瓶盖的那摞卷子",2.335]}
const LINES={
	"proof":["!sit_exam","周远|最后一页。怎么是我上小学那会儿用的格子纸？",
	"课代表|写快点儿。你后头的人还等着呢。","!exercise",
	"周远|我把卷子递到身后。后面没有人。","!few","赵小满|哎，你把瓶盖按那么紧，纸都破了。",
	"周远|你看，明明七点十分……","赵小满|现在都下早读了。你刚才睡着了？",
	"!breakfast_day","李佳|别着急回去看分儿了。先吃点？",
	"赵小满|我去窗户底下占个座，你想吃啥自己打啊。","值周生|要回班的从东门走，别从打饭的队里头穿。"]
}
const HEADERS=["一、黑板上，今天是哪一年？","二、铃声停下时，长针指着几？","三、早读七点十分开始。周远迟到了几分钟？"]
const OPTIONS=[["2000 年","1992 年","2006 年"],["2","7","12"],["1 分钟","3 分钟","5 分钟"]]
const CORRECT=[1,0,-1]
const EYES=Vector3(-2.763,-.311,.537)
const PAGE=Vector3(-2.732,.839,.118)
const SEAL=Vector2(714,491)
const PENCIL=Vector2(218,490)
const LEFT=Vector2(-461,-363)
var pile
var hidden
var clock
var note
var item=0
var mode=""
var answer=-1
var hits=[]
var again=0
var marks=0
var notice=""
var age=0.
var hover=-1
var cap=SEAL
var pulling=false
var observed=false
func scene(g):
	g.park.exit(g)
	g.term.scene(g,"rank")
	g.ui.date_card="三    月考    ·    早读"
	g.ui.date_time=4.
	g.term.grade.hide()
	g.room.env.ambient_light_color=Color("afbbc4")
	g.room.sun.light_color=Color("d7e2ff")
	g.room.enamel.set_shader_parameter("breeze",.35)
	g.term.set_board("早  读","第  十  一  周      ·      齐   读   课   文","值日生\n────\n周  远")
	var w=g.room
	clock=Vector2(w.hour_hand.rotation.z,w.clock_hand.rotation.z)
	w.hour_hand.rotation.z=-.611
	w.clock_hand.rotation.z=TAU/3.
	pile=w.pivot(Vector3(-2.697,.0,.117))
	w.kit("Practice06")
	w.module("UnendingForms",Vector3.ZERO,pile)
	note=w.ink("随 堂 练 习  37",0,.851,-.086,.016,"393833",.018,-PI*.5,pile)
	hidden=w.ink("一 九 九 二 年",-.196,1.952,-4.709,.29,"ebd99d")
	hidden.shaded=false
	hidden.hide()
	g.place(Vector3(-1.182,0,-.437),Vector3(-2.627,1.117,.227))
	g.snd.fx("bell",-19,1.023)
func event(g,cmd):
	match cmd:
		"sit_exam": sit(g)
		"exercise":
			g.ui.date_time=0.
			g.ui.dot=false
			g.ui.game=self
			mode="answer"
			g.snd.fx("paper",-12)
			age=0.
			if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			return true
		"few":
			g.hold_view(EYES,Vector3(-2.154,1.145,.537),61.)
			g.girl.position=Vector3(-2.1,0,.575)
			g.girl.rotation.y=PI
			g.girl.stand(false)
			g.girl.show()
	return false
func sit(g):
	g.hold_view(EYES,PAGE,61.)
func dispose(g):
	if pile:
		pile.hide()
		hidden.hide()
		g.room.hour_hand.rotation.z=clock.x
		g.room.clock_hand.rotation.z=clock.y
func origin(ui):
	return ui.size*.5+LEFT
func choice(i):
	return Rect2(105+i*251,278,235,62)
func cancel_press():
	pulling=false
func look_up(g):
	var on=mode!="look"
	age=0.
	hover=-1
	g.snd.fx("paper",-13,1.12 if on else .814)
	if not on:
		mode="answer"
		hidden.hide()
		sit(g)
		return
	mode="look"
	observed=true
	if item==0:
		g.term.set_board("","二年（三）班      ·      第 三 册","领读\n────\n周  远")
		hidden.show()
		g.hold_view(EYES,Vector3(-.161,1.838,-4.736),24.)
		g.snd.fx("pipe",-12,.62)
	elif item==1:
		g.hold_view(EYES,Vector3(0,2.965,-4.773),14.)
		g.snd.fx("bell",-15,1.338)
	else:
		g.term.set_board("应 到   37","缺 席     周  远","罚 抄\n────\n一百遍")
		g.hold_view(EYES,Vector3(-.132,1.876,-4.714),26.)
		g.snd.fx("knock",-8,1.08)
func input(g,ev,key,down):
	if mode=="look":
		if key in [KEY_SPACE,KEY_E,KEY_ENTER] or (ev is InputEventMouseButton and ev.pressed):look_up(g)
		return
	if mode!="answer":return
	if key==KEY_SPACE or (ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT):
		cancel_press()
		look_up(g)
		return
	if key==KEY_H:
		notice=["抬头看黑板，留意年份。","钟表上，长的那根才是分针。","小满说过，压线算到。把瓶盖压到横线上。"][item]
		return
	if key in [KEY_E,KEY_ENTER]:
		if item==2:grade(g,-1)
		elif not observed:look_up(g)
		else:grade(g,CORRECT[item])
		return
	if key in [KEY_1,KEY_2,KEY_3]:
		grade(g,key-KEY_1)
		return
	if ev is InputEventMouse:
		var cursor=ev.position-origin(g.ui)
		hover=-1
		for i in range(3):
			if choice(i).has_point(cursor):hover=i
		if down:
			if item==2 and cursor.distance_to(cap)<62:
				pulling=true
			elif hover>=0:
				grade(g,hover)
				return
		if pulling:
			cap=cursor.clamp(Vector2(102,380),Vector2(845,546))
			if ev is InputEventMouseButton and not ev.pressed:
				pulling=false
				if touching():grade(g,-1)
				else:notice="让蓝瓶盖压住横线，再松手。"
func touching():
	return absf(cap.y-PENCIL.y)<45 and absf(cap.x-PENCIL.x)<127
func grade(g,n):
	age=0.
	cancel_press()
	hover=-1
	answer=n
	notice=""
	if n==CORRECT[item]:
		mode="right"
		if item==2:
			cap=PENCIL
			g.snd.fx("flick",-11,.87)
			notice="压线算到。"
			g.read["zero"]=true
		else:g.snd.fx("pencil",-10,1.14)
	else:
		mode="wrong"
		again+=1
		marks+=1
		g.ui.lens.set_shader_parameter("fright",minf(.82,.34+.095*marks))
		g.snd.fx("paper",-10,.54)
		g.snd.fx("knock",-14,.527)
		if item==2:
			notice="迟到。重写一张。"
			g.read["copies"]=mini(999,again)
		else:notice="订正。抬头再看一遍。"
func step(g,dt):
	age+=dt
	if mode=="answer" and item==2 and not pulling:
		var dx=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		if dx!=0.:
			cap.x=clampf(cap.x+dt*dx*342.,126,809)
			cap.y=SEAL.y
			if touching():grade(g,-1)
	if mode=="wrong" and age>.917:
		mode="answer"
		age=0.
		answer=-1
		if item==2:
			g.snd.fx("paper",-10,1.356)
			notice="整张纸，又是这道题。"
			if again>=2:notice="选项里没有零。拿蓝瓶盖试试。"
		else:notice=""
	if mode=="right" and age>(1.06 if item==2 else .673):
		hits.append(answer)
		item+=1
		age=0.
		answer=-1
		again=0
		observed=false
		if item==3:
			g.snd.fx("tin",-17,.737)
			g.read["morning"]=true
			g.ui.dot=true
			g.ui.game=null
			g.ui.lens.set_shader_parameter("fright",.0)
			g.room.env.ambient_light_color=Color("d5cfba")
			g.room.sun.light_color=Color("ffdfae")
			g.room.sun.light_energy=.947
			pile.hide()
			g.hold_view(EYES,Vector3(-2.728,1.173,2.775),53.)
			g.snd.fx("chair",-18,.707)
			mode=""
			if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			g.advance()
			return
		mode="answer"
		if item==1:g.term.set_board("校  对","第  十  一  周","早 读")
		notice=""
		g.snd.fx("paper",-12,.96)
		g.room.env.ambient_light_energy=.438-.061*item
		g.ui.lens.set_shader_parameter("fright",.22*item)

func draw(ui):
	var mid=ui.size*.5
	var h=ui.size.y
	var x=mid.x
	ui.draw_texture_rect(ui.grad,Rect2(0,h-182,ui.size.x,182),false)
	if mode=="look":
		ui.say(["黑板上的日期，变了。","铃声停了。","……我在。"][item],Vector2(x,h-105),27,ui.white,1,true)
		ui.say("空格 / 右键     低头写卷子",Vector2(x,h-54),22,ui.amber)
		return
	ui.draw_rect(Rect2(Vector2.ZERO,ui.size),Color(.025,.041,.055,.245))
	var turn=(1.-smoothstep(0.,.248,age)) if mode=="answer" else 0.
	var start=origin(ui)
	for i in range(mini(marks+2,9),0,-1):
		ui.draw_set_transform(start+Vector2(4*i,4*i),.007*i*(-1 if i%2 else 1),Vector2.ONE)
		Paper.paper(ui,Rect2(0,0,922,638),Color("bcb69f"),false)
	ui.draw_set_transform(start+Vector2(-turn*52.,turn*127.),turn*-.023,Vector2.ONE)
	Paper.paper(ui,Rect2(0,0,922,638),Color("ebe4cb").lerp(Color("d7cbb0"),clampf(.126*marks,0.,1.)))
	Paper.rule(ui,Vector2(61,23),Vector2(0,594))
	for i in 3:
		ui.draw_circle(Vector2(27,105+i*214),6.,Color("918368"))
		ui.draw_circle(Vector2(28,107+i*214),5.,Color("635c4d"))
	for i in 3:Paper.ink(ui,"密封线"[i],Vector2(34,186+119*i),20,Paper.TEAL,true)
	Paper.ink(ui,"县 第 一 中 学    ·    语 文 组" if item==0 else "第 二 小 学    ·    语 文 组",Vector2(108,61),20,Paper.TEAL)
	Paper.ink(ui,"第 37 页     共 37 页" if item<2 else "第 %d 页     共 37 页"%(37+again),Vector2(654,61),21)
	Paper.ink(ui,"早 读 随 堂 练 习",Vector2(483,114),41,Paper.DARK,true)
	Paper.ink(ui,"班级    "+("高二（三）" if item==0 else "二年（三）")+"        姓名    周 远",Vector2(108,161),24,Paper.BLUE)
	Paper.line(ui,104,181,762,Paper.DARK,1.5)
	Paper.line(ui,104,187,762)
	for k in hits.size():Paper.checkmark(ui,Vector2(730.+k*56,149),.815)
	Paper.ink(ui,HEADERS[item],Vector2(108,242),28,Paper.DARK,false,false)
	for i in 3:
		var r=choice(i)
		if hover==i and mode=="answer":ui.draw_rect(r,Color(.28,.45,.36,.115))
		var spot=r.position+Vector2(19,32)
		Paper.ink(ui,"ABC"[i],spot+Vector2(0,9),26,Paper.DARK,true,false)
		Paper.ink(ui,OPTIONS[item][i],spot+Vector2(39,9),29,Paper.BLUE)
		if i==answer:
			Paper.oval(ui,spot,44.,42.,Paper.BLUE)
			if mode=="wrong":
				ui.draw_line(spot-Vector2(24,24),spot+Vector2(29,22),Paper.RED,3.,true)
				ui.draw_line(spot-Vector2(-28,32),spot+Vector2(-22,25),Paper.RED,3.,true)
			elif mode=="right": Paper.checkmark(ui,spot+Vector2(162,0))
	Paper.rule(ui,Vector2(104,367),Vector2(754,0))
	if item<2:
		Paper.ink(ui,"给同桌留个空，等他自己填。",Vector2(131,450),29,Paper.BLUE)
		Paper.ink(ui,"赵小满",Vector2(554,525),26,Paper.BLUE)
		if notice=="":Paper.ink(ui,"订 正 栏",Vector2(127,582),21,Paper.TEAL)
		for i in 3: Paper.line(ui,109,467+65*i,559)
		Paper.blue_lid(ui,SEAL,35)
	else:
		Paper.ink(ui,"门卫记录    07:10   右脚踩线",Vector2(114,427),26,Paper.BLUE)
		Paper.line(ui,110,490,217,Paper.DARK,2.)
		Paper.ink(ui,"分钟",Vector2(353,487),24,Paper.DARK)
		for i in range(mini(again,4)):
			Paper.ink(ui,"我 再 也 不 迟 到 了 。",Vector2(572+8*sin(i*27),418+46*i),23,Color(Paper.RED,.73))
		Paper.blue_lid(ui,cap,41)
		if answer==-1 and mode=="right":
			Paper.checkmark(ui,PENCIL+Vector2(133,64),1.3)
			Paper.ink(ui,"0",PENCIL+Vector2(72,-9),43,Paper.BLUE,true)
	if notice!="":
		Paper.ink(ui,notice,Vector2(110,584),25,Paper.RED)
	ui.draw_set_transform(Vector2.ZERO)
	var help="空格 / 右键  抬头       1  2  3 / 左键  圈选       H  提示       E  帮写"
	if item==2 and (again>0 or age>5.):help="左键拖瓶盖或按 A / D 移动       1  2  3  圈选       H  提示       E  帮写"
	ui.say(help,Vector2(x,h-58),22,ui.white)
