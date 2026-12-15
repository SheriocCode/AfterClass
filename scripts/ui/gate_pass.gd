extends RefCounted
# The player carries this pass in a soft PVC wallet. One gesture turns the whole
# object, including the insert on its reverse. Hit-testing follows the same hinge.
const Paper=preload("res://scripts/ui/paper_ink.gd")
const CREAM=Color("f2e6c2")
const PINE=Color("175858")
const GRAPHITE=Color("263c40")
const DARK=Color("102e33")
const BRICK=Color("ad3f2a")
const MANGO=Color("f4ba72")
const PEN=Color("314b66")
const WHITE=Color("fff4d7")
const SPOT=Vector2(282,-12)
const SLOT=Vector2(0,-281)
const BACK=Rect2(-247,-311,494,622)
const REVERSE=Rect2(-218,-230,436,492)
const EV=[KEY_ESCAPE,KEY_M,KEY_B,KEY_BACKSPACE,KEY_R,KEY_Q]
const K=["Esc","M","B","退格","R","Q"]
const LABEL=["继续游戏","剧情地图","翻错题本","回到刚才","回到标题","退出游戏"]
var tuner=preload("res://scripts/ui/receiver.gd").new()
var over_freq=false
var position=0.
var reverse=false
var cursor=0
var stamp_time=0.
var stamp="高二（三）班"
var scene_line=""
var note=""
var show_all=false
var actions=[]
var pos=Vector2(-200,-200)
var over_card=false
var hover_t=-1
var secret=false
var admission=""

func open(g):
	position=0.
	reverse=false
	stamp_time=0.
	cursor=0
	over_card=false
	hover_t=-1
	var u=g.ui
	var chapter="序    最后一班车"
	for pair in u.journal.PLACE:
		if g.phase in pair[0].split(" "):
			chapter=pair[2].strip_edges()
			break
	if u.west:chapter="西楼   "+["雨廊","借阅室","广播站","暗房","乒乓球台","水房"][g.west.nearest(g)]
	if u.title:chapter="和平街   末班车"
	scene_line=chapter.replace("   ","   ·   ").replace(" / "," · ")
	if u.side_trip:scene_line+="    /    选读"
	note="乘车须知" if u.title else "下课休息"
	if u.west:note="雨还没停"
	if u.caption!="":note="话说到一半"
	show_all=g.can_browse() or u.title
	actions=[0]
	if show_all:
		actions.append(1)
		if not u.title: actions.append(2)
	if u.can_return: actions.append(3)
	if not u.title:actions.append(4)
	actions.append(5)
	stamp="高二（三）班" if not g.phase in ["dorm","stand","bags","swipe","walkout","camera","goodbye","lastdesk","lastglass"] else "高三（三）班"
	secret=g.phase in ["player","answer","satchel","roll","receipt","rewind"] or g.read.get("west_mix","")=="empty" and u.west or (g.phase=="walkout" and not g.read.has("returned_signal"))
	admission="放学后请从东门出校"
	if g.read.has("knock_twice") or g.read.has("duty"):admission="今天值日，等我两下。"
	if g.read.has("west_card"):admission="下课十分钟，借给你了。"
	if g.phase in ["lastglass","lastdesk"]:admission="六月以后，此证作废。"
	if secret:admission="已离校    21:47" if g.phase=="walkout" else "本人尚未离校"
	pos=u.get_local_mouse_position()
	over_freq=false

func advance(dt):
	if tuner.active:tuner.advance(dt)
	var target=1. if reverse else 0.
	position=move_toward(position,target,dt*3.64)
	stamp_time+=dt

func lean():
	return .091+sin(stamp_time*1.67)*.013+sin(stamp_time*6.)*.067*exp(-stamp_time*4.)+sin(PI*position)*.036

