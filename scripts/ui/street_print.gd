extends RefCounted
# Detail for the reverse of the monthly pass. Two-colour relief print:
# a row of shops, power lines, the school and a late bus on the edge of town.
const PRINT=Color("33645c")
const RUST=Color("b1472b")
const CREAM=Color("ecdfbb")
const GRAPH=Color("555948")

func line(u,pts,c,w=1.):
	u.draw_polyline(PackedVector2Array(pts),c,w,true)

func slab(u,pos,w,h,c):
	u.draw_rect(Rect2(pos,Vector2(w,h)),c)

func circle(u,p,r,c,stroke=0.):
	u.draw_circle(p,r,c,stroke==0.,stroke if stroke>0. else -1.,true)

func flat(u,pts,c):
	u.draw_colored_polygon(PackedVector2Array(pts),c)

func bus(u,org,s,c):
	var white=CREAM
	slab(u,org+Vector2(-42,-9)*s,84*s,23*s,c)
	slab(u,org+Vector2(-39,-12)*s,77*s,7*s,c)
	slab(u,org+Vector2(-21,-15)*s,27*s,3.5*s,c)
	for j in 6:
		var d=org+Vector2(-39+j*11,-7)*s
		slab(u,d,9.*s,9.*s,white)
	slab(u,org+Vector2(29,-7)*s,10*s,11*s,white)
	for j in [-1,1]:
		var p=org+Vector2(27*j,14)*s
		circle(u,p,s*6.3,CREAM)
		circle(u,p,s*5.2,c)
		circle(u,p,s*2.6,white)
		slab(u,org+Vector2((-41 if j<0 else 37),8)*s,4.*s,3*s,white)
	slab(u,org+Vector2(-41,6)*s,66*s,s,white)
	slab(u,org+Vector2(7,-8)*s,2*s,20*s,white)
	slab(u,org+Vector2(15,-8)*s,2*s,20*s,white)

func cottonwood(u,p,h,c,k):
	var x=.079*float(k%3-1)
	var tip=p+Vector2(h*x,-h)
	line(u,[p,tip],c,1.87)
	for j in range(11):
		var s=j/12.
		var o=p.lerp(tip,s)
		var dx=h*(.066+.032*sin(j*4.+k))*(1.-s)
		var b=o+Vector2(-dx,-h*.03)
		var e=o+Vector2(dx,-h*.031)
		flat(u,[b,tip.lerp(o,.69),e,o],c)

