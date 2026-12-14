extends Node2D
# A paper theatre. Coordinates are millimetres of the paper design in a
# 1248 by 762 projection, independent of the player's screen resolution.
var typeface
var narrow
var t=0.
var scenario=false
var fish=Vector2(154,463)
var boat=Vector2(293,437)
var heading=1.
var dip=0.
var black=0.
var approach=0.
var inspection=0.
var ally=0.
var drift=0.
var lightning=0.
var got_there=false
var port=""
var to_port=""
var awake=false
var waves=[]
var chalk=false
var ember=Color("ce6134")
var deep=Color("23313b")
var steam=Color("fce3a0")
var pond=Color("b37e48")
var far=Color("bc8552")
var smoke=Color("775142")
var dim=Color("604136")
var night=Color("263947")
const JADE=Color("5aaba1")

func ink(text,point,sz,col,font=null,anchor=1):
	var face=font if font else typeface
	if not face:return
	var width=face.get_string_size(text,0,-1,sz).x
	draw_string(face,point-Vector2(width*.5 if anchor==1 else 0,0),text,0,-1,sz,col)
func pen(points,color,weight=2.):
	draw_polyline(PackedVector2Array(points),color,weight,true)
func cut(points,color):
	draw_colored_polygon(PackedVector2Array(points),color)
func block(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)
func disc(x,y,r,col):
	draw_circle(Vector2(x,y),r,col,true,-1.,true)
func arc(x,y,r,lo,hi,col,thick=1.6):
	draw_arc(Vector2(x,y),r,lo,hi,17,col,thick,true)

func sky():
	var till=black if scenario else 0.
	deep=Color("352b32").lerp(Color("0c1728"),till)
	dim=Color("6b4136").lerp(Color("182733"),till)
	smoke=Color("935b42").lerp(Color("1a303b"),till)
	steam=Color("ffdf96").lerp(Color("96caba"),till)
	far=Color("c78b58").lerp(Color("314957"),till)
	pond=Color("dda456").lerp(Color("1e3645"),till)
	ember=Color("c13f25").lerp(Color("4b968a"),till)
	var a=Color("b96f3d").lerp(night,till)
	var b=Color("ffdc87").lerp(Color("2c4858"),till)
	for i in 58:
		var v=float(i)/58.
		block(0,i*7.,1248,7.2,a.lerp(b,sin(v*1.666)))
	var tx=861.+11.*cos(t*.06)
	var ty=176.-8.*cos(t*.056)
	disc(tx,ty,106.,Color(steam,.1))
	disc(tx,ty,80.,Color(steam,.17))
	disc(tx,ty,68.,steam)
	for i in range(17):
		var x=fposmod(120.+i*189.-t*3.8,1399.)-79.
		var y=112.+54.*sin(i*35.12)
		var w=94.+75.*cos(i*37.1)
		pen([Vector2(x,y),Vector2(x+w*.64,y+1.35),Vector2(x+w,y-.7)],Color(steam,.334),.9+fmod(i,3.)*.68)
	if till>.04:
		for i in 44:
			var x=35.+fmod(i*345.1,1182.)
			var y=53.+fmod(i*412.52,192.)
			disc(x,y,1.4+.72*sin(i+t*1.71),Color(steam,till*.812))
	for i in range(3):
		var line=PackedVector2Array([Vector2(-2,401)])
		for j in range(58):
			var x=j*22.
			var y=202.+i*59.3+(50.-i*11.2)*sin(x*.013+i*8.)+sin(x*.031+j*.069+i)*13.+sin(x*.126)*6.3
			y+=38.*sin(x*.003-.57)
			line.append(Vector2(x,y))
		line.append(Vector2(1255,401))
		cut(line,[far,smoke,dim][i])
	for j in range(14):
		var x=121.+j*42.34
		var h=21.+fmod(j*29.123,58.)
		block(x,362.-h,36,h,dim)
		block(x-3.,360.-h,41.,3.,deep)
		for k in 3:block(x+6.+9.*k,372.-h,4.3,8.,steam if (j+k)%5==0 else smoke)
	# The signal tower, poplars, wire birds, and a floodlit county road.
	var u=Vector2(408,122)
	pen([u+Vector2(-23,204),u+Vector2(0,24),u+Vector2(25,204)],deep,4.)
	pen([u+Vector2(0.,-24),u+Vector2(0.,79)],deep,2.)
	for j in range(7):
		var c=u+Vector2(0,46+j*22)
		var a1=5.+2.5*j
		pen([c+Vector2(-a1,0),c+Vector2(a1,0),c+Vector2(-a1-2.,22)],deep,2.)
		pen([c+Vector2(-a1,0),c+Vector2(a1+2.,22)],deep,2.)
	block(392,153,33,6,deep)
	disc(408,98,3.,Color(steam,.71+.27*sin(t*2.61)))
	for j in 10:
		var v=Vector2(534.+j*15.+sin(t*.522+j)*8.,138.+cos(j*.557)*19.+j*1.5)
		var n=6.+3.23*sin(3.*t+j)
		pen([v+Vector2(-9,-n),v+Vector2(-4,-n*.8),v,v+Vector2(4,-n*.94),v+Vector2(9,-n*.9)],dim,1.63)

