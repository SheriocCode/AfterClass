extends RefCounted
# A margin in the class exercise book. All strokes use the map's own
# coordinates. Nothing here handles input or changes the selected memory.
var paper
var clock=.0
const BACK=Color("a5bcb141")
const LEAD=Color("c3cdb7a8")
const MILK=Color("d6dac9c8")
const CHALK=Color("ebdab899")
const LIGHT=Color("face8ce9")
const INK=Color("213137d4")
const TILE=Color("b27d61c9")

func trail(a,c=LEAD,w=1.38):
	var pts=PackedVector2Array()
	for i in range(0,a.size(),2):
		pts.append(Vector2(a[i],a[i+1]))
	paper.draw_polyline(pts,c,w,true)

func patch(a,c=INK):
	var pts=PackedVector2Array()
	for i in range(0,a.size(),2):pts.append(Vector2(a[i],a[i+1]))
	paper.draw_colored_polygon(pts,c)

func circle(x,y,r,c=LEAD):
	paper.draw_arc(Vector2(x,y),r,0.,TAU,29,c,1.43,true)

func bar(x,y,w,h,c=LEAD):
	paper.draw_rect(Rect2(x,y,w,h),c)

func lamp(x,y,f):
	var c=Color(LIGHT,.32+.26*sin(clock*.95+f))
	bar(x-1,y,5,6,c)
	bar(x,y+1,3,4,LIGHT)

func roofs(x,y,n,lit=1,drift=true):
	# Two brick piers, stacked tiles and a house number over the door.
	for i in n:
		var a=x+i*45.
		var h=24.+sin(i*2.65)*3.
		patch([a,y,a,y-h,a+39.,y-h-1,a+40,y])
		if drift and i==0:
			bar(a+29.,y-h-17,5,17,LEAD)
			var p=PackedVector2Array()
			for k in 25:
				p.append(Vector2(a+32-k*.57+sin(k*.291-clock*1.27)*k*.16,y-h-18.-k*1.17))
			paper.draw_polyline(p,Color(MILK,.4),2.,true)
		var z=y-h
		trail([a-3,z+2,a+6,z-8,a+34,z-9,a+42,z+1,a-3,z+2,a+1,y,a+40,y,a+40,z+1],MILK,1.41)
		for j in range(2,8):trail([a+4*j,z-6,a+4*j-3,z-1],CHALK)
		bar(a+5,z+6,3,h-6,TILE)
		trail([a+10,y,a+10,z+7,a+20,z+6,a+20,y])
		bar(a+22,z+6,2,h-7,TILE)
		for j in 2:
			bar(a+26+5*j,z+6,4,10,BACK)
			if i==lit:lamp(a+27+5*j,z+8,x)
		if i%2==1:
			trail([a+39,z+2,a+39,z+16],CHALK)
			paper.draw_circle(Vector2(a+39,z+13),4,TILE,true,-1.,true)

func tree(x,y,h,summer=false):
	trail([x+1,y,x-1,y-h*.52,x+1,y-h,x+3,y-h*.44,x+3,y],LEAD)
	for i in 6:
		var side=1.-2.*(i%2)
		var a=x+side*(.253-.021*i)*h
		var b=y-h*(.69+i*.062)
		trail([x+1,b+h*.244,a-3*side,b+5,a+side*3,b-7],LEAD,1.04)
		trail([a,b+1,a-1,b-8],BACK)
		if summer:
			paper.draw_circle(Vector2(a,b+3.),h*(.154-.047*sin(i)),Color("839c8568"),true,-1.,true)
			trail([a-6,b-1,a-2,b-7,a+2,b-3,a+7,b-5],LEAD)

func wires(a,b,y,dip):
	for x in [a,b]:
		bar(x,y,2,329-y,LEAD)
		trail([x-8,y+5,x+8,y+4,x+1,y+11,x-8,y+5],LEAD)
		for j in [-5,4]:bar(x+j,y+1,2,4,MILK)
	for j in 2:
		var path=PackedVector2Array()
		for k in 41:
			var t=k*.025
			path.append(Vector2(lerpf(a,b,t)+4.-j*9.,y+1.+(dip+j*4.)*4.*t*(1.-t)))
		paper.draw_polyline(path,Color(MILK,.63),1.1,true)

