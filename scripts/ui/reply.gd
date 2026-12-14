extends RefCounted
# A strip torn out of a ruled exercise book. Hit testing goes through the same
# rotation as the ink. The graphite circle is a cursor, never a grade.
const Pen=preload("res://scripts/ui/paper_ink.gd")
const BLUE=Color("1e4562")
const SOFT=Color("545951")
const FADE=Color("b6b398")
const STAMP=Color("983729")
var since=1.
var marked=1.
var form_time=1.
var signed_time=1.
var ripped=PackedVector2Array()
var length=0.
var receipt_edge=PackedVector2Array()

func advance(dt):
	since+=dt
	marked+=dt
	form_time+=dt
	signed_time+=dt

func pick(g,n):
	if n==g.ui.picked:return
	g.ui.picked=n
	marked=0.
	g.snd.fx("tick",-21,1.49 if n==1 else 1.38)

func breadth(u):
	var w=0.
	for option in u.options:w=maxf(w,u.press.hand.get_string_size(option,0,-1,31).x)
	return clampf(w+246.,621.,930.)

func pose(u):
	var wait=exp(-since*17.)
	return Transform2D(-.023+.039*wait,u.size*Vector2(.5,1.)+Vector2(-3, -124+59*wait))

func row(u,i):
	var w=breadth(u)
	return Rect2(-w*.5+14.,-65.+i*66.,w-29.,66.)

func hit(u,point):
	var p=pose(u).affine_inverse()*point
	for i in u.options.size():
		if row(u,i).has_point(p):return i
	return -1

func build_edge(w):
	length=w
	ripped=PackedVector2Array()
	var rand=RandomNumberGenerator.new()
	rand.seed=97122
	for i in 107:
		var t=i/106.
		ripped.append(Vector2(lerpf(-w*.5,w*.5,t),-78.+sin(t*31.)*1.8+rand.randf_range(-1.8,1.8)+absf(t-.67)*4.3))
	ripped.append(Vector2(w*.5,49.))
	for i in 112:
		var t=i/111.
		ripped.append(Vector2(lerpf(w*.5-31.,-w*.5,t),79.+sin(t*25.)+rand.randf_range(-1.1,2.4)))

func pencil(u,a,b,c,width=2.):
	var path=PackedVector2Array()
	for i in range(23):
		var t=i/22.
		path.append(a.lerp(b,t)+Vector2(0,sin(t*8.35)*1.36+sin(t*31.)*.49))
	u.draw_polyline(path,c,width,true)

func sheet(u):
	var d=u.press
	var w=breadth(u)
	var x=w*.5
	if length!=w:build_edge(w)
	var t=pose(u)
	u.draw_set_transform_matrix(Transform2D(t.x,t.y,t.origin+Vector2(3,7)))
	u.draw_colored_polygon(ripped,Color("0a111773"))
	u.draw_set_transform_matrix(t)
	u.draw_colored_polygon(ripped,Color("e4debf"))
	u.draw_texture_rect(u.grain,Rect2(-x+3,-74,w-6,123),false,Color(.79,.66,.47,.135))
	d.rule(u,Vector2(-x+99,-75),Vector2(-x+99,79),Color("a747396a"),1.25)
	d.rule(u,Vector2(-x+103,-75),Vector2(-x+103,79),Color("a7473940"))
	for j in 3:
		var b=60-j*63
		d.rule(u,Vector2(-x,b),Vector2(x-(14 if j==0 else 0),b),Color("7d978e9d"),1.27)
		var eye=Vector2(-x+16,-51+j*51)
		u.draw_circle(eye+Vector2(-.6,1.3),6.,Color("fcf0cd"),true,-1,true)
		u.draw_circle(eye,5.83,Color("172329"),true,-1,true)
	var base=x*.26
	u.draw_colored_polygon(PackedVector2Array([Vector2(base-6,-77),Vector2(base,-77),Vector2(base+11,80),Vector2(base+1,80)]),Color("8962440d"))
	d.rule(u,Vector2(base,-77),Vector2(base+11,79),Color("fffded5b"),1.6)
	u.draw_colored_polygon(PackedVector2Array([Vector2(x-46,41),Vector2(x,49),Vector2(x-30,80)]),Color("76583554"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(x-33,46),Vector2(x,49),Vector2(x-31,79)]),Color("f7eed2"))
	d.rule(u,Vector2(x-34,46),Vector2(x-31,79),Color("ac9b7b"),1.2)
	for i in u.options.size():
		var active=i==u.picked
		var y=-24.+i*65.
		var pos=Vector2(-x+63,y-8.)
		d.print_ink(u,str(i+1),pos+Vector2(0,9),27,BLUE if active else SOFT,d.hand,1)
		var line=u.options[i]
		var p=Vector2(-x+133.+i*1.72,y)
		var ww=d.print_ink(u,line,p,31,BLUE if active else SOFT,d.hand,0,0,w-189.)
		if active:
			Pen.oval(u,pos,45,39,BLUE,2.27,-.21)
			var amount=1.-exp(-minf(since,marked)*25.)
			var a=p+Vector2(-4,6.8)
			var b=a+Vector2((ww-(22 if line.right(1) in ["。","？","！","，"] else 1))*amount,1.45)
			pencil(u,a,b,Color(BLUE,.87))
			pencil(u,a+Vector2(5,2),a.lerp(b,.53)+Vector2(1.5,-2.),Color(BLUE,.43),1.)
			var end=Vector2(-x-19.,y-8.)
			var warm=d.OCHRE
			u.draw_polyline(PackedVector2Array([end+Vector2(-19,-10),end,end+Vector2(-22,13)]),warm,3.41,true)
			pencil(u,end-Vector2(51,2),end,warm,2.9)
	u.draw_set_transform(Vector2.ZERO)