func river():
	block(0,371,1248,395,pond)
	var wave=Color(steam,.342)
	for j in range(56):
		var x=fposmod(j*453.71+t*(14.+fmod(j,7.)*2.),1336.)-61.
		var y=376.+fmod(j*127.135,345.)
		var u=12.+51.*(.5+.5*cos(j*4.2))
		pen([Vector2(x,y),Vector2(x+u*.51,y+1.),Vector2(x+u,y-.5)],wave if j%4 else Color(dim,.221),1.+fmod(j,3.)*.727)
	for j in range(27):
		var x=854.+sin(.712*t+j*21.)*(36.+j*.944)
		var y=378.+7.9*j
		var a=31.+21.*cos(j*.781+t*2.47)
		pen([Vector2(x-a,y),Vector2(x,y+1.425),Vector2(x+a,y-.2)],Color(steam,.73-.0216*j),1.+.073*j)
	# The near bank. The silhouette is a cut plate under the fish, not a HUD.
	cut([Vector2(-3,674),Vector2(159,732),Vector2(438,714),Vector2(538,701),Vector2(892,706),Vector2(962,676),Vector2(1168,641),Vector2(1254,635),Vector2(1254,768),Vector2(-3,768)],dim)
	for p in range(58):
		var x=fmod(181.*p,1251.)
		var lo=cos(x*.012)*19.+734.
		bulrush(x,lo,16.+fmod(p*31.7,48.),sin(p*11.)*13.,deep)
	for p in range(12):
		bulrush(18.+11.*p,719.-11.*sin(p*52.),97.+fmod(p*31.,118.),31.*cos(p*22.),deep)
	for x in [168.,197.,438.,463.,497.,932.,947.]:
		lily(x,639.+42.*sin(x*7.),.77+sin(x*3.)*.32)

func lily(x,y,s):
	draw_set_transform(Vector2(x,y),.084*sin(t*.47+x),Vector2(s,s*.414))
	disc(0,0,31.,dim)
	cut([Vector2(2,2),Vector2(18,36),Vector2(-12,36)],pond)
	pen([Vector2(0,0),Vector2(-19,-11)],smoke,1.4)
	draw_set_transform(Vector2.ZERO)
	if s<.89:
		var c=Vector2(x,y-8.)
		for d in [-1,1,0]:
			cut([c,c+Vector2(-10+d*4,-9),c+Vector2(d*19,-23+abs(d)*6),c+Vector2(10+d*5,-8)],ember if d else steam)

