extends Node2D
# Native 384×288 drawing, shared by the pupils' amber/green monitors. The
# raster belongs to the glass in the scene. Nothing here covers the 3D room.
const Way=preload("res://scripts/play/two_doors.gd")
const PIXELS=Vector2i(384,288)
const FOG=Color("91ac9b")
const INK=Color("15282e")
const CREAM=Color("ffe6a1")
const KHAKI=Color("d9ba7d")
const SUN=Color("ec945d")
const MILK=Color("f7dbb6")
const SKY=Color("496074")
const POOL=Color("344458")
const RUST=Color("b25044")
const DARK=Color("142738")
const BRICK=Color("783f42")
const PINE=Color("275357")
const LEAF=Color("6b8e6c")
const SEA=Color("6fc5c3")
const RED=Color("fb7956")
const BLUE=Color("58cccc")
const FRACTION=.158
var ink
var extra=0
var display="idle"
var page=0
var from=Vector2i.ZERO
var pair=Vector2i.ZERO
var lights=0
var age=4.
var footsteps=0
var clock=0.
var pulse=.0
var hop=-1
var selected=-1
var hint=-1
var notice=""
var rewind=0.
var frame=-1

func reset(phase):
	display=phase
	clock=.0
	age=4.
	lights=0
	frame=-1
	selected=-1
	hint=-1
	hop=-1
	queue_redraw()

func compose(which,origin,here,moves):
	page=which
	from=origin
	pair=here
	lights=Way.lit(page,here)
	footsteps=moves
	age=.0
	hop=-1
	hint=-1
	notice=""
	queue_redraw()

func beat(dt):
	age+=dt
	clock+=dt
	var next=floori(clock*10.)
	if next!=frame or age<FRACTION+.047:
		frame=next
		queue_redraw()

static func cell(lane,n):
	return Vector2(41+171*lane+26*(n%6),78+29*floori(n/6.))

func box(x,y,w,h,c):
	draw_rect(Rect2(roundf(x),roundf(y),w,h),c)

func mark(x,y,c):
	box(x,y,1,1,c)

