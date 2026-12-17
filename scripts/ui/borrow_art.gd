extends RefCounted
# A folded picture story, printed with three tired colours. The pieces
# lifted from the gutter can be carried to either half of the right page.
const SIZE=Vector2(1440,810)
const INK=Color("253e4d")
const PALE=Color("5b6c68")
const DUST=Color("53655b7c")
const COLD=Color("829f97")
const WARM=Color("b85a39")
const RED=Color("984230")
const CREAM=Color("eee2bc")
const WHITE=Color("f3ebcf")
const OCHRE=Color("ca9343")
const DEEP=Color("162c34")
const PREV=Rect2(66,708,239,89)
const NEXT=Rect2(1068,702,333,96)
const PNG=Rect2(776,704,279,92)
const STOW=Rect2(1094,9,280,69)
const PIN=Vector2(720,393)
const SPOTS=[[Vector2(921,318),Vector2(1189,301)],[Vector2(928,312),Vector2(1196,259)],[Vector2(925,285),Vector2(1181,334)]]
const CHAPTER=["过河","拾级","还衣","封底"]
const CAPTION=[
	["小孩儿从桥上跳下来，去找龙王爷。","「我妈天天上夜班。能借她一天吗？」"],
	["龙王摸了半天，只摸着一件黄袍。","「这衣裳挡雨。先借你一天。」"],
	["第二天一早，衣襟上溅了两点泥。","小孩儿把龙袍放在井沿上，搓了两下。"],
	["提着借条的龙王爷也来了。","「明早，我想送闺女上学。」"]]
const ASK=[["远然，你说，他踩着什么过的河？","柳叶，还是一条小白鱼？"],
	["下雨了。黄袍往哪儿披呢？","馒头怕湿。灯笼也怕。"],
	["人家要来拿了。先晾一晾。","窗户那头还是巷口那头？"]]
const LABEL=[["柳叶","小白鱼"],["馒头","灯笼"],["窗户","巷口"]]
const WRITE=[
	[["他站到柳叶上。鞋底一痒，","一只蚂蚁从叶脉上爬了过去。"],["小白鱼一眨眼就游过了河。","他回过头，浪花才跟了上来。"]],
	[["馒头一热，把黄袍烘得鼓鼓囊囊。","两个鼻尖挤到了一块儿。"],["二楼半的灯亮了。","雨把地上那颗梨越洗越黄。"]],
	[["小孩儿往前推了半扇窗户。","巷子里就有了晾衣裳的地方。"],["巷子口来了好几个借衣裳的。","他给他们挨个儿记上名字。"]]]
var u
var d
var s
var base
var t=.0
var n=0
var picked=-1
var highlight=-1

static func fit(ui):
	var a=minf(ui.size.x/SIZE.x,ui.size.y/SIZE.y)
	return Transform2D(.0,Vector2.ONE*a,.0,(ui.size-SIZE*a)*.5)

func set_at(dx,dy,z=1.,turn=.0):
	u.draw_set_transform_matrix(base*Transform2D(turn,Vector2.ONE*z,.0,Vector2(dx,dy)))

func raw(a):
	var p=PackedVector2Array()
	for i in range(0,a.size(),2):p.append(Vector2(a[i],a[i+1]))
	return p

func flat(a,c):
	u.draw_colored_polygon(raw(a),c)

func stroke(a,c=INK,w=2.46):
	var p=PackedVector2Array()
	for i in range(0,a.size(),2):
		var b=Vector2(a[i],a[i+1])
		if p.size()>0:
			var q=p[-1]
			var len=ceili(q.distance_to(b)/13.)
			for k in range(1,len):
				var l=q.lerp(b,k/float(len))
				p.append(l+Vector2(.61*cos(l.y*.62),.84*cos(l.x*.354)))
		p.append(b)
	u.draw_polyline(p,c,w,true)

func wash(a,c,pen=INK,w=2.27):
	flat(a,c)
	stroke(a+a.slice(0,2),pen,w)