func hinge(u):
	var angle=lean()
	var fix=u.size*.5+SPOT+SLOT
	var axis=maxf(.023,absf(cos(PI*position)))
	var scale=Vector2(axis,1.-.046*sin(PI*position))
	var o=fix-(SLOT*scale).rotated(angle)
	return Transform2D(angle,scale,0.,o)

func center(u,id):
	var i=actions.find(id)
	var n=actions.size()
	var step=minf(75.,343./(n-1))
	return u.size*.5+Vector2(-583,128+(i-(n-1)*.5)*step)

func zone(u,id):
	return Rect2(center(u,id)+Vector2(-28,-38),Vector2(425,65))

func hit(u,mouse):
	var delta=mouse-u.size*.5
	over_freq=Rect2(-637,334 if show_all else 283,455,65).has_point(delta)
	if over_freq:
		over_card=false
		return KEY_F8
	over_card=BACK.has_point(hinge(u).affine_inverse()*mouse) or Rect2(u.size*.5+Vector2(39,326),Vector2(518,92)).has_point(mouse)
	for id in actions:
		if zone(u,id).has_point(mouse):
			cursor=actions.find(id)
			return EV[id]
	if over_card:
		if position>.98:
			var q=hinge(u).affine_inverse()*mouse
			for n in 6:
				if setting_zone(n).has_point(q):
					hover_t=n
					# A click on 开 or 关 selects that state. The label toggles it.
					if n==5 and q.x>52. and u.dim_flash==(q.x<111.):return 0
					if n<3 and q.y>94.:
						var on=[u.film,u.bob,u.get_window().mode==Window.MODE_FULLSCREEN][n]
						if on==(q.x<setting_zone(n).get_center().x):return 0
					return [KEY_F6,KEY_F7,KEY_F11,KEY_MINUS,KEY_EQUAL,KEY_F9][n]
		return KEY_F
	return 0

func respond(g,event,k,click):
	if tuner.active:return tuner.respond(g,event,k)
	var u=g.ui
	var right=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT
	if event is InputEventMouse and (pos!=event.position or click):
		pos=event.position
		hover_t=-1
		var command=hit(u,pos)
		if click:k=command
	if k==KEY_F8:
		tuner.open(g)
		return -1
	if k in [KEY_F,KEY_TAB,KEY_LEFT,KEY_RIGHT] or right:
		reverse=not reverse
		hover_t=-1
		u.journal.rustle()
		return -1
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		cursor=posmod(cursor+(1 if k in [KEY_S,KEY_DOWN] else -1),actions.size())
		return -1
	if k==KEY_ENTER:k=EV[actions[cursor]]
	if k==KEY_I:k=KEY_B
	if k in [KEY_M,KEY_B]:
		if not EV.find(k) in actions:return -1
		g.pause_game(false)
	return k

func cardrect(u,r,c,radius=7.):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(roundi(radius))
	s.corner_detail=7
	u.draw_style_box(s,r)

func polygon(u,points,c):
	u.draw_colored_polygon(PackedVector2Array(points),c)