func bulrush(x,y,h,lean,col):
	var k=cos(1.3*t+x)*3.4
	var v=Vector2(x+lean+k,y-h)
	var c=Vector2(x+lean*.36,y-h*.57)
	pen([Vector2(x,y+2.),c,v],col,2.39)
	var direction=(v-c).normalized()
	if h>62.:
		pen([v+direction*19.,v],col,7.1)
		pen([v+direction*29.,v],col,1.86)
	var tip=v+Vector2(16,3.)
	var root_pt=Vector2(x,y)
	cut([root_pt,root_pt.lerp(tip,.48)+Vector2(6.5,0.),tip],col)

func tree(x,y,h):
	pen([Vector2(x,y),Vector2(x-1,y-h*.797)],deep,h*.032)
	for j in range(9):
		var v=Vector2(x-1,y-h*(.22+.084*j))
		var w=h*(.112-.0058*j)
		cut([v+Vector2(-w,0),v+Vector2(-w*.51,-h*.144),v+Vector2(w*.235,-h*.221),v+Vector2(w,h*.02),v+Vector2(w*.334,h*.06)],deep)

func banks():
	for j in range(6):tree(932+j*16.,381.,79.+fmod(j*41.,89.))
	for j in range(4):tree(29.+j*28.,364.,179.-j*12.)
	# Right-hand warm window and the lower arch. Glazed tiles are slightly
	# misaligned on the roof. Reflections break before they reach the bridge.
	block(994,370,257,23,deep)
	block(1024,259,196,119,dim)
	block(1035,275,163,94,deep)
	block(1114,297,37,79,ember)
	block(1122,304,20,68,dim)
	for i in [0,1,2]:
		var x=1048+i*58.
		if i==1:continue
		for j in range(4):
			block(x+j*10.,288.,7.,53.,steam)
		block(x,309.,42.,4.,dim)
		block(x,324.,42.,2.,dim)
	cut([Vector2(986,270),Vector2(1018,259),Vector2(1047,239),Vector2(1178,231),Vector2(1193,245),Vector2(1236,263),Vector2(1238,275),Vector2(1009,281)],deep)
	pen([Vector2(989,265),Vector2(1006,273),Vector2(1114,270),Vector2(1216,266),Vector2(1236,257)],deep,4.)
	for i in 19:pen([Vector2(1051+i*6.55,241-i*.33),Vector2(1018+i*10.6,271-i*.35)],dim,1.69)
	pen([Vector2(1020,210),Vector2(1038,232),Vector2(1176,226),Vector2(1204,206)],deep,6.3)
	block(1009,272,5,108,deep)
	pen([Vector2(1000,277),Vector2(1000,316)],deep)
	disc(1000,307,9.,ember)
	block(998,312,4,14,ember)
	for i in 11:
		var x=1031+i*17.
		block(x,394,6,19.+sin(t*.71+i)*11.,Color(ember,.379))
	# Lit bridge cut from two layers. The reflection is softer, never shiny.
	cut([Vector2(899,569),Vector2(975,502),Vector2(1008,483),Vector2(1036,473),Vector2(1079,469),Vector2(1114,476),Vector2(1267,509),Vector2(1267,644),Vector2(1157,643),Vector2(1147,553),Vector2(1118,526),Vector2(1098,511),Vector2(1066,503),Vector2(1039,506),Vector2(1003,524),Vector2(982,541),Vector2(944,591)],deep)
	pen([Vector2(911,540),Vector2(972,492),Vector2(1032,460),Vector2(1082,456),Vector2(1159,479),Vector2(1232,488)],dim,6.)
	for j in range(9):
		var x=948.+j*30.
		var y=455.+pow(abs((x-1068.0)*.006),1.73)*116.
		if x>1128:y-=26.
		block(x,y,5.,24.,deep)
	for j in range(4):
		var x=1153.+j*21.6
		block(x,541,11,32.,Color(steam,.682))
	for i in range(15):bulrush(1105.+9.*i,675.-24.*sin(i*52.),45.+fmod(i*37.,80.),-32.+14.*cos(i*22.),deep)
	if scenario and not got_there and inspection<=.0:
		for v in [Vector2(981,361),Vector2(1041,570)]:
			var a=.64+.34*sin(t*3.21+v.x)
			disc(v.x,v.y,10.+a*4.,Color(steam,.172))
			disc(v.x,v.y,4.49,Color(steam,a))
			arc(v.x,v.y,11.+a*7.2,-1.86,2.11,Color(steam,a*.81),1.9)