func oval(x,y,a,b,c,edge=INK,w=1.95):
	var p=PackedVector2Array()
	for j in 33:
		var theta=TAU*j/32.
		p.append(Vector2(x,y)+Vector2(a*cos(theta),b*sin(theta))*(1.+.029*sin(theta*3.+x)))
	if c.a>.0:u.draw_colored_polygon(p,c)
	if edge.a>.0:u.draw_polyline(p,edge,w,true)

func dot(x,y,r,c=INK):
	u.draw_circle(Vector2(x,y),r,c)

func write(words,x,y,px,col=INK,align=0,width=0,face=null):
	d.print_ink(u,words,Vector2(x,y),px,col,d.hand if not face else face,align,0,width)

func floor_line(x,y,a):
	for j in range(0,a,11):
		var v=cos(j*.59+y)
		var r=x+j
		var h=y+3.4*v
		stroke([r,h,r+7.+v*2.,h-10.+v*7.],DUST,1.31)
	stroke([x,y,x+61,y-1,x+a,y+2],PALE,1.95)

func kid(x,y,z,facing,hood=false,open=false):
	# Origin is between the two shoes.
	var lean=sin(t*2.4)*2.
	stroke([x-16*z,y+z,x+19*z,y+z],DUST,z*4.3)
	set_at(x,y,z)
	if facing==-1:u.draw_set_transform_matrix(base*Transform2D(.0,Vector2(-z,z),.0,Vector2(x,y)))
	var b=sin(2.*t+1.)*2.
	stroke([-9,-32,-11,-23,-16,-4],INK,11.)
	stroke([9,-33,10,-22,16,-4],INK,11.)
	stroke([-19,-2,-10,-1, -9,-2],INK,5.)
	stroke([13,-1,22,-1,23,-2],INK,5.)
	wash([-18,-31,-17,-53,-10,-65,5,-65,15,-61,21,-32],WARM if hood else COLD)
	stroke([-7,-59,2,-40,17,-37],PALE,1.72)
	var arm=12 if open else 0
	wash([6,-58,15,-59,25,-51-arm,34,-54-arm,37,-44-arm,22,-39-arm,9,-45],CREAM)
	stroke([-11,-58,-28,-47-arm,-36,-45-arm],INK,8.)
	oval(37,-49-arm,4.71,5.,WHITE)
	oval(-36,-45-arm,4.6,5.1,WHITE)
	stroke([-1,-65,-1,-56],INK,8.)
	wash([-16,-94+b,9,-99+b,19,-88+b,18,-79+b,23,-76+b,17,-72+b,14,-65+b,-1,-63+b,-13,-70+b],CREAM)
	flat([-15,-68+b,-24,-78+b,-22,-97+b,-15,-95+b,-9,-106+b,1,-101+b,15,-103+b,21,-91+b,12,-90+b,9,-85+b,4,-87+b,1,-76+b,-8,-74+b,-14,-66+b],INK)
	oval(-4,-75+b,5.,6.1,CREAM)
	dot(12,-80+b,2.64)
	stroke([11,-71+b,16,-72+b],RED,1.34)
	stroke([2,-71+b,6,-73+b],WARM,2.12)
	if hood:
		wash([-18,-65,-14,-72,17,-66,13,-58,5,-57],RED)
		flat([-16,-67,-44+lean,-64,-55,-70+lean,-49,-56,-26,-58],RED)
	set_at(0,0)

func leaf(x,y):
	var sway=3.8*sin(2.14*t)
	wash([x-106,y-14+sway,x-61,y-3,x-13,y-11,x+46,y-16,x+95,y-10-sway,x+61,y+6,x+9,y+17,x-35,y+13,x-71,y+6],Color("859868"))
	stroke([x-120,y-21+sway,x-61,y+1,x+16,y+3,x+61,y-6,x+88,y-10-sway],INK,1.89)
	for j in 5:
		var i=x-51+j*23
		stroke([i,y+2,i+16,y-6-j],INK,1.2)
		stroke([i+2,y+2,i+14,y+7],INK,1.2)