func school(x,y,lit,flag=true):
	patch([x,y,x+1,y-47,x+71,y-48,x+71,y-61,x+122,y-62,x+123,y-47,x+208,y-46,x+207,y])
	trail([x,y,x+1,y-49,x+72,y-50,x+72,y-64,x+123,y-63,x+123,y-49,x+209,y-47,x+208,y,x,y],MILK)
	for i in 3:
		var z=y-14-14*i
		trail([x,z+11,x+73,z+10,x+73,z-3],LEAD)
		trail([x+124,z-3,x+124,z+9,x+208,z+10],LEAD)
		for j in 16:
			if j>5 and j<10:continue
			var a=x+7+12.48*j
			bar(a,z,7,7,LEAD if j%5 else BACK)
			bar(a+2,z,1,7,INK)
			if i==2 and j==lit:lamp(a+1,z,.257*j)
	circle(x+97,y-46,10,MILK)
	trail([x+91,y-49,x+97,y-46,x+97,y-54],CHALK)
	trail([x+85,y,x+85,y-21,x+107,y-22,x+107,y],MILK)
	bar(x+96,y-21,2,20,LEAD)
	if flag:
		var t=sin(clock*1.83)*2.
		bar(x+30,y-73,1,26,LEAD)
		patch([x+31,y-72,x+42,y-70,x+53,y-71+t,x+53,y-60+t,x+42,y-58,x+31,y-61],TILE)

func bridge(x,y):
	trail([x-21,y-2,x+29,y-12,x+103,y-13,x+152,y-2],MILK,2.)
	for i in 10:
		var a=x+i*14.
		var b=y-5-minf(i,9-i)*2.26
		trail([a,b+1,a,b-12,a+14,b-(14 if i<4 else 10)])
	for i in 3:paper.draw_arc(Vector2(x+24+41*i,y+5),15,PI,TAU,15,LEAD,2.,true)
	for i in 6:
		var r=x+25*i+sin(clock*.74+i)*4.-24.
		trail([r,y+6+i%3*4,r+29,y+6+i%3*4],BACK,1.12)

func bus(x,y):
	patch([x,y-33,x+80,y-33,x+87,y-26,x+87,y-2,x,y])
	trail([x,y,x-1,y-32,x+7,y-35,x+76,y-35,x+87,y-28,x+88,y-1,x,y],MILK,1.9)
	for i in 7:
		bar(x+3+12*i,y-27,9,10,Color("cfb987a8") if i in [2,3] else LEAD)
		if i in [2,3]:paper.draw_circle(Vector2(x+9+12*i,y-19),3.3,INK)
	trail([x,y-9,x+66,y-9,x+66,y-28],TILE,3.)
	for i in [14,69]:
		paper.draw_circle(Vector2(x+i,y),7,INK,true,-1.,true)
		circle(x+i,y,6,MILK)
	bar(x+85,y-8,4,4,LIGHT)

func hill(y,phase):
	var line=PackedVector2Array()
	for k in 107:
		var x=54.+k*9.41
		line.append(Vector2(x,minf(324.,y+sin(k*.219+phase)*14.+cos(k*.071)*17.+sin(k*.61)*4.+sin(k*1.054)*1.7)))
	paper.draw_polyline(line,BACK,1.42,true)
	line.append(Vector2(1056,327))
	line.append(Vector2(53,327))
	paper.draw_colored_polygon(line,Color("879f9510"))