func word(text,x,y,px,c,align=HORIZONTAL_ALIGNMENT_CENTER):
	var p=roundf(x)
	if align==HORIZONTAL_ALIGNMENT_CENTER:p-=roundf(ink.get_string_size(text,0,-1,px).x*.5)
	draw_string(ink,Vector2(p,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func edge(x,y,w,h,c):
	box(x,y,w,1,c)
	box(x,y+h-1,w,1,c)
	box(x,y+1,1,h-2,c)
	box(x+w-1,y+1,1,h-2,c)

func cloud(x,y,c):
	box(x,y,31,2,c)
	box(x+5,y-2,17,2,c)
	box(x+9,y-4,7,2,c)
	box(x+35,y+2,7,1,c)

func roundel(x,y,r,c):
	for j in range(-r,r+1):
		var w=roundi(sqrt(float(r*r-j*j)))
		box(x-w,y+j,2*w+1,1,c)

func town(morning=false):
	var top=Color("526d80" if morning else "253751")
	var mid=Color("849a96" if morning else "505679")
	var low=Color("efb575" if morning else "b46a66")
	for i in 34:
		box(0,2*i,384,2,top.lerp(mid,i/34.) if i<15 else mid.lerp(low,(i-15.)/19.))
	if morning:
		roundel(58,37,17,CREAM)
		for k in 3:box(40,39+k*4,36,1,low)
	else:
		for i in 21:mark(9+i*113%366,4+i*347%29,KHAKI if (frame+i)%12!=2 else FOG)
		roundel(312,27,12,MILK)
		roundel(307,23,11,top)
	cloud(233+floori(clock*1.6)%32,39,FOG if morning else SKY)
	cloud(15+floori(clock*1.8)%33,25,mid)
	for k in 26:
		var y=29+(43*k+23)%19
		var x=k*16
		box(x,y,16,63-y,SKY if morning else POOL)
		for j in 4:
			if (k*j+j)%5==2:box(x+2+3*j,y+4,2,3,KHAKI)
		if k%4==2:
			box(x+6,y-11,1,12,POOL)
			box(x+3,y-9,8,1,POOL)
			box(x+4,y-7,4,1,POOL)
	for k in 17:
		var x=k*25-7
		var y=41+(k*3+7)%8
		box(x,y,24,19,KHAKI.darkened(.52) if morning else DARK)
		box(x-1,y-2,26,2,INK)
		for j in 3:
			box(x+3+j*7,y+2,4,6,CREAM if ((k+3)*3+j)%7==1 else POOL)
			box(x+3+j*7,y+4,4,1,DARK)
	for k in range(0,385,89):
		box(k,30,2,32,DARK)
		box(k-6,31,14,2,DARK)
		for i in 45:
			var y=30+floori(6.*sin(PI*i/45.))
			box(k+2*i,y,2,1,INK)
	box(0,54,384,10,INK)
	box(0,54,384,2,FOG)
	for i in range(12,377,9):box(i,57,6,1,POOL)
	box(0,232,384,57,DARK)
	box(0,234,384,1,FOG)
	for k in range(22):
		var x=k*18
		box(x,217,2,16,INK)
		box(x,219,17,2,INK)
		box(x,226,17,2,INK)
		box(x,217,4,2,SKY)

func tree(x,y,col):
	box(x-2,y-12,4,17,DARK)
	box(x-1,y-5,1,9,BRICK)
	var top=LEAF if col==0 else Color("ab6c42" if col==1 else "468079")
	var low=PINE if col!=1 else Color("854f42")
	for j in 3:
		var xx=x+(j*29)%17-7
		var yy=y-9-(j*11)%14
		box(xx-4,yy-5,10,10,INK)
		box(xx-6,yy-2,14,5,low)
		box(xx-4,yy-4,10,5,top)
		box(xx+1,yy-6,4,3,top)
		box(xx-3,yy-2,3,2,FOG if col!=1 else KHAKI)

func cottage(x,y,n):
	var wall=Color("724e51") if n%2 else Color("4d6264")
	var plate=Color("884a48") if n%2 else Color("445469")
	box(x-11,y-16,23,22,DARK)
	box(x-10,y-7,21,13,wall)
	box(x-8,y-6,7,7,KHAKI if n%5==0 else DARK)
	box(x+2,y-5,6,11,INK)
	box(x+3,y-4,4,4,FOG if n%3 else DARK)
	box(x-6,y-6,1,7,wall)
	box(x-8,y-3,6,1,wall)
	box(x-10,y-16,21,7,plate)
	for k in 6:box(x-9+k*3,y-15,1,7,INK)
	box(x-12,y-10,25,3,INK)
	box(x-12,y-10,24,1,FOG if n%2==0 else RUST)
	box(x-8,y-20,3,5,wall)
	box(x-9,y-21,5,1,DARK)
	for k in 4:box(x-9+k*5,y+6,4,1,DARK)

func door(x,y,side,on):
	# A blue-rimmed bowl next to a round clock, both readable without text.
	box(x-11,y-18,23,23,INK)
	box(x-9,y-16,19,21,KHAKI if on else BRICK)
	box(x-6,y-14,13,19,CREAM if on else DARK)
	box(x-10,y+4,21,3,SUN if on else FOG)
	box(x-12,y-19,25,3,RED if side==0 else BLUE)
	box(x-10,y-21,21,2,INK)
	if page==1:
		box(x-9,y-22,2,4,INK)
		box(x-8,y-26,11,7,RED)
		box(x-6,y-25,2,2,MILK)
	elif side==0:
		box(x-7,y-16,15,7,DARK)
		box(x-7,y-15,15,3,MILK)
		box(x-5,y-12,11,3,BLUE)
		box(x-3,y-9,7,2,MILK)
		for j in 2:
			var shift=(floori(clock*1.9)+j)%2
			box(x-4+6*j,y-20-shift,1,4,CREAM)
			mark(x-3+6*j,y-21-shift,CREAM)
	else:
		roundel(x,y-14,8,INK)
		roundel(x,y-14,6,MILK)
		box(x,y-18,1,5,DARK)
		box(x,y-14,5,1,DARK)
		box(x,y-14,2,2,RUST)
	if on:
		box(x-12,y+7,25,1,CREAM)
		for j in 3:box(x-10+7*j,y+9,5,1,KHAKI)

func kid(x,y,i,step,walking):
	var coat=RED if i==0 else BLUE
	x=roundi(x)
	y=roundi(y)
	box(x-8,y+1,17,3,INK)
	box(x-6,y,13,5,DARK)
	for s in [-1,1]:
		var foot=2 if step and s==1 else (0 if step else 1)
		box(x+s*3-1,y-4,3,3+foot,DARK)
		box(x+s*3-1,y-1+foot,4,2,MILK)
	y-=int(walking and step)
	box(x-5,y-10,11,9,INK)
	box(x-4,y-9,9,6,coat)
	box(x-3,y-8,7,3,Color("a73231") if i==0 else Color("2b7182"))
	box(x-2,y-9,5,2,CREAM)
	box(x-5,y-17,11,9,INK)
	box(x-4,y-15,9,6,MILK)
	box(x-5,y-17,11,5,INK)
	box(x-3,y-18,7,1,INK)
	box(x-1,y-13,2,2,INK)
	box(x-3,y-12,1,2,INK)
	box(x+3,y-12,1,2,INK)
	box(x-5,y-10,2,1,SUN)
	box(x+4,y-10,2,1,SUN)
	for s in [-1,1]:
		box(x+s*6-1,y-8+int(step and s==1),3,4,coat)
		box(x+s*6-1,y-5+int(step and s==1),3,2,MILK)
		if i==0 or s==1:
			var dy=1 if step else 0
			box(x+s*7-1,y-15+dy,3,6,INK)
			box(x+s*6-1,y-16+dy,3,3,coat)
			box(x+s*7-1,y-11+dy,3,1,KHAKI)
	box(x-4,y-15,3,1,SKY)

func garden(i):
	var base=26+171*i
	var morning=page==1
	var ground=Color("416058" if morning else "233f48")
	var stone=Color("dfac76" if morning else "c88768")
	var road=Color("b78e63" if morning else "946565")
	box(base-1,59,162,170,INK)
	box(base+1,61,158,166,ground)
	for n in 6:
		var p=cell(i,n)
		box(p.x-9,61,19,1,FOG)
	for j in 83:
		var x=base+3+(j*313+8*i)%154
		var y=62+(j*j*47+3*i)%164
		box(x,y,2,2,LEAF if j%5 else KHAKI)
	for n in range(36):
		if not Way.lane(page,i,n):continue
		var p=cell(i,n)
		var x=p.x
		var y=p.y
		box(x-10,y-10,21,21,road)
		box(x-10,y-10,21,2,stone)
		box(x-10,y+9,21,2,BRICK)
		if n%6<5 and Way.lane(page,i,n+1):
			box(x+9,y-8,9,16,road)
			box(x+9,y-8,9,1,stone)
			box(x+9,y+7,9,2,BRICK)
		if n<30 and Way.lane(page,i,n+6):
			box(x-8,y+8,17,14,road)
			for j in 3:
				box(x-6,y+11+3*j,13,1,stone)
				box(x-6,y+12+3*j,13,1,BRICK)
		for j in 3:
			var k=n*11+7*j
			box(x-9+(k%15),y-7+((k*11)%14),3,1,stone)
	for n in 36:
		var p=cell(i,n)
		if n==Way.end_at(page,i):
			door(p.x,p.y,i,(lights&(1<<i))!=0)
		elif not Way.lane(page,i,n):
			var k=(n*17+i*41)%11
			if k in [0,3,5,7,8]:tree(p.x,p.y+6,(k+n)%3)
			elif k==6:
				box(p.x-1,p.y-13,2,18,INK)
				box(p.x-6,p.y-8,12,2,INK)
				box(p.x-6,p.y-16,12,8,KHAKI)
				box(p.x-5,p.y-15,10,6,RUST)
			else:cottage(p.x,p.y+1,n+i)
	var t=clampf(age/FRACTION,0.,1.)
	var foot=cell(i,from[i]).lerp(cell(i,pair[i]),t)
	var moving=from[i]!=pair[i] and t<1.
	var accent=RED if i==0 else BLUE
	var at=cell(i,pair[i])
	var finished=pair[i]==Way.end_at(page,i)
	if not finished:
		if t==1.:
			for d in 4:
				if Way.go(page,pair,d)[i]==pair[i]:continue
				var normal=Vector2(Way.DIR[d])
				var tangent=normal.orthogonal()
				var to=at+normal*12.
				var col=CREAM if d in [hop,hint] else accent.lerp(CREAM,.32)
				for k in range(-3,4):
					var dot=to+normal*(2-abs(k))+tangent*k
					box(dot.x-1,dot.y-1,3,3,DARK)
				for k in range(-3,4):
					var dot=to+normal*(2-abs(k))+tangent*k
					box(dot.x,dot.y,1,1,col)
			if hint>=0:
				var dest=cell(i,Way.go(page,pair,hint)[i])
				if dest!=at:edge(dest.x-9,dest.y-10,19,20,CREAM)
		box(foot.x-8,foot.y-18,17,2,accent)
		box(foot.x-10,foot.y+7,21,3,INK)
		box(foot.x-9,foot.y+7,19,2,CREAM if i==0 else BLUE)
	if moving:foot.y-=3.*sin(PI*t)
	kid(foot.x,foot.y+4,i,moving or (footsteps%2==1 and not finished),moving)
	if finished and frame%14<=8:
		for k in 3:
			var x=foot.x+10-10*k
			var y=foot.y-18-(k%2)*4
			box(x-2,y,5,1,CREAM)
			box(x,y-2,1,5,CREAM)

func game():
	town(page==1)
	garden(0)
	garden(1)
	box(114,8,156,28,INK)
	edge(116,10,152,24,FOG)
	word("上 学    ·    早 读 铃" if page else "放 学    ·    走 哪 边",192,28,16,CREAM)
	word("第 %02d 步"%footsteps,192,253,13,MILK)
	for i in 2:
		var x=72+240*i
		var done=lights&(1<<i)
		var label=(["双辫","单辫"] if page==1 else ["饭桌","表铺"])[i]
		word(label+("  到了" if done else "  路上"),x,253,14,CREAM if done else (Color("ffa27e") if i==0 else BLUE))
	if notice!="":
		word(notice,192,274,14,CREAM)
	elif lights==3:
		word(("她们一起踩上了门槛" if not Way.lit(1,from) else "先到的在校门口等") if page else "两边的灯都亮了",192,275,15,CREAM)
	elif hint>=0:
		word("下一步   "+Way.ARROW[hint],192,275,16,CREAM)
	else:
		word("到了一边，另一个还能走。" if lights!=0 else "遇到墙就等一等",192,275,14,FOG)

func register():
	box(0,0,384,288,Color("2c383d"))
	box(0,10,384,27,Color("8b574c"))
	word("家 庭 情 况 登 记 表",192,31,18,MILK)
	var initial=["姓    名","出 生 年 月","父 母 单 位","家 庭 住 址","联 系 电 话","填 表 日 期"]
	var more=maxi(0,extra)
	for j in more:initial.insert(4,"家 庭 住 址")
	for i in 6:
		var index=i+more
		var name=initial[index]
		var y=51+31*i
		var red=name=="家 庭 住 址"
		var current=index==3+more
		var color=Color("bcaf90") if not red else (CREAM if current else Color("e49669"))
		if red:box(25,y+1,334,29,Color("654642" if current else "453e40"))
		edge(24,y,336,32,color)
		box(141,y,1,31,color)
		word(name,81,y+21,15,color)
		if not red:
			for k in 4:box(165+k*43,y+21,33,1,FOG)
		elif current:
			var length=123 if extra>=0 else 194-6*extra
			box(166,y+21,length,1,MILK)
			box(166+length,y+5,9,17,CREAM)
			if extra<0:
				box(294,y+7,4,11,SUN)
				box(291,y+16,10,3,SUN)
				box(357,y+14,5,11,Color("654642"))
				box(355,y+21,29,1,MILK)
		else:word("只 可 填 一 处",250,y+21,16,Color("ed9864"))
	word("下 一 行" if extra>0 else ("越 过 纸 边" if extra<0 else "打 印 样 表"),192,263,16,CREAM)

func down_screen():
	box(0,0,384,288,DARK)
	box(0,11,384,22,FOG)
	word("方 向 键    ·    演 示",192,28,15,DARK)
	for j in 9:
		for i in 16:
			if j*16+i>=floori(clock*29.):
				box(25+i*22,54+j*24,14,2,CREAM)
				return
			word("下",31+i*22,56+j*24,16,MILK if j%2 else FOG)

func idle():
	box(0,0,384,288,DARK)
	box(0,7,384,25,FOG)
	word("县 中    ·    微 机 室",19,25,16,DARK,0)
	word("二 年 级",325,25,15,DARK)
	edge(21,52,341,171,PINE)
	edge(24,55,335,165,FOG)
	word("上 机 练 习",192,114,31,CREAM)
	for k in 4:
		edge(117+40*k,136,29,27,FOG)
		word(Way.ARROW[k],131+40*k,157,21,FOG)
	word("方向键      等待演示",192,196,16,FOG)
	box(0,247,384,22,PINE)
	word("第  3  课        人 机 对 话",192,264,15,FOG)

func form():
	box(0,0,384,288,Color("2f3437"))
	box(0,11,384,25,Color("976053"))
	word("家 庭 情 况 登 记 表",192,30,17,MILK)
	for i in 6:
		var y=52+31*i
		edge(24,y,337,32,Color("c7ab7e"))
		box(141,y,1,31,KHAKI)
		word(["姓    名","出 生 年 月","父 母 单 位","家 庭 住 址","家 庭 住 址","家 庭 住 址"][i],81,y+21,15,MILK)
		if i>2:
			word("只 可 填 一 处",250,y+21,17,SUN if i==3 else KHAKI)
		else:
			for k in 4:box(178+37*k,y+19,24,2,FOG)
	word("请 从 第 一 栏 重 新 填 写",192,264,16,CREAM)

func window(x,y,i,both):
	var w=88
	box(x-w*.5-6,y-48,w+12,95,DARK)
	box(x-w*.5,y-43,w,88,CREAM if i==0 else KHAKI)
	for d in [-1,1]:
		box(x+3*d-2,y-43,4,88,BRICK)
		box(x-43,y-18,86,4,BRICK)
		for j in 5:
			box(x+d*(22+4*j),y-41,4,34+j*10,BRICK if j%2 else RUST)
	box(x-46,y+28,92,16,BRICK)
	box(x-49,y+29,98,3,KHAKI)
	if i==0:
		box(x-12,y+18,27,6,MILK)
		box(x-10,y+24,23,4,BLUE)
		for j in 2:
			var f=roundf(3*sin(clock*2.+float(j)))
			box(x-5+j*8,y+8+f,2,8,FOG)
			box(x-4+j*8,y+4+f,2,7,FOG)
	else:
		roundel(x,y+5,21,BRICK)
		roundel(x,y+5,18,MILK)
		box(x-1,y-7,3,12,INK)
		box(x-1,y+3,14,3,INK)
	if both:kid(x+25-49*i,y+25,i,false,false)

func title_card():
	town(display=="pair")
	for j in 2:window(107+j*170,134,j,display=="pair")
	for i in 161:
		var y=roundf(101.+18.*sin(PI*i/160.))
		mark(112+i,y,INK)
		if i%20==0:
			var lit=display!="windows" or clock>float(i)/61.
			box(112+i,y,4,6,(CREAM if i%40 else RED) if lit else POOL)
	word("第 十 七 号",192,28,17,MILK)
	if display=="pair":
		word("两个人上学",192,216,21,CREAM)
		word("陈小满  画       远然  走",192,266,16,MILK)
	elif display=="windows":
		word("窗 户",192,216,20,CREAM)
		word("二 年 三 班    陈 小 满",192,266,15,FOG)
	else:
		kid(179,205,0,frame%6>2,true)
		kid(204,205,1,frame%6<=2,true)
		word("回 家",192,266,20,CREAM)

func _draw():
	box(0,0,384,288,INK)
	match display:
		"idle":idle()
		"work":register()
		"demo":down_screen()
		"form":form()
		"game":game()
		"private":pass
		_:title_card()