func cord(u,fix):
	var d=u.press
	var drop=-fix.y-61.
	for s in [-1.,1.]:
		var end=Vector2(s*125.+51.,drop)
		var start=Vector2(0,-58)
		var dir=(end-start).normalized()
		var n=dir.orthogonal()
		d.rule(u,start+Vector2(9,5),end+Vector2(9,5),Color("07111b51"),42.)
		d.rule(u,start,end,Color("183c3e"),39.)
		d.rule(u,start,end,Color("22645e"),34.)
		for j in [-1.,1.]:
			d.rule(u,start+n*j*14.2,end+n*j*14.2,Color("d4b46e"),1.7)
		for j in range(3,int(start.distance_to(end)),4):
			var at=start+dir*j
			d.rule(u,at-16*n,at+16*n+dir*1.3,Color("c4e3ce21"),1.)
		u.draw_set_transform(fix+start+dir*39.,dir.angle(),Vector2.ONE)
		d.print_ink(u,"北  城  一  中    ·    2022",Vector2(-7,6),16,Color("f7e4bbca"),d.narrow)
		u.draw_set_transform(fix)
	cardrect(u,Rect2(-22,-87,44,54),Color("18282e"),7)
	cardrect(u,Rect2(-19,-85,38,49),Color("b59767"),6)
	cardrect(u,Rect2(-15,-82,30,41),Color("745738"),5)
	cardrect(u,Rect2(-14,-83,28,38),Color("163034"),5)
	d.rule(u,Vector2(-17,-74),Vector2(17,-74),Color("d9c589"),6.)
	d.rule(u,Vector2(-14,-72),Vector2(6,-72),WHITE,1.6)
	cardrect(u,Rect2(-25,-98,50,26),Color("1d3335"),5)
	d.rule(u,Vector2(-21,-94),Vector2(21,-94),Color("65837a"),1.6)
	cardrect(u,Rect2(-16,-51,32,58),Color("171d21"),7)
	cardrect(u,Rect2(-13,-50,26,52),Color("bca375"),6)
	d.rule(u,Vector2(-10,-48),Vector2(-10,-31),Color("fff3bb"),2.)
	u.draw_set_transform(Vector2.ZERO)

func wallet(u):
	var d=u.press
	for i in range(4):cardrect(u,Rect2(BACK.position+Vector2(7+2*i,12+i),BACK.size).grow(i*3.),Color("03121a20"),27)
	cardrect(u,BACK,Color("9fc5b8c5"),23)
	cardrect(u,BACK.grow(-2.),Color("315254c4"),21)
	cardrect(u,BACK.grow(-5.),Color("66878484"),18)
	cardrect(u,BACK.grow(-9.),Color("183d40a4"),14)
	var line=Color("f2f6cee9")
	d.rule(u,Vector2(-224,-307),Vector2(210,-307),Color(line,.65),1.6)
	d.dashed(u,Vector2(-239,-251),Vector2(-239,280),Color(line,.44),1.8,3.)
	d.dashed(u,Vector2(239,-251),Vector2(239,280),Color(line,.44),1.8,3.)
	for y in [-258,296]:d.dashed(u,Vector2(-222,y),Vector2(222,y),Color(line,.51),1.2,3.6)
	cardrect(u,Rect2(-228,-246,456,534),Color("121e26b0"),12)
	cardrect(u,Rect2(-228,-249,456,532),CREAM,12)
	# Riveted channel in the sleeve above the removable insert
	cardrect(u,Rect2(-56,-293,112,23),Color("c5d4ab"),12)
	cardrect(u,Rect2(-55,-292,110,20),Color("0d222b"),11)
	cardrect(u,Rect2(-39,-297,78,30),Color("23212168"),6)
	cardrect(u,Rect2(-15,-339,30,62),Color("3e4d49"),7)
	cardrect(u,Rect2(-12,-337,24,58),Color("caac75"),5)
	d.rule(u,Vector2(-10,-335),Vector2(-10,-295),Color("fff7ca"),2.)
	d.rule(u,Vector2(7,-328),Vector2(7,-282),Color("98774d"),4.)
	for r in [9.,7.,4.]:
		u.draw_circle(Vector2(0,-310),r,Color("684828") if r==9. else (Color("f6d697") if r==7. else Color("b18d54")))
	u.draw_circle(Vector2(-2,-312),2.8,WHITE)

