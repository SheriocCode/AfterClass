extends RefCounted
# A pencil rubbing of a particular suitcase, or the actual envelope with the
# stamps in the order the player placed them. Nothing is awarded on skip.
const Bag=preload("res://scripts/play/bag_tiles.gd")
const Mail=preload("res://scripts/play/local_stamps.gd")
const Ink=Color("355467")
const Faded=Color("607673")
const Red=Color("95463d")
const Cream=Color("e6ddc3")
const Hue=[Color("984839"),Color("427066"),Color("3e5971"),Color("a06b37")]
const NOTE=[
	["妈妈的字","小满，背上那个吴字拆了吧。","你穿着我上班的褂子睡觉，","明早又要找你的毛巾。"],
	["两个人的师傅","小马师傅给我让了一路座。","她说我妈头一回上工那天，","工号牌在胸口别反了。"],
	["她也有一张","妈妈把我那张合影，","和她夜校门口照的那张，","背靠背放在饭盒里。"],
	["四个小人","路口正好有人抬着门板过。","我顺着门框往上看，","还看见了你举着的手。"]]
const LETTER=[
	["信封的里子","这面白的，正好给你画。","你把信封翻过来，","拿糨糊重新粘一遍。"],
	["描图纸底下","拿它蒙在班里那张合影上。","有个人穿了一双新鞋，","瞧见没？红鞋带。"],
	["校刊上的字","你得把最后一栏接着往下读。","那有个征笔友的。","她留的是我家的地址。"],
	["两层纸","校刊上那棵树我给你描了。","翻过来一看，","咱俩一人坐一个树杈。"],
	["七路车","我试过了，倒着念一遍，","从最后一站到第一站，","正好够下一个坡。"],
	["七路车的窗户","小册子的封面缺了几扇窗，","我从描图纸上剪了六块。","你坐最后一排吧。"],
	["失物招领","七路站牌下捡到校刊一张，","上头写着，捡着了别送回来，","把你写的那一段寄给我。"],
	["第二封信","你往里面塞了这么多东西，","还剩一句没写。","我等着你再寄一封。"]]

var light=.0
var hold=false
var box=Bag.new()

static func back(r):
	if r.has("coach_case"):
		if r.has("sendoff"):return NOTE[r.coach_case.find(-1)-2]
		return ["售票员的铅笔","不托运。","东西在手上，","上车请自己拿好。"]
	if r.has("mailbox"):return LETTER[r.coach_letter[0]]
	return ["邮筒旁边","右手抬起挡雨盖，","信封横着往里放。","记得松手。"]

func stop():
	hold=false
	light=.0

func unfold():
	hold=not hold

func advance(dt):
	light=move_toward(light,1. if hold else .0,dt*3.768)

func pen(u,text,x,y,px=24,c=Ink,width=399):
	u.press.print_ink(u,text,Vector2(x,y),px,c,u.press.hand,1,0,width)

func ruled(u,p,q,c=Ink,w=1.58):
	u.reply.pencil(u,p,q,c,w)

func loop(u,p,size,c=Red,w=1.67):
	u.draw_arc(p,size,.092,TAU-.041,32,c,w,true)

func grid(u,board,t):
	var out=box.lap(board)
	var at=Vector2(-191.5,-115.)
	pen(u,"寄   存   处",-115,-140,23,Faded)
	pen(u,"七月十日        早",103,-139,21,Ink)
	var edge=74.
	u.draw_rect(Rect2(at-Vector2(8,8),Vector2(5*edge+16,3*edge+16)),Faded,false,1.8)
	for d in [-1,1]:
		var p=at+Vector2(2.5*edge+d*51.,3*edge+9.)
		ruled(u,p,p+Vector2(0,22),Faded,3.)
	ruled(u,at+Vector2(134,253),at+Vector2(236,253),Faded,2.78)
	for k in board.size():
		var code=board[k]
		if code<0:continue
		var c=[Ink,Faded,Red,Faded,Ink,Red][k]
		var turn=Bag.turn_of(code)
		var start=Bag.corner(code)
		var cells=box.parts[k][turn][1]
		for q in cells:
			var p=at+Vector2(start+q)*edge
			u.draw_rect(Rect2(p,Vector2(edge,edge)),Color(c,.086+t*.08))
			var around=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
			var corners=[p,p+Vector2.RIGHT*edge,p+Vector2.ONE*edge,p+Vector2.DOWN*edge]
			for side in 4:
				if q+around[side] in cells:continue
				var a=corners[side]
				var b=corners[(side+1)%4]
				ruled(u,a,b,c)
		var first=at+Vector2(start)*edge
		var size=Vector2(box.size_of(k,turn))*edge
		var middle=first+size*.5
		if k==0:
			for d in [-1.,1.]:
				var x=middle.x+size.x*.403*d
				ruled(u,Vector2(x,first.y+5),Vector2(x-1,first.y+size.y-5),Ink,3.3)
			pen(u,Bag.NAMES[k],middle.x,middle.y+11,27,c)
		elif k==1:
			for i in 2:
				var dot=at+(Vector2(start+cells[i+1])+.5*Vector2.ONE)*edge
				u.draw_circle(dot,3.2,Faded,true,-1.,true)
			var place=at+(Vector2(start+cells[0])+.5*Vector2.ONE)*edge
			pen(u,"外套",place.x,place.y+9,22,Faded)
		elif k==3:
			for d in [-1.,.0,1.]:
				var v=middle+Vector2.RIGHT.rotated(turn*PI*.5)*d*39.
				loop(u,v,16.,c)
				ruled(u,v+Vector2(-9,-4),v+Vector2(-5,-10),c)
		elif size.y>size.x:
			for j in Bag.NAMES[k].length():pen(u,Bag.NAMES[k][j],middle.x,middle.y-23+j*32,25,c)
		else:pen(u,Bag.NAMES[k],middle.x,middle.y+8,25,c)
	if t<=.0:return
	var paper=Rect2(-151+143*(1.-t),-47,304,116)
	u.draw_rect(paper,Color("53422a27"))
	paper.position-=Vector2(5.,6.)
	u.draw_rect(paper,Color("e8d9b6"))
	u.draw_rect(paper.grow(-5.),Color(Red,.45),false,1.3)
	pen(u,"随  身  携  带",paper.get_center().x,-15,22,Red)
	pen(u,Bag.NAMES[out]+"    一件",paper.get_center().x,31,28,Ink)
	loop(u,paper.end-Vector2(27,24),24.,Red,2.8)
	pen(u,"验",paper.end.x-27,paper.end.y-16,22,Red)