func receipt(u,mid):
	var d=u.press
	var w=Color("423f35")
	var faint=Color("77705b")
	var y=exp(-form_time*14.)
	var at=mid-Vector2(0,115.-y*91.)
	var t=Transform2D(-.039+y*.085,at)
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("08191bb3"))
	u.draw_set_transform_matrix(Transform2D(t.x,t.y,t.origin+Vector2(7,9)))
	var slip=Rect2(-383,-233,766,469)
	if receipt_edge.is_empty():
		var r=RandomNumberGenerator.new()
		r.seed=1211
		for i in 115:
			receipt_edge.append(Vector2(-383+766*i/114.,-233+r.randf_range(-3.2,2.3)))
		receipt_edge.append_array(PackedVector2Array([Vector2(383,206),Vector2(353,236),Vector2(-383,236)]))
	u.draw_colored_polygon(receipt_edge,Color("030b0e67"))
	u.draw_set_transform_matrix(t)
	u.draw_colored_polygon(receipt_edge,Color("e2dabf"))
	u.draw_texture_rect(u.grain,slip.grow(-5.),false,Color(.69,.526,.32,.173))
	d.dashed(u,Vector2(-379,-206),Vector2(377,-206),Color("87826b"),1.,8.)
	for i in range(-2,3):
		var v=i*7.
		d.rule(u,Vector2(7.+v,-232),Vector2(-6.+v,234),Color("7a64420a") if i!=1 else Color("fff9e366"),7. if i!=1 else 1.7)
	u.draw_circle(Vector2(-260.5,-219),4.,Color("293531"))
	u.draw_circle(Vector2(260.5,-219),4.,Color("293531"))
	d.print_ink(u,"北城一中",Vector2(-341,-145),21,w,d.body)
	d.print_ink(u,"家 长 会 回 执",Vector2(0,-139),39,w,d.header,1)
	d.print_ink(u,"Nº  037",Vector2(333,-147),23,STAMP,d.mono,2)
	var border=Rect2(-341,-111,682,301)
	u.draw_rect(border,w,false,2.1,true)
	u.draw_rect(border.grow(-4),Color(w,.54),false,1.,true)
	for cut in [-48,112]:Pen.line(u,-337,cut,674,w,1.29)
	d.print_ink(u,"高二年级       班级",Vector2(-316,-69),23,w,d.body)
	d.print_ink(u,"三 班",Vector2(-84,-68),30,BLUE,d.hand,1)
	d.print_ink(u,"学生姓名",Vector2(47,-69),23,w,d.body)
	d.print_ink(u,"周  远",Vector2(225,-68),32,BLUE,d.hand,1)
	Pen.line(u,-135,-61,111,faint)
	Pen.line(u,155,-61,142,faint)
	d.print_ink(u,"你希望家长回家后做的第一件事？",Vector2(-310,.0),28,w,d.body)
	d.print_ink(u,"学生填写",Vector2(-307,77),21,faint,d.body)
	Pen.line(u,-183,81,243,faint,1.21)
	if u.written!="":
		# The line is deliberately one character too short. The rest drifts
		# up the page, leaving the space for the parent's name untouched.
		var a=Vector2(-174,74)
		for j in u.written.length():
			if signed_time*39.<j:break
			var drift=maxf(j-6.,.0)
			d.print_ink(u,u.written[j],a+Vector2(34.2*j,-drift*3.+sin(j*1.56)*1.85),36,BLUE,d.hand)
	d.print_ink(u,"2020 年 12 月 11 日",Vector2(-305,159),21,w,d.body)
	d.print_ink(u,"家长签名",Vector2(-9,160),23,w,d.body)
	Pen.line(u,95,164,209,faint)
	d.print_ink(u,"沿虚线撕下  ·  请交回班主任",Vector2(-334,221),18,faint,d.body)
	u.draw_colored_polygon(PackedVector2Array([Vector2(353,236),Vector2(347,197),Vector2(383,206)]),Color("73604070"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(353,236),Vector2(353,206),Vector2(383,206)]),Color("f7eacb"))
	u.draw_set_transform(Vector2.ZERO)