func panorama(u):
	var d=u.press
	var rng=RandomNumberGenerator.new()
	rng.seed=237
	# Two screen-printed hillsides, space between the mountains and the eaves.
	var rust=Color("ce623f")
	var forest=Color("47817b")
	var blue=Color("83a697")
	var frame=Color("efdaa8")
	var edge=PINE
	if secret:
		rust=Color("c32926")
		forest=Color("515c65")
		blue=Color("858988")
		edge=Color("243a4b")
	d.box(u,Vector2(-218,-139),Vector2(436,170),frame)
	var sun=Vector2(108,-68)
	u.draw_circle(sun,49.,rust,true,-1.,true)
	for i in range(9):
		var y=-51+i*5
		d.rule(u,Vector2(56,y),Vector2(156,y),frame,1.65)
	for i in range(15):
		var point=Vector2(rng.randf_range(-186,147),rng.randf_range(-118,-64))
		if absf(point.x-108.)<65:continue
		d.rule(u,point,point+Vector2(rng.randf_range(14.,59.),0),Color("fbf0c384"),rng.randf_range(1.1,3.))
	for j in 2:
		var pts=[Vector2(-218,28)]
		for i in range(110):
			var x=i*4.-218.
			var y=-36+22*j-absf(x)*.18+sin(x*.028+j)*8.7+cos(x*.17)*1.67+rng.randf_range(-2,2.1)
			pts.append(Vector2(x,y))
		pts.append(Vector2(218,28))
		polygon(u,pts,blue if j==0 else forest)
	# The school's front staircase, clock and the row of north windows.
	for side in [-1,1]:
		var x=side*106-71
		d.box(u,Vector2(x,-39),Vector2(142,75),edge)
		for i in range(3):
			d.box(u,Vector2(x-2,-42+22*i),Vector2(146,3),frame)
			for j in range(9):
				if secret and i==2:continue
				var windows=Vector2(x+7+j*15,-36+i*22)
				d.box(u,windows,Vector2(9,12),CREAM)
				d.box(u,windows+Vector2(4,0),Vector2(1,12),edge)
		d.rule(u,Vector2(side*36,-40),Vector2(side*36,30),frame,2.)
	for i in range(3):
		d.box(u,Vector2(-35+6*i,-67-7*i),Vector2(70-12*i,101),edge)
	u.draw_circle(Vector2(0,-52),12.,CREAM,true,-1.,true)
	d.rule(u,Vector2(0,-61),Vector2(0,-51),edge,2.3)
	d.rule(u,Vector2(0,-51),Vector2(7,-49),edge,2.3)
	d.rule(u,Vector2(0,-82),Vector2(0,-114),edge,1.8)
	polygon(u,[Vector2(1,-113),Vector2(21,-109),Vector2(21,-98),Vector2(1,-102)],rust)
	for x in range(-2,3):
		d.box(u,Vector2(x*12-3,-28),Vector2(5,54),frame)
	for y in range(2):d.box(u,Vector2(-28,-34+y*4),Vector2(56,1.7),frame)
	for i in range(16):
		var x=float([-195,-179,-166,-148,-128,-96,-86,-68,71,86,102,138,157,169,187,204][i])
		var h=rand_height(x,i)
		var pts=[]
		for y in range(24):
			var k=y/23.
			var w=(2.+8.*sin(PI*k)**.63)*rng.randf_range(.79,1.17)
			pts.append(Vector2(x+w,25-h*k))
			pts.push_front(Vector2(x-w,25-h*k))
		polygon(u,pts,DARK)
		d.rule(u,Vector2(x,31),Vector2(x,25.-h*.81),Color("a9b08c"),1.4)
	for i in range(9):
		var x=i*10-81
		var y=-102+sin(i*PI*.43)*6+i*1.04
		if i in [2,5,8]:continue
		u.draw_polyline(PackedVector2Array([Vector2(x-5,y-2),Vector2(x,y+1),Vector2(x+5,y-3)]),edge,1.5,true)
	d.box(u,Vector2(-218,23),Vector2(436,12),DARK)
	for i in range(3):
		d.box(u,Vector2(-22-i*7,21+i*5),Vector2(44+i*14,2),CREAM)

func rand_height(x,i):
	return maxf(23.,absf(x)*.69-14.+24.*sin(i*.417+1.791))

