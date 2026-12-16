extends RefCounted
# Only chalk marks, the old shop and the player's actual work.
const Work=preload("res://scripts/play/noon_work.gd")
const Cream=Color("f5ecd4")
const Honey=Color("f8cc83")
const Dust=Color("cbdcc9")
const Rust=Color("ee9979")

func controls(a):
	if a.mode=="beads":return [[KEY_SPACE,"空格   拨上珠"],[KEY_F,"F   归零"],[KEY_E,"E   报个数"],[KEY_X,"X   松手"]]
	if a.mode=="chairs":return [[KEY_SPACE,"空格   放下" if a.picked>=0 else "空格   搬起"],[KEY_F,"F   不照着排" if a.echo else "F   照名次排"],[KEY_Z,"Z   撤回"],[KEY_E,"E   就这么摆"],[KEY_X,"X   松手"]]
	if a.cloth.finished():return [[KEY_Z,"Z   拆线"],[KEY_E,"E   收针"],[KEY_X,"X   先放下"]]
	return [[KEY_F,"F   先歇一下" if a.cloth.assist else "F   两个人缝"],[KEY_Z,"Z   拆线"],[KEY_X,"X   先放下"]]

func foot(u,n,i):
	var span=minf(u.size.x-78.,n*235.)
	return Rect2(u.size.x*.5-span*.5+span*i/n,u.size.y-85.,span/n,67.)

func hit(u,a,pos):
	var n=controls(a).size()
	for i in n:
		if foot(u,n,i).has_point(pos):return i
	return -1

func ink(u,txt,x,y,px,shade=Cream,alignment=0,limit=0,hand=true):
	var f=u.press.hand if hand else u.press.body
	return u.press.print_ink(u,txt,Vector2(x,y),px+(4 if u.large else 0),shade,f,alignment,2,limit)

func circle(u,p,w,h,c,t=2.,start=-.514):
	var line=PackedVector2Array()
	for i in 38:
		var a=start+i*.175
		line.append(p+Vector2(w*cos(a)+sin(a*4.),h*sin(a)+cos(a*3.)-w*cos(a)*.061))
	u.draw_polyline(line,c,t,true)

func slash(u,p,v,c,w=2.):
	u.draw_polyline(PackedVector2Array([p,p+v*.38-Vector2(0,1.61),p+v]),c,w,true)

func header(u,first,second):
	ink(u,first,71,93,28,Dust)
	slash(u,Vector2(70,117),Vector2(107,-2),Color(Dust,.66))
	ink(u,second,67,186,44,Honey,0,352)

func chairs(u,a):
	var w=u.size.x
	var h=u.size.y
	var x=w-313.
	header(u,"五 月 一 号","四个小孩")
	var ready=Work.needs(a.draft)
	for j in 3:
		var y=274+j*111
		var pair=[["小琴","挨门这头，等她哥。"],["牛牛","左撇子，要坐最左头。"],["大冬和小冬","挤一挤，合看一本书。"]][j]
		ink(u,pair[0],72,y,28,Dust if ready[j] else Cream)
		ink(u,pair[1],71,y+42,25,Dust if ready[j] else Cream,0,309)
		if ready[j]:
			var p=Vector2(69,y+56)
			slash(u,p,Vector2(116+j*19,1),Color(Honey,.83),2.1)
	var held=a.picked!=-1
	for j in 6:
		var p=a.pins[j]
		var idx=a.draft.find(j)
		var name="空着" if idx==-1 else Work.NAMES[idx]
		var selected=j==a.focus
		if selected or idx==a.picked and held:
			circle(u,p,70.,37.,Honey if selected else Cream,3.14)
		if a.echo:name="远然" if j==1 else "第"+str(36+j)+"名"
		elif j==a.focus and held:name="放这儿"
		ink(u,name,p.x,p.y+9.,26,Honey if selected else (Dust if idx==-1 else Cream),1,136)
	if a.echo:
		ink(u,"校 内 广 播",x,242,23,Rust)
		ink(u,"午饭按月考名次。",x,307,28,Cream)
		ink(u,"第三十七名，",x,392,27)
		ink(u,"请把凳子搬走。",x,442,27)
		ink(u,"我把脚缩了回去。",x,558,24,Rust)
	elif held:
		ink(u,Work.NAMES[a.picked],x,267,37,Honey)
		ink(u,"放到有人的地方，",x,321,25)
		ink(u,"就换个座。",x,366,25)
	else:
		ink(u,"门   →",x,243,29,Honey)
		ink(u,"北窗正当中，",x,321,25,Dust)
		ink(u,"想留给画画的人。",x,366,25,Dust)
		if Work.free_window(a.draft):ink(u,"有地方搁画板了。",x,496,25,Honey)
	var tip="小满在桌子底下，替我扶住一条腿。" if a.echo else "方向键挪一挪。也能直接拖凳子和碗。"
	if held:tip="把"+Work.NAMES[a.picked]+"的凳子搬去哪儿？"
	ink(u,tip,w*.5,h-117,26,Dust,1,w-156.)

