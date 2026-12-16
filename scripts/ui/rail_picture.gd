extends Node2D
# Ink on the spare leaves of a bus conductor's pad. This canvas is photographed
# by the small SubViewport inside the book, including its bending top sheet.
const Road=preload("res://scripts/play/rail_lines.gd")
const Kid=preload("res://scripts/play/pencil_kid.gd")
const Ink=Color("344961")
const BlueGray=Color("668899")
const Rust=Color("a4432e")
const Paper=Color("eddfbc")
const Tint=Color("8d9f90")
const Lime=Color("eac57b")
var hand
var body
var road
var face="still"
var leaf=0
var t=0.
var home=""
var seen_rail=false

static func canvas(parent,ui):
	var viewport=SubViewport.new()
	viewport.name="RailInk"
	viewport.size=Vector2i(Road.SIZE)
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	viewport.gui_disable_input=true
	parent.add_child(viewport)
	var picture=new()
	picture.hand=ui.press.hand
	picture.body=ui.font
	viewport.add_child(picture)
	return viewport

func set_names(r):
	home="远      陈" if r.has("byline") else ""
	seen_rail=r.get("rail_wait",false)

func paint(kind,i,data):
	road=data
	face=kind
	leaf=i
	t=i/float(Road.LAST)
	queue_redraw()

func ink(points,w=2.2,c=Ink):
	draw_polyline(PackedVector2Array(points),c,w,true)

func mark(x,y,v,h,w=2.24,c=Ink):
	var r=cos(x*.1+v)
	ink([Vector2(x,y),Vector2(x*.72+v*.28+.5*r,y*.72+h*.28+r),Vector2(x*.329+v*.671+r,y*.329+h*.671-.87*r),Vector2(v,h)],w,c)