func front(u):
	var d=u.press
	d.box(u,Vector2(-218,-239),Vector2(436,101),PINE)
	# Field badge: the crease of the exercise book also traces two mountains.
	var p=Vector2(-173,-190)
	for r in [31.,27.]:u.draw_arc(p,r,0,TAU,48,CREAM,1.3,true)
	for j in [-1,1]:
		for i in range(3):
			var pts=[p+Vector2(0,17-i*4),p+Vector2(9*j,12-i*4),p+Vector2(20*j,9-i*4)]
			u.draw_polyline(PackedVector2Array(pts),CREAM,1.9,true)
		d.rule(u,p+Vector2(2*j,2),p+Vector2(13*j,-14),CREAM,2.5)
		d.rule(u,p+Vector2(13*j,-14),p+Vector2(17*j,-6),CREAM,2.5)
	u.draw_circle(p-Vector2(0,11),5.,Color("f2b469"))
	d.print_ink(u,"北 城 一 中",Vector2(-126,-185),33,WHITE,d.hand)
	d.print_ink(u,"B E I C H E N G     N° 1",Vector2(-125,-162),12,Color("e2dca9"),d.mono)
	d.print_ink(u,"通 校 证",Vector2(192,-175),43,WHITE,d.sign,2)
	panorama(u)
	d.print_ink(u,"2022 届",Vector2(-190,82),24,PINE,d.sign)
	d.rule(u,Vector2(-94,62),Vector2(-94,86),PINE,1.5)
	d.print_ink(u,stamp,Vector2(-77,82),22,PINE,d.header)
	d.print_ink(u,"姓 名",Vector2(-189,149),22,GRAPHITE,d.narrow)
	d.rule(u,Vector2(-118,159),Vector2(62,159),Color(PINE,.66),1.29)
	d.print_ink(u,"周 远" if not secret else "第 37 名",Vector2(-30,148),45,GRAPHITE if not secret else BRICK,d.hand,1)
	d.print_ink(u,admission,Vector2(-190,200),22,PEN,d.hand)
	# A two-colour embossed registration mark over the line of blue ballpoint.
	var q=Vector2(132,146)
	for r in [62.,57.]:u.draw_arc(q,r,0.,TAU,62,Color(BRICK,.83),2.66 if r>60. else 1.44,true)
	var badge="北城一中学生处"
	for i in badge.length():
		var a=(i-3)*.422-.201
		var m=Vector2(sin(a),-cos(a))
		u.draw_set_transform_matrix(hinge(u)*Transform2D(a,q+m*45.))
		d.print_ink(u,badge[i],Vector2(0,6),16,BRICK,d.header,1)
	u.draw_set_transform_matrix(hinge(u)*Transform2D(-.201,q))
	var star=[]
	for j in range(10):
		star.append(Vector2(0,-21 if j%2==0 else -9).rotated(j*PI/5))
	polygon(u,star,Color(BRICK,.84))
	d.print_ink(u,"验    讫" if not secret else "未    归",Vector2(0,38),17,BRICK,d.header,1)
	u.draw_set_transform_matrix(hinge(u))
	d.rule(u,Vector2(-211,218),Vector2(211,218),Color(PINE,.54),1.4)
	var x=-196
	for i in range(62):
		if x>18:break
		var w=[1,2,4,1,1,3,3,2,2,1,2,1,4][(i*i+7*i+3)%13]
		d.box(u,Vector2(x,231),Vector2(w,27 if i%7 else 30),GRAPHITE)
		x+=w+1+(i*5%3)
	d.print_ink(u,"BC  ·  1903037",Vector2(195,251),20,GRAPHITE,d.mono,2)

func setting_zone(n):
	if n==5:return Rect2(-203,-132,409,40)
	if n<3:return Rect2(-213+n*141,54,141,76)
	return Rect2(33+(n-3)*88,142,79,58)