func minnow(p,dir,s,col,lines,wag,flash):
	draw_set_transform(p,.054*sin(t*3.11)*dir,Vector2(dir*s,s))
	# Tail composed of three swinging blades and a cut-out rib on each.
	var knot=Vector2(-35,0)
	var fin=sin(wag)*9.
	for d in [-1,1]:
		cut([knot+Vector2(6,-2*d),Vector2(-65,fin-30*d),Vector2(-78,fin-41*d),Vector2(-72,fin-20*d),Vector2(-64,fin-8*d),Vector2(-40,6*d)],col)
		pen([knot,Vector2(-55,fin*.62-13*d),Vector2(-69,fin-30*d)],lines,2.)
		pen([knot,Vector2(-61,fin-9*d)],lines,1.39)
	cut([Vector2(-24,-12),Vector2(-29,-34),Vector2(-6,-29),Vector2(16,-22),Vector2(25,-15)],col)
	cut([Vector2(-12,13),Vector2(-23,35),Vector2(-4,30),Vector2(12,18)],col)
	for j in 5:pen([Vector2(-21+6*j,-12),Vector2(-26+7*j,-29+j*2.)],lines,1.3)
	cut([Vector2(-41,0),Vector2(-23,-14),Vector2(-4,-21),Vector2(16,-21),Vector2(33,-14),Vector2(46,-3),Vector2(42,0),Vector2(46,3),Vector2(34,12),Vector2(18,19),Vector2(1,21),Vector2(-13,16)],col)
	arc(35,-1,19.4,1.882,4.332,lines,2.45)
	arc(35,-1,23.9,2.118,4.164,lines,1.6)
	for j in range(3):
		for k in range(4-j):
			var x=6.-9.4*k
			var y=-8.+8.5*j
			arc(x,y,5.46,-1.87,1.38,lines,1.67)
	disc(29,-6,6.,lines)
	disc(30,-6,3.14,col)
	disc(31,-7.4,1.58,steam)
	for j in range(5):disc(-26.+j*8.2,1.,1.92,lines)
	if flash>.037:disc(2,2,11.*flash,Color(steam,flash*.56))
	draw_set_transform(Vector2.ZERO)

func skiff(pos,tilt,v=1.):
	draw_set_transform(pos,tilt,Vector2.ONE*v)
	var bottom=Color("913728").lerp(Color("6bb3ae"),black)
	cut([Vector2(-48,-14),Vector2(44,-14),Vector2(24,11),Vector2(-23,11)],bottom)
	cut([Vector2(-48,-16),Vector2(13,-6),Vector2(-19,8)],steam)
	cut([Vector2(-16,6),Vector2(-6,-39),Vector2(25,-9)],Color("ffffce"))
	cut([Vector2(-6,-39),Vector2(0,-8),Vector2(-16,6)],Color("c5803b"))
	cut([Vector2(-16,8),Vector2(44,-15),Vector2(22,10)],ember)
	pen([Vector2(-47,-15),Vector2(-22,11),Vector2(23,11),Vector2(44,-15)],dim,2.18)
	pen([Vector2(11,-17),Vector2(10,-51)],dim,2.23)
	cut([Vector2(10,-55),Vector2(33,-51+3.*sin(6.*t)),Vector2(10,-43)],ember)
	pen([Vector2(-41,16),Vector2(21,16),Vector2(46,14)],Color(steam,.731),2.13)
	draw_set_transform(Vector2.ZERO)