func ridge(u):
	var c=Color(PRINT,.211)
	var paper=Color("e8daba")
	circle(u,Vector2(822,306),47,Color(RUST,.516))
	for j in range(4):
		var x=764+j*17.
		var y=316+j*6.
		line(u,[Vector2(x,y),Vector2(x+64.-4*j,y+.9)],paper,2.)
	for n in range(2):
		var pts=[Vector2(46,358)]
		for i in 82:
			var x=46.+11.07*i
			var y=318.+16.*n+sin(i*.29)*12.+sin(i*.126+n*7.)*20.+sin(i*1.118+n)*3.7+sin(i*4.9)*2.64
			pts.append(Vector2(x,clampf(y,266.,354.)))
		pts.append(Vector2(945.,358))
		flat(u,pts,c)
	var road=Color(PRINT,.537)
	var deep=Color("335b52")
	for j in range(48):
		var x=48+fmod(j*77.154,884.)
		var h=4.+fmod(j*33.31,19.)
		slab(u,Vector2(x,351.-h),16.+fmod(j*6.,16.),h,road)
		slab(u,Vector2(x-1.,351.-h),27.,1.76,road)
	for x in [127.,168.,202.,751.,796.,856.]:
		var h=61.+10.*sin(x*.53)
		cottonwood(u,Vector2(x,361.),h,deep,int(x))
	# A late-nineties housing block with inhabited balconies.
	for j in range(2):
		var p=Vector2(310.+j*79,306.-j*9.)
		slab(u,p,67.,53.+j*10.,road)
		slab(u,p+Vector2(-3,-4),73.,5.,deep)
		slab(u,p+Vector2(7,-8),19.,6.,road)
		for i in 4:
			for k in 6:
				var v=p+Vector2(4+k*10.,5.+i*12.)
				slab(u,v,6.2,6.,Color(CREAM,.8))
				if posmod(j*7+k*3+i,4)==1:slab(u,v+Vector2(-2.,4.),10.,3.,road)
	# North block, clock, eaves and the small red flag.
	var p=Vector2(638,301)
	slab(u,p+Vector2(-86.,4.),165,58,CREAM)
	for s in [-1,1]:
		var a=p+Vector2(-83. if s<0 else 14.,6.)
		slab(u,a,67.,49.,deep)
		for j in range(3):
			for i in range(6):slab(u,a+Vector2(3+i*10.51,3.+j*15.),7.62,9.2,CREAM)
			slab(u,a+Vector2(-2,13+j*15.),70.,1.6,CREAM)
		slab(u,a+Vector2(-5,-3),76.,3.,deep)
	slab(u,p+Vector2(-19,-5),35.,62.,deep)
	slab(u,p+Vector2(-21,-8),39.,3.,deep)
	circle(u,p+Vector2(-2,6),9.,CREAM)
	line(u,[p+Vector2(-2,0),p+Vector2(-2,6),p+Vector2(3,9)],deep,1.66)
	for i in 3:slab(u,p+Vector2(-13+i*9.,25.),5.,32.,CREAM)
	line(u,[p+Vector2(-1.,-9.),p+Vector2(-1.,-48.)],deep,1.89)
	flat(u,[p+Vector2(-.5,-47),p+Vector2(19,-43),p+Vector2(31,-45),p+Vector2(29,-30),p+Vector2(12,-29),p+Vector2(-1,-33)],RUST)
	# Two sagging service wires. The middle stays clear of station lettering.
	for x in [82,254]:
		var h=264 if x==82 else 292
		line(u,[Vector2(x+3.,360.),Vector2(x,h)],deep,3.1)
		line(u,[Vector2(x-11,h+5.),Vector2(x+12.,h+5.)],deep,2.5)
	for j in range(2):
		var points=[]
		for i in 39:
			var a=i/38.
			points.append(Vector2(82.+172.*a,266.+28.*a+3.4*j+sin(a*PI)*16.8))
		line(u,points,deep,.97)
	for k in range(8):
		var at=Vector2(465.+12.*k,284.+sin(k*.822)*15.+cos(4.1*k)*6.)
		line(u,[at-Vector2(5,2.8),at-Vector2(2,1.8),at,at+Vector2(1.7,-3.),at+Vector2(4.8,-4.1)],deep,1.63)
	slab(u,Vector2(46,356),893.,4.65,CREAM)
	slab(u,Vector2(47,360),894.,1.3,deep)
	slab(u,Vector2(47,366),893.,.8,road)
	bus(u,Vector2(478,341),1.02,RUST)
	for x in [90.,258.,845.]:
		mark(u,Vector2(x,357),deep)

func mark(u,p,c):
	slab(u,p+Vector2(-1.,-31),2.51,31.,c)
	circle(u,p+Vector2(0,-32.),7.21,c)
	slab(u,p+Vector2(-4.13,-32.91),8.8,2.4,CREAM)

func tandem(u,p,s,c):
	var l=p+Vector2(-32,0)*s
	var r=p+Vector2(32,0)*s
	for center in [l,r]:
		circle(u,center,21.*s,c,2.11)
		circle(u,center,18.*s,c,.86)
		circle(u,center,2.*s,c)
		for j in range(7):line(u,[center,center+Vector2.from_angle(j*TAU/7.)*17.*s],Color(c,.477),.78)
	var a=p+Vector2(-11,-27)*s
	var b=p+Vector2(0,3)*s
	var h=p+Vector2(19,-31)*s
	line(u,[l,a,b,l],c,2.23)
	line(u,[b,h,r],c,2.21)
	line(u,[a+Vector2(2,5)*s,h+Vector2(2,6)*s],c,1.92)
	line(u,[h,h+Vector2(-3,-10)*s,h+Vector2(9,-12)*s],c,2.5)
	line(u,[l+Vector2(-18,-23)*s,l+Vector2(13,-23)*s],c,2.41)
	line(u,[l,l+Vector2(8,-23)*s],c,1.62)
	line(u,[a+Vector2(-9,-2)*s,a+Vector2(3,-2)*s],c,4.1)
	circle(u,b,6.8*s,c,1.62)