func fish(x,y):
	var v=sin(3.126*t)*9.
	wash([x-99,y-5,x-61,y-19,x-24,y-31,x+22,y-22,x+56,y-3,x+87,y-21+v,x+85,y+23+v,x+54,y+3,x+24,y+19,x-25,y+26,x-74,y+14],WHITE)
	stroke([x-52,y-20,x-39,y-9,x-41,y+4,x-54,y+17],PALE,2.)
	dot(x-70,y-6,5.)
	dot(x-72,y-7,1.7,WHITE)
	stroke([x-96,y-5,x-81,y-1],INK,1.83)
	wash([x-24,y+2,x-4,y+18,x+7,y-2],COLD)
	for j in 7:
		var k=x-30+j*9
		stroke([k,y-11,k+4,y-7,k,y-4],DUST,1.26)
	for j in 3:oval(x-99+sin(t*2.+j)*6.,y-24-fmod(12.*t+17.*j,53.),2.1+j,2.1+j,Color(0.,0.,0.,0.),PALE,1.58)

func lantern(x,y,r):
	stroke([x,y-r*1.5,x,y+r*2.22],INK,2.)
	for j in [0,1,2]:stroke([x+j*4-4,y+r*1.05,x+j*3-6+6.*sin(t*1.71),y+r*2.26-4*j],RED,3.5)
	oval(x,y,r*.81,r,OCHRE)
	oval(x,y,r*.53,r,Color("f3c260"),WARM,2.25)
	stroke([x,y-r,x,y+r],WARM,1.68)
	for i in [-1,1]:stroke([x-r*.36,y+i*r,x+r*.36,y+i*r],INK,7.)

func basket(x,y):
	u.draw_arc(Vector2(x,y),71.,PI,TAU,28,RED,5.,true)
	for side in [-1,1]:
		var k=x+side*28
		oval(k,y-13,29.4,25.6,WHITE)
		stroke([k-9,y-35,k-4,y-30,k+4,y-36,k+11,y-31],DUST)
		dot(k-14*side,y-17,2.6)
		dot(k-23*side,y-12,3.259,RED)
	wash([x-76,y-4,x+76,y-7,x+61,y+36,x-62,y+34],OCHRE)
	stroke([x-71,y+7,x+71,y+5],INK)
	for j in range(-51,56,13):stroke([x+j-6,y+30,x+j+4,y+11],PALE,1.76)

func robe(x,y,z,twist=.0):
	set_at(x,y,z,twist)
	var sway=4.1*sin(t*2.043)
	var shape=[-27,-52,-12,-53,0,-39,13,-53,26,-50,66,-29,55,-3,28,-15,42+sway,53,-40+sway,55,-27,-16,-56,-2,-68,-31]
	wash(shape,Color("d4a34f"),INK,2.7)
	stroke([-62,-33,-50,-8],RED,5.)
	stroke([58,-32,48,-8],RED,5.)
	stroke([13,-51,-20,-28,-26,25],INK)
	stroke([-13,-51,-2,-39],INK)
	stroke([-36+sway,40,sway,43,37+sway,39],RED,2.)
	stroke([-40+sway,48,34+sway,47],RED,4.6)
	oval(2,8,23,22,Color("ebbc67"),RED)
	stroke([-7,-7,-14,1,-8,2,-4,1,-1,6,-5,10,-11,8,-11,16,2,21,9,17,6,10,10,6,16,12],RED,3.6)
	stroke([-6,-4,-5,-16,2,-9,8,-13,9,-6,13,-5],RED,2.367)
	dot(-7,-3,2.4)
	set_at(0,0)

