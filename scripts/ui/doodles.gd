extends RefCounted
# Lines in the inside cover of the exercise book. Shapes are shared by the
# hem, place names and the near map. 48×46 is a loose drawing grid.
static func move(u,points,c,w,t):
	var pts=PackedVector2Array()
	for i in range(0,points.size(),2):
		pts.append(t*(Vector2(points[i],points[i+1])-Vector2(24,23)))
	u.draw_polyline(pts,c,w,true)

static func oval(u,p,rad,c,w,t):
	var pts=PackedVector2Array()
	for j in 22:
		var a=j*TAU/21.
		pts.append(t*(p-Vector2(24,23)+Vector2(cos(a)*rad.x,sin(a)*rad.y)*(1.+.027*sin(a*4.3+p.x))))
	u.draw_polyline(pts,c,w,true)

static func mark(u,id,where,tint,sz=.8,rotation=-.108):
	var t=Transform2D(rotation,Vector2.ONE*sz,0.,where)
	var w=clampf(sz*1.91,1.12,2.478)
	var ink=Color(tint,tint.a*.684)
	var lines=[]
	var small=[]
	match id:
		"Ride":
			lines=[[4,14,44,11,43,17,40,20,44,23,44,33,5,35,4,29,7,26,4,24,4,14],[31,12,33,34]]
			small=[[11,20,26,19],[12,26,22,25],[36,17,38,30]]
		"Pen","Stub":
			lines=[[5,36,10,26,37,6,43,13,16,33,5,36],[9,26,16,34],[32,12,37,17]]
			small=[[19,25,33,15],[24,9,35,1,39,7] if id=="Pen" else [20,20,26,25]]
		"Chalk":
			lines=[[2,30,25,9,31,15,8,36,2,30],[12,33,35,12,40,17,18,39,12,33],[22,37,34,29,40,36,29,43,22,37],[13,19,29,35]]
			small=[[11,20,28,37]]
		"Daily":
			lines=[[19,16,14,6,17,3,28,3,31,8,25,18],[9,14,39,15,38,40,7,40,9,14],[9,24,32,23]]
			small=[[14,27,23,27],[13,34,32,33],[34,19,38,19]]
		"Cap","Change":
			oval(u,Vector2(23,22),Vector2(16,15),tint,w,t)
			oval(u,Vector2(24,22),Vector2(14,13),ink,1.,t)
			if id=="Cap":
				lines=[[24,11,26,19,34,19,27,23,29,31,23,26,16,31,19,23,13,19,21,19,24,11]]
				small=[[6,25,7,31,11,32,12,35,18,36,20,39,23,38,27,39,32,36,36,35,36,32,41,27,39,21]]
			else:lines=[[17,17,30,14],[22,16,21,27],[16,22,29,21,28,27],[15,29,30,27]]
		"Key":
			oval(u,Vector2(33,13),Vector2(7.,7.),tint,w,t)
			lines=[[27,16,6,34,11,40,15,37,14,35,18,33,21,35,23,32,20,29,31,19],[35,7,43,4,40,15,46,17]]
			small=[[31,7,35,4,42,8,41,14],[14,28,21,24]]
		"Meal","Note","Rubber":
			lines=[[6,13,42,11,43,32,8,35,6,13]]
			small=[[7,19,42,18],[12,25,24,24],[13,29,28,28]]
			if id=="Rubber":
				lines+=[[6,13,3,18,5,39,8,35],[5,39,39,36,43,32],[15,13,16,34],[33,13,35,32]]
				small=[]
			if id=="Note":small.append([27,11,30,34])
		"Tape":
			lines=[[5,9,42,10,44,35,6,35,5,9],[12,34,14,30,34,30,37,34]]
			for x in [17,31]:oval(u,Vector2(x,23),Vector2(3.6,3.6),tint,w,t)
			small=[[10,14,37,15],[19,23,26,23]]
		"Sugar":
			lines=[[12,22,14,16,26,12,35,18,33,26,20,32,15,30,12,22],[13,22,3,21,5,33,14,27],[32,15,39,6,45,19,34,19]]
			small=[[14,17,20,31],[25,13,33,25],[7,25,13,24]]
		"Film":
			lines=[[8,13,27,8,37,13,37,33,16,38,7,34,8,13],[8,13,15,18,15,37],[16,18,37,13],[20,8,20,5,26,5,26,9]]
			small=[[19,22,34,19],[28,22,29,31],[20,34,34,31]]
		"Shuttle":
			lines=[[10,25,15,12,23,4,31,5,39,11,44,20,24,35,10,25],[11,24,8,32,10,37,16,40,23,35],[16,13,33,26]]
			small=[[16,27,30,5],[20,31,37,11],[12,33,17,36]]
		"Plane":
			lines=[[2,22,45,5,28,39,17,26,2,22],[17,26,45,5,20,30,18,36,16,36,17,26]]
		"Umbrella":
			lines=[[6,22,9,13,20,6,32,8,41,14,43,22,36,20,30,23,23,19,14,23,6,22],[24,3,23,36,20,40,16,39,14,36]]
			small=[[14,21,15,13,19,8],[29,8,33,17,33,21]]
	for path in lines:move(u,path,tint,w,t)
	for path in small:move(u,path,ink,maxf(.84,w*.681),t)
