extends Node2D
# Wax pencil marks on transparent film. The same solver drives the beam,
# the figures waiting at the windows and the page copied into the notebook.
const Rule=preload("res://scripts/play/mirror_path.gd")
const DARK=Color("203032")
const INK=Color("394344")
const LAKE=Color("355251")
const GOLD=Color("fedf8b")
const LIGHT=Color("fff9cf")
const CHALK=Color("f2ddad")
const RED=Color("923222")
const FOX=Color("bf5839")
const PALE=Color("a4aa8d")
const NIGHT=Color("141e24")
const TAB=Rect2(848,630,221,83)
const RADIUS=59.
var pen
var serif
var page=0
var mask=0
var ray={}
var cursor=0
var time=.0
var net=-1.
var length=.0
var caught=false
var helper=-1
var ending=-1
var lift=.0

func refresh(table):
	page=table.page
	mask=table.bits
	cursor=table.focus
	ray=table.path
	time=table.clock
	net=table.accuse
	length=table.travel
	caught=table.settled
	helper=table.assist
	ending=table.finish
	lift=table.lift
	queue_redraw()

func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1,true)

func square(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func trace(x,y,u,v,c,w=2.):
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func cut(points,col):
	draw_colored_polygon(PackedVector2Array(points),col)

func mark(s,x,y,sz=30,c=DARK,hand=true):
	var font=pen if hand else serif
	var w=font.get_string_size(s,1,-1,sz).x
	draw_string(font,Vector2(round(x-w*.5),y),s,0,-1,sz,c)

func wheel(x,y,r,c):
	draw_arc(Vector2(x,y),r,0,TAU,38,c,3.,true)
	dot(x,y,3,c)
	for i in 7:
		var a=TAU*float(i)/7.
		trace(x,y,x+cos(a)*r,y+sin(a)*r,c,1.5)

func bike(x,y,color):
	wheel(x-48,y,27,color)
	wheel(x+48,y,27,color)
	for line in [[-48,0,-12,-37],[-48,0,2,0],[-12,-36,35,-37],[2,0,35,-33],[2,0,-14,-43],[48,0,30,-55],[32,-54,16,-50],[-16,-46,-5,-46],[-66,-33,-22,-33]]:
		trace(x+line[0],y+line[1],x+line[2],y+line[3],color,4.)
	trace(x-46,y-33,x-46,y,color,2.)

func poplar(x,y,s,tint):
	draw_set_transform(Vector2(x,y),.0,Vector2(s,s))
	trace(0,2,2,-184,tint,6.)
	for i in 8:
		var z=-47.-i*15.
		var tip=(29.-i*.44)*(-1. if i%2==0 else 1.)
		trace(0,z,tip,z-57,tint,4.)
		for j in 7:
			dot(tip+sin(i*12.+j*4.)*14.,z-63+cos(j*2.)*19.,13.+j%3*3.,tint)
	dot(3,-235,15,tint)
	draw_set_transform(Vector2.ZERO)

func block(x,y,n,h,wall,glass):
	var w=n*39.+25.
	square(x,y,w,h,wall)
	square(x-5,y-6,w+10,8,wall)
	for k in n:
		for i in int(h/52.):
			var a=x+k*39.+18.
			var b=y+i*52.+18.
			square(a,b,22,26,glass)
			trace(a+12,b,a+12,b+26,wall,2.)
			trace(a,b+8,a+22,b+8,wall)

func skyline():
	square(0,0,1360,765,Color("d3bf8e"))
	for i in 23:
		square(0,112.+17.*i,1360,18.,Color(CHALK,i*.012))
	# A line of factory roofs downwind of the railway.
	dot(1037,201,92,Color("e4ad6d"))
	square(891,216,255,7,Color("d9c18f"))
	for n in 2:
		var a=-24.
		while a<1360:
			var b=280.+sin(a*.009+1.1*n)*34.+cos(a*.018)*17.+34.*n
			square(a,b,13,395,Color(PALE.darkened(.115*n),.73))
			a+=13.
	for i in range(15):
		var x=i*103.-36.
		var y=308+int(cos(5.744*i)*58.)
		block(x,y,3,209,Color("83917e"),Color("9d9b7c"))
		if i in [4,5,9]:
			cut([Vector2(x,y),Vector2(x+5,y-113),Vector2(x+19,y-113),Vector2(x+23,y)],Color("777d69"))
			for z in 3:trace(x+5,y-92+z*21,x+20,y-92+z*21,Color("9a9977"),8.)
	for i in [16,63,127,518,568,868,928,971,1297,1344]:
		poplar(i,466,.56+.39*absf(sin(i*1.51)),Color("647767"))
	square(0,419,1360,346,Color("556458"))
	square(0,555,1360,210,Color("364846"))
	square(0,652,1360,113,DARK)
	for k in 31:
		var x=fposmod(sin(k*2.889)*1359.,1360.)
		var y=fposmod(cos(k*4.126)*874.,205.)+557.
		trace(x,y,x+37.+k*3.,y-1.,Color("7ea69884"),1.+k%3)
	for i in 2:
		var x=73.+805.*i
		var y=128.+i*3.
		trace(x,y,x+8,645,LAKE,13.)
		trace(x-24,y+6,x+24,y+6,LAKE,9.)
		trace(x-24,y-6,x-24,y+4,LAKE,7.)
		for j in [-1,1]:
			var q=Curve2D.new()
			q.add_point(Vector2(x-22,y+12.*j),Vector2.ZERO,Vector2(293,88))
			q.add_point(Vector2(x+783,y+12.*j+3.),Vector2(-213,85))
			draw_polyline(q.tessellate(5,3.),Color("454f49"),2.4,true)
	# A remembered facade assembled on three interchangeable plates.
	if page==0:
		square(462,108,406,552,INK)
		square(482,120,363,532,LAKE)
		square(447,95,439,23,DARK)
		for x in [462,845]:
			square(x,125,19,518,DARK)
			for i in 17:trace(x,138+30*i,x+17,139+30*i,LAKE)
		square(509,141,311,184,Color("14292c"))
		for i in 3:
			square(520+i*98,149,88,165,Color("829581"))
			trace(520+i*98,186,611+i*98,186,LAKE,8.)
		square(490,270,345,16,INK)
		square(548,431,241,226,Color("2b3f3f"))
		trace(548,529,791,529,DARK,5.)
		bike(956,607,DARK)
		bike(1021,626,DARK)
	elif page==1:
		block(902,178,11,491,LAKE,INK)
		for k in 9:
			var y=567.-19.*k
			var x=547.+41.*k
			square(x,y,42.,660-y,INK)
			trace(x,y,x+42,y,Color("778575"),4.)
			trace(x,y,x,y-65.,DARK,4.)
		trace(546,501,916,330,DARK,6.)
		trace(883,405,1342,329,NIGHT,5.)
		var shift=sin(time*2.)*5.
		cut([Vector2(913,402),Vector2(984,388),Vector2(987+shift,515),Vector2(921+shift,521)],PALE)
		bike(465,634,NIGHT)
	else:
		square(994,73,366,578,LAKE)
		square(970,64,390,23,INK)
		for i in 3:
			var y=194+184*i
			square(996,y+74,364,21,DARK)
			square(1012,y-72,254,142,DARK)
			for j in 4:
				square(1025+58*j,y-61,50,121,Color("62786d"))
			trace(1016,y-26,1261,y-26,INK,6.)
			trace(1277,y-74,1277,y+73,INK,8.)
		bike(1046,600,NIGHT)
		bike(1284,625,NIGHT)
		bike(885,649,INK)
	# Power cuts on the inked line at the bottom of every sheet.
	for i in 12:
		var x=i*127+28
		trace(x,739,x+98,738,Color(CHALK,.24),1.)
		if i in [1,8]:trace(x,744,x+73,742,Color(CHALK,.19),1.)

func child(x,y,lit=false,adult=false):
	var coat=FOX if not adult else Color("355752")
	var skin=CHALK if lit else Color("b09c78")
	trace(x-12,y-29,x-16,y+10,DARK,10.)
	trace(x+7,y-29,x+18,y+10,DARK,10.)
	trace(x-23,y+11,x-7,y+11,NIGHT,7.)
	trace(x+14,y+11,x+29,y+11,NIGHT,7.)
	cut([Vector2(x-17,y-67),Vector2(x+10,y-61),Vector2(x+20,y-18),Vector2(x-26,y-17)],coat)
	trace(x-17,y-61,x-32,y-34,LAKE,13.)
	trace(x-5,y-62,x+25,y-39,coat,12.)
	trace(x+25,y-39,x+43,y-45,coat,11.)
	dot(x+43,y-45,6,skin)
	dot(x-3,y-79,19,NIGHT)
	dot(x+7,y-78,13,skin)
	dot(x-17,y-68,9,NIGHT)
	if adult:
		dot(x-12,y-94,11,NIGHT)
	else:
		trace(x-5,y-72,x-1,y-86,GOLD,4.)
		trace(x-17,y-57,x+10,y-59,Color("b18b49"),7.)
	trace(x-2,y-94,x+16,y-87,NIGHT,7.)
	dot(x+15,y-79,1.7,NIGHT)

func at_window(n,active):
	var q=Rule.xy(Rule.END[page][n])
	var x=q.x
	var y=q.y
	if active:
		square(x-70,y-61,140,125,Color("e5b468"))
		for i in 8:dot(x,y,100.-i*7.,Color(LIGHT,.055))
	else:
		draw_arc(q,50.,0,TAU,42,Color(CHALK,.54),3.,true)
	if page==0:
		y+=38
		square(x-33,y-65,66,61,CHALK)
		draw_arc(Vector2(x+34,y-36),18.,-1.58,1.61,18,CHALK,8.,true)
		trace(x-40,y-65,x+39,y-65,LAKE,8.)
		trace(x-33,y-6,x+34,y-6,LAKE,6.)
		dot(x,y-36,12,FOX)
		for i in 3:trace(x+3+i*13,y-70,x-3+i*12+sin(2.*time+i)*5,y-114,Color(LIGHT,.61),4.)
	elif page==1:
		var z=sin(time*2.)*7.
		cut([Vector2(x-30,y-73),Vector2(x+28,y-86),Vector2(x+66+z,y-57),Vector2(x+45+z,y-32),
			Vector2(x+32,y-41),Vector2(x+36+z,y+52),Vector2(x-27+z,y+57),Vector2(x-35,y-37),
			Vector2(x-49+z,y-19),Vector2(x-68+z,y-41)],FOX)
		for j in 4:
			for i in 2:
				dot(x-15+i*26+z*j*.26,y-46.+25.*j,6.,CHALK)
		trace(x-28,y-83,x-28,y-63,DARK,5.)
		trace(x+27,y-90,x+27,y-67,DARK,5.)
	elif n==2:
		bike(x,y+32,INK if active else NIGHT)
	elif active:
		child(x-11,y+54,true,true)
		if n==0:
			trace(x-70,y+15,x+76,y+15,DARK,8.)
			square(x+26,y-13,36,26,Color("ac793c"))
		else:
			trace(x-76,y+14,x+67,y-11,RED,3.)
			dot(x+37,y-7,8.,CHALK)
	else:
		dot(x-6,y-26,17,DARK)
		square(x-26,y-12,43,49,DARK)
		trace(x-78,y+23,x+80,y+23,INK,7.)
	var t=Rule.SIGN[page][n]
	var a=x+(134. if page<2 else 150.)
	var b=q.y
	square(a-60,b-32,120,63,CHALK if not active else LIGHT)
	mark(t,a,b+13,34 if page<2 else 39,RED if active else DARK)
	if active:
		trace(a-44,b+21,a+39,b+18,RED,3.)
		trace(a-29,b+23,a+49,b+20,RED)

func lantern():
	var p=Rule.xy(Rule.SOURCE[page])
	child(p.x-54,p.y+45,true)
	square(p.x-13,p.y-6,27,12,NIGHT)
	square(p.x+3,p.y-9,10,18,GOLD)
	for j in 5:dot(p.x+10,p.y,23-j*3,Color(GOLD,.11))
	var left=length
	for i in range(1,ray.path.size()):
		var a=Rule.xy(ray.path[i-1])
		var b=Rule.xy(ray.path[i])
		var d=b.distance_to(a)
		if left<=0.:break
		var to=a.move_toward(b,left)
		for k in 4:draw_line(a,to,Color(GOLD,.065+k*.044),32.-7.*k,true)
		draw_line(a,to,LIGHT,4.4,true)
		for j in 3:
			var n=fmod(time*84.+36.*i+j*72.,d)
			if n<left:draw_circle(a.move_toward(b,n),5.4,LIGHT)
		if left<d:draw_circle(to,8.,GOLD)
		left-=d

func shard(i):
	var q=Rule.xy(Rule.OBJECTS[page][i])
	var lead=cursor==i or helper==i
	var chipped=page==Rule.LAST and i==Rule.CHIP
	var open=chipped and Rule.chip(page,mask)
	var d=Vector2(1,1 if (mask&(1<<i)) else -1).normalized()
	if open:d=Vector2.RIGHT
	var h=Vector2(d.y,-d.x)
	if open:h*=.25
	var v=q+Vector2.DOWN*(31. if open else 0.)
	var a=v-d*47
	var b=v+d*47
	draw_circle(q,48.,Color(NIGHT,.46))
	draw_line(a+Vector2.DOWN*4.,b+Vector2.DOWN*4.,Color(NIGHT,.67),24.,true)
	cut([a-h*9.,b-h*9.,b+h*11.-d*6.,v+h*16.,a+h*9.],Color("729492"))
	draw_line(a+h*4.,b+h*4.,CHALK,8.,true)
	draw_line(v-d*17.+h*3.,v+d*16.+h*3.,LIGHT,6.,true)
	if chipped:
		draw_line(v-d*19.-h*8.,v-d*11.+h*8.,DARK,4.)
		draw_line(v-d*11.+h*8.,v-d*4.-h*5.,DARK,4.)
	if lead:
		draw_arc(q,50.,-.44,4.629,39,LIGHT,4.,true)
		draw_arc(q,54.,.6,2.69,25,GOLD,2.,true)
		if helper==i:draw_arc(q,57.+3.*cos(6.*time),-.44,4.62,43,CHALK,3.)
	dot(q.x-43,q.y-39,19,RED if lead else DARK)
	mark(str(i+1),q.x-43,q.y-29,28,LIGHT,false)
	if chipped:
		if ending>=0:return
		var c=TAB
		trace(q.x+23,q.y+41,c.position.x+18,c.position.y+8,GOLD,2.5)
		draw_rect(c,Color("d8c292"))
		mark("放回缺角" if open else "掀开缺角",c.get_center().x+18,c.position.y+54,34,DARK)
		mark("F",c.position.x+29,c.position.y+54,33,RED,false)
		trace(c.position.x+62,c.position.y+68,c.end.x-25,c.position.y+64,RED,2.)

func register_sheet():
	var amount=clampf(net/.58,0.,1.)
	draw_set_transform(Vector2(-1474.*lift,34.*lift),-.088*lift)
	draw_rect(Rect2(0,0,1360,765),Color(Color("dfd5b3"),.83*amount))
	if amount<.49:return
	var red=Color("80231e")
	mark("接 送 情 况 登 记 表",671,101,55,red,false)
	trace(92,129,1282,129,red,4.)
	for x in [92,315,644,992,1282]:trace(x,126,x,672,red,3.)
	for i in 7:trace(92,191+i*80,1282,191+i*80,red,2.4)
	for i in 4:mark(["姓名","接送人","未到原因","签字"][i],[204.,477.,815.,1138.][i],173,34,red,false)
	var n=clampi(int((net-.25)*7.6),0,6)
	for i in n:
		var y=249.+i*80.
		mark("赵小满",210,y,42,red)
		mark(["吴秋兰","王素梅","赵建国","赵小满","赵小满","赵小满"][i],481,y+1,42,red)
		mark(["夜班","代班","夜班","在校","在校","在校"][i],817,y,41,red)
		if i>=3:mark("赵小满",1143,y-1,40,RED)
		else:
			trace(1045,y-6,1221,y-6,RED,2.)
		if i==n-1:draw_arc(Vector2(481,y-11),61.,-.34,4.87,42,red,3.,true)
	mark("请  家  长  本  人  填  写",675,716,33,red,false)
	if n>=4:
		square(1319,354,41,126,RED)
		mark("抽",1338,404,29,LIGHT)
		mark("出",1338,453,29,LIGHT)
	draw_set_transform(Vector2.ZERO)

func _draw():
	skyline()
	for i in Rule.END[page].size():at_window(i,caught and ray.end==i)
	lantern()
	for i in Rule.OBJECTS[page].size():shard(i)
	mark(["一   晚 饭 后","二   王 姨 家","三   谁 来 接"][page],221,66,46,DARK)
	trace(78,81,364,76,RED,3.)
	trace(105,85,252,81,RED,1.5)
	if page==2:
		mark("食 品 站",1132,122,34,LIGHT)
	mark("赵 小 满    十二月",217,709,32,CHALK)
	if ending>=0:
		mark(Rule.WINDOWS[ending],691,712,37,LIGHT)
	if net>=0.:register_sheet()
