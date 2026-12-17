extends RefCounted
# Each little flipbook is drawn in blue pen on a 370 × 144 margin.
# No bitmap sheets. The red stroke marks the part the player can move.
var I=Color("334f6b")
var L=Color("47637aba")
var R=Color("984e40")
var P=Color("7e745a95")
var T=Color("4c6a64")
var u
var at
var t=.0
var lean=.0

func line(v,c=I,w=2.46):
	var pts=PackedVector2Array()
	for j in range(0,v.size(),2):
		var p=Vector2(v[j],v[j+1])
		if not pts.is_empty():
			var a=pts[-1]
			var n=ceili(p.distance_to(a)/22.)
			for l in range(1,n):
				var q=a.lerp(p,float(l)/n)
				pts.append(q+Vector2(sin(.372*q.y),sin(.397*q.x))*.78)
		pts.append(p)
	if pts.size()>1:u.draw_polyline(pts,c,w,true)

func ring(x,y,a,b,c=I,w=2.37):
	var pts=PackedVector2Array()
	for j in 25:
		var k=j*TAU/24.
		pts.append(Vector2(x,y)+Vector2(a*cos(k),b*sin(k+.038))*(1.+.024*sin(k*3.+x)))
	u.draw_polyline(pts,c,w,true)

func arc(x,y,r,start,end,c=L,w=1.75):
	u.draw_arc(Vector2(x,y),r,start,end,22,c,w,true)

func flap(x,y,c=I):
	line([x-21,y-11,x-9,y-8,x,y,x+7,y-10,x+21,y-15,x+10,y-4,x+3,y+8,x,y+4,x-4,y+9,x-12,y-4,x-21,y-11],c,1.94)

func fish(x,y,c=I):
	line([x-30,y,x-15,y-10,x-1,y-11,x+8,y-8,x+22,y,x+34,y-9,x+32,y+10,x+20,y+2,x+7,y+9,x-9,y+10,x-23,y+5,x-30,y],c)
	ring(x-18,y-2,1.,1.,c)
	line([x-11,y-9,x-6,y-1,x-10,y+8],c,1.77)

func desk(x,y,w=74.):
	line([x,y,x+w,y-2,x+w+5,y+16,x+5,y+18,x,y])
	for i in [8,w]:line([x+i,y+18,x+i+1,y+48],I,3.)
	line([x+10,y+37,x+w,y+36],L,1.8)

func house(x,y,c=I):
	line([x,y+20,x+28,y-1,x+65,y+22,x+54,y+21,x+55,y+49,x+10,y+48,x+9,y+18,x,y+20],c)
	line([x+18,y+48,x+18,y+27,x+31,y+28,x+31,y+49],c,2.)
	line([x+40,y+29,x+48,y+28,x+48,y+37,x+40,y+36,x+40,y+27],c,1.65)
	line([x+6,y+21,x+56,y+21],L,1.68)

func chair(x,y,c=I):
	line([x,y,x+29,y-3,x+31,y+9,x+1,y+11,x,y,x+4,y+62],c)
	line([x+29,y+6,x+32,y+29,x+47,y+39,x+48,y+70],c)
	line([x+2,y+32,x+31,y+29,x+47,y+39,x+15,y+42,x+3,y+32,x+15,y+42,x+16,y+71],c)
	line([x+29,y+32,x+31,y+59],L,2.)

func wheel(x,y,r,c=I):
	ring(x,y,r,r,c)
	ring(x-.7,y+1.,r-3.,r-3.,L,1.)
	for j in 4:
		var a=Vector2.from_angle(.19+j*PI/4.+lean*.19)*(r-3)
		line([x+a.x,y+a.y,x-a.x,y-a.y],L,1.05)

func bicycle():
	wheel(101,96,34.)
	wheel(245,95,34.)
	line([101,96,134,44,169,93,100,96,135,44,222,41,168,94,224,44,245,95],I,3.23)
	line([222,44,215,29,211,21,231,19,230,26,216,27],I,3.)
	line([137,49,131,36,120,35,117,30,149,31,130,36])
	line([74,52,138,51,101,96,89,54],R,2.61)
	ring(169,94,9,9)
	line([163,85,173,104,188,103],I,2.7)
	for j in 3:line([36-j*10,83+11*j,60-j*10,82+10*j],L,2.)
	line([190,33,185,23,184,13,192,9,211,9,213,16,215,31,208,34,190,33],T,1.95)

func clock(x,y,r,a):
	ring(x,y,r,r,I,2.8)
	ring(x,y,r-5,r-4,L,1.22)
	for k in 12:
		var v=Vector2.from_angle(k*PI/6.)
		var p=v*(r-9.)
		var q=v*(r-(15 if k%3==0 else 12))
		line([x+p.x,y+p.y,x+q.x,y+q.y],I,2.)
	line([x+sin(a)*(r-13),y-cos(a)*(r-13),x,y,x-(r-16.)*.72,y+4],R,3.)
	ring(x,y,1.8,1.8,I,2.7)

func box(x,y,w,h,c=I,b=2.2):
	line([x,y,x+w-2,y-.6,x+w,y+h,x+1,y+h+1,x-.5,y-1],c,b)

func pen(x,y):
	line([x,y,x+7,y-15,x+73,y-61,x+82,y-49,x+16,y-6,x,y],I,2.)
	line([x+8,y-14,x+14,y-7,x+13,y-12,x+9,y-14],R,2.6)
	line([x+64,y-54,x+73,y-44,x+79,y-48,x+70,y-58],L,2.59)

func rings(x,y):
	for n in [1,2,3]:arc(x,y,n*9.+lean,-.91,.78,R,2.1)

func keyboard():
	line([34,55,312,42,334,111,47,128,34,55])
	for i in 15:
		var xx=36+i*19.71
		var y=55-.87*i
		if i>0:line([xx,y,xx+14.+i*.5,y+72.-.2*i],I,1.61)
		if i%7 in [1,2,4,5,6]:
			line([xx,y,xx+8,y+34],I,7.)
	var key=int(t*2.)%7
	var x=65+key*39.
	line([x,104-key*2,x+7,111-key*2,x+15,98-key*2],R,3.2)
	for n in 3:
		var xx=106+n*65
		var yy=28+7*sin(t*1.85+n*1.72)
		ring(xx,yy,6,4,R,3.6)
		line([xx+5,yy-1,xx+5,yy-20,xx+16,yy-14],R)

func catwalk():
	line([17,110,95,111,101,61,112,59,112,110,217,110,216,90,258,89,259,110,349,108],I,3.)
	for x in range(30,340,25):line([x,109,x-3,131],L,1.4)
	for j in 14:
		var a=j/13.
		line([62+115*a,95-76*sin(a*PI),67+115*a,95-76*sin((a+.044)*PI)],L,1.6)
	var z=fposmod(t*.32,1.)
	var x=62+115*z
	var y=90-76*sin(z*PI)
	ring(x,y-12,5,5,I,3.)
	line([x-10,y-3,x,y,x+7,y-8,x,y,x-2,y+9,x-12,y+12,x-16,y+6],I)
	line([x-2,y+9,x+7,y+8,x+11,y+18],I)
	box(218,56,28,29,R)
	line([224,55,226,50,235,50,237,54,241,63,218,66],R,2.36)
	flap(301,36,T)

func umbrella(x,y,s):
	var width=102.*s
	var p=Vector2(x,y)
	var pts=PackedVector2Array()
	for j in 44:
		var a=-1.+j/21.5
		pts.append(p+Vector2(a*width,-62.*s*sqrt(maxf(.0,1.-a*a))))
	for side in [-1.,1.]:
		var dx=side*width
		line([x,y-61*s,x+.23*dx,y-54*s,x+.45*dx,y-36*s,x+.52*dx,y-16*s,x+.54*dx,y],R,2.14)
		for i in 6:
			var left=x+(i+1.74)*.086*dx
			line([left,y-12*s,left+4.,y-13*s],R,1.13)
	u.draw_polyline(pts,R,3.04,true)
	for j in 4:
		var k=x+width*(j*.5-.75)
		line([k-width*.25,y,k-width*.14,y-6*s,k,y-7*s,k+width*.16,y-5*s,k+width*.25,y],R,2.11)
	line([x,y-60*s,x,y-68*s],I)
	line([x,y-5*s,x,y+54*s,x-3*s,y+61*s,x-14*s,y+62*s,x-18*s,y+58*s,x-18*s,y+52*s],I)
	for j in 7:
		var i=j-3.
		var dx=i*s*26.
		var dy=s*(7.+fmod(71.*(j+1)+t*41.,43.))
		if j!=3:line([x+dx,y+dy,x+dx-2.8,y+dy+8.5*s],L,1.77)

func crimp(x,y,r):
	var pts=PackedVector2Array()
	for i in 61:
		var a=TAU*i/60.
		var s=r*(1. if i%3 else .892)
		pts.append(Vector2(x+s*cos(a),y+s*.57*sin(a)))
	u.draw_polyline(pts,I,2.09,true)
	ring(x,y,r*.759,r*.39,P,1.47)
	for i in 5:
		var a=TAU*i/5.
		line([x,y,x+cos(a-.48)*r*.29,y+sin(a-.48)*r*.143,x+cos(a)*r*.55,y+sin(a)*r*.288,x+cos(a+.48)*r*.277,y+sin(a+.48)*r*.149,x,y],R,1.632)
	for i in 11:
		var angle=PI*i/10.
		var left=x+r*cos(angle)
		var start=y+.565*r*sin(angle)
		line([left,start,left-.37,start+r*.417],L,1.523)
	var edge=PackedVector2Array()
	for i in 19:edge.append(Vector2(x+cos(PI*i/18.)*r,y+.416*r+.587*r*sin(PI*i/18.)))
	u.draw_polyline(edge,I,2.21,true)

func proof(id):
	if id=="oneinch":
		line([22,42,156,35,166,43,172,105,27,113,23,42],I,3.62)
		line([40,38,44,27,76,26,76,38,88,36,96,18,119,17,129,35],I)
		ring(107,72,32,32,I,3.)
		ring(105,73,26,25,T)
		line([34,58,64,56],R,6.)
		line([114,49,123,54,124,60],L)
		line([89,110,65,145,89,110,93,144,89,110,146,145],I,3.31)
	if id=="silver":
		line([18,42,151,36,182,118,40,128,18,42],I,3.72)
		line([27,50,145,41,169,110,45,120,27,50],P,2.)
		var z=4.*lean
		line([49+z,57,102+z,51,126+z,99,65+z,111,49+z,57],T)
		ring(87+z,78,12,16,I)
		line([54,38,37,9,48,1,82,32],R,3.)
		line([31,72,42,65,51,68,62,64,75,65],L)
	if id=="inframe":
		line([1,23,78,34,182,38,341,20],I,2.87)
		line([36,34,138,39,132,135,29,127,36,34],P,3.)
		for i in 2:
			var x=54+59*i
			line([x,15,x-2,50,x+5,50,x+9,15,x,15],T,3.74)
		for i in 3:line([53.,64.+18*i,106.,66.+18*i],I)
	var a=219.+lean*2.4
	var b=a+74.
	ring(a,93,35,44,I,3.24)
	ring(b,101,32,36,I,2.9)
	line([a-18,107,a-11,103,a+1,110,a+17,102,a+20,107,a+7,119,a,111,a-11,119,a-18,107],L)
	line([a,112,a+3,130],R,5.)
	for i in [-1,1]:
		ring(a+i*16,85,2,1,I,3.)
		ring(b+i*13,97,1,2,I,3.)
	line([b,64,b+4,46,b+16,35],T)
	for i in 8:
		var p=Vector2.from_angle(i*PI/4.)
		line([b+17+5*p.x,35+5*p.y,b+17+16*p.x,35+16*p.y],R,4.)
	ring(b+17,35,5,5,I,6.)