func fish(u,p,s,col):
	var pts=[]
	for k in 29:
		var a=k*TAU/28.
		pts.append(p+Vector2(19*s*cos(a),8*s*sin(a)))
	line(u,pts,col,1.8)
	line(u,[p+Vector2(-17,-1)*s,p+Vector2(-31,-12)*s,p+Vector2(-27,0)*s,p+Vector2(-31,13)*s,p+Vector2(-17,2)*s],col,1.97)
	circle(u,p+Vector2(10,-1)*s,1.871*s,col)
	line(u,[p+Vector2(4,-7)*s,p+Vector2(1,0)*s,p+Vector2(4,8)*s],col,1.624)

# A pen-and-ink key rather than pictograms. Irregular tops follow the rough
# positions of the two groups of plane trees in the quadrangle.
func crown(u,p,r,i):
	var pts=[]
	for n in 51:
		var a=n*TAU/50.
		var radius=r*(.872+.073*sin(a*5.+i)+.091*cos(a*8.-i*.91)+.046*sin(a*14.+i*2.))
		pts.append(p+Vector2.from_angle(a)*radius)
	flat(u,pts,Color(PRINT,.149))
	line(u,pts,Color(PRINT,.701),1.35)
	for j in 5:
		var a=j*TAU/5.+i*1.53
		var b=p+Vector2.from_angle(a)*r*.398
		var x=p.lerp(b,1.61)
		line(u,[p,b,x+Vector2.from_angle(a+.56)*3.1],Color(PRINT,.531),1.29)
		line(u,[b,b+Vector2.from_angle(a-1.23)*r*.27],Color(PRINT,.51),1.16)
	circle(u,p,2.1,PRINT)

