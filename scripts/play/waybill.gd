extends RefCounted
# The first and last dots are fixed. Only the two optional bends are saved.
# A bit describes the paper under the pen at the instant the point was made.
const CHOICES=[7,10,5,4,1,2,0]
# Name, an actual stop, pin, lettering offset, pencil note.
const PLACES=[
	["县中站","stop bus",Vector2(778,526),Vector2(10,63),"听见刹车声就得跑。"],
	["后街","ride palace racks dub snack",Vector2(446,605),Vector2(-12,51),"下坡。两家理发店挨着。"],
	["东门","father camera goodbye",Vector2(692,419),Vector2(59,9),"从这儿出去才算放学。"],
	["三班","newmate blink duty proof rank monday",Vector2(440,310),Vector2(-19,-29),"靠窗第三排。"],
	["年级组","slip girl podium window return",Vector2(560,235),Vector2(-4,-31),"走廊那头就是办公室。"],
	["大操场","soda player roll stand",Vector2(170,402),Vector2(61,9),"绕五圈，就够一节早读。"],
	["宿舍","dorm",Vector2(145,207),Vector2(-7,-27),"一楼三盏灯，三楼一盏灯。"],
	["一食堂","breakfast",Vector2(337,194),Vector2(-9,-24),"门口常年停着辆三轮。"],
	["教学楼","exhibit bags swipe walkout blackrag raincheck lastdesk",Vector2(487,435),Vector2(2,47),"往上两层，往前四年。"],
	["河湾村","snowcut nightline firelight village apricot hill",Vector2(878,177),Vector2(-12,-35),"末班车往回开，还得再换一趟。"],
	["西楼","",Vector2(153,305),Vector2(-24,-32),"雨天，窗户上有字。"]]
const ANSWERS={
	7:"那只花猫跟了咱俩一段。一听打饭的勺子响，就回去了。",
	10:"她说西楼的表慢五分钟。绕过去看了眼，慢了七分。",
	5:"我往里圈抄了条近道。她偏绕最外面一圈。",
	4:"路过年级组，咱俩一齐把手背到身后。又没拿什么。",
	1:"她非说后街有两家理发店。我说是一家，开了俩门。",
	2:"门房大爷又问谁的车没气了。小满说，今天就想走走。"}
static func valid(way):
	if not way is Array or way.size()!=2 or not way[0] is Array or not way[1] is int:return false
	var dots=way[0]
	if dots.size()>2 or way[1]<0 or way[1]>=(1<<dots.size()):return false
	for point in dots:
		if not point is int or point==0 or point not in CHOICES or dots.count(point)>1:return false
	return true

static func sheet(way,office=false):
	var path=[3]
	for i in way[0].size():
		if not office or (way[1] & (1<<i)):path.append(way[0][i])
	path.append(0)
	return path

static func sentence(points,link="、"):
	var names=PackedStringArray()
	for point in points:names.append(PLACES[point][0])
	return link.join(names)

static func hidden(way):
	var shown=sheet(way,true)
	for point in way[0]:
		if point not in shown:return point
	return -1

static func voice(g,id):
	var r=g.read
	if not r.has("pouch_way"):return
	var way=r.pouch_way
	if id=="podium":
		# Only the marks on the school's sheet can be read back here.
		var record=sentence(sheet(way,true),"，")
		var aside=["周远|讲台抽屉没关严。露出来一沓蓝字，最上头是我的。","周远|"+record+"。","赵小满|哎，你把它翻过去。今天我当家长。"]
		g.timeline=g.timeline.slice(0,1)+aside+g.timeline.slice(1)
	if id=="lastdesk":
		var kept=hidden(way)
		var note="周远|十月十三日。她把回去的路多画了一趟。"
		if kept!=-1:note="周远|那张交上去的表里，可没写咱们还去了"+PLACES[kept][0]+"。"
		g.timeline.insert(1,note)
	if id=="monday" and 1 in way[0]:
		g.timeline.insert(1,"赵小满|上次说的那两家，进去问过了。是两兄弟，各干各的。")

# Hand-drawn shortcuts between the two gates, yard and school buildings.
# Bend around the inked place names. A segment can also be walked in reverse.
const LANES={
	307:[378,295,356,233],
	310:[377,329,261,308],
	305:[369,340,324,364,186,358],
	304:[512,308,574,273],
	301:[373,346,338,412,305,493,319,527],
	302:[477,339,569,348,620,399],
	300:[502,318,590,345,620,422,682,456,737,498],
	710:[278,231,245,268,205,284],
	705:[313,253,309,324,282,353,181,361],
	704:[375,219,444,230,508,244],
	701:[326,263,315,344,335,418,309,494,341,540],
	702:[337,267,354,326,488,345,601,373,637,403],
	700:[339,265,373,349,514,363,571,398,610,467,718,504],
	1005:[136,348,152,383],
	1004:[241,299,311,282,379,235,465,240],
	1001:[152,353,127,405,149,448,268,469,316,537,385,571],
	1002:[267,319,327,343,474,348,577,379,624,401],
	1000:[261,313,315,367,357,490,421,529,590,508,667,476,725,526],
	504:[189,358,309,353,384,330,503,314,567,272],
	501:[202,442,304,524,366,562],
	502:[215,453,306,461,368,382,554,376,602,402],
	500:[189,444,310,506,370,520,557,509,602,486,675,493],
	401:[587,267,559,351,574,416,545,491,516,561],
	402:[601,256,604,338,650,405],
	400:[607,266,620,361,657,425,728,502],
	102:[563,563,598,509,626,471],
	100:[556,567,628,578,709,503],
	200:[699,475,736,499]}
static func road(points):
	var bends=[PLACES[points[0]][2]]
	for j in range(1,points.size()):
		var a=points[j-1]
		var b=points[j]
		var reverse=CHOICES.find(a)>CHOICES.find(b)
		var stops=LANES[(b*100+a if reverse else a*100+b)]
		for k in range(stops.size()/2):
			var i=stops.size()-2-k*2 if reverse else k*2
			bends.append(Vector2(stops[i],stops[i+1]))
		bends.append(PLACES[b][2])
	return bends

static func path(points,offset=Vector2.ZERO):
	var trace=PackedVector2Array()
	var before
	for bend_at in road(points):
		var pos=bend_at+offset
		if before!=null:
			var reach=before.distance_to(pos)
			var normal=(pos-before).orthogonal().normalized()
			var bend=minf(13.5,reach*.038)
			var n=maxi(6,roundi(reach/12.5))
			for j in range(1,n):
				var t=float(j)/n
				var curve=sin(t*PI)*bend*(.48+.52*sin(t*TAU+.77))
				trace.append(before.lerp(pos,t)+normal*(curve+sin(t*reach*.167)*.827))
		trace.append(pos)
		before=pos
	return trace

static func trace(u,way):
	var pair=path(sheet(way),Vector2(-2.8,3.8))
	u.draw_polyline(pair,Color("15242cc8"),6.44,true)
	u.draw_polyline(pair,Color("a8cfdf"),2.42,true)
	u.draw_polyline(path(sheet(way),Vector2(1.4,-2.3)),Color("fbab8edb"),1.89,true)
	var back=path([0,2],Vector2(3.5,-1.2))
	u.draw_polyline(back,Color("f9a184db"),1.88,true)
	u.draw_polyline([back[-1]+Vector2(-6,20),back[-1]+Vector2(0,10),back[-1]+Vector2(6,18)],Color("f9a184db"),1.84,true)
	for point in way[0]:
		var p=PLACES[point][2]
		u.draw_arc(p,12.3,-.6,5.2,25,Color("fdce9ad1"),1.84,true)