func patch(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func tone(a,c=Ink):return Color(c,a)

func border(x,y,w,h,c=Ink,b=2.):
	mark(x-2,y,x+w+2,y+1,b,c)
	mark(x+1,y-3,x,y+h+2,b,c)
	mark(x+w,y,x+w-1,y+h,b,c)
	mark(x-1,y+h,x+w+3,y+h-1,b,c)

func ring(x,y,r,w=2.,c=Ink):
	draw_arc(Vector2(x,y),r,.08,TAU-.037,26,c,w,true)

func sun(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1.,true)

func fill(points,c):draw_colored_polygon(PackedVector2Array(points),c)

func words(x,y,s,px,c=Ink,type=false):
	var f=body if type else hand
	draw_string(f,Vector2(x,y),s,0,-1,px,c)

func page():
	patch(0,0,1120,640,Paper)
	for j in 20:
		patch(j*2,0,2.1,640.,tone(.29*(1.-j/20.)*(1.-j/20.),Color("66422a")))
	for i in 13:mark(47,103+i*40,1074,103+i*40,1.56,tone(.197,BlueGray))
	for x in [46,53,1068]:
		mark(x,26,x-1,613,2.1,tone(.41,Rust))
	for j in 40:
		var y=20+j*15
		sun(1098,y,1.91,tone(.39,Rust))
	for j in 3:
		sun(17,71+j*246,6.,Color("79644c"))
		ring(17,71+j*246,7.6,1.7,tone(.6,Color("f9edcd")))
	for j in 127:
		var u=fposmod(j*37.23+31.73*floorf(j/4.),1100.)+10.
		var v=fposmod(j*314.298+7.5,627.)
		mark(u,v,u+1.38+j%10,v+.42,1.23,tone(.109,Color("6c6651")))
	# Hints of the original run number show through from the other side.
	words(78,73,"七 路",43,Rust)
	mark(211,33,211,83,2.,tone(.69,Rust))
	words(237,72,"末 班",35,tone(.71,Rust))
	words(788,68,"县 客 运 站",27,tone(.83,Rust),true)
	var count="0"+str(leaf+1) if leaf<9 else str(leaf+1)
	words(988,72,count,41,Rust,true)
	mark(67,91,1051,91,2.,tone(.667,Rust))
	mark(67,97,1051,97,1.08,tone(.6,Rust))
	words(404,67,"食 品 站   —   县 中",27,tone(.61,Rust),true)

func willow(x,y,k,other):
	var twig=tone(.46 if other else .69,BlueGray)
	mark(x,y,x+11*k,y-269*k,4*k,twig)
	mark(x-1,y-21*k,x-15*k,y-144*k,2*k,twig)
	mark(x-15*k,y-144*k,x+5*k,y-211*k,2*k,twig)
	for j in 19:
		var yy=y-(114+j*7.)*k
		var span=(11+sin(j*.174)*38.)*k
		var v=x+sin(j*4.27)*span
		var q=yy-27*k
		mark(x+9*k,yy+21*k,v,q,2*k,twig)
		for i in 3:
			var a=-.456+.27*i+.061*sin(t*13.+j)
			var tail=Vector2(v,q)+Vector2(a-.16,1.)*(16.+12.*sin(j*1.39))*k
			ink([Vector2(v,q),Vector2(v+a*9.*k,q+6.*k),tail],2.*k,twig)

func wires():
	var pen=tone(.53,BlueGray)
	for x in [181.,902.]:
		mark(x,377,x-5,161,5.7,pen)
		mark(x+6,380,x,162,2.43,pen)
		for j in range(2):
			mark(x-39,176+j*38,x+31,173+j*38,5.,pen)
			for k in [-1,1]:mark(x-2+k*27,177+j*38,x-3+k*27,164+j*38,6.,pen)
	for i in 3:
		var p=[]
		for j in range(-10,50):
			var x=179+j*18.
			var v=fposmod(j/40.,1.)
			p.append(Vector2(x,163+i*18+(73.+11.*i)*v*(1.-v)+sin(.71*j)*.56))
		ink(p,2.,tone(.42,BlueGray))
	for i in range(2):
		var j=3+i*2
		var x=179+j*18.
		var y=163+73.*j/40.*(1.-j/40.)
		ink([Vector2(x-8,y-17),Vector2(x-4,y-6),Vector2(x+6,y-4),Vector2(x-3,y-7),Vector2(x+5,y-13)],3.,Ink)
		sun(x+5,y-12,4.1,Ink)

func bikes():
	for i in 3:
		var x=376.+113*i
		var p=tone(.77,BlueGray)
		ring(x,478,25,2.24,p)
		ring(x+68,478,25,2.24,p)
		for z in [x,x+68]:
			for j in 5:
				var d=Vector2.from_angle(j*.628)*24.
				draw_line(Vector2(z,478)-d,Vector2(z,478)+d,tone(.4,BlueGray),1.,true)
		ink([Vector2(x,478),Vector2(x+35,478),Vector2(x+19,431),Vector2(x+24,444),Vector2(x+60,441),Vector2(x+36,478)],3.2,p)
		ink([Vector2(x+68,478),Vector2(x+55,421),Vector2(x+69,418),Vector2(x+62,414)],3.,p)
		mark(x+9,430,x+28,430,4.,p)
		mark(x+1,477,x+24,443,2.6,p)
		mark(x-17,446,x+21,446,2.7,p)
		ring(x+35,478,8.,2.3,p)
	patch(680,432,46,71,tone(.57,BlueGray))
	border(678,431,50,73,Ink)
	words(686,478,"信",31,Paper)
	patch(685,442,35,4,tone(.86))

func station():
	# A pale wash over brick, three panes, a bicycle shed and a clothesline.
	for x in [55,808]:
		var wall=tone(.34,BlueGray)
		patch(x,302,242,76,tone(.11,BlueGray))
		border(x,302,242,76,wall)
		for j in 5:border(x+17+j*45,318,24,35,wall)
		mark(x,297,x+242,297,5.,wall)
	for row in 6:
		mark(58,512+row*6,1065,510+row*6,1.4,tone(.27,BlueGray))
	willow(90.,448.,.85,true)
	willow(134.,448.,.735,true)
	willow(814.,492.,.993,false)
	willow(857.,493.,.81,true)
	willow(1003.,473.,.934,true)
	wires()
	patch(327,278,427,232,Color("dfd7b8"))
	border(327,278,427,232,tone(.71,BlueGray),2.94)
	for j in range(16):
		for x in [335,717]:
			mark(x,j*13+294,x+27,j*13+294,1.,tone(.42,BlueGray))
			mark(x+(7 if j%2 else 21),j*13+294,x+(6 if j%2 else 20),j*13+305,1.,tone(.42,BlueGray))
	for x in [369,494,617]:
		patch(x,302,89,72,tone(.22,BlueGray))
		border(x,302,89,72,BlueGray,2.74)
		for i in [31,60]:mark(x+i,301,x+i,375,2.,BlueGray)
		mark(x,323,x+89,323,2.,BlueGray)
		mark(x-3,376,x+92,376,3.36,BlueGray)
		mark(x+9,346,x+24,333,2.,Paper)
		mark(x+11,353,x+24,340,1.7,Paper)
	# The two short strokes on the dry towels are Xiaoman's recurring initial.
	for x in [358,724]:mark(x,274,x,206,3.14,BlueGray)
	var string=[]
	for j in 25:string.append(Vector2(358+366*j/24.,212+8.*sin(j*PI/24.)))
	ink(string,2.1,BlueGray)
	for j in 4:
		var x=[403.,456.,578.,683.][j]
		var y=217+2.*sin(PI*j/4.)
		var q=sin(t*10.+j*1.34)*6.-7.
		if j==2:
			var line=[Vector2(x,y),Vector2(x+19,y+3),Vector2(x+33,y),Vector2(x+48,y+15),Vector2(x+36,y+22),Vector2(x+31+q,y+16),Vector2(x+31+q,y+42),Vector2(x+q,y+42),Vector2(x+q,y+17),Vector2(x-13,y+20),Vector2(x-18,y+9),Vector2(x,y)]
			fill(line,Color("f7ebcc"))
			ink(line,2.3,BlueGray)
			mark(x+8,y+20,x+28,y+18,2.,Rust)
			mark(x+10,y+25,x+21,y+24,2.,Rust)
		else:
			var line=[Vector2(x,y),Vector2(x+26,y+1),Vector2(x+27+q,y+31),Vector2(x+q,y+32),Vector2(x,y)]
			fill(line,Color("e1b085") if j==0 else Tint)
			ink(line,1.87,BlueGray)
		mark(x+3,y-3,x+4,y+5,4.,Ink)
		mark(x+22,y-3,x+23,y+6,4.,Ink)
	patch(307,269,461,18,Color("9cafa2"))
	border(307,269,461,18,BlueGray)
	patch(466,257,141,32,Paper)
	border(466,257,141,32,tone(.67,Rust))
	words(486,285,"食 品 站",28,Rust)
	bikes()
	for x in [338,736]:mark(x,410,x-3,507,3.6,BlueGray)
	patch(309,401,448,13,Color("a3b0a5"))
	for j in 42:mark(310+j*10.8,413,312+j*10.8,402,1.56,tone(.77,BlueGray))
	for k in range(2):
		var start=56 if k==0 else Road.across(Road.B)
		var end=Road.across(Road.A) if k==0 else 1063
		patch(start,396,end-start,5.7,tone(.81,Ink))
		mark(start,485,end,486,3.,tone(.83))
		for j in range(1,13):
			var x=start+(end-start)*j/13.
			mark(x,403,x-2,498,2.9,tone(.71,Ink))
			if j%4==2:
				sun(x,420,7.,Rust)
				ring(x,420,8.7,2.,Paper)
	mark(45,566,1068,566,1.51,tone(.67,Rust))

func mother():
	# The sound of the little bell on the handlebars belongs to her.
	if face=="still" or not road or not road.drawn:return
	var zone=road.region()
	var base=[Vector2(626.,268.),Vector2(543.,373.),Vector2(669.,504.)][zone]
	var scale=1. if zone!=1 else .777
	var bob=sin(t*13.)
	draw_set_transform(base,.0,Vector2.ONE*scale)
	patch(-13,-46,27,21,Ink)
	patch(-11,-38,10,37,BlueGray)
	patch(4,-40,9,39,BlueGray)
	mark(-11,-2,-2,-2,5.,Ink)
	mark(5,-2,15,-2,5.,Ink)
	sun(0,-69,13.2,Ink)
	sun(2,-65,10.3,Color("d8a276"))
	sun(-9,-76,6.5,Ink)
	fill([Vector2(-10,-70),Vector2(3,-71),Vector2(7,-76),Vector2(14,-70),Vector2(9,-80),Vector2(0,-81)],Ink)
	var frock=[Vector2(-8,-57),Vector2(10,-57),Vector2(16,-20),Vector2(-15,-20),Vector2(-8,-57)]
	fill(frock,Paper)
	ink(frock,2.2,BlueGray)
	mark(-8,-41,8,-40,3.,Rust)
	mark(-7,-35,3,-34,2.,Rust)
	var wave=smoothstep(.22,.54,t)
	var wrist=Vector2(19+wave*7.*bob,-29.-wave*53.)
	ink([Vector2(9,-53),Vector2(23,-40-19.*wave),wrist],7.8,BlueGray)
	sun(wrist.x,wrist.y,4.84,Color("bb8e6b"))
	mark(-8,-54,-16,-33,6.,BlueGray)
	draw_set_transform(Vector2.ZERO)

func route():
	if not road:return
	var drawn=road.drawn
	var picking=face=="line"
	if picking and not drawn:
		for i in range(20):
			var x=Road.across(Road.A)+22.*i
			mark(x+8,396.,x+16,396.,2.7,tone(.74,Rust))
	if drawn:
		var stroke=[]
		for i in Road.N:stroke.append(road.pos(Road.A+i))
		ink(stroke,9.6,tone(.96,Paper))
		ink(stroke,5.3,tone(.933,Ink))
		for i in range(0,Road.N,3):
			var p=stroke[i]
			mark(p.x-1,p.y+3,p.x+1,p.y+13,2.3,tone(.76,Ink))
	for i in [Road.A,Road.B]:
		var p=road.pos(i)
		sun(p.x,p.y,7.,Rust)
		ring(p.x,p.y,10.9,2.2,Paper)
		if picking:ring(p.x,p.y,15.24,2.51,Rust)

func actors():
	if not road:return
	var marking=face=="mark"
	var moving=face=="run"
	var girl=float(leaf) if moving else 8.
	var boy=road.meet
	var together=moving and girl>boy-3
	var shown=float(boy) if not together else girl+3.
	if moving or marking:
		if marking:
			var point=road.pos(shown)
			ring(point.x,point.y+.89,21.,3.4,Rust)
			mark(point.x,point.y+20.,point.x,546.,1.7,tone(.51,Rust))
			fill([Vector2(point.x-8.,548.),Vector2(point.x,536.),Vector2(point.x+8.,548.)],Rust)
		var turns=clampf((girl-boy+3.)*.57,0.,1.) if moving and leaf<Road.LAST else .0
		if marking and absi(boy-8)<=3:girl=4. if boy>=8 else 12.
		var v=road.pos(shown)
		Kid.draw(self,v,1.253,shown/6.64,.0,turns,false,.0,not together)
	elif face=="line":girl=Road.A-1.
	var hero=road.pos(girl)
	var knee=.0
	if moving:
		var rise=road.level(girl+1)-road.level(girl)
		knee=absf(rise)/51.
	Kid.draw(self,hero,1.269,girl/6.58+.37,knee,1. if moving and leaf<Road.LAST else .0,true)
	if seen_rail:
		mark(hero.x-24,hero.y-59,hero.x-22,hero.y-52,1.96,Lime)
		mark(hero.x-24,hero.y-52,hero.x-17,hero.y-50,2.,Lime)

func legend():
	var text="远然，你家的小人，到哪儿啦？"
	if face=="line":text="笔借你。接到这儿。"
	if face=="mark":text=["你跟我，打一上车就顺路。","到站了。有人在那儿等我。","再往前一站，车上就剩咱俩了。"][road.stop()]
	if face=="run":
		text=["那件褂子，风一吹就鼓。","气窗开着，能闻见刚蒸的馒头。","车棚底下，车铃都按得响。"][road.region()]
		if leaf>Road.B:text=["我往里挪了一下书包。","妈，我跟同桌先走了啊。","师傅，等会儿，后面还有一个。"][road.stop()]
	words(77,611,text,32,Color("304462"))
	if home!="":words(891,608,home,26,tone(.82,Rust))
	else:
		mark(921,591,1004,587,4.,BlueGray)
		mark(924,603,974,600,3.3,BlueGray)

func _draw():
	page()
	station()
	mother()
	route()
	actors()
	legend()