func bakery(id):
	if id=="hotiron":
		line([26,139,29,12,315,6,323,137,20,140],I)
		line([50,25,273,15,278,124,50,127,49,25],L,3.4)
		for j in 2:
			var k=44+j*53
			line([58,k-17,269,k-21],R,2.27)
			var slide=(1.+lean)*8*(1-j)
			for i in 4:crimp(84+i*53+slide*.38,k+slide,18.)
			line([48,k+18+slide,277,k+15+slide,267,k+23+slide,39,k+25+slide,48,k+18+slide],I)
			line([132,k+25+slide,130,k+31+slide,176,k+30+slide,179,k+23+slide],I)
			ring(296,k,10.,10.,I)
			line([296,k,301,k-8.5],R,2.47)
		for j in 4:line([336+j*7,69,340+j*7,81,334+j*7,93,341+j*7,107],P,1.46)
	elif id=="bowtie":
		line([76,59,181,6,323,42,202,105,76,59],I,3.03)
		line([76,57,79,99,199,139,201,101,324,43,320,89,201,139],I)
		line([82,64,99,91,117,82,159,126,199,106],P)
		line([212,102,256,111,274,80,284,86,318,53],L)
		line([129,35,263,72,262,112],R,3.6)
		line([259,25,136,80,136,118],R,3.21)
		var up=lean*3.
		line([195,52,160,42,144,28+up,154,20+up,176,29,193,51,224,23,246,18-up,255,27-up,239,39,193,53,186,57],R,2.891)
		line([167,84,193,52,226,61,256,59,279,74+up],R,2.87)
		for n in range(4):line([41+n*8,35+n*14,52+n*7,37+n*14],P,1.27)
	else:
		var gap=20.+12.*lean
		for side in [-1.,1.]:
			var x=183+side*gap
			var p=PackedVector2Array()
			for j in 25:
				var a=PI*j/24.
				p.append(Vector2(x+side*sin(a)*86.,65.+cos(a)*49.))
			u.draw_polyline(p,I,3.,true)
			for j in 6:
				var y=16+j*16
				line([x,y,x+side*(5.-j%3*4.),y+7,x,y+17],I)
				line([x+side*(11+j),y,x+side*8,y+14],R,1.91)
			line([x,113,x,135,x+27*side,132,x+62*side,115,x+86*side,84,x+86*side,66],L,2.828)
			for j in 5:
				var b=x+side*(17+j*7)
				ring(b,38+j*11,3+j,2+j,P,1.239)
			line([x+77*side,37,x+85*side,18+lean,x+81*side,3],P,1.51)
		for i in 3:line([183-gap,50+i*7,183,58+gap*.2+i*7,183+gap,53+i*7],P,1.45)
		ring(184,94+lean*7.,9,7,R)
		line([178,101+lean*6,187,89+lean*7],R)

func summertime(id):
	if id=="deskmates":
		line([6,19,142,24,167,38,191,28,315,15,328,121,194,129,165,143,141,130,12,125,6,19],I,3.11)
		line([165,41,165,132],I)
		for j in 6:line([159,48+j*13,165,45+j*13,170,48+j*13],T)
		line([38,40,100,44,98,101,32,99,38,40],R,2.87)
		for i in range(4):line([44,56+i*10,82,57+i*10],T)
		ring(233,71,27,31,T,3.8)
		ring(267,74,26,30,I,3.11)
		line([215,68,219,65,221,67,251,69,260,66,269,67],T)
		line([207,94,228,86,236,92,249,86,262,93,278,89],R)
		return
	var x=231. if id=="yellowfruit" else 61.
	var a=87. if id=="yellowfruit" else 252.
	ring(x,55,76,21,I,3.45)
	line([x-75,59,x-54,103,x-31,121,x+30,122,x+47,114,x+68,84,x+75,59],I,3.58)
	for j in range(3):line([x-41+36*j,55,x-26+36*j,62,x-14+36*j,53,x-21+36*j,60,x-38+36*j,61],R,3.67)
	line([x-26,53,x+47,16,x+54,21,x-17,58],P)
	ring(a,46,47,13,T,3.22)
	line([a-45,46,a-42,114,a-29,122,a+21,121,a+37,115,a+44,44],I,3.61)
	line([a+43,65,a+64,61,a+74,73,a+67,101,a+43,103],T,3.)
	for j in range(4):line([a+47+4*j,58,a+52+4*j,71],L)
	line([a-22,76,a-6,66,a,85,a+10,64,a+17,83,a+21,86],R,2.83)

func hatching():
	# A free tail feather, one quick dip of the beak and a much slower
	# sleeping dog. The last three marks are the worn thread on his mat.
	var dip=pow(maxf(.0,sin(t*4.)),4.)
	var eye=Vector2(95.+10.*dip,47.+46.*dip)
	var x=eye.x
	var y=eye.y
	line([61,67,35,59,17,43,25,66,14,60,28,90,48,98,82,94,97,81,x+13,y+6,x+12,y-7,x+6,y-13,x-4,y-12,x-11,y-7,79,59,61,67],I,2.66)
	line([x-11,y-9,x-16,y-22,x-6,y-17,x-5,y-25,x+4,y-18,x+10,y-23,x+12,y-7],R)
	line([x+12,y,x+24,y+6,x+12,y+7],R)
	ring(x+4,y-2,1.9,2.)
	line([37,70,59,79,77,72,72,83,61,87,51,86,37,70],L)
	for j in 2:
		var a=54+j*23
		line([a,97,a-2,111,a+10,115,a-1,111,a-9,117])
	for j in 3:line([112+j*11,111-j*2,115+j*11,110-j*2],R,3.2)
	line([160,118,176,85,339,85,358,127,204,133,160,118],T,2.9)
	var q=3.*lean
	line([238,69,248,45+q,265,39+q,308,41+q,325,54,332,74,322,95,288,102,256,92],I,2.77)
	line([321,83,308,74,297,89,306,100,326,99,342,90,339,80,333,83],L)
	line([192,78,194,56,210,44,229,44,243,56,249,76,239,89,230,96,205,96,190,86,192,78],I,2.68)
	line([208,44,190,44,176,63,174,76,186,71,194,66],I,3.)
	line([234,47,250,48,263,65,262,76,249,69,241,60],I,3.)
	for v in [204,225]:line([v-6,68,v,71,v+6,68],I,3.)
	ring(214,80,6,4,R,3.1)
	for j in 2:ring(197+31*j,98,12,4,I)
	for j in 5:
		var dir=Vector2.from_angle(TAU*j/5.-.21)
		ring(308+dir.x*9.,113+dir.y*6.,5.,3.,R)
	line([315,116,328,119,332,116,337,117],R,1.87)
	ring(266,108,10,14,R)
	line([162,124,184,133,241,140,340,139],P)

