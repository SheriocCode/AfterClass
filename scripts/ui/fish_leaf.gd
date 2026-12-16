extends Node2D
# The exercise leaf is projected on a physical board in the classroom.
# The same ink can be drawn over the old match, one stroke at a time.
const Rules=preload("res://scripts/play/grid_fish.gd")
const SIZE=Vector2(1280,808)
const TOP=Vector2(319,205)
const GAP=214.
const INK=[Color("154469"),Color("832a20"),Color("454339")]
const PAPER=Color("d4cba7")
const SHADE=Color("243633")
const SOFT=Color("494735")
const GOLD=Color("e1a444")
const LEFT=Vector2(145,204)
const RIGHT=Vector2(1135,204)
var serif
var pen
var rules
var focus=-1
var active=-1
var fraction=.0
var helper=-1
var start_dot=-1
var finger=Vector2.ZERO
var playing=true
var texture

static func pt(i):
	return TOP+Vector2(i%4,i/4)*GAP

static func centre(i):
	var endpoints=Rules.dots(i)
	return (pt(endpoints[0])+pt(endpoints[1]))*.5

func evaluate(g):
	rules=g.rules
	focus=g.focus
	active=g.writing
	fraction=g.fraction
	helper=g.help
	start_dot=g.anchor
	finger=g.pen_tip
	queue_redraw()