func dragon(x,y,z):
	set_at(x,y,z)
	wash([-39,39,-74,50,-95,114,-76,127,67,130,83,71,44,43],Color("698b85"))
	stroke([-59,76,-22,107,16,95],INK,3.)
	for k in range(-52,65,17):stroke([k,117,k+7,107,k+16,114],DUST,2.)
	stroke([-34,-21,-72,-65,-89,-67,-96,-83,-90,-96,-93,-80,-70,-79,-65,-102,-55,-109,-59,-74,-27,-53],RED,4.)
	stroke([26,-28,44,-68,37,-87,41,-99,48,-83,59,-80,67,-92,89,-99,70,-81,68,-59,46,-40],RED,4.)
	wash([-62,-38,-96,-57,-108,-34,-91,-18,-116,1,-97,11,-117,29,-89,46,-87,66,-46,48,22,54,66,27,93,33,84,7,96,-21,75,-26,78,-52,49,-39],COLD)
	wash([-57,-38,-31,-62,2,-66,45,-44,51,-21,73,-1,65,23,37,43,-12,39,-41,10],Color("a0ae93"))
	stroke([-19,15,-1,32,66,29,73,20],INK,5.2)
	wash([1,-16,46,-14,78,-21,92,-12,90,4,64,10,37,7,16,20,-1,13],CREAM)
	for j in 2:oval(44+29*j,-5,5.,7.,INK)
	oval(-1,-30,16.,19.,WHITE)
	dot(5,-24+1.7*sin(t),6.874)
	stroke([-37,-44,-21,-44,-15,-58,8,-58,21,-45],INK,6.)
	var v=4.*sin(t*2.)
	stroke([1,6,-18,5,-47,19+v,-80,1,-71,-10+v],RED,2.8)
	stroke([62,4,75,13,112,-7+v,130,11,118,22+v],RED,2.8)
	flat([-16,34,5,50,7,85,20,79,39,115,42,65,64,92,59,30],WHITE)
	stroke([-16,34,5,50,7,85,20,79,39,115,42,65,64,92,59,30],INK,2.4)
	set_at(0,0)

func bank(x,y):
	var rise=[x,y+61,x+56,y+26,x+108,y+32,x+187,y+7,x+260,y+42,x+342,y+31,x+435,y-1,x+518,y+42]
	flat(rise+[x+518,y+86,x,y+91],Color("a5ad91"))
	stroke(rise,PALE,1.84)
	for i in 13:
		var v=x+23+i*39
		var p=y+41+36*sin(i*1.34)
		stroke([v,y+84,v-2,p,v+10,p-7],DUST,2.)
		stroke([v-5,p+6,v-13,p-7],DUST,2.)
	for j in 3:
		var a=x+118+j*49
		var b=y+7-17*j+sin(t*2.1+j*1.37)*4.
		var c=7.*cos(5.13*t+j)
		stroke([a,b-c,a+10,b,a+18,b-c],PALE,1.669)

func riverbed(x,y):
	var moss=Color("8aa495aa")
	flat([x,y+7,x+211,y-5,x+419,y+8,x+518,y-3,x+518,448,x,446],moss)
	for j in 14:
		for r in 2:
			var a=x+60.+180*r+54.*sin(j*2.124+t*.53)+94.*int(j%2)
			var b=y+9+j*8.62+cos(j+t)
			var l=18.+12.*cos(j*.766)
			stroke([a,b,a+l,b+1.,a+1.74*l,b],CREAM if j%3 else PALE,1.45)

func bridge():
	bank(133,205)
	riverbed(133,301)
	wash([134,220,263,213,369,229,362,264,312,264,270,289,256,333,259,371,216,372,213,320,197,280,162,262,134,262],Color("b6a37c"))
	for j in 6:
		var x=142+j*41
		var y=218+3.*j
		stroke([x+7,y-2,x+2,y-39],INK,5.8)
		stroke([x+2,y-32,x+38,y-29],INK,5.)
		stroke([x-1,y+3,x-2,y+28],PALE,1.55)
	stroke([132,247,237,243,358,249],PALE)
	oval(238,375,51,11,Color(0.,0.,0.,0.),PALE,1.9)
	var a=clampf(fmod(t*.317,1.5),.0,1.)
	var y=242.+a*131.-69.*sin(a*PI)
	kid(366+113*a,y,.906,1,true,true)
	if a>.756:
		oval(477,373,58+9*sin(t*2.),9.,Color("bed1bd84"),WHITE)
		for j in 5:
			var x=476+cos(j*3.07)*(39.+9*j)
			dot(x,353-23*sin(j+2.1*t),2.+1.5*absf(cos(j*2.)),WHITE)
	for j in 3:stroke([354+j*16,197+j*3,376+j*12,174+j*4],WARM,2.)

func rain(x):
	for j in 88:
		var p=x+12+fmod(j*83.188,484.)
		var y=174+fmod(74.*t+j*51.31,249.)
		stroke([p,y,p-5,y+17],Color("334f612a"),1.68)

