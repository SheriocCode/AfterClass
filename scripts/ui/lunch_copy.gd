extends RefCounted
# One pink carbon copy of the seating plan. The album and notebook both
# press exactly what was touched, including a crooked line and empty seats.
const Work=preload("res://scripts/play/noon_work.gd")
const Blue=Color("29495d")
const Red=Color("9d4436")
const Pale=Color("f0e3c0")
const Green=Color("476659")
const Pencil=Color("7f6757")
const TITLE={
	"teach":"七个礼拜天","carry":"赶在面坨以前","nap":"慢一刻","post":"一张换一张","guest":"北窗底下"}
const LATER={
	"teach":["签到本里多了许多个远。","最小那个字，是董小冬写的。"],
	"carry":["最后一张饭票上写着明天一定。","明天，他改卖早点。"],
	"nap":["她把钟拨慢一刻，给她妈睡个觉。","后来轮到她妈，早一刻钟来换她。"],
	"post":["画一张放进去。","下个礼拜来取一张。"],
	"guest":["四个小孩的名字。","怎么有五只碗？"]}
const WAIT={
	"stay":"六点半。她还真回来了。","pass":"明早八点，轮到我来替班。",
	"send":"没见到她。碗托人带回去了。"}
const BEFORE={
	"teach":["那段日子，我坐着给他们画。","他们数清了我有几个耳朵。"],
	"carry":["吃完了，小满把饭盒一翻。","盒底上，三个摊主在下棋。"],
	"post":["她在牌子上写，不会画也能来。","歪了，我替你补。"],
	"nap":["她宣布礼拜天中午，歇晌。","她妈这下能睡个囫囵觉了。"],
	"guest":["把凳子抬起来，底下有张纸。","去年的名字，拿指头抹不掉。"]}

static func keep(r):
	var small={}
	for k in ["noon_stitch","noon_seats","noon_voice","noon_after","noon_count","noon_rank","her_hands","pouch_market_note","pouch_wedge","fifth_bowl"]:
		if r.has(k):small[k]=r[k]
	return small.duplicate(true)

static func real(r):
	return r.has("noon_voice") or r.has("noon_count") or r.has("noon_seats") or r.has("noon_stitch") or r.has("fifth_bowl") or r.has("her_hands") or r.has("pouch_wedge")

static func front(r):
	var route=Work.result(r)
	if r.has("noon_after"):return [LATER[route][0],WAIT[r.noon_after]]
	if r.has("noon_voice"):return BEFORE[route]
	var lines=Work.marks(r)
	if r.has("her_hands"):lines.push_back("我的手，比她长一公分")
	if r.has("pouch_wedge"):lines.push_back("橡皮只剩下那么点大了")
	while lines.size()<2:lines.push_back(["碗底的字，刻得歪歪扭扭","竟然还缺了个小角"][lines.size()])
	return [lines[0]+"。",lines[1]+"。"]

static func back(r):
	var after=r.get("noon_after","")
	if after=="send":return ["给门卫","她吃饭总得把碗转半圈。","我替她转过一次。","转错了。"]
	if r.has("pouch_market_note"):return ["小满的字","前面得添个三。","试过了。","她在底下又给画了个电话。"]
	if r.has("her_hands"):
		return ["左手的两道杠","你伸过来试试。","一拃是十五公分，","到你这儿，得扣掉一公分。"]
	if r.has("noon_rank"):return ["第三十七名","红油漆底下，","还有一行字。","「门口有人等。」"]
	if r.get("noon_count")==5:return ["吴秋兰","小满也算一个。","她长到我这么大，","也回来吃。"]
	if r.has("pouch_wedge"):return ["橡皮的印子","有一半「借」字，","印到窗框上去了。","以后谁都别抠。"]
	return ["墙上的值班表","人走，把灯关了。","门口留一盏。","吴秋兰"]

static func post(r):
	var how=Work.result(r)
	var when=r.get("noon_after","")
	if when=="send":return ["我没有去。让门卫替我捎回去。","这回，豁口朝哪边我也不知道。"]
	if when=="pass":return ["她来电话了。","让我站在鱼摊那儿别动。"]
	if when=="stay" and r.has("her_hands"):return ["圆珠笔早洗掉了。","还是长一公分。"]
	return LATER[how] if when=="stay" else front(r)

static func oval(u,p,rx,ry,c,t=1.8,start=.0):
	var path=PackedVector2Array()
	for i in 37:
		var a=start+i*TAU/36.
		path.append(p+Vector2(cos(a)*rx+.91*cos(4.*a),sin(a)*ry-.83*sin(3.*a)))
	u.draw_polyline(path,c,t,true)

static func word(u,txt,at,px=21,ink=Blue,length=0.):
	u.press.print_ink(u,txt,at,px,ink,u.press.hand,1,0,length)