func draw(u,theme,t,active):
	paper=u
	clock=t
	var snow=theme=="snow"
	var dark=theme in ["snow","evening","factory","night"]
	hill(280.,.389)
	hill(294.,2.534)
	var sun=Vector2(836,264)
	if theme in ["lane","village","river"]:sun.x=283
	if theme=="night":sun.x=536
	if dark:
		paper.draw_circle(sun,15.,Color("ebe3b677"),true,-1.,true)
		circle(sun.x,sun.y,19.,Color(MILK,.22))
	else:
		paper.draw_arc(sun,20.,-2.9,1.014,39,CHALK,2.,true)
		for k in 5:
			var x=sun.x+5-k*6.
			bar(x-39.,sun.y+5.+k*4,44,1,LEAD)
	for i in range(4):
		var x=(240. if sun.x>340. else 650.)+i*21+sin(clock*.31+i)*3.
		var y=257.+sin(i*2.32)*8.
		var wing=5.+cos(clock*1.836+i)*1.431
		trail([x-wing,y-3,x-1,y-1,x+1,y+2,x+4,y-2,x+wing+3,y-4],LEAD,1.28)
	match theme:
		"snow","village","river":
			roofs(103.,329.,3,1,snow)
			tree(261.,329.,53.,not snow)
			bridge(345.,325.)
			tree(556.,327.,66.,not snow)
			roofs(597.,327.,4,2,snow)
			wires(587.,788.,260.,24.)
			tree(873.,329.,47.,not snow)
			tree(899.,329.,57.,not snow)
			if snow:
				paper.draw_circle(Vector2(908,321),10,MILK,true,-1.,true)
				paper.draw_circle(Vector2(909,307),7,MILK,true,-1.,true)
				bar(901,300,17,4,TILE)
				for j in 64:
					var p=Vector2(73+fposmod(j*131.+t*8.,950.),242.+fposmod(t*8.+j*29.17,86.))
					paper.draw_circle(p,1.+fmod(j,3)*.2,Color(LEAD,.351),true,-1.,true)
			else:bus(922.,327.)
		"lane":
			roofs(102.,328.,2,1,false)
			tree(215.,328.,71.,true)
			bridge(267.,326.)
			wires(477.,751.,252.,29.)
			for i in 3:
				var x=499.+i*78
				var z=269.+i%2*7.
				patch([x,328,x,z,x+70,z-2,x+70,328])
				trail([x,328,x,z,x+70,z-2,x+70,328,x,328],MILK)
				bar(x+3,z+2,64,10,[TILE,CHALK,LEAD][i])
				for j in 5:bar(x+12+j*10,z+4,5.61,6.,INK)
				for j in [6,41]:
					bar(x+j,z+18,22,15,LEAD)
					bar(x+j+10,z+18,2,15,INK)
					bar(x+j,z+24,22,1,INK)
				trail([x+27,328,x+27,z+17,x+40,z+18,x+40,328],MILK)
				if i==1:lamp(x+33,z+23,.34)
				for k in range(6):
					var v=x+11*k
					trail([v,z+1,v+8,z-5,v+15,z+1],LEAD,1.36)
			# Wooden carrier with the two crates and an awning.
			trail([816,319,804,289,854,288,867,317,816,319],MILK,1.56)
			trail([805,306,865,306],TILE,6.84)
			trail([798,290,803,284,853,282,861,289],TILE,3.59)
			trail([863,316,891,316,887,300,894,301,903,320],MILK,2.09)
			circle(829,320,8,MILK)
			circle(899,320,8,MILK)
			tree(945.,328.,64.,true)
			tree(975.,329.,82.,true)
		"factory","evening":
			wires(92.,328.,252.,23.)
			roofs(108.,328.,3,2,false)
			roofs(379.,327.,3,1,false)
			for k in 3:
				var x=548.+k*43.
				trail([x,327,x+1,294,x+38,277,x+39,296,x+43,294,x+43,327,x,327],MILK,1.71)
				for i in 4:bar(x+6+i*8,304,5,9,BACK if k==1 else LEAD)
			for k in 2:
				var x=681.+k*21
				trail([x,327,x+2,247+k*11,x+9,247+k*11,x+11,327],LEAD,1.85)
				for i in 4:bar(x+2,251+k*11+i*13,8,5,TILE)
			tree(764.,327.,64.,theme=="lane")
			roofs(801.,328.,4,0,true)
			tree(997.,329.,76.,theme=="lane")
		_:
			tree(118.,327.,70.,not dark)
			tree(158.,327.,54.,not dark)
			roofs(194.,327.,3,1,false)
			school(404.,328.,3 if dark else 12)
			tree(643.,328.,53.,not dark)
			tree(663.,328.,63.,not dark)
			wires(727.,976.,259.,27.)
			if theme=="road":bus(791.,327.)
			else:roofs(786.,329.,3,1,dark)
	for i in range(10):
		var a=76.+i*96.
		trail([a,331,a+63,330,a+91,332],BACK,1.)
	# The little mark above a scene is the point touched by the pencil.
	trail([active.x-8,324,active.x,334,active.x+7,323],LIGHT,2.14)
	paper=null