func watergate():
	flat([139,285,183,261,225,273,296,231,375,242,457,291,526,267,586,288,648,249,648,449,139,449],Color("a8b29c"))
	for j in 4:
		var x=152.+j*137.
		var y=239-33.*sin(j*1.38)
		stroke([x,y+50,x+6,y,x+40,y-20,x+84,y,x+86,y+61],DUST)
		stroke([x-3,y+7,x+85,y+10],DUST)
	riverbed(136,306)
	dragon(289,289,1.139)
	kid(548,381,1.274,-1,true,false)
	robe(431,337,.926,.104*sin(1.345*t))
	oval(524,394,79,9,Color(0.,0.,0.,0.),WHITE)
	for x in [177,209,413,593]:
		for k in 2:
			var h=241+52.*sin(.8*t+x+3.72*k)
			oval(x+14.*k,h,3.5+2*k,3.5+2*k,Color(0.,0.,0.,0.),PALE,1.5)

func stairs():
	wash([791,412,912,405,913,381,1027,378,1029,348,1133,345,1137,317,1309,300,1311,445,792,446],Color("98a796"))
	for j in 4:
		var y=422-j*30
		stroke([809+j*110,y,1307,y-5],PALE,1.62)
	wash([826,187,946,182,944,315,827,321],COLD)
	stroke([832,249,942,245],PALE,4.)
	stroke([884,184,886,318],PALE,5.)
	for j in range(0,50,11):stroke([832+j,203,839+j,192],WHITE,1.282)
	stroke([1032,174,1059,174,1064,264,1057,338],INK,5.)
	stroke([1278,174,1268,219,1268,316],INK,5.)
	stroke([1089,187,1241,185],PALE,5.)
	stroke([1196,187,1197,240],INK,2.)
	basket(930,360)
	lantern(1196,261,31.)
	if picked==1:oval(1197,400,38+sin(2.*t)*2.,14,Color("f4be6266"),OCHRE)
	kid(1061,350,.809,1,false,true)
	rain(795)

func well():
	floor_line(141,420,480)
	for j in 5:
		var x=141+j*98
		stroke([x,331,x+3,213,x+89,206,x+87,298],DUST)
		stroke([x+18,223,x+16,259,x+55,255,x+53,219,x+18,223],DUST)
		stroke([x+36,222,x+35,257],DUST,1.46)
	stroke([139,281,637,262],PALE,2.)
	stroke([234,340,228,186,354,179,367,324],INK,8.)
	oval(305,197,23.,23.,OCHRE)
	stroke([308,204,308,310],INK,1.738)
	wash([157,308,396,306,391,398,161,391],Color("9ba68d"))
	for j in 3:
		var y=324+24*j
		stroke([169,y,390,y-4],PALE,1.5)
		for k in 3:
			var x=178+22*(j%2)+73*k
			stroke([x,y-1,x+2,y+17],DUST,2.)
	oval(277,310,121.,27.,CREAM)
	oval(277,310,98.,16.,COLD)
	kid(528,404,1.344,-1,true,false)
	robe(430+7*sin(4.*t),351+6*cos(t*4.),.888,-.314)
	oval(427,413,86.,19.,Color("86ac9b74"),PALE,2.21)
	for j in 11:
		var k=427+sin(t*1.74+3.3*j)*67.
		oval(k,395.-fmod(11.*j+21.*t,49.),4.,5.,Color(0.,0.,0.,0.),WHITE,1.86)

func line_dry():
	wash([794,181,983,182,1002,362,794,420],Color("a7b19c"),PALE)
	wash([817,211,938,216,943,312,818,334],CREAM)
	stroke([881,215,880,324],PALE,5.)
	stroke([818,271,943,260],PALE,4.2)
	for j in 4:
		var x=1013+j*64
		var y=192+sin(j*2.65)*22
		stroke([x,319,x,y,x+52,y+6,x+52,331],DUST,2.)
		stroke([x+2,y+25,x+50,y+32],DUST,2.)
	stroke([1245,239,1253,421],INK,7.4)
	stroke([836,219,915,236,1054,274,1191,285,1250,274],INK,2.763)
	for j in range(6):
		var x=972.+23.*j
		stroke([x,253+5*j,x+3,270+5*j],RED,4.)
	kid(1090,427,.776,-1)
	if picked==1:
		for j in 2:kid(998+j*39,418+j*10,.563,1,true,false)
	else:floor_line(1168,412,129)
	floor_line(834,434,251)