func stamp(u,p,k):
	var c=Hue[k]
	u.draw_rect(Rect2(p-Vector2(29,42),Vector2(58,82)),Cream)
	u.draw_rect(Rect2(p-Vector2(26,39),Vector2(51,75)),c,false,1.4)
	for i in range(-3,4):
		for d in [-1.,1.]:u.draw_circle(p+Vector2(d*29,i*11),2.,Color("9f957b"),true,-1,true)
	match k:
		0:
			for i in 2:
				var v=p+Vector2(-6+i*13,-16+i*14)
				ruled(u,v+Vector2(-11,-7),v,c,2.7)
				ruled(u,v,v+Vector2(14,-12),c,2.7)
		1:
			ruled(u,p+Vector2(-16,6),p+Vector2(13,-27),c,2.1)
			for i in range(6):
				var a=p+Vector2(8.-4*i,-16+4*i)
				loop(u,a+Vector2(6,-3*(i%2)),4.,c)
		2:
			for i in 4:
				var a=p+Vector2(.0,-27.+9*i)
				ruled(u,a+Vector2(-5-4*i,1),a+Vector2(6+4*i,0),c,3.3)
				ruled(u,a-Vector2(0,5),a+Vector2(0,5),c,3.5)
		3:
			for i in range(2):u.draw_arc(p+Vector2(.0,3),15.+5*i,PI,TAU,17,c,2.,true)
			ruled(u,p+Vector2(-20,7),p+Vector2(20,6),c)
	pen(u,str(Mail.VALUES[k])+"角",p.x,p.y+29,20,c,53.)

func post(u,data,t):
	var bits=data[0]
	var stamps=data[1]
	var shift=114.*t
	if t>.0:
		u.draw_rect(Rect2(-183,-59-shift,344,124),Color("e5d9b8"))
		u.draw_rect(Rect2(-179,-55-shift,336,114),Color(Red,.35),false,1.6)
		pen(u,"两 张 相 片",.0,-14.-shift,24,Ink)
		pen(u,Mail.explain(bits) if bits else "没有夹别的东西",.0,25.-shift,23,Faded,303.)
	u.draw_rect(Rect2(-213,-132+shift*.683,422,235),Color("d3c193"))
	u.draw_rect(Rect2(-218,-138+shift*.683,422,235),Color("eadcbd"))
	for i in 6:
		u.draw_rect(Rect2(-199.+i*20.,-119+shift*.683,17.,21.),Color(Red,.624),false,1.37)
	for i in stamps.size():stamp(u,Vector2(169.-i*59.,-91.+shift*.683),stamps[i])
	for y in [-6,37,81]:ruled(u,Vector2(-189,y+shift*.683),Vector2(175,y+shift*.683),Color(Faded,.55))
	pen(u,"东门外     修表铺",-76,-17+shift*.683,24)
	pen(u,"赵小满    收",-14,28+shift*.683,30)
	pen(u,"县中     周远 寄",-89,74+shift*.683,21)
	loop(u,Vector2(137,38+shift*.683),44.,Color(Red,.844),2.8)
	pen(u,"汽 站",137,29+shift*.683,20,Red)
	pen(u,"02.7.1",137,59+shift*.683,18,Red)

func draw(u,r,kind):
	var t=smoothstep(.0,1.,light)
	if kind=="journey":grid(u,r.coach_case,t)
	else:post(u,r.coach_letter,t)
