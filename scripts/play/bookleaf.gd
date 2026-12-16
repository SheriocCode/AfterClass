extends Control
# One print run makes a front cover, a flyleaf and a page. The same sheets
# remain inside the physical book on the scale. Pencil notes know this run.
const DIM=Vector2i(532,736)
const OLD=Color("e5d9b8")
const BLUE=Color("27496a")
const INK=Color("243a3d")
const GREEN=Color("285954")
const RED=Color("a43227")
const STREET=preload("res://scripts/ui/street_print.gd")
const PEN=preload("res://scripts/ui/paper_ink.gd")
var woodcut=STREET.new()
var edition
var id=0
var port=""
var fist=false
var bicycle=false
var fish=false

func put(g,i):
	edition=g.ui.press
	id=i
	port=g.read.get("ferry_port","")
	fist=g.read.get("ferry_hidden",false)
	bicycle=g.read.has("saddle")
	fish=g.read.has("fish")
	size=Vector2(DIM.x*3,DIM.y)

func tag(s,x,y,px,c=INK,f=null,a=0,w=0):
	edition.print_ink(self,s,Vector2(x,y),px,c,f if f else edition.hand,a,0,w)

func line(x,y,a,b,c=INK,r=2.):
	draw_line(Vector2(x,y),Vector2(a,b),c,r,true)

func ink(pts,c=BLUE,w=3.):
	draw_polyline(PackedVector2Array(pts),c,w,true)

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func scuff(n=200):
	for j in range(n):
		var x=fmod(j*151.816,530.)
		var y=fmod(j*83.19,734.)
		line(x,y,x+2.+2.*sin(7.4*j),y-4.1,Color(INK,.114),1.4)

func _draw():
	rect(0,0,1596,736,OLD)
	for k in 3:
		draw_set_transform(Vector2(k*532,0))
		if k==0:cover()
		elif k==1:endpaper()
		else:
			match id:
				0:physics()
				1:marks()
				2:listening()
		scuff()
		for j in 23:
			var dx=(j if k!=1 else 531-j)
			line(dx,0,dx,736,Color("532f15",.345*exp(-j*.138)),1.36)
	draw_set_transform(Vector2.ZERO)

func cover():
	var c=[GREEN,Color("9b3c27"),Color("314a65")][id]
	var face=edition.sign
	var sand=Color("ead8a0")
	if id==0:
		rect(0,0,532,736,c)
		rect(32,0,4,736,sand)
		for i in range(14):
			var ps=[]
			for j in 85:
				var a=TAU*j/84.
				ps.append(Vector2(286,410)+Vector2(cos(a)*207.,sin(a)*68.).rotated(i*.232))
			ink(ps,Color("d3c985",.39),1.644)
		draw_circle(Vector2(457,294),18.5,sand)
		draw_circle(Vector2(286,410),30.,Color("cb803c"))
		tag("二 轮 复 习     ·     2002",72,80,29,sand,edition.header)
		line(71,100,468,100,sand,2.)
		tag("物  理",71,212,105,OLD,face)
		tag("选修   3-5    /    课后题",72,664,32,OLD)
	elif id==1:
		rect(0,0,532,736,Color("c09054"))
		rect(51,49,429,620,Color("d4ab73"))
		draw_rect(Rect2(51,49,429,620),c,false,3.)
		# A red, slightly uneven photocopier frame.
		draw_rect(Rect2(58,58,415,605),c,false,1.84)
		tag("县 第 一 中 学",265,138,36,c,edition.header,1)
		line(95,178,436,178,c,4.)
		line(95,186,436,186,c,1.)
		tag("周练合订本",268,296,70,c,face,1)
		tag("高 二 年 级    ·    上",266,367,34,c,edition.header,1)
		for j in 2:
			tag(["班级","姓名"][j],108,489+j*81,35,c,edition.body)
			line(198,497+j*81,410,497+j*81,c,2.4)
			tag(["三","远 然"][j],295,481+j*81,47,BLUE,null,1)
		PEN.oval(self,Vector2(343,178),185,69,RED,4.3,-.24)
		draw_set_transform(Vector2(343,178),-.24)
		tag("已订正",0,14,38,RED,edition.hand,1)
		draw_set_transform(Vector2.ZERO)
	else:
		rect(0,0,532,736,c)
		for i in range(9):
			line(0,224+i*33,532,95+i*33,Color("a04935" if i%4==0 else "8d9b98"),12.)
		rect(53,211,428,259,OLD)
		rect(59,217,415,246,c)
		rect(64,222,405,236,OLD)
		tag("听 力 训 练",264,321,69,c,face,1)
		tag("LISTENING   •   03",265,390,32,c,edition.mono,1)
		tag("晚自习前十分钟",264,632,39,OLD,null,1)
		tag("三班自印",264,689,31,OLD,edition.header,1)