func reverse_side(u):
	var d=u.press
	d.print_ink(u,"持 证 须 知",Vector2(0,-190),29,PINE,d.header,1)
	d.rule(u,Vector2(-204,-176),Vector2(204,-176),PINE,1.85)
	d.print_ink(u,"一、本人使用，请勿转借。",Vector2(-194,-141),22,GRAPHITE,d.narrow)
	d.print_ink(u,"F9    减少闪光",Vector2(-184,-108),23,BRICK if hover_t==5 else PEN,d.hand)
	d.print_ink(u,"开     关",Vector2(111,-108),22,PEN,d.hand,1)
	Paper.oval(u,Vector2(82 if u.dim_flash else 140,-116),39,32,BRICK,1.64,.193)
	# Someone has pasted a leaf of an English exercise book over the regulations.
	var torn=[Vector2(-215,-95),Vector2(217,-84),Vector2(216,253)]
	for j in range(43):torn.append(Vector2(205-10*j,255-2*cos(j*1.78)+sin(j)*2))
	polygon(u,torn,Color("f0eeda"))
	for j in 10:
		var y=-59+j*32
		d.rule(u,Vector2(-211,y),Vector2(210,y),Color("8eaba589"),1.04)
	d.rule(u,Vector2(-193,-91),Vector2(-193,244),Color("d97b6496"),1.4)
	for j in range(2):
		var q=Vector2(-155+j*309,-88+5*j)
		u.draw_set_transform_matrix(hinge(u)*Transform2D(.16-.35*j,q))
		d.box(u,Vector2(-46,-14),Vector2(92,28),Color("d2b77399"))
	u.draw_set_transform_matrix(hinge(u))
	d.print_ink(u,"WASD  走动      鼠标转头，右键近看",Vector2(-181,-27),23,PEN,d.hand,0,0,376)
	d.print_ink(u,"E  或左键互动     H  想想往哪走",Vector2(-181,5),23,PEN,d.hand,0,0,383)
	d.print_ink(u,"Tab  回看对话       X  去西楼 / 回来",Vector2(-181,37),23,PEN,d.hand,0,0,381)
	for j in 3:
		var z=setting_zone(j).get_center()
		var a=["F6","F7","F11"][j]
		var b=["旧镜头","晃动","全屏"][j]
		var on=[u.film,u.bob,u.get_window().mode==Window.MODE_FULLSCREEN][j]
		var c=BRICK if hover_t==j else PEN
		d.print_ink(u,a+"  "+b,z-Vector2(0,6),22,c,d.hand,1)
		d.print_ink(u,"开    关",z+Vector2(0,26),22,c,d.hand,1)
		Paper.oval(u,z+Vector2(-25 if on else 24,18),37,34,BRICK,1.63,-.132)
	d.print_ink(u,"灵敏度  "+str(roundi(u.sensitivity*100))+"%",Vector2(-171,179),23,PEN,d.hand)
	for j in range(2):
		var p=setting_zone(3+j).get_center()
		var col=BRICK if hover_t==3+j else PEN
		Paper.oval(u,p,53,41,col,1.49,.16)
		d.rule(u,p-Vector2(10,0),p+Vector2(10,0),col,2.7)
		if j==1:d.rule(u,p-Vector2(0,10),p+Vector2(0,10),col,2.7)
	d.print_ink(u,"捡到请交给靠窗第三排的赵小满。",Vector2(0,232),22,BRICK,d.hand,1,0,385)

func sheen(u):
	var d=u.press
	u.draw_texture_rect(u.grain,Rect2(-223,-245,446,523),false,Color(.45,.363,.278,.119))
	polygon(u,[Vector2(-231,-228),Vector2(-192,-256),Vector2(134,-256),Vector2(-231,-109)],Color("fbfff413"))
	polygon(u,[Vector2(235,126),Vector2(235,166),Vector2(-145,297),Vector2(-223,297)],Color("fbfff40c"))
	for t in range(3):
		var p=Vector2(-231,-49+5*t)
		d.rule(u,p,p+Vector2(36+t*17,-14.-t*6),Color("fffcdb35"),1.4)
	d.rule(u,Vector2(-229,-250),Vector2(-229,267),Color("ecf9da89"),1.6)
	d.rule(u,Vector2(230,-237),Vector2(230,198),Color("d2e4c08b"),2.)
	d.rule(u,Vector2(-218,287),Vector2(217,287),Color("f7ffe782"),1.75)

