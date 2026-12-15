extends RefCounted
# Only strokes in atlas coordinates and the names of the things pinned to
# them go into a save. Photographs always come from this particular reading.
const Hatch=preload("res://scripts/ui/doodles.gd")
const Pocket=preload("res://scripts/play/things.gd")
const Paper=preload("res://scripts/play/rosette.gd")
const Reel=preload("res://scripts/play/three_seconds.gd")
const BOUNDS=Rect2(39,110,925,550)
const OPEN=Rect2(921,685,247,71)
const LESS=Rect2(990,177,71,265)
const MORE=Rect2(1342,177,71,265)
const UNDO=Rect2(994,488,192,64)
const FINISH=Rect2(1201,488,213,64)
const PENCIL=["blue","red","chalk"]
const COLORS=[Color("9ed7eb"),Color("ee997e"),Color("f5dda2")]
const MATERIALS={
	"blue":["蓝铅笔","从东门出去，怎么走？"],
	"red":["红铅笔","在约好的地方，画个圈。"],
	"chalk":["半截黄粉笔","操场上画完，兜里还剩一截。"],
	"paper":["过年剪的窗花","留个角，夏天还得揭下来。"],
	"sketch":["后街那张画","手指一抹，铅灰就跑了。"],
	"summer":["夏天的三秒","剪下当中的一格。"],
	"grad":["王杰的胶卷","再数数，站了多少人？"],
	"west":["没交的底片","那天暗房里的红灯亮着。"],
	"recent":["四年后的座位","我回去的那天。"],
	"keys":["合奏的八拍","我接的后半句。"],
	"stamp":["橡皮刻的字","哈口气再往纸上摁。"]}
const LIMIT=56
const SEGMENTS=224
const SEATS=[Vector2(66,-2),Vector2(50,-70),Vector2(54,-58),Vector2(66,-18),Vector2(90,-42),Vector2(58,66),Vector2(66,38),Vector2(-30,62),Vector2(-94,42),Vector2(14,134),Vector2(66,26)]
var active=false
var ready=false
var changed=false
var marks=[]
var before=[]
var textures={}
var cut=[]
var tune=[]
var tools=[]
var which=0
var drawing=PackedVector2Array()
var keyboard=false
var warn=""
var until=.0

static func valid(items):
	if not items is Array or items.size()>LIMIT:return false
	var applied={}
	for item in items:
		if not item is Array or item.size()!=2 or not item[0] is String:return false
		var key=item[0]
		if not key in MATERIALS and not key in Pocket.OBJECT:return false
		var line=item[1]
		if not line is PackedVector2Array or line.is_empty() or line.size()>SEGMENTS:return false
		if key not in PENCIL:
			if line.size()!=1 or applied.has(key):return false
			applied[key]=true
		for p in line:
			if not p.is_finite() or not BOUNDS.has_point(p):return false
	return true

func reset():
	active=false
	ready=false
	changed=false
	drawing.clear()
	marks.clear()
	before.clear()
	tools.clear()
	textures.clear()
	tune=[]
	cut=[]
	which=0
	until=.0

func prepare(g,r):
	if ready:return
	ready=true
	marks=r.get("map_marks",[]).duplicate(true)
	tools.assign(PENCIL)
	if Paper.valid(r.get("eve_paper")):
		tools.append("paper")
		cut=r.eve_paper.duplicate()
	# Single cut only. Do not put unused takes or surrendered prints on a map.
	var strip=r.get("north_reel",{}).get(r.get("north_cut",""),[])
	if not strip.is_empty():
		var img=Reel.develop(strip[strip.size()/2])
		if img:
			textures.summer=img
			tools.append("summer")
	var art=g.spring.read_drawing(r.get("charcoal"))
	if not art.is_empty():
		tools.append("sketch")
		textures.sketch=ImageTexture.create_from_image(art)
	for source in [["grad","class_print",540,360],["recent","recent_pixels",560,315],["west","west_negative",702,468]]:
		var gray=source[0]=="west"
		if gray and r.get("west_pin"):continue
		var pixels=r.get(source[1])
		if pixels is PackedByteArray and pixels.size()==source[2]*source[3]*(1 if gray else 3):
			tools.append(source[0])
			textures[source[0]]=ImageTexture.create_from_image(Image.create_from_data(source[2],source[3],false,Image.FORMAT_L8 if gray else Image.FORMAT_RGB8,pixels))
	if r.has("duet"):
		tools.append("keys")
		tune=r.duet.duplicate()
	if r.has("pouch_borrow"):tools.append("stamp")
	var held=Pocket.carry(g)
	var first=r.get("pouch_keep","")
	if first in held:
		held.erase(first)
		held.push_front(first)
	for name in held:
		if name not in ["Pen","Stub","Chalk"]:tools.append(name)