func endpaper():
	# Stains on the inside cover. Two blue staples along the spine.
	rect(0,0,532,736,Color("cdbe9c"))
	rect(22,28,481,679,Color("e2d7b7"))
	for j in [121,532]:
		line(507,j,507,j+49,INK,5.)
		line(503,j+4,504,j+39,Color("b0a887"),2.6)
	match id:
		0:
			tag("如有拾到，请交给",62,119,37,INK)
			tag("高二（三）班",67,198,47,BLUE)
			tag("最后一排田昊",78,268,45,BLUE)
			line(80,282,418,266,BLUE,3.)
			tag("远然的后桌",183,331,39,RED)
			if port!="":
				for j in range(4):line(84,518+j*14,434,521+j*14,Color(BLUE,.59),2.)
				woodcut.fish(self,Vector2(127,496),2.,BLUE)
				woodcut.fish(self,Vector2(245,497),1.34,BLUE)
				if fist:woodcut.fish(self,Vector2(388,467),1.32,RED)
				tag("船停桥底下。" if port=="bridge" else "船停我家门口。",66,639,38,BLUE)
			else:
				tag("借我两天",65,554,49,BLUE)
				tag("这句话写了四个月",90,631,36,RED)
		1:
			tag("装 订 要 求",260,126,48,RED,edition.header,1)
			line(67,159,454,159,Color(RED,.55))
			for j in 3:tag(["依次排序，勿缺页。","统一用红笔订正。","家长签字。"][j],63,234+j*87,38)
			tag("我爸说他签过了",62,552,42,BLUE)
			tag("在草稿纸上",153,627,45,BLUE)
			ink([Vector2(96,594),Vector2(116,622),Vector2(153,568)],RED,5.)
		2:
			tag("磁带卡了先拍哪边？",54,136,39,INK)
			rect(66,218,371,213,INK)
			rect(83,237,337,144,Color("a59974"))
			rect(112,274,278,76,INK)
			for x in [158,347]:
				draw_circle(Vector2(x,311),25,OLD)
				draw_circle(Vector2(x,311),17,Color("655b4a"))
			tag("A",213,340,49,OLD,edition.mono)
			ink([Vector2(62,507),Vector2(93,479),Vector2(103,421),Vector2(81,452),Vector2(103,421),Vector2(120,460)],BLUE,4.)
			tag("拍这边",107,532,49,BLUE)
			tag("她画的箭头",172,623,40,BLUE)

func physics():
	tag("第十二讲      动量守恒",56,84,41,INK,edition.header)
	line(52,110,483,110,GREEN,3.2)
	tag("例 3    一小车静止在斜面上。",52,176,31)
	for i in range(3):line(55,214+i*23,465-i*i*24,214+i*23,Color(INK,.196),4.)
	var v=Vector2(230,343)
	draw_set_transform(Vector2(1064,0)+v,-.235)
	woodcut.tandem(self,Vector2.ZERO,2.49,BLUE)
	draw_set_transform(Vector2(1064,0))
	line(72,438,433,351,BLUE,3.17)
	line(72,438,429,439,BLUE,2.1)
	tag("这车还缺个什么？",55,517,42,BLUE)
	tag("我爸修好了。" if bicycle else "换个厚点的垫子。",66,595,40,RED)
	tag("后座借我坐坐。",141,662,40,BLUE)
	PEN.oval(self,Vector2(105,320),118,76,Color(RED,.85),3.16,-.096)

func marks():
	# The entire centre column can be torn from this overlay (see ledger.gdshader).
	tag("三班   月考原始成绩",265,79,43,INK,edition.header,1)
	tag("2000    ·    11    ·    10",265,125,26,RED,edition.mono,1)
	var ranks=["35","36","37","38","39","40","41"]
	var names=["陶森","吴薇","远然","陈科","乔丹","李想","陈小满"]
	var totals=["501","499","497","494","491","489","488"]
	rect(33,146,471,66,Color("c2b899"))
	for i in range(9):line(31,146+i*61.,503,146+i*61.,Color(INK,.87),1.87)
	for x in [31,130,343,503]:line(x,146,x,634,INK,1.95)
	tag("次",80,189,33,INK,edition.body,1)
	tag("姓    名",236,189,33,INK,edition.body,1)
	tag("总 分",422,189,33,INK,edition.body,1)
	for i in range(7):
		var y=252+i*61
		tag(ranks[i],79,y,34,INK,edition.mono,1)
		tag(names[i],236,y,36,INK,edition.header,1)
		tag(totals[i],419,y,36,INK,edition.mono,1)
	PEN.oval(self,Vector2(79,358),91.,62.,RED,3.,-.207)
	for x in [130,343]:
		draw_dashed_line(Vector2(x,147),Vector2(x,633),RED,3.9,8.)
	tag("家长签字",376,699,31,Color(RED,.91),edition.header,1)

func listening():
	tag("第三节    听对话",54,89,43,INK,edition.header)
	line(55,121,469,121,BLUE,3.)
	for j in range(8):line(55,214+j*63,476,214+j*63,Color(BLUE,.34),1.8)
	tag("What time is it now?",56,193,33,INK,edition.body)
	tag("A.   7:15      B.   7:30",53,257,32,INK,edition.body)
	tag("C.   7:45",56,319,32,INK,edition.body)
	# A private fourth answer to a question on the tape.
	tag("D.",63,393,42,RED)
	tag("晚两分钟再走",130,392,41,BLUE)
	PEN.oval(self,Vector2(82,379),66.,69.,RED,3.7,.14)
	tag("为什么？",232,478,41,RED)
	tag("我把表拨慢了",57,573,41,BLUE)
	tag("你就不算迟到",102,642,41,BLUE)
	if fish:
		woodcut.fish(self,Vector2(394,688),1.64,BLUE)
		woodcut.fish(self,Vector2(459,671),.944,BLUE)