func grounds(u):
	var shade=Color(PRINT,.827)
	var low=Color(PRINT,.211)
	var pen=Color("285475",.83)
	for j in 6:
		crown(u,Vector2([328,391,462,628,694,753][j],463+sin(3.74*j)*9.),27.+sin(1.27*j)*5.,j)
	# Reading room. Paperbacks leaning at either end.
	for j in 3:
		var x=104.+j*.71
		var y=217.+j*43.
		slab(u,Vector2(x-3,y),42,2.82,shade)
		for k in 5:
			var h=16.+fmod(k*9.1+j*7.,12.)
			var at=Vector2(x+k*6.8,y-1.)
			var top=at+Vector2(6.8 if k>=3 else 0.,-h)
			line(u,[at,top],shade if k%3 else low,4.28)
			line(u,[top+Vector2(-2.,4.2),top+Vector2(1.98,4.2)],CREAM,1.28)
	for j in range(2):
		var p=Vector2(320.+j*26,224.)
		slab(u,p,22.,64.,low)
		line(u,[p+Vector2(1,2),p,p+Vector2(0,63.),p+Vector2(21.,63.)],shade,1.35)
		for n in 3:line(u,[p+Vector2(4,12+19*n),p+Vector2(17,12+19*n)],shade,1.45)
	# A desk microphone on a repurposed reading lamp stand and its cord.
	var mic=Vector2(430,226)
	line(u,[mic+Vector2(-9,-6),mic+Vector2(-9,7),mic+Vector2(-6,12),mic+Vector2(-2,14),mic+Vector2(4,13),mic+Vector2(10,9),mic+Vector2(10,-6)],shade,2.19)
	line(u,[mic-Vector2(0,9),mic+Vector2(0,6)],shade,12.)
	for j in 3:line(u,[mic+Vector2(-6,-6+j*4),mic+Vector2(1,-6+j*4)],CREAM,1.)
	line(u,[mic+Vector2(0,14),mic+Vector2(-2,34)],shade,3.18)
	line(u,[mic+Vector2(-14,35),mic+Vector2(9,35)],shade,3.8)
	line(u,[mic+Vector2(0,23),Vector2(443,246),Vector2(450,254),Vector2(447,268),Vector2(425,277),Vector2(421,285),Vector2(431,292),Vector2(457,293)],shade,1.43)
	var box=Vector2(629,220)
	slab(u,box,51,66,shade)
	slab(u,box+Vector2(3,3),45,60,Color("d1d8be"))
	for j in 4:
		var p=box+Vector2(9.+j*11.,14)
		circle(u,p-Vector2(0.,5.),2.46,shade)
		slab(u,p,1.9,40,shade)
		slab(u,p+Vector2(-3.65,[17,3,11,26][j]),8.5,6.6,RUST if j==1 else shade)
	# A test strip, two prints hung from the wire. The third square is blank.
	var p=Vector2(727.,184.)
	line(u,[p,p+Vector2(52,8),p+Vector2(80,4)],shade,1.96)
	for j in 2:
		var n=p+Vector2(9+j*36,8.+j*2)
		var v=Vector2(27.,0.).rotated(.168-j*.259)
		var h=v.orthogonal()*-1.15
		flat(u,[n,n+v,n+v+h,n+h],shade)
		flat(u,[n+v*.1+h*.68,n+v*.46+h*.29,n+v*.6+h*.53,n+v*.74+h*.42,n+v*.9+h*.68],CREAM)
		circle(u,n+v*.7+h*.25,2.41,CREAM)
		line(u,[n+v*.4-h*.186,n+v*.4+h*.126],RUST,3.97)
	slab(u,Vector2(955,194),33,95,shade)
	for j in 10:
		for x in [956.,983.]:slab(u,Vector2(x,198+9.*j),3.51,5,CREAM)
	for j in 3:slab(u,Vector2(962.,197+j*31.),19.,27.,Color("afc4ad"))
	# Just beyond the flood line, a scribbled umbrella and the table.
	var o=Vector2(128,498)
	for j in range(4):
		var a=o+Vector2(-20+14*j,-28.+sin(j*11.)*3.)
		line(u,[a,a+Vector2(-4,7)],pen,1.71)
	u.draw_arc(o,26,PI+.28,TAU+.18,26,pen,2.78,true)
	for j in 3:
		var v=o+Vector2(-24+j*16,-6+j*3.9)
		line(u,[v,v+Vector2(8,-4),v+Vector2(16,3.9)],pen,1.81)
	line(u,[o+Vector2(4,-30),o,o+Vector2(-6,32),o+Vector2(-10,37),o+Vector2(-15,34),o+Vector2(-17,29)],pen,2.01)
	for t in [-1.,1.]:
		line(u,[o+Vector2(4,-26),o+Vector2(6*t,-20),o+Vector2(8*t,-10),o+Vector2(8*t,-5)],pen,1.451)
	var a=Vector2(911,489)
	var b=a+Vector2(57,0)
	var v=Vector2(17,32)
	flat(u,[a,b,b+v,a+v],shade)
	line(u,[a+v*.5,b+v*.5],CREAM,1.758)
	var net=a.lerp(b,.5)
	line(u,[net,net+v],CREAM,3.31)
	line(u,[net+Vector2(0,-7),net+v-Vector2(0,7),net+v],pen,1.9)
	for j in [a+v,b+v,b]:
		line(u,[j,j+Vector2(0,25)],shade,3.28)
	circle(u,a+Vector2(46,-7),4.7,RUST)
	for j in 8:circle(u,a+Vector2(3.+j*5.,-6.-sin(j*.38)*14.),.97,pen)
	# Wet footprints peter out before the gate.
	for j in 7:
		var z=Vector2(328.+j*15.,601.-j*10.+(j%2)*11.+cos(j*1.1)*2.4)
		var step=Vector2.from_angle(-.49-.11*j)*4.7
		line(u,[z,z+step],Color(pen,.75-j*.062),4.2)
		circle(u,z-step*.861,1.6,Color(pen,.73-j*.06))