func enter(g,a):
	prepare(g,a.now)
	active=true
	keyboard=true
	until=.0
	g.ui.journal.rustle()

func fold(g,a):
	end_line(a)
	active=false
	if not changed:return
	changed=false
	g.read.map_marks=marks.duplicate(true)
	a.now.map_marks=g.read.map_marks
	if not g.ui.side_trip:g.saves.remember_walk(g)
	if g.ui.final:g.ui.stack.collect(g,false)

func select(a,step):
	end_line(a)
	which=posmod(which+step,tools.size())
	until=.0

func checkpoint():
	before.append(marks.duplicate())
	if before.size()>32:before.pop_front()
	changed=true

func say(a,text):
	warn=text
	until=a.time+2.53

func commit(a,key,line):
	if line.is_empty():return
	var i=-1
	if key not in PENCIL:i=marks.find_custom(func(m):return m[0]==key)
	if marks.size()>=LIMIT and i<0:
		say(a,"画满了。右键能擦掉一笔。")
		return
	checkpoint()
	if i>=0:marks.remove_at(i)
	marks.append([key,line])
	until=.0

func append(p):
	if drawing.size()>=SEGMENTS:
		var keep=PackedVector2Array()
		for j in range(0,drawing.size(),2):keep.append(drawing[j])
		drawing=keep
	if drawing.is_empty() or p.distance_squared_to(drawing[-1])>4.81:drawing.append(p)

func end_line(a):
	if drawing.is_empty():return
	commit(a,tools[which],drawing)
	drawing=PackedVector2Array()

func undo(a):
	drawing=PackedVector2Array()
	if not before.is_empty():marks=before.pop_back()
	elif not marks.is_empty():marks.pop_back()
	else:
		say(a,"这一页还是空的。")
		return
	changed=true
	until=.0

func erase(a,p):
	end_line(a)
	for j in range(marks.size()-1,-1,-1):
		var m=marks[j]
		if m[0] not in PENCIL:
			var span=Vector2(46,32) if m[0] in textures or m[0]=="keys" else Vector2(27,27)
			if not Rect2(m[1][0]-span,span*2.).has_point(p):continue
		else:
			var hit=p.distance_to(m[1][0])<=13.
			for i in range(1,m[1].size()):
				var point=Geometry2D.get_closest_point_to_segment(p,m[1][i-1],m[1][i])
				if p.distance_squared_to(point)<=169.:
					hit=true
					break
			if not hit:continue
		checkpoint()
		marks.remove_at(j)
		until=.0
		return
	say(a,"右键碰一下，擦掉一整笔。")

func anchor(c):
	return c.PLACES[c.place][2]+SEATS[c.place]

# A photo put right on top of a stop tucks beside its name. Keep all of
# the paste inside the drawing even when a player clicks the very edge.
func tuck(c,key,point):
	var pad=Vector2(47,36) if key in textures or key=="keys" else Vector2(28,28)
	var limit=BOUNDS.grow(16.)
	var at=point.clamp(limit.position+pad,limit.end-pad)
	for i in c.PLACES.size():
		var pin=c.PLACES[i]
		var label=pin[2]+pin[3]-Vector2(0,9)
		var area=Rect2(label-Vector2(14*pin[0].length(),18),Vector2(28*pin[0].length(),36))
		if area.intersects(Rect2(at-pad,pad*2.)) or at.distance_to(pin[2])<27.:
			return c.PLACES[i][2]+SEATS[i]
	return at

func by_key(a):
	var c=a.county
	var id=tools[which]
	var line=PackedVector2Array()
	if id not in PENCIL:line.append(anchor(c))
	elif c.prior.size()>1:
		for p in c.prior:line.append(p+Vector2(-3.,5.))
	else:
		for j in 35:
			var t=j*.194-.29
			line.append(c.PLACES[c.place][2]+Vector2(cos(t)*23.7,sin(t)*20.+2.*cos(t*3.)))
	commit(a,id,line)

