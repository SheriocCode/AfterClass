extends RefCounted
# Answer threads and the school's printed response form.
const Pen=preload("res://scripts/ui/paper_ink.gd")
const BLUE=Color("1e4562")
const STAMP=Color("983729")
var since=1.
var marked=1.
var form_time=1.
var signed_time=1.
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
	for option in u.options:w=maxf(w,u.press.hand.get_string_size(option,0,-1,40 if u.large else 32).x)
	return clampf(w+168.,366.,1135. if u.large else 991.)

func pose(u):
	var wait=exp(-since*17.)
	return Transform2D(0.,u.size*Vector2(.5,1.)+Vector2(0,-121+12*wait))

func row(u,i):
	var w=breadth(u)
	return Rect2(-w*.5,-66.+i*66.,w,66.)

func hit(u,point):
	var p=pose(u).affine_inverse()*point
	for i in u.options.size():
		if row(u,i).has_point(p):return i
	return -1

func pencil(u,a,b,c,width=2.):
	var path=PackedVector2Array()
	for i in range(23):
		var t=i/22.
		path.append(a.lerp(b,t)+Vector2(0,sin(t*8.35)*1.36+sin(t*31.)*.49))
	u.draw_polyline(path,c,width,true)

func sheet(u):
	# The two answers grow from one point, the same fork that appears in
	# the chapter map afterwards. Only the receipt itself uses actual paper.
	var d=u.press
	var w=breadth(u)
	var x=-w*.5+124
	u.draw_set_transform_matrix(pose(u))
	var joint=Vector2(x-117,0)
	var warm=Color("f5d59e")
	var milk=Color("d8e0d9")
	u.draw_circle(joint,2.41,Color(milk,.77),true,-1.,true)
	for i in u.options.size():
		var active=i==u.picked
		var y=-33.+i*66.
		var ink=warm if active else milk
		var path=PackedVector2Array()
		for j in 29:
			var t=j/28.
			var a=joint+Vector2(t*58.,y*(t*t*(3.-2.*t))+sin(t*5.+i)*1.24*t)
			path.append(a)
		u.draw_polyline(path,Color(ink,.92 if active else .54),1.75 if active else 1.16,true)
		var move=exp(-minf(marked,since)*24.)
		var p=Vector2(x+(6.-8.*move if active else 0.),y+10.)
		d.print_ink(u,str(i+1),Vector2(x-31.,y+8.),23,Color(ink,.97 if active else .72),d.narrow,1,1)
		d.print_ink(u,u.options[i],p,(40 if active else 38) if u.large else (32 if active else 30),ink,d.hand,0,2,w-140.)
		if active:
			d.corner(u,path[-1]+Vector2(2.-move*7.,0),warm)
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
	d.print_ink(u,"县第一中学",Vector2(-341,-145),21,w,d.body)
	d.print_ink(u,"家 长 会 回 执",Vector2(0,-139),39,w,d.header,1)
	d.print_ink(u,"Nº  037",Vector2(333,-147),23,STAMP,d.mono,2)
	var border=Rect2(-341,-111,682,301)
	u.draw_rect(border,w,false,2.1,true)
	u.draw_rect(border.grow(-4),Color(w,.54),false,1.,true)
	for cut in [-48,112]:Pen.line(u,-337,cut,674,w,1.29)
	d.print_ink(u,"高二年级       班级",Vector2(-316,-69),23,w,d.body)
	d.print_ink(u,"三 班",Vector2(-84,-68),30,BLUE,d.hand,1)
	d.print_ink(u,"学生姓名",Vector2(47,-69),23,w,d.body)
	d.print_ink(u,"远  然",Vector2(225,-68),32,BLUE,d.hand,1)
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
	d.print_ink(u,"2000 年 12 月 15 日",Vector2(-305,159),21,w,d.body)
	d.print_ink(u,"家长签名",Vector2(-9,160),23,w,d.body)
	Pen.line(u,95,164,209,faint)
	d.print_ink(u,"沿虚线撕下  ·  请交回班主任",Vector2(-334,221),18,faint,d.body)
	u.draw_colored_polygon(PackedVector2Array([Vector2(353,236),Vector2(347,197),Vector2(383,206)]),Color("73604070"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(353,236),Vector2(353,206),Vector2(383,206)]),Color("f7eacb"))
	u.draw_set_transform(Vector2.ZERO)