func sheet(id):
	match id:
		"warmegg":hatching()
		"yellowfruit","oldmug","deskmates":summertime(id)
		"oneinch","silver","inframe":proof(id)
		"oldglue":proof("inframe")
		"hotiron","bowtie","walnut":bakery(id)
		"shirt":
			line([19,40,61,34,134,38,185,26,245,32,306,24,357,3],I,4.2)
			line([65,34,18,18,2,22],P)
			var x=181.+39.*lean
			var h=fposmod(t,2.4)/2.4
			var y=39.+minf(.85,h)*minf(.85,h)*96.
			line([x-86,89,x-78,111,x-46,124,x-4,132,x+49,126,x+82,109,x+94,86],I,4.371)
			line([x-87,88,x-43,94,x+16,95,x+92,86],L)
			for side in [-1.,1.]:
				var a=x+77.*side
				line([a-13*side,95,a-38*side,126],T,3.68)
				line([a-6*side,93,a-31*side,126],T,2.58)
				line([a+21*side,102,a+43*side,121,a+56*side,143],I,3.8)
				ring(a+16*side,94,13,10,R)
			for j in 4:
				var u0=68+j*76
				line([u0,33,u0+12,16,u0+25,15,u0+18,25,u0,33],T)
				ring(u0+12,48,12,13,R)
			ring(163, y,10,11,R,3.24)
			line([163,y-8,159,y-13],I)
		"apricotgate":
			line([8,127,92,128,134,125,230,127,361,123],T)
			line([10,86,109,80,151,84,286,78,351,81],P)
			for j in 2:
				var x=64.+206*j
				var y=62.-8*j
				line([x-9,126,x-3,88,x-14,y+7,x-25,y-3,x-21,y-7,x-5,y+2,x+5,75,x+19,y-16,x+25,y-15,x+19,y+5,x+9,82,x+6,112,x+12,125],I)
				var tilt=sin(t*1.85+j)*2.7
				for i in 9:
					var a=(i+.5)*TAU/9.
					arc(x+tilt+37.*sin(a),y-16.+19.*cos(a),16.+3.*sin(i),.42-a,2.82-a,T,2.19)
				for i in 8:
					ring(x+tilt+39.*sin(1.83*i),y-11-13.*cos(2.8*i),3.3,3.85,R,2.61)
			chair(314,53,L)
			line([125,127,123,51,202,60,203,128,206,126],I,3.21)
			line([124,55,132,47,203,55,202,61,126,124,201,127],I)
			for i in range(1,6):line([124+13*i,53+i*1.34,125+i*13,124+i*.46],L,1.4)
			line([190,88,211,88,211,94],R,3.)
			line([174,137,217,126,247,112,195,99,248,83],P,1.8)
			var f=fposmod(t,4.)
			var v=minf(1.,f*1.1)
			var h=maxf(.0,f-.91)
			ring(96+9*v+minf(18.,h*11),63+58*v*v-absf(sin(6.*h))*19.*exp(-2.26*h),5.2,5.9,R,2.53)
		"rollhome":
			line([37,15,320,12,341,118,21,125,37,15],L)
			house(231,15)
			ring(262,79,33,29,R)
			ring(145,86,18,15,T)
			ring(145,86,12,11,L)
			var r=clampf(sin(.97*t)*.621+.5,.0,1.)
			ring(52+154*r,102-162*r+143*r*r,6,10,I,3.418)
			ring(246,87,8,8,R,3.4)
			for j in 10:line([69+13*j,88-7*j+.495*j*j,71+13*j,87-7*j+.495*j*j],P,2.6)
		"ninety":
			line([8,134,58,131,92,135,326,128,366,134],T)
			line([52,133,49,26,172,27,172,41,196,40,195,9,28,8,32,130],L,3.2)
			line([118,8,117,-2,100,-2,138,-3,137,8],R)
			var k=fposmod(t,.922)/.922
			ring(185,47+k*k*42.,4,6,T)
			line([119,79,128,122,146,130,224,129,246,120,252,77],I,3.1)
			ring(185,78,66,14,I)
			line([252,87,278,83,285,92,279,109,244,119],I,3.1)
			ring(185,79,2.+33.*k,1.+5.*k,L)
			for j in 5:
				var s=j*TAU/5.
				ring(185+8.*sin(s),110+8.*cos(s),4,4,R)
		"wake":
			var c=sin(t*27.)*1.56*maxf(.0,sin(t*4.74))
			line([27,132,346,131],T)
			line([110,63,111,29,132,21,144,4,169,4,183,18,202,24,224,52],P)
			ring(172+c,75,55,55)
			ring(172+c,75,49,49,L)
			for j in 12:
				var a=j*PI/6.
				line([172+c+47*sin(a),75-47*cos(a),172+c+40*sin(a),75-40*cos(a)],I,2.2)
			line([172+c,113,172+c,75,193+c,95],R,3.39)
			for s in [-1.,1.]:
				line([172+c+27*s,115,172+c+s*39,134],I,4.1)
				var x=172+s*48+c
				ring(x,26,22,12,R)
				line([x-26,33-6*s,x+23,33+6*s],I,2.7)
				for j in 3:line([172+s*83,40+j*13,172+s*(94+12*j)+c,25+j*17],L)
			house(259,61)
		"curd":
			var y=52.-31.*sin(t*2.33)
			ring(185,94,145,25)
			ring(185,94,136,22,L)
			line([44,101,74,123,132,136,228,135,291,119,326,99],I)
			line([113,y+13,248,y-3,245,78,223,96,191,102,157,96,116,77,113,y+13],R,2.86)
			for j in 6:
				var x=119+j*23
				line([x,y+13-j*3,x+3,y+15,x-1,74,x,78+12.*sin(j*.56)],P,1.5)
			line([88,y+15,329,y-12],I,4.)
			for j in 2:
				var x=79-j*23
				line([x,88,x+3,69,x-8*sin(t+j),55,x-1,29],L,1.75)
		"sill":
			line([8,20,355,20,355,29,5,29],L,2.31)
			var beat=int(t*4.)%8
			for j in 5:
				var x=69+j*57
				var y=24+8*sin(j*3.23)+6*sin(t*3.61+j)
				var m=R if j==beat else T
				line([x,y,x+13,y+23,x+12,74,x-16,117-j*6,x-25,72,x-18,y+26,x,y],m)
				line([x+2,8,x,y,x-5,66,x-16,117-j*6],m,1.8)
				line([x-7,70,x-20,56,x-7,70,x+11,55],m,1.43)
				if j==beat:
					for k in 2:arc(x+12,87,12+k*8,-.73,1.14,R)
		"little":
			line([13,13,131,6,165,8,185,16,206,6,336,12,328,134,204,127,183,136,153,129,21,133,13,13],I,2.84)
			line([185,16,182,129],L,1.71)
			line([24,25,152,24,162,89,30,93,24,25],L,1.63)
			line([201,25,324,26,319,87,199,89,201,25],L,1.63)
			fish(93+13*sin(t),63,R)
			house(233,36)
			for k in 2:
				for j in 5:
					line([43+k*167,99+j*5,142.+17*sin(k+j)+k*167,98+j*5],P,1.34)
			line([133,8,135,45,139,37,144,46,142,8],R,2.84)
		"frozen":
			var a=181.
			ring(a,113.,137.,29.,L)
			line([a-42,83,a-27,53,a-21,12,a-13,-1,a+12,2,a+27,18,a+29,43,a+54,78,a+53,99,a+37,117,a+9,121,a-31,111,a-42,83],I,2.71)
			line([a+1,3,a-3,-27,a+5,-44],I,4.91)
			line([a-1,-28,a-22,-48,a-64,-51,a-47,-29,a-17,-23,a-1,-28],T)
			for j in 31:ring(a+sin(j*1.82)*31.,91+cos(3.73*j)*17.,1.51,1.51,P,1.42)
			line([88,17,54,-11,104,-43,113,3,88,17],L)
			line([271,51,262,67,304,92,326,62,271,51],L)
		"iron":
			line([22,13,226,14,227,21,24,21,24,14],I)
			line([21,30,232,29,232,115,142,115,142,135,77,134,77,116,21,115,21,31],L)
			for j in 7:
				for k in 3:
					var x=29+j*29
					var y=40+k*27
					var colour=R if j==2 and k==0 else I
					line([x,y,x+20,y-1,x+19,y+17,x,y+17,x,y],colour,1.79)
					line([x+11,y,x+10,y+18],colour,1.)
			var shift=1.84*sin(4.*t)
			line([249,13,252,51,278,68,278,131,312,131,311,68,339,48,337,12,249,13],I)
			line([246,11,266,3,323,3,341,12],L)
			line([252,51,337,49],I,1.87)
			for j in 10:line([274,68+j*6,285,68+j*6],L,1.17)
			line([220,134,237,121+shift,260,131,271,117,303,123,323,109,358,123],P,1.82)
			for j in 25:ring(9+fmod(t*17.+j*39.,335.),6+fmod(t*24.+j*37.,127.),1.,1.,L,1.61)
		"mittens":
			line([11,25,77,30,201,36,324,24,357,23],I,2.85)
			for j in 7:
				var x=41+j*47
				var y=27+8*sin(.537*j)-3*lean
				var dir=1 if j in [1,2,3,5] else -1
				var col=R if j==3 else (I if j%2 else T)
				var sway=4*sin(t*2.749+j*.46)
				line([x-3,y-7,x+3,y-7,x+5,y+24,x-2,y+23,x-3,y-7],I,2.12)
				line([x-9,y+19,x+10,y+19,x+11,y+31,x-8,y+29,x-10,y+19],col,2.)
				x+=sway
				line([x+8*dir,y+31,x+18*dir,y+47,x+17*dir,y+52,x+11*dir,y+49,x+10*dir,y+64,x+4*dir,y+71,x-5*dir,y+71,x-10*dir,y+66,x-11*dir,y+46,x-8*dir,y+31],col,2.4)
				for a in [1,3,2,4,3,1,2][j]:line([x-6+4*a,y+51,x-5+4*a,y+58],col,1.75)
			line([33,116,64,119,188,122,331,113],L,1.9)
		"hank":
			chair(32,24)
			chair(201,23)
			for j in 5:
				var y=35+4*j
				line([31,y,29,y+6,54,y+16,119,y+23,212,y+12,234,y+5,227,y-6,184,y+1,128,y+5,49,y-3,31,y],R,1.47)
			var x=292+6*lean
			var y=88+9*cos(t*2.)
			line([91,76,137,90+12*lean,190,99+12*lean,258,y+5,x,y],R,1.81)
			ring(x,y,37,35,R,2.788)
			for j in range(-2,3):
				var k=j*7+6*lean
				line([x-26+k*.6,y-14+k,x-12+k,y-2+k*.81,x+16+k,y+24-k*.75],R,2.27)
			arc(x+18,y-4,34,2.85,4.62,R,2.26)
			arc(x+22,y-10,29,2.61,4.36,I,1.98)
		"eight":
			var spin=t*.518
			for j in 3:ring(123,68+6*j,103,52,L if j else I,1.84)
			ring(123,68,94,47,T)
			ring(123,68,26,12,I)
			for j in 8:
				var a=j*TAU/8.+spin
				line([123+26*cos(a),68+12*sin(a),123+94*cos(a),68+47*sin(a)],L)
				var x=123+62*cos(a+PI/8.)
				var y=68+31*sin(a+PI/8.)
				if j==3 or j==6:continue
				if j%2==0:ring(x,y,11,7,I)
				else:
					line([x-13,y-5,x+11,y-5,x+13,y+6,x-10,y+5,x-13,y-4],I)
					line([x-11,y,x-18,y-4,x-17,y+4,x-11,y+1],R)
					line([x+12,y,x+18,y-4,x+17,y+4,x+12,y+1],R)
			ring(122,68,8,5,R)
			var h=59+9*lean
			line([262,h,308,h-12,320,h+17,270,h+26,262,h],R,2.97)
			line([265,h+7,243,h+2,248,h+21,266,h+14],R)
			line([311,h-3,328,h-19,338,h+3,314,h+6],R)
			for i in 5:line([274+7*i,h+3-2*i,279+7*i,h+17-2*i],P,1.671)
		"steel":
			for j in 2:ring(150,102,131-12*j,32-6*j,I if not j else T)
			line([29,115,55,129,117,137,204,137,247,129,271,116],L)
			for x in [82,142,205]:
				line([x-26,106,x-15,99,x-11,83,x-6,89,x+1,82,x+6,89,x+13,81,x+17,100,x+26,108,x+7,115,x-11,114,x-26,106])
			var y=46-14*lean
			line([147,y-4,162,y-16,165,y-21,172,y-15,181,y-24,185,y-16,193,y-20,201,y-5,212,y,207,y+9,172,y+11,148,y+4,146,y-4],I,2.94)
			line([201,y,183,y+4,164,y+2],L,1.61)
			for j in 2:line([344,8+j*12,166+j*21,y+4,161+j*21,y+3],T,3.184)
			var c=54+34*abs(sin(t*2.14))
			ring(142,c,10,7,R)
			ring(142,c,7,4,R,1.52)
			for j in 3:line([119-4*j,45+j*8,104-6*j,35+j*11],P)
		"handmill":
			for j in 3:line([24,117+j*6,191,114+j*6],P,1.63)
			line([41,113,47,61,77,39,127,42,151,71,152,115,42,114])
			for y in [64,74]:
				line([55,y,113,y-1])
				ring(117,y-2,8,6,L)
			line([70,51,63,26,100,15,105,49,70,50],T)
			for i in 8:
				var x=57+i*6
				line([x,76,x+2,84,x+3*sin(t*3.146+i),93+13*lean+3*cos(i*3.)],T,1.804)
			var dx=22*cos(t*3.)
			var dy=26*sin(t*3.)
			ring(141,67,5,6,R)
			line([139,66,158+dx,67+dy,182+dx,68+dy],R,2.38)
			line([163+dx,69+dy,188+dx,68+dy],R,4.279)
			for x in [232,336]:
				line([x-14,123,x,25,x+13,123,x+18,127],I)
				line([x-5,84,x+8,85],T)
			line([212,31,359,30],I,3.613)
			line([208,127,362,128],P)
			for j in 13:
				var x=246+6*j
				line([x,32,x-2,49,x+3*lean,91+9*sin(5.668*j)],L,1.843)
			line([273,18,292,17,294,38,273,36,273,18],R,2.)
		"comma":
			ring(156,71,119,49,I,2.92)
			ring(156,71,109,42,T,1.78)
			line([41,85,71,122,98,130,193,134,230,126,272,85],I,2.231)
			for j in 4:line([46+4*j,122+j*5,90,128+j*3,206,132+j*2,278-j*6,127+j*3],P,1.32)
			var x=142+13*lean
			var y=61+6*sin(t*2.)
			ring(x,y+4,53,16,L,1.817)
			ring(x,y+5,44,12,P,1.342)
			line([x-20,y-6,x-9,y-4,x+3,y,x+7,y+6,x+3,y+11,x-4,y+13,x-10,y+9],R,2.75)
			line([x-18,y-4,x-29,y-13,x-32,y-16,x-40,y-14],R,1.412)
			line([x-13,y-3,x-21,y-15,x-23,y-21],R,1.512)
			line([x-11,y+9,x-15,y+4,x-17,y+8,x-14,y+14,x-11,y+9],R,1.7)
			ring(x-15,y-3,2,2,R)
			var a=248+17*cos(t*2.)
			ring(a,85,25,14,I)
			line([a+9,70,340,13,350,16,a+23,78],I,2.521)
			line([a+11,88,a+17,85,a+18,81],L)
			for j in 3:ring(72+j*6,59-6*j,1.5+j,2+j,L,1.47)
		"parcel":
			line([15,81,342,81,349,93,8,93,15,81],I,2.86)
			for x in [49,297]:
				line([x,94,x-4,131,x+4,130,x+9,94],I)
				line([x-17,115,x+20,114],T)
			line([12,134,330,131],P,1.37)
			line([46,54,53,78,100,79,109,53,46,54,63,49],T)
			arc(77,54,28,-PI,.0)
			line([67,27,78,24,86,30,78,33,74,28,61,41],R,3.)
			for y in [59,65,72]:line([52,y,102,y],L,1.59)
			for x in [60,67,78,87,95]:line([x,55,x,78],L,1.47)
			var y=40+9*lean
			box(148,y,65,29,R)
			line([176,y,176,y+28,180,y+28,180,y,151,y-2],R)
			line([165,y-5,167,y-17,164,y-27,171,y-27,175,y-15,178,y-26,184,y-27,181,y-15,184,y-6,173,y-2,165,y-5],I,2.)
			ring(170,y-9,1.,1.)
			ring(178,y-9,1.,1.)
			ring(196,y-8,11,6,R)
			for j in range(3):box(248+j,69-13*j,67,11,T)
			ring(278,34,13,9,I)
			ring(302,35,10,8,I)
			line([261,47,261,72,286,71,290,47],T)
			ring(274,64,3,3,R,2.)
		"houses":
			for j in 6:
				var x=56+39*j
				var wide=j in [2,4]
				box(x,43 if wide else 63,39,78 if wide else 39,I,1.86)
				if wide:line([x,82,x+38,82],I,1.63)
			arc(291,82,39,-1.57,1.57,I,2.)
			line([303,69,318,66,313,73,313,89,320,99,304,94,303,69],T,2.)
			for w in [76,85]:ring(309,w,1.29,1.11,T,1.28)
			var progress=fposmod(t*.145,1.)
			var step=mini(6,int(progress*7.))
			var height=sin(fposmod(progress*7.,1.)*PI)
			var at_x=32+step*39+fposmod(progress*7.,1.)*39
			for foot in [-1,1]:
				var offset=20 if step==2 or step==4 else 8
				var y=82+foot*offset-height*22
				if step==2 and foot==1:continue
				ring(at_x,y,11,5,R,2.51)
				line([at_x-9,y+3,at_x-9,y-3],R,2.)
			line([144,98,159,93,164,105,149,112,144,98],T,2.2)
			ring(153,102,5.1,4.6,T,1.61)
			line([16,132,240,132,338,128],P,1.61)
		"hoist":
			for y in [14,65]:
				box(75,y,69,39,I,2.)
				line([110,y,110,y+38,111,y+13,75,y+12],I,1.72)
				line([69,y+39,74,y+42,152,y+41,153,y+36],T,2.83)
				line([76,y+13,83,y+23,75,y+38,92,y+37,87,y+27,95,y+13],L,1.75)
			line([157,5,159,128,104,127],I,2.)
			var y=82+38*lean
			line([158,8,206,8,207,y-18],I,2.53)
			line([186,y,192,y+13,224,y+13,229,y,186,y,206,y-18,229,y],R,2.46)
			for j in 3:ring(195+j*12,y-4,6,5,R,1.63)
			line([109,129,272,127,301,130,339,129],P,1.34)
			for j in 3:
				var a=j*9+247
				line([a,y+4,a+2,y-1,a,y-6,a+2,y-11],L,1.71)
			line([311,128,308,99,302,78,315,59,317,36],I)
			line([317,67,339,51,343,25],I,1.85)
			for j in 7:
				var x=305+12*(j%4)
				var r=22+23*(j%3)
				ring(x,r,11,13,T,1.63)
		"cards":
			line([24,78,40,34,324,31,349,76,335,127,36,128],L,1.82)
			for row in 2:
				for i in 5:
					var x=61+i*52
					var y=33+row*54
					if row==0 and i==2:
						y+=roundi((1.-lean)*15.)
						box(x,y,33,42,R)
						ring(x+16,y+20,11,8,R)
						ring(x+16,y+20,6,8,R,1.5)
						line([x+9,y+10,x+22,y+10],R)
						line([x+9,y+30,x+22,y+30],R)
						line([x+16,y+30,x+16,y+36],R)
					else:
						box(x,y,33,42)
						if row:
							for k in i+1:
								var dx=16 if i==0 or k==4 else 9+14*(k%2)
								var dy=21 if i==0 or k==4 else 11+18*(k/2)
								ring(x+dx,y+dy,2.,2.,R)
						else:
							for k in 4:line([x+4,y+7+k*9,x+29,y+3+k*9],L,1.3)
			line([255,13,247,19,222,21,193,24,173,27,178,32,217,32],P)
		"daybreak":
			line([40,129,124,126,183,131,343,127],L)
			for i in 3:
				var x=87+i*54
				var y=43+int(16.*sin(i*2.713))
				var head=x+lean*(6+i*3)
				line([x,129,x-3,75,head,y],T)
				line([x,102,x+14,91,x+29,90,x+19,100,x,102],T)
				line([x,85,x-12,72,x-23,73,x-12,83,x,85],T)
				ring(head,y,10.,13.,I)
				for j in 10:
					var a=TAU*j/10.+lean*.291
					ring(head+15.*cos(a),y+17.*sin(a),4.,5.,T,1.82)
			arc(304,36+lean*7.,17.,-1.192,3.961,R)
			arc(311,30+lean*7.,16.,.895,3.23,R)
			line([244,103,251,93,327,95,338,106,244,103,244,126,257,106,320,106,333,126,338,106],I)
			line([267,88,274,79,280,82,291,86,320,88],P)
			for j in 3:
				var x=244+j*33
				var y=31.+absf(lean-j*.521)*23.
				line([x,y-2,x+2,y+2,x+4,y-2],L,1.68)
		"couplet":
			line([78,133,79,27,178,9,289,24,290,134],T)
			box(105,35,162,96)
			line([182,37,186,128])
			for x in [92,280]:
				box(x-7,38,15,87,R)
				for j in 7:line([x-4,j*12+43,x+3,j*12+47,x-1,j*12+50],R,1.7)
			box(145,19,76,13,R)
			var y=33+37*(1.+lean)
			line([295,y+13,324,y-11,329,y-6,306,y+17],I,3.)
			for j in 6:line([293+j*3,y+12,282+j*3,y+24],P,2.97)
		"snowcap":
			ring(182,95,42,34)
			ring(181,45,30,23)
			for x in [171,191]:ring(x,42,2.,2.)
			line([181,49,202,51,181,54],R)
			line([148,82,108,53,108,43,109,53,99,52])
			line([216,86,251,67,259,54,251,67,266,71])
			for j in 3:ring(176+4*j,73+19*j,3.,2.)
			if lean>-.2:
				arc(179,30,23,PI,TAU,R,3.)
				line([155,27,204,30,205,36,155,34,155,27],R)
				ring(161,12,6,6,R)
			else:
				line([149,35,163,6,204,8,212,33,149,35],T)
			for i in 12:ring(43+(i*189)%290,fmod(i*23.+t*38.,143.),1.63,1.63,L)
		"throw":
			var a=fmod(t*.59,1.)
			line([225,88,238,45,286,38,300,78,225,88],T)
			line([222,84,257,80,305,73,309,81,221,93,222,84])
			ring(260,34,8,6)
			arc(265,91,29,.0,PI)
			for x in [251,278]:arc(x,94,5,3.34,5.98)
			for i in 15:ring(53+i*14,98-.32*i-74.*sin(PI*i/15.),1.,1.,L,1.3)
			ring(53+a*200,98.-a*4.-74.*sin(PI*a),11.,11.,R,2.9)
			ring(61,123,13.,12.)
			ring(94,117,18.,16.)
		"tower":
			for j in 4:
				for k in (4-j):
					var x=66+j*28+k*58+(23.*lean if j==3 else .0)
					var y=108-j*25
					line([x-4,y+19,x+3,y-2,x+35,y-6,x+50,y,x+54,y+15,x+43,y+20,x-4,y+19],R if j==3 else I)
					for i in 5:line([x+i*8+4,y+14,x+i*8+12,y+4],P,2.)
			line([52,131,305,130],L)
			line([153+23.*lean,28,171+23.*lean,5,205+23.*lean,13,199+23.*lean,26],R)
		"scoop":
			ring(128,61,79,19)
			line([50,61,57,100,80,113,105,118,165,117,194,107,207,61])
			line([50,68,29,66,28,75,55,83,52,78],T)
			for i in 15:ring(76+(i*31)%111,58+sin(i*5.)*8,6,4,T,1.8)
			var x=195+64*sin(t*2.)
			var y=49+21*sin(t*4.)
			ring(x,y,21,7,R)
			line([x-20,y+1,x-14,y+14,x+7,y+16,x+17,y+9,x+19,y,x+61,y-25,x+56,y-29,x+15,y-4],R)
			ring(271,90,49,10)
			line([222,90,233,113,254,128,290,128,311,115,320,90])
			ring(270,129,20,4,T)
		"ember":
			var x=178.+62.*cos(t*1.62)
			var y=55.+26.*sin(t*3.24)
			for j in 21:
				var a=t*1.62-j*.063
				ring(178.+62.*cos(a),55.+26.*sin(2.*a),1.14,1.18,T,1.36)
			line([x,y,243,120],I,2.13)
			line([247,125,259,136],R,4.03)
			for j in 12:
				var a=TAU*j/12.
				var d=13.+4.*sin(3.*t+a*5.)
				line([x+d*.41*cos(a),y+d*.41*sin(a),x+d*cos(a),y+d*sin(a)],R,1.87)
			ring(67,87,24,6)
			line([42,88,47,127,87,125,91,88,109,89,104,113,91,112])
			line([61,89,51,37,76,85,90,29],R)
		"halfmoon":
			line([27,36,206,6,328,27])
			ring(218,63,45,42,R)
			for s in [13,34]:ring(218,64,s,41,R,1.5)
			line([218,10,218,22,199,19,236,21],I)
			for i in 5:line([210+i*4,106,213+i*4,125+3*sin(i*1.98)],R)
			var c=143+24*lean
			arc(c,107,47,PI-1.,TAU+.46,I,6.)
			line([c-51,107,c-59,87,c-38,80,c+44,74,c+56,84,c+36,89,c-48,101],I,4.)
			line([c-38,125,c-75,137],L)
		"cuke","tomato","cabbage":
			var f=floori(fposmod(t*.931,3.))
			for j in 3:
				var x=79+j*99
				var y=61+sin(j*3.7)*6
				var c=R if j==f else T
				if id=="cuke":
					line([x-10,y-48,x-4,y-57,x+2,y-60,x+13,y-35,x+11,y+4,x+1,y+31,x-13,y+41,x-31,y+34,x-30,y+21,x-18,y+18,x-11,y+6,x-7,y-15,x-10,y-48],c)
					for k in 14:line([x-6+(k%3)*6,y-39+k*4,x-5+(k%3)*6,y-37+k*4],c,1.66)
				elif id=="tomato":
					ring(x,y,31+j*2,30,c)
					line([x+1,y-30,x-6,y-52,x-1,y-57,x+6,y-33,x+23,y-22,x+5,y-25,x-2,y-15,x-8,y-25,x-19,y-25,x+1,y-30],T)
					arc(x-9,y,16,2.,3.,P,4.)
				else:
					ring(x,y,41,35,c)
					for k in 5:arc(x+sin(k*2.)*14,y+cos(k*2.)*11,18+k,2.*k-.46,2.*k+2.11,c)
					line([x-32,y+21,x-4,y+19,x+23,y+35,x+40,y+29],T)
				if j==f:
					var v=120+lean*4
					line([x-8,v,x,v-10,x+7,v,x,v-10,x,v+13],R)
		"cans":
			for i in [-1,1]:
				var x=184+i*121
				ring(x,67,13,40)
				ring(x+i*52,67,12,41,L)
				for s in [-1,1]:
					line([x,67+39*s,x+52*i,67+41*s])
					line([x+i*16,67+39*s,x+i*12,67,x+i*15,67-39*s],P)
				ring(x,68,2.,3.,R)
			var pts=[]
			for j in 25:pts.append_array([63+10*j,68+sin(j*.131)*(3.+6*lean+sin(t*6.+j*.871)*5.)])
			line(pts,R,2.2)
			for j in 3:arc(132+j*22,34,9,3.3,5.,L)
		"latch":
			box(47,12,264,119,I,3.)
			line([48,39,309,38],L)
			var x=166.+lean*61.
			line([x,39,x,129],R,4.)
			box(x-13,76,11,26,R,2.)
			box(74,45,53,32,T)
			line([102,77,102,124,142,114,172,116,220,80,246,77],L)
			line([79,58,121,59,79,67,118,67],T,1.54)
			ring(257,61,6,8)
			line([248,101,246,75,256,69,266,75,268,100,249,101,251,120,253,103,264,105,264,122],I)
			line([266,75,278,79,278+lean*10.,59],R)
			for j in 5:line([69+j*32,31,94+j*32,21],P,1.83)
		"seedface":
			ring(137,72,63,61,T)
			for i in 142:
				var alpha=i*2.399963
				var x=sin(alpha)*sqrt(i)*4.55
				var y=cos(alpha)*sqrt(i)*4.55
				if (absf(y+17.)<7 and absf(absf(x)-22.)<6) or absf(y-32.+x*x*.019)<5.5:continue
				ring(137+x,72+y,1.17,2.96,I,1.56)
			for j in 4:arc(250,62,j*7+7,3.7,5.,L)
			ring(267,102,51,11)
			line([218,104,235,128,267,133,297,130,316,104])
			for k in 4:
				var a=fmod(t*1.19+.241*k,1.)
				ring(182+a*81,67.+36*a-49*sin(PI*a),2.5,4.,R)
		"bowl":
			var x=169+36*lean
			line([33,14,243,13,230,25,198,24,191,33,178,33,166,23,34,24],T)
			for j in 3:ring(182+sin(j)*2.,41+fmod(82*t+j*21,56.),2.6,3.4,R)
			ring(x,93,61,12)
			line([x-60,94,x-48,110,x-23,128,x+20,128,x+50,112,x+60,95])
			arc(x+90,78,32,-1.,1.,L)
			line([x-102,87,x-81,86,x-89,80,x-81,86,x-88,93],R)
		"woodcut":
			ring(246,86,52,43)
			ring(246,85,46,36,R)
			for j in 8:ring(246+24*cos(PI*j*.25),85+16*sin(PI*j*.25),7,6,R)
			var y=20+10*lean
			line([53,y,141,y-3,153,y+20,153,y+61,140,y+80,112,y+81,111,y+109,91,y+110,86,y+81,53,y+83,39,y+69,38,y+16,53,y])
			ring(97,y+39,34,35,T)
			ring(96,y+38,17,18,T)
			for j in 4:line([172,54+j*8,187,49+j*9],P)
		"pin":
			line([98,102,79,90,84,51,102,44,109,75,128,75,129,38,146,21,161,23,169,41,167,81,186,76,193,47,207,43,214,57,210,86,184,98,156,104,103,102],T)
			for i in 13:line([133+i%4*8,43+i*4,139+i%4*8,46+i*4],L,1.4)
			for x in [89,203]:
				for j in 5:ring(x+9*cos(j*1.257),35+7*sin(j*1.257),4.,5.,R)
			for j in 6:ring(260+11*cos(j*1.047),45+10*sin(j*1.047),6.,7.,R)
			line([255,44,303,81,312,74,304,66,265,45,256,36,255,44],I)
			line([85,98,100,135,193,134,203,99],P)
			arc(226,56,19,.0,2.65+lean*.68,R)
		"tassel":
			for j in 3:
				var x=21+j*105
				var y=38 if j==1 else 19
				line([x,3,x+1,y,x+51,y+16,x+104,y+4,x+105,3],R,2.9)
				for k in 15:
					var a=x+4+k*7
					var h=y+14.-abs(k-7)*1.78
					line([a,h+2,a+4.*sin(t*4.+.3*k),h+13+(4 if k%3==0 else 0)],T,1.77)
			for j in 2:
				var x=67.+j*157.
				var y=99.+(clampf(lean,.0,1.)*7. if j==0 else clampf(-lean,.0,1.)*7.)
				line([x,y-43,x+29,y-45,x+33,y-11,x+58,y-7,x+68,y+4,x+67,y+14,x-6,y+12,x-4,y-13,x,y-43],I)
				line([x-6,y+7,x+67,y+9],I)
				line([x+1,y-35,x+29,y-37],T,4.17)
				if j==1:
					for k in 5:ring(x+45+6*cos(TAU*k/5.),y+6*sin(TAU*k/5.),3,3,R,1.65)
				else:arc(x+31,y+16,28.,.07,3.03,L)
			arc(184,94,14.,-1.32,.523,I)
			arc(184,94,19.,-1.32,.523,L)
		"soap":
			var x=79.+lean*15.
			line([21,104,55,105,53,129,252,129,252,108,348,107],I,3.2)
			line([55,119,249,116],L)
			for i in 8:line([66+22*i,123,68+22*i,126],P,2.)
			ring(x,83,24,23,R)
			ring(x,83,20,19,R,1.31)
			line([x-4,107,x-15,129,x-9,130,x+2,106],R)
			for i in 6:
				var k=fposmod(.179*t+i/6.,1.)
				var p=x+22.+k*206.
				var y=79.-42.*k+11.*cos(i*2.423+t*2.)
				var r=(7.+9.*k)*sin(k*PI)+4.
				ring(p,y,r,r,L)
				arc(p,y,r*.72,-2.68,-1.39,T)
			flap(302,27)
			line([276,109,304,84,324,84,334,90,339,107,340,112],T)
			arc(306,96,8.,.1,2.55,R)
		"balance":
			var slope=sin(t*2.04)*.127
			line([184,22,185,136,123,136,251,136],I,3.7)
			line([36,33-slope*139,183,23,336,31+slope*139],I,4.4)
			ring(184,22,5,5,R)
			for side in [-1,1]:
				var x=184.+side*(104.+24.*cos(t*2.04))
				var y=29.+(x-184.)*slope
				for j in 6:
					var q=184.+side*(54.+j*17.)
					var r=23.+(q-184.)*slope+j*1.3
					line([q+1,r-6,q+1,r+6],L,1.72)
				line([x-5,y+10,x-4,y-4,x+3,y-4,x+5,y+9,x-4,y+9],R,2.92)
				line([x,y+9,x+5,y+46,x-28,y+62,x+39,y+62,x+33,y+83,x-20,y+82,x-28,y+62],T)
				line([x+5,y+46,x+39,y+62])
				for i in 3:
					line([x-25+i*3,y+67+i*5,x+37-i*3,y+68+i*5],L,1.14)
					if side>0:arc(x-13+i*16,y+59,8.,PI,TAU,I)
					else:box(x-17+i*15,y+41,11.,19.,L)
		"glints":
			var x=152.+59.*sin(t*1.51)
			line([284,12,286,36,281,109,265,129,316,118,343,126,323,74,322,9],I,3.48)
			line([290,24,306,42,302,75,311,103],L)
			line([319,77,324,51,344,35],T)
			for j in 8:
				var px=39.+fposmod(77.*j,215.)+5.*cos(t+2*j)
				var py=14.+fposmod(j*47.,111.)
				if (Vector2(px-x,py-92.)/Vector2(59,31)).length()>.99:ring(px,py,6.+2.*sin(t+3*j),4.75,P)
			ring(x,92,55,23,T,2.85)
			ring(x,92,46,17,T,1.78)
			line([x-55,91,x-53,112,x-40,123,x-13,128,x+24,128,x+46,118,x+55,106,x+55,92],T)
			for j in 3:ring(x-19.+j*19.,92.+4.*sin(t+j*2.15),6.,3.76,R,3.2)
		"airholes":
			var z=156.+58.*sin(t*3.)
			var y=69.+13.*cos(t*3.)
			ring(166,71,116,31,I,3.2)
			ring(166,76,103,22,P,2.1)
			line([50,71,61,90,89,114,128,132,199,134,242,120,271,94,282,72])
			line([53,81,94,105,166,111,222,108,278,85],T)
			for j in 3:
				var c=Vector2(167.,70.)+Vector2.from_angle(2.11*j-t)*Vector2(72.,14.)
				ring(c.x,c.y,16.,6.,L,1.9)
			for j in 8:ring(96+19*j,78.+7.*sin(j*1.5-t),3.31,1.71,T)
			for j in 2:line([270.+j*31.,6.,z+j*13.,y],R,4.3)
			arc(168,61,31,.39,2.444,L,1.6)
		"change":
			ring(183,68,85,58,I,3.1)
			ring(183,68,73,49,T,1.8)
			for j in 6:
				var p=Vector2(183.,68.)+Vector2.from_angle(j*TAU/6.+.16)*Vector2(44.,27.)
				ring(p.x,p.y,6.81,4.26,R if j in [0,2,3] else I,2.6)
			for j in 3:
				var x=fposmod(12.2*j+t*23.,36.)
				ring(154,69,8.+x,3.+.59*x,L,1.31)
			line([242,34,268,19,294,26,301,45,290,68,271,74],T)
			line([114,34,86,25,67,29,61,47,66,64,85,69],I)
			for j in 4:line([125+j*8,113+j*3,108+j*10,86+j*6],P)
		"coldtube":
			var n=2.4*cos(3.8*t)
			line([115,38+n,213,9,246,98,147,134+n],T)
			ring(232,54,41,48,T)
			ring(131,86+n,39,50)
			ring(131,86+n,36,46,I,1.44)
			line([102,70+n,196,41,212,41],L,1.86)
			line([204,65,232,37,257,65,233,82,204,65],R)
			line([233,41,233,82,237,97,251,106,257,121+n],R,1.91)
			line([224,61,230,68,241,58],I)
			for j in 3:arc(106,97+n,48.+j*9.+5.*sin(t*2.),2.66,3.66,R)
		"summerair":
			var x=165.+21.*sin(t*1.56)
			var yaw=sin(t*1.56)*.39
			line([156,88,146,114,109,127,102,138,232,137,217,124,182,115,178,88],T,3.)
			for k in 3:line([138+k*25,128,149+k*25,128],R if k==0 else T,4.)
			for j in 3:
				var phi=t*4.1+TAU*j/3.
				var p=Vector2(x,56)
				var v=Vector2.from_angle(phi)
				var a=p+v*14.+v.orthogonal()*8.
				var b=p+v*35.+v.orthogonal()*13.
				var c=p+v*41.-v.orthogonal()*3.
				line([x,56,a.x,a.y,b.x,b.y,c.x,c.y,x,56],R)
			for j in 10:
				var dir=Vector2.from_angle(.628*j)
				line([x+dir.x*9.+yaw*8.,56+dir.y*9.,x+47.*dir.x,56.+dir.y*49.],L,1.72)
			ring(x,56,47.-yaw*yaw*47.,49,I,3.)
			ring(x+8.*yaw,56,9.,9.,T,3.)
			for j in 3:
				var h=34+j*18
				var drift=11.*sin(t*4.+j*2.)
				line([245+drift,h,266+drift,h-3,312+drift,h+3,330+drift,h],P)
		"marble":
			for i in 4:
				for j in 3:
					var x=55+i*80-j*5
					var y=33+j*43
					if i==2 and j==1:
						ring(x,y,16,17,R)
						arc(x+3,y-1,9,-.65,2.48,R,4.)
						ring(x-5,y-5,3.,2.)
					else:line([x-29,y+5,x-15,y-7,x+4,y-14,x+27,y+4,x+14,y+14,x-27,y+6],T)
			arc(217,69,28,t,t+4.83,L)
		"petals":
			var a=TAU/8.
			for i in 8:
				var rad=sin(t*1.23-i*.534)
				var reach=64.+31.*rad
				var centre=a*i+.18
				var pts=[]
				for pt in [[22.,.28],[reach*.63,.328],[reach*.91,.214],[reach,.057],[reach*.928,-.203],[reach*.65,-.318],[21.,-.26]]:
					pts.append(184.+pt[0]*cos(centre+pt[1])*1.34)
					pts.append(85.+pt[0]*sin(centre+pt[1])*.592)
				line(pts,R if i==1 or i==2 else T,2.12)
			ring(184.,64.,51.,42.,I,2.71)
			for k in [-2,-1,0,1,2]:
				var x=184.+k*19.
				line([181.,31.,x,41.,x+k*3.,68.,x,89.,184.,103.],L,2.31)
			ring(184.,34.,6.,3.,I)
			line([183,32,196+lean*14.,16,222+lean*6.,12],R)
		"split":
			var gap=18+12*lean
			for i in [-1,1]:
				var x=183+i*gap
				line([x,41,x+47*i,40,x+i*83,60,x+i*91,94,x+60*i,118,x+33*i,109,x+3*i,110,x-8*i,88,x+4*i,62,x,41],I)
				for k in 3:
					var b=x+i*(19+k*16)
					line([b,50,b+9,31,b+8*sin(k*4.+t*3.),12],P)
					ring(b,75+sin(2*k)*14.,1.8,2.9,L)
				line([x+2*i,44,x+7*i,68,x+i,88,x+i*9,105],R,3.)
		"ripples":
			var dx=sin(t*1.6)*13.
			for k in 3:
				var f=fposmod(t*.523+k/3.,1.)
				ring(204+dx,34,49+61*f,10+20*f,L if k<2 else I,1.69)
			line([152,30,167,36,182,30,203,23,224,26,237,38,225,44,187,42,168,39,154,44,157,38,152,30],I)
			ring(225,33,1.91,1.86,I)
			line([206,23,205,14,197,10],I)
			line([205,16,211,11,215,13],I)
			line([167,49,94,88,163,62,241,55,147,89],P,1.8)
			ring(119,82,33,6,I)
			line([89,82,84,93,83,124,95,130,138,129,151,124,151,93,148,81],I)
			ring(117,101,33,6,L)
			line([85,112,109,115,150,112,150,122,115,126,85,123,85,112],R)
		"byline":
			for j in 3:
				for i in 4:ring(77.+71*i,16.+55*j,3.,3.,I)
			line([77,16,148,16,148,71,77,71,77,16],I)
			line([219,70,219,126,148,126],R)
			line([219,16,290,16,290,71],L)
			fish(111.,46.)
			line([149,126,149,71],I)
			line([149,71,149+69.*(.5+.5*sin(t*3.)),71],R,3.)
			if sin(t*3.)>.61:
				line([164,82,177,90,191,89,203,82,202,104,192,111,179,113,165,104,164,82],R)
				for i in [-1,1]:
					ring(184+9*i,99,1.,2.,R)
					line([182+i*13,101,183+i*23,105],R)
		"paw":
			var y=62.+12.*sin(t*3.)
			line([79,31,100,47,145,48,161,26,164,76,151,94,122,103,91,92,78,70,79,31])
			for i in [-1,1]:
				arc(122+21*i,61,6,.16,3.,I,3.)
				for j in 3:line([122+i*29,70+5*j,122+i*61,63+j*11],L)
			line([117,73,126,73,122,78,117,73])
			line([180,69,336,67,338,124,180,126,180,69],T)
			line([226,71,227,124],T)
			line([287,69,289,123],T)
			ring(258,106,9,6,R)
			for i in 4:ring(244+9*i,97-5*sin(i),2.5,3.2,R,3.)
			line([215,23,222,y-11,235,y-2,250,y,261,y-10,259,24],I,3.)
			for i in 2:ring(240+i*9,y-7,3,4,I)
		"leaves":
			line([24,21,339,19,350,124,27,134,24,21],I)
			line([27,135,29,141,354,131,350,124],T)
			line([48,22,50,130],I)
			for x in [55,244]:
				line([x,91,x+81,90],I)
				for j in 5:line([x+6+j*16,90,x+8+j*16,115],T,1.87)
			var arc0=[]
			for j in 20:arc0+=[136.+5.71*j,91.-33.*sin(j*PI/19.)]
			line(arc0,R,2.68)
			var tr=fposmod(t*.234,1.)
			var x=75.+219.*tr
			var y=89.-33.*sin(clampf((x-136.)/108.,.0,1.)*PI)
			var run=sin(tr*34.)
			ring(x,y-21.,5.,6.,I)
			line([x-9.*run,y,x-1.,y-9.,x,y-15.,x+10.,y-11.,x+12.,y-14.],I)
			line([x-1.,y-9.,x+7.*run,y],I)
			line([x-2.,y-15.,x-11.,y-10.,x-12.,y-16.,x-2.,y-15.],R,3.)
		"case":
			line([37,45,241,43,253,126,50,133,37,45,46,15,217,9,241,43],I)
			line([51,52,234,50,242,118,61,124,51,52],T,1.6)
			line([90,132,96,140,141,139,144,130,143,117,94,120,90,132],I)
			line([116,18,164,17,167,34,117,35,116,18],L)
			for i in range(3):line([110+i*46,50,116+i*46,116],L,1.27)
			line([55,86,238,79],L,1.3)
			line([64,56,105,55,112,115,68,119,64,56],I)
			line([71,57,76,117,80,118,76,56],T)
			var x=159.+112.*(.5+.5*cos(t*2.4))
			var y=54.-13.*sin(t*2.4)
			line([x,y,x+70,y-3,x+72,y+19,x+2,y+26,x,y],R)
			line([x+16,y,x+18,y+24,x+22,y+23,x+21,y,x+16,y],R)
			for i in 3:ring(279+24*i,105,10.,14.,I)
			line([265,107,269,123,335,126,343,108],T)
		"post":
			line([44,108,50,66,174,66,184,110,44,108,45,122,183,123,184,110],I)
			line([93,66,94,52,133,53,134,66],I)
			line([31,43,190,43,185,54,36,55,31,43],T)
			line([54,35,161,24,181,33,71,41,54,35,60,25,162,14,161,24],R)
			ring(113.,88.,27.,17.,I)
			for i in 7:
				var a=i*.47+.169
				line([113+20*cos(a),88-12*sin(a),113+25*cos(a),88-16*sin(a)],L,1.83)
			var b=1.667+sin(t*2.65)*.94
			line([113,91,113+19*cos(b),88-13*sin(b)],R,2.6)
			ring(113.,91.,2.3,2.1,I)
			for i in 2:
				var x=213+i*68
				var y=42-i*9
				line([x,y,x+61,y,x+62,y+63,x,y+67,x,y],L)
				for j in 8:
					ring(x+j*7.5+5,y,1.2,1.4,L)
					ring(x+61,y+j*7.5+5,1.2,1.4,L)
				if i==0:
					line([x+6,y+20,x+22,y+27,x+31,y+39,x+40,y+21,x+54,y+12],T)
					line([x+8,y+51,x+52,y+48],I)
				else:
					line([x+8,y+48,x+18,y+28,x+29,y+22,x+41,y+23,x+53,y+45],R)
					line([x+7,y+51,x+20,y+52,x+50,y+48],I)
		"rain":
			umbrella(137.,76.,.931)
			for i in 3:
				var c=R if not i else I
				var x=255.+46.*i
				var y=88.-i*13.
				ring(x,y,18.,6.,c)
				line([x-18.,y,x-15.,y+20.,x-6.,y+24.,x+10.,y+23.,x+16.,y+21.,x+18.,y],c)
				var top=11.+fmod(t*57.+i*51.,y-18.)
				line([x+1.,top,x,top+7.],T)
		"light":
			# The light follows the turn of the top shard.
			line([24,103,28,87,61,85,61,107,27,106,20,101])
			line([61,85,79,77,81,111,61,107])
			line([85,92,186,92,186,39],R,2.8)
			line([168,107,204,78],T,5.4)
			line([299,35,304,109,351,114,346,34,295,34])
			line([327,36,330,108,326,68,300,65,348,71])
			var lit=sin(t*3.6)>.0
			line([171,26 if lit else 54,199,53 if lit else 25],T,5.1)
			line([186,39,338 if lit else 109,39],R,2.8)
			if lit:ring(323,49,14,11,R)
		"race":catwalk()
		"swallow":
			line([60,37,14,27,9,82,52,88,61,37,163,25,157,73,116,79],I,2.5)
			clock(87,64,39.,.09)
			for j in 10:line([154+j*12,55-2.5*j,159+j*12,54-2.5*j],R,1.6)
			for j in 3:flap(218+50*j,72-17*j+11.*sin(j*2.08+t*1.65))
			line([174,111,220,98,286,103,340,80],L,1.66)
			line([282,119,311,115],R,2.03)
		"route":
			box(76,38,178,88,L)
			box(56,21,187,91)
			house(69,39)
			line([128,91,133,94,152,94,151,56,192,56,193,82,216,82],R,2.95)
			for j in [0,1]:ring(151+j*42,56,4,4,R,1.6)
			pen(232+lean*3,91-lean)
			line([97,18,99,10,157,9,154,13],L,1.69)
		"cap":
			line([52,11,77,128,86,129,63,12,45,12],R)
			for j in [0,1]:
				var x=91 if j else 260+26*lean
				var y=51 if j else 96
				var c=R if j else I
				ring(x,y,36,25,c)
				ring(x,y,29,19,c,1.74)
				for v in 10:
					var dx=31*cos(v*PI/9.)
					var dy=24*sin(v*PI/9.)
					line([x+dx,y+dy+2,x+dx-2,y+dy+10],c,2.)
				arc(x,y,10.,.08,TAU-.56,c,1.87)
			line([206,74,129,68,146,59,129,68,140,79],L,2.)
		"keys":
			house(18,6)
			house(292,79)
			line([70,50,93,49,92,99,154,99,155,67,219,67,220,28,260,28,261,119,294,118],T,2.8)
			line([163,11,164,43,109,42,107,84],L)
			line([181,84,181,131,239,130,240,62],L)
			var y=49+50*fposmod(t*.41,1.)
			ring(94,y,5,5,R,4.3)
			ring(261,y+18,5,5,R,4.3)
			rings(317,36)
		"address":
			box(12,18,315,103)
			for z in 3:line([15,43+26*z,327,43+26*z],I,1.49)
			line([104,18,104,119,110,120,110,21],I,1.68)
			for j in 4:
				var x=30+j*4
				line([x,31+26*j,x+32+j*7,29+26*j,x+14,34+26*j],L,2.16)
			for j in 5:box(123+33*j,51,20,12,R,1.52)
			line([301,51,302,83,168,83,180,76,168,83,181,90],R,2.9)
			pen(254,127-3*lean)
		"proof":
			box(87,23,210,104,L)
			box(71,15,211,101)
			box(57,7,211,97)
			for j in 3:
				line([70,25+j*23,148+j*9,23+j*23,86,26+j*23],L,1.78)
				ring(187,24+j*24,5,5)
			ring(186,49,12,10,R,2.)
			clock(264,72,50.,lean*.12)
		"tray":
			line([74,76,31,114,45,122,327,120,332,111,281,74,246,78],I,2.)
			ring(152,58,76,14)
			ring(152,61,64,8,R,1.6)
			line([76,58,84,78,96,92,116,101,152,106,183,102,207,89,222,74,229,58])
			for j in 3:
				var x=121+31*j
				line([x,35,x+3+lean*4,26,x-4,19,x+lean*6,5],L,2.)
			line([250,26,261,67,298,102,269,63,255,26,250,26],R,2.3)
			line([269,23,295,102],R,2.3)
		"slip":
			for i in 3:desk(15+124*i,34+17*i,74.)
			line([13,121,81,118,83,88,159,89,172,126,264,129,300,113,296,125,300,113,288,109],L,2.)
			var x=91+118*fposmod(t*.41,1.)
			line([x,34,x+59,20,x+68,49,x+9,62,x,34,x+12,33,x+3,46],R,2.7)
			line([x+19,39,x+48,31],R,1.8)
		"phone":
			line([99,57,245,55,268,121,84,122,99,56],I)
			for y in 3:
				for x in 3:ring(137+x*35,71+y*18,8,5,I,1.9)
			line([58,26,91,11,200,8,275,20,295,33,288,56,243,46,237,33,115,31,101,48,63,54,58,26],I,3.36)
			for j in 12:ring(61+11.*sin(j*.48+lean*.43),56+j*6,9,5,R,1.66)
			line([51,121,65,134,85,127],R)
			rings(302,51)
		"chair":
			for k in [0,1,3,4]:chair(11+67*k,30+7*abs(k-2),L)
			ring(169,119,31,8,P,1.96)
			chair(148+lean*5,32+12*lean,R)
			line([158,5,160,15,154,8,150,16],R)
			line([206,105,211,112,205,129],R,1.7)
		"sketch":
			line([75,129,119,13,172,13,201,126,189,127,157,85,113,83,83,129,75,129])
			box(85,21,113,72)
			line([123,42,131,31,149,35,155,45,152,58,143,67,127,66,123,59,123,41],I,2.)
			line([105,80,129,71,145,77,153,68,179,81],I,1.7)
			line([116,64,118,38,129,27,148,28,161,39,162,66,148,53,143,42,117,54],R,1.7)
			pen(224-6*lean,89+9*lean)
			line([221,103,279,93,232,107,314,94],L,1.64)
		"bell":
			bicycle()
			rings(266,34)
		"duet":keyboard()
		"screen":
			box(71,10,216,120)
			box(87,21,150,94,I,3.)
			ring(262,50,10,10,R)
			ring(262,76,10,10)
			line([128,1,159,11,188,1],I,1.8)
			for j in 4:line([251,93+5*j,276,93+5*j],L)
			for j in 11:
				var y=25+fposmod(t*11.+j*8.,86.)
				line([90,y,234,y+2],P,1.7)
			box(137,34,46,73,R)
			ring(172,69,2,2,R)
			rings(306,63)
		"window":
			line([44,2,45,125,291,127,292,3],L,1.94)
			for y in [0,9,17]:
				line([60+y,29,83+y,10],L,1.64)
			bicycle()
			line([120,30,117,14,132,13,139,17,123,18],R,2.)
			line([301,14,296,124,354,123],T,2.1)
		"flower":
			for j in 8:
				u.draw_set_transform_matrix(at*Transform2D(j*PI/4.+lean*.058,Vector2(156,70)))
				line([0,-12,-18,-39,-18,-53,0,-63,17,-53,19,-39,0,-12],R)
				line([0,-19,-7,-46,1,-42,8,-49,0,-20],R,1.64)
				ring(0,-55,2,2,R)
			u.draw_set_transform_matrix(at)
			var a=11*lean
			line([233,36+a,290,66,326,113,290,70,237,96-a],I)
			line([239,96-a,293,65,327,20,290,65,233,36+a],I,2.)
			ring(229,33+a,13,14,I,3.)
			ring(229,103-a,13,14,I,3.)
			ring(292,65,3,3)
		"seats":
			box(49,48,113,45,L,2.)
			box(165,48,114,45,L,2.)
			for pt in [Vector2(78,29),Vector2(78,111),Vector2(165,111),Vector2(255,111)]:
				ring(pt.x,pt.y,18,14)
				ring(pt.x,pt.y,13,10,L,1.56)
			line([116,76,121,58,144,65,168,58,169,78,144,84,116,76,144,84,144,65],T,1.64)
			arc(203,48,39,PI*1.14,TAU-.23,R)
			line([232,28,243,41,245,26],R)
			for j in 5:line([304+j*9,32,293+j*9,57],L,1.43)
		"sew":
			line([53,91,53,25,86,18,221,31,238,99,192,99,185,67,151,58,91,53,87,87,52,92],I,2.85)
			box(28,107,226,18)
			ring(210,49,21,21,I,3.2)
			ring(210,49,13,13,L,2.)
			var x=210+cos(3*t)*15
			var y=49+sin(3*t)*15
			line([209,49,x,y],R,3.6)
			line([70,94,70,102+4*sin(3*t)],I,2.2)
			for j in 9:line([76+j*20,100+2.*sin(j),86+j*20,101+2.*sin(j)],R,2.49)
			ring(298,50,27,8)
			ring(298,112,27,7)
			for i in 6:line([273,61+i*8,322,50+i*8],R,2.34)
			line([273,52,273,113,323,113,323,50],I,1.8)
		"beads":
			box(54,10,253,112,I,3.3)
			line([56,49,306,48],I,3.48)
			for i in 7:
				var x=76+i*35
				var col=R if i==3 else I
				line([x,13,x,118],L,1.5)
				ring(x,21+(18*fposmod(t*.31,1.) if i==3 else 5),11,6,col,2.66)
				for j in 4:ring(x,113-j*12-(8 if i==3 else 0),13,5,col,2.05)
		"tick":
			for j in 2:
				var x=104+j*149
				var swing=sin(t*3.957+j*.8)*.41
				var offset=Vector2(sin(swing),cos(swing))*59.
				line([x-43,10,x-45,116,x+43,125,x+48,13,x-43,10],L,2.02)
				clock(x,45,33.,-1.6 if j else .07)
				var y=58+offset.y
				line([x,78,x+offset.x,y],I)
				ring(x+offset.x,y,10,11,R,3.54)
				arc(x,68,65.,1.11,1.96,T)
			line([165,65,174,60,174,68,185,65],R)
		"shoal":
			ring(165,85,90,39)
			ring(164,85,85,35,T,2.)
			line([242,64,329,11,336,16,251,74],T,3.1)
			for j in 7:
				var x=102+j*19
				var y=2.44*pow(float(j-3),2.)
				line([x,52+y,x+14,114-y],P,1.64)
			fish(136+42*lean,81+7*sin(2.*t),R)
			fish(40,32)
			line([245,102,266,108,315,100,361,102],L,2.)
			line([283,119,332,117],L,2.)
		"pods":
			line([64,38,60,90,81,114,118,118,138,107,144,78,136,33,114,56,89,53,63,38])
			line([64,40,46,78,52,84,62,79,64,40,77,64],I,2.)
			line([132,37,149,61,159,79,148,79,139,65],I)
			for j in [81,122]:ring(j,79,3,4,I,4.32)
			ring(101,89,6,4,I,3.34)
			line([89,98,95,102,101,97,101,92,101,97,109,103,117,99],I)
			for i in 3:
				var x=182+i*45
				var y=97-25*(i%2)
				line([x,y,x+11,y-29,x+38,y-45,x+32,y-22,x+19,y-5,x,y],T,2.4)
				for j in 3:ring(x+j*8+8,y-j*11-9,4,3,L)
			rings(313,46)
			ring(322,114,12,6,R)
			for i in 3:ring(312+i*9,102-5*(i%2),2,3,R,3.1)
		"water":
			line([25,126,71,112,86,91,95,90,92,107,79,118,26,131],I,3.)
			for i in 4:arc(197,124,105-i*7,PI+.34,TAU-.15,[R,T,I,L][i],2.45)
			for n in 5:
				var x=241+n*25
				var y=106+7*sin(float(n))
				line([x-8,y-16,x-3,y-18,x+2,y-8,x+8,y-21,x+14,y-20,x+2,y,x,y+17],T,2.27)
				line([x-8,y+17,x+11,y+16],L)
			ring(61,32,13,14,R)
			for j in 9:
				var a=Vector2.from_angle(TAU*j/9.)
				line([61+20*a.x,32+20*a.y,61+29*a.x,32+29*a.y],R,1.96)
		"tape":
			box(11,10,335,121,I,2.86)
			for i in range(16):
				box(17+i*20.4,17,10,6,L,1.43)
				box(17+i*20.4,114,10,6,L,1.46)
			for i in 3:
				var x=17+i*110
				box(x,30,103,75,I,1.62)
				line([x,86,x+31,68,x+57,82,x+81,69,x+99,84],L,1.78)
				for j in 3:line([x+16+j*19,97,x+26+j*19,96],L,1.43)
				if i==0:fish(66,61)
				elif i==1:house(148,49)
				else:flap(287,57)
				if int(t*.82)%3==i:box(x-1,28,106,80,R,3.1)
		"ferry":
			line([89,72,222,75,200,109,124,110,92,73,225,72,184,91,141,89,92,73])
			line([150,71,179,17,181,72,149,72],T)
			for i in 13:
				var x=9+i*26
				var y=112+5*sin(t*1.7+i)
				line([x,y,x+11,y+5,x+23,y],L)
			fish(278+lean*11,96+6*sin(t),R)
			ring(304,36,19,19,P,2.99)
			flap(40,43)
		"plane":
			for i in 18:
				var x=i*13.
				var y=87+17*sin(i*.57)
				line([x+4,y,x+11,y+5*cos(i*.57)],L,1.8)
			var x=230+lean*11
			var y=63+6*sin(t*1.53)
			line([x,y,x+100,y-48,x+52,y+42,x+23,y+13,x+17,y+18,x+17,y+3,x,y],I,2.54)
			line([x+19,y+4,x+100,y-48,x+24,y+15,x+18,y+37,x+17,y+7],R)
			line([x+18,y+38,x+37,y+27],R,2.1)
			flap(123,29,L)
			flap(69,41)
		"tap":
			box(88,6,184,119,L,2.66)
			line([180,7,180,124,190,124,190,7,184,7],I,3.04)
			for j in [109,114,125,211,217]:line([j,58,j+24,29],P,1.57)
			for j in [0,1]:
				var x=153+j*65
				ring(x,82,4,3,R,3.8)
				ring(x,82,13,12,R,2.34)
				arc(x,82,15.+9*fposmod(t-j*.36,1.9),-2.8,2.53,L,1.85)
			line([12,78,41,79,53,54,56,93,62,77,80,79],I)
			line([282,76,303,78,308,50,314,91,320,79,356,81],I)
		"shot","again":
			box(58,30,215,88,I,2.9)
			line([122,27,139,9,198,11,219,28,122,29],I,3.)
			box(79,19,32,12,R,2.15)
			box(222,42,38,21,T,2.63)
			ring(160,77,54,49,I,3.)
			ring(159,77,43,37,L,2.)
			ring(162,77,31,27,R if id=="shot" else T,3.)
			ring(149,68,9,7,L,1.48)
			for i in 4:line([296+i*16,22,282+i*12,42],R)
			if id=="again":clock(310,91,35.,lean*2.)
		"ducklings":
			for i in 2:
				var y=103-26*i
				line([11,y,53,y-4,89,y+1],P)
			for i in 3:
				var x=68+i*76+lean*10
				var y=87+sin(t*6.52+i*1.14)*4.
				ring(x,y,28,16,T)
				ring(x-17,y-19,12,12,I)
				line([x-29,y-22,x-43,y-16,x-28,y-14],R)
				ring(x-21,y-22,1.5,1.5,I,2.81)
				line([x-8,y+16,x-9+lean*6,y+26,x-14+lean*6,y+28],R)
				line([x+9,y+16,x+7-lean*6,y+24,x-lean*6,y+25],R)
			line([275,26,277,81,282,95,322,88,351,92,335,28],L)
			line([284,34,280,84,294,86,297,36],T)
			line([262,25,287,28,352,26],I)
			for i in 3:line([281+i*23,18,279+i*23,34],R)
		"palms":
			for j in 5:
				var y=22+j*23
				for k in 3:
					var x=47+k*116-31*fposmod(t*.47-j*.26,1.)
					line([x,y,x+25,y+2,x+48,y-1],P,1.86)
			for s in [-1,1]:
				var x=183+s*(26+lean*6)
				var path=[]
				for lap in [[1,112],[-16,89],[-20,52],[-22,36],[-14,32],[-10,54],[-6,15],[0,16],[1,47],[8,10],[14,11],[13,52],[21,26],[28,28],[24,68],[41,57],[47,62],[35,79],[27,89],[30,114]]:
					path+=[x+s*lap[0],lap[1]+s*lean*2]
				line(path,T,2.42)
				line([x+s*22,71,x+s*12,78,x+s*10,87],L,1.7)
				line([x+s*2,103,x+s*18,100,x+s*27,102],T,2.)
			var x=189+48*sin(t*1.19)
			var y=55+14*cos(t*2.38)
			var flap=sin(t*12.)*4.
			line([x-24,y,x-14,y-7,x-3,y-8,x+17,y-1,x+26,y-8+flap,x+26,y+7+flap,x+17,y+1,x-4,y+8,x-14,y+7,x-24,y],R,2.72)
			ring(x-14,y-2,1.43,1.42,R,2.48)
			line([x-8,y-6,x-6,y-1,x-8,y+6],R)
		"willow":
			for i in 5:
				var y=25+21*i
				for j in 3:
					var x=52+j*105-32*fposmod(t*.549+i*.784,1.)
					line([x,y,x+30,y+1,x+52,y-2],P,1.81)
			for i in 3:
				var x=85+i*96
				var dy=(1 if i!=1 else -1)*(.697+.303*lean)*15
				line([x-33,79+dy,x+26,78-dy,x+32,67-dy,x-26,68+dy,x-33,79+dy],I,2.66)
				ring(x-22,73+dy,2,2,R,3.732)
			var j=fposmod(t*.177,1.)
			var x=327-292*j
			var y=56+19*sin(j*PI*3.22)
			line([x-29,y+1,x-7,y-11,x+12,y-2,x+29,y+2,x+8,y+10,x-3,y+9,x-29,y+1],R)
			line([x-23,y,x+39,y+2],R)
		"whitepaw":
			var y=13+lean*4.
			line([53,100,70,61,84,52,78,y,107,48,144,45,187,61,175,91,159,112,109,116,62,110,53,100],I,2.67)
			line([173,58,188,45,215,74,222,92,190,83,180,79],I,2.81)
			for x in [93,146]:arc(x,81,9,.26,2.91,I,3.)
			line([93,112,94,98,103,90,127,90,136,98,139,115],T,2.12)
			line([106,98,122,97,119,104,111,104,106,98],I,4.)
			line([115,104,115,109,120,111],R,1.57)
			line([173,53,216,29,268,32,293,48,316,79,322,101,286,118,194,115],T)
			ring(208,108,42,14,T)
			line([190,109,186,119,202,119],T)
			arc(319,y+39,28,-1.203,.543,R,2.)
			arc(319,y+39,36,-1.203,.543,L,1.89)
		"scale":
			ring(177,83,43,43,I,2.87)
			ring(177,83,36,36,L,1.83)
			line([174,86,184+lean*20,60],R,3.25)
			line([104,32,254,30,237,46,120,45,104,32],I,2.51)
			box(131,14,77,15,T)
			box(165,4,52,10,L)
			for i in 3:box(41+i*4,68+i*19,79-i*3,16,L)
			pen(259,115)
		"chalk":
			box(33,13,290,110)
			for i in 4:
				var y=34+22*i
				line([53,y,62,y-7,81,y+4,138,y-3,163,y+2,188,y-1,209,y+1,222,y-3,237,y],I if i==2 else P,2.42)
				if i!=2:line([75,y,282,y+2],L,1.74)
			line([55,84,108,83,166,86,244,82,216,86],R)
			var x=259+lean*16
			line([x,32,x+31,19,x+59,82,x+29,97,x,32,x+31,96,x+26,100,x-6,38,x,32],T,2.44)

func chalk(canvas,id,base,when,offset,amount):
	u=canvas
	t=when
	lean=sin(t*1.61)
	at=base*Transform2D(-.067,Vector2.ONE*amount,.0,offset)
	u.draw_set_transform_matrix(at)
	sheet(id)
	u.draw_set_transform_matrix(base)
	u=null

func draw(canvas,id,base,when):
	u=canvas
	t=when
	lean=sin(t*1.61)
	at=base*Transform2D(-.039,Vector2(79,180))
	u.draw_set_transform_matrix(at)
	sheet(id)
	u.draw_set_transform_matrix(base)
	u=null