func last_page():
	var end=s.leaves
	dragon(286,293,1.08)
	kid(546,398,1.413,-1,true,true)
	flat([395,298,463,291,470,378,383,370],WHITE)
	stroke([395,298,463,291,470,378,383,370,395,298],PALE)
	for i in 4:stroke([404,319+12*i,454-i*6,313+i*12],DUST,1.7)
	floor_line(173,434,436)
	# Light through the last two leaves. The child's outlines come to rest
	# on his mother's for an instant before the two separate.
	var a=smoothstep(.0,1.,.5+.5*cos(t*1.278))
	flat([797,172,1301,169,1314,441,799,447],Color("c5b895"))
	wash([826,195,1270,190,1274,426,828,433],Color("9da68b"),PALE)
	wash([844,206,1081,202,1080,405,845,409],Color("dcd2ae"),PALE)
	stroke([943,202,945,408],PALE,5.51)
	stroke([840,249,1077,244],PALE,3.77)
	stroke([1245,297,1246,364],PALE,3.24)
	kid(1022,424,1.776,1,true,false)
	flat([817,189,1284,178,1293,444,812,449],Color("efe7c980"))
	var x=1038+112*a
	kid(x,419,1.74,-1,false,false)
	oval(x+18,254,20.,21.,INK)
	if end[1]:lantern(864,312,23.)
	else:basket(888,361)
	if end[0]:fish(1161,222)
	else:leaf(1158,221)

func scene():
	match n:
		0:
			bridge()
			bank(790,204)
			riverbed(791,295)
			leaf(919,320)
			fish(1188,333)
		1:
			watergate()
			stairs()
		2:
			well()
			line_dry()
		3:last_page()

func paper():
	var shift=sin(s.flick*PI)*11.
	flat([77,103,721,102,1370,119,1364,698,703,664,91,708],Color("101c21ae"))
	flat([77,88,709,82,1361,97,1354,684,714,671,85,704],Color("9e9478"))
	flat([73,82,721,92,1360,84,1350,676,714,665,78,691],Color("b6a785"))
	flat([65,71,340,66,688,79,719,94,761,83,1356,79,1348,664,759,656,719,663,680,654,82,679],Color("e2d8b6"))
	flat([720,94,757,83,1356,79,1348,664,754,656,720,663],Color("dbd2af"))
	u.draw_texture_rect(u.grain,Rect2(87,94,1252,553),true,Color("866f470e"))
	for k in range(1,22):
		stroke([716.-k,94.,717.-k,661.],Color(Color("614222"),.017*(22-k)),1.526)
		stroke([718.+k,94.,719.+k,661.],Color(Color("685831"),.015*(22-k)),1.67)
	stroke([717,96,719,660],Color("73472c83"),1.89)
	for y in [151,375,588]:
		stroke([710,y-4,713,y+23],PALE,2.54)
		stroke([712,y-4,716,y+22],CREAM,1.74)
		dot(711,y-3,1.43)
		dot(714,y+23,1.43)
	flat([1312,657,1349,628,1348,664],Color("988966"))
	flat([1303,648,1348,617,1309,609],Color("f2e5bd"))
	write("借 一 天",124+shift,132,39,INK)
	write("中  册",341,130,23,PALE)
	write("小 满  画",654,129,25,RED,2)
	write("远 然  补",796+shift,132,25,RED)
	write(CHAPTER[n],1300,129,31,INK,2)
	for x in [128,786]:
		var a=[x,154,x+528,152,x+530,459,x-2,463]
		wash(a,Color("ece3c6"),INK,2.181)
		stroke([x+7,160,x+522,159,x+521,453,x+6,456,x+7,160],DUST,1.17)
	for j in 2:
		var x=395.+j*653.
		stroke([x-55,631,x-24,630],DUST,1.496)
		stroke([x+24,631,x+54,629],DUST,1.496)
		write(str(n*2+j+1),x,638,23,PALE,1,0,d.mono)