func overprint():
	var f=inspection
	if f<.01:return
	block(0,0,1248,762,Color(Color("22171d"),.72*f))
	# Attendance carbon paper from the opposite side of the cloth.
	var red=Color("b44a36").lerp(Color("79978a"),black)
	var x=lerpf(-361.,1512.,approach)+98.*sin(approach*TAU)
	var sheet=Color(red,f*.752*(1.-black*.7))
	draw_set_transform(Vector2(-23.,59.+14.*sin(t*.81)),-.061,Vector2(1.03,.953))
	for i in range(9):
		var a=201.+i*48.12
		pen([Vector2(83,a),Vector2(1164.,a+6.1)],sheet,1.41)
		for j in range(6):
			var b=238.+151.*j+21.*sin(i*6.23+j*19.53)
			if (i+j)%3!=1:
				pen([Vector2(b,a-19+8.*cos(i*27.2+j)),Vector2(b+10,a-11),Vector2(b+42+12.*sin(i+j),a-39)],Color(red,f*(.458+.134*cos(i*3.+j*7.))),3.392)
	for i in range(7):pen([Vector2(191+i*151.,162),Vector2(185+i*151.,577)],sheet,1.73)
	ink("寝 室 纪 律 检 查 记 录",Vector2(631,124),46,Color(red,f),narrow)
	ink("事由",Vector2(133,216),23,sheet)
	ink("不睡",Vector2(134,264),25,sheet)
	ink("不睡",Vector2(132,312),25,sheet)
	ink("不睡",Vector2(131,360),25,sheet)
	ink("不睡",Vector2(134,408),25,sheet)
	ink("不睡",Vector2(130,456),25,sheet)
	ink("不睡",Vector2(134,504),25,sheet)
	ink("不睡",Vector2(132,552),25,sheet)
	draw_set_transform(Vector2.ZERO)
	var y=375.+sin(approach*TAU*1.5)*95.
	for i in range(6):
		disc(x,y,214.-21.*i,Color(steam,.061*f))
	# The real woman is checking rooms. The child sees her shadow bend,
	# count the bunks, and bring the ring of keys up to the curtain.
	var a=Vector2(x-21,y-73.+sin(approach*PI)*54.)
	var size_k=.81+1.27*sin(approach*PI)
	var tilt=.082+.099*sin(approach*PI)
	draw_set_transform(a,tilt,Vector2.ONE*size_k)
	var c=Color("111a24")
	c.a=f*.956
	cut([Vector2(-36,21),Vector2(-16,28),Vector2(26,29),Vector2(36,41),Vector2(44,54),Vector2(76,69),Vector2(88,83),Vector2(98,128),Vector2(89,185),Vector2(104,218),Vector2(85,245),Vector2(96,353),Vector2(112,545),Vector2(-151,553),Vector2(-142,321),Vector2(-132,245),Vector2(-127,183),Vector2(-124,113),Vector2(-110,81),Vector2(-102,74),Vector2(-64,55),Vector2(-44,46)],c)
	pen([Vector2(-36,19),Vector2(-38,41),Vector2(36,67)],c,7.3)
	var skin=Color("131b22",f*.986)
	var head=PackedVector2Array([
		Vector2(-24,49),Vector2(-28,17),Vector2(-42,10),Vector2(-48,-1),
		Vector2(-57,-16),Vector2(-59,-39),Vector2(-51,-62),Vector2(-42,-72),
		Vector2(-21,-78),Vector2(3,-80),Vector2(19,-77),Vector2(30,-72),Vector2(43,-61),
		Vector2(50,-45),Vector2(50,-33),Vector2(47,-25),Vector2(57,-10),Vector2(57,-6),
		Vector2(50,-5),Vector2(49,-2),Vector2(51,2),Vector2(46,4),Vector2(48,7),
		Vector2(45,10),Vector2(43,17),Vector2(38,19),Vector2(23,19),Vector2(17,29),
		Vector2(18,45)])
	cut(head,skin)
	disc(-57,-16,21.,skin)
	disc(-62,-12,16.,skin)
	pen([Vector2(-49.,-8.),Vector2(-55.,3.),Vector2(-68.,9.)],skin,2.13)
	pen([Vector2(-26.,-72.),Vector2(12.,-79.),Vector2(29.,-68.),Vector2(49.,-64.),Vector2(57.,-59.)],skin,2.83)
	for j in 3:
		arc(-14.+j*2.81,-31.,48.+j*1.2,3.251,5.063,skin,1.)
	pen([Vector2(11,-27),Vector2(44,-27),Vector2(58,-28),Vector2(54,-16),Vector2(43,-14)],skin,2.9)
	pen([Vector2(31,-24),Vector2(47,-22),Vector2(55,-23)],skin,1.48)
	# A raised wrist and the stamped metal keys on their long cord.
	pen([Vector2(64,203),Vector2(115,154),Vector2(145,78)],c,36.)
	pen([Vector2(144,89),Vector2(151,70),Vector2(163,56),Vector2(170,45)],skin,16.)
	pen([Vector2(148,77),Vector2(151,53),Vector2(160,46)],skin,9.)
	for j in 3:
		pen([Vector2(156,67+j*3),Vector2(170+j*4,51+j*4),Vector2(163+j*6,37+j*6)],skin,7.2)
	arc(175,44,15.,-PI,PI,c,3.6)
	var sway=sin(t*3.65)*11.
	for j in 3:
		var q=Vector2(169+8*j,57)
		var tip=q+Vector2(sway+10.*(j-1),33.+fmod(17.*j,36.))
		pen([q,tip],c,2.)
		arc(tip.x,tip.y,5.,0,TAU,c,3.4)
		pen([tip+Vector2(0,6),tip+Vector2(0,23),tip+Vector2(6,23)],c,4.76)
		block(tip.x,tip.y+14.,6.,3.,c)
	draw_set_transform(Vector2.ZERO)
	if black<.31:ink("周    远",Vector2(619,408),84,Color(steam,.741*f))
	else:
		for j in 3: minnow(Vector2(421+j*189,393+32.*sin(j*3.+t*2.)),1.,.637+.214*j,JADE,deep,t*3.+j,.73)