static func fabric(u,p,seam):
	# A scrap with a pair of pinking-shear edges, no imported cutscene art.
	for j in 2:
		var z=p+Vector2(4+j*4,-5+j*6)
		u.draw_rect(Rect2(z-Vector2(68,114),Vector2(136,228)),Color("44362834"))
	var cloth=Rect2(p-Vector2(69,115),Vector2(138,230))
	u.draw_rect(cloth,Color("4b7068"))
	for k in range(10):
		var xx=cloth.position.x+k*14.
		u.draw_rect(Rect2(xx,cloth.position.y,6.,230),Color("cecf9a73"))
		u.draw_line(Vector2(xx-1,cloth.position.y),Vector2(xx-1,cloth.end.y),Color("21493f91"),1.)
	for j in range(16):
		var y=cloth.position.y+j*14.5
		u.draw_rect(Rect2(cloth.position.x,y,138.,7.),Color("ccd0a281"))
		u.draw_line(Vector2(cloth.position.x,y+9),Vector2(cloth.end.x,y+9),Color("3a5959c3"),1.)
		for side in [-1.,1.]:
			var v=Vector2(p.x+side*69.,y)
			u.draw_colored_polygon(PackedVector2Array([v,v+Vector2(3.6*side,6.7),v+Vector2(0,13.8)]),Green)
	for s in [-1.,1.]:
		var end=p+Vector2(62.*s,109.)
		u.draw_dashed_line(end-Vector2(0,218.),end,Pale,1.5,5.3)
	var thread=PackedVector2Array()
	for i in Work.POINTS:thread.append(p+Vector2((seam[i]-100.)*.52,lerpf(-98.,98.,float(i)/(Work.POINTS-1))))
	u.draw_polyline(thread,Color("50241dce"),4.7,true)
	for i in range(1,thread.size()):u.draw_line(thread[i-1],thread[i].lerp(thread[i-1],.127),Color("e77251"),2.9,true)
	var end=thread[-1]
	u.draw_polyline(PackedVector2Array([end,end+Vector2(-7,18),end+Vector2(4,25),end+Vector2(9,15),end+Vector2(0,18),end+Vector2(-15,29)]),Red,1.94,true)

static func china(u,p,r):
	for a in [53.,49.,44.]:oval(u,p,a,a*.929,Blue,2.2 if a>50. else 1.32)
	oval(u,p,26.,25.,Pencil,1.34)
	if r.has("fifth_bowl") or r.get("noon_after","")=="stay":word(u,"满",p+Vector2(0,13),34,Blue)
	else:
		for k in 4:
			var t=float(k)*PI*.5
			oval(u,p+Vector2(31.,0.).rotated(t),6.,6.,Red,2.18)
	u.draw_polyline(PackedVector2Array([p+Vector2(38,-35),p+Vector2(36,-27),p+Vector2(44,-29)]),Red,3.,true)

static func draw(u,r):
	var plan=r.get("noon_seats",[])
	var page=r.has("noon_stitch")
	var center=Vector2(-80.,0.)
	if page:fabric(u,Vector2(132.,-7.),r.noon_stitch)
	else:
		china(u,Vector2(127.,-26.),r)
		if r.has("her_hands"):
			u.draw_line(Vector2(69,84),Vector2(187,85),Blue,1.43)
			for i in 17:
				var x=70.+7.1*i
				u.draw_line(Vector2(x,84),Vector2(x,67 if i%5==0 else 77),Blue,1.5)
			word(u,"记着，扣一公分",Vector2(129,118),20,Red)
		elif r.has("pouch_wedge"):word(u,"北窗不响了",Vector2(124,88),24,Green)
		else:word(u,"沿上有个豁口",Vector2(129,88),21,Red)
	word(u,"北　窗",center+Vector2(2.,-117.),22,Green)
	u.draw_line(center+Vector2(-120.,-107.),center+Vector2(119.,-108.),Pencil,1.31)
	for j in 6:
		var slot=center+Vector2((j%3-1)*87.,-63. if j<3 else 11.)
		var i=plan.find(j)
		if i!=-1:
			oval(u,slot,34.,23.,Color(Blue,.84),1.26)
			word(u,Work.NAMES[i],slot+Vector2(0,8),24,Blue)
		elif not plan.is_empty() and j==1:word(u,"画",slot+Vector2(0,10),29,Red)
		else:
			u.draw_line(slot-Vector2(14,-4),slot+Vector2(13,3),Color(Blue,.79),1.4)
	if plan.is_empty():word(u,"还没写名字",center+Vector2(0,-17),23,Pencil)
	if r.has("noon_count"):
		var n=int(r.noon_count)
		for j in 5:
			var h=center+Vector2(-92.+j*23.,95.)
			oval(u,h,9.,15.,Red if (n>=5 if j==0 else n%5>=j) else Green,1.9)
		word(u,"零一二三四五六七八九"[n]+" 碗",center+Vector2(74.,103.),25,Red)
	elif r.has("noon_rank"):word(u,"第三十七名",center+Vector2(.0,95.),22,Red)
	else:word(u,"四个孩子",center+Vector2(0,95),24,Green)
