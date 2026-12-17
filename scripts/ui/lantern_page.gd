extends RefCounted
# Browsing the dorm ceiling never replaces the story the player kept.
const LIGHT=preload("res://scripts/play/jar_light.gd")
const CAPTIONS=[
	"等表弟长高，还能穿一夏天。",
	"那晚整条街就王杰一辆车。",
	"食堂门口真能看见三楼吗？"]
var pick=-1
var places=[]
var time=.0

func open(r,last=-1):
	places.clear()
	pick=-1
	time=.0
	for i in 3:
		if r.get("jar_mask",0) & (1<<i):places.append(i)
	if places.is_empty():return
	pick=LIGHT.TAG.find(r.get("jar_seen",""))
	if pick not in places:pick=places[0]
	if last in places:pick=last

func change(g,by):
	if places.is_empty():return
	pick=places[posmod(places.find(pick)+by,places.size())]
	time=.0
	g.snd.fx("tin",-22.,.906+.087*pick,null,true)

func facade(b):
	var pine=Color("314c4d")
	var chalk=Color("c6ceb6")
	var cold=Color("809f9a")
	var warm=Color("efb46d")
	var glow=Color("efd78e")
	var dark=Color("162e35")
	# The lit window faces the canteen. Aim two floors below the water tank.
	b.flat([487,549,486,488,605,479,636,496,636,547,592,553],pine)
	b.flat([605,480,637,496,636,547,605,553],dark)
	b.strokes([487,550,486,489,605,480,636,496,636,547,606,553,487,550],cold,2.)
	b.flat([482,489,482,483,604,474,640,492,640,497,604,481],chalk)
	b.strokes([499,480,498,465,522,464,524,480],cold,2.)
	b.line(505,465,505,453,cold,1.5)
	b.line(499,454,512,452,cold)
	var pulse=sin(b.t*1.76)*.5+.5
	for i in 3:
		for j in 6:
			var x=492+18.4*j
			var y=495.+18.*i-1.27*j
			var lit=i==0 and j==5
			b.flat([x,y,x+12,y-.7,x+12,y+7.3,x,y+8],glow if lit else (Color(cold,.7) if (j+2*i)%5==0 else dark))
			b.line(x+5,y,x+5.5,y+8,pine,1.1)
			if lit:b.halo(x+6.,y+4.,32.,warm,.31+pulse*.21)
		b.line(486.,507.+i*18.,604.,499.+i*18.,Color(chalk,.47),1.31)
		b.line(604.,499.+i*18.,634.,511.+i*18.,Color(chalk,.32),1.19)
	b.strokes([605,481,606,552,646,547],Color(chalk,.49),1.9)
	b.strokes([605,481,649,469,663,482,642,510,606,500],Color(warm,.43),1.07)
	b.flat([603,489,655,459,659,506,603,496],Color(warm,.082+.041*pulse))
	if pick==2:
		whale(b,Vector2(645,487+2.*sin(b.t)),.296,Color(chalk,.769),1.45)
	else:
		b.strokes([626,478,659,475,648,489,643,495,641,485,626,478,642,482,657,476],Color(chalk,.72),1.38)

func whale(b,at,s,pen,w):
	for stroke in [[-56,-8,-27,-4,0,-14,25,-18,40,-15,53,-7,57,5,49,12,20,18,-5,16,-36,6,-53,14,-49,3,-56,-8],[-5,6,-17,21,2,11],[16,-19,14,-28,8,-31],[15,-24,21,-30,25,-31],[37,5,45,7,52,4]]:
		var pts=PackedVector2Array()
		for k in range(0,stroke.size(),2):pts.append(at+Vector2(stroke[k],stroke[k+1])*s)
		b.u.draw_polyline(pts,pen,w,true)
	b.knot(at.x+35*s,at.y-7*s,2.6*s,pen)

func draw(b,dye):
	var u=b.u
	var hand=b.d.hand
	if pick<0:
		var port=b.source.get("ferry_port","")
		var line="手电放在镜子底下。"
		if port=="bridge":line="桥洞里正好能停一只船。"
		elif port=="home":line="路口第二间就是他家。"
		b.d.print_ink(u,line,Vector2(1027,548),26,b.INK,hand,1)
		b.d.print_ink(u,"田昊",Vector2(1209,614),27,dye,hand,2)
		return
	var a=Vector2(853,547)
	var t=1.74 if b.printing else time
	var pen=Color("344750")
	for i in 4:
		var radius=57.+i*8.8+sin(t*.85+1.6*i)*4.26
		var pts=PackedVector2Array()
		for k in 65:
			var phi=TAU*float(k)/64.
			pts.append(a+Vector2.from_angle(phi)*(radius+sin(5.*phi+t*.69)*2.47+sin(9.*phi-t*.91)*1.61))
		u.draw_polyline(pts,Color(dye,.46-i*.074),1.47,true)
	b.knot(a.x,a.y,66.,Color("e8b76034"))
	match pick:
		0:
			b.strokes([-54,-26,-29,-18,1,-16,29,-19,55,-27],pen,2.54,a)
			b.strokes([-23,-15,-26,23,20,26,23,-19],pen,2.91,a)
			b.strokes([30,-20,30,3,43,2,43,-21],pen,2.33,a)
			b.strokes([-42,-22,-44,4,-31,2,-31,-19],pen,2.29,a)
			for x in [-42,-23,17,36]:b.line(a.x+x,a.y-25,a.x+x+2.,a.y-13,dye,2.7)
		1:
			b.strokes([-54,12,-51,-21,41,-21,52,-5,52,15,-54,12,-52,2,50,3],pen,3.,a)
			b.line(a.x-49,a.y-6,a.x+48,a.y-5,pen,2.4)
			for i in 6:b.line(a.x-43.+15.*i,a.y-21,a.x-42.+15.*i,a.y-5,pen,2.6)
			b.ring(a.x+29.,a.y+14.,8.6,pen,3.)
			b.ring(a.x-35.,a.y+13.,8.,pen,3.)
			b.strokes([-6,-29,5,-29,1,-23],dye,2.49,a)
		2:whale(b,a+Vector2(0,sin(t*2.)*3.),.918,pen,2.7)
	b.d.print_ink(u,LIGHT.NAME[pick],Vector2(975,508),30,dye,hand)
	b.d.print_ink(u,CAPTIONS[pick],Vector2(975,562),23,pen,hand,0,0,338)
	var words="晃一下，水印就亮了。"
	if b.source.get("jar_seen","")==LIGHT.TAG[pick]:words="我留下了这一幅。"
	if not b.printing and places.size()>1:words="Z   换一幅      "+str(places.find(pick)+1)+" / "+str(places.size())
	b.d.print_ink(u,words,Vector2(973,622),23,dye,hand)