func mark(t,p,sz,c,script=true,slant=.0):
	var f=pen if script else serif
	var width=f.get_string_size(t,1,-1,sz).x
	draw_set_transform(p,slant)
	draw_string(f,Vector2(-width*.5,.314*sz),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
	draw_set_transform(Vector2.ZERO)

func line(a,b,col,width=2.):
	draw_line(a,b,col,width,true)

func dot(p,r,col):
	draw_circle(p,r,col,true,-1.,true)

func wave(a,b,c,w,shift=.0):
	var count=clampi(ceili(a.distance_to(b)/14.),2,34)
	var d=a.direction_to(b).orthogonal()
	var curve=PackedVector2Array()
	for i in count+1:
		var t=float(i)/count
		curve.append(a.lerp(b,t)+d*(sin(2*TAU*t+shift)*.74+sin(TAU*t*.825+shift)*1.11))
	draw_polyline(curve,c,w,true)

func fish(j,side):
	# Round little grass carp on one side, pointed cats on the other.
	var origin=TOP+Vector2(float(j%3)+.5,float(j/3)+.5)*GAP
	var tone=INK[side]
	var salt=j*2.19+.82
	draw_set_transform(origin,.15*sin(salt),Vector2(1.,1.)*(1.+.07*cos(salt)))
	if not side:
		var pts=[Vector2(-56,-2),Vector2(-38,-21),Vector2(-14,-30),Vector2(17,-21),Vector2(43,-3),Vector2(64,-24),Vector2(59,0),Vector2(66,21),Vector2(42,5),Vector2(13,21),Vector2(-11,26),Vector2(-37,16),Vector2(-56,-2)]
		for k in pts.size()-1:wave(pts[k],pts[k+1],tone,4.3,k)
		draw_arc(Vector2(-36,-3),20.,-1.04,1.12,11,tone,4.,true)
		dot(Vector2(-33,-6),4.55,tone)
		for q in 3:wave(Vector2(q*11.-5,-8),Vector2(q*11.-13,10),tone,2.9,q)
		dot(Vector2(-69,-17),4.,tone)
		draw_arc(Vector2(-63,-34),6.,-.3,6.,11,tone,2.,true)
	else:
		var pts=[Vector2(-43,4),Vector2(-41,-41),Vector2(-14,-26),Vector2(13,-28),Vector2(36,-46),Vector2(43,-2),Vector2(35,18),Vector2(12,30),Vector2(-6,34),Vector2(-29,23),Vector2(-43,4)]
		for k in pts.size()-1:wave(pts[k],pts[k+1],tone,4.6,k)
		for d in [-1,1]:
			draw_arc(Vector2(d*18.,-7.),8.,.315,2.86,12,tone,4.,true)
			draw_arc(Vector2(6.*d,8),6.,-.014,PI,9,tone,3.,true)
			for q in 3:wave(Vector2(d*31.,q*7.-4),Vector2(d*66.-2,q*11.-6),tone,2.6)
		for q in 3:line(Vector2(q*10.-11,-28),Vector2(q*10.-7,-15+q*.72),tone,3.6)
		dot(Vector2(.0,5.),4.,tone)
	draw_set_transform(Vector2.ZERO)

func table():
	# Light tea ring, a double red ruling and little blue flecks of paper.
	draw_rect(Rect2(Vector2.ZERO,SIZE),PAPER)
	if not texture:
		var rng=RandomNumberGenerator.new()
		rng.seed=39033
		var fibres=Image.create(640,404,false,Image.FORMAT_RGBA8)
		for j in 39000:
			var c=Color("866c43") if not j%3 else Color("fff7c8")
			c.a=rng.randf_range(.0,.113)
			fibres.set_pixel(rng.randi_range(0,639),rng.randi_range(0,403),c)
		texture=ImageTexture.create_from_image(fibres)
	draw_texture_rect(texture,Rect2(Vector2.ZERO,SIZE),false)
	for y in range(173,800,51):
		line(Vector2(20,y),Vector2(1261,y),Color("3d72793c"),1.6)
	for x in [262,1018]:
		line(Vector2(x,128),Vector2(x,770),Color("96544962"),2.)
	for y in [123,130]:line(Vector2(17,y),Vector2(1262,y),Color("8d433863"),2.4)
	for r in 4:
		draw_arc(Vector2(1251,94),204.+r*1.8,1.555,3.48-r*.073,42,Color("73492217"),2.+(r%2),true)
		if not r%2:draw_arc(Vector2(1251,96),201.+r,1.88,2.631,31,Color("73492215"),7.,true)
	for i in range(6):
		line(Vector2(33,286+i*61),Vector2(42,285+i*61),Color("756c5986"),2.)
	mark("校 刊 征 文",Vector2(230,85),39,SOFT,false)
	mark("猫 的 理 想",Vector2(640,69),61,SHADE,true,-.024)
	mark("草 稿    "+["甲","乙","丙"][rules.layout],Vector2(1044,85),38,SOFT,false)
	for side in 2:
		var p=LEFT if not side else RIGHT
		var c=INK[side]
		var n=-1. if not side else 1.
		mark(["远然","陈小满"][side],p,54,c,true,-.041*n)
		mark(["星期天","加餐"][side],p+Vector2(0,116),46,c,true,.068*n)
		mark(str(rules.score[side]),p+Vector2(0,275),122,c,true,.09*n)
		for i in rules.score[side]:
			wave(p+Vector2(-51+i*18,376),p+Vector2(-58+i*18,404),c,4.,i)
		if rules.prize()<0 and rules.turn==side:
			wave(p+Vector2(-79,40),p+Vector2(87,43),c,5.)
			wave(p+Vector2(-65,46),p+Vector2(42,51),c,2.)
			mark("落笔" if playing else "下一笔",p+Vector2(0,513),40,c)
		elif rules.prize() in [side,2]:
			draw_set_transform(p+Vector2(0,116),n*.12,Vector2(1.67,1.))
			draw_arc(Vector2.ZERO,54.,.514,TAU+.95,46,c,3.,true)
			draw_set_transform(Vector2.ZERO)

func _draw():
	if not rules:return
	table()
	for j in rules.cells.size():
		if rules.cells[j]>=0:fish(j,rules.cells[j])
	for i in Rules.COUNT:
		var ends=Rules.dots(i)
		var a=pt(ends[0])
		var b=pt(ends[1])
		if not rules.available(i) or i==active:
			var who=rules.owner[i] if i!=active else rules.turn
			var used=who>=0
			var color=INK[who if used else 2]
			var limit=b if i!=active else a.lerp(b,fraction)
			if limit.distance_squared_to(a)>1.:wave(a,limit,color,7.6 if used else 4.6,i)
			if i==active:dot(limit,5.,color)
		elif i==focus and active==-1:
			var ink=INK[0] if i!=helper else Color("836c24")
			draw_dashed_line(a,b,ink,5.,13.,true,true)
			var q=centre(i)
			dot(q,21.,GOLD)
			draw_arc(q,19.,-.14,6.29,26,ink,2.6,true)
			if helper==i:mark("?",q,36,ink,false)
			else:dot(q,6.,ink)
	if start_dot>=0:line(pt(start_dot),finger,Color("24527b93"),4.)
	for i in 12:
		if start_dot==i:dot(pt(i),21.,GOLD)
		dot(pt(i),10.,SHADE)
		dot(pt(i)-Vector2(2,1),6.,Color("293631"))
	var line1="围一格，接着画。平手就把两个名字连起来。"
	var c=SOFT
	if rules.prize()>=0:
		line1="署　名     "+Rules.NAMES[rules.prize()]
		c=INK[rules.prize()]
	mark(line1,Vector2(640,746),39,c,true,-.012)