func _draw():
	sky()
	river()
	banks()
	if not scenario:
		skiff(Vector2(787,487+sin(t*2.)*2.),cos(t*2.3)*.06)
		minnow(Vector2(564.+sin(t*.614)*24.,557.+cos(t)*14.),1.,.916,ember,steam,t*3.,0.)
		if port!="":
			minnow(Vector2(701.+sin(t*.724)*33.,634.+cos(t*.87)*12.),-1.,.742,dim,steam,t*3.9,.31)
		ink("下  雨  的  晚  上",Vector2(467,452),44,deep)
		ink(("周赵远满" if chalk else "筷子")+"   ·   高三（三）班",Vector2(458,499),20,dim)
	else:
		for ring in waves:
			var f=ring[1]
			draw_set_transform(ring[0],.033,Vector2(1.,.591))
			arc(0,0,18.+96.*f,-1.3,3.56,Color(steam,(1.-f)*.733),3.-f)
			arc(0,0,6.+76.*f,-2.14,1.46,Color(dim,(1.-f)*.453),1.4)
			draw_set_transform(Vector2.ZERO)
		if ally>.02:
			var p=Vector2(fish.x-76.,fish.y+68.*sin(t*.63)+32.)
			p=p.lerp(Vector2(791,565+48.*sin(t)),.24)
			p.x=clampf(p.x,79.,1110.)
			p.y=clampf(p.y,326.,671.)
			minnow(p,1.,.756*ally,Color("317e72") if not awake else dim,steam,t*3.71,.72)
		minnow(fish,heading,1.+dip*.116,ember,steam,t*5.+dip*1.8,dip)
		skiff(boat+Vector2(.0,2.631*sin(t*3.13)),drift+cos(t*2.5)*.044)
		overprint()
		if got_there:
			var text="过 桥" if to_port=="bridge" else "到 家"
			ink(text,Vector2(624.,464.),48,deep)