func text_under():
	var words
	if n==3:
		words=["我妈下班回来，坐在台阶上等我。",
				"我们把两个馒头吃了六十分钟。" if s.leaves[1]==0 else "灯一灭，天就亮了。我们谁也没动。"]
		if s.leaves[2]:words[0]="她在簿子上签了名。借儿子一小时。"
	else:words=ASK[n] if picked<0 else WRITE[n][picked]
	for j in 2:
		write(CAPTION[n][j],142,522+j*52,31 if u.large else 28,INK,0,513)
		write(words[j],793,522+j*52,32 if u.large else 29,RED if picked<0 and n<3 else INK,0,506)
	if n==3:
		write("妈妈画大了。两个脸叠一叠看。",1278,606,21,RED,2)
		return
	if s.reading or s.printing:return
	for i in 2:
		var p=SPOTS[n][i]
		var x=p.x
		var y=432
		var col=Color("f9ebca") if highlight==i else CREAM
		var w=53. if LABEL[n][i].length()<3 else 69.
		flat([x-w,y-21,x+w,y-19,x+w+4,y+10,x-w-2,y+8],col)
		write(str(i+1)+"  "+LABEL[n][i],x,y+3,23,RED if i in [highlight,picked] else INK,1)
		if highlight==i or picked==i:stroke([x-w+2,y+9,x+w,y+6],RED,2.01)

func pieces():
	if n==3:return
	var target=PIN
	if s.drag:target=s.pointer
	elif picked>=0:target=SPOTS[n][picked]
	else:
		flat([662,303,762,291,779,467,673,475],Color("432f1f53"))
		wash([659,294,755,284,777,457,676,473],CREAM,Color("998157a2"),1.436)
		stroke([677,313,741,305],DUST,1.51)
		write("添  上",716,446,22,RED,1)
		target.y+=3.6*sin(3.*t)
	if s.drag:
		oval(target.x,target.y+18,53.,38.,Color("13242a38"),Color(0.,0.,0.,0.))
	if n==0:kid(target.x,target.y-2,.846,1,true,true)
	else:
		var size=.757 if target.x<780. else 1.
		robe(target.x,target.y-21 if target.x<780. else target.y,size,.042*sin(t*2.1))
	if not s.printing and (s.drag or picked==-1):
		for i in 2:
			var p=SPOTS[n][i]
			var r=47.+3.*cos(3.39*t+i)
			u.draw_arc(p,r,.4,1.87,17,Color("92422ea3"),1.76,true)
			u.draw_arc(p,r,2.42,5.51,36,Color("92422e91"),1.51,true)

func margins():
	if s.printing:return
	var pos=base.affine_inverse()*u.get_local_mouse_position()
	var white=Color("e6e4d1")
	var lit=Color("ffd191")
	write("X   先合上" if not s.reading else "X   合上",1352,54,26,lit if STOW.has_point(pos) else white,2)
	var back="←    前一页" if s.reading else "↑    往回翻"
	if n>0:write(back,105,757,28,lit if PREV.has_point(pos) else white)
	var next="E   翻页   →" if n<3 else ("E   合上" if s.reading else "E   收进书包")
	write(next,1345,758,31,lit if NEXT.has_point(pos) or picked!=-1 or n==3 else white,2)
	if s.reading or n==3:
		write(s.note if s.wait>.0 else "P   留下这一页",919,756,25,lit if PNG.has_point(pos) or s.wait>.0 else white,1)
		if s.reading:write("←   →    翻一翻",470,756,25,white,1)
	else:
		write("拖动纸片，或按 1、2 落笔",513,756,26,white,1)
		write("F   小满帮我补",955,756,25,white,1)

func draw(ui,state):
	u=ui
	d=ui.press
	s=state
	t=1.72 if s.printing else s.t
	n=s.page
	picked=s.now()
	highlight=s.hover()
	base=fit(u)
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("142a2cae") if not s.printing else Color("233633"))
	u.draw_set_transform_matrix(base)
	paper()
	scene()
	text_under()
	pieces()
	margins()
	u.draw_set_transform(Vector2.ZERO)
	s=null
	u=null
	d=null