func draw(u):
	var d=u.press
	var mid=u.size*.5
	u.draw_texture_rect(d.shadow,Rect2(Vector2.ZERO,u.size),false)
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("071d24a2"))
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.6,u.size.x,u.size.y*.4),false,Color(1.,1.,1.,.76))
	if tuner.active:
		tuner.draw(u)
		return
	var tl=mid+Vector2(-603,-284)
	d.masthead(u,tl,1.08)
	d.seal(u,tl+Vector2(472,42),"暂","离",.85,.058)
	d.print_ink(u,note,tl+Vector2(6,168),25,MANGO,d.sign)
	d.rule(u,tl+Vector2(121,160),tl+Vector2(159,160),Color(MANGO,.75),1.28)
	d.print_ink(u,scene_line,tl+Vector2(179,168),22,d.MINT,d.hand,0,0,360)
	for n in actions:
		var a=center(u,n)
		var chosen=actions[cursor]==n
		var tone=MANGO if chosen else d.CHALK
		var z=a+Vector2(38 if chosen else 0,5)
		var font=d.sign if chosen else d.hand
		var w=d.print_ink(u,"合上通校证" if n==0 and u.title else LABEL[n],z,38 if chosen else 33,tone,font)
		var p=z+Vector2(w+44,-3)
		d.print_ink(u,K[n],p,22,tone if chosen else d.MINT,d.mono if n!=3 else d.narrow)
		if chosen:
			var pts=PackedVector2Array([z+Vector2(-89,-13),z+Vector2(-28,-11),z+Vector2(-54,-24),z+Vector2(-28,-11),z+Vector2(-48,0)])
			u.draw_polyline(pts,MANGO,3.15,true)
			u.draw_polyline(PackedVector2Array([z+Vector2(-2,10),z+Vector2(w*.42,13),z+Vector2(w+8,7)]),MANGO,1.74,true)
			Paper.oval(u,p+Vector2(20 if n in [0,3] else 7,-7),63 if n in [0,3] else 39,39,MANGO,1.49,-.148)
	if not show_all:
		d.print_ink(u,"走动时可用    M   剧情地图     B   错题本",tl+Vector2(4,668),20,d.MINT,d.narrow)
	var fm=mid+Vector2(-548,379 if show_all else 328)
	var fc=MANGO if over_freq else d.MINT
	for r in [9.,16.,24.]:u.draw_arc(fm-Vector2(40,9),r,-.83,.83,13,fc,2.,true)
	u.draw_circle(fm-Vector2(42,9),3.5,fc)
	d.print_ink(u,"F8    听力机   /   音量",fm,24,fc,d.hand)
	var fix=mid+SPOT+SLOT
	u.draw_set_transform(fix)
	cord(u,fix)
	u.draw_set_transform_matrix(hinge(u))
	wallet(u)
	if position<.5:front(u)
	else:reverse_side(u)
	sheen(u)
	u.draw_set_transform(Vector2.ZERO)
	var turn=mid+SPOT+Vector2(-18,392)
	var c=MANGO if over_card else d.CHALK
	d.print_ink(u,"F   翻回正面" if reverse else "F   翻面看按键",turn,24,c,d.hand,1,1)
	var tip=turn-Vector2(117,14)
	u.draw_arc(tip,13.,.82,TAU+.33,24,c,1.85,true)
	u.draw_polyline(PackedVector2Array([tip+Vector2(17,-4),tip+Vector2(12,5),tip+Vector2(5,-1)]),c,1.75,true)