func input(g,a,e,k,click):
	var c=a.county
	var p=a.takeoff(g.ui).affine_inverse()*e.position if e is InputEventMouse else Vector2(-1,-1)
	if k in [KEY_Z,KEY_ESCAPE,KEY_G,KEY_M] or click and (FINISH.has_point(p) or a.CLOSE.has_point(p) or a.TOWN.has_point(p)):
		fold(g,a)
		if k==KEY_M or a.CLOSE.has_point(p):a.close(g)
		else:g.ui.journal.rustle()
		return
	if k==KEY_BACKSPACE or click and UNDO.has_point(p):undo(a);return
	if k in [KEY_LEFT,KEY_A] or click and LESS.has_point(p):select(a,-1);return
	if k in [KEY_RIGHT,KEY_D] or click and MORE.has_point(p):select(a,1);return
	if k in [KEY_UP,KEY_DOWN,KEY_W,KEY_S,KEY_HOME]:
		end_line(a)
		keyboard=true
		c.focus=-1
		c.select_place(c.home if k==KEY_HOME else posmod(c.place+(-1 if k in [KEY_UP,KEY_W] else 1),c.PLACES.size()))
		if c.place==c.home and c.place!=c.WEST:c.selected=maxi(0,c.pick(c.current).y)
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		keyboard=true
		end_line(a)
		by_key(a)
		return
	if e is InputEventMouseMotion:
		if BOUNDS.has_point(p):
			keyboard=false
			if not drawing.is_empty():append(p)
		else:end_line(a)
	elif e is InputEventMouseButton:
		if not e.pressed:
			if e.button_index==MOUSE_BUTTON_LEFT:end_line(a)
			return
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:select(a,-1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:select(a,1)
		if not BOUNDS.has_point(p):return
		keyboard=false
		if e.button_index==MOUSE_BUTTON_RIGHT:erase(a,p);return
		if click:
			end_line(a)
			if tools[which] in PENCIL:append(p)
			else:commit(a,tools[which],PackedVector2Array([tuck(c,tools[which],p)]))

# A graphite double-line and a slight variation in pressure. A tap leaves
# a dot. It stays possible to see the underlying roads and the labels.
func stroke(u,line,tint,alpha):
	if line.is_empty():return
	var n=line.size()
	if n==1:
		u.draw_circle(line[0],3.6,Color(tint,alpha),true,-1,true)
		return
	var shifted=PackedVector2Array()
	for p in line:shifted.append(p+Vector2(.63+.48*sin(p.y*.19),1.1+cos(p.x*.82)*.47))
	u.draw_polyline(shifted,Color(tint,.29*alpha),2.42,true)
	u.draw_polyline(line,Color(tint,.93*alpha),1.875,true)
	for p in [line[0],line[n-1]]:u.draw_circle(p,1.35,Color(tint,.8*alpha),true,-1,true)

func object(u,key,p,sc=1.,alpha=1.):
	var amber=Color("ffdea2",alpha)
	var red=Color("eb886a",alpha)
	if key in textures:
		var tex=textures[key]
		var size=Vector2(86.,86.*tex.get_height()/tex.get_width())*sc
		var spot=Rect2(p-size*.5,size)
		var border=spot.grow(sc*3.)
		var shadow=Rect2(border.position+Vector2(2,4)*sc,border.size)
		u.draw_rect(shadow,Color(.015,.022,.028,.305*alpha))
		u.draw_rect(border,Color("d9ceb6",alpha))
		u.draw_texture_rect(tex,spot,false,Color("c3b59d" if key=="sketch" else "f8ead3",alpha))
		var fold=p-size*.5
		u.draw_line(fold+Vector2(7,-4)*sc,fold+Vector2(-6,6)*sc,Color("bfb997",.8*alpha),5.*sc,true)
		fold+=size
		u.draw_line(fold+Vector2(4,-7)*sc,fold+Vector2(-8,5)*sc,Color("bfb997",.7*alpha),5.*sc,true)
	elif key=="paper":
		Paper.draw_ink(u,cut,p,22.1*sc,red,-.109)
	elif key=="stamp":
		u.draw_rect(Rect2(p-Vector2(19,21)*sc,Vector2(38,42)*sc),red,false,1.62*sc,true)
		u.press.print_ink(u,"借",p+Vector2(1,11)*sc,roundi(34*sc),red,u.press.hand,1)
	elif key=="keys" and tune.size()==8:
		for j in range(-2,3):
			var x=p+Vector2(-41,j*6+1)*sc
			u.draw_line(x,x+Vector2(83,-3)*sc,Color(amber,.45*alpha),1.03*sc,true)
		for j in 8:
			var k=tune[j]
			var b=p+Vector2(-36+j*10.21,(6-k)*1.96+2.-j*.451 if k>=0 else 0.)*sc
			if k<0:u.draw_line(b,b+Vector2(4,-.51)*sc,amber,sc*1.36,true)
			else:
				var down=1. if k>=6 else -1.
				u.draw_circle(b,sc*2.89,amber,true,-1,true)
				b+=Vector2(-down*2.,0)*sc
				u.draw_line(b,b+Vector2(.46,down*14.)*sc,amber,sc*1.23,true)
	elif key in Pocket.OBJECT:Hatch.mark(u,key,p,amber,1.102*sc,-.149)

func draw(u,mouse,c=null):
	var live=active and c!=null
	for m in marks:
		if m[0] in PENCIL:stroke(u,m[1],COLORS[PENCIL.find(m[0])],.893)
		else:object(u,m[0],m[1][0],1.,.94)
	if not live:return
	var key=tools[which]
	if key in PENCIL:
		var ink=COLORS[which]
		stroke(u,drawing,ink,1.)
		if not keyboard and BOUNDS.has_point(mouse):
			u.draw_circle(mouse,2.7,ink,true,-1,true)
			Hatch.mark(u,"Stub",mouse+Vector2(16,-16),ink,.87,-.202)
	elif keyboard or BOUNDS.has_point(mouse):
		object(u,key,anchor(c) if keyboard else tuck(c,key,mouse),1.,.56)

func menu(u,a,m):
	var key=tools[which]
	var title=MATERIALS.get(key,Pocket.OBJECT.get(key))
	var c=a.county
	var p=Vector2(1202,287)
	a.mark(u,"我画的县城",Vector2(1005,147),37,a.MILK)
	var tip="画过的图，最后夹进同学录。"
	if a.done:tip="合上后，翻到同学录的末页。"
	elif a.mode==2:tip="选读里的笔迹，只留在这里。"
	elif a.here in ["stop","alight"] and not a.wet:tip="下车时，夹进第一枚书签。"
	a.mark(u,tip,Vector2(1008,184),22,a.FAR)
	if key in PENCIL:
		var color=COLORS[which]
		Hatch.mark(u,"Chalk" if key=="chalk" else "Stub",p+Vector2(18,-9),color,2.04,-.373)
		var line=PackedVector2Array()
		for j in 23:
			line.append(p+Vector2(-80.+2.7*j,32.+sin(j*.89)*4.-j*.29))
		stroke(u,line,color,.9)
	else:object(u,key,p,2.63 if key in textures else 2.391)
	for i in [-1,1]:
		var at=p+Vector2(i*169.,7)
		var dir=Vector2(i*12.,-1)
		var tint=a.LIT if (LESS if i<0 else MORE).has_point(m) else a.FAR
		u.reply.pencil(u,at-dir-Vector2(0,11),at,tint,1.95)
		u.reply.pencil(u,at-dir+Vector2(0,12),at,tint,1.91)
	a.mark(u,title[0],p+Vector2(0,120),30,a.LIT,1)
	a.mark(u,title[1],p+Vector2(0,163),23,a.MILK,1,395)
	a.mark(u,"退格   撤一笔",Vector2(1010,531),24,a.LIT if UNDO.has_point(m) else a.FAR)
	a.mark(u,"Z    收起笔",Vector2(1388,531),26,a.LIT if FINISH.has_point(m) else a.MILK,2)
	var caption="画在「"+c.PLACES[c.place][0]+"」旁"
	if key in PENCIL:caption="圈住「"+c.PLACES[c.place][0]+"」" if c.place==c.home else "从「"+c.PLACES[c.home][0]+"」走到「"+c.PLACES[c.place][0]+"」"
	a.mark(u,warn if a.time<until else "回车    "+caption,Vector2(1009,618),24,a.LIT,0,389)
	a.mark(u,"↑ ↓   换地方        ← →   换笔和物件",Vector2(1011,663),23,a.MILK,0,390,u.press.hand)
	a.mark(u,"左键   "+("画线" if key in PENCIL else "贴上去")+"           右键   擦掉           滚轮   换一样",Vector2(29,737),24,a.MILK,0,908,u.press.hand)
	a.mark(u,"M    收起地图",Vector2(1394,737),22,a.LIT if a.CLOSE.has_point(m) else a.FAR,2,217,u.press.narrow)

func on_back(c):
	var p=marks[-1][1][-1]
	var near=0
	for j in c.PLACES.size():
		if p.distance_to(c.PLACES[j][2])<p.distance_to(c.PLACES[near][2]):near=j
	# Read the last mark back from the other side of the envelope.
	return [
		["县中站挪到马路对面了。","我还是在这边等了一会儿。"],
		["她说第二家理发店门口见。","我从上头数，她从下头数。"],
		["他总站在门边，隔着栏杆，","把车后座上的垫子拍一拍。"],
		["窗边那排我画宽了一点儿。","两张凳子总得并得下。"],
		["年级组的门朝哪儿开，忘了。","往家打电话的分机号还记得。"],
		["操场很小。","罚跑的时候不是这个样子。"],
		["宿舍楼一到熄灯就变矮。","四楼的人开始小声说话。"],
		["食堂开饭前总有几分钟，","不管哪排窗户都能看见人。"],
		["楼梯间少画了一级。","长个儿以后，一步能跨两级。"],
		["奶奶说北巷得往左边拐。","我把纸转过来，让她指给我看。"],
		["西楼没画屋顶。","一到下雨，我们就往那儿跑。"]][near]