func beads(u,a):
	header(u,"账 房 里","中午几碗饭")
	var w=u.size.x
	ink(u,"小琴、牛牛，",71,301,28,Cream)
	ink(u,"再加上那俩小的。",71,351,27,Cream)
	ink(u,"我在门边瞅见的",71,455,26,Dust)
	ink(u,"那只碗，算谁的？",71,505,26,Dust)
	ink(u,"上头一颗算五。",w-317,266,25,Dust)
	ink(u,"底下一颗算一。",w-317,456,25,Dust)
	for i in a.pins.size():
		var active=(a.count>=5 if i==4 else a.count%5>3-i)
		var p=a.pins[i]
		if a.cursor==i or active:circle(u,p,49.,25.,Honey if a.cursor==i else Color(Cream,.648),2.)
	var mark=Vector2(u.size.x*.5,u.size.y-198)
	var digits="零一二三四五六七八九"
	var num=digits[a.count]
	ink(u,num+" 碗",mark.x,mark.y,37,Honey,1)
	ink(u,"点中间这档的红珠。  ↑ 多一碗    ↓ 少一碗",mark.x,u.size.y-119,26,Cream,1)

func running_stitch(u,a):
	var s=a.cloth
	var w=u.size.x
	header(u,"北 窗 底 下","缝个桌边兜")
	var x=w-237.
	var y=u.size.y*.322
	var range_y=minf(317.,u.size.y*.356)
	var cloth_size=Vector2(84.,range_y)
	ink(u,"粉线",x,y-44,26,Dust,1)
	for side in [-1.,1.]:
		var base=Vector2(x+side*89.,y)
		slash(u,base,Vector2(0,range_y),Color(Cream,.58))
		for j in Work.POINTS:
			if j%2==0:u.draw_circle(Vector2(x+side*.84*Work.width_at(j),y+j*range_y/36.),2.63,Dust)
	for j in s.trace.size():
		var pt=Vector2(x+.84*(s.trace[j]-100.),y+j*range_y/36.)
		if j==0:u.draw_circle(pt,3.,Rust)
		else:u.draw_line(pt,Vector2(x+.84*(s.trace[j-1]-100.),pt.y-range_y/42.),Rust,4.,true)
	if not s.finished():circle(u,Vector2(x+cloth_size.x*s.pen,y+s.offset*range_y),9.,8.,Honey,2.52)
	if s.finished():
		var end={"page":"左兜能放下画了。","spoons":"右兜能装四双筷子。","fold":"纸得对折，正好夹住。"}[s.result()]
		ink(u,end,w*.5,u.size.y-126,33,Honey,1)
	else:
		ink(u,"往左缝，",71,285,27,Dust)
		ink(u,"右边装筷子。",71,330,28)
		ink(u,"往右缝，",71,415,27,Dust)
		ink(u,"左边放张画。",71,460,28)
		var line="按住空格踩踏板，左右扶布。也能按住左键拖着缝。"
		if s.assist:line="她扶着我的手。按左或右换一条线。"
		if s.unpick:line="扯住一个线头，整趟都能抽出来。"
		ink(u,line,w*.5,u.size.y-122,27,Cream,1,w-191.)

func draw(u,a):
	var bottom=u.size.y
	u.draw_texture_rect(u.grad,Rect2(0,bottom-246,u.size.x,246),false)
	for i in [-1.,1.]:
		u.draw_set_transform(Vector2(u.size.x if i>0. else 0.,bottom if i<0. else .0),i*PI/2.,Vector2.ONE)
		u.draw_texture_rect(u.grad,Rect2(0,0,bottom,-541.),false,Color(1,1,1,.814))
	u.draw_set_transform(Vector2.ZERO,.0,Vector2.ONE)
	match a.mode:
		"chairs":chairs(u,a)
		"beads":beads(u,a)
		"sew":running_stitch(u,a)
	var keys=controls(a)
	for i in keys.size():
		var cell=foot(u,keys.size(),i)
		var pos=cell.get_center()
		var c=Honey if i==a.over or keys[i][0]==KEY_E else Cream
		ink(u,keys[i][1],pos.x,pos.y+8,24,c,1,cell.size.x-9.,false)
		if i==a.over:slash(u,pos+Vector2(-57,19),Vector2(112,-3),c,1.64)
